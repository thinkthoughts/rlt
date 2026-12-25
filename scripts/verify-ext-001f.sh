#!/usr/bin/env bash
# RLT-EXT-001F verification runner. Complete verification only: every gate
# runs, each prints PASS or FAIL, and the runner exits 0 only if every gate
# holds. A missing input, tool or dependency is a FAIL (fail closed), never a
# skip. It executes nothing named in an external record.
#
# usage: scripts/verify-ext-001f.sh --out DIR --floatspec CLONE
#                                   [--expect-head SHA] [--h1-repeats N]
#   --out DIR          evidence directory (created; must not exist or be
#                      empty): one log per gate, deps.txt, summary.tsv,
#                      SHA256SUMS
#   --floatspec CLONE  FloatSpec clone holding 1511f2b5 and 3efa1e2f with
#                      history back to the baseline 158263e9 (probes'
#                      --git column, cross-check --git)
#   --expect-head SHA  require HEAD to be exactly this commit
#   --h1-repeats N     repeated parallel H1 rounds (default 10; at least 1)
#   --resume           continue an interrupted run in the same --out DIR for
#                      the same HEAD: gates the earlier segment recorded as
#                      PASS are reported "PASS (earlier segment)" and their
#                      logs kept; every other gate runs. The identity gate and
#                      both preflights always run again. summary.tsv records
#                      which segment produced each result.
#
# Inputs it fetches nothing for: the commits 58f1d40 (native baseline),
# 5b6495fa (original EXT-001 candidate) and e61e62eb (EXT-001D candidate)
# must be present (git fetch --depth=3 origin main rlt-ext-001 rlt-ext-001d).
# Needs: Python 3.13 with verification/rlt-ext-001f/requirements-verify.txt,
# Lean 4.34.0-rc2 (elan), the pinned Rust toolchain, git, sha256sum.
set -uo pipefail
cd "$(dirname "$0")/.."
REPO=$(pwd)
NATIVE=58f1d40b3e07fb0e2681e5208da319a1f388a7ce
EXT001=5b6495fa53311bf798fb534a32f8d0295c1b3593
PARENT=e61e62ebc3c89116797198da8849307bc71eeff6
LEAN_WANT="4.34.0-rc2"
OUT=""; CLONE=""; WANT_HEAD=""; REPEATS=10; RESUME=0
while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="$2"; shift 2 ;;
    --floatspec) CLONE="$2"; shift 2 ;;
    --expect-head) WANT_HEAD="$2"; shift 2 ;;
    --h1-repeats) REPEATS="$2"; shift 2 ;;
    --resume) RESUME=1; shift ;;
    *) sed -n 2,24p "$0"; exit 2 ;;
  esac
done
if [ -z "$OUT" ] || [ -z "$CLONE" ]; then sed -n 2,24p "$0"; exit 2; fi
case "$REPEATS" in ''|*[!0-9]*|0) echo "--h1-repeats needs a positive integer"; exit 2 ;; esac
HEAD=$(git rev-parse HEAD)
if [ "$RESUME" = 1 ]; then
  [ -f "$OUT/identity.txt" ] && grep -qx "candidate $HEAD" "$OUT/identity.txt" || { echo "--resume: $OUT holds no run of $HEAD"; exit 2; }
  rm -f "$OUT/SHA256SUMS"
  SEGMENT=$(( $(grep -c '^# segment' "$OUT/summary.tsv") + 1 ))
