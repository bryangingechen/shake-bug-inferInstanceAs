module

public import ShakeBug1.MyClass

/-! Wrapper type definitions -- analogous to `Mathlib.Algebra.Group.Shrink`.
    Provides the `Wrapper` type and the equivalence, but NOT the `MyClass` instance. -/

@[expose] public section

/-- A wrapper type, analogous to `Shrink` in Mathlib. -/
def Wrapper (α : Type) : Type := α

/-- Wrap a value. -/
def mkWrapper (a : α) : Wrapper α := a

/-- Unwrap a value. -/
def unWrapper (w : Wrapper α) : α := w

/-- The equivalence between `Wrapper α` and `α`.
    Analogous to `equivShrink` in Mathlib. -/
def equivWrapper (α : Type) : MyEquiv (Wrapper α) α where
  toFun := unWrapper
  invFun := mkWrapper

end
