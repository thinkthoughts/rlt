//! RLT-EXT-001: `rlt external` positive controls and adversarial cases.
//!
//! Every negative case runs in a scratch repository root under
//! `target/ext001/` holding a copy of `external/`, mutated in one way, and
//! asserts the verdict class and exit status. The committed records are
//! never modified. Cases 1–12 follow the RLT-EXT-001 brief; docs/RLT-EXT-001B-SPEC.md
//! §9 lists them with their expected results.

use rlt_cli::external::{
    self, parse_axiom_report, parse_decl_list, parse_sha256_list, parse_statement_blocks, Class,
};
use rlt_cli::sha256_hex;
use std::path::{Path, PathBuf};
use std::process::Command;

const C: &str = "external/records/floatspec-rlt-fp-001c.yaml";
const D: &str = "external/records/floatspec-rlt-fp-001d.yaml";
const EV_C: &str = "external/evidence/floatspec/1511f2b5ef3e5354533ca2691c55802df9e70433";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn copy_dir(from: &Path, to: &Path) {
    std::fs::create_dir_all(to).unwrap();
    for e in std::fs::read_dir(from).unwrap() {
        let e = e.unwrap();
        let t = to.join(e.file_name());
        if e.file_type().unwrap().is_dir() {
            copy_dir(&e.path(), &t);
        } else {
            std::fs::copy(e.path(), &t).unwrap();
        }
    }
}

/// A scratch root with a fresh copy of `external/`.
fn scratch(name: &str) -> PathBuf {
    let dir = root().join("target/ext001").join(name);
    let _ = std::fs::remove_dir_all(&dir);
    copy_dir(&root().join("external"), &dir.join("external"));
    dir
}

fn edit(dir: &Path, rel: &str, from: &str, to: &str) {
    let p = dir.join(rel);
    let s = std::fs::read_to_string(&p).unwrap();
    assert!(s.contains(from), "{rel} lacks {from:?}");
    std::fs::write(&p, s.replacen(from, to, 1)).unwrap();
}

/// Replace evidence bytes and re-pin the record to the new hash, so the case
/// exercises a recheck rather than the hash check.
fn edit_evidence_and_repin(dir: &Path, record: &str, ev_rel: &str, from: &str, to: &str) {
    let p = dir.join(ev_rel);
    let old = std::fs::read(&p).unwrap();
    let s = String::from_utf8(old.clone()).unwrap();
    assert!(s.contains(from), "{ev_rel} lacks {from:?}");
    let new = s.replacen(from, to, 1);
    std::fs::write(&p, &new).unwrap();
    edit(dir, record, &sha256_hex(&old), &sha256_hex(new.as_bytes()));
}

fn rlt(dir: &Path, args: &[&str]) -> (String, i32) {
    let out = Command::new(env!("CARGO_BIN_EXE_rlt"))
        .arg("--root")
        .arg(dir)
        .args(args)
        .output()
        .unwrap();
    (
        String::from_utf8_lossy(&out.stdout).to_string(),
        out.status.code().unwrap_or(-1),
    )
}

/// Validate through the library and the binary; both must agree.
fn verdict(dir: &Path, record: &str) -> (Class, Vec<external::Finding>, i32) {
    let v = external::validate(dir, record);
    let (_, code) = rlt(dir, &["external", "validate", record]);
    assert_eq!(code, v.exit(), "binary and library disagree");
    (v.class(), v.findings, code)
}

fn expect(dir: &Path, record: &str, class: Class, exit: i32, needle: &str) {
    let (c, f, code) = verdict(dir, record);
    assert_eq!(c, class, "findings: {f:#?}");
    assert_eq!(code, exit);
    assert!(
        f.iter()
            .any(|x| x.message.contains(needle) || x.at.contains(needle)),
        "no finding mentions {needle:?}: {f:#?}"
    );
}

// ---------------------------------------------------------------------------
// Positive controls.

#[test]
fn p1_pilot_records_are_consistent() {
    for r in [C, D] {
        let (c, f, code) = verdict(&root(), r);
        assert_eq!(c, Class::Consistent, "{r}: {f:#?}");
        assert_eq!(code, 0);
    }
}

