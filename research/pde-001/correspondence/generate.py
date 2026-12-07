"""Generate closed bit-pattern equality theorems from the registered exact oracle."""
import sys
from pathlib import Path
from fractions import Fraction as Q
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'oracle'))
from oracle import Format, MODES, round_binary

FORMATS = [('binary16', 5, 10), ('binary32', 8, 23), ('binary64', 11, 52)]
LEAN_MODES = dict(zip(MODES, ['nearest', 'towardZero', 'up', 'down']))

def encode(result, ew, fw):
    bias = 2**(ew-1)-1
    sign = int(result.negative) << (ew+fw)
    a = result.magnitude
    if a is None:
        return sign | ((2**ew-1)<<fw)
    if not a:
        return sign
    if a < Q(2)**(1-bias):
        frac = a / Q(2)**(1-bias-fw)
        assert frac.denominator == 1 and 0 < frac < 2**fw
        return sign | int(frac)
    e = a.numerator.bit_length()-a.denominator.bit_length()
    if a < Q(2)**e:
        e -= 1
    frac = a / Q(2)**(e-fw) - 2**fw
    assert frac.denominator == 1 and 0 <= frac < 2**fw
    assert 1 <= e+bias < 2**ew-1
    return sign | ((e+bias)<<fw) | int(frac)

def cases():
    for name, ew, fw in FORMATS:
        bias = 2**(ew-1)-1
        f = Format(fw+1, 1-bias, bias)
        s = Q(2)**(f.emin-fw)
        u = Q(2)**(-fw)
        m = f.maximum
        t = Q(2)**(f.emax-fw)
        values = sorted({Q(0), s/4, s/2, s, 3*s/2, 2*s,
            Q(2)**f.emin-s/2, Q(2)**f.emin,
            Q(1,3), Q(1), 1+u/2, 1+u, 1+3*u/2,
            2-u/2, Q(2), m-t, m, m+t/4, m+t/2, m+t, 2*m})
        for a in values:
            for negative in (False, True):
                for mode in MODES:
                    r = round_binary(-a if negative else a, f, mode, negative_zero=negative)
                    yield name, LEAN_MODES[mode], negative, a, encode(r,ew,fw)

def main():
    print('import FloatLib.Floats.Formats.BinaryInterchange.Rounding.Directed.Runtime')
    print('import FloatLib.Floats.Formats.BinaryInterchange.Format.Catalog')
    print('open FloatLib.Floats.Formats.BinaryInterchange')
    print('namespace RltPde001B')
    print('set_option maxRecDepth 10000')
    print('set_option maxHeartbeats 4000000')
    count = 0
    for count, (fmt, mode, neg, a, bits) in enumerate(cases(), 1):
        n = f'case_{count:04d}'
        print(f'theorem {n} : (Model.Internal.Directed.roundRat FloatFormat.{fmt} .{mode} {str(neg).lower()} {a.numerator} {a.denominator}).toNatBits = {bits} := by decide +kernel')
        print(f'#print axioms {n}')
    assert count == 504, count
    print('end RltPde001B')

if __name__ == '__main__':
    main()
