# Implementation Context

## Summary

This document provides implementation context for the Builder phase. It consolidates research findings from the approved design and identifies key integration points and constraints.

## Design Document Location
- **Design**: `specs/axis-aligned-rectangles-proof/design.md`
- **Requirements**: `specs/axis-aligned-rectangles-proof/requirements.md`

## Current State

### Existing Code (Main.lean)
The project has a skeleton with:
- `AARectangle` structure with proof fields
- `lineAligned` definition (embedded overlap conditions)
- Main theorem with `sorry`

### Key Gaps
1. Missing `yOverlap`, `xOverlap` abstractions
2. Missing `yCover`, `xCover` definitions
3. Missing `xConflictDegree`, `sortedGreedy`, witness computations
4. Hypothesis uses verbose form vs `Pairwise` idiom
5. All proofs missing

## Integration Points

### 1. Structure Definition
Keep existing `AARectangle` structure. Add helper definitions:
```lean
def yOverlap (R S : AARectangle) : Prop := R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2
def xOverlap (R S : AARectangle) : Prop := R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2
def lineAligned (R S : AARectangle) : Prop := yOverlap R S ∨ xOverlap R S
```

### 2. Algorithm Components
```lean
def xConflictDegree (R : AARectangle) (G : List AARectangle) : Nat :=
  (G.filter (fun S => S ≠ R ∧ ¬xOverlap R S)).length

def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle :=
  let sorted := G.toArray |>.sortOn (fun R => -(xConflictDegree R G)) |>.toList
  let rec go (remaining : List AARectangle) (G_y : List AARectangle) :=
    match remaining with
    | [] => (G_y, [])
    | R :: rest =>
      if (∀ S ∈ G_y, yOverlap R S) then go rest (R :: G_y)
      else let (final_G_y, G_x) := go rest G_y
           (final_G_y, R :: G_x)
  go sorted []
```

### 3. Main Theorem (Updated)
```lean
theorem lineAligned_exists_cover (G : List AARectangle) (hG : Pairwise lineAligned G) :
    ∃ y₀ x₀, ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R
```

## Key Constraints

### From Guardrails
| ID | Constraint |
|----|------------|
| #1003 | DO NOT use `classical` tactic |
| #1004 | DO NOT declare new axioms |
| #1005 | Make baby lemmas for complexity management |
| #1006 | Confidence > 80% proceed autonomously |

### From Design (REQ-5)
- Fully constructive proofs required
- No `Classical.choose`
- Break proofs into baby lemmas

## Baby Lemmas Required (REQ-6, REQ-7)

### Basic Definitions
1. `yOverlap_def` - Definition unfolding
2. `xOverlap_of_not_yOverlap` - From lineAligned

### Core Geometric Lemmas
3. `four_rect_structure` - 4-rectangle structural constraint
4. `interval_spanning` - Gap spanning property
5. `spanning_intervals_overlap` - Spanning intervals must overlap
6. `degree_monotonicity` - Sorting invariant

### Correctness Lemmas
7. `sortedGreedy_Gy_yOverlap` - G_y is y-conflict-free
8. `sortedGreedy_Gx_xOverlap` - G_x is x-conflict-free (main lemma)

## Mathlib Patterns to Use

### List Maximum
```lean
-- From Mathlib.Data.List.MinMax
List.maximum : List α → WithBot α
List.maximum_eq_bot : l.maximum = ⊥ ↔ l = []
le_maximum_of_mem : a ∈ l → maximum l = m → a ≤ m
```

### List Pairwise
```lean
-- From Init.Data.List.Basic
List.Pairwise : (R : α → α → Prop) → List α → Prop
List.pairwise_cons : Pairwise R (a :: l) ↔ (∀ a' ∈ l, R a a') ∧ Pairwise R l
```

### Array Sorting
```lean
-- Lean 4 built-in
Array.sortOn : (α → β) → Array α → Array α  -- β must have Ord instance
```

## Proof Strategy (REQ-7 Corrected)

**NOT contradiction-based** - uses constructive interval analysis:

1. Sorting by x-conflict degree ensures high-degree rectangles processed first
2. High-degree rectangles have many non-x-overlapping partners
3. By lineAligned, these partners must y-overlap with each other
4. When placed in G_y, they constrain G_x placement
5. Strengthened induction hypothesis tracks:
   - G_y y-conflict-free
   - G_x x-conflict-free
   - Every G_x element has G_y witness

## Edge Cases (REQ-9)

| Case | Handling |
|------|----------|
| Empty G | Vacuously true |
| Single rect | y₀ = R.y1, x₀ = R.x1 |
| All y-overlap | G_y = G, G_x = [] |
| All x-overlap | G_y = [], G_x = G |

## Implementation Order

From design.md Section 9:

### Phase 1: Definitions
- Define yOverlap, xOverlap, lineAligned
- Define yCover, xCover
- Define xConflictDegree

### Phase 2: Algorithm
- Implement sortedGreedy
- Implement witness computation

### Phase 3: Baby Lemmas
- Prove yOverlap_def
- Prove xOverlap_of_not_yOverlap
- Prove four_rect_structure
- Prove interval lemmas

### Phase 4: Main Proofs
- Prove sortedGreedy_Gy_yOverlap
- Prove sortedGreedy_Gx_xOverlap
- Prove coverage
- Assemble main theorem

### Phase 5: Verification
- lake build
- lake check (verify no axioms)
- Test cases

## Testing

From design.md Section 7:
- Unit tests with `#eval`
- 38,880 configurations from Q11 empirical validation
- Edge cases

## Files to Modify

| File | Action |
|------|--------|
| `Main.lean` | Complete implementation |

## Risks (from design.md Section 8.4)

| Risk | Probability | Mitigation |
|------|-------------|------------|
| Strengthened IH too complex | 25% | Fall back to 2-SAT/SCC |
| four_rect_structure hard to prove | 20% | Case analysis on intervals |

## Key References

- `reference/recommendations_from_expert.md` - Workflow guidelines
- `.ralph/agent/questions.md` - Q&A history with detailed analysis
- `specs/axis-aligned-rectangles-proof/rough-idea.md` - Initial problem statement
