#!/usr/bin/env python3
"""Tests for archive.py, protect.py and preflight.py, named after the RLT-OPS-001 controls. Needs age, boto3 and moto[server].

The object store is moto, a stand-in on this machine. It shows that the tools act correctly on the answers of a store. It says
nothing about a real provider: `archive.py check-store` does that.
"""
import contextlib, datetime as dt, gzip, hashlib, importlib.util, io, json, os, pathlib, shutil, stat, subprocess, sys, tarfile, tempfile, time, unittest
from unittest import mock
import logging, warnings
sys.dont_write_bytecode = True; logging.getLogger("werkzeug").setLevel(logging.ERROR)
os.environ.update(AWS_ACCESS_KEY_ID="test", AWS_SECRET_ACCESS_KEY="test", AWS_EC2_METADATA_DISABLED="true"); [os.environ.pop(k, None) for k in ("AWS_PROFILE", "AWS_SESSION_TOKEN")]; os.environ["NO_PROXY"] = os.environ["no_proxy"] = "127.0.0.1,localhost"
import boto3
from moto.server import ThreadedMotoServer
from moto.s3.models import S3Backend
from moto.s3.exceptions import AccessDeniedByLock
HERE = pathlib.Path(os.environ.get("OPS_DIR", pathlib.Path(__file__).resolve().parent))
def module(n): s = importlib.util.spec_from_file_location(n, HERE / f"{n}.py"); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
A, PF = module("archive"), module("preflight"); sha = lambda b: hashlib.sha256(b).hexdigest(); REASON = ("REFUSED",)


def snap(root): return {p.relative_to(root).as_posix(): (os.lstat(p).st_mode, os.lstat(p).st_size, os.lstat(p).st_mtime_ns, os.lstat(p).st_ino) for p in pathlib.Path(root).rglob("*")}


WEAK = S3Backend.put_object_retention          # moto accepts a shorter or weaker lock. A real store must not, so the tests add that rule
def enforce(self, bucket_name, key_name, version_id, retention):
    k = self.get_object(bucket_name, key_name, version_id=version_id)
    if k is not None and k.lock_mode and (retention[1] < k.lock_until[:19] or (k.lock_mode, retention[0]) == ("COMPLIANCE", "GOVERNANCE")): raise AccessDeniedByLock
    return WEAK(self, bucket_name, key_name, version_id, retention)


BYPASS = S3Backend.delete_object               # moto lets every key bypass. The approved server key may not, so the tests remove that right
def no_bypass(self, bucket_name, key_name, version_id=None, bypass=False): return BYPASS(self, bucket_name, key_name, version_id, False)


class Base(unittest.TestCase):
    @classmethod
    def setUpClass(c):
        c.server = ThreadedMotoServer(ip_address="127.0.0.1", port=0, verbose=False); c.server.start(); h, p = c.server.get_host_and_port(); c.url = f"http://{h}:{p}"; c.s3 = boto3.client("s3", endpoint_url=c.url, region_name="us-east-1"); c.n = 0
    @classmethod
    def tearDownClass(c): c.server.stop()
    def setUp(self):
        p = mock.patch.object(S3Backend, "put_object_retention", enforce); p.start(); self.addCleanup(p.stop); p = mock.patch.object(S3Backend, "delete_object", no_bypass); p.start(); self.addCleanup(p.stop)
        self.tmp = tempfile.TemporaryDirectory(); self.t = pathlib.Path(self.tmp.name).resolve(); self.addCleanup(self.clean)
        r = subprocess.run(["age-keygen", "-o", str(self.t / "key.txt")], capture_output=True, text=True, check=True); (self.t / "pub.txt").write_text(r.stderr.split("Public key: ")[1].strip() + "\n")
        self.src = self.t / "run.AbC"; (self.src / "logs").mkdir(parents=True); f = {"result.txt": b"PASS\n", "logs/a.log": b"line\n" * 500, "logs/b.bin": os.urandom(200000)}
        for n, b in f.items(): (self.src / n).write_bytes(b)
        (self.src / "SHA256SUMS").write_text("".join(f"{sha(b)}  ./{n}\n" for n, b in f.items())); (self.src / "latest").symlink_to("logs"); os.chmod(self.src / "result.txt", 0o444)
        self.out = self.t / "out"; self.out.mkdir(); self.disk = self.t / "disk"; self.disk.mkdir(); self.receipt = self.out / "RUN-1.receipt.json"; self.enc = self.out / "RUN-1.age"
    def clean(self):
        for d, _, _ in os.walk(self.t): os.chmod(d, 0o755)
        self.tmp.cleanup()
    def go(self, *a, host=None, m=None):
        o = io.StringIO()
        with contextlib.redirect_stdout(o), (mock.patch.object(A, "host", lambda: host) if host else contextlib.nullcontext()): code = A.main([str(x) for x in a])
        return code, o.getvalue()
    def ok(self, *a, **k): c, o = self.go(*a, **k); self.assertEqual(c, 0, o); return o
    def no(self, why, *a, **k): c, o = self.go(*a, **k); self.assertEqual(c, 1, o); self.assertIn("REFUSED", o); self.assertIn(why, o); return o
    def pack(self, *x): return ("pack", self.src, "--id", "RUN-1", "--recipients", self.t / "pub.txt", "--out", self.out, *x)
    def bucket(self, lock=True, versions=True, mode="GOVERNANCE", days=365, check=True, **k):
        type(self).n += 1; b = f"bucket-{self.n}"; self.s3.create_bucket(Bucket=b, ObjectLockEnabledForBucket=lock)
        if versions and not lock: self.s3.put_bucket_versioning(Bucket=b, VersioningConfiguration={"Status": "Enabled"})
        f = self.t / f"{b}.json"; f.write_text(json.dumps({"provider": "stand-in", "endpoint": self.url, "region": "us-east-1", "bucket": b, "prefix": "evidence/", "mode": mode, "lock_days": days} | k)); self.b = b; (lock and check) and self.ok("check-store", "--store", f); return f
    def rec(self): return json.loads(self.receipt.read_text())
    def restore(self, to="back", file=None, **k): return ("restore", "--receipt", self.receipt, "--identity", self.t / "key.txt", "--file", file or self.disk / "RUN-1.age", "--to", self.t / to)
    def full(self): s = self.bucket(); self.ok(*self.pack()); self.go("send", "--receipt", self.receipt, "--store", s); self.go("keep", "--receipt", self.receipt, "--store", s, "--disk", self.disk, host="home"); return s


