/-
RLT-FP-001C — Exact subtraction and operand accuracy.

Research module.  It imports FloatSpec read-only and adds no upstream
declarations.  Every statement concerns FloatSpec's mathematical model
(`roundR` over ℝ); none of it is a statement about hardware execution.

Representability (C05) and the behaviour of the rounding operation (C06) are
kept as separate theorems.  C07 composes them with FloatSpec's existing
relative-error theorems.  C08 is a concrete, kernel-checked witness that an
exact subtraction of rounded operands can still be far from the subtraction
of the original operands.
-/
import FloatSpec.src.Prop.Sterbenz
import FloatSpec.src.Prop.Relative

namespace RLTFP001C

open FloatSpec.Core.Generic_fmt (roundR)


/-! ## C01–C04: pure real arithmetic (no floating-point content) -/

/-- C01. Operand-error decomposition.  Mathlib already provides this as
`sub_sub_sub_comm`; it is restated here under the research name and proved
from that lemma. -/
theorem C01_operand_error_decomposition (x y xt yt : ℝ) :
    (xt - yt) - (x - y) = (xt - x) - (yt - y) :=
  sub_sub_sub_comm xt yt x y

/-- C02. Absolute error of the difference is bounded by the sum of the
absolute operand errors (triangle inequality). -/
theorem C02_abs_sub_error_le (x y xt yt : ℝ) :
    |(xt - yt) - (x - y)| ≤ |xt - x| + |yt - y| := by
  rw [C01_operand_error_decomposition]
  exact abs_sub _ _

/-- C03. Absolute bound from (possibly different) relative operand-error
bounds. -/
theorem C03_abs_sub_error_of_rel (x y xt yt ux uy : ℝ)
    (hx : |xt - x| ≤ ux * |x|) (hy : |yt - y| ≤ uy * |y|) :
    |(xt - yt) - (x - y)| ≤ ux * |x| + uy * |y| :=
  (C02_abs_sub_error_le x y xt yt).trans (add_le_add hx hy)

/-- C03, common-bound form. -/
theorem C03_abs_sub_error_of_rel_common (x y xt yt u : ℝ)
    (hx : |xt - x| ≤ u * |x|) (hy : |yt - y| ≤ u * |y|) :
    |(xt - yt) - (x - y)| ≤ u * (|x| + |y|) := by
  have h := C03_abs_sub_error_of_rel x y xt yt u u hx hy
  linarith [mul_add u |x| |y|]

/-- The condition number of subtraction relative to the original operands. -/
noncomputable def subCond (x y : ℝ) : ℝ := (|x| + |y|) / |x - y|

/-- The condition number is at least one for distinct operands. -/
theorem one_le_subCond (x y : ℝ) (hxy : x ≠ y) : 1 ≤ subCond x y := by
  have hpos : 0 < |x - y| := abs_pos.mpr (sub_ne_zero.mpr hxy)
  rw [subCond, le_div_iff₀ hpos, one_mul]
  exact abs_sub _ _

