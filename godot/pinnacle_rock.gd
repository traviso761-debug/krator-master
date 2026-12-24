extends "res://girder.gd"
## Godot-Native Pinnacle Rock (`Tsé-Íí'áh`, `res://pinnacle_rock.tscn`).
## Northern Beast Rider Confederacy Seat, 3-Tier Red Sandstone Mesa, Flyer Roost Capital & 18-Band War-Muster Hub
## (`staiytii0y`, Scale Model 5.1 `px = 1007, py = 686`, `-1,287.0 m` ASL, `1.879 atm`):
##   - Real-terrain Scale Model 5.1 horizon ridges from `res://data/pinnacle_rock/far.json` (`0` painted volcano,
##     Inner Wall rising to `+3.0°` ~60 km north!), ringed gas giant & solar eclipse
##   - 3-Tier Cross-Bedded Red Sandstone Mesa (`+250 m` Main Mesa w/ 7 Buttress Spurs & natural talus skirt,
##     `+305 m` Garden's Mesa w/ 16 Garden Pinnacles, `+415 m` Heart Mesa w/ 3 central spires to `+545 m`),
##     10 Rim Fins (`Wingclaw` N, `Quetzal` E, `Nightwing` W), Balanced Shrine Rock & Deep Root Sanctuary Cavern (`+232 m`)
##   - `4` Working Roofed & Guided-Counterweight Cliff/Garden Capstan Elevators (`[E]`), Great South Stair & `4` Fin Rope Bridges
##   - `3,000`-Resident Mesa & 6-Terrace Farm Town (`750` 4-kin households) + `4` Clearing Hamlets (`4 × 229 = 916` residents)
##     + Yuni Seep Lease IV + **`18` Embodied Seasonal Beast-Rider & Aerial Flyer Bands** (`[N]` Diplomacy & `[U]` War-Muster)
##   - `100%` `KSimNames` ethnic naming, `0.00000` conservation ledger, active work circuits, warm occupancy windows,
##     and playable ground & 3D flying mounts in both Host `[E]` and `F9` `KGameMode` Party Mode!

const PRPlanRef := preload("res://pinnacle_rock/pr_plan.gd")

const PRLayoutScript := preload("res://pinnacle_rock/pr_layout.gd")
const PRMaterialsScript := preload("res://pinnacle_rock/pr_materials.gd")
const PRInteriorsScript := preload("res://pinnacle_rock/pr_interiors.gd")
const PRTerrainScript := preload("res://pinnacle_rock/pr_terrain_trees.gd")
const PRArchScript := preload("res://pinnacle_rock/pr_arch_builder.gd")
const PRRuralScript := preload("res://pinnacle_rock/pr_hamlets_ranches.gd")
const PRFaunaScript := preload("res://pinnacle_rock/pr_fauna_stations.gd")
const PRSimScript := preload("res://pinnacle_rock/pr_sim_layer.gd")
const PRPartyScript := preload("res://pinnacle_rock/pr_party_mode.gd")
const PRNomadScript := preload("res://pinnacle_rock/pr_nomad_camp.gd")

const PR_LOAD_STEPS := [
	["layout", "3-tier sandstone mesa, 26 fins/spires, 6 terraces, 4 clearings & 3D nav", 1.2],
	["sky", "Real 5.1 Inner-Wall horizon, 1.88 atm sky, gas-giant & One-Pace clock", 1.5],
	["materials", "Cross-bedded Navajo sandstone, slickrock, Tajug lacquer & Tł'aai plaques", 1.8],
	["terrain", "South Spring stream, 5 water basins, 3 bridges & ecotone baobabs/giants", 5.0],
	["towers_town", "3-tier mesa, Deep Root cavern, 4 roofed lifts, Stair, Crown Hall & town", 12.0],
	["rural", "4 clearing hamlets (916 pop), 9 pasture kraals, Yuni seep & 10 hero rigs", 6.5],
	["sim", "3,916 citizens (3,000 town + 916 clearings), KSimNames & 0.00000 ledger", 7.5],
	["politics_party", "Confederacy Moot, 18 nomad/flyer bands [N/U], KCrime & F9 flying mounts", 4.5],
	["walker_ui", "Grounded walker, rain ripples, host toolbar & minimap", 1.5],
]


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	if _wants_load_screen():
		_load_staged_pr()
		return
	for st: Array in PR_LOAD_STEPS:
		_load_step(str(st[0]))
	loaded.emit()
	if _cli_perf_s > 0.0:
		_run_perf_benchmark()


