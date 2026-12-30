extends "res://xanadu/xa_scene_base.gd"
## Lizardman West & Central Rift Surface Towns Host (`res://lizardman_town.tscn`, Stage MR-3 / WR-G1).
## Loads deterministic `[G data]` `75°/105°` rhombic squared-spiral layouts (`res://data/lizardmen/wr_g1_towns.json`)
## across all 5 West/Central surface towns (`gila`, `skink`, `iguana`, `caiman`, `draco`), selectable via
## `--preset=<key>` / `--town=<key>` or live in-HUD switcher:
##   - `rift-floor` 6-layer PBR ground + high-pressure (`1.68-2.13 atm`) horizon haze + soda-lake / terminal-sea water,
##   - `lizardmen.glb` (`lz-*`, `lk-*`, and Gila's `gl-well`, `gl-tank`, `gl-pans`, `gl-saltstore`) with walkable
##     central `lz-nest` court, `75°/105°` basalt-kerbed spiral streets, and Iguana's 27-hall Great Granary spiral,
##   - `KMegalith` (`mg_gila_spit` West Reliquary & `mg_caiman_reliquary` Third Reliquary w/ `[L]` Chimes LEY-5 surge),
##   - `KratorWatercraftSpline` paddled `liz_eleven_rib_reed_barge` Narrows Ferry (`class == "vessel"`).

const KBuild := preload("res://krator/kbuild.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const KitLighting := preload("res://krator/kit_lighting.gd")
const LzSimLayer := preload("res://lizardmen/lz_sim_layer.gd")
const LzCargoFerry := preload("res://krator/lz_cargo_ferry.gd")
const LzCargoRun := preload("res://krator/lz_cargo_run.gd")

const TOWNS_JSON := "res://data/lizardmen/wr_g1_towns.json"
const EAST_COIL_JSON := "res://data/lizardmen/east_coil_towns.json"
const PRESET_ORDER := ["gila", "skink", "iguana", "caiman", "draco", "tuatara", "komodo"]

var towns_by_key := {}
var current_key := "gila"
var current_doc: Dictionary = {}
var _cli_preset := ""
var _cli_surge := false
var _elapsed := 0.0

var sim: Node = null
var watercraft_spline: KratorWatercraftSpline = null
var cargo_run: Node = null
var light_rig: Dictionary = {}
var mega_mats: Dictionary = {}


func _compute_lz_height(x: float, z: float) -> float:
	if current_doc.is_empty():
		return 0.0
	var seat_y := float(current_doc.get("seat_y", -1614.0))
	var water_y := float(current_doc.get("water_y", seat_y - 10.0))
	var shore_z := float(current_doc.get("shore_z", 280.0))
	var north_sea := bool(current_doc.get("north_sea", false))
	var outer_r := float(current_doc.get("outer_r", 170.0))

	# Gently graded nest court & spiral terrace + natural outer basalt/sabkha undulation
	var r := Vector2(x, z).length()
	var und := sin(x * 0.011) * cos(z * 0.013) * 1.8 * smoothstep(55.0, outer_r + 60.0, r)
	var h := seat_y + und

	# Iguana Muckle Weyt Beck channel in NW (`x + z < -480`)
	if bool(current_doc.get("beck_channel", false)):
		var d_beck := absf((x + 340.0) - (z + 305.0)) * 0.7071
		if x < -190.0 and z < -140.0 and d_beck < 36.0:
			h = lerpf(water_y - 1.6, h, smoothstep(8.0, 34.0, d_beck))
		return h

	# Coastal sabkha slope into soda lake / Western Terminal Sea
	if north_sea:
		if z < shore_z + 36.0:
			var tn := clampf(((shore_z + 36.0) - z) / 68.0, 0.0, 1.0)
			h = lerpf(h, water_y - 6.5, smoothstep(0.0, 1.0, tn))
	elif shore_z < 2000.0:
		if z > shore_z - 36.0:
			var ts := clampf((z - (shore_z - 36.0)) / 68.0, 0.0, 1.0)
			h = lerpf(h, water_y - 6.5, smoothstep(0.0, 1.0, ts))
	return h


func _parse_lz_cli() -> void:
	_parse_base_cli()
	for a: String in (OS.get_cmdline_args() + OS.get_cmdline_user_args()):
		if a.begins_with("--preset="):
			_cli_preset = a.trim_prefix("--preset=").strip_edges().to_lower()
		elif a.begins_with("--town="):
			_cli_preset = a.trim_prefix("--town=").strip_edges().to_lower()
		elif a in ["--surge", "--surge=1", "--surge=true"]:
			_cli_surge = true


func _ready() -> void:
	_parse_lz_cli()
	for jpath: String in [TOWNS_JSON, EAST_COIL_JSON]:
		if not FileAccess.file_exists(jpath):
			continue
		var raw: Variant = KData.read_json(jpath)
		if raw is Dictionary:
			for tv: Variant in ((raw as Dictionary).get("towns", []) as Array):
				var td := tv as Dictionary
				towns_by_key[str(td["key"])] = td

	var pe := KratorGalleryNav.pending_entry
	if _cli_preset == "" and not pe.is_empty() and pe.has("preset"):
		_cli_preset = str(pe["preset"]).to_lower()

	if _cli_preset != "" and towns_by_key.has(_cli_preset):
		current_key = _cli_preset
	current_doc = towns_by_key.get(current_key, {}) as Dictionary

	var p_arr: Array = current_doc.get("pin_px", [653.0, 1485.0])
	_setup_sky_and_roots(Vector2(float(p_arr[0]), float(p_arr[1])), float(current_doc.get("pressure", 1.96)), 10.3, 380.0)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF

	_load_preset(current_key, false)

	var cases: Array = []
	for pk: String in PRESET_ORDER:
		if towns_by_key.has(pk):
			var td2: Dictionary = towns_by_key[pk]
			cases.append({"path": pk, "label": "%s (%d)" % [str(td2["name"]), int(td2["people"])]})

	_setup_standard_hud(_make_pois(), cases, current_key)
	if ui.has_signal("case_selected"):
		ui.case_selected.connect(func(cid: String) -> void:
			if towns_by_key.has(cid) and cid != current_key:
				_load_preset(cid, true)
		)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("board_barge", false)):
			_board_first_barge()
	)

	if _cli_surge:
		trigger_chimes_ley5_surge(true)

	var mpt: Array = current_doc.get("mouth_pt", [0.0, 120.0])
	_apply_cli_view_or_batch(Vector2(float(mpt[0]), float(mpt[1])), 0.0)


