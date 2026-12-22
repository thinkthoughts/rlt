# RLT development priority register

As of 2026-12-22 · Revision 2 · **Draft for Dan's review.** This is the high-level coordination register, not a verification certificate. Project-level pinned specifications, run evidence, manifests and acceptance decisions remain authoritative. Statuses below are either confirmed intake facts or last-reported milestones; reconfirm candidate/evidence heads before executing. No private collaborator details or non-public evidence are published here. Track restricted work separately.

## What we are optimizing

Advance three connected capabilities: finite relationship verification in RLT, independent reproducible evidence in RLT-RV/SDK, and our own usable Studio/Sister applications. External projects are bounded research pilots supplying reusable controls and capabilities. New forks do not supersede open acceptance requirements. Keep one substantial developer task active at a time per agent/context; one independent acceptance task as resource permits. Do not start competing heavy builds on the same VPS.

## Workstreams and current gates

Priority classes: **P0** closure of existing critical gates; **P1** next substantive development; **P2** prepared research queue; **P3** hold/watch. Labels describe the next action, not the scientific value of the work. No hidden promotion from developer pass to independent acceptance.

| Project | Priority / state | Latest milestone or evidence state | Source / pin | Next action / gate |
|---|---|---|---|---|
| RLT kernel | P0 · maintenance / foundation | main pin checked at registration; existing prover/definitions work | [rlt](https://github.com/thinkthoughts/rlt/tree/main) · `6514e29a59e2805b7feded176763318afe05b1d5` | Reconfirm test and commitment inventory; keep kernel small; register any proposed extension and separate finite/classical commitments |
| RLT-RV | P0 · AWAITING ACCEPTANCE | Last reported corrected candidate: 106 contract controls and nine mutants detected; 28/28 developer stages, seal verified | [rlt-rv](https://github.com/thinkthoughts/rlt-rv) · candidate `59a69fb58921a924491b4fefa4c448f4a4f4c8ed`, reported evidence `f18b116` | Confirm exact branch/evidence head and run fresh independent acceptance; reconcile outcome before promoting |
| RLT SDK / replay backends | P0 · acceptance reconciliation | SDK and OxiLean candidate bundles and VPS O2 logs previously produced; not a blanket acceptance claim | [rlt-rv](https://github.com/thinkthoughts/rlt-rv), [oxilean](https://github.com/thinkthoughts/oxilean) | Reconcile each exact pinned acceptance record, retain failure/unsupported/timeout distinctions; keep Nanoda and OxiLean capability results distinct |
| Refuto / Corrigenda / Errata | P0 · AWAITING ACCEPTANCE | 001A report: all 105 required checks passed; 12 certificates replayed; six findings; some controls unsupported/inconclusive; no independent VPS acceptance recorded | [Refuto 001A](https://github.com/thinkthoughts/Refuto/tree/rlt-refuto-001a) · candidate `3155a19dd4044eac5e9605ab1c60b52a3ff4115b`; [Corrigenda](https://github.com/thinkthoughts/Corrigenda/tree/rlt-refuto-001a); [Errata](https://github.com/thinkthoughts/Errata/tree/rlt-refuto-001a) | Independent reproduction at the precise pin; do not expand corpus before 001A acceptance. Register proof-survival gate; unpublished planted mode/helpers and Mathlib budget remain blockers |
| Readable-Law / InfinityTwo | P0 · acceptance / review | Last reported consolidated 12 stages passed and five tampering controls refused; public branch and finite/continuum distinction documented | [InfinityTwo](https://github.com/thinkthoughts/InfinityTwo) | Verify published pin and independent VPS replay; distinguish finite checks from classical equation correspondence |
| sister.now / RLT Studio | P1 · RESUME | Browser-local interface prototype; verification views not connected; private Studio demo link | [sister repo](https://github.com/thinkthoughts/sister), [site](https://sister.now), [Studio branch](https://github.com/thinkthoughts/rlt-rv/tree/rlt-studio-001) | First reconcile actual Studio/SDK state. Define a read-only evidence/workspace integration with explicit authorization, privacy and no fictitious PASS status; prototype one accepted evidence record |
| quantum.sister.now | P1 · RESUME PLANNING | Repo README identifies site; deployment status and actual page content unverified during registration | [quantum repo](https://github.com/thinkthoughts/quantum), [site](https://quantum.sister.now) | Inventory existing Lean-QEC, Stim and quantum research artifacts, check current deployed state, then define a first local workspace separating conventions, mathematical proofs, execution records and physical observations |
| Velvet | P1 · AWAITING ACCEPTANCE | 001A developer result 2026-12-22: PARTIAL, 32 of 33 registered checks passed. All four selected contracts passed. Control C16 failed: a proved partial-correctness contract and the executed program disagree, reproduced in core Lean without Velvet. No independent acceptance recorded | [rlt-velvet-001a](https://github.com/thinkthoughts/velvet/tree/rlt-velvet-001a/research/rlt-velvet-001a) · candidate `b7ce308a0f67`, evidence `ff041652e647`, upstream pin `ce0dc5c4082d` | Independent replay on a separate machine or session, and a ruling on C16; 001B stays unauthorized |
| Veil | P2 · READY | Roadmap only; no developer or acceptance run | [rlt-veil-001a](https://github.com/thinkthoughts/veil/blob/rlt-veil-001a/plans/RLT-VEIL-001.md) · `090ce6cca1d9` | After Velvet gate: register and execute 001A |
| CSLib | P2 · READY (resource gated) | Roadmap only; no developer or acceptance run | [rlt-cslib-001a](https://github.com/thinkthoughts/cslib/blob/rlt-cslib-001a/plans/RLT-CSLIB-001.md) · `bb691f397197` | Scout compatibility; approve budget before narrow build |
| Other external candidates | P3 · QUEUED | allpapers-lean, operator-transformer, causalwm, MCIFT and other candidate forks have distinct scope; no new work authorized by this register | [allpapers-lean](https://github.com/thinkthoughts/allpapers-lean), [operator-transformer](https://github.com/thinkthoughts/operator-transformer), [causalwm](https://github.com/thinkthoughts/causalwm), [MCIFT](https://github.com/thinkthoughts/MCIFT) | Preserve candidate links; resume only after current gates and application priorities are reviewed |
| Existing pilots / outreach | P2/P3 · follow-up | Public projects include Euler, floating-point/PDE, Kalman filtering, Marqov and other Lean audits; check current project records, not this summary, for acceptance | [RLT-FRO](https://rlt-fro.now), [formalize.now](https://formalize.now), [focused-research.now](https://focused-research.now) | Maintain project-specific upstream correspondence and publication/replay gates. No external feedback response is assumed |

## Queue for the current Claude reset

1. **DEVELOPER RUN DONE, AWAITING ACCEPTANCE (2026-12-22):** Velvet 001A bounded baseline and contract correspondence, reported as PARTIAL. Next for Velvet: independent replay and a ruling on C16. Review the outstanding P0 gates below before starting Veil or CSLib.
2. **Parallel independent acceptance when practical:** RLT-RV corrected candidate and Refuto 001A, followed by SDK/backend and Readable-Law evidence reconciliation. Use a separate clean acceptance checkout and machine/session; coordinate resource availability. Candidate author cannot certify independent replay merely by rerunning their own harness.
3. **Next developer window:** prioritize Sister/Studio read-only integration and a quantum workspace roadmap; decide between those and new Veil/CSLib development based on outstanding P0 gates. Veil and CSLib roadmaps are ready but do not launch all three builds together.
4. Review all older pilots at the weekly review, elevate findings that block RLT adoption, and leave other good ideas in the queue. Do not extend the external candidate list merely to keep an agent busy.

## Reset / handoff rule

At any reset, open this register **and the active project's plan**. Record the current exact branch/commit, stage, last completed evidence, uncompleted acceptance requirement, blockers and next command/action. Use this ordering:

- A running process or pending replay: preserve logs, record identity and avoid duplicate execution.
- A P0 blocker that can be resolved safely: address it first.
- A P0 independent acceptance waiting on someone else: do not claim it or duplicate their task; select one P1 task that uses the available agent.
- A P1 implementation with a registered stop line: finish the smallest deliverable before starting a new P2 candidate.
- When pausing: commit scoped work and evidence, document what was and was not run, state next gate, and update the register. No automatic promotion or merge.

## Status and evidence vocabulary

- PROPOSED / READY: roadmap only; no experimental verdict.
- REGISTERED: inputs, expected outputs and bounded controls identified.
- RUNNING: execution started; no verdict until evidence recorded.
- DEVELOPER PASS / FAIL: project's registered developer-run result, with exact pin and seal.
- AWAITING ACCEPTANCE: frozen candidate needs independent replay or review.
- ACCEPTED (scope-qualified): independent run plus review against registered criteria complete; retain limitations.
- BLOCKED / HOLD: name prerequisite or decision; do not hide unfinished work.
- At check level use PASS, FAIL, UNSUPPORTED, TIMEOUT, INCONCLUSIVE, BLOCKED; report coverage and independent replay separately.

## Maintenance

At every gate transition update this file in the current branch, link specific report/evidence, include date and exact accepted pin, and keep proposed vs verified claims distinguishable. Weekly review: reconcile register against actual repository state and active tasks, review overdue gates, and adjust priorities explicitly. Preserve history in Git; do not erase failures or overwrite earlier registered evidence. Any change to this draft's ordering is a planning decision, not a verification result. Private work is excluded from this public register and should be tracked in a separate private workspace.
