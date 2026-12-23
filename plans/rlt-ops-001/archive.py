#!/usr/bin/env python3
"""RLT-OPS-001: archive evidence in two encrypted places, and prove that it can be restored.

On the server
  archive.py pack SRC --id NAME --recipients PUBLIC_KEYS --out DIR    check seals, pack, encrypt; writes NAME.age and NAME.receipt.json
  archive.py check-store --store store.json                          does this bucket really refuse deletion? run once per bucket
  archive.py send --receipt R --store store.json [--file F]          upload with a lock, download again, compare
On Dan's computer
  archive.py keep --receipt R --store store.json --disk DIR          download to the disk, read back, compare
  archive.py restore --receipt R --identity PRIVATE_KEY --file F --to EMPTY_DIR
Anywhere
  archive.py status --receipt R         ARCHIVED, or what is still missing
  archive.py public --receipt R         the receipt for Git, without storage places

SRC is only read. Nothing here deletes evidence. A failed step removes only its own unfinished output. Receipts name storage
places, so keep them private. Storage keys come from the usual AWS environment or profile, never from store.json.
Needs Python 3.10 and age (https://age-encryption.org). The commands that use a store also need boto3.
"""
import argparse, datetime as dt, hashlib, io, json, os, re, shutil, stat, subprocess, sys, tarfile, uuid
from pathlib import Path

FORMAT, MANIFEST = "rlt-ops-receipt/1", "RLT-MANIFEST.json"
SEALS = re.compile(r"SHA256SUMS(\..+)?|MANIFEST\.sha256")
LOCK_MODE, LOCK_DAYS, CHECK_DAYS = "GOVERNANCE", 365, 90          # Dan, 2026-12-23; a store check is good for 90 days
HOLD_DAYS, SPARE = 30, 2**30          # holding period approved 2026-12-23; free space left beside an archive
SECRETS = [("private key", rb"-----BEGIN [A-Z ]*PRIVATE KEY|AGE-SECRET-KEY-1[0-9A-Z]"), ("GitHub token", rb"\b(gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})"),
           ("AWS key", rb"\bA(KIA|SIA)[A-Z0-9]{16}\b"), ("API key", rb"\bsk-[A-Za-z0-9_-]{24,}"), ("password", rb"(?i)\b(password|passwd|secret_?key)\s*[=:]\s*['\"]?[^\s'\"]{8,}")]
NAMES = re.compile(r"(^|/)(\.env(\..*)?|id_(rsa|ed25519|ecdsa)|\.netrc|\.aws|\.ssh|.*\.pem|.*credentials.*)(/|$)", re.I)


class Refused(Exception):
    pass


def need(ok, why):
    if not ok:
        raise Refused(why)


now = lambda: dt.datetime.now(dt.timezone.utc)
stamp = lambda t: t.strftime("%Y-%m-%dT%H:%M:%SZ")
when = lambda s: dt.datetime.strptime(s, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=dt.timezone.utc)
dump = lambda o: (json.dumps(o, indent=1, sort_keys=True, ensure_ascii=False) + "\n").encode()


def host():
    """A short name for this machine that reveals nothing else about it."""
    f = Path("/etc/machine-id"); m = f.read_text().strip() if f.exists() else ""
    return hashlib.sha256(f"rlt-ops:{m or uuid.getnode()}".encode()).hexdigest()[:16]


def digest(f):
    h = hashlib.sha256(); n = 0
    for b in iter(lambda: f.read(1 << 20), b""):
        h.update(b); n += len(b)
    return h.hexdigest(), n


def file_digest(p):
    with open(p, "rb") as f:
        return digest(f)


def save(path, data):
    t = Path(f"{path}.new"); t.write_bytes(data); os.chmod(t, 0o600); os.replace(t, path)


def load(path):
    try:
        r = json.loads(Path(path).read_text())
    except (OSError, ValueError) as e:
        raise Refused(f"receipt unreadable: {e}")
    need(isinstance(r, dict) and r.get("format") == FORMAT, "not a receipt of this tool"); return r