class Archive(Base):
    def test_whole_path(self):
        before = snap(self.src); s = self.full(); self.assertEqual(self.go("status", "--receipt", self.receipt)[0], 1); o = self.ok(*self.restore(), host="home"); self.assertIn("ARCHIVED on", o); self.assertIn("1 seals hold", o); self.assertEqual(before, snap(self.src))
        for n in ("result.txt", "logs/a.log", "logs/b.bin", "SHA256SUMS"): self.assertEqual((self.t / "back" / n).read_bytes(), (self.src / n).read_bytes())
        r = self.rec(); d = A.archived_on(r); self.assertIn((d + dt.timedelta(days=30)).strftime("until %Y-%m-%d"), self.ok("status", "--receipt", self.receipt)); self.assertEqual(len(self.s3.list_object_versions(Bucket=self.b, Prefix="evidence/RUN-1")["Versions"]), 1)
    def test_A1_missing_extra_changed(self):
        self.ok(*self.pack()); man = None
        with tarfile.open(fileobj=io.BytesIO(subprocess.run(["age", "-d", "-i", self.t / "key.txt", self.enc], capture_output=True, check=True).stdout), mode="r:gz") as t: es = [(m.name, t.extractfile(m).read()) for m in t]
        for name, edit in {"missing": lambda e: e[:-1], "not in the manifest": lambda e: e + [("extra", b"x")], "digest differs": lambda e: e[:1] + [(e[1][0], b"x" + e[1][1][1:])] + e[2:], "manifest differs": lambda e: [(e[0][0], e[0][1] + b" ")] + e[1:], "manifest is not first": lambda e: e[1:] + e[:1]}.items(): self.forge(edit(es)); self.no(name, *self.restore("x" + name.replace(" ", ""), file=self.enc), host="home")
        self.assertEqual(self.rec()["restores"], [])
        (self.src / "logs/a.log").write_bytes(b"changed"); self.enc.unlink(); self.receipt.unlink(); self.no("no seal holds", *self.pack()); self.assertFalse(self.enc.exists() or self.receipt.exists())
    def forge(self, entries, raw=()):
        b = io.BytesIO()
        with tarfile.open(fileobj=b, mode="w:gz") as t:
            for n, d in entries: i = tarfile.TarInfo(n); i.size = len(d); t.addfile(i, io.BytesIO(d))
            for i in raw: t.addfile(i)
        self.enc.write_bytes(subprocess.run(["age", "-R", self.t / "pub.txt"], input=b.getvalue(), capture_output=True, check=True).stdout); r = self.rec(); r["encrypted_sha256"], r["encrypted_bytes"] = sha(self.enc.read_bytes()), self.enc.stat().st_size; self.receipt.write_text(json.dumps(r))
    def test_seal_counted_from_above(self):
        d = self.src / "deep/er"; d.mkdir(parents=True); (d / "x").write_bytes(b"x"); (d / "SHA256SUMS").write_text(f"{sha(b'x')}  deep/er/x\n"); self.assertIn("2 seals hold", self.ok(*self.pack())); self.enc.unlink(); self.receipt.unlink(); (d / "x").write_bytes(b"y"); self.no("deep/er/SHA256SUMS", *self.pack()); self.no("seal does not hold", *self.pack("--seal", "deep/er/SHA256SUMS")); self.ok(*self.pack("--seal", "SHA256SUMS"))
    def test_A2_wrong_bytes_after_upload(self):
        s = self.bucket(); self.ok(*self.pack()); real = A.Store.read_back
        with mock.patch.object(A.Store, "read_back", lambda self, k, v, sink=None: ("0" * 64, real(self, k, v, sink)[1])): self.no("bytes differ", "send", "--receipt", self.receipt, "--store", s)
        self.assertEqual(self.rec()["copies"], [])
    def test_A3_restore_needs_the_right_key_and_place(self):
        self.full(); subprocess.run(["age-keygen", "-o", self.t / "other.txt"], capture_output=True, check=True); a = list(self.restore()); a[4] = self.t / "other.txt"; self.no("cannot be opened", *a, host="home"); (self.t / "full").mkdir(); (self.t / "full/x").touch(); self.no("empty folder", *self.restore("full"), host="home")
        h = self.rec()["host"]; self.no("not counted", *self.restore("same"), host=h); self.assertEqual(self.rec()["restores"], []); self.assertIn("a restore test", self.go("status", "--receipt", self.receipt)[1])
    def test_A4_one_place_counts_once(self):
        s = self.bucket(); self.ok(*self.pack()); self.no("machine that packed", "keep", "--receipt", self.receipt, "--file", self.enc, "--disk", self.disk); self.go("send", "--receipt", self.receipt, "--store", s); r = self.rec(); r["copies"] *= 2; r["restores"] = [{"date": A.stamp(A.now()), "from": "object", "host": "home", "files": r["files"], "seals": 1}]; self.assertEqual(A.missing(r), ["an independent disk copy"])
    def test_A5_private_data_stops(self):
        key = "-----BEGIN OPENSSH PRIVATE " + "KEY-----"; (self.src / "logs/note").write_text("x" * (2**20 - 9) + key); (self.src / ".env").write_text("A=1"); o = self.no("possible private data", *self.pack()); self.assertIn("logs/note: looks like a private key", o); self.assertIn(".env: file name", o); self.assertNotIn(key, o); self.assertFalse(self.enc.exists())
        code = o.split("--reviewed ")[1].split()[0]; (self.src / "logs/more").write_text("ghp_" + "a" * 36); self.no("possible private data", *self.pack("--reviewed", code)); (self.src / "logs/more").unlink(); self.ok(*self.pack("--reviewed", code))
    def test_A6_changed_while_packing(self):
        real = A.Hashing.read; a = self.src / "logs/a.log"
        def slow(s, n=-1):
            if s.f.name.endswith("b.bin"): (self.src / "logs/new").write_text("late")
            return real(s, n)
        with mock.patch.object(A.Hashing, "read", slow): self.no("changed while packing", *self.pack())
        (self.src / "logs/new").unlink(); size = a.stat().st_size; inv = A.inventory
        def then_edit(src):
            r = inv(src); a.write_bytes(b"z" * size); return r
        with mock.patch.object(A, "inventory", then_edit): self.no("changed while packing: logs/a.log", *self.pack())
        self.assertEqual(list(self.out.iterdir()), [])
    def test_A7_public_key_only(self):
        seen = []; real = subprocess.Popen
        with mock.patch.object(A.subprocess, "Popen", lambda c, **k: (seen.append(c), real(c, **k))[1]): self.ok(*self.pack())
        self.assertNotIn("-i", seen[0]); self.assertEqual({p.name for p in self.out.iterdir()}, {"RUN-1.age", "RUN-1.receipt.json"}); self.assertNotIn(b"line\nline", self.enc.read_bytes()); self.assertTrue(self.enc.read_bytes().startswith(b"age-encryption.org/v1")); self.assertEqual(stat.S_IMODE(self.receipt.stat().st_mode), 0o600)
        self.enc.unlink(); self.receipt.unlink(); (self.t / "pub.txt").write_text((self.t / "key.txt").read_text()); self.no("public keys only", *self.pack())
    def test_A8_weak_bucket(self):
        self.ok(*self.pack()); self.no("no versions", "send", "--receipt", self.receipt, "--store", self.bucket(lock=False, versions=False)); self.no("deletion lock could not be confirmed", "send", "--receipt", self.receipt, "--store", self.bucket(lock=False)); s = self.bucket(); real = A.Store.call
        def short(st, name, **k):
            r = real(st, name, **k)
            if name == "head_object": r["ObjectLockRetainUntilDate"] -= dt.timedelta(days=5)
            return r
        with mock.patch.object(A.Store, "call", short): self.no("less than asked", "send", "--receipt", self.receipt, "--store", s)
        self.assertEqual(self.rec()["copies"], []); bad = json.loads(s.read_text()); bad["secret"] = "x"; s.write_text(json.dumps(bad)); self.no("no keys", "check-store", "--store", s)
    def test_A9_store_refuses_deletion(self):
        o = self.ok("check-store", "--store", self.bucket(check=False)); self.assertIn("STORE_CHECK=GOOD", o); self.assertEqual(o.count("ok   "), 6)
        with mock.patch.object(S3Backend, "put_object_retention", WEAK): o = self.no("do not use", "check-store", "--store", self.bucket(check=False)); self.assertIn("WRONG shortening the lock", o)
        s = self.full(); c = self.rec()["copies"][0]
        with self.assertRaises(Exception) as e: self.s3.delete_object(Bucket=self.b, Key=c["key"], VersionId=c["version"])
        self.assertIn("AccessDenied", str(e.exception)); self.s3.delete_object(Bucket=self.b, Key=c["key"]); self.assertEqual(sha(self.s3.get_object(Bucket=self.b, Key=c["key"], VersionId=c["version"])["Body"].read()), c["sha256"])
        real = A.Store.call
        def broken(st, name, **k):
            if name == "delete_object": raise A_ERR({"Error": {"Code": "InternalError"}, "ResponseMetadata": {"HTTPStatusCode": 500}}, name)
            return real(st, name, **k)
        from botocore.exceptions import ClientError as A_ERR
        with mock.patch.object(A.Store, "call", broken): self.no("do not use", "check-store", "--store", self.bucket(check=False))      # a fault is not a refusal
    def test_A13_approved_lock_only(self):
        for k in (dict(mode="COMPLIANCE"), dict(days=364), dict(lock_days="365")): self.no("the approved lock is GOVERNANCE for at least 365 days", "check-store", "--store", self.bucket(check=False, **k))
        self.assertEqual(json.loads((HERE / "store.example.json").read_text())["mode"], "GOVERNANCE"); p = json.loads((HERE / "server-key-policy.example.json").read_text())["Statement"]; allow = {x for s in p if s["Effect"] == "Allow" for x in s["Action"]}; self.assertFalse({x for x in allow if "Delete" in x or "Bypass" in x or "*" in x}); self.assertIn("s3:BypassGovernanceRetention", [x for s in p if s["Effect"] == "Deny" for x in s["Action"]])
    def test_A14_send_needs_a_passed_check(self):
        s = self.bucket(check=False); self.ok(*self.pack()); go = ("send", "--receipt", self.receipt, "--store", s); self.no("check-store has not passed", *go); self.ok("check-store", "--store", s); rec = pathlib.Path(f"{s}.checked"); keep = rec.read_text()
        with mock.patch.dict(os.environ, AWS_ACCESS_KEY_ID="another"): self.no("check-store has not passed", *go)
        old = json.loads(keep); old["passed"] = A.stamp(A.now() - dt.timedelta(days=91)); rec.write_text(json.dumps(old)); self.no("check-store has not passed", *go); rec.write_text(keep); c = json.loads(s.read_text()); s.write_text(json.dumps(c | {"lock_days": 400})); self.no("check-store has not passed", *go); s.write_text(json.dumps(c))
        self.assertNotIn("Versions", self.s3.list_object_versions(Bucket=self.b, Prefix="evidence/RUN-1")); self.go(*go); self.assertEqual(len(self.rec()["copies"]), 1)
        with mock.patch.object(S3Backend, "put_object_retention", WEAK): self.no("do not use", "check-store", "--store", s)
        self.assertFalse(rec.exists())      # a failed check also withdraws the earlier one
    def test_A15_key_that_may_bypass(self):
        s = self.bucket(check=False); self.ok(*self.pack())
        with mock.patch.object(S3Backend, "delete_object", BYPASS): o = self.no("do not use", "check-store", "--store", s); self.assertIn("ok    deleting a locked version is refused", o); self.assertIn("WRONG deleting with a bypass", o); self.no("check-store has not passed", "send", "--receipt", self.receipt, "--store", s)
    def test_A10_no_overwrite(self):
        s = self.full(); n = len(self.s3.list_object_versions(Bucket=self.b)["Versions"]); self.no("exists already", "send", "--receipt", self.receipt, "--store", s); self.assertEqual(len(self.s3.list_object_versions(Bucket=self.b)["Versions"]), n); self.no("exists already", "keep", "--receipt", self.receipt, "--store", s, "--disk", self.disk, host="home"); self.no("exists already", *self.pack())
    def test_A11_unsafe_archive(self):
        self.ok(*self.pack()); raw = subprocess.run(["age", "-d", "-i", self.t / "key.txt", self.enc], capture_output=True, check=True).stdout
        with tarfile.open(fileobj=io.BytesIO(raw), mode="r:gz") as t: es = [(m.name, t.extractfile(m).read()) for m in t]
        def link(k, n="logs/l"): i = tarfile.TarInfo(n); i.type = k; i.linkname = "/etc/passwd"; return i
        for n, (e, r) in enumerate([(es + [("/abs", b"x")], ()), (es + [("../up", b"x")], ()), (es + [("a/../../up", b"x")], ()), (es + es[1:2], ()), (es, [link(tarfile.SYMTYPE)]), (es, [link(tarfile.LNKTYPE)]), (es, [link(tarfile.CHRTYPE)]), (es, [link(tarfile.FIFOTYPE)]), ([e for e in es if e[0] != "logs/a.log"], [link(tarfile.SYMTYPE, "logs/a.log")])]): self.forge(e, r); o = self.no("unsafe entry", *self.restore(f"u{n}", file=self.enc), host="home")
        self.assertIn("not an ordinary file", o); self.assertFalse((self.t / "up").exists())
    def test_A12_receipts(self):
        self.full(); self.ok(*self.restore(), host="home"); r = self.rec(); self.assertEqual(A.missing(r), [])
        def bad(f): x = json.loads(json.dumps(r)); f(x); return A.missing(x)
        cases = [lambda x: x["copies"].pop(0), lambda x: x["copies"].pop(1), lambda x: x["copies"][0].pop("locked_until"), lambda x: x["copies"][0].update(locked_until="2020-01-01T00:00:00Z"), lambda x: x["restores"].clear(), lambda x: x["copies"][1].update(sha256="0" * 64), lambda x: x["copies"][1].update(host=x["host"]), lambda x: x["restores"][0].update(files=1), lambda x: x["restores"][0].update(host=x["host"]), lambda x: x.update(encrypted_sha256="0" * 64), lambda x: x.pop("host")]
        for i, f in enumerate(cases): self.assertTrue(bad(f), i)
        o = self.ok("public", "--receipt", self.receipt); self.assertIn('"state": "ARCHIVED"', o); [self.assertNotIn(x, o) for x in (str(self.t), self.b, self.url, "stand-in", "home", r["host"], "version")]
    def test_never_deletes(self):
        text = (HERE / "archive.py").read_text(); self.assertEqual(text.count(".unlink("), 3); self.assertEqual(text.count("part.unlink(missing_ok=True)"), 2); self.assertEqual(text.count("s.record.unlink(missing_ok=True)"), 1); [self.assertNotIn(x, text) for x in ("rmtree", "os.remove", "rmdir", "delete_objects", "delete_bucket")]
        for f in ("protect.py", "preflight.py"): [self.assertNotIn(x, (HERE / f).read_text()) for x in ("rmtree", "os.remove", "rmdir", "unlink", "prune")]


