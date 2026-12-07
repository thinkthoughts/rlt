# RLT-EXT-001D — External Evidence Boundary Hardening: Specification (`rlt-external/2`)

**Status.** Specification and implementation, 2026-12-06. Acceptance **PENDING** until independent RLT review and VPS replay. Branch `rlt-ext-001d`, started from the RLT-EXT-001 candidate `5b6495fa53311bf798fb534a32f8d0295c1b3593`. Not merged; no PR.

**Inputs.** RLT-EXT-001A/B (`docs/RLT-EXT-001A-ASSESSMENT.md`, `docs/RLT-EXT-001B-SPEC.md`, `docs/RLT-EXT-001-REPORT.md`), preserved unchanged as historical evidence. The RLT-EXT-001C adversarial self-audit is registered byte for byte under `verification/rlt-ext-001c/`, with a SHA-256 manifest (§11.1).

**What changes.** The record format becomes `rlt-external/2`. The validator now treats `rlt-external/1` as superseded and refuses it as MALFORMED, pointing to this document. The historical v1 schema (`external/schema/rlt-external-1.schema.json`) stays in the tree unchanged.

**Trust boundary (unchanged).** `cli/src/external.rs` sits outside the trusted computing base. It never calls the kernel and never yields a `Theorem`. Nothing in it is reachable from the citation loop, `load_axiom_set`, `rlt deps`, `rlt explain` or `rlt compose`. It reads regular files under `external/` only (no network, no symbolic links, no `..`) and executes nothing named in a record. `kernel/`, `syntax/`, `spec/` and `certificates/` keep the tree ids they had at `58f1d40` (§11.3).

---

## 1. Governing rules

1. **Evidence first.** Every consistency check whose evidence is pinned runs on every validation, whatever level a gate claims. A claimed level decides only how far a status may be promoted. It never decides whether contradicting evidence is read. *(B1)*
2. **Policy belongs to the registry.** Policy lives in `external/registry.yaml`, whose SHA-256 is pinned in the binary. That covers:
   - axiom policies and always-refused axioms;
   - acceptance requirements per authority;
   - source bindings;
   - gate tool requirements;
   - gate artifact roles.

   A record may narrow a policy; it may never expand one. *(B4, H1, H2, H3, M3)*
3. **Authority statuses are recorded only when established.** A maintainer action (upstream `accepted`, `merged`, `declined`) or a research decision whose registry requirements are unmet is kept as a **reported observation**, never as a status. *(B2, H1)*
4. **Reproduction is transcript consistency, not identity.** `reproduced` means:
   - a replay transcript and separately stored regenerated files agree with one another;
   - they agree with the record's source and toolchain identities;
   - they agree with the reference artifacts.

   The operator's identity is *asserted*, never authenticated. A signature can at most speak to identity; it is never read as proof that execution occurred. *(B3)*
5. **A CONSISTENT verdict** means:
   - the record is well formed and bound to its registered source;
   - every pinned artifact is present with its SHA-256;
   - every check the pinned evidence permits agrees;
   - every claimed status is backed at the level claimed.

   It never establishes mathematical truth, authenticated operator identity or execution, implementation correspondence, or physical correspondence (§10).

## 2. The registry: `external/registry.yaml`

| Section | Content (pilot values) | Used for |
|---|---|---|
| `always_refused_axioms` | `sorryAx`, `Lean.ofReduceBool`, `Lean.trustCompiler` | refused under every policy, including in `allowed_axioms` |
| `axiom_policies` | `lean4-standard` = {`propext`, `Classical.choice`, `Quot.sound`} | `declarations.axiom_policy`; `allowed_axioms` may only be a subset |
| `acceptance_policies` | `RLT FRO review` requires `independent-replay`, `rlt-review` | `research_acceptance: accepted` |
| `sources` | `floatspec`: repository `https://github.com/thinkthoughts/FloatSpec`, upstream `https://github.com/Beneficial-AI-Foundation/FloatSpec` | id, repository, baseline and evidence-root binding |
| `tool_requirements` | `source-hygiene`: at least 1 tool; `build`, `replay`: `lake` | mandatory `required_tools` |
| `gate_roles` | for each of the 14 gate kinds, the artifact roles it may cite | role check |

`PINNED_EXTERNAL_REGISTRY_SHA` (in `cli/src/external.rs`) holds the registry's SHA-256. Every validation reads the registry and refuses every record (MALFORMED) while the file differs from the pin. A policy change therefore needs a reviewed edit of the file *and* of the binary. `scripts/check-external.py` reads the same file and extracts the same pin from the Rust source.

