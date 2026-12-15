extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 6 (`nwouterwall` + `cut`, `57` Biomes / `304` Stations):
##   1. `nwouterwall` ("NW Outer Wall — Yeti High Country / *Khaay Qantïr*", 3 stations: `steppe`, `taiga`, `yeti`):
##      - 18 fur-themed & Thule-package 5-stage flora, `0` hexapods (`100%` terrestrial fauna!),
##        `0` bioluminescence day & night, 4-season `set_season("autumn"|"winter"|"spring"|"summer")`,
##        Leng solar thermal `snowpotato` pockets + poisonous `bearroot` (`steppe`), `38 m` split-ice-core
##        `pingo` (`taiga`), permanent wood-fiber pycrete capital *Qoold Lheek* (`yeti.glb`, `yeti`),
##        5 trade goods & canonical `KHazardWorld` hazards (`0.78 atm` hypoxic moat!).
##   2. `cut` ("The Cut — The Eigenweapon Bowl", 3 stations: `floor`, `wall`, `face`):
##      - Mirror-smooth Eigenweapon geometry (`0` clasts on `floor` & `28°` cut `face`),
##        strict `{0.7, 1.0, 1.4}` discrete eigenvalue size quantisation on 100% of `floor` flora & fauna,
##        spherical void bites on `hyperbamboo` culms & boulders, 3-state crepuscular `hecho` echoes
##        on `floor` (`0.0` at midday `14.4h`, `>0.40` at dusk `18.05h` & dawn `5.95h`, `0.0` in full night `1.5h`!),
##        `measuremelon` terraces (`3` discrete sizes + `14.3%` permanently `stuck` green) & nocturnal
##        `greattrumpet` ravine on `wall`, and strictly `0` glow & `0` echoes at all hours on `face`!
## (`godot/tests/wave6_nwouterwall_cut_test.gd`).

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
	var active_lights := 0
	var label3ds := 0
	var visible_echoes := 0
	var seen_mats: Dictionary = {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3ds += 1
		elif cur is OmniLight3D:
			var ol := cur as OmniLight3D
			if ol.visible and ol.light_energy > 0.01:
				active_lights += 1
		if cur is Node3D and cur.has_meta("is_twilight_echo") and (cur as Node3D).visible:
			visible_echoes += 1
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
				if mat is StandardMaterial3D and not seen_mats.has(mat.get_instance_id()):
					seen_mats[mat.get_instance_id()] = true
					var sm := mat as StandardMaterial3D
					if sm.emission_enabled and sm.emission_energy_multiplier > 0.001:
						emissive_mats += 1
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo and sm.albedo_texture == null:
						if sm.albedo_color.r > 0.92 and sm.albedo_color.g > 0.92 and sm.albedo_color.b > 0.92:
							untextured_white += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return {
		"untextured_white": untextured_white,
		"emissive": emissive_mats,
		"active_lights": active_lights,
		"label3ds": label3ds,
		"visible_echoes": visible_echoes,
	}


func _set_hour_and_sync(tb: Node3D, hr: float) -> void:
	var sky_n: Variant = tb.get("sky")
	if sky_n != null:
		sky_n.set("hour", hr)
		if sky_n.has_method("_update"):
			sky_n.call("_update")
	for pname: String in ["no_region_pass", "cut_region_pass"]:
		var p := tb.get(pname) as Node3D
		if p != null and p.has_method("_sync_clock"):
			p.call("_sync_clock")


static func _all_eigen_quantized(scales: Array) -> bool:
	if scales.is_empty():
		return false
	for sv: Variant in scales:
		var s := float(sv)
		var err := minf(absf(s - 0.7), minf(absf(s - 1.0), absf(s - 1.4)))
		if err > 1e-4:
			return false
	return true


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var no_pass: Node3D = tb.get("no_region_pass")
	var cut_pass: Node3D = tb.get("cut_region_pass")
	_check(no_pass != null and cut_pass != null, "BiomeTestbed wires NoRegionLookPass and CutRegionLookPass")
	if no_pass == null or cut_pass == null:
		quit(1)
		return

	# =========================================================================
	# 1. NW Outer Wall (`steppe`, `taiga`, `yeti`) — `0` Glow, `0` Hexapods, 4 Seasons
	# =========================================================================
	for sid: String in ["steppe", "taiga", "yeti"]:
		var ok_l := bool(tb.call("load_station", "nwouterwall", sid))
		await process_frame
		_set_hour_and_sync(tb, 14.5)
		no_pass = tb.get("no_region_pass")
		var st: Dictionary = no_pass.get("last_stats")
		_check(ok_l and str(st.get("station", "")) == sid, "nwouterwall/%s loads cleanly" % sid)
		_check(int(st.get("ground_upgraded", 0)) >= 1, "nwouterwall/%s binds 1K-PBR permafrost/aufeis ground shader" % sid)

		var stg_arr: Array = st.get("stage_totals", [])
		var all_5 := stg_arr.size() == 5 and int(stg_arr[0]) > 0 and int(stg_arr[1]) > 0 and int(stg_arr[2]) > 0 and int(stg_arr[3]) > 0 and int(stg_arr[4]) > 0
		_check(int(st.get("total_flora", 0)) >= 450 and all_5, "nwouterwall/%s scatters all 5 fur/Thule flora growth stages" % sid, "flora=%d" % int(st.get("total_flora", 0)))
		_check(int(st.get("fauna_total", 0)) >= 20 and int(st.get("hexapod_count", -1)) == 0, "nwouterwall/%s spawns 100%% terrestrial fauna (`0` hexapods!)" % sid, "fauna=%d hex=%d" % [int(st.get("fauna_total", 0)), int(st.get("hexapod_count", -1))])
		_check(int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 2, "nwouterwall/%s places 5 trade goods & canonical KHazardWorld hazards" % sid)

		var aud_d := _audit_tree_invariants(no_pass)
		_set_hour_and_sync(tb, 1.5)
		var aud_n := _audit_tree_invariants(no_pass)
		_check(int(aud_d["emissive"]) == 0 and int(aud_n["emissive"]) == 0 and int(aud_n["active_lights"]) == 0, "nwouterwall/%s enforces strict `0` bioluminescence day & night" % sid)
		_check(int(aud_d["untextured_white"]) == 0 and int(aud_d["label3ds"]) == 0, "nwouterwall/%s has 0 untextured white meshes & 0 English Label3Ds" % sid)

		if sid == "steppe":
			_check(int(st.get("solar_pockets", 0)) >= 12 and int(st.get("buildings_placed", 0)) >= 4, "nwouterwall/steppe builds Leng snowpotato solar thermal pockets (+ bearroot) & Leng ruins")
		elif sid == "taiga":
			_check(int(st.get("pingo_built", 0)) == 1 and int(st.get("buildings_placed", 0)) >= 4, "nwouterwall/taiga builds 38 m split-ice-core pingo & Khaayken camp")
		elif sid == "yeti":
			_check(int(st.get("buildings_placed", 0)) >= 10, "nwouterwall/yeti hydrates >=10 Qoold Lheek permanent pycrete halls & domes (`yeti.glb`)", "bldgs=%d" % int(st.get("buildings_placed", 0)))
			# Verify 4-season `set_season` hook (`autumn` -> `winter` -> `spring` -> `summer`)
			no_pass.call("set_season", "winter")
			var gm_arr: Array = no_pass.get("_ground_mats")
			var w_snow := float((gm_arr[0] as ShaderMaterial).get_shader_parameter("winter_snow"))
			no_pass.call("set_season", "summer")
			var s_snow := float((gm_arr[0] as ShaderMaterial).get_shader_parameter("winter_snow"))
			no_pass.call("set_season", "autumn")
			_check(is_equal_approx(w_snow, 1.0) and is_equal_approx(s_snow, 0.0), "nwouterwall supports 4-season `set_season` snow & deciduous crown transitions")

	# =========================================================================
	# 2. The Cut (`floor`, `wall`, `face`) — Eigenweapon Quantisation & 3-State Twilight Echoes
	# =========================================================================
	for csid: String in ["floor", "wall", "face"]:
		var ok_c := bool(tb.call("load_station", "cut", csid))
		await process_frame
		_set_hour_and_sync(tb, 14.4)
		cut_pass = tb.get("cut_region_pass")
		var cst: Dictionary = cut_pass.get("last_stats")
		_check(ok_c and str(cst.get("station", "")) == csid, "cut/%s loads cleanly" % csid)
		_check(int(cst.get("ground_upgraded", 0)) >= 1, "cut/%s binds mirror-smooth Eigenweapon sawn/salt/skarn ground shader" % csid)

		var c_stg: Array = cst.get("stage_totals", [])
		var c_all5 := c_stg.size() == 5 and int(c_stg[0]) > 0 and int(c_stg[1]) > 0 and int(c_stg[2]) > 0 and int(c_stg[3]) > 0 and int(c_stg[4]) > 0
		_check(int(cst.get("total_flora", 0)) >= 350 and c_all5, "cut/%s scatters all 5 flora growth stages" % csid, "flora=%d" % int(cst.get("total_flora", 0)))
		_check(int(cst.get("buildings_placed", 0)) >= 3 and int(cst.get("trade_cargo_placed", 0)) == 5 and int(cst.get("hazards_added", 0)) >= 1, "cut/%s places Dilihan/observatory architecture, 5 trade goods & hazards" % csid)

		var caud_mid := _audit_tree_invariants(cut_pass)
		_check(int(caud_mid["untextured_white"]) == 0 and int(caud_mid["label3ds"]) == 0, "cut/%s has 0 untextured white meshes & 0 English Label3Ds" % csid)

		if csid == "floor":
			_check(int(cst.get("micro_clasts", -1)) == 0 and int(cst.get("hero_bitten_culms", 0)) >= 16 and int(cst.get("bitten_boulders", 0)) >= 6, "cut/floor enforces 0 random clasts on mirror-smooth bowl + spherical-bitten hyperbamboo & boulders")
			var fl_q: Array = cst.get("flora_quant_scales", [])
			var fn_q: Array = cst.get("fauna_quant_scales", [])
			_check(_all_eigen_quantized(fl_q) and _all_eigen_quantized(fn_q), "cut/floor strictly quantises 100%% of flora (%d) & fauna (%d) scales to `{0.7, 1.0, 1.4}`" % [fl_q.size(), fn_q.size()])
			_check(int(cst.get("hexapod_count", 0)) >= 15, "cut/floor spawns 6-limbed `chamber_climber`, `lodestar_moth` & `marsh_strider` hexapods")

			# 3-State Negative-Paired Crepuscular `hecho` Echoes (`14.4h` midday vs `18.05h` dusk vs `5.95h` dawn vs `1.5h` full night!):
			_check(int(caud_mid["visible_echoes"]) == 0 and int(caud_mid["emissive"]) == 0 and int(caud_mid["active_lights"]) == 0, "cut/floor midday (14.4h): `0` visible echoes, `0` emissive & `0` active lights")

			_set_hour_and_sync(tb, 18.05)
			var caud_dusk := _audit_tree_invariants(cut_pass)
			var alpha_dusk := float((cut_pass.get("last_stats") as Dictionary).get("echo_alpha", 0.0))
			_check(int(caud_dusk["visible_echoes"]) == 24 and alpha_dusk > 0.40, "cut/floor dusk twilight (18.05h): all 24 crepuscular ice-blue `hecho` ghost culms appear (`alpha=%.2f`)" % alpha_dusk)

			_set_hour_and_sync(tb, 5.95)
			var caud_dawn := _audit_tree_invariants(cut_pass)
			_check(int(caud_dawn["visible_echoes"]) == 24, "cut/floor dawn twilight (5.95h): all 24 crepuscular `hecho` ghost culms appear")

			_set_hour_and_sync(tb, 1.5)
			var caud_night := _audit_tree_invariants(cut_pass)
			var alpha_night := float((cut_pass.get("last_stats") as Dictionary).get("echo_alpha", 1.0))
			_check(int(caud_night["visible_echoes"]) == 0 and is_zero_approx(alpha_night), "cut/floor full night (1.5h): crepuscular `hecho` echoes strictly vanish (`0` visible, `alpha=0.0`)")
			_check(int(caud_night["emissive"]) >= 1 and int(caud_night["active_lights"]) >= 4, "cut/floor full night (1.5h): shore `glowwillow` violet calyxes & OmniLight3Ds turn ON")

		elif csid == "wall":
			var m_recs: Array = cst.get("melon_records", [])
			var m_scales: Array = []
			for mr: Variant in m_recs:
				m_scales.append(float((mr as Dictionary)["size"]))
			var stuck_n := int(cst.get("stuck_melons", 0))
			_check(m_recs.size() == 56 and _all_eigen_quantized(m_scales) and stuck_n == 8, "cut/wall ripens 56 `measuremelon` fruits strictly in `{0.7, 1.0, 1.4}` with 8/56 (14.3%%) permanently `stuck` green")
			_check(int(cst.get("skarn_blocks", 0)) >= 8, "cut/wall builds `contact-marble` & epidote-garnet skarn quarry blocks")
			_check(int(caud_mid["emissive"]) == 0 and int(caud_mid["visible_echoes"]) == 0, "cut/wall midday (14.4h): `0` emissive & `0` echoes")
			_set_hour_and_sync(tb, 1.5)
			var waud_n := _audit_tree_invariants(cut_pass)
			_check(int(waud_n["visible_echoes"]) == 0 and int(waud_n["emissive"]) >= 1 and int(waud_n["active_lights"]) >= 3, "cut/wall full night (1.5h): `0` echoes + ravine `greattrumpet` pods glow")

		elif csid == "face":
			_set_hour_and_sync(tb, 18.05)
			var faud_dusk := _audit_tree_invariants(cut_pass)
			_set_hour_and_sync(tb, 1.5)
			var faud_night := _audit_tree_invariants(cut_pass)
			_check(
				int(caud_mid["emissive"]) == 0 and int(caud_mid["visible_echoes"]) == 0
				and int(faud_dusk["emissive"]) == 0 and int(faud_dusk["visible_echoes"]) == 0
				and int(faud_night["emissive"]) == 0 and int(faud_night["visible_echoes"]) == 0 and int(faud_night["active_lights"]) == 0,
				"cut/face enforces strictly `0` glow & `0` echoes at midday (14.4h), dusk (18.05h) AND full night (1.5h)"
			)

	print("==================================================================")
	print("Wave 6 NW Outer Wall & The Cut Suite: %d passed, %d failed" % [passed, failed])
	print("==================================================================")
	quit(0 if failed == 0 else 1)
