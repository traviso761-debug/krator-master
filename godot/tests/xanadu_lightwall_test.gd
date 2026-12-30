extends SceneTree
## Audit for full HTML-exported Lāitwāl (`xanadu/xa_lightwall_mount.gd` + `xa_lightwall_town.gd`)
## on the drawn Xanadu sphere with carved local Sinter Lake cove. Every positive is paired with a negative.
## Run:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tests/xanadu_lightwall_test.gd -- --drawn --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-strongbow --no-town-lods --no-grass --no-rocks --no-oh --no-twins-sites --no-gh

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaLightwallMount := preload("res://xanadu/xa_lightwall_mount.gd")

var passes := 0
var fails := 0
var ticks := 0
var done := false
var region: RefCounted = null
var anchor: Node3D = null
var lw: RefCounted = null
var seat_sc := Vector2.ZERO


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("" if detail == "" else "  [" + detail + "]"))
	else:
		fails += 1
		print("FAIL  ", label, "  (", detail, ")")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		ok("drawn ground loaded", false, "missing godot/data/xanadu-drawn")
		quit(1)
		return
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	root.add_child(anchor)
	var tr := Node3D.new()
	tr.name = "TerrainRoot"
	anchor.add_child(tr)
	var wr := Node3D.new()
	wr.name = "WaterRoot"
	anchor.add_child(wr)
	region.set("anchor", anchor)
	region.call("build", tr, wr)
	var cove_info := XaLightwallMount.register_cove(region)
	ok("native organic cove registered before carve_rivers", str(cove_info.get("id", "")) == "xd.laitwal.cove", str(cove_info))
	region.call("carve_rivers")

	lw = XaLightwallMount.new()
	lw.set("auto", false)
	var ok_setup := bool(lw.call("setup", region, anchor, []))
	ok("XaLightwallMount setup loads full HTML export", ok_setup, str(lw.get("stats")))
	if not ok_setup:
		quit(1)
		return
	var cut: Dictionary = lw.get("cut_record")
	ok("cut_record built for bench + wall + local cove", not cut.is_empty(), str(cut.get("key", "")))
	var all_cuts: Array = (region.get("town_cuts") as Array).duplicate()
	all_cuts.append(cut)
	region.call("set_town_cuts", all_cuts)
	seat_sc = lw.get("seat_sc")
	region.call("rebase_to", seat_sc.x, seat_sc.y)


