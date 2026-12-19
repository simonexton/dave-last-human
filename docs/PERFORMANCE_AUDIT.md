# 2.11.2a.1 · Environment performance audit

18 December 2026 · Windows · Diagnostic only · Awaiting Simon’s review

**Simon’s saved Night view reproduced the slowdown.** At 5120 × 2160 the game delivered a median interval equivalent to about 96 FPS at spawn. The 120 Hz screen needs a new frame every 8.33 ms. Native resolution, soft directional shadows and detailed canopy coverage together explain most of the measured shortfall. The mixed limestone trial made little difference compared with repeated Traditional A.

| Saved spawn, Night, 2.5 m arm | Median ms | p95 | p99 | GPU ms | Render CPU ms | Draws |
|---|---:|---:|---:|---:|---:|---:|
| Original fullscreen with VSync | 10.43 | 11.00 | 11.10 | 10.09 | 0.63 | 616 |
| Same fullscreen uncapped | 10.40 | 10.86 | 11.00 | 10.01 | 0.65 | 616 |
| Uncapped with simulation paused | 10.44 | 10.58 | 10.84 | 10.01 | 0.68 | 616 |

Two 240-frame blocks each for normal and uncapped, 180 frames paused. Frame cadence is measured inside the game, not at the display. No wall, grass, lighting or camera settings changed in these rows apart from the stated VSync and pause controls.

### What limits performance

- **GPU work at native resolution.** A live NVIDIA sample reported 99% utilisation, 1725 MHz and 348 W. GPU time tracked frame time as resolution and lighting varied. Pausing normal gameplay left the same 7.03 M submitted primitives and nearly unchanged timing. At the saved spawn the physics monitor reported about 0.55 ms. There is no strong evidence for a dominant physics, script or draw-submission limit here. The viewport CPU timing excludes other game work. A per-function GDScript profile and a driver-level pass trace were unavailable. Lower resolutions can shift the balance.
- **Sunset Oak was the heaviest controlled view.** Its 11.00 ms median corresponds to about 91 FPS. A separate matched test kept all geometry but set the directional light’s angular distance to zero. GPU time fell from 10.72 to 4.53 ms. Disabling directional shadows altogether reached 3.41 ms. Hiding the oaks saved 4.09 ms. These effects overlap. Removing lamp lighting saved only 0.12 ms there and 0.17 ms on the Green at Night.
- **First investigation after approval** — compare shadow filtering and tree distance behaviour while protecting the approved atmosphere. Zero softness and missing shadows are diagnostic extremes. No measured result guarantees the same savings at acceptable quality.

A fresh menu → Play test confirmed Dave moved forward from Z 32 to 30.33 with fullscreen, VSync, Night, the original 2.5 m arm and the mixed trial restored. Project and saved preference checksums remained unchanged. No Art, Studio, approval or production changes.

## How to reproduce

- Windows, AMD Ryzen 9 5900X (12 cores, 24 threads), 32 GiB class (31.91 GiB exposed, about 17.7 GiB free at launch). RTX 3080 Ti, driver 617.14, 12,288 MiB VRAM, 8,815 MiB free before Play and 5,877 MiB in one native sample. These last two figures cover the entire desktop.
- Godot 4.8 stable 6b1d9928d, Forward+, D3D12 feature level 12_0, Jolt. Editor executable running the debug game separately with the editor open. A temporary external SceneTree driver launched the real menu and invoked Play, retaining the HUD, collisions and editor-only wall. No remote debugger, embedded editor panel or editor viewport timings. No installed Windows export templates or export preset found for a comparable release test. Exports also omit the trial. No release speedup assumed.
- Saved setup was fullscreen 5120 × 2160 at 120.04 Hz, VSync enabled, Engine limit 0, Night, 2.5 m arm and reduced motion enabled. That preference suppresses grass wind and profile transitions. Kept it throughout. Scale 1.0, 2× MSAA, no screen-space AA or TAA, anisotropy setting 3, filmic tonemap setting 2, exposure 0.84, fog and SSAO active. SSAO quality 2, half size, two blur passes, radius 0.35, intensity 0.8, multi-bounce enabled. Contact shadow option on with length zero.
- Controlled comparisons used a 4.5 m arm for continuity with the wall tests, 65° vertical FOV, 0.35 m shoulder offset, 1.3 m pivot. Set player world XZ, yaw and pivot pitch as below. Allow normal ground and camera collision to settle. Use the recorded camera origins to check framing. The Birch sweep was repeated after 1.8 seconds of arm recovery to hold one transform across all 16 cells. Other recorded origins matched within 0.01 mm. No player input during capture. The ultrawide view includes more scenery than 16∶9 at the same vertical FOV.
- Disable VSync only in the running process, keep limit 0, match the screen at native and use borderless windows below native. Verified all four physical buffers by querying the in-memory output image size at each mode, without saving captures. Discarded a failed resize pass that remained fullscreen. No scale simulation.
- Wait four seconds after invoking Play, at least 35 frames per resize, 45 after profile selection, 42 after placement and 32 before each sample block. Pool two consecutive 120-frame blocks per cell. Monotonic microsecond intervals between process frames, median and nearest-rank p95 and p99 in ms. GPU and CPU render times use Godot viewport timing. Physics and scene counters use Performance and viewport render info. Sampled counters may lag or repeat. Process time includes waiting and is unsuitable as isolated script cost. Percentiles describe short stationary samples, not loading, walking stutters or display latency. Runs were sequential, without clock locking. Small changes can reflect clock, scheduling and animation noise.

