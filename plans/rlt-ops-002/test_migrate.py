#!/usr/bin/env python3
"""Tests for migrate.py, named after the controls. Run as an ordinary user, on Linux; the server and the Mac are two folders here,
joined by a stand-in for ssh. Needs age 1.3 or later, git, and the packages in ../rlt-ops-001/requirements.txt."""
import ast, contextlib, gzip, importlib.util, io, json, os, pathlib, re, shutil, socket, stat, subprocess, sys, tarfile, unittest
from unittest import mock
sys.dont_write_bytecode = True; HERE = pathlib.Path(__file__).resolve().parent; SRC = pathlib.Path(os.environ.get("MIGRATE", HERE / "migrate.py"))
def module(n, f): s = importlib.util.spec_from_file_location(n, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
T = module("test_ops_a", HERE.parent / "rlt-ops-001/test_ops.py"); M = module("migrate", SRC); sha = T.sha
def snap(r): return {str(p): (lambda s: (s.st_mode, s.st_size, s.st_mtime_ns, s.st_ctime_ns, s.st_ino, s.st_nlink))(p.lstat()) for p in [r, *r.rglob("*")]}
def used(r): return sum({s.st_ino: s.st_blocks * 512 for s in (p.lstat() for p in [r, *r.rglob("*")])}.values())


class W(T.Base):
    def setUp(self):
        super().setUp(); self.h = self.t / "server"; self.mac = self.t / "mac"; self.ssd = self.t / "ssd"; self.img = self.t / "img"; self.svc = self.t / "svc"; [d.mkdir() for d in (self.h, self.mac, self.ssd, self.img, self.svc, self.t / "bin")]; (self.h / "ops-002").mkdir(); shutil.copy(self.t / "pub.txt", self.h / "rlt-archive-public.txt")
        real = HERE; self.ops = self.t / "ops"; self.ops.write_text("")
        (self.t / "bin/ssh").write_text(f'#!/bin/bash\n[ "$1" = -o ] && [ "$5" = -- ] || exit 9\nc="$7"; c="${{c/\\~\\/ops-venv\\/bin\\/python/{re.escape(sys.executable).replace("/", chr(92) + "/")}}}"; c="${{c/#python3/{re.escape(sys.executable).replace("/", chr(92) + "/")}}}"; c="${{c/\\~\\/rlt-ops-002\\/plans\\/rlt-ops-002\\/migrate.py/{str(real).replace("/", chr(92) + "/")}\\/test_server.py}}"\ncd "{self.h}"; export HOME="{self.h}"; echo x >> "{self.t}/calls"\nif [ -n "$T_CUT" ] && [[ "$c" == *stream* ]]; then eval "$c" | head -c "$T_CUT"; exit 255; fi\nif [ -n "$T_BEND" ] && [[ "$c" == *store-in* ]]; then eval "$T_BEND" | eval "$c"; exit $?; fi\neval "$c"; r=$?; [ -n "$T_FAIL" ] && [[ "$c" == *stream* ]] && exit 255; exit $r\n'); (self.t / "bin/ssh").chmod(0o755)
        (self.t / "bin/docker").write_text("#!/bin/sh\nexit 0\n"); (self.t / "bin/docker").chmod(0o755); cred = self.t / "cred"; cred.write_text("[default]\naws_access_key_id = test\naws_secret_access_key = test\n")
        e = {"PATH": f"{self.t}/bin:" + os.environ["PATH"], "HOME": str(self.mac), "T_SVC": str(self.svc), "T_OPS": str(self.ops), "T_URL": self.url, "AWS_SHARED_CREDENTIALS_FILE": str(cred), "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_NOSYSTEM": "1", **{f"GIT_{a}_{b}": "t@example.com" for a in ("AUTHOR", "COMMITTER") for b in ("NAME", "EMAIL")}}
        for p in (mock.patch.dict(os.environ, e), mock.patch.object(M.A, "host", lambda: "mac")): p.start(); self.addCleanup(p.stop)
        self.ws = self.work("done-run"); self.small = self.work("small-run", n=2)
    def g(self, d, *a): return subprocess.run(["git", "-C", str(d), *a], check=True, capture_output=True, text=True).stdout.strip()
    def put(self, p, b=b"x", mode=0o644): p = pathlib.Path(p); p.parent.mkdir(parents=True, exist_ok=True); p.write_bytes(b); p.chmod(mode); return p
    def work(self, name, n=30):
        d = self.h / name; [self.put(d / f, os.urandom(300)) for f in ("Cargo.toml", "Cargo.lock", "src/main.rs", "src/b.rs")]; self.put(d / ".gitignore", b"target/\nvenv/\n"); self.g(self.h, "init", "-q", name); self.g(d, "add", "."); self.g(d, "commit", "-qm", "1"); self.put(d / "target/.rustc_info.json"); [self.put(d / f"target/release/deps/l{i}.rlib", os.urandom(40000)) for i in range(n)]; self.put(d / "target/release/tool", os.urandom(5000), 0o755); self.put(d / "venv/pyvenv.cfg"); self.put(d / "venv/lib/report.py", b"r" * 9000); return d
    def srv(self, *a, code=0, say="", **env):
        r = subprocess.run([sys.executable, str(HERE / "test_server.py"), *map(str, a)], capture_output=True, text=True, env={**os.environ, "HOME": str(self.h), **env}); self.assertEqual(r.returncode, code, r.stdout[-500:] + r.stderr[-2500:]); self.assertIn(say, r.stdout + r.stderr); self.err = r.stderr; return r.stdout
    def inv(self, *a, **env): t = self.srv("inventory", *a, **env); (self.h / "ops-002/inventory.json").write_text(t); i = json.loads(t); self.u = {u["name"]: u for u in i["units"]}; return i
    def m(self, *a, code=0, say=""):
        o, e = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(o), contextlib.redirect_stderr(e): c = M.main([str(x) for x in a])
        o = o.getvalue() + e.getvalue(); self.assertEqual(c, code, o); self.assertIn(say, o); return o
    def pull(self, *n, code=0, say="", x=()): return self.m("pull", *(n or ["done-run"]), "--server", "me@vps", "--disk", self.ssd, "--no-mount-check", *x, code=code, say=say)
    def prove(self, *n, code=0, say="", key="key.txt"): return self.m("prove", *(n or ["done-run"]), "--identity", self.t / key, "--to", self.img, code=code, say=say)
    def rec(self, part, name="done-run"): return self.mac / f"rlt-archive/ops-002/{name}.{part}.receipt.json"
    def plan(self, *n, **env): return json.loads(self.srv("plan", "--completed", *(n or ["done-run"]), **env))
    def why(self, name): self.inv(); return "; ".join(self.u[name]["why"])

    def test_M1_reads_only(self): b = snap(self.h); self.srv("inventory"); self.assertEqual(b, snap(self.h)); self.assertIn("Nothing was changed", self.err)
    def test_M2_protected(self):
        self.assertEqual(self.why("done-run"), ""); d = self.ws; f = self.put(d / "bin/nanoda", b"accepted", 0o755); self.assertIn("accepted backend", self.why("done-run")); f.unlink(); f = self.put(d / "target/release/x", b"accepted", 0o755); self.assertIn("accepted backend", self.why("done-run")); f.unlink()
        self.g(d, "branch", "rlt-rv-006b"); self.assertIn("active branch rlt-rv-006b", self.why("done-run")); self.pull(code=1, say="protected: active branch"); self.assertIn("active branch", self.plan()["waiting"][0]["why"]); self.g(d, "branch", "-D", "rlt-rv-006b"); self.g(d, "update-ref", "refs/remotes/origin/rlt-rv-006b", "HEAD"); self.assertIn("active branch origin/rlt-rv-006b", self.why("done-run")); self.g(d, "update-ref", "-d", "refs/remotes/origin/rlt-rv-006b")
        self.work("rlt-oxi-001-o3.AbC", n=1); self.assertIn("active or queued work", self.why("rlt-oxi-001-o3.AbC")); p = subprocess.Popen(["sleep", "60"], cwd=d / "src"); self.assertIn("in use", self.why("done-run")); p.kill(); p.wait()
        f = self.put(d / "docker-compose.yml"); self.assertIn("another application", self.why("done-run")); f.unlink(); f = self.put(self.svc / "a.service", f"Exec={d}/run".encode()); self.assertIn("scheduled job", self.why("done-run")); f.unlink(); self.inv(T_QUIET="86400"); self.assertIn("within the last day", self.u["done-run"]["why"][0])
        f = self.put(self.h / "rlt-oxi-001-o3.AbC/run.sh", b"X=$HOME/done-run/target/tool\n"); self.assertIn("rlt-oxi-001-o3.AbC refers to it", self.why("done-run")); f.write_bytes(b"done-run-2 and undone-run"); self.assertEqual(self.why("done-run"), ""); f = self.put(self.h / ".bashrc", b"PATH=~/done-run/bin"); self.assertIn("your settings", self.why("done-run")); f.unlink()
        l = self.h / "small-run/ln"; l.symlink_to(d / "src"); self.assertIn("a link elsewhere", self.why("done-run")); l.unlink(); (self.t / "bin/docker").write_text(f'#!/bin/sh\ncase "$1" in ps) echo a;; *) echo {d}/src;; esac\n'); self.assertIn("container", self.why("done-run"))
    def test_M2_git_outside(self):
        self.g(self.ws, "worktree", "add", "-q", str(self.h / "tree")); self.assertIn("Git data lies outside", self.why("tree")); self.assertIn("a Git worktree elsewhere uses", self.why("done-run")); subprocess.run(["git", "clone", "-q", "--shared", str(self.small), str(self.h / "shared")], check=True); self.assertIn("Git data lies outside", self.why("shared")); f = self.ws / "closed"; self.put(f); f.chmod(0); self.assertIn("cannot be archived whole", self.why("done-run")); f.chmod(0o644); os.mkfifo(self.ws / "pipe"); self.assertIn("device or pipe", self.why("done-run"))
    def test_M3_sizes(self):
        self.put(self.ws / "target/release/run.log", b"l" * 9000); os.link(self.ws / "target/release/deps/l1.rlib", self.ws / "target/release/l1"); os.link(self.ws / "target/release/deps/l2.rlib", self.h / "l2"); i = self.inv(); u = self.u["done-run"]; self.assertEqual([x["name"] for x in i["units"] if not x["why"]][:2], ["done-run", "small-run"]); before = used(self.t)
        for b in u["builds"]:
            for r, s in sorted(M.walk(b["path"], base=self.ws), key=lambda x: -x[0].count("/")):
                p = self.ws / r
                if r in b["keep"]: continue
                p.unlink() if not stat.S_ISDIR(s.st_mode) else (p.rmdir() if not any(p.iterdir()) else None)
        gone = before - used(self.t); self.assertLessEqual(abs(gone - u["now"]), 4 * 4096); self.assertGreater(gone, 10**6); self.assertIn("done-run", self.err)
    def test_M4_no_staging(self):
        self.inv(); b = snap(self.h); self.pull(say="PULL=GOOD"); a = snap(self.h); new = {k for k in a if k not in b}; self.assertEqual({pathlib.Path(k).name for k in new}, {"receipts", "done-run.core.receipt.json", "done-run.builds.receipt.json"}); self.assertLess(sum(os.path.getsize(k) for k in new), 20000); self.assertEqual({k: v for k, v in b.items() if "/ops-002" not in k}, {k: a[k] for k in b if "/ops-002" not in k}); self.assertIn("mlkem", " ".join(M.C.header(self.ssd / "done-run.core.age")))
    def hard(self):
        d = self.ws; self.g(d, "branch", "local"); (d / "src/b.rs").write_bytes(b"stashed"); self.g(d, "stash"); (d / "src/main.rs").write_bytes(b"staged"); self.g(d, "add", "src/main.rs"); (d / "src/main.rs").write_bytes(b"unstaged"); self.put(d / "untracked é ü 日本.txt"); self.put(d / "run.sh", b"#!/bin/sh\n", 0o755); self.put(d / "secret", b"s", 0o400); (d / "empty/deep").mkdir(parents=True); (d / "empty").chmod(0o750); (d / "gone").symlink_to("/no/where"); (d / "up").symlink_to("../small-run"); (d / "in").symlink_to("src"); os.link(d / "run.sh", d / "src/same.sh"); os.utime(d / "run.sh", ns=(1, 1700000000123456789)); self.put(d / "Name"); self.put(d / "name", b"y"); self.put(d / "ro/f"); (d / "ro").chmod(0o555); self.put(d / "logs/SHA256SUMS", f"{sha(b'x')}  a\n".encode()); self.put(d / "logs/a"); os.link(d / "target/release/tool", d / "target/release/deps/tool-1"); self.put(d / os.fsdecode(b"bad\xff"), b"z")
        s = socket.socket(socket.AF_UNIX); os.chdir(d); s.bind("sock"); os.chdir("/"); s.close()
    def test_M5_round_trip(self):
        self.hard(); q = lambda d: [self.g(d, *c) for c in (("status", "--porcelain=v2", "--branch"), ("for-each-ref",), ("stash", "list"), ("diff",), ("diff", "--cached"), ("rev-parse", "HEAD"))]; before = q(self.ws); self.inv(); self.pull(); self.prove(say="PROVE=GOOD"); r = self.img / "done-run"; see = lambda t: {p.relative_to(t).as_posix(): (lambda s: (stat.S_IFMT(s.st_mode), stat.S_IMODE(s.st_mode) if not p.is_symlink() else 0, s.st_mtime_ns if not p.is_symlink() else 0, s.st_nlink if p.is_file() else 0, os.readlink(p) if p.is_symlink() else p.read_bytes() if p.is_file() else b""))(p.lstat()) for p in t.rglob("*") if p.name not in ("sock",) and "/.git/index" not in str(p)}; self.assertEqual(see(self.ws), see(r)); self.assertEqual(before, q(r)); self.assertEqual((r / "run.sh").stat().st_ino, (r / "src/same.sh").stat().st_ino); self.g(r, "fsck")
    def test_M6_interrupted(self):
        self.inv(); f = lambda: [p.name for p in self.ssd.iterdir()]
        with mock.patch.dict(os.environ, T_CUT="3000"): self.pull(code=1, say="REFUSED"); self.assertEqual(f(), []); self.assertFalse(self.rec("core").exists())
        with mock.patch.dict(os.environ, T_FAIL="1"): self.pull(code=1, say="the server stopped"); self.assertEqual(f(), [])
        with mock.patch.dict(os.environ, T_CHANGE=str(self.ws / "zz")): self.pull(code=1, say="changed while streaming"); self.assertEqual(f(), [])
        self.pull(code=1, say="changed since the inventory"); (self.ws / "zz").unlink(); self.inv(); (self.ws / "target/release/tool").write_bytes(b"n"); self.pull(code=1, say="changed since the inventory"); self.assertFalse((self.ssd / "done-run.builds.age").exists()); self.inv(); self.pull(say="PULL=GOOD")
    def test_M6_damaged(self):
        self.inv(); self.pull(); f = self.ssd / "done-run.builds.age"; b = f.read_bytes()
        for bad in (b[:-1], b[:len(b) // 2], b[:9000] + bytes([b[9000] ^ 1]) + b[9001:], b + b"x"): f.write_bytes(bad); self.prove(code=1, say="REFUSED done-run"); self.assertEqual(json.loads(self.rec("core").read_text())["restores"], []); shutil.rmtree(self.img / "done-run")
        raw = subprocess.run(["age", "-d", "-i", self.t / "key.txt"], input=b, check=True, capture_output=True).stdout; f.write_bytes(subprocess.run(["age", "-R", self.t / "pub.txt"], input=raw, check=True, capture_output=True).stdout); self.prove(code=1, say="the encrypted file differs from the receipt"); shutil.rmtree(self.img / "done-run")          # same contents, other file
        f.write_bytes(b); subprocess.run(["age-keygen", "-o", self.t / "other.txt"], check=True, capture_output=True); self.prove(code=1, say="cannot be opened", key="other.txt"); shutil.rmtree(self.img / "done-run"); self.prove(say="PROVE=GOOD")
    def test_M6_wrong_restore_is_seen(self):
        self.hard(); self.inv(); self.pull(); real = M.compare
        for hurt in (lambda t: (t / "run.sh").chmod(0o644), lambda t: os.utime(t / "secret", ns=(1, 1)), lambda t: ((t / "gone").unlink(), (t / "gone").symlink_to("/other")), lambda t: ((t / "src/same.sh").unlink(), (t / "src/same.sh").write_bytes(b"#!/bin/sh\n")), lambda t: (t / "empty").chmod(0o700), lambda t: (t / "name").unlink()):
            with mock.patch.object(M, "compare", lambda t, e: (hurt(t), real(t, e))[1]): self.prove(code=1, say="entries differ")
            [os.chmod(d, 0o755) for d, _, _ in os.walk(self.img)]; shutil.rmtree(self.img / "done-run")
    def test_M7_evidence_in_builds(self):
        t = self.ws / "target"; self.put(t / "release/run.log"); self.put(t / "release/evidence/x.bin"); self.put(t / "old.tar.gz"); self.put(t / "SHA256SUMS"); self.put(t / "release/rlt", b"unknown", 0o755); self.put(self.ws / "venv/lib/acceptance.txt"); self.put(self.h / "notes/a.md", sha((t / "release/tool").read_bytes()).encode()); self.inv(); u = self.u["done-run"]; want = {"target/release/run.log", "target/release/evidence/x.bin", "target/old.tar.gz", "target/SHA256SUMS", "target/release/rlt", "venv/lib/acceptance.txt", "target/release/tool"}; self.assertEqual({k for b in u["builds"] for k in b["keep"]}, want); core = {r for r, _ in M.part_rows(u, "core")}; rest = {r for r, _ in M.part_rows(u, "builds")}; self.assertLessEqual(want, core); self.assertFalse(core & rest); self.assertEqual(core | rest, {p.relative_to(self.ws).as_posix() for p in self.ws.rglob("*")} | {"."}); self.pull(); self.prove(say="PROVE=GOOD"); self.m("report", "done-run", "--server", "me@vps", say="ACCEPTED"); p = self.plan(); self.assertEqual({k for x in p["items"] for k in x["keep"]}, want)
        self.g(self.ws, "add", "-f", "target/release/deps/l1.rlib"); self.inv(); self.assertIn("Git tracks files in target", self.u["done-run"]["notes"][0]); self.assertEqual([b["kind"] for b in self.u["done-run"]["builds"]], ["Python environment"])
    def test_M7_lake_packages(self):
        up = self.t / "up"; self.put(up / "Lib.lean"); self.put(up / "results.json"); self.put(up / ".gitignore", b".lake/\n"); self.g(self.t, "init", "-q", "up"); self.g(up, "add", "."); self.g(up, "commit", "-qm", "1"); d = self.ws / ".lake/packages"; d.mkdir(parents=True); [subprocess.run(["git", "clone", "-q", "--no-hardlinks", str(up), str(d / n)], check=True) for n in ("good", "mine")]; self.put(d / "good/.lake/build/a.olean"); self.put(self.ws / ".lake/build/b.olean"); (d / "mine/Lib.lean").write_bytes(b"my work"); self.inv(); k = {r for b in self.u["done-run"]["builds"] for r in b["keep"]}; self.assertIn(".lake/packages/mine/Lib.lean", k); self.assertFalse([r for r in k if "/good/" in r]); self.assertIn("1 Lake packages with local work", self.u["done-run"]["notes"]); self.assertEqual({b["kind"] for b in self.u["done-run"]["builds"]}, {"Rust build", "Python environment", "Lake build", "Lake packages"})
    def forge(self, change):
        """A core archive with other entries, encrypted for the same key, with a matching receipt."""
        raw = subprocess.run(["age", "-d", "-i", self.t / "key.txt", self.ssd / "done-run.core.age"], check=True, capture_output=True).stdout; ents = []
        with tarfile.open(fileobj=io.BytesIO(gzip.decompress(raw))) as t: ents = [(m, t.extractfile(m).read() if m.isreg() else None) for m in t]
        o = io.BytesIO()
        with tarfile.open(fileobj=o, mode="w", format=tarfile.PAX_FORMAT) as t: [t.addfile(m, io.BytesIO(b) if b is not None else None) for m, b in change(ents)]
        enc = subprocess.run(["age", "-R", self.t / "pub.txt"], input=gzip.compress(o.getvalue()), check=True, capture_output=True).stdout; (self.ssd / "done-run.core.age").write_bytes(enc); r = json.loads(self.keepr); r |= {"encrypted_sha256": sha(enc), "encrypted_bytes": len(enc)}; r["copies"][0]["sha256"] = sha(enc); self.rec("core").write_text(json.dumps(r))
    def test_M8_unsafe(self):
        self.inv(); self.pull(); self.keepr = self.rec("core").read_text(); keep = (self.ssd / "done-run.core.age").read_bytes()
        def add(name, typ=tarfile.REGTYPE, link=""):
            def f(e): i = tarfile.TarInfo(name); i.type = typ; i.linkname = link; return [(i, b"" if typ == tarfile.REGTYPE else None), *e]
            return f
        for c, why in ((add("/tmp/x"), "unsafe entry"), (add("../x"), "unsafe entry"), (add("a/../../x"), "unsafe entry"), (add("Cargo.toml"), "is repeated"), (add("extra"), "list different entries"), (add("p", tarfile.FIFOTYPE), "unsafe entry"), (add("esc", tarfile.SYMTYPE, "/tmp"), "list different entries"), (lambda e: e[1:], "list different entries"), (lambda e: e[:-1], "list different entries"), (lambda e: [*e, *add("late")([])], "something follows the manifest")):
            (self.ssd / "done-run.core.age").write_bytes(keep); self.forge(c); self.prove(code=1, say=why); shutil.rmtree(self.img / "done-run"); self.assertEqual(json.loads(self.rec("core").read_text())["restores"], [])
        self.assertFalse(pathlib.Path("/tmp/x").exists()); self.assertFalse((self.t / "x").exists())
    def test_M9_disk_that_cannot(self):
        self.inv(); self.pull()
        for n, f in (("symlink", mock.Mock(side_effect=PermissionError)), ("link", mock.Mock(side_effect=OSError)), ("chmod", lambda *a, **k: None), ("utime", lambda *a, **k: None)):
            with mock.patch.object(M.os, n, f): self.prove(code=1, say="cannot hold permissions")
            self.assertEqual(list(self.img.iterdir()), [])
        with mock.patch.object(M.A, "host", lambda: "server"): self.prove(code=1, say="not counted")
        self.m("pull", "small-run", "--server", "me@vps", "--disk", self.ssd, code=1, say="own disk")
    def evid(self, *n, code=0, say=""): return self.m("evidence", *(n or ["done-run"]), "--server", "me@vps", "--store", self.store, code=code, say=say)
    def objects(self): return [v["Key"] for v in self.s3.list_object_versions(Bucket=self.b, Prefix="evidence/").get("Versions", []) if "/probe" not in v["Key"]]
    def test_M10_evidence(self):
        self.store = self.bucket(); self.inv(); self.pull(); self.evid(code=1, say="prove the restore first"); self.prove(); b = snap(self.h)
        with mock.patch.dict(os.environ, T_BEND="cat | head -c 5000"): self.evid(code=1, say="REFUSED done-run"); self.assertEqual(self.objects(), [])
        with mock.patch.dict(os.environ, T_BEND="cat; echo more"): self.evid(code=1); self.assertEqual(self.objects(), [])
        with mock.patch.dict(os.environ, T_BEND="cat | tr a b"): self.evid(code=1); self.assertEqual(self.objects(), [])
        self.assertEqual(len(json.loads(self.rec("core").read_text())["copies"]), 1); self.evid(say="ARCHIVED on"); self.assertEqual(b, snap(self.h)); self.assertEqual(self.objects(), [f"evidence/done-run.core/{json.loads(self.rec('core').read_text())['encrypted_sha256']}.age"]); self.assertFalse([o for o in self.ops.read_text().split() if "Delete" in o or o == "PutObjectRetention"]); r = self.rec("core").read_text(); self.rec("core").write_text(self.strip(r)); self.evid(code=1, say="REFUSED"); self.assertEqual(len(self.objects()), 1)
        self.assertEqual(T.A.missing(json.loads(r)), [])
    def strip(self, r): r = json.loads(r); r["copies"] = [c for c in r["copies"] if c["kind"] == "disk"]; return json.dumps(r)
    def test_M10_parts(self):
        self.store = self.bucket(); self.put(self.ws / "big.bin", os.urandom(12 * 2**20)); self.inv(); self.pull(); self.prove()
        with mock.patch.dict(os.environ, T_PARTS_AT=str(5 * 2**20)):
            self.evid(code=1, say="REFUSED"); self.assertEqual(self.objects(), []); self.srv("parts-test", "--store", self.store, code=1, say="no lock", T_NOLOCK="1"); self.evid(code=1); self.srv("parts-test", "--store", self.store, say="PARTS_TEST=GOOD")
            with mock.patch.dict(os.environ, T_BEND="cat; echo more"): self.evid(code=1); self.assertEqual(self.objects(), []); self.assertIn("AbortMultipartUpload", self.ops.read_text())
            self.evid(say="ARCHIVED on"); self.assertIn("CompleteMultipartUpload", self.ops.read_text())
    def test_M11_plan(self):
        self.store = self.bucket(); self.inv(); w = lambda **e: {x.get("part", "-"): x["why"] for x in self.plan(**e)["waiting"]}; self.assertEqual(w(), {"builds": "not moved yet", "core": "not moved yet"}); self.pull(); self.m("report", "done-run", "--server", "me@vps"); self.assertIn("restore test is missing", w()["builds"]); self.prove(); self.m("report", "done-run", "--server", "me@vps", say="ACCEPTED"); p = self.plan(); self.assertEqual({x["part"] for x in p["items"]}, {"builds"}); self.assertEqual(p["bytes"], self.u["done-run"]["now"]); self.assertIn("not ARCHIVED", w()["core"]); self.assertIn("COULD GO, after your approval", self.err); self.assertEqual(self.plan("small-run")["items"], []); self.assertEqual(self.plan("nothing")["items"], [])
        self.evid(); self.m("report", "done-run", "--server", "me@vps"); self.assertIn("30 days after ARCHIVED, until", w()["core"]); self.assertIn("30 days", w(T_DAYS="29")["core"]); p = self.plan(T_DAYS="31"); self.assertEqual({x["part"] for x in p["items"]}, {"builds", "core"}); s = snap(self.h); self.plan(T_DAYS="31"); self.assertEqual(s, snap(self.h))
        f = self.ws / "src/b.rs"; b = f.read_bytes(); t = f.stat(); f.write_bytes(bytes(len(b))); os.utime(f, ns=(t.st_atime_ns, t.st_mtime_ns)); self.assertIn("changed since", w(T_DAYS="31")["core"]); f.write_bytes(b); self.assertNotIn("core", w(T_DAYS="31")); self.put(self.ws / "target/release/new.o"); self.assertIn("changed since", w()["builds"]); self.assertIn("its build folders wait", w(T_DAYS="31")["core"])
    def test_M11_receipts(self):
        self.inv(); self.pull(); r = json.loads(self.rec("builds").read_text()); go = lambda r, code: subprocess.run(["ssh", "-o", "a", "-o", "b", "--", "s", "python3 -I ~/rlt-ops-002/plans/rlt-ops-002/migrate.py accept"], input=json.dumps(r).encode(), capture_output=True).returncode
        for bad in (r | {"state": "0"}, r | {"files": 1}, r | {"encrypted_sha256": "0" * 64}, r | {"id": "../x"}): self.assertNotEqual(go(bad, 1), 0)
        self.assertEqual(go(r, 0), 0); self.pull(say="have  done-run.core")
    def test_M12_source(self):
        t = ast.parse(SRC.read_text()); at = [n for n in ast.walk(t) if isinstance(n, ast.Attribute)]; banned = {"remove", "rmdir", "removedirs", "rmtree", "rename", "renames", "truncate", "system", "popen", "move", "delete_object", "delete_objects", "put_object_retention"}; self.assertFalse({n.attr for n in at} & banned); self.assertEqual(sorted(ast.unparse(n) for n in at if n.attr == "unlink"), ["tmp.unlink"]); self.assertEqual([ast.unparse(n.args[0]) for n in ast.walk(t) if isinstance(n, ast.Call) and ast.unparse(n.func) == "os.replace"], ["tmp"]); self.assertNotIn("bypass", SRC.read_text().lower()); self.assertNotRegex(SRC.read_text(), r"\brm\b"); self.assertNotIn('"apply"', SRC.read_text())
    def test_M13_private(self):
        f = self.put(self.ws / "conf.txt", b"password = hunter2hunter2\n"); self.inv(); o = self.pull(code=1, say="may hold private data"); self.assertNotIn("hunter2", o); c = re.search(r"done-run=([0-9a-f]{16})", o)[0]; self.put(self.ws / "other.txt", b"password = different1\n"); self.inv(); self.pull(code=1, x=("--reviewed", c)); c = re.search(r"done-run=([0-9a-f]{16})", self.pull(code=1))[0]; self.pull(x=("--reviewed", c), say="PULL=GOOD"); shutil.copy(self.t / "key.txt", self.small / "k"); self.inv(); o = self.pull("small-run", code=1, say="a private age key is in"); self.assertNotIn("AGE-SECRET", o)
    def test_M14_pins(self):
        d = self.t / "copy"; shutil.copytree(HERE.parent, d, ignore=shutil.ignore_patterns("*.md")); shutil.copy(SRC, d / "rlt-ops-002/migrate.py")
        for rel, _ in M.PINS.values(): f = d / rel; b = f.read_bytes(); f.write_bytes(b + b"\n"); r = subprocess.run([sys.executable, "-I", d / "rlt-ops-002/migrate.py", *(["store-in", "--id", "x", "--store", "y"] if "b2send" in rel else ["inventory"])], capture_output=True, text=True, env={**os.environ, "HOME": str(self.h)}); self.assertNotEqual(r.returncode, 0); ("b2send" in rel) or self.assertIn("differs from the pinned version", r.stderr); f.write_bytes(b)
        self.inv(); i = json.loads((self.h / "ops-002/inventory.json").read_text()); i["tool_sha256"] = "0"; (self.h / "ops-002/inventory.json").write_text(json.dumps(i)); self.pull(code=1, say="another version")


if __name__ == "__main__":
    T.Base = None; unittest.main()
