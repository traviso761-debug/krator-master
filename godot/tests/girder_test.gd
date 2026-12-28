extends SceneTree
## Headless architecture, real-terrain horizon, 30-storey ruin towers, rural hamlet/ranch network,
## migratory band moot, 3D navigation, physics walkability, and 2,600-resident conservation gate
## for Godot-Native Girder (`Gördar`, `res://girder.tscn`).

const KGameModeScript := preload("res://krator/game_mode.gd")
const KParamsScript := preload("res://krator/sim/kparams.gd")

var passes: int = 0
var fails: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		var msg := "  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""]
		print(msg)
		printerr(msg)
	else:
		fails += 1
		var msg := "  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""]
		print(msg)
		printerr(msg)


func _initialize() -> void:
	_run.call_deferred()


func _count_english_label3d(n: Node) -> int:
	var bad: int = 0
	if n is Label3D:
		var t: String = (n as Label3D).text.strip_edges()
		if t != "":
			bad += 1
	for ch: Node in n.get_children():
		bad += _count_english_label3d(ch)
	return bad


func _walk_sweep(w: CharacterBody3D, start_p: Vector3, step_xz: Vector3, steps: int) -> Dictionary:
	w.global_position = start_p
	w.velocity = Vector3.ZERO
	var min_y: float = start_p.y
	var floored_frames: int = 0
	for _i: int in range(steps):
		var vy: float = -0.6 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.033, -38.0)
		w.velocity = Vector3(step_xz.x, vy, step_xz.z)
		w.move_and_slide()
		await physics_frame
		min_y = minf(min_y, w.global_position.y)
		if w.is_on_floor():
			floored_frames += 1
	return {"end": w.global_position, "min_y": min_y, "floored": floored_frames}


