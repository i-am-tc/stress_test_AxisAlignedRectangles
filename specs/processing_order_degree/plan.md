# Implementation Plan: processing_order_degree (v8)

## 1. Test Strategy

### 1.1 Unit Tests (Individual Lemma Proofs)

| Lemma | Test Case | Expected Result |
|-------|-----------|-----------------|
| `sortByXConflictDegree_sorted` | Given any `G : List AARectangle` | `List.Sorted (≥) (sortByXConflictDegree G)` |
| `sortedNodup_of_nodup` | Given `hNodup : G.Nodup` | `(sortByXConflictDegree G).Nodup` |
| `mem_take_of_indexOf_lt` | Given `hmem : x ∈ l`, `h : l.indexOf x < i` | `x ∈ l.take i` |
| `mem_drop_of_indexOf_eq` | Given `hmem : x ∈ l`, `h : l.indexOf x = i` | `x ∈ l.drop i` |
| `gx_has_positioned_witness_internal` | Given valid inputs | Returns existential witness with all 4 properties |
| `gx_has_degree_dominant_witness` | Given `S ∈ Gx`, `S ∈ G`, `G.Nodup` | Returns witness W with degree W ≥ degree S |

### 1.2 Integration Tests (Lemma Combinations)

| Integration Point | Test Scenario | Verification |
|-------------------|---------------|--------------|
| Position → Degree | `gx_has_degree_dominant_witness` uses `gx_has_positioned_witness_internal` | `lake build` compiles |
| Sorted → Degree | Uses `sortByXConflictDegree_sorted` for degree derivation | Type-checks |
| IndexOf → Take/Drop | Helper lemmas used in degree proof | No errors |
| Caller Integration | All 6 dependent lemmas compile with new API | No errors |

### 1.3 E2E Test Scenario (Manual Verification)

**Scenario:** Complete `processing_order_degree` lemma proof chain

**Steps:**
1. Run `lake build` - must succeed with no NEW errors
2. Count remaining sorries: `grep -c "sorry" Main.lean`
3. Verify specific lines no longer have sorries:
   - Line 292: `processing_order_degree`
   - Line 718: `S_goes_to_Gy_when_T_blocks_R`
   - Line 752: `R_goes_to_Gy_when_U_blocks_S`
   - Line 905: `higher_degree_rects_to_Gy`
   - Line 948: `shared_blocker_goes_to_Gy`
   - Line 1067: `gy_blocker_processed_before`

**Expected Outcome:** Build succeeds, sorry count decreases by 6

---

## 2. Implementation Steps

### Step 1: Infrastructure - Helper Lemmas for indexOf
**Files:** `Main.lean` (add after line 605)
**Time:** 15-20 min

**Tasks:**
1. Add `List.mem_take_of_indexOf_lt` lemma
2. Add `List.mem_drop_of_indexOf_eq` lemma
3. Verify compilation

**Code:**
```lean
lemma mem_take_of_indexOf_lt {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x < i) : x ∈ l.take i := by
  rw [List.mem_take]
  use l.indexOf x
  constructor
  · exact Nat.lt_min h (List.indexOf_lt_length.2 hmem)
  · exact List.getElem_indexOf (List.indexOf_lt_length.2 hmem)

lemma mem_drop_of_indexOf_eq {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x = i) : x ∈ l.drop i := by
  rw [List.mem_drop]
  use 0
  constructor
  · have hpos := List.indexOf_lt_length.2 hmem
    rw [h, List.length_drop]
    omega
  · have hpos := List.indexOf_lt_length.2 hmem
    rw [h]
    simp [List.getElem_drop, List.getElem_indexOf hpos]
```

**Tests:** `lake build` compiles with no errors

**Demo:** Can convert `indexOf x < i` to `x ∈ take i` and `indexOf x = i` to `x ∈ drop i`

---

### Step 2: Infrastructure - Sort Properties
**Files:** `Main.lean` (add after line 605)
**Time:** 15-20 min

**Tasks:**
1. Add `sortedNodup_of_nodup` lemma
2. Add `sortByXConflictDegree_sorted` lemma
3. Verify compilation

**Code:**
```lean
lemma sortedNodup_of_nodup (G : List AARectangle) (hNodup : G.Nodup) :
    (sortByXConflictDegree G).Nodup := by
  unfold sortByXConflictDegree
  exact List.nodup_insertionSort _ hNodup

lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G) := by
  unfold sortByXConflictDegree
  exact List.sorted_insertionSort _ _
```

**Tests:** `lake build` compiles with no errors

**Demo:** Can prove that `sortByXConflictDegree G` is sorted by descending degree and preserves nodup

---