func _physics_process(_dt: float) -> bool:
	if done:
		print("\n=== XANADU LIGHTWALL TEST: %d PASS, %d FAIL ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	ticks += 1
	if ticks < 4:
		return false
	done = true
	_run()
	return false


func _run() -> void:
	lw.call("mount_now")
	var st: Dictionary = (lw.get("stats") as Dictionary).get("built", {})
	var nd: Node3D = lw.get("node")
	ok("full Laitwal mounted with 0 massing boxes (> 600 lots)",
		nd != null and int(st.get("lots_placed", 0)) > 600 and int(st.get("massing_lots", -1)) == 0,
		JSON.stringify(st))
	ok("4 Glazier wall bands & flanking fields built (water owned by native laguna)",
		int(st.get("wall_bands", 0)) == 4 and int(st.get("fields", 0)) >= 120 and not bool(st.get("cove_water", true)),
		"wall_bands=%s fields=%s cove_mesh=%s" % [str(st.get("wall_bands")), str(st.get("fields")), str(st.get("cove_water"))])

	# Verify native organic cove basin carved & registered in lake_at, breaking xd.river.18 cleanly
	var datum_m := float(lw.get("datum_m"))
	var cove_water_y := datum_m - 0.2
	var cove_bed_y := float(region.call("height_at", seat_sc.x, seat_sc.y + 655.0))
	var lk_in: Dictionary = region.call("lake_at", seat_sc.x, seat_sc.y + 655.0)
	ok("native cove bed carved below water plane & registered in lake_at",
		cove_bed_y < cove_water_y - 3.0 and str(lk_in.get("id", "")) == "xd.laitwal.cove",
		"bed=%.2f water=%.2f lake=%s" % [cove_bed_y, cove_water_y, str(lk_in.get("id", ""))])
	var shore_y := float(region.call("height_at", seat_sc.x, seat_sc.y + 390.0))
	var lk_out: Dictionary = region.call("lake_at", seat_sc.x, seat_sc.y + 390.0)
	ok("Negative: bench shore north of cove stays dry above water",
		shore_y > cove_water_y + 0.8 and lk_out.is_empty(),
		"shore=%.2f water=%.2f lake=%s" % [shore_y, cove_water_y, str(lk_out.get("id", ""))])
	var riv18_in_cove := 0
	var riv18_found := false
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		if str(S.get("id", "")) != "xd.river.18":
			continue
		riv18_found = true
		for run_v: Variant in (region.call("stream_runs", S) as Array):
			for p_v: Variant in (run_v as Array):
				var p: Array = p_v
				var lk_p: Dictionary = region.call("lake_at", float(p[0]), float(p[1]))
				if str(lk_p.get("id", "")) == "xd.laitwal.cove":
					riv18_in_cove += 1
	ok("stream_runs breaks xd.river.18 outside xd.laitwal.cove (0 river points in lake)",
		riv18_found and riv18_in_cove == 0,
		"found=%s in_cove=%d" % [str(riv18_found), riv18_in_cove])

	# Verify bench lot seating & negative far up cliff
	var laid: Dictionary = lw.get("laid")
	var lots: Array = laid.get("lots", [])
	var max_bench_err := 0.0
	var worst := ""
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("kind", "")) != "lot":
			continue
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := datum_m + float(L["y"])
		var gh := float(region.call("height_at", seat_sc.x + lx, seat_sc.y + lz))
		var err := absf(ly - (gh + 0.12))
		if err > max_bench_err:
			max_bench_err = err
			worst = str(L.get("id", ""))
	ok("every bench lot seated within 0.3 m of cut ground", max_bench_err <= 0.30,
		"max_err=%.3f m (%s)" % [max_bench_err, worst])
	var cliff_h := float(region.call("height_at", seat_sc.x, seat_sc.y - 600.0))
	ok("Negative: un-cut cliff 600 m north is > 50 m above bench", (cliff_h - datum_m) > 50.0,
		"cliff_diff=%.1f m" % (cliff_h - datum_m))

	# Verify colliders & flora keep-out
	var col_n := nd.find_children("*", "CollisionShape3D", true, false).size() if nd != null else 0
	ok("collision shapes present across built city", col_n >= 400, "colliders=%d" % col_n)

	# Verify Lāitwāl hero Assay Hall interior, stations, 0 trimesh, unlocked doors & city furniture
	var hero_root := nd.get_node_or_null("LaitwalHeroInteriors") if nd != null else null
	var has_hall := hero_root != null and hero_root.get_node_or_null("GlazierGlassworksAssayHall_Floor") != null
	var has_kiln := hero_root != null and hero_root.get_node_or_null("LaitwalMoonglassKiln") != null
	var has_wheel := hero_root != null and hero_root.get_node_or_null("LaitwalLapidaryWheel") != null
	var trimesh_n := 0
	if hero_root != null:
		for cs_v: Variant in hero_root.find_children("*", "CollisionShape3D", true, false):
			if (cs_v as CollisionShape3D).shape is ConcavePolygonShape3D:
				trimesh_n += 1
	ok("GlazierGlassworksAssayHall + kiln + lapidary wheel built with 0 trimesh",
		has_hall and has_kiln and has_wheel and trimesh_n == 0,
		"hall=%s kiln=%s wheel=%s trimesh=%d hi=%s" % [str(has_hall), str(has_kiln), str(has_wheel), trimesh_n, str(st.get("hero_interiors", {}))])
	var bldgs_lw := nd.get_node_or_null("Buildings") if nd != null else null
	var drig_lw: Dictionary = bldgs_lw.get_meta("door_rig", {}) if (bldgs_lw != null and bldgs_lw.has_meta("door_rig")) else {}
	var doors_lw: Array = drig_lw.get("doors", [])
	var locked_lw := 0
	for ent_v: Variant in doors_lw:
		if bool((ent_v as Dictionary).get("locked", false)) or bool(((ent_v as Dictionary).get("rec", {}) as Dictionary).get("locked", false)):
			locked_lw += 1
	ok("Laitwal door_rig has > 200 doors and 0 locked",
		doors_lw.size() > 200 and locked_lw == 0,
		"doors=%d locked=%d" % [doors_lw.size(), locked_lw])
	ok("Laitwal bench interiors furnished (> 10000 pieces)",
		int(st.get("furniture_pieces", 0)) > 10000,
		"furniture_pieces=%s" % str(st.get("furniture_pieces", 0)))

	var fake_obj := RefCounted.new()
	var sc := GDScript.new()
	sc.source_code = "extends RefCounted\nvar trail_bins := {}\n"
	sc.reload()
	fake_obj.set_script(sc)
	lw.call("keep_plants", fake_obj)
	var tb: Dictionary = fake_obj.get("trail_bins")
	var bin_in := tb.has(Vector2i(floori(seat_sc.x / 4.0), floori((seat_sc.y + 40.0) / 4.0)))
	var bin_out := tb.has(Vector2i(floori((seat_sc.x + 1500.0) / 4.0), floori((seat_sc.y + 1500.0) / 4.0)))
	ok("keep_plants blocks inside town & negative allows 2.1 km outside", tb.size() > 50000 and bin_in and not bin_out,
		"bins=%d in=%s out=%s" % [tb.size(), str(bin_in), str(bin_out)])

	# Verify mounted full embodied PlacedLightwallSim on KTown*
	var sim_lw: Node3D = lw.get("sim")
	lw.call("tick", 0.25, 30.0, 10.5, anchor.global_transform * (lw.get("xf") as Transform3D) * Vector3(0.0, datum_m + 5.0, -200.0))
	var km_lw: RefCounted = sim_lw.get("kmoney") if sim_lw != null else null
	var lr_lw: Dictionary = sim_lw.call("get_ledger_report") if sim_lw != null else {}
	var ma_lw: Array = (km_lw.call("check") as Array) if km_lw != null else ["no_kmoney"]
	ok("PlacedLightwallSim mounted with >= 600 embodied citizens, KMoney & balanced ledger",
		sim_lw != null and (sim_lw.get("citizens") as Array).size() >= 600 and bool(lr_lw.get("ok", false)) and ma_lw.is_empty(),
		"cits=%d ledger=%s money_bad=%s" % [(sim_lw.get("citizens") as Array).size() if sim_lw != null else 0, str(lr_lw), str(ma_lw)])

	# Verify mount_r / drop_r lifecycle
	var mount_r := float(lw.get("mount_r"))
	var drop_r := float(lw.get("drop_r"))
	var c_g: Vector3 = anchor.global_transform * (lw.get("xf") as Transform3D) * (lw.get("centre_local") as Vector3)
	lw.call("update", c_g)
	ok("stays mounted inside mount_r (%.0f m)" % mount_r, lw.get("node") != null, "")
	lw.call("update", c_g + Vector3(drop_r + 1200.0, 0.0, 0.0))
	var ppl_lw: Node3D = lw.get("people")
	ok("drops past drop_r (%.0f m) and puts LightwallPeople to sleep without losing sim books" % drop_r,
		lw.get("node") == null and int((lw.get("stats") as Dictionary).get("dropped", 0)) == 1 and ppl_lw != null and not ppl_lw.visible,
		str(lw.get("stats")))
