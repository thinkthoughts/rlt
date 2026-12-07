# RLT-LG-002 — Statement audit (initial)

Source: Grandpa Rick and Clio Vega, *Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian*, supplied 14-page draft.
Local PDF SHA-256 independently checked: 2ec9ae9f54f009007aea4925caa1f3083118b80e506170ec42fc03e6e56464ed.

## LG-F01 — Shifted diagram (sections 1–2)
A strict partition k has positive strictly decreasing parts. For zero-based row a, boxes satisfy 0 <= a < length(k), a <= b < a+k[a]. Order is coordinatewise; diagonal means a=b. Use the empty diagram for the empty partition. Row-major order is a linear extension, not the poset order itself.

## LG-F02 — Chain length and Lemma 2.1
For nonempty k, r = max_a(k[a]+2*a). For empty k define r=0 separately.
For j >= 1 define N(k,j) as the cardinality of strictly isotone maps into integers 1..2*j-1, even on diagonal. For nonempty k prove N(k,j)>0 iff j >= ceil(r/2)+1, and monotonicity. The witness f(a,b)=a+b+2 works because all diagonal values are even. Necessity uses a chain of r boxes beginning at (0,0). Prove existence of this chain and the upper bound on all chain lengths separately. For empty k, N=1 for every j>=1.

## LG-F03 — Lemma 4.1
For arbitrary finite poset P and D subset P, V counts strictly isotone maps to {0<1} sending D to 0. It vanishes if a three-element chain exists or an element of D is not minimal. Otherwise V=2^i, where i counts isolated elements outside D. Empty P gives V=1. Proof target: bijection with Boolean assignments on isolated elements outside D. For shifted-diagram upsets, additionally prove diagonal (c,c) is nonminimal iff its predecessor (c-1,c) belongs to the upset, treating c=0 separately (no predecessor).

## LG-F04 — Lemma 4.2
For j>=1, N(k,j+1) = sum over strict subpartitions rho contained in k (including k itself) of V(D(k) minus D(rho)) * N(rho,j).
Proof target: bijection between counted maps and dependent pairs of maps obtained by cutting at 2*j. The lower fiber is an order ideal; prove the ideal/strict-subpartition correspondence. The upper two values 2*j and 2*j+1 correspond to 0 and 1, with the correct parity constraint. Include empty upper and lower fibers.

## Dependency boundary
F01–F04 require no Demazure character formula, LS paths or Ehrhart reciprocity. The identification with geometric Hilbert polynomials in Theorem 1.1 requires additional results and statement correspondence. Table 1 reconstruction in LG-001 depends on the proposed weak-map formula and polynomial degree bound; agreement is not an independent proof of that formula.

## Acceptance
Source fingerprint: PASS. Initial statement mapping: recorded. Formal definitions, Lean proofs, compilation, axiom audit, independent replay: PENDING. This is a specification, not a kernel verification. No original agent source code was inspected.
