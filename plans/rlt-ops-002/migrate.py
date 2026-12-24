#!/usr/bin/env python3
"""RLT-OPS-002: move finished workspaces off the server, encrypted, and prove it. Removes nothing.

On the server (reads the home folder; writes small receipts to ~/ops-002 only)
  migrate.py inventory [--split DIR] > ~/ops-002/inventory.json      rank workspaces by what they would free
  migrate.py parts-test --store ~/store.json                         once: does a locked upload in parts work here?
  migrate.py plan --completed NAME ... > PLAN.json                   what could go now, what waits, and why
On the Mac
  migrate.py pull NAME ... --server S --disk DIR                     stream both parts to the disk, read them back
  migrate.py prove NAME ... --identity KEY --to DIR                  restore on a disk that holds permissions and links; compare
  migrate.py evidence NAME ... --server S                            core part through the server into the locked bucket
  migrate.py report NAME ... --server S                              give the finished receipts back to the server
Used by the Mac on the server, over ssh: stream, receipt, store-in, accept

There is no command that removes a workspace. The plan is a list for Dan to approve. Names of folders can be private.
"""
import argparse, contextlib, datetime as dt, fcntl, gzip, hashlib, importlib.util, io, json, os, re, shlex, stat, subprocess, sys, tarfile, tempfile, threading, time
from pathlib import Path

HERE = Path(__file__).resolve().parent; sys.dont_write_bytecode = True
PINS = {"archive": ("rlt-ops-001/archive.py", "a82fa9ff8e99d826180412117166794fc3379be7081784ba3ab887a5f972daf0"), "partc": ("rlt-ops-001-c/partc.py", "2d5ea80c20b6e1f4f05937facdd172b30c0d8fbd2d48aa607d8e0f8f27718eec"),
        "b2send": ("rlt-ops-001-b2-f1/b2send.py", "49d5fa26b091cf29e81037078fa6bb535e552380da5f309daf9956a06f7a1aa5"), "s3plan": ("rlt-ops-001-s3/plan.py", "3b229b8d52ed0eaaa8f305b6fd616621a50491ebeeeac6be23055621d6179ce2")}


