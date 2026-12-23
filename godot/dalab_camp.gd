extends "res://xanadu/xa_scene_base.gd"
## Grōv-Kāmp — The Dalab Genepriests' Expedition Camp at Godshearth (`res://dalab_camp.tscn`, `settlements/dalab-camp/PLAN.md`).
## Sited at `px [835, 1390]` (`+3,688 m`), on the cool subalpine steppe margin 4.5 km south of the Hearths Grove:
##   - Sky-coupled `XaSceneBase` atmosphere (`volumetric_fog_emission_energy = 0.0`, zero night-glow fog floor);
##   - `[M]` key, UI season dropdown, or `--season=summer|winter` toggles summer (`40` people: `6` Dalab genepriests +
##     `34` Thalaba hired hands, pitched `tn-dress-dalab` + plain canvas tent ring, laden drying racks) vs winter
##     (`0` people, tents struck to stone guy-rings, shuttered permanent Seed Store, bare drying frames, God's post);
##   - Camera preset keys `1..6` (Overview, Gate & God's Post, Seed Store & Drying Yard, Genepriest Pavilions,
##     Hearths Grove Edge & Steam Discs, Cooled Seep).

const XaDalabCamp := preload("res://xanadu/xa_dalab_camp.gd")

var camp: RefCounted = null
var season: String = "summer"
var _preset_pois: Array = []


func _parse_camp_cli() -> void:
	_parse_base_cli()
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		if a.begins_with("--season="):
			var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").to_lower()
			if v == "winter" or v == "summer":
				season = v


func _ready() -> void:
	_parse_camp_cli()
	# Godshearth floor station pressure: 1.03 atm (PLAN.md §7), subalpine +3,688 m
	_setup_sky_and_roots(XaDalabCamp.SITE_PX, 1.03, 10.2, 300.0)
	_enforce_zero_night_glow_fog()
	_setup_player_and_camera()
	walker.safe_margin = 0.02

	XaDalabCamp.warm_materials()
	camp = XaDalabCamp.new()
	camp.set("enable_crowd", enable_crowd)

	build_heightfield_terrain(XaDalabCamp.GRID_N, XaDalabCamp.GRID_CELL, Callable(camp, "height_at"), "riftrim", -99999.0, {
		"verdure": 0.44,
		"desert_variety": 0.22,
		"slope_soft": 3.0,
		"ground_tint": Vector3(0.78, 0.84, 0.72),
		"wet_color": Vector3(0.09, 0.20, 0.08),
		"wet_mix": 0.48,
	})

	var st: Dictionary = camp.call("build", town_root, Callable(self, "height_at"), season) as Dictionary
	_sync_stats(st)

	_preset_pois = [
		{
			"label": "1 · Grōv-Kāmp & Hearths Grove Overview",
			"eye": Vector3(58.0, height_at(58.0, 88.0) + 42.0, 88.0),
			"target": Vector3(0.0, height_at(0.0, -8.0) + 3.0, -8.0),
		},
		{
			"label": "2 · SE Gate & Carved Dalab God's Post (walk)",
			"walk": true,
			"walk_pos": Vector3(29.0, height_at(29.0, 44.0) + 0.35, 44.0),
			"yaw_deg": 32.0,
		},
		{
			"label": "3 · Central Seed Store & Shaded Drying Yard (walk)",
			"walk": true,
			"walk_pos": Vector3(0.0, height_at(0.0, 15.0) + 0.35, 15.0),
			"yaw_deg": 0.0,
		},
		{
			"label": "4 · Dalab Genepriest Pavilions (walk)",
			"walk": true,
			"walk_pos": Vector3(-8.0, height_at(-8.0, -9.0) + 0.35, -9.0),
			"yaw_deg": 25.0,
		},
		{
			"label": "5 · Hearths Grove Edge & Geothermal Steam Discs",
			"eye": Vector3(-16.0, height_at(-16.0, -76.0) + 12.5, -76.0),
			"target": Vector3(-24.0, height_at(-24.0, -132.0) + 6.5, -132.0),
		},
		{
			"label": "6 · Cooled Spring Seep & Ceramic Water Jars (walk)",
			"walk": true,
			"walk_pos": Vector3(27.0, height_at(27.0, -4.0) + 0.35, -4.0),
			"yaw_deg": -90.0,
		},
	]

	var season_cases: Array = [
		{"label": "Summer Expedition (40)", "path": "summer"},
		{"label": "Winter Struck (0)", "path": "winter"},
	]
	_setup_standard_hud(_preset_pois, season_cases, season)
	if ui != null:
		ui.case_selected.connect(func(c: String) -> void: set_season(c))

	_apply_cli_view_or_batch(Vector2(0.0, 15.0), 0.0)


func _enforce_zero_night_glow_fog() -> void:
	if sky != null and sky.env != null:
		var env: Environment = sky.env
		env.volumetric_fog_emission_energy = 0.0
		env.volumetric_fog_emission = Color(0.0, 0.0, 0.0)
		env.fog_sky_affect = 0.85


func _sync_stats(st: Dictionary) -> void:
	for k_v: Variant in st.keys():
		var k: String = str(k_v)
		stats[k] = st[k]


func set_season(new_season: String) -> void:
	season = "winter" if new_season == "winter" else "summer"
	if camp != null:
		camp.call("set_season", season)
		_sync_stats(camp.get("stats") as Dictionary)
	if ui != null:
		ui.set_custom_cases([
			{"label": "Summer Expedition (40)", "path": "summer"},
			{"label": "Winter Struck (0)", "path": "winter"},
		], season)


func apply_camera_preset(idx: int) -> void:
	if idx < 0 or idx >= _preset_pois.size():
		return
	var pd: Dictionary = _preset_pois[idx] as Dictionary
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd["walk_pos"] as Vector3
		walk_mode = true
		_place_walker(wp.x, wp.z, wp.y)
		yaw = deg_to_rad(float(pd.get("yaw_deg", 0.0)))
		pitch = deg_to_rad(float(pd.get("pitch_deg", -3.0)))
	else:
		walk_mode = false
		_look_from(pd["eye"] as Vector3, pd["target"] as Vector3)


func _unhandled_input(ev: InputEvent) -> void:
	super._unhandled_input(ev)
	if ev is InputEventKey:
		var kev := ev as InputEventKey
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_M:
				set_season("winter" if season == "summer" else "summer")
			elif kev.keycode >= KEY_1 and kev.keycode <= KEY_6:
				apply_camera_preset(int(kev.keycode - KEY_1))


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("season"):
		set_season(str(job["season"]))


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	if camp != null:
		var hr: float = float(sky.hour) if sky != null else 10.2
		camp.call("step_sim", dt, hr, cam.global_position if cam != null else Vector3.ZERO)


func _process(dt: float) -> void:
	_enforce_zero_night_glow_fog()
	var pop: int = int(stats.get("population", 0))
	var pr: int = int(stats.get("priests", 0))
	var hn: int = int(stats.get("hands", 0))
	var tn: int = int(stats.get("pitched_tents", 0))
	var extra: String = "Grōv-Kāmp · Dalab Genepriests' Grove Camp (px 835,1390 · %.0f m)\nSeason [%s · M]: %d people (%d priests, %d Thalaba hands) · Tents: %d" % [
		height_at(cam.global_position.x, cam.global_position.z),
		season.to_upper(), pop, pr, hn, tn,
	]
	_tick_shots_and_cam(dt, "GROV-KAMP · Dalab Grove Expedition", extra)
