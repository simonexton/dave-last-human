extends RefCounted

## Relative X, Z and yaw in radians. Flat plateau, with a margin inside the hedge.
const ORIGIN: Vector2 = Vector2(-60,78)
const AREA: Rect2 = Rect2(-66,72,12.45,12.5)
const KEYS: Array[String] = ["tent","table","chair"]
const NAMES: Dictionary = {"tent":"Tent","table":"Folding table","chair":"Deckchair"}
const DEFAULTS: Dictionary = {"tent":[-.88,4.45,PI],"table":[4.7,4,0.0],"chair":[4,1.85,2.75]}
const EXTRA: Dictionary = {
	"tent":[[-4,3.2,PI],[-4,-.6,0.0],[2,4.4,PI],[-1,3.9,PI/2]],
	"table":[[-4,5,0],[-4,-4,0],[1,5,0],[5,5,0],[-4,1,0]],
	"chair":[[-4,4,PI],[-4,-3,0],[4,5,PI],[0,5,PI],[-3,1,0]]}
# Includes the tent entrance, rope ends, chair stand marker and walking margins.
const SPACE: Dictionary = {"tent":Vector3(1.68,2.22,.5),"chair":Vector3(.83,1.32,.39),"table":Vector3(.84,.74,0)}
const VAN: Vector2 = Vector2(-58.64,75.36)


static func centre(row: Array) -> Vector2:
	return ORIGIN+Vector2(row[0],row[1])


static func point(row: Array) -> Vector3:
	var p: Vector2 = centre(row)
	return Vector3(p.x,4,p.y)


static func box(p: Vector2, yaw: float, size: Vector2) -> PackedVector2Array:
	var shape: PackedVector2Array = []
	for sign_pair: Vector2 in [Vector2.ONE,Vector2(-1,1),-Vector2.ONE,Vector2(1,-1)]:
		shape.append(p+(sign_pair*size).rotated(-yaw))
	return shape


static func footprint(key: String, row: Array) -> PackedVector2Array:
	var size: Vector3 = SPACE[key]
	return box(centre(row)+Vector2(0,size.z).rotated(-row[2]),row[2],Vector2(size.x,size.y))


static func overlaps(a: PackedVector2Array,b: PackedVector2Array) -> bool:
	# Separating axes for two oriented rectangles.
	for poly: PackedVector2Array in [a,b]:
		for i: int in 2:
			var edge: Vector2 = poly[i+1]-poly[i]
			var outside: bool = true
			var opposite: bool = true
			for p: Vector2 in (b if poly==a else a):
				var distance: float = (p-poly[i]).dot(edge)
				outside = outside and distance<0
				opposite = opposite and distance>edge.length_squared()
			if outside or opposite:
				return false
	return true


static func problem(key: String,row: Array,gear: Dictionary,dave: Vector2 = Vector2.INF) -> String:
	var rect: PackedVector2Array = footprint(key,row)
	for p: Vector2 in rect:
		if not AREA.has_point(p):
			return "Outside your pitch. Leave room to get in."
		# Southwest diagonal hedge from (-67,83) to (-64,86), plus foliage.
		if p.y-p.x>148.3:
			return "Leave space by the hedge."
	if overlaps(rect,box(VAN+Vector2(.54,.54),-PI/4,Vector2(2.34,3.14))):
		return "Leave the van door and journal clear."
	if overlaps(rect,box(Vector2(-55,73),-.68,Vector2(1.85,3.7))) or overlaps(rect,box(Vector2(-53,75),.8,Vector2(1.06,3.3))):
		return "Keep the track clear."
	if overlaps(rect,box(Vector2(-64,71),0,Vector2(1.48,1.51))):
		return "Too close to the oak."
	for other: String in gear:
		if other!=key and overlaps(rect,footprint(other,gear[other])):
			return "Leave room around the "+str(NAMES[other]).to_lower()+"."
	if dave.is_finite() and overlaps(rect,box(dave,0,Vector2(.21,.21))):
		return "Take a step back."
	return ""


static func complete(gear: Dictionary,dave: Vector2 = Vector2.INF) -> Dictionary:
	# Bounded search over known clear pads, preserving every confirmed transform.
	for key: String in KEYS:
		if gear.has(key):
			continue
		for option: Array in [DEFAULTS[key]]+EXTRA[key]:
			if problem(key,option,gear,dave).is_empty():
				var next: Dictionary = gear.duplicate()
				next[key] = option
				var result: Dictionary = complete(next,dave)
				if not result.is_empty():
					return result
		return {}
	return gear


static func restore(h: Dictionary) -> void:
	var safe: Dictionary = {}
	var stored: Dictionary = h.get("gear",{})
	var required: Array[String] = []
	for key: String in KEYS:
		if not stored.has(key) and not (h.kit and (not h.has("gear") or h[key])):
			continue
		required.append(key)
		var row: Array = stored.get(key,DEFAULTS[key])
		if problem(key,row,safe).is_empty():
			safe[key] = row
	var options: Dictionary = complete(safe)
	if options.is_empty():
		options = DEFAULTS
	h.gear = {}
	for key: String in required:
		h.gear[key] = options[key].duplicate()
