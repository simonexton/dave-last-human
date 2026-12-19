# Dave: Last Human — Project Bible

**Status:** Living design document · Pre-production  
**Target:** Commercial PC game on Steam · Single-player · Third-person exploration and first-person repairs\
**Technology:** Godot 4.x / strictly typed GDScript / Blender  
**Ownership:** Simon — project owner; ChatGPT — creative direction and narrative; Codex — implementation.

This document is the source of truth for design intent and technical defaults. Proposed features are not implemented features. Decisions marked TBD require approval before becoming dependencies. Codex should read this document before implementing features, inspect existing code, and flag conflicts rather than silently changing the vision.

## 1. Game Overview, Tone & Visual Direction

### Premise
Dave arrives for a quiet camping holiday, meets his neighbours and wakes in his tent to discover that everyone in a sleepy British countryside village has vanished overnight. There are no zombies, enemies or battles. There is, however, an unreasonable amount of maintenance to be done.

Explore a scenic, overgrown valley inspired by Somerset, repair its eccentric landmarks, make the campervan increasingly comfortable, and gradually discover what happened to the villagers.

### Design pillars

- **Make things better:** visible, lasting transformations are the central reward.
- **Small pleasures:** tea, familiar tools, satisfying clicks, warm lighting and gentle discoveries.
- **Curiosity without fear:** the disappearance invites investigation, not horror or urgency.
- **British absurdity:** mundane bureaucracy and village eccentricity treated with complete seriousness.
- **A home worth returning to:** the campervan becomes a physical record of Dave’s adventure.

### Tone and narrative rules

Warm, nostalgic, low-stress and deadpan. Creative references: *Wallace & Gromit* and *Untitled Goose Game*; use original characters, designs, dialogue, music and assets. Dave is practical, mildly inconvenienced and quietly kind. He does not constantly deliver punchlines. Let props, signs, notes and animal behaviour do much of the comedic work.

Example original flavour: a notice on a broken fountain reads “Temporarily out of order since 1987.” Dave observes, “Well. No sense rushing it.”

The cause of the disappearance, Dave’s backstory, ending and major quest arcs are **TBD**. Early clues should establish questions without committing to an explanation. No forced horror, gore, combat, lethal hazards, hunger punishment or mandatory timed challenges.

### Art and audio direction

- Chunky clay / stop-motion miniature aesthetic: bevelled silhouettes, slightly wonky proportions, broad shapes and matte tactile materials.
- Rural British visual language: stone walls, hedgerows, weathered signage, village greens, sheds and modest shops.
- Warm golden-hour lighting, restrained palette, soft distance fog and readable silhouettes. Preserve visibility and accessibility over atmospheric effects.
- Use subtle material variation and handcrafted details rather than photorealistic noise. Avoid actual low-frame-rate camera motion; optional stepped prop animation may suggest stop motion.
- Audio prioritises birdsong, wind, kettle whistles, mechanical clicks, cloth rustles and gentle musical accents. Silence and ambience can support mystery without horror stingers.
- Keep the HUD sparse, with contextual prompts and clear feedback. Provide adjustable mouse sensitivity, FOV, volume and motion effects; do not rely on colour alone.

## 2. Core Gameplay Loop & Systems

**Home base → Explore → Inspect → Repair → Receive physical reward / clue → Return home or explore further.**

### Player and interaction

Explore in third person with Dave visible slightly left of centre. Walking and sprinting are camera-relative. Dave turns towards his movement direction, and the player can orbit freely while stationary. Ordinary inspections, operating restored landmarks and observing environmental changes or wildlife stay in third person.

Stage 2.6.1 keeps movement on the player’s CharacterBody3D. Provisional walk and sprint speeds are 2.6 and 5.5 m/s. Dave’s presentation uses actual post-collision velocity to advance the in-place gait on the physics clock. The menu retains independent idle playback. Keep clip selection, support timing and hand attachments in the character wrapper. See [Dave’s rig and animation guidance](../../Art/Characters/Dave/INDEX.md).

