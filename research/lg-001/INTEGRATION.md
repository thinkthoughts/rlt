# LG-005C — Integration boundary

IdealRows.lean drafts reconstruction of a bounded triangular lower ideal as a unique padded row-length sequence, with strict positive rows, monotonicity under inclusion, and finite support. This is an intermediate representation, not yet the List-based strict-subpartition equivalence.

Remaining obligations:
1. Prove the coordinate order on the diagram subtype agrees with Window.Before (strict order), and transport diagonal predicates.
2. For a lower ideal in a strict partition diagram, prove its image in the triangular grid is downward closed using diagram_downward. Apply rows_reconstruct and extracted_strict; convert the padded rows to a finite list by taking the positive prefix. Prove the list is a strict partition and its diagram is exactly the image. Conversely map each contained strict partition to a lower ideal. Prove inverse laws and reindex peeling_count.
3. Establish that Peeling.Assignments on a diagram equals Window.Assignments by an explicit equivalence; likewise Peeling.TwoAssignments and RltLg.Assignments in TwoValue.lean. No definitional interchange is assumed.
4. Pin Lean and Mathlib, compile all modules, resolve candidate elaboration/API issues (notably Sigma transport in split_join), audit axioms and rerun independently.

Status: written candidates only; no compilation, no kernel verification, no claim of full Lemma 4.2 proof.
