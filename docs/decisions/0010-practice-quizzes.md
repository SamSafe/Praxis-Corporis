# ADR 0010 — Quiz coverage and local achievements

- **Date** 2026-12-12
- **Status** Accepted
- **Decider** Project owner requested catalogue-wide quizzes and achievements

## Context

The original Practice pool needs meshes linked to study cards. Some cards are
text only, and some reference studies supply labels without a matching card.

## Decision

Keep exploration as the startup experience. Inside Practice, pair the existing
3D sessions with an atlas of directly mapped labels and a reference-independent
bank of study, condition and route questions. Use existing draft explanations
and explicit mappings for feedback. Label reference locations as such.

Keep the existing progress format. Derive XP, levels, the daily goal and badges
from first attempts already recorded on this computer. Give retries no extra
credit. Preserve the selected review key when a Find prompt needs a naming
fallback. Refuse stale file replacements with a visible notice.

## Consequences

Old progress counts immediately. Switching reference changes the atlas pool.
A future change to question identity or badge rules may require migration.
Text clues and distractors still need medical and educational review.

## Options considered

Restricting questions to mapped anatomy would omit text-only topics. A second
achievement file would duplicate state and could drift from review history.
