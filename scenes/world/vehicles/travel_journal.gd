extends Interactable

## A bound notebook on a short shelf fixed to the cab partition.
const CENTRE: Vector3 = Vector3(0.235,.798,-0.352)
var book: Node3D
var surface: SurfaceTool = SurfaceTool.new()


func _ready() -> void:
	interaction_id = &"journal"
	display_name = "Journal"
	verb = "Open"
	super()
	_build.call_deferred()


func _build() -> void:
	book = Node3D.new()
	get_parent().add_child(book)
	book.position = CENTRE
	book.rotation.z = 0.27
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Rounded paper block, boards, spine, elastic and gilt label.
	leaf(0,0,0,.026,.241,.171,.009,"f4dca4")
	for n: int in [-1,1]:
		leaf(n*.015,0,0,.005,.252,.182,.012,"864428")
	leaf(.003,0,.088,.033,.25,.013,.005,"592e22")
	leaf(.018,0,-.061,.003,.253,.012,.003,"253b36")
	leaf(.018,.034,.009,.002,.059,.09,.005,"cc9448")
	leaf(.0195,.034,.009,.002,.051,.082,.004,"653825")
	for n: int in 3:
		leaf(.021,.044-.009*n,.009,.001,.002,.051-.01*n,.0009,"f5cd7a")
	for n: int in 4:
		leaf(.0178,-.093+.004*n,.068-.002*n,.001,.0016,.017,.0005,"b27340")
	leaf(.004,-.125,.025,.003,.008,.016,.002,"af3931")
	leaf(.003,-.018,.107,.012,.172,.012,.005,"f1ac32")
	leaf(.003,.067,.107,.012,.011,.012,.004,"bfc5b1")
	leaf(.003,.077,.107,.011,.011,.011,.004,"c7694a")
	leaf(.003,-.108,.107,.007,.012,.007,.003,"e8c392")
	leaf(.003,-.116,.107,.004,.005,.004,.002,"353326")
	var mesh: MeshInstance3D = MeshInstance3D.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .78
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.set_material(mat)
	surface.generate_normals()
	mesh.mesh = surface.commit()
	book.add_child(mesh)
	var board: BoxMesh = BoxMesh.new()
	board.size = Vector3(.18,.025,.314)
	var oak: StandardMaterial3D = StandardMaterial3D.new()
	oak.albedo_color = Color("a76a39")
	board.material = oak
	var shelf: MeshInstance3D = MeshInstance3D.new()
	shelf.mesh = board
	shelf.position = Vector3(.24,.660,-.401)
	get_parent().add_child(shelf)
	var support: MeshInstance3D = MeshInstance3D.new()
	var back: BoxMesh = BoxMesh.new()
	back.size = Vector3(.021,.225,.229)
	back.material = oak
	support.mesh = back
	support.position = Vector3(.179,.782,-.365)
	get_parent().add_child(support)
	surface = null


func leaf(x: float,y: float,z: float,depth: float,h: float,w: float,r: float,colour: String) -> void:
	var edge: PackedVector3Array = []
	for corner: int in 4:
		var angle: float = corner*PI/2.0
		var centre: Vector3 = Vector3(x+depth/2,y+signf(cos(angle+.5))*(h/2-r),z+signf(sin(angle+.5))*(w/2-r))
		for step: int in 5:
			var t: float = angle+step*PI/8
			edge.append(centre+Vector3(0,cos(t)*r,sin(t)*r))
	var v: Vector3 = Vector3(depth,0,0)
	var middle: Vector3 = Vector3(x+depth/2,y,z)
	var pigment: Color = Color(colour).srgb_to_linear()
	for n: int in edge.size():
		var a: Vector3 = edge[n]
		var b: Vector3 = edge[(n+1)%edge.size()]
		for point: Vector3 in [middle,b,a,middle-v,a-v,b-v,a,b,b-v,a,b-v,a-v]:
			surface.set_color(pigment)
			surface.add_vertex(point)


func aimed(origin: Vector3, hit: Vector3) -> bool:
	var van: Node3D = get_parent().get_parent()
	var local: Vector3 = van.to_local(origin)
	var direction: Vector3 = van.to_local(hit)-local
	if local.x<1.13 or direction.x>=-0.001:
		return false
	for depth: float in [0.9,0.65]:
		var through: Vector3 = local+direction*((depth-local.x)/direction.x)
		if absf(through.z)>.53 or through.y<.43 or through.y>1.89:
			return false
	var start: Vector3 = book.to_local(origin)
	var line: Vector3 = book.to_local(hit)-start
	if line.x>=-0.001:
		return false
	var point: Vector3 = start-line*(start.x/line.x)
	return absf(point.y)<.138 and absf(point.z)<.109


func interact(_previous: String) -> String:
	if not Adventure.door.get("opened") or Adventure.door.get("_moving"):
		return ""
	var first: bool = not "journal" in Adventure.state.dialogue
	if first:
		Adventure.state.dialogue.append("journal")
	Adventure.world.get_node("PauseMenu").call("open_journal",first)
	return ""
