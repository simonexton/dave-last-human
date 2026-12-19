extends Node3D

const Hedge = preload("../routes/boundary.gd")
const D = preload("dressing.gd")
const P = preload("../morning/props.gd")
const A: Vector2 = Vector2(-51.6,64.5)
const A_END: Vector2 = Vector2(-48.4,67.5)
const B: Vector2 = Vector2(-37.4,57.6)
const B_END: Vector2 = Vector2(-36,60.2)
@onready var field: StaticBody3D = $"../Village/Field"
@onready var lane: Node3D = $"../CountryLane"
@onready var site: Node3D = $"../Campsite"


func _ready() -> void:
	for i: int in range(22,30):
		lane.get_node("Hedge%d"%i).free()
	lane.get_node("AlongLane20").free()
	lane.get_node("ReceptionApproach").position = Vector3(-41.7,3,64)
	site.get_node("Reception").transform = Transform3D(Basis.IDENTITY,Vector3(-41.7,3,60))
	site.get_node("Welcome").position = Vector3(-48.54,3,60.1)
	site.get_node("Flowers").position = Vector3(-43.42,3,62)
	site.get_node("Silver").position = Vector3(-52.2,4,71.8)
	for id: String in ["Pitch2","Pitch3"]:
		site.get_node(id).free()
	site.get_node("Entrance0").position = ground(A)
	site.get_node("Entrance1").position = ground(A_END)
	# Both loops terminate at actual posts. Leave the lane beyond B unchanged.
	line([A,Vector2(-54,62),Vector2(-55,57),Vector2(-51,55),Vector2(-49.7,55)])
	line([Vector2(-45.5,55),Vector2(-42,55.5),Vector2(-39,56),B])
	line([B_END,Vector2(-34,62),Vector2(-34.6,66),Vector2(-37,69),Vector2(-42,70),Vector2(-46,69),A_END])
	line([A,Vector2(-57,63.5),Vector2(-65,64),Vector2(-68,67),Vector2(-68,78),
		Vector2(-67,83),Vector2(-64,86),Vector2(-48,86),Vector2(-40,85),
		Vector2(-37,82),Vector2(-36.5,75),Vector2(-39,71),Vector2(-42,70)])
	line([Vector2(-44.9,75),Vector2(-45,81),Vector2(-44,85)])
	var fence: Node3D = D.root(self,"ArrivalFence",ground(Vector2(-47.6,55)))
	for x: float in [-2.1,0.,2.1]:
		P.box(fence,Vector3(x,.62,0),Vector3(.16,1.65,.16),D.WOOD)
	for y: float in [.35,.78,1.19]:
		P.box(fence,Vector3(0,y,0),Vector3(4.23,.125,.08),"b78a58")
	P.combine(fence,0)
	D.solid(fence,Vector3.UP,Vector3(4.5,3.6,.22))


func ground(p: Vector2) -> Vector3:
	return Vector3(p.x,field.elevation(p),p.y)


func line(points: Array[Vector2]) -> void:
	for i: int in range(1,points.size()):
		var start: Vector3 = ground(points[i-1])
		var delta: Vector3 = ground(points[i])-start
		var hedge: Hedge = Hedge.new()
		hedge.name = "Hedge%02d"%get_child_count()
		hedge.hedge_length = delta.length()
		hedge.height = 1.53
		hedge.position = start
		hedge.rotation = Vector3(0,atan2(-delta.z,delta.x),asin(delta.y/delta.length()))
		add_child(hedge)
		# Extend the physical hedge below the grade and above jump height.
		var shape: CollisionShape3D = hedge.get_child(0).get_child(0)
		shape.position.y = 1.15
		shape.shape.size.y = 3.8
