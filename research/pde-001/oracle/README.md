# RLT-PDE-001A — finite rational rounding oracle

Status: LOCAL_REFERENCE_TEST_PASS; acceptance PENDING.

Run with Python 3.10+ from this directory: python3 test_oracle.py

Observed local execution: 3 tests passed; 131088 lattice comparisons and 8193 containment inputs, plus targeted binary32 tests. The finite input grid is i/128 for -4096 <= i <= 4096, precision 2 through 5, emin=-2, emax=3. This is exhaustive only over that grid. The second algorithm enumerates representable values and selects neighbors; both are Python implementations sharing format conventions. No FloatLib execution or Lean proof is claimed. Scope: finite rational inputs, four rounding modes, signed zero metadata, infinity outputs. Excludes NaN inputs, exception flags, arithmetic operations, and general interval expressions.

SHA-256 of locally tested files:
- oracle.py: d6896010070760d63a75e8fe892d1a583303640df016f6b09a68de89cb792708
- test_oracle.py: 3858c3df40389078df7bc705027348091b86b721894755b39460052ccdcb287c

Next: map this specification to pinned FloatLib API and compare values and signs, then audit kernel proofs.
