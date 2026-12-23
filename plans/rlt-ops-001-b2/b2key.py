#!/usr/bin/env python3
"""RLT-OPS-001 part C: create the server's restricted Backblaze B2 key with the B2 Native API, version 4.

On the Mac
  b2key.py create --bucket NAME --server you@your-server [--days 90]
      Asks for an administrator key without showing it, checks the bucket, creates the restricted key, checks its rights with
      Backblaze, and hands it to the server over SSH. The administrator key is used in memory and saved nowhere.
On the server
  b2key.py check --bucket NAME
      Asks Backblaze what the key on this server may do. Reads only.

No secret is ever printed or put on a command line. Nothing here deletes a key, a bucket or a file. Needs Python 3.10 and ssh.
"""
import argparse, base64, configparser, datetime as dt, getpass, json, os, re, shlex, ssl, stat, subprocess, sys, urllib.error, urllib.request
from pathlib import Path

API = "https://api.backblazeb2.com"
RIGHTS = {"readBuckets", "readBucketRetentions", "listFiles", "readFiles", "writeFiles", "readFileRetentions", "writeFileRetentions"}
PREFIX = "evidence/"
CRED, STORE = ".config/rlt-ops/b2-credentials", "store.json"          # both in the server's home folder


class Refused(Exception):
    pass


def need(ok, why):
    if not ok: raise Refused(why)


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k): return None          # a redirect could carry credentials elsewhere


def official(url):
    return bool(re.fullmatch(r"https://[a-z0-9.-]+\.backblazeb2\.com", url or ""))


def ask(url, authorization, body=None):
    r = urllib.request.Request(url, data=None if body is None else json.dumps(body).encode(), headers={"Authorization": authorization, "Content-Type": "application/json"})
    try:
        with urllib.request.build_opener(NoRedirect).open(r, timeout=60) as f: return json.loads(f.read())
    except urllib.error.HTTPError as e:
        try: code = str(json.loads(e.read()).get("code", ""))
        except (ValueError, AttributeError): code = ""
        raise Refused(f"Backblaze answered {e.code} {re.sub('[^a-z_]', '', code)}".strip() + f" to {url.rsplit('/', 1)[-1]}")
    except urllib.error.URLError as e:
        if isinstance(e.reason, ssl.SSLCertVerificationError): raise Refused("this Python cannot verify certificates. With Python from python.org, run its 'Install Certificates.command' once")
        raise Refused(f"no connection to Backblaze: {e.reason}")
    except (OSError, ValueError) as e: raise Refused(f"no usable answer from Backblaze: {type(e).__name__}")


def authorize(key_id, key):
    a = ask(f"{API}/b2api/v4/b2_authorize_account", "Basic " + base64.b64encode(f"{key_id}:{key}".encode()).decode())
    try: s = a["apiInfo"]["storageApi"]; got = {"account": a["accountId"], "token": a["authorizationToken"], "api": s["apiUrl"], "s3": s["s3ApiUrl"], "allowed": s["allowed"], "expires": a.get("applicationKeyExpirationTimestamp")}
    except (KeyError, TypeError): raise Refused("unexpected answer to b2_authorize_account")
    need(official(got["api"]) and official(got["s3"]), "Backblaze named an address outside backblazeb2.com"); return got


def wrong(allowed, expires, name, bucket_id=None):
    """Every way in which a key's rights differ from the registered ones."""
    caps = set(allowed.get("capabilities") or []); b = allowed.get("buckets") or []; out = []
    if caps - RIGHTS: out.append("extra rights: " + ", ".join(sorted(caps - RIGHTS)))
    if RIGHTS - caps: out.append("missing rights: " + ", ".join(sorted(RIGHTS - caps)))
    if len(b) != 1 or b[0].get("name") not in (name, None) or (bucket_id and b[0].get("id") != bucket_id) or (not bucket_id and b[0].get("name") != name): out.append("not limited to this one bucket")
    if allowed.get("namePrefix") != PREFIX: out.append(f"not limited to {PREFIX}")
    if not expires: out.append("no end date")
    return out


def remote(server, script, data=b""):
    try: return subprocess.run(["ssh", "--", server, "sh -c " + shlex.quote(script)], input=data, stdout=subprocess.PIPE)
    except OSError as e: raise Refused(f"ssh could not start: {e}")


READY = f'cd && for f in {CRED} {STORE}; do [ ! -e "$f" ] || {{ echo "EXISTS $f"; exit 1; }}; done; [ -w . ] && echo READY'
DELIVER = (f'set -eu; cd; umask 077; set -C; mkdir -p {CRED.rsplit("/", 1)[0]}; IFS= read -r i; IFS= read -r k; '
           f'printf "[default]\\naws_access_key_id = %s\\naws_secret_access_key = %s\\n" "$i" "$k" > {CRED}; cat > {STORE}; echo DELIVERED')


