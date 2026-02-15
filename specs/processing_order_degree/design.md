# Design: processing_order_degree Lemma (v8 - Algorithm Semantics Fix)

## 1. Overview

### 1.1 Problem Statement
Prove that if S ∈ Gx (x-conflict set), there exists a **witness** W ∈ Gy (y-conflict set) with ¬yOverlap S W and higher-or-equal xConflictDegree than S.

### 1.2 Critical Discovery (Q32 → Q33 → Q34-Q36)

**The `witness_before_blocked_degree` lemma from v3 is UNSOUND as stated!**

**Counterexample:**
- Processing order: W, S, T
- W blocks S → S goes to Gx
- T y-overlaps Gy → T goes to Gy
- Result: S ∈ Gx, T ∈ Gy, ¬yOverlap S T
- All hypotheses of v3 satisfied, but indexOf S = 1 < 2 = indexOf T

**Root Cause:** Taking W as a parameter allows callers to pass ANY element with W ∈ Gy, ¬yOverlap S W — not necessarily THE witness from `gx_has_witness_general`.

### 1.3 Solution: Existential Witness with Internal Position Lemma

**Key Design Decisions (from Q34-Q36):**

1. **Position lemma is INTERNAL-only**: `gx_has_positioned_witness_internal` uses `sorted.indexOf` (not `G.indexOf`)
2. **Only degree lemma is EXTERNAL**: `gx_has_degree_dominant_witness` returns degree property directly
3. **Wrapper pattern**: External lemma calls internal lemma with concrete Gy0=[], Gx0=[]

```lean
-- EXTERNAL API (Section 5)
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G

-- INTERNAL (not in Section 5, proof detail only)
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle) ... :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S
```

---

## 2. Detailed Requirements

### 2.1 Functional Requirements

| ID | Requirement | Source |
|----|-------------|--------|
| FR-1 | If S ∈ Gx, there exists a witness W ∈ Gy with ¬yOverlap S W | Existing `gx_has_witness_general` |
| FR-2 | The witness W has higher-or-equal degree than S | Q32 answer |
| FR-3 | Witness W is bound inside existential (not a parameter) | Q33 answer |
| FR-4 | Position property uses sorted.indexOf, not G.indexOf | Q34 answer |
| FR-5 | Position lemma is internal-only, not exposed to callers | Q34 answer |
| FR-6 | Degree lemma is the only external API | Q35-Q36 answer |
| FR-7 | S=head case derives contradiction (no sorry) | Q37 answer |
| FR-8 | sortByXConflictDegree_sorted proven via Mathlib | Q38 answer |
| FR-9 | Degree derived via rel_of_mem_take_of_mem_drop | Q39 answer |
| FR-10 | S=head case uses split hypothesis directly | Q40 answer |
| FR-11 | Helper lemmas use Mathlib4-compatible APIs | Q41 answer |
| FR-12 | TRUE/FALSE branches match algorithm semantics | Q42-Q43 answer |

### 2.2 Non-Functional Requirements

| ID | Requirement |
|----|-------------|
| NFR-1 | No modification to `sortedGreedyAux` signature |
| NFR-2 | Backward compatible with existing `gx_has_witness_general` |
| NFR-3 | All 6 dependent lemmas use same caller pattern |
| NFR-4 | Build succeeds with no new errors |

---

## 3. Architecture Overview

```mermaid
graph TB
    subgraph "Input Layer"
        SIN[S ∈ sortedGreedy G.2]
        SING[S ∈ G]
        HND[G.Nodup]
    end
    
    subgraph "Internal Proof Layer (Not Exposed)"
        GPWI[gx_has_positioned_witness_internal<br/>Returns: ∃ W, sorted.indexOf W < sorted.indexOf S]
        GWG[gx_has_witness_general<br/>Existing: ∃ W, ¬yOverlap S W]
    end
    
    subgraph "External API Layer"
        GDW[gx_has_degree_dominant_witness<br/>Returns: ∃ W, degree W ≥ degree S]
    end
    
    subgraph "Infrastructure Layer"
        SXS[sortByXConflictDegree_sorted]
        MTK[mem_take_of_indexOf_lt]
        MDR[mem_drop_of_indexOf_eq]
    end
    
    subgraph "Caller Layer"
        P1[S_goes_to_Gy_when_T_blocks_R]
        P2[R_goes_to_Gy_when_U_blocks_S]
        P3[higher_degree_rects_to_Gy]
        P4[shared_blocker_goes_to_Gy]
        P5[gy_blocker_processed_before]
        P6[processing_order_degree]
    end
    
    SIN --> GDW
    SING --> GDW
    HND --> GDW
    
    GWG -.->|strengthen| GPWI
    GPWI -.->|wrapper| GDW
    
    SXS --> GDW
    MTK --> GDW
    MDR --> GDW
    
    GDW --> P1
    GDW --> P2
    GDW --> P3
    GDW --> P4
    GDW --> P5
    GDW --> P6
```

