# RLT-OPS-001: research workspace and artifact lifecycle

Registered 2026-12-23 at Dan's request. **Priority P0. Design for review.** Nothing here has run on the server, and nothing has been deleted. The only code is a [survey](rlt-ops-001/survey.py) that reads and prints.

## The problem

The 200 GB server is 96% full (reported by Dan, 2026-12-23), so roughly 8 GB is free. Its 14 GiB of available memory does not help, because our builds and evidence live on disk. This blocks acceptance work directly:

| Queue | Needs free | Fits in about 8 GB? |
|---|---|---|
| OXI O3 | 6 GiB, checked by its own procedure | barely; leaves about 1 to 2 GB |
| OXI F1 | almost nothing; reads O3's output | yes |
| Studio 002 | 3 GiB | yes |
| LeanQEC 001B | 15 GB | **no** |
| Velvet 001A | about 3.2 GiB, mostly a toolchain | yes, by itself |

"Fits" is not "safe". A full disk can cut off logs in the middle of a run.

## What our repositories show

1. **Accepted tools live inside old run folders.** The SDK-004C acceptance reused its kernel, OxiLean, Nanoda and browser builds from the earlier SDK-004B run folder. Deleting "old run folders" would destroy accepted backends. Age and folder name are therefore never reasons to delete.
2. **Some evidence exists only on the server.** The three Paper 7 archives (RLT-BH-001A, 001B, 001C-R2) are recorded as reported by you and have not been received elsewhere. There may be more. They come first in the archive step.
3. **The same large packages are probably stored many times.** Nine repositories checked pin eight Lean toolchains and six Mathlib revisions. Each separate checkout normally unpacks its own Mathlib. The survey will say how much this costs; it is my leading guess and not yet a measurement.

## Classes

Everything starts as **unknown**, which means protected.

| Class | Examples | May it be removed? |
|---|---|---|
| Accepted backend | accepted OxiLean, Nanoda and kernel executables, and the folder around them | **never** by this tool |
| Evidence, not archived | run folders, seals, logs, archives with no verified second home | **never** |
| Evidence, archived | the same, after the archive rule below | after the holding period, with Dan's approval per plan |
| Pinned cache | toolchains, Mathlib by revision, crates, wheels, images by digest | when nothing accepted or queued refers to it |
| Build output | `.lake/build`, `target`, virtual environments | yes, if it holds no backend and no evidence |
| Other applications | websites, databases, deployment backups | outside this initiative |
| Unknown | everything else | no |

## Design

### 1. Reusable pinned caches

- One folder per item, named by its full identity: tool, version or commit, lock-file digest and platform.
- Built in a temporary folder, checked, then renamed into place. Read-only afterwards.
- Jobs mount or link it read-only. Its digest is checked before and after use.
- One Mathlib per revision, shared between projects. Lean and Rust toolchains, crates and Python wheels follow the same rule.
- **A cache changes what a run proves.** Records say `CLEAN` or `CACHED`. A procedure that promises a clean build still does one.
- The accepted backends move here first, by **copy**, checked against their accepted digests. The originals stay until procedures that name them have been updated.

### 2. Offsite evidence archive

An item becomes ARCHIVED only when all of these hold:

1. its own seal verifies, and a manifest lists every file;
2. it is packed, and encrypted before it leaves the server;
3. two copies exist in two independent places, neither on this server;
4. each copy has been downloaded again and its digest compared;
5. one copy has been restored into an empty folder, where the project's own check passes;
6. a receipt with digests, places and dates is in Git.

The public receipt holds a digest and a project name, never storage addresses or keys. The key is kept away from the server, in two places. A digest reported by the operator and an archive we have received stay different states (RV-DEV-003, extended the same day).

### 3. Verified retention

| Item | Keep on the server | Keep offsite |
|---|---|---|
| Evidence for an open gate | until the decision, then 30 days | permanently |
| Accepted evidence | 30 days after ARCHIVED | permanently |
| Failed or incomplete runs with registered findings | same as accepted evidence | permanently |
| Accepted backend | permanently | one copy, with provenance |
| Cache | while accepted or queued work refers to it | not needed |

Every quarter, one randomly chosen archive is restored and checked again. A failed restore stops all cleanup. The 30 days are my proposal.

### 4. Resource preflight

Each procedure gets a small resource file: peak disk, disk kept afterwards, files, memory, minutes, tools. Before anything starts, the preflight checks every disk the job will use, including temporary folders and Docker storage.

- A run starts only if peak need plus a reserve is free. Proposed reserve: 20 GB.
- Too little space gives `BLOCKED`, and the check stays `NOT_RUN`. It is never a FAIL of the research.
- During a run, crossing the reserve stops the job and keeps its logs.
- One heavy job at a time, by a lock.
- Memory-backed folders may hold small temporary files. Evidence never goes there, since a restart erases it.

### 5. Cleanup by dry run

`plan` and `apply` are separate programs.

- **plan** cannot delete. For each item it lists path, size, class, reason, proof of archive or recipe to rebuild, and the identity of the file or folder.
- **Dan approves the plan's digest.** `apply` refuses any other plan, checks each item again just before acting, and skips anything changed, open or referred to.
- `apply` accepts build output, unused caches and archived evidence past its holding period. Backends and unarchived evidence cannot be named in a plan.
- General commands such as `docker system prune` are not used: they choose for themselves, and stopped containers can hold evidence.

## Steps and gates

| Step | Deliver | Changes the server? | Gate |
|---|---|---|---|
| **S0 · survey** | what uses the space, which backends and archives exist | no | Dan runs it and reviews the output |
| **S1 · archive** | the server-only evidence, then the rest | adds receipts only | restore test passes |
| **S2 · backends and preflight** | accepted tools copied to a permanent place; preflight before the next run | adds files | digests equal the accepted ones |
| **S3 · dry-run plan** | a reviewed list with expected savings | no | all D controls pass on a test tree |
| **S4 · first cleanup** | build output and unused caches only | **deletes** | separate approval by plan digest |
| **S5 · shared caches** | one copy per pinned item | yes | a queued procedure passes with it, marked `CACHED` |

[25 controls](rlt-ops-001/controls.json) are registered before any implementation: preflight, caches, archive and deletion. Approval of this registration does not approve S4.

If S0 shows that archives need more temporary space than is free, they are streamed straight to the other place and the first copy is checked there.

## Run the survey (S0)

```bash
git clone --depth 1 -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt rlt-ops && cd rlt-ops/plans/rlt-ops-001
nice python3 -I survey.py                       # your home folder
df -h; docker system df -v                      # both only read
sudo du -xh --max-depth=2 / | sort -h | tail -40
```

It needs Python 3.10 or later and writes no file. On a large disk it can take several minutes. **Read the output before sharing it**, because folder names may be private, and don't commit it to a public repository.

Tests: 9 pass, and five deliberately broken variants were all caught. Only a developer machine was used.

## Order in the queue

O3, F1 and Studio 002 can go ahead after S0 confirms the space, each followed by a check of what it left behind. LeanQEC 001B waits until 15 GB plus the reserve is free. No new Lean project starts on this server before S2.

## Decisions for Dan

1. Two places for the archive. My suggestion: object storage with versioning and deletion lock, plus an encrypted copy on a disk you own. A private GitHub release would do for small archives.
2. The 20 GB reserve and the 30-day holding period.
3. After S0: approve S1 and S2.
