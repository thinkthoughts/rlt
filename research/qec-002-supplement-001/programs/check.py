"""QSN-001 review: independent recomputation of the statements P1 to P4. Imports nothing from RLT.
usage: python3 -I check.py QEC_FOLDER EXHAUSTIVE_OUT EXHAUSTIVE_COUNTS   (QEC_FOLDER holds qec-002a and qec-002b)"""
import json, sys
from math import comb
from pathlib import Path
src, found, counts = map(Path, sys.argv[1:4]); W = 7
A, B = [(9, 0), (0, 1), (0, 2)], [(0, 0), (10, 0), (11, 0)]
G = [(x, y) for x in range(15) for y in range(3)]
add = lambda g, h: ((g[0] + h[0]) % 15, (g[1] + h[1]) % 3)
def odd(items):
    s = set()
    for i in items: s ^= {i}
    return frozenset(s)
d2 = lambda f: odd([(add(g, a), 0) for g in f for a in A] + [(add(g, b), 1) for g in f for b in B])
d1 = lambda u: odd([add(g, m) for g, j in u for m in (B if j == 0 else A)])
Q = [(g, j) for j in (0, 1) for g in G]
face = lambda g: 3 * (-g[0] % 15) + (-g[1] % 3)          # the registered encoding, used only to read RLT files
qubit = {q: 45 * q[1] + face(q[0]) for q in Q}; back = {i: q for q, i in qubit.items()}; facet = {face(g): g for g in G}
mask = lambda u: sum(1 << qubit[q] for q in u); unmask = lambda m: frozenset(back[i] for i in range(90) if m >> i & 1)
def rank(vectors):
    piv = {}
    for v in vectors:
        while v and v.bit_length() in piv: v ^= piv[v.bit_length()]
        if v: piv[v.bit_length()] = v
    return len(piv)
ok = True
def say(name, good, note=""):
    global ok; ok &= bool(good); print(f"{'ok   ' if good else 'WRONG'} {name}{': ' + str(note) if note != '' else ''}")
# exhaustive search
own = lambda i: (G[i % 45], i // 45)
ex = {frozenset(own(int(i)) for i in l.split()[1:]) for l in found.read_text().splitlines()}
n = {}
for l in counts.read_text().splitlines(): w, c = map(int, l.split()); n[w] = n.get(w, 0) + c
say("exhaustive search visited every subset of weight <= 7", n == {w: comb(90, w) for w in range(W + 1)}, sum(n.values()))
# second search: repair the first violated check. If u is a cycle containing S and S violates check c, then u - S has a qubit on c.
near = {c: [q for q in Q if c in d1([q])] for c in G}; got = {frozenset()}; visited = set()
def grow(S):
    if S in visited: return
    visited.add(S); bad = d1(S)
    if not bad: got.add(S)
    if len(S) < W and 3 * (W - len(S)) >= len(bad):          # each qubit touches three checks
        for q in (near[min(bad)] if bad else Q):
            if q not in S: grow(S | {q})
for q in Q: grow(frozenset([q]))
z7 = {int(l) for l in (src / "qec-002a/Z7.txt").read_text().split()}
say("second search agrees", got == ex, f"{len(got)} cycles, {len(visited)} partial sets")
say("all are cycles of weight <= 7", all(not d1(u) and len(u) <= W for u in ex))
say("the list equals Z7.txt", {mask(u) for u in ex} == z7 and len(z7) == 46, f"{len(ex)}; weights {sorted({len(u) for u in ex})}")
gens = {d2([g]) for g in G}
say("the 45 nonzero cycles are the 45 face generators, so all 46 are boundaries", ex - {frozenset()} == gens and len(gens) == 45)
W_ = [tuple(map(int, l.split())) for l in (src / "qec-002b/W.txt").read_text().splitlines()]
say("the 46 recorded certificates", len(W_) == 46 and {u for u, _ in W_} == z7 and all(mask(d2([facet[i] for i in range(45) if c >> i & 1])) == u for u, c in W_))
D2 = [mask(d2([g])) for g in G]; r2 = rank(D2); r1 = rank([sum(1 << face(c) for c in d1([q])) for q in Q])
say("d1 d2 = 0", all(not d1(d2([g])) for g in G)); say("ranks", (r2, r1) == (41, 41), (r2, r1)); say("k = 90 - 41 - 41", 90 - r1 - r2 == 8, 90 - r1 - r2)
r = json.loads((src / "qec-002b/ranks.json").read_text()); f = {}
def walk(o, p=""):
    for k, v in (o.items() if isinstance(o, dict) else []): f[k] = v; walk(v)
walk(r); u, h = int(f["u"]), int(f["h"]); c = unmask(u)
say("weight-10 vector is a cycle", not d1(c) and len(c) == 10, len(c))
say("it is outside the boundaries, by rank", rank(D2 + [u]) == r2 + 1)
say("and by its certificate", all((h & b).bit_count() % 2 == 0 for b in D2) and (h & u).bit_count() % 2 == 1)
print("INDEPENDENT_CHECK=" + ("PASS" if ok else "FAIL")); sys.exit(not ok)
