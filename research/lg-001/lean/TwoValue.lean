import Mathlib

/- RLT-LG-003 / LG-F03
   Candidate Lean source; build and axiom audit pending.
   Natural-valued maps bounded by 2 encode the two-letter chain.
-/
namespace RltLg

variable {P : Type*} [PartialOrder P]

def Valid (D : Set P) (f : P → ℕ) : Prop :=
  (∀ x, f x < 2) ∧ StrictMono f ∧ (∀ x ∈ D, f x = 0)

def ThreeChain : Prop := ∃ x y z : P, x < y ∧ y < z

def BadDiagonal (D : Set P) : Prop :=
  ∃ d ∈ D, ∃ x : P, x < d

def Isolated (x : P) : Prop :=
  (∀ y : P, ¬ y < x) ∧ (∀ y : P, ¬ x < y)

theorem no_three_chain {D : Set P} {f : P → ℕ}
    (h : Valid D f) : ¬ ThreeChain (P := P) := by
  rintro ⟨x, y, z, hxy, hyz⟩
  have h1 := h.2.1 hxy
  have h2 := h.2.1 hyz
  have h3 := h.1 z
  omega

theorem no_bad_diagonal {D : Set P} {f : P → ℕ}
    (h : Valid D f) : ¬ BadDiagonal D := by
  rintro ⟨d, hd, x, hxd⟩
  have h1 := h.2.1 hxd
  have h2 := h.2.2 d hd
  omega

/-- Canonical assignment: precisely the nonminimal elements receive 1. -/
noncomputable def canonical (x : P) : ℕ := by
  classical
  exact if ∃ y : P, y < x then 1 else 0

theorem canonical_valid (D : Set P)
    (hc : ¬ ThreeChain (P := P)) (hd : ¬ BadDiagonal D) :
    Valid D canonical := by
  classical
  refine ⟨?_, ?_, ?_⟩
  · intro x
    unfold canonical
    split <;> omega
  · intro x y hxy
    have hx : ¬ ∃ z : P, z < x := by
      rintro ⟨z, hzx⟩
      exact hc ⟨z, x, y, hzx, hxy⟩
    have hy : ∃ z : P, z < y := ⟨x, hxy⟩
    simp [canonical, hx, hy]
  · intro x hx
    have hn : ¬ ∃ y : P, y < x := by
      rintro ⟨y, hy⟩
      exact hd ⟨x, hx, y, hy⟩
    simp [canonical, hn]

theorem valid_exists_iff (D : Set P) :
    (∃ f : P → ℕ, Valid D f) ↔
      ¬ ThreeChain (P := P) ∧ ¬ BadDiagonal D := by
  constructor
  · rintro ⟨f, hf⟩
    exact ⟨no_three_chain hf, no_bad_diagonal hf⟩
  · rintro ⟨hc, hd⟩
    exact ⟨canonical, canonical_valid D hc hd⟩

theorem forced_lower {D : Set P} {f : P → ℕ}
    (h : Valid D f) {x y : P} (hxy : x < y) : f x = 0 := by
  have h1 := h.2.1 hxy
  have h2 := h.1 y
  omega

theorem forced_upper {D : Set P} {f : P → ℕ}
    (h : Valid D f) {x y : P} (hxy : x < y) : f y = 1 := by
  have h1 := h.2.1 hxy
  have h2 := h.1 y
  omega


