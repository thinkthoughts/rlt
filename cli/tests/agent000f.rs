//! RLT-AGENT-000f acceptance obligations F01–F07, completed on the
//! RLT-AGENT-001 integration branch. F08 (fmt, clippy, full suite) and F09
//! (no kernel diff) are run by `scripts/agent-001-acceptance.sh`.
//!
//! Typed definition provenance is carried in `CheckOutcome.definitions` from
//! the loader. These tests bind each obligation to executable behaviour.

use rlt_cli::explain::{explain, kernel_fields, legacy_kernel_fields, render_json};
use rlt_cli::{check_file_exploratory, check_file_outcome, sha256_hex, ACCEPT, EXPLORATORY};
use std::path::{Path, PathBuf};

const PROOF: &str = "tests/definitions/certificates/F3_double_two.rlt";
const DEFS: &str = "definitions/double.rlt";
const PIN: &str = "8dabb459817f7b225419456080a4e81eb675daf9a830dba529192ff50cfbc2f7";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn sha_at(rel: &str) -> String {
    sha256_hex(&std::fs::read(root().join(rel)).unwrap())
}

fn scratch(name: &str, body: &str) -> String {
    let rel = format!("target/agent000f/{name}");
    let full = root().join(&rel);
    std::fs::create_dir_all(full.parent().unwrap()).unwrap();
    std::fs::write(&full, body).unwrap();
    rel
}

fn record(id: &str, proof: &str, pin: Option<&str>, goal: &str) -> String {
    let pin_line = pin
        .map(|p| format!("  definitions_sha256: \"{p}\"\n"))
        .unwrap_or_default();
    let body = format!(
        "format: rlt-statement/1\nid: {id}\nsubject: \"Synthetic provenance test only; no semantic source match claimed\"\nsource:\n  registry: LEAN-CORE-NAT-DVD\n  commit: 6a10ac8c22beadecabdbb0919c2b50214762f91d\n  excerpts:\n    - \"dvd a b := Exists (fun c => b = a * c)\"\nkernel:\n  proof: {proof}\n  sha256: {}\n  convention: NAT-FUN\n{pin_line}  axiom_set: ROBINSON-Q\n  axiom_set_sha256: 4ad55192222576e3901abc4ee7ea5a6760b64ff212e8c55796ab9847e423b00c\n  checked_goal: \"{goal}\"\n  assumptions: []\nsemantic:\n  status: unassessed\nphysical:\n  applicability: not-applicable\n  reason: \"arithmetic test\"\n",
        sha_at(proof)
    );
    scratch(&format!("{id}.yaml"), &body)
}

fn assert_provenance(x: &rlt_cli::explain::Explanation, used: &[&str]) {
    let k = x.kernel.as_ref().expect("kernel block");
    assert_eq!(k.verdict, "ACCEPT", "{}", k.check_report);
    assert_eq!(k.definitions_file.as_deref(), Some(DEFS));
    assert_eq!(k.definitions_sha256.as_deref(), Some(PIN));
    assert_eq!(k.definitions_used, used);
    let j = render_json(x);
    assert!(j.contains(&format!("\"file\": \"{DEFS}\"")), "{j}");
    assert!(
        !j.contains("spec/definitions.rlt"),
        "F04: no hardcoded NAT-DEF path: {j}"
    );
}

#[test]
fn f01_f02_f03_f04_pin_states_and_typed_provenance() {
    assert_eq!(sha_at(DEFS), PIN);
    let r = root();
    let correct = explain(&r, &record("AG-F01-CORRECT", PROOF, Some(PIN), "2 + 2 = 4"));
    assert_eq!(
        (correct.state.as_str(), correct.exit),
        ("current", 0),
        "{:?}",
        correct.problems
    );
    assert_provenance(&correct, &["double"]);

    let omitted = explain(&r, &record("AG-F02-OMITTED", PROOF, None, "2 + 2 = 4"));
    assert_eq!((omitted.state.as_str(), omitted.exit), ("stale", 3));
    assert_provenance(&omitted, &["double"]);
    assert_eq!(omitted.stale.len(), 1);
    assert_eq!(omitted.stale[0].what, "definitions sha256");
    assert_eq!(omitted.stale[0].current, PIN);

    let wrong = explain(
        &r,
        &record("AG-F03-WRONG", PROOF, Some(&"0".repeat(64)), "2 + 2 = 4"),
    );
    assert_eq!((wrong.state.as_str(), wrong.exit), ("stale", 3));
    assert_provenance(&wrong, &["double"]);
    // F03: the current digest reported is the digest of the loaded file.
    assert_eq!(wrong.stale[0].current, sha_at(DEFS));
}

#[test]
fn f05_nat_def_golden_and_no_definition_case_unchanged() {
    let r = root();
    let golden = |f: &str| std::fs::read_to_string(r.join("tests/explain-golden").join(f)).unwrap();
    let x = explain(&r, "statements/MOD30-CLASSIFICATION.yaml");
    assert_eq!(render_json(&x), golden("MOD30-CLASSIFICATION.json"));
    // A proof with no definitions carries no provenance object.
    let out = check_file_outcome(&r, &r.join("tests/prover/certificates/P1_symmetry.rlt"));
    assert_eq!(out.report.code, ACCEPT);
    assert!(out.definitions.is_none());
    let k = kernel_fields(&out, "p", "s");
    assert!(k.definitions_file.is_none() && k.definitions_sha256.is_none());
}

