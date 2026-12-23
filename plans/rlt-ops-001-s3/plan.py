#!/usr/bin/env python3
"""RLT-OPS-001 S3: a dry-run cleanup plan. It only reads, approves nothing, and removes nothing.

  python3 -I plan.py plan > PLAN.json             the plan goes to PLAN.json, a readable summary to the screen
  python3 -I plan.py check PLAN.json              is every item still the same and still a candidate?
  python3 -I plan.py check PLAN.json --digest D   the same, and is this exactly the plan with digest D?

The only root is your home folder. Folder names can be private: keep the plan and the summary to yourself until you have read
them. You may take items out of a plan; that gives it a new digest. There is no program that carries a plan out.
"""
import argparse, hashlib, json, os, re, stat, subprocess, sys, time

HERE = os.path.dirname(os.path.realpath(__file__))
KNOWN = json.load(open(os.path.join(HERE, "..", "rlt-ops-001", "known-digests.json")))
GATES = json.load(open(os.path.join(HERE, "open-gates.json")))["names"]
FORMAT, QUIET = "rlt-ops-plan/1", 86400          # changed within a day: kept
SERVICES = ["/etc/systemd/system", "/etc/cron.d", "/etc/crontab", "/etc/nginx", "/etc/caddy", "/etc/apache2", "/etc/supervisor"]
SEAL = re.compile(r"SHA256SUMS(\..+)?|MANIFEST\.sha256")
ARCHIVE = re.compile(r"\.(tar(\.(gz|xz|zst|bz2))?|tgz|zip|bundle|age)$")
BACKEND = re.compile(r"^(oxilean-verify|rlt|rlt-kernel|nanoda(_bin)?|rlt-oxi-nanoda.*)$")
EVIDENCE = re.compile(r"(?i)(evidence|receipt|acceptance|transcript|provenance|^results?\.|^report\.|^stages\.tsv$|\.log$)")
APP = re.compile(r"(?i)^(docker-compose.*\.ya?ml|compose\.ya?ml|Caddyfile|nginx\.conf|wp-config\.php|PG_VERSION|ibdata1|\.env|.*\.(sqlite3?|db|rdb))$")
RECORD = re.compile(r"(?i)(\.(json|jsonl|md|txt|tsv|csv|ya?ml|toml|sha256|sh|py)|SHA256SUMS.*)$")
HEX = re.compile(rb"(?<![0-9a-fA-F])[0-9a-f]{64}(?![0-9a-fA-F])")
GIB = 2**30


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""): h.update(b)
    return h.hexdigest()


def git(d, *a):
    """A read-only question to git, or None if there is no clear answer."""
    try: r = subprocess.run(["git", "--no-optional-locks", "-c", "core.fsmonitor=false", "-c", "core.hooksPath=/dev/null", "-C", d, *a], capture_output=True, text=True, timeout=600)
    except (OSError, subprocess.TimeoutExpired, UnicodeDecodeError): return None
    return r.stdout.strip() if r.returncode == 0 else None


def under(p, d): return p == d or p.startswith(d + os.sep)
def head(home, p): return os.path.join(home, os.path.relpath(p, home).split(os.sep)[0])


# ---- who uses what
def processes():
    """Paths that running processes hold, and how many processes could not be looked at."""
    used, hidden = set(), 0
    for pid in filter(str.isdigit, os.listdir("/proc")):
        b = f"/proc/{pid}"
        try:
            for n in ("cwd", "exe", "root"):
                try: used.add(os.readlink(f"{b}/{n}"))
                except FileNotFoundError: pass
            for n in os.listdir(f"{b}/fd"):
                try: used.add(os.readlink(f"{b}/fd/{n}"))
                except FileNotFoundError: pass
            with open(f"{b}/maps", errors="replace") as f: used |= {l.split(None, 5)[5].strip() for l in f if len(l.split(None, 5)) == 6}
        except FileNotFoundError: pass
        except OSError: hidden += 1
    return {p.removesuffix(" (deleted)") for p in used if p.startswith("/") and p != "/"}, hidden


