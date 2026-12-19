extends RefCounted

## Only slot numbers supplied by the application can become filenames.
const VERSION: int = 5
const MORNING: Dictionary = {"bucket":0, "patch":0.0, "kettle":0}
const TOOLS: Array[String] = ["adjustable_spanner","feather_duster","duct_tape","digestive_biscuit"]
const SLOTS: Array[String] = ["manual/1","manual/2","manual/3","autosave/1","autosave/2","autosave/3"]
const CHECKS: Array[String] = ["checkpoints/1","checkpoints/2","checkpoints/3","checkpoints/4","checkpoints/5","checkpoints/6"]
const BROKEN: String = "This entry is damaged. Your current progress is safe."
const NEWER: String = "This entry needs a different version of the game."
const WRITE_ERROR: String = "Couldn’t save. Please check free space and try again."
var root: String = "user://saves/"
var error: String = ""
var recovered: bool = false
var writing: bool = false
var _last_time: float = 0.0


func path(slot: String) -> String:
	assert(slot in SLOTS or slot in CHECKS)
	return root + slot + ".json"


func exists(slot: String) -> bool:
	for suffix: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path(slot)+suffix):
			return true
	return false


func _number(v: Variant, low: float, high: float, integer: bool = false) -> bool:
	return (v is int or v is float) and is_finite(v) and v >= low and v <= high and (not integer or floorf(v) == v)


func _strings(value: Variant) -> bool:
	if not value is Array or value.size() > 4096:
		return false
	for entry: Variant in value:
		if not entry is String or entry.length() > 256:
			return false
	return true


func valid(d: Dictionary) -> bool:
	if not _number(d.get("version"), VERSION, VERSION) or d.get("world") != "muddlecombe" or d.get("chapter") != "first_morning":
		return false
	for key: String in ["id","save_id","build","location","phase","name","tool","thumbnail"]:
		if not d.get(key) is String or d[key].length() > (80000 if key=="thumbnail" else 96):
			return false
	if d.id.is_empty() or d.save_id.is_empty() or d.location.is_empty() or d.build.is_empty():
		return false
	for key: String in ["created","saved","seconds"]:
		if not _number(d.get(key),0,32503680000.0):
			return false
	for key: String in ["inventory","collected","events","dialogue","clues","objectives","completed"]:
		if not _strings(d.get(key)):
			return false
	if not d.get("holiday") is Dictionary:
		return false
	var h: Dictionary = d.holiday
	if not h.get("village_open") is bool or (h.village_open and h.get("day")!=2):
		return false
	if h.has("gear"):
		if not h.gear is Dictionary or (not h.gear.is_empty() and h.get("kit")!=true):
			return false
		for key: Variant in h.gear:
			if key not in ["tent","chair","table"] or not h.gear[key] is Array or h.gear[key].size()!=3:
				return false
			for coord: Variant in h.gear[key]:
				if not _number(coord,-10000,10000):
					return false
	for flag: String in ["signed","pitch","kit","chair","table","bolt","outside"]:
		if not h.get(flag) is bool:
			return false
	if not _number(h.get("day"),1,2,true) or not _number(h.get("tent"),0,5,true) or not _number(h.get("tea"),0,3,true):
		return false
	if (h.pitch and not h.signed) or (h.kit and not h.pitch) or (h.tea>0 and not h.signed):
		return false
	if (not h.kit and (h.chair or h.table or h.tent>0)) or (h.outside and (not h.table or h.tea!=3)):
		return false
	if h.day==2 and not preload("holiday.gd").ready(h):
		return false
	if not d.get("morning") is Dictionary:
		return false
	var m: Dictionary = d.morning
	if not _number(m.get("bucket"),0,4,true) or not _number(m.get("kettle"),0,4,true) or not _number(m.get("patch"),0,1):
		return false
	if h.day==1 and (m.bucket!=0 or m.kettle!=0 or d.get("inspected")!=false):
		return false
	if (m.bucket<2 and m.patch!=0) or (m.bucket>=3)!=(m.patch==1):
		return false
	if (m.kettle>=2 and m.bucket!=3) or ((m.kettle>=2 or m.bucket==4) and d.get("operated")!=true):
		return false
	if d.inventory != TOOLS or (d.tool != "" and not d.tool in TOOLS and not (d.tool=="bucket" and m.bucket>=2)):
		return false
	for key: String in ["door","operated","inspected","first_person","introduced"]:
		if not d.get(key) is bool:
			return false
	if not d.get("position") is Array or d.position.size()!=3:
		return false
	for n: Variant in d.position:
		if not _number(n,-1e12,1e12):
			return false
	if not _number(d.get("yaw"),-1e7,1e7) or not _number(d.get("pitch"),-1.58,1.58):
		return false
	if not _number(d.get("time"),0,3,true) or not _number(d.get("clean"),0,1) or not _number(d.get("turns"),0,3,true):
		return false
	if not d.inspected and d.clean>0 or d.turns>0 and d.clean!=1 or d.operated and d.turns!=3:
		return false
	if not _number(d.get("nigel"),0,10,true) or (d.nigel>0)!=d.operated or d.introduced and d.nigel<9:
		return false
	if not d.get("observations") is Dictionary or not d.get("extensions") is Dictionary:
		return false
	for key: Variant in d.observations:
		if not key is String or not _number(d.observations[key],0,10000,true):
			return false
	return true


