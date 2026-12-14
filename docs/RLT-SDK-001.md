# RLT-SDK-001 — RLT release obligations (branch `rlt-sdk-001`)

Base: `rlt-agent-001` at `06763c72114953a9b1f2251b8e7d993aae9674a6` (registered baseline).
This branch adds one test script and this record. `kernel/`, `cli/`, `syntax/`, axioms,
conventions, definitions, `lib/` and every registered identity are unchanged; the RLT SDK
pins `06763c7` itself, not this branch.

The Python SDK, its installer and the consolidated acceptance live in `thinkthoughts/rlt-rv`,
branch `rlt-sdk-001`, directory `sdk/` (report: `docs/RLT-SDK-001-REPORT.md` there).

## AG-F02 failure propagation: negative controls

`scripts/ag-f02-negative-controls.sh` runs the real, unmodified `scripts/agent-001-acceptance.sh`
in disposable worktrees of HEAD whose AG-F02 regression is broken on purpose. cargo is replaced by
a stub so each control takes seconds; generated certificates are materialized and checked against
their manifests, the built binary is copied in.

| Control | Mutation | Required | Observed (2026-12-13) |
|---|---|---|---|
| P0 | none | exit 0, `ACCEPTANCE PASS` | exit 0, PASS |
| N1 | a regression assertion made false | exit ≠ 0, `AG-F02 regression failed`, no PASS | exit 1, named, no PASS |
| N2 | regression exits 7 before working | same | exit 1, named, no PASS |
| N3 | `rlt` replaced by `exit 2` | same | exit 1, named, no PASS |
| N4 | `definitions/double.rlt` drifted | same | exit 1, named, no PASS |
| H1 | N1 under the historical `5b89f97` script | reproduces the defect | exit 0, PASS (failure swallowed by `… \| tail -n 1`) |

`AG-F02 NEGATIVE CONTROLS PASS`. H1 shows the controls detect the defect that `06763c7` removed.

Finding while building the controls: `rlt deps --verify-lib` fails in a fresh checkout until the
generated certificates are materialized (`scripts/gen-rlt006.py`, `gen-rlt007s1.py`,
`gen-rlt007s4.py --materialize-only`, checked by `tests/*/manifest.sha256`). `cargo test` does
this implicitly. The SDK installer and these controls do it explicitly.
