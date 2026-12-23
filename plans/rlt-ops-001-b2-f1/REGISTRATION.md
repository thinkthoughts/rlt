# RLT-OPS-001-B2-F1: existence check on Backblaze B2

Registered 2026-12-23, before the correction was written.

## Reported by Dan, 2026-12-23

Key creation, key check on the server, `STORE_CHECK`, post-quantum packing, the disk copy and the independent restore passed. `send` then stopped before the transfer: `cannot tell whether the object exists: An error occurred (403) when calling the HeadObject operation: Forbidden`.

## Finding

1. `archive.py` asks for the object with HEAD and accepts only 404 as "absent". The refusal was the safe outcome.
2. Backblaze is reported to answer 403 for a missing object when the key lacks `listBuckets` ([kopia#5329](https://github.com/kopia/kopia/issues/5329)). Our key lacks it. Backblaze's own documentation lists HEAD under `readFiles` and leaves this case out.
3. **Developer error.** The [key registration](../rlt-ops-001-b2/REGISTRATION.md) said that `listFiles` tells "no such object" from "not allowed". That holds for Amazon's equivalent right. It was not checked for HEAD on Backblaze, and the stand-in store answered 404.
4. `send` uses HEAD twice more **after** the upload, to find the version and to confirm the lock. [One report](https://github.com/unloke/prepforge/pull/41) has HEAD refused on Backblaze for an object that exists. Correcting only the first check could therefore upload a locked object and then fail to count it.

## Decision

Ask the listing instead of HEAD, with the key as it is.

| Question | Before | Corrected | Right, already granted |
|---|---|---|---|
| Does the name exist? | HEAD | list of all versions under the exact name | `listFiles` |
| Which version was uploaded? | HEAD | the same list; exactly one version | `listFiles` |
| Is it locked? | HEAD | Get Object Retention | `readFileRetentions` |

- The list also shows hidden objects, which HEAD reports as missing. Duplicate protection gets stricter.
- An empty list counts as absence only after the same list has found the locked test object that `check-store` left behind.
- 403 is never read as absence.

Rejected: adding `listBuckets`. It needs a new key and more rights, still misses hidden objects, and leaves the lock check depending on HEAD.

Everything else in `send` stays the accepted code of part A, byte for byte. Deletion, lock changes and governance bypass stay prohibited. [10 controls](controls.json) are registered.
