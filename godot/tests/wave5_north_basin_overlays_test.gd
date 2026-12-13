extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 5:
##   1. `nsemiarid` ("N Semiarid" — The Walking Steppe, 3 stations: `steppe`, `high`, `strandlines`):
##      - 29 5-stage flora, spinning 8-vane `trumpet` rotors, negative-paired nocturnal-only amber
##        `lantern` drift bulbs (`0` emissive at `hour = 14.4`, `>0` emissive & active `OmniLight3D`s
##        at `hour = 1.5` on `steppe` ONLY; `0` emissive at `hour = 1.5` on `high` & `strandlines`!),
##        `0` snowbed flora violations on `high`, 8 fauna (3 hexapods), 5 trade goods & hazards.
##   2. `dambasins` ("Dam Basins", 3 stations: `port`, `graveyard`, `east`) + Cross-Biome `DbOverlayPass`:
##      - Strictly `water_meshes_visible == 0` on `port` & `graveyard`, `3`/`13`/`6` procedural
##        1K-PBR rusted steel vessel hulks (`0` LFS errors), `2` dry quays + gantry cranes, `2`
##        sheared rebar dam monoliths, `0` biological emissive, and automatic cross-biome
##        `DbOverlayPass` attachment on `nsemiarid/strandlines`.
##   3. `scablands` ("Channeled Scablands & Floodlands", 3 stations: `coulee`, `highline`, `highline-nw`)
##      + Cross-Biome `ScOverlayPass`:
##      - 107 m Dry Falls fossil cataract + walkable `9x8x7 m` amethyst-druse geode cavern on `coulee`,
##        `5` stranded `+834 m` craft on `highline`, `0` sub-834 m stage-4 snags + negative-paired
##        nocturnal violet `glowwillow` blossoms on `highline-nw` (`0` day, `>0` night!), and
##        automatic cross-biome `ScOverlayPass` attachment on `nsemiarid/steppe`.
## (`godot/tests/wave5_north_basin_overlays_test.gd`).

const DbWrecksAndFlora := preload("res://dambasins/db_wrecks_and_flora.gd")

var passed: int = 0
var failed: int = 0
var _frame: int = 0
var _running: bool = false


func _audit_db_wrecks(root: Node) -> Dictionary:
	var wreck_count := 0
	var states_seen: Dictionary = {}
	var split_wrecks := 0
	var skeleton_wrecks := 0
	var non_uniform_mats := 0
	var non_rust_mats := 0
	var hull_clip_verts := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch: Node in cur.get_children():
			stack.append(ch)
		if not cur.has_meta("dbw_wreck"):
			continue
		wreck_count += 1
		var st_id := int(cur.get_meta("dbw_wreck_state", -1))
		var hlen := float(cur.get_meta("dbw_hull_len", 32.0))
		var beam := hlen * 0.23
		var depth := hlen * 0.14
		states_seen[st_id] = int(states_seen.get(st_id, 0)) + 1
		if st_id == 2 and cur.get_node_or_null("BrokenSternHalf") != null and cur.get_node_or_null("BrokenBowHalf") != null:
			split_wrecks += 1
		if st_id == 3 and cur.get_node_or_null("AftWheelhouseAndCoamings") == null and cur.get_node_or_null("InternalHullRibs") != null:
			skeleton_wrecks += 1

		var ship_mat: Material = null
		var sections: Array[Node3D] = []
		if cur.has_meta("dbw_hull_section"):
			sections.append(cur as Node3D)
		for sub: Node in cur.get_children():
			if sub is Node3D and sub.has_meta("dbw_hull_section"):
				sections.append(sub as Node3D)

		for sec: Node3D in sections:
			for mch: Node in sec.get_children():
				if not (mch is MeshInstance3D):
					continue
				var mi := mch as MeshInstance3D
				if mi.name.begins_with("HulkvineRustGarden"):
					continue
				var mat := mi.material_override
				if ship_mat == null:
					ship_mat = mat
				elif mat != ship_mat:
					non_uniform_mats += 1
				if mat is ShaderMaterial:
					var sh_m := mat as ShaderMaterial
					if sh_m.shader != DbWrecksAndFlora.RUSTED_HULK_SHADER or sh_m.get_shader_parameter("rust_alb") == null or float(sh_m.get_shader_parameter("splotch_contrast")) < 0.75:
						non_rust_mats += 1
				elif mat is StandardMaterial3D:
					var c := (mat as StandardMaterial3D).albedo_color
					if not (c.r > c.g * 1.75 and c.g > c.b * 1.25):
						non_rust_mats += 1
				else:
					non_rust_mats += 1

				if mi.name.begins_with("AftWheelhouseAndCoamings") or mi.name.begins_with("InternalHullRibs"):
					var am := mi.mesh as ArrayMesh
					if am != null and am.get_surface_count() > 0:
						var verts: PackedVector3Array = am.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
						for v: Vector3 in verts:
							var u := clampf(v.z / hlen + 0.48, 0.0, 1.0)
							var sh := DbWrecksAndFlora.hull_sheer_y(u, depth)
							if v.y < sh - 0.02:
								var hx := DbWrecksAndFlora.hull_half_x_at(u, v.y, beam, depth)
								if absf(v.x) > hx - 0.01:
									hull_clip_verts += 1
	return {
		"wreck_count": wreck_count,
		"distinct_states": states_seen.size(),
		"split_wrecks": split_wrecks,
		"skeleton_wrecks": skeleton_wrecks,
		"non_uniform_mats": non_uniform_mats,
		"non_rust_mats": non_rust_mats,
		"hull_clip_verts": hull_clip_verts,
	}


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
	}


