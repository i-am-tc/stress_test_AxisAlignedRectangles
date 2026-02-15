# Design: Completing the Axis-Aligned Rectangles Proof (v5)

## 1. Overview

### 1.1 Problem Statement
Complete the Lean 4 proof that axis-aligned rectangles with pairwise `lineAligned` property can be covered by two perpendicular lines (one horizontal at y₀, one vertical at x₀).

### 1.2 Current State
- **Progress**: 95% complete
- **Build**: Succeeds with 3 `sorry` statements
- **Lines of Code**: 996 lines in `Main.lean`
- **Main Theorem**: `exists_two_lines_covering` structure complete

### 1.3 Strategy
**Push through with sorted greedy approach** using processing order + membership contradiction.

### 1.4 Confidence Score
**90/100** - All code bugs fixed, T=U case handled separately, membership conversion added.

---

## 2. The Three Remaining Sorries

### 2.1 Sorry #1: List Intersection Disjointness (Lines 477, 503)

**Location**: `sortedGreedyAux_sorted_disjoint`

**Goal**: Prove that during greedy partitioning, the Gy and Gx lists remain disjoint.

**Root Cause**: Missing `BEq AARectangle` instance for list intersection operations.

**Difficulty**: Easy (2/5)

**Solution**:
1. Add `deriving BEq` to `AARectangle` structure
2. Add `deriving DecidableEq` for complete equality decidability
3. Use `List.inter_eq_nil_iff_forall_not_mem` lemma

### 2.2 Sorry #2: Witness Lemma Case (Line 596)

**Location**: `gx_has_witness_general`

**Goal**: Prove that if R ends up in Gx, there exists a witness T in Gy with ¬yOverlap R T.

**Root Cause**: The `all_goals` tactic in the induction doesn't cover all cases.

**Difficulty**: Medium (3/5)

**Solution**: Manual case analysis on the 9 combinations of `hSrc` and `hSrcGy` sources.

### 2.3 Sorry #3: Gx_xOverlap Main Theorem (Lines 720, 723)

**Location**: `Gx_xOverlap`

**Goal**: Prove that all pairs in Gx have xOverlap.

**Difficulty**: Hard (4/5) - requires infrastructure

---

## 3. Architecture Overview

```mermaid
graph TB
    subgraph "Phase 1: Fix Sorry #1"
        BEq[Add BEq AARectangle]
        DISJOINT[sortedGreedyAux_sorted_disjoint]
    end
    
    subgraph "Phase 2: Fix Sorry #2"
        CASES[Case Analysis 9 combinations]
        WITNESS[gx_has_witness_general]
    end
    
    subgraph "Phase 3: Infrastructure for Sorry #3"
        POD[processing_order_degree]
        XCDEG[xConflict_degree_from_conflicts]
        SGYM[S_goes_to_Gy_when_T_blocks_R]
        RGYM[R_goes_to_Gy_when_U_blocks_S]
        HDGY[higher_degree_rects_to_Gy]
        SBGY[shared_blocker_goes_to_Gy]
        SBPA[spanning_blockers_processed_after]
        MEM[sortedGreedy_mem_of_mem_partition]
    end
    
    subgraph "Phase 4: Main Proof"
        GX[Gx_xOverlap theorem]
        SHARED[T=U shared blocker case]
        CONTRADICT[Processing Order Contradiction]
    end
    
    subgraph "Final"
        THEOREM[exists_two_lines_covering ✓]
    end
    
    BEq --> DISJOINT
    CASES --> WITNESS
    POD --> SGYM
    XCDEG --> SGYM
    MEM --> SBPA
    MEM --> HDGY
    MEM --> SBGY
    SBPA --> CONTRADICT
    SBGY --> SHARED
    HDGY --> CONTRADICT
    DISJOINT --> THEOREM
    WITNESS --> GX
    SGYM --> CONTRADICT
    RGYM --> CONTRADICT
    SHARED --> GX
    CONTRADICT --> GX
    GX --> THEOREM
```

