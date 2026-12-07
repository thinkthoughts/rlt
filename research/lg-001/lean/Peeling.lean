import Mathlib

/- RLT-LG-005A: generic peeling, candidate source, compilation pending.
   The full finite sum and strict-partition indexing are subsequent obligations. -/
namespace RltLg.Peeling

variable {P : Type*} [PartialOrder P]

def Valid (D : Set P) (j : ℕ) (f : P → ℕ) : Prop :=
  (∀ x, 1 ≤ f x ∧ f x ≤ 2*j-1) ∧ StrictMono f ∧
  (∀ x ∈ D, Even (f x))

def TwoValid (D : Set P) (g : P → ℕ) : Prop :=
  (∀ x, g x < 2) ∧ StrictMono g ∧ (∀ x ∈ D, g x = 0)

def Lower (I : Set P) : Prop :=
  ∀ ⦃x y : P⦄, x ≤ y → y ∈ I → x ∈ I

def cut (j : ℕ) (f : P → ℕ) : Set P := {x | f x < 2*j}

theorem cut_lower (D : Set P) (j : ℕ) {f : P → ℕ}
    (hf : Valid D (j+1) f) : Lower (cut j f) := by
  intro x y hxy hy
  have hm := hf.2.1.monotone hxy
  change f y < 2*j at hy
  change f x < 2*j
  omega

def restrictD (D I : Set P) : Set I := {x | x.val ∈ D}

theorem peel_lower (D : Set P) (j : ℕ) {f : P → ℕ}
    (hf : Valid D (j+1) f) :
    Valid (restrictD D (cut j f)) j (fun x => f x.val) := by
  refine ⟨?_,?_,?_⟩
  · intro x
    have h := x.property
    change f x.val < 2*j at h
    have hp := (hf.1 x.val).1
    omega
  · intro x y h
    exact hf.2.1 h
  · intro x hx
    exact hf.2.2 x.val hx

theorem peel_upper (D : Set P) (j : ℕ) {f : P → ℕ}
    (hf : Valid D (j+1) f) :
    TwoValid (restrictD D (cut j f)ᶜ)
      (fun x => f x.val - 2*j) := by
  refine ⟨?_,?_,?_⟩
  · intro x
    have hx : ¬ f x.val < 2*j := x.property
    have hu := (hf.1 x.val).2
    omega
  · intro x y h
    have hx : ¬ f x.val < 2*j := x.property
    have hy : ¬ f y.val < 2*j := y.property
    have hh := hf.2.1 h
    omega
  · intro x hx
    obtain ⟨n,hn⟩ := hf.2.2 x.val hx
    have hl : ¬ f x.val < 2*j := x.property
    have hu := (hf.1 x.val).2
    omega

noncomputable def glue (I : Set P) (j : ℕ)
    (a : I → ℕ) (b : Iᶜ → ℕ) (x : P) : ℕ := by
  classical
  exact if h : x ∈ I then a ⟨x,h⟩ else 2*j + b ⟨x,h⟩

theorem glue_valid (D I : Set P) (j : ℕ) (hj : 1 ≤ j)
    (hi : Lower I) {a : I → ℕ} {b : Iᶜ → ℕ}
    (ha : Valid (restrictD D I) j a)
    (hb : TwoValid (restrictD D Iᶜ) b) :
    Valid D (j+1) (glue I j a b) := by
  classical
  refine ⟨?_,?_,?_⟩
  · intro x
    by_cases hx : x ∈ I
    · have h := ha.1 ⟨x,hx⟩
      simp only [glue,dif_pos hx]
      omega
    · have h := hb.1 ⟨x,hx⟩
      simp only [glue,dif_neg hx]
      omega
  · intro x y hxy
    by_cases hx : x ∈ I <;> by_cases hy : y ∈ I
    · simpa [glue,hx,hy] using
        ha.2.1 (show (⟨x,hx⟩ : I) < ⟨y,hy⟩ from hxy)
    · have h := (ha.1 ⟨x,hx⟩).2
      simp only [glue,dif_pos hx,dif_neg hy]
      omega
    · exact False.elim (hx (hi (le_of_lt hxy) hy))
    · have h := hb.2.1
        (show (⟨x,hx⟩ : Iᶜ) < ⟨y,hy⟩ from hxy)
      simp only [glue,dif_neg hx,dif_neg hy]
      omega
  · intro x hx
    by_cases h : x ∈ I
    · simpa [glue,h] using ha.2.2 ⟨x,h⟩ hx
    · have hz := hb.2.2 ⟨x,h⟩ hx
      refine ⟨j,?_⟩
      simp [glue,h,hz,Nat.mul_comm]

theorem cut_glue (D I : Set P) (j : ℕ)
    {a : I → ℕ} {b : Iᶜ → ℕ}
    (ha : Valid (restrictD D I) j a) (hj : 1 ≤ j) :
    cut j (glue I j a b) = I := by
  classical
  ext x
  change glue I j a b x < 2*j ↔ x ∈ I
  by_cases hx : x ∈ I
  · have hu := (ha.1 ⟨x,hx⟩).2
    simp only [glue,dif_pos hx]
    constructor
    · intro _; exact hx
    · intro _; omega
  · simp only [glue,dif_neg hx]
    constructor
    · intro h; omega
    · intro h; exact False.elim (hx h)

theorem glue_peel (j : ℕ) (f : P → ℕ) :
    glue (cut j f) j (fun x => f x.val)
      (fun x => f x.val - 2*j) = f := by
  classical
  funext x
  by_cases hx : x ∈ cut j f
  · simp [glue,hx]
  · have h : ¬ f x < 2*j := hx
    simp only [glue,dif_neg hx]
    omega

#print axioms peel_lower
#print axioms peel_upper
#print axioms glue_valid
#print axioms cut_glue
#print axioms glue_peel

end RltLg.Peeling
