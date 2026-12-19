class_name EnvironmentLighting
extends WorldEnvironment

## Lamp power, including the partial sunset glow.
signal lighting_changed(night_weight: float)

const GROUP: StringName = &"environment_lighting"
const Profile = preload("res://scenes/world/atmosphere_profile.gd")
const ATMOSPHERE: Shader = preload("res://scenes/world/atmosphere.gdshader")
const FIELD_SIZE: int = 512
static var _field: ImageTexture

@export var sun: DirectionalLight3D
@export_range(0.0, 5.0, 0.1) var transition_seconds: float = 2.5
@export_range(0.0, 3.0, 0.05) var wind_speed: float = 1.0
@export var morning: Profile = preload("res://scenes/world/morning_profile.tres")
@export var afternoon: Profile = preload("res://scenes/world/afternoon_profile.tres")
@export var sunset: Profile = preload("res://scenes/world/sunset_profile.tres")
@export var night: Profile = preload("res://scenes/world/night_profile.tres")

var night_weight: float = 0.0:
	set(value):
		night_weight = value
		lighting_changed.emit(value)
var current_profile: int = -1
var _transition: Tween
var _day: Environment
var _sun_basis: Basis
var _sun_colour: Color
var _sun_energy: float
var _sun_angle: float
var _sky: ShaderMaterial = ShaderMaterial.new()


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	Preferences.shadows.bind_sun(sun)
	_day = environment
	environment = _day.duplicate(true) as Environment
	_sun_basis = sun.global_basis
	_sun_colour = sun.light_color
	_sun_energy = sun.light_energy
	_sun_angle = sun.light_angular_distance
	_create_sky()
	Preferences.time_of_day_previewed.connect(set_time_of_day)
	set_time_of_day(Preferences.values["time_of_day"])


func _create_sky() -> void:
	# A far-depth background keeps animated details out of the radiance cache.
	# Only the static gradient in Environment.sky contributes to indirect light.
	var backdrop: MeshInstance3D = MeshInstance3D.new()
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(2, 2)
	_sky.shader = ATMOSPHERE
	_sky.set_shader_parameter("drift", 0.0)
	if not _field:
		_field = _noise_field()
	_sky.set_shader_parameter("field", _field)
	quad.material = _sky
	backdrop.name = "Atmosphere"
	backdrop.mesh = quad
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	backdrop.ignore_occlusion_culling = true
	backdrop.extra_cull_margin = 16384.0
	add_child(backdrop)
	if wind_speed > 0.0:
		# Both layers travel integral tile counts. No TIME rollover jump.
		var breeze: Tween = create_tween().set_loops().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		breeze.tween_property(_sky, "shader_parameter/drift", 1.0, 2400.0 / wind_speed).from(0.0)


func _noise_field() -> ImageTexture:
	# Red retains the original detail and lunar texture. Green stores the
	# envelope of overlapping domes, leaving clear gaps between families.
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = 371
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.028
	noise.fractal_octaves = 3
	var detail: Image = noise.get_seamless_image(FIELD_SIZE, FIELD_SIZE)
	detail.convert(Image.FORMAT_L8)
	var red: PackedByteArray = detail.get_data()
	var data: PackedByteArray = PackedByteArray()
	data.resize(red.size() * 2)
	for i: int in red.size():
		data[i * 2] = red[i]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 953
	for group: int in 76:
		var centre: Vector2 = Vector2(rng.randf(), rng.randf()) * FIELD_SIZE
		var size: float = rng.randf_range(8.0, 22.0)
		# Vary the whole family's height so sparse profiles can lose a bank
		# as a unit instead of breaking every outline into small fragments.
		var peak: float = rng.randf_range(0.33, 1.0)
		_dome(data, centre, size, peak)
		for lobe: int in rng.randi_range(5, 11):
			var offset: Vector2 = Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.55, 1.03)
			_dome(data, centre + offset * size, size * rng.randf_range(0.43, 0.78), peak * rng.randf_range(0.78, 0.99))
	var packed: Image = Image.create_from_data(FIELD_SIZE, FIELD_SIZE, false, Image.FORMAT_RG8, data)
	packed.generate_mipmaps()
	return ImageTexture.create_from_image(packed)


