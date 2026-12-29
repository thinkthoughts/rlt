# RLT-RH-001: structural RH correspondence

2026-12-29. **REGISTERED FOR REVIEW. No companion, proof or acceptance run exists.** Roadmap RLT-ROADMAP-001, milestone M-G, §2.10 and §5.7. Base: `main` at `6514e29a59e2805b7feded176763318afe05b1d5`.

**Question.** Do our equality `Z = left5(Z)` and Mathlib's `RiemannHypothesis` state the same proposition? The result would be an equivalence. The truth of RH is a separate matter, and the external proof by Levent Alpöge with Claude keeps its own record.

| File | Content |
|---|---|
| [definitions.json](definitions.json) | verbatim definitions from both versions, with interpretation kept apart |
| [controls.json](controls.json) | 33 controls with predicted outcomes, all `NOT_RUN` |
| [SOURCES.tsv](SOURCES.tsv) | 40 source files: commit, path, size, SHA-256, relevance |
| [evidence-format.json](evidence-format.json) | proposed frozen evidence format |
| [sources/](sources/) | the paper, both versions, and the published copies, byte for byte |
| [exploratory/](exploratory/) | feasibility probes, failed attempts included |

## 1. Findings

1. **Both versions of the paper are imported.** Dan supplied them on 2026-12-28. A search for blobs of either size through the full histories of the seven repositories found no earlier copy.
2. **The published manuscript is version 2.** `translatepi.ai/rh.pdf` was built on 2026-12-28 at 23:38 Denver time. Its extracted text agrees with a fresh build of the attached v2 source, apart from the extraction order of stacked fractions.
3. **The published page is ahead of its repository.** The live RH page and `rh.pdf` are missing from `translatepi` at `2c7f170`. Their bytes are kept here.
4. **The zero-location results already exist in Mathlib, also at the roadmap's pin.** Roadmap §2.10 reported that no packaged lemma was located for `Re(s) ≤ 0`. It is `riemannZeta_eq_zero_iff_of_re_nonpos`, in `Nonvanishing.lean`, line 483 at `6ebcce3`. Obligation (b) is therefore smaller than planned.
5. **No earlier formalization of `left4`, `left5` or `lift5` was found** in the inspected sources. The equivalence proved in the paper is the definitional step (a).
6. **Both replay engines handle the size.** OxiLean and pinned Nanoda each accepted the whole existing Mathlib dependency export (§6).

## 2. Written sources

| Source | SHA-256 | Role |
|---|---|---|
| [v1, undated](sources/rh_invariance_projection.tex) | `fb591361a75105a4c4b3e24bc8438b100c095b23a4589dcee99b7ce859ed29bd` | predecessor |
| [v2, 2026-11-22](sources/rh_invariance_projection_v2.tex) | `c8c337b32f2624cca47eef047feea14138231fc4699f919fc513dd7737c179ae` | proposed source of record |
| [rh.pdf](sources/published/rh.pdf), retrieved 2026-12-29 | `edfc2f972ee3c64f9785145d89d82160c49cfb89b8f3358677e86cd416c1fb58` | published v2 |
| [RH page](sources/published/RH-index.html), retrieved 2026-12-29 | `28e7f1e2c4f24e550e386800feee38f8c97695de8005021dcce5d9d70cb9ac6a` | published page |

The order v1 before v2 rests on the version line of v2 and on the file names; v1 carries no date.

**History.** 2025-07: `riemann-hypothesis`, an essay on primes. 2026-04 to 05: `zeta-constraint-lab`, numerical experiments whose introduction states that it claims no proof of RH. 2026-11-21, `translatepi` `3f5d167`: first commit with the three operators, `Z` and `Z = left5(Z)`. 2026-11-22: version 2 and the roadmap. 2026-12: the published page adopts the wording of version 2.

### Differences to settle or keep visible