def containers():
    """Folders mounted into containers, stopped ones too. None if Docker is here and gives no answer."""
    def ask(*a): return subprocess.run(["docker", *a], capture_output=True, text=True, timeout=60)
    try:
        r = ask("ps", "--all", "--quiet", "--no-trunc")
        if r.returncode: return None
        ids = r.stdout.split()
        if not ids: return set()
        r = ask("inspect", "--format", "{{range .Mounts}}{{println .Source}}{{end}}", *ids); return None if r.returncode else {l for l in r.stdout.splitlines() if l.startswith("/")}
    except FileNotFoundError: return set()
    except (OSError, subprocess.TimeoutExpired): return None


def services(home):
    text, blind = [], 0; files = []
    for s in [*SERVICES, os.path.join(home, ".config/systemd/user")]:
        if os.path.isfile(s): files.append(s)
        for d, _, fs in os.walk(s): files += [os.path.join(d, f) for f in fs]
    for f in files:
        try: text.append(open(f, errors="replace").read())
        except OSError: blind += 1
    try: text.append(subprocess.run(["crontab", "-l"], capture_output=True, text=True, timeout=20).stdout)
    except (OSError, subprocess.TimeoutExpired): pass
    return "\n".join(text), blind


# ---- looking at the home folder
def kind(d, names):
    n, up = os.path.basename(d), os.path.basename(os.path.dirname(d))
    if n == "target" and names & {"CACHEDIR.TAG", ".rustc_info.json"}: return "Rust build"
    if n == ".lake": return "Lake"
    if "pyvenv.cfg" in names: return "Python environment"
    if n == "node_modules": return "Node packages"
    if up == "toolchains": return "Toolchain"
    if up in (".cache", ".cargo") and n not in ("bin",): return "Tool cache"
    return None


def look(home):
    """One walk. Build folders are noted and not entered; everything else is searched for reasons to keep things."""
    dev = os.lstat(home).st_dev; o = {"builds": [], "seals": set(), "apps": set(), "backends": [], "records": [], "blind": []}; stack = [home]
    while stack:
        d = stack.pop()
        try: ents = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError: o["blind"].append(d); continue
        names = {e.name for e in ents}; k = kind(d, names) if d != home else None
        if k == "Lake": o["builds"] += [(os.path.join(d, s), t) for s, t in (("build", "Lake build"), ("packages", "Lake packages")) if s in names]; continue
        if k: o["builds"].append((d, k)); continue
        if any(SEAL.fullmatch(n) for n in names): o["seals"].add(d)
        if d != home and any(APP.match(n) for n in names): o["apps"].add(d)
        for e in ents:
            try: st = e.stat(follow_symlinks=False)
            except OSError: o["blind"].append(e.path); continue
            if st.st_dev != dev: continue
            if stat.S_ISDIR(st.st_mode): stack.append(e.path)
            elif stat.S_ISREG(st.st_mode):
                if BACKEND.match(e.name) and st.st_mode & 0o111: o["backends"].append(e.path)
                if RECORD.search(e.name) and st.st_size < 20 * 2**20: o["records"].append(e.path)
    return o


def digests(paths, blind):
    """Every SHA-256 that any record names, and where."""
    out = {}
    for p in paths:
        try: data = open(p, "rb").read()
        except OSError: blind.append(p); continue
        for h in HEX.findall(data): out.setdefault(h.decode(), p)
    return out


