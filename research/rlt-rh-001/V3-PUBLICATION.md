# RLT-RH-001 — manuscript v3 public deployment receipt

**Date:** 2027-01-01 (Denver time).  
**Disposition:** publication completed; operator-reported live checks PASS.  
**Operator:** Dan Hawkley. Receipt recorded with ChatGPT (OpenAI) assistance from his supplied terminal output.

## Published sources

- [Manuscript author acceptance](V3-ACCEPTANCE.md), accepted revision 2 at `3e5094f2bc36dbf7363992bccf43d4b1683782af`.
- [V3 registry acceptance](V3-REGISTRY-ACCEPTANCE.md), independent VPS regression 414/414 PASS.
- [Registry merge, PR #27](https://github.com/thinkthoughts/rlt/pull/27), merge commit `48a671fea81396e097a54f23f5b681b8603d8a2e`.
- [translatePi publication commit](https://github.com/thinkthoughts/translatepi/commit/733a1d13db2eb87151738c271ce44da203a16f89).
- [RLT-FRO publication commit](https://github.com/thinkthoughts/rlt-fro/commit/6e49e2b935506526611f31b6c3294bb4a6e84833).

## Deployment and live checks

The operator fetched both site repositories, staged pinned files, checked the accepted local PDF hashes, backed up targeted live files, and updated ten targeted files. The RLT-FRO research register and RSS update was scoped to the RH entry. Backup: `/home/dan/rlt-rh-v3-publish.cmarrym0`.

| Live location | Operator-reported result |
|---|---|
| [Current manuscript PDF](https://translatepi.ai/rh.pdf) | Download succeeded; SHA-256 exactly matched accepted manuscript |
| [translatePi RH](https://translatepi.ai/RH/) | HTTP retrieval and v3 text check PASS |
| [Dedicated RH site](https://rh.translatepi.ai/) | HTTP retrieval and v3 text check PASS |
| [RLT-RH research entry point](https://rlt-fro.now/RLT-RH/) | HTTP retrieval and v3 text check PASS |

SHA-256 of the downloaded current PDF: `9fa53bbe5cd716bfd4f3c47983c78e1d7b559137935fd3a4d85caea2cb8c8573`.

Versioned PDFs were installed at [rh-v3.pdf](https://translatepi.ai/rh-v3.pdf) and [rh-v2.pdf](https://translatepi.ai/rh-v2.pdf). The script checked the local v3 alias digest before installation; separate live downloads of the versioned aliases were not part of this operator transcript. The three HTML checks were version-text checks, not full-page byte comparisons. This receipt is based on the operator's terminal report, not a separate live replay by the record author.

The supplied console ended with `=== DEPLOYMENT VERIFIED ===`.

## Scope

This receipt records distribution of the accepted manuscript and research summaries, not additional mathematical verification. Version 2 remains the source of record for the frozen Lean statements. S6, S7-R1, the strict OxiLean comparison and deferred full RLT-RV assurance retain their recorded scope and limitations. Math Note 02 is a separate written research extension. Publication does not establish the truth of RH.
