# External verification registry (RLT-EXT-001, hardened by RLT-EXT-001D and RLT-EXT-001F)

Records of verification performed **outside** RLT — a Lean development, a
replay script, an upstream pull request — kept apart from RLT's own proofs.

- `records/*.yaml` — one `rlt-external/2` record per research unit, named
  `<slug>-<research spec id>.yaml` for record id `ext.<slug>.<spec>`
  (`docs/RLT-EXT-001D-SPEC.md`).
- `registry.yaml` — registry-controlled policy: axiom policies and
  always-refused axioms, acceptance requirements and trust root per
  authority, source bindings, gate tool requirements (by level), gate
  artifact roles. Its SHA-256 is pinned in `cli/src/external.rs`; records
  narrow it, never expand it.
- `evidence/<slug>/<commit>/…` — exact bytes of the cited files, copied from
  the named commit with `git cat-file blob`, pinned by SHA-256 and git blob
  id. Data only: nothing here is built or executed.
- `replays/<record id>/<replay id>/…` — replay evidence (transcript and
  separately stored regenerated files), stored apart from source evidence.
- `schema/rlt-external-2.schema.json` — record structure (the validator is
  authoritative); `schema/rlt-external-1.schema.json` is kept as the
  historical RLT-EXT-001A/B schema.

```sh
rlt external list
rlt external inspect  external/records/floatspec-rlt-fp-001c.yaml
rlt external validate external/records/floatspec-rlt-fp-001d.yaml --format json
python3 -I scripts/verify-deps.py                    # mandatory dependency preflight
python3 -I scripts/check-external.py [--git CLONE]   # independent cross-check
```

An external record is never a native RLT theorem, citation target or
registered axiom set. A CONSISTENT verdict means the record is well formed and
bound to its registered source, its pinned evidence is present and unchanged,
every check the pinned evidence permits agrees, and each claimed status is
backed at the level claimed. It establishes neither mathematical truth,
authenticated operator identity or execution, implementation correspondence
nor physical correspondence. Maintainer decisions appear as reported
observations, and so do research-acceptance decisions: no authority has an
implemented trust root, so stored bytes cannot establish that an authority
decided (`docs/RLT-EXT-001F-SPEC.md` F04). Tool availability in a record is
what the record states; at `reproduced` it must also be reported by the
replay transcript, and it is never independently observed (F05).