elif [ -e "$OUT" ] && [ -n "$(ls -A "$OUT" 2>/dev/null)" ]; then echo "$OUT exists and is not empty"; exit 2
else SEGMENT=1; fi
mkdir -p "$OUT" && OUT=$(cd "$OUT" && pwd)
[ -d "$CLONE" ] && CLONE=$(cd "$CLONE" && pwd) || { echo "--floatspec $CLONE: not a directory"; exit 2; }
export PATH="$HOME/.elan/bin:$PATH"
PY=(python3 -I)
WT="$REPO/target/ext001f-worktrees"
V=verification/rlt-ext-001f
fail=0; n=0
[ "$SEGMENT" = 1 ] && : > "$OUT/summary.tsv"
echo "# segment $SEGMENT started $(date -u +%Y-%m-%dT%H:%M:%SZ) head $HEAD" >> "$OUT/summary.tsv"
ALWAYS="source and parent identity|mandatory Python dependency preflight|mandatory toolchain preflight"
gate() {
  local name="$1"; shift; n=$((n + 1))
  local log; log=$(printf '%s/%02d-%s.log' "$OUT" "$n" "$(echo "$name" | tr -c 'A-Za-z0-9._-' '-' | cut -c1-60)")
  printf '== %02d %-60s ' "$n" "$name"
  if [ "$SEGMENT" -gt 1 ] && ! echo "$name" | grep -qE "^($ALWAYS)" \
     && grep -qxF "$(printf '%02d\t%s\tPASS' "$n" "$name")" "$OUT/summary.tsv" && [ -f "$log" ]; then
    echo "PASS (earlier segment)"; return
  fi
  if "$@" >"$log" 2>&1; then echo PASS; printf '%02d\t%s\tPASS\n' "$n" "$name" >> "$OUT/summary.tsv"
  else echo FAIL; tail -20 "$log"; fail=1; printf '%02d\t%s\tFAIL\n' "$n" "$name" >> "$OUT/summary.tsv"; fi
}
abort_if_failed() { if [ "$fail" != 0 ]; then echo "RESULT FAILED (stopped after a mandatory preflight failed)"; finish; exit 1; fi; }
finish() {
  (cd "$OUT" && find . -type f ! -name SHA256SUMS -printf '%P\n' | LC_ALL=C sort | xargs -d '\n' sha256sum > SHA256SUMS)
  if (cd "$OUT" && sha256sum -c --quiet SHA256SUMS); then echo "evidence manifest: $(sha256sum "$OUT/SHA256SUMS" | cut -c1-64) ($(wc -l < "$OUT/SHA256SUMS") files) verified"
  else echo "evidence manifest: FAILED verification"; fail=1; fi
}

echo "candidate $HEAD (segment $SEGMENT)"
[ "$SEGMENT" -gt 1 ] || {
  echo "candidate $HEAD"
  echo "branch $(git rev-parse --abbrev-ref HEAD)"
  echo "native-baseline $NATIVE"
  echo "ext001-candidate $EXT001"
  echo "parent $PARENT"
  echo "floatspec-clone-origin $(git -C "$CLONE" config --get remote.origin.url 2>/dev/null)"
  echo "h1-repeats $REPEATS"
  echo "uname $(uname -srm)"
} > "$OUT/identity.txt"

# ---------------------------------------------------------------------------
# Identity and preflight (mandatory: the run stops when one fails).
identity() {
  set -e
  if [ -n "$WANT_HEAD" ]; then test "$HEAD" = "$WANT_HEAD" || { echo "HEAD $HEAD, expected $WANT_HEAD"; exit 1; }; fi
  for c in $NATIVE $EXT001 $PARENT; do git cat-file -e "$c^{commit}" || { echo "commit $c absent"; exit 1; }; done
  git merge-base --is-ancestor $PARENT HEAD || { echo "$PARENT is not an ancestor of HEAD"; exit 1; }
  git merge-base --is-ancestor $NATIVE $PARENT || { echo "$NATIVE is not an ancestor of $PARENT"; exit 1; }
  first=$(git rev-list --reverse --ancestry-path $PARENT..HEAD | head -1)
  test -n "$first" || { echo "HEAD adds no commit to $PARENT"; exit 1; }
  test "$(git rev-parse "$first^")" = $PARENT || { echo "first EXT-001F commit $first does not have parent $PARENT"; exit 1; }
  # Linear history from the parent: no merges.
  test -z "$(git rev-list --merges $PARENT..HEAD)" || { echo "merge commits after $PARENT"; exit 1; }
  test -z "$(git status --porcelain --untracked-files=no)" || { echo "tracked files differ from HEAD"; git status --porcelain --untracked-files=no; exit 1; }
  echo "HEAD $HEAD; parent chain: $(git rev-list --reverse $PARENT..HEAD | tr '\n' ' ')"
}
gate "source and parent identity" identity
gate "mandatory Python dependency preflight" "${PY[@]}" scripts/verify-deps.py --record "$OUT/deps.txt"
toolchain() {
  set -e
  # Lean as the native Lean tests run it: from lean/, whose lean-toolchain
  # selects the elan toolchain.
  grep -qF "v$LEAN_WANT" lean/lean-toolchain || { echo "lean/lean-toolchain does not name $LEAN_WANT"; exit 1; }
  (cd lean && lean --version) | tee /dev/stderr | grep -qF "version $LEAN_WANT" || { echo "lean $LEAN_WANT required"; exit 1; }
  (cd lean && lake --version)
  want=$(sed -n 's/^channel = "\(.*\)"/\1/p' rust-toolchain.toml)
  rustc --version | tee /dev/stderr | grep -qF "rustc $want" || { echo "rustc $want required"; exit 1; }
  cargo --version; git --version; sha256sum --version | head -1
  git -C "$CLONE" cat-file -e 1511f2b5ef3e5354533ca2691c55802df9e70433^{commit}
  git -C "$CLONE" cat-file -e 3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c^{commit}
}
gate "mandatory toolchain preflight (Lean $LEAN_WANT, Rust, FloatSpec clone)" toolchain
abort_if_failed

