# Existing Patterns in Main.lean

## Code Structure

### Structure Definition (lines 4-10)
```lean
structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2
```
- **Note**: Missing `deriving BEq, DecidableEq` needed for Sorry #1
- Located at: Main.lean:4-10

### Noncomputable Functions Pattern
All recursive algorithms use `open scoped Classical` and `noncomputable`:
```lean
open scoped Classical

noncomputable def xConflictDegree (R : AARectangle) : List AARectangle → Nat
noncomputable def sortByXConflictDegree (G : List AARectangle)
noncomputable def sortedGreedyAux
noncomputable def sortedGreedy
```
- Located at: Main.lean:30-73

## Proof Patterns

### Baby Lemma Pattern
Small lemmas defined for reuse:
- `yOverlap_self` (line 209)
- `xOverlap_self` (line 218)
- `yOverlap_symm` (line 212)
- `xOverlap_symm` (line 215)
- `xOverlap_of_not_yOverlap` (line 47)

### Induction Pattern (sortedGreedyAux lemmas)
```lean
lemma sortedGreedyAux_* (sorted Gy Gx : List AARectangle) ... :=
  induction sorted generalizing Gy Gx with
  | nil => ...
  | cons head tail IH => ...
```
Used in: sortedGreedyAux_gy_mem, sortedGreedyAux_gx_mem, sortedGreedyAux_yConflictFree, etc.
- Located at: Main.lean:242-340

### Membership Reasoning Pattern
Track element sources through accumulators:
```lean
lemma sortedGreedyAux_gy_source (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).1) :
    R ∈ sorted ∨ R ∈ Gy
```
- Located at: Main.lean:397-420

### linarith Usage
Heavily used for interval reasoning:
```lean
have c7 : U.y2 < U.y2 := LT.lt.trans c5 c6
exact lt_irrefl U.y2 c7
```
Or:
```lean
constructor <;> linarith
```
- Located at: Main.lean:114, 195-198

## Existing Infrastructure Lemmas

### Already Proven (No Sorry)
1. **Gy_yOverlap** (line 258): Gy is y-conflict-free
2. **gx_has_y_witness** (line 638): Every Gx rect has Gy blocker
3. **gx_mem_of_input** (line 358): Gx membership implies input membership
4. **gx_pair_yOverlap_of_not_xOverlap** (line 685): ¬xOverlap → yOverlap (via lineAligned)
5. **four_rect_structure** (line 89): Geometric case analysis
6. **lineAligned_symm** (line 365): lineAligned is symmetric
7. **sortByXConflictDegree_mem** (line 344): Sorting preserves membership

### Missing (Required by Design)
1. `ne_of_not_xOverlap` - derive inequality from overlap predicate
2. `ne_of_not_yOverlap` - derive inequality from overlap predicate
3. `ne_of_xOverlap_not_xOverlap` - derive inequality from mixed overlaps
4. `sortedGreedy_perm` - sortedGreedy outputs permutation of input
5. `sortedGreedy_mem_of_mem_partition` - convert partition membership to original
6. `processing_order_degree` - relate processing order to degree
7. `xConflict_degree_from_conflicts` - count conflicts for degree
8. `S_goes_to_Gy_when_T_blocks_R` - main contradiction lemma (Case A1)
9. `R_goes_to_Gy_when_U_blocks_S` - symmetric contradiction lemma (Case B1)
10. `higher_degree_rects_to_Gy` - Case A2/B2 contradiction
11. `shared_blocker_goes_to_Gy` - T=U case
12. `spanning_blockers_processed_after` - degree comparison for spanners

## List/Permutation Patterns

### Permutation for Membership
```lean
lemma sortByXConflictDegree_mem (G : List AARectangle) (R : AARectangle) :
    R ∈ sortByXConflictDegree G ↔ R ∈ G := by
  unfold sortByXConflictDegree
  exact (List.perm_insertionSort _ G).mem_iff
```
- Located at: Main.lean:344-347

### List.mem_reverse Pattern
```lean
exact List.mem_reverse.mpr hS
```
- Located at: Main.lean:274

### List.mem_cons Pattern
```lean
rcases List.mem_cons.mp h with rfl | hInTail
```
- Located at: Main.lean:890

## Case Analysis Patterns

### by_cases on Conditions
```lean
by_cases hCond : ∀ S ∈ Gy, yOverlap head S
case pos => ...
case neg => ...
```
- Located at: Main.lean:461

### push_neg for Existence
```lean
have hWitnessExists : ∃ S ∈ Gy, ¬yOverlap head S := by
  push_neg at hCond
  exact hCond
```
- Located at: Main.lean:609-611

### rcases for Or Splitting
```lean
rcases h with hInTail | hInGy
```
- Located at: Main.lean:895

## Tactics Used

| Tactic | Frequency | Usage |
|--------|-----------|-------|
| `simp` | High | Unfolding definitions, list operations |
| `exact` | High | Direct proof application |
| `induction` | Medium | List recursion (sortedGreedyAux) |
| `cases`/`rcases` | Medium | Or/And splitting |
| `linarith` | Medium | Linear arithmetic (interval bounds) |
| `constructor` | Medium | And introduction |
| `unfold` | Medium | Definition expansion |
| `by_contra` | Low | Contradiction proofs |
| `push_neg` | Low | Negation pushing |
| `exfalso` | Low | False elimination |
| `subst` | Low | Equality substitution |
| `tauto` | Low | Tautology solving |
| `calc` | Low | Calculation chains |

## Naming Conventions

- Predicates: `xOverlap`, `yOverlap`, `lineAligned`, `yConflictFree`
- Functions: `xConflictDegree`, `sortByXConflictDegree`, `sortedGreedy`
- Lemmas: `*_self`, `*_symm`, `*_mem`, `*_source`
- Theorems: Capitalized, e.g., `Gy_yOverlap`, `Gx_xOverlap`

## File Organization

- Lines 1-10: Imports and structure
- Lines 11-50: Basic definitions and baby lemmas
- Lines 51-100: Sorted greedy algorithm
- Lines 101-200: Interval spanning lemmas
- Lines 201-270: Gy y-conflict-free proof
- Lines 271-350: Partition lemmas
- Lines 351-450: Witness lemmas (with sorries)
- Lines 451-630: More witness lemmas
- Lines 631-725: Gx_xOverlap (main blocker with sorries)
- Lines 726-960: Coverage lemmas and main theorem
