#!/usr/bin/env python3
"""RLT-EXT-001D/001F: mutation check for the external registry and the
native test-infrastructure repair.

Each mutant disables one rule by an exact text substitution in one source
file, rebuilds, runs one cargo test target, and is classified from the
actual process result:

  KILLED           the test process exited nonzero, its summary agrees with
                   the per-test lines, and every designated test is among
                   the failed tests;
  SURVIVED         the process ran to a coherent result and some designated
                   test did not fail (whatever else failed);
  BUILD_ERROR      the mutant did not compile (no test ran);
  EXECUTION_ERROR  the process result is incomplete or contradictory: a
                   timeout or signal, no test summary, a summary that
                   disagrees with the per-test lines or the exit status, a
                   designated test that never ran, or an absent target;
  RESTORE_ERROR    the source was not byte-identical to its recorded
                   identity before the mutation, or after restoration.

Source protection (F03): mutations are applied only inside a disposable git
worktree of HEAD under target/ext-mutants-wt/, never in the checkout that
runs this script. Before every mutant the file's SHA-256 must equal its
HEAD blob's; after every mutant the bytes are restored and re-hashed. After
all mutants the worktree must be clean (`git status --porcelain` empty),
the checkout's own copies of every mutated file must be unchanged, and each
unmutated test target is rebuilt and rerun and must pass.

usage: python3 -I scripts/ext-mutants.py [--transcript OUT] [--only NAME,...]
       python3 -I scripts/ext-mutants.py --self-test
exit:  0 every mutant KILLED and every post-check holds;
       1 a mutant SURVIVED (and no error);
       2 any BUILD_ERROR, EXECUTION_ERROR, RESTORE_ERROR, a failed
         post-check, or the check could not start. Never 0 on an
         incomplete run.
"""
import hashlib
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
EXT = "cli/src/external.rs"
H1 = "cli/tests/def001a_h1.rs"
TIMEOUT = 3600