# ---- looking at a folder
def inventory(src):
    """Every file with its digest, every link with its target. Anything else, or anything unreadable, stops the run."""
    files, links = {}, {}
    def stop(e): raise Refused(f"unreadable: {e.filename}")
    for d, ds, fs in os.walk(src, onerror=stop):
        for n in sorted(ds + fs):
            p = Path(d, n); st = p.lstat(); rel = p.relative_to(src).as_posix()
            if stat.S_ISLNK(st.st_mode): links[rel] = os.readlink(p)
            elif stat.S_ISREG(st.st_mode):
                try: h, size = file_digest(p)
                except OSError: raise Refused(f"unreadable: {rel}")
                files[rel] = {"sha256": h, "bytes": size, "mode": st.st_mode & 0o777}
            elif not stat.S_ISDIR(st.st_mode): raise Refused(f"neither a file, a folder nor a link: {rel}")
    need(files, "no files"); need(MANIFEST not in files, f"{MANIFEST} is a reserved name")
    return files, links


def check_seals(files, read):
    """Which seals hold. Paths in a seal count from its own folder or, as in some of our projects, from one folder above it."""
    good, bad = [], []
    for s in sorted(f for f in files if SEALS.fullmatch(f.rsplit("/", 1)[-1])):
        lines = [l.strip() for l in read(s).decode(errors="replace").splitlines() if l.strip() and not l.startswith("#")]
        rows = [re.fullmatch(r"([0-9a-f]{64}) [ *](?:\./)?(.+)", l) for l in lines]; up = s.split("/")[:-1]
        holds = lambda base: all(files.get(os.path.normpath("/".join([*base, m[2]])).replace(os.sep, "/"), {}).get("sha256") == m[1] for m in rows)
        (good if rows and all(rows) and any(holds(up[:n]) for n in range(len(up), -1, -1)) else bad).append(s)
    return good, bad


def look_for_secrets(src, files):
    hits = []
    for rel in sorted(files):
        if NAMES.search(rel): hits.append(f"{rel}: file name")
        tail = b""; kinds = set()
        with open(src / rel, "rb") as f:
            for b in iter(lambda: f.read(1 << 20), b""):
                kinds |= {k for k, x in SECRETS if re.search(x, tail + b)}; tail = b[-200:]
        hits += [f"{rel}: looks like a {k}" for k in sorted(kinds)]
    return hits


class Hashing:
    """A file that is digested while tar reads it."""
    def __init__(self, f): self.f, self.h = f, hashlib.sha256()
    def read(self, n=-1): b = self.f.read(n); self.h.update(b); return b


