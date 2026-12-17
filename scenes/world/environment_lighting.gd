class_name EnvironmentLighting
extends WorldEnvironment

## Subscribers receive the current blend only during a change.
signal lighting_changed(night_weight: float)

const GROUP: StringName = &"environment_lighting"
const NIGHT: Environment = preload("res://scenes/world/night.tres")

@export var sun: DirectionalLight3D
@export_range(0.0, 5.0, 0.1) var transition_seconds: float = 1.8
@export var moon_colour: Color = Color("adc7ed")
@export var moon_energy: float = 0.34

var night_weight: float = 0.0
var _night: bool
var _transition: Tween
var _day: Environment
var _blend: Environment
var _sun_colour: Color
var _sun_energy: float
var _sun_angle: float


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	# Menu and gameplay each retain their own authored daylight and exposure.
	_day = environment
	_blend = _day.duplicate(true) as Environment
	_sun_colour = sun.light_color
	_sun_energy = sun.light_energy
	_sun_angle = sun.light_angular_distance
	Preferences.night_mode_previewed.connect(set_night_mode)
	_night = bool(Preferences.values["night_mode"])
	_mix(1.0 if _night else 0.0)


func set_night_mode(enabled: bool) -> void:
	if enabled == _night:
		return
	_night = enabled
	if _transition:
		_transition.kill()
	var target: float = 1.0 if enabled else 0.0
	var duration: float = transition_seconds * absf(target - night_weight)
	if duration < 0.01 or Preferences.values["reduced"]:
		_mix(target)
		return
	_transition = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_transition.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_transition.tween_method(_mix, night_weight, target, duration)


func _mix(weight: float) -> void:
	night_weight = weight
	if weight == 0.0:
		environment = _day
		sun.light_color = _sun_colour
		sun.light_energy = _sun_energy
		sun.light_angular_distance = _sun_angle
	else:
		var sky_from: ProceduralSkyMaterial = _day.sky.sky_material as ProceduralSkyMaterial
		var sky_to: ProceduralSkyMaterial = NIGHT.sky.sky_material as ProceduralSkyMaterial
		var sky_now: ProceduralSkyMaterial = _blend.sky.sky_material as ProceduralSkyMaterial
		sky_now.sky_top_color = sky_from.sky_top_color.lerp(sky_to.sky_top_color, weight)
		sky_now.sky_horizon_color = sky_from.sky_horizon_color.lerp(sky_to.sky_horizon_color, weight)
		sky_now.ground_horizon_color = sky_from.ground_horizon_color.lerp(sky_to.ground_horizon_color, weight)
		sky_now.ground_bottom_color = sky_from.ground_bottom_color.lerp(sky_to.ground_bottom_color, weight)
		sky_now.sky_curve = lerpf(sky_from.sky_curve, sky_to.sky_curve, weight)
		_blend.ambient_light_color = _day.ambient_light_color.lerp(NIGHT.ambient_light_color, weight)
		_blend.ambient_light_energy = lerpf(_day.ambient_light_energy, NIGHT.ambient_light_energy, weight)
		_blend.ambient_light_sky_contribution = lerpf(_day.ambient_light_sky_contribution, NIGHT.ambient_light_sky_contribution, weight)
		_blend.fog_light_color = _day.fog_light_color.lerp(NIGHT.fog_light_color, weight)
		_blend.fog_density = lerpf(_day.fog_density, NIGHT.fog_density, weight)
		_blend.fog_sky_affect = lerpf(_day.fog_sky_affect, NIGHT.fog_sky_affect, weight)
		sun.light_color = _sun_colour.lerp(moon_colour, weight)
		sun.light_energy = lerpf(_sun_energy, moon_energy, weight)
		sun.light_angular_distance = lerpf(_sun_angle, 2.2, weight)
		if environment != _blend:
			environment = _blend
	lighting_changed.emit(weight)
