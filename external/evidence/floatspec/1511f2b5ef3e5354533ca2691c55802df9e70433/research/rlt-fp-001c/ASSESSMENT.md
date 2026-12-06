# RLT-FP-001C — Assessment

Status: **PENDING**: independent VPS replay and RLT review are still required. This document records what the module establishes, how it overlaps with existing libraries, its limitations, and a recommendation for an upstream contribution.

## 1. What is established (in this workspace replay)

| Gate | Result |
|---|---|
| R0 pins | `lean-toolchain`, `lake-manifest.json`, `lakefile.lean` hashed; Lean 4.34.0-rc2 (`6a10ac8c`) |
| R1 upstream unchanged | PASS: zero tracked differences from `158263e9` outside `research/`, zero untracked upstream files |
| R2 source hygiene | PASS |
| R3 prerequisites | PASS: `FloatSpec.src.Prop.Sterbenz`, `FloatSpec.src.Prop.Relative` (3061 jobs) |
| R4 module compile, warnings as errors | PASS |
| R5 elaborated statements | regenerated to `.build/evidence/statements.txt` (21 research + 8 upstream entries) |
| R6 axiom policy | PASS: exactly the 31 names in `expected_declarations.txt` (23 research, 8 upstream consumed), each once, each within `{propext, Classical.choice, Quot.sound}` |
| R7 source hashes | regenerated to `.build/evidence/source.sha256` |
| R8 reference comparison | PASS: statements, axioms, source hashes and pins byte-identical to committed `reference/` |

Mathematical content, in one sentence: under Sterbenz's hypothesis on the rounded operands, the computed difference's error equals `(x̃ − x) − (ỹ − y)` exactly (`C07_total_error_eq_operand_error`). Consequently, given relative operand-error bounds `u`, the relative error of `∘(∘x − ∘y)` against `x − y` has the upper bound `u·κ`, where `κ = (|x|+|y|)/|x−y| ≥ 1` (C04, C07). κ scales this *upper bound*; the actual error is the operand-error term itself, which can be anywhere from 0 (e.g. when the two operand errors cancel) up to the bound. C08 shows the bound reaches past `u`: relative error `2·u_ro` (C08a) and `1` (C08b), each with an exact subtraction, both within the corresponding `u_ro·κ`.

## 2. Existing-library overlap (inspected before writing new declarations)

| Target | Existing result | Relationship |
|---|---|---|
| C01 | Mathlib `sub_sub_sub_comm` | identical content; C01 is a named restatement proved by that lemma |
| C02 | Mathlib `sub_sub_sub_comm` + `abs_sub` | two-line corollary |
| C03, C04 | standard numerical-analysis fact (the relative-error upper bound for a difference is the operand bound times κ) | elementary; no novelty claimed |
| C05 | FloatSpec `sterbenz` (`Prop/Sterbenz.lean`, from Flocq `Sterbenz.v`) + `Generic_fmt.generic_format_roundR` | direct instantiation at rounded operands |
| C06 | FloatSpec `Generic_fmt.roundR_generic` (Flocq `round_generic`); Flocq `examples/Triangle.v` lemma `ab_exact` proves `round_flx (a-b) = a-b` by the same two-step argument for already-representable `a`, `b` | the composition already exists as an example-local Flocq lemma; FloatSpec has no library-level counterpart; `Prop/Div_sqrt_error.lean` and `Pff/Pff2Flocq.lean` apply `sterbenz` inline |
| C07 | FloatSpec `relative_error_FLX_ex`, `relative_error_N_FLX`, `relative_error_FLT_ex`, `relative_error_N_FLT` supply operand bounds | the end-to-end statement (rounded operands → exact subtraction → error vs. original operands) has no counterpart in FloatSpec `src/` or Flocq `src/` at the inspected baselines |
| C08 | none found | concrete kernel-checked witness |
| — | FloatSpec `Pff.Sterbenz` | a separate Pff-model (`Fbounded`) statement; independent of the generic-format chain used here |
| — | FloatSpec `ErrorBound/{Types,RExpr,MakeRounding,Absolute,Compose}.lean` | one-line placeholder files (commit `26eef9c6`, "Scaffolding Error Bound Analysis"); this is the natural home for C07-style composition |

Search scope: `grep` across FloatSpec `FloatSpec/src` at `158263e9` and Flocq `src/` + `examples/` at `7aab8f55`. Mathlib was consulted only for C01/C02. VCFloat, Gappa and the FloatSpec `docs/vcfloat_integration` notes were outside this pass; they cover rounding-error composition and should be checked before any novelty statement about C07.

## 3. New public declarations

Namespace `RLTFP001C` (research module only): the C01–C08 declarations listed in SPEC.md, the helper bounds `FLX_operand_bound`, `FLX_N_operand_bound`, `FLT_operand_bound`, the definition `subCond`, the toy-format helpers (`mag_two_of_one_le_lt_two`, `roundR_toy`, `Znearest_below_half`, `Znearest_above_half`, `toy_round_*`, `toy_u_ro`), and one instance `precThreePos : Prec_gt_0 3`. The instance is an ordinary proved instance (`⟨by norm_num⟩`), scoped to the namespace; it supplies FloatSpec's FLX `Valid_exp`/`Monotone_exp` instances for the C08 format.

