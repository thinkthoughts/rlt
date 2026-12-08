# RLT-PDE-002D — explicit checker replay

Operator-supplied VPS transcript, December 7, 2026 local date (December 8 UTC).

Toolchain: Lean 4.36.0, previously reported commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9.

## Executable fingerprints

```
2b2ff08805ace61c935b023f8114ac3f7f1d3bc79cb4e8c47ef7801a5af58798  leanchecker
cd9a6ddb5fbf8f649c789dc905236e1ddee9fb32a323c141a4e63478f72e47b6  leanchecker-paranoid
8298d4412a1f8986b5dbfd1d9925211778d8d320fc47b72040c8fdfdd5b603d5  leanexport
8241c5e6baa29490aa118d382f97961b208ae730fdb96545c2abed74c9ece5a8  nanoda_bin
4e5616d94374cae37324dad2594f6230c2bb2297240249fc78ff508f3bc5acef  con-ron
```

## Explicit replay results

```
RltPde002B leanchecker EXIT: 0
RltPde002B leanchecker-paranoid EXIT: 0
Domain leanchecker EXIT: 0
Domain leanchecker-paranoid EXIT: 0
=== NANODA: interval ===
Checked 3204 declarations with no typechecker errors, 1 pretty printer errors: [
    "Unable to print axioms",
]
interval NANODA EXIT: 0
=== NANODA: domain ===
Checked 3224 declarations with no typechecker errors, 1 pretty printer errors: [
    "Unable to print axioms",
]
domain NANODA EXIT: 0
RLT-PDE-002D CHECKER REPLAY: PASS
```

Leanchecker and paranoid: REPORTED_PASS for both modules. Nanoda: REPORTED_EXIT_0_NO_TYPECHECKER_ERRORS_WITH_PRETTY_PRINTER_DIAGNOSTIC for both exports. Earlier Con-ron runs separately REPORTED_PASS (3032 and 2874 declarations). The eight checker executions across four implementations have explicit operator-reported successful exit status. No claim of mutually disjoint checker trusted bases or reconciled declaration counting conventions. Binary hashes identify reported executable bytes but do not establish their build provenance. The replay transcript contains visibly garbled pasted command text; the result lines are preserved separately, without reconstructing that command text as evidence. The intended invocation is the previously prescribed explicit LEAN_PATH module replay and Nanoda JSON replay. Fresh raw log hashes after replay and independent artifact inspection remain pending.

688 specified root obligations; exported statement/type correspondence and evidence sealing pending. Overall acceptance PENDING.
