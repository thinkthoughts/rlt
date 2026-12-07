# RLT-PDE-001 — Verified scientific computation

Independent source registration and numerical certificate research for LeanPDE, beginning with FloatLib and SymLean. See MANIFEST.yaml for exact source identities. The fork heads and primary dependency pins were read from GitHub; full dependency manifests remain in the pinned sources.

## Initial specifications

- F1: independently reconstruct finite binary rounding with exact rational arithmetic, including ties, subnormals, overflow and signed zero (with explicit sign metadata).
- F2: compare selected supported FloatLib operations against that oracle; distinguish executable comparisons from kernel proofs.
- S1: certify a bounded real polynomial on a closed interval using SymLean's rational and floating endpoint backends; compare theorem statements and axioms.
- S2: test invalid bounds and missing hypotheses; require rejection, not merely a printed diagnostic.
- T1: record source identity, clean build, statement fidelity, axiom inventory and independent replay.

## Trust boundaries

FloatLib's float_decide uses proved rewrites and kernel evaluation. Its native host paths and compiled code have different trust assumptions. SymLean's default certificate profile uses kernel checking; the optional fast profile introduces native evaluation axioms and is excluded from the initial acceptance gate. SymLean documents an unsafe implementation exception involving lcProof; audit selected theorem dependencies rather than assuming every declaration is axiom-free. Embedded-input hashes identify data but are not mathematical proofs.

Allowed mathematical axioms for selected proofs: propext, Classical.choice, Quot.sound. No sorryAx or native evaluation axioms. Physical validation is out of scope. No builds, tests, or independent proof replays have yet been performed by RLT.

## Reproduction

Clone each fork into a separate directory; check out the exact commit in MANIFEST.yaml; verify a clean tree and the pinned lean-toolchain and lake-manifest.json. Run lake exe cache get and lake build without lake update. For FloatLib inspect tests/verify.sh and use its independent checker option; for SymLean run bash scripts/audit.sh after the default build. Record commands, exit codes, resource limits and any incomplete runs. Do not treat cache retrieval as an independent kernel replay.

Project: https://leandojo.org/leanpde.html