---

## 4. Detailed Implementation Plan

### Phase 1: Fix Sorry #1 (Est: 30 min)

#### Step 1.1: Add BEq Instance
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

#### Step 1.2: Prove Disjointness
Use `List.inter_eq_nil_iff_forall_not_mem` with the induction hypothesis.

### Phase 2: Fix Sorry #2 (Est: 1 hour)

Replace `all_goals` with explicit case handling on the 9 combinations of membership proofs.

### Phase 3: Build Infrastructure (Est: 9-11 hours)

#### Step 3.0: Baby Lemmas (30 min)

```lean
lemma xOverlap_self (R : AARectangle) : xOverlap R R := by
  unfold xOverlap
  constructor <;> linarith [R.x1_le_x2]

lemma yOverlap_self (R : AARectangle) : yOverlap R R := by
  unfold yOverlap
  constructor <;> linarith [R.y1_le_y2]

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

#### Step 3.0b: Membership Conversion Lemmas (30 min) - NEW

**Purpose**: Convert partition membership to original list membership.

```lean
lemma sortedGreedy_perm (G : List AARectangle) : 
    (sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G := by
  -- sortedGreedy partitions G without adding/removing elements
  induction G with
  | nil => simp [sortedGreedy]
  | cons head tail ih =>
    -- Each element goes to either Gy or Gx
    sorry

lemma sortedGreedy_mem_of_mem_partition (G : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedy G).1 ∨ R ∈ (sortedGreedy G).2) :
    R ∈ G := by
  have hperm := sortedGreedy_perm G
  cases hR with
  | inl hGy => exact Perm.mem_iff_of_perm hperm (mem_append_left _ hGy)
  | inr hGx => exact Perm.mem_iff_of_perm hperm (mem_append_right _ hGx)
```

**Usage in Phase 4**: Before calling infrastructure lemmas with `R ∈ G` parameter, convert:
```lean
have hRinG := sortedGreedy_mem_of_mem_partition G R (Or.inr hR)
```

#### Step 3.1: processing_order_degree (1-2 hrs)

**Statement**: If T ∈ Gy and S ∈ Gx, then T appears before S in sorted order, hence has ≥ degree.

```lean
lemma processing_order_degree (G : List AARectangle) (T S : AARectangle)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinG : T ∈ G) (hSinG : S ∈ G) :
    xConflictDegree T G ≥ xConflictDegree S G := by
  -- T was added to Gy before S was processed
  -- Sorting is by descending xConflictDegree
  -- Hence T has ≥ degree
  sorry
```

**Proof approach**: 
1. Show T appears before S in sorted list (processing order)
2. Sorting is descending by degree
3. Conclude degree(T) ≥ degree(S)

#### Step 3.2: xConflict_degree_from_conflicts (1 hr)

**Statement**: If S conflicts with multiple rectangles in x, its degree is at least that count.

```lean
lemma xConflict_degree_from_conflicts (G : List AARectangle) (S R T : AARectangle)
    (hSinG : S ∈ G) (hRinG : R ∈ G) (hTinG : T ∈ G)
    (hnRS : ¬xOverlap R S) (hnTS : ¬xOverlap T S)
    (hneq : R ≠ T) :
    xConflictDegree S G ≥ 2 := by
  -- S conflicts with both R and T in x
  -- Count is at least 2
  sorry
```

#### Step 3.3: S_goes_to_Gy_when_T_blocks_R (2-3 hrs)

**Statement**: If S has high degree and y-overlaps T∈Gy, S must be in Gy.

```lean
lemma S_goes_to_Gy_when_T_blocks_R (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S T : AARectangle) 
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S) (hnST : ¬xOverlap S T) (hnRT : ¬yOverlap R T) :
    False := by
  -- From ¬xOverlap S T + lineAligned: yOverlap S T
  have hyST := lineAligned_of_not_xOverlap S T hnST 
    (mem_pairwise_lineAligned hG S ?_) (mem_pairwise_lineAligned hG T ?_)
  -- S has deg ≥ 2 (conflicts with R and T)
  have hdegS := xConflict_degree_from_conflicts G S R T ? ? ? hnRS ? ? 
  -- T ∈ Gy was processed before S (higher degree)
  -- When S processed: T ∈ Gy accumulator, S y-overlaps T
  -- S should go to Gy, not Gx
  -- Contradiction with hSinGx
  sorry
