# Broken Windows - Low-Risk Code Smells

## Summary
Minor issues in touched files that can be fixed opportunistically during implementation.

---

## [Main.lean:963-993] Future Work Section in Comments

**Type**: docs
**Risk**: Low
**Fix**: This comment section at the end of the file is outdated (refers to "3 sorries remaining" which is correct but could be removed once fixed).
**Code**:
```lean
/-! ## Future Work: Remaining Sorries

There are 3 sorries remaining, blocking full completion:
...
```

---

## [Main.lean:596] Incomplete Case Analysis in all_goals

**Type**: complexity
**Risk**: Low
**Fix**: The `all_goals` tactic with `sorry` fallback in `gx_has_witness_general` should be replaced with explicit case handling per the design document.
**Code**:
```lean
all_goals {
  first | exact hRnotInGy0 (List.mem_cons_of_mem head hInGyInit)
         | exact hRnotInGx0 hInGxInit
         | exact hRnotInGy0 (List.mem_cons_self head Gy)
         | sorry
}
```

---

## [Main.lean:477,503] Missing BEq Instance

**Type**: missing-instance
**Risk**: Low (easy fix)
**Fix**: Add `deriving BEq, DecidableEq` to AARectangle structure.
**Code**:
```lean
structure AARectangle where
  ...
  deriving BEq, DecidableEq
```

---

## [Main.lean:30] Scoped Classical Usage

**Type**: style
**Risk**: Low
**Fix**: Document that this is intentional for noncomputable functions, not violating the "no classical tactic" constraint.
**Code**:
```lean
open scoped Classical
```
**Note**: This is fine for noncomputable definitions, but the constraint "no classical tactic" refers to using `classical` as a proof tactic within proofs.

---

## [Main.lean:57-59] Unused yOverlapsAll Definition

**Type**: dead-code
**Risk**: Low
**Fix**: `yOverlapsAll` is defined but never used directly (only through inline `∀ S ∈ Gy, yOverlap R S`).
**Code**:
```lean
noncomputable def yOverlapsAll (R : AARectangle) (acc : List AARectangle) : Prop :=
  ∀ S ∈ acc, yOverlap R S
```
**Recommendation**: Either use this definition in sortedGreedyAux or remove it.

---

## [Main.lean:720,723] TODO Comments in Proof

**Type**: docs
**Risk**: Low
**Fix**: Remove or update the TODO comment once the proof is complete.
**Code**:
```lean
-- TODO: Prove using degree monotonicity and sorted order
sorry
```

---

## [Main.lean:651-682] interval_helly Lemma Unused in Current Proof

**Type**: dead-code
**Risk**: Low
**Fix**: This lemma was proven but isn't used in the current Gx_xOverlap proof structure. May be needed for alternative approach or can be removed.
**Code**:
```lean
lemma interval_helly (intervals : List (ℝ × ℝ)) 
    (hPairwise : ∀ I ∈ intervals, ∀ J ∈ intervals, I.1 ≤ J.2 ∧ J.1 ≤ I.2) :
    ∃ x, ∀ I ∈ intervals, I.1 ≤ x ∧ x ≤ I.2 := by
  ...
```

---

## Naming Inconsistency

**Type**: naming
**Risk**: Low
**Fix**: Some lemmas use `Gy`/`Gx` while others use `G_y`/`G_x`. The design document uses `Gy`/`Gx` consistently.
- `computeY0` uses `G_y` parameter
- `Gy_yOverlap` uses `Gy` naming
**Recommendation**: Pick one naming convention and stick to it.
