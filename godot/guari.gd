extends "res://esper.gd"
## Guari, the capital of the Principality of Tiguantin on the eastern highlands' puna (kits/guari/PLAN.md;
## biomes/ehighlands/PLAN-PLATEAU.md section 7). Esper's scene (esper.gd) on Guari's site: the sky at Guari's seat and its thin
## air, Esper's ground module on godot/data/guari (ground.json and its grids, baked by settlements/guari/tools/bake_ground.py;
## the far land the plateau region's, godot/data/ehighlands, and the ground's texture set godot/data/ground_layers/ehighlands,
## both named by ground.json), and the puna's plants (guari/gu_puna.gd, on Esper's desert module and the region's flora).
## Stage G1: the ground and the flora. Stage G6a: the town (guari/gu_town.gd from godot/data/guari/guari-laid.json, core/city
## baked in node by settlements/guari/bake_guari.js): the plaza, the huaca, the Four Benches' halls, the compounds, the tollhouse,
## drawn by the kit's builders (guari/gu_arch.gd); --no-town leaves it out. Same CLI and --shot-batch as Esper's.
const GuariPuna := preload("res://guari/gu_puna.gd")
const GuariTown := preload("res://guari/gu_town.gd")
const GuMaterials := preload("res://guari/gu_materials.gd")
const GuariHost := preload("res://guari/gu_host.gd")
const CloudDeck := preload("res://krator/clouddeck.gd")
const WxHost := preload("res://krator/atmos_wx_host.gd")
const KratorHeroStationRig := preload("res://krator/hero_station_rig.gd")
const GuariSim := preload("res://guari/gu_sim.gd")
const WXCELLS := "res://data/atmos/wxcells.json"
var hero_stations: Array = []

## the season's snow (--snow=lingering|winter|permanent|none): ground.json's lines from the model's temperatures (bake_ground.py)
var snow_mode := "lingering"
## the weather (--weather=live|clear): the cells' weather at the eye, or held clear with the cells still shaping the deck
var weather_mode := "live"
## the sky's clouds (--clouds=volumes|layers|off): the raymarched volumes (W6) by default
var cloud_quality := "volumes"
var wx: Node = null
## --shot-pois=<dir>: every point of interest (site_pois) shot to <dir>/<n>_<slug>.png at --shot-hour (13 by default: clear of
## the giant's eclipse round 10:00), then quit; the same views the host's menu offers
var shot_pois_dir := ""
var _pois_held := false
var shot_hour := 13.0
var deck: MeshInstance3D = null
## the town (G6a): built unless --no-town (the plateau kits' showcase stands its own pieces on the basin and sets it off)
var build_town := true


func _settlement_polity_id() -> String:
	return "guari"


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--snow="):
			snow_mode = a.get_slice("=", 1)
		elif a.begins_with("--weather="):
			weather_mode = a.get_slice("=", 1)
		elif a.begins_with("--clouds="):
			cloud_quality = a.get_slice("=", 1)
		elif a.begins_with("--shot-pois="):
			shot_pois_dir = a.get_slice("=", 1)
		elif a.begins_with("--shot-hour="):
			shot_hour = float(a.get_slice("=", 1))
		elif a == "--no-town":
			build_town = false


func _site_px() -> Vector2:
	return Vector2(1095.0, 911.0)


## the air at 3,500 m: Esper's 1.45 at 763 m and Mantis's 1.81 at -1,071 m give a scale height of about 8.3 km
func _site_pressure() -> float:
	return 1.04


func _site_data_dir() -> String:
	return "res://data/guari/"


func _site_laid_file() -> String:
	return "guari-laid.json"


func site_title() -> String:
	return "Guari — the capital of Tiguantin on the puna"


func site_subtitle() -> String:
	return "Guari, the Principality of Tiguantin's seat · G6a: the town on the puna"


## the puna's air: thin and clear, a little cloud from the cloud forest's edge to the west. The distance is the sky's colour
## (aerial perspective): the far blocks go blue and violet, as the altiplano's do, and read as far
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.16
	sky.cloud_quality = cloud_quality
	if sky.preset is Dictionary:
		(sky.preset as Dictionary)["fogDensity"] = 0.000016
	sky._constants()
	sky._update()
	# THE LIGHT RIG BY TIER (krator/look.gd: shadows, SSAO and SSIL, the anti-aliasing, the aerial perspective; --look=<tier>)
	look = KratorLook.from_args(OS.get_cmdline_user_args())
	if sky.env != null and sky.sun != null:
		KratorLook.apply(look, sky.env, sky.sun, get_viewport())
		KratorLook.apply_sky(look, sky)
	if sky.env != null:
		(sky.env as Environment).fog_aerial_perspective = 0.62


