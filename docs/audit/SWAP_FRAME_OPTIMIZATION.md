# Reference swap frame

Switching references ends with one frame that retires the old body and opens the new
one. On 2026-12-03 that frame was the longest of a switch on every whole-body
reference. Development timing split it as follows (milliseconds, editor build at
1600 × 1000; the release template is faster):

| Step in the swap frame | Female / male | Complete male |
|---|---:|---:|
| Free the previous body | 115–235 | 117–220 |
| Build the search index | 35–60 | 89 |
| Classify mesh tissues | 37–39 | 123 |
| Build the structure tree | 17–36 | 53 |
| Select or show whole body | 19–39 | 37–39 |
| Next frame drawn | 36–75 | 69–96 |

Detaching the old body took only 4–9 ms; freeing its meshes, materials and picking
shapes took the rest.

## Changes

- The model detaches the replaced body and frees its nodes, children first, within
  4 ms per frame (`retire` in `scripts/anatomy_model.gd`). In development a whole body
  is gone in 22–43 frames with no orphan nodes. Leaving the tree, the model frees
  anything still queued. A canceled staged load is still freed at once.
- Tissue classes are computed from the concept records on a worker thread while the
  body loads (`TissueAppearance.fill_tissues`); the swap waits for it only if needed.
- The search index is built in 3 ms steps while the body loads and kept per reference,
  so returning to a reference reuses it (`AnatomySearch.begin`/`advance`).
- The structure tree creates rows below the first open level when their branch opens
  or a selection needs the row. A closed branch keeps one placeholder row for its
  expand arrow. This also speeds clearing a search.

## Release measurements

Same host as earlier loading work: Ryzen 5 PRO 6650U, Radeon graphics, Windows 11,
Godot 4.7.2 release template, 1440 × 900 window, one repetition per run, two runs
each. The baseline is build `2f22259`. The candidate is the same source with this
change, built from the working tree on top of `5a4f73d`. The maximum process gap and
the count of frames over 100 ms, per run:

| Load | Baseline | Candidate |
|---|---|---|
| Female (first load, no previous body) | 355 / 5, 318 / 6 | 308 / 3, 314 / 3 |
| Male (replaces female) | 253 / 1, 236 / 2 | 100 / 0, 142 / 1 |
| Complete male (replaces male) | 343 / 3, 337 / 3 | 160 / 2, 246 / 2 |
| Bone study (replaces complete male) | 200 / 1, 216 / 1 | 45 / 0, 45 / 0 |
| Spinal studies | 22–60 / 0 | 23–60 / 0 |

Raw files: [baseline 1](swap-frame-baseline-1-profile.json),
[baseline 2](swap-frame-baseline-2-profile.json),
[candidate 1](swap-frame-candidate-1-profile.json),
[candidate 2](swap-frame-candidate-2-profile.json).

Orbit cadence is unchanged: 59.9 fps for every HRA and study scene in the second
candidate run. The first candidate run measured the complete male whole-body orbit at
50.8 fps, with slow frames spread evenly through the sample rather than after the
swap. The repeat measured 59.9 fps. That scene runs close to the 60 fps limit in
both builds.

The first female load still has two frames near 300 ms. In development they follow
the two largest picking shapes (280,500 and 373,649 triangles), which the engine sets
up in one piece each. In the editor build, assigning each shape to its node once
costs a further 230–300 ms. Release builds compile that path out. Splitting large
picking shapes across batches would need a new prepared-picking format; that is not
part of this change.

The profiler sample loop now stops on the same frame timestamp it reports. The first
baseline run stopped one sample at 4.999954 s and failed validation.

## Picking pieces (2026-12-06)

The two remaining 300 ms frames came from setting up the two largest picking shapes.
Picking data now uses a new prepared format (manifest schema 2):

- Any source mesh over 40,000 triangles is split into whole-triangle pieces of at
  most 40,000, in source order. Each piece is its own shape under the mesh's one
  picking body.
- The pieces load in separate groups, still at most 80,000 triangles and 32 entries
  per group.
- Each group entry records how many pieces its mesh has. Loading rejects a missing or
  surplus piece, and joined pieces must give back the exact source faces.
- Nothing is simplified. Older schema-1 picking data is re-prepared automatically:
  `tools/prepare_assets.gd` took 40 s for every reference on this host. The female
  body now loads in 82 picking groups instead of 75.

Release measurements used the same host and settings as above. The candidate is the
working tree on top of `d1874a3`. Each cell is the maximum process gap in ms and the
number of frames over 100 ms:

| Load | Swap-frame candidate | Picking pieces |
|---|---|---|
| Female (first load, no previous body) | 308 / 3, 314 / 3 | 94 / 0, 64 / 0 |
| Male (replaces female) | 100 / 0, 142 / 1 | 72 / 0, 70 / 0 |
| Complete male (replaces male) | 160 / 2, 246 / 2 | 146 / 1, 141 / 1 |
| Bone study and spinal studies | 22–60 / 0 | 22–60 / 0 |

The female load's wall time fell from 4.57 s to 4.27 and 4.23 s. Every HRA, bone and
spinal orbit holds 59.9 fps. The complete male body's whole-body orbit measured 56.2
and 59.9 fps, against 50.8 in the earlier first run.

Raw files: [run 1](picking-pieces-1-profile.json), [run 2](picking-pieces-2-profile.json).
The complete male body still has one frame of about 140 ms in its load. Its largest
picking piece is now at most 40,000 triangles, so the frame is probably the swap frame
measured above; this round did not time it.