| View | Player XZ | Yaw, pitch (rad) | Native camera XYZ (m) |
|---|---|---|---|
| Spawn | 0, 32 | 0, −0.244346 | 0.35, 2.39, 36.37 |
| Lane | 3, 24 | 0.19, −0.17 | 4.18, 2.06, 28.29 |
| Wall | 2, 32 | −1.25, −0.21 | −2.07, 2.24, 33.72 |
| Pump | 0, 4 | 0, −0.22 | 0.35, 2.28, 8.39 |
| Green | −4, 2 | −0.95, −0.12 | −7.43, 1.84, 4.88 |
| Meadow | 11, 27 | −1.48, −0.12 | 6.58, 1.84, 27.75 |
| Oak | 4, 7 | 0, 0.14 | 4.09, 1.12, 8.36 |
| Birch | 18, 32 | −0.33, 0.11 | 16.88, 0.81, 36.34 |

## Resolution and frame pacing

Of 32 cells, 13 exceeded 8.33 ms median at native, three at 3840 × 2160 and none at the two smaller sizes. Across the eight native views, median frame times were 6.08 ms Morning, 6.00 ms Afternoon, 9.51 ms Sunset and 8.67 ms Night. All measured matrix p99 values were below 16.67 ms.

Medians across the 32 view/profile cells at each resolution. Each percentile column summarises the corresponding per-cell percentiles. Memory columns are whole-game Godot allocations. All times in ms.

| Width | Frame | p95 | p99 | GPU | Render CPU | Draws | Texture MiB | Video MiB |
|---|---|---|---|---|---|---|---|---|
| 5120 | 7.28 | 7.98 | 8.03 | 7.02 | 0.62 | 592 | 1934.6 | 2438.7 |
| 3840 | 6.36 | 6.94 | 7.12 | 6.16 | 0.6 | 559 | 1753.4 | 2221.1 |
| 2560 | 3.46 | 3.97 | 4.26 | 3.16 | 0.59 | 560 | 1473.3 | 1890.9 |
| 1920 | 2.37 | 3.12 | 3.19 | 2.23 | 0.54 | 559 | 1371.7 | 1772.1 |

### Frame intervals

Median / p95 / p99 in ms. Each row uses the same camera placement across resolutions.

| Profile | View | 5120 × 2160 | 3840 × 2160 | 2560 × 1440 | 1920 × 1080 |
|---|---|---|---|---|---|
| Morning | Spawn | 6.82/7.51/7.56 | 5.84/6.39/6.62 | 3.22/3.99/4.30 | 2.36/3.01/3.04 |
| Morning | Lane | 6.34/7.08/7.22 | 5.46/5.94/6.15 | 3.02/3.69/3.81 | 2.20/2.83/2.90 |
| Morning | Wall | 6.29/6.98/7.07 | 5.23/5.87/5.99 | 2.75/3.46/3.72 | 1.93/2.38/2.60 |
| Morning | Pump | 5.71/6.43/6.49 | 4.94/5.46/5.73 | 2.52/3.31/3.74 | 1.79/2.46/2.51 |
| Morning | Green | 6.36/7.07/7.18 | 5.48/6.24/6.32 | 2.93/3.73/3.84 | 2.10/2.74/2.82 |
| Morning | Meadow | 5.86/6.56/6.64 | 4.98/5.78/5.93 | 2.71/3.63/3.88 | 1.94/2.60/2.73 |
| Morning | Oak | 5.34/6.01/6.11 | 4.86/5.41/5.64 | 2.50/3.42/3.68 | 1.81/2.27/2.48 |
| Morning | Birch | 5.85/6.51/6.64 | 5.26/6.07/6.13 | 3.11/3.55/3.86 | 2.29/3.14/3.34 |
| Afternoon | Spawn | 6.68/7.33/7.46 | 5.61/6.19/6.26 | 3.04/3.95/4.15 | 2.26/2.89/2.93 |
| Afternoon | Lane | 6.15/6.52/6.75 | 5.12/5.89/6.01 | 2.73/3.57/3.64 | 1.96/2.42/2.60 |
| Afternoon | Wall | 6.26/6.91/6.94 | 5.20/5.97/6.09 | 2.76/3.61/3.97 | 1.97/2.40/2.59 |
| Afternoon | Pump | 5.62/6.28/6.38 | 4.80/5.56/5.64 | 2.48/3.41/3.68 | 1.77/2.28/2.49 |
| Afternoon | Green | 6.48/7.15/7.25 | 5.58/6.11/6.35 | 3.27/3.90/3.95 | 2.23/2.74/2.90 |
| Afternoon | Meadow | 5.83/6.50/6.55 | 5.03/5.59/5.68 | 2.66/3.60/3.90 | 1.87/2.56/2.81 |
| Afternoon | Oak | 5.32/6.03/6.09 | 4.76/5.19/5.55 | 2.50/3.30/3.68 | 1.79/2.47/2.72 |
| Afternoon | Birch | 5.84/6.51/6.57 | 5.24/6.11/6.16 | 3.05/3.60/3.90 | 2.23/2.89/3.05 |
| Sunset | Spawn | 9.57/10.12/10.30 | 7.94/8.61/8.67 | 4.37/4.87/5.09 | 2.82/3.60/3.67 |
| Sunset | Lane | 7.79/8.46/8.58 | 6.88/7.50/7.61 | 3.78/3.95/4.23 | 2.38/3.20/3.26 |
| Sunset | Wall | 9.29/9.98/10.16 | 7.84/8.47/8.57 | 4.20/4.71/4.96 | 2.63/3.43/3.57 |
| Sunset | Pump | 9.98/10.73/10.91 | 8.80/9.43/9.49 | 4.68/5.10/5.39 | 2.85/3.69/3.95 |
| Sunset | Green | 9.44/10.05/10.11 | 8.02/8.64/8.81 | 4.50/4.92/5.00 | 2.88/3.47/3.74 |
| Sunset | Meadow | 9.85/10.47/10.62 | 8.31/9.12/9.26 | 4.68/5.16/5.38 | 2.97/3.87/4.18 |
| Sunset | Oak | 11.00/11.58/11.67 | 10.64/11.35/11.43 | 5.71/6.35/6.51 | 3.64/4.24/4.36 |
| Sunset | Birch | 8.82/9.27/9.32 | 7.64/8.27/8.37 | 4.50/5.29/5.36 | 2.89/3.93/4.01 |
| Night | Spawn | 9.81/10.47/10.59 | 8.30/8.96/9.07 | 4.60/5.09/5.25 | 3.29/3.66/3.96 |
| Night | Lane | 8.51/9.05/9.28 | 7.18/7.86/7.98 | 3.65/4.49/4.64 | 2.52/3.10/3.16 |
| Night | Wall | 8.83/9.54/9.85 | 7.65/8.27/8.45 | 4.08/4.72/4.97 | 2.80/3.26/3.29 |
| Night | Pump | 8.46/9.15/9.27 | 7.55/8.22/8.32 | 4.18/4.72/4.98 | 2.64/3.40/3.73 |
| Night | Green | 9.64/10.30/10.38 | 8.60/9.20/9.36 | 4.73/5.28/5.47 | 3.25/3.49/3.66 |
| Night | Meadow | 9.29/9.87/9.94 | 8.32/8.88/9.22 | 4.45/5.02/5.26 | 2.81/3.38/3.67 |
| Night | Oak | 7.73/8.46/8.51 | 7.19/7.87/8.06 | 4.01/4.56/4.84 | 2.53/3.18/3.22 |
| Night | Birch | 8.12/8.85/8.97 | 7.46/8.11/8.23 | 4.40/5.08/5.17 | 2.88/3.60/3.68 |