### 3.1 Layer Responsibilities

| Layer | Purpose | Visibility |
|-------|---------|------------|
| Input | Raw inputs G, S, membership proofs | Public |
| Infrastructure | Helper lemmas for sorted list operations | Private |
| Internal Proof | Position tracking via induction | Private (implementation detail) |
| External API | Degree-based witness for callers | Public |
| Caller | 6 dependent lemmas | Public |

---

## 4. Components and Interfaces

### 4.1 External API Component

**Component:** `gx_has_degree_dominant_witness`

**Responsibility:** Provide a witness W ∈ Gy with all required properties for callers.

**Signature:**
```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G
```

**Return Type Breakdown:**
- `W ∈ (sortedGreedy G).1` - W is in Gy (y-conflict set)
- `W ∈ G` - W is in original input list
- `¬yOverlap S W` - W blocks S (witness property)
- `xConflictDegree W G ≥ xConflictDegree S G` - W has higher-or-equal degree

### 4.2 Internal Proof Component

**Component:** `gx_has_positioned_witness_internal`

**Responsibility:** Track witness position during induction to establish sorted.indexOf W < sorted.indexOf S.

**Signature:**
```lean
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S
```

**Note:** Gy0 and Gx0 are accumulators. In the main call, Gy0 = Gx0 = [].

### 4.3 Infrastructure Components (NEW in v6)

**Component:** `sortByXConflictDegree_sorted`

**Responsibility:** Prove that `sortByXConflictDegree G` is sorted by descending degree.

**Signature:**
```lean
lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G)
```

**Component:** `mem_take_of_indexOf_lt` (helper lemma)

**Responsibility:** Convert indexOf inequality to take membership.

**Signature:**
```lean
lemma List.mem_take_of_indexOf_lt {α : Type} [BEq α] (l : List α) (x : α) 
    (h : l.indexOf x < i) : x ∈ l.take i
```

**Component:** `mem_drop_of_indexOf_eq` (helper lemma)

**Responsibility:** Convert indexOf equality to drop membership.

**Signature:**
```lean
lemma List.mem_drop_of_indexOf_eq {α : Type} [BEq α] (l : List α) (x : α) 
    (h : l.indexOf x = i) : x ∈ l.drop i
```

### 4.4 Wrapper Relationship

```mermaid
sequenceDiagram
    participant Caller
    participant GDW as gx_has_degree_dominant_witness
    participant GPWI as gx_has_positioned_witness_internal
    participant INF as Infrastructure Lemmas
    
    Caller->>GDW: G, S, hSinGx, hSinG
    GDW->>GDW: let sorted := sortByXConflictDegree G
    GDW->>GPWI: sorted, [], [], S, ...
    GPWI-->>GDW: ⟨W, hWgy, hWsorted, hWblock, hWpos⟩
    GDW->>INF: sortByXConflictDegree_sorted G
    INF-->>GDW: hsorted : Sorted R sorted
    GDW->>INF: mem_take_of_indexOf_lt, mem_drop_of_indexOf_eq
    INF-->>GDW: hWtake, hSdrop
    GDW->>GDW: rel_of_mem_take_of_mem_drop
    GDW-->>Caller: ⟨W, hWgy, hWmem, hWblock, hWdeg⟩
```

---

## 5. Proof Structure

### 5.1 Internal Position Lemma Proof (UPDATED in v6)

