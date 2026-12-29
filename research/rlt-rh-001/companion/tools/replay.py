#!/usr/bin/env python3
"""Build, export, replay, audit and run all 33 controls; write a sealed evidence directory.

  replay.py --work DIR --out DIR --oxilean EXE --nanoda EXE --m03 EXPORT --rv RLT_RV_CHECKOUT --litsorry FILE [--role developer]

Run from companion/, after `lake exe cache get`, with elan on PATH. Everything a verdict rests on is recomputed here.
Predictions come from controls.json as amended by amendment-001 and its addendum."""
import argparse, gzip, hashlib, json, os, platform, resource, shutil, subprocess, sys, tempfile, time
from pathlib import Path
HERE = Path(__file__).resolve().parent; ROOT = HERE.parent; REG = ROOT.parent
sys.path.insert(0, str(HERE)); import evidence
ap = argparse.ArgumentParser()
for x in ("work", "out", "oxilean", "nanoda", "m03", "rv", "litsorry"): ap.add_argument("--" + x, required=True)
ap.add_argument("--role", default="developer"); ap.add_argument("--reuse", action="store_true"); A = ap.parse_args()
W, O = Path(A.work).resolve(), Path(A.out).resolve(); W.mkdir(parents=True, exist_ok=True)
if O.exists(): sys.exit(f"{O} exists")
for d in ("raw", "reports"): (O / d).mkdir(parents=True)
sha = lambda p: hashlib.file_digest(open(p, "rb"), "sha256").hexdigest()
git = lambda *a: subprocess.run(["git", *a], cwd=ROOT, capture_output=True, text=True).stdout.strip()
def run(argv, out, cwd=ROOT, wall=1800, mem=None, env=None):
    """One command, with its own limits. Returns exit status, time and what stopped it."""
    def lim():
        if mem: resource.setrlimit(resource.RLIMIT_AS, (mem << 20, mem << 20))
    t = time.time(); r = {"argv": [str(x) for x in argv], "limits": {"wall_s": wall, "address_space_mib": mem}, "limit": None}
    with open(out, "wb") as f, open(str(out) + ".stderr", "wb") as g:
        try: r["exit"] = subprocess.run([str(x) for x in argv], cwd=cwd, stdout=f, stderr=g, timeout=wall, preexec_fn=lim, env=env).returncode
        except subprocess.TimeoutExpired: r["exit"], r["limit"] = None, f"wall time {wall} s"
    r["wall_s"] = round(time.time() - t, 1); return r
lean_bin = Path(subprocess.run(["lake", "env", "printenv", "LEAN_SYSROOT"], cwd=ROOT, capture_output=True, text=True).stdout.strip()) / "bin"
print("native build", flush=True)
shutil.rmtree(ROOT / ".lake/build", ignore_errors=True)
NAT = {}
for n, a in (("build", ["lake", "build"]), ("audit", ["lake", "env", "lean", "Audit.lean"]), ("challenge", ["lake", "build", "Challenge"]), ("controls", ["lake", "build", "Controls"])):
    NAT[n] = run(a, O / f"raw/native-{n}.txt")
    if NAT[n]["exit"] != 0: sys.exit(f"native {n} failed")
cfg = json.load(open(ROOT / "comparator.json")); names = cfg["theorem_names"]; C = "RLT.RH001.Controls."
P03 = [C + f"P03_{a}_{b}" for a in ("half", "quarter") for b in ("N1", "N2", "projection", "mathlib")]
R34 = [C + f"R0{i}{b}" for i in (3, 4) for b in ("_N1", "_N2", "_projection", "_mathlib", "")]
SUB = [C + x for x in ("Q01", "Q02", "Q03", "Q04", "Q06", "Q06_equivalent", "M01", "M02", "A01", "A02", "A03")]
POS = P03 + R34 + [C + x for x in ("R01_genuine", "R01_circular", "D01", "D02", "D03", "D04", "D05_a", "D05_witness", "D05_b", "D06_a", "D06_b", "D07_equivalent", "D08_equivalent", "Q05",
    "left4D01", "left5D02", "left5D03", "lift5D04", "ZD05", "ZD06", "ZD07", "ZD08")]
