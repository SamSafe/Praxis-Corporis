# Native Windows rendering observations

Recorded UTC: 2026-11-30T01:44:58.484394+00:00.

Source revision: `188508d6cccd700743891fefc44aaf60a2ade3ed`. Archive: `PraxisCorporis-Windows-x64-private.zip`
(670,413,081 bytes), SHA-256 `66c7c5f37cd9a24a011f8b0373d55b8c3a665ae8c57cea0e373a20972359fb03`.

Engine: 4.7.2.stable.official.ed1daf0bf. OS: Microsoft Windows 11 Home, 10.0.26300 (build 26300).
CPU: AMD Ryzen 5 PRO 6650U with Radeon Graphics. Reported physical RAM: 15,859,003,392 bytes.
Actual rendering adapter: AMD Radeon(TM) Graphics; gl_compatibility, graphics API/driver 3.3.0 Core Profile Context 25.10.37.03.260407.

Configuration: 60-second samples, 2-second stationary warmups, 3 repetitions at a 1920 × 1080 window.
Scene view: expanded; 3D rendering resolution: 100% of displayed pixels.
Each sample orbits at 0.5 rad/s. Frame intervals use post-draw callbacks and nearest-rank percentiles.
Operator context: Mains power (Windows reported the battery on AC). Started unattended from Claude Code at 18:44 local after the PC had no keyboard or mouse input for 372 minutes and total CPU below 12% for 3 minutes. Foreground use and background work during the run were not observed.

## Navigation cadence

Ranges below are the minimum/maximum across separate repetitions, not pooled percentiles. The maximum interval and >100 ms counts retain outliers.

Focused samples retained window focus throughout the entire sample. FPS ranges retain all samples.

| Reference | Scene | Focused samples | Cadence FPS range | p95 ms range | p99 ms range | Maximum ms | >33.33 ms frames | >100 ms frames |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| female | whole-body orbit | 3/3 | 59.9–59.9 | 17.19–17.22 | 17.56–18.19 | 31.58 | 0 | 0 |
| female | chest orbit with faded lungs and local labels | 3/3 | 59.7–59.9 | 19.88–20.32 | 20.89–22.63 | 52.11 | 2 | 0 |
| female | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.84–18.05 | 18.54–18.66 | 20.30 | 0 | 0 |
| male | whole-body orbit | 3/3 | 59.9–59.9 | 17.24–17.29 | 17.67–17.80 | 25.48 | 0 | 0 |
| male | chest orbit with faded lungs and local labels | 3/3 | 59.9–59.9 | 18.89–19.30 | 20.26–20.55 | 64.62 | 7 | 0 |
| male | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.69–18.06 | 18.36–18.62 | 20.02 | 0 | 0 |
| bodyparts-male-complete | whole-body orbit | 3/3 | 57.7–57.9 | 19.10–19.19 | 20.69–20.91 | 66.08 | 1 | 0 |
| bodyparts-male-complete | chest orbit with faded lungs and local labels | 3/3 | 52.1–53.5 | 33.97–34.91 | 37.21–37.67 | 56.63 | 569 | 0 |
| bodyparts-male-complete | isolated supplied-part orbit | 3/3 | 59.7–59.9 | 17.72–18.00 | 18.51–18.64 | 267.99 | 1 | 1 |
| bodyparts-male-bones-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.76–17.96 | 18.36–18.54 | 25.65 | 0 | 0 |
| bodyparts-male-bones-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.68–18.00 | 18.22–18.61 | 19.81 | 0 | 0 |
| hra-v1-2-female-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.96–18.16 | 18.56–18.74 | 19.81 | 0 | 0 |
| hra-v1-2-female-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.83–17.93 | 18.50–18.65 | 19.99 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.78–17.95 | 18.62–18.80 | 23.98 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.87–18.08 | 18.53–18.74 | 20.07 | 0 | 0 |
| hra-v1-2-male-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.82–18.09 | 18.55–18.71 | 19.90 | 0 | 0 |
| hra-v1-2-male-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.01–18.07 | 18.66–18.70 | 19.72 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.91–18.12 | 18.54–18.80 | 22.80 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.94–18.07 | 18.60–18.77 | 19.84 | 0 | 0 |

57 samples retain 203,196 rendered intervals over 3420.46 measured seconds.
Actual 3D viewport sizes: 1920 × 1080.
Window focus held throughout 57/57 samples.
Recorded VSync modes: [1]; 3D MSAA modes: [1]; engine max FPS: 0.

