"""LG-007A: supplementary source, computation and evidence checks."""
import importlib.util
import json
import pathlib
import re
import sys
import hashlib

SRC = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("baseline", SRC / "replay_checks.py")
b = importlib.util.module_from_spec(spec)
spec.loader.exec_module(b)
require = b.require
SUP = "bdfed32653bcc1cff98dfd0e83308a5a6e2dbe3f"
BOUNDARY = "cdd8210bd2470b26a5e40f853fe037d124452d86"
EXPECTED = {"checks": {"ordinaryThreshold":91,"ordinaryMonotonicity":77,
    "emptyOrdinary":2,"diagonalOrigin":15,"diagonalPositive":115,
    "emptySkew":16,"separatedRecursion":64}, "total":380,"status":"PASS"}

def frozen(root, path, commit, blob):
    require(path.is_file() and not path.is_symlink(), "SOURCE TYPE FAIL: " + str(path))
    rel = path.relative_to(root).as_posix()
    require(path.read_bytes() == b.git(root, "show", commit + ":" + rel),
            "FROZEN SUPPLEMENT FAIL: " + rel)
    require(b.git(root, "rev-parse", commit + ":" + rel).decode().strip() == blob,
            "SUPPLEMENT BLOB FAIL: " + rel)

def prepare(expected, out):
    root = pathlib.Path(b.git(SRC, "rev-parse", "--show-toplevel").decode().strip()).resolve()
    require(b.git(root, "rev-parse", "HEAD").decode().strip() == expected,
            "REPLAY COMMIT FAIL")
    require(not b.git(root, "status", "--porcelain", "--untracked-files=all"),
            "DIRTY CHECKOUT")
    require(root != out and root not in out.parents, "EVIDENCE INSIDE CHECKOUT")
    require((out / "replay-commit.txt").read_text().strip() == expected,
            "BASELINE EVIDENCE COMMIT FAIL")
    # Same invocation must have completed the baseline build and audit.
    require((out / "status.txt").read_text().startswith("BUILD AND AXIOM POLICY: PASS;"),
            "BASELINE STATUS FAIL")
    bm = json.loads((out / "manifest.json").read_text())
    require(bm == json.loads((SRC / "verification-manifest.json").read_text()),
            "BASELINE MANIFEST FAIL")
    records = json.loads((out / "axioms.json").read_text())
    require(set(records) == set(bm["theorems"] + bm["definitions"]) and len(records) == 132,
            "BASELINE INVENTORY FAIL")
    require(all(isinstance(v,list) and all(isinstance(a,str) for a in v)
                and set(v) <= b.ALLOWED for v in records.values()), "BASELINE AXIOM FAIL")
    b.computation(out / "computational.json")
    m = json.loads((SRC / "supplement/manifest.json").read_text())
    require(m["schema"] == 1 and m["supplement_commit"] == SUP
            and m["baseline_commit"] == b.CANDIDATE
            and m["source"] == "supplement/StatementCoverage.lean"
            and set(m["allowed_axioms"]) == b.ALLOWED, "SUPPLEMENT POLICY FAIL")
    file = SRC / m["source"]
    frozen(root, file, SUP, "d6980222b96f67f1d0a34bdb2c292ab90c647690")
    require(m["git_blob_sha1"] == "d6980222b96f67f1d0a34bdb2c292ab90c647690",
            "SUPPLEMENT MANIFEST BLOB FAIL")
    frozen(root, SRC / "supplement/boundary.js", BOUNDARY,
           "64755db9506040396c2e524ace62927978beba26")
    code = file.read_text()
    ns = "RltLg.StatementCoverage."
    require(not re.search(r"\bsorry\b|\badmit\b|^\s*axiom\s", code, re.M),
            "PLACEHOLDER POLICY FAIL")
    thms = [ns+n for n in re.findall(r"^theorem\s+(\w+)", code, re.M)]
    defs = [ns+n for n in re.findall(r"^(?:noncomputable )?(?:def|instance)\s+(\w+)", code, re.M)]
    statements = [{"name":ns+x[0],"statement":x[0]+x[1]} for x in
                  re.findall(r"^theorem\s+(\w+)([\s\S]*?) := by", code, re.M)]
    require(m["theorems"] == thms and m["definitions"] == defs
            and m["statements"] == statements and len(thms)==10 and len(defs)==7
            and len(set(thms+defs))==17, "SUPPLEMENT INVENTORY FAIL")
    dest = out / "supplement"
    dest.mkdir(exist_ok=False)
    (dest / "manifest.json").write_text(json.dumps(m,indent=2)+"\n")
    (dest / "Audit.lean").write_text("import StatementCoverage\n\n" +
        "\n".join("#print axioms "+n for n in thms+defs)+"\n")
    # Human-readable elaborated statements for later fidelity review; not canonical fingerprints.
    (dest / "Statements.lean").write_text("import StatementCoverage\nset_option pp.universes true\n" +
        "\n".join("#check "+n for n in thms)+"\n")
    print("SUPPLEMENT SOURCE AND BASELINE RECORDS: PASS")

def computation(path):
    data = json.loads(path.read_text())
    # Canonical serialization distinguishes floats, booleans and integers.
    require(json.dumps(data, sort_keys=True) == json.dumps(EXPECTED, sort_keys=True),
            "SUPPLEMENT COMPUTATION FAIL")
    print("SUPPLEMENT COMPUTATION: PASS (380 checks)")

def seal(out):
    d = out / "supplement"
    b.audit(d)
    computation(d / "computational.json")
    paths = [out/"manifest.json",out/"axioms.json",out/"computational.json",
             out/"replay-commit.txt",out/"lean-version.txt",d/"manifest.json",
             d/"axioms.json",d/"computational.json",d/"statements.log",
             d/"audit.log",d/"StatementCoverage.log"]
    paths += sorted((out/"olean").glob("*.olean"))
    require({p.stem for p in paths if p.suffix==".olean"} ==
            set(b.MODULES)|{"StatementCoverage"}, "OLEAN INVENTORY FAIL")
    (out/"evidence-sha256.json").write_text(json.dumps({
        p.relative_to(out).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()
        for p in paths},indent=2)+"\n")
    print("SUPPLEMENT AUDIT: PASS; statement fidelity and independent acceptance PENDING")

if __name__ == "__main__":
    try:
        cmd = sys.argv[1]
        if cmd == "prepare":
            prepare(sys.argv[2], pathlib.Path(sys.argv[3]).resolve())
        elif cmd == "computation":
            computation(pathlib.Path(sys.argv[2]))
        elif cmd == "seal":
            seal(pathlib.Path(sys.argv[2]).resolve())
        else:
            raise ValueError("UNKNOWN COMMAND")
    except (ValueError, OSError, KeyError, TypeError) as exc:
        raise SystemExit(str(exc))
