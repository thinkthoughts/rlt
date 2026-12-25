# RLT-EXT-001A — External Verification Registry: Architecture Assessment

**Status.** Assessment for RLT-EXT-001A/B, 2026-12-06. Acceptance **PENDING** until independent RLT review and VPS replay. Branch `rlt-ext-001`; nothing merges to `main` before independent acceptance.

**Baseline.** `thinkthoughts/rlt` `main` at `58f1d40b3e07fb0e2681e5208da319a1f388a7ce` ("Merge RLT-CI-001: experimental push concurrency"), confirmed by `git rev-parse HEAD` on a fresh clone.

**Objective.** Decide where external verification evidence belongs in RLT, so that evidence produced outside RLT (a Lean development, a replay script, an upstream pull request) can be recorded, re-checked and reported without entering the kernel, the axiom registry or the native citation path.

**Method.** Read `kernel/`, `syntax/`, `cli/`, `sources/`, `statements/`, `verification/`, `correspondence/`, `research/`, `lib/`, `scripts/` (including `scripts/lean/DeclCheck.lean` and `scripts/check-definitions-lean.py`), `docs/RLT-ROADMAP-001.md` and `docs/RLT-DEF-001a-AUDIT.md` at the baseline. Built the baseline with the pinned toolchain (rustc 1.97.0) and ran its test suite (§7). Fetched and read the FloatSpec pilot commits (§5).

---

## 1. What already exists

### 1.1 Record formats and their authority

| Format | Location | Binds | Authority it carries |
|---|---|---|---|
| `(rlt-proof …)` | `tests/`, `lib/`, `certificates/` | a derivation, its axiom set, cited proofs by path + SHA-256 | kernel ACCEPT/REJECT — the only native mathematical authority |
| `rlt-statement/1` | `statements/` (65 records) | source excerpt ↔ checked goal ↔ semantic assessment ↔ physical applicability | four separately reported outcomes; the kernel block is required |
| `rlt-lib/1` + `lib/identities.tsv` | `lib/` (161 index lines) | library entries with statement fingerprints | reusable, citable kernel theorems |
| `rlt-compose/1` | `compose/` | layered composition of kernel-checked theorems | "discharged by composition", never a kernel theorem |
| `readingpoints/*.yaml`, `points/`, `correspondence/status.yaml` | | readings and physical status | physical status by evidence only; `supported`/`rejected` refused in records (`RECORDABLE_STATUS`, `cli/src/lib.rs:1940`) |
| `research/qec-*/MANIFEST.*`, `research/h45-lemma-12-1/` | | research manifests, `reproduce.sh` | documentation; reproduced by running scripts, not by an RLT command |
| `sources/registry.yaml`, `sources/commit-pins.tsv` | | source identity, verbatim excerpts at commits | pinned in the binary (`PINNED_REGISTRY_SHA`) |

### 1.2 Reusable mechanisms

| Mechanism | Where | Reused by EXT-001 |
|---|---|---|
| SHA-256 | `sha256_hex`, `cli/src/lib.rs:118` (crate `sha2`) | yes, unchanged |
| Strict YAML loading: regular files only, no anchors, aliases or tags, decimal integers, one document | `read_regular` and `load_yaml`, `syntax/src/records.rs:12,94` | yes, unchanged |
| Control and invisible character refusal; plain identifiers | `clean`, `plain_id`, `syntax/src/records.rs` | yes, unchanged |
| Path rules: plain components, no symbolic link at any level, regular file at the end | `citation_path` (`cli/src/lib.rs:705`, `.rlt` only) and `repo_file` (`cli/src/explain.rs:251`, private) | rules mirrored in `external::evidence_file`, which also separates MISSING from MALFORMED (§3.3) |
| Deterministic JSON writer | `explain::Json`, `explain::json_write` | yes, unchanged |
| Exit semantics 0 / 1 / 2 / 3 | `explain` (3 = STALE, `cli/src/explain.rs:22`), `deps`, `compose` (2 = malformed or missing) | yes (§3.3) |
| Lean declaration checking | `scripts/lean/DeclCheck.lean`, `scripts/check-definitions-lean.py` | not at this stage: they compare a companion module against RLT's own printed statements, with a local Lean build; EXT-001 records Lean output produced elsewhere and re-parses it offline. A future execution layer could reuse DeclCheck to regenerate external evidence (§6) |
| Independent re-implementation in Python | `scripts/compose-check.py`, `scripts/check-definition-identities.py` | pattern followed by `scripts/check-external.py` |

