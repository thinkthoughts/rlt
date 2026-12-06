//! `rlt external` (RLT-EXT-001): the external verification registry.
//!
//! An external verification record (`rlt-external/1`, under
//! `external/records/`) describes evidence produced *outside* RLT — a Lean
//! development, a replay script, an upstream pull request — and keeps eight
//! evidence and authority dimensions apart (docs/RLT-EXT-001B-SPEC.md §2).
//!
//! Trust boundary. This module sits outside the trusted kernel and outside
//! every native authority path:
//!
//! - it never calls the kernel, never yields a `Theorem`, and nothing here is
//!   reachable from `check_inner`, the citation loop, `load_axiom_set`,
//!   `rlt deps`, `rlt explain` or `rlt compose`;
//! - it reads only regular files under `external/` (no network, no symbolic
//!   links, no `..`), hashes the bytes it reads once, and never executes a
//!   command named in a record;
//! - a CONSISTENT verdict says the record is well formed, every pinned
//!   artifact is present with the pinned SHA-256, the rechecks this module
//!   performs agree with those artifacts, and every claimed status is backed
//!   by evidence of the kind and level the specification requires. It never
//!   establishes mathematical truth, authenticated execution provenance,
//!   implementation correspondence or physical correspondence.
//!
//! Verdict classes, most severe first: MALFORMED (exit 2), MISSING (exit 2,
//! as in `rlt compose`), MISMATCHED (exit 3, the "stale" exit), UNSUPPORTED
//! (exit 1, "refused"), CONSISTENT (exit 0).

use crate::explain::{json_write, Json};
use crate::sha256_hex;
use rlt_syntax::records::{clean, load_yaml, plain_id};
use std::collections::{BTreeMap, BTreeSet};
use std::fmt::Write as _;
use std::path::{Component, Path, PathBuf};
use yaml_rust2::Yaml;

pub const FORMAT: &str = "rlt-external/1";
pub const RECORDS_DIR: &str = "external/records";
pub const EVIDENCE_DIR: &str = "external/evidence";
/// The only authority an external record may hold.
pub const AUTHORITY: &str = "external-evidence-only";
/// Largest artifact read, in bytes.
pub const MAX_ARTIFACT_BYTES: u64 = 8 * 1024 * 1024;

// ---------------------------------------------------------------------------
// Vocabulary (docs/RLT-EXT-001B-SPEC.md §3–§6).

pub const TOP_KEYS: &[&str] = &[
    "format",
    "id",
    "title",
    "rlt_authority",
    "research_spec",
    "source",
    "evidence_root",
    "artifacts",
    "toolchain",
    "declarations",
    "gates",
    "replays",
    "dimensions",
    "scope",
    "findings",
    "obligations",
    "provenance",
];
pub const TOP_REQUIRED: &[&str] = &[
    "format",
    "id",
    "title",
    "rlt_authority",
    "research_spec",
    "source",
    "evidence_root",
    "artifacts",
    "gates",
    "dimensions",
    "scope",
    "obligations",
    "provenance",
];

pub const ARTIFACT_ROLES: &[&str] = &[
    "source",
    "sha256-list",
    "axiom-report",
    "declaration-list",
    "statement-record",
    "manifest",
    "toolchain-pin",
    "dependency-manifest",
    "specification",
    "transcript",
    "decision",
    "measurement",
    "other",
];

pub const GATE_KINDS: &[&str] = &[
    "specification",
    "source-identity",
    "toolchain-pins",
    "source-hygiene",
    "build",
    "declaration-set",
    "axiom-policy",
    "statement-record",
    "reference-comparison",
    "replay",
    "correspondence",
    "implementation-correspondence",
    "physical-measurement",
    "review",
];
/// Gate kinds this module can recheck offline from committed artifacts.
pub const RECHECKABLE: &[&str] = &[
    "source-identity",
    "toolchain-pins",
    "declaration-set",
    "axiom-policy",
    "statement-record",
];
pub const RESULTS: &[&str] = &["pass", "fail", "void", "not-run"];
/// Evidence levels, weakest first.
pub const LEVELS: &[&str] = &["reported", "committed", "rechecked", "reproduced"];
pub const INDEPENDENCE: &[&str] = &["author", "independent"];
pub const TOOL_OBSERVATIONS: &[&str] = &["available", "unavailable", "unrecorded"];

/// The eight dimensions, in report order, with the gate kinds that may serve
/// as basis for an evidence dimension (`None` for the authority dimensions).
pub const DIMENSIONS: &[(&str, Option<&[&str]>)] = &[
    ("written_specification", Some(&["specification"])),
    (
        "formal_statement",
        Some(&["statement-record", "declaration-set"]),
    ),
    (
        "proof_kernel_verification",
        Some(&["build", "replay", "axiom-policy", "reference-comparison"]),
    ),
    (
        "executable_reproduction",
        Some(&["replay", "reference-comparison"]),
    ),
    (
        "implementation_correspondence",
        Some(&["implementation-correspondence"]),
    ),
    ("physical_observation", None),
    ("research_acceptance", None),
    ("upstream_contribution", None),
];
pub const EVIDENCE_STATUS: &[&str] = &[
    "not-claimed",
    "reported",
    "committed",
    "rechecked",
    "reproduced",
];
pub const PHYSICAL_STATUS: &[&str] = &["not-claimed", "unestablished", "evidence-submitted"];
pub const RESEARCH_STATUS: &[&str] = &["pending", "accepted", "rejected"];
pub const UPSTREAM_STATUS: &[&str] = &[
    "not-submitted",
    "submitted",
    "accepted",
    "merged",
    "declined",
    "withdrawn",
];
pub const ACCEPTANCE_REQUIREMENTS: &[&str] = &["independent-replay", "rlt-review"];
/// Status words that assert an establishment judgment. In a record they are
/// refused as UNSUPPORTED (not MALFORMED): the record makes a claim that this
/// registry has no evidence path for.
pub const PROMOTION_WORDS: &[&str] = &[
    "supported",
    "validated",
    "established",
    "confirmed",
    "verified",
    "proved",
    "proven",
    "true",
    "native-theorem",
    "kernel-checked",
    "authenticated",
];

// ---------------------------------------------------------------------------
// Verdict classes.

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum Class {
    Consistent,
    Unsupported,
    Mismatched,
    Missing,
    Malformed,
}

impl Class {
    pub fn word(self) -> &'static str {
        match self {
            Class::Consistent => "CONSISTENT",
            Class::Unsupported => "UNSUPPORTED",
            Class::Mismatched => "MISMATCHED",
            Class::Missing => "MISSING",
            Class::Malformed => "MALFORMED",
        }
    }
    pub fn exit(self) -> i32 {
        match self {
            Class::Consistent => 0,
            Class::Unsupported => 1,
            Class::Mismatched => 3,
            Class::Missing | Class::Malformed => 2,
        }
    }
    pub fn meaning(self) -> &'static str {
        match self {
            Class::Consistent => "record well formed; every pinned artifact present with its SHA-256; every recheck agrees; every claimed status backed at the level claimed. Mathematical truth, authenticated provenance, implementation and physical correspondence are not established by this verdict",
            Class::Unsupported => "a claimed status, level or promotion lacks the evidence this registry requires for it",
            Class::Mismatched => "evidence present but differs from what the record pins, or a recheck disagrees",
            Class::Missing => "pinned evidence is absent",
            Class::Malformed => "the record or a path in it is invalid",
        }
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Finding {
    pub class: Class,
    pub at: String,
    pub message: String,
}

// ---------------------------------------------------------------------------
// The parsed record.

#[derive(Clone, Debug, Default)]
pub struct Artifact {
    pub id: String,
    pub path: String,
    pub sha256: String,
    pub git_blob: Option<String>,
    pub role: String,
    pub list_base: Option<String>,
}

#[derive(Clone, Debug, Default)]
pub struct Decl {
    pub name: String,
    pub origin: String,
    pub axioms: Option<Vec<String>>,
    pub statement_sha256: Option<String>,
}

#[derive(Clone, Debug, Default)]
pub struct Decls {
    pub allowed_axioms: Vec<String>,
    pub expected_artifact: Option<String>,
    pub axiom_report_artifact: Option<String>,
    pub statement_artifact: Option<String>,
    pub items: Vec<Decl>,
}

#[derive(Clone, Debug, Default)]
pub struct Toolchain {
    pub lean: Option<String>,
    pub toolchain_artifact: Option<String>,
    pub manifest_artifact: Option<String>,
    pub dependencies: Vec<(String, String)>,
}

#[derive(Clone, Debug, Default)]
pub struct Gate {
    pub id: String,
    pub kind: String,
    pub result: String,
    pub level: String,
    pub independence: String,
    pub reported_by: Option<String>,
    pub date: Option<String>,
    pub artifacts: Vec<String>,
    pub required_tools: Vec<(String, String)>,
    pub replay: Option<String>,
    pub void_reason: Option<String>,
    pub summary: String,
}

#[derive(Clone, Debug, Default)]
pub struct Replay {
    pub id: String,
    pub operator: String,
    pub environment: String,
    pub date: String,
    pub independence: String,
    pub transcript: String,
    pub regenerated: Vec<(String, String)>,
}

#[derive(Clone, Debug, Default)]
pub struct Dim {
    pub status: String,
    pub basis: Vec<String>,
    pub scope: Option<String>,
    // research_acceptance
    pub authority: Option<String>,
    pub date: Option<String>,
    pub requires: Vec<String>,
    // upstream_contribution
    pub pull_request: Option<String>,
    pub head_commit: Option<String>,
    pub observed: Option<Observed>,
    pub maintainer_decision: Option<(String, String, String)>,
}

#[derive(Clone, Debug, Default)]
pub struct Observed {
    pub date: String,
    pub by: String,
    pub method: String,
}

