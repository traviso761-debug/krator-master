extends "res://esper/es_town.gd"
## An isle demo town (Kautoa, Valapo; settlements/isle-demo) for its Godot-native scene (godot/isle_town.gd): Esper's town
## builder (esper/es_town.gd) on the town's laid plan, godot/data/<town>/laid.json, which
## settlements/isle-demo/tools/export-godot-town.js writes from the city page's own plan (ISLE.city on the owner's site
## file). Every lot is the page's: its kit pack, key, variant, place and turn. What differs from Esper:
##   the packs      the Islanders kit first, then the Iziz Vernacular (Izanitown's lots), the Beast Riders' and Mav's
##                  Refuge's (Ridertown's rookeries, stables and shrines); a variant a pack lacks drawn as the piece's #0
##                  (godot-worldbuilding pitfalls 36)
##   the wall       Kautoa's coral wall is the kit's own pieces (ie-wall, ie-watchtower, ie-gate) laid as lots
##                  (`wall_pieces`), not Esper's drawn adobe runs
##   the footing    a lot stands at the page's own y (core/city's stance: its base at the highest ground under it, +0.05),
##                  and where it stands on the slope (its drop over 0.35 m) on a footing of coral rag down to the lowest
##                  ground, 0.6 m into it, 0.92 of its footprint (src/60-isle-draw.js's footings): drawn and collided
##   the streets    the plan's ways as ground strips, the avenues and main streets paved in coral stone, the rest earth

const PACKS := ["islanders", "iziz-vernacular", "beast-riders", "mavs-refuge"]

var town_id := "kautoa"
var _pack_protos := {}      # pack -> {key#v: true}


const IsWards := preload("res://isles/is_wards.gd")
const IsModHouses := preload("res://isles/is_mod_houses.gd")
## the plan the town is built on: "wards" (isles/is_wards.gd, the Pacific re-plan, the owner's proposal step K2) or "js"
## (the JS export as laid); Kautoa takes the wards unless --plan=js
var plan_kind := ""
var wards_stats := {}
var wards_audit := {}


func _init() -> void:
	data_dir = "res://data/kautoa/"
	laid_file = "laid.json"
	default_kit = "islanders"
	preload_camel_protos = false
	kit_order = PACKS.duplicate()


func load_data() -> bool:
	if not super.load_data():
		return false
	stats["variants_to_0"] = 0
	stats["lots_unpacked"] = 0
	for k: String in PACKS:
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/%s.glb.json" % k))
		_pack_protos[k] = ((doc as Dictionary).get("prototypes", {}) as Dictionary) if doc is Dictionary else {}
	if not laid.has("centre"):
		var c := Vector2.ZERO
		var lots: Array = laid.get("lots", [])
		for L_v: Variant in lots:
			c += Vector2(float((L_v as Dictionary)["x"]), float((L_v as Dictionary)["z"]))
		c /= maxf(1.0, float(lots.size()))
		laid["centre"] = [c.x, c.y]
	for arr_key: String in ["lots", "wall_pieces"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
			var L: Dictionary = L_v
			var P: Dictionary = _pack_protos.get(str(L.get("kit", default_kit)), {})
			var kv := "%s#%d" % [str(L["key"]), int(L.get("v", 0))]
			if P.has(kv):
				continue
			if P.has(str(L["key"]) + "#0"):
				L["v"] = 0
				stats["variants_to_0"] += 1
			else:
				stats["lots_unpacked"] += 1
	return true


## every building's solid footprint box, kept so the walk-in pass (isles/is_walk_in.gd) can switch it off near the walker
## and put the piece's own boxes in its place: [{L, cs, pid}]
var walk_lots: Array = []


func _lot_colliders(L: Dictionary, _add_box: Callable, body: StaticBody3D) -> int:
	if L.has("wall") or str(L["key"]) in ["ie-wall", "ie-watchtower", "ie-gate"]:
		return 0
	if str(L.get("kit", "")) == "ismod":
		# a modular house: a solid box of its drawn size (the capture is the kit's closed shell: no door to walk in at)
		var pm: Dictionary = ((city.protos as Dictionary).get("ismod:%s#%d" % [str(L["key"]), int(L.get("v", 0))], {}) as Dictionary).get("meta", {})
		var bm := BoxShape3D.new()
		var hh := float(pm.get("h", 6.0))
		bm.size = Vector3(float(pm.get("w", float(L["w"]))) * 0.9, hh, float(pm.get("d", float(L["d"]))) * 0.9)
		var cm := CollisionShape3D.new()
		cm.shape = bm
		cm.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + hh * 0.5, float(L["z"])))
		body.add_child(cm)
		return 1
	var fb := str(L.get("kit", default_kit))
	var parsed := KratorKits.parse_key(str(L["key"]), fb)
	var pid := str(parsed["qkey"]) + "#" + str(int(L.get("v", 0)))
	if city != null and not (city.protos as Dictionary).has(pid):
		pid = str(parsed["qkey"]) + "#0"
	var dims: Dictionary = _kit_dims(fb, str(L["key"]))
	var w: float = float(dims.get("w", 8.0))
	var d: float = float(dims.get("d", 8.0))
	var h: float = float(dims.get("h", 6.0))
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(w * 0.92, h, d * 0.92)
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]) + h * 0.5, float(L["z"])))
	body.add_child(cs)
	walk_lots.append({"L": L, "cs": cs, "pid": pid})
	return 1


