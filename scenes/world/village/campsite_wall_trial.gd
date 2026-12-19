extends Node3D

const Run = preload("res://scenes/world/village/stone_wall_run.gd")
const LANE: String = "AcbDa"
const REPEATED: String = "AaaAa"
const MEADOW: String = "DbACbDcABdCa"

## Editor Play only. Disable to restore the three greybox walls.
@export var trial_enabled: bool = true
## Disable to compare the same five placements using approved Traditional A.
@export var mixed_limestone: bool = true
## Add a temporary 24 m run east of camp. Restart Play after changing options.
@export var meadow_review: bool = false


func _enter_tree() -> void:
	if not trial_enabled or not OS.has_feature("editor") or not has_node(^"Wall7"):
		return
	# Swap before LivingGrass collects footprints, keeping the north end by the crates.
	var anchor: Transform3D = ($Wall7 as StaticBody3D).transform
	for original: StaticBody3D in [$Wall5, $Wall6, $Wall7]:
		original.free()
	Run.assemble(self, anchor.translated_local(Vector3.LEFT * 8.0), LANE if mixed_limestone else REPEATED)
	if meadow_review:
		var meadow: Node3D = Node3D.new()
		meadow.name = "MeadowWallReview"
		meadow.position = Vector3(9, 0, 34)
		add_child(meadow)
		Run.assemble(meadow, Transform3D.IDENTITY, MEADOW if mixed_limestone else "A".repeat(MEADOW.length()))
