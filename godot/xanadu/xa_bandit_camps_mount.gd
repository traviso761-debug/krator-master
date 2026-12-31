extends RefCounted
## GREATER XANADU OUTLAW & BANDIT CAMPS MOUNT (res://xanadu/xa_bandit_camps_mount.gd).
## Places all remaining owner-pinned Greater Xanadu bandit HQs and sub-camps on `xanadu-drawn` with:
##   1. Real faction kit architecture (`tungang` + `fellbands` for BF-08 Fellgangs' 10 camps from `fellfires.json`,
##      `xanadu-bandits` for BF-11 The Black Ninth, `dust-devils` for BF-12 Summer & Winter HQs, `lizardmen` for BF-13 Goldclaws),
##   2. Openable doors (`KratorKitDoors`), interior lights (`KitLighting`), and `IndoorSplit` exterior/windowed/windowless staging,
##   3. Hollow walk-in `XaShapeBody` wall & floor colliders leaving every doorway open,
##   4. Full 3D interior furnishings (`XaFurnish`) inside every building and tent's `lighting.interiorBox`.
## Also provides static `build_camp_kit_lots()` shared with `xa_placed_sites_mount.gd` so BF-05 Salt-Thirsters,
## BF-06 Glass-Eaters, BF-07 Tin-Skulls, and Stalker Gate wayhouses get full walk-in furnished interiors too.

