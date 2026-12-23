#!/usr/bin/env python3
"""RLT-OPS-001 part C: the accepted archive tool, used with a post-quantum key.

On the server
  partc.py install-age [--file TAR_GZ]                              age 1.4.0 beside the system's age, pinned by digest
  partc.py server --public PUBLIC_KEY                               is this server ready for this key?
  partc.py collect --root DIR --to NEW_DIR                          find the three Paper 7 archives by digest and link them
  partc.py pack SRC --id NAME --public PUBLIC_KEY --out DIR         check, then run the accepted archive.py
On the Mac
  partc.py mac --identity PRIVATE_KEY --public PUBLIC_KEY --disk /Volumes/NAME [--file NAME.age]
Anywhere
  partc.py header FILE.age                                          is this file encrypted for post-quantum keys only?
  partc.py inside DIR                                               check the seals inside every archive in DIR

It deletes no evidence, never prints a private key, and leaves archive.py from part A unchanged. Needs Python 3.10.
"""
import argparse, hashlib, importlib.util, os, platform, re, shutil, stat, subprocess, sys, tarfile, tempfile, urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parent / "rlt-ops-001" / "archive.py"
ACCEPTED = "a82fa9ff8e99d826180412117166794fc3379be7081784ba3ab887a5f972daf0"          # archive.py as run in part A
AGE_URL = "https://github.com/FiloSottile/age/releases/download/v1.4.0/age-v1.4.0-linux-amd64.tar.gz"
AGE_SHA = "63d2f666efd5456eff86c956449ecb322f2b6eb6c5a5af4714ebb318650867cd"           # its Sigsum proof was verified on 2026-12-23
AGE_DIR = Path.home() / ".local/opt/age-1.4.0"
KEEP, SPARE, FAT_LIMIT = 10 * 10**9, 2**30, 2**32
PAPER7 = {"bh-001a.tar.gz": "a40c03d82aebdbd2b03e0c3954bd4bbbbb4601cf37f3fe538492d8f5b4a5cbab",
          "bh-001b.tar.gz": "b6751a05536edb113962f27c10e4f16c582abbb06e89228dda4761eec5782858",
          "bh-001c-r2.tar.gz": "98ccf79ec00fb80ad11e45f29a8b050b158ce73af88513af308a559bac58deb8"}
TARS = (".tar.gz", ".tgz", ".tar", ".tar.xz", ".tar.bz2")
PRIVATE = re.compile(rb"(?i)AGE-SECRET-KEY-(PQ-)?1[0-9A-Z]{20}")


class Refused(Exception):
    pass


def need(ok, why):
    if not ok: raise Refused(why)


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""): h.update(b)
    return h.hexdigest()


def accepted():
    """The archive tool from part A, or nothing."""
    need(ARCHIVE.is_file() and sha(ARCHIVE) == ACCEPTED, "archive.py differs from the version accepted in part A")
    s = importlib.util.spec_from_file_location("archive", ARCHIVE); m = importlib.util.module_from_spec(s); sys.dont_write_bytecode = True; s.loader.exec_module(m); return m


# ---- age and keys
def age_env():
    """Prefer the pinned age if it is installed. The system's age is left alone."""
    e = dict(os.environ)
    if (AGE_DIR / "age").is_file(): e["PATH"] = f"{AGE_DIR}{os.pathsep}{e.get('PATH', '')}"
    return e


def age_version():
    exe = shutil.which("age", path=age_env().get("PATH")); need(exe, "age is not installed")
    out = subprocess.run([exe, "--version"], capture_output=True, text=True).stdout.strip(); m = re.match(r"v?(\d+)\.(\d+)", out)
    need(m and (int(m[1]), int(m[2])) >= (1, 3), f"age {out or 'of unknown version'} at {exe} cannot use post-quantum keys; 1.3.0 or later is needed"); return out, exe


