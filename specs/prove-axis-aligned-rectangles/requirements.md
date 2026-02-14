# Requirements: Axis-Aligned Rectangles Proof

## Overview
Prove a theorem in Lean 4 that: If every pair of axis-aligned rectangles is "line-aligned" (shares x-range OR y-range), then there exists a horizontal line AND vertical line such that EVERY rectangle is intersected by AT LEAST ONE of those two lines.

## Requirements

### REQ-1: Theorem Statement (Validated)
The theorem is mathematically valid and provable.

```lean
theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
  ∃ (y0 x0 : ℝ),
    ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2)
```

**Confidence:** 85% (validated through mathematical analysis and test cases)

### REQ-2: Proof Approach
- Use **Helly's Theorem / Interval Intersection** approach (non-inductive)
- Avoid induction-based approaches (proven to fail after 27+ iterations)
- Break proof into small, manageable baby lemmas

### REQ-3: Implementation Constraints
- Use Lean 4 with mathlib
- Do NOT use `classical` tactic (performance issues)
- Do NOT declare new axioms (use constructive methods)
- Verify frequently with `lake build`

### REQ-4: Deliverables
1. **Main.lean** - Complete proof without `sorry`
2. **lean_verification.md** - Explains why verification commands are legitimate
3. **proof_explanation.md** - Mathematical correctness explanation

### REQ-5: Verification Protocol
- Must guard against false positive verification
- Use standard Lean/mathlib verification commands
- Verification should complete in minutes, not hours

## Q&A Log

### Q1: Is the theorem provable after 27+ failed iterations?

**Answer:** YES - The theorem is TRUE (85% confidence).

**Reasoning:**
- `lineAligned` means pairwise y-overlap OR x-overlap
- If two rectangles lack y-overlap, they MUST have x-overlap (and vice versa)
- This creates a "covering structure" guaranteeing (y0, x0) exists
- Previous failures were due to induction approach creating "type mismatch" gaps

### Q4: Proof strategy for key lemma (all-y-overlap OR all-x-overlap)?

**Answer:** The lemma is **FALSE** — use partitioning approach instead.

**Critical Finding:**
- Counterexample: 4 rectangles where both "some y-conflict" AND "some x-conflict" exist
- R1: y=[0,2], x=[0,2]; R2: y=[1,3], x=[3,5]; R3: y=[4,6], x=[1,3]; R4: y=[2,4], x=[2,4]
- All pairs lineAligned, but ¬yOverlap(R1,R3) and ¬xOverlap(R1,R2)

**New Strategy: Greedy Partitioning**
1. Partition G into G_y (y-overlapping) and G_x (x-overlapping)
2. Use 2-SAT satisfiability to prove partition always exists
3. Constructive: greedy algorithm adds to G_y if no y-conflict, else G_x
4. y₀ = max(G_y.y1), x₀ = max(G_x.x1)

### Q5: How to select base rectangle for partitioning?

**Answer:** Any rectangle works — use greedy addition.

**Algorithm:**
1. Start with G_y = {first rectangle}
2. For each remaining S: if y-overlaps all in G_y → add to G_y, else add to G_x
3. y₀ and x₀ from interval intersections

**Why:** The 2-SAT formulation guarantees correct partition regardless of initial choice.

## Constraints

### Technical Constraints
- Lean 4 + mathlib project already initialized
- No partial proof exists - fresh start from `sorry`
- Reference materials available in `reference/` folder

### Methodological Constraints
- Break proof into baby lemmas to manage complexity
- Each lemma should be independently verifiable
- Use `lean_lean_goal` tool frequently to check proof state