/-- The free positions are exactly the isolated, unconstrained elements. -/
def Free (D : Set P) := {x : P // Isolated x ∧ x ∉ D}

def Assignments (D : Set P) := {f : P → ℕ // Valid D f}

/-- All nonfree values are forced, even without finiteness. -/
theorem forced_eq_canonical {D : Set P} {f : P → ℕ}
    (hf : Valid D f) {x : P} (hn : ¬ (Isolated x ∧ x ∉ D)) :
    f x = canonical x := by
  classical
  by_cases hp : ∃ y : P, y < x
  · have hv : f x = 1 := by
      obtain ⟨y, hy⟩ := hp
      exact forced_upper hf hy
    simp [canonical, hp, hv]
  · by_cases hs : ∃ y : P, x < y
    · have hv : f x = 0 := by
        obtain ⟨y, hy⟩ := hs
        exact forced_lower hf hy
      simp [canonical, hp, hv]
    · have hi : Isolated x :=
        ⟨fun y hy => hp ⟨y, hy⟩, fun y hy => hs ⟨y, hy⟩⟩
      have hd : x ∈ D := by
        by_contra h
        exact hn ⟨hi, h⟩
      simpa [canonical, hp] using hf.2.2 x hd

noncomputable def extendAssignment (D : Set P)
    (g : Free D → Fin 2) (x : P) : ℕ := by
  classical
  exact if h : Isolated x ∧ x ∉ D then (g ⟨x, h⟩).val else canonical x

theorem extend_valid (D : Set P) (hc : ¬ ThreeChain (P := P))
    (hd : ¬ BadDiagonal D) (g : Free D → Fin 2) :
    Valid D (extendAssignment D g) := by
  classical
  have hcan := canonical_valid D hc hd
  refine ⟨?_, ?_, ?_⟩
  · intro x
    unfold extendAssignment
    split
    · rename_i h
      exact (g ⟨x, h⟩).isLt
    · exact hcan.1 x
  · intro x y hxy
    have hx : ¬ (Isolated x ∧ x ∉ D) := fun h => h.1.2 y hxy
    have hy : ¬ (Isolated y ∧ y ∉ D) := fun h => h.1.1 x hxy
    simpa [extendAssignment, hx, hy] using hcan.2.1 hxy
  · intro x hx
    have hn : ¬ (Isolated x ∧ x ∉ D) := fun h => h.2 hx
    simpa [extendAssignment, hn] using hcan.2.2 x hx

/-- Restriction to free positions and extension by forced values are inverse. -/
noncomputable def assignmentEquiv (D : Set P)
    (hc : ¬ ThreeChain (P := P)) (hd : ¬ BadDiagonal D) :
    Assignments D ≃ (Free D → Fin 2) where
  toFun f x := ⟨f.val x.val, f.property.1 x.val⟩
  invFun g := ⟨extendAssignment D g, extend_valid D hc hd g⟩
  left_inv := by
    intro f
    apply Subtype.ext
    funext x
    change extendAssignment D
      (fun u => ⟨f.val u.val, f.property.1 u.val⟩) x = f.val x
    classical
    by_cases h : Isolated x ∧ x ∉ D
    · simp [extendAssignment, h]
    · simpa [extendAssignment, h] using
        (forced_eq_canonical f.property h).symm
  right_inv := by
    intro g
    funext x
    apply Fin.ext
    change extendAssignment D g x.val = (g x).val
    rcases x with ⟨x, hx⟩
    simp [extendAssignment, hx]

/-- The finite cardinality corresponding to V(P,D). -/
noncomputable def V (D : Set P) : ℕ := Nat.card (Assignments D)

theorem V_zero_of_obstruction (D : Set P)
    (h : ThreeChain (P := P) ∨ BadDiagonal D) : V D = 0 := by
  letI : IsEmpty (Assignments D) := ⟨fun f => by
    rcases h with hc | hd
    · exact no_three_chain f.property hc
    · exact no_bad_diagonal f.property hd⟩
  exact Nat.card_of_isEmpty

theorem V_eq_pow [Finite P] (D : Set P)
    (hc : ¬ ThreeChain (P := P)) (hd : ¬ BadDiagonal D) :
    V D = 2 ^ Nat.card (Free D) := by
  haveI : Finite (Free D) := inferInstanceAs (Finite {x : P // Isolated x ∧ x ∉ D})
  unfold V
  rw [Nat.card_congr (assignmentEquiv D hc hd), Nat.card_fun, Nat.card_fin]

/-- Candidate formalization of the general finite-poset part of Lemma 4.1. -/
theorem lemma_4_1 [Finite P] (D : Set P) :
    (ThreeChain (P := P) ∨ BadDiagonal D → V D = 0) ∧
    (¬ ThreeChain (P := P) → ¬ BadDiagonal D →
      V D = 2 ^ Nat.card (Free D)) :=
  ⟨V_zero_of_obstruction D, V_eq_pow D⟩

#print axioms lemma_4_1

end RltLg
