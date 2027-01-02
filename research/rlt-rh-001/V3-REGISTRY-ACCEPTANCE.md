# RLT-RH-001 — manuscript v3 registry acceptance

**Date:** 2027-01-01 (Denver time)  
**Verdict:** ACCEPTED — scope-qualified (source registration, registry integrity and software regression).  
**Acceptance and publication authorized by:** Dan Hawkley, author and VPS operator, in the research conversation; recorded with ChatGPT (OpenAI) assistance.  
**Tested candidate:** [`0cf4c6d4046fcb27f6259bcc757b9ccbf05f94f2`](https://github.com/thinkthoughts/rlt/commit/0cf4c6d4046fcb27f6259bcc757b9ccbf05f94f2).  
**Pre-acceptance branch head:** `45953a354ff504c4b35d3345cfaa981c1d6c1eb4`; only the manuscript acceptance chronology changed after the tested candidate.

## Evidence

- Independent operator VPS replay: fresh clone of the registry branch, detached at the full tested SHA, `cargo test --release` completed successfully, **414 passed, 0 failed, 0 ignored**; no changes reported by the post-run `git status --short`.
- Workspace: `/home/dan/rlt-rh-v3.rGDslm`.
- Operator-reported raw regression log SHA-256: `7d6181b636a003aaf30e0fa84d9eca8b15403cefb4a9671b6b77bb6e0f6e3ded`. The log is retained by the operator; this record is based on supplied terminal output (all test summaries, aggregate count, exact Git HEAD and emitted digest), not custody of the raw log by the reviewer.
- [Push CI 53095667258](https://github.com/thinkthoughts/rlt/actions/runs/53095667258): check and GDT comparison jobs succeeded. The scheduled provenance job was skipped as configured, not a pass.
- Registry review: seven new excerpts correspond verbatim to the pinned v3 LaTeX; registered/available counts 39/22; digest `ae3b59fe73374e5fd5d4a0ea724f155d8d69935088961ab879964b789676b8da`. Only the registry, its digest pin and golden inventory counts changed in the software candidate.

## Scope and publication

The manuscript was separately accepted at [`3e5094f`](https://github.com/thinkthoughts/rlt/commit/3e5094f2bc36dbf7363992bccf43d4b1683782af); see [V3-ACCEPTANCE.md](V3-ACCEPTANCE.md). Publish with a merge commit to preserve the pinned source in main's ancestry. The exact accepted PDF SHA-256 is `9fa53bbe5cd716bfd4f3c47983c78e1d7b559137935fd3a4d85caea2cb8c8573`. Public site deployment and live checks are separate from this record.

Version 2 remains the written source of record for the frozen Lean statements. S6, S7-R1, the companion, prior versions, evidence and RLT inference kernel are unchanged. R3 is an equivalence, not establishment of RH. Supplementary v3 Lean statements remain developer evidence; strict OxiLean comparison FAIL / NOT ESTABLISHED, interrupted run BLOCKED and full RLT-RV assurance deferred remain in force. The separately documented Math Note 02 is outside this registry acceptance.

This record is post-test documentation, not a new test subject.
