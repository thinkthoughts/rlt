import Correspondence

/- LG-005E: candidate finite-list correspondence.
   Compilation and final transport of the summands remain pending. -/
namespace RltLg.PartitionLists

open Window IdealRows Correspondence

/-- Number of positive rows in a bounded padded sequence. -/
noncomputable def supportLength (l : ℕ → ℕ) (B : ℕ) : ℕ := by
  classical
  exact ((Finset.range B).filter (fun a => 0 < l a)).sup (fun a => a+1)

theorem positive_iff_lt_support (l : ℕ → ℕ) (B : ℕ)
    (hs : StrictRows l) (hz : ∀ a, B ≤ a → l a = 0) (a : ℕ) :
    0 < l a ↔ a < supportLength l B := by
  classical
  constructor
  · intro hp
    have ha : a < B := by
      by_contra h
      have hzero := hz a (by omega)
      omega
    have hm : a+1 ≤ supportLength l B := by
      unfold supportLength
      exact Finset.le_sup (f := fun t : ℕ => t+1)
        (Finset.mem_filter.mpr ⟨Finset.mem_range.mpr ha,hp⟩)
    omega
  · intro ha
    by_contra hn
    have hb : supportLength l B ≤ a := by
      unfold supportLength
      apply Finset.sup_le
      intro b hb
      have hp := (Finset.mem_filter.mp hb).2
      by_contra h
      have hab : a ≤ b := by omega
      rcases lt_or_eq_of_le hab with hab' | he
      · have hh := hs a b hab' hp
        omega
      · subst b
        omega
    omega

noncomputable def toList (l : ℕ → ℕ) (B : ℕ) : List ℕ :=
  List.ofFn (fun i : Fin (supportLength l B) => l i.val)

private theorem toList_get (l : ℕ → ℕ) (B : ℕ)
    (i : Fin (toList l B).length) :
    (toList l B).get i = l i.val := by
  change (toList l B)[i.val] = l i.val
  simp [toList]

theorem toList_strict (l : ℕ → ℕ) (B : ℕ)
    (hs : StrictRows l) (hz : ∀ a, B ≤ a → l a = 0) :
    StrictPartition (toList l B) := by
  constructor
  · intro i
    have hi : i.val < supportLength l B := by
      simpa [toList] using i.isLt
    have hp := (positive_iff_lt_support l B hs hz i.val).2 hi
    rw [toList_get]
    exact hp
  · intro i j hij
    have hj : j.val < supportLength l B := by
      simpa [toList] using j.isLt
    have hp := (positive_iff_lt_support l B hs hz j.val).2 hj
    have h := hs i.val j.val hij hp
    have hlt : l j.val < l i.val := by omega
    rw [toList_get, toList_get]
    exact hlt

theorem toList_diagram (l : ℕ → ℕ) (B : ℕ)
    (hs : StrictRows l) (hz : ∀ a, B ≤ a → l a = 0) :
    Diagram (toList l B) = Rows l := by
  ext x
  constructor
  · rintro ⟨i,hi,ht,hb⟩
    have hg : (toList l B).get i = l i.val := toList_get l B i
    change x.1 ≤ x.2 ∧ x.2 < x.1+l x.1
    rw [hg,← hi] at hb
    exact ⟨ht,hb⟩
  · intro hx
    change x.1 ≤ x.2 ∧ x.2 < x.1+l x.1 at hx
    have hp : 0 < l x.1 := by omega
    have hi := (positive_iff_lt_support l B hs hz x.1).1 hp
    let i : Fin (toList l B).length := ⟨x.1,by simpa [toList] using hi⟩
    refine ⟨i,rfl,hx.1,?_⟩
    rw [toList_get]
    exact hx.2