def tool(name):
    rel, want = PINS[name]; f = HERE.parent / rel
    if not f.is_file() or hashlib.sha256(f.read_bytes()).hexdigest() != want: raise SystemExit(f"REFUSED: {rel} differs from the pinned version")
    s = importlib.util.spec_from_file_location(name, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


A, C, P = tool("archive"), tool("partc"), tool("s3plan"); Refused, need, dump = A.Refused, A.need, A.dump
ACTIVE = json.loads((HERE / "active.json").read_text())["names"]
INVENTORY, BUILDS, PLAN, MANIFEST = "rlt-ops-002-inventory/1", "rlt-ops-002-builds/1", "rlt-ops-002-plan/1", "RLT-OPS-002-MANIFEST.json"
QUIET, GOAL, GB, SPARE = 86400, 100 * 10**9, 10**9, 2 * 2**30
APP = re.compile(r"^(docker-compose.*\.ya?ml|compose\.ya?ml|Caddyfile|nginx\.conf|wp-config\.php|PG_VERSION|ibdata1)$")
THIRD = {"Python environment", "Node packages", "Lean toolchain", "Rust toolchain", "Tool cache"}; NARROW = re.compile(r"(?i)(evidence|receipt|acceptance)")
TEXT = re.compile(r"(?i)(\.(toml|cfg|conf|sh|bash|py|pth|env|ya?ml|service|mk)|^\.?(bashrc|profile|bash_profile|zshrc|env|Makefile))$"); OURS = re.compile(r"^(rlt-)?ops-")          # our own lists name every workspace
REMOTE = "~/rlt-ops-002/plans/rlt-ops-002/migrate.py"; PARTS_AT = 64 * 2**20
say = lambda *a: print(*a, file=sys.stderr, flush=True)
home = lambda: Path(os.path.realpath(os.path.expanduser("~")))
work = lambda: Path(os.path.expanduser("~")) / "ops-002"
slug = lambda n: n if re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{2,60}", n) else re.sub(r"[^A-Za-z0-9._-]", "_", n).lstrip("._-")[:50] + "-" + hashlib.sha256(n.encode("utf-8", "surrogateescape")).hexdigest()[:8]


# ---- looking
def kind(d, names):
    n = os.path.basename(d); up = os.path.basename(os.path.dirname(d))
    if "pyvenv.cfg" in names: return "Python environment"
    if n == "node_modules": return "Node packages"
    if up == ".lake" and n in ("build", "packages"): return f"Lake {n}"
    if {"bin", "lib"} <= names and os.path.isfile(os.path.join(d, "bin/lean")): return "Lean toolchain"
    if {"bin", "lib"} <= names and os.path.isfile(os.path.join(d, "bin/rustc")): return "Rust toolchain"
    if names & {"CACHEDIR.TAG", ".rustc_info.json"}: return "Rust build" if ".rustc_info.json" in names or n == "target" else "Tool cache"
    if "CMakeCache.txt" in names: return "CMake build"
    if n in (".elan", ".rustup", ".cargo", ".npm", ".cache"): return "Tool cache"
    return None


def walk(top, skip=(), base=None):
    """(relative path, lstat) of everything under top, in a fixed order. Skipped folders are left out whole."""
    base = base or top; dev = os.lstat(top).st_dev; stack = [str(top)]; yield os.path.relpath(top, base), os.lstat(top)
    while stack:
        d = stack.pop()
        try: ents = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError: raise Refused(f"unreadable: {os.path.relpath(d, base)}")
        for e in ents:
            st = e.stat(follow_symlinks=False)
            if stat.S_ISDIR(st.st_mode):
                if e.path in skip: continue
                need(st.st_dev == dev, f"another disk is mounted at {os.path.relpath(e.path, base)}"); stack.append(e.path)
            yield os.path.relpath(e.path, base), st


def fingerprint(rows):
    """Identity, size and times, without reading contents. For folders only name and mode, since their times follow their contents."""
    h = hashlib.sha256()
    for rel, st in rows: h.update(f"{rel}\0{st.st_mode}{'' if stat.S_ISDIR(st.st_mode) else f' {st.st_size} {st.st_mtime_ns} {st.st_ctime_ns} {st.st_ino}'}\0".encode("utf-8", "surrogateescape"))
    return h.hexdigest()


def freed(rows):
    """What the disk gains if exactly these go: files with another link elsewhere count as nothing."""
    links, n = {}, 0
    for _, st in rows:
        if stat.S_ISDIR(st.st_mode): n += st.st_blocks * 512
        else: x = links.setdefault(st.st_ino, [st.st_nlink, 0, st.st_blocks * 512]); x[1] += 1
    return n + sum(b for want, seen, b in links.values() if want == seen)


def part_rows(u, part):
    """The entries of one part of a workspace, as the inventory split it."""
    top = Path(u["path"]); items = {b["path"]: set(b["keep"]) for b in u["builds"]}
    if part == "core":
        yield from walk(top, skip=items)
        for p, keep in sorted(items.items()):
            for rel in sorted(keep): yield rel, os.lstat(top / rel)
    else:
        for p, keep in sorted(items.items()):
            for rel, st in walk(p, base=top):
                if rel not in keep: yield rel, st


def repos(top):
    """Git repositories in the core of a workspace: folders with .git, and .git files that point elsewhere."""
    return [r[:-5] or "." for r in top if r == ".git" or r.endswith("/.git")]


def git_facts(d, unit):
    g = lambda *a: P.git(str(d), *a); f = Path(d, ".git"); out = []
    try:
        if not f.is_dir(): out.append(os.path.realpath(os.path.join(d, f.read_text().split("gitdir:", 1)[1].strip())))
        else:
            if (f / "objects/info/alternates").exists(): out += [os.path.realpath(os.path.join(f / "objects", l)) for l in (f / "objects/info/alternates").read_text().splitlines() if l]
    except (OSError, IndexError, UnicodeDecodeError): out.append("?")
    users = []
    for w in (f / "worktrees").glob("*/gitdir") if (f / "worktrees").is_dir() else []:
        with contextlib.suppress(OSError):
            q = os.path.dirname(w.read_text().strip())
            if os.path.isdir(q) and not P.under(os.path.realpath(q), unit): users.append(q)
    refs = g("for-each-ref", "--format=%(refname) %(objectname)"); status = g("status", "--porcelain=v2", "--untracked-files=normal")
    return {"repo": os.path.relpath(d, unit), "head": g("rev-parse", "HEAD"), "branch": g("symbolic-ref", "--short", "-q", "HEAD"), "refs_sha256": hashlib.sha256((refs or "").encode()).hexdigest(), "changes": None if status is None else len(status.splitlines()), "stashes": len((g("stash", "list") or "").splitlines()),
            "commits_only_here": g("rev-list", "--count", "HEAD", "--branches", "--not", "--remotes", "--tags"), "outside": [x for x in out if x == "?" or not P.under(x, unit)], "used_by": users,
            "names": [n for n in (g("for-each-ref", "--format=%(refname:short)", "refs/heads") or "").splitlines()] + (g("for-each-ref", "--points-at", "HEAD", "--format=%(refname:short)", "refs/remotes") or "").splitlines()}


def local_packages(item):
    """Lake packages with work that exists only here: changes, extra files, commits, or no Git data at all."""
    out = []
    for n in sorted(os.listdir(item)):
        d = os.path.join(item, n)
        if not os.path.isdir(d) or os.path.islink(d): continue
        s = P.git(d, "status", "--porcelain", "--ignored=matching", "--untracked-files=all") if os.path.lexists(os.path.join(d, ".git")) else None
        if s is None or any(l not in ("!! .lake/", "!! build/", "!! .lake/build/") for l in s.splitlines()) or P.git(d, "rev-list", "--count", "HEAD", "--branches", "--not", "--remotes", "--tags") != "0" or P.git(d, "for-each-ref", "refs/stash") != "": out.append(d)
    return out


def look_at(top):
    """One workspace: its build folders, and what its core contains."""
    u = {"path": str(top), "found": [], "core": [], "records": [], "backends": [], "apps": [], "links": [], "error": None}; stack = [str(top)]; dev = os.lstat(top).st_dev
    while stack:
        d = stack.pop()
        try: ents = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError: u["error"] = f"unreadable: {os.path.relpath(d, top)}"; continue
        names = {e.name for e in ents}; k = kind(d, names) if d != str(top) else None
        if k: u["found"].append((d, k)); continue
        for e in ents:
            rel = os.path.relpath(e.path, top); st = e.stat(follow_symlinks=False); m = st.st_mode; u["core"].append(rel)
            if stat.S_ISDIR(m):
                if st.st_dev != dev: u["error"] = f"another disk is mounted at {rel}"; continue
                stack.append(e.path)
            elif stat.S_ISLNK(m): u["links"].append(e.path)
            elif stat.S_ISREG(m):
                if P.BACKEND.match(e.name) and m & 0o111: u["backends"].append(e.path)
                if P.RECORD.search(e.name) and st.st_size < 20 * 2**20: u["records"].append(e.path)
                if APP.match(e.name): u["apps"].append(rel)
    return u


def evidence_in(item, k, top, named, notes):
    """Files inside a build folder that must be treated as evidence, and whether an accepted backend is among them."""
    keep, accepted = [], False; whole = local_packages(item) if k == "Lake packages" else []
    if whole: notes.append(f"{len(whole)} Lake packages with local work")
    for rel, st in walk(item, base=top):
        p = os.path.join(top, rel); n = os.path.basename(rel); inner = os.path.relpath(p, item)
        if stat.S_ISDIR(st.st_mode): continue
        ours = k != "Lake packages" or "/.lake/" in "/" + inner; odd = False
        if any(P.under(p, w) for w in whole): odd = True
        elif k in THIRD: odd = bool(P.SEAL.fullmatch(n) or NARROW.search(n))
        elif ours: odd = bool(P.SEAL.fullmatch(n) or P.ARCHIVE.search(n) or any(P.EVIDENCE.search(x) for x in inner.split("/")))
        if stat.S_ISREG(st.st_mode) and (st.st_mode & 0o111 or re.search(r"\.so(\.|$)", n)):
            h = P.sha(p); accepted |= h in P.KNOWN["executables"]; odd |= h in named or bool(P.BACKEND.match(n))
        if odd: keep.append(rel)
    return keep, accepted


def inventory(splits=(), quiet=None):
    h = home(); quiet = QUIET if quiet is None else quiet; dev = os.lstat(h).st_dev; tops, hidden, loose = [], [], 0; splits = {os.path.realpath(os.path.expanduser(s)) for s in splits}
    def add(d):
        nonlocal loose
        for e in sorted(os.scandir(d), key=lambda e: e.name):
            st = e.stat(follow_symlinks=False)
            if not stat.S_ISDIR(st.st_mode): loose += st.st_blocks * 512
            elif st.st_dev != dev: pass
            elif e.name.startswith(".") and d == str(h): hidden.append(e.path)
            elif e.path in splits: add(e.path)
            else: tops.append(e.path)
    for s in splits: need(P.under(s, str(h)) and s != str(h) and os.path.isdir(s), f"--split needs a folder in your home folder: {s}"); need(not [n for n in os.listdir(s) if n == ".git" or P.SEAL.fullmatch(n)], f"this is one workspace and stays whole: {s}")
    add(str(h)); seen = [look_at(t) for t in tops]; named = P.digests([r for u in seen for r in u["records"]], []); used, blind = P.processes(); mounts = P.containers(); text, dark = P.services(str(h)); units = []
    for u in seen:
        top = u["path"]; name = os.path.relpath(top, h); why, notes, builds = [], [], []
        if any(P.sha(b) in P.KNOWN["executables"] for b in u["backends"]): why.append("holds an accepted backend")
        try:
            need(not u["error"], u["error"])
            for p, k in sorted(u["found"]):
                base = os.path.dirname(p)
                if P.git(base, "rev-parse", "HEAD") is not None and P.git(base, "ls-files", "--", p) != "": notes.append(f"Git tracks files in {os.path.relpath(p, top)}: all of it is core"); continue
                keep, acc = evidence_in(p, k, top, named, notes)
                if acc: why.append("holds an accepted backend")
                if len(keep) > 20000: notes.append(f"{os.path.relpath(p, top)}: too much evidence inside, all of it is core"); continue
                builds.append({"path": p, "kind": k, "keep": keep})
            row = {"name": name, "path": top, "builds": builds}; core, rest = list(part_rows(row, "core")), list(part_rows(row, "builds"))
            for b in builds: mine = set(b["keep"]); b["bytes"] = freed([(r, s) for r, s in walk(b["path"], base=top) if r not in mine])
            odd = [r for r, s in core + rest if not (stat.S_ISREG(s.st_mode) or stat.S_ISDIR(s.st_mode) or stat.S_ISLNK(s.st_mode) or stat.S_ISSOCK(s.st_mode))]; need(not odd, f"holds a device or pipe: {odd[:1]}")
            for r, s in core + rest: need(not stat.S_ISREG(s.st_mode) or os.access(os.path.join(top, r), os.R_OK), f"unreadable: {r}")
            row |= {"now": sum(b["bytes"] for b in builds), "later": freed(core), "core_state": fingerprint(core), "builds_state": fingerprint(rest), "core_size": sum(s.st_size for _, s in core if stat.S_ISREG(s.st_mode)), "builds_size": sum(s.st_size for _, s in rest if stat.S_ISREG(s.st_mode))}
            newest = max(max(s.st_mtime, s.st_ctime) for _, s in core + rest)
            if time.time() - newest < quiet: why.append("changed within the last day")
            row["git"] = [git_facts(os.path.join(top, r) if r != "." else top, top) for r in repos(u["core"])]
        except (Refused, OSError) as e: row = {"name": name, "path": top, "builds": [], "now": 0, "later": 0, "git": []}; why.append(f"cannot be archived whole: {e}")
        for g in row["git"]:
            if g["outside"]: why.append(f"Git data lies outside it ({g['repo']})")
            if g["used_by"]: why.append(f"a Git worktree elsewhere uses {g['repo']}")
            hit = next((n for n in g["names"] for a in ACTIVE if a in n.lower()), None)
            if hit: why.append(f"active branch {hit}")
        hit = next((a for a in ACTIVE if a in name.lower()), None)
        if hit: why.append(f"active or queued work ({hit})")
        if u["apps"]: why.append(f"another application ({u['apps'][0]})")
        if any(P.under(x, top) for x in used): why.append("in use by a running process")
        if mounts and any(P.under(m, top) or P.under(top, m) for m in mounts): why.append("mounted into a container")
        if re.search(re.escape(top) + r"(?![\w.-])", text): why.append("a service or scheduled job names it")
        units.append(row | {"why": why, "notes": notes})
    # what active work, start files and links refer to
    seenby = {u["path"]: u for u in seen}; busy = [u for u in units if u["why"]]; files = [(u["name"], r) for u in busy if not OURS.match(u["name"]) for r in seenby[u["path"]]["records"] + [str(f) for d, k in seenby[u["path"]]["found"] if k == "Python environment" for f in [Path(d, "pyvenv.cfg"), *Path(d).glob("lib/python*/site-packages/*.pth")]]] + [("your settings", os.path.join(d, f)) for x in hidden if os.path.basename(x) in (".local", ".config") for d, _, fs in os.walk(x) for f in fs if TEXT.search(f)] + [("your settings", e.path) for e in os.scandir(h) if e.is_file(follow_symlinks=False) and TEXT.search(e.name) and not OURS.match(e.name)]
    free = {u["path"]: u for u in units if not u["why"]}; links = [l for u in seen for l in u["links"]] + [os.path.join(d, n) for x in hidden for d, ds, fs in os.walk(x) for n in ds + fs if os.path.islink(os.path.join(d, n))]
    if free:
        find = {p: re.compile(rb"(?<![\w.-])" + re.escape(os.path.basename(p).encode("utf-8", "surrogateescape")) + rb"(?![\w-])") for p in free}
        for who, f in files:
            try:
                if os.path.getsize(f) > 5 * 2**20: continue
                data = Path(f).read_bytes()
            except OSError: continue
            for p, x in find.items():
                if not free[p]["why"] and os.path.basename(p).encode("utf-8", "surrogateescape") in data and x.search(data):
                    if TEXT.search(os.path.basename(f)): free[p]["why"].append(f"{who} refers to it: {os.path.basename(f)}")
                    elif len(free[p]["notes"]) < 4: free[p]["notes"].append(f"mentioned in {who}: {os.path.basename(f)}")
        for l in links:
            t = os.path.realpath(l)
            for p, u in free.items():
                if P.under(t, p) and not P.under(l, p) and not u["why"]: u["why"].append(f"a link elsewhere points into it: {os.path.relpath(l, h)}")
    units.sort(key=lambda u: (bool(u["why"]), -u["now"], -u["later"])); pick, total = [], 0
    for u in units:
        if not u["why"] and u["now"] >= 50 * 10**6 and total < GOAL: pick.append(u["name"]); total += u["now"]
    others = []
    for x in hidden:
        with contextlib.suppress(OSError, Refused): others.append([os.path.basename(x), freed(walk(x))])
    v = os.statvfs(h); return {"format": INVENTORY, "home": str(h), "made": A.stamp(A.now()), "host": A.host(), "tool_sha256": P.sha(__file__), "units": units, "proposal": pick, "proposal_now": total, "hidden": sorted(others, key=lambda x: -x[1]), "loose": loose, "free": v.f_bavail * v.f_frsize,
        "view": {"processes_not_visible": blind, "docker": "not answered" if mounts is None else "asked", "service_files_not_readable": dark}}


def show(inv):
    g = lambda n: f"{n / GB:8.2f}"; ok = [u for u in inv["units"] if not u["why"]]; no = [u for u in inv["units"] if u["why"]]
    say(f"RLT-OPS-002 inventory. Nothing was changed. Free now: {inv['free'] / GB:.1f} GB. Sizes in GB.\n\nCANDIDATES, if you confirm that they are completed\n     now    later  workspace"); [say(g(u["now"]), g(u["later"]), "", u["name"], *(["|", "; ".join(u["notes"][:2])] if u["notes"] else [])) for u in ok[:60]]
    say(f"{g(sum(u['now'] for u in ok))} {g(sum(u['later'] for u in ok))}  together\n  now: build folders, after the copy on the disk is proven. later: the rest, 30 days after ARCHIVED"); say("\nPROTECTED"); [say(g(u["now"]), g(u["later"]), "", u["name"], "|", "; ".join(u["why"][:3])) for u in sorted(no, key=lambda u: -u["now"] - u["later"])[:60]]; say(f"{g(sum(u['now'] for u in no))} {g(sum(u['later'] for u in no))}  together")
    say("\nOUTSIDE THIS TOOL, for your information"); [say(g(n), "         ", "~/" + x) for x, n in inv["hidden"][:12] if n > 50 * 10**6]; say(g(inv["loose"]), "          loose files in the home folder"); v = inv["view"]; say(f"\nView: processes of others not visible {v['processes_not_visible']}, Docker {v['docker']}, service files not readable {v['service_files_not_readable']}")
    say(f"\nPROPOSED ORDER, {inv['proposal_now'] / GB:.1f} GB now:"); [say(f"  {i}. {n}") for i, n in enumerate(inv["proposal"], 1)]; gap = 50 * GB - inv["proposal_now"]
    if gap > 0: say(f"This is {gap / GB:.1f} GB short of the 50 GB goal. The PROTECTED and OUTSIDE lists show where the rest lies.")


# ---- server side of a move
def load_inventory(path):
    try: inv = json.loads(Path(path).read_text())
    except (OSError, ValueError): raise Refused("no readable inventory; run migrate.py inventory first")
    need(inv.get("format") == INVENTORY and inv.get("home") == str(home()) and inv.get("host") == A.host() and inv.get("tool_sha256") == P.sha(__file__), "this inventory is from another machine or another version; make a new one"); return inv


def private_data(top, rows):
    hits = []; keys = []
    for rel, st in rows:
        if A.NAMES.search(rel): hits.append(f"{rel}: file name")
        if not stat.S_ISREG(st.st_mode): continue
        tail = b""; kinds = set()
        with open(os.path.join(top, rel), "rb") as f:
            for b in iter(lambda: f.read(1 << 20), b""):
                w = tail + b; kinds |= {k for k, x in A.SECRETS if re.search(x, w)}; tail = b[-200:]
                if C.PRIVATE.search(w): keys.append(rel)
        hits += [f"{rel}: looks like a {k}" for k in sorted(kinds)]
    return hits, sorted(set(keys))


def content(m):
    """One digest for what a part contains, independent of times and inode numbers."""
    return hashlib.sha256(json.dumps(sorted([r, e["t"], e.get("m"), e.get("h"), e.get("to")] for r, e in m.items() if e["t"] != "d")).encode()).hexdigest()


def write_tar(out, top, rows, extra):
    """Stream the entries, digesting each file as it is read, then the manifest as the last entry."""
    m = {}; inodes = {}
    with tarfile.open(fileobj=out, mode="w|", format=tarfile.PAX_FORMAT, bufsize=1 << 20) as t:
        for rel, st in rows:
            need(rel != MANIFEST, f"{MANIFEST} is a reserved name"); i = tarfile.TarInfo(rel); i.mode = stat.S_IMODE(st.st_mode); i.mtime = int(st.st_mtime); i.uid, i.gid = st.st_uid, st.st_gid; p = os.path.join(top, rel); e = {"m": i.mode, "n": st.st_mtime_ns, "u": st.st_uid, "g": st.st_gid}
            with contextlib.suppress(OSError, AttributeError):
                x = {n: os.getxattr(p, n, follow_symlinks=False).hex() for n in os.listxattr(p, follow_symlinks=False)}
                if x: e["x"] = x
            if stat.S_ISSOCK(st.st_mode): m[rel] = e | {"t": "s"}; continue
            if stat.S_ISDIR(st.st_mode): i.type = tarfile.DIRTYPE; e["t"] = "d"
            elif stat.S_ISLNK(st.st_mode): i.type = tarfile.SYMTYPE; i.linkname = os.readlink(p); e |= {"t": "l", "to": i.linkname}
            elif st.st_ino in inodes: i.type = tarfile.LNKTYPE; i.linkname = inodes[st.st_ino]; e |= {"t": "h", "to": i.linkname}
            else:
                if st.st_nlink > 1: inodes[st.st_ino] = rel
                i.size = st.st_size
                with open(p, "rb") as f: h = A.Hashing(f); t.addfile(i, h); need(not f.read(1), f"changed while streaming: {rel}")
                m[rel] = e | {"t": "f", "s": st.st_size, "h": h.h.hexdigest()}; continue
            t.addfile(i); m[rel] = e
        data = extra(m); i = tarfile.TarInfo(MANIFEST); i.size = len(data); i.mode = 0o644; t.addfile(i, io.BytesIO(data))
    return m, data


def stream(a, sink=None):
    """Read one part, pack, encrypt, and send it to standard output. The server keeps only the receipt."""
    sink = sink or sys.stdout.buffer; inv = load_inventory(a.inventory); u = next((u for u in inv["units"] if u["name"] == a.name), None); need(u, "not a workspace in the inventory"); need(not u["why"], f"protected: {'; '.join(u['why'])}"); need(a.part == "core" or u["builds"], "this workspace has no build folders")
    v, exe = C.age_version(); keys = C.public_keys(a.public); top = u["path"]; rows = list(part_rows(u, a.part)); state = u[f"{a.part}_state"]; need(fingerprint(rows) == state, "changed since the inventory; make a new one")
    need(not any(P.under(x, top) for x in P.processes()[0]), "in use by a running process"); ident = f"{slug(a.name)}.{a.part}"; rec = work() / "receipts" / f"{ident}.receipt.json"; need(not rec.exists() or not A.load_any(rec)["copies"], f"{ident} was moved already")
    if a.part == "core":
        hits, private = private_data(top, rows); need(not private, f"a private age key is in {private[:3]}; nothing was sent"); code = hashlib.sha256("\n".join([state, *hits]).encode("utf-8", "surrogateescape")).hexdigest()[:16]
        if hits and a.reviewed != code: [say("  ", h) for h in hits[:60]]; raise Refused(f"{len(hits)} places may hold private data. If all of it may be archived, encrypted, add --reviewed {a.name}={code}")
    seals = {}
    def finish(m):
        need(fingerprint(part_rows(u, a.part)) == state, "changed while streaming"); files = {r: {"sha256": e["h"]} for r, e in m.items() if e["t"] == "f"}; files |= {r: files[e["to"]] for r, e in m.items() if e["t"] == "h"}
        good, bad = A.check_seals(files, lambda s: Path(top, s).read_bytes()) if a.part == "core" else ([], []); seals.update(good=good, bad=bad)
        return json.dumps({"format": "rlt-ops-002-manifest/1", "workspace": a.name, "part": a.part, "entries": m, "seals": good, "seals_not_holding": bad, "git": u["git"], "builds": [{k: b[k] for k in ("path", "kind", "keep")} for b in u["builds"]]}, sort_keys=True).encode()
    age = subprocess.Popen([exe, *[x for k in keys for x in ("-r", k)]], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE); box = {}
    def feed():
        try:
            with gzip.GzipFile(fileobj=age.stdin, mode="wb", compresslevel=1, mtime=0) as z: box["m"], box["data"] = write_tar(z, top, rows, finish)
            age.stdin.close(); box["done"] = True
        except BaseException as e:
            box["error"] = e; age.kill()
            with contextlib.suppress(OSError): age.stdin.close()
    t = threading.Thread(target=feed); t.start(); h = hashlib.sha256(); n = 0
    try:
        for b in iter(lambda: age.stdout.read(1 << 20), b""): h.update(b); n += len(b); sink.write(b)
        sink.flush()
    except OSError as e: age.kill(); t.join(); raise Refused(f"the connection closed: {e}")
    t.join(); err = age.stderr.read().decode(errors="replace"); age.stdout.close(); age.stderr.close(); code = age.wait()
    if "error" in box: raise box["error"] if isinstance(box["error"], Refused) else Refused(f"streaming stopped: {box['error']}")
    need(code == 0 and box.get("done"), f"age: {err.strip()[-300:]}"); m = box["m"]; files = [e for e in m.values() if e["t"] == "f"]
    r = {"format": A.FORMAT if a.part == "core" else BUILDS, "id": ident, "workspace": a.name, "part": a.part, "state": state, "content": content(m), "packed": A.stamp(A.now()), "host": A.host(), "files": len(files), "links": sum(e["t"] in "lh" for e in m.values()), "bytes": sum(e["s"] for e in files), "seals": len(seals["good"]), "seals_not_holding": seals["bad"], "unsealed": "" if seals["good"] else "whole workspace without a seal of its own",
         "manifest_sha256": hashlib.sha256(box["data"]).hexdigest(), "encrypted_sha256": h.hexdigest(), "encrypted_bytes": n, "recipients": sorted(hashlib.sha256(k.encode()).hexdigest()[:16] for k in keys), "copies": [], "restores": []}
    rec.parent.mkdir(parents=True, exist_ok=True, mode=0o700); A.save(rec, dump(r)); say(f"sent {len(files)} files, {r['bytes'] / GB:.2f} GB, as {n / GB:.2f} GB; {len(seals['good'])} seals hold, {len(seals['bad'])} do not")


def load_any(path):
    try: r = json.loads(Path(path).read_text())
    except (OSError, ValueError) as e: raise Refused(f"receipt unreadable: {e}")
    need(isinstance(r, dict) and r.get("format") in (A.FORMAT, BUILDS), "not a receipt of this tool"); return r
A.load_any = load_any


def give_receipt(a): sys.stdout.write((work() / "receipts" / f"{a.id}.receipt.json").read_text())


def accept(a):
    r = json.loads(sys.stdin.read()); need(re.fullmatch(r"[A-Za-z0-9._-]{3,90}", str(r.get("id"))), "no receipt"); f = work() / "receipts" / f"{r['id']}.receipt.json"; mine = load_any(f); same = [k for k in mine if k not in ("copies", "restores")]
    need(all(r.get(k) == mine[k] for k in same) and len(r["copies"]) >= len(mine["copies"]), "differs from the receipt that this server wrote"); A.save(f, dump(r)); print("ACCEPTED")


# ---- the locked bucket, on the server
class Checked:
    """Passes a stream on, and stops it before its end is reported unless size and digest are the expected ones."""
    def __init__(self, f, want, size): self.f, self.want, self.size, self.h, self.n = f, want, size, hashlib.sha256(), 0
    def read(self, k=-1):
        out = b""
        while k < 0 or len(out) < k:
            b = self.f.read(1 << 20 if k < 0 else k - len(out))
            if not b:
                if self.n != self.size or self.h.hexdigest() != self.want: raise Refused("the bytes that arrived differ from the receipt; nothing was completed in the bucket")
                break
            self.h.update(b); self.n += len(b); out += b
        return out


def open_store(path, size):
    os.environ.setdefault("AWS_SHARED_CREDENTIALS_FILE", os.path.expanduser("~/.config/rlt-ops/b2-credentials")); os.environ.setdefault("AWS_PROFILE", "default"); B = tool("b2send"); X = B.load()
    s = B.correct(X)(path); s.size = size; from boto3.s3.transfer import TransferConfig; s.transfer = TransferConfig(multipart_threshold=PARTS_AT, multipart_chunksize=PARTS_AT, max_concurrency=2); s.X = X; return s


def upload(s, body, key, until):
    X = s.X; need(not s.exists(key), "an object with this name exists already; nothing was uploaded")
    try:
        s.s3.upload_fileobj(body, s.c["bucket"], key, Config=s.transfer, ExtraArgs={"ObjectLockMode": s.c["mode"], "ObjectLockRetainUntilDate": until, "ChecksumAlgorithm": "SHA256"}); v = s.exists(key)["VersionId"]; return v, s.read_back(key, v)
    except (X.Refused, Refused): raise
    except Exception as e: raise Refused(f"upload or read-back failed, copy not counted: {e}")


def parts_test(a):
    data = os.urandom(6 * 2**20); s = open_store(a.store, len(data)); from boto3.s3.transfer import TransferConfig; s.transfer = TransferConfig(multipart_threshold=5 * 2**20, multipart_chunksize=5 * 2**20, max_concurrency=2); s.ready(); s.checked(); key = f"{s.c['prefix']}probe-parts/{hashlib.sha256(data).hexdigest()[:16]}"
    v, got = upload(s, io.BytesIO(data), key, A.now() + dt.timedelta(days=1)); need(got == (hashlib.sha256(data).hexdigest(), len(data)), "the test object reads back differently"); s.X.locked(s, key, v, 1); A.save(f"{a.store}.parts", dump({"mark": s.mark})); print(f"left behind: one 6 MiB test object, locked for one day\nPARTS_TEST=GOOD")


def store_in(a):
    f = work() / "receipts" / f"{a.id}.receipt.json"; r = A.load(f); need(r["part"] == "core", "only the core part goes to the bucket"); n = r["encrypted_bytes"]; s = open_store(a.store, n)
    with contextlib.redirect_stdout(sys.stderr): s.ready(); s.checked()
    if n >= PARTS_AT:
        try: good = json.loads(Path(f"{a.store}.parts").read_text())["mark"] == s.mark
        except (OSError, ValueError, KeyError): good = False
        need(good, "this file goes up in several parts; run migrate.py parts-test on the server first")
    key = f"{s.c['prefix']}{r['id']}/{r['encrypted_sha256']}.age"; v, got = upload(s, Checked(sys.stdin.buffer, r["encrypted_sha256"], n), key, A.now() + dt.timedelta(days=s.c["lock_days"])); need(got == (r["encrypted_sha256"], n), "the downloaded bytes differ, copy not counted"); end = s.X.locked(s, key, v, s.c["lock_days"])
    print(json.dumps({"kind": "object", "provider": s.c["provider"], "place": f"{s.c['endpoint'] or 'aws'} {s.c['bucket']} {key}", "key": key, "version": v, "mode": s.c["mode"], "locked_until": A.stamp(end), "sha256": got[0], "read_back": A.stamp(A.now())}))


# ---- the Mac side
def ssh(server, *words, python="python3", **k):
    need(re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.@:-]*", server), "unusual server name"); return subprocess.Popen(["ssh", "-o", "ServerAliveInterval=30", "-o", "ServerAliveCountMax=6", "--", server, f"{python} -I {REMOTE} " + " ".join(shlex.quote(w) for w in words)], **k)


def reread(path):
    """Digest from the disk itself, past the Mac's file cache."""
    h = hashlib.sha256(); n = 0
    with open(path, "rb", buffering=0) as f:
        if sys.platform == "darwin": fcntl.fcntl(f.fileno(), 48, 1)          # F_NOCACHE
        for b in iter(lambda: f.read(1 << 22), b""): h.update(b); n += len(b)
    return h.hexdigest(), n


def pull(a):
    disk = Path(a.disk).resolve(); need(disk.is_dir(), "the disk folder is missing"); need(a.no_mount_check or disk.stat().st_dev != Path.home().stat().st_dev, "this folder lies on the Mac's own disk, not on the archive disk"); codes = dict(x.split("=", 1) for x in a.reviewed); a.receipts.mkdir(parents=True, exist_ok=True, mode=0o700); failed = []
    for name in a.names:
        for part in ("core", "builds"):
            ident = f"{slug(name)}.{part}"; mine = a.receipts / f"{ident}.receipt.json"; f = disk / f"{ident}.age"; tmp = Path(f"{f}.part")
            if mine.exists(): say(f"have  {ident}"); continue
            try:
                need(not f.exists(), f"{f} exists already, without a receipt here"); h = hashlib.sha256(); n = 0; say(f"pull  {ident}")
                p = ssh(a.server, "stream", "--name", name, "--part", part, *(["--reviewed", codes[name]] if name in codes else []), stdout=subprocess.PIPE, stderr=subprocess.PIPE); err = []; t = threading.Thread(target=lambda: [(err.append(l), say("      " + l.decode(errors="replace").rstrip())) for l in p.stderr]); t.start()
                try:
                    with open(tmp, "wb") as g:
                        for b in iter(lambda: p.stdout.read(1 << 20), b""): g.write(b); h.update(b); n += len(b); need(n % 2**30 > 2**20 or os.statvfs(disk).f_bavail * os.statvfs(disk).f_frsize > SPARE, "the disk is nearly full")
                        g.flush(); os.fsync(g.fileno())
                    p.stdout.close(); code = p.wait(); t.join(); p.stderr.close()
                    if code and part == "builds" and b"has no build folders" in b"".join(err): continue
                    need(code == 0, "the server stopped"); q = ssh(a.server, "receipt", "--id", ident, stdout=subprocess.PIPE); r = json.loads(q.communicate()[0] or b"{}"); need(r.get("encrypted_sha256") == h.hexdigest() and r.get("encrypted_bytes") == n, "what arrived differs from what the server sent"); need(r["host"] != A.host(), "this is the server itself; the copy belongs on another machine")
                    need(reread(tmp) == (h.hexdigest(), n), "the disk reads back differently"); C.only_pq(tmp, len(r["recipients"])); os.replace(tmp, f)
                finally:
                    if p.poll() is None: p.kill(); p.wait()
                    tmp.unlink(missing_ok=True)          # its own unfinished file, never a finished one
                r["copies"].append({"kind": "disk", "provider": "own disk", "place": str(f), "host": A.host(), "sha256": r["encrypted_sha256"], "read_back": A.stamp(A.now())}); A.save(mine, dump(r)); (disk / mine.name).write_bytes(dump(r)); say(f"ok    {ident}: {n / GB:.2f} GB on the disk, read back and equal")
            except (Refused, C.Refused, OSError, ValueError) as e: say(f"REFUSED {ident}: {e}"); failed.append(ident); break
    print(f"PULL={'INCOMPLETE: ' + ', '.join(failed) if failed else 'GOOD'}"); return 1 if failed else 0


def able(to):
    """Can this disk hold what a workspace needs?"""
    with tempfile.TemporaryDirectory(dir=to, prefix=".rlt-test-") as t:
        f = Path(t, "f"); f.write_bytes(b"x")
        try: os.chmod(f, 0o714); os.symlink("nowhere", Path(t, "l")); os.link(f, Path(t, "h")); Path(t, "F").write_bytes(b"y"); os.utime(f, ns=(1, 1234567891)); s = f.stat(); good = s.st_mode & 0o777 == 0o714 and f.read_bytes() == b"x" and s.st_nlink == 2 and s.st_mtime_ns == 1234567891
        except OSError: good = False
    need(good, "this disk cannot hold permissions, links, exact times and names that differ only in case. Use the APFS disk image from the guide")


def unpack(r, f, identity, to):
    """Decrypt from the disk and write files. Links come last, so that nothing is ever written through one."""
    man = None; seen = {}; age = subprocess.Popen([C.age_version()[1], "-d", "-i", str(identity)], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE); box = {}
    def feed():
        h = hashlib.sha256(); n = 0
        with contextlib.suppress(OSError):
            with open(f, "rb", buffering=0) as g:
                if sys.platform == "darwin": fcntl.fcntl(g.fileno(), 48, 1)
                for b in iter(lambda: g.read(1 << 20), b""): h.update(b); n += len(b); age.stdin.write(b)
        with contextlib.suppress(OSError): age.stdin.close()
        box["got"] = (h.hexdigest(), n)
    th = threading.Thread(target=feed); th.start()
    try:
        with tarfile.open(fileobj=age.stdout, mode="r|gz", bufsize=1 << 20) as t:
            for m in t:
                need(man is None, "unsafe archive: something follows the manifest"); name = m.name if m.name else "."; parts = name.split("/"); need(name == "." or not (name.startswith("/") or {"", ".", ".."} & set(parts)), f"unsafe entry: {name!r}"); need(name not in seen, f"unsafe entry: {name!r} is repeated")
                if name == MANIFEST: b = t.extractfile(m).read(); need(hashlib.sha256(b).hexdigest() == r["manifest_sha256"], "the manifest differs from the receipt"); man = json.loads(b); continue
                need(m.isreg() or m.isdir() or m.issym() or m.islnk(), f"unsafe entry: {name!r}"); seen[name] = "d" if m.isdir() else "l" if m.issym() else "h" if m.islnk() else "f"; p = to.joinpath(*parts)
                if m.isdir(): p.mkdir(parents=True, exist_ok=True)
                elif m.isreg():
                    p.parent.mkdir(parents=True, exist_ok=True)
                    with open(p, "xb") as g: A.shutil.copyfileobj(t.extractfile(m), g, 1 << 20)
    except (tarfile.TarError, OSError, EOFError) as e: age.kill(); raise Refused(f"cannot be opened with this key, or damaged: {e}")
    finally:
        if sys.exc_info()[0]: age.kill()
        age.stdout.close(); th.join(); err = age.stderr.read().decode(errors="replace"); age.stderr.close(); code = age.wait()
    need(code == 0, f"age: {err[-300:]}"); need(box["got"] == (r["encrypted_sha256"], r["encrypted_bytes"]), "the encrypted file differs from the receipt"); need(man and {k: e["t"] for k, e in man["entries"].items() if e["t"] != "s"} == seen, "the archive and its manifest list different entries"); need(content(man["entries"]) == r["content"], "the contents differ from the receipt"); return man


def compare(to, entries):
    bad = []
    for rel, e in entries.items():
        p = to / rel
        if e["t"] == "s": continue          # a socket means nothing without its process
        try:
            st = p.lstat()
            if e["t"] == "d": good = stat.S_ISDIR(st.st_mode) and stat.S_IMODE(st.st_mode) == e["m"] & 0o1777
            elif e["t"] == "l": good = stat.S_ISLNK(st.st_mode) and os.readlink(p) == e["to"]
            elif e["t"] == "h": good = os.path.samefile(p, to / e["to"])
            elif e["t"] == "f": good = stat.S_ISREG(st.st_mode) and stat.S_IMODE(st.st_mode) == e["m"] & 0o1777 and st.st_mtime_ns == e["n"] and reread(p) == (e["h"], e["s"])
            else: good = False
        except OSError: good = False
        if not good: bad.append(rel)
    return bad


def prove(a):
    root = Path(a.to).resolve(); need(root.is_dir(), "--to must be an existing folder"); able(root); failed = []
    for name in a.names:
        to = root / slug(name)
        try:
            files = [a.receipts / f"{slug(name)}.{p}.receipt.json" for p in ("core", "builds")]; rs = [(f, load_any(f)) for f in files if f.exists()]; need(rs and rs[0][1]["part"] == "core", "the core part is missing; pull it first"); need(not to.exists(), f"{to} exists already"); need(all(r["host"] != A.host() for _, r in rs), "restored on the machine that packed it: not counted")
            v = os.statvfs(root); need(v.f_bavail * v.f_frsize > sum(r["bytes"] for _, r in rs) * 1.1 + SPARE, "not enough space to restore"); to.mkdir(); entries = {}; mans = []
            for f, r in rs: c = next((c for c in r["copies"] if c["kind"] == "disk"), None); need(c, "no disk copy in the receipt"); say(f"open  {r['id']}"); mans.append(unpack(r, c["place"], a.identity, to)); need(not {k for k, e in mans[-1]["entries"].items() if e["t"] != "d"} & set(entries), "the two parts overlap"); entries |= mans[-1]["entries"]
            need(not mans[0]["builds"] or len(rs) == 2, "the builds part is missing; pull it first")
            for rel, e in entries.items():
                if e["t"] == "f": os.chmod(to / rel, e["m"] & 0o1777); os.utime(to / rel, ns=(e["n"], e["n"]))
            for rel, e in entries.items():
                if e["t"] == "h": os.link(to / e["to"], to / rel)
            for rel, e in entries.items():
                if e["t"] == "l": os.symlink(e["to"], to / rel)
            for rel, e in sorted(entries.items(), key=lambda x: -x[0].count("/") - (x[0] != ".")):
                if e["t"] == "d": os.utime(to / rel, ns=(e["n"], e["n"])); os.chmod(to / rel, e["m"] & 0o1777)
            say("check every file, mode, time and link"); bad = compare(to, entries); need(not bad, f"{len(bad)} entries differ, first {bad[:3]}"); digests = {k: {"sha256": e["h"]} for k, e in entries.items() if e["t"] == "f"}; digests |= {k: digests[e["to"]] for k, e in entries.items() if e["t"] == "h"}; good, _ = A.check_seals(digests, lambda s: (to / s).read_bytes()); need(set(mans[0]["seals"]) <= set(good), "a seal that held before does not hold now")
            for g in mans[0]["git"]:
                d = str(to / g["repo"]); refs = P.git(d, "for-each-ref", "--format=%(refname) %(objectname)"); need(P.git(d, "rev-parse", "HEAD") == g["head"] and hashlib.sha256((refs or "").encode()).hexdigest() == g["refs_sha256"] and len((P.git(d, "stash", "list") or "").splitlines()) == g["stashes"], f"Git gives other answers in {g['repo']}")
            for (f, r), m in zip(rs, mans): r["restores"].append({"date": A.stamp(A.now()), "from": "disk", "host": A.host(), "files": r["files"], "seals": r["seals"]}); A.save(f, dump(r))
            print(f"ok    {name}: {len(entries)} entries equal, {len(mans[0]['seals'])} seals hold, {len(mans[0]['git'])} Git repositories answer as before")
        except (Refused, C.Refused, OSError) as e: print(f"REFUSED {name}: {e}"); failed.append(name)
    print(f"PROVE={'INCOMPLETE: ' + ', '.join(failed) if failed else 'GOOD'}"); return 1 if failed else 0


def evidence(a):
    failed = []
    for name in a.names:
        f = a.receipts / f"{slug(name)}.core.receipt.json"
        try:
            r = A.load(f); need(r["restores"], "prove the restore first, so that only a good archive is locked for a year")
            if any(c["kind"] == "object" for c in r["copies"]): say(f"have  {r['id']}"); A.state(r); continue
            c = next(c for c in r["copies"] if c["kind"] == "disk"); need(reread(c["place"]) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the copy on the disk differs from the receipt")
            with open(c["place"], "rb") as g: p = ssh(a.server, "store-in", "--id", r["id"], "--store", a.store, python="~/ops-venv/bin/python", stdin=g, stdout=subprocess.PIPE); out = p.communicate()[0].decode(errors="replace").strip()
            need(p.returncode == 0, f"the server stopped: {out[-300:]}"); o = json.loads(out.splitlines()[-1]); need(o.get("sha256") == r["encrypted_sha256"] and o.get("version"), "the server's answer is incomplete"); r["copies"].append(o); A.save(f, dump(r)); print(r["id"], end=": "); A.state(r)
        except (Refused, OSError, ValueError, StopIteration) as e: print(f"REFUSED {name}: {e}"); failed.append(name)
    print(f"EVIDENCE={'INCOMPLETE: ' + ', '.join(failed) if failed else 'GOOD'}"); return 1 if failed else 0


def report(a):
    bad = 0
    for name in a.names:
        for f in sorted(a.receipts / f"{slug(name)}.{p}.receipt.json" for p in ("core", "builds")):
            if f.exists(): p = ssh(a.server, "accept", stdin=subprocess.PIPE, stdout=subprocess.PIPE); out = p.communicate(f.read_bytes())[0].decode(errors="replace").strip(); print(f.name, out); bad += out != "ACCEPTED"
    return 1 if bad else 0


# ---- the plan
def proven(r):
    """For builds: a disk copy on another machine, read back, and a restore there."""
    return any(c["kind"] == "disk" and c["host"] != r["host"] and c["sha256"] == r["encrypted_sha256"] for c in r["copies"]) and any(x["host"] != r["host"] and x["files"] == r["files"] for x in r["restores"])


def plan(a):
    inv = inventory(a.split); units = {u["name"]: u for u in inv["units"]}; go, wait = [], []; t = A.now(); d = work() / "receipts"
    for name in dict.fromkeys(a.completed):
        u = units.get(name)
        if not u or u["why"]: wait.append({"workspace": name, "why": "; ".join(u["why"]) if u else "not a workspace here"}); continue
        for part in ("builds", "core"):
            if part == "builds" and not u["builds"]: continue
            f = d / f"{slug(name)}.{part}.receipt.json"
            def no(why): wait.append({"workspace": name, "part": part, "bytes": u["now" if part == "builds" else "later"], "why": why})
            if not f.exists(): no("not moved yet"); continue
            r = load_any(f); proof = {"receipt": r["id"], "encrypted_sha256": r["encrypted_sha256"], "manifest_sha256": r["manifest_sha256"]}
            if part == "builds":
                if not proven(r): no("the disk copy or its restore test is missing"); continue
                if r["state"] != u["builds_state"]: no("changed since it was moved"); continue
                go += [{"workspace": name, "part": part, "path": b["path"], "kind": b["kind"], "bytes": b["bytes"], "keep": b["keep"], "state": u["builds_state"], "proof": proof} for b in u["builds"]]
            else:
                m = A.missing(r)
                if m: no("not ARCHIVED: " + "; ".join(m)); continue
                end = A.archived_on(r) + dt.timedelta(days=A.HOLD_DAYS)
                if t < end: no(f"30 days after ARCHIVED, until {A.stamp(end)}"); continue
                with open(os.devnull, "wb") as z: m, _ = write_tar(z, u["path"], part_rows(u, "core"), lambda m: b"")
                if content(m) != r["content"]: no("changed since it was moved"); continue
                if u["builds"] and not any(x["workspace"] == name and x["part"] == "builds" for x in go): no("its build folders wait"); continue
                go.append({"workspace": name, "part": part, "path": u["path"], "kind": "workspace", "bytes": u["later"], "keep": [], "state": u["core_state"], "proof": proof})
    return {"format": PLAN, "made": A.stamp(t), "home": inv["home"], "host": inv["host"], "status": "FOR APPROVAL BY DAN. Removes nothing. No program that carries it out exists", "completed_according_to_dan": a.completed, "items": go, "bytes": sum(x["bytes"] for x in go), "waiting": wait, "free_now": inv["free"], "tool_sha256": inv["tool_sha256"]}


def show_plan(p, digest):
    g = lambda n: f"{n / GB:8.2f} GB"; rel = lambda x: "~/" + os.path.relpath(x, p["home"]); say("RLT-OPS-002 plan for approval. Nothing was removed.\n\nCOULD GO, after your approval"); [say(g(x["bytes"]), x["kind"], rel(x["path"]), *([f"| {len(x['keep'])} evidence files stay"] if x["keep"] else [])) for x in sorted(p["items"], key=lambda x: -x["bytes"])]; say(g(p["bytes"]), "together; free now", g(p["free_now"]).strip()); say("\nWAITS"); [say(g(x.get("bytes", 0)), x["workspace"], x.get("part", ""), "|", x["why"]) for x in p["waiting"]]; say(f"\nPLAN_SHA256={digest}")


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = p.add_subparsers(dest="do", required=True); new = lambda n: q.add_parser(n); local = os.path.expanduser("~/rlt-archive/ops-002")
    x = new("inventory"); x.add_argument("--split", action="append", default=[]); x = new("plan"); x.add_argument("--completed", nargs="+", required=True); x.add_argument("--split", action="append", default=[]); new("parts-test").add_argument("--store", required=True)
    x = new("stream"); x.add_argument("--name", required=True); x.add_argument("--part", choices=["core", "builds"], required=True); x.add_argument("--reviewed"); x.add_argument("--inventory", default=os.path.expanduser("~/ops-002/inventory.json")); x.add_argument("--public", default=os.path.expanduser("~/rlt-archive-public.txt"))
    new("receipt").add_argument("--id", required=True); new("accept"); x = new("store-in"); x.add_argument("--id", required=True); x.add_argument("--store", required=True)
    for n in ("pull", "prove", "evidence", "report"):
        x = new(n); x.add_argument("names", nargs="+"); x.add_argument("--receipts", type=Path, default=Path(local))
        if n != "prove": x.add_argument("--server", required=True)
        if n == "pull": x.add_argument("--disk", required=True); x.add_argument("--reviewed", action="append", default=[], metavar="NAME=CODE"); x.add_argument("--no-mount-check", action="store_true", help=argparse.SUPPRESS)
        if n == "prove": x.add_argument("--identity", required=True); x.add_argument("--to", required=True)
        if n == "evidence": x.add_argument("--store", default="store.json", help="on the server, from its home folder")
    a = p.parse_args(argv); server = a.do in ("inventory", "plan", "parts-test", "stream", "receipt", "accept", "store-in")
    try:
        if server: need(os.geteuid() != 0, "run this as the ordinary user who owns the home folder")
        if a.do in ("inventory", "plan"):
            o = inventory(a.split) if a.do == "inventory" else plan(a); text = json.dumps(o, indent=1, sort_keys=True) + "\n"; sys.stdout.write(text); sys.stdout.flush(); show(o) if a.do == "inventory" else show_plan(o, hashlib.sha256(text.encode()).hexdigest()); return 0
        return {"parts-test": parts_test, "stream": stream, "receipt": give_receipt, "accept": accept, "store-in": store_in, "pull": pull, "prove": prove, "evidence": evidence, "report": report}[a.do](a) or 0
    except Exception as e:
        if type(e).__name__ != "Refused": raise
        say(f"REFUSED: {e}"); return 1


if __name__ == "__main__":
    sys.exit(main())
