extends SceneTree
## Negative-Paired Headless Verification Suite for Springhollows (`5` Stations, 73rd Godot Biome)
## & East Highlands (`7` Stations) 1K-PBR Punch-Up (`godot/tests/springhollows_ehighlands_punchup_test.gd`).

const HollowPhys := preload("res://krator/biome/hollow_phys.gd")
const EhFloraAndLandforms := preload("res://ehighlands/eh_flora_and_landforms.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")

var _fails: Array[String] = []
var _checks: int = 0


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails.append(msg)
		push_error("FAIL: " + msg)


func _count_label3ds(n: Node) -> int:
	if n == null:
		return 0
	var c := 1 if (n is Label3D and (n as Label3D).visible) else 0
	for ch: Node in n.get_children():
		c += _count_label3ds(ch)
	return c


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	# 1. Verify `manifest.json` (`73` biomes sorted strictly A -> Z, `374` stations)
	var mf_txt := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf: Dictionary = JSON.parse_string(mf_txt)
	var b_arr: Array = mf.get("biomes", [])
	_check(b_arr.size() >= 73, "manifest.json has at least 73 biomes (got %d)" % b_arr.size())
	var tot_st := 0
	var prev_nm := ""
	var has_sp := false
	var has_eh := false
	for bv: Variant in b_arr:
		var bd: Dictionary = bv
		var bid := str(bd.get("id", ""))
		var bnm := str(bd.get("name", "")).to_lower()
		if prev_nm != "":
			_check(bnm >= prev_nm, "manifest biomes sorted A->Z (%s >= %s)" % [bnm, prev_nm])
		prev_nm = bnm
		var sts: Array = bd.get("stations", [])
		tot_st += sts.size()
		if bid == "springhollows":
			has_sp = true
			_check(sts.size() == 5, "springhollows has 5 stations")
		elif bid == "ehighlands":
			has_eh = true
			_check(sts.size() == 7, "ehighlands has 7 stations")
	_check(has_sp and has_eh, "both springhollows and ehighlands in manifest")
	_check(tot_st >= 374, "manifest has at least 374 stations (got %d)" % tot_st)

	# Instantiate `biome_testbed.tscn`
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	_check(tb_scene != null, "loaded biome_testbed.tscn")
	var tb := tb_scene.instantiate()
	root.add_child(tb)
	await process_frame
	await process_frame

	# 2. Verify `springhollows/labyrinth` -> `glade` alias
	var ok_alias := bool(tb.call("load_station", "springhollows", "labyrinth"))
	_check(ok_alias and str(tb.get("current_station_id")) == "glade", "springhollows/labyrinth resolves to glade")

	# 3. Verify all 5 `springhollows` stations
	var sp_pass: Node3D = tb.get("sp_region_pass") as Node3D
	_check(sp_pass != null, "sp_region_pass instantiated on biome_testbed")
	var sp_seen_species: Dictionary = {}
	var sp_stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var sp_pine_total := 0
	var sp_pine_off_dike := 0
	var sp_calc_total := 0
	var sp_calc_bad := 0
	var sp_carnelian_relict := 0
	var sp_trade_sum := 0

	for sid: String in ["spring", "shutin", "fenestre", "glade", "porphyryrelict"]:
		var ok_s := bool(tb.call("load_station", "springhollows", sid))
		_check(ok_s, "loaded springhollows/" + sid)
		await process_frame
		var st: Dictionary = sp_pass.get("last_stats")
		_check(int(st.get("trees", 0)) + int(st.get("understory", 0)) > 40, "springhollows/%s flora > 40" % sid)
		_check(int(st.get("landforms", 0)) >= 1, "springhollows/%s landforms >= 1" % sid)
		_check(int(st.get("structures", 0)) >= 1, "springhollows/%s structures >= 1" % sid)
		_check(int(st.get("fauna", 0)) >= 4, "springhollows/%s fauna >= 4" % sid)
		_check(int(st.get("hazards", 0)) >= 1, "springhollows/%s hazards >= 1" % sid)
		_check(_count_label3ds(tb) == 0, "springhollows/%s has 0 visible Label3Ds" % sid)
		sp_trade_sum += int(st.get("trade_goods", 0))

		var spc: Dictionary = st.get("species_counts", {})
		for k: Variant in spc.keys():
			if int(spc[k]) > 0:
				sp_seen_species[str(k)] = true
		var stg: Array = st.get("stage_counts", [])
		for si: int in range(mini(5, stg.size())):
			sp_stage_totals[si] += int(stg[si])

		var pf: Array = sp_pass.get("placed_flora")
		for rec_v: Variant in pf:
			var rec: Dictionary = rec_v
			var spk := str(rec.get("species", ""))
			if spk == "porphyrypine":
				sp_pine_total += 1
				if not bool(rec.get("in_dike", false)):
					sp_pine_off_dike += 1
			elif spk in ["chinkapinoak", "dolomitehornbeam", "whorlolive"]:
				sp_calc_total += 1
				if bool(rec.get("in_dike", false)) or float(rec.get("bleach_scar_01", 0.0)) > 0.12:
					sp_calc_bad += 1
			elif sid == "porphyryrelict" and spk in ["carnelian_organpipe", "erythra_veil", "agate_window"]:
				sp_carnelian_relict += 1

		# Paired A/B Day vs Dusk Bioluminescence & Non-Cavern Negative Audit!
		var mats_d: Dictionary = sp_pass.get("_mats")
		var tufa_m := mats_d.get("tufabryum_glow") as StandardMaterial3D
		sp_pass.call("set_cave_glow_mode", "day")
		_check(is_zero_approx(tufa_m.emission_energy_multiplier), "springhollows/%s day tufabryum emission == 0.0" % sid)
		sp_pass.call("set_cave_glow_mode", "dusk")
		if sid in ["spring", "fenestre", "glade"]:
			_check(tufa_m.emission_energy_multiplier > 0.5, "springhollows/%s dusk tufabryum emission > 0.5 (got %.3f)" % [sid, tufa_m.emission_energy_multiplier])
		else:
			_check(is_zero_approx(tufa_m.emission_energy_multiplier), "springhollows/%s non-cavern dusk tufabryum emission == 0.0" % sid)
		sp_pass.call("set_cave_glow_mode", "auto")

		# Eyeless `alabastercraw` negative check vs sighted glossy-eye positive check on `fenestre`
		if sid == "fenestre":
			var craws := sp_pass.find_children("AlabasterSumpCraw*", "Node3D", true, false)
			var hells := sp_pass.find_children("SapphireBoilHellbender*", "Node3D", true, false)
			_check(craws.size() >= 1, "fenestre spawns alabastercraw")
			if craws.size() >= 1:
				var craw_eyes := (craws[0] as Node).find_children("*Eye*", "MeshInstance3D", true, false)
				_check(craw_eyes.is_empty(), "alabastercraw is strictly eyeless (0 eye meshes)")
			_check(hells.size() >= 1, "fenestre spawns springhellbender")
			if hells.size() >= 1:
				var hell_eyes := (hells[0] as Node).find_children("*Eye*", "MeshInstance3D", true, false)
				_check(hell_eyes.size() >= 2, "springhellbender has glossy 3D eyes")

	_check(sp_seen_species.size() == 25, "all 25 Springhollows flora species spawned across 5 stations (got %d)" % sp_seen_species.size())
	for si2: int in range(5):
		_check(sp_stage_totals[si2] > 0, "Springhollows stage %d > 0" % si2)
	_check(sp_pine_total > 15 and sp_pine_off_dike == 0, "porphyrypine 100%% on dikes (%d total, %d off-dike)" % [sp_pine_total, sp_pine_off_dike])
	_check(sp_calc_total > 20 and sp_calc_bad == 0, "calciphiles 100%% off dikes & Bleach-Scar (%d total, %d bad)" % [sp_calc_total, sp_calc_bad])
	_check(sp_carnelian_relict > 10, "Carnelian Erythrophyll clade active on porphyryrelict (%d)" % sp_carnelian_relict)
	_check(sp_trade_sum >= 11, "Springhollows places >= 11 trade cargo props across 5 stations (got %d)" % sp_trade_sum)

	# 4. Verify all 7 `ehighlands` stations
	var eh_pass: Node3D = tb.get("eh_region_pass") as Node3D
	_check(eh_pass != null, "eh_region_pass instantiated on biome_testbed")
	var eh_seen_species: Dictionary = {}
	var eh_seen_protos: Dictionary = {}
	var eh_stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var wormwick_total := 0
	var wormwick_far := 0

	for esid: String in ["plateau", "lesser", "tiguantin", "face", "mixed", "montane", "treeline"]:
		var ok_e := bool(tb.call("load_station", "ehighlands", esid))
		_check(ok_e, "loaded ehighlands/" + esid)
		await process_frame
		var est: Dictionary = eh_pass.get("last_stats")
		var wroot: Node3D = tb.get("world_root") as Node3D

		_check(int(est.get("trees", 0)) + int(est.get("understory", 0)) > 20, "ehighlands/%s flora > 20" % esid)
		_check(float(est.get("mean_lean_dot_giant", 0.0)) > 0.90, "ehighlands/%s NE Gas-Giant phototropism dot > 0.90 (got %.3f)" % [esid, float(est.get("mean_lean_dot_giant", 0.0))])
		_check(int(est.get("structures", 0)) >= 1, "ehighlands/%s native structures >= 1" % esid)
		_check(int(est.get("fauna_total", 0)) >= 12, "ehighlands/%s fauna_total >= 12" % esid)
		_check(int(est.get("trade_cargo_placed", 0)) >= 3, "ehighlands/%s trade cargo >= 3" % esid)
		_check(_count_label3ds(tb) == 0, "ehighlands/%s has 0 visible Label3Ds" % esid)

		# Verify legacy Items are 100% hidden & only `ehigh/mother` on `plateau` remains visible among Buckets!
		var bnode := wroot.get_node_or_null("Buckets")
		var vis_buckets := 0
		if bnode != null:
			for bch: Node in bnode.get_children():
				if bch is Node3D and (bch as Node3D).visible:
					vis_buckets += 1
		if esid == "plateau":
			_check(vis_buckets == 1 and bool(est.get("mother_upgraded", false)), "plateau keeps & upgrades only ehigh/mother bucket (vis=%d)" % vis_buckets)
		else:
			_check(vis_buckets == 0, "ehighlands/%s hides all broken legacy Buckets (vis=%d)" % [esid, vis_buckets])

		var inode := wroot.get_node_or_null("Items")
		var vis_items := 0
		if inode != null:
			for ich: Node in inode.get_children():
				if ich is Node3D and (ich as Node3D).visible:
					vis_items += 1
		_check(vis_items == 0, "ehighlands/%s hides all legacy 5-sided stick/quad Items (vis=%d)" % [esid, vis_items])

		var fspc: Dictionary = est.get("flora_species_counts", {})
		for fk: Variant in fspc.keys():
			if int(fspc[fk]) > 0:
				eh_seen_species[str(fk)] = true
		var estg: Array = est.get("stage_counts", [])
		for esi: int in range(mini(5, estg.size())):
			eh_stage_totals[esi] += int(estg[esi])

		var epf: Array = eh_pass.get("placed_flora")
		var lesser_cold_violations := 0
		for erec_v: Variant in epf:
			var erec: Dictionary = erec_v
			eh_seen_protos[str(erec.get("proto", ""))] = true
			var esp := str(erec.get("species", ""))
			var epos: Vector3 = erec["pos"]
			if esid == "lesser" and EhFloraAndLandforms.lesser_warm_at(epos.x, epos.z) <= 0.16:
				lesser_cold_violations += 1
			if esp == "eh_wormwick":
				wormwick_total += 1
				if float(erec.get("glasstower_dist_m", 999.0)) >= 22.0:
					wormwick_far += 1

		if esid == "lesser":
			var gp: Node3D = tb.get("grass_pass") as Node3D
			_check(gp != null and not gp.visible, "lesser suppresses generic grass_pass on barren volcanic ash")
			_check(lesser_cold_violations == 0, "lesser has 0 plants on barren cold ash outside warm > 0.16 (%d)" % lesser_cold_violations)

		if esid == "tiguantin":
			_check(eh_pass.find_children("GuariTerraces*", "Node3D", true, false).size() >= 2, "tiguantin builds >= 2 native GuArch terrace flights")
			_check(eh_pass.find_children("GuariSpringhouse*", "Node3D", true, false).size() >= 1, "tiguantin builds native GuArch springhouse")
			_check(eh_pass.find_children("EhHistoryMonksSkylightWinchCamp*", "Node3D", true, false).size() >= 1, "tiguantin builds History Monks 3-tripod winch camp")

		# Paired Noon vs Midnight `glasstower` sun-backlit translucency & ambient night-freeze hazard check on `plateau` & `face`!
		var sky_n: Node3D = tb.get("sky") as Node3D
		var hw: KHazardWorld = tb.get("hazard_world") as KHazardWorld
		if esid == "plateau" and sky_n != null and hw != null:
			sky_n.set("hour", 12.0)
			sky_n.call("_update")
			eh_pass.call("_sync_diurnal_optics")
			_check(float(eh_pass.call("get_glasstower_day_sun_w")) > 0.85, "plateau noon glasstower day_sun_w > 0.85")
			var amb_noon := hw.hazards.ambient(Vector3(180.0, 236.0, -510.0))
			var noon_hypox := false
			var noon_freeze := false
			for ah: Variant in amb_noon:
				var eff := str((ah as Dictionary).get("effect", ""))
				if eff == "suffocate":
					noon_hypox = true
				elif eff == "freeze":
					noon_freeze = true
			_check(noon_hypox and not noon_freeze, "plateau noon has thin-air hypoxia but 0 daytime freeze")

			sky_n.set("hour", 1.5)
			sky_n.call("_update")
			eh_pass.call("_sync_diurnal_optics")
			_check(is_zero_approx(float(eh_pass.call("get_glasstower_day_sun_w"))), "plateau midnight glasstower day_sun_w == 0.0 (zero night glow!)")
			var s_env := sky_n.get("env") as Environment
			if s_env != null:
				_check(is_zero_approx(s_env.volumetric_fog_emission_energy), "midnight volumetric_fog_emission_energy == 0.0")
			var amb_night := hw.hazards.ambient(Vector3(180.0, 236.0, -510.0))
			var night_freeze := false
			for ah2: Variant in amb_night:
				if str((ah2 as Dictionary).get("effect", "")) == "freeze":
					night_freeze = true
			_check(night_freeze, "plateau midnight triggers ambient freeze hazard")
			sky_n.set("hour", 15.0)
			sky_n.call("_update")
			eh_pass.call("_sync_diurnal_optics")

		elif esid == "face" and hw != null:
			var amb_face := hw.hazards.ambient(Vector3(-530.0, 360.0, 0.0))
			var face_hypox := false
			for ah3: Variant in amb_face:
				if str((ah3 as Dictionary).get("effect", "")) == "suffocate":
					face_hypox = true
			_check(not face_hypox, "lower face (0.82 atm) has 0 thin-air hypoxia hits (negative control)")

	var missing_eh: Array[String] = []
	for sp_req: String in EhFloraAndLandforms.ALL_SPECIES:
		if not eh_seen_species.has(sp_req):
			missing_eh.append(sp_req)
	_check(eh_seen_species.size() == 15, "all 15 canonical E Highlands species spawned across 7 stations (got %d, missing=%s)" % [eh_seen_species.size(), str(missing_eh)])
	for fmorph: String in ["eh_combed_fir", "eh_combed_fir_flagged", "eh_combed_fir_krummholz"]:
		_check(eh_seen_protos.has(fmorph), "3-morph combed_fir spawned morph: " + fmorph)
	for esi2: int in range(5):
		_check(eh_stage_totals[esi2] > 0, "E Highlands stage %d > 0" % esi2)
	_check(wormwick_total >= 8 and wormwick_far == 0, "100%% of eh_wormwick within < 22 m of mature glasstower (%d total, %d far)" % [wormwick_total, wormwick_far])

	tb.call("_release_cross_biome_static_caches", str(tb.get("current_biome_id")))
	var eh_sc := load("res://ehighlands/eh_region_look.gd") as Script
	if eh_sc != null:
		eh_sc.set("_guari_loader", null)
		eh_sc.set("_talei_loader", null)
	tb.free()
	await process_frame
	KHazard.shutdown()

	if _fails.is_empty():
		print("SPRINGHOLLOWS_EHIGHLANDS_PUNCHUP_TEST_PASS (%d checks)" % _checks)
		quit(0)
	else:
		print("SPRINGHOLLOWS_EHIGHLANDS_PUNCHUP_TEST_FAIL (%d/%d failed)" % [_fails.size(), _checks])
		quit(1)
