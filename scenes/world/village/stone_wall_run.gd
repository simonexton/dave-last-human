class_name StoneWallRun
extends RefCounted

## Cover floating-point ray misses at rotated seams, in metres.
const JOINT_ALLOWANCE: float = 0.0002
const MODULES: Dictionary[String, String] = {
	"A": "res://scenes/world/village/wall_stone_straight_a.tscn",
	"B": "res://scenes/world/village/wall_stone_straight_b.tscn",
	"C": "res://scenes/world/village/wall_stone_straight_c.tscn",
	"D": "res://scenes/world/village/wall_stone_straight_d.tscn",
}


## Lowercase turns a piece around its ground centre.
static func layout(count: int, layout_seed: int, allow_reverse: bool = true) -> String:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = layout_seed
	var result: String = ""
	var previous: String = ""
	for i: int in count:
		var choices: Array[String] = MODULES.keys()
		choices.erase(previous)
		previous = choices[rng.randi_range(0, choices.size() - 1)]
		result += previous.to_lower() if allow_reverse and rng.randf() < 0.5 else previous
	return result


## Start is the incoming snap in parent space. Local +X follows the run.
static func assemble(parent: Node3D, start: Transform3D, pattern: String) -> void:
	var scenes: Dictionary[String, PackedScene] = {}
	for letter: String in pattern.to_upper():
		if not MODULES.has(letter):
			push_error("Invalid limestone module " + letter)
			return
		if not scenes.has(letter):
			scenes[letter] = load(MODULES[letter]) as PackedScene
	var cursor: Vector3 = start.origin
	var joint_box: BoxShape3D
	for index: int in pattern.length():
		var key: String = pattern[index].to_upper()
		var wall: StaticBody3D = scenes[key].instantiate() as StaticBody3D
		var flipped: bool = pattern[index] != key
		var entry: Marker3D = wall.get_node(^"SnapRight" if flipped else ^"SnapLeft") as Marker3D
		var end: Marker3D = wall.get_node(^"SnapLeft" if flipped else ^"SnapRight") as Marker3D
		var basis: Basis = start.basis
		if flipped:
			basis = Basis(-basis.x, basis.y, -basis.z)
		wall.name = "Limestone%d" % (index + 1)
		wall.transform = Transform3D(basis, cursor - basis * entry.position)
		cursor = wall.transform * end.position
		if index + 1 < pattern.length():
			# Only the outgoing end grows. Never mutate the packed scene's shape.
			var collision: CollisionShape3D = wall.get_node(^"WallCollision") as CollisionShape3D
			if not joint_box:
				joint_box = collision.shape.duplicate() as BoxShape3D
				joint_box.size.x += JOINT_ALLOWANCE
			collision.shape = joint_box
			collision.position.x += signf(end.position.x) * JOINT_ALLOWANCE * 0.5
		parent.add_child(wall)
