#!/usr/bin/env python3
"""RLT-EXT-001: independent cross-check of external verification records.

A second implementation, in Python, of the evidence layer of
`rlt external validate` (cli/src/external.rs). It shares no code with the
Rust validator and uses its own parsers (regular expressions, json):

  1. evidence_root is external/evidence/SLUG/COMMIT with COMMIT = source.commit;
  2. every artifact is a regular file reached without a symbolic link, and its
     bytes hash to the pinned SHA-256;
  3. sha256-list artifacts: every listed hash equals the pinned artifact at
     list_base/PATH;
  4. toolchain: lean-toolchain text and Lake manifest revisions equal the record;
  5. declarations: the record's names, the expected list and the axiom report
     (Lean `#print axioms` output, parsed with the replay gate R6 expression)
     are the same set, each once; each record axiom list equals the report;
     every observed axiom is allowed;
  6. statements: each pinned statement_sha256 equals the SHA-256 of the
     declaration's block in the statement record;
  7. structure: when the jsonschema package is installed, each record
     validates against external/schema/rlt-external-1.schema.json.

With --git CLONE (a local clone that contains the record's commit; read
only, no network): every artifact with git_blob must be that blob at
COMMIT:PATH, and the blob's bytes must hash to the pinned SHA-256. This
binds the vendored bytes to the source commit, which the Rust validator
cannot do offline without git.

It does not re-implement the claim rules (dimension levels, acceptance,
promotion). Exit 0 when every check holds, 1 otherwise.

usage: scripts/check-external.py [--git CLONE] [RECORD ...]
       (default: every external/records/*.yaml)
"""
import hashlib
import json
import os
import re
import stat
import subprocess
import sys

import yaml

try:  # optional: structural schema check when jsonschema is installed
    import jsonschema
except ImportError:
    jsonschema = None

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SCHEMA = json.load(open(os.path.join(ROOT, "external/schema/rlt-external-1.schema.json")))
fails = 0


def fail(rec, msg):
    global fails
    fails += 1
    print(f"FAIL {rec}: {msg}")


def regular(rel):
    """Bytes of a repository-relative regular file with no symlink on the way."""
    parts = rel.split("/")
    if any(p in ("", ".", "..") for p in parts) or rel.startswith("/"):
        raise ValueError(f"{rel}: not a plain relative path")
    cur = ROOT
    for p in parts:
        cur = os.path.join(cur, p)
        st = os.lstat(cur)
        if stat.S_ISLNK(st.st_mode):
            raise ValueError(f"{rel}: symbolic link on the way")
    if not stat.S_ISREG(os.lstat(cur).st_mode):
        raise ValueError(f"{rel}: not a regular file")
    with open(cur, "rb") as f:
        return f.read()


def axiom_report(text):
    pat = r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)"
    reps = re.findall(pat, text, re.S)
    raw = len(re.findall(r"^'[^']+' (?:depends on axioms|does not depend on any axioms)", text, re.M))
    if raw != len(reps):
        raise ValueError(f"parsed {len(reps)} of {raw} axiom reports")
    return [(n, sorted(a.strip() for a in axs.replace("\n", " ").split(",") if a.strip())) for n, axs in reps]


def statement_blocks(text):
    blocks, cur = [], None
    for line in text.splitlines(keepends=True):
        m = re.match(r"^(?:def )?([^\s:]+) : ", line)
        if m:
            blocks.append([m.group(1), line])
        elif blocks:
            blocks[-1][1] += line
        elif line.strip():
            raise ValueError("text before the first statement")
    return blocks