The camera identifies potential targets. Dave must have a clear line of sight and be within the configured interaction reach. Show a subtle indicator and action prompt by the target when available. Reserve the permanent crosshair for first person.

One click inspects a broken landmark and enters first-person repair while Dave’s observation stays readable. Release and press again to use a tool. An unfinished landmark offers **Resume repair** without repeating the inspection. Completion, right-click, Escape or walking beyond reach plus a small tolerance restores exploration with confirmed progress and the equipped tool intact. Looking away alone never exits repair mode. **V** toggles exploration perspectives for development and testing. First-person explorers stay in that view after repairs.

`InteractionRay` resolves both the prompt and the action. UI gets first refusal. Camera transitions block interaction. Active repairs take priority, followed by available world actions and finally free tool use. Revalidate unhandled presses against the displayed target and step. Recapture consumes its own click. Tool changes and focus loss cancel held work.

Prefer deliberate input over precision demands, rapid clicking or complex physics manipulation. Mouse and keyboard are the initial baseline; controller support is a later commercial-release requirement.

### Opening, pause and preferences

F5 launches the live main menu. New Game runs the opening and enters Muddlecombe. F6 on `scenes/world/muddlecombe/muddlecombe.tscn` starts directly at camp. `scenes/main/main.tscn` remains the development village. The opening scene owns its camera, lighting, scenery, ambience, idle Dave and waypoint-driven mallard. Reuse presentation scenes without starting gameplay controllers. Replace the standing pose with the deckchair and tea presentation in a future art pass.

The opening and pause menus share themed buttons, settings and confirmation controls. Continue and Load Game use validated player saves. New Game preserves manual saves and warns before autosave rotation. Escape exits repair first, then pauses exploration. Pause freezes the scene tree and hides the HUD while menu input stays active. Resume restores capture. Confirm before quitting or abandoning a session and focus the safe choice first.

[Adventure](SAVE_SYSTEM.md) coordinates versioned progress, restores stable scene state and schedules background autosaves. The physical journal and pause menu use the same slot interface. [Editor test adventures](DEVELOPER_TOOLS.md) have separate storage.

Every persistent puzzle, character encounter, inventory item and story event must consider save and load compatibility and development reset behaviour during implementation. Define stable identifiers, migration and reset rules, and verify them before handoff.

Two other autoloads serve both launch paths. `SceneFade` owns the transition overlay, input lock and window-close request. `Preferences` validates and applies `user://settings.cfg` independently of session state. Settings preview audio and save only on Apply. Cancel restores the applied mix. Master controls SFX, Ambience and UI. Reduced motion suppresses decorative movement and shortens transitions. Optional idle captions can be disabled. Retain all essential dialogue while it has no voice track.

### Gameplay interface

Use the shared Godot theme at `res://assets/ui/themes/dave_theme.tres`. Rounded petrol plaques, cream keycaps, brown edges and soft shadows should feel like small handmade objects. Mustard highlights accompany changes in shape or position. Keep the world visible and reserve the lower centre for tools and dialogue. Subtitles take priority over tool names and introductory hints.

The gameplay HUD observes tool, targeting and repair signals. Each tool definition supplies its own illustration. Keep typography in the theme (currently Godot’s built-in face), gameplay bindings in InputMap, and scale and reduced motion on the HUD. Interface taps use replaceable audio streams.

| Default input | Action |
| --- | --- |
| WASD / mouse | Move / look |
| + or = / − (including numpad + and −) | Adjust third-person camera distance in 0.1 m steps. Hold to repeat. Settings → Controls previews the 2.5–5.5 m range while paused. Default 3.5 m. |
| Shift / Space | Sprint / jump |
| Left click (`primary_interact`) | Inspect, start or resume repair, operate, or use a tool. Hold to clean. Click once per bolt turn. |
| E | Alternative exploration interaction |
| 1–4 | Select spanner, duster, tape or biscuit. Press the selected number again to put it away. |
| Wheel / Q | Cycle tools / put away |
| Right click (`exit_repair`) | Exit repair |
| Escape | Exit repair, pause exploration, resume or close the current submenu |
| H (`toggle_controls`) | Toggle the controls reference without pausing |

