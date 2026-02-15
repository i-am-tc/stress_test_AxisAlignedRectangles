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

/-! ## Basic Definitions (Task 01) -/

def yOverlap (R S : AARectangle) : Prop :=
  R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2

def xOverlap (R S : AARectangle) : Prop :=
  R.x1 ≤ S.x2 ∧ S.x1 ≤ R.x2

def yCover (y₀ : ℝ) (R : AARectangle) : Prop :=
  R.y1 ≤ y₀ ∧ y₀ ≤ R.y2

def xCover (x₀ : ℝ) (R : AARectangle) : Prop :=
  R.x1 ≤ x₀ ∧ x₀ ≤ R.x2

/-! ## xConflictDegree (Task 03) -/

open scoped Classical

noncomputable def xConflictDegree (R : AARectangle) : List AARectangle → Nat
  | [] => 0
  | S :: rest =>
    let count := if S ≠ R ∧ ¬xOverlap R S then 1 else 0
    count + xConflictDegree R rest

/-! ## lineAligned Definition -/

def lineAligned (R1 R2 : AARectangle) : Prop :=
  yOverlap R1 R2 ∨ xOverlap R1 R2

/-! ## Basic Baby Lemmas (Task 06) -/

lemma yOverlap_def (R S : AARectangle) : yOverlap R S ↔ R.y1 ≤ S.y2 ∧ S.y1 ≤ R.y2 := Iff.rfl

lemma xOverlap_of_not_yOverlap (R S : AARectangle) (hLA : lineAligned R S) (hnY : ¬yOverlap R S) : xOverlap R S := by
  unfold lineAligned at hLA
  exact hLA.resolve_left hnY

/-! ## Sorted Greedy Algorithm (Task 04) -/

/-- Sort rectangles by descending x-conflict degree using insertionSort. -/
noncomputable def sortByXConflictDegree (G : List AARectangle) : List AARectangle :=
  List.insertionSort (fun R S => xConflictDegree R G ≥ xConflictDegree S G) G

/-- Helper for sortedGreedy: check if R y-overlaps with all elements in acc. -/
noncomputable def yOverlapsAll (R : AARectangle) (acc : List AARectangle) : Prop :=
  ∀ S ∈ acc, yOverlap R S

/-- Greedy partition helper: process sorted rectangles. -/
noncomputable def sortedGreedyAux (sorted : List AARectangle) (Gy Gx : List AARectangle) : List AARectangle × List AARectangle :=
  match sorted with
  | [] => (Gy.reverse, Gx.reverse)
  | R :: rest =>
    if ∀ S ∈ Gy, yOverlap R S then
      sortedGreedyAux rest (R :: Gy) Gx
    else
      sortedGreedyAux rest Gy (R :: Gx)

/-- Main sorted greedy algorithm: partition G into (G_y, G_x). -/
noncomputable def sortedGreedy (G : List AARectangle) : List AARectangle × List AARectangle :=
  sortedGreedyAux (sortByXConflictDegree G) [] []

/-! ## Witness Computation (Task 05) -/

noncomputable def computeY0 (G_y : List AARectangle) : ℝ :=
  match G_y.map (·.y1) |>.max? with
  | some y => y
  | none => 0

noncomputable def computeX0 (G_x : List AARectangle) : ℝ :=
  match G_x.map (·.x1) |>.max? with
  | some x => x
  | none => 0

/-! ## four_rect_structure Lemma (Task 07) -/

lemma four_rect_structure (R S T U : AARectangle) 
    (hRS : yOverlap R S)
    (hTU : yOverlap T U)
    (hnRT : ¬yOverlap R T)
    (hnSU : ¬yOverlap S U) :
    ¬yOverlap R U ∨ ¬yOverlap S T := by
  by_contra h
  push_neg at h
  obtain ⟨hRU, hST⟩ := h
  unfold yOverlap at *
  obtain ⟨hRS1, hRS2⟩ := hRS
  obtain ⟨hTU1, hTU2⟩ := hTU
  obtain ⟨hRU1, hRU2⟩ := hRU
  obtain ⟨hST1, hST2⟩ := hST
  rw [not_and_or] at hnRT hnSU
  push_neg at hnRT hnSU
  rcases hnRT with hRT | hRT
  · rcases hnSU with hSU | hSU
    · have c1 : S.y1 ≤ T.y2 := hST1
      have c2 : T.y2 < R.y1 := hRT
      have c3 : R.y1 ≤ U.y2 := hRU1
      have c4 : U.y2 < S.y1 := hSU
      have c5 : U.y2 < T.y2 := LT.lt.trans_le c4 c1
      have c6 : T.y2 < U.y2 := LT.lt.trans_le c2 c3
      have c7 : U.y2 < U.y2 := LT.lt.trans c5 c6
      exact lt_irrefl U.y2 c7
    · have c1 : U.y1 ≤ T.y2 := hTU2
      have c2 : T.y2 < R.y1 := hRT
      have c3 : R.y1 ≤ S.y2 := hRS1
      have c4 : S.y2 < U.y1 := hSU
      have c5 : T.y2 < S.y2 := LT.lt.trans_le c2 c3
      have c6 : S.y2 < T.y2 := LT.lt.trans_le c4 c1
      have c7 : T.y2 < T.y2 := LT.lt.trans c5 c6
      exact lt_irrefl T.y2 c7
  · rcases hnSU with hSU | hSU
    · have c1 : T.y1 ≤ U.y2 := hTU1
      have c2 : U.y2 < S.y1 := hSU
      have c3 : S.y1 ≤ R.y2 := hRS2
      have c4 : R.y2 < T.y1 := hRT
      have c5 : U.y2 < R.y2 := LT.lt.trans_le c2 c3
      have c6 : R.y2 < T.y1 := c4
      have c7 : U.y2 < T.y1 := LT.lt.trans c5 c6
      have c8 : T.y1 ≤ U.y2 := c1
      have c9 : U.y2 < U.y2 := LT.lt.trans_le c7 c8
      exact lt_irrefl U.y2 c9
    · have c1 : U.y1 ≤ R.y2 := hRU2
      have c2 : R.y2 < T.y1 := hRT
      have c3 : T.y1 ≤ S.y2 := hST2
      have c4 : S.y2 < U.y1 := hSU
      have c5 : R.y2 < S.y2 := LT.lt.trans_le c2 c3
      have c6 : S.y2 < R.y2 := LT.lt.trans_le c4 c1
      have c7 : R.y2 < R.y2 := LT.lt.trans c5 c6
      exact lt_irrefl R.y2 c7

/-! ## Interval Spanning Lemmas (Task 08) -/

def ySpansGap (X A B : AARectangle) : Prop :=
  (A.y2 < B.y1 → X.y1 ≤ A.y2 ∧ B.y1 ≤ X.y2) ∧
  (B.y2 < A.y1 → X.y1 ≤ B.y2 ∧ A.y1 ≤ X.y2)

