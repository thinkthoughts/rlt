# LG-006B — Static adversarial audit

Reviewed baseline 195c94d52d58729f2713c616824d89dbb0af738e (mathematical candidate 8be1a3d799b2ecbc8210fd5a1712e0406b8fcb74). All seven modules and replay entry point inspected. Source PDF independently hashed locally: 2ec9ae9f54f009007aea4925caa1f3083118b80e506170ec42fc03e6e56464ed, matching registration. Lean is unavailable in the audit environment. This is static review, not compiler diagnostics.

## Findings

| ID | Severity | Finding | Required action |
|---|---|---|---|
| A01 | High | Replay compares source to hashes in a mutable manifest but does not compare the manifest's candidate_commit tree or require an externally supplied replay commit. A coordinated change can pass identity checks. | Require expected replay commit and compare source inventory with git objects at the declared candidate commit; reject unexpected files and dirty tracked inputs. |
| A02 | High | Computational output equality uses Python assert, which is disabled by PYTHONOPTIMIZE. | Replace assert with explicit conditional failure; use isolated Python and test optimized execution. |
| A03 | Medium | Evidence directory is described as outside repository but not enforced. | Resolve canonical paths and reject any destination inside source checkout before creating it. |
| A04 | Medium | Toolchain install does not itself enforce the executable selected by elan or PATH; version merely logged. | Invoke elan with explicit toolchain, check version and dependency checkout identity, retain environment evidence. |
| A05 | Medium | Axiom parser checks named theorem entries but not standalone equivalences/instances outside theorem dependencies; no separate leanchecker run. | Inventory public proof-bearing declarations separately and audit them; distinguish Lean elaboration/kernel checking from independent exported-object checking. |
| A06 | High build risk | Peeling.split_join generalizes a cut occurring in dependent proof terms; transport can fail elaboration. | Compile and, if needed, use an explicit transport lemma or a fiberwise reconstruction proof. Preserve theorem statement. |
| A07 | Medium build risk | ShiftedWindow.row_end_mono embeds arithmetic proofs in dependent Fin indices; ensure b.isLt and proof-irrelevance normalization are explicit if omega fails. Similar endpoint and coercion obligations occur in PartitionLists. | Compile, localize failures, use explicit index lemmas rather than weakening assumptions. |
| A08 | Medium build risk | Peeling.peeling_count uses Nat.card_eq_fintype_card and Fintype.card_sigma with locally inferred dependent instances; Recursion.lemma_4_2 relies on Fintype.sum_equiv API and rewriting dependent indices. | Check actual pinned API signatures; use explicit instances and a calc chain if required. |
| A09 | Scope | Lemma 4.1's general cardinality formula is represented, but its last shifted-diagram predecessor characterization is not yet a named theorem. Lemma 2.1(b) (unconstrained strict counts) is not covered by the parity-window module. | Register these as outstanding rather than declaring both complete. |
| A10 | Scope | Recursion.lemma_4_2 is the inclusive-sum formulation; the exact printed separated term is not yet a named theorem. | Prove V(empty)=1 and split the full partition summand; retain the existing inclusive theorem. |
| A11 | Scope | Table 1 interpolation uses positive weak-map counts and a polynomial degree bound, not independent Demazure characters. | Describe the 70 comparisons as consistency checks of the proposed combinatorial model. Do not claim verification of the geometric identification or novelty. |

A01–A03 are concrete replay defects, A04–A05 are acceptance hardening gaps, A06–A08 are untested elaboration risks, A09–A11 are statement/claim boundaries. No counterexample to the intended finite mathematical identities was established by this review. None of the 68 theorem declarations has been compiled here.

## Next gate

LG-006C: repair and adversarially test the replay infrastructure without changing the frozen mathematical source; update statement coverage and audit inventory. Then first pinned build, preserving diagnostics and exact diffs. Acceptance remains PENDING.
