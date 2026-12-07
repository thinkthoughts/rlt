import PartitionLists

/- LG-005F: exact list-indexed recursion candidate.
   All imported proofs and this module await compilation. -/
namespace RltLg.Recursion

open Window Correspondence PartitionLists

def skew (k q : List ℕ) : Set Window.Box :=
  Diagram k \ Diagram q

/-- Lower restricted coordinates identify with the subpartition diagram. -/
def lowerOrderEquiv (k : List ℕ) (q : Subpartitions k) :
    (partitionToIdeal k q).val ≃o Diagram q.val where
  toFun x := ⟨x.val.val,x.property⟩
  invFun x := ⟨⟨x.val,q.property.2 x.property⟩,x.property⟩
  left_inv x := Subtype.ext (Subtype.ext rfl)
  right_inv x := Subtype.ext rfl
  map_rel_iff' := Iff.rfl

/-- Upper restricted coordinates identify with the ambient skew diagram. -/
def upperOrderEquiv (k : List ℕ) (q : Subpartitions k) :
    ↥((partitionToIdeal k q).valᶜ : Set (Diagram k)) ≃o skew k q.val where
  toFun x := ⟨x.val.val,x.val.property,x.property⟩
  invFun x := ⟨⟨x.val,x.property.1⟩,x.property.2⟩
  left_inv x := Subtype.ext (Subtype.ext rfl)
  right_inv x := Subtype.ext rfl
  map_rel_iff' := Iff.rfl

/-- Transport parity-constrained functions along an order equivalence
    preserving the distinguished subset in both directions. -/
def validOrderEquiv {P Q : Type*} [PartialOrder P] [PartialOrder Q]
    (e : P ≃o Q) (D : Set P) (E : Set Q)
    (hD : ∀ x, x ∈ D ↔ e x ∈ E) (j : ℕ) :
    Peeling.Assignments D j ≃ Peeling.Assignments E j where
  toFun f := ⟨fun y => f.val (e.symm y), by
    refine ⟨fun y => f.property.1 (e.symm y), ?_, ?_⟩
    · intro x y h
      exact f.property.2.1 (e.symm.strictMono h)
    · intro y hy
      apply f.property.2.2
      apply (hD (e.symm y)).2
      simpa using hy⟩
  invFun f := ⟨fun x => f.val (e x), by
    refine ⟨fun x => f.property.1 (e x), ?_, ?_⟩
    · intro x y h
      exact f.property.2.1 (e.strictMono h)
    · intro x hx
      exact f.property.2.2 (e x) ((hD x).1 hx)⟩
  left_inv f := by
    apply Subtype.ext
    funext x
    simp
  right_inv f := by
    apply Subtype.ext
    funext x
    simp

/-- The same transport for the two-letter coefficients. -/
def twoOrderEquiv {P Q : Type*} [PartialOrder P] [PartialOrder Q]
    (e : P ≃o Q) (D : Set P) (E : Set Q)
    (hD : ∀ x, x ∈ D ↔ e x ∈ E) :
    RltLg.Assignments D ≃ RltLg.Assignments E where
  toFun f := ⟨fun y => f.val (e.symm y), by
    refine ⟨fun y => f.property.1 (e.symm y), ?_, ?_⟩
    · intro x y h
      exact f.property.2.1 (e.symm.strictMono h)
    · intro y hy
      apply f.property.2.2
      apply (hD (e.symm y)).2
      simpa using hy⟩
  invFun f := ⟨fun x => f.val (e x), by
    refine ⟨fun x => f.property.1 (e x), ?_, ?_⟩
    · intro x y h
      exact f.property.2.1 (e.strictMono h)
    · intro x hx
      exact f.property.2.2 (e x) ((hD x).1 hx)⟩
  left_inv f := by
    apply Subtype.ext
    funext x
    simp
  right_inv f := by
    apply Subtype.ext
    funext x
    simp

theorem lower_count (k : List ℕ) (q : Subpartitions k) (j : ℕ) :
    Nat.card (Peeling.Assignments
      (Peeling.restrictD (diagonal (Diagram k)) (partitionToIdeal k q).val) j)
      = N q.val j := by
  rw [N_correspondence]
  exact Nat.card_congr (validOrderEquiv (lowerOrderEquiv k q)
    (Peeling.restrictD (diagonal (Diagram k)) (partitionToIdeal k q).val)
    (diagonal (Diagram q.val)) (fun _ => Iff.rfl) j)

theorem upper_count (k : List ℕ) (q : Subpartitions k) :
    RltLg.V (Peeling.restrictD (diagonal (Diagram k))
      (partitionToIdeal k q).valᶜ) =
    RltLg.V (diagonal (skew k q.val)) := by
  unfold RltLg.V
  exact Nat.card_congr (twoOrderEquiv (upperOrderEquiv k q)
    (Peeling.restrictD (diagonal (Diagram k)) (partitionToIdeal k q).valᶜ)
    (diagonal (skew k q.val)) (fun _ => Iff.rfl))

noncomputable instance subpartitionsFinite (k : List ℕ) :
    Finite (Subpartitions k) :=
  Finite.of_injective (partitionToIdeal k) (by
    intro p q h
    apply Subtype.ext
    apply diagram_injective_strict _ _ p.property.1 q.property.1
    rw [← partition_image k p, ← partition_image k q, h])

/-- Lemma 4.2, including the full partition as a summand.
    This is the paper's recurrence in its equivalent inclusive-sum form. -/
theorem lemma_4_2 (k : List ℕ) (hk : StrictPartition k)
    [Fintype (Peeling.Ideals (Diagram k))]
    [Fintype (Subpartitions k)] (j : ℕ) (hj : 1 ≤ j) :
    N k (j+1) =
      ∑ q : Subpartitions k,
        N q.val j * RltLg.V (diagonal (skew k q.val)) := by
  classical
  rw [diagram_peeling k j hj]
  let e := idealPartitionEquiv k hk
  apply Fintype.sum_equiv e
  intro I
  have he : partitionToIdeal k (e I) = I := e.left_inv I
  calc
    _ = Nat.card (Peeling.Assignments
          (Peeling.restrictD (diagonal (Diagram k)) (partitionToIdeal k (e I)).val) j) *
        RltLg.V (Peeling.restrictD (diagonal (Diagram k)) (partitionToIdeal k (e I)).valᶜ) := by rw [he]
    _ = _ := by rw [lower_count, upper_count]

#print axioms lower_count
#print axioms upper_count
#print axioms lemma_4_2

end RltLg.Recursion
