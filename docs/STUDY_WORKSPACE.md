# Study workspace improvements

Implemented on 2026-10-15 for the private prototype. The original HRA United
female/male references and existing saved libraries retain their identities.

## Study information

Fifteen authored cards cover the heart, its chambers/septum/valves, and the lungs.
Select a covered structure to read a short overview and function, follow related
structures in the current body, or open its primary sources in a browser.
**Source and mesh details** expands the complete technical source record.
Structures without an authored card say so explicitly.

**Read study card** opens the selected card in a larger, selectable text window,
with the current reference, structure name, draft/review status and source addresses.
In expanded anatomy, use **Explore → Read study card**. Page Up/Down scrolls longer
text; Ctrl/Cmd+A selects the reader text. Close or Escape returns to its opening
control, keeping anatomy, camera, histories and the study step intact. The reading
action appears only for an authored card; other references gain no inferred text.

After activating a related-anatomy link, keyboard focus moves to the new card's
reading action, so Enter can open it without finding the control again.


Text and relationships are stored separately from geometry in
[study_content.json](../content/study_content.json). These are private drafts. Assistant source cross-checks are preliminary; human
source review and qualified medical review remain pending. General anatomical explanations do
not establish the completeness of source meshes or supply a validated cutaway.
The source pages are NHLBI / NIH's [heart anatomy](https://www.nhlbi.nih.gov/health/heart/anatomy),
[heart blood flow](https://www.nhlbi.nih.gov/health/heart/blood-flow),
[respiratory system](https://www.nhlbi.nih.gov/health/lungs/respiratory-system) and
[gas exchange](https://www.nhlbi.nih.gov/health/lungs/breathing-benefits).
No source illustrations, videos or substantial text passages are reused.

The earlier packages used `source_checked` labels without the recorded human
check required by [the review model](DATA_MODEL.md#review-evidence). That was an
overstatement. Current records use `draft`, keep both human review stages pending,
and store assistant cross-check metadata separately. Unsupported review promotions
are rejected by the loader. Earlier engineering reports do not establish human review.

## Related conditions

Heart and valve cards now link two initial examples: **Aortic stenosis** and
**Mitral regurgitation**. These are short draft summaries based on
[NHLBI's valve-disease types](https://www.nhlbi.nih.gov/health/heart-valve-diseases/types)
and the heart blood-flow page above. Qualified medical review remains pending.
The associations and reference targets are explicit records in the content file.

Open a condition to read its summary, anatomical location, depiction limits and
sources. Reading or closing the text preserves the current exploration.
**Show affected anatomy** tints every structure the condition names (the valve, its
heart and chamber), selects the valve, frames them from the front and fades the rest of
the body; **Clear** in its banner removes the tint. **Inspect reference anatomy**
reveals the supplied valve using the existing inspection tools. **Return to context** restores body context; **Back** can also
recover an earlier isolated view. Source visibility/displacement edits remain intact.

The supplied meshes are unreviewed reference anatomy. These examples provide no
pathological mesh, narrowing, leakage, leaflet motion or flow simulation. Saved views
retain the ordinary reference-anatomy setup. The loader accepts the implemented
`reference_location_only` capability and rejects unsupported geometry claims.
The separate bone/spinal studies have no inferred condition associations.

## Guided chest exploration

Choose **Guided chest** in either HRA body, or **Explore > Guided chest** in expanded
anatomy. Six steps show chest context, supplied heart parts, separated chamber meshes,
a supplied valve, both lungs, and chest context again. Use Previous/Next while freely
orbiting, selecting and inspecting the supplied geometry.

Next and Previous keep keyboard focus as the step changes, so Enter continues
without repeatedly finding the action. At the last step, focus moves to
**Finish and restore**. Returning to the first step focuses Next when Previous
becomes unavailable. Finishing returns focus to the 3D view.

The chamber layout is a teaching displacement, with blue original-position ghosts.
It is not a pathological model or a validated anatomical cutaway. Each step resets
the temporary teaching edits. **Finish and restore** restores the starting camera,
selection, labels, visibility, displacement, isolation/return context and undo/redo
and navigation histories. A reference switch or saved-view restoration finishes the
guide first. Save a named view before finishing to retain a teaching setup; the
snapshot uses the ordinary inspection format and does not retain guide progress.

The guide remains available when anatomy is expanded. It is disabled for the separate
bone/spinal source studies, which do not supply the required chest geometry.

## Heart-to-lung route

Choose **Heart ↔ lungs**, or **Explore > Heart ↔ lungs route** in expanded anatomy.
The authored sequence visits the vena cava, right heart, pulmonary vessels, lungs,
left heart and aorta before a conceptual return through the body. At the pulmonary
trunk, choose either lung branch. **Previous** retraces the branch you took; at the
branch choice you can try the other lung. Every step links its supporting source.
Following a route button focuses the next available route action. At the two lung
choices, Tab focuses the other branch; Enter follows the focused choice. Previous
keeps focus while retracing steps, or returns it to the forward action at the start.

Source selections are mapped separately to the exact female and male records,
including source names and ontology IDs. A mismatched record disables the route.
Lung surfaces provide context for gas exchange: individual alveoli and their
capillary networks are absent. The complete systemic vessel/tissue route is also
an explicit gap. Mesh interiors and physical continuity remain unverified; this
conceptual sequence draws no simulated flow or anatomical channels.

The route uses NHLBI's blood-flow and gas-exchange pages above, plus Tucker,
Weber and Burns, [*Anatomy, Thorax, Heart Pulmonary Arteries*](https://www.ncbi.nlm.nih.gov/books/NBK534812/)
(StatPearls, updated 2023-07-24) for the two pulmonary arterial branches. All text
and relationships remain drafts with human source and medical review pending.
The loader validates review stages, citations, HTTPS links, graph reachability,
return paths and mapping fields before making the content available.

Like the chest guide, **Finish and restore** recovers the exact starting exploration
and histories. Switching between guide and route restores the previous workspace
before starting the next. Changing reference or restoring a saved view finishes
the route. A saved snapshot retains its anatomy setup, without route progress.

Study-card links, related anatomy/condition links and route citations support Tab
navigation. Press Enter on a source link to open your browser. If the system reports
that it cannot open the browser, the app shows a selectable source address at your
chosen text size. Close or Escape returns focus to the link and preserves the study
step. This handles browser-launch errors; it cannot detect a page that fails after
the browser opens.

## Precise keyboard movement

Focus the 3D view and press **M** to enter Move mode. Press **I/J/K/L** to move
up/left/down/right in the camera plane, or **U/O** toward/away from the camera.
Each deliberate press moves 5 mm; hold **Shift** for 1 mm. Held-key repeat is ignored
so it cannot create an accidental long displacement. **Ctrl/Cmd+Z** reverses one
step; add Shift to redo. Original-position ghosts use the existing visibility control.

**M** or **Escape** leaves Move mode. Camera keys still leave Move mode and preserve
inspection edits. The keys apply only while the 3D view has focus; search and text
fields retain normal input. Movement works in both workspace sizes and every source
reference. These are camera coordinates, separate from body-direction presets.

For pointer movement, focusing another control or switching away from the app
stops the current drag without discarding completed edits. A canceled click does not select anatomy.
Start a fresh drag to continue; Undo reverses each completed gesture independently.
The selected Move setting stays in place.

Visibility and Restore preserve anatomy undo/redo when the requested mesh state
is already present. Restoring a view with the same saved anatomy does so too;
its camera, selection and other viewing controls still restore normally. A real
anatomy change creates an undo step and clears the previous redo branch.

A movement that reaches no new position also keeps Undo/Redo. At the displacement
limit, reverse direction to move back. A partially limited keyboard step reports
its maximum step size. Undo or Redo during a held drag ends that gesture; further
held-button motion leaves anatomy in its restored state. Start a fresh drag to
continue. Move stays selected when the supplied geometry is still available.
Switching Move on or off also ends the held gesture. Release and press again to
start moving anatomy or navigating in the newly chosen mode.
A movement key also ends the held pointer gesture before applying its step. The
completed drag, keyboard step and next fresh drag each have their own Undo step.
A key press at the movement limit ends the drag while preserving Redo.

## Camera zoom

Wheel zoom honors fine scroll amounts where the platform supplies them. Equal
opposite wheel/key steps return to the same distance away from the zoom limits;
pinch keeps the same scale behavior. Zoom changes neither anatomy edits nor their
undo history. Actual mouse/trackpad sensitivity remains part of device trials.

## Finding anatomy

**Ctrl/Cmd+F** focuses anatomy search and selects its current query. It reveals the
explorer panel when hidden and returns from expanded anatomy to the workspace.
**Menu → Find anatomy** and **Explore → Find anatomy** provide the same route; typing in the search box or pressing **Enter** also reveals the explorer.
The details panel keeps its previous visibility. Revealing the explorer uses the
existing panel preference behavior.

**Enter** selects a result and focuses its list for keyboard navigation. **Escape**
from the search field or result list clears the query and shows the hierarchy;
press it again in the empty search field to return focus to 3D. These focus and
layout changes preserve the current anatomy, inspection edits, camera, histories,
Move setting and study step. Result selection retains its existing camera-focus
behavior.

Find is unavailable while a reference opens. The search field stays read-only
until its reference index is available. Dialogs keep their own keyboard input;
Ctrl/Cmd+F inside Saved views searches the saved-view library.

After **Explore supplied group** in Coverage or a successful named-view or **Restore previous quick save** action, keyboard focus returns to the 3D view. Camera keys work immediately.
Escape/cancel keeps focus on the control that opened the dialog. These focus changes
add no inspection edit or undo step.

## Portable saved views

Note-editor Undo/Redo belongs to the selected saved view. Switching views starts
fresh editor history with one cursor at the beginning and no selection, even if
the displayed notes match; their unfinished text remains attached to each view.
Filtering, renaming and saving the same note retain its cursor positions and
editor history, so Undo after Save can create another draft.

In **Saved views**, the search field finds view names, saved notes, unsaved note
drafts, reference names and selected anatomy names/source IDs. Ontology IDs work
with or without their colon. Words can appear in any order and combine these
fields; matching ignores letter case. Current anatomy labels resolve only when
the saved content pack and source geometry match. Older/unavailable views remain
findable by their recorded IDs and retain compatibility errors.

**This reference** narrows results to the reference open behind the library.
It starts off in each new library window. Older views of that reference may still
appear; Restore continues to check compatibility. The count stays in the heading
and compares matches with the whole library. **Ctrl/Cmd+F** focuses search;
**Enter** selects a match without restoring it. **Escape** clears a nonempty
focused search. The clear button removes the query; turn off This reference to
show the whole library.

Filtering keeps note drafts and the current anatomy unchanged. A hidden selection
is cleared rather than replaced by another view. Saving or renaming a view clears
the search when needed to reveal that view. Saving notes refreshes their matches.
Undo delete removes the reference filter when needed to reveal the restored view,
and retains a query that still matches it. Changing search/scope cancels pending
deletion and clears its obsolete confirmation notice.
The dialog keeps its action buttons visible and scrolls content at smaller sizes
or larger text settings.

**Save notes** retains the selected view's draft. **Save all notes** or **Ctrl/Cmd+S**
retains every pending note, including drafts hidden by the search, and keeps the
library open. The note status counts drafts on other views. All notes are saved
together: an invalid note or failed write leaves every draft open. Selection and
the editor cursor stay in place if the selected view still matches the search.
Saving notes preserves a view name you are still typing. Use **Save current view**
or **Rename** to apply that name.
Saving or discarding notes before another action also refreshes search results.

After confirming a deletion, **Undo delete** restores the most recently deleted
view at its previous list position where possible. Its identity, date, snapshot
and saved notes remain intact. Unfinished notes return as an unsaved draft; use
**Save notes** to retain them. Other drafts and the open anatomy stay unchanged.
Undo reveals and selects the restored view, clearing the query or reference scope if needed.

Only the last confirmed deletion is available, and only while this library window
stays open. A failed delete leaves the previous undo available. A failed undo
keeps its recovery record for retry; name/identity conflicts, a full library and
external file changes cannot overwrite existing views. Closing the window drops
this temporary undo record.

In **Saved views**, **Export all views** writes a local JSON file containing named
snapshots and their saved notes. There are no anatomy meshes, accounts or uploads
in this export. Export includes every unfinished note draft without asking to save or discard it,
including drafts hidden by search/reference filters. It writes this window's views
and working notes to a separate JSON copy, leaving the library, drafts and editor
state unchanged. The picker names unfinished notes and suggests a `views-and-drafts`
filename. This works when a newer on-disk library blocks Save. Importing that copy
later keeps changed-note versions as additional compatible views after preview.
Export includes the whole library known to this window, including hidden views.

Export refuses paths that identify the active library or its backup, including
directory/file links and case aliases on case-insensitive directories. A missing
active file stays protected through its directory and filename. Independent copies
with identical contents remain valid export destinations. If a linked path uses
parent (`..`) segments ambiguously, choose the destination folder directly.

**Import views** first previews compatible views, skipped duplicates and incompatible
reference/version data. Name collisions receive a numbered suffix; changed snapshots
with a colliding identity receive a new identity. Reimporting an unchanged view keeps
the local name and avoids another copy. Only compatible views are added, and the
existing library is retained. Damaged files and stale previews cannot partly replace
the library. The format retains the existing 200-view, 32-MiB and 10,000-character
note limits. A failed write preserves the existing library and reports the error.

The import preview opens with its selectable text focused. Page Up/Down scroll;
Ctrl/Cmd+A selects the preview. Enter and Space while reading leave the library
unchanged. Tab reaches Import and Cancel; Escape closes the preview, including
when text is selected. Names containing brackets remain literal text.

Damaged or missing libraries can recover from a valid previous library. Recovery
refuses a stale offer if the main file has changed, and preserves each damaged
original under its own filename. The result names that copy. Older damaged copies
and the valid backup remain available. A healthy loaded library does not offer
recovery. Invalid JSON reports a readable error while keeping the input unchanged.
Malformed UTF-8 and raw NUL bytes in libraries, imports or backups are rejected
before decoding can replace note characters or ignore trailing bytes. The known
library and original file stay intact; explicit recovery still preserves the exact
damaged copy. Valid Unicode, emoji, combining text and UTF-8 BOM files remain supported.


## Opening and switching references

After a reference is open, **Cancel opening** is available during a replacement
in both workspace sizes. It keeps the current anatomy, camera, labels, inspection
edits and histories. Guide/route controls pause while loading and resume at the
same step if opening is canceled or fails. A completed switch finishes the study
and restores its original viewing controls. Canceling a different-reference saved
view also retains the current study.

Canceling may wait for the current reading step to finish before controls resume.
Closing the application during opening also collects its pending read and releases
staged geometry. The current read may finish before the process closes.
The button then disappears and keyboard focus returns to the anatomy view. The
last completed reference remains the startup choice. Completing a later reference
switch still works normally.

## Viewing preferences

**Menu > Preferences** offers 100%, 115% and 130% text, plus a reset action. The
header wraps at smaller window sizes. Panel visibility, 3D resolution, selection/local
labels and label density are saved locally in `user://preferences.json`.
Anatomy snapshots keep their own label settings; restoring a view does not replace
the stored device defaults. Damaged preferences fall back to defaults. QA uses
disposable preference paths and does not read or alter the user's preferences.

While the anatomy is still, the viewer reuses its last 3D frame. Camera movement,
selection, inspection edits and display changes request a fresh frame. This reduces
repeated rendering while reading and retains the selected scene resolution.
[Idle-render verification](audit/IDLE_RENDER_VERIFICATION.md) records pixel comparisons
and draw counts. Battery life and representative-laptop performance remain unmeasured.
Anatomy labels also reuse stable positions while you read, avoiding repeated
surface queries until their scene or layout inputs change.
[Label-reuse verification](audit/LABEL_REUSE_VERIFICATION.md) records the idle
measurement, placement comparisons and first-hit checks.

Normal desktop launches also remember the windowed client size and maximized state
on a clean close, in `user://window-state.json`. Reopening centers the window on the
current display and bounds the saved size to its usable area while retaining the
app's minimum size. Returning from maximized mode keeps the preceding windowed
dimensions. Window layout is independent of anatomy snapshots and portable views.
Scripted QA and headless runs ignore this desktop file. Invalid layout settings
fall back to the current default layout; malformed viewing-preference JSON also
recovers without a parser error.

A normal close also saves the last successfully loaded reference in
`user://reference-state.json`. Reopening starts that reference at its default
anatomy view. Camera, inspection edits and notes remain in named saved views.
The window title identifies the loaded reference. Failed switches do not replace
the remembered choice, and canceling an unsaved-note close saves neither startup
reference nor window layout.

Startup matches both the installed reference ID and source fingerprint. A removed,
changed or unreadable choice falls back to the female reference with a status
message. If its asset cannot load, startup also tries the female reference. Loading
alone does not rewrite the startup file; an accepted normal close saves the last
completed load. Scripted QA and headless runs ignore this file.

Text sizing and keyboard manipulation improve access; assistive-technology and
human accessibility acceptance remain open.

Text fields, lists and selectable information use teal focus outlines. Text
selection has a dark teal highlight, and unavailable buttons/links retain muted,
readable labels. Focusing an anatomy list reveals its selected structure after
layout or text-size changes without changing the selection, camera or edits.
The note editor follows the same dark palette as the other text fields.

Keyboard help and **Sources** use bounded, scrollable windows. Their text follows
the selected size and can be selected for copying. Tab changes focus; Page Up/Down
scrolls focused text, and Escape closes the window. Sources also lists the authored
study-text references and remains available while the first body is loading.

## Added anatomy studies

The reference selector adds four independent HRA v1.2 source studies:

| Study | Source meshes | Source triangles |
|---|---:|---:|
| Female spinal cord | 29 | 288,912 |
| Female vertebrae | 25 | 426,468 |
| Male spinal cord | 30 | 16,358 |
| Male vertebrae | 24 | 320,442 |

All 108 source meshes retain their geometry, source indices and coordinates, with
exact picking, isolation/return, movement/restoration, saved views and source credits.
They are not registered to the United bodies or to one another. Each study has its
own coverage record. Body-direction presets are disabled until their reference frames
have independent evidence. Picking resources use a documented 100× numeric scale
with an inverse collision transform, avoiding small-triangle ray tolerances while
leaving display geometry in its original metre frame. Every source triangle is
retained; sampled reconstructed vertices differ by at most about 0.061 micrometre.
Very thin or covered silhouettes retain the ordinary corner Actions fallback when
the bounded label search cannot establish a surface hit.

`VH_F_lumbar_vertebra_6` remains an explicitly unlabelled source record with its
original name and missing ontology. No variant/error interpretation is assigned.
Full rib-cage/skull/muscle coverage and medical review remain open.

To reproduce the optional studies before preparing geometry:

```sh
python3 tools/fetch_assets.py --manifest content/spinal_source_manifest.json
python3 tools/build_spinal_studies.py
godot --headless --path . --script tools/prepare_assets.gd
```

Original URLs, byte counts and SHA-256 hashes are pinned in the manifest. The builder
rejects changed sources and unestablished node transforms. The original candidate
inspection remains in [HRA_SPINAL_CANDIDATES.md](audit/HRA_SPINAL_CANDIDATES.md).

## Verification

Run the existing checks in [PROTOTYPE.md](PROTOTYPE.md), plus:

```sh
python3 -m unittest discover -s tests -v
godot --headless --path . --script tests/portable_views_smoke.gd
godot --headless --path . --script tests/study_workspace_smoke.gd
godot --headless --path . --script tests/spinal_picking_smoke.gd
godot --headless --path . --script tests/study_content_smoke.gd
godot --headless --path . --script tests/circulation_route_smoke.gd
godot --headless --path . --script tests/keyboard_movement_smoke.gd
godot --headless --path . --script tests/camera_zoom_smoke.gd
godot --headless --path . --script tests/zoom_workspace_smoke.gd
godot --headless --path . --script tests/coverage_keyboard_smoke.gd
godot --headless --path . --script tests/study_navigation_smoke.gd
godot --headless --path . --script tests/source_fallback_smoke.gd
godot --headless --path . --script tests/study_reader_smoke.gd
godot --headless --path . --script tests/exploration_return_smoke.gd
godot --headless --path . --script tests/saved_views_utf8_smoke.gd
godot --headless --path . --script tests/draft_export_smoke.gd
godot --headless --path . --script tests/draft_export_limits_smoke.gd
godot --headless --path . --script tests/import_preview_smoke.gd
godot --headless --path . --script tests/unchanged_edits_smoke.gd
godot --headless --path . --script tests/movement_history_smoke.gd
godot --headless --path . --script tests/move_mode_smoke.gd
godot --headless --path . --script tests/nudge_gesture_smoke.gd
godot --headless --path . --script tests/pointer_interruption_smoke.gd
godot --headless --path . --script tests/pointer_workspace_smoke.gd
godot --headless --path . --script tests/information_dialog_smoke.gd
godot --headless --path . --script tests/window_state_smoke.gd
godot --headless --path . --script tests/saved_views_filter_smoke.gd
godot --headless --path . --script tests/saved_view_context_smoke.gd
godot --headless --path . --script tests/saved_views_recovery_smoke.gd
godot --headless --path . --script tests/saved_views_undo_smoke.gd
godot --headless --path . --script tests/export_safeguards_smoke.gd
godot --headless --path . --script tests/find_anatomy_smoke.gd
godot --headless --path . --script tests/reference_state_smoke.gd
godot --headless --path . --script tests/reference_startup_smoke.gd
godot --headless --path . --script tests/loading_cancel_smoke.gd
```

The workspace check exercises real geometry in both bodies and all four spinal studies,
guide restoration, card mappings, text sizing, preference wiring, coverage and import
preview. Running it with a desktop display also captures the new screens under
`/tmp/medicine-improvements/` (create that directory first). The precision check exercises actual physics rays and first-hit labels, comparing
reconstructed collision vertices with source mesh faces. The exported runtime checks
portable views/notes, preferences and reversible guide state in disposable files.
Device trials and qualified medical review remain separate from scripted verification.
[Verification and current private packages](audit/LABEL_REUSE_VERIFICATION.md)
retain exact build identities, native Windows evidence, saved-view recovery/search/draft
and deletion-undo checks, study-preserving cancellation and normal-launch reference/window restoration observations. [Draft content verification](audit/DRAFT_CONTENT_VERIFICATION.md)
records the learning-content review-stage correction and valve-reference checks.