def inspect(item, kind_, dev):
    """Everything about one build folder: identity, size, and what is inside that must not be lost."""
    h = hashlib.sha256(); links = {}; r = {"files": 0, "newest": 0, "why": [], "exe": [], "bytes": 0}; stack = [item]; st = os.lstat(item)
    if not stat.S_ISDIR(st.st_mode) or os.path.realpath(item) != item: r["why"].append("it is, or lies behind, a link"); return r
    if st.st_dev != dev: r["why"].append("on another disk"); return r
    def note(st, p): h.update(f"{p}\0{st.st_mode} {st.st_size} {st.st_mtime_ns} {st.st_ctime_ns} {st.st_ino} {st.st_nlink}\0".encode("utf-8", "surrogateescape")); r["newest"] = max(r["newest"], st.st_mtime, st.st_ctime)
    note(st, "."); r["bytes"] += st.st_blocks * 512; r["inode"], r["device"] = st.st_ino, st.st_dev
    while stack:
        d = stack.pop()
        try: ents = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError: r["why"].append("part of it cannot be read"); continue
        rel = os.path.relpath(d, item); ours = kind_ != "Lake packages" or f"{os.sep}.lake" in os.sep + rel          # package sources are checked by git instead
        for e in ents:
            try: st = e.stat(follow_symlinks=False)
            except OSError: r["why"].append("part of it cannot be read"); continue
            note(st, os.path.join(rel, e.name)); m = st.st_mode
            if stat.S_ISDIR(m):
                if st.st_dev != dev: r["why"].append("another disk is mounted inside"); continue
                r["bytes"] += st.st_blocks * 512; stack.append(e.path)
                if ours and EVIDENCE.search(e.name): r["why"].append(f"may hold evidence: {os.path.join(rel, e.name)}")
                continue
            if stat.S_ISLNK(m): h.update(os.readlink(e.path).encode("utf-8", "surrogateescape"))
            elif not stat.S_ISREG(m): r["why"].append("holds something that is neither file, folder nor link"); continue
            r["files"] += 1; x = links.setdefault(st.st_ino, [st.st_nlink, 0, st.st_blocks * 512]); x[1] += 1
            if ours and (SEAL.fullmatch(e.name) or ARCHIVE.search(e.name) or EVIDENCE.search(e.name)): r["why"].append(f"may hold evidence: {os.path.join(rel, e.name)}")
            if stat.S_ISREG(m) and (m & 0o111 or re.search(r"\.so(\.|$)", e.name)): r["exe"].append(e.path)
    r["bytes"] += sum(b for n, seen, b in links.values() if seen == n); r["shared"] = sum(b for n, seen, b in links.values() if seen != n); r["state"] = h.hexdigest(); return r


def recipe(item, k):
    """(how to rebuild it, None) or (None, why that is not proven)."""
    base = os.path.dirname(item) if k == "Rust build" else os.path.dirname(os.path.dirname(item)); has = lambda n: os.path.isfile(os.path.join(base, n)) and not os.path.islink(os.path.join(base, n))
    inside = git(base, "rev-parse", "--show-toplevel"); commit = git(base, "rev-parse", "HEAD") if inside else None
    q = base
    while not inside and q != os.path.dirname(q):
        if os.path.lexists(os.path.join(q, ".git")): return None, "it lies in a Git repository that gives no answer"
        q = os.path.dirname(q)
    if inside and git(base, "ls-files", "--", item) != "": return None, "Git tracks files in it"
    if k == "Rust build":
        if not has("Cargo.toml") or not has("Cargo.lock"): return None, "Cargo.toml or Cargo.lock is missing beside it"
        return {"command": "cargo build --locked", "in": base, "commit": commit, "lock_sha256": sha(os.path.join(base, "Cargo.lock"))}, None
    if not has("lean-toolchain") or not (has("lakefile.lean") or has("lakefile.toml")): return None, "lean-toolchain or the lakefile is missing beside it"
    if k == "Lake build": return {"command": "lake build", "in": base, "commit": commit, "toolchain": open(os.path.join(base, "lean-toolchain")).read().strip()[:80]}, None
    try: want = {p["name"].strip("«»"): p for p in json.load(open(os.path.join(base, "lake-manifest.json")))["packages"] if p.get("type") == "git"}
    except (OSError, ValueError, KeyError, TypeError, AttributeError): return None, "lake-manifest.json is missing or unreadable"
    for n in sorted(os.listdir(item)):
        d = os.path.join(item, n); p = want.get(n)
        if not p: return None, f"package {n} is not in the manifest"
        if not os.path.isdir(os.path.join(d, ".git")) or git(d, "rev-parse", "HEAD") != p.get("rev"): return None, f"package {n} is at another revision than the manifest"
        s = git(d, "status", "--porcelain", "--ignored=matching", "--untracked-files=all")
        if s is None or any(l not in ("!! .lake/", "!! build/", "!! .lake/build/") for l in s.splitlines()): return None, f"package {n} has local files or changes"
        if git(d, "rev-list", "--count", "HEAD", "--branches", "--not", "--remotes", "--tags") != "0" or git(d, "for-each-ref", "refs/stash") != "": return None, f"package {n} has commits that may exist only here"
    return {"command": "lake exe cache get, or lake build", "in": base, "commit": commit, "manifest_sha256": sha(os.path.join(base, "lake-manifest.json"))}, None


