# Dave’s campervan · V1.1

## Interaction targeting

At Morning, turn left and left-click the sliding panel, its curtain or its handle. Once open, aim at the brown book on the right for **Open journal**. Aim at the panel parked towards the rear for **Close campervan**. The empty doorway and general body have no campervan prompt. In [Stage 3.3](CHAPTER_ONE_FIRST_MORNING.md), aim through the open slider at the kettle or radio for their own actions. The old observations remain disabled on the scene.

The central InteractionRay uses its centre ray when it reaches the physical van box. A second query excludes that box and tests the visible surfaces. The exterior occludes, the panel and handle targets follow the animated slider, and the journal has an independent area on its cover. In third person Dave must also have a clear line of sight to the same target within reach. Door travel locks all these interactions until the latch settles. Future interior actions can register their own shape with [add_surface](../scenes/world/vehicles/campervan_targets.gd). The aperture check applies to all interior actions.

Godot 4.8 passed 136 rendered assertions across both perspectives, including repeated clicks, prompt stability, opening and closing, journal use, walking away and back, collision, camera clearance and both saved latch positions. A separate F5-path run verified the opening handover and solid-body occlusion. All 120 save and restart assertions passed with isolated profiles. Simon is retaining V1.1 for now. Further graphics work is deferred.

## Original vehicle refinement

**Awaiting Simon’s visual approval.** [Compare 16 matched views](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/V11/compare.html) · [Editable candidate and rebuild notes](../../Art/Environment/Vehicles/Daves_Campervan_V1/INDEX.md) · [Pre-refinement checkpoint](../../Art/Environment/Vehicles/Daves_Campervan_V1/History/Pre_V11/)

F5 → New Game → Morning. Turn left, orbit the cab and left-click the curtained door. The slider comparison includes the closed and fully parked positions. The comparison page works offline. Move its divider or open either PNG at full size.

Only the gameplay exterior GLB and its extracted texture set changed in Game. Simon rejected V2. The 3.2b editable vehicle was the input. The opening, deckchair, campervan scene, collision, labels, journal, furnished kit, sound and gameplay scripts are unchanged.

### Diagnosis and work

- With normal mapping disabled, the interrupted cab seams, old handle shadows and mottled wheel centres remained. Neutral material revealed the tyre flats, distorted mounts and stepped lamp construction. The two slider outlines came from separate fixed and moving trim. Original texture mipmaps and linear mip filtering were active.
- The original Body had 157 faces covering less than 0.01 atlas pixel each, 121 edges with more than two incident faces and 438 corner normals pointing behind their face. No exact duplicate triangles. Tight cuts and open panel boundaries make indiscriminate welding or normal recalculation risky. The candidate retains the original shell topology outside the local work. Some small UV islands, irregular arch edges and painted seams remain.
- Replaced local wheel, mirror, handle and wiper pieces, inset the hills on the original badge, supported the hubs and badge, rolled the lamp housing into a curved lens and adjusted indicator and lower grille seating. Rounded rubber beads follow the existing windows. Smoothed the screen normals and raised glass roughness from 0.24 to 0.29. Repaired local colour, relief and roughness texels and removed duplicate outer jamb strips. The moving seal remains. All three maps are 2K with the original compression settings.
- Blender reopen confirmed identical extrema, 4.5005 m long, 2.04665 m wide and 2.65782 m tall. All 10,473 retained Body triangles match original vertex coordinates, including all 628 triangles above 1.97 m. Glazing, slider and liner vertex arrays match exactly. The 101-position clearance sweep passed and three closed-door ray grids found no exposed interior furnishings.

### Godot comparison

Godot 4.8 Forward+, RTX 3080 Ti, Medium, Morning, closed door. Same 1920 × 1080 window captures, 25° vertical field of view, camera at van-local (5.5, 2.35, −6.4) aimed at (0, 1.27, 0). Viewport texture reported a logical 3200 × 1800. Medians from 100 frames after warm-up, one run per version. GPU time, calls and texture memory cover the whole scene. The small timing difference includes run-to-run variation.

