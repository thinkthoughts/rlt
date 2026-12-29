/- RLT-RH-001 feasibility probe P1. Exploratory, not registered execution.
   Inspects existing Mathlib declarations only; states and proves no RLT-RH-001 obligation. -/
import Mathlib.NumberTheory.LSeries.Nonvanishing
open Lean Elab Command

#check @RiemannHypothesis
#print RiemannHypothesis
#check @riemannZeta_ne_zero_of_one_le_re
#check @riemannZeta_eq_zero_iff_of_re_nonpos
#check @riemannZeta_neg_two_mul_nat_add_one
#check @riemannZeta_one_sub
#check @riemannZeta_zero
#check @riemannZeta_one_ne_zero
#check @Set.sep_eq_self_iff_mem_true
#print axioms RiemannHypothesis
#print axioms riemannZeta
#print axioms riemannZeta_ne_zero_of_one_le_re
#print axioms riemannZeta_eq_zero_iff_of_re_nonpos
#print axioms riemannZeta_neg_two_mul_nat_add_one

partial def rltDeps (env : Environment) : List Name → NameSet → NameSet
  | [], s => s
  | n :: t, s => if s.contains n then rltDeps env t s else
    match env.find? n with
    | none => rltDeps env t s
    | some ci =>
      let extra := match ci with
        | .inductInfo v => v.ctors ++ v.all
        | .ctorInfo v => [v.induct]
        | .recInfo v => v.all
        | _ => []
      rltDeps env (ci.getUsedConstantsAsSet.toList ++ extra ++ t) (s.insert n)

def hasStr (ci : ConstantInfo) : Bool :=
  let p := fun e : Expr => match e with | .lit (.strVal _) => true | _ => false
  (ci.type.find? p).isSome || ((ci.value? (allowOpaque := true)).any fun v => (v.find? p).isSome)

elab "#closure " ids:ident* : command => do
  let env ← getEnv
  let c := rltDeps env (ids.toList.map (·.getId)) {}
  let mut th : Nat := 0; let mut df : Nat := 0; let mut ot : Nat := 0
  let mut ax : List Name := []; let mut str : List Name := []; let mut rh : List Name := []
  for n in c.toList do
    if let some ci := env.find? n then
      match ci with
      | .thmInfo _ => th := th+1
      | .defnInfo _ => df := df+1
      | .axiomInfo _ => ax := n :: ax
      | _ => ot := ot+1
      if hasStr ci then str := n :: str
      if (ci.type.find? (·.isConstOf ``RiemannHypothesis)).isSome then rh := n :: rh
  logInfo m!"closure of {ids.toList.map (·.getId)}: {c.size} constants; {th} theorems, {df} defs, {ot} other; axioms {ax}; with string literals {str.length} {str.take 8}; type mentions RiemannHypothesis {rh}"

#closure RiemannHypothesis
#closure riemannZeta_ne_zero_of_one_le_re
#closure riemannZeta_eq_zero_iff_of_re_nonpos
#closure RiemannHypothesis riemannZeta_ne_zero_of_one_le_re riemannZeta_eq_zero_iff_of_re_nonpos riemannZeta_neg_two_mul_nat_add_one
run_cmd do
  let env ← getEnv
  let l := env.constants.fold (init := ([] : List Name)) fun l n ci =>
    if ci.type.getUsedConstants.contains ``RiemannHypothesis then n :: l else l
  logInfo m!"declarations in this import whose type mentions RiemannHypothesis: {l}"
