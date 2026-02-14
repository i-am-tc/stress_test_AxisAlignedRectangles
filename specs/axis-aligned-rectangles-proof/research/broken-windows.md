# Broken Windows

## Low-Risk Issues Found

### [Main.lean:25-29] Inconsistent Hypothesis Style

**Type**: naming
**Risk**: Low
**Issue**: Uses verbose `∀ R1 R2, R1 ∈ G → R2 ∈ G → lineAligned R1 R2` instead of idiomatic `Pairwise lineAligned G`

**Current**:
```lean
theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
```

**Better**:
```lean
theorem exists_two_lines_covering (G : List AARectangle)
  (hG : Pairwise lineAligned G) :
```

**Fix**: Change to `Pairwise` style when implementing. The two forms are equivalent but `Pairwise` is the Mathlib idiom.

**Note**: The design.md uses `Pairwise lineAligned G`, so the Builder should follow this.

---

### [Main.lean:18] Missing yOverlap/xOverlap Abstractions

**Type**: complexity
**Risk**: Low
**Issue**: `lineAligned` embeds the overlap conditions directly

**Current**:
```lean
def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨ ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))
```

**Better** (per design.md):
```lean
def yOverlap (R S : AARectangle) : Prop :=
  R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2

def xOverlap (R S : AARectangle) : Prop :=
  R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2

def lineAligned (R S : AARectangle) : Prop :=
  yOverlap R S ∨ xOverlap R S
```

**Fix**: Extract to separate definitions. This enables:
1. Cleaner proof structure
2. Reusable lemmas
3. Matches design.md specification

---

### [design.md:428] Outdated Checklist Reference

**Type**: docs
**Risk**: Low
**Issue**: Phase 3 checklist mentions `geometric_impossibility` but Q12 correction renamed it to `four_rect_structure`

**Current** (design.md line 428):
```markdown
- [ ] Prove geometric_impossibility
```

**Should be**:
```markdown
- [ ] Prove four_rect_structure
```

**Fix**: Update checklist to match REQ-7 correction. The Design Critic noted this as a minor naming inconsistency.

---

## Not Flagged (Out of Scope)

The following were considered but not flagged as they require more significant changes:

1. **Structure field order**: Current `(x1, x2, y1, y2)` vs typical `(y1, y2, x1, x2)` - cosmetic, no behavior change
2. **Namespace organization**: Single file is fine for this project size
3. **Theorem naming**: `exists_two_lines_covering` is descriptive enough