## 4. Limitations

1. **Mathematical model only.** Every statement is about `FloatSpec.Core.Generic_fmt.roundR` on ℝ. Relating it to IEEE-754 `binary64`, Lean's `Float`, or hardware requires FloatSpec's `IEEE754/*` bridges and, ultimately, the primitive-level trust boundary recorded in RLT-FP-001's definition-level correspondence assessment. This module adds nothing to that bridge.
2. **Exponent range.** FLX results assume an unbounded exponent. FLT results include the subnormal-capable exponent function and require both *original* operands in the normal range; overflow (an upper exponent bound) is outside FLX/FLT and therefore outside these theorems.
3. **Hypothesis on rounded operands.** C05–C07 assume the Sterbenz ratio for `x̃, ỹ`. A sufficient condition stated on the original `x, y` (e.g. `y/2·(1+u)/(1−u) ≤ x ≤ …`) would be more convenient for users and is a natural follow-up; it was left out to preserve FloatSpec's exact hypothesis form.
4. **One format throughout.** C05, C06 and every C07 theorem, `C07_generic_bounds` included, use a single exponent function `fexp` for both operand roundings and the subtraction. Mixed-format pipelines (operands rounded in one precision, subtracted in another) lie outside the current statements. C01–C04 remain format-agnostic and apply to any approximations `xt`, `yt`, but the exactness step (C05/C06) for a mixed pipeline would need a separate theorem, e.g. Sterbenz in the subtraction format applied to operands known to lie in that format.
5. **Toy-format witness.** C08 uses precision 3 so every rounding step is human-checkable. The phenomenon is precision-independent, but a binary64-sized instance (precision 53) is a separate, unproved statement.
6. **Statement record is pretty-printed.** `reference/statements.txt` uses `pp.fullNames` and `pp.numericTypes`; a reviewer wanting a term-level comparison can rerun `Statements.lean` with `pp.all true`.
7. **Olean hash.** `.build/evidence/olean.sha256` is informative only and stays outside the R8 comparison; `.olean` bytes may differ across machines. Source hashes, the statement record and the axiom report are the R8 comparison points for the VPS replay.
8. **Review revisions (H1–H4).** After RLT source review: limitation 4 now states the single-`fexp` scope precisely (H1); replay evidence is split into a committed `reference/` baseline and regenerated `.build/evidence/`, compared by R8 (H2); R6 enforces the exact expected-name set and rejects duplicates (H3); SPEC and §1 state that κ scales the relative-error upper bound (H4). `Subtraction.lean`, `Audit.lean` and `Statements.lean` are byte-identical to the reviewed versions.

## 5. Recommendation for an upstream contribution

Propose one small, focused PR to `Beneficial-AI-Foundation/FloatSpec` containing the two operation-level lemmas, placed next to `sterbenz` in `FloatSpec/src/Prop/Sterbenz.lean` (or in the empty `ErrorBound/Compose.lean`):

```lean
/-- Rounding fixes a Sterbenz difference (any valid rounding). -/
theorem round_sterbenz_sub (rnd : ℝ → Int) [Valid_rnd rnd] (x y : ℝ)
  (hx : generic_format beta fexp x) (hy : generic_format beta fexp y)
  (hβ : 1 < beta) (h : y / 2 ≤ x ∧ x ≤ 2 * y) :
  roundR beta fexp rnd (x - y) = x - y

/-- Under Sterbenz on the rounded operands, the error of the computed
    difference equals the operand-error term. -/
theorem round_sub_round_error_eq (rx ry rs : ℝ → Int) [Valid_rnd rx] [Valid_rnd ry] [Valid_rnd rs]
  (hβ : 1 < beta) (x y : ℝ)
  (hS : roundR beta fexp ry y / 2 ≤ roundR beta fexp rx x ∧ roundR beta fexp rx x ≤ 2 * roundR beta fexp ry y) :
  roundR beta fexp rs (roundR beta fexp rx x - roundR beta fexp ry y) - (x - y)
    = (roundR beta fexp rx x - x) - (roundR beta fexp ry y - y)
```

Rationale: the first is the library form of Flocq's example-local `ab_exact` and removes the inline `sterbenz` + `roundR_generic` pattern; the second is the minimal reusable statement from which all of C07 follows by `abs` arithmetic and the existing `relative_error_*` theorems. Both use only upstream names and existing hypothesis conventions, add no instances, and each proof is a few lines. C01–C04 should stay in the research module (Mathlib already covers C01/C02), and C08 is better suited to `FloatSpec/Test` or documentation than to `src/`.

Before opening that PR: (a) run the VPS replay and RLT review, (b) check VCFloat/`docs/vcfloat_integration` for an equivalent, (c) follow the upstream `CLAUDE.md` commit-log convention, (d) obtain the maintainers' view on placement (`Prop/Sterbenz.lean` versus `ErrorBound/`).
