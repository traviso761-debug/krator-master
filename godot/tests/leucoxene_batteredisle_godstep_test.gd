extends SceneTree
## NEGATIVE-PAIRED HEADLESS VERIFICATION SUITE FOR LEUCOXENE, BATTERED ISLE & GODSTEP
## (`godot/tests/leucoxene_batteredisle_godstep_test.gd`).

const LxFloraAndFauna := preload("res://leucoxene/lx_flora_and_fauna.gd")
const BiFloraAndLandforms := preload("res://batteredisle/bi_flora_and_landforms.gd")
const GpRegionLook := preload("res://godstep/gp_region_look.gd")

var passed := 0
var failed := 0
var _frame := 0
var _running := false


func _check(ok: bool, label: String, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_suite()
	return false


func _count_emissives(n: Node) -> int:
	var bad := 0
	if n is Node3D and not (n as Node3D).visible:
		return 0
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override is StandardMaterial3D and (mi.material_override as StandardMaterial3D).emission_enabled:
			bad += 1
		elif mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var m := mi.get_surface_override_material(si)
				if m == null:
					m = mi.mesh.surface_get_material(si)
				if m is StandardMaterial3D and (m as StandardMaterial3D).emission_enabled:
					bad += 1
	elif n is MultiMeshInstance3D:
		var mmi := n as MultiMeshInstance3D
		if mmi.multimesh != null and mmi.multimesh.mesh != null:
			for si2: int in range(mmi.multimesh.mesh.get_surface_count()):
				var m2 := mmi.multimesh.mesh.surface_get_material(si2)
				if m2 is StandardMaterial3D and (m2 as StandardMaterial3D).emission_enabled:
					bad += 1
	for ch: Node in n.get_children():
		bad += _count_emissives(ch)
	return bad


func _run_suite() -> void:
	print("=== LEUCOXENE, BATTERED ISLE & GODSTEP NEGATIVE-PAIRED VERIFICATION SUITE ===")
	root.content_scale_size = Vector2i(1920, 1080)

	var packed := load("res://biome_testbed.tscn") as PackedScene
	_check(packed != null, "biome_testbed.tscn loads")
	if packed == null:
		quit(1)
		return
	var host := packed.instantiate() as Node3D
	root.add_child(host)
	await process_frame
	await process_frame

	var lx_pass := host.get("lx_region_pass") as Node3D
	var bi_pass := host.get("bi_region_pass") as Node3D
	var gp_pass := host.get("gp_region_pass") as Node3D
	_check(lx_pass != null and bi_pass != null and gp_pass != null, "lx/bi/gp passes wired on BiomeTestbed")

	# =========================================================================
	# PART 1: LEUCOXENE (`upper-lee`, `heartland`, `cloud-edge`)
	# =========================================================================
	_check(LxFloraAndFauna.leuco_wet(8.75) > 0.75, "LEUCO.wet(08:45) morning meltwater peak > 0.75")
	_check(LxFloraAndFauna.leuco_wet(13.5) == 0.0 and LxFloraAndFauna.leuco_wet(1.5) == 0.0, "LEUCO.wet(13:30 noon) == 0.0 and LEUCO.wet(01:30 night) == 0.0")

	for sid_lx: String in ["upper-lee", "heartland", "cloud-edge"]:
		var ok_lx := bool(host.call("load_station", "leucoxene", sid_lx))
		await process_frame
		_check(ok_lx, "leucoxene/%s loads cleanly" % sid_lx)
		var dishes: Array = lx_pass.get("placed_dishes")
		var tails: Array = lx_pass.get("placed_tails")
		var flora_lx: Array = lx_pass.get("placed_flora")
		_check(dishes.size() >= 15, "leucoxene/%s has >= 15 anatase saucers/films" % sid_lx, "got %d" % dishes.size())

		var tilt_violations := 0
		var young_flow_dishes := 0
		var old_flow_tables := 0
		for d_v: Variant in dishes:
			var d := d_v as Dictionary
			var sp := str(d["species"])
			if sp in ["dish", "shelf", "table"] and float(d["up_dot"]) < 0.995:
				tilt_violations += 1
			if float(d["flow_age"]) < 30.0:
				young_flow_dishes += 1
			if sp == "table" and float(d["flow_age"]) >= 1800.0:
				old_flow_tables += 1
		_check(tilt_violations == 0, "leucoxene/%s: 0 dish/shelf/table zenith-tilt violations (all up_dot >= 0.995)" % sid_lx, "violations=%d" % tilt_violations)
		_check(young_flow_dishes == 0, "leucoxene/%s: strictly 0 dishes on <30 yr bare glassy basalt flow" % sid_lx, "got %d" % young_flow_dishes)
		if sid_lx == "upper-lee":
			_check(old_flow_tables > 0, "leucoxene/upper-lee: > 0 giant anatase tables on 4,500-yr old flow", "got %d" % old_flow_tables)

		# Negative check: 0 non-anatase plants inside any dish/table's sterile H2O2 peroxide collar!
		var collar_intrusions := 0
		for fl_v: Variant in flora_lx:
			var fl := fl_v as Dictionary
			var fsp := str(fl["species"])
			if fsp in ["paper", "dish", "shelf", "table"]:
				continue
			var fp := Vector2(float(fl["x"]), float(fl["z"]))
			for d_v2: Variant in dishes:
				var d2 := d_v2 as Dictionary
				if str(d2["species"]) == "paper":
					continue
				var dp := Vector2(float(d2["x"]), float(d2["z"]))
				var sterile_r := float(d2["radius"]) + float(d2["collar_w"]) * 0.85
				if fp.distance_to(dp) < sterile_r:
					collar_intrusions += 1
					break
		_check(collar_intrusions == 0, "leucoxene/%s: strictly 0 plants inside sterile H2O2 peroxide collars" % sid_lx, "intrusions=%d" % collar_intrusions)

		var uphill_tails := 0
		for t_v: Variant in tails:
			var tr := t_v as Dictionary
			if float(tr["end_y"]) > float(tr["start_y"]) + 0.08:
				uphill_tails += 1
		_check(tails.size() > 0 and uphill_tails == 0, "leucoxene/%s: all green partner tails run strictly downhill (-grad h)" % sid_lx, "tails=%d uphill=%d" % [tails.size(), uphill_tails])
		_check(_count_emissives(lx_pass) == 0, "leucoxene/%s: strictly 0 emissive surfaces (0 glow)" % sid_lx)

	# =========================================================================
	# PART 2: BATTERED ISLE (`cove`, `plug`, `rampart`, `strait`)
	# =========================================================================
	var strand_by_st: Dictionary = {}
	var ni_by_st: Dictionary = {}
	var min_tall_y_by_st: Dictionary = {}
	var kelp_above_sea := 0

	for sid_bi: String in ["cove", "plug", "rampart", "strait"]:
		var ok_bi := bool(host.call("load_station", "batteredisle", sid_bi))
		await process_frame
		_check(ok_bi, "batteredisle/%s loads cleanly" % sid_bi)
		var fl_bi: Array = bi_pass.get("placed_flora")
		var strand_n := 0
		var ni_n := 0
		var min_tall_y := 1e9
		for f_v: Variant in fl_bi:
			var fd := f_v as Dictionary
			var sp_b := str(fd["species"])
			var fy := float(fd["y"])
			if sp_b in BiFloraAndLandforms.LEEWARD_STRAND_SPECIES:
				strand_n += 1
			if sp_b in BiFloraAndLandforms.ULTRAMAFIC_NI_SPECIES:
				ni_n += 1
			if sp_b in BiFloraAndLandforms.TALL_RIGID_TREES:
				min_tall_y = minf(min_tall_y, fy)
			if sp_b == "soundkelp" and fy > -0.45:
				kelp_above_sea += 1
		strand_by_st[sid_bi] = strand_n
		ni_by_st[sid_bi] = ni_n
		min_tall_y_by_st[sid_bi] = min_tall_y

		var wroot_bi := host.get("world_root") as Node3D
		var has_hulk := (wroot_bi.find_child("BiRampartInlandTsunamiHulk_State0", true, false) != null)
		if sid_bi == "rampart":
			_check(has_hulk, "batteredisle/rampart preserves BiRampartInlandTsunamiHulk_State0 castaway hulk")
			bi_pass.call("set_batter_mode", "calm")
			var bh_calm := int(bi_pass.call("get_active_blowhole_count"))
			bi_pass.call("set_batter_mode", "drawdown")
			var bh_dd := int(bi_pass.call("get_active_blowhole_count"))
			var sea_dd := float(bi_pass.get("_sea_level_m"))
			bi_pass.call("set_batter_mode", "calm")
			_check(bh_calm == 3 and bh_dd == 0 and is_equal_approx(sea_dd, -12.0), "batteredisle/rampart: calm=3 active blowholes vs tsunami drawdown (-12 m) = 0 active blowholes", "calm=%d dd=%d sea=%.1f" % [bh_calm, bh_dd, sea_dd])
		elif sid_bi == "plug":
			_check(not has_hulk, "batteredisle/plug negative pair has 0 tsunami ship hulks")
		_check(_count_emissives(bi_pass) == 0, "batteredisle/%s: strictly 0 emissive/cyan-circuit surfaces on exile dress" % sid_bi)

	_check(int(strand_by_st["cove"]) > 0 and int(strand_by_st["rampart"]) == 0 and int(strand_by_st["plug"]) == 0, "batteredisle: coconut/leeward strand > 0 on cove and == 0 on WNW rampart & plug", str(strand_by_st))
	_check(int(ni_by_st["plug"]) > 0 and int(ni_by_st["strait"]) == 0, "batteredisle: Ni metallophytes > 0 on olivine plug and == 0 on coal=201 strait collar", str(ni_by_st))
	_check(float(min_tall_y_by_st["rampart"]) >= 55.0 and float(min_tall_y_by_st["cove"]) <= 32.0, "batteredisle: WNW rampart tall trees strictly >= +55 m trimline vs leeward cove lower trimline", "rampart=%.1f cove=%.1f" % [float(min_tall_y_by_st["rampart"]), float(min_tall_y_by_st["cove"])])
	_check(kelp_above_sea == 0, "batteredisle: soundkelp strictly submarine (y <= -0.5 m)")

	# =========================================================================
	# PART 3: GODSTEP (`bench`, `rille`, `hearths`, `redlands`, `wall`)
	# =========================================================================
	var dry_redstalk := 0
	var south_mossmat := 0
	var saltpan_plants := 0
	var redlands_outside_plants := 0
	var alecap_rille := 0
	var spiral_rh := 0
	var spiral_lh := 0

	for sid_gp: String in ["bench", "rille", "hearths", "redlands", "wall"]:
		var ok_gp := bool(host.call("load_station", "godstep", sid_gp))
		await process_frame
		_check(ok_gp, "godstep/%s loads cleanly" % sid_gp)
		var fl_gp: Array = gp_pass.get("placed_flora")
		var st_gp: Dictionary = gp_pass.get("last_stats")
		_check(int(st_gp.get("buildings_placed", 0)) >= 1 and int(st_gp.get("trade_cargo_placed", 0)) >= 5, "godstep/%s has Talovolci/Iziz architecture & >= 5 trade goods" % sid_gp, str(st_gp))

		for fg_v: Variant in fl_gp:
			var fg := fg_v as Dictionary
			var sp_g := str(fg["species"])
			if sp_g == "redstalk" and float(fg["wet"]) < 0.549:
				dry_redstalk += 1
			if sp_g == "mossmat" and float(fg["north"]) <= 0.08:
				south_mossmat += 1
			if sid_gp == "redlands":
				var dp2 := Vector2(float(fg["x"]), float(fg["z"])).distance_to(GpRegionLook.SALTOMAGOS_CENTER)
				if dp2 < GpRegionLook.SALTOMAGOS_CORE_R:
					saltpan_plants += 1
				else:
					redlands_outside_plants += 1
			if sid_gp == "rille" and sp_g == "alecap":
				alecap_rille += 1
			if sid_gp == "wall":
				if sp_g in ["coilbark_r", "volute_r"]:
					spiral_rh += 1
				elif sp_g in ["coilbark_l", "volute_l"]:
					spiral_lh += 1

		if sid_gp == "hearths":
			var hg_pass := host.get("hg_thermosynth_pass") as Node3D
			_check(hg_pass != null and hg_pass.get_child_count() > 0, "godstep/hearths coexists cleanly with HgThermosynthScript Cold Hearths")
		_check(_count_emissives(gp_pass) == 0, "godstep/%s: strictly 0 emissive surfaces" % sid_gp)

	_check(dry_redstalk == 0, "godstep: redstalk strictly confined to wet >= 0.55 seeps/terraces", "violations=%d" % dry_redstalk)
	_check(south_mossmat == 0, "godstep: mossmat strictly confined to north > 0.08 slopes", "violations=%d" % south_mossmat)
	_check(saltpan_plants == 0 and redlands_outside_plants >= 20, "godstep/redlands: 0 plants inside Saltomagos salt-pan core vs >= 20 halophytes/scrub outside", "inside=%d outside=%d" % [saltpan_plants, redlands_outside_plants])
	_check(alecap_rille > 0, "godstep/rille: dark-grown alecap fungus present inside tube_god_07 mouth", "got %d" % alecap_rille)
	_check(spiral_rh > 0 and spiral_lh > 0, "godstep/wall: both right-handed (+1) and mirror left-handed (-1) spiral trees present", "rh=%d lh=%d" % [spiral_rh, spiral_lh])

	print("==================================================================")
	print("LX / BI / GP SUITE SUMMARY: %d passed, %d failed" % [passed, failed])
	print("==================================================================")
	host.queue_free()
	quit(0 if failed == 0 else 1)
