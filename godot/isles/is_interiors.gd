extends RefCounted
## An isle town's interiors: the Islanders' rooms furnished from the master catalog's islander pieces (the trades'
## benches and ovens, the kava houses' bowls and benches, the chief's court), every house's sleeping mats under the sim's
## beds and its hearth, and the store furniture the sim's capacities are counted on (is_sim_layer.gd _lay_containers:
## sacks, jars, bins, hay racks). Read through krator/vehicles_loader.gd from godot/data/vehicles/catalog-props.glb with
## only the pieces used prepared; one MultiMesh a piece a 40 m cell.
##
## THE MATS AND THE BEDS ARE ONE LAYOUT: is_sim_layer.gd lays each house's mats in its kit piece's interior box
## (`lighting.interiorBox`) and gives every sleeper one of them; this draws a mat at each, so every sleeper lies on a mat
## that is drawn (Skywatch's 0 off-bed sleepers, made visible). Box colliders stand under every piece taller than a step.

const EsperInteriors := preload("res://esper/es_interiors.gd")
const COL := "catalog-props"
const CELL_M := 40.0
const MAT := "sk_pandan_sleep_mat"

## the public rooms, by kit key: [piece, across 0..1, back to front 0..1, quarter turns] in the interior box
const ROOMS := {
	"ie-trader": [["islander_common_counter", 0.5, 0.72, 2], ["islander_trade_bin", 0.25, 0.05, 0], ["islander_trade_bin", 0.75, 0.05, 0],
		["islander_trade_display", 0.05, 0.45, 1]],
	"ie-chandler": [["islander_common_counter", 0.5, 0.78, 2], ["islander_common_wall_shelves", 0.5, 0.04, 0], ["islander_trade_larder", 0.05, 0.4, 1]],
	"ie-bakehouse": [["islander_works_bread_oven", 0.3, 0.08, 0], ["islander_common_table", 0.6, 0.5, 0], ["islander_trade_larder", 0.95, 0.4, 3]],
	"ie-smithy": [["islander_trade_forge", 0.3, 0.1, 0], ["islander_trade_anvil", 0.4, 0.55, 0], ["islander_valapo_bellows_tool_rack", 0.95, 0.45, 3]],
	"ie-weaver": [["islander_hinggi_ikat_loom", 0.3, 0.2, 0], ["islander_common_loom", 0.72, 0.2, 0], ["islander_trade_display", 0.5, 0.92, 2]],
	"ie-potter": [["islander_trade_kiln", 0.25, 0.15, 0], ["islander_trade_grindstone", 0.65, 0.45, 0], ["islander_common_wall_shelves", 0.95, 0.5, 3]],
	"ie-kava-house": [["islander_common_kava_bowl", 0.5, 0.45, 0], ["islander_bamboo_kava_strainer_stand", 0.5, 0.06, 0],
		["islander_common_bench", 0.08, 0.5, 1], ["islander_common_bench", 0.92, 0.5, 3]],
	"ie-guesthouse": [["islander_common_hearth", 0.5, 0.05, 0], ["islander_common_table", 0.5, 0.55, 0], ["islander_common_bench", 0.08, 0.55, 1],
		["islander_common_bench", 0.92, 0.55, 3]],
	"ie-butcher": [["islander_works_meat_rack", 0.5, 0.06, 0], ["islander_works_butcher_block", 0.4, 0.45, 0], ["islander_common_counter", 0.5, 0.86, 2]],
	"ie-healer": [["islander_works_sickbed", 0.2, 0.3, 0], ["islander_works_sickbed", 0.45, 0.3, 0], ["islander_works_herb_bench", 0.9, 0.2, 3]],
	"ie-hall": [["islander_buffalo_horn_chief_stool", 0.5, 0.08, 0], ["islander_common_rug", 0.5, 0.5, 0], ["islander_common_bench", 0.2, 0.5, 1],
		["islander_common_bench", 0.8, 0.5, 3], ["islander_hikau_ancestor_shrine_cabinet", 0.92, 0.05, 0]],
	"ie-harbourmaster": [["islander_drua_star_chart_table", 0.5, 0.45, 0], ["islander_works_tally_board", 0.5, 0.03, 0], ["islander_common_chest", 0.08, 0.8, 1]],
	"ie-temple": [["islander_trade_altar", 0.5, 0.1, 0], ["islander_common_rug", 0.5, 0.55, 0]],
	"ie-school": [["islander_works_scribe_desk", 0.5, 0.12, 0], ["islander_common_bench", 0.3, 0.5, 0], ["islander_common_bench", 0.7, 0.5, 0],
		["islander_common_board", 0.5, 0.03, 0]],
	"ie-house-chief": [["islander_court_throne", 0.5, 0.08, 0], ["islander_court_carpet", 0.5, 0.42, 0], ["islander_court_divan", 0.15, 0.5, 1],
		["islander_court_divan", 0.85, 0.5, 3], ["islander_kautoa_shell_money_table", 0.5, 0.82, 2]],
	"ie-envoy": [["islander_court_table", 0.5, 0.45, 0], ["islander_court_divan", 0.5, 0.15, 0], ["islander_court_cabinet", 0.95, 0.4, 3]],
}
## a house's own: its hearth by the door and its store against the side wall (the mats take the back)
const HOME := [["islander_common_fire", 0.85, 0.92, 0], ["islander_common_store", 0.05, 0.9, 1]]
const HOME_RICH := [["islander_common_fire", 0.85, 0.92, 0], ["islander_mamuli_heirloom_chest", 0.06, 0.88, 1], ["islander_common_screen", 0.5, 0.95, 2]]