class Protect(Base):
    def setUp(self):
        super().setUp(); r = self.t / "old-run.XyZ/oxi-build"; r.mkdir(parents=True); self.exe = r / "oxilean-verify"; self.exe.write_bytes(b"accepted"); os.chmod(self.exe, 0o755); (r / "build-provenance.json").write_text("{}"); self.known = self.t / "known.json"; self.known.write_text(json.dumps({"executables": {sha(b"accepted"): "accepted one"}}))
    def run_it(self, *a): p = subprocess.run([sys.executable, "-I", str(HERE / "protect.py"), "--known", str(self.known), *map(str, a)], capture_output=True, text=True); return p.returncode, p.stdout + p.stderr
    def copy(self, to="safe", **k):
        o = self.run_it("measure", self.t / "old-run.XyZ", "--to", self.t / to)[1]; return self.run_it("copy", self.t / "old-run.XyZ", "--to", self.t / to, "--measured", o.split("CODE=")[1].split()[0])
    def test_B1_missing(self):
        self.known.write_text(json.dumps({"executables": {sha(b"accepted"): "one", "0" * 64: "two"}})); c, o = self.copy(); self.assertEqual(c, 3, o); self.assertIn("MISSING", o); self.assertIn("BACKENDS=INCOMPLETE", o); self.exe.write_bytes(b"altered!"); c, o = self.copy("safe2"); self.assertEqual(c, 3); self.assertIn("0 of 2", o)
    def test_B2_copy(self):
        a = snap(self.t / "old-run.XyZ"); c, o = self.copy(); self.assertEqual(c, 0, o); self.assertEqual(a, snap(self.t / "old-run.XyZ")); d = next((self.t / "safe").glob("oxilean-verify-*")); self.assertEqual((d / "oxilean-verify").read_bytes(), b"accepted"); self.assertTrue((d / "build-provenance.json").exists()); self.assertFalse(any(p.stat().st_mode & 0o222 for p in d.iterdir())); self.assertEqual(self.run_it("check", self.t / "safe")[0], 0)
        self.assertIn("1 seals hold", self.ok("pack", self.t / "safe", "--id", "BACKENDS", "--recipients", self.t / "pub.txt", "--out", self.out)); (self.exe.parent / "build-provenance.json").unlink(); c, o = self.copy("safe2"); self.assertEqual(c, 3); self.assertIn("no provenance record", o)
    def test_B3_altered_later(self):
        self.copy(); d = next((self.t / "safe").glob("oxilean-verify-*")); os.chmod(d, 0o755); f = d / "oxilean-verify"; os.chmod(f, 0o755); self.assertIn("writable", self.run_it("check", self.t / "safe")[1]); f.write_bytes(b"other"); os.chmod(f, 0o555); c, o = self.run_it("check", self.t / "safe"); self.assertEqual(c, 1); self.assertIn("oxilean-verify: changed", o)
        f.unlink(); f.write_bytes(b"accepted"); os.chmod(f, 0o555); self.assertEqual(self.run_it("check", self.t / "safe")[0], 0); (d / "build-provenance.json").unlink(); self.assertEqual(self.run_it("check", self.t / "safe")[0], 1)
    def test_B4_unknown(self):
        x = self.t / "old-run.XyZ/nanoda_bin"; x.write_bytes(b"?"); os.chmod(x, 0o755); c, o = self.copy(); self.assertIn("for review", o); self.assertIn("1 of 1", o); self.assertFalse(list((self.t / "safe").glob("nanoda*")))
    def test_B5_measure_first(self):
        for extra in ((), ("--measured", "0" * 16)): c, o = self.run_it("copy", self.t / "old-run.XyZ", "--to", self.t / "safe", *extra); self.assertEqual(c, 1); self.assertIn("measure first", o)
        code = self.run_it("measure", self.t / "old-run.XyZ", "--to", self.t / "safe")[1].split("CODE=")[1].split()[0]; (self.exe.parent / "build-provenance.json").write_text("{ }"); c, o = self.run_it("copy", self.t / "old-run.XyZ", "--to", self.t / "safe", "--measured", code); self.assertEqual(c, 1); self.assertFalse((self.t / "safe").exists())
    def test_B6_measurement(self):
        big = os.urandom(3_000_001); self.exe.write_bytes(big); os.chmod(self.exe, 0o755); self.known.write_text(json.dumps({"executables": {sha(big): "big one"}})); a = snap(self.t); c, o = self.run_it("measure", self.t / "old-run.XyZ", "--to", self.t / "safe"); self.assertEqual(c, 0, o); self.assertEqual(a, snap(self.t)); said = float(o.split("ADDED_MB=")[1].split()[0])
        self.assertEqual(self.copy()[0], 0); real = sum(os.lstat(p).st_blocks * 512 for p in [self.t / "safe", *(self.t / "safe").rglob("*")]) / 1e6; self.assertLessEqual(real, said); self.assertGreater(real, said - 0.1)
    def test_B7_keeps_ten_gb(self):
        m = module("protect"); a = mock.Mock(roots=[self.t / "old-run.XyZ"], to=str(self.t / "safe")); known = json.loads(self.known.read_text())["executables"]; o = io.StringIO()
        with contextlib.redirect_stdout(o): _, added, _, a.measured = m.plan(a, known)
        for free, want in ((m.KEEP + added - 1, 1), (m.KEEP + added, 0)):
            with contextlib.redirect_stdout(o), mock.patch.object(m, "space", lambda p: (os.statvfs(self.t).f_frsize, free)): self.assertEqual(m.copy(a, known), want, o.getvalue())
            self.assertEqual((self.t / "safe").exists(), want == 0)
        self.assertEqual(m.KEEP, 10**10)
    def test_B8_originals(self):
        self.copy(); self.exe.write_bytes(b"new bytes"); c, o = self.run_it("check", self.t / "safe"); self.assertEqual(c, 1); self.assertIn(f"original changed or missing: {self.exe}", o); self.exe.unlink(); self.assertEqual(self.run_it("check", self.t / "safe")[0], 1); self.assertEqual(self.run_it("check", self.t / "safe", "--restored")[0], 0)


