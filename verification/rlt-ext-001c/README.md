# RLT-EXT-001C — registered adversarial review evidence

**What this is.** The RLT-EXT-001C evidence-boundary review of candidate
`5b6495fa53311bf798fb534a32f8d0295c1b3593`, preserved byte for byte as delivered
on 2026-12-06. It is an **adversarial self-audit**: the same assistant system
that authored RLT-EXT-001 carried it out, in a later session, against the pushed
candidate. It is an input to independent RLT review and stands apart from it.

| File | Content |
|---|---|
| `RLT-EXT-001C-REVIEW.md` | the review (findings B1–B4, H1–H4, M1–M3, L1–L2) |
| `probe.sh`, `probes-all.sh` | the probe library and sequence exactly as run |
| `probes-all.out` | the probe transcript exactly as produced |
| `compare-remaining.sh`, `compare-remaining.out` | completion of the EXT-001 output comparison, script and log |
| `SHA256SUMS` | SHA-256 of each file above and of this README |

**Known limitations of these historical scripts** (kept unchanged as evidence;
superseded by `scripts/ext-probes.py`, RLT-EXT-001D):

- they hard-code workspace paths (`/home/claude/...`);
- `run()` in `probe.sh` prints the last line of the Python cross-check and reads
  `$?` after a pipeline, so the Python *exit status* it captures is the exit
  status of `tail`, not of `check-external.py`; the printed `RESULT` line is the
  cross-check's own verdict;
- edits fail with a Python assertion but the sequence continues (it is not
  fail-closed).

`compare-remaining.out` was produced with the generated trees present and
identical in both worktrees; see `docs/RLT-EXT-001-REPORT-CORRIGENDUM.md`.

Verify: `cd verification/rlt-ext-001c && sha256sum -c SHA256SUMS`.