### Tools

| Item | Intended role |
| --- | --- |
| Trusty wrench | Tighten bolts, adjust mechanisms, reconnect parts |
| Duct tape | Patch small leaks and secure loose components |
| Feather duster | Clear dust, cobwebs and grime |
| Digestive biscuits | Restore comfort; occasional authored wildlife interaction |

Tools are reusable by default; no durability or resource grind in the slice. Biscuits and tea are comfort items, not universal repair keys. Tool selection should be quick and contextual. Real-world simulation is not the goal: authored interactions should feel physical and satisfying.

### Repairs

Each landmark has a stable ID, inspectable condition, ordered or explicitly gated steps, and a completed visual state. A step declares its required tool/action and feedback. Wrong tools receive a harmless hint, never a penalty. Completion is idempotent: rewards and world changes happen once. Repairs persist across save/load.

Suggested state flow: `UNINSPECTED → READY → IN_PROGRESS → COMPLETE`. Steps can swap meshes, animate components, play audio or reveal clues. Keep individual steps small and readable; use authored sockets and animations before attempting freeform physics.

### Campervan and progression

The van is Dave’s home, workbench and trophy shelf. Upgrades appear physically in the interior and can be interacted with: vintage radio, copper kettle, fairy lights, souvenirs. Landmark completion may unlock van upgrades, new paths, clues or playful perks such as a hi-vis duck companion and jam-tart super-jump. No XP grind or combat skill tree.

The initial van is stationary; whether driving, relocation or multiple parking spots are supported is TBD. Do not implement vehicle physics in Milestone 1. Wildlife companionship is fictional and whimsical, not a real-world animal-care simulation.

Stage 2.5.7c authorises Nigel’s session-only companionship after the first successful pump exchange. Keep his non-blocking inspection area, movement, route checks and one-time dialogue local to gameplay. Follow Dave’s grounded trail using collision-checked steps. Permit a reunion only when the active camera excludes both positions and a clear ground route connects the destination to Dave. Never gate an objective on keeping Nigel nearby.

### Comfort & Tea

Comfort is a non-lethal, optional wellbeing meter. Tea, biscuits and deckchair relaxation restore it. Low comfort may invite a rest through gentle feedback; it must never cause death, block essential repairs, remove progress or create a compulsory maintenance loop. Prototype with a bounded value (0–100), with decay disabled until pacing is playtested. The van kettle is available in basic form from the start; a whistling copper kettle can be a later upgrade.

### Quests, mystery and persistence

Repairs provide local objectives and can reveal narrative clues. Track stable IDs for completed steps, quests, discovered clues, unlocked upgrades and perks. Use data-driven definitions for authored content and separate mutable runtime/save state. Save locally under `user://`; version the schema and validate loaded data. Do not serialize scene node references. Save after major completions and on explicit request; use safe temporary-file replacement where practical. Steam Cloud and achievements are later integration tasks.

## 3. Technical Conventions for Codex

### Engine and code

- Use Godot 4.x APIs only. Pin the exact engine version in the README once selected; do not upgrade without approval. GDScript only unless an exception is approved.
- Strictly type variables, parameters, return types, signals and collection elements wherever the pinned engine supports it. Avoid implicit `Variant` inference from dynamic APIs; validate and cast at boundaries. Use `-> void` for procedures.
- Follow GDScript conventions: `snake_case` for variables, functions, signals and files; `PascalCase` for classes and node names; `UPPER_SNAKE_CASE` for constants and enum members. Use tabs for indentation.
- Use `@export` for tunable designer values and typed `@onready` references. Prefer explicit types for public APIs. Avoid magic numbers and unnecessary inheritance.
- Use `CharacterBody3D` and `_physics_process(delta)` for movement; `InputMap` actions rather than hard-coded keys. Capture/release mouse appropriately when entering menus.
- Use reusable scenes and composition. Scene-local components own interaction and presentation; signals communicate outcomes. Avoid giant manager scripts, fragile absolute node paths and unnecessary per-frame polling.
- Use custom `Resource` definitions (`ToolDefinition`, `RepairDefinition`, `RepairStepDefinition`, `UpgradeDefinition`) for shared authored data. Treat these as immutable at runtime; store player progress separately.
- Keep autoloads minimal: `Adventure` owns the current story state and uses a separate `SaveStore` for persistence. Player movement, repair presentation and local wildlife behaviour belong in scenes, not globals.
- UI observes gameplay state through signals; it does not directly award rewards or mutate repair state.