class Preflight(Base):
    C = "c" * 40
    def setUp(self):
        super().setUp(); self.today = dt.date.today(); self.res = self.t / "res.json"; self.budget = {"id": "T1", "procedure": "X", "commit": self.C, "ceiling_gb": 2, "floor_gb": 5, "expires": str(self.today + dt.timedelta(days=9)), "approved_by": "Dan Hawkley", "approved_on": str(self.today)}
    def conf(self, peak=3, budgets=(), docker=False, reserve=20): self.res.write_text(json.dumps({"reserve_gb": reserve, "lowest_floor_gb": 4, "procedures": {"X": {"commit": self.C, "peak_gb": peak, "docker": docker, "basis": ""}}, "budgets": list(budgets)}))
    def go2(self, *a, free=None, cmd=(), do="check", commit=None, paths=None):
        o = io.StringIO(); usage = lambda p: shutil._ntuple_diskusage(200 * 10**9, 0, int((free(p) if callable(free) else free) * 10**9)); argv = ["preflight.py", do, "X", "--commit", commit or self.C, "--resources", str(self.res)] + [x for p in (paths or [self.t]) for x in ("--path", str(p))] + (["--", *cmd] if cmd else [])
        with contextlib.redirect_stdout(o), mock.patch.object(PF, "STATE", self.t / "state"), mock.patch.object(PF.shutil, "disk_usage", usage), mock.patch.object(sys, "argv", argv), mock.patch.dict(os.environ, RLT_OPS_POLL="0.05"): c = PF.main()
        return c, o.getvalue()
    def test_P1_one_byte_short(self): self.conf(); self.assertEqual(self.go2(free=23)[0], 0); c, o = self.go2(free=23 - 1e-9); self.assertEqual(c, 75); self.assertIn("BLOCKED", o); c, o = self.go2(free=22, do="run", cmd=["touch", str(self.t / "ran")]); self.assertEqual(c, 75); self.assertFalse((self.t / "ran").exists())
    def test_P2_every_disk(self):
        self.conf(); (self.t / "b").mkdir(); real = os.stat
        def st(p, *a, **k):
            r = real(p, *a, **k)
            return mock.Mock(st_dev=99, wraps=r) if str(p) == str(self.t / "b") else r
        with mock.patch.object(PF.os, "stat", st), mock.patch.object(PF, "exists", lambda p: pathlib.Path(p)): c, o = self.go2(free=lambda p: 5 if str(p).endswith("/b") else 90, paths=[self.t, self.t / "b"])
        self.assertEqual(c, 75); self.assertIn(f"BLOCKED: {self.t / 'b'}", o); self.assertNotIn(f"BLOCKED: {self.t}:", o)
        self.conf(docker=True)
        with mock.patch.object(PF.shutil, "which", lambda n: None): self.assertIn("Docker is needed", self.go2(free=90)[1])
    def test_P3_no_entry(self): self.conf(); d = json.loads(self.res.read_text()); d["procedures"] = {}; self.res.write_text(json.dumps(d)); c, o = self.go2(free=90); self.assertEqual(c, 75); self.assertIn("no resource entry", o)
    def test_P4_no_verdict_words(self):
        self.conf(); import re; o = "".join(self.go2(free=f)[1] for f in (90, 1)) + self.go2(free=90, do="run", cmd=["true"])[1]; self.assertIsNone(re.search(r"\b(PASS|FAIL|VERIFIED|ACCEPTED)\b", o)); self.assertIn("NOT_RUN", o)
        for want in (0, 7): self.assertEqual(self.go2(free=90, do="run", cmd=["sh", "-c", f"exit {want}"])[0], want)
    def test_P5_stopped_when_low(self):
        self.conf(); log = self.t / "log"; calls = [0]
        def free(p): calls[0] += 1; return 90 if calls[0] < 12 else 19
        c, o = self.go2(free=free, do="run", cmd=["sh", "-c", f"echo begun > {log}; sleep 30 & sleep 30; echo finished >> {log}"]); self.assertEqual(c, 74); self.assertIn("INCOMPLETE", o); self.assertIn("fell below 20 GB", o); self.assertEqual(log.read_text(), "begun\n"); calls[0] = 0
        c, o = self.go2(free=lambda p: (calls.__setitem__(0, calls[0] + 1), 90 if calls[0] < 12 else 80)[1], do="run", cmd=["sleep", "30"]); self.assertEqual(c, 74); self.assertIn("more than 3 GB used", o)
    def test_P6_budget_rules(self):
        y = str(self.today - dt.timedelta(days=1)); bad = [dict(approved_by=None), dict(approved_on=None), dict(approved_by="Claude"), dict(approved_on=y, expires=y), dict(approved_on=str(self.today + dt.timedelta(days=1))), dict(commit="d" * 40), dict(procedure="Y"), dict(ceiling_gb=1)]
        for b in bad: self.conf(budgets=[self.budget | dict(ceiling_gb=3) | b]); self.assertEqual(self.go2(free=12)[0], 75, b)
        self.conf(budgets=[self.budget | dict(ceiling_gb=3)]); self.assertEqual(self.go2(free=12)[0], 0); self.assertEqual(self.go2(free=12, commit="d" * 40)[0], 75); self.assertEqual(self.go2(free=12, do="run", cmd=["true"])[0], 0); c, o = self.go2(free=12); self.assertEqual(c, 75); self.assertIn("used already", o)
    def test_P7_floor(self):
        self.conf(budgets=[self.budget | dict(ceiling_gb=3)]); self.assertEqual(self.go2(free=8)[0], 0); self.assertEqual(self.go2(free=7.9)[0], 75); self.conf(budgets=[self.budget | dict(ceiling_gb=3, floor_gb=1)]); c, o = self.go2(free=12); self.assertEqual(c, 75); self.assertIn("floor below", o)
    def test_P8_unmeasured(self): self.conf(peak=None); c, o = self.go2(free=190); self.assertEqual(c, 75); self.assertIn("never measured", o); self.conf(peak=None, budgets=[self.budget]); self.assertEqual(self.go2(free=8)[0], 0)
    def test_P9_one_at_a_time(self):
        self.conf(); (self.t / "state").mkdir(); import fcntl
        with open(self.t / "state/heavy.lock", "w") as f: fcntl.flock(f, fcntl.LOCK_EX); c, o = self.go2(free=90, do="run", cmd=["touch", str(self.t / "ran")]); self.assertEqual(c, 75); self.assertIn("another heavy job", o); self.assertFalse((self.t / "ran").exists())
    def shipped(self, name, free, change=None):
        d = json.loads((HERE / "resources.json").read_text()); change and change(d); d["procedures"][name]["docker"] = False; self.res.write_text(json.dumps(d)); a = mock.Mock(procedure=name, commit=d["procedures"][name]["commit"], path=[str(self.t)])
        class Day(dt.date):
            @classmethod
            def today(c): return c(2027, 1, 31)
        with mock.patch.object(PF, "STATE", self.t / "state"), mock.patch.object(PF.shutil, "disk_usage", lambda p: shutil._ntuple_diskusage(0, 0, int(free * 10**9))), mock.patch.object(PF.dt, "date", Day): return PF.look(a, d)[0]
    def test_P10_leanqec(self):
        def own(d): d["budgets"].append({"id": "TB-X", "procedure": "LEANQEC-001B", "commit": d["procedures"]["LEANQEC-001B"]["commit"], "ceiling_gb": 15, "floor_gb": 10, "expires": "2027-01-31", "approved_by": "Dan Hawkley", "approved_on": "2027-01-02"})
        self.assertTrue(self.shipped("LEANQEC-001B", 24.9)); self.assertIn("needs its own approved budget", " ".join(self.shipped("LEANQEC-001B", 150))); self.assertIn("waits for 25 GB", " ".join(self.shipped("LEANQEC-001B", 24.9, own))); self.assertEqual(self.shipped("LEANQEC-001B", 25, own), [])
    def test_P11_approved_budgets(self):
        d = json.loads((HERE / "resources.json").read_text()); self.assertEqual((d["reserve_gb"], d["lowest_floor_gb"]), (20, 10)); self.assertEqual({b["id"]: (b["procedure"], b["ceiling_gb"], b["floor_gb"]) for b in d["budgets"] if b["approved_by"]}, {"TB-01": ("OXI-001-O3", 5, 10), "TB-02": ("OXI-001-F1", 2, 10), "TB-03": ("STUDIO-002", 4, 10), "TB-04": ("VELVET-001A", 5, 10)})
        for b in d["budgets"]:
            if not b["approved_by"]: continue
            need = b["ceiling_gb"] + 10; self.assertEqual(self.shipped(b["procedure"], need), []); self.assertTrue(self.shipped(b["procedure"], need - 0.1)); self.assertIn("floor below 10 GB", " ".join(self.shipped(b["procedure"], 17, lambda x: [y.update(floor_gb=9.9) for y in x["budgets"]])))


if __name__ == "__main__": unittest.main(warnings="ignore")
