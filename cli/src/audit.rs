//! RLT-AGENT-001: `rlt audit CLAIM.json` — the local, versioned programmable
//! interface. A `rlt-claim/1` request is untrusted data; every verdict in the
//! `rlt-audit/1` response comes from the functions behind `rlt check` and
//! `rlt prove` (bounded search whose certificates the kernel replays). This
//! module adds no inference rule, no axiom and no registration path: it only
//! binds a claimed statement to the exact bytes the kernel checked and keeps
//! mathematical, computational and physical evidence apart.
//!
//! Exit codes: 0 VERIFIED; 1 NOT_VERIFIED or STATEMENT_MISMATCH; 2
//! INVALID_REQUEST or EXECUTION_ERROR; 3 IDENTITY_MISMATCH. Anything not
//! positively established fails closed to a non-zero exit.

use crate::prove::{prove_source, safe_name, set_bound, Bounds, Verdict};
use crate::strictjson::{canonical, obj, parse, pretty, Value};
use crate::{
    check_bytes_outcome, pinned_registry, result_kind, sha256_hex, CheckOutcome, ACCEPT,
    MAX_CITATION_DEPTH, MAX_CITED_CHECKS, PINNED_AXIOM_SETS,
};
use rlt_kernel::Mode;
use std::path::{Component, Path, PathBuf};

pub const CLAIM_FORMAT: &str = "rlt-claim/1";
pub const AUDIT_FORMAT: &str = "rlt-audit/1";
pub const INTERFACE_VERSION: &str = "1.0.0";
pub const MAX_CLAIM_BYTES: usize = 1 << 20;
pub const MAX_INLINE_CERTIFICATE_BYTES: usize = 1 << 20;
pub const MAX_EVIDENCE_ITEMS: usize = 256;

pub const CLAIM_SCHEMA: &str = include_str!("../../schemas/rlt-claim-1.schema.json");
pub const AUDIT_SCHEMA: &str = include_str!("../../schemas/rlt-audit-1.schema.json");

pub const VERIFIED: i32 = 0;
pub const NOT_VERIFIED: i32 = 1;
pub const INVALID: i32 = 2;
pub const MISMATCH: i32 = 3;

// ── The request ─────────────────────────────────────────────────────────────

#[derive(Clone, Debug)]
pub struct FileRef {
    pub path: String,
    pub sha256: String,
}

#[derive(Clone, Debug)]
pub enum CertRef {
    Path(FileRef),
    Inline { bytes: String, sha256: String },
}

#[derive(Clone, Debug)]
pub struct Statement {
    pub written: String,
    pub convention: String,
    pub definitions: Option<FileRef>,
    pub conditional: bool,
    pub assumptions: Vec<(String, String)>,
}

#[derive(Clone, Debug)]
pub struct Artifact {
    pub id: String,
    pub description: String,
    pub file: FileRef,
}

#[derive(Clone, Debug)]
pub struct Claim {
    pub id: String,
    pub statement: Statement,
    pub axiom_set: (String, String),
    pub certificate: Option<CertRef>,
    pub discovery: Option<Vec<(String, u64)>>,
    pub source: Option<(String, String, Vec<String>)>,
    pub computational: Vec<Artifact>,
    pub physical: Option<(String, Option<String>, Vec<String>)>,
    pub semantic: Option<Value>,
    pub lean: Vec<(String, String)>,
    pub submitted_by: Option<Value>,
}

struct V<'a> {
    errors: &'a mut Vec<String>,
}

fn is_hex64(s: &str) -> bool {
    s.len() == 64 && s.bytes().all(|b| matches!(b, b'0'..=b'9' | b'a'..=b'f'))
}

fn plain_text(s: &str) -> bool {
    !s.chars().any(|c| c.is_control())
}

/// A string that can be embedded in an RLT `"…"` field without escapes.
fn rlt_text(s: &str) -> bool {
    !s.is_empty() && plain_text(s) && !s.contains('"') && !s.contains('\\')
}

fn ident(s: &str, max: usize) -> bool {
    !s.is_empty()
        && s.len() <= max
        && s.chars().next().is_some_and(|c| c.is_ascii_alphanumeric())
        && s.chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '.' | '_' | '-'))
}

impl V<'_> {
    fn e(&mut self, m: String) {
        self.errors.push(m);
    }
    fn keys(&mut self, v: &Value, at: &str, required: &[&str], optional: &[&str]) -> bool {
        let Some(o) = v.as_obj() else {
            self.e(format!("{at}: expected an object"));
            return false;
        };
        for k in o.keys() {
            if !required.contains(&k.as_str()) && !optional.contains(&k.as_str()) {
                self.e(format!("{at}: unknown key {k:?}"));
            }
        }
        for k in required {
            if !o.contains_key(*k) {
                self.e(format!("{at}: missing key {k:?}"));
            }
        }
        true
    }
    fn text(&mut self, v: Option<&Value>, at: &str) -> Option<String> {
        match v {
            Some(Value::Str(s)) if plain_text(s) && !s.is_empty() && s.len() <= 4096 => {
                Some(s.clone())
            }
            Some(Value::Str(_)) => {
                self.e(format!("{at}: must be a non-empty string of at most 4096 bytes without control characters"));
                None
            }
            Some(_) => {
                self.e(format!("{at}: expected a string"));
                None
            }
            None => None,
        }
    }
    fn hash(&mut self, v: Option<&Value>, at: &str) -> Option<String> {
        let s = self.text(v, at)?;
        if is_hex64(&s) {
            Some(s)
        } else {
            self.e(format!("{at}: expected 64 lower-case hexadecimal digits"));
            None
        }
    }
    fn path(&mut self, v: Option<&Value>, at: &str) -> Option<String> {
        let s = self.text(v, at)?;
        match plain_relative(&s) {
            Ok(()) => Some(s),
            Err(m) => {
                self.e(format!("{at}: {m}"));
                None
            }
        }
    }
    fn file_ref(&mut self, v: &Value, at: &str) -> Option<FileRef> {
        if !self.keys(v, at, &["path", "sha256"], &[]) {
            return None;
        }
        let p = self.path(v.get("path"), &format!("{at}.path"));
        let h = self.hash(v.get("sha256"), &format!("{at}.sha256"));
        Some(FileRef {
            path: p?,
            sha256: h?,
        })
    }
    fn texts(&mut self, v: Option<&Value>, at: &str) -> Vec<String> {
        match v {
            None => Vec::new(),
            Some(Value::Arr(a)) if a.len() <= MAX_EVIDENCE_ITEMS => a
                .iter()
                .enumerate()
                .filter_map(|(i, x)| self.text(Some(x), &format!("{at}[{i}]")))
                .collect(),
            Some(_) => {
                self.e(format!(
                    "{at}: expected an array of at most {MAX_EVIDENCE_ITEMS} strings"
                ));
                Vec::new()
            }
        }
    }
}

