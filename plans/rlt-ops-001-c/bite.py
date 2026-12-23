#!/usr/bin/env python3
"""Do the tests bite? Each altered copy of partc.py must make its test fail."""
import os, pathlib, subprocess, sys, tempfile
H = pathlib.Path(__file__).resolve().parent
CASES = [("(int(m[1]), int(m[2])) >= (1, 3)", "True", "C1_old_age_refused"), ("need(sha(f) == AGE_SHA,", "need(True,", "C3_install"), ('set(k) == {"mlkem768x25519"} and count', "count", "C4_header_and_restore"),
 ('need(all(re.fullmatch(r"age1pq1[0-9a-z]{1000,}", k) for k in keys),', "need(True,", "C5_only_pq_public_keys"), ('need(not re.search(r"(?i)AGE-SECRET-KEY", text),', "need(True,", "C5_only_pq_public_keys"),
 ("need(not hits,", "need(True,", "C7_private_key_in_evidence"), ("tail = b[-100:]", 'tail = b""', "C7_private_key_in_evidence"), ("(PQ-)?1[0-9A-Z]{20}", "1[0-9A-Z]{20}", "C7_private_key_in_evidence"), ('if name.endswith(TARS):', "if False:", "C7_private_key_in_evidence"),
 ("sha(ARCHIVE) == ACCEPTED", "True", "C8_accepted_tool_only"), ("free - total - SPARE >= KEEP", "free - SPARE >= KEEP", "C9_ten_gb"), ("need(len(found) == len(want),", "need(True,", "C10_collect"),
 ("r.returncode == 0 and r.stdout == word", "True", "C11_mac"), ("os.path.ismount(disk) and disk.stat().st_dev != Path.home().stat().st_dev", "True", "C11_mac"), ("need(disk not in ident.parents,", "need(True,", "C11_mac"), ("& 0o077", "& 0", "C11_mac"), ("need(free > size + SPARE,", "need(True,", "C11_mac"),
 ("bad += len(wrong)", "bad += 0", "C12_inside"), ("open_ += not (good or wrong)", "open_ += 0", "C12_inside")]
ok = True; src = (H / "partc.py").read_text()
for old, new, test in CASES:
    assert src.count(old) == 1, old
    with tempfile.TemporaryDirectory() as t:
        f = pathlib.Path(t, "partc.py"); f.write_text(src.replace(old, new)); r = subprocess.run([sys.executable, str(H / "test_partc.py"), f"PartC.test_{test}"], env={**os.environ, "PARTC": str(f)}, capture_output=True, text=True)
    c = r.returncode != 0 and "FAILED" in r.stderr; ok &= c; print("caught" if c else "MISSED", test, "|", old[:70])
print(f"{len(CASES)} altered copies\nPARTC_BITE={'PASS' if ok else 'FAIL'}"); sys.exit(not ok)
