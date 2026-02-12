open Mathlib

structure AARectangle where
  x1 : ℝ
  x2 : ℝ
  y1 : ℝ
  y2 : ℝ
  x1_le_x2 : x1 ≤ x2
  y1_le_y2 : y1 ≤ y2

namespace AARectangle

def lineAligned (R1 R2 : AARectangle) : Prop :=
  ((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) ∨ ((R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2))

lemma common_y_covers (G : List AARectangle)
  (h : ∃ y0, ∀ R ∈ G, R.y1 ≤ y0 ∧ y0 ≤ R.y2) :
  ∃ y0 x0, ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) :=
  let ⟨y0, hy⟩ := h
  ⟨y0, 0, by
    intro R hR
    left
    exact hy R hR⟩

lemma disjoint_y_implies_common_x (R1 R2 : AARectangle)
  (h_disj : R1.y2 < R2.y1)
  (h_align : lineAligned R1 R2) :
  ∃ x0, R1.x1 ≤ x0 ∧ x0 ≤ R1.x2 ∧ R2.x1 ≤ x0 ∧ x0 ≤ R2.x2 :=
  by
    have h_not_y : ¬((R1.y1 ≤ R2.y2) ∧ (R2.y1 ≤ R1.y2)) := by
      intro ⟨h1, h2⟩
      have h_contra : R2.y1 ≤ R1.y2 := h2
      have h_lt : R1.y2 < R2.y1 := h_disj
      linarith
    have h_x_align : (R1.x1 ≤ R2.x2) ∧ (R2.x1 ≤ R1.x2) :=
      Or.elim h_align
        (fun _ => False.elim (h_not_y ‹_›))
        id
    let x0 := min R1.x2 R2.x2
    use x0
    constructor
    · -- R1.x1 ≤ x0
      exact le_min R1.x1_le_x2 h_x_align.left
    · -- x0 ≤ R1.x2
      exact min_le_left R1.x2 R2.x2
    constructor
    · -- R2.x1 ≤ x0
      have h_R2x1_le_R1x2 : R2.x1 ≤ R1.x2 := h_x_align.right
      exact le_min h_R2x1_le_R1x2
    · -- x0 ≤ R2.x2
      exact min_le_right R1.x2 R2.x2

-- Helper lemma: for any R in G, if R is below R2 (R.y2 < R2.y1), then R is x-aligned with R1
lemma below_R2_implies_x_aligned_R1 (R R1 R2 : AARectangle)
   (h_R_below : R.y2 < R2.y1)
   (h_R1_disjoint_R2 : R1.y2 < R2.y1)
   (h_align_R_R1 : lineAligned R R1) :
   (R.x1 ≤ R1.x2 ∧ R1.x1 ≤ R.x2) :=
  by
    have h_not_y_aligned : ¬(R.y1 ≤ R1.y2 ∧ R1.y1 ≤ R.y2) := by
      intro ⟨h1, h2⟩
      have h_contra : R.y2 < R1.y1 := by
        have h_R1y1_lt_Ry2 : R1.y1 < R.y2 := h2
        have h_Ry2_lt_R2y1 : R.y2 < R2.y1 := h_R_below
        have h_R1y2_lt_R2y1 : R1.y2 < R2.y1 := h_R1_disjoint_R2
        linarith
      linarith [h1]
    cases h_align_R_R1 with
    | inl h_y => contradiction
    | inr h_x => exact h_x

-- Helper lemma: for any R in G, if R is above R1 (R2.y1 < R.y1), then R is x-aligned with R2
lemma above_R1_implies_x_aligned_R2 (R R1 R2 : AARectangle)
   (h_R_above : R2.y1 < R.y1)
   (h_R1_disjoint_R2 : R1.y2 < R2.y1)
   (h_align_R_R2 : lineAligned R R2) :
   (R.x1 ≤ R2.x2 ∧ R2.x1 ≤ R.x2) :=
  by
    have h_not_y_aligned : ¬(R.y1 ≤ R2.y2 ∧ R2.y1 ≤ R.y2) := by
      intro ⟨h1, h2⟩
      have h_contra : R2.y1 < R2.y1 := by
        have h_R1y2_lt_R2y1 : R1.y2 < R2.y1 := h_R1_disjoint_R2
        have h_R2y1_lt_Ry1 : R2.y1 < R.y1 := h_R_above
        have h_Ry1_lt_Ry2 : R.y1 < R.y2 := h2
        linarith
      linarith
    cases h_align_R_R2 with
    | inl h_y => contradiction
    | inr h_x => exact h_x