| Id | Difference | Proposed treatment |
|---|---|---|
| C1 | `left5`: v1 and the repository page define it for `Z` alone; v2 and the live page for every `A ⊆ ℂ` | use v2; control P02 proves agreement on `Z` |
| C2 | `lift5`: v1 speaks of zeros in `Z`; v2 of every complex number | use v2; P02 |
| C3 | v1 says that any constraint on complex quantities needs a real-valued functional; v2 §3 replaces this and names `ζ(s) = 0` as a counterexample | historical; outside the claims |
| C4 | page wording: "correspondence proposed" (`3f5d167`) became "mathematical equivalence established" (`7cf58f6`) | "established" applies to R1; R3 is open |
| C5 | the live page says that Mathlib excludes "the pole at 1". Mathlib's `riemannZeta 1` is an assigned nonzero value, so the exclusion removes no zero | keep Mathlib's statement exactly; control Q06 |
| C6 | the 2025 essay calls the critical-line reading invalid under an assumption it describes; the paper uses the conventional reading | context only; nothing is carried over |

## 3. Formal target

Proposed pin: Mathlib `58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf` (tag `v4.37.1`) with Lean 4.37.1.

```lean
def RiemannHypothesis : Prop :=
  ∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)) (_ : s ≠ 1), s.re = 1 / 2
```

The two code lines read the same at the roadmap pin `6ebcce3`, the external proof's pin `31ce06e`, `lean-bgp212`'s pin `85e3a25`, and Mathlib master of 2026-12-29 (`21daec3`). This compares text; equality of elaborated terms across pins is unchecked.

Why this pin: it is a release tag with a prebuilt cache, and Lean 4.37.1 is approved for RV-DEV-016 and listed for RV-DEV-018. At `85e3a25` the lemma for `Re(s) ≤ 0` is still missing.

Existing Mathlib results to be cited, each reported by Lean to rest on `propext`, `Classical.choice` and `Quot.sound`:

- **N1** `riemannZeta_ne_zero_of_one_le_re`: `1 ≤ s.re → riemannZeta s ≠ 0`
- **N2** `riemannZeta_eq_zero_iff_of_re_nonpos`: for `s.re ≤ 0`, `riemannZeta s = 0 ↔ ∃ n : ℕ, s = -2 * (n + 1)`

## 4. Hypotheses, in dependency order

| Id | Statement | Needs | Predicted | Falsified by |
|---|---|---|---|---|
| **R0** | characterising lemmas for `left4`, `left5` (every `A`), `lift5` and `Z`; v1 and v2 agree on `Z` | – | proved by unfolding | a lemma that fails, or an author reading that differs |
| **R1** | `Z = left5 Z` ↔ every `s` with `ζ(s) = 0`, `0 < Re s < 1` has `Re s = 1/2`; likewise with `lift5` | R0 | proved with no zeta fact | a needed zeta fact |
| **R4** | the same bridge for any `f : ℂ → ℂ`, assuming N1 and N2 for `f` | R0 | proved; `riemannZeta` is absent from everything it rests on | `riemannZeta` in its dependencies, or a further hypothesis |
| **R2** | strip form ↔ `RiemannHypothesis` | R4, N1, N2 | proved | a zero-location fact beyond N1 and N2 |
| **R3** | `Z = left5 Z ↔ RiemannHypothesis`, with no hypotheses | R1, R2 | proved | an extra axiom or hypothesis |

**Argument to be formalized.** From Mathlib's form to the strip form only elementary facts are needed: a point of the strip differs from 1 and from every `-2(n+1)`. In the other direction, take a zero outside the trivial zeros. N1 gives `Re s < 1`, N2 gives `0 < Re s`, and the strip form applies.

**Why RH cannot slip in.** R4 also covers functions whose zeros leave the critical line. `f(s) = s - 1/4` meets both assumptions, and both sides are false for it. Removing either assumption breaks the bridge: `s - 2` and `s + 1` are counterexamples. R3 must be an instance of R4.

## 5. Controls

