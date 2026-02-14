# Axis-Aligned Rectangles Proof - Design Document

## 1. Overview

### 1.1 Problem Statement

Prove that for any list of axis-aligned rectangles where every pair shares at least one axis overlap (lineAligned), there exist two perpendicular lines (horizontal at y₀, vertical at x₀) such that every rectangle is intersected by at least one line.

### 1.2 Solution Summary

Use a **sorted greedy partitioning algorithm** that:
1. Sorts rectangles by descending x-conflict degree
2. Greedily assigns rectangles to G_y (y-coverable) or G_x (x-coverable)
3. Constructs y₀ and x₀ from the resulting partitions

The algorithm is fully constructive (no classical logic) and the proof uses geometric constraints derived from the lineAligned property.

### 1.3 Confidence Score

**80/100** - Proceeding autonomously per constraint #1006.

---

## 2. Detailed Requirements

### REQ-1: Algorithm Selection
Use sorted greedy algorithm with inductive proof. Rationale: simpler Lean implementation, geometric proof aligns with domain.

### REQ-2: Sorted Greedy Algorithm
```lean
def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle
```
Sort by descending x-conflict degree, then greedily partition.

### REQ-3: Processing Order Invariant
When processing R, all S with ¬xOverlap(R, S) have already been assigned.

### REQ-4: Success Criteria
- G_y is y-conflict-free
- G_x is x-conflict-free  
- y₀ covers G_y, x₀ covers G_x
- Partition covers all rectangles

### REQ-5: Constraints
- #1003: No `classical` tactic
- #1004: No new axioms
- #1005: Use baby lemmas

### REQ-6: Baby Lemmas
Seven key lemmas for proof decomposition.

### REQ-7: Proof Structure (CORRECTED - Not Contradiction!)
Sorting Invariant Proof: The proof uses the sorting invariant to show any two G_x elements must have overlapping x-intervals. This is NOT a contradiction proof - it's **constructive interval analysis** using degree ordering and geometric constraints.

Key baby lemmas:
- `yOverlap_def`: Basic overlap definition
- `xOverlap_of_not_yOverlap`: From lineAligned
- `four_rect_structure`: 4-rectangle structural lemma (¬yOverlap R U ∨ ¬yOverlap S T)
- `interval_spanning`: If X overlaps disjoint A and B, X spans the gap
- `spanning_intervals_overlap`: Two spanning intervals must overlap
- `degree_monotonicity`: Sorting degree invariant

### REQ-8: Fallback
2-SAT with constructive SCC solver if greedy proof fails.

### REQ-9: Edge Cases
Handle empty, singleton, and uniform overlap cases.

### REQ-10: Confidence
80% overall, with algorithm correctness at 90%.

---

## 3. Architecture Overview

```mermaid
graph TB
    subgraph Input
        G[List of AARectangle G]
        H[Pairwise lineAligned hypothesis]
    end
    
    subgraph Algorithm
        SORT[Sort by xConflictDegree DESC]
        GREEDY[Greedy Partition]
        PART[G_y, G_x partition]
    end
    
    subgraph Witnesses
        Y0[Compute y₀ from G_y y-intervals]
        X0[Compute x₀ from G_x x-intervals]
    end
    
    subgraph Output
        COVER[Every R ∈ G covered by y₀ or x₀]
    end
    
    subgraph Proof
        LEMMAS[Baby Lemmas]
        IH[Strengthened Induction Hypothesis]
        MAIN[Main Theorem]
    end
    
    G --> SORT
    H --> GREEDY
    SORT --> GREEDY
    GREEDY --> PART
    PART --> Y0
    PART --> X0
    Y0 --> COVER
    X0 --> COVER
    
    LEMMAS --> MAIN
    IH --> MAIN
    PART --> MAIN
```

### 3.1 Proof Flow

```mermaid
sequenceDiagram
    participant G as Input List
    participant S as Sorter
    participant P as Partitioner
    participant Y as y₀ Computer
    participant X as x₀ Computer
    participant T as Theorem
    
    G->>S: List AARectangle
    S->>P: Sorted by xConflictDegree
    P->>P: For each R: y-conflict with G_y?
    alt No y-conflict
        P->>P: Add to G_y
    else Has y-conflict
        P->>P: Add to G_x
    end
    P->>Y: G_y partition
    P->>X: G_x partition
    Y->>T: y₀ = max(G_y.y1)
    X->>T: x₀ = max(G_x.x1)
    T->>T: Prove coverage via lemmas
```

