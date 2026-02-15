# Implementation Plan: Axis-Aligned Rectangles Proof

## Overview

This plan implements the v5 design to complete the 3 remaining `sorry` statements in Main.lean.

**Goal**: `lake build` succeeds with 0 sorries

**Total Estimate**: 14-20 hours

---

## Test Strategy

### Unit Tests (via Lean type checker)

Each lemma is "tested" when Lean accepts the proof. No separate test framework needed.

| Lemma | Type Signature | Test = Type Check |
|-------|---------------|-------------------|
| `ne_of_not_xOverlap` | `¬xOverlap R S → R ≠ S` | Lean accepts proof |
| `ne_of_not_yOverlap` | `¬yOverlap R S → R ≠ S` | Lean accepts proof |
| `ne_of_xOverlap_not_xOverlap` | `xOverlap R T → ¬xOverlap R S → S ≠ T` | Lean accepts proof |
| `sortedGreedy_perm` | `(sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G` | Lean accepts proof |
| `sortedGreedy_mem_of_mem_partition` | `R ∈ partition → R ∈ G` | Lean accepts proof |
| `processing_order_degree` | `T ∈ Gy → S ∈ Gx → deg T ≥ deg S` | Lean accepts proof |
| `xConflict_degree_from_conflicts` | `conflicts ≥ 2 → degree ≥ 2` | Lean accepts proof |
| `S_goes_to_Gy_when_T_blocks_R` | `constraints → False` | Lean accepts proof |
| `R_goes_to_Gy_when_U_blocks_S` | `constraints → False` | Lean accepts proof |
| `higher_degree_rects_to_Gy` | `constraints → False` | Lean accepts proof |
| `shared_blocker_goes_to_Gy` | `constraints → False` | Lean accepts proof |
| `spanning_blockers_processed_after` | `spanning → degree ordering` | Lean accepts proof |

### Integration Tests (lemmas compose)

| Test | Success Criterion |
|------|-------------------|
| Gx_xOverlap compiles | All infrastructure lemmas integrate correctly |
| Gy_yOverlap still works | No regressions from BEq addition |
| gx_has_y_witness still works | No regressions from witness fix |

### E2E Test Scenario (Manual Verification by Validator)

**Scenario**: Verify complete proof compiles

**Steps**:
1. Run `lake build` in project root
2. Check output for "0 errors, 0 warnings"
3. Verify no `sorry` warnings in build output
4. Confirm main theorem `exists_two_lines_covering` has no sorry

**Expected Outcome**:
```
[996/996] Build completed successfully.
No warnings about 'sorry'.
```

---

## Implementation Steps

### Phase 1: Add BEq Instance (30 min)

**Step 1.1**: Add deriving clause to AARectangle

- **Files**: Main.lean lines 4-10
- **Change**: Add `deriving BEq, DecidableEq` to structure
- **Test**: `lake build` should still compile (may have same sorries)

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

**Demo**: Build succeeds, BEq derivable for list operations

---

**Step 1.2**: Fix disjointness at line 477

- **Files**: Main.lean line 477
- **Goal**: Prove `(head :: Gy0) ∩ Gx0 = []`
- **Approach**: 
  ```lean
  have hDisj : (head :: Gy0) ∩ Gx0 = [] := by
    rw [List.inter_cons]
    simp only [List.mem_inter, and_false, false_and, or_false]
    exact ⟨hHeadNotInGx0, hGy0Gx0⟩
  exact hDisj
  ```
- **Test**: `lake build` shows 4 remaining sorries (503, 596, 720, 723)

**Demo**: First sorry eliminated

---

**Step 1.3**: Fix disjointness at line 503

- **Files**: Main.lean line 503
- **Goal**: Prove `Gy0 ∩ (head :: Gx0) = []`
- **Approach**: Symmetric to Step 1.2
  ```lean
  have hDisj : Gy0 ∩ (head :: Gx0) = [] := by
    rw [List.inter_cons]
    simp only [List.mem_inter, and_false, false_and, or_false]
    exact ⟨hGy0Gx0, hSortedDisjGx0 head (List.mem_cons_self head tail)⟩
  exact hDisj
  ```
- **Test**: `lake build` shows 3 remaining sorries (596, 720, 723)

**Demo**: Sorry #1 complete, disjointness proven

---

### Phase 2: Fix Witness Lemma (1 hour)

**Step 2.1**: Analyze case structure at line 596

- **Files**: Main.lean around line 596
- **Goal**: Handle all 5 remaining cases
- **Cases**:
  1. `inl.inl` - head in tail, head in tail (duplicate)
  2. `inl.inr.inl` - head in tail, True
  3. `inl.inr.inr` - head in tail, head in Gy
  4. `inr.head` - head in first element of Gx
  5. `inr.tail` - head in rest of Gx

**Demo**: Case analysis mapped

---

**Step 2.2**: Fix each case

- **Files**: Main.lean line 596
- **Approach**: For each case, derive contradiction from:
  - `hHeadInGy`: head ∈ Gy accumulator
  - `hRinGx`: head ∈ Gx accumulator  
  - `hRnotInGy0`, `hRnotInGx0`: head not in initial accumulators
  - `hCond`: head overlaps all Gy elements
  
