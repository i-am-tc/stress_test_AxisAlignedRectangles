# Implementation Plan: Axis-Aligned Rectangles Proof

## Test Strategy

### Unit Tests (Lean `#eval` / `example`)

#### 1. Definition Tests
| Function | Test Case | Expected |
|----------|-----------|----------|
| `yOverlap` | `⟨0,2,0,2⟩` vs `⟨0,2,1,3⟩` | `true` (overlaps at [1,2]) |
| `yOverlap` | `⟨0,2,0,2⟩` vs `⟨0,2,3,5⟩` | `false` (disjoint y-intervals) |
| `xOverlap` | `⟨0,2,0,2⟩` vs `⟨1,3,0,2⟩` | `true` (overlaps at [1,2]) |
| `xOverlap` | `⟨0,2,0,2⟩` vs `⟨3,5,0,2⟩` | `false` (disjoint x-intervals) |
| `lineAligned` | Same as yOverlap or xOverlap | `yOverlap ∨ xOverlap` |
| `yCover y₀ R` | `y₀=1.5, R=⟨0,2,1,2⟩` | `true` (1 ≤ 1.5 ≤ 2) |
| `xCover x₀ R` | `x₀=1.5, R=⟨1,2,0,2⟩` | `true` (1 ≤ 1.5 ≤ 2) |

#### 2. Algorithm Tests
| Function | Test Case | Expected |
|----------|-----------|----------|
| `xConflictDegree R [R,S,T]` | R not overlapping S only | `1` |
| `sortByXConflictDegree` | Mixed degrees | Descending order |
| `greedyPartition` | All y-overlapping rects | `(G, [])` |
| `greedyPartition` | Mixed rects | G_y y-conflict-free, G_x has witnesses |
| `computeY0 [R1,R2,R3]` | y1 values [0,2,1] | `2` |
| `computeX0 [R1,R2,R3]` | x1 values [0,2,1] | `2` |

#### 3. Lemma Tests (example proofs)
| Lemma | Test Case | Expected |
|-------|-----------|----------|
| `xOverlap_of_not_yOverlap` | lineAligned, not yOverlap | xOverlap provable |
| `four_rect_structure` | Valid 4-rect config | `¬yOverlap R U ∨ ¬yOverlap S T` |

### Integration Tests

#### IT-1: Sorted Greedy Correctness
```lean
example : let G := [
  ⟨0, 2, 0, 2, by omega, by omega⟩,  -- R1
  ⟨1, 3, 3, 5, by omega, by omega⟩,  -- R2 (y-disjoint with R1)
  ⟨2, 4, 0, 2, by omega, by omega⟩   -- R3 (x-overlaps R1, y-disjoint with R2)
];
let (G_y, G_x) := sortedGreedy G;
∀ R ∈ G_y, ∀ S ∈ G_y, yOverlap R S
:= by sorry  -- Will be provable after implementation
```

#### IT-2: Full Coverage
```lean
example : let G := [
  ⟨0, 2, 0, 2, by omega, by omega⟩,
  ⟨1, 3, 3, 5, by omega, by omega⟩
];
let (G_y, G_x) := sortedGreedy G;
let y₀ := computeY0 G_y;
let x₀ := computeX0 G_x;
∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R
:= by sorry  -- Will be provable after main theorem
```

### E2E Test Scenario (Manual Verification)

**Scenario:** Verify complete proof on 4-rectangle counterexample structure

**Prerequisites:**
- `lake build` succeeds with no errors
- `lake check` confirms no axioms used

**Steps:**
1. Run `lake build` in project root
2. Verify output shows no compilation errors
3. Run `lake check` to verify no axioms
4. Open `Main.lean` in Lean environment
5. Verify theorem `exists_two_lines_covering` has no `sorry`
6. Verify `#check exists_two_lines_covering` shows correct type

**Expected Outcome:**
- Build succeeds
- No axioms reported
- Main theorem is complete with all sub-lemmas proved

---

## Implementation Steps (TDD Order)

### Step 1: Define Overlap and Cover Predicates
**Files:** `Main.lean`
**Tests:** Unit tests for yOverlap, xOverlap, yCover, xCover

**Code:**
```lean
def yOverlap (R S : AARectangle) : Prop := R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2
def xOverlap (R S : AARectangle) : Prop := R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2
def yCover (y₀ : ℝ) (R : AARectangle) : Prop := R.y1 ≤ y₀ ∧ y₀ ≤ R.y2
def xCover (x₀ : ℝ) (R : AARectangle) : Prop := R.x1 ≤ x₀ ∧ x₀ ≤ R.x2
```