### Step 3: Internal Position Lemma (Core Proof)
**Files:** `Main.lean` (add after line 987)
**Time:** 60-90 min

**Tasks:**
1. Add lemma signature with all hypotheses
2. Implement nil base case
3. Implement S=head case with contradiction proof
4. Implement S≠head TRUE case (head → Gy)
5. Implement S≠head FALSE case (head → Gx)
6. Verify each case compiles

**Key Algorithm Semantics:**
- TRUE: `yOverlapsAll head Gy = True` → head → **Gy** → `IH (head :: Gy) Gx`
- FALSE: `yOverlapsAll head Gy = False` → head → **Gx** → `IH Gy (head :: Gx)`

**Code Structure:**
```lean
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S := by
  induction sorted generalizing Gy Gx with
  | nil => simp at hSinSorted
  | cons head tail IH =>
    by_cases hSeq : S = head
    · -- S = head: derive contradiction
      simp only [sortedGreedyAux] at hSinGx
      split at hSinGx
      · -- TRUE: head → Gy, but we have head ∈ Gx
        have hSource := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hSinGx
        rcases hSource with hInTail | hInInit
        · exact (List.nodup_cons.mp hNodup).1 hInTail
        · exact hSnotInGx0 hInInit
      · -- FALSE: impossible with Gy = []
        rename_i hcond
        have hVacuous : yOverlapsAll head Gy := fun _ hmem => absurd hmem (List.not_mem_nil _)
        exact absurd hVacuous hcond
    · -- S ≠ head: apply IH
      by_cases hHeadGy : yOverlapsAll head Gy
      · -- TRUE: head → Gy
        have h := IH (head :: Gy) Gx S
          (by simpa [sortedGreedyAux, hHeadGy] using hSinGx)
          (by simp [hSnotInGy0, hSeq])
          (by simpa using hSnotInGx0)
          (by simpa using hSinSorted)
        obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := h
        refine ⟨W, by simpa [sortedGreedyAux, hHeadGy] using hWgy, 
               by simpa using hWsorted, hWblock, ?_⟩
        have h1 := List.indexOf_cons_ne hSeq (sorted.indexOf S) (by simp)
        have h2 := List.indexOf_cons_ne (by intro heq; rw [heq] at hWgy; simp [sortedGreedyAux, hHeadGy] at hWgy)
        simp only [List.indexOf_cons_ne] at h1 h2 ⊢
        omega
      · -- FALSE: head → Gx
        have h := IH Gy (head :: Gx) S 
          (by simpa [sortedGreedyAux, hHeadGy] using hSinGx)
          (by simpa using hSnotInGy0)
          (by simp [hSnotInGx0, hSeq])
          (by simpa using hSinSorted)
        obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := h
        have hWneHead : W ≠ head := by
          intro heq
          rw [heq] at hWgy
          simp [sortedGreedyAux, hHeadGy] at hWgy
        refine ⟨W, hWgy, by simpa using hWsorted, hWblock, ?_⟩
        have h1 := List.indexOf_cons_ne hWneHead (sorted.indexOf W) (by simp)
        have h2 := List.indexOf_cons_ne hSeq (sorted.indexOf S) (by simp)
        simp only [List.indexOf_cons_ne] at h1 h2 ⊢
        omega
```

**Tests:** `lake build` compiles with no errors

**Demo:** Can prove witness exists with position property `sorted.indexOf W < sorted.indexOf S`

---

### Step 4: External Degree Lemma (API Layer)
**Files:** `Main.lean` (add after Step 3)
**Time:** 20-30 min

**Tasks:**
1. Add lemma signature
2. Call internal lemma with concrete Gy=[], Gx=[]
3. Convert position to degree using helper lemmas
4. Verify compilation

**Code:**
```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ 
      xConflictDegree W G ≥ xConflictDegree S G := by
  let sorted := sortByXConflictDegree G
  have hSortedNodup : sorted.Nodup := sortedNodup_of_nodup G hNodup
  have hSsorted : S ∈ sorted := (sortByXConflictDegree_mem G S).mpr hSinG
  
  simp only [sortedGreedy]
  
  obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := 
    gx_has_positioned_witness_internal sorted hSortedNodup [] [] S 
      (by simpa using hSinGx) (by simp) (by simp) hSsorted
  
  have hWmem : W ∈ G := (sortByXConflictDegree_mem G W).mp hWsorted
  
  have hdeg : xConflictDegree W G ≥ xConflictDegree S G := by
    have hsorted := sortByXConflictDegree_sorted G
    let i := sorted.indexOf S
    have hWtake : W ∈ sorted.take i := mem_take_of_indexOf_lt hWsorted hWpos
    have hSdrop : S ∈ sorted.drop i := by
      have h : sorted.indexOf S = i := rfl
      exact mem_drop_of_indexOf_eq hSsorted h
    exact List.Sorted.rel_of_mem_take_of_mem_drop hsorted hWtake hSdrop
  
  exact ⟨W, hWgy, hWmem, hWblock, hdeg⟩
```

