extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 3:
## `tiers` (4 stations: `lake`, `canyon`, `lip` [auto-paired with `ArOverlayPass`], `tread` —
## 100% terrestrial flora/fauna, `0` hexapods, `0` bioluminescence) and
## `greatchasm` (5 stations: `sill`, `bench`, `deep`, `headwall`, `eastrim` — strictly `0`
## natural surface water, sole Sill qanat cistern, dual-culture Deppo, 5.7 m 6-limbed `halite_sifter`s)
## (`godot/tests/wave3_tiers_greatchasm_test.gd`).

var passed: int = 0
var failed: int = 0
var _frame: int = 0
var _running: bool = false


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  " + label + (" (" + detail + ")" if detail != "" else ""))
	else:
		failed += 1
		print("FAIL  " + label + (" (" + detail + ")" if detail != "" else ""))


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_suite()
	return false


func _audit_tree_invariants(root: Node) -> Dictionary:
	var untextured_white := 0
	var emissive_mats := 0
	var label3ds := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3ds += 1
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			var mats: Array[Material] = []
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.material_override != null:
					mats.append(mi.material_override)
				elif mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						var m := mi.get_surface_override_material(si)
						if m == null:
							m = mi.mesh.surface_get_material(si)
						if m != null:
							mats.append(m)
			elif cur is MultiMeshInstance3D:
				var mmi := cur as MultiMeshInstance3D
				if mmi.material_override != null:
					mats.append(mmi.material_override)
				elif mmi.multimesh != null and mmi.multimesh.mesh != null:
					var mm_mesh := mmi.multimesh.mesh
					for si2: int in range(mm_mesh.get_surface_count()):
						var m2 := mm_mesh.surface_get_material(si2)
						if m2 != null:
							mats.append(m2)
			for mat: Material in mats:
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					if sm.emission_enabled and sm.emission_energy_multiplier > 0.001:
						emissive_mats += 1
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo and sm.albedo_texture == null:
						if sm.albedo_color.r > 0.92 and sm.albedo_color.g > 0.92 and sm.albedo_color.b > 0.92:
							untextured_white += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return {"untextured_white": untextured_white, "emissive": emissive_mats, "label3ds": label3ds}


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var tr_pass: Node3D = tb.get("tr_region_pass")
	var gc_pass: Node3D = tb.get("gc_region_pass")
	var ov_pass: Node3D = tb.get("ar_overlay_pass")
	_check(tr_pass != null and gc_pass != null and ov_pass != null, "Wave 3 passes attached to BiomeTestbed")
	if tr_pass == null or gc_pass == null or ov_pass == null:
		quit(1)
		return

	# 1. THE TIERS (4 stations: `lake`, `canyon`, `lip` + `ArOverlayPass`, `tread`)
	for sid: String in ["lake", "canyon", "lip", "tread"]:
		var ok_l := bool(tb.call("load_station", "tiers", sid))
		await process_frame
		var st: Dictionary = tr_pass.get("last_stats")
		_check(ok_l and int(st.get("ground_upgraded", 0)) >= 2, "tiers/%s loads & upgrades Terrain+FarTerrain" % sid)
		var stages: Array = st.get("stage_totals", [])
		_check(int(st.get("total_flora", 0)) >= 400 and stages.size() == 5 and int(stages[0]) > 0 and int(stages[4]) > 0,
			"tiers/%s all 5 horizontally-tiered flora stages populated" % sid, "total=%d" % int(st.get("total_flora", 0)))
		_check(int(st.get("hexapod_count", -1)) == 0 and int(st.get("fauna_total", 0)) >= 10,
			"tiers/%s 100%% terrestrial fauna (strictly 0 hexapods)" % sid)
		_check(int(st.get("buildings_placed", 0)) >= 3 and int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 2,
			"tiers/%s hydrated coyote.glb architecture, 5 trade goods & KHazardWorld hazards" % sid)

		var inv := _audit_tree_invariants(tr_pass)
		_check(int(inv["untextured_white"]) == 0 and int(inv["emissive"]) == 0 and int(inv["label3ds"]) == 0,
			"tiers/%s 0 untextured white surfaces, 0 biological emissive, 0 English Label3Ds" % sid)

		if sid == "lake":
			_check(int(st.get("travertine_pools", 0)) == 7 and int(st.get("shore_stacks", 0)) == 5,
				"tiers/lake 7 smooth travertine rimstone pools & 5 Black-Step shore stacks")
		elif sid == "canyon":
			tr_pass.call("set_flood_surge", 0.92)
			var fl_mi := tr_pass.get("_flood_stream_mi") as MeshInstance3D
			_check(fl_mi != null and fl_mi.position.y > 1.2, "tiers/canyon cyclic flash-flood surge raises canyon stream")
			tr_pass.call("set_flood_surge", 0.0)
		elif sid == "lip":
			var ov_st: Dictionary = ov_pass.get("last_stats")
			_check(int(st.get("waterfall_built", 0)) == 1 and int(ov_st.get("dike_fins_placed", 0)) >= 4 and int(ov_st.get("overlay_webs_built", 0)) >= 2,
				"tiers/lip 911 m waterfall paired automatically with ArOverlayPass basalt dikes & silk bridge-webs",
				"dikes=%d webs=%d" % [int(ov_st.get("dike_fins_placed", 0)), int(ov_st.get("overlay_webs_built", 0))])

	# 2. GREAT CHASM (5 stations: `sill`, `bench`, `deep`, `headwall`, `eastrim` — STRICTLY 0 natural surface water!)
	for sid2: String in ["sill", "bench", "deep", "headwall", "eastrim"]:
		var ok_g := bool(tb.call("load_station", "greatchasm", sid2))
		await process_frame
		var gst: Dictionary = gc_pass.get("last_stats")
		_check(ok_g and int(gst.get("ground_upgraded", 0)) >= 2, "greatchasm/%s loads & upgrades Terrain+FarTerrain" % sid2)
		_check(int(gst.get("natural_water_meshes", -1)) == 0, "greatchasm/%s STRICTLY 0 natural surface water meshes" % sid2)
		var gstages: Array = gst.get("stage_totals", [])
		_check(int(gst.get("total_flora", 0)) >= 120 and gstages.size() == 5 and int(gstages[0]) > 0 and int(gstages[4]) > 0,
			"greatchasm/%s all 5 flora growth stages populated" % sid2, "total=%d" % int(gst.get("total_flora", 0)))
		_check(int(gst.get("trade_cargo_placed", 0)) == 5 and int(gst.get("hazards_added", 0)) >= 2,
			"greatchasm/%s 5 trade goods & KHazardWorld hazards" % sid2)

		var ginv := _audit_tree_invariants(gc_pass)
		_check(int(ginv["untextured_white"]) == 0 and int(ginv["emissive"]) == 0 and int(ginv["label3ds"]) == 0,
			"greatchasm/%s 0 untextured white surfaces, 0 biological emissive, 0 English Label3Ds" % sid2)

		if sid2 == "sill":
			_check(int(gst.get("cistern_built", 0)) == 1 and int(gst.get("qanat_shafts", 0)) == 6 and int(gst.get("boundary_stones", 0)) == 7 and int(gst.get("buildings_placed", 0)) == 9,
				"greatchasm/sill dual Yuni/Coyote Deppo: 1 sole qanat cistern, 6 qanat shafts, 7 boundary stones & 9 buildings")
		elif sid2 == "deep":
			var fn_d: Dictionary = gst.get("fauna_species", {})
			_check(int(gst.get("cistern_built", 0)) == 0 and int(fn_d.get("halite_sifter", 0)) >= 4 and int(gst.get("ember_count", 0)) >= 20,
				"greatchasm/deep bone-dry komatiite/CO2 salt hollows: >=4 6-limbed 5.7 m halite_sifters & scarlet ember mats")
		elif sid2 == "eastrim":
			_check(int(gst.get("geodes_built", 0)) == 8, "greatchasm/eastrim 8 split amethyst-lined volcanic geode clusters")

	# 3. Night Zero-Glow Atmosphere Contract (`volumetric_fog_emission_energy == 0.0`)
	var sky_n: Object = tb.get("sky")
	if sky_n != null and sky_n.has_method("set_time_of_day"):
		sky_n.call("set_time_of_day", 1.5)
	elif sky_n != null:
		sky_n.set("hour", 1.5)
	await process_frame
	var env: Environment = sky_n.get("env") if sky_n != null else null
	if env != null:
		_check(not env.volumetric_fog_enabled and is_zero_approx(env.volumetric_fog_emission_energy),
			"Wave 3 night sky zero volumetric fog glow")

	print("WAVE 3 SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
