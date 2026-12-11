extends SceneTree
## Negative-Paired Headless Verification Suite for Wave 8 — The Coherent NW Ultramafic-
## Serpentinite-Surtseyan-Foredeep Biogeological Region (`arch` [6], `steaming-seamounts` [3],
## `drownlands` [4], `arcflow` [5] = 18 stations; `65` biomes / `338` stations total)
## (`godot/tests/wave8_nw_arch_region_test.gd`).

const NaRegionLook := preload("res://nw_arch_region/na_region_look.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")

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


func _audit_tree_invariants(root_n: Node) -> Dictionary:
	var untextured_white := 0
	var biological_emissive := 0
	var active_lights := 0
	var non_flame_lights := 0
	var fog_glow_lights := 0
	var label3ds := 0
	var shiny_organic := 0
	var clearcoat_mats := 0
	var bad_hexapod_legs := 0
	var seen_mats: Dictionary = {}
	var stack: Array[Node] = [root_n]

	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			label3ds += 1
		elif cur is OmniLight3D:
			var ol := cur as OmniLight3D
			if ol.visible and ol.light_energy > 0.01:
				active_lights += 1
				if not bool(ol.get_meta("is_abiotic_flame", false)):
					non_flame_lights += 1
				if ol.light_volumetric_fog_energy > 0.001:
					fog_glow_lights += 1

		if bool(cur.get_meta("is_hexapod", false)):
			var leg_n := 0
			for ch_h: Node in cur.get_children():
				if bool(ch_h.get_meta("is_hexapod_leg", false)):
					leg_n += 1
			if leg_n != 6:
				bad_hexapod_legs += 1

		var is_eye := bool(cur.get_meta("is_fauna_eye", false))
		var is_flame := bool(cur.get_meta("is_abiotic_flame", false))
		var is_flora_or_fauna := (
			cur.name.begins_with("MM_")
			or cur.name.begins_with("NaFauna_")
			or (cur.get_parent() != null and cur.get_parent().name.begins_with("NaFauna_"))
		)

		if (cur is MeshInstance3D or cur is MultiMeshInstance3D) and (not is_eye) and (not is_flame):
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
					if sm.emission_enabled and sm.emission_energy_multiplier > 0.001 and not bool(sm.get_meta("is_abiotic_flame", false)):
						biological_emissive += 1
					if sm.clearcoat_enabled:
						clearcoat_mats += 1
					if is_flora_or_fauna and sm.roughness < 0.75:
						shiny_organic += 1
					if sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo and sm.albedo_texture == null:
						if sm.albedo_color.r > 0.92 and sm.albedo_color.g > 0.92 and sm.albedo_color.b > 0.92:
							untextured_white += 1
		for ch: Node in cur.get_children():
			stack.push_back(ch)

	return {
		"untextured_white": untextured_white,
		"biological_emissive": biological_emissive,
		"active_lights": active_lights,
		"non_flame_lights": non_flame_lights,
		"fog_glow_lights": fog_glow_lights,
		"label3ds": label3ds,
		"shiny_organic": shiny_organic,
		"clearcoat": clearcoat_mats,
		"bad_hexapod_legs": bad_hexapod_legs,
	}


func _set_hour_and_sync(tb: Node3D, na_pass: Node3D, hr: float) -> void:
	var sky_n: Variant = tb.get("sky")
	if sky_n != null:
		sky_n.set("hour", hr)
		if sky_n.has_method("_update"):
			sky_n.call("_update")
	if na_pass != null and na_pass.has_method("_sync_clock"):
		na_pass.call("_sync_clock")


