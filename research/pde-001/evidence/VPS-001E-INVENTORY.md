# RLT-PDE-001E — artifact inventory and checker qualification

Evidence: operator-supplied VPS transcript, not independently observed execution.

The operator reports SHA256SUMS verification of ten local artifacts:

- RltPde001B.lean
- RltPde001B.olean
- compile.log
- roots.txt
- relationships.ndjson
- nanoda.json
- nanoda.log
- con-ron.log
- leanchecker.log
- leanchecker-paranoid.log

All ten reported OK. The complete SHA256SUMS manifest has not been supplied or published. Both standalone Lean checker logs are empty; their successful exit statuses were separately reported.

The export metadata identifies lean4export version 3.1.0, export format 3.1.0, Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9.

Full supplied Nanoda diagnostic:
```
Checked 2368 declarations with no typechecker errors, 1 pretty printer errors: [
    "Unable to print axioms",
]
```

Nanoda returned zero as previously reported. Typechecking success is qualified by the pretty-printer diagnostic; do not claim that Nanoda independently printed the complete axiom inventory. The Lean declaration-specific audit is a separate gate. Con-ron reported 2150 accepted declarations; the difference in reported counts is not reconciled.

Artifact inventory: REPORTED_PASS (10/10).
Named root coverage, elaborated statement correspondence, raw evidence publication and final scoped acceptance: PENDING.
