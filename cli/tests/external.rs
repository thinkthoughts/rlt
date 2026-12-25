//! RLT-EXT-001 / RLT-EXT-001D: `rlt external` positive controls and
//! adversarial cases for record format `rlt-external/2`.
//!
//! Every negative case runs in a scratch repository root under
//! `target/ext001d/` holding a copy of `external/`, mutated in one way, and
//! asserts the verdict class and exit status. The committed records are
//! never modified. Cases `n01`–`n15` carry the RLT-EXT-001 brief's twelve
//! cases forward; `b*`, `h*`, `m*` turn every RLT-EXT-001C finding into a
//! permanent negative test (docs/RLT-EXT-001D-SPEC.md section 10).

use rlt_cli::external::{
    self, parse_axiom_report, parse_decl_list, parse_sha256_list, parse_statement_blocks,
    parse_transcript, Class, KEYSETS,
};
use rlt_cli::sha256_hex;
use std::path::{Path, PathBuf};
use std::process::Command;

const C: &str = "external/records/floatspec-rlt-fp-001c.yaml";
const D: &str = "external/records/floatspec-rlt-fp-001d.yaml";
const COMMIT_C: &str = "1511f2b5ef3e5354533ca2691c55802df9e70433";
const EV_C: &str = "external/evidence/floatspec/1511f2b5ef3e5354533ca2691c55802df9e70433";
const AX_OK: &str =
    "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]";
const AX_SORRY: &str = "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]";
const ITEM_OK: &str = "    - name: RLTFP001C.C06_round_sub_eq\n      origin: research\n      axioms: [propext, Classical.choice, Quot.sound]";
const ITEM_SORRY: &str = "    - name: RLTFP001C.C06_round_sub_eq\n      origin: research\n      axioms: [propext, sorryAx, Classical.choice, Quot.sound]";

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
    let dir = root().join("target/ext001d").join(name);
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

fn lower_to_committed(dir: &Path, gid: &str, kind: &str) {
    edit(
        dir,
        C,
        &format!("  - id: {gid}\n    kind: {kind}\n    result: pass\n    level: rechecked\n    independence: registry"),
        &format!("  - id: {gid}\n    kind: {kind}\n    result: pass\n    level: committed\n    independence: author"),
    );
}

