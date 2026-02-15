---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement shared_blocker_goes_to_Gy Lemma

## Description
Prove the contradiction for the T=U case: when R and S share the SAME Gy blocker T, R should have gone to Gy (contradiction with R∈Gx).

## Background
When T = U, T blocks both R and S. T spans both in x (from lineAligned). T has degree 0 locally, R has degree ≥1. R processed before T → Gy empty → R ∈ Gy.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.5b, lines 321-342)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.5b)
- design.md Appendix 10.4 (Gap #6 fix)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature (from design.md lines 321-329):
   ```lean
   lemma shared_blocker_goes_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
       (hG : List.Pairwise lineAligned G)
       (R S T : AARectangle)
       (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G)
       (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
       (hTinGy : T ∈ (sortedGreedy G).1)
       (hnRS : ¬xOverlap R S)
       (hnRT : ¬yOverlap R T) (hnST : ¬yOverlap S T) :
       False
   ```
2. Simpler than T≠U case since T blocks both

## Dependencies
- task-04-membership-conversion
- task-03-baby-lemmas (lineAligned_of_not_yOverlap helper needed)

## Implementation Approach
1. From ¬yOverlap R T + lineAligned: derive xOverlap R T
2. From ¬yOverlap S T + lineAligned: derive xOverlap S T
3. T spans both → T has 0 local x-conflicts
4. R conflicts with S → R has ≥1 conflict
5. R higher degree → R processed before T
6. When R processed: Gy empty → R ∈ Gy
7. Contradiction with R ∈ Gx

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Shared Blocker Logic**
   - Given T blocks both R and S
   - When comparing degrees
   - Then R has higher degree than T

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: Medium
- **Labels**: contradiction, shared-blocker, tu-case
- **Required Skills**: Lean 4, lineAligned reasoning
