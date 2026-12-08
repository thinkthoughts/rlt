#!/usr/bin/env python3
"""RLT-EXT-001D/001F: independent cross-check of external verification records.

A second implementation, in Python, of `rlt external validate`
(cli/src/external.rs, record format rlt-external/2). It shares no code with
the Rust validator. Its own parts:

  * a YAML 1.2 core-schema loader (as yaml-rust2 resolves scalars) that
    refuses duplicate keys, anchors, aliases and tags;
  * a JSON-schema walker enforcing external/schema/rlt-external-2.schema.json
    (properties, required, additionalProperties, enum, const, pattern, not,
    minItems, $ref), and the `jsonschema` package's Draft 2020-12 validator
    on the same schema. PyYAML and jsonschema are mandatory (RLT-EXT-001F
    F01): either one absent or incompatible exits 2 before any record is
    read, never a silent skip;
  * the registry: external/registry.yaml must hash to the pin compiled into
    cli/src/external.rs (PINNED_EXTERNAL_REGISTRY_SHA);
  * evidence checks run whenever their evidence is pinned, whatever level a
    gate claims: artifact hashes, sha256 lists, toolchain and Lake revisions,
    declaration set, registry axiom policy, statement hashes and coverage,
    replay transcripts and separately stored regenerated files;
  * identity: id = ext.<slug>.<spec>, file name, registered repository and
    upstream, evidence root, unique ids across external/records/;
  * claims: registry tool requirements, void/pass consistency, gate roles,
    independence, levels, dimension floors, statement fidelity, registry
    acceptance policy, upstream maintainer states;
  * RLT-EXT-001F: an acceptance authority's trust root (none is implemented,
    so `accepted` is refused as a status: F04); level-scoped tool
    requirements, and at `reproduced` every declared tool reported by the
    replay transcript's `rlt-replay: tool NAME VERSION` lines (F05).

With --git CLONE (a local clone holding the commit and its history back to
the baseline; read only, no network):
  * the clone's remote.origin.url is the record's source.repository;
  * the baseline commit is an ancestor of the source commit (a shallow
    boundary at the source commit fails closed);
  * every artifact with git_blob is that blob at COMMIT:PATH, and the blob's
    bytes hash to the pinned SHA-256.

It classifies nothing: every failed rule is printed, and the exit status is
0 when every rule holds, 1 when any fails, 2 when the cross-check itself
cannot run (missing registry pin, unreadable schema, bad arguments).

usage: scripts/check-external.py [--git CLONE] [RECORD ...]
       (default: every external/records/*.yaml)
"""
import hashlib
import importlib
import importlib.metadata
import json
import os
import re
import stat
import subprocess
import sys

# Mandatory dependencies (RLT-EXT-001F F01). Pinned versions:
# verification/rlt-ext-001f/requirements-verify.txt (preflight:
# scripts/verify-deps.py). Here, compatibility: a module that is absent, older
# than the minimum, or lacks the API the cross-check uses stops the
# cross-check with exit 2 ("could not run") before any record is read.
MANDATORY = (("yaml", "PyYAML", (6, 0)), ("jsonschema", "jsonschema", (4, 18)))


def _require():
    mods = {}
    for mod, dist, minimum in MANDATORY:
        try:
            mods[mod] = importlib.import_module(mod)
            ver = importlib.metadata.version(dist)
        except (ImportError, importlib.metadata.PackageNotFoundError) as e:
            print(f"ERROR mandatory dependency {dist} unavailable ({type(e).__name__}: {e}); "
                  "install verification/rlt-ext-001f/requirements-verify.txt")
            sys.exit(2)
        nums = tuple(int(x) for x in re.findall(r"\d+", ver)[:2])
        if nums < minimum:
            print(f"ERROR mandatory dependency {dist} {ver} is incompatible "
                  f"(at least {'.'.join(map(str, minimum))} required); "
                  "install verification/rlt-ext-001f/requirements-verify.txt")
            sys.exit(2)
    try:
        probe = mods["jsonschema"].Draft202012Validator({"type": "string", "pattern": "^a$"})
        working = probe.is_valid("a") and not probe.is_valid("b") and not probe.is_valid(1)
    except Exception as e:  # missing API or a broken implementation alike
        working, e_text = False, f"{type(e).__name__}: {e}"
    else:
        e_text = "its Draft 2020-12 validator does not refuse a non-conforming instance"
    if not working:
        print(f"ERROR mandatory dependency jsonschema is incompatible ({e_text})")
        sys.exit(2)
    return mods["yaml"], mods["jsonschema"]


