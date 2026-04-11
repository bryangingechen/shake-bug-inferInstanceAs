module

public import ShakeBug1.TransferUtils
public import ShakeBug1.WrapperDefs

/-! MyClass instance for Wrapper -- analogous to `Mathlib.Algebra.Ring.Shrink`.
    The instance is DEFINED USING `MyEquiv.transferMyClass` from TransferUtils. -/

@[expose] public section

/-- The key instance. Analogous to `instance [Semiring α] : Semiring (Shrink α)`.
    Defined using `transferMyClass` from TransferUtils -- this is what makes shake think
    TransferUtils alone is sufficient when it replaces this import. -/
instance [inst : MyClass α] : MyClass (Wrapper α) :=
  (equivWrapper α).transferMyClass

end