## 3. Record format `rlt-external/2`

The fields of `docs/RLT-EXT-001B-SPEC.md` §3 carry over, with these changes. The admitted and required keys of every mapping are stated once, in `KEYSETS` (`cli/src/external.rs`). The parser uses that table, and the schema test (§9, `p6`) walks the JSON schema and compares it with `KEYSETS` path by path.

| Area | `rlt-external/1` | `rlt-external/2` |
|---|---|---|
| format | `rlt-external/1` | `rlt-external/2`; `/1` refused as superseded |
| id | free plain id | `ext.<slug>.<lower-case research spec id>`; file `external/records/<slug>-<spec>.yaml`; unique across the registry |
| source | repository and baseline free | repository = registered repository of `<slug>`; baseline repository = registered upstream |
| `declarations` | `allowed_axioms` required, record-chosen | `axiom_policy` (registered) required; `allowed_axioms` optional, a subset of the policy |
| gate `independence` | `author`, `independent` | `author`, `asserted-independent`, `registry` (exactly the `rechecked` gates), `established-independent` (reserved; refused) |
| gate `required_tools` | optional | mandatory per registry for `source-hygiene`, `build`, `replay` |
| gate `void_reason` | required for `void` | required for `void`, refused on any other result |
| gate artifacts | any role | roles admitted for the kind (registry) |
| `replays[]` | transcript = any artifact; record-supplied hashes | own `evidence_root` under `external/replays/`; pinned transcript in `rlt-replay-transcript/1`; separately stored `regenerated[] {reference, path, sha256}`; `operator_identity: asserted`; optional pinned `signature` |
| `research_acceptance` | `requires` chosen by the record | requirements from the registry (a supplied `requires` must equal them); `observations[]` for reported decisions |
| `upstream_contribution` | `accepted`/`merged` with any `maintainer_decision` artifact | statuses `not-submitted`, `submitted`, `withdrawn`; `accepted`, `merged`, `declined` only as `observations[]`; `maintainer_decision` removed |
| dates | most fields | every date field `YYYY-MM-DD` |
| gate ids | lower-cased into `plain_id` | ASCII letters, digits, `.`, `_`, `-`, alphanumeric at both ends; reported as written |

Structure: `external/schema/rlt-external-2.schema.json`, kept equal to `KEYSETS` and to every vocabulary constant by test `p6`.

YAML: one document, loaded under the YAML 1.2 core schema. Duplicate keys, anchors, aliases and tags are refused. An unquoted ISO date is a string under YAML 1.2, and both validators read it so (probe M2b).

## 4. Evidence checks (always run)

| Check | Runs when | Compares | A disagreement is |
|---|---|---|---|
| `sha256-list <id>` | the list artifact is verified | each listed `HASH PATH` against the pinned artifact at `list_base/PATH` | MISMATCHED |
| `toolchain` | toolchain and/or manifest artifacts verified | toolchain text = `toolchain.lean`; Lake `packages[].{name,rev}` = `toolchain.dependencies` | MISMATCHED |
| `declaration-set` | expected list and/or axiom report verified | record names = expected list = axiom-report names, each once | MISMATCHED |
| `axiom-policy` | axiom report verified | each item's `axioms` = report; every observed axiom within the effective policy (registered policy ∩ `allowed_axioms`) | MISMATCHED (lists differ); UNSUPPORTED (outside the policy), unless every axiom-policy gate is `fail` and proof-kernel verification is `not-claimed` |
| `statement-record` | statement record verified | each pinned `statement_sha256` = SHA-256 of the declaration's exact block | MISMATCHED |
| coverage | always, with declarations | pinned statements / total, and the names without one | reported (JSON `statement_coverage`) |

A check is *complete* when every input that a `rechecked` claim relies on is pinned:
- **sha256 lists:** every listed path is pinned.
- **declaration set:** both the expected list and the axiom report are pinned.
- **axiom policy:** every item states its axioms.

A gate at level `rechecked` needs its checks to have run *and* to be complete.

## 5. Gate rules

