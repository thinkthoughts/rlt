import Mathlib

/- RLT-LG-004: Lemma 2.1(a), candidate source.
   The general window theorem uses a staircase certificate; the
   shifted-diagram specialization constructs it explicitly.
   Compilation and axiom acceptance pending.
-/
namespace RltLg.Window

abbrev Box := ℕ × ℕ

def Before (x y : Box) : Prop :=
  x.1 ≤ y.1 ∧ x.2 ≤ y.2 ∧ x ≠ y

def rank (x : Box) : ℕ := x.1 + x.2 + 1

def Diagram (k : List ℕ) : Set Box :=
  {x | ∃ i : Fin k.length, x.1 = i.val ∧
    x.1 ≤ x.2 ∧ x.2 < x.1 + k.get i}

def StrictPartition (k : List ℕ) : Prop :=
  (∀ i : Fin k.length, 0 < k.get i) ∧
  (∀ i j : Fin k.length, i.val < j.val → k.get j < k.get i)

def Valid (S : Set Box) (j : ℕ) (f : S → ℕ) : Prop :=
  (∀ x, 1 ≤ f x ∧ f x ≤ 2*j-1) ∧
  (∀ x y, Before x.val y.val → f x < f y) ∧
  (∀ x, x.val.1 = x.val.2 → Even (f x))