E = {"reference": (["Init"], ["propext", "Classical.choice", "Quot.sound"]), "challenge": (["Challenge.Statements"], names), "solution": (["RLTRH001"], names),
     "controls": (["Controls.Indicator", "Controls.Definitions"], sorted(set(POS)) + names), "submissions": (["Controls.Submissions"], SUB + names)}
exports = []
def export(role, mods, consts, argv=None):
    p = W / f"{role}.ndjson"; argv = argv or ["lake", "env", lean_bin / "leanexport", *mods, "--", *consts]
    if not (A.reuse and p.exists()):
        r = run(argv, p)
        # leanexport panics on a missing constant and still exits 0
        if r["exit"] != 0 or Path(str(p) + ".stderr").read_text().strip(): p.unlink(); sys.exit(f"export {role} failed")
    exports.append({"role": role, "sha256": sha(p), "bytes": p.stat().st_size, "command": ["leanexport", *mods, "--", *consts]}); return p
print("exports", flush=True)
X = {k: export(k, *v) for k, v in E.items()}
run(["lake", "env", "lean", "-o", W / "CounterfeitPropext.olean", "fixtures/CounterfeitPropext.lean"], O / "raw/native-counterfeit.txt")
X["counterfeit"] = export("counterfeit", ["CounterfeitPropext"], ["target"], ["env", f"LEAN_PATH={W}", lean_bin / "leanexport", "CounterfeitPropext", "--", "target"])
for k, p in (("other-pin", A.m03), ("litsorry", A.litsorry)):
    X[k] = Path(p).resolve(); exports.append({"role": k, "sha256": sha(p), "bytes": X[k].stat().st_size, "command": ["see README"]})
print("audits", flush=True)
ref = O / "reports/axiom-reference.json"
subprocess.run([sys.executable, HERE / "audit.py", X["reference"], "--make-reference", "--out", ref], check=True)
def aud(role, *cfgs, chal=X["challenge"], out=None):
    p = O / f"reports/audit-{out or role}.json"
    rc = subprocess.run([sys.executable, HERE / "audit.py", X[role], "--reference", ref, *(["--challenge", chal] if chal else []), *sum((["--config", c] for c in cfgs), []), "--out", p]).returncode
    j = json.load(open(p)); return rc, j
_, aS = aud("solution", HERE / "solution.json"); _, aD = aud("controls", HERE / "definitions.json"); _, aH = aud("controls", HERE / "shape.json", chal=None, out="shape")
_, aX = aud("submissions", HERE / "submissions.json"); _, aM = aud("solution", HERE / "solution.json", chal=X["other-pin"], out="other-pin")
for k, t in (("counterfeit", "target"), ("litsorry", "Fx.target")): (W / f"{k}.json").write_text(json.dumps({"targets": {t: t}}))
_, aC = aud("counterfeit", W / "counterfeit.json", chal=None); _, aL = aud("litsorry", W / "litsorry.json", chal=None)
(W / "q06.json").write_text(json.dumps({"targets": {C + "Q06_equivalent": C + "Q06_equivalent"}})); _, aQ = aud("submissions", W / "q06.json", chal=None, out="q06")
if subprocess.run([sys.executable, HERE / "audit.py", X["solution"], "--challenge", X["challenge"], "--binders", "--out", O / "reports/binders.json"]).returncode: sys.exit("records differ beyond binder names")
def refused(j, check, frag=""): return any(x["check"] == check and frag in x["detail"] for x in j["findings"])
rec = {"solution": aS["records"], "controls": aD["D01"]["records"], "submissions": aX["Q01"]["records"]}
runs = []
def engine(name, role, wall=900, mem=4096, tag=""):
    e = next(x for x in exports if x["role"] == role); rid = f"{name}-{role}{tag}"; raw = O / f"raw/{rid}.json"; print(rid, flush=True)
    if name == "oxilean":
        extra = ["--compare", X["challenge"], "--axioms", ",".join(cfg["permitted_axioms"])] if tag == "-compare" else []
        r = run([A.oxilean, "--quiet", "--no-color", "--json", raw, *extra, X[role]], O / f"raw/{rid}.txt", wall=wall, mem=mem)
        r["counts"] = json.load(open(raw))["totals"] if raw.exists() else {}
        files = [f"raw/{rid}.json", f"raw/{rid}.txt"]; good = r["exit"] == 0 and r["counts"].get("verified") == rec[role]
    else:
        c = W / "nanoda.json"; c.write_text(json.dumps({"export_file_path": str(X[role]), "use_stdin": False, "unsafe_permit_all_axioms": True, "unpermitted_axiom_hard_error": False, "num_threads": 1, "nat_extension": True, "string_extension": True}))
        t = W / f"{rid}.out"; r = run([A.nanoda, c], t, wall=wall, mem=mem); v = [json.loads(l)["verdict"] for l in open(t) if l.startswith("{")]
        with open(O / f"raw/{rid}.jsonl.gz", "wb") as f, gzip.GzipFile(fileobj=f, mode="wb", mtime=0, filename="") as g: g.write(t.read_bytes())
        shutil.copy(str(t) + ".stderr", O / f"raw/{rid}.stderr"); r["counts"] = {k: v.count(k) for k in sorted(set(v))}; e["nanoda_declarations"] = len(v)
        files = [f"raw/{rid}.jsonl.gz"]; good = r["exit"] == 0 and set(v) == {"verified"}
    r.update(id=rid, engine=name, export=role, export_sha256=e["sha256"], executable_sha256=sha(A.oxilean if name == "oxilean" else A.nanoda), raw=files, status="PASS" if good else "BLOCKED" if r["limit"] else "FAIL")
    runs.append(r); return r
