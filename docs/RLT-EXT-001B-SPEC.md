# RLT-EXT-001B — External Verification Record Specification (`rlt-external/1`)

**Status.** Specification and initial implementation, 2026-12-06. Acceptance **PENDING** until independent RLT review and VPS replay. Architecture and trust boundary: `docs/RLT-EXT-001A-ASSESSMENT.md`. Implementation: `cli/src/external.rs` (authoritative), `external/schema/rlt-external-1.schema.json` (structure), `scripts/check-external.py` (independent cross-check).

## 1. Purpose

An external verification record states, for one research unit verified outside RLT, **what evidence exists, at what level, produced by whom, and which claims that evidence supports**. It keeps evidence and authority dimensions apart so that no one of them is read as another.

> **Governing rule.** A valid (CONSISTENT) record establishes structural and evidence consistency within its stated verification scope. It never confers mathematical truth, authenticated execution provenance, implementation correspondence or physical correspondence, and it is never a native RLT theorem, citation target or registered axiom set.

## 2. The eight dimensions

Every record states all eight. Evidence dimensions take an evidence-level status; the other three have their own vocabularies.

| Dimension | Question | Status values | Admissible basis gate kinds |
|---|---|---|---|
| `written_specification` | Is there a written mathematical specification? | `not-claimed`, `reported`, `committed`, `rechecked`, `reproduced` | `specification` |
| `formal_statement` | Are the external formal statements identified exactly? | same | `statement-record`, `declaration-set` |
| `proof_kernel_verification` | Did an external proof kernel check them, and on which axioms? | same | `build`, `replay`, `axiom-policy`, `reference-comparison`; at least one `build` or `replay` |
| `executable_reproduction` | Has the verification been re-executed? | same | `replay`, `reference-comparison` |
| `implementation_correspondence` | Do the formal statements correspond to an implementation (IEEE-754, hardware, code)? | same | `implementation-correspondence` |
| `physical_observation` | Is there physical evidence? | `not-claimed`, `unestablished`, `evidence-submitted` | `physical-measurement` with pinned artifacts |
| `research_acceptance` | Has the research authority accepted the unit? | `pending`, `accepted`, `rejected` | requirement-specific (§6.3) |
| `upstream_contribution` | What is the state of an upstream contribution? | `not-submitted`, `submitted`, `accepted`, `merged`, `declined`, `withdrawn` | maintainer decision artifact (§6.4) |

An axiom report records dependencies, not kernel acceptance: it can support `proof_kernel_verification` only beside a build or replay gate. A mathematical gate never supports `physical_observation` or `implementation_correspondence`.

## 3. Record fields

YAML, one document, loaded by the strict RLT loader (`syntax::records::load_yaml`: regular file, no anchors, aliases or tags, duplicate keys refused, decimal integers). Unknown keys are MALFORMED at every level. Hexadecimal identifiers are quoted.