/// Install a replay of the 001C references under the replay root and point
/// G-VPS at it. `transcript` receives the default well-formed transcript
/// lines and may rewrite them; `files` may rewrite the stored regenerated
/// bytes (by reference id).
fn add_replay(
    dir: &Path,
    transcript: impl Fn(Vec<String>) -> Vec<String>,
    files: impl Fn(&str, Vec<u8>) -> Vec<u8>,
) {
    let refs = [
        (
            "statements-ref",
            "research/rlt-fp-001c/reference/statements.txt",
        ),
        ("axioms-ref", "research/rlt-fp-001c/reference/axioms.txt"),
        ("source-ref", "research/rlt-fp-001c/reference/source.sha256"),
        ("pins-ref", "research/rlt-fp-001c/reference/pins.sha256"),
    ];
    let rroot = dir.join("external/replays/ext.floatspec.rlt-fp-001c/r-vps");
    std::fs::create_dir_all(&rroot).unwrap();
    let rec = std::fs::read_to_string(dir.join(C)).unwrap();
    let deps: Vec<String> = rec
        .lines()
        .filter(|l| l.contains(", rev: \""))
        .filter_map(|l| l.trim().strip_prefix("- {name: "))
        .map(|l| {
            let (n, r) = l.split_once(", rev: \"").unwrap();
            format!("rlt-replay: dependency {n} {}", r.trim_end_matches("\"}"))
        })
        .collect();
    let mut lines = vec![
        "rlt-replay-transcript/1".to_string(),
        "$ bash research/rlt-fp-001c/replay.sh".to_string(),
        "rlt-replay: source-repository https://github.com/thinkthoughts/FloatSpec".to_string(),
        format!("rlt-replay: source-commit {COMMIT_C}"),
        "rlt-replay: toolchain leanprover/lean4:v4.34.0-rc2".to_string(),
        "rlt-replay: tool lake Lake version 5.0.0-src+6a10ac8".to_string(),
        "rlt-replay: tool lean Lean (version 4.34.0-rc2, commit 6a10ac8c)".to_string(),
    ];
    lines.extend(deps);
    let mut regen = String::new();
    for (id, path) in refs {
        let bytes = files(id, std::fs::read(dir.join(EV_C).join(path)).unwrap());
        let name = format!("regenerated/{}", path.rsplit('/').next().unwrap());
        std::fs::create_dir_all(rroot.join("regenerated")).unwrap();
        std::fs::write(rroot.join(&name), &bytes).unwrap();
        let h = sha256_hex(&bytes);
        lines.push(format!("rlt-replay: regenerated {h}  {name}"));
        regen.push_str(&format!(
            "      - {{reference: {id}, path: {name}, sha256: \"{h}\"}}\n"
        ));
    }
    lines.push("rlt-replay: exit 0".to_string());
    let text = transcript(lines).join("\n") + "\n";
    std::fs::write(rroot.join("transcript.txt"), &text).unwrap();
    let replay = format!(
        "replays:\n  - id: R-VPS\n    evidence_root: external/replays/ext.floatspec.rlt-fp-001c/r-vps\n    operator: RLT FRO operator\n    operator_identity: asserted\n    environment: VPS\n    date: \"2026-12-06\"\n    independence: asserted-independent\n    transcript: {{path: transcript.txt, sha256: \"{}\"}}\n    regenerated:\n{regen}dimensions:\n",
        sha256_hex(text.as_bytes())
    );
    edit(dir, C, "dimensions:\n", &replay);
    edit(
        dir,
        C,
        "  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reported\n    independence: asserted-independent\n    reported_by: \"RLT FRO operator (thinkthoughts), independent VPS replay; transcript not pinned in this registry\"\n    date: \"2026-12-06\"\n    required_tools:\n      - {name: lake, observed: unrecorded}\n      - {name: lean, observed: unrecorded}",
        "  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reproduced\n    independence: asserted-independent\n    replay: R-VPS\n    reported_by: \"RLT FRO operator (thinkthoughts), independent VPS replay\"\n    date: \"2026-12-06\"\n    required_tools:\n      - {name: lake, observed: available}\n      - {name: lean, observed: available}",
    );
    edit(
        dir,
        C,
        "  executable_reproduction:\n    status: reported",
        "  executable_reproduction:\n    status: reproduced",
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
fn p3_reports_state_scope_coverage_and_observations() {
    let (t, _) = rlt(&root(), &["external", "inspect", C]);
    for s in [
        "verdict         CONSISTENT",
        "format          rlt-external/2",
        "statements      27 of 31 declarations have a pinned elaborated statement",
        "check           axiom-policy: 31 of 31 declarations within policy `lean4-standard` {Classical.choice, Quot.sound, propext}",
        "check           statement-record: 27 of 31 elaborated statements pinned and equal; without statement evidence: RLTFP001C.toy_round_13_10, RLTFP001C.toy_round_11_10, RLTFP001C.toy_round_6_5, FloatSpec.Core.Raux.mag_unique_pos",
        "research_acceptance             pending",
        "reported accepted by RLT FRO review on 2026-12-06",
        "implementation_correspondence   not-claimed",
        "physical_observation            not-claimed",
        "authenticated operator identity and execution",
    ] {
        assert!(t.contains(s), "missing {s:?} in\n{t}");
    }
    let (j, _) = rlt(&root(), &["external", "validate", C, "--format", "json"]);
    assert!(j.contains("\"pinned\": 27"), "{j}");
    assert!(j.contains("\"total\": 31"), "{j}");
    assert!(j.contains("\"verdict\": \"CONSISTENT\""));
    let (d, _) = rlt(&root(), &["external", "inspect", D]);
    assert!(
        d.contains("upstream_contribution           submitted"),
        "{d}"
    );
    assert!(
        d.contains("reported open by RLT-EXT-001 authoring session"),
        "{d}"
    );
    assert!(
        d.contains("statements      0 of 9 declarations have a pinned elaborated statement"),
        "{d}"
    );
    let (l, _) = rlt(&root(), &["external", "list"]);
    assert!(
        l.contains("ext.floatspec.rlt-fp-001c         research pending   upstream not-submitted"),
        "{l}"
    );
    assert!(
        l.contains("ext.floatspec.rlt-fp-001d         research pending   upstream submitted"),
        "{l}"
    );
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
        "'a.b' depends on axioms: [propext,\n Quot.sound]\n'c' does not depend on any axioms\n'd''' depends on axioms: [propext]\n",
    )
    .unwrap();
    assert_eq!(
        r,
        vec![
            ("a.b".into(), vec!["propext".into(), "Quot.sound".into()]),
            ("c".into(), vec![]),
            ("d''".into(), vec!["propext".into()]),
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
    let t = parse_transcript(&format!(
        "rlt-replay-transcript/1\nfree text\nrlt-replay: source-commit {COMMIT_C}\nrlt-replay: regenerated {h}  out/a.txt\nrlt-replay: exit 0\n"
    ))
    .unwrap();
    assert_eq!(t.commit.as_deref(), Some(COMMIT_C));
    assert_eq!(t.regenerated, vec![(h.clone(), "out/a.txt".to_string())]);
    assert_eq!(t.exit, Some(0));
    assert!(parse_transcript("not a transcript\n").is_err());
    assert!(
        parse_transcript("rlt-replay-transcript/1\nrlt-replay: exit 0\nrlt-replay: exit 0\n")
            .is_err()
    );
    assert!(parse_transcript("rlt-replay-transcript/1\nrlt-replay: unknown x\n").is_err());
}

/// Walk the JSON schema and check every object's property and required sets
/// against KEYSETS, path by path, and every enum against the validator.
#[test]
fn p6_schema_agrees_with_validator_keysets() {
    use yaml_rust2::{Yaml, YamlLoader};
    let text =
        std::fs::read_to_string(root().join("external/schema/rlt-external-2.schema.json")).unwrap();
    let s = YamlLoader::load_from_str(&text).unwrap().remove(0);
    let defs = s["$defs"].clone();
    fn resolve<'a>(y: &'a Yaml, defs: &'a Yaml) -> &'a Yaml {
        match y["$ref"].as_str() {
            Some(r) => &defs[r.rsplit('/').next().unwrap()],
            None => y,
        }
    }
    fn sorted(v: impl IntoIterator<Item = String>) -> Vec<String> {
        let mut v: Vec<String> = v.into_iter().collect();
        v.sort();
        v
    }
    fn walk(y: &Yaml, defs: &Yaml, path: &str, seen: &mut Vec<String>) {
        let y = resolve(y, defs);
        match y["type"].as_str() {
            Some("object") => {
                let props: Vec<String> = y["properties"]
                    .as_hash()
                    .unwrap()
                    .keys()
                    .map(|k| k.as_str().unwrap().to_string())
                    .collect();
                let req: Vec<String> = y["required"]
                    .as_vec()
                    .map(|v| v.iter().map(|k| k.as_str().unwrap().to_string()).collect())
                    .unwrap_or_default();
                let (_, a, r) = KEYSETS
                    .iter()
                    .find(|(p, _, _)| *p == path)
                    .unwrap_or_else(|| panic!("schema object `{path}` has no KEYSET"));
                assert_eq!(
                    sorted(props.clone()),
                    sorted(a.iter().map(|x| x.to_string())),
                    "properties of `{path}`"
                );
                assert_eq!(
                    sorted(req),
                    sorted(r.iter().map(|x| x.to_string())),
                    "required of `{path}`"
                );
                assert_eq!(
                    y["additionalProperties"].as_bool(),
                    Some(false),
                    "`{path}` admits extra keys"
                );
                seen.push(path.to_string());
                for p in props {
                    let child = if path.is_empty() {
                        p.clone()
                    } else {
                        format!("{path}.{p}")
                    };
                    walk(&y["properties"][p.as_str()], defs, &child, seen);
                }
            }
            Some("array") => walk(&y["items"], defs, &format!("{path}[]"), seen),
            _ => {}
        }
    }
    let mut seen = vec![];
    walk(&s, &defs, "", &mut seen);
    let all: Vec<String> = KEYSETS.iter().map(|(p, _, _)| p.to_string()).collect();
    assert_eq!(
        sorted(seen),
        sorted(all),
        "every KEYSET has a schema object and vice versa"
    );
    let en = |y: &Yaml| -> Vec<String> {
        sorted(
            resolve(y, &defs)["enum"]
                .as_vec()
                .unwrap()
                .iter()
                .map(|k| k.as_str().unwrap().to_string()),
        )
    };
    let v = |a: &[&str]| sorted(a.iter().map(|x| x.to_string()));
    let g = &s["properties"]["gates"]["items"]["properties"];
    assert_eq!(en(&g["kind"]), v(external::GATE_KINDS));
    assert_eq!(en(&g["result"]), v(external::RESULTS));
    assert_eq!(en(&g["level"]), v(external::LEVELS));
    assert_eq!(en(&g["independence"]), v(external::INDEPENDENCE));
    assert_eq!(
        en(&g["required_tools"]["items"]["properties"]["observed"]),
        v(external::TOOL_OBSERVATIONS)
    );
    assert_eq!(
        en(&s["properties"]["artifacts"]["items"]["properties"]["role"]),
        v(external::ARTIFACT_ROLES)
    );
    let d = &s["properties"]["dimensions"]["properties"];
    assert_eq!(
        en(&defs["evidence_dimension"]["properties"]["status"]),
        v(external::EVIDENCE_STATUS)
    );
    assert_eq!(
        en(&d["physical_observation"]["properties"]["status"]),
        v(external::PHYSICAL_STATUS)
    );
    assert_eq!(
        en(&d["research_acceptance"]["properties"]["status"]),
        v(external::RESEARCH_STATUS)
    );
    assert_eq!(
        en(&d["upstream_contribution"]["properties"]["status"]),
        v(external::UPSTREAM_STATUS)
    );
    assert_eq!(
        en(&d["research_acceptance"]["properties"]["observations"]["items"]["properties"]["state"]),
        v(external::RESEARCH_OBSERVATION)
    );
    assert_eq!(
        en(
            &d["upstream_contribution"]["properties"]["observations"]["items"]["properties"]
                ["state"]
        ),
        v(external::UPSTREAM_OBSERVATION)
    );
    assert_eq!(
        en(&s["properties"]["replays"]["items"]["properties"]["operator_identity"]),
        v(external::OPERATOR_IDENTITY)
    );
}

#[test]
fn p7_registry_is_pinned() {
    let d = scratch("p7");
    edit(
        &d,
        "external/registry.yaml",
        "axioms: [propext, Classical.choice, Quot.sound]",
        "axioms: [propext, Classical.choice, Quot.sound, Foo.bar]",
    );
    expect(
        &d,
        C,
        Class::Malformed,
        2,
        "Registry policy changes need a reviewed update of the pin",
    );
    let d = scratch("p7b");
    std::fs::remove_file(d.join("external/registry.yaml")).unwrap();
    expect(&d, C, Class::Missing, 2, "registry");
}

#[test]
fn p8_superseded_format_is_refused() {
    let d = scratch("p8");
    edit(&d, C, "format: rlt-external/2", "format: rlt-external/1");
    expect(&d, C, Class::Malformed, 2, "superseded by `rlt-external/2`");
}

#[test]
fn p9_transcript_consistent_replay_reaches_reproduced_with_identity_asserted() {
    // Positive control for the reproduction mechanism, and the documented
    // residual: a well-formed transcript is consistent evidence whoever wrote
    // it; the report says the operator identity is asserted, unauthenticated.
    let d = scratch("p9");
    add_replay(&d, |l| l, |_, b| b);
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Consistent, "{f:#?}");
    let (t, _) = rlt(&d, &["external", "validate", C]);
    assert!(t.contains("replay          R-VPS transcript-consistent: 4 regenerated file(s) equal their references; operator `RLT FRO operator` asserted, unauthenticated"), "{t}");
    // With a reproduced, asserted-independent replay and the review, the
    // registry's acceptance requirements are met; RLT-EXT-001F F04 still
    // refuses `accepted` as a status, because the authority has no trust
    // root: these bytes (written by this test) establish consistency, not
    // that the authority decided. Before F04 this case was CONSISTENT.
    edit(
        &d,
        C,
        "  research_acceptance:\n    status: pending\n    observations:\n      - state: accepted\n        by: RLT FRO review\n        date: \"2026-12-06\"\n",
        "  research_acceptance:\n    status: accepted\n    authority: RLT FRO review\n    date: \"2026-12-06\"\n    basis: [G-VPS, G-REVIEW]\n    observations:\n      - state: accepted\n        by: RLT FRO review\n        date: \"2026-12-06\"\n",
    );
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Unsupported, "{f:#?}");
    assert_eq!(f.len(), 1, "only the trust-root rule refuses: {f:#?}");
    assert!(f[0].message.contains("has trust root `none`"), "{f:#?}");
}

#[test]
fn p10_python_cross_check_agrees_on_pilots() {
    let out = Command::new("python3")
        .arg("-I")
        .arg(root().join("scripts/check-external.py"))
        .output()
        .expect("python3");
    assert_eq!(
        out.status.code(),
        Some(0),
        "{}",
        String::from_utf8_lossy(&out.stdout)
    );
}

#[test]
fn p11_probe_runner_reproduces_expectations() {
    let out = Command::new("python3")
        .arg("-I")
        .arg(root().join("scripts/ext-probes.py"))
        .args(["--repo"])
        .arg(root())
        .arg("--rlt")
        .arg(env!("CARGO_BIN_EXE_rlt"))
        .args(["--no-git", "--expect"])
        .arg(root().join("verification/rlt-ext-001f/expect-rlt-ext-001f.tsv"))
        .output()
        .expect("python3");
    assert_eq!(
        out.status.code(),
        Some(0),
        "{}",
        String::from_utf8_lossy(&out.stdout)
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
        AX_OK,
        AX_SORRY,
    );
    let (c, f, code) = verdict(&d, C);
    assert_eq!((c, code), (Class::Mismatched, 3), "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.class == Class::Unsupported
            && x.message.contains("outside policy `lean4-standard`")));
}