# (name, finding, file, old text, new text, test target, designated tests)
MUTANTS = [
    # The 15 RLT-EXT-001D mutants, unchanged.
    ("B1-policy-check-skipped", "B1", EXT,
     "            } else if !fail_only {",
     "            } else if false {",
     "external", ["b1a_lowered_level_does_not_hide_a_disallowed_axiom", "n04b_record_and_evidence_both_show_disallowed_axiom"]),
    ("B1-declaration-set-skipped", "B1", EXT,
     '    ck.problems += set_diff(v, "expected list", &set, "record", &names);',
     "    let _ = (&set, &names);",
     "external", ["n02b_expected_list_omits_a_declaration"]),
    ("B2-maintainer-states-recordable", "B2", EXT,
     "            if UPSTREAM_MAINTAINER_STATES.contains(&d.status.as_str()) {",
     "            if false {",
     "external", ["n09a_upstream_maintainer_states_are_refused"]),
    ("B3-transcript-commit-unchecked", "B3", EXT,
     "                if t.commit.as_deref() != Some(r.commit.as_str()) {",
     "                if false {",
     "external", ["b3b_transcript_commit_must_match"]),
    ("B3-regenerated-vs-reference-unchecked", "B3", EXT,
     "                if refh != h {",
     "                if false {",
     "external", ["b3d_regenerated_file_must_equal_its_reference"]),
    ("B3-transcript-format-unchecked", "B3", EXT,
     "            Err(e) => v.add(\n                Class::Unsupported,\n                &at,\n                format!(\"transcript is not `{TRANSCRIPT_FORMAT}`: {e}\"),\n            ),",
     "            Err(_) => {}",
     "external", ["b3a_manifest_as_transcript_is_refused"]),
    ("B4-expansion-allowed", "B4", EXT,
     "                    if !extra.is_empty() {",
     "                    if false {",
     "external", ["b4a_policy_cannot_be_expanded"]),
    ("H1-requires-self-selected", "H1", EXT,
     "                if a != b {",
     "                if false {",
     "external", ["h1a_requirements_are_registry_controlled"]),
    ("H2-tool-declaration-optional", "H2", EXT,
     "        if missing || declared.len() < *min {",
     "        if false {",
     "external", ["h2a_deleted_tool_declaration_is_refused", "h2b_replay_and_build_must_declare_lake"]),
    ("H2-void-reason-on-pass", "H2", EXT,
     "        (res, true) => v.add(\n            Class::Malformed,\n            &at,\n            format!(\"result `{res}` with a void_reason is inconsistent\"),\n        ),",
     "        (_, true) => {}",
     "external", ["n08a_void_gate_reasserted_as_pass"]),
    ("H3-duplicate-id-allowed", "H3", EXT,
     "                    if id == &r.id {",
     "                    if false {",
     "external", ["h3a_duplicate_record_identity"]),
    ("H3-repository-unbound", "H3", EXT,
     "            if !same_repository(&r.repository, repo) {",
     "            if false {",
     "external", ["h3b_repository_substitution"]),
    ("M1-names-as-statements", "M1", EXT,
     '            && !basis.iter().any(|g| g.kind == "statement-record")',
     "            && false",
     "external", ["m1_names_alone_cannot_establish_statements"]),
    ("M3-roles-unchecked", "M3", EXT,
     "                if !roles.contains(&art.role) {",
     "                if false {",
     "external", ["m3_artifact_role_must_fit_the_gate_kind"]),
    ("Registry-pin-unchecked", "B4/H1", EXT,
     "    if h != PINNED_EXTERNAL_REGISTRY_SHA {",
     "    if false {",
     "external", ["p7_registry_is_pinned"]),
    # RLT-EXT-001F.
    ("F04-trust-root-unchecked", "F04", EXT,
     "            if !TRUST_ROOTS_IMPLEMENTED.contains(&root_of) {",
     "            if false {",
     "external", ["f04a_fabricated_replay_and_asserted_review_cannot_promote_acceptance",
                  "f04b_self_issued_review_cannot_promote_acceptance",
                  "p9_transcript_consistent_replay_reaches_reproduced_with_identity_asserted"]),
    ("F04-registry-trust-root-unparsed", "F04", EXT,
     '        if root != "none" && !TRUST_ROOTS_IMPLEMENTED.contains(&root.as_str()) {',
     "        if false {",
     "external", ["f04d_registry_trust_root_must_be_implemented"]),
    ("F05-level-scope-ignored", "F05", EXT,
     "        .filter(|(k, _, _, l)| k == &g.kind && (l.is_empty() || l.contains(&g.level)))",
     "        .filter(|(k, _, _, l)| k == &g.kind && l.is_empty())",
     "external", ["f05a_reproduced_reference_comparison_needs_its_tools",
                  "f05c_reported_axiom_policy_must_declare_lean"]),
    ("F05-transcript-tools-unchecked", "F05", EXT,
     "                    if !named.contains_key(t) {",
     "                    if false {",
     "external", ["f05b_declared_tool_must_be_reported_by_the_transcript"]),
    ("F05-duplicate-tool-line", "F05", EXT,
     "                if t.tools.iter().any(|(x, _)| x == n) {",
     "                if false {",
     "external", ["f05g_transcript_tool_lines_are_well_formed"]),
    ("F02-shared-scratch", "F02", H1,
     '    let rel = format!("target/def001a-h1/{}-{n}", std::process::id());',
     '    let rel = format!("target/def001a-h1/shared{}", n * 0);',
     "def001a_h1", ["h1_fixture_sets_are_isolated_under_concurrency"]),
]

CLASSES = ("KILLED", "SURVIVED", "BUILD_ERROR", "EXECUTION_ERROR", "RESTORE_ERROR")


def sha(b):
    return hashlib.sha256(b).hexdigest()


# ---------------------------------------------------------------------------
# Classification: a pure function of the observed process result, so that it
# can be tested against fabricated and contradictory results (--self-test).

def parse(stdout, stderr):
    """Per-test lines and the summary of one libtest run."""
    failed = set(re.findall(r"^test (\S+) \.\.\. FAILED$", stdout, re.M))
    passed = set(re.findall(r"^test (\S+) \.\.\. ok$", stdout, re.M))
    sums = re.findall(r"^test result: (ok|FAILED)\. (\d+) passed; (\d+) failed;", stdout, re.M)
    compile_error = bool(re.search(r"^error(\[E\d+\])?: |could not compile", stderr, re.M))
    return {"failed": failed, "passed": passed, "summaries": sums, "compile_error": compile_error}


