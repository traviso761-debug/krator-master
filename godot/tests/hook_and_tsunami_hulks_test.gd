extends SceneTree
## NEGATIVE-PAIRED HEADLESS VERIFICATION SUITE FOR HOOK MANGROVE SHIP GRAVEYARD &
## RARE FAR-INLAND TSUNAMI-COAST CASTAWAY HULKS (`godot/tests/hook_and_tsunami_hulks_test.gd`).
##
## Verifies:
##   1. Manifest integrity: `67` biomes strictly sorted `A -> Z` by display `"name"`, `350` stations
##      (`savage-hyperjungle` = `6` stations including `hook-ship-graveyard`).
##   2. `savage-hyperjungle/hook-ship-graveyard`: `7` procedural 1K-PBR Ancient steel ship hulks across
##      all `5` decay states (`0..4`) using `rusted_hulk_pbr.gdshader` splotchy rust patinas, `>= 40`
##      sculpted 3D intertidal stilt-root mangroves + `>= 40` hull-colonizing strangler-fig/bromeliad
##      overgrowth pieces, `5` growth stages (`seedling..veteran`), `75%` terrestrial / `25%` alien
##      fauna, moored Ring Sea salvage craft, `5` Hook salvage trade goods, `4` live `KHazard` volumes,
##      flush keel grounding (`0` floating bows/sterns), and `0.0` night volumetric fog emission.
##   3. Rare Far-Inland Tsunami-Coast Castaway Hulks (`farside/strand`, `crook/shore`, `drownlands/bar`,
##      `steaming-seamounts/coast`, `batteredisle/rampart`): strictly `1` solitary hulk per qualifying
##      station (`5` distinct decay states `0..4`), seated high & dry (`terrain_h >= 7.5 m`, `> water_h + 6 m`),
##      flush-grounded keel (`0` floating ends), `9`-boulder seaward plow-berm, and `[POI]` shortcut;
##      strictly `0` hulks on negative-paired sibling stations (`farside/cloud`, `crook/head`,
##      `drownlands/drowned`, `steaming-seamounts/caldera`, `batteredisle/plug`, `savage-hyperjungle/great-bai`).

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


func _collect_meta_nodes(node: Node, meta_key: String, out: Array) -> void:
	if node == null:
		return
	if node.has_meta(meta_key) and bool(node.get_meta(meta_key)):
		out.append(node)
	for ch: Node in node.get_children():
		_collect_meta_nodes(ch, meta_key, out)


func _uses_splotchy_rust_shader(node: Node) -> bool:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var m: Material = mi.material_override
		if m == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			m = mi.mesh.surface_get_material(0)
		if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
			if (m as ShaderMaterial).shader.resource_path.ends_with("rusted_hulk_pbr.gdshader"):
				return true
	for ch: Node in node.get_children():
		if _uses_splotchy_rust_shader(ch):
			return true
	return false


func _max_keel_clearance_above_terrain(hulk: Node3D, sampler: RefCounted) -> float:
	var hull_len := float(hulk.get_meta("dbw_hull_len", 28.0))
	var st_id := int(hulk.get_meta("dbw_wreck_state", 0))
	var max_clr := -1e9
	if st_id == 2:
		var sh := hulk.get_node_or_null("BrokenSternHalf") as Node3D
		var bh := hulk.get_node_or_null("BrokenBowHalf") as Node3D
		if sh != null:
			var xf_s := hulk.global_transform * sh.transform
			for u: float in [-0.42, -0.26, -0.10]:
				var wp := xf_s * Vector3(0.0, 0.22, u * hull_len)
				max_clr = maxf(max_clr, wp.y - float(sampler.call("terrain_h", wp.x, wp.z)))
		if bh != null:
			var xf_b := hulk.global_transform * bh.transform
			for u2: float in [0.08, 0.25, 0.42]:
				var wp2 := xf_b * Vector3(0.0, 0.22, u2 * hull_len)
				max_clr = maxf(max_clr, wp2.y - float(sampler.call("terrain_h", wp2.x, wp2.z)))
	else:
		var xf := hulk.global_transform
		for u3: float in [-0.42, -0.21, 0.0, 0.21, 0.42]:
			var wp3 := xf * Vector3(0.0, 0.22, u3 * hull_len)
			max_clr = maxf(max_clr, wp3.y - float(sampler.call("terrain_h", wp3.x, wp3.z)))
	return max_clr