**Tests Pass When:** `#eval` statements return expected values for basic overlap cases

**Demo:** Can compute overlap relations between rectangles

---

### Step 2: Refactor lineAligned to Use yOverlap/xOverlap
**Files:** `Main.lean`
**Tests:** Existing lineAligned behavior preserved

**Code:**
```lean
def lineAligned (R S : AARectangle) : Prop := yOverlap R S ∨ xOverlap R S
```

**Tests Pass When:** All existing lineAligned tests still work

**Demo:** Simplified lineAligned definition verified

---

### Step 3: Define xConflictDegree
**Files:** `Main.lean`
**Tests:** Unit tests for degree computation

**Code:**
```lean
def xConflictDegree (R : AARectangle) (G : List AARectangle) : Nat :=
  (G.filter (fun S => S ≠ R ∧ ¬xOverlap R S)).length
```

**Tests Pass When:** 
- Single rect in list has degree 0
- Two non-overlapping rects have degree 1 each
- Overlapping pair has degree 0 each

**Demo:** Can compute x-conflict degrees for arbitrary rectangle lists

---

### Step 4: Implement sortedGreedy Algorithm
**Files:** `Main.lean`
**Tests:** Integration test IT-1

**Code:**
```lean
def sortByXConflictDegree (G : List AARectangle) : List AARectangle :=
  G.toArray |>.sortOn (fun R => -(xConflictDegree R G : Int)) |>.toList

def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle :=
  let sorted := sortByXConflictDegree G
  let rec go (remaining : List AARectangle) (G_y : List AARectangle) : List AARectangle × List AARectangle :=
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

**Tests Pass When:**
- All-y-overlapping list returns `(G, [])`
- Mixed list produces valid partition
- Empty list returns `([], [])`

**Demo:** Can partition rectangles into G_y and G_x

---

### Step 5: Implement Witness Computation
**Files:** `Main.lean`
**Tests:** Unit tests for computeY0, computeX0

**Code:**
```lean
def computeY0 (G_y : List AARectangle) : ℝ :=
  match G_y.map (·.y1) |>.maximum? with
  | some y => y
  | none => 0  -- G_y non-empty by construction

def computeX0 (G_x : List AARectangle) : ℝ :=
  match G_x.map (·.x1) |>.maximum? with
  | some x => x
  | none => 0
```

**Tests Pass When:**
- Single rect returns its y1/x1
- Multiple rects return maximum y1/x1
- Empty list returns 0

**Demo:** Can compute witness values y₀ and x₀ from partitions

---

### Step 6: Prove Basic Baby Lemmas
**Files:** `Main.lean`
**Tests:** `example` proofs pass

**Lemmas:**
1. `yOverlap_def` - Definition unfolding (trivial)
2. `xOverlap_of_not_yOverlap` - From lineAligned disjunction

**Code:**
```lean
lemma xOverlap_of_not_yOverlap (R S : AARectangle) 
    (hLA : lineAligned R S) (hnY : ¬yOverlap R S) :
    xOverlap R S := by
  rw [lineAligned] at hLA
  tauto
```

**Tests Pass When:** `example` using lemma compiles without sorry

**Demo:** Can derive xOverlap from lineAligned when yOverlap fails

---

### Step 7: Prove four_rect_structure Lemma
**Files:** `Main.lean`
**Tests:** `example` proof with 4-rectangle config

**Lemma:**
```lean
lemma four_rect_structure (R S T U : AARectangle) 
    (hRS : yOverlap R S) (hTU : yOverlap T U)
    (hnRT : ¬yOverlap R T) (hnSU : ¬yOverlap S U) :
    ¬yOverlap R U ∨ ¬yOverlap S T
```

**Tests Pass When:** Example with valid 4-rect structure proves the disjunction

**Demo:** Can reason about 4-rectangle geometric constraints

---

### Step 8: Prove Interval Spanning Lemmas
**Files:** `Main.lean`
**Tests:** `example` proofs for interval properties

**Lemmas:**
1. `interval_spanning` - If X overlaps disjoint A and B, X spans gap
2. `spanning_intervals_overlap` - Two spanning intervals must overlap

**Tests Pass When:** Interval examples compile

**Demo:** Can reason about interval containment and spanning

---

### Step 9: Prove sortedGreedy_Gy_yOverlap
**Files:** `Main.lean`
**Tests:** Integration test IT-1 passes

**Lemma:**
```lean
lemma sortedGreedy_Gy_yOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) :
    let (G_y, _) := sortedGreedy G
    ∀ R ∈ G_y, ∀ S ∈ G_y, yOverlap R S