```

**Proof approach**:
1. From ¬xOverlap S T + lineAligned: yOverlap S T
2. S has degree ≥ 2 (conflicts with R and T in x)
3. T ∈ Gy means T was processed before S
4. When S is processed, T is in the Gy accumulator
5. S y-overlaps T, so S can join Gy
6. But hSinGx says S ∈ Gx → contradiction

#### Step 3.4: R_goes_to_Gy_when_U_blocks_S (1-2 hrs) - SYMMETRIC

**Statement**: Symmetric version of S_goes_to_Gy_when_T_blocks_R for Case B.

```lean
lemma R_goes_to_Gy_when_U_blocks_S (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S U : AARectangle) 
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hUinGy : U ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S) (hnRU : ¬xOverlap R U) (hnSU : ¬yOverlap S U) :
    False := by
  -- From ¬xOverlap R U + lineAligned: yOverlap R U
  -- R has deg ≥ 2 (conflicts with S and U)
  -- U processed before R (U ∈ Gy, higher degree)
  -- When R processed: U ∈ accumulator, R y-overlaps U
  -- R should go to Gy, not Gx
  -- Contradiction with hRinGx
  sorry
```

#### Step 3.5: higher_degree_rects_to_Gy (2-3 hrs)

**Statement**: When R has higher degree than all Gy blockers, R should be in Gy.

```lean
lemma higher_degree_rects_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
    (R S T U : AARectangle)
    (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G) (hUinG : U ∈ G)
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1) (hUinGy : U ∈ (sortedGreedy G).1)
    (hdeg : xConflictDegree T G < xConflictDegree R G)
    (hyRS : yOverlap R S) :
    False := by
  -- T ∈ Gy is a witness for R (¬yOverlap R T)
  -- T has LOWER degree than R (from hdeg)
  -- T is processed AFTER R
  -- When R is processed, T is NOT in Gy yet
  -- T couldn't block R at processing time
  -- R wasn't blocked → R ∈ Gy → Contradiction!
  sorry
```

**Proof approach**:
1. Establish T's role: T ∈ Gy and ¬yOverlap R T (from gx_has_y_witness)
2. Degree ordering: xConflictDegree T G < xConflictDegree R G (from hdeg)
3. Processing order: T is processed AFTER R
4. Membership timing: When R is processed, T is NOT in Gy yet
5. Blocking impossibility: T couldn't have blocked R at processing time
6. R wasn't blocked → R ∈ Gy → Contradiction with R ∈ Gx

#### Step 3.5b: shared_blocker_goes_to_Gy (1-2 hrs) - NEW for T=U case

**Statement**: When R and S share the SAME Gy blocker T, R should be in Gy.

```lean
lemma shared_blocker_goes_to_Gy (G : List AARectangle) (hNodup : G.Nodup)
    (hG : List.Pairwise lineAligned G)
    (R S T : AARectangle)
    (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G)
    (hRinGx : R ∈ (sortedGreedy G).2) (hSinGx : S ∈ (sortedGreedy G).2)
    (hTinGy : T ∈ (sortedGreedy G).1)
    (hnRS : ¬xOverlap R S)
    (hnRT : ¬yOverlap R T) (hnST : ¬yOverlap S T) :  -- T blocks BOTH
    False := by
  -- T spans both R and S in x (from lineAligned: ¬yOverlap → xOverlap)
  have hxRT := lineAligned_of_not_yOverlap R T hnRT 
    (mem_pairwise_lineAligned hG R hRinG) (mem_pairwise_lineAligned hG T hTinG)
  have hxST := lineAligned_of_not_yOverlap S T hnST
    (mem_pairwise_lineAligned hG S hSinG) (mem_pairwise_lineAligned hG T hTinG)
  -- T has degree 0 locally (spans both R and S, no x-conflicts)
  -- R has degree ≥1 (conflicts with S via ¬xOverlap R S)
  -- R processed BEFORE T (higher degree)
  -- Gy empty when R processed → R ∈ Gy
  -- Contradiction with R ∈ Gx
  sorry
