extends "res://esper.gd"
## THE SE TECTONIC BASINS AND RICOCHET PEAKS, AN OPEN-WORLD REGION OF THEIR OWN (openworld/se-basins/PLAN.md). Loom Chasms,
## Siphon Pits, the Slabfields and the Ricochet crater range on Greater Xanadu's drawn-world runtime: the same ground
## (krator/xa_region_ground.gd through se_basins/sb_region_ground.gd, on this region's bake of the scale model, drawn at 1:20 in
## Greater Xanadu's own frame and tile grid), the same floating origin, horizon march, sky and look (xanadu/xa_look.gd), the
## same ground shader (esper/es_ground.gdshader) and ground layers (ground_layer_sets/se-basins.json); the stations' own
## builders run in place (se_basins/sb_sites.gd), the kits' plants and boulders stream between them (se_basins/sb_flora.gd).
## Kept out of xanadu_open.gd on purpose (another session owns its region data): the parts are copied where they are a few lines
## (the rebase, the settle, the batch's jump), and the plan says how the region joins Greater Xanadu later.
##
## --start=<station> (default pitfloor): the first view at that station's pin. --walk=x,z: the scene frame. --no-se-sites,
## --no-se-flora, --no-grass, --no-se-air, --no-rocks, --no-horizon: parts off. --se-only=<station,...>: only those stations built (tests, shots)

