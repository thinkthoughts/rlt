# RLT development priority register

As of 2026-12-22 · Revision 8 · **Draft for Dan's review.** This is the high-level coordination register, not a verification certificate. Project-level pinned specifications, run evidence, manifests and acceptance decisions remain authoritative. Statuses below are either confirmed intake facts or last-reported milestones; reconfirm candidate/evidence heads before executing. No private collaborator details or non-public evidence are published here. Track restricted work separately.

## What we are optimizing

Advance three connected capabilities: finite relationship verification in RLT, independent reproducible evidence in RLT-RV/SDK, and our own usable Studio/Sister applications. External projects are bounded research pilots supplying reusable controls and capabilities. New forks do not supersede open acceptance requirements. Keep one substantial developer task active at a time per agent/context; one independent acceptance task as resource permits. Do not start competing heavy builds on the same VPS.

## Workstreams and current gates

Priority classes: **P0** closure of existing critical gates; **P1** next substantive development; **P2** prepared research queue; **P3** hold/watch. Labels describe the next action, not the scientific value of the work. No hidden promotion from developer pass to independent acceptance.

| Project | Priority / state | Latest milestone or evidence state | Source / pin | Next action / gate |
|---|---|---|---|---|
| RLT kernel | P0 · maintenance / foundation | `scripts/verify.sh` replayed 2026-12-22 at the pin with all pinned sources: every stage holds, 0 unexpected, failed or skipped. It ran in two segments, because the first reached a two-hour job limit during the Lean stage; the second used the script's own lines for setup and for everything from "Lean replay" on, and ended `RESULT all checks hold`. Tests: 414 passed, 0 failed (Rust 1.97.0, Lean 4.34.0-rc2). Commitment inventory: 20 inference rules, three pinned axiom sets, all file digests as registered | [rlt](https://github.com/thinkthoughts/rlt/tree/main) · `6514e29a59e2805b7feded176763318afe05b1d5` | Keep kernel small; register any proposed extension and separate finite/classical commitments |
| RLT-RV | P0 · ACCEPTED (scope-qualified), candidate `59a69fb` | SDK-004C Correction 001 accepted 2026-12-20: 28/28 stages, 46/46 procedure controls, 158 sealed files. The archive is held outside the repository, so this reconciliation read the record and left its bytes unchecked | [acceptance record](https://github.com/thinkthoughts/rlt-rv/blob/rlt-sdk-004c-semantic/docs/RLT-SDK-004C-INDEPENDENT-ACCEPTANCE.md) · candidate `59a69fb58921a924491b4fefa4c448f4a4f4c8ed`, developer evidence `f18b116` | Main promotion and SDK-004D are separate decisions for Dan. Open requirement: RV-DEV-013, below |
| RLT SDK / replay backends | P0 · O1 and O2 ACCEPTED (scope-qualified); O3 AWAITING INDEPENDENT ACCEPTANCE; O4 and SDK-004D on HOLD | O3 developer result 2026-12-22: DEVIATION, 47 of 50 registered checks as registered. U01, V05 and Q03 deviate and stand. Main finding: at very low fuel OxiLean reports `rejected` for valid proofs that only met a resource limit; at the default fuel, used for O1 and O2, it verifies them. Velvet C16 is recorded as an execution contradiction with both kernels at PASS. Accepted O1/O2 evidence, adapters and specification v1.0.0 are unchanged | [O1](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-integration/docs/RLT-OXI-001-O1-ACCEPTANCE.md), [O2](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-integration/docs/RLT-OXI-001-O2-ACCEPTANCE.md), [O3 evidence](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-o3/docs/RLT-OXI-001-O3-EVIDENCE.md) · O3 registration `0926e4f8c13d`, candidate `6ade33b8d33a`, evidence `018f2148b21c` | Independent VPS run of the O3 procedure with the executables accepted under O1, then a ruling on the three deviations. The fuel finding is registered separately as F1, next row. O4 unauthorized |
| OXI-001-F1 · verdict propagation | P0 · INVESTIGATED — AWAITING INDEPENDENT ACCEPTANCE; no correction proposed | Separate investigation of the O3 fuel finding, 2026-12-22. The smallest case has two records, `Eq` and `Quot`. When `Eq` runs out of fuel it is correctly unsupported. `Quot` needs `Eq` but does not name it, so OxiLean's dependency check misses the link and reports `Quot` as rejected; everything that names `Quot` inherits the rejection. At default fuel, 23 exports show no case. Five correction criteria, seven negative controls and five deliberately wrong rules were registered before measurement; the current build fails K1–K3 as expected. O3's registration and three deviations are unchanged | [root cause](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-f1/docs/RLT-OXI-001-F1-ROOT-CAUSE.md), [criteria](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-f1/docs/RLT-OXI-001-F1-CRITERIA.md) · registration `426595c6afe7`, candidate `bbe3894b4a43`, head `f84821441724` | Dan runs the [two-minute procedure](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-f1/docs/RLT-OXI-001-F1-ACCEPTANCE-PROCEDURE.md) after O3; it reads the O3 output. Then rule on the criteria |
| OXI-001-F1-C1 · native correction | P0 · REGISTERED — BLOCKED until O3 and F1 are independently accepted | Dan chose OxiLean's replayer for a correction, 2026-12-22. The rule, eight further criteria and six mutants are registered; no source is changed and nothing is built. A baseline on the unmodified build shows that one natural-looking fix would turn a verified result into a rejection, so that variant is refused in advance | [registration](https://github.com/thinkthoughts/rlt-rv/blob/rlt-oxi-001-f1-c1/docs/RLT-OXI-001-F1-C1-REGISTRATION.md) `7f6f5b6`, head `41a30114ede4` | Acceptance of O3 and F1, then Dan's approval to implement. The accepted executable stays the accepted backend |
| Refuto / Corrigenda / Errata | P0 · 001A required baseline ACCEPTED (scope-qualified) | Accepted 2026-12-22 after independent VPS replay: 100/100 required checks, 12/12 certificates. Rechecked the same day: all three sealed directories verify. Open: F-007 and the F-001 message check, both in our own harness | [addendum 001](https://github.com/thinkthoughts/Refuto/blob/rlt-refuto-001a/research/rlt-refuto-001/001a-addendum-001/ADDENDUM.md) · candidate `3155a19dd4044eac5e9605ab1c60b52a3ff4115b`; [Corrigenda](https://github.com/thinkthoughts/Corrigenda/tree/rlt-refuto-001a); [Errata](https://github.com/thinkthoughts/Errata/tree/rlt-refuto-001a) | 001B awaits separate approval. Register the proof-survival gate first; unpublished planted mode/helpers and Mathlib budget remain blockers |
| Readable-Law / InfinityTwo | P0 · RLT-RL-001A and RLT-RL-001B–D2 ACCEPTED (scope-qualified) | Reconciled 2026-12-22: the 12-stage entry is RLT-RL-001BD-ACCEPTANCE at `e6cea62`, whose README also lists the five refused tampering attempts. Independent VPS run published 2026-12-22: 12/12 stages, 4,727 records accepted by each of three engine configurations. Rechecked: archive digest matches the receipt, 36 sealed files verify, candidate files unchanged. RLT-RL-001A (accepted 2026-12-21, 14/14 stages) was rechecked the same day | [001B–D2 record](https://github.com/thinkthoughts/InfinityTwo/tree/rlt-rl-001-publication/RLT-RL-001BD-ACCEPTANCE/publication/2026-12-22) · candidate `e6cea62a198a6f485364864ce99bd822a8c86321`, publication `19f30a24434d`; [001A record](https://github.com/thinkthoughts/InfinityTwo/tree/rlt-rl-001a-publication/RLT-RL-001A/publication/2026-12-21) · candidate `74376ec1a459808162b7cea9d1899d0ca6efb852` | 001E (finite-model axiom set) is proposed only. Keep finite checks separate from classical equation correspondence; the general foundational question stays open |
| sister.now · phase 1 | P1 · DEPLOYED AND CHECKED 2026-12-22 | Dan deployed `976a951` on the server; the tool reported six matching files, five security headers and quantum.sister.now identical. Checked again over the public internet: files byte-identical, headers on every file, the evidence record complete on desktop and mobile, workspace functions working, all three source links open to a signed-out visitor. Chrome only; the mobile view is emulated | [deployment record](https://github.com/thinkthoughts/sister/blob/main/docs/deployments/2026-12-22/README.md) · deployed `976a9510f668eb8cd97a475b3ee348571f19a986`, record at `7fa57ee5630e`; rollback target `8bba67fe1be6397865a2a68107af2fdeaee4e243`, kept on the server | Rebuild the record if this register changes the acceptance it cites |
| sister.now / RLT Studio · phase 2 | P1 · REGISTRATION PROPOSED — awaiting Dan's review; nothing implemented | A draft written on sister.now is downloaded as a file and opened in local Studio as an unfinished registration. It carries no verdict, and importing runs nothing. 29 controls proposed. Finding: Studio's original acceptance procedure cannot pass on today's Studio, because its stage S07 requires the December 16 SDK byte for byte; a re-based procedure comes first (P2-0) | [registration](https://github.com/thinkthoughts/sister/blob/sister-p2-draft-handoff/docs/SISTER-P2-REGISTRATION.md) `05d14793d959`; [roadmap](SISTER-STUDIO-INTEGRATION-ROADMAP.md) | Dan reviews the registration and its four decisions. Phases 3–4 need their own approval; hosted Studio is on hold |
| quantum.sister.now | P1 · RESUME PLANNING | Repo README identifies site; deployment status and actual page content unverified during registration | [quantum repo](https://github.com/thinkthoughts/quantum), [site](https://quantum.sister.now) | Inventory existing Lean-QEC, Stim and quantum research artifacts, check current deployed state, then define a first local workspace separating conventions, mathematical proofs, execution records and physical observations |
| Velvet | P1 · PARTIAL — AWAITING INDEPENDENT ACCEPTANCE | 001A developer result 2026-12-22: 32 of 33 registered checks passed and control C16 is recorded as FAIL. All four selected contracts passed. C16: a proved partial-correctness contract and the executed program disagree, reproduced in core Lean without Velvet; the compiler behavior is publicly documented in the open issue [lean4#16887](https://github.com/leanprover/lean4/issues/16887) | [rlt-velvet-001a](https://github.com/thinkthoughts/velvet/tree/rlt-velvet-001a/research/rlt-velvet-001a) · candidate `b7ce308a0f67`, sealed evidence `ff041652e647`, upstream pin `ce0dc5c4082d` | Independent replay on a separate machine or session. Dan ruled on 2026-12-22 that PARTIAL and the C16 FAIL stand; 001B is unauthorized |
| Veil | P2 · HOLD (Dan, 2026-12-22); roadmap ready | Roadmap only; no developer or acceptance run | [rlt-veil-001a](https://github.com/thinkthoughts/veil/blob/rlt-veil-001a/plans/RLT-VEIL-001.md) · `090ce6cca1d9` | After Velvet gate: register and execute 001A |
| CSLib | P2 · HOLD (Dan, 2026-12-22); roadmap ready, resource gated | Roadmap only; no developer or acceptance run | [rlt-cslib-001a](https://github.com/thinkthoughts/cslib/blob/rlt-cslib-001a/plans/RLT-CSLIB-001.md) · `bb691f397197` | Scout compatibility; approve budget before narrow build |
| Other external candidates | P3 · QUEUED | allpapers-lean, operator-transformer, causalwm, MCIFT and other candidate forks have distinct scope; no new work authorized by this register | [allpapers-lean](https://github.com/thinkthoughts/allpapers-lean), [operator-transformer](https://github.com/thinkthoughts/operator-transformer), [causalwm](https://github.com/thinkthoughts/causalwm), [MCIFT](https://github.com/thinkthoughts/MCIFT) | Preserve candidate links; resume only after current gates and application priorities are reviewed |
| Existing pilots / outreach | P2/P3 · follow-up | Public projects include Euler, floating-point/PDE, Kalman filtering, Marqov and other Lean audits; check current project records, not this summary, for acceptance | [RLT-FRO](https://rlt-fro.now), [formalize.now](https://formalize.now), [focused-research.now](https://focused-research.now) | Maintain project-specific upstream correspondence and publication/replay gates. No external feedback response is assumed |

## Queue for the current Claude reset

1. **P0 state, 2026-12-22.** Accepted: RLT-RV `59a69fb`, OXI O1 and O2, Refuto 001A, RLT-RL-001A and RLT-RL-001B–D2. Kernel `verify.sh` replay complete. Open: OXI O3 and F1 at their independent acceptance gates.
2. **Independent acceptance waiting:** OXI O3 first, then F1 (which reads O3's output), then Velvet 001A, each on a separate machine or session. The candidate's author cannot certify independent replay by rerunning their own harness.
3. **Next developer window:** Sister phase 1 is deployed; phase 2 waits for review of its registration, and a quantum workspace roadmap follows; decide between those and new Veil/CSLib development based on outstanding P0 gates. Veil and CSLib roadmaps are ready but do not launch all three builds together.
4. Review all older pilots at the weekly review, elevate findings that block RLT adoption, and leave other good ideas in the queue. Do not extend the external candidate list merely to keep an agent busy.

## RLT-RV integration requirements raised by pilots

Requirements enter here first. The canonical queue is [RLT-RV BACKLOG.md](https://github.com/thinkthoughts/rlt-rv/blob/main/BACKLOG.md); an entry there assigns the ID. Registering a requirement authorizes no implementation.

**RV-DEV-013 (registered in the RLT-RV backlog at `5271076`) · Contract and compiled-execution correspondence · High · Intake 2026-12-22**

*Source:* Velvet 001A, control C16 and finding F1. A contract proved with standard axioms says any returned value is 12345; the compiled program returns 0. The logical value of the program is `none`, because its loop never ends.

*Requirement:* when a claim pairs a proof with an execution, RLT-RV shall

1. record the proof verdict and the execution observation separately, and let neither one replace the other;
2. record whether the contract is partial, total or unstated;
3. require separate termination evidence before an execution supports a partial or unstated contract, and withhold PASS for the correspondence until that evidence is present;
4. report a correspondence FAIL when an execution contradicts an accepted theorem, keeping both artifacts and the original proof verdict;
5. list axioms that trust compiled code, such as those added by `native_decide`, apart from the standard Lean axioms.

*Acceptance fixtures,* from the sealed Velvet evidence at `ff041652e647`:

| Fixture | Proof | Execution | Required correspondence |
|---|---|---|---|
| `D1_velvet.lean`, `unused` | accepted, partial | returns 0 | FAIL |
| `D2_plain_lean.lean` | accepted: equals `none` | returns 0 | FAIL |
| `D1_velvet.lean`, `used` | accepted, partial | TIMEOUT at 20 s | no PASS |
| S3 `countState` | accepted, total | agrees on 391 cases | PASS for those cases only |

*First exercise:* OXI O3 controls E01–E07, as a study-local record; RLT-RV itself is unchanged.

*Scope:* this is a requirement on RLT-RV's evidence rules. Lean's compiler and Velvet stay as they are.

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