const KWorkers := preload("res://krator/kworkers.gd")
const KRand := preload("res://tests/rand/krand.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const EsperSimLayer := preload("res://esper/es_sim_layer.gd")

const FELLFIRES_PATH := "res://data/fellgangs/fellfires.json"
const MANIFEST_PATH := "res://data/kits/kits-manifest.json"
const KIT_DIR := "res://data/kits"
const KEEP_BIN := 4.0
const CAMP_MOUNT_R := 1650.0
const CAMP_DROP_R := 2450.0

## Exact scale-model forward-mapped drawn sphere metres [dx, dz] (from tools/scale-model/MAP-LOG.md edits 55 & 57 + fellfires.json)
const FELLFIRE_DRAWN := {
	"fb-kraghoul": [-287290.8, -65897.1],
	"fb-skalphorn": [-285788.3, -70436.9],
	"fb-wildcat": [-281656.0, -75119.6],
	"fb-kraghoul:herd-trail": [-290891.2, -66008.8],
	"fb-kraghoul:sunstep-drove": [-277887.2, -70254.5],
	"fb-skalphorn:hall-road": [-286488.4, -70434.7],
	"fb-skalphorn:kopa-rim": [-283885.5, -71078.6],
	"fb-wildcat:chimes-stair": [-280719.2, -78095.9],
	"fb-wildcat:nulab-rim": [-280449.8, -82429.4],
	"fb-wildcat:sledge-road": [-280747.7, -75765.3],
}

const EXTRA_BANDIT_HQS := [
	{
		"key": "BF-11",
		"kind": "outlaw_hq",
		"name": "The Black Ninth · Dry Hollow",
		"short": "The Black Ninth",
		"band": "BF-11 The Black Ninth",
		"culture": "xanadu",
		"drawn": [-216102.0, -61621.7],
		"pad_r": 42.0,
		"station": ["bdt_xb_backward_wheel_court_rig", Vector2(0.0, -5.5), 0.0],
		"lots": [
			{"kit": "xanadu-bandits", "key": "xa_xb_ninth", "v": 0, "slot": "boss", "x": 0.0, "z": -23.0, "ry": 0.0},
			{"kit": "xanadu-bandits", "key": "xa_xb_dojo", "v": 0, "slot": "hall", "x": -24.0, "z": -4.0, "ry": PI * 0.5},
			{"kit": "xanadu-bandits", "key": "xa_xb_sworn", "v": 3, "slot": "sworn", "x": 22.0, "z": -12.0, "ry": -PI * 0.5},
			{"kit": "xanadu-bandits", "key": "xa_xb_sworn", "v": 4, "slot": "sworn", "x": 22.0, "z": 6.0, "ry": -PI * 0.5},
			{"kit": "xanadu-bandits", "key": "xa_xb_raider", "v": 0, "slot": "raider", "x": -18.0, "z": 19.0, "ry": PI * 0.85},
			{"kit": "xanadu-bandits", "key": "xa_xb_raider", "v": 1, "slot": "raider", "x": 16.0, "z": 21.0, "ry": -PI * 0.82},
			{"kit": "xanadu-bandits", "key": "xb_forge", "v": 0, "slot": "forge", "x": -13.0, "z": -22.0, "ry": 0.25},
			{"kit": "xanadu-bandits", "key": "xb_cages", "v": 0, "slot": "cages", "x": 14.0, "z": -23.0, "ry": -0.22},
			{"kit": "xanadu-bandits", "key": "xb_gate", "v": 0, "slot": "gate", "x": 0.0, "z": 31.0, "ry": 0.0},
		],
	},
	{
		"key": "BF-12.summer",
		"kind": "outlaw_hq",
		"name": "The Dust-Devils · Crow's Table",
		"short": "Crow's Table (Dust-Devils)",
		"band": "BF-12 The Dust-Devils",
		"culture": "dust-devils",
		"drawn": [-200977.0, -120057.5],
		"pad_r": 32.0,
		"station": ["bdt_ddv_hand_rock_council_rig", Vector2(0.0, -4.5), 0.0],
		"lots": [
			{"kit": "dust-devils", "key": "ddv-blacktent", "v": 0, "slot": "boss", "x": 0.0, "z": -18.0, "ry": 0.0},
			{"kit": "dust-devils", "key": "ddv-lodge", "v": 0, "slot": "sworn", "x": -15.0, "z": -11.0, "ry": 0.85},
			{"kit": "dust-devils", "key": "ddv-ramada", "v": 0, "slot": "hall", "x": 15.0, "z": -10.0, "ry": -0.85},
			{"kit": "dust-devils", "key": "ddv-wickiup", "v": 0, "slot": "raider", "x": -18.0, "z": 4.0, "ry": 1.45},
			{"kit": "dust-devils", "key": "ddv-wickiup", "v": 1, "slot": "raider", "x": 18.0, "z": 5.0, "ry": -1.45},
			{"kit": "dust-devils", "key": "ddv-forge", "v": 0, "slot": "forge", "x": -12.0, "z": 16.0, "ry": 2.35},
			{"kit": "dust-devils", "key": "ddv-trade", "v": 0, "slot": "store", "x": 12.0, "z": 16.0, "ry": -2.35},
			{"kit": "dust-devils", "key": "ddv-handrock", "v": 0, "slot": "shrine", "x": 0.0, "z": -10.5, "ry": 0.0},
			{"kit": "dust-devils", "key": "ddv-breastwork", "v": 0, "slot": "gate", "x": 0.0, "z": 24.0, "ry": 0.0},
		],
	},
	{
		"key": "BF-12.winter",
		"kind": "outlaw_hq",
		"name": "The Dust-Devils · The Thorn",
		"short": "The Thorn (Dust-Devils)",
		"band": "BF-12 The Dust-Devils",
		"culture": "dust-devils",
		"drawn": [-210742.8, -113566.3],
		"pad_r": 32.0,
		"station": ["bdt_ddv_hand_rock_council_rig", Vector2(0.0, -4.5), 0.3],
		"lots": [
			{"kit": "dust-devils", "key": "ddv-blacktent", "v": 1, "slot": "boss", "x": 0.0, "z": -17.5, "ry": 0.0},
			{"kit": "dust-devils", "key": "ddv-lodge", "v": 1, "slot": "sworn", "x": 15.5, "z": -10.5, "ry": -0.9},
			{"kit": "dust-devils", "key": "ddv-shelter", "v": 0, "slot": "raider", "x": -15.5, "z": -10.0, "ry": 0.9},
			{"kit": "dust-devils", "key": "ddv-wickiup", "v": 0, "slot": "raider", "x": -17.5, "z": 5.5, "ry": 1.55},
			{"kit": "dust-devils", "key": "ddv-wickiup", "v": 1, "slot": "raider", "x": 17.5, "z": 5.5, "ry": -1.55},
			{"kit": "dust-devils", "key": "ddv-forge", "v": 1, "slot": "forge", "x": 11.5, "z": 16.5, "ry": -2.4},
			{"kit": "dust-devils", "key": "ddv-trade", "v": 1, "slot": "store", "x": -11.5, "z": 16.5, "ry": 2.4},
			{"kit": "tents", "key": "tn-black-m", "v": 0, "slot": "raider", "x": 0.0, "z": 21.5, "ry": PI},
		],
	},
	{
		"key": "BF-13",
		"kind": "outlaw_hq",
		"name": "The Goldclaws · The Coil",
		"short": "The Goldclaws",
		"band": "BF-13 The Goldclaws",
		"culture": "lizardmen",
		"drawn": [-226546.7, -53222.1],
		"pad_r": 38.0,
		"station": ["bdt_lf_tally_bone_weigh_court_rig", Vector2(0.0, -5.0), 0.0],
		"lots": [
			{"kit": "lizardmen", "key": "lz-longhouse", "v": 0, "slot": "boss", "x": 0.0, "z": -21.0, "ry": 0.0},
			{"kit": "lizardmen", "key": "lz-lodge", "v": 0, "slot": "sworn", "x": -21.0, "z": -3.0, "ry": PI * 0.5},
			{"kit": "lizardmen", "key": "lz-lodge", "v": 1, "slot": "sworn", "x": 21.0, "z": -3.0, "ry": -PI * 0.5},
			{"kit": "lizardmen", "key": "lz-makers", "v": 0, "slot": "forge", "x": -15.0, "z": 16.0, "ry": 2.35},
			{"kit": "lizardmen", "key": "lz-makers", "v": 1, "slot": "store", "x": 15.0, "z": 16.0, "ry": -2.35},
			{"kit": "lizardmen", "key": "lz-tower", "v": 0, "slot": "watch", "x": 0.0, "z": 25.0, "ry": PI},
		],
	},
]

# Interior room programs using preloaded XaFurnish catalog props
const OUTLAW_CHIEF_ROOM := [
	["xanadu_court_carpet", 0.5, 0.5, 0],
	["xanadu_court_hearth", 0.5, 0.0, 0],
	["xanadu_court_low_table", 0.5, 0.48, 0],
	["xanadu_court_floor_cushions", 0.28, 0.58, 1],
	["xanadu_court_floor_cushions", 0.72, 0.58, 3],
	["xanadu_court_dowry_chest", 1.0, 0.25, 3],
	["xanadu_trade_weapon_rack", 0.0, 0.25, 1],
	["xanadu_trade_barrel", 1.0, 0.82, 3],
	["xanadu_court_lamp", 0.15, 0.85, 0],
]
const OUTLAW_FORGE_ROOM := [
	["xanadu_trade_forge", 0.5, 0.0, 0],
	["xanadu_trade_anvil", 0.5, 0.46, 0],
	["xanadu_trade_trough", 0.15, 0.42, 1],
	["xanadu_trade_grindstone", 0.85, 0.50, 3],
	["xanadu_trade_weapon_rack", 1.0, 0.18, 3],
	["xanadu_common_tool_rack", 0.0, 0.78, 1],
]
const OUTLAW_STORE_ROOM := [
	["xanadu_common_wall_shelves", 0.5, 0.0, 0],
	["xanadu_trade_barrel", 0.15, 0.20, 1],
	["xanadu_trade_barrel", 0.85, 0.20, 3],
	["xanadu_common_chest", 0.0, 0.62, 1],
	["xanadu_common_store", 1.0, 0.62, 3],
	["xanadu_works_weigh_scale", 0.5, 0.52, 0],
	["xanadu_common_lamp", 0.85, 0.85, 0],
]
const OUTLAW_RAIDER_ROOM := [
	["xanadu_common_rug", 0.5, 0.52, 0],
	["xanadu_common_hearth", 0.5, 0.0, 0],
	["xanadu_common_low_table", 0.5, 0.52, 0],
	["xanadu_common_stool", 0.30, 0.58, 1],
	["xanadu_trade_weapon_rack", 0.0, 0.35, 1],
	["xanadu_common_chest", 1.0, 0.35, 3],
	["xanadu_common_store", 1.0, 0.82, 3],
]
const OUTLAW_TENT_ROOM := [
	["xanadu_common_rug", 0.5, 0.50, 0],
	["xanadu_common_chest", 1.0, 0.28, 3],
	["xanadu_trade_weapon_rack", 0.0, 0.28, 1],
	["xanadu_common_stool", 0.5, 0.62, 0],
	["xanadu_common_lamp", 0.18, 0.80, 0],
]

var region: RefCounted = null
var holder: Node3D = null
var boxes: Array = []
var camps: Array = []           # {key, kind, name, short, band, pin, at, pad_r, lots, station, node, city_root, laid, xf, stats}
var cut_records: Array = []
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"camps": 0, "mounted": 0, "dropped": 0, "furniture_pieces": 0}

