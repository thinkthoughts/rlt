import unittest
from fractions import Fraction as Q
from itertools import product
from oracle import Interval, exact_range, completed_square, natural, dyadic_hull

class OracleTests(unittest.TestCase):
    def test_witnesses(self):
        cases = [
            (-1,1,0,0,1,0,Q(1,4)),
            (1,-2,1,0,2,0,1),
            (-1,2,3,-1,3,0,4),
            (0,2,-1,-2,3,-5,5),
            (0,0,7,-2,3,7,7),
            (1,2,3,1,1,6,6),
            (1,2,0,-1,2,-1,8),
            (1,2,0,0,2,0,8),
        ]
        for a,b,c,l,h,lo,hi in cases:
            with self.subTest(case=(a,b,c,l,h)):
                self.assertEqual(exact_range(a,b,c,Interval(l,h)).interval,
                                 Interval(lo,hi))
        self.assertEqual(natural(1,-2,1,Interval(0,2)),Interval(-3,5))

    def test_finite_inventory(self):
        values = [Q(-2),Q(-1,2),Q(0),Q(1,2),Q(2)]
        intervals = [Interval(l,h) for l in values for h in values if l<=h]
        count = samples = hulls = 0
        for (a,b,c),i in product(product(values,repeat=3),intervals):
            r = exact_range(a,b,c,i)
            j = r.interval
            self.assertEqual(j,completed_square(a,b,c,i))
            n = natural(a,b,c,i)
            self.assertTrue(n.contains(j.lo) and n.contains(j.hi))
            def f(x):
                return a*x*x+b*x+c
            for x,y in [(r.argmin,j.lo),(r.argmax,j.hi)]:
                self.assertTrue(i.contains(x))
                self.assertEqual(f(x),y)
            for k in range(17):
                x = i.lo+(i.hi-i.lo)*Q(k,16)
                self.assertTrue(j.contains(f(x)))
                samples += 1
            for bits in (0,1,3,8):
                d = dyadic_hull(j,bits)
                s = Q(1,2**bits)
                self.assertTrue(0<=j.lo-d.lo<s)
                self.assertTrue(0<=d.hi-j.hi<s)
                self.assertEqual((d.lo/s).denominator,1)
                self.assertEqual((d.hi/s).denominator,1)
                hulls += 1
            count += 1
        self.assertEqual((count,samples,hulls),(1875,31875,7500))
        print(f"Quadratic cases: {count}; sampled containment: {samples}; dyadic hulls: {hulls}")

    def test_rejections(self):
        with self.assertRaises(ValueError):
            Interval(2,1)
        for bad in (0.5,True,"1/2"):
            with self.assertRaises(TypeError):
                Interval(bad,1)
            for fn in (exact_range,completed_square,natural):
                with self.assertRaises(TypeError):
                    fn(bad,1,1,Interval(0,1))
        for bad in (-1,True,Q(1,2)):
            with self.assertRaises(ValueError):
                dyadic_hull(Interval(0,1),bad)

if __name__ == "__main__":
    unittest.main()
