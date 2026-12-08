"""Generate closed endpoint equalities from the registered Fraction oracle."""
import sys
from pathlib import Path
from fractions import Fraction as Q
from itertools import product

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "oracle"))
from oracle import Interval, add, sub, mul, div, square, dyadic_hull

# Ordered, explicit inventory: points, zero-touching, sign crossing,
# negative-only, positive-only, non-dyadic, and dyadic endpoints.
INPUTS = [
    Interval(-2,-1), Interval(-1,0), Interval(0,0), Interval(0,1),
    Interval(1,2), Interval(-1,2), Interval(Q(-1,3),Q(2,3)),
    Interval(Q(1,7),Q(3,5)), Interval(Q(-7,4),Q(-1,8)),
]
BITS = (0,1,3,8,16)

def rat(x):
    x = Q(x)
    return f"(({x.numerator} : ℚ) / {x.denominator})"

def interval(i):
    return f"(⟨{rat(i.lo)}, {rat(i.hi)}⟩ : Interval ℚ)"

def cases():
    for i,j in product(INPUTS, repeat=2):
        for name, op in (("add",add),("sub",sub),("mul",mul)):
            yield f"Interval.Exact.{name} {interval(i)} {interval(j)}", op(i,j)
        if not j.contains(0):
            yield f"Interval.Exact.div {interval(i)} {interval(j)}", div(i,j)
    for i in INPUTS:
        yield f"Interval.Exact.powNat {interval(i)} 2", square(i)
        for bits in BITS:
            yield f"Interval.dyadicHull {bits} {interval(i)}", dyadic_hull(i,bits)

def main():
    print("import FloatLib.Numerics.Enclosure.Interval.Exact")
    print("import FloatLib.Numerics.Enclosure.Interval.Rounding")
    print("open FloatLib.Numerics")
    print("namespace RltPde002B")
    print("set_option maxRecDepth 10000")
    print("set_option maxHeartbeats 4000000")
    count = 0
    for count,(expr,expected) in enumerate(cases(),1):
        for field in ("lo","hi"):
            name = f"case_{count:04d}_{field}"
            print(f"theorem {name} : ({expr}).{field} = {rat(getattr(expected,field))} := by decide +kernel")
            print(f"#print axioms {name}")
    if count != 333:
        raise ValueError(f"Unexpected case count: {count}")
    print("end RltPde002B")

if __name__ == "__main__":
    main()
