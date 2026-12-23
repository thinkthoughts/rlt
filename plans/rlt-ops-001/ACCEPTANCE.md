# RLT-OPS-001: independent acceptance

Acceptance has three parts, because they prove different things. **None has run yet.**

| Part | Shows | Needs | Run by |
|---|---|---|---|
| **A · tools** | the tools act as registered on this server; the added storage is measured | nothing but the server | Dan |
| **B · backends** | the copies are the accepted backends, by a check that shares no code with the copier | A, then the copy | Dan, or a reviewer |
| **C · archive** | one real item is ARCHIVED: locked object copy, disk copy, restore on another machine | a provider and `STORE_CHECK=GOOD` | Dan |

RLT-OPS-001 S1 and S2 are accepted when A, B and C pass and Dan records it. **No part authorizes deletion.** Original backends stay after B too, until Dan approves otherwise.

## Part A

```bash
sudo apt install age            # if it is missing
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-a && cd ~/rlt-ops-a
git checkout --detach COMMIT
bash plans/rlt-ops-001/acceptance.sh ~/ops-001-a --commit COMMIT
```

The commit is in the Priority Register. The developer rehearsal took about three minutes on two cores; on your server the search through your home folder will take longer. It needs about 0.5 GB while it runs and keeps at least 10 GB free.

The last line must be `RLT-OPS-001 PART A: PASS`. Please send the screen output, or the `evidence` folder. **Keep `private` to yourself:** it lists your folder names. It also holds the survey (`T10.log`) and the backend measurement (`T09.log`), which you will want to read.

A backend that is not found is a finding and not a failure of the tools. The summary lists it.

## Part B

Read the measured size in the summary first. Then:

```bash
cd ~/rlt-ops-a/plans/rlt-ops-001
python3 -I protect.py measure ~ --to ~/.local/share/rlt-accepted                    # prints CODE
python3 -I protect.py copy    ~ --to ~/.local/share/rlt-accepted --measured CODE
git clone https://github.com/thinkthoughts/rlt-rv ~/rlt-rv-records
sh verify-backends.sh ~/.local/share/rlt-accepted ~/rlt-rv-records                  # ends with BACKENDS_VERIFIED=PASS
```

`copy` refuses if the files changed since the measurement, or if less than 10 GB would stay free. The strongest check comes with Studio 002: point it at the copied executables, and it verifies their identity on its own.

## Part C

Follow the [guide](GUIDE.md) from step 3. Part C passes when `archive.py status` says ARCHIVED for one real item, and the project's own check passes in the restored folder.

## Limits

- The developer wrote the tools and their tests. Running them elsewhere shows that the result repeats; reading them is a separate review. The controls are in [controls.json](controls.json).
- Part A uses a stand-in store that the tests taught to enforce locks. Only part C touches a real one.
