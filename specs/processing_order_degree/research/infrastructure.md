# Required Infrastructure Lemmas

## 1. NEW: sortByXConflictDegree_sorted

**Location:** Add after `sortByXConflictDegree_mem` (around line 605)

**Signature:**
```lean
lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G)
```

**Proof Strategy:**
```lean
lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G) 
                 (sortByXConflictDegree G) := by
  unfold sortByXConflictDegree
  -- Use Mathlib's List.sorted_insertionSort
  -- Required: DecidableRel, IsTotal, IsTrans for the relation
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

## 2. NEW: Helper Lemmas for indexOf → take/drop

**Location:** Add after `sortByXConflictDegree_sorted`

### mem_take_of_indexOf_lt
```lean
lemma List.mem_take_of_indexOf_lt {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x < i) : x ∈ l.take i := by
  rw [List.mem_take]
  use l.indexOf x
  constructor
  · rw [List.length_take]
    exact Nat.lt_min h (List.indexOf_lt_length.2 hmem)
  · exact List.getElem_indexOf (List.indexOf_lt_length.2 hmem)
```

### mem_drop_of_indexOf_eq
```lean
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

**Mathlib4 APIs Used:**
- `List.mem_take`: `x ∈ l.take i ↔ ∃ k, k < min i l.length ∧ l[k] = x`
- `List.mem_drop`: `x ∈ l.drop i ↔ ∃ k, k < l.drop i.length ∧ l.drop i[k] = x`
- `List.indexOf_lt_length`: `indexOf a l < length l ↔ a ∈ l`
- `List.getElem_indexOf`: `l[indexOf a l] = a`

---

## 3. NEW: sortedNodup_of_nodup (or use existing pattern)

**Location:** Add near line 600

**Signature:**
```lean
lemma sortedNodup_of_nodup (G : List AARectangle) (hNodup : G.Nodup) :
    (sortByXConflictDegree G).Nodup
```

**Proof:**
```lean
lemma sortedNodup_of_nodup (G : List AARectangle) (hNodup : G.Nodup) :
    (sortByXConflictDegree G).Nodup := by
  unfold sortByXConflictDegree
  exact List.nodup_insertionSort _ hNodup
```

---

## 4. NEW: gx_has_positioned_witness_internal

**Location:** Add after `gx_has_witness_general` (around line 990)

**Signature:**
```lean
lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧ 
      sorted.indexOf W < sorted.indexOf S
```

**Proof Structure (from Design v8):**
- Base case (nil): `simp at hSinSorted`
- Cons case: 
  - `by_cases hSeq : S = head`
  - `case pos`: Derive contradiction via Gy = Gy0 = [] analysis
  - `case neg`: 
    - `by_cases hHeadGy : yOverlapsAll head Gy`
    - TRUE branch: `IH (head :: Gy) Gx` (head goes to Gy)
    - FALSE branch: `IH Gy (head :: Gx)` (head goes to Gx)

---

## 5. NEW: gx_has_degree_dominant_witness (External API)

**Location:** Add after `gx_has_positioned_witness_internal`

**Signature:**
```lean
lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ 
      xConflictDegree W G ≥ xConflictDegree S G
```

**Proof Structure:**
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
    have hWtake : W ∈ sorted.take i := 
      List.mem_take_of_indexOf_lt hWsorted hWpos
    have hSdrop : S ∈ sorted.drop i := by
      have h : sorted.indexOf S = i := rfl
      exact List.mem_drop_of_indexOf_eq hSsorted h
    exact List.Sorted.rel_of_mem_take_of_mem_drop hsorted hWtake hSdrop
  
  exact ⟨W, hWgy, hWmem, hWblock, hdeg⟩
```

---

## 6. Dependency Graph

```
sortByXConflictDegree_sorted
    └── List.sorted_insertionSort (Mathlib)

mem_take_of_indexOf_lt
mem_drop_of_indexOf_eq
    └── List.mem_take, List.mem_drop, List.indexOf_lt_length, List.getElem_indexOf (Mathlib)

sortedNodup_of_nodup
    └── List.nodup_insertionSort (Mathlib)

gx_has_positioned_witness_internal
    ├── gx_has_witness_general (existing, strengthen)
    ├── sortedGreedyAux_gy_grows (existing)
    ├── sortedGreedyAux_gx_source (existing)
    └── List.indexOf_cons_ne (Mathlib)

gx_has_degree_dominant_witness
    ├── gx_has_positioned_witness_internal
    ├── sortByXConflictDegree_sorted
    ├── mem_take_of_indexOf_lt
    ├── mem_drop_of_indexOf_eq
    └── List.Sorted.rel_of_mem_take_of_mem_drop (Mathlib)
```

---

## 7. Mathlib Dependencies to Import

All required Mathlib lemmas should be available via `import Mathlib`. Key lemmas:
- `List.sorted_insertionSort`
- `List.nodup_insertionSort`
- `List.indexOf_lt_length`
- `List.getElem_indexOf`
- `List.mem_take` / `List.mem_drop`
- `List.Sorted.rel_of_mem_take_of_mem_drop`
- `List.indexOf_cons_ne`
