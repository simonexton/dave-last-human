extends StaticBody3D


func _ready() -> void:
	# Keep the original world bounds for camera, inspection and wildlife queries.
	# Dave uses LowWood's trunk, buttresses and branches instead.
	for player: Node in get_tree().get_nodes_in_group(&"player"):
		if player is CharacterBody3D:
			player.add_collision_exception_with(self)
