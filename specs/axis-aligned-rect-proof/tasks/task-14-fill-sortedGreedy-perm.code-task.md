---
status: in_progress
created: 2026-02-15
started: 2026-02-15
completed: null
---
# Task: Fill Proof for sortedGreedy_perm

## Description
Complete the proof of `sortedGreedy_perm` lemma at line 246.

## Technical Requirements
- Prove `List.Perm ((sortedGreedy G).1 ++ (sortedGreedy G).2) G`
- Use induction on sortedGreedyAux
- Key: show partition preserves elements

## Acceptance Criteria
1. `lake build` shows no sorry warning for line 246
2. Lemma compiles without sorry

## Metadata
- **Complexity**: Medium
- **Estimated Time**: 30 min
- **Labels**: proof, infrastructure
