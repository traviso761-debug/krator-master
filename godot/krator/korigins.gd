extends RefCounted
## The origins a new game starts from (the owner, 2026-12-04): a scenario with a few lines of what it is, where the game
## opens and what the character has. The look (people, ancestry, face, build) is the player's, picked in the creator; the
## origin sets the clothes, the stats and the kit. The records are res://data/origins/origins.json.
##
##   KOrigins.all()                         [origin records], in the file's order
##   KOrigins.get_origin(id)                one, or {}
##   KOrigins.apply_to_preset(preset, id)   the preset in the origin's clothes and stats (a copy; the look kept)
##   KOrigins.fill_inventory(inv, id)       the origin's kit put in a KInventory -> how many found no place
##   KOrigins.gear_lines(id, gender)        the clothes and kit as lines, for the picker
##   KOrigins.ensure_items()                the origins' own items (the white belt) and the supplies, with KItems

const KItems := preload("res://krator/items/kitems.gd")
const PATH := "res://data/origins/origins.json"

static var _doc: Dictionary = {}
static var _items_done := false


static func _load() -> void:
	if not _doc.is_empty():
		return
	if FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_doc = d
	if _doc.is_empty():
		_doc = {"origins": [], "items": {}}


static func all() -> Array:
	_load()
	return (_doc.get("origins", []) as Array).duplicate(true)


static func get_origin(id: String) -> Dictionary:
	for o: Dictionary in all():
		if str(o.get("id", "")) == id:
			return o
	return {}


static func ensure_items() -> void:
	if _items_done:
		return
	_items_done = true
	KCombatUses.ensure_items()
	_load()
	var its: Dictionary = _doc.get("items", {})
	for id_v: Variant in its:
		if not KItems.has_item(str(id_v)):
			KItems.register(str(id_v), its[id_v])


## the preset as the origin starts it: its clothes slot by slot (the body's set), its stats, its subtitle and the origin's
## id; everything else (people, ancestry, skin, hair, face, build, name) as the player made it
static func apply_to_preset(preset: Dictionary, id: String) -> Dictionary:
	var o := get_origin(id)
	var p := preset.duplicate(true)
	if o.is_empty():
		return p
	var gender := "female" if str(p.get("gender", "male")) == "female" else "male"
	var gear: Dictionary = (o.get("gear", {}) as Dictionary).get(gender, {})
	if not gear.is_empty():
		p["outfit"] = gear.duplicate()
	p["stats"] = (o.get("stats", {}) as Dictionary).duplicate()
	p["origin"] = id
	p["subtitle"] = str(o.get("tag", o.get("name", "")))
	p["hold"] = {}
	return p


## the origin's kit into an inventory (about the body first, then a pack if one is worn)
static func fill_inventory(inv: RefCounted, id: String) -> int:
	ensure_items()
	var left := 0
	for it: Array in (get_origin(id).get("items", []) as Array):
		left += int(inv.call("add", str(it[0]), int(it[1])))
	return left


static func gear_lines(id: String, gender: String) -> Array[String]:
	ensure_items()
	var o := get_origin(id)
	var out: Array[String] = []
	var gear: Dictionary = (o.get("gear", {}) as Dictionary).get("female" if gender == "female" else "male", {})
	for slot: String in ["head", "torso", "gloves", "legs", "feet", "back"]:
		var pid := str(gear.get(slot, "-"))
		if pid != "-" and pid != "":
			out.append("Worn (%s): %s" % [slot, KItems.label(pid)])
	for it: Array in (o.get("items", []) as Array):
		out.append("%s%s" % [KItems.label(str(it[0])), "" if int(it[1]) == 1 else " ×%d" % int(it[1])])
	return out
