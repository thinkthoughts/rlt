#!/usr/bin/env python3
"""RLT-OPS-001: copy the accepted backends out of old run folders into one read-only place.

  python3 -I protect.py find   ROOT ...                 list accepted executables, and unknown ones with a backend's name
  python3 -I protect.py measure ROOT ... --to NEW_DIR   how much storage a copy would add; copies nothing, prints a code
  python3 -I protect.py copy   ROOT ... --to NEW_DIR --measured CODE    copy each one with its provenance record, and check it
  python3 -I protect.py check  DIR                      are the copies still the accepted ones, and the originals still there?

Accepted means: the digest is in known-digests.json. The originals are only read, and stay where they are. Nothing is deleted.
"""
import argparse, hashlib, json, os, re, shutil, stat, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NAME = re.compile(r"^(oxilean-verify|rlt|rlt-kernel|nanoda(_bin)?|rlt-oxi-nanoda.*)$")
KEEP = 10 * 10**9          # free space that must stay; Dan, 2026-12-23
RECORDS = ("build-provenance.json", "nanoda-provenance.json")


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""): h.update(b)
    return h.hexdigest()


def find(roots, known):
    """{digest: [paths]} for accepted executables, and the unknown ones. Links are not followed."""
    good, other = {}, []
    for root in roots:
        for d, _, fs in os.walk(Path(root).resolve()):
            for n in fs:
                p = Path(d, n)
                try:
                    st = p.lstat()
                    if not NAME.match(n) or not stat.S_ISREG(st.st_mode) or not st.st_mode & 0o111: continue
                    h = sha(p)
                except OSError: print(f"unreadable: {p}"); continue
                good.setdefault(h, []).append(p) if h in known else other.append((p, h))
    return good, other


def show(known, good, other):
    for h, what in known.items(): print(f"{'FOUND  ' if h in good else 'MISSING'}  {h[:16]}  {what}"); [print(f"           {p}{'' if any((p.parent / r).is_file() for r in RECORDS) else '   (no provenance record beside it)'}") for p in good.get(h, [])]
    if other: print("\nUnknown digest, for review. Protected from cleanup, and not accepted:"); [print(f"  {h[:16]}  {p}") for p, h in other]


def space(folder):
    """The nearest existing folder's block size and free bytes."""
    p = Path(folder).absolute()
    while not p.exists(): p = p.parent
    v = os.statvfs(p); return v.f_frsize, shutil.disk_usage(p).free


