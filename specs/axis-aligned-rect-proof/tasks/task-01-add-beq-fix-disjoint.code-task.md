---
status: completed
created: 2026-02-14
started: 2026-02-14
completed: 2026-02-14
---
# Task: Add BEq Instance and Fix Disjointness Sorries

## Description
Add `BEq` and `DecidableEq` deriving clauses to the `AARectangle` structure and prove the disjointness properties at lines 477 and 503 to eliminate the first two sorries.

## Background
The `sortedGreedyAux_sorted_disjoint` lemma requires proving that Gy and Gx lists remain disjoint during greedy partitioning. This requires `BEq AARectangle` for list intersection operations.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Section 2.1, Phase 1)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 1, Steps 1.1-1.3)
- Main.lean lines 4-10 (AARectangle structure)
- Main.lean lines 477, 503 (disjointness sorries)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add `deriving BEq, DecidableEq` to `AARectangle` structure at line 4-10
2. Prove `(head :: Gy0) ∩ Gx0 = []` at line 477
3. Prove `Gy0 ∩ (head :: Gx0) = []` at line 503

## Dependencies
- None (first task)

## Implementation Approach
1. Add deriving clause to structure
2. Run `lake build` to verify no regressions
3. Fix line 477 using List.inter_cons and induction hypothesis
4. Fix line 503 symmetrically
5. Verify `lake build` shows 3 remaining sorries (596, 720, 723)

## Acceptance Criteria

1. **BEq Derivable**
   - Given the AARectangle structure
   - When adding `deriving BEq, DecidableEq`
   - Then `lake build` compiles without new errors

2. **Disjointness at Line 477**
   - Given the goal `(head :: Gy0) ∩ Gx0 = []`
   - When proving with `List.inter_cons` and hypotheses
   - Then the sorry is eliminated

3. **Disjointness at Line 503**
   - Given the goal `Gy0 ∩ (head :: Gx0) = []`
   - When proving symmetrically
   - Then the sorry is eliminated

4. **Build Verification**
   - Given all changes complete
   - When running `lake build`
   - Then output shows 3 remaining sorries (596, 720, 723)

## Metadata
- **Complexity**: Low
- **Labels**: beq, disjointness, foundation
- **Required Skills**: Lean 4, list operations