func _load_staged_pr() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "Pinnacle Rock — Tsé-Íí'áh Northern Confederacy Seat"
	add_child(ls)
	ls.setup(PR_LOAD_STEPS)
	await get_tree().process_frame
	for i: int in range(PR_LOAD_STEPS.size()):
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0: int = Time.get_ticks_msec()
		_load_step(str((PR_LOAD_STEPS[i] as Array)[0]))
		ls.done(i, Time.get_ticks_msec() - t0)
	await get_tree().process_frame
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()


func _load_step(id: String) -> void:
	match id:
		"layout":
			layout = PRLayoutScript.new()
			layout.build_all()
			_setup_world_roots()
			world_root.name = "PinnacleRockWorld"
		"sky":
			_setup_sky()
		"materials":
			mat_lib = PRMaterialsScript.new()
			mat_lib.build_all(repo_root)
			interiors = PRInteriorsScript.new()
			interiors.load_catalog(repo_root)
		"terrain":
			terrain_trees = PRTerrainScript.new()
			terrain_trees.build_all(layout, mat_lib, terrain_root, water_root, trees_root, flora_root)
		"towers_town":
			arch_builder = PRArchScript.new()
			arch_builder.build_all(layout, mat_lib, interiors, towers_root, town_root, interiors_root)
			# the place's quest hooks (core/quest/hooks/pinnacle-rock.json), placed on the plan's ids
			var qroot := Node3D.new()
			qroot.name = "PinnacleQuestHooks"
			town_root.add_child(qroot)
			KQuestHooks.place_markers(qroot, KQuestHooks.load_site("pinnacle-rock"), Callable(layout, "quest_at"))
		"rural":
			fauna_stations = PRFaunaScript.new()
			fauna_stations.build_all(layout, fauna_root, stations_root)
			rural_builder = PRRuralScript.new()
			rural_builder.build_all(layout, mat_lib, interiors, fauna_stations, outskirts_root, fauna_root, interiors_root)
			interiors.commit_batches(interiors_root)
			micro_fauna = MicroFaunaScript.new()
			micro_fauna.name = "PinnacleMicroFauna"
			fauna_root.add_child(micro_fauna)
			micro_fauna.call("setup_hyperjungle_valley", layout)
		"sim":
			sim_layer = PRSimScript.new()
			sim_layer.name = "PinnacleSimLayer"
			sim_root.add_child(sim_layer)
			var immediate_spawns: bool = (not _batch_jobs.is_empty()) or (_shot_path != "") or (_cli_perf_s > 0.0) or _wants_load_screen()
			sim_layer.setup_simulation(layout, arch_builder, interiors, fauna_stations, mat_lib, sky.day, sky.hour, immediate_spawns)
		"politics_party":
			party_mode = PRPartyScript.new()
			party_mode.name = "PinnaclePartyMode"
			party_mode.terrain_trees = terrain_trees
			party_mode.arch_builder = arch_builder
			party_root.add_child(party_mode)
			party_mode.setup_all(layout, sim_layer, fauna_stations)
			nomad_camp = PRNomadScript.new()
			nomad_camp.name = "PinnacleEighteenBandMoot"
			outskirts_root.add_child(nomad_camp)
			nomad_camp.setup_all(layout, mat_lib, interiors, fauna_stations, sim_layer, party_mode, _cli_hide_ui)
		"walker_ui":
			_setup_walker_and_camera()
			_setup_weather()
			_register_pois()
			_setup_ui_and_game_mode()
			_apply_initial_view_and_cli()


