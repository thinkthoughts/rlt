#!/usr/bin/env python3
"""Do the tests bite? Each altered copy of a tool must make its test fail. Run with the interpreter used for test_ops.py."""
import os, pathlib, shutil, subprocess, sys, tempfile
H = pathlib.Path(__file__).resolve().parent; a, p, f = "archive.py", "protect.py", "preflight.py"
CASES = [(a, "need(inventory(src) == (files, links), ", "need(True, ", "Archive.test_A6_changed_while_packing"), (a, 'need(h.h.hexdigest() == f["sha256"] and not g.read(1),', "need(True,", "Archive.test_A6_changed_while_packing"),
 (a, "if hits and a.reviewed != review:", "if hits and not a.reviewed:", "Archive.test_A5_private_data_stops"), (a, "tail = b[-200:]", 'tail = b""', "Archive.test_A5_private_data_stops"),
 (a, 'need((h, n) == (r["encrypted_sha256"], r["encrypted_bytes"]), "the downloaded', 'need(True, "the downloaded', "Archive.test_A2_wrong_bytes_after_upload"), (a, 'need(host() != r["host"], "this is the machine', 'need(True, "this is the machine', "Archive.test_A4_one_place_counts_once"),
 (a, 'and c["host"] != r["host"]]', "]", "Archive.test_A12_receipts"), (a, 'and when(c["locked_until"]) > t]', "]", "Archive.test_A12_receipts"), (a, 'need(host() != r["host"], "restored on', 'need(True, "restored on', "Archive.test_A3_restore_needs_the_right_key_and_place"),
 (a, 'need(not s.exists(key), "an object', 'need(True, "an object', "Archive.test_A10_no_overwrite"), (a, 'need(self.call("get_bucket_versioning").get("Status") == "Enabled",', "need(True,", "Archive.test_A8_weak_bucket"), (a, "until >= now() + dt.timedelta(days=days) - dt.timedelta(hours=1)", "True", "Archive.test_A8_weak_bucket"),
 (a, "except self.error as e:\n            r = getattr", "except self.error as e:\n            return True\n            r = getattr", "Archive.test_A9_store_refuses_deletion"), (a, 'need(all(got.values()), "do not use this bucket and key")', "pass", "Archive.test_A9_store_refuses_deletion"),
 (a, 'need(m.isreg(), f"unsafe', 'need(True, f"unsafe', "Archive.test_A11_unsafe_archive"), (a, "set(got) == set(man[\"files\"])", "True", "Archive.test_A1_missing_extra_changed"), (a, 'all(k.startswith(("age1", "ssh-ed25519 ")) for k in keys)', "True", "Archive.test_A7_public_key_only"),
 (a, '"copies": [{"kind": c["kind"], "read_back"', '"copies": [{"place": c["place"], "kind": c["kind"], "read_back"', "Archive.test_A12_receipts"),
 (p, "if h not in good: whole = False; continue", "if h not in good: continue", "Protect.test_B1_missing"), (p, "whole = False; print(f\"INCOMPLETE", "print(f\"INCOMPLETE", "Protect.test_B2_copy"), (p, "if sha(f / n) != h: bad", "if False: bad", "Protect.test_B3_altered_later"), (p, "0o555 if n == src.name else 0o444", "0o755", "Protect.test_B2_copy"),
 (f, "if peak is not None and free < peak + floor:", "if peak is not None and free < floor:", "Preflight.test_P1_one_byte_short"), (f, 'b.get("approved_by") != "Dan Hawkley" or not b.get("approved_on")', "False", "Preflight.test_P6_budget_rules"), (f, 'b["commit"] != commit', "False", "Preflight.test_P6_budget_rules"), (f, 'elif b["id"] in used():', "elif False:", "Preflight.test_P6_budget_rules"),
 (f, 'elif b["floor_gb"] < cfg["lowest_floor_gb"]', "elif False", "Preflight.test_P7_floor"), (f, "elif peak is None: stop.append", "elif False: stop.append", "Preflight.test_P8_unmeasured"), (f, "if free < floor * GB: why", "if False: why", "Preflight.test_P5_stopped_when_low"), (f, "fcntl.LOCK_EX | fcntl.LOCK_NB", "fcntl.LOCK_SH | fcntl.LOCK_NB if False else fcntl.LOCK_UN", "Preflight.test_P9_one_at_a_time")]
ok = True; cases = [c for c in CASES if c[3]]
for name, old, new, test in cases:
    with tempfile.TemporaryDirectory() as t:
        for x in H.iterdir():
            if x.is_file(): shutil.copy(x, t)
        q = pathlib.Path(t, name); s = q.read_text(); assert s.count(old) == 1, (name, old, s.count(old)); q.write_text(s.replace(old, new))
        r = subprocess.run([sys.executable, str(H / "test_ops.py"), test], env={**os.environ, "OPS_DIR": t}, capture_output=True, text=True); caught = r.returncode != 0 and "FAILED" in r.stderr; ok &= caught; print("caught" if caught else "MISSED", test, "|", old[:70].replace("\n", " "))
print(f"{len(cases)} altered copies\nOPS_BITE={'PASS' if ok else 'FAIL'}"); sys.exit(not ok)
