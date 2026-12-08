"""Exercise independent auditor and fail-closed source parser."""
import sys
import unittest
from pathlib import Path
from fractions import Fraction as Q
from audit_statements import audit, expected_word, decode

SOURCE = Path(sys.argv.pop(1)).read_bytes()

class Tests(unittest.TestCase):
    def test_original(self):
        self.assertEqual(audit(SOURCE), 504)

    def test_binary16_known_words(self):
        for x, neg, mode, bits in [
            (Q(0), True, "nearest", 0x8000),
            (Q(1), False, "nearest", 0x3c00),
            (Q(1, 3), False, "nearest", 0x3555),
            (Q(1, 3), False, "up", 0x3556),
            (Q(1, 3), True, "down", 0xb556),
            (Q(2)**-25, False, "nearest", 0),
            (Q(2)**-25, True, "up", 0x8000),
            (3*Q(2)**-25, False, "nearest", 2),
            (Q(65519), False, "nearest", 0x7bff),
            (Q(65520), False, "nearest", 0x7c00),
            (Q(65520), True, "towardZero", 0xfbff),
        ]:
            self.assertEqual(expected_word(x, neg, mode, 5, 10), bits)

    def test_mutations(self):
        lines = SOURCE.decode().splitlines()
        i = next(i for i, line in enumerate(lines) if line.startswith("theorem "))
        original = lines[i]
        import re
        mutants = [
            original.replace("case_0001", "case_0002"),
            original.replace("binary16", "binary32"),
            original.replace(".nearest ", ".up "),
            original.replace(" false ", " true "),
            original.replace(" false 0 1", " false 1 1"),
            original.replace(" false 0 1", " false 0 2"),
            re.sub(r" = [0-9]+ :=", " = 1 :=", original),
            original.replace("decide +kernel", "native_decide"),
            original.replace("decide +kernel", "sorry"),
        ]
        for changed in mutants:
            self.assertNotEqual(changed, original)
            copy = lines[:]
            copy[i] = changed
            with self.assertRaises(ValueError, msg=changed):
                audit(("\n".join(copy)+"\n").encode())
        variants = [
            lines[:i]+lines[i+2:],
            lines[:i]+lines[i:i+2]+lines[i:],
            lines[:i+1]+["#print axioms case_0002"]+lines[i+2:],
            ["set_option debug.skipKernelTC true"]+lines,
            lines+["axiom unexpected : False"],
        ]
        for variant in variants:
            with self.assertRaises(ValueError):
                audit(("\n".join(variant)+"\n").encode())
        print("Statement mutants rejected:", len(mutants)+len(variants))

if __name__ == "__main__":
    unittest.main()
