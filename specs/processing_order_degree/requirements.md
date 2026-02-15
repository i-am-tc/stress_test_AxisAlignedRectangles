# Requirements: processing_order_degree Lemma (v8)

## 1. Problem Statement

The `processing_order_degree` lemma is the KEY BLOCKER for 6 remaining sorries. It establishes that if W ∈ Gy is the **witness** for S ∈ Gx (from `gx_has_witness_general`), then W has higher or equal degree than S.

## 2. Current State

- **Location**: Main.lean line 336
- **Status**: Has `sorry`
- **Blocker**: Position tracking infrastructure (now resolved via witness-based approach)
- **Cascading Impact**: Unlocks 5 other lemmas

## 3. Q32 Answer: Witness-Based Restructuring

### Critical Discovery

**`gy_elem_before_gx_elem` (v2 design) is FALSE as stated!**

**Counterexample:**
- Processing order: W, S, T
- W blocks S → S goes to Gx  
- T y-overlaps Gy → T goes to Gy
- Result: S ∈ Gx, T ∈ Gy, ¬yOverlap S T
- But indexOf S = 1 < 2 = indexOf T (opposite of what v2 claimed!)

### Root Cause
T ∈ Gy and ¬yOverlap S T does NOT imply T was processed before S. T can be added to Gy AFTER S is processed.

### Solution
Use witness W from `gx_has_witness_general` directly:
1. Rename lemma to `witness_before_blocked_degree`
2. The witness property guarantees W was in Gy when S was processed
3. This timing is implicit in the proof via induction on `sortedGreedyAux`

### Why This Works
From `gx_has_witness_general` (lines 928-987):
- Witness W is found during induction when S is added to Gx
- The proof structure guarantees W was in Gy at that moment
- Gy only grows (`sortedGreedyAux_gy_grows`)
- Therefore W was processed before S

---

## 4. Q28 Answer: Position Tracking Approach (Still Relevant)

### Option B: Post-hoc indexOf

This remains the right approach:
1. **Non-invasive**: Doesn't require modifying `sortedGreedyAux`
2. **Uses existing patterns**: Extends `sortedGreedyAux_gy_source` pattern
3. **Key insight**: Use `List.indexOf` after the fact to compare positions

### Updated Key Lemma

```lean
lemma witness_before_blocked_position (sorted : List AARectangle) (hNodup : sorted.Nodup) 
    (W S : AARectangle) (hneq : W ≠ S)  -- W is witness, not any Gy element!
    (hWinGy : W ∈ (sortedGreedyAux sorted [] []).1) 
    (hSinGx : S ∈ (sortedGreedyAux sorted [] []).2)
    (hWinSorted : W ∈ sorted) (hSinSorted : S ∈ sorted)
    (hWitness : ¬yOverlap S W) :  -- W is the witness from gx_has_witness_general
    sorted.indexOf W < sorted.indexOf S
```

### Proof Structure (Updated for v3)

**Induction on sortedGreedyAux** with invariant:
> Witness W is in Gy when S is added to Gx.

**Case 1: head = W**
- W processed first with Gy0 = [] → goes to Gx
- But W ∈ Gy. Contradiction!

**Case 2: head = S**
- S processed first with Gy0 = [] → goes to Gx
- No witness exists (Gy0 = [], no elements processed before S)
- But S ∈ Gx requires witness. Contradiction!

**Case 3: head ≠ W, head ≠ S**
- Both in tail, apply IH
- Adjust indices: indexOf W + 1 < indexOf S + 1 ✓

---

## 5. Q33 Answer: Existential Witness (FINAL DESIGN)

### The Problem with v3
`witness_before_blocked_position` takes W as a parameter with the same hypotheses as v2:
- W ∈ Gy_final, S ∈ Gx_final, ¬yOverlap S W

The counterexample (T ∈ Gy_final, ¬yOverlap S T, but T processed AFTER S) satisfies all these hypotheses. The lemma is **false as stated**.

### Solution: Existential Witness Inside Proof

Don't take W as a parameter. Package the existential + position/degree property together:

```lean
lemma gx_has_positioned_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ G.indexOf W < G.indexOf S
```

```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G
```

### Why This Works
1. Witness W is bound inside the existential - callers can't pass "the wrong element"
2. Position property `indexOf W < indexOf S` is part of return type
3. Proven by strengthening the existing `gx_has_witness_general` proof

