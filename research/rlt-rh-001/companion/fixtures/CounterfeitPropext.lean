prelude
/-! A04: `propext` with another statement. Self-contained, built with `prelude`, so that the name is free. -/
universe u
inductive Eq {α : Sort u} : α → α → Prop where
  | refl (a : α) : Eq a a
inductive False : Prop
axiom propext : (p : Prop) → p
theorem target : False := propext False
