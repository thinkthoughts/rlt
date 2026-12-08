# RLT-PDE-003C — optimal enclosure verification

Operator-supplied VPS transcript. Corrected candidate commit 210acf859cf3659a584d14e565987ae8cf1400ec. Original failed candidate c9a950ec26d93d275c839964a605b0b30d5853c8.

The original candidate failed two rewrites in quadratic_attainment because the target retained a lambda application. The downstream quadratic_optimal report inherited sorryAx. The corrected candidate adds explicit change tactics before both rewrites; mathematical statements and predecessor module are unchanged.

Reported source identity and Quadratic.olean fingerprint checks passed. Corrected compilation took 5.771 seconds (user 3.003s, sys 3.858s). Two nonfatal deprecation warnings concern if_pos and if_neg.

| Declaration | Reported axiom set |
|---|---|
| square_lower_attained | propext, Classical.choice, Quot.sound |
| square_upper_attained | propext, Classical.choice, Quot.sound |
| affine_attainment | propext, Classical.choice, Quot.sound |
| shifted_square_attainment | propext, Classical.choice, Quot.sound |
| quadratic_attainment | propext, Classical.choice, Quot.sound |
| linear_attainment | propext, Classical.choice, Quot.sound |
| attained_bounds_minimal | none |
| quadratic_optimal | propext, Classical.choice, Quot.sound |
| linear_optimal | propext, Classical.choice, Quot.sound |

```
Declarations audited: 9
1 []
8 ['Classical.choice', 'Quot.sound', 'propext']
OPTIMAL AXIOM GATE: PASS
47682fe84d5fe2c0e3de5c4ab675185071a73171cb36555e18eea90ab3f9230c  Optimal.lean
88b39901f1c7391981ae18ed55fb8af388f065812b9b03d17091c601591a56d8  Optimal.olean
ad579b9e23e36a2ee1f7f91ea655f36b795a777e40e53bbbaee4c239bbd1d24c  optimal.log
2e0942eeaf71e280f4b293e41f3481ef71b015b071a5dc0fa840e5053b21cc47  optimal-failed-001.log
RLT-PDE-003C OPTIMAL KERNEL: PASS
```

Status: REPORTED_PASS. Pasted command text is partially corrupted; execution results are preserved as supplied. Fingerprints are operator-reported, not independently rehashed here. The failed log is retained. No sorryAx appears in the successful ordered declaration audit.

General rational quadratic and linear enclosure containment, endpoint attainment and minimality are now reported kernel-verified. This establishes the smallest enclosing rational-endpoint interval, not surjectivity onto every rational value between the extrema. Direct general FloatLib implementation correspondence, independent finite statement reconstruction, independent checker replay, sealing and publication inspection remain pending.

Cumulative reported PDE declarations: 504 + 688 + 14000 + 5 + 9 = 15206. PDE-003 contributes 14014, including 14 general theorems. Smoke overlap excluded. Overall PDE-003 scoped acceptance remains pending.
