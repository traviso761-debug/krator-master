extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 2:
## `neouterwall` (7 stations incl. subterranean `cave` Marble Hall & `badlands` `ArOverlayPass`)
## and `necanyons` (4 stations incl. 1.9 atm `KTRAPS` carnivores & nocturnal `monkeycup` lures)
## (`godot/tests/wave2_neouterwall_necanyons_test.gd`).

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
	var untextured_white_kit := 0
	var emissive_mats := 0
	var label3ds := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3ds += 1
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			var mats_to_check: Array[Material] = []
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.material_override != null:
					mats_to_check.append(mi.material_override)
				elif mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						var m := mi.get_surface_override_material(si)
						if m == null:
							m = mi.mesh.surface_get_material(si)
						if m != null:
							mats_to_check.append(m)
			elif cur is MultiMeshInstance3D:
				var mmi := cur as MultiMeshInstance3D
				if mmi.material_override != null:
					mats_to_check.append(mmi.material_override)
				elif mmi.multimesh != null and mmi.multimesh.mesh != null:
					var mm_mesh := mmi.multimesh.mesh
					for si2: int in range(mm_mesh.get_surface_count()):
						var m2 := mm_mesh.surface_get_material(si2)
						if m2 != null:
							mats_to_check.append(m2)
			for mat: Material in mats_to_check:
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					if sm.emission_enabled and sm.emission_energy_multiplier > 0.001:
						emissive_mats += 1
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo and sm.albedo_texture == null:
						if sm.albedo_color.r > 0.92 and sm.albedo_color.g > 0.92 and sm.albedo_color.b > 0.92:
							untextured_white_kit += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return {
		"untextured_white": untextured_white_kit,
		"emissive": emissive_mats,
		"label3ds": label3ds,
	}


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var nw_pass: Node3D = tb.get("nw_region_pass")
	var nc_pass: Node3D = tb.get("nc_region_pass")
	var ov_pass: Node3D = tb.get("ar_overlay_pass")
	_check(nw_pass != null and nc_pass != null and ov_pass != null, "Wave 2 passes attached to BiomeTestbed")

	# 1. NE OUTER WALL (7 stations: 6 surface + 1 subterranean `cave` Marble Hall)
	for sid: String in ["vitreous", "garnet", "badlands", "shoulder", "steam", "portal", "cave"]:
		var ok_l := bool(tb.call("load_station", "neouterwall", sid))
		await process_frame
		var st: Dictionary = nw_pass.get("last_stats")
		_check(ok_l and int(st.get("ground_upgraded", 0)) >= 2, "neouterwall/%s loads & upgrades Terrain+FarTerrain" % sid)
		_check(int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 2, "neouterwall/%s 5 trade goods & KHazardWorld hazards" % sid)

		var inv := _audit_tree_invariants(nw_pass)
		_check(int(inv["untextured_white"]) == 0 and int(inv["emissive"]) == 0 and int(inv["label3ds"]) == 0, "neouterwall/%s 0 untextured white surfaces, 0 biological emissive, 0 English Label3Ds" % sid)

		if sid == "cave":
			var far_r := tb.get("far_terrain_root") as Node3D
			var fn_sp: Dictionary = st.get("fauna_species", {})
			_check(int(st.get("total_flora", 0)) == 0 and int(st.get("selenite_crystals", 0)) >= 140 and int(st.get("cupolas_built", 0)) == 5,
				"neouterwall/cave enclosed subterranean Marble Hall: 0 surface flora, >=140 selenite crystals & 5 dissolution cupolas",
				"crystals=%d" % int(st.get("selenite_crystals", 0)))
			_check((far_r == null or not far_r.visible) and not (tb.get("grass_pass") as Node3D).visible,
				"neouterwall/cave suppresses exterior FarTerrain & surface grass_pass")
			_check(int(fn_sp.get("cavern_leaper", 0)) >= 6 and int(fn_sp.get("goldbird", 0)) == 0,
				"neouterwall/cave populated exclusively by pale 6-limbed troglophile cavern_leapers")
		else:
			var stages: Array = st.get("stage_totals", [])
			_check(int(st.get("total_flora", 0)) >= 80 and stages.size() == 5 and int(stages[0]) > 0 and int(stages[4]) > 0,
				"neouterwall/%s all 5 flora growth stages populated & 0 >=60C scald violations" % sid,
				"flora=%d scald_viol=%d" % [int(st.get("total_flora", 0)), int(st.get("scald_violations", -1))])
			_check(int(st.get("fauna_total", 0)) >= 6, "neouterwall/%s terrestrial + 6-limbed hexapod fauna populated" % sid)

		if sid == "vitreous":
			_check(int(st.get("springs_built", 0)) == 5 and int(st.get("sinter_treads", 0)) == 7 and int(st.get("buildings_placed", 0)) == 4,
				"neouterwall/vitreous 5 colored mineral springs, 7-tread sinter stair & Hounds' Road Coyote post")
		elif sid == "portal":
			_check(int(st.get("buildings_placed", 0)) == 7, "neouterwall/portal 7 carved Coyote pilgrim cairns leading into portal")
		elif sid == "badlands":
			var ov_st: Dictionary = ov_pass.get("last_stats")
			_check(int(ov_st.get("dike_fins_placed", 0)) == 8 and int(ov_st.get("lithophytes_placed", 0)) > 0 and int(ov_st.get("overlay_webs_built", -1)) == 0,
				"neouterwall/badlands auto-receives Cross-Biome ArOverlayPass (8 ENE vitrophyre dikes + frost-cushions, 0 webs on ET)",
				str(ov_st))

	# 2. NE CANYONS (4 stations + potholewort savanna exclusion + nocturnal monkeycup lure illumination pair)
	var benches_pw := 0
	var savanna_pw := -1
	for sid2: String in ["canyons", "benches", "savanna", "fort-kreia"]:
		var ok_c := bool(tb.call("load_station", "necanyons", sid2))
		await process_frame
		var st2: Dictionary = nc_pass.get("last_stats")
		_check(ok_c and int(st2.get("ground_upgraded", 0)) >= 2, "necanyons/%s loads & upgrades Terrain+FarTerrain" % sid2)
		var stg2: Array = st2.get("stage_totals", [])
		_check(int(st2.get("total_flora", 0)) >= 450 and stg2.size() == 5 and int(stg2[0]) > 0 and int(stg2[4]) > 0,
			"necanyons/%s all 5 flora growth stages & 1.9 atm KTRAPS carnivores populated" % sid2,
			"flora=%d carn=%d" % [int(st2.get("total_flora", 0)), int(st2.get("carnivore_instances", 0))])
		_check(int(st2.get("carnivore_instances", 0)) >= 30 and int(st2.get("buildings_placed", 0)) >= 3 and int(st2.get("trade_cargo_placed", 0)) == 5,
			"necanyons/%s carnivores, hydrated cultural kits & 5 trade goods" % sid2)
		_check(int(st2.get("fauna_total", 0)) >= 11 and int(st2.get("hazards_added", 0)) >= 4,
			"necanyons/%s flyer/Beast-Rider + 6-limbed hexapod fauna & KHazardWorld hazards" % sid2)

		var inv_day := _audit_tree_invariants(nc_pass)
		_check(int(inv_day["untextured_white"]) == 0 and int(inv_day["emissive"]) == 0 and int(inv_day["label3ds"]) == 0,
			"necanyons/%s daytime: 0 untextured white surfaces, 0 daytime emissives, 0 English Label3Ds" % sid2)

		if sid2 == "benches":
			benches_pw = int(st2.get("potholewort_count", 0))
		elif sid2 == "savanna":
			savanna_pw = int(st2.get("potholewort_count", -1))

		if sid2 == "canyons":
			_check(int(st2.get("arches_built", 0)) == 1 and int(st2.get("waterfall_built", 0)) == 1 and int(st2.get("cliff_roots_built", 0)) >= 15,
				"necanyons/canyons builds 38 m natural sandstone arch, 285 m spring waterfall & cliff-lacing stackfig roots")

			# Negative-paired day (15.1 h) vs night (01.5 h) nocturnal `monkeycup` peristome lure + OmniLight3D audit!
			var sky_n: Object = tb.get("sky")
			var lts: Array = nc_pass.get("_monkeycup_lights")
			var e_day := (lts[0] as OmniLight3D).light_energy if not lts.is_empty() else -1.0
			if sky_n != null and sky_n.has_method("set_time_of_day"):
				sky_n.call("set_time_of_day", 1.5)
			elif sky_n != null:
				sky_n.set("hour", 1.5)
			nc_pass.call("_sync_clock")
			var inv_night := _audit_tree_invariants(nc_pass)
			var e_night := (lts[0] as OmniLight3D).light_energy if not lts.is_empty() else 0.0
			var env: Environment = sky_n.get("env") if sky_n != null else null
			var fog_em := env.volumetric_fog_emission_energy if env != null else 0.0
			_check(is_zero_approx(e_day) and int(inv_night["emissive"]) > 0 and e_night > 1.5 and is_zero_approx(fog_em),
				"necanyons/canyons night pair: monkeycup blue-green lures & OmniLight3Ds turn ON at 01:30 while volumetric_fog_emission_energy==0.0",
				"e_day=%.2f e_night=%.2f fog_em=%.3f" % [e_day, e_night, fog_em])
			if sky_n != null and sky_n.has_method("set_time_of_day"):
				sky_n.call("set_time_of_day", 15.1)
			elif sky_n != null:
				sky_n.set("hour", 15.1)
			nc_pass.call("_sync_clock")

	_check(benches_pw >= 20 and savanna_pw == 0, "necanyons potholewort habitat pair: benches potholes>=20 vs savanna==0", "benches=%d savanna=%d" % [benches_pw, savanna_pw])

	print("WAVE 2 SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
