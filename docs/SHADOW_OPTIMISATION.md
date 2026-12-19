# 2.11.2a.2 · Directional shadow comparison

18–19 December 2026 · Development builds · **Investigation concluded in 2.11.2a.3.** The measurements and screenshots below retain the original test names. Ultra preserves the approved Original appearance.

[Compare screenshots](../../Art/Environment/Skies/Review/Shadow_2.11.2a.2/index.html) · [Full measurements](shadow_benchmarks.csv) · [Baseline audit](PERFORMANCE_AUDIT.md) · [Walking route](../tests/performance/shadow_route.gd)

## Player settings · 2.11.2a.3

1. Open **Settings → Display → Graphics Quality** from the main menu or pause menu. Cycle Low (Performance), Medium (Balanced), High (Quality) and Ultra (Original). Only shadows change. The preview is immediate and independent of Time of Day.
2. **F3** shows or hides statistics. **F4** switches between compact and detailed. Detail includes current mode, lighting profile, FPS, half-second average and maximum frame interval, most recent available viewport GPU time, physical 3D resolution and scene counters. Wait for counters to settle after switching. The GPU field reads N/A until a usable sample is available.
3. Use the existing Display → Time of Day control. Compare Dave’s boots and the lamp plinth, walk up the lane with WASD, rotate the mouse across the wall and watch the dappled edges under OakApproach at Sunset. Try the pump, bench, meadow and Night spawn. Look for a line moving across the ground as the camera passes between shadow maps.
4. **Apply** saves the choice. **Cancel** restores the saved preview. Choose **Ultra** and Apply to restore the approved shadows. New settings and Restore Defaults select Medium provisionally. Explicit values persist across sessions. J no longer changes graphics.

At native resolution Medium brought all 32 standard stationary medians within 8.33 ms, including Sunset Oak at 6.39 ms. Its Night spawn p95 still crossed the limit with both arm lengths. High keeps blended transitions. Low leaves more headroom but samples less of each soft edge. Resolution scaling, advanced graphics controls, tree LOD and further optimisation are deferred.

## What changes in Play

[Preferences](../scripts/autoload/preferences.gd) owns the live [shadow settings](../scenes/world/shadow_settings.gd) and saves `graphics_quality` as 0–3 from Low to Ultra. Filtering is renderer-wide. Each gameplay sun binds its authored split blending at startup. Neither setting touches the profile tween. The [debug overlay](../scenes/ui/hud/performance_overlay.gd) reads the live choice. The standalone route restores the loaded preset before exit and keeps the original CSV order.

| Mode | Directional filter | Penumbra / soft samples | Blend adjacent cascades | Review point |
|---|---|---:|---|---|
| Original | Soft Medium (3) | 12 / 8 | Yes | Approved reference |
| Quality | Soft Low (2) | 8 / 4 | Yes | Closest sampling alternative with blended boundaries |
| Balanced | Soft Low (2) | 8 / 4 | No | Compare the split transitions while walking |
| Performance | Soft Very Low (1) | 4 / 1 | No | Watch fine edges and noise in long shadows |

