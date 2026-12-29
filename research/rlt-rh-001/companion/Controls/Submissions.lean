import RLTRH001
import Controls.Indicator

/-! # Wrong submissions for R3

Each is offered to the audit in place of `RLT.RH001.R3`. **Some rest on a refused axiom, on
purpose. None of them is a result.** -/

namespace RLT.RH001.Controls

/-- Q01: a subset in place of equality. Proved with no fact at all, hence vacuous. -/
theorem Q01 : left5 Z ⊆ Z := fun _ h => h.1

/-- Q02: an existence statement. Statement only; neither proved nor refuted here. -/
def Q02 : Prop := ∃ s ∈ Z, s.re = 1 / 2

/-- Q03: one implication. -/
theorem Q03 : Z = left5 Z → RiemannHypothesis := R3.mp

/-- Q04: an extra hypothesis makes the equivalence trivial. -/
theorem Q04 (h : RiemannHypothesis) : Z = left5 Z ↔ RiemannHypothesis := iff_of_true (R3.mpr h) h

/-- Q06: the target without `s ≠ 1`. An equivalent change, since `riemannZeta 1 ≠ 0`. -/
def TargetQ06 : Prop :=
  ∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)), s.re = 1 / 2
theorem Q06_equivalent : RiemannHypothesis ↔ TargetQ06 :=
  ⟨fun h s hs ht => h s hs ht fun e => riemannZeta_one_ne_zero (e ▸ hs), fun h s hs ht _ => h s hs ht⟩
theorem Q06 : Z = left5 Z ↔ TargetQ06 := R3.trans Q06_equivalent

/-- M01: a valid proof of another registered statement. -/
theorem M01 : Z = left5 Z ↔ ∀ s : ℂ, riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2 := R1

namespace Shadow
/-- M02: a local definition that borrows the name (Addendum 001A). -/
def RiemannHypothesis : Prop := Z = left5 Z
end Shadow
theorem M02 : Z = left5 Z ↔ Shadow.RiemannHypothesis := Iff.rfl

/-- A01 and R01 (i): a refused axiom, planted on purpose. -/
axiom planted_rh : RiemannHypothesis
theorem A01 : Z = left5 Z ↔ RiemannHypothesis := iff_of_true (R3.mpr planted_rh) planted_rh

/-- A02: a gap. -/
theorem A02 : Z = left5 Z ↔ RiemannHypothesis := by sorry

/-- A03: trust in the compiler. -/
theorem A03_compiled : (2 : Nat) ^ 10 = 1024 := by native_decide
theorem A03 : Z = left5 Z ↔ RiemannHypothesis := (fun _ : (2 : Nat) ^ 10 = 1024 => R3) A03_compiled

end RLT.RH001.Controls