## G1: the ground only. The town module is not built (no laid town yet), but the host's map reads its laid centre, so it
## stands as an empty record at the seat
func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "GuariWorld"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "FloraRoot", "TownRoot", "WallRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	flora_root = world_root.get_node("FloraRoot")
	town_root = world_root.get_node("TownRoot")
	wall_root = world_root.get_node("WallRoot")
	people_root = world_root.get_node("PeopleRoot")
	ground = EsperGround.new()
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		ground.build(terrain_root, water_root)
		var mat: ShaderMaterial = ground.get("mat_ground")
		# the bofedales drawn toward the cushion bogs' deep green (the shader's own multiply cannot green pale turf)
		mat.set_shader_parameter("ground_tint", Vector3(1.0, 1.0, 1.0))   # the climate pass colours the puna itself
		mat.set_shader_parameter("desert_variety", 0.15)   # no desert pavement or drifts: a little of its rust stays
		mat.set_shader_parameter("slope_soft", 2.4)       # the blocks' faces turn to scree and rock gradually: no sawtooth
		mat.set_shader_parameter("strata_k", 1.0)         # each block's beds on its faces
		mat.set_shader_parameter("rock_triplanar", 1.0)   # the rock's grain on the faces from the side
		mat.set_shader_parameter("wet_tint", Vector3(0.40, 0.62, 0.30))
		mat.set_shader_parameter("wet_color", Vector3(0.07, 0.12, 0.03))
		mat.set_shader_parameter("wet_mix", 0.7)
		# THE CLIMATE PASS: the megabreccia's rocks, the cover thinning with the cold, the green where it is wet and warm, and
		# the season's snow (ground.json's climate: the model's temperatures carried up by the lapse rate)
		var clim: Dictionary = (ground.get("meta") as Dictionary).get("climate", {})
		if not clim.is_empty():
			mat.set_shader_parameter("climate_on", 1.0)
			mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 800.0)))
			mat.set_shader_parameter("site_temp", float(clim.get("tm", 7.0)))
			mat.set_shader_parameter("site_h", float((ground.get("meta") as Dictionary).get("datum_m", 3500.0)))
			var key: String = {"winter": "snowline_winter_m", "permanent": "snowline_permanent_m"}.get(snow_mode, "snowline_m")
			mat.set_shader_parameter("snow_line", 99999.0 if snow_mode == "none" else float(clim.get(key, 99999.0)))
			metrics["snow_line"] = float(mat.get_shader_parameter("snow_line"))
		if _cli_ground_debug > 0:
			mat.set_shader_parameter("debug_mode", _cli_ground_debug)
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	for k: String in ground.stats.keys():
		stats[k] = ground.stats[k]
	# THE CLOUDS' HEIGHT over this ground (walk.gd's rule): the presets' base is an altitude, and the plateau stands above it, so
	# from here the sky had no cumulus at all; the base 1,650 m over the seat, the cirrus 7,200 m
	if metrics["ground_loaded"] and sky != null and sky.preset is Dictionary and (sky.preset as Dictionary).get("clouds") is Dictionary:
		var base_y: float = float((ground.get("meta") as Dictionary).get("datum_m", 0.0))
		(sky.preset["clouds"] as Dictionary)["height"] = maxf(1800.0, base_y + 1650.0)
		(sky.preset["clouds"] as Dictionary)["cirrusHeight"] = maxf(9000.0, base_y + 7200.0)
		sky._update()
	_setup_clouds()
	# THE TOWN (G6a): the laid records, drawn chunk by chunk by the kit's builders; the puna's exclusion reads its zone
	town = GuariTown.new()
	metrics["town_loaded"] = false
	if build_town and metrics.get("ground_loaded", false) and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var t1 := Time.get_ticks_msec()
		var mats: Dictionary = GuMaterials.new().build(repo_root)
		set_meta("town_mats", mats)
		metrics["town_mats_ms"] = Time.get_ticks_msec() - t1
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		town.call("build_streets", town_root, repo_root, ground)
		if str(get_script().resource_path).ends_with("/guari.gd"):
			hero_stations = KratorHeroStationRig.place_world_stations(town_root, "guari", Callable(self, "height_at"))
			metrics["hero_stations"] = hero_stations.size()
		metrics["town_loaded"] = true
		for k3: String in (town.get("stats") as Dictionary).keys():
			stats["town_" + k3] = (town.get("stats") as Dictionary)[k3]