| Rule | Class |
|---|---|
| `void` without `void_reason`; `void_reason` on any other result | MALFORMED |
| `void` without a finding whose `refs` name the gate | UNSUPPORTED |
| registry tool requirement not declared | UNSUPPORTED |
| `pass` with a tool `unavailable` | UNSUPPORTED |
| `pass` above `reported` with a tool `unrecorded` | UNSUPPORTED |
| cited artifact role outside the kind's registry roles | UNSUPPORTED |
| `established-independent` | UNSUPPORTED (reserved) |
| `registry` independence without level `rechecked`, or `rechecked` without `registry` | UNSUPPORTED |
| `reported` without `reported_by` | MALFORMED |
| `committed` without artifacts | UNSUPPORTED |
| `rechecked` for a kind outside {source-identity, toolchain-pins, declaration-set, axiom-policy, statement-record}, or with an incomplete check | UNSUPPORTED |
| `reproduced` without a transcript-consistent replay (§7), for a kind other than replay/reference-comparison, or with `author` independence | UNSUPPORTED |

## 6. Dimension rules

Evidence dimensions keep the rules of RLT-EXT-001B §6.1: an admissible basis, every basis gate passing, and status no higher than the weakest basis level. In addition, `formal_statement` above `committed` needs a `statement-record` basis gate: declaration names alone cannot establish statement fidelity *(M1)*.

`physical_observation` is as before: `evidence-submitted` needs passing `physical-measurement` gates with pinned evidence, and establishment words are refused.

`research_acceptance`:
- `pending` and `rejected` take no authority, requirements or basis; a reported decision goes in `observations[]`.
- `accepted` needs all of the following:
  - an authority with a registered policy, and a date;
  - each registry requirement met by a passing basis gate:
    - `independent-replay`: a `replay` gate, `asserted-independent`, at level `reproduced`;
    - `rlt-review`: a `review` gate;
  - every `reported` basis gate named by an open obligation;
  - any supplied `requires` equal to the registry's.

`upstream_contribution`:
- `accepted`, `merged` and `declined` are UNSUPPORTED as statuses (maintainer actions); record them in `observations[]`.
- `submitted` needs `pull_request`, `head_commit` = `source.commit`, and `observed`.

## 7. Reproduction (`reproduced`)

A replay `R` of record `ext.S.P` is *transcript-consistent* when all of the following hold:

1. its `evidence_root` is exactly `external/replays/ext.S.P/<lower-case R>`, stored apart from source evidence;
2. the transcript at the replay root hashes to its pin, and its first line is `rlt-replay-transcript/1`;
3. the transcript's structured lines name the record's source and toolchain identities:
   - `rlt-replay: source-repository URL` and `rlt-replay: source-commit SHA` name the record's source (repository compared case-insensitively);
   - `rlt-replay: toolchain T` equals `toolchain.lean`;
   - the `rlt-replay: dependency NAME REV` lines equal `toolchain.dependencies` exactly;
4. it reports `rlt-replay: exit 0`;
5. its regenerated hashes match the separately stored files:
   - the `rlt-replay: regenerated HASH  PATH` lines list exactly the replay's `regenerated[]` files with exactly their hashes;
   - each stored file under the replay root hashes to its pin;
   - each equals its reference artifact;
6. `operator_identity` is `asserted` and `independence` is `author` or `asserted-independent`.

All other transcript lines are free log text. The report states each replay as `transcript-consistent: … operator X asserted, unauthenticated`. A pinned `signature` is hashed and reported as `signature pinned, unverified, never proof of execution`.

## 8. Verdicts and exit codes

Unchanged from RLT-EXT-001B §7: CONSISTENT 0, UNSUPPORTED 1, MALFORMED/MISSING 2, MISMATCHED 3, most severe wins. JSON output is now `rlt-external-validation/2` and adds:
- `checks[]`, each with `ran`, `complete`, `problems` and `outcome`;
- `statement_coverage`;
- `replays[]`;
- per-dimension `reported_observations`.

## 9. Residual limitations

These are stated rather than simulated. Each has a probe whose expected hardened result records it.

