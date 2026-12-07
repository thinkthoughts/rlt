#!/usr/bin/env bash
# Run from anywhere: bash research/lg-001/verify-lean.sh /path/to/new-evidence-dir
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)"
out="$(realpath -m "${1:?Supply a NEW evidence directory outside the repository}")"
test ! -e "$out"
mkdir -p "$out"
out="$(realpath "$out")"
cd "$src"
python3 - "$src" "$out" <<'PY'
import json, pathlib, subprocess, sys
src,out=map(pathlib.Path,sys.argv[1:])
m=json.loads((src/'verification-manifest.json').read_text())
for p,expected in m['git_blob_sha1'].items():
    actual=subprocess.check_output(['git','hash-object','--no-filters',str(src/p)],text=True).strip()
    if actual != expected: raise SystemExit(f'IDENTITY FAIL: {p}: {actual} != {expected}')
    if p.endswith('.lean'):
        import re
        if re.search(r'\bsorry\b|\badmit\b|^\s*axiom\s', (src/p).read_text(), re.M):
            raise SystemExit(f'PLACEHOLDER POLICY FAIL: {p}')
(out/'manifest.json').write_text(json.dumps(m,indent=2)+'\n')
(out/'Audit.lean').write_text('\n'.join('import '+x for x in m['modules'])+'\n\n'+'\n'.join('#print axioms '+x for x in m['theorems'])+'\n')
print('SOURCE IDENTITY: PASS')
PY
git rev-parse HEAD > "$out/replay-commit.txt"
node "$src/verify.js" | tee "$out/computational.json"
python3 - "$out/computational.json" <<'PY'
import json,sys
x=json.load(open(sys.argv[1]))
assert x==dict(tableChecks=70,reciprocity=35,window=80,coefficients=126,recursion=64,status="PASS"), x
PY
pin="$(python3 -c 'import json; print(json.load(open("verification-manifest.json"))["mathlib_commit"])')"
toolchain="$(python3 -c 'import json; print(json.load(open("verification-manifest.json"))["lean_toolchain"])')"
git clone https://github.com/leanprover-community/mathlib4.git "$out/mathlib"
cd "$out/mathlib"
git checkout --detach "$pin"
test "$(git rev-parse HEAD)" = "$pin"
test "$(cat lean-toolchain)" = "$toolchain"
git ls-files --error-unmatch lake-manifest.json >/dev/null
cp lake-manifest.json "$out/mathlib-lake-manifest.json"
elan toolchain install "$toolchain"
lean --version | tee "$out/lean-version.txt"
lake exe cache get 2>&1 | tee "$out/cache.log"
git diff --exit-code -- lake-manifest.json lean-toolchain
mkdir "$out/olean"
export LG_SRC="$src/lean" LG_OUT="$out"
lake env bash -euo pipefail -c '
  export LEAN_PATH="$LG_OUT/olean${LEAN_PATH:+:$LEAN_PATH}"
  cd "$LG_SRC"
  for mod in TwoValue ShiftedWindow Peeling IdealRows Correspondence PartitionLists Recursion; do
    lean -o "$LG_OUT/olean/$mod.olean" "$mod.lean" 2>&1 | tee "$LG_OUT/$mod.log"
  done
  cd "$LG_OUT"
  lean Audit.lean 2>&1 | tee audit.log
'
python3 - "$out" <<'PY'
import json,pathlib,re,sys
out=pathlib.Path(sys.argv[1])
m=json.loads((out/'manifest.json').read_text())
log=(out/'audit.log').read_text()
results={}
for name in m['theorems']:
    pat=r"(?m)^'"+re.escape(name)+r"' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)"
    matches=list(re.finditer(pat,log))
    if len(matches)!=1: raise SystemExit(f'MISSING OR DUPLICATE AXIOM RESULT: {name}')
    axioms=[a.strip() for a in (matches[0].group(1) or '').split(',') if a.strip()]
    if not set(axioms)<=set(m['allowed_axioms']): raise SystemExit(f'AXIOM POLICY FAIL: {name}: {axioms}')
    results[name]=axioms
(out/'axioms.json').write_text(json.dumps(results,indent=2)+'\n')
print(f'AXIOM POLICY: PASS ({len(results)} theorems)')
PY
printf '%s\n' 'BUILD AND AXIOM POLICY: PASS; statement fidelity and independent acceptance remain pending.' | tee "$out/status.txt"
