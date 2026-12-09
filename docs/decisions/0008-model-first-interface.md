# ADR 0008 — Model-first interface

- **Date:** 2026-12-09
- **Status:** accepted
- **Deciders:** project owner

## Context
The desktop workspace showed about thirty controls at once: ten buttons across the
top, an always-open anatomy tree with three more buttons beneath it, a right panel of
roughly twenty controls, and a second toolbar along the bottom. Every control was a
bordered box. The 3D anatomy got a little over half the window. The owner judged the
app far too complicated to use and asked for the look, UX and UI to be rebuilt from
the ground up, with every piece of content kept.

The rebuild had to keep every feature, the medical content and its draft-status
notices, saved-view compatibility, keyboard and accessibility routes, and the
headless smoke suite, which drives the viewer through its widgets.

## Decision
Make the 3D model the main surface and show other controls only when they apply.

- **Top bar:** name, Browse, one search box, reference body, Study and Menu.
  - Study holds Guided chest, Heart ↔ lungs, Show chest, Peel away skin and Prepared
    cut-aways.
  - Menu holds the panel switches, Find, Saved views, Screenshot, Coverage, Sources,
    Keyboard controls, Preferences and 3D resolution.
- **Anatomy list:** body systems, the paged record list and search results move to a left
  panel that starts hidden. Browse, typing a search, Enter or Ctrl/Cmd+F opens it.
- **Structure panel:** the name, study text, Read study card, then the selection
  actions (Focus, Inspect alone, Hide, Fade, Show). Below them come related
  structures, sources and conditions, then the supplied parts. The actions appear
  only while something is selected. Less frequent tools fold under "Show more
  options": restore and copy the selection, labels, original positions, cut-away
  and source details. The draft-content notice and source credit stay visible at
  the end.
- **3D view:** Whole body, Back and Forward float at the top left. Move, Undo, Redo
  and Restore all float at the bottom left, clear of Camera views. A one-line status
  bar sits below the view. Guides, loading and Inspect alone show as banners above
  the view only while they are active.
- **Visual language:** one dark surface family and one teal accent. Panels and bars
  are flat and divided by hairlines. Buttons are unbordered: quiet filled shapes,
  ghost buttons in bars, and an accent fill only for the main action (Read study
  card, Return to context).

The viewer keeps the same widget objects, actions and state. Only their arrangement,
grouping and styling changed. The stored `explorer` preference now defaults to
hidden; files that already exist keep their value.

## Consequences
- Positive: about a dozen controls are visible by default instead of about thirty,
  and the 3D view gets roughly 75% of a 1440 × 900 window.
- Positive: features, content, saved views, preferences and keyboard routes are
  unchanged, and the smoke suite still drives the same widgets.
- Negative / trade-offs: study tools and some settings now take one more click (the
  Study popup or "Show more options"). The hierarchy is no longer visible from the
  start, so people who browsed by system must press Browse.
- Follow-ups: try the layout with private testers (`docs/PRIVATE_TRIAL_GUIDE.md`),
  especially whether Browse and Study are easy to find. The wireframes in
  `docs/design/` predate this layout.

## Options considered
1. **Model-first (chosen):** full-width model, one search box, actions that
   appear only when relevant, advanced tools folded away. Simplest default screen.
2. **Two-panel classic:** keep a fixed list and info panel and remove about
   two-thirds of the controls. Familiar to atlas users, but the side panels still
   take the space and the screen still looks busy.
3. **Study-led home screen:** a topic and tour launcher in front of the viewer.
   Friendly on first use, but it adds a screen and goes against ADR 0005's
   continuous body context.