### Native counters

M denotes million primitives. Visible and shadow columns come from the 3D viewport. Total includes additional work such as the HUD. Separate medians need not sum exactly.

| Profile | View | GPU ms | Render CPU ms | Physics ms | Draws | Total M | Visible M | Shadow M |
|---|---|---|---|---|---|---|---|---|
| Morning | Spawn | 6.55 | 0.64 | 0.54 | 603 | 6.898 | 1.971 | 4.923 |
| Morning | Lane | 6.07 | 0.65 | 0.59 | 623 | 7.708 | 1.804 | 5.899 |
| Morning | Wall | 6.03 | 0.47 | 0.55 | 378 | 5.843 | 1.681 | 4.157 |
| Morning | Pump | 5.44 | 0.62 | 0.51 | 652 | 3.173 | 1.019 | 2.15 |
| Morning | Green | 6.09 | 0.6 | 0.52 | 594 | 4.797 | 1.276 | 3.517 |
| Morning | Meadow | 5.6 | 0.37 | 0.79 | 187 | 3.732 | 0.993 | 2.734 |
| Morning | Oak | 5.08 | 0.61 | 1.51 | 623 | 3.148 | 1.012 | 2.131 |
| Morning | Birch | 5.59 | 0.53 | 0.53 | 493 | 6.08 | 1.996 | 4.079 |
| Afternoon | Spawn | 6.42 | 0.62 | 0.52 | 537 | 6.875 | 1.971 | 4.9 |
| Afternoon | Lane | 5.77 | 0.61 | 0.55 | 522 | 5.849 | 1.804 | 4.04 |
| Afternoon | Wall | 6.0 | 0.48 | 0.47 | 394 | 5.855 | 1.681 | 4.17 |
| Afternoon | Pump | 5.36 | 0.6 | 0.58 | 538 | 3.173 | 1.019 | 2.149 |
| Afternoon | Green | 6.22 | 0.59 | 0.54 | 575 | 5.885 | 1.276 | 4.605 |
| Afternoon | Meadow | 5.58 | 0.36 | 0.51 | 191 | 3.303 | 0.993 | 2.306 |
| Afternoon | Oak | 5.07 | 0.59 | 0.58 | 510 | 3.146 | 1.012 | 2.129 |
| Afternoon | Birch | 5.58 | 0.54 | 0.47 | 470 | 6.244 | 1.996 | 4.243 |
| Sunset | Spawn | 9.19 | 0.63 | 0.54 | 581 | 5.775 | 1.971 | 3.8 |
| Sunset | Lane | 7.52 | 0.63 | 0.55 | 574 | 4.767 | 1.804 | 2.958 |
| Sunset | Wall | 9.05 | 0.62 | 0.58 | 702 | 6.574 | 1.681 | 4.889 |
| Sunset | Pump | 9.69 | 0.64 | 0.61 | 683 | 3.152 | 1.019 | 2.129 |
| Sunset | Green | 9.02 | 0.72 | 0.6 | 871 | 6.414 | 1.276 | 5.133 |
| Sunset | Meadow | 9.39 | 0.61 | 0.61 | 659 | 7.571 | 0.993 | 6.573 |
| Sunset | Oak | 10.61 | 0.64 | 0.57 | 690 | 3.15 | 1.012 | 2.133 |
| Sunset | Birch | 8.33 | 0.63 | 0.56 | 626 | 7.331 | 1.996 | 5.33 |
| Night | Spawn | 9.52 | 0.63 | 0.49 | 591 | 6.798 | 1.971 | 4.822 |
| Night | Lane | 8.06 | 0.66 | 0.67 | 614 | 6.175 | 1.804 | 4.367 |
| Night | Wall | 8.59 | 0.59 | 0.59 | 604 | 6.987 | 1.681 | 5.301 |
| Night | Pump | 8.2 | 0.65 | 0.56 | 667 | 5.286 | 1.019 | 4.262 |
| Night | Green | 9.34 | 0.67 | 0.51 | 764 | 7.089 | 1.276 | 5.808 |
| Night | Meadow | 8.94 | 0.43 | 0.5 | 310 | 5.364 | 0.993 | 4.367 |
| Night | Oak | 7.48 | 0.62 | 0.56 | 616 | 3.647 | 1.012 | 2.63 |
| Night | Birch | 7.84 | 0.62 | 0.58 | 573 | 7.0 | 1.996 | 4.999 |

## Isolating individual costs

Each test changed one rendering factor in memory at 5120 × 2160, then restored it. Each view starts at base and finishes at end with original settings. Each row uses 150 frames after 32 settling frames, with 100 additional frames on entering a view. GPU saved is base minus test, in ms. A negative value means the test was slower. Values near zero should be read against the controls. Costs overlap and must not be summed.

