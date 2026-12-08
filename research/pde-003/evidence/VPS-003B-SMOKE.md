# RLT-PDE-003B — smoke compilation and axiom audit

Operator-supplied VPS results. Generator specification commit 91180f12cf8abe2780c3ceb87871a7e800a9da6a. FloatLib pin cae852a3ad458573386ec4574c0a46960fb5ac30. Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9.

Smoke source selected cases 0001, 0047, 0401, 0604, 0801, 1000 from registered generated source. Initial invocation failed because the input was outside the default module root. Corrected invocation used --root=/tmp/pde-003b; no statement changes.

```
real 0m4.957s
user 0m3.773s
sys 0m2.007s
SMOKE KERNEL COMPILATION: PASS
Declarations audited: 84
84 ['Classical.choice', 'Quot.sound', 'propext']
SMOKE AXIOM GATE: PASS
e666ff5ec161619293ae9c78ad0a7ca24a293e355e868d03cc3aa952fe4a53af  Smoke.lean
155269b9cb8466a4743ee86ea1a77f385c1aafa76367ada558fbcb80e6c2dbb1  Smoke.olean
0f9ea5989f28afc959f460698108d74830d98841eabde450242f5702a661667c  smoke.log
32K Smoke.lean
124K Smoke.olean
8.0K smoke.log
```

Reported PASS for smoke compilation and ordered declaration-specific axiom audit. Pasted command text is garbled in places; the terminal results above are retained as reported, not reconstructed as executable evidence. The final shell sentinel was not present in the supplied output. Fingerprints remain operator-reported. No independent published artifact inspection, full inventory compilation, universal expression soundness or scoped acceptance claimed. Smoke declarations overlap the full inventory and must not be double counted.
