---
status: completed
created: 2026-02-15
started: "2026-02-15"
completed: "2026-02-15"
---
# Task: Internal Position Lemma

## Description
Implement the core induction lemma `gx_has_positioned_witness_internal` that proves the existence of a witness W with position property `sorted.indexOf W < sorted.indexOf S`.

## Background
This is the main proof of the implementation. It strengthens the existing `gx_has_witness_general` lemma by adding position tracking. The proof proceeds by induction on `sorted`:

1. **nil case**: Contradiction (S cannot be in empty list)
2. **S = head case**: Contradiction (head cannot go to Gx when Gy0 = [])
3. **S ≠ head, TRUE case**: Head goes to Gy, apply IH with `(head :: Gy) Gx`
4. **S ≠ head, FALSE case**: Head goes to Gx, apply IH with `Gy (head :: Gx)`

**CRITICAL Algorithm Semantics (Main.lean:74-78):**
- `yOverlapsAll head Gy = TRUE` → head → **Gy** (accepted)
- `yOverlapsAll head Gy = FALSE` → head → **Gx** (rejected)

## Reference Documentation
**Required:**
- Design: specs/processing_order_degree/design.md (Section 5.1)

**Additional References:**
- Plan: specs/processing_order_degree/plan.md (Step 3)
- Context: specs/processing_order_degree/context.md (Phase 2, Proof Structure)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add lemma with correct signature (7 parameters + return type)
2. Implement nil base case using `simp at hSinSorted`
3. Implement S=head case with full contradiction proof
4. Implement S≠head TRUE case with correct accumulator update `IH (head :: Gy) Gx`
5. Implement S≠head FALSE case with correct accumulator update `IH Gy (head :: Gx)`
6. Handle indexOf arithmetic using `List.indexOf_cons_ne` and `omega`

## Dependencies
- Task 01 (IndexOf Helper Lemmas) - for understanding indexOf behavior
- Task 02 (Sort Properties) - not strictly required but helpful

## Implementation Approach
1. Add lemma after `gx_has_witness_general` in Main.lean (around line 987)
2. Start with induction structure and placeholder `sorry` for each case
3. Implement nil case first (simplest)
4. Implement S=head case (contradiction via `sortedGreedyAux_gx_source`)
5. Implement S≠head cases one at a time
6. Use `simpa` for accumulator membership preservation
7. Use `omega` for index arithmetic
8. Run `lake build` after each case to catch errors early

## Acceptance Criteria

1. **Correct Signature**
   - Given the lemma is implemented
   - When checking the type
   - Then signature matches: `(sorted : List AARectangle) → (hNodup : sorted.Nodup) → (Gy Gx : List AARectangle) → (S : AARectangle) → (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2) → (hSnotInGy0 : S ∉ Gy) → (hSnotInGx0 : S ∉ Gx) → (hSinSorted : S ∈ sorted) → ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ sorted.indexOf W < sorted.indexOf S`

2. **Nil Case Handles Empty List**
   - Given `sorted = []`
   - When proving the lemma
   - Then `simp at hSinSorted` derives contradiction

3. **S=head Case Derives Contradiction**
   - Given `S = head` and `hSinGx : head ∈ Gx`
   - When the TRUE branch is taken
   - Then `sortedGreedyAux_gx_source` shows head must be in tail or Gx0, contradiction

4. **TRUE Branch Updates Correct Accumulator**
   - Given `yOverlapsAll head Gy = True`
   - When applying IH
   - Then `IH (head :: Gy) Gx S` is used (head goes to Gy)

5. **FALSE Branch Updates Correct Accumulator**
   - Given `yOverlapsAll head Gy = False`
   - When applying IH
   - Then `IH Gy (head :: Gx) S` is used (head goes to Gx)

6. **Build Succeeds**
   - Given the lemma is fully implemented
   - When running `lake build`
   - Then the build succeeds with no errors

## Metadata
- **Complexity**: High
- **Labels**: core-proof, induction, position-tracking
- **Required Skills**: Lean 4, induction tactics, omega, simpa