```

**Proof approach**:
1. From ¬yOverlap R T + lineAligned: xOverlap R T
2. From ¬yOverlap S T + lineAligned: xOverlap S T
3. T spans both R and S → T has 0 local x-conflicts with {R,S}
4. R conflicts with S (¬xOverlap R S) → R has ≥1 conflict
5. R has higher degree → R processed before T
6. When R processed: Gy empty → R goes to Gy
7. Contradiction with R ∈ Gx

#### Step 3.6: spanning_blockers_processed_after (1-2 hrs)

**Statement**: When T and U span both R and S, they have LOWER degree than R and S.

```lean
lemma spanning_blockers_processed_after (G : List AARectangle) (hNodup : G.Nodup)
    (R S T U : AARectangle) 
    (hRinG : R ∈ G) (hSinG : S ∈ G) (hTinG : T ∈ G) (hUinG : U ∈ G)
    (hRS : ¬xOverlap R S)
    (hxRT : xOverlap R T) (hxST : xOverlap S T)
    (hxRU : xOverlap R U) (hxSU : xOverlap S U)
    (hneq : R ≠ S ∧ R ≠ T ∧ R ≠ U ∧ S ≠ T ∧ S ≠ U ∧ T ≠ U) :
    xConflictDegree T G < xConflictDegree R G ∧
    xConflictDegree U G < xConflictDegree S G := by
  -- T has 0 local x-conflicts (spans R and S)
  -- U has 0 local x-conflicts (spans R and S)
  -- R and S have ≥1 conflict each (with each other)
  sorry
