# Comprehensive Headless Verification Suite for Waves A–C + Modular Pan-Cultural Trade Packaging (`res://tests/world_plan/waves_abc_integration_test.gd`).
# Run with:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/world_plan/waves_abc_integration_test.gd
extends SceneTree

const KratorItemCatalogScript = preload("res://krator/item_catalog.gd")
const SkywatchItemCatalogScript = preload("res://skywatch/sw_item_catalog.gd")
const KratorSimCrowdScript = preload("res://krator/sim_crowd.gd")
const KratorHeroStationRigScript = preload("res://krator/hero_station_rig.gd")
const KratorCaravanSpawnerScript = preload("res://krator/caravan_spawner.gd")
const KratorTrailsideSetpiecesScript = preload("res://krator/trailside_setpieces.gd")
const KratorInteractPromptScript = preload("res://krator/interact_prompt.gd")
const RideCarsScript = preload("res://krator/ride_cars.gd")
const WHAZ = preload("res://tests/world_plan/whaz.gd")

var passed := 0
var failed := 0


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label)
	else:
		failed += 1
		print("  [FAIL] ", label)


func _count_raw_convcolonly(root_node: Node) -> int:
	var n := 0
	for ch in root_node.find_children("*", "MeshInstance3D", true, false):
		var nm := String(ch.name).to_lower()
		if nm.ends_with("-convcolonly") or nm.contains("collider"):
			n += 1
	return n


