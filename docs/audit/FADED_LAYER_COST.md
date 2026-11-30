# Faded layers: where the chest orbit's frame time goes

Date: 2026-11-29. Assistant engineering check on one Windows host. These are diagnostic
measurements, not a sustained profile.

## Question

In the [sustained 1080p measurements](CURRENT_PERFORMANCE_VERIFICATION.md) of build
`853a6bb`, the complete male body's chest orbit averages 39.3–41.5 FPS. Every other
chest orbit runs at about 60. Those measurements did not show whether geometry,
overdraw, labels or fading costs the most.

## Method

A development run of the app at a 1920 × 1080 window, with vsync off. It set up the
profiler's chest scene: heart selected, skin hidden, lungs faded, local labels on. GPU
and CPU time came from the 3D viewport's render-time counters.

Other applications were busy during the checks, so absolute numbers moved by up to a
third between runs. Each comparison below was therefore made inside one run, and the
final one alternates the two settings eight times.

## Findings

Selecting the heart fades every muscle, bone, ligament and cartilage in front of it
(the selection reveal). On the complete body that is 758 meshes, drawn see-through at
14% opacity over the heart. Results inside one run, complete body:

| Variant | GPU ms per frame |
| --- | ---: |
| Chest scene as profiled | 13.8 |
| Labels off | 13.6 |
| Lungs opaque | 14.0 |
| Selection reveal off (those 758 layers drawn opaque) | 9.4 |
| Those 758 layers hidden | 5.2 |
| 3D view at 50% resolution | 7.4 |

The cost scales with pixels and comes from the stacked see-through layers; labels and
the faded lungs barely matter. The faded meshes already skip their back faces.

What each faded fragment costs (complete body, one run):

| Lighting of faded layers | GPU ms | Pixels changed by more than 10 levels |
| --- | ---: | ---: |
| Per pixel (before) | 14.5 | — |
| Per vertex | 11.1 | 1.3% |
| Specular and rim off | 11.6 | 1.0% |
| Unshaded | 8.5 | 8.7% |

Unshaded is fastest, but it flattens the faded muscle. Per-vertex lighting looks the
same at 14% opacity: on the female chest, 0.08% of pixels change by more than 10 levels.

## Change

Faded parts are now lit at their vertices instead of per pixel (`AnatomyModel.refresh_appearance`).
Opaque parts are unchanged.

An interleaved A/B in the chest scene (eight alternations of 3 seconds each, median GPU
time per frame):

| Body | Per pixel (ms) | Per vertex (ms) | Saving |
| --- | ---: | ---: | ---: |
| Complete male | 15.4 | 13.3 | 14% |
| Female | 9.1 | 7.3 | 19% |
| Male | 6.3 | 4.7 | 26% |

## Breasts over the heart

The same captures showed that the female chest view left both breasts opaque in front
of the heart. The breasts come from the HRA mammary-gland models and were classed as
gland tissue, so the selection reveal never faded them.

They now have their own illustrative tissue class, "breast", with the same colour as
before. Like the skin, the breasts fade for any selection beneath them. Selecting part
of a breast keeps the rest of the breast in view. Captures from the front, both
quarters and the side show the heart unobstructed.

## Limits

- These are development-run diagnostics. The exported build `05004ce` was then
  profiled at 1080p ([current observations](CURRENT_PERFORMANCE_VERIFICATION.md)). In a
  run with every sample focused, the complete body's chest orbit averages 53.1–53.5 FPS,
  against 39.3–41.5 FPS before.
- The complete body's whole-body orbit (51–53 FPS) has no faded layers. Its frame time
  is dominated by about 2,280 draw calls, and this change does not address it. A later
  [shared-material change](SHARED_MATERIALS.md) does.
- The visual comparison is numerical and by eye, not a review.
