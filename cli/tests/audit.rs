//! RLT-AGENT-001: `rlt audit` (rlt-claim/1 → rlt-audit/1). Positive cases,
//! determinism, and adversarial controls modelled on RLT-ROADMAP-001 §4.6.
//! Every non-positive case must fail closed: no VERIFIED, non-zero exit.

use rlt_cli::audit::{
    audit_bytes, result_digest, verify_result, Audit, AUDIT_SCHEMA, CLAIM_SCHEMA,
};
use rlt_cli::sha256_hex;
use rlt_cli::strictjson::{canonical, parse, pretty, Value};
use std::path::{Path, PathBuf};

const DEFS: &str = "definitions/double.rlt";
const DEFS_PIN: &str = "8dabb459817f7b225419456080a4e81eb675daf9a830dba529192ff50cfbc2f7";
const Q: &str = "4ad55192222576e3901abc4ee7ea5a6760b64ff212e8c55796ab9847e423b00c";
const PEANO_ADD: &str = "1a3f83444a06fdfbd02c9af2a5881b47137ba102a675a4e012c84be477b10a0d";
const F3: &str = "tests/definitions/certificates/F3_double_two.rlt";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn sha_at(rel: &str) -> String {
    sha256_hex(&std::fs::read(root().join(rel)).unwrap())
}

fn scratch(name: &str, body: &[u8]) -> String {
    let rel = format!("target/audit-tests/{name}");
    let full = root().join(&rel);
    std::fs::create_dir_all(full.parent().unwrap()).unwrap();
    let _ = std::fs::remove_file(&full);
    std::fs::write(&full, body).unwrap();
    rel
}

fn esc(s: &str) -> String {
    let mut o = String::new();
    rlt_cli::explain::json_string(s, &mut o);
    o
}

/// The double(2) = 4 claim with a path certificate; `extra` is spliced in.
fn double_claim(cert: &str, cert_sha: &str, extra: &str) -> String {
    format!(
        r#"{{"format":"rlt-claim/1","id":"T-DOUBLE",
  "statement":{{"written":"double(2) = 4","convention":"NAT-FUN","mode":"unconditional",
    "definitions":{{"path":"{DEFS}","sha256":"{DEFS_PIN}"}}}},
  "axiom_set":{{"id":"ROBINSON-Q","sha256":"{Q}"}},
  "certificate":{{"path":{},"sha256":"{cert_sha}"}}{extra}}}"#,
        esc(cert)
    )
}

fn run(s: &str) -> Audit {
    audit_bytes(&root(), s.as_bytes())
}

fn status(a: &Audit) -> &str {
    a.doc.get("status").and_then(Value::as_str).unwrap()
}

fn at<'a>(a: &'a Audit, path: &[&str]) -> &'a Value {
    let mut v = &a.doc;
    for k in path {
        v = v
            .get(k)
            .unwrap_or_else(|| panic!("missing {path:?} in {}", pretty(&a.doc)));
    }
    v
}

fn s<'a>(a: &'a Audit, path: &[&str]) -> &'a str {
    at(a, path)
        .as_str()
        .unwrap_or_else(|| panic!("{path:?} not a string"))
}

fn fails_closed(a: &Audit, expect_status: &str, expect_exit: i32) {
    assert_eq!(status(a), expect_status, "{}", pretty(&a.doc));
    assert_eq!(a.exit, expect_exit);
    assert_ne!(
        s(a, &["evidence", "mathematical", "status"]).get(..11),
        Some("ESTABLISHED"),
        "no mathematical status may survive a failed audit"
    );
}

#[test]
fn a01_supplied_certificate_verified_with_typed_provenance() {
    let a = run(&double_claim(F3, &sha_at(F3), ""));
    assert_eq!((status(&a), a.exit), ("VERIFIED", 0), "{}", pretty(&a.doc));
    assert_eq!(s(&a, &["kernel", "status"]), "ACCEPT");
    assert_eq!(s(&a, &["kernel", "certificate", "origin"]), "supplied-path");
    assert_eq!(s(&a, &["kernel", "definitions", "file"]), DEFS);
    assert_eq!(s(&a, &["kernel", "definitions", "sha256"]), DEFS_PIN);
    assert_eq!(
        at(&a, &["kernel", "definitions", "registered"]),
        &Value::Bool(true)
    );
    assert_eq!(at(&a, &["kernel", "assumptions"]), &Value::Arr(vec![]));
    assert_eq!(s(&a, &["kernel", "axiom_set", "sha256"]), Q);
    assert_eq!(s(&a, &["replay", "status"]), "REPRODUCED");
    assert_eq!(
        s(&a, &["evidence", "mathematical", "status"]),
        "ESTABLISHED"
    );
    assert_eq!(s(&a, &["discovery", "status"]), "NOT_REQUESTED");
    assert_eq!(s(&a, &["evidence", "physical", "status"]), "NOT_ASSESSED");
}