#[derive(Clone, Debug, Default)]
pub struct Item {
    pub id: String,
    pub summary: String,
    pub refs: Vec<String>,
    pub status: String,
}

#[derive(Clone, Debug, Default)]
pub struct Record {
    pub id: String,
    pub title: String,
    pub authority: String,
    pub spec_id: String,
    pub spec_parent: Option<String>,
    pub canonical_record: Option<String>,
    pub repository: String,
    pub commit: String,
    pub branch: Option<String>,
    pub baseline: Option<(String, String)>,
    pub source_observed: Observed,
    pub evidence_root: String,
    pub artifacts: Vec<Artifact>,
    pub toolchain: Option<Toolchain>,
    pub declarations: Option<Decls>,
    pub gates: Vec<Gate>,
    pub replays: Vec<Replay>,
    pub dimensions: Vec<(String, Dim)>,
    pub scope: Vec<String>,
    pub findings: Vec<Item>,
    pub obligations: Vec<Item>,
    pub authenticated: bool,
    pub provenance_mechanism: String,
    pub provenance_note: Option<String>,
}

// ---------------------------------------------------------------------------
// Strict YAML access. Unknown keys, wrong types and control or invisible
// characters are MALFORMED.

type R<T> = Result<T, String>;

fn keyset<'a>(
    y: &'a Yaml,
    ctx: &str,
    allowed: &[&str],
    required: &[&str],
) -> R<&'a yaml_rust2::yaml::Hash> {
    let Yaml::Hash(h) = y else {
        return Err(format!("{ctx}: expected a mapping"));
    };
    for k in h.keys() {
        match k {
            Yaml::String(s) if allowed.contains(&s.as_str()) => {}
            Yaml::String(s) => {
                return Err(format!(
                    "{ctx}: unknown field `{}` (rlt-external/1 admits: {})",
                    s.escape_debug(),
                    allowed.join(", ")
                ))
            }
            _ => return Err(format!("{ctx}: field names must be strings")),
        }
    }
    for r in required {
        if !h.contains_key(&Yaml::String((*r).to_string())) {
            return Err(format!("{ctx}: required field `{r}` is absent"));
        }
    }
    Ok(h)
}

fn opt_s(y: &Yaml, key: &str, ctx: &str) -> R<Option<String>> {
    match &y[key] {
        Yaml::BadValue | Yaml::Null => Ok(None),
        Yaml::String(v) => {
            let v = clean(v, key, ctx, false)?;
            if v.trim().is_empty() {
                return Err(format!("{ctx}: field `{key}` is empty"));
            }
            Ok(Some(v))
        }
        Yaml::Integer(_) | Yaml::Real(_) => Err(format!(
            "{ctx}: field `{key}` must be a string (quote hexadecimal identifiers)"
        )),
        _ => Err(format!("{ctx}: field `{key}` must be a string")),
    }
}

fn req_s(y: &Yaml, key: &str, ctx: &str) -> R<String> {
    opt_s(y, key, ctx)?.ok_or_else(|| format!("{ctx}: required field `{key}` is absent"))
}

fn strs(y: &Yaml, key: &str, ctx: &str) -> R<Vec<String>> {
    match &y[key] {
        Yaml::BadValue | Yaml::Null => Ok(vec![]),
        Yaml::Array(a) => a
            .iter()
            .enumerate()
            .map(|(i, v)| match v {
                Yaml::String(s) if !s.trim().is_empty() => {
                    clean(s, key, &format!("{ctx}.{key}[{i}]"), false)
                }
                _ => Err(format!("{ctx}.{key}[{i}]: expected a non-empty string")),
            })
            .collect(),
        _ => Err(format!("{ctx}: field `{key}` must be a list of strings")),
    }
}

fn seq<'a>(y: &'a Yaml, key: &str, ctx: &str) -> R<&'a [Yaml]> {
    match &y[key] {
        Yaml::BadValue | Yaml::Null => Ok(&[]),
        Yaml::Array(a) => Ok(a),
        _ => Err(format!("{ctx}: field `{key}` must be a list")),
    }
}

fn one_of(v: &str, allowed: &[&str], what: &str, ctx: &str) -> R<()> {
    if allowed.contains(&v) {
        Ok(())
    } else {
        Err(format!(
            "{ctx}: {what} `{}` is not one of: {}",
            v.escape_debug(),
            allowed.join(", ")
        ))
    }
}

pub fn is_hex(v: &str, n: usize) -> bool {
    v.len() == n
        && v.bytes()
            .all(|b| b.is_ascii_digit() || (b'a'..=b'f').contains(&b))
}

fn date(v: &str) -> bool {
    let b = v.as_bytes();
    b.len() == 10
        && b[4] == b'-'
        && b[7] == b'-'
        && b.iter()
            .enumerate()
            .all(|(i, c)| i == 4 || i == 7 || c.is_ascii_digit())
}

fn https(v: &str) -> bool {
    v.starts_with("https://") && v.len() > 8 && !v.chars().any(|c| c.is_whitespace())
}

fn observed(y: &Yaml, ctx: &str) -> R<Observed> {
    keyset(y, ctx, &["date", "by", "method"], &["date", "by", "method"])?;
    let d = req_s(y, "date", ctx)?;
    if !date(&d) {
        return Err(format!("{ctx}: date `{d}` must be YYYY-MM-DD"));
    }
    Ok(Observed {
        date: d,
        by: req_s(y, "by", ctx)?,
        method: req_s(y, "method", ctx)?,
    })
}

/// A path of plain components (no empty, `.`, `..`, leading `/`, backslash or
/// control character).
pub fn plain_rel(p: &str) -> bool {
    !p.is_empty()
        && !p.chars().any(|c| c.is_control() || c == '\\')
        && p.split('/').all(|c| !c.is_empty() && c != "." && c != "..")
        && Path::new(p)
            .components()
            .all(|c| matches!(c, Component::Normal(_)))
}

// ---------------------------------------------------------------------------
// Parsing a record (MALFORMED on any error).

