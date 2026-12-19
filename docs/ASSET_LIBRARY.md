# Dave: Last Human | Asset library

**Stage 2.4 · Production checklist · Edition 1**

Use the [visual atlas](ART_DIRECTION.md) for art reviews. Each box represents an asset or a small related set. Tick it once the intended version passes an in-game review. An existing placeholder can stay in use until its replacement passes. The order below is a production proposal, not a request to change the build.

## GLB texture storage

Godot 4.8 stable, Stage 3.5. The live import contract includes the texture source files. The project uses 35 GLBs. Of these, 32 contain images that also appear as 101 individual maps (66 PNG and 35 JPEG, 305,729,108 bytes). These copies match the embedded payloads exactly. No direct reference by path or texture UID was found in authored scenes, scripts or materials. Godot generates external material dependencies during import.

1. Preserve the original model and artwork in Art. Inspect each exported runtime GLB's image list and names before importing. For a new textured model, use a stable name and an isolated folder. Avoid exporting a second set of loose maps by hand alongside embedded images. Share existing external materials where that is already the asset's design.
2. For the established Extract workflow, keep `gltf/embedded_image_handling=1` in the model's import settings. Let Godot create the maps once. Track the GLB, generated maps, their matching `.import` files and required UIDs together. Preserve normal-map handling, channel packing, mipmaps and VRAM compression. Leave `.godot/` local. Check for stale outputs when a model or material changes name.
3. Validate a disposable checkout without a cache, using a separate profile and the pinned editor. Run the headless import from outside Game. Inspect diagnostics even when the process exits successfully. Check actual material texture paths, texture dimensions and formats, UIDs and the imported texture data. Compare representative rendered views and texture memory before removing any input.
4. Treat storage alternatives as experiments. A new external-image glTF export with one explicitly managed texture set is a possible pilot if the owner approves a change from GLB. Test path portability and export packaging first. Do not convert approved assets automatically.

### Why the matching maps stay

In the Stage 3.5 cold import with the 101 files omitted and their metadata present, Godot regenerated **zero** of the maps. The import logged 202 errors. The 35 imported model scenes grew from 106,931,688 to 1,105,002,467 bytes on disk. This measures cache storage only. All 101 paths appeared in the baseline models' imported material dependencies.

The narrower cleanup removed three retired van map pairs and 12 generated translations from the index. All 12 translations reproduced byte-for-byte from the benchmark CSV. The clean import retained identical texture cache files for all 130 remaining images and identical import and UID metadata. All 82 mesh surfaces matched in geometry, transforms, material settings and map bindings.

