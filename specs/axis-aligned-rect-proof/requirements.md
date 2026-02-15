# Requirements: Axis-Aligned Rectangles Proof

## Objective
Complete the Lean 4 proof that axis-aligned rectangles can be 2-colored so that no two x-overlapping or y-overlapping rectangles share a color.

## Strategy
**Push through with sorted greedy approach** (already 95% complete)

## Finalized Proof Strategy for Gx_xOverlap (v2 - Processing Order)

### The Contradiction Mechanism (CORRECTED)

**Key Discovery**: The contradiction is NOT about degree monotonicity + spanning geometry. It's about **processing order + membership logic**.

1. **Witness Existence**: Every Gx rect R has a Gy blocker T with ¬yOverlap R T
2. **LineAligned Implies**: ¬yOverlap R T → xOverlap R T
3. **Four Rectangle Structure**: For R, S ∈ Gx with blockers T, U ∈ Gy, we have ¬yOverlap R U ∨ ¬yOverlap S T
4. **Processing Order Contradiction**: In case ¬yOverlap R U:
   - U spans R and S in x (xOverlap R U, xOverlap S U)
   - S has x-conflicts with both R and T (from ¬xOverlap S T)
   - T ∈ Gy was processed before S (higher degree)
   - When S is processed: T ∈ Gy and S y-overlaps T
   - **Therefore S should go to Gy, not Gx! CONTRADICTION**

### Key Lemma: S_goes_to_Gy_when_T_blocks_R

```lean
lemma S_goes_to_Gy_when_T_blocks_R (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S T : AARectangle) 
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S) (hnST : ¬xOverlap S T) (hnRT : ¬yOverlap R T) :
    False := by
  -- From ¬xOverlap S T + lineAligned: yOverlap S T
  -- S has deg ≥ 2 (conflicts with R and T)
  -- T processed before S (T ∈ G_y, higher degree)
  -- When S processed: T ∈ accumulator, S y-overlaps T
  -- S should go to G_y, not G_x
  -- Contradiction with hSinGx
  sorry
```

## Remaining Work

### Sorry #1: sortedGreedyAux_sorted_disjoint (line 477)
- **Difficulty**: Easy
- **Need**: `BEq AARectangle` instance for list intersection
- **Approach**: Derive BEq, use list lemmas

### Sorry #2: gx_has_witness_general (line 566)
- **Difficulty**: Medium
- **Type**: Witness lemma case analysis
- **Approach**: Careful induction tracking

### Sorry #3: Gx_xOverlap (lines 697, 720, 723) - MAIN BLOCKER
- **Difficulty**: Hard (requires infrastructure)
- **Goal**: Prove Gx from sortedGreedy is x-conflict-free
- **Key infrastructure**:
  1. `gx_has_y_witness` - already exists (every Gx rect has Gy blocker)
  2. `Gy_yOverlap` - already exists (Gy is y-conflict-free)
  3. `four_rect_structure` - already exists (geometric case analysis)
  4. `S_goes_to_Gy_when_T_blocks_R` - **NEW, needs proof**

## Infrastructure Requirements (UPDATED)

### Lemma 1: S_goes_to_Gy_when_T_blocks_R (3-4 hrs)
**Purpose**: Prove that if S has high degree and y-overlaps T∈Gy, S must be in Gy.

**Proof approach**:
1. From ¬xOverlap S T + lineAligned: yOverlap S T
2. Show S has degree ≥ 2 (conflicts with R and T in x)
3. T ∈ Gy means T was processed before S
4. When S is processed, T is in the Gy accumulator
5. S y-overlaps T, so S can join Gy
6. But hSinGx says S ∈ Gx → contradiction

### Lemma 2: processing_order_degree (1-2 hrs)
**Purpose**: If T ∈ Gy and S ∈ Gx, then T was processed before S.

**Proof approach**: Sorting is descending by xConflictDegree, so earlier elements have ≥ degree.

### Lemma 3: xConflict_degree_from_conflicts (1 hr)
**Purpose**: If S conflicts with R and T in x, then xConflictDegree S G ≥ 2.

### Lemma 4: spanning_blockers_processed_after (1-2 hrs) - NEW from Q18
**Purpose**: When T and U span BOTH R.x and S.x, they have LOWER degree than R and S.

```lean
lemma spanning_blockers_processed_after (G : List AARectangle) (hNodup : G.Nodup)
    (R S T U : AARectangle) 
    (hRS : ¬xOverlap R S)
    (hxRT : xOverlap R T) (hxST : xOverlap S T)
    (hxRU : xOverlap R U) (hxSU : xOverlap S U)
    (hneq : R ≠ S ∧ R ≠ T ∧ R ≠ U ∧ S ≠ T ∧ S ≠ U ∧ T ≠ U) :
    xConflictDegree T G < xConflictDegree R G ∧
    xConflictDegree U G < xConflictDegree S G := by
  -- T has 0 local x-conflicts (spans both R and S)
  -- U has 0 local x-conflicts (spans both R and S)
  -- R and S have ≥1 conflict each (with each other)
  sorry
```

