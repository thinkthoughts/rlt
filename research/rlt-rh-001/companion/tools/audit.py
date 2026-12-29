#!/usr/bin/env python3
"""RLT-RH-001 declaration-level audit of a lean4export 3.1.0 file. Standard library only.

It reads the export on its own, apart from Lean, OxiLean, Nanoda and RLT-RV, and decides:
  header       the export names the registered Lean version and commit
  axioms       every axiom RECORD OF THE WHOLE FILE is permitted, by name and by statement
  statement    the target's statement equals the challenge's (binder names ignored)
  definitions  every other challenge record occurs in the solution, unchanged
  safety       nothing unsafe or partial under the target
  shape        constants that must, or must not, lie under a target; R3 is R4 applied to riemannZeta
A literal rests on the constants through which Lean's kernel unfolds it (the rule of RV-DEV-018).
It checks no proof: that is the engines' part.
"""
import argparse, hashlib, json, sys
from array import array

LIT = {"nat": ["Nat"], "str": ["String", "String.ofList", "Char.ofNat"]}
H = lambda *p: hashlib.sha256(b"\x00".join(x if isinstance(x, bytes) else str(x).encode() for x in p)).digest()


class Export:
    def __init__(self, path, strict=False):
        # strict: also keep a digest of every expression that counts binder names and binder kinds
        self.strict = [] if strict else None; self.binder = {}
        self.path, self.sha = path, hashlib.sha256()
        self.names, self.levels, self.ex = {0: ""}, {0: H("zero")}, []
        self.kid, self.off = array("q"), array("q", [0])   # child expressions of node i: kid[off[i]:off[i+1]]
        self.con = {}                                       # node -> constants named there
        self.dec, self.meta, self.owner = {}, None, {}
        with open(path, "rb") as f:
            for raw in f:
                self.sha.update(raw)
                if raw.strip():
                    self._line(json.loads(raw))
        self.sha = self.sha.hexdigest()

    def _add(self, i, h, kids, con=None, binder=None):
        if i != len(self.ex):
            raise SystemExit(f"{self.path}: expression {i} out of order")
        if self.strict is not None:
            if binder: self.binder[i] = binder
            self.strict.append(hashlib.sha256(h + b"".join(self.strict[k] for k in kids) + repr(binder).encode()).digest()[:16])
        self.ex.append(h); self.kid.extend(kids); self.off.append(len(self.kid))
        if con:
            self.con[i] = con

    def _line(self, d):
        if "ie" in d:
            i = d["ie"]; e = self.ex
            if "app" in d:
                x = d["app"]; return self._add(i, H("app", e[x["fn"]], e[x["arg"]]), (x["fn"], x["arg"]))
            if "const" in d:
                x = d["const"]; n = self.names[x["name"]]
                return self._add(i, H("const", n, *[self.levels[u] for u in x["us"]]), (), [n])
            for k in ("lam", "forallE"):
                if k in d:
                    x = d[k]; return self._add(i, H(k, e[x["type"]], e[x["body"]]), (x["type"], x["body"]), None, (self.names[x["name"]], x["binderInfo"]))
            if "bvar" in d: return self._add(i, H("bvar", d["bvar"]), ())
            if "sort" in d: return self._add(i, H("sort", self.levels[d["sort"]]), ())
            if "letE" in d:
                x = d["letE"]
                return self._add(i, H("let", e[x["type"]], e[x["value"]], e[x["body"]]), (x["type"], x["value"], x["body"]), None, (self.names[x["name"]], "let"))
            if "proj" in d:
                x = d["proj"]; n = self.names[x["typeName"]]
                return self._add(i, H("proj", n, x["idx"], e[x["struct"]]), (x["struct"],), [n])
            if "natVal" in d: return self._add(i, H("nat", d["natVal"]), (), LIT["nat"])
            if "strVal" in d: return self._add(i, H("str", json.dumps(d["strVal"])), (), LIT["str"])
            raise SystemExit(f"{self.path}: unknown expression {sorted(d)}")
        if "in" in d:
            if "str" in d: p, s = d["str"]["pre"], d["str"]["str"]
            else: p, s = d["num"]["pre"], f"#{d['num']['i']}"
            self.names[d["in"]] = (self.names[p] + "." if p else "") + s
            return
        if "il" in d:
            L = self.levels
            if "succ" in d: v = H("succ", L[d["succ"]])
            elif "param" in d: v = H("param", self.names[d["param"]])
            elif "max" in d: v = H("max", *[L[x] for x in d["max"]])
            elif "imax" in d: v = H("imax", *[L[x] for x in d["imax"]])
            else: raise SystemExit(f"{self.path}: unknown level {sorted(d)}")
            L[d["il"]] = v; return
        if "meta" in d: self.meta = d["meta"]; return
        (kind, body), = d.items()
        if kind == "inductive":
            own = [self.names[x["name"]] for k in ("types", "ctors", "recs") for x in body[k]]
        elif kind in ("axiom", "def", "thm", "opaque", "quot"):
            own = [self.names[body["name"]]]
        else: raise SystemExit(f"{self.path}: unknown record {kind}")
        for n in own:
            if n in self.dec: raise SystemExit(f"{self.path}: {n} declared twice")
            self.dec[n] = (kind, body)
            self.owner[n] = own

    def roots(self, body, only=None):
        out = []
        def go(x, k=None):
            if isinstance(x, dict):
                for a, b in x.items(): go(b, a)
            elif isinstance(x, list):
                for b in x: go(b, k)
            elif k in ("type", "value", "rhs") and (only is None or k in only): out.append(x)
        go(body); return out

    def canon(self, x, k=None):
        if isinstance(x, dict): return {a: self.canon(b, a) for a, b in sorted(x.items())}
        if isinstance(x, list): return [self.canon(b, k) for b in x]
        if k in ("type", "value", "rhs"): return self.ex[x].hex()
        if k in ("name", "all", "ctors", "levelParams", "induct", "ctor") and isinstance(x, int): return self.names[x]
        return x

    def record(self, n):
        kind, body = self.dec[n]
        return hashlib.sha256(json.dumps([kind, self.canon(body)], sort_keys=True).encode()).hexdigest()

    def statement(self, n):
        """Statement of a theorem or axiom; for a Prop-valued `def`, the proposition itself."""
        kind, b = self.dec[n]
        e = b["value"] if kind == "def" else b["type"]
        return hashlib.sha256(json.dumps([[self.names[p] for p in b["levelParams"]], self.ex[e].hex()]).encode()).hexdigest()

    def closure(self, targets):
        seen, missing, vis = set(), set(), bytearray(len(self.ex)); todo = list(targets)
        while todo:
            n = todo.pop()
            if n in seen: continue
            if n not in self.dec: missing.add(n); continue
            seen.add(n); todo += self.owner[n]
            st = self.roots(self.dec[n][1])
            while st:
                i = st.pop()
                if vis[i]: continue
                vis[i] = 1
                if i in self.con: todo += self.con[i]
                st += self.kid[self.off[i]:self.off[i + 1]]
        return seen, missing

    def mentions(self, e, name):
        st, vis = [e], set()
        while st:
            i = st.pop()
            if i in vis: continue
            vis.add(i)
            if name in self.con.get(i, ()): return True
            st += self.kid[self.off[i]:self.off[i + 1]]
        return False

    def spine(self, e):
        args = []
        while self.off[e + 1] - self.off[e] == 2 and H("app", self.ex[self.kid[self.off[e]]], self.ex[self.kid[self.off[e] + 1]]) == self.ex[e]:
            args.append(self.kid[self.off[e] + 1]); e = self.kid[self.off[e]]
        return self.con.get(e, [None])[0], [self.con.get(a, [None])[0] for a in reversed(args)]


