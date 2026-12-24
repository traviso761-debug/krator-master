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
const OvStationLook := preload("res://opalvalley/ov_station_look.gd")
const GhStationLook := preload("res://godshearth/gh_station_look.gd")
const OhRegionLook := preload("res://oidong_highrift/oh_region_look.gd")
const OvVillage := preload("res://oidong/ov_village.gd")
const MicroFauna := preload("res://krator/micro_fauna.gd")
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
	print("=== xanadu_fauna_test: 41-Species 5-Biome Rig Library, Open-World Streamer, Danger & Food-Web Suite ===")
	var repo: String = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var lib_dir: String = repo + "/core/materials/library/"

	# ------------------------------------------------------------------
	# 1. Catalog Completeness (41 Species across 5 Biomes), 1K-PBR Rig Audit, Glossy Eyes & Bestiary
	# ------------------------------------------------------------------
	var expected_41: Array[String] = [
		"yak", "plateau_kiang", "cloud_leopard", "bone_eater", "ice_lake_char",
		"lake_plesiosaur", "lake_sturgeon", "giant_pike", "lake_diver",
		"frost_trunker", "gapebill", "clubback", "alpaca", "reindeer",
		"imperial_peafowl", "lotus_koi_carp", "cloud_gibbon", "mandarin_teal",
		"shangri_crane", "red_panda", "cloud_musk_deer", "eared_pheasant", "golden_takin",
		"opal_tahr", "opal_mussel", "opal_damselfly", "lamp_glider",
		"moon_bear", "pool_deer", "mist_crane", "petal_moth", "lotus_carp", "giant_honeybee",
		"colonnade_pika", "cinnabar_brine_shrimp",
		"fin_mouse", "fin_owl", "hearth_stalker", "sinter_strider", "cinder_crawler", "cavern_leaper",
	]
	_chk(XaFauna.SPECIES_CATALOG.size() == 41, "catalog has all 41 Xanadu-Sphere species (got %d)" % XaFauna.SPECIES_CATALOG.size())
	_chk(XaFauna.XANADU_SPECIES.size() == 23, "XANADU_SPECIES list preserves all 23 Xanadu keys")
	for sp_id: String in expected_41:
		_chk(XaFauna.SPECIES_CATALOG.has(sp_id), "catalog contains '%s'" % sp_id)

	# Canon Oidong Zero-Aggression Safety Law (`biomes/oidong/NOTES.md:L94-97`) + Negative Planted Entry
	var oidong_sp := XaFauna.species_for_biome("oidong")
	_chk(oidong_sp.size() >= 14, "Oidong roster has >= 14 peaceful species tagged 'oidong' (got %d)" % oidong_sp.size())
	for osp: String in oidong_sp:
		_chk(XaFauna.is_oidong_safe_record(XaFauna.SPECIES_CATALOG[osp]), "Oidong species '%s' has aggression==0 & docile/skittish temperament" % osp)
	_chk(not ("cloud_leopard" in oidong_sp) and not ("hearth_stalker" in oidong_sp) and not ("gapebill" in oidong_sp),
		"negative: predators (cloud_leopard, hearth_stalker, gapebill) are excluded from Oidong tags")
	_chk(not XaFauna.is_oidong_safe_record({"aggression": 0.25, "temperament": "docile", "role": "grazer"}),
		"negative: planted aggression > 0 entry fails Oidong safety check")
	_chk(not XaFauna.is_oidong_safe_record({"aggression": 0.0, "temperament": "defensive", "role": "grazer"}),
		"negative: planted 'defensive' entry fails Oidong safety check")
	_chk(not XaFauna.is_oidong_safe_record({"aggression": 0.0, "temperament": "docile", "role": "predator"}),
		"negative: planted 'predator' role fails Oidong safety check")
	_chk(XaFaunaWorld._filter_oidong_safe_pool([["cloud_leopard", 2.0], ["hearth_stalker", 1.5]]).is_empty(),
		"negative: _filter_oidong_safe_pool strips planted predators to empty pool")

	var flib := XaFauna.new()
	flib.ensure_materials(lib_dir, Callable(self, "_tex"))

	for sp_id2: String in expected_41:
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

		_chk(emissive_cnt == 0, "%s has 0 daytime emissive surfaces" % sp_id2)
		_chk(eye_gloss_cnt >= 2, "%s has glossy 3D corneal eyes / pearls (found %d)" % [sp_id2, eye_gloss_cnt])
		_chk(untextured_body_cnt == 0, "%s has 100%% 1K-PBR textured body surfaces (untextured=%d)" % [sp_id2, untextured_body_cnt])

		var pick := root_n.get_node_or_null("InspectPick") as StaticBody3D
		_chk(pick != null and pick.collision_layer == 1 and pick.has_meta("krator"), "%s has layer-1 InspectPick metadata" % sp_id2)

		var cspec: Dictionary = XaFauna.combat_spec(sp_id2)
		_chk(int(cspec.get("hp", 0)) > 0 and (cspec.get("moves", []) as Array).size() > 0, "%s exposes valid KCombatBestiary spec" % sp_id2)
		root_n.free()

	# Verify diurnal glow coupling for God's Hearth hexapods & Rift-mouth `lamp_glider` (ON at night, OFF by day)
	flib.set_diurnal_glow(1.0)
	var stlk_night: Dictionary = flib.build_species_rig("hearth_stalker", 0, true)
	var lg_night: Dictionary = flib.build_species_rig("lamp_glider", 0, true)
	var night_emissives := 0
	var night_meshes: Array[MeshInstance3D] = []
	_collect_meshes(stlk_night["root"] as Node3D, night_meshes)
	_collect_meshes(lg_night["root"] as Node3D, night_meshes)
	for nmi: MeshInstance3D in night_meshes:
		var nm := nmi.material_override as StandardMaterial3D
		if nm != null and nm.emission_enabled and nm.emission_energy_multiplier > 1.0:
			night_emissives += 1
	_chk(night_emissives >= 2, "diurnal glow enables thermal-copper & photophore emission at night (found %d)" % night_emissives)
	flib.set_diurnal_glow(0.0)
	var day_emissives := 0
	for dmi: MeshInstance3D in night_meshes:
		var dm := dmi.material_override as StandardMaterial3D
		if dm != null and dm.emission_enabled:
			day_emissives += 1
	_chk(day_emissives == 0, "negative: set_diurnal_glow(0.0) disables all thermal/photophore emission in daylight")
	(stlk_night["root"] as Node3D).free()
	(lg_night["root"] as Node3D).free()

	# Also check perched bone_eater & all 3 brocade lotus_koi_carp + 3 pastel Oidong lotus_carp variants
	var perched_be: Dictionary = flib.build_species_rig("bone_eater", 0, false)
	_chk((perched_be.get("root") as Node3D) != null and str(perched_be.get("kind")) == "biped_ground", "perched bone_eater rig builds cleanly")
	(perched_be["root"] as Node3D).free()
	for kv: int in [0, 1, 2]:
		var koi_r: Dictionary = flib.build_species_rig("lotus_koi_carp", kv, false)
		_chk((koi_r.get("root") as Node3D) != null, "lotus_koi_carp brocade variant %d builds cleanly" % kv)
		(koi_r["root"] as Node3D).free()
		var ocarp_r: Dictionary = flib.build_species_rig("lotus_carp", kv, false)
		_chk((ocarp_r.get("root") as Node3D) != null, "pastel Oidong lotus_carp variant %d builds cleanly" % kv)
		(ocarp_r["root"] as Node3D).free()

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

	# 2d. Multi-Biome Open-World Streaming Across Opal Valley (2), Oidong (3), God's Hearth (5) & High Rift (7)
	# Opal Valley (`px 1020, 1650`, near Laitwal / Terrace II outside town core)
	var ov_sp: Vector2 = fw.px_to_sphere(1022.0, 1650.0)
	var ov_box: Dictionary = fw.plan_box(ov_sp.x - 1024.0, ov_sp.y - 1024.0, ov_sp.x + 1024.0, ov_sp.y + 1024.0, 23)
	var ov_by: Dictionary = ov_box.get("by_species", {})
	_chk(int(ov_box.get("total_animals", 0)) > 0 and (ov_by.has("opal_tahr") or ov_by.has("opal_mussel") or ov_by.has("opal_damselfly")),
		"Opal Valley (poly 2) open-world box plans endemic Opal Valley fauna (tot=%d, %s)" % [int(ov_box.get("total_animals", 0)), str(ov_by.keys())])

	# Oidong Valley floor (`px 1180, 1620`) + Oidong North-Rim Cold Hearths (`px 1186, 1591`)
	var oi_sp: Vector2 = fw.px_to_sphere(1180.0, 1620.0)
	var oi_box: Dictionary = fw.plan_box(oi_sp.x - 1280.0, oi_sp.y - 1280.0, oi_sp.x + 1280.0, oi_sp.y + 1280.0, 23)
	var oi_by: Dictionary = oi_box.get("by_species", {})
	_chk(int(oi_box.get("total_animals", 0)) > 0, "Oidong Valley (poly 3) open-world box plans peaceful fauna (tot=%d)" % int(oi_box.get("total_animals", 0)))
	for oi_k: String in oi_by.keys():
		_chk(XaFauna.is_oidong_safe_record(XaFauna.SPECIES_CATALOG[oi_k]), "streamed Oidong open-world species '%s' is strictly peaceful" % oi_k)
	_chk(not oi_by.has("fin_mouse") and not oi_by.has("cinder_crawler"), "negative: Oidong floor away from rim vents spawns 0 Cold-Hearths hexapods")

	var oi_ch_sp: Vector2 = fw.px_to_sphere(1186.0, 1591.0)
	var s_oich: Dictionary = fw.sample_sphere(oi_ch_sp.x, oi_ch_sp.y)
	_chk(float(s_oich.get("heat_c", 0.0)) >= 20.0 and str(fw.select_guild_and_pool(s_oich).get("guild", "")) == "oidong_cold_hearths",
		"Oidong North-Rim vent (1186,1591) selects 'oidong_cold_hearths' with 0 predators (heat=%.1f C)" % float(s_oich.get("heat_c", 0.0)))

	# God's Hearth (`px 846, 1394`)
	var gh_sp: Vector2 = fw.px_to_sphere(846.0, 1394.0)
	var gh_box: Dictionary = fw.plan_box(gh_sp.x - 1024.0, gh_sp.y - 1024.0, gh_sp.x + 1024.0, gh_sp.y + 1024.0, 23)
	var gh_by: Dictionary = gh_box.get("by_species", {})
	_chk(int(gh_box.get("total_animals", 0)) > 0 and (gh_by.has("fin_mouse") or gh_by.has("fin_owl") or gh_by.has("cinder_crawler") or gh_by.has("hearth_stalker")),
		"God's Hearth (poly 5) open-world box plans caldera Hearths hexapods (tot=%d, %s)" % [int(gh_box.get("total_animals", 0)), str(gh_by.keys())])

	# High Rift (`px 1458, 1658` & Singing Gjar `px 1572, 1643`)
	var hr_sp: Vector2 = fw.px_to_sphere(1458.0, 1658.0)
	var hr_box: Dictionary = fw.plan_box(hr_sp.x - 1024.0, hr_sp.y - 1024.0, hr_sp.x + 1024.0, hr_sp.y + 1024.0, 23)
	_chk(int(hr_box.get("total_animals", 0)) > 0, "High Rift (poly 7) open-world box plans High Rift & Cold-Hearths fauna (tot=%d)" % int(hr_box.get("total_animals", 0)))

	# Negative: Catch (`poly 6`, `px 1085, 1405`) stays excluded from Xanadu-Sphere highland streamer
	var ct_sp: Vector2 = fw.px_to_sphere(1085.0, 1405.0)
	var s_ct: Dictionary = fw.sample_sphere(ct_sp.x, ct_sp.y)
	_chk(int(s_ct.get("poly_idx", 0)) == 6 and str(fw.select_guild_and_pool(s_ct).get("guild", "")) == "none",
		"negative: Catch desert polygon (poly 6) selects 'none' in Xanadu/Highland streamer")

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
	var oi_script: Script = load("res://oidong.gd") as Script
	_chk(oi_script != null and oi_script.can_instantiate(), "res://oidong.gd compiles & loads cleanly with HamletYardFauna hook")
	var bt_script: Script = load("res://biome_testbed.gd") as Script
	_chk(bt_script != null and bt_script.can_instantiate(), "res://biome_testbed.gd compiles & loads cleanly across all 4 biomes")
	for sc_pair: Array in [
		[XaStationLook, "xa_station_look.gd"],
		[OvStationLook, "ov_station_look.gd"],
		[GhStationLook, "gh_station_look.gd"],
		[OhRegionLook, "oh_region_look.gd"],
		[OvVillage, "ov_village.gd"],
		[MicroFauna, "micro_fauna.gd"],
	]:
		var s_ref := sc_pair[0] as Script
		_chk(s_ref != null and s_ref.can_instantiate(), "%s compiles & instantiates cleanly" % str(sc_pair[1]))

	# Verify Oidong village yard fauna helper (`populate_hamlet_fauna`) populates fishponds, apiaries, pens & orchards cleanly!
	var mock_people := Node3D.new()
	var mock_lots := [
		{"key": "xa_fishponds", "x": 10.0, "y": 2090.0, "z": 10.0, "ry": 0.0},
		{"key": "xa_apiary", "x": 45.0, "y": 2090.0, "z": 10.0, "ry": 0.4},
		{"key": "xa_corral", "x": 80.0, "y": 2090.0, "z": 10.0, "ry": -0.3},
		{"key": "xa_pens", "x": 110.0, "y": 2090.0, "z": 10.0, "ry": 0.2},
		{"key": "xa_orchard_plot", "x": 150.0, "y": 2090.0, "z": 10.0, "ry": 0.0},
		{"key": "xa_ghat", "x": 190.0, "y": 2090.0, "z": 10.0, "ry": 0.0},
	]
	var vf_res: Dictionary = OvVillage.populate_hamlet_fauna(mock_people, mock_lots, func(_x: float, _z: float) -> float: return 2090.0)
	var vf_by: Dictionary = vf_res.get("by_species", {})
	_chk(int(vf_res.get("total", 0)) >= 18 and vf_by.has("lotus_carp") and vf_by.has("giant_honeybee") and vf_by.has("yak") and vf_by.has("alpaca") and vf_by.has("moon_bear") and vf_by.has("pool_deer") and vf_by.has("mist_crane"),
		"Oidong populate_hamlet_fauna populates ponds, apiaries, pens, orchards & ghats (%s)" % str(vf_by))
	# The yards' yaks are the caravans' skinned animal, 1.2 to 1.7 m tall with its feet on the ground, no tack shown
	if not KratorGalleryNav.is_lfs_pointer(KratorCaravanSpawner.FAUNA_PACK_CORE):
		var rigged := 0
		var odd: Array = []
		for a_n: Node in (vf_res["node"] as Node).get_children():
			if str((a_n.get_meta("krator", {}) as Dictionary).get("kind", "")) != "yak":
				continue
			rigged += 1 if not a_n.find_children("*", "Skeleton3D", true, false).is_empty() else 0
			for m_n: Node in a_n.find_children("*", "MeshInstance3D", true, false):
				var mi := m_n as MeshInstance3D
				if String(mi.name).begins_with("Slot_"):
					if mi.visible:
						odd.append("%s shown" % mi.name)
				elif absf(mi.get_aabb().position.y) > 0.05 or mi.get_aabb().size.y < 1.2 or mi.get_aabb().size.y > 1.7:
					odd.append("%s %s" % [mi.name, mi.get_aabb()])
		_chk(rigged == int(vf_by.get("yak", 0)) and rigged > 0 and odd.is_empty(), "the yards' %d yaks are the skinned animal, untacked and on their feet (%s)" % [rigged, ", ".join(odd.slice(0, 3))])
	mock_people.free()

	# A dairy's yaks stand outside its walls, whichever way it faces, and move round it when a neighbour stands behind
	var flat := func(_x: float, _z: float) -> float: return 2090.0
	var bad: Array = []
	for t: int in range(8):
		var a := float(t) * 0.8
		var D := {"key": "xa_dairy", "x": 40.0, "y": 2090.0, "z": -30.0, "ry": a, "w": 10.0, "d": 7.0}
		var behind := {"key": "xa_poor_a", "x": 40.0 - sin(a) * 9.0, "y": 2090.0, "z": -30.0 - cos(a) * 9.0, "ry": a, "w": 10.0, "d": 7.0}
		for near: Array in [[D], [D, behind]]:
			var yard: Array = OvVillage.dairy_yard(D, near, [], flat)
			if yard.size() != 2:
				bad.append("%d yaks" % yard.size())
			for q: Vector3 in yard:
				for h: Dictionary in near:
					var dv := Vector2(q.x - float(h["x"]), q.z - float(h["z"]))
					if absf(dv.dot(Vector2(cos(a), -sin(a)))) < 5.0 and absf(dv.dot(Vector2(sin(a), cos(a)))) < 4.1:
						bad.append("in %s at ry %.1f" % [h["key"], a])
	_chk(bad.is_empty(), "a dairy's two yaks stand outside it and its neighbour (%s)" % ", ".join(bad.slice(0, 4)))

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
	_chk(srcs_exp.size() == 7, "registered 7 regional predator stretches (Xanadu, God's Hearth, Opal Valley, High Rift; 0 in Oidong)")
	var crag_pt := Vector2(-234000.0, -102000.0) # px (843, 1489) on xa_pred_leopard_thalaba_hearth
	_chk(enc_exposed.distance_to(srcs_exp[0], crag_pt) <= 500.0, "Thalaba-Godshearth point lies directly on cloud_leopard stretch")
	var leop_fn: Callable = srcs_exp[0]["roll_fn"] as Callable
	var p_dusk: float = float(leop_fn.call(crag_pt, 18))
	var p_noon: float = float(leop_fn.call(crag_pt, 12))
	_chk(p_dusk > p_noon and p_noon > 0.0, "crepuscular cloud_leopard dusk p_hour (%.5f) > noon (%.5f) > 0" % [p_dusk, p_noon])

	# Nocturnal God's Hearth `hearth_stalker` stretch (`srcs_exp[4]`, `px 846, 1394`)
	var gh_pt: Vector2 = fw_enc.px_to_sphere(846.0, 1394.0)
	var stlk_fn: Callable = srcs_exp[4]["roll_fn"] as Callable
	var p_stlk_night: float = float(stlk_fn.call(gh_pt, 1))
	var p_stlk_day: float = float(stlk_fn.call(gh_pt, 13))
	_chk(p_stlk_night > p_stlk_day * 3.0 and p_stlk_day > 0.0,
		"nocturnal God's Hearth hearth_stalker 01:00 rate (%.5f) > 3x noon rate (%.5f)" % [p_stlk_night, p_stlk_day])

	var enc_stealth := XsEncounters.new()
	var srcs_stl: Array[Dictionary] = XaFaunaWorld.register_encounter_sources(
		enc_stealth,
		func() -> Dictionary: return {"party": 2, "hidden": 0.85, "kmh": 1.2},
		ledger_live
	)
	var p_dusk_stealth: float = float((srcs_stl[0]["roll_fn"] as Callable).call(crag_pt, 18))
	_chk(p_dusk_stealth < p_dusk, "sneaking (hidden=0.85) reduces predator encounter rate (%.5f < %.5f)" % [p_dusk_stealth, p_dusk])

	# Paired negatives for Check 5 (Erehwon harbor AND Oidong Longsong Monastery have 0 predator encounters across 24h!)
	var harbor_pt := Vector2(-238000.0, -64200.0)
	_chk(enc_exposed.distance_to(srcs_exp[0], harbor_pt) > float(srcs_exp[0]["reach_m"]),
		"negative: Erehwon harbor lies outside predator crag reach_m")
	var harbor_rolls: int = 0
	var oidong_pt: Vector2 = fw_enc.px_to_sphere(1228.88, 1621.23) # Longsong Monastery in Oidong
	var oidong_rolls: int = 0
	for h_i: int in range(24):
		if not enc_exposed.roll(harbor_pt, h_i, "road").is_empty():
			harbor_rolls += 1
		if not enc_exposed.roll(oidong_pt, h_i, "wild").is_empty():
			oidong_rolls += 1
	_chk(harbor_rolls == 0, "negative: 0 predator encounters rolled across 24h at Erehwon harbor")
	_chk(oidong_rolls == 0, "negative: 0 predator encounters rolled across 24h in Oidong Valley (strict zero-predator sanctuary)")

	var ledger_extinct: Dictionary = XaFaunaWorld.make_default_ledger()
	(ledger_extinct["populations"] as Dictionary)["cloud_leopard"] = 0.0
	var enc_ext := XsEncounters.new()
	var srcs_ext: Array[Dictionary] = XaFaunaWorld.register_encounter_sources(enc_ext, Callable(), ledger_extinct)
	var p_extinct: float = float((srcs_ext[0]["roll_fn"] as Callable).call(crag_pt, 18))
	_chk(is_zero_approx(p_extinct), "negative: zeroing cloud_leopard population drops encounter rate to 0.0")
	fw_enc.free()

	# ------------------------------------------------------------------
	# 6. `08-ECOLOGY-WEATHER.md` 365-Day 5-Biome Equilibrium, Trade Goods & Predator Removal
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
	_chk(all_bounded, "365-day food web keeps all %d populations inside [0.55*K .. 1.35*K]" % caps_c.size())
	var harv_c: Dictionary = led_ctrl["harvested_kg"]
	_chk(float(harv_c["meat"]) > 10.0 and float(harv_c["fish"]) > 10.0 and float(harv_c["roe"]) > 1.0,
		"365-day sustainable harvest yields meat (%.1f kg), fish (%.1f kg) & sturgeon roe (%.1f kg)" % [
			float(harv_c["meat"]), float(harv_c["fish"]), float(harv_c["roe"])
		])
	_chk(float(harv_c["opal_wool"]) > 5.0 and float(harv_c["opal_pearl"]) > 1.0 and float(harv_c["honey"]) > 5.0 and float(harv_c["wax"]) > 1.0 and float(harv_c["tallow_wax"]) > 1.0,
		"365-day regional trade-good harvest yields opal_wool (%.1f), opal_pearl (%.1f), honey (%.1f), wax (%.1f) & tallow_wax (%.1f)" % [
			float(harv_c["opal_wool"]), float(harv_c["opal_pearl"]), float(harv_c["honey"]), float(harv_c["wax"]), float(harv_c["tallow_wax"])
		])

	# Paired negative: remove predators (`cloud_leopard = 0`, `gapebill = 0`, `hearth_stalker = 0`) -> prey expands strictly higher!
	var led_nopred: Dictionary = XaFaunaWorld.make_default_ledger()
	(led_nopred["populations"] as Dictionary)["cloud_leopard"] = 0.0
	(led_nopred["populations"] as Dictionary)["gapebill"] = 0.0
	(led_nopred["populations"] as Dictionary)["hearth_stalker"] = 0.0
	XaFaunaWorld.step_food_web_days(led_nopred, 365)
	var pops_np: Dictionary = led_nopred["populations"]
	for prey_sp: String in ["plateau_kiang", "frost_trunker", "golden_takin", "cloud_musk_deer", "opal_tahr", "fin_mouse", "sinter_strider"]:
		_chk(float(pops_np[prey_sp]) > float(pops_c[prey_sp]) * 1.05,
			"negative (predator removal): '%s' grows higher without predators (%.1f > %.1f)" % [
				prey_sp, float(pops_np[prey_sp]), float(pops_c[prey_sp])
			])

	print("=== xanadu_fauna_test: %d / %d checks passed (%d failed) ===" % [_checks - _fails, _checks, _fails])
	quit(1 if _fails > 0 else 0)
