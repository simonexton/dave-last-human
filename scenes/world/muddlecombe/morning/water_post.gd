extends Node3D

const P = preload("props.gd")
var valve: Node3D = Node3D.new()
var paper: Node3D


func _ready() -> void:
	P.box(self,Vector3(0,-.889,.24),Vector3(.58,.138,.52),"97978a")
	for i: int in 6:
		P.box(self,Vector3((i-2.5)*.032,-.817,.29),Vector3(.014,.004,.145),"4d514d")
	P.tube(self,Vector3.ZERO,Vector3(0,0,.28),.035,"aa8548",.55)
	P.tube(self,Vector3.ZERO,Vector3(0,0,.027),.078,"796037",.57)
	P.tube(self,Vector3(0,-.116,.28),Vector3(0,.024,.28),.039,"ae8c4c",.5)
	P.tube(self,Vector3(0,-.124,.28),Vector3(0,-.1,.28),.047,"705233",.5)
	P.tube(self,Vector3(0,-.048,.174),Vector3(0,.071,.174),.06,"91743f",.48)
	add_child(valve)
	valve.position = Vector3(0,.07,.174)
	P.tube(valve,Vector3.ZERO,Vector3.UP*.067,.019,"856b38",.6)
	P.tube(valve,Vector3(-.101,.068,0),Vector3(.101,.068,0),.023,"bb9450",.55)
	P.box(self,Vector3(0,.42,-.12),Vector3(.092,.61,.08),"835e3e")
	P.combine(self,.24)
	paper = P.box(self,Vector3(0,.528,-.06),Vector3(.706,.405,.038),"f9ebbf")
	paper.rotation.z = -.036
	for i: int in 4:
		var line: Label3D = Label3D.new()
		line.text = ["CAMPSITE INFORMATION","Drinking water beside reception.","Supply problems? Use the village pump","on the Green. Thank you. Management."][i]
		line.modulate = Color("863825" if i==0 else "273a32")
		line.font_size = 54
		line.pixel_size = .00065 if i==0 else .00055
		line.outline_size = 0
		paper.add_child(line)
		line.position = Vector3(0,.117-.077*i,.022)
