# RLT-PDE-001C — semantic statement audit

Date: 2026-12-07 (local date).
Evidence source: operator-supplied VPS transcript, not assistant-observed remote execution.
Prescribed research checkout: 5fe4a73cbd4d2781e4167442104c0f8efb936a57.

```
SHA-256: fbc869604a84b8e1bbe89c3cd1f18f29d297ef0918c1907fd1bfb3da0880ec8c
Statements audited: 504
SEMANTIC STATEMENT AUDIT: PASS
.Statement mutants rejected: 14
..
----------------------------------------------------------------------
Ran 3 tests in 0.116s
OK
66a26ef91533cca42754e8373f2812c215b18449309d15dd85794f5691ce1d15  correspondence/audit_statements.py
d9043a326301c36b8f16a0f91d10e3d0e2642c4c7878d7f1cd79e81206cc895c  correspondence/test_audit_statements.py
RLT-PDE-001C: PASS
```

Reported semantic audit: 504/504 written statements. The independent algorithm searches the monotone positive IEEE encoding space and decodes exact rational values, rather than importing the original oracle or generator. Regression suite: 3/3 tests, including eleven known binary16 witnesses and rejection of fourteen specified source mutations. The numerical algorithms share format conventions and the registered finite specification.

The supplied hashes are recorded from the operator transcript; the raw execution environment and full elaborated declaration inventory were not independently inspected. This is a finite written-source audit, not a universal theorem about rounding or an independent proof-checker replay.

001C semantic source audit: REPORTED_PASS.
Elaborated statement inspection: PENDING.
Independent proof checker replay: PENDING.
Overall acceptance: PENDING.
No upstream modifications.
