#!/usr/bin/env python3
"""Do the tests bite? Each altered copy of b2key.py must make its test fail."""
import os, pathlib, subprocess, sys, tempfile
H = pathlib.Path(__file__).resolve().parent
CASES = [('RIGHTS = {"readBuckets",', 'RIGHTS = {"deleteFiles", "readBuckets",', "K1_request"), ('"validDurationInSeconds": a.days * 86400, ', "", "K1_request"), ('"bucketIds": [b["bucketId"]], ', '"bucketIds": [], ', "K1_request"),
 ('if caps - RIGHTS:', "if False:", "K2_other_rights"), ('if RIGHTS - caps:', "if False:", "K2_other_rights"), ('if len(b) != 1 or', "if", "K2_other_rights"), ('if allowed.get("namePrefix") != PREFIX:', "if False:", "K2_other_rights"), ("if not expires:", "if False:", "K2_other_rights"), ('need(not w, "the new key', 'need(True, "the new key', "K2_other_rights"), ('need(not w, "Backblaze reports', 'need(True, "Backblaze reports', "K2_other_rights"),
 ('b.get("bucketType") == "allPrivate"', "True", "K3_bucket"), ('value.get("isFileLockEnabled") is True', "True", "K3_bucket"), ('if b.get("bucketName") == a.bucket]', "]", "K3_bucket"),
 ("umask 077; ", "umask 022; ", "K5_secret"), ('show(kid, n); print(', 'show(secret, n); print(', "K5_secret"), ('[ ! -e "$f" ] ||', "true ||", "K6_server_first"), ('need(r.returncode == 0 and r.stdout', "need(True or r.stdout", "K7_transfer_fails"), ('raise Refused(f"{e}. {drop}")', "raise", "K7_transfer_fails"),
 ('need("writeKeys" in', "need(True or 0 in", "K8_credentials_only_to_backblaze"), ("build_opener(NoRedirect)", "build_opener()", "K8_credentials_only_to_backblaze"), ('need(official(got["api"]) and official(got["s3"]),', "need(True,", "K8_credentials_only_to_backblaze"), (r"https://[a-z0-9.-]+\.backblazeb2\.com", r"https://.+\.backblazeb2\.com", "K8_credentials_only_to_backblaze"),
 ('need(not w, "do not use', 'need(True, "do not use', "K9_check_on_server"), ("& 0o077", "& 0", "K9_check_on_server"), ('"lock_days": 365', '"lock_days": 30', "K10_accepted_settings")]
ok = True; src = (H / "b2key.py").read_text()
for old, new, test in CASES:
    assert src.count(old) == 1, (src.count(old), old)
    with tempfile.TemporaryDirectory() as t:
        f = pathlib.Path(t, "b2key.py"); f.write_text(src.replace(old, new)); r = subprocess.run([sys.executable, str(H / "test_b2key.py"), f"Key.test_{test}"], env={**os.environ, "B2KEY": str(f)}, capture_output=True, text=True)
    c = r.returncode != 0 and "FAILED" in r.stderr; ok &= c; print("caught" if c else "MISSED", test, "|", old[:70])
print(f"{len(CASES)} altered copies\nB2KEY_BITE={'PASS' if ok else 'FAIL'}"); sys.exit(not ok)
