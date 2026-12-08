# RLT-PDE-001E — exact exported theorem coverage

Operator-reported VPS execution, December 7, 2026 local date. Checkout 0ae7fe90e819ef8c13ab738f60a827fa56678a9b.

Historical parser failures retained: numerical names use num.i rather than num.num; the original coverage predicate incorrectly included nested auxiliary theorems as direct roots. The corrected predicate requires exactly one _proof_1_1 descendant for each of the 504 registered direct roots and rejects unexpected or duplicate names within the audited case namespace.

Reported results:

```
Inventory mutations rejected: 12
Ran 3 tests in 0.002s
OK
Requested roots: 504
Exported research theorems: 504
Verified auxiliary theorems: 504
Total theorem records: 1453
Record inventory: {'app': 47900, 'axiom': 2, 'bvar': 37, 'const': 2122, 'def': 604, 'forallE': 5406, 'ie': 63445, 'il': 46, 'imax': 7, 'in': 7895, 'inductive': 91, 'lam': 7406, 'letE': 285, 'max': 18, 'meta': 1, 'natVal': 163, 'num': 2410, 'param': 11, 'proj': 91, 'quot': 4, 'sort': 25, 'str': 5485, 'strVal': 10, 'succ': 10, 'thm': 1453}
EXPORTED THEOREM COVERAGE: PASS
3306d146e96982642f5cdd96e59f98d1324896ea948cfebe695f2f17f1d27860  correspondence/audit_export.py
6be2f04e00b1ca79443279b1b4b59a357911b9fc192b29e37c1b84cd6181a0f0  correspondence/test_audit_export.py
RLT-PDE-001E INVENTORY: PASS
```

Export SHA-256: def1401d270a09ca6dbe98f541d7be90690fedb6496630f196ad05175d01c48b.
Ordered roots SHA-256: 9788e9f5eefeaf3c2e72ed4da67f691ce776c1015ef65086617cb20fba0b019e.

Coverage is REPORTED_PASS. This checks theorem names and multiplicity, not expression-level statement correspondence or the meaning of every record. Raw artifacts have not been independently inspected here. Elaborated statement correspondence, evidence publication and final scoped acceptance remain PENDING.