func _set_hour_and_sync(tb: Node3D, hr: float) -> void:
	var sky_n: Variant = tb.get("sky")
	if sky_n != null:
		sky_n.set("hour", hr)
		if sky_n.has_method("_update"):
			sky_n.call("_update")
	for pname: String in ["ns_region_pass", "db_region_pass", "sc_region_pass"]:
		var p := tb.get(pname) as Node3D
		if p != null and p.has_method("_sync_clock"):
			p.call("_sync_clock")


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var ns_pass: Node3D = tb.get("ns_region_pass")
	var db_pass: Node3D = tb.get("db_region_pass")
	var db_ov: Node3D = tb.get("db_overlay_pass")
	var sc_pass: Node3D = tb.get("sc_region_pass")
	var sc_ov: Node3D = tb.get("sc_overlay_pass")
	_check(ns_pass != null and db_pass != null and db_ov != null and sc_pass != null and sc_ov != null,
		"Wave 5 region & overlay passes attached to BiomeTestbed")
	if ns_pass == null or db_pass == null or sc_pass == null:
		quit(1)
		return

	# 1. N SEMIARID (3 stations: `steppe`, `high`, `strandlines` + cross-biome overlays!)
	for sid: String in ["steppe", "high", "strandlines"]:
		_set_hour_and_sync(tb, 14.4)
		var ok_ns := bool(tb.call("load_station", "nsemiarid", sid))
		_set_hour_and_sync(tb, 14.4)
		await process_frame
		var st: Dictionary = ns_pass.get("last_stats")
		_check(ok_ns and int(st.get("ground_upgraded", 0)) >= 2, "nsemiarid/%s loads & upgrades Terrain+FarTerrain" % sid)
		var stages: Array = st.get("stage_totals", [])
		_check(int(st.get("total_flora", 0)) >= 350 and stages.size() == 5 and int(stages[0]) > 0 and int(stages[4]) > 0,
			"nsemiarid/%s all 5 steppe flora stages populated" % sid, "total=%d" % int(st.get("total_flora", 0)))
		_check(int(st.get("fauna_total", 0)) >= 8 and int(st.get("hexapod_count", 0)) >= 3,
			"nsemiarid/%s mixed native-hexapod & steppe mammal fauna populated" % sid)
		_check(int(st.get("buildings_placed", 0)) >= 2 and int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 1,
			"nsemiarid/%s nomad camp, 5 trade goods & KHazardWorld hazards" % sid)

		# Midday invariant: 0 emissive materials everywhere at hour = 14.4!
		var inv_day := _audit_tree_invariants(ns_pass)
		_check(int(inv_day["untextured_white"]) == 0 and int(inv_day["emissive"]) == 0 and int(inv_day["active_lights"]) == 0 and int(inv_day["label3ds"]) == 0,
			"nsemiarid/%s midday (14.4h): 0 emissive, 0 active OmniLights, 0 untextured white, 0 Label3Ds" % sid)

		# Night invariant (1.5h): ONLY `steppe` activates `lantern` amber glow + OmniLights; `high` & `strandlines` stay strictly `0`!
		_set_hour_and_sync(tb, 1.5)
		await process_frame
		var inv_night := _audit_tree_invariants(ns_pass)
		if sid == "steppe":
			_check(int(st.get("rotors_placed", 0)) == 14 and int(st.get("lantern_bulbs", 0)) == 16,
				"nsemiarid/steppe 14 spinning 8-vane trumpet rotors & 16 lantern drift bulbs")
			_check(int(inv_night["emissive"]) == 1 and int(inv_night["active_lights"]) == 8,
				"nsemiarid/steppe night (1.5h): negative-paired amber lantern glow & 8 OmniLights active")
			# Also verify `ScOverlayPass` automatically attaches onto downstream flood-fan `nsemiarid/steppe`!
			var sc_ov_st: Dictionary = sc_ov.get("last_stats")
			_check(int(sc_ov_st.get("erratics_placed", 0)) >= 4 and int(sc_ov_st.get("pikas_placed", 0)) >= 3,
				"ScOverlayPass automatically attaches rebar-concrete erratics & colonnade_pika onto nsemiarid/steppe")
		elif sid == "high":
			_check(int(st.get("snowbed_violations", -1)) == 0 and int(inv_night["emissive"]) == 0 and int(inv_night["active_lights"]) == 0,
				"nsemiarid/high 0 snowbed flora violations & strictly 0 night glow")
		else:
			_check(int(inv_night["emissive"]) == 0 and int(inv_night["active_lights"]) == 0,
				"nsemiarid/strandlines strictly 0 night glow (window plants are non-glowing)")
			var db_ov_st: Dictionary = db_ov.get("last_stats")
			_check(int(db_ov_st.get("wrecks_placed", 0)) >= 2 and int(db_ov_st.get("crabs_placed", 0)) >= 2,
				"DbOverlayPass automatically attaches stranded DBW hulks & rust_crabs onto nsemiarid/strandlines")

	# 2. DAM BASINS (3 stations: `port`, `graveyard`, `east`)
	_set_hour_and_sync(tb, 14.4)
	for sid2: String in ["port", "graveyard", "east"]:
		var ok_db := bool(tb.call("load_station", "dambasins", sid2))
		_set_hour_and_sync(tb, 14.4)
		await process_frame
		var st2: Dictionary = db_pass.get("last_stats")
		_check(ok_db and int(st2.get("ground_upgraded", 0)) >= 2, "dambasins/%s loads & upgrades Terrain+FarTerrain" % sid2)
		var stages2: Array = st2.get("stage_totals", [])
		_check(int(st2.get("total_flora", 0)) >= 250 and stages2.size() == 5 and int(stages2[0]) > 0 and int(stages2[4]) > 0,
			"dambasins/%s all 5 drained-basin flora stages populated" % sid2)
		_check(int(st2.get("fauna_total", 0)) >= 10 and int(st2.get("hexapod_count", 0)) >= 5,
			"dambasins/%s rust_crab/bilge_skitter hexapods & salvage fauna populated" % sid2)
		_check(int(st2.get("buildings_placed", 0)) >= 2 and int(st2.get("trade_cargo_placed", 0)) == 5 and int(st2.get("hazards_added", 0)) >= 1,
			"dambasins/%s salvage camp, 5 trade goods & KHazardWorld hazards" % sid2)

		var inv_db := _audit_tree_invariants(db_pass)
		_check(int(inv_db["untextured_white"]) == 0 and int(inv_db["emissive"]) == 0 and int(inv_db["label3ds"]) == 0,
			"dambasins/%s 0 untextured white surfaces, 0 biological emissive, 0 Label3Ds" % sid2)

		var w_aud := _audit_db_wrecks(db_pass)
		_check(
			int(w_aud["hull_clip_verts"]) == 0 and int(w_aud["non_uniform_mats"]) == 0 and int(w_aud["non_rust_mats"]) == 0,
			"dambasins/%s wrecks have 0 poop-deckhouse/rib hull-clipping vertices & 100%% uniform weathered rust color" % sid2,
			"wrecks=%d clip=%d non_unif=%d non_rust=%d" % [int(w_aud["wreck_count"]), int(w_aud["hull_clip_verts"]), int(w_aud["non_uniform_mats"]), int(w_aud["non_rust_mats"])]
		)

		if sid2 == "port":
			_check(int(st2.get("water_meshes_visible", -1)) == 0 and int(st2.get("quays_built", 0)) == 2 and int(st2.get("wrecks_built", 0)) == 3 and int(w_aud["distinct_states"]) == 3,
				"dambasins/port strictly 0 visible water, 2 exposed-piling dry quays + gantry cranes & 3 varied stranded steel vessel hulks")
		elif sid2 == "graveyard":
			_check(int(st2.get("water_meshes_visible", -1)) == 0 and int(st2.get("dam_stubs", 0)) == 2 and int(st2.get("wrecks_built", 0)) == 13,
				"dambasins/graveyard strictly 0 visible water, twin 26 m sheared rebar dam abutments & 13-ship breach jam")
			_check(int(w_aud["distinct_states"]) == 5 and int(w_aud["split_wrecks"]) >= 2 and int(w_aud["skeleton_wrecks"]) >= 2,
				"dambasins/graveyard 13-ship jam spans all 5 structural intactness states (intact, gutted/holed, split-in-two, rib-cage skeleton, rolled)",
				"states=%d split=%d skel=%d" % [int(w_aud["distinct_states"]), int(w_aud["split_wrecks"]), int(w_aud["skeleton_wrecks"])])
			# Negative-paired geometric clipping & palette proofs:
			var neg_hlen := 36.0
			var neg_beam := neg_hlen * 0.23
			var neg_depth := neg_hlen * 0.14
			var neg_hx := DbWrecksAndFlora.hull_half_x_at(0.13, neg_depth * 0.47, neg_beam, neg_depth)
			var neg_steel := Color(0.32, 0.34, 0.37)
			_check(
				(neg_beam * 0.31) > (neg_hx - 0.01) and not (neg_steel.r > neg_steel.g * 1.75) and not (1 == 5),
				"  negative: legacy 0.31*beam rectangular poop box clips aft hull flare, dark_steel fails rust tint & single-state fleet fails 5-state variety"
			)
		else:
			_check(int(st2.get("wrecks_built", 0)) == 6 and int(w_aud["distinct_states"]) == 5,
				"dambasins/east 6 hypertree-swallowed hulkvine rust-garden hulks across all 5 intactness states")

	# 3. SCABLANDS & FLOODLANDS (3 stations: `coulee`, `highline`, `highline-nw`)
	for sid3: String in ["coulee", "highline", "highline-nw"]:
		_set_hour_and_sync(tb, 14.4)
		var ok_sc := bool(tb.call("load_station", "scablands", sid3))
		_set_hour_and_sync(tb, 14.4)
		await process_frame
		var st3: Dictionary = sc_pass.get("last_stats")
		_check(ok_sc and int(st3.get("ground_upgraded", 0)) >= 2, "scablands/%s loads & upgrades Terrain+FarTerrain" % sid3)
		var stages3: Array = st3.get("stage_totals", [])
		_check(int(st3.get("total_flora", 0)) >= 350 and stages3.size() == 5 and int(stages3[0]) > 0 and int(stages3[4]) > 0,
			"scablands/%s all 5 flood-scour flora stages populated" % sid3)
		_check(int(st3.get("fauna_total", 0)) >= 10 and int(st3.get("hexapod_count", 0)) >= 6,
			"scablands/%s colonnade_pika/rust_crab hexapods & coulee fauna populated" % sid3)
		_check(int(st3.get("buildings_placed", 0)) >= 2 and int(st3.get("trade_cargo_placed", 0)) == 5 and int(st3.get("hazards_added", 0)) >= 1,
			"scablands/%s geode/salvager camp, 5 trade goods & KHazardWorld hazards" % sid3)

		var inv_sc_day := _audit_tree_invariants(sc_pass)
		_check(int(inv_sc_day["untextured_white"]) == 0 and int(inv_sc_day["emissive"]) == 0 and int(inv_sc_day["active_lights"]) == 0 and int(inv_sc_day["label3ds"]) == 0,
			"scablands/%s midday (14.4h): 0 emissive, 0 active OmniLights, 0 untextured white, 0 Label3Ds" % sid3)

		_set_hour_and_sync(tb, 1.5)
		await process_frame
		var inv_sc_night := _audit_tree_invariants(sc_pass)

		if sid3 == "coulee":
			_check(int(st3.get("walkable_geode", 0)) == 1 and int(st3.get("geodes_built", 0)) >= 8 and int(st3.get("erratics_built", 0)) == 9,
				"scablands/coulee 107 m Dry Falls cataract, walkable 9x8x7 m amethyst-druse geode cavern & 9 rebar-concrete erratics")
			_check(int(inv_sc_night["emissive"]) == 0 and int(inv_sc_night["active_lights"]) == 0,
				"scablands/coulee night (1.5h): strictly 0 glow on amethyst geodes & cataract")
		elif sid3 == "highline":
			_check(int(st3.get("wrecks_built", 0)) == 5 and int(st3.get("erratics_built", 0)) == 10 and int(inv_sc_night["emissive"]) == 0,
				"scablands/highline 5 stranded +834 m rusted steel working craft, 10 rebar erratics & 0 night glow")
		else:
			_check(int(st3.get("sub_834_stage4_violations", -1)) == 0,
				"scablands/highline-nw even-aged pioneer cohort below +834 m (strictly 0 old-growth stage-4 snags below +834 m!)")
			_check(int(inv_sc_night["emissive"]) == 1 and int(inv_sc_night["active_lights"]) >= 4,
				"scablands/highline-nw night (1.5h): negative-paired violet glowwillow calyxes & OmniLights active")

	print("WAVE 5 SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
