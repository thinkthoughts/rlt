# RLT-EXT-001F — Verification Infrastructure Hardening: Specification

**Status.** Corrective development, 2026-12-07. Research acceptance **PENDING**. Branch `rlt-ext-001f`, parent `e61e62ebc3c89116797198da8849307bc71eeff6` (EXT-001D candidate). Native preservation baseline `58f1d40b3e07fb0e2681e5208da319a1f388a7ce`; original external registry candidate `5b6495fa53311bf798fb534a32f8d0295c1b3593`. No merge, no PR, no acceptance promotion. EXT-001G is the independent verification of the delivered candidate.

**Scope.** EXT-001F hardens the infrastructure that verifies the external registry: its dependencies (F01), one native test's fixtures (F02), the mutation runner (F03), the acceptance-authority boundary (F04), registry tool requirements (F05) and the intake of the EXT-001E evidence (F06). The native mathematical authority boundary is unchanged: `kernel/`, `syntax/`, `spec/` and `certificates/` keep the tree ids of `58f1d40`; no inference rule, axiom policy of the native kernel, registered definition, mathematical claim or certificate meaning changes. The external registry stays outside the trusted computing base and extends nothing of the kernel's authority.

**Inputs.** EXT-001D specification and report (`docs/RLT-EXT-001D-*.md`) and the operator-reported EXT-001E observations (`verification/rlt-ext-001f/EVIDENCE-INTAKE.md` §1), all preserved unchanged.

---

## F01 — Mandatory verification dependencies

| Element | Specification |
|---|---|
| Pinned specification | `verification/rlt-ext-001f/requirements-verify.txt`: PyYAML 6.0.3, jsonschema 4.26.0 and its four transitive dependencies, each `==` with a wheel `--hash` (CPython 3.13, Linux x86_64). A fresh environment installs with `pip install --require-hashes --only-binary=:all: -r …` |
| Preflight | `scripts/verify-deps.py`: CPython 3.13 series; every pinned distribution at exactly its version; a behavioural smoke test (PyYAML parses; jsonschema's Draft 2020-12 validator accepts a conforming and refuses a non-conforming instance). Exit 0, or 2 on any failure |
| Record | interpreter executable, implementation, version, isolation flag, platform, and each dependency's pinned and installed version (`--record FILE`); the verification runner stores it as `deps.txt` |
| Hardened cross-check | `scripts/check-external.py` imports PyYAML and jsonschema through `_require()`: absent, older than PyYAML 6.0 / jsonschema 4.18, or failing a behavioural check of `Draft202012Validator` → `ERROR …` and exit 2 before any record is read. The schema always runs through both its own walker and jsonschema |
| Other bypasses inspected | `scripts/ext-probes.py` now exits 2 without PyYAML (previously a traceback, exit 1). `scripts/check_excerpts.py` already exits on a missing PyYAML. The native `RLT_ALLOW_NO_LEAN=1` switch remains for `scripts/verify.sh`; the EXT-001F runner has no such switch and requires Lean 4.34.0-rc2 |
| Negative tests | `scripts/test-verify-deps.py`: four throw-away environments (none; PyYAML only; PyYAML + a fabricated jsonschema 3.2.0; PyYAML + a fabricated jsonschema 4.26.0 whose validator accepts everything). In each, verify-deps and check-external exit 2 naming the dependency; ext-probes exits 2 without PyYAML |
| Historical behaviour | The original candidate's optional schema check stays as it was. `--historical` runs the **EXT-001D** probe runner on `5b6495fa` with the unchanged `verification/rlt-ext-001d/expect-5b6495fa.tsv`: without jsonschema exactly M2b differs (Python 0, expected 1), reproducing EXT-001E; in the pinned environment every row matches. No historical expectation is rewritten |

## F02 — Native H1 test isolation

- **Defect.** Every call of `fixtures()` in `cli/tests/def001a_h1.rs` rewrote `target/def001a-h1/{evil,evil_two,malformed}.rlt`. Four tests call it on parallel threads, so one test could run `rlt check` on a file another test was truncating and rewriting; `exploratory_file()` also hashed `evil.rlt` right after writing it. A partially written file reads as MALFORMED (2) where REJECT (1) is expected. This is a confirmed defect and a plausible explanation of the EXT-001E failure; the failing interleaving was never captured.
- **Repair.** `scratch_dir()` gives each fixture set `target/def001a-h1/<process id>-<sequence>/` (repository-relative, plain components, so the native path rules apply unchanged). Every assertion and expected exit code is kept; production code is untouched.
- **Regression test.** `h1_fixture_sets_are_isolated_under_concurrency`: eight threads build fixture sets at once, then run the audit reproductions three times each concurrently. It asserts eight distinct directories, unchanged bytes of all 24 files afterwards, and every expected exit. A shared directory fails it deterministically (mutant `F02-shared-scratch`).
- **Repeated parallel execution.** The runner's H1 gate runs N rounds (default 10) of two concurrent `def001a_h1` processes with 8 test threads each.
- **Adjacent helpers** (report only; `verification/rlt-ext-001f/scan-test-scratch.py` plus manual review):
  - *AF1, cross-process sharing.* Every other scratch helper (`target/ext001d/<case>`, `target/deps-scratch/<name>`, `target/rlt006-scratch/…`, `target/def001a/…`, `target/explain-scratch/…`, `target/definitions-tests/…`, `target/prover-tests/…`) uses fixed names. Within one `cargo test` process each test uses its own name; two concurrent processes on one checkout would share them. Not repaired here.
  - *AF2, within-process sharing.* No other shared mutable path between `#[test]` functions of one binary was found. The scanner's other hits are per-test subdirectories, per-test mini roots (`def001a.rs` `target/F3.rlt` sits under each test's own root), or a label never written (`rlt007d.rs` `target/rlt007d-test.rlt` is passed to `check_preread_outcome` with in-memory source).

