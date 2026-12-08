# RLT-PDE-003C — general quadratic kernel verification

Operator-supplied VPS transcript. Candidate commit 6693af93d07c73fa8a09a251e0ed3a2ecff536c2. FloatLib pin cae852a3ad458573386ec4574c0a46960fb5ac30; Lean 4.36.0, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9.

```
SOURCE IDENTITY: PASS
real 0m27.078s
user 0m4.052s
sys 0m15.162s
'RltPde003C.completed_square' depends on axioms: [propext, Classical.choice, Quot.sound]
'RltPde003C.square_bounds' depends on axioms: [propext, Classical.choice, Quot.sound]
'RltPde003C.affine_bounds' depends on axioms: [propext, Classical.choice, Quot.sound]
'RltPde003C.quadratic_bounds' depends on axioms: [propext, Classical.choice, Quot.sound]
'RltPde003C.linear_bounds' depends on axioms: [propext, Classical.choice, Quot.sound]
8783aa860b1f04102a3ebc6f49d421a38f5f536360df47c844cbcaabfb9fa2e1  Quadratic.lean
65ddc966282b4bdbfe06423282fa5c3d0bf40b72937464f8df89ed5d71467cc3  Quadratic.olean
cb0328247146cc4a342fa1850db057d2f8f860272da529f486b1141363e744fa  compile.log
RLT-PDE-003C GENERAL KERNEL: PASS
```

Two nonfatal linter diagnostics at line 9 report unnecessary sequential tactic focus (<;> versus ;). Source is retained unchanged. Pasted command text contains terminal corruption; reported result lines are preserved. All five named declaration axiom reports show the permitted set. Compilation and fingerprints are operator-reported; no fresh independent replay or published-byte inspection claimed.

General rational containment and the completed-square identity are distinct from exact range attainment, direct general FloatLib implementation correspondence and physical validity. Those stronger claims remain pending. Overall PDE-003 acceptance remains pending. Cumulative PDE inventory: 15197 reported kernel-checked declarations, including 14000 finite and five general PDE-003 declarations; smoke overlap excluded.
