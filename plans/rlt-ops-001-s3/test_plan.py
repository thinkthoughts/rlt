#!/usr/bin/env python3
"""Tests for plan.py, named after the controls. Run as an ordinary user; needs git. Everything happens in a temporary home folder."""
import ast, contextlib, hashlib, importlib.util, io, json, os, pathlib, shutil, subprocess, sys, tempfile, unittest
from unittest import mock
sys.dont_write_bytecode = True; HERE = pathlib.Path(__file__).resolve().parent; SRC = pathlib.Path(os.environ.get("PLAN", HERE / "plan.py"))
def module(): s = importlib.util.spec_from_file_location("plan", SRC); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
P = module(); sha = lambda b: hashlib.sha256(b).hexdigest()
def snap(r): return {str(p): (lambda s: (s.st_mode, s.st_size, s.st_mtime_ns, s.st_ctime_ns, s.st_ino, s.st_nlink))(p.lstat()) for p in [r, *r.rglob("*")]}


class Plan(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory(); self.addCleanup(self.clean, t); self.t = pathlib.Path(t.name).resolve(); self.h = self.t / "home"; self.h.mkdir(); (self.t / "bin").mkdir(); self.svc = self.t / "svc"; self.svc.mkdir()
        self.docker("exit 0"); env = {"HOME": str(self.h), "PATH": f"{self.t}/bin:" + os.environ["PATH"], "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_CONFIG_NOSYSTEM": "1", **{f"GIT_{a}_{b}": "t@example.com" for a in ("AUTHOR", "COMMITTER") for b in ("NAME", "EMAIL")}}
        for p in (mock.patch.dict(os.environ, env), mock.patch.object(P, "QUIET", -60), mock.patch.object(P, "SERVICES", [str(self.svc)]), mock.patch.dict(P.KNOWN["executables"], {sha(b"accepted"): "accepted one"})): p.start(); self.addCleanup(p.stop)
        self.rust = self.cargo("proj"); self.lake = self.lean("math")
    def clean(self, t):
        for d, _, _ in os.walk(t.name): os.chmod(d, 0o755)
        t.cleanup()
    def docker(self, body): f = self.t / "bin/docker"; f.write_text("#!/bin/sh\n" + body + "\n"); f.chmod(0o755)
    def g(self, d, *a): return subprocess.run(["git", "-C", str(d), *a], check=True, capture_output=True, text=True).stdout.strip()
    def put(self, p, b=b"x", mode=0o644): p = pathlib.Path(p); p.parent.mkdir(parents=True, exist_ok=True); p.write_bytes(b); p.chmod(mode); return p
    def cargo(self, name):
        d = self.h / name; [self.put(d / n) for n in ("Cargo.toml", "Cargo.lock", "src/main.rs", "target/CACHEDIR.TAG")]; self.put(d / "target/release/tool", os.urandom(9000), 0o755); self.put(d / "target/release/deps/a.rlib", os.urandom(50000)); return d / "target"
    def lean(self, name):
        up = self.t / f"up-{name}"; self.put(up / "Lib.lean"); self.put(up / ".gitignore", b".lake/\n*.tmp\n"); self.g(up, "init", "-q"); self.g(up, "add", "."); self.g(up, "commit", "-qm", "1"); d = self.h / name; self.put(d / "lean-toolchain", b"leanprover/lean4:v4.37.0\n"); self.put(d / "lakefile.toml"); self.put(d / ".lake/build/lib/M.olean", os.urandom(20000)); (d / ".lake/packages").mkdir(); subprocess.run(["git", "clone", "-q", str(up), str(d / ".lake/packages/lib")], check=True); self.put(d / ".lake/packages/lib/.lake/build/L.olean", os.urandom(30000))
        self.pkg = d / ".lake/packages/lib"; self.put(d / "lake-manifest.json", json.dumps({"packages": [{"type": "git", "name": "lib", "rev": self.g(up, "rev-parse", "HEAD"), "url": "x"}]}).encode()); return d / ".lake"
    def run_(self, *a):
        o, e = io.StringIO(), io.StringIO()
        with contextlib.redirect_stdout(o), contextlib.redirect_stderr(e): c = P.main(list(map(str, a)))
        return c, o.getvalue(), e.getvalue()
    def plan(self): c, o, e = self.run_("plan"); self.assertEqual(c, 0); self.text, self.err = o, e; p = json.loads(o); return p, {x["path"]: x for x in p["items"]}, {x["path"]: "; ".join(x["why"]) for x in p["kept"]}, {x["path"]: "; ".join(x["why"]) for x in p["review"]}
    def kept(self, why, item=None): p, items, kept, _ = self.plan(); item = str(item or self.rust); self.assertNotIn(item, items); self.assertIn(why, kept.get(item, "")); return p
    def bad(self, p, why, *x): f = self.t / "p.json"; f.write_text(p if isinstance(p, str) else json.dumps(p)); c, o, _ = self.run_("check", f, *x); self.assertEqual(c, 1, o); self.assertIn("REFUSED", o); self.assertIn(why, o)
    def good(self, p, *x): f = self.t / "p.json"; f.write_text(p if isinstance(p, str) else json.dumps(p)); c, o, _ = self.run_("check", f, *x); self.assertEqual(c, 0, o); self.assertIn("PLAN_CHECK=GOOD. This approves nothing.", o)
    def adding(self, path): p = json.loads(self.text); x = dict(p["items"][0], path=str(path)); p["items"].append(x); p["bytes"] += x["bytes"]; return p

    def test_D1_evidence(self):
        for n in ("run.log", "acceptance/x", "a.tar.gz", "SHA256SUMS", "result.json"):
            f = self.put(self.rust / "release" / n); self.kept("may hold evidence"); f.unlink()
            if n.startswith("acc"): f.parent.rmdir()
        run = self.h / "run.AbC"; self.put(run / "out.txt"); shutil.copytree(self.rust.parent, run / "p"); self.put(run / "SHA256SUMS"); self.kept("inside a sealed folder", run / "p/target"); self.put(self.h / "my-evidence/x"); shutil.copytree(self.rust.parent, self.h / "my-evidence/p"); self.kept("open gate or archive folder", self.h / "my-evidence/p/target")
        for x in (run, run / "out.txt", run / "p/target", self.h / "my-evidence"): self.bad(self.adding(x), "not a candidate")
    def test_D2_accepted_backend(self):
        a = self.h / "old.XyZ"; self.put(a / "oxi-build/oxilean-verify", b"accepted", 0o755); shutil.copytree(self.rust.parent, a / "other"); self.kept("run folder holds an accepted backend", a / "other/target")
        b = self.h / "older"; shutil.copytree(self.rust.parent, b / "one"); shutil.copytree(self.rust.parent, b / "two"); self.put(b / "one/target/release/renamed", b"accepted", 0o755); self.kept("run folder holds an accepted backend", b / "two/target"); self.put(self.rust / "release/rlt", b"unknown", 0o755); self.kept("possible backend"); self.bad(self.adding(a), "not a candidate")
    def test_D3_unknown(self): self.put(self.h / "mystery/big", b"x" * 99999); self.put(self.h / "x/target/file"); _, i, k, r = self.plan(); self.assertFalse([p for p in [*i, *k, *r] if "mystery" in p or "/x/" in p]); self.assertEqual(set(i), {str(self.rust), str(self.lake / "build"), str(self.lake / "packages")}); self.bad(self.adding(self.h / "mystery"), "unknown to the planner")
    def test_D4_changed_since(self):
        self.plan(); t = self.text; self.good(t); f = self.rust / "release/deps/a.rlib"; keep = f.read_bytes(); s = f.stat(); f.write_bytes(bytes(len(keep))); os.utime(f, ns=(s.st_atime_ns, s.st_mtime_ns)); self.bad(t, "changed since the plan"); f.write_bytes(keep)
        self.plan(); t = self.text; os.link(f, self.t / "elsewhere"); self.bad(t, "changed since the plan"); self.plan(); t = self.text; c = self.t / "copy"; shutil.copytree(self.rust, c, copy_function=shutil.copy2); os.rename(self.rust, self.t / "was"); os.rename(c, self.rust); self.bad(t, "changed since the plan"); shutil.rmtree(self.rust); self.rust.symlink_to(self.t / "was"); self.bad(t, "not a candidate")
    def test_D5_in_use(self):
        with open(self.rust / "release/deps/a.rlib"): self.kept("in use by a running process")
        old = os.getcwd(); os.chdir(self.rust / "release")
        try: self.kept("in use by a running process")
        finally: os.chdir(old)
        self.docker(f'case "$1" in ps) echo abc;; inspect) echo {self.rust.parent};; esac'); self.kept("mounted into a container"); self.docker("exit 0"); self.assertIn(str(self.rust), self.plan()[1])
    def test_D6_changes_nothing(self): self.g(self.rust.parent, "init", "-q"); self.g(self.rust.parent, "add", "src"); b = snap(self.t); self.plan(); t = self.text; self.assertEqual(b, snap(self.t)); self.assertEqual(self.text, t); f = self.t / "p.json"; f.write_text(t); b = snap(self.h); self.run_("check", f); self.assertEqual(b, snap(self.h))
    def test_D7_digest(self):
        p, i, _, _ = self.plan(); d = self.err.split("PLAN_SHA256=")[1].strip(); self.assertEqual(d, sha(self.text.encode())); self.good(self.text, "--digest", d); self.bad(self.text + " ", "another plan", "--digest", d); less = json.loads(self.text); x = less["items"].pop(); self.bad(less, "sum does not match"); less["bytes"] -= x["bytes"]; self.good(less); self.bad(less, "another plan", "--digest", d)
        e = json.loads(self.text); e["items"][0]["bytes"] += 1; e["bytes"] += 1; self.bad(e, "entry was edited"); e = json.loads(self.text); e["items"] = []; e["bytes"] = 0; self.bad(e, "empty"); e = json.loads(self.text); e["items"].append(e["items"][0]); e["bytes"] += e["items"][0]["bytes"]; self.bad(e, "repeated"); self.bad(dict(p, planner_sha256="0"), "another planner"); self.bad("[", "unreadable"); self.bad("{}", "unreadable"); self.bad(dict(p, items=[5]), "unreadable")
    def test_D8_places(self):
        out = self.t / "outside"; shutil.copytree(self.rust.parent, out); (self.h / "way").symlink_to(out); (self.h / "l").mkdir(); (self.h / "l/target").symlink_to(self.rust); _, i, k, r = self.plan(); self.assertFalse([p for p in [*i, *k, *r] if "way" in p or "/l/" in p or "outside" in p])
        for x in (out / "target", self.h / "way/target", self.h / "l/target", str(self.rust) + "/../target", self.h, "/", 7): self.bad(self.adding(x) if x != 7 else dict(json.loads(self.text), items=[{"path": 7, "bytes": 0}], bytes=0), "no path" if x == 7 else "unknown to the planner")
        real = os.lstat
        def other(p, **k): s = real(p, **k); return mock.Mock(wraps=s, st_dev=s.st_dev + 1, st_mode=s.st_mode) if str(p) == str(self.rust) else s
        with mock.patch.object(P.os, "lstat", other): self.kept("on another disk")
    def test_D9_other_application(self):
        for n in ("docker-compose.yml", ".env", "data.sqlite", "PG_VERSION"): f = self.put(self.rust.parent / n); self.kept("another application"); f.unlink()
        s = self.put(self.svc / "x.service", f"ExecStart={self.rust.parent}/run\n".encode()); self.kept("service or scheduled job"); s.write_text(f"ExecStart={self.rust.parent}-other/run\n"); self.assertIn(str(self.rust), self.plan()[1])
    def test_D10_docker(self):
        log = self.t / "log"; self.docker(f'echo "$@" >> {log}'); self.plan(); self.assertEqual(log.read_text().split()[0], "ps"); self.assertFalse(set(log.read_text().split()) & {"prune", "rm", "rmi", "system", "stop"})
        for x in ("docker:latest", "sha256:" + "0" * 64): self.bad(self.adding(x), "unknown to the planner")
    def test_L1_kinds(self):
        [self.put(self.h / p) for p in ("v/pyvenv.cfg", "w/node_modules/a/i.js", "w/package-lock.json")]; self.put(self.h / "z/toolchains/lean/bin/lean"); p, i, _, r = self.plan(); self.assertEqual({x["kind"] for x in p["items"]}, {"Rust build", "Lake build", "Lake packages"}); self.assertEqual({str(self.h / x) for x in ("v", "w/node_modules", "z/toolchains/lean")}, set(r))
        for f, item in ((self.rust.parent / "Cargo.lock", self.rust), (self.rust.parent / "Cargo.toml", self.rust), (self.lake.parent / "lean-toolchain", self.lake / "build"), (self.lake.parent / "lakefile.toml", self.lake / "build"), (self.lake.parent / "lake-manifest.json", self.lake / "packages")): b = f.read_bytes(); f.unlink(); _, i, _, r = self.plan(); self.assertNotIn(str(item), i); self.assertIn("missing", r[str(item)]); f.write_bytes(b)
        d = self.rust.parent; self.g(d, "init", "-q"); self.assertIn(str(self.rust), self.plan()[1]); self.g(d, "add", "-f", "target/CACHEDIR.TAG"); self.assertIn("Git tracks", self.plan()[3][str(self.rust)]); (d / ".git/HEAD").write_text("broken"); self.assertIn("gives no answer", self.plan()[3][str(self.rust)])
    def test_L2_packages(self):
        me = str(self.lake / "packages"); self.assertIn(me, self.plan()[1]); no = lambda why: self.assertIn(why, self.plan()[3].get(me, "")); g = lambda *a: self.g(self.pkg, *a); f = self.pkg / "Lib.lean"; b = f.read_bytes()
        f.write_bytes(b"mine"); no("local files or changes"); g("stash"); no("only here"); g("stash", "drop"); x = self.put(self.pkg / "note.txt"); no("local files or changes"); x.unlink(); x = self.put(self.pkg / "a.tmp"); no("local files or changes"); x.unlink(); self.assertIn(me, self.plan()[1])
        g("branch", "mine"); g("checkout", "-q", "mine"); g("commit", "-q", "--allow-empty", "-m", "2"); no("another revision"); g("checkout", "-q", "--detach", "mine~1"); no("only here"); g("branch", "-D", "mine"); self.assertIn(me, self.plan()[1]); m = self.lake.parent / "lake-manifest.json"; j = json.loads(m.read_text()); g("commit", "-q", "--allow-empty", "-m", "3"); j["packages"][0]["rev"] = g("rev-parse", "HEAD"); m.write_text(json.dumps(j)); no("only here"); j["packages"] = []; m.write_text(json.dumps(j)); no("not in the manifest")
    def test_L3_named_in_a_record(self): d = sha((self.rust / "release/tool").read_bytes()); self.put(self.h / "notes/run.md", f"tool {d} ok".encode()); self.kept("a record names an executable in it: notes/run.md"); self.put(self.h / "notes/run.md", f"tool a{d} ok".encode()); self.assertIn(str(self.rust), self.plan()[1])
    def test_L4_gates(self):
        for n, why in (("rlt-studio-x", "open gate"), ("Velvet1", "open gate"), (".hidden", "hidden folder")): shutil.copytree(self.rust.parent, self.h / n); self.kept(why, self.h / n / "target")
    def test_L5_savings(self):
        a = self.rust / "release/deps/a.rlib"; os.link(a, self.rust / "release/a2"); os.link(self.put(self.rust / "far", b"y" * 40000), self.h / "far"); os.sync(); p, i, _, _ = self.plan(); x = i[str(self.rust)]; self.assertEqual(x["shared_bytes"], 40960); before = sum(s.st_blocks * 512 for s in {q.lstat().st_ino: q.lstat() for q in [self.t, *self.t.rglob("*")]}.values()); shutil.rmtree(self.rust); shutil.rmtree(self.lake / "build"); shutil.rmtree(self.lake / "packages"); after = sum(s.st_blocks * 512 for s in {q.lstat().st_ino: q.lstat() for q in [self.t, *self.t.rglob("*")]}.values()); self.assertEqual(before - after, p["bytes"])
    def test_L6_limited_view(self):
        (self.rust / "release/deps").chmod(0); self.kept("cannot be read"); (self.rust / "release/deps").chmod(0o755); self.docker("exit 1"); p = self.plan()[0]; self.assertEqual(p["view"]["docker"], "not answered"); self.assertIn("View: LIMITED", self.err); self.docker("exit 0")
        with mock.patch.object(P, "processes", lambda: (set(), 0)): self.plan(); self.assertIn("View: FULL", self.err)
        with mock.patch.object(P, "processes", lambda: (set(), 3)): self.plan(); self.assertIn("View: LIMITED. Processes not visible 3", self.err)
        d = self.h / "closed"; d.mkdir(); d.chmod(0); self.assertEqual(self.plan()[0]["view"]["places_not_readable"], 1)
    def test_L7_no_writing_code(self):
        t = ast.parse(SRC.read_text()); banned = {"remove", "unlink", "rmdir", "removedirs", "rmtree", "rename", "replace", "renames", "truncate", "mkdir", "makedirs", "chmod", "chown", "utime", "link", "symlink", "write_text", "write_bytes", "system", "popen", "Popen", "move", "copy", "exec", "eval", "kill"}; self.assertFalse({n.attr for n in ast.walk(t) if isinstance(n, ast.Attribute)} & banned); self.assertFalse({a.name for n in ast.walk(t) if isinstance(n, (ast.Import, ast.ImportFrom)) for a in n.names} & {"shutil", "pathlib", "ctypes"})
        for n in ast.walk(t):
            if isinstance(n, ast.Call) and getattr(n.func, "id", "") == "open": self.assertIn([ast.literal_eval(a) for a in n.args[1:]], ([], ["rb"]))
        self.assertEqual({n.args[0].elts[0].value for n in ast.walk(t) if isinstance(n, ast.Call) and getattr(n.func, "attr", "") == "run"}, {"git", "docker", "crontab"}); s = SRC.read_text(); [self.assertNotIn(w, s) for w in ("prune", '"rm"', '"gc"', '"clean"', '"checkout"', '"fetch"')]
        with mock.patch.object(P.os, "geteuid", lambda: 0): self.assertEqual(self.run_("plan")[0], 1)
    def test_L8_recent(self):
        with mock.patch.object(P, "QUIET", 86400): self.kept("changed within the last day")


if __name__ == "__main__":
    unittest.main()