- Wall compares the five mixed visuals with Wall5–7 (grey), five A (repeatA) and no wall (empty). Kept grass placement, player and camera fixed. Alternative colliders stayed away from the camera path. These are rendering deltas, not memory unloads. Repeated A saved 11–12 draws with indistinguishable GPU time. The longer greybox also occludes more scenery, explaining why removing a wall need not be cheaper than replacing it.
- Oak, birch, trees, grass and dave hide the named visuals only. TreeShadow disables all eleven detailed tree casters. VegShadow and lampShadow are deliberate no-op controls. Lamps hides only the omni lights and retains emissive panes. Sun disables directional shadows while preserving direct illumination. Hard sets the directional angular distance to zero, preserving shadow maps but changing the penumbra and potentially highlights. FullLOD sets the viewport threshold to zero to remove automatic simplification. Ssao and fog disable each effect separately. No glow, SSR or depth-of-field effect was active in this setup.

| Profile | View | Test | Frame / p95 / p99 | GPU | GPU saved | Draws | Visible M | Shadow M |
|---|---|---|---|---|---|---|---|---|
| Morning | Wall | base | 6.31/6.92/6.98 | 6.056 | +0.000 | 378 | 1.681 | 4.157 |
| Morning | Wall | grey | 6.10/6.61/6.80 | 5.827 | +0.228 | 372 | 1.576 | 3.863 |
| Morning | Wall | repeatA | 6.34/7.11/7.29 | 6.057 | -0.001 | 367 | 1.687 | 4.176 |
| Morning | Wall | empty | 6.19/6.85/6.92 | 5.944 | +0.111 | 362 | 1.575 | 3.863 |
| Morning | Wall | end | 6.31/7.05/7.13 | 6.053 | +0.003 | 378 | 1.681 | 4.157 |
| Night | Wall | base | 8.79/9.50/9.55 | 8.577 | +0.000 | 604 | 1.681 | 5.301 |
| Night | Wall | grey | 8.60/9.35/9.51 | 8.357 | +0.220 | 597 | 1.576 | 4.963 |
| Night | Wall | repeatA | 8.81/9.55/9.63 | 8.581 | -0.003 | 592 | 1.687 | 5.32 |
| Night | Wall | empty | 8.88/9.54/9.65 | 8.481 | +0.096 | 584 | 1.575 | 4.962 |
| Night | Wall | end | 9.10/9.63/9.79 | 8.571 | +0.006 | 604 | 1.681 | 5.301 |
| Morning | Spawn | base | 6.87/7.56/7.59 | 6.609 | +0.000 | 603 | 1.971 | 4.923 |
| Morning | Spawn | oak | 6.05/6.74/6.80 | 5.792 | +0.817 | 591 | 1.221 | 3.049 |
| Morning | Spawn | birch | 6.24/6.68/6.76 | 5.968 | +0.641 | 583 | 1.216 | 2.433 |
| Morning | Spawn | trees | 5.40/6.02/6.20 | 5.140 | +1.469 | 571 | 0.467 | 0.559 |
| Morning | Spawn | grass | 6.92/7.54/7.60 | 6.422 | +0.187 | 499 | 1.718 | 4.923 |
| Morning | Spawn | vegShadow | 6.92/7.47/7.60 | 6.617 | -0.008 | 603 | 1.971 | 4.923 |
| Morning | Spawn | treeShadow | 6.30/6.93/7.07 | 6.027 | +0.582 | 578 | 1.971 | 0.559 |
| Morning | Spawn | sun | 4.60/4.96/5.12 | 4.105 | +2.504 | 250 | 1.971 | 0.0 |
| Morning | Spawn | ssao | 6.49/7.18/7.28 | 6.199 | +0.410 | 603 | 1.971 | 4.923 |
| Morning | Spawn | fog | 6.89/7.53/7.60 | 6.601 | +0.009 | 603 | 1.971 | 4.923 |
| Morning | Spawn | dave | 6.86/7.53/7.64 | 6.597 | +0.012 | 598 | 1.958 | 4.872 |
| Morning | Spawn | fullLOD | 7.39/7.97/8.03 | 6.943 | -0.334 | 599 | 2.371 | 5.737 |
| Morning | Spawn | hard | 5.87/6.58/6.67 | 5.591 | +1.018 | 603 | 1.971 | 4.923 |
| Morning | Spawn | end | 6.99/7.64/7.78 | 6.583 | +0.026 | 603 | 1.971 | 4.923 |
| Night | Spawn | base | 9.96/10.59/10.70 | 9.544 | +0.000 | 591 | 1.971 | 4.822 |
| Night | Spawn | oak | 8.99/9.47/9.53 | 8.551 | +0.993 | 581 | 1.221 | 2.948 |
| Night | Spawn | birch | 9.32/9.88/9.93 | 8.924 | +0.619 | 574 | 1.216 | 2.435 |
| Night | Spawn | trees | 8.28/8.80/8.90 | 7.874 | +1.670 | 564 | 0.467 | 0.561 |
| Night | Spawn | grass | 9.66/10.20/10.29 | 9.285 | +0.259 | 487 | 1.718 | 4.822 |
| Night | Spawn | vegShadow | 9.96/10.48/10.55 | 9.554 | -0.010 | 591 | 1.971 | 4.822 |
| Night | Spawn | treeShadow | 9.42/10.11/10.20 | 9.198 | +0.346 | 571 | 1.971 | 0.561 |
| Night | Spawn | sun | 4.66/5.28/5.37 | 4.399 | +5.145 | 250 | 1.971 | 0.0 |
| Night | Spawn | ssao | 9.45/10.15/10.22 | 9.155 | +0.389 | 591 | 1.971 | 4.822 |
| Night | Spawn | fog | 9.86/10.53/10.61 | 9.562 | -0.018 | 591 | 1.971 | 4.822 |
| Night | Spawn | dave | 9.82/10.51/10.55 | 9.564 | -0.021 | 586 | 1.958 | 4.771 |
| Night | Spawn | fullLOD | 10.16/10.86/10.94 | 9.871 | -0.327 | 587 | 2.371 | 5.534 |
| Night | Spawn | hard | 6.15/6.83/6.93 | 5.895 | +3.649 | 591 | 1.971 | 4.822 |
| Night | Spawn | end | 9.82/10.53/10.68 | 9.552 | -0.008 | 591 | 1.971 | 4.822 |
| Sunset | Green | base | 9.49/10.07/10.20 | 9.076 | +0.000 | 871 | 1.276 | 5.133 |
| Sunset | Green | lamps | 9.34/9.93/10.09 | 8.985 | +0.091 | 871 | 1.276 | 5.133 |
| Sunset | Green | lampShadow | 9.57/10.05/10.12 | 9.095 | -0.019 | 871 | 1.276 | 5.133 |
| Sunset | Green | sun | 4.71/5.17/5.36 | 4.448 | +4.628 | 226 | 1.276 | 0.0 |
| Sunset | Green | ssao | 8.99/9.67/9.75 | 8.686 | +0.391 | 871 | 1.276 | 5.133 |
| Sunset | Green | end | 9.34/10.00/10.11 | 9.096 | -0.019 | 871 | 1.276 | 5.133 |
| Night | Green | base | 9.68/10.26/10.36 | 9.360 | +0.000 | 764 | 1.276 | 5.808 |
| Night | Green | lamps | 9.47/10.16/10.29 | 9.187 | +0.173 | 764 | 1.276 | 5.808 |
| Night | Green | lampShadow | 9.57/10.25/10.42 | 9.356 | +0.004 | 764 | 1.276 | 5.808 |
| Night | Green | sun | 4.71/5.15/5.47 | 4.443 | +4.917 | 226 | 1.276 | 0.0 |
| Night | Green | ssao | 9.30/9.84/9.94 | 8.942 | +0.418 | 764 | 1.276 | 5.808 |
| Night | Green | end | 9.80/10.32/10.53 | 9.363 | -0.003 | 764 | 1.276 | 5.808 |
| Sunset | Oak | base | 11.16/11.78/11.91 | 10.721 | +0.000 | 690 | 1.012 | 2.133 |
| Sunset | Oak | oak | 7.07/7.65/7.77 | 6.634 | +4.088 | 682 | 0.637 | 0.963 |
| Sunset | Oak | treeShadow | 10.21/10.77/10.82 | 9.761 | +0.961 | 680 | 1.012 | 0.308 |
| Sunset | Oak | sun | 3.67/4.40/4.48 | 3.411 | +7.310 | 211 | 1.012 | 0.0 |
| Sunset | Oak | lamps | 11.03/11.54/11.65 | 10.597 | +0.124 | 690 | 1.012 | 2.133 |
| Sunset | Oak | ssao | 10.68/11.27/11.35 | 10.353 | +0.368 | 690 | 1.012 | 2.133 |
| Sunset | Oak | hard | 4.79/5.50/5.62 | 4.532 | +6.189 | 690 | 1.012 | 2.133 |
| Sunset | Oak | end | 11.22/11.55/11.69 | 10.759 | -0.037 | 690 | 1.012 | 2.133 |
| Sunset | Birch | base | 8.82/9.28/9.37 | 8.375 | +0.000 | 626 | 1.996 | 5.33 |
| Sunset | Birch | birch | 7.42/8.10/8.15 | 7.185 | +1.190 | 604 | 0.909 | 2.493 |
| Sunset | Birch | grass | 8.36/9.05/9.13 | 8.136 | +0.239 | 534 | 1.767 | 5.33 |
| Sunset | Birch | treeShadow | 8.13/8.85/9.00 | 7.912 | +0.463 | 601 | 1.996 | 0.619 |
| Sunset | Birch | end | 8.72/9.27/9.33 | 8.372 | +0.003 | 626 | 1.996 | 5.33 |

