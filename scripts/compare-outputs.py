#!/usr/bin/env python3
"""RLT-EXT-001D: byte comparison of every existing command between two rlt
binaries, each run on its own repository tree.

  python3 -I scripts/compare-outputs.py --old-rlt BIN --old-root DIR
      --new-rlt BIN --new-root DIR --out DIR [--allow-diff PATH ...]
      [--commands FILE] [--jobs N] [--timeout SECONDS]
  python3 -I scripts/compare-outputs.py --self-test

1. Inventory. Every tracked file of the old tree (git ls-files), plus every
   file of the generated certificate trees (tests/*/gen/), is hashed in both
   trees. Each must exist in the new tree with the same SHA-256, except
   paths named by --allow-diff. Generated certificates are therefore compared
   by content before any command runs. Any inventory difference fails the
   comparison (exit 1) and no command runs.
2. Commands. Derived from the old tree's inventory (or read from --commands,
   one command per line, arguments separated by tabs):
     check of every .rlt (committed and generated); prove of every .goal
     (written to target/compare-outputs/, the written certificates compared
     too); discover --verify of every *manifest.tsv directory; explain and
     explain --format json of every statement record; deps and
     deps --format json of every library entry; deps --verify-lib (text,
     json); compose of every bundle; validate; rp math0, math5, math29;
     points of every points/*.yaml; residues residues/residue-30.yaml;
     chem CO₂ / COO CHEM-MOLFORMULA; written for every tests/written/*.args
     and "1+1" NAT-DEC "2" NAT-DEC; definitions (text, json);
     lean tests/accept/*.rlt.
   Each command runs under both binaries with cwd = its own root; raw stdout,
   raw stderr and the process exit status are captured separately and each
   is compared. A command that times out or cannot start is INCOMPLETE.
3. Result. OUT/summary.tsv lists every command with its three comparisons;
   OUT/diff/ keeps the raw streams of each difference. Exit 0 only when the
   inventory agrees and every command completed with identical stdout,
   stderr and exit status; 1 on any difference; 2 when anything is
   incomplete or the comparison cannot run.
"""
import argparse
import concurrent.futures as cf
import hashlib
import os
import shutil
import stat
import subprocess
import sys
import tempfile

GEN_DIRS = ["tests/rlt006/gen", "tests/rlt007s1/gen", "tests/rlt007s4/gen"]