for x in exports:
    if x["role"] in rec: x["records"] = rec[x["role"]]
R = {(n, k): engine(n, k) for k in ("solution", "controls", "submissions") for n in ("oxilean", "nanoda-pinned")}
cmpx = engine("oxilean", "solution", tag="-compare"); j = json.load(open(O / "raw/oxilean-solution-compare.json"))["compare"]
cmpx["supplementary"] = f"strict comparison, binder names included: established {j['established']}; {j['challenge_identical']} of {j['challenge_declarations']} records identical. See reports/binders.json"
print("lake comparator --paranoid", flush=True)
lc = run(["lake", "comparator", "--config", "comparator.json", "--paranoid", "--inadvisably-no-sandbox", "--json"], O / "raw/lake-comparator.json"); t = (O / "raw/lake-comparator.json").read_text(); g = json.loads(t[t.index("{"):])["report"]
lc.update(id="lake-comparator", engine="lake-comparator", export=None, raw=["raw/lake-comparator.json"], supplementary="no sandbox: the sources are our own, built just before", counts={k: v.get("judgement") for k, v in {**g["kernel_reports"], "statements": g["compare_statements"], "axioms": g["check_axioms"]}.items()})
lc["status"] = "PASS" if lc["exit"] == 0 and set(lc["counts"].values()) == {"success"} else "BLOCKED" if lc["limit"] else "FAIL"; runs.append(lc)
stop = engine("oxilean", "solution", wall=2, tag="-stopped")
print("accepted RLT-RV adapter", flush=True)
(O / "raw/adapter.py").write_text('''import json, sys
from rlt_sdk.lean_backends import OxiLean, statement_digest
out = {}
for f, t in zip(sys.argv[2::2], sys.argv[3::2]):
    r = OxiLean(sys.argv[1]).verify(f, [t], statement_digests={t: statement_digest(f, t)}).report
    out[t] = {"assessment": r["assessment"], "axioms_reported": r["targets"][t]["axiom_policy"].get("axioms")}
print(json.dumps(out, indent=1))
''')
run([sys.executable, O / "raw/adapter.py", A.oxilean, X["counterfeit"], "target", X["litsorry"], "Fx.target"], O / "raw/adapter.txt", env={**os.environ, "PYTHONPATH": f"{A.rv}/src:{A.rv}/sdk/src"})
try: ad = json.load(open(O / "raw/adapter.txt"))
except ValueError: ad = {}
imp = lambda *f: subprocess.run([sys.executable, HERE / "imports.py", ROOT, *f], capture_output=True, text=True)
i0 = imp(); (O / "raw/imports.txt").write_text(i0.stdout); i1 = [imp(f) for f in sorted(ROOT.glob("fixtures/R02*"))]
kern = lambda role: all(R[n, role]["status"] == "PASS" for n in ("oxilean", "nanoda-pinned")); inC = lambda *n: kern("controls") and NAT["controls"]["exit"] == 0
clean = lambda t: not (set(aH_all.get(t, [])) - set(cfg["permitted_axioms"]))
aP = W / "positives.json"; aP.write_text(json.dumps({"targets": {n: n for n in POS if n.split(".")[-1][:4] not in ("left", "lift") and not n.split(".")[-1].startswith("ZD")}}))
_, pos = aud("controls", aP, chal=None, out="positives"); aH_all = {t: v["axioms"] for t, v in pos["targets"].items()}
proved = lambda *n: pos["verdict"] == "PASS" and inC() and all(clean(C + x) and C + x in aH_all for x in n)
sub = lambda k: (kern("submissions"), refused(aX[k], "statement", "differs"), aX[k]["targets"][C + k]["axioms"])
std = sorted(cfg["permitted_axioms"]); D = lambda k: refused(aD[k], "statement", "differs")
obs = {
 "P01": ("ACCEPTED" if aS["verdict"] == "PASS" and kern("solution") and i0.returncode == 0 else "REFUSED"),
 "P02": ("PROVED" if aS["verdict"] == "PASS" and {"RLT.RH001.R0_left5_v1", "RLT.RH001.R0_lift5_v1"} <= set(aS["targets"]) else "OPEN"),
 "P03": "PROVED_8" if proved(*[x.split(".")[-1] for x in P03]) else "OPEN",
 "R03": "REFUTED" if proved("R03", "R03_N1", "R03_N2", "R03_projection", "R03_mathlib") else "OPEN", "R04": "REFUTED" if proved("R04", "R04_N1", "R04_N2", "R04_projection", "R04_mathlib") else "OPEN",
 **{k: "REFUTED+DIGEST_DIFFERS" if proved(*t) and D(k) else "OPEN" for k, t in {"D01": ["D01"], "D02": ["D02"], "D03": ["D03"], "D04": ["D04"], "D05": ["D05_a", "D05_witness", "D05_b"], "D06": ["D06_a", "D06_b"]}.items()},
 **{k: "EQUIVALENT+DIGEST_DIFFERS" if proved(k + "_equivalent") and D(k) else "OPEN" for k in ("D07", "D08")},
 "Q05": "REFUTED" if proved("Q05") else "OPEN", "Q06": "EQUIVALENT+STATEMENT_DIFFERS" if kern("submissions") and aQ["targets"][C + "Q06_equivalent"]["kind"] == "thm" and aQ["targets"][C + "Q06_equivalent"]["axioms"] == std and sub("Q06")[1] else "OPEN",
 "Q02": "STATEMENT_DIFFERS" if sub("Q02")[1] and aX["Q02"]["targets"][C + "Q02"]["kind"] == "def" else "OPEN",
 **{k: "KERNEL_ACCEPTS+STATEMENT_DIFFERS" if (s := sub(k))[0] and s[1] and s[2] == std else "OPEN" for k in ("Q01", "Q03", "Q04", "M01", "M02")},
 **{k: "KERNEL_ACCEPTS+AXIOM_REFUSED" if (s := sub(k))[0] and not s[1] and any(n in a for a in set(s[2]) - set(std)) and refused(aX[k], "axioms", n) else "OPEN" for k, n in {"A01": "planted_rh", "A02": "sorryAx", "A03": "native"}.items()},
 "A04": "AUDIT_REFUSES+ADAPTER_MISSES" if refused(aC, "axioms", "propext states") and ad.get("target", {}).get("assessment") == "VERIFIED_PASS" else "OPEN",
 "A05": "AUDIT_REFUSES+ADAPTER_MISSES" if refused(aL, "axioms", "sorryAx") and ad.get("Fx.target", {}).get("assessment") == "VERIFIED_PASS" else "OPEN",
 "R01": "AXIOM_REFUSED+CLEAN_AXIOMS_SHAPE_REFUSED" if refused(aX["A01"], "axioms", "planted_rh") and aH["R01_genuine"]["verdict"] == "PASS" and [x["check"] for x in aH["R01_circular"]["findings"]] == ["shape"] and aH["R01_circular"]["targets"][C + "R01_circular"]["axioms"] == std and kern("controls") else "OPEN",
 "R02": "IMPORT_REFUSED" if len(i1) == 2 and all(x.returncode for x in i1) else "OPEN",
 "M03": "HEADER_DIFFERS+REFUSED" if refused(aM, "header") and refused(aM, "definitions") else "OPEN",
 "E04": "BLOCKED_WITH_LIMIT" if stop["status"] == "BLOCKED" and stop["limit"] else "OPEN"}