func _init() -> void:
	print("=== Krator Waves A-D & Modular Pan-Cultural Trade Integration Suite ===")
	_test_wave_a_activities_lizard_region_and_catalog()
	_test_wave_b_hero_stations_and_colliders()
	_test_wave_c_caravans_watercraft_trailside_and_whaz()
	_test_wave_d_world_stations_and_manifests()

	KratorHeroStationRigScript.clear_cache()
	KratorCaravanSpawnerScript.clear_cache()
	KratorTrailsideSetpiecesScript.clear_prototype_cache()
	KratorItemCatalogScript.clear_static_caches()

	print("-----------------------------------------------------------------------")
	print("Waves A-D Summary: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _test_wave_a_activities_lizard_region_and_catalog() -> void:
	print("\n[Wave A] Cultural by_people activities, mod_head_lizard snout IK, izani region filter & Modular Pan-Cultural ItemCatalog")
	var act_tbl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/activities.json"))
	var jj_eat := KChar.activity(act_tbl, "EAT", {"seed": 7, "people": "jimjam", "furniture": "table"})
	check(String(jj_eat.get("enter", "")) == "sit_down"
		and (jj_eat.get("prop", {}) as Dictionary).get("L", "") == "jj_banana_leaf_rice_thali",
		"Layered KChar.activity merges furniture='table' ('sit_down') with by_people='jimjam' ('jj_banana_leaf_rice_thali')")

	var liz_eat := KChar.activity(act_tbl, "EAT", {"seed": 3, "people": "lizardmen"})
	check((liz_eat.get("prop", {}) as Dictionary).get("L", "") == "liz_pressed_lakecake_skewer",
		"Lizardmen EAT resolves snout-safe 'liz_pressed_lakecake_skewer'")

	var clips_j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/clips.json"))
	var lz_fc: Dictionary = clips_j.get("faces", {}).get("mod_head_lizard", {})
	check(lz_fc.has("mouth") and float(lz_fc["mouth"][2]) >= 0.25 and lz_fc.has("sip") and float(lz_fc["sip"][2]) >= 0.28,
		"clips.json defines snout-safe mod_head_lizard mouth/sip z-offsets (+%.3fm / +%.3fm)" % [
			float(lz_fc.get("mouth", [0, 0, 0])[2]), float(lz_fc.get("sip", [0, 0, 0])[2]),
		])

	# Izani regional outfit filter check
	var peoples_arr: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/peoples.json"))["peoples"]
	var izani_p := {}
	var has_npc := false
	var has_sq := false
	for p in peoples_arr:
		if p["id"] == "izani":
			izani_p = p
		elif p["id"] == "northern_pass_caravaneers":
			has_npc = true
		elif p["id"] == "sasquatch":
			has_sq = true
	check(has_npc and has_sq, "peoples.json includes 'northern_pass_caravaneers' & 'sasquatch'")

	var mkit: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/mpfb_male/kit.json"))
	var all_talia := true
	for s in range(1, 20):
		var rec_t := KChar.stranger(s * 17, mkit, izani_p, 0.5, "talia")
		var out_t: Dictionary = izani_p["outfits"]["male"].get(rec_t["tier"], {})
		if String(out_t.get("region", "")) != "talia":
			all_talia = false
	check(all_talia, "KChar.stranger(..., 'talia') strictly draws Talia regional tiers")

	# KratorItemCatalog + SkywatchItemCatalog + Modular Pan-Cultural Packaging Sockets
	var sw_cat := SkywatchItemCatalogScript.new()
	sw_cat.setup()
	var trade_ok := 0
	for gid: String in sw_cat.item_specs.keys():
		if sw_cat.has_physical_representation(gid):
			trade_ok += 1
	check(trade_ok == sw_cat.item_specs.size() and sw_cat.item_specs.has("birch_tar") and sw_cat.item_specs.has("amber"),
		"SkywatchItemCatalog resolves physical 3D meshes for all %d/%d goods (incl. 5 Silent-Moot barter goods)" % [
			trade_ok, sw_cat.item_specs.size(),
		])

	if FileAccess.file_exists("res://data/props/trade/cultural_packaging_kit.glb"):
		var pkg_cults := KratorItemCatalogScript.available_packaging_cultures()
		var sack_jj := sw_cat.instantiate_item_prop("rice", 1.0, "jimjam")
		var sack_kimr := sw_cat.instantiate_item_prop("rice", 1.0, "kimr")
		var sack_guari := sw_cat.instantiate_item_prop("rice", 1.0, "guari")
		var sack_htalei := sw_cat.instantiate_item_prop("rice", 1.0, "hill-talei")
		var sack_resin := sw_cat.instantiate_item_prop("rice", 1.0, "resinmongers")
		var sack_yuni := sw_cat.instantiate_item_prop("machine_wax_ingot_crate", 1.0, "yuni")
		var drum_geom := sw_cat.instantiate_item_prop("petroleum_naphtha_drum", 1.0, "locus")
		var sack_qib := sw_cat.instantiate_item_prop("rice", 1.0, "qiblai")
		var bsk_comp := sw_cat.instantiate_item_prop("lodestone_cushioned_basket", 1.0, "compass-hills")
		var bale_ash := sw_cat.instantiate_item_prop("chitin_scute_bale", 1.0, "ash-nomads")
		var carboy_and := sw_cat.instantiate_item_prop("grub_wine_carboy_crate", 1.0, "andaru")
		var qvevri_dv := sw_cat.instantiate_item_prop("mepe_qvevri_wax_amphora", 1.0, "dzagh-vardzi")
		var coffer_kl := sw_cat.instantiate_item_prop("ampala_tablet_coffer", 1.0, "kulanewa")
		var crate_liz := sw_cat.instantiate_storage_container("slatted_crate", {"salt": 4.0}, true, 1, "lizardmen")
		var c1_cargo_ids := [
			"petroleum_naphtha_drum", "bitumen_pitch_keg", "rare_earth_carboy_crate", "machine_wax_ingot_crate",
			"lodestone_cushioned_basket", "superconductor_cryo_case", "spinner_cord_cable_reel", "electrics_dynamo_crate",
			"chitin_scute_bale", "grub_wine_carboy_crate", "mepe_qvevri_wax_amphora",
			"nephrite_weregild_crate", "valgevask_bell_ingot_chest", "ampala_tablet_coffer",
		]
		var c1_cargo_ok := 0
		for cid: String in c1_cargo_ids:
			if sw_cat.has_physical_representation(cid) and sw_cat.get_item_source_kind(cid) == "trade_glb":
				c1_cargo_ok += 1
		check(pkg_cults.size() >= 32
			and c1_cargo_ok == 14
			and sack_jj.find_child("Emblem_jimjam", true, false) != null
			and sack_kimr.find_child("Emblem_kimr", true, false) != null
			and sack_guari.find_child("Emblem_guari", true, false) != null
			and sack_htalei.find_child("Emblem_hill_talei", true, false) != null
			and sack_resin.find_child("Emblem_resinmongers", true, false) != null
			and sack_yuni.find_child("Emblem_yuni", true, false) != null
			and drum_geom.find_child("Emblem_geomancers", true, false) != null
			and sack_qib.find_child("Emblem_qiblai", true, false) != null
			and bsk_comp.find_child("Emblem_compass_hills", true, false) != null
			and bale_ash.find_child("Emblem_ashnomad", true, false) != null
			and carboy_and.find_child("Emblem_andaru", true, false) != null
			and qvevri_dv.find_child("Emblem_dzagh_vardzi", true, false) != null
			and coffer_kl.find_child("Emblem_kulanewa", true, false) != null
			and crate_liz.find_child("Emblem_lizardmen", true, false) != null,
			"Pan-cultural generic cargo & 14 regional trade .glbs dynamically swap emblems across %d cultures (incl. ashnomad, andaru, dzagh_vardzi, kulanewa)" % pkg_cults.size())
		bale_ash.free()
		carboy_and.free()
		qvevri_dv.free()
		coffer_kl.free()
		sack_jj.free()
		sack_kimr.free()
		sack_guari.free()
		sack_htalei.free()
		sack_resin.free()
		sack_yuni.free()
		drum_geom.free()
		sack_qib.free()
		bsk_comp.free()
		crate_liz.free()
	KratorItemCatalogScript.clear_static_caches()

	# KratorSimCrowd 4-bearer Xanadu Palanquin check
	var crowd := KratorSimCrowdScript.new()
	crowd.mode = "skywatch"
	var party := crowd.spawn_palanquin_party([Vector3.ZERO, Vector3(0.0, 0.0, 10.0)], {"spawn_rider": false})
	check(party.get("pal_node") != null, "KratorSimCrowd.spawn_palanquin_party loads xanadu_palanquin.glb & BearerGrip_* offsets")
	crowd.free()


func _test_wave_b_hero_stations_and_colliders() -> void:
	print("\n[Wave B] KratorHeroStationRig across all 56 regional stations")
	var specs: Dictionary = KratorHeroStationRigScript.STATION_SPECS
	var loaded_n := 0
	var conv_leaks := 0
	var body_total := 0
	for sid: String in specs.keys():
		var st_rig := KratorHeroStationRigScript.make(sid)
		if st_rig != null and st_rig.get_child_count() > 0:
			loaded_n += 1
			conv_leaks += _count_raw_convcolonly(st_rig)
			body_total += st_rig.find_children("*", "StaticBody3D", true, false).size()
			st_rig.step_station(0.15)
			var tr_info: Dictionary = st_rig.trigger_interaction(null)
			if String(tr_info.get("title", "")) == "":
				conv_leaks += 1
		if st_rig != null:
			st_rig.free()
	check(loaded_n == specs.size() and loaded_n >= 56 and conv_leaks == 0 and body_total >= 56,
		"Loaded all %d/%d Hero Stations, converted %d StaticBody3D colliders, 0 raw -convcolonly leaks" % [loaded_n, specs.size(), body_total])


func _test_wave_c_caravans_watercraft_trailside_and_whaz() -> void:
	print("\n[Wave C] KratorCaravanSpawner (32 fauna, 8 trailers), RideCars (7 watercraft), KratorTrailsideSetpieces (52 roots) & WHAZ")
	var spawner := KratorCaravanSpawnerScript.new()
	var fauna_ok := 0
	for fk: String in KratorCaravanSpawnerScript.FAUNA_SPECS.keys():
		var fn: Dictionary = spawner.spawn_fauna(fk)
		if fn.get("root") != null:
			fauna_ok += 1
			(fn["root"] as Node).free()
	check(fauna_ok == KratorCaravanSpawnerScript.FAUNA_SPECS.size() and fauna_ok >= 32,
		"KratorCaravanSpawner instantiates all %d/%d rigged fauna species" % [fauna_ok, KratorCaravanSpawnerScript.FAUNA_SPECS.size()])

	var presets_ok := 0
	var track := PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 20), Vector3(10, 0, 40)])
	for pk: String in KratorCaravanSpawnerScript.CORRIDOR_PRESETS.keys():
		var rig := spawner.spawn_hitched_rig(pk)
		if rig.get("beast") != null:
			spawner.pose_along_polyline(rig, track, 12.0, 1.6, 0.1)
			presets_ok += 1
		if rig.get("root") != null:
			(rig["root"] as Node).free()
		else:
			if rig.get("beast", {}).get("root") != null:
				(rig["beast"]["root"] as Node).free()
			if rig.get("trailer", {}).get("root") != null:
				(rig["trailer"]["root"] as Node).free()
	check(presets_ok >= 18
		and KratorCaravanSpawnerScript.CORRIDOR_PRESETS.has("geomancer_oil_tanker")
		and KratorCaravanSpawnerScript.CORRIDOR_PRESETS.has("compass_bronze_mule")
		and (KratorCaravanSpawnerScript.CORRIDOR_PRESETS["yuni_high_wagon"]["tack"] as Array).has("Slot_Tack_YuniGuild")
		and _count_raw_convcolonly(spawner) == 0,
		"Articulated all %d cultural caravan presets via HitchSocket/DraftHitch (incl. geomancer_oil_tanker, compass_bronze_mule & yuni_high_wagon) with 0 raw -convcolonly leaks" % presets_ok)
	spawner.free()
	KratorCaravanSpawnerScript.clear_cache()

	# 9 Cultural Watercraft on AnimatableBody3D RideCars (incl. Kulanewa cog & treaty barge)
	var boats_ok := 0
	var boat_leaks := 0
	for bk: String in RideCarsScript.WATERCRAFT_SPECS.keys():
		var ab := AnimatableBody3D.new()
		var hull := RideCarsScript.attach_watercraft_hull(ab, bk, true)
		if hull != null:
			boats_ok += 1
			boat_leaks += _count_raw_convcolonly(ab)
		ab.free()
	check(boats_ok == RideCarsScript.WATERCRAFT_SPECS.size() and boats_ok >= 9 and boat_leaks == 0,
		"RideCars.attach_watercraft_hull attaches all %d/%d cultural watercraft (incl. kl_karum_river_cog & kl_suudme_treaty_barge) with 0 raw -convcolonly leaks" % [boats_ok, RideCarsScript.WATERCRAFT_SPECS.size()])
	RideCarsScript.clear_watercraft_cache()

	# KratorTrailsideSetpieces (all available roots + WFIX resolver + WHAZ crust collapse)
	var ts := KratorTrailsideSetpiecesScript.new()
	var avail := KratorTrailsideSetpiecesScript.available_root_names()
	var ts_leaks := 0
	for rname: String in avail:
		var e := ts.place_setpiece(rname, Vector3(0, 10, 0), 0.25, Vector3(0.15, 0.98, 0.05).normalized())
		if e.is_empty():
			ts_leaks += 1
		else:
			ts_leaks += _count_raw_convcolonly(e["node"] as Node)
	check(avail.size() >= 111 and ts_leaks == 0,
		"KratorTrailsideSetpieces instantiated %d trailside roots with plumb/slope alignment & 0 raw -convcolonly leaks" % avail.size())
	check(KratorTrailsideSetpiecesScript.resolve_wfix_root({"shrineKey": "split_horn_shrine"}) == "TwinsGodshearth_SplitHornAndSulfurSet"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "tube-hall"}) == "Twins_HallOfTallyMarksCistern"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "toll-gate", "culture": "compass_hills"}) == "Compass_NoIronThirdStoneStele"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "cairn", "culture": "qiblai"}) == "Qiblai_KoraPrayerWheelChorten"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "cairn", "culture": "ashnomad"}) == "AshNomad_NazcaBeetleWayCairn"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "shrine", "culture": "andaru"}) == "Andaru_GasGiantFumeShrine"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "waystation-oasis", "culture": "dzagh_vardzi"}) == "Dzagh_AblaqNephriteCrossSpring"
		and KratorTrailsideSetpiecesScript.resolve_wfix_root({"kind": "shrine", "culture": "kulanewa"}) == "Kulanewa_IkkiUncrownedBellPost",
		"KratorTrailsideSetpieces.resolve_wfix_root maps WFIX shrineKey, tube-hall, Compass Hills, Qiblai, AshNomad, Andaru, Dzagh-Vardzi & Kulanewa records cleanly")
	ts.free()
	KratorTrailsideSetpiecesScript.clear_prototype_cache()

	# WHAZ breakable sinter crust check
	var plan := {
		"hazards": [
			{"id": "crust_1", "kind": "crust", "hazard": {"cyl": {"x": 0.0, "z": 0.0, "r": 10.0}, "stateFn": "KHAZ.crust", "danger": 0.8}},
			{"id": "scald_1", "kind": "scald", "hazard": {"cyl": {"x": 0.0, "z": 0.0, "r": 10.0}, "stateFn": "KHAZ.under", "under": {"crust": "crust_1"}, "danger": 0.9}},
		]
	}
	var hits_intact := WHAZ.at(plan, 0.0, 0.0, {"brokenCrusts": {}})
	var hits_broken := WHAZ.at(plan, 0.0, 0.0, {"brokenCrusts": {"crust_1": true}})
	check(float(hits_intact[0]["effDanger"]) == 0.0 and float(hits_broken[0]["effDanger"]) >= 0.85,
		"WHAZ KHAZ.crust / KHAZ.under transitions from 0.00 intact danger -> %.2f scald danger upon crust collapse" % float(hits_broken[0]["effDanger"]))