yaml, jsonschema = _require()

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
TRANSCRIPT = "rlt-replay-transcript/1"
LEVELS = ["reported", "committed", "rechecked", "reproduced"]
RECHECKABLE = {"source-identity", "toolchain-pins", "declaration-set", "axiom-policy", "statement-record"}
BASIS_KINDS = {
    "written_specification": {"specification"},
    "formal_statement": {"statement-record", "declaration-set"},
    "proof_kernel_verification": {"build", "replay", "axiom-policy", "reference-comparison"},
    "executable_reproduction": {"replay", "reference-comparison"},
    "implementation_correspondence": {"implementation-correspondence"},
}
fails = 0


class Fatal(Exception):
    pass


def fail(rec, msg):
    global fails
    fails += 1
    print(f"FAIL {rec}: {msg}")


# ---------------------------------------------------------------------------
# YAML 1.2 core schema, strict.

class Core12Loader(yaml.SafeLoader):
    pass


Core12Loader.yaml_implicit_resolvers = {}
for _tag, _rx, _first in [
    ("tag:yaml.org,2002:bool", r"^(?:true|True|TRUE|false|False|FALSE)$", "tTfF"),
    ("tag:yaml.org,2002:null", r"^(?:~|null|Null|NULL|)$", ["~", "n", "N", ""]),
    ("tag:yaml.org,2002:int", r"^(?:[-+]?[0-9]+|0o[0-7]+|0x[0-9a-fA-F]+)$", "-+0123456789"),
    ("tag:yaml.org,2002:float",
     r"^(?:[-+]?(?:\.[0-9]+|[0-9]+(?:\.[0-9]*)?)(?:[eE][-+]?[0-9]+)?|[-+]?\.(?:inf|Inf|INF)|\.(?:nan|NaN|NAN))$",
     "-+.0123456789"),
]:
    Core12Loader.add_implicit_resolver(_tag, re.compile(_rx), list(_first))


def _mapping(loader, node, deep=False):
    seen = set()
    for k, _ in node.value:
        key = loader.construct_object(k, deep=deep)
        if key in seen:
            raise Fatal(f"duplicated key {key!r} at line {k.start_mark.line + 1}")
        seen.add(key)
    return loader.construct_mapping(node, deep=deep)


Core12Loader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, _mapping)
Core12Loader.add_constructor("tag:yaml.org,2002:bool", lambda l, n: l.construct_scalar(n).lower() == "true")
Core12Loader.add_constructor("tag:yaml.org,2002:int", lambda l, n: int(l.construct_scalar(n), 0))
Core12Loader.add_constructor("tag:yaml.org,2002:float", lambda l, n: float(l.construct_scalar(n).lstrip(".")
                                                                           if "inf" in l.construct_scalar(n).lower() else l.construct_scalar(n)))


def load_strict(text):
    for ev in yaml.parse(text, Loader=Core12Loader):
        if isinstance(ev, yaml.AliasEvent) or getattr(ev, "anchor", None):
            raise Fatal("YAML anchors and aliases are refused")
        if getattr(ev, "tag", None) is not None:
            raise Fatal(f"YAML tag {ev.tag} is refused")
    docs = list(yaml.load_all(text, Loader=Core12Loader))
    if len(docs) != 1:
        raise Fatal("exactly one YAML document is required")
    return docs[0]


# ---------------------------------------------------------------------------
# Schema walker.

def walk(schema, defs, node, path, errs):
    if "$ref" in schema:
        schema = defs[schema["$ref"].split("/")[-1]]
    if "const" in schema and node != schema["const"]:
        errs.append(f"{path}: must be {schema['const']!r}")
        return
    if "enum" in schema and node not in schema["enum"]:
        errs.append(f"{path}: {node!r} is not one of {schema['enum']}")
        return
    t = schema.get("type")
    if t == "object":
        if not isinstance(node, dict):
            errs.append(f"{path}: expected a mapping")
            return
        props = schema.get("properties", {})
        for k in node:
            if not isinstance(k, str) or (schema.get("additionalProperties") is False and k not in props):
                errs.append(f"{path}: unknown field {k!r}")
        for k in schema.get("required", []):
            if k not in node:
                errs.append(f"{path}: required field {k!r} is absent")
        for k, v in node.items():
            if k in props:
                walk(props[k], defs, v, f"{path}.{k}", errs)
    elif t == "array":
        if not isinstance(node, list):
            errs.append(f"{path}: expected a list")
            return
        if len(node) < schema.get("minItems", 0):
            errs.append(f"{path}: needs at least {schema['minItems']} item(s)")
        for i, v in enumerate(node):
            walk(schema.get("items", {}), defs, v, f"{path}[{i}]", errs)
    elif t == "string":
        if not isinstance(node, str):
            errs.append(f"{path}: expected a string, got {type(node).__name__}")
            return
        if len(node) < schema.get("minLength", 0):
            errs.append(f"{path}: empty")
        if "pattern" in schema and not re.search(schema["pattern"], node):
            errs.append(f"{path}: {node!r} does not match {schema['pattern']}")
        if "not" in schema and re.search(schema["not"]["pattern"], node):
            errs.append(f"{path}: {node!r} matches the refused pattern {schema['not']['pattern']}")
    elif t == "boolean":
        if not isinstance(node, bool):
            errs.append(f"{path}: expected true or false")


