# RLT-PDE-003B — finite expression correspondence candidate

Status: CANDIDATE_REGISTERED; kernel execution and acceptance PENDING.

FloatLib pin cae852a3ad458573386ec4574c0a46960fb5ac30; Lean 4.36.0; Mathlib fc4f59e577feb1a4956671bc04ac18aaaf8cd842, as in PDE-002.

The generator imports the unchanged 003A Fraction oracle. Inventory: 125 ordered coefficient triples from (-2,-1/2,0,1/2,2), eight ordered intervals (including singleton, zero-touching, negative, positive, crossing and non-dyadic endpoints), 1000 cases. Each case has two expanded endpoint equalities, two completed-square endpoint equalities, two closed attainment conjunctions (membership and evaluated value), and eight fixed-grid endpoint equalities at bits 0,1,3,8. Total 14000 declarations, each with a separate axiom report. These are finite propositions, not a universal containment proof.

The expanded expression uses FloatLib powNat for the square, not two independent factors. Completed-square shift and offset are rational constants computed in Python; their algebraic relationship to the original coefficients is not yet certified by this generator. Witness equalities and endpoint equalities do not by themselves establish global extrema or universal enclosure soundness. A separate algebraic identity and containment proof phase is required before stronger claims. No SymLean integration yet.

First run deterministic generation and compile a bounded smoke module covering representative convex, concave and linear cases before any full inventory compilation. Record exact module bytes, toolchain identity, exit status and declaration-specific axioms; allowed subset propext, Quot.sound, Classical.choice. Do not retrieve bulk logs or exports into conversational context. Full replay may be batched after the smoke gate.
