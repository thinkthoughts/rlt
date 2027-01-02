# RLT-RH-001 — manuscript version 3 acceptance

**Date:** 2026-12-31  
**Verdict:** ACCEPTED BY THE AUTHOR, conditional on successful CI completion for the accepted commit; **condition met, acceptance in effect.**  
**Accepted by:** Dan Hawkley, author. Recorded by Claude (Anthropic) at his direction.  
**Accepted commit:** [`3e5094f2bc36dbf7363992bccf43d4b1683782af`](https://github.com/thinkthoughts/rlt/commit/3e5094f2bc36dbf7363992bccf43d4b1683782af), candidate revision 2.  
**Preserved predecessor:** [`7151c2cd05d50e02b15ac99fd14468ae21da5bba`](https://github.com/thinkthoughts/rlt/commit/7151c2cd05d50e02b15ac99fd14468ae21da5bba), first candidate.

## Condition

The acceptance takes effect when push run [53095194228](https://github.com/thinkthoughts/rlt/actions/runs/53095194228), at the accepted commit, completes with conclusion `success`. Any other conclusion leaves the condition unmet and returns the candidate to the author.

**Outcome: condition MET.** The run completed with conclusion `success` on 2026-12-31 at 23:36 Denver time (2027-01-01T06:36:55Z). Its `check` and `gdt-comparison` jobs succeeded; the schedule-only `source-provenance` job was skipped as configured, which is not a pass. The acceptance is in effect from that time.

**Chronology.** This record was first committed at `7fc269a` while the run was in progress, with the condition open. That text gave its time of writing as 22:45; the correct time was about 22:39. This section was updated after the run completed.

## Accepted files

In [manuscript-v3/](manuscript-v3/), which stays byte-identical to the accepted commit:

| File | SHA-256 |
|---|---|
| `SHA256SUMS` (manifest) | `727ce7f451acfd62237a87e862a05aae4be4c1983a79d80ee0c706623a1a1ea9` |
| `rh_invariance_projection_v3.tex` | `8f5db4fe42f66fbef6808ed5be919a0e1deb12ff23dda308a5bfcb08c4256878` |
| `rh_invariance_projection_v3.pdf` | `9fa53bbe5cd716bfd4f3c47983c78e1d7b559137935fd3a4d85caea2cb8c8573` |

## Scope

- This is the author's acceptance of a manuscript, following an editorial review assisted by ChatGPT (OpenAI). It adds no machine verification. CI tests the repository and its software; it does not check the manuscript's mathematics.
- R3 remains an equivalence with Mathlib's `RiemannHypothesis`. The truth of RH is outside the acceptance.
- Version 2 remains the written source of record for the Lean statements R0 to R4. Version 1 remains its historical predecessor.
- The [S6](ACCEPTANCE.md) and [S7-R1](S7-ACCEPTANCE.md) records are unchanged, and every limitation they retain stays in force, as listed in Section 13 of the manuscript.
- The [supplementary Lean checks](manuscript-v3/supplementary/README.md) remain developer evidence.
- The frozen [revision comparison](manuscript-v3/REVISION-COMPARISON.md) still reads "Final acceptance: PENDING", which was its status when sealed. This file records the later decision.

Registration in `sources/registry.yaml` is a separate reviewed change. Merging and public deployment each need separate approval.
