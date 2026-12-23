#!/usr/bin/env python3
"""Tests for partc.py, named after the part C controls. Needs the packages in ../rlt-ops-001/requirements.txt and two folders
with the official Linux binaries: AGE_OLD (1.0.0) and AGE_NEW (1.4.0, with age-plugin-pq), and AGE_TGZ, the 1.4.0 download.
The object store is the stand-in from part A."""
import contextlib, importlib.util, io, json, os, pathlib, shutil, subprocess, sys, tarfile, tempfile, unittest
from unittest import mock
sys.dont_write_bytecode = True; HERE = pathlib.Path(__file__).resolve().parent; OLD, NEW = os.environ["AGE_OLD"], os.environ["AGE_NEW"]; os.environ["PATH"] = NEW + os.pathsep + os.environ["PATH"]
def module(n, f): s = importlib.util.spec_from_file_location(n, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
P = module("partc", os.environ.get("PARTC", HERE / "partc.py")); P.ARCHIVE = HERE.parent / "rlt-ops-001/archive.py"; T = module("test_ops_a", HERE.parent / "rlt-ops-001/test_ops.py"); A = T.A; sha = T.sha


def tgz(path, files):
    with tarfile.open(path, "w:gz") as t:
        for n, b in files.items(): i = tarfile.TarInfo(n); i.size = len(b); t.addfile(i, io.BytesIO(b))


class PartC(T.Base):
    def setUp(self):
        super().setUp(); self.keys("key.txt", "pub.txt"); P.AGE_DIR = self.t / "opt/age-1.4.0"; self.paper = {}
        run = self.t / "home/runs"; run.mkdir(parents=True)
        for i, n in enumerate(P.PAPER7): b = os.urandom(50000); f = run / f"evidence{i}.tar.gz"; tgz(f, {"run/a.bin": b, "run/SHA256SUMS": f"{sha(b)}  a.bin\n".encode()}); self.paper[n] = sha(f.read_bytes())
        p = mock.patch.dict(P.PAPER7, self.paper); p.start(); self.addCleanup(p.stop); self.home = self.t / "home"
        self.shm = tempfile.TemporaryDirectory(dir="/dev/shm"); self.addCleanup(self.shm.cleanup)
    def keys(self, k, p, pq=True):
        (self.t / k).unlink(missing_ok=True); g = f"{NEW if pq else OLD}/age-keygen"; subprocess.run([g, "-o", self.t / k], check=True, capture_output=True)          # 1.4.0 makes post-quantum keys by default
        (self.t / p).write_bytes(subprocess.run([g, "-y", self.t / k], check=True, capture_output=True).stdout)
    def c(self, *a, code=0, say=""):
        o = io.StringIO(); r = subprocess.run
        def shown(cmd, **k):          # the accepted tool prints to the real screen; catch it here
            if len(cmd) > 2 and cmd[2] == str(P.ARCHIVE): x = r(cmd, capture_output=True, text=True, **k); o.write(x.stdout + x.stderr); return x
            return r(cmd, **k)
        with contextlib.redirect_stdout(o), mock.patch.object(P.subprocess, "run", shown): got = P.main([str(x) for x in a])
        self.assertEqual(got, code, o.getvalue()); self.assertIn(say, o.getvalue()); self.assertNotRegex(o.getvalue(), "AGE-SECRET-KEY-(PQ-)?1"); return o.getvalue()
    def pk(self, *x, src=None): return ("pack", src or self.src, "--id", "RUN-1", "--public", self.t / "pub.txt", "--out", self.out, *x)
    def none(self): self.assertEqual(list(self.out.iterdir()), [])
    def mac(self, **k): d = {"identity": self.t / "key.txt", "public": self.t / "pub.txt", "disk": "/dev/shm"} | k; return ("mac", *[y for a, b in d.items() for y in (f"--{a}", b)])
    def old(self, extra=""): return mock.patch.dict(os.environ, PATH=OLD + os.pathsep + extra + os.pathsep + "/usr/bin:/bin")

    def test_C1_old_age_refused(self):
        with self.old(): self.assertIn("v1.0.0", subprocess.run(["age", "--version"], capture_output=True, text=True).stdout); self.c(*self.pk(), code=1, say="cannot use post-quantum keys"); self.c("server", "--public", self.t / "pub.txt", code=1); self.no("", *self.pack())          # the part A tool refuses as well
        self.none()
    def test_C2_plugin_route(self):
        d = self.t / "plug"; d.mkdir(); shutil.copy(f"{NEW}/age-plugin-pq", d)
        with self.old(str(d)): self.assertTrue(shutil.which("age-plugin-pq")); r = subprocess.run(["age", "-R", self.t / "pub.txt"], input=b"x", capture_output=True); self.assertNotEqual(r.returncode, 0); self.assertIn(b"malformed recipient", r.stderr)
    def test_C3_install(self):
        good = pathlib.Path(os.environ["AGE_TGZ"]); bad = self.t / "bad.tgz"; bad.write_bytes(good.read_bytes() + b"x")
        with self.old():
            self.c("install-age", "--file", bad, code=1, say="nothing was installed"); self.assertFalse(P.AGE_DIR.exists()); self.assertEqual(list(P.AGE_DIR.parent.iterdir()), [])
            self.c("install-age", "--file", good, say="AGE_INSTALLED=GOOD"); self.c("install-age", "--file", good, say="exists already"); self.assertIn("v1.0.0", subprocess.run(["age", "--version"], capture_output=True, text=True).stdout)
            self.c("server", "--public", self.t / "pub.txt", say="SERVER_READY=GOOD"); self.c(*self.pk(), say="PACKED_PQ=GOOD")
    def test_C4_header_and_restore(self):
        self.c(*self.pk(), say="PACKED_PQ=GOOD"); self.c("header", self.enc, say="HEADER=GOOD"); j = json.loads(subprocess.run([f"{NEW}/age-inspect", "--json", self.enc], capture_output=True, check=True).stdout); self.assertEqual((j["postquantum"], j["stanza_types"]), ("yes", ["mlkem768x25519"]))
        self.go(*self.restore(file=self.enc), host="home")          # reads and compares every digest
        for n in ("result.txt", "logs/a.log", "logs/b.bin"): self.assertEqual((self.t / "back" / n).read_bytes(), (self.src / n).read_bytes())
        self.keys("k2.txt", "p2.txt"); one = (self.t / "pub.txt").read_text(); (self.t / "pub.txt").write_text(one + (self.t / "p2.txt").read_text()); self.enc.unlink(); self.receipt.unlink(); self.c(*self.pk()); self.c("header", self.enc, say="2 post-quantum")
        self.keys("kc.txt", "pc.txt", pq=False); f = self.t / "classic.age"; subprocess.run([f"{NEW}/age", "-R", self.t / "pc.txt", "-o", f], input=b"x", check=True, capture_output=True); self.c("header", f, code=1, say="X25519")
    def test_C5_only_pq_public_keys(self):
        self.keys("kc.txt", "pc.txt", pq=False); pq, cl = (self.t / "pub.txt").read_text(), (self.t / "pc.txt").read_text()
        for t, why in ((cl, "must be post-quantum"), (pq + cl, "must be post-quantum"), (pq + "ssh-ed25519 AAAA x\n", "must be post-quantum"), ("# nothing\n", "no public key"), ((self.t / "key.txt").read_text(), "holds a PRIVATE key"), (pq + (self.t / "kc.txt").read_text(), "holds a PRIVATE key")): (self.t / "pub.txt").write_text(t); self.c(*self.pk(), code=1, say=why); self.none()
    def test_C6_other_key(self):
        self.c(*self.pk()); self.keys("other.txt", "op.txt"); a = list(self.restore(file=self.enc)); a[4] = self.t / "other.txt"; self.no("cannot be opened", *a, host="home"); self.assertEqual(self.rec()["restores"], [])
    def test_C7_private_key_in_evidence(self):
        self.keys("kc.txt", "pc.txt", pq=False)
        for k in ("key.txt", "kc.txt"):
            b = (self.t / k).read_bytes().splitlines()[-1]; f = self.src / "logs/n"; f.write_bytes(b" " * (2**20 - 30) + b); self.c(*self.pk(), code=1, say="PRIVATE KEY in logs/n"); f.unlink(); z = self.src / "in.tar.gz"; tgz(z, {"a": b"x", "deep/k": b}); self.c(*self.pk(), code=1, say="PRIVATE KEY in in.tar.gz > deep/k"); z.unlink(); self.none()
        (self.src / "logs/n").write_bytes((self.t / "key.txt").read_bytes()); self.ok(*self.pack())          # why this check exists: the part A tool does not know the new prefix
    def test_C8_accepted_tool_only(self):
        f = self.t / "archive.py"; f.write_bytes(P.ARCHIVE.read_bytes() + b"\n")
        with mock.patch.object(P, "ARCHIVE", f): [self.c(*a, code=1, say="differs from the version accepted") for a in (self.pk(), ("server", "--public", self.t / "pub.txt"), self.mac(), ("inside", self.t))]
        self.none()
    def test_C9_ten_gb(self):
        need = 10 * 10**9 + 2**30 + sum(f.stat().st_size for f in self.src.rglob("*") if f.is_file() and not f.is_symlink()); real = shutil.disk_usage; u = lambda n: mock.patch.object(P.shutil, "disk_usage", lambda p: real(p)._replace(free=n))
        with u(need - 1): self.c(*self.pk(), code=1, say="must be free")
        self.none()
        with u(need): self.c(*self.pk())
    def test_C10_collect(self):
        before = {p: p.read_bytes() for p in self.home.rglob("*") if p.is_file()}; to = self.t / "in/bh"; self.c("collect", "--root", self.home, "--to", to, say="COLLECTED=3"); self.assertEqual({f.name: sha(f.read_bytes()) for f in to.glob("*.gz")}, self.paper); self.c("collect", "--root", self.home, "--to", to, code=1, say="exists already")
        self.assertEqual(before, {p: p.read_bytes() for p in self.home.rglob("*") if p.is_file()}); a = self.home / "runs/evidence0.tar.gz"; b = a.read_bytes(); a.unlink(); self.c("collect", "--root", self.home, "--to", self.t / "in/b", code=1, say="2 of 3"); a.write_bytes(b + b"x"); self.c("collect", "--root", self.home, "--to", self.t / "in/b", code=1, say="MISSING bh-001a"); self.assertFalse((self.t / "in/b").exists())
        a.write_bytes(b)
        with mock.patch.object(P.os, "link", side_effect=OSError): self.c("collect", "--root", self.home, "--to", self.t / "in/c", say="COLLECTED=3")
    def test_C11_mac(self):
        self.c(*self.mac(), say="MAC_READY=GOOD"); self.keys("other.txt", "op.txt"); self.c(*self.mac(identity=self.t / "other.txt"), code=1, say="not a pair"); self.c(*self.mac(disk=self.disk), code=1, say="not a mounted"); k = pathlib.Path(self.shm.name, "k"); shutil.copy(self.t / "key.txt", k); self.c(*self.mac(identity=k), code=1, say="on the archive disk")
        os.chmod(self.t / "key.txt", 0o644); self.c(*self.mac(), code=1, say="chmod 600"); os.chmod(self.t / "key.txt", 0o600); real = shutil.disk_usage
        with mock.patch.object(P.shutil, "disk_usage", lambda p: real(p)._replace(free=2**30)): self.c(*self.mac(), code=1, say="not enough space")
        self.c(*self.pk()); self.c(*self.mac(file=self.enc), say="post-quantum keys only")
    def test_C12_inside(self):
        d = self.t / "r"; d.mkdir(); tgz(d / "a.tar.gz", {"./run/x": b"x", "./run/SHA256SUMS": f"{sha(b'x')}  x\n".encode()}); self.c("inside", d, say="INSIDE=PASS"); tgz(d / "b.tar.gz", {"y": b"y"}); self.c("inside", d, code=3, say="NO_SEAL"); tgz(d / "c.tar.gz", {"run/x": b"y", "run/SHA256SUMS": f"{sha(b'x')}  x\n".encode()}); o = self.c("inside", d, code=1, say="INSIDE=DIFFERENT"); self.assertIn("does not hold: run/SHA256SUMS", o)
        (d / "a.tar.gz").write_bytes((d / "a.tar.gz").read_bytes()[:60]); self.c("inside", d, code=1, say="WRONG a.tar.gz")
    def test_C13_whole_path(self):
        store = self.bucket(); bh = self.t / "in/bh"; self.c("collect", "--root", self.home, "--to", bh); self.c(*self.pk(src=bh), say="PACKED_PQ=GOOD"); m = self.t / "mac"; m.mkdir(); [shutil.copy(f, m) for f in (self.enc, self.receipt)]; r = m / self.receipt.name
        self.assertIn("NOT ARCHIVED", self.ok("keep", "--receipt", r, "--file", m / self.enc.name, "--disk", self.disk, host="mac")); o = self.ok("restore", "--receipt", r, "--identity", self.t / "key.txt", "--file", self.disk / "RUN-1.age", "--to", self.t / "back", host="mac"); self.assertIn("NOT ARCHIVED. Missing: an object copy with a deletion lock in force\n", o); self.c("inside", self.t / "back", say="INSIDE=PASS")
        final = self.t / "final.receipt.json"; shutil.copy(r, final); self.assertIn("ARCHIVED on", self.ok("send", "--receipt", final, "--file", self.enc, "--store", store)); self.ok("status", "--receipt", final); self.assertIn('"state": "ARCHIVED"', self.ok("public", "--receipt", final))


if __name__ == "__main__":
    unittest.main()
