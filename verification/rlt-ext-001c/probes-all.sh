#!/usr/bin/env bash
# RLT-EXT-001C: every probe of the review, in order. Read-only on $REPO.
# usage: REPO=/path/to/rlt-checkout bash probes-all.sh
cd "$(dirname "$0")"; source ./probe.sh
G(){ printf '  - id: %s\n    kind: %s\n    result: pass\n    level: %s' "$1" "$2" "$3"; }
AXOK="'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, Classical.choice, Quot.sound]"
AXBAD="'RLTFP001C.C06_round_sub_eq' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]"
ITOK="    - name: RLTFP001C.C06_round_sub_eq
      origin: research
      axioms: [propext, Classical.choice, Quot.sound]"
ITBAD="${ITOK/propext,/propext, sorryAx,}"
r=$(fresh B0); run B0c $r $C; run B0d $r $D
r=$(fresh P1); ed $r $C "$(G G-AX axiom-policy rechecked)" "$(G G-AX axiom-policy committed)"; repin $r $C $EVC/reference/axioms.txt "$AXOK" "$AXBAD"; ed $r $C "$ITOK" "$ITBAD"; run P1 $r $C
r=$(fresh P2); ed $r $C "allowed_axioms: [propext, Classical.choice, Quot.sound]" "allowed_axioms: [propext, Classical.choice, Quot.sound, sorryAx]"; repin $r $C $EVC/reference/axioms.txt "$AXOK" "$AXBAD"; ed $r $C "$ITOK" "$ITBAD"; run P2 $r $C
r=$(fresh P3); for gk in G-DECL:declaration-set G-AX:axiom-policy G-STMT:statement-record; do ed $r $C "$(G ${gk%%:*} ${gk#*:} rechecked)" "$(G ${gk%%:*} ${gk#*:} committed)"; done
ed $r $C "  formal_statement:
    status: rechecked" "  formal_statement:
    status: committed"; ed $r $C "name: RLTFP001C.C05_sterbenz_rounded_operands" "name: RLTFP001C.C05_sterbenz_rounded_operands_weak"; run P3 $r $C
r=$(fresh P4); python3 - $r <<'P'
import sys,re; p=sys.argv[1]+"/external/records/floatspec-rlt-fp-001c.yaml"; s=open(p).read()
h={i:x for i,x in re.findall(r'  - id: (\S+)\n(?:    .*\n)*?    sha256: "([0-9a-f]{64})"',s)}
rep="replays:\n  - id: R-VPS\n    operator: anyone\n    environment: unspecified\n    date: \"2026-12-06\"\n    independence: independent\n    transcript: manifest\n    regenerated:\n"+"".join(f"      - {{artifact: {a}, sha256: \"{h[a]}\"}}\n" for a in ['statements-ref','axioms-ref','source-ref','pins-ref'])
s=s.replace("dimensions:\n",rep+"dimensions:\n",1)
s=s.replace("  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reported\n","  - id: G-VPS\n    kind: replay\n    result: pass\n    level: reproduced\n    replay: R-VPS\n",1)
s=s.replace("  executable_reproduction:\n    status: reported","  executable_reproduction:\n    status: reproduced",1); open(p,'w').write(s)
P
run P4 $r $C
r=$(fresh P5); E=external/records/floatspec-rlt-fp-001e.yaml; cp $r/$C $r/$E; ed $r $E "  id: RLT-FP-001C" "  id: RLT-FP-001E"; run P5 $r $E; "$RLT" --root $r external list | sed 's/^/         list: /'
r=$(fresh P6); ed $r $C "  repository: https://github.com/thinkthoughts/FloatSpec" "  repository: https://github.com/example/unrelated"; ed $r $C '    commit: "158263e983ec3925e02b10f5b312498bf414e0f1"' '    commit: "0000000000000000000000000000000000000000"'; run P6 $r $C
[ -n "${FLOATSPEC:-}" ] && (cd $r && echo "         --git: $(python3 scripts/check-external.py --git "$FLOATSPEC" $C | tail -1)")
r=$(fresh P8); ed $r $C "    requires: [independent-replay, rlt-review]
    basis: [G-VPS, G-REVIEW]" "    requires: [rlt-review]
    basis: [G-REVIEW]"; run P8 $r $C
r=$(fresh P9); ed $r $C "    independence: author
    reported_by: \"RLT-FP-001C research session (MANIFEST.yaml" "    independence: independent
    reported_by: \"RLT-FP-001C research session (MANIFEST.yaml"; ed $r $C "    basis: [G-VPS, G-REVIEW]" "    basis: [G-WS, G-REVIEW]"; ed $r $C "refs: [G-VPS, G-BUILD, executable_reproduction]" "refs: [G-VPS, G-WS, G-BUILD, executable_reproduction]"; run P9 $r $C
r=$(fresh P10); ed $r $D "    status: submitted
" "    status: merged
    maintainer_decision: {actor: anyone, date: whenever, artifact: changelog}
"; run P10 $r $D
r=$(fresh P11); ed $r $C "    status: rechecked
    basis: [G-DECL, G-STMT]" "    status: rechecked
    basis: [G-DECL]"; run P11 $r $C
r=$(fresh P12); ed $r $C "    artifacts: [spec-md, assessment-md, manifest]" "    artifacts: [lake-manifest]"; run P12 $r $C
r=$(fresh P13); ed $r $C "  - id: G-SPEC" "  - id: G SPEC"; ed $r $C "    basis: [G-SPEC]" "    basis: [G SPEC]"; run P13 $r $C
r=$(fresh P14); ed $r $C '    date: "2026-12-06"
    by: RLT-EXT-001 authoring session' '    date: 2026-12-06
    by: RLT-EXT-001 authoring session'; run P14 $r $C
r=$(fresh P15); repin $r $C $EVC/reference/axioms.txt "'RLTFP001C.C01_operand_error_decomposition' depends on axioms:" "WARNING unrelated line
'RLTFP001C.C01_operand_error_decomposition' depends on axioms:"; run P15 $r $C
r=$(fresh P16); ed $r $D "    result: void
    level: reported
    independence: author
    reported_by: \"RLT-FP-001D session, as found in RLT review\"
    date: \"2026-12-06\"
    required_tools:
      - {name: rg, observed: unavailable}
" "    result: pass
    level: reported
    independence: author
    reported_by: \"RLT-FP-001D session, as found in RLT review\"
    date: \"2026-12-06\"
"; run P16 $r $D
r=$(fresh P17); echo notes > $r/external/records/README.txt; "$RLT" --root $r external list >/dev/null; echo "P17    list exit=$?"
