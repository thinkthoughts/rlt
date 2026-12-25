# RLT-EXT-001C — Independent Adversarial Evidence-Boundary Review

**Subject.** `thinkthoughts/rlt` branch `rlt-ext-001`, candidate `5b6495fa53311bf798fb534a32f8d0295c1b3593` (implementation `3e5165de953f386beff2278dae94756fbb5d7e1a`, baseline `58f1d40b3e07fb0e2681e5208da319a1f388a7ce`), confirmed with `git ls-remote` on 2026-12-06.

**Mode.** Read-only. The candidate checkout was not modified. No commit, no push, no PR, no merge, no status promotion. Every probe ran in a scratch root under `/home/claude/review/scratch/`, holding a copy of `external/` and `scripts/check-external.py`. The remaining output comparison wrote only to `target/` (git-ignored), as the repository's comparison scripts do.

**Independence note.** The same assistant system that authored RLT-EXT-001 carried out this review, in a separate session pass, against the pushed candidate. That does not meet the RLT FRO meaning of independent review. Treat this as an adversarial self-audit, and give the findings to the independent RLT reviewer as inputs.

**Context.** The operator reports that the VPS replay of `5b6495fa` passed every registered gate, including the full Cargo regression with Lean 4.34.0-rc2 (exit 0). This review takes that as a **reported** result: no transcript was supplied here.

---

## 0. Verdict

**Four acceptance-blocking defects (B1–B4).** Each lets a record that contradicts its own pinned evidence, or that promotes a status without the required evidence, validate CONSISTENT with exit 0. Two of the brief's required adversarial cases, 4 (disallowed axiom) and 9 (unsupported promotion), can be bypassed by small edits to a record. The committed tests pass because the pilot records happen to declare the levels and fields that trigger the checks.

The kernel and native-authority boundary **holds**: no probe made an external record reach `rlt check`, citation, axiom registration, `explain`, `deps` or `compose`. Preservation, the regression and the report's hashes are confirmed (§2).

Recommendation: RLT-EXT-001 should stay **PENDING**. B1–B4 are fixable inside `cli/src/external.rs` without touching any trusted path. Each fix should come with the probe in §7 as a new negative test.

| ID | Priority | Finding | Probe | Rust | Python cross-check |
|---|---|---|---|---|---|
| B1 | **Blocking** | Rechecks run only when a gate *claims* `rechecked`; contradicting committed evidence is never read | P1, P3 | CONSISTENT, 0 | FAIL (catches it) |
| B2 | **Blocking** | Upstream `merged` with any pinned file as the "maintainer decision", date unvalidated | P10 | CONSISTENT, 0 | PASS |
| B3 | **Blocking** | `reproduced` can be self-attested: transcript role unchecked and content unread; "regenerated" hashes are compared with themselves | P4 | CONSISTENT, 0 | PASS |
| B4 | **Blocking** | Axiom policy is set by the record: `allowed_axioms` may include `sorryAx` | P2 | CONSISTENT, 0 | PASS |
| H1 | High | Acceptance requirements and gate independence are chosen by the record | P8, P9 | CONSISTENT, 0 | PASS |
| H2 | High | The missing-tool rule depends on self-declaration; deleting the declaration evades it; `void_reason` on a `pass` gate is ignored | P16 | CONSISTENT, 0 | PASS |
| H3 | High | Cross-record substitution: duplicate record ids; repository, research spec and baseline are not bound to the evidence | P5, P6 | CONSISTENT, 0 (list exit 0) | PASS (incl. `--git`) |
| H4 | High | Output-comparison procedure: not a registered gate; the session loop was not committed; the report misstates the generated-tree condition; stdout-only comparison in `compare-reports.sh` | §5 | — | — |
| M1 | Medium | `formal_statement: rechecked` can rest on declaration names alone | P11 | CONSISTENT, 0 | PASS |
| M2 | Medium | Schema, runtime and Python cross-check disagree on the same bytes (gate ids, YAML 1.1 dates, junk lines); the drift test covers only part of the vocabulary | P13, P14, P15 | see §6 | see §6 |
| M3 | Medium | `committed` gates may cite unrelated artifacts (role unchecked) | P12 | CONSISTENT, 0 | PASS |
| L1 | Low | Preservation gate enforces only listed paths; existing `cli/tests/*.rs`, `scripts/`, `docs/` are reported, not enforced | §5.4 | — | — |
| L2 | Low | Fail-closed edge cases: Lean names containing `'`; a stray non-YAML file in `external/records/` makes `list` exit 2; TOCTOU between path walk and read; gate-id error message shows the lower-cased id | §8 | — | — |

