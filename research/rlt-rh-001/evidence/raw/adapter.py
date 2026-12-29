import json, sys
from rlt_sdk.lean_backends import OxiLean, statement_digest
out = {}
for f, t in zip(sys.argv[2::2], sys.argv[3::2]):
    r = OxiLean(sys.argv[1]).verify(f, [t], statement_digests={t: statement_digest(f, t)}).report
    out[t] = {"assessment": r["assessment"], "axioms_reported": r["targets"][t]["axiom_policy"].get("axioms")}
print(json.dumps(out, indent=1))
