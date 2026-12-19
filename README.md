# dave-last-human

## Milestone 1, Phase 1.5g — Main menu, pause and settings

Open `project.godot` in **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`). **F5 → New Game** plays [The Night Before](docs/OPENING_CINEMATIC.md) and starts a fresh morning in Muddlecombe. Escape pauses the film. Hold Space for one second to skip. **Continue** resumes the newest valid save. **Load Game** offers three manual slots and three rotating autosaves. In the editor, **Shift+F7** opens the [test menu](docs/DEVELOPER_TOOLS.md), including Dev Village from the title screen. No plugins are required.

Press **F6** on `scenes/world/muddlecombe/muddlecombe.tscn` for direct campsite gameplay or `scenes/main/main.tscn` for the development village.

Settings are available from both menus. Apply saves preferences to `user://settings.cfg`. Use **Escape → Save Game** before leaving. At the campsite, open the sliding door and left-click the little brown journal on the right. **Write in journal** opens the same [manual saves](docs/SAVE_SYSTEM.md).

**Settings → Display → Graphics Quality** changes shadows only. Select Low, Medium, High or Ultra in the main menu or while paused. Changes preview immediately. Apply saves the choice and Cancel restores the saved one. Medium is the provisional default, including after Restore Defaults. Choose Ultra for the original approved shadows. Time of Day is independent.

Under Display, cycle **Time of Day** through Morning, Afternoon, Sunset and Night. Apply saves the selection across launches. Cancel restores the saved lighting. Restore Defaults selects Morning. Reduced motion skips the lighting fade. Old Night Mode preferences carry over to Night or Morning.

Start beside the campervan. Follow the lane towards the cottages and turn onto the village green to reach the pump. Left-click once to inspect the pump and enter first-person repair. Release the button before working. Equip the feather duster with **2** and hold left click to sweep away grime and cobwebs. Release or switch tools to pause, then resume with the duster. Equip the spanner with **1**, aim at the exposed brass bolt and click three times, allowing each turn to finish. Completing a repair returns you to your exploration view.

| Control | Action |
| --- | --- |
| WASD | Walk |
| Mouse | Look |
| + or = / − | Move the third-person camera closer / farther. Hold to repeat. Numpad + and − also work. |
| Shift (hold) | Sprint |
| Space | Jump |
| V | Development toggle for testing either exploration view while idle |
| E | Alternative exploration interaction |
| Escape | Leave repair mode with progress intact, pause exploration, resume or go back |
| 1 / 2 / 3 / 4 | Toggle adjustable spanner, feather duster, duct tape or digestive biscuit |
| Mouse wheel up / down | Previous / next tool |
| Q | Unequip |
| Left click | Inspect, enter or resume repairs, operate, use a tool or recapture the pointer |
| Right click | Exit repair with progress intact |
| H | Toggle controls |
| F3 / F4 | Debug gameplay only. Show or hide performance statistics / switch compact and detailed views. On Mac use Fn if required. |

The open hand highlights when Dave has put his tool away. Press **Q** or press the equipped tool’s number again. The mouse illustration beside the hand is a reminder that scrolling cycles through the four tools. **Show control hints** toggles that reminder. **H** always opens the controls reference.

### Village Green performance baseline

F5 → Play with Morning, third person, 3.5 m arm, 65° FOV and VSync on. Use a standalone 1920 × 1080 game window at 1× 3D scale. Confirm the pixel dimensions with F3 then F4, especially on Retina displays. Record the build, GPU, OS, backend, refresh rate, display mode and power mode. Keep tools put away, H closed and the pump untouched. Warm up for 30 seconds.

Repeat each sample three times. Hold stationary views for ten seconds. For walks, begin at the same landmark each time, hold W without sprinting and stop at the stated end point. Record typical FPS, average and highest frame intervals, draws, primitives, objects and memory. Note visible hitches and their locations. Aim for stable 60 FPS (16.67 ms per frame). Repeat at native resolution separately if investigating display scaling.

1. Stand three metres south of the pump, slightly west, looking across the Green at the pump.
2. Start seven metres south and walk towards the pump until within reach.
3. Walk clockwise from the west side of the east meadow Hero towards its north side, about 5.6 m from the trunk. Repeat around the campsite Thin as an extra comparison.
4. Stand about five metres south of the approach Hero. Look up into the dense crown.
5. Return to the stationary pump position and turn 180° towards the countryside.
6. Start a fresh session and walk the first five metres from the campervan towards the Green, then continue normal exploration.

