# Supplementary developer checks for manuscript version 3

2026-12-31. **Developer evidence only.** Separate from the twelve frozen statements, the 33 controls, and the S6 and S7-R1 acceptances, which gain nothing from this folder.

| Lean name | Manuscript | Content |
|---|---|---|
| `thm_5_1` | Theorem 5.1 | `left5` is idempotent on every set |
| `cor_5_2` | Corollary 5.2 | fixed points of `left5` are the subsets of the critical line |
| `rem_5_3_value`, `rem_5_3_ne` | Remark 5.3 | the example `{1/4, 1/2}` |
| `rem_6_2_first`, `rem_6_2_second` | Remark 6.2 | where each premise is used |
| `sec_6_1_pole` | Section 6.1 | `riemannZeta 1` is nonzero |

[SupplementV3.lean](SupplementV3.lean) imports the frozen companion at `e558a7640abb811b8ea940d86c0dd0340ba32cf3` and leaves it unchanged. [output.txt](output.txt) is the recorded output.

**Coverage.** One native Lean run on the developer's machine. Export, OxiLean and Nanoda replay, statement comparison, the declaration audit and replay by another operator were not performed on these statements. They were written after the proofs in the manuscript and were not preregistered.

**Reproduce**, after the build in Section 14 of the manuscript, from its `companion` directory, with the path to this folder in `S`:

```sh
lake env lean "$S/SupplementV3.lean"
```

Written by Claude (Anthropic) at the direction of Dan Hawkley.
