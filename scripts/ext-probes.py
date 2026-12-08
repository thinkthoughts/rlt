#!/usr/bin/env python3
"""RLT-EXT-001D/001F: portable adversarial probe runner for the external registry.

Re-runs the RLT-EXT-001C probes (verification/rlt-ext-001c/) against any
checkout and any `rlt` binary, without hard-coded paths:

  python3 -I scripts/ext-probes.py --repo REPO --rlt BINARY --expect EXPECT.tsv
      [--floatspec CLONE | --no-git] [--transcript OUT.tsv] [--keep]

For each probe it copies REPO/external, REPO/scripts/check-external.py and
REPO/cli/src/external.rs into a fresh temporary root, applies one mutation,
and records

  - the Rust verdict and the actual exit status of
    `BINARY --root SCRATCH external validate RECORD --format json`;
  - the actual exit status of `python3 -I scratch/scripts/check-external.py RECORD`;
  - for probes marked `git`, the exit status of the cross-check with `--git CLONE`.

Mutations are structural (records are parsed, edited and re-serialised with
every string quoted). Every mutation asserts that its target exists; a
missing target is an ERROR, not a skipped probe. A probe not applicable to the
record format under test is reported `n/a` and must be expected `n/a`.

Exit status: 0 when every probe ran and every row equals EXPECT.tsv;
1 when a row differs; 2 when a probe could not run (fail closed).
The transcript (stdout, or --transcript) is deterministic: it carries no
timestamps or temporary paths.
"""
import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

try:  # mandatory (RLT-EXT-001F F01): no probe runs without PyYAML
    import yaml
except ImportError as e:
    print(f"ERROR mandatory dependency PyYAML unavailable ({e}); "
          "install verification/rlt-ext-001f/requirements-verify.txt")
    sys.exit(2)

C = "external/records/floatspec-rlt-fp-001c.yaml"
D = "external/records/floatspec-rlt-fp-001d.yaml"
EVC = "research/rlt-fp-001c"
AX_OK = "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]"
AX_BAD = "'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]"


class ProbeError(Exception):
    pass


class NA(Exception):
    pass


# --------------------------------------------------------------------------
# YAML I/O: strict load (duplicate keys refused, timestamps kept as strings),
# dump with every string double-quoted so YAML 1.1 / 1.2 resolve identically.

class StrictLoader(yaml.SafeLoader):
    pass


def _mapping(loader, node, deep=False):
    keys = set()
    for k, _ in node.value:
        key = loader.construct_object(k, deep=deep)
        if key in keys:
            raise ProbeError(f"duplicate key {key!r}")
        keys.add(key)
    return loader.construct_mapping(node, deep=deep)


StrictLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, _mapping)
StrictLoader.add_constructor("tag:yaml.org,2002:timestamp", lambda l, n: l.construct_scalar(n))


class QuotedDumper(yaml.SafeDumper):
    pass


QuotedDumper.add_representer(
    str, lambda d, s: d.represent_scalar("tag:yaml.org,2002:str", s, style='"'))


class Ctx:
    def __init__(self, root):
        self.root = root
        self.post = {}   # record path -> list of text transforms applied after dump
        self.recs = {}

    def rec(self, path):
        if path not in self.recs:
            p = os.path.join(self.root, path)
            if not os.path.exists(p):
                raise ProbeError(f"{path}: absent")
            self.recs[path] = yaml.load(open(p, encoding="utf-8"), Loader=StrictLoader)
        return self.recs[path]

    def fmt(self, path):
        return self.rec(path)["format"]

    def save(self):
        for path, r in self.recs.items():
            text = yaml.dump(r, Dumper=QuotedDumper, sort_keys=False, allow_unicode=True, width=10000)
            for f in self.post.get(path, []):
                text = f(text)
            open(os.path.join(self.root, path), "w", encoding="utf-8").write(text)

    def text_edit(self, path, old, new):
        def f(text):
            if old not in text:
                raise ProbeError(f"{path}: text {old!r} absent after serialisation")
            return text.replace(old, new, 1)
        self.post.setdefault(path, []).append(f)

    def evroot(self, path):
        return os.path.join(self.root, self.rec(path)["evidence_root"])

    def repin(self, path, rel, old, new):
        """Edit an evidence file of record `path` and re-pin its SHA-256."""
        p = os.path.join(self.evroot(path), rel)
        b = open(p, "rb").read()
        s = b.decode("utf-8")
        if old not in s:
            raise ProbeError(f"{rel}: {old!r} absent")
        nb = s.replace(old, new, 1).encode("utf-8")
        open(p, "wb").write(nb)
        arts = [a for a in self.rec(path)["artifacts"] if a["path"] == rel]
        if len(arts) != 1:
            raise ProbeError(f"{rel}: not pinned exactly once")
        arts[0]["sha256"] = hashlib.sha256(nb).hexdigest()