var _manifest_kits: Dictionary = {}
static var _shared_camp_city: KratorMultikitCity = null
static var _city_mutex := Mutex.new()


static func shared_camp_city() -> KratorMultikitCity:
	_city_mutex.lock()
	if _shared_camp_city == null:
		var c := KratorMultikitCity.new(KIT_DIR, "tents")
		c.keep_arrays = false
		c.lazy_lighting = true
		c.light_full_m = 80.0
		c.light_fade_m = 115.0
		c.lazy_doors = true
		c.door_stream_m = 65.0
		c.split_indoor = true
		c.split_indoor_kits = true
		c.mesh_lods = true
		KratorMultikitCity._ensure_keep_ext()
		_shared_camp_city = c
	var out := _shared_camp_city
	_city_mutex.unlock()
	return out


static func ensure_lots_loaded(city: KratorMultikitCity, lots: Array) -> void:
	_city_mutex.lock()
	var dirty_kits := {}
	var want_kits := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var kid := str(L.get("kit", "tents"))
		var key := str(L.get("key", ""))
		var v := int(L.get("v", 0))
		if key == "":
			continue
		var pk := "%s:%s#%d" % [kid, key, v]
		if not city.only_protos.has(pk):
			city.only_protos[pk] = true
			if city.loaded_kits.has(kid):
				dirty_kits[kid] = true
		want_kits[kid] = true
	for dk: String in dirty_kits.keys():
		city.loaded_kits.erase(dk)
	for wk: String in want_kits.keys():
		city.ensure_kit(wk)
	_city_mutex.unlock()


static func _room_program_for(L: Dictionary) -> Array:
	var key := str(L.get("key", "")).to_lower()
	var slot := str(L.get("slot", "")).to_lower()
	if slot in ["forge", "smithy"] or "forge" in key or "smithy" in key or "plateshop" in key or "kiln" in key or "retort" in key or "makers" in key:
		return [OUTLAW_FORGE_ROOM, "", 0]
	if slot in ["vault", "store", "stores", "fence", "cellar"] or "vault" in key or "cellar" in key or "store" in key or "booth" in key or "magazine" in key or "trade" in key or "cistern" in key:
		return [OUTLAW_STORE_ROOM, "", 0]
	if slot in ["boss", "court", "hall"] or "ninth" in key or "court" in key or "chief" in key or "prime" in key or "hero" in key or "longhouse" in key or "dojo" in key or "rich" in key or "marquee" in key or "black-l" in key or "blacktent" in key:
		return [OUTLAW_CHIEF_ROOM, "mid", 3]
	if str(L.get("kit", "")) == "tents" or key.begins_with("tn-") or "wickiup" in key or "wedge" in key or "cone" in key:
		return [OUTLAW_TENT_ROOM, "cot", 2]
	return [OUTLAW_RAIDER_ROOM, "poor", 3]


