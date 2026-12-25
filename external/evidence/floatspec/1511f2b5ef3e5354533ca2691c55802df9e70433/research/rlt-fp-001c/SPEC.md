# RLT-FP-001C — Exact subtraction and operand accuracy

Research specification. Status: **PENDING** (awaiting independent VPS replay and RLT review).

| Item | Value |
|---|---|
| Repository | https://github.com/thinkthoughts/FloatSpec |
| Branch | `rlt-fp-001` |
| Upstream baseline | `158263e983ec3925e02b10f5b312498bf414e0f1` |
| Original Flocq baseline | `7aab8f55bceec0cfafc3b3bc0e77e0dbb5a70c5f` |
| Toolchain | `leanprover/lean4:v4.34.0-rc2` (upstream pin) |
| Module | `research/rlt-fp-001c/RLTFP001C/Subtraction.lean` (namespace `RLTFP001C`) |

## Question

Sterbenz's lemma says that when two *representable* numbers are within a factor of two of each other, their difference is representable, so a correctly implemented rounded subtraction returns it exactly. That is a statement about the *operation*. A user usually cares about the *original* quantities `x`, `y` that were rounded to `x̃ = ∘(x)`, `ỹ = ∘(y)` before subtracting. This module makes the two notions separately precise and kernel-checks how they combine:

* **Representability** (C05): `x̃ − ỹ ∈ F`.
* **Operation behaviour** (C06): `∘(x̃ − ỹ) = x̃ − ỹ`.
* **Accuracy against the original operands** (C01–C04, C07): `|∘(x̃ − ỹ) − (x − y)|` equals the operand-error term exactly; given relative operand bounds `u`, its relative-error *upper bound* is `u·κ(x,y)` with the condition number `κ(x,y) = (|x|+|y|)/|x−y|`. κ scales the bound; the actual error may be smaller.
* **Witness** (C08): exact subtraction combined with large relative error, computed through FloatSpec's own rounding definitions.

## Targets and the declarations that discharge them

| Target | Declaration(s) | Hypotheses carried |
|---|---|---|
| C01 decomposition | `C01_operand_error_decomposition` | none (ℝ identity) |
| C02 absolute bound | `C02_abs_sub_error_le` | none |
| C03 from relative operand bounds | `C03_abs_sub_error_of_rel` (separate `ux`, `uy`), `C03_abs_sub_error_of_rel_common` | operand bounds |
| C04 relative bound | `C04_rel_sub_error`, with `subCond`, `one_le_subCond` | `x ≠ y`, operand bounds |
| C05 Sterbenz on rounded operands | `C05_sterbenz_rounded_operands` | `ValidRadix β`, `1 < β`, `Valid_exp fexp`, `Monotone_exp fexp`, `Valid_rnd rx`, `Valid_rnd ry`, ratio condition on **x̃, ỹ** |
| C06 rounded subtraction = difference | `C06_round_sub_eq` | C05's hypotheses + `Valid_rnd rs` |
| C07 composition | `C07_total_error_eq_operand_error` (exact equality), `C07_generic_bounds` (any `u`), `C07_FLX`, `C07_FLX_N`, `C07_FLT`, `C07_FLT_N` | C06's hypotheses; FLX: `Prec_gt_0 p`; FLT: also `β^(emin+p−1) ≤ |x|`, `β^(emin+p−1) ≤ |y|` |
| C08 witness | `C08a_exact_sub_inaccurate`, `C08b_exact_sub_total_loss` | none beyond the stated toy format |

C07 bounds (each also given in relative form for `x ≠ y`, where the relative upper bound is the listed coefficient times `κ`). All use one `fexp` for operand rounding and subtraction:

| Format | Operand rounding | Subtraction rounding | Absolute bound |
|---|---|---|---|
| any monotone `fexp` | any valid, with supplied `u` | any valid | `u·(|x|+|y|)` |
| FLX(β, p) | any valid | any valid | `β^(1−p)·(|x|+|y|)` |
| FLX(β, p) | nearest, any tie-break | any valid | `u_ro·(|x|+|y|)`, `u_ro = ½β^(1−p)` |
| FLT(β, emin, p) | any valid, normal-range operands | any valid | `β^(1−p)·(|x|+|y|)` |
| FLT(β, emin, p) | nearest, normal-range operands | any valid | `u_ro·(|x|+|y|)` |

C08 values (radix 2, FLX precision 3, round-to-nearest with arbitrary tie-break, arbitrary valid subtraction rounding):

| | x | y | x̃ | ỹ | ∘(x̃−ỹ) | x − y | relative error |
|---|---|---|---|---|---|---|---|
| C08a | 13/10 | 11/10 | 5/4 | 1 | 1/4 (exact) | 1/5 | 1/4 = 2·u_ro |
| C08b | 13/10 | 6/5 | 5/4 | 5/4 | 0 (exact) | 1/10 | 1 |

C08a also certifies `u_ro < relerr` and `u_ro·κ = 3/2`, so the end-to-end relative error exceeds `u_ro` while staying within the C07 upper bound `u_ro·κ`.

## Distinctions maintained

1. **Representability versus operation.** C05 concludes `generic_format`; C06 concludes an equation about `roundR`. C06 depends on C05 plus FloatSpec's `roundR_generic`.
2. **Hypothesis placement.** The Sterbenz ratio condition is stated on the rounded operands `x̃, ỹ`, exactly as FloatSpec's `sterbenz` requires; the module adds the bridge `generic_format_roundR` for format membership.
3. **Model versus hardware.** All statements concern FloatSpec's real-valued model `roundR β fexp rnd : ℝ → ℝ`. Correspondence with IEEE-754 binary formats, `Float`, or any processor is outside this module's claims (see ASSESSMENT.md §4).
4. **Mathematical identity versus floating-point content.** C01–C04 are facts about ℝ with arbitrary approximations `xt`, `yt`; floating-point content enters at C05.

## Policies

* Upstream lakefile, manifest, toolchain and every file outside `research/` stay byte-identical to the baseline (gate R1).
* Source contains only standard proof terms (gate R2 scans for `sorry`, `admit`, `axiom`, `native_decide`, `implemented_by`, `extern`, `unsafe`, `ofReduceBool`).
* Gate R6 requires the audited declarations to be exactly the 31 names in `expected_declarations.txt` (each once, none missing, none extra) and each to depend only on `propext`, `Classical.choice`, `Quot.sound`.
* Gate R8 compares regenerated evidence (`.build/evidence/`) with the committed baseline (`reference/`): statement record, axiom report, source hashes and toolchain pins must match byte for byte. A replay writes only to `.build/`; `--bless` creates `reference/` and refuses when any baseline file already exists. In a git checkout R8 also requires the baseline and the expected-name list to be tracked and identical to `HEAD`.
* The module compiles with `warningAsError=true`, matching the product build policy.
* Build reuses the upstream `.lake` tree; research outputs stay in `research/rlt-fp-001c/.build`.

## Reproduction

```
research/rlt-fp-001c/replay.sh            # full: includes `lake build` of the two prerequisite modules
research/rlt-fp-001c/replay.sh --no-upstream-build   # when FloatSpec is already built
research/rlt-fp-001c/replay.sh --bless               # create reference/ (maintainers only; refuses to overwrite)
```

On a fresh checkout, `lake exe cache get` first fetches Mathlib artifacts (≈8 GB in `.lake`). `lake build` of the two prerequisite modules then reports 3061 jobs, most satisfied from that cache; the full upstream library build (3101 jobs) covers them, so a VPS with an existing build can use `--no-upstream-build`. The C01–C08 module compiles in seconds.
