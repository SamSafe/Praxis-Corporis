# ADR 0009 — Practice mode for retention

- **Date:** 2026-12-12
- **Status:** accepted
- **Deciders:** project owner

## Context
ADR 0005 dropped the earlier quiz-centred browser product, made exploration the core
of the app, and listed quizzes as later work. The explorer now has the pieces a
practice layer needs:

- stable anatomical IDs with explicit mesh mappings (ADR 0004);
- search matching for typed names;
- the draft Heart ↔ lungs route;
- condition-to-structure links;
- a highlight that tints a set of structures on the model.

The owner asked for game elements, chose retention as their main purpose, and chose
four challenge types for the first version.

The constraints:

- The labels, geometry and condition claims are unreviewed drafts.
- Exploring must stay the default, and practice must not disturb it.
- The app is private and offline, with no accounts.

## Decision
Add a **Practice mode**, reached from the top bar, as a layer over exploration.

- **Purpose:** long-term retention. Each practice item has a mastery level, and
  spaced review decides when it comes back. Scores and streaks are light feedback
  only, not the goal.
- **Challenges on the 3D model:**
  - **Find it:** click the named structure.
  - **Name it:** identify the highlighted structure.
  - **Trace a route:** pick the next step along a route.
  - **Condition cases:** pick the structures a condition involves.
- **Draft content stays visibly draft.**
  - Condition cases and routes use unreviewed claims. They carry a visible "draft,
    not reviewed" label until those claims pass review.
  - Structures whose labels are ambiguous or unmapped are left out of practice.
- **Exploring is untouched.** Practice saves the current view and anatomy state on
  entry and restores both exactly on exit. It writes no exploration history.
- **Local progress only.**
  - Progress is stored in one local file, beside preferences and saved views.
  - There are no accounts, leaderboards or network calls.
- **No new medical content.** Prompts come from the existing catalogue and study
  content. Practice adds no medical claims of its own.

`docs/PRACTICE_MODE.md` holds the design.

## Consequences
- Positive: students get a reason to come back that is grounded in spaced review, and
  practice reuses the model, search and highlight rather than a separate flashcard
  surface.
- Positive: exploration, saved views and the review process do not change.
- Negative / trade-offs:
  - Testing students on unreviewed labels and claims risks reinforcing errors. The
    draft labelling and exclusions limit this but do not remove it.
  - A new local file needs the same corruption-safe handling as saved views.
- Follow-ups:
  - Get qualified review before condition cases or routes lose their draft label.
  - Watch in the private pilot whether practice pulls attention away from
    exploration.

## Options considered
1. **Practice mode over exploration (chosen):** keeps the exploration-first
   direction; practice is one click away.
2. **Prompts woven into exploring:** most discoverable, but it adds controls back to
   the model-first interface (ADR 0008) and interrupts free exploration.
3. **Game-first start screen:** strongest pull, but it reverses ADR 0005 and needs a
   new product direction.