def public_keys(path):
    try: text = Path(path).read_text()
    except (OSError, ValueError): raise Refused("the public key file cannot be read")
    need(not re.search(r"(?i)AGE-SECRET-KEY", text), "this file holds a PRIVATE key. Keep it off the server; use the public key file")
    keys = [l.strip() for l in text.splitlines() if l.strip() and not l.lstrip().startswith("#")]
    need(keys, "no public key in the file"); need(all(re.fullmatch(r"age1pq1[0-9a-z]{1000,}", k) for k in keys), "every key must be post-quantum (age1pq1...); a classic or SSH key would weaken the archive")
    return keys


fingerprint = lambda k: hashlib.sha256(k.encode()).hexdigest()[:16]          # the same form as in the receipts


def header(path):
    """The entry types in an age file's header, one per key that can open it."""
    kinds = []
    with open(path, "rb") as f:
        need(f.readline() == b"age-encryption.org/v1\n", "not an age file")
        for _ in range(100000):
            l = f.readline(4096); need(l, "the age header is cut short")
            if l.startswith(b"---"): return kinds
            if l.startswith(b"-> "): kinds.append(l[3:].split()[0].decode(errors="replace"))
    raise Refused("the age header is too long")


def only_pq(path, count=None):
    k = header(path); need(k and set(k) == {"mlkem768x25519"} and count in (None, len(k)), f"not encrypted for post-quantum keys only: {', '.join(k) or 'no entries'}"); return k


def probe(public, identity=None):
    """Encrypt a few bytes; with the private key, open them again."""
    keys = public_keys(public); word = os.urandom(32)
    with tempfile.TemporaryDirectory() as t:
        f = Path(t, "probe.age"); r = subprocess.run([age_version()[1], "-R", str(public), "-o", str(f)], input=word, capture_output=True)
        need(r.returncode == 0, f"age: {r.stderr.decode(errors='replace').strip()[-300:]}"); only_pq(f, len(keys))
        if identity:
            r = subprocess.run([age_version()[1], "-d", "-i", str(identity), str(f)], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            need(r.returncode == 0 and r.stdout == word, "the private key does not open what the public key encrypts: these two are not a pair")
    return keys


def install_age(a):
    need(sys.platform == "linux" and platform.machine() == "x86_64", f"the pinned file is for Linux x86_64, this is {sys.platform} {platform.machine()}")
    if AGE_DIR.exists():
        print(f"exists already: {AGE_DIR}")
    else:
        AGE_DIR.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=AGE_DIR.parent) as t:
            f = Path(a.file) if a.file else Path(t, "age.tar.gz")
            if not a.file:
                try:
                    with urllib.request.urlopen(AGE_URL, timeout=60) as r, open(f, "wb") as g: shutil.copyfileobj(r, g)
                except OSError as e: raise Refused(f"download failed: {e}")
            need(sha(f) == AGE_SHA, "the download differs from the pinned digest; nothing was installed"); new = Path(t, "new"); new.mkdir()
            with tarfile.open(f) as z:
                for n in ("age", "age-keygen", "age-inspect", "LICENSE"): (new / n).write_bytes(z.extractfile(f"age/{n}").read()); os.chmod(new / n, 0o644 if n == "LICENSE" else 0o755)
            os.rename(new, AGE_DIR)
    v, exe = age_version(); need(Path(exe).parent == AGE_DIR and v == "v1.4.0", f"unexpected age {v} at {exe}"); print(f"age {v} at {exe}\nAGE_INSTALLED=GOOD")


def server(a):
    accepted(); v, exe = age_version(); keys = probe(a.public)
    print(f"ok    archive.py is the version from part A\nok    age {v} at {exe}"); [print(f"ok    post-quantum public key, fingerprint {fingerprint(k)}") for k in keys]; print("SERVER_READY=GOOD")