#[test]
fn n04b_record_and_evidence_both_show_disallowed_axiom() {
    let d = scratch("n04b");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        AX_OK,
        AX_SORRY,
    );
    edit(&d, C, ITEM_OK, ITEM_SORRY);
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
    assert!(f.iter().any(|x| x
        .message
        .contains("needs check `axiom-policy` to run on complete pinned evidence")));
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
        &format!("  commit: \"{COMMIT_C}\""),
        "  commit: \"3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c\"",
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "slug and source.commit require",
    );
}

#[test]
fn n07b_abbreviated_commit() {
    let d = scratch("n07b");
    edit(
        &d,
        C,
        &format!("  commit: \"{COMMIT_C}\""),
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
        &format!("head_commit: \"{COMMIT_C}\""),
    );
    expect(&d, D, Class::Mismatched, 3, "head_commit");
}

// 8. Missing required verification tool.

#[test]
fn n08a_void_gate_reasserted_as_pass() {
    let d = scratch("n08a");
    edit(&d, D, "    result: void\n", "    result: pass\n");
    let (c, f, _) = verdict(&d, D);
    assert_eq!(c, Class::Malformed, "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.message.contains("required tool `rg` unavailable")));
    assert!(f
        .iter()
        .any(|x| x.message.contains("with a void_reason is inconsistent")));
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
fn n09a_upstream_maintainer_states_are_refused() {
    for st in ["merged", "accepted", "declined"] {
        let d = scratch(&format!("n09a-{st}"));
        edit(
            &d,
            D,
            "    status: submitted\n",
            &format!("    status: {st}\n"),
        );
        expect(&d, D, Class::Unsupported, 1, "maintainer action");
    }
}

#[test]
fn n09b_research_acceptance_without_reproduced_replay() {
    let d = scratch("n09b");
    edit(
        &d,
        C,
        "  research_acceptance:\n    status: pending\n",
        "  research_acceptance:\n    status: accepted\n    authority: RLT FRO review\n    date: \"2026-12-06\"\n    basis: [G-VPS, G-REVIEW]\n",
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
        "requires a transcript-consistent replay",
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
fn n09e_pending_with_authority_is_malformed() {
    let d = scratch("n09e");
    edit(
        &d,
        C,
        "  research_acceptance:\n    status: pending\n",
        "  research_acceptance:\n    status: pending\n    authority: RLT FRO review\n",
    );
    expect(
        &d,
        C,
        Class::Malformed,
        2,
        "record reported decisions as observations",
    );
}

#[test]
fn n09f_rechecked_level_for_a_kind_that_cannot_be_rechecked() {
    let d = scratch("n09f");
    edit(
        &d,
        C,
        "  - id: G-BUILD\n    kind: build\n    result: pass\n    level: reported\n    independence: author",
        "  - id: G-BUILD\n    kind: build\n    result: pass\n    level: rechecked\n    independence: registry",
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
        (
            "external/records/../evidence/x.yaml",
            "external records are",
        ),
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
        &format!("evidence_root: {EV_C}"),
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
        "format: rlt-external/2\n",
        "format: rlt-external/2\nkernel: {verdict: ACCEPT, axioms: ROBINSON-Q}\n",
    );
    expect(&d, C, Class::Malformed, 2, "unknown field `kernel`");
}

#[test]
fn n11c_native_paths_refuse_external_records() {
    let dir = root().join("target/ext001d");
    std::fs::create_dir_all(&dir).unwrap();
    let sha = sha256_hex(&std::fs::read(root().join(C)).unwrap());
    let proof = format!(
        "(rlt-proof\n  (id EXT001.cite_external)\n  (convention NAT-DEC)\n  (goal \"0 = 0\")\n  (mode unconditional)\n  (axioms PEANO-ADD)\n  (cites\n    (X \"{C}\" \"{sha}\"))\n  (steps\n    (s1 (= 0 0) (cite X))))\n"
    );
    std::fs::write(dir.join("cite_external.rlt"), proof).unwrap();
    let (t, code) = rlt(&root(), &["check", "target/ext001d/cite_external.rlt"]);
    assert_eq!(code, 2, "{t}");
    assert!(t.contains(".rlt path"), "{t}");
    let proof2 = "(rlt-proof\n  (id EXT001.axioms_external)\n  (convention NAT-DEC)\n  (goal \"0 = 0\")\n  (mode unconditional)\n  (axioms ext.floatspec.rlt-fp-001c)\n  (steps\n    (s1 (= 0 0) (refl 0))))\n";
    std::fs::write(dir.join("axioms_external.rlt"), proof2).unwrap();
    let (t, code) = rlt(&root(), &["check", "target/ext001d/axioms_external.rlt"]);
    assert_eq!(code, 2, "{t}");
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

#[test]
fn n13_authenticated_provenance_without_mechanism() {
    let d = scratch("n13");
    edit(&d, C, "  authenticated: false", "  authenticated: true");
    expect(&d, C, Class::Unsupported, 1, "no authentication mechanism");
}

#[test]
fn n14_yaml_shape_is_strict() {
    for (name, from, to, needle) in [
        (
            "n14a",
            "format: rlt-external/2\n",
            "format: rlt-external/9\n",
            "is not `rlt-external/2`",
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

// ---------------------------------------------------------------------------
// RLT-EXT-001C findings as permanent negative tests.

/// B1: evidence is read whatever level a gate claims.
#[test]
fn b1a_lowered_level_does_not_hide_a_disallowed_axiom() {
    let d = scratch("b1a");
    lower_to_committed(&d, "G-AX", "axiom-policy");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        AX_OK,
        AX_SORRY,
    );
    edit(&d, C, ITEM_OK, ITEM_SORRY);
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "outside policy `lean4-standard`",
    );
}

#[test]
fn b1b_lowered_levels_do_not_hide_a_substitution() {
    let d = scratch("b1b");
    lower_to_committed(&d, "G-DECL", "declaration-set");
    lower_to_committed(&d, "G-AX", "axiom-policy");
    lower_to_committed(&d, "G-STMT", "statement-record");
    edit(
        &d,
        C,
        "  formal_statement:\n    status: rechecked",
        "  formal_statement:\n    status: committed",
    );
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

/// B2: maintainer actions are reported observations only.
#[test]
fn b2_maintainer_states_live_only_in_observations() {
    let d = scratch("b2");
    edit(&d, D, "      - state: open\n", "      - state: merged\n");
    let (c, f, _) = verdict(&d, D);
    assert_eq!(
        c,
        Class::Consistent,
        "a reported observation is admissible: {f:#?}"
    );
    let (t, _) = rlt(&d, &["external", "inspect", D]);
    assert!(
        t.contains("upstream_contribution           submitted"),
        "{t}"
    );
    assert!(t.contains("reported merged by"), "{t}");
    let d = scratch("b2b");
    edit(&d, D, "    status: submitted\n", "    status: merged\n    maintainer_decision: {actor: anyone, date: whenever, artifact: changelog}\n");
    expect(
        &d,
        D,
        Class::Malformed,
        2,
        "unknown field `maintainer_decision`",
    );
}

/// B3: `reproduced` needs a transcript-consistent replay.
#[test]
fn b3a_manifest_as_transcript_is_refused() {
    let d = scratch("b3a");
    add_replay(
        &d,
        |_| {
            vec![
                "format: rlt-research-manifest/1".to_string(),
                "status: PENDING".to_string(),
            ]
        },
        |_, b| b,
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "transcript is not `rlt-replay-transcript/1`",
    );
}

#[test]
fn b3b_transcript_commit_must_match() {
    let d = scratch("b3b");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .map(|x| x.replace(COMMIT_C, "3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c"))
                .collect()
        },
        |_, b| b,
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "transcript source-commit differs",
    );
}

#[test]
fn b3c_transcript_toolchain_and_dependencies_must_match() {
    let d = scratch("b3c");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .map(|x| x.replace("v4.34.0-rc2", "v4.33.0"))
                .filter(|x| !x.contains("dependency mathlib"))
                .collect()
        },
        |_, b| b,
    );
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Mismatched, "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.message.contains("transcript toolchain differs")));
    assert!(f
        .iter()
        .any(|x| x.message.contains("transcript dependency revisions differ")));
}

#[test]
fn b3d_regenerated_file_must_equal_its_reference() {
    let d = scratch("b3d");
    add_replay(
        &d,
        |l| l,
        |id, b| {
            if id == "axioms-ref" {
                [b, b"\n".to_vec()].concat()
            } else {
                b
            }
        },
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "regenerated `regenerated/axioms.txt` has SHA-256",
    );
}

#[test]
fn b3e_transcript_hashes_must_list_the_stored_files() {
    let d = scratch("b3e");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .filter(|x| !x.contains("pins.sha256"))
                .collect()
        },
        |_, b| b,
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "transcript-derived regenerated hashes differ",
    );
}

#[test]
fn b3f_operator_identity_cannot_be_authenticated() {
    let d = scratch("b3f");
    add_replay(&d, |l| l, |_, b| b);
    edit(
        &d,
        C,
        "    operator_identity: asserted",
        "    operator_identity: authenticated",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "operator_identity `authenticated`",
    );
}

#[test]
fn b3g_replay_evidence_is_stored_apart_from_source_evidence() {
    let d = scratch("b3g");
    add_replay(&d, |l| l, |_, b| b);
    edit(
        &d,
        C,
        "    evidence_root: external/replays/ext.floatspec.rlt-fp-001c/r-vps",
        &format!("    evidence_root: {EV_C}"),
    );
    expect(
        &d,
        C,
        Class::Malformed,
        2,
        "replay evidence is stored apart from source evidence",
    );
}

#[test]
fn b3h_transcript_must_report_exit_zero() {
    let d = scratch("b3h");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .map(|x| x.replace("rlt-replay: exit 0", "rlt-replay: exit 1"))
                .collect()
        },
        |_, b| b,
    );
    expect(&d, C, Class::Unsupported, 1, "does not report `exit 0`");
}

