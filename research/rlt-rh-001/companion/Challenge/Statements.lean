import Mathlib.NumberTheory.LSeries.RiemannZeta

/-!
# RLT-RH-001: frozen challenge

Definitions and statements. This file imports Mathlib only and proves nothing: every `sorry` is
deliberate. The solution restates everything on its own and never imports this file.
-/

namespace RLT.RH001

/-! ## The paper's definitions, version 2 -/

/-- Paper v2, Definition 2.1: `left4(s) := Re(s)`, a map from ℂ to ℝ. -/
def left4 (s : ℂ) : ℝ := s.re

/-- Paper v2, Definition 2.2: zeros of ζ with `0 < Re(s) < 1`. -/
def Z : Set ℂ := {s | riemannZeta s = 0 ∧ 0 < s.re ∧ s.re < 1}

/-- Paper v2, Definition 2.2: `left5(A) := {s ∈ A : left4(s) = 1/2}`, for every `A ⊆ ℂ`. -/
def left5 (A : Set ℂ) : Set ℂ := {s | s ∈ A ∧ left4 s = 1 / 2}

/-- Paper v2, Definition 2.3: `lift5(s)` holds when `left4(s) = 1/2`. -/
def lift5 (s : ℂ) : Prop := left4 s = 1 / 2

/-! ## The readings of version 1, kept for comparison -/

/-- Paper v1: `left5` for `Z` alone, written with `Re`. -/
def left5V1 : Set ℂ := {s | s ∈ Z ∧ s.re = 1 / 2}

/-- Paper v1: `lift5` for a zero in `Z`. -/
def lift5V1 (s : Z) : Prop := (s : ℂ).re = 1 / 2

/-! ## The same shapes for an arbitrary function -/

/-- Zeros of `f` in the open strip. -/
def stripZeros (f : ℂ → ℂ) : Set ℂ := {s | f s = 0 ∧ 0 < s.re ∧ s.re < 1}

/-- Every zero of `f` in the open strip has real part 1/2. -/
def StripForm (f : ℂ → ℂ) : Prop := ∀ s : ℂ, f s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2

/-- The shape of Mathlib's `RiemannHypothesis`, for `f`. -/
def MathlibForm (f : ℂ → ℂ) : Prop :=
  ∀ (s : ℂ) (_ : f s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)) (_ : s ≠ 1), s.re = 1 / 2

/-- N1: no zero with `1 ≤ Re(s)`. -/
def N1 (f : ℂ → ℂ) : Prop := ∀ s : ℂ, 1 ≤ s.re → f s ≠ 0

/-- N2, a biconditional: for `Re(s) ≤ 0` the zeros are exactly the negative even integers. -/
def N2 (f : ℂ → ℂ) : Prop := ∀ s : ℂ, s.re ≤ 0 → (f s = 0 ↔ ∃ n : ℕ, s = -2 * (n + 1))

/-! ## Statements -/

/-- R0: `left4` is the real part. -/
theorem R0_left4 (s : ℂ) : left4 s = s.re := by
  sorry

/-- R0: membership in `Z`. -/
theorem R0_Z (s : ℂ) : s ∈ Z ↔ riemannZeta s = 0 ∧ 0 < s.re ∧ s.re < 1 := by
  sorry

/-- R0: membership in `left5 A`, for every `A`. -/
theorem R0_left5 (A : Set ℂ) (s : ℂ) : s ∈ left5 A ↔ s ∈ A ∧ s.re = 1 / 2 := by
  sorry

/-- R0: `lift5` is the critical-line condition. -/
theorem R0_lift5 (s : ℂ) : lift5 s ↔ s.re = 1 / 2 := by
  sorry

/-- R0 / P02: versions 1 and 2 of `left5` agree on `Z`. -/
theorem R0_left5_v1 : left5 Z = left5V1 := by
  sorry

/-- R0 / P02: versions 1 and 2 of `lift5` agree on `Z`. -/
theorem R0_lift5_v1 (s : Z) : lift5 (s : ℂ) ↔ lift5V1 s := by
  sorry

/-- R1 for any function: the projection equality is the strip form. -/
theorem R1_general (f : ℂ → ℂ) : stripZeros f = left5 (stripZeros f) ↔ StripForm f := by
  sorry

/-- R1: `Z = left5(Z)` says that every zero in the open strip has real part 1/2. -/
theorem R1 :
    Z = left5 Z ↔ ∀ s : ℂ, riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2 := by
  sorry

/-- R1 with `lift5`. -/
theorem R1_lift5 : Z = left5 Z ↔ ∀ s ∈ Z, lift5 s := by
  sorry

/-- R4: the bridge for every function that satisfies N1 and N2. -/
theorem R4 (f : ℂ → ℂ) (h1 : N1 f) (h2 : N2 f) :
    stripZeros f = left5 (stripZeros f) ↔ MathlibForm f := by
  sorry

/-- R2: the strip form is equivalent to Mathlib's `RiemannHypothesis`. -/
theorem R2 :
    (∀ s : ℂ, riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2) ↔ RiemannHypothesis := by
  sorry

/-- R3: the paper's projection form is equivalent to Mathlib's `RiemannHypothesis`.
This is an equivalence of two statements. It asserts neither of them. -/
theorem R3 : Z = left5 Z ↔ RiemannHypothesis := by
  sorry

end RLT.RH001
