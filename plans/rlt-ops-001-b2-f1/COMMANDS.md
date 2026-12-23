# RLT-OPS-001-B2-F1: commands

For Dan, on the server. This replaces only the `send` line in [PART-C.md](../rlt-ops-001-c/PART-C.md), step 4. The key, `~/store.json`, the packed file and the receipt stay as they are. The full commit is in the [Priority Register](../RLT-PRIORITY-REGISTER.md).

```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-f1 && cd ~/rlt-ops-f1 && git checkout -q --detach FULL_COMMIT && cd plans/rlt-ops-001-b2-f1 && sha256sum -c SHA256SUMS
export AWS_SHARED_CREDENTIALS_FILE=~/.config/rlt-ops/b2-credentials AWS_PROFILE=default
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
~/ops-venv/bin/python b2send.py check --receipt ~/archive/RLT-BH-001.receipt.json --file ~/archive/out/RLT-BH-001.age --store ~/store.json
```
Expect `SEND_CHECK=GOOD, nothing was uploaded`. The `note` line shows what HEAD answers, for the record. Then:
```bash
~/ops-venv/bin/python b2send.py send --receipt ~/archive/RLT-BH-001.receipt.json --file ~/archive/out/RLT-BH-001.age --store ~/store.json
~/ops-venv/bin/python ../rlt-ops-001/archive.py status --receipt ~/archive/RLT-BH-001.receipt.json
~/ops-venv/bin/python ../rlt-ops-001/archive.py public --receipt ~/archive/RLT-BH-001.receipt.json
```
Expect `object copy read back and equal`, then `ARCHIVED on …`.

The receipt must be the one from the Mac, with the disk copy and the restore in it. Otherwise the state stays NOT ARCHIVED and names what is missing.

**If `send` refuses after the upload, stop and send the message.** The object is then locked for a year and not counted. A second `send` refuses because the name exists, which is intended.

If `check` finds no test object, run `archive.py check-store` again. Its two objects may have been removed after their one-day lock.

## Limits

- Tested against a stand-in, on Linux. It lacks Get Object Retention and drops the lock of uploads in parts, so the tests answer for it. `check` proves the first on Backblaze before any upload.
- Files of 64 MiB or more go up in parts. `check` says which way applies. Sending in parts has not been tried on Backblaze; if the lock were missing there, the copy would not be counted.
- Two uploads of the same archive at the same time can both arrive. Neither is counted if both show in the list.
