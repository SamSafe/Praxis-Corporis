# Native Windows rendering observations

Recorded UTC: 2026-11-29T22:52:34.555904+00:00.

Source revision: `05004cee40e7be0cf8a5a9cb52123fecbb93bd50`. Archive: `PraxisCorporis-Windows-x64-private.zip`
(670,412,054 bytes), SHA-256 `4aead181a2dbb5ee059e1a4cb8d844614e0666981cadaa4689ce5ace40fa6ec8`.

Engine: 4.7.2.stable.official.ed1daf0bf. OS: Microsoft Windows 11 Home, 10.0.26300 (build 26300).
CPU: AMD Ryzen 5 PRO 6650U with Radeon Graphics. Reported physical RAM: 15,859,003,392 bytes.
Actual rendering adapter: AMD Radeon(TM) Graphics; gl_compatibility, graphics API/driver 3.3.0 Core Profile Context 25.10.37.03.260407.

Configuration: 60-second samples, 2-second stationary warmups, 3 repetitions at a 1920 × 1080 window.
Scene view: expanded; 3D rendering resolution: 100% of displayed pixels.
Each sample orbits at 0.5 rad/s. Frame intervals use post-draw callbacks and nearest-rank percentiles.
Operator context: Mains power (Windows reported the battery on AC). Started unattended from Claude Code at 15:52 local after the PC had no keyboard or mouse input for 200 minutes and total CPU below 12% for 3 minutes. Re-run of the same archive to obtain an all-focused record. Foreground use and background work during the run were not observed.

## Navigation cadence

Ranges below are the minimum/maximum across separate repetitions, not pooled percentiles. The maximum interval and >100 ms counts retain outliers.

Focused samples retained window focus throughout the entire sample. FPS ranges retain all samples.

| Reference | Scene | Focused samples | Cadence FPS range | p95 ms range | p99 ms range | Maximum ms | >33.33 ms frames | >100 ms frames |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| female | whole-body orbit | 3/3 | 59.9–59.9 | 17.17–17.18 | 17.51–17.92 | 24.41 | 0 | 0 |
| female | chest orbit with faded lungs and local labels | 3/3 | 59.9–59.9 | 20.67–20.93 | 22.02–22.14 | 43.90 | 1 | 0 |
| female | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.89–18.02 | 18.55–18.63 | 19.71 | 0 | 0 |
| male | whole-body orbit | 3/3 | 59.8–59.8 | 17.27–17.37 | 17.81–17.99 | 30.96 | 0 | 0 |
| male | chest orbit with faded lungs and local labels | 3/3 | 59.9–59.9 | 19.49–19.74 | 20.67–21.29 | 44.47 | 4 | 0 |
| male | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.87–18.07 | 18.51–18.66 | 19.85 | 0 | 0 |
| bodyparts-male-complete | whole-body orbit | 3/3 | 51.2–53.2 | 20.59–23.17 | 23.13–26.84 | 42.12 | 6 | 0 |
| bodyparts-male-complete | chest orbit with faded lungs and local labels | 3/3 | 53.1–53.5 | 33.55–34.20 | 37.40–37.78 | 53.28 | 543 | 0 |
| bodyparts-male-complete | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.79–17.89 | 18.49–18.61 | 27.09 | 0 | 0 |
| bodyparts-male-bones-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.65–17.95 | 18.20–18.58 | 24.86 | 0 | 0 |
| bodyparts-male-bones-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.88–18.04 | 18.47–18.62 | 27.22 | 0 | 0 |
| hra-v1-2-female-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 18.02–18.07 | 18.67–18.70 | 19.86 | 0 | 0 |
| hra-v1-2-female-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.06–18.11 | 18.70–18.73 | 19.51 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 18.00–18.12 | 18.62–18.77 | 24.08 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.04–18.13 | 18.66–18.76 | 20.00 | 0 | 0 |
| hra-v1-2-male-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.95–18.09 | 18.58–18.70 | 20.08 | 0 | 0 |
| hra-v1-2-male-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.03–18.14 | 18.66–18.74 | 19.62 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 18.01–18.06 | 18.62–18.70 | 22.66 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.07–18.14 | 18.61–18.78 | 20.65 | 0 | 0 |

57 samples retain 202,268 rendered intervals over 3420.51 measured seconds.
Actual 3D viewport sizes: 1920 × 1080.
Window focus held throughout 57/57 samples.
Recorded VSync modes: [1]; 3D MSAA modes: [1]; engine max FPS: 0.

## Loading and process gaps

Each repetition visits all 8 references. Revisit loads can reuse resources and OS caches. Raw process intervals include partial start/end boundaries and sum to switch wall time.

