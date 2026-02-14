# Design: Axis-Aligned Rectangles Proof

## 1. Overview

### Problem Statement
Prove that if every pair of axis-aligned rectangles is "line-aligned" (shares x-range OR y-range), then there exists a horizontal line (y₀) and a vertical line (x₀) such that every rectangle is intersected by at least one of those two lines.

### Solution Summary
Use a **Helly's Theorem / Interval Intersection** approach to construct witnesses (y₀, x₀) non-inductively:
1. If all y-intervals pairwise intersect → Helly gives common y₀
2. Otherwise → Find x₀ from rectangles that lack common y-intersection

### Why This Approach Works
The `lineAligned` condition ensures a graph structure where:
- Two rectangles without y-overlap MUST have x-overlap (and vice versa)
- This creates a "covering structure" guaranteeing (y₀, x₀) exists
- Non-inductive approach avoids the "type mismatch" gaps that plagued 27+ previous iterations

## 2. Detailed Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| REQ-1 | Theorem is mathematically valid and provable | Critical |
| REQ-2 | Use Helly/interval-intersection approach (non-inductive) | Critical |
| REQ-3 | No `classical` tactic, no new axioms | High |
| REQ-4 | Produce Main.lean (proof), lean_verification.md, proof_explanation.md | High |
| REQ-5 | Guard against false positive verification | High |

## 3. Architecture Overview

```mermaid
graph TB
    subgraph "Proof Structure"
        A[Main Theorem<br/>exists_two_lines_covering] --> B[Lemma 1<br/>y_interval_intersection]
        A --> C[Lemma 2<br/>x_witness_construction]
        A --> D[Lemma 3<br/>coverage_guarantee]
    end
    
    subgraph "Core Definitions"
        E[AARectangle structure]
        F[lineAligned predicate]
    end
    
    subgraph "Key Insights"
        G[y-overlap set<br/>common intersection]
        H[x-overlap fallback<br/>for non-y-overlapping]
    end
    
    B --> G
    C --> H
    D --> G
    D --> H
    E --> F
    F --> A
```

### Proof Strategy Flow

```mermaid
flowchart TD
    Start[Input: List G with pairwise lineAligned] --> Init[Initialize G_y = {first R}]
    
    Init --> Greedy[Greedy Partition:<br/>For each S in remaining:]
    
    Greedy --> Check{S y-overlaps<br/>all in G_y?}
    
    Check -->|Yes| AddY[Add S to G_y]
    Check -->|No| AddX[Add S to G_x]
    
    AddY --> Next{More rectangles?}
    AddX --> Next
    
    Next -->|Yes| Greedy
    Next -->|No| Construct[Construct witnesses]
    
    Construct --> YWitness[y₀ = max R.y1 for R in G_y]
    Construct --> XWitness[x₀ = max R.x1 for R in G_x]
    
    YWitness --> Verify[Verify: ∀ R ∈ G,<br/>R ∈ G_y → y₀ covers R<br/>R ∈ G_x → x₀ covers R]
    XWitness --> Verify
    
    Verify --> Success[✓ Proof complete]
```

**Key Insight:** The structural lemma "all y-overlap OR all x-overlap" is FALSE. The correct approach is greedy partitioning, proven correct via 2-SAT satisfiability.

## 4. Components and Interfaces

### 4.1 Core Data Structures

```lean
structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2
```

### 4.2 Key Predicates

```lean
def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨ 
  ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))

def yOverlap (R1 R2 : AARectangle) : Prop :=
  (R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)

def xOverlap (R1 R2 : AARectangle) : Prop :=
  (R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2)
```

### 4.3 Baby Lemmas (Proof Components)

| Lemma | Purpose | Key Insight |
|-------|---------|-------------|
| `yOverlap_symm` | Symmetry of y-overlap | Direct from definition |
| `xOverlap_symm` | Symmetry of x-overlap | Direct from definition |
| `lineAligned_y_or_x` | lineAligned implies yOverlap OR xOverlap | Case analysis |
| `y_interval_common` | Pairwise y-overlap → common intersection point | Helly's theorem for 1D |
| `x_witness_from_y_gap` | No common y-intersection → find x-covering point | lineAligned guarantee |
| `coverage_split` | Each R covered by y₀ OR x₀ | Combines previous lemmas |

### 4.4 Main Theorem Structure

