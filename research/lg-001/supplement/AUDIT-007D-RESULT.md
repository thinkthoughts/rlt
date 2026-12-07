# LG-007D — Imported environment declaration audit

Operator-reported VPS result, December 7, 2026.

Audit candidate: `3c1aa9b2047f82fe3c77c7228947f9b4d6abdfc4`.
Mathematical source candidate: `176e91e6a9bdfef516439966e49e882186cc7b49`.
Lean 4.34.1; reused development oleans and dependency search path.

Lean audit exit: 0. Optimized Python validator reported:

```json
{
  "public": 149,
  "environment": 373,
  "additional": 224,
  "private_helper": "_private.PartitionLists.0.RltLg.PartitionLists.toList_get",
  "by_module": {
    "Correspondence": 35,
    "IdealRows": 31,
    "PartitionLists": 40,
    "Peeling": 50,
    "Recursion": 51,
    "ShiftedWindow": 94,
    "StatementCoverage": 37,
    "TwoValue": 35
  },
  "axiom_policy": "PASS",
  "acceptance": "PENDING"
}
```

Development environment axiom audit: PASS. Exact public inventory and axiom-set correspondence validated by the operator-run checker. Scope is imported constants attributed to the eight named modules, not all transitive dependency declarations. Raw logs have not been independently received or authenticated. Statement fidelity, direct computational replay, dependency provenance and fresh independent acceptance remain pending. No claim of whole-paper verification or geometric identification.
