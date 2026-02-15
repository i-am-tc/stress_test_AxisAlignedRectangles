# Existing Patterns Research

## 1. Core Algorithm Structure

**Source:** `Main.lean:71-82`

```lean
noncomputable def sortedGreedyAux (sorted : List AARectangle) (Gy Gx : List AARectangle) : List AARectangle × List AARectangle :=
  match sorted with
  | [] => (Gy.reverse, Gx.reverse)
  | R :: rest =>
    if ∀ S ∈ Gy, yOverlap R S then
      sortedGreedyAux rest (R :: Gy) Gx    -- TRUE → Gy
    else
      sortedGreedyAux rest Gy (R :: Gx)    -- FALSE → Gx
```

**Key Semantics (CRITICAL for v8):**
- `yOverlapsAll = TRUE` → R goes to **Gy** (accepted)
- `yOverlapsAll = FALSE` → R goes to **Gx** (rejected)

---

## 2. Existing Witness Lemmas (Reuse)

### gx_has_witness_general (lines 928-987)
The base lemma that extracts a blocking witness.

```lean
lemma gx_has_witness_general (sorted : List AARectangle) (hNodup : sorted.Nodup) 
    (Gy Gx : List AARectangle) (R : AARectangle)
    (hRinGx : R ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hRnotInGy0 : R ∉ Gy) (hRnotInGx0 : R ∉ Gx) :
    ∃ T ∈ (sortedGreedyAux sorted Gy Gx).1, ¬yOverlap R T
```

**Usage Pattern:** This will be STRENGTHENED to `gx_has_positioned_witness_internal` which adds `sorted.indexOf T < sorted.indexOf R`.

---

## 3. Existing Infrastructure Lemmas (Reuse)

### sortedGreedyAux_gy_grows (lines 909-923)
Elements in Gy stay in Gy.

```lean
lemma sortedGreedyAux_gy_grows (sorted : List AARectangle) (Gy Gx : List AARectangle)
    (T : AARectangle) (hT : T ∈ Gy) :
    T ∈ (sortedGreedyAux sorted Gy Gx).1
```

### sortedGreedyAux_gx_source (lines 687-710)
Tracks where Gx elements come from.

```lean
lemma sortedGreedyAux_gx_source (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).2) :
    R ∈ sorted ∨ R ∈ Gx
```

### sortedGreedyAux_gy_source (lines 662-685)
Tracks where Gy elements come from.

```lean
lemma sortedGreedyAux_gy_source (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).1) :
    R ∈ sorted ∨ R ∈ Gy
```

### sortByXConflictDegree_mem (lines 602-605)
Membership equivalence after sorting.

```lean
lemma sortByXConflictDegree_mem (G : List AARectangle) (R : AARectangle) :
    R ∈ sortByXConflictDegree G ↔ R ∈ G
```

---

## 4. Existing Induction Patterns

The `gx_has_witness_general` proof uses the standard induction pattern that will be reused:

```lean
induction sorted generalizing Gy Gx with
| nil => -- base case contradiction
| cons head tail IH =>
  by_cases hCond : ∀ S ∈ Gy, yOverlap head S
  case pos =>
    rw [if_pos hCond] at hRinGx ⊢
    by_cases hReq : R = head
    case pos => -- R = head, derive contradiction
    case neg => -- R ≠ head, apply IH
  case neg =>
    rw [if_neg hCond] at hRinGx ⊢
    -- Extract witness, apply IH
```

**Key: The TRUE branch adds head to Gy, FALSE branch adds head to Gx.**

---

## 5. Existing Helper Functions

### sortByXConflictDegree (line 63-64)
```lean
noncomputable def sortByXConflictDegree (G : List AARectangle) : List AARectangle :=
  List.insertionSort (fun R S => xConflictDegree R G ≥ xConflictDegree S G) G
```

### sortedGreedy (lines 81-82)
```lean
noncomputable def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle :=
  sortedGreedyAux (sortByXConflictDegree G) [] []
```

---

## 6. Coding Conventions

1. **Proof structure:** Use `induction ... generalizing Gy Gx` for sortedGreedyAux lemmas
2. **Case splitting:** Use `by_cases hCond : ∀ S ∈ Gy, yOverlap head S` at recursion points
3. **Membership:** Use `sortedGreedyAux_gx_source` / `_gy_source` for tracking origins
4. **Nodup propagation:** Extract via `(List.nodup_cons.mp hNodup).1` and `.2`
5. **Index arithmetic:** For cons case, `indexOf x (head :: tail) = 1 + tail.indexOf x` when `x ≠ head`

---

## 7. Files to Modify

| File | Lines | Change |
|------|-------|--------|
| `Main.lean` | 336-342 | Replace `processing_order_degree` sorry with new implementation |
| `Main.lean` | 850-1050 | Update 5 callers to use `gx_has_degree_dominant_witness` |

---

## 8. Integration Points

The new `gx_has_degree_dominant_witness` lemma will be called from:
1. `processing_order_degree` (line 336)
2. `S_goes_to_Gy_when_T_blocks_R` (line 1030-1053)
3. `R_goes_to_Gy_when_U_blocks_S` (similar structure)
4. `higher_degree_rects_to_Gy` (line 850-888)
5. `shared_blocker_goes_to_Gy` (line 1066-1114)
6. `gy_blocker_processed_before` (line 1267-1286)

All callers currently use the old pattern:
```lean
have hWdeg := processing_order_degree G hNodup W R hWinGy hRinGx hWinG hRinG hWitness
```

New pattern:
```lean
obtain ⟨W, hWinGy, hWinG, hWitness, hWdeg⟩ := 
  gx_has_degree_dominant_witness G hNodup R hRinGx hRinG
```
