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
const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const WxHost := preload("res://krator/atmos_wx_host.gd")
const WeatherFx := preload("res://krator/weather_fx.gd")
const ValleyFlora := preload("res://oidong/ov_flora.gd")
const ValleySampler := preload("res://oidong/ov_sampler.gd")
const ValleyCataract := preload("res://oidong/ov_cataract.gd")
const ValleyShrine := preload("res://oidong/ov_shrine.gd")
const ValleyVillage := preload("res://oidong/ov_village.gd")
const ValleyMonastery := preload("res://oidong/ov_monastery.gd")
const ValleyMonasterySim := preload("res://oidong/ov_monastery_sim.gd")
const ValleyMonasteryEcon := preload("res://oidong/ov_monastery_econ.gd")
const ValleyMonasteryAffairs := preload("res://oidong/ov_monastery_affairs.gd")
const ValleyMonasteryOps := preload("res://oidong/ov_monastery_ops.gd")
const ValleyMonasteryCham := preload("res://oidong/ov_monastery_cham.gd")
const ValleyMonasteryHud := preload("res://oidong/ov_monastery_hud.gd")
const ValleyMonasteryInteract := preload("res://oidong/ov_monastery_interact.gd")
const ValleyMonasteryAudio := preload("res://oidong/ov_monastery_audio.gd")
const KSimWorldPolitiesScript := preload("res://krator/sim/ksim_world_polities.gd")
const KGame := preload("res://krator/kgame.gd")
const KGameSession := preload("res://krator/kgame_session.gd")
const KOrigins := preload("res://krator/korigins.gd")
const XsTowns := preload("res://xsphere/xs_towns.gd")
## A station's hamlets and shrines are its own file, <station>/hamlets.json (openworld/oidong-highrift/tools/valley_places.py:
## the sites the baked ground picks out for Longsong's fifteen villages by what their names mean; PROPOSALS drawn, nothing moved)
const TestbedGrass := preload("res://krator/biome_testbed_grass.gd")
const Wildflowers := preload("res://krator/wildflowers/wildflowers.gd")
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
var wildflowers: Node3D = null
var monastery: RefCounted = null      # oidong/ov_monastery.gd: Longsong's own house, seated at the seat
var monastery_sim: Node3D = null      # oidong/ov_monastery_sim.gd: Longsong's people, schedules & crowd embodiment
var monastery_econ: Node3D = null     # oidong/ov_monastery_econ.gd: double-entry ledger, workshops, carts & yak caravans
var monastery_affairs: Node3D = null  # oidong/ov_monastery_affairs.gd: worship, study, training, diplomacy & Order affairs
var monastery_ops: Node3D = null      # oidong/ov_monastery_ops.gd: Radio Room, Global Operations, Qiblai/Prismatic Orders & Shingkha Geomancers' Lodge
var monastery_cham: Node3D = null     # oidong/ov_monastery_cham.gd: Annual Masked Cham Dance of the Cataclysm (pilgrimage festival)
var monastery_hud: CanvasLayer = null # oidong/ov_monastery_hud.gd: Order Operations & Chronicle drawer [M] + fast-travel
var monastery_interact: RefCounted = null # oidong/ov_monastery_interact.gd: World-space [E] proximity interactions
# (TradeWindow, _trade_layer and _trade_win, the market's trade screen, are esper.gd's: this scene extends it)
var monastery_audio: RefCounted = null    # oidong/ov_monastery_audio.gd: Procedural monastery bells, Vault hum, anomaly chime & Cham drum
var monastery_polities: RefCounted = null # krator/sim/ksim_world_polities.gd: Shared Krator faction & interchangeable governance graph
var monastery_governance: RefCounted = null # krator/sim/ksim_governance.gd: Longsong's MONASTIC_COUNCIL governance instance
var monastery_views := false          # --monastery-views: the shot list is the monastery's own views
var _keep_out: Array = []          # hamlet_keep_out(), made once
var _tree_clear: Array = []        # [x, z, ry, half_x, half_z, margin]: no wild tree in a box grown by margin (the monastery's walls)
const MONASTERY_TREE_CLEAR := 30.0
var cataract: Node3D = null
var shrines: Array = []       # the shrines drawn (oidong/ov_shrine.gd): Node3D, each with meta "at"
var hamlets: Array = []       # the hamlets' plans (oidong/ov_village.gd plan()), each with "node" where the kit's pack drew it
var village_fauna: RefCounted = null # live peaceful Oidong yard & pond fauna (ov_village.gd populate_hamlet_fauna)
var _pois_held := false
var _places: Dictionary = {}      # <station>/hamlets.json, {} where the station has none
var fields: MeshInstance3D = null
var _meta: Dictionary = {}
## a game opened here (krator/kgame.gd: New Game's History Monk Novice starts at Longsong, or Load Game; --game=<slot>):
## its record, and the session that stands the player in the party with its kit ({} and null for a gallery page)
var game: Dictionary = {}
var game_session: CanvasLayer = null