- **Pattern**:
  ```lean
  case inl.inl =>
    -- head in tail twice → contradiction with Nodup
    exact hNodup.tail (List.Nodup.cons.mp hNodup).1 hInTail hInTail2
  case inl.inr.inl =>
    -- head in tail + True → use IH
    ...
  ```

- **Test**: `lake build` shows 2 remaining sorries (720, 723)

**Demo**: Sorry #2 complete, witness lemma proven

---

### Phase 3: Infrastructure Lemmas (9-11 hours)

**Step 3.0**: Add baby lemmas

- **Files**: Main.lean after line 220
- **Lemmas**:
  ```lean
  lemma ne_of_not_xOverlap (R S : AARectangle) (h : ¬xOverlap R S) : R ≠ S := by
    intro heq
    subst heq
    exact h (xOverlap_self R)

  lemma ne_of_not_yOverlap (R S : AARectangle) (h : ¬yOverlap R S) : R ≠ S := by
    intro heq
    subst heq
    exact h (yOverlap_self R)

  lemma ne_of_xOverlap_not_xOverlap (R S T : AARectangle) 
      (hxRT : xOverlap R T) (hnRS : ¬xOverlap R S) : S ≠ T := by
    intro heq
    subst heq
    exact hnRS hxRT
  ```
- **Test**: `lake build` compiles with new lemmas

**Demo**: Baby lemmas available for main proof

---

**Step 3.0b**: Add membership conversion lemmas

- **Files**: Main.lean after baby lemmas
- **Lemmas**:
  ```lean
  lemma sortedGreedy_perm (G : List AARectangle) : 
      (sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G := by
    induction G with
    | nil => simp [sortedGreedy]
    | cons head tail ih =>
      -- sortedGreedy partitions without adding/removing
      sorry  -- Will fill in

  lemma sortedGreedy_mem_of_mem_partition (G : List AARectangle) (R : AARectangle)
      (hR : R ∈ (sortedGreedy G).1 ∨ R ∈ (sortedGreedy G).2) :
      R ∈ G := by
    have hperm := sortedGreedy_perm G
    cases hR with
    | inl hGy => exact Perm.mem_iff_of_perm hperm (mem_append_left _ hGy)
    | inr hGx => exact Perm.mem_iff_of_perm hperm (mem_append_right _ hGx)
  ```
- **Test**: `lake build` compiles with membership lemmas

**Demo**: Partition → original membership conversion ready

---

**Step 3.1**: Implement `processing_order_degree`

- **Files**: Main.lean
- **Signature**:
  ```lean
  lemma processing_order_degree (G : List AARectangle) (T S : AARectangle)
      (hTinGy : T ∈ (sortedGreedy G).1)
      (hSinGx : S ∈ (sortedGreedy G).2)
      (hTinG : T ∈ G) (hSinG : S ∈ G) :
      xConflictDegree T G ≥ xConflictDegree S G
  ```
- **Proof approach**:
  1. T added to Gy before S processed
  2. Sorting is descending by degree
  3. Conclude deg(T) ≥ deg(S)
- **Test**: Lemma compiles

**Demo**: Processing order → degree ordering established

---

**Step 3.2**: Implement `xConflict_degree_from_conflicts`

- **Files**: Main.lean
- **Signature**:
  ```lean
  lemma xConflict_degree_from_conflicts (G : List AARectangle) (S R T : AARectangle)
      (hSinG : S ∈ G) (hRinG : R ∈ G) (hTinG : T ∈ G)
      (hnRS : ¬xOverlap R S) (hnTS : ¬xOverlap T S)
      (hneq : R ≠ T) :
      xConflictDegree S G ≥ 2
  ```
- **Proof approach**: Count distinct conflicts
- **Test**: Lemma compiles

**Demo**: Multiple conflicts → high degree

---

**Step 3.3**: Implement `S_goes_to_Gy_when_T_blocks_R`

- **Files**: Main.lean
- **Signature**: See design.md lines 239-256
- **Proof approach**:
  1. ¬xOverlap S T + lineAligned → yOverlap S T
  2. S has degree ≥ 2 (conflicts with R and T)
  3. T ∈ Gy → T processed before S
  4. When S processed: T ∈ Gy, S y-overlaps T
  5. S should go to Gy → contradiction with S ∈ Gx
- **Test**: Lemma compiles

**Demo**: Subcase A1 contradiction lemma ready

---

**Step 3.4**: Implement `R_goes_to_Gy_when_U_blocks_S`

- **Files**: Main.lean
- **Signature**: See design.md lines 270-284
- **Proof approach**: Symmetric to Step 3.3
- **Test**: Lemma compiles

**Demo**: Subcase B1 contradiction lemma ready

---

**Step 3.5**: Implement `higher_degree_rects_to_Gy`

- **Files**: Main.lean
- **Signature**: See design.md lines 292-307
- **Proof approach**:
  1. T's role: T ∈ Gy, ¬yOverlap R T
  2. Degree: deg(T) < deg(R)
  3. Processing: T processed after R
  4. When R processed: T not in Gy yet
  5. T couldn't block R → R ∈ Gy → contradiction