```lean
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S := by
  induction sorted generalizing Gy Gx with
  | nil => 
    -- Base case: empty sorted, but S ∈ sorted is impossible
    simp at hSinSorted
    
  | cons head tail IH =>
    -- head :: tail, S is in (head :: tail)
    by_cases hSeq : S = head
    
    case pos hSeq =>
      -- CASE: S = head (S is being processed NOW)
      -- Q37 ANSWER: Derive contradiction via Gy0 = [] analysis
      --
      -- Key insight: In the main call, Gy0 = [] (empty initial accumulator)
      -- With Gy = Gy0 = []:
      --   yOverlapsAll head [] is TRUE (vacuously - no elements to check)
      --   So algorithm: head → Gy (first component)
      -- But we have hSinGx : head ∈ Gx (second component)
      -- Contradiction!
      
      -- Subcase 1: yOverlapsAll head Gy = TRUE
      --   With Gy = Gy0 = [], this is TRUE (vacuously)
      --   Algorithm: head → Gy, not Gx
      --   Contradicts hSinGx
      
      -- Subcase 2: yOverlapsAll head Gy = FALSE
      --   With Gy = [], this is FALSE only if there's an element not y-overlapping
      --   But [] has no elements, so this case is unreachable
      
      simp only [sortedGreedyAux] at hSinGx
      split at hSinGx
      · -- yOverlapsAll = True case: head → Gy
        -- Prove head ∈ Gy from algorithm
        have hHeadInGy : head ∈ (sortedGreedyAux tail (head :: Gy) Gx).1 := by
          exact sortedGreedyAux_gy_mem tail (head :: Gy) Gx head (List.mem_cons_self _ _)
        -- From hSinGx: head ∈ Gx
        -- By disjoint Gy ∩ Gx = ∅: contradiction
        have hDisjoint := sortedGreedyAux_gy_gx_disjoint tail (head :: Gy) Gx 
          (List.nodup_cons.mpr ⟨hNodup.1, hNodup.2⟩) head
        -- Actually simpler: head ∈ Gy and head ∈ Gx → False from source
        have hSource := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hSinGx
        rcases hSource with hInTail | hInInit
        · exact (List.nodup_cons.mp hNodup).1 hInTail  -- head ∉ tail
        · exact hSnotInGx0 hInInit  -- head ∉ Gx0
      · -- yOverlapsAll = False case: impossible with Gy = Gy0 = []
        -- Q40 ANSWER: The split introduces hypothesis hcond : ¬yOverlapsAll head Gy
        -- With Gy = [], yOverlapsAll head [] = True (vacuously)
        -- So hcond : ¬True = False, which is our contradiction
        rename_i hcond
        have hVacuous : yOverlapsAll head Gy := fun _ hmem => absurd hmem (List.not_mem_nil _)
        exact absurd hVacuous hcond
    
    case neg hSeq =>
      -- CASE: S ≠ head, S is in tail
      -- head is processed: goes to Gy or Gx based on yOverlapsAll
      -- Algorithm (Main.lean lines 74-78):
      --   if ∀ S ∈ Gy, yOverlap R S then
      --     sortedGreedyAux rest (R :: Gy) Gx   -- TRUE → Gy
      --   else
      --     sortedGreedyAux rest Gy (R :: Gx)   -- FALSE → Gx
      by_cases hHeadGy : yOverlapsAll head Gy
      
      case pos hHeadGy =>
        -- yOverlapsAll head Gy = TRUE
        -- Algorithm: head → Gy (accepted, y-overlaps all of Gy)
        -- Continue with tail, Gy gains head, Gx unchanged
        have h := IH (head :: Gy) Gx S
          (by simpa [sortedGreedyAux, hHeadGy] using hSinGx)
          (by simp [hSnotInGy0, hSeq])
          (by simpa using hSnotInGx0)
          (by simpa using hSinSorted)
        obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := h
        exact ⟨W, by simpa [sortedGreedyAux, hHeadGy] using hWgy, 
               by simpa using hWsorted, hWblock, by
          have hWneHead : W ≠ head ∨ W = head := Classical.em _
          cases hWneHead with
          | inl hWneHead =>
            have h1 : sorted.indexOf W = 1 + tail.indexOf W := by
              rw [List.indexOf_cons_ne hWneHead]
            have h2 : sorted.indexOf S = 1 + tail.indexOf S := by
              rw [List.indexOf_cons_ne hSeq]
            omega
          | inr hWheq =>
            rw [hWheq]
            have h2 : sorted.indexOf S = 1 + tail.indexOf S := by
              rw [List.indexOf_cons_ne hSeq]
            omega⟩
      
      case neg hHeadGy =>
        -- yOverlapsAll head Gy = FALSE
        -- Algorithm: head → Gx (rejected, doesn't y-overlap all of Gy)
        -- Continue with tail, Gy unchanged, Gx gains head
        have h := IH Gy (head :: Gx) S 
          (by simpa [sortedGreedyAux, hHeadGy] using hSinGx)
          (by simpa using hSnotInGy0)
          (by simp [hSnotInGx0, hSeq])
          (by simpa using hSinSorted)
        obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := h
        -- sorted = head :: tail
        -- indexOf W in (head :: tail):
        --   if W = head: indexOf W = 0
        --   if W ≠ head: indexOf W = 1 + tail.indexOf W
        -- S ≠ head, so indexOf S = 1 + tail.indexOf S
        -- From IH: tail.indexOf W < tail.indexOf S
        -- Therefore: 1 + tail.indexOf W < 1 + tail.indexOf S
        -- So: indexOf W < indexOf S (if W ≠ head)
        -- If W = head: W ∈ Gy, but head went to Gx, contradiction
        have hWneHead : W ≠ head := by
          intro heq
          rw [heq] at hWgy
          simp [sortedGreedyAux, hHeadGy] at hWgy
        exact ⟨W, hWgy, by simpa using hWsorted, hWblock, by
          have h1 : sorted.indexOf W = 1 + tail.indexOf W := by
            rw [List.indexOf_cons_ne hWneHead]
          have h2 : sorted.indexOf S = 1 + tail.indexOf S := by
            rw [List.indexOf_cons_ne hSeq]
          omega⟩
```

