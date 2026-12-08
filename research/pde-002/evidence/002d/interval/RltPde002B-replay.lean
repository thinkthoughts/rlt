import FloatLib.Numerics.Enclosure.Interval.Exact
import FloatLib.Numerics.Enclosure.Interval.Rounding
open FloatLib.Numerics
namespace RltPde002B
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000
theorem case_0001_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0001_lo
theorem case_0001_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0001_hi
theorem case_0002_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0002_lo
theorem case_0002_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0002_hi
theorem case_0003_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0003_lo
theorem case_0003_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0003_hi
theorem case_0004_lo : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 2) := by decide +kernel
#print axioms case_0004_lo
theorem case_0004_hi : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0004_hi
theorem case_0005_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0005_lo
theorem case_0005_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0005_hi
theorem case_0006_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0006_lo
theorem case_0006_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0006_hi
theorem case_0007_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0007_lo
theorem case_0007_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0007_hi
theorem case_0008_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0008_lo
theorem case_0008_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0008_hi
theorem case_0009_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0009_lo
theorem case_0009_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0009_hi
theorem case_0010_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0010_lo
theorem case_0010_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0010_hi
theorem case_0011_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0011_lo
theorem case_0011_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0011_hi
theorem case_0012_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0012_lo
theorem case_0012_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0012_hi
theorem case_0013_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0013_lo
theorem case_0013_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0013_hi
theorem case_0014_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0014_lo
theorem case_0014_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0014_hi
theorem case_0015_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0015_lo
theorem case_0015_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0015_hi
theorem case_0016_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0016_lo
theorem case_0016_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0016_hi
theorem case_0017_lo : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0017_lo
theorem case_0017_hi : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 2) := by decide +kernel
#print axioms case_0017_hi
theorem case_0018_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0018_lo
theorem case_0018_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0018_hi
theorem case_0019_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0019_lo
theorem case_0019_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0019_hi
theorem case_0020_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0020_lo
theorem case_0020_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0020_hi
theorem case_0021_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 3) := by decide +kernel
#print axioms case_0021_lo
theorem case_0021_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0021_hi
theorem case_0022_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-8 : ℚ) / 3) := by decide +kernel
#print axioms case_0022_lo
theorem case_0022_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0022_hi
theorem case_0023_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0023_lo
theorem case_0023_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0023_hi
theorem case_0024_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 7) := by decide +kernel
#print axioms case_0024_lo
theorem case_0024_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 5) := by decide +kernel
#print axioms case_0024_hi
theorem case_0025_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 5) := by decide +kernel
#print axioms case_0025_lo
theorem case_0025_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-8 : ℚ) / 7) := by decide +kernel
#print axioms case_0025_hi
theorem case_0026_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 5) := by decide +kernel
#print axioms case_0026_lo
theorem case_0026_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 7) := by decide +kernel
#print axioms case_0026_hi
theorem case_0027_lo : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-14 : ℚ) / 1) := by decide +kernel
#print axioms case_0027_lo
theorem case_0027_hi : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-5 : ℚ) / 3) := by decide +kernel
#print axioms case_0027_hi
theorem case_0028_lo : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-15 : ℚ) / 4) := by decide +kernel
#print axioms case_0028_lo
theorem case_0028_hi : (Interval.Exact.add (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-9 : ℚ) / 8) := by decide +kernel
#print axioms case_0028_hi
theorem case_0029_lo : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-15 : ℚ) / 8) := by decide +kernel
#print axioms case_0029_lo
theorem case_0029_hi : (Interval.Exact.sub (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 4) := by decide +kernel
#print axioms case_0029_hi
theorem case_0030_lo : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 8) := by decide +kernel
#print axioms case_0030_lo
theorem case_0030_hi : (Interval.Exact.mul (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 2) := by decide +kernel
#print axioms case_0030_hi
theorem case_0031_lo : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((4 : ℚ) / 7) := by decide +kernel
#print axioms case_0031_lo
theorem case_0031_hi : (Interval.Exact.div (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((16 : ℚ) / 1) := by decide +kernel
#print axioms case_0031_hi
theorem case_0032_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0032_lo
theorem case_0032_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0032_hi
theorem case_0033_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0033_lo
theorem case_0033_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0033_hi
theorem case_0034_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0034_lo
theorem case_0034_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0034_hi
theorem case_0035_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0035_lo
theorem case_0035_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0035_hi
theorem case_0036_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0036_lo
theorem case_0036_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0036_hi
theorem case_0037_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0037_lo
theorem case_0037_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0037_hi
theorem case_0038_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0038_lo
theorem case_0038_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0038_hi
theorem case_0039_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0039_lo
theorem case_0039_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0039_hi
theorem case_0040_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0040_lo
theorem case_0040_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0040_hi
theorem case_0041_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0041_lo
theorem case_0041_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0041_hi
theorem case_0042_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0042_lo
theorem case_0042_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0042_hi
theorem case_0043_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0043_lo
theorem case_0043_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0043_hi
theorem case_0044_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0044_lo
theorem case_0044_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0044_hi
theorem case_0045_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0045_lo
theorem case_0045_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0045_hi
theorem case_0046_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0046_lo
theorem case_0046_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0046_hi
theorem case_0047_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0047_lo
theorem case_0047_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0047_hi
theorem case_0048_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0048_lo
theorem case_0048_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0048_hi
theorem case_0049_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0049_lo
theorem case_0049_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0049_hi
theorem case_0050_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0050_lo
theorem case_0050_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0050_hi
theorem case_0051_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0051_lo
theorem case_0051_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0051_hi
theorem case_0052_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0052_lo
theorem case_0052_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0052_hi
theorem case_0053_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-5 : ℚ) / 3) := by decide +kernel
#print axioms case_0053_lo
theorem case_0053_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0053_hi
theorem case_0054_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0054_lo
theorem case_0054_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0054_hi
theorem case_0055_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 7) := by decide +kernel
#print axioms case_0055_lo
theorem case_0055_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0055_hi
theorem case_0056_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-8 : ℚ) / 5) := by decide +kernel
#print axioms case_0056_lo
theorem case_0056_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 7) := by decide +kernel
#print axioms case_0056_hi
theorem case_0057_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0057_lo
theorem case_0057_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0057_hi
theorem case_0058_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 1) := by decide +kernel
#print axioms case_0058_lo
theorem case_0058_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0058_hi
theorem case_0059_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 4) := by decide +kernel
#print axioms case_0059_lo
theorem case_0059_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0059_hi
theorem case_0060_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 8) := by decide +kernel
#print axioms case_0060_lo
theorem case_0060_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0060_hi
theorem case_0061_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0061_lo
theorem case_0061_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0061_hi
theorem case_0062_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0062_lo
theorem case_0062_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 1) := by decide +kernel
#print axioms case_0062_hi
theorem case_0063_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0063_lo
theorem case_0063_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0063_hi
theorem case_0064_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0064_lo
theorem case_0064_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0064_hi
theorem case_0065_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0065_lo
theorem case_0065_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0065_hi
theorem case_0066_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0066_lo
theorem case_0066_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0066_hi
theorem case_0067_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0067_lo
theorem case_0067_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0067_hi
theorem case_0068_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0068_lo
theorem case_0068_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0068_hi
theorem case_0069_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0069_lo
theorem case_0069_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0069_hi
theorem case_0070_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0070_lo
theorem case_0070_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0070_hi
theorem case_0071_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0071_lo
theorem case_0071_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0071_hi
theorem case_0072_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0072_lo
theorem case_0072_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0072_hi
theorem case_0073_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0073_lo
theorem case_0073_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0073_hi
theorem case_0074_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0074_lo
theorem case_0074_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0074_hi
theorem case_0075_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0075_lo
theorem case_0075_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0075_hi
theorem case_0076_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0076_lo
theorem case_0076_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0076_hi
theorem case_0077_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0077_lo
theorem case_0077_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0077_hi
theorem case_0078_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0078_lo
theorem case_0078_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0078_hi
theorem case_0079_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0079_lo
theorem case_0079_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0079_hi
theorem case_0080_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0080_lo
theorem case_0080_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0080_hi
theorem case_0081_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0081_lo
theorem case_0081_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0081_hi
theorem case_0082_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0082_lo
theorem case_0082_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0082_hi
theorem case_0083_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0083_lo
theorem case_0083_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0083_hi
theorem case_0084_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0084_lo
theorem case_0084_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0084_hi
theorem case_0085_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0085_lo
theorem case_0085_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0085_hi
theorem case_0086_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0086_lo
theorem case_0086_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0086_hi
theorem case_0087_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0087_lo
theorem case_0087_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 7) := by decide +kernel
#print axioms case_0087_hi
theorem case_0088_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0088_lo
theorem case_0088_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0088_hi
theorem case_0089_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0089_lo
theorem case_0089_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0089_hi
theorem case_0090_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0090_lo
theorem case_0090_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0090_hi
theorem case_0091_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 8) := by decide +kernel
#print axioms case_0091_lo
theorem case_0091_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0091_hi
theorem case_0092_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0092_lo
theorem case_0092_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0092_hi
theorem case_0093_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0093_lo
theorem case_0093_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0093_hi
theorem case_0094_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0094_lo
theorem case_0094_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0094_hi
theorem case_0095_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0095_lo
theorem case_0095_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0095_hi
theorem case_0096_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0096_lo
theorem case_0096_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0096_hi
theorem case_0097_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0097_lo
theorem case_0097_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0097_hi
theorem case_0098_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0098_lo
theorem case_0098_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0098_hi
theorem case_0099_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0099_lo
theorem case_0099_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0099_hi
theorem case_0100_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0100_lo
theorem case_0100_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0100_hi
theorem case_0101_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0101_lo
theorem case_0101_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0101_hi
theorem case_0102_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0102_lo
theorem case_0102_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0102_hi
theorem case_0103_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0103_lo
theorem case_0103_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0103_hi
theorem case_0104_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0104_lo
theorem case_0104_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0104_hi
theorem case_0105_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0105_lo
theorem case_0105_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0105_hi
theorem case_0106_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0106_lo
theorem case_0106_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0106_hi
theorem case_0107_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0107_lo
theorem case_0107_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0107_hi
theorem case_0108_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0108_lo
theorem case_0108_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0108_hi
theorem case_0109_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0109_lo
theorem case_0109_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0109_hi
theorem case_0110_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0110_lo
theorem case_0110_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0110_hi
theorem case_0111_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0111_lo
theorem case_0111_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0111_hi
theorem case_0112_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0112_lo
theorem case_0112_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0112_hi
theorem case_0113_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0113_lo
theorem case_0113_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0113_hi
theorem case_0114_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0114_lo
theorem case_0114_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 3) := by decide +kernel
#print axioms case_0114_hi
theorem case_0115_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0115_lo
theorem case_0115_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0115_hi
theorem case_0116_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0116_lo
theorem case_0116_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0116_hi
theorem case_0117_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0117_lo
theorem case_0117_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 5) := by decide +kernel
#print axioms case_0117_hi
theorem case_0118_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0118_lo
theorem case_0118_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 7) := by decide +kernel
#print axioms case_0118_hi
theorem case_0119_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0119_lo
theorem case_0119_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0119_hi
theorem case_0120_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0120_lo
theorem case_0120_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 1) := by decide +kernel
#print axioms case_0120_hi
theorem case_0121_lo : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0121_lo
theorem case_0121_hi : (Interval.Exact.add (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 8) := by decide +kernel
#print axioms case_0121_hi
theorem case_0122_lo : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 8) := by decide +kernel
#print axioms case_0122_lo
theorem case_0122_hi : (Interval.Exact.sub (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((11 : ℚ) / 4) := by decide +kernel
#print axioms case_0122_hi
theorem case_0123_lo : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0123_lo
theorem case_0123_hi : (Interval.Exact.mul (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0123_hi
theorem case_0124_lo : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-8 : ℚ) / 1) := by decide +kernel
#print axioms case_0124_lo
theorem case_0124_hi : (Interval.Exact.div (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0124_hi
theorem case_0125_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0125_lo
theorem case_0125_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0125_hi
theorem case_0126_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0126_lo
theorem case_0126_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0126_hi
theorem case_0127_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0127_lo
theorem case_0127_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0127_hi
theorem case_0128_lo : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0128_lo
theorem case_0128_hi : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 2) := by decide +kernel
#print axioms case_0128_hi
theorem case_0129_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0129_lo
theorem case_0129_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0129_hi
theorem case_0130_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0130_lo
theorem case_0130_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0130_hi
theorem case_0131_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0131_lo
theorem case_0131_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0131_hi
theorem case_0132_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0132_lo
theorem case_0132_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0132_hi
theorem case_0133_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0133_lo
theorem case_0133_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0133_hi
theorem case_0134_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0134_lo
theorem case_0134_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0134_hi
theorem case_0135_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0135_lo
theorem case_0135_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0135_hi
theorem case_0136_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0136_lo
theorem case_0136_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0136_hi
theorem case_0137_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0137_lo
theorem case_0137_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0137_hi
theorem case_0138_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0138_lo
theorem case_0138_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0138_hi
theorem case_0139_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0139_lo
theorem case_0139_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0139_hi
theorem case_0140_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0140_lo
theorem case_0140_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0140_hi
theorem case_0141_lo : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 2) := by decide +kernel
#print axioms case_0141_lo
theorem case_0141_hi : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0141_hi
theorem case_0142_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0142_lo
theorem case_0142_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0142_hi
theorem case_0143_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0143_lo
theorem case_0143_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0143_hi
theorem case_0144_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0144_lo
theorem case_0144_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0144_hi
theorem case_0145_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0145_lo
theorem case_0145_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0145_hi
theorem case_0146_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0146_lo
theorem case_0146_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 3) := by decide +kernel
#print axioms case_0146_hi
theorem case_0147_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0147_lo
theorem case_0147_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0147_hi
theorem case_0148_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((8 : ℚ) / 7) := by decide +kernel
#print axioms case_0148_lo
theorem case_0148_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 5) := by decide +kernel
#print axioms case_0148_hi
theorem case_0149_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 5) := by decide +kernel
#print axioms case_0149_lo
theorem case_0149_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 7) := by decide +kernel
#print axioms case_0149_hi
theorem case_0150_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0150_lo
theorem case_0150_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 5) := by decide +kernel
#print axioms case_0150_hi
theorem case_0151_lo : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((5 : ℚ) / 3) := by decide +kernel
#print axioms case_0151_lo
theorem case_0151_hi : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((14 : ℚ) / 1) := by decide +kernel
#print axioms case_0151_hi
theorem case_0152_lo : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 4) := by decide +kernel
#print axioms case_0152_lo
theorem case_0152_hi : (Interval.Exact.add (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 8) := by decide +kernel
#print axioms case_0152_hi
theorem case_0153_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((9 : ℚ) / 8) := by decide +kernel
#print axioms case_0153_lo
theorem case_0153_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 4) := by decide +kernel
#print axioms case_0153_hi
theorem case_0154_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 2) := by decide +kernel
#print axioms case_0154_lo
theorem case_0154_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0154_hi
theorem case_0155_lo : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-16 : ℚ) / 1) := by decide +kernel
#print axioms case_0155_lo
theorem case_0155_hi : (Interval.Exact.div (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-4 : ℚ) / 7) := by decide +kernel
#print axioms case_0155_hi
theorem case_0156_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0156_lo
theorem case_0156_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0156_hi
theorem case_0157_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0157_lo
theorem case_0157_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0157_hi
theorem case_0158_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 1) := by decide +kernel
#print axioms case_0158_lo
theorem case_0158_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0158_hi
theorem case_0159_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0159_lo
theorem case_0159_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0159_hi
theorem case_0160_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0160_lo
theorem case_0160_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0160_hi
theorem case_0161_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0161_lo
theorem case_0161_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0161_hi
theorem case_0162_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0162_lo
theorem case_0162_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0162_hi
theorem case_0163_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0163_lo
theorem case_0163_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0163_hi
theorem case_0164_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0164_lo
theorem case_0164_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0164_hi
theorem case_0165_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0165_lo
theorem case_0165_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0165_hi
theorem case_0166_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0166_lo
theorem case_0166_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0166_hi
theorem case_0167_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0167_lo
theorem case_0167_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0167_hi
theorem case_0168_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0168_lo
theorem case_0168_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0168_hi
theorem case_0169_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0169_lo
theorem case_0169_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0169_hi
theorem case_0170_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0170_lo
theorem case_0170_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0170_hi
theorem case_0171_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0171_lo
theorem case_0171_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0171_hi
theorem case_0172_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0172_lo
theorem case_0172_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0172_hi
theorem case_0173_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0173_lo
theorem case_0173_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0173_hi
theorem case_0174_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 1) := by decide +kernel
#print axioms case_0174_lo
theorem case_0174_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 1) := by decide +kernel
#print axioms case_0174_hi
theorem case_0175_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0175_lo
theorem case_0175_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0175_hi
theorem case_0176_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0176_lo
theorem case_0176_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0176_hi
theorem case_0177_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-5 : ℚ) / 3) := by decide +kernel
#print axioms case_0177_lo
theorem case_0177_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 3) := by decide +kernel
#print axioms case_0177_hi
theorem case_0178_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0178_lo
theorem case_0178_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0178_hi
theorem case_0179_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 7) := by decide +kernel
#print axioms case_0179_lo
theorem case_0179_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 5) := by decide +kernel
#print axioms case_0179_hi
theorem case_0180_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-8 : ℚ) / 5) := by decide +kernel
#print axioms case_0180_lo
theorem case_0180_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 7) := by decide +kernel
#print axioms case_0180_hi
theorem case_0181_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0181_lo
theorem case_0181_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 5) := by decide +kernel
#print axioms case_0181_hi
theorem case_0182_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 1) := by decide +kernel
#print axioms case_0182_lo
theorem case_0182_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((14 : ℚ) / 1) := by decide +kernel
#print axioms case_0182_hi
theorem case_0183_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 4) := by decide +kernel
#print axioms case_0183_lo
theorem case_0183_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 8) := by decide +kernel
#print axioms case_0183_hi
theorem case_0184_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 8) := by decide +kernel
#print axioms case_0184_lo
theorem case_0184_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 4) := by decide +kernel
#print axioms case_0184_hi
theorem case_0185_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 2) := by decide +kernel
#print axioms case_0185_lo
theorem case_0185_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0185_hi
theorem case_0186_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-16 : ℚ) / 1) := by decide +kernel
#print axioms case_0186_lo
theorem case_0186_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 1) := by decide +kernel
#print axioms case_0186_hi
theorem case_0187_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 3) := by decide +kernel
#print axioms case_0187_lo
theorem case_0187_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0187_hi
theorem case_0188_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0188_lo
theorem case_0188_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0188_hi
theorem case_0189_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0189_lo
theorem case_0189_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0189_hi
theorem case_0190_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0190_lo
theorem case_0190_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0190_hi
theorem case_0191_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0191_lo
theorem case_0191_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0191_hi
theorem case_0192_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0192_lo
theorem case_0192_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 3) := by decide +kernel
#print axioms case_0192_hi
theorem case_0193_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0193_lo
theorem case_0193_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 3) := by decide +kernel
#print axioms case_0193_hi
theorem case_0194_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0194_lo
theorem case_0194_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0194_hi
theorem case_0195_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0195_lo
theorem case_0195_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0195_hi
theorem case_0196_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0196_lo
theorem case_0196_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0196_hi
theorem case_0197_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0197_lo
theorem case_0197_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 3) := by decide +kernel
#print axioms case_0197_hi
theorem case_0198_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0198_lo
theorem case_0198_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0198_hi
theorem case_0199_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0199_lo
theorem case_0199_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0199_hi
theorem case_0200_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0200_lo
theorem case_0200_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0200_hi
theorem case_0201_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 3) := by decide +kernel
#print axioms case_0201_lo
theorem case_0201_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0201_hi
theorem case_0202_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0202_lo
theorem case_0202_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0202_hi
theorem case_0203_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 3) := by decide +kernel
#print axioms case_0203_lo
theorem case_0203_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 3) := by decide +kernel
#print axioms case_0203_hi
theorem case_0204_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 3) := by decide +kernel
#print axioms case_0204_lo
theorem case_0204_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0204_hi
theorem case_0205_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 3) := by decide +kernel
#print axioms case_0205_lo
theorem case_0205_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 3) := by decide +kernel
#print axioms case_0205_hi
theorem case_0206_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0206_lo
theorem case_0206_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0206_hi
theorem case_0207_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 3) := by decide +kernel
#print axioms case_0207_lo
theorem case_0207_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 3) := by decide +kernel
#print axioms case_0207_hi
theorem case_0208_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0208_lo
theorem case_0208_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0208_hi
theorem case_0209_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 9) := by decide +kernel
#print axioms case_0209_lo
theorem case_0209_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((4 : ℚ) / 9) := by decide +kernel
#print axioms case_0209_hi
theorem case_0210_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 21) := by decide +kernel
#print axioms case_0210_lo
theorem case_0210_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((19 : ℚ) / 15) := by decide +kernel
#print axioms case_0210_hi
theorem case_0211_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-14 : ℚ) / 15) := by decide +kernel
#print axioms case_0211_lo
theorem case_0211_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((11 : ℚ) / 21) := by decide +kernel
#print axioms case_0211_hi
theorem case_0212_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 5) := by decide +kernel
#print axioms case_0212_lo
theorem case_0212_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 5) := by decide +kernel
#print axioms case_0212_hi
theorem case_0213_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 3) := by decide +kernel
#print axioms case_0213_lo
theorem case_0213_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((14 : ℚ) / 3) := by decide +kernel
#print axioms case_0213_hi
theorem case_0214_lo : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-25 : ℚ) / 12) := by decide +kernel
#print axioms case_0214_lo
theorem case_0214_hi : (Interval.Exact.add (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 24) := by decide +kernel
#print axioms case_0214_hi
theorem case_0215_lo : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-5 : ℚ) / 24) := by decide +kernel
#print axioms case_0215_lo
theorem case_0215_hi : (Interval.Exact.sub (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((29 : ℚ) / 12) := by decide +kernel
#print axioms case_0215_hi
theorem case_0216_lo : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 6) := by decide +kernel
#print axioms case_0216_lo
theorem case_0216_hi : (Interval.Exact.mul (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 12) := by decide +kernel
#print axioms case_0216_hi
theorem case_0217_lo : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-16 : ℚ) / 3) := by decide +kernel
#print axioms case_0217_lo
theorem case_0217_hi : (Interval.Exact.div (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 3) := by decide +kernel
#print axioms case_0217_hi
theorem case_0218_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 7) := by decide +kernel
#print axioms case_0218_lo
theorem case_0218_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 5) := by decide +kernel
#print axioms case_0218_hi
theorem case_0219_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((8 : ℚ) / 7) := by decide +kernel
#print axioms case_0219_lo
theorem case_0219_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 5) := by decide +kernel
#print axioms case_0219_hi
theorem case_0220_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 5) := by decide +kernel
#print axioms case_0220_lo
theorem case_0220_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 7) := by decide +kernel
#print axioms case_0220_hi
theorem case_0221_lo : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0221_lo
theorem case_0221_hi : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 14) := by decide +kernel
#print axioms case_0221_hi
theorem case_0222_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 7) := by decide +kernel
#print axioms case_0222_lo
theorem case_0222_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0222_hi
theorem case_0223_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0223_lo
theorem case_0223_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 5) := by decide +kernel
#print axioms case_0223_hi
theorem case_0224_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0224_lo
theorem case_0224_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0224_hi
theorem case_0225_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0225_lo
theorem case_0225_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0225_hi
theorem case_0226_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0226_lo
theorem case_0226_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0226_hi
theorem case_0227_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0227_lo
theorem case_0227_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0227_hi
theorem case_0228_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0228_lo
theorem case_0228_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 5) := by decide +kernel
#print axioms case_0228_hi
theorem case_0229_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 7) := by decide +kernel
#print axioms case_0229_lo
theorem case_0229_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0229_hi
theorem case_0230_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0230_lo
theorem case_0230_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0230_hi
theorem case_0231_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((8 : ℚ) / 7) := by decide +kernel
#print axioms case_0231_lo
theorem case_0231_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 5) := by decide +kernel
#print axioms case_0231_hi
theorem case_0232_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 7) := by decide +kernel
#print axioms case_0232_lo
theorem case_0232_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-2 : ℚ) / 5) := by decide +kernel
#print axioms case_0232_hi
theorem case_0233_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 7) := by decide +kernel
#print axioms case_0233_lo
theorem case_0233_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 5) := by decide +kernel
#print axioms case_0233_hi
theorem case_0234_lo : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 14) := by decide +kernel
#print axioms case_0234_lo
theorem case_0234_hi : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 5) := by decide +kernel
#print axioms case_0234_hi
theorem case_0235_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-6 : ℚ) / 7) := by decide +kernel
#print axioms case_0235_lo
theorem case_0235_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 5) := by decide +kernel
#print axioms case_0235_hi
theorem case_0236_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 7) := by decide +kernel
#print axioms case_0236_lo
theorem case_0236_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((8 : ℚ) / 5) := by decide +kernel
#print axioms case_0236_hi
theorem case_0237_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 5) := by decide +kernel
#print axioms case_0237_lo
theorem case_0237_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 5) := by decide +kernel
#print axioms case_0237_hi
theorem case_0238_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-4 : ℚ) / 21) := by decide +kernel
#print axioms case_0238_lo
theorem case_0238_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((19 : ℚ) / 15) := by decide +kernel
#print axioms case_0238_hi
theorem case_0239_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 21) := by decide +kernel
#print axioms case_0239_lo
theorem case_0239_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((14 : ℚ) / 15) := by decide +kernel
#print axioms case_0239_hi
theorem case_0240_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 5) := by decide +kernel
#print axioms case_0240_lo
theorem case_0240_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 5) := by decide +kernel
#print axioms case_0240_hi
theorem case_0241_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((2 : ℚ) / 7) := by decide +kernel
#print axioms case_0241_lo
theorem case_0241_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((6 : ℚ) / 5) := by decide +kernel
#print axioms case_0241_hi
theorem case_0242_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-16 : ℚ) / 35) := by decide +kernel
#print axioms case_0242_lo
theorem case_0242_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((16 : ℚ) / 35) := by decide +kernel
#print axioms case_0242_hi
theorem case_0243_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 49) := by decide +kernel
#print axioms case_0243_lo
theorem case_0243_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((9 : ℚ) / 25) := by decide +kernel
#print axioms case_0243_hi
theorem case_0244_lo : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((5 : ℚ) / 21) := by decide +kernel
#print axioms case_0244_lo
theorem case_0244_hi : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((21 : ℚ) / 5) := by decide +kernel
#print axioms case_0244_hi
theorem case_0245_lo : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-45 : ℚ) / 28) := by decide +kernel
#print axioms case_0245_lo
theorem case_0245_hi : (Interval.Exact.add (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((19 : ℚ) / 40) := by decide +kernel
#print axioms case_0245_hi
theorem case_0246_lo : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((15 : ℚ) / 56) := by decide +kernel
#print axioms case_0246_lo
theorem case_0246_hi : (Interval.Exact.sub (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((47 : ℚ) / 20) := by decide +kernel
#print axioms case_0246_hi
theorem case_0247_lo : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-21 : ℚ) / 20) := by decide +kernel
#print axioms case_0247_lo
theorem case_0247_hi : (Interval.Exact.mul (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 56) := by decide +kernel
#print axioms case_0247_hi
theorem case_0248_lo : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-24 : ℚ) / 5) := by decide +kernel
#print axioms case_0248_lo
theorem case_0248_hi : (Interval.Exact.div (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-4 : ℚ) / 49) := by decide +kernel
#print axioms case_0248_hi
theorem case_0249_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-15 : ℚ) / 4) := by decide +kernel
#print axioms case_0249_lo
theorem case_0249_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-9 : ℚ) / 8) := by decide +kernel
#print axioms case_0249_hi
theorem case_0250_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 4) := by decide +kernel
#print axioms case_0250_lo
theorem case_0250_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 8) := by decide +kernel
#print axioms case_0250_hi
theorem case_0251_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 8) := by decide +kernel
#print axioms case_0251_lo
theorem case_0251_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 2) := by decide +kernel
#print axioms case_0251_hi
theorem case_0252_lo : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 16) := by decide +kernel
#print axioms case_0252_lo
theorem case_0252_hi : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0252_hi
theorem case_0253_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 4) := by decide +kernel
#print axioms case_0253_lo
theorem case_0253_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0253_hi
theorem case_0254_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0254_lo
theorem case_0254_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 8) := by decide +kernel
#print axioms case_0254_hi
theorem case_0255_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0255_lo
theorem case_0255_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0255_hi
theorem case_0256_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0256_lo
theorem case_0256_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0256_hi
theorem case_0257_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0257_lo
theorem case_0257_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0257_hi
theorem case_0258_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0258_lo
theorem case_0258_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0258_hi
theorem case_0259_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0259_lo
theorem case_0259_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 8) := by decide +kernel
#print axioms case_0259_hi
theorem case_0260_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 4) := by decide +kernel
#print axioms case_0260_lo
theorem case_0260_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0260_hi
theorem case_0261_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0261_lo
theorem case_0261_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0261_hi
theorem case_0262_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 4) := by decide +kernel
#print axioms case_0262_lo
theorem case_0262_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 8) := by decide +kernel
#print axioms case_0262_hi
theorem case_0263_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-15 : ℚ) / 4) := by decide +kernel
#print axioms case_0263_lo
theorem case_0263_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-9 : ℚ) / 8) := by decide +kernel
#print axioms case_0263_hi
theorem case_0264_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 2) := by decide +kernel
#print axioms case_0264_lo
theorem case_0264_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0264_hi
theorem case_0265_lo : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0265_lo
theorem case_0265_hi : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 16) := by decide +kernel
#print axioms case_0265_hi
theorem case_0266_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-11 : ℚ) / 4) := by decide +kernel
#print axioms case_0266_lo
theorem case_0266_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((15 : ℚ) / 8) := by decide +kernel
#print axioms case_0266_hi
theorem case_0267_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-15 : ℚ) / 4) := by decide +kernel
#print axioms case_0267_lo
theorem case_0267_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 8) := by decide +kernel
#print axioms case_0267_hi
theorem case_0268_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 2) := by decide +kernel
#print axioms case_0268_lo
theorem case_0268_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 4) := by decide +kernel
#print axioms case_0268_hi
theorem case_0269_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-25 : ℚ) / 12) := by decide +kernel
#print axioms case_0269_lo
theorem case_0269_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 24) := by decide +kernel
#print axioms case_0269_hi
theorem case_0270_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-29 : ℚ) / 12) := by decide +kernel
#print axioms case_0270_lo
theorem case_0270_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 24) := by decide +kernel
#print axioms case_0270_hi
theorem case_0271_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 6) := by decide +kernel
#print axioms case_0271_lo
theorem case_0271_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((7 : ℚ) / 12) := by decide +kernel
#print axioms case_0271_hi
theorem case_0272_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-45 : ℚ) / 28) := by decide +kernel
#print axioms case_0272_lo
theorem case_0272_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((19 : ℚ) / 40) := by decide +kernel
#print axioms case_0272_hi
theorem case_0273_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-47 : ℚ) / 20) := by decide +kernel
#print axioms case_0273_lo
theorem case_0273_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-15 : ℚ) / 56) := by decide +kernel
#print axioms case_0273_hi
theorem case_0274_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-21 : ℚ) / 20) := by decide +kernel
#print axioms case_0274_lo
theorem case_0274_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 56) := by decide +kernel
#print axioms case_0274_hi
theorem case_0275_lo : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((-49 : ℚ) / 4) := by decide +kernel
#print axioms case_0275_lo
theorem case_0275_hi : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((-5 : ℚ) / 24) := by decide +kernel
#print axioms case_0275_hi
theorem case_0276_lo : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 2) := by decide +kernel
#print axioms case_0276_lo
theorem case_0276_hi : (Interval.Exact.add (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 4) := by decide +kernel
#print axioms case_0276_hi
theorem case_0277_lo : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-13 : ℚ) / 8) := by decide +kernel
#print axioms case_0277_lo
theorem case_0277_hi : (Interval.Exact.sub (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((13 : ℚ) / 8) := by decide +kernel
#print axioms case_0277_hi
theorem case_0278_lo : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 64) := by decide +kernel
#print axioms case_0278_lo
theorem case_0278_hi : (Interval.Exact.mul (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((49 : ℚ) / 16) := by decide +kernel
#print axioms case_0278_hi
theorem case_0279_lo : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 14) := by decide +kernel
#print axioms case_0279_lo
theorem case_0279_hi : (Interval.Exact.div (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((14 : ℚ) / 1) := by decide +kernel
#print axioms case_0279_hi
theorem case_0280_lo : (Interval.Exact.powNat (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0280_lo
theorem case_0280_hi : (Interval.Exact.powNat (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0280_hi
theorem case_0281_lo : (Interval.dyadicHull 0 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0281_lo
theorem case_0281_hi : (Interval.dyadicHull 0 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0281_hi
theorem case_0282_lo : (Interval.dyadicHull 1 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0282_lo
theorem case_0282_hi : (Interval.dyadicHull 1 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0282_hi
theorem case_0283_lo : (Interval.dyadicHull 3 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0283_lo
theorem case_0283_hi : (Interval.dyadicHull 3 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0283_hi
theorem case_0284_lo : (Interval.dyadicHull 8 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0284_lo
theorem case_0284_hi : (Interval.dyadicHull 8 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0284_hi
theorem case_0285_lo : (Interval.dyadicHull 16 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0285_lo
theorem case_0285_hi : (Interval.dyadicHull 16 (⟨((-2 : ℚ) / 1), ((-1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0285_hi
theorem case_0286_lo : (Interval.Exact.powNat (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0286_lo
theorem case_0286_hi : (Interval.Exact.powNat (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0286_hi
theorem case_0287_lo : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0287_lo
theorem case_0287_hi : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0287_hi
theorem case_0288_lo : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0288_lo
theorem case_0288_hi : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0288_hi
theorem case_0289_lo : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0289_lo
theorem case_0289_hi : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0289_hi
theorem case_0290_lo : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0290_lo
theorem case_0290_hi : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0290_hi
theorem case_0291_lo : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0291_lo
theorem case_0291_hi : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0291_hi
theorem case_0292_lo : (Interval.Exact.powNat (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0292_lo
theorem case_0292_hi : (Interval.Exact.powNat (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0292_hi
theorem case_0293_lo : (Interval.dyadicHull 0 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0293_lo
theorem case_0293_hi : (Interval.dyadicHull 0 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0293_hi
theorem case_0294_lo : (Interval.dyadicHull 1 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0294_lo
theorem case_0294_hi : (Interval.dyadicHull 1 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0294_hi
theorem case_0295_lo : (Interval.dyadicHull 3 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0295_lo
theorem case_0295_hi : (Interval.dyadicHull 3 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0295_hi
theorem case_0296_lo : (Interval.dyadicHull 8 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0296_lo
theorem case_0296_hi : (Interval.dyadicHull 8 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0296_hi
theorem case_0297_lo : (Interval.dyadicHull 16 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0297_lo
theorem case_0297_hi : (Interval.dyadicHull 16 (⟨((0 : ℚ) / 1), ((0 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0297_hi
theorem case_0298_lo : (Interval.Exact.powNat (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0298_lo
theorem case_0298_hi : (Interval.Exact.powNat (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0298_hi
theorem case_0299_lo : (Interval.dyadicHull 0 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0299_lo
theorem case_0299_hi : (Interval.dyadicHull 0 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0299_hi
theorem case_0300_lo : (Interval.dyadicHull 1 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0300_lo
theorem case_0300_hi : (Interval.dyadicHull 1 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0300_hi
theorem case_0301_lo : (Interval.dyadicHull 3 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0301_lo
theorem case_0301_hi : (Interval.dyadicHull 3 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0301_hi
theorem case_0302_lo : (Interval.dyadicHull 8 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0302_lo
theorem case_0302_hi : (Interval.dyadicHull 8 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0302_hi
theorem case_0303_lo : (Interval.dyadicHull 16 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0303_lo
theorem case_0303_hi : (Interval.dyadicHull 16 (⟨((0 : ℚ) / 1), ((1 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0303_hi
theorem case_0304_lo : (Interval.Exact.powNat (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0304_lo
theorem case_0304_hi : (Interval.Exact.powNat (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0304_hi
theorem case_0305_lo : (Interval.dyadicHull 0 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0305_lo
theorem case_0305_hi : (Interval.dyadicHull 0 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0305_hi
theorem case_0306_lo : (Interval.dyadicHull 1 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0306_lo
theorem case_0306_hi : (Interval.dyadicHull 1 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0306_hi
theorem case_0307_lo : (Interval.dyadicHull 3 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0307_lo
theorem case_0307_hi : (Interval.dyadicHull 3 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0307_hi
theorem case_0308_lo : (Interval.dyadicHull 8 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0308_lo
theorem case_0308_hi : (Interval.dyadicHull 8 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0308_hi
theorem case_0309_lo : (Interval.dyadicHull 16 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0309_lo
theorem case_0309_hi : (Interval.dyadicHull 16 (⟨((1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0309_hi
theorem case_0310_lo : (Interval.Exact.powNat (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) 2).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0310_lo
theorem case_0310_hi : (Interval.Exact.powNat (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ) 2).hi = ((4 : ℚ) / 1) := by decide +kernel
#print axioms case_0310_hi
theorem case_0311_lo : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0311_lo
theorem case_0311_hi : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0311_hi
theorem case_0312_lo : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0312_lo
theorem case_0312_hi : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0312_hi
theorem case_0313_lo : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0313_lo
theorem case_0313_hi : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0313_hi
theorem case_0314_lo : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0314_lo
theorem case_0314_hi : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0314_hi
theorem case_0315_lo : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0315_lo
theorem case_0315_hi : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 1), ((2 : ℚ) / 1)⟩ : Interval ℚ)).hi = ((2 : ℚ) / 1) := by decide +kernel
#print axioms case_0315_hi
theorem case_0316_lo : (Interval.Exact.powNat (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) 2).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0316_lo
theorem case_0316_hi : (Interval.Exact.powNat (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ) 2).hi = ((4 : ℚ) / 9) := by decide +kernel
#print axioms case_0316_hi
theorem case_0317_lo : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 1) := by decide +kernel
#print axioms case_0317_lo
theorem case_0317_hi : (Interval.dyadicHull 0 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0317_hi
theorem case_0318_lo : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-1 : ℚ) / 2) := by decide +kernel
#print axioms case_0318_lo
theorem case_0318_hi : (Interval.dyadicHull 1 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0318_hi
theorem case_0319_lo : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-3 : ℚ) / 8) := by decide +kernel
#print axioms case_0319_lo
theorem case_0319_hi : (Interval.dyadicHull 3 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((3 : ℚ) / 4) := by decide +kernel
#print axioms case_0319_hi
theorem case_0320_lo : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-43 : ℚ) / 128) := by decide +kernel
#print axioms case_0320_lo
theorem case_0320_hi : (Interval.dyadicHull 8 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((171 : ℚ) / 256) := by decide +kernel
#print axioms case_0320_hi
theorem case_0321_lo : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).lo = ((-10923 : ℚ) / 32768) := by decide +kernel
#print axioms case_0321_lo
theorem case_0321_hi : (Interval.dyadicHull 16 (⟨((-1 : ℚ) / 3), ((2 : ℚ) / 3)⟩ : Interval ℚ)).hi = ((43691 : ℚ) / 65536) := by decide +kernel
#print axioms case_0321_hi
theorem case_0322_lo : (Interval.Exact.powNat (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) 2).lo = ((1 : ℚ) / 49) := by decide +kernel
#print axioms case_0322_lo
theorem case_0322_hi : (Interval.Exact.powNat (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ) 2).hi = ((9 : ℚ) / 25) := by decide +kernel
#print axioms case_0322_hi
theorem case_0323_lo : (Interval.dyadicHull 0 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0323_lo
theorem case_0323_hi : (Interval.dyadicHull 0 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0323_hi
theorem case_0324_lo : (Interval.dyadicHull 1 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0324_lo
theorem case_0324_hi : (Interval.dyadicHull 1 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((1 : ℚ) / 1) := by decide +kernel
#print axioms case_0324_hi
theorem case_0325_lo : (Interval.dyadicHull 3 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((1 : ℚ) / 8) := by decide +kernel
#print axioms case_0325_lo
theorem case_0325_hi : (Interval.dyadicHull 3 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((5 : ℚ) / 8) := by decide +kernel
#print axioms case_0325_hi
theorem case_0326_lo : (Interval.dyadicHull 8 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((9 : ℚ) / 64) := by decide +kernel
#print axioms case_0326_lo
theorem case_0326_hi : (Interval.dyadicHull 8 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((77 : ℚ) / 128) := by decide +kernel
#print axioms case_0326_hi
theorem case_0327_lo : (Interval.dyadicHull 16 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).lo = ((4681 : ℚ) / 32768) := by decide +kernel
#print axioms case_0327_lo
theorem case_0327_hi : (Interval.dyadicHull 16 (⟨((1 : ℚ) / 7), ((3 : ℚ) / 5)⟩ : Interval ℚ)).hi = ((19661 : ℚ) / 32768) := by decide +kernel
#print axioms case_0327_hi
theorem case_0328_lo : (Interval.Exact.powNat (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) 2).lo = ((1 : ℚ) / 64) := by decide +kernel
#print axioms case_0328_lo
theorem case_0328_hi : (Interval.Exact.powNat (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ) 2).hi = ((49 : ℚ) / 16) := by decide +kernel
#print axioms case_0328_hi
theorem case_0329_lo : (Interval.dyadicHull 0 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0329_lo
theorem case_0329_hi : (Interval.dyadicHull 0 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0329_hi
theorem case_0330_lo : (Interval.dyadicHull 1 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-2 : ℚ) / 1) := by decide +kernel
#print axioms case_0330_lo
theorem case_0330_hi : (Interval.dyadicHull 1 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((0 : ℚ) / 1) := by decide +kernel
#print axioms case_0330_hi
theorem case_0331_lo : (Interval.dyadicHull 3 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0331_lo
theorem case_0331_hi : (Interval.dyadicHull 3 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0331_hi
theorem case_0332_lo : (Interval.dyadicHull 8 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0332_lo
theorem case_0332_hi : (Interval.dyadicHull 8 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0332_hi
theorem case_0333_lo : (Interval.dyadicHull 16 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).lo = ((-7 : ℚ) / 4) := by decide +kernel
#print axioms case_0333_lo
theorem case_0333_hi : (Interval.dyadicHull 16 (⟨((-7 : ℚ) / 4), ((-1 : ℚ) / 8)⟩ : Interval ℚ)).hi = ((-1 : ℚ) / 8) := by decide +kernel
#print axioms case_0333_hi
end RltPde002B