# ---------------------------------------------------------------------------
# Files.

def plain(rel):
    return (bool(rel) and not rel.startswith("/") and "\\" not in rel
            and not any(ord(c) < 32 for c in rel)
            and all(p not in ("", ".", "..") for p in rel.split("/")))


def regular(rel):
    """Bytes of a repository-relative regular file with no symlink on the way."""
    if not plain(rel):
        raise ValueError(f"{rel}: not a plain relative path")
    cur = ROOT
    for p in rel.split("/"):
        cur = os.path.join(cur, p)
        if stat.S_ISLNK(os.lstat(cur).st_mode):
            raise ValueError(f"{rel}: symbolic link on the way")
    if not stat.S_ISREG(os.lstat(cur).st_mode):
        raise ValueError(f"{rel}: not a regular file")
    with open(cur, "rb") as f:
        return f.read()


def sha(b):
    return hashlib.sha256(b).hexdigest()


def same_repo(a, b):
    n = lambda s: re.sub(r"/*$", "", re.sub(r"\.git/*$", "", s.rstrip("/"))).lower()
    return n(a) == n(b)


# ---------------------------------------------------------------------------
# Evidence grammars (own implementations).

AX_RE = re.compile(r"^'(.+?)' (?:depends on axioms: \[([^\]]*)\]|does not depend on any axioms)$", re.S)


def axiom_report(text):
    entries = []
    for i, line in enumerate(text.split("\n")):
        if line.startswith("'"):
            entries.append(line)
        elif entries:
            entries[-1] += " " + line.strip()
        elif line.strip():
            raise ValueError(f"line {i + 1}: text before the first axiom report")
    out = []
    for e in entries:
        m = AX_RE.match(e.rstrip())
        if not m or re.search(r"\s", m.group(1)):
            raise ValueError(f"unparsed axiom report {e.rstrip()!r}")
        axs = [a.strip() for a in (m.group(2) or "").split(",") if a.strip()]
        if m.group(2) is not None and not axs:
            raise ValueError(f"empty axiom list {e!r}")
        out.append((m.group(1), sorted(axs)))
    return out


def statement_blocks(text):
    blocks = []
    for line in text.splitlines(keepends=True):
        m = re.match(r"^(?:def )?([^\s:]+) : ", line)
        if m:
            blocks.append([m.group(1), line])
        elif blocks:
            blocks[-1][1] += line
        elif line.strip():
            raise ValueError("text before the first statement")
    return blocks


def transcript(text):
    lines = text.split("\n")
    if not lines or lines[0] != TRANSCRIPT:
        raise ValueError(f"first line is not {TRANSCRIPT}")
    t = {"deps": [], "regen": [], "tools": {}}
    for line in lines[1:]:
        if not line.startswith("rlt-replay: "):
            continue
        k, _, v = line[len("rlt-replay: "):].partition(" ")
        if k in ("source-repository", "source-commit", "toolchain", "exit"):
            if k in t:
                raise ValueError(f"field {k} twice")
            t[k] = v
        elif k == "dependency":
            n, _, r = v.partition(" ")
            t["deps"].append((n, r))
        elif k == "tool":  # RLT-EXT-001F F05
            n, _, ver = v.partition(" ")
            if not re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9._-]*[A-Za-z0-9])?", n) or not ver.strip():
                raise ValueError(f"unparsed tool {v!r}")
            if n in t["tools"]:
                raise ValueError(f"tool {n} twice")
            t["tools"][n] = ver
        elif k == "regenerated":
            h, sep, p = v.partition("  ")
            if not sep or not re.fullmatch(r"[0-9a-f]{64}", h) or not plain(p):
                raise ValueError(f"unparsed regenerated {v!r}")
            t["regen"].append((p, h))
        else:
            raise ValueError(f"unknown field {k}")
    return t


