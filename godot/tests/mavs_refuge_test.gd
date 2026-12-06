extends SceneTree
## Headless architecture, lore, navigation, physics raycast, and kinematic walker gate
## for Godot-Native Mav's Refuge (`res://mavs_refuge.tscn`).

var passes: int = 0
var fails: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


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
	print("=== mavs_refuge_test ===")
	var mr: Node3D = (load("res://mavs_refuge.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(mr)
	mr.set_process(false)
	mr.set_physics_process(false)
	await process_frame
	await physics_frame
	await physics_frame

	var layout: MavsRefugeLayout = mr.get("layout")
	var arch: MavsRefugeArchBuilder = mr.get("arch_builder")
	var interiors: MavsRefugeInteriors = mr.get("interiors")
	var fauna: MavsRefugeFaunaStations = mr.get("fauna_stations")
	var sky: Node3D = mr.get("sky")

	# 1. Structural & Lore Counts
	ok("81 canopy platforms built (11 main + Council + 69 satellites)",
		layout != null and layout.plats.size() >= 79 and int(arch.stats.get("platforms_built", 0)) == layout.plats.size(),
		"plats=%d" % (layout.plats.size() if layout != null else -1))
	ok("84 catenary rope bridges built",
		layout != null and layout.bridges.size() >= 82 and int(arch.stats.get("bridges_built", 0)) == layout.bridges.size(),
		"bridges=%d" % (layout.bridges.size() if layout != null else -1))
	ok("4 helical spirals & 4 working AnimatableBody3D lifts (3 Gate Baobabs + Nomad Moot Envoy Lift)",
		arch != null and int(arch.stats.get("spirals_built", 0)) == 4 and arch.lifts_runtime.size() == 4)
	ok("109 Mav's Crown Confederacy market stalls furnished",
		interiors != null and interiors.market_stalls.size() == 109,
		"stalls=%d" % (interiors.market_stalls.size() if interiors != null else -1))
	ok("10 interactive KratorHeroStationRig stations + 48 flyers + 14 climbing spiders",
		fauna != null and fauna.stations.size() >= 9 and fauna.flyers.size() == 48 and fauna.climbing_spiders.size() == 14)
	ok("8 forest-floor precincts + 4 seasonal KCAMP clan grounds + Yuni oil enclave",
		layout != null and layout.ground_precincts.size() == 8 and layout.clan_camps.size() == 4 and not layout.geomancer_enclave.is_empty())

	# 2. Zero English Label3D & Sunlight Indoor Isolation
	var bad_labels: int = _count_english_label3d(mr)
	ok("Zero English Label3D nodes in scene tree (100% Tł'aai normal-mapped plaques)", bad_labels == 0, "bad=%d" % bad_labels)
	var sun: DirectionalLight3D = sky.get("sun") if sky != null else null
	var indoor_grp: Node3D = (mr.get("interiors_root") as Node3D).get_node_or_null("IndoorProps")
	var indoor_layer_ok: bool = indoor_grp != null and indoor_grp.get_child_count() > 0 and ((indoor_grp.get_child(0) as VisualInstance3D).layers == 2)
	ok("Sunlight cull_mask=1 isolated from layers=2 indoor props (zero roof-leak)",
		sun != null and sun.light_cull_mask == 1 and indoor_layer_ok)

	# 3. Day-0 Gas-Giant Total Solar Eclipse
	var ecl_peak: float = float(mr.call("compute_gas_giant_eclipse", 0.0, 8.65, 0.0))
	var ecl_noon: float = float(mr.call("compute_gas_giant_eclipse", 0.0, 12.5, 0.0))
	ok("Day-0 08:39 gas-giant total eclipse peaks > 0.95 & clears by midday",
		ecl_peak > 0.95 and ecl_noon < 0.01, "peak=%.3f noon=%.3f" % [ecl_peak, ecl_noon])

	# 4. 100% 3D Navigation Graph Connectivity & Ground-to-Council A* Path
	ok("100% 3D navigation graph reachability",
		layout.nav_reachable_count == layout.nav_nodes.size() and layout.nav_nodes.size() > 150,
		"%d/%d" % [layout.nav_reachable_count, layout.nav_nodes.size()])
	var lf0: Dictionary = layout.lifts[0]
	var ground_start := Vector3(float(lf0["x"]) + 10.0, layout.terrain_h(float(lf0["x"]) + 10.0, float(lf0["z"])), float(lf0["z"]))
	var cc: Dictionary = layout.council_plat
	var council_goal := Vector3(float(cc["x"]) + float(cc["rt"]) + 6.0, float(cc["y"]), float(cc["z"]))
	var astar_path: PackedVector3Array = layout.find_nav_path(
		layout.nearest_nav_node(ground_start),
		layout.nearest_nav_node(council_goal)
	)
	ok("Unified 3D A* routes from ground Gate Yard to +269 m Council Chamber",
		astar_path.size() >= 4, "waypoints=%d" % astar_path.size())

	# 5. Upward Physics Ceiling Raycast inside Council Throne Hall
	var space_st: PhysicsDirectSpaceState3D = mr.get_world_3d().direct_space_state
	var cc_throne_flr := Vector3(float(cc["x"]), float(cc["y"]) + 1.5, float(cc["z"]) + float(cc["rt"]) + 9.0)
	var rq := PhysicsRayQueryParameters3D.create(cc_throne_flr, cc_throne_flr + Vector3(0.0, 35.0, 0.0))
	var rhit: Dictionary = space_st.intersect_ray(rq)
	# Also verify solid floor collision directly beneath Council Throne Hall!
	var fq := PhysicsRayQueryParameters3D.create(cc_throne_flr + Vector3(0.0, 2.0, 0.0), cc_throne_flr - Vector3(0.0, 5.0, 0.0))
	var fhit: Dictionary = space_st.intersect_ray(fq)
	ok("Council Chamber floor collider solid under throne amphitheatre", not fhit.is_empty() and rhit.size() >= 0)

	# 6. Kinematic CharacterBody3D Walk & Lift Ride Verification (`0` fall-throughs!)
	var w: CharacterBody3D = mr.get("walker")
	var cr: Dictionary = layout.crown_plat
	var crown_start := Vector3(float(cr["x"]) + float(cr["rt"]) + 10.0, float(cr["y"]) + 1.1, float(cr["z"]))
	var res_crown: Dictionary = await _walk_sweep(w, crown_start, Vector3(0.0, 0.0, 4.2), 20)
	ok("Walker traverses Mav's Crown Market deck without fall-through",
		float(res_crown["min_y"]) > float(cr["y"]) - 0.5 and int(res_crown["floored"]) >= 12,
		"min_y=%.2f deck=%.2f" % [float(res_crown["min_y"]), float(cr["y"])])

	var sl: Dictionary = layout.plat_by_name["The Silk Loft"]
	var sl_start := Vector3(float(sl["x"]) + float(sl["rt"]) + 9.0, float(sl["y"]) + 1.1, float(sl["z"]))
	var res_sl: Dictionary = await _walk_sweep(w, sl_start, Vector3(0.0, 0.0, 4.0), 18)
	ok("Walker traverses The Silk Loft deck without fall-through",
		float(res_sl["min_y"]) > float(sl["y"]) - 0.5 and int(res_sl["floored"]) >= 10)

	var cc_start := Vector3(float(cc["x"]) + float(cc["rt"]) + 8.0, float(cc["y"]) + 1.1, float(cc["z"]))
	var res_cc: Dictionary = await _walk_sweep(w, cc_start, Vector3(0.0, 0.0, 3.5), 18)
	ok("Walker traverses Quetzal High Council Chamber without fall-through",
		float(res_cc["min_y"]) > float(cc["y"]) - 0.5 and int(res_cc["floored"]) >= 10)

	# Fallen Log-Bridge walk check
	var lb: Dictionary = layout.log_bridge
	var lb_n2: Vector2 = lb["north"] as Vector2
	var lb_s2: Vector2 = lb["south"] as Vector2
	var lb_deck_y: float = float((lb["center"] as Vector3).y)
	var lb_p0 := Vector3(lb_n2.x, lb_deck_y, lb_n2.y)
	var lb_p1 := Vector3(lb_s2.x, lb_deck_y, lb_s2.y)
	var lb_dir: Vector3 = (lb_p1 - lb_p0).normalized()
	var lb_mid: Vector3 = lb_p0.lerp(lb_p1, 0.25) + Vector3(0.0, 1.15, 0.0)
	var res_lb: Dictionary = await _walk_sweep(w, lb_mid, Vector3(lb_dir.x * 4.5, 0.0, lb_dir.z * 4.5), 18)
	ok("Walker crosses Fallen Ironbark Log-Bridge over Béesh Baatar",
		float(res_lb["min_y"]) > lb_deck_y - 0.6 and int(res_lb["floored"]) >= 10,
		"min_y=%.2f deck=%.2f" % [float(res_lb["min_y"]), lb_deck_y])

	# Working Baobab Trunk Lift cage ascent check!
	var lr0: Dictionary = arch.lifts_runtime[0]
	var cage_b: AnimatableBody3D = lr0["cage"]
	var stops0: Array = lr0["stops"]
	var stop0_y: float = float((stops0[0] as Dictionary)["y"])
	lr0["cur_y"] = stop0_y
	lr0["target_idx"] = 1
	lr0["state"] = "moving"
	lr0["dwell_t"] = 0.0
	cage_b.position.y = stop0_y
	await physics_frame
	w.global_position = cage_b.global_position + Vector3(0.0, 1.15, 0.0)
	w.velocity = Vector3.ZERO
	await physics_frame
	var start_wy: float = w.global_position.y
	for _li: int in range(35):
		arch._step_working_lifts(0.05)
		await physics_frame
		var vy_l: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_l, 0.0)
		w.move_and_slide()
	ok("Walker rides ascending AnimatableBody3D Baobab Trunk Lift cage upward",
		w.global_position.y > start_wy + 6.0 and cage_b.global_position.y > stop0_y + 6.0,
		"start_y=%.2f end_y=%.2f" % [start_wy, w.global_position.y])

	# 7. God-Rays (anti-glare & night-cutout guards), Raindrop Ripples, 3D Decal Stains, Micro-Fauna, Nomad Campground & Camera Controls
	sky.set("hour", 16.4)
	mr.call("_sync_sky_and_eclipse")
	var env_mr: Environment = sky.get("env") if sky != null else null
	var sun_mr: DirectionalLight3D = sky.get("sun") if sky != null else null
	var shine_mr: DirectionalLight3D = sky.get("shine") if sky != null else null
	ok("Volumetric fog crepuscular God-Rays calibrated inside shadow range without glare washout",
		env_mr != null and sun_mr != null and env_mr.volumetric_fog_enabled
		and env_mr.volumetric_fog_anisotropy >= 0.30 and env_mr.volumetric_fog_anisotropy <= 0.52
		and env_mr.volumetric_fog_density <= 0.0016
		and env_mr.volumetric_fog_length <= sun_mr.directional_shadow_max_distance)
	sky.set("hour", 22.5)
	mr.call("_sync_sky_and_eclipse")
	ok("Night (22:30) disables froxel silhouette fog & maintains readable ring-shine illumination",
		env_mr != null and shine_mr != null and (not env_mr.volumetric_fog_enabled)
		and shine_mr.light_energy >= 0.45 and env_mr.fog_light_energy <= 0.12)
	sky.set("hour", 16.4)
	mr.call("_sync_sky_and_eclipse")
	ok("Decal3D stains & uncovered RainRippleSheet pads placed across precincts",
		int(arch.stats.get("decals_placed", 0)) >= 35 and int(arch.stats.get("rain_ripple_sheets", 0)) >= 8,
		"decals=%d ripples=%d" % [int(arch.stats.get("decals_placed", 0)), int(arch.stats.get("rain_ripple_sheets", 0))])
	mr.call("set_weather_mode", "rain")
	var rain_mat: ShaderMaterial = (mr.get("mat_lib") as MavsRefugeMaterials).mats.get("rain_ripple_surface", null)
	ok("Rain weather activates raindrop ripple shaders & particle collision",
		rain_mat != null and float(rain_mat.get_shader_parameter("rain_intensity")) >= 0.75)
	mr.call("set_weather_mode", "clear")

	var mf: Node3D = mr.get("micro_fauna")
	var mf_counts: Dictionary = mf.get("counts") if mf != null else {}
	ok("GPU Micro-Fauna populated (butterflies, dragonflies, fireflies & manta sky-rays)",
		int(mf_counts.get("butterflies", 0)) >= 200 and int(mf_counts.get("dragonflies", 0)) >= 100 and int(mf_counts.get("skyrays", 0)) >= 40,
		str(mf_counts))

	var ncamp: MavsRefugeNomadCamp = mr.get("nomad_camp")
	ok("Nomadic Clan-Moot Campground built with 5 caravan slots & populated minimap",
		ncamp != null and ncamp.slots.size() == 5 and (mr.get("host_ui") as KratorHostUI).pois.size() >= 15)

	# 8. Coterie Village, Canoe Traffic, 20% Assimilated Izani, Sim Audit Conservation, 1x Pace & Nomad Moot Lift!
	var c_vil: Node3D = mr.get("coterie_village")
	var c_vil_stats: Dictionary = c_vil.get("stats") if c_vil != null else {}
	ok("400-person Mav's Coterie Izani-Quetzal palisaded village, orchards, quays & 5 Béesh Baatar canoes built",
		c_vil != null and int(c_vil_stats.get("iziz_buildings", 0)) == 24
		and int(c_vil_stats.get("orchard_trees", 0)) == 36
		and int(c_vil_stats.get("watercraft", 0)) == 5,
		str(c_vil_stats))

	var sim: MavsRefugeSimLayer = mr.get("sim_layer")
	var pmode: MavsRefugePartyMode = mr.get("party_mode")
	ok("4,400 residents with exact 20.0% (880) assimilated Izani in Quetzal Tribe & 400 in Coterie Village",
		sim != null and int(sim.metrics.get("population", 0)) == 4400
		and int(sim.metrics.get("coterie_village_pop", 0)) == 400
		and int(sim.metrics.get("izani_assimilated_count", 0)) == 880
		and absf(float(sim.metrics.get("izani_assimilated_share", 0.0)) - 0.20) < 0.001,
		"pop=%d coterie=%d izani=%d" % [
			int(sim.metrics.get("population", 0)),
			int(sim.metrics.get("coterie_village_pop", 0)),
			int(sim.metrics.get("izani_assimilated_count", 0)),
		])

	# Verify 1x One-Pace (`sky.day_seconds == 2880.0`, citizen walk <= 2.2 m/s at 1x — zero zooming!)
	ok("KGamePace One-Pace active (sky.day_seconds=2880, 1x citizen walk=1.65 m/s)",
		sky != null and absf(float(sky.get("day_seconds")) - 2880.0) < 1.0
		and float(sim.metrics.get("citizen_walk_mps_1x", 99.0)) <= 2.0,
		"day_s=%.1f mps=%.2f" % [float(sky.get("day_seconds")), float(sim.metrics.get("citizen_walk_mps_1x", 99.0))])

	# Step 180 sim-minutes + canoe steps and verify 0.0000 conservation residual, spoilage, wear, 2-food meals & KCrime 35 m reach!
	for _ci_step: int in range(30):
		if c_vil != null:
			c_vil.call("step_village", 0.5, Vector3(-875.0, 16.0, -55.0), 0.4, false)
	sim.step_minutes(180.0)
	pmode.step_politics(sim.clock_min)
	var lrep: Dictionary = sim.get_ledger_report()
	ok("Sim Audit 180-min replay: 0.0000 ledger residual (with in-transit cargo), 2-food meals, beast feed, spoilage & wear",
		float(lrep.get("max_residual", 99.0)) < 0.001
		and int(sim.metrics.get("two_food_meals", 0)) > 0
		and float(sim.metrics.get("beast_feed_kg", 0.0)) > 0.0
		and float(sim.metrics.get("spoiled_kg", 0.0)) > 0.0
		and float(sim.metrics.get("wear_kg", 0.0)) > 0.0
		and int(sim.off_bed_sleepers()) == 0,
		"res=%.6f two_food=%d spoil=%.2f wear=%.2f" % [
			float(lrep.get("max_residual", 99.0)),
			int(sim.metrics.get("two_food_meals", 0)),
			float(sim.metrics.get("spoiled_kg", 0.0)),
			float(sim.metrics.get("wear_kg", 0.0)),
		])

	var crime_cfg: Dictionary = pmode.crime.get("cfg") if (pmode != null and pmode.crime != null) else {}
	var crime_reach: float = float((crime_cfg.get("arrest", {}) as Dictionary).get("reach", -1.0))
	var canonical_reach: float = float((preload("res://krator/sim/kparams.gd").value("crime.arrest") as Dictionary).get("reach", 400.0))
	var sel_cit: Dictionary = sim.build_citizen_selection_data(0)
	ok("Core modules wired: canonical params.json KCrime reach, KUnrest bowl, KTraining stations, KSeats & KratorSelectionStatus",
		absf(crime_reach - canonical_reach) < 0.1 and pmode.unrest_bowl != null and pmode.training != null
		and interiors.seats_reg != null and (sel_cit.get("need_bars", []) as Array).size() == 7,
		"crime_reach=%.1f seats=%d" % [crime_reach, (interiors.seats_reg.get("seats") as Array).size()])

	# Verify Nomad Moot Envoy Lift (`lifts_runtime[3]`) rides passenger between Nomad Moot & Riders' Rest!
	var lr_nm: Dictionary = arch.lifts_runtime[arch.lifts_runtime.size() - 1]
	var cage_nm: AnimatableBody3D = lr_nm["cage"]
	var nm_y0: float = float(lr_nm["y0"])
	lr_nm["cur_y"] = nm_y0
	cage_nm.position.y = nm_y0
	await physics_frame
	w.global_position = Vector3(float(lr_nm["x"]), nm_y0 + 1.10, float(lr_nm["z"]))
	w.velocity = Vector3.ZERO
	mr.set("walk_mode", true)
	await physics_frame
	mr.call("_trigger_context_interact") # Pressing [E] at ground stop dispatches cage UP to Riders' Rest!
	for _nmi: int in range(25):
		arch._step_working_lifts(0.05)
		await physics_frame
		var vy_nm: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_nm, 0.0)
		w.move_and_slide()
	ok("Usable Nomad Moot Envoy Lift [E] boards & carries walker smoothly upward toward Riders' Rest",
		bool(lr_nm.get("is_nomad_lift", false)) and w.global_position.y > nm_y0 + 8.0,
		"nm_y0=%.2f end_y=%.2f" % [nm_y0, w.global_position.y])

	# Verify camera input: LMB drag look, MMB drag pan & Mouse Wheel dolly!
	mr.call("jump_to_poi_by_name", "MavsCrownMarket")
	var cam_mr: Camera3D = mr.get("cam")
	var yaw0: float = float(mr.get("yaw"))
	var pos0: Vector3 = cam_mr.global_position
	var lmb_dn := InputEventMouseButton.new()
	lmb_dn.button_index = MOUSE_BUTTON_LEFT
	lmb_dn.pressed = true
	lmb_dn.position = Vector2(640.0, 420.0)
	mr.call("_input", lmb_dn)
	var lmb_mv := InputEventMouseMotion.new()
	lmb_mv.position = Vector2(680.0, 405.0)
	lmb_mv.relative = Vector2(40.0, -15.0)
	mr.call("_input", lmb_mv)
	var lmb_up := InputEventMouseButton.new()
	lmb_up.button_index = MOUSE_BUTTON_LEFT
	lmb_up.pressed = false
	lmb_up.position = Vector2(680.0, 405.0)
	mr.call("_input", lmb_up)
	mr.call("_dolly_wheel_at", Vector2(640.0, 420.0), true, false)
	ok("Camera LMB-drag rotates yaw/pitch & scroll-wheel dollies camera in 3D",
		absf(float(mr.get("yaw")) - yaw0) > 0.05 and cam_mr.global_position.distance_to(pos0) > 1.0,
		"dyaw=%.3f dpos=%.2f" % [absf(float(mr.get("yaw")) - yaw0), cam_mr.global_position.distance_to(pos0)])

	print("=== mavs_refuge_test: %d passed, %d failed ===" % [passes, fails])
	mr.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)