func _load_preset(key: String, update_hud: bool) -> void:
	current_key = key
	current_doc = towns_by_key[key] as Dictionary
	_clear_world_children()
	watercraft_spline = null
	cargo_run = null
	light_rig = {}
	stats = {
		"kit_lots": 0, "massing_lots": 0, "box_colliders": 0, "trimesh_colliders": 0,
		"interior_halls": 0, "trees": 0, "watercraft_count": 0, "caravan_beasts": 0, "box_npcs_vis": 0,
	}

	var p_arr: Array = current_doc.get("pin_px", [653.0, 1485.0])
	var pr := float(current_doc.get("pressure", 1.96))
	if sky != null:
		sky.site_px = Vector2(float(p_arr[0]), float(p_arr[1]))
		sky.pressure = pr
		if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
			# Dense 1.68-2.13 atm Rayleigh horizon haze
			(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000032 * (pr / 1.7)
		sky._constants()
		sky._update()

	var water_y := float(current_doc.get("water_y", -1723.0))
	var is_trop := (key == "iguana")
	build_heightfield_terrain(193, 10.0, Callable(self, "_compute_lz_height"), "rift-floor", water_y, {
		"verdure": 0.68 if is_trop else 0.14,
		"desert_variety": 0.12 if is_trop else 0.54,
		"ground_tint": Vector3(0.58, 0.72, 0.46) if is_trop else Vector3(0.78, 0.74, 0.64),
	})

	# Sea / Soda-Lake / Muckle Weyt Beck water (`water_still.gdshader` + `gl-tank` & `gl-pans` brine sheets)
	var shore_z := float(current_doc.get("shore_z", 280.0))
	if bool(current_doc.get("beck_channel", false)):
		add_water_plane("MuckleWeytBeck", Vector3(-340.0, water_y, -305.0), Vector2(360.0, 360.0), Vector3(0.05, 0.18, 0.16), 0.06)
	elif bool(current_doc.get("north_sea", false)):
		add_water_plane("WesternTerminalSeaNorth", Vector3(0.0, water_y, shore_z - 260.0), Vector2(1280.0, 560.0), Vector3(0.03, 0.11, 0.13), 0.05)
	elif shore_z < 2000.0:
		add_water_plane("SodaLakeOrSea", Vector3(0.0, water_y, shore_z + 260.0), Vector2(1280.0, 560.0), Vector3(0.04, 0.13, 0.14), 0.04)

	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	mega_mats = KmMaterials.build_all(repo_root)
	KMegalith.build_materials(repo_root, mega_mats)

	# Build paved `75°/105°` rhombic spiral road ribbons + straight ley causeway + `KMegalith` (`0` trimesh!)
	var B := KBuild.new()
	var spts: Array = current_doc.get("spiral_pts", [])
	for si: int in range(spts.size() - 1):
		var a: Array = spts[si]
		var b: Array = spts[si + 1]
		var pa := Vector2(float(a[0]), float(a[1]))
		var pb := Vector2(float(b[0]), float(b[1]))
		var mid := (pa + pb) * 0.5
		var seg := pb - pa
		var slen := seg.length()
		if slen > 0.5:
			var wy := height_at(mid.x, mid.y)
			B.push(Transform3D(Basis(Vector3.UP, atan2(seg.x, seg.y)), Vector3(mid.x, wy + 0.03, mid.y)))
			B.box("basalt_rock", Vector3.ZERO, Vector3(6.6, 0.10, slen + 1.2), 0.0, false)
			B.pop()

	var ley_d: Dictionary = current_doc.get("ley", {})
	var lway: Array = ley_d.get("way", [])
	if lway.size() >= 2:
		var la := Vector2(float(lway[0][0]), float(lway[0][1]))
		var lb := Vector2(float(lway[1][0]), float(lway[1][1]))
		var lmid := (la + lb) * 0.5
		var lseg := lb - la
		var lmy := height_at(lmid.x, lmid.y)
		B.push(Transform3D(Basis(Vector3.UP, atan2(lseg.x, lseg.y)), Vector3(lmid.x, lmy + 0.05, lmid.y)))
		B.box("stone_course", Vector3.ZERO, Vector3(8.5, 0.14, lseg.length()), 0.0, false)
		B.pop()

	if current_doc.get("megalith") is Dictionary:
		var md: Dictionary = current_doc["megalith"]
		var mx := float(md["x"])
		var mz := float(md["z"])
		KMegalith.draw_into({
			"id": str(md["id"]),
			"formation": "solo",
			"sil": str(md["sil"]),
			"design_seed": int(md.get("design_seed", 78055)),
			"state": "standing",
			"glow": str(md.get("glow", "amber")),
			"revered": true,
			"scale": float(md.get("scale", 0.9)),
			"x": mx,
			"z": mz,
			"yaw": deg_to_rad(float(md.get("yaw_deg", 0.0))),
		}, mega_mats, town_root, Callable(self, "height_at"), B, Vector3.ZERO)

	var street_node := B.commit(town_root, mega_mats, "SpiralWaysAndReliquary", true)
	street_node.name = "SpiralWaysAndReliquary"

	# Place all `lizardmen.glb` lots on seated plinths + brine sheets inside `gl-tank` & `gl-pans` (`0` trimesh!)
	_place_lizardman_lots(current_doc.get("lots", []) as Array)

	# Mount paddled `liz_eleven_rib_reed_barge` & `liz_fen_harpoon_skiff` (`class == "vessel"`)
	if current_doc.get("ferry") is Dictionary:
		_mount_ferry_spline(current_doc["ferry"] as Dictionary, water_y)

	sim = LzSimLayer.new()
	sim.name = "LzSimLayer"
	people_root.add_child(sim)
	sim.setup(self, current_doc, mega_mats)

	# Savanna / hypertropic pod-grove trees outside the spiral
	var trees: Array = []
	var outer_r := float(current_doc.get("outer_r", 175.0))
	var n_tr := 44 if is_trop else 16
	for ti: int in range(n_tr):
		var ta := float(ti) * TAU / float(n_tr) + 0.25
		var tr_r := outer_r + 36.0 + float(ti % 3) * 28.0
		var tx := cos(ta) * tr_r
		var tz := sin(ta) * tr_r
		var ty := height_at(tx, tz)
		if ty > water_y + 2.5:
			trees.append({"pos": Vector3(tx, ty, tz), "scale": 1.15 if is_trop else 0.78, "ry": ta})
	build_simple_trees(trees)

	if update_hud and ui != null:
		ui.set_custom_pois(_make_pois())
		var mpt2: Array = current_doc.get("mouth_pt", [0.0, 120.0])
		_place_walker(float(mpt2[0]), float(mpt2[1]))


func _place_lizardman_lots(raw_lots: Array) -> void:
	var lots: Array = []
	for rl_v: Variant in raw_lots:
		var rl: Dictionary = (rl_v as Dictionary).duplicate()
		var lx := float(rl["x"])
		var lz := float(rl["z"])
		var ly := height_at(lx, lz)
		rl["y"] = ly
		lots.append(rl)

		var pkey := str(rl["key"])
		if pkey == "gl-tank":
			add_water_plane("GreatTankWater_%d" % lots.size(), Vector3(lx, ly + 2.15, lz), Vector2(11.6, 6.6), Vector3(0.04, 0.16, 0.15), 0.04)
		elif pkey == "gl-pans":
			add_water_plane("SaltPanBrine_%d" % lots.size(), Vector3(lx, ly + 0.22, lz), Vector2(27.5, 27.5), Vector3(0.42, 0.46, 0.44), 0.10)

	var city := KratorMultikitCity.new("res://data/kits", "lizardmen")
	city.enable_lighting = false
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		city.only_protos["lizardmen:%s#0" % str(L["key"])] = true
	city.ensure_kit("lizardmen")
	var built := city.build_plan({"lots": lots}, {})
	built.name = "LizardmanSpiralCity"
	town_root.add_child(built)
	stats["kit_lots"] = lots.size()

	light_rig = KitLighting.create_rig(town_root, "LizardmanLights")
	var lit_cnt := 0
	for i: int in range(lots.size()):
		var L2: Dictionary = lots[i]
		var px := float(L2["x"])
		var py := float(L2["y"])
		var pz := float(L2["z"])
		var ry := float(L2.get("ry", 0.0))
		var pkey2 := str(L2["key"])
		var full_p := "lizardmen:%s#0" % pkey2
		var is_hero_lot := str(L2.get("role", "")) != "caste_dwelling" or (i % 6 == 0)
		if is_hero_lot and lit_cnt < 36 and city.protos.has(full_p):
			var lmeta: Dictionary = ((city.protos[full_p] as Dictionary).get("meta", {}) as Dictionary).get("lighting", {})
			if not lmeta.is_empty():
				KitLighting.add_building_lights(light_rig, {
					"id": str(L2.get("id", "lz_%d" % i)),
					"kit_id": "lizardmen",
					"culture": "lizardmen",
					"piece_key": pkey2,
					"transform": Transform3D(Basis(Vector3.UP, ry), Vector3(px, py, pz)),
					"lighting": lmeta,
				})
				lit_cnt += 1

		# Volumetric colliders (`0` trimesh!); leave central `lz-nest` court ring & `gl-pans` passable!
		if pkey2 == "lz-nest":
			# Central nest mound core (`r ~ 5 m`) while surrounding court walk stays open
			add_box_collider(Vector3(px, py + 3.0, pz), Vector3(8.5, 6.0, 8.5), ry)
		elif pkey2 == "gl-pans":
			add_box_collider(Vector3(px, py + 0.15, pz), Vector3(28.0, 0.30, 28.0), ry)
		elif pkey2 in ["lz-barge", "lz-skimmer"]:
			var vtag := Node3D.new()
			vtag.name = "VesselTag_%d" % i
			vtag.position = Vector3(px, py, pz)
			town_root.add_child(vtag)
			LzSimLayer.apply_vessel_tags(vtag, str(L2.get("id", pkey2)))
			add_box_collider(Vector3(px, py + 0.4, pz), Vector3(3.2, 0.8, 7.2), ry)
		else:
			var lw := maxf(1.2, float(L2.get("w", 8.0)) * 0.80)
			var lh := maxf(1.8, float(L2.get("h", 5.0)))
			var ld := maxf(1.2, float(L2.get("d", 8.0)) * 0.80)
			add_box_collider(Vector3(px, py + lh * 0.5, pz), Vector3(lw, lh, ld), ry)


func _mount_ferry_spline(f_cfg: Dictionary, water_y: float) -> void:
	watercraft_spline = KratorWatercraftSpline.new()
	watercraft_spline.name = "LizardmanBargeSpline"
	water_root.add_child(watercraft_spline)

	var wps := PackedVector3Array()
	for pt_v: Variant in (f_cfg.get("waypoints", []) as Array):
		var pa: Array = pt_v
		wps.append(Vector3(float(pa[0]), water_y, float(pa[1])))

	var base_id := str(f_cfg.get("id", "lz_barge_0"))
	var ferry_hull := str(f_cfg.get("hull_id", "lizardman_cargo_ferry"))
	var fisher_hull := str(f_cfg.get("fisher_id", f_cfg.get("skiff_id", "lizardman_fishing_boat")))
	var canoe_hull := str(f_cfg.get("canoe_id", "lizardman_canoe"))

	watercraft_spline.setup({
		"waypoints": wps,
		"closed": true,
		"water_y": water_y,
		"vessels": [
			{
				"id": base_id,
				"hull_id": ferry_hull,
				"speed_mps": 2.6,
				"start_t": 0.0,
				"quay_stops": [
					{"t": 0.0, "dwell_s": 5.5, "name": "Town Slip"},
					{"t": 0.52, "dwell_s": 5.5, "name": "Lake Reach"},
				],
			},
			{
				"id": base_id + "_fisher",
				"hull_id": fisher_hull,
				"speed_mps": 3.1,
				"start_t": 0.34,
			},
			{
				"id": base_id + "_canoe",
				"hull_id": canoe_hull,
				"speed_mps": 3.6,
				"start_t": 0.68,
			},
		],
	})

	for v_rec: Dictionary in watercraft_spline.vessels:
		var hid := str(v_rec.get("hull_id", ""))
		var hkind := "barge" if hid == "lizardman_cargo_ferry" else ("skiff" if hid == "lizardman_fishing_boat" else "canoe")
		var ncrew := 7 if hid == "lizardman_cargo_ferry" else (5 if hid == "lizardman_fishing_boat" else 3)
		LzSimLayer.apply_vessel_tags(v_rec.get("body") as Node, str(v_rec.get("id", "lz_barge")), hkind, ncrew)

	if ferry_hull == "lizardman_cargo_ferry":
		var fv: Dictionary = watercraft_spline.vessel(base_id)
		var fhull := fv.get("hull") as Node3D
		if fhull != null:
			var h := LzCargoFerry.hold_of(fhull)
			var init_c: Dictionary = f_cfg.get("initial_cargo", {"lakecake": 16, "salt": 18, "grain": 14, "relics": 4, "water": 8}) as Dictionary
			var init_pool := {}
			for g: String in init_c.keys():
				init_pool[g] = float(init_c[g])
			for g: String in init_c.keys():
				h.load_now(init_pool, g, int(init_c[g]))
			LzCargoFerry.sync_cargo(fhull)

			cargo_run = LzCargoRun.new()
			cargo_run.name = "LizardmanCargoRun"
			watercraft_spline.add_child(cargo_run)
			var slip_a := {"grain": 120.0, "bronze_ware": 30.0, "water": 40.0, "salt": 60.0, "lakecake": 50.0, "relics": 12.0}
			var slip_b := {"salt": 80.0, "lakecake": 60.0, "fish": 40.0, "grain": 60.0, "water": 30.0, "relics": 8.0}
			cargo_run.call("serve", base_id, {
				"Town Slip": {"stock": slip_a, "unload": {"salt": 6, "lakecake": 4}, "load": {"grain": 6, "water": 2}},
				"Lake Reach": {"stock": slip_b, "unload": {"grain": 6, "water": 2}, "load": {"salt": 6, "lakecake": 4}},
			})

	stats["watercraft_count"] = watercraft_spline.vessels.size()


func _board_first_barge() -> void:
	if watercraft_spline != null and not watercraft_spline.vessels.is_empty():
		var body: AnimatableBody3D = (watercraft_spline.vessels[0] as Dictionary).get("body")
		if body != null:
			walk_mode = true
			walker.global_position = body.global_transform * Vector3(0.0, 1.45, -5.8)
			walker.velocity = Vector3.ZERO


func trigger_chimes_ley5_surge(active: bool) -> void:
	if sim != null:
		sim.call("trigger_chimes_ley5_surge", active, self)


func _make_pois() -> Array:
	var seat_y := float(current_doc.get("seat_y", -1614.0))
	var mpt: Array = current_doc.get("mouth_pt", [0.0, 120.0])
	var pois := [
		{"label": "Outer Spiral Mouth Gate (walk)", "walk": true, "walk_pos": Vector3(float(mpt[0]), float(mpt[1]), 0.0), "yaw_deg": 0.0},
		{"label": "Central Nest Court & Bronze Bells (walk)", "walk": true, "walk_pos": Vector3(0.0, 18.0, 0.0), "yaw_deg": 0.0},
		{"label": "75°/105° Rhombic Spiral Overview", "eye": Vector3(0.0, seat_y + 165.0, 245.0), "target": Vector3(0.0, seat_y + 6.0, 0.0)},
	]
	if current_key == "gila":
		pois.append({"label": "Evaporating Salt Pans & Soda Lake", "eye": Vector3(-35.0, seat_y + 38.0, 310.0), "target": Vector3(-20.0, seat_y + 2.0, 238.0)})
		pois.append({"label": "West Reliquary mg_gila_spit (LEY-5)", "eye": Vector3(-228.0, seat_y + 18.0, 285.0), "target": Vector3(-192.0, seat_y + 8.0, 248.0)})
		pois.append({"label": "Board Narrows Paddled Barge (walk)", "walk": true, "walk_pos": Vector3(120.0, 318.0, 0.0), "yaw_deg": 90.0, "board_barge": true})
	elif current_key == "iguana":
		pois.append({"label": "27-Hall Great Granary Spiral", "eye": Vector3(-425.0, seat_y + 82.0, 145.0), "target": Vector3(-445.0, seat_y + 6.0, 0.0)})
		pois.append({"label": "Muckle Weyt Beck Tin Sluices", "eye": Vector3(-275.0, seat_y + 32.0, -215.0), "target": Vector3(-342.0, seat_y + 2.0, -308.0)})
	elif current_key == "caiman":
		pois.append({"label": "Third Reliquary mg_caiman_reliquary (LEY-5)", "eye": Vector3(-205.0, seat_y + 22.0, -96.0), "target": Vector3(-165.0, seat_y + 10.0, -142.0)})
	return pois


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("preset"):
		var wp := str(job["preset"]).to_lower()
		if towns_by_key.has(wp) and wp != current_key:
			_load_preset(wp, false)
	if job.has("surge"):
		trigger_chimes_ley5_surge(bool(job["surge"]))
	if bool(job.get("board_barge", false)):
		_board_first_barge()


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif k == KEY_L and sim != null:
			trigger_chimes_ley5_surge(not bool(sim.get("chimes_surge_active")))
		elif k == KEY_B:
			_board_first_barge()


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim != null:
		var h24 := float(sky.hour) if sky != null else 10.5
		sim.call("step_sim", dt, h24, cam.global_position if cam != null else Vector3.ZERO)
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	_elapsed += dt
	if not light_rig.is_empty() and cam != null:
		var sun_alt := 0.45
		if sky != null and sky.get("state") is Dictionary and (sky.get("state") as Dictionary).has("sunDir"):
			sun_alt = asin(clampf(((sky.get("state") as Dictionary)["sunDir"] as Vector3).y, -1.0, 1.0))
		KitLighting.update_rig(light_rig, cam.global_position, sun_alt, KitLighting.MODE_AUTO, _elapsed)

	var arep: Dictionary = sim.call("get_autarky_report") if sim != null else {"ok": true, "coil_quarter": "wet1"}
	var surge_txt := " · LEY-5 SURGE ACTIVE!" if (sim != null and bool(sim.get("chimes_surge_active"))) else ""
	var extra := "%s · Pop %d · %.2f atm · Lots %d\nAllotment (%s): 0 roads, 0 shops/coins, res %.5f%s" % [
		str(current_doc.get("name", current_key)), int(current_doc.get("people", 0)),
		float(current_doc.get("pressure", 1.96)), int(stats["kit_lots"]),
		str(arep.get("coil_quarter", "wet1")), float(arep.get("ledger_res", 0.0)), surge_txt
	]
	_tick_shots_and_cam(dt, "LIZARDMEN · %s" % str(current_doc.get("name", current_key)).to_upper(), extra)