## Loading and process gaps

Each repetition visits all 8 references. Revisit loads can reuse resources and OS caches. Raw process intervals include partial start/end boundaries and sum to switch wall time.

| Repeat | Reference | Wall seconds | Verified/prepared seconds | Largest process gap ms | Gaps >100 ms | Next post-draw delay ms |
|---:|---|---:|---:|---:|---:|---:|
| 1 | female | 4.654 | 4.582 | 313.19 | 4 | 634.15 |
| 1 | male | 3.670 | 3.573 | 219.04 | 2 | 77.88 |
| 1 | bodyparts-male-complete | 5.816 | 5.663 | 343.84 | 3 | 45.71 |
| 1 | bodyparts-male-bones-study | 0.635 | 0.590 | 205.97 | 1 | 25.38 |
| 1 | hra-v1-2-female-cord-study | 0.286 | 0.266 | 59.24 | 0 | 10.65 |
| 1 | hra-v1-2-female-vertebrae-study | 0.370 | 0.352 | 58.59 | 0 | 9.96 |
| 1 | hra-v1-2-male-cord-study | 0.104 | 0.084 | 21.59 | 0 | 9.39 |
| 1 | hra-v1-2-male-vertebrae-study | 0.320 | 0.303 | 55.64 | 0 | 10.98 |
| 2 | female | 4.577 | 4.505 | 316.90 | 4 | 33.10 |
| 2 | male | 3.577 | 3.476 | 224.63 | 1 | 36.91 |
| 2 | bodyparts-male-complete | 5.851 | 5.699 | 330.16 | 3 | 48.91 |
| 2 | bodyparts-male-bones-study | 0.633 | 0.590 | 202.86 | 1 | 18.78 |
| 2 | hra-v1-2-female-cord-study | 0.287 | 0.268 | 58.34 | 0 | 11.34 |
| 2 | hra-v1-2-female-vertebrae-study | 0.369 | 0.348 | 57.23 | 0 | 10.02 |
| 2 | hra-v1-2-male-cord-study | 0.108 | 0.090 | 23.25 | 0 | 8.60 |
| 2 | hra-v1-2-male-vertebrae-study | 0.315 | 0.297 | 54.44 | 0 | 9.96 |
| 3 | female | 4.625 | 4.557 | 298.22 | 5 | 35.86 |
| 3 | male | 3.664 | 3.561 | 227.89 | 2 | 34.21 |
| 3 | bodyparts-male-complete | 5.833 | 5.682 | 328.31 | 3 | 47.97 |
| 3 | bodyparts-male-bones-study | 0.643 | 0.599 | 213.44 | 1 | 16.41 |
| 3 | hra-v1-2-female-cord-study | 0.287 | 0.267 | 57.02 | 0 | 10.80 |
| 3 | hra-v1-2-female-vertebrae-study | 0.379 | 0.361 | 58.72 | 0 | 10.26 |
| 3 | hra-v1-2-male-cord-study | 0.106 | 0.087 | 23.61 | 0 | 16.31 |
| 3 | hra-v1-2-male-vertebrae-study | 0.318 | 0.299 | 53.60 | 0 | 10.07 |

Stage durations are adjacent transition differences, including scheduling and intervening work. They do not isolate CPU execution cost or independently establish the first visible frame.

