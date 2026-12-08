# RLT-PDE-001D — targeted checker replay

Evidence: operator-supplied VPS terminal transcript, local date 2026-12-07. The prescribed commands use the Lean 4.36.0 toolchain and target module RltPde001B via LEAN_PATH, with a 1800-second timeout for each checker.

```
=== leanchecker ===
real 0m12.279s
user 0m4.054s
sys  0m8.180s
leanchecker: PASS
=== leanchecker-paranoid ===
real 0m12.371s
user 0m4.442s
sys  0m7.892s
leanchecker-paranoid: PASS
```

Both commands reportedly exited zero. The compiled module digest, successful compilation transcript and log comparison output have not yet been supplied; bind these checker results to the exact generated source before final acceptance. These are standalone module-targeted runs, not a sandboxed Lake project-wide check. No claim is made about Nanoda or Con-ron acceptance. Elaborated statement inspection, artifact identity and external checker export/replay remain pending. Overall acceptance: PENDING.