# ---------------------------------------------------------------------------
# Build and regression.
gate "cargo fmt --check" cargo fmt --all -- --check
gate "cargo clippy -D warnings" cargo clippy --release --locked --all-targets -q -- -D warnings
gate "cargo build --release --locked" cargo build --release --locked -q
# The full regression runs as one gate per cargo test target (each binary
# with libtest's default parallel threads, as `cargo test` runs them), so an
# interrupted run resumes per target; a totals gate then requires every
# target of the workspace, 29 result lines and no failure.
mkdir -p "$OUT/regression"
regress() {  # regress NAME CARGO-TEST-ARGS...
  local name=$1; shift
  cargo test --release --locked --no-fail-fast "$@" > "$OUT/regression/$name.out" 2>&1
  local code=$?
  grep -E '^test result:' "$OUT/regression/$name.out"
  echo "exit $code"
  return $code
}
gate "regression: unit tests (cli lib and bin, kernel, syntax)" regress units --workspace --lib --bins
gate "regression: doc tests" regress doc --workspace --doc
for t in $(git ls-tree --name-only HEAD cli/tests/ | grep '\.rs$' | xargs -n1 basename | sed 's/\.rs$//'); do
  gate "regression: cli/tests/$t.rs" regress "test-$t" -p rlt --test "$t"
