# RLT-PDE-003A — Scientific expression enclosures

Status: SPECIFICATION_REGISTERED; acceptance PENDING.
Predecessor: PDE-002 scoped acceptance, commit d8f4e80cc84310416b08ea28c7954991dbc7a711.
Initial target: exact rational univariate quadratic expressions on ordered closed rational intervals. No floating point, transcendental functions, multivariate dependency, or physical model validation in 003A.

## Leading specification

For f(x)=a*x^2+b*x+c and I=[l,h], all five parameters exact rationals, l<=h, return the exact range of f on I. Evaluate endpoints and, when a is nonzero and -b/(2*a) lies in I, the stationary point. Linear, constant, singleton and boundary-stationary cases are included. Reject reversed endpoints and non-rational inputs. Return both extrema and attaining rational witnesses. The natural interval extension of the expanded expression must contain the exact range; a completed-square extension must equal the exact range. For a=0 use the linear expression directly.

Outward dyadic hulls of the exact range must contain it, have minimal enclosing grid endpoints, and enlarge either endpoint by strictly less than a grid spacing. No float conversion is allowed.

## Initial witnesses (specifications, not Lean results)

- x*(1-x), x in [0,1]: factored natural interval [0,1], exact [0,1/4].
- x^2-2*x+1, x in [0,2]: expanded natural interval [-3,5], exact [0,1].
- -x^2+2*x+3, x in [-1,3]: exact [0,4].
- 2*x-1, x in [-2,3]: exact [-5,5].
- Constant and singleton cases; negative and fractional endpoints; stationary point outside and on boundaries.

## Acceptance gates

003A: exact Fraction oracle, deterministic finite test inventory, independent completed-square formulation and sampled containment checks; compare natural enclosure, exact range and attaining witnesses; invalid input rejection; outward grid minimality. VPS replay and source identity pending.
003B: inspect pinned FloatLib and candidate Lean interfaces; register exact statement correspondence before generating finite certificates. No Lean results yet.
003C: independent statement and axiom audit, adversarial mutations and checker replay.
003D: sealed publication, independent fingerprint review and scoped assessment.
SymLean and more general scientific expressions remain later targets. No claim of general PDE correctness or upstream endorsement.

Run from the oracle directory: python3 -B -m unittest -v
