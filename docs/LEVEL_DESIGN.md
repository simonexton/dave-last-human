# Muddlecombe | Level design 2.3

**Working layout B · Dave: Last Human · Internal design and Codex handoff**

![Valley plan](VALLEY_PLAN.png)

Use the [editable plan](VALLEY_PLAN.svg) for composition and [route coordinates](VALLEY_ROUTES.json) for placement. The earlier [visitor map](WORLD_MAP.md) supplies atmosphere. This plan retains its eight landmark anchors. The paths, site dimensions and buildings are proposals for testing. Read the existing world, story and character bibles before adding story content.

## Approved direction

- Walk continuously between outdoor locations without visible loading screens. Repairs can open shortcuts. Keep a walkable route to every required objective.
- Plan interiors for the van, pub, bakery, hardware shop, selected cottages, station, workshop and observatory. Use dressed windows elsewhere. Interior transitions may be separate.
- Start with the current warm morning. Later introduce a gentle day and night cycle, visible rewards such as repaired street lamps and no compulsory sleep. Time of day must never lock a story objective. Stopped story clocks still show 3:17 until repaired.
- Start on foot. Leave space to test a bicycle or another playful transport reward later. The railway is closed at the start. No vehicles, train simulation or driving controls are needed for the first route.

## Coordinates and scale

The plan covers a provisional 500 × 500 m envelope. The pump is the local origin. The map extends 250 m either side, 300 m north and 200 m south. Most action is concentrated in the centre. Reserve outer fields for vistas and optional future routes. Do not fill empty space to meet a size target.

All JSON triples are [X,Y,Z] in metres. East increases X, height increases Y and north decreases Z. In the SVG viewBox the map point is (540 + 2X, 725 + 2Z). The PNG doubles those values. Numbered markers and paths are plotted to scale. Scenery, bridge artwork, contour bands and building symbols are illustrative. Read Y from the data. Adjust grades smoothly between landmarks and flatten the ground under functional objects. Translate the complete route as one unit if needed.

| No. | District | Anchor [X,Y,Z] | First sight and later change |
|---|---|---|---|
| 1 | Campsite | Van door [−58,4,76] | A striped chair faces the green. The restored radio draws Dave back. |
| 2 | Village Green | Pump [0,0,0] | The tower appears above the hedge. Test the pump and let Nigel arrive. |
| 3 | High Street | Phone [74,1,−6] | A splash of red beyond the green. Restore the line and hear the first live voice. |
| 4 | Allotments | Greenhouse [90,3,67] | Glass catches the light through bean poles. Water returns to the beds. |
| 5 | Old Mill | Wheel [−96,−3,−12] | Follow the stream. Repair the crossing for a shorter trip home. |
| 6 | Woodland | Workshop [−97,10,−91] | A chimney beyond the oaks leads to Arthur’s notes. |
| 7 | Railway Station | Ticket office [103,7,−91] | The canopy frames the platform. Restore the announcement. |
| 8 | Observatory | Entrance [6,25,−157] | A silver dome marks north. Look back over changes across the valley. |

## Route network

Lengths are rounded 3D straight segments between waypoints. Measure again after smoothing corners and shaping terrain. Walking times depend on Dave’s actual speed.

| Walk | JSON routes in travel order | Length | Purpose |
|---|---|---:|---|
| First morning | opening | 111 m | Find water and learn the way home. |
| Eastern loop from the green | shops → gardens → opening from bend to pump | 312 m approx. | Shopfronts lead to productive gardens. |
| Western loop from the green | mill → woods → oak_path | 326 m | A riverside walk becomes a shaded climb. |
| Northern loop from the green | shops → station → ridge → oak_path | 508 m | Reconnect station and workshop clues in either direction. |
| Hill junction to dome | summit | 109 m | A switchback gives the player two views of the valley. |
| Mill to van | shortcut | 103 m | A repaired bridge roughly halves the 211 m trip via the green. |

The ridge includes the hill junction [0,11,−103]. The gardens route rejoins the opening bend. Connect these intermediate points explicitly. The mill bridge crosses a short mill channel south of the wheel. Keep the stream, trough and edge of the pond out of Nigel’s approach. Use a safe shallow bank or dry return path wherever a player can reach the water.

## The opening in five beats

| Point | Coordinates | What the player should notice |
|---|---|---|
| Van door | [−58,4,76] | Empty carrier, road and a view between hedges. Leave room to orbit Dave. |
| Reception | [−42,3,61] | Brenda’s blue arrow points at the lane. Offer the jug as a small kindness. Keep the arrivals sheet optional. |
| Bend | [−11,1,46] | The clock rises above the hedge. A glimpse of greenhouse glass suggests another walk. |
| Green gate | [−19,0,20] | Reveal the green and brass pump against pale stone. On the return, frame the van roof. |
| Pump | [0,0,0] | Leave room to back away, orbit, operate the handle and see Nigel drink. |

Start with a 3 m clear lane, widening to 4 m at bends. Try a 12 × 10 m near-level campsite pad and a 16 × 14 m clear pump area. Offset the tower to the north of the pump and the noticeboard to one side. Keep the duck’s route clear. Place Colin’s spanner joke after the repair if it prompts players to hunt for a missing tool.

## Stage 3.1 | Opening route greybox

The [F6 world foundation](MUDDLECOMBE_WORLD.md) implements the five Layout B anchors. The smoothed centreline measures 113.98 m. The original brief below remains a record of design intent. The current build uses an empty reception and water notice, reserves the six later districts with markers and leaves the jug, arrivals sheet and later story beats for future work. Layout approval remains open.

Once Simon approves the build, create **one separate, editable test scene** for the campsite, reception, bend, gate and green. Run it directly with F6. Keep F5, the main menu and the working village intact. Use the existing player, HUD, pump, trough and Nigel encounter. Inspect their scene dependencies first. If shared behaviour must be extracted, preserve the existing test scene and verify both.

1. Place named markers at the five opening coordinates. Keep the JSON as a design reference with no runtime dependency. Use simple editable ground, collision, walls and hedges. Keep the van outside until its interior exists.
2. Set the spawn beside the door facing reception. Give a clear sightline to the clock at the bend and the pump at the gate. Use silhouette-only placeholders for distant districts.
3. Preserve existing inspection, first-person repair, partial progress, operation and one-time duck behaviour. Do not add a new water collection system, quests, final art, vehicles, dynamic lighting cycle, automatic navigation or gameplay saves in this pass.
4. Walk both ways without objective arrows. Check approach from both sides of the pump, camera collision, footing, return from repair, and that Nigel never blocks Dave. Test 16:9 and ultrawide. Record actual walk time, wrong turns and where the van first becomes visible on return.
5. Provide views from the van, bend, gate and trough. Report any untested behaviour. Update PROGRESS.md with the result and stop for review.

**Pass condition:** A first-time player finds the pump, repairs and tests it, encounters Nigel and can find the van again without coaching. The full 5–10 minute opening will additionally need water collection, tea and the radio clue in a later phase.
