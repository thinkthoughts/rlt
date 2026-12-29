# Amendment 001, Addendum 001B

2026-12-29. By Claude, **for Dan's review with the candidate**. Corrections to the runner after developer run 1, at candidate `a908aa5`. Lean sources, fixtures, statements, predictions and outcome codes stay unchanged. Run 1 is preserved in [developer-run-1/](../developer-run-1/): **17 of 33 controls matched, 16 deviated.** Its audit of the solution passed.

| Deviations | Cause | Correction |
|---|---|---|
| P03, D01 to D08, Q05, Q06, R03, R04 | the runner asked for `Q06_equivalent` from modules that lack it. `leanexport` printed a panic and still exited 0, so one missing target held back all positive results | request it from its own module; any message from `leanexport` now stops the run |
| P01, E02, E03 | OxiLean verified all 59,745 records and found all twelve statements identical. Its stricter comparison of the other challenge records gave NOT ESTABLISHED, because five of 52,302 differ | plain replay decides P01, as registered. The strict comparison is kept as a separate supplementary run with its negative verdict |

**The five differing records** are `RLT.RH001.MathlibForm` and four Mathlib records about `Bool`. `tools/audit.py --binders` shows that the names of bound variables are the only difference: Lean generates such names from the file name (`Challenge.Statements` against `RLTRH001.Defs`), and the exporter merges expressions that differ in them alone. They carry no mathematical content. The frozen challenge stays as it is.

**The audit** no longer lists unproved challenge theorems as differing definitions when a submission offers a single target. The verdict on the solution is unaffected, since it names all twelve.

**Added, supplementary:** Lean's own `lake comparator --paranoid`.