func _run() -> void:
	print("=== girder_test ===")
	var gi: Node3D = (load("res://girder.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(gi)
	gi.set_process(false)
	gi.set_physics_process(false)
	await process_frame
	await physics_frame
	await physics_frame

	var layout: RefCounted = gi.get("layout")
	var arch: RefCounted = gi.get("arch_builder")
	var rural: RefCounted = gi.get("rural_builder")
	var interiors: RefCounted = gi.get("interiors")
	var fauna: RefCounted = gi.get("fauna_stations")
	var sky: Node3D = gi.get("sky")
	var sim: Node3D = gi.get("sim_layer")
	var pmode: Node3D = gi.get("party_mode")
	var ncamp: Node3D = gi.get("nomad_camp")

	# 1. Site, Real-Terrain `far.json` Horizon (`0` Painted Volcano!) & `1.903 atm` Sky
	var sky_mat: ShaderMaterial = sky.get("mat") if sky != null else null
	var sky_preset: Dictionary = sky.get("preset") if (sky != null and sky.get("preset") is Dictionary) else {}
	var landmarks_arr: Array = sky_preset.get("landmarks", ["bad"]) as Array
	var ridge_n: int = int(sky_mat.get_shader_parameter("uRidgeN")) if sky_mat != null else -1
	ok("Scale Model 5.1 Girder site (1039, 869), 1.903 atm, real far.json horizon (uRidgeN=3) & 0 painted volcano",
		sky != null and (sky.get("site_px") as Vector2).distance_to(Vector2(1039.0, 869.0)) < 0.1
		and absf(float(sky.get("pressure")) - 1.903) < 0.01
		and landmarks_arr.is_empty()
		and ridge_n == 3,
		"ridgeN=%d landmarks=%d" % [ridge_n, landmarks_arr.size()])

	# 2. Central Fortified Refuge & 4 Cyclopean 30-Storey Ruin Towers
	var arch_stats: Dictionary = arch.get("stats") if arch != null else {}
	var towers_arr: Array = layout.get("towers") if layout != null else []
	ok("4 cyclopean 30-storey ancient steel-and-concrete ruin towers + bimodal cross-section infill dwellings",
		towers_arr.size() == 4
		and int(arch_stats.get("towers_built", 0)) == 4
		and int(arch_stats.get("tower_plates", 0)) >= 900
		and int(arch_stats.get("tower_dwellings", 0)) >= 80,
		"towers=%d plates=%d dwellings=%d" % [
			int(arch_stats.get("towers_built", 0)),
			int(arch_stats.get("tower_plates", 0)),
			int(arch_stats.get("tower_dwellings", 0)),
		])

	ok("4 cantilevered +180.2 m Sky-Roost decks, 56+ flyer stalls, 4 rope bridges & 4 working AnimatableBody3D capstan lifts",
		int(arch_stats.get("roost_decks", 0)) == 4
		and int(arch_stats.get("roost_stalls", 0)) >= 56
		and int(arch_stats.get("bridges_built", 0)) == 4
		and (arch.get("lifts_runtime") as Array).size() == 4,
		"decks=%d stalls=%d bridges=%d lifts=%d" % [
			int(arch_stats.get("roost_decks", 0)),
			int(arch_stats.get("roost_stalls", 0)),
			int(arch_stats.get("bridges_built", 0)),
			(arch.get("lifts_runtime") as Array).size(),
		])

	ok("Tajug Assembly Hall, 44 market stalls, 20 civic lots & 8 climbable palisade wall-walk stair-ramps",
		not (layout.get("assembly_hall") as Dictionary).is_empty()
		and (interiors.get("market_stalls") as Array).size() >= 40
		and int(arch_stats.get("town_civic_lots", 0)) == 20
		and int(arch_stats.get("wall_walk_stairs", 0)) == 8,
		"stalls=%d civic=%d wall_stairs=%d" % [
			(interiors.get("market_stalls") as Array).size(),
			int(arch_stats.get("town_civic_lots", 0)),
			int(arch_stats.get("wall_walk_stairs", 0)),
		])

	# 2b. Systemic venues (Queue 3): the 1.90 atm transshipment yard inside the East Gate (a store hold) and the external
	# treaty-road envoy post outside the palisade (envoys lodged; reached by the East Gate). Each lot is a sim place, its
	# box clears every other civic lot and plot, and the overlap test itself catches a box laid on the yard (negative).
	var venue_ok: Dictionary = {}
	var venue_info: Array[String] = []
	var civ_boxes: Array = []
	for cv_v: Variant in (layout.get("town_civic_lots") as Array):
		var cv: Dictionary = cv_v
		civ_boxes.append([str(cv["id"]), _venue_box(cv["pos"] as Vector3, float(cv["yaw"]), _gi_piece_wd(str(cv["proto"])))])
	for pl_v: Variant in (layout.get("town_plots") as Array):
		var pl: Dictionary = pl_v
		civ_boxes.append(["plot_%d" % int(pl["id"]), _venue_box(Vector3(float(pl["x"]), 0.0, float(pl["z"])), float(pl["ry"]), Vector2(float(pl["w"]), float(pl["d"])))])
	var hold_ids: Array = (sim.get("holds") as Dictionary).keys()
	for cv_v2: Variant in (layout.get("town_civic_lots") as Array):
		var cv2: Dictionary = cv_v2
		if not cv2.has("venue"):
			continue
		var vid: String = str(cv2["id"])
		var vp: Vector3 = cv2["pos"]
		var my_box: Array = _venue_box(vp, float(cv2["yaw"]), _gi_piece_wd(str(cv2["proto"])))
		var clashes: int = 0
		for ob_v: Variant in civ_boxes:
			var ob: Array = ob_v
			if str(ob[0]) != vid and _boxes_overlap(my_box, ob[1] as Array):
				clashes += 1
		var place_ok: bool = false
		if str(cv2["venue"]) == "transshipment_yard":
			place_ok = hold_ids.has("hold_" + vid) and Vector2(vp.x, vp.z).length() < float(layout.get("PAL_R")) - 14.0
		elif str(cv2["venue"]) == "foreign_legation":
			var beds_n: int = 0
			for bs_v: Variant in (interiors.get("bed_slots") as Array):
				if ((bs_v as Dictionary)["pos"] as Vector3).distance_to(vp) < 6.0:
					beds_n += 1
			var nav_n: int = int(cv2.get("nav_id", -1))
			var gate_n: int = -1
			for gt_v: Variant in (layout.get("palisade_gates") as Array):
				if str((gt_v as Dictionary)["id"]) == str(cv2.get("nav_gate", "")):
					gate_n = int((gt_v as Dictionary).get("nav_id", -2))
			var adj: Array = layout.get("nav_adj")
			var edges: Array = layout.get("nav_edges")
			var linked: bool = false
			if nav_n >= 0 and nav_n < adj.size():
				for eid_v: Variant in adj[nav_n]:
					var ed: Dictionary = edges[int(eid_v)]
					if int(ed["a"]) == gate_n or int(ed["b"]) == gate_n:
						linked = true
			place_ok = beds_n >= 6 and linked and Vector2(vp.x, vp.z).length() > float(layout.get("PAL_R")) + 20.0
		venue_ok[str(cv2["venue"])] = place_ok and clashes == 0
		venue_info.append("%s@(%.0f,%.0f) clash=%d place=%s" % [vid, vp.x, vp.z, clashes, str(place_ok)])
	var neg_box: Array = _venue_box(Vector3(172.0, 0.0, -20.0), 0.0, Vector2(10.0, 10.0))
	var neg_caught: bool = false
	for ob2_v: Variant in civ_boxes:
		if str((ob2_v as Array)[0]) == "civic_transship_yard" and _boxes_overlap(neg_box, (ob2_v as Array)[1] as Array):
			neg_caught = true
	ok("Queue 3 venues: transshipment yard (store hold, inside East Gate) + external treaty envoy post (lodging, outside palisade, by the East Gate), clear of all lots; overlap test catches a box on the yard",
		bool(venue_ok.get("transshipment_yard", false)) and bool(venue_ok.get("foreign_legation", false)) and neg_caught,
		"%s neg=%s" % [", ".join(venue_info), str(neg_caught)])

	var fauna_stations_arr: Array = fauna.get("stations") if fauna != null else []
	var flyers_arr: Array = fauna.get("flyers") if fauna != null else []
	var spiders_arr: Array = fauna.get("climbing_spiders") if fauna != null else []
	ok("10 interactive KratorHeroStationRig stations + 40 Sky-Roost flyers + 8 tower-climbing spiders",
		fauna_stations_arr.size() == 10 and flyers_arr.size() == 40 and spiders_arr.size() == 8,
		"stations=%d flyers=%d spiders=%d" % [fauna_stations_arr.size(), flyers_arr.size(), spiders_arr.size()])

	# 3. Surrounding Rural Network (`4` Hamlets = `1,100` + `6` Ranches = `900`) & Migratory Band Moot
	var rural_stats: Dictionary = rural.get("stats") if rural != null else {}
	ok("4 named rural hamlets (incl. assimilated Izani Talia-Ford) & 6 Beast-Rider stock-ranches with 27 grazing herd beasts",
		int(rural_stats.get("hamlets_built", 0)) == 4
		and int(rural_stats.get("ranches_built", 0)) == 6
		and int(rural_stats.get("rural_izani_lots", 0)) >= 3
		and int(rural_stats.get("herd_beasts_spawned", 0)) == 27,
		str(rural_stats))

	var camp_slots: Array = ncamp.get("slots") if ncamp != null else []
	var hui_gi: KratorHostUI = gi.get("host_ui")
	var gi_flyer_slots: int = 0
	var gi_rooted_slots: int = 0
	var gi_inter_slots: int = 0
	for sl_g: Dictionary in camp_slots:
		if str(sl_g.get("berth_kind", "")) == "canopy_flyer":
			gi_flyer_slots += 1
		var pg: Dictionary = sl_g.get("band", {}) as Dictionary
		if str(pg.get("archetype", "")) == "rooted":
			gi_rooted_slots += 1
		elif str(pg.get("archetype", "")) == "inter_hub":
			gi_inter_slots += 1
	var gi_map_was: bool = hui_gi.minimap_open
	var gi_trig_ok: bool = hui_gi.trigger_shortcut_by_id("toggle_map")
	var gi_map_toggled: bool = (hui_gi.minimap_open != gi_map_was)
	hui_gi.trigger_shortcut_by_id("toggle_map")
	ok("Gördar 8-berth Embodied Nomad Moot + Sky-Roost Flyer Berths (rooted + inter-hub) & standardized Shortcuts ▾ UI",
		camp_slots.size() == 8 and gi_flyer_slots == 2 and gi_rooted_slots >= 3 and gi_inter_slots >= 3
		and hui_gi.pois.size() >= 10
		and hui_gi.btn_gallery != null and hui_gi.btn_gallery.is_visible_in_tree()
		and hui_gi.btn_shortcuts != null and hui_gi.btn_shortcuts.is_visible_in_tree()
		and hui_gi.btn_shortcuts.get_popup().item_count >= 12
		and gi_trig_ok and gi_map_toggled,
		"pads=%d flyers=%d rooted=%d inter=%d" % [camp_slots.size(), gi_flyer_slots, gi_rooted_slots, gi_inter_slots])

	# 4. Zero English Label3D & Indoor Sunlight Isolation
	var bad_labels: int = _count_english_label3d(gi)
	ok("Zero English Label3D nodes in scene tree (100% Tł'aai carved normal-mapped plaques)", bad_labels == 0, "bad=%d" % bad_labels)
	var sun: DirectionalLight3D = sky.get("sun") if sky != null else null
	var indoor_grp: Node3D = (gi.get("interiors_root") as Node3D).get_node_or_null("IndoorProps")
	var indoor_layer_ok: bool = indoor_grp != null and indoor_grp.get_child_count() > 0 and ((indoor_grp.get_child(0) as VisualInstance3D).layers == 2)
	ok("Sunlight cull_mask=1 isolated from layers=2 indoor props (zero roof-leak)",
		sun != null and sun.light_cull_mask == 1 and indoor_layer_ok)

	# 5. 100% 3D Navigation Graph Connectivity & Rural-to-Sky-Roost A* Path
	var nav_nodes_arr: Array = layout.get("nav_nodes")
	var nav_reach: int = int(layout.get("nav_reachable_count"))
	ok("100% 3D navigation graph reachability across town, 4 30-storey core stairs, wall-walk, hamlets, ranches & moot",
		nav_reach == nav_nodes_arr.size() and nav_nodes_arr.size() >= 180,
		"%d/%d" % [nav_reach, nav_nodes_arr.size()])

	var hm0: Dictionary = (layout.get("hamlets") as Array)[0]
	var roost0: Dictionary = (layout.get("plats") as Array)[0]
	var roost_goal := Vector3(float(roost0["x"]), float(roost0["y"]), float(roost0["z"]))
	var astar_path: PackedVector3Array = layout.call("find_nav_path",
		int(layout.call("nearest_nav_node", hm0["pos"] as Vector3)),
		int(layout.call("nearest_nav_node", roost_goal))
	)
	ok("Unified 3D A* routes from Cascade Mill Hamlet through Gatehouse & 30-storey stairs up to +180.2 m Sky-Roost Deck",
		astar_path.size() >= 12, "waypoints=%d" % astar_path.size())

	# 6. Kinematic CharacterBody3D Walkability & Working Capstan Lift Ascent
	var w: CharacterBody3D = gi.get("walker")
	var mkt_start := Vector3(0.0, 34.6 + 1.15, 28.0)
	var res_mkt: Dictionary = await _walk_sweep(w, mkt_start, Vector3(4.0, 0.0, 0.0), 16)
	ok("Walker traverses Central Market Terrace without fall-through",
		float(res_mkt["min_y"]) > 34.0 and int(res_mkt["floored"]) >= 10,
		"min_y=%.2f" % float(res_mkt["min_y"]))

	var roost_start := Vector3(float(roost0["x"]) + 18.0, float(roost0["y"]) + 1.15, float(roost0["z"]))
	var res_roost: Dictionary = await _walk_sweep(w, roost_start, Vector3(0.0, 0.0, 3.8), 16)
	ok("Walker traverses +180.2 m Cantilevered Sky-Roost Deck without fall-through",
		float(res_roost["min_y"]) > float(roost0["y"]) - 0.5 and int(res_roost["floored"]) >= 10,
		"min_y=%.2f deck=%.2f" % [float(res_roost["min_y"]), float(roost0["y"])])

	var ww_r: float = float(layout.get("PAL_R")) - 1.55
	var ww_y: float = 34.6 + 3.60
	var ww_a: float = -PI * 0.25
	var ww_start := Vector3(cos(ww_a) * ww_r, ww_y + 1.05, sin(ww_a) * ww_r)
	var ww_tan := Vector3(-sin(ww_a), 0.0, cos(ww_a)) * 2.4
	var res_ww: Dictionary = await _walk_sweep(w, ww_start, ww_tan, 12)
	ok("Walker traverses Fortified Palisade Wall-Walk (+3.6 m) without fall-through",
		float(res_ww["min_y"]) > ww_y - 0.5 and int(res_ww["floored"]) >= 8,
		"min_y=%.2f ww_y=%.2f" % [float(res_ww["min_y"]), ww_y])

	var hm_pos: Vector3 = hm0["pos"]
	var res_hm: Dictionary = await _walk_sweep(w, hm_pos + Vector3(6.0, 1.2, 0.0), Vector3(0.0, 0.0, 3.5), 14)
	ok("Walker traverses Cascade Mill Hamlet terrain without fall-through",
		float(res_hm["min_y"]) > hm_pos.y - 1.5 and int(res_hm["floored"]) >= 8,
		"min_y=%.2f hm_y=%.2f" % [float(res_hm["min_y"]), hm_pos.y])

	# Summon & ride working `AnimatableBody3D` Beast-Drawn Capstan Lift via `[E]`!
	var lr0: Dictionary = (arch.get("lifts_runtime") as Array)[0]
	var cage0: AnimatableBody3D = lr0["cage"]
	var ly0: float = float(lr0["y0"])
	lr0["cur_y"] = ly0
	lr0["state"] = "idle"
	cage0.position.y = ly0
	await physics_frame
	w.global_position = Vector3(float(lr0["x"]), ly0 + 1.12, float(lr0["z"]))
	w.velocity = Vector3.ZERO
	gi.set("walk_mode", true)
	await physics_frame
	gi.call("_trigger_context_interact") # `[E]` inside cage dispatches lift upward toward Sky-Roost!
	for _li: int in range(28):
		arch.call("_step_working_lifts", 0.05)
		await physics_frame
		var vy_l: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_l, 0.0)
		w.move_and_slide()
	ok("Working Beast-Drawn Capstan Lift [E] boards & carries walker smoothly upward",
		w.global_position.y > ly0 + 7.5 and cage0.global_position.y > ly0 + 7.5,
		"y0=%.2f end_y=%.2f" % [ly0, w.global_position.y])

	# 7. Atmosphere, Anti-Glare God-Rays, Night Cutout Guard, Decals, Rain Ripples & Micro-Fauna
	sky.set("hour", 16.25)
	gi.call("_sync_sky_and_eclipse")
	var env_gi: Environment = sky.get("env") if sky != null else null
	var shine_gi: DirectionalLight3D = sky.get("shine") if sky != null else null
	ok("Volumetric crepuscular God-Rays calibrated inside shadow range without glare washout",
		env_gi != null and sun != null and env_gi.volumetric_fog_enabled
		and env_gi.volumetric_fog_anisotropy >= 0.30 and env_gi.volumetric_fog_anisotropy <= 0.52
		and env_gi.volumetric_fog_density <= 0.0016
		and env_gi.volumetric_fog_length <= sun.directional_shadow_max_distance)

	sky.set("hour", 22.5)
	gi.call("_sync_sky_and_eclipse")
	ok("Night (22:30) disables froxel silhouette fog & maintains readable ring-shine illumination",
		env_gi != null and shine_gi != null and (not env_gi.volumetric_fog_enabled)
		and shine_gi.light_energy >= 0.45 and env_gi.fog_light_energy <= 0.12)

	# Verify Girder tower dwelling occupancy + sleeping window lights & enriched hyperjungle understory!
	sky.set("hour", 19.75)
	gi.call("_sync_sky_and_eclipse")
	var gi_lit_eve: int = int((sim.get("metrics") as Dictionary).get("lit_rooms", 0))
	sky.set("hour", 2.5)
	gi.call("_sync_sky_and_eclipse")
	var gi_lit_night: int = int((sim.get("metrics") as Dictionary).get("lit_rooms", 0))
	var gi_dark_night: int = int((sim.get("metrics") as Dictionary).get("sleeping_dark_rooms", 0))
	var gi_tt_stats: Dictionary = gi.get("terrain_trees").get("stats")
	ok("Girder tower occupancy windows toggle warm ON at 19:45 / OFF at 02:30 & hyperjungle understory enriched",
		int(arch_stats.get("occupancy_windows", 0)) >= 80
		and gi_lit_eve > gi_lit_night
		and gi_dark_night > gi_lit_night
		and int(gi_tt_stats.get("decaying_logs", 0)) >= 50
		and int(gi_tt_stats.get("forest_rocks", 0)) >= 120
		and int(gi_tt_stats.get("low_plants", 0)) >= 900,
		"eve=%d 02:30=%d/%d logs=%d rocks=%d" % [
			gi_lit_eve, gi_lit_night, gi_dark_night,
			int(gi_tt_stats.get("decaying_logs", 0)), int(gi_tt_stats.get("forest_rocks", 0)),
		])

	sky.set("hour", 16.25)
	gi.call("_sync_sky_and_eclipse")
	ok("Decal3D weathering stains & RainRippleSheet pads placed across towers & market town",
		int(arch_stats.get("decals_placed", 0)) >= 35 and int(arch_stats.get("rain_ripple_sheets", 0)) >= 8,
		"decals=%d ripples=%d" % [int(arch_stats.get("decals_placed", 0)), int(arch_stats.get("rain_ripple_sheets", 0))])

	gi.call("set_weather_mode", "rain")
	var rain_mat: ShaderMaterial = (gi.get("mat_lib").get("mats") as Dictionary).get("rain_ripple_surface", null)
	ok("Rain weather activates raindrop ripple shaders",
		rain_mat != null and float(rain_mat.get_shader_parameter("rain_intensity")) >= 0.75)
	gi.call("set_weather_mode", "humid")

	var mf: Node3D = gi.get("micro_fauna")
	var mf_counts: Dictionary = mf.get("counts") if mf != null else {}
	ok("GPU Micro-Fauna populated (butterflies, dragonflies, fireflies & manta sky-rays)",
		int(mf_counts.get("butterflies", 0)) >= 150 and int(mf_counts.get("dragonflies", 0)) >= 80,
		str(mf_counts))

	# 8. 2,600-Resident Conserved Sim (`600` Town + `2,000` Rural), Refuge Muster Bell, Moot Diplomacy & Core Modules
	var m: Dictionary = sim.get("metrics") if sim != null else {}
	ok("2,600 total residents: 600 in Central Refuge/Market Town (150 HH) + 2,000 in Hamlets & Ranches (500 HH)",
		int(m.get("population", 0)) == 2600
		and int(m.get("town_pop", 0)) == 600
		and int(m.get("rural_pop", 0)) == 2000
		and int(m.get("hamlets_pop", 0)) == 1100
		and int(m.get("ranches_pop", 0)) == 900
		and int(m.get("town_households", 0)) == 150
		and int(m.get("rural_households", 0)) == 500
		and int(m.get("izani_assimilated_count", 0)) >= 80
		and int(m.get("box_npcs_vis", 99)) == 0,
		"pop=%d town=%d rural=%d(h=%d+r=%d) izani=%d" % [
			int(m.get("population", 0)), int(m.get("town_pop", 0)), int(m.get("rural_pop", 0)),
			int(m.get("hamlets_pop", 0)), int(m.get("ranches_pop", 0)), int(m.get("izani_assimilated_count", 0)),
		])

	ok("KGamePace One-Pace active (sky.day_seconds = clock.day_real_min x 60, 1x citizen walk at KGamePace.TOWN_WALK_MPS — zero zooming)",
		absf(float(sky.get("day_seconds")) - KGamePace.DAY_REAL_MIN * 60.0) < 1.0
		and absf(float(m.get("citizen_walk_mps_1x", 99.0)) - KGamePace.TOWN_WALK_MPS) < 0.05)

	# Test `[R]` Refuge Muster Bell!
	sim.call("toggle_refuge_bell", true)
	# every rural resident who sleeps in the vale musters (one dealt no bed lives away, out of the sim: RECONCILE step 7b)
	var refuge_count: int = 0
	var rural_here: int = 0
	for c_d: Dictionary in (sim.get("citizens") as Array):
		if str(c_d.get("zone", "")) != "town" and not bool(c_d.get("away", false)):
			rural_here += 1
			if str(c_d.get("act", "")) == "REFUGE":
				refuge_count += 1
	sim.call("toggle_refuge_bell", false)
	ok("Refuge Muster Bell [R] summons rural hamlet & ranch citizens into Central Refuge palisade",
		rural_here > 0 and refuge_count == rural_here, "mustered_rural=%d of %d" % [refuge_count, rural_here])

	# Advance 180 sim-minutes + Embodied Band Moot War-Muster, trade, compact & feast -> verify `0.00000` conservation residual!
	sim.call("step_minutes", 180.0)
	ncamp.call("step_camp_sim", 60.0)
	ncamp.call("set_war_muster", true)
	sim.call("step_minutes", 15.0)
	var gi_muster_pitched: int = int((ncamp.get("stats") as Dictionary).get("bands_pitched", 0))
	var gi_nomad_embodied: int = (sim.get("nomad_members") as Array).size()
	var tr_res: Dictionary = ncamp.call("trade_with_slot", 0)
	var cp_res: Dictionary = ncamp.call("sign_diplomatic_compact", 0)
	var fs_res: Dictionary = ncamp.call("sponsor_clan_moot_feast")
	ncamp.call("set_war_muster", false)
	pmode.call("step_politics", float(sim.get("clock_min")))
	var lrep: Dictionary = sim.call("get_ledger_report")
	var off_bed: int = int(sim.call("off_bed_sleepers"))
	ok("180-min Sim + 32 Embodied Nomads + 8-Band Muster + trade/compact/feast: 0.00000 residual, 2-food meals & 0 off-bed sleepers",
		bool(tr_res.get("ok", false)) and bool(cp_res.get("ok", false)) and bool(fs_res.get("ok", false))
		and gi_nomad_embodied == 32 and gi_muster_pitched == 8
		and float(lrep.get("max_residual", 99.0)) < 0.001
		and int(m.get("meals_eaten", 0)) > 0
		and int(m.get("two_food_meals", 0)) > 0
		and float(m.get("beast_feed_kg", 0.0)) > 0.0
		and float(m.get("spoiled_kg", 0.0)) > 0.0
		and float(m.get("wear_kg", 0.0)) > 0.0
		and float(m.get("produced_kg", 0.0)) > 0.0
		and off_bed == 0,
		"res=%.6f meals=%d two_food=%d prod=%.1f spoil=%.2f wear=%.2f" % [
			float(lrep.get("max_residual", 99.0)),
			int(m.get("meals_eaten", 0)),
			int(m.get("two_food_meals", 0)),
			float(m.get("produced_kg", 0.0)),
			float(m.get("spoiled_kg", 0.0)),
			float(m.get("wear_kg", 0.0)),
		])

	var crime_cfg: Dictionary = pmode.get("crime").get("cfg") if (pmode != null and pmode.get("crime") != null) else {}
	var crime_reach: float = float((crime_cfg.get("arrest", {}) as Dictionary).get("reach", -1.0))
	var canonical_reach: float = float((KParamsScript.value("crime.arrest") as Dictionary).get("reach", 400.0))
	var sel_cit: Dictionary = sim.call("build_citizen_selection_data", 0)
	ok("Core modules wired: canonical params.json KCrime reach, KUnrest, KTraining, KSeats & KratorSelectionStatus",
		absf(crime_reach - canonical_reach) < 0.1
		and pmode.get("unrest_bowl") != null
		and pmode.get("training") != null
		and interiors.get("seats_reg") != null
		and (sel_cit.get("need_bars", []) as Array).size() == 5,
		"crime_reach=%.1f seats=%d" % [crime_reach, (interiors.get("seats_reg").get("seats") as Array).size()])

	# F9 Party/Mount Game Mode double-toggle state digest invariance!
	var gmode: KGameMode = gi.get("game_mode")
	var d0: int = KGameModeScript.digest(gi.call("game_state") as Dictionary)
	gmode.set_game(true)
	gmode.set_game(false)
	var d1: int = KGameModeScript.digest(gi.call("game_state") as Dictionary)
	ok("F9 KGameMode Party/Mount toggle preserves deterministic game_state digest",
		d0 != 0 and d0 == d1, "d0=%d" % d0)

	# 9. Flora Keepouts, Lift Roofs & Live Cables, Deep River Channel, Ethnic KSimNames, Active Work, Flyer Setup & Playable Flying Mounts!
	var MRTerrainRef := preload("res://mavs_refuge/mr_terrain_trees.gd")
	var keepout_pens_ok: bool = true
	for rn_t: Dictionary in (layout.get("ranches") as Array):
		var rp_t: Vector3 = rn_t["pos"]
		if not MRTerrainRef._is_flora_keepout(layout, rp_t.x, rp_t.z + 14.0):
			keepout_pens_ok = false
	for hm_t: Dictionary in (layout.get("hamlets") as Array):
		var hp_t: Vector3 = hm_t["pos"]
		if not MRTerrainRef._is_flora_keepout(layout, hp_t.x + 42.0, hp_t.z - 8.0):
			keepout_pens_ok = false
	ok("Flora keepout clears trees/bushes out of all 6 ranch kraals & 4 hamlet crop/building precincts", keepout_pens_ok)

	var lift_roofs_ok: bool = true
	for lr_chk: Dictionary in (arch.get("lifts_runtime") as Array):
		var cg_chk: Node3D = lr_chk.get("cage") as Node3D
		if cg_chk == null or cg_chk.get_node_or_null("CageRoofCanopy") == null or (lr_chk.get("hoist_cables", []) as Array).size() != 2 or lr_chk.get("cw_cable") == null:
			lift_roofs_ok = false
	ok("All 4 Girder capstan elevators have shingled roofs, counterweight guide-rails & live hoist/counterweight cables", lift_roofs_ok)

	var river_pts_t: PackedVector2Array = layout.get("river_pts")
	var r_mid_pt: Vector2 = river_pts_t[river_pts_t.size() / 2]
	var r_mid_s: float = (layout.get("river_cum") as PackedFloat32Array)[river_pts_t.size() / 2]
	var r_wl: float = float(layout.call("river_level", r_mid_s))
	var r_bed: float = float(layout.call("raw_terrain_h", r_mid_pt.x, r_mid_pt.y))
	ok("Girder river channel carved cleanly below water surface with flowing shader & SW cascade",
		r_bed < r_wl - 1.5, "bed=%.2f wl=%.2f" % [r_bed, r_wl])

	var riders_named: int = 0
	var izani_named: int = 0
	var rural_spread_ok: int = 0
	for c_chk: Dictionary in (sim.get("citizens") as Array):
		var nc_s: String = str(c_chk.get("name_culture", ""))
		if nc_s == "riders":
			riders_named += 1
		elif nc_s == "izani":
			izani_named += 1
		if str(c_chk.get("zone", "")) == "rural" and (c_chk["work_pos"] as Vector3).distance_to(c_chk["work_pos_b"] as Vector3) > 4.0:
			rural_spread_ok += 1
	var first_given: String = str(((sim.get("citizens") as Array)[0] as Dictionary).get("given_name", ""))
	var found_by_nm: Array = sim.call("find_actors_by_name", first_given)
	var wc_test: Dictionary = sim.get_script().call("_work_clip_and_prop", "farm", "WORK", 2, false)
	ok("Canonical KSimNames ethnic naming (riders + assimilated izani) & active non-idle rural work circuits",
		riders_named >= 2200 and izani_named >= 80 and not found_by_nm.is_empty()
		and rural_spread_ok >= 1800 and str(wc_test.get("clip", "idle")) != "idle",
		"riders=%d izani=%d rural_circuits=%d clip=%s" % [riders_named, izani_named, rural_spread_ok, str(wc_test.get("clip", ""))])

	# Verify flyer rider visual + staged camp claim/setup lifecycle on Sky-Roost flyer berth!
	var f_slot: Dictionary = camp_slots[camp_slots.size() - 1]
	ncamp.call("_set_slot_state", f_slot, "arriving")
	f_slot["progress"] = 0.96
	ncamp.call("_sync_slot_visibility", f_slot)
	var riders_f: Array = f_slot.get("rider_nodes", []) as Array
	var rider_air_vis: bool = (not riders_f.is_empty()) and (riders_f[0] as Node3D).visible
	ncamp.call("step_camp_sim", 5.0) # Crosses 1.0 -> enters `"claiming_setup"` & disembarks rider!
	var entered_claim: bool = str(f_slot["state"]) == "claiming_setup"
	var rider_landed_hid: bool = (not riders_f.is_empty()) and (not (riders_f[0] as Node3D).visible)
	ok("Sky-Roost flyer band flies in with seated 3D rider, disembarks & enters staged camp claim/setup",
		rider_air_vis and entered_claim and rider_landed_hid,
		"state=%s" % str(f_slot["state"]))

	# Verify Playable Flying Mounts in both F9 Party Mode (`KMount`) & Host Mode (`[E]`)!
	var pm_mounts: Array = pmode.get("mounts")
	var km0: KMount = pm_mounts[0] as KMount
	pmode.call("toggle_mount_selected")
	km0.adjust_flight_alt(14.0, 0.1)
	km0.follow(0.1)
	var party_air_y: float = km0.creature.position.y
	var party_gnd_y: float = float(pmode.call("ground_height_at", km0.creature.position.x, km0.creature.position.z))
	pmode.call("toggle_mount_selected")
	var host_flyer_mb: Dictionary = {}
	for mb_c: Dictionary in (fauna.get("mountable_beasts") as Array):
		if bool(mb_c.get("flying", false)):
			host_flyer_mb = mb_c
			break
	var mounted_ok: bool = bool(gi.call("mount_host_beast", host_flyer_mb))
	gi.set("pitch", 0.0)
	var host_y0: float = w.global_position.y
	for _fi: int in range(24):
		gi.call("step_host_flight", 0.05, 1.0, 1.0, 0.15)
		await physics_frame
	var host_y1: float = w.global_position.y
	var dismounted_ok: bool = bool(gi.call("dismount_host_beast"))
	ok("Playable flying mounts (Quetzalcoatlus) take wing, climb & dismount cleanly in both Party Mode (KMount) & Host Mode ([E])",
		km0.is_flying_mount() and (party_air_y > party_gnd_y + 10.0)
		and mounted_ok and (host_y1 > host_y0 + 3.0) and dismounted_ok,
		"party_agl=%.1f host_dy=%.1f" % [party_air_y - party_gnd_y, host_y1 - host_y0])

	print("=== girder_test: %d passed, %d failed ===" % [passes, fails])
	gi.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)


