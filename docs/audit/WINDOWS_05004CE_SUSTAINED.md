# Native Windows rendering observations

Recorded UTC: 2026-11-29T18:46:21.362209+00:00.

Source revision: `05004cee40e7be0cf8a5a9cb52123fecbb93bd50`. Archive: `PraxisCorporis-Windows-x64-private.zip`
(670,412,054 bytes), SHA-256 `4aead181a2dbb5ee059e1a4cb8d844614e0666981cadaa4689ce5ace40fa6ec8`.

Engine: 4.7.2.stable.official.ed1daf0bf. OS: Microsoft Windows 11 Home, 10.0.26300 (build 26300).
CPU: AMD Ryzen 5 PRO 6650U with Radeon Graphics. Reported physical RAM: 15,859,003,392 bytes.
Actual rendering adapter: AMD Radeon(TM) Graphics; gl_compatibility, graphics API/driver 3.3.0 Core Profile Context 25.10.37.03.260407.

Configuration: 60-second samples, 2-second stationary warmups, 3 repetitions at a 1920 × 1080 window.
Scene view: expanded; 3D rendering resolution: 100% of displayed pixels.
Each sample orbits at 0.5 rad/s. Frame intervals use post-draw callbacks and nearest-rank percentiles.
Operator context: Mains power (Windows reported the battery on AC). Started unattended from Claude Code at 11:46 local after the PC had no keyboard or mouse input for 31 minutes and total CPU below 12% for 3 minutes. Foreground use and background work during the run were not observed.

## Navigation cadence

Ranges below are the minimum/maximum across separate repetitions, not pooled percentiles. The maximum interval and >100 ms counts retain outliers.

Focused samples retained window focus throughout the entire sample. FPS ranges retain all samples.

| Reference | Scene | Focused samples | Cadence FPS range | p95 ms range | p99 ms range | Maximum ms | >33.33 ms frames | >100 ms frames |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| female | whole-body orbit | 2/3 | 55.7–59.9 | 17.17–23.71 | 17.53–29.97 | 39.81 | 11 | 0 |
| female | chest orbit with faded lungs and local labels | 2/3 | 59.4–59.9 | 20.05–26.65 | 20.93–30.01 | 73.70 | 15 | 0 |
| female | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 17.72–17.95 | 18.54–18.58 | 38.90 | 1 | 0 |
| male | whole-body orbit | 2/3 | 57.7–59.9 | 17.28–22.68 | 17.71–29.10 | 40.14 | 11 | 0 |
| male | chest orbit with faded lungs and local labels | 2/3 | 56.9–59.9 | 19.22–28.57 | 20.28–39.96 | 80.04 | 80 | 0 |
| male | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 17.64–17.97 | 18.60–22.70 | 42.68 | 2 | 0 |
| bodyparts-male-complete | whole-body orbit | 2/3 | 37.2–54.3 | 20.19–33.02 | 23.50–43.18 | 96.31 | 111 | 0 |
| bodyparts-male-complete | chest orbit with faded lungs and local labels | 2/3 | 44.1–54.8 | 32.67–38.66 | 36.48–50.03 | 118.52 | 629 | 5 |
| bodyparts-male-complete | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 17.75–17.92 | 18.43–18.67 | 27.15 | 0 | 0 |
| bodyparts-male-bones-study | whole-body orbit | 2/3 | 59.9–59.9 | 17.88–17.93 | 18.54–18.57 | 26.98 | 0 | 0 |
| bodyparts-male-bones-study | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 17.94–17.96 | 18.54–18.59 | 23.18 | 0 | 0 |
| hra-v1-2-female-cord-study | whole-body orbit | 2/3 | 59.9–59.9 | 17.94–18.06 | 18.68–18.76 | 21.72 | 0 | 0 |
| hra-v1-2-female-cord-study | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 18.03–18.06 | 18.66–18.70 | 22.10 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | whole-body orbit | 2/3 | 59.9–59.9 | 17.87–18.03 | 18.59–18.76 | 25.13 | 0 | 0 |
| hra-v1-2-female-vertebrae-study | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 18.00–18.11 | 18.77–18.79 | 22.37 | 0 | 0 |
| hra-v1-2-male-cord-study | whole-body orbit | 2/3 | 59.9–59.9 | 17.93–17.99 | 18.54–18.69 | 19.97 | 0 | 0 |
| hra-v1-2-male-cord-study | isolated supplied-part orbit | 2/3 | 59.9–59.9 | 17.95–18.08 | 18.58–18.70 | 25.11 | 0 | 0 |
| hra-v1-2-male-vertebrae-study | whole-body orbit | 1/3 | 59.9–59.9 | 17.91–18.04 | 18.73–18.81 | 35.28 | 1 | 0 |
| hra-v1-2-male-vertebrae-study | isolated supplied-part orbit | 1/3 | 59.9–60.0 | 17.69–18.06 | 18.63–18.67 | 24.64 | 0 | 0 |