# ---------------------------------------------------------------------------
# The registry.

def load_registry():
    src = regular("cli/src/external.rs").decode()
    m = re.search(r'PINNED_EXTERNAL_REGISTRY_SHA: &str =\s*"([0-9a-f]{64})"', src)
    if not m:
        raise Fatal("cli/src/external.rs: PINNED_EXTERNAL_REGISTRY_SHA not found")
    b = regular("external/registry.yaml")
    if sha(b) != m.group(1):
        raise Fatal(f"external/registry.yaml has SHA-256 {sha(b)}; the binary pins {m.group(1)}")
    reg = load_strict(b.decode())
    if reg.get("format") != "rlt-external-registry/1":
        raise Fatal("external/registry.yaml: unknown format")
    # RLT-EXT-001F F04: every authority states its trust root; none is
    # implemented, so `none` is the only admissible value.
    for p in reg.get("acceptance_policies", []):
        if set(p) != {"authority", "requires", "trust_root"}:
            raise Fatal("external/registry.yaml: acceptance_policies[] keys are authority, requires, trust_root")
        if p["trust_root"] != "none":
            raise Fatal(f"external/registry.yaml: trust root {p['trust_root']!r} is not implemented")
    # RLT-EXT-001F F05: tool requirements may be limited to levels.
    for t in reg.get("tool_requirements", []):
        if not set(t) <= {"kind", "tools", "min_tools", "levels"} or \
                not {"kind", "tools", "min_tools"} <= set(t):
            raise Fatal("external/registry.yaml: tool_requirements[] keys are kind, tools, min_tools[, levels]")
        if "levels" in t and (not t["levels"] or not set(t["levels"]) <= set(LEVELS)):
            raise Fatal("external/registry.yaml: tool_requirements[].levels lists known levels")
    return reg


# ---------------------------------------------------------------------------
# One record.