---

## 4. Components and Interfaces

### 4.1 Data Structures

```lean
structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2
```

### 4.2 Core Definitions

```lean
def yOverlap (R S : AARectangle) : Prop :=
  R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2

def xOverlap (R S : AARectangle) : Prop :=
  R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2

def lineAligned (R S : AARectangle) : Prop :=
  yOverlap R S ∨ xOverlap R S

def yCover (y₀ : ℝ) (R : AARectangle) : Prop :=
  R.y1 ≤ y₀ ∧ y₀ ≤ R.y2

def xCover (x₀ : ℝ) (R : AARectangle) : Prop :=
  R.x1 ≤ x₀ ∧ x₀ ≤ R.x2

def xConflictDegree (R : AARectangle) (G : List AARectangle) : Nat :=
  (G.filter (fun S => S ≠ R ∧ ¬xOverlap R S)).length
```

### 4.3 Algorithm Components

#### 4.3.1 Sorter

```lean
def sortByXConflictDegree (G : List AARectangle) : List AARectangle :=
  G.toArray |>.sortOn (fun R => -(xConflictDegree R G)) |>.toList
```

**Responsibility:** Order rectangles so high x-conflict rectangles are processed first.

**Invariant:** Output preserves all elements of input.

#### 4.3.2 Partitioner

```lean
def greedyPartition (sorted : List AARectangle) : List AARectangle × List AARectangle :=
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

**Responsibility:** Assign each rectangle to G_y or G_x maintaining invariants.

**Invariants:**
- G_y is always y-conflict-free
- Every G_x element has a y-conflict witness in G_y

#### 4.3.3 Witness Computer

```lean
def computeY0 (G_y : List AARectangle) : ℝ :=
  match G_y.map (·.y1) |>.maximum? with
  | some y => y
  | none => 0  -- G_y non-empty by construction

def computeX0 (G_x : List AARectangle) : ℝ :=
  match G_x.map (·.x1) |>.maximum? with
  | some x => x
  | none => 0  -- G_x may be empty; handle separately
```

**Responsibility:** Compute y₀ and x₀ from partition boundaries.

### 4.4 Proof Components

#### 4.4.1 Baby Lemmas

```lean
lemma yOverlap_def (R S : AARectangle) :
    yOverlap R S ↔ R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2

lemma xOverlap_of_not_yOverlap (R S : AARectangle) 
    (hLA : lineAligned R S) (hnY : ¬yOverlap R S) :
    xOverlap R S

lemma four_rect_structure (R S T U : AARectangle) 
    (hRS : yOverlap R S)
    (hTU : yOverlap T U)
    (hnRT : ¬yOverlap R T)
    (hnSU : ¬yOverlap S U) :
    ¬yOverlap R U ∨ ¬yOverlap S T

lemma interval_spanning (X A B : Interval) 
    (hXA : Overlap X A) (hXB : Overlap X B) (hnAB : ¬Overlap A B) :
    SpansGap X A B

lemma spanning_intervals_overlap (X Y A B : Interval)
    (hX : SpansGap X A B) (hY : SpansGap Y A B) :
    Overlap X Y

lemma degree_monotonicity (G : List AARectangle) (R S : AARectangle)
    (hRfirst : ProcessedBefore R S) (hnRS : ¬xOverlap R S) :
    xConflictDegree R G ≥ xConflictDegree S G
```

#### 4.4.2 Main Correctness Lemmas

```lean
lemma sortedGreedy_Gy_yOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) :
    let (G_y, _) := sortedGreedy G
    ∀ R ∈ G_y, ∀ S ∈ G_y, yOverlap R S

lemma sortedGreedy_Gx_xOverlap (G : List AARectangle) (hG : Pairwise lineAligned G) :
    let (_, G_x) := sortedGreedy G
    ∀ R ∈ G_x, ∀ S ∈ G_x, xOverlap R S
```

#### 4.4.3 Main Theorem

```lean
theorem lineAligned_exists_cover (G : List AARectangle) (hG : Pairwise lineAligned G) :
    ∃ y₀ x₀, ∀ R ∈ G, yCover y₀ R ∨ xCover x₀ R