The overlay starts hidden. It samples elapsed wall time every visible frame and refreshes twice a second. Average and recent maximum cover the last completed interval. FPS uses Godot's own sampling period. Render counts include repeated passes and the overlay itself. Memory shows engine allocations in MiB. Unavailable readings show N/A. See the [measured baseline](PROGRESS.md#village-green-benchmark) for exact starting poses and sampling differences.

### Camera and repair settings

Explore and inspect in third person. A marker and prompt appear beside a reachable target. Tactile repairs use first person. Look away to pause cleaning, or walk more than 3 metres from the selected surface to leave repair mode. Dave keeps his tool and confirmed progress. The exit distance combines InteractionRay's reach and Perspective's exit tolerance.

**Settings → Controls → Camera distance** adjusts the third-person arm from 2.5 to 5.5 m in 0.1 m steps. The default is 3.5 m with a 65° field of view. Pause during third-person exploration to preview the slider. Apply saves, Cancel discards the preview and Restore Defaults selects 3.5 m along with the other defaults. Keyboard adjustments save automatically. The temporary readout shows your preferred distance even when an obstacle pushes the camera closer.

CameraPivot controls pitch, sensitivity, shoulder offset, entry and exit times and obstruction recovery. The camera probes World and Camera Obstacles (layer 5). Dave fades only as the camera approaches his body. His listener stays at eye height. First-person exploration selected with V retains the first-person view after repairs and the central crosshair.

The animated primitive model lives under characters/dave. The earlier standalone GLB remains a visual reference. Each tool resource has third-person hand offsets independent of the first-person presentation.

### Operating the pump

After the final turn, let the camera return to third person. Dave puts away his tool, laughs once and brings the tool back. Orbit with the mouse, or move or jump to interrupt. A repair started in first-person exploration keeps that view and skips the gesture.

After tightening the bolt, left-click the pump to make Dave pump three times. You can walk away while the trough fills. It stays full across Muddlecombe saves. Later uses skip priming.

The pump's Interactable exposes stroke angle, duration and Dave's observation. Its `first_operated(pump_id)` signal fires once after the first sequence. Water controls stream radius. The [production assembly](../Art/Environment/WaterPump/INDEX.md) supplies the lever, bolt, outlet, overflow, fill and drinking markers. The main level reaches 490 mm before the channel feeds the 300 mm pool. Assign a stream to any of the six 3D players under Audio to override its generated sound.

### First wildlife encounter

After Dave finishes his first running-water observation, listen for a quack. Look towards the right end of the trough. Stay within five metres and watch until Nigel starts drinking. You can then walk away while the exchange finishes. After the exchange, aim at the duck and left-click to inspect him.

Nigel turns and tilts his head during the final line. Walk back down the lane for Dave’s one-time reaction. Stop beside him and leave the biscuit selected with **4** for a moment. He can notice it without eating it. Brief changes while cycling tools are ignored. Stop, turn around or sprint around the end of a stone wall. Nigel takes his own time when watched. When out of frame he can catch up at a clear spot outside the camera view. Inspect him or operate the pump again to see him wait. Returning to the menu ends the partnership for that session.

The menu and village use separate instances of the 550 mm Nigel V2. The low stone basin fills from the main trough during operation. Nigel drinks, pauses and flicks his tail. Use F6 on `tests/nigel/nigel_review.tscn` for isolated playback. Press D for the drink, H for hurry and C to change views.

Edit the timing and route markers under DuckEncounter in Main. Keep the last approach aligned with the trough's short side. The duck's Audio players expose individual volumes and optional replacement streams.

For locomotion calibration press **L** in Nigel’s F6 review to try the pump approach or **M** for the menu walk. Use **↑/↓** for target speed and **←/→** for playback rate. Each change restarts the two-metre lane. **R** replays and **C** cycles cameras. The top line shows actual speed, clip and playback. **1–0** return to the original clips. Calibration changes stay in the review scene.

### Editing repairs

