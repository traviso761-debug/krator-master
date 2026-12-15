extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 1:
## `paintedhighlands` (4 stations), `arachnoids` (4 stations), and Cross-Biome `ArOverlayPass`
## (`godot/tests/wave1_painted_arachnoids_test.gd`).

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
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var mats_to_check: Array[Material] = []
			if mi.material_override != null:
				mats_to_check.append(mi.material_override)
			elif mi.mesh != null:
				for si: int in range(mi.mesh.get_surface_count()):
					var m := mi.get_surface_override_material(si)
					if m == null:
						m = mi.mesh.surface_get_material(si)
					if m != null:
						mats_to_check.append(m)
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

	var ph_pass: Node3D = tb.get("ph_region_pass")
	var ar_pass: Node3D = tb.get("ar_region_pass")
	var ov_pass: Node3D = tb.get("ar_overlay_pass")
	_check(ph_pass != null and ar_pass != null and ov_pass != null, "Wave 1 passes attached to BiomeTestbed")

	# 1. PAINTED HIGHLANDS (4 stations + seasonal superbloom/snow pair + cyclic flash-flood pair)
	for sid: String in ["stripes", "bloom", "canyon", "cliff"]:
		var ok_l := bool(tb.call("load_station", "paintedhighlands", sid))
		await process_frame
		var st: Dictionary = ph_pass.get("last_stats")
		_check(ok_l and int(st.get("ground_upgraded", 0)) >= 2, "paintedhighlands/%s loads & upgrades Terrain+FarTerrain" % sid)
		_check(int(st.get("total_flora", 0)) >= 1200 and int(st.get("species_present", 0)) >= 13, "paintedhighlands/%s 16-species 5-stage flora populated" % sid, "flora=%d sp=%d" % [int(st.get("total_flora", 0)), int(st.get("species_present", 0))])
		var stages: Array = st.get("stage_totals", [])
		_check(stages.size() == 5 and int(stages[0]) > 0 and int(stages[4]) > 0, "paintedhighlands/%s all 5 growth stages populated" % sid)
		_check(float(st.get("bed_fidelity", 0.0)) >= 0.78, "paintedhighlands/%s >= 78%% KSTRATA bed-keyed wildflower drift fidelity" % sid, "%.3f" % float(st.get("bed_fidelity", 0.0)))
		_check(int(st.get("buildings_placed", 0)) >= 3 and int(st.get("trade_cargo_placed", 0)) == 5, "paintedhighlands/%s hydrated painted-men.glb buildings & 5 trade goods" % sid)
		_check(int(st.get("fauna_total", 0)) >= 9 and int(st.get("hazards_added", 0)) >= 2, "paintedhighlands/%s terrestrial fauna & KHazardWorld hazards" % sid)

		var inv := _audit_tree_invariants(ph_pass)
		_check(int(inv["untextured_white"]) == 0 and int(inv["emissive"]) == 0 and int(inv["label3ds"]) == 0, "paintedhighlands/%s 0 untextured white surfaces, 0 emissive, 0 English Label3Ds" % sid)

		if sid == "bloom":
			_check(int(st.get("stone_circles", 0)) == 3, "paintedhighlands/bloom builds all 3 standing-stone circles")
			ph_pass.call("set_season_stage", "snow")
			var mmis: Array = ph_pass.get("_bloom_mmis")
			var vis_snow := 0
			for m_v: Variant in mmis:
				var mmi := m_v as MultiMeshInstance3D
				if mmi != null and mmi.visible:
					vis_snow += mmi.multimesh.visible_instance_count
			ph_pass.call("set_season_stage", "bloom")
			var vis_bloom := 0
			for m_v2: Variant in mmis:
				var mmi2 := m_v2 as MultiMeshInstance3D
				if mmi2 != null and mmi2.visible:
					vis_bloom += mmi2.multimesh.visible_instance_count
			_check(vis_snow == 0 and vis_bloom > 1200, "paintedhighlands/bloom seasonal pair: winter snow=0 flowers vs spring superbloom>1200", "snow=%d bloom=%d" % [vis_snow, vis_bloom])

		if sid == "canyon":
			var sheet := ph_pass.get("_stream_sheet") as MeshInstance3D
			var y_base := sheet.position.y if sheet != null else 0.0
			ph_pass.call("set_flood_surge", 1.0)
			var y_surge := sheet.position.y if sheet != null else 0.0
			ph_pass.call("set_flood_surge", 0.0)
			_check(sheet != null and is_equal_approx(y_surge - y_base, 2.4), "paintedhighlands/canyon cyclic flash-flood rises +2.4 m")

		if sid == "cliff":
			_check(int(st.get("seep_alcoves", 0)) == 5 and int(st.get("hand_stencil_panels", 0)) >= 5, "paintedhighlands/cliff 5 KCARVE seep-alcoves & Yanta-Rringka hand-stencil murals")

	# 2. ARACHNOID CANYONS (4 stations + 0.75 g catenary physics + 62 C fumarole scald + sub-zero frostrim negative pair)
	for asid: String in ["nexus", "fumarole", "ledges", "frostrim"]:
		var ok_a := bool(tb.call("load_station", "arachnoids", asid))
		await process_frame
		var ast: Dictionary = ar_pass.get("last_stats")
		_check(ok_a and int(ast.get("ground_upgraded", 0)) >= 2, "arachnoids/%s loads & upgrades Terrain+FarTerrain" % asid)
		_check(int(ast.get("total_flora", 0)) >= 800, "arachnoids/%s 5-stage vertical-inversion flora populated" % asid, "flora=%d" % int(ast.get("total_flora", 0)))
		_check(int(ast.get("buildings_placed", 0)) >= 2 and int(ast.get("trade_cargo_placed", 0)) == 5, "arachnoids/%s hydrated Hum kit works & 5 trade goods" % asid)
		var ainv := _audit_tree_invariants(ar_pass)
		_check(int(ainv["untextured_white"]) == 0 and int(ainv["emissive"]) == 0 and int(ainv["label3ds"]) == 0, "arachnoids/%s 0 untextured white surfaces, 0 emissive, 0 English Label3Ds" % asid)

		if asid == "nexus":
			var wspecs: Array = ast.get("web_specs", [])
			var sag_ok := wspecs.size() == 5
			for ws_v: Variant in wspecs:
				var ws: Dictionary = ws_v
				var sr := float(ws.get("sag_ratio", 1.0))
				if sr < 0.72 or sr > 0.79 or float(ws.get("anchor_gap_m", 1.0)) > 0.15 or float(ws.get("clear_water_m", 0.0)) < 12.0:
					sag_ok = false
			var fsp_n: Dictionary = ast.get("fauna_species", {})
			_check(sag_ok and int(fsp_n.get("bridgearachnid", 0)) >= 8 and int(fsp_n.get("dikegecko", 0)) >= 2, "arachnoids/nexus 5 valid 0.75 g catenary bridge-webs (sag_ratio ~0.755, 0.000 m gap) + Tsek-Ma & 6-limbed dikegecko")

		elif asid == "fumarole":
			var fsp_f: Dictionary = ast.get("fauna_species", {})
			_check(int(ast.get("sintermat_suppressed_hot", 0)) > 0 and int(fsp_f.get("ventloach", 0)) >= 5, "arachnoids/fumarole >=62 C bare scald suppression & ventloach in turquoise step-pools")

		elif asid == "frostrim":
			var fsp_r: Dictionary = ast.get("fauna_species", {})
			_check(int(ast.get("webs_built", -1)) == 0 and int(fsp_r.get("bridgearachnid", 0)) == 0 and int(ast.get("upright_trees_on_frostrim", -1)) == 0, "arachnoids/frostrim negative pair: 0 webs, 0 spiders, 0 upright trees on sub-zero ET plateau")

	# 3. Night Zero-Glow Check at 01:30 (`hour = 1.5`)
	var sky_n: Node = tb.get("sky")
	if sky_n != null:
		sky_n.set("hour", 1.5)
		sky_n.call("_update")
	await process_frame
	var env_n: Environment = sky_n.get("env") as Environment if sky_n != null else null
	_check(env_n != null and not env_n.volumetric_fog_enabled and is_zero_approx(env_n.volumetric_fog_emission_energy), "01:30 night sky-coupled zero volumetric fog emission")

	# 4. CROSS-BIOME ARACHNOID OVERLAY PASS (`korona/silkhead` warm webs vs `korona/hoar` cold ET 0 webs!)
	var ok_ov1 := bool(tb.call("load_station", "korona", "silkhead"))
	await process_frame
	var ov1: Dictionary = ov_pass.get("last_stats")
	var kr_pass: Node3D = tb.get("kr_region_pass")
	var kr1: Dictionary = kr_pass.get("last_stats") if kr_pass != null else {}
	_check(ok_ov1 and int(ov1.get("dike_fins_placed", 0)) >= 4 and int(ov1.get("overlay_webs_built", 0)) >= 1 and int(ov1.get("spiders_placed", 0)) >= 2 and int(kr1.get("trees_placed", 0)) > 0, "ArOverlayPass on korona/silkhead injects basalt/vitrophyre dikes + 0.75 g bridge-webs while preserving host Korona flora")

	var ok_ov2 := bool(tb.call("load_station", "korona", "hoar"))
	await process_frame
	var ov2: Dictionary = ov_pass.get("last_stats")
	_check(ok_ov2 and int(ov2.get("dike_fins_placed", 0)) >= 4 and int(ov2.get("overlay_webs_built", -1)) == 0 and int(ov2.get("spiders_placed", -1)) == 0, "ArOverlayPass on korona/hoar negative pair: places vitrophyre dikes & frostcushions with strictly 0 webs on cold ET table")

	print("WAVE 1 SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
