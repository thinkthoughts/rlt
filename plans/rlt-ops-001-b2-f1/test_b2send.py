#!/usr/bin/env python3
"""Tests for b2send.py, named after its controls. The store is the stand-in from part A, taught to answer HEAD like the reported
Backblaze behavior. Needs the packages in ../rlt-ops-001/requirements.txt and age."""
import contextlib, datetime as dt, importlib.util, io, json, os, pathlib, sys, types, unittest, urllib.parse
from unittest import mock
sys.dont_write_bytecode = True; HERE = pathlib.Path(__file__).resolve().parent
def module(n, f): s = importlib.util.spec_from_file_location(n, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
M = module("b2send", os.environ.get("B2SEND", HERE / "b2send.py")); M.ARCHIVE = HERE.parent / "rlt-ops-001/archive.py"; M.PAUSE = 0; T = module("test_ops_a", HERE.parent / "rlt-ops-001/test_ops.py"); import boto3


class F(T.Base):
    def setUp(self):
        super().setUp(); self.store = self.bucket(); self.ok(*self.pack()); self.before = self.receipt.read_bytes(); self.key = f"evidence/RUN-1/{self.rec()['encrypted_sha256']}.age"; self.ops = []; self.head = "missing"; self.hook = self.parts = None; make = boto3.client
        def client(*a, **k):
            c = make(*a, **k)
            def b2(model, params, **_):
                self.ops.append(model.name)
                if self.hook: self.hook(model.name, params)
                if model.name == "CreateMultipartUpload": x = {k.lower(): v for k, v in params["headers"].items()}; self.parts = (x["x-amz-object-lock-mode"], dt.datetime.fromisoformat(x["x-amz-object-lock-retain-until-date"].replace("Z", "+00:00")))
                if model.name == "HeadObject" and (self.head == "all" or "/evidence/RUN-1/" in params["url"] and not self.there() or "/absent/" in params["url"]):
                    return types.SimpleNamespace(status_code=403, headers={}), {"Error": {"Code": "403", "Message": "Forbidden"}, "ResponseMetadata": {"HTTPStatusCode": 403}}
                if model.name == "GetObjectRetention":          # moto lacks this call; answer it from the stored lock
                    u = urllib.parse.urlsplit(params["url"]); h = self.s3.head_object(Bucket=self.b, Key=urllib.parse.unquote(u.path).split("/", 2)[2], VersionId=params["query_string"]["versionId"])
                    mode, until = h.get("ObjectLockMode"), h.get("ObjectLockRetainUntilDate")
                    if not mode and self.parts: mode, until = self.parts          # moto also drops the lock of an upload in parts; take the one that was asked for
                    return types.SimpleNamespace(status_code=200, headers={}), {"Retention": {"Mode": mode, "RetainUntilDate": until}, "ResponseMetadata": {"HTTPStatusCode": 200}}
            c.meta.events.register_last("before-call.s3", b2); return c
        p = mock.patch.object(boto3, "client", client); p.start(); self.addCleanup(p.stop)
    def there(self): r = self.s3.list_object_versions(Bucket=self.b, Prefix=self.key); return len(r.get("Versions", [])) + len(r.get("DeleteMarkers", []))
    def run_(self, do="send", code=0, say="", alter=None):
        """alter(name, reply, arguments) may change what the store answers, or raise."""
        o = io.StringIO(); real = M.load
        def load(path=None):
            A = real(path)
            if alter: call = A.Store.call; A.Store.call = lambda s, name, **k: alter(name, call(s, name, **k), k)
            return A
        with contextlib.redirect_stdout(o), mock.patch.object(M, "load", load): got = M.main([do, "--receipt", str(self.receipt), "--store", str(self.store)])
        self.assertEqual(got, code, o.getvalue()); self.assertIn(say, o.getvalue()); return o.getvalue()
    def stopped(self, say, n=0, **k): self.run_(code=1, say=say, **k); self.assertEqual(self.there(), n); self.assertEqual(self.receipt.read_bytes(), self.before)
    def fault(self, code=403): from botocore.exceptions import ClientError; return ClientError({"Error": {"Code": str(code), "Message": "x"}, "ResponseMetadata": {"HTTPStatusCode": code}}, "ListObjectVersions")

    def test_F1_reproduced(self):
        self.no("cannot tell whether the object exists: An error occurred (403) when calling the HeadObject operation: Forbidden", "send", "--receipt", self.receipt, "--store", self.store); self.assertEqual(self.there(), 0)
    def test_F2_corrected(self):
        for head in ("missing", "all"):
            self.head = head; self.run_(say="object copy read back and equal, GOVERNANCE lock until"); self.assertEqual(self.there(), 1); c, = self.rec()["copies"]; self.assertEqual((c["kind"], c["key"], c["mode"]), ("object", self.key, "GOVERNANCE")); self.assertNotIn("an object copy with a deletion lock in force", T.A.missing(self.rec()))
            self.enc.unlink(); self.receipt.unlink(); self.ok(*self.pack()); self.before = self.receipt.read_bytes(); self.key = f"evidence/RUN-1/{self.rec()['encrypted_sha256']}.age"; self.ops.clear()
    def test_F2_several_parts(self):
        (self.src / "big").write_bytes(os.urandom(66 * 2**20)); self.enc.unlink(); self.receipt.unlink(); self.ok(*self.pack()); self.key = f"evidence/RUN-1/{self.rec()['encrypted_sha256']}.age"; self.run_("check", say="several parts"); self.run_(say="read back and equal"); self.assertIn("CompleteMultipartUpload", self.ops); self.assertEqual(self.there(), 1)
    def test_F3_duplicates(self):
        self.run_(); self.before = self.receipt.read_bytes(); self.stopped("exists already", n=1); self.run_("check", code=1, say="exists already"); self.s3.delete_object(Bucket=self.b, Key=self.key); self.stopped("is hidden", n=2); self.run_("check", code=1, say="is hidden"); self.assertEqual(self.ops.count("PutObject"), 1)
    def test_F3_neighbour_is_no_duplicate(self): self.s3.put_object(Bucket=self.b, Key=self.key + ".other", Body=b"x"); self.run_("check", say="SEND_CHECK=GOOD")
    def test_F4_listing_faults(self):
        def on(change):
            def f(name, r, k):
                if name == "list_object_versions" and k["Prefix"] == self.key: return change(r)
                return r
            return f
        def refuse(c): raise self.fault(c)
        for c in (lambda r: refuse(403), lambda r: refuse(500), lambda r: refuse(404)): self.stopped("the listing failed", alter=on(c))
        for c in (lambda r: r | {"IsTruncated": True}, lambda r: r | {"Prefix": "evidence/"}, lambda r: {k: v for k, v in r.items() if k != "IsTruncated"}, lambda r: r | {"ResponseMetadata": {"HTTPStatusCode": 206}}): self.stopped("incomplete or answers another question", alter=on(c))
    def test_F5_proof_first(self):
        def on(op, change, where="/probe/"):
            def f(name, r, k): return change(r) if name == op and where in (k.get("Prefix") or k.get("Key") or "") else r
            return f
        none = lambda r: {k: v for k, v in r.items() if k != "Versions"}
        def fail(r): raise self.fault()
        self.stopped("proves nothing", alter=on("list_object_versions", none)); n = []
        def second(r): n.append(1); return none(r) if len(n) == 2 else r
        self.stopped("misses an object that exists", alter=on("list_object_versions", second)); self.stopped("the lock could not be read", alter=on("get_object_retention", fail)); self.stopped("lock of the test object cannot be read", alter=on("get_object_retention", lambda r: r | {"Retention": {}})); self.stopped("cannot be read back", alter=on("get_object", fail)); self.stopped("reads back differently", alter=on("get_object", lambda r: r | {"Body": types.SimpleNamespace(iter_chunks=lambda n: [b"other"])}))
        def ghost(name, r, k): return r | {"Versions": [{"Key": k["Prefix"], "VersionId": "1"}]} if name == "list_object_versions" and "/absent/" in k["Prefix"] else r
        self.stopped("under a random name", alter=ghost)
    def test_F6_race(self):
        def race(name, params):
            if name == "PutObject": self.hook = None; self.s3.put_object(Bucket=self.b, Key=self.key, Body=b"other")
        self.hook = race; self.stopped("the listing shows 2", n=2)
    def test_F6_size(self):
        def f(name, r, k): return r | {"Versions": [v | {"Size": 1} for v in r["Versions"]]} if name == "list_object_versions" and k["Prefix"] == self.key and r.get("Versions") else r
        self.stopped("listed size differs", n=1, alter=f)
    def late(self, op, change): return lambda name, r, k: change(r) if name == op and self.key in (k.get("Prefix") or k.get("Key") or "") else r
    def test_F7_lock(self):
        r = lambda **k: lambda x: x | {"Retention": x["Retention"] | k}; i = 0
        for c, why in ((lambda x: x | {"Retention": {}}, "shows no lock"), (r(Mode="COMPLIANCE"), "less than asked"), (r(RetainUntilDate=T.A.now() + dt.timedelta(days=300)), "less than asked")):
            self.enc.unlink(); self.receipt.unlink(); self.ok(*self.pack()); self.before = self.receipt.read_bytes(); self.key = f"evidence/RUN-1/{self.rec()['encrypted_sha256']}.age"; self.stopped(why, n=1, alter=self.late("get_object_retention", c))
    def test_F7_bytes(self): self.stopped("bytes differ", n=1, alter=self.late("get_object", lambda r: r | {"Body": types.SimpleNamespace(iter_chunks=lambda n: [b"other"])}))
    def test_F7_never_listed(self): self.stopped("the listing shows 0", n=1, alter=self.late("list_object_versions", lambda r: {k: v for k, v in r.items() if k != "Versions"}))
    def test_F7_listed_late(self):
        n = []
        def slow(r): n.append(1); return {k: v for k, v in r.items() if k != "Versions"} if len(n) < 4 else r
        self.run_(alter=self.late("list_object_versions", slow), say="read back and equal")
    def test_F8_prohibited(self):
        self.run_(); self.assertLessEqual(set(self.ops), M.ALLOWED); self.assertFalse([o for o in self.ops if "Delete" in o or o == "PutObjectRetention"]); A = M.load(); s = M.correct(A)(self.store); v = self.rec()["copies"][0]["version"]; self.ops.clear(); k = dict(Key=self.key, VersionId=v)
        for name, x in (("delete_object", k), ("delete_object", k | {"BypassGovernanceRetention": True}), ("delete_objects", {"Delete": {"Objects": [{"Key": self.key}]}}), ("put_object_retention", k | {"Retention": {"Mode": "GOVERNANCE", "RetainUntilDate": A.now()}, "BypassGovernanceRetention": True}), ("put_object_legal_hold", k | {"LegalHold": {"Status": "OFF"}}), ("put_bucket_versioning", {"VersioningConfiguration": {"Status": "Suspended"}}), ("delete_bucket", {})):
            with self.assertRaises(A.Refused): s.call(name, **x)
        self.assertEqual(self.ops, []); self.assertEqual(self.there(), 1)
        with self.assertRaises(A.Refused): s.guard(types.SimpleNamespace(name="PutObject"), {"headers": {"X-Amz-Bypass-Governance-Retention": "true"}})
    def test_F9_accepted_and_checked(self):
        f = self.t / "archive.py"; f.write_bytes(M.ARCHIVE.read_bytes() + b"\n")
        with mock.patch.object(M, "ARCHIVE", f), self.assertRaises(SystemExit) as e: self.run_()
        self.assertIn("differs from the version accepted", str(e.exception)); pathlib.Path(f"{self.store}.checked").unlink(); self.stopped("check-store has not passed"); self.run_("check", code=1, say="check-store has not passed")
    def test_F10_check(self):
        o = self.run_("check", say="SEND_CHECK=GOOD"); self.assertIn("HEAD answers 403 for a missing object and 200 for a known one", o); self.assertIn("one request", o); self.assertEqual(self.there(), 0); self.assertEqual(self.receipt.read_bytes(), self.before); self.assertNotIn("PutObject", self.ops); b = self.enc.read_bytes(); self.enc.write_bytes(b + b"x"); self.run_("check", code=1, say="differs from the receipt"); self.stopped("differs from the receipt")


if __name__ == "__main__":
    unittest.main()