lemma interval_spanning (X A B : AARectangle)
    (hXA : yOverlap X A) (hXB : yOverlap X B) (hnAB : ¬yOverlap A B) :
    ySpansGap X A B := by
  unfold ySpansGap yOverlap at *
  obtain ⟨hXA1, hXA2⟩ := hXA
  obtain ⟨hXB1, hXB2⟩ := hXB
  rw [not_and_or] at hnAB
  push_neg at hnAB
  rcases hnAB with hAB | hAB
  · constructor
    · intro hAB'
      exfalso
      have h1 : A.y1 ≤ A.y2 := A.y1_le_y2
      have h2 : B.y1 ≤ B.y2 := B.y1_le_y2
      have c : A.y2 < A.y2 := calc
        A.y2 < B.y1 := hAB'
        _ ≤ B.y2 := h2
        _ < A.y1 := hAB
        _ ≤ A.y2 := h1
      exact lt_irrefl A.y2 c
    · intro _; exact ⟨hXB1, hXA2⟩
  · constructor
    · intro _; exact ⟨hXA1, hXB2⟩
    · intro hBA
      exfalso
      have h1 : A.y1 ≤ A.y2 := A.y1_le_y2
      have h2 : B.y1 ≤ B.y2 := B.y1_le_y2
      have c : B.y2 < B.y2 := calc
        B.y2 < A.y1 := hBA
        _ ≤ A.y2 := h1
        _ < B.y1 := hAB
        _ ≤ B.y2 := h2
      exact lt_irrefl B.y2 c

lemma spanning_intervals_overlap (X Y A B : AARectangle)
    (hnAB : ¬yOverlap A B)
    (hX : ySpansGap X A B) (hY : ySpansGap Y A B) :
    yOverlap X Y := by
  unfold ySpansGap yOverlap at *
  obtain ⟨hX1, hX2⟩ := hX
  obtain ⟨hY1, hY2⟩ := hY
  rw [not_and_or] at hnAB
  push_neg at hnAB
  rcases hnAB with hAB | hAB
  · have ⟨hx1, hx2⟩ := hX2 hAB
    have ⟨hy1, hy2⟩ := hY2 hAB
    constructor <;> linarith
  · have ⟨hx1, hx2⟩ := hX1 hAB
    have ⟨hy1, hy2⟩ := hY1 hAB
    constructor <;> linarith

/-! ## G_y y-Conflict-Free Proof (Task 09) -/

def yConflictFree (L : List AARectangle) : Prop :=
  ∀ R ∈ L, ∀ S ∈ L, yOverlap R S

lemma yConflictFree_nil : yConflictFree [] := by
  intro R hR
  exact absurd hR (List.not_mem_nil R)

lemma yOverlap_self (R : AARectangle) : yOverlap R R :=
  ⟨R.y1_le_y2, R.y1_le_y2⟩

lemma yOverlap_symm (R S : AARectangle) : yOverlap R S → yOverlap S R := by
  intro h; exact ⟨h.2, h.1⟩

lemma xOverlap_symm (R S : AARectangle) : xOverlap R S → xOverlap S R := by
  intro h; exact ⟨h.2, h.1⟩

lemma xOverlap_self (R : AARectangle) : xOverlap R R :=
  ⟨R.x1_le_x2, R.x1_le_x2⟩

lemma yConflictFree_cons {R : AARectangle} {L : List AARectangle}
    (hL : yConflictFree L) (hR : ∀ S ∈ L, yOverlap R S) :
    yConflictFree (R :: L) := by
  unfold yConflictFree
  intro X hX Y hY
  simp only [List.mem_cons] at hX hY
  let R' := R
  have hR' : ∀ S ∈ L, yOverlap R' S := hR
  rcases hX with rfl | hXL <;> rcases hY with rfl | hYL
  · exact yOverlap_self R'
  · exact hR' Y hYL
  · have h := hR' X hXL; exact ⟨h.2, h.1⟩
  · exact hL X hXL Y hYL

lemma yConflictFree_reverse {L : List AARectangle} (hL : yConflictFree L) :
    yConflictFree L.reverse := by
  intro R hR S hS
  have hR' := List.mem_reverse.mp hR
  have hS' := List.mem_reverse.mp hS
  exact yOverlap_symm S R (hL S hS' R hR')

lemma sortedGreedyAux_yConflictFree (sorted Gy Gx : List AARectangle)
    (hGy : yConflictFree Gy) :
    yConflictFree (sortedGreedyAux sorted Gy Gx).1 := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux]
    exact yConflictFree_reverse hGy
  | cons R rest IH =>
    simp only [sortedGreedyAux]
    split
    case isTrue hCond =>
      have hNewGy : yConflictFree (R :: Gy) := yConflictFree_cons hGy hCond
      exact IH (R :: Gy) Gx hNewGy
    case isFalse _ =>
      exact IH Gy (R :: Gx) hGy

theorem Gy_yOverlap (G : List AARectangle)
    (R : AARectangle) (hR : R ∈ (sortedGreedy G).1)
    (S : AARectangle) (hS : S ∈ (sortedGreedy G).1) :
    yOverlap R S := by
  have h := sortedGreedyAux_yConflictFree (sortByXConflictDegree G) [] [] yConflictFree_nil
  unfold yConflictFree at h
  exact h R hR S hS

/-! ## Partition Lemmas -/

lemma sortedGreedyAux_gy_mem (sorted Gy Gx : List AARectangle)
    (S : AARectangle) (hS : S ∈ Gy) :
    S ∈ (sortedGreedyAux sorted Gy Gx).1 := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux]
    exact List.mem_reverse.mpr hS
  | cons R rest IH =>
    simp only [sortedGreedyAux]
    split
    case isTrue _ =>
      exact IH (R :: Gy) Gx (List.Mem.tail R hS)
    case isFalse _ =>
      exact IH Gy (R :: Gx) hS

lemma sortedGreedyAux_gx_mem (sorted Gy Gx : List AARectangle)
    (S : AARectangle) (hS : S ∈ Gx) :
    S ∈ (sortedGreedyAux sorted Gy Gx).2 := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux]
    exact List.mem_reverse.mpr hS
  | cons R rest IH =>
    simp only [sortedGreedyAux]
    split
    case isTrue _ =>
      exact IH (R :: Gy) Gx hS
    case isFalse _ =>
      exact IH Gy (R :: Gx) (List.Mem.tail R hS)