#[test]
fn p2_output_is_deterministic() {
    for args in [
        vec!["external", "validate", C],
        vec!["external", "inspect", D],
        vec!["external", "validate", C, "--format", "json"],
        vec!["external", "list"],
    ] {
        let a = rlt(&root(), &args);
        let b = rlt(&root(), &args);
        assert_eq!(a, b, "{args:?}");
        assert_eq!(a.1, 0, "{args:?}: {}", a.0);
    }
}

#[test]
fn p3_reports_state_the_scope_of_the_verdict() {
    let (t, _) = rlt(&root(), &["external", "inspect", C]);
    for s in [
        "verdict         CONSISTENT",
        "external-evidence-only",
        "recheck         G-AX axiom-policy: 31 of 31 declarations within {propext, Classical.choice, Quot.sound}",
        "recheck         G-STMT statement-record: 27 of 31 elaborated statements equal their pins",
        "implementation_correspondence   not-claimed",
        "physical_observation            not-claimed",
        "research_acceptance             accepted ← G-VPS, G-REVIEW",
        "Mathematical truth, authenticated provenance, implementation and physical correspondence are not established",
    ] {
        assert!(t.contains(s), "missing {s:?} in\n{t}");
    }
    let (j, _) = rlt(&root(), &["external", "validate", D, "--format", "json"]);
    assert!(j.contains("\"verdict\": \"CONSISTENT\""));
    assert!(j.contains("\"provenance_authenticated\": false"));
    let (l, _) = rlt(&root(), &["external", "list"]);
    assert!(l.contains("ext.floatspec.rlt-fp-001d         research accepted  upstream submitted"));
}

#[test]
fn p4_usage_errors_are_malformed() {
    for args in [
        vec!["external"],
        vec!["external", "frobnicate"],
        vec!["external", "validate"],
        vec!["external", "validate", C, "--format", "xml"],
        vec!["external", "list", "extra"],
    ] {
        assert_eq!(rlt(&root(), &args).1, 2, "{args:?}");
    }
}

#[test]
fn p5_evidence_parsers() {
    let r = parse_axiom_report(
        "'a.b' depends on axioms: [propext,\n Quot.sound]\n'c' does not depend on any axioms\n",
    )
    .unwrap();
    assert_eq!(
        r,
        vec![
            ("a.b".into(), vec!["propext".into(), "Quot.sound".into()]),
            ("c".into(), vec![])
        ]
    );
    assert!(parse_axiom_report("noise\n'a' depends on axioms: [x]\n").is_err());
    assert!(parse_axiom_report("'a' depends on axioms: [x] trailing\n").is_err());
    assert_eq!(parse_decl_list("# c\n\nA\n B \n"), vec!["A", "B"]);
    let h = "a".repeat(64);
    assert_eq!(
        parse_sha256_list(&format!("{h}  x/y\n")).unwrap(),
        vec![(h.clone(), "x/y".to_string())]
    );
    assert!(parse_sha256_list(&format!("{h} x\n")).is_err());
    let b = parse_statement_blocks("A : P\n  ∧ Q\ndef B : T :=\nfun x => x\nC : R\n").unwrap();
    assert_eq!(
        b,
        vec![
            ("A".into(), "A : P\n  ∧ Q\n".into()),
            ("B".into(), "def B : T :=\nfun x => x\n".into()),
            ("C".into(), "C : R\n".into())
        ]
    );
}

// ---------------------------------------------------------------------------
// 1. Duplicate declaration identities.

#[test]
fn n01a_duplicate_declaration_in_record() {
    let d = scratch("n01a");
    edit(
        &d,
        C,
        "    - name: RLTFP001C.C02_abs_sub_error_le\n",
        "    - name: RLTFP001C.C01_operand_error_decomposition\n",
    );
    expect(&d, C, Class::Malformed, 2, "duplicate declaration identity");
}

#[test]
fn n01b_duplicate_audit_entry_in_evidence() {
    let d = scratch("n01b");
    let line = "'RLTFP001C.C02_abs_sub_error_le' depends on axioms: [propext, Classical.choice, Quot.sound]\n";
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        line,
        &format!("{line}{line}"),
    );
    expect(&d, C, Class::Mismatched, 3, "audits a declaration twice");
}

// 2. Missing expected declaration.