pub fn parse_record(y: &Yaml) -> R<Record> {
    let ctx = "record";
    keyset(y, ctx, TOP_KEYS, TOP_REQUIRED)?;
    let format = req_s(y, "format", ctx)?;
    if format != FORMAT {
        return Err(format!("record: format `{format}` is not `{FORMAT}`"));
    }
    let mut r = Record {
        id: plain_id(&req_s(y, "id", ctx)?, "record id", ctx)?,
        title: req_s(y, "title", ctx)?,
        authority: req_s(y, "rlt_authority", ctx)?,
        ..Default::default()
    };

    let rs = &y["research_spec"];
    keyset(
        rs,
        "research_spec",
        &["id", "parent", "canonical_record"],
        &["id"],
    )?;
    r.spec_id = req_s(rs, "id", "research_spec")?;
    r.spec_parent = opt_s(rs, "parent", "research_spec")?;
    r.canonical_record = opt_s(rs, "canonical_record", "research_spec")?;
    if let Some(u) = &r.canonical_record {
        if !https(u) {
            return Err(format!(
                "research_spec: canonical_record `{u}` must be an https URL"
            ));
        }
    }

    let s = &y["source"];
    keyset(
        s,
        "source",
        &["repository", "commit", "branch", "baseline", "observed"],
        &["repository", "commit", "observed"],
    )?;
    r.repository = req_s(s, "repository", "source")?;
    if !https(&r.repository) {
        return Err("source: repository must be an https URL".into());
    }
    r.commit = req_s(s, "commit", "source")?;
    if !is_hex(&r.commit, 40) {
        return Err(format!(
            "source: commit `{}` must be a full 40-character lower-case hexadecimal SHA-1",
            r.commit
        ));
    }
    r.branch = opt_s(s, "branch", "source")?;
    if !matches!(s["baseline"], Yaml::BadValue | Yaml::Null) {
        let b = &s["baseline"];
        keyset(
            b,
            "source.baseline",
            &["repository", "commit"],
            &["repository", "commit"],
        )?;
        let (br, bc) = (
            req_s(b, "repository", "source.baseline")?,
            req_s(b, "commit", "source.baseline")?,
        );
        if !https(&br) || !is_hex(&bc, 40) {
            return Err(
                "source.baseline: repository must be an https URL and commit a full SHA-1".into(),
            );
        }
        r.baseline = Some((br, bc));
    }
    r.source_observed = observed(&s["observed"], "source.observed")?;

    r.evidence_root = req_s(y, "evidence_root", ctx)?;
    if !plain_rel(&r.evidence_root) {
        return Err(format!(
            "evidence_root `{}` must be a repository-relative path of plain components",
            r.evidence_root.escape_debug()
        ));
    }

    let mut ids = BTreeSet::new();
    for (i, a) in seq(y, "artifacts", ctx)?.iter().enumerate() {
        let c = format!("artifacts[{i}]");
        keyset(
            a,
            &c,
            &["id", "path", "sha256", "git_blob", "role", "list_base"],
            &["id", "path", "sha256", "role"],
        )?;
        let art = Artifact {
            id: plain_id(&req_s(a, "id", &c)?, "artifact id", &c)?,
            path: req_s(a, "path", &c)?,
            sha256: req_s(a, "sha256", &c)?,
            git_blob: opt_s(a, "git_blob", &c)?,
            role: req_s(a, "role", &c)?,
            list_base: opt_s(a, "list_base", &c)?,
        };
        if !plain_rel(&art.path) {
            return Err(format!(
                "{c}: path `{}` must be relative to evidence_root and use plain components (no `..`, `.`, empty component or leading `/`)",
                art.path.escape_debug()
            ));
        }
        if !is_hex(&art.sha256, 64) {
            return Err(format!(
                "{c}: sha256 must be 64 lower-case hexadecimal characters"
            ));
        }
        if let Some(g) = &art.git_blob {
            if !is_hex(g, 40) {
                return Err(format!("{c}: git_blob must be a full SHA-1"));
            }
        }
        one_of(&art.role, ARTIFACT_ROLES, "role", &c)?;
        if let Some(b) = &art.list_base {
            if art.role != "sha256-list" || !(b == "." || plain_rel(b)) {
                return Err(format!(
                    "{c}: list_base is for sha256-list artifacts and must be `.` or a plain relative path"
                ));
            }
        }
        if !ids.insert(art.id.clone()) {
            return Err(format!("{c}: duplicate artifact id `{}`", art.id));
        }
        if r.artifacts.iter().any(|x| x.path == art.path) {
            return Err(format!("{c}: duplicate artifact path `{}`", art.path));
        }
        r.artifacts.push(art);
    }
    let art_ref = |id: &str, c: &str| -> R<String> {
        if ids.contains(id) {
            Ok(id.to_string())
        } else {
            Err(format!("{c}: unknown artifact `{id}`"))
        }
    };

    if !matches!(y["toolchain"], Yaml::BadValue | Yaml::Null) {
        let t = &y["toolchain"];
        let c = "toolchain";
        keyset(
            t,
            c,
            &[
                "lean",
                "toolchain_artifact",
                "manifest_artifact",
                "dependencies",
            ],
            &[],
        )?;
        let mut tc = Toolchain {
            lean: opt_s(t, "lean", c)?,
            toolchain_artifact: opt_s(t, "toolchain_artifact", c)?,
            manifest_artifact: opt_s(t, "manifest_artifact", c)?,
            dependencies: vec![],
        };
        for a in [&tc.toolchain_artifact, &tc.manifest_artifact]
            .into_iter()
            .flatten()
        {
            art_ref(a, c)?;
        }
        let mut seen = BTreeSet::new();
        for (i, d) in seq(t, "dependencies", c)?.iter().enumerate() {
            let dc = format!("toolchain.dependencies[{i}]");
            keyset(d, &dc, &["name", "rev"], &["name", "rev"])?;
            let (n, rev) = (req_s(d, "name", &dc)?, req_s(d, "rev", &dc)?);
            if !is_hex(&rev, 40) {
                return Err(format!("{dc}: rev must be a full SHA-1"));
            }
            if !seen.insert(n.clone()) {
                return Err(format!("{dc}: duplicate dependency `{n}`"));
            }
            tc.dependencies.push((n, rev));
        }
        r.toolchain = Some(tc);
    }

    if !matches!(y["declarations"], Yaml::BadValue | Yaml::Null) {
        let d = &y["declarations"];
        let c = "declarations";
        keyset(
            d,
            c,
            &[
                "allowed_axioms",
                "expected_artifact",
                "axiom_report_artifact",
                "statement_artifact",
                "items",
            ],
            &["allowed_axioms", "items"],
        )?;
        let mut ds = Decls {
            allowed_axioms: strs(d, "allowed_axioms", c)?,
            expected_artifact: opt_s(d, "expected_artifact", c)?,
            axiom_report_artifact: opt_s(d, "axiom_report_artifact", c)?,
            statement_artifact: opt_s(d, "statement_artifact", c)?,
            items: vec![],
        };
        for a in [
            &ds.expected_artifact,
            &ds.axiom_report_artifact,
            &ds.statement_artifact,
        ]
        .into_iter()
        .flatten()
        {
            art_ref(a, c)?;
        }
        let mut names = BTreeSet::new();
        for (i, it) in seq(d, "items", c)?.iter().enumerate() {
            let ic = format!("declarations.items[{i}]");
            keyset(
                it,
                &ic,
                &["name", "origin", "axioms", "statement_sha256"],
                &["name", "origin"],
            )?;
            let name = req_s(it, "name", &ic)?;
            if name.chars().any(char::is_whitespace) {
                return Err(format!(
                    "{ic}: declaration name must not contain whitespace"
                ));
            }
            let origin = req_s(it, "origin", &ic)?;
            one_of(&origin, &["research", "upstream", "test"], "origin", &ic)?;
            let axioms = match &it["axioms"] {
                Yaml::BadValue | Yaml::Null => None,
                _ => Some(strs(it, "axioms", &ic)?),
            };
            let st = opt_s(it, "statement_sha256", &ic)?;
            if let Some(h) = &st {
                if !is_hex(h, 64) {
                    return Err(format!("{ic}: statement_sha256 must be a SHA-256"));
                }
            }
            if !names.insert(name.clone()) {
                return Err(format!(
                    "{ic}: duplicate declaration identity `{name}`; each declaration is listed once"
                ));
            }
            ds.items.push(Decl {
                name,
                origin,
                axioms,
                statement_sha256: st,
            });
        }
        r.declarations = Some(ds);
    }

    let mut gate_ids = BTreeSet::new();
    for (i, g) in seq(y, "gates", ctx)?.iter().enumerate() {
        let c = format!("gates[{i}]");
        keyset(
            g,
            &c,
            &[
                "id",
                "kind",
                "result",
                "level",
                "independence",
                "reported_by",
                "date",
                "artifacts",
                "required_tools",
                "replay",
                "void_reason",
                "summary",
            ],
            &["id", "kind", "result", "level", "independence", "summary"],
        )?;
        let mut gate = Gate {
            id: req_s(g, "id", &c)?,
            kind: req_s(g, "kind", &c)?,
            result: req_s(g, "result", &c)?,
            level: req_s(g, "level", &c)?,
            independence: req_s(g, "independence", &c)?,
            reported_by: opt_s(g, "reported_by", &c)?,
            date: opt_s(g, "date", &c)?,
            artifacts: strs(g, "artifacts", &c)?,
            required_tools: vec![],
            replay: opt_s(g, "replay", &c)?,
            void_reason: opt_s(g, "void_reason", &c)?,
            summary: req_s(g, "summary", &c)?,
        };
        plain_id(&gate.id.to_ascii_lowercase(), "gate id", &c)?;
        one_of(&gate.kind, GATE_KINDS, "kind", &c)?;
        one_of(&gate.result, RESULTS, "result", &c)?;
        one_of(&gate.level, LEVELS, "level", &c)?;
        one_of(&gate.independence, INDEPENDENCE, "independence", &c)?;
        if let Some(d) = &gate.date {
            if !date(d) {
                return Err(format!("{c}: date must be YYYY-MM-DD"));
            }
        }
        for a in &gate.artifacts {
            art_ref(a, &c)?;
        }
        for (j, t) in seq(g, "required_tools", &c)?.iter().enumerate() {
            let tc = format!("{c}.required_tools[{j}]");
            keyset(t, &tc, &["name", "observed"], &["name", "observed"])?;
            let (n, o) = (req_s(t, "name", &tc)?, req_s(t, "observed", &tc)?);
            one_of(&o, TOOL_OBSERVATIONS, "observed", &tc)?;
            gate.required_tools.push((n, o));
        }
        if !gate_ids.insert(gate.id.clone()) {
            return Err(format!("{c}: duplicate gate id `{}`", gate.id));
        }
        r.gates.push(gate);
    }

    let mut replay_ids = BTreeSet::new();
    for (i, p) in seq(y, "replays", ctx)?.iter().enumerate() {
        let c = format!("replays[{i}]");
        keyset(
            p,
            &c,
            &[
                "id",
                "operator",
                "environment",
                "date",
                "independence",
                "transcript",
                "regenerated",
            ],
            &[
                "id",
                "operator",
                "environment",
                "date",
                "independence",
                "transcript",
                "regenerated",
            ],
        )?;
        let mut rp = Replay {
            id: req_s(p, "id", &c)?,
            operator: req_s(p, "operator", &c)?,
            environment: req_s(p, "environment", &c)?,
            date: req_s(p, "date", &c)?,
            independence: req_s(p, "independence", &c)?,
            transcript: art_ref(&req_s(p, "transcript", &c)?, &c)?,
            regenerated: vec![],
        };
        if !date(&rp.date) {
            return Err(format!("{c}: date must be YYYY-MM-DD"));
        }
        one_of(&rp.independence, INDEPENDENCE, "independence", &c)?;
        for (j, g) in seq(p, "regenerated", &c)?.iter().enumerate() {
            let gc = format!("{c}.regenerated[{j}]");
            keyset(g, &gc, &["artifact", "sha256"], &["artifact", "sha256"])?;
            let a = art_ref(&req_s(g, "artifact", &gc)?, &gc)?;
            let h = req_s(g, "sha256", &gc)?;
            if !is_hex(&h, 64) {
                return Err(format!("{gc}: sha256 must be a SHA-256"));
            }
            rp.regenerated.push((a, h));
        }
        if !replay_ids.insert(rp.id.clone()) {
            return Err(format!("{c}: duplicate replay id `{}`", rp.id));
        }
        r.replays.push(rp);
    }
    for g in &r.gates {
        if let Some(p) = &g.replay {
            if !replay_ids.contains(p) {
                return Err(format!("gate {}: unknown replay `{p}`", g.id));
            }
        }
    }

    let dm = &y["dimensions"];
    let names: Vec<&str> = DIMENSIONS.iter().map(|(n, _)| *n).collect();
    keyset(dm, "dimensions", &names, &names)?;
    for (name, _) in DIMENSIONS {
        let c = format!("dimensions.{name}");
        let d = &dm[*name];
        let allowed: &[&str] = match *name {
            "research_acceptance" => &["status", "basis", "authority", "date", "requires"],
            "upstream_contribution" => &[
                "status",
                "basis",
                "pull_request",
                "head_commit",
                "observed",
                "maintainer_decision",
            ],
            _ => &["status", "basis", "scope"],
        };
        keyset(d, &c, allowed, &["status"])?;
        let mut dim = Dim {
            status: req_s(d, "status", &c)?,
            basis: strs(d, "basis", &c)?,
            scope: if allowed.contains(&"scope") {
                opt_s(d, "scope", &c)?
            } else {
                None
            },
            ..Default::default()
        };
        for b in &dim.basis {
            if !gate_ids.contains(b) {
                return Err(format!("{c}: basis names unknown gate `{b}`"));
            }
        }
        if *name == "research_acceptance" {
            dim.authority = opt_s(d, "authority", &c)?;
            dim.date = opt_s(d, "date", &c)?;
            if let Some(x) = &dim.date {
                if !date(x) {
                    return Err(format!("{c}: date must be YYYY-MM-DD"));
                }
            }
            dim.requires = strs(d, "requires", &c)?;
            for q in &dim.requires {
                one_of(q, ACCEPTANCE_REQUIREMENTS, "requirement", &c)?;
            }
        }
        if *name == "upstream_contribution" {
            dim.pull_request = opt_s(d, "pull_request", &c)?;
            if let Some(u) = &dim.pull_request {
                if !https(u) {
                    return Err(format!("{c}: pull_request must be an https URL"));
                }
            }
            dim.head_commit = opt_s(d, "head_commit", &c)?;
            if let Some(h) = &dim.head_commit {
                if !is_hex(h, 40) {
                    return Err(format!("{c}: head_commit must be a full SHA-1"));
                }
            }
            if !matches!(d["observed"], Yaml::BadValue | Yaml::Null) {
                dim.observed = Some(observed(&d["observed"], &format!("{c}.observed"))?);
            }
            if !matches!(d["maintainer_decision"], Yaml::BadValue | Yaml::Null) {
                let m = &d["maintainer_decision"];
                let mc = format!("{c}.maintainer_decision");
                keyset(
                    m,
                    &mc,
                    &["actor", "date", "artifact"],
                    &["actor", "date", "artifact"],
                )?;
                dim.maintainer_decision = Some((
                    req_s(m, "actor", &mc)?,
                    req_s(m, "date", &mc)?,
                    art_ref(&req_s(m, "artifact", &mc)?, &mc)?,
                ));
            }
        }
        r.dimensions.push((name.to_string(), dim));
    }

    r.scope = strs(y, "scope", ctx)?;
    if r.scope.is_empty() {
        return Err("record: scope must state at least one scope line".into());
    }
    let dim_names: BTreeSet<&str> = names.iter().copied().collect();
    let items = |key: &str, statuses: &[&str]| -> R<Vec<Item>> {
        let mut out: Vec<Item> = vec![];
        for (i, f) in seq(y, key, ctx)?.iter().enumerate() {
            let c = format!("{key}[{i}]");
            keyset(
                f,
                &c,
                &["id", "summary", "refs", "status"],
                &["id", "summary", "status"],
            )?;
            let it = Item {
                id: req_s(f, "id", &c)?,
                summary: req_s(f, "summary", &c)?,
                refs: strs(f, "refs", &c)?,
                status: req_s(f, "status", &c)?,
            };
            one_of(&it.status, statuses, "status", &c)?;
            for x in &it.refs {
                if !gate_ids.contains(x) && !dim_names.contains(x.as_str()) {
                    return Err(format!("{c}: ref `{x}` names no gate or dimension"));
                }
            }
            if out.iter().any(|o| o.id == it.id) {
                return Err(format!("{c}: duplicate id `{}`", it.id));
            }
            out.push(it);
        }
        Ok(out)
    };
    r.findings = items("findings", &["open", "resolved"])?;
    r.obligations = items("obligations", &["open", "discharged"])?;

    let p = &y["provenance"];
    keyset(
        p,
        "provenance",
        &["authenticated", "mechanism", "note"],
        &["authenticated", "mechanism"],
    )?;
    r.authenticated = match &p["authenticated"] {
        Yaml::Boolean(b) => *b,
        _ => return Err("provenance: authenticated must be true or false".into()),
    };
    r.provenance_mechanism = req_s(p, "mechanism", "provenance")?;
    r.provenance_note = opt_s(p, "note", "provenance")?;
    Ok(r)
}

