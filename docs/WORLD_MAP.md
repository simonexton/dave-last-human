# Muddlecombe | World map and greybox brief

**Stage 2.1 · Proposed layout A · Metres · North up**  
See [the world bible](WORLD_BIBLE.md) for place descriptions and [the story bible](STORY_BIBLE.md) for spoilers.

![Muddlecombe parish visitor map](MUDDLECOMBE.png)

The parish guide shows the valley as visitors remember it. Treat the train, ducks, lighting and clock faces as illustration. On Dave’s first morning the platform is empty, the clocks read 3:17 and Nigel appears only after the pump test. The guide does not establish a live train service, a population of ducks or exact paths.

## Greybox coordinates

Use the pump base as local origin. Godot +X is east, −Z north and +Y up. Each row is a suggested landmark position in metres. Translate the whole layout if the existing pump has a different origin. Keep existing IDs. These are working dimensions for playtesting.

| District | Anchor | X | Y | Z |
|---|---|---:|---:|---:|
| Campsite | Van door | −58 | 4 | 76 |
| Village Green | Pump | 0 | 0 | 0 |
| High Street | Red telephone box | 74 | 1 | −6 |
| Allotments | Greenhouse | 90 | 3 | 67 |
| Old Mill | Wheel | −96 | −3 | −12 |
| Woodland | Workshop | −97 | 10 | −91 |
| Railway Station | Ticket office | 103 | 7 | −91 |
| Observatory | Dome entrance | 6 | 25 | −157 |

## Routes and views

- **Opening walk.** Van → reception (−42, 3, 61) → bend (−11, 1, 46) → green gate (−19, 0, 20) → pump. Approximately 107 m along the centre line. Allow 3 m of clear walking width and widen the corners for the third-person camera. Time the journey using Dave’s actual walk speed.
- **Eastern loop.** Green → High Street → allotments → lane bend → green. Show the red telephone box beyond the green. Give the greenhouse path a stile-free route.
- **Western loop.** Green → mill → woodland → north side of green. Put the stream west of the mill. A repaired footbridge can open the waterside path back to camp. Keep the ordinary route open.
- **Northern loop.** High Street → station → hill junction → woodland. One spur climbs to the dome. Let curious players reach the terrace early. The workshop clue explains the controls inside.
- **Return walk.** Frame the seafoam van between hedges on the way down the lane. From the hilltop, keep a clear view to the green and at least two other things the player can restore.

## First playable route only

1. Preserve the test village and the menu scene. Sketch the new lane in a separate editable level scene. Reuse the existing player, van exterior, pump, trough and Nigel encounter.
2. Start at the van door until the interior exists. Show the empty kettle or water carrier and a direction to the pump. Use a gap in the hedge to frame the clock tower. Let the lane reveal the pump itself at the gate.
3. Place the board clear of the pump’s interaction area. Leave a clear approach from the wall for Nigel. Preserve room to back away from repair mode.
4. Let Dave test the pump, collect water and return by sight. Add the van interior, tea and radio beat in subsequent tasks. Keep the other six districts as distant silhouettes for this build.
5. Test a fresh player without a waypoint arrow. Record the first wrong turn, time to find water and whether the player can explain why they returned to the van. Check the route at both 16:9 and ultrawide. Aim for 5–10 minutes once the complete opening is playable.

**Ready for review when** a player can navigate both ways without prompting, understand the water problem, perform the repair, meet Nigel and hear the first clue without being forced to watch a cutscene.

## Scope guard

The full-game ambition is five chapters over eight districts. The 4–6 hour story, 8–12 hour completionist estimate, 12–15 major jobs and 25–35 small repairs remain hypotheses. Measure the opening before multiplying content. The next design task is the cast and resident connections. No gameplay changes are requested by this document.
