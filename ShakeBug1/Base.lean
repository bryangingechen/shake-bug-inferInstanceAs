module

public import Init

/-! Base types -- the typeclass, wrapper type, and basic operations. -/

@[expose] public section

class MyClass (α : Type) where
  val : α → Nat

/-- A wrapper type, analogous to `Shrink` in Mathlib. -/
def Wrapper (α : Type) : Type := α

def mkWrapper (a : α) : Wrapper α := a

def unWrapper (w : Wrapper α) : α := w

end
