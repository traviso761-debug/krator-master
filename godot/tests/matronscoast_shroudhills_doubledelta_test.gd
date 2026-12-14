extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 11 Coastal & Estuarine Biomes:
##   1. Matron's Coast (`matronscoast` — 4 stations: `skerry`, `browsewood`, `kelpfront`, `cloudslope`)
##   2. Shrouded Hills (`shroudhills` — 3 stations: `cove`, `canopy`, `cloaktor`)
##   3. Double Delta (`doubledelta` — 5 stations: `bioherm` [alias `braid`], `bitumen` [alias `scour`], `throat`, `bar`, `lip`)
## (`godot/tests/matronscoast_shroudhills_doubledelta_test.gd`).

const KSnailPhys := preload("res://krator/biome/snail_phys.gd")
const KShroudhillsPhys := preload("res://krator/biome/shroudhills_phys.gd")
const KDDeltaPhys := preload("res://krator/biome/ddelta_phys.gd")
const ShFloraAndEpiphytes := preload("res://shroudhills/sh_flora_and_epiphytes.gd")
const DdFloraAndBioherms := preload("res://doubledelta/dd_flora_and_bioherms.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")

var passed := 0
var failed := 0
var _frame := 0
var _running := false


func _check(cond: bool, msg: String, detail: String = "") -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		print("FAIL: %s%s" % [msg, (" [" + detail + "]") if not detail.is_empty() else ""])


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_all()
	return false


func _total_dose_at(host: Node3D, p: Vector3, kind_filter: String = "") -> float:
	var hw: Variant = host.get("hazard_world")
	if hw == null:
		return 0.0
	var hs: Variant = hw.get("hazards")
	if hs == null:
		return 0.0
	var recs: Array = hs.get("records")
	var sum_d := 0.0
	for r_v: Variant in recs:
		var rec := r_v as Dictionary
		var h := KHazard.of(rec)
		if not kind_filter.is_empty() and str(h.get("kind", "")) != kind_filter:
			continue
		sum_d += KHazard.dose(rec, p, 0.0, 0.0)
	return sum_d


func _audit_zero_bio_emission_and_labels(root_node: Node, allow_brazier: bool, tag: String) -> void:
	var bad_emissive := 0
	var bad_sample := ""
	var label3d_count := 0
	var stack: Array[Node] = [root_node]
	var seen_mats: Dictionary = {}

	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3d_count += 1
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			var mats: Array[Material] = []
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.material_override != null:
					mats.append(mi.material_override)
				elif mi.mesh != null:
					for si: int in range(mi.mesh.get_surface_count()):
						var sm := mi.get_surface_override_material(si)
						if sm == null:
							sm = mi.mesh.surface_get_material(si)
						if sm != null:
							mats.append(sm)
			else:
				var mmi := cur as MultiMeshInstance3D
				if mmi.material_override != null:
					mats.append(mmi.material_override)
				elif mmi.multimesh != null and mmi.multimesh.mesh != null:
					for si2: int in range(mmi.multimesh.mesh.get_surface_count()):
						var sm2 := mmi.multimesh.mesh.surface_get_material(si2)
						if sm2 != null:
							mats.append(sm2)
			for m: Material in mats:
				var mid := m.get_instance_id()
				if seen_mats.has(mid):
					continue
				seen_mats[mid] = true
				if m is StandardMaterial3D:
					var std := m as StandardMaterial3D
					if std.emission_enabled and std.emission_energy_multiplier > 0.001:
						var is_ember := allow_brazier and cur.name.to_lower().contains("ember")
						if not is_ember:
							bad_emissive += 1
							if bad_sample.is_empty():
								bad_sample = cur.name
		for ch: Node in cur.get_children():
			stack.append(ch)

	_check(label3d_count == 0, "%s: 0 English Label3D nodes" % tag, "got %d" % label3d_count)
	_check(bad_emissive == 0, "%s: 0 biological emissive StandardMaterial3D materials" % tag, "count=%d sample=%s" % [bad_emissive, bad_sample])


func _find_descendant_named(root_node: Node, substr: String) -> int:
	var n := 0
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.name.contains(substr):
			n += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return n