def classify(result, designated, restore_ok=True):
    """result: {"exit": int|None (None: timeout or signal), "stdout", "stderr"}.
    Returns (class, reason)."""
    if not restore_ok:
        return "RESTORE_ERROR", "source not byte-identical to its recorded identity"
    code = result.get("exit")
    if code is None or code < 0:
        return "EXECUTION_ERROR", "timed out or killed by a signal"
    p = parse(result.get("stdout", ""), result.get("stderr", ""))
    if not p["summaries"]:
        if p["compile_error"]:
            return "BUILD_ERROR", "the mutant does not compile"
        return "EXECUTION_ERROR", "no test summary"
    if len(p["summaries"]) != 1:
        return "EXECUTION_ERROR", f"{len(p['summaries'])} test summaries for one target"
    word, npass, nfail = p["summaries"][0]
    npass, nfail = int(npass), int(nfail)
    if nfail != len(p["failed"]) or npass != len(p["passed"]):
        return "EXECUTION_ERROR", "summary disagrees with the per-test lines"
    if p["failed"] & p["passed"]:
        return "EXECUTION_ERROR", "a test reported both ok and FAILED"
    if (word == "ok") != (nfail == 0):
        return "EXECUTION_ERROR", "summary word disagrees with its failure count"
    if code == 0 and nfail:
        return "EXECUTION_ERROR", "exit 0 with failed tests"
    if code != 0 and nfail == 0:
        return "EXECUTION_ERROR", "nonzero exit with no failed test"
    ran = p["failed"] | p["passed"]
    absent = [t for t in designated if t not in ran]
    if absent:
        return "EXECUTION_ERROR", f"designated test(s) did not run: {' '.join(absent)}"
    if code != 0 and all(t in p["failed"] for t in designated):
        return "KILLED", "every designated test failed"
    missed = [t for t in designated if t not in p["failed"]]
    return "SURVIVED", f"designated test(s) passed: {' '.join(missed)}"


def _run_text(tests, summary=None):
    lines = ["", f"running {len(tests)} tests"]
    for n, ok in tests:
        lines.append(f"test {n} ... {'ok' if ok else 'FAILED'}")
    npass = sum(1 for _, ok in tests if ok)
    nfail = len(tests) - npass
    lines.append("")
    lines.append(summary if summary is not None else
                 f"test result: {'ok' if nfail == 0 else 'FAILED'}. {npass} passed; {nfail} failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s")
    return "\n".join(lines) + "\n"


