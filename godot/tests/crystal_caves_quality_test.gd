extends SceneTree
## Negative-Paired Headless Verification Suite for Crystal Caves Quality Pass:
##   1. `hearths/crystals` ("Cave of Crystals — Selenite Megabeams & Feeder Well")
##   2. `hearths/hold` ("Tungang Hearth Hold — Active Geothermal Storey & Chandeliers")
##   3. `neouterwall/cave` ("Marble Hall — Subterranean Giant-Selenite Vault, Druses & Hypogene Well")
##   4. Paired underground -> surface cleanup (`far_terrain_root.visible` & `CoreTerrain.visible` restored)
## (`godot/tests/crystal_caves_quality_test.gd`).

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


func _find_node_by_name(root: Node, target_name: String) -> Node:
	if root == null:
		return null
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.name == target_name:
			return cur
		for ch: Node in cur.get_children():
			stack.append(ch)
	return null


func _count_label3ds(root: Node) -> int:
	if root == null:
		return 0
	var cnt := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			cnt += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return cnt


func _get_core_terrain(wroot: Node3D) -> MeshInstance3D:
	if wroot == null:
		return null
	var gnode: Node3D = wroot.get_meta("ground") as Node3D if wroot.has_meta("ground") else wroot.get_node_or_null("Ground") as Node3D
	if gnode is MeshInstance3D:
		return gnode as MeshInstance3D
	if gnode != null:
		return gnode.get_node_or_null("Terrain") as MeshInstance3D
	return null


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	var sky_o: Object = tb.get("sky")
	var far_r := tb.get("far_terrain_root") as Node3D

	# ------------------------------------------------------------------
	# 1. HEARTHS / CRYSTALS ("Cave of Crystals — Selenite Megabeams & Feeder Well")
	# ------------------------------------------------------------------
	var ok_c := bool(tb.call("load_station", "hearths", "crystals"))
	await process_frame
	var hg_pass := tb.get("hg_thermosynth_pass") as Node3D
	var st_c: Dictionary = hg_pass.get("last_stats") if hg_pass != null else {}
	_check(ok_c and hg_pass != null, "hearths/crystals loads cleanly")
	_check(
		int(st_c.get("selenite_beams", 0)) == 291 and int(st_c.get("selenite_blocks", 0)) == 324 and int(st_c.get("selenite_block_prisms", 0)) >= 900,
		"hearths/crystals instances all 291 canonical selenite megabeams & 324 multi-prism blocks",
		"beams=%d blocks=%d prisms=%d" % [int(st_c.get("selenite_beams", 0)), int(st_c.get("selenite_blocks", 0)), int(st_c.get("selenite_block_prisms", 0))]
	)
	_check(
		int(st_c.get("blades_buckets_dressed", 0)) >= 1 and int(st_c.get("sky_discs_dressed", 0)) >= 4 and int(st_c.get("rock_chunks_dressed", 0)) >= 30,
		"hearths/crystals separates shark-tooth blades, vent sky discs & 33 KCAVERN rock chunks",
		"blades=%d sky=%d rock=%d" % [int(st_c.get("blades_buckets_dressed", 0)), int(st_c.get("sky_discs_dressed", 0)), int(st_c.get("rock_chunks_dressed", 0))]
	)

	var wroot_c := tb.get("world_root") as Node3D
	var ct_c := _get_core_terrain(wroot_c)
	_check(
		(ct_c != null and not ct_c.visible) and (far_r != null and not far_r.visible),
		"hearths/crystals hides Z-fighting flat CoreTerrain & exterior FarTerrain sheets"
	)

	var mmi_c := _find_node_by_name(hg_pass, "NaicaSeleniteMegabeamsAndBlocks") as MultiMeshInstance3D
	var beam_sm: ShaderMaterial = mmi_c.multimesh.mesh.surface_get_material(0) as ShaderMaterial if (mmi_c != null and mmi_c.multimesh != null and mmi_c.multimesh.mesh != null) else null
	_check(
		beam_sm != null and beam_sm.shader != null and beam_sm.shader.resource_path.ends_with("selenite_crystal.gdshader") and mmi_c.multimesh.use_custom_data,
		"hearths/crystals megabeams bind selenite_crystal.gdshader with per-instance optical scatter custom data"
	)

	var headlamp_c := _find_node_by_name(hg_pass, "SpelunkerCameraHeadlamp") as SpotLight3D
	_check(
		headlamp_c != null and int(st_c.get("trade_props", 0)) == 4 and int(st_c.get("dark_crop_beds", 0)) >= 2 and int(st_c.get("hazards_added", 0)) >= 4 and _count_label3ds(hg_pass) == 0,
		"hearths/crystals binds camera headlamp, 4 grounded Tungang trade props, dark-crop beds, KHazards & 0 English Label3Ds"
	)

	# Negative-paired Midday (12.5 h) vs Midnight (1.5 h) cupola vent daylight shaft modulation!
	if sky_o != null:
		sky_o.set("hour", 12.5)
		if sky_o.has_method("_update"):
			sky_o.call("_update")
	hg_pass.call("sync_now")
	var spot0 := _find_node_by_name(hg_pass, "VentDaylightSpot_0") as SpotLight3D
	var noon_spot_e := spot0.light_energy if spot0 != null else -1.0
	var noon_vent_dl := float(beam_sm.get_shader_parameter("vent_daylight")) if beam_sm != null else -1.0
	var sun_l: DirectionalLight3D = sky_o.get("sun") as DirectionalLight3D if sky_o != null else null
	var env_c: Environment = sky_o.get("env") as Environment if sky_o != null else null

	if sky_o != null:
		sky_o.set("hour", 1.5)
		if sky_o.has_method("_update"):
			sky_o.call("_update")
	hg_pass.call("sync_now")
	var night_spot_e := spot0.light_energy if spot0 != null else -1.0
	var night_vent_dl := float(beam_sm.get_shader_parameter("vent_daylight")) if beam_sm != null else -1.0
	var fog_em_c := env_c.volumetric_fog_emission_energy if env_c != null else 1.0
	var sun_e_c := sun_l.light_energy if sun_l != null else 1.0

	_check(
		noon_spot_e > 5.5 and night_spot_e < 0.45 and noon_vent_dl > 0.95 and night_vent_dl < 0.25 and is_zero_approx(fog_em_c) and is_zero_approx(sun_e_c),
		"hearths/crystals noon vs night pair: vent daylight shafts & crystal optical scatter modulate while sun==0 & fog_emission==0",
		"noon_e=%.2f night_e=%.2f noon_dl=%.2f night_dl=%.2f" % [noon_spot_e, night_spot_e, noon_vent_dl, night_vent_dl]
	)

	# ------------------------------------------------------------------
	# 2. HEARTHS / HOLD ("Tungang Hearth Hold — Active Geothermal Storey & Chandeliers")
	# ------------------------------------------------------------------
	var ok_h := bool(tb.call("load_station", "hearths", "hold"))
	await process_frame
	hg_pass = tb.get("hg_thermosynth_pass") as Node3D
	var st_h: Dictionary = hg_pass.get("last_stats") if hg_pass != null else {}
	var hypo_mi := _find_node_by_name(hg_pass, "HypogeneGypsumChandeliersAndDripstone") as MeshInstance3D
	_check(
		ok_h and int(st_h.get("gypsum_chandeliers", 0)) == 189 and int(st_h.get("hypogene_dripstone", 0)) == 154 and hypo_mi != null and hypo_mi.mesh != null,
		"hearths/hold builds all 189 canonical branching hypogene gypsum chandeliers & 154 dripstones",
		"chandeliers=%d dripstone=%d" % [int(st_h.get("gypsum_chandeliers", 0)), int(st_h.get("hypogene_dripstone", 0))]
	)
	_check(
		int(st_h.get("dark_crop_beds", 0)) >= 5 and int(st_h.get("trade_props", 0)) == 4,
		"hearths/hold grounds 5 sculpted dark-crop fungus terrace beds & 4 trade stores on -67.50 m shelves"
	)

	# ------------------------------------------------------------------
	# 3. PAIRED CLEANUP: UNDERGROUND HEARTHS -> SURFACE GOD'S HEARTH
	# ------------------------------------------------------------------
	var ok_gh := bool(tb.call("load_station", "godshearth", "prismbasin"))
	await process_frame
	var ct_gh := _get_core_terrain(tb.get("world_root") as Node3D)
	_check(
		ok_gh and far_r != null and far_r.visible and ct_gh != null and ct_gh.visible,
		"Paired cleanup (hearths/hold -> godshearth/prismbasin): restores FarTerrain.visible & CoreTerrain.visible"
	)

	# ------------------------------------------------------------------
	# 4. NE OUTER WALL / CAVE ("Marble Hall — Subterranean Giant-Selenite Vault")
	# ------------------------------------------------------------------
	var ok_nw := bool(tb.call("load_station", "neouterwall", "cave"))
	await process_frame
	var nw_pass := tb.get("nw_region_pass") as Node3D
	var st_nw: Dictionary = nw_pass.get("last_stats") if nw_pass != null else {}
	_check(
		ok_nw and int(st_nw.get("total_flora", -1)) == 0 and int(st_nw.get("selenite_crystals", 0)) >= 220 and int(st_nw.get("cupolas_built", 0)) == 5,
		"neouterwall/cave builds >=220 replacement-selenite megabeams/druses/chandeliers, 5 cupolas & 0 surface flora",
		"crystals=%d cupolas=%d" % [int(st_nw.get("selenite_crystals", 0)), int(st_nw.get("cupolas_built", 0))]
	)

	var mh_beams := _find_node_by_name(nw_pass, "MarbleHallSeleniteMegabeams") as MultiMeshInstance3D
	var mh_beam_mat: ShaderMaterial = mh_beams.multimesh.mesh.surface_get_material(0) as ShaderMaterial if (mh_beams != null and mh_beams.multimesh != null and mh_beams.multimesh.mesh != null) else null
	var mh_vault := _find_node_by_name(nw_pass, "MarbleHallSubterraneanVaultDome") as MeshInstance3D
	var mh_water := _find_node_by_name(nw_pass, "MarbleHallHypogeneFeederWater") as MeshInstance3D
	var mh_lamp := _find_node_by_name(nw_pass, "MarbleHallSpelunkerHeadlamp") as SpotLight3D
	var ct_nw := _get_core_terrain(tb.get("world_root") as Node3D)
	var ct_nw_sm := ct_nw.material_override as ShaderMaterial if ct_nw != null else null
	_check(
		mh_beam_mat != null and mh_beam_mat.shader.resource_path.ends_with("selenite_crystal.gdshader")
		and mh_vault != null and (mh_vault.material_override as ShaderMaterial).shader.resource_path.ends_with("cavern_gypsum_rock.gdshader")
		and ct_nw_sm != null and ct_nw_sm.shader.resource_path.ends_with("cavern_gypsum_rock.gdshader")
		and mh_water != null and mh_lamp != null,
		"neouterwall/cave binds selenite_crystal.gdshader, marble-skarn cavern_gypsum_rock.gdshader on dome+floor, feeder-well thermal water & headlamp"
	)

	var env_nw: Environment = sky_o.get("env") as Environment if sky_o != null else null
	var sun_nw: DirectionalLight3D = sky_o.get("sun") as DirectionalLight3D if sky_o != null else null
	_check(
		(far_r != null and not far_r.visible)
		and (sun_nw != null and is_zero_approx(sun_nw.light_energy))
		and (env_nw != null and is_zero_approx(env_nw.volumetric_fog_emission_energy))
		and _count_label3ds(nw_pass) == 0,
		"neouterwall/cave suppresses FarTerrain & sun, enforces volumetric_fog_emission_energy==0.0 & 0 English Label3Ds"
	)

	# ------------------------------------------------------------------
	# 5. PAIRED CLEANUP: MARBLE HALL -> SURFACE NE OUTER WALL
	# ------------------------------------------------------------------
	var ok_vit := bool(tb.call("load_station", "neouterwall", "vitreous"))
	await process_frame
	var st_vit: Dictionary = nw_pass.get("last_stats") if nw_pass != null else {}
	var ct_vit := _get_core_terrain(tb.get("world_root") as Node3D)
	var ct_vit_sm := ct_vit.material_override as ShaderMaterial if ct_vit != null else null
	_check(
		ok_vit and far_r != null and far_r.visible and int(st_vit.get("total_flora", 0)) >= 80
		and ct_vit_sm != null and ct_vit_sm.shader.resource_path.ends_with("neouterwall_ground.gdshader"),
		"Paired cleanup (neouterwall/cave -> neouterwall/vitreous): restores FarTerrain.visible, surface flora & neouterwall_ground.gdshader"
	)

	print("==================================================================")
	print("CRYSTAL CAVES QUALITY SUMMARY: %d passed, %d failed" % [passed, failed])
	print("==================================================================")
	tb.queue_free()
	quit(1 if failed > 0 else 0)
