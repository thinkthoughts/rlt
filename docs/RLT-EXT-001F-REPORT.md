# RLT-EXT-001F — Verification Infrastructure Hardening: Report

**Status.** Corrective development delivered for independent verification (EXT-001G), 2026-12-07. Research acceptance **PENDING**; both FloatSpec pilot records stay `pending`. Branch `rlt-ext-001f` only: no PR, no merge. Independence is asserted, never authenticated. The external registry extends nothing of the native kernel's mathematical authority.

**Documents.** Specification `docs/RLT-EXT-001F-SPEC.md` (F01–F06, gates, residual limitations, VPS replay). Evidence intake `verification/rlt-ext-001f/EVIDENCE-INTAKE.md` (import PENDING). Historical inputs unchanged: `docs/RLT-EXT-001*.md`, `verification/rlt-ext-001c/`, `verification/rlt-ext-001d/`.

## 1. Commits

| Commit | Content |
|---|---|
| `e61e62ebc3c89116797198da8849307bc71eeff6` | parent: EXT-001D candidate |
| `663d001f482c514adbc59e03e5152b93cea557be` | F01–F05: dependencies, H1 isolation, mutation runner, trust root, tool requirements, probes, tests |
| `18515733c6a615f68cef6bf2c4549ea47c965811` | specification, intake procedure, H1 loop data |
| `bd2291ea5ea9badea5249b2040d848e0714ea972` | runner: Lean preflight from `lean/` |
| `ab1c6e973cc3c5a0dfd4774b64768cddb74b1d00` | runner: `--resume` |
| `e53562e7068cc1ff55a7f4303c0358f6a5b91257` | runner: one regression gate per target — **the commit verified in §5** |
| **candidate** | the commit adding this report and the run evidence under `verification/rlt-ext-001f/runs/` (`git log -1 rlt-ext-001f`). Its parent is `e53562e7`, and it adds only `docs/RLT-EXT-001F-REPORT.md` and files under `verification/rlt-ext-001f/` |

Source, tests, records, registry and scripts are identical between `e53562e7` and the candidate. §8 states how the candidate itself was verified.

## 2. Changed files

Relative to `e61e62eb`: 22 entries in `e53562e7` (plus this report and run evidence in the candidate); all authorized by `verification/rlt-ext-001f/authorized-changes.tsv`.

| Status | Path |
|---|---|
| M | `cli/src/external.rs`, `cli/tests/external.rs`, `cli/tests/def001a_h1.rs` |
| M | `external/registry.yaml`, `external/README.md`, `external/records/floatspec-rlt-fp-001c.yaml`, `external/records/floatspec-rlt-fp-001d.yaml` |
| M | `scripts/check-external.py`, `scripts/ext-probes.py`, `scripts/ext-mutants.py` |
| A | `scripts/verify-deps.py`, `scripts/test-verify-deps.py`, `scripts/verify-ext-001f.sh` |
| A | `docs/RLT-EXT-001F-SPEC.md`, `docs/RLT-EXT-001F-REPORT.md` |
| A | `verification/rlt-ext-001f/` |

Relative to the native baseline `58f1d40`: the EXT-001/001D entries plus `M cli/tests/def001a_h1.rs` (test infrastructure only) and the additions above. Tree ids of `kernel`, `syntax`, `spec`, `certificates` equal `58f1d40`'s.

`external/registry.yaml` SHA-256: `a2144c9eeadb06268cb7bd9e47bb0f34c6d6878be8af63857bfb2583b5b69c4d` (= `PINNED_EXTERNAL_REGISTRY_SHA`).

## 3. Findings and repairs