done
totals() {
  set -e
  want=$(git ls-tree --name-only HEAD cli/tests/ | grep -c '\.rs$')
  have=$(ls "$OUT/regression" | grep -c '^test-.*\.out$')
  test "$have" = "$want" || { echo "$have test targets run; $want in cli/tests"; exit 1; }
  cat "$OUT"/regression/*.out > "$OUT/full-regression.out"
  r=$(grep -cE '^test result:' "$OUT/full-regression.out")
  p=$(grep -E '^test result:' "$OUT/full-regression.out" | awk '{s+=$4} END {print s+0}')
  f=$(grep -E '^test result:' "$OUT/full-regression.out" | awk '{s+=$6} END {print s+0}')
  bad=$(grep -E '^test result:' "$OUT/full-regression.out" | grep -vc '^test result: ok\.' || true)
  echo "$want test targets + units + doc tests; $r result lines; $p passed; $f failed; $bad result line(s) not ok"
  test "$r" = 29 && test "$f" = 0 && test "$bad" = 0 && test "$p" -gt 0
}
gate "full regression totals (every target, 29 result lines, 0 failed)" totals
h1() {
  cargo test --release --locked --test def001a_h1 --no-run -q || exit 1
  bad=0
  for i in $(seq 1 "$REPEATS"); do
    # Two test processes on one checkout, each with 8 test threads.
    cargo test --release --locked -q --test def001a_h1 -- --test-threads=8 > "$OUT/h1-$i-a.out" 2>&1 & a=$!
    cargo test --release --locked -q --test def001a_h1 -- --test-threads=8 > "$OUT/h1-$i-b.out" 2>&1 & b=$!
    wait $a; ca=$?; wait $b; cb=$?
    echo "round $i: exits $ca $cb"
    [ $ca = 0 ] && [ $cb = 0 ] || bad=$((bad + 1))
  done
  echo "$bad of $REPEATS rounds failed"
  test $bad = 0
}
gate "repeated parallel H1 regression ($REPEATS rounds x 2 processes)" h1
gate "external tests (controls, 001C findings, F04/F05)" cargo test --release --locked -q --test external

# ---------------------------------------------------------------------------
# Probes: historical (EXT-001D runner, unchanged expectations) and new.
mkwt() {  # mkwt NAME COMMIT: a fresh detached worktree, built
  local d="$WT/$1"
  git worktree remove --force "$d" >/dev/null 2>&1 || rm -rf "$d"
  git worktree add --detach "$d" "$2" >/dev/null && (cd "$d" && cargo build --release --locked -q)
}
gate "worktree 5b6495fa (original candidate), built" mkwt orig $EXT001
gate "worktree e61e62eb (EXT-001D candidate), built" mkwt ext001d $PARENT
gate "historical: EXT-001D runner on 5b6495fa = expect-5b6495fa.tsv" \
  "${PY[@]}" "$WT/ext001d/scripts/ext-probes.py" --repo "$WT/orig" --rlt "$WT/orig/target/release/rlt" \
  --floatspec "$CLONE" --expect "$WT/ext001d/verification/rlt-ext-001d/expect-5b6495fa.tsv" --transcript "$OUT/probes-hist-5b6495fa.tsv"
gate "historical: EXT-001D runner on e61e62eb = expect-rlt-ext-001d.tsv" \
  "${PY[@]}" "$WT/ext001d/scripts/ext-probes.py" --repo "$WT/ext001d" --rlt "$WT/ext001d/target/release/rlt" \
  --floatspec "$CLONE" --expect "$WT/ext001d/verification/rlt-ext-001d/expect-rlt-ext-001d.tsv" --transcript "$OUT/probes-hist-e61e62eb.tsv"
gate "F04/F05 before repair: runner on e61e62eb = expect-e61e62eb.tsv" \
  "${PY[@]}" scripts/ext-probes.py --repo "$WT/ext001d" --rlt "$WT/ext001d/target/release/rlt" \
  --floatspec "$CLONE" --expect $V/expect-e61e62eb.tsv --transcript "$OUT/probes-e61e62eb.tsv"
gate "candidate: 21 hardened + 6 F04/F05 probes = expect-rlt-ext-001f.tsv" \
  "${PY[@]}" scripts/ext-probes.py --repo . --rlt target/release/rlt \
  --floatspec "$CLONE" --expect $V/expect-rlt-ext-001f.tsv --transcript "$OUT/probes-candidate.tsv"
gate "check-external.py --git (remote, ancestry, blobs)" "${PY[@]}" scripts/check-external.py --git "$CLONE"
gate "F01: absent/incompatible dependencies; M2b discrepancy reproduced" \
  "${PY[@]}" scripts/test-verify-deps.py --historical "$WT/ext001d" "$WT/orig" "$CLONE"
for r in external/records/*.yaml; do
  gate "rlt external validate $(basename "$r")" target/release/rlt external validate "$r"
done
gate "rlt external list" target/release/rlt external list

# ---------------------------------------------------------------------------
# Mutation checks.
gate "F03: mutation classifier self-test (fabricated/contradictory results)" "${PY[@]}" scripts/ext-mutants.py --self-test
gate "mutation run: 15 original + 6 new mutants, restoration, post-run regression" \
  "${PY[@]}" scripts/ext-mutants.py --transcript "$OUT/mutants.tsv"

# ---------------------------------------------------------------------------
# Preservation.
gate "EXT-001C evidence SHA256SUMS" bash -c 'cd verification/rlt-ext-001c && sha256sum -c --quiet SHA256SUMS'
historical() {
  set -e
  # Historical evidence and documents are byte-identical to the parent.
  git diff --quiet $PARENT HEAD -- verification/rlt-ext-001c verification/rlt-ext-001d \
    docs/RLT-EXT-001-REPORT.md docs/RLT-EXT-001-REPORT-CORRIGENDUM.md docs/RLT-EXT-001A-ASSESSMENT.md \
    docs/RLT-EXT-001B-SPEC.md docs/RLT-EXT-001D-SPEC.md docs/RLT-EXT-001D-REPORT.md \
    scripts/verify-ext-001.sh scripts/verify-ext-001d.sh scripts/compare-ext-001d.sh scripts/compare-outputs.py \
    external/schema external/evidence
  echo "historical evidence, documents and schemas identical to ${PARENT:0:8}"
}
gate "historical evidence preservation" historical
preserve() {
  "${PY[@]}" - "$1" $V/authorized-changes.tsv <<'PY'
import fnmatch, subprocess, sys
base, table = sys.argv[1], sys.argv[2]
rules = [l.rstrip("\n").split("\t") for l in open(table) if l.strip() and not l.startswith("#")]
rules = [(s, g) for b, s, g in rules if b == base]
if not rules:
    print(f"no rules for {base}"); sys.exit(1)
out = subprocess.run(["git", "diff", "--name-status", "--no-renames", base, "HEAD"],
                     capture_output=True, text=True, check=True).stdout
bad = 0
for line in out.splitlines():
    st, path = line.split("\t", 1)
    ok = any(st[0] in s and fnmatch.fnmatchcase(path, g) for s, g in rules)
    print(f"{'ok' if ok else 'UNAUTHORIZED'} {st} {path}")
    bad += not ok
print(f"{len(out.splitlines())} change(s) relative to {base[:8]}; {bad} unauthorized")
sys.exit(1 if bad else 0)
PY
}
gate "authorized changes vs native baseline ${NATIVE:0:8}" preserve $NATIVE
gate "authorized changes vs EXT-001D ${PARENT:0:8}" preserve $PARENT
for p in kernel syntax spec certificates; do
  gate "tree id of $p equals ${NATIVE:0:8}" test "$(git rev-parse "$NATIVE:$p")" = "$(git rev-parse "HEAD:$p")"
done
gate "compare-outputs self-test" "${PY[@]}" scripts/compare-outputs.py --self-test
gate "strict native comparison ${NATIVE:0:8}..HEAD (inventory and commands)" \
  scripts/compare-ext-001d.sh $NATIVE HEAD "$OUT/compare" cli/src/lib.rs cli/src/main.rs cli/tests/def001a_h1.rs
coverage() {
  set -e
  s="$OUT/compare/summary.tsv"; test -s "$s"
  cat "$s"
  "${PY[@]}" - "$OUT/compare" "$REPO/target/compare-worktrees" <<'PY'
import hashlib, re, sys
log = open(f"{sys.argv[1]}/compare.log").read()
inv = re.search(r"(\d+) files identical \((\d+) generated\)", log)
cmd = re.search(r"(\d+) planned, (\d+) completed, (\d+) identical, (\d+) differ, (\d+) incomplete", log)
print("inventory", inv and inv.groups(), "commands", cmd and cmd.groups())
ok = bool(inv and cmd)
if ok:
    files, gen = map(int, inv.groups())
    planned, done, same, differ, incomplete = map(int, cmd.groups())
    # compare-outputs.py prints "N files identical" for the N compared
    # paths, the --allow-diff paths included. Count those separately.
    allowed = ["cli/src/lib.rs", "cli/src/main.rs", "cli/tests/def001a_h1.rs"]
    h = lambda side, p: hashlib.sha256(open(f"{sys.argv[2]}/{side}/{p}", "rb").read()).hexdigest()
    adiff = [p for p in allowed if h("base", p) != h("cand", p)]
    print(f"{files} baseline paths compared ({gen} generated): {files - len(adiff)} byte-identical, "
          f"{len(adiff)} allowed to differ and differing ({' '.join(adiff)}), 0 differing outside --allow-diff")
    # EXT-001D/E: 3651 paths (2159 generated), lib.rs and main.rs differing;
    # EXT-001F adds cli/tests/def001a_h1.rs. Commands: 3479, none incomplete.
    ok = (files, gen) == (3651, 2159) and sorted(adiff) == sorted(allowed) \
        and planned == done == same == 3479 and differ == incomplete == 0
print("coverage as accounted" if ok else "COVERAGE DIFFERS FROM THE ACCOUNTED INVENTORY")
sys.exit(0 if ok else 1)
PY
}
gate "comparison coverage: 3651 paths (3648 identical + 3 allowed), 3479 commands" coverage

for d in orig ext001d; do git worktree remove --force "$WT/$d" >/dev/null 2>&1; done
git worktree prune
finish
[ "$fail" = 0 ] && echo "RESULT all EXT-001F gates hold" || echo "RESULT FAILED"
exit "$fail"
