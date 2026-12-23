# RLT-OPS-001 part C: post-quantum archive workflow

Registered 2026-12-23, before its tool was written. It adds to [part C](../rlt-ops-001/ACCEPTANCE.md#part-c) and changes nothing in `rlt-ops-001/`, so the tools Dan ran in parts A and B stay byte-identical.

## Reported by Dan, 2026-12-23

- Parts A and B passed independently on the server. All five accepted backends are protected and verified. The report did not name the commit, and we have not seen the output.
- The Mac has age 1.4.0 and a post-quantum key pair. The server has age 1.0.0.
- The archive disk is `DAN51SSD`, with 865 GiB available.

## Finding

age 1.0.0 cannot encrypt to a post-quantum key. Built-in support starts with [age 1.3.0](https://github.com/FiloSottile/age/blob/v1.4.0/README.md). The official plugin for older versions needs plugin support, which 1.0.0 lacks.

## Decision

The key stays. The server gets age 1.4.0 **beside** its own age, in `~/.local/opt/age-1.4.0`, used only by this workflow. The download is pinned by SHA-256. A classic key, or a list that mixes both kinds, is refused.

[13 controls](controls.json) are registered. No part of this authorizes deletion.