/// A repository-relative path of plain components (checked again, with
/// symlinks, when the file is read).
pub fn plain_relative(p: &str) -> Result<(), String> {
    if p.is_empty()
        || p.starts_with('/')
        || p.contains('\\')
        || !p.split('/').all(|c| !c.is_empty() && c != "." && c != "..")
        || Path::new(p)
            .components()
            .any(|c| !matches!(c, Component::Normal(_)))
    {
        return Err(format!(
            "`{}` must be a repository-relative path of plain components",
            p.escape_debug()
        ));
    }
    Ok(())
}

/// Read a repository file named by a plain relative path, refusing symbolic
/// links at every level and anything but a regular file.
pub fn read_repo_file(root: &Path, p: &str, limit: usize) -> Result<Vec<u8>, String> {
    plain_relative(p)?;
    let mut cur = root.to_path_buf();
    for c in Path::new(p).components() {
        cur.push(c);
        let m = std::fs::symlink_metadata(&cur).map_err(|e| format!("{p}: {}", e.kind()))?;
        if m.file_type().is_symlink() {
            return Err(format!("{p}: passes through a symbolic link"));
        }
    }
    let m = std::fs::symlink_metadata(&cur).map_err(|e| format!("{p}: {}", e.kind()))?;
    if !m.is_file() {
        return Err(format!("{p}: not a regular file"));
    }
    if m.len() as usize > limit {
        return Err(format!("{p}: larger than the {limit}-byte limit"));
    }
    std::fs::read(&cur).map_err(|e| format!("{p}: {}", e.kind()))
}

const TOP_KEYS: [&str; 13] = [
    "format",
    "id",
    "statement",
    "axiom_set",
    "certificate",
    "discovery",
    "source",
    "evidence",
    "semantic",
    "lean",
    "submitted_by",
    "limits",
    "note",
];

