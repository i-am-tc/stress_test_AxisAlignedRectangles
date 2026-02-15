# Implementation Context: processing_order_degree (v8)

## Summary

The design v8 has been APPROVED. This document provides implementation context for the Builder.

**Goal:** Implement `gx_has_degree_dominant_witness` lemma which proves that if S ∈ Gx, there exists a witness W ∈ Gy with higher-or-equal xConflictDegree than S.

**Impact:** Replaces 6 sorries across Main.lean (lines 336, 850, 888, 1053, 1109, 1114, 1267, 1286).

---

## Key Design Decisions

1. **Internal vs External Lemmas:**
   - `gx_has_positioned_witness_internal`: INTERNAL, tracks `sorted.indexOf W < sorted.indexOf S`
   - `gx_has_degree_dominant_witness`: EXTERNAL, returns degree property directly

2. **Existential Witness (from Q33):**
   - Witness W is bound inside existential - callers cannot pass "wrong element"
   - This fixes the counterexample from v2-v4 designs

3. **Position via sorted.indexOf (from Q34):**
   - Use `sorted = sortByXConflictDegree G`, not original G
   - Position in sorted list determines degree order

4. **Algorithm Semantics (from Q42-Q43):**
   - TRUE: `yOverlapsAll head Gy = True` → head → **Gy** (accepted)
   - FALSE: `yOverlapsAll head Gy = False` → head → **Gx** (rejected)

---

## Implementation Order

### Phase 1: Infrastructure Lemmas (~30 min)

1. `sortedNodup_of_nodup` - prove sorted list preserves nodup
2. `sortByXConflictDegree_sorted` - prove sorted by descending degree
3. `mem_take_of_indexOf_lt` - indexOf < i → x ∈ take i
4. `mem_drop_of_indexOf_eq` - indexOf = i → x ∈ drop i

### Phase 2: Internal Position Lemma (~1.5 hrs)

5. `gx_has_positioned_witness_internal` - the main induction proof
   - Strengthen `gx_has_witness_general` with position tracking
   - S=head case: derive contradiction via Gy=[] analysis
   - S≠head case: apply IH with correct accumulator updates

### Phase 3: External API (~30 min)

6. `gx_has_degree_dominant_witness` - wrapper calling internal lemma
   - Convert position to degree using `rel_of_mem_take_of_mem_drop`

### Phase 4: Update Callers (~30 min)

Replace old pattern:
```lean
have hWdeg := processing_order_degree G hNodup W R hWinGy hRinGx hWinG hRinG hWitness
```

With new pattern:
```lean
obtain ⟨W, hWinGy, hWinG, hWitness, hWdeg⟩ := 
  gx_has_degree_dominant_witness G hNodup R hRinGx hRinG
```

---

## Critical Code Locations

| Component | Location | Status |
|-----------|----------|--------|
| `sortedGreedyAux` def | Main.lean:71-78 | Reference |
| `gx_has_witness_general` | Main.lean:928-987 | Base to strengthen |
| `sortedGreedyAux_gy_grows` | Main.lean:909-923 | Reuse |
| `sortedGreedyAux_gx_source` | Main.lean:687-710 | Reuse |
| `sortByXConflictDegree_mem` | Main.lean:602-605 | Reuse |
| `processing_order_degree` | Main.lean:336-342 | Replace sorry |
| 5 caller lemmas | Main.lean:850-1300 | Update to new pattern |

---

## Algorithm Semantics Reference

**From Main.lean:74-78:**
```lean
if ∀ S ∈ Gy, yOverlap R S then
  sortedGreedyAux rest (R :: Gy) Gx   -- TRUE → Gy
else
  sortedGreedyAux rest Gy (R :: Gx)   -- FALSE → Gx
```

**CRITICAL:** Design v8 correctly reflects this semantics:
- TRUE branch in S≠head case: `IH (head :: Gy) Gx` (head added to Gy)
- FALSE branch in S≠head case: `IH Gy (head :: Gx)` (head added to Gx)

---

## Proof Structure: gx_has_positioned_witness_internal

```
induction sorted generalizing Gy Gx with
| nil => simp at hSinSorted
| cons head tail IH =>
  by_cases hSeq : S = head
  · -- S = head case
    simp only [sortedGreedyAux] at hSinGx
    split at hSinGx
    · -- TRUE branch: head → Gy
      -- Prove contradiction: head ∈ Gy but hSinGx says head ∈ Gx
      have hSource := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hSinGx
      rcases hSource with hInTail | hInInit
      · exact (List.nodup_cons.mp hNodup).1 hInTail
      · exact hSnotInGx0 hInInit
    · -- FALSE branch: impossible with Gy = Gy0 = []
      rename_i hcond
      have hVacuous : yOverlapsAll head Gy := fun _ hmem => absurd hmem (List.not_mem_nil _)
      exact absurd hVacuous hcond
  · -- S ≠ head case
    by_cases hHeadGy : yOverlapsAll head Gy
    · -- TRUE: head → Gy
      have h := IH (head :: Gy) Gx S ...  -- Gy gains head
      -- Adjust indices: both +1, inequality preserved
    · -- FALSE: head → Gx
      have h := IH Gy (head :: Gx) S ...  -- Gx gains head
      -- W ≠ head (proven by hWgy), adjust indices
```

---

## Verification Checklist

After implementation, verify:

1. `lake build` succeeds with no new errors
2. Count sorries decreases from 15 to 9 (6 removed)
3. No sorries at lines: 336, 850, 888, 1053, 1109, 1114, 1267, 1286

---

## Research Files Reference

- `specs/processing_order_degree/research/existing-patterns.md` - Code patterns to follow
- `specs/processing_order_degree/research/infrastructure.md` - Required new lemmas

---

## Confidence: 95%

Design v8 addresses all semantic issues from v7 (branch swap fix). The proof structure is sound.