### Proposed scene contracts

`Player` (`CharacterBody3D`) contains camera pivot, `Camera3D`, interaction `RayCast3D` and tool controller. `Interactable` is a reusable typed component with a prompt and interaction contract; repair-specific behaviour composes it. `Repairable` validates actions, advances steps and signals progress/completion. `Adventure` records completion and unlocks once. `SaveStore` writes and loads validated state. Exact signatures should be defined during implementation, not duplicated speculatively.

Reserve collision layers for world geometry, player, interactables and optional dynamic props; name them in project settings and document masks. Keep interaction ray queries separate from movement collision as appropriate.

### Blender → Godot asset pipeline

- Dave’s presentation scene owns the visual mesh, animation playback and hand sockets. Preserve V2’s 65-bone skeleton, names, hierarchy, rest pose and animation bindings. Keep new clips in separate animation resources. Gameplay uses the presentation interface and remains independent of mesh topology and materials. The planned V3 visual mesh should bind to V2 and retain the ground origin, scale and tool attachments.
- Metric units, unit scale 1.0; **1 Blender unit = 1 metre in Godot**. Author to real-world scale with stylised proportions. Validate against a 1 m reference cube and player proxy (proposed eye height 1.65 m).
- Apply rotation and scale before export where appropriate; preserve intentional pivots (hinges, wheels, handles). Blender is Z-up; glTF export handles coordinate conversion to Godot’s Y-up. Check forward direction in-engine; do not add compensating rotations blindly.
- Export runtime models as glTF 2.0 binary `.glb`, with required textures/materials and animation clips. Keep editable `.blend` sources outside the Godot import tree (or in a directory containing `.gdignore`). Do not rely on live Blender imports for builds.
- Use simple PBR materials, sensible texture sizes, low unnecessary geometry density and reusable props. Bake procedural textures if required; Blender shader graphs do not automatically translate to Godot.
- Keep imported files replaceable. Wrap imported models in authored `.tscn` scenes for scripts, collision, interaction points and overrides; never edit generated import internals. Use simple collision shapes for moving objects, static mesh collision only where appropriate.
- Verify scale, pivots, normals, materials, animation and collision after every new asset type. Maintain source/licence attribution for third-party assets.

### Workflow and quality gates

Read relevant files before changing code. Implement one coherent feature at a time; avoid speculative refactors and dependencies. Update the bible when an approved architectural decision changes. Use Git, commit project settings and Godot UID/import sidecar files where generated and intended for version control; ignore `.godot/`, local exports, caches and secrets. Never commit Steam credentials or signing keys.