def survey():
    home = os.path.realpath(os.path.expanduser("~")); dev = os.lstat(home).st_dev; now = time.time(); o = look(home); named = digests(o["records"], o["blind"]); used, hidden = processes(); mounts = containers(); text, dark = services(home)
    whole = {}          # run folders kept as a whole
    for p in o["backends"]:
        if sha(p) in KNOWN["executables"]: whole[head(home, p)] = "holds an accepted backend"
    seen = [(p, k, inspect(p, k, dev)) for p, k in sorted(o["builds"])]; hashes = {}
    for p, k, r in seen:
        for x in r["exe"]:
            try: hashes[x] = sha(x)
            except OSError: r["why"].append("part of it cannot be read")
            if hashes.get(x) in KNOWN["executables"]: whole[head(home, x)] = "holds an accepted backend"
    plan, review, kept = [], [], []
    for p, k, r in seen:
        top = head(home, p); name = os.path.basename(top); why = list(dict.fromkeys(r["why"])); up = []; q = os.path.dirname(p)
        while under(q, home) and q != home: up.append(q); q = os.path.dirname(q)
        if top in whole: why.insert(0, f"run folder {whole[top]}")
        if name.startswith("."): why.append("in a hidden folder")
        g = next((g for g in GATES if g in name.lower()), None)
        if g: why.append(f"open gate or archive folder ({g})")
        if any(q in o["seals"] for q in up) or home in o["seals"]: why.append("inside a sealed folder")
        if any(EVIDENCE.search(os.path.basename(q)) for q in up): why.append("inside an evidence folder")
        if any(q in o["apps"] for q in up): why.append("part of another application")
        if re.search(re.escape(top) + r"(?![\w.-])", text): why.append("a service or scheduled job names its folder")
        if any(under(u, p) for u in used): why.append("in use by a running process")
        if mounts and any(under(m, p) or under(p, m) for m in mounts): why.append("mounted into a container")
        if now - r["newest"] < QUIET: why.append("changed within the last day")
        for x in r["exe"]:
            if BACKEND.match(os.path.basename(x)) and hashes.get(x) not in KNOWN["executables"]: why.append(f"possible backend: {os.path.relpath(x, p)}"); break
        rec = next((named[hashes[x]] for x in r["exe"] if hashes.get(x) in named), None)
        if rec: why.append(f"a record names an executable in it: {os.path.relpath(rec, home)}")
        row = {"path": p, "kind": k, "bytes": r["bytes"]}
        if why: kept.append(row | {"why": why}); continue
        if k not in ("Rust build", "Lake build", "Lake packages"): review.append(row | {"why": ["this version cannot prove how to rebuild it"]}); continue
        how, no = recipe(p, k)
        if no: review.append(row | {"why": [no]}); continue
        plan.append(row | {"files": r["files"], "inode": r["inode"], "device": r["device"], "state": r["state"], "shared_bytes": r["shared"], "rebuild": how, "reason": "build output; its sources and lock file stay"})
    view = {"processes_not_visible": hidden, "docker": "not answered" if mounts is None else "asked", "service_files_not_readable": dark, "places_not_readable": len(o["blind"])}
    return {"format": FORMAT, "home": home, "made": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(now)), "status": "DRY RUN. Approves nothing. Automated deletion is not authorized", "planner_sha256": sha(os.path.realpath(__file__)), "view": view, "items": plan, "bytes": sum(x["bytes"] for x in plan), "review": review, "kept": kept}


def partial(v): return v["processes_not_visible"] or v["docker"] != "asked" or v["service_files_not_readable"] or v["places_not_readable"]


