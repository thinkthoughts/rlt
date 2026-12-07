"""Run: python3 -I -S -B -O research/lg-001/test_replay_checks.py"""
import importlib.util
import json
import pathlib
import shutil
import subprocess
import tempfile
import unittest

SRC = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("replay_checks", SRC / "replay_checks.py")
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

class Checks(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.p = pathlib.Path(self.tmp.name)

    def test_good_computation(self):
        p = self.p / "result.json"
        p.write_text(json.dumps(c.EXPECTED))
        c.computation(p)

    def test_bad_counts_under_optimization(self):
        p = self.p / "result.json"
        p.write_text(json.dumps(dict(c.EXPECTED, tableChecks=69)))
        with self.assertRaisesRegex(ValueError, "COMPUTATIONAL RESULT FAIL"):
            c.computation(p)

    def test_wrong_type(self):
        p = self.p / "result.json"
        p.write_text(json.dumps(dict(c.EXPECTED, tableChecks=70.0)))
        with self.assertRaises(ValueError):
            c.computation(p)

    def test_extra_field(self):
        p = self.p / "result.json"
        p.write_text(json.dumps(dict(c.EXPECTED, extra=True)))
        with self.assertRaises(ValueError):
            c.computation(p)

    def test_inside_checkout(self):
        root = self.p / "checkout"
        root.mkdir()
        with self.assertRaisesRegex(ValueError, "INSIDE CHECKOUT"):
            c.destination(root, root / "evidence")
        self.assertFalse((root / "evidence").exists())

    def test_symlink_parent(self):
        root = self.p / "checkout"
        root.mkdir()
        link = self.p / "link"
        link.symlink_to(root, target_is_directory=True)
        with self.assertRaisesRegex(ValueError, "INSIDE CHECKOUT"):
            c.destination(root, link / "evidence")

    def test_existing_destination(self):
        root = self.p / "checkout"
        root.mkdir()
        out = self.p / "evidence"
        out.mkdir()
        with self.assertRaisesRegex(ValueError, "EVIDENCE EXISTS"):
            c.destination(root, out)

    def test_valid_destination(self):
        root = self.p / "checkout"
        root.mkdir()
        out = self.p / "evidence"
        self.assertEqual(c.destination(root, out), out)
        self.assertFalse(out.exists())

    def audit_fixture(self, lines):
        (self.p / "manifest.json").write_text(json.dumps(
            dict(theorems=["T"], definitions=["D"])))
        (self.p / "audit.log").write_text(lines)

    def test_allowed_axioms(self):
        self.audit_fixture("'T' depends on axioms: [propext, Classical.choice]\n"
                           "'D' does not depend on any axioms\n")
        c.audit(self.p)
        self.assertEqual(len(json.loads((self.p / "axioms.json").read_text())), 2)

    def test_disallowed_axiom(self):
        self.audit_fixture("'T' depends on axioms: [sorryAx]\n"
                           "'D' does not depend on any axioms\n")
        with self.assertRaisesRegex(ValueError, "AXIOM POLICY FAIL"):
            c.audit(self.p)

    def test_missing_declaration(self):
        self.audit_fixture("'T' does not depend on any axioms\n")
        with self.assertRaisesRegex(ValueError, "MISSING OR DUPLICATE"):
            c.audit(self.p)

    def test_duplicate_declaration(self):
        self.audit_fixture("'T' does not depend on any axioms\n" * 2 +
                           "'D' does not depend on any axioms\n")
        with self.assertRaisesRegex(ValueError, "MISSING OR DUPLICATE"):
            c.audit(self.p)

    def git(self, root, *args):
        return subprocess.check_output(["git", "-C", str(root), *args],
                                       stderr=subprocess.DEVNULL).decode().strip()

    def fixture(self):
        root = self.p / "checkout"
        root.mkdir()
        self.git(root, "init", "-q")
        self.git(root, "config", "user.email", "test@example.invalid")
        self.git(root, "config", "user.name", "Fixture")
        src = root / "research" / "lg-001"
        shutil.copytree(SRC / "lean", src / "lean")
        shutil.copyfile(SRC / "verify.js", src / "verify.js")
        self.git(root, "add", ".")
        self.git(root, "commit", "-qm", "frozen fixture")
        frozen = self.git(root, "rev-parse", "HEAD")
        m = json.loads((SRC / "verification-manifest.json").read_text())
        m["candidate_commit"] = frozen
        (src / "verification-manifest.json").write_text(json.dumps(m))
        self.git(root, "add", ".")
        self.git(root, "commit", "-qm", "fixture manifest")
        old = c.CANDIDATE
        c.CANDIDATE = frozen
        self.addCleanup(setattr, c, "CANDIDATE", old)
        return root, src, self.git(root, "rev-parse", "HEAD")

    def test_valid_preflight(self):
        root, src, head = self.fixture()
        c.preflight(src, head, self.p / "out")
        self.assertEqual((self.p / "out" / "Audit.lean").read_text().count("#print axioms "), 132)

    def test_wrong_commit(self):
        root, src, head = self.fixture()
        with self.assertRaisesRegex(ValueError, "REPLAY COMMIT FAIL"):
            c.preflight(src, "0" * 40, self.p / "out")

    def test_dirty_source(self):
        root, src, head = self.fixture()
        (src / "verify.js").write_text("changed")
        with self.assertRaisesRegex(ValueError, "DIRTY CHECKOUT"):
            c.preflight(src, head, self.p / "out")

    def test_coordinated_committed_source_manifest_change(self):
        root, src, head = self.fixture()
        p = src / "verify.js"
        p.write_text("changed")
        m = json.loads((src / "verification-manifest.json").read_text())
        m["git_blob_sha1"]["verify.js"] = self.git(root, "hash-object", str(p))
        (src / "verification-manifest.json").write_text(json.dumps(m))
        self.git(root, "add", ".")
        self.git(root, "commit", "-qm", "coordinated change")
        with self.assertRaisesRegex(ValueError, "FROZEN SOURCE FAIL"):
            c.preflight(src, self.git(root, "rev-parse", "HEAD"), self.p / "out")

if __name__ == "__main__":
    unittest.main(verbosity=2)
