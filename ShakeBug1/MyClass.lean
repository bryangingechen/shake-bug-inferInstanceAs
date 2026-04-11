module

public import Init

/-! Base types -- analogous to Init providing `Equiv` and basic typeclasses. -/

@[expose] public section

class MyClass (α : Type) where
  val : α → Nat

/-- A simple equivalence, analogous to `Equiv` from Init. -/
structure MyEquiv (α β : Type) where
  toFun : α → β
  invFun : β → α

end
