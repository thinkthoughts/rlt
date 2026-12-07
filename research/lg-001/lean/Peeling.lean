import Mathlib

/- RLT-LG-005A: generic peeling, candidate source, compilation pending.
   Generic finite sum candidate included; strict-partition indexing remains pending. -/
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
    change 1 ≤ f x.val ∧ f x.val ≤ 2*j-1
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
    change f x.val - 2*j < 2
    omega
  · intro x y h
    have hx : ¬ f x.val < 2*j := x.property
    have hy : ¬ f y.val < 2*j := y.property
    have hh := hf.2.1 h
    change f x.val - 2*j < f y.val - 2*j
    omega
  · intro x hx
    obtain ⟨n,hn⟩ := hf.2.2 x.val hx
    have hl : ¬ f x.val < 2*j := x.property
    have hu := (hf.1 x.val).2
    change f x.val - 2*j = 0
    omega

noncomputable def glue (I : Set P) (j : ℕ)
    (a : I → ℕ) (b : (↥(Iᶜ : Set P)) → ℕ) (x : P) : ℕ := by
  classical
  exact if h : x ∈ I then a ⟨x,h⟩ else 2*j + b ⟨x,h⟩

theorem glue_valid (D I : Set P) (j : ℕ) (hj : 1 ≤ j)
    (hi : Lower I) {a : I → ℕ} {b : (↥(Iᶜ : Set P)) → ℕ}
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
        (show (⟨x,hx⟩ : (↥(Iᶜ : Set P))) < ⟨y,hy⟩ from hxy)
      simp only [glue,dif_neg hx,dif_neg hy]
      omega
  · intro x hx
    by_cases h : x ∈ I
    · simpa [glue,h] using ha.2.2 ⟨x,h⟩ hx
    · have hz := hb.2.2 ⟨x,h⟩ hx
      refine ⟨j,?_⟩
      simp [glue,h,hz,Nat.mul_comm]
      omega

theorem cut_glue (D I : Set P) (j : ℕ)
    {a : I → ℕ} {b : (↥(Iᶜ : Set P)) → ℕ}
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


def Ideals (P : Type*) [PartialOrder P] := {I : Set P // Lower I}

def Assignments (D : Set P) (j : ℕ) := {f : P → ℕ // Valid D j f}
def TwoAssignments (D : Set P) := {f : P → ℕ // TwoValid D f}

def Fibers (D : Set P) (j : ℕ) (I : Ideals P) :=
  Assignments (restrictD D I.val) j ×
    TwoAssignments (restrictD D I.valᶜ)

def splitAssignment (D : Set P) (j : ℕ) (f : Assignments D (j+1)) :
    Σ I : Ideals P, Fibers D j I :=
  ⟨⟨cut j f.val, cut_lower D j f.property⟩,
    ⟨⟨fun x => f.val x.val, peel_lower D j f.property⟩,
     ⟨fun x => f.val x.val - 2*j, peel_upper D j f.property⟩⟩⟩

noncomputable def joinAssignment (D : Set P) (j : ℕ) (hj : 1 ≤ j)
    (z : Σ I : Ideals P, Fibers D j I) : Assignments D (j+1) :=
  ⟨glue z.1.val j z.2.1.val z.2.2.val,
    glue_valid D z.1.val j hj z.1.property z.2.1.property z.2.2.property⟩

theorem join_split (D : Set P) (j : ℕ) (hj : 1 ≤ j)
    (f : Assignments D (j+1)) :
    joinAssignment D j hj (splitAssignment D j f) = f := by
  apply Subtype.ext
  exact glue_peel j f.val

theorem split_join (D : Set P) (j : ℕ) (hj : 1 ≤ j)
    (z : Σ I : Ideals P, Fibers D j I) :
    splitAssignment D j (joinAssignment D j hj z) = z := by
  classical
  obtain ⟨⟨I,hI⟩,a,b⟩ := z
  have hcut : cut j (glue I j a.val b.val) = I :=
    cut_glue D I j a.property hj
  -- Sigma equality requires transporting the two restricted domains.
  have hidx : (splitAssignment D j
      (joinAssignment D j hj ⟨⟨I,hI⟩,a,b⟩)).1 = ⟨I,hI⟩ :=
    Subtype.ext hcut
  apply Sigma.ext hidx
  -- Transport an arbitrary fiber along its index equality first.
  have aux (J : Ideals P) (hJ : J = (⟨I,hI⟩ : Ideals P))
      (c : Fibers D j J)
      (hl : ∀ x : J.val, c.1.val x = glue I j a.val b.val x.val)
      (hu : ∀ x : ↥(J.valᶜ : Set P),
        c.2.val x = glue I j a.val b.val x.val - 2*j) :
      HEq c (a,b) := by
    subst J
    apply heq_of_eq
    apply Prod.ext
    · apply Subtype.ext
      funext x
      rw [hl x]
      simp [glue,x.property]
    · apply Subtype.ext
      funext x
      rw [hu x]
      have hx : x.val ∉ I := x.property
      simp [glue,hx]
  exact aux _ hidx _ (fun _ => rfl) (fun _ => rfl)

noncomputable def peelingEquiv (D : Set P) (j : ℕ) (hj : 1 ≤ j) :
    Assignments D (j+1) ≃ (Σ I : Ideals P, Fibers D j I) where
  toFun := splitAssignment D j
  invFun := joinAssignment D j hj
  left_inv := join_split D j hj
  right_inv := split_join D j hj

noncomputable instance idealsFinite [Finite P] : Finite (Ideals P) :=
  inferInstanceAs (Finite {I : Set P // Lower I})

noncomputable instance assignmentsFinite [Finite P] (D : Set P) (j : ℕ) :
    Finite (Assignments D j) := by
  let e : Assignments D j ↪ (P → Fin (2*j+1)) :=
    { toFun := fun f x => ⟨f.val x, by
        have h := (f.property.1 x).2
        omega⟩
      inj' := by
        intro f g h
        apply Subtype.ext
        funext x
        exact congrArg (fun p => (p x).val) h }
  exact Finite.of_injective e e.injective

noncomputable instance twoAssignmentsFinite [Finite P] (D : Set P) :
    Finite (TwoAssignments D) := by
  let e : TwoAssignments D ↪ (P → Fin 2) :=
    { toFun := fun f x => ⟨f.val x, f.property.1 x⟩
      inj' := by
        intro f g h
        apply Subtype.ext
        funext x
        exact congrArg (fun p => (p x).val) h }
  exact Finite.of_injective e e.injective

/-- Finite counting identity over all lower ideals, including the empty
    and full ideals. The explicit Fintype parameter fixes the sum index. -/
theorem peeling_count [Finite P] [Fintype (Ideals P)]
    (D : Set P) (j : ℕ) (hj : 1 ≤ j) :
    Nat.card (Assignments D (j+1)) =
      ∑ I : Ideals P,
        Nat.card (Assignments (restrictD D I.val) j) *
        Nat.card (TwoAssignments (restrictD D I.valᶜ)) := by
  classical
  letI (I : Ideals P) : Finite (Fibers D j I) := by
    unfold Fibers
    infer_instance
  letI (I : Ideals P) : Fintype (Fibers D j I) := Fintype.ofFinite _
  rw [Nat.card_congr (peelingEquiv D j hj), Nat.card_eq_fintype_card,
    Fintype.card_sigma]
  apply Finset.sum_congr rfl
  intro I hI
  rw [← Nat.card_eq_fintype_card]
  exact Nat.card_prod _ _

#print axioms peelingEquiv
#print axioms peeling_count

end RltLg.Peeling
