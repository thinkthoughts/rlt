# RLT-EXT-001G — Independent Assessment

Date: 2026-12-08

## Disposition

Independent execution: PASS.
Evidence intake: completed locally.
Software acceptance: recommended, pending maintainer review.
Merge authorization: PENDING.
External pilot research acceptance: PENDING.

## Verified implementation

Candidate:
46df6308f71a052b5309f590ade39248f86817eb

Native preservation baseline:
58f1d40b3e07fb0e2681e5208da319a1f388a7ce

## Results

| Verification | Result |
|---|---|
| Mandatory dependencies and toolchain | PASS |
| Independent verification gates | 57/57 |
| Parallel regression | 506 passed, 0 failed |
| Concurrent H1 rounds | 10/10 |
| Candidate adversarial probes | 27/27 |
| Mutation testing | 21/21 killed |
| Native paths compared | 3651 |
| Byte-identical paths | 3648 |
| Authorized differing paths | 3 |
| Identical native command results | 3479 |
| Unexpected differences | 0 |
| Incomplete comparisons | 0 |
| Kernel, syntax, spec, certificates | Identical trees |

## Corrective findings

F01: Mandatory pinned verification dependencies passed.
Historical M2b environmental behavior was reproduced.

F02: Concurrent H1 fixture isolation passed independent testing.

F03: Strengthened mutation classification, restoration and
post-mutation regression passed.

F04: Unsupported research acceptance promotion was refused.

F05: Mandatory tool requirements and transcript tool checks
passed the registered adversarial tests.

F06: Historical independent evidence was imported locally,
with explicit provenance and source-binding classifications.

## Residual limitations

The EXT-001F residual limitations register remains applicable.

In particular:

- Internally consistent transcripts can be fabricated.
- Operator identity and independence are not authenticated.
- Recorded tool availability is not independently observed
  merely by validating a record.
- Registry policy integrity depends on review.
- Filesystem time-of-check/time-of-use limitations remain.
- Dependency preflight does not verify every installed file.
- Other native test helpers retain cross-process scratch-path risks.
- The exact historical H1 failure interleaving was not captured.
- Resume does not adequately bind reused logs and all execution
  conditions to earlier segments.

The independent EXT-001G execution did not use resume.
No claim is made that these limitations have been eliminated.

## Evidence registration

See:

- verification/rlt-ext-001e/
- verification/rlt-ext-001g/

The historical failed executions remain preserved.
The original evidence manifests remain unchanged.

## Authority boundary

The external registry establishes evidence consistency within
its implemented checks. It does not establish authenticated
execution, physical correspondence or external research acceptance.

Acceptance of the RLT software extension is distinct from acceptance
of research records registered by that extension.

Both FloatSpec pilot records must remain pending.

The native RLT kernel and its mathematical authority are unchanged.

## Recommendation

The independently verified EXT-001F implementation is recommended
for software acceptance within the documented scope and limitations.

Maintainer authorization remains required before merge.

The publication commit must contain only evidence and documentation
changes relative to the verified candidate.
