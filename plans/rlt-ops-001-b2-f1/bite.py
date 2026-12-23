#!/usr/bin/env python3
"""Do the tests bite? Each altered copy of b2send.py must make its test fail."""
import os, pathlib, subprocess, sys, tempfile
H = pathlib.Path(__file__).resolve().parent
CASES = [('raise Refused(f"cannot tell whether the object exists, the listing failed: {e}")', "return [], []", "F4_listing_faults"), ('r.get("Prefix") == prefix', "True", "F4_listing_faults"), ('r.get("IsTruncated") is False', "True", "F4_listing_faults"), ('.get("HTTPStatusCode") == 200 and', ".get('HTTPStatusCode') and", "F4_listing_faults"),
 ('need(not d, "an object with this name existed', 'need(True, "an object with this name existed', "F3_duplicates"), ("return v[0] if v else None", "return None", "F3_duplicates"), ('[x for x in v if x["Key"] == key]', "v", "F3_neighbour_is_no_duplicate"),
 ('need(v, f"the listing shows no', 'need(True, f"the listing shows no', "F5_proof_first"), ('need(p["VersionId"] in', "need(True or 0 in", "F5_proof_first"), ('need(o["ObjectLockMode"] == self.c["mode"] and', "need(True or", "F5_proof_first"), ("need(h in {", "need(True or h in {", "F5_proof_first"), ('need(self.named(absent) == ([], []),', "need(True,", "F5_proof_first"),
 ("need(len(v) == 1 and not d,", "need(v,", "F6_race"), ('v[0].get("Size") == self.size and', "", "F6_size"), ("need(len(v) == 1 and not d,", "need(True,", "F7_never_listed"), ("range(TRIES - 1)", "range(0)", "F7_listed_late"),
 ('return {"ObjectLockMode": r.get("Mode"),', 'return {"ObjectLockMode": "GOVERNANCE",', "F7_lock"), ("if name != \"head_object\": return", "if True: return", "F2_corrected"), ("if model.name not in ALLOWED or", "if", "F8_prohibited"), ('"x-amz-bypass-governance-retention" in headers', "False", "F8_prohibited"),
 ("!= ACCEPTED", "== ''", "F9_accepted_and_checked"), ("s.ready(); s.checked(); key", "s.ready(); key", "F9_accepted_and_checked"), ('A.need(not s.exists(key), "an object with this name exists already")', "pass", "F3_duplicates"), ("A.need(A.file_digest(f) ==", "A.need(True or A.file_digest(f) ==", "F10_check")]
ok = True; src = (H / "b2send.py").read_text()
for old, new, test in CASES:
    assert src.count(old) == 1, (src.count(old), old)
    with tempfile.TemporaryDirectory() as t:
        f = pathlib.Path(t, "b2send.py"); f.write_text(src.replace(old, new)); r = subprocess.run([sys.executable, str(H / "test_b2send.py"), f"F.test_{test}"], env={**os.environ, "B2SEND": str(f)}, capture_output=True, text=True)
    c = r.returncode != 0 and "FAILED" in r.stderr; ok &= c; print("caught" if c else "MISSED", test, "|", old[:70])
print(f"{len(CASES)} altered copies\nB2SEND_BITE={'PASS' if ok else 'FAIL'}"); sys.exit(not ok)