const SbRegion := preload("res://se_basins/sb_region_ground.gd")
const SbHazardWorld := preload("res://se_basins/sb_hazard_world.gd")
const SbSites := preload("res://se_basins/sb_sites.gd")
const SbFlora := preload("res://se_basins/sb_flora.gd")
const SbKyrene := preload("res://se_basins/sb_kyrene.gd")
const SbTowns := preload("res://se_basins/sb_towns.gd")
const XaLook := preload("res://xanadu/xa_look.gd")
const SbAir := preload("res://se_basins/sb_air.gd")
const SbGrass := preload("res://se_basins/sb_grass.gd")
const SbSampler := preload("res://se_basins/sb_sampler.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandShape := preload("res://krator/land_shape.gd")
const HorizonSheet := preload("res://krator/khorizon_sheet.gd")
const NearGround := preload("res://krator/near_ground.gd")
const LandGreen := preload("res://krator/land_green.gd")
const RockCat := preload("res://krator/rocks/krock_catalog.gd")
const CONTROL := "res://data/se-basins/terrain_control"      # which biome's ground is where (openworld/xanadu-sphere/tools/bake_terrain_control.py --land=se-basins)
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const KRockStream := preload("res://krator/rocks/krock_stream.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const SE_PX := Vector2(1560.0, 1400.0)   # the sky's site: the basins' middle (scale-model px)
const SUN_W_EPS := 0.99999
const TREE_REAL := 4300.0                # the region's tree line, real metres

const LOAD_STEPS := [
	["sky", "The sky and volcanic haze over the Basins", 0.5],
	["world", "Reading the Loom Chasms, Siphon Pits, Slabfields and Ricochet Peaks", 1.2],
	["stations", "Shaping the maars, fault scarps and starting station", 1.4],
	["kyrene", "Laying Kyrene's fallen hull and Darling's sun tube", 2.0],
	["towns", "Placing the Yuni settlements and highways", 1.8],
	["life", "Sowing the maar microclimates, sward and rock fields", 1.6],
	["settle", "Raising the ground round the start", 3.5],
	["host", "Opening the maps, views and host controls", 0.8],
	["warm", "Warming the shaders", 0.8],
]

var region: RefCounted = null
var anchor: Node3D = null
var sites: Node3D = null
var towns: Node3D = null               # the settlements (se_basins/sb_towns.gd)
var kyrene: Node3D = null              # Kyrene's fall on the map (se_basins/sb_kyrene.gd)
var flora: Node3D = null
var rocks: Node3D = null
var highways: KratorMacroHighways = null
var xlook: RefCounted = null
var air: Node = null                    # the haze and the veil by the hour, the stations' own near them (se_basins/sb_air.gd)
var grass: Node3D = null                # the 3D sward round the eye (se_basins/sb_grass.gd)
var sampler: RefCounted = null          # where it grows (se_basins/sb_sampler.gd)
var near_ground: Node3D = null          # the ground at the walker's feet (krator/near_ground.gd), with --soils
var near_lawns := not OS.get_cmdline_user_args().has("--bare-lawns")      # where the near ground has no grass (a town, a camp's floor) the sward has
var land_green: RefCounted = null       # the leaves' green after the grass's round the eye (krator/land_green.gd), with --soils; --no-land-green
var look: Dictionary = {}
var _cli_start := "pitfloor"
var _cli_only: Array = []
var _noise_o := Vector2(INF, INF)
var _sun_w := Vector3.ZERO
var _gate_tick := 0
var gate_stats := {}
var _settle_ms := 0
var loading := false
signal loaded()
var _load_shot := ""
var _quit_after_load := false
var _quitting := false


func site_title() -> String:
	return "The SE Basins and Ricochet Peaks"


func site_subtitle() -> String:
	return "Loom Chasms, Siphon Pits, the Slabfields, Ricochet Peaks (drawn, 1:20)"


func _site_px() -> Vector2:
	return SE_PX


func _site_pressure() -> float:
	return 1.25


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var t0 := Time.get_ticks_msec()
	_parse_cli_args()
	var args_ms := Time.get_ticks_msec() - t0
	if _wants_load_screen():
		_load_staged(args_ms)
		return
	var steps: Array = [["args", args_ms]]
	var t := Time.get_ticks_msec()
	var t_all := t0
	for st: Array in [["sky", _setup_sky], ["world", _setup_world], ["walker and camera", _setup_walker_and_camera],
			["stations", _setup_sites], ["kyrene", _setup_kyrene], ["towns", _setup_towns], ["plants and rocks", _setup_flora], ["near ground", lay_near_ground], ["grass", _setup_grass], ["air", _setup_air], ["host", _setup_hud], ["first view", _apply_initial_view]]:
		(st[1] as Callable).call()
		var now := Time.get_ticks_msec()
		steps.append([st[0], now - t])
		t = now
	metrics["load_steps"] = steps
	metrics["load_ms"] = Time.get_ticks_msec() - t_all
	var line := ""
	for s_v: Variant in steps:
		line += "%s %d ms; " % [(s_v as Array)[0], int((s_v as Array)[1])]
	print("[se_basins_open load] %d ms: %s" % [int(metrics["load_ms"]), line])


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty():
		return false
	if OS.get_cmdline_user_args().has("--no-load-screen"):
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func defer_stations() -> bool:
	var a := OS.get_cmdline_user_args()
	if a.has("--no-defer-stations") or not _cli_only.is_empty():
		return false
	return a.has("--defer-stations") or DisplayServer.get_name() != "headless"


func _load_step(id: String) -> void:
	match id:
		"sky":
			_setup_sky()
		"world":
			_setup_world()
			_setup_walker_and_camera()
		"stations":
			_setup_sites()
		"kyrene":
			_setup_kyrene()
		"towns":
			_setup_towns()
		"life":
			_setup_flora()
			lay_near_ground()
			_setup_grass()
			_setup_air()
		"settle":
			_apply_initial_view()
		"host":
			_setup_hud()


func _load_staged(args_ms: int = 0) -> void:
	loading = true
	var t_all := Time.get_ticks_msec() - args_ms
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = site_title()
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	var steps: Array = [["args", args_ms]]
	var warm_on := not OS.get_cmdline_user_args().has("--no-warmup")
	for i in LOAD_STEPS.size():
		var sid := str((LOAD_STEPS[i] as Array)[0])
		if sid == "warm" and not warm_on:
			ls.begin(i)
			ls.done(i, 0)
			continue
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0 := Time.get_ticks_msec()
		if sid == "warm":
			var w: Node = KWarmup.warm(self, self, {"screen": ls, "step": i})
			await w.finished
		else:
			_load_step(sid)
			if sid == "settle" and _load_shot != "":
				await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png(_load_shot)
				print("[load] pictured: ", _load_shot)
		var dt_ms := Time.get_ticks_msec() - t0
		steps.append([sid, dt_ms])
		ls.done(i, dt_ms)
	metrics["load_steps"] = steps
	metrics["load_ms"] = Time.get_ticks_msec() - t_all
	var line := ""
	for s_v: Variant in steps:
		line += "%s %d ms; " % [(s_v as Array)[0], int((s_v as Array)[1])]
	print("[se_basins_open load] %d ms: %s" % [int(metrics["load_ms"]), line])
	await get_tree().process_frame
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	if _load_shot != "" or _quit_after_load:
		if _load_shot != "":
			for q in 16:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(_load_shot + ".first.png")
			print("[load] first look pictured: %s (total %d ms)" % [_load_shot + ".first.png", Time.get_ticks_msec() - t_all])
		_quitting = true
		set_process(false)
		set_physics_process(false)
		get_tree().quit(0)


func _exit_tree() -> void:
	_quitting = true
	KWorkers.request_cancel()
	if region != null:
		region.set("settling_blocking", false)
		for _w in 250:
			if int(region.get("_tasks")) <= 0:
				break
			OS.delay_msec(4)
	KWorkers.drain()


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--start="):
			_cli_start = a.get_slice("=", 1)
		elif a.begins_with("--se-only="):
			_cli_only = Array(a.get_slice("=", 1).split(",", false))
		elif a.begins_with("--load-shot="):
			_load_shot = a.substr(12)
		elif a == "--quit-after-load":
			_quit_after_load = true


func _setup_sky() -> void:
	super._setup_sky()
	look = KratorLook.from_args(OS.get_cmdline_user_args())
	xlook = XaLook.new()
	look = xlook.call("setup", sky, look, get_viewport(), "", 0.0, "")
	metrics["look"] = {"tier": str(look.get("tier", "")), "clouds": str(sky.cloud_quality)}


func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "SeBasinsWorld"
	add_child(world_root)
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	world_root.add_child(anchor)
	for nm: String in ["TerrainRoot", "WaterRoot", "TownRoot"]:
		var n := Node3D.new()
		n.name = nm
		anchor.add_child(n)
	for nm2: String in ["FloraRoot", "WallRoot", "PeopleRoot"]:
		var n2 := Node3D.new()
		n2.name = nm2
		world_root.add_child(n2)
	terrain_root = anchor.get_node("TerrainRoot")
	water_root = anchor.get_node("WaterRoot")
	town_root = anchor.get_node("TownRoot")
	flora_root = world_root.get_node("FloraRoot")
	wall_root = world_root.get_node("WallRoot")
	people_root = world_root.get_node("PeopleRoot")
	region = SbRegion.new()
	region.set("anchor", anchor)
	ground = region
	metrics["ground_loaded"] = region.call("load_data")
	if not metrics["ground_loaded"]:
		push_error("se_basins_open: no ground (python openworld/se-basins/tools/bake_se_drawn.py)")
		return
	# the land's middle shapes (krator/land_shape.gd), as Greater Xanadu has them. --no-land-shape
	if LandShape.wanted():
		region.call("set_land_shape", LandShape.make(region, "res://data/se-basins/stands.json", CONTROL))
		metrics["land_shape"] = region.get("land_shape") != null
	region.call("build", terrain_root, water_root)
	if not OS.get_cmdline_user_args().has("--no-horizon"):
		var hz: Node = preload("res://krator/khorizon_march.gd").new()
		hz.name = "HorizonMarch"
		add_child(hz)
		hz.call("setup", region)
		HorizonSheet.hang(hz, sky, anchor)      # and for what the engine lights. --no-shade-sheet
	ground_look(region.get("mat_ground"), region)
	# THE BIOMES' SOILS, as Greater Xanadu's (xanadu_open.gd; openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md): the four regions' own
	# grounds, their pits' floors' and the borders between them, from the terrain rules. Off by default: --soils
	if BiomeSoils.wanted():
		var bs := BiomeSoils.switch_on(region.get("mat_ground"), region.get("off"), false, CONTROL)
		if not bs.is_empty():
			metrics["biome_soils"] = bs
	highways = KratorMacroHighways.new()
	highways.name = "MacroHighways"
	anchor.add_child(highways)
	if highways.setup(region, "se_basins_drawn"):
		metrics["highways"] = highways.stats.duplicate()
	else:
		highways.queue_free()
		highways = null
	if _cli_ground_debug > 0:
		(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("debug_mode", _cli_ground_debug)


## the ground's look: Greater Xanadu's drawn-world settings (xanadu_open.gd ground_look and its drawn pass: the drawn slopes are
## about 3x the real ones, so the scree and rock thresholds are eased), with the SE's climate: dry continental basins (the bake's
## per-vertex rain and warmth), the snow and tree lines of the kits' stations carried to drawn heights
static func ground_look(mat: ShaderMaterial, rg: RefCounted) -> void:
	var meta: Dictionary = rg.get("meta")
	mat.set_shader_parameter("ground_tint", Vector3(1.0, 1.0, 1.0))
	mat.set_shader_parameter("slope_soft", 3.0)
	mat.set_shader_parameter("slope_soft_far", 2.0)
	mat.set_shader_parameter("slope_shift", 0.15)
	mat.set_shader_parameter("rock_triplanar", 1.0)
	mat.set_shader_parameter("strata_k", 1.0)
	mat.set_shader_parameter("strata_m", 9.0)
	mat.set_shader_parameter("meadow_var", 1.0)
	# the floors' pictures in no rows (es_ground.gdshader near_detile; --no-near-detile: as they repeat), and drifts of light and dark over them
	mat.set_shader_parameter("near_detile", 0.0 if OS.get_cmdline_user_args().has("--no-near-detile") else 1.0)
	mat.set_shader_parameter("near_mottle", 1.0)
	mat.set_shader_parameter("far_rock_a", Vector3(0.055, 0.052, 0.048))   # flood basalt, darker than Xanadu's andesite
	mat.set_shader_parameter("far_rock_b", Vector3(0.11, 0.10, 0.088))
	var clim: Dictionary = meta.get("climate", {})
	if clim.is_empty():
		return
	mat.set_shader_parameter("climate_on", 1.0)
	mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 420.0)))
	mat.set_shader_parameter("site_temp", float(clim.get("tm", 9.0)))
	mat.set_shader_parameter("site_h", float(meta.get("datum_m", 0.0)))
	mat.set_shader_parameter("lapse", float(clim.get("lapse_c_per_km", 29.07)) / 1000.0)
	# the snow line is Greater Xanadu's (the owner, 2026-12-21: "the same as the neighbouring regions"): xanadu_open.gd reads
	# the drawn bake's climate.snowline_m and its bake sets none, so neither ground has snow until the shared bake names one
	var sn_line := float(clim.get("snowline_m", 99999.0))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--snow-line="): sn_line = float(a.substr(12))
	mat.set_shader_parameter("snow_line", sn_line)
	mat.set_shader_parameter("snow_soft", 40.0)                       # 140 m real over sqrt 20
	RenderingServer.global_shader_parameter_set("k_snow_line", 99999.0 if OS.get_cmdline_user_args().has("--no-snow") else sn_line)
	RenderingServer.global_shader_parameter_set("k_snow_soft", 40.0)
	mat.set_shader_parameter("puna_gold", Vector3(0.147, 0.235, 0.033))
	mat.set_shader_parameter("puna_straw", Vector3(0.26, 0.26, 0.05))
	mat.set_shader_parameter("puna_olive", Vector3(0.05, 0.095, 0.013))
	mat.set_shader_parameter("puna_soil", Vector3(0.073, 0.04, 0.02))
	mat.set_shader_parameter("green_rain", Vector2(500.0, 1300.0))
	mat.set_shader_parameter("green_k", 0.6)
	mat.set_shader_parameter("desert_variety", 1.0)
	mat.set_shader_parameter("sbv_on", 0.0 if OS.get_cmdline_user_args().has("--no-sbv") else 1.0)   # the volcanic palette (es_ground.gdshader)                 # pavement, drifts and iron stain break the floors (0.35 read as one tiled sheet)
	mat.set_shader_parameter("tree_line", float(rg.call("drawn_of_real", float(clim.get("tree_line_real_m", TREE_REAL)))))
	mat.set_shader_parameter("tree_line_soft", 36.0)
	mat.set_shader_parameter("forest_far", 0.6)
	mat.set_shader_parameter("forest_fade", Vector2(900.0, 1600.0) if OS.get_cmdline_user_args().has("--old-tree-lod") else Vector2(1400.0, 2550.0))
	mat.set_shader_parameter("woods_turn", 0.0 if OS.get_cmdline_user_args().has("--no-woods-turn") else 1.0)
	mat.set_shader_parameter("forest_low", Vector2(-9000.0, -8990.0))


