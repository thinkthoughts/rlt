# RLT-MR-000 · G0 addendum: two further findings and a revised selection

**Status.** G0 record, 2026-12-25 (America/Denver), authorized by Dan with a 30-minute limit. The selection stays **provisional**. **Stops at the selection gate**: G1 and RLT-MR-001 are unregistered and unauthorized.

**Relation to the report.** [RLT-MR-000-REPORT.md](RLT-MR-000-REPORT.md) is unchanged (commit `1a2de65`, SHA-256 `34266cfebbf3fea68b77990da4469854d27720353014fdcddcf10918bf21281f`). Where the two differ, this addendum is the later reading.

**Method.** Reading of papers, repositories and a public issue. Builds, solvers, experiments, paid APIs and contact with authors were left out. One script compared two edge lists as text. **Reviewer:** Claude (Opus 5.6), the same session that wrote the report, so this is a self-revision and carries no independence.

## 1. Result

**The original primary proposal loses its main reason.** It offered the first checkable certificates for the complex bound. Bu, Wu and Xu published exact certificates for complex space eight days before the report, and the report missed them.

| Rank | Contribution | Score | Original | Proposed decision |
|---|---|---|---|---|
| **1** | **B.** Kernel-checked soundness for the complex certificate method | **3.95** | new | Provisional primary |
| 2= | **A.** Which kscert graphs stay impossible over ℂ³ | 3.45 | 4.40 | Secondary, as a follow-on to B |
| 2= | **C.** Bridge between kscert and the order-23 Lean proofs | 3.45 | new | Hold: its author has offered to write it |
| 4 | LeanScreen: rejections with a checked reason | 3.25 | 3.50 | Defer |
| 5 | Pilus | 3.20 | 3.20 | Defer |
| 6 | Tesserarius | 3.05 | 3.05 | Defer; blocked |

LeanScreen stays behind the quantum work. Its score fell because Refuto already does most of what was proposed (§5).

## 2. Finding 1: a complex bound of 25

