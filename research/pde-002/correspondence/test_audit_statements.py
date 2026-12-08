"""Known independent witnesses and adversarial source tests."""
import re
import sys
import unittest
from pathlib import Path
from fractions import Fraction as Q
from audit_statements import audit,product_range,centered,quotient,squared

SOURCE = Path(sys.argv.pop(1)).read_bytes()

class Tests(unittest.TestCase):
    def test_original(self):
        self.assertEqual(audit(SOURCE),666)

    def test_known(self):
        i,j = (Q(-1),Q(2)),(Q(3),Q(4))
        self.assertEqual(centered(i,j),(Q(2),Q(6)))
        self.assertEqual(centered(i,j,True),(Q(-5),Q(-1)))
        self.assertEqual(product_range(i,j),(Q(-4),Q(8)))
        self.assertEqual(product_range(i,i),(Q(-2),Q(4)))
        self.assertEqual(squared(i),(Q(0),Q(4)))
        self.assertEqual(quotient(i,j),(Q(-1,3),Q(2,3)))
        self.assertEqual(quotient(i,(-j[1],-j[0])),(Q(-2,3),Q(1,3)))
        with self.assertRaises(ValueError):
            quotient(i,(Q(-1),Q(0)))

    def test_product_signs(self):
        inputs = [(Q(a),Q(b)) for a in range(-3,4) for b in range(a,4)]
        for i in inputs:
            for j in inputs:
                corners = [a*b for a in i for b in j]
                self.assertEqual(product_range(i,j),(min(corners),max(corners)))

    def test_mutations(self):
        rows = SOURCE.decode().splitlines()
        i = 6
        original = rows[i]
        changes = [
            original.replace("case_0001_lo","case_0002_lo"),
            original.replace("Exact.add","Exact.sub"),
            original.replace("(-2 : ℚ)","(-3 : ℚ)",1),
            original.replace(".lo =",".hi ="),
            re.sub(r" = .* := by"," = ((99 : ℚ) / 1) := by",original),
            original.replace("decide +kernel","native_decide"),
            original.replace("decide +kernel","sorry"),
        ]
        variants = []
        for change in changes:
            self.assertNotEqual(change,original)
            copy = rows[:]
            copy[i] = change
            variants.append(copy)
        variants.extend([
            rows[:i]+rows[i+2:],
            rows[:i]+rows[i:i+2]+rows[i:],
            rows[:i+1]+["#print axioms case_0002_lo"]+rows[i+2:],
            ["set_option debug.skipKernelTC true"]+rows,
        ])
        g = next(k for k,line in enumerate(rows) if "theorem " in line and "dyadicHull 3 " in line)
        for change in [
            rows[g].replace("dyadicHull 3 ","dyadicHull 8 "),
            re.sub(r" = .* := by"," = ((-100 : ℚ) / 1) := by",rows[g]),
            re.sub(r" = .* := by"," = ((100 : ℚ) / 1) := by",rows[g]),
            re.sub(r" = .* := by"," = ((-100 : ℚ) / 3) := by",rows[g]),
        ]:
            self.assertNotEqual(change,rows[g])
            copy = rows[:]
            copy[g] = change
            variants.append(copy)
        for variant in variants:
            with self.assertRaises(ValueError):
                audit(("\n".join(variant)+"\n").encode())
        print("Statement mutations rejected:",len(variants))

if __name__ == "__main__":
    unittest.main()
