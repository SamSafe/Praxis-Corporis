# Practice mode — design

## Available now

Choose a topic and 5, 10 or 20 questions. The setup bar shows how much of that
topic you have attempted. During a round it tracks answered prompts, including
one retry per miss. **Due only** restricts a session to scheduled reviews.

| Topic | What you do |
| --- | --- |
| 3D practice | Find a named structure or identify a highlight. A naming fallback retains the Find review key. |
| Atlas labels | Name a directly mapped part on the loaded reference. Duplicate leaf names are excluded. |
| Study cards | Match a description to one of four names, then read the function. All 278 cards are included. |
| Conditions | Match a draft summary to one of four conditions, then read its location. All 282 conditions are included. |
| Circulation | Choose a possible next step. Both lung branches are covered across 18 transitions. |
| Mixed quiz | Combine the three text topics. Fresh rounds sample each available topic before filling the remaining places. |

The text quizzes work from any reference. After answering, the model highlights
explicitly mapped anatomy where available. Missing mappings get a text-only
notice. A condition highlight identifies a reference location only.

Correct first attempts earn 10 XP. Each 100 XP adds a level. Answer ten distinct
questions in a local calendar day to meet the daily goal. Open **Badges** to see
First steps, Explorer, Spotter, Cartographer, Scholar, Casebook and Full circuit.
Progress comes from the same saved history as spaced review. Repeated correct
reviews earn XP, but each distinct question counts once toward topic badges.

If another instance saved first, the stale session shows an unsaved-answer
warning. End and reopen Practice to load the newer file. Concurrent edits are
not merged. A crash during the brief save may leave a `practice.json.lock`
directory. Only remove an abandoned lock after closing every instance.

See [ADR 0010](decisions/0010-practice-quizzes.md). The original design below
includes future work such as typed answers, multi-select cases and route tracing.

## Original design

Practice mode tests a student on the 3D model and brings each item back on a spaced
schedule. Its purpose is retention. Points and streaks are only light feedback.

## Entering and leaving

- **Entry:** a **Practice** button in the top bar, next to Study.
  - It opens a short setup panel: the scope, the challenge types and a session
    length of 10 prompts by default.
  - It also shows how many items are due today.
- **On entry:** the viewer saves `current_view()` and `model.export_state()`. Panels,
  isolation, guides and the affected-anatomy highlight are put aside.
- **During a session:**
  - A practice bar replaces the status bar. It shows the prompt, the prompt number
    out of the session total, the score and the current streak.
  - The top bar shows only **End practice**.
- **On exit:** the saved view and anatomy state are restored exactly. This happens
  at the end of the session and when the student leaves early (End practice or
  Escape). Practice adds nothing to Back/Forward history and never calls
  `remember_view`.
- **Reference bodies:** practice uses the body that is loaded. Changing body
  mid-session ends the session first.

## Challenge types

Each prompt is one **item**: a challenge type plus a target. Item IDs are stable:

- `find:<card id>|<label>` and `name:<card id>|<label>`, with the label in lower case.
  Source node IDs differ between bodies; card IDs and labels do not, so progress
  carries across reference bodies.
- `route:<route id>:<node id>`
- `condition:<condition id>`

| Type | Prompt | Answer | Feedback |
|---|---|---|---|
| Find it | "Find the left renal vein" | Click a part on the model | Right: brief teal tint. Wrong: the clicked part shows its name, then the target is highlighted and framed. |
| Name it | The target is tinted and framed; everything else is faded | Choose 1 of 4 names. Later, typed names, matched with the search normalisation | The correct name and its study-card line. |
| Trace a route | "From the right atrium, where next?" with the route so far tinted | Click the next node's part | The route node's text; the route then continues. |
| Condition cases | "Which structures does kidney stones involve?" | Toggle parts on the model, then Check | Correct, missed and extra parts in three distinct tints. Partial credit. Always labelled **Draft · not reviewed**. |

Distractors for Name it come from the same body system or region, so the choices
are plausible: no "femur or heart?" questions.

## What can be practised

- **Structures:** to start, the structures named on study cards (278 cards). These
  are curated, have readable names and map to geometry on each body. A structure is
  left out on a body when:
  - it has no mesh there;
  - its display name is shared with another structure on that body;
  - it is on the label-review exclusion list.
- **Routes:** Heart ↔ lungs, on the bodies the route lists (`reference_ids`).
- **Conditions:** those for which `condition_structures` returns at least two
  structures on the loaded body.
- **No new content:** practice writes no medical text. Prompts reuse catalogue
  names, card text, route node text and condition links.

## Scope of a session

The student picks one scope:

- **Due for review:** the default once anything is due.
- **Whole body.**
- **A body system:** the systems in the anatomy list.
- **A study card's structures.**
- **A saved view:** the structures visible in it.

A session takes due items in the scope first, oldest due first. It then fills up
with new items, at most 3 new per session, so that reviews are not crowded out.

## Mastery and spacing

Each item sits in a box from 0 to 5, a Leitner system. It is simple to explain and
to test, and it is enough for this first version.