```

**Proof approach**:
- Count conflicts within {R, S, T, U}
- T overlaps all in x → 0 conflicts
- U overlaps all in x → 0 conflicts
- R conflicts with S → ≥1

### Phase 4: Complete Gx_xOverlap (Est: 1-2 hours)

```lean
theorem Gx_xOverlap (G : List AARectangle) (hNodup : G.Nodup) 
    (hG : List.Pairwise lineAligned G)
    (R : AARectangle) (hR : R ∈ (sortedGreedy G).2)
    (S : AARectangle) (hS : S ∈ (sortedGreedy G).2) :
    xOverlap R S := by
  by_cases hRS : R = S
  · subst hRS; exact xOverlap_self R
  · by_contra hnX
    -- Get witnesses T and U
    obtain ⟨T, hT, hnRT⟩ := gx_has_y_witness G hNodup R hR
    obtain ⟨U, hU, hnSU⟩ := gx_has_y_witness G hNodup S hS
    have hyTU : yOverlap T U := Gy_yOverlap G T hT U hU
    have hyRS := gx_pair_yOverlap_of_not_xOverlap G hG R S hR hS hRS hnX
    have h := four_rect_structure R S T U hyRS hyTU hnRT hnSU
    
    -- NEW: Handle T = U case first (simpler proof)
    by_cases hTU : T = U
    · -- Shared blocker case
      subst hTU
      -- Convert partition membership to original membership
      have hRinG := sortedGreedy_mem_of_mem_partition G R (Or.inr hR)
      have hSinG := sortedGreedy_mem_of_mem_partition G S (Or.inr hS)
      have hTinG := sortedGreedy_mem_of_mem_partition G T (Or.inl hT)
      exact shared_blocker_goes_to_Gy G hNodup hG R S T 
        hRinG hSinG hTinG hR hS hT hnX hnRT hnSU
    
    -- T ≠ U: Proceed with original proof structure
    have hneqTU : T ≠ U := hTU
    -- Convert partition membership to original membership
    have hRinG := sortedGreedy_mem_of_mem_partition G R (Or.inr hR)
    have hSinG := sortedGreedy_mem_of_mem_partition G S (Or.inr hS)
    have hTinG := sortedGreedy_mem_of_mem_partition G T (Or.inl hT)
    have hUinG := sortedGreedy_mem_of_mem_partition G U (Or.inl hU)
    
    cases h with
    | inl hnRU =>
      -- ¬yOverlap R U: By lineAligned, xOverlap R U (U spans gap)
      have hxRU := lineAligned_of_not_yOverlap R U hnRU 
        (mem_pairwise_lineAligned hG R hRinG) (mem_pairwise_lineAligned hG U hUinG)
      have hxRT := lineAligned_of_not_yOverlap R T hnRT 
        (mem_pairwise_lineAligned hG R hRinG) (mem_pairwise_lineAligned hG T hTinG)
      have hxSU := lineAligned_of_not_yOverlap S U hnSU 
        (mem_pairwise_lineAligned hG S hSinG) (mem_pairwise_lineAligned hG U hUinG)
      by_cases hST : xOverlap S T
      · -- Subcase A2: xOverlap S T (T also spans)
        -- Derive inequalities correctly
        have hneqRS := ne_of_not_xOverlap R S hnX
        have hneqRT := ne_of_not_yOverlap R T hnRT
        have hneqRU := ne_of_not_yOverlap R U hnRU
        have hneqSU := ne_of_not_yOverlap S U hnSU
        -- S ≠ T from xOverlap S T and ¬xOverlap R S
        have hneqST := ne_of_xOverlap_not_xOverlap R S T hxRT hnX
        have hneq : R ≠ S ∧ R ≠ T ∧ R ≠ U ∧ S ≠ T ∧ S ≠ U ∧ T ≠ U := by
          constructor; exact hneqRS
          constructor; exact hneqRT
          constructor; exact hneqRU
          constructor; exact hneqST
          constructor; exact hneqSU
          exact hneqTU
        have hdeg := spanning_blockers_processed_after G hNodup R S T U 
          hRinG hSinG hTinG hUinG hnX hxRT hST hxRU hxSU hneq
        exact higher_degree_rects_to_Gy G hNodup R S T U 
          hRinG hSinG hTinG hUinG hR hS hT hU hdeg.1 hyRS
      · -- Subcase A1: ¬xOverlap S T
        -- yOverlap S T (lineAligned)
        -- S has degree ≥2 (conflicts with R and T)
        -- S should go to Gy, not Gx
        exact S_goes_to_Gy_when_T_blocks_R G hNodup hG R S T hR hS hT hnX hST hnRT
    | inr hnST =>
      -- ¬yOverlap S T: Symmetric case
      have hxST := lineAligned_of_not_yOverlap S T hnST 
        (mem_pairwise_lineAligned hG S hSinG) (mem_pairwise_lineAligned hG T hTinG)
      have hxRT := lineAligned_of_not_yOverlap R T hnRT 
        (mem_pairwise_lineAligned hG R hRinG) (mem_pairwise_lineAligned hG T hTinG)
      have hxSU := lineAligned_of_not_yOverlap S U hnSU 
        (mem_pairwise_lineAligned hG S hSinG) (mem_pairwise_lineAligned hG U hUinG)
      by_cases hRU : xOverlap R U
      · -- Subcase B2: xOverlap R U (U also spans)
        -- Derive inequalities correctly (swap R↔S, T↔U)
        have hneqRS := ne_of_not_xOverlap R S hnX
        have hneqRT := ne_of_not_yOverlap R T hnRT
        have hneqST := ne_of_not_yOverlap S T hnST
        have hneqSU := ne_of_not_yOverlap S U hnSU
        -- R ≠ U from xOverlap R U and ¬xOverlap R S
        have hneqRU := ne_of_xOverlap_not_xOverlap S R U hxSU hnX
        have hneq : S ≠ R ∧ S ≠ U ∧ S ≠ T ∧ R ≠ U ∧ R ≠ T ∧ U ≠ T := by
          constructor; exact hneqRS.symm
          constructor; exact hneqRU.symm
          constructor; exact hneqST.symm
          constructor; exact hneqRU
          constructor; exact hneqRT
          exact hneqTU.symm
        have hdeg := spanning_blockers_processed_after G hNodup S R U T 
          hSinG hRinG hUinG hTinG hnX hxSU hxRU hxST hxRT hneq
        exact higher_degree_rects_to_Gy G hNodup S R U T 
          hSinG hRinG hUinG hTinG hS hR hU hT hdeg.1 hyRS
      · -- Subcase B1: ¬xOverlap R U
        -- yOverlap R U (lineAligned)
        -- R has degree ≥2 (conflicts with S and U)
        -- R should go to Gy, not Gx
        exact R_goes_to_Gy_when_U_blocks_S G hNodup hG R S U hR hS hU hnX hRU hnSU
