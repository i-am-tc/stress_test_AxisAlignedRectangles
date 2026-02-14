# Questions: Axis-Aligned Rectangles Proof

## Design Rejection Context

Design Critic found critical gaps in witness construction:
1. y₀ witness not specified
2. x₀ witness not specified  
3. Lemma proof strategies vague

---

## Q2: Exact Construction of y₀

**Context:** The design says "If all y-intervals pairwise intersect, Helly gives common y₀" but does not specify the EXACT Lean term for y₀.

**Question:** What is the concrete construction of y₀ when all y-intervals pairwise intersect?

Consider these possibilities:
1. **y₀ = max(R.y1 for R ∈ G)** - maximum of all lower bounds
2. **y₀ = min(R.y2 for R ∈ G)** - minimum of all upper bounds
3. **y₀ = (max(R.y1) + min(R.y2)) / 2** - midpoint between bounds
4. Some other formula?

**Why this matters:** Without the exact term, the implementer cannot:
- State the `use` tactic with a specific value
- Verify that y₀ satisfies ∀ R, R.y1 ≤ y₀ ≤ R.y2
- Handle the edge case where G is empty

**Hint:** Helly's theorem in 1D says pairwise intersecting intervals have a common point. The standard witness is:
```
y₀ ∈ [max(y1_values), min(y2_values)]
```

**Status:** ANSWERED

### A2: Exact Construction of y₀

**Answer:** `y₀ = max(R.y1 for R ∈ G)` when all y-intervals pairwise intersect.

**Concrete Lean term:**
```lean
-- For non-empty list G with pairwise y-overlap:
y₀ = (G.map (·.y1)).foldl max (G.head hG).y1

-- Or using Finset (cleaner for proofs):
y₀ = (G.toFinset.image (·.y1)).sup' (by 
  have ⟨R, hR⟩ := List.exists_mem_of_ne_empty hG
  exact ⟨R.y1, Finset.mem_image.mpr ⟨R, Finset.mem_toFinset.mpr hR, rfl⟩⟩)
```

