# RLT-RH-001, Amendment 001

2026-12-29. **Approved in substance by Dan Hawkley on 2026-12-29; sealed before any companion statement or proof was written.** Amends the registration at `d737f9d9585041fbc6d148c4f1fb8b18611faf06`, whose files and predictions stay unchanged.

| Amended file | SHA-256 |
|---|---|
| REGISTRATION.md | `64085853efdd7a06ff8664fc057aa0be0632673a21dc47122965cb4236cb632b` |
| definitions.json | `615e6d4512b43e2586bfd490ee938ab7445b625ec673e00f1d98eb9a6901adab` |
| controls.json | `0c5b09661ba54cc4465c7248de6afb9a83472078c5edfddd0da9a7b73505e564` |

## 1. Decisions

1. **Source of record:** version 2. Version 1 is preserved as its historical predecessor.
2. **Target:** Mathlib `58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf` (`v4.37.1`), Lean 4.37.1.
3. **Axioms:** `propext`, `Classical.choice`, `Quot.sound`, checked by identity and statement.
4. **Acceptance:** scope-qualified independent replay is permitted. Full RLT-RV assurance acceptance waits for RV-DEV-017 and RV-DEV-018.
5. **Interpretations:** all five in definitions.json are confirmed by the author, at the digest above. They are specific to RLT-RH-001 and distinct from earlier RLT uses of the same names. The Lean namespace is `RLT.RH001`.

Stages S1 to S5 are authorized, stopping at the frozen developer candidate.

## 2. Mathematical correction

**The error.** N2 is registered as a biconditional: for `Re s ≤ 0`, `f(s) = 0` exactly when `s = -2(n+1)` for some natural `n`. A function that satisfies it vanishes at every negative even integer. The registered fixtures `f = 1` and `f(s) = s - 1/4` have no such zeros, so they violate N2. The R03 counterexample `s - 2` violates it too, although N2 is the hypothesis it must keep. Registration §4 repeats the claim about `s - 1/4`; it is corrected here. The R04 counterexample `s + 1` keeps N1 and remains valid; it is replaced for uniformity.

**The correction.** Let `T = { s | ∃ n : ℕ, s = -2(n+1) }`, and let `ind S` be 0 on `S` and 1 elsewhere.

| Zero set | N1 | N2 | `Z_f = left5(Z_f)` | Mathlib form for `f` | Control |
|---|---|---|---|---|---|
| T ∪ {1/2} | holds | holds | true | true | P03 |
| T ∪ {1/4} | holds | holds | false | false | P03 |
| T ∪ {2} | **fails** | holds | true | false | R03 |
| T ∪ {-1} | holds | **fails** | true | false | R04 |

All sixteen entries are to be proved in Lean, not only the final columns.

**D05.** That 1/4 lies in the altered set shows that the altered set differs from its own `left5`. It leaves open whether the altered set differs from `Z`. The control now also requires a point of the strip where zeta is nonzero, with proof.

## 3. Clarifications fixed before implementation

These are Claude's, for Dan's review with the candidate. Details: [controls-amendment.json](controls-amendment.json).

- **R01, A04, A05, M03** receive concrete fixtures. For R01, a clean-axiom proof of RH would need the external development. A stand-in reproduces the same circular pattern on an elementary true statement.
- **Challenge.** One file that imports Mathlib only and restates the definitions itself. The solution never imports it.
- **Dependency audit.** Per declaration, over the export: axioms by statement, every record reached, `riemannZeta` absent under R4, R4 present under R3. It is separate from the engines and from Lean.
- **Fixed statements.** The challenge is committed before the proofs.

## 4. Boundaries

The result is an equivalence, and the truth of RH is outside it. The RLT kernel, the source registry, RLT-RV and the external RH fork stay unchanged.
