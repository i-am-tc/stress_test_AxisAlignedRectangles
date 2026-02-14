---
status: completed
created: 2026-02-13
started: 2026-02-13
completed: 2026-02-13
---
# Task: Prove four_rect_structure Lemma

## Description
Prove the key geometric lemma `four_rect_structure` that establishes a structural constraint on any valid 4-rectangle configuration.

## Background
This lemma is central to the G_x correctness proof. Given four rectangles with specific overlap relationships, it proves that at least one of two conditions must hold: ¬yOverlap R U or ¬yOverlap S T. This constraint makes the problematic 4-rectangle structure impossible.

## Reference Documentation
**Required:**
- Design: specs/axis-aligned-rectangles-proof/design.md (Section 4.4.1)

**Additional References:**
- specs/axis-aligned-rectangles-proof/context.md (Section: Baby Lemmas Required)
- specs/axis-aligned-rectangles-proof/plan.md (Step 7)

**Note:** You MUST read the design document before beginning implementation.

## Technical Requirements
1. Prove `four_rect_structure (R S T U : AARectangle) (hRS : yOverlap R S) (hTU : yOverlap T U) (hnRT : ¬yOverlap R T) (hnSU : ¬yOverlap S U) : ¬yOverlap R U ∨ ¬yOverlap S T`
   - Use interval ordering arguments
   - May need case analysis on interval positions

## Dependencies
- Task 1: Define Overlap and Cover Predicates (provides yOverlap definition)
- Task 6: Prove Basic Baby Lemmas (provides yOverlap_def)

## Implementation Approach
1. TDD: Write `example` with concrete 4-rectangle config
2. Analyze interval ordering constraints
3. Prove by case analysis on relative interval positions
4. Verify example compiles without sorry

## Acceptance Criteria

1. **Lemma Proves**
   - Given the lemma statement with four rectangle hypotheses
   - When compiling the proof
   - Then no errors or sorry

2. **Example With Valid Config Proves**
   - Given a concrete 4-rectangle configuration matching hypotheses
   - When proving the disjunction conclusion
   - Then example compiles without sorry

3. **No Classical Tactic Used**
   - Given the proof code
   - When reviewing
   - Then no `classical` tactic appears

4. **Uses Baby Lemmas**
   - Given the proof structure
   - When reviewing dependencies
   - Then uses yOverlap_def or similar basic lemmas

## Metadata
- **Complexity**: Medium
- **Labels**: proof, lemmas, geometry, intervals
- **Required Skills**: Lean 4 proofs, case analysis, interval reasoning
