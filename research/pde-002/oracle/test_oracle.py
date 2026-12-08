"""Finite independent witnesses, sampled containment and grid minimality."""
import unittest
from fractions import Fraction as Q
from itertools import combinations_with_replacement, product
from oracle import Interval, add, sub, mul, div, square, intersect, dyadic_hull

def samples(i):
    return tuple(i.lo + (i.hi-i.lo)*Q(k,4) for k in range(5))

class Tests(unittest.TestCase):
    def test_known(self):
        i,j = Interval(-1,2),Interval(3,4)
        self.assertEqual(add(i,j),Interval(2,6))
        self.assertEqual(sub(i,j),Interval(-5,-1))
        self.assertEqual(mul(i,j),Interval(-4,8))
        self.assertEqual(div(i,j),Interval(Q(-1,3),Q(2,3)))
        self.assertEqual(mul(i,i),Interval(-2,4))
        self.assertEqual(square(i),Interval(0,4))
        self.assertEqual(square(Interval(-4,-3)),Interval(9,16))
        self.assertEqual(intersect(i,j),None)
        self.assertEqual(intersect(i,Interval(2,3)),Interval(2,2))
        self.assertEqual(dyadic_hull(Interval(Q(-1,3),Q(2,3)),3),
                         Interval(Q(-3,8),Q(3,4)))

    def test_domains(self):
        with self.assertRaises(ValueError):
            Interval(1,0)
        with self.assertRaises(TypeError):
            Interval(0.1,1)
        for j in (Interval(-1,1),Interval(-1,0),Interval(0,1),Interval(0,0)):
            with self.assertRaises(ValueError):
                div(Interval(1,2),j)
        for bits in (-1,True,Q(1,2)):
            with self.assertRaises(ValueError):
                dyadic_hull(Interval(0,1),bits)

    def test_sampled_containment(self):
        points = [Q(k,3) for k in range(-6,7)]
        intervals = [Interval(a,b) for a,b in combinations_with_replacement(points,2)]
        checks = rejected = 0
        for i in intervals:
            s = samples(i)
            r = square(i)
            self.assertEqual(r,Interval(min(x*x for x in s if not i.contains(0)) if not i.contains(0) else 0,
                                        max(x*x for x in s)))
            for x in s:
                self.assertTrue(r.contains(x*x))
                checks += 1
            for j in intervals:
                pairs = tuple(product(s,samples(j)))
                for f,g in ((add,lambda x,y:x+y),(sub,lambda x,y:x-y),
                            (mul,lambda x,y:x*y)):
                    r = f(i,j)
                    values = [g(x,y) for x,y in pairs]
                    self.assertEqual(r,Interval(min(values),max(values)))
                    checks += len(values)
                if j.contains(0):
                    with self.assertRaises(ValueError):
                        div(i,j)
                    rejected += 1
                else:
                    values = [x/y for x,y in pairs]
                    self.assertEqual(div(i,j),Interval(min(values),max(values)))
                    checks += len(values)
        print("Ordered intervals:",len(intervals))
        print("Sampled range comparisons:",checks)
        print("Zero-containing denominator pairs rejected:",rejected)

    def test_grid_minimality(self):
        # Independent integer-grid enumeration: no floor/ceil in reference.
        points = [Q(k,7) for k in range(-14,15)]
        checks = 0
        for a,b in combinations_with_replacement(points,2):
            i = Interval(a,b)
            for p in range(7):
                s = 1 << p
                grid = [Q(k,s) for k in range(-2*s,2*s+1)]
                expected = Interval(max(x for x in grid if x<=a),
                                    min(x for x in grid if x>=b))
                r = dyadic_hull(i,p)
                self.assertEqual(r,expected)
                self.assertTrue(0 <= a-r.lo < Q(1,s))
                self.assertTrue(0 <= r.hi-b < Q(1,s))
                checks += 1
        print("Independent grid comparisons:",checks)

if __name__ == "__main__":
    unittest.main()
