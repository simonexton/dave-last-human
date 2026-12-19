extends RefCounted

## The two kettles are separate story records, with one physical prop.
const START: Dictionary = {"village_open":false,"day":1,"signed":false,"pitch":false,"kit":false,"tent":0,"table":false,"chair":false,"tea":0,"bolt":false,"outside":false}
const RECEPTION: Vector3 = Vector3(-41.68,3,63.98)
const DOOR: Vector3 = Vector3(-57.2,4,76.8)
const BED: Vector3 = Vector3(-59,4,79.1)


static func morning() -> Dictionary:
	var day: Dictionary = START.duplicate()
	day.day = 2
	for key: String in ["signed","pitch","kit","table","chair","outside"]:
		day[key] = true
	day.tent = 5
	day.tea = 3
	return day


static func ready(h: Dictionary) -> bool:
	return h.tent==5 and h.table and h.chair and h.tea==3


static func phase(h: Dictionary) -> String:
	if not h.signed: return "check_in"
	if not h.pitch: return "find_pitch"
	if ready(h): return "ready_for_bed"
	return "first_evening" if h.tea==3 else "setting_up_camp"


static func task(h: Dictionary) -> String:
	if not h.signed: return "Check in with Margaret."
	if not h.pitch: return "Find pitch seven by the yellow van."
	if not h.kit: return "Open the van and get the camping equipment."
	if h.tea==1: return "Fill the kettle by reception."
	if h.tea==2: return "Make tea back at the van."
	if h.has("gear") and h.gear.size()<3: return "Unpack the remaining gear at the van."
	if h.tent<5: return "Finish putting up the tent."
	if not h.table: return "Unfold the camping table."
	if not h.chair: return "Unfold the deckchair."
	if h.tea==0: return "Pick up the kettle for a cup of tea."
	return "Get a good night’s sleep."
