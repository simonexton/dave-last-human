extends RefCounted

## Owned by one gameplay session. Filtering is global, split blending is per sun.
enum Mode { ORIGINAL, QUALITY, BALANCED, PERFORMANCE }
const LABELS: Array[String] = ["Original", "Quality", "Balanced", "Performance"]
const FILTER: StringName = &"rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality"

var mode: Mode = Mode.ORIGINAL
var _sun: DirectionalLight3D
var _original_filter: RenderingServer.ShadowQuality
var _original_blend: bool


func _init(sun: DirectionalLight3D) -> void:
	_sun = sun
	_original_blend = sun.directional_shadow_blend_splits
	_original_filter = ProjectSettings.get_setting_with_override(FILTER)


func apply(candidate: Mode) -> void:
	if mode == candidate:
		return
	var quality: RenderingServer.ShadowQuality = _original_filter
	match candidate:
		Mode.QUALITY, Mode.BALANCED:
			quality = RenderingServer.SHADOW_QUALITY_SOFT_LOW
		Mode.PERFORMANCE:
			quality = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW
	RenderingServer.directional_soft_shadow_filter_set_quality(quality)
	if is_instance_valid(_sun):
		_sun.directional_shadow_blend_splits = _original_blend and candidate in [Mode.ORIGINAL, Mode.QUALITY]
	mode = candidate


func cycle() -> String:
	apply(((mode + 1) % LABELS.size()) as Mode)
	return LABELS[mode]
