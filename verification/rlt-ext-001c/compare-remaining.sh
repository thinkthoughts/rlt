#!/usr/bin/env bash
# RLT-EXT-001C: completes the sections of scripts/compare-reports-def001a.sh
# that did not finish in the RLT-EXT-001 session: per-entry `deps` (text and
# json), `deps --verify-lib` (text and json), `compose` of every bundle, then
# scripts/compare-reports.sh (every tests/ proof file + record commands).
# Same comparison rule as the repository script (stdout+stderr+exit for the
# extended part; compare-reports.sh as committed).
# usage: compare-remaining.sh OLD_RLT OLD_ROOT NEW_RLT NEW_ROOT
set -uo pipefail
old_bin=$(realpath "$1"); old_root=$(cd "$2" && pwd); new_bin=$(realpath "$3"); new_root=$(cd "$4" && pwd)
old() { "$old_bin" --root "$old_root" "$@"; }
new() { "$new_bin" --root "$new_root" "$@"; }
cd "$old_root"; n=0; d=0
same() { local label=$1; shift; n=$((n+1)); local a b
  a=$(old "$@" 2>&1; echo "exit $?"); b=$(new "$@" 2>&1; echo "exit $?")
  [ "$a" = "$b" ] || { d=$((d+1)); echo "DIFF $label"; diff <(echo "$a") <(echo "$b") | head -8; }; }
for l in $(git ls-files 'lib/*.yaml' | sort); do id=$(basename "$l" .yaml); same "deps $id" deps "$id"; same "deps $id json" deps "$id" --format json; done
same "deps --verify-lib" deps --verify-lib
same "deps --verify-lib json" deps --verify-lib --format json
for b in $(git ls-files 'compose/*.yaml' | sort); do same "compose $b" compose "$b"; done
echo "extended (remaining): $n compared, $d differ"
"$new_root/scripts/compare-reports.sh" "$old_bin" "$old_root" "$new_bin" "$new_root"; base=$?
[ "$d" = 0 ] && [ "$base" = 0 ]; echo "exit $?"
