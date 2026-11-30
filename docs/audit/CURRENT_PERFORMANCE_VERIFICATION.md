# Current native performance observations

The exact `188508d` private Windows archive completed all 57 one-minute samples at
actual 1920 × 1080: nineteen workloads across eight references, repeated three times.
Checked 2026-11-29. **Window focus held throughout every sample.** Power was on AC.
The run started after the PC had no keyboard or mouse input for 372 minutes and total
CPU stayed below 12% for 3 minutes. Background work and thermal state during the run
were not observed or controlled, so this is a complete measurement, not a controlled
foreground trial.

Build `188508d` draws parts that look the same with one shared material, instead of a
material per part. The [shared-material diagnostic](SHARED_MATERIALS.md) explains the
change. Geometry, content and appearance are those of `05004ce`. The Windows ZIP is
670,413,081 bytes, SHA-256 `66c7c5f37cd9a24a011f8b0373d55b8c3a665ae8c57cea0e373a20972359fb03`.
The same archive passes [native headless QA](windows-qa-188508d/report.json).

## Build 188508d

| Measurement | Recorded result |
| --- | --- |
| Completed samples / reference loads | 57 / 24 |
| Retained rendered intervals / measured duration | 203,196 / 3,420.46 seconds |
| Fully focused samples | 57 of 57 |
| Complete male body, whole-body orbit | 57.7–57.9 FPS; p95 19.1–19.2 ms |
| Complete male body, chest orbit with faded lungs and labels | 52.1–53.5 FPS; p95 34.0–34.9 ms; 5.5–6.5% of intervals over 33.33 ms |
| Every other workload | 59.7–59.9 FPS |
| Intervals above 33.33 ms | 580: 569 in the complete body's chest orbit, 7 and 2 in the male and female chest orbits, 1 each in the complete body's whole-body and isolated orbits |
| Intervals above 100 ms | 1: 267.99 ms in the complete body's isolated orbit, repetition 3, which still averaged 59.7 FPS; its cause was not observed |
| Largest reference load (wall time) | 5.85 seconds (complete male body) |
| Largest process gap while loading | 343.84 ms |
| Observed peak process working set | 2,650,112,000 bytes |
| Maximum sampled private memory | 2,869,141,504 bytes |

**Compared with `05004ce` (second run, also all samples focused):**

- The complete body's whole-body orbit rose from 51.2–53.2 to 57.7–57.9 FPS, with p95
  frame time down from 20.6–23.2 ms to 19.1–19.2 ms.
- The complete body's chest orbit is limited by the GPU, not by material changes, and
  measured 52.1–53.5 FPS against 53.1–53.5 before.
- Every other workload stayed at 59.7–59.9 FPS.

Per-workload ranges, percentiles, loading stages and source geometry fingerprints are
in the [generated observations](WINDOWS_188508D_SUSTAINED.md). Evidence:

- [Raw measurements](188508d-sustained-profile.json).
- [Exact-artifact native report](188508d-sustained-profile-qa.json) and
  [attempt record](188508d-sustained-profile-attempt.json).
- [Runtime](188508d-sustained-profile-runtime.log.txt) and
  [engine](188508d-sustained-profile-engine.log.txt) logs.
- [Derived scope checks](188508d-sustained-validation.json).
- [Evidence hashes](188508d-sustained-evidence.json).
- [All 102 Python checks](188508d-sustained-python.log.txt).

## Build 05004ce: the previous build

Build `05004ce` lights faded parts per vertex instead of per pixel, and fades the
female body's breasts over a selection beneath them. The [faded-layer diagnostic](FADED_LAYER_COST.md)
explains both changes. Geometry and content are those of `853a6bb`. The Windows ZIP is
670,412,054 bytes, SHA-256 `4aead181a2dbb5ee059e1a4cb8d844614e0666981cadaa4689ce5ace40fa6ec8`.
The same archive passes [native headless QA](windows-qa-05004ce/report.json).

### Second run: every sample focused

That run started after the PC had no keyboard or mouse input for 200 minutes.

| Measurement | Recorded result |
| --- | --- |
| Completed samples / reference loads | 57 / 24 |
| Retained rendered intervals / measured duration | 202,268 / 3,420.51 seconds |
| Fully focused samples | 57 of 57 |
| Complete male body, chest orbit with faded lungs and labels | 53.1–53.5 FPS; p95 33.6–34.2 ms; 5.1–6.1% of intervals over 33.33 ms |
| Complete male body, whole-body orbit | 51.2–53.2 FPS; p95 20.6–23.2 ms |
| Every other workload | 59.8–59.9 FPS |
| Intervals above 33.33 ms | 554: 543 in the complete body's chest orbit, 6 in its whole-body orbit, 4 and 1 in the male and female chest orbits |
| Intervals above 100 ms | 0 |
| Largest rendered interval | 53.28 ms |
| Largest reference load (wall time) | 5.94 seconds (complete male body) |
| Largest process gap while loading | 384.66 ms |
| Observed peak process working set | 2,656,317,440 bytes |
| Maximum sampled private memory | 2,873,090,048 bytes |

