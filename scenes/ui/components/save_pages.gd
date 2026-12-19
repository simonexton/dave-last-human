extends PanelContainer

const Store = preload("res://scripts/saves/save_store.gd")
const INK: Color = Color("174342")
const OCHRE: Color = Color("96511f")
const MONTHS: Array[String] = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
var menu: CanvasLayer
var body: VBoxContainer
var back: Callable
var origin: Callable
var saving: bool
var automatic: bool


func _ready() -> void:
	theme_type_variation = &"Paper"
	hide()


func page(title: String, previous: Callable) -> void:
	if body:
		remove_child(body)
		body.queue_free()
	back = previous
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	add_child(body)
	show()
	remove_theme_stylebox_override("panel")
	if not title.is_empty():
		label(body,title,29).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func row(parent: Node) -> HBoxContainer:
	var box: HBoxContainer = HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation",13)
	parent.add_child(box)
	return box


func label(parent: Node, line: String, points: int = 17, colour:Color = INK) -> Label:
	var item: Label = Label.new()
	item.text = line
	item.add_theme_font_size_override("font_size",points+int(Preferences.values["size"])-1)
	item.add_theme_color_override("font_color",colour)
	parent.add_child(item)
	return item


func button(parent: Node, title: String, action: Callable, style: StringName = &"Pine", width: float = 128) -> Button:
	var b: Button = DaveButton.make(title,style,Vector2(width,40),action)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b


func ask(title: String, detail: String, action: String, yes: Callable, no: Callable) -> void:
	page(title,no)
	var note: Label = label(body,detail,18)
	note.custom_minimum_size.x = 470
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var buttons: HBoxContainer = row(body)
	button(buttons,"Cancel",no,&"Choice").grab_focus()
	button(buttons,action,yes,&"Pine",155)


func slots(write: bool, autos: bool, previous: Callable, note: String = "") -> void:
	saving = write
	automatic = autos
	origin = previous
	page("Save Game" if write else "Load Game",previous)
	if not write:
		var tabs: HBoxContainer = row(body)
		button(tabs,"Manual saves",slots.bind(false,false,origin),&"Choice" if autos else &"Play",190)
		button(tabs,"Autosaves",slots.bind(false,true,origin),&"Play" if autos else &"Choice",190)
	var latest: String = Adventure.store.latest()
	var first: Button
	for n: int in 3:
		var slot: String = Store.SLOTS[n+(3 if autos else 0)]
		var d: Dictionary = Adventure.store.read(slot)
		var taken: bool = Adventure.store.exists(slot)
		var panel: PanelContainer = PanelContainer.new()
		var tint: StyleBoxFlat = StyleBoxFlat.new()
		tint.bg_color = Color("ffe8ae" if latest==slot else "f4e5c8")
		tint.set_corner_radius_all(13)
		tint.set_content_margin_all(9)
		panel.add_theme_stylebox_override("panel",tint)
		body.add_child(panel)
		var line: HBoxContainer = row(panel)
		var view: TextureRect = TextureRect.new()
		view.custom_minimum_size = Vector2(128,72)
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		if not d.is_empty() and d.thumbnail.length()==46656:
			var pixels: PackedByteArray = Marshalls.base64_to_raw(d.thumbnail)
			if pixels.size()==34992:
				view.texture = ImageTexture.create_from_image(Image.create_from_data(144,81,false,Image.FORMAT_RGB8,pixels))
		if not view.texture:
			view.draw.connect(_sketch.bind(view,d.is_empty()))
		line.add_child(view)
		var words: VBoxContainer = VBoxContainer.new()
		words.custom_minimum_size.x = 326
		line.add_child(words)
		var prefix: String = ("Autosave " if autos else "Slot ")+str(n+1)
		if latest==slot:
			prefix+="    •    Latest"
		if Adventure.store.recovered:
			prefix+="    •    Backup"
		label(words,prefix,14,OCHRE)
		if d.is_empty():
			label(words,"Empty save slot" if not taken else ("Different game version" if Adventure.store.error==Store.NEWER else "Damaged entry"),18)
		else:
			label(words,"Prologue  ·  A Few Days Away" if d.holiday.day==1 else "Chapter One  ·  The First Morning",17)
			label(words,d.location,16)
			label(words,stamp(d),14)
		var use: Button = button(line,"Save" if write else "Load",choose.bind(slot),&"Pine",90)
		use.disabled = (not write and d.is_empty()) or (taken and Adventure.store.error==Store.NEWER)
		if not first and not use.disabled:
			first = use
		var remove: Button = button(line,"Delete",ask.bind("Delete this entry?",prefix+" and its backup will be removed permanently.","Delete",erase.bind(slot),refresh),&"Choice",94)
		remove.disabled = not taken
	var bottom: HBoxContainer = row(body)
	if note!="":
		label(bottom,note,15,OCHRE)
	var close: Button = button(bottom,"Back",previous,&"Choice")
	(first if first else close).grab_focus()


