#!/bin/sh
# RLT-AGENT-001 acceptance (completes RLT-AGENT-000f F08/F09 and runs the audit interface checks).
#
#   sh scripts/agent-001-acceptance.sh [BASE]      BASE defaults to origin/main
#
# F08  rustfmt, clippy -D warnings, the full cargo test suite, AG-F02 regression;
# F09  no change under kernel/ relative to BASE;
# plus: library identities (deps --verify-lib), the example claims, determinism
# of result_sha256 and independent digest verification. Lean-dependent tests
# need Lean; without it set RLT_ALLOW_NO_LEAN=1 (they then skip and say so).
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BASE=${1:-origin/main}
cd "$ROOT"
say() { printf '\n== %s\n' "$*"; }
fail() { echo "agent-001 acceptance: $*" >&2; exit 1; }

say "F09 kernel unchanged relative to $BASE"
[ -z "$(git diff --name-only "$BASE" -- kernel)" ] || fail "kernel/ differs from $BASE"
echo "kernel/: no differences"

say "F08 rustfmt and clippy"
cargo fmt --all -- --check
cargo clippy --all-targets -- -D warnings

say "F08 full test suite (includes agent000f F01-F07 and audit A01-A13)"
cargo build --release --locked -q
cargo test --release --locked -q

say "F08 AG-F02 post-fix regression (historical reproduction preserved separately)"
EV=$(mktemp -d)/ag-f02
if python3 research/agent-000f/regression.py "$EV" > "${EV}.log" 2>&1; then
  tail -n 1 "${EV}.log"
else
  cat "${EV}.log" >&2
  fail "AG-F02 regression failed"
fi

say "F07 library identities"
target/release/rlt deps --verify-lib > /dev/null || fail "deps --verify-lib failed"
echo "lib/: every entry verified"

say "rlt audit examples, determinism and digest verification"
T=$(mktemp -d)
for c in examples/audit/*.json; do
  n=$(basename "$c" .json)
  target/release/rlt audit "$c" --out "$T/$n.1.json" || fail "$c not VERIFIED"
  target/release/rlt audit "$c" --out "$T/$n.2.json"
  target/release/rlt audit --verify-result "$T/$n.1.json"
  a=$(grep '"result_sha256"' "$T/$n.1.json"); b=$(grep '"result_sha256"' "$T/$n.2.json")
  [ "$a" = "$b" ] || fail "$c: result_sha256 differs between runs"
done
say "RLT-AGENT-001 ACCEPTANCE PASS"
