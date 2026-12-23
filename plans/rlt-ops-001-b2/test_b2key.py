#!/usr/bin/env python3
"""Tests for b2key.py, named after its controls. Backblaze is a stand-in built from its public documentation, and ssh is a
stand-in that runs the command in another home folder. A real account is proven only by the real run. Standard library only."""
import base64, contextlib, copy, http.server, importlib.util, io, json, os, pathlib, stat, sys, tempfile, threading, types, unittest
from unittest import mock
sys.dont_write_bytecode = True; HERE = pathlib.Path(__file__).resolve().parent; os.environ["no_proxy"] = os.environ["NO_PROXY"] = "127.0.0.1"
def module(n, f): s = importlib.util.spec_from_file_location(n, f); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m
M = module("b2key", os.environ.get("B2KEY", HERE / "b2key.py")); OFFICIAL = M.official; ADMIN, SECRET = "K005AdminSecretXYZ", "K005RestrictedSecretABC"
WANT = {"readBuckets", "readBucketRetentions", "listFiles", "readFiles", "writeFiles", "readFileRetentions", "writeFileRetentions"}


class B2(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def reply(self, o, code=200, **h):
        b = json.dumps(o).encode(); self.send_response(code); [self.send_header(k, v) for k, v in h.items()]; self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self): self.do_POST()
    def do_POST(self):
        t = self.server.t; url = f"http://127.0.0.1:{self.server.server_port}"; body = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"{}"); name = self.path.rsplit("/", 1)[-1]; auth = self.headers["Authorization"]; t.calls.append((self.path, body))
        if name == "b2_authorize_account":
            if t.redirect: return self.reply({}, 302, Location=url + "/b2api/v4/elsewhere")
            who = {base64.b64encode(f"admin:{ADMIN}".encode()).decode(): "admin", base64.b64encode(f"005new:{SECRET}".encode()).decode(): "new"}.get(auth.removeprefix("Basic "))
            if not who: return self.reply({"code": "bad_auth_token", "message": "x"}, 401)
            allowed = t.admin if who == "admin" else t.allowed
            return self.reply({"accountId": "acc", "authorizationToken": "tok-" + who, "applicationKeyExpirationTimestamp": None if who == "admin" else t.expires, "apiInfo": {"storageApi": {"apiUrl": url, "s3ApiUrl": "https://s3.us-west-004.backblazeb2.com", "allowed": allowed}}})
        if auth != "tok-admin": return self.reply({"code": "unauthorized"}, 401)
        if name == "b2_list_buckets": return self.reply({"buckets": [t.bucket] if t.bucket else []})
        if name == "b2_create_key": return self.reply({"applicationKeyId": "005new", "applicationKey": SECRET, "accountId": "acc", "expirationTimestamp": 1800000000000, **{k: body[k] for k in ("capabilities", "keyName", "bucketIds", "namePrefix")}, **t.created})
        self.reply({"code": "not_found"}, 404)