def summary(p, digest, out):
    say = lambda *a: print(*a, file=out); size = lambda n: f"{n / GIB:8.2f} GiB"; rel = lambda x: "~/" + os.path.relpath(x, p["home"]); most = lambda rows: sorted(rows, key=lambda x: -x["bytes"])
    say("RLT-OPS-001 S3, dry run. Nothing was changed, nothing is approved.\n"); say(f"Candidates: {len(p['items'])}, together {p['bytes'] / GIB:.2f} GiB")
    for x in most(p["items"]): say(size(x["bytes"]), x["kind"], rel(x["path"]))
    say(f"\nFor your review, not in the plan: {len(p['review'])}, together {sum(x['bytes'] for x in p['review']) / GIB:.2f} GiB")
    for x in most(p["review"])[:30]: say(size(x["bytes"]), x["kind"], rel(x["path"]), "|", x["why"][0])
    say(f"\nKept: {len(p['kept'])}, together {sum(x['bytes'] for x in p['kept']) / GIB:.2f} GiB")
    for x in most(p["kept"])[:40]: say(size(x["bytes"]), x["kind"], rel(x["path"]), "|", "; ".join(x["why"][:2]) + (f"; and {len(x['why']) - 2} more" if len(x["why"]) > 2 else ""))
    v = p["view"]; say(f"\nView: {'LIMITED' if partial(v) else 'FULL'}. Processes not visible {v['processes_not_visible']}, Docker {v['docker']}, service files not readable {v['service_files_not_readable']}, places not readable {v['places_not_readable']}"); say(f"PLAN_SHA256={digest}")


def check(a):
    bad = []
    try: data = open(a.plan, "rb").read(); p = json.loads(data); items = p["items"]; paths = [x["path"] for x in items]
    except (OSError, ValueError, KeyError, TypeError) as e: print(f"REFUSED: the plan is unreadable: {type(e).__name__}"); return 1
    if a.digest and hashlib.sha256(data).hexdigest() != a.digest: print("REFUSED: this is another plan than the one with that digest"); return 1
    now = survey(); real = {x["path"]: x for x in now["items"]}; other = {x["path"]: x["why"] for x in now["review"] + now["kept"]}
    if p.get("format") != FORMAT or p.get("home") != now["home"] or p.get("planner_sha256") != now["planner_sha256"]: bad.append("made by another planner, or for another home folder")
    if len(set(map(str, paths))) != len(paths) or not items: bad.append("empty, or an item is repeated")
    for x in items:
        y = real.get(x["path"]) if isinstance(x["path"], str) else None
        if y is None: bad.append(f"{x['path']}: not a candidate: {'; '.join(other.get(x['path'], ['unknown to the planner'])) if isinstance(x['path'], str) else 'no path'}")
        elif x != y: bad.append(f"{x['path']}: changed since the plan, or the entry was edited")
    if p.get("bytes") != sum(x.get("bytes", 0) for x in items if isinstance(x.get("bytes"), int)): bad.append("the sum does not match the items")
    for b in bad: print("WRONG", b)
    if bad: print("REFUSED: make a new plan"); return 1
    print(f"{len(items)} items, {p['bytes'] / GIB:.2f} GiB, all unchanged and still candidates; view {'LIMITED' if partial(now['view']) else 'FULL'}\nPLAN_CHECK=GOOD. This approves nothing."); return 0


def main(argv=None):
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); s = q.add_subparsers(dest="do", required=True); s.add_parser("plan"); x = s.add_parser("check"); x.add_argument("plan"); x.add_argument("--digest"); a = q.parse_args(argv)
    if os.geteuid() == 0: print("REFUSED: run this as the ordinary user who owns the home folder", file=sys.stderr); return 1
    if a.do == "check": return check(a)
    p = survey(); text = json.dumps(p, indent=1, sort_keys=True) + "\n"; sys.stdout.write(text); sys.stdout.flush(); summary(p, hashlib.sha256(text.encode()).hexdigest(), sys.stderr); return 0


if __name__ == "__main__":
    sys.exit(main())
