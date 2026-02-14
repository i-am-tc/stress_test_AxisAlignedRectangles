---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Prove Interval Spanning Lemmas

## Description
Prove two lemmas about interval spanning: `interval_spanning` (if X overlaps disjoint A and B, it spans the gap) and `spanning_intervals_overlap` (two spanning intervals must overlap).

## Background
These lemmas support the geometric reasoning needed to prove G_x correctness. They establish that certain interval structures force overlap relationships.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.1)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Baby Lemmas Required)
- specs/axis-aligned-rectangles-proof/plan.md (Step 8)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Define or use an `Interval` type (may need to define as `Prod ℝ ℝ` or use x/y intervals from rectangles)
2. Prove `interval_spanning`: If X overlaps both A and B, and A and B are disjoint, then X spans the gap between them
3. Prove `spanning_intervals_overlap`: If X and Y both span the gap between disjoint A and B, then X and Y overlap

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides overlap concepts)
- Task 6: Prove Basic Baby Lemmas (provides basic proof patterns)

## Implementation Approach
1. TDD: Write `example` proofs for interval scenarios
2. Define interval overlap predicate if needed
3. Prove spanning lemmas using ordering
4. Verify examples compile without sorry

## Acceptance Criteria

1. **interval_spanning Proves**
   - Given X overlaps A, X overlaps B, and A disjoint from B
   - When proving X spans gap
   - Then proof completes without sorry

2. **spanning_intervals_overlap Proves**
   - Given X and Y both span gap between A and B
   - When proving X overlaps Y
   - Then proof completes without sorry

3. **Example Proofs Compile**
   - Given interval examples
   - When compiling
   - Then compile without sorry

4. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

## Metadata
- **Complexity**: Medium
- **Labels**: proof, lemmas, intervals, geometry
- **Required Skills**: Lean 4 proofs, interval reasoning
