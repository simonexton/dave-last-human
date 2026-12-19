# Muddlecombe • The First Morning

Stage 3.5 applies Layout Study 01 in gameplay. [Survey and planner export](../../Art/Environment/Muddlecombe/Review/Stage_3.5/). Open the wooden VILLAGE gate on Day Two to reach the original lane. Stage 3.4 uses the same campsite for occupied arrival and the deserted morning. See [world states](CAMPSITE_WORLD_STATES.md) for vehicle placement and persistence. [Playable prologue](PLAYABLE_PROLOGUE.md)

**Stage 3.1 · Playable layout awaiting Simon’s review · 19 December 2026**

**Stage 3.2c** adds the visually approved furnishings behind the sliding door of [Dave’s campervan](CAMPERVAN.md). Turn left at Morning and left-click the door to open or close it. Dave stays outside. The original views below document Stage 3.1. F5 → New Game keeps the original intro vehicle before the handover. Dev Village retains the earlier test world.

Open `res://scenes/world/muddlecombe/muddlecombe.tscn` and press **F6**. Walk with WASD and steer with the mouse. Look for the empty reception window, follow the gravel to the clock and inspect the pump with left click. Use 2 to clean, then 1 for three turns on the bolt. Operate the pump and watch the small trough. Return past the lamp and the hut.

## Deckchair V2

[Seated side view](../../Art/Environment/Daves_Deckchair_V2/Review/profile.png) · [Gameplay](../../Art/Environment/Daves_Deckchair_V2/Review/gameplay.png) · [Blender and source notes](../../Art/Environment/Daves_Deckchair_V2/INDEX.md)

At Morning turn right from spawn and walk towards the striped chair. Left-click **Sit down**, look around, then left-click **Stand up** in any direction. The chair faces northeast at (−56, 4, 79.2), clear of the adjacent peg. The 0.15 radian pitch on its SeatPoint reclines Dave during the shared bench animation. The standing capsule reserves the front exit or a grounded side alternative. Saving retains the standing location and exploration perspective. No new persistent state.

Godot 4.8 automated checks used isolated user data. The title through New Game and full opening reached camp. The slider and journal opened and closed. Checks covered approach interruption, pause, seated load, first-person return with Reduced Motion, a blocked front exit, the Green bench and a seated developer reset. The shortest camera arm sampled over 36 seated headings was 3.39 m. Rendered clicks from the pitch restored the HUD and mouse capture, followed by a walk to reception. Visual approval pending.

To roll back, remove the chair resource declaration, inherited Deckchair overrides and CampChair instance in [playable_campsite.tscn](../scenes/world/muddlecombe/districts/playable_campsite.tscn). The original layout and opening remain intact.

## Environmental wind · 3.2c.1

[Nine-second fixed-camera recording](../../Art/Environment/LivingGrass/Review/Stage_3.2c.1/Campsite_Breeze.avi) · F5 → New Game. On the way to reception, stop at the silver birch on the right and look down at the longer grass beside the gravel.

Wind was already working. [Verges](../scenes/world/muddlecombe/terrain/verges.gd) uses the [Dev Village foliage shader](../scenes/world/village/foliage.gdshader) on GPU-instanced grass, tufts, daisies and buttercups. The material uses shader TIME, strength and speed 1, and XZ direction (0.91, 0.41). Position, instance variation, a slower gust envelope and squared tip height vary motion while anchoring roots. No global wind parameter is required. The four presets affect shadow rendering only. Trees had no previous leaf or branch animation.

The Dev Village meadow has grass up to 40 cm and seed heads to 50 cm. Muddlecombe plants 9–24 cm verge clumps and smaller tufts. Short plants bend less and fade sooner with distance. The ground texture stays still. Planting skips the central 8.5 m radius of the Green, parts of the pitch and hut approach, and most of the open field away from verges.

Two seconds apart at 1280 × 720, fixed Morning cameras with sky drift held constant and Dave hidden. Counts below use a conservative change of at least 96 levels in one 8-bit RGB channel. The lower HUD strip and the part of the van view containing Dave’s shadow were excluded. Counts indicate visible change in each view, not wind speed. All matched Reduced Motion controls returned zero at that threshold.

