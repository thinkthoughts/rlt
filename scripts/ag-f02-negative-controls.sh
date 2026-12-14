#!/bin/sh
# RLT-SDK-001 A1: negative controls for AG-F02 failure propagation.
#
#   sh scripts/ag-f02-negative-controls.sh
#
# Runs the real scripts/agent-001-acceptance.sh, unmodified, in disposable git
# worktrees of HEAD whose AG-F02 regression has been broken on purpose, and
# requires every broken run to fail the acceptance stage. cargo is replaced by
# a stub that succeeds (the fmt/clippy/test stages are covered by the full
# acceptance run, not here), so each control takes seconds. The built binary
# target/release/rlt is copied into each worktree, and the generated certificates that
# lib/ cites are materialized there and checked against their pinned manifests.
#
# Controls
#   P0  no mutation                          -> exit 0, "ACCEPTANCE PASS"   (harness positive control)
#   N1  a regression assertion made false    -> exit != 0, "AG-F02 regression failed", no PASS
#   N2  the regression exits 7 before work   -> same
#   N3  the rlt binary replaced by exit 2    -> same
#   N4  definitions/double.rlt drifted       -> same (pinned digest check)
#   H1  N1 under the historical (5b89f97) script, when that commit is present:
#       expected to PASS wrongly, reproducing the defect the fix removed. This
#       shows the controls can detect the defect; it is informational.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
BIN="$ROOT/target/release/rlt"
[ -x "$BIN" ] || { echo "build first: cargo build --release --locked" >&2; exit 2; }
HIST=5b89f97a32f0628e5a810e3e47eb049352535107
WORK=$(mktemp -d)
TREES=""
cleanup() {
  for t in $TREES; do git -C "$ROOT" worktree remove --force "$t" >/dev/null 2>&1 || true; done
  rm -rf "$WORK"
}
trap cleanup EXIT

mkdir -p "$WORK/stub"
printf '#!/bin/sh\necho "cargo stub: $*"\nexit 0\n' > "$WORK/stub/cargo"
chmod +x "$WORK/stub/cargo"

FAILS=0
control() { # name script-source mutation expect(pass|fail)
  name=$1; src=$2; mut=$3; expect=$4
  t="$WORK/$name"
  git -C "$ROOT" worktree add -q --detach "$t" HEAD
  TREES="$TREES $t"
  mkdir -p "$t/target/release"
  cp "$BIN" "$t/target/release/rlt"
  # lib/ cites generated certificates (gitignored, pinned by manifest): materialize and check them.
  for g in rlt006 rlt007s1 rlt007s4; do
    (cd "$t" && python3 "scripts/gen-$g.py" "$BIN" --materialize-only > /dev/null \
       && sha256sum -c --quiet "tests/$g/manifest.sha256") || { echo "$name: cannot materialize tests/$g/gen" >&2; exit 2; }
  done
  if [ "$src" = historical ]; then
    git -C "$ROOT" show "$HIST:scripts/agent-001-acceptance.sh" > "$t/scripts/agent-001-acceptance.sh"
  fi
  case $mut in
    none) ;;
    assert) sed -i "s/assert results\['correct-pin'\]\['exit'\] == 0/assert results['correct-pin']['exit'] == 99/" \
              "$t/research/agent-000f/regression.py"
            grep -q "== 99" "$t/research/agent-000f/regression.py" || { echo "$name: mutation not applied" >&2; exit 2; } ;;
    exit7) sed -i 's/^def main():$/def main():\n    raise SystemExit(7)/' "$t/research/agent-000f/regression.py"
           grep -q "SystemExit(7)" "$t/research/agent-000f/regression.py" || { echo "$name: mutation not applied" >&2; exit 2; } ;;
    binary) printf '#!/bin/sh\nexit 2\n' > "$t/target/release/rlt" ;;
    drift) printf '\n; drift\n' >> "$t/definitions/double.rlt" ;;
  esac
  set +e
  (cd "$t" && PATH="$WORK/stub:$PATH" sh scripts/agent-001-acceptance.sh HEAD) > "$WORK/$name.log" 2>&1
  code=$?
  set -e
  passed=no; grep -q "ACCEPTANCE PASS" "$WORK/$name.log" && passed=yes
  named=no; grep -q "AG-F02 regression failed" "$WORK/$name.log" && named=yes
  ok=no
  if [ "$expect" = pass ]; then
    [ "$code" -eq 0 ] && [ "$passed" = yes ] && ok=yes
  else
    [ "$code" -ne 0 ] && [ "$passed" = no ] && [ "$named" = yes ] && ok=yes
  fi
  printf '%-3s %-10s %-7s exit=%-3s pass_line=%-3s ag_f02_failure_named=%-3s expected=%-4s %s\n' \
    "$name" "$src" "$mut" "$code" "$passed" "$named" "$expect" "$([ $ok = yes ] && echo OK || echo UNEXPECTED)"
  if [ $ok = no ]; then
    FAILS=$((FAILS + 1)); sed 's/^/    | /' "$WORK/$name.log" | tail -n 25
  fi
}

control P0 current none pass
control N1 current assert fail
control N2 current exit7 fail
control N3 current binary fail
control N4 current drift fail
if git -C "$ROOT" cat-file -e "$HIST^{commit}" 2>/dev/null; then
  control H1 historical assert pass
else
  echo "H1  skipped: commit $HIST not present (shallow clone); fetch it to reproduce the historical defect"
fi

if [ "$FAILS" -eq 0 ]; then
  echo "AG-F02 NEGATIVE CONTROLS PASS"
else
  echo "AG-F02 NEGATIVE CONTROLS FAIL ($FAILS unexpected)" >&2
  exit 1
fi