## F03 — Mutation runner integrity

`scripts/ext-mutants.py` (rewritten; the EXT-001D transcript `verification/rlt-ext-001d/mutants.tsv` stays as historical evidence):

| Requirement | Implementation |
|---|---|
| Source protection | mutations happen only in a disposable `git worktree` of HEAD at `target/ext-mutants-wt/`, removed afterwards; the checkout's own files are hashed before and after |
| Identity before every mutation | the file's SHA-256 must equal its HEAD blob's |
| Restoration after every mutation | bytes rewritten and re-hashed against the HEAD identity |
| Classes | KILLED, SURVIVED, BUILD_ERROR, EXECUTION_ERROR, RESTORE_ERROR, from a pure `classify()` of the observed process result |
| KILLED | nonzero exit, exactly one test summary, summary counts equal to the per-test lines, summary word consistent, every designated test among the failed tests |
| SURVIVED | a coherent run in which some designated test passed (an unrelated failure never counts) |
| EXECUTION_ERROR | timeout or signal; no summary; summary/lines/exit contradictions; a designated test that never ran; an absent or repeated target |
| Per-mutant record | process exit, designated tests, named failed tests, HEAD-identity, mutated and restored SHA-256, reason |
| After all mutants | worktree clean, checkout untouched, every unmutated target rebuilt and rerun and passing |
| Overall | 0 only when every mutant is KILLED and every post-check holds; 1 a mutant SURVIVED; 2 any error class, a failed post-check or an incomplete run |
| Classifier tests | `--self-test`: 17 fabricated or contradictory results and 7 overall-result cases |

Mutants: the 15 EXT-001D mutants, unchanged, plus `F04-trust-root-unchecked`, `F04-registry-trust-root-unparsed`, `F05-level-scope-ignored`, `F05-transcript-tools-unchecked`, `F05-duplicate-tool-line` (all in `cli/src/external.rs`, target `external`) and `F02-shared-scratch` (`cli/tests/def001a_h1.rs`, target `def001a_h1`).

## F04 — Acceptance authority and independence

