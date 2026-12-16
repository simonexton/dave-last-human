# Dave: Last Human — Development Progress

## Current Development Status

Playable Milestone 1 greybox. [Art](../Art/START_HERE.md) · [Workspace](../Dave%20Last%20Human.code-workspace) **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins required.

Player-approved 1.1–1.5c and 1.5f.1. **1.5d–1.5e, 1.5f.2 and 1.5g await review.**

## Completed Phases

- **1.1–1.3 Exploration.** Walk, sprint, jump, inspect. Numbers/wheel select tools. Q unequips.
- **1.4 Repairs.** Dust for 4 seconds, then turn the brass bolt three times. Losing aim pauses cleaning. Wrong tools trigger hints.
- **1.5 Water pump.** Any tool works. Three strokes fill the trough in 5.4 seconds. Repeats skip priming.
- **1.5b Wildlife.** After pump dialogue Nigel drinks and unlocks four inspections. Dialogue requires proximity and visibility.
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

## Current Architecture

One player serves both views. `InteractionRay` resolves prompts and presses using Dave’s reach and sightlines.

`SceneFade` handles scene changes. `Preferences` stores settings in `user://settings.cfg`. Menu wildlife and ambience are independent.

`DavePresentation` isolates visuals from physics. V2 corrects hip offsets, plays one hop per jump and attaches tools to `mixamorig_RightHand`.

Resources define tools and steps. Each `Repairable` owns progress. Pump operation extends `Interactable`.

`first_operated(pump_id)` triggers Nigel’s encounter after the separate pump test. PumpWater fills the low basin during operation. The encounter controls dialogue and progression independently of the drink, swallow pause and tail flick.

## Known Issues and Technical Debt

- Temporary logo and standing Dave await final artwork, deckchair and tea.
- Repair progress, trough fill and Nigel last for the current session. Save/load remains planned.
- Previously inaudible pump sounds now route through SFX to Master. Verify all six on speakers.
- Keep the Drink marker aligned with the side basin’s origin and the surface 300 mm above the apron. Sampled immersion is 3.635 mm on frame 32. Recheck after placement changes.
- Nigel now walks at 0.26 m/s and runs at 1.05 m/s using the hurry body motion at 1.25×. The approach takes 17.7 s including pauses. Sampled planted slip stayed under 0.005 mm per 60 Hz frame. Check thigh deformation, weight transfer and footfalls visually, especially on turns. Placement assumes the authored ground heights.
- Feet may slide. Dave’s grip needs refinement. Tools follow the hand but fingers do not close around handles. Camera obstruction shapes are approximate.

## Pending Playtesting

Check menu framing, focus, fullscreen, VSync, ambient levels, HUD readability, hint timing, audio balance, foot contact, blends, jumps, grips, shoulder framing, repair exits and Nigel’s size. One automated run missed Nigel’s prompt. Subsequent checks passed.

## Next Planned Phase

Stop at 2.5.7b.2 for F5 player approval. Check framing of Dave and Nigel, the paused preview and recovery after obstacles and repairs. Nigel’s locomotion review remains open.
