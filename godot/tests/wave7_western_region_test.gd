extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 7 — The Interconnected Western
## Geocultural Region (`wouterwall` [4], `farside` [4], `crook` [3], `veiledmountains` [5] = 16 stations)
## (`godot/tests/wave7_western_region_test.gd`).

const WrRegionLook := preload("res://western_region/wr_region_look.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")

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


func _audit_tree_invariants(root: Node) -> Dictionary:
	var untextured_white := 0
	var emissive_mats := 0
	var active_lights := 0
	var label3ds := 0
	var shiny_fauna_or_flora := 0
	var clearcoat_mats := 0
	var species_seen: Dictionary = {}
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

		var is_eye := bool(cur.get_meta("is_fauna_eye", false))
		var is_flora_or_fauna := (cur.name.begins_with("WrFlora_") or cur.name.begins_with("WrFauna_") or (cur.get_parent() != null and cur.get_parent().name.begins_with("WrFauna_")))
		if cur is MultiMeshInstance3D and cur.has_meta("species"):
			var mmi_sp := cur as MultiMeshInstance3D
			if mmi_sp.multimesh != null and mmi_sp.multimesh.instance_count > 0:
				species_seen[str(cur.get_meta("species"))] = true

		if (cur is MeshInstance3D or cur is MultiMeshInstance3D) and not is_eye:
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
					if sm.clearcoat_enabled:
						clearcoat_mats += 1
					if is_flora_or_fauna and sm.roughness < 0.75:
						shiny_fauna_or_flora += 1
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
		"shiny_organic": shiny_fauna_or_flora,
		"clearcoat": clearcoat_mats,
		"species_seen": species_seen,
	}


