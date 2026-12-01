extends "res://esper.gd"
## The Oidong Valley and the High Rift, Godot-native (the owner, 2026-12-01: "a combination of a high walled rift valley and a
## himalayan valley ... serene, safe, rugged yet idyllic, walled off from the world by the tall mountains on each side").
## Esper's scene (esper.gd) on a valley STATION: a place to stand, its ground Esper's rings (esper/es_ground.gd) baked by
## openworld/oidong-highrift/tools/bake_valley.py into godot/data/oidong-valley/<station>/, the valley's own far land past
## them (godot/data/oidong-valley/region: valley_land.py's eroded region at 500 m, drawn to 120 km) and the valley's ground
## layers (godot/data/ground_layers/oidong). Guari's benchmark pass is the model (godot/guari.gd): the climate pass on the
## ground, the weather cells' host, the volumetric clouds, the light rig by tier, the air's layers, the rain and the snow.
##   --at=<station>      the station: longsong (the default), cataract, or mirror (the High Rift, by Lake Verdigris)
##                       (godot/data/oidong-valley/<id>/ground.json)
##   --snow=permanent|lingering|winter|summer|none   the season's snow line (ground.json's climate; permanent by default)
##   --weather=clear|live   the eye's weather held fair (the default: the cells still shape the clouds), or the cells' own
##   --clouds=volumes|layers|off, --shot-pois=<dir>, --shot-hour=<h>   as Guari's
## Same CLI and --shot-batch as Esper's.
const ValleyHost := preload("res://oidong/ov_host.gd")
const WxHost := preload("res://krator/atmos_wx_host.gd")
const WeatherFx := preload("res://krator/weather_fx.gd")
const ValleyFlora := preload("res://oidong/ov_flora.gd")
const ValleySampler := preload("res://oidong/ov_sampler.gd")
const ValleyCataract := preload("res://oidong/ov_cataract.gd")
const ValleyShrine := preload("res://oidong/ov_shrine.gd")
const ValleyVillage := preload("res://oidong/ov_village.gd")
## the hamlets drawn at a station: [id, x, z] in its frame. Shar on the river's terrace north-east of Longsong is the site
## tools/valley_places.py proposes for it (godot/data/oidong-valley/places-proposal.json): a proposal drawn, nothing moved
const HAMLETS := {"longsong": [["shar", 1000.0, -1700.0]]}
const TestbedGrass := preload("res://krator/biome_testbed_grass.gd")
const WXCELLS := "res://data/atmos/wxcells.json"
const DATA := "res://data/oidong-valley/"

var station := "longsong"
var snow_mode := "permanent"
var weather_mode := "clear"
var cloud_quality := "volumes"
var shot_pois_dir := ""
var shot_hour := 13.0
var wx: Node = null
var weather_fx: Node3D = null
var air: Node = null
var look: Dictionary = {}
var flora: Node3D = null
var sampler: RefCounted = null
var grass: Node3D = null
var cataract: Node3D = null
var shrines: Array = []       # the shrines drawn (oidong/ov_shrine.gd): Node3D, each with meta "at"
var hamlets: Array = []       # the hamlets' plans (oidong/ov_village.gd plan()), each with "node" where the kit's pack drew it
var _pois_held := false
var _meta: Dictionary = {}


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--at="):
			station = a.get_slice("=", 1)
		elif a.begins_with("--snow="):
			snow_mode = a.get_slice("=", 1)
		elif a.begins_with("--weather="):
			weather_mode = a.get_slice("=", 1)
		elif a.begins_with("--clouds="):
			cloud_quality = a.get_slice("=", 1)
		elif a.begins_with("--shot-pois="):
			shot_pois_dir = a.get_slice("=", 1)
		elif a.begins_with("--shot-hour="):
			shot_hour = float(a.get_slice("=", 1))
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(_site_data_dir() + "ground.json"))
	if doc is Dictionary:
		_meta = doc


