#!/usr/bin/env bash
# RLT-FP-001C replay: build prerequisites, compile the research module,
# regenerate statement/axiom/hash evidence, enforce the axiom policy, and
# compare the regenerated evidence with the committed reference.
#
# Usage (from anywhere):
#   research/rlt-fp-001c/replay.sh                       # full replay
#   research/rlt-fp-001c/replay.sh --no-upstream-build   # FloatSpec already built
#   research/rlt-fp-001c/replay.sh --bless               # create reference/ (refuses to overwrite)
#
# Layout:
#   reference/        committed baseline (read-only during replay)
#   .build/evidence/  regenerated evidence (gitignored, rewritten each run)
# A replay writes only to .build/.  --bless writes reference/ only when none
# of its evidence files exist; to re-baseline, remove them deliberately
# (git rm) and review the new baseline's diff before committing.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="$HERE/.build"
GEN="$OUT/evidence"
REF="$HERE/reference"
UPSTREAM_BASE=158263e983ec3925e02b10f5b312498bf414e0f1
ALLOWED_AXIOMS="propext Classical.choice Quot.sound"
SOURCES="RLTFP001C/Subtraction.lean Audit.lean Statements.lean replay.sh expected_declarations.txt"
COMPARED="statements.txt axioms.txt source.sha256 pins.sha256"

UPSTREAM_BUILD=1; BLESS=0
for a in "$@"; do
  case "$a" in
    --no-upstream-build) UPSTREAM_BUILD=0 ;;
    --bless) BLESS=1 ;;
    *) echo "unknown option: $a"; exit 2 ;;
  esac
done

cd "$ROOT"
rm -rf "$GEN"; mkdir -p "$OUT/RLTFP001C" "$GEN"
step() { printf '\n== %s\n' "$*"; }
fail() { echo "$*"; exit 1; }

step "R0 toolchain and dependency manifest"
cat lean-toolchain
lean --version
sha256sum lean-toolchain lake-manifest.json lakefile.lean | tee "$GEN/pins.sha256"

step "R1 upstream files unchanged relative to $UPSTREAM_BASE (research/ excluded)"
IS_GIT=0
if git rev-parse --git-dir >/dev/null 2>&1; then
  IS_GIT=1
  git diff --exit-code --stat "$UPSTREAM_BASE" -- . ':(exclude)research' \
    || fail "R1 FAIL: tracked upstream files differ"
  untracked=$(git status --porcelain --untracked-files=all -- . ':(exclude)research' ':(exclude).lake' | grep '^??' || true)
  [ -z "$untracked" ] || fail "R1 FAIL: untracked upstream files: $untracked"
  echo "R1 PASS"
else
  echo "R1 SKIPPED: not a git checkout"
fi

step "R2 source hygiene gate"
if grep -nE '\b(sorry|admit|axiom|native_decide|implemented_by|extern|unsafe|ofReduceBool)\b' \
     "$HERE/RLTFP001C/Subtraction.lean" "$HERE/Audit.lean" "$HERE/Statements.lean"; then
  fail "R2 FAIL"
fi
echo "R2 PASS"

if [ "$UPSTREAM_BUILD" = 1 ]; then
  step "R3 build upstream prerequisites (reuses cached artifacts)"
  lake build FloatSpec.src.Prop.Sterbenz FloatSpec.src.Prop.Relative 2>&1 | tail -1
fi

step "R4 compile research module (warnings are errors)"
lake env lean -DwarningAsError=true --root="$HERE" \
  -o "$OUT/RLTFP001C/Subtraction.olean" -i "$OUT/RLTFP001C/Subtraction.ilean" \
  "$HERE/RLTFP001C/Subtraction.lean"
echo "R4 PASS"

run_with_module() {  # run lean on a file that imports RLTFP001C.Subtraction
  lake env bash -c 'LEAN_PATH="$LEAN_PATH:'"$OUT"'" lean -DwarningAsError=true "$0"' "$1"
}

