# RLT-EXT-001E — Independent VPS evidence

## Provenance

Operator: Daniel Hawkley (asserted identity).
Environment: independent Ubuntu VPS.
Transfer: local filesystem copy from the operator's sealed evidence directory.
Import date: 2026-12-08.

Verified candidate:
e61e62ebc3c89116797198da8849307bc71eeff6

Native baseline:
58f1d40b3e07fb0e2681e5208da319a1f388a7ce

## Evidence

The original archive and its extracted evidence are preserved.

Original archive SHA-256:
1a39e6de8ba668d8d96427d4036557ebb15b74758da1f3a803ad89b4998fd069

Original manifest SHA-256:
ecdcb11c3057b0f65f31d5eed82a8503d0e6f22646ff68468e58a7bad81c3b49

All 13 manifest-listed files passed integrity verification.

INTAKE.tsv distinguishes explicit source identities, source-file
hash correspondence, associated evidence and unbound transcripts.

## Findings

E-F01: Optional Python schema validation caused an environmental
difference in historical probe M2b. Corrected-environment replay passed.

E-F02: The initial parallel regression failed one H1 test.
Subsequent targeted executions and serial regression passed.
Shared mutable fixture paths were identified as an inherited defect.
The exact failing interleaving was not captured.

E-F03: Mutation-runner integrity improvements were identified.

The historical comparison covered 3651 paths, including 2159
generated certificates. Of these, 3649 were byte-identical and
two explicitly permitted source files differed.

All 3479 command comparisons were identical, with zero differences
and zero incomplete comparisons.

Failed executions are preserved alongside successful executions.

## Limitations

Evidence hashes establish byte identity, not operator authentication.
Unbound transcripts do not independently establish source identity.
Execution conditions and exit statuses absent from stored transcripts
remain operator-reported.

This intake does not establish acceptance of external research claims.
