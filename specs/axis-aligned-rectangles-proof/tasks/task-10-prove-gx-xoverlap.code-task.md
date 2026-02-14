---
status: in_progress
created: 2026-02-13
started: 2026-02-13
completed: null
---
# Task: Prove sortedGreedy_Gx_xOverlap (Main Lemma)

## Description
Prove that the G_x partition produced by sortedGreedy is always x-conflict-free. This is the main lemma and the most complex proof.

## Background
This is the central proof challenge. By the sorting invariant and geometric constraints from lineAligned, any two elements in G_x must x-overlap. The proof uses constructive interval analysis (NOT contradiction).

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.2, REQ-7)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Proof Strategy)
- specs/axis-aligned-rectangles-proof/plan.md (Step 10)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Prove `sortedGreedy_Gx_xOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) : let (_, G_x) := sortedGreedy G; ∀ R ∈ G_x, ∀ S ∈ G_x, xOverlap R S`

Proof Strategy:
- By constructive interval analysis using sorting invariant
- If R, S ∈ G_x with ¬xOverlap, both were blocked from G_y
- Each has y-conflict witnesses in G_y
- Apply four_rect_structure to derive structural constraint
- Use degree_monotonicity to show sorting prevents problematic structure

## Dependencies
- Task 4: Implement sortedGreedy Algorithm (provides sortedGreedy)
- Task 7: Prove four_rect_structure Lemma (geometric constraint)
- Task 8: Prove Interval Spanning Lemmas (interval reasoning)
- Task 9: Prove sortedGreedy_Gy_yOverlap (G_y properties)

## Implementation Approach
1. TDD: Write integration test IT-1 G_x portion
2. Structure proof using baby lemmas
3. Apply four_rect_structure to blocked rectangles
4. Use sorting invariant to derive contradiction
5. Verify IT-1 compiles without sorry

## Acceptance Criteria

1. **Lemma Proves**
   - Given G with Pairwise lineAligned
   - When proving G_x is x-conflict-free
   - Then proof completes without sorry

2. **Integration Test IT-1 Fully Passes**
   - Given concrete rectangle list from IT-1
   - When proving both G_y and G_x properties
   - Then full IT-1 compiles without sorry

3. **Uses Baby Lemmas**
   - Given the proof structure
   - When reviewing dependencies
   - Then uses four_rect_structure and interval lemmas

4. **Constructive (Not Classical)**
   - Given the proof code
   - When reviewing
   - Then uses constructive interval analysis, NOT classical contradiction

5. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

## Metadata
- **Complexity**: High
- **Labels**: proof, main-lemma, geometric, intervals
- **Required Skills**: Lean 4 proofs, geometric reasoning, sorting invariants
- **Risk**: If stuck >3 iterations, fall back to 2-SAT/SCC approach
