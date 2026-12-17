extends "res://esper/es_interiors.gd"
## Bè-tõ-pò's interiors (settlements/battered-port/PLAN-GODOT.md section 2): the Council of Bare Lintels' counting-court (the
## et_ministry on Bare-Stone Head, rim:0) and one factor's counting house (the South-Run Factor House, an et_official_villa on
## Nine-Hull Terrace), furnished from the master catalog's pieces (godot/data/vehicles/catalog-props.glb through
## krator/vehicles_loader.gd, only the pieces used prepared) as Esper's are (esper/es_interiors.gd: plan_room's fractions of
## the kit's interiorBox, one MultiMesh a piece surface, a box collider a piece). The Battered Port's own catalog pieces
## (kits/catalog: the nine-hull chart table, the free-Latin block press, the open-eyed figurehead, the lye basin) stand
## in both; no mask, no gilt, nothing of the Heirs' court.
##
## bunk_spots() (es_interiors.gd, static) is the one layout for drawn bunks and the sim's beds: the sim layer
## (bp_sim_layer.gd) lays a bunk house's beds with it and puts them in its places' `bunks`; build() draws a bunk under each.

## the Council's hall: the long council table under the court's crown, the clerks' desks and safes along the side walls, the
## figurehead (the Exiles' open eye) at the head, the block press and the lectern at the foot for the posted tallies
const COUNCIL_ROOM := [
	["xanadu_court_council_table", 0.50, 0.42, 0.0],
	["bp_open_eye_figurehead_totem", 0.50, 0.04, 0.0],
	["bp_nine_hull_chart_table", 0.22, 0.12, 0.0],
	["bp_nine_hull_chart_table", 0.78, 0.12, 0.0],
	["xanadu_expat_samsarah_counting_desk", 0.05, 0.30, 1.0],
	["xanadu_expat_samsarah_counting_desk", 0.05, 0.55, 1.0],
	["xanadu_expat_samsarah_counting_desk", 0.95, 0.30, 3.0],
	["xanadu_expat_samsarah_counting_desk", 0.95, 0.55, 3.0],
	["yuni_court_emeritus_ledger_safe", 0.04, 0.80, 1.0],
	["yuni_court_emeritus_ledger_safe", 0.96, 0.80, 3.0],
	["hl_rus_log_bench", 0.30, 0.70, 0.0],
	["hl_rus_log_bench", 0.70, 0.70, 0.0],
	["bp_free_latin_block_press", 0.22, 0.90, 2.0],
	["iziz_vassal_lectern", 0.78, 0.90, 2.0],
	["bp_wash_face_lye_basin", 0.62, 0.96, 2.0],
]
## a factor's counting house: the run's chart table, the counting desk and its scale, the strongbox and the ledger safe, the
## stores of the line along the back, the factor's own bed behind
const FACTOR_ROOM := [
	["bp_nine_hull_chart_table", 0.50, 0.40, 0.0],
	["xanadu_expat_samsarah_counting_desk", 0.30, 0.70, 2.0],
	["pylon_assay_scale", 0.70, 0.70, 2.0],
	["iziz_vassal_strongbox", 0.95, 0.40, 3.0],
	["yuni_court_emeritus_ledger_safe", 0.95, 0.15, 3.0],
	["painted_court_cabinet", 0.05, 0.30, 1.0],
	["jimjam_common_almanac_shelf", 0.05, 0.65, 1.0],
	["generic_trade_barrel", 0.25, 0.05, 0.0],
	["generic_trade_bin", 0.50, 0.05, 0.0],
	["eternian_court_canopy_bed", 0.82, 0.08, 0.0],
	["bp_wash_face_lye_basin", 0.06, 0.95, 1.0],
]


static func catalog_keys() -> Array:
	var ks := {BUNK: true}
	for t: Array in [COUNCIL_ROOM, FACTOR_ROOM]:
		for row: Array in t:
			ks[row[0]] = true
	var out: Array = ks.keys()
	out.sort()
	return out


## the furnished rooms: [{lot, key, table}] (the council's and the factor's), found by the town's own lots
func rooms(town: RefCounted) -> Array:
	var out: Array = []
	var c: Dictionary = town.call("council_lot")
	if not c.is_empty():
		out.append({"lot": c, "table": COUNCIL_ROOM, "name": "council"})
	var f: Dictionary = town.call("factor_lot")
	if not f.is_empty():
		out.append({"lot": f, "table": FACTOR_ROOM, "name": "factor"})
	return out


