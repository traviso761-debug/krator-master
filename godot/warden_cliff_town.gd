extends "res://xanadu/xa_scene_base.gd"
## Warden Tribe South-Rim Cliff Cities Host (`res://warden_cliff_town.tscn` & `res://high_eave.tscn`, Stage R3 / WR-G1).
## Supports all 5 pinned Scale Model `5.1e45` Warden cliff cities (`Sun-Shelf`, `Cleft-Town`, `Spire-Ledge`,
## `Vent-Gallery`, and `High-Eave`) via `--site=<key>` or live in-HUD case switcher, with:
##   - 2- or 3-bench stepped `riftrim` cliff terrain + gravity-fed meltwater cascades & bedding-plane spring cisterns,
##   - `warden-cliff.glb` (`985ca4956` de-Sinicized `wd-octagon`, `wd-chaitya`, `wd-alcove`, `wd-gallery`, `wd-bridge`),
##   - Walkable rock-cut `wd-chaitya` civic sanctuary & shared `KmArch.round_kiva` (`layers = 3`),
##   - Kinematic `WdRopeHoist` counterweight willow-basket derricks + `[R]` Draco Lizardman Raid-Alarm loop.

const WdCliffBuilder := preload("res://warden/wd_cliff_builder.gd")
const WdSim := preload("res://warden/wd_sim.gd")

const SITE_ORDER := ["sun_shelf", "cleft_town", "spire_ledge", "vent_gallery", "high_eave"]

var default_site_key := "sun_shelf"
var current_site_key := "sun_shelf"
var _cli_site := ""
var _cli_raid := false
var _elapsed := 0.0

var cliff_builder: RefCounted = null
var sim: Node = null


func _compute_warden_height(x: float, z: float) -> float:
	var spec: Dictionary = WdCliffBuilder.SITES.get(current_site_key, WdCliffBuilder.SITES["high_eave"])
	return WdCliffBuilder.compute_cliff_height(spec, x, z)


func _parse_warden_cli() -> void:
	_parse_base_cli()
	for a: String in (OS.get_cmdline_args() + OS.get_cmdline_user_args()):
		if a.begins_with("--site="):
			var sk := a.trim_prefix("--site=").strip_edges().to_lower().replace("-", "_")
			if WdCliffBuilder.SITES.has(sk):
				_cli_site = sk
		elif a in ["--raid", "--raid=1", "--raid=true"]:
			_cli_raid = true


