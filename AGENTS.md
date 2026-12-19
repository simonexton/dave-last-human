# Project Instructions

Before implementing, modifying or refactoring any feature,
read [docs/PROJECT_BIBLE.md](docs/PROJECT_BIBLE.md) in full.

`docs/PROJECT_BIBLE.md` defines the game's creative vision,
technical architecture, coding conventions and milestones.

- Follow the established design pillars.
- Use strictly typed GDScript and Godot 4.x APIs.
- Do not introduce unnecessary dependencies.
- Prioritise the current development milestone.
- Do not change established gameplay or architectural
  decisions without project owner approval.
- Report any conflicts between implementation requirements
  and the Project Bible.

## End-to-end implementation

- Complete the entire authorised feature or asset in the same task. For a
  playable outcome, continue through normal F5 access, verification, fixes
  and documentation. An asset, script or reusable scene alone is unfinished.
- A request for a playable result authorises the routine production steps
  needed to deliver it. Do not pause between Blender preparation, export,
  Godot import and live integration for separate technical approvals.
- Make reasonable implementation decisions independently. Reuse established
  systems and conventions. Resolve routine import, material, animation,
  collision and integration problems and retest until ready for player review.
- Ask only when genuinely blocked by missing assets, significant creative
  ambiguity, required permissions or potentially destructive changes outside
  the authorised scope. Continue all independent work while blocked.
- Preserve player progress, existing functionality, approved characters and
  unrelated gameplay. Never delete original assets or user work. Do not add
  unrelated features or redesign approved mechanics without authorisation.
- These conventions supersede older general requirements for approval
  between routine production steps. Specific player instructions take
  precedence, including narrower deliverables and explicit stopping points.

## Development and testing

- Use the playable game launched with **F5** as the primary environment
  for development and player review. Keep work focused on the finished
  game. Implement features directly in the appropriate gameplay systems
  and existing scenes.
- Retain and use existing developer test scenes internally when useful.
  Create or extend review scenes, calibration controls, animation viewers,
  debugging interfaces or other interactive testing features only when
  explicitly requested by the player.
- Continue automated technical validation and regression testing where
  appropriate. Exercise the affected gameplay through F5 when possible.
- Generate video previews, frame sequences, HTML players, screenshots,
  render sequences, GIFs, contact sheets or separate review documents only
  when explicitly requested. This also applies when diagnosing defects.
- These conventions supersede older review and testing instructions
  in project references, briefs and asset workflows.

## Creative References

Consult the relevant Stage 2.1–2.4 references before working on related features.

- For environments, assets, materials, lighting, character presentation
  and world building, read `docs/ART_DIRECTION.md` and `docs/ASSET_LIBRARY.md`.
  The six approved plates in `docs/concepts/` establish the visual direction.
  Use Plate 01 (Village Green) as the primary benchmark. Check silhouettes
  at exploration distance and working parts up close. Keep plates out of runtime.
  Treat dimensions and production order as proposals. Follow the library’s
  handoff, in-game review and rights checks before adopting replacements.

- Read `docs/WORLD_BIBLE.md` for Muddlecombe’s districts, cast, art,
  sound and the lasting effects of repairs.
- Read `docs/STORY_BIBLE.md` for narrative continuity, dialogue, clues
  and reveal timing. Keep internal spoilers out of menus, store copy
  and early objectives.
- Read `docs/CHARACTERS.md` alongside the world, story and map references
  for relevant gameplay, dialogue, quests, character work and environmental
  storytelling. Dave, Nigel and Professor Arthur Pemberton are established.
  Treat the eight additional residents, their names, prop text and optional
  storylines as proposals. Keep required mystery clues accessible without
  completing optional stories.
- Read `docs/WORLD_MAP.md` for proposed layout, routes, sightlines
  and greybox dimensions. Treat these as proposals for playtesting.
- For level design, terrain, traversal and placement, use layout B in
  `docs/LEVEL_DESIGN.md` where it differs from layout A. Review
  `docs/VALLEY_PLAN.png` and `docs/VALLEY_PLAN.svg` for composition.
  Use `docs/VALLEY_ROUTES.json` for proposed pump-relative XYZ positions
  and elevations in metres (+X east, +Y up, −Z north). Keep it design-only.
- Plan continuous outdoor walks across eight connected districts and
  selected enterable buildings. Start on foot. A gentle day/night cycle
  is planned for later. Unlockable transport remains optional.
  The opening greybox needs separate approval.
  Preserve F5, the menu and the existing playable village.
- Review `docs/MUDDLECOMBE.png` for visual character and landmark
  relationships. Use the written references for distances, routes
  and the state of the village on Dave’s first morning.

The story bible records approved decisions on the disappearance,
chapter arc and ending that `docs/PROJECT_BIBLE.md` still lists as TBD.
Distinguish approved direction from working proposals and open questions.
Check PROGRESS.md for implemented features. Creative planning alone
does not authorise implementation or changes to the existing village.

## Workspace housekeeping

- Keep AGENTS.md, PROGRESS.md and README.md at the Game root. Store
  development briefs in [Art/Docs/Briefs](../Art/Docs/Briefs/) and permanent
  project guidance in docs/. Reference briefs without copying them into Game.