def self_test():
    D = ["d1", "d2"]
    cases = [
        ("both designated fail, exit 101", {"exit": 101, "stdout": _run_text([("d1", False), ("d2", False), ("x", True)])}, "KILLED"),
        ("one designated passes", {"exit": 101, "stdout": _run_text([("d1", False), ("d2", True), ("x", True)])}, "SURVIVED"),
        ("only an unrelated test fails", {"exit": 101, "stdout": _run_text([("d1", True), ("d2", True), ("x", False)])}, "SURVIVED"),
        ("everything passes", {"exit": 0, "stdout": _run_text([("d1", True), ("d2", True)])}, "SURVIVED"),
        ("compile error", {"exit": 101, "stdout": "", "stderr": "error[E0308]: mismatched types\nerror: could not compile `rlt`\n"}, "BUILD_ERROR"),
        ("exit 0 but designated FAILED (contradictory)", {"exit": 0, "stdout": _run_text([("d1", False), ("d2", False)])}, "EXECUTION_ERROR"),
        ("exit 101, no failed test (unrelated process failure)", {"exit": 101, "stdout": _run_text([("d1", True), ("d2", True)])}, "EXECUTION_ERROR"),
        ("summary count disagrees with lines (fabricated)", {"exit": 101, "stdout": _run_text([("d1", False), ("d2", False)], "test result: FAILED. 5 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s")}, "EXECUTION_ERROR"),
        ("summary word disagrees (fabricated)", {"exit": 101, "stdout": _run_text([("d1", False), ("d2", False)], "test result: ok. 0 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s")}, "EXECUTION_ERROR"),
        ("designated test absent from the run", {"exit": 101, "stdout": _run_text([("d1", False), ("x", False)])}, "EXECUTION_ERROR"),
        ("failed names without a summary (fabricated)", {"exit": 101, "stdout": "test d1 ... FAILED\ntest d2 ... FAILED\n"}, "EXECUTION_ERROR"),
        ("test both ok and FAILED (fabricated)", {"exit": 101, "stdout": _run_text([("d1", False), ("d1", True), ("d2", False)], "test result: FAILED. 1 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s")}, "EXECUTION_ERROR"),
        ("two summaries for one target", {"exit": 101, "stdout": _run_text([("d1", False), ("d2", False)]) + _run_text([("d1", False), ("d2", False)])}, "EXECUTION_ERROR"),
        ("timeout", {"exit": None, "stdout": ""}, "EXECUTION_ERROR"),
        ("killed by a signal", {"exit": -9, "stdout": _run_text([("d1", False), ("d2", False)])}, "EXECUTION_ERROR"),
        ("no output at all", {"exit": 101, "stdout": "", "stderr": ""}, "EXECUTION_ERROR"),
    ]
    out, bad = [], 0
    for name, res, want in cases:
        got, why = classify(res, D)
        ok = got == want
        bad += not ok
        out.append(f"{'PASS' if ok else 'FAIL'}\t{name}\texpected {want}\tgot {got} ({why})")
    for restore_ok, want in ((False, "RESTORE_ERROR"),):
        got, why = classify({"exit": 101, "stdout": _run_text([("d1", False), ("d2", False)])}, D, restore_ok)
        ok = got == want
        bad += not ok
        out.append(f"{'PASS' if ok else 'FAIL'}\tkilled but restoration failed\texpected {want}\tgot {got} ({why})")
    # Overall-result rule: no incomplete or surviving run is ever PASS.
    for classes, want in ((["KILLED"] * 3, 0), (["KILLED", "SURVIVED"], 1),
                          (["KILLED", "BUILD_ERROR"], 2), (["SURVIVED", "EXECUTION_ERROR"], 2),
                          (["KILLED", "RESTORE_ERROR"], 2), ([], 2)):
        got = overall(classes, post_ok=True)
        ok = got == want
        bad += not ok
        out.append(f"{'PASS' if ok else 'FAIL'}\toverall {classes}\texpected {want}\tgot {got}")
    got = overall(["KILLED"] * 3, post_ok=False)
    bad += got != 2
    out.append(f"{'PASS' if got == 2 else 'FAIL'}\toverall all KILLED but a post-check failed\texpected 2\tgot {got}")
    out.append(f"# RESULT {'classifier self-test holds' if not bad else f'{bad} classifier case(s) wrong'}")
    print("\n".join(out))
    return 1 if bad else 0


def overall(classes, post_ok):
    if not classes or not post_ok:
        return 2
    if any(c not in ("KILLED", "SURVIVED") for c in classes):
        return 2
    return 1 if "SURVIVED" in classes else 0


# ---------------------------------------------------------------------------
# Execution.

def git(*args, cwd=ROOT, check=True):
    r = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True)
    if check and r.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)}: {r.stderr.strip()}")
    return r.stdout


def cargo_test(wt, target):
    try:
        r = subprocess.run(["cargo", "test", "--release", "--test", target],
                           cwd=wt, capture_output=True, text=True, timeout=TIMEOUT)
        return {"exit": r.returncode, "stdout": r.stdout, "stderr": r.stderr}
    except subprocess.TimeoutExpired as e:
        return {"exit": None, "stdout": e.stdout or "", "stderr": e.stderr or ""}


