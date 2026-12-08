import FloatLib.Numerics.Enclosure.Interval.Operations
import FloatLib.Numerics.Enclosure.Interval.Exact

open FloatLib.Numerics
namespace RltPde002CDomain

set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

-- Use the upstream checked-candidate constructor with an exact rational
-- carrier. This isolates the generic partial API from format overflow.
def exactRounder : OutwardRounding ℚ ℚ :=
  OutwardRounding.ofCandidates (fun x => some x) Interval.point

def I (a b : ℚ) : Interval ℚ := ⟨a,b⟩

theorem D01 : Interval.ofBounds? (fun x : ℚ => some x) 2 1 = none := by decide +kernel
theorem D02 : Interval.ofBounds? (fun x : ℚ => some x) 1 2 = some (I 1 2) := by decide +kernel
theorem D03 : Interval.ofBounds? (fun x : ℚ => some x) 0 0 = some (I 0 0) := by decide +kernel
theorem D04 : Interval.inv? exactRounder (I (-1) 1) = none := by decide +kernel
theorem D05 : Interval.inv? exactRounder (I 0 1) = none := by decide +kernel
theorem D06 : Interval.inv? exactRounder (I (-1) 0) = none := by decide +kernel
theorem D07 : Interval.inv? exactRounder (I 0 0) = none := by decide +kernel
theorem D08 : Interval.div? exactRounder (I 1 2) (I (-1) 1) = none := by decide +kernel
theorem D09 : Interval.div? exactRounder (I 1 2) (I 0 1) = none := by decide +kernel
theorem D10 : Interval.div? exactRounder (I 1 2) (I (-1) 0) = none := by decide +kernel
theorem D11 : Interval.div? exactRounder (I 1 2) (I 0 0) = none := by decide +kernel
theorem D12 : Interval.intersect? exactRounder (I 1 2) (I 3 4) = none := by decide +kernel
theorem D13 : Interval.intersect? exactRounder (I 1 2) (I 2 3) = some (I 2 2) := by decide +kernel
theorem D14 : Interval.intersect? exactRounder (I 2 1) (I 0 3) = none := by decide +kernel
theorem D15 : Interval.hull? exactRounder (I 2 1) (I 0 3) = none := by decide +kernel
theorem D16 : Interval.square? exactRounder (I (-1) 2) = some (I 0 4) := by decide +kernel
theorem D17 : Interval.mul? exactRounder (I (-1) 2) (I (-1) 2) = some (I (-2) 4) := by decide +kernel
theorem D18 : Interval.div? exactRounder (I 1 2) (I 1 (-1)) = some (I (-2) 2) := by decide +kernel
theorem D19 : Interval.Exact.inv (I (-1) 1) = I 1 (-1) := by decide +kernel
theorem D20 : Interval.inv? exactRounder (I 2 4) = some (I (1/4) (1/2)) := by decide +kernel
theorem D21 : Interval.inv? exactRounder (I (-4) (-2)) = some (I (-1/2) (-1/4)) := by decide +kernel
theorem D22 : Interval.div? exactRounder (I (-1) 2) (I 2 4) = some (I (-1/2) 1) := by decide +kernel
#print axioms D01
#print axioms D02
#print axioms D03
#print axioms D04
#print axioms D05
#print axioms D06
#print axioms D07
#print axioms D08
#print axioms D09
#print axioms D10
#print axioms D11
#print axioms D12
#print axioms D13
#print axioms D14
#print axioms D15
#print axioms D16
#print axioms D17
#print axioms D18
#print axioms D19
#print axioms D20
#print axioms D21
#print axioms D22

end RltPde002CDomain