### 1.3 Trust boundary at the baseline

The trusted computing base is `kernel/` (20 rules, `kernel/src/check.rs:72`), the citation loop and `citation_path`, the pinned axiom sets and `load_axiom_set` (`cli/src/lib.rs:130,442`), and `rlt compose`. Every other component supplies inputs or cross-checks and "can't make the kernel accept a step" (`README.md`). Native citation admits only repository-relative `.rlt` files re-checked from their bytes; axiom sets are named by id and loaded only from the compiled-in pins.

## 2. Decision: a separate record format

**EXT-001 introduces a separate, versioned format, `rlt-external/1`, and extends no existing record format.** Reasons:

1. **Authority.** Each existing format that carries a mathematical result derives it from the kernel (`rlt-proof`, `rlt-lib/1`, `rlt-compose/1`), and `rlt-statement/1` requires a kernel block whose verdict drives the exit status. External evidence has no RLT kernel derivation. Placing it in a statement record would either need an empty kernel block (weakening the statement format's guarantee) or invite reading an external Lean result as an RLT result.
2. **Dimensions.** External evidence needs dimensions the statement format lacks: proof-kernel verification *by another system*, executable reproduction, evidence level and independence, research and upstream authority. Adding them to `rlt-statement/1` would change a format with 65 records and golden tests for no gain to those records.
3. **Isolation.** A separate format under a separate top-level directory (`external/`) is invisible to every native authority path by construction: `citation_path` admits only `.rlt`; axiom sets are pinned ids; `explain`, `deps` and `compose` read their own formats and refuse others (tested, §4 case 11).

**What is shared.** The loaders, hashing, path discipline, JSON writer and exit semantics listed in §1.2. Nothing is duplicated except the ~30-line path walk, which EXT-001 needs to distinguish a missing file (MISSING) from a refused path (MALFORMED); `repo_file` and `citation_path` return a single error kind, and changing their signatures would touch trusted or golden-tested code.

## 3. Proposed architecture

### 3.1 Layout

```
external/
  README.md
  schema/rlt-external-1.schema.json     structural schema (validator is authoritative)
  records/<slug>.yaml                    one record per external research unit
  evidence/<source-slug>/<commit>/…      vendored artifact bytes, path = path at <commit>
cli/src/external.rs                      parser, validator, renderers (outside the TCB)
cli/tests/external.rs                    positive controls and adversarial cases
scripts/check-external.py                independent Python cross-check (+ git blob binding)
scripts/verify-ext-001.sh                EXT-001 gate runner
```

Evidence is **vendored**: the bytes of each cited file are copied from the external commit with `git cat-file blob`, stored under a directory named by the full commit SHA, and pinned in the record by SHA-256 and git blob id. Validation is then offline and deterministic; the Python cross-check binds each vendored file to its git blob at the commit when a clone is supplied.

### 3.2 Commands

| Command | Does | Exit |
|---|---|---|
| `rlt external list` | validates every `external/records/*.yaml`, one line each | most severe |
| `rlt external inspect RECORD [--format text\|json]` | full report: dimensions, gates, findings, obligations, scope, rechecks, verdict | as validate |
| `rlt external validate RECORD [--format text\|json]` | concise report: artifacts, rechecks, findings, verdict | 0 / 1 / 2 / 3 |

### 3.3 Verdict classes and exit codes

| Class (most severe first) | Meaning | Exit | Existing precedent |
|---|---|---|---|
| MALFORMED | the record or a path in it is invalid (schema, unknown key, traversal, symbolic link) | 2 | 2 = invalid or malformed |
| MISSING | pinned evidence is absent | 2 | `rlt compose`: 2 = malformed or missing |
| MISMATCHED | evidence present but differs from the pin, or a recheck disagrees | 3 | 3 = stale pins |
| UNSUPPORTED | a claimed status, level or promotion lacks the evidence the registry requires | 1 | 1 = refused |
| CONSISTENT | none of the above | 0 | 0 = current and accepted |

MALFORMED and MISSING share exit 2, as in `rlt compose`; the verdict line and the JSON `verdict` field distinguish them.

### 3.4 Exact trust boundary

- `cli/src/external.rs` is **outside** the trusted computing base. It does not call the kernel, construct a `Theorem`, register axioms, or feed the citation loop, `deps`, `explain` or `compose`. A defect in it can misreport the consistency of an external record; it cannot change any kernel verdict, citation or registered axiom set.
- It reads only regular files under the repository root, walks every path component with `symlink_metadata`, refuses `..`, `.`, empty components and absolute paths, caps reads at 8 MiB, and hashes the bytes it reads once.
- It performs **no network access and executes nothing**: no command, script or tool named in a record is run.
- **CONSISTENT establishes**: the record is well formed; every pinned artifact is present with its SHA-256; every recheck the validator performs agrees with those artifacts; every claimed status is backed by gates of the admissible kind, result and level.
- **CONSISTENT does not establish**: mathematical truth of any external statement; that Lean's kernel accepted anything (unless an independent, transcript-backed replay says so, and even then only as recorded evidence); authenticated execution provenance (no signature or attestation is checked, and `authenticated: true` is refused); implementation or hardware correspondence; physical correspondence.

## 4. Adversarial coverage

All twelve required cases are implemented as deterministic tests (`cli/tests/external.rs`), with results tabulated in docs/RLT-EXT-001B-SPEC.md §9. Requirements that belong to a future execution or provenance layer are recorded as limitations (§6), not simulated:

| Case | Covered by | Layer |
|---|---|---|
| 8. Missing required verification tool | the record must state each required tool's observed availability; `pass` with `unavailable` is UNSUPPORTED; a voided run needs a finding | registry (claim consistency). Whether the tool was *really* present is an execution-layer question: no run is observed here |
| 10. Path traversal / symlink escape | path walk refuses `..` and every symbolic link (file, directory, record) | registry |
| 11. Citing an external record as a native theorem | `rlt check` refuses a `.yaml` citation and an unregistered axiom set; `explain` and `deps` refuse the record; records claiming other authority are UNSUPPORTED; kernel fields are unknown keys | native paths unchanged |
| 12. Mathematical → physical promotion | physical status needs `physical-measurement` gates with pinned evidence; establishment words are refused | registry |

## 5. The FloatSpec pilot: what was inspected

Fetched from `https://github.com/thinkthoughts/FloatSpec` (anonymous git, depth 1) and read at the exact commits:

| Commit | Role | Observed |
|---|---|---|
| `1511f2b5ef3e5354533ca2691c55802df9e70433` | accepted research commit (branch `rlt-fp-001`) | parent `158263e9`; adds 13 files under `research/rlt-fp-001c/` only |
| `3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c` | accepted integration commit (branch `rlt-fp-001d-integration`) | parent `158263e9`; 6 files, +167/−4; Sterbenz.lean hunk appends two lemmas after `sterbenz` |
| `158263e983ec3925e02b10f5b312498bf414e0f1` | upstream baseline | `Beneficial-AI-Foundation/FloatSpec` `refs/heads/main` at observation |

`git ls-remote https://github.com/Beneficial-AI-Foundation/FloatSpec` (2026-12-06): `refs/pull/10/head` = `3efa1e2f…`, `refs/heads/main` = `158263e9…`, so PR #10 is open on the pinned integration commit and unmerged at observation. The PR page and the canonical record `https://rlt-fro.now/RLT-FP-001/` could not be fetched from this workspace (outside the session's web allowlist); nothing in the records rests on their content.

**Confirmed from pinned 001C artifacts** (and recorded at level `rechecked`):

- `reference/source.sha256` matches the five source files; `reference/pins.sha256` matches `lean-toolchain`, `lake-manifest.json`, `lakefile.lean`; the toolchain is `leanprover/lean4:v4.34.0-rc2`; ten Lake dependency revisions (Mathlib `85e3a25e…`).
- Exactly 31 declarations audited (23 research + 8 consumed upstream), each once, the same set in `expected_declarations.txt` and `reference/axioms.txt`; every one depends on exactly `propext`, `Classical.choice`, `Quot.sound`.
- Four committed reference records exist (`statements.txt`, `axioms.txt`, `source.sha256`, `pins.sha256`) — the R8 comparison set of `replay.sh`.

**New observations** (recorded as findings or obligations in the pilot record):

1. **Statement-evidence gap.** The elaborated statement record covers 27 of the 31 audited declarations. `RLTFP001C.toy_round_13_10`, `toy_round_11_10`, `toy_round_6_5` and `FloatSpec.Core.Raux.mag_unique_pos` are axiom-audited but have no `#check` in `Statements.lean`, so `reference/statements.txt` holds no block for them (obligation O3).
2. **Helper declarations outside the audit list.** `subCond`, `Znearest_below_half`, `Znearest_above_half`, `toy_u_ro`, `mag_two_of_one_le_lt_two` and `precThreePos` are declared in the module but are not in the 31-name list; their axioms enter the audit only transitively (finding F2).
3. **Manifest status.** `MANIFEST.yaml` at `1511f2b5` reads `status: PENDING`; the acceptance decision lives outside the pinned commit (finding F1).

**Reported, not pinned** (recorded at level `reported`, each with an open obligation): the independent VPS replay with byte-for-byte R8 match (001C); RLT review decisions (001C, 001D); the nine 001D axiom audits, three correspondence proofs and the 6186-job build; the 001D ripgrep incident. None of these outputs is committed at either pinned commit, and the records do not invent their contents (for example, the names of the nine audited declarations are not inferred).

**The missing-ripgrep finding.** During 001D a required verification dependency (`rg`) was unavailable, yet the original placeholder audit returned success; it was rerun after installation. The registry turns this into a structural rule: every gate states each required tool's observed availability (`available`, `unavailable`, `unrecorded`); a `pass` with an `unavailable` tool is UNSUPPORTED; the original run is recorded as `void` with its reason and a finding (`G-HYG-1`, `F-RG` in the 001D record). A script's PASS text or exit status alone is never more than `reported` evidence, and the `reproduced` level requires a pinned transcript and regenerated artifact hashes.

## 6. Limitations and future layers

| Limitation | Consequence | Future layer |
|---|---|---|
| No execution | the registry never runs `replay.sh`, `lake` or Lean; `reproduced` can be *recorded* from a pinned transcript but is not re-performed | an opt-in, sandboxed replay runner that writes a transcript and regenerated hashes, possibly reusing `DeclCheck.lean` |
| No authentication | operators, dates and tool observations are as recorded; SSH commit signatures upstream are not verified | signature verification against registered keys, or attestation |
| Tool availability | `observed: available` is a statement in the record, not an observation by RLT | captured `command -v`/`--version` output in a pinned transcript |
| Lean source not parsed | for 001D, declaration names are pinned as source text only (`committed`), not rechecked | pin `#print axioms`/`#check` output (obligations O1, O4) |
| Git binding needs a clone | `rlt external validate` binds bytes to the commit only through the directory name; `scripts/check-external.py --git CLONE` binds them to git blobs | — |
| Case-insensitive filesystems | as `docs/RLT-DEF-001a-AUDIT.md` L2: a case-variant path is refused or treated as absent (fail closed) | — |

## 7. Baseline measurements

At `58f1d40` with rustc 1.97.0: `cargo build --release` succeeds. `cargo test --release` without Lean on the path stops at `cli/tests/definitions.rs` (2 tests require Lean or `RLT_ALLOW_NO_LEAN=1`, by design). With Lean 4.34.0-rc2 installed through elan, the full suite results for baseline and candidate are in `docs/RLT-EXT-001-REPORT.md` §3.

## 8. Recommendation

Implement Phase C as scoped: one new module outside the TCB, a three-line dispatch in `main.rs`, one `pub mod` line in `lib.rs`, no change to `kernel/`, `syntax/`, existing records, axiom sets, certificates, toolchain or dependency manifests. The evidence above supports a small, well-isolated implementation.