| Measure | Approved | V1.1 |
|---|---:|---:|
| Exterior triangles | 25,727 | 35,485 |
| Imported vertices | 25,586 | 30,638 |
| Materials / surfaces | 3 / 5 | 3 / 5 |
| Draw calls | 101 | 101 |
| Texture memory, MiB | 1,336.95 | 1,336.95 |
| GPU time, ms | 1.895 | 2.055 |

Checked Morning, Afternoon, Sunset and Night. Sampled a 121-frame camera sweep across the screen and side. No obvious glazing flicker in sampled frames. Very fine lines can still alias. The rendered comparisons use fixed review cameras in the playable scene. A separate isolated main-menu run through the opening verified Morning, repeated door input, journal targeting, opening and closing, chair and bench use, seated save recovery and developer reset. Audio quality was not independently reviewed.

### Rollback

Close Godot. Keep the V1.1 candidate. Restore only the checkpoint’s `Game/assets/models/vehicles/daves_campervan.glb` to the matching Game path and reimport. The original JPGs, import settings and scene are still present. The checkpoint manifest covers 35 files. Avoid restoring unrelated progress or editing the film.

## Approved interior and earlier stages

**Simon visually approved the 3.2a exterior, 3.2b sliding door and 3.2c furnished interior. Commercial clearance remains open.**

The separate Stage 3.2d journal sits on a small ledge inside the right side of the doorway. Aim at the book for **Open journal**. [Journal and save behaviour](SAVE_SYSTEM.md) awaits review.

F5 → New Game → Morning. Turn left and left-click **Open campervan**. Dave remains outside. The kettle is cold, the hob is off and the radio stays silent.

[Doorway](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2c/Doorway.png) · [Close-up](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2c/Close.png) · [Night](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/Review/Stage_3.2c/Night.png) · [Interior workshop](../../Art/Environment/Vehicles/Campervan%20Interior/Camper_Interior_3.2c_V1/INDEX.md)

The [playable campsite](../scenes/world/muddlecombe/districts/playable_campsite.tscn) adds only the [interior](../assets/models/vehicles/camper_interior.glb) under Campervan, rotated +90° about Y. Remove that instance and its resource declaration to revert. The [3.2b checkpoint](../../Art/Environment/Vehicles/Daves_Campervan_V1/History/Stage_3.2b/) includes the original campsite. The exterior, its materials, interaction, collision and film vehicle remain separate.

The galley stands on the 419.5 mm floor with its original 799 mm counter height. Moving the burner and kettle 139 mm towards the centre clears the jamb sightline. The shelf sits 115 mm lower with 43.5 mm between the radio top and batten height. The bench spans the rear wells on a narrowed base at 527 mm. The rug ends inside the sill. The wall behind the curtains remains solid.

The 44,416-triangle study became 44,312 triangles after degenerate face cleanup. Five surfaces share one material and two 1024 × 512 maps. Four prop roots remain independent. Whole-scene texture memory increased 0.75 MiB. Small grille holes and painted marks are best seen close up.

| Door | Frame ms before → after | GPU ms before → after | Whole-frame calls |
|---|---:|---:|---:|
| Closed | 8.659 → 8.632 | 2.842 → 2.951 | 559 → 580 |
| Open | 8.658 → 8.627 | 2.949 → 2.947 | 559 → 580 |

Godot 4.8 D3D12 Forward+, RTX 3080 Ti, 1920 × 1080, Morning, Medium, VSync on. Spawn facing the slider, camera at (−53.802, 5.928, 79.703), 4.5 m arm. Median of three 180-frame medians per state. Differences in frame time were within sample variation. The interior still renders with the door shut.