static func plan_camp_lot_furniture(L: Dictionary) -> Dictionary:
	var res := {"records": [], "beds": [], "dropped": []}
	var kit_nm := str(L.get("kit", "tents"))
	var key := str(L.get("key", ""))
	var v := int(L.get("v", 0))
	if key == "":
		return res
	var lt := XaFurnish.kit_lighting(kit_nm, key, v)
	var ib_raw: Array = (lt.get("interiorBox", []) as Array).duplicate()
	if ib_raw.size() < 6:
		return res
	var dx := float(ib_raw[3]) - float(ib_raw[0])
	var dy := float(ib_raw[4]) - float(ib_raw[1])
	var dz := float(ib_raw[5]) - float(ib_raw[2])
	if dx < 1.65 or dz < 1.35 or dy < 1.45:
		return res
	var ib := ib_raw.duplicate()
	ib[3] = minf(float(ib[3]), float(ib[0]) + 14.0)
	ib[5] = minf(float(ib[5]), float(ib[2]) + 11.0)
	var prog := _room_program_for(L)
	var keep := XaFurnish.door_keepouts(lt, float(ib[1]))
	if keep.is_empty():
		# Guarantee clear central entry walk-in lane when portals aren't listed explicitly
		keep.append([(float(ib[0]) + float(ib[3])) * 0.5, float(ib[5]), 0.75, 0.85])
	var sub := {"records": [], "beds": [], "dropped": []}
	XaFurnish._plan_into(sub, L, ib, keep, prog[0] as Array, str(prog[1]), int(prog[2]))
	var win_room := XaFurnish._is_room_windowed(lt, ib_raw)
	var lobb := [float(ib_raw[0]), float(ib_raw[1]), float(ib_raw[2]), float(ib_raw[3]), float(ib_raw[4]), float(ib_raw[5])]
	var lx := float(L.get("x", 0.0))
	var ly := float(L.get("y", 0.0))
	var lz := float(L.get("z", 0.0))
	var lry := float(L.get("ry", 0.0))
	var lid := "%s@%.1f,%.1f" % [str(L.get("id", key)), lx, lz]
	for r_v: Variant in (sub["records"] as Array):
		var r: Dictionary = r_v
		if not XaFurnish._inside_box(r, ib):
			continue
		var rd := r.duplicate()
		rd["y"] = ly + float(r.get("y_local", float(ib[1])))
		if not win_room:
			rd["blind"] = true
			rd["lot_id"] = lid
			rd["lot_xf"] = [lx, ly, lz, lry]
			rd["lot_obb"] = lobb
		(res["records"] as Array).append(rd)
	return res


static func _add_box_shape(body: StaticBody3D, lot_basis: Basis, lot_origin: Vector3, local_center: Vector3, sz: Vector3) -> int:
	if sz.x < 0.08 or sz.y < 0.08 or sz.z < 0.08:
		return 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.transform = Transform3D(lot_basis, lot_origin + lot_basis * local_center)
	body.add_child(cs)
	return 1


static func _add_wall_with_gaps(body: StaticBody3D, basis: Basis, origin: Vector3, along_x: bool, fixed_coord: float,
		a0: float, a1: float, y0: float, y1: float, thick: float, gaps: Array) -> int:
	var h := maxf(0.5, y1 - y0)
	var yc := (y0 + y1) * 0.5
	if gaps.is_empty():
		var len_full := a1 - a0
		var mid := (a0 + a1) * 0.5
		return _add_box_shape(
			body, basis, origin,
			Vector3(mid, yc, fixed_coord) if along_x else Vector3(fixed_coord, yc, mid),
			Vector3(len_full, h, thick) if along_x else Vector3(thick, h, len_full)
		)
	var sorted_g := gaps.duplicate()
	sorted_g.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	var cur := a0
	var added := 0
	for g_v: Variant in sorted_g:
		var g: Array = g_v
		var g0 := maxf(a0, float(g[0]))
		var g1 := minf(a1, float(g[1]))
		if g0 - cur >= 0.25:
			var seg_len := g0 - cur
			var seg_mid := (cur + g0) * 0.5
			added += _add_box_shape(
				body, basis, origin,
				Vector3(seg_mid, yc, fixed_coord) if along_x else Vector3(fixed_coord, yc, seg_mid),
				Vector3(seg_len, h, thick) if along_x else Vector3(thick, h, seg_len)
			)
		# Overhead lintel above door opening if room ceiling clears 2.25 m
		var door_top := y0 + 2.15
		if g1 > g0 and y1 - door_top >= 0.25:
			var lh := y1 - door_top
			var lyc := door_top + lh * 0.5
			var lmid := (g0 + g1) * 0.5
			added += _add_box_shape(
				body, basis, origin,
				Vector3(lmid, lyc, fixed_coord) if along_x else Vector3(fixed_coord, lyc, lmid),
				Vector3(g1 - g0, lh, thick) if along_x else Vector3(thick, lh, g1 - g0)
			)
		cur = maxf(cur, g1)
	if a1 - cur >= 0.25:
		var tail_len := a1 - cur
		var tail_mid := (cur + a1) * 0.5
		added += _add_box_shape(
			body, basis, origin,
			Vector3(tail_mid, yc, fixed_coord) if along_x else Vector3(fixed_coord, yc, tail_mid),
			Vector3(tail_len, h, thick) if along_x else Vector3(thick, h, tail_len)
		)
	return added


