---
status: completed
created: 2026-02-15
started: 2026-02-15
completed: 2026-02-15
---
# Task: External Degree Lemma

## Description
Implement the external API lemma `gx_has_degree_dominant_witness` that wraps the internal position lemma and converts position to degree ordering.

## Background
This is the public API that callers will use. It:
1. Creates `sorted := sortByXConflictDegree G`
2. Calls `gx_has_positioned_witness_internal` with concrete `Gy=[], Gx=[]`
3. Converts position property `sorted.indexOf W < sorted.indexOf S` to degree property `xConflictDegree W G ≥ xConflictDegree S G`

The conversion uses:
- `sortByXConflictDegree_sorted` to get sorted list
- `mem_take_of_indexOf_lt` to convert `indexOf W < i` to `W ∈ take i`
- `mem_drop_of_indexOf_eq` to convert `indexOf S = i` to `S ∈ drop i`
- `List.Sorted.rel_of_mem_take_of_mem_drop` to derive degree ordering

## Reference Documentation
**Required:**
- Design: specs/processing_order_degree/design.md (Section 5.3)

**Additional References:**
- Plan: specs/processing_order_degree/plan.md (Step 4)
- Context: specs/processing_order_degree/context.md (Phase 3)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add lemma with correct signature (4 parameters + return type)
2. Use `let sorted := sortByXConflictDegree G` for local binding
3. Derive `hSortedNodup` from `sortedNodup_of_nodup`
4. Derive `hSsorted` from `sortByXConflictDegree_mem`
5. Call internal lemma with `Gy=[], Gx=[]`
6. Convert `hWsorted` to `hWmem : W ∈ G` using `sortByXConflictDegree_mem`
7. Derive degree using helper lemmas and `rel_of_mem_take_of_mem_drop`

## Dependencies
- Task 01 (IndexOf Helper Lemmas) - REQUIRED
- Task 02 (Sort Properties) - REQUIRED
- Task 03 (Internal Position Lemma) - REQUIRED

## Implementation Approach
1. Add lemma after Task 03 lemma in Main.lean
2. Start with the let binding and basic setup
3. Call `gx_has_positioned_witness_internal` with `simpa` for hypotheses
4. Convert membership in sorted to membership in G
5. Build the degree proof step by step:
   - Let `i := sorted.indexOf S`
   - Prove `W ∈ sorted.take i` using `mem_take_of_indexOf_lt`
   - Prove `S ∈ sorted.drop i` using `mem_drop_of_indexOf_eq`
   - Apply `List.Sorted.rel_of_mem_take_of_mem_drop`
6. Run `lake build` to verify compilation

## Acceptance Criteria

1. **Correct Signature**
   - Given the lemma is implemented
   - When checking the type
   - Then signature matches: `(G : List AARectangle) → (hNodup : G.Nodup) → (S : AARectangle) → (hSinGx : S ∈ (sortedGreedy G).2) → (hSinG : S ∈ G) → ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G`

2. **Calls Internal Lemma Correctly**
   - Given valid inputs
   - When the lemma body executes
   - Then `gx_has_positioned_witness_internal` is called with `Gy=[], Gx=[]`

3. **Degree Derivation Works**
   - Given position property `sorted.indexOf W < sorted.indexOf S`
   - When building the degree proof
   - Then `xConflictDegree W G ≥ xConflictDegree S G` is derived

4. **Build Succeeds**
   - Given the lemma is implemented
   - When running `lake build`
   - Then the build succeeds with no errors

## Metadata
- **Complexity**: Medium
- **Labels**: api, wrapper, degree-conversion
- **Required Skills**: Lean 4, let bindings, degree ordering