Blender checked 101 travel positions and 52,440 sightlines through the closed doorway. No slider collisions or furnishings showing through. Godot passed both views, repeated clicks, mid-slide pause, inspection, four lighting profiles and 144 camera orbit samples. Automated New Game played the original intro to Morning with the door shut. Dave walked past reception both ways, repaired the pump and completed Nigel’s encounter. The Dev Village regression passed.

## Stage 3.2b · approved sliding door

F5 → New Game → Morning. Turn left towards the curtained door behind the cab. Left-click **Open campervan**, then target the parked panel and left-click **Close campervan**. F6 on `res://scenes/world/muddlecombe/muddlecombe.tscn` goes straight to camp. The intro still uses its original van.

[Front](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/01_Front.png) · [Rear](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/02_Rear.png) · [Closed](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/03_Closed.png) · [Sliding](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/04_Sliding.png) · [Open](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/05_Open.png) · [Dave](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/06_Dave.png) · [Interior](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/07_Interior.png) · [Glazing](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/08_Glass.png) · [Sunset](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/09_Sunset.png) · [Night](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/10_Night.png) · [Gameplay clip](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/Stage_3.2b/Sliding_Door.avi)

### Exterior and door

The [scene](../scenes/world/vehicles/daves_campervan.tscn) loads the [gameplay GLB](../assets/models/vehicles/daves_campervan.glb). Closed mesh bounds are 4.5005 × 2.047 × 2.658 m including new trim. Scale, pitch transform and spawn are unchanged. The local cut retains the original UVs, paint and curtain. The handle, frame, seal and inner face release together by 12 mm. The assembly moves out, travels rearward and settles at local (0.169, 0, 1.155) in 1.42 seconds. Closing reverses the path. Generated click, slide, stop and latch sounds use SFX.

The fixed layer 1 box (2.06 × 2.65 × 4.48 m, offset +0.10 m X) reserves sliding space even when closed. The arm retracts close to the body. Dave stays outside. Stable door states persist through the save system. Three tinted panes share one glass material. The hill badges, hub caps, grille, lights and editable D4 VES labels are provisional. Covered artwork still exists in the texture. Recheck rights before release.

Use the [Art index](../../Art/Environment/Vehicles/Daves_Campervan_V1/INDEX.md) for the separate Blender candidate, adjustable wear and build scripts. To restore 3.2a, copy the GLB and reusable vehicle scene from the [checkpoint](../../Art/Environment/Vehicles/Daves_Campervan_V1/History/Stage_3.2a/Game/) to their matching Game paths and reimport. The campsite and maps are unchanged.

### Comparison with approved 3.2a

Godot 4.8 D3D12 Forward+, RTX 3080 Ti, Morning, Medium, 1920 × 1080, 4.5 m arm, VSync on. Same views as below. Each cell gives frame ms / GPU ms / whole-frame calls, using three settled 180-frame samples and the median of run medians.

| View | Approved | Closed | Open |
|---|---:|---:|---:|
| Spawn | 8.581 / 2.978 / 547 | 8.691 / 2.910 / 560 | 8.638 / 3.025 / 560 |
| Pitch | 8.621 / 2.775 / 407 | 8.637 / 2.940 / 427 | 8.553 / 2.890 / 427 |

23,037 → 25,727 triangles, one → five mesh surfaces, one → three materials plus two text labels. The same three 2K maps use 10.67 MiB with mipmaps. Whole-scene texture memory rose 2 MiB. The largest median frame increase was 0.110 ms in these VSync-limited samples.

Blender found no moving mesh intersections with body or trim at 101 travel samples. Godot checks covered repeated clicks, pause mid-slide, walking away, targeting from both sides, both perspectives, collision, camera clearance and all four light profiles. New Game ran through the film to a closed door at Morning. Walking to the Green, repairing and running the pump, Nigel’s encounter, returning to camp, sitting and the Dev Village regression passed.

## Stage 3.2a archive · visually approved

