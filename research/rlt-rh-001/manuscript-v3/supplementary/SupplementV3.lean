import RLTRH001

/-!
# RLT-RH-001, manuscript version 3: supplementary developer checks

Separate from the twelve frozen statements, the 33 controls and the S6 acceptance.
Checked natively by Lean against the frozen companion at `e558a76`, which stays unchanged.
-/

namespace RLT.RH001.SupplementV3

/-- Theorem 5.1: `left5` is idempotent on every set of complex numbers. -/
theorem thm_5_1 (A : Set ℂ) : left5 (left5 A) = left5 A := by
  ext s; simp only [R0_left5]; tauto

/-- Corollary 5.2: the fixed points of `left5` are the subsets of the critical line. -/
theorem cor_5_2 (A : Set ℂ) : left5 A = A ↔ A ⊆ {s : ℂ | s.re = 1 / 2} := by
  constructor
  · intro h s hs; rw [← h] at hs; exact hs.2
  · intro h; ext s; exact ⟨fun hs => hs.1, fun hs => ⟨hs, h hs⟩⟩

/-- Remark 5.3: `left5 {1/4, 1/2} = {1/2}`. -/
theorem rem_5_3_value : left5 {(1 / 4 : ℂ), 1 / 2} = {(1 / 2 : ℂ)} := by
  ext s; rw [R0_left5]; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]
  constructor
  · rintro ⟨rfl | rfl, h⟩
    · norm_num at h
    · rfl
  · rintro rfl; exact ⟨.inr rfl, by norm_num⟩

/-- Remark 5.3: `{1/4, 1/2}` differs from its own `left5`. -/
theorem rem_5_3_ne : ({(1 / 4 : ℂ), 1 / 2} : Set ℂ) ≠ left5 {(1 / 4 : ℂ), 1 / 2} := by
  intro h
  have hm : (1 / 4 : ℂ) ∈ left5 {(1 / 4 : ℂ), 1 / 2} := by rw [← h]; simp
  have := hm.2
  norm_num [left4] at this

/-- Remark 6.2, first direction: neither premise is used. -/
theorem rem_6_2_first {f : ℂ → ℂ} (h : MathlibForm f) : StripForm f := strip_of_mathlib h

/-- Remark 6.2, second direction: N1 and the forward implication of N2 are enough, and the
conclusion holds without the hypothesis `s ≠ 1`. -/
theorem rem_6_2_second {f : ℂ → ℂ} (h1 : N1 f)
    (h2 : ∀ s : ℂ, s.re ≤ 0 → f s = 0 → ∃ n : ℕ, s = -2 * (n + 1)) (h : StripForm f) :
    ∀ s : ℂ, f s = 0 → (¬∃ n : ℕ, s = -2 * (n + 1)) → s.re = 1 / 2 := fun s hs ht =>
  h s hs (not_le.mp fun hle => ht (h2 s hle hs)) (not_le.mp fun hle => h1 s hle hs)

/-- Section 6.1: Mathlib's assigned value at the pole is nonzero. -/
theorem sec_6_1_pole : riemannZeta 1 ≠ 0 := zeta_N1 1 (by simp)

end RLT.RH001.SupplementV3

open RLT.RH001.SupplementV3
#print axioms thm_5_1
#print axioms cor_5_2
#print axioms rem_5_3_value
#print axioms rem_5_3_ne
#print axioms rem_6_2_first
#print axioms rem_6_2_second
#print axioms sec_6_1_pole
