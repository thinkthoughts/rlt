#!/bin/sh
# Independent check of copied backends. It shares no code and no digest list with protect.py, and only reads.
#   sh verify-backends.sh COPIES_DIR RLT_RV_CLONE
# Each executable's digest must appear in an acceptance record of rlt-rv at the commit below, and each copy must equal its
# original byte for byte. For the check to be independent, someone other than the developer session runs it and reads the output.
set -u; [ $# = 2 ] || { sed -n 2,6p "$0"; exit 64; }
D=$(cd "$1" && pwd) || exit 1; R=$2; C=5b8a95e3541be478cee18e3a52305681daa41641; bad=0; n=0
records=$(git -C "$R" grep -hE '[0-9a-f]{64}' "$C" -- docs/RLT-SDK-PERMANENT-INSTALL-001.md docs/RLT-OXI-001-O2-ACCEPTANCE.md) || { echo "WRONG acceptance records unavailable in $R"; exit 1; }
[ "$(find "$D" -type f -perm /222 | wc -l)" = 0 ] && echo "ok    nothing is writable" || { echo "WRONG writable files"; bad=1; }
(cd "$D" && sha256sum --quiet -c SHA256SUMS) && echo "ok    seal holds" || { echo "WRONG seal"; bad=1; }
for f in "$D"/*/; do
  f=${f%/}; x=$(find "$f" -type f -perm -100 | head -n 2); [ "$(printf '%s\n' "$x" | grep -c .)" = 1 ] || { echo "WRONG $f: expected one executable"; bad=1; continue; }
  h=$(sha256sum "$x" | cut -d' ' -f1); n=$((n + 1)); case "$records" in *"$h"*) echo "ok    $(basename "$x") $h is in an acceptance record";; *) echo "WRONG $x: $h is in no acceptance record"; bad=1;; esac
  o=$(python3 -I -c 'import json,sys
for b in json.load(open(sys.argv[1]))["backends"]:
    if b["folder"] == sys.argv[2]: print(b["copied_from"])' "$D/PROTECTED.json" "$(basename "$f")")
  for y in "$f"/*; do cmp -s "$y" "$(dirname "$o")/$(basename "$y")" && echo "ok    $(basename "$y") equals its original" || { echo "WRONG $(basename "$y") differs from its original, or the original is gone: $o"; bad=1; }; done
done
echo "$n executables"; [ $bad = 0 ] && [ $n -gt 0 ] && echo BACKENDS_VERIFIED=PASS || { echo BACKENDS_VERIFIED=FAIL; exit 1; }
