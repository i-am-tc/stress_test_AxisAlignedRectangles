# Implementation Context: Axis-Aligned Rectangles Proof

## Overview

This document provides implementation context for the Builder phase. The design is approved (v5) and ready for implementation.

## Design Summary

**Goal**: Complete 3 remaining `sorry` statements in Main.lean to finish the proof.

**Sorries**:
1. **Line 477, 503** (Sorry #1): `sortedGreedyAux_sorted_disjoint` - needs BEq instance
2. **Line 596** (Sorry #2): `gx_has_witness_general` - incomplete case analysis
3. **Lines 720, 723** (Sorry #3): `Gx_xOverlap` - main blocker, needs infrastructure

## Implementation Order (from design.md)

### Phase 1: Fix Sorry #1 (30 min)
Add `deriving BEq, DecidableEq` to AARectangle at line 4.

```lean
structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2
  deriving BEq, DecidableEq
```

Then use `List.inter_eq_nil_iff_forall_not_mem` at lines 477 and 503.

### Phase 2: Fix Sorry #2 (1 hour)
Replace the `all_goals` tactic at line 596 with explicit case handling per design.

### Phase 3: Infrastructure for Sorry #3 (9-11 hours)
Add the following lemmas in order:

#### Step 3.0: Baby Lemmas (30 min)
Add after line 220 (after existing baby lemmas):
```lean
lemma ne_of_not_xOverlap (R S : AARectangle) (h : ¬xOverlap R S) : R ≠ S
lemma ne_of_not_yOverlap (R S : AARectangle) (h : ¬yOverlap R S) : R ≠ S
lemma ne_of_xOverlap_not_xOverlap (R S T : AARectangle) 
    (hxRT : xOverlap R T) (hnRS : ¬xOverlap R S) : S ≠ T
```

**Note**: `xOverlap_self` and `yOverlap_self` already exist at lines 218 and 209.

#### Step 3.0b: Membership Conversion (30 min)
Add after baby lemmas:
```lean
lemma sortedGreedy_perm (G : List AARectangle) : 
    (sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G

lemma sortedGreedy_mem_of_mem_partition (G : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedy G).1 ∨ R ∈ (sortedGreedy G).2) :
    R ∈ G
```

#### Step 3.1: processing_order_degree (1-2 hrs)
```lean
lemma processing_order_degree (G : List AARectangle) (T S : AARectangle)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinG : T ∈ G) (hSinG : S ∈ G) :
    xConflictDegree T G ≥ xConflictDegree S G
```

#### Step 3.2: xConflict_degree_from_conflicts (1 hr)
```lean
lemma xConflict_degree_from_conflicts (G : List AARectangle) (S R T : AARectangle)
    (hSinG : S ∈ G) (hRinG : R ∈ G) (hTinG : T ∈ G)
    (hnRS : ¬xOverlap R S) (hnTS : ¬xOverlap T S)
    (hneq : R ≠ T) :
    xConflictDegree S G ≥ 2
```

#### Step 3.3: S_goes_to_Gy_when_T_blocks_R (2-3 hrs)
Main contradiction lemma for Case A1.

#### Step 3.4: R_goes_to_Gy_when_U_blocks_S (1-2 hrs)
Symmetric version for Case B1.

#### Step 3.5: higher_degree_rects_to_Gy (2-3 hrs)
Case A2/B2 contradiction.

#### Step 3.5b: shared_blocker_goes_to_Gy (1-2 hrs)
T=U case (simpler proof).

#### Step 3.6: spanning_blockers_processed_after (1-2 hrs)
Degree comparison for spanning blockers.

### Phase 4: Complete Gx_xOverlap (1-2 hours)
Replace the `sorry` at lines 720, 723 with the complete proof from design.md (lines 382-483).

## Key Integration Points

### AARectangle Structure (Main.lean:4-10)
- Add `deriving BEq, DecidableEq` for Sorry #1

### Existing Baby Lemmas (Main.lean:209-219)
- `yOverlap_self` exists - reuse
- `xOverlap_self` exists - reuse
- Add new baby lemmas after line 220

### Existing Infrastructure (reuse)
- `Gy_yOverlap` (line 258) - Gy is y-conflict-free
- `gx_has_y_witness` (line 638) - witness extraction
- `gx_mem_of_input` (line 358) - membership conversion
- `gx_pair_yOverlap_of_not_xOverlap` (line 685) - lineAligned application
- `four_rect_structure` (line 89) - geometric case analysis
- `lineAligned_symm` (line 365) - symmetry
- `sortByXConflictDegree_mem` (line 344) - sorting preserves membership

## Coding Conventions

1. **Noncomputable**: All recursive algorithms use `open scoped Classical` + `noncomputable`
2. **Proof style**: `unfold`, `simp`, `cases`, `rcases`, `induction`, `linarith`
3. **Naming**: `*_self`, `*_symm`, `*_mem`, `*_source` patterns
4. **Induction pattern**: `induction sorted generalizing Gy Gx`

## Constraints

- **No `classical` tactic** (use `open scoped Classical` for noncomputable only)
- **No new axioms**
- **Baby lemmas approach** for complex proofs
- Build must succeed with 0 sorries

## Verification

```bash
lake build  # Must succeed with 0 warnings about 'sorry'
```

## Risk Mitigation

| Risk | Mitigation |
|------|------------|
| BEq breaks existing code | Test build immediately after adding |
| Witness case analysis incomplete | Add explicit case handling |
| Infrastructure lemmas hard to prove | Build incrementally with baby lemmas |

## Files to Modify

1. **Main.lean** - All changes in this file
   - Line 4-10: Add deriving clause
   - Line 220+: Add baby lemmas
   - Line 477, 503: Fix disjointness proof
   - Line 596: Fix case analysis
   - After line 725: Add infrastructure lemmas
   - Lines 720, 723: Complete Gx_xOverlap proof

## Research Files

- `research/existing-patterns.md` - Coding conventions and proof patterns
- `research/technologies.md` - Libraries, dependencies, tools
- `research/broken-windows.md` - Low-risk improvements (optional)
