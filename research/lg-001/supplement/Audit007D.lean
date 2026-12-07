import StatementCoverage
import Lean.Util.CollectAxioms

open Lean Elab Command

set_option maxHeartbeats 0 in
run_cmd do
  let env ← getEnv
  let modules : List Name := [`TwoValue, `ShiftedWindow, `Peeling, `IdealRows, `Correspondence, `PartitionLists, `Recursion, `StatementCoverage]
  let allowed : List Name := [`propext, `Classical.choice, `Quot.sound]
  let mut count := 0
  for (n, idx) in env.const2ModIdx.toList do
    let modName := env.allImportedModuleNames[idx.toNat]!
    if modules.contains modName then
      let axs ← collectAxioms n
      let axText := String.intercalate "," (axs.toList.map toString)
      liftIO <| IO.println s!"LG007D\t{modName}\t{n}\t{axText}"
      if axs.any (fun a => !allowed.contains a) then
        throwError "Disallowed axiom in {n}: {axs}"
      count := count + 1
  liftIO <| IO.println s!"LG007D_TOTAL\t{count}"