## the rules for what grows and lies (krator/biome_lie.gd), where they draw the ground. Read-only, so the workers share the one.
## --no-rules-plants: the plants, the sward and the stones as they are without
var _lie: RefCounted = null
func biome_lie() -> RefCounted:
	if _lie == null and metrics.has("biome_soils") and not OS.get_cmdline_user_args().has("--no-rules-plants"):
		_lie = BiomeLie.make(region.get("off"), CONTROL)
	return _lie


## THE NEAR GROUND (krator/near_ground.gd): the land at a walker's feet with its lumps, its loose stones, their shade and its grass, out of
## the stations' pages and the towns. Only with --soils, and with something to draw with. --no-near-ground, --no-near-grass
func lay_near_ground() -> void:
	if not metrics.has("biome_soils") or DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--no-near-ground"):
		return
	var rects: Array = towns.call("keep_rects") if towns != null else []
	var discs: Array = []
	if kyrene != null and (kyrene.get("hosts") as Dictionary).has("kf-darling"):
		var o: Vector2 = (kyrene.get("hosts") as Dictionary)["kf-darling"].get("origin")
		discs.append([o.x, o.y, float(kyrene.call("_reach_of", "kf-darling", 0.0))])
	near_ground = NearGround.new()
	near_ground.name = "NearGround"
	add_child(near_ground)
	# (it runs through a station's square and keeps off only what lies flat in it: krator/near_ground.gd open_ground)
	var stations: Array = sites.call("keep_rects", 12.0) if sites != null else []
	var ko := NearGround.open_ground({"keep_rects": rects, "keep_discs": discs}, stations, "res://data/se-basins/solids.json", region.get("off"))
	metrics["near_open_stations"] = [(ko["squares"] as Array).size(), stations.size()]
	if not near_ground.setup(region, ko):
		near_ground.queue_free()
		near_ground = null


## the stations, each by its own builder, on the drawn ground (se_basins/sb_sites.gd)
func _setup_sites() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-se-sites"):
		return
	var t0 := Time.get_ticks_msec()
	sites = SbSites.new()
	sites.name = "SeStations"
	sites.set("defer", defer_stations())
	sites.connect("station_built", func(_sid: String, lk: Node3D) -> void:
		if sampler != null and lk != null and is_instance_valid(lk):
			sampler.call("_stamp_footprints", lk))
	anchor.add_child(sites)
	# the hazard world on the floating origin: its set under the anchor, the walker's feet taken into it (se_basins/
	# sb_hazard_world.gd); Ricochet's builder writes its records in that frame (rp_region_look.gd _register_hazards)
	if hazard_world != null:
		hazard_world.queue_free()
	hazard_world = SbHazardWorld.attach_framed(self, anchor)
	sites.call("place", region, _cli_only, cam, hazard_world)
	if defer_stations():
		var s0 := _start_point()
		SiteGate.update(sites, Vector3(s0.x, 0.0, s0.y))
	metrics["lakes_dug_dry"] = _dry_dug_lakes()
	metrics["hazards"] = hazard_world.count()
	metrics["sites"] = (sites.call("report") as Dictionary).duplicate(true)
	metrics["sites_ms"] = Time.get_ticks_msec() - t0
	print("se_basins_open: %d stations in %d ms, placed %s, missing %s" % [int((metrics["sites"]["placed"] as Dictionary).get("stations", 0)),
		int(metrics["sites_ms"]), str(metrics["sites"]["placed"]), str(metrics["sites"]["missing"])])


## A LAKE STANDS NO HIGHER THAN ITS LOWEST OUTLET (the grey diamond in the sky over Terraces and Siphon Breach, PLAN issues 12,
## 15 and 16): the bake's lakes lie at the levels of the model's ground, and the relief and the landforms cut deeper since:
## se.lake.-13.-4's rows at 43.5 m stood up to 190 m over the ground, their 72 m strips stepped into a diamond seen from
## the pits. The shared region judges a lake with no basin by its family, the id's first three parts, which for this bake's
## ids (se.lake.<tile x>.<tile z>.<row>) lumps a whole tile column's lakes together, so one row on dry ground kept them all.
## Here a lake is its tile's rows at one level; its shore is the ground just past each row's ends and past its first and
## last rows; its spill is the shore's 10th percentile. A lake over its spill by more than 3 m is lowered to it (each row's
## level, the old one kept as level0; the region's drawn rows freed and redrawn at the new level, the ground hiding what
## stands over it), and one left with no row's middle under the new level is judged dry as the region judges a lake with no
## basin (krator/xa_region_ground.gd _dry_ids, read in place). The count of rows changed
func _dry_dug_lakes() -> int:
	var lakes: Variant = region.get("region_lakes")
	var dry: Variant = region.get("_dry_ids")
	if not (lakes is Array) or not (dry is Dictionary):
		return 0
	var fam := {}
	for L_v: Variant in lakes:
		var L: Dictionary = L_v
		if L.has("clip") or not L.has("box"):
			continue
		var parts := str(L["id"]).split(".")
		var key := ".".join(parts.slice(0, parts.size() - 1)) + "@%.2f" % float(L["level"])
		if not fam.has(key):
			fam[key] = []
		(fam[key] as Array).append(L)
	var n := 0
	var n_dry := 0
	var nodes: Variant = region.get("_lake_nodes")
	var listed: Variant = region.get("lakes_dry")
	for key: String in fam.keys():
		var rows: Array = fam[key]
		var lv := float((rows[0] as Dictionary)["level"])
		var shore: Array = []
		var zlo := INF
		var zhi := -INF
		for R: Dictionary in rows:
			var b: Array = R["box"]
			var zm := 0.5 * (float(b[1]) + float(b[3]))
			shore.append(float(region.call("height_at", float(b[0]) - 12.0, zm)))
			shore.append(float(region.call("height_at", float(b[2]) + 12.0, zm)))
			zlo = minf(zlo, float(b[1]))
			zhi = maxf(zhi, float(b[3]))
		for R2: Dictionary in rows:
			var b2: Array = R2["box"]
			for f: float in [0.1, 0.3, 0.5, 0.7, 0.9]:
				var xq := lerpf(float(b2[0]), float(b2[2]), f)
				if float(b2[1]) <= zlo + 1.0:
					shore.append(float(region.call("height_at", xq, zlo - 12.0)))
				if float(b2[3]) >= zhi - 1.0:
					shore.append(float(region.call("height_at", xq, zhi + 12.0)))
		shore.sort()
		var spill: float = shore[int(floor(0.1 * float(shore.size() - 1)))]
		if spill >= lv - 3.0:
			continue
		var wet := false
		for R3: Dictionary in rows:
			var b3: Array = R3["box"]
			if float(region.call("height_at", 0.5 * (float(b3[0]) + float(b3[2])), 0.5 * (float(b3[1]) + float(b3[3])))) < spill - 0.5:
				wet = true
				break
		for R4: Dictionary in rows:
			var id4 := str(R4["id"])
			R4["level0"] = lv
			R4["level"] = spill
			if not wet:
				(dry as Dictionary)[id4] = true
				if listed is Array and not (listed as Array).has(id4):
					(listed as Array).append(id4)
			if nodes is Dictionary and (nodes as Dictionary).has(id4):
				var nd := (nodes as Dictionary)[id4] as Node
				if nd != null and is_instance_valid(nd):
					nd.queue_free()
				(nodes as Dictionary).erase(id4)
			n += 1
		if not wet:
			n_dry += rows.size()
	if n > 0:
		region.set("_last_water", Vector2(INF, INF))
		print("se_basins_open: %d lake rows over their outlets lowered to them (%d left dry)" % [n, n_dry])
	return n