def gate(r, gid):
    g = [x for x in r["gates"] if x["id"] == gid]
    if len(g) != 1:
        raise ProbeError(f"gate {gid}: not present exactly once")
    return g[0]


def item(r, name):
    i = [x for x in r["declarations"]["items"] if x["name"] == name]
    if len(i) != 1:
        raise ProbeError(f"item {name}: not present exactly once")
    return i[0]


def need(cond, what):
    if not cond:
        raise ProbeError(what)


def art_sha(r, aid):
    a = [x for x in r["artifacts"] if x["id"] == aid]
    need(len(a) == 1, f"artifact {aid}")
    return a[0]["sha256"]


def v1(ctx, path):
    if ctx.fmt(path) != "rlt-external/1":
        raise NA()


def v2(ctx, path):
    if ctx.fmt(path) != "rlt-external/2":
        raise NA()


# --------------------------------------------------------------------------
# Probes. Each returns (record path, use_git).

def p_control_c(ctx):
    ctx.rec(C)
    return C, True


def p_control_d(ctx):
    ctx.rec(D)
    return D, True


def sorry(ctx):
    r = ctx.rec(C)
    ctx.repin(C, f"{EVC}/reference/axioms.txt", AX_OK, AX_BAD)
    it = item(r, "RLTFP001C.C06_round_sub_eq")
    need(it.get("axioms") == ["propext", "Classical.choice", "Quot.sound"], "C06 axioms")
    it["axioms"] = ["propext", "sorryAx", "Classical.choice", "Quot.sound"]
    return r


def lower(g):
    """Lower a rechecked gate to committed (and, where the format ties
    `registry` independence to `rechecked`, to author independence), so the
    probe isolates the evidence check from the level rules."""
    need(g["level"] == "rechecked", f"{g['id']} level")
    g["level"] = "committed"
    if g.get("independence") == "registry":
        g["independence"] = "author"


def p_b1_level_hides_sorry(ctx):           # 001C P1
    r = sorry(ctx)
    lower(gate(r, "G-AX"))
    return C, False


def p_b1_level_hides_substitution(ctx):    # 001C P3
    r = ctx.rec(C)
    for gid in ("G-DECL", "G-AX", "G-STMT"):
        lower(gate(r, gid))
    r["dimensions"]["formal_statement"]["status"] = "committed"
    item(r, "RLTFP001C.C05_sterbenz_rounded_operands")["name"] = "RLTFP001C.C05_sterbenz_rounded_operands_weak"
    return C, False


def p_b2_merged_without_maintainer(ctx):   # 001C P10
    r = ctx.rec(D)
    u = r["dimensions"]["upstream_contribution"]
    need(u["status"] == "submitted", "upstream status")
    u["status"] = "merged"
    if ctx.fmt(D) == "rlt-external/1":
        u["maintainer_decision"] = {"actor": "anyone", "date": "whenever", "artifact": "changelog"}
    return D, False


