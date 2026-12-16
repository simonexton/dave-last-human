# dave-last-human

## Milestone 1, Phase 1.1

Open `project.godot` in **Godot 4.8 stable** (`4.8.stable.official.6b1d9928d`) and press **F5**. The main scene is `scenes/main/main.tscn`. No plugins are required.

Start beside the campervan. Follow the lane towards the cottages and turn onto the village green to reach the pump. The buildings, van and pump are static placeholders.

| Control | Action |
| --- | --- |
| WASD | Walk |
| Mouse | Look |
| Shift (hold) | Sprint |
| Space | Jump |
| Escape | Release the pointer while the world keeps running |
| Left click | Capture the pointer again |

### Editing the prototype

Select the Player root in `scenes/player/player.tscn` to change the defaults in the Inspector, or select the Player instance in Main for local overrides. Movement includes speeds in metres per second, acceleration, deceleration, air control and jump height. View includes mouse sensitivity in degrees per pixel, vertical FOV and eye height. Restart the scene to apply changes. Edit bindings under **Project Settings → Input Map**.

Edit the layout in `scenes/world/village/village.tscn` and lighting in Main. One unit equals one metre. The lane and green share the field collider. Static scenery uses layer 1 (World) and mask 2 (Player). The player uses layer 2 and mask 1. Layers 3 (Interactables) and 4 (Dynamic Props) are reserved.
