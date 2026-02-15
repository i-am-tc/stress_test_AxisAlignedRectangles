---
status: pending
created: 2026-02-14
started: null
completed: null
---
# Task: Implement spanning_blockers_processed_after Lemma

## Description
Prove that when T and U span both R and S (xOverlap with both), they have LOWER degree than R and S, hence processed after.

## Background
This lemma establishes the degree ordering needed for Subcase A2/B2. T and U overlap all rectangles, so have 0 local conflicts. R and S don't overlap each other, so have ≥1 conflict.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.6, lines 358-371)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.6)
- design.md Section 5 (Processing Order Contradiction, Subcase A2)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature (from design.md lines 358-366):
   ```lean
   lemma spanning_blockers_processed_after (G : List AARectangle) (hNodup : G.Nodup)
       (R S T U : AARectangle) 
       (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G) (hUinG : U ∈ G)
       (hRS : ¬xOverlap R S)
       (hxRT : xOverlap R T) (hxST : xOverlap S T)
       (hxRU : xOverlap R U) (hxSU : xOverlap S U)
       (hneq : R ≠ S ∧ R ≠ T ∧ R ≠ U ∧ S ≠ T ∧ S ≠ U ∧ T ≠ U) :
       xConflictDegree T G < xConflictDegree R G ∧
       xConflictDegree U G < xConflictDegree S G
   ```
2. Count conflicts within {R, S, T, U}:
   - T overlaps all → 0 conflicts
   - U overlaps all → 0 conflicts
   - R conflicts with S → ≥1

## Dependencies
- task-03-baby-lemmas (ne_of_not_xOverlap for hneq usage)
- task-04-membership-conversion

## Implementation Approach
1. Establish T has 0 conflicts with {R, S, U}: xOverlap all
2. Establish U has 0 conflicts with {R, S, T}: xOverlap all
3. Establish R has ≥1 conflict with S: ¬xOverlap R S
4. Conclude degree ordering: deg(T) < deg(R), deg(U) < deg(S)

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Degree Ordering Correct**
   - Given spanning properties
   - When counting conflicts
   - Then deg(T) < deg(R) ∧ deg(U) < deg(S)

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: High
- **Labels**: degree, spanning, conflict-counting
- **Required Skills**: Lean 4, conflict counting
