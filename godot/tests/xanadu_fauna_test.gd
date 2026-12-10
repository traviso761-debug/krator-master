extends SceneTree
## Headless Negative-Paired Verification Suite for Xanadu Fauna & Open-World Session 08 Wiring
## (`godot/tests/xanadu_fauna_test.gd`).
##
## Run:
##   $env:KRATOR_VRAM = "s3tc"
##   Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/xanadu_fauna_test.gd

const XaFauna := preload("res://xanadu/xa_fauna.gd")
const XaFaunaWorld := preload("res://xanadu/xa_fauna_world.gd")
const XaStationLook := preload("res://xanadu/xa_station_look.gd")
const XsEncounters := preload("res://xsphere/xs_encounters.gd")

var _fails: int = 0
var _checks: int = 0
var _tex_cache: Dictionary = {}


func _chk(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		printerr("  FAIL: ", label)


func _tex(abs_path: String, role: String) -> Texture2D:
	var k := abs_path + "|" + role
	if _tex_cache.has(k):
		return _tex_cache[k]
	var t: Texture2D = KratorCook.texture_file(abs_path, role) if FileAccess.file_exists(abs_path) else null
	_tex_cache[k] = t
	return t


func _collect_meshes(n: Node, out: Array[MeshInstance3D]) -> void:
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for ch: Node in n.get_children():
		_collect_meshes(ch, out)


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("=== xanadu_fauna_test: 23-Species Rig Library, Open-World Streamer, Danger & Food-Web Suite ===")
	var repo: String = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var lib_dir: String = repo + "/core/materials/library/"

	# ------------------------------------------------------------------
	# 1. Catalog Completeness, 1K-PBR Rig Audit, Glossy Eyes & Bestiary
	# ------------------------------------------------------------------
	var expected_23: Array[String] = [
		"yak", "plateau_kiang", "cloud_leopard", "bone_eater", "ice_lake_char",
		"lake_plesiosaur", "lake_sturgeon", "giant_pike", "lake_diver",
		"frost_trunker", "gapebill", "clubback", "alpaca", "reindeer",
		"imperial_peafowl", "lotus_koi_carp", "cloud_gibbon", "mandarin_teal",
		"shangri_crane", "red_panda", "cloud_musk_deer", "eared_pheasant", "golden_takin",
	]
	_chk(XaFauna.SPECIES_CATALOG.size() == 23, "catalog has all 23 Xanadu species (got %d)" % XaFauna.SPECIES_CATALOG.size())
	for sp_id: String in expected_23:
		_chk(XaFauna.SPECIES_CATALOG.has(sp_id), "catalog contains '%s'" % sp_id)

	var flib := XaFauna.new()
	flib.ensure_materials(lib_dir, Callable(self, "_tex"))

	for sp_id2: String in expected_23:
		var rig: Dictionary = flib.build_species_rig(sp_id2, 0, true)
		var root_n := rig.get("root") as Node3D
		_chk(root_n != null, "%s rig root built" % sp_id2)
		if root_n == null:
			continue
		XaFauna._attach_inspect_pick(root_n, sp_id2)
		XaFauna.pose_rig_at_time(rig, 1.35, 0.5)

		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(root_n, meshes)
		_chk(meshes.size() >= 4, "%s has articulated multi-part mesh hierarchy (%d parts)" % [sp_id2, meshes.size()])

		var eye_gloss_cnt: int = 0
		var emissive_cnt: int = 0
		var untextured_body_cnt: int = 0
		for mi: MeshInstance3D in meshes:
			var mat: Material = mi.material_override
			if mat == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
				mat = mi.mesh.surface_get_material(0)
			if mat is StandardMaterial3D:
				var sm := mat as StandardMaterial3D
				if sm.emission_enabled:
					emissive_cnt += 1
				if sm.roughness <= 0.05 and sm.clearcoat_enabled:
					eye_gloss_cnt += 1
				elif sm.albedo_texture == null:
					untextured_body_cnt += 1

		_chk(emissive_cnt == 0, "%s has 0 emissive surfaces (no glowing terrestrial bugs)" % sp_id2)
		_chk(eye_gloss_cnt >= 2, "%s has glossy 3D corneal eyes (found %d)" % [sp_id2, eye_gloss_cnt])
		_chk(untextured_body_cnt == 0, "%s has 100%% 1K-PBR textured body surfaces (untextured=%d)" % [sp_id2, untextured_body_cnt])

		var pick := root_n.get_node_or_null("InspectPick") as StaticBody3D
		_chk(pick != null and pick.collision_layer == 1 and pick.has_meta("krator"), "%s has layer-1 InspectPick metadata" % sp_id2)

		var cspec: Dictionary = XaFauna.combat_spec(sp_id2)
		_chk(int(cspec.get("hp", 0)) > 0 and (cspec.get("moves", []) as Array).size() > 0, "%s exposes valid KCombatBestiary spec" % sp_id2)
		root_n.free()

	# Also check perched bone_eater & all 3 brocade lotus_koi_carp variants
	var perched_be: Dictionary = flib.build_species_rig("bone_eater", 0, false)
	_chk((perched_be.get("root") as Node3D) != null and str(perched_be.get("kind")) == "biped_ground", "perched bone_eater rig builds cleanly")
	(perched_be["root"] as Node3D).free()
	for kv: int in [0, 1, 2]:
		var koi_r: Dictionary = flib.build_species_rig("lotus_koi_carp", kv, false)
		_chk((koi_r.get("root") as Node3D) != null, "lotus_koi_carp brocade variant %d builds cleanly" % kv)
		(koi_r["root"] as Node3D).free()

	# Paired negatives for Check 1
	_chk(XaFauna.combat_spec("nonexistent_mars_worm").is_empty(), "negative: unknown species combat_spec returns empty dict")
	var dummy_parent := Node3D.new()
	_chk(flib.spawn_species(dummy_parent, null, "nonexistent_mars_worm", 0.0, 0.0) == null, "negative: unknown species spawn_species returns null")
	dummy_parent.free()

	# ------------------------------------------------------------------
	# 2. Sphere Raster Decoding & Continuous Physical-Field Guilds
	# ------------------------------------------------------------------
	var fw := XaFaunaWorld.new()
	var loaded_ok: bool = fw.load_sphere_rasters()
	_chk(loaded_ok and fw.rasters_loaded, "loaded res://data/xanadu-sphere/ rasters & towns.json")
	_chk(fw._towns.size() >= 10, "loaded >= 10 towns from towns.json (got %d)" % fw._towns.size())

	# 2a. Deep Lake Erehwon plesiosaur anchor cell
	var pl_cell: Vector2i = XaFaunaWorld.PLESIOSAUR_CELLS[0]
	var pl_sx: float = (float(pl_cell.x) + 0.5) * XaFaunaWorld.CELL_M
	var pl_sz: float = (float(pl_cell.y) + 0.5) * XaFaunaWorld.CELL_M
	var s_lake: Dictionary = fw.sample_sphere(pl_sx, pl_sz)
	_chk(bool(s_lake.get("inside", false)) and float(s_lake.get("water_depth_m", 0.0)) >= 2.0,
		"Lake Erehwon basin cell is deep water (depth=%.2f m)" % float(s_lake.get("water_depth_m", 0.0)))
	_chk(str(fw.select_guild_and_pool(s_lake).get("guild", "")) == "deep_lake", "deep Lake Erehwon selects 'deep_lake' guild")
	var h_plesio: Dictionary = fw.plan_cell(pl_cell.x, pl_cell.y)
	_chk(str(h_plesio.get("species", "")) == "lake_plesiosaur" and (h_plesio.get("members", []) as Array).size() == 1,
		"solitary lake_plesiosaur spawns at canonical Lake Erehwon cell")

	# 2b. Palace-garden & pasture belt outside a Xanadu town core (~1.8-3.8 km from seat on dry ground)
	var found_garden_guild := false
	var found_town_core_neg := false
	for t_rec: Dictionary in fw._towns:
		var tv := Vector2(float(t_rec["sx"]), float(t_rec["sz"]))
		var s_core: Dictionary = fw.sample_sphere(tv.x, tv.y)
		if bool(s_core.get("in_town_core", false)):
			found_town_core_neg = (str(fw.select_guild_and_pool(s_core).get("guild", "")) == "none") and fw.plan_cell(int(floor(tv.x / 64.0)), int(floor(tv.y / 64.0))).is_empty()
		for ang_i: int in range(16):
			var ang: float = float(ang_i) * TAU / 16.0
			var gx: float = tv.x + cos(ang) * 2300.0
			var gz: float = tv.y + sin(ang) * 2300.0
			var sg: Dictionary = fw.sample_sphere(gx, gz)
			if bool(sg.get("inside", false)) and int(sg.get("poly_idx", 0)) == XaFaunaWorld.XANADU_POLY_IDX and float(sg.get("water_depth_m", 0.0)) <= 0.05 and float(sg.get("elev_m", 9999.0)) < 2500.0:
				var gp_g: Dictionary = fw.select_guild_and_pool(sg)
				if str(gp_g.get("guild", "")) == "palace_garden_pasture":
					found_garden_guild = true
					break
		if found_garden_guild and found_town_core_neg:
			break
	_chk(found_garden_guild, "dry 2.3 km town ring selects 'palace_garden_pasture' (peafowl, yak, alpaca)")
	_chk(found_town_core_neg, "negative: < 950 m town core selects 'none' and spawns 0 wild herds")

	# 2c. High alpine (> 3,600 m) vs non-Xanadu polygon negative (`only_xanadu_polygon = true`)
	fw.only_xanadu_polygon = true
	var found_alpine := false
	var catch_leak_cnt: int = 0
	var catch_probed: int = 0
	for py_i: int in range(20, fw._nz - 20, 14):
		for px_i: int in range(20, fw._nx - 20, 14):
			var sp_pt: Vector2 = fw.px_to_sphere(fw._box_x0 + float(px_i), fw._box_y0 + float(py_i))
			var sp_s: Dictionary = fw.sample_sphere(sp_pt.x, sp_pt.y)
			if bool(sp_s.get("inside", false)) and int(sp_s.get("poly_idx", 0)) == XaFaunaWorld.XANADU_POLY_IDX and float(sp_s.get("elev_m", 0.0)) >= 3600.0 and float(sp_s.get("water_depth_m", 0.0)) <= 0.05:
				if str(fw.select_guild_and_pool(sp_s).get("guild", "")) in ["alpine_crag_and_sky", "cliff_sky"]:
					found_alpine = true
			if int(sp_s.get("poly_idx", 1)) != XaFaunaWorld.XANADU_POLY_IDX and catch_probed < 250:
				catch_probed += 1
				if not fw.plan_cell(int(floor(sp_pt.x / 64.0)), int(floor(sp_pt.y / 64.0))).is_empty():
					catch_leak_cnt += 1
	fw.only_xanadu_polygon = false
	_chk(found_alpine, "high mountain cells (>= 3,600 m) select 'alpine_crag_and_sky' (bone_eater, frost_trunker, gapebill)")
	_chk(catch_probed >= 50 and catch_leak_cnt == 0, "negative: %d cells outside Xanadu polygon spawn 0 Xanadu herds when only_xanadu_polygon=true (leaks=%d)" % [catch_probed, catch_leak_cnt])
	var s_oob: Dictionary = fw.sample_sphere(-950000.0, -950000.0)
	_chk(not bool(s_oob.get("inside", true)) and fw.plan_cell(-15000, -15000).is_empty(), "negative: out-of-bounds sphere point spawns 0 herds")

	# ------------------------------------------------------------------
	# 3. Order-Free `64 m` Box Determinism & Pure Minute-Indexed Poses
	# ------------------------------------------------------------------
	# Find a rich populated 1,536 x 1,536 m Xanadu box
	var bx0: float = -234880.0
	var bz0: float = -62720.0
	var span_b: float = 1536.0
	var full_box: Dictionary = fw.plan_box(bx0, bz0, bx0 + span_b, bz0 + span_b, 23)
	_chk(int(full_box.get("total_animals", 0)) > 0, "1.5 km Xanadu box plans > 0 animals (got %d)" % int(full_box.get("total_animals", 0)))
	var west_half: Dictionary = fw.plan_box(bx0, bz0, bx0 + span_b * 0.5, bz0 + span_b, 23)
	var east_half: Dictionary = fw.plan_box(bx0 + span_b * 0.5, bz0, bx0 + span_b, bz0 + span_b, 23)
	var sum_halves: int = int(west_half["total_animals"]) + int(east_half["total_animals"])
	_chk(sum_halves == int(full_box["total_animals"]),
		"order-free tile split invariant: West(%d) + East(%d) == Full(%d)" % [int(west_half["total_animals"]), int(east_half["total_animals"]), int(full_box["total_animals"])])

	var alt_seed_box: Dictionary = fw.plan_box(bx0, bz0, bx0 + span_b, bz0 + span_b, 991)
	var differs_seed: bool = (int(alt_seed_box["total_animals"]) != int(full_box["total_animals"])) or (str(alt_seed_box["by_species"]) != str(full_box["by_species"]))
	_chk(differs_seed, "negative: different world_seed produces distinct herd layout")

	var herds_arr: Array = full_box.get("herds", [])
	if not herds_arr.is_empty():
		var h0: Dictionary = herds_arr[0]
		var p_noon_a: Dictionary = fw.pose_at_minute(h0, 0, 810.0, 23)
		var p_noon_b: Dictionary = fw.pose_at_minute(h0, 0, 810.0, 23)
		_chk((p_noon_a["pos"] as Vector3).is_equal_approx(p_noon_b["pos"] as Vector3), "pose_at_minute is pure & bit-exact")
		for hd_v: Variant in herds_arr:
			var hd := hd_v as Dictionary
			var sp_h: String = str(hd["species"])
			var cat_h: Dictionary = XaFauna.SPECIES_CATALOG[sp_h]
			if str(cat_h.get("activity", "")) == "diurnal" and str(cat_h.get("habitat", "")) == "land":
				var p_night: Dictionary = fw.pose_at_minute(hd, 0, 120.0, 23) # 02:00 AM
				_chk(str(p_night.get("mode", "")) == "rest" and is_zero_approx(float(p_night.get("speed", 1.0))),
					"diurnal land species '%s' rests at 02:00 AM" % sp_h)
				break

	# ------------------------------------------------------------------
	# 4. Ring-Pool Streamer Recycling & `xanadu_open.gd` Script Compile
	# ------------------------------------------------------------------
	var xo_script: Script = load("res://xanadu_open.gd") as Script
	_chk(xo_script != null and xo_script.can_instantiate(), "res://xanadu_open.gd compiles & loads cleanly with --fauna hook")
	var st_script: Script = XaStationLook
	_chk(st_script != null and st_script.can_instantiate(), "res://xanadu/xa_station_look.gd compiles cleanly")

	var mock_cam := Camera3D.new()
	root.add_child(mock_cam)
	root.add_child(fw)
	mock_cam.global_position = Vector3(bx0 + 380.0, 120.0, bz0 + 380.0)
	fw.setup_open_world(root, null, mock_cam)
	var live_near: int = int(fw.stats.get("active_animals", 0))
	_chk(live_near > 0, "ring streamer spawns active rigs around camera (active_animals=%d)" % live_near)

	# Teleport 45 km away -> 100% of active cells must recycle into _rig_pool!
	mock_cam.global_position = Vector3(-900000.0, 120.0, -900000.0)
	fw.refresh_around_eye_now()
	var pooled_after_jump: int = int(fw.stats.get("pooled_rigs", 0))
	_chk(int(fw.stats.get("active_animals", -1)) == 0 and pooled_after_jump == live_near,
		"teleporting out of range recycles all %d rigs cleanly into pool (pooled=%d)" % [live_near, pooled_after_jump])

	# Teleport back -> reuses pooled rigs with zero node leak!
	mock_cam.global_position = Vector3(bx0 + 380.0, 120.0, bz0 + 380.0)
	fw.refresh_around_eye_now()
	_chk(int(fw.stats.get("active_animals", 0)) == live_near and int(fw.stats.get("pooled_rigs", -1)) == 0,
		"returning to location reuses pooled rigs without allocating duplicates")

	fw.free()
	mock_cam.free()

	# ------------------------------------------------------------------
	# 5. `XsDanger` / `XsEncounters` Predator Danger & Food-Web Coupling
	# ------------------------------------------------------------------
	var fw_enc := XaFaunaWorld.new()
	fw_enc.load_sphere_rasters()
	var ledger_live: Dictionary = XaFaunaWorld.make_default_ledger()
	var enc_exposed := XsEncounters.new()
	enc_exposed.px_to_world = Callable(fw_enc, "px_to_sphere")
	var srcs_exp: Array[Dictionary] = XaFaunaWorld.register_encounter_sources(
		enc_exposed,
		func() -> Dictionary: return {"party": 2, "hidden": 0.0, "kmh": 1.2},
		ledger_live
	)
	_chk(srcs_exp.size() == 4, "registered 4 Xanadu predator stretches (2 cloud_leopard, 2 gapebill)")
	var crag_pt := Vector2(-234000.0, -102000.0) # px (843, 1489) on xa_pred_leopard_thalaba_hearth
	_chk(enc_exposed.distance_to(srcs_exp[0], crag_pt) <= 500.0, "Thalaba-Godshearth point lies directly on cloud_leopard stretch")
	var leop_fn: Callable = srcs_exp[0]["roll_fn"] as Callable
	var p_dusk: float = float(leop_fn.call(crag_pt, 18))
	var p_noon: float = float(leop_fn.call(crag_pt, 12))
	_chk(p_dusk > p_noon and p_noon > 0.0, "crepuscular cloud_leopard dusk p_hour (%.5f) > noon (%.5f) > 0" % [p_dusk, p_noon])

	var enc_stealth := XsEncounters.new()
	var srcs_stl: Array[Dictionary] = XaFaunaWorld.register_encounter_sources(
		enc_stealth,
		func() -> Dictionary: return {"party": 2, "hidden": 0.85, "kmh": 1.2},
		ledger_live
	)
	var p_dusk_stealth: float = float((srcs_stl[0]["roll_fn"] as Callable).call(crag_pt, 18))
	_chk(p_dusk_stealth < p_dusk, "sneaking (hidden=0.85) reduces predator encounter rate (%.5f < %.5f)" % [p_dusk_stealth, p_dusk])

	# Paired negatives for Check 5
	var harbor_pt := Vector2(-238000.0, -64200.0)
	_chk(enc_exposed.distance_to(srcs_exp[0], harbor_pt) > float(srcs_exp[0]["reach_m"]),
		"negative: Erehwon harbor lies outside predator crag reach_m")
	var harbor_rolls: int = 0
	for h_i: int in range(24):
		if not enc_exposed.roll(harbor_pt, h_i, "road").is_empty():
			harbor_rolls += 1
	_chk(harbor_rolls == 0, "negative: 0 predator encounters rolled across 24h at Erehwon harbor")

	var ledger_extinct: Dictionary = XaFaunaWorld.make_default_ledger()
	(ledger_extinct["populations"] as Dictionary)["cloud_leopard"] = 0.0
	var enc_ext := XsEncounters.new()
	var srcs_ext: Array[Dictionary] = XaFaunaWorld.register_encounter_sources(enc_ext, Callable(), ledger_extinct)
	var p_extinct: float = float((srcs_ext[0]["roll_fn"] as Callable).call(crag_pt, 18))
	_chk(is_zero_approx(p_extinct), "negative: zeroing cloud_leopard population drops encounter rate to 0.0")
	fw_enc.free()

	# ------------------------------------------------------------------
	# 6. `08-ECOLOGY-WEATHER.md` 365-Day Equilibrium & Predator Removal
	# ------------------------------------------------------------------
	var led_ctrl: Dictionary = XaFaunaWorld.make_default_ledger()
	XaFaunaWorld.step_food_web_days(led_ctrl, 365)
	var caps_c: Dictionary = led_ctrl["carrying_cap"]
	var pops_c: Dictionary = led_ctrl["populations"]
	var all_bounded := true
	for sp_k: String in caps_c.keys():
		var ratio: float = float(pops_c[sp_k]) / float(caps_c[sp_k])
		if ratio < 0.55 or ratio > 1.35:
			all_bounded = false
			printerr("  out-of-bounds population after 365d: ", sp_k, " ratio=", ratio)
	_chk(all_bounded, "365-day food web keeps all 18 populations inside [0.55*K .. 1.35*K]")
	var harv_c: Dictionary = led_ctrl["harvested_kg"]
	_chk(float(harv_c["meat"]) > 10.0 and float(harv_c["fish"]) > 10.0 and float(harv_c["roe"]) > 1.0,
		"365-day sustainable human harvest yields meat (%.1f kg), fish (%.1f kg) & sturgeon roe (%.1f kg)" % [
			float(harv_c["meat"]), float(harv_c["fish"]), float(harv_c["roe"])
		])

	# Paired negative: remove predators (`cloud_leopard = 0`, `gapebill = 0`) -> upland prey expands strictly higher!
	var led_nopred: Dictionary = XaFaunaWorld.make_default_ledger()
	(led_nopred["populations"] as Dictionary)["cloud_leopard"] = 0.0
	(led_nopred["populations"] as Dictionary)["gapebill"] = 0.0
	XaFaunaWorld.step_food_web_days(led_nopred, 365)
	var pops_np: Dictionary = led_nopred["populations"]
	for prey_sp: String in ["plateau_kiang", "frost_trunker", "golden_takin", "cloud_musk_deer"]:
		_chk(float(pops_np[prey_sp]) > float(pops_c[prey_sp]) * 1.06,
			"negative (predator removal): '%s' grows higher without predators (%.1f > %.1f)" % [
				prey_sp, float(pops_np[prey_sp]), float(pops_c[prey_sp])
			])

	print("=== xanadu_fauna_test: %d / %d checks passed (%d failed) ===" % [_checks - _fails, _checks, _fails])
	quit(1 if _fails > 0 else 0)
