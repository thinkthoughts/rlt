# RLT-LG — External reviewer guide

Status: fresh project replay and evidence publication PASS; external review pending (December 7, 2026).

## What to review

Source paper: Grandpa Rick and Clio Vega, *Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian*, 14-page draft shared by Robin Langer. The PDF is not redistributed; its byte digest has not been independently confirmed.

- [Seven core Lean modules](lean/) and [supplementary eighth module](supplement/StatementCoverage.lean).
- [Exact mathematical source candidate](https://github.com/thinkthoughts/rlt/tree/176e91e6a9bdfef516439966e49e882186cc7b49/research/lg-001).
- [Source inventory and permitted axioms](supplement/audit-007c-manifest.json).
- [Public declaration audit](supplement/Audit007C.lean), [environment audit](supplement/Audit007D.lean), [name-specific validator](supplement/validate_007d.py).
- [Statement fidelity review](supplement/FIDELITY-007E.md) and [elaborated statement export](supplement/Statements007E.lean).
- [Fresh replay procedure](supplement/replay_007f.sh), [reported result](supplement/REPLAY-007F-4.md), and [development-to-fresh comparison](supplement/CORRESPONDENCE-007F-5.md).
- [Computational replay](supplement/REPLAY-007F-2.md).
- [Evidence sealing candidate](supplement/seal_007g.py). Raw declaration-specific logs are published in the [pinned evidence package](https://github.com/thinkthoughts/rlt/tree/ef4a99aa58a9c7a94dca1befa6a72db6a81031de/research/lg-001/evidence/007g). All 25 evidence files passed SHA-256 verification before publication. Manifest digest: `e560859d560f39a11998d88dfee32ff316c4f1a3bc5e4a95c52e21ba67527ed9`.

## Reported verification

Eight mathematical modules freshly compiled with Lean 4.34.1 and a separately obtained Mathlib cache pinned at d13f23b723b8a846827a245b89c10fc7d3f11612. Nine dependency source identities matched. 149 public declarations and 373 total environment declarations satisfied the axiom policy (propext, Classical.choice, Quot.sound only). Fourteen elaborated statement exports and public axiom reports matched development output; sorted environment reports also matched. 755 finite computational check instances passed on the actual committed scripts. These are operator-reported results from the same VPS, not external replication or a full source build of Mathlib.

## Remaining mathematical obligations

1. Theorem 1.1(a): establish the geometric Hilbert function identification with parity-constrained weak order maps, including the relevant standard monomial/LS path and bond conventions. This is not proved by the finite counting scripts.
2. Theorem 1.1(c): establish the corresponding order-polytope lattice identification, integrality and counting correspondence.
3. Theorem 1.1(b): formalize or precisely import the applicable Ehrhart–Macdonald reciprocity theorem, identify interior lattice points with the strict parity-constrained maps, and connect to the geometric Hilbert polynomial.
4. Proposition 4.3 and Theorem 1.4: transfer the established combinatorial recurrence and positivity window to the signed Hilbert polynomial after proving the identification; polynomial extension requires a polynomial identity argument. The OG analogue in Theorem 1.3 has a separate classical identification.
5. Geometric K-theoretic Pieri coefficient correspondence and half-integer results remain separate obligations. No claim of their formal verification.

## Proposed common certification methodology

Record separately: (1) exact specification and interpretation; (2) checked proof and axiom dependencies; (3) dependency/source identity and binary provenance; (4) reproducible execution and evidence comparison; (5) external review and explicit unresolved obligations. A successful gate must not silently imply success of another. Proposed for discussion with dm3-lab and PHAT; no affiliation or agreed collaboration asserted.

Review invitations: challenge the theorem correspondence, inspect the proof and counting definitions, replay on an independent environment, identify any hidden assumptions, and propose reusable verification record formats. Acceptance remains PENDING.