### Lighting and shadow evidence

One directional shadow caster throughout. Four blended splits, split fractions 0.10 / 0.20 / 0.50, 65 m maximum, 4096² 16-bit directional map, soft filter quality 3 and tighter caster culling enabled. Positional atlas configured 4096² 16-bit with quadrant subdivision enum values 2/2/3/4. None of the five street lamps casts shadows. The atlas setting alone does not establish an allocation or a per-frame cost.

| Profile | Directional energy | Angular distance (°) | Active lamp nodes | Lamp energy each |
|---|---:|---:|---:|---:|
| Morning | 1.30 | 0.8 | 0 | 0 |
| Afternoon | 1.38 | 0.7 | 0 | 0 |
| Sunset | 1.14 | 1.65 | 5 | 1.932 |
| Night | 0.34 | 2.2 | 5 | 4.6 |

Each lamp has a 5.6 m range at height 2.8 m and fades between 28 and 38 m. Enabled nodes are an upper bound on lights affecting a view. Of ten possible pairs, only Bend–Green (9.92 m) and Green–Cottage (7.91 m) have overlapping range spheres by centre distance below 11.2 m. At ground level the footprint is smaller. The directional light remains active even at Night.

At Spawn, disabling directional shadows reduced GPU time by roughly 2.5 ms Morning and 5.1 ms Night. At Night the zero-angle probe alone saved 3.65 ms while draws and primitive counts were unchanged. This strongly implicates per-pixel soft lighting work. The exact filter stage was not separately timed. Removing detailed trees saved 1.67 ms at Night, while removing only their shadow casting saved about 0.35 ms. SSAO cost roughly 0.4 ms at Spawn. Fog and Dave alone had little measurable impact. A lower primitive count alone will not resolve the costly profile differences.

## Geometry and visibility