/// Validate a parsed request against `rlt-claim/1`. Every problem is listed.
pub fn read_claim(v: &Value) -> Result<Claim, Vec<String>> {
    let mut errors = Vec::new();
    let mut c = V {
        errors: &mut errors,
    };
    if !c.keys(
        v,
        "claim",
        &["format", "id", "statement", "axiom_set"],
        &TOP_KEYS,
    ) {
        return Err(errors);
    }
    if v.get("format").and_then(Value::as_str) != Some(CLAIM_FORMAT) {
        c.e(format!("claim.format: must be {CLAIM_FORMAT:?}"));
    }
    if v.get("limits").is_some() {
        c.e("claim.limits: reserved; set discovery.bounds instead".into());
    }
    let id = c.text(v.get("id"), "claim.id");
    if let Some(i) = &id {
        if !ident(i, 128) {
            c.e("claim.id: letters, digits, `.`, `_` and `-` only, starting with a letter or digit, at most 128 bytes".into());
        }
    }
    let _ = c.text(v.get("note"), "claim.note");
    // statement
    let st = v.get("statement").cloned().unwrap_or(Value::Null);
    let mut statement = None;
    if c.keys(
        &st,
        "statement",
        &["written", "convention", "mode"],
        &["definitions", "assumptions"],
    ) {
        let written = c.text(st.get("written"), "statement.written");
        if written.as_deref().is_some_and(|w| !rlt_text(w)) {
            c.e("statement.written: `\"` and `\\` are not accepted".into());
        }
        let conv = c.text(st.get("convention"), "statement.convention");
        if conv.as_deref().is_some_and(|s| !ident(s, 64)) {
            c.e("statement.convention: expected a convention id".into());
        }
        let mode = c.text(st.get("mode"), "statement.mode");
        let conditional = match mode.as_deref() {
            Some("unconditional") => false,
            Some("conditional") => true,
            Some(_) => {
                c.e("statement.mode: `unconditional` or `conditional`".into());
                false
            }
            None => false,
        };
        let definitions = match st.get("definitions") {
            None | Some(Value::Null) => None,
            Some(d) => c.file_ref(d, "statement.definitions"),
        };
        let mut assumptions = Vec::new();
        match st.get("assumptions") {
            None => {}
            Some(Value::Arr(a)) if a.len() <= 64 => {
                for (i, x) in a.iter().enumerate() {
                    let at = format!("statement.assumptions[{i}]");
                    if c.keys(x, &at, &["name", "written"], &[]) {
                        let n = c.text(x.get("name"), &format!("{at}.name"));
                        let w = c.text(x.get("written"), &format!("{at}.written"));
                        if let (Some(n), Some(w)) = (n, w) {
                            let ok_name = n.chars().next().is_some_and(|c| c.is_ascii_alphabetic())
                                && n.chars().all(|c| c.is_ascii_alphanumeric() || c == '_')
                                && n.len() <= 64;
                            if !ok_name || !rlt_text(&w) {
                                c.e(format!("{at}: name must be an identifier and written plain text without `\"` or `\\`"));
                            } else if assumptions.iter().any(|(m, _)| *m == n) {
                                c.e(format!("{at}: duplicate assumption name {n:?}"));
                            } else {
                                assumptions.push((n, w));
                            }
                        }
                    }
                }
            }
            Some(_) => c.e("statement.assumptions: expected an array of at most 64 objects".into()),
        }
        if !conditional && !assumptions.is_empty() {
            c.e("statement: an unconditional statement declares no assumptions".into());
        }
        if let (Some(written), Some(convention)) = (written, conv) {
            statement = Some(Statement {
                written,
                convention,
                definitions,
                conditional,
                assumptions,
            });
        }
    }
    // axiom set
    let ax = v.get("axiom_set").cloned().unwrap_or(Value::Null);
    let mut axiom_set = None;
    if c.keys(&ax, "axiom_set", &["id", "sha256"], &[]) {
        let i = c.text(ax.get("id"), "axiom_set.id");
        let h = c.hash(ax.get("sha256"), "axiom_set.sha256");
        if let (Some(i), Some(h)) = (i, h) {
            if ident(&i, 64) {
                axiom_set = Some((i, h));
            } else {
                c.e("axiom_set.id: expected an axiom-set id".into());
            }
        }
    }
    // certificate
    let certificate = match v.get("certificate") {
        None | Some(Value::Null) => None,
        Some(x) if x.get("inline").is_some() => {
            if c.keys(x, "certificate", &["inline", "sha256"], &[]) {
                let h = c.hash(x.get("sha256"), "certificate.sha256");
                match (x.get("inline"), h) {
                    (Some(Value::Str(b)), Some(h)) if b.len() <= MAX_INLINE_CERTIFICATE_BYTES => {
                        Some(CertRef::Inline {
                            bytes: b.clone(),
                            sha256: h,
                        })
                    }
                    (Some(Value::Str(_)), _) => {
                        c.e(format!(
                            "certificate.inline: at most {MAX_INLINE_CERTIFICATE_BYTES} bytes"
                        ));
                        None
                    }
                    _ => {
                        c.e("certificate.inline: expected a string".into());
                        None
                    }
                }
            } else {
                None
            }
        }
        Some(x) => c.file_ref(x, "certificate").map(CertRef::Path),
    };
    // discovery
    let discovery = match v.get("discovery") {
        None | Some(Value::Null) => None,
        Some(d) => {
            let mut over = Vec::new();
            if c.keys(d, "discovery", &[], &["bounds"]) {
                if let Some(b) = d.get("bounds") {
                    if let Some(o) = b.as_obj() {
                        let mut probe = Bounds::default();
                        for (k, x) in o {
                            match x {
                                Value::Int(n) if *n >= 0 => {
                                    match set_bound(&mut probe, k, *n as u64) {
                                        Ok(()) => over.push((k.clone(), *n as u64)),
                                        Err(m) => c.e(format!("discovery.bounds: {m}")),
                                    }
                                }
                                _ => c.e(format!(
                                    "discovery.bounds.{k}: expected a non-negative integer"
                                )),
                            }
                        }
                    } else {
                        c.e("discovery.bounds: expected an object".into());
                    }
                }
            }
            Some(over)
        }
    };
    // source
    let source = match v.get("source") {
        None | Some(Value::Null) => None,
        Some(s) => {
            if c.keys(s, "source", &["registry", "commit"], &["excerpts"]) {
                let r = c.text(s.get("registry"), "source.registry");
                let cm = c.text(s.get("commit"), "source.commit");
                let ex = c.texts(s.get("excerpts"), "source.excerpts");
                r.zip(cm).map(|(r, cm)| (r, cm, ex))
            } else {
                None
            }
        }
    };
    // evidence
    let mut computational = Vec::new();
    let mut physical = None;
    if let Some(e) = v.get("evidence") {
        if c.keys(e, "evidence", &[], &["computational", "physical"]) {
            match e.get("computational") {
                None => {}
                Some(Value::Arr(a)) if a.len() <= MAX_EVIDENCE_ITEMS => {
                    for (i, x) in a.iter().enumerate() {
                        let at = format!("evidence.computational[{i}]");
                        if c.keys(x, &at, &["id", "description", "artifact"], &[]) {
                            let id = c.text(x.get("id"), &format!("{at}.id"));
                            let d = c.text(x.get("description"), &format!("{at}.description"));
                            let f = x
                                .get("artifact")
                                .and_then(|f| c.file_ref(f, &format!("{at}.artifact")));
                            if let (Some(id), Some(description), Some(file)) = (id, d, f) {
                                if computational.iter().any(|a: &Artifact| a.id == id) {
                                    c.e(format!("{at}.id: duplicate {id:?}"));
                                }
                                computational.push(Artifact {
                                    id,
                                    description,
                                    file,
                                });
                            }
                        }
                    }
                }
                Some(_) => c.e("evidence.computational: expected an array".into()),
            }
            if let Some(p) = e.get("physical") {
                if c.keys(
                    p,
                    "evidence.physical",
                    &["applicability"],
                    &["reason", "claims"],
                ) {
                    let a = c.text(p.get("applicability"), "evidence.physical.applicability");
                    if a.as_deref()
                        .is_some_and(|a| a != "not-applicable" && a != "claimed")
                    {
                        c.e(
                            "evidence.physical.applicability: `not-applicable` or `claimed`".into(),
                        );
                    }
                    let r = c.text(p.get("reason"), "evidence.physical.reason");
                    let cl = c.texts(p.get("claims"), "evidence.physical.claims");
                    physical = a.map(|a| (a, r, cl));
                }
            }
        }
    }
    // semantic: proposed only
    let semantic = match v.get("semantic") {
        None | Some(Value::Null) => None,
        Some(s) => {
            if c.keys(s, "semantic", &["proposed_status"], &["matches", "differs"]) {
                let _ = c.text(s.get("proposed_status"), "semantic.proposed_status");
                let _ = c.texts(s.get("matches"), "semantic.matches");
                let _ = c.texts(s.get("differs"), "semantic.differs");
                Some(s.clone())
            } else {
                None
            }
        }
    };
    let mut lean = Vec::new();
    match v.get("lean") {
        None => {}
        Some(Value::Arr(a)) if a.len() <= MAX_EVIDENCE_ITEMS => {
            for (i, x) in a.iter().enumerate() {
                let at = format!("lean[{i}]");
                if c.keys(x, &at, &["file", "theorem"], &[]) {
                    let f = c.path(x.get("file"), &format!("{at}.file"));
                    let t = c.text(x.get("theorem"), &format!("{at}.theorem"));
                    if let (Some(f), Some(t)) = (f, t) {
                        lean.push((f, t));
                    }
                }
            }
        }
        Some(_) => c.e("lean: expected an array".into()),
    }
    let submitted_by = match v.get("submitted_by") {
        None => None,
        Some(s) => {
            if c.keys(s, "submitted_by", &[], &["kind", "name", "note"]) {
                for k in ["kind", "name", "note"] {
                    let _ = c.text(s.get(k), &format!("submitted_by.{k}"));
                }
            }
            Some(s.clone())
        }
    };
    if !errors.is_empty() {
        return Err(errors);
    }
    match (id, statement, axiom_set) {
        (Some(id), Some(statement), Some(axiom_set)) => Ok(Claim {
            id,
            statement,
            axiom_set,
            certificate,
            discovery,
            source,
            computational,
            physical,
            semantic,
            lean,
            submitted_by,
        }),
        _ => Err(vec!["claim: incomplete".into()]),
    }
}

