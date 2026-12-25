# RLT-EXT-001H — GitHub CI integration correction (finding H01)

**Status.** CI integration correction on branch `rlt-ext-001g-publication` (PR #25), 2026-12-08. Software acceptance and merge authorization **PENDING**. Both FloatSpec pilot records stay `pending`. The independently verified implementation stays `46df6308f71a052b5309f590ade39248f86817eb`, and the EXT-001G execution identity and published evidence (`4f4a4a63027330c2debd807148d71b862691f1de`) stay as published.

**Change boundary.** This correction touches the workflow, one new CI integration check, this report and new evidence under `verification/rlt-ext-001h/`. Validator semantics, probe expectations, verification gates, native trees (`kernel`, `syntax`, `spec`, `certificates`), historical evidence and manifests stay byte-identical to `4f4a4a63`.

## 1. Failed run (preserved)

| Item | Value |
|---|---|
| Workflow / run | `rlt`, run 439, id `48018718832`, attempt 1, event `pull_request`, created 2026-12-08T08:20:56Z |
| URL | https://github.com/thinkthoughts/rlt/actions/runs/48018718832 |
| Head | `4f4a4a63027330c2debd807148d71b862691f1de` (branch `rlt-ext-001g-publication`); `scripts/verify.sh` reports commit `db758f5be874d180684bf7ec588bd55954e92e73`, the PR merge ref GitHub checks out for `pull_request` |
| Job | `check`, id `147314132745`, runner image `ubuntu-24.04` version 20261129.29.1 (Ubuntu 24.04.5), failed at step 9 `scripts/verify.sh /tmp/src` |
| Failing tests | `p10_python_cross_check_agrees_on_pilots`, `p11_probe_runner_reproduces_expectations` (external: 89 passed, 2 failed) |
| Environment evidence | step 8: `pip install pyyaml` → `Requirement already satisfied: pyyaml in /usr/lib/python3/dist-packages (6.0.1)` |

Stored under `verification/rlt-ext-001h/ci-run-439/`: the full job log, run and job metadata (JSON from the GitHub API), and the uploaded `verification` artifact.

## 2. Diagnosis

1. The workflow provisioned no Python. `python3` on the runner is the Ubuntu 24.04 system interpreter (CPython 3.12), whose system site holds PyYAML 6.0.1 from the distribution and lacks `jsonschema`.
2. EXT-001F F01 made PyYAML and jsonschema mandatory in `scripts/check-external.py`: with jsonschema absent it prints `ERROR mandatory dependency jsonschema unavailable` and exits 2 before reading any record. EXT-001D's optional import had let the same CI environment pass.
3. `p10` runs `python3 -I scripts/check-external.py` and expects exit 0; it received 2. `p11` runs the probe runner, which starts the cross-check once per probe; every Python column became 2.
4. CI showed only the last 7 probe rows (M2d, F04a, F04b, F05a, F05b, F05c, F05r) because `scripts/verify.sh` prints `tail -20` of a failed `cargo test`. The reproduction (§3) shows all 27 rows with Python exit 2, each Rust column as expected.

So H01 is an environment defect of the workflow. The F01 gate worked as designed: it failed closed instead of skipping schema validation. The Rust validator results all matched their expectations.

## 3. Reproduction

| # | Environment | Result | Evidence (`verification/rlt-ext-001h/reproduction/`) |
|---|---|---|---|
| 1 | CPython 3.12.13 venv with only PyYAML 6.0.1 (runner: 3.12 system Python, PyYAML 6.0.1), `python3` first on PATH, tree `4f4a4a63` | `p10`, `p11` FAILED; p10 message `ERROR mandatory dependency jsonschema unavailable`; all 27 probe rows Python exit 2, Rust columns as expected | `01-…txt` |
| 2 | same | `scripts/verify-deps.py` exit 2 (interpreter 3.12, PyYAML 6.0.1, five pins absent) | `02-…txt` |
| 3 | hash-checked `pip download --require-hashes --only-binary=:all:` for cp313, `manylinux_2_17` … `manylinux_2_39` and `manylinux2014` x86_64 (the tag set of glibc 2.39 x86_64, the runner's) | all six pinned wheels resolve with matching hashes | `03-…txt` |
| 4 | `scripts/check-ci-python.py --static-only` on the run-439 workflow | exit 1: setup-python, hash-pinned install and preflight absent; unpinned `pip install pyyaml` | `04-…txt` |
| 5 | corrected sequence replayed in this workspace (Ubuntu, glibc 2.39, x86_64): fresh venv from CPython 3.13.18, hash-pinned install, venv first on PATH, preflight, CI check, then `cargo test --release --test external` | preflight and check pass; external 91 passed, 0 failed, `p10` and `p11` ok | `05-…txt`, `06-…txt` |

## 4. Correction

`.github/workflows/ci.yml`, job `check`:
- `actions/setup-python@v5` provisions CPython `3.13`.
- A fresh virtual environment `$RUNNER_TEMP/rlt-verify-venv` is created from `python3.13` and installs `verification/rlt-ext-001f/requirements-verify.txt` with `--require-hashes --only-binary=:all:`. Its `bin/` goes first on `GITHUB_PATH`, so `scripts/verify.sh` (`python3 -I`), every script it starts, and the Rust tests' `Command::new("python3")` all run the provisioned interpreter.
- A mandatory preflight step runs before the source fetch and before any regression. It records `uname`, the glibc version, asserts `command -v python3` is the venv's `python3`, runs `python3 -I scripts/verify-deps.py --record …` and `python3 -I scripts/check-ci-python.py`. A failure there fails the job.
- The unpinned `pip install pyyaml` is removed from the source-fetch step; `fetch-sources.py` now runs on the pinned PyYAML 6.0.3.
- The `verification` artifact also carries the preflight record `rlt-verify-deps.txt`.

`scripts/check-ci-python.py` (new) is the CI integration check. Statically it requires, in the `check` job, setup-python 3.13 → hash-pinned venv install → `verify-deps.py` preflight → `scripts/verify.sh`, with no unpinned `pip install`. At run time it requires CPython 3.13 inside a virtual environment, with `python3` on PATH being that interpreter.

Everything else in the workflow stays as it was: format, clippy, Lean, the read-only source cache, `scripts/verify.sh` with all its gates, the artifact upload, `gdt-comparison`, `source-provenance`, triggers and concurrency.

## 5. Verification

Executed in this workspace: reproductions 1–5 above. `scripts/check-ci-python.py --static-only` passes on the corrected workflow.

GitHub CI on the correction commit is reported with the delivery (this file is part of that commit and so cannot carry its own run). The first CI run of the commit is the platform check of record for the pinned wheels on the actual runner: its install step either installs all six hash-matched wheels or fails the job.

## 6. Remaining limitations

| ID | Limitation |
|---|---|
| H01-L1 | The `source-provenance` job (schedule and manual dispatch only, gating nothing) still runs `pip install pyyaml` against the system Python, as before. It runs `fetch-sources.py` and `check_excerpts.py`, which need only PyYAML; moving it onto the pinned environment is a separate, reviewed change. |
| H01-L2 | `actions/setup-python` with `"3.13"` selects the newest 3.13.x on the runner; `verify-deps.py` accepts any 3.13 patch release, as EXT-001F specified (R7). The installed patch version is recorded in `rlt-verify-deps.txt`. |
| H01-L3 | Wheel hashes cover CPython 3.13 on Linux x86_64 (EXT-001F R7). An ARM or macOS runner would need its own hashes. |
| H01-L4 | `scripts/verify.sh` shows only the last 20 lines of a failed `cargo test`, which hid 20 of the 27 failing probe rows in run 439. Left unchanged here (native verification script); the full rows are in reproduction 1. |
| H01-L5 | `scripts/verify-ext-001f.sh` binds its authorized-change inventory to the EXT-001F candidate, so it is to be run at `46df6308` (as EXT-001G did). Later publication commits, this one included, add files outside that inventory by design. |
| H01-L6 | The reproduction used CPython 3.12.13; the runner's system interpreter is a 3.12 release from Ubuntu 24.04. The failure mechanism (jsonschema absent → exit 2) is independent of the patch version. |

## 7. Changed files

| Status | Path |
|---|---|
| M | `.github/workflows/ci.yml` |
| A | `scripts/check-ci-python.py` |
| A | `docs/RLT-EXT-001H-REPORT.md` |
| A | `verification/rlt-ext-001h/` (run-439 evidence, reproductions, `SHA256SUMS`) |
