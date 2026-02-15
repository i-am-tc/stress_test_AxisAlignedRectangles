---
status: completed
created: 2026-02-15
started: 2026-02-15
completed: 2026-02-15
---
# Task: Sort Properties Lemmas

## Description
Add two lemmas proving properties of `sortByXConflictDegree`: that it preserves nodup and produces a list sorted by descending xConflictDegree.

## Background
The external lemma `gx_has_degree_dominant_witness` needs to use the fact that `sortByXConflictDegree G` is sorted by descending degree to derive that earlier elements have higher-or-equal degree than later elements.

`sortByXConflictDegree` is defined as `insertionSort` over the degree comparison.

## Reference Documentation
**Required:**
- Design: specs/processing_order_degree/design.md (Section 5.2.1)

**Additional References:**
- Plan: specs/processing_order_degree/plan.md (Step 2)
- Context: specs/processing_order_degree/context.md (Phase 1)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add `sortedNodup_of_nodup` lemma proving `(sortByXConflictDegree G).Nodup` from `G.Nodup`
2. Add `sortByXConflictDegree_sorted` lemma proving the list is sorted by descending degree
3. Use `List.nodup_insertionSort` and `List.sorted_insertionSort` from Mathlib
4. Handle typeclass instances for `DecidableRel`, `IsTotal`, `IsTrans` if needed

## Dependencies
- Task 01 (IndexOf Helper Lemmas) - optional dependency, can be done in parallel

## Implementation Approach
1. Add lemmas after Task 01 lemmas in Main.lean
2. Unfold `sortByXConflictDegree` to reveal `insertionSort`
3. Apply Mathlib lemmas directly
4. If instance synthesis fails, provide explicit instances for the ordering relation
5. Run `lake build` to verify compilation

## Acceptance Criteria

1. **sortedNodup_of_nodup Proven**
   - Given `G : List AARectangle` and `hNodup : G.Nodup`
   - When calling `sortedNodup_of_nodup G hNodup`
   - Then the result proves `(sortByXConflictDegree G).Nodup`

2. **sortByXConflictDegree_sorted Proven**
   - Given `G : List AARectangle`
   - When calling `sortByXConflictDegree_sorted G`
   - Then the result proves `List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) (sortByXConflictDegree G)`

3. **Build Succeeds**
   - Given both lemmas are implemented
   - When running `lake build`
   - Then the build succeeds with no errors

## Metadata
- **Complexity**: Low
- **Labels**: infrastructure, sorting, mathlib
- **Required Skills**: Lean 4, insertionSort, typeclass instances