The table counts mesh nodes in the live starting scene, including off-camera objects and inactive water capacity. Copies include MultiMesh transforms, meshes count distinct resources per group, and surfaces count instanced material slots per node before rendering passes. With LOD counts surface slots containing alternate index buffers. Casters count nodes with casting enabled. Primitive meshes use face counts, imported triangle lists use base index counts. The 3.347 M total is capacity at full detail. It includes two hidden pump surfaces and 64 inactive water beads. The 25,579 actual plants are separate.

| Group | Nodes | Copies | Meshes | Tri/copy | Tri total | Surfaces | With LOD | Casters |
|---|---|---|---|---|---|---|---|---|
| plants | 525 | 25579 | 28 | varies | 771746 | 525 | 0 | 0 |
| silver_birch_full | 2 | 2 | 1 | 229990 | 459980 | 2 | 2 | 2 |
| english_oak_hero | 2 | 2 | 1 | 209896 | 419792 | 2 | 2 | 2 |
| silver_birch_young | 2 | 2 | 1 | 204848 | 409696 | 2 | 2 | 2 |
| silver_birch_thin | 2 | 2 | 1 | 195000 | 390000 | 2 | 2 | 2 |
| english_oak_thin | 2 | 2 | 1 | 164936 | 329872 | 2 | 2 | 2 |
| silver_birch_leaning | 1 | 1 | 1 | 244952 | 244952 | 1 | 1 | 1 |
| village_pump | 77 | 77 | 19 | varies | 66618 | 78 | 14 | 75 |
| wall_stone_straight_a | 2 | 2 | 1 | 22356 | 44712 | 2 | 2 | 2 |
| street_lamp | 5 | 5 | 1 | 4614 | 23070 | 10 | 5 | 5 |
| wall_stone_straight_c | 1 | 1 | 1 | 21588 | 21588 | 1 | 1 | 1 |
| wall_stone_straight_d | 1 | 1 | 1 | 21588 | 21588 | 1 | 1 | 1 |
| bicycle | 8 | 8 | 8 | varies | 20107 | 10 | 7 | 8 |
| wall_stone_straight_b | 1 | 1 | 1 | 17748 | 17748 | 1 | 1 | 1 |
| tree | 112 | 112 | 4 | varies | 15624 | 112 | 0 | 112 |
| water | 2 | 64 | 1 | 220 | 14080 | 2 | 0 | 0 |
| player | 1 | 1 | 1 | 12800 | 12800 | 1 | 1 | 1 |
| telephone_box | 1 | 1 | 1 | 11065 | 11065 | 1 | 1 | 1 |
| memorial | 1 | 1 | 1 | 8571 | 8571 | 1 | 0 | 1 |
| noticeboard | 1 | 1 | 1 | 5858 | 5858 | 1 | 1 | 1 |
| bench | 1 | 1 | 1 | 4670 | 4670 | 1 | 1 | 1 |
| village_stocks | 1 | 1 | 1 | 4648 | 4648 | 1 | 1 | 1 |
| postbox | 1 | 1 | 1 | 3722 | 3722 | 1 | 1 | 1 |
| litter_bin | 1 | 1 | 1 | 3624 | 3624 | 2 | 2 | 1 |
| DistantHills | 20 | 20 | 2 | 168 | 3360 | 20 | 0 | 20 |
| barrel_planter | 2 | 2 | 2 | varies | 3224 | 2 | 2 | 2 |
| Lane | 29 | 29 | 15 | varies | 2868 | 29 | 0 | 29 |
| fingerpost | 3 | 3 | 3 | varies | 2846 | 3 | 3 | 3 |
| cottage | 136 | 136 | 21 | varies | 2568 | 136 | 0 | 136 |
| bollard | 2 | 2 | 1 | 1150 | 2300 | 2 | 2 | 2 |
| stone_wall | 132 | 132 | 2 | 12 | 1584 | 132 | 0 | 132 |
| campervan | 29 | 29 | 12 | varies | 1356 | 29 | 0 | 29 |
| VillageGreen | 1 | 1 | 1 | 288 | 288 | 1 | 0 | 1 |
| crate | 15 | 15 | 2 | 12 | 180 | 15 | 0 | 15 |
| PumpApron | 1 | 1 | 1 | 120 | 120 | 1 | 0 | 1 |
| Field | 1 | 1 | 1 | 12 | 12 | 1 | 0 | 1 |
| Atmosphere | 1 | 1 | 1 | 2 | 2 | 1 | 0 | 0 |

- The four oaks and seven birches account for 2,254,292 base triangles. Birch Leaning has the largest individual tree mesh. The 5 limestone sections total 105,636. A, C, B, D, A use four resources. The player entry is Dave V2. Inactive GLBs checked separately have one primitive each. Nigel V2 has 22,740 triangles, spanner 19,602, duster 9,900, biscuit 1,898 and tape 1,518. Their in-use shadows and animation costs were outside this stationary start-state sample.
- Three greybox cottages use 136 mesh nodes despite only 2,568 triangles. Twenty-two placeholder walls, 28 placeholder trees and five crates similarly use many shared small parts. Shared resource identity saves memory. Distinct transforms, material overrides, shadow passes and lights can still cost submissions. Preserve separate working parts and collision when testing merges. Lamp glass uses individual emission overrides.
- A frame does not submit every base triangle exactly once. Frustum and range rejection, automatic LOD and invisible objects subtract work. Repeated instances, shadow cascades, other passes and UI can add submissions. The counter measures submitted primitives, not pixels shaded or unique art triangles. Morning spawn submitted 1.97 M visible and 4.92 M shadow primitives for 6.90 M total. Sunset Oak submitted only 3.15 M total yet took much longer.
- Godot occlusion culling was off. No finite end range on the detailed trees, walls, player or furniture. Grass uses shared MultiMesh tiles 10 m across, 28 mesh resources, shader distances 12 and 27 m and observed batch ends 19.86–34.80 m including padding. Frustum culling applies to a batch as a unit. Keep cells local.
- LOD threshold 1 pixel, mesh LOD bias 1 on sampled meshes. Hero oak has 104,946 and 75,380 triangle alternatives, Thin 82,450 and 41,194. Birch variants offer three to five lower levels. A has seven from 11,178 down to 12, Dave five from 6,399 down to 557. These are available index buffers, not guaranteed transitions.