## THE CLOUD SEA under the western escarpment: core/atmos's cloud deck (krator/clouddeck.gd, shaders/clouddeck.gdshader: the
## page's own billow field, its CPU twin in the Atmos autoload) at 2,400 m, the cloud forest's orographic stratus over the
## lowlands (the model's 4,000 mm and Cfa at the escarpment's foot). The ground hides it wherever it stands above the deck, and
## the deck thins where the ground rises through it (its clearance texture, read off this scene's ground). Its grid reaches
## 40 km round the camera (the presets' 9 km is a page's near deck), so from the blocks the sea lies under the escarpment.
## THE WEATHER CELLS (krator/atmos_wx_host.gd: core/atmos's W5 cells, the plateau's axes from kits/crops): the eye's weather
## is the cells' (the Atmos autoload's W in mode live; the sky's cover, grey and fog), and their coverage map (the global
## atm_wx_map) thickens the deck under fog and cloud cells and thins it between them. --no-clouds leaves the deck out,
## --weather=clear holds the eye's weather clear
const CLOUD_DECK_M := 2400.0
## the deck's height here (a site on Guari's scene sets its own: Tiguantin Viejo's town stands in its cloud)
var cloud_deck_m := CLOUD_DECK_M
## the weather cells' climate axes and cold flag (kits/crops' axes; empty: the plateau's, wxcells.json "ehighlands")
var wx_axes: Dictionary = {}
var wx_cold := true


func _setup_clouds() -> void:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(WXCELLS))
	if doc is Dictionary:
		var D: Dictionary = doc
		var axes: Dictionary = (D.get("biomes", {}) as Dictionary).get("ehighlands", {"warmth": 0.1, "aridity": 0.44, "pressure": 0.6})
		if not wx_axes.is_empty():
			axes = wx_axes
		wx = WxHost.new()
		wx.name = "WeatherCells"
		add_child(wx)
		wx.set("mode", weather_mode)
		wx.call("setup", D["preset"], {"seed": 1095911, "climate": {"cold": wx_cold}, "axes": axes}, D.get("wind_base", [0.8, 0.35]), sky)
		wx.call("redraw_now", 0.0, 0.0)
		metrics["wx_cells"] = true
	if OS.get_cmdline_user_args().has("--no-clouds"):
		return
	var A := get_node_or_null("/root/Atmos")
	if A == null:
		return
	var P: Dictionary = (A.get("clouddeck") as Dictionary).duplicate(true)
	(P["mesh"] as Dictionary)["radius"] = 40000.0
	(P["mesh"] as Dictionary)["cells"] = 240
	deck = CloudDeck.new()
	deck.set("height_fn", Callable(self, "height_at"))
	var sd := Vector3(-0.6, 0.55, -0.4)
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		sd = (sky.state as Dictionary)["sunDir"]
	deck.call("setup", {"id": "gu.cloudsea", "y": cloud_deck_m, "sun": [sd.x, sd.y, sd.z]}, P)
	world_root.add_child(deck)
	stats["cloud_deck"] = 1


func _setup_sim() -> void:
	if not bool(metrics.get("town_loaded", false)) or town == null or OS.get_cmdline_user_args().has("--no-guari-sim") or OS.get_cmdline_user_args().has("--no-sim"):
		return
	var script_path := str(get_script().resource_path)
	if not (script_path.ends_with("/guari.gd") or script_path.ends_with("/ehighlands_open.gd")):
		return
	var t0 := Time.get_ticks_msec()
	var cr: Node3D = null
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd") and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "GuariSimCrowd"
		cr.set("external_sim_driven", true)
		cr.set("ground_fn", Callable(self, "height_at"))
		cr.set("cloth_hero_dist", 0.0)
		people_root.add_child(cr)
		crowd = cr
	var a: Array = GuariSim.adapt(town.get("laid") as Dictionary, Callable(self, "height_at"))
	var s := GuariSim.new()
	s.name = "GuariCitySim"
	s.set("budget_ms", GuariSim.TICK_MS)
	people_root.add_child(s)
	var day := float(sky.day) if sky != null else 30.0
	var hr := float(sky.hour) if sky != null else 9.5
	s.setup_simulation(a[0], a[1], day, hr, cr)
	var nf := {}
	if town_root != null:
		for b: Node in town_root.find_children("*", "CollisionObject3D", true, false):
			nf[(b as CollisionObject3D).get_rid()] = true
	for b2: Node in people_root.find_children("*", "CollisionObject3D", true, false):
		nf[(b2 as CollisionObject3D).get_rid()] = true
	s.set("not_floor", nf)
	sim = s
	metrics["sim_ms"] = Time.get_ticks_msec() - t0
	metrics["sim"] = s.call("city_report")


func _setup_talk() -> void:
	if crowd == null or sim == null:
		return
	talk = KratorNpcTalk.new()
	talk.name = "Talk"
	add_child(talk)
	talk.call("setup", crowd, cam, null)
	talk.set("sim_layer", sim)
	if sim.has_signal("trade_requested"):
		sim.connect("trade_requested", func(_pid: String) -> void: open_esper_trade())