/// B4: axiom policy belongs to the registry.
#[test]
fn b4a_policy_cannot_be_expanded() {
    let d = scratch("b4a");
    edit(&d, C, "  axiom_policy: lean4-standard\n", "  axiom_policy: lean4-standard\n  allowed_axioms: [propext, Classical.choice, Quot.sound, sorryAx]\n");
    edit_evidence_and_repin(
        &d,
        C,
        &format!("{EV_C}/research/rlt-fp-001c/reference/axioms.txt"),
        AX_OK,
        AX_SORRY,
    );
    edit(&d, C, ITEM_OK, ITEM_SORRY);
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Unsupported, "{f:#?}");
    assert!(f.iter().any(|x| x.message.contains("never expand it")));
    assert!(f
        .iter()
        .any(|x| x.message.contains("refused under every policy")));
    assert!(f.iter().any(|x| x.message.contains("outside policy")));
}

#[test]
fn b4b_unregistered_policy_is_refused() {
    let d = scratch("b4b");
    edit(
        &d,
        C,
        "  axiom_policy: lean4-standard\n",
        "  axiom_policy: anything-goes\n",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "not a registered axiom policy",
    );
}

#[test]
fn b4c_narrowing_is_honoured() {
    let d = scratch("b4c");
    edit(
        &d,
        C,
        "  axiom_policy: lean4-standard\n",
        "  axiom_policy: lean4-standard\n  allowed_axioms: [propext, Quot.sound]\n",
    );
    expect(&d, C, Class::Unsupported, 1, "Classical.choice");
}

