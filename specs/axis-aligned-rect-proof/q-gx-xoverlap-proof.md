# Question Q12: Exact Proof Steps for Gx_xOverlap

**Asked:** 2026-02-14 Iteration 3
**Status:** OPEN
**Context:** Design rejected - Gx_xOverlap proof incomplete

## The Problem

The design document has TWO contradictory approaches:
- **Phase 3.3**: Claims "the proof is simpler" - just needs lineAligned + four_rect_structure
- **Phase 4**: Shows code with `sorry` that says "TODO: Prove using degree monotonicity"

**Neither shows complete proof steps.**

## Critical Gap

From analyzing Main.lean (lines 697-723):

The proof structure is:
1. R, S ∈ Gx, assume ¬xOverlap R S for contradiction
2. Get witnesses: T blocks R, U blocks S (both T, U ∈ Gy)
3. From four_rect_structure: ¬yOverlap R U ∨ ¬yOverlap S T
4. Say ¬yOverlap R U → xOverlap R U (from lineAligned)

**But then what?** xOverlap R U does NOT contradict ¬xOverlap R S!

Counterexample (geometrically valid):
- R.x = [0, 2], U.x = [1, 3], S.x = [2, 4]
- xOverlap R U ✓, xOverlap U S ✓, ¬xOverlap R S ✓

So pure interval geometry does NOT give a contradiction.

## The Question

The design mentions "degree monotonicity and sorted order" but doesn't explain the mechanism.

**What are the EXACT proof steps for Gx_xOverlap?**

Specifically:
1. **What lemma is "degree monotonicity"?** (Exact Lean statement?)
2. **How does sorted order help?** (What invariant does it maintain?)
3. **What is the exact contradiction?** (Step-by-step from sorted order to ¬xOverlap R S being impossible)

The design MUST show:
- The exact lemma statements (no `sorry`)
- The proof structure that uses sorting
- Why the valid geometric configuration (R=[0,2], U=[1,3], S=[2,4]) cannot occur given the algorithm's processing order

## Line References
- Main.lean lines 720, 723: The `sorry` statements
- design.md lines 255-273: Incomplete proof sketch