def Assignments (S : Set Box) (j : ℕ) :=
  {f : S → ℕ // Valid S j f}

theorem rank_strict {x y : Box} (h : Before x y) :
    rank x < rank y := by
  rcases x with ⟨a,b⟩
  rcases y with ⟨c,d⟩
  rcases h with ⟨h1,h2,h3⟩
  simp only [rank] at *
  by_contra hn
  have ha : a = c := by omega
  have hb : b = d := by omega
  exact h3 (by simp [ha,hb])

theorem rank_witness (S : Set Box) (r j : ℕ)
    (hr : ∀ x ∈ S, rank x ≤ r)
    (hj : r+2 ≤ 2*j) :
    Valid S j (fun x => rank x.val + 1) := by
  refine ⟨?_, ?_, ?_⟩
  · intro x
    have h := hr x.val x.property
    omega
  · intro x y h
    have h' := rank_strict h
    omega
  · intro x h
    refine ⟨x.val.1+1, ?_⟩
    simp only [rank]
    omega

/-- A chain certificate of length r starting at the diagonal origin.
    Using Fin r avoids a hidden nonemptiness assumption. -/
def Staircase (S : Set Box) (r : ℕ) : Prop :=
  ∃ c : Fin r → S,
    (∀ i, i.val = 0 → (c i).val = (0,0)) ∧
    (∀ i j, i.val < j.val → Before (c i).val (c j).val)

theorem chain_lower_bound (S : Set Box) (r j : ℕ)
    (c : Fin r → S)
    (h0 : ∀ i, i.val = 0 → (c i).val = (0,0))
    (hc : ∀ i l, i.val < l.val → Before (c i).val (c l).val)
    {f : S → ℕ} (hf : Valid S j f) :
    ∀ n (hn : n < r), n+2 ≤ f (c ⟨n,hn⟩) := by
  intro n
  induction n with
  | zero =>
    intro hn
    have hz := h0 ⟨0,hn⟩ rfl
    have he := hf.2.2 (c ⟨0,hn⟩) (by rw [hz])
    obtain ⟨t,ht⟩ := he
    have hp := (hf.1 (c ⟨0,hn⟩)).1
    omega
  | succ n ih =>
    intro hn
    have hn' : n < r := by omega
    have hp := ih hn'
    have hlt := hf.2.1 (c ⟨n,hn'⟩) (c ⟨n+1,hn⟩)
      (hc ⟨n,hn'⟩ ⟨n+1,hn⟩ (by simp))
    omega

theorem necessary_window (S : Set Box) (r j : ℕ)
    (hr : 0 < r) (hs : Staircase S r)
    {f : S → ℕ} (hf : Valid S j f) :
    r+2 ≤ 2*j := by
  obtain ⟨c,h0,hc⟩ := hs
  have hn : r-1 < r := by omega
  have hl := chain_lower_bound S r j c h0 hc hf (r-1) hn
  have hu := (hf.1 (c ⟨r-1,hn⟩)).2
  omega

theorem exists_iff_window (S : Set Box) (r j : ℕ)
    (hr : 0 < r) (hb : ∀ x ∈ S, rank x ≤ r)
    (hs : Staircase S r) :
    (∃ f : S → ℕ, Valid S j f) ↔ (r+1)/2+1 ≤ j := by
  constructor
  · rintro ⟨f,hf⟩
    have h := necessary_window S r j hr hs hf
    omega
  · intro hj
    exact ⟨_, rank_witness S r j hb (by omega)⟩

theorem valid_mono (S : Set Box) {j l : ℕ} (hjl : j ≤ l)
    {f : S → ℕ} (hf : Valid S j f) : Valid S l f := by
  refine ⟨?_, hf.2⟩
  intro x
  have h := hf.1 x
  omega

def assignmentEmbedding (S : Set Box) {j l : ℕ} (hjl : j ≤ l) :
    Assignments S j ↪ Assignments S l where
  toFun f := ⟨f.val, valid_mono S hjl f.property⟩
  inj' := by
    intro f g h
    apply Subtype.ext
    exact congrArg Subtype.val h

#print axioms exists_iff_window
#print axioms assignmentEmbedding


/-- Strict decrease implies that row ends are weakly decreasing. -/
theorem row_end_mono (k : List ℕ) (hk : StrictPartition k)
    (b : Fin k.length) (n : ℕ) (hn : n ≤ b.val) :
    b.val + k.get b ≤ n + k.get ⟨n, by omega⟩ := by
  have aux : ∀ d n : ℕ, (he : n+d = b.val) →
      b.val + k.get b ≤ n + k.get ⟨n, by omega⟩ := by
    intro d
    induction d with
    | zero =>
      intro n he
      have hn : n = b.val := by omega
      subst n
      simp
    | succ d ih =>
      intro n he
      have hlt : n+1 < k.length := by omega
      have h := hk.2 ⟨n, by omega⟩ ⟨n+1,hlt⟩ (by simp)
      have h' := ih (n+1) (by omega)
      omega
  exact aux (b.val-n) n (by omega)

/-- Closure inside the triangular grid. -/
theorem diagram_downward (k : List ℕ) (hk : StrictPartition k)
    {x y : Box} (hy : y ∈ Diagram k)
    (ha : x.1 ≤ y.1) (hb : x.2 ≤ y.2) (ht : x.1 ≤ x.2) :
    x ∈ Diagram k := by
  obtain ⟨i,hi,_,hend⟩ := hy
  have hn : x.1 < k.length := by omega
  have hm := row_end_mono k hk i x.1 (by omega)
  exact ⟨⟨x.1,hn⟩,rfl,ht,by omega⟩

/-- Take all horizontal steps first, then all vertical steps. -/
def pathBox (b t : ℕ) : Box := (t-b, min t b)

theorem path_rank (b t : ℕ) : rank (pathBox b t) = t+1 := by
  simp only [rank,pathBox]
  omega

theorem path_before (b s t : ℕ) (h : s < t) :
    Before (pathBox b s) (pathBox b t) := by
  refine ⟨?_,?_,?_⟩
  · simp only [pathBox]; omega
  · simp only [pathBox]; omega
  · intro he
    have hr := congrArg rank he
    rw [path_rank,path_rank] at hr
    omega

theorem staircase_of_box (k : List ℕ) (hk : StrictPartition k)
    (x : Box) (hx : x ∈ Diagram k) :
    Staircase (Diagram k) (rank x) := by
  have ht : x.1 ≤ x.2 := by
    obtain ⟨_,_,h,_⟩ := hx
    exact h
  let c : Fin (rank x) → Diagram k := fun i =>
    ⟨pathBox x.2 i.val, diagram_downward k hk hx
      (by have h := i.isLt; simp only [rank,pathBox] at *; omega)
      (by simp only [pathBox]; omega)
      (by have h := i.isLt; simp only [rank,pathBox] at *; omega)⟩
  refine ⟨c,?_,?_⟩
  · intro i hi
    change pathBox x.2 i.val = (0,0)
    simp [pathBox,hi]
  · intro i j hij
    exact path_before x.2 i.val j.val hij

/-- Any attained rank bound gives the exact integer window without
    assuming a staircase certificate. -/
theorem diagram_window (k : List ℕ) (hk : StrictPartition k)
    (x : Box) (hx : x ∈ Diagram k)
    (hb : ∀ y ∈ Diagram k, rank y ≤ rank x) (j : ℕ) :
    (∃ f : Diagram k → ℕ, Valid (Diagram k) j f) ↔
      (rank x+1)/2+1 ≤ j := by
  apply exists_iff_window
  · unfold rank; omega
  · exact hb
  · exact staircase_of_box k hk x hx

#print axioms diagram_window

end RltLg.Window
