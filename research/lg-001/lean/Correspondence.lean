import TwoValue
import ShiftedWindow
import Peeling
import IdealRows

/- LG-005D: integration candidates. Compile with the four sibling modules
   on LEAN_PATH. The order-ideal sum is not yet reindexed by partition lists. -/
namespace RltLg.Correspondence

def diagonal (S : Set Window.Box) : Set S :=
  {x | x.val.1 = x.val.2}

/-- The strict product order is precisely the coordinatewise order
    with unequal endpoints. -/
theorem before_iff_lt (x y : Window.Box) :
    Window.Before x y ↔ x < y := by
  constructor
  · rintro ⟨ha,hb,hn⟩
    apply lt_of_le_of_ne
    · exact ⟨ha,hb⟩
    · exact hn
  · intro h
    exact ⟨(le_of_lt h).1,(le_of_lt h).2,ne_of_lt h⟩

theorem window_valid_iff (S : Set Window.Box) (j : ℕ) (f : S → ℕ) :
    Window.Valid S j f ↔ Peeling.Valid (diagonal S) j f := by
  constructor
  · rintro ⟨hb,hm,hd⟩
    refine ⟨hb,?_,hd⟩
    intro x y h
    exact hm x y ((before_iff_lt x.val y.val).2 h)
  · rintro ⟨hb,hm,hd⟩
    refine ⟨hb,?_,hd⟩
    intro x y h
    exact hm ((before_iff_lt x.val y.val).1 h)

def windowEquiv (S : Set Window.Box) (j : ℕ) :
    Window.Assignments S j ≃ Peeling.Assignments (diagonal S) j where
  toFun f := ⟨f.val,(window_valid_iff S j f.val).1 f.property⟩
  invFun f := ⟨f.val,(window_valid_iff S j f.val).2 f.property⟩
  left_inv f := Subtype.ext rfl
  right_inv f := Subtype.ext rfl

def twoEquiv {P : Type*} [PartialOrder P] (D : Set P) :
    Peeling.TwoAssignments D ≃ RltLg.Assignments D where
  toFun f := ⟨f.val,f.property⟩
  invFun f := ⟨f.val,f.property⟩
  left_inv f := Subtype.ext rfl
  right_inv f := Subtype.ext rfl

theorem N_correspondence (k : List ℕ) (j : ℕ) :
    Window.N k j =
      Nat.card (Peeling.Assignments (diagonal (Window.Diagram k)) j) :=
  Nat.card_congr (windowEquiv (Window.Diagram k) j)

theorem V_correspondence {P : Type*} [PartialOrder P] (D : Set P) :
    Nat.card (Peeling.TwoAssignments D) = RltLg.V D :=
  Nat.card_congr (twoEquiv D)

/-- Lift an ideal of the diagram subtype to ambient coordinates. -/
def idealImage (S : Set Window.Box) (I : Set S) : Set Window.Box :=
  Subtype.val '' I

theorem idealImage_subset (S : Set Window.Box) (I : Set S) :
    idealImage S I ⊆ S := by
  rintro x ⟨y,hy,rfl⟩
  exact y.property

theorem idealImage_downward (k : List ℕ) (hk : Window.StrictPartition k)
    (I : Peeling.Ideals (Window.Diagram k)) :
    IdealRows.Downward (idealImage (Window.Diagram k) I.val) := by
  intro x y hy ha hb ht
  obtain ⟨z,hz,he⟩ := hy
  have hy' : y ∈ Window.Diagram k := by rw [← he]; exact z.property
  have hx := Window.diagram_downward k hk hy' ha hb ht
  have hle : (⟨x,hx⟩ : Window.Diagram k) ≤ z := by
    change x ≤ z.val
    rw [he]
    exact ⟨ha,hb⟩
  exact ⟨⟨x,hx⟩,I.property hle hz,rfl⟩

theorem idealImage_triangle (k : List ℕ)
    (I : Peeling.Ideals (Window.Diagram k)) :
    IdealRows.Triangle (idealImage (Window.Diagram k) I.val) := by
  intro x hx
  have hd := idealImage_subset (Window.Diagram k) I.val hx
  obtain ⟨i,hi,ht,hb⟩ := hd
  exact ht

theorem idealImage_bound (k : List ℕ)
    (I : Peeling.Ideals (Window.Diagram k)) :
    ∀ x ∈ idealImage (Window.Diagram k) I.val, x.2 < Window.height k := by
  intro x hx
  have h := Window.rank_le_height k
    (idealImage_subset (Window.Diagram k) I.val hx)
  unfold Window.rank at h
  omega

theorem ideal_rows (k : List ℕ) (hk : Window.StrictPartition k)
    (I : Peeling.Ideals (Window.Diagram k)) :
    let S := idealImage (Window.Diagram k) I.val
    let l := IdealRows.rowLength S (Window.height k)
    IdealRows.Rows l = S ∧ IdealRows.StrictRows l ∧
      (∀ a, Window.height k ≤ a → l a = 0) := by
  dsimp
  have ht := idealImage_triangle k I
  have hd : IdealRows.Downward (idealImage (Window.Diagram k) I.val) :=
    idealImage_downward k hk I
  exact ⟨IdealRows.rows_reconstruct _ _ ht hd (idealImage_bound k I),
    IdealRows.extracted_strict _ _ ht hd,
    fun a ha => IdealRows.rowLength_zero_of_ge _ _ _ ht ha⟩

/-- Diagram specialization, retaining the exact lower-ideal index.
    The lower counts are restricted-map counts, not yet list-indexed N. -/
theorem diagram_peeling (k : List ℕ)
    [Fintype (Peeling.Ideals (Window.Diagram k))]
    (j : ℕ) (hj : 1 ≤ j) :
    Window.N k (j+1) =
      ∑ I : Peeling.Ideals (Window.Diagram k),
        Nat.card (Peeling.Assignments
          (Peeling.restrictD (diagonal (Window.Diagram k)) I.val) j) *
        RltLg.V (Peeling.restrictD (diagonal (Window.Diagram k)) I.valᶜ) := by
  rw [N_correspondence]
  rw [Peeling.peeling_count _ j hj]
  apply Finset.sum_congr rfl
  intro I hI
  rw [V_correspondence]

#print axioms windowEquiv
#print axioms twoEquiv
#print axioms ideal_rows
#print axioms diagram_peeling

end RltLg.Correspondence