## KYRENE'S FALL ON THE MAP (se_basins/sb_kyrene.gd): its ten pieces at true scale by its own builder, and the trail along the track.
## After the stations (their pages are in the ground it seats on, and it keeps off them), before the plants (which keep off it)
func _setup_kyrene() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-kyrene"):
		return
	var t0 := Time.get_ticks_msec()
	var only: Array = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--kyrene-only="):
			only = Array(a.get_slice("=", 1).split(","))
	kyrene = SbKyrene.new()
	kyrene.name = "Kyrene"
	kyrene.set("defer", defer_stations())
	anchor.add_child(kyrene)
	kyrene.call("setup", region, sites.call("keep_rects", 12.0) if sites != null else [], only)
	if defer_stations():
		var s0 := _start_point()
		kyrene.call("follow", Vector3(s0.x, 0.0, s0.y), true)
	metrics["kyrene"] = {"pieces": (kyrene.get("report") as Dictionary).duplicate(true), "notes": (kyrene.get("notes") as Array).duplicate(),
		"ms": Time.get_ticks_msec() - t0}
	print("se_basins_open: Kyrene's %d pieces in %d ms; %s" % [(kyrene.get("hosts") as Dictionary).size(), int(metrics["kyrene"]["ms"]),
		"; ".join(PackedStringArray(kyrene.get("notes")))])


## THE SETTLEMENTS (se_basins/sb_towns.gd): each laid out on the drawn ground from its plan and drawn from the kit packs, clear of the
## stations' pages and Kyrene's pieces
func _setup_towns() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-se-towns"):
		return
	var t0 := Time.get_ticks_msec()
	var only: Array = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--se-towns-only="):
			only = Array(a.get_slice("=", 1).split(","))
	var avoid: Array = sites.call("keep_rects", 12.0) if sites != null else []
	if kyrene != null:
		avoid.append_array(kyrene.call("keep_rects"))
	towns = SbTowns.new()
	towns.name = "Towns"
	anchor.add_child(towns)
	towns.call("setup", region, avoid, only)
	metrics["towns"] = {"towns": (towns.get("report") as Dictionary).duplicate(true), "notes": (towns.get("notes") as Array).duplicate(),
		"ms": Time.get_ticks_msec() - t0}
	print("se_basins_open: %d settlements in %d ms; %s" % [(towns.get("towns") as Dictionary).size(), int(metrics["towns"]["ms"]),
		"; ".join(PackedStringArray(towns.get("notes")))])


## the kits' plants and boulders between the stations (se_basins/sb_flora.gd), and the licensed rock sets where they are
## checked out (krator/rocks/krock_stream.gd: idle without them)
func _setup_flora() -> void:
	if not metrics.get("ground_loaded", false):
		return
	var keep: Array = sites.call("keep_rects", 12.0) if sites != null else []
	if kyrene != null:
		keep.append_array(kyrene.call("keep_rects"))
	if towns != null:
		keep.append_array(towns.call("keep_rects"))
	var tb_l: Node3D = null
	var rp_l: Node3D = null
	if sites != null:
		for lk_v: Variant in (sites.get("looks") as Dictionary).values():
			var lk := lk_v as Node3D
			if tb_l == null and lk.get("_tb_root") != null:
				tb_l = lk
			if rp_l == null and lk.get("_rp_root") != null:
				rp_l = lk
	# with no station built (--no-se-sites), a bare look of each kind lends its prototypes
	if tb_l == null:
		tb_l = preload("res://tectonic_basin/tb_region_look.gd").new()
		tb_l.name = "TbProtos"
		anchor.add_child(tb_l)
		tb_l.call("_ensure_shared_assets")
		if sites != null:
			(sites.get("_first") as Dictionary)["tb"] = tb_l
	if rp_l == null:
		rp_l = preload("res://ricochetpeaks/rp_region_look.gd").new()
		rp_l.name = "RpProtos"
		anchor.add_child(rp_l)
		rp_l.call("_ensure_assets")
		if sites != null:
			(sites.get("_first") as Dictionary)["rp"] = rp_l
	flora = SbFlora.new()
	flora.name = "SeFlora"
	flora.set("lie", biome_lie())
	land_green = LandGreen.make(biome_lie())
	var args := OS.get_cmdline_user_args()
	flora.set("own_stones", biome_lie() != null and RockCat.own() and not args.has("--no-rocks") and not args.has("--no-field-stones"))
	anchor.add_child(flora)
	flora.call("setup", region, keep, tb_l, rp_l)
	_set_pits()
	if not OS.get_cmdline_user_args().has("--no-rocks"):
		rocks = KRockStream.new()
		rocks.name = "Rocks"
		anchor.add_child(rocks)
		region.call("region_of", 1.0e9, 1.0e9)      # the polygons cached here, on the main thread, before the workers read them
		rocks.call("setup", region, {"seed": 0x53455243, "slope_shift": 0.15, "keep_rects": keep, "keep_discs": [],
			"place_k": _rock_place_k.bind(region), "lie": biome_lie()})
		metrics["rocks"] = (rocks.get("stats") as Dictionary).duplicate()


## THE SWARD (PLAN issue 8): Greater Xanadu's 3D grass over this region's cover, under the anchor. --no-grass
func _setup_grass() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-grass"):
		return
	var t0 := Time.get_ticks_msec()
	var town_rects: Array = kyrene.call("keep_rects") if kyrene != null else []
	if towns != null:
		town_rects.append_array(towns.call("keep_rects"))
	sampler = SbSampler.new(region)
	sampler.set("lie", biome_lie())
	sampler.call("setup", metrics.get("pits", []), town_rects,
		(sites.get("looks") as Dictionary).values() if sites != null else [])
	grass = SbGrass.new()
	grass.name = "Sward"
	grass.set("parent_frame", true)
	anchor.add_child(grass)
	grass.call("shade_by_ranges")
	# (not bind(): its first build is on this thread; the sward's own _process builds on its workers)
	grass.set("sampler", sampler)
	grass.set("cam", cam)
	metrics["grass"] = {"ms": Time.get_ticks_msec() - t0, "footprints": int((sampler.get("stats") as Dictionary)["footprints"])}