def plan(a, known):
    """What a copy would hold, what it adds to the disk, and a code for exactly this plan. Only reads."""
    good, other = find(a.roots, known); show(known, good, other); block, free = space(a.to); rows = []; added = 0
    for h, what in known.items():
        if h not in good: continue
        src = sorted(good[h], key=lambda p: (not any((p.parent / r).is_file() for r in RECORDS), str(p)))[0]
        files = {n: [(src.parent / n).stat().st_size, sha(src.parent / n)] for n in [src.name] + [r for r in RECORDS if (src.parent / r).is_file()]}
        added += block + sum(-(-n // block) * block for n, _ in files.values()); rows.append({"what": what, "sha256": h, "source": str(src), "files": files, "originals": [str(p) for p in good[h]]})
    added += 9 * block        # the folder itself, PROTECTED.json and SHA256SUMS, with room to spare
    return rows, added, free, hashlib.sha256(json.dumps(rows, sort_keys=True).encode()).hexdigest()[:16]


def measure(a, known):
    rows, added, free, code = plan(a, known); print("\nMeasured, nothing copied:")
    for r in rows: print(f"  {sum(n for n, _ in r['files'].values()) / 1e6:9.2f} MB  {len(r['files'])} files  {r['what']}")
    print(f"ADDED_MB={added / 1e6:.2f}\nfree now {free / 1e9:.2f} GB, afterwards {(free - added) / 1e9:.2f} GB\nAn encrypted archive of the copy adds about as much again, and a restore test the same on your computer.\nCODE={code}"); return 0 if len(rows) == len(known) else 3


def copy(a, known):
    to = Path(a.to).absolute()
    if to.exists(): print("REFUSED: --to must be a new folder"); return 1
    rows, added, free, code = plan(a, known)
    if a.measured != code: print("\nREFUSED: measure first, then give its code with --measured. The files or folders differ from that measurement"); return 1
    if free - added < KEEP: print(f"\nREFUSED: the copy would leave {(free - added) / 1e9:.2f} GB free; at least {KEEP / 1e9:.0f} GB must stay"); return 1
    to.mkdir(parents=True); whole = len(rows) == len(known); done = []
    for r in rows:
        src = Path(r["source"]); d = to / f"{src.name}-{r['sha256'][:16]}"; d.mkdir()
        for n, (_, h) in r["files"].items():
            shutil.copy2(src.parent / n, d / n); os.chmod(d / n, 0o555 if n == src.name else 0o444)
            if sha(d / n) != h: print(f"REFUSED: the copy of {src.parent / n} differs"); return 1
        if len(r["files"]) == 1 and not src.name.startswith("rlt"): whole = False; print(f"INCOMPLETE  {r['what']}: no provenance record")
        done.append({"what": r["what"], "folder": d.name, "executable": src.name, "sha256": r["sha256"], "records": {n: h for n, (_, h) in r["files"].items() if n != src.name}, "copied_from": str(src), "originals": r["originals"]})
    (to / "PROTECTED.json").write_text(json.dumps({"format": "rlt-ops-protected/1", "measured": code, "note": "The originals stay until this copy is independently verified and Dan approves their removal.", "backends": done}, indent=1) + "\n"); os.chmod(to / "PROTECTED.json", 0o444)
    (to / "SHA256SUMS").write_text("".join(f"{sha(p)}  {p.relative_to(to).as_posix()}\n" for p in sorted(to.rglob("*")) if p.is_file())); os.chmod(to / "SHA256SUMS", 0o444)
    for r in done: os.chmod(to / r["folder"], 0o555)
    real = sum(os.lstat(p).st_blocks * 512 for p in [to, *to.rglob("*")])
    print(f"\n{len(done)} of {len(known)} accepted executables copied to {to}\nadded {real / 1e6:.2f} MB, measured beforehand {added / 1e6:.2f} MB\nBACKENDS={'COPIED' if whole else 'INCOMPLETE'}\nThe originals stay: this copy still needs independent verification (verify-backends.sh)."); return 0 if whole else 3


def check(a, known):
    d = Path(a.dir); bad = []
    try: rows = json.loads((d / "PROTECTED.json").read_text())["backends"]
    except (OSError, ValueError, KeyError) as e: print(f"REFUSED: {e}"); return 1
    for r in rows:
        f = d / r["folder"]; want = {r["executable"]: r["sha256"], **r["records"]}
        if r["sha256"] not in known: bad.append(f"{r['folder']}: not an accepted digest")
        try:
            if {p.name for p in f.iterdir()} != set(want): bad.append(f"{r['folder']}: files added or missing")
            for n, h in want.items():
                if sha(f / n) != h: bad.append(f"{r['folder']}/{n}: changed")
                if (f / n).stat().st_mode & 0o222: bad.append(f"{r['folder']}/{n}: writable")
        except OSError as e: bad.append(f"{r['folder']}: {e}")
        for p in [] if a.restored else r["originals"]:
            try: same = sha(p) == r["sha256"]
            except OSError: same = False
            if not same: bad.append(f"original changed or missing: {p}")
    [print("WRONG", b) for b in bad]; print(f"{len(rows)} copies, {'originals not looked at' if a.restored else 'originals compared'}\nPROTECTED_CHECK={'WRONG' if bad or not rows else 'GOOD'}"); return 1 if bad or not rows else 0


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); p.add_argument("--known", default=str(HERE / "known-digests.json")); q = p.add_subparsers(dest="do", required=True)
    x = q.add_parser("find"); x.add_argument("roots", nargs="+"); x = q.add_parser("copy"); x.add_argument("roots", nargs="+"); x.add_argument("--to", required=True); x.add_argument("--measured", default=""); x = q.add_parser("measure"); x.add_argument("roots", nargs="+"); x.add_argument("--to", required=True); x = q.add_parser("check"); x.add_argument("dir"); x.add_argument("--restored", action="store_true", help="a restored copy on another machine, without the originals")
    a = p.parse_args(); known = json.loads(Path(a.known).read_text())["executables"]
    if a.do == "find": good, other = find(a.roots, known); show(known, good, other); return 0 if set(good) == set(known) else 3
    return {"measure": measure, "copy": copy, "check": check}[a.do](a, known)


if __name__ == "__main__":
    sys.exit(main())
