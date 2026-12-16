# Dave Last Human — Organise the art workspace before Stage 2.6

This supersedes Asset_Workflow_and_Cleanup.md. Execute locally on Windows once Stage 2.5.7a has finished. The goal is easy navigation and reliable handoffs. Retain the full history. Skip storage analysis, deletion and deduplication.

## Establish one art workspace

Read applicable project guidance, PROGRESS.md and the latest integration report. Locate the existing Godot project from the open workspace. Leave it where it is. Use the following locations unless an existing production art workspace is already documented.

- Intake and historical source folder — C:\Users\info\Downloads\Dave Last Human
- Proposed durable art root — C:\Users\info\Documents\Game Development\Dave Last Human Art

Keep art outside the Godot import tree. If Documents is redirected to an external sync provider, check with Simon before transferring private files there. If a target exists, inspect it and merge non-destructively. Never overwrite unrelated work. Make reruns idempotent.

## Make these the everyday entry points

- START_HERE.md at the art root — short clickable relative links to Dave, Nigel, the latest combined review for each, current working files, and the Godot project location. Put the next task and anything unresolved at the top.
- Characters/Nigel/INDEX.md and Characters/Dave/INDEX.md — single source of truth per character. Record exact relative paths to Source, current approved Blender file, pending candidate, last approved checkpoint, latest review video, review notes, reusable scripts and history. Include the actual Godot res:// path, export source, stage and status when verified. Distinguish Blender approval from Godot testing and live use. Use explicit unknowns rather than guessing.
- Docs/Workflow.md — conventions and how to resume work. Docs/Migration.md — old-to-new mapping, integrity checks, external dependencies, unresolved items and rollback instructions.

## Keep every asset self-contained

Use the same folders under Characters/Nigel and Characters/Dave. Apply this pattern to future assets under Buildings, Environment, Vehicles, Tools and Props when needed.

- Source/ — original Tripo downloads, texture bundles and incoming model files
- References/ — character studies and concept images
- Blender/ — clearly named editable master and any pending candidate
- Review/ — latest combined video and short review, using stable names
- Scripts/ — maintained, portable scripts
- History/<stage>_<description>/ — previous stage bundles, original scripts, individual previews, HTML players, reports, earlier blends and instructions
- Scratch/<job>/ — intermediate renders and temporary outputs isolated from active files. Retain completed job materials under their history entry.

Keep shared briefs in Docs/Briefs and common scripts in Scripts at the art root. Place uncertain files in a documented review list. Do not dump them into arbitrary categories.

## Organise existing work

1. Inventory the intake folder and protect all originals. Group Nigel’s numbered bundles by stage, using their reports to distinguish the two rig and two waddle tests. Keep original bundle names and internal layouts within History. Preserve cross-folder dependencies using a shared History/Legacy layout when necessary. Keep old reports unchanged and note obsolete absolute links in the index.
2. Verify Nigel_Gestures_Test_001/Nigel_Gestures_Test.blend as the likely ten-action master against the latest Godot export report. Treat Nigel_Godot_Test_001 as an integration review. Confirm whether dave_v2_animated.blend is Dave’s editable source and how dave_v2.glb is used. Keep .blend1 backups and all earlier versions. Do not promote a newer experimental file solely by modification date.
3. Build the organised workspace by copying, preserving dependencies and verifying copies. Do not move, rename or delete anything in Downloads. Handle relative Blender paths carefully. Inspect external resources, linked files, scripts and review HTML. Relink only new working copies if needed. Keep historic copies intact. Reopen masters, check textures, actions, dimensions and rigs, and confirm active files work independently of Downloads. Verify links. Report any unverified or blocked items.
4. Add a concise asset-workflow section to the existing project AGENTS.md if the correct project is identified. Preserve existing guidance and unrelated edits. Point future Codex work to START_HERE.md and the relevant asset INDEX.md. Keep runtime assets, imports, gameplay and scenes unchanged. Do not start Stage 2.6.

## Rules for every future stage

Read the relevant INDEX.md first. Work in a candidate copy. Keep the approved master until the player accepts its replacement. Archive the previous version under its stage before promotion. Keep one combined review and concise report easy to find in Review. Store individual clips, frame sequences, logs and older reviews with the corresponding stage. Keep relative paths portable and avoid hard-coded Downloads paths. Update the index and landing page at each handoff. Publish to the existing Godot asset paths only during authorised integration.

Finish with clickable paths to the landing page, both character indexes, verified editable files and latest previews. List unresolved dependencies and confirm what changed. The original Downloads folder remains a fallback until a separate decision on moving it intact. No deletion or automatic purging.
