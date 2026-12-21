class_name KTPProps
extends RefCounted
## THE BOUGHT PIECES A FURNISHER MAY PLACE (assets/third-party/props_index.json, written by tools/third_party_props_index.gd from
## pieces.json and props_rules.json): furniture and props, not building fabric. Each entry: key "tp:<set>:<id>", category (bed,
## seat, table, storage, bath, lighting, textile, kitchen, tableware, food, container, market, military, vehicle, machinery,
## plant, decor, rigging, workshop, farm, treasure, music, medical), kind (furniture | prop), foot [x, z] and h in metres, min_y, style, venues, licensed, licence, maker.
##   KTPProps.pick({"category": "seat", "venue": "tavern"})     # the entries that fit, only those that can be drawn here
##   KTPProps.instance("tp:tavern:trn_BarStool")                # the piece, or null (its set absent: a public checkout)
## A licensed piece without the private submodule is left out of pick() and gives null from instance(), with no error:
## a furnisher falls back to the catalog's own pieces. A bought container is drawn as decoration only: it holds nothing
## until data/props/trade/cargo_amounts.json declares it (CARGO.md).

const KTP := preload("res://krator/kthirdparty.gd")
const PATH := "res://assets/third-party/props_index.json"

static var _doc := {}
static var _by_key := {}


static func index() -> Dictionary:
	if _doc.is_empty():
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		_doc = v if v is Dictionary else {"pieces": []}
		for e_v: Variant in (_doc["pieces"] as Array):
			_by_key[str((e_v as Dictionary)["key"])] = e_v
	return _doc


static func entry(key: String) -> Dictionary:
	index()
	return _by_key.get(key, {})


## the piece can be drawn in this checkout (its set public, or licensed with the submodule here)
static func present(key: String) -> bool:
	var e := entry(key)
	return not e.is_empty() and KTP.set_present(str(e["set"]))


## the entries that match every filter given: category, kind, venue, style (each a String or an Array of them), max_foot
## (the larger side in metres), max_h; licensed pieces only when the submodule is here unless include_absent
static func pick(filter := {}) -> Array:
	var out: Array = []
	for e_v: Variant in (index()["pieces"] as Array):
		var e: Dictionary = e_v
		if not filter.get("include_absent", false) and not KTP.set_present(str(e["set"])):
			continue
		if not _one_of(filter.get("category"), [e["category"]]) or not _one_of(filter.get("kind"), [e["kind"]]):
			continue
		if not _one_of(filter.get("venue"), e["venues"]) or not _one_of(filter.get("style"), e["style"]):
			continue
		var foot: Array = e["foot"]
		if filter.has("max_foot") and maxf(float(foot[0]), float(foot[1])) > float(filter["max_foot"]):
			continue
		if filter.has("max_h") and float(e["h"]) > float(filter["max_h"]):
			continue
		out.append(e)
	return out


static func _one_of(want: Variant, have: Array) -> bool:
	if want == null:
		return true
	var w: Array = want if want is Array else [want]
	for x: Variant in w:
		if have.has(x):
			return true
	return false


## the piece as the game draws it (KTP.piece: retextured or its own maps, its collision), or null
static func instance(key: String) -> Node3D:
	var e := entry(key)
	if e.is_empty() or not KTP.set_present(str(e["set"])):
		return null
	var n := KTP.piece(str(e["set"]), str(e["id"]))
	if n != null:
		n.set_meta("krator_prop", key)
	return n
