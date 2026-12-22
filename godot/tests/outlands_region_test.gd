extends SceneTree
## NEGATIVE-PAIRED HEADLESS VERIFICATION SUITE FOR WAVE 9 (`outlands` 7 stations + `outland-gate` 4 stations)
## (`godot/tests/outlands_region_test.gd`)
##
## Verifies all canonical `COLCHK` Power-Voronoi colonial invariants (`98-host-views.js`),
## Seed-Law one-way biological filter, Aware `house` Arcoindian II circuit colony & 10 turned-away
## shun stones, `~66.7%` 6-limbed hexapod ratio & sacred `goldbird` taboo, hydrated cultural kits,
## `KHazard` spatial fields, and strict day/night bioluminescence (`0` fog emission at all hours).

const OlColonyVoronoi := preload("res://outlands_region/ol_colony_voronoi.gd")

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


func _run_suite() -> void:
	print("=== OUTLANDS & OUTLAND GATE WAVE 9 VERIFICATION SUITE ===")

	# 1. Manifest catalog & strict A->Z ordering (`67` biomes, `349` stations)
	var mf_txt := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf: Dictionary = JSON.parse_string(mf_txt)
	var biomes_arr: Array = mf.get("biomes", [])
	_check(biomes_arr.size() >= 67, "manifest has at least 67 biomes (later waves add more)", "got %d" % biomes_arr.size())
	var names_lc: Array[String] = []
	var total_st := 0
	var ol_st := 0
	var og_st := 0
	for b_v: Variant in biomes_arr:
		var bd := b_v as Dictionary
		var bid := str(bd["id"])
		names_lc.append(str(bd.get("name", bid)).to_lower())
		var sts: Array = bd.get("stations", [])
		total_st += sts.size()
		if bid == "outlands":
			ol_st = sts.size()
		elif bid == "outland-gate":
			og_st = sts.size()
	var sorted_names := names_lc.duplicate()
	sorted_names.sort()
	_check(names_lc == sorted_names, "manifest biomes strictly sorted A->Z by display name")
	_check(total_st >= 349, "manifest has >= 349 total stations", "got %d" % total_st)
	_check(ol_st == 7 and og_st == 4, "outlands has 7 stations & outland-gate has 4 stations", "ol=%d og=%d" % [ol_st, og_st])

	# 2. Instantiate Biome Testbed scene
	var packed := load("res://biome_testbed.tscn") as PackedScene
	_check(packed != null, "biome_testbed.tscn loads")
	if packed == null:
		quit(1)
		return
	var host := packed.instantiate() as Node3D
	root.add_child(host)
	await process_frame
	await process_frame

	var ol_pass := host.get("ol_region_pass") as Node3D
	_check(ol_pass != null, "host.ol_region_pass wired")
	if ol_pass == null:
		quit(1)
		return

	# 3. Audit all 7 Outlands stations + canonical `COLCHK` positive & negative checks
	var outlands_stations := ["fog-wall", "river", "gems", "plains", "nursery", "house", "mires"]
	for sid: String in outlands_stations:
		host.call("load_station", "outlands", sid)
		await process_frame
		var tag := "outlands/" + sid
		var st: Dictionary = ol_pass.get("last_stats")
		var vor: RefCounted = ol_pass.get("active_voronoi")
		var recs: Array = ol_pass.get("placed_flora_records")
		var sampler: RefCounted = host.get("sampler")

		_check(int(st.get("ground_upgraded", 0)) >= 2, tag + ": CoreTerrain + FarTerrain upgraded")
		_check(int(st.get("stages_present", 0)) == 5, tag + ": all 5 growth stages populated")
		_check(int(st.get("far_canopy_count", 0)) > 0, tag + ": FarTerrain canopy continuation populated")
		_check(int(st.get("trade_goods_placed", 0)) >= 6, tag + ": >= 6 trade cargo items staged")
		_check(int(st.get("hazards_added", 0)) >= 1, tag + ": KHazard volumes registered")
		_check(not (host.get("grass_pass") as Node3D).visible, tag + ": Earth grass_pass suppressed in alien Outlands")

		# Fauna hexapod ratio (`8 / 12 = 66.7%`) & sacred `goldbird` taboo
		var h_ratio := float(st.get("hexapod_ratio", 0.0))
		_check(h_ratio >= 0.60 and h_ratio <= 0.75, tag + ": ~66.7% 6-limbed hexapod fauna ratio", "got %.3f" % h_ratio)
		_check(int(st.get("sacred_goldbird_count", 0)) >= 1 or sid == "gems", tag + ": sacred goldbird present where expected")

		# `COLCHK` Power-Voronoi checks (`owned`, `solitary`, `seams`)
		var c_own := OlColonyVoronoi.check_owned(recs, vor, sampler)
		_check(bool(c_own["ok"]), tag + ": COLCHK check_owned (0 cross-colony leaks)", str(c_own))
		var c_sol := OlColonyVoronoi.check_solitary(recs)
		_check(bool(c_sol["ok"]), tag + ": COLCHK check_solitary (decomposers carry colony='')", str(c_sol))
		var c_seam := OlColonyVoronoi.check_seams(recs, vor, sampler)
		if sid in ["fog-wall", "river", "gems", "plains", "nursery", "house", "mires"]:
			_check(int(c_seam["bad"]) == 0, tag + ": COLCHK 0 non-wardens on 2-8 m Voronoi seams", str(c_seam))

		var spc: Dictionary = st.get("species_counts", {})
		var earth_crops := int(spc.get("palm", 0)) + int(spc.get("willow", 0)) + int(spc.get("fieldweed", 0))
		var gate_woods := int(spc.get("gate_larch", 0)) + int(spc.get("gate_silk", 0))
		_check(gate_woods == 0, tag + ": 0 Gate ecotone woods inside Outlands")
		if sid == "river":
			_check(earth_crops >= 40, tag + ": ancestral Earth crops present on Coyote Valley terraces", "got %d" % earth_crops)
			_check(int(st.get("buildings_placed", 0)) >= 10 and int(st.get("vessels_placed", 0)) >= 2, tag + ": Valley terrace village & lake reed boats staged")
		else:
			_check(earth_crops == 0, tag + ": NEGATIVE check — 0 Earth crops in wild Outlands basin", "got %d" % earth_crops)

		if sid == "fog-wall":
			var c_t9 := OlColonyVoronoi.check_types9(vor.get("colonies") as Array)
			_check(bool(c_t9["ok"]), tag + ": COLCHK check_types9 (all 9 colonial types seeded!)", str(c_t9))
			var c_min := OlColonyVoronoi.check_miners_on_ore(recs, vor, sampler)
			_check(bool(c_min["ok"]), tag + ": COLCHK check_miners_on_ore (lacecrust strictly on ore)", str(c_min))
			var c_run := OlColonyVoronoi.check_runners_on_reach(recs, vor, sampler)
			_check(bool(c_run["ok"]), tag + ": COLCHK check_runners_on_reach (runners strictly on level==1)", str(c_run))
			_check(int(st.get("fog_emitters_count", 0)) >= 5, tag + ": ATMOS.fogBelt cloud band staged")
			_check(int(c_seam["wardens_on_seam"]) > 0, tag + ": wardens placed along seams")

		elif sid == "gems":
			var c_min_g := OlColonyVoronoi.check_miners_on_ore(recs, vor, sampler)
			_check(bool(c_min_g["ok"]), tag + ": COLCHK lacecrust miners strictly on ore/spoil", str(c_min_g))
			_check(int(st.get("buildings_placed", 0)) >= 6, tag + ": Peak Tribe emerald/turquoise adits & dyehouse staged")

		elif sid == "plains":
			_check(int(spc.get("ember", 0)) > 0, tag + ": scarlet ember seam-warden hedges present")
			_check(int(spc.get("brinefilm", 0)) + int(spc.get("glasstube", 0)) + int(spc.get("saltfan", 0)) > 0, tag + ": Salt colony forms on rose-pink brine pan")
			_check(int(st.get("boundary_stones", 0)) >= 4, tag + ": Coyote contour-carved boundary stones on seams")

		elif sid == "nursery":
			_check(int(spc.get("podtower", 0)) > 0 and int(spc.get("broodpad", 0)) > 0 and int(spc.get("gallstack", 0)) > 0, tag + ": podtower + broodpad + gallstack populated")
			var fsp_n: Dictionary = st.get("fauna_species", {})
			_check(int(fsp_n.get("nurser", 0)) >= 3, tag + ": nurser tender hexapods tending broodpads")

		elif sid == "house":
			# Aware `house` colony, Arcoindian II ruin, 10 outward-facing shun stones & `luck` misfortune hazard!
			var has_house_col := false
			for c_d: Dictionary in (vor.get("colonies") as Array):
				if str(c_d.get("id", "")) == "house":
					has_house_col = true
					break
			_check(has_house_col, tag + ": aware 'house' colony seeded at Trickster's House")
			_check(int(st.get("circuit_traces", 0)) >= 12, tag + ": aware copper lacecrust circuit conduits built")
			_check(int(st.get("shun_stones", 0)) == 10, tag + ": 10 outward-canted turned-away Shun Stones built")
			_check(int(st.get("buildings_placed", 0)) >= 4, tag + ": ruined Arcoindian II half-cave arcology staged")
			var hw: Variant = host.get("hazard_world")
			if hw != null and hw.get("hazards") != null:
				var hzs: Variant = hw.get("hazards")
				var hy_in := float(sampler.call("terrain_h", 0.0, -28.0))
				var hy_out := float(sampler.call("terrain_h", 0.0, 140.0))
				var hits_in: Array = hzs.call("at", Vector3(0.0, hy_in + 0.5, -28.0))
				var hits_out: Array = hzs.call("at", Vector3(0.0, hy_out + 0.5, 140.0))
				var has_luck_in := false
				var has_luck_out := false
				for h_rec: Dictionary in hits_in:
					if str(h_rec.get("kind", "")) == "luck":
						has_luck_in = true
				for h_rec2: Dictionary in hits_out:
					if str(h_rec2.get("kind", "")) == "luck":
						has_luck_out = true
				_check(has_luck_in, tag + ": luck misfortune hazard active inside Shun-Stone ring", str(hits_in.size()))
				_check(not has_luck_out, tag + ": NEGATIVE pair — 0 luck hazard outside Shun-Stone ring", str(hits_out.size()))

		elif sid == "mires":
			var hw_m: Variant = host.get("hazard_world")
			if hw_m != null and hw_m.get("hazards") != null:
				var hzm: Variant = hw_m.get("hazards")
				var my0 := float(sampler.call("terrain_h", 0.0, 0.0))
				var hits_m: Array = hzm.call("at", Vector3(0.0, my0 + 0.5, 0.0))
				var kinds_m: Array[String] = []
				for hm_r: Dictionary in hits_m:
					kinds_m.append(str(hm_r.get("kind", "")))
				_check(kinds_m.has("sink") and kinds_m.has("cold"), tag + ": sink + cold mire hazards active", str(kinds_m))

	# 4. Day vs Night Bioluminescence & Zero Night Fog Glow Verification (on `outlands/house` & `outlands/fog-wall`)
	host.call("load_station", "outlands", "fog-wall")
	await process_frame
	var sky_n: Node3D = host.get("sky")
	var fl_mats: Dictionary = ol_pass.get("_flora_mats")
	var lf_mats: Dictionary = ol_pass.get("_mats")
	sky_n.set("hour", 14.5)
	sky_n.call("_update")
	ol_pass.call("_sync_clock")
	_check(not (fl_mats["glow_gold"] as StandardMaterial3D).emission_enabled, "Day (14:30): lantern glow_gold emission OFF")
	_check(not (fl_mats["glow_cyan"] as StandardMaterial3D).emission_enabled, "Day (14:30): glowbell glow_cyan emission OFF")
	_check(not (fl_mats["glow_orange"] as StandardMaterial3D).emission_enabled, "Day (14:30): glowtubes glow_orange emission OFF")
	_check(not (lf_mats["glow_house_circuit"] as StandardMaterial3D).emission_enabled, "Day (14:30): house circuit emission OFF")

	sky_n.set("hour", 23.0)
	sky_n.call("_update")
	ol_pass.call("_sync_clock")
	_check((fl_mats["glow_gold"] as StandardMaterial3D).emission_enabled and (fl_mats["glow_gold"] as StandardMaterial3D).emission_energy_multiplier > 1.5, "Night (23:00): lantern glow_gold emits warm gold")
	_check((fl_mats["glow_cyan"] as StandardMaterial3D).emission_enabled, "Night (23:00): glowbell glow_cyan emits blue-green")
	_check((fl_mats["glow_orange"] as StandardMaterial3D).emission_enabled, "Night (23:00): glowtubes glow_orange emits ember-orange")
	_check((lf_mats["glow_house_circuit"] as StandardMaterial3D).emission_enabled, "Night (23:00): house circuit emits bio-electric cyan")
	_check(not (fl_mats["cap_orange"] as StandardMaterial3D).emission_enabled, "Night (23:00): NEGATIVE check — scarlet ember / cap_orange stays strictly non-emissive!")
	_check(not (fl_mats["cap_violet"] as StandardMaterial3D).emission_enabled, "Night (23:00): NEGATIVE check — veilcap stays strictly non-emissive!")
	var env := sky_n.get("env") as Environment
	_check(env != null and is_zero_approx(env.volumetric_fog_emission_energy), "Night (23:00): volumetric_fog_emission_energy == 0.0 (zero night haze glow!)")

	# Verify sacred `goldbird` metadata on instantiated fauna node
	var found_sacred_meta := false
	var stack_f: Array[Node] = [ol_pass]
	while not stack_f.is_empty():
		var nf: Node = stack_f.pop_back()
		for chf: Node in nf.get_children():
			stack_f.push_back(chf)
		if nf.has_meta("species") and str(nf.get_meta("species")) == "goldbird":
			if bool(nf.get_meta("sacred_taboo", false)) and str(nf.get_meta("hostility_on_kill", "")) == "coyote_tribes_hostile":
				found_sacred_meta = true
	_check(found_sacred_meta, "Sacred goldbird carries sacred_taboo=true & hostility_on_kill='coyote_tribes_hostile'")

	# 5. Audit all 4 Outland Gate stations (`narrows`, `west-bench`, `tarn`, `threshold`)
	sky_n.set("hour", 14.5)
	sky_n.call("_update")
	for gsid: String in ["narrows", "west-bench", "tarn", "threshold"]:
		host.call("load_station", "outland-gate", gsid)
		await process_frame
		var gtag := "outland-gate/" + gsid
		var gst: Dictionary = ol_pass.get("last_stats")
		var gspc: Dictionary = gst.get("species_counts", {})
		var gfsp: Dictionary = gst.get("fauna_species", {})
		_check(int(gst.get("ground_upgraded", 0)) >= 2, gtag + ": CoreTerrain + FarTerrain upgraded")
		_check(int(gst.get("stages_present", 0)) == 5, gtag + ": all 5 growth stages populated")
		_check(int(gst.get("trade_goods_placed", 0)) >= 7, gtag + ": trade cargo + golden silk bale staged")

		if gsid == "narrows":
			_check(int(gst.get("buildings_placed", 0)) >= 14, gtag + ": Derbent Long Wall, Toll Gate, Water-Gate, Citadel & Seed-Law Fodder Pit staged")
			_check(int(gspc.get("veilcap", 0)) + int(gspc.get("podtower", 0)) == 0, gtag + ": Seed-Law quarantine blocks Outlands colonial trees")
		elif gsid == "west-bench":
			_check(int(gst.get("buildings_placed", 0)) >= 3, gtag + ": Mineral-Spring Bathhouse & Caravanserai staged")
		elif gsid == "tarn":
			var stragglers := int(gspc.get("rosette", 0)) + int(gspc.get("gallstack", 0)) + int(gspc.get("pebblemat", 0))
			_check(stragglers > 0 and int(gst.get("hexapod_count", 0)) >= 2, gtag + ": one-way northward-washed Outlands flora & hexapod stragglers present")
		elif gsid == "threshold":
			_check(int(gfsp.get("gate_silk_spider", 0)) >= 3, gtag + ": gate_silk_spider present on Spider Lake threshold")
			_check(int(gspc.get("gate_silk", 0)) > 0 and int(gst.get("hexapod_count", 0)) == 0, gtag + ": lush Silkhead gallery forest & 0 Outlands hexapods at Spider Lake")

	print("OUTLANDS & OUTLAND GATE TEST SUMMARY: %d passed, %d failed" % [passed, failed])
	host.queue_free()
	await process_frame
	await process_frame
	quit(0 if failed == 0 else 1)
