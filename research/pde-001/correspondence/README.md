# RLT-PDE-001B — bit-level rounding correspondence

Status: SOURCE_MAPPED; generator registered, execution and acceptance PENDING.

The generator targets Model.Internal.Directed.roundRat and Model.toNatBits at FloatLib cae852a3ad458573386ec4574c0a46960fb5ac30. It proposes 504 closed equalities across binary16, binary32 and binary64, four directions, both signs and 21 rational magnitudes per format. Each theorem uses decide +kernel and prints its axiom dependencies. This is a finite test inventory, not a general rounding correctness proof. The API is internal and pinned. NaNs, flags, nearest-away and away-from-zero are excluded.

The registered 001A source hashes were independently recomputed from GitHub connector text and matched. Direct git clone failed in the assistant execution environment (DNS); the Python suite and Lean proofs have not been replayed in this turn.

## Replay

From the RLT checkout, run:
```sh
cd research/pde-001
sha256sum oracle/oracle.py oracle/test_oracle.py
(cd oracle && python3 test_oracle.py)
python3 correspondence/generate.py > /tmp/RltPde001B.lean
grep -c '^theorem case_' /tmp/RltPde001B.lean
```
From a clean FloatLib checkout at the pinned commit, after fetching the pinned Mathlib cache and building:
```sh
lake env lean /tmp/RltPde001B.lean > /tmp/rlt-pde-001b.log 2>&1
```
Require exit zero, 504 declaration-specific axiom reports, no unexpected axioms (only propext, Classical.choice, Quot.sound allowed), no sorry or native evaluation axioms. Inspect exact statements and preserve hashes and logs. The generator and command are proposed, not yet Lean-validated. Cache retrieval is not independent kernel replay.