---

## 1. Reproduction

```sh
# candidate and tools
git clone https://github.com/thinkthoughts/rlt && cd rlt && git checkout 5b6495fa53311bf798fb534a32f8d0295c1b3593
cargo build --release                      # binary SHA-256 8acdfb1aa40d1be2633e1bed5df6fca79d13473b2b4b6da01ee08e355bc275ef here
# probes (Appendix A: probe.sh). Each line: fresh scratch copy, one mutation, both validators.
REPO=$PWD bash -c 'source probe.sh; r=$(fresh B0); run B0 $r external/records/floatspec-rlt-fp-001c.yaml'
# remaining output comparison (Appendix B: compare-remaining.sh), baseline binary on a baseline tree
compare-remaining.sh OLD_RLT OLD_ROOT NEW_RLT NEW_ROOT
```

Binaries used: baseline `da49aee185bba74f…` (built from `58f1d40`; equal to the binary recorded for `fca6da9` in `docs/RLT-DEF-001a-AUDIT.md`, line 253), candidate `8acdfb1aa40d1be2…`. Each probe's full mutation is in Appendix A. Controls B0c and B0d (unmodified records in scratch) return CONSISTENT, 0 and Python PASS.

## 2. Confirmed (claims that held)

| Claim | Check | Result |
|---|---|---|
| Candidate and implementation commits | `git rev-parse HEAD HEAD~1`; `git ls-remote origin` | `5b6495fa…`, `3e5165de…`; `main` still `58f1d40` |
| `kernel/`, `syntax/` preserved | `git rev-parse 58f1d40:kernel HEAD:kernel` (and `syntax`) | `163bc224…`, `2a4f5d12…` in both |
| File-listing hash of `kernel/`+`syntax/` | `find … | sort | xargs sha256sum | sha256sum` | `b8dcdd63…` as reported |
| Only two existing files change | `git diff --name-status 58f1d40 HEAD` | `M cli/src/lib.rs` (+3), `M cli/src/main.rs` (+14); everything else `A` |
| Evidence counts | `find external/evidence/floatspec/<commit> -type f` | 15 and 6, as reported |
| Test count | `grep -c '#\[test\]' cli/tests/external.rs` | 45 |
| Native authority boundary | `n11c` (citation, axiom set, `explain`, `deps`) and source reading | holds: external records reach no native path |
| Path discipline | `n10a`–`n10f` plus reading `evidence_file` (`cli/src/external.rs:1141`) | holds (traversal and symbolic links refused at every component) |

## 3. Acceptance-blocking findings

### B1 — Evidence is checked only at the level a gate claims
**Source.** `cli/src/external.rs:1429`: `if g.level == "rechecked" && RECHECKABLE.contains(…) { recheck(r, g, v); }`. A gate at `committed` or `reported` whose cited, verified artifact contradicts its `result: pass` is never parsed.

**P1.** In the 001C record, set `G-AX` to `level: committed`. Inject `sorryAx` into `reference/axioms.txt` for `RLTFP001C.C06_round_sub_eq` and re-pin it. Add `sorryAx` to that item's `axioms`. Result: **CONSISTENT, exit 0**. The record still shows `research_acceptance: accepted` and `proof_kernel_verification: reported`. The Python cross-check reports 1 failure.

**P3.** Set `G-DECL`, `G-AX` and `G-STMT` to `committed`, set `formal_statement` to `committed`, and substitute `RLTFP001C.C05_sterbenz_rounded_operands` → `…_weak` in the record. Result: **CONSISTENT, exit 0**. Python: 3 failures.

**Effect.** Adversarial cases 3 and 4 (`n03`, `n04a`, `n04b`) pass only because the pilot declares `rechecked`. A record author can lower the level to avoid the check while the contradicting bytes stay pinned and on display. The spec's statement that CONSISTENT means "every recheck the validator performs agrees" is true but empty when no recheck is performed.

**Remedy.** Whenever the evidence a recheck needs is pinned and verified, run every applicable recheck, whatever the claimed level. The level should decide only how far a claim can be promoted, never whether contradicting evidence is read. Add P1 and P3 as tests.

### B2 — Upstream promotion with an arbitrary "decision" artifact
**Source.** `cli/src/external.rs:948` parses `maintainer_decision {actor, date, artifact}` with no date format and no role constraint. `:1644–1645` only requires the artifact to be verified.

