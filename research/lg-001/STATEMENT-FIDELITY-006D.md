# LG-006D — Statement fidelity review

Source: Grandpa Rick and Clio Vega, Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian, 14-page draft. Re-read the definitions and Lemmas 2.1, 4.1, 4.2, Proposition 4.3, Theorem 1.4 in the supplied PDF. Candidate mathematical baseline remains 8be1a3d799b2ecbc8210fd5a1712e0406b8fcb74.

## Coverage

| Target | Candidate | Remaining obligation |
|---|---|---|
| Diagram and product order | Window.Diagram, StrictPartition, Correspondence.before_iff_lt | Compile; check exact coordinate correspondence |
| Longest chain | Window.height_attained, chain_length_le, height_staircase | Compile; height is maximum chain cardinality, not number of edges |
| Lemma 2.1(a) | Window.N_pos_iff, N_mono, N_empty | Compile; j >= 1 is paper domain; natural j=0 extension is not a geometric assertion |
| Lemma 2.1(b) | none | Define ordinary strict maps with alphabet 1..n; prove positivity, monotonicity, empty convention |
| Lemma 4.1 general | RltLg.lemma_4_1 | Compile; e=0, o=1; isolated means no distinct comparable element |
| Lemma 4.1 diagonal | none | Prove predecessor characterization for up-sets, guard c>0 |
| Lemma 4.2 | Recursion.lemma_4_2 | Compile; prove full-term separation and explicit empty skew coefficient |
| Proposition 4.3 | none | Polynomial identity conditional on reciprocity, not a geometric proof |
| Theorem 1.4 | none | Conditional integer window after reciprocity; empty partition separate |
| Theorem 1.1 | finite consistency checks only | LS-path, Demazure, Ehrhart and geometric identification not formalized |

## A09: exact boundary

For the paper's zero-based coordinates, (c,c) in an up-set is nonminimal iff c>0 and (c-1,c) belongs to that up-set. At c=0, no strict predecessor exists. Natural subtraction saturates: using (c-1,c) without guarding c=0 makes the Lean translation false, since (0-1,0)=(0,0). This is a translation hazard, not a mathematical counterexample to the paper's integer-coordinate convention.

For c>0, any predecessor (a,b) has a<=b<=c, a<=c, and differs from (c,c), so a<c. The box (c-1,c) lies in the diagram by downward closure from (c,c); it lies above (a,b) and hence is in the up-set. The reverse uses strict product order.

Lemma 2.1(b): ordinary strict maps f to natural numbers with 1<=f(x)<=n. The rank a+b+1 gives a witness if n>=r. A chain of r elements forces the final value >=r. Inclusion of alphabets gives an injection, hence monotonicity. Empty domain has exactly one map even when n=0; nonempty domain has no map when n=0. The paper assumes nonempty kappa for the threshold lemma.

## A10: exact displayed recurrence

Define the full subpartition q=k with reflexive diagram inclusion. Its skew diagram is empty. There is precisely one function on the empty domain and all validity predicates are vacuous, so V(empty)=1. Split the finite sum by removing this unique full subpartition, and commute the factors to match the paper's displayed order. Proper subpartitions use q.val != k; diagram injectivity for strict partitions makes this equivalent to proper diagram containment. For empty kappa the proper sum is empty and the recurrence is 1=1.

No new mathematical source committed by this review. A09/A10 remain open until their named statements compile and pass the same audit policy. A11 remains a permanent scope boundary unless the geometric identification is independently formalized.

## Evidence correction

An earlier static audit described the PDF fingerprint as independently recalculated. This review confirms access to the supplied PDF and its text, not an independent byte-level hash calculation. Treat the registered PDF digest as unconfirmed until a byte-level replay records it.

## Next

Add coverage candidates in a separate supplementary module, then register a new candidate manifest after review. Do not alter the frozen seven-module baseline or count supplementary declarations as verified. Run lightweight verifier regression tests before the pinned Lean build. No VPS or Claude execution used for this review.