static var _dims := {}


## every catalog piece's footprint (w, d), from the full pack's manifest
static func catalog_dims() -> Dictionary:
	if not _dims.is_empty():
		return _dims
	var path := "res://data/vehicles/catalog-props.glb.json"
	if not FileAccess.file_exists(path):
		return _dims
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not doc is Dictionary:
		return _dims
	var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
	for k: String in protos.keys():
		if k.ends_with("#0"):
			var m: Dictionary = protos[k]
			_dims[k.trim_suffix("#0")] = Vector2(float(m.get("w", 0.0)), float(m.get("d", 0.0)))
	return _dims


## a lot's public room (ROOMS by its kit key), as es_interiors.gd plan_room records
static func plan_public(L: Dictionary, ib: Array, dims: Dictionary, occupied: Array = [], dropped: Array = []) -> Array:
	var key: String = str(L.get("key", ""))
	if ROOMS.has(key):
		return EsperInteriors.plan_room(L, ib, ROOMS[key], dims, occupied, dropped)
	if EsperInteriors.PUBLIC_ROOMS.has(key):
		return EsperInteriors.plan_room(L, ib, EsperInteriors.PUBLIC_ROOMS[key], dims, occupied, dropped)
	return []


var loader: KratorVehiclesLoader = null
var stats := {"pieces": 0, "mats": 0, "colliders": 0, "missing": [], "public_rooms": 0, "homes": 0, "stores": 0}


