---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Complete Gx_xOverlap Main Theorem

## Description
Implement the main proof of Gx_xOverlap theorem at lines 720 and 723, using all infrastructure lemmas to prove that all pairs in Gx have xOverlap.

## Background
This is the final sorry fix. The proof uses:
- Case R = S: xOverlap_self
- Case ¬xOverlap R S: Get witnesses T, U from Gy, handle T=U and T≠U cases with the infrastructure lemmas

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Phase 4, lines 382-483)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 4)
- Main.lean lines 720, 723 (current sorries)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Complete the proof at lines 720 and 723
2. Use correct lemma calls:
   - `shared_blocker_goes_to_Gy` for T=U case
   - `spanning_blockers_processed_after` + `higher_degree_rects_to_Gy` for T≠U spanning case
   - `S_goes_to_Gy_when_T_blocks_R` for Subcase A1
   - `R_goes_to_Gy_when_U_blocks_S` for Subcase B1
3. Convert partition membership to original membership using `sortedGreedy_mem_of_mem_partition`
4. Use `ne_of_xOverlap_not_xOverlap` for S≠T derivation

## Dependencies
- task-04-membership-conversion
- task-07-s-goes-to-gy
- task-08-r-goes-to-gy
- task-09-higher-degree-to-gy
- task-10-shared-blocker
- task-11-spanning-blockers

## Implementation Approach
1. Case R = S: Use xOverlap_self
2. Case ¬xOverlap R S:
   a. Get witnesses T, U
   b. Handle T = U with shared_blocker_goes_to_Gy
   c. Handle T ≠ U with four_rect_structure:
      - Case A (¬yOverlap R U): Subcase A1 or A2
      - Case B (¬yOverlap S T): Subcase B1 or B2
3. Verify `lake build` shows 0 sorries

## Acceptance Criteria

1. **R = S Case**
   - Given R = S
   - When proving
   - Then xOverlap R R via xOverlap_self

2. **T = U Case**
   - Given T = U (shared blocker)
   - When using shared_blocker_goes_to_Gy
   - Then contradiction derived

3. **T ≠ U Case**
   - Given T ≠ U
   - When handling four_rect_structure cases
   - Then each subcase reaches contradiction via correct lemma

4. **Build Verification**
   - Given proof complete
   - When running `lake build`
   - Then 0 sorries in output

## Metadata
- **Complexity**: High
- **Labels**: main-theorem, integration, final-proof
- **Required Skills**: Lean 4, proof integration