func _settlement_polity_id() -> String:
	return "longsong_monastery"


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
		elif a == "--monastery-views":
			monastery_views = true
		elif a.begins_with("--shot-hour="):
			shot_hour = float(a.get_slice("=", 1))
	game = KGame.for_scene()
	if not game.is_empty():
		station = KGame.station_or(station)
		var gl: Dictionary = game.get("location", {})
		if gl.get("pos") is Array and (gl["pos"] as Array).size() == 3:
			_cli_walk = Vector2(float(gl["pos"][0]), float(gl["pos"][2]))
			_cli_yaw = float(gl.get("yaw", 0.0))
		if game.get("hour") != null:
			_cli_hour = float(game["hour"])
		if game.get("day") != null:
			_cli_day = float(game["day"])
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(_site_data_dir() + "ground.json"))
	if doc is Dictionary:
		_meta = doc
	if FileAccess.file_exists(_site_data_dir() + "hamlets.json"):
		var pd: Variant = JSON.parse_string(FileAccess.get_file_as_string(_site_data_dir() + "hamlets.json"))
		if pd is Dictionary:
			_places = pd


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
	if metrics["ground_loaded"] and not OS.get_cmdline_user_args().has("--no-monastery"):
		_setup_monastery()
	if metrics["ground_loaded"] and not OS.get_cmdline_user_args().has("--no-villages"):
		_setup_hamlets()
	if metrics["ground_loaded"] and not OS.get_cmdline_user_args().has("--no-shrines"):
		_setup_shrines()
	town = EsperTown.new()
	town.set("laid", {"centre": [0.0, 0.0]})
	metrics["town_loaded"] = false
	_setup_sim()


## THE MONASTERY (oidong/ov_monastery.gd): Longsong's own house, its Godot case seated at the seat on the site the
## station's bake laid (ground.json `monastery`). --no-monastery leaves it out; a checkout without the case draws none
## (metrics.monastery says which). The sun and the giant light the outdoor layer only: the rooms have their own light
func _setup_monastery() -> void:
	var mm: Variant = _meta.get("monastery")
	metrics["monastery"] = false
	if not (mm is Dictionary) or not ValleyMonastery.present(mm as Dictionary):
		return
	var t0 := Time.get_ticks_msec()
	var mo := ValleyMonastery.new()
	if not mo.build(town_root, mm as Dictionary):
		return
	monastery = mo
	metrics["monastery"] = true
	metrics["monastery_ground_lowered"] = mo.punch_ground(find_child("GroundCollision", true, false))
	# its navmesh, baked once by godot/tools/bake_monastery_nav.gd (not in a checkout that has not run it)
	metrics["monastery_nav_polygons"] = mo.add_nav(ValleyMonastery.load_nav())
	metrics["monastery_ms"] = Time.get_ticks_msec() - t0
	metrics["monastery_rooms"] = int((mo.stats as Dictionary).get("rooms", 0))
	_narrow_walker()
	if sky != null:
		if sky.sun != null:
			sky.sun.light_cull_mask = 1
		if sky.shine != null:
			sky.shine.light_cull_mask = 1


## a person's width: the case's doors are 0.9 to 1.4 m, a 0.9 m door less its frame 0.7 m clear (esper.gd's walker is
## 0.72 m across). Set when the walker is made, and again once the monastery is (whichever comes last)
func _narrow_walker() -> void:
	if walker == null or monastery == null:
		return
	for c in walker.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is CapsuleShape3D:
			((c as CollisionShape3D).shape as CapsuleShape3D).radius = 0.30


## the monastery's rooms run under its rock (the White Palace's base, the Deep Stair, the Vault 62 m down): a walker in
## one, or anywhere under the monastery's own ground inside its box, is not put back on the surface
func _under_ground_ok(p: Vector3) -> bool:
	return monastery != null and float(monastery.call("inside", p.x, p.z)) > 0.0


