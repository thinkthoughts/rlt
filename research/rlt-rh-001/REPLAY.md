# Independent replay

For an operator other than the developer. Scope: the registered statements, axioms, dependencies and 33 controls. Full RLT-RV assurance waits for RV-DEV-017 and RV-DEV-018.

**Needs:** Linux x86_64, 8 GB of memory, about 25 GB of free disk, network access, elan, Rust 1.97.0, Python 3.11 or later, Git. The developer run took 29 minutes after setup.

```sh
git clone https://github.com/thinkthoughts/rlt && cd rlt
git checkout --detach e558a7640abb811b8ea940d86c0dd0340ba32cf3
export RUSTUP_TOOLCHAIN=1.97.0; B=$HOME/rh001; mkdir -p "$B"; C=$PWD/research/rlt-rh-001/companion

# seals: registration, amendment, addenda, statements
(cd research/rlt-rh-001 && sha256sum -c SHA256SUMS)
(cd research/rlt-rh-001/amendment-001 && sha256sum -c SHA256SUMS ADDENDUM-SHA256SUMS)
(cd "$C" && sha256sum -c FROZEN-STATEMENTS.sha256)

# engines, from the accepted pins
git clone https://github.com/thinkthoughts/oxilean "$B/oxilean"
(cd "$B/oxilean" && git checkout --detach fb610ffe3c2b3228f0ce064af50f89efe50ba484 && bash rlt-oxi-001/baseline.sh "$B/oxi" --skip-tests)
git clone https://github.com/thinkthoughts/rlt-rv "$B/rlt-rv"
git -C "$B/rlt-rv" checkout --detach 5b8a95e3541be478cee18e3a52305681daa41641
sh "$B/rlt-rv/backends/nanoda/build.sh" pinned "$B/nanoda"
git -C "$B/rlt-rv" show 6e07ebea516165b0c1a298c616eb5fc35df7f40f:docs/evidence/rv-dev-018/probe/LitSorry.ndjson > "$B/LitSorry.ndjson"

# control M03: the same challenge on the other Mathlib pin
mkdir "$B/m03" && cp "$C"/fixtures/M03/* "$B/m03" && cp -r "$C/Challenge" "$B/m03"
NAMES=$(python3 -c "import json; print(*json.load(open('$C/comparator.json'))['theorem_names'])")
(cd "$B/m03" && lake update && lake exe cache get Mathlib.NumberTheory.LSeries.RiemannZeta && lake build Challenge \
  && lake env "$(lake env printenv LEAN_SYSROOT)/bin/leanexport" Challenge.Statements -- $NAMES > "$B/other-pin.ndjson")

# replay
cd "$C" && lake exe cache get Mathlib.NumberTheory.LSeries.Nonvanishing Mathlib.NumberTheory.LSeries.ZetaZeros
PYTHONDONTWRITEBYTECODE=1 python3 tools/replay.py --role independent --work "$B/work" --out "$B/evidence" \
  --oxilean "$B/oxi/oxilean-verify" --nanoda "$B/nanoda/rlt-oxi-nanoda-perdecl" \
  --m03 "$B/other-pin.ndjson" --rv "$B/rlt-rv" --litsorry "$B/LitSorry.ndjson"
python3 tools/evidence.py check "$B/evidence"
```

**Expected:** `controls 33/33`, `evidence PASS`, `audit PASS`. `oxilean-solution-compare` ends as FAIL and `oxilean-solution-stopped` as BLOCKED; both are expected and explained in the report. Exports should have these digests:

| Export | SHA-256 |
|---|---|
| challenge | `9f1676b8fcf1467422d72c940c502a821dc4e86dc4e31a2068457cfdd11075f1` |
| solution | `54820538cbf2329ec500f0637fb181f942cc96381c24dd49a48ff77e869a25e1` |

**Beyond the replay,** a reviewer should read `Challenge/Statements.lean` against the paper, read `tools/audit.py`, and bring controls of their own. Rerunning the developer's tools reproduces a result; it leaves the tools themselves unexamined. The verdict belongs in a separate file, `ACCEPTANCE.md`, written by the reviewer.
