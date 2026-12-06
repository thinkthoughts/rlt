#!/usr/bin/env bash
# RLT-EXT-001 gate runner: formatting, lints, build, the external-registry
# tests, the pilot records, the independent Python cross-check, and
# preservation of every path EXT-001 must leave unchanged.
#
# usage: scripts/verify-ext-001.sh [--full] [--git FLOATSPEC_CLONE] [BASELINE]
#   BASELINE         default 58f1d40b3e07fb0e2681e5208da319a1f388a7ce (must be
#                    present locally: git fetch --depth=2 origin rlt-ext-001)
#   --git CLONE      also bind vendored evidence to git blobs in CLONE
#   --full           also run the whole cargo test suite (--no-fail-fast);
#                    Lean 4.34.0-rc2 on PATH, or RLT_ALLOW_NO_LEAN=1
# Exits 0 only if every gate holds. Executes nothing named in a record.
set -uo pipefail
cd "$(dirname "$0")/.."
BASE=58f1d40b3e07fb0e2681e5208da319a1f388a7ce; CLONE=""; FULL=0
while [ $# -gt 0 ]; do
  case "$1" in
    --full) FULL=1; shift ;;
    --git) CLONE="$2"; shift 2 ;;
    *) BASE="$1"; shift ;;
  esac
done
fail=0
gate() { local name="$1"; shift; printf '== %-44s ' "$name"; if out=$("$@" 2>&1); then echo PASS; else echo FAIL; echo "$out" | tail -20; fail=1; fi; }

echo "candidate $(git rev-parse HEAD 2>/dev/null || echo '(not a git checkout)')"
echo "baseline  $BASE"
gate "cargo fmt --check" cargo fmt --all -- --check
gate "cargo clippy -D warnings" cargo clippy --release --all-targets -q -- -D warnings
gate "cargo build --release" cargo build --release -q
gate "external tests (positive + adversarial)" cargo test --release -q --test external
gate "rlt external list exits 0" target/release/rlt external list
for r in external/records/*.yaml; do
  gate "validate $(basename "$r")" target/release/rlt external validate "$r"
done
if [ -n "$CLONE" ]; then
  gate "check-external.py --git (blob binding)" python3 scripts/check-external.py --git "$CLONE"
else
  gate "check-external.py" python3 scripts/check-external.py
fi

# Preservation: identical git tree ids at baseline and candidate.
preserved="kernel syntax spec definitions certificates lib statements compose sources conventions
  readingpoints points residues lean tests research correspondence verification RH
  rust-toolchain.toml Cargo.toml Cargo.lock kernel/Cargo.toml syntax/Cargo.toml cli/Cargo.toml
  cli/src/compose.rs cli/src/deps.rs cli/src/explain.rs cli/src/defreg.rs
  cli/src/prove.rs cli/src/discover.rs cli/src/discover_defs.rs cli/src/gen.rs cli/src/residues.rs"
if git cat-file -e "$BASE^{commit}" 2>/dev/null; then
  for p in $preserved; do
    b=$(git rev-parse -q --verify "$BASE:$p" 2>/dev/null || echo absent)
    h=$(git rev-parse -q --verify "HEAD:$p" 2>/dev/null || echo absent)
    [ "$b" = absent ] && [ "$h" = absent ] && continue
    gate "preserved $p" test "$b" = "$h"
  done
  echo "-- changed files $BASE..HEAD"
  git diff --name-status "$BASE" HEAD
else
  echo "== preservation                                 FAIL (baseline $BASE not present; git fetch --depth=2)"; fail=1
fi
if [ "$FULL" = 1 ]; then
  gate "cargo test --release --no-fail-fast (full)" cargo test --release --no-fail-fast -q
fi
[ "$fail" = 0 ] && echo "RESULT all EXT-001 gates hold" || echo "RESULT FAILED"
exit "$fail"