func _setup_sky() -> void:
	sky_sets_town = true           # (as it was: it costs the town a sixth of its day at 1x, half at 5x. Without it the town makes and delivers more: the owner decides)
	super._setup_sky()
	sky.site_px = PRLayoutScript.PR_SITE_PX
	sky.pressure = PRLayoutScript.PR_PRESSURE_ATM
	if sky.preset is Dictionary:
		(sky.preset as Dictionary)["landmarks"] = []
	sky._constants()
	_bind_pinnacle_real_horizon_ridges()
	_sync_sky_and_eclipse()


func _bind_pinnacle_real_horizon_ridges() -> void:
	if sky == null or sky.mat == null or not FileAccess.file_exists("res://data/pinnacle_rock/far.json"):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/pinnacle_rock/far.json"))
	if not (doc is Dictionary) or not ((doc as Dictionary).get("ridges") is Array):
		return
	var ridges_in: Array = (doc as Dictionary)["ridges"]
	if ridges_in.is_empty():
		return
	var sorted_r: Array = ridges_in.duplicate()
	sorted_r.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("dist", 0.0)) > float(b.get("dist", 0.0)))
	var n_r: int = mini(4, sorted_r.size())
	var rid_img := Image.create(1024, 4, false, Image.FORMAT_RGBAF)
	var ridge_vecs := PackedVector4Array()
	var rock_cols := PackedVector3Array()
	var forest_cols := PackedVector3Array()
	var snow_cols := PackedVector3Array()

	for i: int in range(4):
		if i < n_r:
			var rd: Dictionary = sorted_r[i]
			var prof: Array = rd.get("profile", [])
			var plen: int = prof.size()
			if plen >= 16:
				for x: int in range(1024):
					var idx: int = (x * plen) / 1024
					var el: float = float(prof[idx])
					var el_prev: float = float(prof[(idx - 1 + plen) % plen])
					var el_next: float = float(prof[(idx + 1) % plen])
					rid_img.set_pixel(x, i, Color(el, (el_next - el_prev) * 0.5, 0.0, 1.0))
			ridge_vecs.append(Vector4(float(rd.get("dist", 25000.0)), 4400.0, 2200.0, 0.40))
		else:
			ridge_vecs.append(Vector4(50000.0, 4400.0, 2200.0, 0.40))
		rock_cols.append(Vector3(0.32, 0.19, 0.14))
		forest_cols.append(Vector3(0.065, 0.15, 0.065))
		snow_cols.append(Vector3(0.84, 0.86, 0.90))

	sky.mat.set_shader_parameter("uRidgeTex", ImageTexture.create_from_image(rid_img))
	sky.mat.set_shader_parameter("uRidgeN", n_r)
	sky.mat.set_shader_parameter("uRidge", ridge_vecs)
	sky.mat.set_shader_parameter("uRidgeRock", rock_cols)
	sky.mat.set_shader_parameter("uRidgeForest", forest_cols)
	sky.mat.set_shader_parameter("uRidgeSnow", snow_cols)


func height_at(x: float, z: float) -> float:
	if layout != null and float(layout.call("mesa_norm_r", x, z)) <= 0.99:
		return float(layout.call("mesa_surface_y", x, z))
	if terrain_trees != null and layout != null:
		return float(terrain_trees.call("height_at", layout, x, z))
	if layout != null:
		return float(layout.call("terrain_h", x, z))
	return 28.0


func _setup_walker_and_camera() -> void:
	super._setup_walker_and_camera()
	walker.name = "PinnacleWalker"
	walker.position = Vector3(0.0, 251.05, -320.0)   # the hall's square (PRT.plan: the hall at 0, -358)