func _test_physics_modules() -> void:
	# 1. KSnailPhys invariants
	var pc_low := KSnailPhys.pulmonate_ceiling_at(80.0, 0.97)
	var pc_dry := KSnailPhys.pulmonate_ceiling_at(80.0, 0.35)
	_check(float(pc_low["pAtm"]) > 1.55 and bool(pc_low["megafaunaViable"]), "KSnailPhys: 1.6 atm lowland pulmonate megafauna viable", str(pc_low))
	_check(not bool(pc_dry["megafaunaViable"]), "KSnailPhys: dry air blocks giant pulmonates", str(pc_dry))

	var sin_n := 0
	for s_i: int in range(2500):
		var ch := KSnailPhys.chirality_of(10000 + s_i)
		if bool(ch["sinistral"]):
			sin_n += 1
	var sin_frac := float(sin_n) / 2500.0
	_check(sin_frac >= 0.010 and sin_frac <= 0.032, "KSnailPhys: chirality_of ~2% sinistral Queen-Shell rate", "frac=%.4f (%d/2500)" % [sin_frac, sin_n])

	var bl_low := KSnailPhys.browse_line_at(0.0, 0.0, KSnailPhys.site_for("browsewood"), {"elevM": 220.0})
	var bl_high := KSnailPhys.browse_line_at(0.0, 0.0, KSnailPhys.site_for("cloudslope"), {"elevM": 2150.0})
	_check(absf(float(bl_low["treeSkirtM"]) - 2.20) <= 0.08, "KSnailPhys: lowland 2.20 m radula browse-line skirt", str(bl_low))
	_check(float(bl_high["treeSkirtM"]) < float(bl_low["treeSkirtM"]) - 0.35, "KSnailPhys: +2,150 m cloudslope browse line tapers downward", str(bl_high))

	var ae_low := KSnailPhys.ant_exclusion_at(180.0, 0.65, 4200.0)
	_check(not bool(ae_low["drumGallAllowed"]), "KSnailPhys: lowland mucus coat excludes Shroud-Ant Drum-Galls", str(ae_low))
	_check(is_equal_approx(float(KSnailPhys.hazard_spec("slip")["dose"]), 0.0), "KSnailPhys: mucus slip hazard has 0.0 phantom damage dose")
	_check(float(KSnailPhys.hazard_spec("harpoon")["dose"]) > 0.0, "KSnailPhys: harpoon cone-snail poison hazard has positive dose")

	# 2. KShroudhillsPhys invariants
	var c_ok := KShroudhillsPhys.cove_strand_palm_ok({"coast": 0.88, "elevASL": 8.0, "y": 4.2, "seaLevel": 0.0, "slope": 0.12, "tor": 0.0, "granite": 0.2, "path": 0.0})
	var c_bad_inland := KShroudhillsPhys.cove_strand_palm_ok({"coast": 0.10, "elevASL": 180.0, "y": 14.0, "seaLevel": 0.0, "slope": 0.12, "tor": 0.0, "granite": 0.1, "path": 0.0})
	var c_bad_tor := KShroudhillsPhys.cove_strand_palm_ok({"coast": 0.88, "elevASL": 80.0, "y": 4.2, "seaLevel": 0.0, "slope": 0.12, "tor": 0.7, "granite": 0.8, "path": 0.0})
	_check(c_ok and (not c_bad_inland) and (not c_bad_tor), "KShroudhillsPhys: cove_strand_palm_ok true ONLY on sheltered low coastal strand")

	var ar_rattle := KShroudhillsPhys.ant_response(3.8, {"territoryR": 12.0, "onStonePath": false})
	var ar_smudge := KShroudhillsPhys.ant_response(3.8, {"territoryR": 12.0, "smudged": true})
	_check(is_equal_approx(float(ar_rattle["hz"]), 6.0) and str(ar_rattle["state"]) == "drum_rattle", "KShroudhillsPhys: 6.0 Hz Drum-Gall warning rattle", str(ar_rattle))
	_check(is_equal_approx(float(ar_smudge["danger"]), 0.0) and str(ar_smudge["state"]) == "peaceful", "KShroudhillsPhys: Myrtle-Smudge suppresses ant danger to 0.0", str(ar_smudge))

	# 3. KDDeltaPhys invariants
	_check(KDDeltaPhys.resolve_station_id("braid") == "bioherm" and KDDeltaPhys.resolve_station_id("scour") == "bitumen", "KDDeltaPhys: braid->bioherm & scour->bitumen aliases")
	var el_sp := KDDeltaPhys.elasticity({"form": "sponge-bioherm", "velMs": 10.0, "depthM": 16.0})
	var el_bl := KDDeltaPhys.elasticity({"form": "woody-tree", "velMs": 10.0, "depthM": 16.0, "heightM": 12.0})
	_check(bool(el_sp["intact"]) and not bool(el_bl["intact"]), "KDDeltaPhys: hydro-elastic sponge survives 10 m/s bore while rigid bluff tree uproots")


