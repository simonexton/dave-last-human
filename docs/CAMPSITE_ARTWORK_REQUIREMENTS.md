# A Few Days Away · campsite artwork requirements

## Stage 3.5 · Make Yourself at Home

[Gate and equipment handoff](../../Art/Environment/Muddlecombe/Review/Stage_3.5/ARTWORK_REQUIREMENTS.md) · [Survey guide](../../Art/Environment/Muddlecombe/Review/Stage_3.5/LAYOUT_GUIDE.md). Retain the entrance and approach markers with each movable root. The measured layout supersedes the previous fixed pitch positions.

## Studio handoff for Simon

All new scenery and residents below are temporary procedural stand-ins. Use the [paired views](PLAYABLE_PROLOGUE.md#review) to judge scale and narrative continuity. Start with the three residents and reception, then Dave’s equipment and tent, then pitch six and the remaining dressing. Priority 1 comes first. Dimensions and budgets are proposals per item or set. No generation submitted, credits used or Studio records changed.

Use metres, Y up, X across and local +Z towards the viewer, including tent entrance, clock face, seat front and service window. Ground-centre roots for freestanding items, base centre at the support for props. Lay paper face up with its bottom edge towards +Z. Model pegs and poles along Y from their planted ends. Keep a common pitch origin for tent stages. Keep targets separate from render geometry and preserve their accessible side.

- **Character** · Simon can use Studio multi-view and Tripo for the body, then Blender for separate head, grip and seated contacts. No changes to Dave’s rig.
- **Kit** · Use multi-view Tripo for solid forms where helpful. Assemble modular parts with independent pivots in Blender.
- **Detail** · Build small hardware, cloth and moving parts directly in Blender.
- **Print** · Original editable illustration on a simple mesh. Keep readable copy replaceable.

| Priority | Asset | Suggested file | Purpose and location | W × H × D (m) | Attachments | Motion | Interaction | Triangles | Texture | Method |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Margaret | `margaret.glb` | Attendant behind reception counter | 0.57 × 1.75 × 0.45 | Feet, head, pen grip and badge | Head turns, page gesture | Talk at chest | 18–30k | 2K | Character |
| 1 | Barry | `barry.glb` | Awning advice at pitch 6 | 0.62 × 1.78 × 0.48 | Feet, hat, tool grip | Head tilt and hands | Talk beside bolt | 18–30k | 2K | Character |
| 1 | Jean | `jean.glb` | Seated reader at pitch 6 | 0.56 × 1.36 × 0.77 | Seat 0.46 high, feet and pencil hand | Head and forearms | Talk above paper | 18–30k | 2K | Character |
| 1 | Reception furniture | `reception_counter.glb` | Hut window, counter and chair | 2.18 × 0.94 × 0.55 | Counter top and chair seat | Fixed | Look inside above counter | 3–6k | 2K | Kit |
| 2 | Reception register | `guest_register.glb` | Open page on counter | 0.55 × 0.04 × 0.36 | Spine and page | Optional page | Window target shared | 1–2k | 1K | Detail |
| 2 | Margaret’s mug | `office_mug.glb` | Right of register, unfinished tea | 0.16 × 0.16 × 0.16 | Base and tea level | Fixed | Look at mug | 1–2k | 1K | Detail |
| 2 | Reception keys | `office_keys.glb` | Left of register | 0.17 × 0.03 × 0.10 | Ring centre | Fixed | Window target shared | 1–2k | 512 | Detail |
| 1 | Pitch marker set | `pitch_posts.glb` | Identify pitches 5–7 along path | 0.54 × 1.28 × 0.10 | Ground and both number faces | Fixed | Seven discovery radius | 300–800 | 512 | Kit |
| 2 | Camping leaflet | `pitch_leaflet.glb` | Counter, assigned pitch and rules | 0.35 × 0.02 × 0.24 | Page centre | Fixed | Check-in and journal | 100–300 | 1K | Print |
| 1 | Packed equipment | `camp_kit.glb` | Clickable bag inside slider | 0.29 × 0.32 × 0.46 | Doorway shelf and top grip | Remove on unpack | Get equipment inside aperture | 2–4k | 1K | Kit |
| 1 | Rolled tent | `tent_roll.glb` | Ground at pitch 7 | 1.30 × 0.36 × 0.36 | Strap centres and base | Swap to sheet | Lay groundsheet | 2–4k | 1K | Kit |
| 1 | Part-built tent | `tent_sheet.glb` | Pitch 7 footprint | 1.94 × 0.08 × 2.48 | Four corners at shared origin | Sheet, then poles | Fit poles at opening | 1–3k | 2K | Kit |
| 1 | Completed ridge tent | `ridge_canvas.glb` | Pitch 7 sleeping area | 1.94 × 1.58 × 2.57 | Ridge and open front | Rolled flap | Entrance, bed and camera | 8–14k | 2K | Kit |
| 1 | Tent poles | `ridge_poles.glb` | Both ends of sheet | 1.9 × 1.58 × 2.5 | Feet and ridge joint | Appear as set | Raise tent | 800–1600 | 1K | Detail |
| 2 | Pegs | `tent_pegs.glb` | Four guy anchors | 0.04 × 0.14 × 0.04 | Ground tip, eye | Appear together | Rope step shared | 120–300 each | 512 | Detail |
| 2 | Guy ropes | `tent_guys.glb` | Pitch 7 ridge to pegs | 2.78 × 1.58 × 2.78 | Ridge ends and peg eyes | Appear together | No collision | 400–900 | 512 | Detail |
| 1 | Sleeping bag and pillow | `bed_roll.glb` | Inside tent | 0.89 × 0.27 × 2.02 | Ground centre and pillow | Place last | Put bag inside | 3–6k | 2K | Kit |
| 1 | Camping lantern | `tent_lamp.glb` | Right of bed | 0.20 × 0.31 × 0.20 | Base, glass and glow | Light off at bedtime | Night timeline | 2–4k | 1K | Detail |
| 1 | Bedside clock | `bed_clock.glb` | Left of bed, facing entrance | 0.36 × 0.23 × 0.15 | Face and digit plane | Time display | Check alarm and close camera | 2–4k | 1K | Detail |
| 1 | Folding table | `camp_table.glb` | Beside Dave’s chair | 0.86 × 0.67 × 0.62 | Ground, hinges, cup and lamp | Packed and open | Unfold table | 3–5k | 2K | Kit |
| 2 | Packed chair | `folded_sling.glb` | Chair location before placement | 0.68 × 0.22 × 1.12 | Same ground origin as V2 | Swap to existing V2 | Unfold chair | 2–4k | 1K | Kit |
| 1 | Touring caravan | `tourer.glb` | Neighbouring pitches 5 and 6 | 4.28 × 2.51 × 2.18 | Wheels, sill and awning seam | Fixed | Body collision | 12–22k | 2K | Kit |
| 1 | Unfinished awning | `awning.glb` | Tourer front | 4.2 × 2.31 × 1.93 | Roof seam and leaning pole | Bolt seats once | Loose bolt and abandoned awning | 4–8k | 2K | Kit |
| 2 | Awning tools | `awning_fixings.glb` | Near Barry’s leaning pole | 0.14 × 0.14 × 0.10 bolt | Hex centre and tool clearance | Turn, retain repaired state | Spanner contact | 500–1200 | 512 | Detail |
| 1 | Crossword and pencil | `jean_crossword.glb` | Small table by Jean | 0.44 × 0.03 × 0.39 | Top face and pencil rest | Fixed | Read crossword | 300–800 | 1K | Print |
| 2 | Neighbour chairs | `neighbour_seat.glb` | Under awning and at reception | 0.58 × 1.08 × 0.55 | Seat and ground | Fixed | Clear talk targets | 2–4k | 1K | Kit |
| 2 | Neighbour props | `tea_setting.glb` | Side table, mug, plate and cooler | 0.77 × 0.72 × 0.43 table | Top and mug socket | Fixed | Clear crossword | 3–6k | 1K | Kit |
| 2 | Washing line | `camp_washing.glb` | East side of neighbour pitch | 3.06 × 1.87 × 0.08 | Posts and cloth pins | Optional fabric sway | Look at washing | 2–4k | 1K | Kit |
| 2 | Evening lanterns | `camp_lights.glb` | Counter, cooler and table | 0.18 × 0.28 × 0.18 | Base and glass | Switch with sunset | No selection | 1–2k | 1K | Detail |
| 2 | Reception clock | `office_clock.glb` | Left of window | 0.46 × 0.20 × 0.04 | Digit plane | Working then stopped | Check clock | 400–900 | 512 | Detail |
| 1 | Permanent notice | `camp_information.glb` | Above reception tap on both days | 0.71 × 0.41 × 0.04 | Post and text inset | Fixed | Read notice | 200–500 | 1K | Print |

Keep the hatch sightline open and keys attached to their ring. Give the register enough space to read from Dave’s side. Keep the pitch number visible behind the equipment, the entrance clear for the tent camera and thin ropes free of collision. Retain the actual open V2 chair, van, door travel and journal access. Keep the bolt accessible as a small optional repair. Leave the awning unfinished. The same mug, chairs and papers must read in both states even after removing the people. Avoid baked light or people in textures. Check the two clocks at 03:17. See also [existing morning props](CHAPTER_ONE_FIRST_MORNING.md#temporary-art-handoff).