| Box | Meaning | Comes back after |
|---|---|---|
| 0 | New | the same session |
| 1 | Learning | 1 day |
| 2 | | 3 days |
| 3 | | 7 days |
| 4 | | 16 days |
| 5 | Mastered | 35 days |

- **Right first time:** the item moves up one box.
- **Wrong:** the item drops to box 1 and returns once more in the same session.
- **Condition cases:** only a full correct answer moves the item up; a partial
  answer keeps the box unchanged.
- **Due items:** an item is due when `last_seen + interval <= today`, counted in
  local calendar days.
- **Progress view:** tints each structure on the body by its best Find/Name box, so
  the student sees regions "light up" as they master them. It is a view only and
  does not change exploration state.

## Feedback and motivation

- **Per session:** a score, the current and best streak, and a summary listing
  items moved up, items to revisit and what is due tomorrow.
- **Across days:** a count of days practised in a row. It is shown, but it never
  blocks or nags.
- **Left out on purpose:** leaderboards, accounts, sounds and timers in the first
  version.

## Storage

- **File:** `user://practice.json`, with `schema_version: 1`. It is written to a
  temp file and then renamed, like preferences.
- **Contents:**
  - `items`: a map from item ID to `{box, last_seen, seen, correct}`;
  - `days_practised`;
  - `last_day`.
- **Failed reads:** if the file cannot be read, the in-memory progress starts empty
  and the file is kept unchanged, like saved views. A notice offers to start fresh
  and keeps a recovery copy.
- **Bodies:** progress follows anatomical IDs, so it carries across reference
  bodies. An item missing on the loaded body is skipped, not reset.
- **Tests:** smoke tests point `path` at a random `user://` file, as the
  saved-view tests do.

## Draft content safeguards

- **Session notice:** every session shows the existing draft-content notice.
- **Draft items:** condition cases and route items carry their own draft label.
- **Reviewed content:** when content reaches `expert_reviewed`, the draft labels on
  those items can go. Practice never sets review status itself.
- **Reporting errors:** a "Report this item" action copies the item ID and body to
  the clipboard for the correction process. It sends nothing.

## Code layout

- `scripts/practice_schedule.gd`: boxes, intervals, due logic and session picking.
  It is pure logic with no scene access, so it is easy to test.
- `scripts/practice_store.gd`: file reading and writing, following
  `viewer_preferences.gd`.
- `scripts/practice_session.gd`: prompts, answer checking and the item pool for a
  body.
- `viewer.gd`: the Practice button, the setup panel, the practice bar, and
  saving/restoring the exploration state.
- `anatomy_model.gd`: reuses `set_related` for target tints. It adds a
  correct/missed/extra tint set for condition cases.

## Tests

- `tests/practice_schedule_smoke.gd`: box moves, intervals, due dates across
  midnight, the new-item cap, and the partial condition answer.
- `tests/practice_store_smoke.gd`: a round trip, plus corrupt and oversize files
  kept unchanged.
- `tests/practice_smoke.gd`:
  - every challenge type runs end to end on the female and male bodies;
  - exploration state is identical before and after (`current_view()`,
    `export_state()`);
  - ambiguous and unmapped structures are excluded;
  - draft labels are present.
- A `tests/capture_practice.gd` screenshot set for each challenge type and the
  progress view, reviewed before the UI is called done.

## Build order

1. Schedule, store, Find it and Name it with multiple choice, and session summary.
2. Progress view and the due-for-review scope.
3. Trace a route.
4. Condition cases with partial credit and draft labels.
5. Typed answers for Name it.

Each step lands with its smoke tests and screenshots before the next starts.

## Initial implementation

Step 1 is in the prototype. Where it differs from or settles the design above:

- **Find it framing:** the camera frames the band of the body the part lies in (head and
  neck, chest and arms, abdomen and pelvis, or legs), not the part, so its place is
  still the question. The layers covering it fade as when exploring; neighbouring
  anatomy stays solid. (Keeping only the part's own tissue solid was tried first: it
  left large organs as the only solid thing on screen.)
- **Find it fallback:** a part is asked as Name it instead when it is smaller than 14
  pixels at that framing, or when fewer than 30% of points on it can be clicked from the
  front, back and both sides. The check projects points of the part and picks through
  them, as a click would. About 270 of the 608 female parts qualify.
- **New-item cap:** the cap of 3 new parts applies only when reviews are due, so a first
  session is 10 new parts. Each session asks about a part once (Find or Name, not both).
- **Retry:** the second try at a wrong answer does not change the schedule.
- **Unreadable progress file:** copied to `practice.json.unreadable`, then progress
  starts again. If the copy fails, nothing is saved that session.
- **Report this item:** not built yet.

## Open questions

- **Name it distractors:** should they use the loaded body's names only, or be
  shared across both bodies?
- **Condition-case score:** should a partial condition answer count towards the
  session score as half a point?
- **Excluded structures:** is the label-review exclusion list worth building now,
  or is the unique-name rule enough until review?