func stamp(d: Dictionary) -> String:
	var local: Dictionary = Time.get_datetime_dict_from_unix_time(int(d.saved)+int(Time.get_time_zone_from_system().bias)*60)
	var s: int = int(d.seconds)
	return "%d %s %d  %02d:%02d    ·    Playtime %02d:%02d:%02d" % [local.day,MONTHS[local.month-1],local.year,local.hour,local.minute,s/3600,s/60%60,s%60]


func refresh(note: String = "") -> void:
	slots(saving,automatic,origin,note)


func choose(slot: String) -> void:
	if saving:
		if Adventure.store.exists(slot):
			ask("Replace this save?","The current entry will become the backup for this slot.","Replace",write_slot.bind(slot),refresh)
		else:
			write_slot(slot)
	elif menu.in_game:
		ask("Load this entry?","You’ll leave your current adventure. Unsaved progress will be lost.","Load",load_slot.bind(slot),refresh)
	else:
		load_slot(slot)


func write_slot(slot: String) -> void:
	refresh("Game saved." if Adventure.save(slot) else Adventure.store.error)


func load_slot(slot: String) -> void:
	if not Adventure.load_slot(slot,menu.screen):
		slots(false,slot.begins_with("auto"),menu._back,Adventure.store.error)


func erase(slot: String) -> void:
	refresh("Entry deleted." if Adventure.store.erase(slot) else Adventure.store.error)


func journal(first: bool = false, section: String = "Today’s notes") -> void:
	var d: Dictionary = Adventure.capture()
	page("",menu.close_journal)
	var leather: StyleBoxFlat = StyleBoxFlat.new()
	leather.bg_color = Color("78422c")
	leather.set_corner_radius_all(22)
	leather.set_content_margin_all(15)
	leather.shadow_size = 12
	leather.shadow_offset = Vector2(2,6)
	add_theme_stylebox_override("panel",leather)
	var spread: HBoxContainer = row(body)
	spread.add_theme_constant_override("separation",3)
	var left: VBoxContainer = _paper(spread,300,true)
	var right: VBoxContainer = _paper(spread,405,false)
	left.draw.connect(_bookmark.bind(left))
	label(left,"DAVE’S",17,OCHRE)
	label(left,"Travel journal",29,Color("623522"))
	left.add_child(HSeparator.new())
	var sections: Array[String] = ["Today’s notes"]
	if d.holiday.day==1 or "slept" in d.events:
		sections.append("A Few Days Away")
	if d.inspected:
		sections.append("Things to fix")
	if not d.clues.is_empty():
		sections.append("Curious things")
	if d.nigel==10:
		sections.append("Memories")
	for title: String in sections:
		var tab: Button = button(left,title,journal.bind(false,title),&"Pine" if title==section else &"Choice",212)
		if title==section:
			tab.grab_focus()
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(spacer)
	button(left,"Write in journal",slots.bind(true,false,journal.bind(false,section)),&"Play")
	button(left,"Close",menu.close_journal,&"Choice")
	label(right,"PROLOGUE    /    A FEW DAYS AWAY" if d.holiday.day==1 or section=="A Few Days Away" else "CHAPTER ONE    /    THE FIRST MORNING",14,OCHRE)
	label(right,section,27,Color("623522"))
	right.add_child(HSeparator.new())
	match section:
		"A Few Days Away":
			if d.holiday.signed:
				_note(right,"Made it to Somerset. Pitch seven. No excessive noise after ten.")
			if d.holiday.pitch:
				_note(right,"Must remember how this tent works.")
			if "Barry" in d.events:
				_note(right,"Met Barry. Knows a great deal about tent pegs.")
			if "Jean" in d.events:
				_note(right,"Jean seems considerably more relaxed about tent pegs.")
			if d.holiday.bolt:
				_note(right,"Sorted Barry’s loose awning bolt.")
			if Adventure.Holiday.ready(d.holiday):
				_note(right,"Tent up. Tea made. Nothing to do. Perfect.")
		"Today’s notes" when d.holiday.day==1:
			_note(right,Adventure.Holiday.task(d.holiday),OCHRE)
			if d.holiday.pitch:
				_note(right,"Things to do before I can sit down")
				var tasks: Dictionary = {"Put up the tent":d.holiday.tent==5,"Unfold the table":d.holiday.table,"Unfold the deckchair":d.holiday.chair,"Make tea":d.holiday.tea==3}
				for job: String in tasks:
					_note(right,("Done   " if tasks[job] else "•   ")+job)
		"Today’s notes":
			if first:
				_note(right,"“Suppose I should write some of this down.”",OCHRE)
			_note(right,Adventure.objective(d),OCHRE)
			if d.morning.kettle==4:
				_note(right,"Tea made. Pump fixed. Someone on the radio has just asked if anyone can fix the pump. That’s odd.")
			elif d.morning.kettle>=2:
				_note(right,"At last. Water in the kettle.")
			elif d.morning.kettle==1:
				_note(right,"First job of the day. Find some water. Apparently tea requires it.")
			if d.morning.bucket==4:
				_note(right,"One full bucket. Tape’s holding.")
			elif d.morning.bucket>=3:
				_note(right,"Patched up the old bucket.")
			elif d.morning.bucket:
				_note(right,"Found a bucket. Unfortunately, somebody’s fitted it with a drainage hole.")
			if "notice" in d.events:
				_note(right,"Water’s off at the campsite. The notice says to use the pump on the Green.")
			elif "tap" in d.events:
				_note(right,"Water’s off. Worked perfectly well yesterday.")
			if d.nigel==10:
				_note(right,"Fixed the pump. Seem to have acquired a duck.")
			elif d.operated:
				_note(right,"Running water again. Something’s stirring by the trough.")
			elif "green" in d.events:
				_note(right,"Found the Village Green.")
		"Things to fix":
			_note(right,"Village pump",OCHRE)
			_note(right,"Clear the cobwebs  ·  %d%%" % int(d.clean*100))
			if d.clean==1:
				_note(right,"Tighten the bolt  ·  %d of 3 turns" % d.turns)
			if d.turns==3:
				_note(right,"All fixed. That ought to hold.")
		"Curious things":
			for clue: String in d.clues:
				_note(right,clue)
		"Memories":
			_note(right,"First visitor to the newly repaired pump. A duck. Didn’t say much.")

	var drawing: Control = Control.new()
	drawing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	drawing.custom_minimum_size.y = 65
	right.add_child(drawing)
	drawing.draw.connect(_sketch.bind(drawing,false))


