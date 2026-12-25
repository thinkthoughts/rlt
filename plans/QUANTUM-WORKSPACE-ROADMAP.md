# quantum.sister.now: research workspace roadmap

2026-12-23 · Roadmap 001 · **PROPOSED, for Dan's review.** Planning and inventory only. It extends the [sister.now and Studio roadmap](SISTER-STUDIO-INTEGRATION-ROADMAP.md) and shares its rules.

## Recommendation

Start with one accepted record, RLT-QEC-002, shown read-only in **four separate lanes**: convention, mathematical proof, computational execution, physical observation. It is registered as [QSN-001](https://github.com/thinkthoughts/quantum/blob/qsn-001-registration/docs/QSN-001-REGISTRATION.md). Add drafting and Studio later, on sister.now's schedule. Every quantum result we hold today is mathematics or computation. **We hold no physical observation of our own, and the site should say so.**

## The separation

| Lane | Belongs here | Belongs elsewhere |
|---|---|---|
| Convention | definitions, coordinates, noise model, assumptions | a claim that a device meets them |
| Mathematical proof | kernel-checked theorem, checked certificate, reviewed argument, each named as such | an experiment that agrees with it |
| Computational execution | programs, simulations, tests, proof-checker runs, with logs | "observed", whatever hardware is simulated |
| Physical observation | a measured device, with date, raw data, analysis and uncertainty | a simulator, a fitted curve, a published figure without its data |

One statement has one lane. No lane lends its status to another, and no overall verdict is given. Our December 15 roadmaps call execution logs the "physical record"; new work says **execution record**.

## Inventory, checked 2026-12-23

"Seal checked" means that I verified the stored checksums again today. It is a check of integrity, and leaves each result's status as it was.

### Results that can be reused

| Work | What it holds | Lanes | State | Checked today |
|---|---|---|---|---|
| **RLT-QEC-001, 002a, 002b** · [rlt main](https://github.com/thinkthoughts/rlt/tree/main/docs) | 90-qubit base complex, X sector: 46 cycles below weight 8, ranks 41 and 41, k = 8, 8 ≤ d_X ≤ 10 | proof: certificates (V) and a reviewed argument (R); execution | ACCEPTED and merged, 2026-11-25; audited by a separate session | both reproductions rerun: PASS. The comparisons with the upstream Lean source were left out |
| **RLT-LEANQEC-CONTRIB-001B** · [branch](https://github.com/thinkthoughts/leanqec-contributions/tree/rlt-leanqec-contrib-001b) `e7eb7ec2c8e9` | Lean proof that a closed walk meets each vertex an even number of times, hence vertex and face checks commute; 4,610 records accepted by OxiLean and by Nanoda; 15 negative controls | proof; execution | **AWAITING INDEPENDENT ACCEPTANCE.** No upstream pull request | three seals verify |
| **RLT-MARQOV-001** · [branch](https://github.com/thinkthoughts/marqov-sdk/tree/rlt-marqov-001/research/marqov-001) `aaea56b0882a` | 10,800 state-vector and 625 count comparisons on simulators; Lean facts about bitstrings; one correspondence gap, at width 0 | proof; execution; correspondence | independently replayed and sealed 2026-12-09. **Open correction, below** | five manifests verify |
| **RLT-BH-001A, B, C-R2** · [record](https://github.com/thinkthoughts/fractal-neural-synthesis/tree/rlt-bh-001c-r2-acceptance/rlt) `9dde63474332` | Dagli Paper 7: published values and 20 theorems reproduced; no Yang–Baxter advantage over CNOT found in the tests; whole-circuit unitarity proved | proof; execution. The paper's astrophysical readings were left unassessed | independent VPS PASS 31/31, 49/49, 73/73 as reported by Dan; archives held on the VPS | seven seals verify |
| **RLT-FNS-001h** · [branch](https://github.com/thinkthoughts/rlt-fns/tree/rlt-fns-001b) `7015035e8b78` | 23 Lean theorems and an interval certificate about the earlier FNS manuscript | proof; execution | frozen candidate; independent acceptance pending | not rechecked |

### Plans without results

| Work | State |
|---|---|
| **RLT-STIM-001** · [roadmap](https://github.com/thinkthoughts/Stim/blob/main/RLT-ROADMAP.md) | NOT_RUN. We hold no Stim result |
| **RLT-LEAN-QEC-001** · [roadmap](https://github.com/thinkthoughts/Lean-QEC/blob/main/RLT-ROADMAP.md) | NOT_RUN. **Finding from reading the source:** 37 of its 93 Lean files use `native_decide` or `bv_decide` outside comments, among them the file with the BB144 distance bound. Such proofs may also trust Lean's compiler, so their axioms need listing before any reuse |
| RLT-QLDPC-001, RLT-CALCULUS-001, RLT-EMLINT-001, RLT-EMLINT-BENCH-001 | NOT_RUN, roadmaps only |
| RLT-QRE-001, RLT-QCVV-001 | proposed research prompts only, about PsiQuantum's public software and data |

### Readings of other people's work

| Work | Use |
|---|---|
| RLT-QUBIT-001: superconducting qubits up to 2 K | the measurements belong to the paper's authors: `REPORTED_BY_SOURCE` |
| RLT-QNOISE-001: noise learning | the paper's results come from a simulator: an execution, by others |
| RLT-QG-001, RLT-PBQP-001 | specification and claim audit; no proof completed |
| encoding-rate-quantum-simulation, integrated-quantum-photonics, decoherence-free-sensing, frequency-multiplexed-entanglement, semiclassical-gravity-computation (June and July) | notebooks and lab reports from before the evidence rules. A text search found no measured data. Background only |

### The site today

quantum.sister.now serves a 779-byte page with a heading, a motto and a footer. Its repository holds a licence and a two-line README, so **the live page has no copy in Git**. QSN-001 brings it in first.

## Findings that shape the plan

1. **Marqov: corrected 2026-12-23.** The maintainer removed our statement that `MarqovDevice.run` refuses an empty circuit from [pull request 337](https://github.com/marqov-dev/marqov-sdk/pull/337), and credited pull request 335 by Sanjana Kumari as the first report. We repeated the case. The recorded error is real, but it comes from the Amazon Braket SDK under the `local` backend; Marqov itself passes an empty circuit on to an AWS device, and refuses it for Azure. [Addendum 001](https://github.com/thinkthoughts/marqov-sdk/blob/rlt-marqov-001-addendum-001/research/marqov-001-addendum-001/README.md) records this and the credit. The sealed files are unchanged. An earlier version of this roadmap called #335 an issue; it is a pull request.
2. **The best separation example is our BH work.** It records mathematics, computation and physics as different layers, and leaves the physics unassessed.
3. **QEC-002 is the cleanest first record.** It is accepted, merged, small, and its headline honestly mixes two strengths of proof.

## RLT-RV integration requirements from the quantum work

**Registered 2026-12-23** in the [backlog](https://github.com/thinkthoughts/rlt-rv/blob/main/BACKLOG.md) at `e66213a`, with Dan's approval: A extends RV-DEV-011, E extends 003, F extends 013, G extends 009, H extends 006; B is RV-DEV-014; C and D are RV-DEV-015. Nothing is implemented. The last column shows the state before that.

| Requirement | Source | Backlog today |
|---|---|---|
| **A. Statement digests independent of export order.** Compare statements by a name-blind profile, or record the export opening. Changing only bound-variable names must not change a statement's identity | LeanQEC 001B, finding 1; seen again in KF-002, where 36 of 46 digests differed | new; near RV-DEV-011 |
| **B. Observation as its own evidence type.** Device, date, raw-data digest, analysis, uncertainty; simulator output refused | this roadmap | new |
| **C. Strength of proof.** Kernel-checked, certificate-checked and reviewed argument recorded per statement; a combined statement takes the weakest; census soundness and completeness kept apart | QEC-002 levels R, V, K | new; near RV-DEV-012 |
| **D. Bound type.** Lower bound, upper bound and exact value as different claims | QEC-002; LeanQEC distance theorems | part of C |
| **E. Provenance of acceptance.** "Reported by the operator" and "archive received and inspected" as different states | BH-001, where archives stay on the VPS | new; near RV-DEV-003 |
| **F. Compiler trust.** List `native_decide` and `bv_decide` axioms apart, as RV-DEV-013 already asks | Lean-QEC source | extends RV-DEV-013 |
| **G. Checker identity across machines.** Source, toolchain and lockfile identify a checker; each machine's digest is recorded, since the C runtime version alone changes it | LeanQEC 001A-R1 | extends RV-DEV-009 |
| **H. Numerical comparison.** Non-finite values fail; tolerance and distance formula registered | Marqov 001A, where an early comparator accepted NaN | extends RV-DEV-006 |

QSN-001 needs none of these. A to C matter before Studio exports quantum records.

**Update 2026-12-24 · requirement B.** It is registered as RLT-RV-008, with [amendment 001](https://github.com/thinkthoughts/rlt-rv/blob/ee249cdba80bc5c4cdcef62027737b0bf2bdb3c3/docs/evidence/rlt-rv-008/amendment-001/AMENDMENT-001.md); nothing is implemented. For this site it means:

- **Fitted error rates** stand in the execution lane, called fitted, with links to the shot records below them.
- **Shots logged by a real processor** in live mode can be raw data. The same layout written by a simulator, also one with a device's noise model, is a simulation. This covers Stim in step Q4.
- `OBSERVED` corresponds to a measurement graded documented or corroborated. The observation lane of QSN-001 stays empty, and its candidate is unchanged.
- **Step Q6 is milestone RV-DEV-014-M1:** open, none held.

## Steps

| Step | Deliver | Depends on | Gate |
|---|---|---|---|
| **Q1 · QSN-001** (built 2026-12-23, undeployed) | the live page brought into Git; one record, QEC-002, in four lanes; read-only | Dan's approval of the registration | Dan rebuilds the record and reads the page |
| **Q2 · Corrections and requirements** (done 2026-12-23; addendum replay open) | Marqov addendum; requirements A–H reviewed and given IDs | Dan's approval | addendum replayed; backlog entry merged |
| **Q3 · More records** | BH-001, then LeanQEC 001B, then Marqov, one at a time | Q1 in use; terminology T1 to T4 of [QSN-001 correction 001](https://github.com/thinkthoughts/quantum/blob/4e3c95add35ca9dcca545f9104097331995c417a/docs/QSN-001-CORRECTION-001.md) settled by Dan; LeanQEC accepted on the VPS; Marqov corrected; authors' names and wording approved by Dan | each record rebuilt from its pin |
| **Q4 · First new quantum check** | RLT-STIM-001A and B on a few one- and two-qubit circuits: expected error signatures written down first, then compared with Stim | Q1; own registration | expected values fixed before Stim runs |
| **Q5 · Quantum drafts and Studio** | the sister.now draft file with a lane chosen for each question; Studio export of lanes | sister phases 2 and 3 accepted; requirements A–C | as registered there |
| **Q6 · A physical observation** | one published experiment with open raw data, for instance RLT-QCVV-001: recompute one figure from the data | requirement B; own registration | the observation stays the authors'; our recomputation is an execution |

Candidates kept in the queue: QEC-002c (exact minimum and the longer census), the Z sector (O-8), an axiom listing for Lean-QEC (RLT-LEAN-QEC-001B), and BH-001D, which is on hold.

## Coordination with sister.now and Studio

- **Shared:** record builder, content security policy, digest check, deployment tool with backup and rollback, "this site runs no checker".
- **Different:** sister.now's record has one result line. The quantum record has lanes and no overall result, so it gets its own format. Phase 3 of the sister roadmap should export lanes, which also covers ordinary records.
- **Order:** Q1 is static and independent of Studio 002, O3, F1 and phase 2. Q5 waits for them.
- **Sites stay apart:** each has its own repository, server block and deployment. A deployment of one checks that the other is unchanged.

## Outside this roadmap

Hosted Studio, accounts, running checkers or simulators on the site, OXI O4, SDK-004D, F1-C1, Veil, CSLib, upstream contact, and private collaborations.

## Decisions

Dan approved all four on 2026-12-23: QSN-001 with QEC-002 as the first record, the Marqov addendum, requirements A–H, and LeanQEC 001B in the acceptance queue after Studio 002.

Open: review of the [corrected QSN-001 candidate](https://github.com/thinkthoughts/quantum/blob/4e3c95add35ca9dcca545f9104097331995c417a/docs/QSN-001-REVIEW.md). Merging and deployment are separate decisions.