# ---- evidence
def collect(a):
    root, to = Path(a.root).resolve(), Path(a.to).resolve(); need(root.is_dir(), "DIR is not a folder"); need(not to.exists(), f"{to} exists already"); want = {h: n for n, h in PAPER7.items()}; found = {}
    for d, ds, fs in os.walk(root):
        for n in sorted(fs):
            p = Path(d, n)
            if n.endswith(TARS) and p.is_file() and not p.is_symlink():
                try: h = sha(p)
                except OSError: continue
                if h in want: found.setdefault(h, p)
    for h, n in want.items(): print(("found   " + str(found[h])) if h in found else f"MISSING {n} {h}")
    need(len(found) == len(want), f"{len(found)} of {len(want)} archives found; nothing was written"); extra = 0
    to.mkdir(parents=True)
    for h, p in found.items():
        try: os.link(p, to / want[h])
        except OSError:          # another disk, or another owner
            size = p.stat().st_size; need(shutil.disk_usage(to).free - size >= KEEP, "less than 10 GB would stay free"); shutil.copyfile(p, to / want[h]); extra += size
        need(sha(to / want[h]) == h, f"differs after collecting: {want[h]}")
    (to / "SHA256SUMS").write_text("".join(f"{h}  {n}\n" for n, h in sorted(PAPER7.items()))); print(f"added storage {extra / 10**6:.0f} MB\nCOLLECTED=3")


def leaked(path, name):
    """Names of files that hold a private age key, looking one level into tar archives."""
    hits = []
    def scan(f, label):
        tail = b""
        for b in iter(lambda: f.read(1 << 20), b""):
            if PRIVATE.search(tail + b): hits.append(label); return
            tail = b[-100:]
    with open(path, "rb") as f: scan(f, name)
    if name.endswith(TARS):
        try:
            with tarfile.open(path, "r|*") as t:
                for m in t:
                    if m.isreg(): scan(t.extractfile(m), f"{name} > {m.name}")
        except (tarfile.TarError, OSError, EOFError) as e: raise Refused(f"cannot look inside {name}: {e}")
    return hits


def pack(a):
    accepted(); v, _ = age_version(); keys = probe(a.public); src, out = Path(a.src).resolve(), Path(a.out).resolve(); need(src.is_dir() and out.is_dir(), "SRC and DIR must be folders")
    files = [p for p in sorted(src.rglob("*")) if p.is_file() and not p.is_symlink()]; total = sum(p.stat().st_size for p in files)
    free = shutil.disk_usage(out).free; need(free - total - SPARE >= KEEP, f"{(KEEP + total + SPARE) / 10**9:.1f} GB must be free so that 10 GB stay free; {free / 10**9:.1f} GB are")
    hits = [h for p in files for h in leaked(p, p.relative_to(src).as_posix())]; [print(f"PRIVATE KEY in {h}") for h in hits]; need(not hits, "a private age key is inside the evidence; nothing was packed")
    c = [sys.executable, "-I", str(ARCHIVE), "pack", str(src), "--id", a.id, "--recipients", str(Path(a.public).resolve()), "--out", str(out)] + (["--reviewed", a.reviewed] if a.reviewed else [])
    sys.stdout.flush(); need(subprocess.run(c, env=age_env()).returncode == 0, "the archive tool stopped; see above"); f = out / f"{a.id}.age"; only_pq(f, len(keys))
    print(f"age      {v}, {len(keys)} post-quantum entry, key {' '.join(map(fingerprint, keys))}\nPACKED_PQ=GOOD")