func _set_hour_and_sync(tb: Node3D, wr_pass: Node3D, hr: float) -> void:
	var sky_n: Variant = tb.get("sky")
	if sky_n != null:
		sky_n.set("hour", hr)
		if sky_n.has_method("_update"):
			sky_n.call("_update")
	if wr_pass != null and wr_pass.has_method("_sync_clock"):
		wr_pass.call("_sync_clock")


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	# 1. Manifest & A->Z Sort Verification (`61` biomes, `320` stations)
	var manifest: Dictionary = tb.get("manifest")
	var biomes_arr: Array = manifest.get("biomes", [])
	var sorted_ok := true
	for bi: int in range(biomes_arr.size() - 1):
		var na := str((biomes_arr[bi] as Dictionary).get("name", "")).to_lower()
		var nb := str((biomes_arr[bi + 1] as Dictionary).get("name", "")).to_lower()
		if na >= nb:
			sorted_ok = false
	_check(int(manifest.get("biome_count", 0)) >= 61 and int(manifest.get("station_count", 0)) >= 320 and sorted_ok,
		"Manifest indexes all 61 biomes / 320 stations in strict A->Z order",
		"biomes=%d stations=%d" % [int(manifest.get("biome_count", 0)), int(manifest.get("station_count", 0))])

	var wr_pass: Node3D = tb.get("wr_region_pass")
	_check(wr_pass != null, "WesternRegionLookPass attached to BiomeTestbed")
	if wr_pass == null:
		quit(1)
		return

	var shared_across_biomes: Dictionary = {} # sp -> count of biomes where spawned
	var landkelp_biomes: Array[String] = []

	var plan: Array = [
		["wouterwall", ["tablelands", "slumps", "sturzstrom", "edge"]],
		["farside", ["farport", "front", "strand", "cloud"]],
		["crook", ["shore", "wash", "head"]],
		["veiledmountains", ["hall", "gorge", "kanopi", "veilpass", "southvale"]],
	]

	for b_entry: Array in plan:
		var bid := str(b_entry[0])
		var sids: Array = b_entry[1]
		var biome_species_union: Dictionary = {}

		for sid_v: Variant in sids:
			var sid := str(sid_v)
			_set_hour_and_sync(tb, wr_pass, 14.4)
			var ok_load := bool(tb.call("load_station", bid, sid))
			_set_hour_and_sync(tb, wr_pass, 14.4)
			await process_frame

			wr_pass = tb.get("wr_region_pass")
			var st: Dictionary = wr_pass.get("last_stats")
			var tag := "%s/%s" % [bid, sid]

			_check(ok_load and int(st.get("ground_upgraded", 0)) >= 2,
				"%s loads & binds Western stratigraphy shader to Terrain+FarTerrain" % tag)

			var stages: Array = st.get("stage_totals", [])
			var all_5 := stages.size() == 5 and int(stages[0]) > 0 and int(stages[1]) > 0 and int(stages[2]) > 0 and int(stages[3]) > 0 and int(stages[4]) > 0
			_check(int(st.get("total_flora", 0)) >= 250 and all_5 and int(st.get("shared_species_present", 0)) >= 2,
				"%s populates all 5 flora growth stages + shared regional clades" % tag,
				"flora=%d sp=%d shared=%d" % [int(st.get("total_flora", 0)), int(st.get("species_present", 0)), int(st.get("shared_species_present", 0))])

			_check(int(st.get("buildings_placed", 0)) >= 3 and int(st.get("trade_cargo_placed", 0)) == 5 and int(st.get("hazards_added", 0)) >= 2,
				"%s seats hydrated cultural buildings, 5 trade goods & KHazardWorld hazards" % tag,
				"bldgs=%d trade=%d hazards=%d" % [int(st.get("buildings_placed", 0)), int(st.get("trade_cargo_placed", 0)), int(st.get("hazards_added", 0))])

			# Fauna & Hexapod ratio verification
			if bid == "crook":
				_check(int(st.get("fauna_total", 0)) >= 12 and int(st.get("hexapod_count", 0)) >= 4,
					"%s populates mixed 6-limbed Crook hexapods + terrestrial/littoral fauna" % tag,
					"fauna=%d hex=%d" % [int(st.get("fauna_total", 0)), int(st.get("hexapod_count", 0))])
			else:
				_check(int(st.get("fauna_total", 0)) >= 12 and int(st.get("hexapod_count", 0)) == 0,
					"%s populates 100%% non-hexapod fauna (`hexapod_count == 0`)" % tag,
					"fauna=%d hex=%d" % [int(st.get("fauna_total", 0)), int(st.get("hexapod_count", 0))])

			# Midday Material, Matte-Hide & Zero-Glow Audit (14.4h)
			var inv_day := _audit_tree_invariants(wr_pass)
			var sp_seen: Dictionary = inv_day["species_seen"]
			for sk: Variant in sp_seen.keys():
				biome_species_union[str(sk)] = true

			_check(
				int(inv_day["untextured_white"]) == 0
				and int(inv_day["emissive"]) == 0
				and int(inv_day["active_lights"]) == 0
				and int(inv_day["label3ds"]) == 0
				and int(inv_day["shiny_organic"]) == 0
				and int(inv_day["clearcoat"]) == 0,
				"%s midday (14.4h): 0 emissive, 0 OmniLights, 0 shiny organic, 0 untextured white, 0 Label3Ds" % tag
			)

			# Night Zero-Fog-Glow & Negative-Paired Nocturnal `veilcomb` Spore-Glimmer Audit (01.5h)
			_set_hour_and_sync(tb, wr_pass, 1.5)
			await process_frame
			var inv_night := _audit_tree_invariants(wr_pass)
			var sky_n: Variant = tb.get("sky")
			var env: Environment = sky_n.get("env") as Environment if sky_n != null else null
			var zero_fog_glow := (env != null and env.volumetric_fog_emission_energy == 0.0 and not env.volumetric_fog_enabled)

			if bid == "veiledmountains":
				_check(int(inv_night["emissive"]) == 1 and int(inv_night["active_lights"]) >= 4 and zero_fog_glow,
					"%s night (01.5h): negative-paired celadon `veilcomb` glimmer & OmniLights active with 0 sky fog glow" % tag,
					"emissive=%d lights=%d" % [int(inv_night["emissive"]), int(inv_night["active_lights"])])
			else:
				_check(int(inv_night["emissive"]) == 0 and int(inv_night["active_lights"]) == 0 and zero_fog_glow,
					"%s night (01.5h): strictly 0 bioluminescence & 0 sky fog glow" % tag)

			_set_hour_and_sync(tb, wr_pass, 14.4)

			# Station-Specific Geological, Ecological & Interactive Contracts
			if tag == "wouterwall/tablelands":
				_check(float(st.get("aspect_larch_ratio", 0.0)) >= 0.75 and int(st.get("hero_landforms", 0)) >= 20,
					"wouterwall/tablelands shaded-aspect `furlarch` split (>=75%) + yaodongs, earth pillars & dust towers",
					"aspect_ratio=%.2f" % float(st.get("aspect_larch_ratio", 0.0)))
				wr_pass.call("set_season", "winter")
				var st_win: Dictionary = wr_pass.get("last_stats")
				var win_ok := int(st_win.get("season_mode", -1)) == 1
				wr_pass.call("set_season", "autumn")
				var st_aut: Dictionary = wr_pass.get("last_stats")
				_check(win_ok and int(st_aut.get("season_mode", -1)) == 0,
					"wouterwall/tablelands 4-season `set_season` switches winter snow/rime <-> autumn gold")

			elif tag == "wouterwall/edge":
				_check(int(st.get("waterfalls_built", 0)) == 1 and float(st.get("max_water_y", 9999.0)) <= 3610.0,
					"wouterwall/edge mid-wall loess/megabreccia contact spring waterfall & 0 water above +3,610 m",
					"max_water_y=%.1f" % float(st.get("max_water_y", 0.0)))

			elif bid == "farside":
				_check(float(st.get("gale_align_ratio", 0.0)) >= 0.85,
					"%s onshore +SE gale blade alignment >= 85%%" % tag,
					"gale_ratio=%.2f" % float(st.get("gale_align_ratio", 0.0)))
				if sid == "farport":
					_check(int(st.get("warning_stelae", 0)) == 5 and sp_seen.has("landkelp"),
						"farside/farport 5 +100 m tsunami run-up warning stelae & terrestrial landkelp forest")
				elif sid == "front":
					_check(sp_seen.has("landkelp") and sp_seen.has("kauri_snag") and sp_seen.has("column_kauri"),
						"farside/front 3-zone invasion front (west landkelp | central kauri_snag dead-belt | east column_kauri)")
				elif sid == "strand":
					_check(int(st.get("spraycoral_heads", 0)) >= 20 and sp_seen.has("spraycoral_bush"),
						"farside/strand >= 20 emergent terrestrial spraycoral reef heads on dry low-tide sand")
				elif sid == "cloud":
					_check(not sp_seen.has("landkelp") and sp_seen.has("fogsponge"),
						"farside/cloud negative check: 0 invasive landkelp on Yith +1,695 m fog-sponge ridge")

			elif tag == "crook/shore":
				_check(
					int(st.get("trimline_tree_violations", 99)) == 0
					and int(st.get("trimline_sponge_violations", 99)) == 0
					and float(st.get("min_building_y", 0.0)) >= 65.0,
					"crook/shore strict +65.0 m megatsunami trimline: 0 trees/buildings below +65 m & 0 sponges above +65 m",
					"min_bldg_y=%.1f" % float(st.get("min_building_y", 0.0))
				)
				var rod_y0 := float(st.get("float_rod_y", 0.0))
				wr_pass.call("set_tsunami_drawdown", 12.0)
				var st_dd: Dictionary = wr_pass.get("last_stats")
				var rod_y12 := float(st_dd.get("float_rod_y", 0.0))
				var sea_off := float(st_dd.get("sea_level_offset_m", 0.0))
				wr_pass.call("set_tsunami_drawdown", 0.0)
				_check(is_equal_approx(sea_off, -12.0) and rod_y12 < rod_y0 - 1.5,
					"crook/shore interactive `set_tsunami_drawdown(12.0)` drops ocean -12 m & HueruKuranDrawdownFloatRod",
					"rod %.2f -> %.2f" % [rod_y0, rod_y12])

			elif tag == "crook/wash":
				var pys: Array = st.get("rimstone_pool_ys", [])
				var mono_ok := pys.size() == 16
				for pi_chk: int in range(pys.size() - 1):
					if float(pys[pi_chk]) <= float(pys[pi_chk + 1]) + 0.25:
						mono_ok = false
				_check(mono_ok,
					"crook/wash 16 rimstonemoss travertine pools descend strictly monotonically down shaded skarn bench",
					"y0=%.1f -> y15=%.1f" % [float(pys[0]) if not pys.is_empty() else 0.0, float(pys[pys.size() - 1]) if not pys.is_empty() else 0.0])

			elif tag == "crook/head":
				# Sample `seedchimney` live_xforms before and after `wr_pass._process(0.45)` across Great Hush `x = +95 m`!
				var sc_mmis: Array = wr_pass.find_children("WrFlora_seedchimney_*", "MultiMeshInstance3D", true, false)
				var before_y: Array[Vector3] = []
				for m_n: Node in sc_mmis:
					var l_arr: Array = (m_n as MultiMeshInstance3D).get_meta("live_xforms", [])
					for ii: int in range(l_arr.size()):
						before_y.append((l_arr[ii] as Transform3D).basis.y)
				wr_pass.call("_process", 0.45)
				var swayed_west := 0
				var swayed_east := 0
				var idx_b := 0
				for m_n2: Node in sc_mmis:
					var l_arr2: Array = (m_n2 as MultiMeshInstance3D).get_meta("live_xforms", [])
					for ii2: int in range(l_arr2.size()):
						var xf_a := l_arr2[ii2] as Transform3D
						if xf_a.basis.y.distance_to(before_y[idx_b]) > 1e-4:
							if xf_a.origin.x < WrSharedFlora.HUSH_LINE_X:
								swayed_west += 1
							else:
								swayed_east += 1
						idx_b += 1
				var st_after: Dictionary = wr_pass.get("last_stats")
				_check(
					int(st.get("hearthring_wells", 0)) >= 40
					and swayed_west > 0 and swayed_east > 0
					and WrRegionLook.acoustic_hum_at("crook", "head", 40.0) > 0.8
					and is_zero_approx(WrRegionLook.acoustic_hum_at("crook", "head", 110.0))
					and int(st_after.get("chordmoth_east_violations", 99)) == 0,
					"crook/head >=40 hearthring snow-melt wells + Great Hush (x=+95 m) silences hum & turns back chordmoth while wind sways seedchimney on both sides",
					"wells=%d sway_w=%d sway_e=%d" % [int(st.get("hearthring_wells", 0)), swayed_west, swayed_east]
				)

			elif tag == "veiledmountains/hall":
				wr_pass.call("set_veil_mode", "sunbreak")
				var fd_sun := env.fog_density if env != null else 0.0
				wr_pass.call("set_veil_mode", "veil")
				_check(int(st.get("nurse_logs", 0)) >= 5 and not sp_seen.has("stonepine_krumm") and fd_sun >= 0.00024,
					"veiledmountains/hall >= 5 nurse-log colonnades, 0 subalpine krummholz & omnipresent mist even in sunbreak",
					"nurse_logs=%d fog_sunbreak=%.5f" % [int(st.get("nurse_logs", 0)), fd_sun])

			elif tag == "veiledmountains/gorge":
				_check(int(st.get("waterfalls_built", 0)) == 2 and int(st.get("chasm_spans", 0)) == 3,
					"veiledmountains/gorge 2-tier Sol-Cleft jade waterfalls & 3 chasm spans (2 wedged logs + cedar bridge)")

			elif tag == "veiledmountains/kanopi":
				_check(int(st.get("oculus_built", 0)) == 1 and is_equal_approx(float(st.get("oculus_diameter_m", 0.0)), 95.0) and int(st.get("waterfalls_built", 0)) == 1,
					"veiledmountains/kanopi colossal 95.0 m tilted Ancient Weeping Oculus & 65 m tarn waterfall")

			elif tag == "veiledmountains/veilpass":
				_check(int(st.get("hero_landforms", 0)) >= 4 and sp_seen.has("slidealder") and sp_seen.has("stonepine_krumm"),
					"veiledmountains/veilpass >= 4 slope-anchored megabreccia crag spires, slidealder avalanche chutes & White Col krummholz")

			elif tag == "veiledmountains/southvale":
				_check(int(st.get("hero_landforms", 0)) >= 20 and sp_seen.has("pillowmoss") and sp_seen.has("cloudoak"),
					"veiledmountains/southvale >= 20 pillowmoss boulder domes & serpentine cloudoak labyrinth")

		for sp_u: Variant in biome_species_union.keys():
			var sp_s := str(sp_u)
			if WrSharedFlora.SHARED_REGIONAL_SPECIES.has(sp_s):
				shared_across_biomes[sp_s] = int(shared_across_biomes.get(sp_s, 0)) + 1
			if sp_s == "landkelp":
				landkelp_biomes.append(bid)

	var multi_biome_shared := 0
	for sp_sh: Variant in shared_across_biomes.keys():
		if int(shared_across_biomes[sp_sh]) >= 2:
			multi_biome_shared += 1

	_check(multi_biome_shared >= 10,
		"Interconnected Western Geocultural Region shares >= 10 botanical species across >= 2 biomes",
		"multi_biome_shared=%d" % multi_biome_shared)
	_check(landkelp_biomes.size() == 1 and landkelp_biomes[0] == "farside",
		"Negative cross-biome isolation: invasive `landkelp` confined strictly to `farside` (0 leakage into wouterwall, crook, or veiledmountains)")

	print("\n============================================================")
	print("WAVE 7 WESTERN REGION SUMMARY: %d passed, %d failed" % [passed, failed])
	print("============================================================")
	tb.free()
	quit(0 if failed == 0 else 1)