func _dome(data: PackedByteArray, centre: Vector2, radius: float, peak: float) -> void:
	# Wrap every stamp at tile borders so drifting across the seam is continuous.
	var falloff: float = peak * 255.0 / (radius * radius)
	for y: int in range(ceili(centre.y - radius), ceili(centre.y + radius)):
		var row: int = posmod(y, FIELD_SIZE) * FIELD_SIZE
		var height: float = peak * 255.0 - (y - centre.y) * (y - centre.y) * falloff
		for x: int in range(ceili(centre.x - radius), ceili(centre.x + radius)):
			var index: int = (row + posmod(x, FIELD_SIZE)) * 2 + 1
			data[index] = maxi(data[index], roundi(height - (x - centre.x) * (x - centre.x) * falloff))


func set_night_mode(enabled: bool) -> void:
	set_time_of_day(Preferences.TimeOfDay.NIGHT if enabled else Preferences.TimeOfDay.MORNING)


func set_time_of_day(index: int) -> void:
	var profiles: Array[Profile] = [morning, afternoon, sunset, night]
	if index == current_profile or index < 0 or index >= profiles.size():
		return
	if _transition:
		_transition.kill()
		_transition = null
	if current_profile >= 0 and transition_seconds > 0.0 and not Preferences.values["reduced"]:
		_transition = create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_transition.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	current_profile = index
	var profile: Profile = profiles[index]
	var dawn: bool = profile == morning
	var target: Environment = profile.lighting if profile.lighting else _day
	var fill: ProceduralSkyMaterial = environment.sky.sky_material as ProceduralSkyMaterial
	var source: ProceduralSkyMaterial = target.sky.sky_material as ProceduralSkyMaterial
	for key: String in ["sky_top_color", "sky_horizon_color", "ground_horizon_color", "ground_bottom_color", "sky_curve"]:
		_change(fill, key, source.get(key))
	for key: String in ["ambient_light_color", "ambient_light_energy", "fog_light_color", "fog_density", "fog_sky_affect"]:
		_change(environment, key, target.get(key))
	# A zero sky mix gives the original fixed colour fill without a source switch.
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_change(environment, "ambient_light_sky_contribution", target.ambient_light_sky_contribution if target.ambient_light_source == Environment.AMBIENT_SOURCE_SKY else 0.0)
	_change(sun, "light_color", _sun_colour if dawn else profile.light_colour)
	_change(sun, "light_energy", _sun_energy if dawn else profile.energy)
	_change(sun, "light_angular_distance", _sun_angle if dawn else profile.angular_size)
	_change(self, "night_weight", profile.lamps)
	for key: String in ["zenith", "middle", "horizon", "disc", "moon", "highlight", "shadow", "coverage", "density", "cloud_scale", "wisps"]:
		_change(_sky, "shader_parameter/" + key, profile.get(key))
	var direction: Vector3 = _sun_basis.z if dawn else Basis.from_euler(Vector3(-deg_to_rad(profile.elevation), deg_to_rad(profile.azimuth), 0)).z
	if _transition:
		_transition.tween_method(_aim.bind(sun.global_basis.z, direction), 0.0, 1.0, transition_seconds)
	else:
		_aim(1.0, direction, direction)


func _change(object: Object, key: String, value: Variant) -> void:
	if _transition:
		_transition.tween_property(object, NodePath(key), value, transition_seconds)
	else:
		object.set(key, value)


func _aim(amount: float, start: Vector3, finish: Vector3) -> void:
	var direction: Vector3 = start.slerp(finish, amount).normalized()
	sun.global_basis = Basis.looking_at(-direction, Vector3.UP)
	_sky.set_shader_parameter("light_dir", direction)
