# Current native performance observations

The exact `853a6bb` private Windows archive completed all 57 one-minute samples at
actual 1920 × 1080: nineteen workloads across eight references, repeated three times.
Checked 2026-11-29. **Window focus held throughout every sample.** Power was on AC.
The run started after the PC had no keyboard or mouse input for 21 minutes and total
CPU stayed below 12% for 3 minutes. Background work and thermal state during the run
were not observed or controlled, so this is a complete measurement, not a controlled
foreground trial.

Build `853a6bb` changes geometry only, compared with the previously measured `22e9943`:

- [Skin correction](SKIN_CONFORM.md): parts that pushed through the skin moved back
  under it, on all three bodies.
- [Vertex normals](HRA_SUPPLEMENTS.md): the CT-traced parts of the two HRA bodies now
  have normals.
- [Muscle lift](MUSCLE_OVER_BONE.md): chest-wall muscles lifted clear of the ribs.

Draw calls and visible meshes are the same as for `22e9943` in every scene.

The Windows ZIP is 670,412,447 bytes, SHA-256
`5975d20ae8ac767fff591ad4873213776884ccddc71194b6a22bb5abc26e4f0b`. The same archive
passes [native headless QA](windows-qa-853a6bb/report.json).

## Observed results

| Measurement | Recorded result |
| --- | --- |
| Completed samples / reference loads | 57 / 24 |
| Retained rendered intervals / measured duration | 199,503 / 3,420.53 seconds |
| Fully focused samples | 57 of 57 |
| Average frame-cadence FPS, 17 of 19 workloads | 56.8–59.9 (59.7–59.9 in repetitions 2 and 3) |
| Complete male body, whole-body orbit | 50.2–52.8 FPS; p95 20.3–23.8 ms |
| Complete male body, chest orbit with faded lungs and labels | 39.3–41.5 FPS; p95 40.1–42.6 ms |
| Intervals above 33.33 ms | 1,109: 1,043 in the complete body's chest orbit, 34 and 20 in the female and male chest orbits, 11 in the complete body's whole-body orbit, 1 elsewhere |
| Intervals above 100 ms | 1 |
| Largest rendered interval | 255.68 ms (female vertebrae study, isolated orbit, repetition 2) |
| Largest reference load (wall time) | 5.99 seconds (complete male body) |
| Largest process gap while loading | 398.84 ms |
| Observed peak process working set | 2,661,281,792 bytes |
| Maximum sampled private memory | 2,876,612,608 bytes |

**Compared with `22e9943`:**

- Repetitions 2 and 3 agree with `22e9943` within about 1 FPS in every workload.
- Repetition 1 was slower in the heaviest scenes: 56.8–59.3 FPS for the female and
  male whole-body and chest orbits, and 50.2 and 39.3 FPS for the complete body. The
  data does not establish why. The same draw calls in later repetitions ran at full
  rate, which points to host conditions rather than the geometry.
- The complete body's chest orbit drops about 14% of intervals past 33.33 ms, against
  9% before. Its averages differ by less than the repeat-to-repeat spread.

The complete male body (3476 BodyParts3D structures) is still the slowest reference.
These measurements alone do not establish whether geometry, overdraw, labels or fading
costs the most. All samples and outliers remain in the raw report.

A later [diagnostic](FADED_LAYER_COST.md) found that the chest orbit's frame time goes
mostly to the 758 see-through layers the heart selection fades. Faded parts are now lit
per vertex, which saves 14–26% of GPU time in the chest scene in development runs. No
sustained profile of an exported build with that change exists yet.

The host reports Windows 11 Home build 26300, Ryzen 5 PRO 6650U, AMD Radeon Graphics
(driver 32.0.21037.3009) and 15,859,003,392 bytes of physical RAM, with the Balanced
power scheme. Per-workload ranges, percentiles, loading stages and source geometry
fingerprints are in the [generated observations](WINDOWS_853A6BB_SUSTAINED.md).
These are frame-callback cadence and process-memory observations; they do not
measure GPU execution or presentation latency, or establish minimum hardware.

## Discarded first attempt

An earlier run of the same archive, from 02:00 UTC on 2026-11-29, also passed
validation, but it measured the host rather than the build:

- A stuck `javac.exe` started by another application held about one CPU core
  throughout the run. On this laptop chip, the CPU and GPU share one power budget.
- Frame rates fell to 7.4–59.9 FPS, with the same draw calls.
- An unchanged reference, the bones study, also slowed, from 59.9 to 49.7 FPS.

The process was ended and the run repeated. The discarded raw report's hash is in the
[derived scope checks](853a6bb-sustained-validation.json); its data is not kept in the
repository.

## Validation and evidence

The native process exits with code 0. Its complete workload plan, repetitions,
reference hashes, raw interval arithmetic/percentiles, exact viewport configuration,
content pack and pinned runtime engine pass independent validation. Its marked
temporary folder is removed.

- [Raw measurements](853a6bb-sustained-profile.json).
- [Exact-artifact native report](853a6bb-sustained-profile-qa.json) and
  [attempt record](853a6bb-sustained-profile-attempt.json).
- [Runtime](853a6bb-sustained-profile-runtime.log.txt) and
  [engine](853a6bb-sustained-profile-engine.log.txt) logs.
- [Derived scope checks](853a6bb-sustained-validation.json).
- [Evidence hashes](853a6bb-sustained-evidence.json).
- [All 102 Python checks](853a6bb-sustained-python.log.txt).

## Historical evidence

The earlier measurements are kept unchanged:

- The `22e9943` measurement: 57 samples, all focused, 200,407 intervals.
  [Generated observations](WINDOWS_22E9943_SUSTAINED.md), with its `22e9943-sustained-*`
  files and [native QA](windows-qa-22e9943/report.json).
  - Seventeen workloads averaged 59.6–59.9 FPS.
  - The complete male body's whole-body and chest orbits averaged 52.9–54.0 and
    41.3–41.6 FPS.
  - No interval went past 100 ms.
  - The same commit fixed the profiler's plan for the complete body.
- The `c86cfba` observation: 48 samples, sixteen workloads, 18 of 48 focused.
  [Historical evidence](WINDOWS_CURRENT_SUSTAINED.md), with its `current-sustained-*`
  files.

## Acceptance still required

Follow the [performance protocol](../PERFORMANCE_PROTOCOL.md) for controlled
foreground trials, representative Windows/Mac devices, additional label densities,
moved-organ overlays, saved-view transitions and agreed loading/memory budgets.
The current observation cannot substitute for those requirements.

Mac execution is still untested. Actual device trials, qualified content review,
scope/rights and release decisions remain open in the
[production checkpoint](../PRODUCTION_READINESS.md).
