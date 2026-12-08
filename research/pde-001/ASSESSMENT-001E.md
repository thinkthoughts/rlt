# RLT-PDE-001 — final scoped assessment

Date: December 7, 2026 (local date).
Status: ACCEPTED within the registered finite research scope, based on operator-reported execution and independent inspection of published artifacts. External fresh replication remains pending.

## Evidence

Publication commit: 5aa1ad8787a551e2843bf080cd6fdf6d517e7d02.
[Sealed artifacts and manifest](https://github.com/thinkthoughts/rlt/tree/5aa1ad8787a551e2843bf080cd6fdf6d517e7d02/research/pde-001/evidence/001e).

- 001A: 131,088 exact rational lattice comparisons, 8,193 containment inputs, three tests.
- 001B: 504 closed bit-pattern equalities across binary16/32/64, both signs, four rounding modes; Lean 4.36.0 kernel compilation and declaration-specific axiom audit passed.
- 001C: independent encoding-space binary-search audit of 504 written statements, eleven known binary16 witnesses, fourteen rejected mutations.
- 001D: leanchecker and leanchecker-paranoid exits zero, Nanoda 2368 declarations with no typechecker errors and one pretty-printer error, Con-ron 2150 accepted declarations with Lean.Syntax modeling notice.
- 001E: 504 direct and 504 expected auxiliary theorem names, 1453 total theorem records; twelve rejected inventory mutations; 504 compiled type correspondence obligations; thirteen sealed files.

## Independent publication review

All thirteen files were retrieved at the publication commit as base64, decoded and independently hashed with a SHA-256 implementation self-tested against the empty and abc standard vectors. All thirteen hashes matched the published manifest, including the 3,790,832-byte NDJSON export and both compiled modules. Directory inventory contained exactly thirteen artifacts plus SHA256SUMS. Previously recorded artifact digests matched.

All 504 published compilation log lines were inspected using an anchored declaration-specific parser, with ordered names and permitted axiom subset (propext, Quot.sound, Classical.choice); all passed. The correspondence source was independently reconstructed from the 504 original written theorem statements and compared byte-for-byte as UTF-8 text; exact match. Published Nanoda configuration and both external checker logs were inspected and match the reported configuration and diagnostics. Empty standalone checker logs do not independently establish exit codes; those remain operator-reported.

## Qualifications

No fresh Lean or external checker execution was performed by the publication reviewer. No independent structural comparison of every exported expression tree is claimed. Correspondence is up to Lean definitional equality. The two numerical algorithms share the finite specification and IEEE conventions. The different external checker declaration counts are not reconciled. Nanoda reports one pretty-printer error, Unable to print axioms, not a typechecker error. Standalone checker execution is not a sandboxed Lake project check. Historical source-root and export parser failures are retained in the research record. No full IEEE conformance, general PDE correctness, physical validation, upstream endorsement or upstream modifications claimed.

Next: RLT-PDE-002 certified interval arithmetic. SymLean remains a registered future target.