class Key(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory(); self.addCleanup(t.cleanup); self.d = pathlib.Path(t.name); self.home = self.d / "server"; self.home.mkdir(); (self.d / "mac").mkdir(); (self.d / "bin").mkdir()
        ssh = self.d / "bin/ssh"; ssh.write_text(f'#!/bin/sh\nprintf "%s\\n" "$@" >> "{self.d}/argv"\n[ "$1" = -- ] || exit 9\nn=$(cat "{self.d}/n" 2>/dev/null || echo 0); echo $((n+1)) > "{self.d}/n"\n[ "$SSH_FAIL" = "$n" ] && exit 255\nHOME="{self.home}" exec sh -c "$3"\n'); ssh.chmod(0o755)
        self.calls, self.redirect, self.expires, self.created = [], False, 1800000000000, {}; self.admin = {"buckets": None, "capabilities": ["writeKeys", "deleteFiles", "bypassGovernance", "listBuckets"], "namePrefix": None}; self.allowed = {"buckets": [{"id": "bid", "name": "rlt-evidence"}], "capabilities": sorted(WANT), "namePrefix": "evidence/"}
        self.bucket = {"bucketName": "rlt-evidence", "bucketId": "bid", "bucketType": "allPrivate", "fileLockConfiguration": {"isClientAuthorizedToRead": True, "value": {"isFileLockEnabled": True, "defaultRetention": {"mode": None, "period": None}}}}
        s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), B2); s.t = self; threading.Thread(target=s.serve_forever, daemon=True).start(); self.addCleanup(s.server_close); self.addCleanup(s.shutdown); self.url = f"http://127.0.0.1:{s.server_port}"
        for p in (mock.patch.object(M, "API", self.url), mock.patch.object(M, "official", lambda u: u == self.url or OFFICIAL(u)), mock.patch.dict(os.environ, PATH=f"{self.d}/bin:" + os.environ["PATH"], HOME=str(self.d / "mac"))): p.start(); self.addCleanup(p.stop)
    def go(self, *a, code=0, say="", typed=("admin", ADMIN), env={}):
        o = io.StringIO(); q = iter(typed)
        with contextlib.redirect_stdout(o), contextlib.redirect_stderr(o), mock.patch.object(M.getpass, "getpass", lambda p: next(q)), mock.patch.dict(os.environ, env): got = M.main(list(a))
        o = o.getvalue(); self.assertEqual(got, code, o); self.assertIn(say, o); [self.assertNotIn(x, o) for x in (ADMIN, SECRET, "tok-")]; return o
    def create(self, *x, **k): return self.go("create", "--bucket", "rlt-evidence", "--server", "dan@vps", *x, **k)
    def made(self): return [b for p, b in self.calls if p.endswith("b2_create_key")]
    def nothing(self): self.assertEqual(self.made(), []); self.assertEqual(list(self.home.rglob("*")), [])
    cred = property(lambda s: s.home / ".config/rlt-ops/b2-credentials")

    def test_K1_request(self):
        self.create(say="B2_KEY=GOOD"); b, = self.made(); self.assertEqual(set(b["capabilities"]), WANT); self.assertFalse({"deleteFiles", "bypassGovernance", "writeKeys", "writeBuckets"} & set(b["capabilities"])); self.assertEqual((b["bucketIds"], b["namePrefix"], b["validDurationInSeconds"]), (["bid"], "evidence/", 90 * 86400)); self.assertRegex(b["keyName"], r"^[A-Za-z0-9-]{1,100}$"); self.assertTrue(all(p.startswith("/b2api/v4/") for p, _ in self.calls))
    def test_K2_other_rights(self):
        good = copy.deepcopy(self.allowed); more = sorted(WANT | {"deleteFiles"}); by = sorted(WANT | {"bypassGovernance"})
        for c in ({"capabilities": more}, {"capabilities": by}, {"bucketIds": ["other"]}, {"bucketIds": None}, {"namePrefix": None}, {"expirationTimestamp": None}): self.created = c; self.assertIn("Delete key 005new", self.create(code=1, say="not as registered")); self.assertFalse(self.cred.exists())
        self.created = {}
        for c in ({"capabilities": more}, {"capabilities": by}, {"capabilities": sorted(WANT - {"readFiles"})}, {"buckets": None}, {"buckets": [{"id": "x", "name": "other"}]}, {"buckets": good["buckets"] * 2}, {"namePrefix": ""}): self.allowed = good | c; self.assertIn("Delete key 005new", self.create(code=1, say="reports other rights")); self.assertFalse(self.cred.exists())
        self.allowed = good; self.expires = None; self.create(code=1, say="no end date"); self.assertFalse(self.cred.exists())
    def test_K3_bucket(self):
        good = self.bucket; off = copy.deepcopy(good); off["fileLockConfiguration"]["value"]["isFileLockEnabled"] = False; blind = copy.deepcopy(good); blind["fileLockConfiguration"] = {"isClientAuthorizedToRead": False, "value": None}
        for b, why in ((None, "not found"), (good | {"bucketName": "rlt-evidence2"}, "not found"), (good | {"bucketType": "allPublic"}, "not private"), (off, "Object Lock"), (blind, "Object Lock")): self.bucket = b; self.create(code=1, say=why); self.nothing()
    def test_K4_admin_stays(self):
        self.create(); seen = (self.d / "argv").read_text() + "".join(p.read_text() for r in (self.home, self.d / "mac") for p in r.rglob("*") if p.is_file()); self.assertNotIn(ADMIN, seen); self.assertNotIn("tok-", seen); self.assertEqual(list((self.d / "mac").rglob("*")), []); src = pathlib.Path(M.__file__).read_text(); self.assertEqual(src.count("getpass.getpass("), 2); self.assertNotIn("input(", src)
    def test_K5_secret(self):
        self.create(); self.assertEqual(self.cred.read_text(), f"[default]\naws_access_key_id = 005new\naws_secret_access_key = {SECRET}\n"); self.assertEqual(stat.S_IMODE(self.cred.stat().st_mode), 0o600); self.assertNotIn(SECRET, (self.d / "argv").read_text()); self.assertNotIn(SECRET, (self.home / "store.json").read_text())
    def test_K6_server_first(self):
        self.create(code=1, say="not ready", env={"SSH_FAIL": "0"}); self.assertEqual(self.calls, []); self.nothing()
        for f in (self.home / "store.json", self.cred): f.parent.mkdir(parents=True, exist_ok=True); f.write_text("old"); self.create(code=1, say="EXISTS"); self.assertEqual((f.read_text(), self.calls), ("old", [])); f.unlink()
        self.assertRaises(SystemExit, self.go, "create", "--bucket", "rlt-evidence", "--server", "-oProxyCommand=x"); self.go("create", "--bucket", "rlt-evidence", "--server=-oProxyCommand=x", code=1, say="unusual server"); self.assertEqual(self.calls, [])
    def test_K7_transfer_fails(self): self.assertIn("Delete key 005new", self.create(code=1, say="transfer to the server failed", env={"SSH_FAIL": "1"})); self.assertEqual(len(self.made()), 1)
    def test_K8_credentials_only_to_backblaze(self):
        self.create(code=1, say="401 bad_auth_token", typed=("admin", "wrong")); self.admin["capabilities"] = ["listBuckets"]; self.create(code=1, say="writeKeys"); self.admin["capabilities"] = ["writeKeys"]; self.redirect = True; self.create(code=1, say="answered 302"); self.assertFalse([p for p, _ in self.calls if "elsewhere" in p]); self.redirect = False
        with mock.patch.object(M, "official", OFFICIAL): self.create(code=1, say="outside backblazeb2.com")
        self.nothing(); self.assertTrue(OFFICIAL("https://api004.backblazeb2.com")); [self.assertFalse(OFFICIAL(u)) for u in ("http://api004.backblazeb2.com", "https://backblazeb2.com.evil.net", "https://evil.net/x.backblazeb2.com", "https://a@evil.net#.backblazeb2.com", None)]
    def test_K9_check_on_server(self):
        self.create(); h = {"HOME": str(self.home)}; c = ("check", "--bucket", "rlt-evidence"); self.go(*c, say="SERVER_KEY=GOOD", env=h); self.go("check", "--bucket", "another-one", code=1, say="one bucket", env=h); self.allowed["capabilities"] = sorted(WANT | {"deleteFiles"}); self.go(*c, code=1, say="deleteFiles", env=h)
        self.cred.write_text(f"[default]\naws_access_key_id = admin\naws_secret_access_key = {ADMIN}\n"); self.go(*c, code=1, say="bypassGovernance", env=h); os.chmod(self.cred, 0o644); self.go(*c, code=1, say="other users", env=h)
    def test_K10_accepted_settings(self):
        self.create(); f = self.home / "store.json"; A = module("archive_a", HERE.parent / "rlt-ops-001/archive.py")
        class S:          # just enough of boto3 for the settings check
            def get_credentials(s): return types.SimpleNamespace(access_key="x")
        b = types.SimpleNamespace(Session=S, client=lambda *a, **k: k); n = types.SimpleNamespace(exceptions=types.SimpleNamespace(ClientError=OSError, BotoCoreError=OSError)); tr = types.SimpleNamespace(TransferConfig=lambda **k: None)
        with mock.patch.dict(sys.modules, {"boto3": b, "botocore": n, "boto3.s3": types.ModuleType("s3"), "boto3.s3.transfer": tr}): s = A.Store(f)
        self.assertEqual(s.s3, {"endpoint_url": "https://s3.us-west-004.backblazeb2.com", "region_name": "us-west-004"}); self.assertEqual((s.c["mode"], s.c["lock_days"], s.c["prefix"]), ("GOVERNANCE", 365, "evidence/"))


if __name__ == "__main__":
    unittest.main()