- Launch automated Godot checks from outside Game with an absolute
  `--path` to Game. Keep normal writable editor data paths outside the
  project. On Windows verify APPDATA and LOCALAPPDATA are accessible.
  If sandbox access fails, use an approved launch with a writable profile.
- Keep temporary asset production files in the asset’s Scratch directory.
  For other tasks, keep temporary scripts, captures, logs and outputs in
  the relevant Scratch directory or a job-specific system temp directory.
  Apply the same cleanup rules as for asset production. Preserve .godot/,
  import metadata and UID files.

## Asset production

- **Dave animation compatibility.** Preserve the existing V2 skeleton, all 65
  bone names, parent links, rest transforms and existing clip bindings. Retarget
  incoming motion to V2. Verify against [Dave's rig guidance](../Art/Characters/Dave/INDEX.md)
  before publishing. Keep visuals, animation data and gameplay independent
  so the planned V3 visual mesh can use the same rig and actions.
- Preserve all available original high-resolution models, textures and
  animation sources. Work from copies and keep runtime derivatives separate.
- Open [the art dashboard](../Art/START_HERE.md), the relevant asset INDEX.md
  and [the workflow](../Art/Docs/Workflow.md) before asset work. Keep Art outside
  Game. Use Source, References, Blender, Review, Scripts, History and Scratch.
- **Tripo first.** Use Tripo for primary model generation and retopology
  before Blender. Assume supplied assets may already be optimised. Inspect
  the geometry and actual triangle count in light of the asset’s intended use.
  Treat triangle budgets as flexible guidelines. Flag unusually expensive
  assets. Never decimate automatically. Preserve suitable retopology and
  the handcrafted miniature aesthetic. Only process geometry further or
  rebake textures to address a specific defect or meaningful performance need.
- **Blender.** Validate geometry, UVs and normals. Configure supplied materials
  and textures, check resolution and correct dimensions, orientation and
  origins. Prepare moving parts, pivots, attachments and animations as needed.
  Maintain an editable Blender master and export a game-ready GLB from the
  working candidate.
- **Godot.** When live integration is requested, continue directly through
  import, integration and verification without intermediate approval unless
  genuinely blocked. Preserve existing architecture and functionality. Test
  scale, collisions, interactions and appearance in normal F5 gameplay.
- **GLB textures.** Follow the [verified import workflow](docs/ASSET_LIBRARY.md#glb-texture-storage).
  Keep each Extract-mode GLB, its extracted maps and their Godot import
  metadata together. Matching embedded bytes alone do not establish that
  removal is safe. In Godot 4.8, retaining the import checksum without its
  image can suppress regeneration and cause uncompressed fallback. Removing
  both can change resource UIDs and compression. Never blanket-ignore maps.
  For new assets, decide on a single texture source during export. Verify
  portable paths, clean-import UIDs, materials, colour, normal maps, mipmaps
  and texture memory before adopting any alternative. Keep original Art intact.
- Keep runtime resources portable and self-contained in Game. Use res://
  references without dependencies on Art, Downloads or local absolute paths.
  Maintain reusable utilities and avoid duplicate assets, temporary files
  and development documents that serve no lasting purpose.
- Keep original assets, rights evidence, one approved master, one development
  candidate, recoverable approved versions and reusable utilities. Use stable
  names and portable relative paths. Reuse tools and folders. Preserve the
  master until player acceptance and archive it before promotion. Use the
  candidate for authorised integration without waiting for master promotion.
- Validate assets with Blender Python, Godot and automated checks as
  appropriate. Review integrated assets in the playable game using F5.
- Track temporary outputs in the asset’s existing Scratch folder. Automatically
  remove only verified current-job temporary files after successful checks.
  Keep needed failure evidence. Never clean pre-existing files without explicit
  authorisation. This supersedes older preview and render retention rules.
- Maintain one concise asset index and update START_HERE.md at handoff.
  Distinguish Blender approval, Godot tests and live use. Preserve runtime
  assets and publish to established paths only during authorised integration.
  Record lasting findings in existing project documentation.

## Phase Completion Reports

At the end of each task, provide a concise Markdown summary covering

- What changed.
- Technical verification and regression results. Identify anything unverified.
- Any outstanding issues or limitations.
- How to test gameplay changes using F5, including relevant controls.

Keep the entire report under 150 words.

Do not include file lists, code snippets or detailed
technical explanations unless requested.

Do not automatically begin the next phase.

## Persistence

Every new persistent puzzle, character encounter, inventory item and story
event must consider save/load compatibility and development reset behaviour
during implementation. Follow [the save contract](docs/SAVE_SYSTEM.md)
and [the developer testing conventions](docs/DEVELOPER_TOOLS.md).

## Development Continuity

- Read PROGRESS.md at the beginning of every new session.
- Update PROGRESS.md after completing each development phase.
- Keep it focused on the current implementation, approval
  status and remaining work. Avoid an extensive changelog.
- Preserve outstanding issues until they are resolved.
- Stop at the requested outcome. A new phase outside the authorised task
  requires project owner approval.