func _register_pois() -> void:
	# the viewpoints on the station's plan (pr_plan.gd): the hall's square, the Garden, the precinct, the lifts, the Stair's
	# fair, the farms and the bands' grounds, seated where this world draws them
	var cav: Dictionary = layout.get("deep_root_cavern")
	var cav_c: Vector3 = cav["center"]
	var cav_u := Vector3((cav["u"] as Vector2).x, 0.0, (cav["u"] as Vector2).y)
	var cav_door: Vector3 = cav["portal_pos"]
	var cav_dn := Vector3((cav["door_n"] as Vector2).x, 0.0, (cav["door_n"] as Vector2).y)
	var fair: Vector3 = (layout.get("fair_ground") as Dictionary)["pos"]
	var lift_s: Dictionary = (layout.get("lifts") as Array)[(layout.get("lifts") as Array).size() - 1]
	var lsp := Vector3(float(lift_s["x"]), float(lift_s["y0"]), float(lift_s["z"]))
	var hall: Dictionary = layout.get("assembly_hall")
	var hall_p := Vector3(float(hall["x"]), 250.0, float(hall["z"]))
	var garden_w: Array = ((PRPlanRef.plan()["garden"] as Dictionary)["ways"] as Array)[0]["pts"]
	var gw := Vector3(float(garden_w[0][0]), 306.05, float(garden_w[0][1]))
	var farm_p := Vector3(-330.0, height_at(-330.0, 780.0), 780.0)
	poi_list = [
		{
			"id": "Overview",
			"label": "Tsé-Íí'áh Overview — 3-Tier Red Sandstone Mesa, Spires, Farms & Bands",
			"kind": "overlook",
			"eye": Vector3(-760.0, 460.0, 1050.0),
			"target": Vector3(0.0, 230.0, 120.0),
			"walk": false,
		},
		{
			"id": "CrownTajugMarket",
			"label": "The Crown (+250 m) — Confederacy Tajug Hall & Market Plaza",
			"kind": "place",
			"eye": hall_p + Vector3(-46.0, 22.0, 52.0),
			"target": hall_p + Vector3(0.0, 12.0, 0.0),
			"walk": false,
			"walk_pos": hall_p + Vector3(0.0, 1.05, 30.0),
		},
		{
			"id": "GardenMesaAndHeart",
			"label": "Garden's Mesa (+305 m), Great-Houses & The Heart Spires",
			"kind": "place",
			"eye": Vector3(-230.0, 360.0, 230.0),
			"target": Vector3(0.0, 335.0, 10.0),
			"walk": false,
			"walk_pos": gw,
		},
		{
			"id": "DeepRootCavern",
			"label": "The Deep Root Sanctuary — 12 Standing Stones & Subterranean Hall (+232 m)",
			"kind": "place",
			"eye": cav_c - cav_u * 17.0 + Vector3(0.0, 6.5, 0.0),
			"target": cav_c + cav_u * 18.0 + Vector3(0.0, 3.0, 0.0),
			"walk": false,
			"walk_pos": cav_c + Vector3(0.0, 1.05, 0.0),
		},
		{
			"id": "DeepRootDoor",
			"label": "The Deep Root's Door — the Carved Face in the Garden's Mesa",
			"kind": "place",
			"eye": cav_door + cav_dn * 34.0 + Vector3(0.0, 9.0, 0.0),
			"target": cav_door + Vector3(0.0, 6.0, 0.0),
			"walk": false,
			"walk_pos": cav_door + cav_dn * 6.0 + Vector3(0.0, 1.05, 0.0),
		},
		{
			"id": "SouthCapstanLift",
			"label": "Working Cliff Capstan Lift [E] — Roofed Cage, Counterweight Rails & Cables",
			"kind": "place",
			"eye": lsp + Vector3(-34.0, 90.0, 40.0),
			"target": lsp + Vector3(0.0, 80.0, -10.0),
			"walk": false,
			"walk_pos": lsp + Vector3(6.0, 1.05, 6.0),
		},
		{
			"id": "GreatSouthStair",
			"label": "The Great South Stair & Fair Ground Caravan Market",
			"kind": "place",
			"eye": fair + Vector3(-140.0, 120.0, 130.0),
			"target": Vector3(0.0, 150.0, 600.0),
			"walk": false,
			"walk_pos": fair + Vector3(0.0, 1.05, 0.0),
		},
		{
			"id": "QuetzalEastFinRoosts",
			"label": "Quetzal East Rim Fins — Flyer Roost Rings & Catenary Rope Bridges",
			"kind": "place",
			"eye": Vector3(420.0, 330.0, 70.0),
			"target": Vector3(310.0, 300.0, -20.0),
			"walk": false,
			"walk_pos": Vector3(250.0, 251.05, 0.0),
		},
		{
			"id": "FloorFarmTerraces",
			"label": "The Palisaded Farm Ring — Six Terraces of Fields, Orchards & Paddies",
			"kind": "place",
			"eye": farm_p + Vector3(-120.0, 70.0, 160.0),
			"target": farm_p,
			"walk": false,
			"walk_pos": farm_p + Vector3(0.0, 1.05, 0.0),
		},
		{
			"id": "ThreehornClearingHamlet",
			"label": "Threehorn West Clearing Hamlet (229 pop) & Active Farmers",
			"kind": "place",
			"eye": Vector3(-1010.0, 46.0, -268.0),
			"target": Vector3(-1060.0, 29.5, -320.0),
			"walk": false,
			"walk_pos": Vector3(-1060.0, height_at(-1060.0, -305.0) + 1.05, -305.0),
		},
		{
			"id": "EighteenBandMoot",
			"label": "18-Band Beast-Rider & Sky-Wing Moot [N / U War-Muster]",
			"kind": "camp",
			"eye": Vector3(-1150.0, height_at(-1230.0, 200.0) + 40.0, 290.0),
			"target": Vector3(-1230.0, height_at(-1230.0, 200.0) + 3.0, 200.0),
			"walk": false,
			"walk_pos": Vector3(-1200.0, height_at(-1200.0, 230.0) + 1.05, 230.0),
		},
	]


