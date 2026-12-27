extends RefCounted
## The items of the world: every hand prop (weapon, shield, tool, food, drink), every garment and pack, and whatever goods
## a host registers, each a plain record with a weight that comes from what it is made of.
##   const KItems := preload("res://krator/items/kitems.gd")
##   KItems.get_item("sword") -> {id, n (name), kg, mat, cat, kind | slot, hands, stack, pack, glb}
## The records are baked by tools/items_bake.py into data/items/items.json (a model's volume or a garment's area, times
## its material's density: data/items/materials.json). An id the bake does not have weighs the middle of its kind.
## Plain data and pure functions: nothing here touches a node.

const DB_PATH := "res://data/items/items.json"
const MATS_PATH := "res://data/items/materials.json"
## where a thing is worn or held. The garment slots are the character kit's own (KChar.SLOTS, less hair and beard).
const EQUIP_SLOTS: Array[String] = ["head", "torso", "gloves", "legs", "feet", "back", "hand_r", "hand_l"]
const GARMENT_SLOTS: Array[String] = ["head", "torso", "gloves", "legs", "feet", "back"]
## what it takes to wield a thing in the hand: strength a kilogram, one-handed and two-handed. A swung weapon asks most;
## a bow asks for its draw; a rifle is carried, not swung.
const WIELD := {
	"sword": [10.0, 6.5], "scimitar": [10.0, 6.5], "axe": [10.0, 6.5], "mace": [10.0, 6.5], "staff": [8.0, 5.0],
	"spear": [6.5, 4.5], "dagger": [6.0, 6.0], "shield": [3.2, 3.2], "bow": [18.0, 18.0], "crossbow": [4.0, 3.5],
	"rifle": [4.0, 3.0], "pistol": [5.0, 5.0], "tool": [5.0, 3.5], "sling": [4.0, 4.0],
}
const CAT_COLORS := {
	"weapon": Color(0.62, 0.24, 0.20), "shield": Color(0.50, 0.34, 0.20), "tool": Color(0.42, 0.40, 0.34),
	"armour": Color(0.36, 0.42, 0.52), "clothing": Color(0.30, 0.44, 0.40), "pack": Color(0.52, 0.42, 0.22),
	"gear": Color(0.40, 0.36, 0.48), "food": Color(0.36, 0.50, 0.24), "goods": Color(0.50, 0.46, 0.30),
	"arrow": Color(0.44, 0.38, 0.30), "dart": Color(0.44, 0.38, 0.30), "sheath": Color(0.42, 0.32, 0.24),
}

static var _items: Dictionary = {}
static var _defaults: Dictionary = {}
static var _mats: Dictionary = {}
static var _extra: Dictionary = {}          # what hosts registered: goods, furniture, anything not a prop or a garment
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(DB_PATH):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(DB_PATH))
		if doc is Dictionary:
			_items = (doc as Dictionary).get("items", {}) as Dictionary
			_defaults = (doc as Dictionary).get("defaults", {}) as Dictionary
	if FileAccess.file_exists(MATS_PATH):
		var md: Variant = JSON.parse_string(FileAccess.get_file_as_string(MATS_PATH))
		if md is Dictionary:
			_mats = (md as Dictionary).get("materials", {}) as Dictionary


static func count() -> int:
	_load()
	return _items.size() + _extra.size()


static func all_ids() -> Array:
	_load()
	return _items.keys() + _extra.keys()


## the ids whose record has this value under this key ("kind", "sword"; "cat", "pack"; "slot", "torso")
static func ids_where(key: String, value: String) -> Array:
	_load()
	var out: Array = []
	for src: Dictionary in [_items, _extra]:
		for id_v: Variant in src:
			if str((src[id_v] as Dictionary).get(key, "")) == value:
				out.append(id_v)
	return out


static func has_item(id: String) -> bool:
	_load()
	return _items.has(id) or _extra.has(id)


## a host's own things: trade goods by the sack, furniture, a cart. rec: {n, kg, cat, mat?, stack?, haul?, glb?, ...}
static func register(id: String, rec: Dictionary) -> void:
	_load()
	var r := rec.duplicate(true)
	if not r.has("kg") and r.has("volume_m3"):
		r["kg"] = float(r["volume_m3"]) * density(str(r.get("mat", "wood"))) * float(r.get("solid", 1.0))
	_extra[id] = r


