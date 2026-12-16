# Dave: Last Human — Development Progress

## Current Development Status

Playable Milestone 1 greybox. **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins required.

Player-approved phases include 1.1–1.5c and 1.5f.1. **1.5d–1.5e, 1.5f.2 and 1.5g await review.**

## Completed Phases

- **1.1–1.3 Exploration.** Walk, sprint, jump and inspect objects. Numbers and wheel select tools. Q unequips.
- **1.4 Repairs.** Dust for 4 seconds, then turn the brass bolt three times. Losing aim pauses cleaning. Wrong tools trigger hints.
- **1.5 Water pump.** Any tool works. Three strokes fill the trough in 5.4 seconds. Repeats skip priming.
- **1.5b Wildlife.** After the pump observation Nigel arrives, drinks and unlocks four inspections. Dialogue requires proximity and visibility.
- **1.5c–1.5d Camera.** Third-person shoulder view, contextual markers, proximity fading and first-person repairs. V toggles development views. Repair exits preserve progress and tools.
- **1.5e Dave V2.** Rigged 1.75 m Dave with procedural fallback.
- **1.5f HUD.** Illustrated tools, H controls, repair feedback and subtitles support scaling and reduced motion.
- **1.5f.1–2 Interaction.** Left-click inspects, enters repair, resumes, operates or uses tools. E also interacts. The tooltip combines tool keys and right-click exit.
- **1.5g Menus.** F5 opens menu. F6 runs Main directly. Escape exits repairs before pausing.
- **2.1 World and story planned.** Five chapters. Visitor map guides atmosphere.
- **2.2 Characters planned.** Dave, Nigel and Professor Arthur Pemberton established. Eight other residents and optional stories proposed.
- **2.3 Level design planned.** Proposed 500×500 m layout B connects eight walkable districts without shortcuts. Opening greybox unbuilt. Check camera clearance, terrain seams and Nigel’s trough alignment.
- **Stage 2.4 Art direction complete.** Six plates approved. Primary benchmark is Village Green.

## Current Architecture

One player serves both views. `InteractionRay` resolves prompts and presses using Dave’s reach and sightlines.

`SceneFade` handles scene changes. `Preferences` stores settings in `user://settings.cfg`. Menu wildlife and ambience are independent.

`DavePresentation` isolates visuals from physics. V2 corrects hip offsets, plays one hop per jump and attaches tools to `mixamorig_RightHand`.

Resources define tools and steps. Each `Repairable` owns progress. Pump operation extends `Interactable`.

`first_operated(pump_id)` triggers Nigel’s encounter. Its controller coordinates subtitles.

## Known Issues and Technical Debt

- Temporary logo and standing Dave await final artwork, deckchair and tea.
- Repair progress, trough fill and Nigel last for the current session. Save/load remains planned.
- Pump sounds were reported inaudible. All six now route through SFX to Master. Adjusted levels still need speaker testing.
- The drinking pose and final marker depend on the current trough dimensions and water height.
- Feet may slide. Dave’s grip needs refinement. Tools follow the hand but fingers do not close around handles. Camera obstruction shapes are approximate.

## Pending Playtesting

Check menu framing, focus, fullscreen, VSync, ambient levels, HUD readability, hint timing, audio balance, foot contact, blends, jumps, grips, shoulder framing, repair exits and Nigel’s size. One automated run missed Nigel’s prompt. Subsequent checks passed.

## Next Planned Phase

**Stage 2.5 — 3D Asset Production.** Await player feedback and explicit owner approval before implementation.
