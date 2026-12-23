# RLT-OPS-001 part C: commands

For Dan. One real item, the three Paper 7 archives, becomes ARCHIVED under the post-quantum key. The full commit is in the [Priority Register](../RLT-PRIORITY-REGISTER.md). **Nothing here deletes evidence.** If a step prints `REFUSED`, stop there, keep everything, and send the message.

| Step | Where | Needs a provider? |
|---|---|---|
| 1 · check key and disk | Mac | no |
| 2 · install age 1.4.0 beside 1.0.0, collect, pack | server | no |
| 3 · disk copy and restore test | Mac | no |
| 4 · locked object copy | server | **yes** |

Part C passes only after step 4. After step 3 the correct state is `NOT ARCHIVED. Missing: an object copy with a deletion lock in force`.

## 1. Mac

Set the three values first. If there is no public key file yet, make it with `age-keygen -y "$KEY" > "$PUB"`.

```bash
export SERVER=you@your-server KEY=~/rlt-archive-key.txt PUB=~/rlt-archive-public.txt COMMIT=FULL_COMMIT
```
```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-c && cd ~/rlt-ops-c && git checkout -q --detach "$COMMIT" && cd plans/rlt-ops-001-c && shasum -a 256 -c SHA256SUMS
python3 -I partc.py mac --identity "$KEY" --public "$PUB" --disk /Volumes/DAN51SSD
```
Expect `MAC_READY=GOOD` and a 16-character fingerprint. Python must be 3.10 or later. macOS may ask whether Terminal may use the disk.

**Before going on, keep a second copy of the private key in another safe place.** Test it by running the last command again with `--identity` set to that copy. Then send only the public key:
```bash
scp "$PUB" "$SERVER:rlt-archive-public.txt"
```

## 2. Server

```bash
export COMMIT=FULL_COMMIT
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-c && cd ~/rlt-ops-c && git checkout -q --detach "$COMMIT" && cd plans/rlt-ops-001-c && sha256sum -c SHA256SUMS
python3 -I partc.py install-age && python3 -I partc.py server --public ~/rlt-archive-public.txt
```
Expect `SERVER_READY=GOOD` and **the same fingerprint as on the Mac**. The system's age stays 1.0.0. Then:
```bash
mkdir -p ~/archive/out
nice python3 -I partc.py collect --root ~ --to ~/archive/in/bh
python3 -I partc.py inside ~/archive/in/bh
nice python3 -I partc.py pack ~/archive/in/bh --id RLT-BH-001 --public ~/rlt-archive-public.txt --out ~/archive/out
```
Expect `COLLECTED=3`, then `INSIDE=PASS`, then `PACKED_PQ=GOOD`. `collect` finds the archives by digest under any name and links them, so the originals stay in place. `INSIDE=NO_SEAL` or `DIFFERENT` is a finding to send before packing. `pack` refuses if less than 10 GB would stay free.

## 3. Mac

```bash
cd ~/rlt-ops-c/plans/rlt-ops-001-c && mkdir -p ~/rlt-archive /Volumes/DAN51SSD/rlt-archive
scp "$SERVER:archive/out/RLT-BH-001.*" ~/rlt-archive/
python3 -I partc.py mac --identity "$KEY" --public "$PUB" --disk /Volumes/DAN51SSD --file ~/rlt-archive/RLT-BH-001.age
python3 -I ../rlt-ops-001/archive.py keep --receipt ~/rlt-archive/RLT-BH-001.receipt.json --file ~/rlt-archive/RLT-BH-001.age --disk /Volumes/DAN51SSD/rlt-archive
diskutil eject /Volumes/DAN51SSD
```
Unplug the disk and connect it again, so that the restore really reads the disk. Then:
```bash
python3 -I ../rlt-ops-001/archive.py restore --receipt ~/rlt-archive/RLT-BH-001.receipt.json --identity "$KEY" --file /Volumes/DAN51SSD/rlt-archive/RLT-BH-001.age --to ~/rlt-archive/restored-bh
python3 -I partc.py inside ~/rlt-archive/restored-bh
```
Expect `restored 4 files, all digests equal` and `INSIDE=PASS`: the three archives and their seal.

## 4. Object copy, once a provider is chosen

The provider needs the S3 interface, versioning, and Object Lock with a date per object. Create the bucket with Object Lock on, and give the server a key that can neither delete nor bypass the lock ([example](../rlt-ops-001/server-key-policy.example.json)). On the Mac:
```bash
scp ~/rlt-archive/RLT-BH-001.receipt.json "$SERVER:archive/RLT-BH-001.receipt.json"
```
On the server, fill in `~/store.json`, which holds no keys, after the copy:
```bash
cd ~/rlt-ops-c/plans/rlt-ops-001-c && python3 -m venv ~/ops-venv && ~/ops-venv/bin/pip install -q --require-hashes --only-binary :all: -r ../rlt-ops-001/requirements.txt
cp ../rlt-ops-001/store.example.json ~/store.json
```
```bash
~/ops-venv/bin/python ../rlt-ops-001/archive.py check-store --store ~/store.json
~/ops-venv/bin/python ../rlt-ops-001/archive.py send --receipt ~/archive/RLT-BH-001.receipt.json --file ~/archive/out/RLT-BH-001.age --store ~/store.json
python3 -I ../rlt-ops-001/archive.py public --receipt ~/archive/RLT-BH-001.receipt.json
```
Expect `STORE_CHECK=GOOD`, then `ARCHIVED on …`. The last command prints the version for Git. The full receipt names storage places; keep it private.

## Limits

- Tested on Linux with Python 3.10 and 3.13. The Mac steps ran on Linux only; the Mac check is the first real run there.
- The object store in the tests is a stand-in.
- The part A tool does not recognize the new private-key prefix (`AGE-SECRET-KEY-PQ-1`) in its search for private data. `partc.py pack` covers it, also one level inside tar archives. Use `partc.py pack` for every item.
- Inside compressed archives, the search looks for private age keys only.
- age 1.4.0 makes post-quantum keys by default. A classic key would still work with the part A tool, so `partc.py` refuses it.
