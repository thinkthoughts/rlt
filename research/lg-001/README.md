# RLT-LG-001 — Independent strict reciprocity checks

Source: *Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian*, Grandpa Rick and Clio Vega, 14-page draft shared by Robin Langer, December 2026. SHA-256 of supplied PDF: `2ec9ae9f54f009007aea4925caa1f3083118b80e506170ec42fc03e6e56464ed`. The draft itself is not redistributed.

## Initial independent reconstruction

Run `node verify.js` (no dependencies). The implementation enumerates parity-constrained maps directly in row-major topological order. It uses BigInt and exact rational Newton interpolation from positive weak-map counts, not the authors' Demazure-character implementation. Table 1 therefore checks numerical consistency with the proposed combinatorial model, not the geometric identification itself.

Observed execution of the same audit function:

```json
{
  "tableChecks": 70,
  "reciprocity": 35,
  "window": 80,
  "coefficients": 126,
  "recursion": 64,
  "status": "PASS"
}
```

Scope: all 70 entries of Table 1; 35 finite reciprocity comparisons; integer-window and monotonicity checks over strict partitions with parts at most 4 and j=1..5; two-letter coefficients for all included ideal complements; peeling recursion for j=1..4. Empty partition included in the latter checks.

## Boundary

These are bounded computational checks, not universal proofs, independent reproduction of the original agents' execution, or verification of the geometric Hilbert-polynomial identification. No Lean kernel claim is made. The next research target is a formal specification and proof of Lemmas 2.1, 4.1 and 4.2, followed by a dependency assessment for Theorem 1.1. Original agent code and notes were not available for this audit. No claim about novelty or publication acceptance is made.

Status: initial finite audit PASS; formalization PENDING.