**P10.** In the 001D record: `status: merged`, `maintainer_decision: {actor: anyone, date: whenever, artifact: changelog}`. Result: **CONSISTENT, exit 0**, and `list` shows `upstream merged`. The pinned file is the author's own CHANGELOG, from the commit under review.

**Effect.** Required case 9 (unsupported promotion to accepted status) can be defeated with one line. Upstream maintainer authority is exactly the dimension the brief keeps separate.

**Remedy.**
- Require `role: decision` and a valid date.
- Require the decision artifact to lie outside the source commit's evidence root, for example under an `external/evidence/<upstream-slug>/decisions/` path.
- Require `merged` to name the upstream merge commit (full SHA), with the merge observed by `git ls-remote`/`merge-base` evidence.
- Until then, refuse `accepted` and `merged` outright, as `RECORDABLE_STATUS` does for physical `supported`.

### B3 — `reproduced` is self-attestable
**Source.** `check_reproduced`, `cli/src/external.rs:1684–1745`:
- The transcript only has to be *some* verified artifact (`:1717–1721`). Its role and content are never examined.
- `regenerated[].sha256` is compared with the **reference artifact's own hash** (`:1736–1745`). A record can only pass this by copying the reference hash, so the comparison carries no information.
- `independence` is a self-declared field (see H1).

**P4.** Add `replays: [{id: R-VPS, operator: anyone, environment: unspecified, transcript: manifest, regenerated: <the four reference hashes copied from the record>}]`, set `G-VPS` to `level: reproduced`, and set `executable_reproduction: reproduced`. Result: **CONSISTENT, exit 0**. `MANIFEST.yaml`, the author's own file, serves as the "transcript".

**Effect.** The top evidence level can be asserted without any regenerated evidence. This is pressing now: the VPS replay has passed, and the natural next step is to record it as `reproduced`. The current mechanism cannot tell a real transcript from any pinned file.

**Remedy.**
- Require the transcript to have `role: transcript` and to live under a replay-specific evidence root, separate from the source commit's root.
- Parse the transcript for the regenerated hashes rather than taking them from the record. For example, require the transcript to include `sha256sum` output of the regenerated `.build/evidence` files, and compare those values with the references.
- Record the operator's environment identity, and cap the level at `reported` while the transcript is unsigned (see §4).

### B4 — The axiom policy belongs to the record
**Source.** `cli/src/external.rs:695` reads `allowed_axioms` from the record. The axiom check (`:1993`) only tests membership in that record-chosen set.

**P2.** Add `sorryAx` to `allowed_axioms`, inject `sorryAx` into the evidence (re-pinned) and the record. Result: **CONSISTENT, exit 0**, with `G-AX` rechecked as "31 of 31 declarations within {…, sorryAx}". Python: PASS.

**Effect.** Case 4 holds only against the record's own policy. The policy is displayed, but the verdict line and `list` say CONSISTENT without qualification.

**Remedy.** Add a registry-level policy, pinned in the binary like `PINNED_AXIOM_SETS`:
- refuse `sorryAx`, `Lean.ofReduceBool`, `Lean.trustCompiler` and any axiom outside a registered external allowlist, for example `{propext, Classical.choice, Quot.sound}`;
- or record a non-standard policy as a separately reported dimension that blocks acceptance.

## 4. Transcript authenticity limitations

1. **No attestation of any kind.** Operators, dates, environments, tool observations and `independence` are strings. `provenance.authenticated: true` is refused (`cli/src/external.rs:1287`), which is correct. However, nothing distinguishes a transcript produced on the VPS from one typed by hand.
2. **The VPS result reached this review as a sentence.** "Passed every registered gate, exit 0" is `reported` evidence from the RLT FRO operator. Pinning the VPS transcript (001C obligation O1) would add bytes, not authenticity.
3. **Upstream commits are SSH-signed; the registry checks no signature.** A key-registry check would be the first real provenance mechanism. Until one exists, `reproduced` should mean "an independent operator's transcript is pinned and its hashes agree", and should be labelled unauthenticated in every report line.
4. **The registered gate set does not include the output comparison** (§5), so "every registered gate passed" says nothing about byte equality of existing command output.
5. **Dates are unchecked against anything.** A gate dated before its source commit validates.

## 5. Output-comparison procedure audit

