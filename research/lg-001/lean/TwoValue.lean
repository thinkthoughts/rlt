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

end RltLg
