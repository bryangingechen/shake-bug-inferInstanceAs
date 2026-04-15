module

public import ShakeBug1.Base

/-! MyClass instance for Wrapper -- analogous to `Mathlib.Algebra.Ring.Shrink`. -/

@[expose] public section

/-- The key instance. Analogous to `instance [Semiring α] : Semiring (Shrink α)`. -/
instance [inst : MyClass α] : MyClass (Wrapper α) where
  val a := inst.val (unWrapper a)

end