```

---

## 5. Data Models

```mermaid
classDiagram
    class AARectangle {
        +x1 : ℝ
        +x2 : ℝ
        +y1 : ℝ
        +y2 : ℝ
        +x1_le_x2 : x1 ≤ x2
        +y1_le_y2 : y1 ≤ y2
    }
    
    class Partition {
        +G_y : List AARectangle
        +G_x : List AARectangle
        +disjoint : G_y ∩ G_x = ∅
        +covers : G_y ∪ G_x = G
    }
    
    class Witnesses {
        +y₀ : ℝ
        +x₀ : ℝ
    }
    
    class LineAligned {
        +R : AARectangle
        +S : AARectangle
        +prop : yOverlap ∨ xOverlap
    }
    
    AARectangle "2" --> LineAligned : relates
    Partition "1" --> AARectangle : contains
    Witnesses "1" --> Partition : computed from
```

---

## 6. Error Handling

### 6.1 Edge Cases

| Case | Handling | Proof Strategy |
|------|----------|----------------|
| Empty list | Vacuously true | `∀ R ∈ [], P R` is trivial |
| Single rect | y₀ = R.y1, x₀ = R.x1 | Both conditions met |
| All y-overlap | G_y = G, G_x = [] | Only y₀ needed |
| All x-overlap | G_y = [], G_x = G | Only x₀ needed |

### 6.2 Degenerate Rectangles

Rectangles with zero area (y1 = y2 or x1 = x2):
- Handled by ≤ in overlap definitions
- Still well-defined lineAligned relation

---

## 7. Testing Strategy

### 7.1 Unit Tests (Lean)

```lean
-- Test basic definitions
#eval yOverlap ⟨0, 2, 0, 2, by omega, by omega⟩ ⟨1, 3, 0, 2, by omega, by omega⟩
-- Expected: true

-- Test partition
#eval sortedGreedy [
  ⟨0, 2, 0, 2, by omega, by omega⟩,
  ⟨1, 3, 3, 5, by omega, by omega⟩
]
```

### 7.2 Integration Tests

Run exhaustive tests on:
- 38,880 configurations with 4-rectangle structure
- Random configurations with up to 10 rectangles
- Edge cases (empty, singleton, uniform)

### 7.3 Verification

```bash
lake build   # Compile all proofs
lake check   # Verify no axioms used
```

---

## 8. Appendices

### 8.1 Technology Choices

| Choice | Pros | Cons |
|--------|------|------|
| Lean 4 + mathlib | Native support for real analysis, constructive proofs | Steep learning curve |
| Sorted greedy | Simple O(n²) algorithm, constructive | Complex proof structure |
| Strengthened IH | Enables inductive proof | More complex invariant |

### 8.2 Alternative Approaches Considered

| Approach | Why Rejected |
|----------|--------------|
| `Classical.choose` | Violates constraint #1003 |
| Simple max(y1s) formula | Counterexample found |
| List-order greedy | Produces x-conflicting G_x |
| 2-SAT with SCC | More complex to implement in Lean |

### 8.3 Key Constraints

1. **No classical logic** - Must be fully constructive
2. **No axioms** - All proofs from first principles
3. **Baby lemmas** - Break down complex proofs
4. **O(n²) algorithm** - Sort + single pass

### 8.4 Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Strengthened IH too complex | 25% | High | Fall back to 2-SAT/SCC |
| geometric_impossibility hard to prove | 20% | Medium | Case analysis on interval positions |
| Performance issues | 10% | Low | Optimize data structures |

---

## 9. Implementation Checklist

### 9.1 Phase 1: Definitions
- [ ] Define AARectangle structure
- [ ] Define overlap predicates
- [ ] Define lineAligned relation
- [ ] Define cover predicates

### 9.2 Phase 2: Algorithm
- [ ] Implement xConflictDegree
- [ ] Implement sortByXConflictDegree
- [ ] Implement greedyPartition
- [ ] Implement witness computation

### 9.3 Phase 3: Baby Lemmas
- [ ] Prove yOverlap_def
- [ ] Prove xOverlap_of_not_yOverlap
- [ ] Prove geometric_impossibility
- [ ] Prove interval intersection lemmas

### 9.4 Phase 4: Main Proofs
- [ ] Prove sortedGreedy_Gy_yOverlap
- [ ] Prove sortedGreedy_Gx_xOverlap
- [ ] Prove coverage from partitions
- [ ] Assemble main theorem

### 9.5 Phase 5: Verification
- [ ] Run lake build
- [ ] Run lake check (no axioms)
- [ ] Verify test cases pass
- [ ] Document proof in proof_explanation.md
