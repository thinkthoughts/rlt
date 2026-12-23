#!/usr/bin/env bash
# RLT-OPS-001 part A: independent acceptance of the tools, on the server, as an ordinary user.
#   bash acceptance.sh OUT_DIR --commit FULL_COMMIT [--home DIR]
# It copies no backend, uploads nothing and deletes nothing. It writes OUT_DIR (new) and temporary folders only, and downloads
# pinned Python packages for the test store. OUT_DIR/evidence can be shared. OUT_DIR/private holds folder names: read it first,
# and keep it to yourself. Needs git, age, Python 3.10 or later with venv, and 0.5 GB on top of the 10 GB that must stay free.
# Result: PASS exit 0, FAIL exit 1, INCOMPLETE exit 3. It accepts the tools. It says nothing about a provider or an archive.
set -u; usage() { sed -n 2,8p "$0"; exit 64; }
[ $# -ge 3 ] && [ "$2" = --commit ] || usage
OUT=$1 COMMIT=$3 ROOT=${5:-$HOME}; [ $# -eq 3 ] || { [ $# -eq 5 ] && [ "$4" = --home ]; } || usage
H=$(cd "$(dirname "$0")" && pwd) || exit 1; [ ! -e "$OUT" ] || { echo "OUT_DIR exists already"; exit 64; }
free=$(df -PB1 "$(dirname "$OUT")" | awk 'NR==2{print $4}'); [ "$free" -ge 10500000000 ] || { echo "BLOCKED: 10.5 GB must be free, $((free / 1000000)) MB are. Nothing was started."; exit 75; }
umask 077; mkdir -p "$OUT/evidence" "$OUT/private" || exit 1; OUT=$(cd "$OUT" && pwd); E=$OUT/evidence P=$OUT/private; export PYTHONDONTWRITEBYTECODE=1 RLT_OPS_STATE=$OUT/private/state; ROSTER="T01 T02 T03 T04 T05 T06 T07 T08 T09 T10 T11 T12"; : > "$E/stages.tsv"
stage() { id=$1 what=$2; shift 2; if "$@" > "$P/$id.log" 2>&1; then r=PASS; else r=FAIL; fi; printf '%s\t%s\t%s\n' "$id" "$r" "$what" | tee -a "$E/stages.tsv"; }
want() { grep -qE -- "$1" "$P/$2.log"; }

source_() { [ "$(git -C "$H" rev-parse HEAD)" = "$COMMIT" ] && [ -z "$(git -C "$H" status --porcelain)" ]; }
seal() { (cd "$H" && sha256sum --strict -c SHA256SUMS && [ "$(git ls-files | grep -vx SHA256SUMS | sort)" = "$(cut -c67- SHA256SUMS | sort)" ]); }
prereq() { age --version && age-keygen > /dev/null && python3 -c 'import sys; print(sys.version); assert sys.version_info >= (3, 10)'; }
env_() { python3 -m venv "$P/venv" && "$P/venv/bin/pip" install -q --no-input --disable-pip-version-check --require-hashes --only-binary :all: -r "$H/requirements.txt" && "$P/venv/bin/pip" freeze; }
tests() { "$P/venv/bin/python" "$H/test_ops.py" -v; code=$?; return $code; }
bite() { "$P/venv/bin/python" "$H/bite.py"; }
nodelete() { python3 -I - "$H" <<'X'
import ast, pathlib, sys
H = pathlib.Path(sys.argv[1]); allowed = {"archive.py": ["part", "part", "s.record"], "protect.py": [], "preflight.py": [], "survey.py": []}
for f, ok in allowed.items():
    t = ast.parse((H / f).read_text()); got = []
    for n in ast.walk(t):
        if isinstance(n, ast.Attribute) and n.attr in {"remove", "rmdir", "removedirs", "rmtree", "unlink", "truncate", "delete_objects", "delete_bucket"}: got.append(ast.unparse(n.value))
        if isinstance(n, ast.Constant) and isinstance(n.value, str) and n.value in {"rm", "prune", "shred", "delete_objects", "delete_bucket"}: got.append(n.value)
    print(f, got); assert sorted(got) == sorted(ok), f
X
}
originals() { python3 -I "$H/protect.py" find "$ROOT"; c=$?; [ $c = 0 ] || [ $c = 3 ]; }
stamps() { python3 -I - "$P/T08.log" <<'X'
import os, re, sys
for l in open(sys.argv[1]):
    m = re.match(r"\s+(/.*?)(   \(no provenance.*)?$", l.rstrip("\n")) or re.match(r"\s+[0-9a-f]{16}\s+(/.*)$", l.rstrip("\n"))
    if m: s = os.lstat(m[1]); print(m[1], s.st_ino, s.st_size, s.st_mtime_ns, s.st_ctime_ns)
X
}
measure() { python3 -I "$H/protect.py" measure "$ROOT" --to "$P/never-created"; c=$?; [ ! -e "$P/never-created" ] && { [ $c = 0 ] || [ $c = 3 ]; }; }
survey() { nice python3 -I "$H/survey.py" "$ROOT"; }
budgets() { python3 -I "$H/preflight.py" check LEANQEC-001B --commit "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["procedures"]["LEANQEC-001B"]["commit"])' "$H/resources.json")" --path "$OUT"; [ $? = 75 ]; }
unchanged() { stamps > "$P/after.txt"; cmp "$P/before.txt" "$P/after.txt" && [ -z "$(git -C "$H" status --porcelain)" ]; }

stage T01 "the clone is the named commit, without changes" source_
stage T02 "every tool file matches the seal, and none is unlisted" seal
stage T03 "age and Python are present" prereq
stage T04 "test packages installed from pinned digests" env_
stage T05 "survey tests" python3 -I "$H/test_survey.py"
stage T06 "archive, backend and preflight tests" tests
stage T07 "every altered copy of the tools is caught" bite
stage T08 "accepted backends looked up on this server" originals; stamps > "$P/before.txt"
stage T09 "added storage measured, nothing copied" measure
stage T10 "survey of this server" survey
stage T11 "LeanQEC 001B is blocked here, and no tool can delete evidence" eval "budgets && nodelete"
stage T12 "backends and clone unchanged by this run" unchanged
rm -rf "$P/venv"      # this run's own test packages

n=$(grep -c "PASS" "$E/stages.tsv"); ran=$(cut -f1 "$E/stages.tsv" | tr '\n' ' '); [ "$ran" = "$ROSTER " ] || ran=short
result=PASS; [ "$n" = 12 ] || result=FAIL; [ "$ran" = short ] && result=INCOMPLETE
{ echo "result $result"; echo "commit $COMMIT"; echo "date $(date -u +%Y-%m-%dT%H:%M:%SZ)"; . /etc/os-release; echo "system $PRETTY_NAME $(uname -m)"; echo "python $(python3 -c 'import platform; print(platform.python_version())')"; echo "age $(age --version)"
  echo "tests $(grep -hE '^Ran ' "$P/T05.log" "$P/T06.log" | cut -d' ' -f2 | paste -sd+ )"; echo "altered copies caught $(grep -c ^caught "$P/T07.log")"; echo "free GB at the start $((free / 1000000000))"
  echo "accepted backends found $(grep -c ^FOUND "$P/T08.log") of $(grep -cE '^(FOUND|MISSING)' "$P/T08.log")"; grep -E '^(FOUND|MISSING)' "$P/T08.log" | sed 's/^/  /'; echo "backend protection would add $(sed -n 's/^ADDED_MB=//p' "$P/T09.log") MB"; } > "$E/summary.txt"
(cd "$E" && sha256sum stages.tsv summary.txt > SHA256SUMS); cat "$E/summary.txt"; echo "evidence $(sha256sum "$E/SHA256SUMS" | cut -d' ' -f1)"; echo "RLT-OPS-001 PART A: $result"
case $result in PASS) exit 0;; FAIL) echo "logs are in $P"; exit 1;; *) exit 3;; esac
