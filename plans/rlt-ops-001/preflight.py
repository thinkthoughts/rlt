#!/usr/bin/env python3
"""RLT-OPS-001: is there room for this run? If so, watch the space while it runs.

  python3 -I preflight.py check PROCEDURE --commit HEX [--path DIR ...]              changes nothing
  python3 -I preflight.py run   PROCEDURE --commit HEX [--path DIR ...] -- COMMAND   lock, run, watch

Give --path for every folder the run writes to. The temporary folder is always added, and Docker's when the procedure uses it.
READY or BLOCKED speaks about space only. It is no result of the research: a blocked check stays NOT_RUN.
"""
import argparse, datetime as dt, fcntl, json, os, shutil, signal, subprocess, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent; GB = 10**9
STATE = Path(os.environ.get("RLT_OPS_STATE", Path.home() / ".local/state/rlt-ops"))


def exists(p):
    p = Path(p).absolute()
    while not p.exists(): p = p.parent
    return p


def used():
    f = STATE / "budgets-used.jsonl"; return {json.loads(l)["budget"] for l in f.read_text().splitlines()} if f.exists() else set()


def budget_for(cfg, name, commit, today):
    """The usable budget, or why there is none."""
    why = "no transitional budget"
    for b in cfg["budgets"]:
        if b["procedure"] != name: continue
        if b["commit"] != commit: why = f"budget {b['id']} is for another commit"
        elif b.get("approved_by") != "Dan Hawkley" or not b.get("approved_on"): why = f"budget {b['id']} is not approved"
        elif not b["approved_on"] <= today <= b["expires"]: why = f"budget {b['id']} is outside its dates"
        elif b["id"] in used(): why = f"budget {b['id']} was used already"
        elif b["floor_gb"] < cfg["lowest_floor_gb"]: why = f"budget {b['id']} has a floor below {cfg['lowest_floor_gb']} GB"
        else: return b, ""
    return None, why


def look(a, cfg):
    out, stop = [], []; p = cfg["procedures"].get(a.procedure)
    if not p: return ["no resource entry for this procedure"], [], None, 0
    paths = [*a.path, os.environ.get("TMPDIR", tempfile.gettempdir())]
    if p["docker"]:
        r = subprocess.run(["docker", "info", "-f", "{{.DockerRootDir}}"], capture_output=True, text=True) if shutil.which("docker") else None
        if r is None or r.returncode or not r.stdout.strip(): stop.append("Docker is needed and does not answer")
        else: paths.append(r.stdout.strip())
    b, why = budget_for(cfg, a.procedure, a.commit, dt.date.today().isoformat()); peak = p["peak_gb"]; floor = cfg["reserve_gb"]
    if p["commit"] and p["commit"] != a.commit: stop.append("the resource entry is for another commit")
    if b: peak, floor = b["ceiling_gb"], b["floor_gb"]
    elif peak is None: stop.append(f"disk need never measured, and {why}")
    if b and p["peak_gb"] is not None and b["ceiling_gb"] < p["peak_gb"]: stop.append("the budget's ceiling is below the known need")
    if p.get("separate_budget") and not b: stop.append(f"this procedure needs its own approved budget: {why}")
    disks = {}
    for x in paths: x = exists(x); disks.setdefault(os.stat(x).st_dev, x)
    for x in disks.values():
        free = shutil.disk_usage(x).free / GB; out.append(f"{x}: {free:.1f} GB free; run up to {peak if peak is not None else '?'} GB, keep {floor} GB")
        if peak is not None and free < peak + floor: stop.append(f"{x}: {free:.1f} GB free, {peak + floor} GB needed" + ("" if b else f" ({why})"))
        if free < p.get("min_free_gb", 0): stop.append(f"{x}: {free:.1f} GB free; this procedure waits for {p['min_free_gb']} GB")
        if os.statvfs(x).f_favail and os.statvfs(x).f_favail < 200000: stop.append(f"{x}: few free inodes")
    return stop, out, (b, list(disks.values())), floor


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); p.add_argument("do", choices=["check", "run"]); p.add_argument("procedure"); p.add_argument("--commit", required=True); p.add_argument("--path", action="append", default=[])
    p.add_argument("--resources", default=str(HERE / "resources.json")); argv = sys.argv[1:]; cmd = argv[argv.index("--") + 1:] if "--" in argv else []; a = p.parse_args(argv[:argv.index("--")] if "--" in argv else argv)
    if not a.path: p.error("give --path for every folder the run writes to")
    cfg = json.loads(Path(a.resources).read_text()); lock = None
    if a.do == "run":
        if not cmd: p.error("give the command after --")
        STATE.mkdir(parents=True, exist_ok=True); lock = open(STATE / "heavy.lock", "w")
        try: fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError: print("BLOCKED: another heavy job is running. Nothing was started; its checks stay NOT_RUN."); return 75
    stop, out, found, floor = look(a, cfg); [print(x) for x in out]
    if stop: [print("BLOCKED:", x) for x in stop]; print("Nothing was started; its checks stay NOT_RUN."); return 75
    b, disks = found; print("READY" + (f", under budget {b['id']}" if b else ", with the full reserve"))
    if a.do == "check": return 0
    if b:
        with open(STATE / "budgets-used.jsonl", "a") as f: f.write(json.dumps({"budget": b["id"], "at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")}) + "\n")
    start = {x: shutil.disk_usage(x).free for x in disks}; low = dict(start); why = ""; peak = b["ceiling_gb"] if b else cfg["procedures"][a.procedure]["peak_gb"]
    job = subprocess.Popen(cmd, start_new_session=True)
    def end(sig=signal.SIGTERM):
        for s in (sig, signal.SIGKILL):
            try: os.killpg(job.pid, s)
            except ProcessLookupError: return
            try: job.wait(20)
            except subprocess.TimeoutExpired: continue
    try:
        while job.poll() is None:
            for x in disks:
                free = shutil.disk_usage(x).free; low[x] = min(low[x], free)
                if free < floor * GB: why = f"{x} fell below {floor} GB"
                elif start[x] - free > peak * GB: why = f"{x}: more than {peak} GB used"
            if why: end(); break
            time.sleep(float(os.environ.get("RLT_OPS_POLL", 2)))
    except KeyboardInterrupt: end(signal.SIGINT); why = "interrupted"
    for x in disks: print(f"{x}: used up to {(start[x] - low[x]) / GB:.2f} GB, {(start[x] - shutil.disk_usage(x).free) / GB:.2f} GB still in use")
    if why: print(f"INCOMPLETE: {why}. The command was stopped; its files and logs were left in place."); return 74
    print(f"ENDED: the command returned {job.returncode}. Read its own output for the result."); return job.returncode


if __name__ == "__main__":
    sys.exit(main())
