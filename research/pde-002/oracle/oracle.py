"""Independent finite rational interval reference; no FloatLib dependencies."""
from dataclasses import dataclass
from fractions import Fraction as Q
from math import floor, ceil

@dataclass(frozen=True)
class Interval:
    lo: Q
    hi: Q

    def __post_init__(self):
        for name in ("lo", "hi"):
            x = getattr(self, name)
            if type(x) not in (int, Q):
                raise TypeError("exact rational endpoints required")
            object.__setattr__(self, name, Q(x))
        if self.lo > self.hi:
            raise ValueError("reversed endpoints")

    def endpoints(self):
        return self.lo, self.hi

    def contains(self, x):
        return self.lo <= x <= self.hi

def add(i, j):
    return Interval(i.lo+j.lo, i.hi+j.hi)

def sub(i, j):
    return Interval(i.lo-j.hi, i.hi-j.lo)

def mul(i, j):
    values = [x*y for x in i.endpoints() for y in j.endpoints()]
    return Interval(min(values), max(values))

def div(i, j):
    if j.contains(0):
        raise ValueError("denominator contains zero")
    values = [x/y for x in i.endpoints() for y in j.endpoints()]
    return Interval(min(values), max(values))

def square(i):
    a, b = i.lo**2, i.hi**2
    return Interval(Q(0) if i.contains(0) else min(a,b), max(a,b))

def intersect(i, j):
    lo, hi = max(i.lo,j.lo), min(i.hi,j.hi)
    return None if lo > hi else Interval(lo,hi)

def dyadic_hull(i, bits):
    if type(bits) is not int or bits < 0:
        raise ValueError("nonnegative integer fractional bits required")
    scale = 1 << bits
    return Interval(Q(floor(i.lo*scale),scale), Q(ceil(i.hi*scale),scale))
