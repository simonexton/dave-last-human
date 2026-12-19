extends RefCounted

static func mesh(parent: Node3D, form: PrimitiveMesh, pos: Vector3, tint: String, metal: float = 0) -> MeshInstance3D:
	var part: MeshInstance3D = MeshInstance3D.new()
	var paint: StandardMaterial3D = StandardMaterial3D.new()
	paint.albedo_color = Color(tint)
	paint.metallic = metal
	paint.roughness = .6
	form.material = paint
	part.mesh = form
	parent.add_child(part)
	part.position = pos
	return part


static func box(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var form: BoxMesh = BoxMesh.new()
	form.size = size
	return mesh(parent,form,pos,tint)


static func tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint: String, metal: float = 0) -> MeshInstance3D:
	var form: CylinderMesh = CylinderMesh.new()
	form.radial_segments = 24
	form.rings = 1
	form.height = a.distance_to(b)
	form.top_radius = radius
	form.bottom_radius = radius
	var part: MeshInstance3D = mesh(parent,form,(a+b)*.5,tint,metal)
	part.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return part


## Bake plain fittings once per rigid assembly. Keep pivots and textured shells separate.
static func combine(parent: Node3D, metallic: float) -> void:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Node in parent.get_children():
		if not part is MeshInstance3D or not part.mesh is PrimitiveMesh:
			continue
		var paint: StandardMaterial3D = part.mesh.material
		if paint.albedo_texture:
			continue
		var arrays: Array = part.mesh.surface_get_arrays(0)
		var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		surface.set_color(paint.albedo_color.srgb_to_linear())
		for index: int in indices:
			surface.set_normal(part.basis*normals[index])
			surface.add_vertex(part.transform*positions[index])
		part.free()
	var finish: StandardMaterial3D = StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.roughness = .6
	finish.metallic = metallic
	surface.set_material(finish)
	surface.index()
	var joint: MeshInstance3D = MeshInstance3D.new()
	joint.mesh = surface.commit()
	parent.add_child(joint)


static func ring(parent: Node3D, height: float, radius: float, wire: float) -> void:
	var form: TorusMesh = TorusMesh.new()
	form.inner_radius = radius-wire
	form.outer_radius = radius+wire
	form.rings = 40
	form.ring_segments = 8
	mesh(parent,form,Vector3.UP*height,"bcc1b9",.48)