## the ground the scene stands on: the monastery's own inside its box (the valley's is kept under it there), the valley's
## everywhere else
func height_at(x: float, z: float) -> float:
	if monastery != null:
		var h: float = monastery.call("terrain_h", x, z)
		if not is_nan(h):
			return h
	return super.height_at(x, z)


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
	# the station's own shrine sites (hamlets.json: knolls, bench lips and tarn shores no village took), and a chorten at the
	# head of every hill hamlet's lane (the herders' and the bench villages': the flags' place)
	for s_v: Variant in (_places.get("shrines", []) as Array):
		var S: Dictionary = s_v
		spots.append(Vector3(float(S["x"]), 0.0, float(S["z"])))
	for P_v: Variant in hamlets:
		var P: Dictionary = P_v
		if str(P["kind"]) in ["knoll", "balcony"]:
			var la: Vector2 = (P["lane"] as Array)[0]
			var lb: Vector2 = (P["lane"] as Array)[1]
			var q := la + (la - lb).normalized() * 30.0
			spots.append(Vector3(q.x, 0.0, q.y))
	# no shrine in the monastery's own grounds (it has its own)
	if monastery != null:
		spots = spots.filter(func(sp: Vector3) -> bool: return float(monastery.call("inside", sp.x, sp.z)) < -40.0)
	var boxes: Array = hamlet_keep_out()[0]
	for sp_v: Variant in spots:
		var sp: Vector3 = sp_v
		if not (ground.call("lake_at", sp.x, sp.z) as Dictionary).is_empty() or float(ground.call("wet_at", sp.x, sp.z)) > 0.9:
			continue
		# not in a house or a field, and its poles' ground within 4 m of its own (a brow, not a face)
		if ValleyVillage.inside(boxes, sp.x, sp.z):
			continue
		var y0 := height_at(sp.x, sp.z)
		var rough := 0.0
		for k in range(8):
			rough = maxf(rough, absf(height_at(sp.x + cos(TAU * k / 8.0) * 12.0, sp.z + sin(TAU * k / 8.0) * 12.0) - y0))
		if rough > 4.0:
			continue
		var g: Node3D = ValleyShrine.shrine(town_root, Vector3(sp.x, y0, sp.z), Callable(self, "height_at"), 4, 11.0, 1.0, atan2(-sp.x, -sp.z))
		g.set_meta("at", Vector3(sp.x, y0, sp.z))
		shrines.append(g)
	stats["shrines"] = shrines.size()


## THE HAMLETS (oidong/ov_village.gd: the Qiblai and the Xanadu kits' houses, two to one, along a lane, on the ground under them, by the kind of their
## site: the river's terrace, a tarn's shore, a spring, the hills' foot, a bench's lip, a knoll; their fields beside them).
## Every hamlet of the station's file is planned; their buildings are drawn in one build from the kit's pack. With no pack
## in the checkout the plans are still made (the plants and the sward keep out of the footprints, the fields are drawn)
## and no building is: metrics.hamlets_drawn says which
func _setup_hamlets() -> void:
	var t0 := Time.get_ticks_msec()
	var lots: Array = []
	var plots: Array = []
	for h_v: Variant in (_places.get("hamlets", []) as Array):
		var P: Dictionary = ValleyVillage.plan(h_v as Dictionary, Callable(self, "height_at"), Callable(ground, "wet_at"), Callable(ground, "lake_at"))
		hamlets.append(P)
		lots.append_array(P["lots"] as Array)
		plots.append_array(P["plots"] as Array)
	var drawn := 0
	if not hamlets.is_empty():
		var node: Node3D = ValleyVillage.build(town_root, lots)
		if node != null:
			drawn = hamlets.size() if bool(node.get_meta("packs", false)) else 0
			set_meta("hamlets_node", node)
			var kn := node.get_node_or_null("OidongKit")
			metrics["kit_pieces"] = int(kn.get_meta("pieces", 0)) if kn != null else 0
		fields = ValleyVillage.build_fields(town_root, plots, Callable(self, "height_at"))
		metrics["terraced_plots"] = int(fields.get_meta("terraced", 0)) if fields != null else 0
		var vf_res: Dictionary = ValleyVillage.populate_hamlet_fauna(people_root, lots, Callable(self, "height_at"), Callable(ground, "lake_at"), plots)
		village_fauna = vf_res.get("fauna_lib") as RefCounted
		metrics["hamlet_fauna"] = int(vf_res.get("total", 0))
	metrics["hamlets"] = hamlets.size()
	metrics["hamlets_drawn"] = drawn
	metrics["hamlet_lots"] = lots.size()
	metrics["field_plots"] = plots.size()
	metrics["hamlets_ms"] = Time.get_ticks_msec() - t0


