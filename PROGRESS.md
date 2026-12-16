# Dave: Last Human — Development Progress

## Current Development Status

Milestone 1 is a playable greybox vertical slice. Use **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins are required.

Phases 1.1–1.5c passed player testing. **Phases 1.5d–1.5f are implemented and awaiting player review.**

## Completed Phases

- **1.1 — Movement.** Walk, sprint and jump between the campervan and village green.
- **1.2 — Inspection and dialogue.** E inspects nearby objects and displays Dave’s observations.
- **1.3 — First-person tools.** Number keys and the wheel select the spanner, duster, tape or biscuit. Q unequips.
- **1.4 — Tactile repairs.** Dust for four seconds, then tighten the brass bolt three times. Losing aim pauses cleaning. Wrong tools prompt hints.
- **1.5 — Water pump.** E operates the repaired pump with any tool. Three strokes fill the trough in 5.4 seconds. Repeats skip priming.
- **1.5b — Wildlife.** After the pump observation Nigel arrives, drinks and unlocks four inspections. Dialogue requires proximity and visibility.
- **1.5c — Hybrid camera.** Explore in third person. Press E again after inspection for first-person repairs. V switches exploration views for development.
- **1.5d — Camera and interaction.** Shoulder view adds contextual markers and proximity fading. Completion, Escape or walking beyond 3 metres restores exploration with progress and tools intact. Nigel defaults to 80% scale.
- **1.5e — Dave V2.** The textured 1.75 m character blends idle, walk, run and jump. Player’s Use Placeholder option restores procedural Dave.
- **1.5f — Gameplay HUD.** Illustrated slots, H controls, keycaps, repair indicators, wrong-tool hints, subtitles and quiet taps share a theme. The HUD observes gameplay signals and supports scaling and reduced motion.

## Current Architecture

One `CharacterBody3D`, camera, listener and tool controller serve both views. The camera selects targets. Dave’s position determines reach and sightlines. Repair exit adds a configurable margin.

`DavePresentation` isolates visuals from physics. V2 corrects hip offsets, plays one hop per jump and attaches tools to `mixamorig_RightHand`.

Resources define tools and steps. Each `Repairable` owns progress. Pump operation extends `Interactable`.

The encounter controller receives `first_operated(pump_id)` and coordinates subtitles. Nigel follows editable markers. His inspection area allows free movement.

## Known Issues and Technical Debt

- Repair progress, trough fill and Nigel last for the current session. Save/load remains planned.
- Procedural pump sounds were reported inaudible. All six played through Master. Levels and decay were adjusted. Speaker output remains unconfirmed.
- The drinking pose and final marker depend on the current trough dimensions and water height.
- Feet may slide. Dave’s grip needs refinement. Tools follow the hand but fingers do not close around handles. Camera obstruction shapes are approximate.

## Pending Playtesting

Check HUD readability, hint timing, audio balance, foot contact, blends, jumps, grips, shoulder framing, repair exits and Nigel’s size. One automated run missed Nigel’s prompt. Subsequent checks passed.

## Next Planned Phase

Await player feedback and explicit project owner approval before proceeding.
