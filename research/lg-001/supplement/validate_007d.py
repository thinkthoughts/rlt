"""Validate development audit logs; does not authenticate compiled dependencies."""
import json
import re
import sys
from pathlib import Path
from collections import Counter

def require(ok, msg):
    if not ok:
        raise SystemExit(msg)

root = Path(__file__).resolve().parent
m = json.loads((root / "audit-007c-manifest.json").read_text())
expected = set(m["public_declarations"])
allowed = set(m["allowed_axioms"])
modules = {Path(p).stem for p in m["git_blob_sha1"]}
require(len(sys.argv) == 3, "usage: validate_007d.py public.log environment.log")
public = {}
for line in Path(sys.argv[1]).read_text().splitlines():
    match = re.fullmatch(r"'([^']+)' (?:depends on axioms: \[(.*)\]|does not depend on any axioms)", line)
    require(match is not None, "Unexpected public log line: " + line)
    name, ax = match.groups()
    require(name not in public, "Duplicate public declaration: " + name)
    public[name] = set(ax.split(", ") if ax else [])
require(set(public) == expected, "Public name inventory mismatch")
require(all(a <= allowed for a in public.values()), "Public axiom policy failure")
records = {}
owners = Counter()
total = None
for line in Path(sys.argv[2]).read_text().splitlines():
    fields = line.split("\t")
    if fields[0] == "LG007D":
        require(len(fields) == 4, "Malformed environment record")
        _, mod, name, ax = fields
        require(mod in modules and name not in records, "Module or duplicate-name failure")
        records[name] = set(ax.split(",") if ax else [])
        owners[mod] += 1
    elif fields[0] == "LG007D_TOTAL":
        require(len(fields) == 2 and total is None, "Malformed or duplicate total")
        total = int(fields[1])
    else:
        require(False, "Unexpected environment log line: " + line)
require(total == len(records), "Environment count mismatch")
require(set(owners) == modules, "Missing module")
require(expected <= set(records), "Public declaration missing in environment")
require(all(records[n] == a for n, a in public.items()), "Axiom correspondence mismatch")
require(all(a <= allowed for a in records.values()), "Environment axiom policy failure")
private = [n for n in records if n.startswith("_private.PartitionLists.") and n.endswith(".RltLg.PartitionLists.toList_get")]
require(len(private) == 1, "Private helper identity unresolved")
print(json.dumps({"public": len(public), "environment": len(records), "additional": len(records)-len(public), "private_helper": private[0], "by_module": dict(sorted(owners.items())), "axiom_policy": "PASS", "acceptance": "PENDING"}, indent=2))