def check(rel, clone, reg, schema, all_ids):
    rid = rel
    try:
        rec = load_strict(regular(rel).decode("utf-8"))
    except (OSError, ValueError, Fatal, yaml.YAMLError) as e:
        fail(rid, f"record: {e}")
        return
    if not isinstance(rec, dict):
        fail(rid, "record is not a mapping")
        return
    rid = rec.get("id", rel)
    errs = []
    walk(schema, schema["$defs"], rec, "record", errs)
    for e in errs:
        fail(rid, f"schema: {e}")
    if errs:
        return
    try:
        jsonschema.Draft202012Validator(schema).validate(rec)
    except Exception as e:  # jsonschema.ValidationError and schema errors alike
        fail(rid, f"jsonschema: {getattr(e, 'message', e)}")

    # Identity (H3).
    commit = rec["source"]["commit"]
    m = re.fullmatch(r"ext\.([a-z0-9][a-z0-9_-]*)\.(.+)", rec["id"])
    if not m:
        fail(rid, "id is not ext.<slug>.<spec>")
        return
    slug, spec = m.groups()
    if spec != rec["research_spec"]["id"].lower():
        fail(rid, f"id names {spec}; research_spec.id is {rec['research_spec']['id']}")
    if rel != f"external/records/{slug}-{spec}.yaml":
        fail(rid, f"id requires external/records/{slug}-{spec}.yaml")
    if all_ids.count(rec["id"]) > 1:
        fail(rid, "record id used by more than one record")
    src = [s for s in reg["sources"] if s["slug"] == slug]
    if not src:
        fail(rid, f"slug {slug} is not registered")
    else:
        if not same_repo(rec["source"]["repository"], src[0]["repository"]):
            fail(rid, "source.repository is not the registered repository")
        b = rec["source"].get("baseline")
        if b and not same_repo(b["repository"], src[0]["upstream"]):
            fail(rid, "baseline repository is not the registered upstream")
    root = rec["evidence_root"]
    if root != f"external/evidence/{slug}/{commit}":
        fail(rid, f"evidence_root {root} is not external/evidence/{slug}/{commit}")
    if rec["rlt_authority"] != "external-evidence-only":
        fail(rid, "rlt_authority is not external-evidence-only")
    if rec["provenance"]["authenticated"] is not False:
        fail(rid, "authenticated provenance is claimed without a mechanism")

    # Artifacts.
    arts, actual, data = {}, {}, {}
    for a in rec["artifacts"]:
        if a["id"] in arts:
            fail(rid, f"duplicate artifact id {a['id']}")
        arts[a["id"]] = a
        try:
            b = regular(f"{root}/{a['path']}")
        except (OSError, ValueError) as e:
            fail(rid, f"artifact {a['id']}: {e}")
            continue
        actual[a["id"]] = sha(b)
        if actual[a["id"]] != a["sha256"]:
            fail(rid, f"artifact {a['id']}: sha256 {actual[a['id']]} != pinned {a['sha256']}")
        else:
            data[a["id"]] = b
        if clone and a.get("git_blob"):
            try:
                blob = subprocess.check_output(["git", "-C", clone, "rev-parse", f"{commit}:{a['path']}"],
                                               text=True, stderr=subprocess.DEVNULL).strip()
                gb = subprocess.check_output(["git", "-C", clone, "cat-file", "blob", blob])
            except subprocess.CalledProcessError:
                fail(rid, f"artifact {a['id']}: {a['path']} not found at {commit} in the clone")
                continue
            if blob != a["git_blob"]:
                fail(rid, f"artifact {a['id']}: git blob {blob} != recorded {a['git_blob']}")
            if sha(gb) != a["sha256"]:
                fail(rid, f"artifact {a['id']}: blob bytes at {commit} differ from the pinned sha256")
    by_path = {a["path"]: i for i, a in arts.items()}
    checks = {}

    # sha256 lists.
    for i, a in arts.items():
        if a["role"] != "sha256-list" or i not in data:
            continue
        base, complete = a.get("list_base", "."), True
        for line in data[i].decode().splitlines():
            if not line.strip():
                continue
            mm = re.fullmatch(r"([0-9a-f]{64})(?:  | \*)(.+)", line)
            if not mm:
                fail(rid, f"{i}: unparsed line {line!r}")
                continue
            p = mm.group(2) if base == "." else f"{base}/{mm.group(2)}"
            j = by_path.get(p)
            if j is None or j not in actual:
                complete = False
            elif actual[j] != mm.group(1):
                fail(rid, f"{i}: listed {mm.group(1)} for {p}; artifact has {actual[j]}")
        checks[f"sha256-list {i}"] = complete

    # Toolchain.
    tc = rec.get("toolchain")
    if tc:
        ok = bool(tc.get("lean") and tc.get("toolchain_artifact") in data)
        if ok and data[tc["toolchain_artifact"]].decode().strip() != tc["lean"]:
            fail(rid, "lean-toolchain differs from toolchain.lean")
        if tc.get("dependencies"):
            if tc.get("manifest_artifact") in data:
                got = {p["name"]: p["rev"] for p in json.loads(data[tc["manifest_artifact"]])["packages"]}
                if got != {d["name"]: d["rev"] for d in tc["dependencies"]}:
                    fail(rid, "dependency revisions differ from the Lake manifest")
            else:
                ok = False
        checks["toolchain"] = ok

    # Declarations, registry axiom policy, statements (always: B1, B4, M1).
    d = rec.get("declarations")
    coverage_gap = False
    if d:
        items = d["items"]
        names = [x["name"] for x in items]
        if len(set(names)) != len(names):
            fail(rid, "duplicate declaration in the record")
        pol = [p for p in reg["axiom_policies"] if p["id"] == d["axiom_policy"]]
        if not pol:
            fail(rid, f"axiom policy {d['axiom_policy']} is not registered")
            effective = set()
        else:
            effective = set(pol[0]["axioms"])
            if "allowed_axioms" in d:
                extra = set(d["allowed_axioms"]) - effective
                if extra:
                    fail(rid, f"allowed_axioms {sorted(extra)} expand the registered policy")
                effective &= set(d["allowed_axioms"])
        for a in d.get("allowed_axioms", []):
            if a in reg["always_refused_axioms"]:
                fail(rid, f"{a} is refused under every policy")
        parts = 0
        if d.get("expected_artifact") in data:
            parts += 1
            exp = [l.strip() for l in data[d["expected_artifact"]].decode().splitlines()
                   if l.strip() and not l.strip().startswith("#")]
            if len(set(exp)) != len(exp) or set(exp) != set(names):
                fail(rid, "expected list and record differ (or the list repeats a name)")
        rep = None
        if d.get("axiom_report_artifact") in data:
            try:
                rep = axiom_report(data[d["axiom_report_artifact"]].decode())
                parts += 1
            except ValueError as e:
                fail(rid, f"axiom report: {e}")
        checks["declaration-set"] = parts == 2
        checks["axiom-policy"] = rep is not None
        if rep is not None:
            rn = [n for n, _ in rep]
            if len(set(rn)) != len(rn) or set(rn) != set(names):
                fail(rid, "axiom report and record name different sets (or repeat a name)")
            fail_only = (all(g["result"] == "fail" for g in rec["gates"] if g["kind"] == "axiom-policy")
                         and rec["dimensions"]["proof_kernel_verification"]["status"] == "not-claimed")
            repd = dict(rep)
            for x in items:
                obs = repd.get(x["name"])
                if obs is None:
                    continue
                if "axioms" not in x:
                    checks["axiom-policy"] = False
                elif sorted(x["axioms"]) != obs:
                    fail(rid, f"{x['name']}: record axioms {x['axioms']} != report {obs}")
                if set(obs) - effective and not fail_only:
                    fail(rid, f"{x['name']}: axioms {sorted(set(obs) - effective)} outside the policy")
        checks["statement-record"] = False
        if d.get("statement_artifact") in data:
            checks["statement-record"] = True
            blocks = statement_blocks(data[d["statement_artifact"]].decode("utf-8"))
            for x in items:
                h = x.get("statement_sha256")
                if not h:
                    coverage_gap = True
                    continue
                bs = [b for n, b in blocks if n == x["name"]]
                if len(bs) != 1 or sha(bs[0].encode("utf-8")) != h:
                    fail(rid, f"{x['name']}: statement block does not hash to the pin")
        elif items:
            coverage_gap = True

    # Replays (B3).
    reproduced = set()
    replay_tools = {}
    for p in rec.get("replays", []):
        before = fails
        want = f"external/replays/{rec['id']}/{p['id'].lower()}"
        if p["evidence_root"] != want:
            fail(rid, f"replay {p['id']}: evidence_root must be {want}")
            continue
        if p["operator_identity"] != "asserted":
            fail(rid, f"replay {p['id']}: operator identity cannot be authenticated")
        if p["independence"] not in ("author", "asserted-independent"):
            fail(rid, f"replay {p['id']}: independence must be author or asserted-independent")
        stored = {}
        try:
            tb = regular(f"{want}/{p['transcript']['path']}")
        except (OSError, ValueError) as e:
            fail(rid, f"replay {p['id']}: transcript: {e}")
            tb = None
        if tb is not None and sha(tb) != p["transcript"]["sha256"]:
            fail(rid, f"replay {p['id']}: transcript sha256 differs")
            tb = None
        if "signature" in p:
            try:
                if sha(regular(f"{want}/{p['signature']['path']}")) != p["signature"]["sha256"]:
                    fail(rid, f"replay {p['id']}: signature sha256 differs")
            except (OSError, ValueError) as e:
                fail(rid, f"replay {p['id']}: signature: {e}")
        if not p["regenerated"]:
            fail(rid, f"replay {p['id']}: lists no regenerated files")
        for g in p["regenerated"]:
            try:
                h = sha(regular(f"{want}/{g['path']}"))
            except (OSError, ValueError) as e:
                fail(rid, f"replay {p['id']}: {e}")
                continue
            if h != g["sha256"]:
                fail(rid, f"replay {p['id']}: regenerated {g['path']} sha256 differs from its pin")
            elif actual.get(g["reference"]) != h:
                fail(rid, f"replay {p['id']}: regenerated {g['path']} differs from reference {g['reference']}")
            stored[g["path"]] = g["sha256"]
        if tb is not None:
            try:
                t = transcript(tb.decode("utf-8"))
            except (ValueError, UnicodeDecodeError) as e:
                fail(rid, f"replay {p['id']}: transcript: {e}")
            else:
                replay_tools[p["id"]] = t["tools"]
                if not same_repo(t.get("source-repository", ""), rec["source"]["repository"]):
                    fail(rid, f"replay {p['id']}: transcript repository differs")
                if t.get("source-commit") != commit:
                    fail(rid, f"replay {p['id']}: transcript commit differs")
                if not tc or t.get("toolchain") != tc.get("lean"):
                    fail(rid, f"replay {p['id']}: transcript toolchain differs")
                want_deps = {x["name"]: x["rev"] for x in (tc or {}).get("dependencies", [])}
                if dict(t["deps"]) != want_deps or len(t["deps"]) != len(want_deps):
                    fail(rid, f"replay {p['id']}: transcript dependencies differ")
                if t.get("exit") != "0":
                    fail(rid, f"replay {p['id']}: transcript does not report exit 0")
                if dict(t["regen"]) != stored or len(t["regen"]) != len(p["regenerated"]):
                    fail(rid, f"replay {p['id']}: transcript-derived hashes differ from the stored files")
        if fails == before:
            reproduced.add(p["id"])

    # Gates.
    gates = {g["id"]: g for g in rec["gates"]}
    tools = reg["tool_requirements"]
    roles = {t["kind"]: set(t["roles"]) for t in reg["gate_roles"]}
    open_refs = {r for o in rec["obligations"] if o["status"] == "open" for r in o.get("refs", [])}
    for g in rec["gates"]:
        gid = g["id"]
        if (g["result"] == "void") != ("void_reason" in g):
            fail(rid, f"gate {gid}: result {g['result']} and void_reason disagree")
        if g["result"] == "void" and not any(gid in f.get("refs", []) for f in rec.get("findings", [])):
            fail(rid, f"gate {gid}: void without an explaining finding")
        declared = {t["name"]: t["observed"] for t in g.get("required_tools", [])}
        for tr in tools:
            if tr["kind"] != g["kind"] or ("levels" in tr and g["level"] not in tr["levels"]):
                continue
            if set(tr["tools"]) - set(declared) or len(declared) < int(tr["min_tools"]):
                fail(rid, f"gate {gid}: required tools for {g['kind']} at {g['level']} not declared")
        if g["result"] == "pass" and "unavailable" in declared.values():
            fail(rid, f"gate {gid}: pass with an unavailable tool")
        if g["result"] == "pass" and g["level"] != "reported" and "unrecorded" in declared.values():
            fail(rid, f"gate {gid}: unrecorded tool above level reported")
        for a in g.get("artifacts", []):
            if a not in arts:
                fail(rid, f"gate {gid}: unknown artifact {a}")
            elif arts[a]["role"] not in roles.get(g["kind"], set()):
                fail(rid, f"gate {gid}: artifact {a} role {arts[a]['role']} not admitted for {g['kind']}")
        if g["independence"] == "established-independent":
            fail(rid, f"gate {gid}: independence cannot be established")
        if (g["independence"] == "registry") != (g["level"] == "rechecked"):
            fail(rid, f"gate {gid}: independence registry belongs exactly to rechecked gates")
        if g["level"] == "reported" and "reported_by" not in g:
            fail(rid, f"gate {gid}: reported without reported_by")
        if g["level"] == "committed" and not g.get("artifacts"):
            fail(rid, f"gate {gid}: committed without artifacts")
        if g["level"] == "rechecked":
            if g["kind"] not in RECHECKABLE:
                fail(rid, f"gate {gid}: kind {g['kind']} cannot be rechecked")
            else:
                if g["kind"] in ("source-identity", "toolchain-pins"):
                    need = [f"sha256-list {a}" for a in g.get("artifacts", [])
                            if arts.get(a, {}).get("role") == "sha256-list"]
                    if g["kind"] == "toolchain-pins" and tc:
                        need.append("toolchain")
                else:
                    need = [g["kind"]]
                if not need or not all(checks.get(n) for n in need):
                    fail(rid, f"gate {gid}: rechecked without complete pinned evidence")
                if g["kind"] == "statement-record" and coverage_gap and gid not in open_refs:
                    fail(rid, f"gate {gid}: statement gap without an open obligation")
        if g["level"] == "reproduced":
            if g["kind"] not in ("replay", "reference-comparison") or g.get("replay") not in reproduced \
                    or g["independence"] == "author":
                fail(rid, f"gate {gid}: reproduced without a transcript-consistent independent replay")
            named = replay_tools.get(g.get("replay"), {})
            for n in declared:
                if n not in named:
                    fail(rid, f"gate {gid}: tool {n} declared but not reported by the replay transcript")

    # Dimensions.
    dims = rec["dimensions"]
    for name, kinds in BASIS_KINDS.items():
        dd = dims[name]
        basis = [gates[b] for b in dd.get("basis", []) if b in gates]
        if len(basis) != len(dd.get("basis", [])):
            fail(rid, f"{name}: basis names an unknown gate")
        if dd["status"] == "not-claimed":
            if basis:
                fail(rid, f"{name}: not-claimed takes no basis")
            continue
        if not basis:
            fail(rid, f"{name}: claimed without basis")
            continue
        for g in basis:
            if g["result"] != "pass" or g["kind"] not in kinds:
                fail(rid, f"{name}: basis gate {g['id']} cannot support it")
        if name == "proof_kernel_verification" and not any(g["kind"] in ("build", "replay") for g in basis):
            fail(rid, f"{name}: needs a build or replay gate")
        if name == "formal_statement" and LEVELS.index(dd["status"]) > 1 \
                and not any(g["kind"] == "statement-record" for g in basis):
            fail(rid, f"{name}: names alone cannot establish statement fidelity")
        if LEVELS.index(dd["status"]) > min(LEVELS.index(g["level"]) for g in basis):
            fail(rid, f"{name}: status above the weakest basis level")
    ph = dims["physical_observation"]
    if ph["status"] == "evidence-submitted":
        for b in ph.get("basis", []) or [None]:
            g = gates.get(b)
            if not g or g["kind"] != "physical-measurement" or not g.get("artifacts") or g["result"] != "pass":
                fail(rid, "physical_observation: needs passing physical-measurement gates with evidence")
    elif ph.get("basis"):
        fail(rid, "physical_observation: takes no basis")
    ra = dims["research_acceptance"]
    if ra["status"] != "accepted":
        if any(k in ra for k in ("authority", "requires", "basis")):
            fail(rid, "research_acceptance: only accepted takes authority, requires or basis")
    else:
        pol = [p for p in reg["acceptance_policies"] if p["authority"] == ra.get("authority")]
        if not pol or "date" not in ra:
            fail(rid, "research_acceptance: authority without a registered policy, or no date")
        else:
            req = pol[0]["requires"]
            if pol[0]["trust_root"] == "none":  # F04
                fail(rid, f"research_acceptance: authority {ra['authority']} has no trust root; "
                          "stored bytes cannot establish its decision (record an observation)")
            if "requires" in ra and set(ra["requires"]) != set(req):
                fail(rid, "research_acceptance: requirements are registry-controlled")
            basis = [gates[b] for b in ra.get("basis", []) if b in gates]
            for g in basis:
                if g["result"] != "pass":
                    fail(rid, f"research_acceptance: basis gate {g['id']} does not pass")
                if g["level"] == "reported" and g["id"] not in open_refs:
                    fail(rid, f"research_acceptance: reported basis gate {g['id']} without an open obligation")
            for q in req:
                ok = any(g["result"] == "pass" and (
                    (q == "independent-replay" and g["kind"] == "replay"
                     and g["independence"] == "asserted-independent" and g["level"] == "reproduced")
                    or (q == "rlt-review" and g["kind"] == "review")) for g in basis)
                if not ok:
                    fail(rid, f"research_acceptance: requirement {q} unmet")
    up = dims["upstream_contribution"]
    if up["status"] != "not-submitted" and not all(k in up for k in ("pull_request", "head_commit", "observed")):
        fail(rid, "upstream_contribution: submitted without pull_request, head_commit and observed")
    if "head_commit" in up and up["head_commit"] != commit:
        fail(rid, "upstream_contribution: head_commit differs from source.commit")

    # Git: remote identity and baseline ancestry (H3).
    if clone:
        try:
            url = subprocess.check_output(["git", "-C", clone, "config", "--get", "remote.origin.url"],
                                          text=True).strip()
        except subprocess.CalledProcessError:
            url = ""
        if not same_repo(url, rec["source"]["repository"]):
            fail(rid, f"clone remote {url!r} is not source.repository")
        b = rec["source"].get("baseline")
        if b:
            r1 = subprocess.run(["git", "-C", clone, "merge-base", "--is-ancestor", b["commit"], commit],
                                capture_output=True)
            if r1.returncode != 0:
                fail(rid, f"baseline {b['commit']} is not an ancestor of {commit} in the clone "
                          "(fetch enough history; a shallow boundary fails closed)")


def main(argv):
    clone = None
    if argv[:1] == ["--git"]:
        if len(argv) < 2:
            print(__doc__)
            return 2
        clone, argv = os.path.abspath(argv[1]), argv[2:]
    try:
        reg = load_registry()
        schema = json.loads(regular("external/schema/rlt-external-2.schema.json"))
        names = sorted(os.listdir(os.path.join(ROOT, "external/records")))
    except (OSError, ValueError, Fatal, yaml.YAMLError) as e:
        print(f"ERROR {e}")
        return 2
    ids = []
    for n in names:
        try:
            r = load_strict(regular(f"external/records/{n}").decode())
            ids.append(r.get("id") if isinstance(r, dict) else None)
        except Exception:  # an unreadable record is reported when it is checked
            ids.append(None)
    recs = argv or [f"external/records/{n}" for n in names]
    for r in recs:
        before = fails
        check(r, clone, reg, schema, ids)
        if fails == before:
            print(f"PASS {r}: all rules hold{' (git: remote, ancestry, blobs)' if clone else ''}")
    print(f"RESULT {'all checks hold' if fails == 0 else f'{fails} failure(s)'}")
    return 0 if fails == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