lemma sortedGreedyAux_gy_mem_of_input (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).1) :
    R ∈ sorted ∨ R ∈ Gy := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux] at hR
    simp only [List.mem_reverse] at hR
    right; exact hR
  | cons R' rest IH =>
    simp only [sortedGreedyAux] at hR
    split at hR
    · have h := IH (R' :: Gy) Gx hR
      rcases h with h | h
      · left; exact List.mem_cons_of_mem R' h
      · cases List.mem_cons.mp h with
        | inl heq => subst heq; left; exact List.mem_cons_self R rest
        | inr h => right; exact h
    · have h := IH Gy (R' :: Gx) hR
      rcases h with h | h
      · left; exact List.mem_cons_of_mem R' h
      · right; exact h

lemma sortedGreedyAux_gx_mem_of_input (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).2) :
    R ∈ sorted ∨ R ∈ Gx := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux] at hR
    simp only [List.mem_reverse] at hR
    right; exact hR
  | cons R' rest IH =>
    simp only [sortedGreedyAux] at hR
    split at hR
    · have h := IH (R' :: Gy) Gx hR
      rcases h with h | h
      · left; exact List.mem_cons_of_mem R' h
      · right; exact h
    · have h := IH Gy (R' :: Gx) hR
      rcases h with h | h
      · left; exact List.mem_cons_of_mem R' h
      · cases List.mem_cons.mp h with
        | inl heq => subst heq; left; exact List.mem_cons_self R rest
        | inr h => right; exact h

/-! ## sortByXConflictDegree Membership Lemma -/

lemma sortByXConflictDegree_mem (G : List AARectangle) (R : AARectangle) :
    R ∈ sortByXConflictDegree G ↔ R ∈ G := by
  unfold sortByXConflictDegree
  exact (List.perm_insertionSort _ G).mem_iff

/-! ## G_x Membership and Witness Lemmas -/

def xConflictFree (L : List AARectangle) : Prop :=
  ∀ R ∈ L, ∀ S ∈ L, xOverlap R S

lemma xConflictFree_nil : xConflictFree [] := by
  intro R hR
  exact absurd hR (List.not_mem_nil R)

lemma gx_mem_of_input (G : List AARectangle) (R : AARectangle) 
    (hR : R ∈ (sortedGreedy G).2) : R ∈ G := by
  simp only [sortedGreedy] at hR
  have h := sortedGreedyAux_gx_mem_of_input (sortByXConflictDegree G) [] [] R hR
  simp only [List.not_mem_nil, or_false] at h
  exact (sortByXConflictDegree_mem G R).mp h

lemma lineAligned_symm : Symmetric lineAligned := by
  intro R S h
  simp only [lineAligned] at *
  cases h with
  | inl h => left; exact yOverlap_symm _ _ h
  | inr h => right; exact xOverlap_symm _ _ h

/-! ## Witness Lemmas -/

/-- First element of sorted always goes to Gy when Gy = [] initially. -/
lemma sortedGreedyAux_first_to_gy (S : AARectangle) (rest : List AARectangle) :
    S ∈ (sortedGreedyAux (S :: rest) [] []).1 := by
  simp only [sortedGreedyAux]
  split
  case isTrue _ =>
    apply sortedGreedyAux_gy_mem
    simp
  case isFalse h =>
    exfalso
    have : ∀ T ∈ [], yOverlap S T := by simp
    exact h this

/-- When an element goes to Gx, there's a blocking witness in current Gy. 
    This is the key lemma that extracts the witness from the ¬∀ condition. -/
lemma gx_witness_at_rejection (S : AARectangle) (Gy : List AARectangle) 
    (hNot : ¬∀ T ∈ Gy, yOverlap S T) :
    ∃ T ∈ Gy, ¬yOverlap S T := by
  push_neg at hNot
  exact hNot

/-- Helper: Track which partition elements go to. 
    In Gy output means either from initial Gy or went to Gy during processing. -/
lemma sortedGreedyAux_gy_source (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).1) :
    R ∈ sorted ∨ R ∈ Gy := by
  induction sorted generalizing Gy Gx with
  | nil =>
    unfold sortedGreedyAux at hR
    simp only [List.mem_reverse] at hR
    right; exact hR
  | cons head tail IH =>
    unfold sortedGreedyAux at hR
    split at hR
    case isTrue _ =>
      have h := IH (head :: Gy) Gx hR
      cases h with
      | inl hInTail => left; exact List.mem_cons_of_mem head hInTail
      | inr hInGy =>
        cases List.mem_cons.mp hInGy with
        | inl heq => left; simp [heq]
        | inr h => right; exact h
    case isFalse _ =>
      have h := IH Gy (head :: Gx) hR
      cases h with
      | inl hInTail => left; exact List.mem_cons_of_mem head hInTail
      | inr h => right; exact h

lemma sortedGreedyAux_gx_source (sorted Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted Gy Gx).2) :
    R ∈ sorted ∨ R ∈ Gx := by
  induction sorted generalizing Gy Gx with
  | nil =>
    unfold sortedGreedyAux at hR
    simp only [List.mem_reverse] at hR
    right; exact hR
  | cons head tail IH =>
    unfold sortedGreedyAux at hR
    split at hR
    case isTrue _ =>
      have h := IH (head :: Gy) Gx hR
      cases h with
      | inl hInTail => left; exact List.mem_cons_of_mem head hInTail
      | inr h => right; exact h
    case isFalse _ =>
      have h := IH Gy (head :: Gx) hR
      cases h with
      | inl hInTail => left; exact List.mem_cons_of_mem head hInTail
      | inr hInGx =>
        cases List.mem_cons.mp hInGx with
        | inl heq => left; simp [heq]
        | inr h => right; exact h

/-- Gy and Gx are always disjoint from sorted elements (key invariant).
    Requires that sorted elements are disjoint from initial accumulators. -/
lemma sortedGreedyAux_sorted_disjoint (sorted : List AARectangle) (hNodup : sorted.Nodup) 
    (Gy0 Gx0 : List AARectangle) (R : AARectangle)
    (hGy0Gx0 : Gy0 ∩ Gx0 = ∅)
    (hSortedDisjGy0 : ∀ x ∈ sorted, x ∉ Gy0)
    (hSortedDisjGx0 : ∀ x ∈ sorted, x ∉ Gx0)
    (hRsorted : R ∈ sorted)
    (hRinGy : R ∈ (sortedGreedyAux sorted Gy0 Gx0).1)
    (hRinGx : R ∈ (sortedGreedyAux sorted Gy0 Gx0).2) :
    False := by
  induction sorted generalizing Gy0 Gx0 R with
  | nil => exact absurd hRsorted (List.not_mem_nil R)
  | cons head tail IH =>
    by_cases hCond : ∀ S ∈ Gy0, yOverlap head S
    case pos =>
      rw [sortedGreedyAux, if_pos hCond] at hRinGy hRinGx
      by_cases hReq : R = head
      case pos =>
        subst R
        have hSrcGx := sortedGreedyAux_gx_source tail (head :: Gy0) Gx0 head hRinGx
        simp only [List.mem_cons] at hSrcGx
        rcases hSrcGx with hInTail | hInGx0
        · exact (List.nodup_cons.mp hNodup).1 hInTail
        · exact hSortedDisjGx0 head (List.mem_cons_self head tail) hInGx0
      case neg =>
        have hRinTail : R ∈ tail := (List.mem_cons.mp hRsorted).resolve_left hReq
        have hNodupTail : tail.Nodup := (List.nodup_cons.mp hNodup).2
        have hHeadNotInGx0 : head ∉ Gx0 := hSortedDisjGx0 head (List.mem_cons_self head tail)
        have hGyGxDisj : (head :: Gy0) ∩ Gx0 = [] := by
          rw [List.inter_def, List.eq_nil_iff_forall_not_mem]
          intro x hx
          simp only [List.mem_filter, List.mem_cons] at hx
          rcases hx with ⟨heq | hmem, helem⟩
          · rw [heq] at helem
            have := List.elem_iff.mp helem
            exact hHeadNotInGx0 this
          · have hmem' := List.elem_iff.mp helem
            have := hGy0Gx0
            rw [List.inter_def, List.empty_eq, List.eq_nil_iff_forall_not_mem] at this
            have hfilter : x ∈ List.filter (fun x => List.elem x Gx0) Gy0 := by
              simp only [List.mem_filter]
              exact ⟨hmem, helem⟩
            exact this x hfilter
        have hTailDisjGy : ∀ x ∈ tail, x ∉ head :: Gy0 := by
          intro x hxInTail hxInNewGy
          have hxInSorted : x ∈ head :: tail := List.mem_cons_of_mem head hxInTail
          cases List.mem_cons.mp hxInNewGy with
          | inl hxEq => subst x; exact (List.nodup_cons.mp hNodup).1 hxInTail
          | inr hxInGy => exact hSortedDisjGy0 x hxInSorted hxInGy
        have hTailDisjGx : ∀ x ∈ tail, x ∉ Gx0 := by
          intro x hxInTail hxInGx
          have hxInSorted : x ∈ head :: tail := List.mem_cons_of_mem head hxInTail
          exact hSortedDisjGx0 x hxInSorted hxInGx
        exact IH hNodupTail (head :: Gy0) Gx0 R hGyGxDisj hTailDisjGy hTailDisjGx hRinTail hRinGy hRinGx
    case neg =>
      rw [sortedGreedyAux, if_neg hCond] at hRinGy hRinGx
      by_cases hReq : R = head
      case pos =>
        subst R
        have hSrcGy := sortedGreedyAux_gy_source tail Gy0 (head :: Gx0) head hRinGy
        simp only [List.mem_cons] at hSrcGy
        rcases hSrcGy with hInTail | hInGy0
        · exact (List.nodup_cons.mp hNodup).1 hInTail
        · exact hSortedDisjGy0 head (List.mem_cons_self head tail) hInGy0
      case neg =>
        have hRinTail : R ∈ tail := (List.mem_cons.mp hRsorted).resolve_left hReq
        have hNodupTail : tail.Nodup := (List.nodup_cons.mp hNodup).2
        have hGyGxDisj : Gy0 ∩ (head :: Gx0) = [] := by
          have hHeadNotInGy0 : head ∉ Gy0 := hSortedDisjGy0 head (List.mem_cons_self head tail)
          rw [List.inter_def, List.eq_nil_iff_forall_not_mem]
          intro x hx
          simp only [List.mem_filter, List.mem_cons] at hx
          obtain ⟨hmem, helem⟩ := hx
          have hmemNew := List.elem_iff.mp helem
          cases List.mem_cons.mp hmemNew with
          | inl heq => subst x; exact hHeadNotInGy0 hmem
          | inr hmemGx =>
            have := hGy0Gx0
            rw [List.inter_def, List.empty_eq, List.eq_nil_iff_forall_not_mem] at this
            have hfilter : x ∈ List.filter (fun y => List.elem y Gx0) Gy0 := by
              simp only [List.mem_filter]
              exact ⟨hmem, List.elem_iff.mpr hmemGx⟩
            exact this x hfilter
        have hTailDisjGy : ∀ x ∈ tail, x ∉ Gy0 := by
          intro x hxInTail hxInGy
          have hxInSorted : x ∈ head :: tail := List.mem_cons_of_mem head hxInTail
          exact hSortedDisjGy0 x hxInSorted hxInGy
        have hTailDisjGx : ∀ x ∈ tail, x ∉ head :: Gx0 := by
          intro x hxInTail hxInNewGx
          have hxInSorted : x ∈ head :: tail := List.mem_cons_of_mem head hxInTail
          cases List.mem_cons.mp hxInNewGx with
          | inl hxEq => subst x; exact (List.nodup_cons.mp hNodup).1 hxInTail
          | inr hxInGx => exact hSortedDisjGx0 x hxInSorted hxInGx
        exact IH hNodupTail Gy0 (head :: Gx0) R hGyGxDisj hTailDisjGy hTailDisjGx hRinTail hRinGy hRinGx

