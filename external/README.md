# External verification registry (RLT-EXT-001)

Records of verification performed **outside** RLT — a Lean development, a
replay script, an upstream pull request — kept apart from RLT's own proofs.

- `records/*.yaml` — one `rlt-external/1` record per research unit
  (`docs/RLT-EXT-001B-SPEC.md`).
- `evidence/<source>/<commit>/…` — exact bytes of the cited files, copied from
  the named commit with `git cat-file blob` and pinned in the record by
  SHA-256 and git blob id. They are data: nothing here is built or executed.
- `schema/rlt-external-1.schema.json` — the records' structure; the validator
  in `cli/src/external.rs` is authoritative.

```sh
rlt external list
rlt external inspect  external/records/floatspec-rlt-fp-001c.yaml
rlt external validate external/records/floatspec-rlt-fp-001d.yaml --format json
python3 scripts/check-external.py [--git CLONE]   # independent cross-check
```

An external record is never a native RLT theorem, citation target or
registered axiom set. A CONSISTENT verdict means the record is well formed,
its pinned evidence is present and unchanged, the registry's offline rechecks
agree, and each claimed status is backed at the level claimed. It does not
establish mathematical truth, authenticated provenance, implementation
correspondence or physical correspondence.
