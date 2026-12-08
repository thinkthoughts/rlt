# Operator-reported independent VPS comparison: `5b6495fa` against `58f1d40`

**Registered.** 2026-12-06, in RLT-EXT-001D, from the RLT FRO operator's message of 2026-12-06 22:51 (America/Denver).

**Evidence level.** *Reported* by the operator (thinkthoughts), who asserts independence from the authoring sessions. No transcript, summary file or log is pinned here. Operator identity, environment and execution are asserted, unauthenticated. Nothing below was re-observed by this registry.

## Subject

| | |
|---|---|
| Baseline | `58f1d40b3e07fb0e2681e5208da319a1f388a7ce` (`main`) |
| Candidate | `5b6495fa53311bf798fb534a32f8d0295c1b3593` (the RLT-EXT-001 candidate, **not** the RLT-EXT-001D candidate) |
| Where | the operator's VPS |

## Reported results, as stated by the operator

- Both full regression suites passed.
- Both generated proof inventories contain 2,846 files with identical SHA-256 manifests.
- Extended comparisons: 617 compared, 0 differ.
- Proof files: 2,846 compared, 0 differ.
- Final differences: 0.
- Actual comparison process exit: 0.

## Inherited comparison scope

The counts match the scope of the committed scripts `scripts/compare-reports-def001a.sh` (617 extended comparisons) and `scripts/compare-reports.sh` (2,846 proof files plus record commands). That scope is:

1. **Extended part** (`compare-reports-def001a.sh`): stdout+stderr and exit status, combined into one string per command, for the following:
   - `check` of committed `.rlt` outside `tests/`;
   - `prove` of every goal;
   - `discover --verify`;
   - `explain` (text and JSON);
   - `deps` (text and JSON);
   - `deps --verify-lib`;
   - `compose`.
2. **Proof files** (`compare-reports.sh`): **stdout and exit status only** for `check` of every `tests/**/*.rlt`. Stderr is not compared. The file list is the baseline tree's.
3. **Record commands** (`compare-reports.sh`): `validate`, `rp` ×3, `points` ×2, `residues`, `chem` ×2, `written`, `lean`. Stdout and exit only.

## Limitations preserved

- The inventory statement (2,846 files, identical SHA-256 manifests) is the operator's. The committed scripts above do not compute inventories, so how the inventory was taken is not recorded here.
- Stdout and stderr are not separated in the extended part, and stderr is not compared in the proof-file part.
- This compares the EXT-001 candidate. The RLT-EXT-001D candidate changes `cli/src/external.rs` again, so its binary differs. Its comparison is the separate one in `docs/RLT-EXT-001D-REPORT.md` §5.6 (`scripts/compare-ext-001d.sh`), which is workspace evidence.
- No transcript is pinned. Pinning the VPS logs and summary files under this directory, with their SHA-256, would let this be cited as committed rather than reported evidence.

## Earlier comparison, preserved as historical evidence

The RLT-EXT-001 authoring-session comparison of the same two commits is recorded unchanged in:
- `docs/RLT-EXT-001-REPORT.md` §3.4;
- `verification/rlt-ext-001c/compare-remaining.out` (its completion).

Its inputs were unequal. Each worktree's generated trees came from that worktree's own earlier `cargo test` run, not from an independent materialization step in the procedure. The generated-tree statement in that report is corrected by `docs/RLT-EXT-001-REPORT-CORRIGENDUM.md`. That comparison also ran 259 commands in an uncommitted loop, and it was not a registered gate. Both documents stay as they were.

## Effect on status

None. This evidence does not change any record's status, any evidence level of the FloatSpec records, or the acceptance of RLT-EXT-001 or RLT-EXT-001D, which remain **PENDING**.