| Repeat | Reference | Wall seconds | Verified/prepared seconds | Largest process gap ms | Gaps >100 ms | Next post-draw delay ms |
|---:|---|---:|---:|---:|---:|---:|
| 1 | female | 4.717 | 4.633 | 309.95 | 4 | 717.50 |
| 1 | male | 3.765 | 3.637 | 329.92 | 2 | 103.17 |
| 1 | bodyparts-male-complete | 5.942 | 5.777 | 353.53 | 3 | 55.95 |
| 1 | bodyparts-male-bones-study | 0.663 | 0.616 | 216.27 | 1 | 31.89 |
| 1 | hra-v1-2-female-cord-study | 0.283 | 0.263 | 56.78 | 0 | 9.32 |
| 1 | hra-v1-2-female-vertebrae-study | 0.374 | 0.356 | 59.43 | 0 | 9.32 |
| 1 | hra-v1-2-male-cord-study | 0.104 | 0.085 | 23.16 | 0 | 10.12 |
| 1 | hra-v1-2-male-vertebrae-study | 0.319 | 0.301 | 57.67 | 0 | 9.40 |
| 2 | female | 4.686 | 4.609 | 347.55 | 5 | 38.14 |
| 2 | male | 3.628 | 3.516 | 244.88 | 1 | 35.12 |
| 2 | bodyparts-male-complete | 5.884 | 5.707 | 362.96 | 3 | 55.42 |
| 2 | bodyparts-male-bones-study | 0.666 | 0.619 | 220.12 | 1 | 44.95 |
| 2 | hra-v1-2-female-cord-study | 0.289 | 0.271 | 58.17 | 0 | 10.37 |
| 2 | hra-v1-2-female-vertebrae-study | 0.375 | 0.355 | 58.75 | 0 | 10.18 |
| 2 | hra-v1-2-male-cord-study | 0.108 | 0.090 | 23.13 | 0 | 7.85 |
| 2 | hra-v1-2-male-vertebrae-study | 0.319 | 0.300 | 53.68 | 0 | 10.35 |
| 3 | female | 4.534 | 4.453 | 362.53 | 4 | 48.68 |
| 3 | male | 3.697 | 3.587 | 245.31 | 1 | 38.45 |
| 3 | bodyparts-male-complete | 5.890 | 5.694 | 384.66 | 3 | 56.33 |
| 3 | bodyparts-male-bones-study | 0.654 | 0.607 | 224.90 | 1 | 23.41 |
| 3 | hra-v1-2-female-cord-study | 0.309 | 0.286 | 59.23 | 0 | 11.12 |
| 3 | hra-v1-2-female-vertebrae-study | 0.379 | 0.361 | 58.89 | 0 | 9.96 |
| 3 | hra-v1-2-male-cord-study | 0.107 | 0.086 | 22.93 | 0 | 18.64 |
| 3 | hra-v1-2-male-vertebrae-study | 0.317 | 0.298 | 54.27 | 0 | 9.71 |

Stage durations are adjacent transition differences, including scheduling and intervening work. They do not isolate CPU execution cost or independently establish the first visible frame.

