---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Refactor lineAligned to Use yOverlap/xOverlap

## Description
Refactor the existing `lineAligned` definition to use the new `yOverlap` and `xOverlap` predicates, simplifying the definition to a disjunction.

## Background
The current `lineAligned` definition embeds overlap conditions directly. After Task 1 introduces clean overlap predicates, we should refactor `lineAligned` to use them for better code reuse and clarity.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.2)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 2)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Redefine `lineAligned (R S : AARectangle) : Prop` as `yOverlap R S ∨ xOverlap R S`
2. Preserve existing behavior - all current uses of `lineAligned` must still work
3. Remove embedded overlap conditions from the old definition

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides yOverlap, xOverlap)

## Implementation Approach
1. TDD: Verify existing lineAligned tests still pass after refactor
2. Replace old definition with disjunction of predicates
3. Verify no regression in existing code

## Acceptance Criteria

1. **Definition Simplified**
   - Given the refactored code
   - When checking the definition of `lineAligned`
   - Then it equals `yOverlap R S ∨ xOverlap R S`

2. **Existing Tests Pass**
   - Given the refactored implementation
   - When running existing lineAligned tests
   - Then all tests return expected values (behavior preserved)

3. **lineAligned Test Passes**
   - Given any two rectangles
   - When evaluating `lineAligned R S`
   - Then result equals `yOverlap R S ∨ xOverlap R S`

## Metadata
- **Complexity**: Low
- **Labels**: refactor, predicates, simplification
- **Required Skills**: Lean 4 basics, refactoring
