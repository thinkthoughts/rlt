import Mathlib

/- LG-005C: row-length representation of triangular lower ideals.
   Candidate source. No compilation or integration acceptance claimed.
   Padded rows use zero for absent rows; positive rows strictly decrease.
-/
namespace RltLg.IdealRows

abbrev Box := ℕ × ℕ

def Triangle (S : Set Box) : Prop :=
  ∀ x ∈ S, x.1 ≤ x.2

def Downward (S : Set Box) : Prop :=
  ∀ {x y : Box}, y ∈ S → x.1 ≤ y.1 → x.2 ≤ y.2 →
    x.1 ≤ x.2 → x ∈ S

def Rows (l : ℕ → ℕ) : Set Box :=
  {x | x.1 ≤ x.2 ∧ x.2 < x.1 + l x.1}

def StrictRows (l : ℕ → ℕ) : Prop :=
  ∀ a b : ℕ, a < b → 0 < l b → b + l b ≤ a + l a

theorem rows_triangle (l : ℕ → ℕ) : Triangle (Rows l) := by
  intro x hx
  exact hx.1

theorem rows_downward (l : ℕ → ℕ) (hl : StrictRows l) :
    Downward (Rows l) := by
  intro x y hy ha hb ht
  refine ⟨ht,?_⟩
  have hp : 0 < l y.1 := by
    have h1 := hy.1
    have h2 := hy.2
    omega
  have he : y.1 + l y.1 ≤ x.1 + l x.1 := by
    rcases lt_or_eq_of_le ha with h | h
    · exact hl x.1 y.1 h hp
    · rw [h]
  have h2 := hy.2
  omega

/-- Extract row endpoints from a bounded triangular set. -/
noncomputable def rowLength (S : Set Box) (B a : ℕ) : ℕ := by
  classical
  exact ((Finset.range B).filter (fun b => (a,b) ∈ S)).sup
    (fun b => b+1-a)

theorem rowLength_le_of_bound (S : Set Box) (B a n : ℕ)
    (h : ∀ b, b < B → (a,b) ∈ S → b+1-a ≤ n) :
    rowLength S B a ≤ n := by
  classical
  unfold rowLength
  apply Finset.sup_le
  intro b hb
  exact h b (Finset.mem_range.mp (Finset.mem_filter.mp hb).1)
    (Finset.mem_filter.mp hb).2

theorem member_le_rowLength (S : Set Box) (B a b : ℕ)
    (hb : b < B) (hs : (a,b) ∈ S) :
    b+1-a ≤ rowLength S B a := by
  classical
  unfold rowLength
  exact Finset.le_sup (f := fun b : ℕ => b+1-a)
    (Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hb,hs⟩)

theorem positive_row_endpoint (S : Set Box) (B a : ℕ)
    (hp : 0 < rowLength S B a) :
    ∃ b < B, (a,b) ∈ S ∧ rowLength S B a = b+1-a := by
  classical
  let T := (Finset.range B).filter (fun b => (a,b) ∈ S)
  have hne : T.Nonempty := by
    by_contra h
    have he : T = ∅ := Finset.not_nonempty_iff_eq_empty.mp h
    change 0 < T.sup (fun b => b+1-a) at hp
    simp [he] at hp
  obtain ⟨b,hb,hm⟩ := Finset.exists_max_image T (fun b => b+1-a) hne
  have hm' : rowLength S B a ≤ b+1-a := by
    apply rowLength_le_of_bound
    intro c hc hs
    exact hm c (Finset.mem_filter.mpr ⟨Finset.mem_range.mpr hc,hs⟩)
  have hb' := Finset.mem_filter.mp hb
  exact ⟨b,Finset.mem_range.mp hb'.1,hb'.2,
    le_antisymm hm' (member_le_rowLength S B a b
      (Finset.mem_range.mp hb'.1) hb'.2)⟩

/-- Reconstruction of a triangular lower ideal from its padded row lengths. -/
theorem rows_reconstruct (S : Set Box) (B : ℕ)
    (ht : Triangle S) (hd : Downward S)
    (hb : ∀ x ∈ S, x.2 < B) :
    Rows (rowLength S B) = S := by
  ext x
  rcases x with ⟨a,b⟩
  constructor
  · intro hx
    change a ≤ b ∧ b < a + rowLength S B a at hx
    have hp : 0 < rowLength S B a := by omega
    obtain ⟨c,hc,hs,he⟩ := positive_row_endpoint S B a hp
    have hat : a ≤ c := ht (a,c) hs
    exact hd hs (by simp) (by simp; omega) hx.1
  · intro hx
    have ht' : a ≤ b := ht (a,b) hx
    have hr := member_le_rowLength S B a b (hb (a,b) hx) hx
    change a ≤ b ∧ b < a + rowLength S B a
    exact ⟨ht',by omega⟩

theorem extracted_strict (S : Set Box) (B : ℕ)
    (ht : Triangle S) (hd : Downward S) :
    StrictRows (rowLength S B) := by
  intro a b hab hp
  obtain ⟨c,hc,hs,he⟩ := positive_row_endpoint S B b hp
  have hbc : b ≤ c := ht (b,c) hs
  have hmem : (a,c) ∈ S := hd hs (by simp; omega)
    (by simp) (by simp; omega)
  have hr := member_le_rowLength S B a c hc hmem
  omega

/-- Uniqueness: two padded row sequences giving the same set agree. -/
theorem rows_injective : Function.Injective Rows := by
  intro l m he
  funext a
  apply le_antisymm
  · by_contra hn
    have hl : 0 < l a := by omega
    have hx : (a,a+l a-1) ∈ Rows l := by
      change a ≤ a+l a-1 ∧ a+l a-1 < a+l a
      omega
    rw [he] at hx
    change a ≤ a+l a-1 ∧ a+l a-1 < a+m a at hx
    omega
  · by_contra hn
    have hm : 0 < m a := by omega
    have hx : (a,a+m a-1) ∈ Rows m := by
      change a ≤ a+m a-1 ∧ a+m a-1 < a+m a
      omega
    rw [← he] at hx
    change a ≤ a+m a-1 ∧ a+m a-1 < a+l a at hx
    omega

theorem rowLength_mono {S T : Set Box} (B a : ℕ)
    (h : S ⊆ T) : rowLength S B a ≤ rowLength T B a := by
  apply rowLength_le_of_bound
  intro b hb hs
  exact member_le_rowLength T B a b hb (h hs)

/-- Finite support: no positive row can begin beyond the column bound. -/
theorem rowLength_zero_of_ge (S : Set Box) (B a : ℕ)
    (ht : Triangle S) (ha : B ≤ a) :
    rowLength S B a = 0 := by
  apply Nat.eq_zero_of_le_zero
  apply rowLength_le_of_bound
  intro b hb hs
  have h := ht (a,b) hs
  omega

#print axioms rows_reconstruct
#print axioms extracted_strict
#print axioms rows_injective
#print axioms rowLength_mono

end RltLg.IdealRows
