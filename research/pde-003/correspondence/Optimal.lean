import Quadratic

namespace RltPde003C

def Attained (f : ℚ → ℚ) (l h y : ℚ) : Prop :=
  ∃ x : ℚ, l ≤ x ∧ x ≤ h ∧ f x = y

theorem square_lower_attained (l h : ℚ) (hlh : l ≤ h) :
    Attained (fun x => x^2) l h
      (if l ≤ 0 ∧ 0 ≤ h then 0 else min (l^2) (h^2)) := by
  by_cases hz : l ≤ 0 ∧ 0 ≤ h
  · rw [if_pos hz]
    exact ⟨0, hz.1, hz.2, by norm_num⟩
  · rw [if_neg hz]
    by_cases he : l^2 ≤ h^2
    · exact ⟨l, le_rfl, hlh, (min_eq_left he).symm⟩
    · exact ⟨h, hlh, le_rfl, (min_eq_right (le_of_not_ge he)).symm⟩

theorem square_upper_attained (l h : ℚ) (hlh : l ≤ h) :
    Attained (fun x => x^2) l h (max (l^2) (h^2)) := by
  by_cases he : l^2 ≤ h^2
  · exact ⟨h, hlh, le_rfl, (max_eq_right he).symm⟩
  · exact ⟨l, le_rfl, hlh, (max_eq_left (le_of_not_ge he)).symm⟩

theorem affine_attainment (f : ℚ → ℚ) (l h L U a d : ℚ)
    (hL : Attained f l h L) (hU : Attained f l h U) :
    Attained (fun x => a*f x+d) l h (min (a*L+d) (a*U+d)) ∧
    Attained (fun x => a*f x+d) l h (max (a*L+d) (a*U+d)) := by
  obtain ⟨x, hxl, hxh, hx⟩ := hL
  obtain ⟨y, hyl, hyh, hy⟩ := hU
  by_cases he : a*L+d ≤ a*U+d
  · rw [min_eq_left he, max_eq_right he]
    exact ⟨⟨x, hxl, hxh, by simp [hx]⟩, ⟨y, hyl, hyh, by simp [hy]⟩⟩
  · have he' : a*U+d ≤ a*L+d := le_of_not_ge he
    rw [min_eq_right he', max_eq_left he']
    exact ⟨⟨y, hyl, hyh, by simp [hy]⟩, ⟨x, hxl, hxh, by simp [hx]⟩⟩

theorem shifted_square_attainment (l h s : ℚ) (hlh : l ≤ h) :
    Attained (fun x => (x+s)^2) l h
      (if l+s ≤ 0 ∧ 0 ≤ h+s then 0 else min ((l+s)^2) ((h+s)^2)) ∧
    Attained (fun x => (x+s)^2) l h (max ((l+s)^2) ((h+s)^2)) := by
  have hs : l+s ≤ h+s := by linarith
  obtain ⟨u, hul, huh, hu⟩ := square_lower_attained (l+s) (h+s) hs
  obtain ⟨v, hvl, hvh, hv⟩ := square_upper_attained (l+s) (h+s) hs
  constructor
  · refine ⟨u-s, by linarith, by linarith, ?_⟩
    change (u-s+s)^2 = _
    rw [sub_add_cancel]
    exact hu
  · refine ⟨v-s, by linarith, by linarith, ?_⟩
    change (v-s+s)^2 = _
    rw [sub_add_cancel]
    exact hv

theorem quadratic_attainment (a b c l h : ℚ) (ha : a ≠ 0) (hlh : l ≤ h) :
    let s := b/(2*a)
    let d := c-b^2/(4*a)
    let L := if l+s ≤ 0 ∧ 0 ≤ h+s then 0 else min ((l+s)^2) ((h+s)^2)
    let U := max ((l+s)^2) ((h+s)^2)
    Attained (fun x => a*x^2+b*x+c) l h (min (a*L+d) (a*U+d)) ∧
    Attained (fun x => a*x^2+b*x+c) l h (max (a*L+d) (a*U+d)) := by
  dsimp only
  have hs := shifted_square_attainment l h (b/(2*a)) hlh
  have ht := affine_attainment _ _ _ _ _ a (c-b^2/(4*a)) hs.1 hs.2
  obtain ⟨⟨u, hul, huh, hu⟩, ⟨v, hvl, hvh, hv⟩⟩ := ht
  constructor
  · refine ⟨u, hul, huh, ?_⟩
    change a*u^2+b*u+c = _
    rw [completed_square a b c u ha]
    exact hu
  · refine ⟨v, hvl, hvh, ?_⟩
    change a*v^2+b*v+c = _
    rw [completed_square a b c v ha]
    exact hv

