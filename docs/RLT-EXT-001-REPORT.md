# RLT-EXT-001 — Implementation Report

**Status.** Candidate for independent review, 2026-12-06. Acceptance **PENDING** until independent RLT review and VPS replay. Branch `rlt-ext-001`; not merged to `main`.

**Documents.** Architecture and trust boundary: `docs/RLT-EXT-001A-ASSESSMENT.md`. Record format, rules and adversarial table: `docs/RLT-EXT-001B-SPEC.md`.

## 1. Candidate

| | |
|---|---|
| Baseline | `58f1d40b3e07fb0e2681e5208da319a1f388a7ce` (`main`) |
| Implementation commit | `3e5165de953f386beff2278dae94756fbb5d7e1a` |
| Candidate commit | the commit that adds this report, whose parent is `3e5165de` (see `git log -2 rlt-ext-001`) |
| Toolchain | rustc 1.97.0 (pinned, unchanged); Lean 4.34.0-rc2 via elan for the Lean-dependent tests |

## 2. Changed-file manifest (`git diff --name-status 58f1d40 rlt-ext-001`)

| Status | Path | Purpose |
|---|---|---|
| A | `cli/src/external.rs` | parser, validator, rechecks, renderers (outside the TCB) |
| M | `cli/src/lib.rs` | `pub mod external;` (+3 lines) |
| M | `cli/src/main.rs` | `rlt external …` dispatch and usage text (+14 lines) |
| A | `cli/tests/external.rs` | 45 tests: positive controls, adversarial cases, schema drift |
| A | `docs/RLT-EXT-001A-ASSESSMENT.md`, `docs/RLT-EXT-001B-SPEC.md`, `docs/RLT-EXT-001-REPORT.md` | deliverables |
| A | `external/README.md`, `external/schema/rlt-external-1.schema.json` | registry guide; structural schema |
| A | `external/records/floatspec-rlt-fp-001c.yaml`, `…-001d.yaml` | pilot records |
| A | `external/evidence/floatspec/1511f2b5…/` (15 files), `…/3efa1e2f…/` (6 files) | vendored evidence, byte-identical to the git blobs at those commits |
| A | `scripts/check-external.py` | independent evidence-layer cross-check, git blob binding |
| A | `scripts/verify-ext-001.sh` | EXT-001 gate runner |

No file is deleted. No existing file other than `cli/src/lib.rs` and `cli/src/main.rs` changes.

## 3. Verification

### 3.1 Preservation (source diff)

`scripts/verify-ext-001.sh` compares git tree ids at baseline and candidate:

| Path | Tree / blob id (baseline = candidate) |
|---|---|
| `kernel/` | `163bc224d0300416cbdd93d78daff40252d3d193` |
| `syntax/` | `2a4f5d12e83d33d5e351fdcd60537dedb61f70e8` |
| `spec/` (registered axiom sets, definitions registry), `definitions/`, `certificates/`, `lib/`, `statements/`, `compose/`, `sources/`, `conventions/`, `readingpoints/`, `points/`, `residues/`, `lean/`, `tests/`, `research/`, `correspondence/`, `verification/`, `RH/` | equal |
| `rust-toolchain.toml`, `Cargo.toml`, `Cargo.lock`, `kernel/Cargo.toml`, `syntax/Cargo.toml`, `cli/Cargo.toml` | equal (no new dependency) |
| `cli/src/{compose,deps,explain,defreg,prove,discover,discover_defs,gen,residues}.rs` | equal |

Independently of git: the SHA-256 of the sorted `sha256sum` listing of every file under `kernel/` and `syntax/` is `b8dcdd635abf5e23a481a95609737f5c56b484109fdc71295524deb1b4ba1d89` in both trees.

Native authority paths are unchanged: `citation_path`, the citation loop, `PINNED_AXIOM_SETS`, `load_axiom_set` and `check_inner` sit in the unchanged part of `cli/src/lib.rs` (the only edit there is the module declaration), and `explain`, `deps`, `compose` are byte-identical.

### 3.2 Gates

`scripts/verify-ext-001.sh --git FLOATSPEC_CLONE` at `3e5165de`:

```
== cargo fmt --check                            PASS
== cargo clippy -D warnings                     PASS
== cargo build --release                        PASS
== external tests (positive + adversarial)      PASS
== rlt external list exits 0                    PASS
== validate floatspec-rlt-fp-001c.yaml          PASS
== validate floatspec-rlt-fp-001d.yaml          PASS
== check-external.py --git (blob binding)       PASS
== preserved kernel … preserved cli/src/residues.rs   PASS (all)
RESULT all EXT-001 gates hold
```

### 3.3 Full existing regression