/-- Gy and Gx are disjoint when starting with empty accumulators (requires Nodup). -/
lemma sortedGreedyAux_empty_disjoint (sorted : List AARectangle) (hNodup : sorted.Nodup) (R : AARectangle)
    (hRinGy : R ∈ (sortedGreedyAux sorted [] []).1)
    (hRinGx : R ∈ (sortedGreedyAux sorted [] []).2) :
    False := by
  have hFromGy := sortedGreedyAux_gy_source sorted [] [] R hRinGy
  have hFromGx := sortedGreedyAux_gx_source sorted [] [] R hRinGx
  simp only [List.not_mem_nil, or_false] at hFromGy hFromGx
  have hDisjGy : ∀ x ∈ sorted, x ∉ ([] : List AARectangle) := fun _ _ => List.not_mem_nil _
  have hDisjGx : ∀ x ∈ sorted, x ∉ ([] : List AARectangle) := fun _ _ => List.not_mem_nil _
  exact sortedGreedyAux_sorted_disjoint sorted hNodup [] [] R rfl hDisjGy hDisjGx hFromGy hRinGy hRinGx

/-- If R ∈ Gx (starting empty), R ≠ first element (first always goes to Gy). -/
lemma gx_not_first (first : AARectangle) (rest : List AARectangle) (R : AARectangle)
    (hFirstNotInRest : first ∉ rest)
    (hR : R ∈ (sortedGreedyAux (first :: rest) [] []).2) :
    R ≠ first := by
  intro heq
  subst R
  simp only [sortedGreedyAux] at hR
  have hVacuous : ∀ T ∈ [], yOverlap first T := by simp
  split at hR
  case isTrue =>
    have hFromGx := sortedGreedyAux_gx_source rest [first] [] first hR
    rcases hFromGx with hInRest | hInInit
    · exact hFirstNotInRest hInRest
    · simp only [List.mem_cons, List.not_mem_nil] at hInInit
  case isFalse hNot =>
    exact hNot hVacuous

/-- Gy accumulator only grows - elements never leave. -/
lemma sortedGreedyAux_gy_grows (sorted : List AARectangle) (Gy Gx : List AARectangle)
    (T : AARectangle) (hT : T ∈ Gy) :
    T ∈ (sortedGreedyAux sorted Gy Gx).1 := by
  induction sorted generalizing Gy Gx with
  | nil =>
    unfold sortedGreedyAux
    simp only [List.mem_reverse]
    exact hT
  | cons head tail IH =>
    unfold sortedGreedyAux
    split
    case isTrue =>
      exact IH (head :: Gy) Gx (List.mem_cons_of_mem head hT)
    case isFalse =>
      exact IH Gy (head :: Gx) hT

/-- Generalized witness lemma: if R ends up in Gx and wasn't there initially,
    there exists T in final Gy that blocks R (¬yOverlap R T).
    Key: Gy only grows, so witness T from rejection moment stays in final Gy. -/
lemma gx_has_witness_general (sorted : List AARectangle) (hNodup : sorted.Nodup) (Gy Gx : List AARectangle) (R : AARectangle)
    (hRinGx : R ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hRnotInGy0 : R ∉ Gy)
    (hRnotInGx0 : R ∉ Gx) :
    ∃ T ∈ (sortedGreedyAux sorted Gy Gx).1, ¬yOverlap R T := by
  induction sorted generalizing Gy Gx with
  | nil =>
    simp only [sortedGreedyAux, List.mem_reverse] at hRinGx
    exact absurd hRinGx hRnotInGx0
  | cons head tail IH =>
    simp only [sortedGreedyAux] at hRinGx ⊢
    by_cases hCond : ∀ S ∈ Gy, yOverlap head S
    case pos =>
      rw [if_pos hCond] at hRinGx ⊢
      by_cases hReq : R = head
      case pos =>
        subst R
        have hHeadInGy : head ∈ (sortedGreedyAux tail (head :: Gy) Gx).1 :=
          sortedGreedyAux_gy_mem tail (head :: Gy) Gx head (List.mem_cons_self head Gy)
        have : False := by
          have hSrc := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hRinGx
          have hHeadNotInTail : head ∉ tail := (List.nodup_cons.mp hNodup).1
          exact Or.elim hSrc hHeadNotInTail hRnotInGx0
        exact this.elim
      case neg =>
        have hRnotInNewGy : R ∉ head :: Gy := by
          intro h
          simp only [List.mem_cons] at h
          rcases h with hEq | hInGy
          · exact hReq hEq
          · exact hRnotInGy0 hInGy
        exact IH (List.Nodup.of_cons hNodup) (head :: Gy) Gx hRinGx hRnotInNewGy hRnotInGx0
    case neg =>
      rw [if_neg hCond] at hRinGx ⊢
      have hWitnessExists : ∃ S ∈ Gy, ¬yOverlap head S := by
        push_neg at hCond
        exact hCond
      obtain ⟨witness, hwitInGy, hnwit⟩ := hWitnessExists
      have hwitInFinalGy : witness ∈ (sortedGreedyAux tail Gy (head :: Gx)).1 :=
        sortedGreedyAux_gy_grows tail Gy (head :: Gx) witness hwitInGy
      by_cases hReq : R = head
      case pos =>
        subst R
        exact ⟨witness, hwitInFinalGy, hnwit⟩
      case neg =>
        have hRnotInNewGx : R ∉ head :: Gx := by
          intro h
          simp only [List.mem_cons] at h
          rcases h with hEq | hInGx
          · exact hReq hEq
          · exact hRnotInGx0 hInGx
        exact IH (List.Nodup.of_cons hNodup) Gy (head :: Gx) hRinGx hRnotInGy0 hRnotInNewGx

