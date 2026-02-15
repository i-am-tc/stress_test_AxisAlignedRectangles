---
status: pending
created: 2026-02-15
started: null
completed: null
---
# Task: Fill Proof for spanner_cannot_block_higher_degree

## Description
Complete the proof of `spanner_cannot_block_higher_degree` lemma at line 1017.

## Technical Requirements
- Prove: T+U span all local rects → local degree = 0
- R has gap with another rect → local degree ≥ 1
- Local gaps are subset of global gaps → degree(T)+degree(U) < 2*degree(R)

## Acceptance Criteria
1. `lake build` shows no sorry warning for line 1017
2. Lemma compiles without sorry

## Metadata
- **Complexity**: High
- **Estimated Time**: 1-2 hours
- **Labels**: proof, infrastructure, degree
