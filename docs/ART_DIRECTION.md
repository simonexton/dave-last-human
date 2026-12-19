# Dave: Last Human | Art direction

**Stage 2.4 · Approved visual references 01–06 · Edition 1**

Muddlecombe should feel as if someone made it by hand, lived in it for years and stepped out five minutes ago. A thumbprint in the paint, a worn patch near a latch and two paper bags waiting outside a bakery tell three different stories. Put that detail where Dave will stop to look.

The six paintings below establish the visual direction. Use the level plan for distances, the story bible for continuity and PROGRESS.md for implementation status. Production settings and dimensions in [ASSET_LIBRARY.md](ASSET_LIBRARY.md) are starting points for tests. This document does not request gameplay changes.

## The two views that matter

**Walking behind Dave.** A landmark should be recognisable above a hedge. At the next bend, show the way through a break in a wall or a pool of sunlight. Frame the return journey too. The cream roof of the campervan should be visible before its wheels.

**Working with Dave’s hands.** Keep the part that moves easy to pick out against the body of the object. Give a bolt a broad brass face and a readable gap behind the handle. Place damage where the player can reach it. A completed repair should still look old, with one unmistakable improvement.

## Approved visual atlas

### 01 · Village Green

![Dave and Nigel beside the restored green pump, with the pond, clock and observatory behind](concepts/01_village_green.png)

**Primary visual benchmark.** Keep the oval of pale gravel around the pump open. Give the drip, water surface and bill of the duck room to read. Use the pond and pollarded willow as a pair. Separate the silhouettes of the tower and dome. In the playable opening, set stopped clocks precisely to 3:17. Nigel arrives after the first pump test.

### 02 · Campsite

![Dave with the empty kettle between his seafoam campervan and the reception hut](concepts/02_campsite.png)

Preserve the cream roof, seafoam body, gingham curtains and orange deckchair. Through the open van door, a warm wooden cupboard and two enamel mugs suggest a home. The blue arrow, bell and jug make the reception hut worth a second look. Keep a clear lane between the van and hut. No Nigel in the opening here. His independent menu appearance is fine.

### 03 · Cottages

![Three homes with teal, mustard and red doors and different rooflines](concepts/03_cottages.png)

Vary the roofline before changing paint. Pair the low pantile cottage with ceramic frogs, the tall slate gable with a rose and porch, and the thatched cottage with an unruly vegetable patch. Reuse door and window dimensions. Keep the slight lean in the trim so doorways and steps remain easy to traverse. Resident assignments remain story proposals.

### 04 · High Street

![Bakery, ironmonger, post office, pub and telephone box along a curving lane](concepts/04_high_street.png)

Read the street in three passes. From the green, see the red phone box. From the corner, recognise the awning and pub sign. At arm’s length, find Arthur’s bag and Derek’s bike panniers. Keep the telephone box accessible on all approaches. Build editable signs separately and proofread the final wording. The duck sign is a useful visual motif.

### 05 · Vegetation

![Four trees, four hedge and shrub types, and six ground planting groups](concepts/05_vegetation.png)

The oak spreads sideways. The willow branches from knuckles. The apple tree leans. The birch rises lightly above the hedge. Preserve those shapes as foliage gets simpler with distance. Group wildflowers where wheels and boots would spare them. Leave the centre of paths bare. Use separate ground plants so every tree does not repeat the same ring of daisies.

### 06 · Walls, fences and gates

![Stone boundaries, timber fencing, stile and four hinged gate designs](concepts/06_boundaries.png)

Simon approved [Traditional A · 2.11.1b](../../Art/Environment/Boundaries/Wall_2.11.1_V2/INDEX.md) in all four F5 lighting profiles. Use its honey tones, mineral variation, sheltered growth and lime mortar as Muddlecombe’s limestone material benchmark for the [straight wall family](../../Art/Environment/Boundaries/Wall_2.11.2a/INDEX.md).

Honey limestone ties the village together. Put lichen on sheltered joints and wear on top stones. Vary the middle of each modular piece while keeping compatible ends. Hinges should make the direction of swing obvious. Keep a step-free way around the stile.

## Materials, colour and light

