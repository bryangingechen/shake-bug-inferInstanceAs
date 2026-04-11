module

public import ShakeBug1.MyClass

/-! Transfer machinery -- analogous to `Mathlib.Algebra.Ring.TransferInstance`.
    Adds the ability to build `MyClass` instances via `MyEquiv`, just as
    `TransferInstance` adds `Equiv.semiring` on `Equiv`. -/

@[expose] public section

/-- Build a `MyClass` instance on `α` by transferring from `β` via an equivalence.
    Analogous to `Equiv.semiring` in Mathlib. -/
@[reducible]
def MyEquiv.transferMyClass (e : MyEquiv α β) [inst : MyClass β] : MyClass α where
  val a := inst.val (e.toFun a)

end
