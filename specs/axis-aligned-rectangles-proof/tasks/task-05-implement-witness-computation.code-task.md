---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Implement Witness Computation

## Description
Implement `computeY0` and `computeX0` functions that compute the witness values y₀ and x₀ from the G_y and G_x partitions.

## Background
After partitioning rectangles, we need to construct the horizontal line at y₀ and vertical line at x₀ that will cover all rectangles. The witnesses are computed as the maximum y1 (for y₀) and maximum x1 (for x₀) values in each partition.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.3.3)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Mathlib Patterns)
- specs/axis-aligned-rectangles-proof/plan.md (Step 5)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Implement `computeY0 (G_y : List AARectangle) : ℝ`
   - Return maximum of y1 values in G_y
   - Handle empty list (return 0, though G_y is non-empty by construction)
2. Implement `computeX0 (G_x : List AARectangle) : ℝ`
   - Return maximum of x1 values in G_x
   - Handle empty list (return 0)

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides AARectangle structure access)

## Implementation Approach
1. TDD: Write `#eval` tests for witness computation
2. Implement using `List.map` and `List.maximum?`
3. Handle Option return type from maximum?

## Acceptance Criteria

1. **Single Rectangle Returns y1/x1**
   - Given list `[R]` with `R.y1 = 2`
   - When computing `computeY0 [R]`
   - Then result is `2`

2. **Multiple Rectangles Returns Maximum**
   - Given list with y1 values `[0, 2, 1]`
   - When computing `computeY0 G_y`
   - Then result is `2`

3. **Empty List Returns Zero**
   - Given empty list `[]`
   - When computing `computeY0 []`
   - Then result is `0`

4. **computeX0 Analogous Behavior**
   - Given rectangles with x1 values
   - When computing `computeX0`
   - Then returns maximum x1 or 0 for empty

5. **Unit Tests Pass**
   - Given the implementation is complete
   - When running `#eval` test statements
   - Then all tests return expected values

## Metadata
- **Complexity**: Low
- **Labels**: algorithm, witness, computation
- **Required Skills**: Lean 4, List operations, Option handling
