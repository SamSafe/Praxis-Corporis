# Native Windows rendering observations

Recorded UTC: 2026-11-29T09:30:09.208147+00:00.

Source revision: `853a6bba704905a1495186bbb97d9e23cf53c442`. Archive: `PraxisCorporis-Windows-x64-private.zip`
(670,412,447 bytes), SHA-256 `5975d20ae8ac767fff591ad4873213776884ccddc71194b6a22bb5abc26e4f0b`.

Engine: 4.7.2.stable.official.ed1daf0bf. OS: Microsoft Windows 11 Home, 10.0.26300 (build 26300).
CPU: AMD Ryzen 5 PRO 6650U with Radeon Graphics. Reported physical RAM: 15,859,003,392 bytes.
Actual rendering adapter: AMD Radeon(TM) Graphics; gl_compatibility, graphics API/driver 3.3.0 Core Profile Context 25.10.37.03.260407.

Configuration: 60-second samples, 2-second stationary warmups, 3 repetitions at a 1920 × 1080 window.
Scene view: expanded; 3D rendering resolution: 100% of displayed pixels.
Each sample orbits at 0.5 rad/s. Frame intervals use post-draw callbacks and nearest-rank percentiles.
Operator context: Mains power (Windows reported the battery on AC). Started unattended from Claude Code at 02:30 local after the PC had no keyboard or mouse input for 21 minutes and total CPU below 12% for 3 minutes; a stuck javac.exe that had held one core through the previous attempt had been ended. Foreground use and background work during the run were not observed.

## Navigation cadence

Ranges below are the minimum/maximum across separate repetitions, not pooled percentiles. The maximum interval and >100 ms counts retain outliers.

Focused samples retained window focus throughout the entire sample. FPS ranges retain all samples.

| Reference | Scene | Focused samples | Cadence FPS range | p95 ms range | p99 ms range | Maximum ms | >33.33 ms frames | >100 ms frames |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| female | whole-body orbit | 3/3 | 56.8–59.9 | 17.23–21.32 | 17.98–24.48 | 33.05 | 0 | 0 |
| female | chest orbit with faded lungs and local labels | 3/3 | 57.6–59.8 | 23.41–25.00 | 25.91–32.86 | 71.35 | 34 | 0 |
| female | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.27–17.86 | 17.55–18.51 | 19.58 | 0 | 0 |
| male | whole-body orbit | 3/3 | 59.3–59.9 | 17.30–19.50 | 17.62–23.04 | 30.02 | 0 | 0 |
| male | chest orbit with faded lungs and local labels | 3/3 | 58.8–59.9 | 21.56–23.00 | 23.03–29.63 | 51.58 | 20 | 0 |
| male | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.35–17.99 | 17.86–18.66 | 19.88 | 0 | 0 |
| bodyparts-male-complete | whole-body orbit | 3/3 | 50.2–52.8 | 20.32–23.76 | 23.65–29.09 | 42.32 | 11 | 0 |
| bodyparts-male-complete | chest orbit with faded lungs and local labels | 3/3 | 39.3–41.5 | 40.12–42.63 | 43.04–47.18 | 91.05 | 1043 | 0 |
| bodyparts-male-complete | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.22–17.88 | 17.70–18.65 | 25.68 | 0 | 0 |
| bodyparts-male-bones-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.27–17.90 | 18.45–21.38 | 24.92 | 0 | 0 |
| bodyparts-male-bones-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.61–18.02 | 18.32–18.61 | 19.59 | 0 | 0 |
| hra-v1-2-female-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.92–18.00 | 18.61–18.73 | 19.88 | 0 | 0 |
| hra-v1-2-female-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 18.03–18.08 | 18.66–18.76 | 19.85 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.95–17.97 | 18.66–18.72 | 22.80 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.7–59.9 | 17.79–17.90 | 18.53–18.67 | 255.68 | 1 | 1 |
| hra-v1-2-male-cord-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.89–18.03 | 18.61–18.70 | 19.98 | 0 | 0 |
| hra-v1-2-male-cord-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.90–17.97 | 18.59–18.72 | 19.80 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | whole-body orbit | 3/3 | 59.9–59.9 | 17.82–18.04 | 18.52–18.71 | 21.96 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | isolated supplied-part orbit | 3/3 | 59.9–59.9 | 17.42–18.07 | 17.96–18.66 | 19.50 | 0 | 0 |

