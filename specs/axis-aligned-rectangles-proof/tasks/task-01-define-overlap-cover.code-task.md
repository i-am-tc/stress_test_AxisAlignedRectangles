---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Define Overlap and Cover Predicates

## Description
Define the core predicates `yOverlap`, `xOverlap`, `yCover`, and `xCover` that express geometric relationships between rectangles and lines.

## Background
The existing code has `AARectangle` structure but lacks abstract overlap predicates. The `lineAligned` definition embeds overlap conditions directly. We need clean abstractions that will be reused throughout the proof.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.2)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 1)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Define `yOverlap (R S : AARectangle) : Prop` as `R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2`
2. Define `xOverlap (R S : AARectangle) : Prop` as `R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2`
3. Define `yCover (y₀ : ℝ) (R : AARectangle) : Prop` as `R.y1 ≤ y₀ ∧ y₀ ≤ R.y2`
4. Define `xCover (x₀ : ℝ) (R : AARectangle) : Prop` as `R.x1 ≤ x₀ ∧ x₀ ≤ R.x2`

## Dependencies
- None (first task)

## Implementation Approach
1. TDD: Write `#eval` test cases for basic overlap scenarios
2. Implement minimal definitions to pass tests
3. Verify definitions match expected boolean results

## Acceptance Criteria

1. **yOverlap Test Passes**
   - Given rectangles `⟨0,2,0,2⟩` and `⟨0,2,1,3⟩` (overlapping y-intervals [1,2])
   - When evaluating `yOverlap`
   - Then result is `true`

2. **yOverlap Disjoint Test Passes**
   - Given rectangles `⟨0,2,0,2⟩` and `⟨0,2,3,5⟩` (disjoint y-intervals)
   - When evaluating `yOverlap`
   - Then result is `false`

3. **xOverlap Test Passes**
   - Given rectangles `⟨0,2,0,2⟩` and `⟨1,3,0,2⟩` (overlapping x-intervals [1,2])
   - When evaluating `xOverlap`
   - Then result is `true`

4. **xCover Test Passes**
   - Given `y₀ = 1.5` and rectangle `⟨0,2,1,2⟩`
   - When evaluating `yCover y₀ R`
   - Then result is `true`

5. **Unit Tests Pass**
   - Given the implementation is complete
   - When running `#eval` test statements
   - Then all tests return expected values

## Metadata
- **Complexity**: Low
- **Labels**: definitions, predicates, geometry
- **Required Skills**: Lean 4 basics, Prop definitions
