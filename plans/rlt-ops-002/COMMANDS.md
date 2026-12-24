# RLT-OPS-002: commands

For Dan. **Nothing here removes a workspace.** The full commit is in the [Priority Register](../RLT-PRIORITY-REGISTER.md). If a step prints `REFUSED`, stop and keep the message. Lists of folder names can be private; keep them out of Git.

| Step | Where | Changes |
|---|---|---|
| 1 · inventory | server | writes one list to `~/ops-002` |
| 2 · choose | Dan | names the workspaces that are completed |
| 3 · pull, then prove | Mac | writes to `DAN51SSD` |
| 4 · evidence | Mac, through the server | adds locked objects in Backblaze |
| 5 · plan for approval | server | writes one list |

The folder must be `~/rlt-ops-002` on both machines, because the Mac calls the server's copy.

## 1. Inventory, on the server

```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-002 && cd ~/rlt-ops-002 && git checkout -q --detach FULL_COMMIT && cd plans/rlt-ops-002 && sha256sum -c SHA256SUMS
mkdir -p -m 700 ~/ops-002
nice python3 -I migrate.py inventory > ~/ops-002/inventory.json 2> ~/ops-002/summary.txt; cat ~/ops-002/summary.txt
df -h /; docker system df
```

`now` is what build folders would free once their copy is proven. `later` is the rest, 30 days after ARCHIVED. A folder that only collects many workspaces can be opened with `--split ~/FOLDER`.

Send the summary after checking its names. Workspaces that changed within a day are protected until tomorrow.

## 2. Choose

Only Dan can say that a workspace is completed. Use the names exactly as listed. If the wrong thing is protected, or something active is missing from [active.json](active.json), say so before step 3.

## 3. Pull and prove, on the Mac

Once, for the disk that holds permissions and links:
```bash
hdiutil create -type SPARSE -fs "Case-sensitive APFS" -size 400g -volname RLT-RESTORE /Volumes/DAN51SSD/rlt-restore
hdiutil attach /Volumes/DAN51SSD/rlt-restore.sparseimage
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-002 && cd ~/rlt-ops-002 && git checkout -q --detach FULL_COMMIT && cd plans/rlt-ops-002 && shasum -a 256 -c SHA256SUMS
mkdir -p /Volumes/DAN51SSD/rlt-archive/ops-002
```
Start with one small workspace:
```bash
export SERVER=you@your-server KEY=~/rlt-archive-key.txt NAMES="WORKSPACE"
caffeinate -i python3 -I migrate.py pull ${=NAMES} --server "$SERVER" --disk /Volumes/DAN51SSD/rlt-archive/ops-002
caffeinate -i python3 -I migrate.py prove ${=NAMES} --identity "$KEY" --to /Volumes/RLT-RESTORE
```
Expect `PULL=GOOD` and `PROVE=GOOD`. `${=NAMES}` is the Mac's zsh; in bash write `$NAMES`. Pull skips what is already here, so it can be started again after an interruption. If it names possible private data, read the list; `--reviewed NAME=CODE` accepts exactly that content.

Restored folders stay in the disk image, which grows as it fills. Dan may delete them there at any time after `PROVE=GOOD`.

## 4. Evidence to Backblaze

Once, on the server. It leaves one 6 MiB object, locked for a day:
```bash
export AWS_SHARED_CREDENTIALS_FILE=~/.config/rlt-ops/b2-credentials AWS_PROFILE=default
~/ops-venv/bin/python -I ~/rlt-ops-002/plans/rlt-ops-002/migrate.py parts-test --store ~/store.json
```
Then on the Mac:
```bash
python3 -I migrate.py evidence ${=NAMES} --server "$SERVER"
python3 -I migrate.py report ${=NAMES} --server "$SERVER"
```
Expect `ARCHIVED on …` for each, `EVIDENCE=GOOD`, and `ACCEPTED` for each receipt. The core part is locked for one year, so prove the restore first; the tool insists on it.

## 5. The plan, on the server

```bash
cd ~/rlt-ops-002/plans/rlt-ops-002
nice python3 -I migrate.py plan --completed WORKSPACE WORKSPACE > ~/ops-002/plan.json 2> ~/ops-002/plan.txt; cat ~/ops-002/plan.txt
```
It lists exact folders, the evidence files inside them that stay, the space gained, and `PLAN_SHA256`. **It is a request for approval.** The program that carries out an approved plan is not built.

## Limits

- Tested on Linux with Python 3.10 and 3.13, with stand-ins for ssh and Backblaze. macOS, exFAT, the APFS image and a real network come first in Dan's run; hence one small workspace first.
- Builds have one copy, on the disk. They can be made again; evidence has two.
- User and group numbers and extended attributes are recorded in the manifest and are not set by the restore test. Sockets are left out.
- Only core is searched for private data. Build folders go to Dan's disk alone, encrypted.
- Only the user's home folder is looked at. Docker, other users and system folders are outside.
- Protection by reference reads scripts and settings. A path written only in a report appears as a note.
- A workspace that changes after its inventory is refused; make a new inventory.