## Builds hollow walk-in wall & floor colliders around `lighting.interiorBox` so players can walk through every door into the room!
static func add_walkin_lot_colliders(L: Dictionary, body: StaticBody3D) -> int:
	var kit_nm := str(L.get("kit", "tents"))
	var key := str(L.get("key", ""))
	var v := int(L.get("v", 0))
	var lx := float(L.get("x", 0.0))
	var ly := float(L.get("y", 0.0))
	var lz := float(L.get("z", 0.0))
	var ry := float(L.get("ry", 0.0))
	var basis := Basis(Vector3.UP, ry)
	var origin := Vector3(lx, ly, lz)
	var lt := XaFurnish.kit_lighting(kit_nm, key, v)
	var ib: Array = lt.get("interiorBox", [])
	if ib.size() >= 6:
		var x0 := float(ib[0])
		var y0 := float(ib[1])
		var z0 := float(ib[2])
		var x1 := float(ib[3])
		var y1 := float(ib[4])
		var z1 := float(ib[5])
		if x1 - x0 >= 1.4 and z1 - z0 >= 1.2 and y1 - y0 >= 1.4:
			var t := 0.28
			var nb := 0
			# Walkable floor slab + ceiling slab
			nb += _add_box_shape(body, basis, origin, Vector3((x0 + x1) * 0.5, y0 - 0.14, (z0 + z1) * 0.5), Vector3(x1 - x0 + t * 2.0, 0.28, z1 - z0 + t * 2.0))
			nb += _add_box_shape(body, basis, origin, Vector3((x0 + x1) * 0.5, y1 + 0.14, (z0 + z1) * 0.5), Vector3(x1 - x0 + t * 2.0, 0.28, z1 - z0 + t * 2.0))
			var gaps_zn: Array = []
			var gaps_zp: Array = []
			var gaps_xn: Array = []
			var gaps_xp: Array = []
			var any_door := false
			for p_v: Variant in (lt.get("portals", []) as Array):
				var p: Dictionary = p_v
				if float(p.get("y", 0.0)) - float(p.get("h", 2.0)) * 0.5 > y0 + 0.75:
					continue  # upper window, not a walk-in doorway
				var px := float(p.get("x", 0.0))
				var pz := float(p.get("z", 0.0))
				var hw := maxf(0.82, float(p.get("w", 1.2)) * 0.5 + 0.22)
				var d_zn := absf(pz - z0)
				var d_zp := absf(pz - z1)
				var d_xn := absf(px - x0)
				var d_xp := absf(px - x1)
				var best_d := minf(minf(d_zn, d_zp), minf(d_xn, d_xp))
				if best_d == d_zp:
					gaps_zp.append([px - hw, px + hw])
				elif best_d == d_zn:
					gaps_zn.append([px - hw, px + hw])
				elif best_d == d_xp:
					gaps_xp.append([pz - hw, pz + hw])
				else:
					gaps_xn.append([pz - hw, pz + hw])
				any_door = true
			if not any_door:
				var cx := (x0 + x1) * 0.5
				gaps_zp.append([cx - 0.85, cx + 0.85])
			nb += _add_wall_with_gaps(body, basis, origin, true, z0 - t * 0.5, x0, x1, y0, y1, t, gaps_zn)
			nb += _add_wall_with_gaps(body, basis, origin, true, z1 + t * 0.5, x0, x1, y0, y1, t, gaps_zp)
			nb += _add_wall_with_gaps(body, basis, origin, false, x0 - t * 0.5, z0, z1, y0, y1, t, gaps_xn)
			nb += _add_wall_with_gaps(body, basis, origin, false, x1 + t * 0.5, z0, z1, y0, y1, t, gaps_xp)
			return nb
	var w := maxf(1.2, float(L.get("w", 4.0)) * 0.85)
	var d := maxf(1.2, float(L.get("d", 4.0)) * 0.85)
	var h := maxf(1.0, float(L.get("h", 2.6)))
	return _add_box_shape(body, basis, origin, Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d))


## Shared builder: draws `lots` via `KratorMultikitCity` (doors, lights, IndoorSplit), adds walk-in colliders, and furnishes interiors!
static func build_camp_kit_lots(parent: Node3D, city: KratorMultikitCity, lots: Array, _camp_id: String) -> Dictionary:
	var st := {"standing_lots": 0, "massing_lots": 0, "colliders": 0, "hollow_lots": 0, "furniture_pieces": 0, "city_root": null}
	if lots.is_empty() or parent == null or city == null:
		return st
	ensure_lots_loaded(city, lots)
	var city_root := city.build_plan({"lots": lots, "chunk_m": 0.0}, {})
	city_root.name = "CampBuildings"
	parent.add_child(city_root)
	st["city_root"] = city_root
	var rep: Dictionary = city_root.get_meta("report", {})
	st["standing_lots"] = int(rep.get("standing_lots", 0))
	st["massing_lots"] = int(rep.get("massing_lots", 0))

	var body: StaticBody3D = XaShapeBody.new()
	body.name = "TownColliders"
	parent.add_child(body)
	var nb := 0
	var hollow := 0
	var furn_recs: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var c_n := add_walkin_lot_colliders(L, body)
		nb += c_n
		if c_n >= 4:
			hollow += 1
		var pf := plan_camp_lot_furniture(L)
		furn_recs.append_array(pf["records"] as Array)
	st["colliders"] = nb
	st["hollow_lots"] = hollow
	if not furn_recs.is_empty():
		var fz := XaFurnish.new()
		fz.draw(parent, furn_recs, "CampFurniture", false, 58.0)
		st["furniture_pieces"] = int(fz.stats.get("pieces", 0))
	parent.set_meta("camp_city_root", city_root)
	parent.set_meta("camp_lots", lots)
	return st


