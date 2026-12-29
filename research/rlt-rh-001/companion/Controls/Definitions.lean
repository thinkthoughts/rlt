import RLTRH001
import Mathlib.NumberTheory.LSeries.ZetaZeros

/-! # Controls D01 to D08 and Q05: altered definitions and target -/

namespace RLT.RH001.Controls

/-! D01: `left4` returns the imaginary part. -/
def left4D01 (s : ℂ) : ℝ := s.im
theorem D01 : ¬ ∀ s : ℂ, left4D01 s = s.re := fun h => by
  have := h Complex.I; simp [left4D01] at this

/-! D02: `left5` forgets membership in `A`. -/
def left5D02 (_ : Set ℂ) : Set ℂ := {s | left4 s = 1 / 2}
theorem D02 : ¬ ∀ (A : Set ℂ) (s : ℂ), s ∈ left5D02 A ↔ s ∈ A ∧ s.re = 1 / 2 := fun h =>
  ((h ∅ (1 / 2)).mp (show (1 / 2 : ℂ).re = 1 / 2 by norm_num)).1

/-! D03: `left5` selects real part 1/3. -/
def left5D03 (A : Set ℂ) : Set ℂ := {s | s ∈ A ∧ left4 s = 1 / 3}
theorem D03 : ¬ ∀ (A : Set ℂ) (s : ℂ), s ∈ left5D03 A ↔ s ∈ A ∧ s.re = 1 / 2 := fun h => by
  have h1 : (1 / 2 : ℂ).re = 1 / 2 := by norm_num
  have h2 : (1 / 2 : ℂ).re = 1 / 3 := ((h {1 / 2} (1 / 2)).mpr ⟨rfl, h1⟩).2
  rw [h1] at h2; norm_num at h2

/-! D04: `lift5` is always true. -/
def lift5D04 (_ : ℂ) : Prop := True
theorem D04 : ¬ ∀ s : ℂ, lift5D04 s ↔ s.re = 1 / 2 := fun h => by
  have := (h 0).mp trivial; norm_num at this

/-! D05: `Z` forgets `ζ(s) = 0`. -/
def ZD05 : Set ℂ := {s | 0 < s.re ∧ s.re < 1}
/-- D05 (a): the altered set differs from its own `left5`, at 1/4. -/
theorem D05_a : ZD05 ≠ left5 ZD05 := fun h => by
  have hr : (1 / 4 : ℂ).re = 1 / 4 := by norm_num
  have hm : (1 / 4 : ℂ) ∈ ZD05 := ⟨by rw [hr]; norm_num, by rw [hr]; norm_num⟩
  rw [h] at hm
  have h2 : (1 / 4 : ℂ).re = 1 / 2 := hm.2
  rw [hr] at h2; norm_num at h2
/-- A point of the open strip where ζ is nonzero: a compact segment holds finitely many zeros. -/
theorem D05_witness : ∃ s : ℂ, 0 < s.re ∧ s.re < 1 ∧ riemannZeta s ≠ 0 := by
  by_contra hc
  push Not at hc
  let K : Set ℂ := (fun x : ℝ => (x : ℂ)) '' Set.Icc (1 / 4 : ℝ) (3 / 4)
  have hK : IsCompact K := isCompact_Icc.image Complex.continuous_ofReal
  have hinf : K.Infinite :=
    (Set.Icc_infinite (by norm_num)).image Complex.ofReal_injective.injOn
  refine hinf ((hK.inter_riemannZetaZeros_finite).subset fun s hs => ⟨hs, ?_⟩)
  obtain ⟨x, hx, rfl⟩ := hs
  refine mem_riemannZetaZeros.mpr (hc _ ?_ ?_)
  · rw [Complex.ofReal_re]; linarith [hx.1]
  · rw [Complex.ofReal_re]; linarith [hx.2]
/-- D05 (b): the altered set differs from the genuine `Z`. -/
theorem D05_b : ZD05 ≠ Z := fun h => by
  obtain ⟨s, h0, h1, hz⟩ := D05_witness
  have hs : s ∈ ZD05 := ⟨h0, h1⟩
  rw [h] at hs; exact hz hs.1

/-! D06: `Z` forgets `0 < Re(s)`. -/
def ZD06 : Set ℂ := {s | riemannZeta s = 0 ∧ s.re < 1}
theorem neg_two_re : (-2 : ℂ).re = -2 := by norm_num
theorem neg_two_mem : (-2 : ℂ) ∈ ZD06 := by
  refine ⟨?_, by rw [neg_two_re]; norm_num⟩
  have := riemannZeta_neg_two_mul_nat_add_one 0
  simpa using this
theorem D06_a : ZD06 ≠ left5 ZD06 := fun h => by
  have hm := neg_two_mem
  rw [h] at hm
  have h2 : (-2 : ℂ).re = 1 / 2 := hm.2
  rw [neg_two_re] at h2; norm_num at h2
theorem D06_b : ZD06 ≠ Z := fun h => by
  have hm := neg_two_mem
  rw [h] at hm
  have h2 : 0 < (-2 : ℂ).re := hm.2.1
  rw [neg_two_re] at h2; norm_num at h2

/-! D07: the closed strip. An equivalent change. -/
def ZD07 : Set ℂ := {s | riemannZeta s = 0 ∧ 0 ≤ s.re ∧ s.re ≤ 1}
theorem D07_equivalent : ZD07 = Z := by
  ext s
  constructor
  · rintro ⟨hz, h0, -⟩
    have h1 : s.re < 1 := not_le.mp fun h => zeta_N1 s h hz
    refine ⟨hz, lt_of_le_of_ne h0 fun he => ?_, h1⟩
    obtain ⟨n, rfl⟩ := (zeta_N2 s he.symm.le).mp hz
    exact absurd (re_trivial n) (not_lt.mpr h0)
  · rintro ⟨hz, h0, h1⟩; exact ⟨hz, h0.le, h1.le⟩

/-! D08: `Z` forgets `Re(s) < 1`. An equivalent change. -/
def ZD08 : Set ℂ := {s | riemannZeta s = 0 ∧ 0 < s.re}
theorem D08_equivalent : ZD08 = Z := by
  ext s
  exact ⟨fun h => ⟨h.1, h.2, not_le.mp fun h1 => zeta_N1 s h1 h.1⟩, fun h => ⟨h.1, h.2.1⟩⟩

/-! Q05: the target without the trivial-zero exclusion is false. -/
theorem Q05 : ¬ ∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : s ≠ 1), s.re = 1 / 2 := fun h => by
  have := h (-2) neg_two_mem.1 (by norm_num)
  rw [neg_two_re] at this; norm_num at this

end RLT.RH001.Controls
