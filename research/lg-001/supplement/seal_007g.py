#!/usr/bin/env python3
"""Seal observed replay records; not an authenticity or independent acceptance certificate."""
import hashlib
import json
import pathlib
import subprocess
import sys

def require(ok, message):
    if not ok:
        raise SystemExit(message)

def read(p):
    require(p.is_file() and not p.is_symlink(), "Missing or linked evidence: "+str(p))
    return p.read_bytes()

require(len(sys.argv)==5, "usage: seal_007g.py DEVELOPMENT FRESH COMPUTATION NEW_OUTPUT")
dev, fresh, comp, out = map(lambda p:pathlib.Path(p).resolve(),sys.argv[1:])
require(not out.exists(), "Output already exists")
require(all(out!=p and p not in out.parents and out not in p.parents for p in (dev,fresh,comp)), "Output must be separate")
src=pathlib.Path(__file__).resolve().parent
require((fresh/"replay-commit.txt").read_text().strip()=="fef424ce53f0c6c953f999ee810b9f21896438f6","Unexpected replay commit")
require((fresh/"status.txt").read_text().strip()=="FRESH PROJECT BUILD AND AXIOM AUDIT: PASS; acceptance PENDING","Fresh status mismatch")
records=json.loads(read(fresh/"validated-audit.json"))
require(records["public"]==149 and records["environment"]==373 and records["axiom_policy"]=="PASS","Audit summary mismatch")
for f in ("Audit007C.log","Statements007E.log"):
    require(read(dev/f)==read(fresh/f),"Evidence mismatch: "+f)
require(sorted(read(dev/"Audit007D.log").splitlines())==sorted(read(fresh/"Audit007D.log").splitlines()),"Environment evidence mismatch")
subprocess.run([sys.executable,"-I","-S","-B","-O",str(src/"validate_007d.py"),str(fresh/"Audit007C.log"),str(fresh/"Audit007D.log")],check=True)
for script,filename in (("replay_checks.py","computational.json"),("supplement_checks.py","boundary.json")):
    subprocess.run([sys.executable,"-I","-S","-B","-O",str(src.parent/script),"computation",str(comp/filename)],check=True)
modules=("TwoValue","ShiftedWindow","Peeling","IdealRows","Correspondence","PartitionLists","Recursion","StatementCoverage")
require({p.name for p in (fresh/"olean").glob("*.olean")}=={m+".olean" for m in modules},"Compiled inventory mismatch")
files={}
for name in ("Audit007C.log","Audit007D.log","Statements007E.log"):
    files["development/"+name]=read(dev/name)
for name in ("Audit007C.log","Audit007D.log","Statements007E.log","validated-audit.json","source-manifest.json","replay-commit.txt","lean-version.txt","mathlib-lock.json","dependency-preflight.json","dependency-lean-path.txt","status.txt",*(m+".log" for m in modules)):
    files["fresh/"+name]=read(fresh/name)
for name in ("computational.json","boundary.json"):
    files["computation/"+name]=read(comp/name)
# Record binary identities without copying compiled artifacts into the public report.
binary_hashes={m+".olean":hashlib.sha256(read(fresh/"olean"/(m+".olean"))).hexdigest() for m in modules}
files["fresh/olean-sha256.json"]=(json.dumps(binary_hashes,sort_keys=True,indent=2)+"\n").encode()
out.mkdir(parents=True,exist_ok=False)
for name,data in files.items():
    p=out/name
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_bytes(data)
manifest={n:hashlib.sha256(v).hexdigest() for n,v in sorted(files.items())}
(out/"SHA256SUMS").write_text("".join(h+"  "+n+"\n" for n,h in manifest.items()))
print(json.dumps({"sealed_files":len(files),"binary_identities":len(binary_hashes),"correspondence":"PASS","acceptance":"PENDING","manifest_sha256":hashlib.sha256((out/"SHA256SUMS").read_bytes()).hexdigest()},indent=2))
