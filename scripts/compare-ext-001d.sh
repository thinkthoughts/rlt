#!/usr/bin/env bash
# RLT-EXT-001D: independently executable output comparison.
#
# usage: scripts/compare-ext-001d.sh BASELINE CANDIDATE OUT [ALLOWED_PATH ...]
#   BASELINE, CANDIDATE  commits present in this repository
#   OUT                  directory for logs, summary.tsv and diffs
#   ALLOWED_PATH         tracked paths of BASELINE allowed to differ in
#                        CANDIDATE (source files of the binary only)
#
# For each commit: a fresh detached worktree under target/compare-worktrees/,
# `cargo build --release` inside it, the generated certificate trees
# materialized by that tree's own binary (scripts/gen-rlt006.py,
# gen-rlt007s1.py, gen-rlt007s4.py --materialize-only) and checked against
# the committed manifests. Then scripts/compare-outputs.py compares file
# inventories (tracked and generated, by SHA-256) and every command's raw
# stdout, stderr and exit status. Exit 0 only when everything is identical
# and complete; any failure, mismatch or incomplete step exits nonzero.
set -euo pipefail
[ $# -ge 3 ] || { sed -n 2,20p "$0"; exit 2; }
base=$1; cand=$2; out=$3; shift 3
repo=$(cd "$(dirname "$0")/.." && pwd)
wt="$repo/target/compare-worktrees"
mkdir -p "$out"; out=$(cd "$out" && pwd)
log="$out/compare.log"; : > "$log"
step() { echo "== $*" | tee -a "$log"; }
for side in base cand; do
  rev=$([ $side = base ] && echo "$base" || echo "$cand")
  d="$wt/$side"
  step "$side: worktree $rev"
  git -C "$repo" worktree remove --force "$d" >/dev/null 2>&1 || rm -rf "$d"
  git -C "$repo" worktree add --detach "$d" "$rev" >>"$log" 2>&1
  step "$side: cargo build --release"
  (cd "$d" && cargo build --release -q) >>"$log" 2>&1
  step "$side: binary $(sha256sum "$d/target/release/rlt" | cut -c1-64)"
  for g in rlt006 rlt007s1 rlt007s4; do
    (cd "$d" && python3 -I "scripts/gen-$g.py" target/release/rlt --materialize-only) >>"$log" 2>&1
    (cd "$d" && python3 -I - "tests/$g/manifest.sha256" <<'PY'
import hashlib, sys
bad = n = 0
for line in open(sys.argv[1], encoding="utf-8"):
    s, p = line.rstrip("\n").split("  ", 1)
    n += 1
    if hashlib.sha256(open(p, "rb").read()).hexdigest() != s:
        bad += 1
print(f"{n} generated, {bad} differ from the manifest")
sys.exit(1 if bad or n == 0 else 0)
PY
    ) | tee -a "$log"
  done
done
step "compare-outputs"
allow=()
for a in "$@"; do allow+=("$a"); done
python3 -I "$repo/scripts/compare-outputs.py" \
  --old-rlt "$wt/base/target/release/rlt" --old-root "$wt/base" \
  --new-rlt "$wt/cand/target/release/rlt" --new-root "$wt/cand" \
  --out "$out" ${allow:+--allow-diff "${allow[@]}"} | tee -a "$log"
exit "${PIPESTATUS[0]}"