## the goods of a KratorItemCatalog-style table ({id: {label, unit_kg, cat, ...}}), as items that stack
static func register_goods(specs: Dictionary) -> void:
	for id_v: Variant in specs:
		var sp: Dictionary = specs[id_v]
		register(str(id_v), {"n": str(sp.get("label", id_v)), "kg": float(sp.get("unit_kg", 1.0)), "cat": "food" if bool(sp.get("food", false)) else "goods",
			"mat": "food" if bool(sp.get("food", false)) else "wood", "stack": int(sp.get("stack", 5)), "goods": true})


static func get_item(id: String) -> Dictionary:
	_load()
	var r: Dictionary = {}
	if _extra.has(id):
		r = (_extra[id] as Dictionary).duplicate()
	elif _items.has(id):
		r = (_items[id] as Dictionary).duplicate()
	else:
		r = {"n": id.capitalize(), "kg": 1.0, "mat": "wood", "cat": "goods", "unknown": true}
	r["id"] = id
	if not r.has("n"):
		r["n"] = id.capitalize()
	return r


static func label(id: String) -> String:
	return str(get_item(id).get("n", id))


static func kg(id: String) -> float:
	return float(get_item(id).get("kg", 1.0))


static func category(id: String) -> String:
	return str(get_item(id).get("cat", "goods"))


static func stack_max(id: String) -> int:
	return maxi(1, int(get_item(id).get("stack", 1)))


static func hands(id: String) -> int:
	return int(get_item(id).get("hands", 1))


static func is_pack(id: String) -> bool:
	return get_item(id).has("pack")


## {slots, reduce, litres} of a pack; {} of anything else
static func pack_spec(id: String) -> Dictionary:
	return get_item(id).get("pack", {}) as Dictionary


static func density(mat: String) -> float:
	_load()
	return float((_mats.get(mat, {}) as Dictionary).get("density", 600.0))


static func material_label(mat: String) -> String:
	_load()
	return str((_mats.get(mat, {}) as Dictionary).get("label", mat.capitalize()))


## the slots a thing may go in: a garment its own; a hand prop a hand (the right first unless it is a left-hand thing);
## nothing else is worn
static func equip_slots(id: String) -> Array[String]:
	var it := get_item(id)
	var out: Array[String] = []
	if it.has("slot") and GARMENT_SLOTS.has(str(it["slot"])):
		out.append(str(it["slot"]))
	elif it.has("kind") and not bool(it.get("goods", false)):
		if str(it.get("hand", "R")) == "L":
			out.append("hand_l")
			out.append("hand_r")
		else:
			out.append("hand_r")
			out.append("hand_l")
	return out


## the strength it takes to wield it in the hand (0: anyone can)
static func wield_need(id: String) -> float:
	var it := get_item(id)
	var kind := str(it.get("kind", ""))
	if not WIELD.has(kind):
		return 0.0
	var row: Array = WIELD[kind]
	return snappedf(float(it.get("kg", 1.0)) * float(row[1] if int(it.get("hands", 1)) == 2 else row[0]), 0.5)


static func color(id: String) -> Color:
	return CAT_COLORS.get(category(id), Color(0.4, 0.4, 0.4)) as Color


## one line for a tooltip: what it is made of, what it weighs, what it asks
static func describe(id: String) -> String:
	var it := get_item(id)
	var lines := PackedStringArray([str(it.get("n", id)), "%s  ·  %s kg" % [material_label(str(it.get("mat", ""))), _kg_text(float(it.get("kg", 0.0)))]])
	var need := wield_need(id)
	if need > 0.0:
		lines.append("%s  ·  strength %d to wield" % ["Two-handed" if int(it.get("hands", 1)) == 2 else "One-handed", int(ceil(need))])
	if it.has("pack"):
		var pk: Dictionary = it["pack"]
		lines.append("Pack: %d places, takes %d %% off what it holds" % [int(pk.get("slots", 0)), int(round(float(pk.get("reduce", 0.0)) * 100.0))])
	if it.has("slot"):
		lines.append("Worn: %s" % str(it["slot"]))
	if str(it.get("say", "")) != "":          # (a host's own thing: a line about it, broken where a tooltip would run on)
		lines.append(str(it["say"]))
	return "\n".join(lines)


static func _kg_text(v: float) -> String:
	return ("%.2f" % v) if v < 1.0 else (("%.1f" % v) if v < 20.0 else str(int(round(v))))
