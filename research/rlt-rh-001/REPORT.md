# RLT-RH-001: developer report

2026-12-29. **Frozen developer candidate `e558a7640abb811b8ea940d86c0dd0340ba32cf3`. Independent acceptance: PENDING.**

## Result

> `Z = left5(Z)` is equivalent to Mathlib's `RiemannHypothesis`.

This is an equivalence of two statements. **It leaves the truth of RH to other work, and RLT-RH-001 claims no proof of RH.**

```lean
theorem R3 : Z = left5 Z ↔ RiemannHypothesis := R4 riemannZeta zeta_N1 zeta_N2
```

| Statement | Developer result |
|---|---|
| R0: characterising lemmas; versions 1 and 2 agree on `Z` | proved |
| R1: `Z = left5(Z)` ↔ every zero with `0 < Re s < 1` has `Re s = 1/2` | proved, with no fact about zeta |
| R4: the same bridge for every function that satisfies N1 and N2 | proved |
| R2: the strip form ↔ `RiemannHypothesis` | proved |
| R3: the correspondence | proved, without hypotheses |

**RH is not assumed.** R4 covers functions whose zeros leave the critical line, such as the indicator of T ∪ {1/4}. The audit found `riemannZeta` and `RiemannHypothesis` absent from all 8,085 constants under R4. R3 is R4 applied to `riemannZeta` with two existing Mathlib theorems.

Axioms: `propext`, `Classical.choice`, `Quot.sound`, compared by statement with Lean's own.

## Verification

Lean 4.37.1, Mathlib `58f6e1a`. One cloud machine, developer run 2, from a clean build of the project over Mathlib's published cache. Evidence: [evidence/](evidence/), sealed.

| Check | Result |
|---|---|
| OxiLean 0.1.7, accepted source pin | 59,745 of 59,745 records verified |
| Nanoda, accepted source pin | 61,897 of 61,897 declarations verified |
| Statements against the frozen Mathlib-only challenge | 12 of 12 identical |
| Other challenge records | 54,370 of 54,370 agree, bound names aside |
| Controls | **33 of 33** as predicted |
| Supplementary: `lake comparator --paranoid` | accepted by all six checkers it runs; run without its sandbox |
| Supplementary: OxiLean strict comparison | **NOT ESTABLISHED**: five records differ in names of bound variables only ([Addendum 001B](amendment-001/ADDENDUM-001B.md)) |

Run 1 matched 17 of 33 because of faults in the runner. It is preserved in [developer-run-1/](developer-run-1/). Both runs gave byte-identical exports.

## For the reviewer to decide

1. **Addendum 001A.** The registered M02 fixture was impossible, since proving it would prove RH. I replaced it before the control runs.
2. **Addendum 001B.** Runner corrections between the two runs; Lean sources, fixtures and predictions stayed the same.
3. **R01.** Its clean-axiom half uses a stand-in statement. A clean-axiom proof of RH exists only in the external development.
4. **The strict OxiLean verdict** above.

## Limits

- **The accepted RLT-RV adapter ran out of memory on the full export**, on a machine with 8 GB. OxiLean itself needs about 1.1 GB. Acceptance through the adapter needs a larger machine or a separately reviewed change to RLT-RV.
- As predicted, that adapter reports `VERIFIED_PASS` for both planted defects, A04 and A05. RV-DEV-017 and RV-DEV-018 stay open, and full assurance waits for them.
- `tools/audit.py` was written for this work and has had no independent review. It checks statements, axioms and dependencies, and leaves proofs to the engines.
- All engines read exports from one exporter. Fidelity of the export to the source rests on Lean.
- The five interpretations were confirmed by the author. That is separate from kernel acceptance.
- `riemannZeta` is Mathlib's total function, with an assigned nonzero value at 1, outside the strip.
- The external RH proof was neither built nor used. RLT's kernel, source registry and scripts are unchanged.

**RLT regression.** `cargo test --release` on this branch: 414 passed, 0 failed ([log](rlt-tests.txt)). Every change against `main` is a new file under `research/rlt-rh-001/`. `scripts/verify.sh` was left unrun.

**Fresh clone.** Seals, build and the solution export digest were reproduced once more from a new clone of the candidate, on the same machine.

**Attribution.** Lean sources, tools and report by Claude (Anthropic), directed by Dan Hawkley. Mathematical corrections in Amendment 001, §2: Dan Hawkley. The external RH proof was also made with Claude, so a reviewer should treat the two as sharing AI authorship.
