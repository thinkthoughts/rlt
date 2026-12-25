#!/usr/bin/env bash
# RLT-EXT-001D gate runner. Each gate prints PASS or FAIL; the runner exits 0
# only if every gate holds. It executes nothing named in a record.
#
# usage: scripts/verify-ext-001d.sh [--git FLOATSPEC_CLONE] [--original DIR]
#                                   [--full] [--compare OUT] [--mutants]
#   --git CLONE      FloatSpec clone holding both pilot commits with history
#                    back to the baseline: git blob binding, remote identity,
#                    baseline ancestry; probes run with their --git column
#   --original DIR   a built worktree of 5b6495fa: re-run the probes against
#                    the unrepaired candidate (expect-5b6495fa.tsv)
#   --full           the whole cargo test suite (Lean 4.34.0-rc2 on PATH, or
#                    RLT_ALLOW_NO_LEAN=1)
#   --compare OUT    scripts/compare-ext-001d.sh 58f1d40 HEAD OUT (two clean
#                    worktrees, builds, generated trees, byte comparison)
#   --mutants        scripts/ext-mutants.py (rebuilds once per mutant)
# Needs the two bases locally: git fetch --depth=3 origin rlt-ext-001d main.
set -uo pipefail
cd "$(dirname "$0")/.."
NATIVE=58f1d40b3e07fb0e2681e5208da319a1f388a7ce
EXT001=5b6495fa53311bf798fb534a32f8d0295c1b3593
CLONE=""; ORIG=""; FULL=0; CMP=""; MUT=0
while [ $# -gt 0 ]; do
  case "$1" in
    --git) CLONE=$(cd "$2" && pwd); shift 2 ;;
    --original) ORIG=$(cd "$2" && pwd); shift 2 ;;
    --full) FULL=1; shift ;;
    --compare) CMP="$2"; shift 2 ;;
    --mutants) MUT=1; shift ;;
    *) sed -n 2,20p "$0"; exit 2 ;;
  esac
done
fail=0
gate() { local name="$1"; shift; printf '== %-52s ' "$name"; if out=$("$@" 2>&1); then echo PASS; else echo FAIL; echo "$out" | tail -25; fail=1; fi; }
V=verification/rlt-ext-001d

echo "candidate $(git rev-parse HEAD)"
gate "cargo fmt --check" cargo fmt --all -- --check
gate "cargo clippy -D warnings" cargo clippy --release --all-targets -q -- -D warnings
gate "cargo build --release" cargo build --release -q
gate "external tests (controls, adversarial, 001C findings)" cargo test --release -q --test external
gate "rlt external list exits 0" target/release/rlt external list
for r in external/records/*.yaml; do
  gate "validate $(basename "$r")" target/release/rlt external validate "$r"
done
gate "EXT-001C evidence SHA256SUMS" bash -c 'cd verification/rlt-ext-001c && sha256sum -c --quiet SHA256SUMS'
if [ -n "$CLONE" ]; then
  gate "check-external.py --git (remote, ancestry, blobs)" python3 -I scripts/check-external.py --git "$CLONE"
  gate "probes: hardened candidate" python3 -I scripts/ext-probes.py --repo . --rlt target/release/rlt --floatspec "$CLONE" --expect $V/expect-rlt-ext-001d.tsv
else
  gate "check-external.py" python3 -I scripts/check-external.py
  gate "probes: hardened candidate (no git column)" python3 -I scripts/ext-probes.py --repo . --rlt target/release/rlt --no-git --expect $V/expect-rlt-ext-001d.tsv
fi
if [ -n "$ORIG" ]; then
  if [ -n "$CLONE" ]; then g=(--floatspec "$CLONE"); else g=(--no-git); fi
  gate "probes: original candidate reproduces 001C" python3 -I scripts/ext-probes.py --repo "$ORIG" --rlt "$ORIG/target/release/rlt" "${g[@]}" --expect $V/expect-5b6495fa.tsv
fi
gate "compare-outputs self-test (stdout/stderr/exit/gen)" python3 -I scripts/compare-outputs.py --self-test

# Preservation: every change relative to each base is authorized.
preserve() {
  python3 -I - "$1" $V/authorized-changes.tsv <<'PY'
import fnmatch, subprocess, sys
base, table = sys.argv[1], sys.argv[2]
rules = [l.rstrip("\n").split("\t") for l in open(table) if l.strip() and not l.startswith("#")]
rules = [(s, g) for b, s, g in rules if b == base]
out = subprocess.run(["git", "diff", "--name-status", "--no-renames", base, "HEAD"],
                     capture_output=True, text=True, check=True).stdout
bad = 0
for line in out.splitlines():
    st, path = line.split("\t", 1)
    if not any(st[0] in s and fnmatch.fnmatchcase(path, g) for s, g in rules):
        print(f"UNAUTHORIZED {st} {path}")
        bad += 1
print(f"{len(out.splitlines())} change(s) relative to {base[:8]}; {bad} unauthorized")
sys.exit(1 if bad else 0)
PY
}
for b in $NATIVE $EXT001; do
  if git cat-file -e "$b^{commit}" 2>/dev/null; then
    gate "preservation vs ${b:0:8} (authorized changes only)" preserve "$b"
  else
    echo "== preservation vs ${b:0:8}: FAIL (commit absent; git fetch --depth=3)"; fail=1
  fi
done
for p in kernel syntax spec certificates; do
  gate "tree id of $p equals ${NATIVE:0:8}" test "$(git rev-parse "$NATIVE:$p" 2>/dev/null)" = "$(git rev-parse "HEAD:$p")"
done
[ "$FULL" = 1 ] && gate "cargo test --release --no-fail-fast (full)" cargo test --release --no-fail-fast -q
[ -n "$CMP" ] && gate "output comparison $NATIVE..HEAD" scripts/compare-ext-001d.sh "$NATIVE" HEAD "$CMP" cli/src/lib.rs cli/src/main.rs
[ "$MUT" = 1 ] && gate "mutation check (every mutant killed)" python3 -I scripts/ext-mutants.py
[ "$fail" = 0 ] && echo "RESULT all EXT-001D gates hold" || echo "RESULT FAILED"
exit "$fail"
