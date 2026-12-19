extends RefCounted

## Replaceable action effects. Retain all three approved furnishing roots.
const P = preload("props.gd")
var tea: MeshInstance3D
var lamp: MeshInstance3D
var flame: MeshInstance3D
var steam: GPUParticles3D


func _init(kettle: Node3D, radio: Node3D, mug: Node3D) -> void:
	tea = P.tube(mug,Vector3.UP*.075,Vector3.UP*.078,.040,"874a25")
	lamp = P.tube(radio,Vector3(.077,.125,.043),Vector3(.077,.125,.061),.007,"ffa32e")
	flame = P.tube(kettle,Vector3.DOWN*.014,Vector3.UP*.002,.093,"5dc7ff")
	for part: MeshInstance3D in [lamp,flame]:
		var mat: StandardMaterial3D = part.mesh.material
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 2.0
		part.hide()
	steam = GPUParticles3D.new()
	steam.amount = 20
	steam.lifetime = 1.45
	var mist: ParticleProcessMaterial = ParticleProcessMaterial.new()
	mist.direction = Vector3.UP
	mist.spread = 14
	mist.initial_velocity_min = .095
	mist.initial_velocity_max = .17
	mist.gravity = Vector3.ZERO
	var ramp: Gradient = Gradient.new()
	ramp.set_color(0,Color(1,1,1,.16))
	ramp.set_color(1,Color(1,1,1,0))
	var alpha: GradientTexture1D = GradientTexture1D.new()
	alpha.gradient = ramp
	mist.color_ramp = alpha
	steam.process_material = mist
	var puff: SphereMesh = SphereMesh.new()
	puff.radius = .021
	puff.height = .062
	puff.radial_segments = 8
	puff.rings = 4
	var vapour: StandardMaterial3D = StandardMaterial3D.new()
	vapour.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vapour.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vapour.vertex_color_use_as_albedo = true
	puff.material = vapour
	steam.draw_pass_1 = puff
	steam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mug.add_child(steam)
	steam.position.y = .082
