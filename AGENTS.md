# Project Instructions

Before implementing, modifying or refactoring any feature,
read PROJECT_BIBLE.md in full.

PROJECT_BIBLE.md defines the game's creative vision,
technical architecture, coding conventions and milestones.

- Follow the established design pillars.
- Use strictly typed GDScript and Godot 4.x APIs.
- Do not introduce unnecessary dependencies.
- Prioritise the current development milestone.
- Do not change established gameplay or architectural
  decisions without project owner approval.
- Report any conflicts between implementation requirements
  and the Project Bible.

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
  The opening greybox needs separate approval and its own F6 test scene.
  Preserve F5, the menu and the existing playable village.
- Review `docs/MUDDLECOMBE.png` for visual character and landmark
  relationships. Use the written references for distances, routes
  and the state of the village on Dave’s first morning.

The story bible records approved decisions on the disappearance,
chapter arc and ending that PROJECT_BIBLE.md still lists as TBD.
Distinguish approved direction from working proposals and open questions.
Check PROGRESS.md for implemented features. Creative planning alone
does not authorise implementation or changes to the existing village.

## Asset production

- Before any asset work, open `C:\Users\info\Documents\Game Development\Dave Last Human Art\START_HERE.md`,
  the relevant asset’s `INDEX.md` and `Docs/Workflow.md`. On another machine,
  locate the established art root first. Keep production outside Godot.
- Use the same Source, References, Blender, Review, Scripts, History and
  Scratch folders for each asset. Work in a fresh candidate copy using
  portable relative paths. Preserve originals and dependencies. Never purge.
- Retain the approved master until player acceptance. Archive the previous
  version and job materials under `History/<stage>_<description>/` before
  promotion. Keep one combined preview and concise notes in Review.
- At handoff verify links and assets, update both the asset index and
  START_HERE.md, and distinguish Blender approval, Godot test and live use.
  Publish only to established Godot paths during authorised integration.

## Phase Completion Reports

After completing each development phase, provide a
short Markdown summary containing:

- Features implemented
- Key architectural decisions (if relevant)
- Known issues or limitations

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
