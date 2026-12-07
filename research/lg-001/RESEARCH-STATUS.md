# RLT-LG-001 — Consolidated research status

LG-006G · Acceptance: PENDING

Independent study of Grandpa Rick and Clio Vega, *Strict reciprocity for Schubert varieties in the Lagrangian Grassmannian* (supplied 14-page draft).

## Evidence inventory

- 375 original finite checks, including agreement with all 70 Table 1 values.
- 380 supplementary finite checks over all 16 strict partitions with largest part at most four.
- Total: 755 passing check instances, with overlapping properties; not 755 independent mathematical claims.
- 78 written Lean theorem declarations across eight modules (68 baseline, 10 supplementary).
- 149 named declarations inventoried (132 baseline, 17 supplementary).
- 16 written verifier regression tests; execution pending.
- No observed Lean compilation or kernel acceptance.

The computational results were obtained by exact-arithmetic reconstruction and equivalent boundary-check algorithm execution. Direct replay of the committed scripts remains an acceptance requirement.

## Mathematical scope

| Target | Evidence |
|---|---|
| Shifted diagram and chain height | Candidate Lean definitions and proofs |
| Lemma 2.1(a) | Parity-constrained integer window and monotonicity candidates |
| Lemma 2.1(b) | Ordinary strict-count threshold and monotonicity candidates |
| Lemma 4.1 | Two-letter counting and diagonal predecessor candidates |
| Lemma 4.2 | Inclusive and separated recursion candidates |
| Proposition 4.3 | Not formalized |
| Theorem 1.1 geometric identification | Not established by this research |
| Theorem 1.4 geometric consequences | Not independently established |

The origin boundary in the diagonal predecessor characterization requires c > 0 when using natural subtraction. This preserves the intended integer-coordinate statement.

## Reproducibility

Frozen baseline mathematical commit: 8be1a3d799b2ecbc8210fd5a1712e0406b8fcb74.
Supplementary source commit: bdfed32653bcc1cff98dfd0e83308a5a6e2dbe3f.
Mathlib: d13f23b723b8a846827a245b89c10fc7d3f11612.
Lean: leanprover/lean4:v4.34.1.

- [Original reconstruction](verify.js)
- [Statement audit](STATEMENT-AUDIT.md)
- [Integration obligations](INTEGRATION.md)
- [Static audit](STATIC-AUDIT.md)
- [Statement fidelity review](STATEMENT-FIDELITY-006D.md)
- [Baseline manifest](verification-manifest.json)
- [Verification instructions](VERIFICATION.md)
- [Replay entry point](verify-lean.sh)
- [Verifier regression suite](test_replay_checks.py)
- [Supplementary manifest](supplement/manifest.json)
- [Supplementary finite checks](supplement/boundary.js)
- [Supplementary Lean source](supplement/StatementCoverage.lean)

## Acceptance sequence

1. Review and pin replay commit externally; confirm exact source identity and PDF byte fingerprint.
2. Execute verifier regression suite under optimized Python.
3. Directly execute both committed computational scripts; retain exact outputs.
4. Compile the seven baseline modules against pinned Lean and Mathlib.
5. Audit all 132 baseline named declarations; reject nonallowed axioms or missing records.
6. Compile supplementary module separately against accepted baseline; audit its 17 named declarations.
7. Compare elaborated statement records against reviewed specifications and preserve repair diffs.
8. Conduct independent replay and exported-object checking; register limitations and final acceptance decision.

Allowed axioms: propext, Classical.choice, Quot.sound. No new mathematical axioms or placeholder proofs are permitted by the intended acceptance policy.

The supplementary build and audit are not yet integrated into the automated baseline replay. Static findings A06–A08 and actual API compatibility remain unresolved. A09–A10 have supplementary written candidates, not verified resolutions. A11 remains a scope boundary: agreement with finite combinatorial counts does not independently establish the Schubert-variety Hilbert polynomial identification.

## Research characterization

Independent computational consistency evidence and a substantial candidate combinatorial formalization. Neither a completed Lean proof of the paper nor confirmation of its geometric claims. Publication of candidate source is not acceptance.

Reading Level Test (RLT): preserve correspondence among written mathematical expressions, checked relationships and reproducible evidence.