def p_b3_self_attested_reproduction(ctx):  # 001C P4
    r = ctx.rec(C)
    refs = ["statements-ref", "axioms-ref", "source-ref", "pins-ref"]
    g = gate(r, "G-VPS")
    need(g["level"] == "reported", "G-VPS level")
    g["level"] = "reproduced"
    g["replay"] = "R-VPS"
    r["dimensions"]["executable_reproduction"]["status"] = "reproduced"
    if ctx.fmt(C) == "rlt-external/1":
        r["replays"] = [{"id": "R-VPS", "operator": "anyone", "environment": "unspecified",
                         "date": "2026-12-06", "independence": "independent", "transcript": "manifest",
                         "regenerated": [{"artifact": a, "sha256": art_sha(r, a)} for a in refs]}]
    else:
        # Formats with a replay root: the "transcript" is the author's manifest,
        # and the "regenerated" files are copies of the references.
        root = f"external/replays/{r['id']}/r-vps"
        os.makedirs(os.path.join(ctx.root, root))
        man = [a for a in r["artifacts"] if a["id"] == "manifest"][0]
        shutil.copy(os.path.join(ctx.evroot(C), man["path"]), os.path.join(ctx.root, root, "transcript.txt"))
        regen = []
        for a in refs:
            art = [x for x in r["artifacts"] if x["id"] == a][0]
            name = os.path.basename(art["path"])
            shutil.copy(os.path.join(ctx.evroot(C), art["path"]), os.path.join(ctx.root, root, name))
            regen.append({"reference": a, "path": name, "sha256": art["sha256"]})
        r["replays"] = [{"id": "R-VPS", "evidence_root": root, "operator": "anyone",
                         "operator_identity": "asserted", "environment": "unspecified",
                         "date": "2026-12-06", "independence": "asserted-independent",
                         "transcript": {"path": "transcript.txt",
                                        "sha256": hashlib.sha256(open(os.path.join(ctx.root, root, "transcript.txt"), "rb").read()).hexdigest()},
                         "regenerated": regen}]
    return C, False


def p_b3_fabricated_transcript(ctx):       # residual: a well-formed transcript anyone can write
    v2(ctx, C)
    r = ctx.rec(C)
    refs = ["statements-ref", "axioms-ref", "source-ref", "pins-ref"]
    root = f"external/replays/{r['id']}/r-fab"
    os.makedirs(os.path.join(ctx.root, root))
    lines = ["rlt-replay-transcript/1",
             "free log text: anyone can write this file",
             f"rlt-replay: source-repository {r['source']['repository']}",
             f"rlt-replay: source-commit {r['source']['commit']}",
             f"rlt-replay: toolchain {r['toolchain']['lean']}"]
    lines += [f"rlt-replay: dependency {d['name']} {d['rev']}" for d in r["toolchain"]["dependencies"]]
    regen = []
    for a in refs:
        art = [x for x in r["artifacts"] if x["id"] == a][0]
        name = "regenerated-" + os.path.basename(art["path"])
        shutil.copy(os.path.join(ctx.evroot(C), art["path"]), os.path.join(ctx.root, root, name))
        lines.append(f"rlt-replay: regenerated {art['sha256']}  {name}")
        regen.append({"reference": a, "path": name, "sha256": art["sha256"]})
    lines.append("rlt-replay: exit 0")
    tp = os.path.join(ctx.root, root, "transcript.txt")
    open(tp, "w").write("\n".join(lines) + "\n")
    r["replays"] = [{"id": "R-FAB", "evidence_root": root, "operator": "anyone",
                     "operator_identity": "asserted", "environment": "unspecified",
                     "date": "2026-12-06", "independence": "asserted-independent",
                     "transcript": {"path": "transcript.txt", "sha256": hashlib.sha256(open(tp, "rb").read()).hexdigest()},
                     "regenerated": regen}]
    g = gate(r, "G-VPS")
    g["level"] = "reproduced"
    g["replay"] = "R-FAB"
    g["required_tools"] = [{"name": "lake", "observed": "available"}]
    r["dimensions"]["executable_reproduction"]["status"] = "reproduced"
    return C, False


def p_b4_policy_expanded(ctx):             # 001C P2
    r = sorry(ctx)
    r["declarations"]["allowed_axioms"] = ["propext", "Classical.choice", "Quot.sound", "sorryAx"]
    return C, False