// ---------------------------------------------------------------------------
// Evidence parsers (pure; also used by tests). Each returns Err on any line
// it cannot account for, so unparsed content never passes silently.

/// `sha256sum` output: `HASH  PATH` or `HASH *PATH`, one per line.
pub fn parse_sha256_list(text: &str) -> R<Vec<(String, String)>> {
    let mut out = vec![];
    for (i, l) in text.lines().enumerate() {
        if l.trim().is_empty() {
            continue;
        }
        let (h, rest) = l.split_at(l.len().min(64));
        let p = rest
            .strip_prefix("  ")
            .or_else(|| rest.strip_prefix(" *"))
            .ok_or_else(|| format!("line {}: not `HASH  PATH`", i + 1))?;
        if !is_hex(h, 64) || p.is_empty() {
            return Err(format!("line {}: not `HASH  PATH`", i + 1));
        }
        out.push((h.to_string(), p.to_string()));
    }
    Ok(out)
}

/// One declaration name per line; blank lines and `#` comments skipped.
pub fn parse_decl_list(text: &str) -> Vec<String> {
    text.lines()
        .map(str::trim)
        .filter(|l| !l.is_empty() && !l.starts_with('#'))
        .map(String::from)
        .collect()
}

/// Lean `#print axioms` output: entries `'NAME' depends on axioms: [A, B]`
/// (the list may wrap) or `'NAME' does not depend on any axioms`.
pub fn parse_axiom_report(text: &str) -> R<Vec<(String, Vec<String>)>> {
    let mut entries: Vec<String> = vec![];
    for (i, l) in text.lines().enumerate() {
        if l.starts_with('\'') {
            entries.push(l.to_string());
        } else if let Some(e) = entries.last_mut() {
            e.push(' ');
            e.push_str(l.trim());
        } else if !l.trim().is_empty() {
            return Err(format!(
                "line {}: text before the first axiom report",
                i + 1
            ));
        }
    }
    let mut out = vec![];
    for e in entries {
        let e = e.trim_end();
        let rest = &e[1..];
        let q = rest
            .find('\'')
            .ok_or_else(|| format!("unterminated name in `{e}`"))?;
        let name = &rest[..q];
        let tail = &rest[q + 1..];
        if name.is_empty() || name.chars().any(char::is_whitespace) {
            return Err(format!("invalid declaration name in `{e}`"));
        }
        if tail == " does not depend on any axioms" {
            out.push((name.to_string(), vec![]));
        } else if let Some(list) = tail
            .strip_prefix(" depends on axioms: [")
            .and_then(|t| t.strip_suffix(']'))
        {
            let axs: Vec<String> = list
                .split(',')
                .map(|a| a.trim().to_string())
                .filter(|a| !a.is_empty())
                .collect();
            if axs.is_empty() || axs.iter().any(|a| a.contains(char::is_whitespace)) {
                return Err(format!("unparsed axiom list in `{e}`"));
            }
            out.push((name.to_string(), axs));
        } else {
            return Err(format!("unparsed axiom report `{e}`"));
        }
    }
    Ok(out)
}

/// The elaborated statement record (`#check @NAME` / `#print DEF` output):
/// a block starts at an unindented line `NAME : …` or `def NAME : …` and runs
/// to the next block start. Returns (name, exact block text).
pub fn parse_statement_blocks(text: &str) -> R<Vec<(String, String)>> {
    let start_name = |l: &str| -> Option<String> {
        if l.starts_with(char::is_whitespace) {
            return None;
        }
        let body = l.strip_prefix("def ").unwrap_or(l);
        let sp = body.find(' ')?;
        let (n, rest) = body.split_at(sp);
        (rest.starts_with(" : ") && !n.is_empty() && !n.contains(':')).then(|| n.to_string())
    };
    let mut out: Vec<(String, String)> = vec![];
    for (i, l) in text.split_inclusive('\n').enumerate() {
        if let Some(n) = start_name(l.trim_end_matches('\n')) {
            out.push((n, l.to_string()));
        } else if let Some((_, b)) = out.last_mut() {
            b.push_str(l);
        } else if !l.trim().is_empty() {
            return Err(format!("line {}: text before the first statement", i + 1));
        }
    }
    Ok(out)
}

/// Package revisions from a Lake manifest (`packages[].name`, `.rev`).
pub fn parse_lake_manifest(text: &str) -> R<Vec<(String, String)>> {
    let docs = yaml_rust2::YamlLoader::load_from_str(text).map_err(|e| e.to_string())?;
    let doc = docs.first().ok_or("empty manifest")?;
    let Yaml::Array(ps) = &doc["packages"] else {
        return Err("manifest has no `packages` list".into());
    };
    ps.iter()
        .map(|p| match (&p["name"], &p["rev"]) {
            (Yaml::String(n), Yaml::String(r)) => Ok((n.clone(), r.clone())),
            _ => Err("a package lacks `name` or `rev`".to_string()),
        })
        .collect()
}

// ---------------------------------------------------------------------------
// Reading evidence.

/// Resolve `rel` under `root`: plain components, no symbolic link at any
/// level, a regular file at the end, at most MAX_ARTIFACT_BYTES.
pub fn evidence_file(root: &Path, rel: &str) -> Result<PathBuf, (Class, String)> {
    let shown = rel.escape_debug().to_string();
    if !plain_rel(rel) {
        return Err((
            Class::Malformed,
            format!("`{shown}`: not a repository-relative path of plain components"),
        ));
    }
    let mut cur = root.to_path_buf();
    for c in Path::new(rel).components() {
        cur.push(c);
        match std::fs::symlink_metadata(&cur) {
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => {
                return Err((Class::Missing, format!("`{shown}`: not found")))
            }
            Err(e) => return Err((Class::Missing, format!("`{shown}`: {}", e.kind()))),
            Ok(m) if m.file_type().is_symlink() => {
                return Err((
                    Class::Malformed,
                    format!("`{shown}` passes through a symbolic link; evidence is read only from regular files"),
                ))
            }
            Ok(_) => {}
        }
    }
    let m = std::fs::symlink_metadata(&cur).map_err(|e| (Class::Missing, e.to_string()))?;
    if !m.is_file() {
        return Err((Class::Malformed, format!("`{shown}` is not a regular file")));
    }
    if m.len() > MAX_ARTIFACT_BYTES {
        return Err((
            Class::Malformed,
            format!("`{shown}` exceeds {MAX_ARTIFACT_BYTES} bytes"),
        ));
    }
    Ok(cur)
}

