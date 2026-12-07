# LG-007F-4 — Fresh project replay

Operator-reported VPS execution, December 7, 2026. Replay commit `fef424ce53f0c6c953f999ee810b9f21896438f6`; mathematical candidate `176e91e6a9bdfef516439966e49e882186cc7b49`. Separate Mathlib checkout and newly obtained cache at d13f23b723b8a846827a245b89c10fc7d3f11612; Lean 4.34.1.

Eight mathematical source identities and nine dependency source identities reported PASS. All eight modules compiled in a fresh output directory. Validator reproduced 149 public and 373 environment declarations, 224 additional declarations, private helper `_private.PartitionLists.0.RltLg.PartitionLists.toList_get`, and the prior module counts (Correspondence 35, IdealRows 31, PartitionLists 40, Peeling 50, Recursion 51, ShiftedWindow 94, StatementCoverage 37, TwoValue 35). Axiom policy PASS; final script status FRESH PROJECT BUILD AND AXIOM AUDIT: PASS; acceptance PENDING.

Known diagnostic flaw: the initial preflight looks for Mathlib under its own .lake/packages directory, where it is absent. The subsequent parent-checkout validation correctly checks the actual Mathlib root. The fresh cache is not a from-source Mathlib rebuild. Stylistic and deprecation warnings remain. Raw-log equality, evidence sealing, external review and geometric identification remain outstanding. No whole-paper acceptance claim.
