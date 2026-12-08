"""Reuse the accepted PDE-001 typed-name parser; audit PDE-002 root coverage."""
import hashlib
import sys
from pathlib import Path

sys.path.insert(0,str(Path(__file__).resolve().parents[2]/"pde-001"/"correspondence"))
from audit_export import parse, require

SPECS = {
    "interval": ("RltPde002B", [f"case_{i:04d}_{f}" for i in range(1,334) for f in ("lo","hi")],
        "811e480b51af22c5d0b1f08ca13490d31e34373eae56f9fea2eda0253216529d",
        "acee918d3935e0e166290d1b159650c7b74e5571f8642128a22082520b5ec8ce"),
    "domain": ("RltPde002CDomain", [f"D{i:02d}" for i in range(1,23)],
        "00d7d8bb8cf78a7edbbaf681c57e64e27798fac6659b34b43536830520bdad1e",
        "41d3eb11cce57e7c976af8fd44b7d92043b18a4a2ccae75658e5b41eb275ed6e"),
}

def main():
    base = Path(sys.argv[1])
    for label,(ns,ids,eh,rh) in SPECS.items():
        data = (base/f"{label}.ndjson").read_bytes()
        roots = (base/f"{label}-roots.txt").read_bytes()
        require(hashlib.sha256(data).hexdigest()==eh,"export digest")
        require(hashlib.sha256(roots).hexdigest()==rh,"roots digest")
        expected = {(ns,i) for i in ids}
        require(roots.decode().splitlines()==[ns+"."+i for i in ids],"root order")
        thms,records = parse(data)
        own = {n for n in thms if n[:1]==(ns,)}
        direct = {n for n in own if len(n)==2}
        require(direct==expected,"direct theorem inventory")
        require(all(thms[n]==1 for n in own),"duplicate research theorem")
        aux = own-direct
        require(all(n[:2] in expected for n in aux),"unexpected auxiliary theorem")
        print(label, "direct roots:",len(direct),"auxiliary theorems:",len(aux))
        print("Auxiliary suffix inventory:",sorted({repr(n[2:]) for n in aux}))
        print("Total theorem records:",sum(thms.values()))
        print(label,"ROOT COVERAGE: PASS")

if __name__=="__main__":
    main()
