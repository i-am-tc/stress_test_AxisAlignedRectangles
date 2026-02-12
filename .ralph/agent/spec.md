# Specification: Axis-Aligned Rectangle Theorem Proof in Lean 4

## Summary
Prove the theorem that for any set of axis-aligned rectangles where every pair is "line-aligned" (shares either an x-range or y-range), there exists a horizontal line y0 and vertical line x0 such that every rectangle in the set is intersected by at least one of these two lines.

## Mathematical Statement

### Definitions

**AARectangle (Axis-Aligned Rectangle)**
```
structure AARectangle where
  x1 : ℝ      -- left boundary
  x2 : ℝ      -- right boundary  
  y1 : ℝ      -- bottom boundary
  y2 : ℝ      -- top boundary
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2
```

**lineAligned (Two rectangles share a common x-range OR y-range)**
```
def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨  -- share y-range
  ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))    -- share x-range
```

### Main Theorem
```
theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
  ∃ (y0 x0 : ℝ),
    ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2)
```

## Acceptance Criteria

### Given-When-Then

**Scenario 1: Common y-intersection exists**
- **GIVEN** a list of rectangles G where all pairs are line-aligned
- **AND** there exists a y0 such that all rectangles contain y0 in their y-range
- **WHEN** the theorem is applied
- **THEN** we can construct y0 and any x0 (e.g., 0) as the covering lines
- **AND** all rectangles intersect y0

**Scenario 2: No common y-intersection**
- **GIVEN** a list of rectangles G where all pairs are line-aligned  
- **AND** no single y0 intersects all rectangles' y-ranges
- **WHEN** the theorem is applied
- **THEN** there exist rectangles R1 and R2 with disjoint y-ranges
- **AND** R1 and R2 must share an x-range (by lineAligned property)
- **AND** we can find x0 in the shared x-range of R1 and R2
- **AND** we can find y0 between R1.y2 and R2.y1
- **AND** every rectangle either contains y0 or contains x0

**Scenario 3: Empty list**
- **GIVEN** an empty list of rectangles
- **WHEN** the theorem is applied
- **THEN** any y0 and x0 (e.g., both 0) satisfy the conclusion vacuously

**Scenario 4: Single rectangle**
- **GIVEN** a list with one rectangle R
- **WHEN** the theorem is applied
- **THEN** we can choose y0 = (R.y1 + R.y2) / 2 and any x0
- **AND** R intersects y0

**Scenario 5: All rectangles share x-range**
- **GIVEN** rectangles where every pair shares an x-range (but not necessarily y-range)
- **WHEN** the theorem is applied
- **THEN** we can find x0 in the common x-intersection
- **AND** all rectangles intersect x0

## Implementation Requirements

### Project Setup
1. Initialize Lean 4 project with mathlib in current directory
2. Use `lake` as the build tool
3. Place main theorem in the entrypoint file (likely `Math/Basic.lean`)
4. Ensure mathlib is correctly configured as a dependency

### Proof Strategy (Based on Prior Work)

**Phase 1: Helper Lemmas**
1. `common_y_covers`: If there's a common y-intersection, trivial case
2. `disjoint_y_implies_common_x`: If y-ranges are disjoint, x-ranges must overlap
3. `below_R2_implies_x_aligned_R1`: Rectangles below reference point are x-aligned with R1
4. `above_R1_implies_x_aligned_R2`: Rectangles above reference point are x-aligned with R2

**Phase 2: Main Theorem Structure**
1. Case split on whether common y-intersection exists
2. If yes: use `common_y_covers`
3. If no:
   - Find rectangle R1 with maximal y2 (using `argmax`)
   - Find rectangle R2 with minimal y1 (using `argmin`)
   - Prove R1.y2 < R2.y1 (disjoint)
   - Get x0 from their shared x-range
   - Choose y0 between R1.y2 and R2.y1
   - Show every rectangle intersects y0 or x0 using helper lemmas

### Technical Constraints
1. **DO NOT** use `classical` tactic (causes performance problems in Lean 4)
2. **DO NOT** declare new axioms (must be constructive)
3. **ONLY** use `lake build` to verify (no other build commands)
4. Build frequently after each edit to catch errors early
5. Make small incremental changes, not large rewrites
6. Create "baby lemmas" to break down complexity

### File Organization
- Main proof goes in `Math/Basic.lean` (or appropriate entrypoint)
- All lemmas and theorem in `AARectangle` namespace
- Import `Mathlib` at the top
- Open `Mathlib` namespace