```lean
theorem exists_two_lines_covering (G : List AARectangle)
    (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
    ∃ (y0 x0 : ℝ),
      ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) := by
  -- Strategy:
  -- 1. Classify rectangles by y-overlap relationship to base rectangle
  -- 2. If all share y-overlap with base, use common y-intersection
  -- 3. Otherwise, use x-witness for non-y-overlapping set
  -- 4. Combine to show each rectangle covered by y₀ OR x₀
```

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
    
    class YInterval {
        +low : ℝ
        +high : ℝ
        +intersect(YInterval) : Bool
        +common_point(List~YInterval~) : Option ℝ
    }
    
    class XInterval {
        +low : ℝ
        +high : ℝ
        +intersect(XInterval) : Bool
    }
    
    AARectangle --> YInterval : .yInterval
    AARectangle --> XInterval : .xInterval
```

### Interval Representation

| Concept | Lean Representation |
|---------|---------------------|
| y-interval of R | `⟨R.y1, R.y2⟩` |
| x-interval of R | `⟨R.x1, R.x2⟩` |
| y-overlap (R,S) | `R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2` |
| x-overlap (R,S) | `R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2` |
| Common y-point | `max R.y1 S.y1 ≤ min R.y2 S.y2` |

## 6. Error Handling

### Proof Failure Modes

| Failure Mode | Cause | Recovery |
|--------------|-------|----------|
| Type mismatch | Wrong witness construction | Use Helly/interval approach |
| Unsolved goals | Missing intermediate lemmas | Create baby lemmas |
| Timeout | Proof too complex | Simplify structure |
| Classical dependency | Used `classical` tactic | Rewrite constructively |

### Verification Guards

1. **Check for `sorry`**: `grep -c "sorry" Main.lean` must return 0
2. **Build success**: `lake build` exits with 0
3. **No axioms added**: Verify no new `axiom` declarations

## 7. Testing Strategy

### Unit Testing (Baby Lemmas)

Each baby lemma should be:
1. Stated independently
2. Proved in isolation
3. Verified with `lake build`

### Integration Testing (Main Theorem)

1. Build entire proof
2. Verify no `sorry` remains
3. Confirm `lake build` succeeds

### Edge Cases

| Case | Expected Behavior |
|------|-------------------|
| Empty list G | Trivial (any y₀, x₀ works) |
| Single rectangle | Trivial (use rectangle center) |
| Two rectangles, y-overlap | y₀ from common y-intersection |
| Two rectangles, x-overlap only | x₀ from common x-intersection |
| Mixed overlap types | Split into y-set and x-set |

### Verification Commands

```bash
# 1. Check for sorries
grep -c "sorry" Main.lean

# 2. Build project
lake build

# 3. Check for axioms (should only show standard mathlib axioms)
lake build && lean --run Main.lean
```

## 8. Appendices

### A. Why Helly's Theorem Approach

**Helly's Theorem (1D):** If a family of intervals on the real line has the property that every pair of intervals intersects, then the whole family has a non-empty intersection.

**Application to our problem:**
- If all rectangles have pairwise y-overlap, their y-intervals all intersect
- Helly guarantees a common point y₀ in all y-intervals
- This y₀ covers all rectangles via y-range

### B. Why Induction Failed

The induction approach created a structural gap:
- When `lineAligned R S` gives y-overlap information
- But you need to prove x-coverage for some rectangle U
- The information "flows" the wrong direction

The Helly/interval approach avoids this by:
- Working with set properties, not element-by-element construction
- Using the global structure of overlaps
- Constructing witnesses from interval bounds, not from lineAligned cases

### C. Key Mathlib Lemmas to Use

```lean
-- For interval intersection
Real.sup_le_iff
Real.le_inf_iff
Finset.sup'_le_iff
Finset.le_inf'

-- For existence proofs
Exists.intro
```

### D. Alternative Approaches (Rejected)

| Approach | Why Rejected |
|----------|--------------|
| Induction on List | Type mismatch between overlap type and coverage type |
| 4-corner witness | Cannot handle mixed overlap patterns |
| Classical choice | Performance issues, non-constructive |
| Direct calculation | Too complex without lemma decomposition |

### E. File Structure

```
axis_aligned_rect_iter3/
├── Main.lean              # Main proof (target)
├── lakefile.lean          # Lake configuration
├── lean-toolchain         # Lean version
├── reference/             # Reference materials
├── specs/
│   └── prove-axis-aligned-rectangles/
│       ├── rough-idea.md
│       ├── questions.md
│       ├── requirements.md
│       └── design.md      # This file
├── lean_verification.md   # Verification report (to create)
└── proof_explanation.md   # Mathematical explanation (to create)
```
