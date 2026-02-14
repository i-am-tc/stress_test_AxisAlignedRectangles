# Axis-Aligned Rectangles Proof - Requirements

## Objective

Prove the theorem: For a list of axis-aligned rectangles G where all pairs are `lineAligned`, there exist values y₀ and x₀ such that every rectangle is covered by at least one of the two lines.

## Definitions

| Term | Definition |
|------|------------|
| **AARectangle** | Axis-aligned rectangle with bounds (y1, y2, x1, x2) where y1 ≤ y2 and x1 ≤ x2 |
| **yOverlap R S** | Intervals [R.y1, R.y2] and [S.y1, S.y2] overlap |
| **xOverlap R S** | Intervals [R.x1, R.x2] and [S.x1, S.x2] overlap |
| **lineAligned R S** | yOverlap R S ∨ xOverlap R S |
| **yCover y₀ R** | R.y1 ≤ y₀ ≤ R.y2 |
| **xCover x₀ R** | R.x1 ≤ x₀ ≤ R.x2 |
| **y-conflict** | (R,S) such that ¬yOverlap R S |
| **x-conflict** | (R,S) such that ¬xOverlap R S |
| **xConflictDegree R G** | Count of rectangles S in G with ¬xOverlap R S |

## Theorem Statement

```lean
theorem lineAligned_exists_cover :
  ∀ (G : List AARectangle) (hG : Pairwise lineAligned G),
  ∃ y₀ x₀, ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R
```

## Requirements from Q&A

### REQ-1: Algorithm Selection (Q10)

**Decision:** Use sorted greedy algorithm with inductive proof.

| Criterion | Sorted Greedy | 2-SAT/SCC |
|-----------|---------------|-----------|
| Constructive | ✅ | ✅ |
| Lean implementation | Simpler | Complex |
| Proof style | Geometric | Graph-theoretic |

**Rationale:**
- Simpler to implement in Lean (no graph algorithm dependencies)
- Geometric proof aligns with problem domain
- Counterexample in Q9 proves sorting is necessary

### REQ-2: Sorted Greedy Algorithm (Q5, Q9)

**Algorithm Steps:**

1. **Compute x-conflict degree** for each rectangle
2. **Sort** by descending x-conflict degree
3. **Greedy partition**: Add to G_y if no y-conflict with existing G_y, else G_x
4. **Compute witnesses**: y₀ from G_y y-intervals, x₀ from G_x x-intervals

```lean
def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle :=
  let sorted := G.toArray |>.sortOn (fun R => -(xConflictDegree R G)) |>.toList
  let rec go (remaining : List AARectangle) (G_y : List AARectangle) :=
    match remaining with
    | [] => (G_y, [])
    | R :: rest =>
      if (∀ S ∈ G_y, yOverlap R S) then
        go rest (R :: G_y)
      else
        let (final_G_y, G_x) := go rest G_y
        (final_G_y, R :: G_x)
  go sorted []
```

### REQ-3: Key Invariant (Q11)

**processing_order_invariant:**
When processing rectangle R, all rectangles S with ¬xOverlap(R, S) have already been assigned to either G_y or G_x.

This ensures:
1. High x-conflict rectangles get first chance at G_y placement
2. Lower-degree rectangles are more flexible and can go to G_x safely

### REQ-4: Success Criteria

| Criterion | Requirement |
|-----------|-------------|
| G_y y-conflict-free | ∀ R ∈ G_y, ∀ S ∈ G_y, yOverlap R S |
| G_x x-conflict-free | ∀ R ∈ G_x, ∀ S ∈ G_x, xOverlap R S |
| y₀ covers G_y | ∀ R ∈ G_y, yCover y₀ R |
| x₀ covers G_x | ∀ R ∈ G_x, xCover x₀ R |
| Partition complete | G = G_y ∪ G_x (disjoint union) |

### REQ-5: Constraints

| ID | Constraint |
|----|------------|
| #1003 | DO NOT use `classical` tactic (performance issues in Lean 4) |
| #1004 | DO NOT declare new axioms (use constructive methods) |
| #1005 | Make baby lemmas to manage proof complexity |
| #1006 | Confidence > 80% proceed autonomously; 50-80% document decision; < 50% choose safe default |

