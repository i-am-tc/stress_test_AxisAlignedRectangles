# Technologies and Dependencies

## Build System

### Lake (Lean 4 Build Tool)
- **Config**: `lakefile.lean` (13 lines)
- **Package**: `axis_aligned_rect` v0.1.0
- **Library**: `Main` (target)
- **Dependency**: mathlib4 @ v4.14.0-rc1

### Build Command
```bash
lake build
```

## Dependencies

### Mathlib4 (v4.14.0-rc1)
- **Source**: https://github.com/leanprover-community/mathlib4.git
- **Usage**: Full Mathlib import (`import Mathlib`)
- **Key modules used**:
  - `List` operations (perm, insertionSort, reverse, map, filter)
  - `Finset` for interval_helly
  - `Real` for ℝ type
  - Linear order operations

## Key Mathlib Lemmas to Use

### List Operations
- `List.perm_insertionSort` - sorting creates permutation
- `List.perm.mem_iff` - permutation preserves membership
- `List.mem_reverse` - reverse membership
- `List.mem_cons` - cons membership
- `List.nodup_cons` - nodup property
- `List.mem_toFinset` - finset membership

### For Sorry #1 (BEq)
- `List.inter_eq_nil_iff_forall_not_mem` - intersection empty iff no common elements
- Need `BEq AARectangle` for `List.mem_inter`

### For Sorry #3 (Degree Infrastructure)
- `List.Pairwise.forall` - pairwise relation implies all pairs
- `List.Nodup` - no duplicates property

## Classical vs Constructive

### Current Usage
```lean
open scoped Classical
```
Used for:
- `noncomputable` functions
- Decidable instances on undecidable propositions

### Constraints (from requirements.md)
- **No `classical` tactic** (performance issues)
- **No new axioms** (constructive methods)
- The `open scoped Classical` is allowed for noncomputable definitions

## Proof Automation

### Native Tactics
- `linarith` - linear arithmetic solver
- `simp` - simplification
- `tauto` - tautology prover
- `decide` - decision procedures

### NOT Available (by constraint)
- `classical` tactic (use `open scoped Classical` for noncomputable only)
- Custom axioms

## Type Classes Needed

### For AARectangle (Sorry #1)
```lean
deriving BEq, DecidableEq
```
This enables:
- `R == S : Bool` - boolean equality
- `R = S : Prop` - propositional equality (decidable)
- `List.mem_inter`, `List.inter` operations

## Search Commands

### Lean LSP Tools
- `lean_lean_goal` - get proof goals at position
- `lean_lean_completions` - get autocompletions
- `lean_lean_hover_info` - get type signatures

### Mathlib Search
- `lean_lean_leansearch` - natural language search
- `lean_lean_loogle` - type signature search
- `lean_lean_local_search` - local declaration search

## Development Workflow

1. Edit `Main.lean`
2. Run `lake build` to check for errors
3. Use LSP tools for goals and completions
4. Add baby lemmas for complex proofs
5. Verify 0 sorries with `lake build`
