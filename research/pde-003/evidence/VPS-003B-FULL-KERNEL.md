# RLT-PDE-003B — full kernel and axiom audit

Operator-supplied VPS transcript. Generator specification commit 91180f12cf8abe2780c3ceb87871a7e800a9da6a. FloatLib pin cae852a3ad458573386ec4574c0a46960fb5ac30. Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9.

Registered generated source SHA-256: 1f8bbde404e44a77b85d9372c21cc68b8c3dbfb33c56e6815573d61203481f5a.
BATCH-SHA256SUMS SHA-256: 95be699cca125c234455526b8db8a0b12b70117700a066a252fd3df80ee70a89.

The supplied output reports manifest verification and all twenty source batch checks OK.

| Batch | Real seconds | Declarations audited | Gate |
|---|---:|---:|---|
| 01 | 14.797 | 700 | PASS |
| 02 | 14.751 | 700 | PASS |
| 03 | 13.819 | 700 | PASS |
| 04 | 16.594 | 700 | PASS |
| 05 | 15.056 | 700 | PASS |
| 06 | 14.716 | 700 | PASS |
| 07 | 13.848 | 700 | PASS |
| 08 | 17.293 | 700 | PASS |
| 09 | 14.149 | 700 | PASS |
| 10 | 13.632 | 700 | PASS |
| 11 | 13.044 | 700 | PASS |
| 12 | 14.481 | 700 | PASS |
| 13 | 15.496 | 700 | PASS |
| 14 | 14.621 | 700 | PASS |
| 15 | 13.370 | 700 | PASS |
| 16 | 15.328 | 700 | PASS |
| 17 | 14.889 | 700 | PASS |
| 18 | 14.020 | 700 | PASS |
| 19 | 13.410 | 700 | PASS |
| 20 | 15.756 | 700 | PASS |

All twenty batches report 700 declarations with exactly Classical.choice, Quot.sound and propext; AXIOM GATE: PASS and BatchNN: PASS.

```
TOTAL DECLARATIONS AUDITED: 14000
a92fd15da01d08b09d988fb4bc72bb29e4a1249cb52aefb58b9b9dd4cc81c30e  COMPILED-SHA256SUMS
4.9M batches
17M compiled
1.3M logs
84K audits
Elapsed seconds: 294
RLT-PDE-003B FULL KERNEL AND AXIOM AUDIT: PASS
```

Status: REPORTED_PASS for full kernel compilation and declaration-specific axiom auditing. The pasted command text contains terminal corruption; results above are preserved as operator-reported. Raw artifact bytes and compiled manifest entries have not been independently inspected. Smoke declarations overlap this inventory and are not counted again. The 14,000 closed propositions do not establish universal enclosure soundness or physical validity. Independent semantic statement auditing, algebraic identity and containment proof work, checker replay, sealing, publication inspection and scoped acceptance remain pending.
