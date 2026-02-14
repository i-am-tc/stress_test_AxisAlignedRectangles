# Existing Patterns

## Current Code Structure

### Main.lean (lines 1-32)
```lean
import Mathlib
open Mathlib

structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2

namespace AARectangle

def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨ ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))

theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
  ∃ (y0 x0 : ℝ),
    ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) :=
  sorry

end AARectangle
```

### Observations

1. **Structure Definition**: AARectangle uses proof fields (`x1_le_x2`, `y1_le_y2`) for invariants
2. **Namespace**: All definitions are inside `AARectangle` namespace
3. **Theorem Hypothesis**: Uses `∀ R1 R2, R1 ∈ G → R2 ∈ G → lineAligned R1 R2` instead of `Pairwise lineAligned G`

## Mathlib Patterns Found

### 1. Interval Operations (from loogle search)
**Location**: `Mathlib.Order.Interval.Set.Defs`
```lean
Set.Ioc : {α : Type u_1} [Preorder α] (a b : α) : Set α
Set.mem_Ioc : x ∈ Set.Ioc a b ↔ a < x ∧ x ≤ b
Set.Ioc_self : Set.Ioc a a = ∅
```

### 2. List Pairwise (from loogle search)
**Location**: `Init.Data.List.Basic`
```lean
List.Pairwise : {α : Type u} (R : α → α → Prop) → List α → Prop
List.Pairwise.nil : List.Pairwise R []
List.Pairwise.cons : (∀ a' ∈ l, R a a') → List.Pairwise R l → List.Pairwise R (a :: l)
List.pairwise_cons : List.Pairwise R (a :: l) ↔ (∀ a' ∈ l, R a a') ∧ List.Pairwise R l
List.pairwise_singleton : List.Pairwise R [a]
```

### 3. List Maximum (from Mathlib/Data/List/MinMax.lean)
**Location**: `Mathlib.Data.List.MinMax`
```lean
def maximum (l : List α) : WithBot α := argmax id l
maximum_nil : maximum [] = ⊥
maximum_singleton : maximum [a] = a
maximum_mem : maximum l = m → m ∈ l
maximum_eq_bot : l.maximum = ⊥ ↔ l = []
le_maximum_of_mem : a ∈ l → maximum l = m → a ≤ m
```

**Important**: Returns `WithBot α`, not `Option α` or bare `α`. This needs special handling.

### 4. List Filter and Length
**Location**: `Mathlib.Data.List.Basic`
```lean
List.length_eq_length_filter_add : l.length = (List.filter f l).length + (List.filter (fun x => !(f x)) l).length
```

## Coding Conventions

### From recommendations_from_expert.md
1. Make small changes and build repeatedly
2. Do NOT declare new axioms
3. Do NOT use `classical` tactic (performance issues)
4. Make baby lemmas to manage complexity
5. Build errors are normal - leave them and fix one by one

### Lean Project Conventions
1. Single entry point: `Main.lean` with `import Mathlib`
2. Use `namespace` to organize definitions
3. Use structure proof fields for invariants
4. Mathlib version: v4.14.0-rc1

## Gaps Between Current Code and Design

### Missing Definitions
1. `yOverlap`, `xOverlap` (design uses separate predicates, current code embeds in `lineAligned`)
2. `yCover`, `xCover` (not defined yet)
3. `xConflictDegree` (algorithm component)
4. `sortedGreedy` (main algorithm)
5. `computeY0`, `computeX0` (witness computation)

### Hypothesis Difference
- Current: `∀ R1 R2, R1 ∈ G → R2 ∈ G → lineAligned R1 R2`
- Design: `Pairwise lineAligned G`

These are equivalent but `List.Pairwise` is more idiomatic in Mathlib.

### Proof Structure Missing
- All baby lemmas (yOverlap_def, xOverlap_of_not_yOverlap, etc.)
- Main correctness lemmas (sortedGreedy_Gy_yOverlap, sortedGreedy_Gx_xOverlap)
