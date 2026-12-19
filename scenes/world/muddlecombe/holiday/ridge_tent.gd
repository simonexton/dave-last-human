extends Node3D

const D = preload("dressing.gd")
const P = preload("../morning/props.gd")
var parts: Array[Node3D] = []
var alarm: Label3D
var lamp: MeshInstance3D
var flap: Node3D


func _ready() -> void:
	for title: String in ["Roll","Groundsheet","Poles","Canvas","Ropes","Bedding"]:
		parts.append(D.root(self,title,Vector3.ZERO))
	P.tube(parts[0],Vector3(-.65,.18,.9),Vector3(.65,.18,.9),.18,"be8036")
	for x: float in [-.38,.38]:
		P.tube(parts[0],Vector3(x,.18,.9),Vector3(x+.055,.18,.9),.185,"694528")
	P.box(parts[1],Vector3.UP*.041,Vector3(1.94,.075,2.48),"46473e")
	for side: float in [-1.,1.]:
		var peak: Vector3 = Vector3(0,1.58,side*1.21)
		for dir: float in [-1.,1.]:
			P.tube(parts[2],Vector3(.95*dir,.05,side*1.21),peak,.026,D.WOOD)
			var peg: Vector3 = Vector3(1.39*dir,.074,side*1.39)
			P.tube(parts[4],peg,peak,.008,D.CREAM)
			P.tube(parts[4],peg-Vector3.UP*.08,peg+Vector3.UP*.067,.018,"554839")
		P.box(parts[3],Vector3(side*.49,.82,0),Vector3(.039,1.87,2.57),"d7a249").rotation.z = side*.564
	P.tube(parts[2],Vector3(0,1.56,-1.29),Vector3(0,1.56,1.29),.032,D.WOOD)
	end_panel(Vector3(-.97,.04,-1.21),Vector3(.97,.04,-1.21),Vector3(0,1.58,-1.21))
	for side: float in [-1.,1.]:
		end_panel(Vector3(.97*side,.04,1.226),Vector3(.57*side,.04,1.226),Vector3(0,1.58,1.226))
	D.oval(parts[5],Vector3(.16,.15,-.08),Vector3(.89,.22,2.02),"42675c")
	D.oval(parts[5],Vector3(.16,.253,-.8),Vector3(.64,.195,.4),D.CREAM)
	P.box(parts[5],Vector3(-.39,.115,.48),Vector3(.26,.055,.38),"823f28")
	P.box(parts[5],Vector3(-.35,.23,.91),Vector3(.36,.234,.15),"643d30")
	P.box(parts[5],Vector3(-.35,.23,.992),Vector3(.323,.18,.02),D.CREAM)
	alarm = D.caption(parts[5],Vector3(-.35,.23,1.006),"03:17",.089)
	P.tube(parts[5],Vector3(.47,.09,.91),Vector3(.47,.4,.91),.095,"8b5a34")
	for part: Node3D in parts:
		P.combine(part,0)
	lamp = P.tube(parts[5],Vector3(.47,.16,.91),Vector3(.47,.34,.91),.1,"ffd889")
	flap = D.root(parts[3],"Flap",Vector3(0,1.57,1.3))
	P.tube(flap,Vector3(-.29,0,0),Vector3(.29,0,0),.057,"b07731")


func stage(step: int) -> void:
	for i: int in parts.size():
		parts[i].visible = i<=step and (i!=0 or step==0)


func end_panel(a: Vector3,b: Vector3,tip: Vector3) -> void:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for vertex: Vector3 in [a,b,tip]:
		surface.add_vertex(vertex)
	surface.generate_normals()
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color("b88038")
	surface.set_material(material)
	var panel: MeshInstance3D = MeshInstance3D.new()
	panel.mesh = surface.commit()
	parts[3].add_child(panel)