func _setup_ui_and_game_mode() -> void:
	super._setup_ui_and_game_mode()
	if host_ui != null and host_ui.minimap_title != null:
		KratorLore.attach(host_ui.minimap_title, "Pinnacle Rock")
	if polity_hud != null and party_mode != null:
		polity_hud.setup(party_mode.polities, "pinnacle_rock", not _cli_hide_ui)


func _populate_minimap() -> void:
	if host_ui == null or host_ui.minimap == null or layout == null:
		return
	var mm: KratorMinimap = host_ui.minimap
	mm.set_frame(-1220.0, 1020.0, -1180.0, 1340.0)
	var mid_wl: float = layout.river_level(layout.river_len * 0.5)
	mm.build_relief_from_callable(func(x: float, z: float) -> float: return height_at(x, z), mid_wl, 96, true)
	for i: int in range(0, layout.river_pts.size() - 2, 2):
		mm.add_strip(layout.river_pts[i], layout.river_pts[i + 2], 12.0, {"tag": "water", "name": "West Pasture Brook", "y": 0.2})
	for tr_g: Dictionary in layout.ground_trails:
		var pts_g: Array = tr_g["pts"]
		for k_t: int in range(pts_g.size() - 1):
			mm.add_strip(pts_g[k_t] as Vector2, pts_g[k_t + 1] as Vector2, 8.0, {"tag": "road", "name": str(tr_g["id"]), "y": 0.5})
	mm.add_disc(0.0, 0.0, 480.0, {"tag": "site", "name": "Tsé-Íí'áh 3-Tier Mesa Town (3,000 pop)", "y": 6.0})
	mm.add_label(0.0, -40.0, "Tsé-Íí'áh (3,000)")
	for hm: Dictionary in layout.hamlets:
		var hp: Vector3 = hm["pos"]
		mm.add_disc(hp.x, hp.z, 52.0, {"tag": "site", "name": str(hm["name"]), "y": 5.0})
		mm.add_label(hp.x, hp.z, str(hm["name"]).split(" ")[0])
	for nb_v: Variant in layout.get("nomad_berths"):
		var nb: Dictionary = nb_v
		if str(nb["tier"]) == "lower":
			var nbp: Vector3 = nb["pos"]
			mm.add_disc(nbp.x, nbp.z, 34.0, {"tag": "building", "name": str(nb["name"]), "y": 4.2})
	if host_ui.minimap_title != null:
		host_ui.minimap_title.text = "MAP — PINNACLE ROCK (TSÉ-ÍÍ'ÁH)"


