# Dave: Last Human — Development Progress

## Current Development Status

Playable Milestone 1 greybox. [Art](../Art/START_HERE.md) · [Workspace](../Dave%20Last%20Human.code-workspace) **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins required.

Player-approved 1.1–1.5c and 1.5f.1. **1.5d–1.5e, 1.5f.2 and 1.5g await review.**

## Completed Phases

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
- Keep the Drink marker aligned with the side basin’s origin and the surface 300 mm above the apron. Sampled immersion is 3.635 mm on frame 32. Recheck after placement changes.
- **Nigel work deferred.** Player observations include visible foot sliding, insufficient locomotion speed and noticeable off-camera repositioning. Redesign companion catch-up and consider a future short-distance flight animation. Technical samples below do not resolve these concerns.
- Nigel now walks at 0.26 m/s and runs at 1.05 m/s using the hurry body motion at 1.25×. The approach takes 17.7 s including pauses. Sampled horizontal sole movement near ground contact stayed below 0.005 mm per 60 Hz frame on the approach and 0.074 mm during companion tests. Check thigh deformation, weight transfer and footfalls visually, especially on turns. The approach uses authored heights. Companion navigation assumes the current continuous Field and thin path overlays. Revisit ground sampling for slopes, interiors and new exclusion zones. Nigel may lag when watched or when no safe route exists. Dave can deliberately walk through the non-blocking inspection area.
- **Dave animations deferred.** Revisit sitting, sleeping, waking up and folded arms during future world interaction and campervan development.
- Dave’s shoes can still slide or intersect the ground by a few millimetres. The stance correction assumes the current clips and flat field. The spanner has a fitted pose with small finger gaps. Other tools still follow the hand without finger closure. Camera obstruction shapes are approximate.

## Pending Playtesting

Check menu framing, focus, fullscreen, VSync, ambient levels, HUD readability, hint timing, audio balance, foot contact, blends, jumps, grips, shoulder framing, repair exits and Nigel’s size. One automated run missed Nigel’s prompt. Subsequent checks passed.

## Next Planned Phase

Stop at 2.7.1 for F5 player approval. Automated checks passed for both views, 409 movement samples, tool cycling, unequipping, stretching, pump repair, laugh restoration and Nigel. Check close-up finger gaps, fast blends, jaw alignment and material appearance visually. The Blender file remains a candidate. Commercial rights evidence is pending.
