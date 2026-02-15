---
status: completed
created: 2026-02-14
started: 2026-02-14
completed: 2026-02-14
---
# Task: Fix Witness Lemma Case Analysis

## Description
Complete the case analysis in `gx_has_witness_general` at line 596 to handle all 9 combinations of membership proofs, eliminating the second sorry.

## Background
The witness lemma proves that if R ends up in Gx, there exists a witness T in Gy with ¬yOverlap R T. The `all_goals` tactic doesn't cover all cases from the 9 combinations of `hSrc` and `hSrcGy` sources.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Section 2.2, Phase 2)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 2, Steps 2.1-2.2)
- Main.lean around line 596 (witness lemma)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Analyze all 9 combinations of membership proof sources
2. Handle each case explicitly instead of `all_goals`
3. Derive contradictions from:
   - `hHeadInGy`: head ∈ Gy accumulator
   - `hRinGx`: head ∈ Gx accumulator
   - `hRnotInGy0`, `hRnotInGx0`: head not in initial accumulators
   - `hCond`: head overlaps all Gy elements

## Dependencies
- task-01-add-beq-fix-disjoint (BEq must be in place)

## Implementation Approach
1. Map all 9 combinations of source types
2. For each case, identify the contradiction mechanism:
   - Duplicate membership → Nodup contradiction
   - IH application → recursive call
3. Replace `all_goals` with explicit `case` handlers
4. Verify `lake build` shows 2 remaining sorries (720, 723)

## Acceptance Criteria

1. **Case Analysis Complete**
   - Given the induction on membership sources
   - When handling all 9 combinations
   - Then each case produces either contradiction or valid witness

2. **Build Verification**
   - Given all cases handled
   - When running `lake build`
   - Then output shows 2 remaining sorries (720, 723)

3. **No Regressions**
   - Given the witness lemma fix
   - When running full build
   - Then existing Gy_yOverlap and gx_has_y_witness still compile

## Metadata
- **Complexity**: Medium
- **Labels**: witness, case-analysis, induction
- **Required Skills**: Lean 4, induction patterns