func _read(file: String) -> Dictionary:
	error = BROKEN
	var f: FileAccess = FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()>1048576:
		return {}
	var json: JSON = JSON.new()
	if json.parse(f.get_as_text())!=OK or not json.data is Dictionary:
		return {}
	var d: Dictionary = json.data
	# Prototype entries identified an adventure but not each individual write.
	# Additive upgrades run in memory. Simply opening Load Game never rewrites data.
	if not _number(d.get("version"),0,2147483647,true):
		return {}
	if d.version==1:
		if not d.has("save_id"):
			d.save_id = "legacy-"+JSON.stringify(d).md5_text()
		d.version = 2
	if d.version==2:
		d.morning = MORNING.duplicate()
		d.version = 3
	if d.version==3:
		d.holiday = preload("holiday.gd").morning()
		d.version = 4
	if d.version==4:
		if not d.get("holiday") is Dictionary:
			return {}
		d.holiday.village_open = d.holiday.get("day")==2 and d.get("operated")==true
		d.version = 5
	if d.version!=VERSION:
		error = NEWER
		return {}
	if not valid(d):
		return {}
	error = ""
	_last_time = maxf(_last_time,d.saved)
	return d


func read(slot: String) -> Dictionary:
	recovered = false
	var file: String = path(slot)
	for suffix: String in ["",".bak",".tmp"]:
		if FileAccess.file_exists(file+suffix):
			var d: Dictionary = _read(file+suffix)
			if not d.is_empty() or error==NEWER:
				recovered = suffix!="" and not d.is_empty()
				return d
	error = BROKEN if exists(slot) else "No entry was found here."
	return {}


func latest(slots: Array[String] = SLOTS) -> String:
	var best: String = ""
	var last: float = -1
	for slot: String in slots:
		var d: Dictionary = read(slot)
		if not d.is_empty() and d.saved>last:
			best = slot
			last = d.saved
	return best


func rotation() -> String:
	var oldest: String = ""
	var stamp: float = INF
	for slot: String in SLOTS.slice(3):
		if not exists(slot):
			return slot
		var d: Dictionary = read(slot)
		if not d.is_empty() and d.saved<stamp:
			oldest = slot
			stamp = d.saved
	return oldest


func write(slot: String, data: Dictionary) -> bool:
	if writing or slot.is_empty():
		error = "No writable slot available. Please check your saves."
		return false
	writing = true
	var ok: bool = _write(slot,data.duplicate(true))
	writing = false
	return ok


func _write(slot: String, d: Dictionary) -> bool:
	var file: String = path(slot)
	var old: Dictionary = read(slot)
	if exists(slot) and error==NEWER:
		return false
	d.save_id = str(Time.get_ticks_usec())+"-"+str(randi())
	d.saved = maxf(Time.get_unix_time_from_system(),_last_time+0.001)
	_last_time = d.saved
	error = WRITE_ERROR
	if FileAccess.file_exists(root.trim_suffix("/")):
		return false
	if not valid(d) or DirAccess.make_dir_recursive_absolute(file.get_base_dir())!=OK:
		return false
	# A lone .tmp can be the last surviving valid copy after a power failure.
	if recovered and not old.is_empty() and not _read(file+".tmp").is_empty() and _read(file+".bak").is_empty():
		if DirAccess.rename_absolute(file+".tmp",file+".bak")!=OK:
			error = WRITE_ERROR
			return false
	var temp: String = file+".tmp"
	var f: FileAccess = FileAccess.open(temp,FileAccess.WRITE)
	error = WRITE_ERROR
	if not f:
		return false
	var encoded: String = JSON.stringify(d,"",true,true)
	f.store_string(encoded)
	f.flush()
	var result: Error = f.get_error()
	f.close()
	if result!=OK or FileAccess.get_file_as_string(temp)!=encoded or _read(temp).is_empty():
		error = WRITE_ERROR
		return false
	if not old.is_empty() and not recovered:
		var backup: String = file+".bak.tmp"
		if DirAccess.copy_absolute(file,backup)!=OK or _read(backup).is_empty() or DirAccess.rename_absolute(backup,file+".bak")!=OK:
			error = WRITE_ERROR
			return false
	if DirAccess.rename_absolute(temp,file)!=OK or _read(file).is_empty():
		error = WRITE_ERROR
		return false
	error = ""
	return true


func erase(slot: String) -> bool:
	if writing:
		return false
	for suffix: String in [".bak.tmp",".tmp",".bak",""]:
		var file: String = path(slot)+suffix
		if FileAccess.file_exists(file) and DirAccess.remove_absolute(file)!=OK:
			error = "Couldn’t remove this entry. Please try again."
			return false
	error = ""
	return true


func autosave(snapshot: Dictionary) -> bool:
	return write(rotation(),snapshot)
