# RLT-RH-001 · Math note 01
## Idempotence is not invariance of the zero set

2026-12-29 · S7 correspondence supplement

**Status.** Elementary mathematical deduction from the accepted local definition of
\(\mathrm{left5}\). The fixed-point equivalence with Mathlib's RH is the accepted
S6 result R3; the new general idempotence equation below was not a separately
frozen or independently replayed S6 target. Neither assertion below proves RH.

### 1. Three distinct types

Let
\[
 C=\{s\in\mathbb C:\Re(s)=1/2\},\qquad
 Z=\{s\in\mathbb C:\zeta(s)=0,\ 0<\Re(s)<1\}.
\]
The manuscript's v2 definitions are
\[
 \mathrm{left4}(s)=\Re(s),\qquad
 \mathrm{lift5}(s)\iff \mathrm{left4}(s)=1/2,\qquad
 \mathrm{left5}(A)=A\cap C .
\]
Thus left4 is a map from complex to real numbers; lift5 is a predicate on complex
numbers; left5 is an endomap of the power set of the complex numbers.
It selects existing members, not moving a point horizontally onto the critical
line or changing its zeta value. These names are local to RLT.RH001.

### 2. The idempotence theorem

Put \(P=\mathrm{left5}\). For every \(A\subseteq\mathbb C\),
\[
 \boxed{P(P(A))=P(A).}
\]
**Proof.** For each complex number \(s\),
\[
\begin{aligned}
 s\in P(P(A))
 &\iff (s\in A\ \land\ s\in C)\ \land\ s\in C\\
 &\iff s\in A\ \land\ s\in C\\
 &\iff s\in P(A).
\end{aligned}
\]
Set extensionality gives the equality. Equivalently,
\((A\cap C)\cap C=A\cap C\). No fact about the zeta function is used.

In particular, \(P(A)\subseteq A\), and \(P\) is monotone: if \(A\subseteq
B\) then \(P(A)\subseteq P(B)\). The fixed points of \(P\) are exactly the
subsets of \(C\):
\[
 P(A)=A\quad\Longleftrightarrow\quad A\subseteq C.
\]
The forward direction follows from membership in \(P(A)\); the reverse
follows from \(A\cap C=A\).

### 3. The RH-specific fixed point

Idempotence gives \(P(P(Z))=P(Z)\) unconditionally. It says nothing by itself
about whether the first application removes any members of \(Z\).

The RH-specific assertion is instead
\[
 \boxed{Z=P(Z).}
\]
Equivalently, every \(s\in Z\) satisfies lift5, or the removed set
\(Z\setminus P(Z)\) is empty. These statements concern the input \(Z\),
not the output \(P(Z)\).

For a counterexample to the inference from idempotence to invariance, take
\(A=\{1/4,1/2\}\) (real numbers embedded in the complex plane). Then
\(P(A)=\{1/2\}\) and \(P(P(A))=P(A)\), but \(A\ne P(A)\). This is an
arbitrary set, not a claim about zeta zeros.

So the unconditional idempotence identity is a structural property of the
selector. Whether \(Z\) belongs to its fixed-point family is precisely the
mathematical question expressed by RH, not a consequence of idempotence.

### 4. Exact correspondence and verification boundary

The frozen Lean companion defines left5 by membership and the real-part
constraint (R0_left5). R1 and R1_lift5 identify \(Z=P(Z)\) with the strip
form and the predicate form. R4 bridges the strip and Mathlib-style forms
for any complex function satisfying the registered N1 and N2 zero-location
conditions. R3 instantiates R4 with Mathlib's zeta function:

~~~lean
theorem R3 : Z = left5 Z ↔ RiemannHypothesis :=
  R4 riemannZeta zeta_N1 zeta_N2
~~~

S6 accepted the 12 frozen statements and 33 amended controls on independent
VPS replay, subject to the scope in the acceptance record. It proves neither
side of R3. Native Lean and raw OxiLean and pinned Nanoda replay succeeded;
the strict OxiLean comparison remains FAIL / NOT ESTABLISHED, the stopped run
remains BLOCKED, and full RLT-RV assurance is deferred (RV-DEV-017/018 and
remaining gates). The companion is not an extension of the RLT kernel.

This note adds a hand-proved corollary and counterexample, not a change to the
frozen companion, its evidence, the v2 manuscript or its acceptance verdict.
If a dedicated Lean theorem for idempotence is desired, register and check it
separately; do not count it among the twelve S6 statements.

### 5. Source and record links

- [Manuscript v2 (frozen LaTeX)](https://github.com/thinkthoughts/rlt/blob/e558a7640abb811b8ea940d86c0dd0340ba32cf3/research/rlt-rh-001/sources/rh_invariance_projection_v2.tex)
  (SHA-256: c8c337b32f2624cca47eef047feea14138231fc4699f919fc513dd7737c179ae).
- [Definitions](https://github.com/thinkthoughts/rlt/blob/e558a7640abb811b8ea940d86c0dd0340ba32cf3/research/rlt-rh-001/companion/RLTRH001/Defs.lean),
  [R0, R1, R4](https://github.com/thinkthoughts/rlt/blob/e558a7640abb811b8ea940d86c0dd0340ba32cf3/research/rlt-rh-001/companion/RLTRH001/Basic.lean)
  and [R3](https://github.com/thinkthoughts/rlt/blob/e558a7640abb811b8ea940d86c0dd0340ba32cf3/research/rlt-rh-001/companion/RLTRH001/Bridge.lean).
- [S6 independent acceptance](https://github.com/thinkthoughts/rlt/blob/6603f3780817bebddbff7a82828c451d7dfde558/research/rlt-rh-001/ACCEPTANCE.md).
- [RLT-RH-001 public reading point](https://translatepi.ai/RH).

The RLT source registry and roadmap should point to the written source,
the exact formal statements and the evidence, separately from this
expository deduction. A registered record is not a kernel proof.
