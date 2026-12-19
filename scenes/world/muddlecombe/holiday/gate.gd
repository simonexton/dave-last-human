extends Node3D

const D = preload("dressing.gd")
const P = preload("../morning/props.gd")
const Site = preload("site.gd")
var span: float
var leaf: Node3D
var barrier: StaticBody3D
var action: Interactable
var village: bool
var opened: bool = false
var hinted: bool = false
@onready var camp: Node3D = get_parent()


func _init(small: bool) -> void:
	village = small
	name = "VillageGate" if small else "EntranceGate"


func _ready() -> void:
	var site: Site = Adventure.world.get_node("Site")
	var a: Vector3 = site.ground(Site.B if village else Site.A)
	var b: Vector3 = site.ground(Site.B_END if village else Site.A_END)
	position = (a+b)*.5
	rotation.y = atan2(a.z-b.z,b.x-a.x)
	span = a.distance_to(b)-.32
	if village:
		for x: float in [-1.47,1.47]:
			P.box(self,Vector3(x,.78,0),Vector3(.23,1.76,.23),D.WOOD)
			D.solid(self,Vector3(x,1,0),Vector3(.26,2.8,.26))
		P.box(self,Vector3(-1.47,1.89,0),Vector3(.13,.67,.13),D.WOOD)
		P.box(self,Vector3(-1.34,2.12,.093),Vector3(1.16,.32,.1),D.CREAM)
		D.caption(self,Vector3(-1.34,2.12,.152),"VILLAGE",.19)
		P.combine(self,0)
	leaf = D.root(self,"Hinge",Vector3(-span*.5,0,0))
	for i: int in 5:
		P.box(leaf,Vector3(span*.5,.24+i*.256,0),Vector3(span,.108,.072),"b57c48" if i%2 else "c58d52")
	for x: float in [.07,span*.5,span-.07]:
		P.box(leaf,Vector3(x,.76,0),Vector3(.134,1.29,.107),D.WOOD)
	P.box(leaf,Vector3(span*.5,.75,.074),Vector3(Vector2(span-.14,1).length(),.096,.064),"a36a3b").rotation.z = atan2(1.,span-.14)
	for y: float in [.24,1.26]:
		P.box(leaf,Vector3(.18,y,.115),Vector3(.56,.073,.035),"423d35")
		P.tube(leaf,Vector3(0,y-.09,.118),Vector3(0,y+.09,.118),.042,"433834")
	P.box(leaf,Vector3(span-.08,1.07,.1),Vector3(.36,.057,.062),"433834")
	P.combine(leaf,0)
	barrier = D.solid(self,Vector3(0,1.22,0),Vector3(span+.18,3.1,.17))
	action = camp.game.target(self,"Open gate" if village and not camp.day else "Look at gate",Vector3(0,.77,0),Vector3(span,1.31,.32),use_gate)
	if (camp.h.village_open if village else camp.h.signed):
		open(false)


func use_gate() -> void:
	if opened or camp.game.busy:
		return
	if village and not camp.day:
		camp.h.village_open = true
		open(true)
		Adventure.request_save()
	elif not hinted:
		hinted = true
		var words: String = "Probably ought to let someone know I'm here."
		if village:
			words = "Best get the tent up before I go wandering off." if camp.h.tent<5 else "Might have a wander down there tomorrow."
		camp.hud.show_observation(words)
		await get_tree().create_timer(5,false).timeout
		hinted = false


func open(animate: bool) -> void:
	if opened:
		return
	opened = true
	action.enabled = false
	action.get_parent().collision_layer = 0
	if animate:
		var swing: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		swing.tween_property(leaf,"rotation:y",PI*.51,.48 if camp.hud.reduced_motion else 1.46)
		await swing.finished
	else:
		leaf.rotation.y = PI*.51
	barrier.collision_layer = 0
	D.solid(leaf,Vector3(span*.5,.67,0),Vector3(span,1.34,.14))