57 samples retain 200,611 rendered intervals over 3420.48 measured seconds.
Actual 3D viewport sizes: 1920 × 1080.
Window focus held throughout 36/57 samples.
Recorded VSync modes: [1]; 3D MSAA modes: [1]; engine max FPS: 0.

## Loading and process gaps

Each repetition visits all 8 references. Revisit loads can reuse resources and OS caches. Raw process intervals include partial start/end boundaries and sum to switch wall time.

| Repeat | Reference | Wall seconds | Verified/prepared seconds | Largest process gap ms | Gaps >100 ms | Next post-draw delay ms |
|---:|---|---:|---:|---:|---:|---:|
| 1 | female | 4.784 | 4.682 | 300.21 | 5 | 668.42 |
| 1 | male | 3.701 | 3.593 | 231.42 | 1 | 83.11 |
| 1 | bodyparts-male-complete | 5.886 | 5.717 | 365.61 | 3 | 56.31 |
| 1 | bodyparts-male-bones-study | 0.659 | 0.611 | 211.30 | 1 | 36.57 |
| 1 | hra-v1-2-female-cord-study | 0.289 | 0.269 | 58.21 | 0 | 10.08 |
| 1 | hra-v1-2-female-vertebrae-study | 0.378 | 0.358 | 61.16 | 0 | 8.57 |
| 1 | hra-v1-2-male-cord-study | 0.106 | 0.087 | 23.74 | 0 | 9.78 |
| 1 | hra-v1-2-male-vertebrae-study | 0.317 | 0.298 | 53.60 | 0 | 10.14 |
| 2 | female | 4.555 | 4.484 | 355.93 | 5 | 36.80 |
| 2 | male | 3.643 | 3.538 | 239.78 | 1 | 36.87 |
| 2 | bodyparts-male-complete | 5.887 | 5.716 | 349.25 | 4 | 54.15 |
| 2 | bodyparts-male-bones-study | 0.666 | 0.616 | 218.41 | 1 | 45.76 |
| 2 | hra-v1-2-female-cord-study | 0.297 | 0.274 | 59.51 | 0 | 9.90 |
| 2 | hra-v1-2-female-vertebrae-study | 0.373 | 0.354 | 59.51 | 0 | 10.86 |
| 2 | hra-v1-2-male-cord-study | 0.110 | 0.089 | 22.76 | 0 | 8.37 |
| 2 | hra-v1-2-male-vertebrae-study | 0.313 | 0.296 | 52.98 | 0 | 10.23 |
| 3 | female | 7.190 | 7.072 | 513.83 | 8 | 85.45 |
| 3 | male | 3.866 | 3.748 | 262.53 | 2 | 45.03 |
| 3 | bodyparts-male-complete | 7.820 | 7.570 | 567.59 | 6 | 113.59 |
| 3 | bodyparts-male-bones-study | 0.685 | 0.634 | 238.97 | 1 | 26.14 |
| 3 | hra-v1-2-female-cord-study | 0.312 | 0.292 | 58.02 | 0 | 12.47 |
| 3 | hra-v1-2-female-vertebrae-study | 0.395 | 0.376 | 60.78 | 0 | 11.87 |
| 3 | hra-v1-2-male-cord-study | 0.106 | 0.086 | 23.05 | 0 | 10.39 |
| 3 | hra-v1-2-male-vertebrae-study | 0.323 | 0.305 | 54.79 | 0 | 15.89 |

