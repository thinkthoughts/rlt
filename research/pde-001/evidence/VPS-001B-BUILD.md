# RLT-PDE-001B — targeted build

Date: 2026-12-07 (operator transcript).
Evidence: operator-supplied VPS terminal output; not independently observed by the assistant.

```
Build completed successfully (4431 jobs).
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       194G  177G   17G  92% /
TARGETED BUILD: PASS
```

The preceding source identity record pins FloatLib to cae852a3ad458573386ec4574c0a46960fb5ac30 and Lean 4.36.0. The requested targeted build covered the import closures of Rounding.Directed.Runtime and Format.Catalog in FloatLib.Floats.Formats.BinaryInterchange. The reported success is recorded; full build log and resolved dependency checkout identities have not been supplied.

This is not a full-library independent replay and does not establish validity of the 504 generated candidate theorems. Candidate kernel checking, declaration-specific axiom audit, and independent checker replay remain pending. Overall acceptance: PENDING.