33 controls: 3 positive, 8 definition, 6 quantifier, 5 axiom, 4 circularity, 3 mismatch, 4 evidence. Three points govern them:

- **Three changes are mathematically harmless:** D07, D08 and Q06 give equivalent statements, and semantic tests are predicted to accept them. Digest or statement comparison must catch them. Q02 rests on statement comparison alone.
- **Kernel acceptance is predicted for many wrong submissions**, among them Q04, A01 to A03, R01, M01 and M02. They must fail on statement, axiom or dependency checks.
- **Two known gaps are predicted to show.** The accepted RLT-RV adapter is expected to miss A04 (finding A1) and A05 (finding A2). The companion's own audit has to refuse both, and the miss is recorded beside it.

Since an external proof of RH exists, "altered statement ↔ RH" can be provable for any true alteration. Controls therefore test statement identity or refute a concrete instance.

## 6. Verification requirements

**Axiom policy.** The existing gate of `docs/MANUAL.md` (line 594): `propext`, `Classical.choice`, `Quot.sound`, compared by statement as well as by name. Nothing else.

| Engine | Required | Coverage and limits |
|---|---|---|
| **Native Lean 4.37.1** | clean build from pinned sources, axiom report, statement comparison with a challenge file that imports Mathlib only | a module check gives no result per declaration to RLT-RV until RV-DEV-016 |
| **OxiLean** 0.1.7, `906967a` | every record of the export verified, none unsupported | reads the export; fidelity of the export to the source is outside it. Its pinned header is Lean 4.37.0-rc1, so a 4.37.1 export runs outside the strict-header mode |
| **Nanoda** `7aa17cf`, RLT harness | every declaration verified, no `error` | reads the same export; its output omits the input digest, so the run record has to bind it. The patched candidate is supplementary only |

All three depend on Lean's elaborator, and both replay engines depend on Lean's exporter. Their agreement is evidence for these bytes, within those shared parts. The RLT kernel is not applicable: complex numbers and zeta lie outside its logic, and it stays unchanged.

**Feasibility measured** on the *existing* Mathlib target, N1, N2 and the trivial-zero lemma, exported with Lean 4.37.1:

| Step | Result | Wall time | Peak memory |
|---|---|---|---|
| Lean probe | 61,047 constants, three axioms | 49 to 61 s | 3.0 GiB |
| Export | 435,778,611 bytes, 59,716 records, same digest twice | 22 to 29 s | 3.8 GiB |
| OxiLean, default limits, 4 GiB cap | 59,716 verified, 0 unsupported, 0 rejected | 117 s | 1.1 GiB |
| Pinned Nanoda, 4 GiB cap | 61,868 verified | 60 s | 0.6 GiB |

Developer executables on one cloud machine; their digests differ from the accepted VPS builds. The counts differ because the tools count grouped declarations differently.

**Open dependencies in RLT-RV.** 284 constants under the target hold string literals, so RV-DEV-018 applies directly: dependency assessment stays `NOT_ASSESSED` until it is accepted. RV-DEV-017 (axiom identity), G3 (build identity) and G7 (report binding) are also open. An acceptance before then has to be scope-qualified.

## 7. Stages and gates

| Stage | Content | Gate |
|---|---|---|
| S0 | this registration | **Dan's review. Stop here** |
| S1 | author confirms the interpretations in `definitions.json` and the decisions in §9 | written approval, exact digests |
| S2 | standalone Lake project `research/rlt-rh-001/companion/`; definitions and R0, R1 | statements frozen before proofs |
| S3 | R4, R2, R3 | clean native build |
| S4 | controls and audit tools; fixtures committed before they run | all 33 match, deviations recorded |
| S5 | exports, OxiLean, Nanoda; frozen evidence | pinned developer candidate. **Stop** |
| S6 | independent RLT-RV acceptance by another operator, from a clean checkout | separate acceptance file |
| S7 | public correspondence record, registry entry, page wording | separate approval; needs a reviewed code change, since the registry digest is pinned in the binary |

