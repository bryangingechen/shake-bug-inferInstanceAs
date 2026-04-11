module

public import ShakeBug1.WrapperMyClass
public import ShakeBug1.AltUser

/-! # Consumer -- the file where `lake shake` makes an incorrect recommendation.

`lake shake` says to remove `WrapperMyClass` from Consumer. This is wrong:
`limitMyClass` uses `inferInstanceAs <| MyClass (Wrapper α)` which resolves to
`instMyClassWrapper` from WrapperMyClass. Shake doesn't track this resolution.

Applying shake's suggestion causes: `failed to synthesize MyClass (Wrapper α)` -/

@[expose] public section

instance : MyClass Nat where
  val n := n

/-- A type alias, analogous to `Types.Small.limitCone.pt` which unfolds
    to `Shrink F.sections` in Mathlib. -/
def LimitPt (α : Type) : Type := Wrapper α

/-- `inferInstanceAs` explicitly resolves to `instMyClassWrapper` from
    WrapperMyClass, but shake doesn't track this. -/
instance limitMyClass (α : Type) [MyClass α] : MyClass (LimitPt α) :=
  inferInstanceAs <| MyClass (Wrapper α)

def result : Nat :=
  altHelper (mkWrapper 5) + (limitMyClass Nat).val (mkWrapper 10)

end