## the modular houses' prototypes go into the instancer with the kits' (isles/is_mod_houses.gd)
func _strip_kit_folk() -> void:
	super._strip_kit_folk()
	var r := IsModHouses.inject(self)
	stats["ismod_protos"] = int(r.get("protos", 0))
	stats["ismod_tris"] = int(r.get("tris", 0))
	stats["ismod_missing"] = (r.get("missing", []) as Array).size()


## the kit's plants, drawn by isles/is_flora.gd in the parks, yards and plazas
func _extra_protos() -> Array:
	return ["islanders:fl-coconut#0", "islanders:fl-breadfruit#0", "islanders:fl-banana#0"]


func _is_shore(L: Dictionary) -> bool:
	return bool(L.get("shore", false)) or L.has("harbour")


func _plan_lots() -> Array:
	if not _lots_cache.is_empty():
		return _lots_cache
	var out: Array = []
	for arr_key: String in ["lots", "wall_pieces"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
			var L: Dictionary = (L_v as Dictionary).duplicate()
			if not L.has("y"):
				L["y"] = _foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
			out.append(L)
	_lots_cache = out
	return out


func build_all(town_root: Node3D, wall_root: Node3D, flora_root: Node3D, water_root: Node3D) -> void:
	if plan_kind == "":
		plan_kind = "wards" if town_id == "kautoa" and not OS.get_cmdline_user_args().has("--plan=js") else "js"
	if plan_kind == "wards":
		var t1 := Time.get_ticks_msec()
		var W := IsWards.new()
		laid = W.plan(laid, Callable(ground, "height_at"))
		_lots_cache = []
		wards_stats = W.stats
		wards_audit = W.audit(laid)
		stats["ms_wards"] = Time.get_ticks_msec() - t1
		stats["wards_compounds"] = int(W.stats.get("compounds", 0))
	stats["plan"] = plan_kind
	super.build_all(town_root, wall_root, flora_root, water_root)
	var t0 := Time.get_ticks_msec()
	build_footings(town_root)
	stats["ms_footings"] = Time.get_ticks_msec() - t0


## the footings on the slope (src/60-isle-draw.js): a block of coral rag under each lot whose drop is over 0.35 m, from
## its base (y + 0.05) down drop + 0.6, 0.92 of its footprint; one mesh a 120 m cell, and a box collider each
func build_footings(town_root: Node3D) -> void:
	var mat := lib_mat("stone.coral", 1.6, Vector3(0.30, 0.27, 0.23), 0.6)   # weathered coral rag (pale, it read as white plinths)
	var cells := {}
	var body := StaticBody3D.new()
	body.name = "FootingCollision"
	town_root.add_child(body)
	var n := 0
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var x: float = float(L["x"])
		var z: float = float(L["z"])
		var ry: float = float(L["ry"])
		# the page's drop, or the drop to the lowest of a 3 x 3 lattice under the footprint on this ground, whichever is
		# more (a landmark's page stance is on its own levelled platform: the palace's 102 x 122 m reaches lower ground)
		var drop: float = float(L.get("drop", 0.0)) if L.get("drop") != null else 0.0
		if not bool(L.get("shore", false)) and not L.has("harbour") and str(L.get("cls", "")) != "wall":
			var lo := INF
			for iu in range(3):
				for iv in range(3):
					var u: float = (iu * 0.5 - 0.5) * float(L["w"])
					var v: float = (iv * 0.5 - 0.5) * float(L["d"])
					lo = minf(lo, _gy(x + u * cos(ry) + v * sin(ry), z - u * sin(ry) + v * cos(ry)))
			drop = maxf(drop, float(L["y"]) - lo)
		L["foot_drop"] = drop
		if drop <= 0.35:
			continue
		var hw: float = float(L["w"]) * 0.46
		var hd: float = float(L["d"]) * 0.46
		var top: float = float(L["y"]) + 0.05
		var bot: float = top - drop - 0.6
		var k := Vector2i(int(floor(x / CHUNK_M)), int(floor(z / CHUNK_M)))
		if not cells.has(k):
			cells[k] = MeshBuild.new()
		var mb: MeshBuild = cells[k]
		mb.box(Vector3(x, (top + bot) * 0.5, z), Vector3(hw, (top - bot) * 0.5, hd), Basis(Vector3.UP, ry))
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(hw * 2.0, top - bot, hd * 2.0)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(x, (top + bot) * 0.5, z))
		body.add_child(cs)
		n += 1
	for k2: Vector2i in cells.keys():
		_mi(town_root, "Footings_%d_%d" % [k2.x, k2.y], (cells[k2] as MeshBuild).mesh(mat), true)
	stats["footings"] = n