### 5.1 What `docs/RLT-EXT-001-REPORT.md` §3.4 rests on
| Part | Procedure | Status |
|---|---|---|
| `check` of committed `.rlt` outside `tests/`, `prove` of goals, `explain` text/JSON | `scripts/compare-reports-def001a.sh` (committed) | completed in the session, 0 differences |
| 259 commands (`validate`, `rp`, `points`, `residues`, `chem`, `written`, `definitions`, `check` of `tests/{accept,reject}` and `tests/m3*/{accept,reject}`, `lean`) | **an uncommitted shell loop** in the authoring session | 0 differences; **not reproducible from the repository** |
| `compose compose/h45.yaml`, `deps --verify-lib` | session commands | 0 differences |
| per-entry `deps` (159 × text/JSON), `deps --verify-lib --format json`, `scripts/compare-reports.sh` (2846 proof files under `tests/`) | — | **not completed** in the session; **completed in this review, 0 differences** (§5.3) |

### 5.2 Defects in the procedure and report
1. **Not a registered gate.** `scripts/verify-ext-001.sh` contains no comparison step (`grep -n compare scripts/verify-ext-001.sh` finds nothing). The VPS replay of "every registered gate" therefore did not re-run any output comparison.
2. **Factual error in the report.** `docs/RLT-EXT-001-REPORT.md:87` says the generated certificate trees "were not materialized". In fact both trees held the git-ignored generated trees when the comparison ran: `tests/rlt006/gen` (630), `tests/rlt007s1/gen` (44), `tests/rlt007s4/gen` (1485), each written by that tree's own `cargo test`. `diff -rq` shows them identical between the trees. The caveat should be replaced with this observation. Its practical effect was conservative (it understated coverage), but it is still an inaccurate record.
3. **`scripts/compare-reports.sh` compares stdout and exit status only.** Its `check` loop does not redirect stderr, unlike `compare-reports-def001a.sh`'s `same()`. A change that only affects stderr would be invisible. This is pre-existing and out of EXT-001's scope, but it bounds what "0 differ" means.
4. **The file list is the old tree's** (`compare-reports.sh`). Inputs added by a candidate are not compared. Here that is harmless: EXT-001 adds no `.rlt`, goal, statement, library or bundle file.
5. **Different roots per binary.** Each binary runs on its own tree. That is the intended design. It means outputs containing absolute paths would differ; none did.

### 5.3 Completion run in this review
`compare-remaining.sh` (Appendix B) re-runs exactly the sections that did not finish, with the committed scripts' comparison rule. Baseline binary `da49aee1…` on a baseline tree against candidate `8acdfb1a…` on the candidate tree, with the generated trees present and identical in both:

```
extended (remaining): 321 compared, 0 differ     # 159 deps × text/JSON, deps --verify-lib × text/JSON, compose compose/h45.yaml
proof files: 2846 compared, 0 differ             # scripts/compare-reports.sh, every tests/**/*.rlt incl. generated
same: rlt validate | rp math0 | rp math5 | rp math29 | points ×2 | residues | chem ×2 | lean tests/accept/*.rlt
differences: 0
exit 0
```

Together with the sections completed in the authoring session, the whole `compare-reports-def001a.sh` scope is now covered with **0 differences**. This combined result is still workspace evidence (`reported` in registry terms), not part of the VPS gate set.

### 5.4 Preservation gate scope (L1)
`scripts/verify-ext-001.sh:43–47` enforces tree-id equality for a fixed list. All listed paths exist at both commits, so none is silently skipped. Existing `cli/tests/*.rs` (22 files), `cli/tests/fixtures`, `scripts/`, `docs/` and `README.md` are not in the list. They are unchanged (the `--name-status` listing shows only `A` plus the two `M` lines), but the gate only *prints* that listing. A gate asserting "no `M` or `D` outside `cli/src/lib.rs`, `cli/src/main.rs`" would enforce it.

## 6. Schema and runtime validator agreement (M2)

Three implementations read records:
- the Rust runtime (authoritative);
- the JSON schema (`external/schema/rlt-external-1.schema.json`);
- the Python cross-check (`scripts/check-external.py`, PyYAML plus optional `jsonschema`).

| Probe | Input | Rust | Schema / Python | Cause |
|---|---|---|---|---|
| P13 | gate id `G SPEC` | MALFORMED (`:789`, `plain_id`) | schema accepts (gate `id` is a bare string); Python PASS | schema lacks the id pattern |
| P14 | unquoted `date: 2026-12-06` in `source.observed` | CONSISTENT (yaml-rust2: string) | Python FAIL (PyYAML resolves a YAML 1.1 `date`; schema wants a string) | YAML 1.1 vs 1.2 scalar resolution |
| P15 | stray line before the first axiom report (re-pinned) | MISMATCHED (strict grammar) | Python PASS (counts matches only) | different grammars |
| — | artifact `path: ../x` | MALFORMED | schema accepts (no pattern); Python refuses at read | schema lacks the path rule |
| — | duplicate YAML key | MALFORMED (yaml-rust2) | PyYAML keeps the last value silently | loader behaviour |
| — | `maintainer_decision.date` | any string (B2) | any string | both too weak |

