#!/usr/bin/env bash
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd -P)"
expected="${1:?Supply externally reviewed full replay commit}"
dest="${2:?Supply NEW external evidence directory}"
out="$(python3 -I -S -B "$src/replay_checks.py" preflight "$src" "$expected" "$dest")"
echo "SOURCE IDENTITY: PASS"
node "$src/verify.js" | tee "$out/computational.json"
python3 -I -S -B "$src/replay_checks.py" computation "$out/computational.json"
pin=d13f23b723b8a846827a245b89c10fc7d3f11612
toolchain=leanprover/lean4:v4.34.1
git clone https://github.com/leanprover-community/mathlib4.git "$out/mathlib"
cd "$out/mathlib"
git checkout --detach "$pin"
test "$(git rev-parse HEAD)" = "$pin"
test "$(cat lean-toolchain)" = "$toolchain"
git ls-files --error-unmatch lake-manifest.json >/dev/null
cp lake-manifest.json "$out/mathlib-lake-manifest.json"
elan toolchain install "$toolchain"
unset LEAN_PATH LEAN_SRC_PATH
elan run "$toolchain" lean --version | tee "$out/lean-version.txt"
grep -Eq '^Lean \(version 4\.34\.1(,|\))' "$out/lean-version.txt"
elan run "$toolchain" lake exe cache get 2>&1 | tee "$out/cache.log"
git diff --exit-code HEAD -- lake-manifest.json lean-toolchain
mkdir "$out/olean"
export LG_SRC="$src/lean" LG_OUT="$out" LG_TOOLCHAIN="$toolchain"
elan run "$toolchain" lake env bash -euo pipefail -c '
  export LEAN_PATH="$LG_OUT/olean${LEAN_PATH:+:$LEAN_PATH}"
  cd "$LG_SRC"
  for mod in TwoValue ShiftedWindow Peeling IdealRows Correspondence PartitionLists Recursion; do
    elan run "$LG_TOOLCHAIN" lean -o "$LG_OUT/olean/$mod.olean" "$mod.lean" 2>&1 | tee "$LG_OUT/$mod.log"
  done
  cd "$LG_OUT"
  elan run "$LG_TOOLCHAIN" lean Audit.lean 2>&1 | tee audit.log
'
python3 -I -S -B "$src/replay_checks.py" audit "$out"
printf '%s\n' 'BUILD AND AXIOM POLICY: PASS; independent acceptance and statement fidelity PENDING.' | tee "$out/status.txt"
