# RLT-PDE-001D — artifact identity and external proof checker replay

Date: December 7, 2026 (operator local date).
Evidence source: operator-supplied VPS terminal excerpts, not independently observed remote execution.

## Artifact identity

The operator reports successful byte comparisons of the copied Lean source against the original generated source and the compilation log against the original Lean verification log.

Reported SHA-256 fingerprints:

```
fbc869604a84b8e1bbe89c3cd1f18f29d297ef0918c1907fd1bfb3da0880ec8c  RltPde001B.lean
b0d1042378314a706c250a23a7e779c27e807893dc36534d6158f3cc67e34c16  RltPde001B.olean
6097c522a9413fbf5cd34b4d8a35213514b059c921adcb99bf33404e42834d6c  compile.log
9788e9f5eefeaf3c2e72ed4da67f691ce776c1015ef65086617cb20fba0b019e  roots.txt
def1401d270a09ca6dbe98f541d7be90690fedb6496630f196ad05175d01c48b  relationships.ndjson
```

COMPILED ARTIFACT IDENTITY: PASS (reported).
PROOF EXPORT: PASS (reported).
The prescribed export invocation targets 504 named roots, case_0001 through case_0504, using the Lean 4.36.0 bundled leanexport. Reported export size: 3.7 MB (ls -lh rounded display); elapsed time: 3.027 s. Artifact bytes have not been supplied for independent inspection.

## Checker results

Previously reported standalone module checks: leanchecker PASS (12.279 s), leanchecker-paranoid PASS (12.371 s).

Nanoda: operator reports NANODA: PASS. Full checker output and elapsed time not supplied. Prescribed configuration permits propext, Classical.choice and Quot.sound, with unpermitted axioms a hard error, nat and string extensions enabled.

Con-ron: operator reports the following output from the bundled binary, with two workers and a 1800-second timeout:

```
con-ron: 1 inductive blocks modelled in-process: Lean.Syntax (30 generated records, checked by the fold as declarations and not counted as records of the file)
con-ron: accepted 2150 declarations (--verified)
real 0m6.052s
user 0m6.974s
sys 0m0.164s
CON-RON: PASS
```

The 2150 declarations are the accepted export closure, not a count of novel research theorems. The Lean.Syntax modeling notice is retained verbatim. The direct checker workflow is not a sandboxed Lake project check.

## Remaining gates

- Inspect exact elaborated theorem statements and confirm their correspondence to all 504 audited written statements.
- Confirm named roots are represented in the exported declaration inventory.
- Preserve and hash raw artifacts, checker configurations and complete logs; publish reproducible evidence.
- Final scoped acceptance review.

External checker replay: REPORTED_PASS (Nanoda and Con-ron).
Overall acceptance: PENDING.
No upstream modifications or universal floating-point correctness claim.
