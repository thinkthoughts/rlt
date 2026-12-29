# RLT-RH-001 — independent acceptance (S6)

**Date:** 2026-12-29  
**Verdict:** **ACCEPTED — SCOPE-QUALIFIED (formal correspondence and independent replay only).**  
**Full RLT-RV assurance:** DEFERRED / NOT ASSESSED.  
**Operator:** Dan Hawkley (VPS); independent evidence review and supplementary coverage-check design assisted by ChatGPT (OpenAI). The developer companion, replay and audit tooling were authored with Claude (Anthropic). The replay record retains the developer runner's AI-assistance field; the operator and review roles are disclosed here. Both replays share Lean's elaborator, exporter and Mathlib dependencies.

## Frozen subject

- Registration: [`d737f9d`](https://github.com/thinkthoughts/rlt/commit/d737f9d9585041fbc6d148c4f1fb8b18611faf06).
- Candidate: [`e558a76`](https://github.com/thinkthoughts/rlt/commit/e558a7640abb811b8ea940d86c0dd0340ba32cf3).
- Developer report and evidence: [`5d63de7`](https://github.com/thinkthoughts/rlt/commit/5d63de7e78f6825aa19b45086c1854c2af28e185).
- Source of record: v2, *A Structural Reformulation of the Riemann Hypothesis via Invariance and Projection*; historical v1 preserved.
- Lean 4.37.1, Mathlib `58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf`.

Accepted statement:

```lean
theorem R3 : Z = left5 Z ↔ RiemannHypothesis :=
  R4 riemannZeta zeta_N1 zeta_N2
```

The right-hand constant is Mathlib's `RiemannHypothesis` from `Mathlib.NumberTheory.LSeries.RiemannZeta`. The result **does not prove or assume RH**. The paper's definitions are local to this correspondence. The reviewer inspected the frozen challenge against the manuscript, the companion's definitions and proofs, and the declaration-level audit and replay code. R4 is a general bridge whose audited closure excludes the zeta function and RH; R3 applies it to zeta using the two registered Mathlib zero-location results. The accepted axioms are propext, Classical.choice and Quot.sound, checked by statement in this companion's audit. No RLT kernel expansion is accepted or required.

## Independent execution and evidence

The operator performed the replay from the clean detached candidate on Linux x86_64 with 31 GiB RAM, using Python 3.11.0rc1 (the installed interpreter, disclosed), Lean 4.37.1 and the registered checker source pins. Native build, audit, challenge and control stages exited 0. The replay log ends with 33/33 amended controls, zero deviations, evidence PASS and audit PASS. The uploaded archive was inspected independently of the developer's evidence checker.

Archive: `RLT-RH-001-vps-acceptance.tar.gz` (1,341,963 bytes).  
SHA-256: `a7bea9a101bf06a4db62f54923492225f48dcf4e1d14d95d06a3d850b50bc6c4`.  
The archive is retained by the operator; this record publishes its identity and reviewed result, not the archive contents.

All 49 evidence-manifest entries verify. All eight export-digest entries, all 12 theorem statements and their metadata, target identity, axiom statements and all 33 control outcomes in the VPS RECORD.json agree exactly with the frozen developer RECORD.json. Six locally generated export digests were also supplied in the reviewer digest list; the underlying large exports are retained on the VPS and not included in the uploaded archive.

| Export | SHA-256 |
|---|---|
| Challenge | `9f1676b8fcf1467422d72c940c502a821dc4e86dc4e31a2068457cfdd11075f1` |
| Solution | `54820538cbf2329ec500f0637fb181f942cc96381c24dd49a48ff77e869a25e1` |
| Controls | `2a79bf74f8ca5e14f9156921cf2c76bc0577d6c94ab6cee7100aaf5ccda87b09` |
| Submissions | `46def037c6c59c1e0d7a71a428894a7ee3f90fc848257e8c0a315afa91c5c713` |

Checker executable digests recorded in the VPS evidence:
- OxiLean: `47b474c3382e9366913acceb156f98a445f1d21a8a84948ebb689001b4757575`.
- Pinned Nanoda: `ddd38910c8291cd495b416665e4abfb320fe56761473ebe3c8309250be1ecd1c` (source `7aa17cf6d5aca6a298db935f5a317076db2d1e25`; provenance in archive).

| Export | OxiLean verified records | Nanoda verified declarations |
|---|---:|---:|
| Solution | 59,745 | 61,897 |
| Controls | 59,899 | 62,053 |
| Submissions | 59,763 | 61,915 |

All three OxiLean raw report inputs match their registered export digests and contain zero rejected or unsupported records. The Nanoda raw streams in the uploaded archive were separately counted by name and kind; every emitted entry is unique and verified. The checker accepts the planted submissions as kernel-valid where expected; that is not acceptance of those submissions as correspondence proofs.

## Supplementary reviewer coverage check

The developer runner derives Nanoda's expected count from the checker output. To address that limitation, a separate reviewer script was run by the VPS operator on the retained exports and raw Nanoda streams. It reconstructed the declaration roster from NDJSON, then compared a multiset of (rendered name, kind) with every raw verdict. The operator supplied terminal results; the uploaded archive independently confirms the observed unique counts and verdicts, but does not contain the exports for rerunning the roster comparison off the VPS.

| Export | Expected | Observed | Missing | Extra | Duplicates | Ambiguous | Nonverified |
|---|---:|---:|---:|---:|---:|---:|---:|
| Solution | 61,897 | 61,897 | 0 | 0 | 0 | 0 | 0 |
| Controls | 62,053 | 62,053 | 0 | 0 | 0 | 0 | 0 |
| Submissions | 61,915 | 61,915 | 0 | 0 | 0 | 0 | 0 |

185,865 declaration verdicts across the three exports (not distinct theorems). This is supplementary evidence for those inputs, not a general proof of checker completeness.

Reproduce this check, independently of the developer audit, from the VPS replay workspace:

```python
import collections, gzip, json
from pathlib import Path

w = Path(".")
for role in ("solution", "controls", "submissions"):
    names = {0: ""}
    expected, observed = collections.Counter(), collections.Counter()
    with (w / "work" / (role + ".ndjson")).open() as f:
        for line in f:
            d = json.loads(line)
            if "in" in d:
                if "str" in d:
                    p, s = d["str"]["pre"], d["str"]["str"]
                    if not s or "." in s:
                        s = "«" + s + "»"
                else:
                    p, s = d["num"]["pre"], str(d["num"]["i"])
                names[d["in"]] = (names[p] + "." if p else "") + s
            elif "inductive" in d:
                for field, kind in (("types", "inductive"),
                                    ("ctors", "ctor"), ("recs", "recursor")):
                    for x in d["inductive"][field]:
                        expected[(names[x["name"]], kind)] += 1
            else:
                for kind in ("axiom", "quot", "thm", "def", "opaque"):
                    if kind in d:
                        expected[(names[d[kind]["name"]], kind)] += 1
    with gzip.open(w / "evidence/raw" /
                   ("nanoda-pinned-" + role + ".jsonl.gz"), "rt") as f:
        for line in f:
            if line.lstrip().startswith("{"):
                d = json.loads(line)
                assert d["verdict"] == "verified"
                observed[(d["name"], d["kind"])] += 1
    assert expected == observed
    assert all(n == 1 for n in expected.values())
    print(role, len(expected), "COVERAGE PASS")
```

## Adjudication and retained limits

- Amendment 001 and Addenda 001A/001B are accepted with their chronology and disclosures intact. M02 uses the explicitly amended definition-shadowing fixture; it does not establish RH. R01's clean-axiom control is only a proxy on a true elementary statement, not a test involving an actual RH proof. Developer run 1's 17/33 result and all runner repairs remain in the record.
- OxiLean strict comparison remains **FAIL / NOT ESTABLISHED**, exit 3. The binder audit reports five records differing only in generated bound-variable names, with no differences beyond binders; Lean comparator reports successful statement and axiom checks. The supplementary strict verdict is not converted into PASS.
- The deliberately stopped OxiLean run remains **BLOCKED**. Its expected outcome is not a proof-check success.
- A04 and A05: the accepted RLT-RV adapter again reports VERIFIED_PASS for the planted defects; the companion audit refuses them. The full export was not accepted through the RLT-RV adapter in this replay. The developer reported the earlier adapter memory failure. RV-DEV-017 and RV-DEV-018, and remaining applicable assurance gates, stay open; no full RLT-RV dependency or axiom-identity assurance is asserted.
- The developer audit is not a general independently validated checker; literal-dependency and record-name representations must not be treated as complete adversarial assurance. The same Lean elaborator and exporter are shared by all replay engines. The supplementary comparator was run without its sandbox, as disclosed.
- Existing RLT regression 414/414 is developer evidence; the full RLT verify script and regression suite were not independently rerun in this VPS replay. No external RH proof was used or replayed.

## Disposition

S6 accepts the exact correspondence and the independently reproduced, amended controls within this scope. The original candidate, registration, developer evidence, and RLT kernel remain unchanged. Separate approval is required for S7 (registry changes, merging and public-site wording). No claim is made that either side of the accepted equivalence is true.