`p6_schema_matches_validator_vocabulary` (`cli/tests/external.rs:789`) checks:
- top-level keys and required fields;
- gate kind, result and level enums;
- artifact roles;
- dimension names;
- evidence statuses.

It does not check nested property sets, the gate id pattern, the `physical`, `research` and `upstream` status enums, `independence` or tool observations. Agreement elsewhere relies on manual review.

**Remedy.**
- Add the gate-id and artifact-path patterns to the schema.
- Use a YAML 1.2 loader in Python, or reject non-string scalars before validation.
- Make the Python axiom grammar refuse unparsed lines.
- Extend the drift test to walk every `properties` object.

## 7. Further findings

**H1 — Acceptance policy and independence are chosen by the record** (`:1580–1583`).
- P8 drops `independent-replay` from `requires` and keeps only `G-REVIEW`: CONSISTENT.
- P9 relabels the author's workspace replay `G-WS` as `independence: independent`, uses it as the `independent-replay` basis and adds an obligation reference: CONSISTENT.
- The "open obligation" safeguard (§6.3 of the spec) is satisfied by any obligation that names the gate.
- *Remedy:* a registry-level acceptance policy per authority (for example, RLT FRO requires `independent-replay` and `rlt-review`); a cross-check that `independence: independent` gates have `reported_by` distinct from the source's authoring party.

**H2 — The missing-tool rule is opt-in** (`:1376`).
- P16 changes the 001D `G-HYG-1` to `result: pass` and deletes its `required_tools` line, while its `void_reason` remains. Result: CONSISTENT.
- *Remedy:* require `required_tools` for `source-hygiene`, `build`, `replay` and `axiom-policy` gates; cap `pass` with `unrecorded` tools at `reported`; refuse `void_reason` on a non-void gate.

**H3 — Cross-record evidence substitution.**
- P5 copies the 001C record to `floatspec-rlt-fp-001e.yaml` with `research_spec.id: RLT-FP-001E` and the **same** record id. Both validate, and `list` shows two `ext.floatspec.rlt-fp-001c` lines with exit 0.
- P6 sets `source.repository` to `https://github.com/example/unrelated` and the baseline to forty zeros. Result: CONSISTENT, and `check-external.py --git` also PASS. Commit SHA-1 binds content, but nothing binds the repository URL, the evidence slug, the research spec or the baseline.
- *Remedy:*
  - `list` refuses duplicate ids and requires the file name to equal the id.
  - Bind the slug to the repository in a pinned slug table.
  - Have `--git` check that the clone's `remote.origin.url` matches `source.repository` and that `baseline` is an ancestor (`git merge-base --is-ancestor`).
  - Refuse two records with the same `(repository, commit, research_spec)` unless they are explicitly linked.

**M1 — `formal_statement: rechecked` from names alone.** P11 sets the basis to `[G-DECL]`: CONSISTENT. A declaration-set match identifies *names*, not *statements*. *Remedy:* require a `statement-record` basis gate for any `formal_statement` status above `committed`, and report "k of n statements pinned" in the dimension line.

**M3 — Gate artifacts are not role-checked.** P12 points `G-SPEC` (kind `specification`) at the Lake manifest: CONSISTENT. *Remedy:* a kind-to-role table (for example, `specification` gates need `specification` artifacts).

## 8. Low-priority observations (fail closed)

- `parse_axiom_report` (`:1046`, `:1065`) and the Python R6 expression both stop the name at the first `'`. A Lean name such as `foo'` would make a correct report MISMATCHED.
- A non-YAML file in `external/records/` makes `rlt external list` exit 2 (P17). This is acceptable, but should be documented.
- `evidence_file` checks the path and then `std::fs::read` opens it (`:1141`, `:1333`). A swap between the two is a time-of-check/time-of-use window, the same pattern as `citation_path`.
- The gate-id error prints the lower-cased id (`"g spec"`, from `:789`), not the id as written.
- Open findings never affect the verdict. This is by design, and should be stated in the spec's verdict table.