#[test]
fn a02_deterministic_result_digest_and_verification() {
    let c = double_claim(F3, &sha_at(F3), r#","discovery":{"bounds":{"depth":3}}"#);
    let a = run(&c);
    let b = run(&c);
    assert_eq!(status(&a), "VERIFIED");
    assert_eq!(s(&a, &["result_sha256"]), s(&b, &["result_sha256"]));
    assert_eq!(result_digest(&a.doc).unwrap(), s(&a, &["result_sha256"]));
    let text = pretty(&a.doc);
    assert_eq!(
        verify_result(text.as_bytes()).unwrap(),
        s(&a, &["result_sha256"])
    );
    // Any change to the body is detected.
    let tampered = text.replacen("\"VERIFIED\"", "\"NOT_VERIFIED\"", 1);
    assert!(verify_result(tampered.as_bytes()).is_err());
    // Key order and whitespace in the request do not change the claim identity.
    let reordered = canonical(&parse(c.as_bytes()).unwrap());
    let r = run(&reordered);
    assert_eq!(s(&a, &["claim", "sha256"]), s(&r, &["claim", "sha256"]));
    assert_eq!(s(&a, &["result_sha256"]), s(&r, &["result_sha256"]));
}

#[test]
fn a03_discovery_proves_and_replays_independently() {
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-PLUS-TWO","statement":{{"written":"∀x. x + 2 = x + 1 + 1","convention":"NAT-LOGIC","mode":"unconditional"}},"axiom_set":{{"id":"ROBINSON-Q","sha256":"{Q}"}},"discovery":{{}}}}"#
    );
    let a = run(&c);
    assert_eq!((status(&a), a.exit), ("VERIFIED", 0), "{}", pretty(&a.doc));
    assert_eq!(s(&a, &["discovery", "status"]), "PROVED");
    assert_eq!(s(&a, &["discovery", "replay", "status"]), "REPRODUCED");
    assert_eq!(s(&a, &["kernel", "certificate", "origin"]), "discovered");
    let p = s(&a, &["discovery", "certificate", "path"]);
    assert!(p.starts_with("target/rlt-audit/"));
    assert_eq!(sha_at(p), s(&a, &["discovery", "certificate", "sha256"]));
}

#[test]
fn a04_not_found_within_bounds_is_not_a_refutation_and_not_verified() {
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-FALSE","statement":{{"written":"2 + 2 = 5","convention":"NAT-DEC","mode":"unconditional"}},"axiom_set":{{"id":"PEANO-ADD","sha256":"{PEANO_ADD}"}},"discovery":{{"bounds":{{"depth":2,"budget":2000}}}}}}"#
    );
    let a = run(&c);
    fails_closed(&a, "NOT_VERIFIED", 1);
    assert_eq!(s(&a, &["discovery", "status"]), "NOT_FOUND_WITHIN_BOUNDS");
}

#[test]
fn a05_identity_mismatches_fail_closed_before_checking() {
    // Stale certificate hash.
    let a = run(&double_claim(F3, &"0".repeat(64), ""));
    fails_closed(&a, "IDENTITY_MISMATCH", 3);
    assert_eq!(at(&a, &["kernel"]), &Value::Null);
    // Axiom-set pin.
    let c = double_claim(F3, &sha_at(F3), "").replace(Q, &"1".repeat(64));
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
    // Unknown axiom set.
    let c = double_claim(F3, &sha_at(F3), "").replace("ROBINSON-Q", "MY-AXIOMS");
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
    // Definitions pin.
    let c = double_claim(F3, &sha_at(F3), "").replace(DEFS_PIN, &"2".repeat(64));
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
    // Unregistered source and wrong commit.
    let c = double_claim(
        F3,
        &sha_at(F3),
        r#","source":{"registry":"NO-SUCH-SOURCE","commit":"abc"}"#,
    );
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
    let c = double_claim(
        F3,
        &sha_at(F3),
        r#","source":{"registry":"LEAN-CORE-NAT-DVD","commit":"0000000"}"#,
    );
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
    // Computational artifact whose bytes changed.
    let art = scratch("artifact.txt", b"observed 4\n");
    let c = double_claim(
        F3,
        &sha_at(F3),
        &format!(
            r#","evidence":{{"computational":[{{"id":"run1","description":"x","artifact":{{"path":"{art}","sha256":"{}"}}}}]}}"#,
            "3".repeat(64)
        ),
    );
    fails_closed(&run(&c), "IDENTITY_MISMATCH", 3);
}