- **Test**: Lemma compiles

**Demo**: Subcase A2/B2 contradiction lemma ready

---

**Step 3.5b**: Implement `shared_blocker_goes_to_Gy`

- **Files**: Main.lean
- **Signature**: See design.md lines 321-342
- **Proof approach**:
  1. ¬yOverlap R T → xOverlap R T (lineAligned)
  2. ¬yOverlap S T → xOverlap S T (lineAligned)
  3. T spans both → T has 0 local x-conflicts
  4. R conflicts with S → R has ≥1 conflict
  5. R higher degree → R processed before T
  6. Gy empty when R processed → R ∈ Gy → contradiction
- **Test**: Lemma compiles

**Demo**: T=U shared blocker case ready

---

**Step 3.6**: Implement `spanning_blockers_processed_after`

- **Files**: Main.lean
- **Signature**: See design.md lines 358-371
- **Proof approach**: Count conflicts within {R,S,T,U}
  - T overlaps all in x → 0 conflicts
  - U overlaps all in x → 0 conflicts
  - R conflicts with S → ≥1
- **Test**: Lemma compiles

**Demo**: All infrastructure complete

---

### Phase 4: Complete Gx_xOverlap (1-2 hours)

**Step 4.1**: Implement main theorem proof

- **Files**: Main.lean lines 720, 723
- **Proof structure** (from design.md lines 382-483):
  1. Case R = S: Use `xOverlap_self`
  2. Case ¬xOverlap R S:
     - Get witnesses T, U from Gy
     - Handle T = U with `shared_blocker_goes_to_Gy`
     - Handle T ≠ U with four_rect_structure:
       - Case A (¬yOverlap R U):
         - Subcase A1 (¬xOverlap S T): Use `S_goes_to_Gy_when_T_blocks_R`
         - Subcase A2 (xOverlap S T): Use `spanning_blockers_processed_after` + `higher_degree_rects_to_Gy`
       - Case B (¬yOverlap S T): Symmetric with R↔S, T↔U

- **Test**: `lake build` shows 0 sorries

**Demo**: Main theorem complete, full proof compiles

---

### Phase 5: Verification (1 hour)

**Step 5.1**: Full build verification

- **Command**: `lake build`
- **Expected**: 0 errors, 0 warnings, 0 sorries

**Step 5.2**: Check for regressions

- Verify all existing lemmas still compile
- Verify main theorem `exists_two_lines_covering` has no sorry

**Demo**: Complete proof verified

---

## Success Criteria

| Phase | Criterion | Verification |
|-------|-----------|--------------|
| 1 | BEq added, disjointness proven | `lake build` shows 3 sorries |
| 2 | Witness lemma complete | `lake build` shows 2 sorries |
| 3 | All infrastructure lemmas compile | `lake build` shows 2 sorries |
| 4 | Gx_xOverlap complete | `lake build` shows 0 sorries |
| 5 | Full verification | `lake build` succeeds with 0 warnings |

---

## Dependencies

```mermaid
graph LR
    P1[Phase 1: BEq] --> P2[Phase 2: Witness]
    P2 --> P3[Phase 3: Infrastructure]
    P3_0[3.0 Baby Lemmas] --> P3_1[3.1 processing_order]
    P3_0 --> P3_2[3.2 degree_from_conflicts]
    P3_0 --> P3_0b[3.0b Membership]
    P3_0b --> P3_3[3.3 S_goes_to_Gy]
    P3_0b --> P3_4[3.4 R_goes_to_Gy]
    P3_1 --> P3_5[3.5 higher_degree]
    P3_2 --> P3_3
    P3_2 --> P3_4
    P3_0b --> P3_5b[3.5b shared_blocker]
    P3_0b --> P3_6[3.6 spanning_blockers]
    P3_3 --> P4[Phase 4: Gx_xOverlap]
    P3_4 --> P4
    P3_5 --> P4
    P3_5b --> P4
    P3_6 --> P4
    P4 --> P5[Phase 5: Verify]
```

---

## Risk Mitigation

| Risk | Trigger | Mitigation |
|------|---------|------------|
| BEq breaks code | Compile errors after adding | Check each usage site |
| Case analysis incomplete | Remaining goals at 596 | Map all 9 combinations |
| Infrastructure lemma stuck | Long proof with no progress | Create smaller baby lemmas |
| Integration fails | Type mismatch in Gx_xOverlap | Check lemma signatures match design |

---

## E2E Verification Checklist

For Validator to execute:

- [ ] Run `lake build` in project root
- [ ] Verify output shows "0 errors, 0 warnings"
- [ ] Search for "sorry" in build output - should be none
- [ ] Verify `exists_two_lines_covering` theorem at Main.lean:760+ has no sorry
- [ ] Run `grep -n "sorry" Main.lean` - should return empty

---

## Notes

- Baby lemmas `xOverlap_self` and `yOverlap_self` already exist at lines 218, 209
- Use existing patterns: `linarith`, `simp`, `cases`, `induction generalizing`
- No `classical` tactic, no new axioms
- Each step should be independently verifiable
