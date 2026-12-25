#!/usr/bin/env bash
# RLT-EXT-001C probes. Read-only with respect to the candidate checkout:
# each probe copies external/ and scripts/check-external.py into a fresh
# scratch root, applies one mutation (python edit), and runs both validators.
set -u
REPO=${REPO:-/home/claude/rlt}
RLT=$REPO/target/release/rlt
OUT=/home/claude/review/scratch
C=external/records/floatspec-rlt-fp-001c.yaml
D=external/records/floatspec-rlt-fp-001d.yaml
EVC=external/evidence/floatspec/1511f2b5ef3e5354533ca2691c55802df9e70433/research/rlt-fp-001c
fresh(){ rm -rf "$OUT/$1"; mkdir -p "$OUT/$1/scripts"; cp -r "$REPO/external" "$OUT/$1/"; cp "$REPO/scripts/check-external.py" "$OUT/$1/scripts/"; echo "$OUT/$1"; }
# ed ROOT FILE FROM TO : literal one-time replace, must match
ed(){ python3 - "$@" <<'P'
import sys; r,f,a,b=sys.argv[1:5]; p=f"{r}/{f}"; s=open(p,encoding='utf-8').read()
assert a in s, (f,a); open(p,'w',encoding='utf-8').write(s.replace(a,b,1))
P
}
# repin ROOT RECORD EVFILE FROM TO : edit evidence bytes and update the record's pin
repin(){ python3 - "$@" <<'P'
import sys,hashlib; r,rec,f,a,b=sys.argv[1:6]; p=f"{r}/{f}"; old=open(p,'rb').read(); s=old.decode()
assert a in s,(f,a); new=s.replace(a,b,1).encode(); open(p,'wb').write(new)
q=f"{r}/{rec}"; t=open(q).read(); h=hashlib.sha256(old).hexdigest(); assert h in t; open(q,'w').write(t.replace(h,hashlib.sha256(new).hexdigest()))
P
}
run(){ local name=$1 root=$2 rec=$3; local v; v=$("$RLT" --root "$root" external validate "$rec" 2>&1); local e=$?
  local py; py=$(cd "$root" && python3 scripts/check-external.py "$rec" 2>&1 | tail -1); local pe=$?
  printf '%-6s rust=%-11s exit=%s  python=%s\n' "$name" "$(echo "$v" | sed -n 's/^verdict *\([A-Z]*\).*/\1/p')" "$e" "$py"
  echo "$v" | grep '^finding' | sed 's/^/         /' | cut -c1-230; }
