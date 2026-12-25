#!/usr/bin/env python3
"""RLT-EXT-001F F01: mandatory dependency preflight for external-registry
verification.

Checks the interpreter that runs it (run it with the same `python3 -I` the
verification uses) against the pinned specification
verification/rlt-ext-001f/requirements-verify.txt:

  * CPython, 3.13 series;
  * every pinned distribution installed at exactly its pinned version;
  * the two direct dependencies import and work: PyYAML parses a document,
    and jsonschema's Draft 2020-12 validator refuses a non-conforming
    instance (a validator that accepts everything would pass a version
    check yet validate nothing).

It records interpreter identity and dependency versions, one `key value`
line each, to stdout and, with --record, to a file.

usage: python3 -I scripts/verify-deps.py [--spec FILE] [--record OUT]
exit:  0 every mandatory dependency present, pinned and working;
       2 an interpreter mismatch, a dependency absent, at another version,
         or not working (verification cannot run; fail closed).
"""
import importlib
import importlib.metadata as md
import os
import platform
import re
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SPEC = os.path.join(ROOT, "verification/rlt-ext-001f/requirements-verify.txt")
PYTHON_SERIES = (3, 13)


def norm(name):
    return re.sub(r"[-_.]+", "-", name).lower()


def read_spec(path):
    pins = []
    for line in open(path, encoding="utf-8"):
        line = line.strip()
        if not line or line.startswith("#") or line.startswith("--hash"):
            continue
        m = re.fullmatch(r"([A-Za-z0-9][A-Za-z0-9._-]*)==([0-9][0-9A-Za-z.+-]*)(?:\s*\\)?", line)
        if not m:
            raise ValueError(f"{path}: unparsed line {line!r}")
        pins.append((m.group(1), m.group(2)))
    if not pins:
        raise ValueError(f"{path}: no pins")
    return pins


def smoke():
    """Exercise the direct dependencies; return a list of problems."""
    problems = []
    try:
        yaml = importlib.import_module("yaml")
        if yaml.safe_load("a: [1, 2]\n") != {"a": [1, 2]}:
            problems.append("PyYAML: safe_load returned the wrong value")
    except Exception as e:  # import error or broken module alike
        problems.append(f"PyYAML: {type(e).__name__}: {e}")
    try:
        js = importlib.import_module("jsonschema")
        v = js.Draft202012Validator({"type": "object", "required": ["x"],
                                     "properties": {"x": {"type": "string", "pattern": "^a$"}}})
        if not v.is_valid({"x": "a"}):
            problems.append("jsonschema: refuses a conforming instance")
        if v.is_valid({"x": "b"}) or v.is_valid({}):
            problems.append("jsonschema: accepts a non-conforming instance")
    except Exception as e:
        problems.append(f"jsonschema: {type(e).__name__}: {e}")
    return problems


def main(argv):
    spec, record = SPEC, None
    it = iter(argv)
    for a in it:
        if a == "--spec":
            spec = next(it, None)
        elif a == "--record":
            record = next(it, None)
        else:
            print(__doc__)
            return 2
        if spec is None or (a == "--record" and record is None):
            print(__doc__)
            return 2
    lines = [
        "# rlt-verify-deps/1",
        f"interpreter.executable {sys.executable}",
        f"interpreter.implementation {platform.python_implementation()}",
        f"interpreter.version {platform.python_version()}",
        f"interpreter.isolated {int(sys.flags.isolated)}",
        f"interpreter.platform {platform.platform()}",
        f"spec {os.path.relpath(spec, ROOT)}",
    ]
    problems = []
    if platform.python_implementation() != "CPython" or sys.version_info[:2] != PYTHON_SERIES:
        problems.append(f"interpreter {platform.python_implementation()} {platform.python_version()}; "
                        f"required CPython {PYTHON_SERIES[0]}.{PYTHON_SERIES[1]}.x")
    try:
        pins = read_spec(spec)
    except (OSError, ValueError) as e:
        print(f"ERROR {e}")
        return 2
    for name, want in pins:
        try:
            got = md.version(name)
        except md.PackageNotFoundError:
            got = None
        lines.append(f"dependency {norm(name)} pinned {want} installed {got or 'ABSENT'}")
        if got is None:
            problems.append(f"{name} {want} is absent")
        elif got != want:
            problems.append(f"{name} is {got}; pinned {want}")
    problems += smoke()
    for p in problems:
        lines.append(f"problem {p}")
    lines.append(f"# RESULT {'mandatory dependencies present, pinned and working' if not problems else 'MANDATORY DEPENDENCY PREFLIGHT FAILED'}")
    text = "\n".join(lines) + "\n"
    if record:
        open(record, "w", encoding="utf-8").write(text)
    sys.stdout.write(text)
    return 0 if not problems else 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
