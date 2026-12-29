#!/usr/bin/env python3
"""Import allowlist (controls P01, R02): sources import Mathlib or this project only, and the manifest holds
Mathlib at its pin plus the packages that Mathlib itself inherits."""
import json, re, sys
from pathlib import Path
PIN = "58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf"
INHERITED = {"plausible", "LeanSearchClient", "importGraph", "proofwidgets", "aesop", "Qq", "batteries", "Cli"}
def sources(files, allowed):
    return [f"{f}: import {m}" for f in files for m in re.findall(r"^\s*(?:public\s+|meta\s+|private\s+)*import\s+(?:all\s+)?([\w.«»]+)", Path(f).read_text(), re.M)
            if m.split(".")[0] not in allowed]
def manifest(path):
    p = json.load(open(path))["packages"]; bad = [x["name"] for x in p if x["name"] != "mathlib" and (x["name"] not in INHERITED or not x["inherited"])]
    m = [x for x in p if x["name"] == "mathlib"]
    return bad + ([] if len(m) == 1 and m[0]["rev"] == PIN else ["mathlib is off its pin"])
if __name__ == "__main__":
    root = Path(sys.argv[1]); sol = [root / "RLTRH001.lean", *sorted((root / "RLTRH001").glob("*.lean"))]
    if len(sys.argv) > 2: sol = [Path(x) for x in sys.argv[2:]]
    bad = sources(sol, {"Mathlib", "RLTRH001"}) + sources([root / "Challenge/Statements.lean"], {"Mathlib"}) + manifest(root / "lake-manifest.json")
    print("REFUSED\n" + "\n".join(bad) if bad else f"PASS {len(sol)} solution files, challenge, manifest"); sys.exit(bool(bad))
