#!/usr/bin/env bash
# Single invocation; baseline must pass before supplementary compilation.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd -P)"
expected="${1:?Externally reviewed replay commit required}"
dest="${2:?New external evidence directory required}"
out="$(realpath -m "$dest")"
python3 -I -S -B -O "$src/test_replay_checks.py"
bash "$src/verify-lean.sh" "$expected" "$dest"
python3 -I -S -B "$src/supplement_checks.py" prepare "$expected" "$out"
node "$src/supplement/boundary.js" | tee "$out/supplement/computational.json"
python3 -I -S -B "$src/supplement_checks.py" computation "$out/supplement/computational.json"
cd "$out/mathlib"
test "$(git rev-parse HEAD)" = d13f23b723b8a846827a245b89c10fc7d3f11612
git diff --exit-code HEAD -- lake-manifest.json lean-toolchain
export LG_SRC="$src/supplement" LG_OUT="$out" LG_TOOLCHAIN=leanprover/lean4:v4.34.1
unset LEAN_PATH LEAN_SRC_PATH
elan run "$LG_TOOLCHAIN" lake env bash -euo pipefail -c '
  export LEAN_PATH="$LG_OUT/olean${LEAN_PATH:+:$LEAN_PATH}"
  cd "$LG_SRC"
  elan run "$LG_TOOLCHAIN" lean -o "$LG_OUT/olean/StatementCoverage.olean" StatementCoverage.lean 2>&1 | tee "$LG_OUT/supplement/StatementCoverage.log"
  cd "$LG_OUT/supplement"
  elan run "$LG_TOOLCHAIN" lean Audit.lean 2>&1 | tee audit.log
  elan run "$LG_TOOLCHAIN" lean Statements.lean 2>&1 | tee statements.log
'
python3 -I -S -B "$src/supplement_checks.py" seal "$out"
printf '%s\n' 'BASELINE AND SUPPLEMENT BUILD/AUDIT: PASS; RESEARCH ACCEPTANCE PENDING.' | tee "$out/combined-status.txt"