**Proof approach**:
- Count conflicts within {R, S, T, U}
- T overlaps R, S, U in x → 0 conflicts
- U overlaps R, S, T in x → 0 conflicts
- R conflicts with S → ≥1 conflict
- S conflicts with R → ≥1 conflict

## Complete Proof Structure (v3 - After Q18)

### Case A: ¬yOverlap R U (U spans R and S)

**Subcase A1: ¬xOverlap S T**
- yOverlap S T (lineAligned)
- S has degree ≥2 (conflicts with R and T)
- Use `S_goes_to_Gy_when_T_blocks_R`

**Subcase A2: xOverlap S T**
- T also spans R and S (xOverlap R T, xOverlap S T)
- T and U have degree 0 locally
- R and S have degree ≥1 (conflict with each other)
- **R and S processed FIRST** → Gy empty → both join Gy
- **Contradicts R, S ∈ Gx**

Use `spanning_blockers_processed_after` to prove R and S have higher degree.

### Case B: ¬yOverlap S T (symmetric)
- Same structure with (R,T) and (S,U) swapped
- Same lemmas apply

## Constraints
- Using Lean 4 with mathlib
- No `classical` tactic (performance issues)
- No new axioms (constructive methods)
- Make baby lemmas for proof complexity

## Success Criteria
- Build succeeds with 0 sorries
- Main theorem compiles completely
- All lemmas properly proven

## Estimated Effort
- Infrastructure: 5-7 hours
- Verification: 1 hour
- **Total: 6-8 hours**

## Infrastructure Requirements (v3 - After Q19-Q21)

### Baby Lemmas (30 min)

```lean
lemma xOverlap_self (R : AARectangle) : xOverlap R R
lemma yOverlap_self (R : AARectangle) : yOverlap R R
lemma ne_of_not_xOverlap (R S : AARectangle) (h : ¬xOverlap R S) : R ≠ S
lemma ne_of_not_yOverlap (R S : AARectangle) (h : ¬yOverlap R S) : R ≠ S
```

### Lemma 1: S_goes_to_Gy_when_T_blocks_R (2-3 hrs)
**Purpose**: Prove that if S has high degree and y-overlaps T∈Gy, S must be in Gy.

```lean
lemma S_goes_to_Gy_when_T_blocks_R (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S T : AARectangle) 
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S) (hnST : ¬xOverlap S T) (hnRT : ¬yOverlap R T) :
    False
```

### Lemma 2: R_goes_to_Gy_when_U_blocks_S (1-2 hrs) - SYMMETRIC
**Purpose**: Symmetric version for Case B.

```lean
lemma R_goes_to_Gy_when_U_blocks_S (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S U : AARectangle) 
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hUinGy : U ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S) (hnRU : ¬xOverlap R U) (hnSU : ¬yOverlap S U) :
    False
```

**Note**: Can derive from Lemma 1 by swapping R↔S, T↔U, but explicit lemma is clearer.

### Lemma 3: higher_degree_rects_to_Gy (2-3 hrs) - NEW
**Purpose**: When R has higher degree than all Gy blockers, R should be in Gy.

```lean
lemma higher_degree_rects_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
    (R S T U : AARectangle)
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1) (hUinGy : U ∈ (sortedGreedy G).1)
    (hdeg : xConflictDegree T G < xConflictDegree R G)
    (hyRS : yOverlap R S) :
    False
```

**Proof approach**:
1. T ∈ Gy is a witness for R (¬yOverlap R T)
2. T has LOWER degree than R (from hdeg)
3. T is processed AFTER R
4. When R is processed, T is NOT in Gy yet
5. T couldn't block R at processing time
6. R wasn't blocked → R ∈ Gy → Contradiction!

### Lemma 4: processing_order_degree (1-2 hrs)
**Purpose**: If T ∈ Gy and S ∈ Gx, then T was processed before S.

### Lemma 5: xConflict_degree_from_conflicts (1 hr)
**Purpose**: If S conflicts with R and T in x, then xConflictDegree S G ≥ 2.

### Lemma 6: spanning_blockers_processed_after (1-2 hrs)
**Purpose**: When T and U span BOTH R.x and S.x, they have LOWER degree than R and S.

```lean
lemma spanning_blockers_processed_after (G : List AARectangle) (hNodup : G.Nodup)
    (R S T U : AARectangle) 
    (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G) (hUinG : U ∈ G)
    (hRS : ¬xOverlap R S)
    (hxRT : xOverlap R T) (hxST : xOverlap S T)
    (hxRU : xOverlap R U) (hxSU : xOverlap S U)
    (hneq : R ≠ S ∧ R ≠ T ∧ R ≠ U ∧ S ≠ T ∧ S ≠ U ∧ T ≠ U) :
    xConflictDegree T G < xConflictDegree R G ∧
    xConflictDegree U G < xConflictDegree S G
```

