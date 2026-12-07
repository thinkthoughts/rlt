# RLT-EXT-001D — External Evidence Boundary Hardening: Report

**Status.** Candidate for independent review, 2026-12-06. Acceptance **PENDING** until independent RLT review and VPS replay. Branch `rlt-ext-001d` only: no PR, no merge. Neither FloatSpec record is promoted: no reproduction status and no upstream status was raised. Two statuses moved down (§4).

**Documents.** Specification: `docs/RLT-EXT-001D-SPEC.md`. Corrigendum: `docs/RLT-EXT-001-REPORT-CORRIGENDUM.md`. Historical inputs, unchanged: RLT-EXT-001A/B documents and `verification/rlt-ext-001c/`.

## 1. Commits

| Commit | Content |
|---|---|
| `5b6495fa53311bf798fb534a32f8d0295c1b3593` | starting candidate (RLT-EXT-001A/B) |
| `b302a995fa5f5f41bc88a566bf8ca90f80a224db` | D1: registered EXT-001C evidence; portable probe runner; expectations and transcript showing every defect reproducing on `5b6495fa` **before** any repair |
| `95e471a589541b96977eea2497f74daa5adb698d` | D2–D5: `rlt-external/2`, registry, repairs, tests, cross-check, comparison and preservation tooling, corrigendum |
| `2221f25847fc11615373a82e063f27a5a8cb2b84` | specification; probe, mutation and self-test transcripts (the commit compared in §5.6) |
| **candidate** | the commit adding this report, the comparison log and summary, and the operator-reported VPS comparison record (`git log -1 rlt-ext-001d`). Its parent is `2221f258`, and it adds only `docs/RLT-EXT-001D-REPORT.md` and files under `verification/rlt-ext-001d/`; no source, test or record changes after the compared commit |

## 2. Changed files

Relative to `5b6495fa`: 30 entries. All are authorized by `verification/rlt-ext-001d/authorized-changes.tsv`.

| Status | Path |
|---|---|
| M | `cli/src/external.rs`, `cli/tests/external.rs`, `external/README.md`, `external/records/floatspec-rlt-fp-001c.yaml`, `external/records/floatspec-rlt-fp-001d.yaml`, `scripts/check-external.py` |
| A | `external/registry.yaml`, `external/schema/rlt-external-2.schema.json` |
| A | `scripts/ext-probes.py`, `scripts/ext-mutants.py`, `scripts/compare-outputs.py`, `scripts/compare-ext-001d.sh`, `scripts/verify-ext-001d.sh` |
| A | `docs/RLT-EXT-001D-SPEC.md`, `docs/RLT-EXT-001D-REPORT.md`, `docs/RLT-EXT-001-REPORT-CORRIGENDUM.md` |
| A | `verification/rlt-ext-001c/` (8 files), `verification/rlt-ext-001d/` (10 files: expectations, transcripts, mutants, self-test, authorized changes, comparison log and summary, VPS comparison record) |

Relative to the native baseline `58f1d40`, the only modified files are `cli/src/lib.rs` (+3) and `cli/src/main.rs` (+14), both from RLT-EXT-001. Every other change is an addition, and no file is deleted.

`external/registry.yaml` SHA-256: `a107b2933c60bd151f7d8a2ddef5714a09ec00f3d76b82216f3c802c27512a2f` (equal to `PINNED_EXTERNAL_REGISTRY_SHA`).

## 3. D1 — registered evidence and before-repair demonstration

- **`verification/rlt-ext-001c/`.** Holds the review, `probe.sh`, `probes-all.sh`, `probes-all.out`, `compare-remaining.sh` and `compare-remaining.out` byte for byte, plus a README and `SHA256SUMS`. `sha256sum -c` passes.
  - The README identifies the review as an **adversarial self-audit** by the same assistant system that authored RLT-EXT-001. That makes it an input to independent review, not a substitute for one.
  - The README also records the historical scripts' limitations: hard-coded paths; a Python exit status taken from `tail`; no fail-closed behaviour.
- **`scripts/ext-probes.py`.** The portable runner: 21 probes, no hard-coded paths, structural edits that assert their targets, and actual Rust, Python and Python `--git` exit statuses. Exit 0 means every probe is as expected, 1 that one differs, 2 that one could not run. The fail-closed behaviour was demonstrated:
  - an altered expectation exits 1;
  - a missing `--floatspec`/`--no-git` exits 2;
  - a repository whose records lack a probe target exits 2, with the probe marked ERROR.