The following observations and views describe the checkpoint before the door conversion.

Open `res://scenes/world/muddlecombe/muddlecombe.tscn` and press F6. Turn left from spawn to inspect the driver’s side. Walk around with WASD and use left click for the existing observations. F5 → New Game shows the original vehicle throughout the introduction and changes to this candidate at the Morning handover. Dev Village retains the original.

## Review views

[Dave for scale](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/01_Dave.png) · [Front](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/02_Front.png) · [Rear](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/03_Rear.png) · [Slider](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/04_SlidingDoor.png) · [Reception](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/05_Reception.png) · [Morning](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/06_Morning.png) · [Sunset](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/07_Sunset.png) · [Night](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/08_Night.png) · [Gameplay](../../Art/Environment/Vehicles/Daves_Campervan_V1/Review/09_Gameplay.png)

Godot 4.8, 1920 × 1080, Medium. Front, rear and side use Afternoon. The gameplay capture uses a 4.5 m camera arm. Dedicated review cameras were temporary.

## Files and placement

- [Package and reference index](../../Art/Environment/Vehicles/Daves_Campervan_V1/INDEX.md), [original Tripo GLB](../../Art/Environment/Vehicles/Daves_Campervan_V1/Source/Daves_Campervan_Original-Ret.glb), [working Blender 5.3 file](../../Art/Environment/Vehicles/Daves_Campervan_V1/Blender/daves_campervan_v1.blend), [preparation script](../../Art/Environment/Vehicles/Daves_Campervan_V1/Scripts/prepare.py). Source size 3,233,308 bytes. SHA-256 remained `E9C5836E89026866A28F2E7D11E7238D15031ADA4670D48C0C7A66C746F96D9A`.
- [Runtime GLB](../assets/models/vehicles/daves_campervan.glb) and [reusable scene](../scenes/world/vehicles/daves_campervan.tscn). Ground centre origin, unit scale, local −Z forward, +X right. Uniform scale from 1.000 × 0.455 × 0.591 to **4.500 × 2.047 × 2.658 m** including mirrors. Body about 1.85 m wide. The previous placeholder measured 5.04 × 2.26 × 2.69 m overall.
- At (−58.64, 4, 75.36), yaw −45°, the slider projects to (−58, 4, 76). Dave’s spawn remains (−57.2, 4.02, 76.8). All four imported tyre minima are Y = 0 on the level pitch. Dave’s standing idle mesh measured 1.734 m in the sampled pose. His movement capsule is 1.8 m high.
- Approximate landmarks from the scaled side elevation and Blender geometry include the slider handle at 1.16 m, sill seam near 0.40 m, curtained window from 1.42 to 1.86 m and tyres about 0.70–0.73 m across. Central underbody clearance measured 0.313 m. No physical entry step exists yet.
- One 1.86 × 2.65 × 4.48 m static world box blocks Dave and the camera. Mirrors and bumper tips are excluded from precise collision. SlidingDoor, DoorHandle, OutsideDoor, InteriorCamera, DriverSeat, Front and Rear are passive markers. The interior and seating points are provisional. Only the existing campervan inspection is active.

## Source inspection

Blender found one mesh, **15,898 source vertices, 23,037 triangles and one double-sided opaque material**. No decimation or cuts. Re-export produced 15,902 glTF vertices. Godot’s imported surface has 16,026 render vertices including attribute splits. The triangle count is unchanged.

The indexed source has 377 disconnected groups including UV and normal seams. A diagnostic weld at 0.000001 source units on a disposable copy leaves 11,583 vertices and 14 connected components. There are 660 non-manifold edges and two inconsistent adjacent windings after that weld. No zero-area geometric faces, short vertex normals or obvious widespread shading inversions were found. This is an exterior model with openings. The original custom normals were retained.

