# LG-006C — Hardened candidate verification package

Candidate mathematical source frozen at 8be1a3d799b2ecbc8210fd5a1712e0406b8fcb74. The seven Lean modules contain exactly 68 syntactically inventoried theorem declarations. Equivalence definitions and instances are separate from this count.

## Pins
- Mathlib: d13f23b723b8a846827a245b89c10fc7d3f11612
- Lean: leanprover/lean4:v4.34.1 (read from that Mathlib commit's lean-toolchain).
- Dependency manifest: use the tracked Mathlib lake-manifest.json; retain a copy in replay evidence and reject changes to it.

## Replay
Requires Bash, Git, Python 3, Node, elan, network access and sufficient disk/memory for Mathlib caches. From repository root:

```bash
python3 -I -S -B -O research/lg-001/test_replay_checks.py
bash research/lg-001/verify-lean.sh "$REVIEWED_REPLAY_COMMIT" "$HOME/lg-006-evidence"
```

Use a new evidence directory for each run. The script validates candidate file Git blob hashes, replays the 375 finite computational checks, checks out the exact Mathlib commit, builds the seven modules in dependency order, and runs a generated axiom inventory for all 132 named declarations (68 theorems and 64 definitions, abbreviations and instances). It accepts only propext, Classical.choice, Quot.sound (or no axioms). It requires a result for every inventoried declaration. Set REVIEWED_REPLAY_COMMIT to an externally reviewed full commit hash; do not derive trust from HEAD alone. The logs and manifest remain outside the source tree. It stops on errors.

This is a draft replay entry point, not a completed build. No Lean execution, axiom result or separate leanchecker execution has been observed here. Axiom output parser compatibility, dependencies and candidate elaboration must be tested on first execution. Git blob identifiers are source identity checks, not SHA-256 evidence. Statement fidelity, inclusive-sum equivalence and independent replay acceptance require separate review. A clean build alone is not acceptance of the paper's geometric claims.

## Gates
- G1 toolchain and Mathlib pin: recorded.
- G2 candidate Git blob identity and theorem inventory: recorded; replay pending.
- G3 hardened replay entry point and 16 regression fixtures: written; execution pending.
- G4 seven-module compilation: pending.
- G5 statement fidelity: pending.
- G6 axiom audit and kernel acceptance: pending.
- G7 independent replay: pending.

If any candidate mathematical source changes during repair, preserve this baseline, review the diff, and regenerate the manifest at the repaired commit before accepting a replay. Do not weaken statements or alter the axiom policy merely to pass compilation.

## LG-006C status

A01–A04: implementation repairs written. A05: named declaration inventory expanded; independent exported-object checker remains outstanding. Regression suite includes positive and negative fixtures for computation output, paths, axiom logs and commit/source identity. Local repository clone was attempted but DNS/network access to GitHub failed; no regression pass or Lean build is claimed. A06–A11 remain registered in STATIC-AUDIT.md. A09/A10 require separate statement coverage work; A11 limits Table 1 agreement to consistency of the proposed combinatorial model. Mathematical candidate source remains frozen. Acceptance PENDING.
