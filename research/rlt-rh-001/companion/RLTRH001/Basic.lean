import RLTRH001.Defs

/-!
# RLT-RH-001: R0, R1 and R4

Nothing here uses a fact about ζ. R4 is stated for every function `ℂ → ℂ`, including functions
whose zeros leave the critical line, so its proof cannot rest on the Riemann Hypothesis.
-/

namespace RLT.RH001

/-- R0: `left4` is the real part. -/
theorem R0_left4 (s : ℂ) : left4 s = s.re := rfl

/-- R0: membership in `Z`. -/
theorem R0_Z (s : ℂ) : s ∈ Z ↔ riemannZeta s = 0 ∧ 0 < s.re ∧ s.re < 1 := Iff.rfl

/-- R0: membership in `left5 A`, for every `A`. -/
theorem R0_left5 (A : Set ℂ) (s : ℂ) : s ∈ left5 A ↔ s ∈ A ∧ s.re = 1 / 2 := Iff.rfl

/-- R0: `lift5` is the critical-line condition. -/
theorem R0_lift5 (s : ℂ) : lift5 s ↔ s.re = 1 / 2 := Iff.rfl

/-- R0 / P02: versions 1 and 2 of `left5` agree on `Z`. -/
theorem R0_left5_v1 : left5 Z = left5V1 := rfl

/-- R0 / P02: versions 1 and 2 of `lift5` agree on `Z`. -/
theorem R0_lift5_v1 (s : Z) : lift5 (s : ℂ) ↔ lift5V1 s := Iff.rfl

/-- R1 for any function: the projection equality is the strip form. -/
theorem R1_general (f : ℂ → ℂ) : stripZeros f = left5 (stripZeros f) ↔ StripForm f := by
  constructor
  · intro h s hs h0 h1
    have hmem : s ∈ stripZeros f := ⟨hs, h0, h1⟩
    rw [h] at hmem
    exact hmem.2
  · intro h
    ext s
    exact ⟨fun hs => ⟨hs, h s hs.1 hs.2.1 hs.2.2⟩, fun hs => hs.1⟩

/-- R1: `Z = left5(Z)` says that every zero in the open strip has real part 1/2. -/
theorem R1 :
    Z = left5 Z ↔ ∀ s : ℂ, riemannZeta s = 0 → 0 < s.re → s.re < 1 → s.re = 1 / 2 :=
  R1_general riemannZeta

/-- R1 with `lift5`. -/
theorem R1_lift5 : Z = left5 Z ↔ ∀ s ∈ Z, lift5 s :=
  R1.trans ⟨fun h s hs => h s hs.1 hs.2.1 hs.2.2, fun h s hs h0 h1 => h s ⟨hs, h0, h1⟩⟩

/-- A negative even integer has negative real part. -/
theorem re_trivial (n : ℕ) : (-2 * ((n : ℂ) + 1)).re < 0 := by
  have h : (-2 * ((n : ℂ) + 1)).re = -2 * ((n : ℝ) + 1) := by simp
  rw [h]
  have : (0 : ℝ) ≤ n := n.cast_nonneg
  linarith

/-- From Mathlib's form to the strip form. Neither N1 nor N2 is needed. -/
theorem strip_of_mathlib {f : ℂ → ℂ} (h : MathlibForm f) : StripForm f := by
  intro s hs h0 h1
  refine h s hs ?_ ?_
  · rintro ⟨n, rfl⟩
    exact absurd (re_trivial n) (not_lt.mpr h0.le)
  · rintro rfl
    simp at h1

/-- From the strip form to Mathlib's form: N1 and N2 place every remaining zero in the strip. -/
theorem mathlib_of_strip {f : ℂ → ℂ} (h1 : N1 f) (h2 : N2 f) (h : StripForm f) :
    MathlibForm f := by
  intro s hs ht _
  have hlt : s.re < 1 := not_le.mp fun hle => h1 s hle hs
  have hpos : 0 < s.re := not_le.mp fun hle => ht ((h2 s hle).mp hs)
  exact h s hs hpos hlt

/-- R4: the bridge for every function that satisfies N1 and N2. -/
theorem R4 (f : ℂ → ℂ) (h1 : N1 f) (h2 : N2 f) :
    stripZeros f = left5 (stripZeros f) ↔ MathlibForm f :=
  (R1_general f).trans ⟨mathlib_of_strip h1 h2, strip_of_mathlib⟩

end RLT.RH001