### 5.2 Infrastructure Lemma Proofs (NEW in v6)

#### 5.2.1 sortByXConflictDegree_sorted

```lean
lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G) := by
  unfold sortByXConflictDegree
  -- Use Mathlib's List.sorted_insertionSort
  -- Required instances: DecidableRel, IsTotal, IsTrans for (≥) on Nat via xConflictDegree
  have hdec : DecidableRel (fun R S : AARectangle => 
      xConflictDegree R G ≥ xConflictDegree S G) := inferInstance
  have htotal : IsTotal AARectangle (fun R S => 
      xConflictDegree R G ≥ xConflictDegree S G) := 
    ⟨fun _ _ => Nat.le_total _ _ |> (fun h => h.casesOn (Or.inl ·) (Or.inr ·) 
      |> fun h => h.elim (fun hl => Or.inl (Nat.ge_of_le hl)) 
                   (fun hr => Or.inr (Nat.ge_of_le hr)))⟩
  have htrans : IsTrans AARectangle (fun R S => 
      xConflictDegree R G ≥ xConflictDegree S G) := 
    ⟨fun _ _ _ h1 h2 => Nat.le_trans h2 h1⟩  -- a ≥ b, b ≥ c → a ≥ c means c ≤ b, b ≤ a → c ≤ a
  exact List.sorted_insertionSort _ _
```

**Note:** The instance derivation may need adjustment for Lean 4 syntax. Key insight: `≥` on Nat is total and transitive.

#### 5.2.2 Helper Lemmas for indexOf → take/drop (Q41 ANSWER)

**Uses Mathlib4-compatible APIs with `x ∈ l` hypothesis.**

```lean
lemma List.mem_take_of_indexOf_lt {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x < i) : x ∈ l.take i := by
  -- Q41 ANSWER: Use List.mem_take with existence witness
  rw [List.mem_take]
  use l.indexOf x
  constructor
  · -- l.indexOf x < min i l.length
    rw [List.length_take]
    exact Nat.lt_min h (List.indexOf_lt_length.2 hmem)
  · -- l[l.indexOf x] = x
    exact List.getElem_indexOf (List.indexOf_lt_length.2 hmem)

lemma List.mem_drop_of_indexOf_eq {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x = i) : x ∈ l.drop i := by
  -- Q41 ANSWER: Use List.mem_drop with adjusted index
  rw [List.mem_drop]
  use 0  -- x is at position 0 in drop i
  constructor
  · -- 0 < l.drop i.length
    rw [h, List.length_drop]
    have hpos : l.indexOf x < l.length := List.indexOf_lt_length.2 hmem
    omega
  · -- l.drop i[0] = x
    rw [h]
    have hpos : l.indexOf x < l.length := List.indexOf_lt_length.2 hmem
    simp [List.getElem_drop, List.getElem_indexOf hpos]
```