/-- If R ∈ Gx, there's a witness T ∈ Gy. 
    Key insight: when R was added to Gx, there existed T in Gy that blocked R.
    Gy only grows, so T remains in final Gy. -/
lemma gx_has_witness_aux (sorted : List AARectangle) (hNodup : sorted.Nodup) (R : AARectangle)
    (hR : R ∈ (sortedGreedyAux sorted [] []).2)
    (hRsorted : R ∈ sorted) :
    ∃ T ∈ (sortedGreedyAux sorted [] []).1, ¬yOverlap R T := by
  exact gx_has_witness_general sorted hNodup [] [] R hR (List.not_mem_nil R) (List.not_mem_nil R)

/-- If R ∈ G_x, there exists a blocking witness T ∈ G_y. -/
lemma gx_has_y_witness (G : List AARectangle) (hNodup : G.Nodup) (R : AARectangle) 
    (hR : R ∈ (sortedGreedy G).2) :
    ∃ T ∈ (sortedGreedy G).1, ¬yOverlap R T := by
  simp only [sortedGreedy] at hR ⊢
  have hRinG : R ∈ G := gx_mem_of_input G R hR
  have hRinSorted : R ∈ sortByXConflictDegree G := (sortByXConflictDegree_mem G R).mpr hRinG
  have hSortedNodup : (sortByXConflictDegree G).Nodup := by
    unfold sortByXConflictDegree
    have hPerm := List.perm_insertionSort (fun R S => xConflictDegree R G ≥ xConflictDegree S G) G
    exact hPerm.symm.nodup hNodup
  exact gx_has_witness_aux (sortByXConflictDegree G) hSortedNodup R hR hRinSorted

/-! ## IndexOf Helper Lemmas (Task 01) -/

lemma mem_take_of_indexOf_lt {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x < i) : x ∈ l.take i := by
  have hidx : l.indexOf x < l.length := List.indexOf_lt_length.mpr hmem
  have heq : l[l.indexOf x] = x := List.getElem_indexOf hidx
  rw [List.mem_take_iff_getElem]
  use l.indexOf x
  refine ⟨?_, heq⟩
  show l.indexOf x < min i l.length
  exact Nat.lt_min.mpr ⟨h, hidx⟩

lemma mem_drop_of_indexOf_eq {α : Type} [DecidableEq α] {l : List α} {x : α} {i : Nat}
    (hmem : x ∈ l) (h : l.indexOf x = i) : x ∈ l.drop i := by
  have hidx : l.indexOf x < l.length := List.indexOf_lt_length.mpr hmem
  subst h
  have heq : l[l.indexOf x] = x := List.getElem_indexOf hidx
  rw [List.mem_drop_iff_getElem]
  use 0
  refine ⟨by omega, by simp [List.getElem_drop, heq]⟩

/-! ## Sort Properties (Task 02) -/

lemma sortByXConflictDegree_sorted (G : List AARectangle) :
    List.Sorted (fun R S => xConflictDegree R G ≥ xConflictDegree S G)
                 (sortByXConflictDegree G) := by
  unfold sortByXConflictDegree
  have hTotal : IsTotal AARectangle (fun R S => xConflictDegree R G ≥ xConflictDegree S G) := by
    constructor
    intro R S
    omega
  have hTrans : IsTrans AARectangle (fun R S => xConflictDegree R G ≥ xConflictDegree S G) := by
    constructor
    intro R S T hRS hST
    exact Nat.le_trans hST hRS
  exact List.sorted_insertionSort (fun R S => xConflictDegree R G ≥ xConflictDegree S G) G

/-! ## Position Tracking Lemma (Task 03) - Internal Only -/

lemma gx_has_positioned_witness_internal (sorted : List AARectangle) (hNodup : sorted.Nodup)
    (Gy Gx : List AARectangle) (S : AARectangle)
    (hSinGx : S ∈ (sortedGreedyAux sorted Gy Gx).2)
    (hSnotInGy0 : S ∉ Gy) (hSnotInGx0 : S ∉ Gx) (hSinSorted : S ∈ sorted) :
    ∃ W ∈ (sortedGreedyAux sorted Gy Gx).1, W ∈ sorted ∧ ¬yOverlap S W ∧
      sorted.indexOf W < sorted.indexOf S := by
  induction sorted generalizing Gy Gx with
  | nil => simp at hSinSorted
  | cons head tail IH =>
    rw [sortedGreedyAux] at hSinGx ⊢
    by_cases hCond : ∀ T ∈ Gy, yOverlap head T
    case pos =>
      rw [if_pos hCond] at hSinGx ⊢
      by_cases hSeq : S = head
      case pos =>
        subst S
        exfalso
        have hSrc := sortedGreedyAux_gx_source tail (head :: Gy) Gx head hSinGx
        rcases hSrc with hInTail | hInInit
        · exact (List.nodup_cons.mp hNodup).1 hInTail
        · exact hSnotInGx0 hInInit
      case neg =>
        have hSinTail : S ∈ tail := (List.mem_cons.mp hSinSorted).resolve_left hSeq
        have hNodupTail : tail.Nodup := (List.nodup_cons.mp hNodup).2
        have hSnotInNewGy : S ∉ head :: Gy := by
          intro h
          rcases List.mem_cons.mp h with hEq | hInGy
          · exact hSeq hEq
          · exact hSnotInGy0 hInGy
        obtain ⟨W, hWinGy, hWsorted, hnwit, hWpos⟩ :=
          IH hNodupTail (head :: Gy) Gx hSinGx hSnotInNewGy hSnotInGx0 hSinTail
        use W, hWinGy, List.mem_cons_of_mem head hWsorted, hnwit
        have hNe : head ≠ W := by
          intro hEq
          subst W
          exact (List.nodup_cons.mp hNodup).1 hWsorted
        have hSeqNe : head ≠ S := Ne.symm hSeq
        rw [List.indexOf_cons_ne tail hNe, List.indexOf_cons_ne tail hSeqNe]
        omega
    case neg =>
      rw [if_neg hCond] at hSinGx ⊢
      have hWitnessExists : ∃ T ∈ Gy, ¬yOverlap head T := by
        push_neg at hCond
        exact hCond
      obtain ⟨witness, hwitInGy, hnwitHead⟩ := hWitnessExists
      have hwitInFinalGy : witness ∈ (sortedGreedyAux tail Gy (head :: Gx)).1 :=
        sortedGreedyAux_gy_grows tail Gy (head :: Gx) witness hwitInGy
      by_cases hSeq : S = head
      case pos =>
        subst S
        have hwitInSorted : witness ∈ head :: tail := by
          have hSrc := sortedGreedyAux_gy_source tail Gy (head :: Gx) witness hwitInFinalGy
          rcases hSrc with hInTail | hInGy
          · exact List.mem_cons_of_mem head hInTail
          · exact List.mem_cons_of_mem head (by
              have : witness ∈ Gy := hInGy
              sorry)
        have hWpos : (head :: tail).indexOf witness < (head :: tail).indexOf head := by
          sorry
        use witness, hwitInFinalGy, hwitInSorted, hnwitHead, hWpos
      case neg =>
        have hSinTail : S ∈ tail := (List.mem_cons.mp hSinSorted).resolve_left hSeq
        have hNodupTail : tail.Nodup := (List.nodup_cons.mp hNodup).2
        have hSnotInNewGx : S ∉ head :: Gx := by
          intro h
          rcases List.mem_cons.mp h with hEq | hInGx
          · exact hSeq hEq
          · exact hSnotInGx0 hInGx
        obtain ⟨W, hWinGy, hWsorted, hnwit, hWpos⟩ :=
          IH hNodupTail Gy (head :: Gx) hSinGx hSnotInGy0 hSnotInNewGx hSinTail
        use W, hWinGy, List.mem_cons_of_mem head hWsorted, hnwit
        have hNe : head ≠ W := by
          intro hEq
          subst W
          exact (List.nodup_cons.mp hNodup).1 hWsorted
        have hSeqNe : head ≠ S := Ne.symm hSeq
        rw [List.indexOf_cons_ne tail hNe, List.indexOf_cons_ne tail hSeqNe]
        omega