def check(rel, clone):
    rec = yaml.safe_load(regular(rel).decode("utf-8"))
    rid = rec.get("id", rel)
    if jsonschema is not None:
        try:
            jsonschema.validate(rec, SCHEMA)
        except jsonschema.ValidationError as e:
            fail(rid, f"schema: {e.message} at {list(e.absolute_path)}")
    commit = str(rec["source"]["commit"])
    root = rec["evidence_root"]
    parts = root.split("/")
    if parts[:2] != ["external", "evidence"] or len(parts) != 4 or parts[3] != commit:
        fail(rid, f"evidence_root {root} does not name source.commit {commit}")
    arts, actual, data = {}, {}, {}
    for a in rec.get("artifacts") or []:
        arts[a["id"]] = a
        try:
            b = regular(f"{root}/{a['path']}")
        except (OSError, ValueError) as e:
            fail(rid, f"artifact {a['id']}: {e}")
            continue
        data[a["id"]] = b
        actual[a["id"]] = hashlib.sha256(b).hexdigest()
        if actual[a["id"]] != a["sha256"]:
            fail(rid, f"artifact {a['id']}: sha256 {actual[a['id']]} != pinned {a['sha256']}")
        if clone and a.get("git_blob"):
            try:
                blob = subprocess.check_output(
                    ["git", "-C", clone, "rev-parse", f"{commit}:{a['path']}"], text=True,
                    stderr=subprocess.DEVNULL).strip()
                gb = subprocess.check_output(["git", "-C", clone, "cat-file", "blob", blob])
            except subprocess.CalledProcessError:
                fail(rid, f"artifact {a['id']}: {a['path']} not found at {commit} in {clone}")
                continue
            if blob != a["git_blob"]:
                fail(rid, f"artifact {a['id']}: git blob {blob} != recorded {a['git_blob']}")
            if hashlib.sha256(gb).hexdigest() != a["sha256"]:
                fail(rid, f"artifact {a['id']}: blob bytes at {commit} differ from the pinned sha256")
    by_path = {a["path"]: i for i, a in arts.items()}
    for i, a in arts.items():
        if a["role"] != "sha256-list" or i not in data:
            continue
        base = a.get("list_base", ".")
        for line in data[i].decode().splitlines():
            if not line.strip():
                continue
            m = re.fullmatch(r"([0-9a-f]{64})[ ][ *](.+)", line)
            if not m:
                fail(rid, f"{i}: unparsed line {line!r}")
                continue
            p = m.group(2) if base == "." else f"{base}/{m.group(2)}"
            j = by_path.get(p)
            if j is None:
                fail(rid, f"{i}: {p} is not pinned")
            elif actual.get(j) != m.group(1):
                fail(rid, f"{i}: listed {m.group(1)} for {p}; artifact has {actual.get(j)}")
    tc = rec.get("toolchain")
    if tc:
        if tc.get("lean") and tc.get("toolchain_artifact") in data:
            if data[tc["toolchain_artifact"]].decode().strip() != tc["lean"]:
                fail(rid, "lean-toolchain differs from toolchain.lean")
        if tc.get("dependencies") and tc.get("manifest_artifact") in data:
            got = {p["name"]: p["rev"] for p in json.loads(data[tc["manifest_artifact"]])["packages"]}
            want = {d["name"]: str(d["rev"]) for d in tc["dependencies"]}
            if got != want:
                fail(rid, "dependency revisions differ from the Lake manifest")
    d = rec.get("declarations")
    if d:
        items = d["items"]
        names = [x["name"] for x in items]
        if len(set(names)) != len(names):
            fail(rid, "duplicate declaration in the record")
        if d.get("expected_artifact") in data:
            exp = [l.strip() for l in data[d["expected_artifact"]].decode().splitlines()
                   if l.strip() and not l.startswith("#")]
            if len(set(exp)) != len(exp) or set(exp) != set(names):
                fail(rid, "expected list and record differ (or the list repeats a name)")
        if d.get("axiom_report_artifact") in data:
            try:
                rep = axiom_report(data[d["axiom_report_artifact"]].decode())
            except ValueError as e:
                fail(rid, str(e))
                rep = []
            rn = [n for n, _ in rep]
            if len(set(rn)) != len(rn) or set(rn) != set(names):
                fail(rid, "axiom report and record name different sets (or repeat a name)")
            allowed = set(d["allowed_axioms"])
            repd = dict(rep)
            for x in items:
                obs = repd.get(x["name"])
                if obs is None:
                    continue
                if x.get("axioms") is not None and sorted(x["axioms"]) != obs:
                    fail(rid, f"{x['name']}: record axioms {x['axioms']} != report {obs}")
                if set(obs) - allowed:
                    fail(rid, f"{x['name']}: disallowed axioms {sorted(set(obs) - allowed)}")
        if d.get("statement_artifact") in data:
            blocks = statement_blocks(data[d["statement_artifact"]].decode("utf-8"))
            for x in items:
                h = x.get("statement_sha256")
                if not h:
                    continue
                bs = [b for n, b in blocks if n == x["name"]]
                if len(bs) != 1 or hashlib.sha256(bs[0].encode("utf-8")).hexdigest() != h:
                    fail(rid, f"{x['name']}: statement block does not hash to the pin")
    return rid


def main(argv):
    clone = None
    if argv[:1] == ["--git"]:
        if len(argv) < 2:
            print(__doc__)
            return 2
        clone, argv = argv[1], argv[2:]
    recs = argv or sorted(f"external/records/{n}" for n in os.listdir(os.path.join(ROOT, "external/records")))
    for r in recs:
        before = fails
        rid = check(r, clone)
        if fails == before:
            print(f"PASS {rid}: evidence layer agrees{' (git blobs bound to the commit)' if clone else ''}")
    print(f"RESULT {'all checks hold' if fails == 0 else f'{fails} failure(s)'}")
    return 0 if fails == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