| Run | Binary under test | Result |
|---|---|---|
| Baseline `58f1d40`, `RLT_ALLOW_NO_LEAN=1 cargo test --release --no-fail-fast` | `da49aee185bba74f5fe170aedeefe14d97ba6b7d6c62e641566cbfa78af9721d` (equal to the binary recorded for `fca6da9` in `docs/RLT-DEF-001a-AUDIT.md` §8.3) | **414 passed, 0 failed**, 28 result lines |
| Baseline `58f1d40`, without Lean and without the opt-out | | stops at `cli/tests/definitions.rs`: the 2 Lean-dependent tests fail by design ("install elan, or set RLT_ALLOW_NO_LEAN=1") |
| Candidate `3e5165de`, Lean 4.34.0-rc2 (`6a10ac8c`) on PATH, `cargo test --release --no-fail-fast` | `8acdfb1aa40d1be2633e1bed5df6fca79d13473b2b4b6da01ee08e355bc275ef` | **459 passed, 0 failed**, 29 result lines: the 414 existing tests plus the 45 in `cli/tests/external.rs`. With Lean present, the two Lean declaration-correspondence tests (`audit_d6_…`, `audit_h1_…`) ran and passed instead of being skipped |

### 3.4 Report comparison with the baseline binary

Baseline binary (`da49aee1…`, run on a baseline tree) against candidate binary (`8acdfb1a…`, run on the candidate tree); output and exit status compared byte for byte.

| Scope | Compared | Differ |
|---|---|---|
| `scripts/compare-reports-def001a.sh`: `check` of every committed `.rlt` outside `tests/`, `prove` of every committed goal, `explain` (text and JSON) of every statement record | all in those sections | 0 |
| `validate`; `rp` math0, math5, math29; `points` (each file); `residues`; `chem` ×2; `written`; `definitions` (text, JSON); `check` of every file in `tests/accept`, `tests/reject`, `tests/m3*/accept`, `tests/m3*/reject`; `lean` | 259 | 0 |
| `compose compose/h45.yaml` | 1 (exit 0, COMPOSED) | 0 |
| `deps --verify-lib` | 1 (159 of 159 current and accepted, exit 0) | 0 |

The full `compare-reports-def001a.sh` run was stopped by this workspace's 50-minute limit inside its per-entry `deps` section, so its per-entry `deps` and `scripts/compare-reports.sh` (2846 proof files under `tests/`) sections did not complete here; `compose` and `deps --verify-lib` were compared separately (above). Generated certificate trees (`tests/rlt006/gen` and others) were not materialized, so commands that read them fail identically in both trees (`docs/RLT-DEF-001a-AUDIT.md` H6). The full comparison is a VPS replay item.

### 3.5 Mutation check

Disabling each of five validator rules in turn (tool availability, dimension level floor, authority, physical basis kind, evidence-root commit binding) made exactly the corresponding adversarial tests fail (`n08a`/`n08b`, `n09d`, `n11a`, `n12a`, `n07a`); the source was restored byte for byte afterwards.

## 4. Pilot outcome

`rlt external list`:

```
CONSISTENT  ext.floatspec.rlt-fp-001c         research accepted  upstream not-submitted external/records/floatspec-rlt-fp-001c.yaml
CONSISTENT  ext.floatspec.rlt-fp-001d         research accepted  upstream submitted     external/records/floatspec-rlt-fp-001d.yaml
2 record(s); exit 0
```

Rechecks for 001C: 5 source hashes; 3 toolchain pins, toolchain identity and 10 Lake revisions; 31 declarations (same set in record, expected list and axiom report); 31 of 31 within `{propext, Classical.choice, Quot.sound}`; 27 of 31 elaborated statements equal their pins (gap acknowledged by O3). For 001D: toolchain identity and 10 Lake revisions. `scripts/check-external.py --git` confirms every vendored file equals its git blob at `1511f2b5` or `3efa1e2f`.

Evidence attribution, by level:

| Level | 001C | 001D |
|---|---|---|
| rechecked (this registry, offline) | source identity, toolchain pins, declaration set, axiom policy, statements | toolchain pins |
| committed (bytes pinned) | specification, assessment, manifest | CHANGELOG specification, declaration sources |
| reported (attributed) | workspace replay (author), VPS replay (RLT FRO operator), build, R1, R2, RLT review | nine axiom audits, three correspondence proofs, 6186-job build, ripgrep rerun, upstream diff, RLT review |
| void | — | first source-hygiene run (ripgrep unavailable) |
| reproduced | none | none |

Open obligations: 001C O1–O3 (VPS transcript, review record, four missing statement blocks); 001D O1–O6 (axiom-audit output, correspondence proofs, build log and rg rerun output, elaborated statements, review record, maintainer decision on PR #10).

## 5. Limitations carried forward

See `docs/RLT-EXT-001A-ASSESSMENT.md` §6: no execution layer, no authentication, tool availability as recorded, Lean source not parsed, git binding through the Python cross-check only. The PR #10 page and the canonical record page were not readable from this workspace; the upstream status rests on `git ls-remote` at 2026-12-06.

## 6. Review questions

1. Is `rlt-external/1` the right boundary, or should external records eventually be linked from statement records (read-only), for example in `rlt explain`'s semantic block?
2. Should `research_acceptance: accepted` be allowed on a `reported` basis (current rule: allowed, with an open obligation required), or should it require `reproduced`?
3. Should vendored evidence stay in this repository, or move to a separate evidence repository pinned by commit?
4. Gate ids are free-form (`G-…`); should they be constrained like record ids?

## 7. Reproduction

`docs/RLT-EXT-001B-SPEC.md` §11.
