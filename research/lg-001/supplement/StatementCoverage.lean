import Recursion

/- LG-006E: supplementary candidates, outside the frozen baseline.
   Requires the baseline modules on LEAN_PATH. Compilation pending. -/
namespace RltLg.StatementCoverage

open Window Correspondence PartitionLists Recursion

def OrdinaryValid (S : Set Window.Box) (n : ℕ) (f : S → ℕ) : Prop :=
  (∀ x, 1 ≤ f x ∧ f x ≤ n) ∧
  (∀ x y, Before x.val y.val → f x < f y)

def OrdinaryAssignments (S : Set Window.Box) (n : ℕ) :=
  {f : S → ℕ // OrdinaryValid S n f}

noncomputable def ordinaryEmbedding (S : Set Window.Box) (n : ℕ) :
    OrdinaryAssignments S n ↪ (S → Fin (n+1)) where
  toFun f x := ⟨f.val x, by have h := (f.property.1 x).2; omega⟩
  inj' := by
    intro f g h
    apply Subtype.ext
    funext x
    exact congrArg (fun p => (p x).val) h

noncomputable instance ordinaryFinite (S : Set Window.Box) [Finite S] (n : ℕ) :
    Finite (OrdinaryAssignments S n) :=
  Finite.of_injective (ordinaryEmbedding S n) (ordinaryEmbedding S n).injective

noncomputable def OmegaStrict (k : List ℕ) (n : ℕ) : ℕ :=
  Nat.card (OrdinaryAssignments (Diagram k) n)

theorem ordinary_rank_witness (k : List ℕ) (n : ℕ) (hn : height k ≤ n) :
    OrdinaryValid (Diagram k) n (fun x => rank x.val) := by
  constructor
  · intro x
    have h := rank_le_height k x.property
    change 1 ≤ rank x.val ∧ rank x.val ≤ n
    constructor
    · unfold rank; omega
    · omega
  · intro x y h
    exact rank_strict h

theorem ordinary_chain_bound (S : Set Window.Box) (n r : ℕ)
    (c : Fin r → S)
    (hc : ∀ i j, i.val < j.val → Before (c i).val (c j).val)
    {f : S → ℕ} (hf : OrdinaryValid S n f) :
    ∀ t (ht : t < r), t+1 ≤ f (c ⟨t,ht⟩) := by
  intro t
  induction t with
  | zero =>
    intro ht
    exact (hf.1 (c ⟨0,ht⟩)).1
  | succ t ih =>
    intro ht
    have hprev : t < r := by omega
    have h1 := ih hprev
    have h2 := hf.2 (c ⟨t,hprev⟩) (c ⟨t+1,ht⟩)
      (hc ⟨t,hprev⟩ ⟨t+1,ht⟩ (by simp))
    omega

theorem ordinary_exists_iff (k : List ℕ) (hk : StrictPartition k)
    (hne : 0 < k.length) (n : ℕ) :
    (∃ f : Diagram k → ℕ, OrdinaryValid (Diagram k) n f) ↔ height k ≤ n := by
  constructor
  · rintro ⟨f,hf⟩
    obtain ⟨x,hx,hr⟩ := height_attained k hk hne
    have hp : 0 < height k := by
      rw [← hr]
      unfold rank
      omega
    obtain ⟨c,h0,hc⟩ := height_staircase k hk hne
    have ht : height k-1 < height k := by omega
    have hlo := ordinary_chain_bound (Diagram k) n (height k) c hc hf _ ht
    have hhi := (hf.1 (c ⟨height k-1,ht⟩)).2
    omega
  · intro h
    exact ⟨_,ordinary_rank_witness k n h⟩

theorem ordinary_pos_iff (k : List ℕ) (hk : StrictPartition k)
    (hne : 0 < k.length) (n : ℕ) :
    0 < OmegaStrict k n ↔ height k ≤ n := by
  unfold OmegaStrict
  rw [Nat.card_pos_iff]
  constructor
  · rintro ⟨⟨f,hf⟩⟩
    exact (ordinary_exists_iff k hk hne n).mp ⟨f,hf⟩
  · intro h
    obtain ⟨f,hf⟩ := (ordinary_exists_iff k hk hne n).mpr h
    exact ⟨⟨⟨f,hf⟩⟩, inferInstance⟩

theorem ordinary_mono (k : List ℕ) {n m : ℕ} (hnm : n ≤ m) :
    OmegaStrict k n ≤ OmegaStrict k m := by
  let e : OrdinaryAssignments (Diagram k) n ↪ OrdinaryAssignments (Diagram k) m :=
    { toFun := fun f => ⟨f.val,⟨fun x => ⟨(f.property.1 x).1,
          le_trans (f.property.1 x).2 hnm⟩,f.property.2⟩⟩
      inj' := by
        intro f g h
        apply Subtype.ext
        exact congrArg (fun a : OrdinaryAssignments (Diagram k) m => a.val) h }
  unfold OmegaStrict
  exact Nat.card_le_card_of_injective e e.injective

theorem ordinary_empty (n : ℕ) : OmegaStrict [] n = 1 := by
  letI : IsEmpty (Diagram []) := ⟨fun x => by
    obtain ⟨i,hi,ht,hb⟩ := x.property
    exact Fin.elim0 i⟩
  letI : Unique (OrdinaryAssignments (Diagram []) n) :=
    { default := ⟨fun x => isEmptyElim x,
        ⟨fun x => isEmptyElim x,fun x => isEmptyElim x⟩⟩
      uniq := by
        intro f
        apply Subtype.ext
        funext x
        exact isEmptyElim x }
  unfold OmegaStrict
  exact Nat.card_unique

/-- A09: upper closure relative to the ambient shifted diagram. -/
def UpperIn (S T : Set Window.Box) : Prop :=
  ∀ ⦃x y⦄, x ∈ T → y ∈ S → x.1 ≤ y.1 → x.2 ≤ y.2 → y ∈ T

theorem diagonal_predecessor (k : List ℕ) (hk : StrictPartition k)
    (T : Set Window.Box) (hsub : T ⊆ Diagram k)
    (hu : UpperIn (Diagram k) T) (c : ℕ) (hc : (c,c) ∈ T) :
    (∃ x ∈ T, Before x (c,c)) ↔ 0 < c ∧ (c-1,c) ∈ T := by
  constructor
  · rintro ⟨⟨a,b⟩,hx,ha,hb,hne⟩
    have htri : a ≤ b := by
      obtain ⟨i,hi,ht,he⟩ := hsub hx
      exact ht
    have hac : a < c := by
      by_contra h
      have he1 : a = c := by omega
      have he2 : b = c := by omega
      exact hne (by simp [he1,he2])
    have hpos : 0 < c := by omega
    have hp : (c-1,c) ∈ Diagram k :=
      diagram_downward k hk (hsub hc) (by simp) (by simp) (by simp)
    exact ⟨hpos,hu hx hp (by simp; omega) hb⟩
  · rintro ⟨hp,hm⟩
    refine ⟨(c-1,c),hm,?_,?_,?_⟩
    · simp
    · simp
    · intro he
      have h := congrArg Prod.fst he
      simp only at h
      omega

/-- A10: the coefficient of an empty region is exactly one. -/
theorem V_empty_type {P : Type*} [PartialOrder P] [IsEmpty P] (D : Set P) :
    RltLg.V D = 1 := by
  letI : Unique (RltLg.Assignments D) :=
    { default := ⟨fun x => isEmptyElim x,
        ⟨fun x => isEmptyElim x,
         fun {x} => isEmptyElim x,
         fun x => isEmptyElim x⟩⟩
      uniq := by
        intro f
        apply Subtype.ext
        funext x
        exact isEmptyElim x }
  unfold RltLg.V
  exact Nat.card_unique

theorem V_self_skew (k : List ℕ) : RltLg.V (diagonal (skew k k)) = 1 := by
  letI : IsEmpty (skew k k) := ⟨fun x => x.property.2 x.property.1⟩
  exact V_empty_type _

def fullPartition (k : List ℕ) (hk : StrictPartition k) : Subpartitions k :=
  ⟨k,hk,fun _ h => h⟩

/-- Separate the full partition term from the inclusive recursion.
    Erasing fullPartition from univ expresses precisely the proper sum. -/
theorem lemma_4_2_separated (k : List ℕ) (hk : StrictPartition k)
    [Fintype (Peeling.Ideals (Diagram k))]
    [Fintype (Subpartitions k)] [DecidableEq (Subpartitions k)]
    (j : ℕ) (hj : 1 ≤ j) :
    N k (j+1) = N k j +
      ∑ q ∈ (Finset.univ : Finset (Subpartitions k)).erase (fullPartition k hk),
        RltLg.V (diagonal (skew k q.val)) * N q.val j := by
  classical
  let F : Subpartitions k → ℕ :=
    fun q => N q.val j * RltLg.V (diagonal (skew k q.val))
  have hsum := Finset.sum_erase_add
    (s := (Finset.univ : Finset (Subpartitions k))) (f := F)
    (Finset.mem_univ (fullPartition k hk))
  have hfull : F (fullPartition k hk) = N k j := by
    simp [F,fullPartition,V_self_skew]
  have hrec := lemma_4_2 k hk j hj
  change N k (j+1) = ∑ q, F q at hrec
  rw [hrec,← hsum,hfull,Nat.add_comm]
  congr 1
  apply Finset.sum_congr rfl
  intro q hq
  exact Nat.mul_comm _ _

#print axioms ordinary_pos_iff
#print axioms ordinary_mono
#print axioms ordinary_empty
#print axioms diagonal_predecessor
#print axioms V_self_skew
#print axioms lemma_4_2_separated

end RltLg.StatementCoverage
