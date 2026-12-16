# dave-last-human

## Milestone 1, Phase 1.5b

Open `project.godot` in **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`) and press **F5**. The main scene is `scenes/main/main.tscn`. No plugins are required.

Start beside the campervan. Follow the lane towards the cottages and turn onto the village green to reach the pump. Inspect the pump with **E**, equip the feather duster with **2** and hold left click to clean it. Equip the spanner with **1**, aim at the exposed brass bolt and click three times, allowing each turn to finish.

| Control | Action |
| --- | --- |
| WASD | Walk |
| Mouse | Look |
| Shift (hold) | Sprint |
| Space | Jump |
| E | Inspect the object under the crosshair or operate the repaired pump with any tool equipped or empty hands |
| Escape | Release the pointer while the world keeps running |
| 1 / 2 / 3 / 4 | Toggle adjustable spanner, feather duster, duct tape or digestive biscuit |
| Mouse wheel up / down | Previous / next tool |
| Q | Unequip |
| Left click | Use the held tool, or recapture a released pointer without using it |

### Operating the pump

After tightening the bolt, press **E** to pump three times. You can walk away while the trough fills. It stays full for the session. Later uses skip priming.

The pump's Interactable exposes stroke angle, duration and Dave's observation. Its `first_operated(pump_id)` signal fires once after the first sequence. Water controls stream radius and fill height. Assign a stream to any of the six 3D players under Audio to override its generated sound.

### First wildlife encounter

After Dave finishes his first running-water observation, listen for a quack. Look towards the right end of the trough. If you leave, the exchange waits until you return within five metres and can see the duck. After the exchange, aim at the duck and press **E** to inspect him.

Edit the timing and route markers under DuckEncounter in Main. Keep the last approach aligned with the trough's short side. The duck's Audio players expose individual volumes and optional replacement streams.

### Editing repairs

Open `data/repairs/village_pump.tres` in the Inspector. Expand Steps to set cleaning Duration (seconds), tightening Action Count, tool references and feedback. The first inspection unlocks the steps. Each Repairable stores its own progress for the current session and emits completed once with the repair ID.

For another landmark, add a Repairable node, assign a RepairDefinition with a unique ID and link it from the existing Interactable's Repair field. For a specific target, place an Area3D on layer 3 under the object's body, add it to the repair_part group and use its node name as the step Target. Connect progress_changed to the landmark's visual effects. Hold actions pause when the target is lost. Click actions validate the target again at animation contact.

### Editing held tools

Dave starts empty-handed. Tool use plays an animation and emits `tool_used(tool_id, target)`. Repairable objects can respond to the equipped tool. The target is the inspection ray's first Interactable or null. The controller emits `tool_changed(tool)` on selection and sends null for empty hands.

Open a resource in `data/tools/` and edit **Position Offset** (X right, Y up, negative Z forward), **Rotation Offset** (degrees) and **Scale** in the Inspector. These values are local to the miniature camera rig. Save and equip the tool again to check the fit. **Motion** selects the gesture and **Use Duration** sets its length in seconds.

To replace a placeholder, assign a collision-free Node3D scene or imported GLB to **Held Model**. To add a slot, create a ToolDefinition with a unique ID, append it to **Player → ToolController → Tools**, and bind the corresponding `tool_slot_5` or later action in Input Map. Wheel cycling follows array order.

Set **Sway Enabled** or **Sway Amount** on **Player → CameraPivot → Camera3D → ToolPresentation**. These affect the held model only.

### Editing the prototype

Select the Player root in `scenes/player/player.tscn` to change the defaults in the Inspector, or select the Player instance in Main for local overrides. Movement includes speeds in metres per second, acceleration, deceleration, air control and jump height. View includes mouse sensitivity in degrees per pixel, vertical FOV and eye height. Restart the scene to apply changes. Edit bindings under **Project Settings → Input Map**.

Edit the layout in `scenes/world/village/village.tscn` and lighting in Main. One unit equals one metre. The lane and green share the field collider. Static scenery uses layer 1 (World) and mask 2 (Player). The player uses layer 2 and mask 1. Layers 3 (Interactables) and 4 (Dynamic Props) are reserved.

### Adding an inspection

1. Open an object scene, for example `scenes/world/village/crate.tscn`. Select the collision body that owns its shape.
2. Add a child using **Add Child Node → Interactable**. Keep the child name `Interactable`. Its script is `scripts/components/interactable.gd`.
3. Set **Display Name**, **Verb**, **Enabled** and **Repeat Cooldown** in seconds. Expand **Observations**, set the array size and enter one line per element.
4. Give a one-off object a unique **Interaction ID** such as `village_pump`. Leave it blank for repeated props. Each instance then uses its body path, which changes when moved in the scene tree or renamed.
5. Save and press **F5**. Aim at the collision shape within 2.5 metres and press **E**. Editing a shared scene updates every instance.

Adjust **Interaction Distance** on Player → CameraPivot → Camera3D → InteractionRay. The ray checks layers 1, 3 and 4, including areas. Only its first hit is eligible. The prompt disappears during cooldown. The component emits `interacted(object_id)` on each accepted use.