## Edge Cases

### Mathematical Edge Cases
1. **Empty list**: Vacuously true, choose any y0 and x0
2. **Single rectangle**: Trivial, choose midpoint of that rectangle
3. **Degenerate rectangles** (x1 = x2 or y1 = y2): Should still work via ≤ constraints
4. **All rectangles identical**: Common y-intersection exists
5. **All rectangles stacked vertically with no y-overlap**: Must all share x-range
6. **Two rectangles with R1.y2 = R2.y1**: Boundary case, still works with ≤

### Technical Edge Cases
1. **Compilation errors**: Keep working on individual lemmas, don't delete prematurely
2. **Type errors**: Check that all terms have correct types (especially with argmax/argmin)
3. **Missing imports**: May need to import specific mathlib modules

## Non-Functional Requirements

### Performance
1. Proof must compile within reasonable time (< 1 hour for full build)
2. Individual lemma compilation should be fast (< 1 minute each)
3. Avoid tactics that cause exponential blowup

### Maintainability
1. Each lemma should have a clear purpose and documentation
2. Proof structure should be easy to follow
3. Use meaningful variable names (R1, R2 for rectangles, y0, x0 for lines)

### Correctness
1. No `sorry` statements in final proof
2. No axioms beyond what mathlib provides
3. Proof must be accepted by Lean 4 type checker
4. Must compile cleanly with `lake build`

### Documentation
1. Create `proof_explanation.md` explaining why the proof is correct
2. Document the mathematical reasoning behind each key lemma
3. Explain the overall proof strategy

## Out of Scope

1. **Alternative definitions**: Must use the exact AARectangle and lineAligned definitions provided
2. **Optimized proofs**: Correctness is priority, not proof term efficiency
3. **Generalized theorems**: Only prove the specific theorem stated
4. **Export or publication**: Just need working proof in repo
5. **Interactive proof assistants**: Must work with batch compilation via `lake build`
6. **Code refactoring**: Use the structure from prior work as guidance
7. **Git operations**: No git commits during proof development (commit only at end)

## Verification Checklist

Before declaring complete, verify:
- [ ] Lean project initialized with mathlib
- [ ] Main theorem has no `sorry`
- [ ] `lake build` succeeds with no errors
- [ ] No use of `classical` tactic
- [ ] No new axioms declared
- [ ] `proof_explanation.md` created with mathematical explanation
- [ ] All helper lemmas are proven (no `sorry` in any lemma)
- [ ] Code is in entrypoint file (verified by introducing and removing deliberate error)

## Input/Output Examples

### Example 1: Two overlapping rectangles
**Input:**
```
G = [
  {x1: 0, x2: 2, y1: 0, y2: 2, ...},
  {x1: 1, x2: 3, y1: 1, y2: 3, ...}
]
```
**Behavior:** Both share y-range [1,2] and x-range [1,2]
**Expected output:** Could choose y0=1.5, x0=1.5 (both rectangles intersect both lines)

### Example 2: Vertically stacked rectangles
**Input:**
```
G = [
  {x1: 0, x2: 4, y1: 0, y2: 1, ...},  -- bottom
  {x1: 0, x2: 4, y1: 2, y2: 3, ...}   -- top (disjoint y)
]
```
**Behavior:** No common y-range, must share x-range
**Expected output:** Choose x0=2 (both contain x0), any y0 (e.g., y0=1.5)

### Example 3: L-shaped arrangement
**Input:**
```
G = [
  {x1: 0, x2: 2, y1: 0, y2: 4, ...},  -- tall left
  {x1: 1, x2: 3, y1: 3, y2: 5, ...}   -- top right
]
```
**Behavior:** Overlap in y-range [3,4], and partially in x-range [1,2]
**Expected output:** Could choose y0=3.5, x0=1.5

## Dependencies

### Lean/Mathlib Features Likely Needed
- `List.argmax` / `List.argmin` for finding extreme rectangles
- `linarith` for linear arithmetic
- Basic real number operations and comparisons
- Classical logic (without `classical` tactic - use constructive methods)
- `le_of_mem_argmax` / `le_of_mem_argmin` lemmas

### Prior Work to Leverage
The file `reference/work_from_prior_iterations.md` contains a nearly complete proof structure that can be used as a starting point. Key aspects:
- Helper lemmas are already proven
- Main theorem structure is in place
- May need to fix compilation errors or incomplete proof branches