Use these working swatches to start a scene. Judge them together in Godot under the same light. The environment colours are proposed paint colours, not exact samples.

| Use | Colour | Treatment |
|---|---|---|
| Ironwork and pump | Petrol green `#245752` | Rounded casting seams, chips limited to edges, worn handle |
| Van panels | Seafoam `#639C87` | Soft enamel sheen, sun-faded upper edges |
| Stone | Honey `#CDA56D` | Several warm values, lighter mortar, contact darkening at joints |
| Roofs | Terracotta `#B65B39` | Shallow overlapping rows, occasional offset tile |
| Leaf masses | Olive `#839451` and deep green `#486B41` | Broad warm tops and cooler undersides |
| Navigation accents | Telephone red `#AD3527` and brass `#E9B94F` | Reserve saturated accents for distinct landmarks and use points |
| HUD | Cream `#F5EBD5`, ink `#392F29`, orange `#D87538` | Preserve the existing theme, icons and selection cues |

- **Shape:** Build the outline first. Bevel touchable edges. One crooked chimney per roof is usually enough. Keep hardware, locks and hinges substantial at gameplay distance.
- **Surface:** Favour matte clay, carved timber and soft cloth. Reserve sharper highlights for water, eyes, glass and polished metal. Keep painted shadows subtle so objects survive a later change in time of day.
- **Light:** Establish one warm morning sun, cool readable shade and gentle haze between hills. Protect detail on Dave’s hair and hoodie. Use clear focus through the repair area. Avoid a blur effect that hides working parts.
- **Motion:** Keep the camera smooth. Give wildlife a pause before a reaction. Move foliage tips gently and leave the trunk still. Respect reduced motion settings.
- **Humour:** Let props deliver the joke before Dave speaks. Avoid repeated jokes on generic scenery.

### Development lighting · 2.10.3b

For F5 review against the Village Green and ground references, use the playable daylight profile. The menu has separate art lighting. Sun #FFF1DC at 1.30 and 0.8° retains its original angle. Sky ambient #CBDDF0 at 0.60 mixes 60% sky. Horizon #DCE7EB and fog #D8E3E8 at 0.002 keep the distance cool. Filmic exposure 0.84 and white point 4 remain fixed. Sky fill fades to zero before night switches to its original fixed ambient colour. Both modes share the rendering enhancements.

The 4096 directional map uses four blended cascades over 65 m, Soft Medium filtering, normal bias 1.25 and short contact shadows. Medium half-resolution SSAO uses radius 0.35 m, intensity 0.8, power 1.2 and detail 0.5. Review boots, wheels, stone joints and clothing folds in motion with 2× MSAA and 8× anisotropic filtering. Keep texture colours independent from the lighting trial.

## Dynamic skies · 2.10.4

Compare the four [sky studies](../../Art/Environment/Skies/References/) in F5 using Display → Time of Day. Morning keeps the approved scene lighting under scattered cornflower skies. Afternoon raises the sun to 56° over fuller cumulus. Sunset pairs 8° sunlight with cool fill and 42% amber lamp power. Night retains the cool fixed fill and full lamp power under a 30° moon. Check cloud edges against the roofs, stars during rotation and the readability of the pump in shadow.

Tune each profile on EnvironmentLighting. The morning light and fog come from the scene. Wind speed controls a continuous drift independently of the 2.5 s lighting blend. A far-depth shader samples a curved cloud layer in world directions. The separate procedural sky supplies stable indirect light and reflections. Clouds obscure the disc visually and cast no ground shadows. Time stays fixed until selected.

## Review before accepting an asset

1. Launch the playable game with F5. Compare the asset at normal gameplay distance with the closest plate. Does the silhouette still read?
2. Orbit and approach from the other side. Check the heel of a wall, back of a sign or underside of a wing for holes, seams and baked highlights.
3. At repair distance, check prompts, reach, joint motion and a clear line of sight. Test 16:9 and ultrawide with the HUD on.
4. Revisit after the interaction. Compare both states in Godot and note performance and remaining defects. Use the [asset workflow](../../Art/Docs/Workflow.md) for review media and temporary files.

The six originals live in `docs/concepts/`. Keep the reference board out of the runtime import pipeline. Use a clean single-subject reference for each future image-to-3D test.