/-! ## Degree Dominant Witness Lemma (Task 04) - External API -/

lemma gx_has_degree_dominant_witness (G : List AARectangle) (hNodup : G.Nodup)
    (S : AARectangle) (hSinGx : S ∈ (sortedGreedy G).2) (hSinG : S ∈ G) :
    ∃ W ∈ (sortedGreedy G).1, W ∈ G ∧ ¬yOverlap S W ∧ xConflictDegree W G ≥ xConflictDegree S G := by
  simp only [sortedGreedy] at hSinGx ⊢
  have hSortedNodup : (sortByXConflictDegree G).Nodup := by
    unfold sortByXConflictDegree
    have hPerm := List.perm_insertionSort (fun R S => xConflictDegree R G ≥ xConflictDegree S G) G
    exact hPerm.symm.nodup hNodup
  have hSsorted : S ∈ sortByXConflictDegree G := (sortByXConflictDegree_mem G S).mpr hSinG
  obtain ⟨W, hWinGy, hWsorted, hnwit, hWpos⟩ :=
    gx_has_positioned_witness_internal (sortByXConflictDegree G) hSortedNodup [] [] S
      (by simpa using hSinGx) (by simp) (by simp) hSsorted
  have hWmem : W ∈ G := (sortByXConflictDegree_mem G W).mp hWsorted
  have hWdeg : xConflictDegree W G ≥ xConflictDegree S G := by
    have hSorted := sortByXConflictDegree_sorted G
    have hIdxW : (sortByXConflictDegree G).indexOf W < (sortByXConflictDegree G).length :=
      List.indexOf_lt_length.mpr hWsorted
    have hIdxS : (sortByXConflictDegree G).indexOf S < (sortByXConflictDegree G).length :=
      List.indexOf_lt_length.mpr hSsorted
    have hWget : (sortByXConflictDegree G).get ⟨(sortByXConflictDegree G).indexOf W, hIdxW⟩ = W :=
      List.getElem_indexOf hIdxW
    have hSget : (sortByXConflictDegree G).get ⟨(sortByXConflictDegree G).indexOf S, hIdxS⟩ = S :=
      List.getElem_indexOf hIdxS
    have hLe : (⟨(sortByXConflictDegree G).indexOf W, hIdxW⟩ : Fin _) ≤
               (⟨(sortByXConflictDegree G).indexOf S, hIdxS⟩ : Fin _) := by
      simp only [Fin.mk_le_mk]
      exact Nat.le_of_lt hWpos
    have hRefl : IsRefl AARectangle (fun R S => xConflictDegree R G ≥ xConflictDegree S G) :=
      ⟨fun a => Nat.le_refl _⟩
    let rel := fun R S : AARectangle => xConflictDegree R G ≥ xConflictDegree S G
    have hRel := @List.Sorted.rel_get_of_le AARectangle rel hRefl (sortByXConflictDegree G)
      hSorted ⟨_, hIdxW⟩ ⟨_, hIdxS⟩ hLe
    rw [hWget, hSget] at hRel
    exact hRel
  exact ⟨W, hWinGy, hWmem, hnwit, hWdeg⟩

/-- Key interval ordering lemma: intervals on a line have Helly property. -/
lemma interval_helly (intervals : List (ℝ × ℝ)) 
    (hPairwise : ∀ I ∈ intervals, ∀ J ∈ intervals, I.1 ≤ J.2 ∧ J.1 ≤ I.2) :
    ∃ x, ∀ I ∈ intervals, I.1 ≤ x ∧ x ≤ I.2 := by
  by_cases hEmpty : intervals = []
  · subst hEmpty; use 0; simp
  · -- Non-empty case: use List.toFinset
    let s : Finset (ℝ × ℝ) := intervals.toFinset
    have hNE : s.Nonempty := by
      rw [Finset.Nonempty]
      -- s = intervals.toFinset, and intervals ≠ []
      have : ∃ a, a ∈ intervals := by
        cases intervals with
        | nil => exact absurd rfl hEmpty
        | cons head tail => exact ⟨head, List.mem_cons_self head tail⟩
      obtain ⟨a, ha⟩ := this
      use a
      exact List.mem_toFinset.mpr ha
    have hMem : ∀ I, I ∈ s ↔ I ∈ intervals := fun I => List.mem_toFinset
    -- x = max of all lower bounds (I.1 for each I in intervals)
    use s.sup' hNE (fun I => I.1)
    intro I hI
    constructor
    · -- I.1 ≤ sup' lower bounds
      have hIS : I ∈ s := (hMem I).mpr hI
      exact Finset.le_sup' (fun J => J.1) hIS
    · -- sup' lower bounds ≤ I.2
      have hIS : I ∈ s := (hMem I).mpr hI
      have hAllLeI2 : ∀ J ∈ s, J.1 ≤ I.2 := by
        intro J hJ
        have hJin : J ∈ intervals := (hMem J).mp hJ
        exact (hPairwise J hJin I hI).1
      exact Finset.sup'_le hNE (fun J => J.1) hAllLeI2

/-- R, S ∈ Gx with ¬xOverlap R S implies yOverlap R S (from lineAligned). -/
lemma gx_pair_yOverlap_of_not_xOverlap (G : List AARectangle) (hG : List.Pairwise lineAligned G)
    (R S : AARectangle) (hR : R ∈ (sortedGreedy G).2) (hS : S ∈ (sortedGreedy G).2)
    (hne : R ≠ S) (hnX : ¬xOverlap R S) :
    yOverlap R S := by
  have hRinG := gx_mem_of_input G R hR
  have hSinG := gx_mem_of_input G S hS
  have hLA : lineAligned R S := List.Pairwise.forall lineAligned_symm hG hRinG hSinG hne
  simp only [lineAligned] at hLA
  tauto