def binders(x, c):
    """Challenge records that differ only once binder names and kinds count. The ordinary record digest covers
    everything else, so an equal digest beside an unequal strict one leaves names and kinds as the sole difference."""
    out, real = {}, []
    for n in sorted(c.dec):
        if n == "sorryAx": continue
        if n not in x.dec: real.append(n); continue
        by_sorry = c.dec[n][0] == "thm" and "sorryAx" in c.closure([n])[0] if n.startswith("RLT.RH001.") else False
        only = ("type",) if by_sorry else None
        if by_sorry: same = x.statement(n) == c.statement(n)
        else: same = x.record(n) == c.record(n)
        if not same: real.append(n); continue
        for i, j in zip(x.roots(x.dec[n][1], only), c.roots(c.dec[n][1], only)):
            st, seen = [(i, j)], set()
            while st:
                a, b = st.pop()
                if (a, b) in seen or x.strict[a] == c.strict[b]: continue
                seen.add((a, b))
                if x.binder.get(a) != c.binder.get(b): out.setdefault(n, set()).add(f"{x.binder.get(a)} against {c.binder.get(b)}")
                st += zip(x.kid[x.off[a]:x.off[a + 1]], c.kid[c.off[b]:c.off[b + 1]])
    return {"format": "rlt-rh-001/binder-report-1", "export_sha256": x.sha, "challenge_sha256": c.sha, "records_compared": len(c.dec) - ("sorryAx" in c.dec),
            "differ_beyond_binders": real, "differ_in_binders_only": {k: sorted(v) for k, v in out.items()}}