/-- Strict partitions are uniquely determined by their diagrams. -/
theorem diagram_injective_strict (k q : List ℕ)
    (hk : StrictPartition k) (hq : StrictPartition q)
    (he : Diagram k = Diagram q) : k = q := by
  have len_le : ∀ (u v : List ℕ), StrictPartition u →
      Diagram u = Diagram v → u.length ≤ v.length := by
    intro u v hu huv
    by_contra hn
    let i : Fin u.length := ⟨v.length,by omega⟩
    have hp := hu.1 i
    have hx : (v.length,v.length) ∈ Diagram u :=
      ⟨i,rfl,le_rfl,by omega⟩
    rw [huv] at hx
    obtain ⟨t,ht,_,_⟩ := hx
    have hlt := t.isLt
    simp only at ht
    omega
  have hl := le_antisymm (len_le k q hk he) (len_le q k hq he.symm)
  apply List.ext_get hl
  intro n hn hm
  have hp := hk.1 ⟨n,hn⟩
  have hq' := hq.1 ⟨n,hm⟩
  apply le_antisymm
  · have hx : (n,n+k.get ⟨n,hn⟩-1) ∈ Diagram k :=
      ⟨⟨n,hn⟩,rfl,by omega,by omega⟩
    rw [he] at hx
    obtain ⟨i,hi,_,hb⟩ := hx
    have hi' : i = ⟨n,hm⟩ := Fin.ext hi.symm
    subst i
    omega
  · have hx : (n,n+q.get ⟨n,hm⟩-1) ∈ Diagram q :=
      ⟨⟨n,hm⟩,rfl,by omega,by omega⟩
    rw [← he] at hx
    obtain ⟨i,hi,_,hb⟩ := hx
    have hi' : i = ⟨n,hn⟩ := Fin.ext hi.symm
    subst i
    omega

def Subpartitions (k : List ℕ) :=
  {q : List ℕ // StrictPartition q ∧ Diagram q ⊆ Diagram k}

noncomputable def idealToPartition (k : List ℕ) (hk : StrictPartition k)
    (I : Peeling.Ideals (Diagram k)) : Subpartitions k := by
  let S := idealImage (Diagram k) I.val
  let l := rowLength S (height k)
  have h := ideal_rows k hk I
  have hs : StrictRows l := h.2.1
  have hz : ∀ a, height k ≤ a → l a = 0 := h.2.2
  refine ⟨toList l (height k),toList_strict l _ hs hz,?_⟩
  rw [toList_diagram l _ hs hz,h.1]
  exact idealImage_subset _ _

def partitionToIdeal (k : List ℕ) (q : Subpartitions k) :
    Peeling.Ideals (Diagram k) :=
  ⟨{x | x.val ∈ Diagram q.val}, by
    intro x y hxy hy
    have ht : x.val.1 ≤ x.val.2 := by
      obtain ⟨i,hi,ht,hb⟩ := x.property
      exact ht
    exact diagram_downward q.val q.property.1 hy hxy.1 hxy.2 ht⟩

theorem partition_image (k : List ℕ) (q : Subpartitions k) :
    idealImage (Diagram k) (partitionToIdeal k q).val = Diagram q.val := by
  ext x
  constructor
  · rintro ⟨y,hy,rfl⟩
    exact hy
  · intro hx
    exact ⟨⟨x,q.property.2 hx⟩,hx,rfl⟩

theorem idealToPartition_diagram (k : List ℕ) (hk : StrictPartition k)
    (I : Peeling.Ideals (Diagram k)) :
    Diagram (idealToPartition k hk I).val = idealImage (Diagram k) I.val := by
  have h := ideal_rows k hk I
  unfold idealToPartition
  exact (toList_diagram _ _ h.2.1 h.2.2).trans h.1

noncomputable def idealPartitionEquiv (k : List ℕ) (hk : StrictPartition k) :
    Peeling.Ideals (Diagram k) ≃ Subpartitions k where
  toFun := idealToPartition k hk
  invFun := partitionToIdeal k
  left_inv := by
    intro I
    apply Subtype.ext
    ext x
    change x.val ∈ Diagram (idealToPartition k hk I).val ↔ x ∈ I.val
    rw [idealToPartition_diagram]
    constructor
    · rintro ⟨y,hy,he⟩
      have hxy : y = x := Subtype.ext he
      simpa [hxy] using hy
    · intro hx
      exact ⟨x,hx,rfl⟩
  right_inv := by
    intro q
    apply Subtype.ext
    apply diagram_injective_strict _ _ (idealToPartition k hk (partitionToIdeal k q)).property.1 q.property.1
    rw [idealToPartition_diagram,partition_image]

#print axioms idealPartitionEquiv

end RltLg.PartitionLists
