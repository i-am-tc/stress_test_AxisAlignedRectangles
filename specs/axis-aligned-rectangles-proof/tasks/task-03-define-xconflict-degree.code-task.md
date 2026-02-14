---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Define xConflictDegree

## Description
Define `xConflictDegree` that counts how many rectangles in a list do NOT x-overlap with a given rectangle. This metric drives the sorting order for the greedy algorithm.

## Background
The sorted greedy algorithm processes rectangles by descending x-conflict degree. Rectangles with many x-conflicts (rectangles they don't overlap with) need to be processed early to maintain the correctness invariant.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.2)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 3)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Define `xConflictDegree (R : AARectangle) (G : List AARectangle) : Nat`
2. Count elements `S ∈ G` where `S ≠ R ∧ ¬xOverlap R S`
3. Use `List.filter` and `List.length` for implementation

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides xOverlap)
- Task 2: Refactor lineAligned (ensures xOverlap is available)

## Implementation Approach
1. TDD: Write `#eval` tests for degree computation scenarios
2. Implement using List.filter with predicate
3. Verify correct counting behavior

## Acceptance Criteria

1. **Single Rectangle Degree Zero**
   - Given a list with one rectangle `[R]`
   - When computing `xConflictDegree R [R]`
   - Then result is `0`

2. **Two Non-Overlapping Rectangles**
   - Given two rectangles R, S that don't x-overlap
   - When computing `xConflictDegree R [R, S]`
   - Then result is `1`

3. **Two Overlapping Rectangles**
   - Given two rectangles R, S that DO x-overlap
   - When computing `xConflictDegree R [R, S]`
   - Then result is `0`

4. **Mixed List Degree**
   - Given rectangles `[R, S, T]` where R overlaps S but not T
   - When computing `xConflictDegree R [R, S, T]`
   - Then result is `1`

5. **Unit Tests Pass**
   - Given the implementation is complete
   - When running `#eval` test statements
   - Then all tests return expected values

## Metadata
- **Complexity**: Low
- **Labels**: definitions, algorithm, counting
- **Required Skills**: Lean 4, List operations