57 samples retain 199,503 rendered intervals over 3420.53 measured seconds.
Actual 3D viewport sizes: 1920 × 1080.
Window focus held throughout 57/57 samples.
Recorded VSync modes: [1]; 3D MSAA modes: [1]; engine max FPS: 0.

## Loading and process gaps

Each repetition visits all 8 references. Revisit loads can reuse resources and OS caches. Raw process intervals include partial start/end boundaries and sum to switch wall time.

| Repeat | Reference | Wall seconds | Verified/prepared seconds | Largest process gap ms | Gaps >100 ms | Next post-draw delay ms |
|---:|---|---:|---:|---:|---:|---:|
| 1 | female | 4.874 | 4.767 | 316.78 | 6 | 697.60 |
| 1 | male | 3.795 | 3.685 | 259.29 | 1 | 97.93 |
| 1 | bodyparts-male-complete | 5.988 | 5.819 | 398.84 | 3 | 56.46 |
| 1 | bodyparts-male-bones-study | 0.687 | 0.636 | 239.45 | 1 | 25.09 |
| 1 | hra-v1-2-female-cord-study | 0.283 | 0.265 | 56.87 | 0 | 9.95 |
| 1 | hra-v1-2-female-vertebrae-study | 0.393 | 0.375 | 57.93 | 0 | 11.41 |
| 1 | hra-v1-2-male-cord-study | 0.106 | 0.086 | 23.54 | 0 | 20.32 |
| 1 | hra-v1-2-male-vertebrae-study | 0.317 | 0.300 | 54.07 | 0 | 9.80 |
| 2 | female | 4.590 | 4.518 | 316.65 | 4 | 38.70 |
| 2 | male | 3.720 | 3.613 | 234.43 | 1 | 45.69 |
| 2 | bodyparts-male-complete | 5.938 | 5.773 | 347.82 | 3 | 54.87 |
| 2 | bodyparts-male-bones-study | 0.659 | 0.612 | 211.94 | 1 | 35.56 |
| 2 | hra-v1-2-female-cord-study | 0.290 | 0.271 | 59.35 | 0 | 9.69 |
| 2 | hra-v1-2-female-vertebrae-study | 0.400 | 0.382 | 58.07 | 0 | 10.41 |
| 2 | hra-v1-2-male-cord-study | 0.109 | 0.090 | 23.21 | 0 | 9.27 |
| 2 | hra-v1-2-male-vertebrae-study | 0.316 | 0.298 | 52.98 | 0 | 9.19 |
| 3 | female | 4.557 | 4.486 | 299.54 | 5 | 42.82 |
| 3 | male | 3.626 | 3.521 | 222.87 | 1 | 42.97 |
| 3 | bodyparts-male-complete | 5.864 | 5.698 | 357.88 | 3 | 54.58 |
| 3 | bodyparts-male-bones-study | 0.657 | 0.608 | 226.83 | 1 | 13.34 |
| 3 | hra-v1-2-female-cord-study | 0.288 | 0.268 | 55.66 | 0 | 11.74 |
| 3 | hra-v1-2-female-vertebrae-study | 0.380 | 0.361 | 59.10 | 0 | 11.78 |
| 3 | hra-v1-2-male-cord-study | 0.105 | 0.086 | 22.82 | 0 | 11.11 |
| 3 | hra-v1-2-male-vertebrae-study | 0.316 | 0.297 | 54.39 | 0 | 10.10 |

Stage durations are adjacent transition differences, including scheduling and intervening work. They do not isolate CPU execution cost or independently establish the first visible frame.

