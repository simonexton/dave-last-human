extends RefCounted

## Preferences owns the live preview. Filtering is global, blending belongs to the gameplay sun.
enum Quality { LOW, MEDIUM, HIGH, ULTRA }
const LABELS: Array[String] = ["Low", "Medium", "High", "Ultra"]
const FILTER: StringName = &"rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality"

var quality: int = -1
var _sun: DirectionalLight3D
var _original_blend: bool


func bind_sun(sun: DirectionalLight3D) -> void:
	_sun = sun
	_original_blend = sun.directional_shadow_blend_splits
	_update_blending()


func apply(value: int) -> void:
	if quality == value:
		return
	quality = value
	var filter: RenderingServer.ShadowQuality = ProjectSettings.get_setting_with_override(FILTER)
	match quality:
		Quality.LOW:
			filter = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW
		Quality.MEDIUM, Quality.HIGH:
			filter = RenderingServer.SHADOW_QUALITY_SOFT_LOW
	RenderingServer.directional_soft_shadow_filter_set_quality(filter)
	_update_blending()


func _update_blending() -> void:
	if is_instance_valid(_sun):
		_sun.directional_shadow_blend_splits = _original_blend and quality >= Quality.HIGH