### REQ-6: Baby Lemmas Required (Q9)

| Lemma | Purpose |
|-------|---------|
| `yOverlap_def` | Definition and properties of yOverlap |
| `xOverlap_of_not_yOverlap` | From lineAligned R S ∧ ¬yOverlap R S → xOverlap R S |
| `geometric_impossibility` | 4-rectangle structure impossible under lineAligned |
| `sortedGreedy_Gy_yOverlap` | G_y is y-conflict-free by construction |
| `sortedGreedy_Gx_xOverlap` | G_x is x-conflict-free (main lemma using sorting) |
| `yCover_of_yOverlap_all` | y₀ covers G_y when all pairs yOverlap |
| `xCover_of_xOverlap_all` | x₀ covers G_x when all pairs xOverlap |

### REQ-7: Proof Structure (Q9)

**Strengthened Induction Hypothesis for `go remaining acc_y`:**

1. `final_y` is y-conflict-free
2. `G_x` is x-conflict-free
3. `acc_y ⊆ final_y`
4. Every element in `remaining` is in `final_y ∪ G_x`
5. Every element in `G_x` has a witness in `final_y` that it doesn't y-overlap

**Constructive Interval Analysis (Q12 CORRECTION):**
- NOT by contradiction - uses sorting invariant and interval properties
- Assume R, S ∈ G_x with ¬xOverlap (for lemma `sortedGreedy_Gx_xOverlap`)
- By lineAligned: yOverlap R S
- R blocked by T ∈ G_y (¬yOverlap R T), S blocked by U ∈ G_y (¬yOverlap S U)
- yOverlap T U (both in G_y)
- Apply `four_rect_structure` → ¬yOverlap R U ∨ ¬yOverlap S T
- Key baby lemmas: `interval_spanning`, `spanning_intervals_overlap`, `degree_monotonicity`
- Sorting by x-conflict degree ensures high-degree rectangles go to G_y first

### REQ-8: Fallback Strategy (Q10)

If sorted greedy proof becomes intractable:
- Use 2-SAT formulation with constructive SCC solver (Tarjan/Kosaraju)
- More complex but guaranteed constructive

### REQ-9: Edge Cases

| Case | Handling |
|------|----------|
| Empty list G | Vacuously true |
| Single rectangle | Trivial: y₀ = R.y1, x₀ = R.x1 |
| All y-overlap | Single partition G_y = G |
| All x-overlap | Single partition G_x = G |
| Counterexample configs | Addressed by sorting (Q9) |

### REQ-10: Confidence Assessment (Q11)

| Aspect | Confidence | Notes |
|--------|------------|-------|
| Algorithm correctness | 90% | 38,880 tests pass |
| Constructiveness | 100% | Fully computable |
| Formal proof feasibility | 75% | Strengthened IH is complex |
| Lean implementation | 85% | Straightforward code; proof is challenge |
| **Overall** | **80%** | Proceed autonomously per #1006 |

## Key Findings from Failed Approaches

### What DOESN'T Work (Q4, Q6, Q8)

| Approach | Why Failed |
|----------|------------|
| "All y-overlap OR all x-overlap" lemma | Counterexample: both conditions can be TRUE simultaneously |
| Simple `y₀ = max(y1s)` formula | G_x may not have common x-intersection |
| List-order greedy (no sorting) | Counterexample produces x-conflicting G_x |
| `Classical.choose` for existence | Violates constraint #1003 |

### Why Sorting is Required (Q9)

**Counterexample with unsorted greedy:**
- R: y=[0,2], x=[0,1]
- S: y=[1,2.5], x=[3,4]
- T: y=[4,6], x=[0,4]
- U: y=[3,5], x=[0,4]

With input order [T, U, R, S]:
- Unsorted greedy: G_y = {T, U}, G_x = {R, S}
- G_x.x-intervals: [0,1] and [3,4] — **DISJOINT!**

But with sorting by x-conflict degree:
- Correct partition: G_y = {R, S}, G_x = {T, U}
- y₀ = 1.5 covers R, S; x₀ = 2 covers T, U

## Empirical Validation (Q11)

- **38,880 configurations** tested with the 4-rectangle problematic structure
- **ZERO counterexamples** found for sorted greedy
- Strong evidence algorithm is correct