// ── The goal header implied by a claim ──────────────────────────────────────

/// The `(rlt-goal …)` text the claim states. Its fields are exactly those a
/// certificate header must repeat; `rlt prove` searches from it.
pub fn goal_text(c: &Claim) -> String {
    let s = &c.statement;
    let mut t = String::from("(rlt-goal\n");
    t.push_str(&format!("  (id {})\n", c.id));
    t.push_str(&format!("  (convention {})\n", s.convention));
    if let Some(d) = &s.definitions {
        t.push_str(&format!(
            "  (definitions \"{}\" \"{}\")\n",
            d.path, d.sha256
        ));
    }
    t.push_str(&format!("  (goal \"{}\")\n", s.written));
    t.push_str(&format!(
        "  (mode {})\n",
        if s.conditional {
            "conditional"
        } else {
            "unconditional"
        }
    ));
    for (n, w) in &s.assumptions {
        t.push_str(&format!("  (assume {n} \"{w}\")\n"));
    }
    t.push_str(&format!("  (axioms {}))\n", c.axiom_set.0));
    t
}

/// Differences between the claimed statement and the statement a checked
/// proof file declares. Empty means the certificate is about this claim.
fn binding_problems(c: &Claim, out: &CheckOutcome) -> Vec<String> {
    let Some(pf) = &out.proof else {
        return vec!["the certificate could not be read as a proof file".into()];
    };
    let s = &c.statement;
    let mut p = Vec::new();
    if pf.goal.text != s.written {
        p.push(format!(
            "written goal: claim {:?}, certificate {:?}",
            s.written, pf.goal.text
        ));
    }
    if pf.convention != s.convention {
        p.push(format!(
            "convention: claim {}, certificate {}",
            s.convention, pf.convention
        ));
    }
    if pf.axiom_set != c.axiom_set.0 {
        p.push(format!(
            "axiom set: claim {}, certificate {}",
            c.axiom_set.0, pf.axiom_set
        ));
    }
    let mode_c = matches!(pf.mode, Mode::Conditional);
    if mode_c != s.conditional {
        p.push("mode differs between claim and certificate".into());
    }
    let pa: Vec<(String, String)> = pf
        .assumptions
        .iter()
        .map(|(n, w)| (n.clone(), w.text.clone()))
        .collect();
    if pa != s.assumptions {
        p.push("declared assumptions differ between claim and certificate".into());
    }
    let pd = pf
        .definitions
        .as_ref()
        .map(|d| (d.path.clone(), d.sha256.clone()));
    let cd = s
        .definitions
        .as_ref()
        .map(|d| (d.path.clone(), d.sha256.clone()));
    if pd != cd {
        p.push("definitions reference differs between claim and certificate".into());
    }
    p
}

// ── Typed kernel result ─────────────────────────────────────────────────────

fn report_line<'a>(report: &'a str, label: &str) -> Option<&'a str> {
    report.lines().find_map(|l| {
        (l.len() > 16 && l.starts_with(label) && l[..16].trim_end() == label).then(|| &l[16..])
    })
}

fn verdict_name(code: i32) -> &'static str {
    match code {
        0 => "ACCEPT",
        1 => "REJECT",
        2 => "MALFORMED",
        4 => "EXPLORATORY",
        _ => "UNKNOWN",
    }
}

fn kernel_value(out: &CheckOutcome, origin: &str, path: &str, sha: &str) -> Value {
    let r = &out.report.text;
    let th = out.theorem.as_ref().filter(|_| out.report.code == ACCEPT);
    let assumptions = th.map(|t| {
        Value::Arr(
            t.assumptions()
                .iter()
                .map(|(n, f)| {
                    obj(vec![
                        ("name", Value::s(n)),
                        ("formula", Value::s(f.to_string())),
                    ])
                })
                .collect(),
        )
    });
    let axioms_used = th.map(|t| Value::strs(&t.axioms_used().keys().cloned().collect::<Vec<_>>()));
    let rules = report_line(r, "rules used")
        .filter(|_| th.is_some())
        .map(|l| {
            if l == "none" {
                Value::Arr(vec![])
            } else {
                Value::strs(&l.split(", ").collect::<Vec<_>>())
            }
        });
    let axiom_set = out.proof.as_ref().and_then(|pf| {
        PINNED_AXIOM_SETS
            .iter()
            .find(|(i, _, _)| *i == pf.axiom_set)
            .map(|(i, f, h)| {
                obj(vec![
                    ("id", Value::s(*i)),
                    ("file", Value::s(*f)),
                    ("sha256", Value::s(*h)),
                ])
            })
    });
    let definitions = out.definitions.as_ref().map(|d| {
        let authority = match &d.registration {
            None => "pinned NAT-DEF abbreviations".to_string(),
            Some(crate::defreg::Registration::Registered(id)) => {
                format!("registered NAT-FUN definitions {id}")
            }
            Some(crate::defreg::Registration::Unregistered(_)) => {
                "unregistered (no authority)".to_string()
            }
        };
        obj(vec![
            ("file", Value::s(&d.file)),
            ("sha256", Value::s(&d.sha256)),
            ("used", Value::strs(&d.used)),
            (
                "registered",
                Value::Bool(d.registration.as_ref().is_none_or(|r| r.is_registered())),
            ),
            ("authority", Value::s(authority)),
        ])
    });
    let cites = Value::Arr(
        out.citations
            .iter()
            .map(|c| {
                obj(vec![
                    ("label", Value::s(&c.label)),
                    ("path", Value::s(&c.path)),
                    ("sha256", Value::s(&c.sha256)),
                    (
                        "verdict",
                        Value::s(
                            c.outcome
                                .as_ref()
                                .map(|o| verdict_name(o.report.code))
                                .unwrap_or("NOT_CHECKED"),
                        ),
                    ),
                    ("problem", Value::opt(c.problem.clone())),
                ])
            })
            .collect(),
    );
    obj(vec![
        ("status", Value::s(verdict_name(out.report.code))),
        ("verdict_line", Value::opt(report_line(r, "verdict"))),
        (
            "certificate",
            obj(vec![
                ("origin", Value::s(origin)),
                ("path", Value::s(path)),
                ("sha256", Value::s(sha)),
            ]),
        ),
        (
            "proof_id",
            Value::opt(out.proof.as_ref().map(|p| p.id.clone())),
        ),
        (
            "written_goal",
            Value::opt(out.proof.as_ref().map(|p| p.goal.text.clone())),
        ),
        (
            "checked_goal",
            Value::opt(out.prop.as_ref().map(|p| p.to_string())),
        ),
        ("proved", Value::opt(th.map(|t| t.conclusion().to_string()))),
        (
            "result_kind",
            Value::opt(th.map(|t| result_kind(t.conclusion()).to_string())),
        ),
        ("assumptions", assumptions.unwrap_or(Value::Null)),
        ("axiom_set", axiom_set.unwrap_or(Value::Null)),
        ("axioms_used", axioms_used.unwrap_or(Value::Null)),
        ("rules_used", rules.unwrap_or(Value::Null)),
        (
            "steps",
            Value::opt(report_line(r, "steps").filter(|_| th.is_some())),
        ),
        ("definitions", definitions.unwrap_or(Value::Null)),
        ("cites", cites),
        ("report_sha256", Value::s(sha256_hex(r.as_bytes()))),
    ])
}

