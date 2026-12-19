extends RefCounted

const P = preload("../morning/props.gd")
const WOOD: String = "936035"
const CREAM: String = "ffe5af"


static func root(parent: Node3D, label: String, pos: Vector3) -> Node3D:
	var node: Node3D = Node3D.new()
	node.name = label
	parent.add_child(node)
	node.position = pos
	return node


static func solid(parent: Node3D, pos: Vector3, size: Vector3) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	body.position = pos
	return body


static func caption(parent: Node3D, pos: Vector3, words: String, height: float) -> Label3D:
	var label: Label3D = Label3D.new()
	label.text = words
	label.font_size = 48
	label.pixel_size = height/48
	label.outline_size = 0
	label.modulate = Color("36241b")
	parent.add_child(label)
	label.position = pos
	return label


static func oval(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var ball: SphereMesh = SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 9
	var part: MeshInstance3D = P.mesh(parent,ball,pos,tint)
	part.scale = size
	return part


static func person(parent: Node3D, who: String, pos: Vector3) -> Node3D:
	var actor: Node3D = root(parent,"npc_campsite_"+who.to_lower(),pos)
	var man: bool = who=="Barry"
	var seated: bool = who=="Jean"
	var coat: String = {"Margaret":"aa4c44","Jean":"418779","Barry":"467094"}[who]
	var skin: String = "d79869" if man else "efb187"
	var hair: String = "805036" if seated else "d6cdbe"
	var hips: float = .55 if seated else .92
	oval(actor,Vector3(0,hips+.23,0),Vector3(.57,.69,.39),coat)
	var head: Node3D = root(actor,"Head",Vector3(0,hips+.59,0))
	oval(head,Vector3.ZERO,Vector3(.4,.43,.38),skin)
	oval(head,Vector3(0,.112,-.054),Vector3(.433,.30,.399),hair)
	oval(head,Vector3(0,-.024,.185),Vector3(.085,.091,.106),skin)
	P.tube(head,Vector3(-.05,-.095,.169),Vector3(.05,-.095,.169),.009,"833d35")
	for s: float in [-1.,1.]:
		oval(head,Vector3(s*.074,.023,.179),Vector3(.028,.039,.018),"39271b")
		oval(head,Vector3(s*.18,-.018,0),Vector3(.075,.101,.076),skin)
		if not man:
			var rim: TorusMesh = TorusMesh.new()
			rim.inner_radius = .054
			rim.outer_radius = .064
			rim.rings = 20
			rim.ring_segments = 6
			P.mesh(head,rim,Vector3(s*.07,.018,.195),"583c2d").rotation.x = PI/2
		var elbow: Vector3 = Vector3(.292*s,hips+.09,.09)
		var wrist: Vector3 = Vector3(.193*s,hips+.06,.286)
		P.tube(actor,Vector3(.184*s,hips+.37,0),elbow,.083,coat)
		P.tube(actor,elbow,wrist,.064,skin if man else coat)
		oval(actor,wrist,Vector3(.14,.127,.132),skin)
		var knee: Vector3 = Vector3(s*.124,.46,.36 if seated else .04)
		P.tube(actor,Vector3(s*.115,hips,0),knee,.111,"80573b" if man else "454555")
		P.tube(actor,knee,knee-Vector3.UP*.38,.082,skin if man else "454555")
		oval(actor,knee+Vector3(0,-.372,.055),Vector3(.19,.157,.31),"543426")
	if man:
		P.tube(head,Vector3.UP*.134,Vector3.UP*.163,.275,"d6a961")
		P.tube(head,Vector3.UP*.15,Vector3.UP*.267,.194,"efc981")
		for i: int in 4:
			P.tube(actor,Vector3.UP*(hips+.125+i*.076),Vector3.UP*(hips+.14+i*.076),.202,"9ec6c6")
	else:
		P.tube(head,Vector3(-.02,.022,.195),Vector3(.02,.022,.195),.007,"593924")
		oval(head,Vector3(0,.19,-.115),Vector3(.27,.233,.257),hair)
		if not seated:
			P.box(actor,Vector3(.108,1.24,.18),Vector3(.152,.061,.016),CREAM)
			caption(actor,Vector3(.108,1.24,.19),"Margaret",.029)
	P.combine(actor,0)
	P.combine(head,0)
	return actor


static func desk(parent: Node3D) -> void:
	var desk_top: Node3D = root(parent,"Register",Vector3(0,.92,1.74))
	P.box(desk_top,Vector3(0,-.51,.164),Vector3(2.12,.85,.14),"396761")
	for i: int in 10:
		P.box(desk_top,Vector3(-.955+i*.212,-.51,.241),Vector3(.19,.8,.023),"478075")
	P.box(desk_top,Vector3(0,-.06,0),Vector3(2.18,.099,.55),WOOD)
	P.box(desk_top,Vector3.ZERO,Vector3(.55,.035,.36),CREAM)
	for i: int in 7:
		P.box(desk_top,Vector3(0,.019,.04*i-.12),Vector3(.49,.003,.004),"95725a")
	P.tube(desk_top,Vector3(.58,0,.04),Vector3(.58,.16,.04),.078,"d25b3d")
	P.tube(desk_top,Vector3(.58,.16,.04),Vector3(.58,.163,.04),.068,"67331a")
	P.box(desk_top,Vector3(-.66,.001,0),Vector3(.35,.02,.24),"efd28b")
	caption(desk_top,Vector3(-.66,.013,0),"Pitch 7",.061).rotation.x = -PI/2
	var keys: Node3D = root(desk_top,"Keys",Vector3(-.34,.02,.02))
	P.ring(keys,0,.046,.008)
	for i: int in 3:
		P.tube(keys,Vector3(0,.012,.03),Vector3(-.114,.012,i*.04),.009,"be8936",.5)
	P.combine(desk_top,0)
	seat(parent,Vector3(0,0,1.31))


static func seat(parent: Node3D, pos: Vector3) -> void:
	var seat_root: Node3D = root(parent,"Seat",pos)
	P.box(seat_root,Vector3.UP*.465,Vector3(.58,.055,.55),"a44d38")
	P.box(seat_root,Vector3(0,.77,-.246),Vector3(.58,.6,.05),"ac543c")
	for x: float in [-.24,.24]:
		for s: float in [-1.,1.]:
			P.tube(seat_root,Vector3(x,.02,.22*s),Vector3(x,.49,-.22*s),.027,WOOD)
	P.combine(seat_root,0)


static func caravan(parent: Node3D) -> void:
	var shell: Node3D = root(parent,"Tourer",Vector3.ZERO)
	P.box(shell,Vector3.UP*1.39,Vector3(4.2,2.03,2.08),CREAM)
	P.box(shell,Vector3.UP*.94,Vector3(4.23,.3,2.1),"608981")
	P.box(shell,Vector3.UP*2.45,Vector3(4.28,.11,2.14),"cfc3a8")
	P.box(shell,Vector3(-1.27,1.33,1.071),Vector3(.81,1.9,.05),"9f6844")
	P.box(shell,Vector3(.6,1.73,1.07),Vector3(2.02,.75,.04),"395764")
	P.tube(shell,Vector3(0,.36,.95),Vector3(0,.36,1.18),.36,"393332")
	P.tube(shell,Vector3(0,.36,1.17),Vector3(0,.36,1.19),.21,"bbb6a9")
	for i: int in 10:
		P.box(shell,Vector3(-1.89+i*.42,2.07,1.84),Vector3(.42,.046,1.67),CREAM if i%2 else "bb4830").rotation.x = .24
	P.tube(shell,Vector3(-1.96,0,2.62),Vector3(-1.96,1.91,2.62),.026,"938874")
	P.tube(shell,Vector3(1.68,0,2.99),Vector3(2.01,1.9,2.62),.026,"938874")
	P.combine(shell,0)
	solid(parent,Vector3(0,1.2,0),Vector3(4.23,2.46,2.1))
	seat(parent,Vector3(-1.01,0,2.29))
	seat(parent,Vector3(.03,0,1.82))
	var things: Node3D = root(parent,"Crossword",Vector3(-.99,.69,2.8))
	P.box(things,Vector3.ZERO,Vector3(.77,.046,.43),WOOD)
	P.tube(things,Vector3.DOWN*.68,Vector3.ZERO,.043,WOOD)
	P.box(things,Vector3.UP*.03,Vector3(.44,.01,.39),CREAM)
	for i: int in 8:
		for j: int in 7:
			P.box(things,Vector3(i*.046-.17,.036,j*.046-.14),Vector3(.042,.002,.042),"3a3533" if (i*j+i+j)%5==1 else "fff8e0")
	P.tube(things,Vector3(.21,.05,.17),Vector3(.28,.05,-.1),.009,"e8a51e")
	P.tube(things,Vector3(-.29,.03,0),Vector3(-.29,.154,0),.058,"467074")
	P.combine(things,0)
	solid(parent,Vector3(-1,.36,2.52),Vector3(.76,.73,1.02))
	var line: Node3D = root(parent,"Laundry",Vector3(-4.8,0,0))
	for side: float in [-1.,1.]:
		P.tube(line,Vector3.RIGHT*side*1.53,Vector3(side*1.53,1.87,0),.036,WOOD)
	P.tube(line,Vector3(-1.53,1.77,0),Vector3(1.53,1.77,0),.009,CREAM)
	for i: int in 4:
		P.box(line,Vector3(-1+i*.66,1.33,0),Vector3(.53,.89,.041),[CREAM,"bd6751","689694","d49946"][i])
	P.combine(line,0)
	var cooler: Node3D = root(parent,"CoolBox",Vector3(1,.22,1.63))
	P.box(cooler,Vector3.ZERO,Vector3(.73,.44,.45),"518390")
	P.box(cooler,Vector3.UP*.22,Vector3(.76,.06,.48),CREAM)
	P.tube(cooler,Vector3.UP*.25,Vector3.UP*.28,.17,"e3dcc9")
	P.combine(cooler,0)