#[test]
fn a06_inline_certificates() {
    let bytes = std::fs::read_to_string(root().join(F3)).unwrap();
    let mk = |sha: &str| {
        format!(
            r#"{{"format":"rlt-claim/1","id":"T-INLINE","statement":{{"written":"double(2) = 4","convention":"NAT-FUN","mode":"unconditional","definitions":{{"path":"{DEFS}","sha256":"{DEFS_PIN}"}}}},"axiom_set":{{"id":"ROBINSON-Q","sha256":"{Q}"}},"certificate":{{"inline":{},"sha256":"{sha}"}}}}"#,
            esc(&bytes)
        )
    };
    let a = run(&mk(&sha256_hex(bytes.as_bytes())));
    assert_eq!(status(&a), "VERIFIED", "{}", pretty(&a.doc));
    assert_eq!(
        s(&a, &["kernel", "certificate", "origin"]),
        "supplied-inline"
    );
    fails_closed(&run(&mk(&"4".repeat(64))), "IDENTITY_MISMATCH", 3);
}

#[test]
fn a07_certificate_for_another_statement_is_refused_although_the_kernel_accepts() {
    let p1 = "tests/prover/certificates/P1_symmetry.rlt";
    let a = run(&double_claim(p1, &sha_at(p1), ""));
    fails_closed(&a, "STATEMENT_MISMATCH", 1);
    assert_eq!(s(&a, &["kernel", "status"]), "ACCEPT");
    // Whitespace counts: the written statement is bound exactly.
    let c = double_claim(F3, &sha_at(F3), "").replace("double(2) = 4", "double(2)=4");
    fails_closed(&run(&c), "STATEMENT_MISMATCH", 1);
    // A conditional proof is not an unconditional theorem.
    let p5 = "tests/prover/certificates/P5_conditional.rlt";
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-COND","statement":{{"written":"7 = 2 × 3 + 1","convention":"NAT-DEC","mode":"unconditional"}},"axiom_set":{{"id":"PEANO-ADD","sha256":"{PEANO_ADD}"}},"certificate":{{"path":"{p5}","sha256":"{}"}}}}"#,
        sha_at(p5)
    );
    fails_closed(&run(&c), "STATEMENT_MISMATCH", 1);
    // Stated as conditional with the same Γ it verifies, and says so.
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-COND","statement":{{"written":"7 = 2 × 3 + 1","convention":"NAT-DEC","mode":"conditional","assumptions":[{{"name":"h1","written":"2 × 3 = 6"}},{{"name":"h2","written":"6 + 1 = 7"}}]}},"axiom_set":{{"id":"PEANO-ADD","sha256":"{PEANO_ADD}"}},"certificate":{{"path":"{p5}","sha256":"{}"}}}}"#,
        sha_at(p5)
    );
    let a = run(&c);
    assert_eq!(status(&a), "VERIFIED", "{}", pretty(&a.doc));
    assert_eq!(
        s(&a, &["evidence", "mathematical", "status"]),
        "ESTABLISHED_UNDER_ASSUMPTIONS"
    );
    let Value::Arr(g) = at(&a, &["kernel", "assumptions"]) else {
        panic!()
    };
    assert_eq!(g.len(), 2);
}

