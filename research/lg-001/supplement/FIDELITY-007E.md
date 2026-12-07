# LG-007E — Statement fidelity review

December 7, 2026. Source: supplied draft, Grandpa Rick and Clio Vega, *Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian*, §§1, 2, 4. PDF byte identity remains unconfirmed. Mathematical candidate 176e91e6a9bdfef516439966e49e882186cc7b49; frozen comparison dbc578fc30251d3eea3e7a3993ec22db34dfc2a0.

## Written declaration comparison

A lexical comparison of 149 original named declaration headers against the repaired files found 145 unchanged, four with explicit complement subtype annotations (Peeling.glue, glue_valid, cut_glue; Recursion.upperOrderEquiv), and one added private theorem PartitionLists.toList_get. This is a source-header comparison, not an elaborated type or definition-value equality proof. The original candidate did not fully elaborate; no claim of equality of two successfully compiled environments.

## Paper-to-formalization correspondence

- §1 shifted diagram: Window.Diagram uses zero-based row indices, positive strictly decreasing parts via StrictPartition, and exclusive upper column endpoint equivalent to the paper's inclusive endpoint. Before is strict product order. height uses max of part + twice zero-based row index; chain_length_le and height_staircase supply upper bound and attainment for nonempty strict partitions.
- §2 N: Window.Valid enforces range 1 through 2*j-1, strict order and even diagonal; N counts the subtype of such maps. For j≥1 this is the paper's counting function. Natural subtraction at j=0 is an extension, not required by the source.
- Lemma 2.1(a): N_pos_iff gives 0 < N k j iff (height k+1)/2+1 ≤ j for nonempty strict k; natural division gives ceiling(height/2). N_mono is stronger than consecutive monotonicity. N_empty handles the separate empty case.
- Lemma 2.1(b): OrdinaryValid omits parity and uses 1..n; ordinary_pos_iff, ordinary_mono and ordinary_empty give the corresponding strict-map statements.
- Lemma 4.1: RltLg.Valid uses 0 and 1 for e and o, strict monotonicity and 0 on D. ThreeChain, BadDiagonal and Isolated encode the obstructions and isolated elements; Free excludes D. lemma_4_1 proves both branches for finite partial orders. diagonal_predecessor handles the shifted upset clause; the explicit 0<c guard prevents natural subtraction at the origin from introducing a false predecessor.
- Lemma 4.2: Subpartitions requires strict q with Diagram q subset Diagram k. idealPartitionEquiv establishes the ideal correspondence; Recursion.lemma_4_2 includes the full partition term. StatementCoverage.lemma_4_2_separated removes that term and adds N k j separately, with j≥1. Fintype and DecidableEq instance parameters implement finite summation; they are not geometric hypotheses. The empty skew factor is one.
- Theorem 1.1, Theorem 1.3, Proposition 4.3, Theorem 1.4 as a statement about Hilbert polynomials, geometric Pieri identification and half-integer results: not established by these modules. Finite interpolation checks cannot establish these identifications.

Review disposition: scoped combinatorial correspondence supported by source inspection; independent human review and fresh replay pending. No claim of whole-paper fidelity or acceptance. Export key elaborated theorem types for review using Statements007E.lean.