step "R5 elaborated statement record"
run_with_module "$HERE/Statements.lean" > "$GEN/statements.txt"
echo "R5 written: .build/evidence/statements.txt"

step "R6 axiom audit and policy gate (exact declaration set)"
run_with_module "$HERE/Audit.lean" > "$GEN/axioms.txt"
python3 - "$GEN/axioms.txt" "$HERE/expected_declarations.txt" "$ALLOWED_AXIOMS" <<'PY'
import re, sys
from collections import Counter
text = open(sys.argv[1]).read()
expected = [l.strip() for l in open(sys.argv[2]) if l.strip() and not l.startswith("#")]
allowed = set(sys.argv[3].split())
errors = []
dup_exp = sorted(n for n, c in Counter(expected).items() if c > 1)
if dup_exp:
    errors.append(f"duplicate names in expected_declarations.txt: {dup_exp}")
pat = r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)"
reports = re.findall(pat, text, re.S)
raw = len(re.findall(r"^'[^']+' (?:depends on axioms|does not depend on any axioms)", text, re.M))
if raw != len(reports):
    errors.append(f"parsed {len(reports)} of {raw} axiom reports")
names = [n for n, _ in reports]
dup = sorted(n for n, c in Counter(names).items() if c > 1)
if dup:
    errors.append(f"duplicate audit entries: {dup}")
missing = sorted(set(expected) - set(names))
extra = sorted(set(names) - set(expected))
if missing:
    errors.append(f"expected but not audited: {missing}")
if extra:
    errors.append(f"audited but not expected: {extra}")
for name, axs in reports:
    used = {a.strip() for a in axs.replace("\n", " ").split(",") if a.strip()}
    bad = used - allowed
    print(f"{name}: {sorted(used) or 'none'}")
    if bad:
        errors.append(f"{name} uses disallowed axioms {sorted(bad)}")
if errors:
    print("R6 FAIL")
    for e in errors:
        print("  -", e)
    sys.exit(1)
print(f"R6 PASS: {len(names)} declarations, exactly the expected set, "
      f"each within {{{', '.join(sorted(allowed))}}}")
PY

step "R7 source hashes"
( cd "$HERE" && sha256sum $SOURCES ) | tee "$GEN/source.sha256"
( cd "$OUT" && sha256sum RLTFP001C/Subtraction.olean ) > "$GEN/olean.sha256"   # informative only

if [ "$BLESS" = 1 ]; then
  step "BLESS create reference baseline"
  mkdir -p "$REF"
  for f in $COMPARED; do
    [ ! -e "$REF/$f" ] || fail "BLESS REFUSED: reference/$f exists; remove it deliberately to re-baseline"
  done
  for f in $COMPARED; do cp "$GEN/$f" "$REF/$f"; done
  echo "reference/ created; review and commit it. R8 comparison skipped for this run."
  exit 0
fi

step "R8 compare regenerated evidence with committed reference"
for f in $COMPARED; do [ -f "$REF/$f" ] || fail "R8 FAIL: missing reference/$f"; done
if [ "$IS_GIT" = 1 ]; then
  for f in $COMPARED; do
    git ls-files --error-unmatch "$REF/$f" >/dev/null 2>&1 || fail "R8 FAIL: reference/$f is untracked"
  done
  git diff --quiet HEAD -- "$REF" "$HERE/expected_declarations.txt" \
    || fail "R8 FAIL: reference/ or expected_declarations.txt differs from HEAD"
fi
status=0
for f in $COMPARED; do
  if diff -u "$REF/$f" "$GEN/$f"; then echo "R8 match: $f"; else echo "R8 MISMATCH: $f"; status=1; fi
done
[ "$status" = 0 ] || fail "R8 FAIL: regenerated evidence differs from reference/"
echo "R8 PASS"

echo
echo "RLT-FP-001C replay: ALL GATES PASS (acceptance remains PENDING until independent VPS replay and RLT review)"