### What the renderer actually chose

Single real meshes on a separate test grid under Morning lighting, native resolution, 65° FOV, camera level, far 350 m, root depth along −Z. Visible primitive deltas after subtracting the two-primitive empty control. These observations apply to that projection and placement.

| Mesh | 8 m | 32 m | 64 m | 128 m | 256 m | 32 m behind |
|---|---:|---:|---:|---:|---:|---:|
| Hero oak | 209896 | 209896 | 209896 | 209896 | 209896 | 0 |
| Leaning birch | 244952 | 244952 | 244952 | 122476 | 61226 | 0 |
| Traditional A | 22356 | 11178 | 5588 | 2794 | 1396 | 0 |

Frustum rejection worked behind the camera. Hero retained full geometry to 256 m despite two imported alternatives. At 8 m Hero contributed another 839,584 shadow primitives, equivalent to four full copies. At 64 m it contributed 209,896, and at 128 m zero. Caster size, overlap and split selection matter. Test real tree silhouettes at intermediate distances before relying on automatic LOD.

## Textures and VRAM

Read back the active 3D materials by resource identity. The 90 distinct texture resources returned 90 distinct SHA-256 hashes over mip payloads. All carried mips. This checks exact data duplicates within that set. It cannot exclude similar art, alternate encodings, unused files, UI, hidden materials or allocation overhead. Reusing the trees and walls already reuses their maps.

| Allocation | Measured mip payload | Interpretation |
|---|---:|---|
| Memorial | 132 MiB | Two uncompressed RGB8 4K maps at 64 MiB each, plus 4 MiB 1K packed map |
| Pump and two troughs | 128 MiB | Three 4K sets, BC1 colour and packed, BC5 normal |
| Two oak types | 128 MiB | Six 4K BC7 maps, about 21.33 MiB each |
| Four limestone types | 64 MiB | 12 × 2K BC7 including normals and packed maps |
| Four birch types | 64 MiB | 12 × 2K BC7 |
| Dave | 42.67 MiB | 4K colour and packed BC1 plus BC5 normal |
| All sampled material textures | 702.63 MiB | Sum of image bytes including mips, before possible driver conversion |

Across these materials 15 normal maps use RGTC RG (BC5), ten use BPTC RGBA (BC7) and one RGB8. Roughness slots use 15 BC1, ten BC7 and one RGB8. The five 1254-square ground colour/detail pairs use RGB8 and RGBA8. Do not assume that similar-looking roughness maps are interchangeable. Packed channels, UV placement and stone weathering are asset-specific.

Godot’s texture counter includes far more than these materials. Holding the scene constant, native consumed about 563 MiB more texture allocation than 1080p. Size-dependent buffers including depth, multisampling and screen effects contribute. The gap also includes textures outside this scan. The difference between reported video and texture totals includes buffers and other allocations. Neither counter represents all desktop VRAM. Free memory and the absence of a measured allocation cliff argue against exhaustion here. No residency trace or long traversal was captured.

## Population experiments and the 500 × 500 m world

Temporary isolated grid 1 km east of the village, same game process, HUD, Morning profile, 5120 × 2160, 65° camera at height 4 m pitched −0.12 rad and plain ground. Existing village logic remained loaded. A separate branch held one population at a time. Each row used 70 settling frames then 180 samples. Blank pools the first and last controls. Scene setup and loading spikes excluded. Entries above the blank row are extra full-village checks, with the saved 2.5 m Night spawn or controlled camera as named. Paused suspends pausable gameplay with the same rendered frame contents. Check → grassOnly hides only LivingGrass.

| Profile | View | Test | Frame / p95 / p99 | GPU | Render CPU | Draws | Visible M | Shadow M |
|---|---|---|---|---|---|---|---|---|
| Night | Saved | uncapped | 10.40/10.86/11.00 | 10.009 | 0.65 | 616 | 2.081 | 4.945 |
| Night | Saved | paused | 10.44/10.58/10.84 | 10.012 | 0.68 | 616 | 2.081 | 4.945 |
| Night | Spawn | check | 9.86/10.57/10.75 | 9.551 | 0.65 | 591 | 1.971 | 4.822 |
| Night | Spawn | grassOnly | 9.71/10.18/10.28 | 9.285 | 0.52 | 487 | 1.718 | 4.822 |
| Sunset | Birch | check | 8.56/9.24/9.30 | 8.352 | 0.65 | 626 | 1.996 | 5.33 |
| Sunset | Birch | grassOnly | 8.43/9.05/9.17 | 8.113 | 0.49 | 534 | 1.767 | 5.33 |
| Morning | blank | 0 | 2.85/3.30/3.39 | 2.613 | 0.26 | 28 | 0.0 | 0.0 |
| Morning | tree | 4 | 4.15/4.72/4.95 | 3.887 | 0.27 | 43 | 0.707 | 2.019 |
| Morning | tree | 24 | 6.17/6.72/6.97 | 5.816 | 0.28 | 63 | 3.924 | 6.599 |
| Morning | wall | 20 | 3.21/3.63/3.71 | 2.963 | 0.28 | 67 | 0.239 | 0.477 |
| Morning | wall | 100 | 3.65/4.10/4.20 | 3.402 | 0.3 | 95 | 0.872 | 1.527 |
| Morning | bench | 80 | 3.24/3.67/3.85 | 2.999 | 0.27 | 38 | 0.374 | 0.701 |
| Morning | cottage | 16 | 3.30/3.73/3.79 | 3.056 | 0.49 | 345 | 0.013 | 0.022 |
| Morning | plants | 1 | 2.99/3.43/3.62 | 2.753 | 0.31 | 101 | 0.165 | 0.0 |
| Morning | plants | 4 | 3.40/3.87/4.05 | 3.158 | 0.42 | 320 | 0.659 | 0.0 |