def main(argv):
    if argv == ["--self-test"]:
        return self_test()
    out, only = None, None
    it = iter(argv)
    for a in it:
        if a == "--transcript":
            out = next(it, None)
        elif a == "--only":
            only = set((next(it, "") or "").split(","))
        else:
            print(__doc__)
            return 2
    mutants = [m for m in MUTANTS if only is None or m[0] in only]
    if only is not None and len(mutants) != len(only):
        print(f"unknown mutant(s): {' '.join(sorted(only - {m[0] for m in MUTANTS}))}")
        return 2
    head = git("rev-parse", "HEAD").strip()
    files = sorted({m[2] for m in mutants})
    # Identity of every mutated file: the HEAD blob's bytes.
    ident = {}
    for f in files:
        blob = subprocess.run(["git", "show", f"HEAD:{f}"], cwd=ROOT, capture_output=True).stdout
        ident[f] = sha(blob)
    checkout_before = {f: sha(open(os.path.join(ROOT, f), "rb").read()) for f in files}
    wt = os.path.join(ROOT, "target", "ext-mutants-wt")
    git("worktree", "remove", "--force", wt, check=False)
    shutil.rmtree(wt, ignore_errors=True)
    git("worktree", "prune")
    git("worktree", "add", "--detach", wt, head)
    lines = [f"# rlt-ext-mutants/2 head {head} worktree target/ext-mutants-wt",
             *(f"# source {f} sha256 {ident[f]}" for f in files),
             "# mutant\tfinding\tfile\tclass\texit\tdesignated\tfailed\tbefore_sha256\tmutated_sha256\trestored_sha256\treason"]
    classes = []
    post_ok = True
    try:
        # Unmutated baseline: each target must pass before any mutant runs.
        for t in sorted({m[5] for m in mutants}):
            res = cargo_test(wt, t)
            p = parse(res["stdout"], res["stderr"])
            ok = res["exit"] == 0 and len(p["summaries"]) == 1 and not p["failed"]
            lines.append(f"# baseline {t}: exit {res['exit']}, {len(p['passed'])} passed, {len(p['failed'])} failed: {'PASS' if ok else 'FAIL'}")
            if not ok:
                lines.append("# RESULT the unmutated source does not pass; refusing to run mutants")
                print("\n".join(lines))
                return 2
        for name, finding, f, old, new, target, must in mutants:
            path = os.path.join(wt, f)
            before = open(path, "rb").read()
            hb = sha(before)
            if hb != ident[f]:
                cls, why, code, failed, hm, hr = "RESTORE_ERROR", "source differs from its HEAD identity before mutation", "-", set(), "-", hb
            else:
                text = before.decode("utf-8")
                if text.count(old) != 1:
                    cls, why, code, failed, hm, hr = "EXECUTION_ERROR", f"target occurs {text.count(old)} times", "-", set(), "-", hb
                else:
                    mutated = text.replace(old, new, 1).encode("utf-8")
                    hm = sha(mutated)
                    try:
                        open(path, "wb").write(mutated)
                        res = cargo_test(wt, target)
                    finally:
                        open(path, "wb").write(before)
                    hr = sha(open(path, "rb").read())
                    cls, why = classify(res, must, restore_ok=(hr == ident[f]))
                    code = res["exit"]
                    failed = parse(res["stdout"], res["stderr"])["failed"]
            classes.append(cls)
            lines.append("\t".join([name, finding, f, cls, str(code), " ".join(must),
                                    " ".join(sorted(failed)) or "none", hb, hm, hr, why]))
            if cls == "RESTORE_ERROR":
                break
        # Post-checks.
        dirty = git("status", "--porcelain", "--untracked-files=no", cwd=wt).strip()
        lines.append(f"# post: worktree clean: {'yes' if not dirty else 'NO ' + dirty}")
        post_ok &= not dirty
        for f in files:
            h = sha(open(os.path.join(wt, f), "rb").read())
            c = sha(open(os.path.join(ROOT, f), "rb").read())
            ok = h == ident[f] and c == checkout_before[f]
            lines.append(f"# post: {f} worktree {h} checkout {c}: {'restored, checkout untouched' if ok else 'CHANGED'}")
            post_ok &= ok
        for t in sorted({m[5] for m in mutants}):
            res = cargo_test(wt, t)
            p = parse(res["stdout"], res["stderr"])
            ok = res["exit"] == 0 and len(p["summaries"]) == 1 and not p["failed"]
            lines.append(f"# post: unmutated {t} rebuilt and rerun: exit {res['exit']}, {len(p['passed'])} passed, {len(p['failed'])} failed: {'PASS' if ok else 'FAIL'}")
            post_ok &= ok
    finally:
        git("worktree", "remove", "--force", wt, check=False)
        git("worktree", "prune", check=False)
    worst = overall(classes, post_ok and len(classes) == len(mutants))
    counts = " ".join(f"{c} {classes.count(c)}" for c in CLASSES)
    lines.append(f"# counts {counts}")
    lines.append(f"# RESULT {['every mutant KILLED; post-checks hold', 'a mutant SURVIVED', 'INCOMPLETE OR ERROR (build, execution or restore error, or a post-check failed)'][worst]}")
    text = "\n".join(lines) + "\n"
    if out:
        open(out, "w").write(text)
    sys.stdout.write(text)
    return worst


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
