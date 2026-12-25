//! `rlt external` (RLT-EXT-001, hardened by RLT-EXT-001D): the external
//! verification registry, record format `rlt-external/2`.
//!
//! An external verification record describes evidence produced *outside*
//! RLT and keeps eight evidence and authority dimensions apart
//! (docs/RLT-EXT-001D-SPEC.md). Policy that records may narrow but never
//! expand lives in `external/registry.yaml`, whose SHA-256 is pinned here.
//!
//! Trust boundary. This module sits outside the trusted kernel and outside
//! every native authority path: it never calls the kernel, never yields a
//! `Theorem`, and nothing here is reachable from `check_inner`, the citation
//! loop, `load_axiom_set`, `rlt deps`, `rlt explain` or `rlt compose`. It
//! reads only regular files under `external/` (no network, no symbolic
//! links, no `..`), hashes the bytes it reads once, and executes nothing
//! named in a record.
//!
//! Evidence first (RLT-EXT-001D B1): every consistency check whose evidence
//! is pinned runs on every validation, whatever level a gate claims. A
//! claimed level decides only how far a status may be promoted.
//!
//! A CONSISTENT verdict says: the record is well formed and bound to its
//! registered source; every pinned artifact is present with its SHA-256;
//! every check the pinned evidence permits agrees; every claimed status is
//! backed by evidence of the kind and level the registry requires. It never
//! establishes mathematical truth, authenticated operator identity,
//! authenticated execution, implementation correspondence or physical
//! correspondence.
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

pub const FORMAT: &str = "rlt-external/2";
/// Superseded formats: refused, with a pointer to the revision.
pub const SUPERSEDED: &[&str] = &["rlt-external/1"];
pub const RECORDS_DIR: &str = "external/records";
pub const EVIDENCE_DIR: &str = "external/evidence";
pub const REPLAYS_DIR: &str = "external/replays";
pub const REGISTRY: &str = "external/registry.yaml";
pub const REGISTRY_FORMAT: &str = "rlt-external-registry/1";
/// SHA-256 of `external/registry.yaml`. A policy change edits both.
pub const PINNED_EXTERNAL_REGISTRY_SHA: &str =
    "a2144c9eeadb06268cb7bd9e47bb0f34c6d6878be8af63857bfb2583b5b69c4d";
pub const TRANSCRIPT_FORMAT: &str = "rlt-replay-transcript/1";
/// The only authority an external record may hold.
pub const AUTHORITY: &str = "external-evidence-only";
/// Largest artifact read, in bytes.
pub const MAX_ARTIFACT_BYTES: u64 = 8 * 1024 * 1024;

// ---------------------------------------------------------------------------
// Vocabulary. KEYSETS is the single statement of every mapping's admitted and
// required keys; the parser uses it and cli/tests/external.rs checks the JSON
// schema against it, path by path.

pub const EVIDENCE_DIMS: &[&str] = &[
    "written_specification",
    "formal_statement",
    "proof_kernel_verification",
    "executable_reproduction",
    "implementation_correspondence",
];

type KeySet = (
    &'static str,
    &'static [&'static str],
    &'static [&'static str],
);
pub const KEYSETS: &[KeySet] = &[
    (
        "",
        &[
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
        ],
        &[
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
        ],
    ),
    (
        "research_spec",
        &["id", "parent", "canonical_record"],
        &["id"],
    ),
    (
        "source",
        &["repository", "commit", "branch", "baseline", "observed"],
        &["repository", "commit", "observed"],
    ),
    (
        "source.baseline",
        &["repository", "commit"],
        &["repository", "commit"],
    ),
    (
        "source.observed",
        &["date", "by", "method"],
        &["date", "by", "method"],
    ),
    (
        "artifacts[]",
        &["id", "path", "sha256", "git_blob", "role", "list_base"],
        &["id", "path", "sha256", "role"],
    ),
    (
        "toolchain",
        &[
            "lean",
            "toolchain_artifact",
            "manifest_artifact",
            "dependencies",
        ],
        &[],
    ),
    (
        "toolchain.dependencies[]",
        &["name", "rev"],
        &["name", "rev"],
    ),
    (
        "declarations",
        &[
            "axiom_policy",
            "allowed_axioms",
            "expected_artifact",
            "axiom_report_artifact",
            "statement_artifact",
            "items",
        ],
        &["axiom_policy", "items"],
    ),
    (
        "declarations.items[]",
        &["name", "origin", "axioms", "statement_sha256"],
        &["name", "origin"],
    ),
    (
        "gates[]",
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
    ),
    (
        "gates[].required_tools[]",
        &["name", "observed"],
        &["name", "observed"],
    ),
    (
        "replays[]",
        &[
            "id",
            "evidence_root",
            "operator",
            "operator_identity",
            "environment",
            "date",
            "independence",
            "transcript",
            "signature",
            "regenerated",
        ],
        &[
            "id",
            "evidence_root",
            "operator",
            "operator_identity",
            "environment",
            "date",
            "independence",
            "transcript",
            "regenerated",
        ],
    ),
    (
        "replays[].transcript",
        &["path", "sha256"],
        &["path", "sha256"],
    ),
    (
        "replays[].signature",
        &["path", "sha256"],
        &["path", "sha256"],
    ),
    (
        "replays[].regenerated[]",
        &["reference", "path", "sha256"],
        &["reference", "path", "sha256"],
    ),
    (
        "dimensions",
        &[
            "written_specification",
            "formal_statement",
            "proof_kernel_verification",
            "executable_reproduction",
            "implementation_correspondence",
            "physical_observation",
            "research_acceptance",
            "upstream_contribution",
        ],
        &[
            "written_specification",
            "formal_statement",
            "proof_kernel_verification",
            "executable_reproduction",
            "implementation_correspondence",
            "physical_observation",
            "research_acceptance",
            "upstream_contribution",
        ],
    ),
    (
        "dimensions.written_specification",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.formal_statement",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.proof_kernel_verification",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.executable_reproduction",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.implementation_correspondence",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.physical_observation",
        &["status", "basis", "scope"],
        &["status"],
    ),
    (
        "dimensions.research_acceptance",
        &[
            "status",
            "basis",
            "authority",
            "date",
            "requires",
            "observations",
        ],
        &["status"],
    ),
    (
        "dimensions.research_acceptance.observations[]",
        &["state", "by", "date", "method", "basis"],
        &["state", "by", "date", "method"],
    ),
    (
        "dimensions.upstream_contribution",
        &[
            "status",
            "pull_request",
            "head_commit",
            "observed",
            "observations",
        ],
        &["status"],
    ),
    (
        "dimensions.upstream_contribution.observed",
        &["date", "by", "method"],
        &["date", "by", "method"],
    ),
    (
        "dimensions.upstream_contribution.observations[]",
        &["state", "by", "date", "method"],
        &["state", "by", "date", "method"],
    ),
    (
        "findings[]",
        &["id", "summary", "refs", "status"],
        &["id", "summary", "status"],
    ),
    (
        "obligations[]",
        &["id", "summary", "refs", "status"],
        &["id", "summary", "status"],
    ),
    (
        "provenance",
        &["authenticated", "mechanism", "note"],
        &["authenticated", "mechanism"],
    ),
];

fn ks(path: &str) -> (&'static [&'static str], &'static [&'static str]) {
    KEYSETS
        .iter()
        .find(|(p, _, _)| *p == path)
        .map(|(_, a, r)| (*a, *r))
        .unwrap_or_else(|| panic!("no keyset for {path}"))
}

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
/// Gate kinds whose result this module re-derives from pinned evidence.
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
/// Who produced a gate's result: the author; an operator who asserts
/// independence; this registry itself (only for `rechecked`).
/// `established-independent` is reserved: no mechanism establishes it yet.
pub const INDEPENDENCE: &[&str] = &[
    "author",
    "asserted-independent",
    "registry",
    "established-independent",
];
pub const OPERATOR_IDENTITY: &[&str] = &["asserted", "authenticated"];
pub const TOOL_OBSERVATIONS: &[&str] = &["available", "unavailable", "unrecorded"];
pub const EVIDENCE_STATUS: &[&str] = &[
    "not-claimed",
    "reported",
    "committed",
    "rechecked",
    "reproduced",
];
pub const PHYSICAL_STATUS: &[&str] = &["not-claimed", "unestablished", "evidence-submitted"];
pub const RESEARCH_STATUS: &[&str] = &["pending", "accepted", "rejected"];
pub const RESEARCH_OBSERVATION: &[&str] = &["accepted", "rejected", "pending"];
/// Recordable upstream statuses: the record's author controls each of them.
pub const UPSTREAM_STATUS: &[&str] = &["not-submitted", "submitted", "withdrawn"];
/// Maintainer actions: recorded only as reported observations until a
/// provenance mechanism exists.
pub const UPSTREAM_MAINTAINER_STATES: &[&str] = &["accepted", "merged", "declined"];
pub const UPSTREAM_OBSERVATION: &[&str] = &["open", "accepted", "merged", "declined", "closed"];
pub const ACCEPTANCE_REQUIREMENTS: &[&str] = &["independent-replay", "rlt-review"];
/// Trust roots this registry implements for an acceptance authority
/// (RLT-EXT-001F F04). A trust root is a verification procedure that binds an
/// acceptance decision to the authority that made it. None is implemented:
/// every registered authority states `trust_root: none`, and `accepted`
/// cannot be recorded as a status (only as a reported observation). A registry
/// naming any other trust root is refused as MALFORMED.
pub const TRUST_ROOTS_IMPLEMENTED: &[&str] = &[];
/// Establishment words: UNSUPPORTED (not MALFORMED) in any status field.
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
            Class::Consistent => "record well formed and bound to its registered source; every pinned artifact present with its SHA-256; every check the pinned evidence permits agrees; every claimed status backed at the level claimed. Mathematical truth, authenticated operator identity and execution, implementation and physical correspondence are not established by this verdict",
            Class::Unsupported => "a claimed status, level or promotion lacks the evidence or registry authorization it requires",
            Class::Mismatched => "evidence present but differs from what the record pins or binds, or a check disagrees",
            Class::Missing => "pinned evidence is absent",
            Class::Malformed => "the record, the registry or a path is invalid",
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
// The registry.

