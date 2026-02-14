# Technologies and Dependencies

## Lean Version
- **Lean**: v4.14.0-rc1 (leanprover/lean4:v4.14.0-rc1)
- **Mathlib**: v4.14.0-rc1

## Project Dependencies (from lake-manifest.json)

| Package | Version | Purpose |
|---------|---------|---------|
| mathlib | v4.14.0-rc1 | Main mathematics library |
| batteries | main | Standard library extensions |
| Qq | master | Quasiquotations |
| aesop | master | Automated proof search |
| proofwidgets | v0.0.46 | Proof visualization |
| Cli | main | CLI utilities |
| importGraph | main | Import graph generation |
| LeanSearchClient | main | Lean search client |
| plausible | main | Property-based testing |

## Key Mathlib Modules Needed

### Data Structures
- `Mathlib.Data.List.Basic` - List operations
- `Mathlib.Data.List.MinMax` - Maximum/minimum on lists
- `Mathlib.Data.List.Pairwise` - Pairwise relations

### Order Theory
- `Mathlib.Order.Basic` - Basic order definitions
- `Mathlib.Order.Interval.Set.Defs` - Interval definitions
- `Mathlib.Order.Interval.Set.Basic` - Interval lemmas
- `Mathlib.Order.Interval.Set.LinearOrder` - Linear order intervals

### Real Analysis
- `Mathlib.Analysis.SpecialFunctions.Pow.Real` - Real number operations
- `Mathlib.Data.Real.Basic` - Basic real number definitions

### Arrays
- `Init.Data.Array.Basic` - Array operations (sorting)
- Lean 4 built-in: `Array.sortOn`

## Algorithm Implementation Notes

### Sorting
```lean
-- Use Array.sortOn from Lean 4 core
def sortByXConflictDegree (G : List AARectangle) : List AARectangle :=
  G.toArray |>.sortOn (fun R => -(xConflictDegree R G)) |>.toList
```

**Note**: `sortOn` sorts in ascending order, so negate for descending.

### Maximum Computation
```lean
-- List.maximum returns WithBot α
def computeY0 (G_y : List AARectangle) : ℝ :=
  match (G_y.map (·.y1)).maximum with
  | some y => y  -- Actually need to match on WithBot cases
  | none => 0    -- Handle empty case
```

**Better approach** using design.md pattern:
```lean
def computeY0 (G_y : List AARectangle) : ℝ :=
  match G_y.map (·.y1) |>.maximum? with
  | some y => y
  | none => 0
```

**Check**: Need to verify if `maximum?` exists in Mathlib v4.14.0-rc1 or if we need `maximum` with `WithBot` handling.

## Constructive Proof Constraints

### Forbidden
- `classical` tactic (constraint #1003)
- New axioms (constraint #1004)
- `Classical.choose` or `Classical.some`

### Allowed
- Decidable typeclass instances
- Constructive choice via explicit witnesses
- Inductive proofs with strengthened hypotheses

## Testing Approach

From design.md Section 7:
1. Unit tests with `#eval`
2. Integration tests: 38,880 configurations with 4-rectangle structure
3. Verification: `lake build` and `lake check` (no axioms)
