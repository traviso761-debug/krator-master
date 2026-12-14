extends "res://esper/es_town.gd"
## THEODIGA TODAY'S TOWN ON THE EAST BENCH (the owner, 2026-12-08: A+): settlements/theodiga/world/lay_town.js's records
## (godot/data/theodiga/town-laid.json: src/40-th-town.js's town, the page's design unchanged, set down on the bench in the world
## dam frame) drawn by the laid-town drawer Esper and Erehwon share (esper/es_town.gd): the scrap Xanadu set and the Qiblai kit
## through KratorMultikitCity, a volumetric box a building, the streets as ground strips. Its ground is the bake's own
## (town-ground.bin: the region's height_at sampled in the dam frame with the dam's cut made), so every lot sits where the
## bake seated it. Built under a node in the dam frame (the dam's foot and turn, scale 1): xa_theodiga_mount.gd places it.

const GROUND := "res://data/theodiga/town-ground"
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")


static func _resolve_kit_dir() -> String:
	for d: String in ["res://data/theodiga/kits", "res://data/xanadu-lake/kits", "res://data/kits"]:
		if FileAccess.file_exists("%s/xanadu-scrap.glb.json" % d):
			return d
	return "res://data/kits"


## the town's ground: town-ground.bin, bilinear (the dam frame, y over the foot); `meta` for es_town's tracks (none here)
class TownGround:
	extends RefCounted
	var meta := {}
	var x0 := 0.0
	var z0 := 0.0
	var step := 4.0
	var nx := 0
	var nz := 0
	var h := PackedInt32Array()

	func load_from(base: String) -> bool:
		var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
		if not (J is Dictionary) or not FileAccess.file_exists(base + ".bin"):
			return false
		x0 = float(J["x0"])
		z0 = float(J["z0"])
		step = float(J["step"])
		nx = int(J["nx"])
		nz = int(J["nz"])
		var b := FileAccess.get_file_as_bytes(base + ".bin")
		h.resize(nx * nz)
		for i in range(nx * nz):
			h[i] = b.decode_s16(i * 2)
		return true

	func _at(ix: int, iz: int) -> float:
		return float(h[clampi(iz, 0, nz - 1) * nx + clampi(ix, 0, nx - 1)]) * 0.1

	func height_at(x: float, z: float) -> float:
		var fx := (x - x0) / step
		var fz := (z - z0) / step
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		var tx := fx - ix
		var tz := fz - iz
		return lerpf(lerpf(_at(ix, iz), _at(ix + 1, iz), tx), lerpf(_at(ix, iz + 1), _at(ix + 1, iz + 1), tx), tz)


func _init() -> void:
	data_dir = "res://data/theodiga/"
	laid_file = "town-laid.json"
	default_kit = "xanadu-scrap"
	preload_camel_protos = false
	kit_order = ["xanadu-scrap", "qiblai"]
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func load_data() -> bool:
	if not super.load_data():
		return false
	var g := TownGround.new()
	if not g.load_from(GROUND):
		push_error("xa_theodiga_town: no %s.bin (godot/tools/theodiga_town_ground.gd)" % GROUND)
		return false
	ground = g
	# the kit a lot is drawn from (its key's prefix), and the ways' points as es_town draws them ([x, z]; the bake keeps y too)
	# a variant the pack lacks is drawn as the key's #0 (multikit_city's fallback); named so here, because es_town loads only the
	# prototypes the lots name, and a key no lot asks at #0 would not load its #0 (its lots fell to massing boxes)
	var kdir := _resolve_kit_dir()
	var packs := {}
	for kid: String in kit_order:
		var mpath := "%s/%s.glb.json" % [kdir, kid]
		var M: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath)) if FileAccess.file_exists(mpath) else null
		packs[kid] = (M as Dictionary).get("prototypes", {}) if M is Dictionary else {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		L["kit"] = "qiblai" if str(L["key"]).begins_with("qb_") else "xanadu-scrap"
		if not (packs[L["kit"]] as Dictionary).is_empty() and not (packs[L["kit"]] as Dictionary).has(str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			L["v"] = 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var p2: Array = []
		for p_v: Variant in (w["pts"] as Array):
			p2.append([float(p_v[0]), float(p_v[2])])
		w["pts"] = p2
	return true


func build_buildings(town_root: Node3D) -> void:
	var saved_dir := data_dir
	var kdir := _resolve_kit_dir()
	if kdir.ends_with("/kits"):
		data_dir = kdir.trim_suffix("kits")
	super.build_buildings(town_root)
	data_dir = saved_dir


func build_colliders(parent: Node3D) -> void:
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "TownCollision"
	parent.add_child(body)
	var n := 0
	var hollow_n := 0
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var nr := XaRooms.add_colliders(L, body)
		if nr > 0:
			n += nr
			hollow_n += 1
			continue
		var w := maxf(1.2, float(L.get("w", 8.0)) * 0.9)
		var d := maxf(1.2, float(L.get("d", 8.0)) * 0.9)
		var h := maxf(1.5, float(L.get("h", 6.0)))
		var bs := BoxShape3D.new()
		bs.size = Vector3(w, h, d)
		body.call("queue_shape", bs, Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"]))))
		n += 1
	stats["colliders"] = n
	stats["hollow_lots"] = hollow_n


func build_furniture(parent: Node3D) -> void:
	var recs: Array = []
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		recs.append_array(XaFurnish.plan_lot(L)["records"])
	if recs.is_empty():
		return
	var fz := XaFurnish.new()
	fz.draw(parent, recs, "TownFurniture", false, 58.0)
	stats["furniture_pieces"] = int(fz.stats.get("pieces", 0))


## the town under `parent` (a node in the dam frame): its buildings, their colliders, its interiors, its streets
func build(parent: Node3D) -> void:
	for s_v: Variant in [["buildings", func(): build_buildings(parent)], ["colliders", func(): build_colliders(parent)],
			["furniture", func(): build_furniture(parent)], ["streets", func(): build_streets(parent)]]:
		var t0 := Time.get_ticks_msec()
		((s_v as Array)[1] as Callable).call()
		stats["ms_" + str((s_v as Array)[0])] = Time.get_ticks_msec() - t0


## the census the bake wrote (the page's: people by quarter), for the sim and the tests
func census() -> Dictionary:
	return laid.get("census", {})
