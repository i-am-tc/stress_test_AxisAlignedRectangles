---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement S_goes_to_Gy_when_T_blocks_R Lemma

## Description
Prove the contradiction for Subcase A1: if S has high degree and y-overlaps T∈Gy, then S must be in Gy (contradiction with S∈Gx).

## Background
This is the core contradiction lemma for Subcase A1 where ¬xOverlap S T but we need to show S should have gone to Gy instead of Gx.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.3, lines 239-256)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.3)
- Main.lean lineAligned definition, lineAligned_of_not_xOverlap

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature (from design.md lines 239-244):
   ```lean
   lemma S_goes_to_Gy_when_T_blocks_R (G : List AARectangle) (hNodup : G.Nodup)
       (hG : List.Pairwise lineAligned G)
       (R S T : AARectangle) 
       (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
       (hTinGy : T ∈ (sortedGreedy G).1)
       (hnRS : ¬xOverlap R S) (hnST : ¬xOverlap S T) (hnRT : ¬yOverlap R T) :
       False
   ```
2. Must use:
   - `lineAligned_of_not_xOverlap` to get yOverlap S T
   - `xConflict_degree_from_conflicts` to show deg(S) ≥ 2
   - Processing order reasoning

## Dependencies
- task-04-membership-conversion (for membership conversion)
- task-05-processing-order-degree (for order reasoning)
- task-06-conflict-degree-lems (for degree ≥ 2)

## Implementation Approach
1. From ¬xOverlap S T + lineAligned: derive yOverlap S T
2. Show S has degree ≥ 2 (conflicts with R and T)
3. Use processing_order_degree: T processed before S
4. When S processed: T ∈ Gy, S y-overlaps T
5. S should go to Gy → contradiction with hSinGx

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Correct Contradiction Path**
   - Given all hypotheses
   - When following proof steps
   - Then concludes False from S ∈ Gx ∧ S should ∈ Gy

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: High
- **Labels**: contradiction, subcase-a1, gy-membership
- **Required Skills**: Lean 4, lineAligned reasoning
