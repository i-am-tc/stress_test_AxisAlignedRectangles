# Axis-Aligned Rectangles Theorem Proof - Rough Idea

## Objective
Prove the theorem in Lean 4 using mathlib: If every pair of rectangles is "line-aligned" (they share a common x-range OR y-range), then there exists a horizontal line (y0) and a vertical line (x0) such that EVERY rectangle is intersected by AT LEAST ONE of those two lines.

## Current State (Iteration 3)

### Progress
- Lean project initialized with mathlib ✓
- Main theorem structure complete (996 lines of code) ✓
- Build succeeds with 3 `sorry` statements ✓
- Sorted greedy algorithm implemented ✓
- Main theorem compiles ✓
- Approximately 95% complete ✓

### Remaining Work
Three `sorry` statements remain:

1. **sortedGreedyAux_sorted_disjoint** (line 477)
   - Issue: List intersection equality `(head :: Gy0) ∩ Gx0 = []`
   - Blocker: Requires `BEq AARectangle` instance

2. **gx_has_witness_general** (line 566)
   - Issue: Witness lemma case analysis
   - Blocker: Complex induction with multiple branches

3. **Gx_xOverlap** (lines 697, 720, 723) - **MAIN BLOCKER**
   - Issue: Prove Gx from sortedGreedy is x-conflict-free
   - Blocker: Requires `degree_monotonicity` infrastructure
   - Need: Define `ProcessedBefore R S` relation
   - Need: Prove processing order relates to x-conflict degree
   - Alternative: 2-SAT/SCC approach (mentioned in code comments)

### Context from Previous Iterations
- Iteration 1: Initial exploration, induction approach stuck
- Iteration 2: 60 iterations, max runtime exceeded, stuck in local minima
- Extensive Q&A documented in `.ralph/agent/questions.md` (Q5-Q11)
- Sorted greedy algorithm chosen at 85% confidence (Q10)
- Q11 remains open: need formal guarantee of sorting mechanism

### Expert Recommendations
- Initialize Lean project with latest mathlib ✓
- Move Main.lean to entrypoint ✓
- Make small changes, compile frequently
- Create baby lemmas
- Don't use `classical` tactic (performance issues)
- Don't declare new axioms
- Work autonomously with 24-hour time limit
- "Don't overthink too much. Write something. Compile something."
- "Make baby lemmas to manage proof complexity"
- "DO NOT GIVE UP UNLESS THERE'S A STRONG MATHEMATICAL REASON"

### Definitions (from code)
```lean
structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2

def lineAligned (R1 R2 : AARectangle) : Prop :=
  yOverlap R1 R2 ∨ xOverlap R1 R2

def yOverlap (R S : AARectangle) : Prop :=
  R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2

def xOverlap (R S : AARectangle) : Prop :=
  R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2
```

### Main Theorem
```lean
theorem exists_two_lines_covering (G : List AARectangle) (hNodup : G.Nodup)
    (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
    ∃ (y0 x0 : ℝ),
      ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2)
```

### Success Criteria
1. ✓ Init and setup Lean project
2. ⏳ Complete proof (3 sorries remaining)
3. ⏳ Verify work (build succeeds with warnings)
4. ⏳ Write lean_verification.md report
5. ⏳ Write proof_explanation.md report

## Approaches Available

### Current: Sorted Greedy (85% confidence from Q10)
- Implemented and mostly proven
- Blocked on Gx_xOverlap requiring degree_monotonicity
- Need to build infrastructure: ProcessedBefore relation, ordering lemmas

### Alternative A: 2-SAT/SCC Approach
- Mentioned in code comments as fallback
- Would require restructuring proof
- Uses Tarjan/Kosaraju algorithm
- Simpler proof structure but complex algorithm implementation

### Alternative B: Direct Interval Intersection (Helly's Theorem)
- Avoid explicit greedy algorithm
- Use interval intersection properties directly
- May be simpler to formalize

### Alternative C: Pivot to Simpler Theorem First
- Prove a simpler related theorem
- Build up infrastructure incrementally
- Return to main theorem later

## Technical Concerns

### Classical Logic Usage
- Code uses `open scoped Classical` (line 30)
- Many definitions marked `noncomputable`
- Expert says: "DO NOT USE THE classical TACTIC BECAUSE IT CAUSES PERFORMANCE PROBLEMS"
- Unclear if current usage violates this constraint

### Performance Considerations
- Expert emphasizes avoiding classical tactic for performance
- 24-hour time limit suggests efficiency is important
- Current build time unknown

## References
- Lean 4 Documentation: https://lean-lang.org/doc/
- Mathlib Docs: https://leanprover-community.github.io/mathlib4_docs/
- Loogle: https://loogle.lean-lang.org/
- LeanSearch: https://leansearch.net/
- LeanExplore: https://www.leanexplore.com/
