#!/usr/bin/env python3
"""RLT-OPS-001 survey: a read-only look at what uses disk space.

  python3 -I survey.py [ROOT ...]        default ROOT: your home folder

It opens files for reading only, and has no code that writes, moves or deletes. The report
goes to the screen. It stays on one filesystem per root and never follows symbolic links.
Every item starts as PROTECTED. "candidate" means "a later step may look at this", and is
never permission to delete. Read the report before sharing it: folder names can be private.
"""
import hashlib, json, os, re, shutil, stat, sys

HERE = os.path.dirname(os.path.realpath(__file__))
KNOWN = json.load(open(os.path.join(HERE, "known-digests.json")))
ARCHIVE = re.compile(r"\.(tar\.(gz|xz|zst|bz2)|tgz|bundle)$")
BACKEND = re.compile(r"^(oxilean-verify|rlt|rlt-kernel|nanoda(_bin)?|rlt-oxi-nanoda.*)$")
SEALS = {"SHA256SUMS", "SHA256SUMS.txt", "MANIFEST.sha256"}
HOME = os.path.expanduser("~")

def short(p): return "~" + p[len(HOME):] if p == HOME or p.startswith(HOME + os.sep) else p
def gib(n): return f"{n / 2**30:8.2f} GiB"

def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""): h.update(b)
    return h.hexdigest()

def kind(path, names):
    """Class of a folder that can be rebuilt, or None. `names` are its direct entries."""
    n = os.path.basename(path); up = os.path.basename(os.path.dirname(path))
    if n == ".lake": return "Lake packages and build"
    if n == "target" and ("CACHEDIR.TAG" in names or ".rustc_info.json" in names): return "Rust build"
    if "pyvenv.cfg" in names: return "Python environment"
    if n == "node_modules": return "Node packages"
    if up == "toolchains" and os.sep + ".elan" + os.sep in path: return "Lean toolchain"
    if up == "toolchains" and os.sep + ".rustup" + os.sep in path: return "Rust toolchain"
    if up == ".cache": return "Tool cache"
    if path.endswith(os.sep + ".cargo" + os.sep + "registry"): return "Cargo registry"
    return None

def walk(root):
    dev = os.lstat(root).st_dev; seen = set(); out = dict(total=0, files=0, top={}, build={}, seals=[], archives=[], backends=[], mathlib=[], unreadable=0)
    stack = [(root, None, None)]
    while stack:
        d, owner, top = stack.pop()
        try: ents = list(os.scandir(d))
        except OSError: out["unreadable"] += 1; continue
        names = {e.name for e in ents}
        if owner is None:
            k = kind(d, names)
            if k: owner = d; out["build"][d] = [k, 0]
        if SEALS & names: out["seals"].append(d)
        if d.endswith("/packages/mathlib"): out["mathlib"].append(d)
        for e in ents:
            try: st = e.stat(follow_symlinks=False)
            except OSError: out["unreadable"] += 1; continue
            if st.st_dev != dev: continue
            t = top or e.path
            if stat.S_ISDIR(st.st_mode): stack.append((e.path, owner, t))
            if st.st_nlink > 1 and not stat.S_ISDIR(st.st_mode):
                if st.st_ino in seen: continue
                seen.add(st.st_ino)
            n = st.st_blocks * 512
            out["total"] += n; out["top"][t] = out["top"].get(t, 0) + n
            if owner: out["build"][owner][1] += n
            if stat.S_ISREG(st.st_mode):
                out["files"] += 1
                if ARCHIVE.search(e.name) and owner is None: out["archives"].append((e.path, st.st_size))
                if BACKEND.match(e.name) and st.st_mode & 0o111: out["backends"].append(e.path)
    return out

def git_rev(d):
    try:
        h = open(os.path.join(d, ".git", "HEAD")).read().strip()
        return h[:12] if not h.startswith("ref:") else h[5:]
    except OSError: return "unknown"

def under(p, dirs): return any(p == d or p.startswith(d + os.sep) for d in dirs)

def report(root):
    u = shutil.disk_usage(root); v = os.statvfs(root); r = walk(root)
    print(f"\n== {short(root)} ==")
    print(f"disk: {gib(u.total)} total, {gib(u.free)} free for you, {100*(u.total-u.free)/u.total:.0f}% unavailable; inodes free {v.f_favail:,}")
    print(f"this folder: {gib(r['total'])} in {r['files']:,} files; {r['unreadable']} places could not be read")
    print("\nLargest items directly inside")
    for p, n in sorted(r["top"].items(), key=lambda x: -x[1])[:25]: print(gib(n), " ", short(p))
    print("\nAccepted or possible backends: PROTECTED, with the folder that holds them")
    prot = []
    for p in sorted(r["backends"]):
        h = sha(p); prot.append(p); print("  ", KNOWN["executables"].get(h, "not in the known list"), "|", h[:16], "|", short(p))
    print("\nEvidence archives: PROTECTED until two verified copies exist elsewhere")
    same = {}
    for p, n in sorted(r["archives"]): same.setdefault((sha(p), n), []).append(p)
    for (h, n), ps in sorted(same.items(), key=lambda x: -x[0][1]):
        more = f" (and {len(ps) - 1} more identical copies)" if len(ps) > 1 else ""
        print("  ", gib(n), h[:16], KNOWN["archives"].get(h, "no public receipt found"), "|", short(ps[0]) + more)
    print("\nSealed folders: PROTECTED")
    tops = {}
    for p in r["seals"]:
        if not under(p, r["build"]):
            t = os.path.join(root, os.path.relpath(p, root).split(os.sep)[0]); tops[t] = tops.get(t, 0) + 1
    for t, c in sorted(tops.items()): print(f"   {c:4d} sealed folder(s) in {short(t)}")
    print("\nRebuildable by type: candidates for a later step")
    groups = {}
    for p, (k, n) in r["build"].items():
        why = "PROTECTED, holds a backend" if any(under(b, [p]) for b in prot) else "PROTECTED, inside or around sealed evidence" if any(under(p, [s]) or under(s, [p]) for s in r["seals"]) else "candidate"
        g = groups.setdefault((k, why), [0, 0, []]); g[0] += 1; g[1] += n; g[2].append((n, p))
    for (k, why), (c, n, ps) in sorted(groups.items(), key=lambda x: -x[1][1]):
        print(gib(n), f"  {k} x{c}: {why}")
        for m, p in sorted(ps, reverse=True)[:6]: print("            ", gib(m), short(p))
    if r["mathlib"]:
        revs = {}
        for d in r["mathlib"]: revs.setdefault(git_rev(d), []).append(d)
        print(f"\nMathlib: {len(r['mathlib'])} copies of {len(revs)} revisions")
        for k, ds in sorted(revs.items(), key=lambda x: -len(x[1])): print(f"   {k}: {len(ds)} copies")

if __name__ == "__main__":
    roots = [os.path.realpath(p) for p in sys.argv[1:]] or [HOME]
    print("RLT-OPS-001 survey, read-only. Nothing was changed. No item below is approved for deletion.")
    for x in roots: report(x)
