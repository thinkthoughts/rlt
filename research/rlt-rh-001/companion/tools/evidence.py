#!/usr/bin/env python3
"""Seal and check a frozen evidence directory.  evidence.py seal DIR | check DIR
The check recomputes what a record claims from the raw files: it fails closed on anything missing."""
import gzip, hashlib, json, sys
from pathlib import Path
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()
def files(d): return sorted((p for p in Path(d).rglob("*") if p.is_file() and p.name != "SHA256SUMS"), key=lambda p: p.relative_to(d).as_posix())
def seal(d): (Path(d) / "SHA256SUMS").write_text("".join(f"{sha(p)}  {p.relative_to(d).as_posix()}\n" for p in files(d)))
def check(d):
    d = Path(d); bad = []
    try: want = dict(reversed(l.split("  ", 1)) for l in (d / "SHA256SUMS").read_text().splitlines())
    except OSError: return ["seal: SHA256SUMS is missing"]
    have = {p.relative_to(d).as_posix(): sha(p) for p in files(d)}
    bad += [f"seal: {k}" for k in sorted(set(want) ^ set(have))] + [f"seal: {k} changed" for k in want if k in have and want[k] != have[k]]
    r = json.loads((d / "RECORD.json").read_text()); ex = {e["role"]: e for e in r["exports"]}
    for x in r["runs"]:
        n = x["id"]
        if x["status"] not in ("PASS", "FAIL", "BLOCKED", "NOT_RUN"): bad.append(f"run {n}: unknown status")
        if x["status"] == "BLOCKED" and not x.get("limit"): bad.append(f"run {n}: BLOCKED without its limit")
        if x["status"] != "PASS": continue
        if x["exit"] != 0: bad.append(f"run {n}: PASS with exit {x['exit']}")
        miss = [f for f in x["raw"] if not (d / f).is_file()]
        if miss or not x["raw"]: bad.append(f"run {n}: raw output missing {miss}"); continue
        if x["engine"] == "lake-comparator":
            t = (d / x["raw"][0]).read_text(); g = json.loads(t[t.index("{"):])["report"]
            if {v["judgement"] for v in [*g["kernel_reports"].values(), g["compare_statements"], g["check_axioms"]]} != {"success"}: bad.append(f"run {n}: a step failed")
            continue
        e = ex[x["export"]]
        if x["engine"] == "oxilean":
            j = json.loads((d / x["raw"][0]).read_text()); t = j["totals"]
            if j["input"]["sha256"] != e["sha256"]: bad.append(f"run {n}: report is about another export")
            if (t["verified"], t["unsupported"], t["rejected"]) != (e["records"], 0, 0): bad.append(f"run {n}: totals {t} against {e['records']} records")
        if x["engine"] == "nanoda-pinned":
            v = [json.loads(l)["verdict"] for l in gzip.open(d / x["raw"][0], "rt") if l.startswith("{")]
            if len(v) != e["nanoda_declarations"] or set(v) != {"verified"}: bad.append(f"run {n}: {len(v)} verdicts, {sorted(set(v))}")
            if x["export_sha256"] != e["sha256"]: bad.append(f"run {n}: bound to another export")
    c = r["controls"]
    if len(c) != 33 or len({x["id"] for x in c}) != 33: bad.append(f"controls: {len(c)} of 33")
    bad += [f"control {x['id']}: match is not derived" for x in c if x["match"] != (x["observed_code"] == x["predicted_code"])]
    if r["acceptance"] != "PENDING": bad.append("acceptance is set only by the independent reviewer, in a separate file")
    return bad
if __name__ == "__main__":
    if sys.argv[1] == "seal": seal(sys.argv[2])
    b = check(sys.argv[2]); print("REFUSED\n" + "\n".join(b) if b else "PASS"); sys.exit(bool(b))