func build(parent: Node3D, town: RefCounted, sim: Node) -> void:
	var t0 := Time.get_ticks_msec()
	var lots: Array = town.call("_plan_lots")
	var by_id := {}
	for L_v: Variant in lots:
		by_id[str((L_v as Dictionary)["id"])] = L_v
	var records: Array = []
	var dims := catalog_dims()
	var dropped: Array = []
	var room_boxes := {}
	for R_v: Variant in rooms(town):
		var R: Dictionary = R_v
		# the seated lot (its floor on the plinth), not the laid one
		var L: Dictionary = by_id.get(str((R["lot"] as Dictionary)["id"]), R["lot"])
		var ib: Array = interior_box("eternian", str(L["key"]))
		if ib.size() < 6:
			continue
		room_boxes[str(R["name"])] = {"lot": str(L["id"]), "ib": ib}
		for r_v: Variant in plan_room(L, ib, R["table"], dims, [], dropped):
			var r: Dictionary = r_v
			r["y"] = float(L["y"]) + float(r["y_local"])
			r["room"] = str(L["id"])
			records.append(r)
	stats["rooms"] = room_boxes
	stats["dropped"] = dropped.size()
	stats["dropped_keys"] = dropped
	# the bunks under the sim's beds (any place the sim lays bunks in)
	if sim != null and sim.get("places") is Dictionary:
		var places: Dictionary = sim.get("places")
		for pid: String in places.keys():
			var p: Dictionary = places[pid]
			if not (p.get("bunks") is Array) or not (p.get("lot") is Dictionary):
				continue
			var L3: Dictionary = p["lot"]
			for b_v: Variant in (p["bunks"] as Array):
				var b: Dictionary = b_v
				records.append({"key": BUNK, "x": (b["pos"] as Vector2).x, "z": (b["pos"] as Vector2).y, "y": float(L3["y"]) + float(b.get("y_local", 0.0)), "ry": float(b["ry"])})
				stats["bunks"] += 1
		# the store pieces the sim counts its places' room on (bp_goods.gd, bp_sim_layer.gd _lay_containers)
		for pid2: String in places.keys():
			# (on the seated lot's floor: the sim lays them on the laid lot's)
			var dy := 0.0
			var pl: Variant = (places[pid2] as Dictionary).get("lot", null)
			if pl is Dictionary and by_id.has(str((pl as Dictionary)["id"])):
				dy = float((by_id[str((pl as Dictionary)["id"])] as Dictionary).get("y", 0.0)) - float((pl as Dictionary).get("y", 0.0))
			for c_v: Variant in ((places[pid2] as Dictionary).get("containers", []) as Array):
				var cr: Dictionary = c_v
				if bool(cr.get("draw", false)):
					var y3: float = float(cr["y"]) + (0.0 if bool(cr.get("on_ground", false)) else dy)
					records.append({"key": str(cr["key"]), "x": float(cr["x"]), "z": float(cr["z"]), "y": y3, "ry": float(cr["ry"])})
					stats["stores"] = int(stats.get("stores", 0)) + 1
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	stats["pack"] = loader.data_dir
	for r_v: Variant in records:
		loader.only_protos["%s:%s#0" % [COL, str((r_v as Dictionary)["key"])]] = true
	if not loader.ensure_collection(COL):
		stats["error"] = "catalog-props not loaded"
		return
	var root := Node3D.new()
	root.name = "Interiors"
	parent.add_child(root)
	# (one multimesh per piece and 48 m cell: the visibility range is measured to a multimesh's middle, so one spread over
	# the town would be culled from everywhere)
	var by_piece := {}
	for r_v: Variant in records:
		var r2: Dictionary = r_v
		var gk := "%s|%d|%d" % [str(r2["key"]), floori(float(r2["x"]) / 48.0), floori(float(r2["z"]) / 48.0)]
		if not by_piece.has(gk):
			by_piece[gk] = []
		(by_piece[gk] as Array).append(Transform3D(Basis(Vector3.UP, float(r2["ry"])), Vector3(float(r2["x"]), float(r2["y"]), float(r2["z"]))))
	var body := StaticBody3D.new()
	body.name = "InteriorColliders"
	root.add_child(body)
	for gk2: String in by_piece.keys():
		var key: String = gk2.get_slice("|", 0)
		var P: Dictionary = loader.get_proto(COL, key, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(key):
				(stats["missing"] as Array).append(key)
			continue
		var xfs: Array = by_piece[gk2]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [gk2.replace("|", "_").replace("-", "m"), si]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 60.0
			root.add_child(mmi)
			si += 1
		var m: Dictionary = P["meta"]
		var size := Vector3(maxf(0.2, float(m.get("w", 1.0))), maxf(0.2, float(m.get("h", 1.0))), maxf(0.2, float(m.get("d", 1.0))))
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = size
			cs.shape = bs
			cs.transform = Transform3D(xf.basis, xf.origin + Vector3(0.0, size.y * 0.5, 0.0))
			body.add_child(cs)
			stats["colliders"] += 1
		stats["pieces"] += xfs.size()
	stats["ms"] = Time.get_ticks_msec() - t0
	stats["records"] = records
