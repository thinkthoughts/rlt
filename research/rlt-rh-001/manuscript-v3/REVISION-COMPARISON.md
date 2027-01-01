# Version 3: revision comparison

2026-12-31. **DRAFT FOR AUTHOR REVIEW. Unpublished and unregistered.** Base: `main` at `deb7485f1ee8e0cc8119ec158bdd59569ef3f939`.

| File | Content |
|---|---|
| [rh_invariance_projection_v3.tex](rh_invariance_projection_v3.tex) | version 3 source |
| [rh_invariance_projection_v3.pdf](rh_invariance_projection_v3.pdf) | version 3, 11 pages |
| [v2-v3-marked.pdf](v2-v3-marked.pdf) | version 2 to 3 marked up by latexdiff 1.4.1a: additions in blue sans serif, deletions in small red type |
| [SHA256SUMS](SHA256SUMS) | digests of the files above and of this one |

Versions 1 and 2 stay in [../sources/](../sources/) with their sealed digests. Version 2 remains the source of record for R0 to R4.

## Version 2 to version 3

| Version 2 | Version 3 | Change |
|---|---|---|
| Abstract | Abstract | R3, the bridge, idempotence and verification status added; the "correspondence task" sentence replaced |
| 1 Introduction | 1 | "The main result here is" became "The selection form in Section 4 is"; a paragraph and a table of support per result added |
| 2 Definitions | 2 | **text unchanged**; Definitions 2.1 to 2.3 keep their numbers |
| 3 Projection and Complex Constraints | 3 | text unchanged |
| 4 The RH Equivalence | 4 | text unchanged; Proposition 4.1 keeps its number |
| – | **5 Idempotence and the RH-Specific Fixed Point** | new, from Math Note 01 |
| – | **6 The Bridge to Mathlib's `RiemannHypothesis`** | new: target, N1 and N2, R4, need for each premise, R3 |
| 5 Prime Factorization and the Euler Product | 7 | text unchanged |
| 6 Symmetry of Nontrivial Zeros | 8 | text unchanged; "Section 4" is now a live reference |
| 7 Prime-Exclusion Products | 9 | text unchanged; Lemmas 7.1 and 7.2 are now 9.1 and 9.2 |
| 8 A Separate Normalization Reference | 10 | text unchanged |
| 9 Formal Correspondence and Reading-Point Records | **11 Source Registration and Formal Correspondence** | replaced: the six prospective items are answered one by one |
| – | **12 Independent Verification Results** | new, from S6 and S7-R1 |
| – | **13 Retained Verification Limitations** | new, 18 items |
| – | **14 Reproducibility** | new |
| 10 Conclusion | 15 | rewritten around the completed correspondence |

## Version 1 to version 2, for context

Version 2 extended `left5` from `Z` to every `A ⊆ ℂ` and `lift5` from zeros to every complex number, narrowed version 1's general projection requirement, and stated the finite density lemma for sets of distinct primes. `R0_left5_v1` and `R0_lift5_v1` show that the two readings agree on `Z`. Version 3 changes none of these definitions.

## Where each addition comes from

| Requested content | Version 3 | Record |
|---|---|---|
| Exact correspondence R3 | 6.1, 6.4, Theorem 6.3 | `companion/RLTRH001/Bridge.lean`; ACCEPTANCE.md |
| Idempotence and the fixed-point condition | 5, Theorem 5.1, Corollary 5.2, Remark 5.3 | MATH-NOTE-01.md, sections 2 and 3 |
| N1/N2 bridge and premises | 6.2, 6.3, Theorem 6.1, Remark 6.2 | `Defs.lean`, `Basic.lean`, `Controls/Indicator.lean`; AMENDMENT-001.md, section 2 |
| Source registration | 11 | `sources/registry.yaml`; S7-ACCEPTANCE.md |
| Independent results | 12 | ACCEPTANCE.md; S7-ACCEPTANCE.md |
| Limitations | 13 | ACCEPTANCE.md, S7-ACCEPTANCE.md, REPORT.md, REGISTRATION.md |
| Reproducibility | 14 | REPLAY.md; ACCEPTANCE.md |

## For the author to decide

1. **Remark 6.2 is a new observation.** It reads off the accepted proof that only one direction of N2 is used and that `s ≠ 1` is unused there. The registered premises are stated in full. Keep or remove it.
2. **Items 17 and 18 of Section 13 add disclosures.** They say that the replay operator also directed the work and confirmed the interpretations, that replay by a party outside the project has not been recorded, and that version 3 was drafted with Claude. Section 12.1 defines "independent" accordingly.
3. **The external Lean proof of RH** is mentioned once (Section 13, item 5) as unused and unassessed. Confirm that this is the wording you want in print.
4. **The author field is empty**, as in versions 1 and 2. Supply a byline if you want one.
5. **The date line** reads "Draft for author review". Remove that line on approval.
6. **Registration.** Version 3 has no entry in `sources/registry.yaml`. Adding one changes the registry digest pinned in the binary and the golden inventory counts, so it needs its own reviewed change.

## Drafting checks

Developer checks made while drafting. They add nothing to the S6 or S7-R1 acceptances.

- The text of every section marked unchanged was compared with version 2 by script.
- The short build commands of Section 14 were run at `e558a76`: statement seals matched and `lake build` succeeded.
- Theorem 5.1, Corollary 5.2, the example in Remark 5.3 and the observation in Remark 6.2 also passed a scratch Lean check. That file is outside this repository, and the manuscript continues to describe idempotence as proved by hand.
- The PDF was built twice with identical bytes: `SOURCE_DATE_EPOCH=1798779600 FORCE_SOURCE_DATE=1 latexmk -pdf rh_invariance_projection_v3.tex`. Other TeX installations may give other bytes.

Prepared by Claude (Anthropic) at the direction of Dan Hawkley.
