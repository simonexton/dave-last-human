extends StaticBody3D

const Lighting = preload("res://scenes/world/environment_lighting.gd")

## Power is independent of the village lighting profile.
@export var enabled: bool = true:
	set(value):
		enabled = value
		_update_light()
@export_range(0.0, 12.0, 0.1) var energy: float = 4.6:
	set(value):
		energy = value
		_update_light()
@export_range(1.0, 12.0, 0.1) var light_range: float = 5.6:
	set(value):
		light_range = value
		_update_light()

@onready var _light: OmniLight3D = $Lantern
@onready var _iron: MeshInstance3D = $Model/Ironwork
var _glass: StandardMaterial3D
var _night_weight: float = 0.0


func _ready() -> void:
	# Share the ironwork and its maps. Only the small pane material varies.
	var surface: int = _iron.mesh.surface_find_by_name("Frosted cream")
	if surface < 0:
		push_error("Street lamp is missing its frosted glass surface.")
		return
	_glass = _iron.get_active_material(surface).duplicate() as StandardMaterial3D
	_glass.emission_enabled = true
	_glass.emission = Color("ffbd70")
	_iron.set_surface_override_material(surface, _glass)
	var lighting: Lighting = get_tree().get_first_node_in_group(Lighting.GROUP) as Lighting
	if lighting:
		lighting.lighting_changed.connect(_set_weight)
		_set_weight(lighting.night_weight)
	else:
		_update_light()


func set_lit(value: bool) -> void:
	_set_weight(1.0 if value else 0.0)


func _set_weight(weight: float) -> void:
	_night_weight = weight
	_update_light()


func _update_light() -> void:
	if not _glass:
		return
	var amount: float = _night_weight if enabled else 0.0
	_glass.emission_energy_multiplier = 1.65 * amount
	_light.omni_range = light_range
	_light.light_energy = energy * amount
	_light.visible = _light.light_energy > 0.0
