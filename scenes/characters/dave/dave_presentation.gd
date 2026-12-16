@abstract
class_name DavePresentation
extends Node3D

@export_range(1.0, 20.0, 0.1) var turn_speed: float = 15.0
@export_range(5.0, 45.0, 1.0) var turn_response: float = 25.0

var vertical_speed: float
var landing_speed: float
var grip: Marker3D
var _fade: float = 0.0


func update_visibility(camera_distance: float) -> void:
	visible = camera_distance > 0.62
	var amount: float = 1.0 - smoothstep(0.62, 1.4, camera_distance)
	if amount != _fade:
		_fade = amount
		_apply_fade(amount)


func animate(delta: float, velocity: Vector3, grounded: bool, walking_speed: float, sprint_speed: float,
		rise: float, impact: float) -> void:
	vertical_speed = rise
	landing_speed = impact
	var speed: float = Vector2(velocity.x, velocity.z).length()
	if speed > 0.08:
		var yaw: float = atan2(-velocity.x, -velocity.z)
		var error: float = angle_difference(global_rotation.y, yaw)
		var step: float = error * (1.0 - exp(-turn_response * delta))
		global_rotation.y += clampf(step, -turn_speed * delta, turn_speed * delta)
	_pose(delta, speed, grounded, walking_speed, sprint_speed)


func update_secondary_idle(_delta: float, _allowed: bool) -> void:
	pass


func complain() -> bool:
	return false


func celebrate_repair() -> void:
	grip.show()


func cancel_celebration() -> void:
	grip.show()


func set_grip_pose(_tool: ToolDefinition) -> void:
	pass


func gesture(_seconds: float) -> void:
	pass


@abstract func _apply_fade(amount: float) -> void
@abstract func _pose(delta: float, speed: float, grounded: bool, walking_speed: float, sprint_speed: float) -> void
