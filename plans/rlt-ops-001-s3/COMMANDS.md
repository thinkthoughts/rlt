# RLT-OPS-001 S3: commands

For Dan, on the server, as the ordinary user who owns the home folder. **This only reads. It approves nothing and removes nothing.** The full commit is in the [Priority Register](../RLT-PRIORITY-REGISTER.md).

```bash
git clone -b rlt-priority-register-001 https://github.com/thinkthoughts/rlt ~/rlt-ops-s3 && cd ~/rlt-ops-s3 && git checkout -q --detach FULL_COMMIT && cd plans/rlt-ops-001-s3 && sha256sum -c SHA256SUMS
python3 test_plan.py && python3 bite.py | tail -2
mkdir -p -m 700 ~/ops-s3
nice python3 -I plan.py plan > ~/ops-s3/plan.json 2> ~/ops-s3/summary.txt; cat ~/ops-s3/summary.txt
python3 -I plan.py check ~/ops-s3/plan.json --digest "$(sed -n 's/^PLAN_SHA256=//p' ~/ops-s3/summary.txt)"
```
Expect `OK`, `PLAN_BITE=PASS`, a summary, and `PLAN_CHECK=GOOD. This approves nothing.` The plan can take several minutes: it reads every record in the home folder and digests every executable inside build folders.

Both files hold folder names. Read them before sharing, and keep them out of Git.

## Reading the summary

| Section | Meaning |
|---|---|
| Candidates | build output whose sources and lock file stay beside it |
| For your review | may be rebuildable, and this version cannot prove it; never in a plan |
| Kept | build folders with a reason to stay |
| View | `LIMITED` says what could not be looked at. As an ordinary user this is normal: other users' processes stay hidden |

A small or empty candidate list is a valid result. The rules lean towards keeping: a folder name with `oxi`, `sdk`, `studio` or `ops` in it is enough, see [open-gates.json](open-gates.json).

## Limits

- `apply` is not built. D4 and D7 are tested on `check` only.
- Rebuilt output may differ in its bytes from what was removed. That is why an executable named by digest in any record is kept.
- A digest written only in a compressed archive, or outside the home folder, is not seen.
- "In use" is true for the moment of the run.
- The recipe is recorded and not run. Rebuilding needs the network, unless packages and toolchains are still there.
- The planner looks at build folders only. For everything else that uses space, use the survey from part A.
