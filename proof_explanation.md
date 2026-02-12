# Axis-Aligned Rectangle Theorem: Proof Explanation

## Theorem Statement

Given a finite list of axis-aligned rectangles where every pair of rectangles is "line-aligned" (shares either an x-range OR a y-range), there exists a horizontal line y₀ and a vertical line x₀ such that every rectangle is intersected by at least one of those lines.

## Definitions

- **AARectangle**: A rectangle with edges parallel to the coordinate axes, defined by:
  - x₁, x₂: left and right boundaries (x₁ ≤ x₂)
  - y₁, y₂: bottom and top boundaries (y₁ ≤ y₂)

- **lineAligned(R₁, R₂)**: Two rectangles are line-aligned if their y-ranges overlap OR their x-ranges overlap:
  - y-range overlap: R₁.y₁ ≤ R₂.y₂ AND R₂.y₁ ≤ R₁.y₂
  - x-range overlap: R₁.x₁ ≤ R₂.x₂ AND R₂.x₁ ≤ R₁.x₂

## Proof Strategy

The proof uses a case analysis based on whether all rectangles share a common y-intersection.

### Case 1: Common Y-Intersection Exists

If there exists a y₀ that lies within every rectangle's y-range, we simply choose this y₀ and any x₀ (e.g., x₀ = 0). Every rectangle is intersected by the horizontal line y = y₀.

### Case 2: No Common Y-Intersection

When no common y-intersection exists, we use the following approach:

1. **Find Extremal Rectangles**:
   - R₁: Rectangle with maximum y₂ (top boundary)
   - R₂: Rectangle with minimum y₁ (bottom boundary)

2. **Establish Disjointness**:
   - Since no common y-intersection exists and R₁ has max top, R₂ has min bottom, we have R₁.y₂ < R₂.y₁
   - This means R₁ is entirely below R₂ (no y-overlap)

3. **Find Common X-Range**:
   - Since R₁ and R₂ are line-aligned but don't share y-range, they MUST share x-range
   - Let x₀ be any point in this shared x-range (e.g., min(R₁.x₂, R₂.x₂))

4. **Choose y₀**:
   - Let y₀ = (R₁.y₂ + R₂.y₁) / 2 (a point between the disjoint y-ranges)

5. **Every Other Rectangle Is Covered**:
   - For any rectangle R:
     - If R intersects y₀: covered by horizontal line
     - If R is below y₀: Since R is line-aligned with both R₁ (max top) and R₂ (min bottom), R must share x-range with R₁, and thus with the chosen x₀
     - If R is above y₀: Similarly, R must share x-range with R₂, and thus with the chosen x₀

## Key Lemmas

1. **`common_y_covers`**: If all rectangles share a y-intersection, the horizontal line through it covers all rectangles.

2. **`disjoint_y_implies_common_x`**: If two line-aligned rectangles have disjoint y-ranges, they must have overlapping x-ranges.

3. **`below_R2_implies_x_aligned_R1`**: A rectangle below R₂ (with y-range disjoint from R₂) that is line-aligned with R₁ must share x-range with R₁.

4. **`above_R1_implies_x_aligned_R2`**: A rectangle above R₁ (with y-range disjoint from R₁) that is line-aligned with R₂ must share x-range with R₂.

## Why This Works

The key insight is that when y-ranges are disjoint, line-alignment forces x-alignment. By choosing R₁ and R₂ at the extremes of the y-range distribution, every other rectangle is either:
- Between them (impossible, since R₁ and R₂ are already disjoint)
- Below R₂ (shares x-range with R₁)
- Above R₁ (shares x-range with R₂)

Since R₁ and R₂ share an x-range, all rectangles ultimately share this x-range through transitivity.
