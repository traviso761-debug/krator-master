extends "res://xanadu/xa_scene_base.gd"
## Kāmp — The Rare Devisers' Semi-Permanent Expedition Camp at Godshearth (`res://devisers_camp.tscn`, `settlements/devisers-camp/PLAN.md`).
## Sited at `px [839, 1398]` (`+3,625 m`), on the south shore of the hot caldera lake & the *Āirã Siṭrīm* warm outlet river:
##   - Sky-coupled `XaSceneBase` atmosphere (`volumetric_fog_emission_energy = 0.0`, zero night-glow fog floor);
##   - `[M]` key, UI season dropdown, or `--season=summer|winter` toggles summer (`150` people: `30` Theodiga Rare Devisers,
##     assayers & guards + `120` Thalaba sulfur diggers, lava-tube crystal haulers, muleteers & bathers across `32` ordered
##     rows of `tn-dress-xanadu` silk pavilions & plain canvas tents) vs winter (`7` winter keepers garrisoning the shuttered
##     Counting House, Watch Tower & steaming *Bāṭh* with all summer tent rows struck to stone guy-rings & gravel pads);
##   - Camera preset keys `1..6` (Overview, South Gate & Imperial Decree Shrine, Counting House & Silk Tent Field,
##     `tube_god_ssw_14` Lava-Tube Mouth, Warm-Outlet Bathhouse *Bāṭh* & Pack-Bridge, Hot Caldera Lake & Fumarole Diggings).

const XaDevisersCamp := preload("res://xanadu/xa_devisers_camp.gd")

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
	# Godshearth caldera floor pressure: 1.04 atm (PLAN.md §1, +3,625 m)
	_setup_sky_and_roots(XaDevisersCamp.SITE_PX, 1.04, 10.4, 340.0)
	_enforce_zero_night_glow_fog()
	_setup_player_and_camera()
	walker.safe_margin = 0.02

	XaDevisersCamp.warm_materials()
	camp = XaDevisersCamp.new()
	camp.set("enable_crowd", enable_crowd)

	build_heightfield_terrain(XaDevisersCamp.GRID_N, XaDevisersCamp.GRID_CELL, Callable(camp, "height_at"), "xanadu", XaDevisersCamp.LAKE_WATER_Y, {
		"verdure": 0.48,
		"desert_variety": 0.22,
		"slope_soft": 3.1,
		"ground_tint": Vector3(0.80, 0.86, 0.72),
		"wet_color": Vector3(0.08, 0.20, 0.09),
		"wet_mix": 0.52,
	})

	var st: Dictionary = camp.call("build", town_root, Callable(self, "height_at"), season) as Dictionary
	_sync_stats(st)

	_preset_pois = [
		{
			"label": "1 · Kāmp, Hot Caldera Lake & Āirã Siṭrīm Overview",
			"eye": Vector3(-86.0, height_at(-86.0, 118.0) + 54.0, 118.0),
			"target": Vector3(8.0, height_at(8.0, -14.0) + 4.0, -14.0),
		},
		{
			"label": "2 · South Gate & Imperial Decree Shrine (walk)",
			"walk": true,
			"walk_pos": Vector3(1.5, height_at(1.5, 86.0) + 0.35, 86.0),
			"yaw_deg": 18.0,
		},
		{
			"label": "3 · Counting House, Rarities Strongroom & Silk Pavilions (walk)",
			"walk": true,
			"walk_pos": Vector3(1.5, height_at(1.5, 6.0) + 0.35, 6.0),
			"yaw_deg": 0.0,
		},
		{
			"label": "4 · tube_god_ssw_14 Pyroduct Lava-Tube Mouth & Winch (walk)",
			"walk": true,
			"walk_pos": Vector3(118.0, height_at(118.0, -8.0) + 0.35, -8.0),
			"yaw_deg": -90.0,
		},
		{
			"label": "5 · Warm-Outlet Bathhouse (Bāṭh) & Āirã Siṭrīm Pack-Bridge (walk)",
			"walk": true,
			"walk_pos": Vector3(-36.0, height_at(-36.0, -18.0) + 0.35, -18.0),
			"yaw_deg": 90.0,
		},
		{
			"label": "6 · Hot Caldera Lake Rim & Fumarole Sulfur Diggings",
			"eye": Vector3(-76.0, height_at(-76.0, -72.0) + 16.0, -72.0),
			"target": Vector3(-38.0, XaDevisersCamp.LAKE_WATER_Y + 1.0, -135.0),
		},
	]

	var season_cases: Array = [
		{"label": "Summer Expedition (150)", "path": "summer"},
		{"label": "Winter Keepers (7)", "path": "winter"},
	]
	_setup_standard_hud(_preset_pois, season_cases, season)
	if ui != null:
		ui.case_selected.connect(func(c: String) -> void: set_season(c))

	_apply_cli_view_or_batch(Vector2(1.5, 6.0), 0.0)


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
			{"label": "Summer Expedition (150)", "path": "summer"},
			{"label": "Winter Keepers (7)", "path": "winter"},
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
		var hr: float = float(sky.hour) if sky != null else 10.4
		camp.call("step_sim", dt, hr, cam.global_position if cam != null else Vector3.ZERO)


func _process(dt: float) -> void:
	_enforce_zero_night_glow_fog()
	var pop: int = int(stats.get("population", 0))
	var tn: int = int(stats.get("pitched_tents", 0))
	var mules: int = int(stats.get("pack_mules", 0))
	var extra: String = "Kāmp · Rare Devisers' Godshearth Camp (px 839,1398 · %.0f m)\nSeason [%s · M]: %d people · Tents: %d · Pack Mules: %d · Lava Tube: tube_god_ssw_14" % [
		height_at(cam.global_position.x, cam.global_position.z),
		season.to_upper(), pop, tn, mules,
	]
	_tick_shots_and_cam(dt, "KAMP · Rare Devisers' Godshearth Camp", extra)
