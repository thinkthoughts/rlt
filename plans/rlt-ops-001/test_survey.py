#!/usr/bin/env python3
"""Tests for survey.py: it changes nothing, and it protects what must be protected."""
import ast, hashlib, os, pathlib, subprocess, sys, tempfile, unittest
HERE = pathlib.Path(__file__).resolve().parent

def snap(root):
    out = {}
    for d, ds, fs in os.walk(root):
        for n in ds + fs:
            p = os.path.join(d, n); s = os.lstat(p)
            out[p] = (s.st_mode, s.st_ino, s.st_size, s.st_mtime_ns, s.st_ctime_ns)
    return out

class T(unittest.TestCase):
    def setUp(self):
        self.t = tempfile.TemporaryDirectory(); r = self.r = pathlib.Path(self.t.name).resolve() / "home"
        def f(p, b=b"x" * 5000, x=False):
            q = r / p; q.parent.mkdir(parents=True, exist_ok=True); q.write_bytes(b)
            if x: q.chmod(0o755)
        f("old-run.AbC/oxi-build/target/CACHEDIR.TAG"); f("old-run.AbC/oxi-build/target/release/oxilean-verify", x=True)
        f("proj/.lake/packages/mathlib/a.olean"); f("proj/.lake/packages/mathlib/.git/HEAD", b"d13f23b723b8a846827a245b89c10fc7d3f11612\n")
        f("accept/SHA256SUMS"); f("accept/target/CACHEDIR.TAG"); f("evidence-1.tar.gz"); f("free/target/CACHEDIR.TAG")
        f("mystery/data.bin"); (self.r / "link").symlink_to("/usr"); os.link(r / "mystery/data.bin", r / "mystery/same.bin")
        self.out_dir = self.r.parent / "outside"; self.out_dir.mkdir(); (self.out_dir / "secret-name.tar.gz").write_bytes(b"1")
        (self.r / "link2").symlink_to(self.out_dir)
    def tearDown(self): self.t.cleanup()
    def run_it(self):
        p = subprocess.run([sys.executable, "-I", str(HERE / "survey.py"), str(self.r)], capture_output=True, text=True); self.assertEqual(p.returncode, 0, p.stderr); return p.stdout
    def test_changes_nothing(self):
        a = snap(self.r.parent); b0 = snap(HERE); self.run_it(); self.assertEqual(a, snap(self.r.parent)); self.assertEqual(b0, snap(HERE))
    def test_source_has_no_changing_call(self):
        bad = {"remove", "unlink", "rmdir", "rmtree", "rename", "replace", "move", "mkdir", "makedirs", "chmod", "chown", "truncate", "write", "write_text", "write_bytes", "symlink", "link", "system", "popen", "Popen", "run", "utime", "exec", "eval"}
        for n in ast.walk(ast.parse((HERE / "survey.py").read_text())):
            if isinstance(n, ast.Attribute): self.assertNotIn(n.attr, bad)
            if isinstance(n, ast.Call) and getattr(n.func, "id", "") == "open": self.assertTrue(all(getattr(a, "value", "") == "rb" for a in n.args[1:])); self.assertFalse(n.keywords)
            if isinstance(n, (ast.Import, ast.ImportFrom)): self.assertTrue(all(a.name in {"hashlib", "json", "os", "re", "shutil", "stat", "sys"} for a in n.names))
    def test_backend_in_old_run_is_protected(self):
        o = self.run_it(); self.assertIn("PROTECTED, holds a backend", o); self.assertIn("old-run.AbC/oxi-build/target/release/oxilean-verify", o)
        group = o.split("Rust build x1: candidate")[1].split("Rust build")[0]
        self.assertIn("free/target", group); self.assertNotIn("old-run", group); self.assertNotIn("accept/", group)
    def test_sealed_neighbour_is_protected(self): self.assertIn("Rust build x1: PROTECTED, inside or around sealed evidence", self.run_it())
    def test_ordinary_build_is_a_candidate(self): self.assertIn("Rust build x1: candidate", self.run_it())
    def test_archive_listed_with_digest(self):
        o = self.run_it(); self.assertIn(hashlib.sha256(b"x" * 5000).hexdigest()[:16], o); self.assertIn("no public receipt found", o)
    def test_links_not_followed(self): self.assertNotIn("secret-name", self.run_it())
    def test_mathlib_counted(self): self.assertIn("1 copies of 1 revisions", self.run_it())
    def test_unknown_is_not_a_candidate(self):
        tail = self.run_it().split("Rebuildable by type")[1]; self.assertNotIn("mystery", tail)
if __name__ == "__main__": unittest.main()
