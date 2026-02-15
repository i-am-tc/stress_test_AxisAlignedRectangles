---
status: completed
created: 2026-02-14
started: 2026-02-14
completed: 2026-02-14
---
# Task: Add Baby Lemmas for Inequality Derivation

## Description
Add three baby lemmas for deriving inequality from overlap properties: `ne_of_not_xOverlap`, `ne_of_not_yOverlap`, and `ne_of_xOverlap_not_xOverlap`.

## Background
The main Gx_xOverlap proof requires deriving R ≠ S from ¬xOverlap R S, and similar inequalities. These baby lemmas encapsulate the pattern.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rect-proof/design.md (Step 3.0)

**Additional References:**
- specs/axis-aligned-rect-proof/plan.md (Phase 3, Step 3.0)
- Main.lean lines 209, 218 (existing xOverlap_self, yOverlap_self)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Add `ne_of_not_xOverlap` after line 220
2. Add `ne_of_not_yOverlap` after that
3. Add `ne_of_xOverlap_not_xOverlap` after that
4. All lemmas must compile without sorry

## Dependencies
- task-02-fix-witness-lemma (foundation must be solid)

## Implementation Approach
1. Define `ne_of_not_xOverlap` using intro + subst + contradiction with xOverlap_self
2. Define `ne_of_not_yOverlap` analogously with yOverlap_self
3. Define `ne_of_xOverlap_not_xOverlap` using subst + contradiction
4. Run `lake build` to verify lemmas compile

## Acceptance Criteria

1. **ne_of_not_xOverlap Compiles**
   - Given signature `(R S : AARectangle) (h : ¬xOverlap R S) : R ≠ S`
   - When Lean type-checks the proof
   - Then lemma compiles without sorry

2. **ne_of_not_yOverlap Compiles**
   - Given signature `(R S : AARectangle) (h : ¬yOverlap R S) : R ≠ S`
   - When Lean type-checks the proof
   - Then lemma compiles without sorry

3. **ne_of_xOverlap_not_xOverlap Compiles**
   - Given signature `(R S T : AARectangle) (hxRT : xOverlap R T) (hnRS : ¬xOverlap R S) : S ≠ T`
   - When Lean type-checks the proof
   - Then lemma compiles without sorry

4. **Build Verification**
   - Given all baby lemmas added
   - When running `lake build`
   - Then build succeeds with no new errors

## Metadata
- **Complexity**: Low
- **Labels**: baby-lemma, inequality, infrastructure
- **Required Skills**: Lean 4, basic tactics