Open `data/repairs/village_pump.tres` in the Inspector. Expand Steps to set cleaning Duration (seconds), tightening Action Count, tool references and feedback. The first inspection unlocks the steps. Each Repairable stores its own progress for the current session and emits completed once with the repair ID.

For another landmark, add a Repairable node, assign a RepairDefinition with a unique ID and link it from the existing Interactable's Repair field. For a specific target, place an Area3D on layer 3 under the object's body, add it to the repair_part group and use its node name as the step Target. Connect progress_changed to the landmark's visual effects. Hold actions pause when the target is lost. Click actions validate the target again at animation contact.

### Editing held tools

The [adjustable spanner](../Art/Tools/Spanner/INDEX.md) uses a metric GLB with the origin in the handle. Keep the model at physical size inside its wrapper. Set **Hand Position**, **Hand Rotation Degrees** and **Hand Scale** relative to Dave’s right grip for third person. **Finger Pose** maps suffixes such as `Index1` to local joint quaternions. An empty dictionary keeps the animated fingers. The modifier releases when tools change or Dave puts the tool away.

First-person **Scale** and offsets are independent. For a twisting tool, set **Working Point** in unscaled model metres to pivot around the intended contact point. Zero retains the original twist path.

Dave starts empty-handed. Tool use plays an animation and emits `tool_used(tool_id, target)`. Repairable objects can respond to the equipped tool. The target is the active repair’s Interactable, or null for free tool use. The controller emits `tool_changed(tool)` on selection and sends null for empty hands.

Open a resource in `data/tools/` and edit **Position Offset** (X right, Y up, negative Z forward), **Rotation Offset** (degrees) and **Scale** in the Inspector. These values are local to the miniature camera rig. Save and equip the tool again to check the fit. **Motion** selects the gesture and **Use Duration** sets its length in seconds.

To replace a placeholder, assign a collision-free Node3D scene or imported GLB to **Held Model**. To add a slot, create a ToolDefinition with a unique ID, append it to **Player → ToolController → Tools**, and bind the corresponding `tool_slot_5` or later action in Input Map. Wheel cycling follows array order.

Set **Sway Enabled** or **Sway Amount** on **Player → CameraPivot → Camera3D → ToolPresentation**. These affect the held model only.

### Editing the prototype

Select the Player root in `scenes/player/player.tscn` to change the defaults in the Inspector, or select the Player instance in Main for local overrides. Movement defaults to 2.6 m/s walking and 5.5 m/s sprinting. Acceleration, deceleration and turn acceleration control starts, braking and changes of direction. Speed easing softens the final approach to the desired speed. Air control and jump height remain separate. Tune the Dave V2 wrapper’s turn speed, turn response, ground travel, playback and blends in its Inspector. See [Dave’s animation assessment](../Art/Characters/Dave/INDEX.md) before changing the rig or clips. View includes mouse sensitivity in degrees per pixel, vertical FOV and eye height. Restart the scene to apply changes. Edit bindings under **Project Settings → Input Map**.

Edit the layout in `scenes/world/village/village.tscn` and lighting in Main. One unit equals one metre. The lane and green share the field collider. Static scenery uses layer 1 (World) and mask 2 (Player). The player uses layer 2 and mask 1. Layers 3 (Interactables) and 4 (Dynamic Props) are reserved.

### Adding an inspection

1. Open an object scene, for example `scenes/world/village/crate.tscn`. Select the collision body that owns its shape.
2. Add a child using **Add Child Node → Interactable**. Keep the child name `Interactable`. Its script is `scripts/components/interactable.gd`.
3. Set **Display Name**, **Verb**, **Enabled** and **Repeat Cooldown** in seconds. Expand **Observations**, set the array size and enter one line per element.
4. Give a one-off object a unique **Interaction ID** such as `village_pump`. Leave it blank for repeated props. Each instance then uses its body path, which changes when moved in the scene tree or renamed.
5. Save and press **F5**. Aim at the collision shape within 2.5 metres and left-click. Editing a shared scene updates every instance.

Adjust **Interaction Distance** on Player → CameraPivot → Camera3D → InteractionRay. The ray checks layers 1, 3 and 4, including areas. Only its first hit is eligible. The prompt disappears during cooldown. The component emits `interacted(object_id)` on each accepted use.