## THE AIR (PLAN issues 7 and 9). --no-se-air: the look as it was set up
func _setup_air() -> void:
	if not metrics.get("ground_loaded", false) or sky == null or OS.get_cmdline_user_args().has("--no-se-air"):
		return
	air = SbAir.new()
	air.name = "SeAir"
	add_child(air)
	air.call("setup", sky, xlook, look, region, sites)


## THE MAARS' MICROCLIMATE (the owner, 2026-12-22: the pits' floors "a lusher yellow/green ... a unique microclimate"). Each
## landform maar (sb_sites.gd pits) with its floor's height and the plain's round it (the median of 24 points at 1.7 rims), to
## the ground shader (its sward and oxidised rim) and the plants (sb_flora.gd: the floors' understory and alien grass)
func _set_pits() -> void:
	var lst: Array = sites.get("pits") if sites != null else []
	var P4 := PackedVector4Array()
	var PH := PackedVector4Array()
	var recs: Array = []
	for it_v: Variant in lst:
		var P: Vector4 = (it_v as Array)[1]
		var fy := float(region.call("height_at", P.x, P.y))
		var ring: Array = []
		for i: int in 24:
			var a := TAU * float(i) / 24.0
			ring.append(float(region.call("height_at", P.x + cos(a) * P.w * 1.7, P.y + sin(a) * P.w * 1.7)))
		ring.sort()
		var py := maxf(float(ring[12]), fy + 20.0)
		P4.append(P)
		PH.append(Vector4(fy, py, 0.0, 0.0))
		recs.append({"station": (it_v as Array)[0], "at": Vector2(P.x, P.y), "floor_r": P.z, "rim_r": P.w, "floor_y": fy, "plain_y": py})
		if P4.size() >= 24:
			break
	var mg: ShaderMaterial = region.get("mat_ground")
	if mg != null and not P4.is_empty():
		while P4.size() < 24:
			P4.append(Vector4.ZERO)
			PH.append(Vector4.ZERO)
		mg.set_shader_parameter("sbv_pits", P4)
		mg.set_shader_parameter("sbv_pit_h", PH)
		mg.set_shader_parameter("sbv_pit_count", recs.size())
	metrics["pits"] = recs
	if flora != null:
		flora.call("set_pits", recs)


## RICOCHET'S CRAGS AND SCREE (owner, 2026-12-21: "add rock outcrops and scree to the Ricochet peaks"). The range the bake
## lays on Ricochet (openworld/se-basins/tools/bake_se_drawn.py RELIEF) is 16 m cells: its peaks read as smooth domes. The rock
## planner (krator/rocks/krock_scatter.gd) already puts outcrops on convex crests and talus under what the shader draws as
## rock; on Ricochet they come thicker and bigger: crags of 9-25 m on the crests, scree fans under every face, more erratics
## in the bowls. Elsewhere the planner's own weights. -> Vector2(density, size) for a class at a scene point
const RICOCHET_ROCKS := {"outcrop": Vector2(7.0, 3.2), "talus": Vector2(4.0, 1.7), "erratic": Vector2(2.5, 1.5)}


static func _rock_place_k(x: float, z: float, cls: String, rg: RefCounted) -> Vector2:
	if not RICOCHET_ROCKS.has(cls) or str(rg.call("region_of", x, z)) != "ricochetpeaks":
		return Vector2.ONE
	return RICOCHET_ROCKS[cls]


## THE MAP (se_basins/sb_map.gd): the host's minimap painted from the ground round the eye, its places named. --no-map: blank
var map: Node = null


func _setup_hud() -> void:
	super._setup_hud()
	if host != null and host.get("ui") is KratorHostUI:
		(host.get("ui") as KratorHostUI).register_shortcut(
			"se_town_trade", "Settlement & Simulation", "Trade at Darling Scrap Market", "B", KEY_B,
			func() -> void: open_nearest_town_trade()
		)
	if region == null or not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-map"):
		return
	map = preload("res://se_basins/sb_map.gd").new()
	map.name = "Map"
	add_child(map)
	map.call("setup", self)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo and (ev as InputEventKey).keycode == KEY_B:
		if open_nearest_town_trade():
			get_viewport().set_input_as_handled()
			return
	super._unhandled_input(ev)


var _open_trade_sim: Node = null


func open_nearest_town_trade(target_sim: Node = null) -> bool:
	var s: Node = target_sim if target_sim != null and is_instance_valid(target_sim) else (kyrene.call("darling_sim") as Node if kyrene != null else null)
	if s == null and kyrene != null:
		kyrene.call("ensure_sim_ready", "kf-darling", cam.global_position if cam != null else Vector3.ZERO)
		s = kyrene.call("darling_sim") as Node
	if s == null or not s.has_method("shop_record"):
		return false
	var shop: Dictionary = s.call("shop_record")
	if shop.is_empty():
		return false
	_open_trade_sim = s
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			if _open_trade_sim != null and is_instance_valid(_open_trade_sim):
				_open_trade_sim.call("book_player_trade", kind, good, n))
	_trade_win.call("bind", s.get("kmoney"), shop, s.call("get_player_inv"), "player")
	_trade_win.visible = true
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))
	return true


## the whole region on M (krator/region_map.gd finds this)
var _region_map_src: RefCounted = null


func region_map_source() -> RefCounted:
	if region == null or not metrics.get("ground_loaded", false):
		return null
	if _region_map_src == null:
		_region_map_src = preload("res://krator/region_map_ground.gd").of_region(self, region, "res://se_basins/sb_region_map.gd")
	return _region_map_src


## the station's pin in the scene frame (INF where it has none)
func station_point(sid: String) -> Vector2:
	var p: Vector2 = region.call("station_point", sid) if region != null else Vector2(INF, INF)
	if p.x == INF and sites != null and (sites.get("frames") as Dictionary).has(sid):
		p = ((sites.get("frames") as Dictionary)[sid] as Dictionary).drawn_point    # a pin the SE bake has not (the Great Chasm's sill)
	return p


func _start_point() -> Vector2:
	var p := station_point(_cli_start)
	if p.x == INF:
		p = place_point(_cli_start)
	if p.x == INF:
		p = station_point("pitfloor")
	return p if p.x != INF else Vector2.ZERO


func _apply_initial_view() -> void:
	if region == null or not metrics.get("ground_loaded", false):
		super._apply_initial_view()
		return
	var st := _start_point()
	if _cli_walk.x != INF:
		st = _cli_walk
	region.call("rebase_to", st.x, st.y)
	var o: Vector2 = region.get("origin")
	_cli_walk = Vector2(st.x - o.x, st.y - o.y)
	_settle_ground(Vector3(st.x, float(region.call("height_at", st.x, st.y)) + 2.0, st.y))
	if sites != null:
		SiteGate.update(sites, Vector3(st.x, 0.0, st.y))
	if kyrene != null:
		kyrene.call("follow", Vector3(st.x, 0.0, st.y), true)
	if flora != null:
		flora.call("settle", Vector3(st.x, 0.0, st.y))
	region.call("collide_now", Vector3(st.x, float(region.call("height_at", st.x, st.y)), st.y))
	super._apply_initial_view()


## the rings round a scene point built before going on (the first view, a shot's jump)
func _settle_ground(at_scene: Vector3) -> void:
	var t0 := Time.get_ticks_msec()
	var at_local: Vector3 = region.call("scene_to_local", at_scene)
	var sys_args := OS.get_cmdline_args()
	var fast_settle := _batch_jobs.is_empty() and _shot_path == "" and not sys_args.has("--script") and not sys_args.has("-s") \
		and DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--full-settle")
	var cap_ms := 900000 if not _batch_jobs.is_empty() else 120000
	region.call("cache_begin", "se_basins")
	region.set("settle_max_tile_lv", 0 if fast_settle else -1)
	region.set("settling_blocking", true)
	while true:
		region.call("update_local", at_local)
		if bool(region.call("is_near_settled", 0) if fast_settle else region.call("is_settled")):
			break
		if Time.get_ticks_msec() - t0 > cap_ms:
			push_warning("se_basins_open: the ground did not settle in %d s" % (cap_ms / 1000))
			break
		OS.delay_msec(2)
	region.set("settling_blocking", false)
	region.set("settle_max_tile_lv", -1)
	if fast_settle and not bool(region.call("is_settled")):
		region.set("_close_cache_when_settled", true)
	else:
		region.call("cache_end")
	_settle_ms = Time.get_ticks_msec() - t0


