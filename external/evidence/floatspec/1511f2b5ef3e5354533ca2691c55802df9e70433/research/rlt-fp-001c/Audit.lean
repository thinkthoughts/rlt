import RLTFP001C.Subtraction

/-! Axiom and statement audit for RLT-FP-001C.  Read by `replay.sh`;
the policy gate parses the `#print axioms` output. -/

set_option pp.fullNames true
set_option pp.funBinderTypes true

-- research declarations
#print axioms RLTFP001C.C01_operand_error_decomposition
#print axioms RLTFP001C.C02_abs_sub_error_le
#print axioms RLTFP001C.C03_abs_sub_error_of_rel
#print axioms RLTFP001C.C03_abs_sub_error_of_rel_common
#print axioms RLTFP001C.one_le_subCond
#print axioms RLTFP001C.C04_rel_sub_error
#print axioms RLTFP001C.C05_sterbenz_rounded_operands
#print axioms RLTFP001C.C06_round_sub_eq
#print axioms RLTFP001C.C07_total_error_eq_operand_error
#print axioms RLTFP001C.C07_generic_bounds
#print axioms RLTFP001C.FLX_operand_bound
#print axioms RLTFP001C.FLX_N_operand_bound
#print axioms RLTFP001C.C07_FLX
#print axioms RLTFP001C.C07_FLX_N
#print axioms RLTFP001C.FLT_operand_bound
#print axioms RLTFP001C.C07_FLT
#print axioms RLTFP001C.C07_FLT_N
#print axioms RLTFP001C.roundR_toy
#print axioms RLTFP001C.toy_round_13_10
#print axioms RLTFP001C.toy_round_11_10
#print axioms RLTFP001C.toy_round_6_5
#print axioms RLTFP001C.C08a_exact_sub_inaccurate
#print axioms RLTFP001C.C08b_exact_sub_total_loss

-- upstream FloatSpec theorems the module consumes
#print axioms sterbenz
#print axioms FloatSpec.Core.Generic_fmt.generic_format_roundR
#print axioms FloatSpec.Core.Generic_fmt.roundR_generic
#print axioms relative_error_FLX_ex
#print axioms relative_error_N_FLX
#print axioms relative_error_FLT_ex
#print axioms relative_error_N_FLT
#print axioms FloatSpec.Core.Raux.mag_unique_pos