```

**Proof Strategy:**
- Induction on sorted list processing
- G_y maintained y-conflict-free by construction
- Each addition checks yOverlap with all existing G_y

**Tests Pass When:** IT-1 example compiles without sorry

**Demo:** Proved G_y partition is always y-conflict-free

---

### Step 10: Prove sortedGreedy_Gx_xOverlap (Main Lemma)
**Files:** `Main.lean`
**Tests:** Integration test IT-1 fully passes

**Lemma:**
```lean
lemma sortedGreedy_Gx_xOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) :
    let (_, G_x) := sortedGreedy G
    ∀ R ∈ G_x, ∀ S ∈ G_x, xOverlap R S
```

**Proof Strategy:**
- By contradiction: assume R, S ∈ G_x with ¬xOverlap
- By lineAligned: both yOverlap R S
- Each blocked by some T, U ∈ G_y with ¬yOverlap
- Apply four_rect_structure → ¬yOverlap R U ∨ ¬yOverlap S T
- Use degree_monotonicity to show sorting prevents this structure

**Tests Pass When:** IT-1 example compiles without sorry

**Demo:** Proved G_x partition is always x-conflict-free

---

### Step 11: Prove Coverage from Partitions
**Files:** `Main.lean`
**Tests:** Integration test IT-2 passes

**Lemma:**
```lean
lemma partition_coverage (G : List AARectangle) (hG : Pairwise lineAligned G) :
    let (G_y, G_x) := sortedGreedy G
    let y₀ := computeY0 G_y
    let x₀ := computeX0 G_x
    ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R
```

**Proof Strategy:**
- R ∈ G_y → yCover y₀ R (by yOverlap + y₀ = max y1s)
- R ∈ G_x → xCover x₀ R (by xOverlap + x₀ = max x1s)

**Tests Pass When:** IT-2 example compiles without sorry

**Demo:** Proved witnesses cover all rectangles

---

### Step 12: Complete Main Theorem
**Files:** `Main.lean`
**Tests:** All tests pass, `lake build` succeeds

**Theorem:**
```lean
theorem exists_two_lines_covering (G : List AARectangle)
    (h : Pairwise lineAligned G) :
    ∃ (y0 x0 : ℝ),
      ∀ R ∈ G, yCover y0 R ∨ xCover x0 R := by
  use computeY0 (sortedGreedy G).1
  use computeX0 (sortedGreedy G).2
  exact partition_coverage G h
```

**Tests Pass When:** `lake build` completes without errors

**Demo:** Complete constructive proof of the theorem

---

### Step 13: Verification and Cleanup
**Files:** `Main.lean`
**Tests:** E2E scenario

**Actions:**
1. Run `lake build` - must succeed
2. Run `lake check` - must show no axioms
3. Remove any unused imports
4. Add documentation comments
5. Update theorem to use `Pairwise` idiom

**Tests Pass When:** E2E scenario completes successfully

**Demo:** Production-ready Lean proof with no axioms

---

## Success Criteria Summary

| Step | Deliverable | Verification |
|------|-------------|--------------|
| 1-5 | Algorithm implementation | `#eval` tests pass |
| 6-8 | Baby lemmas | `example` proofs compile |
| 9-10 | Partition correctness | Integration tests pass |
| 11-12 | Coverage and main theorem | `lake build` succeeds |
| 13 | No axioms, clean code | `lake check` passes |

## Dependencies

```mermaid
graph LR
    S1[Step 1: Overlap Defs] --> S2[Step 2: lineAligned]
    S2 --> S3[Step 3: xConflictDegree]
    S3 --> S4[Step 4: sortedGreedy]
    S4 --> S5[Step 5: Witnesses]
    S2 --> S6[Step 6: Basic Lemmas]
    S6 --> S7[Step 7: four_rect]
    S7 --> S8[Step 8: Interval Lemmas]
    S4 --> S9[Step 9: Gy Correctness]
    S6 --> S9
    S9 --> S10[Step 10: Gx Correctness]
    S7 --> S10
    S8 --> S10
    S5 --> S11[Step 11: Coverage]
    S9 --> S11
    S10 --> S11
    S11 --> S12[Step 12: Main Theorem]
    S12 --> S13[Step 13: Verification]
```

## Risk Mitigation

| Risk | Trigger | Mitigation |
|------|---------|------------|
| four_rect_structure too hard | >2 iterations stuck | Simplify to case analysis |
| Gx_xOverlap proof blocked | >3 iterations | Fall back to 2-SAT/SCC approach |
| Decidable instance issues | Compile errors | Use explicit decidability proofs |
| Performance issues | `lake build` >5min | Optimize data structures |
