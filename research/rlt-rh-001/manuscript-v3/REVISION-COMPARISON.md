# Version 3: revision comparison

2026-12-31. **FROZEN PUBLICATION CANDIDATE, revision 2. Final acceptance: PENDING. Unregistered and undeployed.** Base: `main` at `deb7485f1ee8e0cc8119ec158bdd59569ef3f939`.

| File | Content |
|---|---|
| [rh_invariance_projection_v3.tex](rh_invariance_projection_v3.tex) | version 3 source |
| [rh_invariance_projection_v3.pdf](rh_invariance_projection_v3.pdf) | version 3, 12 pages |
| [v2-v3-marked.pdf](v2-v3-marked.pdf) | version 2 to 3 marked up by latexdiff 1.4.1a: additions in blue sans serif, deletions in small red type |
| [supplementary/](supplementary/) | developer Lean checks, separate from S6 acceptance; committed first, at `ff1381936689254d32b8ccafcd48d2c5fdf80c1b` |
| [SHA256SUMS](SHA256SUMS) | manifest: digests of every other file in this folder |

Versions 1 and 2 stay in [../sources/](../sources/) with their sealed digests. Version 2 remains the source of record for R0 to R4.

## Version 2 to version 3

| Version 2 | Version 3 | Change |
|---|---|---|
| Empty author field | Byline | Dan Hawkley, with a footnote naming Claude and ChatGPT assistance |
| Abstract | Abstract | R3, the bridge, idempotence and verification status added; the "correspondence task" sentence replaced |
| 1 Introduction | 1 | "The main result here is" became "The selection form in Section 4 is"; a paragraph and a table of support per result added |
| 2 Definitions | 2 | **text unchanged**; Definitions 2.1 to 2.3 keep their numbers |
| 3 Projection and Complex Constraints | 3 | text unchanged |
| 4 The RH Equivalence | 4 | text unchanged; Proposition 4.1 keeps its number |
| – | **5 Idempotence and the RH-Specific Fixed Point** | new, from Math Note 01 |
| – | **6 The Bridge to Mathlib's `RiemannHypothesis`** | new: target, N1 and N2, R4, the effect of dropping either registered premise, R3 |
| 5 Prime Factorization and the Euler Product | 7 | text unchanged |
| 6 Symmetry of Nontrivial Zeros | 8 | text unchanged; "Section 4" is now a live reference |
| 7 Prime-Exclusion Products | 9 | text unchanged; Lemmas 7.1 and 7.2 are now 9.1 and 9.2 |
| 8 A Separate Normalization Reference | 10 | text unchanged |
| 9 Formal Correspondence and Reading-Point Records | **11 Source Registration and Formal Correspondence** | replaced: the six prospective items are answered one by one |
| – | **12 Independent Verification Results** | new, from S6 and S7-R1 |
| – | **13 Retained Verification Limitations** | new, 18 items |
| – | **14 Reproducibility** | new |
| 10 Conclusion | 15 | rewritten around the completed correspondence |
| – | **Attribution** (unnumbered) | new: author's responsibility, and the contributions of Claude and ChatGPT |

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

## Review draft to first candidate

The review draft is commit `811c660908d61d35512c291d97021e34e3ad41ea`. The author's decisions of 2026-12-31 led to these changes.

| Decision | Change |
|---|---|
| Keep Remark 6.2 | text unchanged |
| Keep the independence disclosures | kept in 12.1 and in Section 13, item 17, which now also says that the operator is the author; item 18 updated |
| Byline and AI attribution | author line, footnote, PDF metadata and Attribution section |
| Rename Section 6.3 | now "Dropping either registered premise can break the general bridge"; its closing text says that a premise is dropped whole, and how this fits with Remark 6.2 |
| Preserve N1 and N2 | Section 6.2 unchanged, N2 as the full biconditional |
| External RH reference | item 5 names it as a separate research record by Levent Alpöge with Claude, pinned at a fork commit, unused and unassessed |
| Shared AI authorship | item 17 now says shared Claude assistance |
| Exporter dependency | 12.1 and item 10: native Lean checks declarations directly; OxiLean and Nanoda both read files from Lean's exporter; all three depend on Lean's elaborator and Mathlib. Item 11 notes that the audit reads the exports too |
| Scratch Lean checks | preserved in `supplementary/`, restated in their own namespace and rerun; cited in Section 1, item 3 and Section 14 as developer evidence |
| Draft marker | removed from the title page, so that the reviewed bytes can be the published bytes |

## First candidate to revision 2

The first candidate is commit `7151c2cd05d50e02b15ac99fd14468ae21da5bba`, preserved in this branch's history. Its manifest has SHA-256 `39d16b0937c1a6294cb771099f6462f56544b11ef5a6fb8839ec876e9fad690b` and its PDF `882ef3c5e4a33e1702970b974e72ec15fe16eb0c41936efc75ce17fbf8fd5080`.

The author confirmed the byline and author responsibility, and supplied the wider account of ChatGPT's assistance. Three passages changed; Sections 1 to 12, 14 and 15 are byte-identical in the LaTeX source.

| Passage | Change |
|---|---|
| Attribution | ChatGPT's assistance now includes Math Note 01, the S7 source registration and regression review, and the editorial review of version 3, conducted independently of Claude; a new paragraph separates AI-assisted review from independent machine verification |
| Section 13, item 17 | the same S7 and Math Note 01 assistance, with the same distinction |
| Section 13, item 18 | names the editorial review; "has no acceptance record of its own" became "Any review or acceptance of this version is recorded separately from S6 and S7-R1", which stays true after acceptance |

## For the final reviewer

1. Read Sections 5, 6 and 11 against `Defs.lean`, `Basic.lean`, `Bridge.lean` and `Controls/Indicator.lean`.
2. Read Sections 12 and 13 against both acceptance records, looking for any limitation dropped or softened.
3. Judge Remark 6.2 as a reading of the accepted proof. It is outside the twelve statements.
4. Record the verdict in a separate file. This candidate asserts none.

Registration comes afterwards, as its own reviewed change: a new entry in `sources/registry.yaml` alters the registry digest pinned in the binary and the golden inventory counts.

## Drafting checks

Developer checks made while drafting. They add nothing to the S6 or S7-R1 acceptances.

- The text of every section marked unchanged was compared with version 2 by script.
- The short build commands of Section 14 were run at `e558a76`: statement seals matched and `lake build` succeeded.
- Theorem 5.1, Corollary 5.2, Remark 5.3 and Remark 6.2 passed one native Lean run; see [supplementary/](supplementary/).
- The PDF was built twice with identical bytes: `SOURCE_DATE_EPOCH=1798779600 FORCE_SOURCE_DATE=1 latexmk -pdf rh_invariance_projection_v3.tex`. Other TeX installations may give other bytes.

Prepared by Claude (Anthropic) at the direction of Dan Hawkley.
