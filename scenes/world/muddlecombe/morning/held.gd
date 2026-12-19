extends Node3D

const Bucket = preload("bucket.gd")
var bucket: Bucket = Bucket.new()


func _ready() -> void:
	add_child(bucket)
	bucket.position.y = -.445
	var m: Dictionary = Adventure.state.morning
	bucket.set_state(m.patch,float(m.bucket==4))
	set_process(not get_parent() == Adventure.tools.presentation.grip)


func _process(_delta: float) -> void:
	# The grip follows Dave's hand. Gravity keeps the pail vertical.
	global_basis = Basis(Vector3.UP,Adventure.player.rotation.y)
