# RLT-PDE-002D — Con-ron independent verification

Operator-supplied VPS transcript, December 7, 2026 local date.

Prescribed invocation: existing Lean toolchain bin/con-ron --jobs=2, separately applied to the registered interval.ndjson and domain.ndjson exports, with timeout and pipefail.

```
=== CON-RON: interval ===
con-ron: 1 inductive blocks modelled in-process: Lean.Syntax (30 generated records, checked by the fold as declarations and not counted as records of the file)
con-ron: accepted 3032 declarations (--verified)
real 0m4.416s
user 0m5.949s
sys 0m0.084s
interval CON-RON EXIT: PASS
=== CON-RON: domain ===
con-ron: 1 inductive blocks modelled in-process: Lean.Syntax (30 generated records, checked by the fold as declarations and not counted as records of the file)
con-ron: accepted 2874 declarations (--verified)
real 0m3.816s
user 0m4.442s
sys 0m0.100s
domain CON-RON EXIT: PASS
RLT-PDE-002D CON-RON: PASS
```

Con-ron: REPORTED_PASS for both exports. Combined 5906 declaration acceptances are not a count of distinct theorems or research obligations. The modeled Lean.Syntax records are a checker-specific diagnostic; no equivalence of declaration counting conventions is asserted. Raw checker logs, binary provenance and export artifact bytes remain to be sealed and inspected. Nanoda and Leanchecker/paranoid execution results have not yet been supplied. Exported statement correspondence and overall acceptance PENDING.