| ID | Finding | Evidence before repair | Repair | Evidence after |
|---|---|---|---|---|
| F01 | The original validator skipped schema validation without `jsonschema`; the hardened cross-check still had an `except ImportError: pass` | `test-verify-deps.py --historical`: EXT-001D runner on `5b6495fa`, unchanged expectations, without jsonschema → exactly M2b differs (Python 0, expected 1) | pinned hash-checked spec; preflight; mandatory, behaviour-checked imports | 13 of 13 dependency cases; pinned environment reproduces `expect-5b6495fa.tsv` |
| F02 | Shared H1 scratch files rewritten by parallel tests | workspace loop on `e61e62eb`: **2 of 40** runs failed, one in `h1_audit_reproductions` at `def001a_h1.rs:189`, as on the VPS (`h1-loop-e61e62eb.tsv`) | per-set `target/def001a-h1/<pid>-<n>/` | 70 of 70 loop runs (`h1-loop-663d001.tsv`); 10 of 10 two-process rounds (§5); isolation test; mutant `F02-shared-scratch` KILLED |
| F03 | Mutation runner restored only at the end, edited the checkout in place, and inferred kills from names | — | worktree, per-mutant identity and restoration hashes, five classes, classifier self-test, post-run regression | 21 of 21 KILLED; 24 classifier cases |
| F04 | Fabricated transcript + asserted or self-issued review promoted `research_acceptance` to `accepted` | probes F04a, F04b on `e61e62eb`: **CONSISTENT/0/0** (and EXT-001D's own `p9` asserted it) | registry `trust_root: none`; `accepted` refused as a status | UNSUPPORTED/1/1, Rust and Python; `f04a`–`f04e` |
| F05 | A gate could reach `reproduced` without declaring its tools; recorded availability stood for observed | probes F05a–F05c on `e61e62eb`: **CONSISTENT/0/0** | level-scoped requirements; transcript-reported tools at `reproduced` | UNSUPPORTED/1/1; `f05a`–`f05g` |
| F06 | EXT-001E evidence lives on the VPS | — | intake specification | import **PENDING** |

Additional findings (reported, not repaired unless stated):
- **AF1.** Every other test scratch helper uses fixed names under `target/`: safe within one `cargo test` process, shared between two concurrent processes on one checkout (spec F02, R8).
- **AF2.** No other within-process shared mutable path between `#[test]` functions was found (scanner plus manual review).
- **AF3.** The EXT-001D probe runner turned expected `n/a` rows into `-` under `--no-git`, so every `n/a` probe "differed" (seen when the historical original-candidate probes ran with `--no-git`). The EXT-001F runner keeps `n/a`; the historical runner is unchanged and the EXT-001F gates run it with `--floatspec`.
- **AF4.** `scripts/compare-outputs.py` prints "N files identical" for all compared paths, the `--allow-diff` paths included. In EXT-001D's comparison 2 of the 3,651 (`cli/src/lib.rs`, `cli/src/main.rs`) differ as allowed, so 3,649 were byte-identical. The EXT-001F coverage gate counts the allowed paths separately (R11).
- **AF5.** Pilot-record test `p9` and `h2b` changed with the repairs they exercise (stated in each test). No historical expectation file changed; `expect-rlt-ext-001f.tsv` records the one EXT-001D probe whose result changes (B3r) and why.

## 4. Claims the registry can and cannot make (F04)

Evidence consistency: **established** for both pilots within the checks. Reported execution: **reported**. Independently reproduced execution: **transcript-consistent at most** (R1). Asserted operator identity: **asserted**. Authenticated identity: **outside scope**. Research acceptance: **reported observation** (trust root `none`); both pilots `pending`. Upstream maintainer disposition: **reported observation**. Native kernel authority: **outside the registry**. Physical correspondence: **never established**.

## 5. Verification of `e53562e7` (workspace)

`scripts/verify-ext-001f.sh --out … --floatspec …`, Anthropic cloud workspace, 2 CPUs, CPython 3.13.18 with the pinned packages, Lean 4.34.0-rc2 (`6a10ac8c`), Rust 1.97.0. Run in one segment (no `--resume`). Evidence: `verification/rlt-ext-001f/runs/e53562e7/` (every gate log, `summary.tsv`, `deps.txt`, probe and mutation transcripts, regression outputs, comparison log and summary) with `SHA256SUMS`.

**57 of 57 gates PASS**, `RESULT all EXT-001F gates hold`, exit 0. Evidence manifest `SHA256SUMS` SHA-256 `9720f118c8aed23d895406744bc44f51952efac498bf6fb678cdd423420d9c69` (112 files), verified. `console.txt` (the runner's terminal output) sits beside it, outside the manifest.

| Gates | Result |
|---|---|
| 1–3 identity, Python preflight (`deps.txt`), toolchain preflight | PASS |
| 4–6 fmt, clippy `-D warnings`, locked release build | PASS |
| 7–31 regression per target and totals | PASS: 29 result lines, 506 passed, 0 failed |
| 32 repeated parallel H1 | PASS: 10 rounds, 0 failed |
| 33 external tests | PASS: 91 passed |
| 34–44 worktrees, probes, `--git` cross-check, F01 tests, validate, list | PASS |
| 45–46 classifier self-test, mutation run | PASS |
| 47–54 EXT-001C sums, historical preservation, authorized changes (75 vs `58f1d40`, 22 vs `e61e62eb`, 0 unauthorized), four tree ids | PASS |
| 55–57 comparator self-test, native comparison, coverage | PASS |

### 5.1 Probes

| Run | Runner | Expectations | Result |
|---|---|---|---|
| original `5b6495fa` (binary `8acdfb1a…`, as EXT-001D) | EXT-001D (historical) | `verification/rlt-ext-001d/expect-5b6495fa.tsv` | 21 of 21 as expected |
| EXT-001D `e61e62eb` (binary `4da7157d…`, as EXT-001D) | EXT-001D (historical) | `verification/rlt-ext-001d/expect-rlt-ext-001d.tsv` | 21 of 21 as expected |
| EXT-001D `e61e62eb` | EXT-001F | `expect-e61e62eb.tsv` | 27 of 27 as expected: every F04/F05 defect reproduces |
| candidate | EXT-001F | `expect-rlt-ext-001f.tsv` | 27 of 27 as expected |

### 5.2 Mutation run

21 of 21 KILLED (15 EXT-001D mutants, `F04-trust-root-unchecked`, `F04-registry-trust-root-unparsed`, `F05-level-scope-ignored`, `F05-transcript-tools-unchecked`, `F05-duplicate-tool-line`, `F02-shared-scratch`); 0 SURVIVED, 0 BUILD_ERROR, 0 EXECUTION_ERROR, 0 RESTORE_ERROR. Every mutant's before and restored SHA-256 equals its HEAD identity (`external.rs` `fa06c97a…`, `def001a_h1.rs` `12baac58…`); worktree clean afterwards; checkout untouched; unmutated `external` (91 passed) and `def001a_h1` (5 passed) rebuilt and rerun. Transcript: `runs/e53562e7/mutants.tsv`.

### 5.3 Regression

29 result lines, **506 passed, 0 failed** (EXT-001D: 493; +12 external F04/F05 tests, +1 H1 isolation test), Lean tests included. External: 91 passed. H1: 10 rounds × 2 concurrent processes × 8 threads, 20 of 20 process runs passed.

### 5.4 Native comparison

`scripts/compare-ext-001d.sh 58f1d40 HEAD OUT cli/src/lib.rs cli/src/main.rs cli/tests/def001a_h1.rs` (clean worktrees; each tree's own binary materializes rlt006 630, rlt007s1 44, rlt007s4 1485 generated certificates, 0 differing from their manifests):

| Measure | Result |
|---|---|
| compared paths | 3,651 (2,159 generated), as EXT-001D/E |
| byte-identical | 3,648 |
| allowed to differ, differing | 3: `cli/src/lib.rs`, `cli/src/main.rs` (EXT-001), `cli/tests/def001a_h1.rs` (F02) |
| differing outside `--allow-diff` | 0 |
| commands | 3,479 planned, 3,479 completed, 3,479 identical (raw stdout, stderr, exit status), 0 differ, 0 incomplete |

This is workspace evidence from the authoring session, so it carries no independence.

## 6. Earlier and interrupted runs (preserved)

| Run | Commit | Outcome | Evidence |
|---|---|---|---|
| 1 | `18515733` | stopped at gate 3: `lean --version` at the repository root found no elan default toolchain (repaired in `bd2291ea`); the process ended before writing its result, so the directory has no manifest | `runs/18515733-stopped/` |
| 2 | `bd2291ea` | gates 1–9 PASS (full regression 506/0 in one gate), then cut off by a workspace restart | `runs/bd2291ea-interrupted/` (console and summary) |
| 3 | `ab1c6e97` | cut off by a workspace restart during the full regression (gate 7) | `runs/ab1c6e97-interrupted/` (console and summary) |
| 4 | `e53562e7` | complete (§5) | `runs/e53562e7/` |

The restarts motivated `--resume` and the per-target regression gates. Run 4 needed no resumption.

## 7. Tests executed versus proposed

Executed in this workspace: everything in §5 and §6, the H1 loops, and the dependency tests. Proposed, not executed here: the EXT-001E archive import (F06, needs the archive); the EXT-001G independent replay on a VPS; any trust-root mechanism (F04: specified as out of scope).

## 8. Verification of the delivered candidate

The runner checks that tracked files equal HEAD, so the report and evidence this commit adds cannot be verified by a run recorded inside the same commit. Every input the gates exercise (source, tests, records, registry, scripts, expectations, inventory) is byte-identical between `e53562e7` and the candidate, whose diff adds only this file and `verification/rlt-ext-001f/runs/`. A run of the runner on the exact candidate commit is reported outside the tree, alongside the delivery; EXT-001G is to run it independently with `--expect-head`.

## 9. Reproduction

`docs/RLT-EXT-001F-SPEC.md` "Independent VPS replay (EXT-001G)". In short: pinned Python environment from `verification/rlt-ext-001f/requirements-verify.txt`, Lean 4.34.0-rc2, a FloatSpec clone with both pilot commits, then

```sh
scripts/verify-ext-001f.sh --out ~/rlt-evidence/ext-001g --floatspec /tmp/FloatSpec --expect-head CANDIDATE
```
