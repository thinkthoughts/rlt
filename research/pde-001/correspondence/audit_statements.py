"""Independent semantic audit of the complete generated Lean source.

No imports from the generator or rounding oracle. Search the monotone positive
IEEE encoding space using exact rational decoding; reflect sign for directed
rounding. This is a finite correspondence audit, not a general proof.
"""
import argparse
import hashlib
import re
from fractions import Fraction as Q
from pathlib import Path

FORMATS = {"binary16": (5, 10), "binary32": (8, 23), "binary64": (11, 52)}
MODES = ("nearest", "towardZero", "up", "down")
HEADER = [
    "import FloatLib.Floats.Formats.BinaryInterchange.Rounding.Directed.Runtime",
    "import FloatLib.Floats.Formats.BinaryInterchange.Format.Catalog",
    "open FloatLib.Floats.Formats.BinaryInterchange",
    "namespace RltPde001B",
    "set_option maxRecDepth 10000",
    "set_option maxHeartbeats 4000000",
]
PATTERN = re.compile(
    r"theorem (case_[0-9]{4}) : "
    r"\(Model\.Internal\.Directed\.roundRat FloatFormat\.(binary16|binary32|binary64) "
    r"\.(nearest|towardZero|up|down) (true|false) "
    r"(0|[1-9][0-9]*) ([1-9][0-9]*)\)\.toNatBits = "
    r"(0|[1-9][0-9]*) := by decide \+kernel"
)

def require(condition, message):
    if not condition:
        raise ValueError(message)

def decode(word, ew, fw):
    """Decode a nonnegative finite encoding, including zero."""
    infinity = ((1 << ew)-1) << fw
    require(0 <= word < infinity, "not a positive finite encoding")
    exponent, significand = divmod(word, 1 << fw)
    bias = (1 << (ew-1))-1
    if exponent == 0:
        return Q(significand) * Q(2)**(1-bias-fw)
    return Q((1 << fw)+significand) * Q(2)**(exponent-bias-fw)

def expected_word(x, negative, mode, ew, fw):
    """Binary search for greatest finite code with value <= x."""
    require(x >= 0 and mode in MODES, "invalid input")
    infinity = ((1 << ew)-1) << fw
    lo, hi = 0, infinity
    while hi-lo > 1:
        mid = (lo+hi)//2
        if decode(mid, ew, fw) <= x:
            lo = mid
        else:
            hi = mid
    lower = decode(lo, ew, fw)
    if lower == x:
        word = lo
    elif mode == "nearest":
        # At the top boundary the virtual next finite grid point is
        # one ulp above maxFinite. Its chosen encoding is infinity.
        upper = (2*lower-decode(lo-1, ew, fw)
                 if hi == infinity else decode(hi, ew, fw))
        twice = 2*x
        word = hi if (twice > lower+upper or
                     (twice == lower+upper and lo % 2)) else lo
    elif (mode == "up" and not negative) or (mode == "down" and negative):
        word = hi
    else:
        word = lo
    return word | (int(negative) << (ew+fw))

def magnitudes(ew, fw):
    """Registered boundary inventory derived from encoded neighbors."""
    infinity = ((1 << ew)-1) << fw
    bias = (1 << (ew-1))-1
    v = lambda code: decode(code, ew, fw)
    s = v(1)
    normal = v(1 << fw)
    one = bias << fw
    two = (bias+1) << fw
    maximum = v(infinity-1)
    previous = v(infinity-2)
    step = maximum-previous
    values = {
        Q(0), s/4, s/2, s, (v(1)+v(2))/2, v(2),
        (v((1 << fw)-1)+normal)/2, normal,
        Q(1,3), v(one), (v(one)+v(one+1))/2, v(one+1),
        (v(one+1)+v(one+2))/2, (v(two-1)+v(two))/2, v(two),
        previous, maximum, maximum+step/4, maximum+step/2,
        maximum+step, 2*maximum,
    }
    require(len(values)==21, "incorrect magnitude inventory")
    return sorted(values)

def inventory():
    for fmt, (ew, fw) in FORMATS.items():
        for x in magnitudes(ew, fw):
            for negative in (False, True):
                for mode in MODES:
                    yield fmt, mode, negative, x

def audit(data):
    lines = data.decode("utf-8").splitlines()
    require(lines[:len(HEADER)] == HEADER, "header mismatch")
    require(lines[-1:] == ["end RltPde001B"], "footer mismatch")
    rows = list(inventory())
    require(len(rows)==504, "inventory size")
    require(len(lines)==len(HEADER)+2*len(rows)+1, "source line count")
    for i, (fmt, mode, negative, x) in enumerate(rows, 1):
        offset = len(HEADER)+2*(i-1)
        name = f"case_{i:04d}"
        m = PATTERN.fullmatch(lines[offset])
        require(m is not None, f"{name}: theorem syntax")
        actual_name, actual_fmt, actual_mode, sign, n, d, bits = m.groups()
        require((actual_name, actual_fmt, actual_mode, sign) ==
                (name, fmt, mode, str(negative).lower()), f"{name}: identity")
        require((int(n), int(d)) == (x.numerator, x.denominator),
                f"{name}: input")
        require(int(bits) == expected_word(x, negative, mode, *FORMATS[fmt]),
                f"{name}: expected bit pattern")
        require(lines[offset+1] == "#print axioms "+name, f"{name}: axiom request")
    return len(rows)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("--sha256", required=True)
    args = parser.parse_args()
    data = args.source.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    require(digest == args.sha256, "source digest mismatch")
    print("SHA-256:", digest)
    print("Statements audited:", audit(data))
    print("SEMANTIC STATEMENT AUDIT: PASS")

if __name__ == "__main__":
    main()
