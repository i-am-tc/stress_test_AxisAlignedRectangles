# Rough Idea: Prove Axis-Aligned Rectangles Theorem

## Source
From: prompt_for_prove_work.md

## Objective
Prove theorem in Lean 4: If every pair of axis-aligned rectangles is "line-aligned" (shares x-range OR y-range), then there exists a horizontal line AND vertical line such that EVERY rectangle is intersected by AT LEAST ONE of those two lines.

## Key Context
- Lean project already initialized (Main.lean, lakefile.lean, .lake folder)
- Previous run: 27+ iterations failed with induction-based approaches
- Multiple approaches suggested: Baby Lemma Decomposition (A), Witness-by-S Classification (B), Helly's Theorem (C), Two-Stage Construction (D)
- Recommendations: make baby lemmas, avoid classical tactic, verify frequently, work autonomously

## Current State
- Main.lean contains theorem skeleton with `sorry`
- No partial proof exists - fresh start

## Success Criteria
1. Verify with Lean/mathlib properly
2. Write lean_verification.md explaining why verification is legitimate
3. Write proof_explanation.md explaining mathematical correctness
