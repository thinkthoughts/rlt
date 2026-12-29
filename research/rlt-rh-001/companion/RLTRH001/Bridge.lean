import RLTRH001.Basic

/-!
# RLT-RH-001: R2 and R3

R3 is the instance of R4 at Mathlib's `riemannZeta`. The two facts about ζ are existing Mathlib
theorems. R3 is an equivalence of two statements and proves neither of them.
-/

namespace RLT.RH001

/-- N1 for ζ, by Mathlib's `riemannZeta_ne_zero_of_one_le_re`. -/
theorem zeta_N1 : N1 riemannZeta := fun _ hs => riemannZeta_ne_zero_of_one_le_re hs

/-- N2 for ζ, by Mathlib's `riemannZeta_eq_zero_iff_of_re_nonpos`. -/
theorem zeta_N2 : N2 riemannZeta := fun _ hs => riemannZeta_eq_zero_iff_of_re_nonpos hs

/-- R3: the paper's projection form is equivalent to Mathlib's `RiemannHypothesis`.
This is an equivalence of two statements. It asserts neither of them. -/
theorem R3 : Z = left5 Z ↔ RiemannHypothesis := R4 riemannZeta zeta_N1 zeta_N2

/-- R2: the strip form is equivalent to Mathlib's `RiemannHypothesis`. -/
theorem R2 :
    (∀ s : ℂ, riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2) ↔ RiemannHypothesis :=
  R1.symm.trans R3

end RLT.RH001