| Repeat | Reference | Stage | Seconds to next transition |
|---:|---|---|---:|
| 1 | female | Reference request | 0.045 |
| 1 | female | Checking source file | 0.434 |
| 1 | female | Loading anatomy | 0.170 |
| 1 | female | Preparing view | 0.013 |
| 1 | female | Checking anatomy | 0.018 |
| 1 | female | Loading selection | 3.714 |
| 1 | female | Preparing selection | 0.377 |
| 1 | female | Opening reference | 0.103 |
| 1 | male | Reference request | 0.014 |
| 1 | male | Checking source file | 0.317 |
| 1 | male | Loading anatomy | 0.073 |
| 1 | male | Preparing view | 0.012 |
| 1 | male | Checking anatomy | 0.016 |
| 1 | male | Loading selection | 2.735 |
| 1 | male | Preparing selection | 0.370 |
| 1 | male | Opening reference | 0.259 |
| 1 | bodyparts-male-complete | Reference request | 0.014 |
| 1 | bodyparts-male-complete | Checking source file | 0.550 |
| 1 | bodyparts-male-complete | Loading anatomy | 0.111 |
| 1 | bodyparts-male-complete | Preparing view | 0.025 |
| 1 | bodyparts-male-complete | Checking anatomy | 0.100 |
| 1 | bodyparts-male-complete | Loading selection | 3.907 |
| 1 | bodyparts-male-complete | Preparing selection | 0.884 |
| 1 | bodyparts-male-complete | Opening reference | 0.396 |
| 1 | bodyparts-male-bones-study | Reference request | 0.013 |
| 1 | bodyparts-male-bones-study | Checking source file | 0.049 |
| 1 | bodyparts-male-bones-study | Loading anatomy | 0.022 |
| 1 | bodyparts-male-bones-study | Preparing view | 0.014 |
| 1 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 1 | bodyparts-male-bones-study | Loading selection | 0.302 |
| 1 | bodyparts-male-bones-study | Preparing selection | 0.046 |
| 1 | bodyparts-male-bones-study | Opening reference | 0.239 |
| 1 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 1 | hra-v1-2-female-cord-study | Checking source file | 0.035 |
| 1 | hra-v1-2-female-cord-study | Loading anatomy | 0.016 |
| 1 | hra-v1-2-female-cord-study | Preparing view | 0.017 |
| 1 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-female-cord-study | Loading selection | 0.172 |
| 1 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-cord-study | Opening reference | 0.028 |
| 1 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-female-vertebrae-study | Checking source file | 0.034 |
| 1 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.016 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing view | 0.017 |
| 1 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-female-vertebrae-study | Loading selection | 0.297 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-vertebrae-study | Opening reference | 0.012 |
| 1 | hra-v1-2-male-cord-study | Reference request | 0.014 |
| 1 | hra-v1-2-male-cord-study | Checking source file | 0.016 |
| 1 | hra-v1-2-male-cord-study | Loading anatomy | 0.018 |
| 1 | hra-v1-2-male-cord-study | Preparing view | 0.016 |
| 1 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-cord-study | Loading selection | 0.023 |
| 1 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-cord-study | Opening reference | 0.016 |
| 1 | hra-v1-2-male-vertebrae-study | Reference request | 0.014 |
| 1 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 1 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-vertebrae-study | Loading selection | 0.211 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 2 | female | Reference request | 0.014 |
| 2 | female | Checking source file | 0.433 |
| 2 | female | Loading anatomy | 0.075 |
| 2 | female | Preparing view | 0.017 |
| 2 | female | Checking anatomy | 0.017 |
| 2 | female | Loading selection | 3.553 |
| 2 | female | Preparing selection | 0.381 |
| 2 | female | Opening reference | 0.099 |
| 2 | male | Reference request | 0.014 |
| 2 | male | Checking source file | 0.317 |
| 2 | male | Loading anatomy | 0.055 |
| 2 | male | Preparing view | 0.019 |
| 2 | male | Checking anatomy | 0.016 |
| 2 | male | Loading selection | 2.692 |
| 2 | male | Preparing selection | 0.372 |
| 2 | male | Opening reference | 0.234 |
| 2 | bodyparts-male-complete | Reference request | 0.014 |
| 2 | bodyparts-male-complete | Checking source file | 0.567 |
| 2 | bodyparts-male-complete | Loading anatomy | 0.117 |
| 2 | bodyparts-male-complete | Preparing view | 0.034 |
| 2 | bodyparts-male-complete | Checking anatomy | 0.099 |
| 2 | bodyparts-male-complete | Loading selection | 3.863 |
| 2 | bodyparts-male-complete | Preparing selection | 0.899 |
| 2 | bodyparts-male-complete | Opening reference | 0.345 |
| 2 | bodyparts-male-bones-study | Reference request | 0.013 |
| 2 | bodyparts-male-bones-study | Checking source file | 0.049 |
| 2 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 2 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 2 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 2 | bodyparts-male-bones-study | Loading selection | 0.287 |
| 2 | bodyparts-male-bones-study | Preparing selection | 0.061 |
| 2 | bodyparts-male-bones-study | Opening reference | 0.211 |
| 2 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 2 | hra-v1-2-female-cord-study | Checking source file | 0.034 |
| 2 | hra-v1-2-female-cord-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-female-cord-study | Preparing view | 0.016 |
| 2 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-female-cord-study | Loading selection | 0.174 |
| 2 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-cord-study | Opening reference | 0.033 |
| 2 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-female-vertebrae-study | Checking source file | 0.033 |
| 2 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing view | 0.017 |
| 2 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-female-vertebrae-study | Loading selection | 0.309 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-vertebrae-study | Opening reference | 0.008 |
| 2 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 2 | hra-v1-2-male-cord-study | Checking source file | 0.017 |
| 2 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 2 | hra-v1-2-male-cord-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 2 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-cord-study | Opening reference | 0.019 |
| 2 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 2 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.018 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing view | 0.016 |
| 2 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-male-vertebrae-study | Loading selection | 0.209 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 3 | female | Reference request | 0.015 |
| 3 | female | Checking source file | 0.433 |
| 3 | female | Loading anatomy | 0.082 |
| 3 | female | Preparing view | 0.018 |
| 3 | female | Checking anatomy | 0.018 |
| 3 | female | Loading selection | 3.520 |
| 3 | female | Preparing selection | 0.373 |
| 3 | female | Opening reference | 0.099 |
| 3 | male | Reference request | 0.014 |
| 3 | male | Checking source file | 0.333 |
| 3 | male | Loading anatomy | 0.054 |
| 3 | male | Preparing view | 0.020 |
| 3 | male | Checking anatomy | 0.016 |
| 3 | male | Loading selection | 2.585 |
| 3 | male | Preparing selection | 0.382 |
| 3 | male | Opening reference | 0.222 |
| 3 | bodyparts-male-complete | Reference request | 0.015 |
| 3 | bodyparts-male-complete | Checking source file | 0.568 |
| 3 | bodyparts-male-complete | Loading anatomy | 0.116 |
| 3 | bodyparts-male-complete | Preparing view | 0.036 |
| 3 | bodyparts-male-complete | Checking anatomy | 0.100 |
| 3 | bodyparts-male-complete | Loading selection | 3.789 |
| 3 | bodyparts-male-complete | Preparing selection | 0.885 |
| 3 | bodyparts-male-complete | Opening reference | 0.355 |
| 3 | bodyparts-male-bones-study | Reference request | 0.013 |
| 3 | bodyparts-male-bones-study | Checking source file | 0.051 |
| 3 | bodyparts-male-bones-study | Loading anatomy | 0.021 |
| 3 | bodyparts-male-bones-study | Preparing view | 0.014 |
| 3 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 3 | bodyparts-male-bones-study | Loading selection | 0.282 |
| 3 | bodyparts-male-bones-study | Preparing selection | 0.049 |
| 3 | bodyparts-male-bones-study | Opening reference | 0.226 |
| 3 | hra-v1-2-female-cord-study | Reference request | 0.015 |
| 3 | hra-v1-2-female-cord-study | Checking source file | 0.034 |
| 3 | hra-v1-2-female-cord-study | Loading anatomy | 0.016 |
| 3 | hra-v1-2-female-cord-study | Preparing view | 0.018 |
| 3 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-cord-study | Loading selection | 0.170 |
| 3 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-cord-study | Opening reference | 0.034 |
| 3 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-female-vertebrae-study | Checking source file | 0.035 |
| 3 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.016 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing view | 0.016 |
| 3 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-vertebrae-study | Loading selection | 0.283 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-vertebrae-study | Opening reference | 0.013 |
| 3 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-cord-study | Checking source file | 0.017 |
| 3 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 3 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-cord-study | Opening reference | 0.015 |
| 3 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 3 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.000 |
| 3 | hra-v1-2-male-vertebrae-study | Loading selection | 0.209 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |

## Memory and interpretation

Observed process peak working set: 2,661,281,792 bytes. Maximum sampled private memory: 2,876,612,608 bytes.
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

Raw profile SHA-256: `b2dc2169772b31c4ac8f29cf0c87e8c40dd9c5282996fadd687f173bc45c7b7f`. Full native evidence retains the archive identity, tool fingerprints and host observations.