/// The state of one artifact after reading.
#[derive(Clone, Debug)]
pub struct ArtifactState {
    pub actual_sha256: Option<String>,
    pub bytes: Option<Vec<u8>>,
    pub class: Class,
}

impl ArtifactState {
    fn verified(&self) -> bool {
        self.class == Class::Consistent
    }
    fn text(&self) -> Option<&str> {
        self.bytes
            .as_deref()
            .and_then(|b| std::str::from_utf8(b).ok())
    }
}

// ---------------------------------------------------------------------------
// Validation.

pub struct Validation {
    pub record_path: String,
    pub record: Option<Record>,
    pub findings: Vec<Finding>,
    pub artifacts: BTreeMap<String, ArtifactState>,
    /// (gate id, outcome) for every recheck performed.
    pub rechecks: Vec<(String, String)>,
}

impl Validation {
    pub fn class(&self) -> Class {
        self.findings
            .iter()
            .map(|f| f.class)
            .max()
            .unwrap_or(Class::Consistent)
    }
    pub fn exit(&self) -> i32 {
        self.class().exit()
    }
    fn add(&mut self, class: Class, at: &str, message: impl Into<String>) {
        self.findings.push(Finding {
            class,
            at: at.to_string(),
            message: message.into(),
        });
    }
}

fn level_rank(l: &str) -> usize {
    LEVELS.iter().position(|x| *x == l).unwrap_or(0)
}

/// Validate one record. `record` is a repository-relative path under
/// `external/records/` ending in `.yaml`.
pub fn validate(root: &Path, record: &str) -> Validation {
    let mut v = Validation {
        record_path: record.to_string(),
        record: None,
        findings: vec![],
        artifacts: BTreeMap::new(),
        rechecks: vec![],
    };
    let prefix = format!("{RECORDS_DIR}/");
    if !record.starts_with(&prefix) || !record.ends_with(".yaml") {
        v.add(
            Class::Malformed,
            "record",
            format!(
                "`{}`: external records are `{RECORDS_DIR}/NAME.yaml`",
                record.escape_debug()
            ),
        );
        return v;
    }
    let path = match evidence_file(root, record) {
        Ok(p) => p,
        Err((c, m)) => {
            v.add(c, "record", m);
            return v;
        }
    };
    let rec = match load_yaml(&path).and_then(|y| parse_record(&y)) {
        Ok(r) => r,
        Err(e) => {
            v.add(Class::Malformed, "record", e);
            return v;
        }
    };
    check_record(root, &rec, &mut v);
    v.record = Some(rec);
    v
}

fn check_record(root: &Path, r: &Record, v: &mut Validation) {
    // 1. Authority and provenance.
    if r.authority != AUTHORITY {
        v.add(
            Class::Unsupported,
            "rlt_authority",
            format!(
                "`{}` is refused: an external record holds `{AUTHORITY}`; it is never a native RLT theorem, citation target or registered axiom set",
                r.authority
            ),
        );
    }
    if r.authenticated {
        v.add(
            Class::Unsupported,
            "provenance",
            "authenticated provenance is claimed, but this registry has no authentication mechanism (no signature or attestation is checked)",
        );
    }

    // 2. Source identity: the evidence root names the record's commit.
    let er = format!("{EVIDENCE_DIR}/");
    match r
        .evidence_root
        .strip_prefix(&er)
        .map(|t| t.split('/').collect::<Vec<_>>())
    {
        Some(parts) if parts.len() == 2 && plain_id(parts[0], "slug", "").is_ok() => {
            if parts[1] != r.commit {
                v.add(
                    Class::Mismatched,
                    "source.commit",
                    format!(
                        "evidence_root names commit `{}`; source.commit is `{}`",
                        parts[1], r.commit
                    ),
                );
            }
        }
        _ => v.add(
            Class::Malformed,
            "evidence_root",
            format!("must be `{EVIDENCE_DIR}/SLUG/COMMIT`"),
        ),
    }

    // 3. Artifacts: present, regular, hashed once.
    for a in &r.artifacts {
        let rel = format!("{}/{}", r.evidence_root, a.path);
        let st = match evidence_file(root, &rel) {
            Err((c, m)) => {
                v.add(c, &format!("artifact {}", a.id), m);
                ArtifactState {
                    actual_sha256: None,
                    bytes: None,
                    class: c,
                }
            }
            Ok(p) => match std::fs::read(&p) {
                Err(e) => {
                    v.add(Class::Missing, &format!("artifact {}", a.id), e.to_string());
                    ArtifactState {
                        actual_sha256: None,
                        bytes: None,
                        class: Class::Missing,
                    }
                }
                Ok(bytes) => {
                    let h = sha256_hex(&bytes);
                    let class = if h == a.sha256 {
                        Class::Consistent
                    } else {
                        v.add(
                            Class::Mismatched,
                            &format!("artifact {}", a.id),
                            format!("`{}` has SHA-256 {h}; the record pins {}", a.path, a.sha256),
                        );
                        Class::Mismatched
                    };
                    ArtifactState {
                        actual_sha256: Some(h),
                        bytes: Some(bytes),
                        class,
                    }
                }
            },
        };
        v.artifacts.insert(a.id.clone(), st);
    }

    // 4. Gates.
    let gate = |id: &str| r.gates.iter().find(|g| g.id == id);
    let open_refs: BTreeSet<&str> = r
        .obligations
        .iter()
        .filter(|o| o.status == "open")
        .flat_map(|o| o.refs.iter().map(String::as_str))
        .collect();
    for g in &r.gates {
        let at = format!("gate {}", g.id);
        if g.result == "pass" {
            if let Some((t, _)) = g.required_tools.iter().find(|(_, o)| o == "unavailable") {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!(
                        "result `pass` with required tool `{t}` unavailable: a PASS line or exit status cannot stand for a check whose tool did not run"
                    ),
                );
            }
        }
        if g.result == "void" {
            if g.void_reason.is_none() {
                v.add(Class::Malformed, &at, "a void gate states its void_reason");
            }
            if !r.findings.iter().any(|f| f.refs.contains(&g.id)) {
                v.add(
                    Class::Unsupported,
                    &at,
                    "a void gate is referenced by a recorded finding that explains it",
                );
            }
        }
        match g.level.as_str() {
            "reported" => {
                if g.reported_by.is_none() {
                    v.add(Class::Malformed, &at, "level `reported` names reported_by");
                }
            }
            "committed" => {
                if g.artifacts.is_empty() {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "level `committed` requires at least one pinned artifact",
                    );
                }
            }
            "rechecked" => {
                if !RECHECKABLE.contains(&g.kind.as_str()) {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!(
                            "level `rechecked` for kind `{}`: this registry rechecks only {}",
                            g.kind,
                            RECHECKABLE.join(", ")
                        ),
                    );
                }
            }
            "reproduced" => check_reproduced(r, g, v),
            _ => {}
        }
        if g.level == "rechecked" && RECHECKABLE.contains(&g.kind.as_str()) {
            recheck(r, g, v);
        }
    }

    // 5. Dimensions.
    for (name, d) in &r.dimensions {
        let at = format!("dimension {name}");
        let kinds = DIMENSIONS
            .iter()
            .find(|(n, _)| n == name)
            .and_then(|(_, k)| *k);
        let basis_gates: Vec<&Gate> = d.basis.iter().filter_map(|b| gate(b)).collect();
        let check_basis_pass = |v: &mut Validation| {
            for g in &basis_gates {
                if g.result != "pass" {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!(
                            "basis gate {} has result `{}`; only passing gates support a status",
                            g.id, g.result
                        ),
                    );
                }
            }
        };
        if let Some(kinds) = kinds {
            if !EVIDENCE_STATUS.contains(&d.status.as_str()) {
                bad_status(v, &at, &d.status, EVIDENCE_STATUS);
                continue;
            }
            if d.status == "not-claimed" {
                if !d.basis.is_empty() {
                    v.add(Class::Malformed, &at, "`not-claimed` takes no basis");
                }
                continue;
            }
            if basis_gates.is_empty() {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!("status `{}` claimed with no basis gate", d.status),
                );
                continue;
            }
            check_basis_pass(v);
            for g in &basis_gates {
                if !kinds.contains(&g.kind.as_str()) {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!(
                            "gate {} (kind `{}`) cannot support {name}; admissible kinds: {}",
                            g.id,
                            g.kind,
                            kinds.join(", ")
                        ),
                    );
                }
            }
            if name == "proof_kernel_verification"
                && !basis_gates
                    .iter()
                    .any(|g| g.kind == "build" || g.kind == "replay")
            {
                v.add(
                    Class::Unsupported,
                    &at,
                    "proof-kernel verification needs a build or replay gate: an axiom report alone records dependencies, not kernel acceptance",
                );
            }
            let floor = basis_gates
                .iter()
                .map(|g| level_rank(&g.level))
                .min()
                .unwrap_or(0);
            if level_rank(&d.status) > floor {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!(
                        "status `{}` exceeds the weakest basis level `{}`",
                        d.status, LEVELS[floor]
                    ),
                );
            }
            continue;
        }
        match name.as_str() {
            "physical_observation" => {
                if !PHYSICAL_STATUS.contains(&d.status.as_str()) {
                    bad_status(v, &at, &d.status, PHYSICAL_STATUS);
                    continue;
                }
                if d.status == "evidence-submitted" {
                    if basis_gates.is_empty() {
                        v.add(
                            Class::Unsupported,
                            &at,
                            "evidence-submitted with no physical-measurement gate",
                        );
                    }
                    for g in &basis_gates {
                        if g.kind != "physical-measurement" || g.artifacts.is_empty() {
                            v.add(
                                Class::Unsupported,
                                &at,
                                format!(
                                    "gate {} (kind `{}`) is not a physical measurement with pinned evidence; mathematical verification never establishes physical observation",
                                    g.id, g.kind
                                ),
                            );
                        }
                    }
                    check_basis_pass(v);
                } else if !d.basis.is_empty() {
                    v.add(
                        Class::Malformed,
                        &at,
                        format!("`{}` takes no basis", d.status),
                    );
                }
            }
            "research_acceptance" => {
                if !RESEARCH_STATUS.contains(&d.status.as_str()) {
                    bad_status(v, &at, &d.status, RESEARCH_STATUS);
                    continue;
                }
                if d.status != "accepted" {
                    continue;
                }
                if d.authority.is_none() || d.date.is_none() {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "acceptance names its authority and date",
                    );
                }
                if basis_gates.is_empty() || d.requires.is_empty() {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "acceptance states its requirements and the gates that meet them",
                    );
                }
                check_basis_pass(v);
                for q in &d.requires {
                    let met = basis_gates.iter().any(|g| {
                        g.result == "pass"
                            && match q.as_str() {
                                "independent-replay" => {
                                    g.kind == "replay" && g.independence == "independent"
                                }
                                "rlt-review" => g.kind == "review",
                                _ => false,
                            }
                    });
                    if !met {
                        v.add(
                            Class::Unsupported,
                            &at,
                            format!("requirement `{q}` is met by no passing basis gate of the required kind and independence"),
                        );
                    }
                }
                for g in &basis_gates {
                    if g.level == "reported" && !open_refs.contains(g.id.as_str()) {
                        v.add(
                            Class::Unsupported,
                            &at,
                            format!(
                                "basis gate {} is only reported; an open obligation must reference it until its evidence is pinned",
                                g.id
                            ),
                        );
                    }
                }
            }
            "upstream_contribution" => {
                if !UPSTREAM_STATUS.contains(&d.status.as_str()) {
                    bad_status(v, &at, &d.status, UPSTREAM_STATUS);
                    continue;
                }
                if d.status != "not-submitted"
                    && (d.pull_request.is_none() || d.head_commit.is_none() || d.observed.is_none())
                {
                    v.add(
                        Class::Malformed,
                        &at,
                        "a submitted contribution names pull_request, head_commit and observed",
                    );
                }
                if let Some(h) = &d.head_commit {
                    if h != &r.commit {
                        v.add(
                            Class::Mismatched,
                            &at,
                            format!(
                                "head_commit `{h}` differs from source.commit `{}`",
                                r.commit
                            ),
                        );
                    }
                }
                if matches!(d.status.as_str(), "accepted" | "merged") {
                    match &d.maintainer_decision {
                        None => v.add(
                            Class::Unsupported,
                            &at,
                            format!(
                                "status `{}` requires a maintainer decision with pinned evidence; submission is not acceptance",
                                d.status
                            ),
                        ),
                        Some((_, _, a)) => {
                            if !v.artifacts.get(a).is_some_and(ArtifactState::verified) {
                                v.add(
                                    Class::Unsupported,
                                    &at,
                                    format!("maintainer decision artifact `{a}` is not verified"),
                                );
                            }
                        }
                    }
                }
            }
            _ => {}
        }
    }

    // 6. Obligations reference only what exists (checked at parse); a
    //    discharged obligation cannot reference a reported-only gate that is
    //    still the sole basis of acceptance (covered above via open_refs).
}