/-- C04. Relative error of the difference, measured against the original
mathematical difference `x - y`, for distinct original operands. -/
theorem C04_rel_sub_error (x y xt yt u : ℝ) (hxy : x ≠ y)
    (hx : |xt - x| ≤ u * |x|) (hy : |yt - y| ≤ u * |y|) :
    |(xt - yt) - (x - y)| / |x - y| ≤ u * subCond x y := by
  have hpos : 0 < |x - y| := abs_pos.mpr (sub_ne_zero.mpr hxy)
  rw [subCond, mul_div_assoc', div_le_div_iff_of_pos_right hpos]
  exact C03_abs_sub_error_of_rel_common x y xt yt u hx hy

/-! ## C05–C06: FloatSpec generic formats -/

section Generic

variable (beta : Int) [ValidRadix beta]
variable (fexp : Int → Int) [FloatSpec.Core.Generic_fmt.Valid_exp fexp] [FloatSpec.Core.Generic_fmt.Monotone_exp fexp]

/-- C05. Representability.  Instantiates FloatSpec's `sterbenz` at the
rounded operands `roundR rx x` and `roundR ry y`.  Format membership of each
rounded operand comes from `generic_format_roundR`; the Sterbenz ratio
condition is a hypothesis on the *rounded* operands, exactly as in
FloatSpec's theorem. -/
theorem C05_sterbenz_rounded_operands
    (rx ry : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry]
    (hβ : 1 < beta) (x y : ℝ)
    (hS : roundR beta fexp ry y / 2 ≤ roundR beta fexp rx x ∧
          roundR beta fexp rx x ≤ 2 * roundR beta fexp ry y) :
    generic_format beta fexp (roundR beta fexp rx x - roundR beta fexp ry y) :=
  sterbenz beta fexp _ _
    (FloatSpec.Core.Generic_fmt.generic_format_roundR beta fexp rx x hβ)
    (FloatSpec.Core.Generic_fmt.generic_format_roundR beta fexp ry y hβ)
    hβ hS

/-- C06. Operation behaviour.  Under the same hypotheses, the rounded
subtraction (with any valid integer rounding `rs`) returns the representable
difference unchanged.  Bridge: FloatSpec's `roundR_generic`. -/
theorem C06_round_sub_eq
    (rx ry rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry] [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hS : roundR beta fexp ry y / 2 ≤ roundR beta fexp rx x ∧
          roundR beta fexp rx x ≤ 2 * roundR beta fexp ry y) :
    roundR beta fexp rs (roundR beta fexp rx x - roundR beta fexp ry y) =
      roundR beta fexp rx x - roundR beta fexp ry y :=
  FloatSpec.Core.Generic_fmt.roundR_generic beta fexp rs _ hβ
    (C05_sterbenz_rounded_operands beta fexp rx ry hβ x y hS)

/-- C07 (generic core).  Under the Sterbenz condition the total error of the
computed difference *equals* the operand-error term: the final subtraction
contributes exactly zero. -/
theorem C07_total_error_eq_operand_error
    (rx ry rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry] [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hS : roundR beta fexp ry y / 2 ≤ roundR beta fexp rx x ∧
          roundR beta fexp rx x ≤ 2 * roundR beta fexp ry y) :
    roundR beta fexp rs (roundR beta fexp rx x - roundR beta fexp ry y) - (x - y) =
      (roundR beta fexp rx x - x) - (roundR beta fexp ry y - y) := by
  rw [C06_round_sub_eq beta fexp rx ry rs hβ x y hS]
  exact C01_operand_error_decomposition _ _ _ _

/-- C07 (generic, hypothesis-parametric).  Any relative operand-error bound
`u` transfers to the computed difference. -/
theorem C07_generic_bounds
    (rx ry rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry] [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y u : ℝ)
    (hS : roundR beta fexp ry y / 2 ≤ roundR beta fexp rx x ∧
          roundR beta fexp rx x ≤ 2 * roundR beta fexp ry y)
    (hx : |roundR beta fexp rx x - x| ≤ u * |x|)
    (hy : |roundR beta fexp ry y - y| ≤ u * |y|) :
    |roundR beta fexp rs (roundR beta fexp rx x - roundR beta fexp ry y) - (x - y)|
        ≤ u * (|x| + |y|) ∧
    (x ≠ y →
      |roundR beta fexp rs (roundR beta fexp rx x - roundR beta fexp ry y) - (x - y)|
          / |x - y| ≤ u * subCond x y) := by
  rw [C06_round_sub_eq beta fexp rx ry rs hβ x y hS]
  exact ⟨C03_abs_sub_error_of_rel_common _ _ _ _ u hx hy,
    fun hxy => C04_rel_sub_error _ _ _ _ u hxy hx hy⟩

end Generic

/-! ## C07: instantiation with FloatSpec's relative-error theorems -/

section FLX

variable (beta : Int) [ValidRadix beta]
variable (prec : Int) [Prec_gt_0 prec]

/-- Operand bound for FLX and any valid rounding, derived from FloatSpec's
`relative_error_FLX_ex` (no `x ≠ 0` hypothesis needed). -/
theorem FLX_operand_bound (rnd : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rnd] (hβ : 1 < beta) (x : ℝ) :
    |roundR beta (FLX_exp prec) rnd x - x| ≤ (beta : ℝ) ^ (-prec + 1) * |x| := by
  obtain ⟨eps, heps, hr⟩ := relative_error_FLX_ex (beta := beta) (prec := prec) rnd x hβ
  have hr' : roundR beta (FLX_exp prec) rnd x = x * (1 + eps) := hr
  rw [hr', show x * (1 + eps) - x = x * eps by ring, abs_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right heps.le (abs_nonneg x)

/-- Operand bound for FLX round-to-nearest (any tie-break `choice`), from
FloatSpec's `relative_error_N_FLX`. -/
theorem FLX_N_operand_bound (choice : Int → Bool) (hβ : 1 < beta) (x : ℝ) :
    |roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest choice) x - x|
      ≤ (1/2) * (beta : ℝ) ^ (-prec + 1) * |x| :=
  relative_error_N_FLX (beta := beta) (prec := prec) (choice := choice) hβ x

/-- C07, FLX, arbitrary valid roundings for both operands and the
subtraction.  Bound `ε = β^(1-p)`. -/
theorem C07_FLX
    (rx ry rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry] [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hS : roundR beta (FLX_exp prec) ry y / 2 ≤ roundR beta (FLX_exp prec) rx x ∧
          roundR beta (FLX_exp prec) rx x ≤ 2 * roundR beta (FLX_exp prec) ry y) :
    |roundR beta (FLX_exp prec) rs
        (roundR beta (FLX_exp prec) rx x - roundR beta (FLX_exp prec) ry y) - (x - y)|
        ≤ (beta : ℝ) ^ (-prec + 1) * (|x| + |y|) ∧
    (x ≠ y →
      |roundR beta (FLX_exp prec) rs
          (roundR beta (FLX_exp prec) rx x - roundR beta (FLX_exp prec) ry y) - (x - y)|
          / |x - y| ≤ (beta : ℝ) ^ (-prec + 1) * subCond x y) :=
  C07_generic_bounds beta (FLX_exp prec) rx ry rs hβ x y _ hS
    (FLX_operand_bound beta prec rx hβ x) (FLX_operand_bound beta prec ry hβ y)

/-- C07, FLX, round-to-nearest operands (any tie-breaks), any valid rounding
for the subtraction.  Bound `u = ½ β^(1-p)` (FloatSpec's `u_ro`). -/
theorem C07_FLX_N
    (cx cy : Int → Bool) (rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hS : roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y / 2 ≤
            roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x ∧
          roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x ≤
            2 * roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) :
    |roundR beta (FLX_exp prec) rs
        (roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x -
         roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) - (x - y)|
        ≤ u_ro beta prec * (|x| + |y|) ∧
    (x ≠ y →
      |roundR beta (FLX_exp prec) rs
          (roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x -
           roundR beta (FLX_exp prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) - (x - y)|
          / |x - y| ≤ u_ro beta prec * subCond x y) :=
  C07_generic_bounds beta (FLX_exp prec) _ _ rs hβ x y _ hS
    (FLX_N_operand_bound beta prec cx hβ x) (FLX_N_operand_bound beta prec cy hβ y)

end FLX

section FLT

variable (beta : Int) [ValidRadix beta]
variable (emin prec : Int) [Prec_gt_0 prec]

/-- Operand bound for FLT (any valid rounding), from FloatSpec's
`relative_error_FLT_ex`; keeps the normal-range magnitude hypothesis. -/
theorem FLT_operand_bound (rnd : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rnd] (hβ : 1 < beta) (x : ℝ)
    (hmag : (beta : ℝ) ^ (emin + prec - 1) ≤ |x|) :
    |roundR beta (FLT_exp emin prec) rnd x - x| ≤ (beta : ℝ) ^ (-prec + 1) * |x| := by
  obtain ⟨eps, heps, hr⟩ := relative_error_FLT_ex (beta := beta) (emin := emin) (prec := prec) rnd x hβ hmag
  have hr' : roundR beta (FLT_exp emin prec) rnd x = x * (1 + eps) := hr
  rw [hr', show x * (1 + eps) - x = x * eps by ring, abs_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right heps.le (abs_nonneg x)

/-- C07, FLT (gradual underflow), arbitrary valid roundings.  Both original
operands must lie in the normal range `β^(emin+p-1) ≤ |·|`; the subtraction
itself needs no range hypothesis (Sterbenz holds for every monotone format,
subnormal differences included). -/
theorem C07_FLT
    (rx ry rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rx] [FloatSpec.Core.Generic_fmt.Valid_rnd ry] [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hxmag : (beta : ℝ) ^ (emin + prec - 1) ≤ |x|)
    (hymag : (beta : ℝ) ^ (emin + prec - 1) ≤ |y|)
    (hS : roundR beta (FLT_exp emin prec) ry y / 2 ≤ roundR beta (FLT_exp emin prec) rx x ∧
          roundR beta (FLT_exp emin prec) rx x ≤ 2 * roundR beta (FLT_exp emin prec) ry y) :
    |roundR beta (FLT_exp emin prec) rs
        (roundR beta (FLT_exp emin prec) rx x - roundR beta (FLT_exp emin prec) ry y) - (x - y)|
        ≤ (beta : ℝ) ^ (-prec + 1) * (|x| + |y|) ∧
    (x ≠ y →
      |roundR beta (FLT_exp emin prec) rs
          (roundR beta (FLT_exp emin prec) rx x - roundR beta (FLT_exp emin prec) ry y) - (x - y)|
          / |x - y| ≤ (beta : ℝ) ^ (-prec + 1) * subCond x y) :=
  C07_generic_bounds beta (FLT_exp emin prec) rx ry rs hβ x y _ hS
    (FLT_operand_bound beta emin prec rx hβ x hxmag)
    (FLT_operand_bound beta emin prec ry hβ y hymag)

/-- C07, FLT, round-to-nearest operands (from `relative_error_N_FLT`). -/
theorem C07_FLT_N
    (cx cy : Int → Bool) (rs : ℝ → Int) [FloatSpec.Core.Generic_fmt.Valid_rnd rs]
    (hβ : 1 < beta) (x y : ℝ)
    (hxmag : (beta : ℝ) ^ (emin + prec - 1) ≤ |x|)
    (hymag : (beta : ℝ) ^ (emin + prec - 1) ≤ |y|)
    (hS : roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y / 2 ≤
            roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x ∧
          roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x ≤
            2 * roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) :
    |roundR beta (FLT_exp emin prec) rs
        (roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x -
         roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) - (x - y)|
        ≤ u_ro beta prec * (|x| + |y|) ∧
    (x ≠ y →
      |roundR beta (FLT_exp emin prec) rs
          (roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cx) x -
           roundR beta (FLT_exp emin prec) (FloatSpec.Core.Generic_fmt.Znearest cy) y) - (x - y)|
          / |x - y| ≤ u_ro beta prec * subCond x y) :=
  C07_generic_bounds beta (FLT_exp emin prec) _ _ rs hβ x y _ hS
    (relative_error_N_FLT (beta := beta) (emin := emin) (prec := prec) (choice := cx) x hβ hxmag)
    (relative_error_N_FLT (beta := beta) (emin := emin) (prec := prec) (choice := cy) y hβ hymag)

end FLT

/-! ## C08: exact witness in a toy binary format

Format: radix 2, FLX precision 3 (unbounded exponent), round-to-nearest
operands with *any* tie-break (`choice`), and *any* valid rounding `rs` for
the subtraction.  All values are exact rationals; the rounding results are
computed through FloatSpec's own `roundR`, `cexp`, `mag` and `Znearest`
definitions. -/

section C08

/-- Precision 3 is positive. -/
instance precThreePos : Prec_gt_0 3 := ⟨by norm_num⟩

theorem mag_two_of_one_le_lt_two (x : ℝ) (h1 : 1 ≤ x) (h2 : x < 2) :
    FloatSpec.Core.Raux.mag 2 x = 1 :=
  FloatSpec.Core.Raux.mag_unique_pos 2 x 1 (by norm_num)
    ⟨by norm_num; exact h1, by norm_num; exact h2⟩

/-- In radix 2, precision 3, on `[1, 2)` rounding is `rnd (4x) / 4`. -/
theorem roundR_toy (rnd : ℝ → Int) (x : ℝ) (h1 : 1 ≤ x) (h2 : x < 2) :
    roundR 2 (FLX_exp 3) rnd x = (rnd (4 * x) : ℝ) / 4 := by
  unfold roundR FloatSpec.Core.Generic_fmt.scaled_mantissa FloatSpec.Core.Generic_fmt.cexp
  rw [mag_two_of_one_le_lt_two x h1 h2]
  norm_num [FLX_exp, FloatSpec.Core.FLX.FLX_exp]
  ring_nf

theorem Znearest_below_half (choice : Int → Bool) (r : ℝ) (n : Int)
    (hlo : (n : ℝ) ≤ r) (hhi : r < n + 1/2) : FloatSpec.Core.Generic_fmt.Znearest choice r = n := by
  have hf : FloatSpec.Core.Raux.Zfloor r = n := by
    unfold FloatSpec.Core.Raux.Zfloor; rw [Int.floor_eq_iff]; constructor <;> linarith
  unfold FloatSpec.Core.Generic_fmt.Znearest
  have hlt : r - (n : ℝ) < 2⁻¹ := by linarith
  simp [hf, FloatSpec.Core.Raux.Rcompare, hlt]

theorem Znearest_above_half (choice : Int → Bool) (r : ℝ) (n : Int)
    (hlo : (n : ℝ) + 1/2 < r) (hhi : r < n + 1) : FloatSpec.Core.Generic_fmt.Znearest choice r = n + 1 := by
  have hf : FloatSpec.Core.Raux.Zfloor r = n := by
    unfold FloatSpec.Core.Raux.Zfloor; rw [Int.floor_eq_iff]; constructor <;> linarith
  have hc : FloatSpec.Core.Raux.Zceil r = n + 1 := by
    unfold FloatSpec.Core.Raux.Zceil; rw [Int.ceil_eq_iff]; push_cast; constructor <;> linarith
  unfold FloatSpec.Core.Generic_fmt.Znearest
  have hnlt : ¬ r - (n : ℝ) < 2⁻¹ := by intro h; linarith
  have hne : r - (n : ℝ) ≠ 2⁻¹ := by intro h; linarith
  simp [hf, hc, FloatSpec.Core.Raux.Rcompare, hnlt, hne]

theorem toy_round_13_10 (c : Int → Bool) :
    roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest c) (13/10) = 5/4 := by
  rw [roundR_toy _ _ (by norm_num) (by norm_num),
    Znearest_below_half c _ 5 (by norm_num) (by norm_num)]
  norm_num

theorem toy_round_11_10 (c : Int → Bool) :
    roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest c) (11/10) = 1 := by
  rw [roundR_toy _ _ (by norm_num) (by norm_num),
    Znearest_below_half c _ 4 (by norm_num) (by norm_num)]
  norm_num

theorem toy_round_6_5 (c : Int → Bool) :
    roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest c) (6/5) = 5/4 := by
  rw [roundR_toy _ _ (by norm_num) (by norm_num),
    Znearest_above_half c _ 4 (by norm_num) (by norm_num)]
  norm_num

