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
- get external stuf in a time and compute efficient manner. It must not take hours.
2. Verifying your own work should be valid and efficient.
- time and compute efficient. Each verification should not be taking hours.
- validating empty, meaningless, placeholder code and calling it done is NOT ALLOWED.
2. Write a obs md report 'proof_explanation.md' to explain the proof and why it is correct.
- Proof must be mathematically correct and this report is the evidence.

## Getting Started Resources
- **Lean 4 Documentation**: https://lean-lang.org/doc/
- **Mathlib Docs**: https://leanprover-community.github.io/mathlib4_docs/
- **Mathlib Search Tools**:
  - Loogle: https://loogle.lean-lang.org/
  - LeanSearch: https://leansearch.net/
  - LeanExplore: https://www.leanexplore.com/
