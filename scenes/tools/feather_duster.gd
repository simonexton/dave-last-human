class_name FeatherDuster
extends Node3D

@onready var plumes: MeshInstance3D = $Model/AutumnDuster
@onready var right: int = plumes.find_blend_shape_by_name(&"FlexRight")
@onready var left: int = plumes.find_blend_shape_by_name(&"FlexLeft")


func flex(amount: float) -> void:
	plumes.set_blend_shape_value(right, maxf(0.0, amount))
	plumes.set_blend_shape_value(left, maxf(0.0, -amount))
