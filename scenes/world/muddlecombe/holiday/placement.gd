extends Node3D

const Plot = preload("plot.gd")
const P = preload("../morning/props.gd")
@onready var pitch: Node3D = get_parent()
@onready var camp: Node3D = pitch.camp
@onready var player: CharacterBody3D = Adventure.player
@onready var ray: InteractionRay = Adventure.tools.ray
@onready var hud: InspectionHud = camp.hud
var active: String = ""
var angle: float
var row: Array = []
var preview: Node3D
var material: StandardMaterial3D
var feedback: Label
var secondary: Label
var reason: String


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	secondary = Label.new()
	secondary.add_theme_font_size_override("font_size",17)
	secondary.hide()
	hud.primary.get_parent().add_child(secondary)
	feedback = Label.new()
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.add_theme_font_size_override("font_size",21)
	feedback.add_theme_color_override("font_outline_color",Color("20372e"))
	feedback.add_theme_constant_override("outline_size",7)
	feedback.hide()
	hud.layout.add_child(feedback)
	set_process(false)


func player_point() -> Vector2:
	return Vector2(player.position.x,player.position.z)


func target_key() -> String:
	if ray.suspended or ray.active_repair or ray.seating.active() or camp.game.busy or not is_instance_valid(ray._target):
		return ""
	return ray._target.get_meta("camp_item","")


func _physics_process(_delta: float) -> void:
	if get_tree().paused or not active.is_empty():
		return
	var key: String = target_key()
	secondary.visible = not key.is_empty() and not ray._prompt.is_empty()
	if secondary.visible:
		secondary.text = "Right click   ·   Move "+str(Plot.NAMES[key]).to_lower()


func _input(event: InputEvent) -> void:
	if get_tree().paused:
		if pitch.panel and event.is_action_pressed("exit_repair"):
			get_viewport().set_input_as_handled()
			pitch.close()
		return
	if not event.is_pressed() or event.is_echo() or Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
		return
	if active.is_empty():
		if event.is_action_pressed("exit_repair") and target_key()!="" and ray._aim()==ray._target:
			get_viewport().set_input_as_handled()
			start(target_key())
		return
	if event.is_action_pressed("exit_repair") or event.is_action_pressed("ui_cancel"):
		cancel()
	elif event.is_action_pressed("next_tool") or event.is_action_pressed("previous_tool"):
		angle = wrapf(angle+deg_to_rad(15 if event.is_action_pressed("next_tool") else -15),-PI,PI)
	elif event.is_action_pressed("primary_interact"):
		if not ray.suspended and not player.get_node("CameraPivot").transitioning:
			update_preview()
			confirm()
	elif not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()


func start(key: String) -> void:
	if active!="" or camp.game.busy or ray.seating.active() or ray.active_repair or not pitch.h.pitch or SceneFade.busy:
		return
	active = key
	angle = pitch.h.gear[key][2] if pitch.h.gear.has(key) else wrapf(player.rotation.y+PI,-PI,PI)
	ray.placing = true
	secondary.hide()
	preview = Node3D.new()
	add_child(preview)
	material = StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var model: Node3D = {"tent":pitch.tent,"chair":camp.chair,"table":pitch.table}[key]
	for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		if key=="tent" and pitch.tent.parts[0].is_ancestor_of(mesh):
			continue
		var copy: MeshInstance3D = MeshInstance3D.new()
		copy.mesh = mesh.mesh
		copy.transform = model.global_transform.affine_inverse()*mesh.global_transform
		copy.material_override = material
		copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		preview.add_child(copy)
	var size: Vector3 = Plot.SPACE[key]
	for sign_x: float in [-1.,1.]:
		P.box(preview,Vector3(sign_x*size.x,.052,size.z),Vector3(.035,.025,2*size.y),"fbefbb")
		P.box(preview,Vector3(0,.052,size.z+sign_x*size.y),Vector3(2*size.x,.025,.035),"fbefbb")
		if key!="table":
			P.tube(preview,Vector3(sign_x*.25,.083,size.z+size.y-.4),Vector3(0,.083,size.z+size.y-.14),.04,"ffda79")
	var area: Rect2 = Plot.AREA
	for corner: Vector2 in [area.position,area.end]:
		P.box(self,Vector3(corner.x,4.055,area.get_center().y),Vector3(.036,.03,area.size.y),"f7dfa0")
		P.box(self,Vector3(area.get_center().x,4.055,corner.y),Vector3(area.size.x,.03,.036),"f7dfa0")
	feedback.show()
	set_process(true)
	update_preview()


func _process(_delta: float) -> void:
	if not get_tree().paused:
		if SceneFade.busy or camp.game.busy:
			cancel()
			return
		update_preview()


func update_preview() -> void:
	var camera: Camera3D = ray.camera
	var forward: Vector3 = -camera.global_basis.z
	var origin: Vector3 = camera.global_position
	var look: Vector2 = Vector2(forward.x,forward.z).normalized()
	var distance: float = (origin.y-4.)*Vector2(forward.x,forward.z).length()/maxf(.01,-forward.y)
	distance += (Vector2(origin.x,origin.z)-player_point()).dot(look)
	var point: Vector2 = player_point()+look*clampf(distance,3.4 if active=="tent" else 1.95,5.9)
	row = [point.x-Plot.ORIGIN.x,point.y-Plot.ORIGIN.y,angle]
	preview.position = Plot.point(row)
	preview.position.y = Adventure.world.get_node("Village/Field").elevation(point)+.02
	preview.rotation.y = angle
	reason = validate(row)
	material.albedo_color = Color(.46,.83,.61,.42) if reason=="" else Color(.99,.61,.24,.43)
	feedback.text = "Placing %s   ·   %s\nWheel   Rotate     •     Left click   Place     •     Right click / Esc   Cancel"%[Plot.NAMES[active],"Ready to place" if reason=="" else reason]
	feedback.reset_size()
	feedback.position = Vector2((hud.layout.size.x-feedback.size.x)*.5,hud.layout.size.y-218)


func validate(candidate: Array) -> String:
	if not Plot.AREA.grow(.8).has_point(player_point()):
		return "Walk onto pitch seven."
	var issue: String = Plot.problem(active,candidate,pitch.h.gear,player_point())
	if not issue.is_empty():
		return issue
	var plan: Dictionary = pitch.h.gear.duplicate()
	plan[active] = candidate
	if Plot.complete(plan).is_empty():
		return "Leave room for the remaining gear."
	return ""


func confirm() -> void:
	if active=="" or not validate(row).is_empty():
		return
	pitch.h.gear[active] = row.duplicate()
	pitch.h.kit = true
	cancel()
	pitch.refresh()
	if camp.day:
		camp.update()
	else:
		Adventure.request_save()


func cancel() -> void:
	for child: Node in get_children():
		child.queue_free()
	active = ""
	ray.placing = false
	feedback.hide()
	set_process(false)