## every hamlet's footprints and fields, and a box round each hamlet for the quick test
func hamlet_keep_out() -> Array:
	if not _keep_out.is_empty():
		return _keep_out
	var boxes: Array = []
	var near: Array = []
	for P_v: Variant in hamlets:
		var P: Dictionary = P_v
		boxes.append_array(P["boxes"] as Array)
		boxes.append_array(ValleyVillage.plot_boxes(P["plots"] as Array))
		var c: Vector2 = P["centre"]
		# the fourth number is the clearing's radius: the forest is kept back 70 m past the hamlet's furthest house or plot
		var reach := 0.0
		for b_v: Variant in (P["boxes"] as Array) + ValleyVillage.plot_boxes(P["plots"] as Array):
			var bx: Array = b_v
			reach = maxf(reach, Vector2(float(bx[0]) - c.x, float(bx[1]) - c.y).length())
		var own: Array = (P["boxes"] as Array) + ValleyVillage.plot_boxes(P["plots"] as Array)
		near.append([c.x, c.y, reach + 34.0, reach + 70.0, ValleyVillage.mask(own, c, reach + 34.0)])
	# the monastery's whole box: no wild plant and no sward of the valley's in its grounds (its case has its own)
	if monastery != null:
		var b: Array = (monastery.get("M") as Dictionary).get("box", [])
		if b.size() == 4:
			var cw: Vector3 = monastery.call("to_world", Vector3((float(b[0]) + float(b[2])) * 0.5, 0.0, (float(b[1]) + float(b[3])) * 0.5))
			var mbox := [cw.x, cw.z, float((monastery.get("M") as Dictionary)["ry"]), (float(b[2]) - float(b[0])) * 0.5, (float(b[3]) - float(b[1])) * 0.5]
			var mhalf := Vector2(float(mbox[3]), float(mbox[4])).length() + 8.0
			boxes.append(mbox)
			near.append([cw.x, cw.z, mhalf, 0.0, ValleyVillage.mask([mbox], Vector2(cw.x, cw.z), mhalf, 2.0)])
			# and a clear zone round the walls: no wild tree within MONASTERY_TREE_CLEAR m of the box (ov_flora tree_clear;
			# the sward and the ground clusters stay)
			_tree_clear = [[cw.x, cw.z, float(mbox[2]), float(mbox[3]), float(mbox[4]), MONASTERY_TREE_CLEAR]]
	_keep_out = [boxes, near]
	return _keep_out


func _setup_sim() -> void:
	if monastery == null or OS.get_cmdline_user_args().has("--no-life"):
		return
	var ms := ValleyMonasterySim.new()
	ms.name = "MonasterySim"
	add_child(ms)
	if ms.call("setup", monastery, people_root, int(floor(float(sky.day))) if sky != null else 0, float(sky.hour) if sky != null else shot_hour):
		monastery_sim = ms
		metrics["monastery_sim"] = ms.get("metrics")
	var me := ValleyMonasteryEcon.new()
	me.name = "MonasteryEcon"
	add_child(me)
	me.set("ground_fn", Callable(self, "height_at"))
	if me.call("setup", monastery, shot_hour):
		monastery_econ = me
		metrics["monastery_econ"] = me.get("metrics")
		# one clock: the people's sim steps the economy on its own minute (ov_monastery_sim.gd bind_econ)
		if monastery_sim != null:
			monastery_sim.call("bind_econ", me)
	var ma := ValleyMonasteryAffairs.new()
	ma.name = "MonasteryAffairs"
	add_child(ma)
	if ma.call("setup", monastery, monastery_econ, 0, shot_hour):
		monastery_affairs = ma
		metrics["monastery_affairs"] = ma.get("metrics")
	var mop := ValleyMonasteryOps.new()
	mop.name = "MonasteryOps"
	add_child(mop)
	if mop.call("setup", monastery, monastery_econ, town_root, Callable(self, "height_at"), 0, shot_hour):
		monastery_ops = mop
		metrics["monastery_ops"] = mop.get("metrics")
		if monastery_econ != null:
			monastery_econ.set("ops_wing", mop)
		var vault_obj: RefCounted = monastery.get("vault")
		if vault_obj != null:
			vault_obj.set("ops_wing", mop)
			if OS.get_cmdline_user_args().has("--break-procrastinator"):
				vault_obj.call("set_procrastinator_intact", false)
	var mch := ValleyMonasteryCham.new()
	mch.name = "MonasteryCham"
	add_child(mch)
	if mch.call("setup", monastery, monastery_econ, monastery_affairs, OS.get_cmdline_user_args().has("--cham-festival")):
		monastery_cham = mch
		metrics["monastery_cham"] = mch.get("metrics")
	monastery_audio = ValleyMonasteryAudio.new()
	monastery_audio.call("setup", town_root, monastery)
	if monastery_interact != null:
		monastery_interact.call("setup", self, monastery_hud)


func _setup_polity_governance() -> void:
	super._setup_polity_governance()
	monastery_polities = polities
	monastery_governance = governance