#[test]
fn f06_registered_nat_fun_bound_without_use_and_authority_boundaries() {
    let r = root();
    // A NAT-FUN certificate whose goal mentions no registered function.
    let cert = scratch(
        "F06_unused.rlt",
        &format!(
            "(rlt-proof\n  (id F06.unused)\n  (convention NAT-FUN)\n  (definitions \"{DEFS}\" \"{PIN}\")\n  (goal \"2 + 0 = 2\")\n  (mode unconditional)\n  (axioms ROBINSON-Q)\n  (steps\n    (s1 (= (+ 2 0) 2) (inst add_zero (x 2)))))\n"
        ),
    );
    let out = check_file_outcome(&r, &r.join(&cert));
    assert_eq!(out.report.code, ACCEPT, "{}", out.report.text);
    let d = out
        .definitions
        .as_ref()
        .expect("F06: NAT-FUN file bound even without use");
    assert_eq!((d.file.as_str(), d.sha256.as_str()), (DEFS, PIN));
    assert!(d.used.is_empty());
    assert!(d.registration.as_ref().unwrap().is_registered());

    // Rejected outcome: provenance never implies acceptance.
    let bad = scratch(
        "F06_reject.rlt",
        &format!(
            "(rlt-proof\n  (id F06.reject)\n  (convention NAT-FUN)\n  (definitions \"{DEFS}\" \"{PIN}\")\n  (goal \"double(2) = 5\")\n  (mode unconditional)\n  (axioms ROBINSON-Q)\n  (steps\n    (s1 (= (+ 2 0) 2) (inst add_zero (x 2)))))\n"
        ),
    );
    let out = check_file_outcome(&r, &r.join(&bad));
    assert_ne!(out.report.code, ACCEPT);
    assert!(out.theorem.is_none());
    let k = kernel_fields(&out, &bad, &sha_at(&bad));
    assert_ne!(k.verdict, "ACCEPT");

    // Malformed early outcome: no provenance, no theorem.
    let junk = scratch("F06_malformed.rlt", "(rlt-proof (id x)");
    let out = check_file_outcome(&r, &r.join(&junk));
    assert!(out.definitions.is_none() && out.theorem.is_none());

    // Exploratory outcome over unregistered bytes never acquires authority.
    let evil = scratch(
        "evil_double.rlt",
        "(rlt-definitions\n  (id DOUBLE)\n  (convention NAT-LOGIC)\n  (domain Nat)\n  (define-function double (x) (+ x 1)\n    (written \"double(x) := x + 1\")\n    (origin rlt-authored)))\n",
    );
    let esha = sha_at(&evil);
    let ecert = scratch(
        "F06_exploratory.rlt",
        &format!(
            "(rlt-proof\n  (id F06.exploratory)\n  (convention NAT-FUN)\n  (definitions \"{evil}\" \"{esha}\")\n  (goal \"double(2) = 3\")\n  (mode unconditional)\n  (axioms ROBINSON-Q)\n  (steps\n    (s1 (= (+ 2 1) (S (+ 2 0))) (inst add_succ (x 2) (y 0)))\n    (s2 (= (+ 2 0) 2) (inst add_zero (x 2)))\n    (s3 (= (S (+ 2 0)) 3) (cong S s2))\n    (s4 (= (+ 2 1) 3) (trans s1 s3))))\n"
        ),
    );
    let auth = check_file_outcome(&r, &r.join(&ecert));
    assert_ne!(auth.report.code, ACCEPT);
    assert!(auth.definitions.is_none());
    let ex = check_file_exploratory(&r, &r.join(&ecert));
    assert_eq!(ex.report.code, EXPLORATORY, "{}", ex.report.text);
    let k = kernel_fields(&ex, &ecert, &sha_at(&ecert));
    assert!(k.definitions_sha256.is_none() && k.definitions_file.is_none());
}

#[test]
fn f07_legacy_dependency_projection_and_fingerprint_unchanged() {
    let r = root();
    let out = check_file_outcome(&r, &r.join(PROOF));
    let legacy = legacy_kernel_fields(&out, PROOF, &sha_at(PROOF));
    assert!(legacy.definitions_used.is_empty() && legacy.definitions_sha256.is_none());
    let o = std::process::Command::new(env!("CARGO_BIN_EXE_rlt"))
        .args(["--root"])
        .arg(&r)
        .args(["deps", PROOF, "--format", "json"])
        .output()
        .unwrap();
    assert_eq!(o.status.code(), Some(0));
    let s = String::from_utf8(o.stdout).unwrap();
    assert!(s.contains("\"definitions_used\": []"), "{s}");
    assert!(
        s.contains("definitions none\\n"),
        "legacy fingerprint/1: {s}"
    );
    // `deps --verify-lib` (library identities unchanged) is run by
    // scripts/agent-001-acceptance.sh and the existing deps suite.
}
