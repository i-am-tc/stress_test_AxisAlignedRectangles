---
status: completed
created: 2026-02-15
started: 2026-02-15
completed: 2026-02-15
---
# Task: IndexOf Helper Lemmas

## Description
Add two helper lemmas for converting `indexOf` comparisons to `take`/`drop` membership proofs. These are infrastructure required for the degree derivation proof.

## Background
The external lemma `gx_has_degree_dominant_witness` needs to convert position (`sorted.indexOf W < sorted.indexOf S`) to degree ordering. This is done via `List.Sorted.rel_of_mem_take_of_mem_drop`, which requires `W ∈ take i` and `S ∈ drop i` proofs.

These helper lemmas bridge the gap between `indexOf` arithmetic and `take`/`drop` membership.

## Reference Documentation
**Required:**
- Design: specs/processing_order_degree/design.md (Section 5.2.2)

**Additional References:**
- Plan: specs/processing_order_degree/plan.md (Step 1)
- Context: specs/processing_order_degree/context.md (Phase 1)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add `mem_take_of_indexOf_lt` lemma with correct signature
2. Add `mem_drop_of_indexOf_eq` lemma with correct signature
3. Both lemmas use `[DecidableEq α]` typeclass (not `[BEq α]`)
4. Both lemmas require `hmem : x ∈ l` hypothesis
5. Proofs use Mathlib4 APIs: `List.mem_take`, `List.mem_drop`, `List.indexOf_lt_length`, `List.getElem_indexOf`

## Dependencies
- None (first step)

## Implementation Approach
1. Add lemmas after existing helper lemmas (around line 605 in Main.lean)
2. Use `rw [List.mem_take]` and `rw [List.mem_drop]` to unfold membership
3. Use `use` tactic to provide existence witness
4. Use `omega` for arithmetic where needed
5. Run `lake build` to verify compilation

## Acceptance Criteria

1. **Lemma Signature Correct**
   - Given the implementation is added to Main.lean
   - When checking the signature
   - Then `mem_take_of_indexOf_lt` has type `(hmem : x ∈ l) → (h : l.indexOf x < i) → x ∈ l.take i`

2. **Lemma Signature Correct**
   - Given the implementation is added to Main.lean
   - When checking the signature
   - Then `mem_drop_of_indexOf_eq` has type `(hmem : x ∈ l) → (h : l.indexOf x = i) → x ∈ l.drop i`

3. **Build Succeeds**
   - Given both lemmas are implemented
   - When running `lake build`
   - Then the build succeeds with no errors

## Metadata
- **Complexity**: Low
- **Labels**: infrastructure, helper-lemma, mathlib
- **Required Skills**: Lean 4, List API, omega tactic