## 9. Evidence consistency, mathematical correctness and independent reproduction

| Property | What would establish it | What EXT-001 establishes today |
|---|---|---|
| **Evidence consistency** | pinned bytes unchanged; records internally coherent; rechecks agree | **Partly**: hashes and path discipline hold; coherence is defeated by B1–B4, H1–H3 |
| **Mathematical correctness** of FloatSpec statements | Lean's kernel accepting the declarations under the stated axioms, plus fidelity of the statements to the written specification | **Nothing directly.** The registry re-parses Lean *output*. Kernel acceptance is reported by two replays (author workspace; operator VPS). Statement fidelity is an RLT review judgment recorded as a reported gate |
| **Independent reproduction** | an operator distinct from the author re-executes the pinned replay and produces authenticated output that matches the references | **Reported only.** The VPS replay is attributed to the operator; no transcript is pinned; and if one were pinned, B3 shows the validator could not tell it from any other file |

A CONSISTENT verdict should be read as "the record and its pinned bytes agree, within the checks actually run". After B1, B4 and B3 are fixed, it can be read as "no pinned evidence contradicts the record, the axiom policy is the registry's, and `reproduced` means transcript-derived hashes". It cannot speak to mathematical truth or authenticated provenance at any point.

## 10. Recommended disposition

1. Keep RLT-EXT-001 **PENDING**.
2. Fix B1–B4 in `cli/src/external.rs`, with P1, P2, P3, P4 and P10 as new negative tests.
3. Address H1–H3, or narrow the spec's wording to what the validator enforces.
4. Correct `docs/RLT-EXT-001-REPORT.md:87`; commit the comparison loop and add a comparison gate (§5) to `scripts/verify-ext-001.sh`.
5. Re-run the VPS replay on the revised candidate, then an independent RLT review.
6. Only after that, pin the VPS transcript (001C O1) under the strengthened `reproduced` rules.

---

## Appendix A — `probe.sh` and the probe mutations

Helper library (`probe.sh`), the full probe sequence (`probes-all.sh`), and its output (`probes-all.out`, reproduced in §0 and §7) are delivered alongside this review. Run: `REPO=/path/to/rlt FLOATSPEC=/path/to/FloatSpec-clone bash probes-all.sh`. Every probe copies `external/` and `scripts/check-external.py` into `scratch/<probe>/`, applies one literal edit (asserting that the original text is present), re-pins evidence where noted, and runs `rlt --root SCRATCH external validate` and `python3 scripts/check-external.py`.

```sh
#!/usr/bin/env bash
# RLT-EXT-001C probes. Read-only with respect to the candidate checkout:
# each probe copies external/ and scripts/check-external.py into a fresh
# scratch root, applies one mutation (python edit), and runs both validators.
set -u
REPO=${REPO:-/home/claude/rlt}
RLT=$REPO/target/release/rlt
OUT=/home/claude/review/scratch
C=external/records/floatspec-rlt-fp-001c.yaml
D=external/records/floatspec-rlt-fp-001d.yaml
EVC=external/evidence/floatspec/1511f2b5ef3e5354533ca2691c55802df9e70433/research/rlt-fp-001c
fresh(){ rm -rf "$OUT/$1"; mkdir -p "$OUT/$1/scripts"; cp -r "$REPO/external" "$OUT/$1/"; cp "$REPO/scripts/check-external.py" "$OUT/$1/scripts/"; echo "$OUT/$1"; }
# ed ROOT FILE FROM TO : literal one-time replace, must match
ed(){ python3 - "$@" <<'P'
import sys; r,f,a,b=sys.argv[1:5]; p=f"{r}/{f}"; s=open(p,encoding='utf-8').read()
assert a in s, (f,a); open(p,'w',encoding='utf-8').write(s.replace(a,b,1))
P
}
# repin ROOT RECORD EVFILE FROM TO : edit evidence bytes and update the record's pin
repin(){ python3 - "$@" <<'P'
import sys,hashlib; r,rec,f,a,b=sys.argv[1:6]; p=f"{r}/{f}"; old=open(p,'rb').read(); s=old.decode()
assert a in s,(f,a); new=s.replace(a,b,1).encode(); open(p,'wb').write(new)
q=f"{r}/{rec}"; t=open(q).read(); h=hashlib.sha256(old).hexdigest(); assert h in t; open(q,'w').write(t.replace(h,hashlib.sha256(new).hexdigest()))
P
}
run(){ local name=$1 root=$2 rec=$3; local v; v=$("$RLT" --root "$root" external validate "$rec" 2>&1); local e=$?
  local py; py=$(cd "$root" && python3 scripts/check-external.py "$rec" 2>&1 | tail -1); local pe=$?
  printf '%-6s rust=%-11s exit=%s  python=%s\n' "$name" "$(echo "$v" | sed -n 's/^verdict *\([A-Z]*\).*/\1/p')" "$e" "$py"
  echo "$v" | grep '^finding' | sed 's/^/         /' | cut -c1-230; }
```

