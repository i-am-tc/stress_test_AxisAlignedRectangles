---
status: completed
created: 2026-02-14
started: "2026-02-14"
completed: "2026-02-14"
---
# Task: Add Membership Conversion Lemmas

## Description
Add lemmas to convert partition membership (`R ∈ (sortedGreedy G).1` or `.2`) to original list membership (`R ∈ G`).

## Background
Infrastructure lemmas expect `R ∈ G` parameters, but we have `R ∈ (sortedGreedy G).2`. These lemmas bridge the gap using list permutation properties.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.0b)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.0b)
- Main.lean sortedGreedy definition

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add `sortedGreedy_perm` lemma proving `(sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G`
2. Add `sortedGreedy_mem_of_mem_partition` using the permutation lemma
3. Both lemmas must compile (may use sorry temporarily in perm proof)

## Dependencies
- task-03-baby-lemmas (ordered after)

## Implementation Approach
1. Define `sortedGreedy_perm` with induction on G
2. For nil case: use simp [sortedGreedy]
3. For cons case: use IH and permutation transitivity
4. Define `sortedGreedy_mem_of_mem_partition` using Perm.mem_iff_of_perm
5. Verify both compile

## Acceptance Criteria

1. **sortedGreedy_perm Type-Checks**
   - Given signature `(G : List AARectangle) : (sortedGreedy G).1 ++ (sortedGreedy G).2 ~ G`
   - When Lean type-checks
   - Then lemma compiles (may have sorry in cons case initially)

2. **sortedGreedy_mem_of_mem_partition Compiles**
   - Given signature converting partition membership to original
   - When using Perm.mem_iff_of_perm
   - Then lemma compiles without sorry

3. **Build Verification**
   - Given both lemmas added
   - When running `lake build`
   - Then build succeeds

## Metadata
- **Complexity**: Medium
- **Labels**: membership, permutation, infrastructure
- **Required Skills**: Lean 4, List.Perm
