---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Prove sortedGreedy_Gy_yOverlap

## Description
Prove that the G_y partition produced by sortedGreedy is always y-conflict-free (any two elements y-overlap).

## Background
This lemma is half of the partition correctness. By construction, the greedy algorithm only adds to G_y if the rectangle y-overlaps with all existing G_y elements. The proof formalizes this invariant.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.2)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Baby Lemmas Required)
- specs/axis-aligned-rectangles-proof/plan.md (Step 9)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Prove `sortedGreedy_Gy_yOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) : let (G_y, _) := sortedGreedy G; ∀ R ∈ G_y, ∀ S ∈ G_y, yOverlap R S`
   - Use induction on sorted list processing
   - G_y maintained y-conflict-free by construction
   - Each addition checks yOverlap with all existing G_y

## Dependencies
- Task 4: Implement sortedGreedy Algorithm (provides sortedGreedy function)
- Task 6: Prove Basic Baby Lemmas (provides yOverlap_def)

## Implementation Approach
1. TDD: Write integration test IT-1 from plan
2. Prove by induction on greedy partition recursion
3. Show invariant is maintained at each step
4. Verify IT-1 compiles without sorry

## Acceptance Criteria

1. **Lemma Proves**
   - Given G with Pairwise lineAligned
   - When proving G_y is y-conflict-free
   - Then proof completes without sorry

2. **Integration Test IT-1 Passes**
   - Given concrete rectangle list from IT-1
   - When proving G_y y-conflict-free
   - Then example compiles without sorry

3. **Uses Induction**
   - Given the proof structure
   - When reviewing
   - Then uses induction on list processing

4. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

## Metadata
- **Complexity**: Medium
- **Labels**: proof, partition-correctness, induction
- **Required Skills**: Lean 4 proofs, induction, invariants
completed: 2026-02-13
