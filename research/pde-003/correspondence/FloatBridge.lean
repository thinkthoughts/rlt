import Optimal
import FloatLib.Numerics.Enclosure.Interval.ExactProof

open FloatLib.Numerics
namespace RltPde003C
open Interval.Exact

theorem square_endpoints (I : Interval ℚ) (hI : I.lo ≤ I.hi) :
    (powNat I 2).lo =
      (if I.lo ≤ 0 ∧ 0 ≤ I.hi then 0 else min (I.lo^2) (I.hi^2)) ∧
    (powNat I 2).hi = max (I.lo^2) (I.hi^2) := by
  simp only [powNat_lo, powNat_hi, abs_lo, abs_hi]
  norm_num
  by_cases hl : 0 ≤ I.lo
  · have hh : 0 ≤ I.hi := le_trans hl hI
    have hs : I.lo^2 ≤ I.hi^2 := by
      nlinarith [mul_nonneg (sub_nonneg.mpr hI) (show 0 ≤ I.hi+I.lo by linarith)]
    by_cases hz : I.lo ≤ 0
    · have he : I.lo = 0 := le_antisymm hz hl
      simp [hl, hh, hz, he]
    · simp [hl, hz, min_eq_left hs, max_eq_right hs]
  · by_cases hh : I.hi ≤ 0
    · have hs : I.hi^2 ≤ I.lo^2 := by
        nlinarith [mul_nonneg (sub_nonneg.mpr hI) (show 0 ≤ -I.lo-I.hi by linarith)]
      by_cases hz : 0 ≤ I.hi
      · have he : I.hi = 0 := le_antisymm hh hz
        have hl' : I.lo ≤ 0 := by linarith
        simp [hl, hh, hz, hl', he]
      · simp [hl, hh, hz, min_eq_right hs, max_eq_left hs]
    · have hl' : I.lo ≤ 0 := by linarith
      have hh' : 0 ≤ I.hi := by linarith
      by_cases hc : -I.lo ≤ I.hi
      · have hs : I.lo^2 ≤ I.hi^2 := by
          nlinarith [mul_nonneg (show 0 ≤ I.hi+I.lo by linarith)
            (show 0 ≤ I.hi-I.lo by linarith)]
        simp [hl, hh, hl', hh', max_eq_right hc, max_eq_right hs]
      · have hc' : I.hi ≤ -I.lo := le_of_not_ge hc
        have hs : I.hi^2 ≤ I.lo^2 := by
          nlinarith [mul_nonneg (show 0 ≤ -I.lo-I.hi by linarith)
            (show 0 ≤ I.hi-I.lo by linarith)]
        simp [hl, hh, hl', hh', max_eq_left hc', max_eq_left hs]

theorem affine_endpoints (a d : ℚ) (I : Interval ℚ) :
    (add (mul (Interval.point a) I) (Interval.point d)).lo =
      min (a*I.lo+d) (a*I.hi+d) ∧
    (add (mul (Interval.point a) I) (Interval.point d)).hi =
      max (a*I.lo+d) (a*I.hi+d) := by
  simp only [add_lo, add_hi, mul_lo, mul_hi, Interval.point, min_self, max_self]
  by_cases h : a*I.lo ≤ a*I.hi
  · have h' : a*I.lo+d ≤ a*I.hi+d := by linarith
    simp [min_eq_left h, max_eq_right h, min_eq_left h', max_eq_right h']
  · have h' : a*I.hi ≤ a*I.lo := le_of_not_ge h
    have h'' : a*I.hi+d ≤ a*I.lo+d := by linarith
    simp [min_eq_right h', max_eq_left h', min_eq_right h'', max_eq_left h'']

def completedInterval (a b c : ℚ) (I : Interval ℚ) : Interval ℚ :=
  if a = 0 then add (mul (Interval.point b) I) (Interval.point c)
  else add (mul (Interval.point a)
    (powNat (add I (Interval.point (b/(2*a)))) 2))
    (Interval.point (c-b^2/(4*a)))

theorem completed_endpoints (a b c : ℚ) (I : Interval ℚ)
    (ha : a ≠ 0) (hI : I.lo ≤ I.hi) :
    let s := b/(2*a)
    let d := c-b^2/(4*a)
    let L := if I.lo+s ≤ 0 ∧ 0 ≤ I.hi+s then 0 else min ((I.lo+s)^2) ((I.hi+s)^2)
    let U := max ((I.lo+s)^2) ((I.hi+s)^2)
    (completedInterval a b c I).lo = min (a*L+d) (a*U+d) ∧
    (completedInterval a b c I).hi = max (a*L+d) (a*U+d) := by
  dsimp only
  unfold completedInterval
  rw [if_neg ha]
  let J := add I (Interval.point (b/(2*a)))
  have hj : J.lo ≤ J.hi := by
    simp only [J, add_lo, add_hi, Interval.point]
    linarith
  have hs := square_endpoints J hj
  have ht := affine_endpoints a (c-b^2/(4*a)) (powNat J 2)
  rw [hs.1, hs.2] at ht
  simpa only [J, add_lo, add_hi, Interval.point] using ht

theorem floatlib_optimal (a b c : ℚ) (I : Interval ℚ) (hI : I.lo ≤ I.hi) :
    let R := completedInterval a b c I
    (∀ x : ℚ, I.lo ≤ x → x ≤ I.hi →
      R.lo ≤ a*x^2+b*x+c ∧ a*x^2+b*x+c ≤ R.hi) ∧
    (∀ p q : ℚ, (∀ x : ℚ, I.lo ≤ x → x ≤ I.hi →
      p ≤ a*x^2+b*x+c ∧ a*x^2+b*x+c ≤ q) →
      p ≤ R.lo ∧ R.hi ≤ q) := by
  dsimp only
  by_cases ha : a = 0
  · subst a
    have he := affine_endpoints b c I
    have ht := linear_optimal b c I.lo I.hi hI
    simpa only [completedInterval, if_pos rfl, he.1, he.2, zero_mul, zero_add] using ht
  · have he := completed_endpoints a b c I ha hI
    rw [he.1, he.2]
    exact quadratic_optimal a b c I.lo I.hi ha hI

#print axioms square_endpoints
#print axioms affine_endpoints
#print axioms completed_endpoints
#print axioms floatlib_optimal

end RltPde003C