def pack(a):
    src, out = Path(a.src).resolve(), Path(a.out).resolve()
    need(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{2,80}", a.id), "NAME: letters, digits, dot, dash and underscore"); need(src.is_dir(), "SRC is not a folder")
    need(out.is_dir() and out != src and src not in out.parents, "DIR must exist, outside SRC")
    keys = [l.strip() for l in Path(a.recipients).read_text().splitlines() if l.strip() and not l.startswith("#")]
    need(keys and all(k.startswith(("age1", "ssh-ed25519 ")) for k in keys), "the recipients file may hold public keys only")
    target, receipt = out / f"{a.id}.age", out / f"{a.id}.receipt.json"; need(not target.exists() and not receipt.exists(), f"{a.id} exists already in DIR")
    files, links = inventory(src); good, bad = check_seals(files, lambda s: (src / s).read_bytes())
    for s in a.seal or []: need(s in good, f"seal does not hold: {s}")
    if not a.unsealed: need(good, "no seal holds in this folder. Give --unsealed REASON if it never had one")
    if bad and not a.seal and not a.unsealed: raise Refused("these seals do not hold as they stand: " + ", ".join(bad[:8]) + ". If they are only copies of seals, name the ones that count with --seal")
    hits = look_for_secrets(src, files)
    manifest = dump({"format": "rlt-ops-manifest/1", "id": a.id, "files": files, "links": links, "seals": good, "seals_not_holding": bad, "unsealed": a.unsealed or ""})
    review = hashlib.sha256(manifest + "\n".join(hits).encode()).hexdigest()[:16]
    if hits and a.reviewed != review:
        print("Look at these before anything leaves the server:"); [print("  ", h) for h in hits]
        raise Refused(f"possible private data. If all of it may be archived, encrypted, add --reviewed {review}")
    total = sum(f["bytes"] for f in files.values()); free = shutil.disk_usage(out).free
    need(free >= total + SPARE, f"needs {(total + SPARE) / 2**30:.1f} GiB free in DIR, has {free / 2**30:.1f}")
    part = out / f"{a.id}.age.part"
    try:
        with open(part, "xb") as sink:
            age = subprocess.Popen(["age", *[x for k in keys for x in ("-r", k)]], stdin=subprocess.PIPE, stdout=sink, stderr=subprocess.PIPE)
            try:
                with tarfile.open(fileobj=age.stdin, mode="w|gz", format=tarfile.PAX_FORMAT) as t:
                    i = tarfile.TarInfo(MANIFEST); i.size = len(manifest); i.mode = 0o644; t.addfile(i, io.BytesIO(manifest))
                    for rel, f in sorted(files.items()):
                        i = tarfile.TarInfo(rel); i.size = f["bytes"]; i.mode = f["mode"]; i.mtime = int((src / rel).lstat().st_mtime)
                        with open(src / rel, "rb") as g:
                            h = Hashing(g); t.addfile(i, h); need(h.h.hexdigest() == f["sha256"] and not g.read(1), f"changed while packing: {rel}")
                age.stdin.close()
            finally:
                if not age.stdin.closed:
                    try: age.stdin.close()
                    except OSError: pass
                err = age.stderr.read().decode(errors="replace"); code = age.wait(); age.stderr.close()
            need(code == 0, f"age: {err.strip()[-300:]}"); sink.flush(); os.fsync(sink.fileno())
        need(inventory(src) == (files, links), "the folder changed while packing")
        h, size = file_digest(part); os.replace(part, target)
    except (OSError, tarfile.TarError) as e:
        raise Refused(f"packing stopped: {e}")
    finally:
        part.unlink(missing_ok=True)
    save(receipt, dump({"format": FORMAT, "id": a.id, "packed": stamp(now()), "host": host(), "files": len(files), "links": len(links), "bytes": total, "seals": len(good), "unsealed": a.unsealed or "",
        "manifest_sha256": hashlib.sha256(manifest).hexdigest(), "encrypted_sha256": h, "encrypted_bytes": size, "recipients": sorted(hashlib.sha256(k.encode()).hexdigest()[:16] for k in keys), "copies": [], "restores": []}))
    print(f"packed   {len(files)} files, {total / 2**20:.1f} MiB, {len(good)} seals hold\nfile     {target}\nreceipt  {receipt}\nsha256   {h}\nNOT ARCHIVED yet")


# ---- object store
class Store:
    def __init__(self, path):
        c = json.loads(Path(path).read_text()); need(set(c) == {"provider", "endpoint", "region", "bucket", "prefix", "mode", "lock_days"}, "store.json: provider, endpoint, region, bucket, prefix, mode, lock_days, and no keys")
        need(c["mode"] == LOCK_MODE and isinstance(c["lock_days"], int) and c["lock_days"] >= LOCK_DAYS, f"store.json: the approved lock is {LOCK_MODE} for at least {LOCK_DAYS} days")
        import boto3, botocore; self.c = c; self.record = Path(f"{path}.checked"); k = boto3.Session().get_credentials(); need(k, "no storage credentials found"); self.mark = hashlib.sha256(dump([c, k.access_key])).hexdigest(); self.error = (botocore.exceptions.ClientError, botocore.exceptions.BotoCoreError)
        self.s3 = boto3.client("s3", endpoint_url=c["endpoint"] or None, region_name=c["region"] or None)
        from boto3.s3.transfer import TransferConfig; self.transfer = TransferConfig(multipart_threshold=64 * 2**20, multipart_chunksize=64 * 2**20)

    def call(self, name, **k):
        return getattr(self.s3, name)(Bucket=self.c["bucket"], **k)

    def ready(self):
        try:
            need(self.call("get_bucket_versioning").get("Status") == "Enabled", "the bucket keeps no versions")
            need(self.call("get_object_lock_configuration")["ObjectLockConfiguration"].get("ObjectLockEnabled") == "Enabled", "the bucket has no deletion lock")
        except self.error as e: raise Refused(f"versioning or deletion lock could not be confirmed: {e}")

    def checked(self):
        """Has check-store passed for exactly these settings and this key, lately?"""
        try: r = json.loads(self.record.read_text()); good = r["mark"] == self.mark and now() - dt.timedelta(days=CHECK_DAYS) <= when(r["passed"]) <= now()
        except (OSError, ValueError, KeyError, TypeError): good = False
        need(good, "check-store has not passed for these settings and this key in the last 90 days")

    def refuses(self, name, **k):
        """True only if the store itself says no. A network fault or a missing object is not a refusal."""
        try: self.call(name, **k); return False
        except self.error as e:
            r = getattr(e, "response", {}); return r.get("ResponseMetadata", {}).get("HTTPStatusCode") in (400, 403) and r["Error"]["Code"] in ("AccessDenied", "InvalidRequest", "ObjectLocked", "InvalidArgument")

    def exists(self, key):
        try: return self.call("head_object", Key=key)
        except self.error as e:
            need(getattr(e, "response", {}).get("ResponseMetadata", {}).get("HTTPStatusCode") == 404, f"cannot tell whether the object exists: {e}"); return None

    def read_back(self, key, version, sink=None):
        h = hashlib.sha256(); n = 0; body = self.call("get_object", Key=key, VersionId=version)["Body"]
        for b in body.iter_chunks(1 << 20):
            h.update(b); n += len(b)
            if sink: sink.write(b)
        return h.hexdigest(), n


def check_store(a):
    s = Store(a.store); s.record.unlink(missing_ok=True); s.ready(); key = f"{s.c['prefix']}probe/{stamp(now()).replace(':', '')}-{uuid.uuid4().hex[:8]}"; until = now() + dt.timedelta(days=1)
    put = lambda b: s.call("put_object", Key=key, Body=b, ObjectLockMode=s.c["mode"], ObjectLockRetainUntilDate=until, ChecksumAlgorithm="SHA256")["VersionId"]
    first = put(b"first"); second = put(b"second"); got = {}
    got["a new upload keeps the earlier version"] = first != second and s.read_back(key, first)[0] == hashlib.sha256(b"first").hexdigest()
    got["deleting a locked version is refused"] = s.refuses("delete_object", Key=key, VersionId=first)
    got["shortening the lock is refused"] = s.refuses("put_object_retention", Key=key, VersionId=first, Retention={"Mode": s.c["mode"], "RetainUntilDate": now() + dt.timedelta(minutes=5)})
    got["shortening it with a bypass is refused to this key"] = s.refuses("put_object_retention", Key=key, VersionId=first, Retention={"Mode": s.c["mode"], "RetainUntilDate": now() + dt.timedelta(minutes=5)}, BypassGovernanceRetention=True)
    got["deleting with a bypass is refused to this key"] = s.refuses("delete_object", Key=key, VersionId=first, BypassGovernanceRetention=True)
    try: got["the version still reads back"] = s.read_back(key, first)[0] == hashlib.sha256(b"first").hexdigest()
    except s.error: got["the version still reads back"] = False
    for k, v in got.items(): print("ok   " if v else "WRONG", k)
    print(f"left behind: two small probe objects, locked for one day, under {s.c['prefix']}probe/"); need(all(got.values()), "do not use this bucket and key"); save(s.record, dump({"mark": s.mark, "passed": stamp(now())})); print("STORE_CHECK=GOOD")


def locked(s, key, version, days):
    o = s.call("head_object", Key=key, VersionId=version); mode = o.get("ObjectLockMode"); until = o.get("ObjectLockRetainUntilDate"); need(mode and until, "the uploaded version shows no lock"); until = until.astimezone(dt.timezone.utc)
    need(mode == s.c["mode"] and until >= now() + dt.timedelta(days=days) - dt.timedelta(hours=1), f"locked as {mode} until {stamp(until)}, which is less than asked"); return until


def send(a):
    r = load(a.receipt); f = Path(a.file or str(a.receipt).replace(".receipt.json", ".age")); need(file_digest(f)[0] == r["encrypted_sha256"], "the file differs from the receipt")
    s = Store(a.store); s.ready(); s.checked(); key = f"{s.c['prefix']}{r['id']}/{r['encrypted_sha256']}.age"; need(not s.exists(key), "an object with this name exists already; nothing was uploaded")
    until = now() + dt.timedelta(days=s.c["lock_days"])
    try:
        s.s3.upload_file(str(f), s.c["bucket"], key, Config=s.transfer, ExtraArgs={"ObjectLockMode": s.c["mode"], "ObjectLockRetainUntilDate": until, "ChecksumAlgorithm": "SHA256"})
        v = s.exists(key)["VersionId"]; end = locked(s, key, v, s.c["lock_days"]); h, n = s.read_back(key, v)
    except Refused: raise
    except Exception as e: raise Refused(f"upload or read-back failed, copy not counted: {e}")
    need((h, n) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the downloaded bytes differ, copy not counted")
    r["copies"].append({"kind": "object", "provider": s.c["provider"], "place": f"{s.c['endpoint'] or 'aws'} {s.c['bucket']} {key}", "key": key, "version": v, "mode": s.c["mode"], "locked_until": stamp(end), "sha256": h, "read_back": stamp(now())})
    save(a.receipt, dump(r)); print(f"object copy read back and equal, {s.c['mode']} lock until {stamp(end)}"); state(r)


# ---- second place
def keep(a):
    r = load(a.receipt); disk = Path(a.disk).resolve(); need(disk.is_dir(), "the disk folder is missing"); need(host() != r["host"], "this is the machine that packed the archive; the second copy belongs on another one")
    f = disk / f"{r['id']}.age"; need(not f.exists(), f"{f} exists already"); part = Path(f"{f}.part"); need(shutil.disk_usage(disk).free > r["encrypted_bytes"] + SPARE, "not enough space on the disk")
    try:
        with open(part, "xb") as g:
            if a.file:
                with open(a.file, "rb") as h: shutil.copyfileobj(h, g, 1 << 20)
            else:
                s = Store(a.store); c = next((c for c in r["copies"] if c["kind"] == "object"), None); need(c, "no object copy in the receipt yet"); s.read_back(c["key"], c["version"], g)
            g.flush(); os.fsync(g.fileno())
        need(file_digest(part) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the copied bytes differ, copy not counted"); os.replace(part, f)
    finally: part.unlink(missing_ok=True)
    r["copies"].append({"kind": "disk", "provider": "own disk", "place": str(f), "host": host(), "sha256": r["encrypted_sha256"], "read_back": stamp(now())}); save(a.receipt, dump(r)); shutil.copyfile(a.receipt, disk / f"{r['id']}.receipt.json")
    print(f"disk copy equal: {f}"); state(r)


# ---- restore
def restore(a):
    r = load(a.receipt); to = Path(a.to).resolve(); need(not to.exists() or (to.is_dir() and not any(to.iterdir())), "--to must be a new or empty folder"); f = Path(a.file).resolve()
    need(file_digest(f) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the encrypted file differs from the receipt"); need(shutil.disk_usage(to if to.exists() else to.parent).free > r["bytes"] + SPARE, "not enough space to restore")
    to.mkdir(exist_ok=True); got = {}; man = None
    age = subprocess.Popen(["age", "-d", "-i", a.identity, str(f)], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        with tarfile.open(fileobj=age.stdout, mode="r|gz") as t:
            for m in t:
                need(m.isreg(), f"unsafe entry: {m.name!r} is not an ordinary file"); parts = m.name.split("/")
                need(m.name and not m.name.startswith("/") and "\\" not in m.name and not {"", ".", ".."} & set(parts), f"unsafe entry: {m.name!r}")
                if man is None:
                    need(m.name == MANIFEST, "the manifest is not first"); b = t.extractfile(m).read(); need(hashlib.sha256(b).hexdigest() == r["manifest_sha256"], "the manifest differs from the receipt"); man = json.loads(b); continue
                need(m.name in man["files"] and m.name not in got, f"unsafe entry: {m.name!r} is repeated or not in the manifest"); p = to.joinpath(*parts); need(not p.exists(), f"two names meet on this disk: {m.name}")
                p.parent.mkdir(parents=True, exist_ok=True); h = Hashing(t.extractfile(m))
                with open(p, "xb") as g: shutil.copyfileobj(h, g, 1 << 20)
                os.chmod(p, man["files"][m.name]["mode"] | 0o400); got[m.name] = h.h.hexdigest(); need(got[m.name] == man["files"][m.name]["sha256"], f"digest differs: {m.name}")
    except (tarfile.TarError, OSError, EOFError) as e:
        age.kill(); raise Refused(f"cannot be opened with this key, or damaged: {e}")
    finally:
        age.stdout.close(); err = age.stderr.read(); code = age.wait(); age.stderr.close()
    need(code == 0, f"age: {err.decode(errors='replace')[-300:]}"); need(man is not None and set(got) == set(man["files"]), "files are missing from the archive")
    files, _ = inventory(to); good, _ = check_seals(files, lambda s: (to / s).read_bytes()); need(set(man["seals"]) <= set(good), "a seal that held before does not hold after the restore")
    kind = next((c["kind"] for c in r["copies"] if Path(c["place"]) == f), a.source); need(kind in ("object", "disk"), "say with --source which copy this file came from: object or disk")
    need(host() != r["host"], "restored on the machine that packed it: a useful check, and not counted")
    r["restores"].append({"date": stamp(now()), "from": kind, "host": host(), "files": len(got), "seals": len(man["seals"])}); save(a.receipt, dump(r))
    print(f"restored {len(got)} files, all digests equal, {len(man['seals'])} seals hold" + (f"\nnot recreated: {len(man['links'])} links, listed in the manifest" if man["links"] else "")); state(r)
    print("Now run the project's own check inside the restored folder, by hand.")


# ---- state
def missing(r, t=None):
    """What still stands between this receipt and ARCHIVED."""
    t = t or now(); out = []; h = r.get("encrypted_sha256")
    try:
        if not (re.fullmatch(r"[0-9a-f]{64}", h or "") and re.fullmatch(r"[0-9a-f]{64}", r["manifest_sha256"])): out.append("digests")
        ok = [c for c in r["copies"] if c.get("sha256") == h and when(c["read_back"]) <= t]
        if len(ok) != len(r["copies"]): out.append("a copy whose digest disagrees")
        obj = [c for c in ok if c["kind"] == "object" and c.get("version") and c.get("mode") in ("GOVERNANCE", "COMPLIANCE") and when(c["locked_until"]) > t]; disk = [c for c in ok if c["kind"] == "disk" and c.get("host") and c["host"] != r["host"]]
        if not obj: out.append("an object copy with a deletion lock in force")
        if not disk: out.append("an independent disk copy")
        have = {c["kind"] for c in obj + disk}
        if not any(x["from"] in have and x["files"] == r["files"] and x["host"] != r["host"] and when(x["date"]) >= when(r["packed"]) for x in r["restores"]): out.append("a restore test on another machine")
    except (KeyError, TypeError, ValueError): out.append("a complete receipt")
    return out


def archived_on(r): return max([when(max(c["read_back"] for c in r["copies"] if c["kind"] == k)) for k in ("object", "disk")] + [when(min(x["date"] for x in r["restores"]))])


def state(r):
    m = missing(r)
    if m: print("NOT ARCHIVED. Missing: " + "; ".join(m)); return 1
    d = archived_on(r); print(f"ARCHIVED on {stamp(d)}. Keep the server copy until {stamp(d + dt.timedelta(days=HOLD_DAYS))}. Removing it needs Dan's approval of a plan."); return 0


def public(a):
    r = load(a.receipt); m = missing(r)
    o = {k: r[k] for k in ("id", "packed", "files", "bytes", "seals", "unsealed", "manifest_sha256", "encrypted_sha256", "encrypted_bytes")} | {"format": "rlt-ops-public-receipt/1", "state": "NOT ARCHIVED" if m else "ARCHIVED", "missing": m,
        "copies": [{"kind": c["kind"], "read_back": c["read_back"], **({"locked_until": c["locked_until"], "mode": c["mode"]} if c["kind"] == "object" else {})} for c in r["copies"]], "restores": [{"date": x["date"], "from": x["from"], "files": x["files"]} for x in r["restores"]]}
    sys.stdout.write(dump(o).decode())


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = p.add_subparsers(dest="do", required=True)
    x = q.add_parser("pack"); x.add_argument("src"); x.add_argument("--id", required=True); x.add_argument("--recipients", required=True); x.add_argument("--out", required=True)
    x.add_argument("--seal", action="append", help="a seal that must hold, relative to SRC; repeat as needed"); x.add_argument("--unsealed", metavar="REASON"); x.add_argument("--reviewed", metavar="CODE")
    x = q.add_parser("check-store"); x.add_argument("--store", required=True)
    x = q.add_parser("send"); x.add_argument("--receipt", required=True); x.add_argument("--store", required=True); x.add_argument("--file")
    x = q.add_parser("keep"); x.add_argument("--receipt", required=True); x.add_argument("--disk", required=True); g = x.add_mutually_exclusive_group(required=True); g.add_argument("--store"); g.add_argument("--file")
    x = q.add_parser("restore"); x.add_argument("--receipt", required=True); x.add_argument("--identity", required=True); x.add_argument("--file", required=True); x.add_argument("--to", required=True); x.add_argument("--source", choices=["object", "disk"])
    for n in ("status", "public"): q.add_parser(n).add_argument("--receipt", required=True)
    a = p.parse_args(argv)
    try: return {"pack": pack, "check-store": check_store, "send": send, "keep": keep, "restore": restore, "status": lambda a: state(load(a.receipt)), "public": public}[a.do](a) or 0
    except Refused as e: print(f"REFUSED: {e}"); return 1


if __name__ == "__main__":
    sys.exit(main())
