#!/usr/bin/env python3
"""RLT-EXT-001F F01: negative tests for absent and incompatible verification
dependencies, and the reproduction of the EXT-001E M2b discrepancy.

Builds throw-away virtual environments without system site packages:

  empty         no PyYAML, no jsonschema
  yaml-only     PyYAML copied from the running interpreter; no jsonschema
  old-schema    PyYAML plus a fabricated jsonschema 3.2.0 distribution whose
                validate() accepts everything (an incompatible version that
                would validate nothing)
  broken-schema PyYAML plus a fabricated jsonschema 4.26.0 whose
                Draft202012Validator accepts everything (version pin matches;
                behaviour does not)

and requires, in each:
  * scripts/check-external.py (hardened) exits 2 naming the dependency
    (for broken-schema: by its own behavioural check of the validator);
  * scripts/verify-deps.py exits 2;
  * scripts/ext-probes.py exits 2 where PyYAML is absent.
In the running interpreter (the pinned environment), verify-deps exits 0
and check-external.py exits 0 on the committed records.

With --historical RUNNER_REPO ORIGINAL_REPO FLOATSPEC (a checkout whose
scripts/ext-probes.py is the EXT-001D runner, a built checkout of 5b6495fa,
and a FloatSpec clone holding both pilot commits), it also reproduces the EXT-001E F01 observation without
rewriting any expectation: the historical probes run in `yaml-only` differ
from verification/rlt-ext-001d/expect-5b6495fa.tsv exactly at M2b (Python
exit 0 where 1 is expected, the original validator's optional schema check
silently skipped), and in the running interpreter they equal it.

usage: python3 -I scripts/test-verify-deps.py [--historical RUNNER ORIGINAL FLOATSPEC]
exit:  0 every case as required; 1 a case differs; 2 the test could not run.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import venv

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
results = []


def case(name, ok, detail=""):
    results.append((name, ok, detail))
    print(f"{'PASS' if ok else 'FAIL'} {name}{(': ' + detail) if detail and not ok else ''}")


def mkvenv(base, name):
    d = os.path.join(base, name)
    venv.EnvBuilder(system_site_packages=False, with_pip=False, symlinks=True).create(d)
    py = os.path.join(d, "bin", "python3")
    site = subprocess.check_output([py, "-I", "-c", "import sysconfig; print(sysconfig.get_paths()['purelib'])"],
                                   text=True).strip()
    return py, site


def copy_yaml(site):
    import yaml  # the running interpreter's PyYAML
    import importlib.metadata as md
    src = os.path.dirname(os.path.dirname(yaml.__file__))
    for entry in os.listdir(src):
        low = entry.lower()
        if low in ("yaml", "_yaml") or (low.startswith("pyyaml-") and low.endswith(".dist-info")):
            s, t = os.path.join(src, entry), os.path.join(site, entry)
            (shutil.copytree if os.path.isdir(s) else shutil.copy)(s, t)
    md.version("PyYAML")  # present in the source interpreter


def fake_jsonschema(site, version, validator_accepts_all):
    pkg = os.path.join(site, "jsonschema")
    os.makedirs(pkg)
    body = "def validate(instance, schema, *a, **k):\n    return None\n"
    if validator_accepts_all:
        body += ("class Draft202012Validator:\n"
                 "    def __init__(self, schema, *a, **k): pass\n"
                 "    def validate(self, instance): return None\n"
                 "    def is_valid(self, instance): return True\n")
    open(os.path.join(pkg, "__init__.py"), "w").write(body)
    di = os.path.join(site, f"jsonschema-{version}.dist-info")
    os.makedirs(di)
    open(os.path.join(di, "METADATA"), "w").write(f"Metadata-Version: 2.1\nName: jsonschema\nVersion: {version}\n")


def run(py, args, cwd=ROOT):
    r = subprocess.run([py, "-I"] + args, capture_output=True, text=True, cwd=cwd, timeout=1800)
    return r.returncode, r.stdout + r.stderr


def main(argv):
    hist = None
    if argv[:1] == ["--historical"]:
        if len(argv) != 4:
            print(__doc__)
            return 2
        hist = tuple(os.path.abspath(a) for a in argv[1:4])
    elif argv:
        print(__doc__)
        return 2
    ce = os.path.join(ROOT, "scripts/check-external.py")
    vd = os.path.join(ROOT, "scripts/verify-deps.py")
    pr = os.path.join(ROOT, "scripts/ext-probes.py")
    base = tempfile.mkdtemp(prefix="rlt-deps-")
    try:
        envs = {}
        py, site = mkvenv(base, "empty")
        envs["empty"] = py
        py, site = mkvenv(base, "yaml-only")
        copy_yaml(site)
        envs["yaml-only"] = py
        py, site = mkvenv(base, "old-schema")
        copy_yaml(site)
        fake_jsonschema(site, "3.2.0", False)
        envs["old-schema"] = py
        py, site = mkvenv(base, "broken-schema")
        copy_yaml(site)
        fake_jsonschema(site, "4.26.0", True)
        envs["broken-schema"] = py

        want_ce = {"empty": "PyYAML unavailable", "yaml-only": "jsonschema unavailable",
                   "old-schema": "jsonschema 3.2.0 is incompatible",
                   "broken-schema": "does not refuse a non-conforming instance"}
        for name, py in envs.items():
            code, out = run(py, [vd])
            case(f"verify-deps exits 2 in {name}", code == 2, f"exit {code}: {out[-400:]}")
            code, out = run(py, [ce])
            case(f"check-external.py exits 2 in {name}", code == 2 and want_ce[name] in out,
                 f"exit {code}: {out[-400:]}")
        code, out = run(envs["empty"], [pr, "--repo", ROOT, "--rlt", "/bin/true", "--no-git",
                                         "--expect", os.devnull])
        case("ext-probes.py exits 2 without PyYAML", code == 2 and "PyYAML unavailable" in out,
             f"exit {code}: {out[-400:]}")

        # Controls in the running (pinned) interpreter.
        code, out = run(sys.executable, [vd])
        case("verify-deps exits 0 in the pinned interpreter", code == 0, out[-600:])
        code, out = run(sys.executable, [ce])
        case("check-external.py exits 0 on the committed records", code == 0, out[-600:])

        if hist:
            runner, orig, clone = hist
            hr = os.path.join(runner, "scripts/ext-probes.py")
            exp = os.path.join(runner, "verification/rlt-ext-001d/expect-5b6495fa.tsv")
            args = [hr, "--repo", orig, "--rlt", os.path.join(orig, "target/release/rlt"),
                    "--floatspec", clone, "--expect", exp]
            code, out = run(envs["yaml-only"], args)
            rows = [l.split("\t") for l in out.splitlines() if l and not l.startswith("#")]
            differs = sorted(r[0] for r in rows if len(r) > 6 and r[6].startswith("DIFFERS"))
            m2b = [r for r in rows if r[0] == "M2b"]
            case("historical probes without jsonschema differ exactly at M2b (Python 0, expected 1)",
                 code == 1 and differs == ["M2b"] and m2b and m2b[0][4] == "0",
                 f"exit {code}, differs {differs}: {out[-800:]}")
            code, out = run(sys.executable, args)
            case("historical probes in the pinned interpreter equal expect-5b6495fa.tsv",
                 code == 0, out[-800:])
    finally:
        shutil.rmtree(base, ignore_errors=True)
    bad = [r for r in results if not r[1]]
    print(f"# RESULT {len(results) - len(bad)} of {len(results)} dependency cases as required")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