| View | Changed pixels |
|---|---:|
| F5 through intro, camp / lane | 88 / 19 |
| F6 camp / beside van / reception / lane | 74 / 39 / 48 / 27 |
| F6 Green facing pump / edge | 3 / 3 |
| F6 grass near oak / birch | 9 / 84 |
| F6 oak / birch crowns | 0 / 0 |
| Dev Village Green / meadow | 80 / 1,718 |

On the lane, Low through Ultra returned 29, 28, 20 and 25 changed pixels at different wind phases. In the closer 1152 × 648 recording, horizontal patch matching at frames 30, 90, 150, 210 and 270 found about 5 px of travel at a foreground blade tip and 0 px at its base. Pause settings Cancel retained movement. Applying Reduced Motion stopped it. Restart kept it stopped. Applying Off restored it and the next launch retained Off. Tests wrote only to an isolated profile.

### Medium performance

No correction was needed. The diagnostic comparison sets only the test material’s wind strength to zero or one. Both runs execute the same shader. Godot 4.8 Forward+ D3D12, RTX 3080 Ti, Morning at spawn, 4.5 m arm, VSync on. Median of three settled 180-frame medians per state. Calls and Godot-reported video memory were identical within each resolution.

| Resolution | Frame ms zero → normal | GPU ms zero → normal | Calls | Video MiB |
|---|---:|---:|---:|---:|
| 1920 × 1080 | 8.527 → 8.559 | 3.161 → 2.751 | 570 | 1,717 |
| 5120 × 2160 | 8.472 → 8.530 | 5.669 → 5.664 | 590 | 2,380 |

Frame differences were under 0.06 ms. GPU results varied between samples, especially at 1080p. These measurements show no consistent slowdown.

[Overhead plan](../../Art/Environment/Muddlecombe/Review/Stage_3.1/00_Layout.png) · [Van](../../Art/Environment/Muddlecombe/Review/Stage_3.1/01_Van.png) · [Reception](../../Art/Environment/Muddlecombe/Review/Stage_3.1/02_Reception.png) · [Lane](../../Art/Environment/Muddlecombe/Review/Stage_3.1/03_Lane.png) · [Bend](../../Art/Environment/Muddlecombe/Review/Stage_3.1/04_Bend.png) · [Reveal](../../Art/Environment/Muddlecombe/Review/Stage_3.1/05_Reveal.png) · [Pump](../../Art/Environment/Muddlecombe/Review/Stage_3.1/06_Pump.png) · [Return](../../Art/Environment/Muddlecombe/Review/Stage_3.1/07_Return.png) · [Overview](../../Art/Environment/Muddlecombe/Review/Stage_3.1/08_Overview.png)

The eight Godot captures use Morning at 1920 × 1080. The gameplay views use a 4.5 m camera arm and hide the HUD for review. The overview uses a temporary elevated camera. The plan traces 501 samples of the playable curve. Shaded extents are indicative.

## Placement and decisions

[Layout B](LEVEL_DESIGN.md) and [the surveyed proposals](VALLEY_ROUTES.json) agree with the brief and the 18 December Studio handoff. They supersede the earlier visitor map’s approximate 107 m walk. The 111 m estimate joins the beats directly. The smoothed walk is **113.98 m**. The full chapter plan includes water collection and tea. This build ends at the existing encounter and walk home. The telephone stays reserved for High Street.

Godot metres, X east, −Z north, Y elevation. The envelope spans X −250 to 250 and Z −300 to 200.

| Place | XYZ | In the scene |
|---|---|---|
| Campsite | −58, 4, 76 | Van door, deckchair, two spare pitches |
| Reception | −42, 3, 61 | Path point beside the hut, tap and notice |
| Lane bend | −11, 1, 46 | Clock silhouette above hedges |
| Green entrance | −19, 0, 20 | Lamp and opening towards pump |
| Village Green | 0, 0, 0 | Pump origin, 15 mm raised paving and working troughs |
| High Street | 74, 1, −6 | Telephone reservation |
| Allotments | 90, 3, 67 | Greenhouse reservation |
| Old Mill | −96, −3, −12 | Wheel reservation |
| Woodland | −97, 10, −91 | Workshop reservation |
| Railway Station | 103, 7, −91 | Ticket office reservation |
| Hilltop Observatory | 6, 25, −157 | Entrance reservation |