`companion/` keeps its own toolchain and manifest, and stays outside `scripts/verify.sh`, so existing regression runs are unaffected. The Challenge/Solution/Comparator layout follows `lean-bgp212`.

## 8. Acceptance criteria and resources

A **developer candidate** needs all of these:

1. R0 to R4 proved with the frozen statements, R3 without hypotheses, imports from Mathlib only.
2. Exactly the permitted axioms, matched by statement.
3. R3 obtained from R4, and `riemannZeta` absent from R4's dependencies.
4. Every record verified by both engines on one export digest. Any stop at a limit is `BLOCKED`.
5. All 33 observations equal their predictions; a difference stays a recorded deviation.
6. Existing files of the repository unchanged, and the existing test suite passing.

**Independent acceptance** repeats this in S6 and is recorded only by the reviewer. A developer run never sets it.

**Resources.** Disk: 3.3 GB for Lean 4.37.1, 3.8 GB for Mathlib's sources and the 3,730 cached modules needed, 0.9 GB of downloads, and about 0.5 GB per full export (71 MB compressed). Plan 10 GB free. Memory: 4 GiB for export is tight, so 8 GiB is recommended. Compute: one export and both replays took under 4 minutes; complete exports are planned for the solution and A04, A05 and M03, and small native fixtures for the rest, so about 30 minutes of compute in all. This is an estimate. The external proof is not built.

## 9. Decisions for Dan

1. **Source of record:** version 2, with version 1 preserved as predecessor?
2. **Target pin:** Mathlib `v4.37.1` in place of the roadmap's `6ebcce3`?
3. **Axiom policy:** the three axioms of the existing gate, as the approved policy?
4. **Acceptance:** a scope-qualified independent acceptance, or wait for RV-DEV-017 and 018?
5. **Interpretations:** are the five readings in `definitions.json` yours?

Suggested separately: commit the live RH page and `rh.pdf` to `translatepi`.

## 10. External results kept apart

The proof in `riemann-hypothesis-rlt` (`8c828ed`, a fork; upstream was at `cd18123` on 2026-12-29) proves Mathlib's `RiemannHypothesis` on Mathlib `31ce06e`. It contains a comparable external equivalence, TauCeti's `riemannHypothesis_iff_riemannZeta_ne_zero`, for nonvanishing on `Re(s) > 1/2`. OxiLean's upstream repository reports a replay of a compact edition. RLT replayed none of these. The companion uses none of them, and they lend no support to R3.

## 11. Exploratory record

| Run | Outcome |
|---|---|
| Probe, attempts 1 and 2 | failed: errors in the probe's own counting code. Mathlib's types and axioms printed correctly in attempt 1 |
| Probe, attempt 3 | complete; a second run gave the same output |
| Nanoda bundled with Lean 4.37.1 | accepted 61,868 declarations, and reported that it could not print the axioms |
| Pinned Nanoda, first run | refused its configuration (conflicting axiom options); corrected, then accepted |
| OxiLean, default and corpus limits | same counts |
| RLT test suite before any change | two tests failed because Lean was missing on this machine; see below |

The probes inspect existing Mathlib declarations. None states or proves R0 to R4.

**Regression baseline.** `cargo test --release` at the base, with Rust 1.97.0 and Lean 4.34.0-rc2: 414 passed, 0 failed ([log](exploratory/rlt-baseline-tests.txt)). This directory was being added while the run was in progress; every existing file stayed the same. The full `scripts/verify.sh` was left unrun.

**Unread.** The Lean and Mathlib community statement could not be opened from this session; it is known here through `RH/index.html` and secondary reports. Notebooks of `zeta-constraint-lab` were searched for RH claims, and only the introduction was hashed.

**Attribution.** Prepared by Claude (Anthropic) at the direction of Dan Hawkley, who reviews and owns the decisions. The external proof was also made with Claude, so a reviewer should treat the two as sharing AI authorship. Policy: [POLICY.md](../../POLICY.md).
