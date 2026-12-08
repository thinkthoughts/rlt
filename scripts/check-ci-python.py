#!/usr/bin/env python3
"""RLT-EXT-001H (H01): CI integration check for the verification Python.

Static part (always): reads .github/workflows/ci.yml and requires, in the
`check` job, in this order:
  1. actions/setup-python provisioning CPython "3.13";
  2. a step creating a fresh virtual environment from python3.13, installing
     verification/rlt-ext-001f/requirements-verify.txt with
     `--require-hashes --only-binary=:all:`, and putting the environment's
     bin/ first on GITHUB_PATH;
  3. a step running `python3 -I scripts/verify-deps.py` (fail closed);
  4. the step running `scripts/verify.sh`;
and no unpinned `pip install` anywhere in the job (the H01 defect was an
unpinned `pip install pyyaml` against the runner's system Python).

Runtime part (unless --static-only): the interpreter running this script is
CPython 3.13 inside a virtual environment, and `python3` on PATH (what
scripts/verify.sh and the Rust tests' `Command::new("python3")` start) is
that same interpreter.

usage: python3 -I scripts/check-ci-python.py [--static-only] [--workflow FILE]
exit:  0 every requirement holds; 1 a requirement fails; 2 cannot run.
"""
import os
import platform
import re
import shutil
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
REQS = "verification/rlt-ext-001f/requirements-verify.txt"


def static(path):
    try:
        import yaml
    except ImportError as e:
        print(f"ERROR PyYAML unavailable ({e})")
        sys.exit(2)
    wf = yaml.safe_load(open(path, encoding="utf-8"))
    steps = wf["jobs"]["check"]["steps"]
    problems = []

    def find(pred):
        return next((i for i, s in enumerate(steps) if pred(s)), None)

    run = lambda s: s.get("run", "") or ""
    setup = find(lambda s: str(s.get("uses", "")).startswith("actions/setup-python@")
                 and str((s.get("with") or {}).get("python-version")) == "3.13")
    install = find(lambda s: "python3.13 -m venv" in run(s) and "--require-hashes" in run(s)
                   and "--only-binary=:all:" in run(s) and f"-r {REQS}" in run(s)
                   and "GITHUB_PATH" in run(s))
    preflight = find(lambda s: re.search(r"python3 -I scripts/verify-deps\.py", run(s)))
    verify = find(lambda s: "scripts/verify.sh" in run(s))
    first_py = find(lambda s: re.search(r"\bpython3?\b", run(s)) and "python3.13 -m venv" not in run(s))
    for name, i in (("setup-python 3.13", setup), ("hash-pinned venv install", install),
                    ("verify-deps preflight", preflight), ("scripts/verify.sh", verify)):
        print(f"{'ok' if i is not None else 'MISSING'} {name}{'' if i is None else f' (step {i + 1})'}")
        if i is None:
            problems.append(f"{name} absent")
    if None not in (setup, install, preflight, verify):
        if not setup < install < preflight < verify:
            problems.append("order must be setup-python < install < preflight < verify.sh")
        if first_py is not None and first_py < install:
            problems.append(f"step {first_py + 1} runs Python before the pinned environment exists")
    for i, s in enumerate(steps):
        for line in run(s).splitlines():
            if re.search(r"\bpip3?\s+install\b", line) and "--require-hashes" not in line:
                problems.append(f"step {i + 1}: unpinned `{line.strip()}`")
    return problems


def runtime():
    problems = []
    exe = os.path.realpath(sys.executable)
    on_path = shutil.which("python3")
    print(f"interpreter {sys.executable} ({platform.python_implementation()} {platform.python_version()})")
    print(f"python3 on PATH {on_path}")
    if platform.python_implementation() != "CPython" or sys.version_info[:2] != (3, 13):
        problems.append("the interpreter is not CPython 3.13")
    if sys.prefix == sys.base_prefix:
        problems.append("the interpreter is not inside a virtual environment")
    if on_path is None or os.path.dirname(os.path.abspath(on_path)) != os.path.dirname(os.path.abspath(sys.executable)):
        problems.append("python3 on PATH is not the provisioned interpreter")
    elif os.path.realpath(on_path) != exe:
        problems.append("python3 on PATH resolves to another interpreter")
    return problems


def main(argv):
    wf, static_only = os.path.join(ROOT, ".github/workflows/ci.yml"), False
    it = iter(argv)
    for a in it:
        if a == "--static-only":
            static_only = True
        elif a == "--workflow":
            wf = next(it, None)
            if wf is None:
                print(__doc__)
                return 2
        else:
            print(__doc__)
            return 2
    problems = static(wf)
    if not static_only:
        problems += runtime()
    for p in problems:
        print(f"problem {p}")
    print(f"# RESULT {'CI provisions and uses the pinned verification Python' if not problems else 'CI PYTHON PROVISIONING CHECK FAILED'}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