fn bad_status(v: &mut Validation, at: &str, status: &str, allowed: &[&str]) {
    if PROMOTION_WORDS.contains(&status) {
        v.add(
            Class::Unsupported,
            at,
            format!(
                "status `{status}` is an establishment judgment this registry cannot record; admissible: {}",
                allowed.join(", ")
            ),
        );
    } else {
        v.add(
            Class::Malformed,
            at,
            format!("status `{status}` is not one of: {}", allowed.join(", ")),
        );
    }
}

fn check_reproduced(r: &Record, g: &Gate, v: &mut Validation) {
    let at = format!("gate {}", g.id);
    if !matches!(g.kind.as_str(), "replay" | "reference-comparison") {
        v.add(
            Class::Unsupported,
            &at,
            format!(
                "level `reproduced` applies to replay or reference-comparison gates, not `{}`",
                g.kind
            ),
        );
        return;
    }
    let Some(p) = g
        .replay
        .as_ref()
        .and_then(|id| r.replays.iter().find(|x| &x.id == id))
    else {
        v.add(
            Class::Unsupported,
            &at,
            "level `reproduced` requires a replay entry with a pinned transcript and regenerated artifact hashes",
        );
        return;
    };
    if p.independence != "independent" || g.independence != "independent" {
        v.add(
            Class::Unsupported,
            &at,
            "level `reproduced` requires an independent operator",
        );
    }
    if !v
        .artifacts
        .get(&p.transcript)
        .is_some_and(ArtifactState::verified)
    {
        v.add(
            Class::Unsupported,
            &at,
            format!(
                "replay {}: transcript `{}` is not a verified artifact",
                p.id, p.transcript
            ),
        );
    }
    if p.regenerated.is_empty() {
        v.add(
            Class::Unsupported,
            &at,
            format!("replay {} lists no regenerated artifacts", p.id),
        );
    }
    for (a, h) in &p.regenerated {
        match v.artifacts.get(a).and_then(|s| s.actual_sha256.clone()) {
            Some(actual) if &actual == h => {}
            Some(actual) => v.add(
                Class::Mismatched,
                &at,
                format!(
                    "replay {}: regenerated `{a}` has SHA-256 {h}; the reference has {actual}",
                    p.id
                ),
            ),
            None => {}
        }
    }
}

/// The verified text of an artifact, or a finding explaining why the recheck
/// cannot run.
fn art_text<'a>(
    v: &'a Validation,
    id: Option<&String>,
    gate: &str,
    what: &str,
) -> Result<&'a str, (Class, String)> {
    let Some(id) = id else {
        return Err((
            Class::Unsupported,
            format!(
                "gate {gate}: recheck needs the {what} artifact, which the record does not name"
            ),
        ));
    };
    let st = &v.artifacts[id];
    if !st.verified() {
        return Err((
            Class::Unsupported,
            format!(
                "gate {gate}: {what} artifact `{id}` is not verified, so the recheck cannot run"
            ),
        ));
    }
    st.text().ok_or((
        Class::Mismatched,
        format!("gate {gate}: {what} artifact `{id}` is not UTF-8 text"),
    ))
}

