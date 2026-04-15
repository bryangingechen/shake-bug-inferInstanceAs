# `lake shake` bug: `inferInstanceAs` instance resolution not tracked

Minimal reproduction of a `lake shake` bug where an import providing a typeclass
instance is incorrectly removed because the instance is resolved via
`inferInstanceAs` rather than by direct name reference.

**Toolchain:** `leanprover/lean4:v4.30.0-rc1`

Prepared with Claude Code.

## The bug

`lake shake` recommends removing the import of `WrapperMyClass` from
`Consumer.lean`. Applying this breaks the build:

```
failed to synthesize MyClass (Wrapper α)
```

The instance `instMyClassWrapper` (defined in `WrapperMyClass`) is needed by
`inferInstanceAs <| MyClass (Wrapper α)` in `Consumer`, but shake doesn't trace
the resolution.

## Module graph

```
Base (class MyClass, Wrapper type, mkWrapper, unWrapper)
  ↑                          ↑
WrapperMyClass           AltUser (altHelper)
(instance MyClass Wrapper)   ↑
         ↑                   |
         +----------- Consumer (inferInstanceAs)
```

Shake sees that `Consumer` references `altHelper` (from `AltUser`) and that
`Wrapper`/`mkWrapper` are available through `AltUser → Base`. It concludes
that `WrapperMyClass` is unnecessary. But `inferInstanceAs <| MyClass (Wrapper α)`
resolves to `instMyClassWrapper` from `WrapperMyClass` during elaboration, and
shake doesn't track this.

## Reproducing

```bash
# 1. Build the project (should succeed)
lake build

# 2. See shake's (incorrect) recommendation
lake shake --explain

# 3. Apply the fix and observe the breakage
lake shake --fix
lake build   # fails: "failed to synthesize MyClass (Wrapper α)"
```

After step 3, restore the original state with:
```bash
git checkout .    # if using git
# or manually re-add "public import ShakeBug1.WrapperMyClass" to Consumer.lean
```

## `lake shake --explain` output

```
ShakeBug1/Consumer.lean:
  remove #[public import ShakeBug1.WrapperMyClass]
  note: `public import ShakeBug1.AltUser` required
    because `result` refers to `altHelper`
```

No mention of `instMyClassWrapper` or `inferInstanceAs` — shake sees no reference
from `Consumer` to anything in `WrapperMyClass`.

## Key observation

`inferInstanceAs` is specifically not tracked. In contrast, `(inferInstance : MyClass (Wrapper Nat))`
IS correctly tracked by shake — it sees the reference to `instMyClassWrapper`.

| Pattern | Tracked? |
|---|---|
| `(inferInstance : MyClass (Wrapper Nat)).val ...` | Yes |
| `inferInstanceAs <\| MyClass (Wrapper α)` (polymorphic) | **No** |

## Further minimization: 3 files

The 4-file structure above could be reduced to 3 source files by merging `AltUser`
into `Base` (so `Base` also defines `altHelper`). This requires one structural
change: `WrapperMyClass` must use a **non-public** `import` of `Base` instead of
`public import`.

With `import ShakeBug1.Base` (non-public) in `WrapperMyClass`, importing
`WrapperMyClass` no longer re-exports `Base`'s definitions. `Consumer` then needs
to explicitly import `Base` directly (in addition to `WrapperMyClass`), and shake
concludes that `Base` covers all named references in `Consumer` — making
`WrapperMyClass` look redundant. The `inferInstanceAs` instance resolution is still
not tracked, so the bug fires identically.

## Mathlib context

This bug affects 5 files in Mathlib (commit [`a4ba69c7f4bf4e323f3d0ed69b307db9ea98d558`](https://github.com/leanprover-community/mathlib4/commit/a4ba69c7f4bf4e323f3d0ed69b307db9ea98d558)) where `lake shake` incorrectly replaces imports:

| Mathlib file | Missing instance |
|---|---|
| `Algebra/Category/Ring/Limits.lean` | `Semiring (Shrink ...)` |
| `Geometry/Manifold/Immersion.lean` | `NormedAddCommGroup (Shrink ...)` |
| `Data/Fintype/Order.lean` | `IsAtomic α` |
| `Data/Real/Hom.lean` | `Subsingleton (ℝ →+*o ℝ)` |
| `Condensed/EffectiveEpi.lean` | `PreservesEffectiveEpis` |
