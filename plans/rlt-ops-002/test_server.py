"""The server's side in the tests: migrate.py with another machine name, test folders and a stand-in bucket. Not used in real runs."""
import datetime as dt, hashlib, importlib.util, os, sys, types, urllib.parse
from pathlib import Path
sys.dont_write_bytecode = True; E = os.environ
s = importlib.util.spec_from_file_location("migrate", E.get("MIGRATE", str(Path(__file__).resolve().parent / "migrate.py"))); M = importlib.util.module_from_spec(s); s.loader.exec_module(M)
M.A.host = lambda: "server"; M.QUIET = int(E.get("T_QUIET", "-60")); M.P.SERVICES = [E.get("T_SVC", "/nonexistent")]; M.P.KNOWN["executables"][hashlib.sha256(b"accepted").hexdigest()] = "accepted one"
if E.get("T_DAYS"): real = M.A.now; M.A.now = lambda: real() + dt.timedelta(days=int(E["T_DAYS"]))
if E.get("T_CHANGE"):          # change a file while it is being streamed
    w = M.write_tar
    def write(*a): Path(E["T_CHANGE"]).write_bytes(b"changed"); return w(*a)
    M.write_tar = write
if len(sys.argv) > 1 and sys.argv[1] in ("store-in", "parts-test"):
    import boto3; make = boto3.client; plain = make("s3", endpoint_url=E["T_URL"], region_name="us-east-1"); parts = []
    def client(*a, **k):
        c = make(*a, **k)
        def b2(model, params, **_):
            with open(E["T_OPS"], "a") as f: f.write(model.name + "\n")
            if model.name == "CreateMultipartUpload" and not E.get("T_NOLOCK"): x = {k.lower(): v for k, v in params["headers"].items()}; parts.append((x["x-amz-object-lock-mode"], dt.datetime.fromisoformat(x["x-amz-object-lock-retain-until-date"].replace("Z", "+00:00"))))
            if model.name == "GetObjectRetention":
                u = urllib.parse.unquote(urllib.parse.urlsplit(params["url"]).path).split("/", 2); h = plain.head_object(Bucket=u[1], Key=u[2], VersionId=params["query_string"]["versionId"]); mode, until = h.get("ObjectLockMode"), h.get("ObjectLockRetainUntilDate")
                if not mode and parts: mode, until = parts[-1]
                return types.SimpleNamespace(status_code=200, headers={}), {"Retention": {"Mode": mode, "RetainUntilDate": until} if mode else {}, "ResponseMetadata": {"HTTPStatusCode": 200}}
        c.meta.events.register_last("before-call.s3", b2); return c
    boto3.client = client
    if E.get("T_PARTS_AT"): M.PARTS_AT = int(E["T_PARTS_AT"])
if __name__ == "__main__": sys.exit(M.main())
