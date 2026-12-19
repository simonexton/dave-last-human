extends Node3D

## Origin at base, bail grip at 445 mm. The held scene offsets to the grip.
const P = preload("props.gd")
var patch: MeshInstance3D
var water: MeshInstance3D
var bail: Node3D = Node3D.new()


func _ready() -> void:
	var shell: CylinderMesh = CylinderMesh.new()
	shell.bottom_radius = .115
	shell.top_radius = .15
	shell.height = .30
	shell.cap_top = false
	shell.radial_segments = 48
	shell.rings = 4
	var metal: MeshInstance3D = P.mesh(self,shell,Vector3.UP*.15,"939e9e",.38)
	var mat: StandardMaterial3D = shell.material
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var grain: NoiseTexture2D = NoiseTexture2D.new()
	grain.width = 128
	grain.height = 128
	grain.noise = FastNoiseLite.new()
	grain.color_ramp = Gradient.new()
	grain.color_ramp.colors = PackedColorArray([Color("9d9589"),Color.WHITE])
	mat.albedo_texture = grain
	metal.scale.z = .986
	P.ring(self,.3,.15,.006)
	P.ring(self,.008,.115,.004)
	P.ring(self,.207,.139,.002)
	P.ring(self,.22,.141,.002)
	add_child(bail)
	bail.position.y = .279
	for side: float in [-1.,1.]:
		P.tube(self,Vector3(.14*side,.279,0),Vector3(.16*side,.279,0),.015,"69604a",.5)
		var last: Vector3 = Vector3(side*.155,0,0)
		for i: int in range(1,9):
			var angle: float = i*PI/16
			var next: Vector3 = Vector3(side*.155*cos(angle),.166*sin(angle),0)
			P.tube(bail,last,next,.003,"5b5b52",.6)
			last = next
	P.tube(bail,Vector3(-.047,.166,0),Vector3(.047,.166,0),.013,"a46a38")
	P.tube(self,Vector3(0,.078,.115),Vector3(0,.078,.125),.013,"665137")
	P.tube(self,Vector3(0,.078,.123),Vector3(0,.078,.126),.010,"201c19")
	P.combine(bail,.28)
	P.combine(self,.4)
	patch = P.box(self,Vector3(0,.078,.128),Vector3(.096,.046,.006),"474e51")
	patch.rotation.x = .113
	water = P.tube(self,Vector3.ZERO,Vector3.UP*.004,.141,"589fac")
	set_state(0,0)


func set_state(progress: float, level: float) -> void:
	patch.visible = progress>0
	patch.scale.x = maxf(.001,progress)
	patch.position.x = -.048*(1-progress)
	water.visible = level>0
	water.position.y = .26*level
	water.scale = Vector3(.8+.2*level,1,.8+.2*level)