## Live gameplay/debug hook to break or restore the Procrastinator (unfreezes/re-freezes hostile extraplanar NPCs & alerts Operations)
func toggle_procrastinator_intact() -> bool:
	if monastery == null or monastery.get("vault") == null:
		return true
	var v: RefCounted = monastery.get("vault")
	var next_state := not bool(v.get("procrastinator_intact"))
	v.call("set_procrastinator_intact", next_state)
	return next_state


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
		flora.set("tree_clear", _tree_clear)
		# the kits' stand-in plants are hidden (ov_village.gd swap_standins): the valley's own stand where they stood
		var hn: Node = get_meta("hamlets_node") if has_meta("hamlets_node") else null
		flora.set("planted", hn.get_meta("planted", []) if hn != null else [])
		metrics["standins_hidden"] = int(hn.get_meta("standins", 0)) if hn != null else 0
		metrics["planted"] = (flora.get("planted") as Array).size()
		metrics["flora_loaded"] = bool(flora.call("setup", self, ground, cam))
		metrics["flora_ms"] = Time.get_ticks_msec() - t0
		var t1 := Time.get_ticks_msec()
		sampler = ValleySampler.new(ground)
		sampler.set("keep_out", hamlet_keep_out()[0])
		sampler.set("keep_out_near", hamlet_keep_out()[1])
		sampler.set("monastery", monastery)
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
		if str(_meta.get("kit", "oidong")) == "oidong" and not OS.get_cmdline_user_args().has("--no-wildflowers") and OS.get_environment("KRATOR_OIDONG_WILDFLOWERS").strip_edges() != "0":
			wildflowers = Wildflowers.new()
			wildflowers.name = "ValleyWildflowers"
			wildflowers.call("configure", {
				"layout": "clusters",
				"coverage": 0.14,
				"cluster_m": 44.0,
				"scatter_k": 0.28,
				"palette": "pastel",
				"density": 0.95,
				"far_r": 900.0,
			})
			var smp := sampler
			var g_wf := ground
			var mo_wf := monastery
			var snow_lim := float(metrics.get("snow_line", 4244.0))
			var wf_h := func(x: float, z: float) -> float: return float(smp.call("terrain_h", x, z))
			var wf_excl := func(x: float, z: float) -> bool:
				if mo_wf != null and float(mo_wf.call("inside", x, z)) >= -2.0:
					return true
				var th := float(smp.call("terrain_h", x, z))
				if th > snow_lim - 120.0:
					return true
				if float(smp.call("water_h", x, z)) > th - 0.12:
					return true
				if float(smp.call("slope", x, z)) > 0.24:
					return true
				var cl: Vector3 = g_wf.call("clim_at", x, z)
				if cl.x >= 0.0 and (cl.x < 420.0 or cl.y < 1.5):
					return true
				return false
			var eye0 := Vector2(cam.global_position.x, cam.global_position.z) if cam != null else Vector2.ZERO
			wildflowers.call("setup", 20261220, eye0, 58.0, wf_h, wf_excl)
			flora_root.add_child(wildflowers)
			if cam != null:
				wildflowers.call("follow", func() -> Vector2: return Vector2(cam.global_position.x, cam.global_position.z) if is_instance_valid(cam) else Vector2.ZERO)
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
	_narrow_walker()


func _setup_hud() -> void:
	host = ValleyHost.new()
	host.name = "ValleyHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)
	if monastery != null:
		monastery_hud = ValleyMonasteryHud.new()
		monastery_hud.name = "MonasteryHud"
		add_child(monastery_hud)
		monastery_hud.call("setup", self, not _cli_hide_ui)
		monastery_interact = ValleyMonasteryInteract.new()
		monastery_interact.call("setup", self, monastery_hud)


func _apply_initial_view() -> void:
	if shot_pois_dir != "":
		_batch_jobs = []
		var i := 0
		for p_v: Variant in site_pois():
			var P: Dictionary = p_v
			var slug := str(P["label"]).to_lower().replace(" (walk)", "").replace("'", "").replace(",", "").replace(":", "").replace(" ", "_").left(40)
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
	_game_spot()
	if _cli_walk.x == INF:
		_cli_walk = Vector2(0.0, 0.0)
	if _cli_yaw == INF:
		_cli_yaw = deg_to_rad(180.0)
	super._apply_initial_view()
	if not game.is_empty():
		_start_game()


## a new game's start spot (its origin's location `spot`: a point in the monastery case's page frame and a point to face),
## where no save has put the player already
func _game_spot() -> void:
	if game.is_empty() or monastery == null or (game.get("location", {}) as Dictionary).get("pos") is Array:
		return
	var sp: Dictionary = (KOrigins.get_origin(str(game.get("origin", ""))).get("location", {}) as Dictionary).get("spot", {})
	if not (sp.get("monastery") is Array) or not (sp.get("face") is Array):
		return
	var a: Array = sp["monastery"]
	var b: Array = sp["face"]
	var wa: Vector3 = monastery.call("to_world", Vector3(float(a[0]), float(a[1]), float(a[2])))
	var wb: Vector3 = monastery.call("to_world", Vector3(float(b[0]), float(b[1]), float(b[2])))
	_cli_walk = Vector2(wa.x, wa.z)
	_cli_yaw = atan2(-(wb.x - wa.x), -(wb.z - wa.z))


