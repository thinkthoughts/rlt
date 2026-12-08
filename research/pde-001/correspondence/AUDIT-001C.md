# RLT-PDE-001C — independent semantic statement audit

Status: candidate implementation registered; execution PENDING.

Audit the exact generated source, not elaborated declarations. The independent algorithm binary-searches ordered positive IEEE bit patterns using rational decoding, handles sign separately and uses a virtual next finite grid value at overflow. It imports neither oracle.py nor generate.py. The fixed source grammar checks all 504 input tuples, exact canonical numerator/denominator, output bits, proof tactic spelling and paired axiom requests; it rejects extra lines. The specification and IEEE conventions remain shared assumptions. Known binary16 witnesses and 14 source mutations are proposed regression tests. This is not universal IEEE correctness or an independent Lean kernel replay.

From research/pde-001:
```sh
python3 -B correspondence/audit_statements.py /tmp/RltPde001B.lean --sha256 fbc869604a84b8e1bbe89c3cd1f18f29d297ef0918c1907fd1bfb3da0880ec8c
python3 -B correspondence/test_audit_statements.py /tmp/RltPde001B.lean
```

Require both exits zero. Record exact source hashes, output and test counts. Independent elaborated statement inspection and independent checker replay remain separate.
