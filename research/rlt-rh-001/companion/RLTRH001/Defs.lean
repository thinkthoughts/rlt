import Mathlib.NumberTheory.LSeries.Nonvanishing

/-!
# RLT-RH-001: definitions

Specific to RLT-RH-001 and distinct from earlier RLT uses of `left4`, `left5` and `lift5`.
Source of record: version 2 of the paper, `../sources/rh_invariance_projection_v2.tex`.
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

end RLT.RH001