**Adversarial result on the EXT-001D candidate.** A replay transcript written by hand (nothing executed), stored with copies of the reference files, plus the record's own review gate, promoted `research_acceptance` to `accepted` with verdict CONSISTENT (probes F04a, F04b; EXT-001D's own positive control `p9` asserted exactly this). The registry checked that the requirements were *consistent*; it could never check that the authority *decided*.

**What the validator can establish from stored bytes.**

| Property | From stored bytes | Status in EXT-001F |
|---|---|---|
| Evidence consistency | pinned bytes unchanged; every permitted check agrees | **established** (within §4–§7 of the EXT-001D spec) |
| Reported execution | a record or transcript says a command ran | recorded as *reported* |
| Independently reproduced execution | an operator other than the author re-ran the procedure | **transcript-consistent** at most; the execution itself is never observed |
| Asserted operator identity | the record names an operator | recorded as *asserted* |
| Authenticated operator identity | identity bound by a verified credential | **outside scope** (no mechanism; refused) |
| Research acceptance | an authority accepted the research | **reported observation** only (trust root `none`) |
| Upstream maintainer disposition | a maintainer accepted, merged or declined | **reported observation** only (EXT-001D B2) |
| Native kernel authority | the RLT kernel checked a derivation | **outside the registry**; never conferred by it |
| Physical correspondence | the claim matches physical measurement | `evidence-submitted` at most; never established |

**Rule.** `external/registry.yaml` gives each acceptance authority a `trust_root`. The validator implements no trust root (`TRUST_ROOTS_IMPLEMENTED` is empty): a registry naming any other value is MALFORMED, and `research_acceptance: accepted` is UNSUPPORTED with "authority … has trust root `none`", in addition to every EXT-001D requirement check (which all still run and report). Decisions go in `observations[]`. Both FloatSpec pilots stay `pending`.

