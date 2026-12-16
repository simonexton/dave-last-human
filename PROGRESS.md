# Dave: Last Human — Development Progress

## Current Development Status

Milestone 1 is a playable greybox vertical slice. Use **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). No plugins are required.

Phases 1.1–1.4 have passed player testing and received approval. **Phase 1.5 is implemented and awaiting player approval.** Godot import and automated windowed gameplay checks passed.

## Completed Phases

- **1.1 — First-person movement.** Dave can walk, sprint, jump and look around the route from the campervan to the village green. Escape releases the pointer while the world keeps running.
- **1.2 — Inspection and dialogue.** A central interaction ray drives contextual prompts. Press E to inspect nearby objects and see Dave’s subtitled observations.
- **1.3 — First-person tools.** Number keys and the mouse wheel select the adjustable spanner, feather duster, duct tape or digestive biscuit. Held tools have selection and use animations. Q unequips.
- **1.4 — Tactile repairs.** Inspect the pump, hold left click with the duster for four seconds, then aim at the brass bolt and complete three spanner turns. Cleaning pauses when aim is lost. Wrong tools prompt hints.
- **1.5 — Functional water pump (approval pending).** Press E with any tool or empty hands. Three strokes take 5.4 seconds. The first use progresses from drips and spluttering to steady flow, fills the rippling stone trough and triggers one observation. Repeat uses skip priming. Operations cannot overlap. Movement and camera control remain available.

## Current Architecture

Strictly typed GDScript and scene-local components handle gameplay. A `CharacterBody3D` owns the camera, interaction ray and tool controller. Signals drive HUD prompts, subtitles and repair feedback.

Shared resources define tools and ordered repair steps. Each `Repairable` owns its progress. Pump operation extends `Interactable` and unlocks on repair completion. The pump owns its animation, water, audio and `has_operated` state. Its one-time `first_operated(pump_id)` signal is available for future environmental events.

## Known Issues and Technical Debt

- Repair progress and trough fill last for the current session. Save/load remains planned.
- The trough uses primitive geometry. Six replaceable procedural 3D sounds serve as placeholders.

## Pending Playtesting

Play through the full repair and first operation. Check handle timing, water alignment, splash visibility and audio balance. Walk away during pumping, then return and repeat with different tools. Confirm the trough stays full and Dave’s line plays only once.

## Next Planned Phase

**Phase 1.5b has not started.** Its scope is unconfirmed. Wait for explicit project owner approval before proceeding.