func _active_city_roots() -> Array:
	var out: Array = []
	if towns != null and towns.get("towns") is Dictionary:
		for tr_v: Variant in (towns.get("towns") as Dictionary).values():
			var nd := (tr_v as Dictionary).get("node") as Node3D
			if nd != null and is_instance_valid(nd):
				for ch: Node in nd.get_children():
					if ch is Node3D and (ch.has_meta("krator_city_lighting") or ch.has_meta("blind_interiors") or ch.has_meta("door_rig")):
						out.append(ch)
	if kyrene != null and kyrene.get("hosts") is Dictionary:
		for kh_v: Variant in (kyrene.get("hosts") as Dictionary).values():
			if kh_v is Node:
				for ch2: Node in (kh_v as Node).find_children("*", "Node3D", true, false):
					if ch2.has_meta("krator_city_lighting") or ch2.has_meta("blind_interiors") or ch2.has_meta("door_rig"):
						out.append(ch2)
	return out


func height_at(x: float, z: float) -> float:
	if region == null or not metrics.get("ground_loaded", false):
		return 0.0
	return float(region.call("local_h", x, z))


func _rebase_locals() -> void:
	var delta: Vector3 = region.call("maybe_rebase", cam.global_position)
	if delta == Vector3.ZERO:
		return
	walker.global_position += delta
	cam.global_position += delta
	for n: Node3D in [flora_root, wall_root, people_root]:
		n.position += delta
	stats["rebases"] = region.get("rebases")


## the eye to a scene point at once: the origin there, the rings, plants and collision round it built before this returns
func jump_to(scene_x: float, scene_z: float, rise: float = 150.0) -> Vector3:
	var delta: Vector3 = region.call("rebase_to", scene_x, scene_z)
	walker.global_position += delta
	for n: Node3D in [flora_root, wall_root, people_root]:
		n.position += delta
	var o: Vector2 = region.get("origin")
	var gy: float = region.call("height_at", scene_x, scene_z)
	cam.global_position = Vector3(scene_x - o.x, gy + rise, scene_z - o.y)
	_settle_ground(Vector3(scene_x, gy + rise, scene_z))
	if sites != null:
		SiteGate.update(sites, Vector3(scene_x, gy + rise, scene_z))
	if flora != null:
		flora.call("settle", Vector3(scene_x, gy, scene_z))
	if highways != null:
		highways.update(Vector3(scene_x, gy, scene_z), true)
	if kyrene != null:
		kyrene.call("follow", Vector3(scene_x, gy + rise, scene_z), true)
	region.call("collide_now", Vector3(scene_x, gy, scene_z))
	return delta


## the host's views: the main Kyrene wreck, every settlement (Darling, sb_towns settlements, and station-drawn camps in places.json), and each biome station
func site_pois() -> Array:
	var out: Array = []
	if region == null:
		return out
	# 1. The main Kyrene wreck (kf-wreck: 6.4 km hull + south end cap)
	if kyrene != null and (kyrene.get("hosts") as Dictionary).has("kf-wreck"):
		var wh: Node = (kyrene.get("hosts") as Dictionary)["kf-wreck"]
		var wo: Vector2 = wh.get("origin")
		var wrec: Dictionary = ((kyrene.get("places") as Dictionary).get("kyrene", {}) as Dictionary).get("kf-wreck", {})
		var wtr: Array = wrec.get("track", [0.5892, -0.808])
		var wax := Vector2(float(wtr[0]), float(wtr[1])).normalized()
		var wside := Vector2(-wax.y, wax.x)
		var seat_y := _under(Vector3(wo.x, 0.0, wo.y))
		var mouth_xz := wo + wax * -4900.0 + wside * -850.0
		var mouth_at := wo + wax * -1300.0
		var mouth_ey := maxf(seat_y + 340.0, _under(Vector3(mouth_xz.x, 0.0, mouth_xz.y)) + 110.0)
		out.append({
			"label": "Kyrene Wreck: Main Hull & Open Barrel",
			"place_id": "kf-wreck",
			"scene_eye": Vector3(mouth_xz.x, mouth_ey, mouth_xz.y),
			"scene_at": Vector3(mouth_at.x, seat_y + 760.0, mouth_at.y),
		})
		var air_xz := wo + wax * -7800.0 + wside * 4800.0
		var air_at := wo + wax * -500.0
		var air_ey := maxf(seat_y + 2200.0, _under(Vector3(air_xz.x, 0.0, air_xz.y)) + 900.0)
		out.append({
			"label": "Kyrene Wreck: Aerial Panorama",
			"place_id": "kf-wreck",
			"scene_eye": Vector3(air_xz.x, air_ey, air_xz.y),
			"scene_at": Vector3(air_at.x, seat_y + 440.0, air_at.y),
		})
	# 2. Darling (kf-darling, Kyrene's 2,000-person scrap town with terrace & 68 m sun tube)
	var covered_settlements := {}
	if kyrene != null and (kyrene.get("hosts") as Dictionary).has("kf-darling"):
		var dh: Node = (kyrene.get("hosts") as Dictionary)["kf-darling"]
		var do0: Vector2 = dh.get("origin")
		var drec: Dictionary = ((kyrene.get("places") as Dictionary).get("kyrene", {}) as Dictionary).get("kf-darling", {})
		var dtr: Array = drec.get("track", [0.5848, -0.8112])
		var dax := Vector2(float(dtr[0]), float(dtr[1])).normalized()
		var dside := Vector2(-dax.y, dax.x)
		var dat_xz := do0 + dax * -195.0
		var deye_xz := do0 + dax * -465.0 + dside * -170.0
		var dgy := _under(Vector3(dat_xz.x, 0.0, dat_xz.y))
		var dey := maxf(dgy + 92.0, _under(Vector3(deye_xz.x, 0.0, deye_xz.y)) + 26.0)
		out.append({
			"label": "Settlement: Darling",
			"place_id": "kf-darling",
			"settlement_id": "darling",
			"scene_eye": Vector3(deye_xz.x, dey, deye_xz.y),
			"scene_at": Vector3(dat_xz.x, dgy + 8.0, dat_xz.y),
		})
		covered_settlements["darling"] = true
	# 3. Every SE Basins town & sub-site built by sb_towns.gd
	var all_srecs: Dictionary = {}
	if towns != null and towns.get("places") is Dictionary:
		all_srecs = ((towns.get("places") as Dictionary).get("settlements", {}) as Dictionary)
	elif FileAccess.file_exists("res://se_basins/places.json"):
		var pl_doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://se_basins/places.json"))
		if pl_doc is Dictionary:
			all_srecs = (pl_doc as Dictionary).get("settlements", {})
	if towns != null and towns.get("towns") is Dictionary:
		var ts: Dictionary = towns.get("towns")
		var tkeys := ts.keys()
		tkeys.sort()
		for tid_v: Variant in tkeys:
			var tid := String(tid_v)
			var td: Dictionary = ts[tid]
			var base_id := tid.get_slice("/", 0)
			var raw_nm := String((all_srecs.get(base_id, {}) as Dictionary).get("name", base_id.replace("-", " ").capitalize()))
			var clean_nm := raw_nm.get_slice(",", 0).strip_edges()
			if tid.contains("/"):
				clean_nm += " (%s)" % tid.get_slice("/", 1).capitalize()
			var vp := _frame_town_view(td)
			out.append({
				"label": "Settlement: %s" % clean_nm,
				"place_id": tid,
				"settlement_id": base_id,
				"scene_eye": vp[0],
				"scene_at": vp[1],
			})
			covered_settlements[base_id] = true
	# 4. Station-drawn settlements/camps in places.json (The Sill, Scarp Pass tollhouse, The Halves, Ricochet claims/refuge/bandits, Yuni-Gate)
	if sites != null and not all_srecs.is_empty():
		var skeys := all_srecs.keys()
		skeys.sort()
		for sid_v: Variant in skeys:
			var sid := String(sid_v)
			if covered_settlements.has(sid):
				continue
			var srec: Dictionary = all_srecs[sid]
			var cpts := _camp_scene_points(sid)
			if cpts.is_empty() and srec.has("drawn"):
				var fallback_pt: Vector2 = region.call("sphere_to_scene", float(srec["drawn"][0]), float(srec["drawn"][1]))
				if fallback_pt.is_finite():
					cpts.append(fallback_pt)
			if cpts.is_empty():
				continue
			var clean_s := String(srec.get("name", sid.replace("-", " ").capitalize())).get_slice(",", 0).strip_edges()
			var cvp := _frame_points_view(cpts)
			out.append({
				"label": "Settlement: %s" % clean_s,
				"place_id": sid,
				"settlement_id": sid,
				"scene_eye": cvp[0],
				"scene_at": cvp[1],
			})
			covered_settlements[sid] = true
	# 5. All natural biome stations (clamped clear of surrounding maar/canyon rims)
	if sites != null:
		for ks_v: Variant in SbSites.all_stations():
			var ks: Array = ks_v
			var p := station_point(str(ks[1]))
			if p.x == INF:
				continue
			var gy := float(region.call("height_at", p.x, p.y))
			var sx := p.x - 420.0
			var sz := p.y + 520.0
			var sey := maxf(gy + 260.0, _under(Vector3(sx, 0.0, sz)) + 45.0)
			out.append({"label": "%s: %s" % [str(ks[0]), str(ks[1])], "scene_eye": Vector3(sx, sey, sz),
				"scene_at": Vector3(p.x, gy, p.y)})
	return out