| Repeat | Reference | Stage | Seconds to next transition |
|---:|---|---|---:|
| 1 | female | Reference request | 0.025 |
| 1 | female | Checking source file | 0.434 |
| 1 | female | Loading anatomy | 0.104 |
| 1 | female | Preparing view | 0.014 |
| 1 | female | Checking anatomy | 0.019 |
| 1 | female | Loading selection | 3.651 |
| 1 | female | Preparing selection | 0.371 |
| 1 | female | Opening reference | 0.099 |
| 1 | male | Reference request | 0.013 |
| 1 | male | Checking source file | 0.317 |
| 1 | male | Loading anatomy | 0.061 |
| 1 | male | Preparing view | 0.014 |
| 1 | male | Checking anatomy | 0.016 |
| 1 | male | Loading selection | 2.642 |
| 1 | male | Preparing selection | 0.373 |
| 1 | male | Opening reference | 0.329 |
| 1 | bodyparts-male-complete | Reference request | 0.014 |
| 1 | bodyparts-male-complete | Checking source file | 0.568 |
| 1 | bodyparts-male-complete | Loading anatomy | 0.117 |
| 1 | bodyparts-male-complete | Preparing view | 0.034 |
| 1 | bodyparts-male-complete | Checking anatomy | 0.100 |
| 1 | bodyparts-male-complete | Loading selection | 3.861 |
| 1 | bodyparts-male-complete | Preparing selection | 0.899 |
| 1 | bodyparts-male-complete | Opening reference | 0.351 |
| 1 | bodyparts-male-bones-study | Reference request | 0.014 |
| 1 | bodyparts-male-bones-study | Checking source file | 0.050 |
| 1 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 1 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 1 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 1 | bodyparts-male-bones-study | Loading selection | 0.288 |
| 1 | bodyparts-male-bones-study | Preparing selection | 0.059 |
| 1 | bodyparts-male-bones-study | Opening reference | 0.216 |
| 1 | hra-v1-2-female-cord-study | Reference request | 0.015 |
| 1 | hra-v1-2-female-cord-study | Checking source file | 0.034 |
| 1 | hra-v1-2-female-cord-study | Loading anatomy | 0.016 |
| 1 | hra-v1-2-female-cord-study | Preparing view | 0.017 |
| 1 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-female-cord-study | Loading selection | 0.170 |
| 1 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-cord-study | Opening reference | 0.029 |
| 1 | hra-v1-2-female-vertebrae-study | Reference request | 0.014 |
| 1 | hra-v1-2-female-vertebrae-study | Checking source file | 0.034 |
| 1 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.019 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing view | 0.013 |
| 1 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-female-vertebrae-study | Loading selection | 0.279 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-vertebrae-study | Opening reference | 0.012 |
| 1 | hra-v1-2-male-cord-study | Reference request | 0.014 |
| 1 | hra-v1-2-male-cord-study | Checking source file | 0.018 |
| 1 | hra-v1-2-male-cord-study | Loading anatomy | 0.015 |
| 1 | hra-v1-2-male-cord-study | Preparing view | 0.016 |
| 1 | hra-v1-2-male-cord-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 1 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-cord-study | Opening reference | 0.016 |
| 1 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 1 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-vertebrae-study | Loading selection | 0.212 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 2 | female | Reference request | 0.014 |
| 2 | female | Checking source file | 0.451 |
| 2 | female | Loading anatomy | 0.084 |
| 2 | female | Preparing view | 0.024 |
| 2 | female | Checking anatomy | 0.018 |
| 2 | female | Loading selection | 3.609 |
| 2 | female | Preparing selection | 0.377 |
| 2 | female | Opening reference | 0.109 |
| 2 | male | Reference request | 0.012 |
| 2 | male | Checking source file | 0.317 |
| 2 | male | Loading anatomy | 0.053 |
| 2 | male | Preparing view | 0.021 |
| 2 | male | Checking anatomy | 0.016 |
| 2 | male | Loading selection | 2.588 |
| 2 | male | Preparing selection | 0.377 |
| 2 | male | Opening reference | 0.244 |
| 2 | bodyparts-male-complete | Reference request | 0.013 |
| 2 | bodyparts-male-complete | Checking source file | 0.567 |
| 2 | bodyparts-male-complete | Loading anatomy | 0.117 |
| 2 | bodyparts-male-complete | Preparing view | 0.032 |
| 2 | bodyparts-male-complete | Checking anatomy | 0.100 |
| 2 | bodyparts-male-complete | Loading selection | 3.804 |
| 2 | bodyparts-male-complete | Preparing selection | 0.889 |
| 2 | bodyparts-male-complete | Opening reference | 0.361 |
| 2 | bodyparts-male-bones-study | Reference request | 0.012 |
| 2 | bodyparts-male-bones-study | Checking source file | 0.051 |
| 2 | bodyparts-male-bones-study | Loading anatomy | 0.020 |
| 2 | bodyparts-male-bones-study | Preparing view | 0.015 |
| 2 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 2 | bodyparts-male-bones-study | Loading selection | 0.292 |
| 2 | bodyparts-male-bones-study | Preparing selection | 0.055 |
| 2 | bodyparts-male-bones-study | Opening reference | 0.220 |
| 2 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 2 | hra-v1-2-female-cord-study | Checking source file | 0.034 |
| 2 | hra-v1-2-female-cord-study | Loading anatomy | 0.016 |
| 2 | hra-v1-2-female-cord-study | Preparing view | 0.017 |
| 2 | hra-v1-2-female-cord-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-female-cord-study | Loading selection | 0.173 |
| 2 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-cord-study | Opening reference | 0.033 |
| 2 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-female-vertebrae-study | Checking source file | 0.033 |
| 2 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.016 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing view | 0.017 |
| 2 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-female-vertebrae-study | Loading selection | 0.277 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-vertebrae-study | Opening reference | 0.014 |
| 2 | hra-v1-2-male-cord-study | Reference request | 0.014 |
| 2 | hra-v1-2-male-cord-study | Checking source file | 0.018 |
| 2 | hra-v1-2-male-cord-study | Loading anatomy | 0.016 |
| 2 | hra-v1-2-male-cord-study | Preparing view | 0.018 |
| 2 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 2 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-cord-study | Opening reference | 0.017 |
| 2 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 2 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing view | 0.016 |
| 2 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-vertebrae-study | Loading selection | 0.211 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-vertebrae-study | Opening reference | 0.007 |
| 3 | female | Reference request | 0.015 |
| 3 | female | Checking source file | 0.434 |
| 3 | female | Loading anatomy | 0.082 |
| 3 | female | Preparing view | 0.016 |
| 3 | female | Checking anatomy | 0.019 |
| 3 | female | Loading selection | 3.487 |
| 3 | female | Preparing selection | 0.370 |
| 3 | female | Opening reference | 0.110 |
| 3 | male | Reference request | 0.013 |
| 3 | male | Checking source file | 0.334 |
| 3 | male | Loading anatomy | 0.054 |
| 3 | male | Preparing view | 0.021 |
| 3 | male | Checking anatomy | 0.015 |
| 3 | male | Loading selection | 2.645 |
| 3 | male | Preparing selection | 0.370 |
| 3 | male | Opening reference | 0.245 |
| 3 | bodyparts-male-complete | Reference request | 0.014 |
| 3 | bodyparts-male-complete | Checking source file | 0.568 |
| 3 | bodyparts-male-complete | Loading anatomy | 0.116 |
| 3 | bodyparts-male-complete | Preparing view | 0.033 |
| 3 | bodyparts-male-complete | Checking anatomy | 0.101 |
| 3 | bodyparts-male-complete | Loading selection | 3.782 |
| 3 | bodyparts-male-complete | Preparing selection | 0.894 |
| 3 | bodyparts-male-complete | Opening reference | 0.381 |
| 3 | bodyparts-male-bones-study | Reference request | 0.013 |
| 3 | bodyparts-male-bones-study | Checking source file | 0.050 |
| 3 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 3 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 3 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 3 | bodyparts-male-bones-study | Loading selection | 0.286 |
| 3 | bodyparts-male-bones-study | Preparing selection | 0.044 |
| 3 | bodyparts-male-bones-study | Opening reference | 0.225 |
| 3 | hra-v1-2-female-cord-study | Reference request | 0.018 |
| 3 | hra-v1-2-female-cord-study | Checking source file | 0.045 |
| 3 | hra-v1-2-female-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-female-cord-study | Preparing view | 0.018 |
| 3 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-cord-study | Loading selection | 0.175 |
| 3 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-cord-study | Opening reference | 0.035 |
| 3 | hra-v1-2-female-vertebrae-study | Reference request | 0.014 |
| 3 | hra-v1-2-female-vertebrae-study | Checking source file | 0.034 |
| 3 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.016 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing view | 0.018 |
| 3 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-vertebrae-study | Loading selection | 0.282 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-vertebrae-study | Opening reference | 0.013 |
| 3 | hra-v1-2-male-cord-study | Reference request | 0.016 |
| 3 | hra-v1-2-male-cord-study | Checking source file | 0.016 |
| 3 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 3 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-cord-study | Opening reference | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 3 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-vertebrae-study | Loading selection | 0.209 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |

## Memory and interpretation

Observed process peak working set: 2,656,317,440 bytes. Maximum sampled private memory: 2,873,090,048 bytes.
The host samples every 500 ms over the entire process; brief spikes may be missed. These values do not measure GPU or per-scene memory.

Recorded active power scheme: Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced). This does not establish AC/battery or thermal state.

Workspace views include controls and panels; expanded native views cover the requested window pixels. These are frame-callback cadence and process-gap observations, not GPU execution or display latency.
The measurement plan contains 19 distinct reference/workload pairs. Recorded label densities: 8.
These results cover only the listed workloads and settings. One Windows host leaves representative hardware, Mac, human-input, accessibility and qualified medical review gates open.

Source geometry fingerprints:

- female: `c3daf1d2248cdff5820d359b93676628f41a28a2ce204121a1d54e168416b0d4`.
- male: `ecc4ab44d2d65fc0f30d5b43e0720a1109f395174b454522a305cc0fe77794ac`.
- bodyparts-male-complete: `fb93490f234d330d594caa14b004992402cdd828d12564e49c0dad218c60e194`.
- bodyparts-male-bones-study: `30f8982452c0b4091652d14b523d7063a59aa0443e5ae766e79eb95112514c27`.
- hra-v1-2-female-cord-study: `d9bfc840783a415068e34b8a1a9343fff40ad03d0025fafabf74f9d8664887f8`.
- hra-v1-2-female-vertebrae-study: `bdbea49a40e9e64cac1c8f0d67b6483686a3cc9617f7cae645e58159e4b02984`.
- hra-v1-2-male-cord-study: `a7858d88c2237aa7d559c4c1d638923d213d2a9f46c575dea03d6ba67a9975c0`.
- hra-v1-2-male-vertebrae-study: `981041904438bd74c14d671af8f87b3f407b675294bbf297af673c8df7144451`.

Raw profile SHA-256: `d8e0d81fdb01128054b62bf7b326170e43fed7b1c95b12daf5e62c8677827184`. Full native evidence retains the archive identity, tool fingerprints and host observations.
