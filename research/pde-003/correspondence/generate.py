"""Generate closed rational and FloatLib correspondence certificates."""
import sys
from pathlib import Path
from fractions import Fraction as Q
from itertools import product

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "oracle"))
from oracle import Interval, exact_range, natural, dyadic_hull

COEFF = (Q(-2), Q(-1,2), Q(0), Q(1,2), Q(2))
INPUTS = (Interval(-2,-1), Interval(-1,0), Interval(0,0),
          Interval(0,1), Interval(1,2), Interval(-1,2),
          Interval(Q(-1,3),Q(2,3)), Interval(Q(1,7),Q(3,5)))
BITS = (0,1,3,8)

def rat(x):
    x = Q(x)
    return f"(({x.numerator} : ℚ) / {x.denominator})"

def interval(i):
    return f"(⟨{rat(i.lo)}, {rat(i.hi)}⟩ : Interval ℚ)"

def point(x):
    return f"(Interval.point {rat(x)})"

def add(i,j):
    return f"(Interval.Exact.add {i} {j})"

def mul(i,j):
    return f"(Interval.Exact.mul {i} {j})"

def square(i):
    return f"(Interval.Exact.powNat {i} 2)"

def expanded(a,b,c,i):
    j = interval(i)
    return add(add(mul(point(a),square(j)),mul(point(b),j)),point(c))

def completed(a,b,c,i):
    j = interval(i)
    if not a:
        return add(mul(point(b),j),point(c))
    return add(mul(point(a),square(add(j,point(b/(2*a))))),
               point(c-b*b/(4*a)))

def evaluate(a,b,c,x):
    return f"({rat(a)} * {rat(x)} ^ 2 + {rat(b)} * {rat(x)} + {rat(c)})"

def statements():
    for k, ((a,b,c),i) in enumerate(product(product(COEFF,repeat=3),INPUTS),1):
        prefix = f"case_{k:04d}"
        r = exact_range(a,b,c,i)
        n = natural(a,b,c,i)
        for label,expr,expected in (("expanded",expanded(a,b,c,i),n),
                                     ("completed",completed(a,b,c,i),r.interval)):
            for field in ("lo","hi"):
                yield f"{prefix}_{label}_{field}", f"({expr}).{field} = {rat(getattr(expected,field))}"
        for label,x,y in (("min",r.argmin,r.interval.lo),("max",r.argmax,r.interval.hi)):
            yield f"{prefix}_{label}_witness", (f"{rat(i.lo)} ≤ {rat(x)} ∧ {rat(x)} ≤ {rat(i.hi)} ∧ "
                                                    f"{evaluate(a,b,c,x)} = {rat(y)}")
        for bits in BITS:
            d = dyadic_hull(r.interval,bits)
            expr = f"(Interval.dyadicHull {bits} {completed(a,b,c,i)})"
            for field in ("lo","hi"):
                yield f"{prefix}_grid_{bits}_{field}", f"{expr}.{field} = {rat(getattr(d,field))}"

def main():
    print("import FloatLib.Numerics.Enclosure.Interval.Exact")
    print("import FloatLib.Numerics.Enclosure.Interval.Rounding")
    print("open FloatLib.Numerics")
    print("namespace RltPde003B")
    print("set_option maxRecDepth 10000")
    print("set_option maxHeartbeats 4000000")
    count = 0
    for name,prop in statements():
        print(f"theorem {name} : {prop} := by decide +kernel")
        print(f"#print axioms {name}")
        count += 1
    if count != 14000:
        raise ValueError(f"Unexpected declaration count: {count}")
    print("end RltPde003B")

if __name__ == "__main__":
    main()
