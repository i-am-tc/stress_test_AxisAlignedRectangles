---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement R_goes_to_Gy_when_U_blocks_S Lemma

## Description
Prove the symmetric contradiction for Subcase B1: if R has high degree and y-overlaps U∈Gy, then R must be in Gy (contradiction with R∈Gx).

## Background
This is the symmetric version of S_goes_to_Gy_when_T_blocks_R for Case B where ¬yOverlap S T.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.4, lines 270-284)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.4)
- task-07-s-goes-to-gy (symmetric reference)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature (from design.md lines 270-276):
   ```lean
   lemma R_goes_to_Gy_when_U_blocks_S (G : List AARectangle) (hNodup : G.Nodup)
       (hG : List.Pairwise lineAligned G)
       (R S U : AARectangle) 
       (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
       (hUinGy : U ∈ (sortedGreedy G).1)
       (hnRS : ¬xOverlap R S) (hnRU : ¬xOverlap R U) (hnSU : ¬yOverlap S U) :
       False
   ```
2. Symmetric to S_goes_to_Gy_when_T_blocks_R

## Dependencies
- task-07-s-goes-to-gy (follow same pattern)
- task-04-membership-conversion
- task-05-processing-order-degree
- task-06-conflict-degree-lems

## Implementation Approach
1. From ¬xOverlap R U + lineAligned: derive yOverlap R U
2. Show R has degree ≥ 2 (conflicts with S and U)
3. Use processing_order_degree: U processed before R
4. When R processed: U ∈ Gy, R y-overlaps U
5. R should go to Gy → contradiction with hRinGx

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Symmetry Correct**
   - Given symmetric hypotheses to S_goes_to_Gy
   - When swapping R↔S, T↔U
   - Then proof structure mirrors exactly

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: High
- **Labels**: contradiction, subcase-b1, symmetric
- **Required Skills**: Lean 4, symmetry patterns
