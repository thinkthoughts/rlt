# RLT-AGENT-001 — Programmable interface (`rlt audit`)

Status: implemented on branch `rlt-agent-001`; independent review pending; `main` unchanged.
Baseline: main `6514e29a59e2805b7feded176763318afe05b1d5`, agent branch `7e06929b9846ea65eb4a17ce088316f9173e467e`.

## What it is

One local command turns one machine-readable claim into one typed verification result. It runs offline with the RLT binary alone; every verdict comes from the functions behind `rlt check` and `rlt prove`.

```sh
rlt audit CLAIM.json [--out FILE]      # also: rlt audit - (claim on stdin)
rlt audit --verify-result FILE         # recompute result_sha256
rlt audit --schema claim|audit         # versioned JSON Schemas (schemas/)
sh scripts/agent-001-acceptance.sh     # F08/F09 plus interface acceptance
```

Examples: `examples/audit/double-two.json` (supplied certificate plus discovery), `examples/audit/thirty.json` (discovery, computational artifact, physical claim).

## Request `rlt-claim/1`

`format`, `id`, `statement` {`written`, `convention`, `mode`, `definitions` {path, sha256} | null, `assumptions` [{name, written}]}, `axiom_set` {id, sha256}; optional `certificate` ({path, sha256} or {inline, sha256}), `discovery` {bounds}, `source` {registry, commit, excerpts}, `evidence` {computational [{id, description, artifact}], physical {applicability, reason, claims}}, `semantic` {proposed_status, matches, differs}, `lean` [{file, theorem}], `submitted_by`, `note`.

Read strictly: duplicate keys, unknown keys, non-integers, absolute or `..` paths, symlinks, control characters, `"`/`\` in RLT text, bounds above the prover's ceilings, assumptions on an unconditional statement → `INVALID_REQUEST`.

## Response `rlt-audit/1`

| Field | Meaning |
|---|---|
| `status`, `exit` | `VERIFIED` 0 · `NOT_VERIFIED` 1 · `STATEMENT_MISMATCH` 1 · `INVALID_REQUEST` 2 · `EXECUTION_ERROR` 2 · `IDENTITY_MISMATCH` 3 |
| `claim` | id, canonical claim SHA-256, `statement_sha256` (canonical {statement, axiom_set}) |
| `identity` | every pin compared with the bytes present: axiom set (id, pin, file), definitions, certificate, artifacts, source registry and commit. Any mismatch stops kernel checking |
| `kernel` | typed: status, verdict line, certificate origin/path/SHA-256, written and checked goal, proved, result kind, Γ as {name, formula}, axiom set {id, file, sha256}, axioms used, rules used, definitions {file, sha256, used, registered, authority}, citations with their verdicts |
| `discovery` | `NOT_REQUESTED` · `PROVED` (certificate path/SHA-256, depth, independent replay) · `NOT_FOUND_WITHIN_BOUNDS` (nothing follows about truth) · `ERROR` |
| `replay` | a second kernel check of the identical bytes, reports compared byte for byte: `REPRODUCED` · `DIVERGED` · `FAILED` |
| `evidence.mathematical` | `ESTABLISHED` · `ESTABLISHED_UNDER_ASSUMPTIONS` · `NOT_ESTABLISHED` |
| `evidence.computational` | `IDENTITY_VERIFIED` (bytes only; content evaluated elsewhere) · `IDENTITY_MISMATCH` |
| `evidence.physical` | `NOT_ASSESSED` · `NOT_APPLICABLE` · `UNESTABLISHED` — recorded as stated; the kernel establishes mathematical results only |
| `source`, `semantic`, `lean` | registry identity and excerpt registration (upstream `NOT_RUN`); semantic status only `proposed`; Lean `NOT_RUN` |
| `obligations` | every open item: assumptions, computational content, physical correspondence, semantic assessment, Lean, upstream excerpts, statement binding, discovery not found |
| `limits` | claim and inline-certificate size, citation budget and depth, discovery bounds and search statistics |
| `result_sha256` | SHA-256 of the canonical compact serialization (sorted keys) without `result_sha256` and `environment` |

A certificate counts for a claim only when the kernel accepts it **and** its header states exactly the claim's written goal, convention, mode, assumptions, axiom set and definitions reference. A kernel-accepted proof of another statement is `STATEMENT_MISMATCH`.

## Trust boundary

`cli/src/audit.rs` and `cli/src/strictjson.rs` sit outside the trusted base. `kernel/`, the elaborator, inference rules, axiom pins, conventions and the definition registry are unchanged; `rlt audit` always checks with registered-only authority (exploratory checking stays a `rlt check` option). Discovery writes certificates only under `target/rlt-audit/` (untracked) and replays them from disk; `--out` refuses tracked files and non-audit files.

## RLT-AGENT-000f integration

Branch `rlt-agent-000f` (typed definition provenance) is merged with no conflicts; RLT-DEF-001a was already in main and is not duplicated. Acceptance obligations:

| | Result |
|---|---|
| F01–F04 | `cli/tests/agent000f.rs`: correct pin CURRENT/0, omitted and wrong pin STALE/3, kernel ACCEPT, file `definitions/double.rlt`, verified digest, used `double`; no hardcoded NAT-DEF path |
| F05 | MOD30 NAT-DEF golden byte-identical; no-definition case carries no provenance |
| F06 | registered NAT-FUN file bound with empty `used`; rejected, malformed and exploratory outcomes carry no authority |
| F07 | dependency projection and fingerprint/1 unchanged (`definitions none`); `deps --verify-lib` in the acceptance script. Remaining legacy omission: NAT-FUN provenance is still absent from fingerprint/1 by design, pending a separate identity-format milestone |
| F08 | fmt, clippy `-D warnings`, full suite, AG-F02 regression: `scripts/agent-001-acceptance.sh` |
| F09 | `kernel/` unchanged against main (checked by the script) |

`rlt audit` reports definitions from the typed provenance (`CheckOutcome.definitions`), never from report strings.

## Limits

Runs as a local process. Lean replay and upstream excerpt comparison stay in `scripts/verify.sh`. Statement text uses plain characters other than `"` and `\`. One claim per request; statement records and composition bundles as claim inputs are candidates for a later milestone.
