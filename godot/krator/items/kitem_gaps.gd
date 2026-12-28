extends RefCounted
## The items with no model of their own (no `glb` in their record, none KItemModels draws): the goods and supplies the
## hosts register as they run, and the model each is pictured by. The Prop Viewer (prop_viewer.gd) bakes their inventory
## pictures from these into data/items/thumbs/<id>.png, which KItemThumbs shows before anything else.
##   const KItemGaps := preload("res://krator/items/kitem_gaps.gd")
##   KItemGaps.register_hosts()          every host's goods into KItems, as the hosts register them
##   KItemGaps.ids()                     the item ids with no model of their own (after register_hosts)
##   KItemGaps.stand_in_path(id)         the glb that pictures it ("" when nothing does: a gap to fill in thumb_models.json)
## The hosts' registrations are mirrored here, record for record: esper.gd (raid takings, esper_<good>),
## battered_port/bp_sim_layer.gd (bp_<good>), skywatch/sw_sim_layer.gd (good:<good>), krator/party/kcaptives.gd (the
## ransom's silver), KCombatUses (field supplies) and KOrigins (an origin's kit). A host that registers a new kind of good
## adds it here too; tests/item_models_test.gd fails on any item left with no picture.

const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KOrigins := preload("res://krator/korigins.gd")
const STAND_INS_PATH := "res://data/items/thumb_models.json"
const TRADE_DIR := "res://data/props/trade"
const ESPER_SIM := "res://esper/es_sim_layer.gd"
const BP_SIM_JSON := "res://data/battered-port/bp-sim.json"
const BP_SIM := "res://battered_port/bp_sim_layer.gd"
const RANSOM_ITEM := "silver"

static var _goods: Dictionary = {}       # item id -> {good, trade}: what the host registered it as
static var _map: Dictionary = {}
static var _map_read := false


static func register_hosts() -> void:
	# esper.gd: a raid's takings, one item a good of the Esper sim
	var es: Variant = load(ESPER_SIM)
	if es != null:
		for g: String in es.GOODS:
			var gid := "esper_%s" % g
			_goods[gid] = {"good": g}
			if not KItems.has_item(gid):
				KItems.register_goods({gid: {"label": g.capitalize(), "unit_kg": 1.0, "food": g in ["grain", "dates", "bread"], "stack": 50}})
	# battered_port/bp_sim_layer.gd _register_goods_as_items
	var bp: Variant = JSON.parse_string(FileAccess.get_file_as_string(BP_SIM_JSON)) if FileAccess.file_exists(BP_SIM_JSON) else null
	var bps: Variant = load(BP_SIM)
	if bp is Dictionary and bps != null:
		var tune: Dictionary = bp
		var all_g: Array = (tune.get("goods", []) as Array).duplicate()
		for g_p: String in bps.PRICE:
			if not all_g.has(g_p):
				all_g.append(g_p)
		var econ: Dictionary = (tune.get("economies", [{}]) as Array)[0] if not (tune.get("economies", []) as Array).is_empty() else {}
		var food: Array = (econ.get("meal", {}) as Dictionary).get("foods", ["sweet_potato", "taro", "fish", "wheat", "rice", "alecap"]) as Array
		var specs := {}
		for g_v: Variant in all_g:
			var g := str(g_v)
			_goods["bp_" + g] = {"good": g}
			specs["bp_" + g] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": food.has(g), "stack": 50}
		KItems.register_goods(specs)
	# skywatch/sw_sim_layer.gd _register_goods_as_items
	for g_v: Variant in SkywatchItemCatalog.ITEM_SPECS:
		var sp: Dictionary = SkywatchItemCatalog.ITEM_SPECS[g_v]
		var g := str(g_v)
		_goods["good:" + g] = {"good": g, "trade": str(sp.get("trade_glb", ""))}
		var rec := {"n": str(sp.get("label", g)), "kg": float(sp.get("unit_kg", 1.0)), "cat": "food" if bool(sp.get("food", false)) else "goods",
			"mat": "food" if bool(sp.get("food", false)) else "wood", "goods": true}
		var glb := "%s/%s.glb" % [TRADE_DIR, str(sp.get("trade_glb", ""))]
		if str(sp.get("trade_glb", "")) != "" and FileAccess.file_exists(glb):
			rec["glb"] = glb
		KItems.register("good:" + g, rec)
	# krator/party/kcaptives.gd: what a ransom is paid in
	_goods[RANSOM_ITEM] = {"good": RANSOM_ITEM}
	if not KItems.has_item(RANSOM_ITEM):
		KItems.register_goods({RANSOM_ITEM: {"label": "Silver", "unit_kg": 0.01, "stack": 2000}})
	KCombatUses.ensure_items()
	KOrigins.ensure_items()


## every item with no model of its own, sorted
static func ids() -> Array:
	var out: Array = []
	for id_v: Variant in KItems.all_ids():
		var id := str(id_v)
		if not KItemThumbs.has_model(id):
			out.append(id)
	out.sort()
	return out


## the good a host registered the item as (its id when it was not a host's good)
static func good_of(id: String) -> String:
	return str((_goods.get(id, {}) as Dictionary).get("good", id))


static func _stand_ins() -> Dictionary:
	if not _map_read:
		_map_read = true
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(STAND_INS_PATH)) if FileAccess.file_exists(STAND_INS_PATH) else null
		_map = raw as Dictionary if raw is Dictionary else {}
	return _map


## a stand-in's name as a file: a trade prop's id, or item:<id> for another item's own model
static func _resolve(name: String) -> String:
	if name == "":
		return ""
	if name.begins_with("item:"):
		var p := KItemThumbs.model_path(name.trim_prefix("item:"))
		return p if p != "" and FileAccess.file_exists(p) else ""
	var t := "%s/%s.glb" % [TRADE_DIR, name]
	if FileAccess.file_exists(t) and not KratorGalleryNav.is_lfs_pointer(t):
		return t
	# a name that is an item's own (a skywatch good's trade_glb that is a hand prop: abacus_ledger, brass_spyglass)
	if KItems.has_item(name):
		var p2 := KItemThumbs.model_path(name)
		return p2 if p2 != "" and FileAccess.file_exists(p2) else ""
	return ""


## what pictures an item that has no model of its own: thumb_models.json by id, then by its good's name; the goods
## map's cargo prop for the good; the trade_glb its host named; an item of the good's own name. "" for none
static func stand_in_path(id: String) -> String:
	var m := _stand_ins()
	var good := good_of(id)
	var tries: Array = [
		str((m.get("items", {}) as Dictionary).get(id, "")),
		str((m.get("goods", {}) as Dictionary).get(good, "")),
		KratorItemCatalog.good_prop_id(good),
		KratorItemCatalog.good_prop_id(good.replace("_", "-")),
		str((_goods.get(id, {}) as Dictionary).get("trade", "")),
		"item:" + good if good != id else "",
	]
	for t: Variant in tries:
		var p := _resolve(str(t))
		if p != "":
			return p
	return ""


## the stand-in's model, a fresh node (null for none)
static func stand_in_model(id: String) -> Node3D:
	var p := stand_in_path(id)
	if p == "":
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(p, st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


## the model the item is pictured by: its own (a glb, or KItemModels'), else its stand-in
static func picture_model(id: String) -> Node3D:
	if KItemThumbs.has_model(id):
		return KItemThumbs.model(id)
	return stand_in_model(id)