**Tests.** `f04a` (fabricated transcript + asserted review: refused, and by the trust-root rule alone), `f04b` (self-issued committed review), `f04c` (cross-record substitution: 001C's acceptance block in 001D names an unknown gate, MALFORMED; 001C's replay under 001D's root cites references 001D lacks, MALFORMED; a replay whose references exist still names the other commit, `b3b`), `f04d` (unimplemented trust root refused; absent trust root refused; changed registry bytes refused by the pin), `f04e` (pilots pending). `p9` now expects UNSUPPORTED for its acceptance step, with that one finding; the change is the F04 repair itself and is stated in the test.

No authentication mechanism is introduced. A future trust root needs a specified root of trust, a verification procedure implemented in both validators, and a reviewed registry and pin change.

## F05 — Mandatory tool requirements

| Gate kind | Tool that establishes the claim | Registry requirement (EXT-001F) |
|---|---|---|
| specification, review, correspondence, implementation-correspondence | a person's judgment | none (reported/committed judgments) |
| source-identity, toolchain-pins, declaration-set, statement-record (rechecked) | this registry's own parser over pinned bytes | none at `rechecked` |
| axiom-policy | Lean (`#print axioms`) when reported or committed; this registry when rechecked | `lean` at `reported`, `committed` |
| source-hygiene | a search tool (grep, rg) | at least one tool |
| build | Lake and Lean | `lake`, `lean` |
| replay | Lake and Lean | `lake`, `lean` |
| reference-comparison | Lake and Lean regenerate the files; this registry compares them | `lake`, `lean` at `reproduced` |
| physical-measurement | an instrument | none (never above `evidence-submitted`) |
| Python schema validation | PyYAML, jsonschema | not a record gate: the runner's preflight (F01) |

- **Level scope.** `tool_requirements[].levels` (optional) limits a requirement to the listed levels; every matching entry applies.
- **Unchanged rules.** `pass` with a tool `unavailable` is UNSUPPORTED; `pass` above `reported` with a tool `unrecorded` is UNSUPPORTED.
- **Recorded versus observed availability.** `observed: available` is the record's statement (*recorded*). At `reproduced` each declared tool must also appear in the cited replay transcript as `rlt-replay: tool NAME VERSION` (*transcript-reported*; well formed, at most once per tool). Neither is *independently observed*: only a verifying operator's own preflight observes tools, and that evidence lives in the verification run, never in a record. Text output prints `tool lake: available (as recorded)`; the replay line lists transcript-reported tools as "not independently observed".
- **Pilot records.** `lean` is added as `unrecorded` to 001C G-WS and G-VPS and to 001D G-BUILD and G-AX. All are at `reported`, so no level changes.
- **Tests.** `f05a`–`f05g` and `h2b` (now naming both tools); probes F05a–F05c and residual F05r.
- **Transcript format.** `tool` is a new structured field of `rlt-replay-transcript/1`. A validator older than EXT-001F refuses a transcript carrying it (unknown field), which fails closed. No transcript is pinned in the registry today.

## F06 — Independent evidence registration

`verification/rlt-ext-001f/EVIDENCE-INTAKE.md`: the operator-reported EXT-001E results, the evidence classes (supplied, operator-reported, regenerated, independently regenerated), and an eight-step intake procedure (manifest digest, `sha256sum -c`, commit binding, failed and successful executions, execution conditions, counts and statuses, storage under `verification/rlt-ext-001e/`, discrepancies). **Import PENDING**: the archive is outside this workspace.

## Probes

| Probe | EXT-001D candidate `e61e62eb` | EXT-001F candidate |
|---|---|---|
| 21 EXT-001D probes | as `expect-rlt-ext-001d.tsv` | as `expect-rlt-ext-001d.tsv`, except B3r (below) |
| B3r | CONSISTENT/0/0 | UNSUPPORTED/1/1: the EXT-001D probe declares only `lake` and writes no tool lines (F05). Residual R1 moves to F05r |
| F04a fabricated acceptance | **CONSISTENT/0/0** | UNSUPPORTED/1/1 |
| F04b self-issued review | **CONSISTENT/0/0** | UNSUPPORTED/1/1 |
| F05a reference-comparison without tools | **CONSISTENT/0/0** | UNSUPPORTED/1/1 |
| F05b tools absent from the transcript | **CONSISTENT/0/0** | UNSUPPORTED/1/1 |
| F05c axiom-policy without Lean | **CONSISTENT/0/0** | UNSUPPORTED/1/1 |
| F05r residual (R1, with tool lines) | CONSISTENT/0/0 | CONSISTENT/0/0 |

Columns: Rust verdict / Rust exit / Python exit. Bold marks the defect before repair. Expectations: `verification/rlt-ext-001f/expect-e61e62eb.tsv`, `expect-rlt-ext-001f.tsv`. The EXT-001D runner and its expectations are rerun unchanged on both historical candidates.

## Acceptance gates (`scripts/verify-ext-001f.sh`)

Complete verification only; every missing input is a FAIL. Required: `--out DIR` (empty evidence directory) and `--floatspec CLONE`; optional `--expect-head SHA`, `--h1-repeats N`, `--resume` (continue an interrupted run of the same HEAD in the same directory: identity and preflights rerun, earlier PASS gates are kept and labelled, `summary.tsv` records each segment).

1. Source and parent identity: HEAD (optionally exact); the first commit after `e61e62eb` has that parent; linear history; tracked files equal HEAD; the three reference commits present.
2. Mandatory Python dependency preflight (stops the run on failure).
3. Mandatory toolchain preflight: Lean 4.34.0-rc2, the pinned Rust, the FloatSpec commits (stops the run on failure).
4. `cargo fmt --check`; clippy `-D warnings`; `cargo build --release --locked`.
5. Full parallel regression: `cargo test --release --locked --no-fail-fast` per target (unit tests, doc tests, each of the 22 `cli/tests` binaries; libtest's default parallel threads), then a totals gate requiring every target, 29 result lines and 0 failed. Per-target gates let `--resume` continue an interrupted run.
6. Repeated parallel H1 regression (N rounds × 2 processes × 8 threads).
7. External tests.
8. Fresh built worktrees of `5b6495fa` and `e61e62eb`; historical probes with the EXT-001D runner and expectations; F04/F05 probes before repair; candidate probes; `check-external.py --git`; F01 dependency tests with the historical reproduction; `rlt external validate` on both records; `rlt external list`.
9. Mutation classifier self-test; mutation run (21 mutants, restoration, post-run regression).
10. EXT-001C `SHA256SUMS`; historical evidence, documents and schemas identical to `e61e62eb`.
11. Authorized changes relative to `58f1d40` and to `e61e62eb` (`verification/rlt-ext-001f/authorized-changes.tsv`); tree ids of `kernel`, `syntax`, `spec`, `certificates`.
12. `compare-outputs.py --self-test`; strict native comparison `58f1d40..HEAD` with `cli/src/lib.rs`, `cli/src/main.rs`, `cli/tests/def001a_h1.rs` allowed to differ; coverage accounted: 3,651 compared paths (2,159 generated), of which 3,648 byte-identical and the 3 allowed files differing; 3,479 commands planned, completed and identical; 0 incomplete.
13. Evidence manifest: `SHA256SUMS` over every file of `--out`, verified.

## Residual limitations register

| ID | Limitation | Since | Status after EXT-001F |
|---|---|---|---|
| R1 | A well-formed transcript can be written by anyone; transcript-consistent is the most the registry establishes | 001D | open; probe F05r (CONSISTENT) records it; F04 stops it from promoting acceptance |
| R2 | Baseline ancestry needs git history (`--git`) | 001D | open; the 001F runner always passes `--git` |
| R3 | Tool availability is what the record states | 001D | narrowed: at `reproduced` tools must also be transcript-reported (F05); still never independently observed |
| R4 | No authentication mechanism | 001D | open; now also covers acceptance (trust root `none`) |
| R5 | Time-of-check/time-of-use between path walk and read | 001D | open |
| R6 | The registry pin binds policy to the binary; its integrity rests on review | 001D | open |
| R7 | Dependency hashes cover CPython 3.13 Linux x86_64 wheels; the preflight checks names and versions, never installed-file hashes | 001F | open |
| R8 | Cross-process sharing of fixed scratch paths in other test helpers (AF1) | 001F | open; reported, not repaired |
| R9 | The H1 failure's exact interleaving was never captured; the repair removes the shared paths, the plausible cause | 001F | open (by nature) |
| R10 | The EXT-001E archive is operator-reported until imported (F06) | 001F | open; import PENDING |
| R11 | `compare-outputs.py` labels all compared paths "identical", the `--allow-diff` paths included; the 001F runner counts the allowed paths separately | 001F | accounted in gate 12; historical script unchanged |
| R12 | The mutation run reuses no build: its worktree builds from scratch, so a run takes long; incompleteness (a timeout) is an EXECUTION_ERROR, never a pass | 001F | by design |

## Independent VPS replay (EXT-001G)

```sh
git clone https://github.com/thinkthoughts/rlt && cd rlt
git fetch --depth=8 origin rlt-ext-001f rlt-ext-001d rlt-ext-001 main
git checkout CANDIDATE                     # docs/RLT-EXT-001F-REPORT.md names it
python3.13 -m venv ~/rlt-verify-venv
~/rlt-verify-venv/bin/pip install --require-hashes --only-binary=:all: \
    -r verification/rlt-ext-001f/requirements-verify.txt
export PATH="$HOME/rlt-verify-venv/bin:$HOME/.elan/bin:$PATH"   # python3 = the venv's
elan toolchain install leanprover/lean4:v4.34.0-rc2
git clone https://github.com/thinkthoughts/FloatSpec /tmp/FloatSpec
git -C /tmp/FloatSpec fetch --depth=2 origin \
    1511f2b5ef3e5354533ca2691c55802df9e70433 3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c
scripts/verify-ext-001f.sh --out ~/rlt-evidence/ext-001g --floatspec /tmp/FloatSpec \
    --expect-head CANDIDATE
```

The runner writes every gate's log, `deps.txt`, `summary.tsv`, the probe and mutation transcripts and the comparison output to the evidence directory, with `SHA256SUMS`. A storage-constrained VPS needs room for four release builds (candidate, two historical worktrees, the mutation worktree) plus the two comparison worktrees.