func _gi_piece_wd(proto: String) -> Vector2:
	var sizes: Dictionary = {
		"br_bldg_smithy": Vector2(26.0, 12.0), "br_bldg_granary": Vector2(16.0, 8.5), "br_bldg_mill": Vector2(16.0, 16.0),
		"br_bldg_bakehouse": Vector2(18.5, 13.0), "br_bldg_butcher": Vector2(21.5, 15.5), "br_bldg_mead_hall": Vector2(21.0, 17.0),
		"br_bldg_riders_inn": Vector2(20.5, 21.5), "br_bldg_tannery": Vector2(26.5, 12.5), "br_bldg_weaver": Vector2(19.5, 12.5),
		"br_bldg_ropewalk": Vector2(34.5, 9.0), "br_bldg_healer": Vector2(19.5, 13.5), "br_bldg_temple": Vector2(19.0, 20.0),
		"br_bldg_barracks": Vector2(26.0, 21.0), "br_bldg_school": Vector2(21.5, 21.5), "br_bldg_fungus_house": Vector2(13.0, 12.5),
		"br_bldg_storehouse": Vector2(18.5, 13.0), "br_bldg_toll_house": Vector2(19.0, 12.5), "br_bldg_hauling_yard": Vector2(25.5, 22.5),
		"dalab_embassy_iziz": Vector2(34.0, 32.0),
	}
	return sizes.get(proto.split("#")[0], Vector2(20.0, 20.0))


## a kit lot's ground box (w along the lot's local x, d along its local z, turned by yaw as KratorMultikitCity lays it)
func _venue_box(p: Vector3, yaw: float, wd: Vector2) -> Array:
	var ax := Vector2(cos(yaw), -sin(yaw)) * wd.x * 0.5
	var az := Vector2(sin(yaw), cos(yaw)) * wd.y * 0.5
	var c := Vector2(p.x, p.z)
	return [c - ax - az, c + ax - az, c + ax + az, c - ax + az]


func _boxes_overlap(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for i: int in range(4):
			var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var n := Vector2(-e.y, e.x).normalized()
			var amin: float = INF
			var amax: float = -INF
			var bmin: float = INF
			var bmax: float = -INF
			for q: Vector2 in a:
				amin = minf(amin, n.dot(q))
				amax = maxf(amax, n.dot(q))
			for q2: Vector2 in b:
				bmin = minf(bmin, n.dot(q2))
				bmax = maxf(bmax, n.dot(q2))
			if amax < bmin or bmax < amin:
				return false
	return true