func _update_dev_hud_and_prompts(viewer_pos: Vector3) -> void:
	super._update_dev_hud_and_prompts(viewer_pos)
	if host_ui != null and not _cli_hide_ui:
		host_ui.sync_standalone_state("PINNACLE ROCK · TSÉ-ÍÍ'ÁH (-1,287 m · 1.88 atm)", sky.hour, clock_rate, sdfgi_on, has_pin)
		var gy: float = height_at(cam.global_position.x, cam.global_position.z)
		var cam_asl: float = PRLayoutScript.PR_ELEV_ASL + cam.global_position.y
		var wm_s: String = " | 18-BAND WAR-MUSTER" if (nomad_camp != null and bool(nomad_camp.get("war_muster_active"))) else ""
		var extra_s: String = "ASL: %.1f m (srf %+.1f m)%s | Town 3,000 + Clearings 916 = %d (+ 18 Bands)" % [
			cam_asl, gy, wm_s, int(sim_layer.metrics.get("population", 3916)) if sim_layer != null else 3916
		]
		host_ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, gy, pin_pos if has_pin else null, extra_s)


func _apply_batch_job(job: Dictionary) -> void:
	super._apply_batch_job(job)
	if bool(job.get("pr_flyer_camp_shot", false)) and nomad_camp != null:
		var c_slots: Array = nomad_camp.get("slots")
		if c_slots.size() >= 3:
			var fs0: Dictionary = c_slots[0] # Wingclaw Host Sky-Wing (`+250 m`)
			var fs1: Dictionary = c_slots[1] # Quetzal Sovereign Sky-Wing (`+250 m`)
			nomad_camp.call("_set_slot_state", fs0, "claiming_setup")
			fs0["progress"] = 0.68
			nomad_camp.call("_sync_slot_visibility", fs0)
			nomad_camp.call("_set_slot_state", fs1, "arriving")
			fs1["progress"] = 0.94
			nomad_camp.call("_sync_slot_visibility", fs1)
			var bay1: Vector3 = fs1["hangar_bay_pos"] as Vector3
			nomad_camp.call("step_camp_visual", 0.05, bay1)
			_pose_camera_look(bay1 + Vector3(-18.0, 8.5, -24.0), bay1 + Vector3(8.0, 5.5, 4.0))
			if sim_layer != null and sim_layer.crowd != null:
				sim_layer.crowd.flush_spawns()
				sim_layer._update_crowd_embodiment(0.05, cam.global_position, true)
	if bool(job.get("pr_fly_host_mount", false)) and fauna_stations != null:
		for mb_b: Dictionary in (fauna_stations.get("mountable_beasts") as Array):
			if bool(mb_b.get("flying", false)):
				mount_host_beast(mb_b)
				walker.global_position = Vector3(-165.0, 338.0, -295.0)
				yaw = -2.45
				pitch = -0.16
				tp_dist = 9.5
				_mount_flying = true
				for _sfi: int in range(8):
					step_host_flight(0.04, 1.0, 0.35, 0.22)
				_update_dev_camera(0.04)
				break


func game_towns() -> Array[Dictionary]:
	if layout == null:
		return []
	var out: Array[Dictionary] = [{"id": "pinnacle_rock_town", "name": "Tsé-Íí'áh Mesa Town", "pos": Vector3(0.0, 250.0, -268.0)}]
	for hm: Dictionary in layout.hamlets:
		out.append({"id": str(hm["id"]), "name": str(hm["name"]), "pos": hm["pos"]})
	return out
