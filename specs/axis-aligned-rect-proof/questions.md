# Q1: Complete Sorted Greedy or Pivot to Alternative?

**Asked:** 2026-02-14 (Iteration 3, Inquisitor phase)
**Status:** OPEN
**Context:** 95% complete with sorted greedy approach, but main blocker requires complex infrastructure

## The Situation

We're at 95% completion with the **sorted greedy approach**:
- ✅ Main theorem structure complete
- ✅ Build succeeds (with 3 sorries)
- ✅ Gy coverage proven (no sorries)
- ❌ Gx coverage blocked by `Gx_xOverlap` lemma requiring:
  - `ProcessedBefore R S` relation definition
  - `degree_monotonicity` lemma proving processing order relates to x-conflict degree
  - Complex infrastructure (estimated 5-10 additional lemmas)

## The Three Sorries

1. **sortedGreedyAux_sorted_disjoint** - List intersection (easy, needs BEq instance)
2. **gx_has_witness_general** - Witness lemma (medium, case analysis)
3. **Gx_xOverlap** - **MAIN BLOCKER** - Prove Gx is x-conflict-free (hard, needs infrastructure)

## Options

### Option A: Push Through with Sorted Greedy
- **Pros**: 95% done, structure complete, expert says "don't give up"
- **Cons**: Main blocker requires 5-10 new lemmas, complex infrastructure
- **Effort**: Medium-High
- **Risk**: Could get stuck again on degree_monotonicity proof

### Option B: Pivot to 2-SAT/SCC Approach  
- **Pros**: Simpler proof structure, mentioned in code as fallback
- **Cons**: Would discard current 95% progress, need to implement Tarjan/Kosaraju
- **Effort**: High (restructure entire proof)
- **Risk**: Implementation complexity of graph algorithms in Lean

### Option C: Try Direct Interval Intersection
- **Pros**: May avoid greedy algorithm complexity entirely
- **Cons**: Untested, might hit same issues
- **Effort**: Medium
- **Risk**: Unknown - might not work at all

### Option D: Hybrid - Finish Easy Sorries First
- **Pros**: Make progress on sorries #1 and #2, see if patterns emerge
- **Cons**: Still need to solve Gx_xOverlap eventually
- **Effort**: Low-Medium
- **Risk**: May not provide insight into main blocker

## Question

Given the expert's recommendation to "make baby lemmas" and "don't give up unless there's a strong mathematical reason", but also noting that the code itself suggests 2-SAT as a fallback "if stuck":

**Should we:**

1. **Invest in infrastructure** for sorted greedy (define ProcessedBefore, prove degree_monotonicity, complete the 5-10 lemmas needed)?

2. **Pivot to 2-SAT/SCC approach** and restructure the proof from scratch?

3. **Try a hybrid approach** - complete the 2 easy sorries first, then reassess Gx_xOverlap?

4. **Explore direct interval intersection** as a potentially simpler alternative?

## Additional Context

- Expert says: "Don't overthink too much. Write something. Compile something."
- 24-hour time limit suggests we should work efficiently
- Build currently succeeds (good sign for current approach)
- Code uses `open scoped Classical` - unclear if this violates "no classical tactic" constraint

## What I Need to Know

1. **Priority**: Is completing the proof with current approach the priority, or is finding the "best" proof more important?

2. **Risk tolerance**: Should we stick with 95% done approach even if it requires significant infrastructure, or pivot to potentially simpler approach?

3. **Time budget**: Is the 24-hour limit a hard constraint, or can we take longer if needed?

4. **Infrastructure cost**: Is building 5-10 lemmas for degree_monotonicity acceptable, or should we seek a simpler path?

5. **Alternative viability**: Are the alternatives (2-SAT, direct interval) actually simpler, or do they have hidden complexity?
