#!/usr/bin/env python3
"""RLT-OPS-001-B2-F1: the accepted send step, asking the object listing instead of HEAD.

  b2send.py check --receipt R --store store.json [--file F]     every test that comes before an upload; uploads nothing
  b2send.py send  --receipt R --store store.json [--file F]     the same tests, then the accepted send of archive.py

A 403 is never read as "absent". The client stops every call that deletes, changes a lock or bypasses governance.
Runs on the server with the environment used for check-store (boto3, AWS_SHARED_CREDENTIALS_FILE).
"""
import argparse, datetime as dt, hashlib, importlib.util, sys, time, uuid
from pathlib import Path

ARCHIVE = Path(__file__).resolve().parent.parent / "rlt-ops-001" / "archive.py"
ACCEPTED = "a82fa9ff8e99d826180412117166794fc3379be7081784ba3ab887a5f972daf0"          # archive.py as run in part A
ALLOWED = {"GetBucketVersioning", "GetObjectLockConfiguration", "ListObjectVersions", "GetObjectRetention", "GetObject", "HeadObject",
           "PutObject", "CreateMultipartUpload", "UploadPart", "CompleteMultipartUpload", "AbortMultipartUpload"}          # the last one drops only its own unfinished upload
TRIES, PAUSE = 6, 5          # how long an upload may take to appear in the listing


def load(path=None):
    path = path or ARCHIVE
    if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest() != ACCEPTED: raise SystemExit("REFUSED: archive.py differs from the version accepted in part A")
    s = importlib.util.spec_from_file_location("archive", path); m = importlib.util.module_from_spec(s); sys.dont_write_bytecode = True; s.loader.exec_module(m); return m


def correct(A):
    """The accepted store class with three answers taken from other calls. send() itself is untouched."""
    need, Refused = A.need, A.Refused

    class Store(A.Store):
        def __init__(self, path):
            super().__init__(path); self.size = None; self.asked = False; self.s3.meta.events.register("before-call.s3", self.guard)

        @staticmethod
        def guard(model, params, **_):
            headers = {k.lower() for k in params.get("headers", {})}
            if model.name not in ALLOWED or "x-amz-bypass-governance-retention" in headers: raise Refused(f"{model.name} is prohibited here")

        def listing(self, prefix):
            """All versions and hide markers under a prefix. Anything but a complete, matching answer stops the run."""
            try: r = super().call("list_object_versions", Prefix=prefix, MaxKeys=1000)
            except self.error as e: raise Refused(f"cannot tell whether the object exists, the listing failed: {e}")
            need(r.get("ResponseMetadata", {}).get("HTTPStatusCode") == 200 and r.get("Prefix") == prefix and r.get("IsTruncated") is False, "cannot tell whether the object exists: the listing is incomplete or answers another question")
            return r.get("Versions") or [], r.get("DeleteMarkers") or []

        def named(self, key):
            v, d = self.listing(key); return [x for x in v if x["Key"] == key], [x for x in d if x["Key"] == key]

        def exists(self, key):
            """None if the name was never used. After an upload: the one version, or a refusal."""
            v, d = self.named(key)
            if not self.asked: self.asked = True; need(not d, "an object with this name existed and is hidden; nothing was uploaded"); return v[0] if v else None
            for _ in range(TRIES - 1):
                if v or d: break
                time.sleep(PAUSE); v, d = self.named(key)
            need(len(v) == 1 and not d, f"expected one version after the upload, the listing shows {len(v)} and {len(d)} hide markers; copy not counted")
            need(v[0].get("Size") == self.size and v[0].get("VersionId"), "the listed size differs from the file; copy not counted"); return v[0]

        def call(self, name, **k):
            """send() confirms the lock through head_object. The lock itself is the direct source."""
            if name != "head_object": return super().call(name, **k)
            need(k.get("VersionId"), "a version is needed to read its lock")
            try: r = super().call("get_object_retention", **k).get("Retention") or {}
            except self.error as e: raise Refused(f"the lock could not be read, copy not counted: {e}")
            return {"ObjectLockMode": r.get("Mode"), "ObjectLockRetainUntilDate": r.get("RetainUntilDate")}

        def ready(self):
            """Before an upload: does each later question get a true answer from this store, with this key?"""
            super().ready(); probe = f"{self.c['prefix']}probe/"; again = "run archive.py check-store again, then retry"
            v, _ = self.listing(probe); need(v, f"the listing shows no test object from check-store, so an empty answer proves nothing; {again}")
            p = max(v, key=lambda x: x["LastModified"]); mine, _ = self.named(p["Key"]); need(p["VersionId"] in [x["VersionId"] for x in mine], "the listing misses an object that exists")
            o = self.call("head_object", Key=p["Key"], VersionId=p["VersionId"]); need(o["ObjectLockMode"] == self.c["mode"] and isinstance(o["ObjectLockRetainUntilDate"], dt.datetime), f"the lock of the test object cannot be read; {again}")
            try: h = self.read_back(p["Key"], p["VersionId"])[0]
            except self.error as e: raise Refused(f"the test object cannot be read back: {e}")
            need(h in {hashlib.sha256(b).hexdigest() for b in (b"first", b"second")}, "the test object reads back differently")
            absent = f"{self.c['prefix']}absent/{uuid.uuid4().hex}"; need(self.named(absent) == ([], []), "the listing shows an object under a random name"); self.seen = (p, absent)
            print("ok    the listing finds a known locked object, its lock and bytes are readable, and a random name is absent")

        def head_codes(self):
            """For the record only; decides nothing."""
            def code(**k):
                try: return A.Store.call(self, "head_object", **k)["ResponseMetadata"]["HTTPStatusCode"]
                except self.error as e: return getattr(e, "response", {}).get("ResponseMetadata", {}).get("HTTPStatusCode", "no answer")
            p, absent = self.seen; return code(Key=absent), code(Key=p["Key"], VersionId=p["VersionId"])
    return Store


def run(a, A):
    r = A.load(a.receipt); f = Path(a.file or str(a.receipt).replace(".receipt.json", ".age")); S = correct(A)
    A.need(A.file_digest(f) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the file differs from the receipt")
    if a.do == "check":
        s = S(a.store); s.ready(); s.checked(); key = f"{s.c['prefix']}{r['id']}/{r['encrypted_sha256']}.age"; A.need(not s.exists(key), "an object with this name exists already")
        print(f"ok    this archive's name is unused, and no hidden version exists\nfile  {r['encrypted_bytes'] / 2**20:.1f} MiB, sent in {'one request' if r['encrypted_bytes'] < s.transfer.multipart_threshold else 'several parts'}"); m, k = s.head_codes(); print(f"note  HEAD answers {m} for a missing object and {k} for a known one\nSEND_CHECK=GOOD, nothing was uploaded"); return 0
    class Sized(S):
        def __init__(self, path): super().__init__(path); self.size = r["encrypted_bytes"]
    A.Store = Sized; return A.send(argparse.Namespace(receipt=a.receipt, store=a.store, file=str(f))) or 0


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = p.add_subparsers(dest="do", required=True)
    for n in ("check", "send"): x = q.add_parser(n); x.add_argument("--receipt", required=True); x.add_argument("--store", required=True); x.add_argument("--file")
    a = p.parse_args(argv); A = load()
    try: return run(a, A)
    except A.Refused as e: print(f"REFUSED: {e}"); return 1


if __name__ == "__main__":
    sys.exit(main())