func _site_px() -> Vector2:
	var p: Array = _meta.get("px", [1228.88, 1621.23])
	return Vector2(float(p[0]), float(p[1]))


## the air at the seat: Esper's 1.45 at 763 m and Mantis's 1.81 at -1,071 m give a scale height of about 8.3 km
func _site_pressure() -> float:
	return 1.45 * exp(-(float(_meta.get("datum_m", 2090.0)) - 763.0) / 8300.0)


func _site_data_dir() -> String:
	return DATA + station + "/"


func _site_laid_file() -> String:
	return "laid.json"


func site_title() -> String:
	return "The Oidong Valley — %s" % str(_meta.get("name", station))


func site_subtitle() -> String:
	return "the Oidong Valley and the High Rift · the ground, the water and the air"


## the valley's air: clear mountain air, long views to both walls (--weather=live brings the cells' own mist and fog back), fair-weather
## cumulus over the walls. The distance takes the sky's colour (aerial perspective): the far ranges go blue
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.22
	sky.cloud_quality = cloud_quality
	# THE FOG'S DENSITY is the preset's own top-level key (krator/sky_model.gd reads P["fogDensity"], 0.00011 in the standard
	# preset): Esper's and Guari's scenes set it under "air", where nothing reads it, so they and this scene's first passes
	# ran at the standard's (20 km of it keeps a quarter of the light). Here: 60 km keeps over half
	if sky.preset is Dictionary:
		(sky.preset as Dictionary)["fogDensity"] = 0.000016
	sky._constants()
	sky._update()
	look = KratorLook.from_args(OS.get_cmdline_user_args())
	# the valley's mist is a dawn's thing, thin: the walls are the view (--mist=<k> still sets it)
	var mist_set := false
	for a: String in OS.get_cmdline_user_args():
		mist_set = mist_set or a.begins_with("--mist=") or a == "--no-mist"
	if not mist_set:
		look["mist"] = 0.35
	if sky.env != null and sky.sun != null:
		KratorLook.apply(look, sky.env, sky.sun, get_viewport())
		KratorLook.apply_sky(look, sky)
	if sky.env != null:
		(sky.env as Environment).fog_aerial_perspective = 0.5