#[test]
fn a08_rejected_certificate_and_unregistered_definitions() {
    let bad = std::fs::read_to_string(root().join(F3))
        .unwrap()
        .replace("(trans s1 s6)", "(trans s6 s1)");
    let rel = scratch("rejected.rlt", bad.as_bytes());
    let a = run(&double_claim(&rel, &sha_at(&rel), ""));
    fails_closed(&a, "NOT_VERIFIED", 1);
    assert_ne!(s(&a, &["kernel", "status"]), "ACCEPT");

    let evil = scratch("evil.rlt", b"(rlt-definitions\n  (id DOUBLE)\n  (convention NAT-LOGIC)\n  (domain Nat)\n  (define-function double (x) (+ x 1)\n    (written \"double(x) := x + 1\")\n    (origin rlt-authored)))\n");
    let esha = sha_at(&evil);
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-EVIL","statement":{{"written":"double(2) = 3","convention":"NAT-FUN","mode":"unconditional","definitions":{{"path":"{evil}","sha256":"{esha}"}}}},"axiom_set":{{"id":"ROBINSON-Q","sha256":"{Q}"}},"discovery":{{}}}}"#
    );
    let a = run(&c);
    assert_ne!(status(&a), "VERIFIED", "{}", pretty(&a.doc));
    assert_ne!(a.exit, 0);
}

#[test]
fn a09_malformed_requests_are_invalid() {
    let good = double_claim(F3, &sha_at(F3), "");
    let cases: Vec<(&str, String)> = vec![
        ("duplicate key", good.replacen("\"id\":\"T-DOUBLE\"", "\"id\":\"T-DOUBLE\",\"id\":\"X\"", 1)),
        ("unknown key", good.replacen("\"id\"", "\"verdict\":\"ACCEPT\",\"id\"", 1)),
        ("wrong format", good.replace("rlt-claim/1", "rlt-claim/2")),
        ("traversal", double_claim("../etc/passwd.rlt", &"0".repeat(64), "")),
        ("absolute", double_claim("/etc/passwd", &"0".repeat(64), "")),
        ("dot", double_claim("./tests/x.rlt", &"0".repeat(64), "")),
        ("float", good.replace("\"certificate\"", "\"discovery\":{\"bounds\":{\"depth\":1.5}},\"certificate\"")),
        ("over ceiling", good.replace("\"certificate\"", "\"discovery\":{\"bounds\":{\"depth\":99}},\"certificate\"")),
        ("trailing", format!("{good} {{}}")),
        ("yaml", "format: rlt-claim/1\nid: X\n".into()),
        ("quote in statement", good.replace("double(2) = 4", "double(2) = 4\\\" (axioms X")),
        ("control char", good.replace("double(2) = 4", "double(2) = 4\\n")),
        ("assumptions while unconditional", good.replace("\"mode\":\"unconditional\"", "\"mode\":\"unconditional\",\"assumptions\":[{\"name\":\"h\",\"written\":\"0 = 0\"}]")),
        ("bad sha", double_claim(F3, "ABC", "")),
        ("upper-case sha", double_claim(F3, &sha_at(F3).to_uppercase(), "")),
        ("not object", "[]".into()),
        ("empty", String::new()),
        ("reserved limits", good.replace("\"certificate\"", "\"limits\":{},\"certificate\"")),
        ("physical status", good.replace("\"certificate\"", "\"evidence\":{\"physical\":{\"applicability\":\"established\"}},\"certificate\"")),
    ];
    for (name, c) in cases {
        let a = run(&c);
        assert_eq!(
            (status(&a), a.exit),
            ("INVALID_REQUEST", 2),
            "{name}: {}",
            pretty(&a.doc)
        );
        assert!(a.doc.get("kernel").is_none(), "{name}");
        assert!(
            matches!(a.doc.get("errors"), Some(Value::Arr(e)) if !e.is_empty()),
            "{name}"
        );
    }
    let a = audit_bytes(&root(), &[0xff, 0xfe]);
    assert_eq!(status(&a), "INVALID_REQUEST");
}

#[test]
fn a10_symlinked_certificate_is_refused() {
    let link = root().join("target/audit-tests/link.rlt");
    std::fs::create_dir_all(link.parent().unwrap()).unwrap();
    let _ = std::fs::remove_file(&link);
    std::os::unix::fs::symlink(root().join(F3), &link).unwrap();
    fails_closed(
        &run(&double_claim(
            "target/audit-tests/link.rlt",
            &sha_at(F3),
            "",
        )),
        "IDENTITY_MISMATCH",
        3,
    );
}