// ── The audit ───────────────────────────────────────────────────────────────

struct Obl(Vec<Value>);

impl Obl {
    fn add(&mut self, kind: &str, detail: impl Into<String>) {
        self.0.push(obj(vec![
            ("kind", Value::s(kind)),
            ("detail", Value::s(detail.into())),
        ]));
    }
}

/// Outcome of `audit`: the response document and its exit code.
pub struct Audit {
    pub doc: Value,
    pub exit: i32,
}

fn rlt_identity(root: &Path) -> Value {
    let reg = pinned_registry(root).map(|r| crate::registry_digest(&r));
    obj(vec![
        ("package_version", Value::s(env!("CARGO_PKG_VERSION"))),
        ("interface_version", Value::s(INTERFACE_VERSION)),
        ("registry_sha256", Value::opt(reg.ok())),
        (
            "axiom_sets",
            Value::Obj(
                PINNED_AXIOM_SETS
                    .iter()
                    .map(|(i, _, h)| (i.to_string(), Value::s(*h)))
                    .collect(),
            ),
        ),
        (
            "definitions_nat_def",
            obj(vec![
                ("file", Value::s(crate::PINNED_DEFINITIONS.0)),
                ("sha256", Value::s(crate::PINNED_DEFINITIONS.1)),
            ]),
        ),
    ])
}

fn limits(bounds: Option<&Bounds>, stats: Option<Value>) -> Value {
    obj(vec![
        ("max_claim_bytes", Value::Int(MAX_CLAIM_BYTES as i64)),
        (
            "max_inline_certificate_bytes",
            Value::Int(MAX_INLINE_CERTIFICATE_BYTES as i64),
        ),
        ("max_cited_checks", Value::Int(MAX_CITED_CHECKS as i64)),
        ("max_citation_depth", Value::Int(MAX_CITATION_DEPTH as i64)),
        (
            "discovery_bounds",
            bounds.map_or(Value::Null, |b| {
                obj(vec![
                    ("depth", Value::Int(b.depth as i64)),
                    ("rounds", Value::Int(b.rounds as i64)),
                    ("nodes", Value::Int(b.nodes as i64)),
                    ("witnesses", Value::Int(b.witnesses as i64)),
                    ("budget", Value::Int(b.budget as i64)),
                ])
            }),
        ),
        ("discovery_stats", stats.unwrap_or(Value::Null)),
    ])
}

fn finish(mut fields: Vec<(&str, Value)>, status: &str, exit: i32, env: Value) -> Audit {
    fields.push(("format", Value::s(AUDIT_FORMAT)));
    fields.push(("status", Value::s(status)));
    fields.push(("exit", Value::Int(exit as i64)));
    let body = obj(fields);
    let digest = sha256_hex(canonical(&body).as_bytes());
    let Value::Obj(mut m) = body else {
        unreachable!()
    };
    m.insert("result_sha256".into(), Value::s(digest));
    m.insert("environment".into(), env);
    Audit {
        doc: Value::Obj(m),
        exit,
    }
}

/// The digest preimage of a response: the document without
/// `result_sha256` and `environment`, serialized canonically.
pub fn result_digest(doc: &Value) -> Option<String> {
    let mut m = doc.as_obj()?.clone();
    m.remove("result_sha256");
    m.remove("environment");
    Some(sha256_hex(canonical(&Value::Obj(m)).as_bytes()))
}

fn environment() -> Value {
    let bin = std::env::current_exe()
        .ok()
        .and_then(|p| std::fs::read(p).ok())
        .map(|b| sha256_hex(&b));
    obj(vec![
        ("binary_sha256", Value::opt(bin)),
        (
            "note",
            Value::s("excluded from result_sha256; varies by build and host"),
        ),
    ])
}

fn invalid(root: &Path, claim_sha: Value, claim_id: Value, errors: Vec<String>) -> Audit {
    finish(
        vec![
            (
                "claim",
                obj(vec![
                    ("id", claim_id),
                    ("sha256", claim_sha),
                    ("statement_sha256", Value::Null),
                ]),
            ),
            ("rlt", rlt_identity(root)),
            ("errors", Value::strs(&errors)),
        ],
        "INVALID_REQUEST",
        INVALID,
        environment(),
    )
}

/// Audit one claim given as raw request bytes. `root` is the RLT repository
/// (or installed data) root; certificates found by discovery are written
/// under `root/target/rlt-audit/` and replayed from those bytes.
pub fn audit_bytes(root: &Path, bytes: &[u8]) -> Audit {
    if bytes.len() > MAX_CLAIM_BYTES {
        return invalid(
            root,
            Value::s(sha256_hex(bytes)),
            Value::Null,
            vec![format!("request larger than {MAX_CLAIM_BYTES} bytes")],
        );
    }
    let v = match parse(bytes) {
        Ok(v) => v,
        Err(e) => return invalid(root, Value::s(sha256_hex(bytes)), Value::Null, vec![e]),
    };
    let claim_sha = sha256_hex(canonical(&v).as_bytes());
    let claim = match read_claim(&v) {
        Ok(c) => c,
        Err(es) => {
            let id = v
                .get("id")
                .and_then(Value::as_str)
                .filter(|s| plain_text(s))
                .map(String::from);
            return invalid(root, Value::s(claim_sha), Value::opt(id), es);
        }
    };
    audit_claim(root, &v, &claim, &claim_sha)
}

