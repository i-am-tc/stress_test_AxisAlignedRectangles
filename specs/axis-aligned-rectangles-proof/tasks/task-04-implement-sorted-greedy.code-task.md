---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Implement sortedGreedy Algorithm

## Description
Implement the core sorted greedy partitioning algorithm that divides rectangles into G_y (y-coverable) and G_x (x-coverable) partitions.

## Background
The algorithm sorts rectangles by descending x-conflict degree, then greedily assigns each rectangle to G_y if it y-overlaps with all existing G_y elements, otherwise to G_x. This is the constructive core of the proof.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Sections 4.3.1, 4.3.2)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 4)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Implement `sortByXConflictDegree (G : List AARectangle) : List AARectangle`
   - Sort by descending x-conflict degree
   - Use `Array.sortOn` with negated degree
2. Implement `sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle`
   - Returns `(G_y, G_x)` partition
   - Greedy: add to G_y if y-overlaps with all existing G_y

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides yOverlap)
- Task 3: Define xConflictDegree (provides degree computation)

## Implementation Approach
1. TDD: Write tests for sorting and partitioning behavior
2. Implement sortByXConflictDegree using Array.sortOn
3. Implement greedy partition with recursive helper
4. Verify partition correctness

## Acceptance Criteria

1. **All-y-overlapping Returns Single Partition**
   - Given list where all pairs y-overlap
   - When running `sortedGreedy G`
   - Then result is `(G, [])`

2. **Empty List Returns Empty Partitions**
   - Given empty list `[]`
   - When running `sortedGreedy []`
   - Then result is `([], [])`

3. **Mixed List Produces Valid Partition**
   - Given mixed rectangles
   - When running `sortedGreedy G`
   - Then `G_y` and `G_x` partition `G` (all elements accounted for)

4. **G_y Maintains y-conflict-free Property**
   - Given the partition result
   - When checking any two elements of `G_y`
   - Then they y-overlap

5. **Sorting Order Correct**
   - Given mixed x-conflict degrees
   - When checking `sortByXConflictDegree G`
   - Then output is in descending degree order

6. **Unit Tests Pass**
   - Given the implementation is complete
   - When running `#eval` and integration tests
   - Then all tests pass

## Metadata
- **Complexity**: Medium
- **Labels**: algorithm, sorting, partitioning
- **Required Skills**: Lean 4, recursive functions, Array operations
