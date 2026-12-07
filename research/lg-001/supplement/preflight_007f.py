"""LG-007F preflight: read-only dependency source and cache inventory."""
import json
import pathlib
import shutil
import subprocess
import sys

PIN = "d13f23b723b8a846827a245b89c10fc7d3f11612"
PINS = {
    "mathlib": PIN,
    "plausible": "118aa17ee84656b8bd727fef7c458ee8c833385c",
    "LeanSearchClient": "ddf04cf3949fa556442341e87d47f9f6e6074707",
    "importGraph": "e928b72544873815af278d38681b31c0293588e3",
    "proofwidgets": "106ff4fafc74ef4ac99d81dbf3ab399118f497a5",
    "aesop": "355695d523e41d0554926416cba2a2b3544fbbc9",
    "Qq": "6a489d9af5d0c47e5b259e2e8bcdfc1811b5a259",
    "batteries": "f2effa3d803fda822b1f97b806c47cf2adfbcbc2",
    "Cli": "e92c9f15fdfacc8536f31cfb3b7ad26c3c8cd204",
}
def git(p, *args):
    return subprocess.check_output(["git", "-C", str(p), *args], text=True).strip()

base = pathlib.Path(sys.argv[1]).resolve()
results = {}
for name, pin in PINS.items():
    p = base / name
    try:
        head = git(p, "rev-parse", "HEAD")
        root = git(p, "rev-parse", "--show-toplevel")
        changes = git(p, "status", "--porcelain", "--untracked-files=all").splitlines()
        cache = p / ".lake/build/lib/lean"
        results[name] = dict(head=head, expected=pin, pin_match=head==pin,
                             root_match=pathlib.Path(root).resolve()==p.resolve(),
                             dirty_count=len(changes), dirty_sample=changes[:8],
                             cache_directory=cache.is_dir())
    except (OSError, subprocess.CalledProcessError) as exc:
        results[name] = dict(error=str(exc))
ok = all(r.get("pin_match") and r.get("root_match") and r.get("dirty_count")==0
         and r.get("cache_directory") for r in results.values())
print(json.dumps(dict(packages=results, source_inventory="PASS" if ok else "FAIL",
    free_bytes=shutil.disk_usage(base).free, node=shutil.which("node"),
    cache_authenticity="UNVERIFIED", acceptance="PENDING"), indent=2))
sys.exit(0 if ok else 1)