## the puna's plants and stones (guari/gu_puna.gd)
func _setup_desert() -> void:
	if _cli_no_desert or not metrics.get("ground_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	desert = _make_flora()
	desert.name = "Puna"
	flora_root.add_child(desert)
	desert.setup(self, ground, cam)
	metrics["desert_ms"] = Time.get_ticks_msec() - t0
	_setup_life()


## the plants round the eye and the sward's sampler: the puna's here (a site on Guari's scene gives its own: Tiguantin Viejo's
## cloud forest)
func _make_flora() -> Node3D:
	return GuariPuna.new()


func _make_sampler() -> RefCounted:
	return PunaSampler.new(ground)


func _setup_hud() -> void:
	host = GuariHost.new()
	host.name = "GuariHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## the walker starts on the seat, looking west down the slope toward the cloud forest's edge
func _apply_initial_view() -> void:
	if shot_pois_dir != "":
		_batch_jobs = []
		var i := 0
		for p_v: Variant in site_pois():
			var P: Dictionary = p_v
			var slug := str(P["label"]).to_lower().replace(" (walk)", "").replace("'", "").replace(",", "").replace(" ", "_").left(40)
			# 150 frames a job: the flora rings rebuild on workers after the camera jumps, and on a loaded machine they take a while
			var J := {"out": shot_pois_dir.path_join("%02d_%s.png" % [i, slug]), "hour": float(P.get("hour", shot_hour)), "wait": 150}
			if bool(P.get("walk", false)):
				var wp: Vector3 = P["walk_pos"]
				J["walk_pos"] = [wp.x, wp.z]
				J["yaw_deg"] = float(P.get("yaw_deg", 0.0))
				J["pitch_deg"] = float(P.get("pitch_deg", -4.0))
			else:
				var e: Vector3 = P["eye"]
				var t: Vector3 = P["target"]
				J["eye"] = [e.x, e.y, e.z]
				J["at"] = [t.x, t.y, t.z]
			_batch_jobs.append(J)
			i += 1
		# hold the batch until the animals stand (esper.gd starts it below when it has jobs)
		_pois_held = true
		var jobs := _batch_jobs
		_batch_jobs = []
		super._apply_initial_view()
		_batch_jobs = jobs
		return
	if _cli_walk.x == INF:
		_cli_walk = Vector2(0.0, 0.0)
	if _cli_yaw == INF:
		_cli_yaw = deg_to_rad(90.0)
	super._apply_initial_view()


## the places the views are taken from, found on the baked ground (so a re-bake moves them with it)
## the highest ground within r of a point (a 48 m lattice)
func summit_near(cx: float, cz: float, r: float) -> Vector3:
	var best := Vector3(cx, height_at(cx, cz), cz)
	var x := cx - r
	while x <= cx + r:
		var z := cz - r
		while z <= cz + r:
			var h := height_at(x, z)
			if h > best.y and Vector2(x - cx, z - cz).length() <= r:
				best = Vector3(x, h, z)
			z += 48.0
		x += 48.0
	return best


## the nearest bofedal (wet, gentle ground) at least `min_r` from the seat, on rings 40 m apart
func bofedal_near(min_r: float) -> Vector3:
	var r := min_r
	while r < 2300.0:
		var n := int(TAU * r / 40.0)
		for k in range(n):
			var a := TAU * float(k) / float(n)
			var x := cos(a) * r
			var z := sin(a) * r
			if float(ground.call("wet_at", x, z)) > 0.85 and (ground.call("lake_at", x, z) as Dictionary).is_empty():
				# a bofedal is flat ground (not a laguna's bank): under 8 % over 8 m
				var h0 := height_at(x, z)
				if Vector2(height_at(x + 8.0, z) - h0, height_at(x, z + 8.0) - h0).length() / 8.0 < 0.08:
					return Vector3(x, h0, z)
		r += 40.0
	return Vector3(0.0, height_at(0.0, 0.0), 0.0)


## the laguna nearest the seat
func laguna_near() -> Dictionary:
	var best := {}
	var bd := 1e18
	for L_v: Variant in (ground.get("lakes") as Array):
		var L: Dictionary = L_v
		var d := Vector2(float(L["x"]), float(L["z"])).length()
		if d < bd:
			bd = d
			best = L
	return best


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var top := summit_near(0.0, 0.0, 4000.0)
	var bof := bofedal_near(500.0)
	var lg := laguna_near()
	var out := [
		{"label": "The seat in its basin (walk)", "walk": true, "walk_pos": Vector3(0, 0, 0), "yaw_deg": rad_to_deg(atan2(-(top.x), -(top.z)))},
		{"label": "The bofedal nearest the seat (walk)", "walk": true, "walk_pos": Vector3(bof.x, 0, bof.z), "yaw_deg": 0.0},
		{"label": "The basin from the blocks above it", "eye": Vector3(top.x, top.y + 6.0, top.z), "target": Vector3(0, y.call(0.0, 0.0), 0)},
		{"label": "The capital's basin from above", "eye": Vector3(-2200, y.call(0.0, 0.0) + 900.0, 2000), "target": Vector3(0, y.call(0.0, 0.0), 0)},
		{"label": "West over the blocks to the escarpment", "eye": Vector3(top.x, top.y + 30.0, top.z), "target": Vector3(-30000, y.call(-30000.0, 0.0), 0)},
	]
	if not lg.is_empty():
		var lx := float(lg["x"])
		var lz := float(lg["z"])
		out.append({"label": "A laguna in the blocks' hollow", "eye": Vector3(lx + 260.0, float(lg["level"]) + 14.0, lz + 200.0), "target": Vector3(lx - 400.0, float(lg["level"]) + 60.0, lz - 300.0)})

	# the flamingos: from 40 m off the nearest flock, at a heron's height over the water
	if fauna != null and not (fauna.get("flocks") as Array).is_empty():
		var fc: Vector3 = (fauna.get("flocks") as Array)[0]
		for F_v: Variant in (fauna.get("flocks") as Array):
			if Vector2((F_v as Vector3).x, (F_v as Vector3).z).length() < Vector2(fc.x, fc.z).length():
				fc = F_v
		out.append({"label": "Flamingos on the laguna", "eye": Vector3(fc.x + 26.0, fc.y + 1.8, fc.z + 17.0), "target": Vector3(fc.x, fc.y + 0.7, fc.z)})
		if OS.get_cmdline_user_args().has("--debug-flock"):
			out.append({"label": "The flock from above", "eye": Vector3(fc.x + 6.0, fc.y + 25.0, fc.z + 15.0), "target": Vector3(fc.x, fc.y, fc.z)})
			out.append({"label": "The flamingo close", "eye": Vector3(fc.x + 6.0, fc.y + 1.5, fc.z + 5.0), "target": Vector3(fc.x, fc.y + 0.9, fc.z)})
	# the llamas: standing among the nearest herd
	var herds: Array = get_meta("herds", [])
	if not herds.is_empty():
		var hc: Vector2 = herds[0]
		var hx := hc.x + 22.0
		var hz := hc.y + 16.0
		out.append({"label": "The Guari's llamas on the bofedal (walk)", "walk": true, "walk_pos": Vector3(hx, 0, hz), "yaw_deg": rad_to_deg(atan2(-(hc.x - hx), -(hc.y - hz))), "pitch_deg": -4.0})
	# the condors on the summit crag, and over the blocks west to the cloud sea under the escarpment
	out.append({"label": "The condors on the summit crag", "eye": Vector3(top.x - 18.0, top.y + 4.0, top.z + 14.0), "target": Vector3(top.x + 4.0, top.y + 1.0, top.z)})
	# the apacheta nearest the seat, from down its trail (the cairn against the sky on the crest)
	if apachetas != null and not (apachetas.get("cairns") as Array).is_empty():
		var near_c: Dictionary = (apachetas.get("cairns") as Array)[0]
		for C_v: Variant in (apachetas.get("cairns") as Array):
			if Vector2((C_v as Dictionary)["pos"].x, (C_v as Dictionary)["pos"].z).length() < Vector2(near_c["pos"].x, near_c["pos"].z).length():
				near_c = C_v
		var cp: Vector3 = near_c["pos"]
		var hd := float(near_c["heading"])
		var ex := cp.x - sin(hd) * 7.0 - cos(hd) * 1.0
		var ez := cp.z - cos(hd) * 7.0 + sin(hd) * 1.0
		out.append({"label": "An apacheta on the trail's crest", "eye": Vector3(ex, height_at(ex, ez) + 2.2, ez), "target": Vector3(cp.x, cp.y + 0.5, cp.z)})
	# the vicunas: from 40 m off the nearest band
	if fauna != null and not (fauna.get_meta("vicuna_bands", []) as Array).is_empty():
		var vb: Vector2 = (fauna.get_meta("vicuna_bands") as Array)[0]
		out.append({"label": "Vicunas on the open puna (walk)", "walk": true, "walk_pos": Vector3(vb.x + 32.0, 0, vb.y + 24.0), "yaw_deg": rad_to_deg(atan2(32.0, 24.0)), "pitch_deg": -3.0})
	# the cloud sea from the escarpment's lip: the first point west of the seat where the ground is within 500 m of the deck
	var lip_x := -9000.0
	while lip_x > -38000.0 and y.call(lip_x, 0.0) > cloud_deck_m + 500.0:
		lip_x -= 160.0
	var lx2 := lip_x + 1500.0
	out.append({"label": "The cloud sea from the escarpment's lip", "eye": Vector3(lx2, y.call(lx2, 0.0) + 40.0, 0.0), "target": Vector3(lip_x - 14000.0, cloud_deck_m, 2500.0)})
	# THE TOWN (G6a), first after the morning: the plaza and the huaca, the town from above, a lord's compound, a street
	if bool(metrics.get("town_loaded", false)):
		var laid: Dictionary = town.get("laid")
		var y0: float = y.call(0.0, 0.0)
		var hx := -96.3
		var hy: float = y.call(hx, 0.0)
		var tv: Array = [
			{"label": "The plaza and the huaca from the benches' halls", "eye": Vector3(30.0, y0 + 9.0, -38.0), "target": Vector3(hx, hy + 14.0, 0.0)},
			{"label": "Over the plaza from the huaca's shrine", "eye": Vector3(hx + 4.0, hy + 23.0, 6.0), "target": Vector3(60.0, y0 + 2.0, 10.0)},
			{"label": "Guari from above", "eye": Vector3(-520.0, y0 + 330.0, 560.0), "target": Vector3(0.0, y0, 0.0)},
		]
		for L_v: Variant in (laid.get("lots", []) as Array):
			var L: Dictionary = L_v
			if str(L["key"]) == "gu_cancha_lord":
				var f := Vector2(sin(float(L["ry"])), cos(float(L["ry"])))
				var e := Vector2(float(L["x"]), float(L["z"])) + f * 17.0 + Vector2(f.y, -f.x) * 6.0
				tv.append({"label": "A lord's compound by the plaza", "eye": Vector3(e.x, y.call(e.x, e.y) + 4.5, e.y), "target": Vector3(float(L["x"]), float(L["y"]) + 2.0, float(L["z"]))})
				break
		for w_v: Variant in (laid.get("ways", []) as Array):
			var w: Dictionary = w_v
			var wp: Array = w["pts"]
			if str(w["cls"]) == "main" and wp.size() >= 3:
				var a := Vector2(float(wp[0][0]), float(wp[0][1]))
				var b := Vector2(float(wp[1][0]), float(wp[1][1]))
				if a.length() > 140.0 and a.length() < 320.0:
					tv.append({"label": "A street of compounds (walk)", "walk": true, "walk_pos": Vector3(a.x, 0.0, a.y), "yaw_deg": rad_to_deg(atan2(-(b.x - a.x), -(b.y - a.y))), "pitch_deg": -3.0})
					break
		# outside: the storehouses on the rise, a canal with its terraces below it
		var stores: Array = laid.get("stores", [])
		if not stores.is_empty():
			var q: Dictionary = stores[int(stores.size() / 2)]
			var qp := Vector2(float(q["x"]), float(q["z"]))
			var e2 := qp * 0.93 + Vector2(qp.y, -qp.x).normalized() * 14.0
			tv.append({"label": "The storehouses on the rise north of the town", "eye": Vector3(e2.x, y.call(e2.x, e2.y) + 6.0, e2.y), "target": Vector3(qp.x, float(q["y"]) + 2.0, qp.y)})
		if laid.get("spring") is Dictionary:
			var hs: Dictionary = (laid["spring"] as Dictionary)["house"]
			var bs: Dictionary = (laid["spring"] as Dictionary)["basin"]
			var dn := Vector2(sin(float(hs["yaw"])), cos(float(hs["yaw"])))
			var e4 := Vector2(float(hs["x"]), float(hs["z"])) + dn * 14.0 + Vector2(dn.y, -dn.x) * 7.0
			tv.append({"label": "The spring-house at the foot of the northern blocks", "eye": Vector3(e4.x, y.call(e4.x, e4.y) + 2.6, e4.y), "target": Vector3(float(hs["x"]), float(hs["y"]) + 1.4, float(hs["z"]))})
			tv.append({"label": "The spring's canal down the north road to the plaza", "eye": Vector3(float(bs["x"]) + 7.0, float(bs["y"]) + 3.2, float(bs["z"]) + 9.0), "target": Vector3(float(bs["x"]), float(bs["y"]) + 1.0, float(bs["z"]) - 40.0)})
		# the country (G6c): a herders' hamlet from its road, and the south road leaving the town toward Qoripata
		for h_v: Variant in (laid.get("hamlets", []) as Array):
			var h: Dictionary = h_v
			if h.has("site") and str(h.get("focus", "")) == "ranch":
				var hs2 := Vector2(float(h["site"]["x"]), float(h["site"]["z"]))
				var lk := Vector2(float(h["link"]["x"]), float(h["link"]["z"]))
				var e5 := hs2 + (lk - hs2).normalized() * 70.0 + (lk - hs2).normalized().orthogonal() * 25.0
				tv.append({"label": "A herders' hamlet by its bofedal", "eye": Vector3(e5.x, y.call(e5.x, e5.y) + 9.0, e5.y), "target": Vector3(hs2.x, y.call(hs2.x, hs2.y) + 2.0, hs2.y)})
				break
		for r_v: Variant in (laid.get("roads_out", []) as Array):
			var r: Dictionary = r_v
			if str(r.get("to", "")) == "Qoripata" and (r.get("pts", []) as Array).size() > 30:
				var rp: Array = r["pts"]
				var a6 := Vector2(float(rp[3][0]), float(rp[3][1]))
				var b6 := Vector2(float(rp[30][0]), float(rp[30][1]))
				tv.append({"label": "The south road leaving for Qoripata", "eye": Vector3(a6.x, y.call(a6.x, a6.y) + 6.0, a6.y), "target": Vector3(b6.x, y.call(b6.x, b6.y), b6.y)})
				break
		var ters: Array = laid.get("terraces", [])
		if not ters.is_empty():
			var t: Dictionary = ters[0]
			var tp := Vector2(float(t["x"]), float(t["z"]))
			var nd := Vector2(sin(float(t["yaw"])), cos(float(t["yaw"])))
			var e3 := tp + nd * 22.0 + Vector2(nd.y, -nd.x) * 18.0
			tv.append({"label": "A canal and its terraces", "eye": Vector3(e3.x, y.call(e3.x, e3.y) + 7.0, e3.y), "target": Vector3(tp.x - nd.x * 20.0, float(t["y"]) + 3.0, tp.y - nd.y * 20.0)})
		for i in range(tv.size()):
			out.insert(i, tv[i])
	# the morning first: a shot batch runs its jobs in order, and a job that turns the clock back from noon to dawn drew black
	# (the sky's state after the jump); forward from the morning it draws as it should
	out.push_front({"label": "Morning over the blocks", "hour": 7.6, "eye": Vector3(top.x, top.y + 20.0, top.z), "target": Vector3(-4000.0, y.call(-4000.0, 1500.0), 1500.0)})
	return out


## THE PLATEAU'S LIFE AND AIR (the owner, 2026-12-01: "implement EVERYTHING applicable that has an available Godot port"):
##   the sward       krator/biome_testbed_grass.gd on the puna's sampler (guari/gu_sampler.gd): the golden-steppe tussock sward,
##                   its plumes and underfoot, wind-animated by the Atmos autoload, streamed round the camera
##   the landforms   krator/biome_testbed_landforms.gd on the same sampler, breccia kind: the megabreccia's crags, the cliff
##                   buttresses and ribs, the talus at the slopes' toes (re-centred when the camera has gone 1.5 km)
##   the animals     guari/gu_fauna.gd: the Guari's llama herds on the bofedales, wild vicuna bands, flamingos on the lagunas,
##                   viscachas, condors and a puma, rigged at run time (krator/fauna_autorig.gd) and living round the eye
##   the weather     krator/weather_fx.gd (the rain and the lightning of the Atmos weather, which the cells drive) and the snow
##                   (Skywatch's alpine snow emitter, its rate the cells' snow at the eye)
##   the air         krator/kair.gd (the air's layers: the mist, the fog, the wet) and krator/look.gd (the light rig by tier)
##   the trails      guari/gu_apacheta.gd: the trails out of the seat (settlements/guari/tools/bake_trails.py) and an apacheta,
##                   the travellers' cairn, wherever one tops a crest
## --no-life leaves all of it out (the ground alone)
const PunaSampler := preload("res://guari/gu_sampler.gd")
const GuariFauna := preload("res://guari/gu_fauna.gd")
const GuariApacheta := preload("res://guari/gu_apacheta.gd")
const TestbedGrass := preload("res://krator/biome_testbed_grass.gd")
const TestbedLandforms := preload("res://krator/biome_testbed_landforms.gd")
const WeatherFx := preload("res://krator/weather_fx.gd")

var sampler: RefCounted = null
var grass: Node3D = null
var landforms: Node3D = null
var fauna: RefCounted = null
var weather_fx: Node3D = null
var snow_fx: GPUParticles3D = null
var air: Node = null
var look: Dictionary = {}
var apachetas: Node3D = null
var _lf_centre := Vector3.ZERO


func _setup_life() -> void:
	if OS.get_cmdline_user_args().has("--no-life") or not metrics.get("ground_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	sampler = _make_sampler()
	sampler.set("excl", desert)
	grass = TestbedGrass.new()
	grass.name = "PunaSward"
	flora_root.add_child(grass)
	grass.call("bind", sampler, cam)
	metrics["grass_ms"] = Time.get_ticks_msec() - t0
	var t1 := Time.get_ticks_msec()
	landforms = TestbedLandforms.new()
	landforms.name = "Megabreccia"
	flora_root.add_child(landforms)
	_lf_centre = Vector3(0.0, height_at(0.0, 0.0), 0.0)
	landforms.call("bind", sampler, _lf_centre)
	metrics["landforms_ms"] = Time.get_ticks_msec() - t1
	var t2 := Time.get_ticks_msec()
	_setup_fauna()
	metrics["fauna_ms"] = Time.get_ticks_msec() - t2
	# the trails out of the seat and the apachetas on their crests (Guari only; child scenes supply their own roads/cairns)
	if str(get_script().resource_path).ends_with("/guari.gd"):
		var t3 := Time.get_ticks_msec()
		apachetas = GuariApacheta.new()
		apachetas.name = "Trails"
		world_root.add_child(apachetas)
		apachetas.call("build", self, ground)
		metrics["apacheta_ms"] = Time.get_ticks_msec() - t3
	# the weather's rain and lightning, and the snow
	weather_fx = WeatherFx.new()
	weather_fx.name = "WeatherFx"
	weather_fx.set("cam", cam)
	add_child(weather_fx)
	snow_fx = _make_snow()
	add_child(snow_fx)
	# the air's layers, after the light rig
	air = KratorAir.make(look)
	add_child(air)
	stats["life_ms"] = Time.get_ticks_msec() - t0


func _setup_fauna() -> void:
	fauna = GuariFauna.new()
	fauna.call("build", self, ground, flora_root)


## the alpine snow emitter (skywatch.gd's, the same numbers), riding the camera; its rate the cells' snow at the eye
func _make_snow() -> GPUParticles3D:
	var sp := GPUParticles3D.new()
	sp.name = "Snowfall"
	sp.amount = 5200
	sp.lifetime = 4.6
	sp.preprocess = 2.5
	sp.local_coords = false
	sp.visibility_aabb = AABB(Vector3(-95.0, -70.0, -95.0), Vector3(190.0, 140.0, 190.0))
	var spm := ParticleProcessMaterial.new()
	spm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spm.emission_box_extents = Vector3(48.0, 22.0, 48.0)
	spm.direction = Vector3(0.28, -1.0, 0.14).normalized()
	spm.spread = 18.0
	spm.initial_velocity_min = 4.2
	spm.initial_velocity_max = 7.6
	spm.gravity = Vector3(0.0, -1.2, 0.0)
	spm.turbulence_enabled = true
	spm.turbulence_noise_strength = 1.6
	spm.turbulence_noise_scale = 3.2
	sp.process_material = spm
	var sq := QuadMesh.new()
	sq.size = Vector2(0.11, 0.11)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_color = Color(0.95, 0.98, 1.0, 0.86)
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sq.material = smat
	sp.draw_pass_1 = sq
	sp.emitting = false
	return sp


func _process(dt: float) -> void:
	if crowd != null and _batch_wait > 0 and _batch_wait < 30 and int(crowd.get("_spawn_cursor")) < (crowd.get("spawn_specs") as Array).size():
		_batch_wait = 30
	super._process(dt)
	if cam == null:
		return
	var cp := cam.global_position
	if fauna != null:
		fauna.call("poll")
		if fauna.has_method("update"):
			fauna.call("update", cp, dt)
	# a --shot-pois batch held until the animals stand (their pack loads on a worker)
	if _pois_held and (fauna == null or bool(fauna.get("ready"))):
		_pois_held = false
		_batch_i = -1
		_next_batch_job()
	var A := get_node_or_null("/root/Atmos")
	var W: Dictionary = A.get("W") if A != null else {}
	if snow_fx != null:
		var s := float(W.get("snow", 0.0))
		snow_fx.global_position = cp + Vector3(0.0, 14.0, 0.0)
		snow_fx.emitting = s > 0.04
		snow_fx.amount_ratio = clampf(s * 1.6, 0.05, 1.0)
	if air != null and sky != null:
		var wx_d: Dictionary = W if A != null and bool(A.get("weather_on")) else sky.weather
		air.call("update", sky.env, sky.sun, sky.state, float(sky.hour), wx_d, null, cp, dt, height_at(cp.x, cp.z))
	if landforms != null and Vector2(cp.x - _lf_centre.x, cp.z - _lf_centre.z).length() > 1500.0:
		_lf_centre = Vector3(cp.x, height_at(cp.x, cp.z), cp.z)
		landforms.call("rebuild_for_station", _lf_centre)