func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "ValleyWorld"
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
	ground.set("lake_colour", Vector3(0.020, 0.075, 0.085))
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		ground.build(terrain_root, water_root)
		var mat: ShaderMaterial = ground.get("mat_ground")
		mat.set_shader_parameter("ground_tint", Vector3(1.0, 1.0, 1.0))
		mat.set_shader_parameter("desert_variety", 0.0)    # no desert pavement, drifts or rust on a meadow
		mat.set_shader_parameter("slope_soft", 2.4)
		mat.set_shader_parameter("strata_k", 1.0)          # the rift's flows and the high rock's beds on the faces
		mat.set_shader_parameter("strata_m", 11.0)
		mat.set_shader_parameter("rock_triplanar", 1.0)
		# the far land's rock (past the baked rings the shader has no rock of the valley's: its fallback is Guari's megabreccia)
		mat.set_shader_parameter("far_rock_a", Vector3(0.125, 0.115, 0.108))
		mat.set_shader_parameter("far_rock_b", Vector3(0.285, 0.270, 0.255))
		# THE MEADOW in the climate pass's cover (its tussock gold is Guari's puna): fresh pasture green and the paler
		# seeding grass, the dark of the hollows and the hedges, and the worn turf (the puna's bare soil patches are 290 m
		# across: brown there, they read as fields of earth under a sward that has not streamed in yet)
		mat.set_shader_parameter("puna_gold", Vector3(0.095, 0.185, 0.042))
		mat.set_shader_parameter("puna_straw", Vector3(0.205, 0.265, 0.060))
		mat.set_shader_parameter("puna_olive", Vector3(0.040, 0.095, 0.028))
		mat.set_shader_parameter("puna_soil", Vector3(0.062, 0.098, 0.036))
		mat.set_shader_parameter("wet_tint", Vector3(0.50, 0.72, 0.42))
		mat.set_shader_parameter("wet_color", Vector3(0.050, 0.130, 0.035))
		mat.set_shader_parameter("wet_mix", 0.55)
		mat.set_shader_parameter("wet_gloss", 0.05)
		if str(_meta.get("kit", "oidong")) == "highrift":
			# THE HIGH RIFT's ground: a dry, high steppe: tussock gold and straw, the olive of the damp swales, bare grit
			mat.set_shader_parameter("puna_gold", Vector3(0.215, 0.185, 0.055))
			mat.set_shader_parameter("puna_straw", Vector3(0.340, 0.285, 0.095))
			mat.set_shader_parameter("puna_olive", Vector3(0.085, 0.110, 0.040))
			mat.set_shader_parameter("puna_soil", Vector3(0.115, 0.088, 0.055))
		var clim: Dictionary = (ground.get("meta") as Dictionary).get("climate", {})
		if not clim.is_empty():
			mat.set_shader_parameter("climate_on", 1.0)
			mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 900.0)))
			mat.set_shader_parameter("site_temp", float(clim.get("tm", 11.0)))
			mat.set_shader_parameter("site_h", float((ground.get("meta") as Dictionary).get("datum_m", 2090.0)))
			var key: String = {"winter": "snowline_winter_m", "lingering": "snowline_m", "summer": "snowline_summer_m"}.get(snow_mode, "snowline_permanent_m")
			mat.set_shader_parameter("snow_line", 99999.0 if snow_mode == "none" else float(clim.get(key, 99999.0)))
			mat.set_shader_parameter("snow_soft", 220.0)
			metrics["snow_line"] = float(mat.get_shader_parameter("snow_line"))
		if _cli_ground_debug > 0:
			mat.set_shader_parameter("debug_mode", _cli_ground_debug)
		# THE CATARACT, where the station has one (ground.json `cataract`: the lip, the foot, the pool)
		var gm: Dictionary = ground.get("meta")
		if gm.get("cataract") is Dictionary:
			cataract = ValleyCataract.new()
			cataract.name = "Cataract"
			water_root.add_child(cataract)
			cataract.call("build", gm["cataract"])
			stats["cataract_tris"] = int((cataract.get("stats") as Dictionary)["curtain_tris"])
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	for k: String in ground.stats.keys():
		stats[k] = ground.stats[k]
	# the clouds' height over this ground (walk.gd's rule): the base 1,900 m over the floor, among the first benches' rims
	if metrics["ground_loaded"] and sky != null and sky.preset is Dictionary and (sky.preset as Dictionary).get("clouds") is Dictionary:
		var base_y: float = float((ground.get("meta") as Dictionary).get("datum_m", 0.0))
		(sky.preset["clouds"] as Dictionary)["height"] = maxf(1800.0, base_y + 1900.0)
		(sky.preset["clouds"] as Dictionary)["cirrusHeight"] = maxf(9000.0, base_y + 9500.0)
		sky._update()
	_setup_weather()
	if metrics["ground_loaded"] and not OS.get_cmdline_user_args().has("--no-shrines"):
		_setup_shrines()
	if metrics["ground_loaded"] and not OS.get_cmdline_user_args().has("--no-villages"):
		_setup_hamlets()
	town = EsperTown.new()
	town.set("laid", {"centre": [0.0, 0.0]})
	metrics["town_loaded"] = false


