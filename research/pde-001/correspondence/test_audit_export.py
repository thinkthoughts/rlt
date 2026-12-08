import json
import unittest
from audit_export import parse, check_coverage

def fixture():
    return [
        {"meta":{"format":{"version":"3.1.0"}}},
        {"in":1,"str":{"pre":0,"str":"RltPde001B"}},
        {"in":2,"str":{"pre":1,"str":"case_0001"}},
        {"in":3,"num":{"pre":2,"i":0}},
        {"in":4,"str":{"pre":2,"str":"0"}},
        {"thm":{"name":2}},
        {"thm":{"name":3}},
        {"thm":{"name":4}},
    ]

def encode(rows):
    return "\n".join(map(json.dumps, rows)).encode()

class Tests(unittest.TestCase):
    def test_typed_names(self):
        thms, _ = parse(encode(fixture()))
        self.assertEqual(thms[("RltPde001B","case_0001",0)],1)
        self.assertEqual(thms[("RltPde001B","case_0001","0")],1)

    def test_coverage(self):
        thms, _ = parse(encode(fixture()[:6]+[
            {"in":5,"str":{"pre":2,"str":"_proof_1_1"}},
            {"thm":{"name":5}},
        ]))
        self.assertEqual(check_coverage(thms,["RltPde001B.case_0001"],1),1)

    def test_rejections(self):
        rows = fixture()
        variants = [
            rows[:3]+[{"in":3,"num":{"pre":2,"num":0}}]+rows[4:],
            rows[:3]+[{"in":3,"num":{"pre":99,"i":0}}]+rows[4:],
            rows[:3]+[{"in":2,"num":{"pre":2,"i":0}}]+rows[4:],
            rows[:3]+[{"in":3,"num":{"pre":2,"i":True}}]+rows[4:],
            rows+[{"thm":{"name":999}}],
            rows[1:],
        ]
        for variant in variants:
            with self.assertRaises((ValueError, KeyError)):
                parse(encode(variant))
        good = rows[:6]+[{"in":5,"str":{"pre":2,"str":"_proof_1_1"}},
                         {"thm":{"name":5}}]
        for variant, roots in [
            (rows[:5],["RltPde001B.case_0001"]),
            (good+[rows[5]],["RltPde001B.case_0001"]),
            (good+rows[6:],["RltPde001B.case_0001"]),
            (good,["RltPde001B.case_0002"]),
            (rows[:6],["RltPde001B.case_0001"]),
            (good+[good[-1]],["RltPde001B.case_0001"]),
        ]:
            with self.assertRaises(ValueError):
                check_coverage(parse(encode(variant))[0],roots,1)
        print("Inventory mutations rejected:",len(variants)+6)

if __name__ == "__main__":
    unittest.main()