- Trees use four columns, one each of Hero, Full, Thin oak and Young birch. Spacing 8 m, rows beginning 14 m away. Going from four to 24 trees added 1.93 ms median GPU here. High-detail trees deserve a visibility budget before adding a valley of them.
- Walls repeat AcbD in 40 m rows at 8 m spacing starting 14 m away. Twenty to 100 sections (40 to 200 m) added 0.44 ms GPU in this arrangement. This is dense parallel coverage. Along a lane many sections would be off-camera. Share the four sets and test grouping by variant within short cells.
- Eighty complete bench scenes in ten columns at 3 m spacing added about 0.39 ms GPU over blank. Sixteen greybox cottages in four columns at 12 m spacing added 317 draws and about 0.23 ms render CPU. Finished cottage costs remain unknown. Keep doors and interactive pieces independent. Static shell batching offers a clear experiment.
- Plants use one or four offset copies of the same 525 existing MultiMesh batches, 25,579 or 102,316 transforms. This tests local density and submission, with the same distance culling. Quadrupling raised draws 101 → 320 and GPU 2.75 → 3.16 ms. Overlapping layers are synthetic. No moving camera or runtime scattering here.
- These are steady-state comparisons. They cannot be added linearly. A quarter square kilometre has 2,500 possible 10 m squares. Eagerly creating all collision, plant batches, observations and interior objects risks startup and CPU overhead even with effective rendering culls. Measure active cells on a route, including backtracking and persistence, before expanding. A dense village and an open meadow have different visibility.

## Production decisions for review

These are provisional review thresholds derived from this desktop, not accepted targets or universal limits. For 120 Hz the whole-frame allowance is 8.33 ms, for 90 FPS 11.11 ms and for 60 FPS 16.67 ms. Choose a target and evaluate p95 and p99 on the route before promising it. At 120 Hz the current native worst views already exceed the allowance, leaving no guaranteed expansion headroom.

| Proposed review trigger | Reason |
|---|---|
| Straight module above 23k triangles, one surface or 16 MiB per unique set | Existing A–D demonstrate this envelope. Repeated instances should add no new maps. |
| Detailed tree above 210k triangles or one surface, or still at full detail at 64 m | Most current tree types are near this scale. Check visible and shadow cost separately. Require a demonstrated distant transition before mass planting. |
| Ordinary prop above 10k triangles, two surfaces or one 2K set | Most street furniture fits. Allow measured exceptions for working or focal assets. |
| Cottage shell above 4 main opaque material groups or a new 4K set | Proposed first prototype gate. Measure a street of 16 before setting a triangle limit. Preserve moving components. |
| Dense planting above the tested 525 batches or 25,579 transforms per comparable active area | Recheck on-foot visibility and CPU submission. Total world area is a poor guide to local cost. |
| A new district raises a matched view above 900 draws or 2 GiB Godot texture allocation | Diagnostic checkpoints near today's heavy views, not hardware ceilings. Always check frame time too. |

### A · Preserve current appearance

| Priority and action | Expected benefit | Effort | Visual risk |
|---|---|---|---|
| 1. Keep shared wall, tree and prop resources. Add duplicate and import checks at handoff. | Avoid another full set per copy. No material duplicates found to remove today. | Low | None |
| 2. Batch identical static parts by small cell and material, preserving transforms and interactions. Start with cottage trim. | Reduce submission where the cottage grid added 317 draws. Confirm identical shading and culling. | Medium | Low |
| 3. Keep dormant interactables event-driven, defer unused interiors and measure wake-up. | Limit growth in idle logic and memory. Current scripts show no demonstrated urgent saving. | Medium | None if state survives |

### B · Require visual comparison

| Priority and action | Expected benefit | Effort | Visual risk |
|---|---|---|---|
| 1. Compare directional filter quality, angular softness, split placement and distance separately at Sunset and Night. | Largest measured opportunity. Complete shadow removal is a diagnostic bound only. | Medium | High, especially contact and distant transitions |
| 2. Test authored distant tree levels and simpler distant shadow casters. | Reduce repeated canopy geometry where imported levels stay unused. | High | Medium to high, silhouette and shadow popping |
| 3. Compare memorial GPU compression and inspect normals, engraved detail and mip transitions. | Target the largest uncompressed pair. Primarily memory relief. | Low | Medium |
| 4. Compare lower-cost ambient occlusion settings after shadows. | Smaller opportunity given roughly 0.4 ms for the whole effect in sampled views. | Low | Medium, contact depth |

### C · Optional player settings

| Priority and action | Expected benefit | Effort | Visual risk |
|---|---|---|---|
| 1. Offer a 3D resolution scale while retaining native UI and aspect. | Less pixel work. Window results are directional evidence only. | Medium | Medium, softness and shimmer |
| 2. Offer independently reviewed shadow and AA presets. | Give slower GPUs a choice. AA savings were not isolated. | Medium | Medium to high |
| 3. Consider 60/90/120 caps with clear VSync behaviour. | More predictable load when sustainable. No additional raw throughput. | Low | Low, cadence depends on display |

### D · Longer-term world work

| Priority and action | Expected benefit | Effort | Visual risk |
|---|---|---|---|
| 1. Stream district cells with prefetch and persistent repair state. Profile traversal and backtracking. | Bound resident resources and active scene complexity. | High | Medium, late arrivals |
| 2. Combine distant buildings by block, test conservative occluders behind opaque streets. | Reduce long sightline submissions where geometry actually screens other assets. | High | Medium, gaps or disappearing objects |
| 3. Stream plant batches and nearby collision separately with overlap margins. | Bound CPU and physics growth while retaining near interaction. | High | Medium, popping and contact errors |

**Suggested sequence after review** — choose a frame target, capture a release-equivalent moving route with the same wall population, then compare shadows first, trees second and a cottage block third. Keep appearance approval separate from profiling. No optimisation, Studio update or Art promotion is part of this audit.
