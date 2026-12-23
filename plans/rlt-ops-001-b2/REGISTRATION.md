# RLT-OPS-001 part C: restricted Backblaze B2 key

Registered 2026-12-23, before its tool was written. It adds to [part C](../rlt-ops-001-c/PART-C.md), step 4. The tools of parts A and C stay byte-identical.

## Reported and decided by Dan, 2026-12-23

- The provider is Backblaze B2. The private bucket exists, with Object Lock enabled.
- The web console offers broad key permissions only, so the key is created with the B2 Native API.
- The key has neither `deleteFiles` nor `bypassGovernance`.
- Administrator credentials stay on the Mac. The server receives the restricted key only.

## The seven rights

| Right | Needed by archive.py for |
|---|---|
| `readBuckets` | reading the versioning state |
| `readBucketRetentions` | reading the Object Lock state |
| `listFiles` | telling "no such object" from "not allowed" |
| `readFiles` | reading back each upload |
| `writeFiles` | uploading |
| `writeFileRetentions` | locking each upload |
| `readFileRetentions` | confirming each lock |

The key is limited to one bucket and to names under `evidence/`. It ends after 90 days, the period for which a store check is valid. The 90 days are a developer default and can be changed with `--days`.

[10 controls](controls.json) are registered.
