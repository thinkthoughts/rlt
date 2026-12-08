# RLT-EXT-001G — Independent VPS verification

## Provenance

Operator: Daniel Hawkley (asserted identity).
Environment: independent Ubuntu VPS.
Transfer: local filesystem copy from the sealed evidence directory.
Import date: 2026-12-08.

Verified candidate:
46df6308f71a052b5309f590ade39248f86817eb

EXT-001D parent:
e61e62ebc3c89116797198da8849307bc71eeff6

Native baseline:
58f1d40b3e07fb0e2681e5208da319a1f388a7ce

## Evidence

Original archive SHA-256:
912b4529a3b9398ca12eb0889d2583f62d45ba960ba7b76412148dcf7c5d1243

Original runner manifest SHA-256:
1f5b0fcb55239f410d2a3c14d8acd4ef8ff8cb22d2c71f35a1f14ec750f0339a

All 112 manifest-listed files passed integrity verification.
The final console transcript is preserved separately and included
in the portable archive.

## Independent execution results

- 57 of 57 verification gates passed.
- 506 regression tests passed; zero failed.
- Ten concurrent H1 rounds passed.
- All 27 candidate adversarial probes matched expectations.
- All 21 mutants were killed by designated tests.
- Source restoration and final source integrity passed.
- 3651 native paths compared, including 2159 generated certificates.
- 3648 paths were byte-identical; three authorized paths differed.
- All 3479 native command comparisons were identical.
- Zero unexpected differences and zero incomplete comparisons.

Kernel, syntax, specification and certificate tree identities
matched the native baseline.

The verification used one execution segment, without resume.

## Limitations

Individual supporting logs are associated with the sealed run
identity where they do not explicitly identify their own revision.

Operator independence is asserted, not authenticated.
The evidence does not establish physical correspondence or
acceptance of external research claims.

The publication revision is distinct from the executed candidate.
