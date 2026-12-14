extends SceneTree
## Negative-Paired Headless Verification Suite for the Global 18-Station `Deeps` Underwater Biome
## (`godot/tests/deeps_global_test.gd`).
##
## Verifies:
##   1. `manifest.json` (`>= 74` biomes sorted A -> Z, `>= 392` stations, `18` `deeps` stations across all 7 hydro-provinces).
##   2. `DpPhys` `0.75 g` hydrostatic curve (`0 m` to `2,448 m` / `184.3 atm`), piecewise `silkhead_brine` density jump,
##      and Beer-Lambert spectral attenuation.
##   3. Negative-paired `KHazard.ambient` dive-mode & air-pocket checks (`free_dive`, `hykkousoi_gill`, `paktong_bell`,
##      `ancient_sub`, `dalab_bathysphere` across `The Still`, `spider_airbells`, `baikal_glass_abyss`, `cthonos_limnic`, `galvanic_maar`).
##   4. All 18 `deeps` stations in `BiomeTestbed`: 14 species x 5-stage benthic flora, chemocline/depth zonation,
##      articulated fauna, wrecks/setpieces, trade cargo `.glb`s, `0` visible `Label3D`s, `volumetric_fog_emission_energy == 0.0`
##      day & night, strict bioluminescence law (`0` emissive fauna on 16 stations; `> 0` ONLY on `arch_lostcity` & `tsunami_hadal`),
##      and clean `BG_SKY` restoration when switching back to a surface biome.

const DpPhys := preload("res://deeps/dp_phys.gd")
const DpFloraFauna := preload("res://deeps/dp_flora_and_fauna.gd")
const DpSetpieces := preload("res://deeps/dp_setpieces_and_wrecks.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")

var _fails: Array[String] = []
var _checks: int = 0
var _elapsed: float = 0.0


func _process(dt: float) -> bool:
	_elapsed += dt
	if _elapsed > 95.0:
		push_error("TIMEOUT in deeps_global_test.gd after 95s")
		quit(1)
		return true
	return false


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails.append(msg)
		push_error("FAIL: " + msg)


func _has_hazard_id(arr: Array, hid: String) -> bool:
	for h_v: Variant in arr:
		var hd := h_v as Dictionary
		if str(hd.get("kind", "")) == hid and float(hd.get("dose", 0.0)) > 1e-4:
			return true
	return false


