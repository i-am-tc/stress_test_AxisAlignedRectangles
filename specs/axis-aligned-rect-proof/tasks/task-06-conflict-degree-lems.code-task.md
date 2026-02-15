---
status: completed
created: 2026-02-14
started: 2026-02-15
completed: 2026-02-15
---
# Task: Implement xConflict_degree_from_conflicts Lemma

## Description
Prove that if S conflicts with multiple rectangles in x, its xConflictDegree is at least the count of distinct conflicts.

## Background
This lemma establishes that having multiple conflicts implies high degree, needed for Subcase A1/B1 proofs.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.2)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.2)
- Main.lean xConflictDegree definition

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Lemma signature:
   ```lean
   lemma xConflict_degree_from_conflicts (G : List AARectangle) (S R T : AARectangle)
       (hSinG : S ∈ G) (hRinG : R ∈ G) (hTinG : T ∈ G)
       (hnRS : ¬xOverlap R S) (hnTS : ¬xOverlap T S)
       (hneq : R ≠ T) :
       xConflictDegree S G ≥ 2
   ```
2. Proof must count distinct conflicting elements

## Dependencies
- task-03-baby-lemmas (ne_of_not_xOverlap may be used)

## Implementation Approach
1. Unfold xConflictDegree definition
2. Show R and T are both in the conflict set
3. Use hneq to show they're distinct
4. Conclude count ≥ 2

## Acceptance Criteria

1. **Lemma Compiles**
   - Given the full signature
   - When Lean type-checks the proof
   - Then lemma compiles (may have sorry initially)

2. **Type Correctness**
   - Given two distinct conflicts with S
   - When using the lemma
   - Then conclusion is `xConflictDegree S G ≥ 2`

3. **Build Verification**
   - Given lemma added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: Medium
- **Labels**: degree, conflicts, counting
- **Required Skills**: Lean 4, set/cardinality reasoning
