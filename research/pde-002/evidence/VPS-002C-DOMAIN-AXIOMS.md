# RLT-PDE-002C — domain identity and axiom audit

Operator-supplied VPS transcript, December 7, 2026 local date.

```
DOMAIN SOURCE IDENTITY: PASS
Domain.lean SHA-256: PASS
Domain.olean SHA-256: PASS
domain.log SHA-256: PASS
Domain declarations audited: 22
21 ['Classical.choice', 'Quot.sound', 'propext']
1 ['Quot.sound', 'propext']
DOMAIN AXIOM GATE: PASS
RLT-PDE-002C DOMAIN AUDIT: PASS
```

The prescribed audit compares the source with commit daca85fca97e0ca20dfa4802ac6d6edc0cd2f5cd, verifies all three hashes registered in VPS-002C-DOMAIN.md, and checks the ordered unique declaration inventory and axiom allowlist. Combined with 002B, 688 declarations reportedly pass, 687 using all three allowed axioms and one using two. The individual declaration with two axioms is not identified by the supplied histogram. Raw artifact publication and independent checker replay remain pending. Overall acceptance PENDING.
