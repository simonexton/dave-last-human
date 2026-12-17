# Dave: Last Human — Development Progress

## Current Development Status

Playable Milestone 1 greybox. [Art](../Art/START_HERE.md) · [Workspace](../Dave%20Last%20Human.code-workspace) **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins required.

Player-approved 1.1–1.5c and 1.5f.1. **1.5d–1.5e, 1.5f.2 and 1.5g await review.**

Dave V3 is planned as a later visual mesh replacement. [Dave V2’s rig](../Art/Characters/Dave/INDEX.md) remains the compatibility baseline for all animation work.

## Completed Phases

- **Stage 2.10.4 [dynamic skies](docs/ART_DIRECTION.md#dynamic-skies--2104) live for player review.** F5 → Settings → Display → Time of Day. Both menus preview Morning, Afternoon, Sunset and Night. Existing Night Mode saves map to Morning or Night. Tested all transition pairs, interrupted previews while paused, isolated settings round trips, lamps, cloud drift, sun alignment, fullscreen/windowed camera rotation, ground routes, Dave's movement and tools, bench, pump repair and operation, Nigel drinking and following. Review sky seams, cloud shapes, shadow motion and night readability visually.

<details>
<summary>2.10.4 rendered measurements</summary>

RTX 3080 Ti, same D3D12 pump view and sampling method as below. Each entry is GPU median / p95 in ms and FPS. Additional ultrawide samples at +0.50 rad pitch face the sky. Memory is total reported video allocation, including renderer caches. The mipmapped RG8 cloud field itself occupies about 0.67 MiB.

| Pixels | Morning | Afternoon | Sunset | Night | MiB |
|---|---:|---:|---:|---:|---:|
| 1920 × 1080 | 1.542/1.556 · 115.49 | 2.454/2.528 · 115.02 | 3.077/3.235 · 116.47 | 2.578/3.018 · 116.58 | 1348.1 |
| 2560 × 1440 | 2.302/2.338 · 115.71 | 2.992/3.024 · 116.39 | 4.140/4.164 · 116.01 | 3.421/3.441 · 116.27 | 1479.7 |
| 5120 × 2160 | 5.473/5.495 · 117.37 | 5.441/5.465 · 117.25 | 9.861/9.933 · 98.92 | 8.395/8.481 · 114.27 | 2021.1 |
| 5120 × 2160 sky | 3.662/3.673 · 116.88 | 3.649/3.659 · 117.63 | 5.428/5.455 · 117.15 | 4.831/4.862 · 117.04 | 2021.1 |

Matched pre-change Night medians were 2.855, 3.244 and 8.035 ms respectively. Reported memory rose by 73.8, 75.1 and 75.0 MiB. Sunset was the most expensive pump view. The gameplay checks used the normal startup scene and Play with automated inputs and direct repair steps. GPU colour sums sampled the sky without saving imagery.

</details>

- **Stage 2.10.3b [daylight and rendering](docs/ART_DIRECTION.md#development-lighting--2103b) passed player visual review.** The current lighting, colour balance, shadows and rendering settings are the approved development baseline. Cooler fill, lighter haze, short contact shadows, half-resolution SSAO, 2× MSAA and 8× anisotropy. The night palette and 1.8 s preview remain intact. Tested preview reversal, fullscreen and windowed HUD, all five surfaces, movement, bench, pump repair and operation, Nigel's arrival and 3.59 mm bill immersion.

<details>
<summary>2.10.3b matched rendering measurements and rollback reference</summary>

Godot 4.8 Forward+ D3D12, RTX 3080 Ti, VSync on at 120 Hz, native 3D scale. Menu Play, stationary pump view from (−0.8, 0.02, −3), yaw −0.1, pitch −0.23 radians. Each cell gives baseline → current over 100 frames per profile after settling. FPS from median frame interval. GPU timing covers the viewport. Draw calls and primitives are frame medians. Video memory is Godot's reported allocation in MiB. Clocks, warmup and VSync limit small-difference comparisons.

| Pixels | Mode | FPS | GPU median ms | GPU p95 ms | Draws | Primitives | MiB |
|---|---|---:|---:|---:|---:|---:|---:|
| 1152 × 648 | Day | 115.77 → 115.98 | 0.535 → 0.854 | 2.796 → 0.859 | 549 → 590 | 381326 → 458306 | 1132.9 → 1174.7 |
| 1152 × 648 | Night | 114.88 → 117.52 | 0.657 → 2.230 | 3.034 → 3.947 | 550 → 590 | 381326 → 458306 | 1132.9 → 1174.7 |
| 1920 × 1080 | Day | 115.71 → 115.82 | 1.804 → 2.362 | 1.855 → 2.457 | 546 → 585 | 478941 → 579164 | 1172.4 → 1274.3 |
| 1920 × 1080 | Night | 115.62 → 115.13 | 2.512 → 2.899 | 2.765 → 3.206 | 547 → 585 | 478941 → 579164 | 1172.4 → 1274.3 |
| 2560 × 1440 | Day | 115.22 → 115.30 | 2.326 → 2.560 | 2.361 → 2.922 | 546 → 585 | 504329 → 605876 | 1231.0 → 1404.6 |
| 2560 × 1440 | Night | 116.06 → 114.81 | 2.788 → 3.176 | 3.179 → 3.301 | 547 → 585 | 504329 → 605876 | 1231.0 → 1404.6 |
| 5120 × 2160 | Day | 116.69 → 117.05 | 2.604 → 5.363 | 2.628 → 5.387 | 605 → 628 | 659301 → 746550 | 1448.5 → 1946.1 |
| 5120 × 2160 | Night | 116.55 → 116.59 | 3.336 → 7.880 | 3.354 → 7.944 | 604 → 628 | 659301 → 746550 | 1448.5 → 1946.1 |

Daytime 2× → 4× MSAA trials measured 2.479 → 2.657 ms at 1080p (+68 MiB) and 5.345 → 5.807 ms ultrawide (+420 MiB). In the bicycle view, 4× reduced the aggregate high-frequency edge signal by about 2%. At 1080p disabling split blending saved 38 draws and 100223 primitives. Disabling SSAO measured 2.455 ms versus a preceding 2.571 ms. Contact shadow and bias timing differences were within run variability. Test on lower-end hardware before selecting presets.

The three implementation files matched Git revision `4b0f4278` before this stage. Compare just the lighting hunks in `scenes/main/main.tscn`, `scenes/world/environment_lighting.gd` and `project.godot` for rollback. Original daylight used sun RGB (1, .84, .62), 1.45, 1.3°, Color ambient (1, .9, .78), .84 with stored sky mix .55, horizon (.94, .87, .71), fog (1, .91, .76) at .0028. Original rendering used Soft Low, bias 2.0, unblended splits, 4× filtering and no MSAA, SSAO or contact shadows.

</details>

- **Stage 2.10.2 [stone surfaces](../Art/Environment/GroundSurfaces/INDEX.md) live for F5 review.** Temporary cobbles on the west lane opposite Mill Cottage, a reusable flagstone strip along its frontage and irregular stone on the existing pump apron. Original collision, routes and water markers preserved. Rendered Play checks covered day/night, lamp range, orbit, traversal, repair, operation and Nigel's approach and sip (bill 3.59 mm below water). Check stone scale, blended edges and distant shimmer visually. These placements are for development only.

- **Dave V2 close-camera fix awaiting F5 review.** A wall reduced the orbit arm to 0.97 m and applied 58% transparency to the double-sided mesh while its nearest vertex remained 0.59 m away (near plane 0.05 m). Partial fades now discard the same pixels across all layers and keep depth testing. Normal views retain the original material. Rendered Play checks passed for obstruction and recovery, movement, jumping, perspective changes and sitting. Separate CPU skinning tests across 18 clips found local sleeve/hoodie intersections, including in relaxed idle and walking. Some contacts are visible from oblique angles. No rig, weights, clips, camera or source edits. Recheck those folds during mesh refinement.

- **Stage 2.10.1 [grass and golden gravel](../Art/Environment/GroundSurfaces/INDEX.md) live for F5 review.** Shared world-space ground shader on the field, Green, lanes and apron. Rebuild the route mask after layout edits. No geometry, lighting or gameplay changes. Rendered Play checks covered walking, sprinting, camera rotation, day/night, bench use, 570 route samples and eight prop bases. At 1280 × 720, frame intervals stayed near 8.33 ms with roughly 0.4 ms more GPU time. Check verge softness, stone scale, repetition and distant shimmer visually. Other ground surfaces deferred.

- **Stage 2.9.12 [village memorial](../Art/Environment/Memorial/INDEX.md) live for F5 review.** Temporary placement on the west verge towards Mill Cottage, across the lane from the Green. Blank plaque with local inspection markers only. Native 4K colour and normal plus 1K packed scalars, approximately 176 MiB GPU including mipmaps. Verified full-resolution import, day/night visibility at two distances, ground contact, 12 collision and camera directions, Nigel route clearance and bench use. Review brass detail and stone finish in F5.

- **Stage 2.9.11 [village stocks](../Art/Environment/VillageStocks/INDEX.md) live for F5 review.** One temporary static instance between the litter bin and noticeboard, slightly towards the pump. Both openings are clear. Inspection markers only. Rendered gameplay checks passed for ground contact, day and night visibility, 12 collision and camera directions, Nigel route clearance and bench use. Visual approval pending.

- **Stage 2.9.10 [vintage bicycle](../Art/Environment/Bicycle/INDEX.md) live for F5 review.** One temporary parked bicycle west of the Green streetlamp, south of the bench. Rebuilt spokes, folding kickstand, separate pedal platforms and unlit lamp face. Automated gameplay checks covered three ground contacts at 7°, wheel openings, day/night visibility, 12 collision and camera directions, Nigel route clearance and bench use. Riding is deferred. Tyres, steering and crank remain fused. Visual approval pending.

- **Stage 2.9.9 [wooden barrel planter](../Art/Environment/BarrelPlanter/INDEX.md) live for F5 review.** One temporary soil-filled instance between the noticeboard and the postbox. Hide Soil for an empty barrel. PlantAnchor/Plants reserves a 584 mm planting circle. No vegetation or interaction logic. Verified both configurations in daylight and Night Mode, 12 camera and collision approaches, Nigel route clearance around the final position and bench use. Visual approval pending.

- **Stage 2.9.8 [traditional litter bin](../Art/Environment/LitterBin/INDEX.md) live for F5 review.** One temporary bin between the bench and noticeboard on the northwest Green. Recessed dark liner, cylindrical collision and local OpeningPoint only. Rendered gameplay checks passed for day and night visibility, 207 opening samples, 12 collision and camera directions, Nigel route clearance and bench use. Visual approval pending.

- **Stage 2.9.7 [village fingerpost](../Art/Environment/Fingerpost/INDEX.md) live for F5 review.** One temporary instance southwest of the pump. Two independently rotatable blank arrows have outward lettering markers on both sides. No navigation or interaction logic. Verified 24 angles per arrow, day and night visibility, ground contact, 12 camera and collision approaches, Nigel route clearance and bench use. Visual approval pending.

- **Stage 2.9.6 [village noticeboard](../Art/Environment/Noticeboard/INDEX.md) live for F5 review.** One temporary board faces the Green north of the pump. Blank 950 × 550 mm cork area with local mounting and inspection markers. No interaction or story content. Rendered checks covered day and night visibility, 12 camera and collision approaches, Nigel route clearance on both sides and bench use. Visual approval pending.

- **Stage 2.9.5b [sitting and standing](../Art/Characters/Dave/INDEX.md) passed initial review.** The [bench](../Art/Environment/Bench/INDEX.md) west of the pump now fades the inventory while seated and keeps Stand up visible. The seated orbit excludes the occupied bench from long camera sweeps and limits low views to keep clear of the ground. Dave stayed visible in 1,296 automated views at 2.5, 3.5 and 5.5 m. Rechecked the natural 15–30 s thoughtful variation, repeated sitting, pause, tool restoration and restart. Left-click, move or press Space to stand. The thoughtful pose now brings the right elbow within 0.6–2.5 mm of the thigh during the hold, preserving hand placement and all other clips. Automated gameplay confirmed the natural variation, return to idle and standing. Camera, HUD and elbow refinements await F5 review.

- **Stage 2.9.5a [wooden bench](../Art/Environment/Bench/INDEX.md) live for F5 review.** One temporary bench faces the pump from the western Green. Four local markers reserve future seating and inspection. The seat centre is 450 mm high. No new actions or prompts. Rendered tests covered day and night states, approach space, eight camera and collision angles, pump repair and Nigel following around the bench. One headless shutdown reported leaked objects, absent on repeat. Review timber joints and the raised front edge in F5.

- **Stage 2.9.4 [cast-iron bollard](../Art/Environment/Bollard/INDEX.md) live for F5 review.** Two temporary instances on the Green between the pump and telephone box share one mesh and material. Checked ground contact, day and night lighting states, eight collision and camera approaches, pump operation and a walking circuit with Nigel. Review the gold band and weathering under both lighting profiles.

- **Stage 2.9.3 [Victorian street lamps](../Art/Environment/StreetLamp/INDEX.md) and Night Mode live for F5 review.** Five temporary placements from the campsite to the Green. Both settings menus preview a 1.8 s transition, instantaneous with reduced motion. Apply saves the choice, Cancel restores it. Daylight remains the default. Rendered checks passed for restart, rapid reversal, independent lamps, eight camera and collision approaches, tools, pump repair and a circuit with Nigel. Review night readability and warmth in F5. No clock or power gameplay.

- **Stage 2.9.2 [postbox](../Art/Environment/PostBox/INDEX.md) live for F5 review.** The static pillar box stands on the eastern edge of the Green near Apple Cottage, 5.63 m north of the telephone box. It has a cylindrical collider and a letter slot marker with no interaction. The rendered game passed eight approach and camera checks, pump operation, recruitment and a circuit with Nigel. Check the weathered red finish and sightlines in F5.

- **Nigel pump-arrival fix awaiting F5 review on Mac.** Restored Main's missing first-operation and observation signal connections. Repair still requires a separate pump test; Nigel arrives after Dave's running-water line. Mac Godot 4.8 headless regression passed through menu Play, repair, operation, delayed arrival, the full approach, repeat use without duplication and fresh-session reset. Rendered launch was declined, so visual F5 verification remains outstanding. Headless startup reported a macOS certificate warning and shutdown reported two leaked ObjectDB instances.

- **Stage 2.9.1 [red telephone box](../Art/Environment/TelephoneBox/INDEX.md) live for F5 review.** On the eastern verge of the Green by the gap at the stone wall, facing back towards the open pedestrian area. The future High Street anchor remains a proposal. The 2.5 m kiosk has separate solid collision and a door approach marker. Its closed door and opaque panes share the exterior shell. No interior, prompts, phone logic or repairs. Checked the sightline from the pump, four approaches, ground contact and camera clearance.

- **Stage 2.7 [duct tape](../Art/Tools/DuctTape/INDEX.md) live for F5 review.** Slot 3 uses one 106 × 49 mm roll in both views. Local seam and tab repairs took the original 1,447 triangles to 1,518. The GLB combines four 1K maps into three textures. Rendered Godot checks passed for all tools, motion, incorrect tape use, pump repair, laughter, operation, Nigel and reset. Check the satin finish and two-finger grip visually.

- **Stage 2.7 [biscuit](../Art/Tools/Biscuit/INDEX.md) live for F5 review.** Slot 4 shares one 70 × 5.6 mm model across both views. All 1,898 scaled source triangles match the GLB. The matte material uses 1K colour, normal and roughness textures. Checked the fitted grip across 689 skeleton updates, movement, tool switching and pump repair. Check the stamped face and finger contact visually.

- **Production [feather duster](../Art/Tools/FeatherDuster/INDEX.md) live for F5 review.** Slot 2 uses the 480 mm candidate in both views. The exported GLB and live model both have 9,900 triangles, down from 31,802. All three embedded textures match the previous export. The original 4,998,654-triangle FBX stays in Art. Alternating strokes flex the feathers across the cleaning target. Reduced motion shortens the sweep and suppresses flex and dust. Rendered Godot checks passed for movement, wheel and Q, interrupted cleaning, tool switching, repair, laughter, both pump cycles, Nigel, pause and reset.

- **2.7.5c live for F5 review.** The approved [pump assembly](../Art/Environment/WaterPump/INDEX.md) includes both stone troughs, the downhill spillway, lever, bolt and outlet. The main basin fills to 490 mm and feeds Nigel’s 300 mm pool.

- **1.1–1.3 Exploration.** Walk, sprint, jump, inspect. Numbers/wheel select tools. Q unequips.
- **1.4 Repairs.** Dust for 4 seconds, then turn the brass bolt three times. Losing aim pauses cleaning. Wrong tools trigger hints.
- **1.5 Water pump.** Any tool works. Three strokes fill the trough in 5.4 seconds. Repeats skip priming.
- **1.5b Wildlife.** After pump dialogue Nigel drinks and unlocks four inspections. Proximity and visibility start the drinking scene.
- **1.5c–1.5d Camera.** Third-person shoulder view, contextual markers, proximity fading and first-person repairs. V toggles development views. Repair exits preserve progress and tools.
- **1.5e Dave V2.** Rigged 1.75 m Dave with procedural fallback.
- **1.5f HUD.** Illustrated tools, H controls, repair feedback and subtitles support scaling and reduced motion.
- **1.5f.1–2 Interaction.** Left-click inspects, starts/resumes repairs, operates or uses tools. E interacts. Tooltips show tool keys and right-click exit.
- **1.5g Menus.** F5 opens menu. F6 runs Main directly. Escape exits repairs before pausing.
- **2.1 World and story planned.** Five chapters. Visitor map guides atmosphere.
- **2.2 Characters planned.** Dave, Nigel and Professor Arthur Pemberton established. Eight other residents and optional stories proposed.
- **2.3 Level design planned.** Proposed 500×500 m layout B connects eight walkable districts without shortcuts. Opening greybox unbuilt. Check camera clearance, terrain seams and Nigel’s trough alignment.
- **Stage 2.4 Art direction complete.** Six plates approved. Primary benchmark is Village Green.
- **Nigel 2.5.6c and 2.5.7a approved.** The player accepted 2.5.7b appearance, scale and low basin. Independent V2 instances in the menu and first pump encounter.
- **2.5.7b.1 awaiting player review.** Godot places the feet along the curved route, blends starts and stops, and steps through turns. F6 `tests/nigel/nigel_review.tscn` keeps all ten originals and adds L for approach calibration and M for menu pace.
- **2.5.7b.2 awaiting player review.** Adjustable third-person camera arm, 2.5–5.5 m in 0.1 m steps, default 3.5 m at 65°. Settings previews while paused. +/= and − or numpad equivalents adjust and save during exploration. Collision shortening leaves the preference intact.
- **2.5.7c functionally accepted.** Session-only companion with one departure line and concealed reunions.
- **2.5.7d deferred after player review.** Track Dave from the start of the drink. Finish the exchange even off camera and use the final line for the turn and tilt. Nigel makes room when crowded and reacts occasionally to inspections, incorrect repair attempts and completion. A nearby biscuit selection must last 0.45 s, with a 14 s cooldown. No feeding.
- **2.6.1 approved for continued development.** Dave walks at 2.6 m/s and sprints at 5.5 m/s. Tunable start, braking, turn and easing rates. The V2 wrapper uses actual travel, matches support phase across gait changes and adjusts the stance leg and pelvis. See [Dave’s assessment](../Art/Characters/Dave/INDEX.md).
- **2.6.2 awaiting player review.** After a completed repair returns to third person, Dave puts his tool away for one 5.58 s laugh. Selection is preserved. Moving, jumping, changing tools or switching views interrupts. First-person exploration stays in first person. Repeat pump operations give no celebration.
- **2.6.3a awaiting player review.** Dave uses `standing_relax` in the menu and gameplay. The 17.58 s loop retains breathing and weight shifts with planted boots. All five previous actions remain available. The [Dave index](../Art/Characters/Dave/INDEX.md) records the transfer, six-action candidate and archived 2.6.2 base.
- **2.6.4 awaiting player review.** Space launches immediately. Coyote time and input buffering default to 0.12 s each. Releasing movement preserves momentum in flight. A fresh press is required for each jump. Height remains configured at 0.85 m with standard gravity. Measured rise was 0.884 m and airtime 0.85 s at 60 Hz.
- **2.6.5 awaiting player review.** Relaxed idle remains the default. Empty-handed, stationary Dave stretches after 15–30 s of uninterrupted rest with a 45–90 s cooldown. The menu has independent timing and respects reduced motion. See [Dave’s index](../Art/Characters/Dave/INDEX.md) for source ranges and checks.
- **2.6.6 awaiting player review.** The green tool guide is retired. The illustrated Q tile highlights empty hands alongside slots 1–4. The optional scroll mouse follows Show control hints and hides during repairs, speech and the H reference. The wheel still cycles through four tools.
- **2.7.1 awaiting player approval.** The [production adjustable spanner](../Art/Tools/Spanner/INDEX.md) replaces the placeholder in both views. The 300 mm model has 19,602 triangles and three packed 4K textures. The wrapper origin sits in the red grip. A temporary right-hand modifier poses 15 finger joints. First-person tightening pivots around the jaw opening with the existing three contacts and 0.68 s use time.

## Current Architecture

One player serves both views. `InteractionRay` resolves prompts and presses using Dave’s reach and sightlines.

`SceneFade` handles scene changes. `Preferences` stores settings in `user://settings.cfg`. Menu wildlife and ambience are independent.

`DavePresentation` isolates visuals from physics. V2 corrects hip offsets, selects takeoff, rise, apex and descent from flight state and attaches tools to `mixamorig_RightHand`.

The same-rig Blender importer builds a separate fourteen-action candidate. The V2 wrapper combines four local GLB clips with independent animation resources. The original jump remains a fallback. Walking off an edge skips takeoff. Pre-contact downward speed selects a soft landing from 1.9 m/s or a deeper bend from 5.3 m/s. Recovery never blocks control. PlayerPerspective listens to the active repair’s completion and waits for the existing camera exit. No new progression state or tool selection changes.

PlayerPerspective counts successful wrong-tool activations against the active repair. Progress and leaving reset the count. After three, a voluntary exit nearby can play one complaint within five seconds if Dave is stationary, visible and clear of dialogue in third person. Movement, tool changes and new interactions interrupt it. Cooldown defaults to 60 s. The 3.375 s stretch and 3.958 s complaint blend back to standing_relax.

Resources define tools and steps. Each `Repairable` owns progress. Pump operation extends `Interactable`.

`first_operated(pump_id)` triggers Nigel’s encounter after the separate pump test. PumpWater fills the low basin during operation. The encounter controls dialogue and progression independently of the drink, swallow pause and tail flick.

Nigel’s Companion node uses a 1.4 m personal space, 1.75 m side-offset target, 2.15 m follow threshold and 3.1 m hurry threshold. Below 2.35 m it slows to a waddle. It steers the existing foot solver one step at a time and waits during inspections, pump operation and repairs. From 8 m behind or when blocked, it can rejoin after 0.35 s out of frame. Both positions must be concealed. A clear walk from the destination to Dave and a six-second cooldown are required.

Godot 4.8 F5-path checks at 60 Hz covered movement, jump, idle orbit, stopping against a wall, all four tools, repair and resume, repeated pump use, Nigel recruitment, pause and new sessions. In 26 walk/run transitions the non-root bone positions stayed fixed in local space. Stopping travel fell from 0.22 to 0.09 m walking and from 0.64 to 0.44 m sprinting. Stage 2.6.2 checks passed for one celebration, tool hiding and restoration, interruption, orbit, pause, fresh sessions, first-person preservation and Nigel. Blender and Godot checks found no planar root travel. Check hair, shoulders and sleeves visually, especially on interrupted blends.

## Known Issues and Technical Debt

- Temporary logo and standing Dave await final artwork, deckchair and tea.
- Repair progress, trough fill and Nigel last for the current session. Save/load remains planned.
- Previously inaudible pump sounds now route through SFX to Master. Verify all six on speakers.
- The final approach and Drink marker follow NigelDrinkPosition. Keep the drinking surface 300 mm above the apron. The reduced assembly retains 3.635 mm immersion at frame 32 and 9.19 mm sampled clearance. Recheck after placement changes.
- **Nigel work deferred.** Player observations include visible foot sliding, insufficient locomotion speed and noticeable off-camera repositioning. Redesign companion catch-up and consider a future short-distance flight animation. Technical samples below do not resolve these concerns.
- Nigel now walks at 0.26 m/s and runs at 1.05 m/s using the hurry body motion at 1.25×. The approach takes 17.7 s including pauses. Sampled horizontal sole movement near ground contact stayed below 0.005 mm per 60 Hz frame on the approach and 0.074 mm during companion tests. Check thigh deformation, weight transfer and footfalls visually, especially on turns. The approach uses authored heights. Companion navigation assumes the current continuous Field and thin path overlays. Revisit ground sampling for slopes, interiors and new exclusion zones. Nigel may lag when watched or when no safe route exists. Dave can deliberately walk through the non-blocking inspection area.
- **Dave animations deferred.** Revisit sitting, sleeping, waking up and folded arms during future world interaction and campervan development.
- Dave’s shoes can still slide or intersect the ground by a few millimetres. The stance correction assumes the current clips and flat field. The spanner has a fitted pose with small finger gaps. The duster adds a wrist adjustment and finger closure. The biscuit uses the same finger pose with its own edge grip. Tape uses its own wrist angle and two fingers inside the core. Camera obstruction shapes are approximate.

## Pending Playtesting

Check menu framing, focus, fullscreen, VSync, ambient levels, HUD readability, hint timing, audio balance, foot contact, blends, jumps, grips, shoulder framing, repair exits and Nigel’s size. One automated run missed Nigel’s prompt. Subsequent checks passed.

## Next Planned Phase

Await F5 player approval for the telephone box, pump and duster. Check close-up materials, cleaning, spanner alignment, water flow and Nigel’s approach at normal play speed.

The 2.7.1 spanner still awaits F5 review. Automated checks passed for both views, 409 movement samples, tool cycling, unequipping, stretching, pump repair, laugh restoration and Nigel. Check close-up finger gaps, fast blends, jaw alignment and material appearance visually. The Blender file remains a candidate. Commercial rights evidence is pending.
