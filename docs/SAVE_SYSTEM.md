# Save Game and travel journal · 3.2d

Version 5 records pitch-relative gear and the pedestrian gate. Version 4 adds the holiday and its journal section. Earlier saves retain morning progress. See the [current save contract](CAMPSITE_WORLD_STATES.md#save-contract) for migration and night checkpoints. [Playable prologue](PLAYABLE_PROLOGUE.md)

**Playable F5 candidate awaiting Simon’s visual and functional review.**

F5 → New Game plays The Night Before. Continue chooses the newest valid player entry across both histories. Load Game offers separate manual and automatic tabs. A new adventure keeps all manual entries and warns about rotation of previous autosaves. Returning or quitting asks before leaving. Progress since the last successful save can be lost.

Use Escape → Save Game during exploration. Exit a repair view first. At the van, open the slider and aim at the brown book on the right. Left-click **Open journal**. Writing uses the same three manual slots. Close or Escape returns to the previous view. To close the slider, left-click the parked panel towards the rear of the van. The journal observation and artwork remain candidates.

## Review images

[Main menu](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/01_Menu.png) · [Continue](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/02_Continue.png) · [Manual saves](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/03_Slots.png) · [Autosaves](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/04_Autosaves.png) · [Pause](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/05_Pause.png) · [Confirmation](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/06_Confirm.png) · [Test adventure](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/07_Developer.png) · [Checkpoints](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/08_Checkpoints.png) · [Physical journal](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/09_Journal.png) · [Open journal](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/10_Open.png) · [Today’s notes](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/11_Notes.png) · [Write in journal](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2d/12_Write.png)

## Files and recovery

Godot’s **Open User Data Folder** opens `user://`. On Windows the normal location is `%APPDATA%\Godot\app_userdata\Dave Last Human\`. Preferences stay in `settings.cfg`. [Developer sessions](DEVELOPER_TOOLS.md) use separate storage.

| Data | Paths |
|---|---|
| Player slots | `saves/manual/1.json` through `3.json` |
| Automatic history | `saves/autosave/1.json` through `3.json` |
| Previous validated entry | Matching file with `.bak` appended |
| Interrupted write | Matching file with `.tmp` appended |

The store writes a sibling temporary file, flushes, checks its contents and parses it. It stages a copy of a valid prior entry before replacing the backup and renaming the temporary file. Success requires a valid reread. On a missing or corrupt primary, the reader tries its backup, then a valid interrupted write. The menu marks recovered entries. An unsupported format version is protected from automatic replacement. A confirmed deletion removes that slot’s recovery copies too.

For recovery, first use **Load Game** and look for a backup or earlier autosave. Save the restored adventure into another manual slot. For a manual recovery, close the game, copy the whole saves folder somewhere safe, then copy the desired valid `.json.bak` over its matching `.json`. Keep the original archive. Avoid deleting an incompatible entry while waiting for a compatible version.

## Persistence contract

[Adventure](../scripts/autoload/adventure.gd) coordinates the playable world. [SaveStore](../scripts/saves/save_store.gd) reads limited-size JSON from a fixed set of paths. Saves supply data only. No script, resource, destination path or scene is selected from the file. Version 3 records the build, adventure ID, save ID, creation and save timestamps, unpaused playtime in seconds, location, chapter, world and story state.

| Domain | Stable meaning |
|---|---|
| `muddlecombe`, `first_morning` | Active playable world and chapter. The opening is complete at the Morning handover. |
| Player | Floor position, yaw, pitch, exploration perspective and equipped tool ID. Camera distance and other player preferences retain their current settings. |
| Inventory | The four permanent tool IDs stay fixed. The morning bucket state grants slot 5 on collection. The equipped ID can be `bucket` only while owned. |
| `village_pump` | Inspection, clean fraction, 0–3 bolt turns, first operation. An operated pump restores both water surfaces and the usable handle. |
| `campervan`, `campervan_door`, `journal` | Observation cursors, stable latch and first journal line. |
| `nigel` | Encounter milestone and first follow observation. An unfinished approach can start again. Completed drinking and dialogue milestones advance to the next beat. The companion returns at the trough, without replaying the introduction. |
| [First Morning](CHAPTER_ONE_FIRST_MORNING.md) | Version 2 entries acquire an unseen bucket and kettle and zero tape progress in memory. Earlier pump, companion and player state survive. See the chapter guide for the state values and recovery points. |
| Story | Phase, active and completed objectives, event and clue IDs, dialogue and observation cursors. Identical scenery types share cursors. |

Loading rebuilds the scene. The field ray and standing capsule check the saved position before falling back to the nearest clear named marker. Bench poses, active animations, held mouse buttons, overlays and repair cameras are transient. Load returns to exploration. Saving waits for door, lever, camera and tool transitions. Stable cleaning progress and committed turns are preserved.

Morning, chapter discoveries, the bucket and kettle transfers, the finished cup, the first transmission, finished repair steps, pump operation and the end of Nigel’s introduction schedule a save after 0.65 seconds of stable play. Requests coalesce. A worker writes a detached snapshot and the game joins it before opening the save interface or leaving. The pencil stays still under Reduced Motion. Manual saves can include a 144 × 81 RGB thumbnail from before pause. Dialogue, debug views and automatic entries use the sunrise illustration when no clean thumbnail is available.

## Extending the game

1. Assign a stable ID to every persistent object. Register new records in `Adventure.fresh()` or its `extensions` dictionary, capture stable component data in `capture()` and apply it in `restore()` without replaying effects. Validate each field in `SaveStore.valid()`. Register explicit dialogue IDs for unique actors.
2. Add story milestones with `Adventure.record_event(id)` or request a coalesced autosave after a committed transition. Derive objectives in `refresh_story()`. Route new journal entries through [the page builder](../scenes/ui/components/save_pages.gd). Gate text by discovered IDs. Keep the map hidden until its artwork and discovery rules are ready.
3. Bump the schema on incompatible changes. Add incremental in-memory migrations in `_read()` before current validation, keep the old file intact and test previous fixtures. The version 1 prototype migrates to version 2 by deriving a missing per-write identifier from the original data. Never reinterpret unknown future versions.
4. Implement dependent resets and round-trip tests. Use the [isolated regression procedure](DEVELOPER_TOOLS.md). Preserve player and development histories separately.

## Measurements

Local Godot 4.8, Windows, RTX 3080 Ti. In 13 headless state round trips, writes including verification took 7.1–11.9 ms and reads 0.39–0.58 ms. At 1920 × 1080 a rendered manual slot click including list refresh took 18.94 ms while paused. Continue through world setup and fade took 3.41 s. These are local measurements, not guarantees on other hardware. Autosaves skip viewport readback. The save list fit 1920 × 1080, 2560 × 1440, 3440 × 1440 and 5120 × 2160.

The pre-stage [workspace checkpoint](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/History/Pre_3.2d/) contains Game.tar, the working-file manifest, Git status and HEAD reference. Extract into a separate directory before comparing or recovering files.
