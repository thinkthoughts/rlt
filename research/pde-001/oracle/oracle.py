"""Finite rational inputs; IEEE-style binary rounding, no host float arithmetic."""
from fractions import Fraction as Q
from dataclasses import dataclass

MODES = ('nearest_even', 'toward_zero', 'toward_positive', 'toward_negative')
def pow2(e):
    return Q(2**e) if e >= 0 else Q(1, 2**(-e))

@dataclass(frozen=True)
class Format:
    p: int
    emin: int
    emax: int
    def __post_init__(self):
        if self.p < 2 or self.emin > self.emax:
            raise ValueError('invalid format')
    @property
    def maximum(self):
        return (2**self.p-1)*pow2(self.emax-self.p+1)

@dataclass(frozen=True)
class Result:
    negative: bool
    magnitude: Q | None  # None denotes infinity; zero retains sign


def round_binary(x, fmt, mode='nearest_even', *, negative_zero=False):
    if mode not in MODES or not isinstance(x, (int, Q)):
        raise ValueError('unsupported input or mode')
    x = Q(x)
    neg = x < 0 or (x == 0 and negative_zero)
    a = abs(x)
    if not a:
        return Result(neg, Q(0))
    e = a.numerator.bit_length()-a.denominator.bit_length()
    if a < pow2(e):
        e -= 1
    step = pow2(max(e, fmt.emin)-fmt.p+1)
    scaled = a/step
    k, rem = divmod(scaled.numerator, scaled.denominator)
    if mode == 'nearest_even':
        up = 2*rem > scaled.denominator or (2*rem == scaled.denominator and k % 2 == 1)
    else:
        up = bool(rem) and ((mode == 'toward_positive' and not neg) or (mode == 'toward_negative' and neg))
    y = (k+int(up))*step
    if y > fmt.maximum:
        outward = mode == 'nearest_even' or (mode == 'toward_positive' and not neg) or (mode == 'toward_negative' and neg)
        return Result(neg, None if outward else fmt.maximum)
    return Result(neg, y)