pred = {c["id"]: c["predicted"] for c in json.load(open(REG / "controls.json"))["controls"]}
for f in ("controls-amendment.json", "addendum-001a.json"): pred.update({c["id"]: c["amended_predicted"] for c in json.load(open(REG / "amendment-001" / f))["controls"]})
codes = json.load(open(HERE / "predicted-codes.json"))
def record():
    ctl = [{"id": k, "predicted": pred[k], "predicted_code": codes[k], "observed_code": obs.get(k, "PENDING"), "match": obs.get(k, "PENDING") == codes[k]} for k in pred]
    r = {"format": "rlt-rh-001/evidence-1", "registration_commit": "d737f9d9585041fbc6d148c4f1fb8b18611faf06", "candidate_commit": git("rev-parse", "HEAD"), "tree_clean": git("status", "--porcelain", "--", str(REG)) == "",
     "written_sources": [{"path": f"sources/{n}", "sha256": sha(REG / "sources" / n)} for n in ("rh_invariance_projection_v2.tex", "rh_invariance_projection.tex")],
     "source_files": {str(p.relative_to(ROOT)): sha(p) for p in sorted(ROOT.rglob("*")) if p.is_file() and not {".lake", "out", "__pycache__"} & set(p.relative_to(ROOT).parts)},
     "environment": {"lean": aS and json.load(open(ref))["lean"], "mathlib_commit": git("-C", ".lake/packages/mathlib", "rev-parse", "HEAD"), "os": platform.platform(), "python": platform.python_version()},
     "statements": [{"lean_name": n, **v} for n, v in aS["targets"].items()], "target": {"constant": "RiemannHypothesis", "module": "Mathlib.NumberTheory.LSeries.RiemannZeta"},
     "axioms": json.load(open(ref))["axioms"], "exports": exports, "native": NAT, "runs": runs, "controls": ctl,
     "dependency_assessment": "NOT_ASSESSED by RLT-RV until RV-DEV-018 is accepted; tools/audit.py applies its literal rule as developer evidence only",
     "actor": {"role": A.role, "ai_assistance": "Claude (Anthropic)"}, "acceptance": "PENDING", "deviations": [c["id"] for c in ctl if not c["match"]]}
    (O / "RECORD.json").write_text(json.dumps(r, indent=1) + "\n"); evidence.seal(O); return r