## THE WEATHER CELLS (krator/atmos_wx_host.gd: core/atmos's W5 cells on the Oidong's axes from kits/crops): the eye's weather
## into the Atmos autoload and the sky, their coverage map to the sky's volumes and the cloud shade on the ground
func _setup_weather() -> void:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(WXCELLS))
	if not (doc is Dictionary):
		return
	var D: Dictionary = doc
	var axes: Dictionary = (D.get("biomes", {}) as Dictionary).get("oidong", {"warmth": 0.25, "aridity": 0.34, "pressure": 1.0})
	wx = WxHost.new()
	wx.name = "WeatherCells"
	add_child(wx)
	wx.set("mode", weather_mode)
	var p := _site_px()
	wx.call("setup", D["preset"], {"seed": int(p.x) * 10000 + int(p.y), "climate": {"cold": true}, "axes": axes}, D.get("wind_base", [0.8, 0.35]), sky)
	wx.call("redraw_now", 0.0, 0.0)
	metrics["wx_cells"] = true


## THE SHRINES (oidong/ov_shrine.gd: a whitewashed chorten and its lines of prayer flags), where the land offers a place:
## on the highest ground within 1.8 km of the seat (a knoll over the meadow), and at the Cataract on the cauldron's rim a
## third of the way round from the fall. Never in water. A stand-in for the Order's own shrines until its kit exists
func _setup_shrines() -> void:
	var spots: Array = []
	var top := summit_near(0.0, 0.0, 1800.0, 40.0)
	if Vector2(top.x, top.z).length() < 120.0:
		top = Vector3(160.0, height_at(160.0, 90.0), 90.0)
	spots.append(top)
	if _meta.get("cataract") is Dictionary:
		var C: Dictionary = _meta["cataract"]
		var d := Vector3(float((C["dir"] as Array)[0]), 0.0, float((C["dir"] as Array)[1]))
		var pool := Vector3(float((C["pool"] as Array)[0]), 0.0, float((C["pool"] as Array)[2]))
		var p := pool + (-d).rotated(Vector3.UP, deg_to_rad(74.0)) * (float(C.get("pool_r", 500.0)) + 95.0)
		spots.append(Vector3(p.x, height_at(p.x, p.z), p.z))
	for sp_v: Variant in spots:
		var sp: Vector3 = sp_v
		if not (ground.call("lake_at", sp.x, sp.z) as Dictionary).is_empty() or float(ground.call("wet_at", sp.x, sp.z)) > 0.9:
			continue
		var g: Node3D = ValleyShrine.shrine(town_root, Vector3(sp.x, height_at(sp.x, sp.z), sp.z), Callable(self, "height_at"), 4, 11.0, 1.0, atan2(-sp.x, -sp.z))
		g.set_meta("at", Vector3(sp.x, height_at(sp.x, sp.z), sp.z))
		shrines.append(g)
	stats["shrines"] = shrines.size()


## THE HAMLETS (oidong/ov_village.gd: the Xanadu kit's houses along a lane, on the ground under them). The lane runs along
## the contour at its centre. With no kit pack in the checkout the plan is still made (the plants and the sward keep out of
## its footprints) and nothing is drawn: metrics.hamlets_drawn says which
func _setup_hamlets() -> void:
	var t0 := Time.get_ticks_msec()
	var drawn := 0
	for h_v: Variant in (HAMLETS.get(station, []) as Array):
		var h: Array = h_v
		var c := Vector2(float(h[1]), float(h[2]))
		var gx := height_at(c.x + 30.0, c.y) - height_at(c.x - 30.0, c.y)
		var gz := height_at(c.x, c.y + 30.0) - height_at(c.x, c.y - 30.0)
		var yaw := atan2(gx, -gz) if Vector2(gx, gz).length() > 0.3 else 0.3
		var P: Dictionary = ValleyVillage.plan(str(h[0]), c, yaw, Callable(self, "height_at"), Callable(ground, "wet_at"), Callable(ground, "lake_at"))
		P["id"] = str(h[0])
		if not _cli_no_desert:
			var node: Node3D = ValleyVillage.build(town_root, P["lots"])
			if node != null:
				P["node"] = node
				drawn += 1
		hamlets.append(P)
	metrics["hamlets"] = hamlets.size()
	metrics["hamlets_drawn"] = drawn
	metrics["hamlets_ms"] = Time.get_ticks_msec() - t0