def create(a):
    need(re.fullmatch(r"[A-Za-z0-9-]{6,63}", a.bucket), "NAME: 6 to 63 letters, digits and dashes"); need(re.fullmatch(r"[A-Za-z0-9_][A-Za-z0-9_.@:-]*", a.server), "unusual server name"); need(1 <= a.days <= 365, "--days: 1 to 365")
    r = remote(a.server, READY); said = r.stdout.decode(errors="replace").strip()
    need(r.returncode == 0 and said.endswith("READY"), f"the server is not ready ({said[-80:] or 'no connection'}). Existing files stay as they are; rename an old one first. No key was created")
    admin_id = getpass.getpass("Administrator key ID (not shown): ").strip(); admin = getpass.getpass("Administrator key (not shown): ").strip(); need(admin_id and admin, "nothing was entered")
    z = authorize(admin_id, admin); del admin; need("writeKeys" in (z["allowed"].get("capabilities") or []), "this key may not create keys (writeKeys)")
    found = [b for b in ask(f"{z['api']}/b2api/v4/b2_list_buckets", z["token"], {"accountId": z["account"], "bucketName": a.bucket}).get("buckets", []) if b.get("bucketName") == a.bucket]
    need(len(found) == 1, "bucket not found with this name. No key was created"); b = found[0]; lock = b.get("fileLockConfiguration") or {}; value = lock.get("value") or {}
    need(b.get("bucketType") == "allPrivate", "the bucket is not private. No key was created"); need(lock.get("isClientAuthorizedToRead") is True and value.get("isFileLockEnabled") is True, "Object Lock is not confirmed for this bucket. No key was created")
    print("ok    the bucket is private and has Object Lock")
    k = ask(f"{z['api']}/b2api/v4/b2_create_key", z["token"], {"accountId": z["account"], "capabilities": sorted(RIGHTS), "keyName": f"rlt-ops-001-server-{dt.date.today():%Y%m%d}", "validDurationInSeconds": a.days * 86400, "bucketIds": [b["bucketId"]], "namePrefix": PREFIX})
    kid = re.sub(r"[^A-Za-z0-9]", "", str(k.get("applicationKeyId", ""))); drop = f"Delete key {kid or 'just created'} under Application Keys in the Backblaze console, then start again."
    try:
        secret = k.get("applicationKey"); need(kid == k.get("applicationKeyId") and isinstance(secret, str) and re.fullmatch(r"[A-Za-z0-9+/=_-]+", secret), "unexpected answer to b2_create_key")
        w = wrong({"capabilities": k.get("capabilities"), "buckets": [{"id": i, "name": None} for i in k.get("bucketIds") or []], "namePrefix": k.get("namePrefix")}, k.get("expirationTimestamp"), a.bucket, b["bucketId"]); need(not w, "the new key is not as registered: " + "; ".join(w))
        n = authorize(kid, secret); w = wrong(n["allowed"], n["expires"], a.bucket, b["bucketId"]); need(not w, "Backblaze reports other rights for the new key: " + "; ".join(w))
        store = {"provider": "Backblaze B2", "endpoint": n["s3"], "region": n["s3"].split("//s3.")[-1].split(".backblazeb2")[0], "bucket": a.bucket, "prefix": PREFIX, "mode": "GOVERNANCE", "lock_days": 365}
        r = remote(a.server, DELIVER, f"{kid}\n{secret}\n{json.dumps(store, indent=1)}\n".encode()); need(r.returncode == 0 and r.stdout.decode(errors="replace").strip().endswith("DELIVERED"), "the transfer to the server failed; it may have left a partial file there")
    except Refused as e: raise Refused(f"{e}. {drop}")
    show(kid, n); print(f"ok    on the server: ~/{CRED} and ~/{STORE}\nB2_KEY=GOOD")


def show(kid, z):
    print("ok    rights: " + ", ".join(sorted(z["allowed"]["capabilities"])) + f"\nok    neither deleteFiles nor bypassGovernance; one bucket, {PREFIX} only\nok    key {kid} ends {dt.datetime.fromtimestamp(z['expires'] / 1000, dt.timezone.utc):%Y-%m-%d}")


def check(a):
    f = Path.home() / CRED; need(f.is_file(), f"no key at ~/{CRED}"); need(not stat.S_IMODE(f.stat().st_mode) & 0o077, f"other users can read ~/{CRED}"); c = configparser.ConfigParser(interpolation=None)
    try: c.read_string(f.read_text()); kid, secret = c["default"]["aws_access_key_id"], c["default"]["aws_secret_access_key"]
    except (configparser.Error, KeyError, ValueError): raise Refused("the credentials file is not readable as expected")
    z = authorize(kid, secret); w = wrong(z["allowed"], z["expires"], a.bucket); need(not w, "do not use this key: " + "; ".join(w)); show(kid, z); print("SERVER_KEY=GOOD")


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = p.add_subparsers(dest="do", required=True)
    x = q.add_parser("create"); x.add_argument("--bucket", required=True); x.add_argument("--server", required=True); x.add_argument("--days", type=int, default=90)
    q.add_parser("check").add_argument("--bucket", required=True); a = p.parse_args(argv)
    try: {"create": create, "check": check}[a.do](a); return 0
    except Refused as e: print(f"REFUSED: {e}"); return 1


if __name__ == "__main__":
    sys.exit(main())
