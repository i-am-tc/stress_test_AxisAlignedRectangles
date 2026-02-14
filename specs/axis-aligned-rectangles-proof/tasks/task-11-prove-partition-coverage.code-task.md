---
status: pending
created: 2026-02-13
started: null
completed: null
---
# Task: Prove Partition Coverage

## Description
Prove that the witnesses y₀ and x₀ computed from partitions cover all rectangles: any rectangle in G is covered by y₀ or x₀.

## Background
This lemma connects the algorithm output to the theorem conclusion. It shows that our constructive witnesses actually work - every rectangle is covered by at least one line.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.3)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Integration Points)
- specs/axis-aligned-rectangles-proof/plan.md (Step 11)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Prove `partition_coverage (G : List AARectangle) (hG : Pairwise lineAligned G) : let (G_y, G_x) := sortedGreedy G; let y₀ := computeY0 G_y; let x₀ := computeX0 G_x; ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R`

Proof Strategy:
- R ∈ G_y → yCover y₀ R (by yOverlap + y₀ = max y1s)
- R ∈ G_x → xCover x₀ R (by xOverlap + x₀ = max x1s)

## Dependencies
- Task 4: Implement sortedGreedy Algorithm (provides partition)
- Task 5: Implement Witness Computation (provides computeY0, computeX0)
- Task 9: Prove sortedGreedy_Gy_yOverlap (proves G_y y-overlap)
- Task 10: Prove sortedGreedy_Gx_xOverlap (proves G_x x-overlap)

## Implementation Approach
1. TDD: Write integration test IT-2 from plan
2. Split into two cases: R ∈ G_y and R ∈ G_x
3. For G_y: prove y₀ (max y1) is in all y-intervals
4. For G_x: prove x₀ (max x1) is in all x-intervals
5. Verify IT-2 compiles without sorry

## Acceptance Criteria

1. **Lemma Proves**
   - Given G with Pairwise lineAligned
   - When proving coverage
   - Then proof completes without sorry

2. **Integration Test IT-2 Passes**
   - Given concrete rectangle list from IT-2
   - When proving coverage
   - Then example compiles without sorry

3. **Uses Partition Correctness**
   - Given the proof structure
   - When reviewing dependencies
   - Then uses sortedGreedy_Gy_yOverlap and sortedGreedy_Gx_xOverlap

4. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

## Metadata
- **Complexity**: Medium
- **Labels**: proof, coverage, witnesses
- **Required Skills**: Lean 4 proofs, case analysis