## every hamlet's footprints, and a box round each hamlet for the quick test
func hamlet_keep_out() -> Array:
	var boxes: Array = []
	var near: Array = []
	for P_v: Variant in hamlets:
		var P: Dictionary = P_v
		boxes.append_array(P["boxes"] as Array)
		var c: Vector2 = P["centre"]
		near.append([c.x, c.y, 140.0])
	return [boxes, near]


func _setup_sim() -> void:
	pass


## THE VALLEY'S LIFE AND AIR: the plants (oidong/ov_flora.gd: the Oidong kit's and the High Rift's whole prototypes by belt),
## the meadow's sward (krator/biome_testbed_grass.gd on the valley's sampler, its valley-lush mode, wind-animated by the Atmos
## autoload), the weather's rain and lightning, the air's layers. --no-life leaves all of it out, --no-flora the plants
func _setup_desert() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-life"):
		return
	if not OS.get_cmdline_user_args().has("--no-flora"):
		var t0 := Time.get_ticks_msec()
		flora = ValleyFlora.new()
		flora.name = "ValleyFlora"
		flora_root.add_child(flora)
		var ko := hamlet_keep_out()
		flora.set("keep_out", ko[0])
		flora.set("keep_out_near", ko[1])
		metrics["flora_loaded"] = bool(flora.call("setup", self, ground, cam))
		metrics["flora_ms"] = Time.get_ticks_msec() - t0
		var t1 := Time.get_ticks_msec()
		sampler = ValleySampler.new(ground)
		sampler.set("keep_out", hamlet_keep_out()[0])
		if str(_meta.get("kit", "oidong")) == "highrift":
			sampler.set("biome_id", "highrift")          # the grass module's alpine turf (eco 3)
			sampler.set("grass_density", 0.5)
			sampler.set("grass_tint", Vector3(0.50, 0.44, 0.17))
			sampler.set("ground", ground)
		grass = TestbedGrass.new()
		grass.name = "MeadowSward"
		flora_root.add_child(grass)
		grass.call("bind", sampler, cam)
		metrics["grass_ms"] = Time.get_ticks_msec() - t1
	weather_fx = WeatherFx.new()
	weather_fx.name = "WeatherFx"
	weather_fx.set("cam", cam)
	add_child(weather_fx)
	air = KratorAir.make(look)
	add_child(air)


## the walls stand 40-70 km off and the far land runs to 120 km
func _setup_walker_and_camera() -> void:
	super._setup_walker_and_camera()
	cam.far = 220000.0


func _setup_hud() -> void:
	host = ValleyHost.new()
	host.name = "ValleyHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _apply_initial_view() -> void:
	if shot_pois_dir != "":
		_batch_jobs = []
		var i := 0
		for p_v: Variant in site_pois():
			var P: Dictionary = p_v
			var slug := str(P["label"]).to_lower().replace(" (walk)", "").replace("'", "").replace(",", "").replace(" ", "_").left(40)
			var J := {"out": shot_pois_dir.path_join("%02d_%s.png" % [i, slug]), "hour": float(P.get("hour", shot_hour)), "wait": 260}   # the sward and the plants stream in round each new eye
			if bool(P.get("walk", false)):
				var wp: Vector3 = P["walk_pos"]
				J["walk_pos"] = [wp.x, wp.z]
				J["yaw_deg"] = float(P.get("yaw_deg", 0.0))
				J["pitch_deg"] = float(P.get("pitch_deg", 2.0))
			else:
				var e: Vector3 = P["eye"]
				var t: Vector3 = P["target"]
				J["eye"] = [e.x, e.y, e.z]
				J["at"] = [t.x, t.y, t.z]
			_batch_jobs.append(J)
			i += 1
		# hold the batch until the plants stand (their rings are computed on a worker)
		if flora != null:
			_pois_held = true
			var jobs := _batch_jobs
			_batch_jobs = []
			super._apply_initial_view()
			_batch_jobs = jobs
			return
	if _cli_walk.x == INF:
		_cli_walk = Vector2(0.0, 0.0)
	if _cli_yaw == INF:
		_cli_yaw = deg_to_rad(180.0)
	super._apply_initial_view()


