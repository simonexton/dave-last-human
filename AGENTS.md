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

## Development and testing

- Use the playable game launched with **F5** as the primary environment
  for development and player review. Keep work focused on the finished
  game. Implement features directly in the appropriate gameplay systems
  and existing scenes.
- Retain and use existing developer test scenes internally when useful.
  Obtain explicit player approval before creating or extending dedicated
  review scenes, calibration interfaces, animation viewers, debugging HUDs,
  testing controls or any other interactive testing feature.
- Continue automated technical validation and regression testing where
  appropriate. Exercise the affected gameplay through F5 when possible.
- Generate video previews, frame sequences, HTML players, screenshots,
  GIFs, contact sheets or separate review documents only when explicitly
  requested. This also applies when diagnosing defects.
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
- Keep automation scripts, captures, logs and other temporary outputs in
  the relevant Scratch directory or a job-specific system temp directory.
  Apply the same cleanup rules as for asset production. Preserve .godot/,
  import metadata and UID files.

## Asset production

- Open [the art dashboard](../Art/START_HERE.md), the relevant asset INDEX.md
  and [the workflow](../Art/Docs/Workflow.md) before asset work. Keep Art outside
  Game. Use Source, References, Blender, Review, Scripts, History and Scratch.
- Keep original assets, rights evidence, one approved master, one development
  candidate, recoverable approved versions and reusable utilities. Use stable
  names and portable relative paths. Reuse tools and folders. Preserve the
  master until player acceptance and archive it before promotion.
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

At the end of each stage, provide a concise Markdown summary covering

- What changed.
- What was tested and the results.
- Any outstanding issues or limitations.
- How to experience the changes using F5, including relevant controls.

Keep the entire report under 150 words.

Do not include file lists, code snippets or detailed
technical explanations unless requested.

Do not automatically begin the next phase.

## Development Continuity

- Read PROGRESS.md at the beginning of every new session.
- Update PROGRESS.md after completing each development phase.
- Keep it focused on the current implementation, approval
  status and remaining work. Avoid an extensive changelog.
- Preserve outstanding issues until they are resolved.
- Never begin a subsequent phase without project owner approval.