fn statement_value(v: &Value) -> Value {
    obj(vec![
        (
            "statement",
            v.get("statement").cloned().unwrap_or(Value::Null),
        ),
        (
            "axiom_set",
            v.get("axiom_set").cloned().unwrap_or(Value::Null),
        ),
    ])
}

fn audit_claim(root: &Path, raw: &Value, c: &Claim, claim_sha: &str) -> Audit {
    let statement_sha = sha256_hex(canonical(&statement_value(raw)).as_bytes());
    let mut ob = Obl(Vec::new());
    let mut identity: Vec<Value> = Vec::new();
    let mut mismatch =
        |what: &str, claimed: &str, current: Option<&str>, detail: Option<String>| {
            identity.push(obj(vec![
                ("what", Value::s(what)),
                ("claimed", Value::s(claimed)),
                ("current", Value::opt(current.map(String::from))),
                ("detail", Value::opt(detail)),
            ]));
        };

    // Axiom set: id and pin must be the binary's pinned identity.
    match PINNED_AXIOM_SETS
        .iter()
        .find(|(i, _, _)| *i == c.axiom_set.0)
    {
        None => mismatch(
            "axiom_set.id",
            &c.axiom_set.0,
            None,
            Some("not a pinned axiom set".into()),
        ),
        Some((_, file, h)) => {
            if *h != c.axiom_set.1 {
                mismatch("axiom_set.sha256", &c.axiom_set.1, Some(h), None);
            }
            match read_repo_file(root, file, 1 << 24) {
                Ok(b) if sha256_hex(&b) == *h => {}
                Ok(b) => mismatch(
                    "axiom_set.file",
                    h,
                    Some(&sha256_hex(&b)),
                    Some(format!("{file} differs from the pinned bytes")),
                ),
                Err(e) => mismatch("axiom_set.file", h, None, Some(e)),
            }
        }
    }
    // Definitions: the claimed bytes must be the bytes on disk.
    if let Some(d) = &c.statement.definitions {
        match read_repo_file(root, &d.path, 1 << 24) {
            Ok(b) if sha256_hex(&b) == d.sha256 => {}
            Ok(b) => mismatch(
                "statement.definitions",
                &d.sha256,
                Some(&sha256_hex(&b)),
                Some(d.path.clone()),
            ),
            Err(e) => mismatch("statement.definitions", &d.sha256, None, Some(e)),
        }
    }
    // Certificate bytes.
    let mut cert: Option<(String, String, String, Vec<u8>)> = None; // origin, path, sha, bytes
    match &c.certificate {
        None => {}
        Some(CertRef::Path(f)) => match read_repo_file(root, &f.path, 1 << 24) {
            Ok(b) if sha256_hex(&b) == f.sha256 => {
                cert = Some(("supplied-path".into(), f.path.clone(), f.sha256.clone(), b))
            }
            Ok(b) => mismatch(
                "certificate",
                &f.sha256,
                Some(&sha256_hex(&b)),
                Some(f.path.clone()),
            ),
            Err(e) => mismatch("certificate", &f.sha256, None, Some(e)),
        },
        Some(CertRef::Inline { bytes, sha256 }) => {
            let h = sha256_hex(bytes.as_bytes());
            if h == *sha256 {
                cert = Some((
                    "supplied-inline".into(),
                    format!("inline/{h}.rlt"),
                    h,
                    bytes.as_bytes().to_vec(),
                ))
            } else {
                mismatch("certificate.inline", sha256, Some(&h), None);
            }
        }
    }
    // Computational artifacts: identity only.
    let mut computational = Vec::new();
    for a in &c.computational {
        let (ok, cur, err) = match read_repo_file(root, &a.file.path, 1 << 26) {
            Ok(b) => {
                let h = sha256_hex(&b);
                (h == a.file.sha256, Some(h), None)
            }
            Err(e) => (false, None, Some(e)),
        };
        if !ok {
            mismatch(
                &format!("evidence.computational.{}", a.id),
                &a.file.sha256,
                cur.as_deref(),
                err.clone().or(Some(a.file.path.clone())),
            );
        }
        computational.push(obj(vec![
            ("id", Value::s(&a.id)),
            ("description", Value::s(&a.description)),
            ("artifact", obj(vec![("path", Value::s(&a.file.path)), ("sha256", Value::s(&a.file.sha256))])),
            ("status", Value::s(if ok { "IDENTITY_VERIFIED" } else { "IDENTITY_MISMATCH" })),
            ("scope", Value::s("RLT verified the artifact bytes only; their computational content is evaluated by the producing tool, not by the RLT kernel")),
        ]));
        if ok {
            ob.add(
                "computational-evidence",
                format!("{}: content not evaluated by RLT", a.id),
            );
        }
    }
    // Source: registry identity and excerpt registration; upstream not fetched.
    let source = match &c.source {
        None => Value::Null,
        Some((reg, commit, excerpts)) => {
            let registry = pinned_registry(root);
            let (status, fidelity) = match registry.as_ref().map(|r| r.get(reg)) {
                Err(e) => {
                    mismatch("source.registry", reg, None, Some(e.clone()));
                    ("REGISTRY_UNAVAILABLE", vec![])
                }
                Ok(None) => {
                    mismatch(
                        "source.registry",
                        reg,
                        None,
                        Some("not in the pinned source registry".into()),
                    );
                    ("UNREGISTERED", vec![])
                }
                Ok(Some(s)) => {
                    if s.commit != *commit {
                        mismatch("source.commit", commit, Some(&s.commit), Some(reg.clone()));
                    }
                    let f: Vec<Value> = excerpts
                        .iter()
                        .map(|e| {
                            let reg_ok = s.excerpts.iter().any(|x| x.text == *e);
                            obj(vec![
                                ("text", Value::s(e)),
                                ("registered", Value::Bool(reg_ok)),
                            ])
                        })
                        .collect();
                    ("REGISTERED", f)
                }
            };
            for e in &fidelity {
                if e.get("registered") == Some(&Value::Bool(false)) {
                    ob.add(
                        "source-excerpt",
                        format!(
                            "excerpt not found in the registered excerpts of {reg}: {}",
                            e.get("text").and_then(Value::as_str).unwrap_or("")
                        ),
                    );
                }
            }
            ob.add("source-upstream", format!("excerpts of {reg} not compared with the upstream source by rlt audit (scripts/check_excerpts.py with fetched sources)"));
            obj(vec![
                ("registry", Value::s(reg)),
                ("commit", Value::s(commit)),
                ("status", Value::s(status)),
                ("excerpts", Value::Arr(fidelity)),
                ("upstream", Value::s("NOT_RUN")),
            ])
        }
    };

    let identity_ok = identity.is_empty();
    // Kernel check of a supplied certificate (only bytes whose identity held).
    let mut kernel = Value::Null;
    let mut replay = Value::Null;
    let mut statement_problems: Vec<String> = Vec::new();
    let mut established: Option<bool> = None; // Some(conditional?)
    let mut exec_error: Option<String> = None;
    let replay_once = |path: &str, bytes: &[u8]| -> CheckOutcome {
        check_bytes_outcome(root, &root.join(path), bytes.to_vec())
    };
    let mut checked_any = false;
    if identity_ok {
        if let Some((origin, path, sha, bytes)) = &cert {
            checked_any = true;
            let first = replay_once(path, bytes);
            kernel = kernel_value(&first, origin, path, sha);
            statement_problems = if first.proof.is_some() {
                binding_problems(c, &first)
            } else {
                vec![]
            };
            let second = replay_once(path, bytes);
            let same =
                second.report.text == first.report.text && second.report.code == first.report.code;
            replay = obj(vec![
                ("status", Value::s(if same { "REPRODUCED" } else { "DIVERGED" })),
                ("method", Value::s("second independent kernel check of the identical certificate bytes; reports compared byte for byte")),
                ("sha256", Value::s(sha)),
                ("verdict", Value::s(verdict_name(second.report.code))),
            ]);
            if first.report.code == ACCEPT && same && statement_problems.is_empty() {
                established = Some(c.statement.conditional);
            }
        }
    }
    // Bounded proof discovery.
    let mut discovery = Value::Null;
    let mut used_bounds = None;
    let mut stats_v = None;
    if let (true, Some(over)) = (identity_ok, &c.discovery) {
        checked_any = true;
        let goal = goal_text(c);
        let rel = format!(
            "target/rlt-audit/{}/{}.rlt",
            &statement_sha[..16],
            safe_name(&c.id)
        );
        let r = prove_source(root, &goal, over, Some(Path::new(&rel)));
        used_bounds = Some(r.bounds);
        stats_v = Some(obj(vec![
            ("calls", Value::Int(r.stats.calls as i64)),
            ("saturations", Value::Int(r.stats.saturations as i64)),
            ("max_nodes", Value::Int(r.stats.max_nodes as i64)),
            ("depth_reached", Value::Int(r.stats.depth_reached as i64)),
            ("budget_exhausted", Value::Bool(r.stats.budget_exhausted)),
            ("node_limit_hit", Value::Bool(r.stats.node_limit_hit)),
        ]));
        let goal_sha = sha256_hex(goal.as_bytes());
        match r.verdict {
            Verdict::Proved {
                certificate,
                sha256,
                ..
            } => {
                // Independent replay: read the bytes again and check them
                // through the authoritative path, then bind to the claim.
                let replayed = read_repo_file(root, &certificate, 1 << 24);
                let (rv, ok) = match replayed {
                    Ok(b) if sha256_hex(&b) == sha256 => {
                        let o = replay_once(&certificate, &b);
                        let probs = binding_problems(c, &o);
                        let ok = o.report.code == ACCEPT && probs.is_empty();
                        if kernel == Value::Null {
                            kernel = kernel_value(&o, "discovered", &certificate, &sha256);
                            statement_problems = probs.clone();
                        }
                        (obj(vec![
                            ("status", Value::s(if ok { "REPRODUCED" } else { "FAILED" })),
                            ("method", Value::s("certificate re-read from disk and checked by the kernel through the `rlt check` path, separately from the search")),
                            ("sha256", Value::s(&sha256)),
                            ("verdict", Value::s(verdict_name(o.report.code))),
                        ]), ok)
                    }
                    Ok(b) => (
                        obj(vec![
                            ("status", Value::s("FAILED")),
                            (
                                "detail",
                                Value::s(format!("certificate bytes changed: {}", sha256_hex(&b))),
                            ),
                        ]),
                        false,
                    ),
                    Err(e) => (
                        obj(vec![
                            ("status", Value::s("FAILED")),
                            ("detail", Value::s(e)),
                        ]),
                        false,
                    ),
                };
                if replay == Value::Null {
                    replay = rv.clone();
                }
                if ok && established.is_none() {
                    established = Some(c.statement.conditional);
                }
                discovery = obj(vec![
                    ("status", Value::s("PROVED")),
                    ("goal_sha256", Value::s(goal_sha)),
                    (
                        "certificate",
                        obj(vec![
                            ("path", Value::s(&certificate)),
                            ("sha256", Value::s(&sha256)),
                        ]),
                    ),
                    (
                        "depth_found",
                        r.depth_found.map_or(Value::Null, |d| Value::Int(d as i64)),
                    ),
                    ("replay", rv),
                ]);
            }
            Verdict::NotFound => {
                discovery = obj(vec![
                    ("status", Value::s("NOT_FOUND_WITHIN_BOUNDS")),
                    ("goal_sha256", Value::s(goal_sha)),
                    ("meaning", Value::s("no proof within these bounds; nothing follows about the statement's truth")),
                ]);
                ob.add("discovery", "no proof found within the stated bounds");
            }
            Verdict::Error(e) => {
                discovery = obj(vec![
                    ("status", Value::s("ERROR")),
                    ("goal_sha256", Value::s(goal_sha)),
                    ("detail", Value::s(&e)),
                ]);
                if established.is_none() {
                    exec_error = Some(e);
                }
            }
        }
    }

    // Separate evidence channels.
    let mathematical = obj(vec![
        (
            "status",
            Value::s(match established {
                Some(false) => "ESTABLISHED",
                Some(true) => "ESTABLISHED_UNDER_ASSUMPTIONS",
                None => "NOT_ESTABLISHED",
            }),
        ),
        ("scope", Value::s("relative to the stated axiom set and convention; axioms remain assumptions; establishes the checked statement only")),
    ]);
    if established == Some(true) {
        ob.add(
            "assumptions",
            "the result holds under the declared assumptions Γ, which RLT does not discharge",
        );
    }
    let physical = match &c.physical {
        None => obj(vec![
            ("applicability", Value::s("unstated")),
            ("status", Value::s("NOT_ASSESSED")),
            ("claims", Value::Arr(vec![])),
        ]),
        Some((a, r, cl)) => {
            let status = if a == "not-applicable" {
                "NOT_APPLICABLE"
            } else {
                "UNESTABLISHED"
            };
            if a == "claimed" {
                ob.add(
                    "physical-correspondence",
                    "physical claims are recorded, never established by the RLT kernel",
                );
            }
            obj(vec![
                ("applicability", Value::s(a)),
                ("reason", Value::opt(r.clone())),
                ("status", Value::s(status)),
                ("claims", Value::strs(cl)),
            ])
        }
    };
    let semantic = match &c.semantic {
        None => obj(vec![
            ("recorded_status", Value::s("none")),
            ("proposed", Value::Null),
        ]),
        Some(s) => {
            ob.add(
                "semantic-assessment",
                "proposed semantic status is not a recorded human assessment",
            );
            obj(vec![
                ("recorded_status", Value::s("none")),
                ("proposed", s.clone()),
            ])
        }
    };
    let lean = obj(vec![
        (
            "status",
            Value::s(if c.lean.is_empty() {
                "NOT_REQUESTED"
            } else {
                "NOT_RUN"
            }),
        ),
        (
            "references",
            Value::Arr(
                c.lean
                    .iter()
                    .map(|(f, t)| obj(vec![("file", Value::s(f)), ("theorem", Value::s(t))]))
                    .collect(),
            ),
        ),
    ]);
    if !c.lean.is_empty() {
        ob.add(
            "lean",
            "Lean references are not replayed by rlt audit (scripts/verify.sh)",
        );
    }
    if !checked_any && identity_ok {
        ob.add(
            "kernel",
            "no certificate supplied and discovery not requested; nothing was checked",
        );
    }
    for p in &statement_problems {
        ob.add("statement-binding", p.clone());
    }

    let (status, exit) = if !identity_ok {
        ("IDENTITY_MISMATCH", MISMATCH)
    } else if !statement_problems.is_empty() && established.is_none() {
        ("STATEMENT_MISMATCH", NOT_VERIFIED)
    } else if established.is_some() {
        ("VERIFIED", VERIFIED)
    } else if exec_error.is_some() {
        ("EXECUTION_ERROR", INVALID)
    } else {
        ("NOT_VERIFIED", NOT_VERIFIED)
    };
    let identity_v = obj(vec![
        (
            "status",
            Value::s(if identity_ok { "CURRENT" } else { "MISMATCH" }),
        ),
        ("mismatches", Value::Arr(identity)),
    ]);
    let claim_v = obj(vec![
        ("id", Value::s(&c.id)),
        ("sha256", Value::s(claim_sha)),
        ("statement_sha256", Value::s(&statement_sha)),
        (
            "submitted_by",
            c.submitted_by.clone().unwrap_or(Value::Null),
        ),
    ]);
    let evidence = obj(vec![
        ("mathematical", mathematical),
        ("computational", Value::Arr(computational)),
        ("physical", physical),
    ]);
    finish(
        vec![
            ("claim", claim_v),
            ("rlt", rlt_identity(root)),
            ("identity", identity_v),
            ("kernel", kernel),
            (
                "discovery",
                if c.discovery.is_some() {
                    discovery
                } else {
                    obj(vec![("status", Value::s("NOT_REQUESTED"))])
                },
            ),
            (
                "replay",
                if replay == Value::Null {
                    obj(vec![("status", Value::s("NOT_RUN"))])
                } else {
                    replay
                },
            ),
            ("evidence", evidence),
            ("source", source),
            ("semantic", semantic),
            ("lean", lean),
            ("obligations", Value::Arr(ob.0)),
            ("limits", limits(used_bounds.as_ref(), stats_v)),
            (
                "errors",
                Value::Arr(exec_error.map(Value::s).into_iter().collect()),
            ),
        ],
        status,
        exit,
        environment(),
    )
}