## Editing

- Edit the campsite and Village Green scenes in `districts/` and the lane in `routes/`. The main scene owns the six future markers, shared gameplay instances and `OutsideDoor` spawn. Its Morning override only changes the local lighting at startup. Disable **Start In Morning** to start with the saved profile. Settings Apply or Cancel returns control to normal preferences.
- The Green’s `Field` builds 50 m tiles with matching collision. Its exported XZ knots generate the gravel mask. Reopen after editing. The grade, level pads and distant hills are in `terrain/valley.gd`. If moving landmarks, realign knots, pads, gravel widenings, planting exclusions and the separately placed scenery. Future sites are geography only.
- Keep the shared floor, Green and apron under `Village` for Nigel. The former development lane overlay list is empty because the new lane runs directly on the terrain. The encounter markers retain their pump-relative offsets. Existing companion logic assumes a level floor and does not support travelling over the valley slopes.
- Edit wall patterns and hedge lengths on the lane nodes. Lowercase reverses an existing stone module. The mixed walls and birches remain candidates. No approvals or rights statuses changed. Van, hut, notice, tap, chair, pitches, hedges, cottages and stopped 3:17 tower are layout stand-ins. [Stage 3.3](CHAPTER_ONE_FIRST_MORNING.md) makes the tap, notice and bucket interactive in gameplay. The opening uses the original layout.

## Verification

Godot 4.8 stable on Windows. Loaded in the editor and launched the scene directly. The existing F5 menu → Play regression passed repair, observation, arrival, repeat use and a fresh session.

- Fixed 60 Hz input steering with Dave at walking speed covered 111.22 m in 42.78 s from spawn to pump range, then 110.25 m in 42.57 s back to the pitch. Endpoints stop short of solid objects. No airborne ticks or missing centreline floor samples. Peak sampled longitudinal grade was 16.75%. Lateral rays at 0.65 m cleared 3 m along the lane and 4 m at the main bend. Wall base samples cleared the previous floating gap.
- The 4.5 m arm stayed extended along both walks. At five stops, 36 yaw angles each produced no camera-to-pivot obstruction. Normal retraction reached 0.98 m beside the van. Sight checks reached reception, tower and pump. The van is clearly visible on the return by reception. Exact first visibility and unprompted wrong turns need player judgement.
- Rendered input checks covered first and third person, tool selection, pump targeting from both sides, repair entry and return. Automated repair steps used the repair component. The stream, filled drinking surface, Nigel’s arrival, drink and final stage, bench sit and stand passed. No runtime errors. An immediate test exit once warned about ObjectDB instances. Normal direct exit and an explicit scene unload after the same tests were clean.
- Pause, Display, all 16 shadow and time combinations and Reduced Motion wind response passed. Checked 16:9 and ultrawide. Saved preferences predate this work.

Stationary pump view, RTX 3080 Ti, Forward+ D3D12, VSync on, Morning, Medium, 4.5 m arm. Dave at pump-relative XZ (−1, 3), yaw −0.15, pitch −0.22 radians. Medians over 180 settled frames.

| Scene | Resolution | Frame ms | GPU ms | Draw calls at sample end |
|---|---|---:|---:|---:|
| Development village | 1920 × 1080 | 8.571 | 1.961 | 609 |
| Muddlecombe | 1920 × 1080 | 8.601 | 2.605 | 591 |
| Muddlecombe | 3440 × 1440 | 8.604 | 2.781 | 630 |

GPU cost rose 0.64 ms at 1080p. VSync limited the frame-time comparison. These are single-view measurements. Wider performance work remains deferred.

## Studio handoff

**Chapter One / The First Morning / Stage 3.1 / Awaiting Simon.** Campsite, lane and Green are playable via F6. Six district reservations remain proposals. F5 → New Game enters Muddlecombe after the opening. Dev Village is under Shift+F7 on the title screen. See [saving and the journal](SAVE_SYSTEM.md). Review wayfinding both ways and the clock and pump reveals before committing to detailed campsite production. No Studio records or approvals were changed.