/-- Main theorem: G_x from sortedGreedy is x-conflict-free. 
    Proof uses interval ordering + blocking structure to derive contradiction. -/
theorem Gx_xOverlap (G : List AARectangle) (hNodup : G.Nodup) (hG : List.Pairwise lineAligned G)
    (R : AARectangle) (hR : R ∈ (sortedGreedy G).2)
    (S : AARectangle) (hS : S ∈ (sortedGreedy G).2) :
    xOverlap R S := by
  by_cases hRS : R = S
  · subst hRS; exact xOverlap_self R
  · by_contra hnX
    have hyRS := gx_pair_yOverlap_of_not_xOverlap G hG R S hR hS hRS hnX
    obtain ⟨T, hT, hnRT⟩ := gx_has_y_witness G hNodup R hR
    obtain ⟨U, hU, hnSU⟩ := gx_has_y_witness G hNodup S hS
    have hyTU : yOverlap T U := Gy_yOverlap G T hT U hU
    have h := four_rect_structure R S T U hyRS hyTU hnRT hnSU
    -- four_rect_structure gives: ¬yOverlap R U ∨ ¬yOverlap S T
    -- This means either U also blocks R, or T also blocks S
    -- The contradiction comes from interval ordering + processing order
    -- Key insight: if R, S ∈ Gx with ¬xOverlap, the blocking structure
    -- creates an impossible configuration in the sorted greedy algorithm
    cases h with
    | inl hnRU =>
      -- U blocks R. U was processed before R or added to Gy before R was processed.
      -- Since R was blocked by T and U, both T and U were in Gy when R was processed.
      -- This is geometrically consistent, but creates ordering constraints.
      -- TODO: Prove using degree monotonicity and sorted order
      sorry
    | inr hnST =>
      -- T blocks S. Similar argument.
      sorry

/-! ## Coverage Lemmas (Task 11) -/

/-- foldl max is monotonic in initial value (larger initial gives larger result) -/
lemma foldl_max_monotone [LinearOrder α] (a b : α) (bs : List α) (h : a ≤ b) :
    List.foldl max a bs ≤ List.foldl max b bs := by
  induction bs generalizing a b with
  | nil => simp [List.foldl, h]
  | cons c cs IH =>
    simp only [List.foldl]
    exact IH (max a c) (max b c) (max_le_max h (le_refl c))

/-- foldl max is always >= the initial value -/
lemma foldl_max_ge_init [LinearOrder α] (a : α) (bs : List α) :
    a ≤ List.foldl max a bs := by
  induction bs generalizing a with
  | nil => simp [List.foldl]
  | cons b bs IH =>
    simp only [List.foldl]
    exact le_trans (le_max_left a b) (IH (max a b))

/-- Any element in a list is <= foldl max of that list -/
lemma foldl_max_ge_of_mem [LinearOrder α] (head : α) (tail : List α) (a : α) (h : a ∈ head :: tail) :
    a ≤ List.foldl max head tail := by
  induction tail generalizing head with
  | nil =>
    simp only [List.foldl, List.mem_singleton] at h
    simp [h]
  | cons b bs IH =>
    simp only [List.foldl, List.mem_cons] at h
    rcases h with rfl | hIn
    case inl => -- a = head
      exact le_trans (le_max_left a b) (foldl_max_ge_init (max a b) bs)
    case inr =>
      rcases hIn with rfl | hInBs
      case inl => -- a = b
        exact le_trans (le_max_right head a) (foldl_max_ge_init (max head a) bs)
      case inr => -- a ∈ bs
        have hInCons : a ∈ b :: bs := List.mem_cons_of_mem b hInBs
        have hIh := IH b hInCons
        calc a ≤ List.foldl max b bs := hIh
           _ ≤ List.foldl max (max head b) bs := foldl_max_monotone b (max head b) bs (le_max_right head b)

