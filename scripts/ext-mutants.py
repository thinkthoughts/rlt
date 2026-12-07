#!/usr/bin/env python3
"""RLT-EXT-001D: mutation check for the external-registry hardening.

Each mutant disables one rule in cli/src/external.rs by an exact text
substitution, rebuilds, runs `cargo test --release --test external`, and
requires that the named tests fail (the mutant is "killed"). The source file
is restored byte for byte after every mutant and its SHA-256 re-checked; any
restore failure aborts with exit 2.

usage: python3 -I scripts/ext-mutants.py [--transcript OUT]
exit:  0 every mutant killed by its named tests; 1 a mutant survived;
       2 the check could not run (a substitution target is absent, a restore
       failed, or cargo could not build the unmutated source).
"""
import hashlib
import os
import re
import subprocess
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SRC = os.path.join(ROOT, "cli/src/external.rs")

# (name, finding, old text, new text, tests that must fail)
MUTANTS = [
    ("B1-policy-check-skipped", "B1",
     "            } else if !fail_only {",
     "            } else if false {",
     ["b1a_lowered_level_does_not_hide_a_disallowed_axiom", "n04b_record_and_evidence_both_show_disallowed_axiom"]),
    ("B1-declaration-set-skipped", "B1",
     '    ck.problems += set_diff(v, "expected list", &set, "record", &names);',
     "    let _ = (&set, &names);",
     ["n02b_expected_list_omits_a_declaration"]),
    ("B2-maintainer-states-recordable", "B2",
     "            if UPSTREAM_MAINTAINER_STATES.contains(&d.status.as_str()) {",
     "            if false {",
     ["n09a_upstream_maintainer_states_are_refused"]),
    ("B3-transcript-commit-unchecked", "B3",
     "                if t.commit.as_deref() != Some(r.commit.as_str()) {",
     "                if false {",
     ["b3b_transcript_commit_must_match"]),
    ("B3-regenerated-vs-reference-unchecked", "B3",
     "                if refh != h {",
     "                if false {",
     ["b3d_regenerated_file_must_equal_its_reference"]),
    ("B3-transcript-format-unchecked", "B3",
     "            Err(e) => v.add(\n                Class::Unsupported,\n                &at,\n                format!(\"transcript is not `{TRANSCRIPT_FORMAT}`: {e}\"),\n            ),",
     "            Err(_) => {}",
     ["b3a_manifest_as_transcript_is_refused"]),
    ("B4-expansion-allowed", "B4",
     "                    if !extra.is_empty() {",
     "                    if false {",
     ["b4a_policy_cannot_be_expanded"]),
    ("H1-requires-self-selected", "H1",
     "                if a != b {",
     "                if false {",
     ["h1a_requirements_are_registry_controlled"]),
    ("H2-tool-declaration-optional", "H2",
     "        if missing || declared.len() < *min {",
     "        if false {",
     ["h2a_deleted_tool_declaration_is_refused", "h2b_replay_and_build_must_declare_lake"]),
    ("H2-void-reason-on-pass", "H2",
     "        (res, true) => v.add(\n            Class::Malformed,\n            &at,\n            format!(\"result `{res}` with a void_reason is inconsistent\"),\n        ),",
     "        (_, true) => {}",
     ["n08a_void_gate_reasserted_as_pass"]),
    ("H3-duplicate-id-allowed", "H3",
     "                    if id == &r.id {",
     "                    if false {",
     ["h3a_duplicate_record_identity"]),
    ("H3-repository-unbound", "H3",
     "            if !same_repository(&r.repository, repo) {",
     "            if false {",
     ["h3b_repository_substitution"]),
    ("M1-names-as-statements", "M1",
     '            && !basis.iter().any(|g| g.kind == "statement-record")',
     "            && false",
     ["m1_names_alone_cannot_establish_statements"]),
    ("M3-roles-unchecked", "M3",
     "                if !roles.contains(&art.role) {",
     "                if false {",
     ["m3_artifact_role_must_fit_the_gate_kind"]),
    ("Registry-pin-unchecked", "B4/H1",
     "    if h != PINNED_EXTERNAL_REGISTRY_SHA {",
     "    if false {",
     ["p7_registry_is_pinned"]),
]


def cargo_tests():
    r = subprocess.run(["cargo", "test", "--release", "-q", "--test", "external"],
                       cwd=ROOT, capture_output=True, text=True)
    failed = set(re.findall(r"^    ([a-z][a-z0-9_]*)$", r.stdout, re.M)) | set(re.findall(r"^test (\S+) \.\.\. FAILED", r.stdout, re.M))
    built = "error[" not in r.stderr and ("test result" in r.stdout)
    return r.returncode, failed, built


def main():
    out = sys.argv[sys.argv.index("--transcript") + 1] if "--transcript" in sys.argv else None
    original = open(SRC, "rb").read()
    h0 = hashlib.sha256(original).hexdigest()
    lines = [f"# rlt-ext-mutants/1 source-sha256 {h0}", "# mutant\tfinding\tresult\trequired failing tests"]
    code, failed, built = cargo_tests()
    if code != 0 or not built:
        print("unmutated source does not pass the external tests; refusing to run mutants")
        return 2
    worst = 0
    try:
        for name, finding, old, new, must in MUTANTS:
            text = original.decode()
            if text.count(old) != 1:
                lines.append(f"{name}\t{finding}\tERROR target occurs {text.count(old)} times")
                worst = 2
                continue
            open(SRC, "w").write(text.replace(old, new, 1))
            try:
                code, failed, built = cargo_tests()
            finally:
                open(SRC, "wb").write(original)
            if not built:
                lines.append(f"{name}\t{finding}\tERROR mutant does not compile\t{' '.join(must)}")
                worst = 2
            elif all(m in failed for m in must):
                lines.append(f"{name}\t{finding}\tkilled\t{' '.join(must)}")
            else:
                lines.append(f"{name}\t{finding}\tSURVIVED (failed: {' '.join(sorted(failed)) or 'none'})\t{' '.join(must)}")
                worst = max(worst, 1)
    finally:
        open(SRC, "wb").write(original)
        if hashlib.sha256(open(SRC, "rb").read()).hexdigest() != h0:
            print("RESTORE FAILED")
            return 2
    lines.append(f"# RESULT {['all mutants killed', 'a mutant survived', 'the check could not run'][worst]}")
    text = "\n".join(lines) + "\n"
    if out:
        open(out, "w").write(text)
    sys.stdout.write(text)
    return worst


if __name__ == "__main__":
    sys.exit(main())