One UV set fits in 0–1. Summed absolute triangle UV area is 0.7804, which does not establish unique coverage. 175 triangles have effectively collapsed UVs. Inspect these before repainting. The base colour, tangent normal and packed roughness/metallic JPEGs are each 2048². All three embedded JPEG payloads match the source byte-for-byte. Godot uses sRGB colour, normal mapping, green roughness and blue metallic with unit factors. No global lighting or rendering changes.

The roof and small upper window read clearly. The front grille has uneven open slats, some showing yellow behind them. Round headlights, rear lamps, hubcaps and bumpers read as static details. Wipers and mirrors are simplified. The underside has a dark simplified floor and incomplete mechanical detail. Blender rays pass through the windscreen and cab side openings. There is no transparent glazing material. Seats, a dashboard and back curtain form a partial cab, with no usable living space. The side and rear curtains read as opaque surfaces. Preserve these limitations for review before further modelling.

## Future work only

- [Right side reference](../../Art/Environment/Vehicles/Daves_Campervan_V1/Tripo/right.png) governs the slider. Its outline is part of the shell, with small separate handle islands. A clean object separation is insufficient. Reconstruct a local jamb, sill, door thickness and rear wall. Move the panel, handle, window and curtain slightly outward along +X, then rearward along +Z past the wheel arch. Leave the rail and cab door fixed. Split collision only when entry is designed.
- Build a shallow kitchenette and interior light enclosure behind the new opening. Fit actual cab glass. Separate the two front wheel islands, rebuild the fused rear wheel boundaries and use axle pivots for rotation. Create separate lamp lenses, emissive masks and light anchors before driving shots.
- Replace visible VW roundels on the front grille and rear hatch, verify small hub details and review the recognisable vehicle design and source rights. The white front and yellow rear plate areas need fictional plates. Branding remains for internal review only.
- Cinematic adoption needs wheel and suspension bindings, curtains, a driving seat and dashboard matched to Dave, plus a new camera and continuity pass. Preserve the reviewed film until separately authorised.

## Performance and checks

RTX 3080 Ti, Godot 4.8 D3D12 Forward+, Morning, Medium, 1920 × 1080, VSync on, 4.5 m arm. Each view used three sets of 180 frames after settling. Values show the median of run medians and whole-frame draw calls at sample end.

| View | Frame ms before → after | GPU ms before → after | Calls before → after |
|---|---:|---:|---:|
| Spawn, yaw −0.79, pitch −0.244 | 8.634 → 8.581 | 2.964 → 2.978 | 588 → 547 |
| Pitch (−54.3, 4, 76), yaw 1.41, pitch −0.15 | 8.569 → 8.621 | 2.799 → 2.775 | 468 → 407 |

Vehicle geometry changed from 1,392 triangles across 32 surfaces to 23,037 across one. Compressed mip chains total 11,184,864 bytes (10.67 MiB). Godot’s whole-scene texture counter rose by 10.75 MiB. Uncompressed RGBA8 equivalent with mipmaps would be about 64 MiB. The two VSync-limited views showed no material frame-time regression.

Rendered tests stopped Dave against both sides and ends. A complete circuit and approach to the deckchair had zero airborne ticks and less than 1 mm vertical variation. The 4.5 m arm retracted to 0.82 m near the body. No obstructions crossed the pivot-to-camera line in 144 sampled angles. Both perspectives, campervan inspection, tool slot 2, pause, resume, four presets and all time profiles worked.

The main menu’s New Game path played the original film through to Morning. Automated input reached the Green, component-driven pump repair and operation triggered the stream and Nigel’s drink and encounter, and Dave returned to camp. Bench and development-village regression checks passed. No runtime errors observed.

## Rollback

The shared pitch lives in `districts/campsite_layout.tscn`. In `scenes/world/muddlecombe/muddlecombe.tscn` change the camp resource from `districts/playable_campsite.tscn` to `districts/campsite.tscn`. The latter retains the original van, side door detailing and transform used by the opening. Leave the cinematic and player spawn unchanged.