The [Godot glTF importer](https://github.com/godotengine/godot/blob/master/modules/gltf/gltf_document.cpp) compares decoded image data with the generator checksum in the import metadata. A matching checksum can suppress writing a missing file. In the local postbox trial, retaining only the sidecars led to missing-resource errors and uncompressed fallback. Two imports without either maps or sidecars recreated the same images and agreed with each other, but all three texture UIDs differed from the tracked UIDs. The new imports used compression mode 0 in place of 2.

Embedding uncompressed images produced ImageTexture resources. The compressed embedding option produced PortableCompressedTexture2D resources. Neither preserved the existing external CompressedTexture2D contract. The approved Nigel configuration remains unchanged. Do not infer the suitability of a setting for other assets from a single model.

## Stage 2.5 | First three tests

### 1 · Nigel V2 — character and animation

- [ ] `nigel_v2` · Plate 01 · Hero wildlife

**Reference brief.** One plump, bottom-heavy mallard on a plain pale backdrop, full body in a three-quarter side view. Keep both orange feet visible and separated, head upright, wings folded, small curled tail. Forest green head, clean cream neck ring, chestnut bib, warm grey flanks, blue wing flash, mustard bill and two glossy beads for eyes. Leave off the vest, water, scenery and ground base. Match the current duck’s attitude.

**Prepare.** Keep the existing Nigel as a fallback. Measure his in-game standing height, foot contact and drinking reach against the actual trough. Plan independent head, bill, feet and wing movement. Inspect for fused toes, a sealed bill and a neck that cannot bend. Shape or rig those parts in Blender as needed. Leave an attachment point for the future vest.

**Accept when** his feet stay down through the waddle, his bill touches the water without passing through stone, his look towards Dave reads from behind the player, and his eyes remain visible in shade. Test both the menu and the first pump encounter. Keep existing waypoints, signals, subtitles, timing and one-time state.

### 2 · Straight wall — modular fit

- [x] `wall_stone_straight_a` · Plate 06, top left · Approved limestone benchmark
- [ ] Straight walls B–D · Rustic, Weathered and Repaired · F5 review

**Reference brief.** One level, straight section of rounded honey limestone with a slightly uneven cap and sparse golden lichen. Both ends visible. Leave flowers, grass and ground separate.

**Trial dimensions.** 2 m long along local X, 0.45 m thick, 0.9 m high. Origin at ground level in the centre. Snap ends at X ±1 m. Keep the end profile compatible with the next piece. Preserve the original model and adjust a working copy in Blender. Use a simple box collider.

**Accept when** five pieces make a 10 m run without gaps or flickering seams. Test from both sides on a 3 m lane, including a turn with the 4.5 m camera arm. Check the repair ray cannot pass through stone. If the camera crowds Dave, test a wider bend before changing the camera globally.

### 3 · English oak — canopy and performance

- [x] `tree_oak_a` · Plate 05, top left · Hero and Thin visually approved

**Reference brief.** Broad uneven crown, two to four principal limbs, stout twisting trunk, exposed root flare and distinct overlapping leaf masses. Show the entire outline including the roots. Leave ground plants separate.

**Trial dimensions.** Start around 8 m tall with a 9 m crown. Ground origin at trunk centre. Use simple trunk collision and avoid camera collision on small leaves. Keep a version with simplified crown masses for hillsides.

**Accept when** the oak is recognisable in silhouette, Dave can pass under the chosen route, the clock remains visible from the bend and distant copies retain the crown shape. Compare the same camera view with one and then twenty instances. Record frame time, test resolution and hardware before setting budgets.

## Opening route | Next production batches

### Campsite and return journey · Plate 02

- [ ] `van_exterior` — seafoam and cream body, wheels, roof rack, mirrors and clear step. Separate sliding door and test headroom with Dave.
- [ ] `van_interior` — birch cupboards, workbench, gingham curtains, sleeping area and trophy shelf. Block out reach and camera clearance first.
- [ ] `van_tea_set` — empty kettle, separate lid, carrier and two enamel mugs. Align handle pivots and hand grips.
- [ ] `van_radio` — vintage case, dial and switches. Allow an inactive and working state.
- [ ] `camp_chair` — striped deckchair with seat and foot markers for a future seated pose.
- [ ] `camp_reception` — timber hut, stable door, counter, bell and arrow notice. Keep text editable.
- [ ] `camp_props` — jug, unsigned arrivals sheet, tent, bedroll, picnic blanket and spare peg tin.

### Lane and green · Plates 01, 02, 05 and 06

- [x] `lane_surface` — [2.10.1 VillageGrass and GoldenGravel](../../Art/Environment/GroundSurfaces/INDEX.md) share world-space scaling and a route mask. Live for player review.
- [x] [2.10.2 stone materials](../../Art/Environment/GroundSurfaces/INDEX.md) — SomersetCobbles, LimestoneFlags and PumpPaving share the ground shader. Temporary examples at Mill Cottage and the pump await F5 review.
- [ ] `pump_body` — green casting, spout and brass bands. Preserve the existing outlet marker.
- [ ] `pump_working_parts` — separate bolt, pivot, lever, wooden grip, grime and removable web patches.
- [ ] `pump_trough` — hollow limestone rim, water plane and duck access. Test splash and fill positions.
- [ ] `green_pad` — worn gravel oval, scattered setts and two edge variants.
- [ ] `green_clock` — tower silhouette, editable face and independent hands. Stopped time 3:17.
- [ ] `green_pond` — bank, shallow edge, water surface, reeds and clear player return route.
- [ ] `green_furniture` — parish board, bench and editable repair tag. Leave Nigel’s path open.
- [ ] `hill_dome_proxy` — distinctive pale dome for the distant ridge sightline.

### Vegetation kit · Plate 05, left to right

The oak is tracked in the first batch. Build remaining pieces as their locations need them.

- [ ] `tree_willow_pollard` — knuckled crown beside pond and mill.
- [ ] `tree_apple_blossom` — leaning form for gardens and allotments.
- [ ] `tree_birch` — four silver birch variants live for [F5 creative review](../PROGRESS.md#silver-birches).
- [ ] `hedge_box` — trimmed straight run with compatible ends.
- [ ] `hedge_hawthorn` — informal flowering lane edge.
- [ ] `shrub_dog_rose` — garden and wall accent.
- [ ] `fern_bracken` — shaded clumps.
- [ ] `grass_meadow` — low and tall tufts, slight colour variation.
- [ ] `flower_daisy` — small pale clusters at camp and green.
- [ ] `flower_buttercup` — yellow meadow scatter.
- [ ] `flower_foxglove` — upright verge accents away from the repair view.
- [ ] `flower_bluebell` — woodland drifts.
- [ ] `reeds_bulrush` — pond and mill edge groups.

### Boundary kit · Plate 06, left to right

The straight wall is tracked in the first batch. Reuse its end profile and material.

- [ ] `wall_stone_corner` — right-angle return with two snap points.
- [ ] `wall_stone_slope` — stepped course and upright caps. Fit to measured terrain.
- [ ] `post_limestone` — capped pier with hinge sockets.
- [ ] `fence_rail` — rough timber three-rail section.
- [ ] `fence_picket` — cottage pickets with slightly varied tops.
- [ ] `fence_hazel` — woven allotment hurdle.
- [ ] `stile_timber` — steps and handpost. Keep an alternative walkable path.
- [ ] `gate_farm` — five bars and diagonal braces.
- [ ] `gate_footpath` — low oak gate at reception.
- [ ] `gate_cottage` — teal planks and ring latch.
- [ ] `gate_iron` — green ironwork with a simplified collider.

For every functional gate, use separate posts and leaf, a hinge-axis origin and a clear swing arc. Check the latch from both approaches.

## Later batches | Schedule after route testing

- [ ] **Dave V3** — retain V2 as fallback. Review hair, silhouette, joints, tool sockets and finger poses separately. Test idle, walk, run and jump.
- [ ] **Tools** — spanner, duster, tape and digestive. Match hand and first-person offsets independently. Verify the handle stays in the palm through movement.
- [ ] **Cottage kit · 03** — low stone shell, two-storey gable and limewashed shell. Interchangeable doors, window boxes, chimneys, porch, pantiles, slate and thatch.
- [ ] **Resident details · 03** — ceramic frogs, blue watering can, roses and vegetable bed.
- [ ] **High Street · 04** — bakery, ironmonger, post office and pub façades. The live 2.9.1 phone box is a closed exterior. Separate the door and add an interior, handset and dial for future interaction. Proofread editable signage.
- [ ] **Shop props · 04** — striped awning, two paper bags, loaves, brush, watering cans, post bike, panniers, pub bench and drake sign.
- [ ] **Distant districts** — greenhouse, sheds, mill wheel, footbridge, workshop, station canopy and observatory. Confirm their layouts before detailed production.

## Handoff standard

Follow the [end-to-end workflow](../../Art/Docs/Workflow.md). For playable requests, complete preparation, integration and F5 verification in one task. Reuse existing utilities and preserve approved checkpoints and dependencies. Create review tools or media only on explicit player request, including during diagnosis.

1. Keep the untouched generation, source reference and licence record together outside the Godot import tree. Record tool, date, project ID, visibility and rights evidence. Flag unresolved commercial clearance before release.
2. Save an editable Blender working copy and a versioned GLB. Use 1 unit per metre. Check scale, axes, normals, textures, pivots and material slots. Preserve skeletal transforms when testing rigs.
3. Keep runtime assets self-contained in Game. Integrate candidates into existing gameplay scenes, using wrappers where helpful for scripts, collision, markers and interaction. Preserve gameplay identifiers and imported internals.
4. Test the affected gameplay through F5 and run relevant automated regression checks. Record triangle count, texture sizes and measured performance where available. Resolve defects and retest before handoff.
5. Log each candidate in the table. Keep the previous working variant until the replacement passes. A visual approval does not imply technical or commercial clearance.

| Candidate | Source and version | Mesh / textures | Runtime test | Clearance | Decision |
|---|---|---|---|---|---|
| Nigel V2 | [2.5.7a GLB](../../Art/Characters/Nigel/INDEX.md) | 22,740 triangles, two 4K maps and one 2K packed map | F6 approved, 2.5.7b menu and pump integrated | Pending | Awaiting live review |
| Adjustable spanner | [2.7.1 Tripo candidate](../../Art/Tools/Spanner/INDEX.md) | 19,602 triangles, 3 × 4K maps | F5 movement, both views and pump repair | Pending | Awaiting player approval |
| Feather duster | [Tripo candidate](../../Art/Tools/FeatherDuster/INDEX.md) | 9,900 triangles, 4 × 4K maps packed into 3 runtime textures | Both views, movement, pump cleaning and reduced motion | Pending | Awaiting player approval |
| Duct tape | [Stage 2.7 Tripo roll](../../Art/Tools/DuctTape/INDEX.md) | 1,518 triangles, 3 × 1K runtime textures | Both views, movement, tool switching and pump | Pending | Awaiting player approval |
| Digestive biscuit | [Stage 2.7 Tripo candidate](../../Art/Tools/Biscuit/INDEX.md) | Original 1,898 triangles, 3 × 1K maps | Both views, movement and tool switching | Pending | Awaiting player approval |
| Red telephone box | [2.9.1 Tripo exterior](../../Art/Environment/TelephoneBox/INDEX.md) | 11,065 triangles, 3 × 2K runtime textures | Village Green, four approaches and camera | Pending | Awaiting player approval |
| Pillar postbox | [2.9.2 Tripo exterior](../../Art/Environment/PostBox/INDEX.md) | 3,722 triangles, 3 × 1K runtime textures | Eight approaches, camera and Nigel circuit | Pending | Awaiting player approval |
| Victorian street lamp | [2.9.3 Tripo lamp](../../Art/Environment/StreetLamp/INDEX.md) | 4,614 triangles, 3 × 1K runtime textures | Five temporary placements, independent glass and light, collision and Nigel circuit | Pending | Awaiting player approval |
| Cast-iron bollard | [2.9.4 Tripo bollard](../../Art/Environment/Bollard/INDEX.md) | 1,150 triangles, 3 × 1K runtime textures | Two temporary placements, shared resources, cylinder collision and Nigel circuit | Pending | Awaiting player approval |
| Wooden village bench | [2.9.5a Tripo bench](../../Art/Environment/Bench/INDEX.md) | 4,670 triangles, 3 × 2K runtime textures | West Green, [2.9.5b sitting](../../Art/Characters/Dave/INDEX.md), collision and Nigel circuit | Pending | Awaiting player approval |
| Village noticeboard | [2.9.6 Tripo board](../../Art/Environment/Noticeboard/INDEX.md) | 5,858 triangles, 3 × 2K runtime textures | Temporary north Green placement, blank cork, local markers, day/night and collision checks | Pending | Awaiting player approval |
| Village fingerpost | [2.9.7 Tripo fingerpost](../../Art/Environment/Fingerpost/INDEX.md) | 2,846 triangles, 3 × 1K runtime textures | Southwest Green, two independent arrows, four lettering faces, day/night and collision checks | Pending | Awaiting player approval |
| Traditional litter bin | [2.9.8 Tripo bin](../../Art/Environment/LitterBin/INDEX.md) | 3,624 triangles, 3 × 1K runtime textures | Northwest Green, lined opening, day/night visibility, collision and route checks | Pending | Awaiting player approval |
| Wooden barrel planter | [2.9.9 Tripo planter](../../Art/Environment/BarrelPlanter/INDEX.md) | 2,776 barrel + 448 optional soil triangles, 3 × 1K maps | East Green, empty and filled, day/night visibility, collision and route clearance | Pending | Awaiting player approval |
| Vintage bicycle | [2.9.10 Tripo bicycle](../../Art/Environment/Bicycle/INDEX.md) | 20,107 triangles, 3 × 2K maps | West Green, 28 spokes per wheel, parked contact, folding stand, day/night and collision checks | Pending | Awaiting player approval |
| Village stocks | [2.9.11 Tripo stocks](../../Art/Environment/VillageStocks/INDEX.md) | 4,648 triangles, 3 × 2K maps | North Green, level feet, clear openings, static collision and inspection markers | Pending | Awaiting player approval |
| Village memorial | [2.9.12 Tripo memorial](../../Art/Environment/Memorial/INDEX.md) | 8,571 triangles, 2 × 4K and 1 × 1K | West verge, 290 × 230 mm lettering area, static collision and inspection markers | Pending | Awaiting player approval |
| Straight wall A | [2.11.1b limestone refinement and 2.11.1 comparison](../../Art/Environment/Boundaries/Wall_2.11.1_V2/INDEX.md) | 22,356 triangles, one surface, three 2K maps | [Editor Play · campsite lane](../PROGRESS.md#somerset-limestone-wall) | Pending | Simon visually approved all four profiles |
| Straight walls B–D | [2.11.2a limestone variations](../../Art/Environment/Boundaries/Wall_2.11.2a/INDEX.md) | 17,748 / 21,588 / 21,588 triangles, one surface and three 2K maps each | [10 m and 24 m trials](../PROGRESS.md#somerset-limestone-wall) | Pending | Awaiting Simon’s F5 review |
| English oaks | [2.10.6b Hero and Thin](../../Art/Environment/Trees/INDEX.md) | 209,896 / 164,936 triangles, three 4K maps each | Two of each in Play, fitted root capsules, [1080p audit](../PROGRESS.md#village-green-benchmark). Twenty-tree trial outstanding. | Pending | Visually approved and accepted for this stage. Minor shallow-root foot clipping deferred to polish. |
| Silver birches | [Stage 2.5 Tripo variants](../../Art/Environment/Trees/INDEX.md) | Full 229,990, Leaning 244,952, Thin 195,000, Young 204,848 triangles. Three 2K maps each | [Seven placements and PC audit](../PROGRESS.md#silver-birches), fitted collision and individual observations | Pending | Awaiting creative review, especially Thin's crown depth |