```sh
#!/usr/bin/env bash
# RLT-EXT-001C: every probe of the review, in order. Read-only on $REPO.
# usage: REPO=/path/to/rlt-checkout bash probes-all.sh
cd "$(dirname "$0")"; source ./probe.sh
G(){ printf '  - id: %s\n    kind: %s\n    result: pass\n    level: %s' "$1" "$2" "$3"; }
AXOK="'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]"
AXBAD="'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]"
ITOK="    - name: RLTFP001C.C06_round_sub_eq
      origin: research
      axioms: [propext, Classical.choice, Quot.sound]"
ITBAD="${ITOK/propext,/propext, sorryAx,}"
r=$(fresh B0); run B0c $r $C; run B0d $r $D
r=$(fresh P1); ed $r $C "$(G G-AX axiom-policy rechecked)" "$(G G-AX axiom-policy committed)"; repin $r $C $EVC/reference/axioms.txt "$AXOK" "$AXBAD"; ed $r $C "$ITOK" "$ITBAD"; run P1 $r $C
r=$(fresh P2); ed $r $C "allowed_axioms: [propext, Classical.choice, Quot.sound]" "allowed_axioms: [propext, Classical.choice, Quot.sound, sorryAx]"; repin $r $C $EVC/reference/axioms.txt "$AXOK" "$AXBAD"; ed $r $C "$ITOK" "$ITBAD"; run P2 $r $C
r=$(fresh P3); for gk in G-DECL:declaration-set G-AX:axiom-policy G-STMT:statement-record; do ed $r $C "$(G ${gk%%:*} ${gk#*:} rechecked)" "$(G ${gk%%:*} ${gk#*:} committed)"; done
ed $r $C "  formal_statement:
    status: rechecked" "  formal_statement:
    status: committed"; ed $r $C "name: RLTFP001C.C05_sterbenz_rounded_operands" "name: RLTFP001C.C05_sterbenz_rounded_operands_weak"; run P3 $r $C
r=$(fresh P4); python3 - $r <<'P'
import sys,re; p=sys.argv[1]+"/external/records/floatspec-rlt-fp-001c.yaml"; s=open(p).read()
h={i:x for i,x in re.findall(r'  - id: (\S+)\n(?:    .*\n)*?    sha256: "([0-9a-f]{64})"',s)}
rep="replays:\n  - id: R-VPS\n    operator: anyone\n    environment: unspecified\n    date: \"2026-12-06\"\n    independence: independent\n    transcript: manifest\n    regenerated:\n"+"".join(f"      - {{artifact: {a}, sha256: \"{h[a]}\"}}\n" for a in ['statements-ref','axioms-ref','source-ref','pins-ref'])
s=s.replace("dimensions:\n",rep+"dimensions:\n",1)
s=s.replace("  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reported\n","  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reproduced\n    replay: R-VPS\n",1)
s=s.replace("  executable_reproduction:\n    status: reported","  executable_reproduction:\n    status: reproduced",1); open(p,'w').write(s)
P
run P4 $r $C
r=$(fresh P5); E=external/records/floatspec-rlt-fp-001e.yaml; cp $r/$C $r/$E; ed $r $E "  id: RLT-FP-001C" "  id: RLT-FP-001E"; run P5 $r $E; "$RLT" --root $r external list | sed 's/^/         list: /'
r=$(fresh P6); ed $r $C "  repository: https://github.com/thinkthoughts/FloatSpec" "  repository: https://github.com/example/unrelated"; ed $r $C '    commit: "158263e983ec3925e02b10f5b312498bf414e0f1"' '    commit: "0000000000000000000000000000000000000000"'; run P6 $r $C
[ -n "${FLOATSPEC:-}" ] && (cd $r && echo "         --git: $(python3 scripts/check-external.py --git "$FLOATSPEC" $C | tail -1)")
r=$(fresh P8); ed $r $C "    requires: [independent-replay, rlt-review]
    basis: [G-VPS, G-REVIEW]" "    requires: [rlt-review]
    basis: [G-REVIEW]"; run P8 $r $C
r=$(fresh P9); ed $r $C "    independence: author
    reported_by: \"RLT-FP-001C research session (MANIFEST.yaml" "    independence: independent
    reported_by: \"RLT-FP-001C research session (MANIFEST.yaml"; ed $r $C "    basis: [G-VPS, G-REVIEW]" "    basis: [G-WS, G-REVIEW]"; ed $r $C "refs: [G-VPS, G-BUILD, executable_reproduction]" "refs: [G-VPS, G-WS, G-BUILD, executable_reproduction]"; run P9 $r $C
r=$(fresh P10); ed $r $D "    status: submitted
" "    status: merged
    maintainer_decision: {actor: anyone, date: whenever, artifact: changelog}
"; run P10 $r $D
r=$(fresh P11); ed $r $C "    status: rechecked
    basis: [G-DECL, G-STMT]" "    status: rechecked
    basis: [G-DECL]"; run P11 $r $C
r=$(fresh P12); ed $r $C "    artifacts: [spec-md, assessment-md, manifest]" "    artifacts: [lake-manifest]"; run P12 $r $C
r=$(fresh P13); ed $r $C "  - id: G-SPEC" "  - id: G SPEC"; ed $r $C "    basis: [G-SPEC]" "    basis: [G SPEC]"; run P13 $r $C
r=$(fresh P14); ed $r $C '    date: "2026-12-06"
    by: RLT-EXT-001 authoring session' '    date: 2026-12-06
    by: RLT-EXT-001 authoring session'; run P14 $r $C
r=$(fresh P15); repin $r $C $EVC/reference/axioms.txt "'RLTFP001C.C01_operand_error_decomposition' depends on axioms:" "WARNING unrelated line
'RLTFP001C.C01_operand_error_decomposition' depends on axioms:"; run P15 $r $C
r=$(fresh P16); ed $r $D "    result: void
    level: reported
    independence: author
    reported_by: \"RLT-FP-001D session, as found in RLT review\"
    date: \"2026-12-06\"
    required_tools:
      - {name: rg, observed: unavailable}
" "    result: pass
    level: reported
    independence: author
    reported_by: \"RLT-FP-001D session, as found in RLT review\"
    date: \"2026-12-06\"
"; run P16 $r $D
r=$(fresh P17); echo notes > $r/external/records/README.txt; "$RLT" --root $r external list >/dev/null; echo "P17    list exit=$?"
```

