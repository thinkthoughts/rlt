# RLT-OPS-002: workspace migration

Registered 2026-12-23 at Dan's request, before its tool was written. **Goal: reclaim 50 to 100 GB on the server**, using the disk `DAN51SSD` (865 GiB available, exFAT) and Backblaze B2. **Nothing is removed before Dan approves a specific plan, and the program that would remove things is not built.** The rules of [RLT-OPS-001](../RLT-OPS-001-WORKSPACE-LIFECYCLE.md) stay in force.

## The idea

Most of a finished workspace is build output. The evidence in it is usually small. So each workspace is split:

| Part | Holds | Goes to | May leave the server |
|---|---|---|---|
| **core** | everything outside build folders, the whole Git state, and any evidence found *inside* build folders | disk **and** Backblaze, locked for one year | 30 days after it is ARCHIVED, by the existing rule |
| **builds** | build folders, packages, environments and toolchains inside the workspace | disk | once the disk copy is read back and restored on the Mac |

This frees the large part first and leaves the 30-day rule for evidence untouched. Both parts together are the complete workspace.

## How it works

1. **Inventory** (server, only reads): ranks workspaces by what they would free, and says what protects the others.
2. **Pull** (started on the Mac): the server reads, packs, encrypts and sends in one stream. The server stores only a small receipt.
3. **Prove** (Mac): exFAT cannot hold permissions or links, so they live inside the archive. The restore goes to a case-sensitive APFS disk image on the same disk. Every file, mode, time and link is compared, and Git is asked for its state.
4. **Evidence** (Mac to server to Backblaze): the core archive passes through the server into the bucket without being stored there. The restricted key stays on the server; administrator credentials stay on the Mac.
5. **Plan** (server, only reads): lists exactly what could go now, what must wait and until when.

## Protected as whole workspaces

- accepted backends, wherever they lie;
- active projects: [active.json](active.json), and any folder whose Git repository has a matching branch. **RLT-RV-006B is active** (`rlt-rv-006b` at `7b18cebe82debd0beca3b3606fad6cba4fcdb7a9` when this was registered);
- anything in use by a process, container, service or other application, or changed within a day;
- anything an active project, a shell start file or a link elsewhere refers to;
- anything whose Git data lies outside its own folder, since its archive would be incomplete.

"Completed" is Dan's decision. The plan takes only workspaces that he names.

[14 controls](controls.json) are registered.