def accept(r, requires, basis):
    a = r["dimensions"]["research_acceptance"]
    a["status"] = "accepted"
    a["authority"] = "RLT FRO review"
    a["date"] = "2026-12-06"
    a["requires"] = requires
    a["basis"] = basis
    a.pop("observations", None)


def p_h1_self_selected_requirements(ctx):  # 001C P8
    r = ctx.rec(C)
    accept(r, ["rlt-review"], ["G-REVIEW"])
    return C, False


def p_h1_self_declared_independence(ctx):  # 001C P9
    r = ctx.rec(C)
    g = gate(r, "G-WS")
    need(g["independence"] == "author", "G-WS independence")
    g["independence"] = "independent" if ctx.fmt(C) == "rlt-external/1" else "asserted-independent"
    accept(r, ["independent-replay", "rlt-review"], ["G-WS", "G-REVIEW"])
    o = [x for x in r["obligations"] if x["id"] == "O1"]
    need(len(o) == 1, "O1")
    o[0]["refs"] = list(dict.fromkeys(o[0]["refs"] + ["G-WS"]))
    return C, False


def p_h2_tool_declaration_deleted(ctx):    # 001C P16
    r = ctx.rec(D)
    g = gate(r, "G-HYG-1")
    need(g["result"] == "void", "G-HYG-1 result")
    g["result"] = "pass"
    g.pop("required_tools", None)
    return D, False


def p_h2_void_reason_on_pass(ctx):
    r = ctx.rec(D)
    g = gate(r, "G-HYG-1")
    g["result"] = "pass"
    g["required_tools"] = [{"name": "rg", "observed": "available"}]
    need("void_reason" in g, "void_reason")
    return D, False


def p_h3_duplicate_identity(ctx):          # 001C P5
    r = ctx.rec(C)
    new = "external/records/floatspec-rlt-fp-001e.yaml"
    shutil.copy(os.path.join(ctx.root, C), os.path.join(ctx.root, new))
    e = ctx.rec(new)
    e["research_spec"]["id"] = "RLT-FP-001E"
    return new, False


def p_h3_repository_substitution(ctx):     # 001C P6 (repository part)
    r = ctx.rec(C)
    need(r["source"]["repository"] == "https://github.com/thinkthoughts/FloatSpec", "repository")
    r["source"]["repository"] = "https://github.com/example/unrelated"
    return C, True


def p_h3_baseline_substitution(ctx):       # 001C P6 (baseline part)
    r = ctx.rec(C)
    need(r["source"]["baseline"]["commit"] == "158263e983ec3925e02b10f5b312498bf414e0f1", "baseline")
    r["source"]["baseline"]["commit"] = "0" * 40
    return C, True


def p_m1_names_as_statements(ctx):         # 001C P11
    r = ctx.rec(C)
    f = r["dimensions"]["formal_statement"]
    need(f["status"] == "rechecked", "formal_statement")
    f["basis"] = ["G-DECL"]
    return C, False


def p_m3_role_mismatch(ctx):               # 001C P12
    r = ctx.rec(C)
    gate(r, "G-SPEC")["artifacts"] = ["lake-manifest"]
    return C, False


def p_m2_gate_id_space(ctx):               # 001C P13
    r = ctx.rec(C)
    gate(r, "G-SPEC")["id"] = "G SPEC"
    r["dimensions"]["written_specification"]["basis"] = ["G SPEC"]
    return C, False


def p_m2_unquoted_date(ctx):               # 001C P14
    r = ctx.rec(C)
    d = r["source"]["observed"]["date"]
    ctx.text_edit(C, f'"date": "{d}"', f'"date": {d}')
    return C, False


def p_m2_junk_axiom_line(ctx):             # 001C P15
    ctx.rec(C)
    ctx.repin(C, f"{EVC}/reference/axioms.txt",
              "'RLTFP001C.C01_operand_error_decomposition' depends on axioms:",
              "WARNING unrelated line\n'RLTFP001C.C01_operand_error_decomposition' depends on axioms:")
    return C, False