/// H1: acceptance requirements and independence.
#[test]
fn h1a_requirements_are_registry_controlled() {
    let d = scratch("h1a");
    edit(
        &d,
        C,
        "  research_acceptance:\n    status: pending\n",
        "  research_acceptance:\n    status: accepted\n    authority: RLT FRO review\n    date: \"2026-12-06\"\n    requires: [rlt-review]\n    basis: [G-REVIEW]\n",
    );
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Unsupported, "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.message.contains("requirements are registry-controlled")));
    assert!(f
        .iter()
        .any(|x| x.message.contains("requirement `independent-replay`")));
}

#[test]
fn h1b_unregistered_authority_cannot_accept() {
    let d = scratch("h1b");
    edit(
        &d,
        C,
        "  research_acceptance:\n    status: pending\n",
        "  research_acceptance:\n    status: accepted\n    authority: Some Other Board\n    date: \"2026-12-06\"\n    basis: [G-REVIEW]\n",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "no registered acceptance policy",
    );
}

#[test]
fn h1c_established_independence_is_reserved() {
    let d = scratch("h1c");
    edit(&d, C, "    level: reported\n    independence: asserted-independent\n    reported_by: \"RLT FRO review", "    level: reported\n    independence: established-independent\n    reported_by: \"RLT FRO review");
    expect(&d, C, Class::Unsupported, 1, "cannot be established");
}