**Note**: `hneq` derived using `ne_of_not_xOverlap` and `ne_of_not_yOverlap`.

## Confidence
85% (proof structure is clear, all infrastructure lemmas now specified)

## Infrastructure Requirements (v4 - After Q22-Q23)

### Q22: Membership Type Conversion

**Problem**: Infrastructure lemmas expect `R ∈ G` but we have `R ∈ (sortedGreedy G).2`.

**Solution**: Add membership conversion lemma:

```lean
lemma sortedGreedy_perm (G : List AARectangle) : 
    (sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G := by
  sorry

lemma sortedGreedy_mem_of_mem_partition (G : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedy G).1 ∨ R ∈ (sortedGreedy G).2) :
    R ∈ G := by
  have hperm := sortedGreedy_perm G
  cases hR with
  | inl hGy => exact Perm.mem_iff_of_perm hperm (mem_append_left _ hGy)
  | inr hGx => exact Perm.mem_iff_of_perm hperm (mem_append_right _ hGx)
```

**Usage**: Convert partition membership before calling infrastructure lemmas.

### Q23: Shared Blocker Case (T = U)

**Problem**: `spanning_blockers_processed_after` requires T ≠ U, but T and U could be the same.

**Solution**: Handle T = U as a separate case with simpler proof:

```lean
lemma shared_blocker_goes_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S T : AARectangle)
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hRS : ¬xOverlap R S)
    (hRT : ¬yOverlap R T) (hST : ¬yOverlap S T) :  -- T blocks BOTH
    False
```

**Proof approach**:
1. T spans both R and S in x (from lineAligned: ¬yOverlap → xOverlap)
2. T has degree 0 locally (spans both, no x-conflicts)
3. R has degree ≥1 (conflicts with S via ¬xOverlap R S)
4. R processed BEFORE T (higher degree)
5. Gy empty when R processed → R ∈ Gy
6. Contradiction with R ∈ Gx

**Phase 4 structure**: Check T = U first, then proceed with T ≠ U case.

### Updated Infrastructure List (v4)

1. **Baby Lemmas** (30 min):
   - `xOverlap_self`, `yOverlap_self`
   - `ne_of_not_xOverlap`, `ne_of_not_yOverlap`

2. **Membership Conversion** (30 min):
   - `sortedGreedy_perm`
   - `sortedGreedy_mem_of_mem_partition`

3. **Processing Order Lemmas** (4-6 hrs):
   - `processing_order_degree`
   - `xConflict_degree_from_conflicts`
   - `S_goes_to_Gy_when_T_blocks_R`
   - `R_goes_to_Gy_when_U_blocks_S` (symmetric)
   - `higher_degree_rects_to_Gy`
   - `shared_blocker_goes_to_Gy`
   - `spanning_blockers_processed_after`

### Estimated Timeline (Updated)

| Phase | Task | Duration |
|-------|------|----------|
| 1 | Fix Sorry #1 (BEq + disjoint) | 30 min |
| 2 | Fix Sorry #2 (witness cases) | 1 hour |
| 3.0 | Baby lemmas | 30 min |
| 3.0b | Membership conversion lemmas | 30 min |
| 3.1-3.7 | Infrastructure lemmas | 5-7 hours |
| 4 | Gx_xOverlap main proof | 1-2 hours |
| 5 | Verification & cleanup | 1 hour |
| **Total** | | **9-13 hours** |

## Infrastructure Requirements (v5 - FINAL)

### Complete Infrastructure List

1. **Baby Lemmas** (30 min):
   - `xOverlap_self`, `yOverlap_self`
   - `ne_of_not_xOverlap`, `ne_of_not_yOverlap`
   - `ne_of_xOverlap_not_xOverlap`

2. **Membership Conversion** (30 min):
   - `sortedGreedy_perm`
   - `sortedGreedy_mem_of_mem_partition`

3. **Processing Order Lemmas** (5-7 hrs):
   - `processing_order_degree`
   - `xConflict_degree_from_conflicts`
   - `S_goes_to_Gy_when_T_blocks_R`
   - `R_goes_to_Gy_when_U_blocks_S` (symmetric)
   - `higher_degree_rects_to_Gy`
   - `shared_blocker_goes_to_Gy`
   - `spanning_blockers_processed_after`

### Key Proof Structure (v5)

1. **T=U case first**: Use `shared_blocker_goes_to_Gy` (simpler proof)
2. **T≠U case**: Use full infrastructure with membership conversion
3. **Inequality derivations**: Use `ne_of_xOverlap_not_xOverlap` for S≠T

## Confidence
90% (all code bugs fixed, T=U case handled, membership conversion added)