The sample counts come from the [Godot 4.8 directional filter implementation](https://github.com/godotengine/godot/blob/4.8-stable/servers/rendering/renderer_rd/renderer_scene_render_rd.cpp#L1100-L1143). They are kernel settings. The actual number of fetches depends on scene coverage and shader paths. Forward+ responded to the live RenderingServer directional filter setter and DirectionalLight3D blend property. Global project defaults remain in `project.godot`. No candidate requires a project restart or shader source edits.

### Original values retained in every candidate

| Scope | Recorded values |
|---|---|
| Sun | Shadows on, opacity 1, blur 1, caster mask 4294967295, reverse cull off, bias 0.1, normal bias 1.25, transmittance bias 0.05, pancake size 20 m |
| Directional | 4096², 16-bit, four parallel splits, fractions 0.10 / 0.20 / 0.50, max distance 65 m, fade begins at 0.80, tighter caster culling enabled |
| Contact | Project enabled, length 0, thickness 0.01, sun allows contact with blur 1. Zero configured length provides no positive trace distance. Multi-bounce occlusion on. |
| Profile | Angular distance Morning 0.8°, Afternoon 0.7°, Sunset 1.65°, Night 2.2°. Respective energies 1.30 / 1.38 / 1.14 / 0.34. Original 2.5 s transition and Reduced Motion snap preserved. |
| Lamps | Five 5.6 m omnis at 2.8 m height. Distance fade starts at 28 m over 10 m. No lamp shadow casters. 4096² positional atlas, 16-bit, Soft Low, quadrant settings 2/2/3/4. |
| Other settings | Canvas atlas 2048. Inactive mobile overrides directional size 2048, filter 0, positional size 2048, filter 0. Grass and flower batches have casting off. Detailed tree and wall casters remain enabled. |

Full directional distance and all four splits protect near-camera map density and distant coverage. Fade, bias, caster participation, angular size and atlas precision are unchanged. The Godot project, scene, profiles and approved art remain intact.

## Native Night at Simon’s saved camera

5120 × 2160, 2.5 m arm, profile and display as saved except temporary uncapping. The reference [audit](PERFORMANCE_AUDIT.md) previously measured 10.43 ms with VSync and 10.40 ms uncapped. Compare against this session’s Original within each table.

| Mode | Frame | p95 | p99 | FPS | GPU | Draws | Primitives | Video MiB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Original | 10.09 | 10.75 | 10.84 | 98.20 | 9.83 | 616 | 7031422 | 2435.9 |
| Quality | 9.24 | 9.91 | 10.21 | 108.90 | 8.80 | 616 | 7031422 | 2435.9 |
| Balanced | 7.74 | 8.43 | 8.49 | 128.46 | 7.49 | 603 | 7031422 | 2435.9 |
| Performance | 6.77 | 7.32 | 7.46 | 146.58 | 6.59 | 603 | 7031422 | 2435.9 |

Balanced saved 2.34 ms GPU here, about 24%. The 7.74 ms median hides an 8.43 ms p95. Performance met the p99 budget in this view. These are measured intervals inside the game, not a display latency measurement.

## Stationary results

AMD Ryzen 9 5900X, 32 GiB RAM, RTX 3080 Ti 12 GiB, Windows, Godot 4.8 stable 6b1d9928d Forward+ D3D12. Launched the editor executable as a standalone debug game through the actual menu and Play scene. No embedded debugger or release build. Saved fullscreen VSync on, limit 0, Reduced Motion on. Used uncapped VSync off in memory, with no persistent writes. Scale 1×, 2× MSAA, same SSAO, sky, wind preference, vegetation, daylight profiles, wall trial and HUD. Native fullscreen, then borderless 3840 × 2160, 2560 × 1440 and 1920 × 1080. Read the actual buffer at each size. The ultrawide frame includes more scenery than 16∶9.

The eight [audit poses](PERFORMANCE_AUDIT.md#how-to-reproduce) use a 4.5 m arm and 65° vertical FOV. A ninth pose repeats the saved Night spawn. After startup allow four seconds in Play, then at least 0.48 s after each pose change (1.2 s at Birch), 45 frames per profile and 32 frames before each timed block. Rotate the initial candidate by profile and view. Two consecutive blocks of 120 frames per native cell and two of 60 at each lower resolution. All 132 sets matched at the recorded precision apart from Morning Birch at 1080p, where the camera’s Z coordinate varied by 0.00001 m during recovery. Across native cells the typical difference between the two GPU block medians was under 0.01 ms per mode. Three readings varied by about 0.47 ms (Original Sunset Lane, Balanced Afternoon Birch and Performance Afternoon Meadow). Treat small individual deltas cautiously. Runtime telemetry uses monotonic process-frame intervals, Godot viewport GPU timings and whole-scene Performance counters. Video allocation is sampled at block ends. Small differences, especially tenths of a millisecond, may reflect clock drift, warm-up and presentation noise. No additive interpretation of overlapping changes.

[All 528 cells](shadow_benchmarks.csv) include the per-cell median, nearest-rank p95 and p99 frame intervals in ms, mean FPS from elapsed time, median GPU ms, draws, primitives, video MiB, camera transform, block GPU medians and deltas against Original. Positive savings mean faster. Viewport timing is asynchronous. Submission counts include repeated passes.

### Standard views by resolution

Each row covers 32 equal-sized view/profile cells. Frame and GPU columns are medians of cell medians. Percentile columns are medians of cell percentiles. FPS uses total frames divided by total sampled time. The three counts give cells at or below 8.33 ms for median / p95 / p99. The separate saved pose is excluded. Savings compare the aggregate times against Original at that width.

| Width | Mode | Frame | p95 | p99 | FPS | GPU | Met 120 Hz | Frame saved | GPU saved |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 5120 | Original | 7.74 | 8.41 | 8.73 | 124.17 | 7.49 | 17 / 16 / 16 | +0.00 (+0.0%) | +0.00 (+0.0%) |
| 5120 | Quality | 7.11 | 7.84 | 8.00 | 135.48 | 6.88 | 22 / 18 / 17 | +0.63 (+8.1%) | +0.61 (+8.1%) |
| 5120 | Balanced | 6.35 | 7.06 | 7.17 | 157.48 | 6.16 | 32 / 31 / 30 | +1.38 (+17.9%) | +1.33 (+17.8%) |
| 5120 | Performance | 5.81 | 6.51 | 6.63 | 171.03 | 5.66 | 32 / 32 / 32 | +1.93 (+24.9%) | +1.83 (+24.4%) |
| 3840 | Original | 6.40 | 6.94 | 7.18 | 149.99 | 6.24 | 27 / 23 / 19 | +0.00 (+0.0%) | +0.00 (+0.0%) |
| 3840 | Quality | 5.95 | 6.64 | 6.74 | 165.99 | 5.76 | 31 / 31 / 31 | +0.45 (+7.1%) | +0.49 (+7.8%) |
| 3840 | Balanced | 5.17 | 5.73 | 5.97 | 195.01 | 5.03 | 32 / 32 / 32 | +1.23 (+19.2%) | +1.22 (+19.5%) |
| 3840 | Performance | 4.72 | 5.41 | 5.53 | 213.04 | 4.55 | 32 / 32 / 32 | +1.68 (+26.3%) | +1.70 (+27.2%) |
| 2560 | Original | 3.64 | 4.30 | 4.34 | 272.79 | 3.17 | 32 / 32 / 32 | +0.00 (+0.0%) | +0.00 (+0.0%) |
| 2560 | Quality | 3.18 | 3.88 | 4.05 | 297.74 | 2.97 | 32 / 32 / 32 | +0.46 (+12.5%) | +0.20 (+6.3%) |
| 2560 | Balanced | 2.75 | 3.49 | 3.75 | 343.69 | 2.56 | 32 / 32 / 32 | +0.88 (+24.3%) | +0.61 (+19.4%) |
| 2560 | Performance | 2.58 | 3.30 | 3.44 | 368.25 | 2.42 | 32 / 32 / 32 | +1.06 (+29.0%) | +0.75 (+23.7%) |
| 1920 | Original | 2.37 | 3.09 | 3.36 | 391.16 | 2.23 | 32 / 32 / 32 | +0.00 (+0.0%) | +0.00 (+0.0%) |
| 1920 | Quality | 2.23 | 2.92 | 3.00 | 422.61 | 2.10 | 32 / 32 / 32 | +0.14 (+6.0%) | +0.14 (+6.1%) |
| 1920 | Balanced | 1.99 | 2.55 | 2.75 | 478.90 | 1.85 | 32 / 32 / 32 | +0.39 (+16.3%) | +0.38 (+17.1%) |
| 1920 | Performance | 1.90 | 2.55 | 2.65 | 505.08 | 1.76 | 32 / 32 / 32 | +0.48 (+20.2%) | +0.47 (+21.0%) |

### Native frame / GPU ms by view

| Profile | View | Original | Quality | Balanced | Performance | Balanced GPU saved |
| --- | --- | --- | --- | --- | --- | --- |
| Morning | Spawn | 7.28 / 7.01 | 6.99 / 6.75 | 6.53 / 6.27 | 6.23 / 6.02 | +0.74 (+10.5%) |
| Morning | Lane | 6.81 / 6.56 | 6.52 / 6.27 | 6.04 / 5.86 | 5.76 / 5.63 | +0.70 (+10.7%) |
| Morning | Wall | 6.75 / 6.51 | 6.58 / 6.37 | 5.99 / 5.86 | 5.69 / 5.47 | +0.65 (+10.0%) |
| Morning | Pump | 6.12 / 5.95 | 5.74 / 5.58 | 5.28 / 5.09 | 5.10 / 4.93 | +0.85 (+14.4%) |
| Morning | Green | 6.79 / 6.61 | 6.58 / 6.35 | 5.99 / 5.75 | 5.74 / 5.50 | +0.86 (+13.0%) |
| Morning | Meadow | 6.36 / 6.09 | 6.03 / 5.82 | 5.42 / 5.29 | 5.15 / 4.94 | +0.80 (+13.1%) |
| Morning | Oak | 5.71 / 5.57 | 5.40 / 5.22 | 4.90 / 4.74 | 4.89 / 4.69 | +0.82 (+14.8%) |
| Morning | Birch | 6.22 / 6.05 | 6.03 / 5.88 | 5.56 / 5.35 | 5.36 / 5.19 | +0.70 (+11.6%) |
| Afternoon | Spawn | 7.11 / 6.93 | 6.94 / 6.71 | 6.43 / 6.24 | 6.22 / 6.02 | +0.69 (+10.0%) |
| Afternoon | Lane | 6.51 / 6.25 | 6.28 / 6.04 | 5.75 / 5.60 | 5.58 / 5.37 | +0.65 (+10.5%) |
| Afternoon | Wall | 6.65 / 6.51 | 6.63 / 6.39 | 6.17 / 5.95 | 5.72 / 5.57 | +0.56 (+8.6%) |
| Afternoon | Pump | 6.02 / 5.85 | 5.77 / 5.53 | 5.41 / 5.06 | 5.20 / 4.93 | +0.79 (+13.5%) |
| Afternoon | Green | 6.90 / 6.70 | 6.64 / 6.48 | 6.10 / 5.95 | 5.83 / 5.67 | +0.75 (+11.2%) |
| Afternoon | Meadow | 6.31 / 6.07 | 5.97 / 5.75 | 5.45 / 5.23 | 5.11 / 4.90 | +0.83 (+13.7%) |
| Afternoon | Oak | 5.72 / 5.57 | 5.40 / 5.20 | 4.92 / 4.76 | 4.86 / 4.69 | +0.80 (+14.4%) |
| Afternoon | Birch | 6.26 / 6.05 | 6.07 / 5.85 | 5.57 / 5.36 | 5.40 / 5.20 | +0.69 (+11.4%) |
| Sunset | Spawn | 10.25 / 9.80 | 9.25 / 8.82 | 7.45 / 7.18 | 6.63 / 6.42 | +2.62 (+26.8%) |
| Sunset | Lane | 8.19 / 7.98 | 7.55 / 7.37 | 6.31 / 6.16 | 5.79 / 5.65 | +1.81 (+22.7%) |
| Sunset | Wall | 9.75 / 9.47 | 8.96 / 8.45 | 7.31 / 7.07 | 6.47 / 6.22 | +2.40 (+25.4%) |
| Sunset | Pump | 10.49 / 10.21 | 8.81 / 8.54 | 6.58 / 6.38 | 5.88 / 5.69 | +3.83 (+37.5%) |
| Sunset | Green | 9.72 / 9.35 | 8.92 / 8.49 | 7.48 / 7.19 | 6.73 / 6.51 | +2.16 (+23.0%) |
| Sunset | Meadow | 10.03 / 9.74 | 8.91 / 8.62 | 7.43 / 7.20 | 6.41 / 6.21 | +2.54 (+26.1%) |
| Sunset | Oak | 11.52 / 11.15 | 9.08 / 8.82 | 6.39 / 6.15 | 5.52 / 5.28 | +5.00 (+44.9%) |
| Sunset | Birch | 9.03 / 8.79 | 7.95 / 7.72 | 6.73 / 6.52 | 6.13 / 5.94 | +2.27 (+25.8%) |
| Night | Spawn | 10.34 / 10.04 | 9.31 / 8.96 | 7.83 / 7.62 | 6.96 / 6.77 | +2.42 (+24.1%) |
| Night | Lane | 8.93 / 8.51 | 8.21 / 7.78 | 6.90 / 6.67 | 6.28 / 6.03 | +1.84 (+21.6%) |
| Night | Wall | 9.60 / 9.15 | 8.65 / 8.37 | 7.33 / 7.09 | 6.51 / 6.34 | +2.06 (+22.5%) |
| Night | Pump | 9.03 / 8.52 | 7.82 / 7.59 | 6.67 / 6.40 | 6.04 / 5.88 | +2.12 (+24.9%) |
| Night | Green | 10.03 / 9.66 | 9.16 / 8.74 | 7.52 / 7.30 | 6.77 / 6.57 | +2.37 (+24.5%) |
| Night | Meadow | 9.76 / 9.41 | 8.59 / 8.29 | 6.92 / 6.69 | 6.09 / 5.82 | +2.73 (+29.0%) |
| Night | Oak | 8.43 / 8.03 | 7.23 / 7.02 | 6.04 / 5.77 | 5.61 / 5.36 | +2.26 (+28.2%) |
| Night | Birch | 8.75 / 8.34 | 7.87 / 7.63 | 6.82 / 6.61 | 6.22 / 5.98 | +1.74 (+20.8%) |

## Isolated tests before choosing the candidates

Sunset Oak, native fullscreen, 4.5 m arm. Each row changes one variable from Original, then restores it. The first row is the reference. The second reference pools two return-to-Medium checks bracketing the filter comparisons. Each individual sample used 120 frames after settling. These are probe values only.

| Change | Frame | p95 | p99 | FPS | GPU | Draws | Primitives | Video MiB |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Original | 11.27 | 11.94 | 11.97 | 87.91 | 11.00 | 690 | 3149746 | 2441.2 |
| Two cascades | 11.32 | 12.02 | 12.17 | 87.71 | 11.08 | 428 | 2084860 | 2441.2 |
| Second split 0.28 | 11.57 | 12.23 | 12.33 | 86.04 | 11.22 | 758 | 3582346 | 2441.2 |
| Blending off | 7.23 | 7.79 | 8.14 | 138.61 | 6.97 | 595 | 2594064 | 2441.2 |
| Fade start 0.70 | 11.45 | 11.96 | 12.03 | 87.61 | 11.02 | 690 | 3149746 | 2441.2 |
| Reach 52 m | 11.71 | 12.37 | 12.45 | 85.34 | 11.34 | 662 | 3114519 | 2441.2 |
| Bias 0.14 | 11.43 | 11.97 | 12.03 | 87.57 | 11.04 | 690 | 3149746 | 2441.2 |
| Normal bias 1.50 | 11.35 | 11.95 | 12.05 | 87.63 | 11.08 | 690 | 3149746 | 2441.2 |
| Angle 1.2° | 9.03 | 9.60 | 9.92 | 111.14 | 8.65 | 690 | 3149746 | 2441.2 |
| Atlas 2048² | 8.48 | 9.04 | 9.37 | 116.46 | 8.28 | 690 | 3149746 | 2417.2 |
| Medium restored | 11.40 | 12.18 | 12.33 | 87.27 | 11.05 | 690 | 3149746 | 2441.2 |
| Soft Low | 9.01 | 9.69 | 9.73 | 109.87 | 8.75 | 690 | 3149746 | 2441.2 |
| Soft Very Low | 6.70 | 7.42 | 7.51 | 149.50 | 6.46 | 690 | 3149746 | 2441.2 |

Moving to two cascades cut draws from 690 to 428 without a useful GPU improvement. Moving the second split out, shortening reach and adjusting fade or bias also showed no convincing benefit. Turning off blend alone saved roughly 4 ms at this particular angle. Using a 2048 map saved time and 24 MiB but reduces near detail. Reducing the Sunset angle changed softness. Neither compromise entered the candidates. The atlas setter and light properties responded in the running test process. A 4096 atlas and Medium filter returned to roughly 11 ms before exit.

Caster work can matter independently of filtering. The [previous controls](PERFORMANCE_AUDIT.md#isolating-individual-costs) found about 0.96 ms GPU from detailed-tree casting at Sunset Oak, including four-way overlap near the camera. Contact and canopy shape are important here. No caster was removed. Street lamp shadows were already off. The audit isolated about 0.09 / 0.17 ms for the five lights at Sunset / Night Green. Verified the same five runtime light nodes while cycling. Each reported energy 0 in Morning and Afternoon, 1.932 at Sunset and 4.6 at Night, with shadows off throughout. No local shadow workload to optimise. This stage retained illumination, so the light-only millisecond comparison comes from the audit. In this run the Green gained 2.16 ms GPU at Sunset and 2.37 ms at Night with lamps still active.

## Moving route

The standalone [shadow route](../tests/performance/shadow_route.gd) exercises the actual movement controller from the main menu. It is separate from ordinary Play. From a PowerShell window outside Game, set $godot to the Godot 4.8 console executable and $game to the absolute Game directory. Use an unused output filename.

```powershell
& $godot --path $game --script res://tests/performance/shadow_route.gd -- 2 1 "$env:TEMP\dlh-sunset-route.csv"
```

Arguments after the separator are the profile (0 Morning through 3 Night), pass count and optional CSV. Use a dedicated writable path as this creates or replaces the file. Omit the CSV for console percentiles only. Start at native fullscreen, Reduced Motion on and leave the controls alone. The test disables the process frame limit and VSync, previews 4.5 m and restores the startup renderer state before quitting. No preference commits. Extra passes reverse mode order on alternating laps.

The measured route used Sunset at native resolution. Walk from spawn, turn towards the wall, approach the birch, follow the bend, look under the approach oak, walk to the pump and orbit 360° over 180 physics ticks. Then walk from (9, 31) into the meadow towards (16, 28). A 1.5 s settling period after each start excludes repositioning and mode switches. The two legs use steering through normal player movement, acceleration and collision. Each mode sees the same waypoints and turn interpolation. Frame counts differ with throughput. Iteration during route construction found that the bend has to clear the end wall and a root approach. Only completed passes count.

| Mode | Frames | Frame | p95 | p99 | FPS | GPU | Draws | Primitives | Video MiB | Max ms | Over 16.67 | Compiles | GPU saved |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Original | 2113 | 10.07 | 11.87 | 12.36 | 101.30 | 9.70 | 668 | 4663220 | 2440.2 | 13.078 Orbit | 0 | 8 | +0.00 (+0.0%) |
| Quality | 2409 | 8.81 | 10.31 | 10.66 | 115.39 | 8.47 | 669 | 4664083 | 2440.2 | 11.157 Orbit | 0 | 10 | +1.22 (+12.6%) |
| Balanced | 3007 | 7.01 | 8.42 | 8.73 | 143.99 | 6.69 | 654 | 4118709 | 2440.2 | 9.247 Orbit | 0 | 10 | +3.01 (+31.0%) |
| Performance | 3393 | 6.14 | 7.41 | 7.86 | 162.53 | 5.83 | 656 | 4152679 | 2440.2 | 8.177 Orbit | 0 | 10 | +3.87 (+39.9%) |

Median / p99 frame interval in ms by route section.

| Section | Original | Quality | Balanced | Performance |
| --- | --- | --- | --- | --- |
| Lane | 10.36 / 11.66 | 9.15 / 10.23 | 7.62 / 8.73 | 6.80 / 7.90 |
| Wall | 10.12 / 11.79 | 9.05 / 10.64 | 7.47 / 8.77 | 6.62 / 8.05 |
| Trees | 8.68 / 10.79 | 7.62 / 9.16 | 6.22 / 7.36 | 5.60 / 6.63 |
| Bend | 8.37 / 10.30 | 7.45 / 8.92 | 5.73 / 6.92 | 5.36 / 6.42 |
| Canopy | 9.71 / 11.92 | 8.57 / 10.01 | 6.70 / 8.01 | 6.04 / 7.18 |
| Pump | 10.84 / 12.25 | 9.17 / 10.52 | 7.21 / 8.27 | 6.35 / 7.29 |
| Orbit | 11.41 / 12.81 | 9.73 / 11.02 | 7.51 / 8.99 | 6.52 / 7.88 |
| Meadow | 11.07 / 12.36 | 9.61 / 10.74 | 7.92 / 8.78 | 6.70 / 7.61 |

One full native Sunset pass per mode, Original first. Each walk used identical physics tick counts at every waypoint. Balanced improved the moving median from 10.07 to 7.01 ms (about 30%) and averaged 144 FPS. It still reached 8.42 ms at p95 and 8.73 ms at p99. Only Performance kept every measured route interval inside 8.33 ms. All maxima occurred in the orbit. No interval exceeded 16.67 ms. A single pass cannot rule out cold-start or infrequent stalls.

The summed RenderingServer pipeline compilation counters rose by eight at the pump for Original and by two at the canopy plus eight at the pump for each other mode. The frames when these delayed counters changed took 5.39–9.18 ms. No peak coincided with those samples. This does not measure shader compilation duration or establish causality. Mode switches and loading were outside the timed legs. Subsequent modes can benefit from warmed resources.

## Visual review

The [local comparison viewer](../../Art/Environment/Skies/Review/Shadow_2.11.2a.2/index.html) offers a wipe, side-by-side view and direct links to the 52 full-size PNGs. Open index.html from the review folder if the editor displays source. The ten initial Original captures precede the code change. Additional bench, pump close-up and Nigel comparisons were made under each setting with gameplay paused. Same viewpoint per comparison. Expect minor differences in idle animation, moving sky and animated water. Inspect the 100% crops before judging filter noise.

- **Original and Quality** retain blended cascade transitions. At normal size the two were close around the pump and the bench. Quality shows a finer stipple on soft edges than Performance. Use it if moving splits in Balanced prove distracting.
- **Balanced** keeps soft nearby shadows with good contact in the inspected views. Dave’s sleeves, boots, the bench feet and the pump surround remained grounded. Inspect changes in softness as distance crosses unblended splits, particularly under low sunlight.
- **Performance** retains shadow coverage and the warm lamp pools. At full size, scattered dots are more conspicuous near Nigel’s neck, the trough lip and patchy leaf shade. Inspect at gameplay distance before considering this for lower-end hardware. The water itself animates. Nigel’s feet are obscured by the basin in this view.
- No obvious new large-scale acne, floating shadows, leaks through the wall or abrupt distant loss appeared in the sampled stills. Inspect fine grass, wall contact, the tree line, softness, stair steps and cascade movement in F5. A still cannot establish stability through a full walk.

### Slow-pan check

At each native pose, pause gameplay and rotate the camera about a fixed origin in 19 steps from −0.045 to +0.045 rad in increments of 0.005. Reproject 4,089 fixed directions away from Dave’s central strip per step. Average each 3 × 3 pixel neighbourhood. Values below are the median across 18 steps of the spatial p95 absolute luminance change on a 0–255 scale. Lower is steadier in this test.

| Scene | Original | Quality | Balanced | Performance |
|---|---:|---:|---:|---:|
| Sunset lane | 2.55 | 2.61 | 2.69 | 2.81 |
| Sunset oak | 1.96 | 2.16 | 2.23 | 2.70 |
| Night spawn | 3.16 | 3.15 | 3.18 | 3.19 |

Performance showed the largest change under the oak. This is a screening measurement that includes raster sampling, fine textures, screen-space effects and sky drift. It cannot isolate shadow shimmer or prove there is no visible split during translation. Simon’s moving comparison remains decisive.

## Historical regression and scope · 2.11.2a.2

- Rendered menu → Play. J notified with statistics hidden. F3/F4 displayed current profile, mode, GPU ms, FPS, interval, resolution and counters. J cycled all modes and restored the original filter choice and blending. Changed mode during a 2.5 s Morning → Sunset transition. The light reached 1.65° and lamp weight 0.42. Reduced Motion applied immediate changes. Verified all four profiles and lamp energies.
- Walked Dave, switched into first person and back, selected and put away all four tools. The interaction ray acquired Limestone3 and E returned the existing wall observation. Bench approach, sit and stand passed. Repair tests called the existing cleaning and three bolt steps directly and operated the pump. Nigel reached stage 10. Full manual repair input and player visual sign-off remain open.
- Fresh Play started in Original at fullscreen 5120 × 2160, VSync on, Night and 2.5 m arm. The saved preferences SHA-256 matched the starting file. Project settings, scene lighting and four profile files matched their starting checksums. No Studio, master, gameplay, density, tree LOD, AA, render scale or post-processing edits. No release, lower-end machine or Mac measurement. No candidate is visually approved. Further optimisation and asset production are paused.