#[derive(Clone, Debug, Default)]
pub struct Registry {
    pub always_refused: Vec<String>,
    pub axiom_policies: Vec<(String, Vec<String>)>,
    pub acceptance: Vec<(String, Vec<String>)>,
    /// (authority, trust root): `none` for every authority (F04).
    pub trust_roots: Vec<(String, String)>,
    /// (slug, repository, upstream)
    pub sources: Vec<(String, String, String)>,
    /// (kind, tools, min_tools, levels): a requirement applies to gates of
    /// the kind at the listed levels, or at every level when `levels` is
    /// empty (RLT-EXT-001F F05).
    pub tools: Vec<(String, Vec<String>, usize, Vec<String>)>,
    pub roles: Vec<(String, Vec<String>)>,
}

impl Registry {
    fn roles_for(&self, kind: &str) -> Option<&[String]> {
        self.roles
            .iter()
            .find(|(k, _)| k == kind)
            .map(|(_, r)| r.as_slice())
    }
}

/// Load `external/registry.yaml`, refusing it unless its bytes hash to the pin.
pub fn load_registry(root: &Path) -> Result<Registry, (Class, String)> {
    let path = evidence_file(root, REGISTRY)?;
    let bytes = std::fs::read(&path).map_err(|e| (Class::Missing, format!("{REGISTRY}: {e}")))?;
    let h = sha256_hex(&bytes);
    if h != PINNED_EXTERNAL_REGISTRY_SHA {
        return Err((
            Class::Malformed,
            format!("{REGISTRY} has SHA-256 {h}; the binary pins {PINNED_EXTERNAL_REGISTRY_SHA}. Registry policy changes need a reviewed update of the pin"),
        ));
    }
    let y = load_yaml(&path).map_err(|e| (Class::Malformed, e))?;
    parse_registry(&y).map_err(|e| (Class::Malformed, format!("{REGISTRY}: {e}")))
}

/// Parse registry text without the pin check (tests of the registry rules;
/// `load_registry` is the only path validation uses, and it checks the pin
/// first).
pub fn parse_registry_text(text: &str) -> R<Registry> {
    let docs = yaml_rust2::YamlLoader::load_from_str(text).map_err(|e| e.to_string())?;
    parse_registry(docs.first().ok_or("empty registry")?)
}