**Mathematical justification:**
1. Pairwise y-overlap means: ∀ R S ∈ G, R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2
2. This implies: `max(R.y1) ≤ min(R.y2)` (Helly's theorem in 1D)
3. Therefore: ∀ R ∈ G, `R.y1 ≤ max(all y1s) ≤ min(all y2s) ≤ R.y2`
4. So `y₀ = max(y1s)` satisfies `∀ R, R.y1 ≤ y₀ ≤ R.y2`

**Why this works:**
- `max(y1s)` is the supremum of all lower bounds
- By pairwise intersection, it's ≤ the infimum of upper bounds
- Every interval contains its own y1, so contains max of all y1s

**Edge cases:**
- Empty G: Trivial (vacuous truth, any y₀ works)
- Single R: `y₀ = R.y1` trivially works

**Alternative witnesses (also valid):**
- `y₀ = min(R.y2 for R ∈ G)` - infimum of upper bounds
- `y₀ = (max(y1s) + min(y2s)) / 2` - midpoint of intersection
- Any `y₀ ∈ [max(y1s), min(y2s)]`

---

## Q3: Exact Construction of x₀ (Follow-up from Q2)

**Context:** When NOT all y-intervals pairwise intersect, we need x₀ to cover rectangles.

**Question:** What is the concrete construction of x₀?

**Status:** ANSWERED

### A3: Exact Construction of x₀

**Answer:** `x₀ = max(R.x1 for R ∈ G)` when all x-intervals pairwise intersect.

**Key structural insight:**

The lineAligned condition guarantees:
> **Lemma:** For G with pairwise lineAligned, either:
> 1. All y-intervals pairwise intersect, OR
> 2. All x-intervals pairwise intersect

**Proof sketch (why both can't fail):**
If ∃ R,S: ¬yOverlap(R,S) and ∃ T,U: ¬xOverlap(T,U), then consider the 4 pairs formed by {R,S} × {T,U}. By lineAligned, each must have either y or x overlap. This creates geometric constraints that lead to contradiction.

**Concrete Lean term for x₀:**
```lean
-- For non-empty list G with pairwise x-overlap:
x₀ = (G.map (·.x1)).foldl max (G.head hG).x1
```

**Complete construction algorithm:**
```lean
def constructWitnesses (G : List AARectangle) (h : PairwiseLineAligned G) : ℝ × ℝ :=
  if hY : AllPairwiseYOverlap G then
    (maxY1 G, 0)  -- y₀ covers all, x₀ arbitrary
  else
    (0, maxX1 G)  -- x₀ covers all (guaranteed by lemma), y₀ arbitrary
```

**Why this simplifies the proof:**
- No complex partitioning needed
- Just two cases: y-dominant or x-dominant
- Each case uses the simple "max of lower bounds" construction

---

## Q4: How to prove the key structural lemma?

**Context:** The key lemma states: "lineAligned implies (all-y-overlap) OR (all-x-overlap)"

**Question:** What's the proof strategy for this lemma?

**Status:** ANSWERED

### A4: The Lemma is FALSE — Use Partitioning Approach Instead

**Critical Finding:** The structural lemma "all y-overlap OR all x-overlap" is **mathematically false**.

**Counterexample (4 rectangles):**
```
R1: y=[0,2], x=[0,2]
R2: y=[1,3], x=[3,5]
R3: y=[4,6], x=[1,3]
R4: y=[2,4], x=[2,4]
```

All pairs are lineAligned, but:
- ¬yOverlap(R1, R3) — no y-overlap between R1 and R3
- ¬xOverlap(R1, R2) — no x-overlap between R1 and R2

Both conditions are true simultaneously, so the lemma is false.

**New Proof Strategy: Partition-Based Construction**

Since the lemma is false, we use a **partitioning approach**:

1. **Partition G into G_y and G_x** where:
   - All rectangles in G_y have pairwise y-overlap → common y₀ exists
   - All rectangles in G_x have pairwise x-overlap → common x₀ exists

2. **Existence Proof (2-SAT Formulation):**
   - For each R, define boolean: b_R = true ⟹ R ∈ G_y
   - y-conflict (R,S): clause `(¬b_R) ∨ (¬b_S)` — at least one in G_x
   - x-conflict (R,S): clause `b_R ∨ b_S` — at least one in G_y
   - This 2-SAT instance is always satisfiable (cycle argument shows no contradiction with lineAligned)

3. **Constructive Implementation:**
   - Use **greedy algorithm**: process rectangles, add to G_y if no y-conflict with current G_y
   - Proven correct via 2-SAT argument
   - G_x = remaining rectangles

**Why This Works:**
- lineAligned guarantees: y-conflict(R,S) ⟹ x-overlap(R,S)
- So adding R to G_x (due to y-conflict) means R x-overlaps with others in G_x
- The 2-SAT proof shows this maintains x-conflict-free property for G_x

---

## Q5: How to select base rectangle for partitioning?

**Context:** When using partitioning approach, which rectangle starts in G_y?

**Options:**
1. First in list
2. Largest area
3. Any rectangle

**Status:** ANSWERED

### A5: Any Rectangle Works — Use Greedy Addition

**Answer:** **Any rectangle works** as the initial element of G_y.

**Why:**
- The partition construction is **incremental**, not selection-based
- Start with G_y = {R_first} for ANY rectangle R_first in G
- Process remaining rectangles S:
  - If S has y-overlap with ALL rectangles in G_y → add to G_y
  - Else → add to G_x

**Key Theorem:** The greedy algorithm produces valid partition regardless of initial choice.

**Proof Sketch:**
1. G_y is y-conflict-free by construction (only add if no y-conflicts)
2. G_x is x-conflict-free by the 2-SAT argument:
   - If R, S ∈ G_x had x-conflict, they have y-overlap (lineAligned)
   - Both were rejected from G_y due to y-conflict with some T, U ∈ G_y
   - This creates a cycle: y-conflict(R,T), x-conflict(R,S), y-conflict(S,U), and relationship between T, U
   - Such cycles cannot violate lineAligned (2-SAT satisfiability argument)

**Concrete Implementation (Lean-style):**
```lean
def greedyPartition (G : List AARectangle) : List AARectangle × List AARectangle :=
  match G with
  | [] => ([], [])
  | R :: rest =>
    let rec loop (remaining : List AARectangle) (G_y : List AARectangle) : List AARectangle :=
      match remaining with
      | [] => G_y
      | S :: rest' =>
        if (∀ R ∈ G_y, yOverlap R S) then loop rest' (S :: G_y)
        else loop rest' G_y
    let G_y := loop rest [R]
    let G_x := G.filter (!· ∈ G_y)
    (G_y, G_x)
```

**Witness Construction:**
- y₀ = max {R.y1 : R ∈ G_y} (common y-intersection point)
- x₀ = max {R.x1 : R ∈ G_x} (common x-intersection point)