**Tests:** `lake build` compiles with no errors

**Demo:** Can obtain witness with degree property from any S ∈ Gx

---

### Step 5: Update Caller Lemmas
**Files:** `Main.lean` (lines 292, 718, 752, 905, 948, 1067)
**Time:** 20-30 min

**Tasks:**
1. Replace `processing_order_degree` sorry at line 292
2. Replace `S_goes_to_Gy_when_T_blocks_R` sorry at line 718
3. Replace `R_goes_to_Gy_when_U_blocks_S` sorry at line 752
4. Replace `higher_degree_rects_to_Gy` sorry at line 905
5. Replace `shared_blocker_goes_to_Gy` sorry at line 948
6. Replace `gy_blocker_processed_before` sorry at line 1067

**Pattern Change:**
```lean
-- OLD (UNSOUND - passed wrong witness):
have hWdeg := processing_order_degree G hNodup W R hWinGy hRinGx hWinG hRinG hWitness

-- NEW (SOUND - witness from existential):
obtain ⟨W, hWinGy, hWinG, hWitness, hWdeg⟩ := 
  gx_has_degree_dominant_witness G hNodup R hRinGx hRinG
```

**Tests:** `lake build` compiles, 6 sorries removed

**Demo:** All 6 caller lemmas compile without sorries

---

### Step 6: Final Verification
**Files:** `Main.lean`
**Time:** 10-15 min

**Tasks:**
1. Run `lake build` - must succeed
2. Count remaining sorries
3. Verify no new warnings
4. Document any remaining issues

**Verification Commands:**
```bash
lake build
grep -c "sorry" Main.lean
grep -n "sorry" Main.lean
```

**Expected Outcome:**
- Build: SUCCESS
- Sorry count: Decrease by 6
- No sorries at lines: 292, 718, 752, 905, 948, 1067

---

## 3. Dependency Graph

```
Step 1: mem_take_of_indexOf_lt, mem_drop_of_indexOf_eq
    ↓
Step 2: sortedNodup_of_nodup, sortByXConflictDegree_sorted
    ↓
Step 3: gx_has_positioned_witness_internal
    ↓
Step 4: gx_has_degree_dominant_witness
    ↓
Step 5: Update 6 callers
    ↓
Step 6: Final verification
```

---

## 4. Success Criteria

| Criterion | Measurement | Target |
|-----------|-------------|--------|
| Build Success | `lake build` exit code | 0 |
| Sorry Count | `grep -c "sorry"` | Decrease by 6 |
| Line 292 | Has sorry? | No |
| Line 718 | Has sorry? | No |
| Line 752 | Has sorry? | No |
| Line 905 | Has sorry? | No |
| Line 948 | Has sorry? | No |
| Line 1067 | Has sorry? | No |

---

## 5. Risk Mitigation

| Risk | Mitigation |
|------|------------|
| Mathlib API differs | Check actual lemma names via `lean_lean_hover_info` |
| IndexOf proof complex | Use `omega` for arithmetic, add baby lemmas |
| Type mismatch | Verify `sortByXConflictDegree_mem` signature first |
| Caller integration fails | Test each caller update incrementally |

---

## 6. Estimated Timeline

| Step | Duration | Cumulative |
|------|----------|------------|
| Step 1 | 15-20 min | 20 min |
| Step 2 | 15-20 min | 40 min |
| Step 3 | 60-90 min | 2 hr |
| Step 4 | 20-30 min | 2.5 hr |
| Step 5 | 20-30 min | 3 hr |
| Step 6 | 10-15 min | 3.25 hr |
| **Buffer** | 30 min | **3.5 hr** |

---

## 7. E2E Verification Checklist (For Validator)

- [ ] `lake build` exits with code 0
- [ ] Sorry count decreased by 6
- [ ] No sorries at line 292
- [ ] No sorries at line 718
- [ ] No sorries at line 752
- [ ] No sorries at line 905
- [ ] No sorries at line 948
- [ ] No sorries at line 1067
- [ ] No new warnings introduced
- [ ] `grep -n "sorry" Main.lean` shows remaining sorries are unrelated

---

## 8. Notes

- **Algorithm Semantics (CRITICAL):** TRUE → Gy, FALSE → Gx (from Main.lean:74-78)
- **Internal lemma uses `sorted.indexOf`**, not `G.indexOf`
- **Existential pattern prevents counterexamples** from v2-v4
- **All Mathlib lemmas are available** via standard imports