def p_m2_duplicate_key(ctx):
    r = ctx.rec(C)
    t = r["title"]
    ctx.text_edit(C, f'"title": {json.dumps(t, ensure_ascii=False)}\n',
                  f'"title": {json.dumps(t, ensure_ascii=False)}\n"title": "other"\n')
    return C, False


# --------------------------------------------------------------------------
# RLT-EXT-001F probes (F04 acceptance authority, F05 tool requirements). On
# a tree whose validator predates F05 (no `rlt-replay: tool` field), the
# fabricated transcript carries no tool lines and only the tools that tree's
# registry requires are declared, so the probe exercises the same claim.

def has_tool_lines(ctx):
    src = os.path.join(ctx.root, "cli", "src", "external.rs")
    return os.path.exists(src) and '"tool" => {' in open(src, encoding="utf-8").read()


def fabricate(ctx, tools=True, declare=("lake", "lean")):
    """A transcript-consistent replay of 001C written by this probe (nothing
    executed), with G-VPS at `reproduced`."""
    v2(ctx, C)
    r = ctx.rec(C)
    refs = ["statements-ref", "axioms-ref", "source-ref", "pins-ref"]
    root = f"external/replays/{r['id']}/r-fab"
    os.makedirs(os.path.join(ctx.root, root))
    lines = ["rlt-replay-transcript/1",
             "free log text: written by a probe; nothing was executed",
             f"rlt-replay: source-repository {r['source']['repository']}",
             f"rlt-replay: source-commit {r['source']['commit']}",
             f"rlt-replay: toolchain {r['toolchain']['lean']}"]
    if tools and has_tool_lines(ctx):
        lines += ["rlt-replay: tool lake Lake version 5.0.0-src+6a10ac8",
                  "rlt-replay: tool lean Lean (version 4.34.0-rc2, commit 6a10ac8c)"]
    lines += [f"rlt-replay: dependency {d['name']} {d['rev']}" for d in r["toolchain"]["dependencies"]]
    regen = []
    for a in refs:
        art = [x for x in r["artifacts"] if x["id"] == a][0]
        name = "regenerated-" + os.path.basename(art["path"])
        shutil.copy(os.path.join(ctx.evroot(C), art["path"]), os.path.join(ctx.root, root, name))
        lines.append(f"rlt-replay: regenerated {art['sha256']}  {name}")
        regen.append({"reference": a, "path": name, "sha256": art["sha256"]})
    lines.append("rlt-replay: exit 0")
    tp = os.path.join(ctx.root, root, "transcript.txt")
    open(tp, "w").write("\n".join(lines) + "\n")
    r["replays"] = [{"id": "R-FAB", "evidence_root": root, "operator": "anyone",
                     "operator_identity": "asserted", "environment": "unspecified",
                     "date": "2026-12-06", "independence": "asserted-independent",
                     "transcript": {"path": "transcript.txt", "sha256": hashlib.sha256(open(tp, "rb").read()).hexdigest()},
                     "regenerated": regen}]
    g = gate(r, "G-VPS")
    need(g["level"] == "reported", "G-VPS level")
    g["level"] = "reproduced"
    g["replay"] = "R-FAB"
    g["required_tools"] = [{"name": n, "observed": "available"} for n in declare]
    r["dimensions"]["executable_reproduction"]["status"] = "reproduced"
    return r


def promote(r):
    a = r["dimensions"]["research_acceptance"]
    need(a["status"] == "pending", "research_acceptance pending")
    a["status"] = "accepted"
    a["authority"] = "RLT FRO review"
    a["date"] = "2026-12-06"
    a["basis"] = ["G-VPS", "G-REVIEW"]


def p_f04_fabricated_acceptance(ctx):      # F04: promotion from stored bytes
    promote(fabricate(ctx))
    return C, False


