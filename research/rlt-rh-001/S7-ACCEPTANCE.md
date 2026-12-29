# RLT-RH-001 — S7-R1 registry and regression acceptance

**Date:** 2026-12-29  
**Verdict:** ACCEPTED — scope-qualified (source correspondence, registry integrity, and regression).  
**Tested candidate:** `8f08d4807a98dc776f754242bd6b698b1bec83ec`  
**Publication merge:** `c7bd38be641d60efa201fd763fe27d73e2707774` (same Git tree as tested candidate: `2aefbcc5c5aa99cb6adb4eef30fc488918ab14fa`).  
**Review:** [PR #26](https://github.com/thinkthoughts/rlt/pull/26).

## Regression chronology

- Candidate `96d563d2d768daf798caedee3993e62e705d1f7f`: all six newly registered RH source excerpt checks passed on the VPS; the golden validator test failed because its expected inventory still listed 32 sources / 15 available rather than 38 / 21. The validator itself reported VALID (exit 0). [GitHub CI 52566568046](https://github.com/thinkthoughts/rlt/actions/runs/52566568046) reproduced that failure.
- R1 `8f08d4807a98dc776f754242bd6b698b1bec83ec`: changed only the two counts in `tests/expected/validate.out`. The registry counts were independently recomputed from YAML. No executable test, definition, proof, or frozen S6 evidence was changed.
- Dan Hawkley's independent VPS replay of R1: targeted golden test 1/1 PASS, full release regression **414/414 PASS**, zero failures, clean checkout. The original failed run remains preserved. Operator-supplied rendered terminal transcript SHA-256: `944e589a8b2e76f6a568038ef5347b2ca9aa376fd5676fc5135b285ce100a265` (uploaded Markdown, not the original raw log).
- [GitHub PR CI 52596689263](https://github.com/thinkthoughts/rlt/actions/runs/52596689263) and [push CI 52596678622](https://github.com/thinkthoughts/rlt/actions/runs/52596678622) succeeded. The PR check included formatting, Clippy, pinned-source fetch, and full `scripts/verify.sh` with `RESULT all checks hold`. The schedule-only source-provenance job was skipped as configured, not a separate PASS.

## Scope

This acceptance registers the original manuscript versions, local definitions, exact R3, S6 evidence and [Math Note 01](MATH-NOTE-01.md) without modifying the RLT inference kernel. The general idempotence equation is a hand-proved mathematical corollary, not one of the twelve independently replayed S6 statements. R3 is an equivalence with Mathlib's RiemannHypothesis, not a proof of RH.

[The S6 acceptance](ACCEPTANCE.md) remains unchanged. Strict OxiLean comparison remains FAIL / NOT ESTABLISHED; the interrupted run remains BLOCKED; full RLT-RV assurance is deferred. Public site deployment is a separate S7 publication check; this record does not assert it has occurred.

This acceptance record and corresponding dated roadmap addendum are post-test documentation only, not part of the frozen R1 test subject.
