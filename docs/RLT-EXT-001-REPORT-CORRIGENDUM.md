# RLT-EXT-001 Report — Corrigendum

**Document corrected.** `docs/RLT-EXT-001-REPORT.md` at candidate
`5b6495fa53311bf798fb534a32f8d0295c1b3593`, section 3.4, line 87. The report
itself is preserved unchanged as historical evidence; this corrigendum
records the correction. Identified by the RLT-EXT-001C adversarial self-audit
(`verification/rlt-ext-001c/RLT-EXT-001C-REVIEW.md`, finding H4.2).

**Statement in the report.**

> Generated certificate trees (`tests/rlt006/gen` and others) were not
> materialized, so commands that read them fail identically in both trees
> (`docs/RLT-DEF-001a-AUDIT.md` H6).

**Correction.** The generated trees were present in both worktrees during the
comparison. Each tree's own `cargo test --release` run had materialized them
before the comparison started: `tests/rlt006/gen` (630 files),
`tests/rlt007s1/gen` (44) and `tests/rlt007s4/gen` (1485), in both the
baseline and the candidate worktree. `diff -rq` showed the two copies of each
tree identical. Commands reading them therefore ran on real generated
certificates, not on absent files.

**Effect on the report's conclusion.** The error understated coverage; it did
not overstate it. The comparison results reported in section 3.4 (0
differences in every completed section) stand. The sections that did not
complete in the authoring session (per-entry `deps`, `deps --verify-lib
--format json`, `scripts/compare-reports.sh`) were completed by the
RLT-EXT-001C review with 0 differences
(`verification/rlt-ext-001c/compare-remaining.out`).

**Remaining limitations of that comparison**, carried into RLT-EXT-001D:

1. it was not a registered gate: `scripts/verify-ext-001.sh` contains no
   comparison step, so the VPS replay of the EXT-001 gates did not repeat it;
2. 259 of its commands ran in an uncommitted shell loop;
3. `scripts/compare-reports.sh` compares stdout and exit status only;
4. generated-tree equality was observed with `diff -rq`, outside the
   comparison script.

RLT-EXT-001D replaces the procedure with `scripts/compare-outputs.py` and
`scripts/compare-ext-001d.sh`, which:

- hash both inventories, generated trees included, before running anything;
- capture stdout, stderr and exit status separately;
- register every command, including the former shell loop;
- fail on any mismatch or incomplete run;
- carry their own negative self-test (`docs/RLT-EXT-001D-REPORT.md`).