Follow the [end-to-end development conventions](../AGENTS.md#end-to-end-implementation). Complete authorised gameplay work through live integration and normal F5 access in the same task. Run relevant automated checks and exercise the affected gameplay through F5 when available. From the workspace parent, use a writable editor profile outside Game and an absolute project path. In PowerShell run `godot --headless --path (Resolve-Path ./Game).Path --import`. Report changes, verification results, unresolved issues, untested behaviour and concise F5 instructions.

## 4. Clean Godot Project Folder Structure

Proposed structure; create folders as needed, not as empty architecture for its own sake. Paths below are relative to the Godot project root unless otherwise noted.

```text
project.godot
docs/PROJECT_BIBLE.md
README.md
AGENTS.md                     # Optional Codex entry point; references this bible
assets/
  models/
    environment/
    props/
    tools/
    campervan/
    wildlife/
  materials/
  textures/
  audio/
    ambience/
    sfx/
    music/
  fonts/
scenes/
  main/                       # Main scene and boot flow
  player/
  world/
    village/
    landmarks/
  campervan/
  interactables/
  wildlife/
  ui/
scripts/
  core/                       # Cross-feature contracts/helpers
  autoload/                   # Adventure, Preferences, SceneFade
  components/                 # Reusable interaction/repair components
  resources/                  # Typed Resource class definitions
data/                        # Authored .tres definitions (no runtime saves)
  tools/
  repairs/
  upgrades/
  quests/
  dialogue/
tests/                       # Test scenes/scripts, fixtures
docs/                        # ADRs, narrative notes, asset licences
source_art/                  # Optional .blend files; include .gdignore
```

Feature-specific scripts live beside their scenes; only shared code goes in `scripts/`. Use lowercase filenames and descriptive IDs such as `village_pump`, `tighten_handle`, `van_radio`. Avoid renaming stable IDs after shipping without a migration. Runtime saves belong in `user://`, not `res://`. Keep `AGENTS.md` concise and explicitly instruct Codex to read `docs/PROJECT_BIBLE.md` before project work.

## 5. Milestone 1 — Greybox Vertical Slice

**Goal:** A playable 5–10 minute experience that proves the complete repair-and-return loop before investing in full art, story or world size. Proposed landmark: a broken village water pump. This is a prototype choice, not locked narrative canon.

### Current playable roadmap

Stage 3.5 adds compulsory registration, morning village access and movable camping gear on pitch seven. The campsite experience awaits Simon’s review. Stage 3.4 connects [A Few Days Away](PLAYABLE_PROLOGUE.md) to Chapter One through the second tea and first transmission. Simon’s gameplay and creative review comes next. Final campsite artwork remains proposed. Chapter Two is outside this milestone. Treat the older checklist below as planning history wherever it differs from the playable route.

### Build order and checklist

- [ ] Create Godot project, pin engine version, initialise Git and document run instructions.
- [ ] Greybox a campervan interior, short countryside lane and village green with one landmark; make a continuous walkable route.
- [ ] Implement third-person exploration and first-person repair controls, collision, jump, camera sensitivity, mouse capture and pause menu.
- [ ] Implement contextual interaction ray, readable prompts and inspect action.
- [ ] Implement tool selection, wrench and feather duster; use placeholder models and feedback.
- [ ] Create water pump repair: inspect, dust grime, tighten loose handle, test pump; show an obvious before/after transformation.
- [ ] Provide harmless wrong-tool feedback; prevent step skipping and duplicate completion rewards.
- [ ] Unlock a vintage radio in the van on completion; make it physically appear and playable with placeholder audio.
- [ ] Add one environmental clue and one dry Dave observation; avoid confirming the mystery’s cause.
- [ ] Implement basic comfort display, tea brewing and restoration; verify low comfort never prevents progress.
- [ ] Implement local save/load for repair step, radio unlock, clue and comfort; test partial and completed repairs.
- [ ] Add placeholder ambience, repair sounds and one Blender-exported `.glb` prop to verify the asset pipeline.
- [ ] Test fresh start, pause/resume, invalid interactions, repeated completion and reload; export a desktop build and play it outside the editor.

### Definition of done

A new player can leave the van, discover the pump, understand and complete the repair without developer help, return to find the unlocked radio, brew tea and reload with progress intact. The transformation is visible, interaction feedback feels satisfying, and there are no blocking errors, duplicate rewards or lethal failure states. Record playtest observations, frame rate and test hardware; assess performance targets after target hardware is agreed.

### Explicitly out of scope for Milestone 1

Full village, drivable van, open-world streaming, multiplayer, combat, elaborate physics crafting, full voice acting, duck AI beyond Nigel’s approved companion scope, super-jump perks, day/night simulation, final art, Steamworks integration and definitive mystery resolution. These are either later candidates or contrary to the core design; do not add them to the slice without approval.

---

**Creative north star:** The player should finish a session feeling that a small corner of the world is a little better than when they arrived — and that Dave has earned his tea.