# --------------------------------------------------------------------------------------------------
# Open-world mount instance for BF-08 (10 Fellgang camps), BF-11, BF-12 (Summer & Winter), BF-13
# --------------------------------------------------------------------------------------------------
func setup(p_region: RefCounted, p_holder: Node3D, p_boxes: Array = []) -> bool:
	region = p_region
	holder = p_holder
	boxes = p_boxes
	if region == null or holder == null:
		return false
	if FileAccess.file_exists(MANIFEST_PATH):
		var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
		if m is Dictionary:
			_manifest_kits = (m as Dictionary).get("kits", {})
	_load_fellfires()
	_load_extra_hqs()
	stats["camps"] = camps.size()
	var all_lots: Array = []
	for C_v: Variant in camps:
		all_lots.append_array((C_v as Dictionary)["lots"] as Array)
	var city := shared_camp_city()
	_city_mutex.lock()
	for L_v: Variant in all_lots:
		var L: Dictionary = L_v
		city.only_protos["%s:%s#%d" % [str(L["kit"]), str(L["key"]), int(L["v"])]] = true
	_city_mutex.unlock()
	return not camps.is_empty()


func _piece_dims(kit_nm: String, key: String) -> Dictionary:
	var P: Dictionary = ((_manifest_kits.get(kit_nm, {}) as Dictionary).get("pieces", {}) as Dictionary).get(key, {})
	return {
		"w": float(P.get("w", 7.0)),
		"d": float(P.get("d", 7.0)),
		"h": float(P.get("h", 4.2)),
		"variants": maxi(1, int(P.get("variants", 2))),
	}


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


func _spot_ok(p: Vector2, rad: float) -> bool:
	var b := Rect2(p - Vector2(rad, rad), Vector2(rad * 2.0, rad * 2.0))
	for sb: Rect2 in boxes:
		if sb.grow(20.0).intersects(b):
			return false
	for q: Vector2 in [Vector2.ZERO, Vector2(rad, 0.0), Vector2(-rad, 0.0), Vector2(0.0, rad), Vector2(0.0, -rad)]:
		var t := p + q
		var gy := _h(t)
		if not (region.call("lake_at", t.x, t.y, null, gy) as Dictionary).is_empty():
			return false
		if bool(region.call("river_in_bed", t.x, t.y)):
			return false
	return true


func _relief(p: Vector2, rad: float) -> float:
	var lo := INF
	var hi := -INF
	for k in range(8):
		var q := p + Vector2.from_angle(TAU * float(k) / 8.0) * rad * 0.75
		var y := _h(q)
		lo = minf(lo, y)
		hi = maxf(hi, y)
	return hi - lo


func _settle_camp(pin_sc: Vector2, rad: float) -> Vector2:
	if _spot_ok(pin_sc, rad) and _relief(pin_sc, rad) <= 14.0:
		return pin_sc.round()
	var best := pin_sc.round()
	var best_s := INF
	for ring in range(1, 22):
		var r := float(ring) * 35.0
		var steps := maxi(12, ring * 6)
		for s in range(steps):
			var cand := (pin_sc + Vector2.from_angle(TAU * float(s) / float(steps)) * r).round()
			if not _spot_ok(cand, rad):
				continue
			var sc := _relief(cand, rad) + r * 0.008
			if sc < best_s:
				best_s = sc
				best = cand
		if best_s < 8.0:
			break
	return best


func _pad_cut(key: String, at: Vector2, pad_r: float) -> Dictionary:
	var ease := 44.0
	var half := pad_r + ease
	var mn := 21
	var cell := 2.0 * half / float(mn - 1)
	var m := PackedFloat32Array()
	for j in range(mn):
		for i in range(mn):
			var p := Vector2(-half + float(i) * cell, -half + float(j) * cell)
			var w := 1.0 - smoothstep(pad_r, half - cell, p.length())
			for sb: Rect2 in boxes:
				var dx := maxf(maxf(sb.position.x - (at.x + p.x), (at.x + p.x) - sb.end.x), 0.0)
				var dz := maxf(maxf(sb.position.y - (at.y + p.y), (at.y + p.y) - sb.end.y), 0.0)
				w *= smoothstep(0.0, 20.0, Vector2(dx, dz).length() - 1.0)
			m.append(w)
	var lv := 0.0
	for k in range(12):
		lv += _h(at + Vector2.from_angle(TAU * float(k) / 12.0) * pad_r * 0.65) / 12.0
	return {
		"key": "bdt_" + key.replace(":", "_").replace(".", "_"),
		"pin": at,
		"rot": PI,
		"c0": 0.0,
		"c1": 0.0,
		"grid": PackedFloat32Array([0.0, 0.0, 0.0, 0.0]),
		"gn": 2,
		"gcell": 2.0 * half,
		"ghalf": half,
		"mn": mn,
		"mcell": cell,
		"mask": m,
		"level": lv,
		"box": Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0),
	}


