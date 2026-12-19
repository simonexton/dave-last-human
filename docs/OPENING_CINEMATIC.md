# The Night Before

The Stage 3.4 arrival film hands over at occupied reception. The disappearance now follows playable camp setup and sleep. Earlier transition notes describe the previous cut. [Playable prologue](PLAYABLE_PROLOGUE.md)

**Stage 3.1a · First real-time prototype · Positively reviewed by Simon**

Stage 3.2a preserves the original cinematic van. The [marigold gameplay candidate](CAMPERVAN.md) appears at handover. The storyboard and recording show the earlier Stage 3.1 gameplay placeholder.

[Storyboard](../../Art/Environment/Muddlecombe/Review/Stage_3.1a/Storyboard.png) · [15 individual frames](../../Art/Environment/Muddlecombe/Review/Stage_3.1a/Frames/) · [Godot recording with sound](../../Art/Environment/Muddlecombe/Review/Stage_3.1a/The_Night_Before.avi)

Dave arrives after reception closes. The notice makes tomorrow’s registration feel like an ordinary holiday arrangement. Hold on his small inconveniences before the valley changes. At 3:17 the clock stops. The first morning brings an empty kettle and an unusually quiet campsite. Leave the cause for the player to discover. Nigel’s introduction remains at the pump.

## Viewing

**F5 → New Game** starts the 81.8-second film. Escape or controller Start pauses and resumes. Hold Space or the controller’s bottom face button (A) for one second to skip, including while paused. Release early to cancel. After handover use Escape → Return to Main Menu → confirm → New Game to replay. This starts a fresh session.

**Dev Village** launches the former Play destination. **F6** on `res://scenes/world/muddlecombe/muddlecombe.tscn` goes straight to the campsite. Run `res://scenes/cinematics/night_before/opening.tscn` directly to review the film.

## Edit list

Seconds exclude loading and menu fades. All lines are editable drafts. The four lines use the game’s Speech style and selected subtitle size. They remain readable without voice acting even when optional idle captions are off, following the Project Bible.

| Seconds | Shot markers in order | Direction and draft lines |
|---|---|---|
| 0–14 | Somerset, Roadside, Following | Wind under black, the bend, welcome board and a short moving follow. |
| 14–25 | Driver, Wireless, Optimist, Right | Dashboard insert and tap. Dave says “There you go.” at 20.4 s. The radio cuts out. “Right.” at 23.46 s. |
| 25–40.6 | Arrival, Approach, Closed, BackToVan | Brake by reception, walk to the window, hold the notice for 5.8 s. “That’ll do me.” at 36.34 s. Return towards the van. |
| 40.6–52.4 | Deckchair, Tea, Dusk | The chair collapses. Cut to Dave successfully seated, mug beside him. Hold on the pitch in sunset. |
| 52.4–68.8 | Asleep, Hilltop, Clock, Ripple | Curtains draw, a quiet snore, the hilltop silhouette, 3:16 changes to 3:17 at 62.38 s. A soft moving light crosses the campsite. Fade out. |
| 68.8–81.8 | Kettle, Chapter, Outside | Morning shelf, chapter title, a door sound and Dave outside. “Bit quiet this morning.” at 78.32 s. Fade to live play. |

## Production notes

- In `scenes/cinematics/night_before/opening.tscn`, edit each marker under **Shots**. Its position, aim and drift use the selected reference space. Lens is vertical field of view in degrees. Track Van blends the target towards the moving vehicle. Durations, dialogue windows, fades and sound triggers are shot-local seconds. Preserve marker names when revising timing because staging uses them for blocking.
- `director.gd` handles the edit, overlay, pause and exit. `staging.gd` owns the camera and actors. `exterior.tscn` instances the existing Green, campsite and country lane with the same sky, lighting script and profiles. It leaves gameplay controllers out of the film. The lane doubles as the arrival road, with a verge opened and a birch moved only for these cameras. The van follows the terrain and curve with tyre rotation, steering and slight body travel. Reduced Motion removes decorative camera drift, body bounce and ornament motion, softens the ripple and uses the existing shorter fades.
- `props.gd` builds temporary signs, nearby tents, lights, curtains, clock, dome, dashboard and shelf. The cab and counter are isolated camera sets. Dave V2 uses existing walk, idle and sitting clips. The radio tap and door are implied by cuts and sound. Driving uses seated framing without steering-wheel hand contact. The chair compresses for the gag. Dave’s mug rests beside him. No mug handling, sleeping performance, complete interior, tea interaction or new permanent scenery was added.
- Replace the placeholder van, road dressing, chair hinge, curtains, dashboard, kettle, clock and dome after review. Future acting needs steering contact, a radio tap, eye lines, folding and sitting, mug grip and getting out of the van. Keep the original V2 rig and production masters intact.
- The existing menu countryside player supplies wind and birds via Ambience. `foley.gd` synthesises quiet temporary motor, crackle, tap, door, chair, tick, snore and hum cues on SFX. Music and recorded dialogue are absent. Dedicated gravel tyres, suspension rattles, footsteps and curtain fabric remain open audio cues.
- Both skip and completion use SceneFade to unload the film and launch the actual Stage 3.1 scene. Only gameplay creates the player, interaction ray, HUD, inventory and Nigel encounter. The world starts at OutsideDoor in Morning without saving a preference. The cinematic pitch dressing clears at the cut. Returning to the menu discards the session.

## Verification

Windows, Godot 4.8 Forward+ D3D12. The 24 fps engine recording includes the transition and first playable frames, totalling 2,022 frames (84.25 s). The AVI contains 1152 × 648 MJPEG frames and audio. The storyboard uses captures from this uninterrupted run. Loading time varies on a live launch.

- Checked all 21 shots and four caption starts, 16:9 and ultrawide framing including a 5120 × 2160 menu and launch. Four rendered menu runs covered Low through Ultra, both Reduced Motion values, pause/resume, early, middle, clock and title skips, then return and replay. Audio preview changed Ambience and SFX independently. The saved settings file hash stayed unchanged.
- Each handover produced one Dave, one van, the player camera, captured mouse, visible HUD, four tools, grounded spawn facing reception and Morning. Movement, both perspectives and pause/settings worked. Simulated controller events tested cancelling a partial hold, Start and skipping while paused. A physical pad was not tested.
- Full fixed-step playback continued through both walks, component-driven repair, pump operation, water, Nigel’s drink and encounter completion, and sitting and standing. Direct F6-equivalent launch and the existing development-village menu regression passed. No runtime errors. An accelerated headless exit reported audio references. Repeating with real time for the audio thread to drain finished cleanly, as did rendered playback and replay.
- Simon’s remaining check is the feel of the film, especially whether the sign reads naturally, the pauses land and the mystery stays gentle.

## Rollback

In `scenes/ui/components/menu.gd`, restore the single primary PLAY button bound to `_play`, restore the button gap to 14 and remove `_new_game`. The film folder can remain unused. The default project entry, original development scene, Muddlecombe gameplay scene and preferences need no changes.

## Studio handoff

**Chapter One / The Night Before / 3.1a / Positive prototype review.** New Game now plays the opening and enters the campsite. Review material is under Art → Environment → Muddlecombe → Review → Stage_3.1a. Dialogue, timing, shot design, props and audio are proposals. Preserve existing late-arrival continuity, pending world and asset reviews, and the pump encounter. No Studio approvals or records were changed.