#[test]
fn h1d_registry_independence_belongs_to_rechecked_gates() {
    let d = scratch("h1d");
    edit(&d, C, "    level: reported\n    independence: asserted-independent\n    reported_by: \"RLT FRO review", "    level: reported\n    independence: registry\n    reported_by: \"RLT FRO review");
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "belongs exactly to `rechecked` gates",
    );
}

/// H2: tool requirements and void/pass consistency.
#[test]
fn h2a_deleted_tool_declaration_is_refused() {
    let d = scratch("h2a");
    edit(&d, D, "    result: void\n", "    result: pass\n");
    edit(
        &d,
        D,
        "    required_tools:\n      - {name: rg, observed: unavailable}\n",
        "",
    );
    let (c, f, _) = verdict(&d, D);
    assert_eq!(c, Class::Malformed, "{f:#?}");
    assert!(f
        .iter()
        .any(|x| x.message.contains("must declare its required tools")));
}

#[test]
fn h2b_replay_and_build_must_declare_lake() {
    let d = scratch("h2b");
    edit(
        &d,
        C,
        "    artifacts: [manifest]\n    summary: \"Workspace replay",
        "    artifacts: [manifest]\n    summary: \"Workspace replay",
    );
    edit(&d, C, "    date: \"2026-12-06\"\n    required_tools:\n      - {name: lake, observed: unrecorded}\n      - {name: lean, observed: unrecorded}\n    artifacts: [manifest]", "    date: \"2026-12-06\"\n    artifacts: [manifest]");
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "kind `replay` must declare its required tools (registry: lake",
    );
}

#[test]
fn h2c_unrecorded_tool_caps_the_level() {
    let d = scratch("h2c");
    edit(
        &d,
        C,
        "      - {name: grep, observed: unrecorded}",
        "      - {name: grep, observed: unrecorded}\n    artifacts: [subtraction-lean]",
    );
    edit(
        &d,
        C,
        "  - id: G-HYG\n    kind: source-hygiene\n    result: pass\n    level: reported",
        "  - id: G-HYG\n    kind: source-hygiene\n    result: pass\n    level: committed",
    );
    expect(&d, C, Class::Unsupported, 1, "stays at level `reported`");
}

/// H3: identity binding and uniqueness.
#[test]
fn h3a_duplicate_record_identity() {
    let d = scratch("h3a");
    let e = "external/records/floatspec-rlt-fp-001e.yaml";
    std::fs::copy(d.join(C), d.join(e)).unwrap();
    edit(&d, e, "  id: RLT-FP-001C", "  id: RLT-FP-001E");
    let (c, f, _) = verdict(&d, e);
    assert_eq!(c, Class::Malformed, "{f:#?}");
    assert!(f.iter().any(|x| x.message.contains("is also used by")));
    assert!(f
        .iter()
        .any(|x| x.message.contains("record id names `rlt-fp-001c`")));
    assert!(f.iter().any(|x| x.message.contains("requires file")));
    let (t, code) = rlt(&d, &["external", "list"]);
    assert_eq!(code, 2, "{t}");
}

#[test]
fn h3b_repository_substitution() {
    let d = scratch("h3b");
    edit(
        &d,
        C,
        "  repository: https://github.com/thinkthoughts/FloatSpec",
        "  repository: https://github.com/example/unrelated",
    );
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "not the repository registered for `floatspec`",
    );
}

#[test]
fn h3c_baseline_repository_substitution() {
    let d = scratch("h3c");
    edit(
        &d,
        C,
        "    repository: https://github.com/Beneficial-AI-Foundation/FloatSpec",
        "    repository: https://github.com/example/upstream",
    );
    expect(&d, C, Class::Mismatched, 3, "not the upstream registered");
}

#[test]
fn h3d_unregistered_source() {
    let d = scratch("h3d");
    let e = "external/records/other-rlt-fp-001c.yaml";
    std::fs::rename(d.join(C), d.join(e)).unwrap();
    edit(
        &d,
        e,
        "id: ext.floatspec.rlt-fp-001c",
        "id: ext.other.rlt-fp-001c",
    );
    let (c, f, _) = verdict(&d, e);
    assert!(c >= Class::Unsupported, "{f:#?}");
    assert!(f.iter().any(|x| x
        .message
        .contains("slug `other` is not a registered source")));
}

