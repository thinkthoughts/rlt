# RLT-RH-001 · Math Note 02
## Complementary selectors (sister objects)

2027-01-01 · New mathematical extension following Math Note 01.

**Status.** Elementary written derivation; separate from S6, S7-R1 and the
accepted manuscript v3. The term **sister object** is a local research
description proposed by Dan Hawkley, not a claim of an established categorical
construction. This note was drafted with ChatGPT (OpenAI) from the author's
proposal. No Lean or independent machine replay is claimed for the new statements.

### 1. Two selectors on the same domain

Let
$$
 C=\{s\in\mathbb C:\Re(s)=1/2\},\qquad
 Z=\{s\in\mathbb C:\zeta(s)=0,\ 0<\Re(s)<1\}.
$$

On the power set of $\mathbb C$, define
$$
 P(A)=\mathrm{left5}(A)=A\cap C,\qquad
 Q(A)=A\setminus P(A)=A\cap(\mathbb C\setminus C).
$$

$Q$ is the complementary selector, or sister object, to $P$. Both retain
existing elements of their input. $Q(A)$ is the complement of $P(A)$
**relative to $A$**, not in general the complement of $P(A)$ in
$\mathbb C$. No new registered operation name is assigned here.

### 2. Partition and composition

For every $A\subseteq\mathbb C$,
$$
 A=P(A)\sqcup Q(A),\qquad P(A)\cap Q(A)=\varnothing.
$$

Proof: each $s\in A$ satisfies exactly one of $s\in C$ and $s\notin C$.
The two resulting subsets are disjoint, and their union is $A$.
Conversely every element of either subset belongs to $A$.

Composition is ordinary composition of set maps, $(P\circ Q)(A)=P(Q(A))$.
The composition table is

| Outer / inner | $P$ | $Q$ |
|---|---|---|
| $P$ | $P$ | $E$ |
| $Q$ | $E$ | $Q$ |

where $E(A)=\varnothing$ for every $A$. In particular,
$$
 P\circ P=P,\quad Q\circ Q=Q,\quad P\circ Q=Q\circ P=E.
$$

Proof: for every input $A$, intersecting with $C$ twice gives $A\cap C$;
intersecting with its complement twice gives $A\cap C^c$; either mixed
intersection gives $A\cap C\cap C^c=\varnothing$. Extensionality of
functions establishes the map equalities. Both selectors are monotone and
contractive by set inclusion. $E$ is a map, whereas $\varnothing$ is a
set; keeping the types distinct avoids equating a function with a set.

Pointwise union recovers the identity map:
$$
 (P\vee Q)(A):=P(A)\cup Q(A)=A.
$$

This is an identity for the union of outputs, not for composition. Neither
selector is asserted to be a unit for a smash product.

### 3. The RH-specific obligation

The fixed points of $P$ are precisely the subsets of $C$. By the partition,
$$
 A=P(A)\quad\Longleftrightarrow\quad Q(A)=\varnothing.
$$

Proof: if $A=P(A)$, then $A\setminus P(A)=\varnothing$; conversely if that
difference is empty, $A\subseteq P(A)$, and $P(A)\subseteq A$ by definition.

Apply this to $Z$. The frozen S6 theorem R3 is
$$
 Z=P(Z)\quad\Longleftrightarrow\quad\mathrm{RH}_{\mathrm{Mathlib}}.
$$
Combining it with the written deduction above yields the proposed
complementary formulation
$$
 \boxed{Q(Z)=\varnothing\quad\Longleftrightarrow\quad
 \mathrm{RH}_{\mathrm{Mathlib}}.}
$$

A member of $Q(Z)$ would be a nontrivial zero off the critical line. The
partition and composition laws hold for arbitrary inputs and alone give
no reason for $Q(Z)$ to be empty. In particular, $P(Q(Z))=\varnothing$
holds whether or not $Q(Z)$ itself is empty.

For a counterexample to inferring emptiness merely from these laws, take
$A=\{1/4,1/2\}$ as a subset of $\mathbb C$. Then
$P(A)=\{1/2\}$ and $Q(A)=\{1/4\}$; all four composition identities hold,
but $Q(A)\ne\varnothing$. This is an arbitrary set, not a claim about
zeta zeros.

### 4. Next registered questions

A future formalization can separately register the two selectors' types,
partition, both idempotence laws, both zero-composition laws, and the
equivalence between $Q(Z)=\varnothing$ and the existing R3. The additional
mathematical obligation is to establish that $Q(Z)$ has no members.
No proof of that obligation is given here. Categorical interpretations
(e.g. a smash-product construction or a unit) require separately specified
objects, operations and universal properties.

### 5. Sources and evidence boundary

- [Math Note 01](MATH-NOTE-01.md): general idempotence and the RH-specific fixed point.
- [S6 acceptance](ACCEPTANCE.md): scope-qualified correspondence and replay of
  twelve frozen statements; strict OxiLean comparison remains FAIL / NOT
  ESTABLISHED, interrupted replay BLOCKED, full RLT-RV assurance deferred.
- [S7-R1 acceptance](S7-ACCEPTANCE.md): source registration and regression only.
- [Frozen Lean R3](https://github.com/thinkthoughts/rlt/blob/e558a7640abb811b8ea940d86c0dd0340ba32cf3/research/rlt-rh-001/companion/RLTRH001/Bridge.lean).
- [Accepted manuscript v3 revision 2](https://github.com/thinkthoughts/rlt/tree/3e5094f2bc36dbf7363992bccf43d4b1683782af/research/rlt-rh-001/manuscript-v3).

The accepted manuscript, sources, registry digest, frozen companion and
acceptance records remain unchanged by this note.