| ID | Limitation | Probe | Hardened result |
|---|---|---|---|
| R1 | A well-formed transcript can be written by anyone. Copied reference files plus matching structured lines are *transcript-consistent*. The registry establishes consistency, never authenticity, and labels the operator *asserted, unauthenticated*. | B3r | CONSISTENT 0; Python 0 |
| R2 | Baseline ancestry needs git history. `rlt external validate` and the offline cross-check bind the baseline's *repository* to the registered upstream but cannot see the commit graph; `check-external.py --git CLONE` refuses a non-ancestor (a shallow boundary fails closed). | H3c | Rust 0, Python 0, Python `--git` 1 |
| R3 | Tool availability is what the record states. Declarations are now mandatory and rules apply to them, but no tool run is observed. | — | — |
| R4 | No authentication mechanism exists. `authenticated: true`, `operator_identity: authenticated` and `established-independent` are refused. | n13, b3f, h1c | UNSUPPORTED |
| R5 | Time-of-check/time-of-use between the path walk and the read, the same pattern as `citation_path`. | — | — |
| R6 | The registry pin binds policy to the binary, not to an external authority. Its integrity rests on review of the commits that change it. | p7 | MALFORMED on mismatch |

## 10. Evidence consistency, mathematical correctness and independent reproduction

| Property | Established by | Established by RLT-EXT-001D |
|---|---|---|
| Evidence consistency | pinned bytes unchanged; every permitted check agrees; claims within their evidence; registry policy obeyed | **Yes**, within the checks of §4–§7, for both pilot records |
| Mathematical correctness of FloatSpec statements | Lean's kernel accepting the declarations under the stated axioms, plus fidelity of the statements to the written specification | **No.** Kernel acceptance is reported by two replays; the registry re-parses Lean's *output*. Statement fidelity is an RLT review judgment, recorded as reported |
| Independent reproduction | an independent operator re-executes the pinned replay; authenticated output matches the references | **Not for the pilots.** No transcript is pinned (001C O1, O4). With one pinned, the registry can establish transcript consistency (§7); authentication stays outside it (R1, R4) |

## 10.1 Adversarial matrix

Each RLT-EXT-001C finding, its probe (`scripts/ext-probes.py`), its permanent test (`cli/tests/external.rs`), and the result on each candidate. Columns give Rust verdict / Rust exit / Python exit (/ Python `--git` exit where the probe uses it).