#[test]
fn h3e_spec_identity_bound_to_id() {
    let d = scratch("h3e");
    edit(&d, C, "  id: RLT-FP-001C", "  id: RLT-FP-001D");
    expect(
        &d,
        C,
        Class::Mismatched,
        3,
        "research_spec.id is `RLT-FP-001D`",
    );
}

/// M1: names are not statements; coverage is exact.
#[test]
fn m1_names_alone_cannot_establish_statements() {
    let d = scratch("m1");
    edit(
        &d,
        C,
        "    status: rechecked\n    basis: [G-DECL, G-STMT]",
        "    status: rechecked\n    basis: [G-DECL]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "declaration names alone cannot establish statement fidelity",
    );
}

/// M2: gate ids, duplicate keys.
#[test]
fn m2_gate_id_is_reported_as_written() {
    let d = scratch("m2");
    edit(&d, C, "  - id: G-SPEC", "  - id: G SPEC");
    expect(&d, C, Class::Malformed, 2, "gate id `G SPEC`");
}

/// M3: gate kinds cite artifacts of admitted roles.
#[test]
fn m3_artifact_role_must_fit_the_gate_kind() {
    let d = scratch("m3");
    edit(
        &d,
        C,
        "    artifacts: [spec-md, assessment-md, manifest]",
        "    artifacts: [lake-manifest]",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "kind `specification` cites only",
    );
}

// ---------------------------------------------------------------------------
// RLT-EXT-001F F04: acceptance authority and independence.

const ACCEPT_C: &str = "  research_acceptance:\n    status: accepted\n    authority: RLT FRO review\n    date: \"2026-12-06\"\n    basis: [G-VPS, G-REVIEW]\n    observations:\n      - state: accepted\n        by: RLT FRO review\n        date: \"2026-12-06\"\n";
const PENDING_C: &str = "  research_acceptance:\n    status: pending\n    observations:\n      - state: accepted\n        by: RLT FRO review\n        date: \"2026-12-06\"\n";

fn trust_root_only(f: &[external::Finding]) -> bool {
    f.len() == 1 && f[0].message.contains("has trust root `none`")
}

/// A transcript this test writes itself (no execution behind it) and the
/// record's own asserted review meet every acceptance requirement; the
/// promotion is still refused, and only by the trust-root rule.
#[test]
fn f04a_fabricated_replay_and_asserted_review_cannot_promote_acceptance() {
    let d = scratch("f04a");
    add_replay(
        &d,
        |mut l| {
            l.insert(
                1,
                "nothing was executed; this file was written by a test".into(),
            );
            l
        },
        |_, b| b,
    );
    assert_eq!(verdict(&d, C).0, Class::Consistent);
    edit(&d, C, PENDING_C, ACCEPT_C);
    let (c, f, code) = verdict(&d, C);
    assert_eq!((c, code), (Class::Unsupported, 1), "{f:#?}");
    assert!(trust_root_only(&f), "{f:#?}");
}

/// A self-issued review: the author's own committed review gate.
#[test]
fn f04b_self_issued_review_cannot_promote_acceptance() {
    let d = scratch("f04b");
    add_replay(&d, |l| l, |_, b| b);
    edit(
        &d,
        C,
        "    level: reported\n    independence: asserted-independent\n    reported_by: \"RLT FRO review (findings H1–H4, resolved in ASSESSMENT.md §4.8)\"",
        "    level: committed\n    independence: author",
    );
    edit(&d, C, PENDING_C, ACCEPT_C);
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Unsupported, "{f:#?}");
    assert!(trust_root_only(&f), "{f:#?}");
}

/// Cross-record substitution: 001C's acceptance block placed in 001D names a
/// gate 001D lacks; 001C's replay stored under 001D's replay root cites
/// references 001D does not pin.
#[test]
fn f04c_cross_record_acceptance_substitution() {
    let d = scratch("f04c");
    edit(
        &d,
        D,
        "  research_acceptance:\n    status: pending\n",
        "  research_acceptance:\n    status: accepted\n    authority: RLT FRO review\n    date: \"2026-12-06\"\n    basis: [G-VPS, G-REVIEW]\n",
    );
    expect(
        &d,
        D,
        Class::Malformed,
        2,
        "basis names unknown gate `G-VPS`",
    );

    let d = scratch("f04c2");
    add_replay(&d, |l| l, |_, b| b);
    let from = d.join("external/replays/ext.floatspec.rlt-fp-001c/r-vps");
    let to = d.join("external/replays/ext.floatspec.rlt-fp-001d/r-vps");
    copy_dir(&from, &to);
    let rec_c = std::fs::read_to_string(d.join(C)).unwrap();
    let start = rec_c.find("replays:\n").unwrap();
    let end = rec_c.find("dimensions:\n").unwrap();
    let block = rec_c[start..end].replace("ext.floatspec.rlt-fp-001c", "ext.floatspec.rlt-fp-001d");
    edit(&d, D, "dimensions:\n", &format!("{block}dimensions:\n"));
    // Refused before any transcript is read: the replay's references are
    // 001C artifacts, unknown to 001D. (A replay whose references do exist
    // in the receiving record still names the other record's commit in its
    // transcript: b3b.)
    expect(
        &d,
        D,
        Class::Malformed,
        2,
        "unknown artifact `statements-ref`",
    );
}