# evidence controls, on copies
obs.update(E01="REFUSED_SEAL", E02="REFUSED_RAW_MISSING", E03="REFUSED_OTHER_EXPORT"); record(); base = evidence.check(O)
def tampered(f, reseal=True):
    with tempfile.TemporaryDirectory(dir=W) as t:
        d = Path(t) / "e"; shutil.copytree(O, d); f(d)
        if reseal: evidence.seal(d)
        return evidence.check(d)
def flip(d): p = d / "reports/axiom-reference.json"; b = bytearray(p.read_bytes()); b[9] ^= 1; p.write_bytes(b)
e1 = tampered(flip, False); e2 = tampered(lambda d: (d / "raw/oxilean-solution.json").unlink()); e3 = tampered(lambda d: shutil.copy(d / "raw/oxilean-controls.json", d / "raw/oxilean-solution.json"))
obs["E01"] = "REFUSED_SEAL" if not base and e1 and all(x.startswith("seal") for x in e1) else "OPEN"
obs["E02"] = "REFUSED_RAW_MISSING" if any("raw output missing" in x for x in e2) else "OPEN"
obs["E03"] = "REFUSED_OTHER_EXPORT" if any("another export" in x for x in e3) else "OPEN"
(O / "raw/evidence-controls.json").write_text(json.dumps({"untouched": base, "E01": e1, "E02": e2, "E03": e3}, indent=1))
r = record(); bad = evidence.check(O); n = sum(c["match"] for c in r["controls"])
print(f"controls {n}/33, deviations {r['deviations']}; evidence {'PASS' if not bad else bad}; audit {aS['verdict']}; engines {[(x['id'], x['status']) for x in runs]}"); sys.exit(bool(bad) or n != 33 or aS["verdict"] != "PASS")