func _run_all() -> void:
	_test_physics_modules()

	# Verify Manifest (72 Biomes, 369 Stations, strict A->Z display name sort)
	var mf_raw := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf := JSON.parse_string(mf_raw) as Dictionary
	var biomes: Array = mf.get("biomes", [])
	_check(biomes.size() >= 72, "Manifest has at least 72 biomes (later waves add more)", "got %d" % biomes.size())
	var total_st := 0
	var prev_nm := ""
	var sort_ok := true
	for b_v: Variant in biomes:
		var b := b_v as Dictionary
		var nm := str(b.get("name", ""))
		if prev_nm != "" and nm.to_lower() < prev_nm.to_lower():
			sort_ok = false
		prev_nm = nm
		total_st += (b.get("stations", []) as Array).size()
	_check(sort_ok, "Manifest biomes sorted strictly A -> Z by display name")
	_check(total_st >= 369, "Manifest has at least 369 total stations", "got %d" % total_st)

	var packed := load("res://biome_testbed.tscn") as PackedScene
	var host := packed.instantiate() as Node3D
	root.add_child(host)

	var mc_pass := host.get("mc_region_pass") as Node3D
	var sh_pass := host.get("sh_region_pass") as Node3D
	var dd_pass := host.get("dd_region_pass") as Node3D
	_check(mc_pass != null and sh_pass != null and dd_pass != null, "BiomeTestbed: mc/sh/dd region passes instantiated")

	# =========================================================================
	# BIOME 1: MATRON'S COAST (`skerry`, `browsewood`, `kelpfront`, `cloudslope`)
	# =========================================================================
	for sid: String in ["skerry", "browsewood", "kelpfront", "cloudslope"]:
		var ok := bool(host.call("load_station", "matronscoast", sid))
		_check(ok, "matronscoast/%s: load_station ok" % sid)
		mc_pass = host.get("mc_region_pass") as Node3D
		var fl_arr: Array = mc_pass.get("placed_flora")
		var fn_arr: Array = mc_pass.call("get_placed_fauna")
		var tg_arr: Array = mc_pass.get("placed_trade_goods")
		var st_dict: Dictionary = mc_pass.get("last_stats")

		_check(fl_arr.size() >= 180, "matronscoast/%s: >= 180 5-stage flora instances" % sid, "got %d" % fl_arr.size())
		var stgs: Array = st_dict.get("stages", [])
		var non_zero_stages := 0
		for sc_n: Variant in stgs:
			if int(sc_n) > 0:
				non_zero_stages += 1
		_check(non_zero_stages == 5, "matronscoast/%s: all 5 growth stages populated" % sid, str(stgs))

		var drum_galls := 0
		var kelp_stubs := 0
		var cloud_podos := 0
		var calc_total := 0
		var calc_bad_ph := 0
		for f_v: Variant in fl_arr:
			var f := f_v as Dictionary
			var sp := str(f["species"])
			if sp == "shroud_drum_gall":
				drum_galls += 1
			elif sp == "velvetkelp_stub":
				kelp_stubs += 1
			elif sp == "cloudpodocarp":
				cloud_podos += 1
			elif sp in ["conchorchid", "shellginger"]:
				calc_total += 1
				if float(f.get("soil_ph", 0.0)) < 7.2:
					calc_bad_ph += 1

		_check(drum_galls == 0, "matronscoast/%s: strictly 0 shroud_drum_gall instances (snail-mucus ant exclusion)" % sid)
		_check(calc_total > 0 and calc_bad_ph == 0, "matronscoast/%s: conchorchid & shellginger 100%% on alkaline coquina middens (pH >= 7.2)" % sid, "tot=%d bad=%d" % [calc_total, calc_bad_ph])
		if sid == "kelpfront":
			_check(kelp_stubs > 10, "matronscoast/kelpfront: rasped velvetkelp_stub bench > 10", "got %d" % kelp_stubs)
		else:
			_check(kelp_stubs == 0, "matronscoast/%s: 0 velvetkelp_stub outside kelpfront" % sid, "got %d" % kelp_stubs)

		if sid == "cloudslope":
			_check(cloud_podos > 10, "matronscoast/cloudslope: montane cloudpodocarp > 10", "got %d" % cloud_podos)
		else:
			_check(cloud_podos == 0, "matronscoast/%s: 0 cloudpodocarp on lowland stations" % sid, "got %d" % cloud_podos)

		var hexapods := 0
		var shag_snails := 0
		for fn_v: Variant in fn_arr:
			var fn := fn_v as Dictionary
			if str(fn.get("clade", "")).to_lower().contains("hexapod"):
				hexapods += 1
			if str(fn.get("species", "")) == "shagshell_snail":
				shag_snails += 1
		_check(hexapods == 0, "matronscoast/%s: strictly 0 hexapod clades (100%% terrestrial gastropod/vertebrate)" % sid)
		_check(int(st_dict.get("sinistral_queens", 0)) >= 1 and int(st_dict.get("dextral_snails", 0)) > int(st_dict.get("sinistral_queens", 0)),
			"matronscoast/%s: >= 1 sinistral Queen-Shell + majority dextral tower-snails" % sid, str(st_dict))
		if sid == "cloudslope":
			_check(shag_snails > 0, "matronscoast/cloudslope: furry shagshell_snail present", "got %d" % shag_snails)
		else:
			_check(shag_snails == 0, "matronscoast/%s: 0 shagshell_snail below +2,150 m" % sid, "got %d" % shag_snails)

		_check(tg_arr.size() == 8, "matronscoast/%s: all 8 Yonni Snail-Coast trade goods wired" % sid, "got %d" % tg_arr.size())

		# Verify slip dose == 0.0 vs poison/drown/thorn > 0.0
		var hw_mc: Variant = host.get("hazard_world")
		var hs_mc: Variant = hw_mc.get("hazards")
		var slip_rec: Dictionary = hs_mc.get("by_id").get("mc:%s:mucus_slip" % sid, {})
		_check(not slip_rec.is_empty() and is_equal_approx(float(KHazard.of(slip_rec).get("dose", -1.0)), 0.0),
			"matronscoast/%s: mucus_slip KHazard registered with dose == 0.0" % sid)
		var thorn_rec: Dictionary = hs_mc.get("by_id").get("mc:%s:radulathorn" % sid, {})
		_check(not thorn_rec.is_empty() and float(KHazard.of(thorn_rec).get("dose", 0.0)) > 0.0,
			"matronscoast/%s: radulathorn KHazard registered with positive dose" % sid)

		_audit_zero_bio_emission_and_labels(mc_pass, false, "matronscoast/" + sid)

	# Matron's Coast A/B `day` <-> `mist` mode test on `browsewood`
	host.call("load_station", "matronscoast", "browsewood")
	mc_pass = host.get("mc_region_pass") as Node3D
	mc_pass.call("set_mist_mode", "day")
	var mk_day := float(mc_pass.call("get_ground_mist_k"))
	var sky_ref: Object = host.get("sky") as Object
	var env_ref := sky_ref.get("env") as Environment
	var fd_day := env_ref.fog_density
	mc_pass.call("set_mist_mode", "mist")
	var mk_mist := float(mc_pass.call("get_ground_mist_k"))
	var fd_mist := env_ref.fog_density
	_check(mk_mist > mk_day + 0.4 and fd_mist > fd_day * 2.5 and is_equal_approx(env_ref.volumetric_fog_emission_energy, 0.0),
		"matronscoast/browsewood: set_mist_mode(day->mist) raises mist_k & fog_density with 0.0 volumetric_fog_emission_energy")
	mc_pass.call("set_mist_mode", "day")

	# =========================================================================
	# BIOME 2: SHROUDED HILLS (`cove`, `canopy`, `cloaktor`)
	# =========================================================================
	for sid_sh: String in ["cove", "canopy", "cloaktor"]:
		var ok_sh := bool(host.call("load_station", "shroudhills", sid_sh))
		_check(ok_sh, "shroudhills/%s: load_station ok" % sid_sh)
		sh_pass = host.get("sh_region_pass") as Node3D
		var fl_sh: Array = sh_pass.get("placed_flora")
		var tg_sh: Array = sh_pass.get("placed_trade_goods")
		var smp_sh: RefCounted = host.get("sampler")

		var cove_littoral := 0
		var tor_trees := 0
		var tor_galls := 0
		var tor_cloaks := 0
		for fv_s: Variant in fl_sh:
			var fs := fv_s as Dictionary
			var sp_s := str(fs["species"])
			var tv_s := float(fs.get("tor", 0.0))
			if sp_s in ShFloraAndEpiphytes.COVE_ONLY_LITTORAL:
				cove_littoral += 1
			if tv_s > 0.45:
				if sp_s in ShFloraAndEpiphytes.HOST_TREES:
					tor_trees += 1
				elif sp_s == "shroud_drum_gall":
					tor_galls += 1
				elif sp_s in ShFloraAndEpiphytes.CLOAKTOR_LITHOPHYTES:
					tor_cloaks += 1

		if sid_sh == "cove":
			_check(cove_littoral > 10, "shroudhills/cove: littoral coconut/covepandan/covehibiscus > 10", "got %d" % cove_littoral)
			_check(_find_descendant_named(sh_pass, "KFAR_BatteredIsleVolcanicPlugHorizon") == 1, "shroudhills/cove: 16 km reciprocal KFAR Battered Isle horizon present")
		else:
			_check(cove_littoral == 0, "shroudhills/%s: strictly 0 littoral coconut/pandan/hibiscus outside cove" % sid_sh, "got %d" % cove_littoral)

		if sid_sh == "cloaktor":
			_check(tor_trees == 0 and tor_galls == 0 and tor_cloaks >= 30,
				"shroudhills/cloaktor: treeless above tor > 0.45 (0 trees, 0 galls, >= 30 scarlet/saffron lithophyte cloaks)",
				"trees=%d galls=%d cloaks=%d" % [tor_trees, tor_galls, tor_cloaks])
			_check(_find_descendant_named(sh_pass, "YonniRoundTelescopingYC1Plinth") == 1, "shroudhills/cloaktor: round telescoping YC1 watch-plinth present")
			_check(_find_descendant_named(sh_pass, "_HillsideTerracePlinth") == 0, "shroudhills/cloaktor: 0 rectangular _HillsideTerracePlinth podiums")

		if sid_sh == "canopy":
			var spans: Array = sh_pass.get("hammock_spans")
			var galls: Array = sh_pass.get("drum_galls")
			var lenses: Array = sh_pass.get("sister_cup_lenses")
			_check(spans.size() >= 8, "shroudhills/canopy: >= 8 3D parabolic-catenary Root-Hammock spans", "got %d" % spans.size())
			var bad_self_span := 0
			for sp_r: Variant in spans:
				var sd := sp_r as Dictionary
				if int(sd.get("treeA", -1)) == int(sd.get("treeB", -1)):
					bad_self_span += 1
			_check(bad_self_span == 0, "shroudhills/canopy: 100%% of Root-Hammocks span distinct host trees (treeA != treeB)")

			# Elevated Sister-Cup Sky-Pond water exclusion check (`sampler.water_h < -1e5` under dry-ground boughs outside ravine creek!)
			var dry_lenses := 0
			var polluted_lenses := 0
			for lp_v: Variant in lenses:
				var lp := lp_v as Vector3
				var ax_lp := 28.0 * sin(lp.z * 0.0036 + 0.4) + 12.0 * cos(lp.z * 0.0085 - 0.7)
				if absf(lp.x - ax_lp) <= 11.5:
					continue # Overhangs the actual ravine creek channel
				var gh_l := float(smp_sh.call("terrain_h", lp.x, lp.z))
				var wh_l := float(smp_sh.call("water_h", lp.x, lp.z))
				if gh_l > 4.5:
					dry_lenses += 1
					if wh_l > -1e5:
						polluted_lenses += 1
			_check(dry_lenses >= 10 and polluted_lenses == 0,
				"shroudhills/canopy: elevated Sister-Cup rainwater lenses excluded from ground water_h grid",
				"dry=%d polluted=%d" % [dry_lenses, polluted_lenses])

			# Negative-paired KHazard dose: > 0 at off-trail Drum-Gall vs == 0.0 on safe Smudge-Myrtle footpath!
			_check(galls.size() >= 4, "shroudhills/canopy: >= 4 off-trail Bole Drum-Galls", "got %d" % galls.size())
			if not galls.is_empty():
				var gp0: Vector3 = (galls[0] as Dictionary)["pos"]
				var dose_at_gall := _total_dose_at(host, gp0)
				var safe_pt: Vector3 = sh_pass.call("safe_footpath_point", "canopy", gp0.z)
				var dose_on_trail := _total_dose_at(host, safe_pt)
				_check(dose_at_gall > 0.20 and is_equal_approx(dose_on_trail, 0.0),
					"shroudhills/canopy: positive acid/hunter dose at Drum-Gall vs 0.0 dose on safe Smudge-Myrtle trail",
					"gall=%.3f trail=%.4f" % [dose_at_gall, dose_on_trail])

			# 3-State Shroud-Ant A/B/C mode & spline-walking worker verification
			var f_drv: RefCounted = sh_pass.call("get_fauna_driver")
			var workers: Array = f_drv.get("_bridge_workers")
			var soldiers: Array = f_drv.get("_gall_soldiers")
			_check(workers.size() >= 12 and soldiers.size() >= 8, "shroudhills/canopy: spline-walking bridge workers & gall soldiers populated")
			if not workers.is_empty() and not soldiers.is_empty():
				var w0_nd := (workers[0] as Dictionary)["node"] as Node3D
				var p_before := w0_nd.position
				f_drv.call("tick_fauna", 0.85, 1.2)
				var p_after := w0_nd.position
				_check(p_before.distance_to(p_after) > 0.05, "shroudhills/canopy: bridge worker marches along 3D catenary spline")

				var s0_nd := (soldiers[0] as Dictionary)["node"] as Node3D
				var s0_hd := (soldiers[0] as Dictionary)["head"] as Node3D
				sh_pass.call("set_shroud_ant_mode", "peaceful")
				var pos_peace := s0_nd.position
				var rot_peace := s0_hd.rotation.length()
				sh_pass.call("set_shroud_ant_mode", "drum_rattle")
				var rot_rattle := s0_hd.rotation.length()
				sh_pass.call("set_shroud_ant_mode", "phalanx")
				var pos_phalanx := s0_nd.position
				_check(rot_rattle > rot_peace + 0.10 and pos_phalanx.distance_to(pos_peace) > 0.65,
					"shroudhills/canopy: 3-state peaceful -> drum_rattle (6 Hz head strike) -> phalanx (+0.85 m surge)",
					"rot_r=%.3f surge_d=%.3f" % [rot_rattle, pos_phalanx.distance_to(pos_peace)])
				sh_pass.call("set_shroud_ant_mode", "peaceful")

		_check(tg_sh.size() == 6, "shroudhills/%s: all 6 Yonni Shrouded Hills trade goods wired" % sid_sh, "got %d" % tg_sh.size())
		_audit_zero_bio_emission_and_labels(sh_pass, true, "shroudhills/" + sid_sh)

	# =========================================================================
	# BIOME 3: DOUBLE DELTA (`bioherm`, `bitumen`, `throat`, `bar`, `lip` + aliases `braid`, `scour`)
	# =========================================================================
	_check(bool(host.call("load_station", "doubledelta", "braid")) and str(host.get("current_station_id")) == "bioherm",
		"doubledelta: 'braid' station alias resolves cleanly to 'bioherm'")
	_check(bool(host.call("load_station", "doubledelta", "scour")) and str(host.get("current_station_id")) == "bitumen",
		"doubledelta: 'scour' station alias resolves cleanly to 'bitumen'")

	for sid_dd: String in ["bioherm", "bitumen", "throat", "bar", "lip"]:
		var ok_dd := bool(host.call("load_station", "doubledelta", sid_dd))
		_check(ok_dd, "doubledelta/%s: load_station ok" % sid_dd)
		dd_pass = host.get("dd_region_pass") as Node3D
		var fl_dd: Array = dd_pass.get("placed_flora")
		var st_dd: Array = dd_pass.call("get_placed_structures")
		var fn_dd: Array = dd_pass.call("get_placed_fauna")
		var tg_dd: Array = dd_pass.call("get_placed_trade_goods")

		# Locked Civilizational Invariant: 0 permanent `class == "building"` below +45.0 m!
		var low_bldgs := 0
		var high_bldgs := 0
		for sr_v: Variant in st_dd:
			var sr := sr_v as Dictionary
			if str(sr.get("class", "")) == "building":
				if float(sr.get("elev_m", 0.0)) < 45.0:
					low_bldgs += 1
				else:
					high_bldgs += 1
		_check(low_bldgs == 0, "doubledelta/%s: STRICTLY 0 permanent buildings below +45.0 m tsunami zone" % sid_dd, "got %d" % low_bldgs)
		if sid_dd == "throat":
			_check(high_bldgs >= 3, "doubledelta/throat: >= 3 hydrated ria.glb permanent landmarks on safe >= +76 m Ria Sound bluff", "got %d" % high_bldgs)
		elif sid_dd == "lip":
			_check(high_bldgs >= 1, "doubledelta/lip: Shore-Kin sk_byssus_court sited >= +45 m on west ultramafic scarp", "got %d" % high_bldgs)

		var low_bluff_trees := 0
		var high_bluff_trees := 0
		var amber_n := 0
		var amber_bad := 0
		var ultra_n := 0
		var ultra_east := 0
		var araucaria_low := 0
		for fd_v: Variant in fl_dd:
			var fd := fd_v as Dictionary
			var sp_d := str(fd["species"])
			var py_d := (fd["pos"] as Vector3).y
			if sp_d in DdFloraAndBioherms.RIGID_BLUFF_TREES:
				if py_d < 37.8:
					low_bluff_trees += 1
				else:
					high_bluff_trees += 1
			if sp_d == "riaamber":
				amber_n += 1
				if float(fd.get("amber_lag01", 0.0)) <= 0.35:
					amber_bad += 1
			if sp_d in DdFloraAndBioherms.ULTRAMAFIC_LIP_SPECIES:
				ultra_n += 1
				if not bool(fd.get("west_ultramafic", false)):
					ultra_east += 1
				if sp_d == "araucaria" and py_d < 24.8:
					araucaria_low += 1

		_check(low_bluff_trees == 0, "doubledelta/%s: 0 rigid bluff trees below +38.0 m tsunami trimline" % sid_dd, "got %d" % low_bluff_trees)
		if sid_dd == "throat":
			_check(high_bluff_trees >= 25, "doubledelta/throat: >= 25 bluff forest/tea/citrus plants above +38 m", "got %d" % high_bluff_trees)

		if sid_dd == "bitumen":
			_check(amber_n >= 15 and amber_bad == 0, "doubledelta/bitumen: riaamber nodules strictly on amberLag01 > 0.35 blue-clay bars", "n=%d bad=%d" % [amber_n, amber_bad])
			var sink_dose := _total_dose_at(host, Vector3(-52.0, 0.5, -94.0), "sink")
			_check(sink_dose > 0.15, "doubledelta/bitumen: liquid bitumen tar-seep registers active sink KHazard", "dose=%.3f" % sink_dose)
		else:
			_check(amber_n == 0, "doubledelta/%s: 0 riaamber outside scoured northern bitumen lobe" % sid_dd, "got %d" % amber_n)

		if sid_dd == "lip":
			_check(ultra_n >= 25 and ultra_east == 0 and araucaria_low == 0,
				"doubledelta/lip: ultramafic pycnandra/verdigris/araucaria strictly west of fault & araucaria >= +25 m",
				"n=%d east=%d low_ar=%d" % [ultra_n, ultra_east, araucaria_low])
		else:
			_check(ultra_n == 0, "doubledelta/%s: 0 ultramafic metallophytes outside lip fault contact" % sid_dd, "got %d" % ultra_n)

		var seen_f_sp: Dictionary = {}
		for fn_r: Variant in fn_dd:
			seen_f_sp[str((fn_r as Dictionary).get("species", ""))] = true
		_check(seen_f_sp.size() >= 5, "doubledelta/%s: >= 5 endemic Double Delta fauna species active" % sid_dd, str(seen_f_sp.keys()))
		_check(tg_dd.size() == 10, "doubledelta/%s: all 10 Double Delta trade goods wired" % sid_dd, "got %d" % tg_dd.size())
		_audit_zero_bio_emission_and_labels(dd_pass, false, "doubledelta/" + sid_dd)

	# Double Delta 3-Mode Ghost-Tsunami A/B/C Test (`calm` -> `drawdown` -> `surge`) on `bioherm`
	host.call("load_station", "doubledelta", "bioherm")
	dd_pass = host.get("dd_region_pass") as Node3D
	dd_pass.call("set_surge_mode", "calm")
	var sp_calm := float(dd_pass.call("get_sponge_scale_y"))
	var tilt_calm := float(dd_pass.call("get_seapen_tilt_deg"))
	var dose_calm := _total_dose_at(host, Vector3(0.0, 1.5, 0.0), "drown")

	dd_pass.call("set_surge_mode", "drawdown")
	var w_dd := float(dd_pass.call("get_water_offset_m"))
	var dose_dd := _total_dose_at(host, Vector3(0.0, 1.5, 0.0), "drown")

	dd_pass.call("set_surge_mode", "surge")
	var w_sg := float(dd_pass.call("get_water_offset_m"))
	var sp_sg := float(dd_pass.call("get_sponge_scale_y"))
	var tilt_sg := float(dd_pass.call("get_seapen_tilt_deg"))
	var raft_sg := float(dd_pass.call("get_raft_lift_m"))
	var dose_sg := _total_dose_at(host, Vector3(0.0, 1.5, 0.0), "drown")

	_check(is_equal_approx(w_dd, -2.2) and is_equal_approx(w_sg, 4.2),
		"doubledelta/bioherm: water_offset_m shifts -2.2 m in drawdown and +4.2 m in surge", "dd=%.2f sg=%.2f" % [w_dd, w_sg])
	_check(is_equal_approx(sp_calm, 1.0) and absf(sp_sg - 0.58) <= 0.03,
		"doubledelta/bioherm: chimneysponge hydro-elastically compresses 42%% (1.0 -> 0.58) in surge", "calm=%.2f sg=%.2f" % [sp_calm, sp_sg])
	_check(tilt_calm < 5.0 and tilt_sg > 80.0,
		"doubledelta/bioherm: seapen & flexible reeds bend ~85 deg flat along bore in surge", "calm=%.1f sg=%.1f" % [tilt_calm, tilt_sg])
	_check(absf(raft_sg - 4.2) <= 0.05,
		"doubledelta/bioherm: tethered floating peat-mat bamboo-rice rafts lift +4.2 m on helical rhizomes in surge", "lift=%.2f" % raft_sg)
	_check(is_equal_approx(dose_calm, 0.0) and is_equal_approx(dose_dd, 0.0) and dose_sg > 0.35,
		"doubledelta/bioherm: dynamic Ghost-Tsunami drown KHazard is 0.0 in calm/drawdown and active (>0.35) in surge",
		"calm=%.3f dd=%.3f sg=%.3f" % [dose_calm, dose_dd, dose_sg])
	dd_pass.call("set_surge_mode", "calm")

	# Night `01:30` Zero-Glow Atmosphere Check
	var sky_n: Object = host.get("sky") as Object
	sky_n.set("hour", 1.5)
	sky_n.call("_update")
	var env_n := sky_n.get("env") as Environment
	_check(env_n != null and env_n.volumetric_fog_emission_energy <= 0.0001, "Night 01:30: volumetric_fog_emission_energy == 0.0")

	print("==================================================================")
	print("WAVE 11 COASTAL & ESTUARINE TEST SUMMARY: %d passed, %d failed" % [passed, failed])
	print("==================================================================")
	host.free()
	KHazard.shutdown()
	quit(0 if failed == 0 else 1)