/// `rlt audit --verify-result FILE`: recompute a response's digest.
pub fn verify_result(bytes: &[u8]) -> Result<String, String> {
    let v = parse(bytes)?;
    if v.get("format").and_then(Value::as_str) != Some(AUDIT_FORMAT) {
        return Err(format!("not an {AUDIT_FORMAT} document"));
    }
    let stated = v
        .get("result_sha256")
        .and_then(Value::as_str)
        .ok_or("missing result_sha256")?;
    let d = result_digest(&v).ok_or("not an object")?;
    if d == stated {
        Ok(d)
    } else {
        Err(format!(
            "result_sha256 {stated} does not match the recomputed {d}"
        ))
    }
}

/// Write a response to stdout or to an untracked path (never over a file
/// the repository tracks, never over a non-audit file).
pub fn emit(root: &Path, a: &Audit, out: Option<&str>) -> Result<(), String> {
    let text = pretty(&a.doc);
    match out {
        None => {
            print!("{text}");
            Ok(())
        }
        Some(p) => {
            let path = PathBuf::from(p);
            if crate::prove::tracked_by_git(root, &path)? {
                return Err(format!(
                    "{p} is tracked by the repository; refusing to overwrite it"
                ));
            }
            if let Ok(old) = std::fs::read(&path) {
                if !old.starts_with(b"{")
                    || parse(&old).ok().and_then(|v| v.get("format").cloned())
                        != Some(Value::s(AUDIT_FORMAT))
                {
                    return Err(format!("{p} exists and is not an {AUDIT_FORMAT} document; refusing to overwrite it"));
                }
            }
            std::fs::write(&path, text).map_err(|e| format!("{p}: {}", e.kind()))
        }
    }
}