func _load_fellfires() -> void:
	if not FileAccess.file_exists(FELLFIRES_PATH):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(FELLFIRES_PATH))
	if not (doc is Dictionary):
		return
	for c_v: Variant in ((doc as Dictionary).get("camps", []) as Array):
		var c: Dictionary = c_v
		var cid := str(c.get("id", ""))
		if not FELLFIRE_DRAWN.has(cid):
			continue
		var dr: Array = FELLFIRE_DRAWN[cid]
		var pin_sc: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var b: Array = c.get("box", [0, 0, 0, 0])
		var page_o := Vector2((float(b[0]) + float(b[1])) * 0.5, (float(b[2]) + float(b[3])) * 0.5)
		var raw_lots: Array = c.get("lots", [])
		var max_r := 26.0
		var lots: Array = []
		for i in range(raw_lots.size()):
			var rl: Dictionary = raw_lots[i]
			var pkey := str(rl.get("key", ""))
			var kit_nm := "fellbands" if pkey.begins_with("fg-ff-") else "tungang"
			var dm := _piece_dims(kit_nm, pkey)
			var lx := float(rl.get("x", 0.0)) - page_o.x
			var lz := float(rl.get("z", 0.0)) - page_o.y
			# Keep sub-camp distant road-post markers tucked within reasonable pad reach while preserving camp core exactness
			var dist := Vector2(lx, lz).length()
			if dist > 95.0:
				var s_k := 95.0 / dist
				lx *= s_k
				lz *= s_k
			max_r = maxf(max_r, Vector2(lx, lz).length() + maxf(float(dm["w"]), float(dm["d"])) * 0.5)
			lots.append({
				"id": str(rl.get("id", "%s.%d" % [cid, i])),
				"kit": kit_nm,
				"key": pkey,
				"v": int(rl.get("v", 0)) % int(dm["variants"]),
				"slot": str(rl.get("slot", "raider")),
				"x": lx,
				"y": 0.0,
				"z": lz,
				"ry": float(rl.get("ry", 0.0)),
				"w": float(dm["w"]),
				"d": float(dm["d"]),
				"h": float(dm["h"]),
			})
		var pad_r := clampf(max_r * 0.72, 26.0, 58.0)
		var at := _settle_camp(pin_sc, pad_r)
		cut_records.append(_pad_cut(cid, at, pad_r))
		var is_hq := str(c.get("kind", "")) == "fellfire"
		var band_nm := str(c.get("band", "Fellgang"))
		var place_nm := str(c.get("name", cid))
		var full_nm := "%s · %s" % [band_nm, place_nm] if is_hq else "%s · %s camp" % [band_nm, place_nm]
		var st_spec: Array = ["bdt_fg_boast_court_rig", Vector2(4.5, 4.5), 0.4] if is_hq else []
		camps.append({
			"key": cid,
			"kind": "outlaw_hq" if is_hq else "outlaw_camp",
			"name": full_nm,
			"short": place_nm.substr(0, 1).to_upper() + place_nm.substr(1) if not is_hq else "%s (%s)" % [band_nm, place_nm],
			"band": "BF-08 " + band_nm,
			"culture": "tungang",
			"pin": pin_sc,
			"at": at,
			"pad_r": pad_r,
			"lots": lots,
			"station": st_spec,
			"fire": not is_hq,
			"node": null,
			"city_root": null,
			"laid": {"lots": lots},
			"xf": Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y)),
			"stats": {},
		})


func _load_extra_hqs() -> void:
	for spec_v: Variant in EXTRA_BANDIT_HQS:
		var spec: Dictionary = spec_v
		var dr: Array = spec["drawn"]
		var pin_sc: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var pad_r := float(spec.get("pad_r", 34.0))
		var at := _settle_camp(pin_sc, pad_r)
		cut_records.append(_pad_cut(str(spec["key"]), at, pad_r))
		var lots: Array = []
		var raw_lots: Array = spec["lots"]
		for i in range(raw_lots.size()):
			var rl: Dictionary = raw_lots[i]
			var kit_nm := str(rl["kit"])
			var pkey := str(rl["key"])
			var dm := _piece_dims(kit_nm, pkey)
			lots.append({
				"id": "%s.lot.%d" % [str(spec["key"]), i],
				"kit": kit_nm,
				"key": pkey,
				"v": int(rl.get("v", 0)) % int(dm["variants"]),
				"slot": str(rl.get("slot", "raider")),
				"x": float(rl["x"]),
				"y": 0.0,
				"z": float(rl["z"]),
				"ry": float(rl.get("ry", 0.0)),
				"w": float(dm["w"]),
				"d": float(dm["d"]),
				"h": float(dm["h"]),
			})
		camps.append({
			"key": str(spec["key"]),
			"kind": str(spec["kind"]),
			"name": str(spec["name"]),
			"short": str(spec["short"]),
			"band": str(spec["band"]),
			"culture": str(spec["culture"]),
			"pin": pin_sc,
			"at": at,
			"pad_r": pad_r,
			"lots": lots,
			"station": spec.get("station", []),
			"fire": true,
			"node": null,
			"city_root": null,
			"laid": {"lots": lots},
			"xf": Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y)),
			"stats": {},
		})


func keep_plants(flora: Object) -> void:
	if flora == null or camps.is_empty():
		return
	var trs: Array = flora.get("towns_r")
	var tb: Dictionary = flora.get("trail_bins")
	keep_bins.clear()
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		var at: Vector2 = C["at"]
		var r := float(C["pad_r"]) + 8.0
		trs.append([at.x, at.y, r, r + 45.0])
		var i0 := floori((at.x - r) / KEEP_BIN)
		var i1 := floori((at.x + r) / KEEP_BIN)
		var j0 := floori((at.y - r) / KEEP_BIN)
		var j1 := floori((at.y + r) / KEEP_BIN)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				if Vector2((float(i) + 0.5) * KEEP_BIN, (float(j) + 0.5) * KEEP_BIN).distance_to(at) <= r:
					keep_bins[Vector2i(i, j)] = true
	tb.merge(keep_bins)