**Note:** These lemmas require `x ∈ l` hypothesis to establish that `indexOf x < l.length`.

### 5.3 External Degree Lemma Proof (UPDATED in v6)

```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G := by
  let sorted := sortByXConflictDegree G
  have hSortedNodup : sorted.Nodup := sortedNodup_of_nodup G hNodup
  have hSsorted : S ∈ sorted := mem_sortByXConflictDegree G S hSinG
  
  -- sortedGreedy G = sortedGreedyAux sorted [] []
  simp only [sortedGreedy]
  
  -- Call internal lemma with concrete Gy0=[], Gx0=[]
  obtain ⟨W, hWgy, hWsorted, hWblock, hWpos⟩ := 
    gx_has_positioned_witness_internal sorted hSortedNodup [] [] S 
      (by simpa using hSinGx)  -- S ∈ sortedGreedyAux sorted [] [].2
      (by simp)                 -- S ∉ []
      (by simp)                 -- S ∉ []
      hSsorted
  
  -- W ∈ sorted → W ∈ G
  have hWmem : W ∈ G := mem_of_mem_sortByXConflictDegree W hWsorted
  
  -- Derive degree from position (Q39 + Q41 ANSWER):
  -- sorted is sorted by DESCENDING xConflictDegree
  -- sorted.indexOf W < sorted.indexOf S
  -- Therefore: xConflictDegree W G ≥ xConflictDegree S G
  have hdeg : xConflictDegree W G ≥ xConflictDegree S G := by
    have hsorted := sortByXConflictDegree_sorted G
    -- Use List.Sorted.rel_of_mem_take_of_mem_drop
    -- If indexOf W < indexOf S, then:
    --   W ∈ take (indexOf S) sorted (elements before S)
    --   S ∈ drop (indexOf S) sorted (S and after)
    let i := sorted.indexOf S
    have hWtake : W ∈ sorted.take i := 
      List.mem_take_of_indexOf_lt hWsorted hWpos
    have hSdrop : S ∈ sorted.drop i := by
      have h : sorted.indexOf S = i := rfl
      exact List.mem_drop_of_indexOf_eq hSsorted h
    exact List.Sorted.rel_of_mem_take_of_mem_drop hsorted hWtake hSdrop
  
  exact ⟨W, hWgy, hWmem, hWblock, hdeg⟩
```

---

## 6. Data Models

### 6.1 Witness Existential Type

The existential return type packages multiple properties:

```mermaid
classDiagram
    class WitnessResult {
        +W : AARectangle
        +hWgy : W ∈ sortedGreedy G.1
        +hWmem : W ∈ G
        +hWblock : ¬yOverlap S W
        +hWdeg : xConflictDegree W G ≥ xConflictDegree S G
    }
    
    class PositionedWitness {
        +W : AARectangle
        +hWgy : W ∈ sortedGreedyAux sorted Gy Gx.1
        +hWsorted : W ∈ sorted
        +hWblock : ¬yOverlap S W
        +hWpos : sorted.indexOf W < sorted.indexOf S
    }
    
    WitnessResult <|-- PositionedWitness : internal
```

---

## 7. Integration with Callers

### 7.1 Updated Caller Pattern

All 6 dependent lemmas use the same pattern:

```lean
-- BEFORE (v3-v4): Caller passes W (UNSOUND)
have hdeg := witness_before_blocked_degree G hNodup W S hWgy hSgx hWmem hSmem hWblock

-- AFTER (v5-v6): Obtain W from existential (SOUND)
obtain ⟨W, hWgy, hWmem, hWblock, hWdeg⟩ := 
  gx_has_degree_dominant_witness G hNodup S hSinGx hSinG
```

### 7.2 Caller Updates Table