func _count_visible_label3ds(n: Node) -> int:
	if n == null:
		return 0
	var c := 1 if (n is Label3D and (n as Label3D).visible) else 0
	for ch: Node in n.get_children():
		c += _count_visible_label3ds(ch)
	return c


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	# 1. Verify `manifest.json` (`>= 74` biomes sorted A -> Z, `>= 392` stations, `18` `deeps` stations)
	var mf_txt := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf: Dictionary = JSON.parse_string(mf_txt)
	var b_arr: Array = mf.get("biomes", [])
	_check(b_arr.size() >= 74, "manifest.json has >= 74 biomes (got %d)" % b_arr.size())
	var tot_st := 0
	var prev_nm := ""
	var deeps_st_ids: Array[String] = []
	for bv: Variant in b_arr:
		var bd: Dictionary = bv
		var bid := str(bd.get("id", ""))
		var bnm := str(bd.get("name", "")).to_lower()
		if prev_nm != "":
			_check(bnm >= prev_nm, "manifest sorted A->Z (%s >= %s)" % [bnm, prev_nm])
		prev_nm = bnm
		var sts: Array = bd.get("stations", [])
		tot_st += sts.size()
		if bid == "deeps":
			for sv: Variant in sts:
				deeps_st_ids.append(str((sv as Dictionary).get("id", "")))
	_check(tot_st >= 392, "manifest has >= 392 stations (got %d)" % tot_st)
	_check(deeps_st_ids.size() == 18, "deeps has 18 stations (got %d)" % deeps_st_ids.size())
	for req_st_v: Variant in DpPhys.STATION_PRESETS.keys():
		var req_st := str(req_st_v)
		_check(req_st in deeps_st_ids, "deeps manifest includes station: " + req_st)

	# 2. Verify `DpPhys` `0.75 g` Hydrostatic, Piecewise Density & Beer-Lambert Math
	var c_ys := DpPhys.column_at("ys_shelf", 0.0, 0.0, -32.0, 0.0, 13.4, 0.0, false)
	_check(is_equal_approx(float(c_ys["depth_m"]), 32.0), "ys_shelf depth at y=-32 is 32.0 m")
	_check(float(c_ys["p_atm"]) > 4.2 and float(c_ys["p_atm"]) < 4.6, "ys_shelf 0.75g pressure at 32m ~4.39 atm (got %.2f)" % float(c_ys["p_atm"]))
	_check(float(c_ys["o2_mg_l"]) > 8.0 and is_zero_approx(float(c_ys["h2s_mg_l"])), "ys_shelf photic water is oxygenated and H2S-free")
	var sun_ys: Vector3 = c_ys["sun_trans_rgb"]
	_check(sun_ys.z > sun_ys.x * 1.5, "Beer-Lambert absorbs red much faster than blue at 32m (rgb=%s)" % str(sun_ys))

	var c_hf := DpPhys.column_at("hook_fleet", 0.0, 0.0, -55.0, 0.0, 13.4, 0.0, false)
	_check(is_equal_approx(float(c_hf["depth_m"]), 845.0), "hook_fleet depth at y=-55 is 845.0 m")
	_check(float(c_hf["p_atm"]) > 61.0 and float(c_hf["p_atm"]) < 66.0, "hook_fleet 845m pressure ~63.3 atm (got %.2f)" % float(c_hf["p_atm"]))
	_check(is_zero_approx(float(c_hf["o2_mg_l"])) and float(c_hf["h2s_mg_l"]) > 10.0, "hook_fleet 845m is anoxic H2S water beneath The Still")

	# Piecewise brine density jump on `silkhead_brine` across 420 m (`y = +5.0 m`)
	var c_sb_top := DpPhys.column_at("silkhead_brine", 0.0, 0.0, 25.0, 0.0, 13.4, 0.0, false) # 400 m depth
	var c_sb_mid := DpPhys.column_at("silkhead_brine", 0.0, 0.0, 5.0, 0.0, 13.4, 0.0, false)  # 420 m interface
	var c_sb_bot := DpPhys.column_at("silkhead_brine", 0.0, 0.0, -15.0, 0.0, 13.4, 0.0, false) # 440 m dense brine
	var dp_upper := float(c_sb_mid["p_atm"]) - float(c_sb_top["p_atm"])
	var dp_lower := float(c_sb_bot["p_atm"]) - float(c_sb_mid["p_atm"])
	_check(dp_lower > dp_upper * 1.18, "silkhead_brine 1280 kg/m3 lower brine gradient exceeds 1048 kg/m3 upper water (%.3f vs %.3f)" % [dp_lower, dp_upper])

	# Lake Baikal planetary maximum depth (`2,448.0 m` / `179.85 atm` freshwater at `0.75 g`, `y = -68.0 m`)
	var c_bk := DpPhys.column_at("baikal_glass_abyss", 0.0, 0.0, -68.0, 0.0, 13.4, 0.0, false)
	_check(is_equal_approx(float(c_bk["depth_m"]), 2448.0), "baikal_glass_abyss reaches planetary max 2,448.0 m")
	_check(float(c_bk["p_atm"]) > 178.0 and float(c_bk["p_atm"]) < 186.0, "baikal_glass_abyss reaches ~180 atm freshwater at 0.75g (got %.2f)" % float(c_bk["p_atm"]))

	# 3. Negative-Paired Dive-Mode & Air-Pocket `KHazard.ambient` Checks
	# Pair A: `hykkousoi_gill` above vs. below `The Still` on `still_edge`
	var col_above_still := DpPhys.column_at("still_edge", 0.0, 0.0, 35.0, 0.0, 13.4, 0.0, false) # 145 m depth (above 185 m Still)
	var g_hyk_above := DpPhys.guards_for_dive_mode("hykkousoi_gill", float(col_above_still["p_atm"]), false)
	var hz_hyk_above := KHazard.ambient(col_above_still["ambient_vals"] as Dictionary, g_hyk_above)
	_check(not _has_hazard_id(hz_hyk_above, "submerged-drown") and not _has_hazard_id(hz_hyk_above, "h2s-still"),
		"hykkousoi_gill above The Still (145m) takes 0 drown and 0 H2S hits")

	var col_below_still := DpPhys.column_at("still_edge", 0.0, 0.0, -40.0, 0.0, 13.4, 0.0, false) # 220 m depth (inside anoxic H2S Still!)
	var g_hyk_below := DpPhys.guards_for_dive_mode("hykkousoi_gill", float(col_below_still["p_atm"]), false)
	var hz_hyk_below := KHazard.ambient(col_below_still["ambient_vals"] as Dictionary, g_hyk_below)
	_check(_has_hazard_id(hz_hyk_below, "h2s-still"), "NEG PAIR: hykkousoi_gill below The Still (220m) takes lethal h2s-still poisoning")
	var g_bell_below := DpPhys.guards_for_dive_mode("paktong_bell", float(col_below_still["p_atm"]), false)
	var hz_bell_below := KHazard.ambient(col_below_still["ambient_vals"] as Dictionary, g_bell_below)
	_check(not _has_hazard_id(hz_bell_below, "h2s-still") and not _has_hazard_id(hz_bell_below, "submerged-drown"),
		"paktong_bell at 220m blocks both h2s-still and submerged-drown")

	# Pair B: `free_dive` outside vs. inside a breathable `spider_airbells` silk dome (`in_air_pocket`)
	var col_sp_wet := DpPhys.column_at("spider_airbells", 0.0, 0.0, -18.0, 0.0, 13.4, 0.0, false)
	var hz_free_wet := KHazard.ambient(col_sp_wet["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("free_dive", float(col_sp_wet["p_atm"]), false))
	_check(_has_hazard_id(hz_free_wet, "submerged-drown"), "NEG PAIR: free_dive outside air-bell takes submerged-drown")
	var col_sp_dry := DpPhys.column_at("spider_airbells", 0.0, 0.0, -18.0, 0.0, 13.4, 0.0, true)
	var hz_free_dry := KHazard.ambient(col_sp_dry["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("free_dive", float(col_sp_dry["p_atm"]), true))
	_check(not _has_hazard_id(hz_free_dry, "submerged-drown"), "free_dive inside breathable spider-silk air-bell takes 0 drown hits")

	# Pair C: `ancient_sub` (<= 95 atm) vs `dalab_bathysphere` (<= 210 atm) at `80 atm` (`tsunami_hadal`) & `184 atm` (`baikal_glass_abyss`)
	var col_th := DpPhys.column_at("tsunami_hadal", 0.0, 0.0, -80.0, 0.0, 13.4, 0.0, false) # 1,040 m (~80 atm)
	var hz_sub_th := KHazard.ambient(col_th["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("ancient_sub", float(col_th["p_atm"]), false))
	_check(not _has_hazard_id(hz_sub_th, "hydrostatic-crush"), "ancient_sub (<=95 atm) is crush-safe in 1,040m tsunami_hadal (~80 atm)")
	var hz_sub_bk := KHazard.ambient(c_bk["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("ancient_sub", float(c_bk["p_atm"]), false))
	_check(_has_hazard_id(hz_sub_bk, "hydrostatic-crush"), "NEG PAIR: ancient_sub takes hydrostatic-crush at 2,448m Baikal (184 atm)")
	var hz_bathy_bk := KHazard.ambient(c_bk["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("dalab_bathysphere", float(c_bk["p_atm"]), false))
	_check(not _has_hazard_id(hz_bathy_bk, "hydrostatic-crush") and not _has_hazard_id(hz_bathy_bk, "submerged-drown"),
		"dalab_bathysphere (<=210 atm) survives 2,448m Baikal (184 atm) with 0 crush and 0 drown hits")

	# Pair D: `galvanic_maar` pH 2.1 acid water & `cthonos_limnic` CO2 supersaturation
	var col_gm := DpPhys.column_at("galvanic_maar", 0.0, 0.0, -35.0, 0.0, 13.4, 0.0, false)
	var hz_hyk_gm := KHazard.ambient(col_gm["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("hykkousoi_gill", float(col_gm["p_atm"]), false))
	_check(_has_hazard_id(hz_hyk_gm, "acid-water"), "NEG PAIR: unarmoured hykkousoi_gill takes acid-water burn in pH 2.1 galvanic_maar")
	var hz_bell_gm := KHazard.ambient(col_gm["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("paktong_bell", float(col_gm["p_atm"]), false))
	_check(not _has_hazard_id(hz_bell_gm, "acid-water"), "paktong_bell blocks pH 2.1 acid-water in galvanic_maar")

	var col_cl := DpPhys.column_at("cthonos_limnic", 0.0, 0.0, -30.0, 0.0, 13.4, 0.0, false)
	var hz_hyk_cl := KHazard.ambient(col_cl["ambient_vals"] as Dictionary, DpPhys.guards_for_dive_mode("hykkousoi_gill", float(col_cl["p_atm"]), false))
	_check(_has_hazard_id(hz_hyk_cl, "limnic-co2") and _has_hazard_id(hz_hyk_cl, "hydrostatic-crush"),
		"NEG PAIR: hykkousoi_gill at 1,090m Cthonos takes limnic-co2 and hydrostatic-crush")

	# 4. Instantiate `BiomeTestbed` and Audit All 18 `deeps` Stations
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	_check(tb_scene != null, "loaded biome_testbed.tscn")
	var tb := tb_scene.instantiate()
	root.add_child(tb)
	await process_frame
	await process_frame

	var dp_pass: Node3D = tb.get("dp_region_pass") as Node3D
	var uw_fx: Node3D = tb.get("underwater_fx") as Node3D
	var sky_n: Node = tb.get("sky")
	_check(dp_pass != null and uw_fx != null and sky_n != null, "dp_region_pass, underwater_fx, and sky instantiated on BiomeTestbed")

	var seen_flora_species: Dictionary = {}
	var seen_fauna_species: Dictionary = {}
	var stage_totals := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}
	var provinces_seen: Dictionary = {}

	for sid_v: Variant in DpPhys.STATION_PRESETS.keys():
		var sid := str(sid_v)
		var ok_load := bool(tb.call("load_station", "deeps", sid))
		_check(ok_load, "loaded deeps/" + sid)
		await process_frame

		var st: Dictionary = dp_pass.get("last_stats")
		provinces_seen[str(st.get("province", ""))] = true
		_check(int(st.get("total_flora", 0)) >= 90, "deeps/%s total_flora >= 90 (got %d)" % [sid, int(st.get("total_flora", 0))])
		var work_sum := int(st.get("landforms_built", 0)) + int(st.get("structures", 0)) + int(st.get("wrecks", 0))
		_check(work_sum >= 2, "deeps/%s landforms+structures+wrecks >= 2 (got %d)" % [sid, work_sum])
		_check(int(st.get("fauna_total", 0)) >= 8, "deeps/%s fauna_total >= 8 (got %d)" % [sid, int(st.get("fauna_total", 0))])
		_check(int(st.get("trade_goods", 0)) >= 1, "deeps/%s trade_goods >= 1 (got %d)" % [sid, int(st.get("trade_goods", 0))])
		_check(_count_visible_label3ds(tb) == 0, "deeps/%s has 0 visible Label3Ds" % sid)

		var stg_d: Dictionary = st.get("stages", {})
		for sk: String in stage_totals.keys():
			stage_totals[sk] = int(stage_totals[sk]) + int(stg_d.get(sk, 0))

		var pf: Array = dp_pass.get("placed_flora_records")
		for rec_v: Variant in pf:
			var rec: Dictionary = rec_v
			var spk := str(rec["species"])
			seen_flora_species[spk] = true
			var pos: Vector3 = rec["pos"]
			if sid == "farside_kelp" and spk == "giant_proto_landkelp":
				_check(pos.y >= -40.5, "farside_kelp giant_proto_landkelp restricted to sunlit bench >= -40.5m")
			elif sid in ["still_edge", "black_tide"] and spk == "nacre_oyster_bed":
				var surf_y := float(DpPhys.preset_for(sid)["surface_y"])
				var loc_chem_y := surf_y - DpPhys.chemocline_depth_at(sid, pos.x, pos.z, 0.0, float(dp_pass.get("seiche_surge_k")))
				_check(pos.y >= loc_chem_y + 1.0, "%s nacre_oyster_bed strictly above anoxic H2S Still" % sid)

		var pfn: Array = dp_pass.get("placed_fauna_records")
		for frec_v: Variant in pfn:
			var frec: Dictionary = frec_v
			seen_fauna_species[str(frec["species"])] = true

		# Strict Bioluminescence Law: 0 emissive fauna everywhere EXCEPT `arch_lostcity` & `tsunami_hadal`!
		var em_n := int(st.get("emissive_fauna_nodes", 0))
		if sid in ["arch_lostcity", "tsunami_hadal"]:
			_check(em_n > 0, "deeps/%s spawns earned bioluminescent hadal_vampire_octopod photophores (%d)" % [sid, em_n])
		else:
			_check(em_n == 0, "NEG BIOLUM: deeps/%s has strictly 0 emissive fauna nodes (got %d)" % [sid, em_n])

		# Day (13.4h) & Midnight (01.5h) Zero Volumetric Fog Emission Audit
		var env := sky_n.get("env") as Environment
		var sun_l := sky_n.get("sun") as DirectionalLight3D
		if env != null:
			dp_pass.call("sync_underwater_environment", env, sun_l, uw_fx, 13.4)
			_check(is_zero_approx(env.volumetric_fog_emission_energy), "deeps/%s day volumetric_fog_emission_energy == 0.0" % sid)
			sky_n.set("hour", 1.5)
			sky_n.call("_update")
			dp_pass.call("sync_underwater_environment", env, sun_l, uw_fx, 1.5)
			_check(is_zero_approx(env.volumetric_fog_emission_energy), "deeps/%s night volumetric_fog_emission_energy == 0.0" % sid)
			sky_n.set("hour", 13.4)
			sky_n.call("_update")
			dp_pass.call("sync_underwater_environment", env, sun_l, uw_fx, 13.4)

		# Air-pocket sphere check on `spider_airbells` (12 physical silk air-bell domes, 7 active GPU shader spheres within `vec4 air_pockets[8]`)
		if sid == "spider_airbells":
			var aps: Array = dp_pass.get("air_pockets")
			_check(int(st.get("structures", 0)) >= 12 and aps.size() >= 7, "spider_airbells builds 12 silk domes and registers >= 7 shader air-pocket spheres (got %d)" % aps.size())
			if not aps.is_empty():
				var ap0: Vector4 = aps[0]
				var inside_p := Vector3(ap0.x, ap0.y, ap0.z)
				var outside_p := Vector3(ap0.x + 65.0, ap0.y, ap0.z + 65.0)
				_check(bool(dp_pass.call("is_point_in_air_pocket", inside_p)), "spider_airbells dome center is inside air pocket")
				_check(not bool(dp_pass.call("is_point_in_air_pocket", outside_p)), "NEG: open lake water 65m away is outside air pockets")

	# Verify all 7 hydro-provinces & all 14 flora species & all 5 growth stages were exercised
	_check(provinces_seen.size() == 7, "all 7 Scale-Model-5.1 hydro-provinces exercised (got %d)" % provinces_seen.size())
	var missing_fl: Array[String] = []
	for fsp: String in DpFloraFauna.FLORA_SPECIES:
		if not seen_flora_species.has(fsp):
			missing_fl.append(fsp)
	_check(missing_fl.is_empty(), "all 14 underwater flora/bioherm species spawned across 18 stations (missing=%s)" % str(missing_fl))
	for sk2: String in stage_totals.keys():
		_check(int(stage_totals[sk2]) >= 150, "5-stage succession stage '%s' well-populated (%d)" % [sk2, int(stage_totals[sk2])])
	for req_fauna: String in ["veilrider", "mudwalker", "hadal_vampire_octopod", "whalefall_osteochiton", "baikal_glass_amphipod", "bell_silk_weaver", "brinicle_worm_hexapod", "halocline_skimmer", "rift_abyssal_gapemaw", "ring-whale", "lake-plesiosaur"]:
		_check(seen_fauna_species.has(req_fauna), "spawned signature underwater fauna: " + req_fauna)

	# 5. Verify Clean Surface-Biome Restoration (`BG_SKY` & `underwater_fx.visible == false`)
	var ok_xa := bool(tb.call("load_station", "xanadu", "pleasure-dome"))
	_check(ok_xa, "switched back from deeps to surface biome xanadu/pleasure-dome")
	await process_frame
	_check(not uw_fx.visible, "underwater_fx cleanly hidden on surface biome")
	var env_xa := sky_n.get("env") as Environment
	if env_xa != null:
		_check(env_xa.background_mode == Environment.BG_SKY, "WorldEnvironment restored to BG_SKY on surface biome")

	# Clean teardown of static caches to prevent RID leaks
	tb.call("_release_cross_biome_static_caches", str(tb.get("current_biome_id")))
	DpSetpieces.release_static_caches()
	tb.free()
	await process_frame
	KHazard.shutdown()

	if _fails.is_empty():
		print("DEEPS_GLOBAL_UNDERWATER_TEST_PASS (%d checks)" % _checks)
		quit(0)
	else:
		print("DEEPS_GLOBAL_UNDERWATER_TEST_FAIL (%d/%d failed)" % [_fails.size(), _checks])
		quit(1)