theorem toy_u_ro : u_ro 2 3 = 1/8 := by
  norm_num [u_ro]

/-- C08a.  `x = 13/10`, `y = 11/10`.  The rounded operands `5/4` and `1`
satisfy Sterbenz, their difference `1/4` is representable and the rounded
subtraction returns it exactly, yet the relative error against the true
difference `1/5` is `1/4 = 2·u_ro`, twice the unit roundoff.  The C07 bound
`u_ro · subCond = 3/2` holds with room to spare. -/
theorem C08a_exact_sub_inaccurate (cx cy : Int → Bool) (rs : ℝ → Int)
    [FloatSpec.Core.Generic_fmt.Valid_rnd rs] :
    let xt := roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest cx) (13/10)
    let yt := roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest cy) (11/10)
    let d := roundR 2 (FLX_exp 3) rs (xt - yt)
    generic_format 2 (FLX_exp 3) (xt - yt) ∧
    d = xt - yt ∧
    d = 1/4 ∧
    (13/10 - 11/10 : ℝ) = 1/5 ∧
    |d - (13/10 - 11/10)| / |(13/10 - 11/10 : ℝ)| = 1/4 ∧
    |d - (13/10 - 11/10)| / |(13/10 - 11/10 : ℝ)| = 2 * u_ro 2 3 ∧
    u_ro 2 3 < |d - (13/10 - 11/10)| / |(13/10 - 11/10 : ℝ)| ∧
    u_ro 2 3 * subCond (13/10) (11/10) = 3/2 := by
  intro xt yt d
  have hx : xt = 5/4 := toy_round_13_10 cx
  have hy : yt = 1 := toy_round_11_10 cy
  have hS : yt / 2 ≤ xt ∧ xt ≤ 2 * yt := by rw [hx, hy]; norm_num
  have hfmt := C05_sterbenz_rounded_operands 2 (FLX_exp 3) _ _ (by norm_num)
    (13/10) (11/10) hS
  have hd : d = xt - yt :=
    C06_round_sub_eq 2 (FLX_exp 3) _ _ rs (by norm_num) (13/10) (11/10) hS
  have hd' : d = 1/4 := by rw [hd, hx, hy]; norm_num
  refine ⟨hfmt, hd, hd', by norm_num, ?_, ?_, ?_, ?_⟩
  · rw [hd']; norm_num [abs_of_pos]
  · rw [hd', toy_u_ro]; norm_num [abs_of_pos]
  · rw [hd', toy_u_ro]; norm_num [abs_of_pos]
  · rw [toy_u_ro, subCond]; norm_num [abs_of_pos]

/-- C08b.  `x = 13/10`, `y = 6/5`.  Both operands round to `5/4`; the exact
subtraction returns `0` while the true difference is `1/10`: relative error
`1` (no correct digits). -/
theorem C08b_exact_sub_total_loss (cx cy : Int → Bool) (rs : ℝ → Int)
    [FloatSpec.Core.Generic_fmt.Valid_rnd rs] :
    let xt := roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest cx) (13/10)
    let yt := roundR 2 (FLX_exp 3) (FloatSpec.Core.Generic_fmt.Znearest cy) (6/5)
    let d := roundR 2 (FLX_exp 3) rs (xt - yt)
    generic_format 2 (FLX_exp 3) (xt - yt) ∧
    d = xt - yt ∧
    d = 0 ∧
    (13/10 - 6/5 : ℝ) = 1/10 ∧
    |d - (13/10 - 6/5)| / |(13/10 - 6/5 : ℝ)| = 1 := by
  intro xt yt d
  have hx : xt = 5/4 := toy_round_13_10 cx
  have hy : yt = 5/4 := toy_round_6_5 cy
  have hS : yt / 2 ≤ xt ∧ xt ≤ 2 * yt := by rw [hx, hy]; norm_num
  have hfmt := C05_sterbenz_rounded_operands 2 (FLX_exp 3) _ _ (by norm_num)
    (13/10) (6/5) hS
  have hd : d = xt - yt :=
    C06_round_sub_eq 2 (FLX_exp 3) _ _ rs (by norm_num) (13/10) (6/5) hS
  have hd' : d = 0 := by rw [hd, hx, hy]; norm_num
  refine ⟨hfmt, hd, hd', by norm_num, ?_⟩
  rw [hd']; norm_num [abs_of_pos]

end C08

end RLTFP001C
