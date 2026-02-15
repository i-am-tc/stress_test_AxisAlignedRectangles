---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement processing_order_degree Lemma

## Description
Prove that if T ∈ Gy and S ∈ Gx, then T was processed before S, hence has degree(T) ≥ degree(S).

## Background
This lemma establishes the processing order from partition membership, which is essential for the degree-based contradiction proofs.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.1)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.1)
- Main.lean sortByXConflictDegree and sortedGreedyAux definitions

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature:
   ```lean
   lemma processing_order_degree (G : List AARectangle) (T S : AARectangle)
       (hTinGy : T ∈ (sortedGreedy G).1)
       (hSinGx : S ∈ (sortedGreedy G).2)
       (hTinG : T ∈ G) (hSinG : S ∈ G) :
       xConflictDegree T G ≥ xConflictDegree S G
   ```
2. Proof must use sortedGreedyAux induction pattern
3. May need helper lemmas for degree ordering

## Dependencies
- task-04-membership-conversion (membership lemmas needed)

## Implementation Approach
1. Unfold sortedGreedy to sortedGreedyAux call
2. Use induction generalizing Gy Gx on the sorted list
3. Show T appears before S in sorted order
4. Conclude from descending sort: degree(T) ≥ degree(S)

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Type Correctness**
   - Given hTinGy and hSinGx
   - When using the lemma
   - Then conclusion is `xConflictDegree T G ≥ xConflictDegree S G`

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: High
- **Labels**: processing-order, degree, induction
- **Required Skills**: Lean 4, induction generalizing
