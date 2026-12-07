import unittest
from fractions import Fraction as Q
from bisect import bisect_left
from oracle import Format, Result, MODES, round_binary

# Independent finite lattice enumeration (not the oracle's exponent algorithm).
def lattice(f):
    values = {Q(0): 0}
    for e in range(f.emin, f.emax+1):
        for k in range(1 if e == f.emin else 2**(f.p-1), 2**f.p):
            values[Q(k)*Q(2)**(e-f.p+1)] = k % 2
    return sorted(values), values

def reference(x, f, mode, vals, parity):
    neg = x < 0
    a = abs(x)
    j = bisect_left(vals, a)
    if j < len(vals) and vals[j] == a:
        return Result(neg, a)
    lo = vals[j-1]
    hi = vals[j] if j < len(vals) else Q(2)**(f.emax+1)
    if mode == 'nearest_even':
        y = lo if a-lo < hi-a or (a-lo == hi-a and parity[lo] == 0) else hi
    elif (mode == 'toward_positive' and not neg) or (mode == 'toward_negative' and neg):
        y = hi
    else:
        y = lo
    return Result(neg, None if y > vals[-1] else y)

class Tests(unittest.TestCase):
    def test_exhaustive_lattice(self):
        count = 0
        for p in range(2,6):
            f = Format(p,-2,3)
            vals, parity = lattice(f)
            for i in range(-4096,4097):
                x = Q(i,128)
                for mode in MODES:
                    self.assertEqual(round_binary(x,f,mode),reference(x,f,mode,vals,parity),(f,x,mode))
                    count += 1
        print('lattice comparisons:',count)
    def test_binary32(self):
        f=Format(24,-126,127)
        s=Q(2)**-149
        m=(2**24-1)*Q(2)**104
        for x, expected in [(s/2, Q(0)),(3*s/2,2*s),(Q(1)+Q(2)**-24,Q(1)),(m+Q(2)**103,None),(m+Q(2)**102,m)]:
            self.assertEqual(round_binary(x,f).magnitude,expected)
            self.assertEqual(round_binary(-x,f),Result(True,expected))
        for mode in MODES:
            self.assertEqual(round_binary(0,f,mode,negative_zero=True),Result(True,Q(0)))
        self.assertEqual(round_binary(-s/2,f,'toward_positive'),Result(True,Q(0)))
    def test_containment(self):
        f=Format(5,-2,3)
        count=0
        for i in range(-4096,4097):
            x=Q(i,128)
            lo=round_binary(x,f,'toward_negative')
            hi=round_binary(x,f,'toward_positive')
            if lo.magnitude is None: self.assertTrue(lo.negative)
            else: self.assertLessEqual((-1 if lo.negative else 1)*lo.magnitude,x)
            if hi.magnitude is None: self.assertFalse(hi.negative)
            else: self.assertGreaterEqual((-1 if hi.negative else 1)*hi.magnitude,x)
            count+=1
        print('containment inputs:',count)
if __name__=='__main__': unittest.main()
