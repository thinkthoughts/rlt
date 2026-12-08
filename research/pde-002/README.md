# RLT-PDE-002 — Certified interval arithmetic

Status: ACCEPTED within the registered finite 002A–002D scope. December 7, 2026 local date. See [final scoped assessment](ASSESSMENT-002D.md). External fresh replication remains pending.

Predecessor: RLT-PDE-001, accepted finite rounding scope, assessment c1fe7a9f98635c628636b6a59e7a327e81a2aff4; manifest c957df32000ddb9728e4de7fe667c7908dca1d03. FloatLib pin cae852a3ad458573386ec4574c0a46960fb5ac30; Lean 4.36.0; Mathlib fc4f59e577feb1a4956671bc04ac18aaaf8cd842.

## Leading specification

Given ordered closed rational intervals I=[a,b], J=[c,d], compute exact endpoint ranges for addition, subtraction, multiplication, and division (only if 0 is excluded from J). For unary square, retain the dependency of both factors on the same input. For a fixed dyadic grid with spacing 2^(-p), p a nonnegative integer, the outward hull of [l,h] is [floor(l*2^p)/2^p, ceil(h*2^p)/2^p]. It contains the exact interval and is the smallest enclosing interval with endpoints on that grid. Each endpoint enlargement is strictly less than one grid spacing. Invalid or unordered input, division across or touching zero, and empty intersection must not be silently interpreted as valid enclosures.

## Source-based targets

Pinned FloatLib files inspected:
- FloatLib/Numerics/Enclosure/Interval/Basic.lean: endpoint pairs are not inherently ordered; Contains and partial decoder.
- FloatLib/Numerics/Enclosure/Interval/Exact.lean: Exact.add, sub, mul, inv, div, powNat, hull, intersect; total definitions require domain hypotheses.
- FloatLib/Numerics/Enclosure/Interval/Operations.lean: partial inv?, intersect?, square?, pow? and related operations.
- FloatLib/Numerics/Enclosure/Interval/Rounding.lean: dyadicDown, dyadicUp, dyadicHull; relativeHull and quotientHull deferred.

## Phases

002A: independent Python Fraction oracle, exact range and fixed-grid rounding, boundary tests and independent grid minimality audit.
002B: generated closed endpoint equalities against Exact and dyadicHull, using targeted imports; inspect proof dependencies and report any failed obligations.
002C: domain rejection, unary-square dependency, containment and adversarial statement audits. Distinguish partial API failure from total exact operations outside their contract.
002D: independent checker replay, named export inventory, correspondence, sealed publication.
002E: selected polynomial and expression enclosure applications; compare dependency-sensitive and naive bounds. Outside the accepted 002A–002D scope; carried forward as proposed RLT-PDE-003.

No source implementation changes proposed yet. No universal theorem, certified PDE solver, native host floating-point verification, or physical correspondence claim. SymLean integration is a separate later phase.

Example: x in [-1,2], x*x with independent interval factors gives [-2,4]; the dependent square has exact range [0,4]. This is a specification witness, not a newly checked FloatLib theorem.