## scene-frame footprints of a station-drawn settlement's placed Camp_* dwellings (krator/station_camps.gd)
func _camp_scene_points(settlement_id: String) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	if sites == null or region == null or not (sites.get("looks") is Dictionary):
		return pts
	var needle := "_" + settlement_id
	for lk_v: Variant in (sites.get("looks") as Dictionary).values():
		var lk := lk_v as Node3D
		if lk == null or not is_instance_valid(lk):
			continue
		for ch: Node in lk.find_children("Camp_*", "Node3D", true, false):
			var nm := String(ch.name)
			if nm.contains(needle + "_") or nm.contains(needle + "-"):
				var sc: Vector3 = region.call("local_to_scene", (ch as Node3D).global_position)
				pts.append(Vector2(sc.x, sc.z))
	return pts


## frame a settlement's actual built lots from an unoccluded sunlit quarter above local ground/water
func _frame_town_view(td: Dictionary) -> Array:
	var orig: Vector2 = td.get("origin", Vector2.ZERO)
	var lots: Array = td.get("lots", [])
	var bldg_pts: Array[Vector2] = []
	var all_pts: Array[Vector2] = []
	for l_v: Variant in lots:
		var l: Dictionary = l_v
		var pt := orig + Vector2(float(l.get("x", 0.0)), float(l.get("z", 0.0)))
		all_pts.append(pt)
		if String(l.get("kind", "building")) != "field" and String(l.get("role", "")) != "field":
			bldg_pts.append(pt)
	var use_pts: Array[Vector2] = bldg_pts if not bldg_pts.is_empty() else all_pts
	if use_pts.is_empty():
		use_pts.append(orig)
	return _frame_points_view(use_pts)


func _frame_points_view(use_pts: Array[Vector2]) -> Array:
	var center := use_pts[0]
	var span := 42.0
	if use_pts.size() > 1:
		var sum := Vector2.ZERO
		for p: Vector2 in use_pts:
			sum += p
		center = sum / float(use_pts.size())
		var max_r := 32.0
		for p2: Vector2 in use_pts:
			max_r = maxf(max_r, center.distance_to(p2))
		span = clampf(max_r, 32.0, 260.0)
	var tgy := _under(Vector3(center.x, 0.0, center.y))
	var at3 := Vector3(center.x, tgy + 5.5, center.y)
	var dist := clampf(span * 1.25 + 78.0, 105.0, 320.0)
	var rise := clampf(dist * 0.46, 50.0, 155.0)
	var best_eye := Vector3(center.x - dist * 0.65, tgy + rise, center.y + dist * 0.76)
	var best_score := INF
	for ai in range(8):
		var ang := deg_to_rad(125.0 + float(ai) * 45.0)
		var ex := center.x + cos(ang) * dist
		var ez := center.y + sin(ang) * dist
		var egy := _under(Vector3(ex, 0.0, ez))
		var ey := maxf(tgy + rise, egy + 20.0)
		var cand := Vector3(ex, ey, ez)
		var penalty := absf(egy - tgy) * 0.35 + float(mini(ai, 8 - ai)) * 4.0
		for f: float in [0.32, 0.64]:
			var mx := lerpf(center.x, ex, f)
			var mz := lerpf(center.y, ez, f)
			var mgy := _under(Vector3(mx, 0.0, mz))
			var ray_y := lerpf(at3.y, ey, f)
			if mgy > ray_y - 4.0:
				penalty += (mgy - (ray_y - 4.0)) * 25.0
		if penalty < best_score:
			best_score = penalty
			best_eye = cand
	return [best_eye, at3]


func go_view(pd: Dictionary) -> void:
	var e: Vector3 = pd["scene_eye"]
	var t: Vector3 = pd["scene_at"]
	jump_to(e.x, e.z, e.y - float(region.call("height_at", e.x, e.z)))
	var o: Vector2 = region.get("origin")
	walk_mode = false
	_look_from(Vector3(e.x - o.x, e.y, e.z - o.y), Vector3(t.x - o.x, t.y, t.z - o.y))
	if str(pd.get("place_id", "")) == "kf-darling" and kyrene != null:
		kyrene.call("ensure_sim_ready", "kf-darling", cam.global_position)