## the lot whose footprint holds (x, z), widened by pad metres; {} if none
func lot_at(x: float, z: float, pad := 0.0) -> Dictionary:
	for L_v: Variant in _plan_lots():
		var L: Dictionary = L_v
		var dx: float = x - float(L["x"])
		var dz: float = z - float(L["z"])
		var ry: float = float(L["ry"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if absf(u) <= float(L["w"]) * 0.5 + pad and absf(v) <= float(L["d"]) * 0.5 + pad:
			return L
	return {}


func build_streets(town_root: Node3D) -> void:
	var earth := lib_mat("earth.floor.packed", 2.4)
	var paved := lib_mat("paving.flagstone", 3.2, Vector3(1.08, 1.04, 0.94), 0.35)
	var mb := MeshBuild.new()
	var pb := MeshBuild.new()
	var lift := {"avenue": 0.09, "main": 0.075, "side": 0.06, "alley": 0.05, "spur": 0.05}
	var wi := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var cls := str(w.get("cls", "side"))
		var pts: Array = w["pts"]
		if bool(w.get("closed", false)) and pts.size() > 2:
			pts = pts.duplicate()
			pts.append(pts[0])
		_strip(pb if cls in ["avenue", "main"] else mb, pts, float(w.get("w", 5.0)), float(lift.get(cls, 0.06)) + 0.0015 * (wi % 7))
		wi += 1
		stats["street_strips"] += 1
	_mi(town_root, "Streets", mb.mesh(earth), false)
	_mi(town_root, "PavedStreets", pb.mesh(paved), false)
