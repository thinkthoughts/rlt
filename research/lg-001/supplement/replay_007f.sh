#!/usr/bin/env bash
# LG-007F fresh project replay using a separately obtained Mathlib cache.
set -euo pipefail
src="$(cd "$(dirname "$0")/.." && pwd -P)"
expected="${1:?Expected full replay commit required}"
mathlib="$(realpath "${2:?Mathlib checkout required}")"
out="$(realpath -m "${3:?New evidence directory required}")"
toolchain=leanprover/lean4:v4.34.1
root="$(git -C "$src" rev-parse --show-toplevel)"
test "$(git -C "$root" rev-parse HEAD)" = "$expected"
test -z "$(git -C "$root" status --porcelain --untracked-files=all)"
test "$(git -C "$mathlib" rev-parse HEAD)" = d13f23b723b8a846827a245b89c10fc7d3f11612
test "$(cat "$mathlib/lean-toolchain")" = "$toolchain"
test ! -e "$out"
case "$out/" in "$root/"*|"$mathlib/"*) echo "Evidence must be external"; exit 1;; esac
mkdir -p "$out/olean"
python3 -I -S -B -O - "$src" "$out" <<'PY'
import json, pathlib, subprocess, sys
src, out = map(pathlib.Path, sys.argv[1:])
m = json.loads((src/"supplement/audit-007c-manifest.json").read_text())
for p, sha in m["git_blob_sha1"].items():
    f = src/p
    actual = subprocess.check_output(["git","hash-object",str(f)],text=True).strip()
    if actual != sha or f.is_symlink():
        raise SystemExit("SOURCE IDENTITY FAIL: "+p)
(out/"source-manifest.json").write_text(json.dumps(m,indent=2)+"\n")
print("Eight mathematical source identities: PASS")
PY
printf '%s\n' "$expected" > "$out/replay-commit.txt"
unset LEAN_PATH LEAN_SRC_PATH
elan run "$toolchain" lean --version > "$out/lean-version.txt"
grep -Eq '^Lean \(version 4\.34\.1(,|\))' "$out/lean-version.txt"
cp "$mathlib/lake-manifest.json" "$out/mathlib-lock.json"
git -C "$mathlib" diff --exit-code HEAD -- lake-manifest.json lean-toolchain
# Check exact package identities separately from whether each package supplies oleans.
python3 -I -S -B -O "$src/supplement/preflight_007f.py" "$mathlib/.lake/packages" > "$out/dependency-preflight.json" || test "$?" = 1
python3 -I -S -B -O - "$mathlib" "$out" <<'PY'
import pathlib,json,sys,subprocess
mathlib,out=map(pathlib.Path,sys.argv[1:])
d=json.loads((out/"dependency-preflight.json").read_text())
# Mathlib itself lives above the package directory in this installation.
def git(*a):
    return subprocess.check_output(["git","-C",str(mathlib),*a],text=True).strip()
if git("rev-parse","HEAD")!="d13f23b723b8a846827a245b89c10fc7d3f11612" or git("status","--porcelain","--untracked-files=all"):
    raise SystemExit("Mathlib source identity failure")
packages=d["packages"]
if set(packages)!={"mathlib","plausible","LeanSearchClient","importGraph","proofwidgets","aesop","Qq","batteries","Cli"}:
    raise SystemExit("Package inventory failure")
for name,r in packages.items():
    if name=="mathlib": continue
    if not (r.get("pin_match") and r.get("root_match") and r.get("dirty_count")==0):
        raise SystemExit("Dependency source identity failure: "+name)
print("Nine dependency source identities: PASS")
PY
export LG_SRC="$src" LG_OUT="$out" LG_TOOLCHAIN="$toolchain"
cd "$mathlib"
elan run "$toolchain" lake env bash -euo pipefail -c '
  printf "%s\n" "$LEAN_PATH" > "$LG_OUT/dependency-lean-path.txt"
  export LEAN_PATH="$LG_OUT/olean:$LEAN_PATH"
  cd "$LG_SRC/lean"
  for mod in TwoValue ShiftedWindow Peeling IdealRows Correspondence PartitionLists Recursion; do
    elan run "$LG_TOOLCHAIN" lean -o "$LG_OUT/olean/$mod.olean" "$mod.lean" 2>&1 | tee "$LG_OUT/$mod.log"
  done
  cd "$LG_SRC/supplement"
  elan run "$LG_TOOLCHAIN" lean -o "$LG_OUT/olean/StatementCoverage.olean" StatementCoverage.lean 2>&1 | tee "$LG_OUT/StatementCoverage.log"
  for task in Audit007C Audit007D Statements007E; do
    elan run "$LG_TOOLCHAIN" lean "$task.lean" > "$LG_OUT/$task.log" 2>&1
  done
'
python3 -I -S -B -O "$src/supplement/validate_007d.py" "$out/Audit007C.log" "$out/Audit007D.log" | tee "$out/validated-audit.json"
printf '%s\n' 'FRESH PROJECT BUILD AND AXIOM AUDIT: PASS; acceptance PENDING' | tee "$out/status.txt"