func _run_suite() -> void:
	print("=== HOOK MANGROVE SHIP GRAVEYARD & TSUNAMI-COAST INLAND HULKS TEST ===")

	# 1. Manifest catalog & strict A->Z ordering (`72` biomes, `369` stations)
	var mf_txt := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf: Dictionary = JSON.parse_string(mf_txt)
	var biomes_arr: Array = mf.get("biomes", [])
	_check(biomes_arr.size() >= 72, "manifest has at least 72 biomes (later waves add more)", "got %d" % biomes_arr.size())
	var names_lc: Array[String] = []
	var total_st := 0
	var shj_ids: Array[String] = []
	for b_v: Variant in biomes_arr:
		var bd := b_v as Dictionary
		var bid := str(bd["id"])
		names_lc.append(str(bd.get("name", bid)).to_lower())
		var sts: Array = bd.get("stations", [])
		total_st += sts.size()
		if bid == "savage-hyperjungle":
			for s_v: Variant in sts:
				shj_ids.append(str((s_v as Dictionary).get("id", "")))
	var sorted_names := names_lc.duplicate()
	sorted_names.sort()
	_check(names_lc == sorted_names, "manifest biomes strictly sorted A->Z by display name")
	_check(total_st >= 369, "manifest has at least 369 total stations", "got %d" % total_st)
	_check(shj_ids.size() == 6 and shj_ids.has("hook-ship-graveyard"), "savage-hyperjungle has 6 stations including hook-ship-graveyard", str(shj_ids))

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

	var rs_pass := host.get("rs_region_pass") as Node3D
	_check(rs_pass != null, "host.rs_region_pass wired")

	# 3. Audit `savage-hyperjungle/hook-ship-graveyard`
	host.call("load_station", "savage-hyperjungle", "hook-ship-graveyard")
	await process_frame
	var st: Dictionary = rs_pass.get("last_stats")
	var sampler: RefCounted = host.get("sampler")

	_check(int(st.get("hook_wrecks_built", 0)) == 7, "hook-ship-graveyard: 7 grounded Ancient ship hulks built", "got %d" % int(st.get("hook_wrecks_built", 0)))
	_check(int(st.get("hook_wreck_states", 0)) == 5, "hook-ship-graveyard: all 5 intactness/decay states (0..4) represented", "got %d" % int(st.get("hook_wreck_states", 0)))
	_check(int(st.get("hook_mangroves_placed", 0)) >= 40, "hook-ship-graveyard: >= 40 intertidal 3D stilt-root mangroves placed", "got %d" % int(st.get("hook_mangroves_placed", 0)))
	_check(int(st.get("hook_overgrowth_pieces", 0)) >= 40, "hook-ship-graveyard: >= 40 hull-colonizing strangler/bromeliad/hold-mangrove pieces", "got %d" % int(st.get("hook_overgrowth_pieces", 0)))
	_check(int(st.get("hook_trade_goods", 0)) >= 5, "hook-ship-graveyard: >= 5 Hook salvage trade goods placed", "got %d" % int(st.get("hook_trade_goods", 0)))
	_check(int(st.get("hook_hazards_added", 0)) >= 4, "hook-ship-graveyard: >= 4 live KHazard volumes registered", "got %d" % int(st.get("hook_hazards_added", 0)))
	_check(int(st.get("boats_moored", 0)) >= 1, "hook-ship-graveyard: moored Ring Sea salvage watercraft afloat", "got %d" % int(st.get("boats_moored", 0)))
	_check(int(st.get("far_hypertrees", 0)) > 0, "hook-ship-graveyard: background 380-480 m hypertree emergents populated")
	_check(absf(float(st.get("terrestrial_species_ratio", 0.0)) - 0.75) < 0.01 and int(st.get("fauna_total", 0)) >= 18, "hook-ship-graveyard: strict 75% terrestrial / 25% alien fauna ratio", "ratio=%.2f n=%d" % [float(st.get("terrestrial_species_ratio", 0.0)), int(st.get("fauna_total", 0))])

	var stages_d: Dictionary = st.get("stages", {})
	var all_5_stages := true
	for stg_k: String in ["seedling", "sapling", "juvenile", "mature", "veteran"]:
		if int(stages_d.get(stg_k, 0)) <= 0:
			all_5_stages = false
	_check(all_5_stages, "hook-ship-graveyard: all 5 botanical growth stages populated", str(stages_d))

	var hook_wrecks: Array = []
	_collect_meta_nodes(host, "dbw_wreck", hook_wrecks)
	_check(hook_wrecks.size() == 7, "hook-ship-graveyard scene tree has exactly 7 dbw_wreck nodes", "got %d" % hook_wrecks.size())
	for hw_v: Variant in hook_wrecks:
		var hw := hw_v as Node3D
		var clr := _max_keel_clearance_above_terrain(hw, sampler)
		_check(_uses_splotchy_rust_shader(hw), hw.name + ": uses world-space splotchy rusted_hulk_pbr.gdshader")
		_check(clr <= 0.05, hw.name + ": flush-grounded along keel (0 floating bow/stern)", "max_clr=%.3f m" % clr)

	var hz_world: Variant = host.get("hazard_world")
	if hz_world != null and hz_world.get("hazards") != null:
		var hits_hz: Array = hz_world.get("hazards").call("at", Vector3(6.0, 1.2, -14.0))
		_check(not hits_hz.is_empty(), "hook-ship-graveyard: KHazardSet active at central freighter breach")

	# Verify day/night atmosphere zero-fog-glow contract on Hook ship graveyard
	var sky_n: Node3D = host.get("sky")
	for hr_test: float in [14.5, 1.5]:
		sky_n.set("hour", hr_test)
		sky_n.call("_update")
		rs_pass.call("_sync_atmosphere_from_host")
		var env := sky_n.get("env") as Environment
		_check(env.volumetric_fog_emission_energy == 0.0, "hook-ship-graveyard hour %.1f: volumetric_fog_emission_energy == 0.0" % hr_test)
		if hr_test < 4.0:
			_check(not env.volumetric_fog_enabled, "hook-ship-graveyard night: volumetric_fog_enabled == false (0 night haze glow)")

	# 4. Audit Rare Far-Inland Tsunami-Coast Castaway Hulks (Positive Stations)
	var tsunami_positive := [
		["farside", "strand", 4],
		["crook", "shore", 3],
		["drownlands", "bar", 2],
		["steaming-seamounts", "coast", 1],
		["batteredisle", "rampart", 0],
	]
	var castaway_states: Dictionary = {}
	for rec: Array in tsunami_positive:
		var bid := str(rec[0])
		var sid := str(rec[1])
		var exp_state := int(rec[2])
		var tag := bid + "/" + sid
		host.call("load_station", bid, sid)
		await process_frame
		var samp_t: RefCounted = host.get("sampler")
		var wrecks_t: Array = []
		_collect_meta_nodes(host, "tsunami_inland_hulk", wrecks_t)
		_check(wrecks_t.size() == 1, tag + ": spawns strictly 1 rare far-inland tsunami hulk", "got %d" % wrecks_t.size())
		if wrecks_t.size() == 1:
			var thulk := wrecks_t[0] as Node3D
			var st_got := int(thulk.get_meta("dbw_wreck_state", -1))
			castaway_states[st_got] = true
			_check(st_got == exp_state, tag + ": expected decay state %d" % exp_state, "got %d" % st_got)
			_check(_uses_splotchy_rust_shader(thulk), tag + ": uses world-space splotchy rusted_hulk_pbr.gdshader")
			var gp := thulk.global_position
			var gh_c := float(samp_t.call("terrain_h", gp.x, gp.z))
			var wh_c := float(samp_t.call("water_h", gp.x, gp.z))
			_check(gh_c >= 7.5 and gh_c > wh_c + 6.0, tag + ": stranded high and dry far above sea level", "terrain_h=%.2f water_h=%.2f" % [gh_c, wh_c])
			var clr_t := _max_keel_clearance_above_terrain(thulk, samp_t)
			_check(clr_t <= 0.05, tag + ": flush-grounded along all keel stations (0 floating ends)", "max_clr=%.3f m" % clr_t)
			var boulders := 0
			var pnode := thulk.get_parent()
			if pnode != null:
				for ch_b: Node in pnode.get_children():
					if ch_b.name.begins_with("TsunamiPlowBoulder_"):
						boulders += 1
			_check(boulders >= 8, tag + ": >= 8 imbricated seaward tsunami plow-berm boulders", "got %d" % boulders)
		var pois: Array = host.get("_station_pois")
		var has_poi := false
		for pv: Variant in pois:
			if pv is Dictionary and str((pv as Dictionary).get("label", "")).to_lower().contains("ship"):
				has_poi = true
				break
		_check(has_poi, tag + ": exposes [POI] camera shortcut to inland ship hulk")

	_check(castaway_states.size() == 5, "all 5 decay states (0..4) represented across the 5 Tsunami Coast biomes", str(castaway_states.keys()))

	# 5. Negative-Paired Sibling & Non-Graveyard Stations (`0` wrecks!)
	var negative_stations := [
		["savage-hyperjungle", "great-bai"],
		["farside", "cloud"],
		["farside", "front"],
		["crook", "head"],
		["drownlands", "drowned"],
		["steaming-seamounts", "caldera"],
		["batteredisle", "plug"],
	]
	for nrec: Array in negative_stations:
		var nbid := str(nrec[0])
		var nsid := str(nrec[1])
		host.call("load_station", nbid, nsid)
		await process_frame
		var nwrecks: Array = []
		_collect_meta_nodes(host, "dbw_wreck", nwrecks)
		_check(nwrecks.is_empty(), "%s/%s (negative pair): strictly 0 ship hulks" % [nbid, nsid], "got %d" % nwrecks.size())

	print("HOOK & TSUNAMI HULKS SUMMARY: %d passed, %d failed" % [passed, failed])
	host.queue_free()
	await process_frame
	quit(0 if failed == 0 else 1)