#[test]
fn n02a_record_omits_a_declaration() {
    let d = scratch("n02a");
    let p = d.join(C);
    let s = std::fs::read_to_string(&p).unwrap();
    let start = s.find("    - name: RLTFP001C.C06_round_sub_eq\n").unwrap();
    let end = start + s[start..].find("    - name: RLTFP001C.C07_total").unwrap();
    std::fs::write(&p, format!("{}{}", &s[..start], &s[end..])).unwrap();
    expect(&d, C, Class::Mismatched, 3, "RLTFP001C.C06_round_sub_eq");
}

#[test]
fn n02b_expected_list_omits_a_declaration() {
    let d = scratch("n02b");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/expected_declarations.txt"),
        "RLTFP001C.C06_round_sub_eq\n",
        "",
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "in the record but not the expected list",
    );
}

// 3. Unexpected declaration substitution.

#[test]
fn n03_declaration_substitution() {
    let d = scratch("n03");
    edit(
        &d,
        C,
        "name: RLTFP001C.C05_sterbenz_rounded_operands",
        "name: RLTFP001C.C05_sterbenz_rounded_operands_weak",
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "C05_sterbenz_rounded_operands_weak",
    );
}

// 4. Disallowed axiom.

#[test]
fn n04a_evidence_shows_disallowed_axiom() {
    let d = scratch("n04a");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]",
    );
    let (c, f, code) = verdict(&d, C);
    assert_eq!((c, code), (Class::Mismatched, 3), "{f:#?}");
    assert!(f.iter().any(|x| x.class == Class::Unsupported
        && x.message
            .contains("disallowed axiom(s) [\"sorryAx\"]; the gate claims `pass`")));
}

#[test]
fn n04b_record_and_evidence_both_show_disallowed_axiom() {
    let d = scratch("n04b");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]",
    );
    edit(
        &d,
        C,
        "    - name: RLTFP001C.C06_round_sub_eq\n      origin: research\n      axioms: [propext, Classical.choice, Quot.sound]",
        "    - name: RLTFP001C.C06_round_sub_eq\n      origin: research\n      axioms: [propext, sorryAx, Classical.choice, Quot.sound]",
    );
    expect(&d, C, Class::Unsupported, 1, "sorryAx");
}

// 5. Modified reference evidence.

#[test]
fn n05_modified_reference_evidence() {
    let d = scratch("n05");
    let p = d.join(format!(
        "{EV_C}/research/rlt-fp-001c/reference/statements.txt"
    ));
    let s = std::fs::read_to_string(&p).unwrap();
    std::fs::write(&p, s.replacen("≤ u * (|x| + |y|)", "≤ u * |x| + |y|", 1)).unwrap();
    expect(&d, C, Class::Mismatched, 3, "artifact statements-ref");
}

#[test]
fn n05b_modified_statement_with_repin_is_caught_per_declaration() {
    let d = scratch("n05b");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/statements.txt"),
        "≤ u * (|x| + |y|)",
        "≤ u * |x| + |y|",
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "RLTFP001C.C03_abs_sub_error_of_rel_common",
    );
}

// 6. Missing artifact.

