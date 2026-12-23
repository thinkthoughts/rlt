# RLT-OPS-001 part C, step 4: restricted Backblaze B2 key

For Dan. It replaces the hand-made `~/store.json` in [PART-C.md](../rlt-ops-001-c/PART-C.md), step 4. The full commit is in the [Priority Register](../RLT-PRIORITY-REGISTER.md). If a step prints `REFUSED`, stop and keep the message.

| | Mac | Server |
|---|---|---|
| Administrator key | typed at a hidden prompt, used in memory | never |
| Restricted key | passes through memory | `~/.config/rlt-ops/b2-credentials`, mode 600 |
| Store settings, without keys | | `~/store.json` |

## 1. Mac: create the key

Have an administrator key ready: the master application key, or another key with `writeKeys`. Enter it only at the hidden prompts.
```bash
export SERVER=you@your-server BUCKET=your-bucket-name COMMIT=FULL_COMMIT
```
```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-b2 && cd ~/rlt-ops-b2 && git checkout -q --detach "$COMMIT" && cd plans/rlt-ops-001-b2 && shasum -a 256 -c SHA256SUMS
python3 -I b2key.py create --bucket "$BUCKET" --server "$SERVER"
```
Expect `B2_KEY=GOOD`. The tool confirms the server and the bucket before it creates anything. It then compares the new key's rights with the registered seven, and only then hands it over. The key ends after 90 days; `--days` changes that, up to 365.

If it names a key to delete, delete that key under Application Keys in the console and start again. The secret is shown nowhere, so a key that was not delivered is of no use.

## 2. Server: confirm the key and the store

```bash
export BUCKET=your-bucket-name COMMIT=FULL_COMMIT
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-b2 && cd ~/rlt-ops-b2 && git checkout -q --detach "$COMMIT" && cd plans/rlt-ops-001-b2 && sha256sum -c SHA256SUMS
python3 -I b2key.py check --bucket "$BUCKET"
```
Expect `SERVER_KEY=GOOD`. Then the real test of the lock:
```bash
export AWS_SHARED_CREDENTIALS_FILE=~/.config/rlt-ops/b2-credentials AWS_PROFILE=default
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
python3 -m venv ~/ops-venv && ~/ops-venv/bin/pip install -q --require-hashes --only-binary :all: -r ../rlt-ops-001/requirements.txt
~/ops-venv/bin/python ../rlt-ops-001/archive.py check-store --store ~/store.json
```
Expect six `ok` lines and `STORE_CHECK=GOOD`. It leaves two tiny objects, locked for one day. Continue with `send` in PART-C.md, step 4, in the same terminal, once steps 1 to 3 there are done.

## Limits

- **Uploads may be refused for their format.** Over HTTPS the accepted tool sends SHA-256 as a trailer in an `aws-chunked` upload. Backblaze's documentation leaves this open, and public reports disagree. `check-store` would then stop at its first upload with an error, before any evidence is sent. That is a question for the tool and says nothing against the key.
- The rights come from Backblaze's documentation. Tests used a stand-in for Backblaze, on Linux only.
- `writeFiles` lets the key hide an object by name, or add a newer version. Locked versions stay, and the receipt records the exact version.
- Replacing the key: rename the two files on the server, create a new key, run `check-store` again, then delete the old key in the console.