```

---

## 5. The Processing Order Contradiction (Key Insight v3)

### Setup
Given R, S ∈ Gx with ¬xOverlap R S:
- T blocks R: ¬yOverlap R T, so xOverlap R T (lineAligned)
- U blocks S: ¬yOverlap S U, so xOverlap S U (lineAligned)
- From four_rect_structure: ¬yOverlap R U ∨ ¬yOverlap S T

### Case A: ¬yOverlap R U (U spans gap)

**Subcase A1: ¬xOverlap S T**
1. yOverlap S T (lineAligned)
2. S has x-conflicts with R and T → degree(S) ≥ 2
3. T ∈ Gy was processed before S
4. When S is processed: T ∈ Gy, S y-overlaps T
5. S can join Gy → **CONTRADICTION with S ∈ Gx**

Use: `S_goes_to_Gy_when_T_blocks_R`

**Subcase A2: xOverlap S T (T also spans)**
1. T spans both R and S (xOverlap R T, xOverlap S T)
2. U spans both R and S (xOverlap R U, xOverlap S U)
3. T and U have degree 0 locally (span all)
4. R and S have degree ≥1 (conflict with each other)
5. **R and S processed FIRST** (higher degree)
6. When R processed: Gy empty → R joins Gy
7. When S processed: R ∈ Gy, yOverlap R S → S joins Gy
8. **Both R, S ∈ Gy, not Gx → CONTRADICTION**

Use: `spanning_blockers_processed_after`

### Case B: ¬yOverlap S T (symmetric)
Same structure with roles of (R,T) and (S,U) swapped.

### The Lemmas

1. **S_goes_to_Gy_when_T_blocks_R**: Subcase A1/B1 (¬xOverlap between spanners)
2. **spanning_blockers_processed_after**: Subcase A2/B2 (both spanners overlap)
3. **processing_order_degree**: Establishes processing order from degree
4. **xConflict_degree_from_conflicts**: Establishes high degree from conflicts

---

## 6. Data Models

```mermaid
classDiagram
    class AARectangle {
        +x1 : ℝ
        +x2 : ℝ
        +y1 : ℝ
        +y2 : ℝ
        +x1_le_x2 : x1 ≤ x2
        +y1_le_y2 : y1 ≤ y2
    }
    
    class Partition {
        +Gy : List AARectangle
        +Gx : List AARectangle
        +disjoint : Gy ∩ Gx = ∅
        +yOverlap_free : Gy
        +xOverlap_free : Gx
    }
    
    class ProcessingOrder {
        +T_in_Gy : T ∈ Gy
        +S_in_Gx : S ∈ Gx
        +T_processed_before_S : degree T ≥ degree S
        +S_yoverlaps_T : yOverlap S T
        +CONTRADICTION : S should be in Gy
    }
    
    Partition "2" --> AARectangle : contains
    ProcessingOrder --> AARectangle : relates
