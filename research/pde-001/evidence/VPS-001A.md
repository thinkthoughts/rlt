# VPS replay — 2026-12-07

Evidence source: operator-supplied terminal transcript, not a remotely observed execution by the assistant.

Research checkout: `0a90ed6a0d3cc5fa4020b6ee6a615422a5b83bea` (detached).

```
d6896010070760d63a75e8fe892d1a583303640df016f6b09a68de89cb792708  oracle/oracle.py
3858c3df40389078df7bc705027348091b86b721894755b39460052ccdcb287c  oracle/test_oracle.py
.containment inputs: 8193
.lattice comparisons: 131088
.
----------------------------------------------------------------------
Ran 3 tests in 3.423s

OK
504
```

Both hashes match registration. Python reference suite: PASS (reported). The generator emitted 504 theorem declaration lines (reported); this count alone does not establish statement correctness or successful Lean checking. No generated-file hash was supplied. FloatLib build, proof checking, declaration-specific axiom audit and independent checker replay remain pending. Overall acceptance: PENDING.

Resources reported: 25 GB disk available, 14 GiB RAM available, Lean 4.36.0 toolchain present. No upstream fork changes.
