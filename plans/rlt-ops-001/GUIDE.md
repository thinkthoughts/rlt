# RLT-OPS-001: operator guide

For Dan. **Nothing in these tools deletes evidence.** Developer result 2026-12-23: 25 of 40 controls PASS against a stand-in store. The other 15, for shared caches and cleanup, are NOT_RUN because those tools are not built. No real provider and no server has been used yet.

| Place | Has |
|---|---|
| Server | the evidence, the **public** key, later a storage key that can add and read but not delete |
| Your computer | the **private** key, your disk, the restore test |
| A second safe place | a copy of the private key, on paper or another device |

**If every copy of the private key is lost, the archive cannot be opened by anyone.**

## Now, before choosing a provider

### 1. Keys, on your computer
Install [age](https://age-encryption.org) and Python 3.10 or later. Then:
```bash
age-keygen -o rlt-archive-key.txt        # keep this file off the server and out of chat
age-keygen -y rlt-archive-key.txt > rlt-archive-public.txt
```
Copy only `rlt-archive-public.txt` to the server.

### 2. Survey and backends, on the server
```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops && cd ~/rlt-ops/plans/rlt-ops-001
nice python3 -I survey.py | tee ~/ops-survey.txt
nice python3 -I protect.py copy ~ --to ~/.local/share/rlt-accepted
python3 -I protect.py check ~/.local/share/rlt-accepted
```
`BACKENDS=INCOMPLETE` names what was not found. The originals stay where they are. Procedures can use the protected copies, since each has its provenance record beside it.

### 3. Pack, on the server
Start with the three Paper 7 archives. The survey shows where they are. A link takes no extra space, and the published digests act as the seal:
```bash
sudo apt install age
mkdir -p ~/archive/in/bh ~/archive/out && cd ~/archive/in/bh
ln PATH_TO_001A_ARCHIVE bh-001a.tar.gz && ln PATH_TO_001B_ARCHIVE bh-001b.tar.gz && ln PATH_TO_001C_R2_ARCHIVE bh-001c-r2.tar.gz
cat > SHA256SUMS <<'X'
a40c03d82aebdbd2b03e0c3954bd4bbbbb4601cf37f3fe538492d8f5b4a5cbab  bh-001a.tar.gz
b6751a05536edb113962f27c10e4f16c582abbb06e89228dda4761eec5782858  bh-001b.tar.gz
98ccf79ec00fb80ad11e45f29a8b050b158ce73af88513af308a559bac58deb8  bh-001c-r2.tar.gz
X
cd ~/rlt-ops/plans/rlt-ops-001
python3 -I archive.py pack ~/archive/in/bh --id RLT-BH-001 --recipients ~/rlt-archive-public.txt --out ~/archive/out
python3 -I archive.py pack ~/.local/share/rlt-accepted --id RLT-BACKENDS --recipients ~/rlt-archive-public.txt --out ~/archive/out
```
If a digest differs, packing stops. Please keep everything as it is and tell us.

The tool also stops when it sees something like a key or password, and lists the files. Look at them first. The code it prints works only for exactly that content.

### 4. First independent copy and restore test, on your computer
```bash
scp YOUR_SERVER:archive/out/RLT-BH-001.* .
python3 -I archive.py keep    --receipt RLT-BH-001.receipt.json --file RLT-BH-001.age --disk /path/to/your/disk
python3 -I archive.py restore --receipt RLT-BH-001.receipt.json --identity rlt-archive-key.txt --file /path/to/your/disk/RLT-BH-001.age --to restored-bh
```
Unplug and reconnect the disk between the two, so that the restore really reads the disk. Status then says what is missing: the object copy.

## When a provider is chosen

The provider needs the S3 interface, versioning, and Object Lock with a date per object. Create the bucket with Object Lock switched on. Use [server-key-policy.example.json](server-key-policy.example.json) for the server's key; other providers word this differently.

| Lock mode | Good | Price |
|---|---|---|
| `GOVERNANCE` (suggested first) | the server's key cannot delete | your own administrator account still can |
| `COMPLIANCE` | nobody can delete, including you | a mistake stays, and is billed, until the date passes |

```bash
python3 -m venv ~/ops-venv && ~/ops-venv/bin/pip install boto3
cp store.example.json ~/store.json          # fill in; it holds no keys
~/ops-venv/bin/python archive.py check-store --store ~/store.json
~/ops-venv/bin/python archive.py send --receipt ~/archive/out/RLT-BH-001.receipt.json --store ~/store.json
```
`check-store` tries to delete and weaken a locked test object, and fails if the store or the key allows it. **Use the bucket only after `STORE_CHECK=GOOD`.**

One receipt collects every step, so carry the current one along: use your computer's receipt, with the disk copy and restore in it, for `send`. Receipts name storage places; keep them private. `archive.py public` prints the version for Git.

## ARCHIVED

An item is ARCHIVED when it has a locked object copy that was read back, a disk copy on another machine, and a restore test on another machine. The server copy then stays 30 more days. Removing it later needs your approval of a plan, and that tool is not built.

## Running a procedure

```bash
python3 -I preflight.py check STUDIO-002 --commit FULL_COMMIT --path ~/studio2-acceptance
python3 -I preflight.py run   STUDIO-002 --commit FULL_COMMIT --path ~/studio2-acceptance -- sh scripts/studio002-acceptance.sh …
```
With less than the need plus 20 GB free, a run is BLOCKED until you approve its budget. These four are proposed in [resources.json](resources.json), each for one run until 2027-01-31:

| Budget | Procedure | Run may use | Must stay free | Needs free at the start |
|---|---|---|---|---|
| TB-01 | OXI O3 | 5 GB | 10 GB | 15 GB |
| TB-02 | OXI F1 | 2 GB | 10 GB | 12 GB |
| TB-03 | Studio 002 | 4 GB | 10 GB | 14 GB |
| TB-04 | Velvet 001A | 5 GB | 10 GB | 15 GB |

The run is stopped if it passes either limit; its files and logs stay. LeanQEC 001B has no proposal: with about 15 GB needed, it should wait for at least 25 GB free.

## Limits

- The store tests used a stand-in that we taught to enforce locks. A real provider is proven only by `check-store`.
- "Another machine" is judged by a machine identifier. The tool cannot know who owns a disk.
- A budget's approval is a line in a file. Git shows who changed it.
- The private-data search knows common patterns, and cannot replace your own look.
- Links inside a folder are listed in the manifest and not recreated.
- Lock renewal, shared caches, the cleanup plan and cleanup itself are not built.
