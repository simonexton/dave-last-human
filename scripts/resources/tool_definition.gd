class_name ToolDefinition
extends Resource

enum Motion { TWIST, SWEEP, APPLY, RAISE }

@export var id: StringName
@export var display_name: String
@export var inventory_icon: Texture2D
@export_multiline var description: String
@export var held_model: PackedScene
@export var position_offset: Vector3 = Vector3(0.35, -0.24, -0.5)
## Local Euler angles in degrees.
@export var rotation_offset: Vector3
@export var scale: Vector3 = Vector3.ONE
## Optional contact point in model metres for focused tool gestures.
@export var working_point: Vector3
@export var motion: Motion = Motion.APPLY
@export_range(0.1, 3.0, 0.01, "suffix:s") var use_duration: float = 0.6

@export_group("Third Person")
@export var hand_position: Vector3
@export var hand_rotation_degrees: Vector3 = Vector3(-65, 0, 0)
@export var hand_scale: Vector3 = Vector3.ONE
## Additive wrist adjustment in hand-local space while holding this item.
@export var wrist_offset: Quaternion = Quaternion.IDENTITY
## Local rotations keyed by right-hand finger suffix, e.g. Index1.
@export var finger_pose: Dictionary[StringName, Quaternion] = {}