def mac(a):
    m = accepted(); need(sys.version_info >= (3, 10), "Python 3.10 or later is needed"); v, exe = age_version(); ident, disk = Path(a.identity).resolve(), Path(a.disk).resolve()
    need(ident.is_file(), "the private key file is missing"); need(os.path.ismount(disk) and disk.stat().st_dev != Path.home().stat().st_dev, f"{disk} is not a mounted external disk"); need(disk not in ident.parents, "the private key lies on the archive disk; keep the two apart")
    need(not stat.S_IMODE(ident.stat().st_mode) & 0o077, "other users can read the private key; run chmod 600 on it"); keys = probe(a.public, ident); print(f"ok    archive.py is the version from part A\nok    Python {platform.python_version()}, age {v} at {exe}")
    [print(f"ok    the two keys are a pair, fingerprint {fingerprint(k)}") for k in keys]
    size = Path(a.file).stat().st_size if a.file else 0; free = shutil.disk_usage(disk).free; need(free > size + SPARE, "not enough space on the disk")
    line = next((l for l in subprocess.run(["mount"], capture_output=True, text=True).stdout.splitlines() if f" on {disk} " in l), ""); need(size < FAT_LIMIT or "msdos" not in line, "this disk's format cannot hold a file of 4 GB")
    with tempfile.NamedTemporaryFile(dir=disk, prefix=".rlt-probe-") as t: b = os.urandom(4096); t.write(b); t.flush(); os.fsync(t.fileno()); t.seek(0); need(t.read() == b, "the disk does not read back what was written")
    print(f"ok    {disk} is mounted and writable, {free / 2**30:.0f} GiB free{('; ' + line.split('(')[-1].split(',')[0].rstrip(')')) if '(' in line else ''}\nmachine {m.host()}")
    if a.file: only_pq(a.file, len(keys)); print("ok    the file is encrypted for post-quantum keys only")
    print("MAC_READY=GOOD")


def inside(a):
    """The project's own seals, read from each archive without unpacking it."""
    m = accepted(); root = Path(a.dir).resolve(); tars = [p for p in sorted(root.rglob("*")) if p.is_file() and p.name.endswith(TARS)]; need(tars, "no archives in DIR"); bad = open_ = 0
    for p in tars:
        files, seals = {}, {}
        try:
            with tarfile.open(p, "r|*") as t:
                for i in t:
                    if not i.isreg(): continue
                    n = os.path.normpath(i.name); f = t.extractfile(i)
                    if m.SEALS.fullmatch(n.rsplit("/", 1)[-1]): seals[n] = f.read(); h = hashlib.sha256(seals[n])
                    else:
                        h = hashlib.sha256(); [h.update(b) for b in iter(lambda: f.read(1 << 20), b"")]
                    files[n] = {"sha256": h.hexdigest()}
        except (tarfile.TarError, OSError, EOFError) as e: print(f"WRONG {p.name}: {e}"); bad += 1; continue
        good, wrong = m.check_seals(files, seals.__getitem__); print(f"{p.name}: {len(files)} files, {len(good)} seals hold, {len(wrong)} do not"); [print(f"  does not hold: {s}") for s in wrong]; bad += len(wrong); open_ += not (good or wrong)
        if not (good or wrong): print("  no seal inside; look at it by hand")
    print(f"INSIDE={'DIFFERENT' if bad else 'NO_SEAL' if open_ else 'PASS'}"); return 1 if bad else 3 if open_ else 0


def show_header(a): k = only_pq(a.file); print(f"{len(k)} post-quantum entry, nothing else\nHEADER=GOOD")


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = p.add_subparsers(dest="do", required=True)
    x = q.add_parser("install-age"); x.add_argument("--file")
    x = q.add_parser("server"); x.add_argument("--public", required=True)
    x = q.add_parser("collect"); x.add_argument("--root", required=True); x.add_argument("--to", required=True)
    x = q.add_parser("pack"); x.add_argument("src"); [x.add_argument(f"--{n}", required=True) for n in ("id", "public", "out")]; x.add_argument("--reviewed")
    x = q.add_parser("mac"); [x.add_argument(f"--{n}", required=True) for n in ("identity", "public", "disk")]; x.add_argument("--file")
    q.add_parser("header").add_argument("file"); q.add_parser("inside").add_argument("dir"); a = p.parse_args(argv)
    try: return {"install-age": install_age, "server": server, "collect": collect, "pack": pack, "mac": mac, "header": show_header, "inside": inside}[a.do](a) or 0
    except Refused as e: print(f"REFUSED: {e}"); return 1


if __name__ == "__main__":
    sys.exit(main())
