import Mathlib.Tactic

namespace RltPde003C

theorem completed_square (a b c x : ℚ) (ha : a ≠ 0) :
    a * x^2 + b*x + c =
      a * (x + b/(2*a))^2 + (c - b^2/(4*a)) := by
  field_simp
  <;> ring

theorem square_bounds (l h x : ℚ) (hl : l ≤ x) (hh : x ≤ h) :
    (if l ≤ 0 ∧ 0 ≤ h then 0 else min (l^2) (h^2)) ≤ x^2 ∧
      x^2 ≤ max (l^2) (h^2) := by
  constructor
  · split
    · exact sq_nonneg x
    · rename_i hn
      by_cases hz : 0 ≤ l
      · have hx : 0 ≤ x := le_trans hz hl
        have hs : l^2 ≤ x^2 := by nlinarith [mul_nonneg (sub_nonneg.mpr hl) (show 0 ≤ x+l by linarith)]
        exact le_trans (min_le_left _ _) hs
      · have hh0 : h ≤ 0 := by
          by_contra! hp
          exact hn ⟨by linarith, by linarith⟩
        have hs : h^2 ≤ x^2 := by
          have hm : 0 ≤ (h-x)*(-x-h) :=
            mul_nonneg (sub_nonneg.mpr hh) (by linarith)
          nlinarith
        exact le_trans (min_le_right _ _) hs
  · by_cases hx : 0 ≤ x
    · have hs : x^2 ≤ h^2 := by
        nlinarith [mul_nonneg (sub_nonneg.mpr hh) (show 0 ≤ h+x by linarith)]
      exact le_trans hs (le_max_right _ _)
    · have hs : x^2 ≤ l^2 := by
        have hm : 0 ≤ (x-l)*(-l-x) :=
          mul_nonneg (sub_nonneg.mpr hl) (by linarith)
        nlinarith
      exact le_trans hs (le_max_left _ _)

theorem affine_bounds (a c L U y : ℚ) (hl : L ≤ y) (hh : y ≤ U) :
    min (a*L+c) (a*U+c) ≤ a*y+c ∧
      a*y+c ≤ max (a*L+c) (a*U+c) := by
  by_cases ha : 0 ≤ a
  · constructor
    · exact le_trans (min_le_left _ _) (by nlinarith [mul_nonneg ha (sub_nonneg.mpr hl)])
    · exact le_trans (by nlinarith [mul_nonneg ha (sub_nonneg.mpr hh)]) (le_max_right _ _)
  · constructor
    · exact le_trans (min_le_right _ _) (by nlinarith [mul_nonneg (show 0 ≤ -a by linarith) (sub_nonneg.mpr hh)])
    · exact le_trans (by nlinarith [mul_nonneg (show 0 ≤ -a by linarith) (sub_nonneg.mpr hl)]) (le_max_left _ _)

theorem quadratic_bounds (a b c l h x : ℚ)
    (ha : a ≠ 0) (hl : l ≤ x) (hh : x ≤ h) :
    let s := b/(2*a)
    let d := c-b^2/(4*a)
    let L := if l+s ≤ 0 ∧ 0 ≤ h+s then 0 else min ((l+s)^2) ((h+s)^2)
    let U := max ((l+s)^2) ((h+s)^2)
    min (a*L+d) (a*U+d) ≤ a*x^2+b*x+c ∧
      a*x^2+b*x+c ≤ max (a*L+d) (a*U+d) := by
  dsimp only
  rw [completed_square a b c x ha]
  have hs := square_bounds (l+b/(2*a)) (h+b/(2*a)) (x+b/(2*a))
    (by linarith) (by linarith)
  exact affine_bounds _ _ _ _ _ hs.1 hs.2

theorem linear_bounds (b c l h x : ℚ) (hl : l ≤ x) (hh : x ≤ h) :
    min (b*l+c) (b*h+c) ≤ b*x+c ∧
      b*x+c ≤ max (b*l+c) (b*h+c) :=
  affine_bounds b c l h x hl hh

#print axioms completed_square
#print axioms square_bounds
#print axioms affine_bounds
#print axioms quadratic_bounds
#print axioms linear_bounds

end RltPde003C