func _process(dt: float) -> void:
	if _quitting:
		return
	super._process(dt)
	if region == null or cam == null or not metrics.get("ground_loaded", false):
		return
	_rebase_locals()
	var mg: ShaderMaterial = region.get("mat_ground")
	var org: Vector2 = region.get("origin")
	if org != _noise_o:
		_noise_o = org
		mg.set_shader_parameter("noise_off", org)
	if sky != null and sky.get("sun") != null:
		var sw := (sky.get("sun") as DirectionalLight3D).global_transform.basis.z.normalized()
		if sw.dot(_sun_w) < SUN_W_EPS:
			_sun_w = sw
			mg.set_shader_parameter("sun_w", sw)
	_gate_tick += 1
	if _gate_tick % 8 == 0 and sites != null:
		gate_stats["SeStations"] = SiteGate.update(sites, anchor.to_local(cam.global_position))
	var eye_s: Vector3 = region.call("local_to_scene", cam.global_position)
	if land_green != null:
		land_green.call("step", eye_s.x, eye_s.z, dt)
	if air != null:
		air.call("frame", dt, eye_s, cam.global_position, _under(eye_s))
	var foot := walker.global_position if walk_mode and walker != null else Vector3(INF, 0.0, 0.0)
	region.call("update_local", cam.global_position, foot)
	if near_ground != null:
		near_ground.step(cam.global_position, foot, dt)
		if grass != null:
			grass.set("near_elsewhere", near_ground.has_grass())      # one grass at the walker's feet, not two
			grass.set("near_by", near_ground if near_lawns else null)
	if flora != null:
		flora.call("update", eye_s)
		if _batch_wait > 0 and _batch_wait < 40 and bool(flora.call("stale")):
			_batch_wait = 40
	if highways != null:
		highways.update(eye_s)
	if rocks != null:
		rocks.call("update", eye_s, region.call("local_to_scene", walker.global_position) if walk_mode and walker != null else Vector3(INF, 0.0, 0.0))
	if kyrene != null and sky != null:
		kyrene.call("tick_sim", dt, float(sky.day), float(sky.hour), cam.global_position)
		if _batch_wait > 0 and _batch_wait < 30 and bool(kyrene.call("is_darling_crowd_dressing")):
			_batch_wait = 30
	if Engine.get_process_frames() % 30 == 0:
		for k: String in (region.get("stats") as Dictionary).keys():
			stats[k] = (region.get("stats") as Dictionary)[k]


## the ground under a scene point, or the water over it
func _under(p: Vector3) -> float:
	var y := float(region.call("height_at", p.x, p.z))
	var L: Dictionary = region.call("lake_at", p.x, p.z)
	return y if L.is_empty() else maxf(y, float(L["level"]))


## a piece of Kyrene (sb_kyrene.gd) or a settlement (sb_towns.gd or station-drawn camp in places.json), scene frame; INF if not built
func place_point(id: String) -> Vector2:
	if kyrene != null and (kyrene.get("hosts") as Dictionary).has(id):
		return (kyrene.get("hosts") as Dictionary)[id].get("origin")
	if id == "darling" and kyrene != null and (kyrene.get("hosts") as Dictionary).has("kf-darling"):
		return (kyrene.get("hosts") as Dictionary)["kf-darling"].get("origin")
	if towns != null and (towns.get("towns") as Dictionary).has(id):
		return ((towns.get("towns") as Dictionary)[id] as Dictionary).origin
	var camp_pts := _camp_scene_points(id)
	if not camp_pts.is_empty():
		var s := Vector2.ZERO
		for cp: Vector2 in camp_pts:
			s += cp
		return s / float(camp_pts.size())
	if FileAccess.file_exists("res://se_basins/places.json"):
		var pl: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://se_basins/places.json"))
		if pl is Dictionary:
			var srec: Dictionary = ((pl as Dictionary).get("settlements", {}) as Dictionary).get(id, {})
			if srec.has("drawn") and region != null:
				return region.call("sphere_to_scene", float(srec["drawn"][0]), float(srec["drawn"][1]))
	return Vector2.INF


## a shot batch's jobs in the scene frame, or by station (or "place": a piece of Kyrene or a settlement, by id): "station": "<id>" with "eye_st" / "at_st" [dx, metres over the ground,
## dz] from its pin (and "walk_st" [dx, dz]); "eye_agl" / "at_agl" [x, metres over the ground, z] in the scene frame. The origin
## goes to the job's eye before the frames are counted; the ground, the plants and the rocks round it are built at once
func _next_batch_job() -> void:
	var nxt := _batch_i + 1
	if region != null and nxt < _batch_jobs.size():
		var j: Dictionary = (_batch_jobs[nxt] as Dictionary).duplicate(true)
		if j.has("station") or j.has("place"):
			var sp := station_point(str(j["station"])) if j.has("station") else place_point(str(j["place"]))
			if sp.x == INF:
				print("se_basins_open: the batch's station or place %s has no pin" % str(j.get("station", j.get("place", ""))))
			else:
				for key: String in ["eye", "at"]:
					if j.has(key + "_st"):
						var q: Array = j[key + "_st"]
						j[key + "_agl"] = [sp.x + float(q[0]), float(q[1]), sp.y + float(q[2])]
				if j.has("walk_st"):
					var w: Array = j["walk_st"]
					j["walk_pos"] = [sp.x + float(w[0]), sp.y + float(w[1])]
		var c := Vector2.INF
		if j.has("walk_pos"):
			c = Vector2(float((j["walk_pos"] as Array)[0]), float((j["walk_pos"] as Array)[1]))
		elif j.has("eye"):
			c = Vector2(float((j["eye"] as Array)[0]), float((j["eye"] as Array)[2]))
		elif j.has("eye_agl"):
			c = Vector2(float((j["eye_agl"] as Array)[0]), float((j["eye_agl"] as Array)[2]))
		if c != Vector2.INF:
			var delta: Vector3 = region.call("rebase_to", c.x, c.y)
			for n: Node3D in [flora_root, wall_root, people_root]:
				n.position += delta
			# the ground round the job's spot is loaded BEFORE its heights are read: after a long jump the tiles there are not
			# yet loaded and height_at gives a far value (Ringlake's ground shot stood under its ground, 2026-12-21)
			_settle_ground(Vector3(c.x, 0.0, c.y))
		for key0: String in ["eye", "at"]:
			if j.has(key0 + "_agl"):
				var pa: Array = j[key0 + "_agl"]
				j[key0] = [float(pa[0]), float(region.call("height_at", float(pa[0]), float(pa[2]))) + float(pa[1]), float(pa[2])]
		# then the job's points, once each, into the rebased frame
		var o: Vector2 = region.get("origin")
		if j.has("walk_pos"):
			j["walk_pos"] = [float((j["walk_pos"] as Array)[0]) - o.x, float((j["walk_pos"] as Array)[1]) - o.y]
		for key: String in ["eye", "at"]:
			if j.has(key):
				var p: Array = j[key]
				j[key] = [float(p[0]) - o.x, float(p[1]), float(p[2]) - o.y]
		_batch_jobs[nxt] = j
		print("se_basins_open: shot %d %s eye %s at %s (less the origin), the ground settled in %d ms" % [nxt,
			str(j.get("out", "")).get_file(), str(j.get("eye", [])), str(j.get("at", [])), _settle_ms])
	super._next_batch_job()
	if region == null or _batch_i >= _batch_jobs.size():
		return
	var hui: Variant = host.get("ui") if host != null else null
	if hui != null and bool((_batch_jobs[_batch_i] as Dictionary).get("hide_ui", true)):
		var pill: Variant = (hui as Object).get("show_pill")
		if pill is Control:
			(pill as Control).visible = false
	var cp: Vector3 = region.call("local_to_scene", cam.global_position)
	_settle_ground(cp)
	if flora != null:
		flora.call("settle", cp)
	if highways != null:
		highways.update(cp, true)
	if rocks != null:
		rocks.call("plan_now", cp, region.call("local_to_scene", walker.global_position) if walk_mode else Vector3(INF, 0.0, 0.0))
	if sites != null:
		SiteGate.update(sites, anchor.to_local(cam.global_position))
	region.call("collide_now", region.call("local_to_scene", walker.global_position if walk_mode else cam.global_position))
	if walk_mode:
		_place_walker(walker.global_position.x, walker.global_position.z)
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	if grass != null:
		grass.call("rebuild_now", grass.call("_eye"))
	if kyrene != null and sky != null:
		var jb: Dictionary = _batch_jobs[_batch_i]
		if str(jb.get("place", "")) == "kf-darling":
			kyrene.call("ensure_sim_ready", "kf-darling", cam.global_position)
			for _warm_i in 4:
				kyrene.call("tick_sim", 0.5, float(sky.day), float(sky.hour), cam.global_position)
	_batch_wait = maxi(_batch_wait, 90)