fn recheck(r: &Record, g: &Gate, v: &mut Validation) {
    let at = format!("gate {}", g.id);
    let mut problems: Vec<(Class, String)> = vec![];
    let mut outcome = String::new();
    match g.kind.as_str() {
        "source-identity" | "toolchain-pins" => {
            let lists: Vec<&Artifact> = r
                .artifacts
                .iter()
                .filter(|a| g.artifacts.contains(&a.id) && a.role == "sha256-list")
                .collect();
            let identity_only = g.kind == "toolchain-pins" && r.toolchain.is_some();
            if lists.is_empty() && !identity_only {
                problems.push((
                    Class::Unsupported,
                    "recheck needs a sha256-list artifact (or, for toolchain-pins, a toolchain block)".into(),
                ));
            }
            let mut matched = 0;
            for l in lists {
                let text = match art_text(v, Some(&l.id), &g.id, "sha256-list") {
                    Ok(t) => t,
                    Err(e) => {
                        problems.push(e);
                        continue;
                    }
                };
                let entries = match parse_sha256_list(text) {
                    Ok(e) => e,
                    Err(e) => {
                        problems.push((Class::Mismatched, format!("{}: {e}", l.id)));
                        continue;
                    }
                };
                let base = l.list_base.clone().unwrap_or_else(|| ".".into());
                for (h, p) in entries {
                    let full = if base == "." {
                        p.clone()
                    } else {
                        format!("{base}/{p}")
                    };
                    match r.artifacts.iter().find(|a| a.path == full) {
                        None => problems.push((
                            Class::Unsupported,
                            format!("{} lists `{p}`, which the record does not pin, so it cannot be rechecked", l.id),
                        )),
                        Some(a) if !g.artifacts.contains(&a.id) => problems.push((
                            Class::Unsupported,
                            format!("{} lists `{p}` (artifact {}), which the gate does not cite", l.id, a.id),
                        )),
                        Some(a) => match v.artifacts[&a.id].actual_sha256.as_deref() {
                            Some(x) if x == h => matched += 1,
                            Some(x) => problems.push((
                                Class::Mismatched,
                                format!("{} lists {h} for `{p}`; the artifact has {x}", l.id),
                            )),
                            None => {}
                        },
                    }
                }
            }
            outcome = if identity_only && matched == 0 {
                "no hash list".to_string()
            } else {
                format!("{matched} listed hash(es) equal the pinned artifacts")
            };
            if g.kind == "toolchain-pins" {
                if let Some(tc) = &r.toolchain {
                    if let (Some(lean), Some(_)) = (&tc.lean, &tc.toolchain_artifact) {
                        match art_text(v, tc.toolchain_artifact.as_ref(), &g.id, "toolchain") {
                            Ok(t) if t.trim() == lean => {
                                outcome.push_str("; toolchain identity equal")
                            }
                            Ok(t) => problems.push((
                                Class::Mismatched,
                                format!(
                                    "toolchain artifact reads `{}`; the record says `{lean}`",
                                    t.trim()
                                ),
                            )),
                            Err(e) => problems.push(e),
                        }
                    }
                    if !tc.dependencies.is_empty() {
                        match art_text(
                            v,
                            tc.manifest_artifact.as_ref(),
                            &g.id,
                            "dependency manifest",
                        )
                        .map(|t| parse_lake_manifest(t).map_err(|e| (Class::Mismatched, e)))
                        {
                            Ok(Ok(pkgs)) => {
                                let got: BTreeMap<_, _> = pkgs.into_iter().collect();
                                let want: BTreeMap<_, _> =
                                    tc.dependencies.iter().cloned().collect();
                                if got == want {
                                    let _ = write!(
                                        outcome,
                                        "; {} dependency revisions equal",
                                        want.len()
                                    );
                                } else {
                                    problems.push((
                                        Class::Mismatched,
                                        "dependency revisions differ from the pinned manifest"
                                            .into(),
                                    ));
                                }
                            }
                            Ok(Err(e)) | Err(e) => problems.push(e),
                        }
                    }
                }
            }
        }
        "declaration-set" | "axiom-policy" | "statement-record" => {
            let Some(d) = &r.declarations else {
                problems.push((
                    Class::Unsupported,
                    "recheck needs a declarations block".into(),
                ));
                finish(v, &at, g, problems, outcome);
                return;
            };
            let names: Vec<&str> = d.items.iter().map(|i| i.name.as_str()).collect();
            let name_set: BTreeSet<&str> = names.iter().copied().collect();
            match g.kind.as_str() {
                "declaration-set" => {
                    match art_text(v, d.expected_artifact.as_ref(), &g.id, "declaration-list") {
                        Ok(t) => {
                            let exp = parse_decl_list(t);
                            let exp_set: BTreeSet<&str> = exp.iter().map(String::as_str).collect();
                            if exp_set.len() != exp.len() {
                                problems.push((
                                    Class::Mismatched,
                                    "the expected list repeats a declaration".into(),
                                ));
                            }
                            set_diff(
                                &mut problems,
                                "expected list",
                                &exp_set,
                                "record",
                                &name_set,
                            );
                        }
                        Err(e) => problems.push(e),
                    }
                    match art_text(v, d.axiom_report_artifact.as_ref(), &g.id, "axiom-report")
                        .map(|t| parse_axiom_report(t).map_err(|e| (Class::Mismatched, e)))
                    {
                        Ok(Ok(rep)) => {
                            let rn: Vec<&str> = rep.iter().map(|(n, _)| n.as_str()).collect();
                            let rs: BTreeSet<&str> = rn.iter().copied().collect();
                            if rs.len() != rn.len() {
                                problems.push((
                                    Class::Mismatched,
                                    "the axiom report audits a declaration twice".into(),
                                ));
                            }
                            set_diff(&mut problems, "axiom report", &rs, "record", &name_set);
                        }
                        Ok(Err(e)) | Err(e) => problems.push(e),
                    }
                    outcome = format!(
                        "{} declarations; record, expected list and axiom report name the same set, each once",
                        names.len()
                    );
                }
                "axiom-policy" => {
                    let allowed: BTreeSet<&str> =
                        d.allowed_axioms.iter().map(String::as_str).collect();
                    match art_text(v, d.axiom_report_artifact.as_ref(), &g.id, "axiom-report")
                        .map(|t| parse_axiom_report(t).map_err(|e| (Class::Mismatched, e)))
                    {
                        Ok(Ok(rep)) => {
                            let rep: BTreeMap<&str, BTreeSet<&str>> = rep
                                .iter()
                                .map(|(n, a)| (n.as_str(), a.iter().map(String::as_str).collect()))
                                .collect();
                            let mut within = 0;
                            for it in &d.items {
                                let Some(observed) = rep.get(it.name.as_str()) else {
                                    problems.push((
                                        Class::Mismatched,
                                        format!("`{}` is absent from the axiom report", it.name),
                                    ));
                                    continue;
                                };
                                match &it.axioms {
                                    None => problems.push((
                                        Class::Unsupported,
                                        format!(
                                            "`{}`: the record states no observed axioms",
                                            it.name
                                        ),
                                    )),
                                    Some(ax) => {
                                        let rec: BTreeSet<&str> =
                                            ax.iter().map(String::as_str).collect();
                                        if &rec != observed {
                                            problems.push((
                                                Class::Mismatched,
                                                format!("`{}`: the record lists {:?}; the report shows {:?}", it.name, rec, observed),
                                            ));
                                        }
                                    }
                                }
                                let bad: Vec<&&str> = observed.difference(&allowed).collect();
                                if bad.is_empty() {
                                    within += 1;
                                } else if g.result == "pass" {
                                    problems.push((
                                        Class::Unsupported,
                                        format!("`{}` depends on disallowed axiom(s) {bad:?}; the gate claims `pass`", it.name),
                                    ));
                                }
                            }
                            outcome = format!(
                                "{within} of {} declarations within {{{}}}",
                                d.items.len(),
                                d.allowed_axioms.join(", ")
                            );
                        }
                        Ok(Err(e)) | Err(e) => problems.push(e),
                    }
                }
                _ => {
                    match art_text(v, d.statement_artifact.as_ref(), &g.id, "statement-record")
                        .map(|t| parse_statement_blocks(t).map_err(|e| (Class::Mismatched, e)))
                    {
                        Ok(Ok(blocks)) => {
                            let mut by: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
                            for (n, b) in &blocks {
                                by.entry(n.as_str()).or_default().push(b.as_str());
                            }
                            let (mut pinned, mut gap) = (0, vec![]);
                            for it in &d.items {
                                let Some(h) = &it.statement_sha256 else {
                                    gap.push(it.name.as_str());
                                    continue;
                                };
                                match by.get(it.name.as_str()).map(Vec::as_slice) {
                                    Some([b]) => {
                                        let actual = sha256_hex(b.as_bytes());
                                        if &actual == h {
                                            pinned += 1;
                                        } else {
                                            problems.push((
                                                Class::Mismatched,
                                                format!("`{}`: elaborated statement has SHA-256 {actual}; the record pins {h}", it.name),
                                            ));
                                        }
                                    }
                                    Some(_) => problems.push((
                                        Class::Mismatched,
                                        format!("`{}` appears more than once in the statement record", it.name),
                                    )),
                                    None => problems.push((
                                        Class::Mismatched,
                                        format!("`{}` has a pinned statement but no block in the statement record", it.name),
                                    )),
                                }
                            }
                            outcome = format!(
                                "{pinned} of {} elaborated statements equal their pins",
                                d.items.len()
                            );
                            if !gap.is_empty() {
                                let _ = write!(
                                    outcome,
                                    "; without statement evidence: {}",
                                    gap.join(", ")
                                );
                                let acknowledged = r
                                    .obligations
                                    .iter()
                                    .any(|o| o.status == "open" && o.refs.contains(&g.id));
                                if !acknowledged {
                                    problems.push((
                                        Class::Unsupported,
                                        "declarations without statement evidence must be acknowledged by an open obligation referencing this gate".into(),
                                    ));
                                }
                            }
                        }
                        Ok(Err(e)) | Err(e) => problems.push(e),
                    }
                }
            }
        }
        _ => {}
    }
    finish(v, &at, g, problems, outcome);
}

fn set_diff(
    problems: &mut Vec<(Class, String)>,
    a_name: &str,
    a: &BTreeSet<&str>,
    b_name: &str,
    b: &BTreeSet<&str>,
) {
    let only_a: Vec<&&str> = a.difference(b).collect();
    let only_b: Vec<&&str> = b.difference(a).collect();
    if !only_a.is_empty() {
        problems.push((
            Class::Mismatched,
            format!("in the {a_name} but not the {b_name}: {only_a:?}"),
        ));
    }
    if !only_b.is_empty() {
        problems.push((
            Class::Mismatched,
            format!("in the {b_name} but not the {a_name}: {only_b:?}"),
        ));
    }
}

fn finish(v: &mut Validation, at: &str, g: &Gate, problems: Vec<(Class, String)>, outcome: String) {
    if problems.is_empty() {
        v.rechecks
            .push((g.id.clone(), format!("{}: {outcome}", g.kind)));
    } else {
        v.rechecks.push((
            g.id.clone(),
            format!(
                "{}: recheck disagrees ({} problem(s))",
                g.kind,
                problems.len()
            ),
        ));
        for (c, m) in problems {
            v.add(c, at, m);
        }
    }
}

// ---------------------------------------------------------------------------
// Listing.

/// Every `external/records/*.yaml`, sorted by file name. Entries that are not
/// regular `.yaml` files are reported as MALFORMED records.
pub fn list_records(root: &Path) -> Result<Vec<String>, String> {
    let dir = evidence_file_dir(root, RECORDS_DIR)?;
    let mut out = vec![];
    for e in std::fs::read_dir(dir).map_err(|e| format!("{RECORDS_DIR}: {}", e.kind()))? {
        let e = e.map_err(|e| e.to_string())?;
        let name = e.file_name().to_string_lossy().to_string();
        out.push(format!("{RECORDS_DIR}/{name}"));
    }
    out.sort();
    Ok(out)
}

fn evidence_file_dir(root: &Path, rel: &str) -> Result<PathBuf, String> {
    let mut cur = root.to_path_buf();
    for c in Path::new(rel).components() {
        cur.push(c);
        let m = std::fs::symlink_metadata(&cur).map_err(|e| format!("{rel}: {}", e.kind()))?;
        if m.file_type().is_symlink() || !m.is_dir() {
            return Err(format!(
                "{rel}: must be a directory with no symbolic link on the way"
            ));
        }
    }
    Ok(cur)
}