#[test]
fn n06_missing_artifact() {
    let d = scratch("n06");
    std::fs::remove_file(d.join(format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt")))
        .unwrap();
    let (c, f, code) = verdict(&d, C);
    assert_eq!((c, code), (Class::Missing, 2), "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.at == "artifact axioms-ref" && x.message.contains("not found")));
    // The rechecks that need it say so instead of passing.
    assert!(f.iter().any(|x| x
        .message
        .contains("is not verified, so the recheck cannot run")));
}

#[test]
fn n06b_missing_record() {
    let d = scratch("n06b");
    expect(
        &d,
        "external/records/absent.yaml",
        Class::Missing,
        2,
        "not found",
    );
}

// 7. Incorrect source identity.

#[test]
fn n07a_other_commit() {
    let d = scratch("n07a");
    edit(
        &d,
        C,
        "  commit: \"1511f2b5ef3e5354533ca2691c55802df9e70433\"",
        "  commit: \"3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c\"",
    );
    expect(&d, C, Class::Mismatched, 3, "evidence_root names commit");
}

#[test]
fn n07b_abbreviated_commit() {
    let d = scratch("n07b");
    edit(
        &d,
        C,
        "  commit: \"1511f2b5ef3e5354533ca2691c55802df9e70433\"",
        "  commit: \"1511f2b5\"",
    );
    expect(&d, C, Class::Malformed, 2, "full 40-character");
}

#[test]
fn n07c_pull_request_head_differs_from_source() {
    let d = scratch("n07c");
    edit(
        &d,
        D,
        "head_commit: \"3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c\"",
        "head_commit: \"1511f2b5ef3e5354533ca2691c55802df9e70433\"",
    );
    expect(&d, D, Class::Mismatched, 3, "head_commit");
}

// 8. Missing required verification tool.

#[test]
fn n08a_void_gate_reasserted_as_pass() {
    let d = scratch("n08a");
    edit(&d, D, "    result: void\n", "    result: pass\n");
    expect(
        &d,
        D,
        Class::Unsupported,
        1,
        "required tool `rg` unavailable",
    );
}

#[test]
fn n08b_pass_gate_with_unavailable_tool() {
    let d = scratch("n08b");
    edit(
        &d,
        C,
        "      - {name: grep, observed: unrecorded}",
        "      - {name: grep, observed: unavailable}",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "required tool `grep` unavailable",
    );
}

#[test]
fn n08c_void_gate_without_finding() {
    let d = scratch("n08c");
    edit(&d, D, "    refs: [G-HYG-1, G-HYG-2]", "    refs: [G-HYG-2]");
    expect(
        &d,
        D,
        Class::Unsupported,
        1,
        "void gate is referenced by a recorded finding",
    );
}

// 9. Unsupported promotion to accepted status.

#[test]
fn n09a_upstream_accepted_without_maintainer_decision() {
    let d = scratch("n09a");
    edit(&d, D, "    status: submitted\n", "    status: merged\n");
    expect(&d, D, Class::Unsupported, 1, "submission is not acceptance");
}

#[test]
fn n09b_research_acceptance_without_independent_replay() {
    let d = scratch("n09b");
    edit(
        &d,
        C,
        "    basis: [G-VPS, G-REVIEW]",
        "    basis: [G-WS, G-REVIEW]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "requirement `independent-replay`",
    );
}

#[test]
fn n09c_reproduced_level_without_transcript() {
    let d = scratch("n09c");
    edit(
        &d,
        C,
        "  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reported",
        "  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reproduced",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "requires a replay entry with a pinned transcript",
    );
}

#[test]
fn n09d_dimension_above_its_basis_level() {
    let d = scratch("n09d");
    edit(
        &d,
        C,
        "  executable_reproduction:\n    status: reported",
        "  executable_reproduction:\n    status: reproduced",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "exceeds the weakest basis level",
    );
}

#[test]
fn n09e_reported_acceptance_basis_without_open_obligation() {
    let d = scratch("n09e");
    edit(
        &d,
        C,
        "  - id: O1\n    status: open\n    refs: [G-VPS, G-BUILD, executable_reproduction]",
        "  - id: O1\n    status: discharged\n    refs: [G-VPS, G-BUILD, executable_reproduction]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "basis gate G-VPS is only reported",
    );
}

#[test]
fn n09f_rechecked_level_for_a_kind_that_cannot_be_rechecked() {
    let d = scratch("n09f");
    edit(
        &d,
        C,
        "  - id: G-BUILD\n    kind: build\n    result: pass\n    level: reported",
        "  - id: G-BUILD\n    kind: build\n    result: pass\n    level: rechecked",
    );
    expect(&d, C, Class::Unsupported, 1, "this registry rechecks only");
}

#[test]
fn n09g_statement_gap_not_acknowledged() {
    let d = scratch("n09g");
    edit(
        &d,
        C,
        "    refs: [G-STMT, formal_statement]",
        "    refs: [formal_statement]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "without statement evidence must be acknowledged",
    );
}

// 10. Path traversal and symbolic-link escape.

#[test]
fn n10a_artifact_path_traversal() {
    let d = scratch("n10a");
    edit(
        &d,
        C,
        "    path: research/rlt-fp-001c/SPEC.md",
        "    path: ../../../../Cargo.toml",
    );
    expect(&d, C, Class::Malformed, 2, "plain components");
}

#[cfg(unix)]
#[test]
fn n10b_artifact_symlink_escape() {
    let d = scratch("n10b");
    let p = d.join(format!("{EV_C}/research/rlt-fp-001c/SPEC.md"));
    std::fs::remove_file(&p).unwrap();
    std::os::unix::fs::symlink(root().join("Cargo.toml"), &p).unwrap();
    expect(&d, C, Class::Malformed, 2, "symbolic link");
}

#[cfg(unix)]
#[test]
fn n10c_symlinked_evidence_directory() {
    let d = scratch("n10c");
    let p = d.join(format!("{EV_C}/research/rlt-fp-001c/reference"));
    let moved = d.join("elsewhere");
    std::fs::rename(&p, &moved).unwrap();
    std::os::unix::fs::symlink(&moved, &p).unwrap();
    expect(&d, C, Class::Malformed, 2, "symbolic link");
}

#[cfg(unix)]
#[test]
fn n10d_symlinked_record() {
    let d = scratch("n10d");
    let p = d.join(C);
    std::fs::rename(&p, d.join("outside.yaml")).unwrap();
    std::os::unix::fs::symlink(d.join("outside.yaml"), &p).unwrap();
    expect(&d, C, Class::Malformed, 2, "symbolic link");
}

#[test]
fn n10e_record_path_outside_the_registry() {
    for (r, needle) in [
        ("external/records/../../Cargo.toml", "external records are"),
        ("external/records/../evidence/x.yaml", "plain components"),
        ("Cargo.toml", "external records are"),
    ] {
        expect(&root(), r, Class::Malformed, 2, needle);
    }
}

#[test]
fn n10f_evidence_root_traversal() {
    let d = scratch("n10f");
    edit(
        &d,
        C,
        "evidence_root: external/evidence/floatspec/1511f2b5ef3e5354533ca2691c55802df9e70433",
        "evidence_root: external/evidence/../../kernel",
    );
    expect(&d, C, Class::Malformed, 2, "evidence_root");
}

// 11. Citing an external record as a native RLT theorem.

#[test]
fn n11a_record_claiming_native_authority() {
    let d = scratch("n11a");
    edit(
        &d,
        C,
        "rlt_authority: external-evidence-only",
        "rlt_authority: native-theorem",
    );
    expect(&d, C, Class::Unsupported, 1, "never a native RLT theorem");
}

#[test]
fn n11b_kernel_fields_are_not_part_of_the_format() {
    let d = scratch("n11b");
    edit(
        &d,
        C,
        "format: rlt-external/1\n",
        "format: rlt-external/1\nkernel: {verdict: ACCEPT, axioms: ROBINSON-Q}\n",
    );
    expect(&d, C, Class::Malformed, 2, "unknown field `kernel`");
}

#[test]
fn n11c_native_paths_refuse_external_records() {
    let dir = root().join("target/ext001");
    std::fs::create_dir_all(&dir).unwrap();
    let sha = sha256_hex(&std::fs::read(root().join(C)).unwrap());
    let proof = format!(
        "(rlt-proof\n  (id EXT001.cite_external)\n  (convention NAT-DEC)\n  (goal \"0 = 0\")\n  (mode unconditional)\n  (axioms PEANO-ADD)\n  (cites\n    (X \"{C}\" \"{sha}\"))\n  (steps\n    (s1 (= 0 0) (cite X))))\n"
    );
    std::fs::write(dir.join("cite_external.rlt"), proof).unwrap();
    let (t, code) = rlt(&root(), &["check", "target/ext001/cite_external.rlt"]);
    assert_eq!(code, 2, "{t}");
    assert!(t.contains(".rlt path"), "{t}");
    // An external record never names a registered axiom set.
    let proof2 = "(rlt-proof\n  (id EXT001.axioms_external)\n  (convention NAT-DEC)\n  (goal \"0 = 0\")\n  (mode unconditional)\n  (axioms ext.floatspec.rlt-fp-001c)\n  (steps\n    (s1 (= 0 0) (refl 0))))\n";
    std::fs::write(dir.join("axioms_external.rlt"), proof2).unwrap();
    let (t, code) = rlt(&root(), &["check", "target/ext001/axioms_external.rlt"]);
    assert_eq!(code, 2, "{t}");
    // Statement-record and dependency commands refuse it.
    assert_eq!(rlt(&root(), &["explain", C]).1, 2);
    assert_ne!(rlt(&root(), &["deps", C]).1, 0);
}

// 12. Promoting mathematical verification into physical validation.

#[test]
fn n12a_physical_evidence_from_mathematical_gates() {
    let d = scratch("n12a");
    edit(
        &d,
        C,
        "  physical_observation:\n    status: not-claimed",
        "  physical_observation:\n    status: evidence-submitted\n    basis: [G-AX, G-VPS]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "mathematical verification never establishes physical observation",
    );
}

#[test]
fn n12b_physical_establishment_word() {
    let d = scratch("n12b");
    edit(
        &d,
        C,
        "  physical_observation:\n    status: not-claimed",
        "  physical_observation:\n    status: validated",
    );
    expect(&d, C, Class::Unsupported, 1, "establishment judgment");
}

#[test]
fn n12c_hardware_correspondence_from_axiom_audit() {
    let d = scratch("n12c");
    edit(
        &d,
        C,
        "  implementation_correspondence:\n    status: not-claimed",
        "  implementation_correspondence:\n    status: rechecked\n    basis: [G-AX]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "cannot support implementation_correspondence",
    );
}

// Provenance.

#[test]
fn n13_authenticated_provenance_without_mechanism() {
    let d = scratch("n13");
    edit(&d, C, "  authenticated: false", "  authenticated: true");
    expect(&d, C, Class::Unsupported, 1, "no authentication mechanism");
}

// Strict input shape.

#[test]
fn n14_yaml_shape_is_strict() {
    for (name, from, to, needle) in [
        (
            "n14a",
            "format: rlt-external/1\n",
            "format: rlt-external/2\n",
            "is not `rlt-external/1`",
        ),
        (
            "n14b",
            "id: ext.floatspec.rlt-fp-001c\n",
            "id: ext.floatspec.rlt-fp-001c\nid: other\n",
            "duplicated key",
        ),
        (
            "n14c",
            "title: \"RLT-FP-001C",
            "title: &a \"RLT-FP-001C",
            "anchors are refused",
        ),
    ] {
        let d = scratch(name);
        edit(&d, C, from, to);
        expect(&d, C, Class::Malformed, 2, needle);
    }
}

#[test]
fn n15_list_reports_the_most_severe_record() {
    let d = scratch("n15");
    std::fs::remove_file(d.join(format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt")))
        .unwrap();
    let (t, code) = rlt(&d, &["external", "list"]);
    assert_eq!(code, 2, "{t}");
    assert!(t.contains("MISSING     ext.floatspec.rlt-fp-001c"), "{t}");
    assert!(t.contains("CONSISTENT  ext.floatspec.rlt-fp-001d"), "{t}");
}

// The structural schema stays in step with the validator.

#[test]
fn p6_schema_matches_validator_vocabulary() {
    use yaml_rust2::{Yaml, YamlLoader};
    let text =
        std::fs::read_to_string(root().join("external/schema/rlt-external-1.schema.json")).unwrap();
    let s = &YamlLoader::load_from_str(&text).unwrap()[0];
    let keys = |y: &Yaml| -> Vec<String> {
        let mut v: Vec<String> = y
            .as_hash()
            .unwrap()
            .keys()
            .map(|k| k.as_str().unwrap().to_string())
            .collect();
        v.sort();
        v
    };
    let strs = |y: &Yaml| -> Vec<String> {
        let mut v: Vec<String> = y
            .as_vec()
            .unwrap()
            .iter()
            .map(|k| k.as_str().unwrap().to_string())
            .collect();
        v.sort();
        v
    };
    let sorted = |a: &[&str]| -> Vec<String> {
        let mut v: Vec<String> = a.iter().map(|x| x.to_string()).collect();
        v.sort();
        v
    };
    assert_eq!(keys(&s["properties"]), sorted(external::TOP_KEYS));
    assert_eq!(strs(&s["required"]), sorted(external::TOP_REQUIRED));
    let gp = &s["properties"]["gates"]["items"]["properties"];
    assert_eq!(strs(&gp["kind"]["enum"]), sorted(external::GATE_KINDS));
    assert_eq!(strs(&gp["result"]["enum"]), sorted(external::RESULTS));
    assert_eq!(strs(&gp["level"]["enum"]), sorted(external::LEVELS));
    assert_eq!(
        strs(&s["properties"]["artifacts"]["items"]["properties"]["role"]["enum"]),
        sorted(external::ARTIFACT_ROLES)
    );
    let dims: Vec<&str> = external::DIMENSIONS.iter().map(|(n, _)| *n).collect();
    assert_eq!(
        keys(&s["properties"]["dimensions"]["properties"]),
        sorted(&dims)
    );
    assert_eq!(
        strs(&s["$defs"]["evidence_dimension"]["properties"]["status"]["enum"]),
        sorted(external::EVIDENCE_STATUS)
    );
}