Stage durations are adjacent transition differences, including scheduling and intervening work. They do not isolate CPU execution cost or independently establish the first visible frame.

| Repeat | Reference | Stage | Seconds to next transition |
|---:|---|---|---:|
| 1 | female | Reference request | 0.042 |
| 1 | female | Checking source file | 0.501 |
| 1 | female | Loading anatomy | 0.091 |
| 1 | female | Preparing view | 0.023 |
| 1 | female | Checking anatomy | 0.019 |
| 1 | female | Loading selection | 3.631 |
| 1 | female | Preparing selection | 0.378 |
| 1 | female | Opening reference | 0.099 |
| 1 | male | Reference request | 0.014 |
| 1 | male | Checking source file | 0.317 |
| 1 | male | Loading anatomy | 0.060 |
| 1 | male | Preparing view | 0.014 |
| 1 | male | Checking anatomy | 0.015 |
| 1 | male | Loading selection | 2.675 |
| 1 | male | Preparing selection | 0.374 |
| 1 | male | Opening reference | 0.231 |
| 1 | bodyparts-male-complete | Reference request | 0.013 |
| 1 | bodyparts-male-complete | Checking source file | 0.550 |
| 1 | bodyparts-male-complete | Loading anatomy | 0.117 |
| 1 | bodyparts-male-complete | Preparing view | 0.032 |
| 1 | bodyparts-male-complete | Checking anatomy | 0.099 |
| 1 | bodyparts-male-complete | Loading selection | 3.823 |
| 1 | bodyparts-male-complete | Preparing selection | 0.887 |
| 1 | bodyparts-male-complete | Opening reference | 0.364 |
| 1 | bodyparts-male-bones-study | Reference request | 0.014 |
| 1 | bodyparts-male-bones-study | Checking source file | 0.051 |
| 1 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 1 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 1 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 1 | bodyparts-male-bones-study | Loading selection | 0.292 |
| 1 | bodyparts-male-bones-study | Preparing selection | 0.055 |
| 1 | bodyparts-male-bones-study | Opening reference | 0.211 |
| 1 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 1 | hra-v1-2-female-cord-study | Checking source file | 0.033 |
| 1 | hra-v1-2-female-cord-study | Loading anatomy | 0.017 |
| 1 | hra-v1-2-female-cord-study | Preparing view | 0.017 |
| 1 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-female-cord-study | Loading selection | 0.174 |
| 1 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-cord-study | Opening reference | 0.031 |
| 1 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-female-vertebrae-study | Checking source file | 0.034 |
| 1 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.016 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing view | 0.017 |
| 1 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-female-vertebrae-study | Loading selection | 0.282 |
| 1 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-female-vertebrae-study | Opening reference | 0.012 |
| 1 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 1 | hra-v1-2-male-cord-study | Checking source file | 0.017 |
| 1 | hra-v1-2-male-cord-study | Loading anatomy | 0.016 |
| 1 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 1 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 1 | hra-v1-2-male-cord-study | Loading selection | 0.023 |
| 1 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-cord-study | Opening reference | 0.016 |
| 1 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 1 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 1 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 1 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.000 |
| 1 | hra-v1-2-male-vertebrae-study | Loading selection | 0.210 |
| 1 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 1 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 2 | female | Reference request | 0.015 |
| 2 | female | Checking source file | 0.434 |
| 2 | female | Loading anatomy | 0.084 |
| 2 | female | Preparing view | 0.024 |
| 2 | female | Checking anatomy | 0.017 |
| 2 | female | Loading selection | 3.511 |
| 2 | female | Preparing selection | 0.372 |
| 2 | female | Opening reference | 0.098 |
| 2 | male | Reference request | 0.015 |
| 2 | male | Checking source file | 0.317 |
| 2 | male | Loading anatomy | 0.067 |
| 2 | male | Preparing view | 0.026 |
| 2 | male | Checking anatomy | 0.017 |
| 2 | male | Loading selection | 2.593 |
| 2 | male | Preparing selection | 0.370 |
| 2 | male | Opening reference | 0.239 |
| 2 | bodyparts-male-complete | Reference request | 0.014 |
| 2 | bodyparts-male-complete | Checking source file | 0.568 |
| 2 | bodyparts-male-complete | Loading anatomy | 0.116 |
| 2 | bodyparts-male-complete | Preparing view | 0.032 |
| 2 | bodyparts-male-complete | Checking anatomy | 0.090 |
| 2 | bodyparts-male-complete | Loading selection | 3.826 |
| 2 | bodyparts-male-complete | Preparing selection | 0.895 |
| 2 | bodyparts-male-complete | Opening reference | 0.347 |
| 2 | bodyparts-male-bones-study | Reference request | 0.013 |
| 2 | bodyparts-male-bones-study | Checking source file | 0.050 |
| 2 | bodyparts-male-bones-study | Loading anatomy | 0.017 |
| 2 | bodyparts-male-bones-study | Preparing view | 0.018 |
| 2 | bodyparts-male-bones-study | Checking anatomy | 0.001 |
| 2 | bodyparts-male-bones-study | Loading selection | 0.289 |
| 2 | bodyparts-male-bones-study | Preparing selection | 0.059 |
| 2 | bodyparts-male-bones-study | Opening reference | 0.218 |
| 2 | hra-v1-2-female-cord-study | Reference request | 0.016 |
| 2 | hra-v1-2-female-cord-study | Checking source file | 0.031 |
| 2 | hra-v1-2-female-cord-study | Loading anatomy | 0.018 |
| 2 | hra-v1-2-female-cord-study | Preparing view | 0.016 |
| 2 | hra-v1-2-female-cord-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-female-cord-study | Loading selection | 0.177 |
| 2 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-cord-study | Opening reference | 0.036 |
| 2 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 2 | hra-v1-2-female-vertebrae-study | Checking source file | 0.035 |
| 2 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.015 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing view | 0.016 |
| 2 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.000 |
| 2 | hra-v1-2-female-vertebrae-study | Loading selection | 0.281 |
| 2 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-female-vertebrae-study | Opening reference | 0.008 |
| 2 | hra-v1-2-male-cord-study | Reference request | 0.017 |
| 2 | hra-v1-2-male-cord-study | Checking source file | 0.014 |
| 2 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-cord-study | Preparing view | 0.018 |
| 2 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 2 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-cord-study | Opening reference | 0.019 |
| 2 | hra-v1-2-male-vertebrae-study | Reference request | 0.014 |
| 2 | hra-v1-2-male-vertebrae-study | Checking source file | 0.051 |
| 2 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.017 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing view | 0.016 |
| 2 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 2 | hra-v1-2-male-vertebrae-study | Loading selection | 0.207 |
| 2 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 2 | hra-v1-2-male-vertebrae-study | Opening reference | 0.006 |
| 3 | female | Reference request | 0.014 |
| 3 | female | Checking source file | 0.835 |
| 3 | female | Loading anatomy | 0.133 |
| 3 | female | Preparing view | 0.027 |
| 3 | female | Checking anatomy | 0.026 |
| 3 | female | Loading selection | 5.589 |
| 3 | female | Preparing selection | 0.404 |
| 3 | female | Opening reference | 0.162 |
| 3 | male | Reference request | 0.015 |
| 3 | male | Checking source file | 0.350 |
| 3 | male | Loading anatomy | 0.075 |
| 3 | male | Preparing view | 0.017 |
| 3 | male | Checking anatomy | 0.017 |
| 3 | male | Loading selection | 2.756 |
| 3 | male | Preparing selection | 0.374 |
| 3 | male | Opening reference | 0.262 |
| 3 | bodyparts-male-complete | Reference request | 0.029 |
| 3 | bodyparts-male-complete | Checking source file | 0.747 |
| 3 | bodyparts-male-complete | Loading anatomy | 0.250 |
| 3 | bodyparts-male-complete | Preparing view | 0.038 |
| 3 | bodyparts-male-complete | Checking anatomy | 0.126 |
| 3 | bodyparts-male-complete | Loading selection | 5.153 |
| 3 | bodyparts-male-complete | Preparing selection | 0.914 |
| 3 | bodyparts-male-complete | Opening reference | 0.563 |
| 3 | bodyparts-male-bones-study | Reference request | 0.012 |
| 3 | bodyparts-male-bones-study | Checking source file | 0.051 |
| 3 | bodyparts-male-bones-study | Loading anatomy | 0.015 |
| 3 | bodyparts-male-bones-study | Preparing view | 0.020 |
| 3 | bodyparts-male-bones-study | Checking anatomy | 0.002 |
| 3 | bodyparts-male-bones-study | Loading selection | 0.286 |
| 3 | bodyparts-male-bones-study | Preparing selection | 0.060 |
| 3 | bodyparts-male-bones-study | Opening reference | 0.238 |
| 3 | hra-v1-2-female-cord-study | Reference request | 0.014 |
| 3 | hra-v1-2-female-cord-study | Checking source file | 0.049 |
| 3 | hra-v1-2-female-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-female-cord-study | Preparing view | 0.017 |
| 3 | hra-v1-2-female-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-cord-study | Loading selection | 0.173 |
| 3 | hra-v1-2-female-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-cord-study | Opening reference | 0.038 |
| 3 | hra-v1-2-female-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-female-vertebrae-study | Checking source file | 0.050 |
| 3 | hra-v1-2-female-vertebrae-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing view | 0.016 |
| 3 | hra-v1-2-female-vertebrae-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-female-vertebrae-study | Loading selection | 0.282 |
| 3 | hra-v1-2-female-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-female-vertebrae-study | Opening reference | 0.013 |
| 3 | hra-v1-2-male-cord-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-cord-study | Checking source file | 0.017 |
| 3 | hra-v1-2-male-cord-study | Loading anatomy | 0.017 |
| 3 | hra-v1-2-male-cord-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-cord-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-cord-study | Loading selection | 0.022 |
| 3 | hra-v1-2-male-cord-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-cord-study | Opening reference | 0.016 |
| 3 | hra-v1-2-male-vertebrae-study | Reference request | 0.015 |
| 3 | hra-v1-2-male-vertebrae-study | Checking source file | 0.050 |
| 3 | hra-v1-2-male-vertebrae-study | Loading anatomy | 0.016 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing view | 0.017 |
| 3 | hra-v1-2-male-vertebrae-study | Checking anatomy | 0.001 |
| 3 | hra-v1-2-male-vertebrae-study | Loading selection | 0.216 |
| 3 | hra-v1-2-male-vertebrae-study | Preparing selection | 0.002 |
| 3 | hra-v1-2-male-vertebrae-study | Opening reference | 0.007 |

## Memory and interpretation

Observed process peak working set: 2,652,688,384 bytes. Maximum sampled private memory: 2,871,836,672 bytes.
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

Raw profile SHA-256: `1c249fec1f02f45ae76bc070d85f094046b7e709d955921462f929d8479a304f`. Full native evidence retains the archive identity, tool fingerprints and host observations.