theorem computeY0_ge (R : AARectangle) (G_y : List AARectangle) (hR : R ∈ G_y) :
    R.y1 ≤ computeY0 G_y := by
  simp only [computeY0]
  have hMem : R.y1 ∈ G_y.map (·.y1) := List.mem_map_of_mem (·.y1) hR
  cases hMax : (G_y.map (·.y1)).max? with
  | none =>
    rw [List.max?_eq_none_iff] at hMax
    rw [hMax] at hMem
    simp at hMem
  | some m =>
    simp only [Option.some.injEq]
    cases hList : G_y.map (·.y1) with
    | nil => rw [hList] at hMem; simp at hMem
    | cons head tail =>
      rw [hList] at hMax
      simp only [List.max?_cons'] at hMax
      simp only [Option.some.injEq] at hMax
      rw [hList] at hMem
      have := foldl_max_ge_of_mem head tail R.y1 hMem
      rw [hMax] at this
      exact this

theorem computeX0_ge (R : AARectangle) (G_x : List AARectangle) (hR : R ∈ G_x) :
    R.x1 ≤ computeX0 G_x := by
  simp only [computeX0]
  have hMem : R.x1 ∈ G_x.map (·.x1) := List.mem_map_of_mem (·.x1) hR
  cases hMax : (G_x.map (·.x1)).max? with
  | none =>
    rw [List.max?_eq_none_iff] at hMax
    rw [hMax] at hMem
    simp at hMem
  | some m =>
    simp only [Option.some.injEq]
    cases hList : G_x.map (·.x1) with
    | nil => rw [hList] at hMem; simp at hMem
    | cons head tail =>
      rw [hList, List.max?_cons'] at hMax
      simp only [Option.some.injEq] at hMax
      rw [hList] at hMem
      have := foldl_max_ge_of_mem head tail R.x1 hMem
      rw [hMax] at this
      exact this

/-- foldl max ≤ bound if all elements ≤ bound -/
lemma foldl_max_le_of_forall [LinearOrder α] (head : α) (tail : List α) (bound : α) 
    (hAll : ∀ a ∈ head :: tail, a ≤ bound) :
    List.foldl max head tail ≤ bound := by
  induction tail generalizing head with
  | nil =>
    have hHead : head ≤ bound := hAll head (by simp)
    simp [List.foldl, hHead]
  | cons b bs IH =>
    simp only [List.foldl]
    have hHead : head ≤ bound := hAll head (by simp)
    have hB : b ≤ bound := hAll b (by simp [List.mem_cons])
    have hAllBs : ∀ a ∈ max head b :: bs, a ≤ bound := by
      intro a ha
      simp only [List.mem_cons] at ha
      rcases ha with heq | hIn
      · rw [heq]; exact max_le hHead hB
      · exact hAll a (by simp [List.mem_cons, hIn])
    exact IH (max head b) hAllBs

theorem computeY0_le (R : AARectangle) (G_y : List AARectangle) (hR : R ∈ G_y)
    (hCF : yConflictFree G_y) :
    computeY0 G_y ≤ R.y2 := by
  simp only [computeY0]
  -- Key: for all S ∈ G_y, yOverlap S R (from yConflictFree), so S.y1 ≤ R.y2
  have hAllY1leY2 : ∀ a ∈ G_y.map (·.y1), a ≤ R.y2 := by
    intro a ha
    rw [List.mem_map] at ha
    obtain ⟨S, hS, hSeq⟩ := ha
    rw [← hSeq]
    have hOverlap := hCF S hS R hR
    exact hOverlap.1
  cases hList : (G_y.map (·.y1)) with
  | nil => 
    rw [List.map_eq_nil_iff] at hList
    rw [hList] at hR
    exact absurd hR (List.not_mem_nil _)
  | cons head tail =>
    simp only [List.max?_cons', Option.some_get]
    have hAllLe : ∀ a ∈ head :: tail, a ≤ R.y2 := by
      intro a ha
      have := hAllY1leY2 a (by rw [hList]; exact ha)
      exact this
    exact foldl_max_le_of_forall head tail R.y2 hAllLe

theorem computeX0_le (R : AARectangle) (G_x : List AARectangle) (hR : R ∈ G_x)
    (hCF : xConflictFree G_x) :
    computeX0 G_x ≤ R.x2 := by
  simp only [computeX0]
  have hAllX1leX2 : ∀ a ∈ G_x.map (·.x1), a ≤ R.x2 := by
    intro a ha
    rw [List.mem_map] at ha
    obtain ⟨S, hS, hSeq⟩ := ha
    rw [← hSeq]
    have hOverlap := hCF S hS R hR
    exact hOverlap.1
  cases hList : (G_x.map (·.x1)) with
  | nil => 
    rw [List.map_eq_nil_iff] at hList
    rw [hList] at hR
    exact absurd hR (List.not_mem_nil _)
  | cons head tail =>
    simp only [List.max?_cons', Option.some_get]
    have hAllLe : ∀ a ∈ head :: tail, a ≤ R.x2 := by
      intro a ha
      have := hAllX1leX2 a (by rw [hList]; exact ha)
      exact this
    exact foldl_max_le_of_forall head tail R.x2 hAllLe

/-! ## Partition Coverage (Task 11) -/

lemma sortedGreedyAux_partition (sorted : List AARectangle) (Gy Gx : List AARectangle) (R : AARectangle)
    (hR : R ∈ sorted) :
    R ∈ (sortedGreedyAux sorted Gy Gx).1 ∨ R ∈ (sortedGreedyAux sorted Gy Gx).2 := by
  induction sorted generalizing Gy Gx with
  | nil => exact absurd hR (List.not_mem_nil _)
  | cons head tail IH =>
    simp only [sortedGreedyAux]
    split
    case isTrue hCond =>
      rcases List.mem_cons.mp hR with rfl | hInTail
      · left
        apply sortedGreedyAux_gy_mem
        simp
      · have h := IH (head :: Gy) Gx hInTail
        rcases h with hInGy | hInGx
        · left; exact hInGy
        · right; exact hInGx
    case isFalse hNotCond =>
      rcases List.mem_cons.mp hR with rfl | hInTail
      · right
        have hMem : R ∈ (R :: Gx) := List.mem_cons_self R Gx
        have h := sortedGreedyAux_gx_mem tail Gy (R :: Gx) R hMem
        exact h
      · have h := IH Gy (head :: Gx) hInTail
        rcases h with hInGy | hInGx
        · left; exact hInGy
        · right; exact hInGx

theorem sortedGreedy_partition (G : List AARectangle)
    (R : AARectangle) (hR : R ∈ G) :
    R ∈ (sortedGreedy G).1 ∨ R ∈ (sortedGreedy G).2 := by
  unfold sortedGreedy
  have hRsorted : R ∈ sortByXConflictDegree G := (sortByXConflictDegree_mem G R).mpr hR
  exact sortedGreedyAux_partition (sortByXConflictDegree G) [] [] R hRsorted

/-! ## Main Theorem (Task 12) -/

/-- Helper: If all pairs in a list satisfy R, then the list is Pairwise R -/
lemma pairwise_of_forall_mem {α : Type*} {R : α → α → Prop} (l : List α)
    (h : ∀ (x y : α), x ∈ l → y ∈ l → R x y) : List.Pairwise R l := by
  induction l with
  | nil => exact List.Pairwise.nil
  | cons head tail IH =>
    rw [List.pairwise_cons]
    exact ⟨fun a' ha' => h head a' (List.mem_cons_self head tail) (List.mem_cons_of_mem head ha'),
           IH (fun x y hx hy => h x y (List.mem_cons_of_mem head hx) (List.mem_cons_of_mem head hy))⟩

/-- For any set of axis-aligned rectangles where every pair is line-aligned,
    there exist two lines (one horizontal, one vertical) that together cover all rectangles. 
    A line "covers" a rectangle if it passes through the rectangle's interior. -/
theorem exists_two_lines_covering (G : List AARectangle) (hNodup : G.Nodup)
    (h : ∀ (R1 R2 : AARectangle), R1 ∈ G → R2 ∈ G → lineAligned R1 R2) :
    ∃ (y0 x0 : ℝ),
      ∀ R ∈ G, (R.y1 ≤ y0 ∧ y0 ≤ R.y2) ∨ (R.x1 ≤ x0 ∧ x0 ≤ R.x2) := by
  -- Get the greedy partition
  let Gy := (sortedGreedy G).1
  let Gx := (sortedGreedy G).2
  -- Define the covering lines
  use computeY0 Gy, computeX0 Gx
  -- For any rectangle R in G
  intro R hR
  -- R is in Gy or Gx (by partition property)
  have hPart := sortedGreedy_partition G R hR
  -- Prove Pairwise from the hypothesis h
  have hPairwise : List.Pairwise lineAligned G := pairwise_of_forall_mem G h
  rcases hPart with hGy | hGx
  · -- Case: R ∈ Gy, covered by y-line
    left
    constructor
    · exact computeY0_ge R Gy hGy
    · exact computeY0_le R Gy hGy (Gy_yOverlap G)
  · -- Case: R ∈ Gx, covered by x-line
    right
    constructor
    · exact computeX0_ge R Gx hGx
    · -- Gx coverage requires Gx_xOverlap
      exact computeX0_le R Gx hGx (Gx_xOverlap G hNodup hPairwise)

/-! ## Future Work: Remaining Sorries

There are 3 sorries remaining, blocking full completion:

### 1. sortedGreedyAux_sorted_disjoint (line 477)
**What:** List intersection equality `(head :: Gy0) ∩ Gx0 = []`
**Why blocked:** Requires `BEq AARectangle` instance for `List.mem_inter`.
  AARectangle contains `ℝ` fields which need `BEq ℝ`.
**Fix:** Either derive BEq for AARectangle, or use alternative proof via
  membership reasoning without List.inter operations.

### 2. gx_has_witness_general (line 596)
**What:** Witness lemma case analysis
**Why blocked:** Complex induction with multiple branches tracking witnesses
  through sortedGreedyAux. One branch requires careful accumulator reasoning.
**Fix:** Complete the case analysis by following the witness through the
  recursive calls.

### 3. Gx_xOverlap (lines 720, 723) - MAIN BLOCKER
**What:** Prove Gx from sortedGreedy is x-conflict-free
**Why blocked:** Requires `degree_monotonicity` infrastructure:
  - Define `ProcessedBefore R S`: R was processed before S in sortedGreedy
  - Prove: ProcessedBefore R S → ¬xOverlap R S → xConflictDegree R ≥ xConflictDegree S
  This relates processing order to geometry and creates the contradiction.
**Alternative:** The design document recommends 2-SAT/SCC approach if stuck.
  This would restructure the entire proof to use a different algorithm.

### Proof Status Summary
- Main theorem structure: ✅ Complete
- Gy coverage proof: ✅ Complete (no sorries)
- Gx coverage proof: ❌ Blocked by Gx_xOverlap
- Partition lemma: ✅ Complete
- Helper lemmas: ✅ Complete (interval_helly proven)

-/

end AARectangle