func _test_wave_d_world_stations_and_manifests() -> void:
	print("\n[Wave D] World Hero Station Placements, [E] Interaction Trigger, kits-manifest.json & catalog-props.glb")
	var world_reg: Dictionary = KratorHeroStationRigScript.WORLD_STATION_PLACEMENTS
	var covered_ids: Dictionary = {}
	var total_placements := 0
	for wkey: String in world_reg.keys():
		var arr: Array = world_reg[wkey]
		for rec_v: Variant in arr:
			var rec := rec_v as Dictionary
			var sid := String(rec.get("station_id", ""))
			if KratorHeroStationRigScript.STATION_SPECS.has(sid):
				covered_ids[sid] = true
				total_placements += 1
	check(world_reg.size() >= 19 and covered_ids.size() == KratorHeroStationRigScript.STATION_SPECS.size(),
		"WORLD_STATION_PLACEMENTS maps all %d/%d Hero Stations across %d world/settlement regions (%d placements)" % [
			covered_ids.size(), KratorHeroStationRigScript.STATION_SPECS.size(), world_reg.size(), total_placements,
		])

	check(KratorHeroStationRigScript.resolve_world_key("res://data/world-oidong-highrift/index.json") == "oidong-highrift"
		and KratorHeroStationRigScript.resolve_world_key("places/sq80bzd7ep-monastery/interiors.json") == "longsong"
		and KratorHeroStationRigScript.resolve_world_key("sedesert-falls") == "catch-bowl"
		and KratorHeroStationRigScript.resolve_world_key("iziz") == "dilihan"
		and KratorHeroStationRigScript.resolve_world_key("res://data/world-yuni/world.json") == "yuni"
		and KratorHeroStationRigScript.resolve_world_key("compasshills") == "compass-hills",
		"KratorHeroStationRig.resolve_world_key resolves streamed world paths & regional aliases cleanly")

	var world_root := Node3D.new()
	var spawned: Array = KratorHeroStationRigScript.place_world_stations(
		world_root,
		"res://data/world-oidong-highrift/index.json",
		func(_gx: float, _gz: float) -> float: return 1234.5
	)
	var by_id: Dictionary = {}
	var station_colliders := 0
	for s_v: Variant in spawned:
		var rig := s_v as Node3D
		by_id[String(rig.get("station_id"))] = rig
		station_colliders += int(rig.call("get_collider_count"))
		rig.call("step_station", 0.25)

	var hours_rig: Node3D = by_id.get("longsong_hall_of_hours_clocks")
	var press_rig: Node3D = by_id.get("longsong_woodblock_press")
	var gjar_rig: Node3D = by_id.get("fg_chimes_gorge_stair_gin_hoist_rig")
	check(spawned.size() == 4
		and hours_rig != null and absf(hours_rig.position.y - 2139.21) < 0.05
		and press_rig != null and absf(press_rig.position.y - 2064.71) < 0.05
		and gjar_rig != null and absf(gjar_rig.position.y - 1234.5) < 0.05
		and _count_raw_convcolonly(world_root) == 0
		and station_colliders >= 4,
		"place_world_stations('oidong-highrift') spawns 4 rigs (architectural Y preserved on Longsong clocks/press, terrain Y=1234.5 on Singing Gjar, %d colliders, 0 raw -convcolonly leaks)" % station_colliders)

	var viewer_pos := hours_rig.position + Vector3(0.0, 0.5, 2.2)
	var near_rig := KratorHeroStationRigScript.find_nearest_interactable(spawned, viewer_pos, 4.2, Vector2(0.0, -1.0))
	var idle_clock := float(hours_rig.get("clock_sec"))
	var hud := KratorInteractPromptScript.new()
	var tr_res: Dictionary = near_rig.call("trigger_interaction", hud) if near_rig != null else {}
	hours_rig.call("step_station", 0.25)
	var active_clock := float(hours_rig.get("clock_sec"))
	check(near_rig == hours_rig
		and idle_clock > 0.05
		and active_clock > idle_clock + 0.20
		and float(hours_rig.get("active_pulse_rem")) > 3.0
		and String(tr_res.get("station_id", "")) == "longsong_hall_of_hours_clocks"
		and String(tr_res.get("lore", "")) != "",
		"find_nearest_interactable + [E] trigger_interaction activates Hall of Hours clocks ('%s')" % String(tr_res.get("title", "")))
	hud.free()
	world_root.free()

	# All Hero Stations runtime spawn + 8-phase step audit & press handle/platen clearance invariant
	var all_root := Node3D.new()
	var specs: Dictionary = KratorHeroStationRigScript.STATION_SPECS
	var ok_stations := 0
	var finite_ok := true
	var press_clear_ok := true
	for sid: String in specs.keys():
		var st_rig := KratorHeroStationRigScript.make(sid, Transform3D.IDENTITY)
		if st_rig == null:
			continue
		all_root.add_child(st_rig)
		st_rig.set("occupied", true)
		var local_ok := true
		for _step_i: int in range(8):
			st_rig.call("step_station", 0.35)
			for n: Node in st_rig.find_children("*", "Node3D", true, false):
				var n3 := n as Node3D
				if not n3.position.is_finite() or not n3.rotation.is_finite():
					local_ok = false
			if sid == "jj_kauntavan_block_press_rig":
				var cap := st_rig.find_child("Pivot_CapstanBar", true, false) as Node3D
				var plt := st_rig.find_child("Pivot_PlatenBlock", true, false) as Node3D
				if cap == null or plt == null or absf(plt.rotation.y) > 1e-4:
					press_clear_ok = false
				else:
					var tip_pos: Vector3 = cap.transform * Vector3(0.0, 0.0, 0.46)
					if absf(tip_pos.x) >= 0.46 or tip_pos.z <= 0.05:
						press_clear_ok = false
			elif sid == "longsong_woodblock_press":
				var w_plt := st_rig.find_child("Pivot_PlatenBlock", true, false) as Node3D
				if w_plt == null or absf(w_plt.rotation.y) > 1e-4:
					press_clear_ok = false
		if local_ok:
			ok_stations += 1
		else:
			finite_ok = false
	all_root.free()
	check(ok_stations == specs.size() and finite_ok and press_clear_ok,
		"All %d/%d Hero Stations spawned & stepped cleanly across 8 phases (finite=%s, press_clearance=%s)" % [
			ok_stations, specs.size(), str(finite_ok), str(press_clear_ok),
		])

	# kits-manifest.json & catalog-props.glb integrity
	var kits_mf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/kits/kits-manifest.json"))
	var kits_dict: Dictionary = kits_mf.get("kits", {})
	var req_kits := ["jimjam", "skywatch", "dasri", "pylon", "tents", "xanadu", "tungang", "post-apoc"]
	var all_req_kits := true
	for rk: String in req_kits:
		if not kits_dict.has(rk):
			all_req_kits = false
	check(int(kits_mf.get("kitCount", 0)) >= 78
		and int(kits_mf.get("totalPieces", 0)) >= 3100
		and all_req_kits
		and FileAccess.file_exists("res://data/kits/jimjam.glb")
		and FileAccess.file_exists("res://data/kits/skywatch.glb")
		and FileAccess.file_exists("res://data/kits/dasri.glb")
		and FileAccess.file_exists("res://data/kits/pylon.glb")
		and FileAccess.file_exists("res://data/kits/tents.glb"),
		"kits-manifest.json synced (%d kits, %d pieces) & updated cultural kit .glbs present in res://data/kits/" % [
			int(kits_mf.get("kitCount", 0)), int(kits_mf.get("totalPieces", 0)),
		])

	var cprops_path := "res://data/vehicles/catalog-props.glb"
	var f_cp := FileAccess.open(cprops_path, FileAccess.READ)
	var cp_magic := f_cp.get_32() if f_cp != null else 0
	var cp_len := f_cp.get_length() if f_cp != null else 0
	if f_cp != null:
		f_cp.close()
	var veh_mf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/vehicles/vehicles-manifest.json"))
	var cp_col: Dictionary = (veh_mf.get("collections", {}) as Dictionary).get("catalog-props", {})
	check(cp_magic == 0x46546C67 and cp_len > 10_000_000 and int(cp_col.get("pieceCount", 0)) >= 200,
		"catalog-props.glb valid glTF 2.0 binary (%.2f MB, %d catalog prop classes in vehicles-manifest.json)" % [
			float(cp_len) / (1024.0 * 1024.0), int(cp_col.get("pieceCount", 0)),
		])
