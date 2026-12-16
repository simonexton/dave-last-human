class_name PumpWater
extends Node3D

const SEGMENTS: int = 32
const FALL_TIME: float = 0.065
const FIRST_DROPS: Array[float] = [0.055, 0.108, 0.15]
const LAST_DROPS: Array[float] = [0.866, 0.926]

@export_range(0.35, 0.52, 0.01, "suffix:m") var full_height: float = 0.49
@export_range(0.025, 0.07, 0.001, "suffix:m") var radius: float = 0.048

@onready var basin: Node3D = get_node_or_null(^"AnimalBasin") as Node3D
@onready var basin_surface: MeshInstance3D = get_node_or_null(^"AnimalBasin/Surface") as MeshInstance3D
@onready var lip: MeshInstance3D = $"../Lip"
@onready var surface: MeshInstance3D = $Trough/Surface
@onready var splash: CPUParticles3D = $Splash
@onready var stream: MultiMeshInstance3D = $Stream
@onready var flow_sound: AudioStreamPlayer3D = $"../Audio/Flow"
@onready var splash_sound: AudioStreamPlayer3D = $"../Audio/Splash"
@onready var sputter: AudioStreamPlayer3D = $"../Audio/Sputter"
@onready var drip: AudioStreamPlayer3D = $"../Audio/Drip"
@onready var floor_height: float = surface.position.y
@onready var flow_db: float = flow_sound.volume_db

var _previous: float = 0.0


func _ready() -> void:
	stream.position = lip.position + Vector3.DOWN * (lip.mesh as CylinderMesh).height * 0.5
	var beads: MultiMesh = MultiMesh.new()
	beads.transform_format = MultiMesh.TRANSFORM_3D
	beads.mesh = splash.mesh
	beads.instance_count = SEGMENTS
	beads.visible_instance_count = 0
	stream.multimesh = beads


func set_fill(fraction: float) -> void:
	# The short outlet only receives water near the end of priming.
	if basin_surface:
		var level: float = smoothstep(0.94, 1.0, fraction)
		basin_surface.visible = level > 0.0
		basin_surface.position.y = lerpf(0.235, 0.278, level)
	surface.visible = fraction > 0.0
	surface.position.y = lerpf(floor_height, full_height, clampf(fraction, 0.0, 1.0))
	splash.position = Vector3(stream.position.x, surface.position.y, stream.position.z)


func update_flow(t: float, first: bool) -> void:
	if first:
		set_fill(0.09 * smoothstep(0.12, 0.42, t) + 0.91 * smoothstep(0.37, 0.9, t))
		if _previous < 0.19 and t >= 0.19:
			sputter.play()

	if basin:
		var overflowing: bool = basin_surface.visible and t >= 0.19 and t < 0.97
		$AnimalBasin/Flow.visible = overflowing
		$AnimalBasin/Spill.visible = overflowing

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
		var length: float = minf(0.125, depth * height + 0.012)
		var size: Vector3 = Vector3(width, length, width)
		var offset: Vector3 = Vector3(0.006 * depth * sin(emitted * 95.0), -depth * height, 0)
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
		var age: float = (t - start) / FALL_TIME
		if age >= 0.0 and age < 1.0:
			var size: Vector3 = Vector3(0.017, 0.027, 0.017)
			var offset: Vector3 = Vector3.DOWN * height * age * age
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
