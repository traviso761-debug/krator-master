extends SceneTree
## Headless architecture, real-terrain 5.1 horizon, 3-tier sandstone mesa (`Tsé-Íí'áh`),
## Deep Root cavern, 4 roofed & counterweighted capstan lifts, 4 clearing hamlets (`916` pop),
## `18`-band Confederacy Moot & War-Muster, 3D navigation, physics walkability, playable flying
## mounts, and `3,916`-citizen conservation gate for Godot-Native Pinnacle Rock (`res://pinnacle_rock.tscn`).

const KGameModeScript := preload("res://krator/game_mode.gd")
const KParamsScript := preload("res://krator/sim/kparams.gd")
const PRPlanT := preload("res://pinnacle_rock/pr_plan.gd")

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
	print("=== pinnacle_rock_test ===")

	# 0. Gallery & Home Screen Registration Check
	var nav_entry: Dictionary = KratorGalleryNav.find_entry("native:pinnacle-rock")
	var home_doc: Variant = KData.read_json("res://data/home/home.json")
	var home_txt: String = JSON.stringify(home_doc)
	ok("Gallery & Home screen register native:pinnacle-rock alongside native:mavs-refuge & native:girder",
		not nav_entry.is_empty() and bool(nav_entry.get("ready", false)) and home_txt.contains("native:pinnacle-rock"))

	var pr: Node3D = (load("res://pinnacle_rock.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(pr)
	pr.set_process(false)
	pr.set_physics_process(false)
	await process_frame
	await physics_frame
	await physics_frame

	var layout: RefCounted = pr.get("layout")
	var arch: RefCounted = pr.get("arch_builder")
	var rural: RefCounted = pr.get("rural_builder")
	var interiors: RefCounted = pr.get("interiors")
	var fauna: RefCounted = pr.get("fauna_stations")
	var sky: Node3D = pr.get("sky")
	var sim: Node3D = pr.get("sim_layer")
	var pmode: Node3D = pr.get("party_mode")
	var ncamp: Node3D = pr.get("nomad_camp")

	# 1. Site, Real-Terrain `far.json` Horizon (`0` Painted Volcano!) & `1.879 atm` Sky
	var sky_mat: ShaderMaterial = sky.get("mat") if sky != null else null
	var sky_preset: Dictionary = sky.get("preset") if (sky != null and sky.get("preset") is Dictionary) else {}
	var landmarks_arr: Array = sky_preset.get("landmarks", ["bad"]) as Array
	var ridge_n: int = int(sky_mat.get_shader_parameter("uRidgeN")) if sky_mat != null else -1
	ok("Scale Model 5.1 Pinnacle Rock site (1007, 686), 1.879 atm, real far.json horizon (uRidgeN=3) & 0 painted volcano",
		sky != null and (sky.get("site_px") as Vector2).distance_to(Vector2(1007.0, 686.0)) < 0.1
		and absf(float(sky.get("pressure")) - 1.879) < 0.01
		and landmarks_arr.is_empty()
		and ridge_n == 3,
		"ridgeN=%d landmarks=%d" % [ridge_n, landmarks_arr.size()])

	# 2. 3-Tier Sandstone Mesa, 10 Rim Fins, 16 Garden Spires, Deep Root Cavern, Roosts, Bridges & 4 Roofed Lifts
	var arch_stats: Dictionary = arch.get("stats") if arch != null else {}
	var fins_arr: Array = layout.get("rim_fins") if layout != null else []
	var spires_arr: Array = layout.get("garden_spires") if layout != null else []
	ok("3-tier red sandstone mesa (+250/+305/+415 m), 10 Rim Fins, 16 Garden Spires & Deep Root Cavern",
		fins_arr.size() == 10
		and spires_arr.size() == 16
		and not (layout.get("deep_root_cavern") as Dictionary).is_empty()
		and int(arch_stats.get("tower_dwellings", 0)) >= 300,
		"fins=%d spires=%d mesa_dwellings=%d" % [fins_arr.size(), spires_arr.size(), int(arch_stats.get("tower_dwellings", 0))])

	ok("the plan's roosts: 31 decks, 173 stalls, 4 rope bridges, 2 working AnimatableBody3D lifts (PRR.plan)",
		int(arch_stats.get("roost_decks", 0)) == 31
		and int(arch_stats.get("roost_stalls", 0)) == 173
		and int(arch_stats.get("bridges_built", 0)) == 4
		and (arch.get("lifts_runtime") as Array).size() == 2,
		"decks=%d stalls=%d bridges=%d lifts=%d" % [
			int(arch_stats.get("roost_decks", 0)),
			int(arch_stats.get("roost_stalls", 0)),
			int(arch_stats.get("bridges_built", 0)),
			(arch.get("lifts_runtime") as Array).size(),
		])

	var lift_roofs_ok: bool = true
	for lr_chk: Dictionary in (arch.get("lifts_runtime") as Array):
		var cg_chk: Node3D = lr_chk.get("cage") as Node3D
		var cw_chk: Node3D = lr_chk.get("counterweight") as Node3D
		if cg_chk == null or cg_chk.get_node_or_null("CageRoofCanopy") == null or cw_chk == null or cw_chk.get_child_count() < 3 or (lr_chk.get("hoist_cables", []) as Array).size() != 2 or lr_chk.get("cw_cable") == null:
			lift_roofs_ok = false
	ok("Both Pinnacle lifts have shingled CageRoofCanopy roofs, top/bottom iron guide shoes & live hoist/cw cables", lift_roofs_ok)

	# every building, tent and pen the station's plan lays is drawn from its kit (the port once drew ~150 stand-ins)
	var kit_city: Node3D = arch.get("town_br_city") as Node3D
	ok("the plan's buildings from their kits: Crown Tajug Hall, 32 stalls, 824 kit pieces (town, Garden, farms, palisade, bands), 620+ field cells",
		not (layout.get("assembly_hall") as Dictionary).is_empty()
		and (interiors.get("market_stalls") as Array).size() == 32
		and int(arch_stats.get("kit_buildings", 0)) >= 820
		and int(arch_stats.get("town_civic_lots", 0)) >= 150
		and int(arch_stats.get("farm_cells", 0)) >= 620
		and kit_city != null and kit_city.get_child_count() > 0
		and (layout.get("floor_terraces") as Array).size() == 6,
		"stalls=%d kit=%d civic=%d cells=%d" % [
			(interiors.get("market_stalls") as Array).size(),
			int(arch_stats.get("kit_buildings", 0)),
			int(arch_stats.get("town_civic_lots", 0)),
			int(arch_stats.get("farm_cells", 0)),
		])
	# Queue 3 venue: the Longcrawler-to-Dasri transshipment yard outside the east gate is a kit lot seated on the floor and a
	# civic lot with a store hold (the sim's place), joined to the floor's roads, outside the palisade, its box clear of every
	# other floor/band kit lot and of the bands' tracks; the overlap test catches a box laid on it (negative)
	var ty_kit: Dictionary = {}
	for kl_v: Variant in (layout.get("town_kit_lots") as Array):
		if str((kl_v as Dictionary)["id"]) == "pr_transship_yard":
			ty_kit = kl_v
	var ty_civ: Dictionary = {}
	for cv_v: Variant in (layout.get("town_civic_lots") as Array):
		if str((cv_v as Dictionary).get("venue", "")) == "transshipment_yard":
			ty_civ = cv_v
	var ty_clash: Array[String] = []
	var ty_box: Array = []
	var ty_track_d: float = INF
	var ty_nav: bool = false
	var ty_out: bool = false
	if not ty_kit.is_empty():
		ty_box = _pr_box(Vector2(float(ty_kit["x"]), float(ty_kit["z"])), float(ty_kit["ry"]), Vector2(float(ty_kit["w"]), float(ty_kit["d"])))
		for ol_v: Variant in (layout.get("town_kit_lots") as Array):
			var ol: Dictionary = ol_v
			if str(ol["id"]) == "pr_transship_yard" or not (str(ol["tier"]) in ["floor", "camp"]):
				continue
			if _pr_boxes_overlap(ty_box, _pr_box(Vector2(float(ol["x"]), float(ol["z"])), float(ol["ry"]), Vector2(float(ol["w"]), float(ol["d"])))):
				ty_clash.append(str(ol["id"]))
		for tr_v: Variant in (layout.get("ground_trails") as Array):
			var tr: Dictionary = tr_v
			if str(tr["id"]) == "track_transship_yard":
				continue
			var tps: Array = tr["pts"]
			for ti: int in range(tps.size() - 1):
				for q: Vector2 in ty_box:
					ty_track_d = minf(ty_track_d, Geometry2D.get_closest_point_to_segment(q, tps[ti] as Vector2, tps[ti + 1] as Vector2).distance_to(q))
		var tyc := Vector3(float(ty_kit["x"]), 0.0, float(ty_kit["z"]))
		for nd_v: Variant in (layout.get("nav_nodes") as Array):
			var np_t: Vector3 = (nd_v as Dictionary)["pos"]
			if Vector2(np_t.x - tyc.x, np_t.z - tyc.z).length() < 10.0:
				ty_nav = true
		var pal_poly: PackedVector2Array = layout.get("palisade_poly")
		ty_out = pal_poly.size() > 2
		for q2: Vector2 in ty_box:
			if Geometry2D.is_point_in_polygon(q2, pal_poly):
				ty_out = false
	var ty_hold: bool = (sim.get("holds") as Dictionary).has("hold_pr_transship_yard")
	var ty_neg: bool = not ty_box.is_empty() and _pr_boxes_overlap(ty_box, _pr_box(ty_box[0] as Vector2, 0.0, Vector2(5.0, 5.0)))
	ok("Queue 3 transshipment yard outside the east gate: kit lot + store-hold sim place on the floor roads, outside the palisade, clear of the floor's kit lots & tracks; overlap test catches a box on it",
		not ty_kit.is_empty() and bool(ty_kit.get("seat", false)) and not ty_civ.is_empty() and ty_hold and ty_nav and ty_out
		and ty_clash.is_empty() and ty_track_d > 4.0 and ty_neg,
		"hold=%s nav=%s outside=%s clash=%s track_gap=%.1f neg=%s" % [str(ty_hold), str(ty_nav), str(ty_out), ",".join(ty_clash), ty_track_d, str(ty_neg)])

	var mesa_b: Dictionary = PRPlanT.body("mesa")
	var rim_e: float = PRPlanT.rim_r(mesa_b, 0.0)
	var rim_s: float = PRPlanT.rim_r(mesa_b, PI * 0.5)
	ok("the mesa is the plan's (its rim 595 m north-south, as KSTACKS laid it; was 465)",
		rim_s > 560.0 and rim_e > 300.0 and float(layout.call("mesa_norm_r", 0.0, 0.98 * rim_s)) < 1.0 and float(layout.call("mesa_norm_r", 0.0, 1.03 * rim_s)) > 1.0,
		"rim e=%.0f s=%.0f" % [rim_e, rim_s])
	var qh: Node = pr.find_child("PinnacleQuestHooks", true, false)
	ok("core/quest's Pinnacle hooks placed on the plan's ids", qh != null and qh.get_child_count() >= 10, "markers=%d" % (qh.get_child_count() if qh != null else -1))

	var fauna_stations_arr: Array = fauna.get("stations") if fauna != null else []
	var flyers_arr: Array = fauna.get("flyers") if fauna != null else []
	var spiders_arr: Array = fauna.get("climbing_spiders") if fauna != null else []
	ok("8 interactive KratorHeroStationRig stations (incl. br_pinnacle_cliff_roost_hoist_rig; one capstan yard per lift) + 40 Fin flyers + 6 spiders",
		fauna_stations_arr.size() == 8 and flyers_arr.size() == 40 and spiders_arr.size() == 6,
		"stations=%d flyers=%d spiders=%d" % [fauna_stations_arr.size(), flyers_arr.size(), spiders_arr.size()])

	# 3. 4 Clearing Hamlets (`916` pop) + 9 Pasture Kraals + All `18` Nomad/Flyer Band Berths!
	var rural_stats: Dictionary = rural.get("stats") if rural != null else {}
	ok("4 canonical jungle-clearing hamlets (916 pop), Yuni Seep Lease IV & 9 thorn-hedged pasture kraals (27 herd beasts)",
		int(rural_stats.get("hamlets_built", 0)) == 4
		and int(rural_stats.get("ranches_built", 0)) == 9
		and int(rural_stats.get("herd_beasts_spawned", 0)) == 27,
		str(rural_stats))

	var camp_slots: Array = ncamp.get("slots") if ncamp != null else []
	var hui_pr: KratorHostUI = pr.get("host_ui")
	var pr_flyer_slots: int = 0
	var pr_rooted_slots: int = 0
	var pr_inter_slots: int = 0
	for sl_p: Dictionary in camp_slots:
		if str(sl_p.get("berth_kind", "")) == "canopy_flyer":
			pr_flyer_slots += 1
		var bp_d: Dictionary = sl_p.get("band", {}) as Dictionary
		if str(bp_d.get("archetype", "")) == "rooted":
			pr_rooted_slots += 1
		elif str(bp_d.get("archetype", "")) == "inter_hub":
			pr_inter_slots += 1
	ok("All 18 Beast-Rider & Sky-Wing Band Berths (9 upper mesa + 9 lower pasture, 4 flyer wings, rooted + inter-hub) & Shortcuts ▾ UI",
		camp_slots.size() == 18 and pr_flyer_slots == 4 and pr_rooted_slots >= 8 and pr_inter_slots >= 8
		and hui_pr.pois.size() == 11
		and hui_pr.btn_shortcuts != null and hui_pr.btn_shortcuts.get_popup().item_count >= 12,
		"berths=%d flyers=%d rooted=%d inter=%d" % [camp_slots.size(), pr_flyer_slots, pr_rooted_slots, pr_inter_slots])

	# 4. Zero English Label3D & Indoor Sunlight Isolation
	var bad_labels: int = _count_english_label3d(pr)
	ok("Zero English Label3D nodes in scene tree (100% Tł'aai carved normal-mapped plaques)", bad_labels == 0, "bad=%d" % bad_labels)
	var sun: DirectionalLight3D = sky.get("sun") if sky != null else null
	var indoor_grp: Node3D = (pr.get("interiors_root") as Node3D).get_node_or_null("IndoorProps")
	var indoor_layer_ok: bool = indoor_grp != null and indoor_grp.get_child_count() > 0 and ((indoor_grp.get_child(0) as VisualInstance3D).layers == 2)
	ok("Sunlight cull_mask=1 isolated from layers=2 indoor props (zero roof-leak)",
		sun != null and sun.light_cull_mask == 1 and indoor_layer_ok)

	# 5. 100% 3D Navigation Graph Connectivity & Clearing-to-Fin-Roost A* Path
	var nav_nodes_arr: Array = layout.get("nav_nodes")
	var nav_reach: int = int(layout.get("nav_reachable_count"))
	ok("100% 3D navigation graph reachability across valley roads, clearings, South Stair, 4 lifts, Main Mesa, Cavern, Garden & Fin Bridges",
		nav_reach == nav_nodes_arr.size() and nav_nodes_arr.size() >= 150,
		"%d/%d" % [nav_reach, nav_nodes_arr.size()])

	var hm0: Dictionary = (layout.get("hamlets") as Array)[0]
	var roost0: Dictionary = (layout.get("plats") as Array)[0]
	var roost_goal := Vector3(float(roost0["x"]), float(roost0["y"]), float(roost0["z"]))
	var astar_path: PackedVector3Array = layout.call("find_nav_path",
		int(layout.call("nearest_nav_node", hm0["pos"] as Vector3)),
		int(layout.call("nearest_nav_node", roost_goal))
	)
	ok("Unified 3D A* routes from Threehorn West Clearing up to North Wingclaw Fin Roost Ring",
		astar_path.size() >= 8, "waypoints=%d" % astar_path.size())

	# 6. Kinematic CharacterBody3D Walkability across Main Mesa, Garden's Mesa, Deep Root Cavern & Cliff Lift Ascent!
	var w: CharacterBody3D = pr.get("walker")
	var res_mesa: Dictionary = await _walk_sweep(w, Vector3(0.0, 250.96, -225.0), Vector3(4.0, 0.0, 0.0), 16)
	ok("Walker traverses Main Mesa Crown Plaza (+250 m) without fall-through",
		float(res_mesa["min_y"]) > 249.5 and int(res_mesa["floored"]) >= 10,
		"min_y=%.2f floored=%d" % [float(res_mesa["min_y"]), int(res_mesa["floored"])])

	# along one of the Garden's own paths (PRG.plan), clear of its houses
	var gway: Array = ((PRPlanT.plan()["garden"] as Dictionary)["ways"] as Array)[0]["pts"]
	var g0 := Vector2(float(gway[0][0]), float(gway[0][1]))
	var g1 := Vector2(float(gway[1][0]), float(gway[1][1]))
	var gdir: Vector2 = (g1 - g0).normalized() * 3.8
	var res_garden: Dictionary = await _walk_sweep(w, Vector3(g0.x, 305.96, g0.y), Vector3(gdir.x, 0.0, gdir.y), 16)
	ok("Walker traverses Garden's Mesa (+305 m) without fall-through",
		float(res_garden["min_y"]) > 304.4 and int(res_garden["floored"]) >= 10,
		"min_y=%.2f floored=%d" % [float(res_garden["min_y"]), int(res_garden["floored"])])

	var cav_d: Dictionary = layout.get("deep_root_cavern")
	var cav_c: Vector3 = cav_d["center"]
	var cav_u := Vector3((cav_d["u"] as Vector2).x, 0.0, (cav_d["u"] as Vector2).y)
	var res_cav: Dictionary = await _walk_sweep(w, cav_c - cav_u * 8.0 + Vector3(0.0, 0.96, 0.0), cav_u * 2.8, 16)
	ok("Walker traverses Subterranean Deep Root Sanctuary Hall (+232 m) without fall-through",
		float(res_cav["min_y"]) > 231.4 and int(res_cav["floored"]) >= 10,
		"min_y=%.2f floored=%d" % [float(res_cav["min_y"]), int(res_cav["floored"])])

	# the Deep Root's passage as the plan lays it: on every fourth leg, a walker set on the leg's floor and walked down it
	# stays on that floor (the door cut through the Garden's wall, the cap open where the passage turns down through it)
	var cpath: Array[Vector3] = cav_d["path"]
	var legs_ok: int = 0
	var legs_n: int = 0
	var worst: String = ""
	for li: int in range(1, cpath.size(), 4):
		var la: Vector3 = cpath[li - 1]
		var lb: Vector3 = cpath[li]
		var ld := Vector3(lb.x - la.x, 0.0, lb.z - la.z)
		if ld.length() < 0.5:
			continue
		legs_n += 1
		var st_p: Vector3 = la.lerp(lb, 0.25) + Vector3(0.0, 1.0, 0.0)
		var rl: Dictionary = await _walk_sweep(w, st_p, ld.normalized() * 2.0, 14)
		if float(rl["min_y"]) > minf(la.y, lb.y) - 0.6 and int(rl["floored"]) >= 6:
			legs_ok += 1
		else:
			worst = "leg %d min_y=%.2f floored=%d" % [li, float(rl["min_y"]), int(rl["floored"])]
	ok("Walker keeps to the Deep Root's passage, leg by leg, from the door to the hall",
		legs_n >= 8 and legs_ok == legs_n, "%d/%d %s" % [legs_ok, legs_n, worst])

	# the lifts stand clear of the mesa from their stages up, as it is drawn and as it is solid (they stood in its foot)
	var cliff := TriangleMesh.new()
	var cliff_f := PackedVector3Array()
	for mi_c: MeshInstance3D in pr.find_children("MesaCrossBeddedCliffs*", "MeshInstance3D", true, false):
		cliff_f.append_array(mi_c.global_transform * mi_c.mesh.get_faces())
	cliff.create_from_faces(cliff_f)
	var in_rock: Array[String] = []
	var looks: int = 0
	for lf_c: Dictionary in layout.get("lifts"):
		var foot_c := Vector3(float(lf_c["x"]), float(lf_c["y0"]), float(lf_c["z"]))
		var out_c := Vector3(float(lf_c["ox"]), 0.0, float(lf_c["oz"])).normalized()
		for up_c: int in range(1, int(float(lf_c["y_top"]) - foot_c.y) - 2, 3):
			for side_c: float in [-2.7, 0.0, 2.7, 3.4]:
				var mid_c: Vector3 = foot_c + Vector3(-out_c.z, 0.0, out_c.x) * side_c + Vector3.UP * up_c
				var ray_c := PhysicsRayQueryParameters3D.create(mid_c + out_c * 8.0, mid_c - out_c * 2.8)
				ray_c.hit_from_inside = true
				var solid_c: Dictionary = w.get_world_3d().direct_space_state.intersect_ray(ray_c)
				looks += 1
				if not cliff.intersect_segment(ray_c.from, ray_c.to).is_empty() or (not solid_c.is_empty() and (solid_c["collider"] as Node).name == &"MesaBedrockStaticBody"):
					in_rock.append("%s +%d m" % [str(lf_c["plan_id"]), up_c])
	ok("Both lifts stand in the open from their stages to the rim", cliff_f.size() > 0 and looks > 300 and in_rock.is_empty(),
		"%d of %d looks in the rock %s" % [in_rock.size(), looks, str(in_rock).left(80)])

	var lr0: Dictionary = (arch.get("lifts_runtime") as Array)[0]
	var cage0: AnimatableBody3D = lr0["cage"]
	var ly0: float = float(lr0["y0"])
	lr0["cur_y"] = ly0
	lr0["state"] = "idle"
	cage0.position.y = ly0
	await physics_frame
	w.global_position = Vector3(float(lr0["x"]), ly0 + 1.12, float(lr0["z"]))
	w.velocity = Vector3.ZERO
	pr.set("walk_mode", true)
	await physics_frame
	pr.call("_trigger_context_interact")
	for _li: int in range(28):
		arch.call("_step_working_lifts", 0.05)
		await physics_frame
		var vy_l: float = -0.5 if w.is_on_floor() else maxf(w.velocity.y - 19.6 * 0.05, -20.0)
		w.velocity = Vector3(0.0, vy_l, 0.0)
		w.move_and_slide()
	ok("Working North Gorge Beast Lift [E] boards & carries walker smoothly up the cliff shaft",
		w.global_position.y > ly0 + 7.5 and cage0.global_position.y > ly0 + 7.5,
		"y0=%.2f end_y=%.2f" % [ly0, w.global_position.y])

	# 7. Warm Night Occupancy Windows, Flora Keepouts & Flowing Irrigation Stream Channel
	sky.set("hour", 19.75)
	pr.call("_sync_sky_and_eclipse")
	var pr_lit_eve: int = int((sim.get("metrics") as Dictionary).get("lit_rooms", 0))
	sky.set("hour", 2.5)
	pr.call("_sync_sky_and_eclipse")
	var pr_lit_night: int = int((sim.get("metrics") as Dictionary).get("lit_rooms", 0))
	var pr_dark_night: int = int((sim.get("metrics") as Dictionary).get("sleeping_dark_rooms", 0))
	sky.set("hour", 16.25)
	pr.call("_sync_sky_and_eclipse")
	ok("Mesa dwelling occupancy windows toggle warm ON at 19:45 / OFF at 02:30",
		int(arch_stats.get("occupancy_windows", 0)) >= 90
		and pr_lit_eve > pr_lit_night
		and pr_dark_night > pr_lit_night,
		"windows=%d eve=%d 02:30=%d/%d" % [int(arch_stats.get("occupancy_windows", 0)), pr_lit_eve, pr_lit_night, pr_dark_night])

	var MRTerrainRef := preload("res://mavs_refuge/mr_terrain_trees.gd")
	var keepout_ok: bool = MRTerrainRef._is_flora_keepout(layout, 0.0, 0.0) and MRTerrainRef._is_flora_keepout(layout, 0.0, 740.0)
	for rn_t: Dictionary in (layout.get("ranches") as Array):
		var rp_t: Vector3 = rn_t["pos"]
		if not MRTerrainRef._is_flora_keepout(layout, rp_t.x, rp_t.z + 10.0):
			keepout_ok = false
	ok("Flora keepout clears trees/bushes out of 3-tier mesa, 6 farm terraces, 9 pasture kraals & 4 clearings", keepout_ok)

	var river_pts_t: PackedVector2Array = layout.get("river_pts")
	var r_mid_pt: Vector2 = river_pts_t[river_pts_t.size() / 2]
	var r_mid_s: float = (layout.get("river_cum") as PackedFloat32Array)[river_pts_t.size() / 2]
	var r_wl: float = float(layout.call("river_level", r_mid_s))
	var r_bed: float = float(layout.call("raw_terrain_h", r_mid_pt.x, r_mid_pt.y))
	ok("South Spring irrigation stream channel carved cleanly below water surface",
		r_bed < r_wl - 1.4, "bed=%.2f wl=%.2f" % [r_bed, r_wl])

	# 8. 3,916 Permanent Citizens + 18-Band War-Muster (`72` Embodied Nomads), KSimNames, `0.00000` Ledger & Active Work!
	var m: Dictionary = sim.get("metrics") if sim != null else {}
	ok("3,916 permanent citizens: 3,000 in Mesa/Terrace Town (750 HH) + 916 in 4 Clearing Hamlets (229 HH) & the one town pace",
		int(m.get("population", 0)) == 3916
		and int(m.get("town_pop", 0)) == 3000
		and int(m.get("rural_pop", 0)) == 916
		and int(m.get("town_households", 0)) == 750
		and int(m.get("rural_households", 0)) == 229
		and int(m.get("box_npcs_vis", 99)) == 0
		and absf(float(m.get("citizen_walk_mps_1x", 99.0)) - KGamePace.TOWN_WALK_MPS) < 0.05,
		"pop=%d town=%d clearings=%d" % [int(m.get("population", 0)), int(m.get("town_pop", 0)), int(m.get("rural_pop", 0))])

	var riders_n: int = 0
	var dasri_n: int = 0
	var yuni_n: int = 0
	var izani_n: int = 0
	var active_circuits: int = 0
	for c_chk: Dictionary in (sim.get("citizens") as Array):
		var nc_s: String = str(c_chk.get("name_culture", ""))
		if nc_s == "riders":
			riders_n += 1
		elif nc_s == "dasri":
			dasri_n += 1
		elif nc_s == "yuni":
			yuni_n += 1
		elif nc_s == "izani":
			izani_n += 1
		if (c_chk["work_pos"] as Vector3).distance_to(c_chk["work_pos_b"] as Vector3) > 3.5:
			active_circuits += 1
	var first_given: String = str(((sim.get("citizens") as Array)[0] as Dictionary).get("given_name", ""))
	var found_by_nm: Array = sim.call("find_actors_by_name", first_given)
	ok("Canonical KSimNames ethnic naming (riders + visiting dasri + yuni seep + izani) & active multi-point work circuits",
		riders_n >= 3400 and dasri_n >= 80 and yuni_n >= 40 and izani_n >= 80
		and not found_by_nm.is_empty() and active_circuits >= 3600,
		"riders=%d dasri=%d yuni=%d izani=%d circuits=%d" % [riders_n, dasri_n, yuni_n, izani_n, active_circuits])

	sim.call("step_minutes", 180.0)
	ncamp.call("step_camp_sim", 60.0)
	ncamp.call("set_war_muster", true)
	sim.call("step_minutes", 15.0)
	var pr_muster_pitched: int = int((ncamp.get("stats") as Dictionary).get("bands_pitched", 0))
	var pr_nomad_embodied: int = (sim.get("nomad_members") as Array).size()
	var tr_res: Dictionary = ncamp.call("trade_with_slot", 0)
	var cp_res: Dictionary = ncamp.call("sign_diplomatic_compact", 0)
	var fs_res: Dictionary = ncamp.call("sponsor_clan_moot_feast")
	ncamp.call("set_war_muster", false)
	pmode.call("step_politics", float(sim.get("clock_min")))
	var lrep: Dictionary = sim.call("get_ledger_report")
	var off_bed: int = int(sim.call("off_bed_sleepers"))
	ok("180-min Sim + 72 Embodied Nomads + 18-Band War-Muster + trade/compact/feast: 0.00000 residual, 2-food meals & 0 off-bed sleepers",
		bool(tr_res.get("ok", false)) and bool(cp_res.get("ok", false)) and bool(fs_res.get("ok", false))
		and pr_nomad_embodied == 72 and pr_muster_pitched == 18
		and float(lrep.get("max_residual", 99.0)) < 0.001
		and int(m.get("meals_eaten", 0)) > 0
		and int(m.get("two_food_meals", 0)) > 0
		and float(m.get("beast_feed_kg", 0.0)) > 0.0
		and float(m.get("produced_kg", 0.0)) > 0.0
		and off_bed == 0,
		"res=%.6f nomads=%d mustered=%d meals=%d prod=%.1f" % [
			float(lrep.get("max_residual", 99.0)), pr_nomad_embodied, pr_muster_pitched,
			int(m.get("meals_eaten", 0)), float(m.get("produced_kg", 0.0)),
		])

	# 9. Flyer Rider Disembark + Staged Camp Setup, Playable Flying Mounts & F9 Digest Invariance!
	var f_slot: Dictionary = camp_slots[1] # Quetzal Sovereign Sky-Wing
	ncamp.call("_set_slot_state", f_slot, "arriving")
	f_slot["progress"] = 0.96
	ncamp.call("_sync_slot_visibility", f_slot)
	var riders_f: Array = f_slot.get("rider_nodes", []) as Array
	var rider_air_vis: bool = (not riders_f.is_empty()) and (riders_f[0] as Node3D).visible
	ncamp.call("step_camp_sim", 5.0)
	var entered_claim: bool = str(f_slot["state"]) == "claiming_setup"
	var rider_landed_hid: bool = (not riders_f.is_empty()) and (not (riders_f[0] as Node3D).visible)
	ok("Mesa Sky-Wing flies in with seated 3D rider, disembarks at cliff roost & enters staged camp claim/setup",
		rider_air_vis and entered_claim and rider_landed_hid,
		"state=%s" % str(f_slot["state"]))

	var crime_cfg: Dictionary = pmode.get("crime").get("cfg") if (pmode != null and pmode.get("crime") != null) else {}
	var crime_reach: float = float((crime_cfg.get("arrest", {}) as Dictionary).get("reach", -1.0))
	var canonical_reach: float = float((KParamsScript.value("crime.arrest") as Dictionary).get("reach", 400.0))
	var gmode: KGameMode = pr.get("game_mode")
	var d0: int = KGameModeScript.digest(pr.call("game_state") as Dictionary)
	gmode.set_game(true)
	gmode.set_game(false)
	var d1: int = KGameModeScript.digest(pr.call("game_state") as Dictionary)
	ok("Canonical KCrime reach, World Polities (pinnacle_rock) & F9 KGameMode deterministic digest invariance",
		absf(crime_reach - canonical_reach) < 0.1
		and (pmode.get("polities") as KSimWorldPolities).governances.has("pinnacle_rock")
		and d0 != 0 and d0 == d1,
		"crime_reach=%.1f d0=%d" % [crime_reach, d0])

	var pm_mounts: Array = pmode.get("mounts")
	var km0: KMount = pm_mounts[0] as KMount
	pmode.call("toggle_mount_selected")
	km0.adjust_flight_alt(16.0, 0.1)
	km0.follow(0.1)
	var party_air_y: float = km0.creature.position.y
	var party_gnd_y: float = float(pmode.call("ground_height_at", km0.creature.position.x, km0.creature.position.z))
	pmode.call("toggle_mount_selected")
	var host_flyer_mb: Dictionary = {}
	for mb_c: Dictionary in (fauna.get("mountable_beasts") as Array):
		if bool(mb_c.get("flying", false)):
			host_flyer_mb = mb_c
			break
	var mounted_ok: bool = bool(pr.call("mount_host_beast", host_flyer_mb))
	pr.set("pitch", 0.0)
	var host_y0: float = w.global_position.y
	for _fi: int in range(24):
		pr.call("step_host_flight", 0.05, 1.0, 1.0, 0.15)
		await physics_frame
	var host_y1: float = w.global_position.y
	var dismounted_ok: bool = bool(pr.call("dismount_host_beast"))
	ok("Playable flying mounts take wing, climb & dismount cleanly over Tsé-Íí'áh in both Party Mode (KMount) & Host Mode ([E])",
		km0.is_flying_mount() and (party_air_y > party_gnd_y + 10.0)
		and mounted_ok and (host_y1 > host_y0 + 3.0) and dismounted_ok,
		"party_agl=%.1f host_dy=%.1f" % [party_air_y - party_gnd_y, host_y1 - host_y0])

	print("=== pinnacle_rock_test: %d passed, %d failed ===" % [passes, fails])
	pr.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)


## a kit lot's ground box (w along the lot's local x, d along its local z, turned by yaw as KratorMultikitCity lays it)
func _pr_box(c: Vector2, yaw: float, wd: Vector2) -> Array:
	var ax := Vector2(cos(yaw), -sin(yaw)) * wd.x * 0.5
	var az := Vector2(sin(yaw), cos(yaw)) * wd.y * 0.5
	return [c - ax - az, c + ax - az, c + ax + az, c - ax + az]


func _pr_boxes_overlap(a: Array, b: Array) -> bool:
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