def audit(x, ref, chal, cfg):
    """cfg: targets {solution name: challenge name}, require/forbid {target: [constants]}, apply {target: [head, first argument]}"""
    F, info = [], {}
    f = lambda check, msg: F.append({"check": check, "detail": msg})
    lean = (x.meta or {}).get("lean", {})
    if lean != ref["lean"]: f("header", f"export names {lean}")
    axs = {n: x.statement(n) for n, (k, _) in x.dec.items() if k == "axiom"}
    info["axiom_records"] = axs
    for n, s in sorted(axs.items()):
        if n not in ref["axioms"]: f("axioms", f"{n} is outside the policy")
        elif s != ref["axioms"][n]: f("axioms", f"{n} states something else than Lean's {n}")
    info["targets"] = {}
    cn = set(chal.dec) if chal else set()
    if chal:
        if chal.meta["lean"] != ref["lean"]: f("header", f"challenge names {chal.meta['lean']}")
        # a challenge theorem closed by `sorry` is a statement to be proved: it counts through the targets
        held = {n for n in cn if n == "sorryAx" or (chal.dec[n][0] == "thm" and chal.spine(chal.dec[n][1]["value"])[0] == "sorryAx")}
        diff = [n for n in sorted(cn - held) if n not in cfg["targets"].values()
                and (n not in x.dec or x.record(n) != chal.record(n))]
        info["challenge_records_compared"] = len(cn - held - set(cfg["targets"].values()))
        if diff: f("definitions", f"{len(diff)} challenge records differ or are missing: {diff[:5]}")
    for t, c in cfg["targets"].items():
        if t not in x.dec: f("statement", f"{t} is missing"); continue
        kind = x.dec[t][0]; r = {"kind": kind, "statement": x.statement(t)}; info["targets"][t] = r
        want = chal.dec[c][0] if chal and c in chal.dec else "thm"
        if kind != want: f("statement", f"{t} is a {kind}, a {want} is required")
        if chal and (c not in chal.dec or chal.statement(c) != r["statement"]): f("statement", f"{t} differs from {c}")
        clo, miss = x.closure([t])
        if miss: f("closure", f"{t} rests on undeclared {sorted(miss)[:5]}")
        r["constants"] = len(clo); r["axioms"] = sorted(n for n in clo if x.dec[n][0] == "axiom")
        bad = [n for n in clo if x.dec[n][1].get("isUnsafe") or x.dec[n][1].get("safety", "safe") != "safe"]
        if bad: f("safety", f"{t} rests on {sorted(bad)[:5]}")
        r["types_naming_RiemannHypothesis"] = sorted(n for n in clo if x.dec[n][0] in ("thm", "axiom") and x.mentions(x.dec[n][1]["type"], "RiemannHypothesis"))
        for n in cfg.get("require", {}).get(t, []):
            if n not in clo: f("shape", f"{t} does not rest on {n}")
        for n in cfg.get("forbid", {}).get(t, []):
            if n in clo: f("shape", f"{t} rests on {n}")
        if t in cfg.get("apply", {}) and kind == "thm":
            h, a = x.spine(x.dec[t][1]["value"]); r["proof_head"] = [h] + a
            if [h] + a[:1] != cfg["apply"][t]: f("shape", f"the proof of {t} is {[h] + a}")
    return {"format": "rlt-rh-001/audit-1", "export_sha256": x.sha, "challenge_sha256": chal.sha if chal else None,
            "records": len({id(b) for _, b in x.dec.values()}), "constants": len(x.dec), "verdict": "REFUSED" if F else "PASS", "findings": F, **info}


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("export"); ap.add_argument("--challenge"); ap.add_argument("--reference")
    ap.add_argument("--config", action="append", default=[], help="JSON file: one configuration, or an object of named ones under 'cases'")
    ap.add_argument("--make-reference", action="store_true"); ap.add_argument("--binders", action="store_true"); ap.add_argument("--out"); a = ap.parse_args()
    x = Export(a.export, a.binders)
    if a.binders:
        doc = binders(x, Export(a.challenge, True)); rc = int(bool(doc["differ_beyond_binders"]))
    elif a.make_reference:
        doc = {"format": "rlt-rh-001/axiom-reference-1", "source_export_sha256": x.sha, "lean": x.meta["lean"],
               "axioms": {n: x.statement(n) for n in ("propext", "Classical.choice", "Quot.sound")}}
        rc = 0
    else:
        ref = json.load(open(a.reference)); chal = Export(a.challenge) if a.challenge else None; docs = {}
        for c in a.config:
            j = json.load(open(c)); docs.update({k: audit(x, ref, chal, v) for k, v in (j["cases"] if "cases" in j else {"genuine": j}).items()})
        doc = docs if len(docs) != 1 else next(iter(docs.values())); rc = int(any(d["findings"] for d in docs.values()))
    s = json.dumps(doc, indent=1) + "\n"
    open(a.out, "w").write(s) if a.out else print(s)
    return rc


if __name__ == "__main__":
    sys.exit(main())