// ---------------------------------------------------------------------------
// Rendering.

fn row(t: &mut String, label: &str, value: &str) {
    let _ = writeln!(t, "{label:<16}{value}");
}

fn dim_status<'a>(r: &'a Record, name: &str) -> &'a str {
    r.dimensions
        .iter()
        .find(|(n, _)| n == name)
        .map(|(_, d)| d.status.as_str())
        .unwrap_or("?")
}

pub fn render_text(v: &Validation, full: bool) -> String {
    let mut t = String::new();
    row(&mut t, "record", &v.record_path);
    if let Some(r) = &v.record {
        row(&mut t, "id", &r.id);
        row(&mut t, "format", FORMAT);
        row(&mut t, "title", &r.title);
        row(
            &mut t,
            "authority",
            &format!(
                "{} — never a native RLT theorem, citation target or registered axiom set",
                r.authority
            ),
        );
        row(&mut t, "research spec", &r.spec_id);
        row(
            &mut t,
            "source",
            &format!("{} @ {}", r.repository, r.commit),
        );
        if let Some((br, bc)) = &r.baseline {
            row(&mut t, "baseline", &format!("{br} @ {bc}"));
        }
        let verified = v.artifacts.values().filter(|s| s.verified()).count();
        row(
            &mut t,
            "artifacts",
            &format!(
                "{verified} of {} verified (SHA-256, offline)",
                r.artifacts.len()
            ),
        );
        if let Some(d) = &r.declarations {
            let o = |k: &str| d.items.iter().filter(|i| i.origin == k).count();
            row(
                &mut t,
                "declarations",
                &format!(
                    "{} ({} research, {} upstream, {} test); allowed axioms {{{}}}",
                    d.items.len(),
                    o("research"),
                    o("upstream"),
                    o("test"),
                    d.allowed_axioms.join(", ")
                ),
            );
        }
        if full {
            let _ = writeln!(t);
            let _ = writeln!(t, "dimensions");
            for (n, d) in &r.dimensions {
                let basis = if d.basis.is_empty() {
                    String::new()
                } else {
                    format!(" ← {}", d.basis.join(", "))
                };
                let _ = writeln!(t, "  {n:<32}{}{basis}", d.status);
                if let Some(s) = &d.scope {
                    let _ = writeln!(t, "  {:<32}scope: {s}", "");
                }
            }
            let _ = writeln!(t);
            let _ = writeln!(t, "gates");
            for g in &r.gates {
                let _ = writeln!(
                    t,
                    "  {:<14}{:<30}{:<8}{:<11}{}",
                    g.id, g.kind, g.result, g.level, g.independence
                );
                let _ = writeln!(t, "  {:<14}{}", "", g.summary);
                for (tool, o) in &g.required_tools {
                    let _ = writeln!(t, "  {:<14}tool {tool}: {o}", "");
                }
                if let Some(x) = &g.void_reason {
                    let _ = writeln!(t, "  {:<14}void: {x}", "");
                }
            }
            if !r.findings.is_empty() {
                let _ = writeln!(t);
                let _ = writeln!(t, "recorded findings");
                for f in &r.findings {
                    let _ = writeln!(t, "  {:<14}{:<10}{}", f.id, f.status, f.summary);
                }
            }
            let _ = writeln!(t);
            let _ = writeln!(t, "obligations");
            for o in &r.obligations {
                let _ = writeln!(t, "  {:<14}{:<11}{}", o.id, o.status, o.summary);
            }
            let _ = writeln!(t);
            let _ = writeln!(t, "scope");
            for s in &r.scope {
                let _ = writeln!(t, "  - {s}");
            }
            row(
                &mut t,
                "provenance",
                &format!(
                    "authenticated: {} (mechanism: {})",
                    r.authenticated, r.provenance_mechanism
                ),
            );
            let _ = writeln!(t);
        }
    }
    for (g, o) in &v.rechecks {
        row(&mut t, "recheck", &format!("{g} {o}"));
    }
    if v.findings.is_empty() {
        row(&mut t, "findings", "none");
    } else {
        for f in &v.findings {
            row(
                &mut t,
                "finding",
                &format!("{} {}: {}", f.class.word(), f.at, f.message),
            );
        }
    }
    let c = v.class();
    row(
        &mut t,
        "verdict",
        &format!("{} — {}", c.word(), c.meaning()),
    );
    row(&mut t, "exit", &c.exit().to_string());
    t
}

pub fn to_json(v: &Validation) -> Json {
    let s = |x: &str| Json::Str(x.to_string());
    let strs = |xs: &[String]| Json::Arr(xs.iter().map(|x| s(x)).collect());
    let mut o: Vec<(String, Json)> = vec![
        ("format".into(), s("rlt-external-validation/1")),
        ("record_path".into(), s(&v.record_path)),
    ];
    if let Some(r) = &v.record {
        o.push(("id".into(), s(&r.id)));
        o.push(("record_format".into(), s(FORMAT)));
        o.push(("rlt_authority".into(), s(&r.authority)));
        o.push(("research_spec".into(), s(&r.spec_id)));
        o.push((
            "source".into(),
            Json::Obj(vec![
                ("repository".into(), s(&r.repository)),
                ("commit".into(), s(&r.commit)),
            ]),
        ));
        o.push((
            "artifacts".into(),
            Json::Arr(
                r.artifacts
                    .iter()
                    .map(|a| {
                        let st = &v.artifacts[&a.id];
                        Json::Obj(vec![
                            ("id".into(), s(&a.id)),
                            ("path".into(), s(&a.path)),
                            ("pinned_sha256".into(), s(&a.sha256)),
                            (
                                "actual_sha256".into(),
                                st.actual_sha256.as_deref().map(s).unwrap_or(Json::Null),
                            ),
                            ("class".into(), s(st.class.word())),
                        ])
                    })
                    .collect(),
            ),
        ));
        o.push((
            "dimensions".into(),
            Json::Obj(
                r.dimensions
                    .iter()
                    .map(|(n, d)| {
                        (
                            n.clone(),
                            Json::Obj(vec![
                                ("status".into(), s(&d.status)),
                                ("basis".into(), strs(&d.basis)),
                            ]),
                        )
                    })
                    .collect(),
            ),
        ));
        o.push((
            "gates".into(),
            Json::Arr(
                r.gates
                    .iter()
                    .map(|g| {
                        Json::Obj(vec![
                            ("id".into(), s(&g.id)),
                            ("kind".into(), s(&g.kind)),
                            ("result".into(), s(&g.result)),
                            ("level".into(), s(&g.level)),
                            ("independence".into(), s(&g.independence)),
                        ])
                    })
                    .collect(),
            ),
        ));
        o.push((
            "obligations_open".into(),
            Json::Arr(
                r.obligations
                    .iter()
                    .filter(|x| x.status == "open")
                    .map(|x| s(&x.id))
                    .collect(),
            ),
        ));
        o.push((
            "provenance_authenticated".into(),
            Json::Bool(r.authenticated),
        ));
    }
    o.push((
        "rechecks".into(),
        Json::Arr(
            v.rechecks
                .iter()
                .map(|(g, x)| Json::Obj(vec![("gate".into(), s(g)), ("outcome".into(), s(x))]))
                .collect(),
        ),
    ));
    o.push((
        "findings".into(),
        Json::Arr(
            v.findings
                .iter()
                .map(|f| {
                    Json::Obj(vec![
                        ("class".into(), s(f.class.word())),
                        ("at".into(), s(&f.at)),
                        ("message".into(), s(&f.message)),
                    ])
                })
                .collect(),
        ),
    ));
    o.push(("verdict".into(), s(v.class().word())));
    o.push(("exit".into(), Json::Int(v.exit() as i64)));
    Json::Obj(o)
}

pub fn render_json(v: &Validation) -> String {
    let mut out = String::new();
    json_write(&to_json(v), 0, &mut out);
    out.push('\n');
    out
}

/// `rlt external list`: one line per record; exit is the most severe.
pub fn list_report(root: &Path) -> (String, i32) {
    let mut t = String::new();
    let files = match list_records(root) {
        Ok(f) => f,
        Err(e) => {
            row(&mut t, "error", &e);
            return (t, Class::Malformed.exit());
        }
    };
    let mut worst = Class::Consistent;
    for f in &files {
        let v = validate(root, f);
        let c = v.class();
        worst = worst.max(c);
        let (id, research, upstream) = match &v.record {
            Some(r) => (
                r.id.clone(),
                dim_status(r, "research_acceptance").to_string(),
                dim_status(r, "upstream_contribution").to_string(),
            ),
            None => ("-".into(), "-".into(), "-".into()),
        };
        let _ = writeln!(
            t,
            "{:<12}{:<34}research {:<10}upstream {:<14}{f}",
            c.word(),
            id,
            research,
            upstream
        );
    }
    let _ = writeln!(t, "{} record(s); exit {}", files.len(), worst.exit());
    (t, worst.exit())
}

/// `rlt external ...` dispatch. Returns (stdout, exit) or None for a usage
/// error.
pub fn run(root: &Path, args: &[String]) -> Option<(String, i32)> {
    let json = match (
        args.get(2).map(String::as_str),
        args.get(3).map(String::as_str),
    ) {
        (None, None) => false,
        (Some("--format"), Some("text")) => false,
        (Some("--format"), Some("json")) => true,
        _ => return None,
    };
    if args.len() > 4 {
        return None;
    }
    match args.first().map(String::as_str) {
        Some("list") if args.len() == 1 => Some(list_report(root)),
        Some(cmd @ ("inspect" | "validate")) if args.len() >= 2 => {
            let v = validate(root, &args[1]);
            let text = if json {
                render_json(&v)
            } else {
                render_text(&v, cmd == "inspect")
            };
            Some((text, v.exit()))
        }
        _ => None,
    }
}
