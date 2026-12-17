class_name PumpWater
extends Node3D

const SEGMENTS: int = 32
const FALL_TIME: float = 0.065
const FIRST_DROPS: Array[float] = [0.055, 0.108, 0.15]
const LAST_DROPS: Array[float] = [0.866, 0.926]

@export_range(0.025, 0.07, 0.001, "suffix:m") var radius: float = 0.033

@onready var basin_surface: MeshInstance3D = $DrinkingSurface
@onready var overflow: MultiMeshInstance3D = $Overflow
@onready var side_splash: CPUParticles3D = $OverflowSplash
@onready var main_level: Vector3 = to_local($"../Model/MainWaterSurface".global_position)
@onready var drink_level: Vector3 = to_local($"../Model/NigelWaterSurface".global_position)
@onready var inlet: Vector3 = to_local($"../Model/OverflowInlet".global_position)
@onready var lip: Vector3 = to_local($"../Model/OverflowOutlet".global_position)
@onready var outlet: Node3D = $"../Model/Casting/SpoutOutlet"
@onready var surface: MeshInstance3D = $Surface
@onready var splash: CPUParticles3D = $Splash
@onready var stream: MultiMeshInstance3D = $Stream
@onready var flow_sound: AudioStreamPlayer3D = $"../Audio/Flow"
@onready var splash_sound: AudioStreamPlayer3D = $"../Audio/Splash"
@onready var sputter: AudioStreamPlayer3D = $"../Audio/Sputter"
@onready var drip: AudioStreamPlayer3D = $"../Audio/Drip"
@onready var flow_db: float = flow_sound.volume_db

var _previous: float = 0.0


func _ready() -> void:
	stream.position = to_local(outlet.global_position)
	stream.multimesh = _beads()
	overflow.multimesh = _beads()


func _beads() -> MultiMesh:
	var beads: MultiMesh = MultiMesh.new()
	beads.transform_format = MultiMesh.TRANSFORM_3D
	beads.mesh = splash.mesh
	beads.instance_count = SEGMENTS
	beads.visible_instance_count = 0
	return beads


func set_fill(fraction: float) -> void:
	_fill_main(fraction)
	_fill_side(fraction)


func _fill_main(fraction: float) -> void:
	surface.visible = fraction > 0.0
	surface.position = main_level
	surface.position.y = lerpf(0.14, main_level.y, fraction)
	splash.position = Vector3(stream.position.x, surface.position.y,
			stream.position.z + _forward_distance(stream.position.y - surface.position.y))


func _fill_side(fraction: float) -> void:
	basin_surface.visible = fraction > 0.0
	# Offset the sheet slightly away from the carved drinking recess.
	basin_surface.position = drink_level + Vector3.BACK * 0.004
	basin_surface.position.y = lerpf(0.253, drink_level.y, fraction)
	side_splash.position = Vector3(lip.x, basin_surface.position.y, lip.z)


func _overflow(t: float, first: bool) -> void:
	# Delay each segment until the front reaches it, then drain in the same order.
	var start: float = 0.64 if first else 0.13
	var count: int = 0
	for i: int in range(SEGMENTS):
		var u: float = (i + 0.5) / SEGMENTS
		var phase: float = t - 0.09 * u
		var pressure: float = smoothstep(start, start + 0.03, phase) * (1.0 - smoothstep(0.86, 0.9, phase))
		if pressure < 0.01:
			continue
		var point: Vector3
		var size: Vector3
		if u < 0.75:
			point = inlet.lerp(lip, u / 0.75)
			point.y += 0.003 * pressure
			size = Vector3(0.017, 0.007, 0.017 + 0.002 * sin(phase * 115.0))
		else:
			point = lip.lerp(side_splash.position, (u - 0.75) * 4.0)
			size = Vector3(0.011, 0.018, 0.013)
		size.z *= pressure
		overflow.multimesh.set_instance_transform(count, Transform3D(Basis.from_scale(size), point))
		count += 1
	overflow.multimesh.visible_instance_count = count
	side_splash.emitting = t > start + 0.09 and t < 0.98


# Horizontal velocity persists as the jet falls. Keep the splash inside the main trough.
func _forward_distance(drop: float) -> float:
	return 0.23 * (sqrt(drop + 0.016) - sqrt(0.016))


func update_flow(t: float, first: bool) -> void:
	if first:
		_fill_main(0.08 * smoothstep(0.12, 0.4, t) + 0.92 * smoothstep(0.36, 0.64, t))
		_fill_side(smoothstep(0.73, 0.94, t))
		if _previous < 0.19 and t >= 0.19:
			sputter.play()

	_overflow(t, first)

	# Sample earlier emissions further down the jet so gaps travel down from the lip.
	var height: float = stream.position.y - splash.position.y
	var count: int = 0
	for i: int in range(SEGMENTS):
		var depth: float = (i + 0.5) / SEGMENTS
		var emitted: float = t - FALL_TIME * sqrt(depth)
		var strength: float = _pressure(emitted, first)
		if strength <= 0.01:
			continue
		var width: float = radius * strength * (1.0 - 0.22 * depth)
		var length: float = minf(0.034, depth * height + 0.012)
		var size: Vector3 = Vector3(width, length, width)
		var offset: Vector3 = Vector3(0.006 * depth * sin(emitted * 95.0), -depth * height, _forward_distance(depth * height))
		stream.multimesh.set_instance_transform(count, Transform3D(Basis.from_scale(size), offset))
		count += 1
	if first:
		count = _add_drops(t, FIRST_DROPS, height, count)
	count = _add_drops(t, LAST_DROPS, height, count)
	stream.multimesh.visible_instance_count = count

	var impact: float = _pressure(t - FALL_TIME, first)
	var flowing: bool = impact > 0.32
	if flowing and not splash.emitting:
		splash_sound.play()
	splash.emitting = flowing
	var volume: float = _pressure(t, first)
	if volume > 0.01:
		flow_sound.volume_db = flow_db + linear_to_db(volume)
		if not flow_sound.playing:
			flow_sound.play()
	else:
		flow_sound.stop()
	_previous = 0.0 if t >= 1.0 else t


func _add_drops(t: float, drops: Array[float], height: float, count: int) -> int:
	for start: float in drops:
		if count >= SEGMENTS:
			break
		var age: float = (t - start) / FALL_TIME
		if age >= 0.0 and age < 1.0:
			var size: Vector3 = Vector3(0.017, 0.027, 0.017)
			var offset: Vector3 = Vector3.DOWN * height * age * age
			offset.z = _forward_distance(-offset.y)
			stream.multimesh.set_instance_transform(count, Transform3D(Basis.from_scale(size), offset))
			count += 1
		if _previous < start + FALL_TIME and t >= start + FALL_TIME:
			drip.play()
	return count


func _pressure(t: float, first: bool) -> float:
	if (t < 0.19 and first) or t > 0.85:
		return 0.0
	if first and t < 0.37:
		return 0.64 * maxf(0.0, sin((t - 0.19) * 87.0) + 0.35 * sin(t * 153.0))
	var start: float = 0.36 if first else 0.055
	var pressure: float = smoothstep(start, start + 0.055, t) * (1.0 - smoothstep(0.71, 0.85, t))
	return pressure * (0.96 + 0.04 * sin(t * 101.0))