- **`expect-5b6495fa.tsv`.** Transcribed from the 001C review *before* any repair. `probes-5b6495fa.tsv` is the run on `5b6495fa`, using the reproducibly rebuilt binary `8acdfb1a…` (equal to the EXT-001 build): **every row as expected**. Every acceptance-blocking defect B1–B4 and every H1–H3, M1 and M3 defect reproduced (CONSISTENT, exit 0). The M2 rows reproduced the Rust/Python disagreements. A second run produced a byte-identical transcript.

## 4. D2–D4 — repairs and the pilot records

Each finding, the rule that repairs it, and its permanent tests are in `docs/RLT-EXT-001D-SPEC.md` §10.1. The pilot records were migrated to `rlt-external/2` with the following changes:
- `axiom_policy: lean4-standard` replaces the record-chosen `allowed_axioms`;
- rechecked gates carry `independence: registry`;
- the asserted independent gates carry `asserted-independent`;
- replay gates declare `lake` as `unrecorded`.

Unsupported claims were **downgraded, not supplied with evidence**:

| Record | Before (`rlt-external/1`) | After (`rlt-external/2`) | Why |
|---|---|---|---|
| 001C `research_acceptance` | `accepted` (requires chosen by the record) | `pending`, with reported observation "accepted by RLT FRO review on 2026-12-06" (basis G-VPS, G-REVIEW); new obligation O4 | the registry policy for RLT FRO review requires `independent-replay` at level `reproduced`; G-VPS is reported, and its transcript is not pinned |
| 001D `research_acceptance` | `accepted` (requires `rlt-review` only) | `pending`, with reported observation "accepted … as the integration commit" | same policy; no replay of the integration commit is recorded |
| 001D `upstream_contribution` | `submitted` | `submitted`, with reported observation `open` (ls-remote, 2026-12-06) | unchanged status; maintainer states are observations only |
| reproduction (both) | 001C `reported`; 001D `not-claimed` | unchanged | no transcript pinned |

Both records validate **CONSISTENT** in Rust, in the Python cross-check, and in the cross-check with `--git` (remote identity, baseline ancestry, blob binding).
- **001C:** 15 of 15 artifacts verified. Source and pin lists 5/5 and 3/3; toolchain identity and 10 Lake revisions equal; 31 declarations, each once, and 31 of 31 within `lean4-standard`. **Statement coverage 27 of 31**; the four uncovered declarations are named in the report and the JSON output.
- **001D:** 6 of 6 artifacts verified; toolchain checks agree. Statement coverage 0 of 9; its declaration, axiom and statement checks are reported as *not run (evidence not pinned)*.

## 5. Verification (D6)

| Gate | Result |
|---|---|
| `cargo fmt --check`, `cargo clippy --all-targets -D warnings`, `cargo build --release` | PASS |
| `cargo test --release --test external` | **79 passed**, 0 failed. Covers controls p1–p11 (schema agreement, registry pin, superseded format, replay positive control, Python agreement, probe runner), the twelve original cases n01–n15, and every 001C finding (b1a–b4c, h1a–h3e, m1–m3) |
| full regression, `cargo test --release --no-fail-fast`, Lean 4.34.0-rc2 (`6a10ac8c`) on PATH | **493 passed, 0 failed**, 29 result lines (414 existing + 79). The Lean declaration tests `audit_d6_…` and `audit_h1_…` ran and passed. Binary `4da7157d…` |
| schema agreement (`p6`) | every schema object equals its `KEYSETS` entry path by path; every enum equals the validator's vocabulary |
| `scripts/check-external.py` | both records: all rules hold |
| `scripts/check-external.py --git` (FloatSpec clone, depth 2 at both commits) | both records: remote identity, baseline ancestry, every git blob — all hold |
| probes, hardened candidate (`probes-rlt-ext-001d.tsv`) | 21 of 21 as expected. Every B, H and M probe that reproduced on `5b6495fa` is refused. Residuals R1 (B3r) and R2 (H3c, refused by `--git` only) are as documented in spec §9 |
| probes, original candidate | 21 of 21 as expected; the transcript reproduces `probes-5b6495fa.tsv` byte for byte |
| mutation check (`mutants.tsv`) | **15 of 15 mutants killed**: one per repaired rule (B1×2, B2, B3×3, B4, H1, H2×2, H3×2, M1, M3, registry pin); source restored and its hash re-checked |
| comparator self-test (`compare-selftest.txt`) | detects each of: stdout, stderr and exit-status differences; a written-certificate difference; a hang (incomplete, exit 2); altered and missing generated certificates |
| preservation vs `58f1d40` and vs `5b6495fa` | every change authorized. A negative check (temporary commit editing `kernel/src/lib.rs` and adding a stray file) is refused with both named |
| tree ids of `kernel`, `syntax`, `spec`, `certificates` | equal to `58f1d40` (`kernel` `163bc224…`, `syntax` `2a4f5d12…`) |
| EXT-001C `SHA256SUMS` | all files OK |

