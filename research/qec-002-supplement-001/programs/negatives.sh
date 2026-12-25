#!/usr/bin/env bash
# QSN-001 review: check.py must reject five altered inputs. usage: negatives.sh RLT_RESEARCH FOUND COUNTS
here=$(cd "$(dirname "$0")" && pwd); S=$(realpath "$1"); F=$(realpath "$2"); C=$(realpath "$3"); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; bad=0
try() { out=$(python3 -I "$here/check.py" "$2" "$3" "$4" 2>&1); if [ $? -ne 0 ] && grep -q 'INDEPENDENT_CHECK=FAIL' <<<"$out"; then echo "rejected  $1"; else echo "ACCEPTED  $1"; bad=1; fi; }
fresh() { rm -rf "$T/r"; mkdir "$T/r"; cp -r "$S/qec-002a" "$S/qec-002b" "$T/r/"; }
fresh; sed -i '$d' "$T/r/qec-002a/Z7.txt"; try "a mask dropped from Z7.txt" "$T/r" "$F" "$C"
fresh; sed -i '3s/ .*/ 1/' "$T/r/qec-002b/W.txt"; try "a false boundary certificate" "$T/r" "$F" "$C"
fresh; z=$(sed -n 6p "$S/qec-002a/Z7.txt"); sed -i "s/619685614089/$z/" "$T/r/qec-002b/ranks.json"; try "a boundary in place of the weight-10 cycle" "$T/r" "$F" "$C"
head -40 "$F" > "$T/f"; try "a shortened search result" "$S" "$T/f" "$C"
sed '$d' "$C" > "$T/c"; try "an incomplete count of subsets" "$S" "$F" "$T/c"
[ $bad = 0 ] && echo NEGATIVES=PASS || { echo NEGATIVES=FAIL; exit 1; }
