extends Node3D

## Review locally without writing to Settings. Subsequent menu previews work normally.
@export var start_in_morning: bool = true


func _enter_tree() -> void:
	# The film shares Field and CountryLane. Only the playable world uses this layout.
	$Village/Field.camping = true


func _ready() -> void:
	var site: Node3D = preload("holiday/site.gd").new()
	site.name = "Site"
	add_child(site)
	$Player.global_transform = $OutsideDoor.global_transform
	if start_in_morning:
		var duration: float = $WorldEnvironment.transition_seconds
		$WorldEnvironment.transition_seconds = 0.0
		$WorldEnvironment.set_time_of_day(Preferences.TimeOfDay.MORNING)
		$WorldEnvironment.transition_seconds = duration
	Adventure.bind_world(self)