theorem linear_attainment (b c l h : ℚ) (hlh : l ≤ h) :
    Attained (fun x => b*x+c) l h (min (b*l+c) (b*h+c)) ∧
    Attained (fun x => b*x+c) l h (max (b*l+c) (b*h+c)) := by
  exact affine_attainment (fun x => x) l h l h b c
    ⟨l, le_rfl, hlh, rfl⟩ ⟨h, hlh, le_rfl, rfl⟩

theorem attained_bounds_minimal (f : ℚ → ℚ) (l h L U p q : ℚ)
    (hL : Attained f l h L) (hU : Attained f l h U)
    (hb : ∀ x : ℚ, l ≤ x → x ≤ h → p ≤ f x ∧ f x ≤ q) :
    p ≤ L ∧ U ≤ q := by
  obtain ⟨u, hul, huh, hu⟩ := hL
  obtain ⟨v, hvl, hvh, hv⟩ := hU
  have hp := (hb u hul huh).1
  have hq := (hb v hvl hvh).2
  rw [hu] at hp
  rw [hv] at hq
  exact ⟨hp, hq⟩

theorem quadratic_optimal (a b c l h : ℚ) (ha : a ≠ 0) (hlh : l ≤ h) :
    let s := b/(2*a)
    let d := c-b^2/(4*a)
    let L := if l+s ≤ 0 ∧ 0 ≤ h+s then 0 else min ((l+s)^2) ((h+s)^2)
    let U := max ((l+s)^2) ((h+s)^2)
    let lo := min (a*L+d) (a*U+d)
    let hi := max (a*L+d) (a*U+d)
    (∀ x : ℚ, l ≤ x → x ≤ h → lo ≤ a*x^2+b*x+c ∧ a*x^2+b*x+c ≤ hi) ∧
    (∀ p q : ℚ, (∀ x : ℚ, l ≤ x → x ≤ h → p ≤ a*x^2+b*x+c ∧ a*x^2+b*x+c ≤ q) →
      p ≤ lo ∧ hi ≤ q) := by
  dsimp only
  constructor
  · intro x hl hh
    exact quadratic_bounds a b c l h x ha hl hh
  · intro p q hb
    have ht := quadratic_attainment a b c l h ha hlh
    exact attained_bounds_minimal _ _ _ _ _ p q ht.1 ht.2 hb

theorem linear_optimal (b c l h : ℚ) (hlh : l ≤ h) :
    (∀ x : ℚ, l ≤ x → x ≤ h → min (b*l+c) (b*h+c) ≤ b*x+c ∧ b*x+c ≤ max (b*l+c) (b*h+c)) ∧
    (∀ p q : ℚ, (∀ x : ℚ, l ≤ x → x ≤ h → p ≤ b*x+c ∧ b*x+c ≤ q) →
      p ≤ min (b*l+c) (b*h+c) ∧ max (b*l+c) (b*h+c) ≤ q) := by
  constructor
  · intro x hl hh
    exact linear_bounds b c l h x hl hh
  · intro p q hb
    have ht := linear_attainment b c l h hlh
    exact attained_bounds_minimal _ _ _ _ _ p q ht.1 ht.2 hb

#print axioms square_lower_attained
#print axioms square_upper_attained
#print axioms affine_attainment
#print axioms shifted_square_attainment
#print axioms quadratic_attainment
#print axioms linear_attainment
#print axioms attained_bounds_minimal
#print axioms quadratic_optimal
#print axioms linear_optimal

end RltPde003C