func camp_of(key: String) -> Dictionary:
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		if str(C["key"]) == key:
			return C
	return {}


func is_busy() -> bool:
	return false


func distance_to_nearest(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	var hxf := holder.global_transform
	var best := INF
	for C_v: Variant in camps:
		var at: Vector2 = (C_v as Dictionary)["at"]
		var g := hxf * Vector3(at.x, _h(at), at.y)
		best = minf(best, Vector2(g.x - cam_global.x, g.z - cam_global.z).length())
	return best


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or not auto:
		return
	var hxf := holder.global_transform
	var budget := 1
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		var at: Vector2 = C["at"]
		var g := hxf * Vector3(at.x, 0.0, at.y)
		var d := Vector2(g.x - cam_global.x, g.z - cam_global.z).length()
		if C["node"] != null and is_instance_valid(C["node"]):
			if d > CAMP_DROP_R:
				(C["node"] as Node).queue_free()
				C["node"] = null
				C["city_root"] = null
				stats["dropped"] = int(stats["dropped"]) + 1
		elif budget > 0 and d < CAMP_MOUNT_R:
			_build_camp(C)
			budget -= 1


func mount_now(only_key: String = "", near_global: Vector3 = Vector3.INF) -> void:
	if holder == null:
		return
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	if near_global != Vector3.INF:
		for F_v: Variant in camps:
			var F: Dictionary = F_v
			if F["node"] != null and is_instance_valid(F["node"]):
				var fat: Vector2 = F["at"]
				var fg := hxf * Vector3(fat.x, 0.0, fat.y)
				if Vector2(fg.x - near_global.x, fg.z - near_global.z).length() > CAMP_DROP_R:
					(F["node"] as Node).queue_free()
					F["node"] = null
					F["city_root"] = null
					stats["dropped"] = int(stats["dropped"]) + 1
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		if only_key != "" and str(C["key"]) != only_key:
			continue
		if only_key == "" and near_global != Vector3.INF:
			var at: Vector2 = C["at"]
			var g := hxf * Vector3(at.x, 0.0, at.y)
			if Vector2(g.x - near_global.x, g.z - near_global.z).length() > CAMP_MOUNT_R:
				continue
		if C["node"] == null or not is_instance_valid(C["node"]):
			_build_camp(C)


func _build_camp(C: Dictionary) -> void:
	var at: Vector2 = C["at"]
	var y0 := _h(at)
	var root := Node3D.new()
	root.name = ("BanditCamp_" + str(C["key"])).validate_node_name()
	root.position = Vector3(at.x, y0, at.y)
	holder.add_child(root)
	C["node"] = root
	C["xf"] = Transform3D(Basis.IDENTITY, Vector3(at.x, y0, at.y))

	var seated_lots: Array = []
	for L_v: Variant in (C["lots"] as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var p := at + Vector2(float(L["x"]), float(L["z"]))
		# Seat lot cleanly on local terrain so zero corners float
		var hw := minf(4.5, float(L.get("w", 6.0)) * 0.35)
		var hd := minf(4.5, float(L.get("d", 6.0)) * 0.35)
		var yc := _h(p)
		var y_min := yc
		for off: Vector2 in [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd), Vector2(-hw, hd)]:
			y_min = minf(y_min, _h(p + off.rotated(-float(L.get("ry", 0.0)))))
		L["y"] = clampf(y_min - y0, yc - y0 - 1.2, yc - y0)
		seated_lots.append(L)
	C["laid"] = {"lots": seated_lots, "frame": {"datum_m": 0.0}}

	var city := shared_camp_city()
	var st := build_camp_kit_lots(root, city, seated_lots, str(C["key"]))
	C["city_root"] = st["city_root"]
	C["stats"] = st

	var st_spec: Array = C.get("station", [])
	if st_spec.size() >= 3:
		var sp: Vector2 = st_spec[1]
		var rig := KratorHeroStationRig.make(
			str(st_spec[0]),
			Transform3D(Basis(Vector3.UP, float(st_spec[2])), Vector3(sp.x, _h(at + sp) - y0 - 0.03, sp.y))
		)
		if rig != null:
			root.add_child(rig)
	if bool(C.get("fire", false)):
		root.add_child(EsperSimLayer.camp_fire(Vector3(0.0, _h(at) - y0, 0.0)))

	stats["mounted"] = int(stats["mounted"]) + 1
	stats["furniture_pieces"] = int(stats["furniture_pieces"]) + int(st.get("furniture_pieces", 0))


func active_city_roots() -> Array:
	var out: Array = []
	var city := shared_camp_city()
	for C_v: Variant in camps:
		var cr: Node3D = (C_v as Dictionary).get("city_root")
		if cr != null and is_instance_valid(cr) and cr.is_inside_tree():
			out.append([city, cr])
	return out


func view_entries(include_bandits: bool = true) -> Array:
	var out: Array = []
	if not include_bandits:
		return out
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		if str(C["kind"]) != "outlaw_hq":
			continue
		var at: Vector2 = C["at"]
		var back := clampf(float(C["pad_r"]) * 3.2, 95.0, 175.0)
		var rise := back * 0.44
		var e := at + Vector2(0.5, 0.866) * back
		out.append({
			"label": "Bandit HQ · %s" % str(C["name"]),
			"scene_eye": Vector3(e.x, rise, e.y),
			"scene_at": Vector3(at.x, 5.0, at.y),
			"back": back,
			"is_bandit": true,
			"camp_id": str(C["key"]),
		})
	return out