**Compared with `853a6bb` (also all samples focused):**

- The complete body's chest orbit rose from 39.3–41.5 to 53.1–53.5 FPS. Its intervals
  over 33.33 ms fell from about 14% to 5–6%.
- The female and male chest orbits held 59.9 FPS, with p95 frame time down from
  23.0–25.0 ms to 19.5–20.9 ms.
- The complete body's whole-body orbit has no faded layers. It measured 51.2–53.2 FPS,
  against 50.2–52.8 before, within the repeat-to-repeat spread.
- No interval went past 100 ms, against one before.

Per-workload ranges, percentiles, loading stages and source geometry fingerprints are
in the [generated observations](WINDOWS_05004CE_RERUN_SUSTAINED.md). Evidence:

- [Raw measurements](05004ce-rerun-sustained-profile.json).
- [Exact-artifact native report](05004ce-rerun-sustained-profile-qa.json) and
  [attempt record](05004ce-rerun-sustained-profile-attempt.json).
- [Runtime](05004ce-rerun-sustained-profile-runtime.log.txt) and
  [engine](05004ce-rerun-sustained-profile-engine.log.txt) logs.
- [Derived scope checks](05004ce-rerun-sustained-validation.json).
- [Evidence hashes](05004ce-rerun-sustained-evidence.json).
- [All 102 Python checks](05004ce-rerun-sustained-python.log.txt).

### First run: focus lost in 21 samples

The first run of the same archive, earlier the same day, held focus for 36 of 57
samples. Focus was lost near the end of the second repetition and stayed lost through
the third; what took it was not observed. In its focused samples the complete body's
chest orbit averaged 54.8 FPS (p95 32.7–32.8 ms) and its whole-body orbit 52.7–54.3
FPS, slightly faster than the second run. The two runs differ by less than the
`853a6bb` run's repeat-to-repeat spread. Samples that lost focus ran slower, for
example 37.2 FPS for the complete body's whole-body orbit, and all five of that run's
intervals over 100 ms came after focus was lost. The run is kept unchanged:

- [Generated observations](WINDOWS_05004CE_SUSTAINED.md) and
  [raw measurements](05004ce-sustained-profile.json).
- [Exact-artifact native report](05004ce-sustained-profile-qa.json),
  [attempt record](05004ce-sustained-profile-attempt.json),
  [runtime](05004ce-sustained-profile-runtime.log.txt) and
  [engine](05004ce-sustained-profile-engine.log.txt) logs.
- [Derived scope checks](05004ce-sustained-validation.json),
  [evidence hashes](05004ce-sustained-evidence.json) and
  [Python checks](05004ce-sustained-python.log.txt).

## Build 853a6bb

The `853a6bb` private Windows archive completed all 57 one-minute samples at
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

### Observed results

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
per vertex, which saves 14–26% of GPU time in the chest scene in development runs.
Build `05004ce`, above, measures that change in an exported build.

The host reports Windows 11 Home build 26300, Ryzen 5 PRO 6650U, AMD Radeon Graphics
(driver 32.0.21037.3009) and 15,859,003,392 bytes of physical RAM, with the Balanced
power scheme. Per-workload ranges, percentiles, loading stages and source geometry
fingerprints are in the [generated observations](WINDOWS_853A6BB_SUSTAINED.md).
These are frame-callback cadence and process-memory observations; they do not
measure GPU execution or presentation latency, or establish minimum hardware.

### Discarded first attempt

An earlier run of the same archive, from 02:00 UTC on 2026-11-29, also passed
validation, but it measured the host rather than the build:

- A stuck `javac.exe` started by another application held about one CPU core
  throughout the run. On this laptop chip, the CPU and GPU share one power budget.
- Frame rates fell to 7.4–59.9 FPS, with the same draw calls.
- An unchanged reference, the bones study, also slowed, from 59.9 to 49.7 FPS.

The process was ended and the run repeated. The discarded raw report's hash is in the
[derived scope checks](853a6bb-sustained-validation.json); its data is not kept in the
repository.

### Validation and evidence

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