## the game's start: the player in the party (first person, its own body) with the origin's kit, the opening text
func _start_game() -> void:
	game_session = KGameSession.new()
	add_child(game_session)
	if not bool(game_session.call("setup", self, game)):
		push_warning("oidong: the game could not stand the player in a party")


## the game's towns and settlements here, for Traveling Phil (krator/kphil.gd): Longsong (the monastery case's own
## origin, a monastery's mount radius) and the station's hamlets (villages), in this scene's frame
func game_towns() -> Array:
	var out: Array = []
	if monastery != null:
		var c: Vector3 = monastery.call("to_world", Vector3.ZERO)
		out.append({"id": station, "name": station.capitalize(), "kind": "monastery", "pin": Vector2(c.x, c.z), "mount_r": XsTowns.MOUNT_R["monastery"]})
	for h_v: Variant in (_places.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		out.append({"id": str(h.get("id", "")), "name": str(h.get("name", "")), "kind": "village",
			"pin": Vector2(float(h.get("x", 0.0)), float(h.get("z", 0.0))), "mount_r": XsTowns.MOUNT_R["village"]})
	return out


## the Xanadu sphere's highways (its meta's routes of kind highway: the Xanadu-Oidong trunk ends at Longsong's seat) in
## this scene's frame (metres east and south of the seat: (px - the seat's px) x m_per_px)
func game_highways() -> Array:
	var out: Array = []
	var f := FileAccess.open("res://data/xanadu-sphere/meta.json", FileAccess.READ)
	if f == null:
		return out
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return out
	var seat := _site_px()
	var mpp := float(_meta.get("m_per_px", 2000.0))
	for r_v: Variant in ((d as Dictionary).get("routes", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("kind", "")) != "highway":
			continue
		var pts: Array = []
		for q_v: Variant in (r.get("pts", []) as Array):
			pts.append((Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])) - seat) * mpp)
		out.append({"id": str(r.get("id", "")), "name": str(r.get("name", "")), "pts": pts})
	return out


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
	if monastery_views and monastery != null:
		# THE MONASTERY'S OWN VIEWS: from the valley round it, then the case's named views (its courts, halls and vault)
		var mv: Array = []
		var top: Vector3 = monastery.call("to_world", Vector3(0.0, 60.0, 100.0))
		for q: Array in [["The monastery from the meadow to the north", Vector3(0.0, 6.0, -640.0)], ["The monastery from the north-east", Vector3(520.0, 40.0, -420.0)],
				["The monastery from the west", Vector3(-640.0, 30.0, 60.0)], ["The monastery from behind and above", Vector3(120.0, 260.0, 560.0)],
				["The monastery from high over the gate", Vector3(0.0, 330.0, -380.0)]]:
			var e: Vector3 = monastery.call("to_world", q[1])
			e.y = maxf(e.y, float(y.call(e.x, e.z)) + 4.0)
			mv.append({"label": str(q[0]), "eye": e, "target": top})
		for v_v: Variant in (monastery.call("views") as Array):
			mv.append(_monastery_view(v_v, ""))
		return mv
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
	for g_v: Variant in shrines.slice(0, 2):
		var sp: Vector3 = (g_v as Node3D).get_meta("at")
		var off := Vector3(sp.x, 0.0, sp.z).normalized() * 17.0 if Vector2(sp.x, sp.z).length() > 1.0 else Vector3(17.0, 0.0, 0.0)
		out.append({"label": "A chorten and its flags", "eye": Vector3(sp.x + off.x + 4.0, sp.y + 2.4, sp.z + off.z - 3.0), "target": Vector3(sp.x, sp.y + 3.4, sp.z)})
	var seen := {}
	var by_near: Array = hamlets.duplicate()
	by_near.sort_custom(func(A: Dictionary, B: Dictionary) -> bool: return (A["centre"] as Vector2).length() < (B["centre"] as Vector2).length())
	for P_v: Variant in by_near:
		var P: Dictionary = P_v
		if seen.has(P["kind"]) or (P["lots"] as Array).size() < 4:
			continue
		seen[P["kind"]] = true
		var la: Vector2 = (P["lane"] as Array)[0]
		var lb: Vector2 = (P["lane"] as Array)[1]
		var hc: Vector2 = P["centre"]
		var side := Vector2(-(lb - la).normalized().y, (lb - la).normalized().x)
		var e := hc - (lb - la).normalized() * 105.0 - side * 80.0
		out.append({"label": "%s, a %s hamlet" % [str(P["name"]), str(P["kind"])], "eye": Vector3(e.x, y.call(hc.x, hc.y) + 34.0, e.y), "target": Vector3(hc.x, y.call(hc.x, hc.y) + 5.0, hc.y)})
		if str(P["kind"]) in ["terrace", "lake"]:
			var back := la + (la - lb).normalized() * 16.0
			out.append({"label": "%s's lane (walk)" % str(P["name"]), "walk": true, "walk_pos": Vector3(back.x, 0, back.y), "yaw_deg": rad_to_deg(atan2(-(lb.x - la.x), -(lb.y - la.y))), "pitch_deg": 2.0})
	# THE ORDER'S BUILDINGS, one of each kind drawn, from the lane in front of it: the saffron trim
	var shown := {}
	for P_v: Variant in by_near:
		for L_v: Variant in ((P_v as Dictionary)["lots"] as Array):
			var L: Dictionary = L_v
			var key := str(L["key"])
			if not ValleyVillage.ORDER.has(key) or shown.has(key) or shown.size() >= 2:
				continue
			shown[key] = true
			var ry := float(L["ry"])
			var front := Vector2(sin(ry), cos(ry))
			var reach := float(L["d"]) * 0.5 + maxf(9.0, float(L["w"]) * 0.9)
			var ep := Vector2(float(L["x"]), float(L["z"])) + front * reach + Vector2(front.y, -front.x) * reach * 0.35
			out.append({"label": "The Order's trim (%s at %s)" % [key, str((P_v as Dictionary)["name"])], "eye": Vector3(ep.x, maxf(float(y.call(ep.x, ep.y)), float(L["y"])) + 3.0 + reach * 0.12, ep.y),
				"target": Vector3(float(L["x"]), float(L["y"]) + 2.0 + float(L["w"]) * 0.22, float(L["z"]))})
	# THE VALLEY'S OWN KIT (oidong/kit/ov_kit.gd): one of each of its larger pieces, where it stands; and a terraced field
	var kit_seen := {}
	for P_v: Variant in by_near:
		for L_v: Variant in ((P_v as Dictionary)["lots"] as Array):
			var L: Dictionary = L_v
			var key := str(L["key"])
			if not key.begins_with("ov_") or kit_seen.has(key) or key in ["ov_haystack", "ov_hayrack", "ov_darchor", "ov_farmhouse_a"]:
				continue
			kit_seen[key] = true
			var ry := float(L["ry"])
			var front := Vector2(sin(ry), cos(ry))
			var reach := float(L["d"]) * 0.5 + maxf(9.0, float(L["w"]) * 0.8)
			var ep := Vector2(float(L["x"]), float(L["z"])) + front * reach + Vector2(front.y, -front.x) * reach * 0.5
			# the eye stands clear of every other building of the hamlet (the first of four quarters that does)
			for q: Vector2 in [Vector2(1.0, 0.5), Vector2(1.0, -0.5), Vector2(0.4, 1.0), Vector2(0.4, -1.0)]:
				var cand := Vector2(float(L["x"]), float(L["z"])) + front * reach * q.x + Vector2(front.y, -front.x) * reach * q.y
				var clear := true
				for b_v: Variant in ((P_v as Dictionary)["boxes"] as Array):
					var bx: Array = b_v
					if Vector2(float(bx[0]), float(bx[1])).distance_to(cand) < maxf(float(bx[3]), float(bx[4])) + 5.0 and Vector2(float(bx[0]), float(bx[1])).distance_to(Vector2(float(L["x"]), float(L["z"]))) > 1.0:
						clear = false
						break
				if clear:
					ep = cand
					break
			out.append({"label": "The kit (%s at %s)" % [key, str((P_v as Dictionary)["name"])], "eye": Vector3(ep.x, maxf(float(y.call(ep.x, ep.y)), float(L["y"])) + 3.2 + reach * 0.14, ep.y),
				"target": Vector3(float(L["x"]), float(L["y"]) + 1.5 + float(L["w"]) * 0.2, float(L["z"]))})
	for P_v: Variant in by_near:
		var tp: Array = []
		for p_v: Variant in ((P_v as Dictionary)["plots"] as Array):
			if (p_v as Array).size() > 6 and int((p_v as Array)[6]) == 1:
				tp = p_v
				break
		if not tp.is_empty():
			var tc := Vector2(float(tp[0]), float(tp[1]))
			var hc2: Vector2 = (P_v as Dictionary)["centre"]
			var away := (tc - hc2).normalized()
			var e2 := tc + away * 70.0 + Vector2(-away.y, away.x) * 40.0
			out.append({"label": "Terraced fields at %s" % str((P_v as Dictionary)["name"]), "eye": Vector3(e2.x, float(y.call(e2.x, e2.y)) + 22.0, e2.y), "target": Vector3(tc.x, float(y.call(tc.x, tc.y)), tc.y)})
			break
	if hamlets.size() > 3:
		out.append({"label": "The villages round the seat from above", "eye": Vector3(600.0, y0 + 1500.0, 2600.0), "target": Vector3(-300.0, y0, -900.0)})
	var rv := river_near()
	if rv.x != INF:
		out.append({"label": "The river", "eye": Vector3(rv.x + 90.0, rv.y + 9.0, rv.z + 60.0), "target": Vector3(rv.x - 600.0, rv.y + 40.0, rv.z - 300.0)})
	# the camera menu (not the --shot-pois batch, which keeps its list) also takes the monastery's own views: the case's
	# courts, halls and vault, and what this scene adds to it (the dojo, the Radio Room, the sealed things, the lodge)
	if monastery != null and shot_pois_dir == "":
		for v_v: Variant in (monastery.call("views") as Array):
			out.append(_monastery_view(v_v, "Longsong: "))
	return out


