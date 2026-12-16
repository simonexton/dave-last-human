# Dave: Last Human — Development Progress

## Current Development Status

Milestone 1 is a playable greybox vertical slice. Use **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins are required.

Phases 1.1–1.5 have passed player testing and received approval. **Phase 1.5b is implemented and awaiting player approval.**

## Completed Phases

- **1.1 — First-person movement.** Dave can walk, sprint, jump and look around the route from the campervan to the village green. Escape releases the pointer while the world keeps running.
- **1.2 — Inspection and dialogue.** A central interaction ray drives contextual prompts. Press E to inspect nearby objects and see Dave’s subtitled observations.
- **1.3 — First-person tools.** Number keys and the mouse wheel select the adjustable spanner, feather duster, duct tape or digestive biscuit. Held tools have selection and use animations. Q unequips.
- **1.4 — Tactile repairs.** Inspect the pump, hold left click with the duster for four seconds, then aim at the brass bolt and complete three spanner turns. Cleaning pauses when aim is lost. Wrong tools prompt hints.
- **1.5 — Functional water pump.** Press E with any tool or empty hands. Three strokes take 5.4 seconds. The first use fills the trough and triggers one observation. Repeat uses skip priming. Operations cannot overlap. Movement and camera control remain available.
- **1.5b — First wildlife encounter.** After the first pump observation, Nigel waddles from behind a wall to the trough. The one-time exchange waits for Dave to be nearby with a clear view. Nigel stays, drinks and looks around. Press E to cycle four duck observations after the exchange.

## Current Architecture

Strictly typed GDScript and scene-local components handle gameplay. A `CharacterBody3D` owns the camera, interaction ray and tool controller. Signals drive HUD prompts, subtitles and repair feedback.

Shared resources define tools and ordered repair steps. Each `Repairable` owns its progress. Pump operation extends `Interactable` and unlocks on repair completion. The pump owns its effects and `has_operated` state.

A separate encounter controller receives `first_operated(pump_id)`, tracks the encounter stage and coordinates subtitles. Nigel follows editable markers. His model is separate from his behaviour. An inspection area lets players walk past freely.

## Known Issues and Technical Debt

- Repair progress, trough fill and Nigel last for the current session. Save/load remains planned.
- The primitive model and procedural sounds are placeholders. Pump sounds were reported inaudible. All six played through Master in testing. Local levels and decay were adjusted. Speaker output remains unconfirmed.
- The drinking pose and final marker depend on the current trough dimensions and water height.

## Pending Playtesting

Check pump audibility, quack direction and volume, waddle, drinking contact, ripple visibility and comic timing. Walk away, return and inspect Nigel after the exchange.

## Next Planned Phase

Await Phase 1.5b feedback and explicit project owner approval for the next phase.