### How Callers Use It
```lean
-- In S_goes_to_Gy_when_T_blocks_R:
have ⟨W, hWgy, hWmem, hWblock, hWdeg⟩ := gx_has_degree_dominant_witness G hNodup R hRinGx hRinG
-- W is now the guaranteed witness with all properties including degree ≥ R
```

---

## 6. Lemma Signature (DEPRECATED - See Section 5)

~~Use `gx_has_degree_dominant_witness` instead~~

## 7. Cascading Effect

All 6 remaining lemmas change from:
```lean
witness_before_blocked_degree W S ...  -- OLD: caller passes W
```
To:
```lean
have ⟨W, hWgy, hWmem, hWblock, hWdeg⟩ := gx_has_degree_dominant_witness G hNodup S hSinGx hSinG
-- NEW: W is bound from existential, guaranteed to be the right witness
```

1. `S_goes_to_Gy_when_T_blocks_R` - use existential witness
2. `R_goes_to_Gy_when_U_blocks_S` - symmetric case
3. `higher_degree_rects_to_Gy` - use existential witness
4. `shared_blocker_goes_to_Gy` - use existential witness
5. `gy_blocker_processed_before` - use existential witness
6. `processing_order_degree` - thin wrapper using `gx_has_degree_dominant_witness`

## 7. Estimated Time

- **Phase 1: Restructure**: 15 min
- **Phase 2: Position lemma**: 1-1.5 hrs
- **Phase 3: Integration**: 30 min
- **Total**: 2-2.25 hours

## 8. Confidence

90% - The witness-based approach directly addresses the counterexample and uses the witness property that's already established by `gx_has_witness_general`.

---

## 9. Q34-Q36 Answers: Design v4 Fixes

### Q34: Should `gx_has_positioned_witness` be internal or external?

**Answer: INTERNAL-ONLY. Remove from Section 5.**

**Reasoning:**
1. **Callers don't need it**: Phase 3 (lines 155-165) shows callers ONLY use `gx_has_degree_dominant_witness`
2. **Wrong position property in Section 5**: The signature shows `G.indexOf W < G.indexOf S` but processing order is determined by `sorted = sortByXConflictDegree G`, not original G
3. **Example of the bug**:
   - G = [A, B, C] with degrees: deg(A)=1, deg(B)=3, deg(C)=2
   - sorted = [B, C, A] (descending degree)
   - If B blocks A: `G.indexOf B (1) < G.indexOf A (0)` is **FALSE**
   - But `sorted.indexOf B (0) < sorted.indexOf A (2)` is **TRUE**

**Fix:**
- Rename to `gx_has_positioned_witness_internal`
- Remove from Section 5 (caller-facing documentation)
- Document in implementation notes as proof detail
- Only expose `gx_has_degree_dominant_witness` in Section 5

---

### Q35: What is exact proof for `sorted.indexOf W < sorted.indexOf S`?

**Answer: Via induction structure of `sortedGreedyAux`.**

**Proof Structure:**

1. **From `gx_has_early_witness`** (strengthened `gx_has_witness_general`):
   - Witness W is found during induction when S is added to Gx
   - Specifically: W ∈ Gy when processing sorted[k] = S

2. **From recursion structure:**
   ```lean
   sortedGreedyAux (head :: tail) Gy Gx =
     if yOverlapsAll head Gy then
       sortedGreedyAux tail Gy (head :: Gx)  -- S goes to Gx here
     else
       sortedGreedyAux tail (head :: Gy) Gx  -- W goes to Gy here
   ```

3. **Key invariant** (proven by induction):
   - At step k where sorted[k] = S is processed:
   - Gy contains elements from sorted[0..k-1] that went to Gy
   - W ∈ Gy at step k → W ∈ sorted[0..k-1]

4. **Position derivation:**
   ```lean
   have hWpos : sorted.indexOf W < sorted.indexOf S := by
     -- W was in Gy when S was processed (from gx_has_early_witness)
     -- Gy at step k contains sorted[0..k-1]
     -- W ∈ Gy → sorted.indexOf W < k
     -- k = sorted.indexOf S (by definition)
     -- Therefore sorted.indexOf W < sorted.indexOf S
   ```

5. **Technical implementation:**
   ```lean
   lemma gx_has_positioned_witness_internal (sorted : List AARectangle) 
       (hNodup : sorted.Nodup) (Gy Gx : List AARectangle) (S : AARectangle)
       (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
       (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
       ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
         sorted.indexOf W < sorted.indexOf S := by
     induction sorted generalizing Gy Gx with
     | nil => simp at hSinSorted
     | cons head tail IH =>
       by_cases hSeq : S = head
       · -- S is current element being processed
         -- Witness must be in Gy (already processed)
         -- Therefore indexOf witness < indexOf S
         ...
       · -- S is in tail
         -- Apply IH, adjust index (+1 to both sides preserves inequality)
         ...
   ```