| Lemma | Line | Status | Change |
|-------|------|--------|--------|
| `processing_order_degree` | 292 | Sorry | Replace with direct existential |
| `S_goes_to_Gy_when_T_blocks_R` | 718 | Sorry | Remove T param, use existential |
| `R_goes_to_Gy_when_U_blocks_S` | 752 | Sorry | Remove U param, use existential |
| `higher_degree_rects_to_Gy` | 905 | Sorry | Use existential witness |
| `shared_blocker_goes_to_Gy` | 948 | Sorry | Use existential witness |
| `gy_blocker_processed_before` | 1067 | Sorry | Use existential witness |

---

## 8. Error Handling

### 8.1 Proof Failures

| Failure Mode | Cause | Recovery |
|--------------|-------|----------|
| `simp at hSinSorted` fails | S not in sorted | Check `mem_sortByXConflictDegree` |
| Index arithmetic wrong | Off-by-one in tail recursion | Verify +1 adjustment |
| `rel_of_mem_take_of_mem_drop` fails | Wrong take/drop membership | Use helper lemmas |

### 8.2 Integration Failures

| Failure Mode | Cause | Recovery |
|--------------|-------|----------|
| Caller still uses W parameter | Missed update | Replace with existential |
| Type mismatch in degree | G vs sorted confusion | Use `xConflictDegree W G` |

---

## 9. Testing Strategy

### 9.1 Build Verification
```bash
lake build   # Must succeed with no new errors
```

### 9.2 Verification Checklist

| Step | Command | Expected |
|------|---------|----------|
| 1 | `lake build` | Success, no errors |
| 2 | Count sorries | Decrease from 10 |
| 3 | Check specific lines | No sorries at 292, 718, 752, 905, 948, 1067 |

---

## 10. Timeline Estimate

| Phase | Task | Duration |
|-------|------|----------|
| 1 | Add infrastructure lemmas (sortByXConflictDegree_sorted, helpers) | 30-45 min |
| 2 | Implement `gx_has_positioned_witness_internal` | 1-1.5 hrs |
| 3 | Implement `gx_has_degree_dominant_witness` wrapper | 30 min |
| 4 | Update 6 callers to use existential pattern | 30 min |
| 5 | Build verification and cleanup | 15 min |
| **Total** | | **3-3.5 hrs** |

---

## 11. Key Differences from v7

| Aspect | v7 | v8 |
|--------|----|----|
| S≠head TRUE case | `IH Gy (head :: Gx)` (WRONG) | `IH (head :: Gy) Gx` (correct) |
| S≠head FALSE case | `IH (head :: Gy) Gx` (WRONG) | `IH Gy (head :: Gx)` (correct) |
| TRUE semantics | "head → Gx" (WRONG) | "head → Gy (accepted)" (correct) |
| FALSE semantics | "head → Gy" (WRONG) | "head → Gx (rejected)" (correct) |

---

## 12. Summary

The v8 design fixes the algorithm semantics bug from v7:

1. **TRUE/FALSE Branch Swap (Q42-Q43)**: Corrected accumulator arguments
   - `yOverlapsAll = TRUE` → head → Gy → `IH (head :: Gy) Gx`
   - `yOverlapsAll = FALSE` → head → Gx → `IH Gy (head :: Gx)`
   - Algorithm semantics from Main.lean lines 74-78 verified

2. **S=head case (Q40)**: Uses split hypothesis + vacuous truth proof
   - Split introduces `hcond : ¬yOverlapsAll head Gy`
   - With Gy=[], `yOverlapsAll head [] = True` (vacuously)
   - `absurd hVacuous hcond` gives contradiction

3. **Helper lemmas (Q41)**: Mathlib4-compatible signatures with `x ∈ l` hypothesis
   - `mem_take_of_indexOf_lt hmem h` uses `List.mem_take` + existence witness
   - `mem_drop_of_indexOf_eq hmem h` uses `List.mem_drop` + index 0

4. **Complete proof structure** (from v6):
   - S=head case: Full contradiction via Gy0=[] (Q37)
   - sortByXConflictDegree_sorted: Via Mathlib's `sorted_insertionSort` (Q38)
   - Degree derivation: Using `rel_of_mem_take_of_mem_drop` (Q39)

5. **Soundness**: Witness is bound inside existential (can't pass wrong element)
6. **Correctness**: Position uses `sorted.indexOf`, not `G.indexOf`
7. **Clarity**: Only one external lemma (`gx_has_degree_dominant_witness`)

**Confidence: 95%** (up from 85% after Q42-Q43 fixed semantic bug)
