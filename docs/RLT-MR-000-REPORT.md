# RLT-MR-000 — Millennium Research: comparative research selection

**Status.** Research selection report, 2026-12-25 (America/Denver), for Dan's review. Documentation only, on branch `rlt-mr-000`, from `main` at `6514e29`. **Stops at the research selection gate.** RLT-MR-001 is unregistered and unauthorized.

**Method.** Source and documentation review of four public repositories, within a 30-minute limit. Lean builds, upstream tests, solvers, paid APIs and upstream changes were left out. One read-only script counted node kinds in kscert's stored JSON certificates (§1.4); it replays nothing.

**Reviewer.** Claude (Opus 5.6), one session, directed by Dan. Scores are one reviewer's judgment. This is a developer assessment and carries no independent acceptance.

**Labels.** *Documented*: the authors say it. *Observed*: read directly in a pinned file. *Suspected*: an inference that still needs a check.

## 0. Result

| Rank | Repository | Leading proposal | Score | Decision proposed |
|---|---|---|---|---|
| **1** | kscert | Checkable certificates for Kochen–Specker graphs over **complex** three-dimensional space | **4.40** | Primary |
| **2** | leanscreen | Rejections that carry a kernel-checked reason | **3.50** | Secondary |
| 3 | Pilus | One theorem showing that `n < m` and `n ≤ m` give the same answer | 3.20 | Defer |
| 4 | Tesserarius | Replay of the 1002 proof by separately written kernels | 3.05 | Defer; blocked |

Three outside developments change the picture given by the upstream READMEs:

1. **The real lower bound has moved to 25.** Li and Ganesh ([arXiv:2611.35799](https://arxiv.org/abs/2611.35799), [KS24](https://github.com/BrianLi009/KS24) `88c9702`, 2026-11-26) report every KS set in ℝ³ has at least 25 vectors. Completing kscert's planned composed bound of 24 has therefore lost most of its headline value.
2. **The formal-conjectures statement of problem 486 is repaired.** At `685248b` it carries both guards that Pilus asked for and links formal proofs of the negative answer. The repair predates 2026-12-08, the edge of the history fetched. Pilus's README still describes the old text.
3. **Problem 1002 was marked solved in formal-conjectures on 2026-12-25** (`4d8b285`), with a link to a registered formal proof.

## 1. Source inventory (A1)

| Repository | Commit read | Date | License | RLT fork HEAD |
|---|---|---|---|---|
| [leanscreen](https://github.com/ibrahimmian36/leanscreen) | `99c0ace88a6e21cb7da4c90d2b3a6b4b37a9ee9b` | 2026-08-19 | FSL-1.1-Apache-2.0 | same |
| [Pilus](https://github.com/ibrahimmian36/Pilus) | `e62945652c0a9e991f01e588d6a4025d24c47e8f` | 2026-08-21 | Apache-2.0 | same |
| [Tesserarius](https://github.com/ibrahimmian36/Tesserarius) | `6ddbfa77129be055e6817c7ffe58ff0666dc3021` | 2026-08-02 | Apache-2.0 | same |
| [kscert](https://github.com/shayaansiddique06/kscert) | `dc7f772ca0b15fa9bdf7a2109fa9cc1d7d0990dc` | 2026-07-24 | Apache-2.0 | same |

Upstream issues and pull requests were outside this session's access and remain unread.

### 1.1 leanscreen

- **Claims.** A screen for informal and Lean 4 statement pairs that may only reject. `passed_screening` means "no defect found by this harness" (`README.md`).
- **Architecture.** Text-level vacuity checks and lints (`quality.py`, `lints.py`); optional Lean elaboration; two LLM judges under strict consensus; an LLM counterexample probe (`falsify.py`).
- **Verification.** Unit tests on three platforms and three Python versions. Calibration against 886 human verdicts (`score.py`).
- **Documented limitations.** Rejected pairs passed the judges 17.0% of the time for theorems and 35.6% for definitions. Correlated judge errors remain possible. The calibration data is unpublished, and the current default for judge A postdates the calibration. On one PutnamBench sample the probe was wrong 4 times out of 5 (`server.py`, `_NOT_CERTIFICATION`).
- **Observed.** The `counterexample` tier is ranked strongest and is set from the model's JSON reply (`falsify.py`, `score.py`). That path contains no Lean check of the counterexample.
- **Suspected.** Text-level checks may change verdict under rewrites that preserve meaning. Untested here.
- **Open.** Measured error rates for the deterministic tier on a public labelled corpus.

### 1.2 Pilus

- **Claims.** Independent replay of Wang's negative answer to Erdős 486 at `61325b1`: 492 theorems, three standard axioms, seven layers including a from-source build. The authors' own theorem shows that dropping the activation threshold makes the assertion false. The mathematics of the main result is credited to Wang.
- **Verification.** Axiom sweep, comment-aware token scan, `lean4checker`, exact-arithmetic probe, known-density checks, weekly CI.
- **Documented limitations.** The Behrend argument that reconciles strict and inclusive activation is unformalized (report §3 layer 5, §4). `AxiomSweep.lean` lacks a zero-theorem guard. Replays that share the reference kernel miss a known class of kernel bugs.
- **Observed.** `README.md` says of the from-source script both "Executed 2026-08-02" and "We have not run it"; the logs and report support the first. The README's account of formal-conjectures is out of date (§0).
- **Open.** The convention question above. How much delay in activation would restore a density is a further question raised by this review.

### 1.3 Tesserarius

- **Claims.** Independent replay of Wang's Lean proof for Erdős 1002 at the same commit: 7,948 theorems, three standard axioms, and a compiled bridge to the formal-conjectures statement.
- **Verification.** As Pilus, with two pods, matching file digests, and exact sampling up to n = 10^1000.
- **Documented limitations.** `lean4lean` was attempted and skipped, so there is "one external checker, not two". The executed pod script was not archived. The sweep lacks a zero-theorem guard. The authors have since begun collaborating with Kwon and date that disclosure.
- **Observed.** Source counts are given as 250, 290 and 291 in different places; they may count different things.
- **Open.** The rate of convergence, which the report calls a natural follow-up question.

### 1.4 kscert

- **Claims.** Exact certificates that 180 distinct graphs (291 source lines, orders 10 to 13) have no realization in ℝ³ with distinct rays. A Lean theorem, `check_sound`, proves the checker sound; each graph has a closed kernel theorem. Paper: [arXiv:2607.26413](https://arxiv.org/abs/2607.26413).
- **Verification.** A Python replay and a Lean checker, mutation tests, an axiom gate, transcription checks in CI.
- **Documented limitations.** Two order-23 graphs remain in `unresolved.json`. The combinatorial half is unverified, so no end-to-end bound follows. Containment of the other 42 candidates still needs certification.
- **Observed.** The two unresolved graphs have 47 edges each and differ in one swap: {5-16, 6-19} against {5-19, 6-16}. `README.md` still says 284 certificates and 82 mutations, while its table says 291 and the history says 115. `SCHEMA.md` omits the `positiv` node, which six stored nodes use. `ARCHITECTURE.md` says in one place that `check_sound` is proved and in another that it is yet to be stated.
- **Observed count.** 165 of the 180 certificates use a sum-of-squares or positivity step; 15 use neither (1 at order 11, 14 at order 12). The certificates lean heavily on real numbers.
- **Observed scope.** Everything is stated over ℝ³. The files reviewed contain no complex extension.
- **Open.** The complex case, developed in §3.1.

## 2. Novelty assessment (A2)

| | kscert | leanscreen | Pilus | Tesserarius |
|---|---|---|---|---|
| **Authors have established** | Real non-embeddability of 180 graphs, in the kernel | A reject-only screen with stated error rates | Replay of 486; the threshold is necessary | Replay of 1002; statement bridge |
| **RLT holds already** | Certificate checking with soundness and completeness kept apart ([QEC-002a](RLT-QEC-002a.md), [002b](RLT-QEC-002b.md)) | Refuto 001A and 001B1 accepted; blinded auditor calibration (RLT-AC) registered | Convention and source correspondence practice; finite checks (RLT-RL) | OxiLean and Nanoda comparison, O1 and O2 accepted |
| **New in combination** | Checkable evidence for the complex case | A rejection whose reason is itself a checked proof | A proof that a convention choice is harmless | A second and third kernel implementation |
| **Value if no defect is found** | High: the certificates and examples are the result | Moderate: a certified subset and its measured size | Moderate: the theorem stands alone | Low to moderate: added assurance only |
| **Duplication risk** | Moderate: KS24 authors are active, over ℝ so far | High: Refuto, RLT-AC and other faithfulness tools | Moderate: linked proofs may cover part of it | High: several replays exist, plus our own O2 method |
| **Licensing** | Apache-2.0. KS24 shows no project license; the `bwesterb/ks` and `PhysicsCheck_log` roots show none either. Cite and regenerate; ask before copying | FSL permits non-commercial research; a competing commercial use is excluded. Have terms checked before any SDK integration | Apache-2.0; audited source now MIT at its head | As Pilus |
| **Dependencies** | Exact arithmetic; new checker | A Lean environment; labelled data | Behrend's theorem in Lean | RV-DEV-017 and 018; a large machine |

License remarks record what the files say and are no legal advice.

**Two kscert ideas were considered and set aside.** Finishing the 42 containments is already the authors' Phase 2. Certifying the two order-23 graphs is their scheduled work, and KS24's larger library may already cover them.

## 3. Research proposals (A3)

### 3.1 kscert — RLT-MR-001 (proposed): certificates over ℂ³

**Why it matters.** Quantum mechanics uses complex vectors. Li, Bright and Ganesh state that 24 holds for complex vectors too ([arXiv:2306.13319](https://arxiv.org/abs/2306.13319), §1.4 and §8.2). As far as this review could read, that step rests on Z3, and the paper describes no certificate for it. KS24 and kscert both cover ℝ³ only.

**Hypothesis.** The real obstruction graphs split into two classes, each with small exact evidence: graphs with no realization in ℂ³, shown by a polynomial certificate, and graphs that gain a realization in ℂ³, shown by explicit vectors.

**Why the answer is open.** Real obstructions can fail over ℂ. The Möbius–Kantor configuration exists over the complex numbers and has no real form ([MathWorld](https://mathworld.wolfram.com/Moebius-KantorConfiguration.html)). Reading points as vectors and lines as their normals gives a 16-vertex, 24-edge graph with a realization in ℂ³ and none in ℝ³. This is a hand argument, to be registered and checked first. It uses kscert's convention, in which extra orthogonal pairs are allowed; the 20-ray example of [arXiv:2609.20205](https://arxiv.org/abs/2609.20205) uses a stricter one.

**Novelty.** The searches found no published certificate for the complex step and no classification of these obstruction graphs over ℂ. The search was brief; a fuller literature check is gate G0.

**Objectives.**
1. State realization in ℂ³ with the Hermitian inner product, and prove that a real realization is a complex one.
2. Settle the two order-10 graphs, each by certificate or by vectors.
3. Extend to the 17 minimal graphs up to order 12, then the 7 order-13 graphs that cover 42 of the 44 final candidates.
4. State exactly what would remain before a certified complex bound: the SAT enumeration, and the validity of its reductions over ℂ.

**A trap to register.** The paper's remark that complex ideal methods are insufficient concerns complex solutions of the *real* equations. Hermitian realization is a different problem and uses real and imaginary parts.

**Evidence.** For "none": an exact polynomial identity over ℚ, checked by a small program that shares no code with the generator, with a Lean soundness theorem as a later stage. For "exists": vectors over a named number field, with every edge and every pair of rays checked exactly.

**Controls.** *Positive:* the Möbius–Kantor graph is accepted over ℂ. *Negative:* the Heawood graph (Fano plane, 14 vertices) is refused over both fields; altered coefficients, a dropped edge, a repeated ray and a bilinear product in place of the Hermitian one are each refused.

**Feasibility and resources (estimates, unmeasured).** Order 10: 1 to 2 developer sessions, under 2 GB of memory and disk. Orders 11 to 13: uncertain, since real variables roughly double. Proposed cap: 8 CPU-hours for the first stage. No Mathlib build before the Lean stage.

**Stop when** either order-10 graph resists 4 CPU-hours; a prior complex certificate appears at G0; the Möbius–Kantor control fails; or the first stage reaches its cap. A timeout is recorded as unresolved, never as a result.

**Upstream contribution.** Complex certificates in a separately versioned schema, plus the three documentation corrections in §1.4. **Value to RLT.** A second accepted-style certificate project in quantum foundations, a natural companion to QEC-002 in the proof lane, and a clear example of a convention (ℝ or ℂ) deciding a claim.

### 3.2 leanscreen — RLT-MR-002 (proposed): rejections with a checked reason

**Hypothesis.** A useful share of rejections can carry a Lean proof of the stated defect, and a checked tier removes the wrong counterexamples that the authors report.

**Novelty.** Narrow. Refuto already tests misformalization with Lean. The addition is a verdict format that separates "proved defective", "text pattern matched" and "model asserted", with measured coverage.

**Objectives.** (1) For each deterministic reason, name the theorem that would justify it, or record that none exists, as for `placeholder-name`. (2) Require a checked proof of the negation for the counterexample tier. (3) Measure whether verdicts survive renaming, binder reordering and equivalent rewriting.

**Evidence.** Proof files with axiom lists; public labelled pairs; per-reason counts with intervals. **Controls.** *Positive:* known vacuous statements. *Negative:* the authors' recorded false-positive shapes, such as a constant-function statement, must pass; a wrong counterexample must be refused.

**Resources (estimate).** 2 to 3 sessions, one existing Mathlib environment, no model calls: counterexamples are fixtures. **Stop when** fewer than a quarter of reasons admit a proof, or Refuto already supplies the format. **Upstream contribution.** An optional check of probe results before they reach the strongest tier. **Value to RLT.** Concrete fixtures for Studio's separate proof and correspondence verdicts. A proved defect shows that a statement is false or empty; faithfulness to the source stays a separate review.

### 3.3 Pilus — RLT-MR-003 (deferred): the activation convention is harmless

**Hypothesis.** For every congruence system, the strict (`n < m`) and inclusive (`n ≤ m`) survivor sets either both have a logarithmic density, with the same value, or both lack one.

**Argument.** Integers on which they differ form a set where none divides another; Behrend's theorem gives such sets logarithmic density zero. Wang's paper makes this argument, and Pilus records that it is unformalized. **Novelty:** the formalization, in formal-conjectures' own definitions. A recent Lean proof on primitive sets, reported in [arXiv:2605.00301](https://arxiv.org/abs/2605.00301), may supply the hard step.

**Evidence.** A Lean theorem with standard axioms and a bridge to the current statement. **Controls.** *Positive:* one system where the two sets differ and the densities agree. *Negative:* the no-threshold variant, which Pilus proved false, must stay outside the theorem.

**Resources (estimate).** 2 to 4 sessions if Behrend's theorem is reusable; several weeks otherwise. **Stop when** no reusable proof is found in one session, or a linked proof already includes the result. **Upstream contribution.** The theorem, a README refresh. **Value to RLT.** A model example of proving a convention choice harmless. **Larger open question:** does requiring `m > n^K` for some K > 1 restore a density? High novelty, unknown feasibility; recorded only.

### 3.4 Tesserarius — RLT-MR-004 (deferred, blocked): replay by separate kernels

**Hypothesis.** The final 1002 theorem and its full dependency closure are accepted by OxiLean and Nanoda, with one statement identity across all three.

**Novelty.** Low as method, since O2 established it; new for a development of about 146,000 lines and useful for the kernel-bug class that the authors describe. **Objectives.** Export the closure of `erdos1002_official`, count what it needs, and replay it. **Evidence.** Export digest, outcomes per declaration, axiom identities. **Controls.** *Positive:* a small accepted export. *Negative:* an altered declaration and a counterfeit axiom are refused.

**Resources.** Heavy. The authors report 90 minutes on a 16 GB laptop for the build with cached Mathlib; export size and replay memory are unknown. **Blocked by** RV-DEV-017 and RV-DEV-018: closure through literals is unassessed, and Lean 4.27.0 is absent from the RV-DEV-018 version table. **Stop when** the export exceeds an approved disk budget or either backend reports an unsupported feature. **Upstream contribution.** A second external checker. **Value to RLT.** A large stress test for the SDK, once its P0 corrections are accepted.

## 4. Comparative scoring (A4)

| Criterion | Weight | kscert | leanscreen | Pilus | Tesserarius |
|---|---|---|---|---|---|
| RLT strategic relevance | 30% | 5 | 4 | 3 | 4 |
| Research novelty | 25% | 4 | 2 | 3 | 2 |
| Independently verifiable evidence | 20% | 5 | 4 | 4 | 4 |
| Value to upstream authors | 15% | 4 | 4 | 3 | 3 |
| Resource efficiency | 10% | 3 | 4 | 3 | 1 |
| **Weighted total** | | **4.40** | **3.50** | **3.20** | **3.05** |
| Range under the uncertainties below | | 3.40–4.65 | 2.50–3.95 | 2.20–4.00 | 2.05–3.55 |

**Reasons and sources**

- **kscert.** *Relevance 5:* finite exact certificates and a quantum subject, matching QEC-002 and the quantum roadmap's proof lane. *Novelty 4:* the complex claim exists (2306.13319 §8.2), its certificates appear to be missing. *Evidence 5:* identities and vectors are checked by exact arithmetic. *Upstream 4:* extends their format to the case their paper leaves out. *Resources 3:* order 10 looks small, order 13 is uncertain.
- **leanscreen.** *Relevance 4:* serves Studio 003 and RV-DEV-011. *Novelty 2:* overlaps Refuto and RLT-AC. *Evidence 4:* proofs are decisive; coverage depends on the corpus. *Upstream 4:* addresses the 4-in-5 probe error stated in `server.py`. *Resources 4:* no model calls.
- **Pilus.** *Relevance 3:* convention correspondence, away from current priorities. *Novelty 3:* known argument, no formalization found. *Evidence 4:* one kernel theorem. *Upstream 3:* closes a gap listed in their §4, after the main statement was repaired. *Resources 3:* depends on Behrend.
- **Tesserarius.** *Relevance 4:* direct use of the backends. *Novelty 2:* repeats O2's method. *Evidence 4:* two further implementations. *Upstream 3:* answers their "one external checker" note; the problem now has another linked proof. *Resources 1:* large and blocked.

**How firm is the order?** First place holds on the central scores and with equal weights (4.2, 3.6, 3.2, 2.8). The ranges overlap, so it is a judgment, and a prior complex certificate would remove most of kscert's novelty. Second and third are close: one point less relevance for leanscreen gives a tie at 3.20.

**Unresolved uncertainties**

| | Uncertainty | Would change |
|---|---|---|
| U1 | Whether a complex certificate exists unpublished or was missed | kscert novelty |
| U2 | Whether any graph of order 10 to 13 is realizable in ℂ³ | the form of the result; either answer counts |
| U3 | Certificate size once variables double | kscert resources |
| U4 | Refuto's exact overlap with checked rejection reasons | leanscreen novelty |
| U5 | Whether the proofs now linked for 486 already treat inclusive activation | Pilus novelty |
| U6 | Export size and memory for 1002 | Tesserarius resources |
| U7 | Paper details read through an automated page summary, 2306.13319 §8.2 above all | confirm in the PDF at G0 |

## 5. Recommendation (A5)

- **Primary: kscert, RLT-MR-001**, limited at first to the Möbius–Kantor control and the two order-10 graphs.
- **Secondary: leanscreen, RLT-MR-002**, after a one-session comparison with Refuto.
- **Defer: Pilus** until U5 is answered. **Defer: Tesserarius** until RV-DEV-017 and 018 are accepted and a machine budget exists.

**Fit with the Priority Register** (revision 36, `7fbf2bd`). The register places open acceptance work ahead of new pilots and asks that the external list stay short. This report proposes P2 for RLT-MR-001 and P3 for the rest, and leaves the register unchanged. RLT-MR-001 avoids the VPS and the frozen RLT-RV items in its first stage.

**Proposed order, each step needing Dan's approval**

| Step | Work | Gate |
|---|---|---|
| G0 | Read 2306.13319 §8.2 in full; literature check on complex certificates; ask the authors of both projects, if Dan wishes | novelty confirmed or proposal withdrawn |
| G1 | Register RLT-MR-001: definitions, controls, caps, expected outcomes | Dan's review |
| G2 | Möbius–Kantor and Heawood controls | both behave as registered |
| G3 | The two order-10 graphs | certificate or vectors for each, or recorded as unresolved |
| G4 | Decide on orders 11 to 13 and on Lean | new budget |
| G5 | Independent acceptance, then any upstream contact | Dan |
| Later | RLT-MR-002, then a fresh look at 003 and 004 | separate registrations |

**Decisions for Dan.** (1) Accept, change or reject the primary candidate. (2) Authorize G0 alone, or G0 and G1. (3) Choose whether the small upstream documentation findings (§1.2, §1.4) are sent now or held.

## 6. Limits of this review

Files were read selectively: reports, READMEs, design notes and the main source files. No upstream result was reproduced, so all upstream counts are as reported. Web papers were read through summaries of stored copies. The rows on RLT's own work cite the public register and repository, and their acceptance states are as recorded there.

Pins and scores in machine-readable form: [`research/mr-000/MANIFEST.yaml`](../research/mr-000/MANIFEST.yaml).