---

### Q36: How do we derive Section 5 signature from Phase 1.1 signature?

**Answer: Use a wrapper lemma with concrete initial values.**

**Phase 1.1 (internal):**
```lean
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup) 
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx)
    (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S
```

**Section 5 (external) - REMOVED:**
- `gx_has_positioned_witness` should NOT be in Section 5
- It's internal-only

**Section 5 (external) - ONLY THIS:**
```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ 
      xConflictDegree W G ≥ xConflictDegree S G := by
  let sorted := sortByXConflictDegree G
  have hSortedNodup : sorted.Nodup := sortedNodup_of_nodup G hNodup
  have hSsorted : S ∈ sorted := mem_sortByXConflictDegree G S hSinG
  
  -- Call internal with Gy0 = [], Gx0 = []
  obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := 
    gx_has_positioned_witness_internal sorted hSortedNodup [] [] S 
      (by simp [sortedGreedy, hSinGx]) (by simp) (by simp) hSsorted
  
  -- Convert sorted.indexOf to G.indexOf for W ∈ G
  have hWmem : W ∈ G := mem_of_mem_sortByXConflictDegree W hWsorted
  
  -- Derive degree: earlier in sorted = higher degree
  have hdeg : xConflictDegree W G ≥ xConflictDegree S G := by
    -- sorted is sorted by descending xConflictDegree
    -- sorted.indexOf W < sorted.indexOf S → degree W ≥ degree S
    have hsorted := sortByXConflictDegree_sorted G
    exact List.Sorted.rel_get_of_lt hsorted hWpos ...
  
  exact ⟨W, hWgy, hWmem, hWblock, hdeg⟩
```

**Key derivation steps:**
1. `sortedGreedy G = sortedGreedyAux (sortByXConflictDegree G) [] []`
2. S ∈ sortedGreedy G.2 → S ∈ sortedGreedyAux sorted [] [].2 (with Gy0=[], Gx0=[])
3. hSnotInGy0, hSnotInGx0 trivial when Gy0=Gx0=[]
4. Position uses `sorted.indexOf` internally, but external lemma exposes degree directly

---

## 10. Summary of Fixes for Design v5

| Gap | Fix |
|-----|-----|
| #1: Wrong position property | Remove `gx_has_positioned_witness` from Section 5 (internal-only) |
| #2: Key proof step hand-waved | Add explicit induction proof structure (Section 9, Q35) |
| #3: Inconsistent signatures | Section 5 only shows wrapper with concrete initial values |
| #4: Internal/external confusion | Only `gx_has_degree_dominant_witness` in Section 5 |
| #5: Case 1 irrelevant | Remove or note that Gy0=[] makes it impossible |

---

## 11. Q37-Q39 Answers: Design v6 Fixes

### Q37: Exact Proof Structure for Case "S = head"

**Answer: Derive contradiction via Gy0 = [] analysis.**

**Key Insight:** In the main call, Gy0 = [] (empty initial accumulator).

**Case Analysis for S = head:**

**Subcase 1:** `yOverlapsAll head Gy = TRUE` (i.e., `∀ S ∈ Gy, yOverlap head S`)
- With Gy = Gy0 = [], this condition is TRUE (vacuously - no elements to check)
- Algorithm: head → Gy (first component)
- But we have `hSinGx : head ∈ Gx` (second component)
- Contradiction!