/// The registry admits no trust root it does not implement.
#[test]
fn f04d_registry_trust_root_must_be_implemented() {
    let reg = std::fs::read_to_string(root().join("external/registry.yaml")).unwrap();
    assert!(external::parse_registry_text(&reg).is_ok());
    let signed = reg.replacen(
        "    trust_root: none",
        "    trust_root: rlt-fro-signature",
        1,
    );
    assert_ne!(signed, reg);
    let e = external::parse_registry_text(&signed).unwrap_err();
    assert!(e.contains("is not implemented"), "{e}");
    let absent = reg.replacen("    trust_root: none\n", "", 1);
    assert!(external::parse_registry_text(&absent).is_err());
    // And the pinned registry refuses every record once its bytes change.
    let d = scratch("f04d");
    std::fs::write(d.join("external/registry.yaml"), &signed).unwrap();
    expect(
        &d,
        C,
        Class::Malformed,
        2,
        "Registry policy changes need a reviewed update of the pin",
    );
}

/// A reported acceptance observation is not a status: both pilots stay
/// pending, CONSISTENT, with the observation reported as such.
#[test]
fn f04e_pilot_acceptance_stays_pending() {
    for r in [C, D] {
        let v = external::validate(&root(), r);
        assert_eq!(v.class(), Class::Consistent, "{r}: {:#?}", v.findings);
        let rec = v.record.as_ref().unwrap();
        assert_eq!(rec.dim("research_acceptance").status, "pending", "{r}");
    }
}

// ---------------------------------------------------------------------------
// RLT-EXT-001F F05: mandatory tool requirements.

const REF_CMP_GATE: &str = "  - id: G-CMP\n    kind: reference-comparison\n    result: pass\n    level: reproduced\n    independence: asserted-independent\n    replay: R-VPS\n    date: \"2026-12-06\"\n    summary: \"regenerated files compared with the references\"\n  - id: G-REVIEW\n";

/// A reference-comparison gate at `reproduced` that omits the replay
/// toolchain is refused; declared and transcript-reported, it holds.
#[test]
fn f05a_reproduced_reference_comparison_needs_its_tools() {
    let d = scratch("f05a");
    add_replay(&d, |l| l, |_, b| b);
    edit(&d, C, "  - id: G-REVIEW\n", REF_CMP_GATE);
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "kind `reference-comparison` must declare its required tools (registry: lake, lean",
    );
    edit(
        &d,
        C,
        "    summary: \"regenerated files compared with the references\"\n",
        "    required_tools:\n      - {name: lake, observed: available}\n      - {name: lean, observed: available}\n    summary: \"regenerated files compared with the references\"\n",
    );
    let (c, f, _) = verdict(&d, C);
    assert_eq!(c, Class::Consistent, "{f:#?}");
}

/// Recorded availability is not transcript-reported availability.
#[test]
fn f05b_declared_tool_must_be_reported_by_the_transcript() {
    let d = scratch("f05b");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .filter(|x| !x.starts_with("rlt-replay: tool lean"))
                .collect()
        },
        |_, b| b,
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "not reported by replay `R-VPS`'s transcript",
    );
}

/// An axiom-policy result reported (not rechecked) names Lean.
#[test]
fn f05c_reported_axiom_policy_must_declare_lean() {
    let d = scratch("f05c");
    edit(&d, D, "    required_tools:\n      - {name: lean, observed: unrecorded}\n    summary: \"Nine declaration axiom audits", "    summary: \"Nine declaration axiom audits");
    expect(
        &d,
        D,
        Class::Unsupported,
        1,
        "kind `axiom-policy` must declare its required tools (registry: lean",
    );
}

/// A rechecked axiom-policy gate is re-derived by this registry from the
/// pinned report: no producing tool is required, and none is claimed.
#[test]
fn f05d_rechecked_gates_need_no_tool_declaration() {
    let reg = external::parse_registry_text(
        &std::fs::read_to_string(root().join("external/registry.yaml")).unwrap(),
    )
    .unwrap();
    for (kind, _, _, levels) in &reg.tools {
        assert!(
            !levels.iter().any(|l| l == "rechecked"),
            "{kind}: a rechecked gate's tool is this registry"
        );
    }
    let (c, f, _) = verdict(&root(), C);
    assert_eq!(c, Class::Consistent, "{f:#?}");
}

#[test]
fn f05e_build_must_declare_lean() {
    let d = scratch("f05e");
    edit(
        &d,
        C,
        "      - {name: lean, observed: unrecorded}\n      - {name: lake, observed: unrecorded}",
        "      - {name: lake, observed: unrecorded}",
    );
    expect(
        &d,
        C,
        Class::Unsupported,
        1,
        "kind `build` must declare its required tools (registry: lake, lean",
    );
}

/// Unrecorded or unavailable tools never reach `reproduced`.
#[test]
fn f05f_unrecorded_or_unavailable_tool_at_reproduced() {
    for (obs, needle) in [
        ("unrecorded", "is unrecorded"),
        ("unavailable", "unavailable"),
    ] {
        let d = scratch(&format!("f05f-{obs}"));
        add_replay(&d, |l| l, |_, b| b);
        edit(
            &d,
            C,
            "      - {name: lean, observed: available}",
            &format!("      - {{name: lean, observed: {obs}}}"),
        );
        expect(&d, C, Class::Unsupported, 1, needle);
    }
}

#[test]
fn f05g_transcript_tool_lines_are_well_formed() {
    assert!(parse_transcript("rlt-replay-transcript/1\nrlt-replay: tool lake\n").is_err());
    assert!(parse_transcript(
        "rlt-replay-transcript/1\nrlt-replay: tool lake 5\nrlt-replay: tool lake 6\n"
    )
    .is_err());
    let t = parse_transcript("rlt-replay-transcript/1\nrlt-replay: tool lake 5.0.0\n").unwrap();
    assert_eq!(t.tools, vec![("lake".to_string(), "5.0.0".to_string())]);
    let d = scratch("f05g");
    add_replay(
        &d,
        |l| {
            l.into_iter()
                .map(|x| {
                    if x.starts_with("rlt-replay: tool lake") {
                        "rlt-replay: tool lake".into()
                    } else {
                        x
                    }
                })
                .collect()
        },
        |_, b| b,
    );
    expect(&d, C, Class::Unsupported, 1, "unparsed tool `lake`");
}
