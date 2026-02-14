# Prove Theorem: Axis-Aligned Rectangles

## Objective
Prove the following theorem using Lean 4 and mathlib: If every pair of rectangles is "line-aligned" (they share a common x-range OR y-range), then there exists a horizontal line (y0) and a vertical line (x0) such that EVERY rectangle is intersected by AT LEAST ONE of those two lines.
```lean
theorem exists_two_lines_covering (G : List AARectangle)
(h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
∃ (y0 x0 : ℝ),
∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2)
```

## References for this task
See files in folder 'reference'. folder 'reference' is located in current directory.

## Tools in backend specifically for this task
- skill 'lean4'
- mcp 'lean'

## Definitions

### Rectangle Definition
```lean
structure AARectangle where
x1 : ℝ
x2 : ℝ
y1 : ℝ
y2 : ℝ
x1_le_x2 : x1 ≤ x2
y1_le_y2 : y1 ≤ y2
```

### Line-Aligned Definition
```lean
def lineAligned (R1 R2 : AARectangle) : Prop :=
((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨
((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))
```

## Success Criteria
Before declaring the work complete, you MUST:
1. Do the following in accordance to how Lean and mathlib are designed to work AND in accordance to Lean convention and best practices
- Init and setup Lean project in curr dir
- Outputs generated and the organization of outputs
- Series of commands you use to verify work
- get external Lean and mathlib stuff (hint: pre compiled things) in the most time and compute efficient manner. It must not take hours.
2. Each verification can take a couple minutes but it should not be taking hours.
3. Actively GUARD against false positive verification.
4. Think through and write a obs md report 'lean_verification.md' to explain:
- why you use the commands you use to verify your work
- why it is LEGITIMATELY validating the file containing the prove of the theorem (as opopsed to a false positive verification)
5. Write a obs md report 'proof_explanation.md' to explain the proof and why it is correct.
- Proof must be mathematically correct and this report is the evidence.

## Getting Started Resources
- **Lean 4 Documentation**: https://lean-lang.org/doc/
- **Mathlib Docs**: https://leanprover-community.github.io/mathlib4_docs/
- **Mathlib Search Tools**:
  - Loogle: https://loogle.lean-lang.org/
  - LeanSearch: https://leansearch.net/
  - LeanExplore: https://www.leanexplore.com/

## Run 1 - Key Learning

**After an initial 27+ iterations, the induction approach is STUCK. Need to escape local Minima**

### Root Cause
When `lineAligned` gives y-overlap info but you need x-coverage (or vice versa), the inductive structure cannot derive the needed constraint. This gap has persisted across 20+ attempts with different witness constructions.

### Failed Patterns (DO NOT REPEAT)
- 4-corner witnesses: `(R.y1/R.y2, R.x1/R.x2)` variants
- Mixed inductive witnesses: `(y0, R.x*)` or `(R.y*, x0)`
- Extremal witnesses: `(max_y1, max_x1)`, `(min_y2, min_x2)`
- More `by_cases` splits on the same structure

### Trajectory History From Previous Run (For Context)

| Iter Range | Approach | Key Issue |
|------------|----------|-----------|
| 1-3 | Initial setup | exfalso approach wrong |
| 4 | Two-option construction | Counterexample found |
| 5-7 | Direct (max_y1, max_x1) | U not covered in Case B |
| 8-10 | Min-based | U.y1 > min_y2, U.x1 > min_x2 |
| 11-13 | 8-way case split | No x-info when y-overlap |
| 14-15 | Induction 4-corner | lineAligned type mismatch |
| 16-23 | Mixed witnesses | Coverage type ≠ overlap type |
| 24-27 | by_cases restructuring | Same 5 gaps remain |

**Pattern**: All approaches fail at the same 5 branches where overlap type doesn't match coverage type.

### Approaches To Attempt Break Out Of Local Minima

Break out of local minima by attempting and exhausting each option. Start with Option A.

#### Option A: Baby Lemma Decomposition (RECOMMENDED)
The current 277-line theorem is too monolithic. Break it down:

```lean
-- Lemma 1: y_coverage_preserved
-- If S is y-covered at y0 and y0 < R.y1 and R-S y-overlap, then S is y-covered at R.y1

-- Lemma 2: x_coverage_at_endpoint
-- If S is x-covered at x0 and x0 < R.x1 and R-S x-overlap, then S.x1 ≤ R.x1

-- Lemma 3: mixed_overlap_contradiction
-- Derive contradictions from impossible lineAligned combinations

-- Lemma 4: witness_select
-- Select witness based on lineAligned type for each S, not globally
```

#### Option B: Witness-by-S Classification
Prove coverage per-rectangle using its lineAligned info:

```lean
lemma coverage_by_overlap_type :
  ∀ S ∈ G', lineAligned R S = y-overlap → S covered by witness ∨
             lineAligned R S = x-overlap → S covered by witness
```

Use 7-way split based on coverage type + overlap type, not 4-corner.

#### Option C: Helly's Theorem / Interval Intersection (Mathematically Elegant)
Avoid induction entirely using interval intersection:

```lean
lemma y_interval_intersection :
  ∀ (H : Finset AARectangle), (∀ R S ∈ H, lineAligned R S = y-overlap) →
  ∃ y0, ∀ R ∈ H, R.y1 ≤ y0 ∧ y0 ≤ R.y2
```

Use `Finset.inf'/sup'` to find common intersection point.

#### Option D: Two-Stage Construction
```lean
-- Stage 1: Find y0 that y-covers all rectangles with y-overlap to base
-- Stage 2: Use x0 = min_{R not y-covered} R.x1 to x-cover the rest
```