## Appendix B — `compare-remaining.sh`

```sh
#!/usr/bin/env bash
# RLT-EXT-001C: completes the sections of scripts/compare-reports-def001a.sh
# that did not finish in the RLT-EXT-001 session: per-entry `deps` (text and
# json), `deps --verify-lib` (text and json), `compose` of every bundle, then
# scripts/compare-reports.sh (every tests/ proof file + record commands).
# Same comparison rule as the repository script (stdout+stderr+exit for the
# extended part; compare-reports.sh as committed).
# usage: compare-remaining.sh OLD_RLT OLD_ROOT NEW_RLT NEW_ROOT
set -uo pipefail
old_bin=$(realpath "$1"); old_root=$(cd "$2" && pwd); new_bin=$(realpath "$3"); new_root=$(cd "$4" && pwd)
old() { "$old_bin" --root "$old_root" "$@"; }
new() { "$new_bin" --root "$new_root" "$@"; }
cd "$old_root"; n=0; d=0
same() { local label=$1; shift; n=$((n+1)); local a b
  a=$(old "$@" 2>&1; echo "exit $?"); b=$(new "$@" 2>&1; echo "exit $?")
  [ "$a" = "$b" ] || { d=$((d+1)); echo "DIFF $label"; diff <(echo "$a") <(echo "$b") | head -8; }; }
for l in $(git ls-files 'lib/*.yaml' | sort); do id=$(basename "$l" .yaml); same "deps $id" deps "$id"; same "deps $id json" deps "$id" --format json; done
same "deps --verify-lib" deps --verify-lib
same "deps --verify-lib json" deps --verify-lib --format json
for b in $(git ls-files 'compose/*.yaml' | sort); do same "compose $b" compose "$b"; done
echo "extended (remaining): $n compared, $d differ"
"$new_root/scripts/compare-reports.sh" "$old_bin" "$old_root" "$new_bin" "$new_root"; base=$?
[ "$d" = 0 ] && [ "$base" = 0 ]; echo "exit $?"
```
