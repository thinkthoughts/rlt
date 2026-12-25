import RLTFP001C.Subtraction

/-! Elaborated statement record for RLT-FP-001C (read by `replay.sh`). -/

set_option pp.fullNames true
set_option pp.funBinderTypes true
set_option pp.proofs false
set_option pp.letVarTypes true
set_option pp.numericTypes true

#check @RLTFP001C.C01_operand_error_decomposition
#check @RLTFP001C.C02_abs_sub_error_le
#check @RLTFP001C.C03_abs_sub_error_of_rel
#check @RLTFP001C.C03_abs_sub_error_of_rel_common
#print RLTFP001C.subCond
#check @RLTFP001C.one_le_subCond
#check @RLTFP001C.C04_rel_sub_error
#check @RLTFP001C.C05_sterbenz_rounded_operands
#check @RLTFP001C.C06_round_sub_eq
#check @RLTFP001C.C07_total_error_eq_operand_error
#check @RLTFP001C.C07_generic_bounds
#check @RLTFP001C.FLX_operand_bound
#check @RLTFP001C.FLX_N_operand_bound
#check @RLTFP001C.C07_FLX
#check @RLTFP001C.C07_FLX_N
#check @RLTFP001C.FLT_operand_bound
#check @RLTFP001C.C07_FLT
#check @RLTFP001C.C07_FLT_N
#check @RLTFP001C.roundR_toy
#check @RLTFP001C.C08a_exact_sub_inaccurate
#check @RLTFP001C.C08b_exact_sub_total_loss

-- upstream statements consumed (for side-by-side review)
#check @sterbenz
#check @FloatSpec.Core.Generic_fmt.generic_format_roundR
#check @FloatSpec.Core.Generic_fmt.roundR_generic
#check @relative_error_FLX_ex
#check @relative_error_N_FLX
#check @relative_error_FLT_ex
#check @relative_error_N_FLT
#print u_ro
