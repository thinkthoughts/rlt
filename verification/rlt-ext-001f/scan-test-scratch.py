import re,os,sys,collections
root=sys.argv[1]
d=os.path.join(root,'cli/tests')
for fn in sorted(os.listdir(d)):
    if not fn.endswith('.rs'): continue
    src=open(os.path.join(d,fn)).read()
    # split into functions
    fns=[(m.start(),m.group(2),bool(m.group(1))) for m in re.finditer(r'(#\[test\]\s*)?\bfn\s+(\w+)\s*\(',src)]
    bodies={}
    for i,(st,name,is_test) in enumerate(fns):
        en=fns[i+1][0] if i+1<len(fns) else len(src)
        bodies[name]=(is_test,src[st:en])
    tests=[n for n,(t,_) in bodies.items() if t]
    helpers=[n for n,(t,_) in bodies.items() if not t]
    # literal scratch names: first string arg to scratch-like helpers, and literal target/ paths
    lit=collections.defaultdict(set)
    def lits(body):
        out=set()
        for m in re.finditer(r'\b(scratch\w*|mini_root|scratch_root)\(\s*(?:&?\w+,\s*)?"([^"{}]+)"',body):
            out.add(m.group(1)+':'+m.group(2))
        for m in re.finditer(r'"(target/[^"{}]+)"',body):
            out.add('path:'+m.group(1))
        return out
    # transitive helper literals
    hl={h:lits(bodies[h][1]) for h in helpers}
    calls={n:set(h for h in helpers if re.search(r'\b'+h+r'\s*\(',bodies[n][1]) and h!=n) for n in bodies}
    def closure(n,seen=None):
        seen=seen or set(); out=set()
        for h in calls[n]:
            if h in seen: continue
            seen.add(h); out|=hl[h]|closure(h,seen)
        return out
    for t in tests:
        for l in lits(bodies[t][1])|closure(t):
            lit[l].add(t)
    for l,ts in sorted(lit.items()):
        if len(ts)>1:
            print(f"{fn}\t{l}\t{len(ts)} tests\t{' '.join(sorted(ts))[:200]}")
