@abstract
class_name DavePresentation
extends Node3D

@export_range(1.0, 20.0, 0.1) var turn_speed: float = 10.0

var grip: Marker3D
var _fade: float = 0.0


func update_visibility(camera_distance: float) -> void:
	visible = camera_distance > 0.62
	var amount: float = 1.0 - smoothstep(0.62, 1.4, camera_distance)
	if amount != _fade:
		_fade = amount
		_apply_fade(amount)


func animate(delta: float, velocity: Vector3, grounded: bool, walking_speed: float, sprint_speed: float) -> void:
	var speed: float = Vector2(velocity.x, velocity.z).length()
	if speed > 0.08:
		global_rotation.y = rotate_toward(global_rotation.y, atan2(-velocity.x, -velocity.z), turn_speed * delta)
	_pose(delta, speed, grounded, walking_speed, sprint_speed)


func gesture(_seconds: float) -> void:
	pass


@abstract func _apply_fade(amount: float) -> void
@abstract func _pose(delta: float, speed: float, grounded: bool, walking_speed: float, sprint_speed: float) -> void