## the highest ground within r of a point (a lattice of `step`)
func summit_near(cx: float, cz: float, r: float, step: float = 160.0) -> Vector3:
	var best := Vector3(cx, height_at(cx, cz), cz)
	var x := cx - r
	while x <= cx + r:
		var z := cz - r
		while z <= cz + r:
			var h := height_at(x, z)
			if h > best.y and Vector2(x - cx, z - cz).length() <= r:
				best = Vector3(x, h, z)
			z += step
		x += step
	return best


## the nearest point of the station's river (ground.json streams_lines, the ov.river lines)
func river_near() -> Vector3:
	var best := Vector3(INF, 0, 0)
	for S_v: Variant in (_meta.get("streams_lines", []) as Array):
		var S: Dictionary = S_v
		if not str(S.get("id", "")).begins_with("ov.river."):
			continue
		for p_v: Variant in (S["pts"] as Array):
			var p: Array = p_v
			if best.x == INF or Vector2(float(p[0]), float(p[1])).length() < Vector2(best.x, best.z).length():
				best = Vector3(float(p[0]), float(p[2]), float(p[1]))
	return best


## the views, found on the baked ground (so a re-bake moves them with it)
func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var y0: float = y.call(0.0, 0.0)
	var hill := summit_near(0.0, 0.0, 9000.0)
	var out := [
		{"label": "Morning on the valley floor", "hour": 7.4, "eye": Vector3(0, y0 + 30.0, 0), "target": Vector3(-30000, y0 + 2500.0, -9000)},
		{"label": "The seat, looking to the south wall (walk)", "walk": true, "walk_pos": Vector3(0, 0, 0), "yaw_deg": 180.0, "pitch_deg": 6.0},
		{"label": "The seat, looking to the north wall (walk)", "walk": true, "walk_pos": Vector3(0, 0, 0), "yaw_deg": 0.0, "pitch_deg": 6.0},
		{"label": "Down the valley from 300 m over the seat", "eye": Vector3(0, y0 + 300.0, 0), "target": Vector3(-40000, y0 + 1200.0, -6000)},
		{"label": "Up the valley from 300 m over the seat", "eye": Vector3(0, y0 + 300.0, 0), "target": Vector3(40000, y0 + 1200.0, 8000)},
		{"label": "The valley from the foothills", "eye": Vector3(hill.x, hill.y + 12.0, hill.z), "target": Vector3(0, y0, 0)},
		{"label": "The valley from 4 km up", "eye": Vector3(-14000, y0 + 4000.0, 16000), "target": Vector3(4000, y0, -6000)},
	]
	if _meta.get("cataract") is Dictionary:
		var C: Dictionary = _meta["cataract"]
		var lip := Vector3(float((C["lip"] as Array)[0]), float((C["lip"] as Array)[1]), float((C["lip"] as Array)[2]))
		var foot := Vector3(float((C["foot"] as Array)[0]), float((C["foot"] as Array)[1]), float((C["foot"] as Array)[2]))
		var d := Vector3(float((C["dir"] as Array)[0]), 0.0, float((C["dir"] as Array)[1]))
		var side := Vector3(-d.z, 0.0, d.x)
		var mid := (lip + foot) * 0.5
		# from the table's edge beside the fall; from out over the ledge looking back at the whole fall; from the pool
		# on the rim a third of the way round the horseshoe from the fall, looking across the cauldron at it
		var pool := Vector3(float((C["pool"] as Array)[0]), float((C["pool"] as Array)[1]), float((C["pool"] as Array)[2]))
		# (the rim is not a circle: walked in from outside until the ground falls away, then two strides back)
		var dir1 := (-d).rotated(Vector3.UP, deg_to_rad(68.0))
		var r1 := float(C.get("pool_r", 500.0)) * 1.35
		var top_y: float = y.call(pool.x + dir1.x * r1, pool.z + dir1.z * r1)
		while r1 > 100.0 and y.call(pool.x + dir1.x * (r1 - 4.0), pool.z + dir1.z * (r1 - 4.0)) > top_y - 12.0:
			r1 -= 4.0
		var e1 := pool + dir1 * (r1 + 3.0)
		out = [
			{"label": "The Cataract from the table's edge", "eye": Vector3(e1.x, y.call(e1.x, e1.z) + 2.4, e1.z), "target": Vector3(lip.x + d.x * 120.0, lip.y - 330.0, lip.z + d.z * 120.0)},
			{"label": "The whole fall from over the ledge", "eye": lip + d * 2600.0 + side * 900.0 + Vector3(0, -350.0, 0), "target": mid},
			{"label": "The fall from the pool's shore", "eye": Vector3(foot.x + d.x * 520.0 + side.x * 260.0, foot.y + 12.0, foot.z + d.z * 520.0 + side.z * 260.0), "target": lip + Vector3(0, -500.0, 0)},
			{"label": "The table and the river going over, from above", "eye": lip - d * 1500.0 + side * 700.0 + Vector3(0, 520.0, 0), "target": lip + d * 300.0 + Vector3(0, -200.0, 0)},
			{"label": "Up the valley from the lip", "eye": lip - d * 60.0 + Vector3(0, 40.0, 0), "target": lip - d * 30000.0 + Vector3(0, 1800.0, 0)},
		] + out
	for g_v: Variant in shrines:
		var sp: Vector3 = (g_v as Node3D).get_meta("at")
		var off := Vector3(sp.x, 0.0, sp.z).normalized() * 17.0 if Vector2(sp.x, sp.z).length() > 1.0 else Vector3(17.0, 0.0, 0.0)
		out.append({"label": "A chorten and its flags", "eye": Vector3(sp.x + off.x + 4.0, sp.y + 2.4, sp.z + off.z - 3.0), "target": Vector3(sp.x, sp.y + 3.4, sp.z)})
	for P_v: Variant in hamlets:
		var P: Dictionary = P_v
		var la: Vector2 = (P["lane"] as Array)[0]
		var lb: Vector2 = (P["lane"] as Array)[1]
		var hc: Vector2 = P["centre"]
		var back := la + (la - lb).normalized() * 16.0
		out.append({"label": "The hamlet's lane (walk)", "walk": true, "walk_pos": Vector3(back.x, 0, back.y), "yaw_deg": rad_to_deg(atan2(-(lb.x - la.x), -(lb.y - la.y))), "pitch_deg": 2.0})
		out.append({"label": "The hamlet on the river's terrace", "eye": Vector3(hc.x - 150.0, y.call(hc.x, hc.y) + 46.0, hc.y + 120.0), "target": Vector3(hc.x, y.call(hc.x, hc.y) + 4.0, hc.y)})
	var rv := river_near()
	if rv.x != INF:
		out.append({"label": "The river", "eye": Vector3(rv.x + 90.0, rv.y + 9.0, rv.z + 60.0), "target": Vector3(rv.x - 600.0, rv.y + 40.0, rv.z - 300.0)})
	return out


func _process(dt: float) -> void:
	super._process(dt)
	if cam == null:
		return
	var cp := cam.global_position
	if _pois_held and (flora == null or bool(flora.get("ready_once"))):
		_pois_held = false
		_batch_i = -1
		_next_batch_job()
	var A := get_node_or_null("/root/Atmos")
	var W: Dictionary = A.get("W") if A != null else {}
	if air != null and sky != null:
		var wx_d: Dictionary = W if A != null and bool(A.get("weather_on")) else sky.weather
		air.call("update", sky.env, sky.sun, sky.state, float(sky.hour), wx_d, null, cp, dt, height_at(cp.x, cp.z))