### 5.6 Output comparison

`scripts/compare-ext-001d.sh 58f1d40 2221f258 OUT cli/src/lib.rs cli/src/main.rs`, run in the workspace (log and summary: `verification/rlt-ext-001d/compare-58f1d40-2221f258.*`):

| Step | Result |
|---|---|
| clean worktrees, `cargo build --release` | baseline binary `da49aee1…`, candidate binary `4da7157d…` (each equal to the independently built binary of its commit) |
| generated trees, materialized by each tree's own binary | rlt006 630, rlt007s1 44, rlt007s4 1485 in each tree; 0 differ from the committed manifests |
| inventory (SHA-256, every tracked file of the baseline plus every generated file) | **3651 files identical** (2159 generated); only `cli/src/lib.rs` and `cli/src/main.rs` allowed to differ |
| commands (raw stdout, raw stderr, exit status compared separately) | **3479 planned, 3479 completed, 3479 identical, 0 differ, 0 incomplete** |
| comparison process exit | **0** |

This is workspace evidence produced by the authoring session, so it is not independent.

**Separately registered:** the operator's independent VPS comparison of the *EXT-001* candidate `5b6495fa` against `58f1d40` (617 extended and 2,846 proof-file comparisons, 0 differ, exit 0). It is recorded as operator-reported evidence under its inherited `compare-reports*` scope, with that scope's limitations, in `verification/rlt-ext-001d/vps-comparison-5b6495fa.md`. The earlier authoring-session comparison of the same commits is preserved unchanged as historical evidence (EXT-001 report §3.4, corrected by the corrigendum).

## 6. Residual limitations

See `docs/RLT-EXT-001D-SPEC.md` §9:
- **R1:** a well-formed transcript is transcript-consistent whoever wrote it; the operator is reported as asserted, unauthenticated.
- **R2:** baseline ancestry is checked only with `--git`.
- **R3:** tool availability is what the record states.
- **R4:** no authentication mechanism exists.
- **R5:** a time-of-check/time-of-use window between path walk and read.
- **R6:** the registry pin binds policy to the binary, and its integrity rests on review.

This report distinguishes three properties, as spec §10 does:
- **Evidence consistency** is established for both pilot records within the stated checks.
- **Mathematical correctness** of the FloatSpec statements is not established by this registry. Lean kernel acceptance remains reported.
- **Independent reproduction** of the FloatSpec work is not established, because no transcript is pinned.

## 7. Path to the deferred statuses

Each step below changes a record only after its evidence exists. None is taken here.
1. Pin the VPS replay of `1511f2b5` as `external/replays/ext.floatspec.rlt-fp-001c/r-vps/`:
   - a `rlt-replay-transcript/1` with the structured source, toolchain, dependency, regenerated and exit lines;
   - the regenerated `.build/evidence` files, stored separately.

   G-VPS may then be `reproduced`. With G-REVIEW, the RLT FRO acceptance can be recorded as status, discharging O1 and O4.
2. For 001D: an independent replay of `3efa1e2f` under the same rules, and pinned outputs for the nine axiom audits (obligation O1), so that `axiom-policy` can be rechecked.
3. Upstream: PR #10's state stays a reported observation until a provenance mechanism for maintainer actions is specified and reviewed.

## 8. Reproduction

`docs/RLT-EXT-001D-SPEC.md` §12. In short:

```sh
git fetch --depth=6 origin rlt-ext-001d main && git checkout <candidate>
cargo build --release
scripts/verify-ext-001d.sh --git /tmp/FloatSpec --original ../rlt-5b6495fa
scripts/verify-ext-001d.sh --full --mutants --compare /tmp/ext-001d-compare
```