def sha_file(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def tracked(root):
    r = subprocess.run(["git", "-C", root, "ls-files", "-z"], capture_output=True)
    if r.returncode == 0:
        return sorted(p for p in r.stdout.decode().split("\0") if p)
    out = []  # not a git tree (self-test): every file outside target/
    for d, dirs, files in os.walk(root):
        dirs[:] = [x for x in dirs if not (d == root and x in ("target", ".git"))]
        out += [os.path.relpath(os.path.join(d, f), root) for f in files]
    return sorted(out)


def generated(root):
    out = []
    for g in GEN_DIRS:
        base = os.path.join(root, g)
        if os.path.isdir(base):
            for d, _, files in os.walk(base):
                out += [os.path.relpath(os.path.join(d, f), root) for f in files]
    return sorted(out)


def inventory(root, paths):
    inv = {}
    for p in paths:
        full = os.path.join(root, p)
        try:
            st = os.lstat(full)
        except FileNotFoundError:
            inv[p] = None
            continue
        inv[p] = "symlink" if stat.S_ISLNK(st.st_mode) else sha_file(full)
    return inv


def derive_commands(root, files):
    c = []
    rlt = [p for p in files if p.endswith(".rlt")]
    c += [["check", p] for p in rlt]
    c += [["prove", p, "--out", "target/compare-outputs/" + p.replace("/", "_") + ".rlt"]
          for p in files if p.endswith(".goal")]
    c += [["discover", "--verify", os.path.dirname(p)] for p in files if p.endswith("manifest.tsv")]
    st = [p for p in files if p.startswith("statements/") and p.endswith(".yaml")]
    c += [x for p in st for x in (["explain", p], ["explain", p, "--format", "json"])]
    lib = [os.path.basename(p)[:-5] for p in files if p.startswith("lib/") and p.endswith(".yaml")]
    c += [x for i in lib for x in (["deps", i], ["deps", i, "--format", "json"])]
    c += [["deps", "--verify-lib"], ["deps", "--verify-lib", "--format", "json"]]
    c += [["compose", p] for p in files if p.startswith("compose/") and p.endswith(".yaml")]
    c += [["validate"], ["rp", "math0"], ["rp", "math5"], ["rp", "math29"]]
    c += [["points", p] for p in files if p.startswith("points/") and p.endswith(".yaml")]
    c += [["residues", "residues/residue-30.yaml"], ["chem", "CO₂", "CHEM-MOLFORMULA"],
          ["chem", "COO", "CHEM-MOLFORMULA"]]
    for p in files:
        if p.startswith("tests/written/") and p.endswith(".args"):
            c.append(["written"] + open(os.path.join(root, p), encoding="utf-8").read().splitlines())
    c += [["written", "1+1", "NAT-DEC", "2", "NAT-DEC"], ["definitions"], ["definitions", "--format", "json"]]
    acc = sorted(p for p in files if p.startswith("tests/accept/") and p.endswith(".rlt"))
    if acc:
        c.append(["lean"] + acc)
    return c


def run(binary, root, args, timeout):
    out_path = next((args[i + 1] for i, a in enumerate(args) if a == "--out" and i + 1 < len(args)), None)
    if out_path:
        os.makedirs(os.path.join(root, os.path.dirname(out_path)), exist_ok=True)
        try:
            os.remove(os.path.join(root, out_path))
        except FileNotFoundError:
            pass
    try:
        r = subprocess.run([binary, "--root", root] + args, cwd=root, capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return None
    except OSError as e:
        return ("error", str(e))
    written = None
    if out_path:
        p = os.path.join(root, out_path)
        written = open(p, "rb").read() if os.path.exists(p) else b"(absent)"
    return (r.stdout, r.stderr, r.returncode, written)


def compare(a):
    i, args, o = a
    old = run(o.old_rlt, o.old_root, args, o.timeout)
    new = run(o.new_rlt, o.new_root, args, o.timeout)
    if old is None or new is None or old[0] == "error" or new[0] == "error":
        return i, args, "INCOMPLETE", None, None
    diffs = [n for n, k in (("stdout", 0), ("stderr", 1), ("exit", 2), ("written", 3)) if old[k] != new[k]]
    return i, args, ("DIFF " + ",".join(diffs)) if diffs else "same", old, new


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--old-rlt"), ap.add_argument("--old-root")
    ap.add_argument("--new-rlt"), ap.add_argument("--new-root")
    ap.add_argument("--out"), ap.add_argument("--commands")
    ap.add_argument("--allow-diff", nargs="*", default=[])
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    ap.add_argument("--timeout", type=int, default=3600)
    ap.add_argument("--self-test", action="store_true")
    o = ap.parse_args(argv)
    if o.self_test:
        return self_test()
    if not all([o.old_rlt, o.old_root, o.new_rlt, o.new_root, o.out]):
        ap.error("--old-rlt, --old-root, --new-rlt, --new-root and --out are required")
    o.old_rlt, o.new_rlt = os.path.abspath(o.old_rlt), os.path.abspath(o.new_rlt)
    o.old_root, o.new_root = os.path.abspath(o.old_root), os.path.abspath(o.new_root)
    os.makedirs(os.path.join(o.out, "diff"), exist_ok=True)
    summary = open(os.path.join(o.out, "summary.tsv"), "w", encoding="utf-8")
    summary.write("# rlt-compare-outputs/1\n")

    files = tracked(o.old_root)
    gen = generated(o.old_root)
    allowed = set(o.allow_diff)
    paths = sorted(set(files) | set(gen) | set(generated(o.new_root)))
    inv_old, inv_new = inventory(o.old_root, paths), inventory(o.new_root, paths)
    bad = [p for p in paths if p not in allowed and inv_old[p] != inv_new[p]]
    summary.write(f"# inventory: {len(paths)} files ({len(gen)} generated); {len(bad)} differ outside --allow-diff\n")
    for p in bad:
        summary.write(f"INVENTORY\t{p}\t{inv_old[p]}\t{inv_new[p]}\n")
    if bad:
        summary.write("# RESULT inventory differs; no command run\n")
        summary.close()
        print(f"inventory: {len(bad)} file(s) differ (first: {bad[0]}); see {o.out}/summary.tsv")
        return 1
    if o.commands:
        cmds = [l.rstrip("\n").split("\t") for l in open(o.commands, encoding="utf-8") if l.strip()]
    else:
        cmds = derive_commands(o.old_root, sorted(set(files) | set(gen)))
    counts = {"same": 0, "DIFF": 0, "INCOMPLETE": 0}
    rows = [None] * len(cmds)
    with cf.ThreadPoolExecutor(max_workers=max(1, o.jobs)) as ex:
        for i, args, status, old, new in ex.map(compare, [(i, c, o) for i, c in enumerate(cmds)]):
            rows[i] = (args, status, old, new)
    for i, (args, status, old, new) in enumerate(rows):
        key = status.split()[0]
        counts[key] += 1
        ex_old = old[2] if old else "-"
        ex_new = new[2] if new else "-"
        summary.write(f"{status}\t{ex_old}\t{ex_new}\t{' '.join(args)}\n")
        if key == "DIFF":
            for side, r in (("old", old), ("new", new)):
                for n, k in (("stdout", 0), ("stderr", 1)):
                    open(os.path.join(o.out, "diff", f"{i:05d}.{side}.{n}"), "wb").write(r[k])
    done = counts["same"] + counts["DIFF"]
    summary.write(f"# commands: {len(cmds)} planned, {done} completed, {counts['same']} identical, "
                  f"{counts['DIFF']} differ, {counts['INCOMPLETE']} incomplete\n")
    code = 2 if counts["INCOMPLETE"] or done != len(cmds) else (1 if counts["DIFF"] else 0)
    summary.write(f"# RESULT {['identical', 'differences found', 'incomplete'][code]}\n")
    summary.close()
    print(f"inventory: {len(paths)} files identical ({len(gen)} generated); commands: {len(cmds)} planned, "
          f"{done} completed, {counts['same']} identical, {counts['DIFF']} differ, "
          f"{counts['INCOMPLETE']} incomplete; exit {code}")
    return code


# ---------------------------------------------------------------------------
# Self-test: negative controls proving each kind of difference is detected.

FAKE = r'''#!/usr/bin/env python3
import os, sys, time
args = sys.argv[3:]
mode = os.environ.get("FAKE_MODE", "")
key = " ".join(args)
out = f"report for {key}\n"
if mode == "stdout" and key == "check a.rlt":
    out += "extra\n"
sys.stdout.write(out)
if mode == "stderr" and key == "check a.rlt":
    sys.stderr.write("warning\n")
if mode == "hang" and key == "check a.rlt":
    time.sleep(30)
if mode == "write" and "--out" in args:
    open(os.path.join(sys.argv[2], args[args.index("--out") + 1]), "w").write("different\n")
elif "--out" in args:
    open(os.path.join(sys.argv[2], args[args.index("--out") + 1]), "w").write("certificate\n")
sys.exit(1 if mode == "exit" and key == "check a.rlt" else 0)
'''


def self_test():
    tmp = tempfile.mkdtemp(prefix="compare-selftest-")
    results = []
    try:
        for side in ("old", "new"):
            r = os.path.join(tmp, side)
            os.makedirs(os.path.join(r, "tests/rlt006/gen"))
            open(os.path.join(r, "a.rlt"), "w").write("(proof)\n")
            open(os.path.join(r, "g.goal"), "w").write("goal\n")
            open(os.path.join(r, "tests/rlt006/gen/c.rlt"), "w").write("generated\n")
        cmds = os.path.join(tmp, "cmds.tsv")
        open(cmds, "w").write("check\ta.rlt\ncheck\ttests/rlt006/gen/c.rlt\nprove\tg.goal\t--out\ttarget/x.rlt\n")
        for mode in ("", "stdout", "stderr", "exit", "write", "hang"):
            for side in ("old", "new"):
                p = os.path.join(tmp, f"rlt-{side}")
                open(p, "w").write(FAKE.replace('os.environ.get("FAKE_MODE", "")',
                                                repr(mode if side == "new" else "")))
                os.chmod(p, 0o755)
            args = ["--old-rlt", os.path.join(tmp, "rlt-old"), "--old-root", os.path.join(tmp, "old"),
                    "--new-rlt", os.path.join(tmp, "rlt-new"), "--new-root", os.path.join(tmp, "new"),
                    "--out", os.path.join(tmp, f"out-{mode or 'same'}"), "--commands", cmds, "--timeout", "5",
                    "--jobs", "2"]
            code = main(args)
            want = {"": 0, "stdout": 1, "stderr": 1, "exit": 1, "write": 1, "hang": 2}[mode]
            summ = open(os.path.join(tmp, f"out-{mode or 'same'}", "summary.tsv")).read()
            tag = {"stdout": "DIFF stdout", "stderr": "DIFF stderr", "exit": "DIFF exit", "write": "DIFF written",
                   "hang": "INCOMPLETE", "": "same"}[mode]
            results.append((f"binary difference: {mode or 'none'}", code == want and tag in summ, code, want))
        # Generated certificate content differs: detected by the inventory.
        open(os.path.join(tmp, "new", "tests/rlt006/gen/c.rlt"), "w").write("generated, altered\n")
        for side in ("old", "new"):
            open(os.path.join(tmp, f"rlt-{side}"), "w").write(FAKE.replace('os.environ.get("FAKE_MODE", "")', "''"))
        out = os.path.join(tmp, "out-gen")
        code = main(["--old-rlt", os.path.join(tmp, "rlt-old"), "--old-root", os.path.join(tmp, "old"),
                     "--new-rlt", os.path.join(tmp, "rlt-new"), "--new-root", os.path.join(tmp, "new"),
                     "--out", out, "--commands", cmds])
        results.append(("generated certificate content differs", code == 1 and
                        "INVENTORY\ttests/rlt006/gen/c.rlt" in open(os.path.join(out, "summary.tsv")).read(), code, 1))
        # A generated certificate missing from the new tree.
        os.remove(os.path.join(tmp, "new", "tests/rlt006/gen/c.rlt"))
        out = os.path.join(tmp, "out-missing")
        code = main(["--old-rlt", os.path.join(tmp, "rlt-old"), "--old-root", os.path.join(tmp, "old"),
                     "--new-rlt", os.path.join(tmp, "rlt-new"), "--new-root", os.path.join(tmp, "new"),
                     "--out", out, "--commands", cmds])
        results.append(("generated certificate missing", code == 1, code, 1))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("# compare-outputs self-test")
    for name, ok, code, want in results:
        print(f"{'PASS' if ok else 'FAIL'}\t{name}\texit {code} (want {want})")
    allok = all(ok for _, ok, _, _ in results)
    print(f"# RESULT {'every difference detected' if allok else 'a difference went undetected'}")
    return 0 if allok else 1


if __name__ == "__main__":
    sys.exit(main())