## one of the monastery's views (ov_monastery.gd views) as a POI; one standing on the valley's ground (`ground_dy`, the
## Shingkha lodge) has the ground's height put under its eye and target
func _monastery_view(v_v: Variant, prefix: String) -> Dictionary:
	var v: Dictionary = v_v
	var e: Vector3 = v["eye"]
	var t: Vector3 = v["target"]
	if v.get("ground_dy") is Array:
		var dy: Array = v["ground_dy"]
		e.y = height_at(e.x, e.z) + float(dy[0])
		t.y = height_at(t.x, t.z) + float(dy[1])
	return {"label": prefix + str(v["label"]), "eye": e, "target": t}


func _process(dt: float) -> void:
	super._process(dt)
	var cp_m := cam.global_position if cam != null else Vector3(INF, INF, INF)
	if monastery != null and sky != null and sky.sun != null:
		monastery.call("update", KInteriorsLight.sun_up(sky.sun), cp_m, dt)
	# one clock, the sky's (its day too: the roles' weeks and the festival days): the people step a sim minute at a time
	# to it and drive the economy on the same minute
	var sday := int(floor(float(sky.day))) if sky != null else 0
	if monastery_sim != null and sky != null and cam != null:
		monastery_sim.call("step", dt, sday, float(sky.hour), cp_m)
	elif monastery_econ != null and sky != null:
		monastery_econ.call("advance_to", float(sday) * 1440.0 + float(sky.hour) * 60.0)
	if village_fauna != null:
		village_fauna.call("step", clampf(dt, 0.0, 0.1), null)
	if monastery_affairs != null and sky != null:
		monastery_affairs.call("step", dt, sday, float(sky.hour))
	if monastery_ops != null and sky != null:
		monastery_ops.call("step", dt, sday, float(sky.hour))
	if monastery_cham != null and sky != null:
		monastery_cham.call("step", dt, sday, float(sky.hour))
	if monastery_hud != null:
		monastery_hud.call("step", dt)
	if monastery_interact != null and cp_m.x != INF:
		var actor_pos := (walker as Node3D).global_position if (walker is Node3D and str(get("mode")) != "fly") else cp_m
		monastery_interact.call("update", actor_pos)
	if monastery_audio != null:
		monastery_audio.call("step", dt, monastery, monastery_affairs, monastery_cham)
	if cam == null:
		return
	var cp := cam.global_position
	if _pois_held and (flora == null or bool(flora.get("ready_once"))) and (wildflowers == null or not (wildflowers.get("stats") as Dictionary).is_empty()):
		_pois_held = false
		_batch_i = -1
		_next_batch_job()
	var A := get_node_or_null("/root/Atmos")
	var W: Dictionary = A.get("W") if A != null else {}
	if air != null and sky != null:
		var wx_d: Dictionary = W if A != null and bool(A.get("weather_on")) else sky.weather
		air.call("update", sky.env, sky.sun, sky.state, float(sky.hour), wx_d, null, cp, dt, height_at(cp.x, cp.z))


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_O and monastery_hud != null:
			monastery_hud.call("toggle_panel")
		elif k == KEY_E and monastery_interact != null and str(get("mode")) != "fly":
			var actor_pos := (walker as Node3D).global_position if walker is Node3D else (cam.global_position if cam != null else Vector3.ZERO)
			monastery_interact.call("interact", actor_pos)


## the trade screen at Longsong's market and tea houses: their wares at their prices in Talents, what they buy, the
## player's purse (the economy's accounts and the player's bag, ov_monastery_econ.gd)
func open_longsong_trade() -> void:
	if monastery_econ == null:
		return
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			monastery_econ.call("book_player_trade", kind, good, n))
	_trade_win.call("bind", monastery_econ.get("kmoney"), monastery_econ.call("shop_record"), monastery_econ.call("get_player_inv"), "player")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))
