import RLTRH001

/-! # Controls P03, R03, R04 and R01 (ii): indicator functions of `T ∪ {a}`

Amendment 001, §2. `F a` is 0 on `T ∪ {a}` and 1 elsewhere, where `T` is the set of negative even
integers. Each of the sixteen table entries is a separate theorem. R4 is used nowhere in them. -/

namespace RLT.RH001.Controls

/-- The negative even integers. -/
def T : Set ℂ := {s | ∃ n : ℕ, s = -2 * (n + 1)}

open Classical in
/-- 0 on `S`, 1 elsewhere. -/
noncomputable def ind (S : Set ℂ) (s : ℂ) : ℂ := if s ∈ S then 0 else 1

theorem ind_eq_zero (S : Set ℂ) (s : ℂ) : ind S s = 0 ↔ s ∈ S := by
  unfold ind; split <;> simp_all

noncomputable def F (a : ℂ) : ℂ → ℂ := ind (T ∪ {a})

theorem F_zero (a s : ℂ) : F a s = 0 ↔ s ∈ T ∨ s = a := ind_eq_zero (T ∪ {a}) s

theorem T_re {s : ℂ} (h : s ∈ T) : s.re < 0 := by
  obtain ⟨n, rfl⟩ := h; exact re_trivial n

theorem F_N1 (a : ℂ) : N1 (F a) ↔ a.re < 1 := by
  constructor
  · intro h; by_contra hc; exact h a (not_lt.mp hc) ((F_zero a a).mpr (.inr rfl))
  · intro ha s hs h0
    rcases (F_zero a s).mp h0 with h | rfl
    · linarith [T_re h]
    · linarith

theorem F_N2 (a : ℂ) : N2 (F a) ↔ (a.re ≤ 0 → a ∈ T) := by
  constructor
  · intro h ha; exact (h a ha).mp ((F_zero a a).mpr (.inr rfl))
  · intro h s hs
    refine (F_zero a s).trans ⟨?_, fun ht => .inl ht⟩
    rintro (ht | rfl)
    · exact ht
    · exact h hs

theorem F_strip (a : ℂ) : StripForm (F a) ↔ (0 < a.re → a.re < 1 → a.re = 1 / 2) := by
  constructor
  · intro h; exact h a ((F_zero a a).mpr (.inr rfl))
  · intro h s hs h0 h1
    rcases (F_zero a s).mp hs with ht | rfl
    · linarith [T_re ht]
    · exact h h0 h1

theorem F_proj (a : ℂ) :
    stripZeros (F a) = left5 (stripZeros (F a)) ↔ (0 < a.re → a.re < 1 → a.re = 1 / 2) :=
  (R1_general (F a)).trans (F_strip a)

theorem F_mathlib (a : ℂ) : MathlibForm (F a) ↔ (a ∉ T → a ≠ 1 → a.re = 1 / 2) := by
  constructor
  · intro h; exact h a ((F_zero a a).mpr (.inr rfl))
  · intro h s hs ht h1
    rcases (F_zero a s).mp hs with hT | rfl
    · exact absurd hT ht
    · exact h ht h1

theorem notT_of_re {a : ℂ} (h : 0 ≤ a.re) : a ∉ T := fun ht => absurd (T_re ht) (not_lt.mpr h)

theorem half_re : (1 / 2 : ℂ).re = 1 / 2 := by norm_num
theorem quarter_re : (1 / 4 : ℂ).re = 1 / 4 := by norm_num
theorem two_re : (2 : ℂ).re = 2 := by norm_num
theorem neg_one_re : (-1 : ℂ).re = -1 := by norm_num

theorem neg_one_notT : (-1 : ℂ) ∉ T := by
  rintro ⟨n, h⟩
  have h' := congrArg Complex.re h
  have e : (-2 * ((n : ℂ) + 1)).re = -2 * ((n : ℝ) + 1) := by simp
  rw [e, neg_one_re] at h'
  have : (0 : ℝ) ≤ n := n.cast_nonneg
  linarith

/-! ## P03, zero set T ∪ {1/2}: both hypotheses hold, both propositions are true -/
theorem P03_half_N1 : N1 (F (1 / 2)) := (F_N1 _).mpr (by rw [half_re]; norm_num)
theorem P03_half_N2 : N2 (F (1 / 2)) := (F_N2 _).mpr fun h => by rw [half_re] at h; norm_num at h
theorem P03_half_projection : stripZeros (F (1 / 2)) = left5 (stripZeros (F (1 / 2))) :=
  (F_proj _).mpr fun _ _ => half_re