**Subcase 2:** `yOverlapsAll head Gy = FALSE`
- With Gy = [], impossible (vacuous truth can't be false)
- This case never occurs when Gy0 = []

**Proof Code:**
```lean
case pos hSeq =>  -- S = head
  simp only [sortedGreedyAux] at hSinGx
  split at hSinGx
  · -- yOverlapsAll = True case: head → Gy
    have hSource := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hSinGx
    rcases hSource with hInTail | hInInit
    · exact (List.nodup_cons.mp hNodup).1 hInTail  -- head ∉ tail
    · exact hSnotInGx0 hInInit  -- head ∉ Gx
  · -- yOverlapsAll = False case: impossible with Gy = []
    exfalso
    exact hCond (fun _ h => absurd h (List.not_mem_nil _))
```

---

### Q38: sortByXConflictDegree_sorted Infrastructure

**Answer: Add as infrastructure lemma using Mathlib's `List.sorted_insertionSort`.**

**Mathlib Lemma:**
```lean
theorem List.sorted_insertionSort {α : Type u} (r : α → α → Prop) 
    [DecidableRel r] [IsTotal α r] [IsTrans α r] (l : List α) :
    List.Sorted r (List.insertionSort r l)
```

**Implementation:**
```lean
lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G) := by
  unfold sortByXConflictDegree
  have hdec : DecidableRel (fun R S : AARectangle => 
      xConflictDegree R G ≥ xConflictDegree S G) := inferInstance
  have htotal : IsTotal AARectangle (fun R S => 
      xConflictDegree R G ≥ xConflictDegree S G) := 
    ⟨fun _ _ => Nat.le_total _ _ |> ...⟩
  have htrans : IsTrans AARectangle (fun R S => 
      xConflictDegree R G ≥ xConflictDegree S G) := 
    ⟨fun _ _ _ h1 h2 => Nat.le_trans h2 h1⟩
  exact List.sorted_insertionSort _ _
```

---

### Q39: Mathlib Lemma for Degree Derivation from Position

**Answer: Use `List.Sorted.rel_of_mem_take_of_mem_drop` with helper lemmas.**

**Mathlib Lemma:**
```lean
theorem List.Sorted.rel_of_mem_take_of_mem_drop {α : Type u} {r : α → α → Prop} 
    {l : List α} {x y : α} {i : ℕ} 
    (h : List.Sorted r l) (hx : x ∈ List.take i l) (hy : y ∈ List.drop i l) : 
    r x y
```

**Derivation:**
```lean
have hdeg : xConflictDegree W G ≥ xConflictDegree S G := by
  have hsorted := sortByXConflictDegree_sorted G
  let i := sorted.indexOf S
  have hWtake : W ∈ sorted.take i := 
    List.mem_take_of_indexOf_lt sorted W hWpos
  have hSdrop : S ∈ sorted.drop i := by
    have h : sorted.indexOf S = i := rfl
    exact List.mem_drop_of_indexOf_eq sorted S h
  exact List.Sorted.rel_of_mem_take_of_mem_drop hsorted hWtake hSdrop
```

**Required Helper Lemmas:**
```lean
lemma List.mem_take_of_indexOf_lt {α : Type} [BEq α] (l : List α) (x : α) 
    (h : l.indexOf x < i) : x ∈ l.take i

lemma List.mem_drop_of_indexOf_eq {α : Type} [BEq α] (l : List α) (x : α) 
    (h : l.indexOf x = i) : x ∈ l.drop i
```

---

## 12. Summary of Fixes for Design v6

| Gap | Fix |
|-----|-----|
| #1: sorry at S=head case | Full contradiction proof via Gy0=[] (Q37) |
| #2: sortByXConflictDegree_sorted missing | Add via List.sorted_insertionSort (Q38) |
| #3: rel_get_of_lt doesn't exist | Use rel_of_mem_take_of_mem_drop + helpers (Q39) |

**Confidence: 80%**

---

## 13. Q40-Q41 Answers: Design v7 Compilation Fixes

### Q40: Fix for `hCond` Undefined (S=head False case)

**The Problem:**
```lean
· -- yOverlapsAll = False case
  exfalso
  exact hCond (fun _ h => absurd h (List.not_mem_nil _))
```
`hCond` doesn't exist. The proof won't compile.

**The Fix:**
```lean
· -- yOverlapsAll = False case
  rename_i hcond
  have hVacuous : yOverlapsAll head Gy := fun _ hmem => absurd hmem (List.not_mem_nil _)
  exact absurd hVacuous hcond
```

**Explanation:**
- The `split at hSinGx` introduces a hypothesis `hcond : ¬yOverlapsAll head Gy`
- With Gy = Gy0 = [], `yOverlapsAll head [] = True` (vacuously: ∀ S ∈ [], ...)
- So `hcond : ¬True` which is `False`
- We prove the vacuous truth, then use `absurd` to get contradiction

---

### Q41: Fix for Missing `List.indexOf_lt_iff`

**The Problem:**
```lean
have ⟨k, hk, heq⟩ := List.indexOf_lt_iff.mp h
```
`List.indexOf_lt_iff` doesn't exist in Mathlib4.

**The Fix:** Use `List.mem_take` with existence witness:

```lean
lemma List.mem_take_of_indexOf_lt {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x < i) : x ∈ l.take i := by
  rw [List.mem_take]
  use l.indexOf x
  constructor
  · rw [List.length_take]
    exact Nat.lt_min h (List.indexOf_lt_length.2 hmem)
  · exact List.getElem_indexOf (List.indexOf_lt_length.2 hmem)

lemma List.mem_drop_of_indexOf_eq {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x = i) : x ∈ l.drop i := by
  rw [List.mem_drop]
  use 0
  constructor
  · rw [h, List.length_drop]
    have hpos : l.indexOf x < l.length := List.indexOf_lt_length.2 hmem
    omega
  · rw [h]
    have hpos : l.indexOf x < l.length := List.indexOf_lt_length.2 hmem
    simp [List.getElem_drop, List.getElem_indexOf hpos]
```

**Key Mathlib4 APIs Used:**
- `List.mem_take`: `x ∈ l.take i ↔ ∃ k, k < min i l.length ∧ l[k] = x`
- `List.mem_drop`: `x ∈ l.drop i ↔ ∃ k, k < l.drop i.length ∧ l.drop i[k] = x`
- `List.indexOf_lt_length`: `indexOf a l < length l ↔ a ∈ l`
- `List.getElem_indexOf`: `l[indexOf a l] = a` (given `indexOf a l < l.length`)

---

## 14. Summary of Fixes for Design v7

| Gap | Fix |
|-----|-----|
| #1: hCond undefined | Use split hypothesis + prove vacuous truth (Q40) |
| #2: indexOf_lt_iff missing | Helper lemma with `List.mem_take` API (Q41) |

**Confidence: 85%**

---

## 15. Q42-Q43 Answers: Design v8 Branch Swap Fix

### Q42: Correct Proof Structure for S=head Case

**Answer: The S=head proof (lines 275-294) is CORRECT.**

**Proof Structure (with Gy = Gy0 = []):**

After `simp only [sortedGreedyAux] at hSinGx` and `split at hSinGx`:

**TRUE branch (yOverlapsAll head Gy = TRUE):**
- Algorithm: `sortedGreedyAux tail (head :: Gy) Gx` → head goes to Gy
- hSinGx becomes: `head ∈ (sortedGreedyAux tail (head :: Gy) Gx).2`
- `sortedGreedyAux_gx_source` gives: `head ∈ tail ∨ head ∈ Gx`
- head ∉ tail (from `List.nodup_cons.mp hNodup`)
- head ∉ Gx0 (from hypothesis `hSnotInGx0`)
- Contradiction!

**FALSE branch (yOverlapsAll head Gy = FALSE):**
- With Gy = [], `yOverlapsAll head [] = TRUE` (vacuously)
- Split introduces `hcond : ¬TRUE = False`
- Contradiction via `absurd hVacuous hcond`

---

### Q43: Fix for S≠head Case - Branch Swap Required

**Answer: The TRUE and FALSE branches at lines 299-353 are SWAPPED.**

**Actual Algorithm Semantics (Main.lean lines 74-78):**
```lean
if ∀ S ∈ Gy, yOverlap R S then
  sortedGreedyAux rest (R :: Gy) Gx   -- TRUE → Gy (accept)
else
  sortedGreedyAux rest Gy (R :: Gx)   -- FALSE → Gx (reject)
```

**Design v7 Error (lines 301-328):**
```lean
case pos hHeadGy =>  -- hHeadGy = TRUE
  -- head goes to Gx (rejected)  ← WRONG!
  have h := IH Gy (head :: Gx) S ...  ← Gy unchanged, Gx gains head
```

**Corrected (swap with FALSE case):**
```lean
case pos hHeadGy =>  -- hHeadGy = TRUE → head goes to Gy
  have h := IH (head :: Gy) Gx S ...  -- Gy gains head, Gx unchanged
```

**Design v7 Error (lines 330-353):**
```lean
case neg hHeadGy =>  -- hHeadGy = FALSE
  -- head goes to Gy (accepted)  ← WRONG!
  have h := IH (head :: Gy) Gx S ...  ← Gy gains head
```

**Corrected (swap with TRUE case):**
```lean
case neg hHeadGy =>  -- hHeadGy = FALSE → head goes to Gx
  have h := IH Gy (head :: Gx) S ...  -- Gy unchanged, Gx gains head
```

---

## 16. Summary of Fixes for Design v8

| Issue | Lines | Fix |
|-------|-------|-----|
| TRUE branch (S≠head) | 301-328 | Swap with FALSE branch; Gy gains head |
| FALSE branch (S≠head) | 330-353 | Swap with TRUE branch; Gx gains head |
| Comments in both | All | Update semantics to match algorithm |

**Confidence: 95%**

The proof structure is correct; only the branch labeling was wrong.