**Sources.** [arXiv:2612.27917v1](https://arxiv.org/abs/2612.27917), 17 December 2026. Repository [`a3yz4hm/complete-proof-peres-conjecture`](https://github.com/a3yz4hm/complete-proof-peres-conjecture) at `d7ab17ef2c987c7631ae6559715dc5351994250a`.

**What the authors report**

- Every Kochen–Specker proof in ℂ³ has at least 25 rays. The bound of 24 for real and complex rays is credited to Li, Bright and Ganesh, and 25 for real rays to Li and Ganesh.
- Up to 23 vertices, 2,746,014 classes remain uncolorable. **Six forbidden subgraphs** exclude 2,745,923 of them, and projector identities exclude the other 91. At 24 vertices, 1,996 classes receive individual geometric tests.
- The exclusions are rational linear combinations checked in exact arithmetic (Appendix B.4).

**How the certificates work.** With P_i the projector on ray i, set p_ij = Tr(P_i P_j) and t_ijk = Re Tr(P_i P_j P_k). `CERTIFICATE_FORMAT.txt` §4 lists the facts used:

| Fact | When |
|---|---|
| Σ_{k∈C} t_ijk = p_ij | C is a triangle, that is, a full basis |
| 1 − p_ab − p_ac − p_bc + 2t_abc = 0 | the three rays share an orthogonal ray |
| the same expression ≥ 0 | any three rays |
| 0 ≤ p_ij < 1, and p_ij = 0 on edges | distinct rays |

A certificate adds these with rational multipliers until the variables cancel and a contradiction remains. The method is linear, holds over ℂ, and survives adding edges. kscert's certificates need case trees over ℝ, so this is a simpler object to check.

**A small public example, checked by hand here.** The authors' earlier package (bound 19) ends in one 17-vertex graph. Four triangles and five pairs give Σp = 4 and Σp = 5 over almost the same rays; subtracting leaves 2p₁₁ = −1, which is impossible. I confirmed the cancellation from the listed contexts. kscert's notes also record a single order-17 candidate; whether the two graphs are the same is a **suspected** link, untested.

**What is public**

| Material | State |
|---|---|
| Rational certificates for the related GHZ bound: 16 at order 12, 592 at order 13 | public |
| Full GHZ candidate lists and checker | public |
| 17-vertex example | public |
| Certificates for the six forbidden subgraphs, the 91 and the 1,996 classes | the repository places the complete bound-25 archive with the authors, on request |
| 7,089 SAT proofs | on request |
| Lean or other proof-assistant formalization | none found in the repository or the searches |
| License | "No project-wide license has been specified" (`README.md`) |

The authors describe their own replay as "local replay and targeted review, not independent-group certification" (`docs/GHZ3_VERIFICATION.md`), and record one checker input fault that they found and fixed without effect on results.

## 3. Finding 2: the two order-23 graphs

**Sources.** [kscert issue 1](https://github.com/shayaansiddique06/kscert/issues/1), opened 8 November 2026 by `inventor1975`; read live on 2026-12-25: open, with no replies and no pull requests. Code: [`ztl-classical`](https://github.com/inventor1975/ztl-classical) at `5166012a30bf600ae1d5cba0973a8b3af0b463c4`, folder `KS23`, licensed Apache-2.0 or MIT.

- `KS23.G07c6.not_realizable` and `KS23.G266c.not_realizable` each state `Realization 23 E → False` over ℝ³. The author reports three standard axioms and kernel times of about 80 and 22 minutes.
- **Checked here as text:** both edge lists equal kscert's `unresolved.json`, 47 edges each, in the same order.
- **The gap is as described.** The author writes that the match between the two definitions "is by inspection, not by proof", and names the direction needed: from kscert's `Realization` to theirs.
- **The author offers to write the bridge** and an integration pull request, and is waiting for kscert's preference.
- The proofs were written by Claude under Vitaly Reznik's curation, and no human expert has reviewed the statements line by line.

**How large is the gap?** The two structures have the same four fields with the same bounds, and the same meaning of "same ray". The differences are mechanical:

| | kscert | KS23 |
|---|---|---|
| Vector type | `Vec3 ℝ`, arithmetic through a custom `Fld ℝ` instance | `V3`, real arithmetic directly |
| Indexed by | a whole certificate `c`, using `c.n` and `c.edges` | `n` and an edge list |
| Lean and Mathlib | 4.32.0 | 4.29.1 |

The bridge looks like a short proof. Joining the full results also needs one common Lean version and another run of the long kernel checks. This is a reading of the source; nothing was compiled.

**Effect on RLT-MR-000.** The report called the two graphs open. They now have claimed Lean proofs, awaiting kscert's review.

## 4. The three contributions compared

| | **A.** Classification over ℂ³ | **B.** Kernel-checked method | **C.** Correspondence |
|---|---|---|---|
| **Question** | Which of kscert's 180 graphs stay impossible with complex vectors? | Does an accepted certificate prove impossibility in ℂ³, in Lean? | Are the two definitions of realization the same? |
| **Novelty** | Reduced. Six forbidden graphs are already treated over ℂ³; which ones is unread. Graphs that gain a complex realization would still be new | The method is the authors'. A Lean soundness theorem and separate checker appear to be new | Low. Identified and offered by its author |
| **Feasibility** | Uncertain: certificates or explicit vectors must be found for each graph | Good for the linear identities: four short facts about projectors. The GHZ polynomial exclusions use a different argument and stay outside | High for the bridge; moderate with the version change |
| **Evidence available** | Graph lists public; complex evidence to be produced | 608 rational certificates and the 17-vertex example public; the bound-25 set on request | Complete and public |
| **Licensing** | kscert Apache-2.0; root of the 933-graph source list shows none | **None stated.** Write the mathematics and checker afresh, cite, and hold copies of the data until permission is given | Clear: Apache-2.0 or MIT, and Apache-2.0 |
| **Value if nothing is wrong** | A map of real against complex obstruction | A reusable theorem and checker | A closed entry in `unresolved.json` |
| **Strategic value to RLT** | A convention, ℝ or ℂ, deciding a claim | Certificate soundness in quantum foundations, beside QEC-002 | A clean example for RV-DEV-011, statement correspondence |
| **Main risk** | Ends as unresolved cases | The authors or others formalize it first | Duplicates the author's offered work |

**A depends on B.** B's checker supplies A's "impossible" half, so B comes first either way.

**Limits of B.** A sound checker establishes the exclusions it is given. The bound of 25 also rests on the enumeration, the SAT proofs and the coverage records, and B leaves all three as they are. B's direct beneficiaries are Bu, Wu and Xu. Millennium Research gains through A, which would apply the checker to kscert's graphs.

**Smallest useful form of B, for a later G1 decision**

1. State realization in ℂ³ with edges required, extra orthogonality allowed and rays distinct. This matches kscert's convention and the authors'.
2. Prove the identities in the table above.
3. Prove that an accepted certificate excludes every realization, and every realization of a graph containing it.
4. Exclude the 17-vertex graph as a closed theorem.

*Positive control:* the 17-vertex example is accepted. *Negative controls:* altered multipliers, a missing triangle and the repeated-index tag `distinct(i,i)` are refused; the Möbius–Kantor graph, realizable over ℂ, admits no accepted certificate. *Stop when* an identity needs a stronger hypothesis than the authors state, a formalization already exists, or the stage exceeds four sessions. *Estimate, unmeasured:* 2 to 4 sessions and one Mathlib environment.

## 5. Revised scoring

Weights and scale as in the report.

| Criterion | Weight | **B** | **A** | **C** | LeanScreen | Pilus | Tesserarius |
|---|---|---|---|---|---|---|---|
| RLT strategic relevance | 30% | 5 | 4 (was 5) | 4 | 4 | 3 | 4 |
| Research novelty | 25% | 3 | 2 (was 4) | 1 | 1 (was 2) | 3 | 2 |
| Independently verifiable evidence | 20% | 4 | 5 | 5 | 4 | 4 | 4 |
| Value to upstream authors | 15% | 4 | 3 (was 4) | 4 | 4 | 3 | 3 |
| Resource efficiency | 10% | 3 | 3 | 4 | 4 | 3 | 1 |
| **Weighted total** | | **3.95** | **3.45** | **3.45** | **3.25** | **3.20** | **3.05** |
| Range | | 2.95–4.65 | 2.45–4.50 | 2.30–3.95 | 2.25–3.70 | 2.20–4.00 | 2.05–3.55 |

**Reasons for each change**

- **A.** Novelty 4 to 2: complex certificates exist (2612.27917, Appendix B). Relevance 5 to 4 and upstream value 4 to 3: it now adds a map in place of filling a gap in a published bound.
- **B.** Novelty 3: known mathematics with no formalization found, the same standard applied to Pilus. Evidence 4: the public subset is enough for the first stage, while the bound-25 set is on request. Upstream value 4: a separate check that the authors say they lack.
- **C.** Novelty 1: a definitional bridge that its author has offered. Evidence 5: both statements are public.
- **LeanScreen.** Novelty 2 to 1. This settles uncertainty U4: Refuto ([`7fa4b50`](https://github.com/thinkthoughts/Refuto/tree/7fa4b50aceee4590d8d68a194021b8e4c58c5e25), `README.md`) already gives Lean-checked contradictions and counterexamples with stored, replayable evidence. What remains is a tier format and the rewriting test.
- **Pilus, Tesserarius.** No new evidence was read; scores stand.

**How firm is the order?** B leads on the central scores and with equal weights (3.8; next is C at 3.6). The ranges overlap. If B's relevance and novelty each fell by one point it would score 3.40, just behind A and C.

## 6. Recommendation

**Yes, one quantum proposal still justifies going forward, in a narrow form.** B is the provisional primary. A follows if B's checker works. C is best left with its author; RLT could offer a review if Dan wishes. LeanScreen, Pilus and Tesserarius stay deferred.

**Three conditions belong before any G1 registration**

1. **Read Appendix B in full.** This session obtained the abstract, repository and search extracts; the full text was unavailable because the fetch service had reached its limit for arXiv. Identify the six forbidden subgraphs and compare them with kscert's list. This also decides how much of A remains.
2. **Settle permission.** With no license stated, reuse of certificate files needs the authors' agreement. That contact is Dan's to authorize.
3. **Confirm that no formalization is under way.** The searches found none. The paper is nine days old, so its authors are the best source.

**Uncertainties from the report**

| | State now |
|---|---|
| U1, whether complex certificates exist | **Answered: yes**, for the newer proof |
| U2, any order 10 to 13 graph realizable in ℂ³ | Open; the six forbidden graphs may settle some |
| U3, certificate size over ℂ | Improved: the linear method avoids doubling the variables |
| U4, overlap with Refuto | **Answered: large** |
| U5, U6 | Unchanged |
| U7, full reading of 2306.13319 §8.2 | Still open, and now less decisive |
| **U8 (new)** | Which six graphs are forbidden, and where their certificates are published |
| **U9 (new)** | Terms for reusing the Bu–Wu–Xu data |

**Decisions for Dan**

1. Accept B as provisional primary, or hold the whole thread.
2. Supply or authorize a full reading of 2612.27917 Appendix B, by attaching the PDF or allowing another G0 pass.
3. Decide whether to contact Bu, Wu and Xu about data terms and plans, and whether to respond on kscert issue 1.

Pins and scores: [`research/mr-000/G0.yaml`](../research/mr-000/G0.yaml).