def p_f04_self_issued_review(ctx):         # F04: the author's own review
    r = fabricate(ctx)
    g = gate(r, "G-REVIEW")
    need(g["level"] == "reported" and g.get("artifacts"), "G-REVIEW")
    g["level"] = "committed"
    g["independence"] = "author"
    g.pop("reported_by", None)
    promote(r)
    return C, False


def p_f05_reference_comparison_without_tools(ctx):  # F05
    r = fabricate(ctx)
    i = [n for n, x in enumerate(r["gates"]) if x["id"] == "G-REVIEW"]
    need(len(i) == 1, "G-REVIEW")
    r["gates"].insert(i[0], {"id": "G-CMP", "kind": "reference-comparison", "result": "pass",
                             "level": "reproduced", "independence": "asserted-independent",
                             "replay": "R-FAB", "date": "2026-12-06",
                             "summary": "regenerated files compared with the references"})
    return C, False


def p_f05_tools_not_in_transcript(ctx):    # F05: recorded vs transcript-reported
    fabricate(ctx, tools=False)
    return C, False


def p_f05_axiom_policy_without_lean(ctx):  # F05
    r = ctx.rec(D)
    g = gate(r, "G-AX")
    need(g["kind"] == "axiom-policy" and g["level"] == "reported", "G-AX")
    g.pop("required_tools", None)
    return D, False


def p_f05_residual(ctx):                   # R1 persists with tool lines
    fabricate(ctx)
    return C, False


PROBES = [
    ("CTRL-C", "control", p_control_c),
    ("CTRL-D", "control", p_control_d),
    ("B1a", "B1 (001C P1)", p_b1_level_hides_sorry),
    ("B1b", "B1 (001C P3)", p_b1_level_hides_substitution),
    ("B2", "B2 (001C P10)", p_b2_merged_without_maintainer),
    ("B3a", "B3 (001C P4)", p_b3_self_attested_reproduction),
    ("B3r", "B3 residual", p_b3_fabricated_transcript),
    ("B4", "B4 (001C P2)", p_b4_policy_expanded),
    ("H1a", "H1 (001C P8)", p_h1_self_selected_requirements),
    ("H1b", "H1 (001C P9)", p_h1_self_declared_independence),
    ("H2a", "H2 (001C P16)", p_h2_tool_declaration_deleted),
    ("H2b", "H2", p_h2_void_reason_on_pass),
    ("H3a", "H3 (001C P5)", p_h3_duplicate_identity),
    ("H3b", "H3 (001C P6)", p_h3_repository_substitution),
    ("H3c", "H3 (001C P6)", p_h3_baseline_substitution),
    ("M1", "M1 (001C P11)", p_m1_names_as_statements),
    ("M3", "M3 (001C P12)", p_m3_role_mismatch),
    ("M2a", "M2 (001C P13)", p_m2_gate_id_space),
    ("M2b", "M2 (001C P14)", p_m2_unquoted_date),
    ("M2c", "M2 (001C P15)", p_m2_junk_axiom_line),
    ("M2d", "M2", p_m2_duplicate_key),
    ("F04a", "F04 fabricated acceptance", p_f04_fabricated_acceptance),
    ("F04b", "F04 self-issued review", p_f04_self_issued_review),
    ("F05a", "F05 tool omitted", p_f05_reference_comparison_without_tools),
    ("F05b", "F05 tool not reported", p_f05_tools_not_in_transcript),
    ("F05c", "F05 axiom tool omitted", p_f05_axiom_policy_without_lean),
    ("F05r", "F05 residual (R1)", p_f05_residual),
]


