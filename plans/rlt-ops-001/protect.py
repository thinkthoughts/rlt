#!/usr/bin/env python3
"""RLT-OPS-001: copy the accepted backends out of old run folders into one read-only place.

  python3 -I protect.py find   ROOT ...                 list accepted executables, and unknown ones with a backend's name
  python3 -I protect.py copy   ROOT ... --to NEW_DIR    copy each accepted executable with its provenance record, and check it
  python3 -I protect.py check  DIR                      are the protected copies still the accepted ones?

Accepted means: the digest is in known-digests.json. The originals are only read, and stay where they are. Nothing is deleted.
"""
import argparse, hashlib, json, os, re, shutil, stat, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
NAME = re.compile(r"^(oxilean-verify|rlt|rlt-kernel|nanoda(_bin)?|rlt-oxi-nanoda.*)$")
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


def copy(a, known):
    to = Path(a.to).absolute()
    if to.exists(): print("REFUSED: --to must be a new folder"); return 1
    good, other = find(a.roots, known); show(known, good, other); to.mkdir(parents=True); rows = []; whole = True
    for h, what in known.items():
        if h not in good: whole = False; continue
        src = sorted(good[h], key=lambda p: (not any((p.parent / r).is_file() for r in RECORDS), str(p)))[0]; d = to / f"{src.name}-{h[:16]}"; d.mkdir(); names = [src.name] + [r for r in RECORDS if (src.parent / r).is_file()]
        for n in names: shutil.copy2(src.parent / n, d / n); os.chmod(d / n, 0o555 if n == src.name else 0o444)
        if len(names) == 1 and not src.name.startswith("rlt"): whole = False; print(f"INCOMPLETE  {what}: no provenance record")
        if sha(d / src.name) != h: print(f"REFUSED: the copy of {src} differs"); return 1
        rows.append({"what": what, "folder": d.name, "executable": src.name, "sha256": h, "records": {n: sha(d / n) for n in names[1:]}, "copied_from": str(src), "originals": [str(p) for p in good[h]]})
    (to / "PROTECTED.json").write_text(json.dumps({"format": "rlt-ops-protected/1", "backends": rows}, indent=1) + "\n"); os.chmod(to / "PROTECTED.json", 0o444)
    (to / "SHA256SUMS").write_text("".join(f"{sha(p)}  {p.relative_to(to).as_posix()}\n" for p in sorted(to.rglob("*")) if p.is_file())); os.chmod(to / "SHA256SUMS", 0o444)
    for r in rows: os.chmod(to / r["folder"], 0o555)
    print(f"\n{len(rows)} of {len(known)} accepted executables copied to {to}\nBACKENDS={'PROTECTED' if whole else 'INCOMPLETE'}\nThe originals stay. Archive this folder too."); return 0 if whole else 3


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
    [print("WRONG", b) for b in bad]; print(f"{len(rows)} protected\nPROTECTED_CHECK={'WRONG' if bad or not rows else 'GOOD'}"); return 1 if bad or not rows else 0


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); p.add_argument("--known", default=str(HERE / "known-digests.json")); q = p.add_subparsers(dest="do", required=True)
    x = q.add_parser("find"); x.add_argument("roots", nargs="+"); x = q.add_parser("copy"); x.add_argument("roots", nargs="+"); x.add_argument("--to", required=True); q.add_parser("check").add_argument("dir")
    a = p.parse_args(); known = json.loads(Path(a.known).read_text())["executables"]
    if a.do == "find": good, other = find(a.roots, known); show(known, good, other); return 0 if set(good) == set(known) else 3
    return copy(a, known) if a.do == "copy" else check(a, known)


if __name__ == "__main__":
    sys.exit(main())