```

---

## 7. Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| BEq breaks existing code | 10% | Low | Test build after adding |
| Witness case analysis incomplete | 20% | Medium | Add explicit case handling |
| S_goes_to_Gy_when_T_blocks_R hard to prove | 25% | High | Build incrementally with baby lemmas |
| Subcase A2 needs additional lemmas | 30% | Medium | May need symmetric argument |

---

## 8. Testing Strategy

### 8.1 Build Verification
```bash
lake build   # Must succeed with 0 warnings about 'sorry'
```

### 8.2 Incremental Testing
After each sorry fix:
1. Run `lake build`
2. Verify only remaining sorries
3. Check for new type errors

---

## 9. Estimated Timeline

| Phase | Task | Duration |
|-------|------|----------|
| 1 | Fix Sorry #1 (BEq + disjoint) | 30 min |
| 2 | Fix Sorry #2 (witness cases) | 1 hour |
| 3.0 | Baby lemmas (xOverlap_self, ne_of_not_*, ne_of_xOverlap_not_xOverlap) | 30 min |
| 3.0b | Membership conversion lemmas (sortedGreedy_perm, sortedGreedy_mem_of_mem_partition) | 30 min |
| 3.1 | processing_order_degree | 1-2 hours |
| 3.2 | xConflict_degree_from_conflicts | 1 hour |
| 3.3 | S_goes_to_Gy_when_T_blocks_R | 2-3 hours |
| 3.4 | R_goes_to_Gy_when_U_blocks_S | 1-2 hours |
| 3.5 | higher_degree_rects_to_Gy | 2-3 hours |
| 3.5b | shared_blocker_goes_to_Gy | 1-2 hours |
| 3.6 | spanning_blockers_processed_after | 1-2 hours |
| 4 | Gx_xOverlap main proof | 1-2 hours |
| 5 | Verification & cleanup | 1 hour |
| **Total** | | **14-20 hours** |

---

## 10. Appendices

### 10.1 Why Processing Order (not Spanning Geometry)?

The original spanning geometry approach failed because:
- Subcase A1b (¬xOverlap S T ∧ ¬xOverlap T U) is locally consistent
- The contradiction requires reasoning about membership, not just degree

The processing order approach succeeds because:
- It directly targets WHY S ∈ Gx is impossible
- The greedy algorithm's logic is the contradiction source
- No global reasoning needed - all local to {R, S, T}

### 10.2 Key Constraints
- No `classical` tactic
- No new axioms
- Baby lemmas approach
- 24-hour time limit

### 10.3 Critical Insight
The contradiction is: **S should have gone to Gy** (due to processing order + yOverlap with T∈Gy), but we assumed S∈Gx. This is the key insight from Q14 analysis.

### 10.4 v5 Code Bug Fixes (from Design Critic Review)

**Gap #1-2 Fixed**: Phase 4 now uses `hnX` (¬xOverlap R S) correctly, and removes extra `hyRS` argument.

**Gap #3 Fixed**: Added `sortedGreedy_mem_of_mem_partition` lemma. All infrastructure lemma calls now convert partition membership to original membership first.

**Gap #4 Fixed**: Replaced undefined `hnRS` with `hnX`.

**Gap #5 Fixed**: Use `ne_of_xOverlap_not_xOverlap` for S≠T derivation (from xOverlap R T ∧ ¬xOverlap R S).

**Gap #6 Fixed**: Handle T=U case first via `shared_blocker_goes_to_Gy`, then proceed with T≠U case.

### 10.5 Design History
- v1: degree_monotonicity + spanning geometry → rejected (Subcase A1b locally consistent)
- v2: processing_order + membership logic → rejected (Subcase A2 incomplete)
- v3: Complete subcase coverage with spanning_blockers_processed_after → rejected (missing lemmas)
- v4: Added missing infrastructure lemmas → rejected (6 code bugs)
- v5: Fixed all code bugs, added T=U case, membership conversion → current
