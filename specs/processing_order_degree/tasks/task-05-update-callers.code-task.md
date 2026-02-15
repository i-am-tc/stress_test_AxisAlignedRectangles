---
status: completed
created: 2026-02-15
started: 2026-02-15
completed: 2026-02-15
---
# Task: Update Caller Lemmas

## Description
Update the 6 caller lemmas to use the new `gx_has_degree_dominant_witness` lemma instead of the old unsound pattern.

## Background
The old pattern was unsound because callers could pass any W ∈ Gy as the witness parameter. The new pattern uses an existential to bind the witness inside the lemma.

**Old Pattern (UNSOUND):**
```lean
have hWdeg := processing_order_degree G hNodup W R hWinGy hRinGx hWinG hRinG hWitness
```

**New Pattern (SOUND):**
```lean
obtain ⟨W, hWinGy, hWinG, hWitness, hWdeg⟩ := 
  gx_has_degree_dominant_witness G hNodup R hRinGx hRinG
```

## Reference Documentation
**Required:**
- Design: specs/processing_order_degree/design.md (Section 7)

**Additional References:**
- Plan: specs/processing_order_degree/plan.md (Step 5)
- Context: specs/processing_order_degree/context.md (Phase 4)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Update `processing_order_degree` at line 292
2. Update `S_goes_to_Gy_when_T_blocks_R` at line 718
3. Update `R_goes_to_Gy_when_U_blocks_S` at line 752
4. Update `higher_degree_rects_to_Gy` at line 905
5. Update `shared_blocker_goes_to_Gy` at line 948
6. Update `gy_blocker_processed_before` at line 1067

Each update:
- Remove the sorry
- Replace old pattern with new existential pattern
- Ensure all subsequent code using W works with the new binding

## Dependencies
- Task 04 (External Degree Lemma) - REQUIRED

## Implementation Approach
1. Read each caller lemma to understand its current structure
2. For each caller, identify the old pattern and replace with new pattern
3. The `obtain` syntax binds W, hWinGy, hWinG, hWitness, hWdeg
4. Adjust any subsequent code that uses the old variable names
5. Run `lake build` after each update to catch errors early
6. Proceed in order from line 292 to 1067

## Acceptance Criteria

1. **processing_order_degree Updated**
   - Given the lemma at line 292
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

2. **S_goes_to_Gy_when_T_blocks_R Updated**
   - Given the lemma at line 718
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

3. **R_goes_to_Gy_when_U_blocks_S Updated**
   - Given the lemma at line 752
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

4. **higher_degree_rects_to_Gy Updated**
   - Given the lemma at line 905
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

5. **shared_blocker_goes_to_Gy Updated**
   - Given the lemma at line 948
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

6. **gy_blocker_processed_before Updated**
   - Given the lemma at line 1067
   - When updated to use new pattern
   - Then the sorry is removed and build succeeds

7. **Build Succeeds**
   - Given all callers are updated
   - When running `lake build`
   - Then the build succeeds with no errors

## Metadata
- **Complexity**: Medium
- **Labels**: refactoring, caller-update, existential-pattern
- **Required Skills**: Lean 4, obtain syntax, proof maintenance
