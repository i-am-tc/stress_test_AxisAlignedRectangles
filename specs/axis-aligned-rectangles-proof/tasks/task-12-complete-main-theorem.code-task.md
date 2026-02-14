---
status: pending
created: 2026-02-13
started: null
completed: null
---
# Task: Complete Main Theorem

## Description
Assemble the final theorem `exists_two_lines_covering` (or `lineAligned_exists_cover`) that proves the existence of two perpendicular lines covering all rectangles.

## Background
This is the culmination of all previous work. The theorem directly expresses the problem statement and is proved by combining the algorithm, witnesses, and correctness lemmas.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.3)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 12)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Complete theorem `lineAligned_exists_cover (G : List AARectangle) (hG : Pairwise lineAligned G) : ∃ y₀ x₀, ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R`
   - Use `use` tactic with computeY0 and computeX0
   - Apply partition_coverage lemma

## Dependencies
- Task 4: Implement sortedGreedy Algorithm (provides partition)
- Task 5: Implement Witness Computation (provides witnesses)
- Task 11: Prove Partition Coverage (provides coverage)

## Implementation Approach
1. Write theorem statement with Pairwise idiom
2. Use witnesses: `use computeY0 (sortedGreedy G).1, computeX0 (sortedGreedy G).2`
3. Apply partition_coverage
4. Verify `lake build` succeeds

## Acceptance Criteria

1. **Theorem Proves**
   - Given the theorem statement
   - When compiling
   - Then completes without sorry

2. **lake build Succeeds**
   - Given complete implementation
   - When running `lake build`
   - Then build completes without errors

3. **Uses Constructive Witnesses**
   - Given the proof
   - When reviewing
   - Then uses `use` tactic with explicit witnesses (not Classical.choose)

4. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

5. **Clean Theorem Statement**
   - Given the theorem
   - When checking type
   - Then `#check` shows correct type matching problem statement

## Metadata
- **Complexity**: Low
- **Labels**: theorem, final, assembly
- **Required Skills**: Lean 4 proofs, theorem organization