func _bookmark(area: Control) -> void:
	var x: float = area.size.x-26
	area.draw_colored_polygon(PackedVector2Array([Vector2(x-11,-25),Vector2(x+11,-25),Vector2(x+11,34),Vector2(x,25),Vector2(x-11,34)]),Color("ab422e"))
	area.draw_circle(Vector2(x,5),5,Color("f4ce72"),true,-1,true)


func _sketch(area: Control, empty: bool) -> void:
	# Repeat the sunrise motif from Dave’s mug on paper and unphotographed entries.
	area.draw_set_transform(Vector2(area.size.x/2,area.size.y-10))
	var pine: Color = Color("386154")
	var amber: Color = Color("d78932")
	if empty:
		pine.a = 0.45
		amber.a = 0.52
	var sun: Vector2 = Vector2(3,-22)
	area.draw_arc(sun,13,PI,TAU,24,amber,2.5,true)
	for k: int in 9:
		var dir: Vector2 = Vector2.from_angle(PI+k*PI/8)
		area.draw_line(sun+dir*17,sun+dir*(21+k%2*3),amber,1.6,true)
	var hills: PackedVector2Array = []
	for x: int in range(-52,53,2):
		hills.append(Vector2(x,-12+cos(x*.06)*6+sin(x*.1)*2))
	area.draw_polyline(hills,pine,2.2,true)
	area.draw_polyline(PackedVector2Array([Vector2(-47,-7),Vector2(-18,-2),Vector2(6,-7),Vector2(33,-8),Vector2(49,-4)]),pine,1.6,true)
	area.draw_line(Vector2(-22,2),Vector2(27,1),amber,1.5,true)


func _paper(parent: Node, width: int, left: bool) -> VBoxContainer:
	var sheet: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("f6e4bc" if left else "fff2d4")
	style.set_content_margin_all(24)
	style.set_corner_radius_all(10)
	style.border_width_bottom = 5
	style.border_color = Color("d2ab78")
	sheet.add_theme_stylebox_override("panel",style)
	sheet.custom_minimum_size = Vector2(width,430)
	parent.add_child(sheet)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	sheet.add_child(column)
	return column


func _note(parent: Node, line: String, colour: Color = INK) -> void:
	var paragraph: Label = label(parent,line,19,colour)
	paragraph.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paragraph.custom_minimum_size.x = 340