func build(parent: Node3D, town: RefCounted, sim: Node) -> void:
	var t0 := Time.get_ticks_msec()
	var dims := catalog_dims()
	var records: Array = []
	var dropped: Array = []
	var homes_done := {}
	if sim != null:
		var places: Dictionary = sim.get("places")
		for pid: String in places.keys():
			var p: Dictionary = places[pid]
			if not p.has("lot"):
				continue
			var L: Dictionary = p["lot"]
			var ib: Array = p.get("ib", [])
			if ib.size() < 6:
				continue
			# the public room (the containers it holds are drawn with it; the sim counted them as held)
			var pub: Array = plan_public(L, ib, dims, [], dropped)
			for r_v: Variant in pub:
				var r: Dictionary = r_v
				r["y"] = float(L["y"]) + float(r["y_local"])
				r["room"] = pid
				records.append(r)
			if not pub.is_empty():
				stats["public_rooms"] += 1
			# a house: its mats under the beds, its hearth and its store off them
			var mats: Array = p.get("mats", [])
			if not mats.is_empty() and not homes_done.has(str(L["id"])):
				homes_done[str(L["id"])] = true
				var occ: Array = []
				for m_v: Variant in mats:
					var m: Dictionary = m_v
					if m.has("u"):
						records.append({"key": MAT, "x": (m["pos"] as Vector2).x, "z": (m["pos"] as Vector2).y, "y": float(m["y"]), "ry": float(m["ry"]), "mat": true})
						occ.append([float(m["u"]), float(m["v"]), 0.5, 0.95])
						stats["mats"] += 1
				if pub.is_empty():
					var tbl: Array = HOME_RICH if str(L.get("cls", "")) in ["rich", "vrich", "landmark"] else HOME
					for r2_v: Variant in EsperInteriors.plan_room(L, ib, tbl, dims, occ, dropped):
						var r2: Dictionary = r2_v
						r2["y"] = float(L["y"]) + float(r2["y_local"])
						r2["room"] = pid
						records.append(r2)
				stats["homes"] += 1
		# the store furniture the sim's capacities are counted on
		for pid2: String in places.keys():
			for c_v: Variant in ((places[pid2] as Dictionary).get("containers", []) as Array):
				var cr: Dictionary = c_v
				if bool(cr.get("draw", false)):
					records.append({"key": str(cr["key"]), "x": float(cr["x"]), "z": float(cr["z"]), "y": float(cr["y"]), "ry": float(cr["ry"])})
					stats["stores"] += 1
	stats["dropped"] = dropped.size()
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	for r_v: Variant in records:
		loader.only_protos["%s:%s#0" % [COL, str((r_v as Dictionary)["key"])]] = true
	if not loader.ensure_collection(COL):
		stats["error"] = "catalog-props not loaded"
		return
	var root := Node3D.new()
	root.name = "Interiors"
	parent.add_child(root)
	var by_piece := {}
	for r_v: Variant in records:
		var r3: Dictionary = r_v
		var gk := "%s@%d,%d" % [str(r3["key"]), int(floor(float(r3["x"]) / CELL_M)), int(floor(float(r3["z"]) / CELL_M))]
		if not by_piece.has(gk):
			by_piece[gk] = []
		(by_piece[gk] as Array).append(Transform3D(Basis(Vector3.UP, float(r3["ry"])), Vector3(float(r3["x"]), float(r3["y"]), float(r3["z"]))))
	var body := StaticBody3D.new()
	body.name = "InteriorColliders"
	root.add_child(body)
	for gkey: String in by_piece.keys():
		var key := gkey.get_slice("@", 0)
		var P: Dictionary = loader.get_proto(COL, key, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(key):
				(stats["missing"] as Array).append(key)
			continue
		var xfs: Array = by_piece[gkey]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [gkey.replace("@", "_").replace(",", "_"), si]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 60.0
			mmi.layers = 3
			root.add_child(mmi)
			si += 1
		var m2: Dictionary = P["meta"]
		var size := Vector3(maxf(0.2, float(m2.get("w", 1.0))), maxf(0.2, float(m2.get("h", 1.0))), maxf(0.2, float(m2.get("d", 1.0))))
		stats["pieces"] += xfs.size()
		if size.y < 0.5:
			continue                       # (a mat, a rug: stepped over, not walked round)
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = size
			cs.shape = bs
			cs.transform = Transform3D(xf.basis, xf.origin + Vector3(0.0, size.y * 0.5, 0.0))
			body.add_child(cs)
			stats["colliders"] += 1
	stats["ms"] = Time.get_ticks_msec() - t0
	stats["records"] = records