fn parse_registry(y: &Yaml) -> R<Registry> {
    let c = "registry";
    keyset_with(
        y,
        c,
        &[
            "format",
            "always_refused_axioms",
            "axiom_policies",
            "acceptance_policies",
            "sources",
            "tool_requirements",
            "gate_roles",
        ],
        &[
            "format",
            "always_refused_axioms",
            "axiom_policies",
            "acceptance_policies",
            "sources",
            "tool_requirements",
            "gate_roles",
        ],
    )?;
    if req_s(y, "format", c)? != REGISTRY_FORMAT {
        return Err(format!("format is not `{REGISTRY_FORMAT}`"));
    }
    let mut r = Registry {
        always_refused: strs(y, "always_refused_axioms", c)?,
        ..Default::default()
    };
    for p in seq(y, "axiom_policies", c)? {
        keyset_with(p, "axiom_policies[]", &["id", "axioms"], &["id", "axioms"])?;
        let ax = strs(p, "axioms", "axiom_policies[]")?;
        if ax.iter().any(|a| r.always_refused.contains(a)) {
            return Err("an axiom policy admits an always-refused axiom".into());
        }
        r.axiom_policies
            .push((req_s(p, "id", "axiom_policies[]")?, ax));
    }
    for p in seq(y, "acceptance_policies", c)? {
        keyset_with(
            p,
            "acceptance_policies[]",
            &["authority", "requires", "trust_root"],
            &["authority", "requires", "trust_root"],
        )?;
        let q = strs(p, "requires", "acceptance_policies[]")?;
        let auth = req_s(p, "authority", "acceptance_policies[]")?;
        let root = req_s(p, "trust_root", "acceptance_policies[]")?;
        if root != "none" && !TRUST_ROOTS_IMPLEMENTED.contains(&root.as_str()) {
            return Err(format!(
                "acceptance_policies[]: trust root `{root}` for `{auth}` is not implemented by this registry (implemented: none)"
            ));
        }
        r.trust_roots.push((auth, root));
        for x in &q {
            one_of(
                x,
                ACCEPTANCE_REQUIREMENTS,
                "requirement",
                "acceptance_policies[]",
            )?;
        }
        r.acceptance
            .push((req_s(p, "authority", "acceptance_policies[]")?, q));
    }
    for p in seq(y, "sources", c)? {
        keyset_with(
            p,
            "sources[]",
            &["slug", "repository", "upstream"],
            &["slug", "repository", "upstream"],
        )?;
        r.sources.push((
            plain_id(&req_s(p, "slug", "sources[]")?, "slug", "sources[]")?,
            req_s(p, "repository", "sources[]")?,
            req_s(p, "upstream", "sources[]")?,
        ));
    }
    for p in seq(y, "tool_requirements", c)? {
        keyset_with(
            p,
            "tool_requirements[]",
            &["kind", "tools", "min_tools", "levels"],
            &["kind", "tools", "min_tools"],
        )?;
        let k = req_s(p, "kind", "tool_requirements[]")?;
        one_of(&k, GATE_KINDS, "kind", "tool_requirements[]")?;
        let n = match &p["min_tools"] {
            Yaml::Integer(n) if *n >= 0 => *n as usize,
            _ => {
                return Err("tool_requirements[]: min_tools must be a non-negative integer".into())
            }
        };
        let levels = if present(p, "levels") {
            let l = strs(p, "levels", "tool_requirements[]")?;
            for x in &l {
                one_of(x, LEVELS, "level", "tool_requirements[]")?;
            }
            if l.is_empty() {
                return Err(
                    "tool_requirements[]: levels, when present, lists at least one level".into(),
                );
            }
            l
        } else {
            vec![]
        };
        r.tools
            .push((k, strs(p, "tools", "tool_requirements[]")?, n, levels));
    }
    for p in seq(y, "gate_roles", c)? {
        keyset_with(p, "gate_roles[]", &["kind", "roles"], &["kind", "roles"])?;
        let k = req_s(p, "kind", "gate_roles[]")?;
        one_of(&k, GATE_KINDS, "kind", "gate_roles[]")?;
        let roles = strs(p, "roles", "gate_roles[]")?;
        for x in &roles {
            one_of(x, ARTIFACT_ROLES, "role", "gate_roles[]")?;
        }
        r.roles.push((k, roles));
    }
    for k in GATE_KINDS {
        if r.roles_for(k).is_none() {
            return Err(format!("gate_roles: kind `{k}` has no role list"));
        }
    }
    Ok(r)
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
    pub axiom_policy: String,
    pub allowed_axioms: Option<Vec<String>>,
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
pub struct Pinned {
    pub path: String,
    pub sha256: String,
}

#[derive(Clone, Debug, Default)]
pub struct Replay {
    pub id: String,
    pub evidence_root: String,
    pub operator: String,
    pub operator_identity: String,
    pub environment: String,
    pub date: String,
    pub independence: String,
    pub transcript: Pinned,
    pub signature: Option<Pinned>,
    /// (reference artifact id, stored regenerated file)
    pub regenerated: Vec<(String, Pinned)>,
}

#[derive(Clone, Debug, Default)]
pub struct Observed {
    pub date: String,
    pub by: String,
    pub method: String,
}

#[derive(Clone, Debug, Default)]
pub struct Observation {
    pub state: String,
    pub by: String,
    pub date: String,
    pub method: String,
    pub basis: Vec<String>,
}

#[derive(Clone, Debug, Default)]
pub struct Dim {
    pub status: String,
    pub basis: Vec<String>,
    pub scope: Option<String>,
    pub authority: Option<String>,
    pub date: Option<String>,
    pub requires: Option<Vec<String>>,
    pub pull_request: Option<String>,
    pub head_commit: Option<String>,
    pub observed: Option<Observed>,
    pub observations: Vec<Observation>,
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

impl Record {
    pub fn dim(&self, name: &str) -> &Dim {
        &self
            .dimensions
            .iter()
            .find(|(n, _)| n == name)
            .expect("all dimensions parsed")
            .1
    }
    fn gate(&self, id: &str) -> Option<&Gate> {
        self.gates.iter().find(|g| g.id == id)
    }
    fn artifact(&self, id: &str) -> Option<&Artifact> {
        self.artifacts.iter().find(|a| a.id == id)
    }
}

// ---------------------------------------------------------------------------
// Strict YAML access. Unknown keys, wrong types and control or invisible
// characters are MALFORMED. Duplicate keys are refused by the loader.

type R<T> = Result<T, String>;

fn keyset_with<'a>(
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
                    "{ctx}: unknown field `{}` (admitted: {})",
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

fn keyset<'a>(y: &'a Yaml, path: &str, ctx: &str) -> R<&'a yaml_rust2::yaml::Hash> {
    let (a, r) = ks(path);
    keyset_with(y, ctx, a, r)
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

fn present(y: &Yaml, key: &str) -> bool {
    !matches!(y[key], Yaml::BadValue | Yaml::Null)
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

pub fn is_date(v: &str) -> bool {
    let b = v.as_bytes();
    b.len() == 10
        && b[4] == b'-'
        && b[7] == b'-'
        && b.iter()
            .enumerate()
            .all(|(i, c)| i == 4 || i == 7 || c.is_ascii_digit())
}

fn req_date(y: &Yaml, key: &str, ctx: &str) -> R<String> {
    let d = req_s(y, key, ctx)?;
    if !is_date(&d) {
        return Err(format!("{ctx}: {key} `{d}` must be YYYY-MM-DD"));
    }
    Ok(d)
}

fn https(v: &str) -> bool {
    v.starts_with("https://") && v.len() > 8 && !v.chars().any(|c| c.is_whitespace())
}

/// Repository identity: scheme and host as given, owner/name compared
/// case-insensitively (GitHub semantics), `.git` and trailing `/` ignored.
pub fn same_repository(a: &str, b: &str) -> bool {
    let n = |s: &str| {
        s.trim_end_matches('/')
            .trim_end_matches(".git")
            .to_ascii_lowercase()
    };
    n(a) == n(b)
}

/// Gate ids: ASCII letters, digits, `.`, `_`, `-`; letter or digit at both ends.
pub fn is_gate_id(v: &str) -> bool {
    let b = v.as_bytes();
    !b.is_empty()
        && b.iter()
            .all(|c| c.is_ascii_alphanumeric() || b"._-".contains(c))
        && b[0].is_ascii_alphanumeric()
        && b[b.len() - 1].is_ascii_alphanumeric()
}

fn observed(y: &Yaml, path: &str, ctx: &str) -> R<Observed> {
    keyset(y, path, ctx)?;
    Ok(Observed {
        date: req_date(y, "date", ctx)?,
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

fn pinned(y: &Yaml, path: &str, ctx: &str) -> R<Pinned> {
    keyset(y, path, ctx)?;
    let p = Pinned {
        path: req_s(y, "path", ctx)?,
        sha256: req_s(y, "sha256", ctx)?,
    };
    if !plain_rel(&p.path) {
        return Err(format!("{ctx}: path must use plain components"));
    }
    if !is_hex(&p.sha256, 64) {
        return Err(format!(
            "{ctx}: sha256 must be 64 lower-case hexadecimal characters"
        ));
    }
    Ok(p)
}

// ---------------------------------------------------------------------------
// Parsing a record (MALFORMED on any error).

pub fn parse_record(y: &Yaml) -> R<Record> {
    let ctx = "record";
    let Yaml::Hash(_) = y else {
        return Err("record: expected a mapping".into());
    };
    if let Some(f) = opt_s(y, "format", ctx)? {
        if SUPERSEDED.contains(&f.as_str()) {
            return Err(format!(
                "record: format `{f}` is superseded by `{FORMAT}` (RLT-EXT-001D); see docs/RLT-EXT-001D-SPEC.md"
            ));
        }
    }
    keyset(y, "", ctx)?;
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
    keyset(rs, "research_spec", "research_spec")?;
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
    keyset(s, "source", "source")?;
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
    if present(s, "baseline") {
        let b = &s["baseline"];
        keyset(b, "source.baseline", "source.baseline")?;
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
    r.source_observed = observed(&s["observed"], "source.observed", "source.observed")?;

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
        keyset(a, "artifacts[]", &c)?;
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

    if present(y, "toolchain") {
        let t = &y["toolchain"];
        let c = "toolchain";
        keyset(t, "toolchain", c)?;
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
            keyset(d, "toolchain.dependencies[]", &dc)?;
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

    if present(y, "declarations") {
        let d = &y["declarations"];
        let c = "declarations";
        keyset(d, "declarations", c)?;
        let mut ds = Decls {
            axiom_policy: req_s(d, "axiom_policy", c)?,
            allowed_axioms: if present(d, "allowed_axioms") {
                Some(strs(d, "allowed_axioms", c)?)
            } else {
                None
            },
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
            keyset(it, "declarations.items[]", &ic)?;
            let name = req_s(it, "name", &ic)?;
            if name.chars().any(char::is_whitespace) {
                return Err(format!(
                    "{ic}: declaration name must not contain whitespace"
                ));
            }
            let origin = req_s(it, "origin", &ic)?;
            one_of(&origin, &["research", "upstream", "test"], "origin", &ic)?;
            let axioms = if present(it, "axioms") {
                Some(strs(it, "axioms", &ic)?)
            } else {
                None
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
        keyset(g, "gates[]", &c)?;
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
        if !is_gate_id(&gate.id) {
            return Err(format!(
                "{c}: gate id `{}` uses ASCII letters, digits, `.`, `_` and `-`, with a letter or digit at each end",
                gate.id.escape_debug()
            ));
        }
        one_of(&gate.kind, GATE_KINDS, "kind", &c)?;
        one_of(&gate.result, RESULTS, "result", &c)?;
        one_of(&gate.level, LEVELS, "level", &c)?;
        one_of(&gate.independence, INDEPENDENCE, "independence", &c)?;
        if let Some(d) = &gate.date {
            if !is_date(d) {
                return Err(format!("{c}: date must be YYYY-MM-DD"));
            }
        }
        for a in &gate.artifacts {
            art_ref(a, &c)?;
        }
        let mut tools = BTreeSet::new();
        for (j, t) in seq(g, "required_tools", &c)?.iter().enumerate() {
            let tc = format!("{c}.required_tools[{j}]");
            keyset(t, "gates[].required_tools[]", &tc)?;
            let (n, o) = (req_s(t, "name", &tc)?, req_s(t, "observed", &tc)?);
            one_of(&o, TOOL_OBSERVATIONS, "observed", &tc)?;
            if !tools.insert(n.clone()) {
                return Err(format!("{tc}: tool `{n}` declared twice"));
            }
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
        keyset(p, "replays[]", &c)?;
        let mut rp = Replay {
            id: req_s(p, "id", &c)?,
            evidence_root: req_s(p, "evidence_root", &c)?,
            operator: req_s(p, "operator", &c)?,
            operator_identity: req_s(p, "operator_identity", &c)?,
            environment: req_s(p, "environment", &c)?,
            date: req_date(p, "date", &c)?,
            independence: req_s(p, "independence", &c)?,
            transcript: pinned(
                &p["transcript"],
                "replays[].transcript",
                &format!("{c}.transcript"),
            )?,
            signature: None,
            regenerated: vec![],
        };
        if !is_gate_id(&rp.id) {
            return Err(format!(
                "{c}: replay id uses ASCII letters, digits, `.`, `_` and `-`"
            ));
        }
        if !plain_rel(&rp.evidence_root) {
            return Err(format!("{c}: evidence_root must use plain components"));
        }
        one_of(
            &rp.operator_identity,
            OPERATOR_IDENTITY,
            "operator_identity",
            &c,
        )?;
        one_of(&rp.independence, INDEPENDENCE, "independence", &c)?;
        if present(p, "signature") {
            rp.signature = Some(pinned(
                &p["signature"],
                "replays[].signature",
                &format!("{c}.signature"),
            )?);
        }
        let mut paths = BTreeSet::new();
        paths.insert(rp.transcript.path.clone());
        for (j, g) in seq(p, "regenerated", &c)?.iter().enumerate() {
            let gc = format!("{c}.regenerated[{j}]");
            keyset(g, "replays[].regenerated[]", &gc)?;
            let reference = art_ref(&req_s(g, "reference", &gc)?, &gc)?;
            let pin = Pinned {
                path: req_s(g, "path", &gc)?,
                sha256: req_s(g, "sha256", &gc)?,
            };
            if !plain_rel(&pin.path) || !is_hex(&pin.sha256, 64) {
                return Err(format!(
                    "{gc}: path must use plain components and sha256 be a SHA-256"
                ));
            }
            if !paths.insert(pin.path.clone()) {
                return Err(format!(
                    "{gc}: path `{}` used twice in this replay",
                    pin.path
                ));
            }
            rp.regenerated.push((reference, pin));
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
    keyset(dm, "dimensions", "dimensions")?;
    let (dim_names, _) = ks("dimensions");
    for name in dim_names {
        let c = format!("dimensions.{name}");
        let d = &dm[*name];
        keyset(d, &c, &c)?;
        let mut dim = Dim {
            status: req_s(d, "status", &c)?,
            basis: strs(d, "basis", &c)?,
            scope: opt_s(d, "scope", &c)?,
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
                if !is_date(x) {
                    return Err(format!("{c}: date must be YYYY-MM-DD"));
                }
            }
            if present(d, "requires") {
                let q = strs(d, "requires", &c)?;
                for x in &q {
                    one_of(x, ACCEPTANCE_REQUIREMENTS, "requirement", &c)?;
                }
                dim.requires = Some(q);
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
            if present(d, "observed") {
                let oc = format!("{c}.observed");
                dim.observed = Some(observed(&d["observed"], &oc, &oc)?);
            }
        }
        if *name == "research_acceptance" || *name == "upstream_contribution" {
            let op = format!("{c}.observations[]");
            let states = if *name == "research_acceptance" {
                RESEARCH_OBSERVATION
            } else {
                UPSTREAM_OBSERVATION
            };
            for (j, o) in seq(d, "observations", &c)?.iter().enumerate() {
                let oc = format!("{c}.observations[{j}]");
                keyset(o, &op, &oc)?;
                let ob = Observation {
                    state: req_s(o, "state", &oc)?,
                    by: req_s(o, "by", &oc)?,
                    date: req_date(o, "date", &oc)?,
                    method: req_s(o, "method", &oc)?,
                    basis: strs(o, "basis", &oc)?,
                };
                one_of(&ob.state, states, "state", &oc)?;
                for b in &ob.basis {
                    if !gate_ids.contains(b) {
                        return Err(format!("{oc}: basis names unknown gate `{b}`"));
                    }
                }
                dim.observations.push(ob);
            }
        }
        r.dimensions.push((name.to_string(), dim));
    }

    r.scope = strs(y, "scope", ctx)?;
    if r.scope.is_empty() {
        return Err("record: scope must state at least one scope line".into());
    }
    let dim_set: BTreeSet<&str> = dim_names.iter().copied().collect();
    let items = |key: &str, statuses: &[&str]| -> R<Vec<Item>> {
        let mut out: Vec<Item> = vec![];
        for (i, f) in seq(y, key, ctx)?.iter().enumerate() {
            let c = format!("{key}[{i}]");
            keyset(f, &format!("{key}[]"), &c)?;
            let it = Item {
                id: req_s(f, "id", &c)?,
                summary: req_s(f, "summary", &c)?,
                refs: strs(f, "refs", &c)?,
                status: req_s(f, "status", &c)?,
            };
            one_of(&it.status, statuses, "status", &c)?;
            for x in &it.refs {
                if !gate_ids.contains(x) && !dim_set.contains(x.as_str()) {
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
    keyset(p, "provenance", "provenance")?;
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
/// (the list may wrap) or `'NAME' does not depend on any axioms`. Names may
/// themselves contain `'` (Lean primes).
pub fn parse_axiom_report(text: &str) -> R<Vec<(String, Vec<String>)>> {
    const DEP: &str = "' depends on axioms: [";
    const NONE: &str = "' does not depend on any axioms";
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
        let (name, axs) = if let Some(n) = rest.strip_suffix(NONE) {
            (n, vec![])
        } else if let Some(i) = rest.find(DEP) {
            let list = rest[i + DEP.len()..]
                .strip_suffix(']')
                .ok_or_else(|| format!("unparsed axiom list in `{e}`"))?;
            let axs: Vec<String> = list
                .split(',')
                .map(|a| a.trim().to_string())
                .filter(|a| !a.is_empty())
                .collect();
            if axs.is_empty()
                || axs
                    .iter()
                    .any(|a| a.contains(char::is_whitespace) || a.contains(']'))
            {
                return Err(format!("unparsed axiom list in `{e}`"));
            }
            (&rest[..i], axs)
        } else {
            return Err(format!("unparsed axiom report `{e}`"));
        };
        if name.is_empty() || name.chars().any(char::is_whitespace) {
            return Err(format!("invalid declaration name in `{e}`"));
        }
        out.push((name.to_string(), axs));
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

/// A replay transcript (`rlt-replay-transcript/1`): first line is the format;
/// lines beginning `rlt-replay: ` are structured fields, every other line is
/// free log text.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Transcript {
    pub repository: Option<String>,
    pub commit: Option<String>,
    pub toolchain: Option<String>,
    pub dependencies: Vec<(String, String)>,
    /// (sha256, path)
    pub regenerated: Vec<(String, String)>,
    pub exit: Option<i64>,
    /// (tool, version) from `rlt-replay: tool NAME VERSION` lines
    /// (RLT-EXT-001F F05): tools the transcript reports as run.
    pub tools: Vec<(String, String)>,
}

pub fn parse_transcript(text: &str) -> R<Transcript> {
    let mut lines = text.lines();
    if lines.next() != Some(TRANSCRIPT_FORMAT) {
        return Err(format!("first line is not `{TRANSCRIPT_FORMAT}`"));
    }
    let mut t = Transcript::default();
    let once = |slot: &mut Option<String>, v: &str, k: &str| -> R<()> {
        if slot.is_some() {
            return Err(format!("field `{k}` appears twice"));
        }
        *slot = Some(v.to_string());
        Ok(())
    };
    for l in lines {
        let Some(f) = l.strip_prefix("rlt-replay: ") else {
            continue;
        };
        let (k, v) = f
            .split_once(' ')
            .ok_or_else(|| format!("unparsed field `{f}`"))?;
        match k {
            "source-repository" => once(&mut t.repository, v, k)?,
            "source-commit" => once(&mut t.commit, v, k)?,
            "toolchain" => once(&mut t.toolchain, v, k)?,
            "dependency" => {
                let (n, r) = v
                    .split_once(' ')
                    .ok_or_else(|| format!("unparsed dependency `{v}`"))?;
                t.dependencies.push((n.to_string(), r.to_string()));
            }
            "regenerated" => {
                let (h, p) = v
                    .split_once("  ")
                    .ok_or_else(|| format!("unparsed regenerated `{v}`"))?;
                if !is_hex(h, 64) || !plain_rel(p) {
                    return Err(format!("unparsed regenerated `{v}`"));
                }
                t.regenerated.push((h.to_string(), p.to_string()));
            }
            "tool" => {
                let (n, ver) = v
                    .split_once(' ')
                    .filter(|(n, ver)| is_gate_id(n) && !ver.trim().is_empty())
                    .ok_or_else(|| format!("unparsed tool `{v}`"))?;
                if t.tools.iter().any(|(x, _)| x == n) {
                    return Err(format!("tool `{n}` appears twice"));
                }
                t.tools.push((n.to_string(), ver.to_string()));
            }
            "exit" => {
                if t.exit.is_some() {
                    return Err("field `exit` appears twice".into());
                }
                t.exit = Some(
                    v.parse()
                        .map_err(|_| format!("exit `{v}` is not an integer"))?,
                );
            }
            _ => return Err(format!("unknown field `{k}`")),
        }
    }
    Ok(t)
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

/// The state of one pinned file after reading.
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

/// Read a pinned file once; report MISSING, MALFORMED or MISMATCHED at `at`.
fn read_pinned(root: &Path, rel: &str, pin: &str, at: &str, v: &mut Validation) -> ArtifactState {
    match evidence_file(root, rel) {
        Err((c, m)) => {
            v.add(c, at, m);
            ArtifactState {
                actual_sha256: None,
                bytes: None,
                class: c,
            }
        }
        Ok(p) => match std::fs::read(&p) {
            Err(e) => {
                v.add(Class::Missing, at, e.to_string());
                ArtifactState {
                    actual_sha256: None,
                    bytes: None,
                    class: Class::Missing,
                }
            }
            Ok(bytes) => {
                let h = sha256_hex(&bytes);
                let class = if h == pin {
                    Class::Consistent
                } else {
                    v.add(
                        Class::Mismatched,
                        at,
                        format!("`{rel}` has SHA-256 {h}; the record pins {pin}"),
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
    }
}

// ---------------------------------------------------------------------------
// Validation.

/// Outcome of one evidence check.
#[derive(Clone, Debug, Default)]
pub struct Check {
    /// The check ran on pinned, verified evidence.
    pub ran: bool,
    /// Every input a `rechecked` claim needs was pinned (no gap).
    pub complete: bool,
    pub problems: usize,
    pub outcome: String,
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Coverage {
    pub pinned: usize,
    pub total: usize,
    pub without: Vec<String>,
}

pub struct Validation {
    pub record_path: String,
    pub record: Option<Record>,
    pub findings: Vec<Finding>,
    pub artifacts: BTreeMap<String, ArtifactState>,
    /// Evidence checks by name, run whatever level a gate claims.
    pub checks: BTreeMap<String, Check>,
    pub statement_coverage: Option<Coverage>,
    /// (replay id, outcome line)
    pub replays: Vec<(String, String)>,
    /// Replay id -> tools its pinned transcript reports (`rlt-replay: tool
    /// NAME VERSION`), for replays whose transcript parsed (RLT-EXT-001F F05).
    pub replay_tools: BTreeMap<String, BTreeMap<String, String>>,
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
    fn art_text(&self, id: &str) -> Option<&str> {
        self.artifacts
            .get(id)
            .filter(|s| s.verified())
            .and_then(|s| s.text())
    }
}

fn level_rank(l: &str) -> usize {
    LEVELS.iter().position(|x| *x == l).unwrap_or(0)
}

/// The file stem a record id requires: `ext.<slug>.<spec>` → `<slug>-<spec>`.
pub fn record_stem(id: &str) -> Option<String> {
    let rest = id.strip_prefix("ext.")?;
    let (slug, spec) = rest.split_once('.')?;
    Some(format!("{slug}-{spec}"))
}

/// Validate one record. `record` is a repository-relative path under
/// `external/records/` ending in `.yaml`.
pub fn validate(root: &Path, record: &str) -> Validation {
    let mut v = Validation {
        record_path: record.to_string(),
        record: None,
        findings: vec![],
        artifacts: BTreeMap::new(),
        checks: BTreeMap::new(),
        statement_coverage: None,
        replays: vec![],
        replay_tools: BTreeMap::new(),
    };
    let prefix = format!("{RECORDS_DIR}/");
    let stem = record
        .strip_prefix(&prefix)
        .and_then(|s| s.strip_suffix(".yaml"));
    if stem.is_none_or(|s| s.contains('/')) {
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
    let reg = match load_registry(root) {
        Ok(r) => r,
        Err((c, m)) => {
            v.add(c, "registry", m);
            return v;
        }
    };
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
    check_identity(root, &reg, &rec, stem.unwrap_or_default(), &mut v);
    check_record(root, &reg, &rec, &mut v);
    v.record = Some(rec);
    v
}

/// H3: the record's id, file name, research spec, repository, baseline and
/// evidence root are bound to one another and to the registry; ids are unique.
fn check_identity(root: &Path, reg: &Registry, r: &Record, stem: &str, v: &mut Validation) {
    let Some((slug, spec)) = r.id.strip_prefix("ext.").and_then(|x| x.split_once('.')) else {
        v.add(
            Class::Malformed,
            "id",
            "record ids are `ext.<slug>.<research spec id, lower case>`",
        );
        return;
    };
    if spec != r.spec_id.to_ascii_lowercase() {
        v.add(
            Class::Mismatched,
            "research_spec",
            format!(
                "record id names `{spec}`; research_spec.id is `{}`",
                r.spec_id
            ),
        );
    }
    if record_stem(&r.id).as_deref() != Some(stem) {
        v.add(
            Class::Mismatched,
            "id",
            format!(
                "record id `{}` requires file `{RECORDS_DIR}/{}.yaml`",
                r.id,
                record_stem(&r.id).unwrap_or_default()
            ),
        );
    }
    match reg.sources.iter().find(|(s, _, _)| s == slug) {
        None => v.add(
            Class::Unsupported,
            "source",
            format!("slug `{slug}` is not a registered source (external/registry.yaml)"),
        ),
        Some((_, repo, upstream)) => {
            if !same_repository(&r.repository, repo) {
                v.add(
                    Class::Mismatched,
                    "source.repository",
                    format!(
                        "`{}` is not the repository registered for `{slug}` ({repo})",
                        r.repository
                    ),
                );
            }
            if let Some((br, _)) = &r.baseline {
                if !same_repository(br, upstream) {
                    v.add(
                        Class::Mismatched,
                        "source.baseline",
                        format!("baseline repository `{br}` is not the upstream registered for `{slug}` ({upstream})"),
                    );
                }
            }
        }
    }
    let expected_root = format!("{EVIDENCE_DIR}/{slug}/{}", r.commit);
    if r.evidence_root != expected_root {
        let parts: Vec<&str> = r.evidence_root.split('/').collect();
        if parts.len() == 4 && r.evidence_root.starts_with(&format!("{EVIDENCE_DIR}/")) {
            v.add(
                Class::Mismatched,
                "source.commit",
                format!(
                    "evidence_root is `{}`; slug and source.commit require `{expected_root}`",
                    r.evidence_root
                ),
            );
        } else {
            v.add(
                Class::Malformed,
                "evidence_root",
                format!("must be `{expected_root}`"),
            );
        }
    }
    // Uniqueness across the registry.
    if let Ok(files) = list_records(root) {
        for f in files {
            if f == v.record_path || !f.ends_with(".yaml") {
                continue;
            }
            let Ok(p) = evidence_file(root, &f) else {
                continue;
            };
            if let Ok(y) = load_yaml(&p) {
                if let Yaml::String(id) = &y["id"] {
                    if id == &r.id {
                        v.add(
                            Class::Malformed,
                            "id",
                            format!("record id `{}` is also used by `{f}`", r.id),
                        );
                    }
                }
            }
        }
    }
}

fn check_record(root: &Path, reg: &Registry, r: &Record, v: &mut Validation) {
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

    // 2. Artifacts: present, regular, hashed once.
    for a in &r.artifacts {
        let rel = format!("{}/{}", r.evidence_root, a.path);
        let st = read_pinned(root, &rel, &a.sha256, &format!("artifact {}", a.id), v);
        v.artifacts.insert(a.id.clone(), st);
    }

    // 3. Evidence checks, whatever level any gate claims (B1).
    evidence_checks(reg, r, v);

    // 4. Replays (B3).
    let mut reproduced_ok: BTreeSet<String> = BTreeSet::new();
    for p in &r.replays {
        if check_replay(root, r, p, v) {
            reproduced_ok.insert(p.id.clone());
        }
    }

    // 5. Gates.
    let open_refs: BTreeSet<&str> = r
        .obligations
        .iter()
        .filter(|o| o.status == "open")
        .flat_map(|o| o.refs.iter().map(String::as_str))
        .collect();
    for g in &r.gates {
        check_gate(reg, r, g, &reproduced_ok, v);
    }

    // 6. Dimensions.
    for (name, d) in &r.dimensions {
        check_dimension(reg, r, name, d, &open_refs, v);
    }
}

fn evidence_checks(reg: &Registry, r: &Record, v: &mut Validation) {
    // sha256 lists: every listed file that is pinned must match.
    let lists: Vec<&Artifact> = r
        .artifacts
        .iter()
        .filter(|a| a.role == "sha256-list")
        .collect();
    for l in lists {
        let name = format!("sha256-list {}", l.id);
        let mut ck = Check::default();
        if let Some(text) = v.art_text(&l.id).map(str::to_string) {
            ck.ran = true;
            ck.complete = true;
            match parse_sha256_list(&text) {
                Err(e) => {
                    ck.problems += 1;
                    v.add(Class::Mismatched, &name, e);
                }
                Ok(entries) => {
                    let base = l.list_base.clone().unwrap_or_else(|| ".".into());
                    let mut matched = 0;
                    for (h, p) in &entries {
                        let full = if base == "." {
                            p.clone()
                        } else {
                            format!("{base}/{p}")
                        };
                        match r.artifacts.iter().find(|a| a.path == full) {
                            None => ck.complete = false,
                            Some(a) => match v.artifacts[&a.id].actual_sha256.clone() {
                                Some(x) if &x == h => matched += 1,
                                Some(x) => {
                                    ck.problems += 1;
                                    v.add(
                                        Class::Mismatched,
                                        &name,
                                        format!("lists {h} for `{p}`; artifact {} has {x}", a.id),
                                    );
                                }
                                None => ck.complete = false,
                            },
                        }
                    }
                    ck.outcome = format!(
                        "{matched} of {} listed hashes equal pinned artifacts",
                        entries.len()
                    );
                }
            }
        }
        v.checks.insert(name, ck);
    }

    // Toolchain identity.
    if let Some(tc) = &r.toolchain {
        let mut ck = Check {
            complete: true,
            ..Default::default()
        };
        let mut parts = vec![];
        if let (Some(lean), Some(a)) = (&tc.lean, &tc.toolchain_artifact) {
            if let Some(t) = v.art_text(a).map(str::to_string) {
                ck.ran = true;
                if t.trim() == lean {
                    parts.push("toolchain identity equal".to_string());
                } else {
                    ck.problems += 1;
                    v.add(
                        Class::Mismatched,
                        "toolchain",
                        format!(
                            "toolchain artifact reads `{}`; the record says `{lean}`",
                            t.trim()
                        ),
                    );
                }
            } else {
                ck.complete = false;
            }
        } else {
            ck.complete = false;
        }
        if !tc.dependencies.is_empty() {
            match tc
                .manifest_artifact
                .as_deref()
                .and_then(|a| v.art_text(a))
                .map(parse_lake_manifest)
            {
                Some(Ok(pkgs)) => {
                    ck.ran = true;
                    let got: BTreeMap<_, _> = pkgs.into_iter().collect();
                    let want: BTreeMap<_, _> = tc.dependencies.iter().cloned().collect();
                    if got == want {
                        parts.push(format!("{} dependency revisions equal", want.len()));
                    } else {
                        ck.problems += 1;
                        v.add(
                            Class::Mismatched,
                            "toolchain",
                            "dependency revisions differ from the pinned manifest",
                        );
                    }
                }
                Some(Err(e)) => {
                    ck.ran = true;
                    ck.problems += 1;
                    v.add(Class::Mismatched, "toolchain", e);
                }
                None => ck.complete = false,
            }
        }
        ck.outcome = parts.join("; ");
        v.checks.insert("toolchain".into(), ck);
    }

    let Some(d) = &r.declarations else { return };
    let names: BTreeSet<&str> = d.items.iter().map(|i| i.name.as_str()).collect();

    // Axiom policy (B4): registry policy, narrowed by the record.
    let policy = reg
        .axiom_policies
        .iter()
        .find(|(id, _)| id == &d.axiom_policy);
    let effective: BTreeSet<String> = match policy {
        None => {
            v.add(
                Class::Unsupported,
                "declarations.axiom_policy",
                format!(
                    "`{}` is not a registered axiom policy (external/registry.yaml)",
                    d.axiom_policy
                ),
            );
            BTreeSet::new()
        }
        Some((_, ax)) => {
            let authorized: BTreeSet<String> = ax.iter().cloned().collect();
            match &d.allowed_axioms {
                None => authorized,
                Some(narrow) => {
                    let n: BTreeSet<String> = narrow.iter().cloned().collect();
                    let extra: Vec<&String> = n.difference(&authorized).collect();
                    if !extra.is_empty() {
                        v.add(
                            Class::Unsupported,
                            "declarations.allowed_axioms",
                            format!(
                                "{extra:?} expand policy `{}`; records may narrow a registered policy, never expand it",
                                d.axiom_policy
                            ),
                        );
                    }
                    n.intersection(&authorized).cloned().collect()
                }
            }
        }
    };
    for a in d.allowed_axioms.iter().flatten() {
        if reg.always_refused.contains(a) {
            v.add(
                Class::Unsupported,
                "declarations.allowed_axioms",
                format!("`{a}` is refused under every policy"),
            );
        }
    }

    // Declaration set.
    let mut ck = Check::default();
    let mut ok_parts = 0;
    if let Some(t) = d
        .expected_artifact
        .as_deref()
        .and_then(|a| v.art_text(a))
        .map(str::to_string)
    {
        ck.ran = true;
        ok_parts += 1;
        let exp = parse_decl_list(&t);
        let set: BTreeSet<&str> = exp.iter().map(String::as_str).collect();
        if set.len() != exp.len() {
            ck.problems += 1;
            v.add(
                Class::Mismatched,
                "declaration-set",
                "the expected list repeats a declaration",
            );
        }
        ck.problems += set_diff(v, "expected list", &set, "record", &names);
    }
    let report = d
        .axiom_report_artifact
        .as_deref()
        .and_then(|a| v.art_text(a))
        .map(parse_axiom_report);
    match &report {
        Some(Err(e)) => {
            ck.ran = true;
            ck.problems += 1;
            v.add(Class::Mismatched, "declaration-set", e.clone());
        }
        Some(Ok(rep)) => {
            ck.ran = true;
            ok_parts += 1;
            let rn: Vec<&str> = rep.iter().map(|(n, _)| n.as_str()).collect();
            let rs: BTreeSet<&str> = rn.iter().copied().collect();
            if rs.len() != rn.len() {
                ck.problems += 1;
                v.add(
                    Class::Mismatched,
                    "declaration-set",
                    "the axiom report audits a declaration twice",
                );
            }
            ck.problems += set_diff(v, "axiom report", &rs, "record", &names);
        }
        None => {}
    }
    ck.complete = ok_parts == 2;
    ck.outcome = format!(
        "{} declarations; record, expected list and axiom report name the same set, each once",
        names.len()
    );
    v.checks.insert("declaration-set".into(), ck);

    // Axiom policy against the report.
    let mut ck = Check::default();
    if let Some(Ok(rep)) = &report {
        ck.ran = true;
        ck.complete = true;
        let rep: BTreeMap<&str, BTreeSet<&str>> = rep
            .iter()
            .map(|(n, a)| (n.as_str(), a.iter().map(String::as_str).collect()))
            .collect();
        let fail_only = r
            .gates
            .iter()
            .filter(|g| g.kind == "axiom-policy")
            .all(|g| g.result == "fail")
            && r.dim("proof_kernel_verification").status == "not-claimed";
        let mut within = 0;
        for it in &d.items {
            let Some(obs) = rep.get(it.name.as_str()) else {
                continue;
            };
            match &it.axioms {
                None => ck.complete = false,
                Some(ax) => {
                    let rec: BTreeSet<&str> = ax.iter().map(String::as_str).collect();
                    if &rec != obs {
                        ck.problems += 1;
                        v.add(
                            Class::Mismatched,
                            "axiom-policy",
                            format!(
                                "`{}`: the record lists {rec:?}; the report shows {obs:?}",
                                it.name
                            ),
                        );
                    }
                }
            }
            let bad: Vec<&&str> = obs.iter().filter(|a| !effective.contains(**a)).collect();
            if bad.is_empty() {
                within += 1;
            } else if !fail_only {
                ck.problems += 1;
                v.add(
                    Class::Unsupported,
                    "axiom-policy",
                    format!(
                        "`{}` depends on {bad:?}, outside policy `{}`; only a record whose axiom-policy gates all fail and which claims no proof-kernel verification may carry it",
                        it.name, d.axiom_policy
                    ),
                );
            }
        }
        let eff: Vec<&str> = effective.iter().map(String::as_str).collect();
        ck.outcome = format!(
            "{within} of {} declarations within policy `{}` {{{}}}",
            d.items.len(),
            d.axiom_policy,
            eff.join(", ")
        );
    }
    v.checks.insert("axiom-policy".into(), ck);

    // Statements (M1): exact coverage, always reported.
    let mut ck = Check::default();
    if let Some(text) = d
        .statement_artifact
        .as_deref()
        .and_then(|a| v.art_text(a))
        .map(str::to_string)
    {
        ck.ran = true;
        ck.complete = true;
        match parse_statement_blocks(&text) {
            Err(e) => {
                ck.problems += 1;
                v.add(Class::Mismatched, "statement-record", e);
            }
            Ok(blocks) => {
                let mut by: BTreeMap<&str, Vec<&str>> = BTreeMap::new();
                for (n, b) in &blocks {
                    by.entry(n.as_str()).or_default().push(b.as_str());
                }
                let mut cov = Coverage {
                    total: d.items.len(),
                    ..Default::default()
                };
                for it in &d.items {
                    let Some(h) = &it.statement_sha256 else {
                        cov.without.push(it.name.clone());
                        continue;
                    };
                    match by.get(it.name.as_str()).map(Vec::as_slice) {
                        Some([b]) => {
                            let actual = sha256_hex(b.as_bytes());
                            if &actual == h {
                                cov.pinned += 1;
                            } else {
                                ck.problems += 1;
                                v.add(
                                    Class::Mismatched,
                                    "statement-record",
                                    format!("`{}`: elaborated statement has SHA-256 {actual}; the record pins {h}", it.name),
                                );
                            }
                        }
                        Some(_) => {
                            ck.problems += 1;
                            v.add(
                                Class::Mismatched,
                                "statement-record",
                                format!(
                                    "`{}` appears more than once in the statement record",
                                    it.name
                                ),
                            );
                        }
                        None => {
                            ck.problems += 1;
                            v.add(
                                Class::Mismatched,
                                "statement-record",
                                format!("`{}` has a pinned statement but no block in the statement record", it.name),
                            );
                        }
                    }
                }
                ck.outcome = format!(
                    "{} of {} elaborated statements pinned and equal",
                    cov.pinned, cov.total
                );
                if !cov.without.is_empty() {
                    let _ = write!(
                        ck.outcome,
                        "; without statement evidence: {}",
                        cov.without.join(", ")
                    );
                }
                v.statement_coverage = Some(cov);
            }
        }
    } else if !d.items.is_empty() {
        v.statement_coverage = Some(Coverage {
            pinned: 0,
            total: d.items.len(),
            without: d.items.iter().map(|i| i.name.clone()).collect(),
        });
    }
    v.checks.insert("statement-record".into(), ck);
}

fn set_diff(
    v: &mut Validation,
    a_name: &str,
    a: &BTreeSet<&str>,
    b_name: &str,
    b: &BTreeSet<&str>,
) -> usize {
    let mut n = 0;
    let only_a: Vec<&&str> = a.difference(b).collect();
    let only_b: Vec<&&str> = b.difference(a).collect();
    if !only_a.is_empty() {
        n += 1;
        v.add(
            Class::Mismatched,
            "declaration-set",
            format!("in the {a_name} but not the {b_name}: {only_a:?}"),
        );
    }
    if !only_b.is_empty() {
        n += 1;
        v.add(
            Class::Mismatched,
            "declaration-set",
            format!("in the {b_name} but not the {a_name}: {only_b:?}"),
        );
    }
    n
}

/// B3: a replay is transcript-consistent when its own evidence root holds the
/// pinned transcript and separately stored regenerated files, the transcript's
/// structured fields name the record's source and toolchain, list exactly the
/// stored regenerated files, report exit 0, and each regenerated file equals
/// its reference. Operator identity is asserted only; a pinned signature is
/// hashed and never read as proof of execution.
fn check_replay(root: &Path, r: &Record, p: &Replay, v: &mut Validation) -> bool {
    let at = format!("replay {}", p.id);
    let before = v.findings.len();
    let want_root = format!("{REPLAYS_DIR}/{}/{}", r.id, p.id.to_ascii_lowercase());
    if p.evidence_root != want_root {
        v.add(
            Class::Malformed,
            &at,
            format!("evidence_root must be `{want_root}` (replay evidence is stored apart from source evidence)"),
        );
        return false;
    }
    if p.operator_identity != "asserted" {
        v.add(
            Class::Unsupported,
            &at,
            "operator_identity `authenticated` needs an authentication mechanism this registry lacks; record `asserted`",
        );
    }
    if !matches!(p.independence.as_str(), "author" | "asserted-independent") {
        v.add(
            Class::Unsupported,
            &at,
            "a replay operator is `author` or `asserted-independent`; independence cannot be established without authenticated identities",
        );
    }
    let ts = read_pinned(
        root,
        &format!("{}/{}", p.evidence_root, p.transcript.path),
        &p.transcript.sha256,
        &format!("{at} transcript"),
        v,
    );
    if let Some(s) = &p.signature {
        let _ = read_pinned(
            root,
            &format!("{}/{}", p.evidence_root, s.path),
            &s.sha256,
            &format!("{at} signature"),
            v,
        );
    }
    for (reference, pin) in &p.regenerated {
        let st = read_pinned(
            root,
            &format!("{}/{}", p.evidence_root, pin.path),
            &pin.sha256,
            &format!("{at} regenerated {}", pin.path),
            v,
        );
        if let Some(h) = st.actual_sha256.clone().filter(|_| st.verified()) {
            if let Some(refh) = v
                .artifacts
                .get(reference)
                .and_then(|s| s.actual_sha256.clone())
            {
                if refh != h {
                    v.add(
                        Class::Mismatched,
                        &at,
                        format!(
                            "regenerated `{}` has SHA-256 {h}; reference `{reference}` has {refh}",
                            pin.path
                        ),
                    );
                }
            }
        }
    }
    if p.regenerated.is_empty() {
        v.add(
            Class::Unsupported,
            &at,
            "a replay lists the regenerated files it stores",
        );
    }
    if let Some(text) = ts.text().filter(|_| ts.verified()) {
        match parse_transcript(text) {
            Err(e) => v.add(
                Class::Unsupported,
                &at,
                format!("transcript is not `{TRANSCRIPT_FORMAT}`: {e}"),
            ),
            Ok(t) => {
                v.replay_tools
                    .insert(p.id.clone(), t.tools.iter().cloned().collect());
                if t.repository
                    .as_deref()
                    .is_none_or(|x| !same_repository(x, &r.repository))
                {
                    v.add(
                        Class::Mismatched,
                        &at,
                        "transcript source-repository differs from source.repository",
                    );
                }
                if t.commit.as_deref() != Some(r.commit.as_str()) {
                    v.add(
                        Class::Mismatched,
                        &at,
                        "transcript source-commit differs from source.commit",
                    );
                }
                let lean = r.toolchain.as_ref().and_then(|tc| tc.lean.as_deref());
                if lean.is_none() || t.toolchain.as_deref() != lean {
                    v.add(
                        Class::Mismatched,
                        &at,
                        "transcript toolchain differs from toolchain.lean",
                    );
                }
                let want: BTreeMap<_, _> = r
                    .toolchain
                    .iter()
                    .flat_map(|t| t.dependencies.iter().cloned())
                    .collect();
                let got: BTreeMap<_, _> = t.dependencies.iter().cloned().collect();
                if want != got || got.len() != t.dependencies.len() {
                    v.add(
                        Class::Mismatched,
                        &at,
                        "transcript dependency revisions differ from toolchain.dependencies",
                    );
                }
                if t.exit != Some(0) {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "transcript does not report `exit 0`",
                    );
                }
                let tr: BTreeMap<String, String> = t
                    .regenerated
                    .iter()
                    .map(|(h, p)| (p.clone(), h.clone()))
                    .collect();
                let listed: BTreeMap<String, String> = p
                    .regenerated
                    .iter()
                    .map(|(_, q)| (q.path.clone(), q.sha256.clone()))
                    .collect();
                if tr.len() != t.regenerated.len() || tr != listed {
                    v.add(
                        Class::Mismatched,
                        &at,
                        "transcript-derived regenerated hashes differ from the stored regenerated files",
                    );
                }
            }
        }
    }
    let ok = v.findings.len() == before;
    v.replays.push((
        p.id.clone(),
        if ok {
            format!(
                "transcript-consistent: {} regenerated file(s) equal their references; operator `{}` asserted, unauthenticated{}{}",
                p.regenerated.len(),
                p.operator,
                if p.signature.is_some() {
                    "; signature pinned, unverified, never proof of execution"
                } else {
                    ""
                },
                match v.replay_tools.get(&p.id) {
                    Some(m) if !m.is_empty() => format!(
                        "; tools reported by the transcript (not independently observed): {}",
                        m.iter()
                            .map(|(n, ver)| format!("{n} {ver}"))
                            .collect::<Vec<_>>()
                            .join(", ")
                    ),
                    _ => String::new(),
                }
            )
        } else {
            "not transcript-consistent".into()
        },
    ));
    ok
}

fn check_gate(
    reg: &Registry,
    r: &Record,
    g: &Gate,
    reproduced_ok: &BTreeSet<String>,
    v: &mut Validation,
) {
    let at = format!("gate {}", g.id);
    // Void and pass consistency (H2).
    match (g.result.as_str(), g.void_reason.is_some()) {
        ("void", false) => v.add(Class::Malformed, &at, "a void gate states its void_reason"),
        ("void", true) => {}
        (res, true) => v.add(
            Class::Malformed,
            &at,
            format!("result `{res}` with a void_reason is inconsistent"),
        ),
        _ => {}
    }
    if g.result == "void" && !r.findings.iter().any(|f| f.refs.contains(&g.id)) {
        v.add(
            Class::Unsupported,
            &at,
            "a void gate is referenced by a recorded finding that explains it",
        );
    }
    // Registry tool requirements (H2).
    for (_, tools, min, _) in reg
        .tools
        .iter()
        .filter(|(k, _, _, l)| k == &g.kind && (l.is_empty() || l.contains(&g.level)))
    {
        let declared: BTreeSet<&str> = g.required_tools.iter().map(|(n, _)| n.as_str()).collect();
        let missing = tools.iter().any(|t| !declared.contains(t.as_str()));
        if missing || declared.len() < *min {
            v.add(
                Class::Unsupported,
                &at,
                format!(
                    "kind `{}` must declare its required tools (registry: {}, at least {min}); a result without its tools declared supports nothing",
                    g.kind,
                    if tools.is_empty() { "any".to_string() } else { tools.join(", ") }
                ),
            );
        }
    }
    if g.result == "pass" {
        if let Some((t, _)) = g.required_tools.iter().find(|(_, o)| o == "unavailable") {
            v.add(
                Class::Unsupported,
                &at,
                format!("result `pass` with required tool `{t}` unavailable: a PASS line or exit status cannot stand for a check whose tool did not run"),
            );
        }
        if g.level != "reported" {
            if let Some((t, _)) = g.required_tools.iter().find(|(_, o)| o == "unrecorded") {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!("tool `{t}` is unrecorded, so the result stays at level `reported`"),
                );
            }
        }
    }
    // Artifact roles (M3).
    if let Some(roles) = reg.roles_for(&g.kind) {
        for a in &g.artifacts {
            if let Some(art) = r.artifact(a) {
                if !roles.contains(&art.role) {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!(
                            "artifact `{a}` has role `{}`; kind `{}` cites only {}",
                            art.role,
                            g.kind,
                            roles.join(", ")
                        ),
                    );
                }
            }
        }
    }
    if g.independence == "established-independent" {
        v.add(
            Class::Unsupported,
            &at,
            "independence cannot be established without authenticated identities; record `asserted-independent`",
        );
    }
    if (g.independence == "registry") != (g.level == "rechecked") {
        v.add(
            Class::Unsupported,
            &at,
            "independence `registry` belongs exactly to `rechecked` gates, whose results this registry re-derives",
        );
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
            } else {
                let names: Vec<String> = match g.kind.as_str() {
                    "source-identity" | "toolchain-pins" => {
                        let mut n: Vec<String> = g
                            .artifacts
                            .iter()
                            .filter(|a| r.artifact(a).is_some_and(|x| x.role == "sha256-list"))
                            .map(|a| format!("sha256-list {a}"))
                            .collect();
                        if g.kind == "toolchain-pins" && r.toolchain.is_some() {
                            n.push("toolchain".into());
                        }
                        n
                    }
                    k => vec![k.to_string()],
                };
                if names.is_empty() {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "level `rechecked` names no evidence this registry can recheck",
                    );
                }
                for n in names {
                    let ck = v.checks.get(&n).cloned().unwrap_or_default();
                    if !ck.ran || !ck.complete {
                        v.add(
                            Class::Unsupported,
                            &at,
                            format!("level `rechecked` needs check `{n}` to run on complete pinned evidence"),
                        );
                    }
                }
                if g.kind == "statement-record" {
                    let gap = v
                        .statement_coverage
                        .as_ref()
                        .is_some_and(|c| !c.without.is_empty());
                    let ack = r
                        .obligations
                        .iter()
                        .any(|o| o.status == "open" && o.refs.contains(&g.id));
                    if gap && !ack {
                        v.add(
                            Class::Unsupported,
                            &at,
                            "declarations without statement evidence must be acknowledged by an open obligation referencing this gate",
                        );
                    }
                }
            }
        }
        "reproduced" => {
            if !matches!(g.kind.as_str(), "replay" | "reference-comparison") {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!("level `reproduced` applies to replay or reference-comparison gates, not `{}`", g.kind),
                );
            }
            match &g.replay {
                Some(p) if reproduced_ok.contains(p) => {}
                Some(p) => v.add(
                    Class::Unsupported,
                    &at,
                    format!("replay `{p}` is not transcript-consistent"),
                ),
                None => v.add(
                    Class::Unsupported,
                    &at,
                    "level `reproduced` requires a transcript-consistent replay",
                ),
            }
            if g.independence == "author" {
                v.add(
                    Class::Unsupported,
                    &at,
                    "level `reproduced` requires an operator other than the author",
                );
            }
            // F05: recorded availability is the record's statement; at
            // `reproduced` every declared tool must also be reported by the
            // cited replay's pinned transcript.
            if let Some(p) = &g.replay {
                let named = v.replay_tools.get(p).cloned().unwrap_or_default();
                for (t, _) in &g.required_tools {
                    if !named.contains_key(t) {
                        v.add(
                            Class::Unsupported,
                            &at,
                            format!("tool `{t}` is declared by the record but not reported by replay `{p}`'s transcript (`rlt-replay: tool {t} VERSION`); recorded availability alone does not reach `reproduced`"),
                        );
                    }
                }
            }
        }
        _ => {}
    }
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

fn evidence_basis_kinds(name: &str) -> &'static [&'static str] {
    match name {
        "written_specification" => &["specification"],
        "formal_statement" => &["statement-record", "declaration-set"],
        "proof_kernel_verification" => &["build", "replay", "axiom-policy", "reference-comparison"],
        "executable_reproduction" => &["replay", "reference-comparison"],
        "implementation_correspondence" => &["implementation-correspondence"],
        _ => &[],
    }
}

fn check_dimension(
    reg: &Registry,
    r: &Record,
    name: &str,
    d: &Dim,
    open_refs: &BTreeSet<&str>,
    v: &mut Validation,
) {
    let at = format!("dimension {name}");
    let basis: Vec<&Gate> = d.basis.iter().filter_map(|b| r.gate(b)).collect();
    let basis_pass = |v: &mut Validation| {
        for g in &basis {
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
    if EVIDENCE_DIMS.contains(&name) {
        if !EVIDENCE_STATUS.contains(&d.status.as_str()) {
            bad_status(v, &at, &d.status, EVIDENCE_STATUS);
            return;
        }
        if d.status == "not-claimed" {
            if !d.basis.is_empty() {
                v.add(Class::Malformed, &at, "`not-claimed` takes no basis");
            }
            return;
        }
        if basis.is_empty() {
            v.add(
                Class::Unsupported,
                &at,
                format!("status `{}` claimed with no basis gate", d.status),
            );
            return;
        }
        basis_pass(v);
        let kinds = evidence_basis_kinds(name);
        for g in &basis {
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
            && !basis
                .iter()
                .any(|g| g.kind == "build" || g.kind == "replay")
        {
            v.add(
                Class::Unsupported,
                &at,
                "proof-kernel verification needs a build or replay gate: an axiom report alone records dependencies, not kernel acceptance",
            );
        }
        if name == "formal_statement"
            && level_rank(&d.status) > level_rank("committed")
            && !basis.iter().any(|g| g.kind == "statement-record")
        {
            v.add(
                Class::Unsupported,
                &at,
                "declaration names alone cannot establish statement fidelity: a status above `committed` needs a statement-record basis gate",
            );
        }
        let floor = basis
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
        return;
    }
    match name {
        "physical_observation" => {
            if !PHYSICAL_STATUS.contains(&d.status.as_str()) {
                bad_status(v, &at, &d.status, PHYSICAL_STATUS);
                return;
            }
            if d.status == "evidence-submitted" {
                if basis.is_empty() {
                    v.add(
                        Class::Unsupported,
                        &at,
                        "evidence-submitted with no physical-measurement gate",
                    );
                }
                for g in &basis {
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
                basis_pass(v);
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
                return;
            }
            if d.status != "accepted" {
                if d.authority.is_some() || d.requires.is_some() || !d.basis.is_empty() {
                    v.add(
                        Class::Malformed,
                        &at,
                        format!("status `{}` takes no authority, requires or basis (record reported decisions as observations)", d.status),
                    );
                }
                return;
            }
            let Some(auth) = &d.authority else {
                v.add(Class::Unsupported, &at, "acceptance names its authority");
                return;
            };
            if d.date.is_none() {
                v.add(Class::Unsupported, &at, "acceptance names its date");
            }
            let Some((_, required)) = reg.acceptance.iter().find(|(a, _)| a == auth) else {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!("authority `{auth}` has no registered acceptance policy (external/registry.yaml)"),
                );
                return;
            };
            if let Some(q) = &d.requires {
                let a: BTreeSet<&String> = q.iter().collect();
                let b: BTreeSet<&String> = required.iter().collect();
                if a != b {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!(
                            "requirements are registry-controlled: `{auth}` requires {}; the record states {}",
                            required.join(", "),
                            q.join(", ")
                        ),
                    );
                }
            }
            // F04: an acceptance decision is an authority's act. Stored bytes
            // establish at most evidence consistency (an asserted review, a
            // transcript-consistent replay), never that the authority made
            // the decision; without an implemented trust root, `accepted`
            // is recorded only as a reported observation.
            let root_of = reg
                .trust_roots
                .iter()
                .find(|(a, _)| a == auth)
                .map(|(_, t)| t.as_str())
                .unwrap_or("none");
            if !TRUST_ROOTS_IMPLEMENTED.contains(&root_of) {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!("authority `{auth}` has trust root `{root_of}`: stored bytes establish evidence consistency, never that `{auth}` made the decision; record it as a reported observation (observations[]) until a trust root is specified and implemented"),
                );
            }
            basis_pass(v);
            for q in required {
                let met = basis.iter().any(|g| {
                    g.result == "pass"
                        && match q.as_str() {
                            "independent-replay" => {
                                g.kind == "replay"
                                    && g.independence == "asserted-independent"
                                    && g.level == "reproduced"
                            }
                            "rlt-review" => g.kind == "review",
                            _ => false,
                        }
                });
                if !met {
                    v.add(
                        Class::Unsupported,
                        &at,
                        match q.as_str() {
                            "independent-replay" => "requirement `independent-replay` needs a passing replay gate, asserted-independent, at level `reproduced` (transcript-consistent); record the decision as a reported observation until then".to_string(),
                            _ => format!("requirement `{q}` is met by no passing basis gate"),
                        },
                    );
                }
            }
            for g in &basis {
                if g.level == "reported" && !open_refs.contains(g.id.as_str()) {
                    v.add(
                        Class::Unsupported,
                        &at,
                        format!("basis gate {} is only reported; an open obligation must reference it until its evidence is pinned", g.id),
                    );
                }
            }
        }
        "upstream_contribution" => {
            if UPSTREAM_MAINTAINER_STATES.contains(&d.status.as_str()) {
                v.add(
                    Class::Unsupported,
                    &at,
                    format!(
                        "status `{}` is a maintainer action; without a provenance mechanism it is recorded only as a reported observation (observations[])",
                        d.status
                    ),
                );
                return;
            }
            if !UPSTREAM_STATUS.contains(&d.status.as_str()) {
                bad_status(v, &at, &d.status, UPSTREAM_STATUS);
                return;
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
        }
        _ => {}
    }
}

// ---------------------------------------------------------------------------
// Listing.

/// Every entry of `external/records/`, sorted by file name.
pub fn list_records(root: &Path) -> Result<Vec<String>, String> {
    let dir = evidence_file_dir(root, RECORDS_DIR)?;
    let mut out = vec![];
    for e in std::fs::read_dir(dir).map_err(|e| format!("{RECORDS_DIR}: {}", e.kind()))? {
        let e = e.map_err(|e| e.to_string())?;
        out.push(format!("{RECORDS_DIR}/{}", e.file_name().to_string_lossy()));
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

fn coverage_text(c: &Coverage) -> String {
    format!(
        "{} of {} declarations have a pinned elaborated statement",
        c.pinned, c.total
    )
}

fn observation_text(o: &Observation) -> String {
    format!(
        "reported {} by {} on {} ({})",
        o.state, o.by, o.date, o.method
    )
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
            row(
                &mut t,
                "baseline",
                &format!("{br} @ {bc} (ancestry: scripts/check-external.py --git)"),
            );
        }
        let verified = r
            .artifacts
            .iter()
            .filter(|a| v.artifacts.get(&a.id).is_some_and(|s| s.verified()))
            .count();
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
                    "{} ({} research, {} upstream, {} test); axiom policy `{}`",
                    d.items.len(),
                    o("research"),
                    o("upstream"),
                    o("test"),
                    d.axiom_policy
                ),
            );
        }
        if let Some(c) = &v.statement_coverage {
            row(&mut t, "statements", &coverage_text(c));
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
                for o in &d.observations {
                    let _ = writeln!(t, "  {:<32}{}", "", observation_text(o));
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
                    let _ = writeln!(t, "  {:<14}tool {tool}: {o} (as recorded)", "");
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
    for (n, c) in &v.checks {
        if c.ran {
            row(
                &mut t,
                "check",
                &format!(
                    "{n}: {}{}",
                    if c.problems == 0 {
                        ""
                    } else {
                        "DISAGREES — "
                    },
                    c.outcome
                ),
            );
        } else {
            row(
                &mut t,
                "check",
                &format!("{n}: not run (evidence not pinned)"),
            );
        }
    }
    for (id, line) in &v.replays {
        row(&mut t, "replay", &format!("{id} {line}"));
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
        ("format".into(), s("rlt-external-validation/2")),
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
                                (
                                    "reported_observations".into(),
                                    Json::Arr(
                                        d.observations
                                            .iter()
                                            .map(|x| s(&observation_text(x)))
                                            .collect(),
                                    ),
                                ),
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
        "statement_coverage".into(),
        match &v.statement_coverage {
            None => Json::Null,
            Some(c) => Json::Obj(vec![
                ("pinned".into(), Json::Int(c.pinned as i64)),
                ("total".into(), Json::Int(c.total as i64)),
                ("without".into(), strs(&c.without)),
            ]),
        },
    ));
    o.push((
        "checks".into(),
        Json::Arr(
            v.checks
                .iter()
                .map(|(n, c)| {
                    Json::Obj(vec![
                        ("check".into(), s(n)),
                        ("ran".into(), Json::Bool(c.ran)),
                        ("complete".into(), Json::Bool(c.complete)),
                        ("problems".into(), Json::Int(c.problems as i64)),
                        ("outcome".into(), s(&c.outcome)),
                    ])
                })
                .collect(),
        ),
    ));
    o.push((
        "replays".into(),
        Json::Arr(
            v.replays
                .iter()
                .map(|(id, x)| Json::Obj(vec![("id".into(), s(id)), ("outcome".into(), s(x))]))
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
                r.dim("research_acceptance").status.clone(),
                r.dim("upstream_contribution").status.clone(),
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
