"""LG-006C replay checks; run with python3 -I -S -B."""
import json
import pathlib
import re
import subprocess
import sys

CANDIDATE = "8be1a3d799b2ecbc8210fd5a1712e0406b8fcb74"
MATHLIB = "d13f23b723b8a846827a245b89c10fc7d3f11612"
TOOLCHAIN = "leanprover/lean4:v4.34.1"
MODULES = ("TwoValue", "ShiftedWindow", "Peeling", "IdealRows",
           "Correspondence", "PartitionLists", "Recursion")
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
EXPECTED = dict(tableChecks=70, reciprocity=35, window=80,
                coefficients=126, recursion=64, status="PASS")

def require(ok, message):
    if not ok:
        raise ValueError(message)

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args])

def computation(path):
    data = json.loads(path.read_text())
    require(type(data) is dict and data.keys() == EXPECTED.keys()
            and all(type(data[k]) is type(v) and data[k] == v
                    for k, v in EXPECTED.items()), "COMPUTATIONAL RESULT FAIL")

def destination(root, path):
    out = path.resolve()
    require(not out.exists() and not path.is_symlink(), "EVIDENCE EXISTS")
    require(out != root and root not in out.parents, "EVIDENCE INSIDE CHECKOUT")
    return out

def preflight(src, expected, path):
    root = pathlib.Path(git(src, "rev-parse", "--show-toplevel").decode().strip()).resolve()
    require(bool(re.fullmatch("[0-9a-f]{40}", expected)), "EXPECTED FULL COMMIT REQUIRED")
    require(git(root, "rev-parse", "HEAD").decode().strip() == expected, "REPLAY COMMIT FAIL")
    require(not git(root, "status", "--porcelain", "--untracked-files=all"), "DIRTY CHECKOUT")
    out = destination(root, path)
    m = json.loads((src / "verification-manifest.json").read_text())
    require(m["schema"] == 2 and m["candidate_commit"] == CANDIDATE
            and m["mathlib_commit"] == MATHLIB and m["lean_toolchain"] == TOOLCHAIN,
            "PIN POLICY FAIL")
    require(tuple(m["modules"]) == MODULES and set(m["allowed_axioms"]) == ALLOWED,
            "MODULE OR AXIOM POLICY FAIL")
    paths = {"verify.js"} | {"lean/" + mod + ".lean" for mod in MODULES}
    require(set(m["git_blob_sha1"]) == paths, "SOURCE INVENTORY FAIL")
    require({p.name for p in (src / "lean").iterdir()} ==
            {mod + ".lean" for mod in MODULES}, "UNEXPECTED LEAN DIRECTORY ENTRY")
    namespaces = ("RltLg", "RltLg.Window", "RltLg.Peeling", "RltLg.IdealRows",
                  "RltLg.Correspondence", "RltLg.PartitionLists", "RltLg.Recursion")
    thms, defs = [], []
    for p in sorted(paths):
        file = src / p
        require(file.is_file() and not file.is_symlink(), "SOURCE TYPE FAIL: " + p)
        rel = file.relative_to(root).as_posix()
        frozen = git(root, "show", CANDIDATE + ":" + rel)
        require(file.read_bytes() == frozen, "FROZEN SOURCE FAIL: " + p)
        require(git(root, "rev-parse", CANDIDATE + ":" + rel).decode().strip()
                == m["git_blob_sha1"][p], "BLOB MANIFEST FAIL: " + p)
    for mod, ns in zip(MODULES, namespaces):
        code = (src / "lean" / (mod + ".lean")).read_text()
        require(not re.search(r"\bsorry\b|\badmit\b|^\s*axiom\s", code, re.M),
                "PLACEHOLDER POLICY FAIL")
        thms += [ns + "." + n for n in re.findall(r"^(?:theorem|lemma)\s+(\w+)", code, re.M)]
        defs += [ns + "." + n for n in re.findall(
            r"^(?:noncomputable )?(?:def|abbrev|instance)\s+([A-Za-z][A-Za-z0-9_']*)", code, re.M)]
    require(m["theorems"] == thms and m["definitions"] == defs
            and len(set(thms + defs)) == 132, "DECLARATION INVENTORY FAIL")
    out.mkdir(parents=True, exist_ok=False)
    (out / "manifest.json").write_text(json.dumps(m, indent=2) + "\n")
    (out / "Audit.lean").write_text("\n".join("import " + x for x in MODULES)
        + "\n\n" + "\n".join("#print axioms " + x for x in thms + defs) + "\n")
    (out / "replay-commit.txt").write_text(expected + "\n")
    print(out)

def audit(out):
    m = json.loads((out / "manifest.json").read_text())
    log = (out / "audit.log").read_text()
    results = {}
    for name in m["theorems"] + m["definitions"]:
        pat = r"(?m)^'" + re.escape(name) + r"' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)\s*$"
        matches = list(re.finditer(pat, log))
        require(len(matches) == 1, "MISSING OR DUPLICATE AXIOM RESULT: " + name)
        axioms = [x.strip() for x in (matches[0].group(1) or "").split(",") if x.strip()]
        require(set(axioms) <= ALLOWED, "AXIOM POLICY FAIL: " + name)
        results[name] = axioms
    (out / "axioms.json").write_text(json.dumps(results, indent=2) + "\n")
    print("AXIOM POLICY: PASS (" + str(len(results)) + " declarations)")

if __name__ == "__main__":
    try:
        cmd = sys.argv[1]
        if cmd == "preflight":
            preflight(pathlib.Path(sys.argv[2]).resolve(), sys.argv[3], pathlib.Path(sys.argv[4]))
        elif cmd == "computation":
            computation(pathlib.Path(sys.argv[2]))
        elif cmd == "audit":
            audit(pathlib.Path(sys.argv[2]))
        else:
            raise ValueError("UNKNOWN COMMAND")
    except (ValueError, OSError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        raise SystemExit(str(exc))