| Repeat | Reference | Stage | Seconds to next transition |
|---:|---|---|---:|
| 1 | female | Reference request | 0.019 |
| 1 | female | Checking source file | 0.434 |
| 1 | female | Loading anatomy | 0.081 |
| 1 | female | Preparing view | 0.010 |
| 1 | female | Checking anatomy | 0.017 |
| 1 | female | Loading selection | 3.634 |
| 1 | female | Preparing selection | 0.367 |
| 1 | female | Opening reference | 0.091 |
| 1 | male | Reference request | 0.013 |
| 1 | male | Checking source file | 0.334 |
| 1 | male | Loading anatomy | 0.061 |
| 1 | male | Preparing view | 0.014 |
| 1 | male | Checking anatomy | 0.016 |
| 1 | male | Loading selection | 2.638 |
| 1 | male | Preparing selection | 0.377 |
| 1 | male | Opening reference | 0.219 |
| 1 | bodyparts-male-complete | Reference request | 0.015 |
| 1 | bodyparts-male-complete | Checking source file | 0.550 |
| 1 | bodyparts-male-complete | Loading anatomy | 0.118 |
| 1 | bodyparts-male-complete | Preparing view | 0.034 |
| 1 | bodyparts-male-complete | Checking anatomy | 0.101 |
| 1 | bodyparts-male-complete | Loading selection | 3.772 |
| 1 | bodyparts-male-complete | Preparing selection | 0.885 |
| 1 | bodyparts-male-complete | Opening reference | 0.342 |
| 1 | bodyparts-male-bones-study | Reference request | 0.013 |
| 1 | bodyparts-male-bones-study | Checking source file | 0.049 |
| 1 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 1 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 1 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 1 | bodyparts-male-bones-study | Loading selection | 0.280 |
| 1 | bodyparts-male-bones-study | Preparing selection | 0.051 |
| 1 | bodyparts-male-bones-study | Opening reference | 0.205 |
| 1 | hra-v1-2-female-cord-study | Reference request | 0.015 |
| 1 | hra-v1-2-female-cord-study | Checking source file | 0.035 |
| 1 | hra-v1-2-female-cord-study | Loading anatomy | 0.018 |
| 1 | hra-v1-2-female-cord-study | Preparing view | 0.014 |
| 1 | hra-v1-2-female-cord-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-female-cord-study | Loading selection | 0.174 |
| 1 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-cord-study | Opening reference | 0.027 |
| 1 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-female-vertebrae-study | Checking source file | 0.034 |
| 1 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.019 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing view | 0.014 |
| 1 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-female-vertebrae-study | Loading selection | 0.275 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-vertebrae-study | Opening reference | 0.012 |
| 1 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 1 | hra-v1-2-male-cord-study | Checking source file | 0.016 |
| 1 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 1 | hra-v1-2-male-cord-study | Preparing view | 0.018 |
| 1 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-cord-study | Loading selection | 0.020 |
| 1 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-cord-study | Opening reference | 0.015 |
| 1 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-male-vertebrae-study | Checking source file | 0.049 |
| 1 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.020 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing view | 0.014 |
| 1 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-vertebrae-study | Loading selection | 0.213 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 2 | female | Reference request | 0.015 |
| 2 | female | Checking source file | 0.434 |
| 2 | female | Loading anatomy | 0.083 |
| 2 | female | Preparing view | 0.023 |
| 2 | female | Checking anatomy | 0.018 |
| 2 | female | Loading selection | 3.529 |
| 2 | female | Preparing selection | 0.373 |
| 2 | female | Opening reference | 0.102 |
| 2 | male | Reference request | 0.014 |
| 2 | male | Checking source file | 0.333 |
| 2 | male | Loading anatomy | 0.067 |
| 2 | male | Preparing view | 0.025 |
| 2 | male | Checking anatomy | 0.016 |
| 2 | male | Loading selection | 2.529 |
| 2 | male | Preparing selection | 0.368 |
| 2 | male | Opening reference | 0.224 |
| 2 | bodyparts-male-complete | Reference request | 0.013 |
| 2 | bodyparts-male-complete | Checking source file | 0.568 |
| 2 | bodyparts-male-complete | Loading anatomy | 0.116 |
| 2 | bodyparts-male-complete | Preparing view | 0.036 |
| 2 | bodyparts-male-complete | Checking anatomy | 0.098 |
| 2 | bodyparts-male-complete | Loading selection | 3.811 |
| 2 | bodyparts-male-complete | Preparing selection | 0.882 |
| 2 | bodyparts-male-complete | Opening reference | 0.328 |
| 2 | bodyparts-male-bones-study | Reference request | 0.013 |
| 2 | bodyparts-male-bones-study | Checking source file | 0.050 |
| 2 | bodyparts-male-bones-study | Loading anatomy | 0.018 |
| 2 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 2 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 2 | bodyparts-male-bones-study | Loading selection | 0.279 |
| 2 | bodyparts-male-bones-study | Preparing selection | 0.052 |
| 2 | bodyparts-male-bones-study | Opening reference | 0.203 |
| 2 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 2 | hra-v1-2-female-cord-study | Checking source file | 0.034 |
| 2 | hra-v1-2-female-cord-study | Loading anatomy | 0.016 |
| 2 | hra-v1-2-female-cord-study | Preparing view | 0.016 |
| 2 | hra-v1-2-female-cord-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-female-cord-study | Loading selection | 0.173 |
| 2 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-cord-study | Opening reference | 0.031 |
| 2 | hra-v1-2-female-vertebrae-study | Reference request | 0.016 |
| 2 | hra-v1-2-female-vertebrae-study | Checking source file | 0.032 |
| 2 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.018 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing view | 0.017 |
| 2 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-female-vertebrae-study | Loading selection | 0.276 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-vertebrae-study | Opening reference | 0.008 |
| 2 | hra-v1-2-male-cord-study | Reference request | 0.014 |
| 2 | hra-v1-2-male-cord-study | Checking source file | 0.017 |
| 2 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-cord-study | Preparing view | 0.016 |
| 2 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 2 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-cord-study | Opening reference | 0.019 |
| 2 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-male-vertebrae-study | Checking source file | 0.049 |
| 2 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing view | 0.016 |
| 2 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-vertebrae-study | Loading selection | 0.209 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 3 | female | Reference request | 0.014 |
| 3 | female | Checking source file | 0.484 |
| 3 | female | Loading anatomy | 0.084 |
| 3 | female | Preparing view | 0.025 |
| 3 | female | Checking anatomy | 0.019 |
| 3 | female | Loading selection | 3.532 |
| 3 | female | Preparing selection | 0.367 |
| 3 | female | Opening reference | 0.100 |
| 3 | male | Reference request | 0.015 |
| 3 | male | Checking source file | 0.316 |
| 3 | male | Loading anatomy | 0.055 |
| 3 | male | Preparing view | 0.019 |
| 3 | male | Checking anatomy | 0.015 |
| 3 | male | Loading selection | 2.639 |
| 3 | male | Preparing selection | 0.377 |
| 3 | male | Opening reference | 0.227 |
| 3 | bodyparts-male-complete | Reference request | 0.013 |
| 3 | bodyparts-male-complete | Checking source file | 0.567 |
| 3 | bodyparts-male-complete | Loading anatomy | 0.118 |
| 3 | bodyparts-male-complete | Preparing view | 0.032 |
| 3 | bodyparts-male-complete | Checking anatomy | 0.101 |
| 3 | bodyparts-male-complete | Loading selection | 3.781 |
| 3 | bodyparts-male-complete | Preparing selection | 0.896 |
| 3 | bodyparts-male-complete | Opening reference | 0.325 |
| 3 | bodyparts-male-bones-study | Reference request | 0.013 |
| 3 | bodyparts-male-bones-study | Checking source file | 0.050 |
| 3 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 3 | bodyparts-male-bones-study | Preparing view | 0.019 |
| 3 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 3 | bodyparts-male-bones-study | Loading selection | 0.269 |
| 3 | bodyparts-male-bones-study | Preparing selection | 0.061 |
| 3 | bodyparts-male-bones-study | Opening reference | 0.213 |
| 3 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 3 | hra-v1-2-female-cord-study | Checking source file | 0.033 |
| 3 | hra-v1-2-female-cord-study | Loading anatomy | 0.018 |
| 3 | hra-v1-2-female-cord-study | Preparing view | 0.016 |
| 3 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-cord-study | Loading selection | 0.170 |
| 3 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-cord-study | Opening reference | 0.033 |
| 3 | hra-v1-2-female-vertebrae-study | Reference request | 0.014 |
| 3 | hra-v1-2-female-vertebrae-study | Checking source file | 0.033 |
| 3 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing view | 0.018 |
| 3 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 3 | hra-v1-2-female-vertebrae-study | Loading selection | 0.282 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-vertebrae-study | Opening reference | 0.013 |
| 3 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-cord-study | Checking source file | 0.016 |
| 3 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 3 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-cord-study | Opening reference | 0.016 |
| 3 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 3 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.020 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing view | 0.014 |
| 3 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.000 |
| 3 | hra-v1-2-male-vertebrae-study | Loading selection | 0.211 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |

## Memory and interpretation

Observed process peak working set: 2,650,112,000 bytes. Maximum sampled private memory: 2,869,141,504 bytes.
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

Raw profile SHA-256: `b1aee8b08b63754e84446a1b509eb849b45a90bb02f04e7a73a9301ebc841b7a`. Full native evidence retains the archive identity, tool fingerprints and host observations.
