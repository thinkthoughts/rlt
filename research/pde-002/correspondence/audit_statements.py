"""Independent audit of the complete written endpoint theorem module."""
import argparse
import hashlib
import re
from fractions import Fraction as Q
from pathlib import Path

INPUTS = tuple((Q(a), Q(b)) for a,b in [
    ("-2","-1"),("-1","0"),("0","0"),("0","1"),("1","2"),
    ("-1","2"),("-1/3","2/3"),("1/7","3/5"),("-7/4","-1/8")
])
BITS = (0,1,3,8,16)
HEADER = [
    "import FloatLib.Numerics.Enclosure.Interval.Exact",
    "import FloatLib.Numerics.Enclosure.Interval.Rounding",
    "open FloatLib.Numerics",
    "namespace RltPde002B",
    "set_option maxRecDepth 10000",
    "set_option maxHeartbeats 4000000",
]

def require(ok, msg):
    if not ok:
        raise ValueError(msg)

def product_range(i,j):
    a,b = i
    c,d = j
    # Normalize negative-only intervals by reflection; apply sign cases.
    if b <= 0:
        lo,hi = product_nonnegative((-b,-a),j)
        return -hi,-lo
    if a >= 0:
        return product_nonnegative(i,j)
    if d <= 0:
        lo,hi = product_nonnegative((-d,-c),i)
        return -hi,-lo
    if c >= 0:
        return product_nonnegative(j,i)
    return min(a*d,b*c),max(a*c,b*d)

def product_nonnegative(i,j):
    a,b = i
    c,d = j
    require(0 <= a <= b and c <= d,"product domain")
    if c >= 0:
        return a*c,b*d
    if d <= 0:
        return b*c,a*d
    return b*c,b*d

def centered(i,j,subtract=False):
    m,r = (i[0]+i[1])/2,(i[1]-i[0])/2
    n,s = (j[0]+j[1])/2,(j[1]-j[0])/2
    center = m-n if subtract else m+n
    return center-(r+s),center+(r+s)

def quotient(i,j):
    c,d = j
    require(c*d > 0,"denominator includes zero")
    return product_range(i,(1/d,1/c))

def squared(i):
    a,b = i
    center,radius = (a+b)/2,(b-a)/2
    return max(Q(0),abs(center)-radius)**2,(abs(center)+radius)**2

def rat(x):
    return f"(({x.numerator} : ℚ) / {x.denominator})"

def fmt(i):
    return f"(⟨{rat(i[0])}, {rat(i[1])}⟩ : Interval ℚ)"

def inventory():
    for i in INPUTS:
        for j in INPUTS:
            for name, result in [
                ("add",centered(i,j)),("sub",centered(i,j,True)),
                ("mul",product_range(i,j))
            ]:
                yield f"Interval.Exact.{name} {fmt(i)} {fmt(j)}",result,None
            if j[0]*j[1]>0:
                yield f"Interval.Exact.div {fmt(i)} {fmt(j)}",quotient(i,j),None
    for i in INPUTS:
        yield f"Interval.Exact.powNat {fmt(i)} 2",squared(i),None
        for p in BITS:
            yield f"Interval.dyadicHull {p} {fmt(i)}",i,p

RATIONAL = r"\(\((-?(?:0|[1-9][0-9]*)) : ℚ\) / ([1-9][0-9]*)\)"
PATTERN = re.compile(r"theorem (case_[0-9]{4}_(?:lo|hi)) : \((.+)\)\.(lo|hi) = "+RATIONAL+r" := by decide \+kernel")

def audit(data):
    lines = data.decode("utf-8").splitlines()
    rows = list(inventory())
    require(len(rows)==333,"registered case count")
    require(lines[:6]==HEADER and lines[-1:]==["end RltPde002B"],"module boundary")
    require(len(lines)==6+4*len(rows)+1,"module line count")
    count = 0
    for k,(expr,bounds,p) in enumerate(rows,1):
        for n,field in enumerate(("lo","hi")):
            offset = 6+4*(k-1)+2*n
            name = f"case_{k:04d}_{field}"
            m = PATTERN.fullmatch(lines[offset])
            require(m is not None,f"{name}: syntax")
            actual_name,actual_expr,actual_field,num,den = m.groups()
            require((actual_name,actual_expr,actual_field)==(name,expr,field),
                    f"{name}: identity, operation or input")
            value = Q(int(num),int(den))
            require((num,den)==(str(value.numerator),str(value.denominator)),
                    f"{name}: noncanonical rational")
            target = bounds[n]
            if p is None:
                require(value==target,f"{name}: endpoint")
            else:
                step = Q(1,2**p)
                require((value/step).denominator==1,f"{name}: off grid")
                distance = target-value if n==0 else value-target
                require(0<=distance<step,f"{name}: outward containment or minimality")
            require(lines[offset+1]=="#print axioms "+name,f"{name}: axiom request")
            count += 1
    return count

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source",type=Path)
    parser.add_argument("--sha256",required=True)
    args = parser.parse_args()
    data = args.source.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    require(digest==args.sha256,"source digest mismatch")
    print("SHA-256:",digest)
    print("Endpoint statements audited:",audit(data))
    print("SEMANTIC INTERVAL AUDIT: PASS")

if __name__ == "__main__":
    main()
