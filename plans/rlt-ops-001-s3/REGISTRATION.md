# RLT-OPS-001 S3: dry-run cleanup plan

Registered 2026-12-23, before its tool was written. S1 and S2 are [accepted](../RLT-OPS-001-ACCEPTANCE-RECORD.md), which was the condition for starting. **Automated deletion remains unauthorized. S3 delivers a list for Dan to read, and approving a plan is step S4, which is separate.**

## Scope

- **One program, `plan.py`, that only reads.** `plan` writes a list to the screen or to where Dan redirects it. `check` tests a plan again and refuses it if anything differs.
- **`apply` is not built**, and nothing here can stand in for it.
- The only root is the home folder of the user who runs it.

## What can be a candidate

| Kind | Condition |
|---|---|
| Rust `target` | made by Cargo; `Cargo.toml` and `Cargo.lock` stay beside it; not tracked by Git |
| Lake `.lake/build` | `lean-toolchain` and the lakefile stay beside it; not tracked by Git |
| Lake `.lake/packages` | every package is in `lake-manifest.json` at exactly that revision, unchanged, with no commit that exists only here |

Python environments, Node packages, toolchains and tool caches are listed for review and never planned: this version cannot prove how to rebuild them, or who uses them. Archived evidence is not planned either; the first item is in its holding period.

## What always keeps an item

Accepted backends with their whole run folder; possible backends; anything in or around a seal; archives, logs, receipts and results inside a build folder; an executable whose digest any record names; open gates; hidden folders; other applications; use by a process, a container or a service; a change within the last day; anything unreadable, linked or on another disk. Age is never a reason to plan an item.

## Controls

D1 to D10 from the [first registration](../rlt-ops-001/controls.json), and [eight more](controls.json). D4 and D7 speak of `apply`. Here they are tested on `check`, and stay NOT_RUN for `apply`.
