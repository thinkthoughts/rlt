"""Exact rational quadratic expression ranges; no third-party dependencies."""
from dataclasses import dataclass
from fractions import Fraction as Q
from math import floor, ceil

def rational(x):
    if type(x) not in (int, Q):
        raise TypeError("exact rational required")
    return Q(x)

@dataclass(frozen=True)
class Interval:
    lo: Q
    hi: Q
    def __post_init__(self):
        object.__setattr__(self, "lo", rational(self.lo))
        object.__setattr__(self, "hi", rational(self.hi))
        if self.lo > self.hi:
            raise ValueError("reversed endpoints")
    def contains(self, x):
        return self.lo <= x <= self.hi

def add(i, j):
    return Interval(i.lo+j.lo, i.hi+j.hi)

def scale(k, i):
    k = rational(k)
    return Interval(min(k*i.lo,k*i.hi), max(k*i.lo,k*i.hi))

def square(i):
    return Interval(0 if i.contains(0) else min(i.lo**2,i.hi**2),
                    max(i.lo**2,i.hi**2))

def natural(a,b,c,i):
    a,b,c = map(rational,(a,b,c))
    return add(add(scale(a,square(i)),scale(b,i)),Interval(c,c))

def completed_square(a,b,c,i):
    a,b,c = map(rational,(a,b,c))
    if not a:
        return add(scale(b,i),Interval(c,c))
    shift = b/(2*a)
    offset = c-b*b/(4*a)
    return add(scale(a,square(add(i,Interval(shift,shift)))),
               Interval(offset,offset))

@dataclass(frozen=True)
class Range:
    interval: Interval
    argmin: Q
    argmax: Q

def exact_range(a,b,c,i):
    a,b,c = map(rational,(a,b,c))
    points = [i.lo,i.hi]
    if a:
        x = -b/(2*a)
        if i.contains(x):
            points.append(x)
    pairs = [(a*x*x+b*x+c,x) for x in points]
    lo, xmin = min(pairs)
    hi, xmax = max(pairs)
    return Range(Interval(lo,hi),xmin,xmax)

def dyadic_hull(i,bits):
    if type(bits) is not int or bits < 0:
        raise ValueError("nonnegative integer fractional bits required")
    s = 1 << bits
    return Interval(Q(floor(i.lo*s),s),Q(ceil(i.hi*s),s))