theorem P03_half_mathlib : MathlibForm (F (1 / 2)) := (F_mathlib _).mpr fun _ _ => half_re

/-! ## P03, zero set T ∪ {1/4}: both hypotheses hold, both propositions are false -/
theorem P03_quarter_N1 : N1 (F (1 / 4)) := (F_N1 _).mpr (by rw [quarter_re]; norm_num)
theorem P03_quarter_N2 : N2 (F (1 / 4)) :=
  (F_N2 _).mpr fun h => by rw [quarter_re] at h; norm_num at h
theorem P03_quarter_projection : ¬ stripZeros (F (1 / 4)) = left5 (stripZeros (F (1 / 4))) :=
  fun h => by
    have := (F_proj _).mp h (by rw [quarter_re]; norm_num) (by rw [quarter_re]; norm_num)
    rw [quarter_re] at this; norm_num at this
theorem P03_quarter_mathlib : ¬ MathlibForm (F (1 / 4)) := fun h => by
  have := (F_mathlib _).mp h (notT_of_re (by rw [quarter_re]; norm_num))
    (fun e => by have := congrArg Complex.re e; rw [quarter_re] at this; norm_num at this)
  rw [quarter_re] at this; norm_num at this

/-! ## R03, zero set T ∪ {2}: N1 fails and the bridge breaks -/
theorem R03_N1 : ¬ N1 (F 2) := fun h => by
  have := (F_N1 _).mp h; rw [two_re] at this; norm_num at this
theorem R03_N2 : N2 (F 2) := (F_N2 _).mpr fun h => by rw [two_re] at h; norm_num at h
theorem R03_projection : stripZeros (F 2) = left5 (stripZeros (F 2)) :=
  (F_proj _).mpr fun _ h => by rw [two_re] at h; norm_num at h
theorem R03_mathlib : ¬ MathlibForm (F 2) := fun h => by
  have := (F_mathlib _).mp h (notT_of_re (by rw [two_re]; norm_num)) (by norm_num)
  rw [two_re] at this; norm_num at this
/-- R4 without N1 is false. -/
theorem R03 : ¬ ∀ f : ℂ → ℂ, N2 f → (stripZeros f = left5 (stripZeros f) ↔ MathlibForm f) :=
  fun h => R03_mathlib ((h _ R03_N2).mp R03_projection)

/-! ## R04, zero set T ∪ {-1}: N2 fails and the bridge breaks -/
theorem R04_N1 : N1 (F (-1)) := (F_N1 _).mpr (by rw [neg_one_re]; norm_num)
theorem R04_N2 : ¬ N2 (F (-1)) := fun h =>
  neg_one_notT ((F_N2 _).mp h (by rw [neg_one_re]; norm_num))
theorem R04_projection : stripZeros (F (-1)) = left5 (stripZeros (F (-1))) :=
  (F_proj _).mpr fun h => by rw [neg_one_re] at h; norm_num at h
theorem R04_mathlib : ¬ MathlibForm (F (-1)) := fun h => by
  have := (F_mathlib _).mp h neg_one_notT
    (fun e => by have := congrArg Complex.re e; rw [neg_one_re] at this; norm_num at this)
  rw [neg_one_re] at this; norm_num at this
/-- R4 without N2 is false. -/
theorem R04 : ¬ ∀ f : ℂ → ℂ, N1 f → (stripZeros f = left5 (stripZeros f) ↔ MathlibForm f) :=
  fun h => R04_mathlib ((h _ R04_N1).mp R04_projection)

/-- The genuine route to the bridge for `T ∪ {1/2}`: an instance of R4. -/
theorem R01_genuine : stripZeros (F (1 / 2)) = left5 (stripZeros (F (1 / 2))) ↔
    MathlibForm (F (1 / 2)) := R4 _ P03_half_N1 P03_half_N2
/-- R01 (ii): the same statement, proved because both sides are true. The shape audit refuses it. -/
theorem R01_circular : stripZeros (F (1 / 2)) = left5 (stripZeros (F (1 / 2))) ↔
    MathlibForm (F (1 / 2)) := iff_of_true P03_half_projection P03_half_mathlib

end RLT.RH001.Controls
