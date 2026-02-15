---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement higher_degree_rects_to_Gy Lemma

## Description
Prove the contradiction for Subcase A2/B2: when R has higher degree than Gy blockers, R should have gone to Gy (contradiction with R∈Gx).

## Background
When T and U span both R and S (xOverlap with both), they have degree 0 locally. R and S have degree ≥1. By processing order, R and S should be processed first and go to Gy.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.5, lines 292-307)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.5)
- design.md Section 5 (Processing Order Contradiction)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature (from design.md lines 292-298):
   ```lean
   lemma higher_degree_rects_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
       (R S T U : AARectangle)
       (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G) (hUinG : U ∈ G)
       (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
       (hTinGy : T ∈ (sortedGreedy G).1) (hUinGy : U ∈ (sortedGreedy G).1)
       (hdeg : xConflictDegree T G < xConflictDegree R G)
       (hyRS : yOverlap R S) :
       False
   ```
2. Key insight: T has lower degree than R, so T processed after R

## Dependencies
- task-04-membership-conversion
- task-05-processing-order-degree (or its inverse)

## Implementation Approach
1. T ∈ Gy and ¬yOverlap R T (from gx_has_y_witness)
2. Degree ordering: degree(T) < degree(R) (from hdeg)
3. Processing order: T processed AFTER R
4. When R processed: T not in Gy yet
5. T couldn't block R at processing time
6. R not blocked → R ∈ Gy → contradiction

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Degree Contradiction Path**
   - Given hdeg : degree T < degree R
   - When following proof
   - Then T couldn't be in Gy when R processed

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: High
- **Labels**: contradiction, subcase-a2, degree-ordering
- **Required Skills**: Lean 4, timing/membership reasoning