| Field | Content |
|---|---|
| `format` | `rlt-external/1` |
| `id` | stable plain identifier (`ext.<source>.<unit>`) |
| `title` | one line |
| `rlt_authority` | `external-evidence-only` (anything else: UNSUPPORTED) |
| `research_spec` | `id`, optional `parent`, optional `canonical_record` (https) |
| `source` | `repository` (https), `commit` (full 40-hex SHA-1), optional `branch`, optional `baseline {repository, commit}`, `observed {date, by, method}` — how the commit was seen |
| `evidence_root` | `external/evidence/<slug>/<commit>`; `<commit>` must equal `source.commit` |
| `artifacts[]` | `id`, `path` (relative to `evidence_root`, equal to the file's path at the commit), `sha256`, optional `git_blob`, `role`, optional `list_base` (for `sha256-list`) |
| `toolchain` | optional: `lean`, `toolchain_artifact`, `manifest_artifact`, `dependencies[] {name, rev}` |
| `declarations` | optional: `allowed_axioms`, `expected_artifact`, `axiom_report_artifact`, `statement_artifact`, `items[] {name, origin: research\|upstream\|test, axioms?, statement_sha256?}` — each name once |
| `gates[]` | `id`, `kind`, `result: pass\|fail\|void\|not-run`, `level`, `independence: author\|independent`, `reported_by`, `date`, `artifacts[]`, `required_tools[] {name, observed: available\|unavailable\|unrecorded}`, `replay`, `void_reason`, `summary` |
| `replays[]` | optional: `id`, `operator`, `environment`, `date`, `independence`, `transcript` (artifact), `regenerated[] {artifact, sha256}` |
| `dimensions` | the eight of §2 |
| `scope[]` | at least one line stating what the verification covers and excludes |
| `findings[]` | `id`, `summary`, `refs[]` (gates or dimensions), `status: open\|resolved` |
| `obligations[]` | `id`, `summary`, `refs[]`, `status: open\|discharged` |
| `provenance` | `authenticated` (must be `false`), `mechanism`, `note` |

Artifact roles: `source`, `sha256-list`, `axiom-report`, `declaration-list`, `statement-record`, `manifest`, `toolchain-pin`, `dependency-manifest`, `specification`, `transcript`, `decision`, `measurement`, `other`.

## 4. Evidence levels and independence

Levels, weakest first. A gate's level states how the registry holds its result.

| Level | Meaning | Requires |
|---|---|---|
| `reported` | A named party states the result; no output is pinned here | `reported_by` |
| `committed` | The cited evidence bytes are pinned here by SHA-256 | at least one artifact |
| `rechecked` | `rlt external validate` re-derives the result offline from committed artifacts | a kind in §5.1; the recheck runs and agrees |
| `reproduced` | An independent operator regenerated the evidence | kind `replay` or `reference-comparison`; a `replays[]` entry with `independence: independent`, a verified transcript artifact, regenerated hashes equal to the reference artifacts' |

`independence` separates **externally reported evidence** (`author`: produced by the party whose work is verified) from **evidence produced by an independent operator** (`independent`). Rechecks are recorded as `independent` because the registry computes them.

## 5. Gates

Kinds: `specification`, `source-identity`, `toolchain-pins`, `source-hygiene`, `build`, `declaration-set`, `axiom-policy`, `statement-record`, `reference-comparison`, `replay`, `correspondence`, `implementation-correspondence`, `physical-measurement`, `review`.

### 5.1 Rechecks performed by the validator

| Kind | Recheck (all offline, from verified artifacts) |
|---|---|
| `source-identity` | every line of each cited `sha256-list` artifact (`HASH  PATH`, at `list_base/PATH`) names a pinned, gate-cited artifact with that SHA-256 |
| `toolchain-pins` | as above for pin lists; the toolchain artifact's text equals `toolchain.lean`; the Lake manifest's `packages[].{name,rev}` equal `toolchain.dependencies` exactly |
| `declaration-set` | record names = expected list = axiom-report names, as sets, each exactly once |
| `axiom-policy` | each record item's `axioms` equals the report's (as sets); every observed axiom is in `allowed_axioms` |
| `statement-record` | for each item with `statement_sha256`: exactly one block for it in the statement record, and the SHA-256 of the block's exact bytes equals the pin. A block starts at an unindented `NAME : …` or `def NAME : …` line and runs to the next start |

The axiom-report grammar is Lean's `#print axioms` output: `'NAME' depends on axioms: [A, B]` (the list may wrap) or `'NAME' does not depend on any axioms`; any other non-blank line is refused (stricter than counting matches).

### 5.2 Gate rules

| Rule | Violation |
|---|---|
| `result: pass` with any `required_tools[].observed: unavailable` | UNSUPPORTED |
| `result: void` needs `void_reason` | MALFORMED |
| `result: void` needs a finding whose `refs` include the gate | UNSUPPORTED |
| `level: reported` needs `reported_by` | MALFORMED |
| `level: committed` needs artifacts | UNSUPPORTED |
| `level: rechecked` for a kind outside §5.1 | UNSUPPORTED |
| `level: rechecked` recheck needs an artifact the record does not pin | UNSUPPORTED |
| recheck disagrees with the evidence | MISMATCHED |
| `level: reproduced` rules of §4 | UNSUPPORTED (regenerated hash differs: MISMATCHED) |
| `statement-record` items without `statement_sha256` and no open obligation referencing the gate | UNSUPPORTED |

## 6. Claim rules

### 6.1 Evidence dimensions
`not-claimed` takes no basis. Any other status needs at least one basis gate; every basis gate must have `result: pass` and an admissible kind (§2); the status may not exceed the **weakest** basis gate's level. Otherwise UNSUPPORTED.

### 6.2 Physical observation
`evidence-submitted` needs basis gates of kind `physical-measurement`, each with pinned artifacts. Establishment words (`supported`, `validated`, `established`, `confirmed`, `verified`, `proved`, `proven`, `true`, `native-theorem`, `kernel-checked`, `authenticated`) in any status field are UNSUPPORTED; other unknown words are MALFORMED. This mirrors `RECORDABLE_STATUS` for reading points.

### 6.3 Research acceptance
`accepted` needs `authority`, `date`, a non-empty `requires` and `basis`. Each requirement is met by a passing basis gate: `independent-replay` by a `replay` gate with `independence: independent`; `rlt-review` by a `review` gate. A basis gate at level `reported` must be referenced by an **open** obligation (so the reported state cannot be silently forgotten).

### 6.4 Upstream contribution
Any status other than `not-submitted` needs `pull_request`, `head_commit` and `observed`; `head_commit` must equal `source.commit` (MISMATCHED otherwise). `accepted` and `merged` need `maintainer_decision {actor, date, artifact}` with a verified artifact; submission is not acceptance. RLT research acceptance and upstream maintainer acceptance are separate dimensions with separate authorities.

### 6.5 Authority and provenance
`rlt_authority` other than `external-evidence-only`: UNSUPPORTED. `provenance.authenticated: true`: UNSUPPORTED (no mechanism exists).

## 7. Verdicts and exit codes

| Class | Exit | Meaning |
|---|---|---|
| CONSISTENT | 0 | §1 governing rule |
| UNSUPPORTED | 1 | a claim lacks required evidence |
| MALFORMED | 2 | invalid record or path |
| MISSING | 2 | pinned evidence absent (as `rlt compose`) |
| MISMATCHED | 3 | evidence differs from a pin, or a recheck disagrees (as `rlt explain` STALE) |

All findings are reported; the verdict is the most severe class (MALFORMED > MISSING > MISMATCHED > UNSUPPORTED). `rlt external list` exits with the most severe record's code.

## 8. Commands

```
rlt external list
rlt external inspect  RECORD [--format text|json]
rlt external validate RECORD [--format text|json]
```

`RECORD` is `external/records/NAME.yaml` relative to `--root` (default `.`). JSON output (`rlt-external-validation/1`) carries the verdict, exit, findings, rechecks, artifacts (pinned and actual SHA-256), dimensions and gates.

## 9. Adversarial cases and deterministic results

`cli/tests/external.rs`; each negative case mutates one thing in a scratch copy of `external/` under `target/ext001/`.

| # | Case (brief item) | Test | Expected |
|---|---|---|---|
| P1 | both pilot records | `p1_pilot_records_are_consistent` | CONSISTENT, 0 |
| P2 | determinism (validate, inspect, JSON, list run twice) | `p2_output_is_deterministic` | identical, 0 |
| P3 | report states the verdict's scope | `p3_reports_state_the_scope_of_the_verdict` | text present |
| P4 | usage errors | `p4_usage_errors_are_malformed` | 2 |
| P5 | evidence parsers | `p5_evidence_parsers` | unit results |
| P6 | schema ↔ validator vocabulary | `p6_schema_matches_validator_vocabulary` | equal |
| 1a | duplicate declaration identity in the record | `n01a_…` | MALFORMED, 2 |
| 1b | duplicate audit entry in evidence (re-pinned) | `n01b_…` | MISMATCHED, 3 |
| 2a | record omits an expected declaration | `n02a_…` | MISMATCHED, 3 |
| 2b | expected list omits one (re-pinned) | `n02b_…` | MISMATCHED, 3 |
| 3 | declaration substitution | `n03_…` | MISMATCHED, 3 |
| 4a | evidence shows `sorryAx`, record unchanged | `n04a_…` | MISMATCHED, 3 (+ UNSUPPORTED finding) |
| 4b | evidence and record both show `sorryAx`, gate claims pass | `n04b_…` | UNSUPPORTED, 1 |
| 5 | modified reference evidence | `n05_…` | MISMATCHED, 3 |
| 5b | modified statement, re-pinned: caught per declaration | `n05b_…` | MISMATCHED, 3 |
| 6 | missing artifact (dependent rechecks decline) | `n06_…` | MISSING, 2 |
| 6b | missing record | `n06b_…` | MISSING, 2 |
| 7a | record names another full commit | `n07a_…` | MISMATCHED, 3 |
| 7b | abbreviated commit | `n07b_…` | MALFORMED, 2 |
| 7c | PR head differs from source commit | `n07c_…` | MISMATCHED, 3 |
| 8a | voided ripgrep run re-asserted as pass | `n08a_…` | UNSUPPORTED, 1 |
| 8b | pass with a tool marked unavailable | `n08b_…` | UNSUPPORTED, 1 |
| 8c | void gate without explaining finding | `n08c_…` | UNSUPPORTED, 1 |
| 9a | upstream `merged` without maintainer decision | `n09a_…` | UNSUPPORTED, 1 |
| 9b | acceptance without independent replay | `n09b_…` | UNSUPPORTED, 1 |
| 9c | `reproduced` without transcript | `n09c_…` | UNSUPPORTED, 1 |
| 9d | dimension above its basis level | `n09d_…` | UNSUPPORTED, 1 |
| 9e | reported acceptance basis with obligation discharged | `n09e_…` | UNSUPPORTED, 1 |
| 9f | `rechecked` for a build gate | `n09f_…` | UNSUPPORTED, 1 |
| 9g | statement gap not acknowledged | `n09g_…` | UNSUPPORTED, 1 |
| 10a | artifact path `../../../../Cargo.toml` | `n10a_…` | MALFORMED, 2 |
| 10b | artifact replaced by a symbolic link | `n10b_…` | MALFORMED, 2 |
| 10c | evidence directory replaced by a symbolic link | `n10c_…` | MALFORMED, 2 |
| 10d | record file is a symbolic link | `n10d_…` | MALFORMED, 2 |
| 10e | record paths outside `external/records/` | `n10e_…` | MALFORMED, 2 |
| 10f | `evidence_root` with `..` | `n10f_…` | MALFORMED, 2 |
| 11a | `rlt_authority: native-theorem` | `n11a_…` | UNSUPPORTED, 1 |
| 11b | kernel fields in a record | `n11b_…` | MALFORMED, 2 |
| 11c | `rlt check` citing the record; record id as axiom set; `rlt explain`/`deps` on it | `n11c_…` | check 2, check 2, explain 2, deps ≠ 0 |
| 12a | physical evidence from axiom/replay gates | `n12a_…` | UNSUPPORTED, 1 |
| 12b | physical status `validated` | `n12b_…` | UNSUPPORTED, 1 |
| 12c | IEEE/hardware correspondence from an axiom audit | `n12c_…` | UNSUPPORTED, 1 |
| 13 | `authenticated: true` | `n13_…` | UNSUPPORTED, 1 |
| 14 | wrong format version, duplicate key, YAML anchor | `n14_…` | MALFORMED, 2 |
| 15 | `list` with one bad record | `n15_…` | exit 2, per-record classes |

Mutation check (during development): disabling each of five rules (tool availability, level floor, authority, physical basis, evidence-root commit) made exactly the corresponding tests fail.

## 10. The FloatSpec pilot records

| Record | Source commit | Verdict | Key levels |
|---|---|---|---|
| `external/records/floatspec-rlt-fp-001c.yaml` | `1511f2b5…` | CONSISTENT | 15 artifacts verified; source identity, toolchain pins, declaration set (31), axiom policy (31/31), statements (27/31) **rechecked**; build and VPS replay **reported**; research **accepted** (reported basis, obligations O1–O2 open); implementation and physical **not-claimed** |
| `external/records/floatspec-rlt-fp-001d.yaml` | `3efa1e2f…` | CONSISTENT | 6 artifacts verified; toolchain **rechecked**; declarations **committed** (source text); nine axiom audits, three correspondence proofs, 6186-job build **reported**; ripgrep run 1 **void**, run 2 reported; research **accepted** (RLT review of the integration commit); upstream **submitted** (PR #10, head = source commit, unmerged at observation) |

Attribution: `rechecked` results are computed by this registry from committed bytes; `reported` results are attributed in `reported_by` to the RLT-FP-001C/001D sessions, the RLT FRO operator's VPS replay, or RLT FRO review. No result in either record is recorded as `reproduced`.

## 11. Reproduction

```sh
git clone https://github.com/thinkthoughts/rlt && cd rlt && git checkout CANDIDATE
cargo build --release                                       # rustc 1.97.0 (rust-toolchain.toml)
target/release/rlt external list                            # 2 CONSISTENT, exit 0
target/release/rlt external inspect external/records/floatspec-rlt-fp-001c.yaml
target/release/rlt external validate external/records/floatspec-rlt-fp-001d.yaml --format json
cargo test --release --test external                        # positive + adversarial cases
python3 scripts/check-external.py                           # independent evidence-layer check
# bind vendored bytes to their git blobs at the pinned commits (local clone, read only):
git clone https://github.com/thinkthoughts/FloatSpec /tmp/FloatSpec
git -C /tmp/FloatSpec fetch origin 1511f2b5ef3e5354533ca2691c55802df9e70433 3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c
python3 scripts/check-external.py --git /tmp/FloatSpec
scripts/verify-ext-001.sh                                   # all EXT-001 gates, incl. kernel preservation
```

## 12. Versioning

`rlt-external/1` is fixed by this document and `cli/src/external.rs`. Adding a field, kind, role, level or status word is a format change: it needs a new format id or a reviewed revision of this specification, its schema and the drift test `p6_schema_matches_validator_vocabulary`.
