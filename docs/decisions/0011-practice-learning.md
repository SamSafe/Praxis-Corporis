# ADR 0011 — Guided and adaptive practice

- **Date** 2026-12-14
- **Status** Accepted
- **Decider** Project owner requested the Practice extensions

## Context

The card bank spans anatomy with and without reference geometry. Review history
already identifies past misses and tracks spaced repetition independently of
the camera and saved views.

## Decision

Keep Practice optional and offline. Reuse the review keys for adaptive rounds,
timed assessments and cross-system challenges. A trace follows an authored
sequence and a case uses explicit Study links. Keep the new system assignments,
vignettes, aliases and two nerve pathways in a separate draft content file.
The model receives temporary colours and restores its original state on exit.

Continue reading schema 1 profiles without history. Add an optional bounded
history of completed rounds, store no typed answers there, and keep the previous
readable version before replacement. An import replaces the active profile
after confirmation. Compare fingerprints while holding a writer lock.

## Consequences

The heatmap represents review progress. The score for a system is deliberately
limited to its stable study cards because references have different mesh counts.
The most recent 365 sessions determine personal bests and challenge medals.
Concurrent writers may need to reload. A stale writer cannot merge answers.

## Alternatives

Inferring pathways from adjacent meshes would create unsupported anatomy.
Storing raw responses indefinitely would keep data unnecessary for scoring.
