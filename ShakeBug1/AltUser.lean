module

public import ShakeBug1.WrapperDefs

/-! Alternative import path -- analogous to `Mathlib.Algebra.Category.Grp.Limits`.
    Imports WrapperDefs (providing Wrapper type through a different path than WrapperMyClass).
    Provides its own functionality that Consumer needs. -/

@[expose] public section

/-- Some computation that uses the Wrapper type, forcing this import to be kept.
    Analogous to Grp.Limits using Shrink/equivShrink. -/
def altHelper (x : Wrapper Nat) : Nat := unWrapper x + 1

end