#[test]
fn a11_channels_never_promote_status() {
    let art = scratch("artifact-ok.txt", b"observed 4\n");
    let extra = format!(
        r#","evidence":{{"computational":[{{"id":"run1","description":"simulation output","artifact":{{"path":"{art}","sha256":"{}"}}}}],"physical":{{"applicability":"claimed","claims":["a measured mass is 4 units"]}}}},"semantic":{{"proposed_status":"exact"}},"lean":[{{"file":"lean/X.lean","theorem":"t"}}],"source":{{"registry":"LEAN-CORE-NAT-DVD","commit":"6a10ac8c22beadecabdbb0919c2b50214762f91d","excerpts":["not a registered excerpt"]}}"#,
        sha_at(&art)
    );
    let a = run(&double_claim(F3, &sha_at(F3), &extra));
    assert_eq!(status(&a), "VERIFIED", "{}", pretty(&a.doc));
    assert_eq!(s(&a, &["evidence", "physical", "status"]), "UNESTABLISHED");
    let Value::Arr(comp) = at(&a, &["evidence", "computational"]) else {
        panic!()
    };
    assert_eq!(
        comp[0].get("status").and_then(Value::as_str),
        Some("IDENTITY_VERIFIED")
    );
    assert_eq!(s(&a, &["semantic", "recorded_status"]), "none");
    assert_eq!(s(&a, &["lean", "status"]), "NOT_RUN");
    assert_eq!(s(&a, &["source", "upstream"]), "NOT_RUN");
    let Value::Arr(ob) = at(&a, &["obligations"]) else {
        panic!()
    };
    let kinds: Vec<&str> = ob
        .iter()
        .filter_map(|o| o.get("kind").and_then(Value::as_str))
        .collect();
    for k in [
        "physical-correspondence",
        "semantic-assessment",
        "lean",
        "source-upstream",
        "source-excerpt",
        "computational-evidence",
    ] {
        assert!(kinds.contains(&k), "missing obligation {k}: {kinds:?}");
    }
}

#[test]
fn a12_nothing_to_check_is_not_verified() {
    let c = format!(
        r#"{{"format":"rlt-claim/1","id":"T-EMPTY","statement":{{"written":"0 = 0","convention":"NAT-DEC","mode":"unconditional"}},"axiom_set":{{"id":"PEANO-ADD","sha256":"{PEANO_ADD}"}}}}"#
    );
    fails_closed(&run(&c), "NOT_VERIFIED", 1);
}

#[test]
fn a13_cli_contract_out_path_and_schemas() {
    let rlt = env!("CARGO_BIN_EXE_rlt");
    let claim = root().join(scratch(
        "cli-claim.json",
        double_claim(F3, &sha_at(F3), "").as_bytes(),
    ));
    let out = root().join("target/audit-tests/cli-out.json");
    let _ = std::fs::remove_file(&out);
    let o = std::process::Command::new(rlt)
        .arg("--root")
        .arg(root())
        .arg("audit")
        .arg(&claim)
        .arg("--out")
        .arg(&out)
        .output()
        .unwrap();
    assert_eq!(
        o.status.code(),
        Some(0),
        "{}",
        String::from_utf8_lossy(&o.stderr)
    );
    let v = std::process::Command::new(rlt)
        .args(["audit", "--verify-result"])
        .arg(&out)
        .output()
        .unwrap();
    assert_eq!(v.status.code(), Some(0));
    // Tracked files are never overwritten.
    let before = std::fs::read(root().join("README.md")).unwrap();
    let o = std::process::Command::new(rlt)
        .arg("--root")
        .arg(root())
        .arg("audit")
        .arg(&claim)
        .arg("--out")
        .arg(root().join("README.md"))
        .output()
        .unwrap();
    assert_eq!(o.status.code(), Some(2));
    assert_eq!(std::fs::read(root().join("README.md")).unwrap(), before);
    // Non-audit untracked file is not overwritten either.
    let other = scratch("not-audit.txt", b"keep me");
    let o = std::process::Command::new(rlt)
        .arg("--root")
        .arg(root())
        .arg("audit")
        .arg(&claim)
        .arg("--out")
        .arg(root().join(&other))
        .output()
        .unwrap();
    assert_eq!(o.status.code(), Some(2));
    assert_eq!(std::fs::read(root().join(&other)).unwrap(), b"keep me");
    // Schemas are valid strict JSON and versioned.
    for sch in [CLAIM_SCHEMA, AUDIT_SCHEMA] {
        let v = parse(sch.as_bytes()).unwrap();
        assert!(v
            .get("title")
            .and_then(Value::as_str)
            .unwrap()
            .ends_with("/1"));
    }
}
