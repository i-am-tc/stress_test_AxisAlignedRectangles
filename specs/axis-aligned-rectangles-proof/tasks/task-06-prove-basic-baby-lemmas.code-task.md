---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Prove Basic Baby Lemmas

## Description
Prove the foundational lemmas `yOverlap_def` and `xOverlap_of_not_yOverlap` that will be used throughout the main proofs.

## Background
Baby lemmas break down complex proofs into manageable pieces. These basic lemmas establish the relationship between lineAligned and its component overlap predicates.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.1)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Baby Lemmas Required)
- specs/axis-aligned-rectangles-proof/plan.md (Step 6)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Prove `yOverlap_def (R S : AARectangle) : yOverlap R S ↔ R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2`
   - Trivial - just definition unfolding
2. Prove `xOverlap_of_not_yOverlap (R S : AARectangle) (hLA : lineAligned R S) (hnY : ¬yOverlap R S) : xOverlap R S`
   - Use disjunction elimination on lineAligned
   - NOT by classical - use constructive tauto

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides definitions)
- Task 2: Refactor lineAligned (provides lineAligned definition)

## Implementation Approach
1. TDD: Write `example` proofs that use these lemmas
2. Prove yOverlap_def using rfl or simp
3. Prove xOverlap_of_not_yOverlap using disjunction handling
4. Verify examples compile without sorry

## Acceptance Criteria

1. **yOverlap_def Proves**
   - Given the lemma statement
   - When compiling the proof
   - Then no errors or sorry

2. **xOverlap_of_not_yOverlap Proves**
   - Given lineAligned and ¬yOverlap hypotheses
   - When proving xOverlap
   - Then proof completes without sorry or classical

3. **Example Using Lemma Compiles**
   - Given an example using `xOverlap_of_not_yOverlap`
   - When compiling
   - Then compiles without sorry

4. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

## Metadata
- **Complexity**: Low
- **Labels**: proof, lemmas, baby-lemmas
- **Required Skills**: Lean 4 proofs, constructive logic