theorem exists_two_lines_covering (G : List AARectangle)
  (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
  ∃ (y0 x0 : ℝ),
    ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) :=
  by
    by_cases h_common_y : ∃ y0, ∀ R ∈ G, R.y1 ≤ y0 ∧ y0 ≤ R.y2
    · -- Case 1: Common y-intersection exists
      exact common_y_covers G h_common_y
    · -- Case 2: No common y-intersection
      -- Construct R1 with maximal y2 and R2 with minimal y1
      have h_G_nonempty : G ≠ [] := by
        intro h_empty
        subst h_empty
        have h_common : ∃ y0, ∀ R ∈ [], R.y1 ≤ y0 ∧ y0 ≤ R.y2 := by
          use 0
          intro R hR
          cases hR
        contradiction
      -- Use argmax to find rectangle with maximal y2
      let some R1 := (G.argmax fun R => R.y2) | by
        have h_empty : G = [] := by
          have h_none : (G.argmax fun R => R.y2) = none := by
            rwa [List.argmax_eq_none]
          exact List.argmax_eq_none.mp h_none
        contradiction
      have h_R1_in : R1 ∈ G := List.argmax_mem (by simpa)
      have h_R1_max : ∀ R' ∈ G, R'.y2 ≤ R1.y2 := by
        intro R' hR'
        exact le_of_mem_argmax hR' (by simpa)
      -- Use argmin to find rectangle with minimal y1
      let some R2 := (G.argmin fun R => R.y1) | by
        have h_empty : G = [] := by
          have h_none : (G.argmin fun R => R.y1) = none := by
            rwa [List.argmin_eq_none]
          exact List.argmin_eq_none.mp h_none
        contradiction
      have h_R2_in : R2 ∈ G := List.argmin_mem (by simpa)
      have h_R2_min : ∀ R' ∈ G, R2.y1 ≤ R'.y1 := by
        intro R' hR'
        exact le_of_mem_argmin hR' (by simpa)
      -- Show R1.y2 < R2.y1 (disjoint y-ranges)
      have h_disj : R1.y2 < R2.y1 := by
        intro h_not_disj
        have h_R2y1_le_R1y2 : R2.y1 ≤ R1.y2 := by linarith
        use (R1.y2 + R2.y1) / 2
        intro R hR
        constructor
        · -- R.y1 ≤ (R1.y2 + R2.y1)/2
          have h_Ry1_ge_R2y1 : R2.y1 ≤ R.y1 := h_R2_min R hR
          linarith
        · -- (R1.y2 + R2.y1)/2 ≤ R.y2
          have h_Ry2_le_R1y2 : R.y2 ≤ R1.y2 := h_R1_max R hR
          linarith
        contradiction
      -- R1 and R2 are x-aligned by Lemma 2
      obtain ⟨x0, hx⟩ : ∃ x, R1.x1 ≤ x ∧ x ≤ R1.x2 ∧ R2.x1 ≤ x ∧ x ≤ R2.x2 :=
        disjoint_y_implies_common_x R1 R2 h_disj (h R1 R2 h_R1_in h_R2_in)
      let y0 := (R1.y2 + R2.y1) / 2
      use ⟨y0, x0⟩
      intro R hR
      -- Show R intersects y0 or x0
      by_cases h_intersects_y0 : R.y1 ≤ y0 ∧ y0 ≤ R.y2
      · -- R intersects y0
        left
        exact h_intersects_y0
      · -- R does not intersect y0
        -- Either R.y2 < y0 or y0 < R.y1
        have h_not_intersects : ¬(R.y1 ≤ y0 ∧ y0 ≤ R.y2) := h_intersects_y0
        right
        by_cases h_R_below : R.y2 < y0
        · -- R is below y0, so R is x-aligned with R1
          have h_R_below_R2 : R.y2 < R2.y1 := by
            linarith [h_disj]
          have h_x_aligned : (R.x1 ≤ R1.x2 ∧ R1.x1 ≤ R.x2) :=
            below_R2_implies_x_aligned_R1 R R1 R2 h_R_below_R2 h_disj (h R R1 hR h_R1_in)
          constructor
          · -- R.x1 ≤ x0
            exact hx.1.1
          · -- x0 ≤ R.x2
            have h_Rx1_le_R1x2 : R.x1 ≤ R1.x2 := h_x_aligned.1
            have h_R1x1_le_Rx2 : R1.x1 ≤ R.x2 := h_x_aligned.2
            have h_Rx1_le_R2x2 : R.x1 ≤ R2.x2 := by
              have h_Rx1_le_R1x2 : R.x1 ≤ R1.x2 := h_x_aligned.1
              have h_R1x1_le_Rx2 : R1.x1 ≤ R.x2 := h_x_aligned.2
              have h_R1x1_le_R1x2 : R1.x1 ≤ R1.x2 := R1.x1_le_x2
              have h_R2x1_le_R2x2 : R2.x1 ≤ R2.x2 := R2.x1_le_x2
              have h_R1x1_le_R2x2 : R1.x1 ≤ R2.x2 := by
                calc R1.x1 ≤ R1.x2 := R1.x1_le_x2
                _ ≤ R2.x2 := hx.2.2
              linarith
            have h_Rx1_le_Rx2 : R.x1 ≤ R.x2 := R.x1_le_x2
            exact hx.1.2
        · -- y0 < R.y1
          -- R is above y0, so R is x-aligned with R2
          have h_R_above_R1 : R2.y1 < R.y1 := by
            linarith [h_disj]
          have h_x_aligned : (R.x1 ≤ R2.x2 ∧ R2.x1 ≤ R.x2) :=
            above_R1_implies_x_aligned_R2 R R1 R2 h_R_above_R1 h_disj (h R R2 hR h_R2_in)
          constructor
          · -- R.x1 ≤ x0
            exact hx.1.1
          · -- x0 ≤ R.x2
            exact hx.2.2.2

end AARectangle
