# Shared materials: the complete body's whole-body orbit

Date: 2026-11-29. Assistant engineering check on one Windows host. These are diagnostic
measurements, not a sustained profile.

## Question

In the [sustained 1080p measurements](CURRENT_PERFORMANCE_VERIFICATION.md) of build
`05004ce`, the complete male body's whole-body orbit averages 51.2–53.2 FPS. Every
other whole-body orbit runs at about 60. That scene has no faded layers, so the
[faded-layer change](FADED_LAYER_COST.md) did not address it.

## Method

A development run of the app at a 1920 × 1080 window, with vsync off, in the
profiler's whole-body scene (labels on at density 8). GPU and render-thread CPU time
came from the 3D viewport's render-time counters. Comparisons were made inside one run.

## Findings

The complete body draws 2,228 parts in about 2,280 draw calls. Every part had its own
material, though the parts share only a few dozen distinct appearances. Results inside
one run:

| Variant | Frame ms | Render CPU ms | GPU ms |
| --- | ---: | ---: | ---: |
| Whole-body scene as profiled | 18.4 | 16.9 | 16.5 |
| Labels off | 16.9 | 15.5 | 15.3 |
| 3D view at 50% resolution | 18.5 | 16.7 | 16.6 |
| Half the parts hidden | 8.1 | 4.4 | 7.0 |
| Parts that look the same share one material (28 materials) | 13.8 | 6.0 | 12.7 |

Halving the resolution changes nothing, so the scene is not limited by pixels. The
renderer rebinding material state for every part was most of the frame. The GPU
figure follows the CPU, because it is measured over the same submission.

## Change

`AnatomyModel.refresh_appearance` still sets up a material per part, but draws each
part with a shared material for its appearance (`shared_material`). The shared
materials are cached by every property the viewer sets or reads from the source
model, and a cached material is never changed. Selection, fading and highlights work
as before. A smoke test checks that the selected part draws highlighted, and that
parts which look the same share materials.

Captures of the female and complete male bodies, in the whole-body and chest scenes,
are identical before and after the change, apart from one pixel in 2,073,600 in one
capture.

An interleaved A/B (eight alternations of 3 seconds each, median per arm):

| Body and scene | Per part: frame / render CPU (ms) | Shared: frame / render CPU (ms) |
| --- | ---: | ---: |
| Complete male, whole body | 18.3 / 16.9 | 13.0 / 5.5 |
| Complete male, chest | 11.4 / 3.5 | 11.7 / 2.6 |
| Female, whole body | 9.4 / 3.3 | 9.4 / 2.0 |
| Female, chest | 7.7 / 1.5 | 7.6 / 1.1 |
| Male, whole body | 7.6 / 3.0 | 7.6 / 1.9 |
| Male, chest | 6.5 / 1.5 | 6.4 / 1.1 |

The complete body's whole-body frame falls by about 29%. The other scenes are limited
by the GPU and keep their frame time, with less CPU work.

## Limits

- These are development-run diagnostics. The exported build `188508d` was then
  profiled at 1080p ([current observations](CURRENT_PERFORMANCE_VERIFICATION.md)), with
  every sample focused: the complete body's whole-body orbit averages 57.7–57.9 FPS,
  against 51.2–53.2 FPS for `05004ce`.
- Draw calls are unchanged: each part is still drawn separately, so it stays pickable,
  movable and fadeable on its own.
- The visual comparison is numerical, not a review.