func _ready() -> void:
	_parse_warden_cli()
	var pe := KratorGalleryNav.pending_entry
	if _cli_site == "" and not pe.is_empty() and pe.has("site"):
		var ps := str(pe["site"]).to_lower().replace("-", "_")
		if WdCliffBuilder.SITES.has(ps):
			_cli_site = ps

	current_site_key = _cli_site if _cli_site != "" else default_site_key
	var init_spec: Dictionary = WdCliffBuilder.SITES.get(current_site_key, WdCliffBuilder.SITES["high_eave"])

	_setup_sky_and_roots(init_spec["px"] as Vector2, float(init_spec["pressure"]), 10.4, 380.0)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF   # Renders both Layer 1 exterior and Layer 2/3 indoor chaitya & kiva vaults!

	_load_site(current_site_key, false)

	var cases: Array = []
	for sk: String in SITE_ORDER:
		var sd: Dictionary = WdCliffBuilder.SITES[sk]
		cases.append({"path": sk, "label": "%s (%d)" % [str(sd["name"]), int(sd["pop"])]})

	_setup_standard_hud(_make_pois(), cases, current_site_key)
	if ui.has_signal("case_selected"):
		ui.case_selected.connect(func(cid: String) -> void:
			if WdCliffBuilder.SITES.has(cid) and cid != current_site_key:
				_load_site(cid, true)
		)
	ui.poi_selected.connect(func(pd: Dictionary) -> void:
		if bool(pd.get("board_hoist", false)) and cliff_builder != null and cliff_builder.get("primary_hoist") != null:
			(cliff_builder.get("primary_hoist") as Node3D).call("snap_walker_to_deck", walker)
	)

	if _cli_raid:
		set_raid_alarm(true)

	var y0 := float((cliff_builder.get("bench_ys") as Array)[0])
	_apply_cli_view_or_batch(Vector2(-18.0, 58.0), 0.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(-18.0, 58.0, y0 + 0.35)


func _load_site(site_key: String, update_hud: bool) -> void:
	current_site_key = site_key
	_clear_world_children()
	stats = {
		"kit_lots": 0, "massing_lots": 0, "box_colliders": 0, "trimesh_colliders": 0,
		"interior_halls": 0, "trees": 0, "watercraft_count": 0, "caravan_beasts": 0, "box_npcs_vis": 0,
	}

	var spec: Dictionary = WdCliffBuilder.SITES[current_site_key]
	if sky != null:
		sky.site_px = spec["px"] as Vector2
		sky.pressure = float(spec["pressure"])
		sky._constants()
		sky._update()

	build_heightfield_terrain(129, 4.0, Callable(self, "_compute_warden_height"), "riftrim", -99999.0, {
		"verdure": 0.48,
		"desert_variety": 0.22,
		"ground_tint": Vector3(0.76, 0.71, 0.60),
	})

	cliff_builder = WdCliffBuilder.new()
	var mrep: Dictionary = cliff_builder.build(self, current_site_key)
	stats["interior_halls"] = int(mrep.get("chaityas", 0)) + int(mrep.get("kivas", 0))
	stats["kit_lots"] = int(mrep.get("octagons", 0)) + int(mrep.get("chaityas", 0)) + int(mrep.get("alcoves", 0)) + int(mrep.get("bridges", 0)) + 5

	sim = WdSim.new()
	sim.name = "WardenSim"
	people_root.add_child(sim)
	sim.setup(self, spec, cliff_builder.get("bench_ys") as Array, cliff_builder.get("beacon_lights"))

	if update_hud and ui != null:
		ui.set_custom_pois(_make_pois())
		var y0 := float((cliff_builder.get("bench_ys") as Array)[0])
		_place_walker(-18.0, 58.0, y0 + 0.35)


func _make_pois() -> Array:
	var bs: Array = cliff_builder.get("bench_ys") as Array
	var y0 := float(bs[0])
	var y1 := float(bs[1])
	var has_b2 := bs.size() >= 3
	var y2 := float(bs[2]) if has_b2 else y1
	var ch_p: Vector3 = cliff_builder.get("chaitya_interior_pos")
	var kv_p: Vector3 = cliff_builder.get("kiva_center_pos")
	var pois := [
		{"label": "Lower Warm Bench & Hoist WH1 (walk)", "walk": true, "walk_pos": Vector3(-44.0, 34.0, y0 + 0.35), "yaw_deg": 0.0},
		{"label": "Ride Willow-Basket Hoist WH1 (walk)", "walk": true, "walk_pos": Vector3(-44.0, 37.2, y0 + 0.35), "yaw_deg": 0.0, "board_hoist": true},
		{"label": "Mid-Bench Glazed Octagon & Bridge (walk)", "walk": true, "walk_pos": Vector3(-18.0, -4.0, y1 + 0.35), "yaw_deg": 0.0},
		{"label": "Chaitya Hall of Civic Names Vault (walk)", "walk": true, "walk_pos": Vector3(ch_p.x, ch_p.z, ch_p.y + 0.35), "yaw_deg": 0.0},
		{"label": "Shared Hall-of-Heroes Round Kiva (walk)", "walk": true, "walk_pos": Vector3(kv_p.x, kv_p.z, kv_p.y + 0.35), "yaw_deg": 180.0},
		{"label": "Steep +45° Bench-to-Cliff Sightline", "eye": Vector3(-32.0, y0 + 8.5, 76.0), "target": Vector3(-18.0, y1 + 14.0, -32.0)},
		{"label": "Waterfall Gorge & Suspension Spans", "eye": Vector3(38.0, y1 + 16.0, 48.0), "target": Vector3(0.0, y1 + 4.0, -32.0)},
		{"label": "Chaitya Cave Shrine Interior", "eye": Vector3(ch_p.x + 2.4, ch_p.y + 2.4, ch_p.z + 4.2), "target": Vector3(ch_p.x, ch_p.y + 2.1, ch_p.z - 5.5)},
	]
	if has_b2:
		pois.insert(5, {"label": "Upper Cliff Road & Cortege Ledge (walk)", "walk": true, "walk_pos": Vector3(26.0, -118.0, y2 + 0.35), "yaw_deg": 90.0})
	return pois


func set_raid_alarm(active: bool) -> void:
	if sim != null and cliff_builder != null:
		sim.call("set_raid_alarm", active, self, cliff_builder.get("hoists") as Array)


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("site"):
		var ws := str(job["site"]).to_lower().replace("-", "_")
		if WdCliffBuilder.SITES.has(ws) and ws != current_site_key:
			_load_site(ws, false)
	if job.has("raid"):
		set_raid_alarm(bool(job["raid"]))
	if bool(job.get("board_hoist", false)) and cliff_builder != null and cliff_builder.get("primary_hoist") != null:
		var h: Node3D = cliff_builder.get("primary_hoist")
		h.call("step_lift", 1.8)
		h.call("snap_walker_to_deck", walker)


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F2:
			KratorGalleryNav.return_to_gallery(get_tree())
		elif k == KEY_R and sim != null:
			set_raid_alarm(not bool(sim.get("raid_alarm_active")))
		elif k == KEY_B and cliff_builder != null and cliff_builder.get("primary_hoist") != null:
			(cliff_builder.get("primary_hoist") as Node3D).call("snap_walker_to_deck", walker)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if sim != null and cliff_builder != null:
		var h24 := float(sky.hour) if sky != null else 10.5
		sim.call("step_sim", dt, cliff_builder.get("hoists") as Array, h24, cam.global_position if cam != null else Vector3.ZERO)
	step_caravan_trains(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	_elapsed += dt
	if cliff_builder != null and cam != null:
		cliff_builder.call("update_lighting", sky, cam.global_position, _elapsed)

	var spec: Dictionary = WdCliffBuilder.SITES.get(current_site_key, WdCliffBuilder.SITES["high_eave"])
	var hoists_arr: Array = cliff_builder.get("hoists") as Array if cliff_builder != null else []
	var h_txt := "idle"
	if not hoists_arr.is_empty():
		var hst: Dictionary = (hoists_arr[0] as Node3D).call("get_state")
		h_txt = "%s %.1f m%s" % [str(hst.get("state", "DWELL")), float(hst.get("y", 0.0)), " [LOCKED]" if bool(hst.get("raid_locked", false)) else ""]
	var lrep: Dictionary = sim.call("get_ledger_report") if sim != null else {"ok": true, "residual": 0.0}
	var raid_str := "RAID ALARM! ([R] clear)" if (sim != null and bool(sim.get("raid_alarm_active"))) else "Calm ([R] raid test)"
	var extra := "%s · Pop %d · Bands %s m\nHoist WH1: %s (%d hoists) · %s\nLedger res %.5f (%s)" % [
		str(spec["name"]), int(spec["pop"]), JSON.stringify(spec["canon_bands_m"]),
		h_txt, hoists_arr.size(), raid_str,
		float(lrep.get("residual", 0.0)), "closed" if bool(lrep.get("ok", true)) else "ERR"
	]
	_tick_shots_and_cam(dt, "WARDEN CLIFF · %s" % str(spec["name"]).to_upper(), extra)