func _run_suite() -> void:
	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	# 1. Manifest & Strict A->Z Sort (`65` biomes, `338` stations)
	var manifest: Dictionary = tb.get("manifest")
	var biomes_arr: Array = manifest.get("biomes", [])
	var sorted_ok := true
	var seen_ids: Dictionary = {}
	for bi: int in range(biomes_arr.size()):
		var bd := biomes_arr[bi] as Dictionary
		seen_ids[str(bd.get("id", ""))] = (bd.get("stations", []) as Array).size()
		if bi + 1 < biomes_arr.size():
			var na := str(bd.get("name", "")).to_lower()
			var nb := str((biomes_arr[bi + 1] as Dictionary).get("name", "")).to_lower()
			if na >= nb:
				sorted_ok = false
	_check(
		int(manifest.get("biome_count", 0)) >= 65
		and int(manifest.get("station_count", 0)) >= 338
		and sorted_ok
		and int(seen_ids.get("arch", 0)) == 6
		and int(seen_ids.get("steaming-seamounts", 0)) == 3
		and int(seen_ids.get("drownlands", 0)) == 4
		and int(seen_ids.get("arcflow", 0)) == 5,
		"Manifest indexes 65 biomes / 338 stations A->Z incl. Arch(6), Steaming Seamounts(3), Drownlands(4), Arcflow(5)",
		"biomes=%d stations=%d" % [int(manifest.get("biome_count", 0)), int(manifest.get("station_count", 0))]
	)

	var na_pass: Node3D = tb.get("na_region_pass")
	_check(na_pass != null, "NwArchRegionLookPass attached to BiomeTestbed")
	if na_pass == null:
		quit(1)
		return

	var plan: Array = [
		["arch", ["confluence", "dome", "barrens", "sound", "cove", "lakes"]],
		["steaming-seamounts", ["coast", "caldera", "laze-shoal"]],
		["drownlands", ["shoal", "bar", "drowned", "skerry"]],
		["arcflow", ["klint", "koski", "seep", "neva", "auger"]],
	]

	var flame_stations: Array[String] = ["arch/confluence", "arch/dome", "arch/cove", "arch/lakes", "arcflow/seep"]
	var shared_biome_presence: Dictionary = {}
	var shoalkelp_above_sea := 0

	for b_entry: Array in plan:
		var bid := str(b_entry[0])
		var sids: Array = b_entry[1]
		var biome_sp_union: Dictionary = {}

		for sid_v: Variant in sids:
			var sid := str(sid_v)
			var tag := "%s/%s" % [bid, sid]
			var ok_load := bool(tb.call("load_station", bid, sid))
			_set_hour_and_sync(tb, na_pass, 14.5)
			await process_frame

			na_pass = tb.get("na_region_pass")
			var st: Dictionary = na_pass.get("last_stats")

			_check(ok_load and int(st.get("ground_upgraded", 0)) >= 2,
				"%s binds unified NW regional stratigraphy shader to Terrain + FarTerrain" % tag)

			var hist: Array = st.get("stage_histogram", [])
			var all_5 := hist.size() == 5 and int(hist[0]) > 0 and int(hist[1]) > 0 and int(hist[2]) > 0 and int(hist[3]) > 0 and int(hist[4]) > 0
			_check(all_5 and int(st.get("total_flora", 0)) >= 1400,
				"%s spawns >=1,400 1K-PBR flora across all 5 growth stages" % tag,
				"total=%d sp=%d" % [int(st.get("total_flora", 0)), int(st.get("species_present", 0))])

			_check(int(st.get("trade_goods_placed", 0)) >= 5 and int(st.get("hazards_added", 0)) >= 2,
				"%s wires >=5 regional trade goods, KScript stele & >=2 KHazards" % tag)

			var sp_counts: Dictionary = st.get("species_counts", {})
			for sp_k: Variant in sp_counts.keys():
				biome_sp_union[str(sp_k)] = true

			# Verify `shoalkelp` is 100% submarine (`y <= -0.30 m`) using `rest_xforms` (`RendererDummy` returns identity on `get_instance_transform`)
			var na_root := na_pass.get("_na_root") as Node3D
			if na_root != null:
				for k_ch: Node in na_root.find_children("MM_shoalkelp_*", "MultiMeshInstance3D", true, false):
					var kmmi := k_ch as MultiMeshInstance3D
					if kmmi != null and kmmi.has_meta("rest_xforms"):
						var kxfs: Array = kmmi.get_meta("rest_xforms")
						for kxf_v: Variant in kxfs:
							if (kxf_v as Transform3D).origin.y > -0.30:
								shoalkelp_above_sea += 1

			# Day AND Night zero-bioluminescence + abiotic flame negative-paired audit!
			var aud_day := _audit_tree_invariants(na_root)
			_set_hour_and_sync(tb, na_pass, 1.0)
			var aud_night := _audit_tree_invariants(na_root)
			_set_hour_and_sync(tb, na_pass, 14.5)

			var expect_flames := flame_stations.has(tag)
			var flame_ok := (int(aud_night["active_lights"]) >= 2) if expect_flames else (int(aud_night["active_lights"]) == 0)
			_check(
				int(aud_day["biological_emissive"]) == 0
				and int(aud_night["biological_emissive"]) == 0
				and int(aud_night["non_flame_lights"]) == 0
				and int(aud_night["fog_glow_lights"]) == 0
				and flame_ok,
				"%s enforces 0 ecological bioluminescence day & night + exact abiotic H2/CH4 flame pairing" % tag,
				"lights=%d expect=%s" % [int(aud_night["active_lights"]), str(expect_flames)]
			)

			_check(
				int(aud_day["untextured_white"]) == 0
				and int(aud_day["label3ds"]) == 0
				and int(aud_day["shiny_organic"]) == 0
				and int(aud_day["clearcoat"]) == 0
				and int(aud_day["bad_hexapod_legs"]) == 0,
				"%s passes 1K-PBR zero-white, zero-Label3D, matte-hide & 6-legged hexapod audit" % tag
			)

			# Per-biome fauna ratio checks
			if bid in ["arch", "steaming-seamounts"]:
				_check(float(st.get("hexapod_ratio", 0.0)) >= 0.65,
					"%s enforces >=65%% native 6-limbed hexapod fauna" % tag,
					"ratio=%.2f" % float(st.get("hexapod_ratio", 0.0)))
			elif bid == "drownlands":
				var hr_d := float(st.get("hexapod_ratio", 0.0))
				_check(hr_d >= 0.25 and hr_d <= 0.45,
					"%s enforces mixed ~33%% native hexapod / ~67%% marine-avian fauna" % tag,
					"ratio=%.2f" % hr_d)
			elif bid == "arcflow":
				var nr_a := float(st.get("native_clade_ratio", 0.0))
				_check(nr_a >= 0.25 and nr_a <= 0.45,
					"%s enforces mixed ~33%% Carnelian native / ~67%% Earth foredeep fauna" % tag,
					"ratio=%.2f" % nr_a)

			# Carnelian *Erythrophyll* clade strictly barred outside `arcflow`!
			if bid != "arcflow":
				var leaked_carn := 0
				for csp: String in NaSharedFlora.ARCFLOW_CARNELIAN_SPECIES:
					leaked_carn += int(sp_counts.get(csp, 0))
				_check(leaked_carn == 0, "%s bars Arcflow Carnelian Erythrophyll species" % tag)

			# Station-specific biogeological & interactive A/B assertions:
			if tag == "arch/confluence":
				var has_curtain := (na_root.find_child("NernstProtonGradientCurtain", true, false) != null)
				var scald_plants := 0
				for f_ch: Node in na_root.find_children("MM_*", "MultiMeshInstance3D", true, false):
					var fmmi := f_ch as MultiMeshInstance3D
					var fxfs: Array = fmmi.get_meta("rest_xforms", [])
					for fxf_v: Variant in fxfs:
						var o := (fxf_v as Transform3D).origin
						if Vector2(o.x + 42.0, o.z - 46.0).length() < 13.0:
							scald_plants += 1
				_check(has_curtain and scald_plants == 0,
					"arch/confluence builds two-faced Nernst curtain & keeps >=62 C acid mud-pot scald bare",
					"scald_plants=%d" % scald_plants)

			elif tag == "arch/cove":
				var arco := na_root.find_child("ArcoforteCliffCitadel", true, false) as Node3D
				na_pass.call("set_cove_tide_m", -7.0)
				var ebb_off := float((na_pass.get("last_stats") as Dictionary).get("sea_level_offset_m", 0.0))
				var scow := na_root.find_child("CoveArkBellScow", true, false) as Node3D
				var scow_ebb_y := scow.position.y if scow != null else 0.0
				na_pass.call("set_cove_tide_m", 7.0)
				var flood_off := float((na_pass.get("last_stats") as Dictionary).get("sea_level_offset_m", 0.0))
				var scow_flood_y := scow.position.y if scow != null else 0.0
				na_pass.call("set_cove_tide_m", 0.0)
				_check(
					arco != null and arco.position.y >= 72.0
					and int(st.get("brucite_stacks", 0)) >= 12
					and (flood_off - ebb_off) >= 13.9
					and (scow_flood_y - scow_ebb_y) >= 12.0,
					"arch/cove seats +76 m Arcoforte, 14 Lost-City stacks & sweeps 14.3 m macrotide with floating arks",
					"arco_y=%.1f d_tide=%.1f d_ark=%.1f" % [arco.position.y if arco != null else -1.0, flood_off - ebb_off, scow_flood_y - scow_ebb_y]
				)

			elif tag == "steaming-seamounts/coast":
				na_pass.call("set_tsunami_phase", "drawdown")
				var dd_off := float((na_pass.get("last_stats") as Dictionary).get("sea_level_offset_m", 0.0))
				var pool0 := na_root.find_child("PerchedTidePoolWater_0", true, false) as Node3D
				na_pass.call("set_tsunami_phase", "calm")
				var fauna_sp: Dictionary = st.get("fauna_species", {})
				_check(
					int(st.get("perched_tide_pools", 0)) >= 8
					and dd_off <= -5.5
					and pool0 != null and pool0.position.y >= 0.85
					and int(fauna_sp.get("ash_brooder", 0)) >= 3,
					"steaming-seamounts/coast keeps 9 perched pillow-lava pools full during -5.8 m tsunami drawdown & nests ash-brooders"
				)

			elif tag == "drownlands/shoal":
				na_pass.call("set_drown_surge_state", "drawdown")
				var dw_dd := float((na_pass.get("last_stats") as Dictionary).get("sea_level_offset_m", 0.0))
				var trench_ark := na_root.find_child("ShoalArkBellScow", true, false) as Node3D
				var ark_dd_y := trench_ark.position.y if trench_ark != null else -999.0
				na_pass.call("set_drown_surge_state", "mean")
				_check(
					int(st.get("buildings_placed", 0)) == 0
					and int(st.get("vessels_placed", 0)) >= 4
					and int(st.get("sinter_pools_built", 0)) >= 3
					and float(st.get("sinter_pool_min_y", 0.0)) >= 0.36
					and dw_dd <= -9.4 and ark_dd_y > -12.0,
					"drownlands/shoal enforces 0 land cottages, >=+0.36 m sinter pools & -9.5 m drawdown over -84 m Ark-Ward trench"
				)

			elif tag == "drownlands/drowned":
				var ultra_leaks := 0
				for usp: String in NaSharedFlora.ULTRAMAFIC_OBLIGATE_SPECIES:
					ultra_leaks += int(sp_counts.get(usp, 0))
				_check(
					int(st.get("buildings_placed", 0)) == 0
					and int(st.get("vessels_placed", 0)) >= 3
					and int(st.get("snaggrove_trunks", 0)) >= 120
					and float(st.get("oyster_max_y", 99.0)) <= 1.80
					and ultra_leaks == 0,
					"drownlands/drowned (ultramafic=0) enforces 0 Ni-hyperaccumulators, 0 land cottages, >=120 snaggrove trunks & <=+1.8 m visor-oysters",
					"snags=%d oyster_max=%.2f ultra=%d" % [int(st.get("snaggrove_trunks", 0)), float(st.get("oyster_max_y", 99.0)), ultra_leaks]
				)

			elif tag == "drownlands/skerry":
				var below_48_refuge := 0
				var above_48_refuge := 0
				for rsp: String in NaSharedFlora.RIGID_REFUGE_TREES:
					for r_ch: Node in na_root.find_children("MM_%s_*" % rsp, "MultiMeshInstance3D", true, false):
						var rmmi := r_ch as MultiMeshInstance3D
						var rxfs: Array = rmmi.get_meta("rest_xforms", [])
						for rxf_v: Variant in rxfs:
							var ry := (rxf_v as Transform3D).origin.y
							if ry < 48.0:
								below_48_refuge += 1
							else:
								above_48_refuge += 1
				_check(
					int(st.get("buildings_placed", 0)) == 0
					and below_48_refuge == 0
					and above_48_refuge >= 250,
					"drownlands/skerry enforces razor-sharp +48.0 m megatsunami trimline (0 rigid refuge trees <+48 m, >=250 above)",
					"below=%d above=%d" % [below_48_refuge, above_48_refuge]
				)

			elif tag == "arcflow/seep":
				var fl0 := na_root.find_child("AbioticH2FlameLight", true, false) as OmniLight3D
				var e_day := fl0.light_energy if fl0 != null else 0.0
				na_pass.call("set_arcflow_dusk_mode", true)
				var e_dusk := fl0.light_energy if fl0 != null else 0.0
				na_pass.call("set_arcflow_dusk_mode", false)
				_check(e_dusk > e_day * 2.5,
					"arcflow/seep Jumala-Tuli H2/CH4 cold-flames surge >2.5x from day to twilight dusk",
					"day=%.2f dusk=%.2f" % [e_day, e_dusk])

			elif tag == "arcflow/auger":
				var earth_in_oasis := 0
				var carn_in_oasis := 0
				var plants_in_bleach := 0
				var carn_out := 0
				var earth_trees_out := 0
				for a_ch: Node in na_root.find_children("MM_*", "MultiMeshInstance3D", true, false):
					var ammi := a_ch as MultiMeshInstance3D
					var asp := str(ammi.get_meta("species", ""))
					var is_carn := NaSharedFlora.ARCFLOW_CARNELIAN_SPECIES.has(asp)
					var is_earth_tree := asp in ["klint_spruce", "silver_birch", "black_alder", "small_linden", "alvar_juniper"]
					var axfs: Array = ammi.get_meta("rest_xforms", [])
					for axf_v: Variant in axfs:
						var ao := (axf_v as Transform3D).origin
						var d_aug := Vector2(ao.x, ao.z).distance_to(NaSharedFlora.AUGER_CENTER)
						var d_sw := NaSharedFlora.bleach_swath_dist(ao.x, ao.z)
						if d_aug <= 44.6:
							if is_carn: carn_in_oasis += 1
							else: earth_in_oasis += 1
						elif d_sw <= 33.0 and d_aug > 46.2:
							plants_in_bleach += 1
						elif d_sw > 35.0 and d_aug > 46.2:
							if is_carn: carn_out += 1
							if is_earth_tree: earth_trees_out += 1

				var bit_n := na_pass.get("_auger_bit") as Node3D
				var rot0 := bit_n.rotation.y if bit_n != null else 0.0
				na_pass.call("_process", 0.5)
				var rot1 := bit_n.rotation.y if bit_n != null else 0.0
				_check(
					earth_in_oasis >= 80
					and carn_in_oasis == 0
					and plants_in_bleach == 0
					and carn_out >= 400
					and earth_trees_out == 0
					and bit_n != null and absf(rot1 - rot0) > 0.25,
					"arcflow/auger enforces 45 m Earth oasis, sterile 68 m Orbital Bleach-Swath, Carnelian barren & rotating Ancient Soil-Auger drill",
					"oasis=%d bleach=%d carn=%d drot=%.2f" % [earth_in_oasis, plants_in_bleach, carn_out, absf(rot1 - rot0)]
				)

		for sp_u: Variant in biome_sp_union.keys():
			var sp_s := str(sp_u)
			if NaSharedFlora.SHARED_REGIONAL_SPECIES.has(sp_s):
				shared_biome_presence[sp_s] = int(shared_biome_presence.get(sp_s, 0)) + 1

	var multi_biome_shared := 0
	for sp_sh: Variant in shared_biome_presence.keys():
		if int(shared_biome_presence[sp_sh]) >= 2:
			multi_biome_shared += 1
	_check(multi_biome_shared >= 14,
		">=14 shared regional species actively knit >=2 of the 4 NW biomes together",
		"shared_multi_biome=%d" % multi_biome_shared)

	_check(shoalkelp_above_sea == 0,
		"100%% of subtidal shoalkelp instances anchor strictly below mean sea level",
		"violations=%d" % shoalkelp_above_sea)

	print("\n============================================================")
	print("WAVE 8 NW ARCH / SEAMOUNTS / DROWNLANDS / ARCFLOW SUITE: %d passed, %d failed" % [passed, failed])
	print("============================================================")
	if tb != null and is_instance_valid(tb):
		tb.get_parent().remove_child(tb)
		tb.free()
	await process_frame
	quit(0 if failed == 0 else 1)