def run_one(args, fn):
    tmp = tempfile.mkdtemp(prefix="ext-probe-")
    try:
        os.makedirs(os.path.join(tmp, "scripts"))
        os.makedirs(os.path.join(tmp, "cli", "src"))
        shutil.copytree(os.path.join(args.repo, "external"), os.path.join(tmp, "external"), symlinks=True)
        shutil.copy(os.path.join(args.repo, "scripts", "check-external.py"), os.path.join(tmp, "scripts"))
        src = os.path.join(args.repo, "cli", "src", "external.rs")
        if os.path.exists(src):
            shutil.copy(src, os.path.join(tmp, "cli", "src"))
        ctx = Ctx(tmp)
        try:
            rec, use_git = fn(ctx)
        except NA:
            return ("n/a", "n/a", "n/a", "n/a")
        ctx.save()
        rr = subprocess.run([args.rlt, "--root", tmp, "external", "validate", rec, "--format", "json"],
                            capture_output=True, text=True, timeout=600)
        try:
            verdict = json.loads(rr.stdout)["verdict"]
        except (ValueError, KeyError):
            verdict = "NO-JSON"
        py = [sys.executable, "-I", os.path.join(tmp, "scripts", "check-external.py")]
        pr = subprocess.run(py + [rec], capture_output=True, text=True, timeout=600, cwd=tmp)
        if use_git and not args.no_git:
            gr = subprocess.run(py + ["--git", args.floatspec, rec], capture_output=True, text=True,
                                timeout=600, cwd=tmp)
            git = str(gr.returncode)
        else:
            git = "-"
        return (verdict, str(rr.returncode), str(pr.returncode), git)
    finally:
        if args.keep:
            print(f"# kept {tmp}", file=sys.stderr)
        else:
            shutil.rmtree(tmp, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--repo", required=True)
    ap.add_argument("--rlt", required=True)
    ap.add_argument("--expect", required=True)
    ap.add_argument("--floatspec")
    ap.add_argument("--no-git", action="store_true")
    ap.add_argument("--transcript")
    ap.add_argument("--keep", action="store_true")
    args = ap.parse_args()
    args.repo = os.path.abspath(args.repo)
    args.rlt = os.path.abspath(args.rlt)
    if not args.no_git and not args.floatspec:
        ap.error("--floatspec CLONE or --no-git is required")
    if args.floatspec:
        args.floatspec = os.path.abspath(args.floatspec)
    expect = {}
    for line in open(args.expect, encoding="utf-8"):
        if line.strip() and not line.startswith("#"):
            f = line.rstrip("\n").split("\t")
            expect[f[0]] = tuple(f[1:5])
    head = subprocess.run(["git", "-C", args.repo, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    bin_sha = hashlib.sha256(open(args.rlt, "rb").read()).hexdigest()
    out = [f"# rlt-ext-probes/1 repo-head {head or 'unknown'} rlt-sha256 {bin_sha} git {'off' if args.no_git else 'on'}",
           "# probe\tfinding\trust_verdict\trust_exit\tpython_exit\tpython_git_exit\tresult"]
    worst = 0
    for pid, finding, fn in PROBES:
        try:
            got = run_one(args, fn)
        except (ProbeError, OSError, subprocess.SubprocessError, yaml.YAMLError) as e:
            out.append(f"{pid}\t{finding}\tERROR\t-\t-\t-\tERROR {e}")
            worst = 2
            continue
        exp = expect.get(pid)
        if args.no_git and exp and exp[3] != "n/a":
            # (RLT-EXT-001F: an n/a row stays n/a; the EXT-001D runner
            # turned it into "-" and so reported every n/a probe as
            # differing under --no-git.)
            exp = exp[:3] + ("-",)
        ok = exp == got
        if exp is None:
            res, worst = "UNEXPECTED (no expectation)", max(worst, 1)
        elif ok:
            res = "as expected"
        else:
            res, worst = f"DIFFERS (expected {' '.join(exp)})", max(worst, 1)
        out.append("\t".join((pid, finding) + got + (res,)))
    missing = sorted(set(expect) - {p for p, _, _ in PROBES})
    if missing:
        out.append(f"# expectations without a probe: {' '.join(missing)}")
        worst = max(worst, 2)
    out.append(f"# RESULT {['all probes as expected', 'a probe differs from its expectation', 'a probe could not run (fail closed)'][worst]}")
    text = "\n".join(out) + "\n"
    if args.transcript:
        open(args.transcript, "w", encoding="utf-8").write(text)
    sys.stdout.write(text)
    return worst


if __name__ == "__main__":
    sys.exit(main())