| Finding | Probe | Original `5b6495fa` | `rlt-ext-001d` | Permanent tests |
|---|---|---|---|---|
| control | CTRL-C, CTRL-D | CONSISTENT/0/0/0 | CONSISTENT/0/0/0 | p1, p10 |
| B1 lowered level hides `sorryAx` | B1a | **CONSISTENT/0**/1 | UNSUPPORTED/1/1 | b1a, n04a, n04b |
| B1 lowered levels hide substitution | B1b | **CONSISTENT/0**/1 | MISMATCHED/3/1 | b1b, n03 |
| B2 merged without maintainer evidence | B2 | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | n09a, b2 |
| B3 self-attested reproduction | B3a | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | b3a–b3h, n09c, p9 |
| B3 residual (R1) | B3r | n/a | CONSISTENT/0/0 (documented) | p9 |
| B4 policy expanded with `sorryAx` | B4 | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | b4a, b4b, b4c, p7 |
| H1 self-selected requirements | H1a | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | h1a, h1b, n09b |
| H1 self-declared independence | H1b | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | h1c, h1d |
| H2 tool declaration deleted | H2a | **CONSISTENT/0**/0 | MALFORMED/2/1 | h2a, h2b, h2c |
| H2 void reason on pass | H2b | **CONSISTENT/0**/0 | MALFORMED/2/1 | n08a |
| H3 duplicate identity | H3a | **CONSISTENT/0**/0 | MALFORMED/2/1 | h3a, h3e |
| H3 repository substitution | H3b | **CONSISTENT/0**/0/0 | MISMATCHED/3/1/1 | h3b, h3c, h3d |
| H3 baseline substitution (R2) | H3c | **CONSISTENT/0**/0/0 | CONSISTENT/0/0/**1** | — (git layer) |
| M1 names as statements | M1 | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | m1, p3 (27 of 31) |
| M3 role mismatch | M3 | **CONSISTENT/0**/0 | UNSUPPORTED/1/1 | m3 |
| M2 gate id with a space | M2a | MALFORMED/2/**0** | MALFORMED/2/1 | m2, p6 |
| M2 unquoted date | M2b | CONSISTENT/0/**1** | CONSISTENT/0/0 | — |
| M2 junk axiom-report line | M2c | MISMATCHED/3/**0** | MISMATCHED/3/1 | p5 |
| M2 duplicate YAML key | M2d | MALFORMED/2/**0** | MALFORMED/2/1 | n14 |

Bold marks a defect in the original candidate: a refusal missing, or Rust and Python disagreeing. The transcripts and expectation files are in `verification/rlt-ext-001d/`.

## 11. Comparison, preservation and registered evidence

### 11.1 Registered RLT-EXT-001C evidence
`verification/rlt-ext-001c/` holds the review, its scripts, transcript and comparison log exactly as delivered, plus a README and `SHA256SUMS`. The README identifies the review as an adversarial self-audit and records the historical scripts' known limitations:
- hard-coded paths;
- a Python exit status captured from `tail` rather than from the cross-check;
- no fail-closed behaviour.

`scripts/ext-probes.py` supersedes those scripts as the portable runner. It:
- takes its repository, binary and FloatSpec clone as arguments;
- makes structural edits that assert their targets;
- captures actual Rust and Python exit statuses (and the `--git` cross-check's);
- writes deterministic transcripts;
- exits 0 when every probe is as expected, 1 when a probe differs, 2 when a probe could not run.

### 11.2 Output comparison
`scripts/compare-ext-001d.sh BASELINE CANDIDATE OUT [ALLOWED…]`:
- creates a fresh detached worktree for each commit;
- builds each with `cargo build --release`;
- materializes the generated certificate trees with that tree's own binary (`gen-rlt006.py`, `gen-rlt007s1.py`, `gen-rlt007s4.py --materialize-only`) and checks them against the committed manifests;
- then runs `scripts/compare-outputs.py`.

`scripts/compare-outputs.py`:
1. **Inventory.** Hashes every tracked file of the old tree, plus every generated certificate, in both trees. Any difference outside `--allow-diff` stops the comparison (exit 1) before a command runs.
2. **Commands.** Derives the command set from the inventory:
   - every `check`, `prove` (written certificates compared too), `discover --verify`, `explain` (text and JSON), `deps` (text and JSON), `deps --verify-lib` (text and JSON) and `compose`;
   - `validate`, `rp` ×3, `points`, `residues`, `chem` ×2;
   - every `written` case plus `"1+1" NAT-DEC "2" NAT-DEC`;
   - `definitions` (text and JSON) and `lean`.

   This includes every command of the RLT-EXT-001 session's uncommitted loop.
3. **Execution.** Runs each command under both binaries and compares raw stdout, raw stderr and exit status separately.
4. **Result.** Exit 0 only when every command completed with all three identical. Any difference exits 1; anything incomplete (timeout, failure to start, planned ≠ completed) exits 2.

`--self-test` proves detection of each of the following:
- a stdout difference;
- a stderr-only difference;
- an exit-status-only difference;
- a written-certificate difference;
- a hang (incomplete);
- an altered generated certificate;
- a missing generated certificate.

### 11.3 Preservation
`verification/rlt-ext-001d/authorized-changes.tsv` lists, per base (`58f1d40` native, `5b6495fa` EXT-001), the status letters and path globs a candidate may carry. `scripts/verify-ext-001d.sh` refuses every other entry of `git diff --name-status --no-renames BASE HEAD`, and checks that the tree ids of `kernel`, `syntax`, `spec` and `certificates` equal `58f1d40`'s. A negative check (a temporary commit editing `kernel/src/lib.rs` and adding a stray file) is refused with both entries named.

### 11.4 Corrigendum
`docs/RLT-EXT-001-REPORT-CORRIGENDUM.md` corrects `docs/RLT-EXT-001-REPORT.md:87` (generated trees were present, not absent) without rewriting the report.

## 12. Reproduction

```sh
git clone https://github.com/thinkthoughts/rlt && cd rlt
git fetch --depth=6 origin rlt-ext-001d main && git checkout CANDIDATE   # see docs/RLT-EXT-001D-REPORT.md
cargo build --release
# FloatSpec clone with both pilot commits and their parents (ancestry check):
git clone https://github.com/thinkthoughts/FloatSpec /tmp/FloatSpec
git -C /tmp/FloatSpec fetch --depth=2 origin 1511f2b5ef3e5354533ca2691c55802df9e70433 3efa1e2fa2e233ddbd11d7e8da65feccf0940b5c
# original candidate, for the before/after probe comparison:
git worktree add --detach ../rlt-5b6495fa 5b6495fa53311bf798fb534a32f8d0295c1b3593
(cd ../rlt-5b6495fa && cargo build --release)
scripts/verify-ext-001d.sh --git /tmp/FloatSpec --original ../rlt-5b6495fa   # quick gates
scripts/verify-ext-001d.sh --full --mutants --compare /tmp/ext-001d-compare   # long gates
```
