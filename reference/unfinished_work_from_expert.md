import Mathlib
open Mathlib

structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2

namespace AARectangle

/-- 
Two rectangles are "line-aligned" if they share a common x-range or y-range.
-/
def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨ ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))

/-- 
Fixed Theorem: If every pair of rectangles is line-aligned, there exists 
a horizontal line (y0) and a vertical line (x0) such that EVERY rectangle 
is intersected by AT LEAST one of those two lines.
-/
theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
  ∃ (y0 x0 : ℝ),
    ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) :=
  sorry

end AARectangle
