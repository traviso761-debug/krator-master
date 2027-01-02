extends "res://esper.gd"
## THE XANADU SPHERE, OPEN (milestone X1, the ground: openworld/xanadu-sphere/handoffs/01-TERRAIN-WORLD.md; the owner's goal of
## 2026-12-03, "a fully playable Xanadu sphere open world").
##
## Esper's scene (the sky, the light rig, the walker and camera, the host, the CLI and --shot-batch) on the sphere's ground:
##   - krator/xa_region_ground.gd: the sphere's bake (godot/data/xanadu-ground/, openworld/xanadu-sphere/tools/
##     bake_xanadu_ground.py) streamed in rings round the eye, Erehwon's station bake blended in round the city;
##   - THE FLOATING ORIGIN: the ground, its water and the towns live in the scene frame (metres east and south of Erehwon's
##     seat, px 841,1507.9) under SceneAnchor, placed at -origin; the walker, the camera and what is built round them live in
##     the local frame, re-seated whenever the eye passes 4 km from the origin. height_at() takes local metres, like every
##     esper.gd caller; region.height_at() takes the scene's;
##   - the town table (godot/data/xanadu-sphere/towns.json, openworld/xanadu-sphere/tools/bake_town_table.py), read here so a
##     start, a shot and the tests can name a town. 02 mounts the towns from it (02-SETTLEMENTS.md step 1); 06 takes the
##     game-mode toggle through the hook its hand-off documents.
## --drawn: the drawn world instead (X1-C: 1:30 with Abora's lens, no place held; godot/data/xanadu-drawn/, openworld/
## xanadu-sphere/tools/bake_drawn_ground.py): the same frame (Erehwon drawn where it is), each place at its drawn point.
## res://xanadu_sphere.tscn stays the coarse map of the whole sphere (the dev map).
##   godot --path godot res://xanadu_open.tscn [-- --drawn --start=<town id or name>|x,z (scene frame)] [--hour=...] [--shot-batch=<json>]
## A shot job's eye, at and walk_pos are in the scene frame (a job may name a town: "town": "<id>").

const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")
const XaRegion := preload("res://krator/xa_region_ground.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const NearGround := preload("res://krator/near_ground.gd")
const LandGreen := preload("res://krator/land_green.gd")
const XaRiftGlow := preload("res://xanadu/xa_rift_glow.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandShape := preload("res://krator/land_shape.gd")
const HorizonSheet := preload("res://krator/khorizon_sheet.gd")
const LandWays := preload("res://krator/land_ways.gd")
const TrailBench := preload("res://krator/trail_bench.gd")
const TrailBridges := preload("res://xanadu/xa_trail_bridges.gd")
const KBuildCacheEnv := preload("res://krator/kbuild_cache.gd")
const XaLook := preload("res://xanadu/xa_look.gd")
const ResGovernor := preload("res://krator/res_governor.gd")
const XA_FLORA_TREE_R := 1500.0
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")
const XaDam := preload("res://xanadu/xa_dam.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaTownLods := preload("res://xanadu/xa_town_lods.gd")
const XaTwins := preload("res://xanadu/xa_twins.gd")
const TestbedGrass := preload("res://krator/biome_testbed_grass.gd")
const KRockStream := preload("res://krator/rocks/krock_stream.gd")
const KRockAsks := preload("res://krator/rocks/krock_asks.gd")
const CdPlace := preload("res://citadel/cd_place.gd")
const WxHost := preload("res://krator/atmos_wx_host.gd")
const WeatherFx := preload("res://krator/weather_fx.gd")
const WeatherControl := preload("res://krator/weather_control.gd")
const XaWeatherClimate := preload("res://xanadu/xa_weather_climate.gd")
const DevNotes := preload("res://krator/dev_notes.gd")
const KInteriorsLight := preload("res://krator/kinteriors_light.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const TOWN_TABLE := "res://data/xanadu-sphere/towns.json"
const WXCELLS := "res://data/atmos/wxcells.json"
const ER_PX := Vector2(841.0, 1507.9)
const LAKE_Y := -520.0                 # Lake Erehwon's level: where the dawn's mist lies in the basin
## the Lake basin's weather axes (kits/crops' scales, as wxcells.json's biomes): warm, humid, the basin's 1.7 atm
const WX_AXES := {"warmth": 0.62, "aridity": 0.28, "pressure": 1.7}

## THE AIR AND THE WEATHER (01-FLORA-AIR-PLAN.md P1, P3): the sphere's look (xanadu/xa_look.gd), the air's layers
## (krator/kair.gd: aerial perspective, the dawn's mist, the volumetric veil), the weather cells (krator/atmos_wx_host.gd,
## in the world's frame through its frame_offset), their rain and lightning (krator/weather_fx.gd).
##   --weather=clear|live|rain|storm|fog|auto (clear: the eye's weather held clear, the cells still shape the clouds; live: the
##     cells' own; rain, storm, fog, auto: the Atmos autoload's named weathers, krator/atmos_wx_host.gd NAMED_COVER), --clouds=volumes|layers|off,
##   --look-region=<id> (xa_look.gd REGIONS), --look=<tier>, --mist=<k>|--no-mist, --mist-lake-floor (A/B: the mist on Lake
##     Erehwon's level within 30 km, as before 2026-12-17, not on the valley round the eye), --no-life, --cover=<0..1> (the sky's cover)
var weather_mode := "clear"
var cloud_quality := ""
var look_region := "lake-erehwon"
var look: Dictionary = {}
var xlook: RefCounted = null
var wx: Node = null
var weather_fx: Node3D = null
var air: Node = null
## THE WEATHER TOGGLE (krator/weather_control.gd; the owner, 2026-12-14): N or the drop-down on the host's canvas steps
## through the weathers the climate under the eye allows (xanadu/xa_weather_climate.gd: the scale model's rain and the air's
## temperature at the ground's height); Shift+N through every one. It draws the full weather (krator/weather_volumes.gd: rain
## and splashes under a roof-and-canopy heightfield, snow, dust and ash, the volumetric veil, the cells' rain shafts, bolts and
## thunder) in place of weather_fx.gd. The start keeps the basin's WX_AXES and the scene's --weather (default clear), so a
## run that never touches the toggle draws what it drew; a --weather= or the first use of the toggle lets the climate follow
## the eye (the Catch's dust, the Nail's snow and thunder, Gihon's rain)
var weather_ctl: Node = null
var wx_climate: RefCounted = null
var _cli_weather_given := false
var flora: Node3D = null
var rocks: Node3D = null               # the rock packs scattered between the stations (krator/rocks/krock_stream.gd); --no-rocks
var opal_sites: Node3D = null           # Opal Valley's station features (xanadu/xa_opal_sites.gd)
var oidong_sites: Node3D = null         # the Oidong escarpment's Great Cataract (xanadu/xa_oidong_sites.gd)
var strongbow: Node3D = null            # Strongbow on the Oidong scarp's spur (xanadu/xa_strongbow_mount.gd)
var lightwall_mount: RefCounted = null  # Lāitwāl full HTML export & local cove (xanadu/xa_lightwall_mount.gd)
var gh_sites: Node3D = null             # God's Hearth's stations, each its own builder (xanadu/xa_godshearth_sites.gd)
var _gate_tick := 0
var perf_skip := {}                     # the perf gate's ablation: parts of _process skipped by name (tests/xanadu_open_perf.gd)
var _sun_w := Vector3.ZERO
const SUN_W_EPS := 0.9999995            # cos of the sun's move (0.06 deg, about 15 s of the day) before sun_w is set again
var gate_stats := {}                    # the last gate: site root's name -> [shown, hidden, changed]
var twins_sites: Node3D = null          # the Twins' and the Catch's stations, each its own builder (xanadu/xa_twins_sites.gd)
var west_rocks: Node3D = null           # the west expansion's own boulder scatter (xanadu/xa_west_rocks.gd)
var near_ground: NearGround = null    # the ground at a walker's feet (krator/near_ground.gd): with --soils; --no-near-ground
var near_lawns := not OS.get_cmdline_user_args().has("--bare-lawns")      # where the near ground has no grass (a town, a camp's floor) the sward has
var land_green: RefCounted = null     # the leaves' green after the grass's round the eye (krator/land_green.gd): with --soils; --no-land-green
var rift_glow: RefCounted = null      # the Rift's plants by night, near and from afar (xanadu/xa_rift_glow.gd): --no-rift-glow
var west_lava: Node3D = null            # the Copper-Fissure Vent's lava (xanadu/xa_west_lava.gd)
var west_sites: Node3D = null           # the Rift's, the rift rim's, the Labyrinth's, the Copper Glacier's and Firebliss's stations (xanadu/xa_west_sites.gd)
var bowl_se_sites: Node3D = null        # the Bowl's, the SE outer wall's and the Stalker Gate's stations (xanadu/xa_bowl_se_sites.gd)
var twins_relief: RefCounted = null     # the Twins' mountain relief on the ground (xanadu/xa_twins.gd)
var twins_tubes_mount: RefCounted = null # the Twins' KCAVERN lava tubes streamer (xanadu/xa_twins_tubes_mount.gd)
var oh_sites: Node3D = null            # Oidong's and the High Rift's stations, their own builder (xanadu/xa_oh_sites.gd)
var fauna_world: Node3D = null         # Milestone X7 / 08 floating-origin fauna streamer (xanadu/xa_fauna_world.gd; --fauna)
var grass: Node3D = null               # the meadow's sward (krator/biome_testbed_grass.gd, parent_frame) under the anchor
var sampler: RefCounted = null
var bushes: Node3D = null              # xanadu/xa_bushes.gd
var mist_base := -1.0                # the look's mist k as set up (xa_look mist_at scales it by the hour)
var _mist_floor := NAN               # the valley mist's floor (scene y), sampled round the eye (KratorAir.floor_round)
var _mist_floor_at := Vector2.INF
var _mist_lake_floor := OS.get_cmdline_user_args().has("--mist-lake-floor")   # A/B: the old floor, Lake Erehwon's level within 30 km

var region: RefCounted = null
var anchor: Node3D = null              # the scene frame's content, at -origin
var towns_table: Array = []            # towns.json's records, each with "sx", "sz": its seat in the scene frame
var _cli_start := ""
var _settle_ms := 0
var drawn := false                     # --drawn: the drawn world's bake
var lake_towns: RefCounted = null      # the lake towns' mount (xsphere/xs_lake_towns_mount.gd)
var pher_mount: RefCounted = null      # Pher's mount on the north shore (xanadu/xa_pher_mount.gd)
var thalaba_mount: RefCounted = null   # Thalaba's mount on the spring bench (xanadu/xa_thalaba_mount.gd)
var viridian_mount: RefCounted = null  # Misṭ-Gārḍan, the tea Order's head house and estate (xanadu/xa_viridian_mount.gd)
var erehwon_mount: RefCounted = null   # Erehwon City's hybrid capital mount (xanadu/xa_erehwon_city_mount.gd)
var longsong_mount: RefCounted = null  # Longsong, the monastery and its people (xanadu/xa_longsong_mount.gd)
var citadel_mount: RefCounted = null   # the citadel's own scene in its midst (citadel/cd_mount.gd; --citadel)
var caves_of_ice_mount: RefCounted = null # Self-contained relocatable Caves of Ice mount (xanadu/xa_caves_of_ice_mount.gd)
var south_sites_mount: RefCounted = null  # Lake Erehwon islands & south-shore rim sites (xanadu/xa_south_sites_mount.gd)
var qiblai_mount: RefCounted = null       # Qiblai mandala city on Lake Qiblai outlet south bank (xanadu/xa_qiblai_mount.gd)
var gihon_mount: RefCounted = null        # Gihon fortress city & Sultan's Mint on Lake Qiblai south shore (xanadu/xa_gihon_mount.gd)
var kirstabal_mount: RefCounted = null    # Kirstabal fortified lakeside town & tea/latex port (xanadu/xa_kirstabal_mount.gd)
var landing_mount: RefCounted = null      # The Landing relocated to the real drawn Lake Qiblai outlet (xanadu/xa_landing_mount.gd)
var lower_villages_mount: RefCounted = null # 7 remaining T.lowerLake villages + Jāl on Lake Qiblai (xanadu/xa_lower_villages_mount.gd)
var upper_villages_mount: RefCounted = null # 3 Great Isle shore villages + 6 Pher ring farming villages (xanadu/xa_upper_villages_mount.gd)
var placed_sites_mount: RefCounted = null # Greater Xanadu's already-built places: Esper with its sim, Mantis, Solta, Ranger HQ, wayhouses, camps, roads (xanadu/xa_placed_sites_mount.gd)
var bandit_camps_mount: RefCounted = null # Greater Xanadu's Fellgang fell-fires, Black Ninth, Dust-Devils & Goldclaws camps with furnished interiors (xanadu/xa_bandit_camps_mount.gd)
var tuatara_mount: RefCounted = null      # East Coil Lizardman volcanic-savanna & copper town (`szv27b2reu`, xanadu/xa_lizard_town_mount.gd)
var komodo_mount: RefCounted = null       # East Coil Lizardman cassiterite-tin & Eastern Terminal Sea town (`spnqhezhiw`, xanadu/xa_lizard_town_mount.gd)
var town_lods: RefCounted = null          # Horizon-ring pre-baked settlement LOD shells (xanadu/xa_town_lods.gd)
var highways: KratorMacroHighways = null  # 3-tier modern highway & surface Ex-Ancient network (krator/macro_highways.gd)
var _hold_all_towns := false              # --mount-all-towns / "mount_all_towns": true keeps all 32 basin settlements mounted
var _all_towns_mounted := false
var _mount_all_queue: Array = []          # Incremental 2-per-frame mount queue preventing WDDM 2s TDR timeout

const LOAD_STEPS := [
	["sky", "The sky over Lake Erehwon, and the giant in it", 0.8],
	["world_ground", "Reading the drawn continent and its ranges", 2.2],
	["world_landforms", "Shaping Mount Abora, the Theodiga gorge and the high valleys", 2.8],
	["world_rivers", "Carving the rivers, rapids and outlets", 3.2],
	["world_mounts", "Placing the cities, lake towns, forts and highways", 4.5],
	["world_stations", "Framing the mountain stations and boulder fields", 2.0],
	["world_settle", "Raising the ground, water and quays round the start", 4.5],
	["life", "Waking the air, weather cells, forests and meadow", 2.2],
	["host", "Opening the maps, chronicles and first view", 1.2],
	["warm", "Warming the shaders", 1.2],
]
var loading := false
signal loaded()
var _load_shot := ""
var _quit_after_load := false
var _world_t0 := 0
var _pois_cache: Array = []


## the world step's laps (name, ms), printed as [xanadu_open world] (the load's breakdown)
var _wl_t := 0
var _wlaps: Array = []


func _wlap(nm: String) -> void:
	var now := Time.get_ticks_msec()
	_wlaps.append([nm, now - _wl_t])
	_wl_t = now
	if OS.get_cmdline_user_args().has("--kit-prof"):   # the world's steps on the engine's clock, beside each kit's "at"/"end"
		print("[wlap] %s ends at %d ms" % [nm, now])


func _settlement_polity_id() -> String:
	return "xanadu_sultanate"


func _setup_polity_governance() -> void:
	super._setup_polity_governance()
	if polities != null:
		KSimWorldPolities.register_xanadu_organizations(polities)
		var pid := _settlement_polity_id()
		governance = polities.governances.get(pid) as KSimGovernance
		if polity_hud != null:
			polity_hud.governance = governance
			polity_hud.focus_organization(pid)


func _site_px() -> Vector2:
	return ER_PX


func _site_pressure() -> float:
	return 1.70                        # Lake Erehwon's basin at -520 m


func _site_data_dir() -> String:
	return XaRegion.STATION_DIR


func site_title() -> String:
	return "Greater Xanadu"


## the host panel's title (esper/es_host.gd: Esper's own otherwise)
func host_title() -> String:
	return "Greater Xanadu"


func site_subtitle() -> String:
	return "Erehwon's lake, the Vale and the Sultanate's provinces, streamed round the eye"


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		_light_ms = 4.0      # a town's doors and lamps round the eye made a few milliseconds a frame (0.6 s in one frame at Erehwon)
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	tree_exiting.connect(_drain_workers_on_exit)
	var exit_drain := Node.new()
	exit_drain.name = "ExitWorkerDrain"
	exit_drain.tree_exiting.connect(_drain_workers_on_exit)
	add_child(exit_drain)
	var t_args := Time.get_ticks_msec()
	_parse_cli_args()
	var args_ms := Time.get_ticks_msec() - t_args
	if _wants_load_screen():
		_load_staged(args_ms)
		return
	var steps: Array = [["args", args_ms]]
	var t := Time.get_ticks_msec()
	var t_all := t_args
	for st: Array in [["sky", _setup_sky], ["world (ground, water)", _setup_world],
			["walker and camera", _setup_walker_and_camera], ["life (air, weather)", _setup_life], ["host", _setup_hud], ["weather toggle", _setup_weather_toggle], ["polities", _setup_polity_governance],
			["first view", _apply_initial_view]]:
		(st[1] as Callable).call()
		var now := Time.get_ticks_msec()
		steps.append([st[0], now - t])
		t = now
	metrics["load_steps"] = steps
	metrics["load_ms"] = Time.get_ticks_msec() - t_all
	var line := ""
	for s_v: Variant in steps:
		line += "%s %d ms; " % [(s_v as Array)[0], int((s_v as Array)[1])]
	print("[xanadu_open load] %d ms: %s" % [int(metrics["load_ms"]), line])


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty():
		return false
	var sys := OS.get_cmdline_args()
	if sys.has("--script") or sys.has("-s"):
		return false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot") or a == "--no-load-screen":
			return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _erehwon_build_busy() -> bool:
	if erehwon_mount == null:
		return false
	if int(erehwon_mount.get("_task")) >= 0:
		return true
	if not (erehwon_mount.get("_stage") as Dictionary).is_empty():
		return true
	return erehwon_mount.get("node") != null and not bool(erehwon_mount.get("detail_ready"))


func _citadel_wants_or_runs_worker(pos: Vector3) -> bool:
	if citadel_mount == null:
		return false
	if int(citadel_mount.get("_task")) >= 0:
		return true
	if citadel_mount.get("node") != null or not bool(citadel_mount.get("auto")) or bool(citadel_mount.get("_failed")):
		return false
	return float(citadel_mount.call("distance_to", pos)) < float(citadel_mount.call("near_r")) * 1.6


func _pump_spawn_mounts() -> void:
	if not drawn or _hold_all_towns:
		return
	var st := _start_point()
	var gy := float(region.call("height_at", st.x, st.y)) if (region != null and bool(metrics.get("ground_loaded", false))) else LAKE_Y
	var pos: Vector3 = cam.global_position if (cam != null and cam.is_inside_tree()) else (
		anchor.global_transform * Vector3(st.x, gy + 2.0, st.y) if (anchor != null and anchor.is_inside_tree()) else Vector3(st.x, gy + 2.0, st.y)
	)
	if erehwon_mount != null:
		erehwon_mount.set("defer_detail", false)
		erehwon_mount.set("direct_attach_on_load", loading)
		if bool(erehwon_mount.get("auto")) or bool(erehwon_mount.call("is_busy")):
			erehwon_mount.call("update", pos)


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
	var step_times: Array = [["args", args_ms]]
	for i in LOAD_STEPS.size():
		var sid := str((LOAD_STEPS[i] as Array)[0])
		if sid == "warm" and not _warmup_wanted():
			ls.begin(i)
			ls.done(i, 0)
			continue
		ls.begin(i)
		_pump_spawn_mounts()
		await get_tree().process_frame
		var t0 := Time.get_ticks_msec()
		if sid == "world_settle":
			await _setup_world_settle_async(ls, i)
			if _load_shot != "":
				await get_tree().process_frame
				get_viewport().get_texture().get_image().save_png(_load_shot)
				print("[load] pictured: ", _load_shot)
		elif sid == "warm":
			var w: Node = KWarmup.warm(self, self, {
				"screen": ls, "step": i,
				"dedup_base_materials": true, "fast_proxy": true,
				"per_frame": 48, "hold_frames": 2, "node_budget": 24000, "settle_max": 8,
			})
			await w.finished
		else:
			_load_step(sid)
		_pump_spawn_mounts()
		var dt_ms := Time.get_ticks_msec() - t0
		step_times.append([sid, dt_ms])
		ls.done(i, dt_ms)
	metrics["load_steps"] = step_times
	metrics["load_ms"] = Time.get_ticks_msec() - t_all
	var line := ""
	for s_v: Variant in step_times:
		line += "%s %d ms; " % [(s_v as Array)[0], int((s_v as Array)[1])]
	print("[xanadu_open load] %d ms: %s" % [int(metrics["load_ms"]), line])
	await get_tree().process_frame
	ls.finish()
	loading = false
	if erehwon_mount != null:
		erehwon_mount.set("direct_attach_on_load", false)
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	if _load_shot != "" or _quit_after_load:
		for q in 24:
			await get_tree().process_frame
		if _load_shot != "":
			var first_png := _load_shot + ".first.png"
			get_viewport().get_texture().get_image().save_png(first_png)
			print("[load] first look pictured: %s (total %d ms)" % [first_png, Time.get_ticks_msec() - t_all])
		await _drain_workers_async(45000)
		_drain_workers_on_exit()
		get_tree().quit(0)


func _load_step(id: String) -> void:
	match id:
		"sky":
			_setup_sky()
		"world_ground":
			_setup_world_ground()
		"world_landforms":
			_setup_world_landforms()
		"world_rivers":
			_setup_world_rivers()
		"world_mounts":
			_setup_world_mounts()
		"world_stations":
			_setup_world_stations()
		"world_settle":
			_setup_world_settle()
		"life":
			_setup_walker_and_camera()
			_setup_life()
		"host":
			_setup_hud()
			_setup_weather_toggle()
			_setup_polity_governance()
			_apply_initial_view()


## the warm-up runs for a player's start only: a shot would picture its cover, and a script run (a test, a perf harness)
## times or reads the scene's own first frames
func _warmup_wanted() -> bool:
	var sys := OS.get_cmdline_args()
	if sys.has("--script") or sys.has("-s"):
		return false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot") or a == "--no-warmup":
			return false
	return true


func _parse_cli_args() -> void:
	super._parse_cli_args()
	# opened from the gallery (KratorGalleryNav.open_entry): its entry's "args" too, as the command line's (sphere 01's row: --drawn)
	var args: Array = Array(OS.get_cmdline_user_args())
	var pend_args: Variant = KratorGalleryNav.pending_entry.get("args", [])
	if pend_args is Array:
		args.append_array(pend_args)
	for a: String in args:
		if a.begins_with("--start="):
			_cli_start = a.get_slice("=", 1)
		elif a == "--drawn":
			drawn = true
		elif a.begins_with("--weather="):
			weather_mode = a.get_slice("=", 1)
			_cli_weather_given = true
		elif a.begins_with("--clouds="):
			cloud_quality = a.get_slice("=", 1)
		elif a.begins_with("--look-region="):
			look_region = a.get_slice("=", 1)
		elif a.begins_with("--load-shot="):
			_load_shot = a.substr(12)
		elif a == "--quit-after-load":
			_quit_after_load = true
	game = KGame.for_scene()
	if not game.is_empty():
		drawn = true
		if game.get("hour") != null:
			_cli_hour = float(game["hour"])
		if game.get("day") != null:
			_cli_day = float(game["day"])


## the sky (esper.gd's) dressed in the sphere's look
func _setup_sky() -> void:
	super._setup_sky()
	look = KratorLook.from_args(OS.get_cmdline_user_args())
	xlook = XaLook.new()
	look = xlook.call("setup", sky, look, get_viewport(), look_region, LAKE_Y, cloud_quality)
	metrics["look"] = {"tier": str(look.get("tier", "")), "region": look_region, "clouds": str(sky.cloud_quality)}
	# the resolution governor (krator/res_governor.gd, 2026-12-22): opt-in, --res-governor [--res-target=<fps>]
	if ResGovernor.wanted():
		add_child(ResGovernor.make(get_viewport()))


## the weather cells round the eye, their rain and lightning, and the air's layers. --no-life leaves them out
func _setup_life() -> void:
	if not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-life"):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(WXCELLS))
	if doc is Dictionary:
		var D: Dictionary = doc
		wx = WxHost.new()
		wx.name = "WeatherCells"
		add_child(wx)
		wx.set("mode", weather_mode)
		wx.set("frame_offset", region.get("origin"))
		var p := _site_px()
		wx.call("setup", D["preset"], {"seed": int(p.x) * 10000 + int(p.y), "climate": {"cold": false}, "axes": WX_AXES}, D.get("wind_base", [0.8, 0.35]), sky)
		var o: Vector2 = region.get("origin")
		wx.call("redraw_now", o.x, o.y)
		metrics["wx_cells"] = true
		# ONE WIND (P3): the Atmos autoload's base wind (the grass, the crowns, the bark, the lakes) is the cells' (the clouds' drift)
		var A := get_node_or_null("/root/Atmos")
		var wb: Array = D.get("wind_base", [0.8, 0.35])
		if A != null:
			(A.get("wind") as Dictionary)["base"] = [float(wb[0]), float(wb[1])]
			metrics["wind_base"] = wb
	weather_fx = WeatherFx.new()
	weather_fx.name = "WeatherFx"
	weather_fx.set("cam", cam)
	add_child(weather_fx)
	air = KratorAir.make(look)
	add_child(air)
	# THE PLANTS (xanadu/xa_flora.gd): under the anchor, in the scene's frame, so a rebase moves none of them. --no-flora
	if drawn and not OS.get_cmdline_user_args().has("--no-flora"):
		var t0 := Time.get_ticks_msec()
		flora = (load("res://xanadu/xa_flora.gd") as GDScript).new()
		flora.name = "XanaduFlora"
		flora.set("lie", biome_lie())
		flora.set("boulders", OS.get_cmdline_user_args().has("--no-rocks") or not KRockStream.crags_on(region, biome_lie()))
		flora.set("plant_lod_bias", XaLook.plant_lod_bias(look_region, float(look.get("lod_px", 1.0))))
		land_green = LandGreen.make(biome_lie())
		anchor.add_child(flora)
		metrics["flora_loaded"] = bool(flora.call("setup", self, region, cam))
		# the Rift's own plants, as its stations' builder made them, lent to the open country's placer (the stations are placed
		# in _setup_world, before this layer exists, so the loan is made here)
		if west_sites != null:
			metrics["west_sites"]["rift_flora"] = flora.call("lend_rift", west_sites.call("rift_library"))
		metrics["flora_ms"] = Time.get_ticks_msec() - t0
		var overland_trails: Dictionary = {}
		var fk_ck := ""
		var fk_hit := false
		if KBuildCacheEnv.enabled():
			fk_ck = KBuildCacheEnv.key(["xa_flora_keeps_v2", drawn, region.get("off"), region.get("land_ways") != null, KBuildCacheEnv.dir_stat("res://data/xanadu-sphere"), KBuildCacheEnv.file_hash("res://data/erehwon-city/town-laid.json"), KBuildCacheEnv.args()], ["res://krator/kbuild_cache.gd"])
			var fk_r := KBuildCacheEnv.load_entry("xa_flora_keeps", fk_ck)
			if fk_r != null and fk_r.has_meta("d") and fk_r.get_meta("d") is Dictionary:
				var fkd: Dictionary = fk_r.get_meta("d")
				if fkd.get("trail_bins") is Dictionary and fkd.get("towns_r") is Array and fkd.get("overland_trails") is Dictionary:
					flora.set("trail_bins", (fkd["trail_bins"] as Dictionary).duplicate())
					flora.set("towns_r", (fkd["towns_r"] as Array).duplicate(true))
					overland_trails = (fkd["overland_trails"] as Dictionary).duplicate()
					fk_hit = true
		if not fk_hit:
			overland_trails = (flora.get("trail_bins" if region.get("land_ways") == null else "way_bins") as Dictionary).duplicate()
			# the lake towns' lots and ways kept clear of the wild forest trees (into flora.trail_bins)
			if lake_towns != null:
				lake_towns.call("keep_plants", flora)
			if pher_mount != null:
				pher_mount.call("keep_plants", flora)
			if thalaba_mount != null:
				thalaba_mount.call("keep_plants", flora)
			if viridian_mount != null:
				viridian_mount.call("keep_plants", flora)
			if erehwon_mount != null:
				erehwon_mount.call("keep_plants", flora)
			if longsong_mount != null:
				longsong_mount.call("keep_plants", flora)
			if citadel_mount != null:
				citadel_mount.call("keep_plants", flora)
			if caves_of_ice_mount != null:
				caves_of_ice_mount.call("keep_plants", flora)
			if south_sites_mount != null:
				south_sites_mount.call("keep_plants", flora)
			if twins_tubes_mount != null:
				twins_tubes_mount.call("keep_plants", flora)
			if lightwall_mount != null:
				lightwall_mount.call("keep_plants", flora)
			if qiblai_mount != null:
				qiblai_mount.call("keep_plants", flora)
			if gihon_mount != null:
				gihon_mount.call("keep_plants", flora)
			if kirstabal_mount != null:
				kirstabal_mount.call("keep_plants", flora)
			if landing_mount != null:
				landing_mount.call("keep_plants", flora)
			if lower_villages_mount != null:
				lower_villages_mount.call("keep_plants", flora)
			if upper_villages_mount != null:
				upper_villages_mount.call("keep_plants", flora)
			if tuatara_mount != null:
				tuatara_mount.call("keep_plants", flora)
			if komodo_mount != null:
				komodo_mount.call("keep_plants", flora)
			if placed_sites_mount != null:
				placed_sites_mount.call("keep_plants", flora)
				overland_trails.merge(placed_sites_mount.call("road_bins"))
			if bandit_camps_mount != null:
				bandit_camps_mount.call("keep_plants", flora)
			if highways != null:
				var fb: Dictionary = flora.get("trail_bins") as Dictionary
				fb.merge(highways.road_bins(4.0, 1))
			var th_m := _theodiga_town_mount()
			if th_m != null:
				th_m.call("keep_plants", flora)
			if strongbow != null:
				strongbow.call("keep_plants", flora)
			if fk_ck != "":
				var fk_s := Resource.new()
				fk_s.set_meta("d", {"trail_bins": flora.get("trail_bins"), "towns_r": flora.get("towns_r"), "overland_trails": overland_trails})
				KBuildCacheEnv.save_entry("xa_flora_keeps", fk_ck, fk_s)
		# THE SWARD (xanadu/xa_sampler.gd: Oidong's meadow on the drawn ground, growing inside town green areas while keeping
		# paved streets, plazas, building footprints & overland trails bare), in the scene's frame under the anchor. --no-grass
		if not OS.get_cmdline_user_args().has("--no-grass"):
			var t1 := Time.get_ticks_msec()
			sampler = XaSampler.new(region, flora, overland_trails)
			_register_town_grass_paving(sampler)
			sampler.set("lie", biome_lie())
			# --exact-sward: the sward reads the height field itself, not the sampler's lattice (a comparison, a bisection)
			if OS.get_cmdline_user_args().has("--exact-sward"):
				sampler.set("exact_heights", true)
			grass = TestbedGrass.new()
			grass.name = "MeadowSward"
			grass.set("parent_frame", true)
			anchor.add_child(grass)
			# the mountains' shade on the blades too (--no-grass-shade: they stand in full sun in it, as they did to 2026-12-26)
			if not OS.get_cmdline_user_args().has("--no-grass-shade"):
				grass.call("shade_by_ranges")
			# not bind(): its first build is on the main thread; the sward's own _process builds it on its worker
			grass.set("sampler", sampler)
			grass.set("cam", cam)
			metrics["grass_ms"] = Time.get_ticks_msec() - t1
			# THE BUSHES (xanadu/xa_bushes.gd): the shader's painted bushes as meshes, the same cells: of real leaves inside 210 m, and as
			# plain lumps on to 1.1 km (650 m with the plainest look). --no-bushes, --no-far-scrub, --old-scrub
			if not OS.get_cmdline_user_args().has("--no-bushes"):
				bushes = XaBushes.new()
				bushes.name = "NearBushes"
				if str(look.get("tier", "")) == "low":
					bushes.set("far_to", XaBushes.FAR_LOW)
				bushes.set("sampler", sampler)
				bushes.set("cam", cam)
				anchor.add_child(bushes)
	# THE ANIMALS (xanadu/xa_fauna_world.gd; Milestone X7 / 08): floating-origin 64 m sphere-cell ring pool under SceneAnchor.
	# Enabled via `--fauna` (ready for 08 to flip default-on once ecology tuning is signed off; `--no-fauna` forces off).
	if OS.get_cmdline_user_args().has("--fauna") and not OS.get_cmdline_user_args().has("--no-fauna"):
		var tf := Time.get_ticks_msec()
		fauna_world = (load("res://xanadu/xa_fauna_world.gd") as GDScript).new()
		fauna_world.name = "XanaduFaunaWorld"
		anchor.add_child(fauna_world)
		metrics["fauna_loaded"] = bool(fauna_world.call("setup_open_world", self, region, cam))
		metrics["fauna_ms"] = Time.get_ticks_msec() - tf


func _setup_world() -> void:
	_setup_world_ground()
	if not bool(metrics.get("ground_loaded", false)):
		return
	_setup_world_landforms()
	_setup_world_rivers()
	_setup_world_mounts()
	_setup_world_stations()
	_setup_world_settle()


func _setup_world_ground() -> void:
	_pois_cache.clear()
	world_root = Node3D.new()
	world_root.name = "XanaduWorld"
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
	region = XaRegion.new()
	region.set("anchor", anchor)
	ground = region
	if drawn:
		region.call("use_drawn")
	metrics["drawn"] = drawn
	_world_t0 = Time.get_ticks_msec()
	_wl_t = _world_t0
	_wlaps = []
	metrics["ground_loaded"] = region.call("load_data")
	_wlap("load_data")
	if not metrics["ground_loaded"]:
		push_error("xanadu_open: no ground (python openworld/xanadu-sphere/tools/%s.py)" % ("bake_drawn_ground" if drawn else "bake_xanadu_ground"))
		return
	# THE TRAILS AS WORN GROUND (krator/land_ways.gd): where they run, for the land's shape, the chunks, the ground underfoot and what is
	# strewn on it. Before the shape, which lies round them. --old-trails: brown strips laid over the land (_build_trails)
	if drawn and LandWays.wanted():
		region.set("land_ways", LandWays.make(region))
	# THE LAND'S MIDDLE SHAPES (krator/land_shape.gd): swells, knolls and gullies, what the bake's posts 16 m apart cannot hold. Before
	# anything asks the ground a height. With the biomes' soils (--drawn --soils). --no-land-shape: the bake's own ground
	if drawn and LandShape.wanted():
		region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
		metrics["land_shape"] = region.get("land_shape") != null
		_wlap("land shape")
	region.call("build", terrain_root, water_root)
	_wlap("region.build")
	# the ranges' shadow past the sun's shadow map (krator/khorizon_march.gd, lib/klight klight_horizon; --no-horizon)
	var hz: Node = preload("res://krator/khorizon_march.gd").new()
	hz.name = "HorizonMarch"
	add_child(hz)
	hz.call("setup", region)
	HorizonSheet.hang(hz, sky, anchor)      # and for what the engine lights, people and beasts and water. --no-shade-sheet
	_wlap("horizon")
	ground_look(region.get("mat_ground"), region.get("meta"))
	_wlap("ground_look")
	# THE BIOMES' SOILS (krator/biome_soils.gd; openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md): each biome's own ground and the
	# borders between them, from the terrain rules. A trial, off by default: --drawn --soils. Before the first chunk, so the near and
	# far builds of the ground's shader are copied from it
	if drawn and BiomeSoils.wanted():
		metrics["biome_soils"] = BiomeSoils.switch_on(region.get("mat_ground"), region.get("off"))
		_wlap("biome soils")
	if _cli_ground_debug > 0:
		(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("debug_mode", _cli_ground_debug)


func _setup_world_landforms() -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	# THE TWINS' MOUNTAIN RELIEF (xanadu/xa_twins.gd: the Catch-Bowl region's catch_bowl_relief.gd, built as its host builds it and
	# carried through the world map): the first of the ground's carves, so everything after cuts what the range makes. --no-twins-relief
	if not OS.get_cmdline_user_args().has("--no-twins-relief"):
		var t_tw := Time.get_ticks_msec()
		twins_relief = XaTwins.new()
		var wk := float(((region.get("idx") as Dictionary).get("world", {}) as Dictionary).get("k", 20.0))
		if bool(twins_relief.call("build", region.get("off"), drawn, wk)):
			region.call("set_twins", twins_relief)
			_bind_twins_shader(region.get("mat_ground"))
		else:
			push_warning("xanadu_open: no Twins relief: %s" % str(twins_relief.get("stats")))
			twins_relief = null
		metrics["twins_relief"] = {"ms": Time.get_ticks_msec() - t_tw, "on": twins_relief != null}
		_wlap("twins_relief")
	if drawn:
		# the drawn world's slopes are about 3x the real ones: the corridor's look pass (tests/xanadu_strip_shots.gd CORR_*), so
		# grassed hills do not cross the scree and rock thresholds and draw pale; a real cliff still draws as rock
		var mg: ShaderMaterial = region.get("mat_ground")
		mg.set_shader_parameter("slope_soft", 3.0)
		mg.set_shader_parameter("slope_soft_far", 2.0)        # 6 on the far levels, as the strip's far skirt (FAR_SLOPE_SOFT)
		mg.set_shader_parameter("slope_shift", 0.15)
		mg.set_shader_parameter("meadow_var", 1.0)          # the meadow's green in patches from afar (es_ground.gdshader)
		mg.set_shader_parameter("far_rock_a", Vector3(0.075, 0.072, 0.058))
		mg.set_shader_parameter("far_rock_b", Vector3(0.13, 0.125, 0.095))
		# Abora's flanks: grass, scrub and scattered trees (01-FLORA-AIR-PLAN.md P2), not the valley walls' woods. Its rim stands
		# some 1,070 m under the tree line: it has none of its own
		var ab: Dictionary = (region.get("idx") as Dictionary).get("abora", {})
		if not ab.is_empty():
			var ac: Vector2 = region.call("sphere_to_scene", float((ab["centre"] as Array)[0]), float((ab["centre"] as Array)[1]))
			mg.set_shader_parameter("forest_thin", Vector3(ac.x, ac.y, 2400.0))
			# ITS TRAIL (krator/xa_region_ground.gd abora_trail): from the shore on Erehwon's side (the scene's zero) to the rim's
			# highest point, routed on the uncut ground, so before the gullies; a trail of the drawn world's from here on (its
			# tread, its bench, the plants and the sward kept off it). --no-abora-trail
			if not OS.get_cmdline_user_args().has("--no-abora-trail"):
				var tr: Array = region.call("abora_trail", ac, Vector2.ZERO, LAKE_Y)
				if not tr.is_empty():
					var tp: PackedVector2Array = tr[0]
					region.call("set_trail", tp)
					var spts: Array = []
					var thc: PackedFloat32Array = region.get("trail_hc")
					for k_t in tp.size():
						var q := tp[k_t]
						var sp: Vector2 = region.call("scene_to_sphere", q.x, q.y)
						# its graded profile (set_trail's trail_hc: the bench it is cut to), not the uncut ground under it
						spts.append([sp.x, sp.y, float(thc[k_t]) if k_t < thc.size() else float(region.call("level_h", q.x, q.y, 0))])
					((region.get("idx") as Dictionary).get_or_add("trails", []) as Array).append({"id": "xd.trail.abora", "from": "Abora's shore", "to": "Abora's rim", "w": 2.8, "pts": spts})
					if region.get("land_ways") != null:
						(region.get("land_ways") as RefCounted).call("add_late", region)
					metrics["abora_trail"] = {"points": tp.size(), "summit": [snappedf((tr[1] as Vector2).x, 1.0), snappedf((tr[1] as Vector2).y, 1.0)]}
			# and its gullies cut into the ground (krator/xa_region_ground.gd gully_cut): to the foot of its cone, not the plain
			if not OS.get_cmdline_user_args().has("--no-gullies"):
				region.call("set_carve", ac, ABORA_CARVE_R)
				mg.set_shader_parameter("gully_r", ABORA_CARVE_R)
		# THE THEODIGA LAKES (krator/xa_region_ground.gd): Lake Theodiga 10 m under Lake Erehwon, the basin between raised, the
		# 4th lake up the Ḍhom Ḍrāi; before the dam (its reservoir is Lake Theodiga) and before the rivers' beds
		# (laid in the adopted 1:30 world's frame: --no-theo-lakes leaves them out, as on another scale's bake)
		if not OS.get_cmdline_user_args().has("--no-theo-lakes"):
			var t_lk := Time.get_ticks_msec()
			var li: Dictionary = region.call("set_theodiga_lakes", OS.get_cmdline_user_args().has("--no-dam"))
			metrics["theodiga_lakes"] = {"ms": Time.get_ticks_msec() - t_lk, "info": str(li)}
			_wlap("theodiga lakes")
		# THEODIGA'S BROKEN DAM in the Ālph's gorge (xanadu/xa_dam.gd: scale-model edit 52, the page at 0.7, the ground cut to
		# take it, its reservoir Lake Theodiga, the sill at its level). --no-dam
		if not OS.get_cmdline_user_args().has("--no-dam"):
			var t_dam := Time.get_ticks_msec()
			var dn: Node3D = XaDam.place(region, anchor, defer_stations())
			metrics["dam"] = {"placed": dn != null, "ms": Time.get_ticks_msec() - t_dam}
			_wlap("dam")
		# OPAL VALLEY'S STATION FEATURES (xanadu/xa_opal_sites.gd: the glacier's tongue and cave, the tarns, the sinter dams, the
		# adits, the canyon pools, the cataract), sited on the drawn ground and its basins dug before the first chunks. --no-opal
		if not OS.get_cmdline_user_args().has("--no-opal"):
			var t_op := Time.get_ticks_msec()
			opal_sites = (load("res://xanadu/xa_opal_sites.gd") as GDScript).new()
			opal_sites.name = "OpalValleySites"
			opal_sites.set("defer", defer_stations())
			anchor.add_child(opal_sites)
			opal_sites.call("place", region)
			metrics["opal_sites"] = {"placed": opal_sites.get("placed"), "notes": opal_sites.get("notes"), "ms": Time.get_ticks_msec() - t_op}
			_wlap("opal sites")
		# GOD'S HEARTH'S STATIONS (xanadu/xa_godshearth_sites.gd: each station's own builder, gh_station_look.gd, run in place on
		# the drawn ground; its pools dug as basins before the rivers and registered as the caldera's vents). --no-gh
		if not OS.get_cmdline_user_args().has("--no-gh"):
			var t_gh := Time.get_ticks_msec()
			gh_sites = (load("res://xanadu/xa_godshearth_sites.gd") as GDScript).new()
			gh_sites.name = "GodsHearthSites"
			gh_sites.set("defer", defer_stations())
			anchor.add_child(gh_sites)
			gh_sites.call("place", region, sky)
			metrics["gh_sites"] = {"placed": gh_sites.get("placed"), "outside": gh_sites.get("outside"), "notes": gh_sites.get("notes"),
				"ms": Time.get_ticks_msec() - t_gh}
			_wlap("godshearth sites")
		# THE OIDONG ESCARPMENT (xanadu/xa_oidong_sites.gd): the Great Cataract where Keb Riwā leaves the table, its cauldron cut
		# before the rivers' beds and its water oidong/ov_cataract.gd's. --no-oidong
		if not OS.get_cmdline_user_args().has("--no-oidong"):
			var t_oi := Time.get_ticks_msec()
			oidong_sites = (load("res://xanadu/xa_oidong_sites.gd") as GDScript).new()
			oidong_sites.name = "OidongSites"
			oidong_sites.set("defer", defer_stations())
			anchor.add_child(oidong_sites)
			# STRONGBOW (xanadu/xa_strongbow_mount.gd): the cliff arcology in its bay on the spur's end face, the full design's export
			# seated on the drawn ground (strongbow/sb_seat.gd) when the camera comes within the town table's mount_r. Sited once the scarp's ground
			# is in and before its face is laid, which keeps out of the bay. --no-strongbow
			if not OS.get_cmdline_user_args().has("--no-strongbow"):
				oidong_sites.set("before_face", _mount_strongbow)
			oidong_sites.call("place", region)
			metrics["oidong_sites"] = {"placed": oidong_sites.get("placed"), "notes": oidong_sites.get("notes"), "ms": Time.get_ticks_msec() - t_oi}
			_wlap("oidong sites")
		# THE TWINS' AND THE CATCH'S STATIONS (xanadu/xa_twins_sites.gd: each station's own builder, tw_station_look.gd and
		# ct_station_look.gd, run in place on its site): the pages' own ground under the stations that build by its heights is laid
		# here, before the rivers; the builders run on the finished ground, after the trails. --no-twins-sites
		if not OS.get_cmdline_user_args().has("--no-twins-sites"):
			twins_sites = (load("res://xanadu/xa_twins_sites.gd") as GDScript).new()
			twins_sites.name = "TwinsCatchSites"
			anchor.add_child(twins_sites)
			twins_sites.call("lay_grounds", region)
			if twins_relief != null and mg != null:
				_bind_twins_ice_shader(mg)
			_wlap("twins lay_grounds")
		# THE SE EXPANSION'S STATIONS (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md; xanadu/xa_bowl_se_sites.gd: the Bowl's, the SE
		# outer wall's and the Stalker Gate's stations, catch_twins_bowl/bc_region_look.gd run in place at the expansion's pins,
		# the drawn index's se_expansion): framed here, before the rivers; built after the Twins'. --no-bowl-se-sites
		if not OS.get_cmdline_user_args().has("--no-bowl-se-sites") and (region.get("idx") as Dictionary).has("se_expansion"):
			bowl_se_sites = (load("res://xanadu/xa_bowl_se_sites.gd") as GDScript).new()
			bowl_se_sites.name = "BowlSESites"
			anchor.add_child(bowl_se_sites)
			bowl_se_sites.call("lay_grounds", region)
			_wlap("bowl-se lay_grounds")
		# THE WEST EXPANSION'S STATIONS (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md; xanadu/xa_west_sites.gd: the Rift's, the
		# rift rim's, the Labyrinth's, the Copper Glacier's and Firebliss's stations, each biome's own builder run in place at
		# the expansion's pins, the drawn index's west_expansion): framed here, before the rivers. --no-west-sites
		if not OS.get_cmdline_user_args().has("--no-west-sites") and (region.get("idx") as Dictionary).has("west_expansion"):
			west_sites = (load("res://xanadu/xa_west_sites.gd") as GDScript).new()
			west_sites.name = "WestSites"
			anchor.add_child(west_sites)
			west_sites.call("lay_grounds", region)
			_wlap("west lay_grounds")
		# THE WEST'S SURFACE (xanadu/xa_west.gd: the bake's rock, ice and lava masks) on the ground's material. --no-west-surface
		if (region.get("idx") as Dictionary).has("west_expansion") and not OS.get_cmdline_user_args().has("--no-west-surface"):
			var XaWestS: GDScript = load("res://xanadu/xa_west.gd")
			if XaWestS.load_mask(region.get("idx")):
				metrics["west_surface"] = XaWestS.bind(region.get("mat_ground"), region.get("off"))
		metrics["tree_line_m"] = snappedf(tree_line_m(region.get("meta")), 1.0)
		if OS.get_cmdline_user_args().has("--no-far-forest"):
			mg.set_shader_parameter("forest_far", 0.0)
	# Lāitwāl's Sinter Lake cove (`xd.laitwal.cove`): registered as a native organic lake BEFORE `carve_rivers()`
	# so `stream_runs()` breaks `xd.river.18` cleanly at the curved shoreline and `_update_water()` draws it.
	if drawn and not OS.get_cmdline_user_args().has("--no-lightwall"):
		metrics["lightwall_cove"] = (load("res://xanadu/xa_lightwall_mount.gd") as GDScript).register_cove(region)
	if drawn and not OS.get_cmdline_user_args().has("--no-komodo") and not OS.get_cmdline_user_args().has("--no-lizard-towns"):
		metrics["komodo_cove"] = (load("res://xanadu/xa_lizard_town_mount.gd") as GDScript).register_komodo_cove(region)


func _setup_world_rivers() -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	# THE RIVERS' BEDS (krator/xa_region_ground.gd carve_rivers): after the dam, the sites and the pools are in, before the first look
	if drawn:
		var t_rv := Time.get_ticks_msec()
		if not OS.get_cmdline_user_args().has("--no-placed-sites"):    # a river that would run through a placed town, taken round it first
			metrics["rivers_bent"] = (load("res://xanadu/xa_placed_sites_mount.gd") as GDScript).bend_rivers(region)
		region.call("carve_rivers")
		_wlap("carve_rivers")
		metrics["river_beds"] = {"ms": Time.get_ticks_msec() - t_rv, "segments": (region.get("riv_seg") as PackedFloat32Array).size() / XaRegion.RIV_STRIDE, "cut": region.get("riv_stats"), "ends": region.get("riv_ends"), "flow": region.get("riv_flow")}
		# the sward's keep-out re-read: the rivers are meandered and widened now (it binned the drawn lines at its start)
		if OS.get_cmdline_user_args().has("--river-report"):
			print("[river widths] ", JSON.stringify(region.get("riv_flow")))
		if sampler != null and sampler.has_method("_bin_streams"):
			sampler.call("_bin_streams")
	_load_towns()
	_wlap("load_towns")


func _setup_world_mounts() -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	# THE LAKE TOWNS (xsphere/xs_lake_towns_mount.gd): each fitted to this world's ground, its page ground cut in before the
	# first chunks; built on a worker as the eye comes near. --no-lake-towns
	if not OS.get_cmdline_user_args().has("--no-lake-towns"):
		lake_towns = XsLakeTownsMount.new()
		if not _batch_jobs.is_empty():
			lake_towns.set("auto", false)
		lake_towns.call("setup", region, anchor, towns_table, "drawn" if drawn else "xs01")
		metrics["lake_towns"] = lake_towns.get("stats")
		_wlap("lake towns")
	var extra_cuts: Array = []
	if drawn and not OS.get_cmdline_user_args().has("--no-pher"):
		pher_mount = (load("res://xanadu/xa_pher_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			pher_mount.set("auto", false)
		if bool(pher_mount.call("setup", region, anchor, towns_table)):
			metrics["pher"] = pher_mount.get("stats")
			var pc: Dictionary = pher_mount.get("cut_record")
			if not pc.is_empty():
				extra_cuts.append(pc)
		else:
			pher_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-thalaba"):
		thalaba_mount = (load("res://xanadu/xa_thalaba_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			thalaba_mount.set("auto", false)
		if bool(thalaba_mount.call("setup", region, anchor, towns_table)):
			metrics["thalaba"] = thalaba_mount.get("stats")
			var tc: Dictionary = thalaba_mount.get("cut_record")
			if not tc.is_empty():
				extra_cuts.append(tc)
		else:
			thalaba_mount = null
	# MIṢṬ-GĀRḌAN (settlements/theodiga/PLAN-PROVINCE.md P6): the estate on the drawn ground at its pin, its pads cut in. --no-viridian
	if drawn and not OS.get_cmdline_user_args().has("--no-viridian"):
		viridian_mount = (load("res://xanadu/xa_viridian_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			viridian_mount.set("auto", false)
		if bool(viridian_mount.call("setup", region, anchor, towns_table)):
			metrics["viridian"] = viridian_mount.get("stats")
			extra_cuts.append_array(viridian_mount.get("cut_records") as Array)
		else:
			viridian_mount = null
	var use_citadel := drawn and (CdPlace.on() or not OS.get_cmdline_user_args().has("--no-citadel"))
	if drawn and not OS.get_cmdline_user_args().has("--no-erehwon"):
		erehwon_mount = (load("res://xanadu/xa_erehwon_city_mount.gd") as GDScript).new()
		erehwon_mount.set("use_citadel_trim", use_citadel)
		if not _batch_jobs.is_empty():
			erehwon_mount.set("auto", false)
		if bool(erehwon_mount.call("setup", region, anchor, towns_table)):
			metrics["erehwon"] = erehwon_mount.get("stats")
			var ec: Dictionary = erehwon_mount.get("cut_record")
			if not ec.is_empty():
				extra_cuts.append(ec)
		else:
			erehwon_mount = null
	# LONGSONG (xanadu/xa_longsong_mount.gd): the monastery at its seat by the Lotus Mirror. Its ground is laid once the stations'
	# is (`lay_ground`, below). --no-longsong
	if drawn and not OS.get_cmdline_user_args().has("--no-longsong"):
		longsong_mount = (load("res://xanadu/xa_longsong_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			longsong_mount.set("auto", false)
		if bool(longsong_mount.call("setup", region, anchor)):
			metrics["longsong"] = longsong_mount.get("stats")
		else:
			longsong_mount = null
	# THE CITADEL OF EREHWON (2026-12-26, citadel/cd_mount.gd): the Sultan's palace of its own scene (citadel.tscn) in the place of the
	# one the town was laid out with. Mounted by default on the open world (`--no-citadel` disables); its cut comes after the town's
	if use_citadel and erehwon_mount != null:
		citadel_mount = (load("res://citadel/cd_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			citadel_mount.set("auto", false)
		if bool(citadel_mount.call("setup", region, anchor, self, erehwon_mount)):
			metrics["citadel"] = citadel_mount.get("stats")
			extra_cuts.append(citadel_mount.get("cut_record"))
		else:
			citadel_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-caves-of-ice"):
		caves_of_ice_mount = (load("res://xanadu/xa_caves_of_ice_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			caves_of_ice_mount.set("auto", false)
		if bool(caves_of_ice_mount.call("setup", region, anchor)):
			metrics["caves_of_ice"] = caves_of_ice_mount.get("stats")
			var cc: Dictionary = caves_of_ice_mount.get("cut_record")
			if not cc.is_empty():
				extra_cuts.append(cc)
		else:
			caves_of_ice_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-south-sites"):
		south_sites_mount = (load("res://xanadu/xa_south_sites_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			south_sites_mount.set("auto", false)
		if bool(south_sites_mount.call("setup", region, anchor, towns_table)):
			metrics["south_sites"] = south_sites_mount.get("stats")
			var scs: Array = south_sites_mount.get("cut_records")
			if not scs.is_empty():
				extra_cuts.append_array(scs)
		else:
			south_sites_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-lightwall"):
		lightwall_mount = (load("res://xanadu/xa_lightwall_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			lightwall_mount.set("auto", false)
		if bool(lightwall_mount.call("setup", region, anchor, towns_table)):
			metrics["lightwall"] = lightwall_mount.get("stats")
			var lwc: Dictionary = lightwall_mount.get("cut_record")
			if not lwc.is_empty():
				extra_cuts.append(lwc)
		else:
			lightwall_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-twins-tubes"):
		twins_tubes_mount = (load("res://xanadu/xa_twins_tubes_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			twins_tubes_mount.set("auto", false)
		if bool(twins_tubes_mount.call("setup", region, anchor)):
			metrics["twins_tubes"] = twins_tubes_mount.get("stats")
			var tt_cuts: Array = twins_tubes_mount.get("cut_records")
			if not tt_cuts.is_empty():
				extra_cuts.append_array(tt_cuts)
		else:
			twins_tubes_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-qiblai"):
		qiblai_mount = (load("res://xanadu/xa_qiblai_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			qiblai_mount.set("auto", false)
		if bool(qiblai_mount.call("setup", region, anchor, towns_table)):
			metrics["qiblai"] = qiblai_mount.get("stats")
			var qc: Dictionary = qiblai_mount.get("cut_record")
			if not qc.is_empty():
				extra_cuts.append(qc)
		else:
			qiblai_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-gihon"):
		gihon_mount = (load("res://xanadu/xa_gihon_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			gihon_mount.set("auto", false)
		if bool(gihon_mount.call("setup", region, anchor, towns_table)):
			metrics["gihon"] = gihon_mount.get("stats")
			var gc: Dictionary = gihon_mount.get("cut_record")
			if not gc.is_empty():
				extra_cuts.append(gc)
		else:
			gihon_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-kirstabal"):
		kirstabal_mount = (load("res://xanadu/xa_kirstabal_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			kirstabal_mount.set("auto", false)
		if bool(kirstabal_mount.call("setup", region, anchor, towns_table)):
			metrics["kirstabal"] = kirstabal_mount.get("stats")
			var kc: Dictionary = kirstabal_mount.get("cut_record")
			if not kc.is_empty():
				extra_cuts.append(kc)
		else:
			kirstabal_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-landing"):
		landing_mount = (load("res://xanadu/xa_landing_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			landing_mount.set("auto", false)
		if bool(landing_mount.call("setup", region, anchor, towns_table)):
			metrics["landing"] = landing_mount.get("stats")
			var lc: Dictionary = landing_mount.get("cut_record")
			if not lc.is_empty():
				extra_cuts.append(lc)
		else:
			landing_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-lower-villages"):
		lower_villages_mount = (load("res://xanadu/xa_lower_villages_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			lower_villages_mount.set("auto", false)
		if int(lower_villages_mount.call("setup", region, anchor)) > 0:
			metrics["lower_villages"] = lower_villages_mount.get("stats")
			var lvc: Array = lower_villages_mount.get("cut_records")
			if not lvc.is_empty():
				extra_cuts.append_array(lvc)
		else:
			lower_villages_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-upper-villages"):
		upper_villages_mount = (load("res://xanadu/xa_upper_villages_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			upper_villages_mount.set("auto", false)
		if int(upper_villages_mount.call("setup", region, anchor)) > 0:
			metrics["upper_villages"] = upper_villages_mount.get("stats")
			var uvc: Array = upper_villages_mount.get("cut_records")
			if not uvc.is_empty():
				extra_cuts.append_array(uvc)
		else:
			upper_villages_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-tuatara") and not OS.get_cmdline_user_args().has("--no-lizard-towns"):
		var LizardMountScr := load("res://xanadu/xa_lizard_town_mount.gd") as GDScript
		tuatara_mount = LizardMountScr.new()
		if not _batch_jobs.is_empty():
			tuatara_mount.set("auto", false)
		if bool(tuatara_mount.call("setup", region, anchor, "tuatara", LizardMountScr.TUATARA_PIN_KEY, LizardMountScr.TUATARA_DEFAULT_SPHERE, towns_table)):
			metrics["tuatara"] = tuatara_mount.get("stats")
			var tuc: Dictionary = tuatara_mount.get("cut_record")
			if not tuc.is_empty():
				extra_cuts.append(tuc)
		else:
			tuatara_mount = null
	if drawn and not OS.get_cmdline_user_args().has("--no-komodo") and not OS.get_cmdline_user_args().has("--no-lizard-towns"):
		var LizardMountScr2 := load("res://xanadu/xa_lizard_town_mount.gd") as GDScript
		komodo_mount = LizardMountScr2.new()
		if not _batch_jobs.is_empty():
			komodo_mount.set("auto", false)
		if bool(komodo_mount.call("setup", region, anchor, "komodo", LizardMountScr2.KOMODO_PIN_KEY, LizardMountScr2.KOMODO_DEFAULT_SPHERE, towns_table)):
			metrics["komodo"] = komodo_mount.get("stats")
			var kmc: Dictionary = komodo_mount.get("cut_record")
			if not kmc.is_empty():
				extra_cuts.append(kmc)
		else:
			komodo_mount = null
	_wlap("mounts (pher, thalaba, erehwon, caves, south, lightwall, twins tubes, lower lake)")
	# GREATER XANADU'S ALREADY-BUILT PLACES (PLAN-SE-EXPANSION.md, "The placed sites"): after the stations' frames, whose boxes
	# their cuts keep out of. --no-placed-sites off
	if drawn and not OS.get_cmdline_user_args().has("--no-placed-sites"):
		placed_sites_mount = (load("res://xanadu/xa_placed_sites_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			placed_sites_mount.set("auto", false)
		if bool(placed_sites_mount.call("setup", region, anchor, _se_station_boxes())):
			metrics["placed_sites"] = placed_sites_mount.get("stats")
			extra_cuts.append_array(placed_sites_mount.get("cut_records"))
			if bowl_se_sites != null:
				bowl_se_sites.set("town_built", {"mantis": not (placed_sites_mount.call("site_of", "mantis") as Dictionary).is_empty()})
		else:
			placed_sites_mount = null
		_wlap("placed sites")
	if drawn and not OS.get_cmdline_user_args().has("--no-bandit-camps"):
		bandit_camps_mount = (load("res://xanadu/xa_bandit_camps_mount.gd") as GDScript).new()
		if not _batch_jobs.is_empty():
			bandit_camps_mount.set("auto", false)
		if bool(bandit_camps_mount.call("setup", region, anchor, _se_station_boxes())):
			metrics["bandit_camps"] = bandit_camps_mount.get("stats")
			extra_cuts.append_array(bandit_camps_mount.get("cut_records"))
		else:
			bandit_camps_mount = null
		_wlap("bandit camps")
	if not extra_cuts.is_empty():
		var all_cuts: Array = (region.get("town_cuts") as Array).duplicate()
		all_cuts.append_array(extra_cuts)
		region.call("set_town_cuts", all_cuts)
	# THE ROAD GRADE (2026-12-17, krator/kroad_grade.gd): Erehwon's avenues levelled across on the town's ground, the town's
	# buildings and strips following through height_at; never over a river's bed (the bridges) or the lake's edge.
	# --no-road-grade off
	if erehwon_mount != null and not OS.get_cmdline_user_args().has("--no-road-grade"):
		var rg: Dictionary = {}
		var rg_ck := ""
		if KBuildCacheEnv.enabled():
			rg_ck = KBuildCacheEnv.key(["xa_road_grade_v1", drawn, region.get("off"), KBuildCacheEnv.file_hash("res://data/erehwon-city/town-laid.json"), KBuildCacheEnv.args()], ["res://krator/kroad_grade.gd"])
			var rg_r := KBuildCacheEnv.load_entry("xa_road_grade", rg_ck)
			if rg_r != null and rg_r.has_meta("d") and rg_r.get_meta("d") is Dictionary:
				rg = rg_r.get_meta("d")
		if rg.is_empty():
			rg = KRoadGrade.build(erehwon_mount.call("ways_scene"), Callable(region, "height_at"),
					{"skip": Callable(region, "river_in_bed"), "floor": -519.0, "keep": erehwon_mount.call("lots_scene")})
			if rg_ck != "":
				var rg_s := Resource.new()
				rg_s.set_meta("d", rg)
				KBuildCacheEnv.save_entry("xa_road_grade", rg_ck, rg_s)
		region.call("set_road_grade", rg)
		metrics["road_grade_segs"] = (rg["segs"] as Array).size()
	if drawn and not OS.get_cmdline_user_args().has("--no-town-lods") and not OS.get_cmdline_user_args().has("--full-detail-radii") \
			and FileAccess.file_exists(XaTownLods.MANIFEST_PATH):
		_narrow_detail_radii()
	_register_shared_city()
	if OS.get_cmdline_user_args().has("--mount-all-towns"):
		_hold_all_towns = true
	# Pre-hold #include city/kit/palace shaders on the main thread before settlement workers start so ResourceLoader on a worker
	# thread never waits for a main-thread frame during load or shutdown
	_hold_all_worker_shaders()
	# Kick off Royal Xanadu superficial Erehwon City & Citadel workers right here so they build in parallel across
	# trails, distant stations, rocks, and ground settle — making Erehwon superficially ready on Frame 1!
	_kick_spawn_settlement_early()
	if drawn and not OS.get_cmdline_user_args().has("--no-town-lods"):
		town_lods = XaTownLods.new()
		if int(town_lods.call("setup", town_root, lake_towns, erehwon_mount, caves_of_ice_mount, pher_mount, thalaba_mount, south_sites_mount)) > 0:
			metrics["town_lods"] = town_lods.get("stats")
		else:
			town_lods = null
		if qiblai_mount != null:
			qiblai_mount.call("setup_lod", town_root)
		if gihon_mount != null:
			gihon_mount.call("setup_lod", town_root)
		if kirstabal_mount != null:
			kirstabal_mount.call("setup_lod", town_root)
		if landing_mount != null:
			landing_mount.call("setup_lod", town_root)
		if lower_villages_mount != null:
			lower_villages_mount.call("setup_lod", town_root)
	_wlap("town cuts, lods")
	if drawn:
		if qiblai_mount != null:
			qiblai_mount.call("connect_trail", region)
			if region.get("land_ways") != null:
				(region.get("land_ways") as RefCounted).call("add_late", region)
		if not OS.get_cmdline_user_args().has("--no-trail-bench"):
			_bench_trails()
		_build_trails()
		highways = KratorMacroHighways.new()
		highways.name = "MacroHighways"
		anchor.add_child(highways)
		if highways.setup(region, "xanadu_drawn"):
			if erehwon_mount != null:
				for w_v: Variant in (erehwon_mount.call("ways_scene") as Array):
					if w_v is Dictionary and (w_v as Dictionary).get("pts") is PackedVector2Array:
						var wd: Dictionary = w_v
						highways.add_auxiliary_way("er.way", "Erehwon City Avenue", wd["pts"], float(wd.get("w", 6.0)) * 0.5, 2, "town_street", false)
			metrics["highways"] = highways.stats.duplicate()
		else:
			highways.queue_free()
			highways = null
	_wlap("trails")
	if OS.get_cmdline_user_args().has("--mount-all-towns"):
		_hold_all_towns = true


func _setup_world_stations() -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	# OIDONG AND THE HIGH RIFT'S STATIONS (xanadu/xa_oh_sites.gd: the stations' own builder, oidong_highrift/oh_region_look.gd, run
	# in place on the finished ground; they dig nothing, so they come after the rivers and trails). --no-oh; --oh-only=<biome/st,..>
	if drawn and not OS.get_cmdline_user_args().has("--no-oh"):
		var t_oh := Time.get_ticks_msec()
		var only: Array = []
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--oh-only="):
				only = Array(a.trim_prefix("--oh-only=").split(",", false))
		oh_sites = (load("res://xanadu/xa_oh_sites.gd") as GDScript).new()
		oh_sites.name = "OidongHighRiftSites"
		anchor.add_child(oh_sites)
		oh_sites.set("defer", defer_stations() and only.is_empty())
		oh_sites.call("place", region, only)
		metrics["oh_sites"] = {"placed": oh_sites.get("placed"), "notes": oh_sites.get("notes"), "ms": Time.get_ticks_msec() - t_oh}
		print("xanadu_open: Oidong and High Rift stations ", metrics["oh_sites"])
		_wlap("oh sites")
	if longsong_mount != null:
		longsong_mount.call("lay_ground")
	if twins_sites != null:
		var t_tws := Time.get_ticks_msec()
		var tw_only: Array = []
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--twins-only="):
				tw_only = Array(a.trim_prefix("--twins-only=").split(",", false))
		twins_sites.set("defer", defer_stations())
		twins_sites.call("place", region, tw_only)
		if twins_tubes_mount != null:
			twins_tubes_mount.call("dress_enclosed_stations", twins_sites)
		metrics["twins_sites"] = {"placed": twins_sites.get("placed"), "missing": twins_sites.get("missing"),
			"notes": twins_sites.get("notes"), "ms": Time.get_ticks_msec() - t_tws}
		print("xanadu_open: Twins and Catch stations ", metrics["twins_sites"])
		_wlap("twins sites")

	if bowl_se_sites != null:
		var t_bse := Time.get_ticks_msec()
		var bse_only: Array = []
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--bowl-se-only="):
				bse_only = Array(a.trim_prefix("--bowl-se-only=").split(",", false))
		bowl_se_sites.set("defer", defer_stations())
		bowl_se_sites.call("place", region, bse_only)
		metrics["bowl_se_sites"] = {"placed": bowl_se_sites.get("placed"), "missing": bowl_se_sites.get("missing"),
			"notes": bowl_se_sites.get("notes"), "ms": Time.get_ticks_msec() - t_bse}
		print("xanadu_open: Bowl, SE wall and Stalker Gate stations ", metrics["bowl_se_sites"])
		_wlap("bowl-se sites")
	if west_sites != null:
		var t_ws := Time.get_ticks_msec()
		var ws_only: Array = []
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--west-only="):
				ws_only = Array(a.trim_prefix("--west-only=").split(",", false))
		west_sites.set("defer", defer_stations())
		if west_sites.has_signal("station_built") and not west_sites.is_connected("station_built", _on_west_station_built):
			west_sites.connect("station_built", _on_west_station_built)
		west_sites.call("place", region, ws_only)
		metrics["west_sites"] = {"placed": west_sites.get("placed"), "missing": west_sites.get("missing"),
			"notes": west_sites.get("notes"), "ms": Time.get_ticks_msec() - t_ws}
		if (region.get("idx") as Dictionary)["west_expansion"].has("lava"):
			west_lava = (load("res://xanadu/xa_west_lava.gd") as GDScript).new()
			west_lava.name = "WestLava"
			anchor.add_child(west_lava)
			west_lava.call("setup", region)
			metrics["west_lava"] = west_lava.get("stats")
		print("xanadu_open: the west expansion's stations ", metrics["west_sites"])
		_wlap("west sites")
	# THE DEFERRED STATIONS (xanadu/xa_site_gate.gd BUILD): the gate run at the start builds the stations within BUILD of it now;
	# the rest are built when the eye first comes near (gate_sites)
	if defer_stations():
		var s0 := _start_point()
		var s0_vec := Vector3(s0.x, 0.0, s0.y)
		var built := 0
		for root: Node3D in [gh_sites, oh_sites, twins_sites, bowl_se_sites, west_sites]:
			if root != null:
				built += int((SiteGate.update(root, s0_vec) as Array)[3])
		if opal_sites != null:
			built += int(opal_sites.call("update_deferred", s0_vec))
		if anchor != null:
			XaDam.gate(anchor, anchor.to_global(s0_vec) if anchor.is_inside_tree() else s0_vec)
		metrics["deferred_stations"] = {"built_at_start": built}
		_wlap("stations at the start")
	rift_glow = XaRiftGlow.make(region, west_sites)
	# THE ROCKS (krator/rocks/krock_stream.gd; the rock placement research, phase D): the owner's rock packs placed by the ground's
	# own roles (talus under what the ground draws as rock, riverbed bars, cold-flat erratics, tors and outcrops on crests), on
	# the drawn world's slope shift, planned on a worker round the eye. Kept out of every station's box (its own builder places
	# its rock: rule 8) but for the land's loose stones, the towns' own ground and footprints, and off the trails. --no-rocks
	if drawn and not OS.get_cmdline_user_args().has("--no-rocks"):
		var kept := near_keep_outs()
		rocks = KRockStream.new()
		rocks.name = "Rocks"
		anchor.add_child(rocks)
		rocks.call("setup", region, kept.merged({"seed": 0x524F434B, "slope_shift": 0.15, "lie": biome_lie()}))
		metrics["rocks"] = {"keep_rects": (kept["keep_rects"] as Array).size(), "station_rects": kept["station_rects"], "open_stations": (kept.get("squares", []) as Array).size(), "keep_discs": (kept["keep_discs"] as Array).size(), "town_cuts": (kept.get("cuts", []) as Array).size()}
		_ask_station_rock()
		# THE WEST EXPANSION'S OWN ROCKS (xanadu/xa_west_rocks.gd; PLAN-WEST-EXPANSION.md): the rock stream above places the
		# licensed packs and is idle without them; the west regions scatter rocks made here, by region and slope, seated on the
		# drawn ground, out of the same keep-outs. --no-west-rocks
		if (region.get("idx") as Dictionary).has("west_expansion") and not OS.get_cmdline_user_args().has("--no-west-rocks"):
			west_rocks = (load("res://xanadu/xa_west_rocks.gd") as GDScript).new()
			west_rocks.name = "WestRocks"
			anchor.add_child(west_rocks)
			var ko := keep_outs()
			west_rocks.call("setup", region, {"keep_rects": ko["keep_rects"], "keep_discs": ko["keep_discs"]})
	_wlap("rocks")
	if metrics.has("biome_soils"):
		lay_near_ground()
		_wlap("near ground")


func _setup_world_settle() -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	# the first look: the origin at the start, the rings round it built before the scene is shown
	var start := _start_point()
	region.call("rebase_to", start.x, start.y)
	_settle_ground(Vector3(start.x, region.call("height_at", start.x, start.y) + 2.0, start.y))
	_finish_world_settle(start)


func _setup_world_settle_async(ls: Object, step_idx: int) -> void:
	if not bool(metrics.get("ground_loaded", false)):
		return
	var start := _start_point()
	region.call("rebase_to", start.x, start.y)
	var at_scene := Vector3(start.x, float(region.call("height_at", start.x, start.y)) + 2.0, start.y)
	var t0 := Time.get_ticks_msec()
	var at_local: Vector3 = region.call("scene_to_local", at_scene)
	var fast_settle := not OS.get_cmdline_user_args().has("--full-settle")
	region.set("settling_blocking", true)
	region.set("settle_max_tile_lv", 0 if fast_settle else -1)
	region.set("_close_cache_when_settled", false)
	region.call("cache_begin", "xanadu-drawn" if drawn else "xanadu", [KBuildCacheEnv.args()])
	var timed_out := false
	var last_yield := Time.get_ticks_msec()
	var target_chunks := 144.0 if fast_settle else 464.0
	while true:
		region.call("update_local", at_local)
		var done_settle := bool(region.call("is_near_settled", 0)) if fast_settle else bool(region.call("is_settled"))
		if done_settle:
			break
		var now_ms := Time.get_ticks_msec()
		if now_ms - t0 > 120000:
			push_warning("xanadu_open: the ground did not settle in 120 s")
			timed_out = true
			break
		if now_ms - last_yield >= 20:
			var built_c := float((region.get("stats") as Dictionary).get("ground_chunks", 0))
			if ls != null and is_instance_valid(ls) and step_idx >= 0:
				ls.call("progress", step_idx, clampf(built_c / target_chunks, 0.0, 0.95))
			_pump_spawn_mounts()
			await get_tree().process_frame
			last_yield = Time.get_ticks_msec()
		else:
			OS.delay_msec(1)
	region.set("settle_max_tile_lv", -1)
	region.set("settling_blocking", false)
	region.call("_visibility")
	if fast_settle and not timed_out and not bool(region.call("is_settled")):
		region.set("_close_cache_when_settled", true)
	else:
		region.call("cache_end")
	metrics["chunk_cache"] = (region.get("chunk_cache_stats") as Dictionary).duplicate()
	metrics["fast_settle"] = fast_settle
	_settle_ms = Time.get_ticks_msec() - t0
	_finish_world_settle(start)


func _finish_world_settle(start: Vector2) -> void:
	if not str(region.get("chunk_cache_key")).is_empty():
		print("[xanadu_open chunk cache] ", JSON.stringify(metrics["chunk_cache"]), " chunks ", (region.get("stats") as Dictionary).get("ground_chunks", 0),
			" chunk_us ", (region.get("stats") as Dictionary).get("chunk_us", 0))
	_wlap("settle ground")
	region.call("collide_now", Vector3(start.x, 0.0, start.y))
	_wlap("collide_now")
	if _hold_all_towns and _batch_jobs.is_empty():
		_mount_all_basin_towns()
	metrics["ground_ms"] = Time.get_ticks_msec() - _world_t0
	metrics["ground_settle_ms"] = _settle_ms
	_wlap("mount all")
	metrics["world_laps"] = _wlaps
	var wl := ""
	for w_v: Variant in _wlaps:
		wl += "%s %d; " % [(w_v as Array)[0], int((w_v as Array)[1])]
	print("[xanadu_open world] %d ms: %s" % [int(metrics["ground_ms"]), wl])
	for k: String in (region.get("stats") as Dictionary).keys():
		stats[k] = (region.get("stats") as Dictionary)[k]


const TRAIL_HALF := 1.4                # metres: half the trail's tread (a footpath and a pack beast's width)
const TRAIL_LIFT := 0.25               # over the ground (the sampler is bicubic, the drawn triangles linear: 16 m apart)
const BRIDGE_GAP := 1.0                # the ground this far under the profile: a bridge's span (the bake cut the river under it)
const BRIDGE_END := 0.3                # and its deck goes on, over the bed's shallow edges, to where the ground lies no further under it than this
const BRIDGE_LONG := 120.0             # metres: a longer run that hangs is no crossing, and the tread keeps to the ground. (None does since the trails are
                                       # graded on the land as the cuts leave it: _bench_trails)


## the ground's shader given the Twins' relief (es_ground.gdshader twr_*): the range's faces banded basalt where it stands
func _bind_twins_shader(mat: ShaderMaterial) -> void:
	if mat == null or twins_relief == null:
		return
	var t: Dictionary = twins_relief.call("offset_texture", 64.0)
	mat.set_shader_parameter("twr_tex", t["tex"])
	mat.set_shader_parameter("twr_box", t["box"])
	mat.set_shader_parameter("twr_n", t["n"])
	mat.set_shader_parameter("twr_band", 34.0 / sqrt(float(twins_relief.get("k"))))
	mat.set_shader_parameter("twr_on", 1.0)


func _bind_twins_ice_shader(mat: ShaderMaterial) -> void:
	if mat == null or twins_sites == null:
		return
	var fr: Dictionary = twins_sites.get("frames")
	if fr.has("erebus-rime-twin"):
		var eo: Vector2 = (fr["erebus-rime-twin"]["origin"] as Vector2) + Vector2(196.0, -158.0)
		mat.set_shader_parameter("twins_ice_a", Vector4(eo.x, eo.y, 160.0, 340.0))
	if fr.has("trap-shroud-vale"):
		var so: Vector2 = (fr["trap-shroud-vale"]["origin"] as Vector2) + Vector2(-680.0, -1885.0)
		mat.set_shader_parameter("twins_ice_b", Vector4(so.x, so.y, 220.0, 420.0))


## which of the trail's stretches (P its points, its profile their heights) a deck carries: a run of it that hangs more than BRIDGE_GAP over the ground
## and comes near a river, WHOLE, from bank to bank, and no longer than a crossing is (BRIDGE_LONG). Until 2026-12-26 each stretch was asked by itself:
## 1.2 km of boards stood in pieces over the dam's gorge, up to 189 m up
func _decks_of(P: PackedVector3Array, near_river: Callable) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(maxi(0, P.size() - 1))
	var up := PackedFloat32Array()      # (how far over its ground each point lies)
	for p in P:
		up.append(p.y - float(region.call("height_at", p.x, p.z)))
	var from := -1
	var wet := false
	var long := 0.0
	for k in out.size() + 1:
		if k < out.size() and maxf(up[k], up[k + 1]) > BRIDGE_GAP:
			if from < 0:
				from = k
				wet = false
				long = 0.0
			wet = wet or bool(near_river.call(P[k].x, P[k].z))
			long += Vector2(P[k + 1].x - P[k].x, P[k + 1].z - P[k].z).length()
		elif from >= 0:
			if wet and long <= BRIDGE_LONG:
				var to := k
				for _more in 4:
					from -= int(from > 0 and up[from] > BRIDGE_END)
					to += int(to < out.size() and up[to] > BRIDGE_END)
				for j in range(from, to):
					out[j] = 1
			from = -1
	return out


var _decks := PackedVector3Array()     # the trails' bridges: the middle of the boards at the two ends of each stretch, scene frame (_build_trails)


## how high the boards of a trail's bridge lie over a place of the scene, -INF where there are none
func deck_at(x: float, z: float) -> float:
	var top := -INF
	var off := TRAIL_HALF
	for k in range(0, _decks.size(), 2):      # (the stretch it lies nearest to: at a joint two of them reach it)
		var a := Vector2(_decks[k].x, _decks[k].z)
		var b := Vector2(_decks[k + 1].x, _decks[k + 1].z)
		var c := Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b)
		if c.distance_to(Vector2(x, z)) <= off:
			off = c.distance_to(Vector2(x, z))
			top = lerpf(_decks[k].y, _decks[k + 1].y, a.distance_to(c) / a.distance_to(b))
	return top


## on foot where a trail's bridge is (F, the map, --walk): on its boards, not in the river below. Under them only where the eye is there itself and
## one has room to stand
func _place_walker(x: float, z: float) -> void:
	super._place_walker(x, z)
	if _decks.is_empty():
		return
	var feet := walker.global_position
	var at: Vector3 = region.call("local_to_scene", feet)
	var top := deck_at(at.x, at.z)
	var eye := cam.global_position
	var under := Vector2(eye.x - x, eye.z - z).length() < 1.0 and eye.y < top and eye.y > feet.y - 3.0 and top - feet.y > 2.4
	if top > -INF and not under:
		walker.global_position.y = top + 0.6


## THE LONG TRAILS' BENCHES (krator/trail_bench.gd). The bake graded the trails between the towns on its own land, and the cuts laid since took that
## ground away in places. With all of them laid the trails are graded again on what is there: their points take those heights (index.json's are the
## bake's), and the ground takes their ledges, off the settlements' lots. Abora's trail has its own (krator/xa_region_ground.gd set_trail). Before
## the treads and the decks, which are built on it. --no-trail-bench: the bake's heights and no ledges, over whatever the cuts left
func _bench_trails() -> void:
	var ways: RefCounted = region.get("land_ways")
	var trails: Array = []
	var lines: Array = []
	for t: Dictionary in (region.get("idx") as Dictionary).get("trails", []):
		if str(t.get("id", "")) == "xd.trail.abora":
			continue
		var P := PackedVector2Array()
		for p: Array in t["pts"]:
			var q: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			P.append(q if ways == null else ways.call("on", q.x, q.y))      # (worn into the ground, the tread winds)
		trails.append(t)
		lines.append(P)
	if lines.is_empty():
		return
	var tb_ck := ""
	var R: Dictionary = {}
	if KBuildCacheEnv.enabled():
		tb_ck = KBuildCacheEnv.key(["xa_trail_bench_v1", drawn, region.get("off"), ways != null, lines.size(), KBuildCacheEnv.args()], ["res://krator/trail_bench.gd"])
		var tb_r := KBuildCacheEnv.load_entry("xa_trail_bench", tb_ck)
		if tb_r != null and tb_r.has_meta("d") and tb_r.get_meta("d") is Dictionary:
			var tbd: Dictionary = tb_r.get_meta("d")
			if (tbd.get("profiles", []) as Array).size() == trails.size():
				R = tbd
	if R.is_empty():
		var keep: Array = []
		for G: Dictionary in settlement_grounds():
			var xf: Transform3D = G["xf"]
			for L: Dictionary in G["lots"]:
				var c := xf * Vector3(float(L.get("x", 0.0)), 0.0, float(L.get("z", 0.0)))
				var b := xf.basis * Basis(Vector3.UP, float(L.get("ry", 0.0)))
				var ax := b.x * float(L.get("w", 8.0)) * 0.5
				var az := b.z * float(L.get("d", 8.0)) * 0.5
				keep.append({"c": Vector2(c.x, c.z), "ax": Vector2(ax.x, ax.z), "az": Vector2(az.x, az.z)})
		R = TrailBench.build(lines, Callable(region, "height_at"), {"bed": Callable(region, "river_in_bed"), "keep": keep,
				"wet": func(x: float, z: float) -> bool: return not (region.call("lake_at", x, z) as Dictionary).is_empty()})
		if tb_ck != "":
			var tb_s := Resource.new()
			tb_s.set_meta("d", R)
			KBuildCacheEnv.save_entry("xa_trail_bench", tb_ck, tb_s)
	for q in trails.size():
		var pts: Array = (trails[q] as Dictionary)["pts"]
		for k in pts.size():
			(pts[k] as Array)[2] = float((R["profiles"][q] as PackedFloat32Array)[k])
	region.call("set_trail_bench", R)
	metrics["trail_bench_segs"] = (R["segs"] as Array).size()


## the drawn world's trails (index.json "trails", graded on their benches: _bench_trails): a tread of packed earth on the bench (with --soils worn into
## the ground itself: krator/land_ways.gd), and where the ground falls away under the profile (a river's channel) a plank bridge on posts down to the
## ground, as solid as it is drawn (xanadu/xa_trail_bridges.gd). Under the anchor, in the scene frame
func _build_trails() -> void:
	var trails: Array = (region.get("idx") as Dictionary).get("trails", [])
	if trails.is_empty():
		return
	var ways: RefCounted = region.get("land_ways")
	var tread := SurfaceTool.new()
	tread.begin(Mesh.PRIMITIVE_TRIANGLES)
	tread.set_smooth_group(0xFFFFFFFF)            # flat: each face its own normal
	var bridges := TrailBridges.new()
	var n_pts := 0
	var n_span := 0
	var n_post := 0
	var n_board := 0
	# the rivers' lines in 16 m bins, a deck within about 40 m of one (it spans only a channel: on a dry slope, or beside a
	# river, the tread keeps to the ground). As carve_rivers has cut them, not the index's: they meander off those, the Ḍhom
	# Ḍrāi by 69 m where the first trail crosses it, and that trail went over its bed on nothing
	var rbin := {}
	for r_v: Variant in (region.get("region_streams") as Array):
		if not str((r_v as Dictionary)["id"]).begins_with("xd.river."):
			continue
		var rp: Array = (r_v as Dictionary)["pts"]
		for q in range(rp.size() - 1):
			var p0 := Vector2(float((rp[q] as Array)[0]), float((rp[q] as Array)[1]))
			var p1 := Vector2(float((rp[q + 1] as Array)[0]), float((rp[q + 1] as Array)[1]))
			var nseg := maxi(1, int(p0.distance_to(p1) / 8.0))
			for f in range(nseg + 1):
				var pq := p0.lerp(p1, float(f) / nseg)
				rbin[Vector2i(floori(pq.x / 16.0), floori(pq.y / 16.0))] = true
	var near_river := func(x: float, z: float) -> bool:
		var c := Vector2i(floori(x / 16.0), floori(z / 16.0))
		for dj in range(-2, 3):
			for di in range(-2, 3):
				if rbin.has(c + Vector2i(di, dj)):
					return true
		return false
	for tr_v: Variant in trails:
		var pts: Array = (tr_v as Dictionary)["pts"]
		var P := PackedVector3Array()
		for p_v: Variant in pts:
			var p: Array = p_v
			var s: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
			if ways != null:
				s = ways.call("on", s.x, s.y)      # (the tread winds, and a deck beside a river's cut bank carries it on)
			P.append(Vector3(s.x, float(p[2]), s.y))
		n_pts += P.size()
		var decked := _decks_of(P, near_river)
		# half the width to one hand at each point, along the bisector where the way turns: cut square to each stretch, the boards of the
		# bridge at Qiblai left a notch 0.8 m wide in its edge, where the city's spur meets the trail at 34 degrees
		var hand := TrailBridges.hands(P, TRAIL_HALF)
		# and how high a deck's boards lie at each: at its two ends they come down to the path, or one stepped up half a metre onto them
		var top := PackedFloat32Array()
		for k in range(P.size()):
			var here := k < decked.size() and decked[k] == 1
			var last := k > 0 and decked[k - 1] == 1
			top.append(P[k].y + TRAIL_LIFT if here == last else float(region.call("height_at", P[k].x, P[k].z)) + (TRAIL_LIFT if ways == null else 0.03))
		var first := 0      # the point where the bridge being laid begins
		for k in range(P.size() - 1):
			var a := P[k]
			var b := P[k + 1]
			var some := Vector2(b.x - a.x, b.z - a.z).length() > 1e-3
			if decked[k] == 1:
				if k == 0 or decked[k - 1] == 0:
					first = k
				if some:
					_decks.append_array([Vector3(a.x, top[k], a.z), Vector3(b.x, top[k + 1], b.z)])
				if some and ways != null:
					ways.call("bridge", Vector2(a.x, a.z), Vector2(b.x, b.z))
				if k + 1 == decked.size() or decked[k + 1] == 0:      # its last stretch
					var line := PackedVector3Array()
					for j in range(first, k + 2):
						line.append(Vector3(P[j].x, top[j], P[j].z))
					n_span += 1
					var bridge := bridges.lay(town_root, "TrailBridge%d" % n_span, line, hand.slice(first, k + 2), P[maxi(first - 1, 0)] - P[maxi(first, 1)],
						P[mini(k + 2, P.size() - 1)] - P[mini(k + 1, P.size() - 2)], Callable(region, "height_at"))
					n_board += int(bridge.get_meta("boards"))
					n_post += int(bridge.get_meta("posts"))
			elif ways == null and some:      # (worn into the ground itself: krator/land_ways.gd)
				# on the drawn ground, which holds the bench within a metre (a 16 m cell on a 0.14 grade)
				# each edge on the ground under it too: laid flat across, the 16 m triangles rose through its downhill edge
				var q := [a - hand[k], a + hand[k], b + hand[k + 1], b - hand[k + 1]]
				for c in range(4):
					var qc: Vector3 = q[c]
					q[c] = Vector3(qc.x, float(region.call("height_at", qc.x, qc.z)) + TRAIL_LIFT, qc.z)
				_quad_up(tread, q[0], q[1], q[2], q[3])
	if ways == null:
		var mat_t := StandardMaterial3D.new()
		mat_t.albedo_color = Color(0.30, 0.22, 0.14)      # linear: a packed red-brown earth (sRGB about 0.58, 0.51, 0.41)
		mat_t.roughness = 0.95
		tread.generate_normals()
		var mi := MeshInstance3D.new()
		mi.name = "TrailTread"
		mi.mesh = tread.commit()
		mi.material_override = mat_t
		town_root.add_child(mi)
	metrics["trails"] = {"trails": trails.size(), "points": n_pts, "bridges": n_span, "boards": n_board, "posts": n_post}
	if ways != null:
		metrics["trails"]["worn"] = ways.get("stats")


## a quad facing up (Godot's front faces wind clockwise seen from the front)
func _quad_up(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var tri := func(p: Vector3, q: Vector3, r: Vector3) -> void:
		if (q - p).cross(r - p).dot(Vector3.UP) > 0.0:
			st.add_vertex(p); st.add_vertex(r); st.add_vertex(q)
		else:
			st.add_vertex(p); st.add_vertex(q); st.add_vertex(r)
	tri.call(a, b, c)
	tri.call(a, c, d)


## the town table, its seats carried into the scene frame
func _load_towns() -> void:
	if not towns_table.is_empty():
		return   # (read already: Strongbow's mount reads it while the Oidong sites are laid)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(TOWN_TABLE))
	if not (doc is Dictionary):
		push_warning("xanadu_open: no town table at %s (openworld/xanadu-sphere/tools/bake_town_table.py)" % TOWN_TABLE)
		return
	for r_v: Variant in ((doc as Dictionary).get("towns", []) as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		var p := Vector2(float(r["x"]), float(r["z"]))
		if drawn:
			# the drawn world: the place at its drawn point (the seat's height is the drawn ground's, not the table's)
			p = region.call("drawn_point", str(r["id"]))
			if p.x == INF:
				continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		towns_table.append(r)
	metrics["towns_in_table"] = towns_table.size()


func town_record(key: String) -> Dictionary:
	for r_v: Variant in towns_table:
		var r: Dictionary = r_v
		if str(r["id"]) == key or str(r["name"]).to_lower().begins_with(key.to_lower()) or str(r.get("tune_key", "")) == key:
			return r
	return {}


## THE VIEWS (the owner, 2026-12-17: "camera views for each major settlement and monastery to the dropdown"): the host's
## drop-down (esper/es_host.gd _pois, its _on_poi calls go_view) lists every city, arcology, monastery, town and fort in the
## town table, the lake towns of 2,000 people or more, Theodiga's six villages (data/theodiga/villages-laid.json, the dam
## frame) and the Twins' and the Catch's stations (xanadu/xa_twins_sites.gd frames). Each entry keeps scene-frame points with
## metres over the ground in y ("scene_eye", "scene_at"): the heights are read when it is chosen, after the origin moves
const VIEW_KINDS := [["city", "City", 1500.0, 700.0], ["arcology", "Arcology", 1000.0, 480.0], ["monastery", "Monastery", 460.0, 210.0],
		["town", "Town", 520.0, 240.0], ["fort", "Fort", 420.0, 190.0], ["lake-town", "Lake town", 340.0, 150.0]]
const VIEW_DIR := Vector2(0.5, 0.866)       # the eye south-south-east of the place, so the noon sun is behind it
const VIEW_LAKE_TOWN_MIN := 2000            # people: the larger lake towns only


func site_pois() -> Array:
	if not _pois_cache.is_empty():
		return _pois_cache
	_load_towns()
	var out: Array = []
	var by_kind := {}
	var pop_re := RegEx.create_from_string("(\\d+) people")
	for r_v: Variant in towns_table:
		var r: Dictionary = r_v
		if not r.has("sx"):
			continue
		var k := str(r.get("kind", ""))
		var aim := _drawn_at(Vector2(float(r["sx"]), float(r["sz"])))
		if not aim.is_finite():
			continue
		r = r.duplicate()
		r["aim"] = aim
		if k == "lake-town":
			var m := pop_re.search(str(r.get("note", "")))
			if m == null or int(m.get_string(1)) < VIEW_LAKE_TOWN_MIN:
				continue
		if not by_kind.has(k):
			by_kind[k] = []
		(by_kind[k] as Array).append(r)
	for kd_v: Variant in VIEW_KINDS:
		var kd: Array = kd_v
		var rows: Array = by_kind.get(kd[0], [])
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["name"]) < str(b["name"]))
		for r_v: Variant in rows:
			var r: Dictionary = r_v
			out.append(_view_rec("%s · %s" % [kd[1], str(r["name"])], r["aim"] as Vector2, float(kd[2]), float(kd[3])))
		if kd[0] == "arcology":
			out.append_array(_theodiga_village_views())
	out.append_array(_station_views())
	if twins_tubes_mount != null:
		out.append_array(twins_tubes_mount.call("views") as Array)
	if lower_villages_mount != null:
		out.append_array(lower_villages_mount.call("view_entries") as Array)
	if upper_villages_mount != null:
		out.append_array(upper_villages_mount.call("view_entries") as Array)
	if caves_of_ice_mount != null:
		var coi_xf: Transform3D = caves_of_ice_mount.get("xf")
		out.append(_view_rec("Monastery · The Caves of Ice", Vector2(coi_xf.origin.x, coi_xf.origin.z), 360.0, 155.0, 10.0))
	if longsong_mount != null:
		var ls_s: Vector2 = longsong_mount.get("seat")
		if ls_s.is_finite():
			var has_ls := false
			for pv_l: Variant in out:
				if str((pv_l as Dictionary).get("label", "")).contains("Longsong"):
					has_ls = true
					break
			if not has_ls:
				out.append(_view_rec("Monastery · Longsong", ls_s, 420.0, 190.0, 12.0))
	for lzm_pair: Array in [["Tuatara", tuatara_mount], ["Komodo", komodo_mount]]:
		var lzm := lzm_pair[1] as RefCounted
		if lzm != null:
			var lxf: Transform3D = lzm.get("xf")
			out.append(_view_rec("Town · %s" % str(lzm_pair[0]), Vector2(lxf.origin.x, lxf.origin.z), 440.0, 195.0, 10.0))
	if south_sites_mount != null:
		var seen_ss := {}
		for pv_s: Variant in out:
			var sa_s: Vector3 = (pv_s as Dictionary).get("scene_at", Vector3.INF)
			seen_ss[str((pv_s as Dictionary).get("label", ""))] = Vector2(sa_s.x, sa_s.z)
		for SS_v: Variant in (south_sites_mount.get("sites") as Array):
			var SS: Dictionary = SS_v
			var sp_s: Vector2 = SS["pin"]
			var dup_s := false
			for ex_p: Variant in seen_ss.values():
				if (ex_p as Vector2).is_finite() and (ex_p as Vector2).distance_to(sp_s) < 350.0:
					dup_s = true
					break
			if not dup_s:
				out.append(_view_rec("South site · %s" % str(SS["name"]), sp_s, 290.0, 125.0, 8.0))
	if placed_sites_mount != null:
		for PS_v: Variant in (placed_sites_mount.get("sites") as Array):
			var PS: Dictionary = PS_v
			var prec: Dictionary = PS.get("rec", {})
			if bool(prec.get("hidden", false)) or str(PS.get("name", "")) == "":
				continue
			var po: Vector2 = PS["origin"] + (PS.get("centre", Vector2.ZERO) as Vector2)
			var pfx := "Fort" if str(PS["key"]) == "ranger_hq" else "Town"
			out.append(_view_rec("%s · %s" % [pfx, str(PS["name"])], po, 500.0 if pfx == "Town" else 340.0, 225.0 if pfx == "Town" else 150.0, 10.0))
		for PC_v: Variant in (placed_sites_mount.get("camps") as Array):
			var PC: Dictionary = PC_v
			if str(PC.get("kind", "")) == "outlaw_hq":
				var cat: Vector2 = PC["at"]
				var vr_b := _view_rec("Bandit HQ · %s" % str(PC["name"]), cat, 115.0, 48.0, 4.0)
				vr_b["is_bandit"] = true
				vr_b["camp_id"] = str(PC["key"])
				out.append(vr_b)
	if bandit_camps_mount != null:
		out.append_array(bandit_camps_mount.call("view_entries", true) as Array)
	if qiblai_mount != null and not OS.get_cmdline_user_args().has("--no-qiblai-concession"):
		var qc_sc3: Vector3 = (qiblai_mount.get("xf") as Transform3D) * Vector3(-1010.0, 0.0, -55.0)
		out.append(_view_rec("Qiblai · Oilfield & Yuni Mission", Vector2(qc_sc3.x, qc_sc3.z), 165.0, 72.0, 12.0))
	if erehwon_mount != null and not OS.get_cmdline_user_args().has("--no-two-horns-hq"):
		var th_sc3: Vector3 = (erehwon_mount.get("xf") as Transform3D) * Vector3(-698.0, 0.0, -2.0)
		out.append(_view_rec("Erehwon · Two Horns & Rare Devisers Fondacos", Vector2(th_sc3.x, th_sc3.z), 115.0, 52.0, 12.0))
	if citadel_mount != null:
		var cd_sc3: Vector3 = (citadel_mount.get("xf") as Transform3D) * Vector3(0.0, 0.0, 95.0)
		out.append(_view_rec("Erehwon · The Citadel & Seven-Stage Golden Way", Vector2(cd_sc3.x, cd_sc3.z), 280.0, 118.0, 18.0))
	if erehwon_mount != null and not OS.get_cmdline_user_args().has("--no-bay-dome"):
		var bd_sc3: Vector3 = (erehwon_mount.get("xf") as Transform3D) * Vector3(-20.0, 0.0, -564.0)
		out.append(_view_rec("Erehwon · Pleasure Dome of the Bay Islet", Vector2(bd_sc3.x, bd_sc3.z), 135.0, 48.0, 14.0))
	if erehwon_mount != null and not OS.get_cmdline_user_args().has("--no-grand-quays"):
		var hq_sc3: Vector3 = (erehwon_mount.get("xf") as Transform3D) * Vector3(-20.0, 0.0, -56.0)
		out.append(_view_rec("Erehwon · Grand Imperial Docks & Lake Gate Quays", Vector2(hq_sc3.x, hq_sc3.z), 195.0, 68.0, 4.0))
	if pher_mount != null and not OS.get_cmdline_user_args().has("--no-pher-fairground"):
		var pf_sc3: Vector3 = (pher_mount.get("xf") as Transform3D) * Vector3(-26.0, 0.0, -50.0)
		out.append(_view_rec("Phēr · Great Fairground & Cacao Yards", Vector2(pf_sc3.x, pf_sc3.z), 115.0, 48.0, 10.0))
	if landing_mount != null and not OS.get_cmdline_user_args().has("--no-landing-dockyards"):
		var ld_sc3: Vector3 = (landing_mount.get("xf") as Transform3D) * Vector3(175.0, 0.0, 62.0)
		out.append(_view_rec("The Landing · Cataract Dockyards & Lighthouse", Vector2(ld_sc3.x, ld_sc3.z), 120.0, 46.0, 10.0))
	if gihon_mount != null and not OS.get_cmdline_user_args().has("--no-gihon-forbidden-mint"):
		var gm_sc3: Vector3 = (gihon_mount.get("xf") as Transform3D) * Vector3(401.0, 0.0, 1146.0)
		out.append(_view_rec("Gihon · Forbidden City, Royal Mint & Heir's Palace", Vector2(gm_sc3.x, gm_sc3.z), 130.0, 56.0, 12.0))
	if lake_towns != null:
		var hb_t: Dictionary = lake_towns.call("town_of", "hot-bath")
		if not hb_t.is_empty() and not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
			var mb_sc3: Vector3 = (hb_t["xf"] as Transform3D) * Vector3(14.0, 0.0, 28.0)
			out.append(_view_rec("Māiti-Phāuntan · Mighty Fountain Bathhouse & Retreat", Vector2(mb_sc3.x, mb_sc3.z), 105.0, 44.0, 10.0))
		var gd_t: Dictionary = lake_towns.call("town_of", "garden")
		if not gd_t.is_empty() and not OS.get_cmdline_user_args().has("--no-gardans-brait"):
			var gb_sc3: Vector3 = (gd_t["xf"] as Transform3D) * Vector3(0.0, 0.0, 195.0)
			out.append(_view_rec("Gārdans-Brāit · Terrace of the Three Watchers", Vector2(gb_sc3.x, gb_sc3.z), 105.0, 46.0, 10.0))
	var th_m := _theodiga_town_mount()
	if th_m != null and th_m.get("holder") != null and not OS.get_cmdline_user_args().has("--no-rare-devisers-hq"):
		var hd_t: Node3D = th_m.get("holder")
		var rd_sc3: Vector3 = hd_t.transform * Vector3(176.0, 0.0, 340.0)
		var rd_eye3: Vector3 = hd_t.transform * Vector3(84.0, 0.0, 286.0)
		out.append({
			"label": "Theodiga · Rare Devisers HQ & Bore to Stair",
			"scene_eye": Vector3(rd_eye3.x, 34.0, rd_eye3.z),
			"scene_at": Vector3(rd_sc3.x, 8.0, rd_sc3.z),
		})
	if region != null and not towns_table.is_empty():
		_pois_cache = out
	return out


## a town row is listed only where something draws it: a lake town's pin, or a mount (Erehwon, Pher, Thalaba, the Caves of
## Ice, the south sites, Theodiga, Viridian) within VIEW_DRAWN_R. The table's other cities (Qiblai, Gihon, Strongbow...) are
## not built in this world: a view of them is bare ground. Theodiga's town and Viridian's estate are built off their rows' points
## (on the dam shelf, round the estate's pin), so their views aim at the mount's own centre
const VIEW_DRAWN_R := 2500.0


## the scene point to frame for a town row at s, or Vector2.INF where nothing draws it
func _drawn_at(s: Vector2) -> Vector2:
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			if ((T_v as Dictionary)["pin"] as Vector2).distance_to(s) < 400.0:
				return s
	if region == null:
		return Vector2.INF
	var g: Vector3 = region.call("scene_to_local", Vector3(s.x, float(region.call("height_at", s.x, s.y)), s.y))
	# the local frame is the scene's moved by the floating origin: a global point back to the scene's
	var off: Vector3 = region.call("scene_to_local", Vector3.ZERO)
	var th: RefCounted = _theodiga_town_mount()
	if th != null and float(th.call("distance_to", g)) < VIEW_DRAWN_R:
		var hd: Node3D = th.get("holder")
		if hd != null and hd.is_inside_tree():
			var c: Vector3 = hd.global_transform * (th.get("centre") as Vector3) - off
			return Vector2(c.x, c.z)
	if viridian_mount != null and float(viridian_mount.call("distance_to", g)) < VIEW_DRAWN_R:
		var hv: Node3D = viridian_mount.get("holder")
		if hv != null and hv.is_inside_tree():
			var cv: Vector3 = hv.global_transform * (viridian_mount.get("xf") as Transform3D) * (viridian_mount.get("centre") as Vector3) - off
			return Vector2(cv.x, cv.z)
	for m: Variant in [erehwon_mount, pher_mount, thalaba_mount, caves_of_ice_mount, lightwall_mount]:
		if m != null and float((m as RefCounted).call("distance_to", g)) < VIEW_DRAWN_R:
			return s
	if qiblai_mount != null and s.distance_to(qiblai_mount.get("pin_sc") as Vector2) < 50.0:
		return qiblai_mount.get("origin_sc") as Vector2
	if gihon_mount != null and s.distance_to(gihon_mount.get("pin_sc") as Vector2) < 50.0:
		var g_c: Vector3 = (gihon_mount.get("xf") as Transform3D) * Vector3(0.0, 0.0, 700.0)
		return Vector2(g_c.x, g_c.z)
	if kirstabal_mount != null and s.distance_to(kirstabal_mount.get("pin_sc") as Vector2) < 50.0:
		var k_c: Vector3 = (kirstabal_mount.get("xf") as Transform3D) * Vector3(0.0, 0.0, 440.0)
		return Vector2(k_c.x, k_c.z)
	if landing_mount != null and s.distance_to(landing_mount.get("pin_sc") as Vector2) < 50.0:
		var l_c: Vector3 = (landing_mount.get("xf") as Transform3D) * Vector3(-150.0, 0.0, -60.0)
		return Vector2(l_c.x, l_c.z)
	if strongbow != null:
		var sb_foot: Vector2 = strongbow.get("foot")
		if sb_foot.is_finite() and s.distance_to(sb_foot) < VIEW_DRAWN_R * 2.0:
			return sb_foot
	if longsong_mount != null:
		var ls_seat: Vector2 = longsong_mount.get("seat")
		if ls_seat.is_finite() and s.distance_to(ls_seat) < VIEW_DRAWN_R:
			return ls_seat
	if south_sites_mount != null and float(south_sites_mount.call("distance_to_nearest", g)) < VIEW_DRAWN_R:
		return s
	return Vector2.INF


func _view_rec(label: String, at: Vector2, back: float, rise: float, lift: float = 8.0) -> Dictionary:
	var e := at + VIEW_DIR * back
	return {"label": label, "scene_eye": Vector3(e.x, rise, e.y), "scene_at": Vector3(at.x, lift, at.y), "back": back}


## Theodiga's villages from their record's site, the dam frame turned into the scene frame by the dam's node (as a shot job's
## "dam_frame" is)
func _theodiga_village_views() -> Array:
	var out: Array = []
	var dw: Node3D = anchor.get_node_or_null("TheodigaDam") if anchor != null else null
	if dw == null or not FileAccess.file_exists("res://data/theodiga/villages-laid.json"):
		return out
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/villages-laid.json"))
	if not (doc is Dictionary):
		return out
	var dx := Transform3D(Basis(Vector3.UP, dw.rotation.y), dw.position)
	for v_v: Variant in ((doc as Dictionary).get("villages", []) as Array):
		var v: Dictionary = v_v
		var site: Dictionary = v.get("site", {})
		if site.is_empty():
			continue
		var s: Vector3 = dx * Vector3(float(site["x"]), 0.0, float(site["z"]))
		var nm := str(v.get("name", v.get("id", "")))
		out.append(_view_rec("Theodiga · %s" % (nm.substr(0, 1).to_upper() + nm.substr(1)), Vector2(s.x, s.z), 300.0, 140.0))
	return out


## the Twins' and the Catch's stations at their drawn points (xa_twins_sites.gd frames: scene-frame points), framed by their
## page box's size
func _station_views() -> Array:
	var out: Array = []
	if twins_sites == null:
		return out
	var fr: Dictionary = twins_sites.get("frames")
	var cm: Dictionary = (twins_sites.get_script() as GDScript).get_script_constant_map()
	for grp: Array in [["Twins", cm.get("TWINS", [])], ["The Catch", cm.get("CATCH", [])]]:
		for st_v: Variant in (grp[1] as Array):
			var f: Dictionary = fr.get(str(st_v), {})
			if f.is_empty() or not f.has("drawn_point"):
				continue
			# the drawn point is the station's place ("origin" is its look's, offset by the page box's centre)
			var o: Vector2 = f["drawn_point"]
			var bx: Vector4 = f.get("box", Vector4.ZERO)
			var span := maxf(absf(bx.z - bx.x), absf(bx.w - bx.y))
			var back := clampf(span * 0.9, 320.0, 900.0)
			out.append(_view_rec("%s · %s" % [grp[0], str(st_v).replace("-", " ").capitalize()], o, back, back * 0.47, 4.0))
	# the SE expansion's stations (xanadu/xa_bowl_se_sites.gd frames), the same way
	if bowl_se_sites != null:
		var bfr: Dictionary = bowl_se_sites.get("frames")
		var bnames := {"bowl-sedesert": "The Bowl", "seouterwall": "SE outer wall", "stalker-gate": "Stalker Gate"}
		for sid: String in bfr.keys():
			var bf: Dictionary = bfr[sid]
			var bbx: Vector4 = bf.get("box", Vector4.ZERO)
			var bspan := maxf(absf(bbx.z - bbx.x), absf(bbx.w - bbx.y))
			var bback := clampf(bspan * 0.9, 320.0, 900.0)
			out.append(_view_rec("%s · %s" % [bnames.get(str(bf["kit"]), "SE"), sid.replace("-", " ").capitalize()], bf["drawn_point"], bback, bback * 0.47, 4.0))
	# the west expansion's stations (xanadu/xa_west_sites.gd frames), the same way
	if west_sites != null:
		var wfr: Dictionary = west_sites.get("frames")
		var wnames: Dictionary = (west_sites.get_script() as GDScript).get_script_constant_map().get("NAMES", {})
		for wkey: String in wfr.keys():
			var wf: Dictionary = wfr[wkey]
			var wbx: Vector4 = wf.get("box", Vector4.ZERO)
			var wspan := maxf(absf(wbx.z - wbx.x), absf(wbx.w - wbx.y))
			var wback := clampf(wspan * 0.9, 320.0, 900.0)
			out.append(_view_rec("%s · %s" % [wnames.get(str(wf["kit"]), "West"), str(wf["sid"]).replace("-", " ").capitalize()], wf["drawn_point"], wback, wback * 0.47, 4.0))
	return out


static func _norm_place_search(s: String) -> String:
	var t := s.to_lower()
	for pair: Array in [
		["ā", "a"], ["ē", "e"], ["ī", "i"], ["ō", "o"], ["ū", "u"],
		["ṭ", "t"], ["ḍ", "d"], ["ṣ", "s"], ["ṇ", "n"], ["ḥ", "h"], ["ṛ", "r"],
		["-", " "], ["_", " "], ["'", ""], ["’", ""], ["·", " "],
	]:
		t = t.replace(str(pair[0]), str(pair[1]))
	while t.contains("  "):
		t = t.replace("  ", " ")
	# Support common phonetic spelling "shel heru" -> "shel hiru"
	t = t.replace("shel heru", "shel hiru")
	return t.strip_edges()


static func _short_map_label(s: String) -> String:
	var out := s
	for sep: String in [" — ", " (", ":", ","]:
		out = out.get_slice(sep, 0)
	return out.strip_edges()


## Complete list of bandit camps in Greater Xanadu: [{id, name, full_name, p (scene Vector2), is_hq}]
func all_bandit_camps() -> Array:
	var out: Array = []
	if placed_sites_mount != null:
		var sub_labels := {
			"BF-05": "The Salt-Thirsters",
			"BF-05.sub0": "Salt-Thirsters (Pan Camp)",
			"BF-05.sub1": "Salt-Thirsters (Road Camp)",
			"BF-06": "The Glass-Eaters",
			"BF-06.sub0": "Glass-Eaters (Slot Camp)",
			"BF-06.sub1": "Glass-Eaters (Pass Camp)",
			"BF-07": "The Tin-Skulls",
			"BF-07.sub0": "Tin-Skulls (Rim Camp)",
			"BF-07.sub1": "Tin-Skulls (Basin Camp)",
		}
		for C_v: Variant in (placed_sites_mount.get("camps") as Array):
			var C: Dictionary = C_v
			var k := str(C.get("kind", ""))
			if k == "outlaw_hq" or k == "outlaw_camp":
				var cid := str(C["key"])
				var snm := str(sub_labels.get(cid, _short_map_label(str(C.get("name", cid)))))
				out.append({
					"id": cid,
					"name": snm,
					"full_name": str(C.get("name", snm)),
					"p": C["at"] as Vector2,
					"is_hq": k == "outlaw_hq",
				})
		var qpt: Vector2 = placed_sites_mount.get("qaht")
		if qpt.is_finite():
			out.append({
				"id": "BF-05.qaht",
				"name": "Bani Qaht Camp",
				"full_name": "Bani Qaht Raiders' Camp",
				"p": qpt,
				"is_hq": false,
			})
	if bandit_camps_mount != null:
		for BC_v: Variant in (bandit_camps_mount.get("camps") as Array):
			var BC: Dictionary = BC_v
			out.append({
				"id": str(BC["key"]),
				"name": str(BC.get("short", _short_map_label(str(BC.get("name", ""))))),
				"full_name": str(BC.get("name", "")),
				"p": BC["at"] as Vector2,
				"is_hq": str(BC.get("kind", "")) == "outlaw_hq",
			})
	return out


## Unified directory of ALL settlements & camps for Minimap (`xa_map_pins.gd`) and Map Mode (`xa_region_map.gd`).
## Never includes hidden `hub01`. In Party Mode (`for_party_mode = true`), bandit camps are omitted until discovered!
func all_map_settlements(for_party_mode: bool = false) -> Array:
	_load_towns()
	var out: Array = []
	var seen_pts: Array[Vector2] = []
	var seen_names := {}
	var views_by_pt: Array = []
	for pv_v: Variant in site_pois():
		var pv: Dictionary = pv_v
		if pv.has("scene_at"):
			var sa: Vector3 = pv["scene_at"]
			views_by_pt.append([Vector2(sa.x, sa.z), pv])

	var find_view := func(p: Vector2, tol: float = 420.0) -> Dictionary:
		var best_v := {}
		var best_d := tol
		for vp_pair: Array in views_by_pt:
			var d := (vp_pair[0] as Vector2).distance_to(p)
			if d < best_d:
				best_d = d
				best_v = vp_pair[1]
		return best_v

	var add_entry := func(id_s: String, nm_raw: String, p: Vector2, rank: int, kind_s: String, is_bdt: bool, dedup_m: float = 240.0) -> void:
		if not p.is_finite():
			return
		var nm := _short_map_label(nm_raw)
		if nm == "" or id_s == "hub01" or id_s == "sodpa02bfv":
			return
		if is_bdt and for_party_mode:
			if party_mode == null or not bool(party_mode.call("is_camp_discovered", id_s)):
				return
		if not is_bdt:
			for sp: Vector2 in seen_pts:
				if sp.distance_to(p) < dedup_m and seen_names.has(nm.to_lower()):
					return
				if sp.distance_to(p) < 120.0:
					return
			seen_pts.append(p)
			seen_names[nm.to_lower()] = true
		out.append({
			"id": id_s,
			"name": nm,
			"full_name": nm_raw,
			"p": p,
			"rank": clampi(rank, 0, 3),
			"kind": kind_s,
			"is_bandit": is_bdt,
			"view": find_view.call(p, 450.0 if not is_bdt else 180.0),
		})

	# 1. Drawn cities, arcologies, monasteries, towns & forts from towns_table (using actual mounted aim coordinates)
	for r_v: Variant in towns_table:
		var r: Dictionary = r_v
		if not r.has("sx"):
			continue
		var raw_p := Vector2(float(r["sx"]), float(r["sz"]))
		var aim := _drawn_at(raw_p)
		var pt := aim if aim.is_finite() else raw_p
		var k := str(r.get("kind", "town"))
		var rnk := 0 if k in ["city", "arcology"] else (1 if k in ["monastery", "town", "fort"] else 2)
		add_entry.call(str(r.get("id", r.get("name", ""))), str(r.get("name", "")), pt, rnk, k, false, 280.0)

	# 2. Placed Greater Xanadu towns & Ranger HQ (Esper, Mantis, Estates, Solta, Jabal, Eidolon, Ruinsgate, Wadi Winda, Upsprings, Ranger HQ)
	if placed_sites_mount != null:
		for PS_v: Variant in (placed_sites_mount.get("sites") as Array):
			var PS: Dictionary = PS_v
			var prec: Dictionary = PS.get("rec", {})
			if bool(prec.get("hidden", false)):
				continue
			var key_p := str(PS.get("key", ""))
			var po: Vector2 = (PS["origin"] as Vector2) + (PS.get("centre", Vector2.ZERO) as Vector2)
			var rnk_p := 2 if key_p == "estates" else 1
			add_entry.call(key_p, str(PS.get("name", "")), po, rnk_p, str(PS.get("kind", "town")), false, 220.0)

	# 3. Standalone major mounts not in towns.json or shifted (Longsong, Caves of Ice, Strongbow, Tuatara, Komodo)
	if strongbow != null and (strongbow.get("foot") as Vector2).is_finite():
		add_entry.call("strongbow", "Strongbow", strongbow.get("foot") as Vector2, 0, "arcology", false, 600.0)
	if longsong_mount != null and (longsong_mount.get("seat") as Vector2).is_finite():
		add_entry.call("longsong", "Longsong", longsong_mount.get("seat") as Vector2, 1, "monastery", false, 500.0)
	if caves_of_ice_mount != null:
		var cxf: Transform3D = caves_of_ice_mount.get("xf")
		add_entry.call("er.caves", "The Caves of Ice", Vector2(cxf.origin.x, cxf.origin.z), 1, "monastery", false, 260.0)
	if tuatara_mount != null:
		var txf: Transform3D = tuatara_mount.get("xf")
		add_entry.call("lz.tuatara", "Tuatara", Vector2(txf.origin.x, txf.origin.z), 1, "town", false, 260.0)
	if komodo_mount != null:
		var kxf: Transform3D = komodo_mount.get("xf")
		add_entry.call("lz.komodo", "Komodo", Vector2(kxf.origin.x, kxf.origin.z), 1, "town", false, 260.0)

	# 4. All 16 Lake Erehwon lake_towns
	if lake_towns != null:
		for LT_v: Variant in (lake_towns.get("towns") as Array):
			var LT: Dictionary = LT_v
			add_entry.call(str(LT.get("key", "")), str(LT.get("name", "")), LT["pin"] as Vector2, 2, "lake-town", false, 300.0)

	# 5. All 10 Lower Lake (Lake Qiblai) settlements (Shel-Hīru, Sekrid, Phisharī, Kāko-Bāgh, Rīd, Krimsan-Grōbh, Shāh-Isṭabal, Rāis-Teras, Katal, Jāl)
	if lower_villages_mount != null:
		for LV_v: Variant in (lower_villages_mount.get("villages") as Array):
			var LV: Dictionary = LV_v
			var lv_c: Vector3 = (LV["xf"] as Transform3D) * (LV["centre_local"] as Vector3)
			var tr_lv := str(LV.get("trade", ""))
			var rnk_lv := 1 if (tr_lv == "stud" or tr_lv == "lacquer") else 2
			add_entry.call(str(LV.get("key", "")), str(LV.get("name", "")), Vector2(lv_c.x, lv_c.z), rnk_lv, "lake-village", false, 220.0)

	# 6. All 9 Upper Lake & Phēr Ring villages (West-Ēn, Nōr-Shōr, Īst-Ēn, Phēr ring villages)
	if upper_villages_mount != null:
		for UV_v: Variant in (upper_villages_mount.get("villages") as Array):
			var UV: Dictionary = UV_v
			var uv_c: Vector3 = (UV["xf"] as Transform3D) * (UV["centre_local"] as Vector3)
			add_entry.call(str(UV.get("key", "")), str(UV.get("name", "")), Vector2(uv_c.x, uv_c.z), 2, "village", false, 200.0)

	# 7. All 20 South Sites (islands, Strongwall, Tempest, Rēnbō-Phāl, Ōpal-Phōrḍ, Opal Mines, Kōlḍ-Lōḍ, watch posts)
	if south_sites_mount != null:
		for SS_v: Variant in (south_sites_mount.get("sites") as Array):
			var SS: Dictionary = SS_v
			var skey := str(SS.get("key", ""))
			if skey in ["opal_adits", "opal_ford_house"]:
				continue
			var rnk_ss := 1 if skey in ["strongwall", "tempest", "renbo_phal", "opal_ford", "koldlod"] else (3 if skey.begins_with("post_") or skey == "tempest_lookout" else 2)
			add_entry.call(skey, str(SS.get("name", "")), SS["pin"] as Vector2, rnk_ss, "south-site", false, 240.0)

	# 8. Theodiga's 6 dam-bench villages
	for tv_v: Variant in _theodiga_village_views():
		var tv: Dictionary = tv_v
		var tsa: Vector3 = tv["scene_at"]
		var tnm := str(tv["label"]).get_slice(" · ", 1) if str(tv["label"]).contains(" · ") else str(tv["label"])
		add_entry.call("theodiga." + tnm.to_lower(), tnm, Vector2(tsa.x, tsa.z), 3, "village", false, 150.0)

	# 9. Stalker Gate kept wayhouses & Rangers' Last Cairn
	if placed_sites_mount != null:
		for WC_v: Variant in (placed_sites_mount.get("camps") as Array):
			var WC: Dictionary = WC_v
			var wk := str(WC.get("kind", ""))
			if wk == "wayhouse" or wk == "cairn":
				add_entry.call(str(WC["key"]), str(WC.get("name", "")), WC["at"] as Vector2, 3, wk, false, 140.0)

	# 10. All Bandit / Outlaw HQs & Sub-Camps (hidden in Party Mode until discovered!)
	for bc_v: Variant in all_bandit_camps():
		var bc: Dictionary = bc_v
		add_entry.call(str(bc["id"]), str(bc["name"]), bc["p"] as Vector2, 2 if bool(bc["is_hq"]) else 3, "bandit_hq" if bool(bc["is_hq"]) else "bandit_camp", true, 80.0)

	return out
func _surface_y_scene(sx: float, sz: float) -> float:
	if region == null:
		return 0.0
	var gy := float(region.call("height_at", sx, sz))
	var L: Dictionary = region.call("lake_at", sx, sz, null, gy)
	if not L.is_empty():
		return maxf(gy, float(L.get("level", gy)))
	return gy


## the eye's place (scene x, z; y the rise kept) round `sa` at `back` metres: of eight bearings from VIEW_DIR, the one whose sight
## line clears the ground and water most (a village under a cliff is seen from the open side); VIEW_DIR wins ties, so the sun is behind
func _open_eye(sa: Vector3, gy_at: float, back: float, rise: float) -> Vector3:
	var best := Vector3.INF
	var best_c := -INF
	for i: int in 8:
		var d := VIEW_DIR.rotated(TAU * float(i) / 8.0)
		var e := Vector2(sa.x, sa.z) + d * back
		var sy_e := _surface_y_scene(e.x, e.y)
		var ey := maxf(sy_e + 30.0, gy_at + rise)
		var clear := INF
		for f: float in [0.25, 0.5, 0.75]:
			var q := Vector2(sa.x, sa.z) + d * back * f
			clear = minf(clear, lerpf(gy_at + sa.y, ey, f) - _surface_y_scene(q.x, q.y))
		clear -= 15.0 * float(mini(i, 8 - i))  # a slight preference for the sun behind the eye
		if clear > best_c:
			best_c = clear
			best = Vector3(e.x, rise, e.y)
	return best


## a view's eye and aim in the scene frame, heights absolute: [eye, at] (the drop-down's go_view and a shot job's "view")
func _view_points(pd: Dictionary) -> Array:
	var se: Vector3 = pd["scene_eye"]
	var sa: Vector3 = pd["scene_at"]
	if bool(pd.get("abs_y", false)):
		var min_eye_y := _surface_y_scene(se.x, se.z) + 12.0
		return [Vector3(se.x, maxf(se.y, min_eye_y), se.z), sa]
	var gy_at := _surface_y_scene(sa.x, sa.z)
	if pd.has("back"):
		se = _open_eye(sa, gy_at, float(pd["back"]), se.y)
	var gy_eye := _surface_y_scene(se.x, se.z)
	return [Vector3(se.x, maxf(gy_eye + 30.0, gy_at + se.y), se.z), Vector3(sa.x, gy_at + sa.y, sa.z)]


## a view from the drop-down: the origin to the eye (the local frame's nodes moving with it, as jump_to), the eye over the
## ground there and over the place, looking at it; the rings build over the next frames (no stall), the colliders at once
func go_view(pd: Dictionary) -> void:
	if region == null or not pd.has("scene_eye"):
		return
	var vp := _view_points(pd)
	var eye: Vector3 = vp[0]
	var at: Vector3 = vp[1]
	var gy_at := at.y - (pd["scene_at"] as Vector3).y
	var delta: Vector3 = region.call("rebase_to", eye.x, eye.z)
	walker.global_position += delta
	for n: Node3D in [flora_root, wall_root, people_root]:
		n.position += delta
	walk_mode = false
	_look_from(region.call("scene_to_local", eye), region.call("scene_to_local", at))
	region.call("collide_now", Vector3(at.x, gy_at, at.z))
	metrics["last_view"] = {"label": str(pd.get("label", "")), "eye": eye, "at": at}


## where nothing may be strewn and the ground lies level, in the anchor's frame: the settlements' own bakes, the town cuts, every station a
## builder ran in place (God's Hearth, Oidong and the High Rift, the Twins and the Catch, the dam: the drawn world's region has no sites, so
## its keep-outs are the boxes the stations register with the gate, xanadu/xa_site_gate.gd gate_box, each look's page box, grown 12 m for the
## builders' scatter past the box), and the towns' footprints
func keep_outs() -> Dictionary:
	var rects: Array = []
	for s_v: Variant in (region.get("sites") as Array):
		var sd: Dictionary = s_v
		var hf := float(sd["half"])
		rects.append(Rect2(float(sd["x"]) - hf, float(sd["z"]) - hf, hf * 2.0, hf * 2.0))
	for c_v: Variant in (region.get("town_cuts") as Array):
		rects.append((c_v as Dictionary)["box"])
	if longsong_mount != null:                  # (the monastery's own ground, laid into the region as a shape)
		rects.append(longsong_mount.call("scene_rect"))
	var stations := station_keep_rects(anchor)
	rects.append_array(stations)
	var discs: Array = []
	if flora != null:
		for t_v: Variant in (flora.get("towns_r") as Array):
			var t: Array = t_v
			discs.append([float(t[0]), float(t[1]), float(t[3])])
	return {"keep_rects": rects, "keep_discs": discs, "station_rects": stations.size()}


## the same for the ground at one's feet, which runs through a station's square and up to a town's own ground, and keeps off only what lies flat there
## (krator/near_ground.gd open_ground), and for the strewn rocks, of which only the loose stones lie in a station's square (its builder places its rock)
func near_keep_outs() -> Dictionary:
	var ko := keep_outs()
	if not drawn:
		return ko
	var rects: Array = ko["keep_rects"]
	var stations := rects.slice(rects.size() - int(ko["station_rects"]))
	ko["keep_rects"] = rects.slice(0, (region.get("sites") as Array).size())
	if longsong_mount != null:
		(ko["keep_rects"] as Array).append(longsong_mount.call("scene_rect"))
	return NearGround.open_ground(ko, stations, "res://data/xanadu-sphere/solids.json", region.get("off"), region.get("town_cuts"))


## THE BIOMES' RULES FOR WHAT GROWS AND LIES (krator/biome_lie.gd): where they draw the ground (--soils) the sward, the bushes, the trees
## and the loose rocks go by them too. Read-only, so the workers share the one. --no-rules-plants: each by the climate, as before
var _lie: RefCounted = null
func biome_lie() -> RefCounted:
	if _lie == null and metrics.has("biome_soils") and not OS.get_cmdline_user_args().has("--no-rules-plants"):
		_lie = BiomeLie.make(region.get("off"))
	return _lie


## keep-outs specifically for NearGround (--soils): instead of blanking out entire towns and 60 m outer collars via town_cuts / towns_r discs
## (which left a flat unshaded ring discontinuity around every city), NearGround runs continuously right into cities and holds flat only actual
## building footprints, streets/ways and plazas (pave_tiles_of). --flat-town-ground or --held-squares restores whole-cut town blanking.
func near_ground_keep_outs() -> Dictionary:
	if not drawn or OS.get_cmdline_user_args().has("--flat-town-ground") or OS.get_cmdline_user_args().has("--held-squares"):
		return near_keep_outs()
	var ko := keep_outs()
	var rects: Array = ko["keep_rects"]
	var stations := rects.slice(rects.size() - int(ko["station_rects"]))
	ko["keep_rects"] = rects.slice(0, (region.get("sites") as Array).size())
	if longsong_mount != null:
		(ko["keep_rects"] as Array).append(longsong_mount.call("scene_rect"))
	ko["keep_discs"] = []
	var out := NearGround.open_ground(ko, stations, "res://data/xanadu-sphere/solids.json", region.get("off"), [])
	var extra_polys: Array = []
	if citadel_mount != null:
		var cxf: Transform3D = citadel_mount.get("xf")
		var co := Vector2(cxf.origin.x, cxf.origin.z)
		for g: PackedVector2Array in CdPlace.grounds():
			for p: PackedVector2Array in Geometry2D.offset_polygon(g, 2.5):
				extra_polys.append([co, p])
	out["pave_bins"] = NearGround.pave_bins_of(settlement_grounds(), extra_polys)
	return out


## THE NEAR GROUND (krator/near_ground.gd): the land at a walker's feet with its lumps, its loose stones, their shade and its grass, out of
## the stations' solids and the cities' paved streets & building footprints. Only with the biomes' soils (--soils), and with something to draw with. --no-near-ground, --no-near-grass
func lay_near_ground() -> void:
	if near_ground != null or DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().has("--no-near-ground"):
		return
	near_ground = NearGround.new()
	near_ground.name = "NearGround"
	add_child(near_ground)
	var ko := near_ground_keep_outs()
	metrics["near_open_stations"] = [(ko.get("squares", []) as Array).size(), int(ko.get("station_rects", 0))]
	metrics["near_town_cuts"] = [(ko.get("cuts", []) as Array).size(), (ko["keep_rects"] as Array).size(), (ko["keep_discs"] as Array).size()]
	metrics["near_pave_tiles"] = (ko.get("pave_tiles", {}) as Dictionary).size()
	metrics["near_pave_bins"] = (ko.get("pave_bins", {}) as Dictionary).size()
	if not near_ground.setup(region, ko):
		near_ground.queue_free()
		near_ground = null


## the start (scene frame): --start=<town>|x,z, else just south of Erehwon's seat (its quay is 82 m north)
## the stations' boxes in the anchor's frame: every look under a site root (one level down) that registered a gate_box with
## xa_site_gate.gd, its box's corners through the root's and the look's transforms, as an axis-aligned Rect2 grown 12 m
static func station_keep_rects(anchor_node: Node3D) -> Array:
	var out: Array = []
	for root_n: Node in anchor_node.get_children():
		var root := root_n as Node3D
		if root == null:
			continue
		for c: Node in root.get_children():
			var look := c as Node3D
			if look == null or not look.has_meta("gate_box"):
				continue
			var b: Vector4 = look.get_meta("gate_box")
			var xf := root.transform * look.transform
			var r := Rect2()
			var first := true
			for q: Vector2 in [Vector2(b.x, b.y), Vector2(b.z, b.y), Vector2(b.z, b.w), Vector2(b.x, b.w)]:
				var w := xf * Vector3(q.x, 0.0, q.y)
				if first:
					r = Rect2(w.x, w.z, 0.0, 0.0)
					first = false
				else:
					r = r.expand(Vector2(w.x, w.z))
			out.append(r.grow(12.0))
	return out

func _start_point() -> Vector2:
	if not game.is_empty():
		if _game_at.is_empty():
			_game_at = XaPartyMode.game_spot(self, game)
		if not _game_at.is_empty():
			return _game_at["at"]
	if _cli_start != "":
		if _cli_start.contains(","):
			return Vector2(float(_cli_start.get_slice(",", 0)), float(_cli_start.get_slice(",", 1)))
		var r := town_record(_cli_start)
		if not r.is_empty():
			return Vector2(float(r["sx"]), float(r["sz"]) + 40.0)
	return Vector2(0.0, 60.0)


## the rings round a scene point built now (the main thread waits on the workers: the load, a jump)
## the rings round a point built before going on (the first view, a shot's jump). THE CHUNK CACHE (krator/eh_region_ground.gd
## cache_begin; krator/kbuild_cache.gd): a settle's chunks are read from disk when the ground's state, hashed as the settle starts
## (every carve and town cut laid so far), has been settled before, and written when built. KRATOR_XA_CACHE=0 off (headless: off
## unless =1)
func _settle_ground(at_scene: Vector3) -> void:
	var t0 := Time.get_ticks_msec()
	var at_local: Vector3 = region.call("scene_to_local", at_scene)
	var sys_args := OS.get_cmdline_args()
	var is_script_run := sys_args.has("--script") or sys_args.has("-s")
	var fast_settle := OS.get_cmdline_user_args().has("--fast-settle") or (
		DisplayServer.get_name() != "headless" and not is_script_run
		and _batch_jobs.is_empty() and _shot_path == ""
		and not OS.get_cmdline_user_args().has("--full-settle")
	)
	region.set("settling_blocking", true)
	region.set("settle_max_tile_lv", 0 if fast_settle else -1)
	region.set("_close_cache_when_settled", false)
	region.call("cache_begin", "xanadu-drawn" if drawn else "xanadu", [KBuildCacheEnv.args()])
	var timed_out := false
	while true:
		var prev_chunks := int((region.get("stats") as Dictionary).get("ground_chunks", 0))
		var prev_tasks := int(region.get("_tasks"))
		region.call("update_local", at_local)
		var done_settle := bool(region.call("is_near_settled", 0)) if fast_settle else bool(region.call("is_settled"))
		if done_settle:
			break
		if Time.get_ticks_msec() - t0 > 120000:
			push_warning("xanadu_open: the ground did not settle in 120 s")
			timed_out = true
			break
		if int(region.get("_tasks")) == prev_tasks and int((region.get("stats") as Dictionary).get("ground_chunks", 0)) == prev_chunks:
			OS.delay_msec(1)
	region.set("settle_max_tile_lv", -1)
	region.set("settling_blocking", false)
	if timed_out:
		region.call("_visibility")
	if fast_settle and not timed_out and not bool(region.call("is_settled")):
		region.set("_close_cache_when_settled", true)
	else:
		region.call("cache_end")
	metrics["chunk_cache"] = (region.get("chunk_cache_stats") as Dictionary).duplicate()
	metrics["fast_settle"] = fast_settle
	_settle_ms = Time.get_ticks_msec() - t0


func _apply_initial_view() -> void:
	if _cli_walk.x != INF:
		# --walk=x,z is in the scene frame here: the origin goes there first
		region.call("rebase_to", _cli_walk.x, _cli_walk.y)
		_cli_walk = Vector2(_cli_walk.x - (region.get("origin") as Vector2).x, _cli_walk.y - (region.get("origin") as Vector2).y)
	else:
		var o: Vector2 = region.get("origin") if region != null else Vector2.ZERO
		var st := _start_point()
		_cli_walk = Vector2(st.x - o.x, st.y - o.y)
	if not _game_at.is_empty():
		_cli_yaw = float(_game_at["yaw"])
	super._apply_initial_view()
	_setup_party()
	# Kick off or flush the spawn settlement (full living city + interiors for Erehwon!) before Frame 1 / shader warmup
	if drawn and _batch_jobs.is_empty() and cam != null and not _hold_all_towns:
		if erehwon_mount != null and bool(erehwon_mount.get("auto")):
			erehwon_mount.set("defer_detail", false)
			erehwon_mount.set("direct_attach_on_load", loading)
			erehwon_mount.call("update", cam.global_position)
		if not _erehwon_build_busy():
			_step_settlement_mounts(cam.global_position)
		var sys_a := OS.get_cmdline_args()
		var interactive_start := DisplayServer.get_name() != "headless" and not sys_a.has("--script") and not sys_a.has("-s") and _shot_path == ""
		if interactive_start:
			var t_fl := Time.get_ticks_msec()
			for m_fl: Variant in [erehwon_mount, lake_towns]:
				if m_fl != null and (m_fl as RefCounted).has_method("flush_exterior_stage"):
					var is_er_close: bool = (m_fl == erehwon_mount and float(erehwon_mount.call("distance_to", cam.global_position)) < 2600.0)
					var need_fl: bool = _mount_is_busy(m_fl as RefCounted) or (is_er_close and erehwon_mount.get("node") != null and not bool(erehwon_mount.get("city_interiors_ready")))
					if need_fl:
						var budget_fl := 35000 if is_er_close else 2500
						var rem := maxi(0, budget_fl - (Time.get_ticks_msec() - t_fl))
						(m_fl as RefCounted).call("flush_exterior_stage", rem)
			_snap_walker_above_erehwon_floor()
			if town_lods != null:
				town_lods.call("update", cam.global_position, 1.0, true)


func _snap_walker_above_erehwon_floor() -> void:
	if erehwon_mount == null or walker == null or cam == null:
		return
	var T: RefCounted = erehwon_mount.get("town")
	var nd: Node3D = erehwon_mount.get("node")
	if T == null or nd == null or not is_instance_valid(nd) or not nd.is_inside_tree():
		return
	var plans_v: Variant = T.get("rx_plans")
	if not (plans_v is Array):
		return
	var p_city := nd.global_transform.affine_inverse() * walker.global_position
	for pv: Variant in (plans_v as Array):
		var P: Dictionary = pv
		if str(P.get("special", "")) != "":
			continue
		var dx := p_city.x - float(P["x"])
		var dz := p_city.z - float(P["z"])
		var hw := float(P["w"]) * 0.5
		var hd := float(P["d"]) * 0.5
		if dx * dx + dz * dz > (hw + hd) * (hw + hd):
			continue
		var turn_inv := Basis(Vector3.UP, -float(P["ry"]))
		var lp := turn_inv * Vector3(dx, 0.0, dz)
		if absf(lp.x) <= hw - 0.15 and absf(lp.z) <= hd - 0.15:
			var want_y_city := float(P["y"])
			if bool(P.get("has_lower_street_room", false)):
				for r_v: Variant in (P.get("rooms", []) as Array):
					var R: Dictionary = r_v
					if bool(R.get("is_lower", false)):
						var bx: Array = R["box"]
						if lp.x >= float(bx[0]) and lp.x <= float(bx[3]) and lp.z >= float(bx[2]) and lp.z <= float(bx[5]):
							if absf(p_city.y - float(P["y_lower_world"])) < absf(p_city.y - want_y_city):
								want_y_city = float(P["y_lower_world"])
			var lift := (want_y_city + 0.05) - p_city.y
			if lift > 0.05 and lift < 6.5:
				walker.global_position.y += lift
				cam.global_position.y += lift
			break


## the ground under a local-frame point (every esper.gd caller passes local metres)
## THE MAP AND THE PINS (xanadu/xa_map_pins.gd): the host's minimap painted from the ground round the eye, and the owner's pins
## (double-click the ground; K the list), saved to openworld/xanadu-sphere/pins.json. --no-map leaves the map blank
var map_pins: Node = null


## PARTY MODE (xanadu/xa_party_mode.gd): F9, or the menus' Dev / Party switch; a game begun here (krator/kgame.gd: the
## caravaneer at Erehwon's caravanserai, the novice at Longsong) opens in it. --no-party leaves it out
const XaPartyMode := preload("res://xanadu/xa_party_mode.gd")
const KGame := preload("res://krator/kgame.gd")
var party_mode: Node3D = null
var game_mode: KGameMode = null
var game: Dictionary = {}
var _game_at: Dictionary = {}


var air_gauges: Control = null
## DEV NOTES (krator/dev_notes.gd): F1 saves a screenshot and a note with the view's pose and its repro command to
## <checkout>/notes/new/ (tools/notes_watch.py wakes a session on one). Repo runs only, or Krator.exe with --notes /
## KRATOR_NOTES=1; never headless. While its box is open the walker and the camera stand still
var dev_notes: CanvasLayer = null


func _setup_hud() -> void:
	super._setup_hud()
	if DevNotes.wanted(repo_root):
		dev_notes = DevNotes.new()
		dev_notes.call("setup", self, repo_root)
		add_child(dev_notes)
	var vl: Array = site_pois()
	metrics["views"] = vl.size()
	var vlabels: Array = []
	for pv_v: Variant in vl:
		vlabels.append(str((pv_v as Dictionary)["label"]))
	print("xanadu_open: %d views in the drop-down: %s" % [vl.size(), ", ".join(vlabels)])
	# THE AIR GAUGES (xanadu/xa_climate_hud.gd): the barometer, the air's temperature, the heat map on the ground (T)
	if region != null and host != null and host.get("ui") != null:
		air_gauges = preload("res://xanadu/xa_climate_hud.gd").new()
		air_gauges.call("setup", self, host.get("ui"))
		(host.get("ui") as KratorHostUI).register_shortcut(
			"xa_town_trade", "Settlement & Simulation", "Trade at Nearest Town Market", "B", KEY_B,
			func() -> void: open_nearest_town_trade()
		)
	if region == null or OS.get_cmdline_user_args().has("--no-map"):
		return
	map_pins = preload("res://xanadu/xa_map_pins.gd").new()
	map_pins.name = "MapPins"
	add_child(map_pins)
	map_pins.call("setup", self)


func _setup_party() -> void:
	if region == null or not metrics.get("ground_loaded", false) or OS.get_cmdline_user_args().has("--no-party"):
		return
	party_mode = XaPartyMode.new()
	add_child(party_mode)
	party_mode.call("setup", self)
	var dev: Array = [polity_hud]
	if host != null:
		dev.append(host.get("ui"))
	if map_pins != null:
		dev.append(map_pins.get("markers"))
	party_mode.call("attach_mode", dev, "dev")
	game_mode = party_mode.get("gm")
	if not game.is_empty():
		party_mode.call("start_game", game)
		game_mode.set_game(true)


## the whole drawn world on M (krator/region_map.gd finds this)
var _region_map_src: RefCounted = null


func region_map_source() -> RefCounted:
	if region == null or not metrics.get("ground_loaded", false):
		return null
	if _region_map_src == null:
		_region_map_src = preload("res://krator/region_map_ground.gd").of_region(self, region, "res://xanadu/xa_region_map.gd")
	return _region_map_src


func _unhandled_input(ev: InputEvent) -> void:
	if dev_notes != null and bool(dev_notes.get("is_open")):
		return
	if party_mode != null and bool(party_mode.call("active")):
		if bool(party_mode.call("handle_input", ev)):
			get_viewport().set_input_as_handled()
		return
	if weather_ctl != null and bool(weather_ctl.call("handle_input", ev)):
		get_viewport().set_input_as_handled()
		return
	if air_gauges != null and bool(air_gauges.call("handle_input", ev)):
		get_viewport().set_input_as_handled()
		return
	if map_pins != null and bool(map_pins.call("handle_input", ev)):
		get_viewport().set_input_as_handled()
		return
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var kc := (ev as InputEventKey).keycode
		if kc == KEY_B:
			if open_nearest_town_trade():
				get_viewport().set_input_as_handled()
				return
		elif kc == KEY_I:
			if try_toggle_living_world_bag():
				get_viewport().set_input_as_handled()
				return
		elif kc == KEY_E and walk_mode and cam != null:
			if try_interact_nearest_lift(cam.global_position, -cam.global_transform.basis.z):
				get_viewport().set_input_as_handled()
				return
		if kc == KEY_E and cam != null:
			if try_interact_or_read_at(cam.global_position, -cam.global_transform.basis.z):
				get_viewport().set_input_as_handled()
				return
	super._unhandled_input(ev)


func try_interact_nearest_lift(eye_world: Vector3, fwd_world: Vector3) -> bool:
	var best_lift: Node = null
	var best_d := 5.0
	for n: Node in get_tree().get_nodes_in_group("krator_cliff_lifts"):
		if n == null or not is_instance_valid(n) or not n.has_method("offer_interact"):
			continue
		var off: Dictionary = n.call("offer_interact", eye_world, fwd_world)
		if not off.is_empty() and float(off.get("dist", 99.0)) < best_d:
			best_d = float(off.get("dist", 99.0))
			best_lift = n
	if best_lift == null:
		return false
	var res: Dictionary = best_lift.call("try_interact", eye_world, fwd_world)
	if not bool(res.get("ok", false)):
		return false
	var msg := "%s — %s" % [str(res.get("title", "Lift")), str(res.get("body", ""))]
	if party_mode != null and bool(party_mode.call("active")) and party_mode.has_method("say"):
		party_mode.call("say", msg)
	elif host != null and host.has_method("toast"):
		host.call("toast", msg)
	elif has_method("show_toast"):
		call("show_toast", msg)
	else:
		print(msg)
	return true


func try_toggle_living_world_bag() -> bool:
	const RxLivingWorld := preload("res://royal_xanadu/rx_living_world.gd")
	return RxLivingWorld.try_toggle_bag_in_tree(get_tree())


func try_interact_living_world(eye_world: Vector3, fwd_world: Vector3) -> bool:
	const RxLivingWorld := preload("res://royal_xanadu/rx_living_world.gd")
	return RxLivingWorld.try_interact_any_in_tree(get_tree(), eye_world, fwd_world)


func try_interact_or_read_at(eye_world: Vector3, fwd_world: Vector3) -> bool:
	# If looking directly at an interactive chest, safe, stove, well, chair, or bed within 3.1 m, prioritize it unless an exterior shop sign is even closer!
	const RxLivingWorld := preload("res://royal_xanadu/rx_living_world.gd")
	const RxShopSigns := preload("res://royal_xanadu/rx_shop_signs.gd")
	var best_lw_d := 1e9
	for lw: Node in get_tree().get_nodes_in_group("krator_living_world"):
		if lw == null or not is_instance_valid(lw):
			continue
		if not (lw.get("_walk_seated") as Dictionary).is_empty():
			return bool(lw.call("stand_from_walk_seat"))
		var cand: Dictionary = lw.call("find_nearest_entry", eye_world, fwd_world, RxLivingWorld.REACH_M)
		if not cand.is_empty():
			best_lw_d = minf(best_lw_d, float(cand.get("dist", 99.0)))
	var best_sign_d := 1e9
	for sg: Node in get_tree().get_nodes_in_group("krator_readable_signs"):
		if sg == null or not is_instance_valid(sg) or not sg.has_method("find_nearest_sign"):
			continue
		var s_hit: Dictionary = sg.call("find_nearest_sign", eye_world, fwd_world, RxShopSigns.READ_MAX_DIST)
		if not s_hit.is_empty():
			var sp: Vector3 = s_hit.get("world_pos", sg.global_transform * (s_hit.get("local_pos", Vector3.ZERO) as Vector3)) as Vector3
			best_sign_d = minf(best_sign_d, eye_world.distance_to(sp) * 0.85)
	if best_lw_d <= best_sign_d and best_lw_d < 1e8:
		if try_interact_living_world(eye_world, fwd_world):
			return true
	return try_read_nearest_shop_sign(eye_world, fwd_world)


func try_read_nearest_shop_sign(eye_world: Vector3, fwd_world: Vector3) -> bool:
	const RxShopSigns := preload("res://royal_xanadu/rx_shop_signs.gd")
	var hit := RxShopSigns.try_read_any_in_tree(get_tree(), eye_world, fwd_world)
	if hit.is_empty():
		return false
	var msg := "« %s » — %s (%s)" % [str(hit.get("shop_name", "Shop")), str(hit.get("trade_title", "")), str(hit.get("motto", ""))]
	if party_mode != null and bool(party_mode.call("active")) and party_mode.has_method("say"):
		party_mode.call("say", msg)
	elif host != null and host.has_method("toast"):
		host.call("toast", msg)
	elif has_method("show_toast"):
		call("show_toast", msg)
	return true


var _open_trade_sim: Node = null


func _nearest_mounted_sim() -> Node:
	if cam == null:
		return sim
	var cp := cam.global_position
	var best: Node = null
	var bd := 6500.0
	for m_v: Variant in [erehwon_mount, pher_mount, caves_of_ice_mount, gihon_mount, qiblai_mount, lightwall_mount, thalaba_mount, tuatara_mount, komodo_mount]:
		if m_v == null:
			continue
		var m := m_v as RefCounted
		var s := m.get("sim") as Node
		if s == null or not is_instance_valid(s) or not s.has_method("shop_record"):
			continue
		var d := float(m.call("distance_to", cp))
		if d < bd:
			bd = d
			best = s
	if citadel_mount != null and citadel_mount.get("node") is Node:
		var cd_n := citadel_mount.get("node") as Node
		if is_instance_valid(cd_n) and bool(cd_n.get("stands")) and cd_n.get("sim") is Node:
			var cd_off := float(cd_n.call("off", cd_n.call("eye_at")))
			if cd_off <= 24.0:
				var cd_s := cd_n.get("sim") as Node
				if is_instance_valid(cd_s) and cd_s.has_method("shop_record"):
					return cd_s
	if strongbow != null and "inside" in strongbow and strongbow.get("inside") != null:
		var sbi := strongbow.get("inside") as Node
		if sbi != null and is_instance_valid(sbi) and str(sbi.get("active")) != "" and sbi.get("sim") is Node:
			var sbi_s := sbi.get("sim") as Node
			if is_instance_valid(sbi_s) and sbi_s.has_method("shop_record"):
				return sbi_s
	if strongbow != null and "sim" in strongbow:
		var sb_s := strongbow.get("sim") as Node
		if sb_s != null and is_instance_valid(sb_s) and sb_s.has_method("shop_record"):
			var d_sb := float(strongbow.call("distance_to", cp)) if strongbow.has_method("distance_to") else strongbow.global_position.distance_to(cp)
			if d_sb < bd:
				bd = d_sb
				best = sb_s
	if placed_sites_mount != null:
		for S_v: Variant in (placed_sites_mount.get("sites") as Array):
			var S: Dictionary = S_v
			var ps := S.get("sim") as Node
			var pnd := S.get("node") as Node3D
			if ps == null or not is_instance_valid(ps) or pnd == null or not is_instance_valid(pnd) or not ps.has_method("shop_record"):
				continue
			var d_p := pnd.global_position.distance_to(cp)
			if d_p < bd:
				bd = d_p
				best = ps
	for mv_m: Variant in [lower_villages_mount, upper_villages_mount, lake_towns, south_sites_mount]:
		if mv_m == null:
			continue
		var arr_k := "towns" if mv_m == lake_towns else ("sites" if mv_m == south_sites_mount else "villages")
		for E_v: Variant in ((mv_m as RefCounted).get(arr_k) as Array):
			var E: Dictionary = E_v
			var es := E.get("sim") as Node
			var end_nd := E.get("node") as Node3D
			if es == null or not is_instance_valid(es) or end_nd == null or not is_instance_valid(end_nd) or not es.has_method("shop_record"):
				continue
			var d_e := end_nd.global_position.distance_to(cp)
			if d_e < bd:
				bd = d_e
				best = es
	return best if best != null else sim


func open_nearest_town_trade(target_sim: Node = null) -> bool:
	var s := target_sim if target_sim != null and is_instance_valid(target_sim) else _nearest_mounted_sim()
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


func open_esper_trade() -> void:
	open_nearest_town_trade()


## the walk and fly step (esper.gd polls W A S D, E Q, Space, Shift): none while the note box is open, so typing a note
## moves neither the walker nor the camera
func _physics_process(dt: float) -> void:
	if dev_notes != null and bool(dev_notes.get("is_open")):
		return
	if party_mode != null and bool(party_mode.call("active")):
		return                                    # (the walker and the camera are the party's)
	if strongbow != null and walker != null:
		strongbow.call("let_through", walker)     # in a house in the hillside: the hill is not there
	super._physics_process(dt)


## the weather toggle over the cells' host _setup_life made (none with --no-life)
func _setup_weather_toggle() -> void:
	if wx == null:
		return
	wx_climate = XaWeatherClimate.new()
	wx_climate.call("load_data")
	var p := _site_px()
	weather_ctl = WeatherControl.make({"sky": sky, "cam": cam, "env": sky.env, "ui_parent": host.get("ui") if host != null else null,
		"wx": wx, "legacy_fx": weather_fx, "allow_off": false, "write_wet": false, "mode": weather_mode, "seed": int(p.x) * 10000 + int(p.y),
		"climate": {"axes": WX_AXES, "climate": {"cold": false}, "koppen": [], "source": "Lake Erehwon's basin (WX_AXES)"},
		"ground_fn": height_at, "frame_offset_fn": func() -> Vector2: return region.get("origin"),
		"climate_fn": _weather_climate_here, "follow_climate": _cli_weather_given})
	add_child(weather_ctl)
	metrics["weather_toggle"] = true


## the climate under the eye (xa_weather_climate.gd), {} off the bake
func _weather_climate_here() -> Dictionary:
	if wx_climate == null or not bool(wx_climate.get("ok")) or cam == null:
		return {}
	var cs: Vector3 = region.call("local_to_scene", cam.global_position)
	var gh: float = region.call("height_at", cs.x, cs.z)
	var st := float(air_gauges.get("site_temp")) if air_gauges != null else 26.9
	var sh := float(air_gauges.get("site_h")) if air_gauges != null else -512.0
	return wx_climate.call("climate_at", cs.x, cs.z, gh, st, sh)


## the host's coordinates panel: the eye in the scene and sphere frames (the camera's own are the rebased local frame's), the pin
func hud_line() -> String:
	return str(map_pins.call("hud_line")) if map_pins != null else ""


func height_at(x: float, z: float) -> float:
	if region == null or not metrics.get("ground_loaded", false):
		return -512.0
	if longsong_mount != null:
		var lh := float(longsong_mount.call("terrain_h", x, z))
		if not is_nan(lh):
			return lh
	return float(region.call("local_h", x, z))


## the floating origin: the eye 4 km from zero brings the origin to it; everything in the local frame moves by the delta
var _noise_o := Vector2(INF, INF)


func _rebase_locals() -> void:
	if party_mode != null and bool(party_mode.call("fighting")):
		return                                    # (not under a fight: its blows and fallen are in this frame)
	var eye: Vector3 = cam.global_position
	var delta: Vector3 = citadel_mount.call("hold_still", eye) if citadel_mount != null else Vector3.ZERO   # (its origin is brought to the citadel once, on the road there)
	if delta == Vector3.ZERO:
		delta = region.call("maybe_rebase", eye)
	if delta == Vector3.ZERO:
		return
	walker.global_position += delta
	cam.global_position += delta
	for n: Node3D in [flora_root, wall_root, people_root]:
		n.position += delta
	stats["rebases"] = region.get("rebases")


## the eye to a scene point at once (a test, a teleport): the origin goes there, the local frame's nodes move with it, the
## camera hangs `rise` m over the ground, and its rings and collision are built before this returns (settle = false: the rings
## build over the next frames, so a windowed run never stalls long enough for the OS to ghost its window). Returns the delta
func jump_to(scene_x: float, scene_z: float, rise: float = 150.0, settle: bool = true) -> Vector3:
	var delta: Vector3 = region.call("rebase_to", scene_x, scene_z)
	walker.global_position += delta
	for n: Node3D in [flora_root, wall_root, people_root]:
		n.position += delta
	var o: Vector2 = region.get("origin")
	var gy: float = region.call("height_at", scene_x, scene_z)
	cam.global_position = Vector3(scene_x - o.x, gy + rise, scene_z - o.y)
	if settle:
		_settle_ground(Vector3(scene_x, gy + rise, scene_z))
	region.call("collide_now", Vector3(scene_x, gy, scene_z))
	return delta


## the sphere's ground material: the X1 bake's climate and the valley's grass. One copy: the strip's shots
## (tests/xanadu_strip_shots.gd) take it too
static func ground_look(mat: ShaderMaterial, meta: Dictionary) -> void:
	mat.set_shader_parameter("ground_tint", Vector3(1.0, 1.0, 1.0))
	mat.set_shader_parameter("slope_soft", 2.0)
	mat.set_shader_parameter("slope_soft_far", 3.0)          # 6 on the far levels: no sawtooth stripe on their coarse triangles
	mat.set_shader_parameter("rock_triplanar", 1.0)
	# THE BEDS ON THE FACES (open terrain, 2026-12-08): the sphere's cliffs and the dam's cut walls drew as smooth pale planes,
	# corrugated by the heightfield's columns (the rock's 4.2 m grain mips flat from a few hundred metres); the beds the other
	# open sites take (Airuna, the Eastern Highlands, Guari, Oidong) on the faces only (the shader gates them by slope)
	mat.set_shader_parameter("strata_k", 1.0)
	mat.set_shader_parameter("strata_m", 9.0)
	# grass meets sand, scree and rock along the textures' own light and dark near the eye (es_ground's lum_blend; Sierra Water's
	# pebble blend, 2026-12-22). --no-lum-blend: the plain mix
	mat.set_shader_parameter("lum_blend_k", 0.0 if OS.get_cmdline_user_args().has("--no-lum-blend") else 1.0)
	var clim: Dictionary = meta.get("climate", {})
	if clim.is_empty():
		return
	mat.set_shader_parameter("climate_on", 1.0)
	mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 1150.0)))
	mat.set_shader_parameter("site_temp", float(clim.get("tm", 20.0)))
	mat.set_shader_parameter("site_h", float(meta.get("datum_m", -512.0)))
	var sn_line := float(clim.get("snowline_m", 99999.0))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--snow-line="): sn_line = float(a.substr(12))  # a test override: ground and plants together
	mat.set_shader_parameter("snow_line", sn_line)
	# the same line for the plants and the towns (lib/ksnow: snow on crowns, limbs and roofs above it; --no-snow: none)
	RenderingServer.global_shader_parameter_set("k_snow_line", 99999.0 if OS.get_cmdline_user_args().has("--no-snow") else sn_line)
	var sn_soft: Variant = mat.get_shader_parameter("snow_soft")
	RenderingServer.global_shader_parameter_set("k_snow_soft", float(sn_soft) if sn_soft != null else 140.0)
	# THE VALLEY'S GRASS (X1's look pass, 2026-12-04): the shader's cover is the puna's (gold and straw tussocks) and its
	# green waited for 1,000-2,400 mm, so a warm valley at 1,150 mm read sand-yellow. Here the cover is a lowland
	# sward's (green-gold, olive swales, brown soil, linear) and the green is full by 1,300 mm; no desert pavement
	mat.set_shader_parameter("puna_gold", Vector3(0.147, 0.235, 0.033))
	mat.set_shader_parameter("puna_straw", Vector3(0.26, 0.26, 0.05))
	mat.set_shader_parameter("puna_olive", Vector3(0.05, 0.095, 0.013))
	mat.set_shader_parameter("puna_soil", Vector3(0.073, 0.04, 0.02))
	mat.set_shader_parameter("green_rain", Vector2(500.0, 1300.0))
	mat.set_shader_parameter("green_k", 0.6)
	mat.set_shader_parameter("desert_variety", 0.2)
	# the desert where the climate is one (es_ground.gdshader desert_arid: the Bowl's, the Catch's and the SE wall's dry floors,
	# under 420 mm of rain, take the pavement, drifts and rust by 160 mm; the Vale keeps its 0.2). --no-desert-arid: off
	mat.set_shader_parameter("desert_arid", 0.0 if OS.get_cmdline_user_args().has("--no-desert-arid") else 1.0)
	# the lakes' beds silt and gravel under the clear water, not the meadow (es_ground.gdshader THE LAKES' BEDS: Gate Tarn's
	# shallow bed read as a green lawn). --no-bed-silt: off
	mat.set_shader_parameter("bed_silt", 0.0 if OS.get_cmdline_user_args().has("--no-bed-silt") else 1.0)
	# THE FAR FOREST and THE TREE LINE (the owner, 2026-12-07: "distant mountains look forested up to the tree-line instead of
	# bare"). The line is where the trees' growing season averages TREE_LINE_C (Koerner's global isotherm, 6.4 C); the sphere's
	# lowland climate has little season, so the season's mean is the year's: the site's mean (tm at the datum) carried up by the
	# lapse rate, about 2,640 m above sea level at Erehwon. The drawn bake's climate grid is not used: many of its cells hold no
	# data (they read -40 C) and the rest do not follow the height (xs01 treeline probe, 2026-12-07)
	mat.set_shader_parameter("tree_line", tree_line_m(meta))
	mat.set_shader_parameter("forest_far", 1.0)
	mat.set_shader_parameter("forest_fade", Vector2(900.0, 1700.0) if OS.get_cmdline_user_args().has("--old-tree-lod") else Vector2(1600.0, 3250.0))
	mat.set_shader_parameter("woods_turn", 0.0 if OS.get_cmdline_user_args().has("--no-woods-turn") else 1.0)
	# the ground's pictures begin in a corner of their own every metre and a half, so near the eye they lie in no rows (es_ground.gdshader
	# near_detile). --no-near-detile: as they repeat
	mat.set_shader_parameter("near_detile", 0.0 if OS.get_cmdline_user_args().has("--no-near-detile") else 1.0)
	mat.set_shader_parameter("forest_low", Vector2(float(meta.get("datum_m", -512.0)), float(meta.get("datum_m", -512.0)) + 42.0))


const TREE_LINE_C := 6.4
const ABORA_CARVE_R := 1900.0         # Abora's gullies reach (from its centre, metres; fading out to 1.35 of it)


## the tree line in metres above sea level: where the site's mean temperature (the scale model's tm at the station's datum:
## Erehwon 26.9 C, its coldest month 19 C, so its season is the year), cooling by the model's lapse rate, reaches TREE_LINE_C.
## 99999 (no line) without a climate
static func tree_line_m(meta: Dictionary) -> float:
	var clim: Dictionary = meta.get("climate", {})
	if clim.is_empty() or not clim.has("tm"):
		return 99999.0
	var lapse := float(clim.get("lapse_c_per_km", 6.5)) / 1000.0
	return float(meta.get("datum_m", -512.0)) + (float(clim["tm"]) - TREE_LINE_C) / lapse



## Strongbow on the Oidong scarp's spur (xanadu/xa_strongbow_mount.gd), from the town table's pin, down the Great Cataract's way
func _mount_strongbow() -> void:
	_load_towns()
	for t_v: Variant in towns_table:
		var tr: Dictionary = t_v
		if str(tr.get("id", "")) != "sfgtxw10kr" or not tr.has("sx"):
			continue
		strongbow = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
		strongbow.name = "Strongbow"
		anchor.add_child(strongbow)
		var down: Variant = oidong_sites.get("lip_dir")
		var wall: Vector2 = (oidong_sites.get("land") as Dictionary).get("az", Vector2.ZERO)      # the line the table was brought out to
		if not bool(strongbow.call("site", region, Vector2(float(tr["sx"]), float(tr["sz"])), down if down != null else Vector2(-0.936, -0.352), wall)):
			push_warning("xanadu_open: Strongbow's pin finds no face down the scarp; not mounted")
			strongbow.queue_free()
			strongbow = null
			return
		(oidong_sites.get("face_keep_out") as Array).append(strongbow.get("bay"))
		metrics["strongbow"] = (strongbow.get("walk") as Dictionary).duplicate()
		print("xanadu_open: Strongbow sited: %s" % str(metrics["strongbow"]))
		return

## whether the far stations' builds wait for the eye (xa_site_gate.gd register_deferred): on with a renderer, off headless (the
## tests count every station's pieces at load); --defer-stations on, --no-defer-stations off
func defer_stations() -> bool:
	var a := OS.get_cmdline_user_args()
	if a.has("--no-defer-stations"):
		return false
	return a.has("--defer-stations") or DisplayServer.get_name() != "headless"


## the Twins', the Catch's and the SE expansion's station boxes in the scene frame
func _se_station_boxes() -> Array:
	var out: Array = []
	for root: Node3D in [twins_sites, bowl_se_sites]:
		if root == null:
			continue
		for F_v: Variant in (root.get("frames") as Dictionary).values():
			var F: Dictionary = F_v
			var b: Vector4 = F["box"]
			out.append(Rect2((F["origin"] as Vector2) + Vector2(b.x, b.y), Vector2(b.z - b.x, b.w - b.y)))
	return out


## the stations' distance gate, now (a shot's jump calls it before it counts frames; a deferred station is built here)
func gate_sites() -> void:
	if cam == null or anchor == null:
		return
	var p := anchor.to_local(cam.global_position)
	var built := 0
	for root: Node3D in [gh_sites, oh_sites, twins_sites, bowl_se_sites, west_sites]:
		if root != null and is_instance_valid(root):
			gate_stats[str(root.name)] = SiteGate.update(root, p)
			built += int(gate_stats[str(root.name)][3])
	if opal_sites != null and is_instance_valid(opal_sites):
		built += int(opal_sites.call("update_deferred", p))
	if oidong_sites != null and is_instance_valid(oidong_sites):
		built += int(oidong_sites.call("update_deferred", p))
	if built > 0:
		_ask_station_rock()
	gate_stats["Theodiga"] = XaDam.gate(anchor, cam.global_position)   # the levels and the town (the ruin stays)


## A STATION'S PLAIN BOULDERS ARE LEFT TO THE LAND'S SCANNED ROCK (krator/rocks/krock_asks.gd): of every station built by now, once each
func _ask_station_rock() -> void:
	if rocks == null or not rocks.call("takes_asks"):
		return
	var n := 0
	for root: Node3D in [gh_sites, oh_sites, twins_sites, bowl_se_sites, west_sites]:
		if root == null or not is_instance_valid(root):
			continue
		for look: Node in root.get_children():
			if look.has_meta("gate_box") and not look.has_meta("rock_asked") and not SiteGate.deferred(look as Node3D):
				look.set_meta("rock_asked", true)
				var rows := KRockAsks.take(look as Node3D, anchor)
				rocks.call("ask", rows)
				n += rows.size()
	metrics["station_rock"] = int(metrics.get("station_rock", 0)) + n


func _process(dt: float) -> void:
	if _quitting:
		return
	var batch_pins_cam := _batch_i >= 0 and _batch_i < _batch_jobs.size() and (_batch_jobs[_batch_i] as Dictionary).has("eye")
	if party_mode != null and bool(party_mode.call("active")) and not batch_pins_cam and not (dev_notes != null and bool(dev_notes.get("is_open"))):
		party_mode.call("frame", dt)
	if not perf_skip.has("super"):
		super._process(dt)
	if region == null or cam == null or not metrics.get("ground_loaded", false):
		return
	var u0 := Time.get_ticks_usec()
	if not perf_skip.has("rebase"):
		_rebase_locals()
	# the ground's noise fields keyed to the scene frame (es_ground.gdshader noise_off): set when the origin has moved
	var org: Vector2 = region.get("origin")
	if org != _noise_o:
		_noise_o = org
		(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("noise_off", org)
	# the way to the sun, world space (es_ground.gdshader sun_w): the far sward's bushes cast their shadows by it. Set only when the
	# sun has moved (a parameter set dirties the ground's material whatever its value)
	if sky != null and sky.get("sun") != null:
		var sw := (sky.get("sun") as DirectionalLight3D).global_transform.basis.z.normalized()
		if sw.dot(_sun_w) < SUN_W_EPS:
			_sun_w = sw
			(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("sun_w", sw)
	if rift_glow != null and sky != null:
		var at: Vector2 = flora.get("_centre") if flora != null else Vector2(INF, INF)
		rift_glow.step(float(sky.hour), Vector3(at.x, at.y, XA_FLORA_TREE_R) if at.x != INF else Vector3.ZERO, sky.env.fog_density if sky.env.fog_enabled else 0.0)
	if land_green != null:
		land_green.step(cam.global_position.x + org.x, cam.global_position.z + org.y, dt)
	# the stations' distance gate (xanadu/xa_site_gate.gd): each station's pieces shown only within a few km of it
	_gate_tick += 1
	if _gate_tick % 8 == 0 and not perf_skip.has("gate"):
		gate_sites()
	var u1 := Time.get_ticks_usec()
	if not perf_skip.has("region"):
		region.call("update_local", cam.global_position, walker.global_position if walk_mode and walker != null else Vector3(INF, 0.0, 0.0))
	if near_ground != null:
		near_ground.step(cam.global_position, walker.global_position if walk_mode and walker != null else Vector3(INF, 0.0, 0.0), dt)
		if grass != null:
			grass.set("near_elsewhere", near_ground.has_grass())      # one grass at the walker's feet, not two
			grass.set("near_by", near_ground if near_lawns else null)
		if flora != null and flora.get("wildflowers") != null:
			(flora.get("wildflowers") as Node3D).set("near", near_ground)      # (they stand on its lumps)
	var last: Dictionary = metrics.get_or_add("last_us", {})
	last["us_rebase"] = u1 - u0
	last["us_region"] = Time.get_ticks_usec() - u1
	if not perf_skip.has("air"):
		_update_air(dt)
	if not perf_skip.has("water"):
		_wind_water()
	# Theodiga's town on the east bench: mounted from the town table on a worker (xanadu/xa_theodiga_mount.gd)
	if not perf_skip.has("town"):
		XaDam.update_town(anchor, cam.global_position)
	if strongbow != null and bool(strongbow.get("auto")) and not perf_skip.has("strongbow"):
		strongbow.call("update", cam.global_position)
	if _hold_all_towns and not _mount_all_queue.is_empty():
		_step_mount_all_queue(2)
		if _batch_wait > 0 and _batch_wait < 45:
			_batch_wait = 45
	# the lake towns, Pher, Thalaba, Erehwon, Caves of Ice & South Sites: mounted on one worker task at a time so concurrent GLB parses never contend
	# (none while the shared city's packs are still parsing under the load: THE PREWARM, xs_lake_town_build.gd)
	var prewarm_busy := XsLakeTownBuild.prewarm_busy()
	if not prewarm_busy and not metrics.has("shared_city_prewarm") and not XsLakeTownBuild.prewarm_stats.is_empty():
		metrics["shared_city_prewarm"] = XsLakeTownBuild.prewarm_stats.duplicate()
		print("xanadu_open: the shared city's packs prewarmed ", metrics["shared_city_prewarm"])
	# Longsong's build shares the other towns' packs and caches: it starts when none of them is building, and they wait for it
	var ls_busy := longsong_mount != null and bool(longsong_mount.call("is_busy"))
	if ls_busy:
		longsong_mount.call("update", cam.global_position)
	# Serialize worker tasks across Erehwon City (living city + interiors -> landmarks -> sim) -> Citadel -> other settlements
	# so Erehwon's buildings & interiors are ALWAYS 100% solid and furnished first, and SnMats/CdMats never contend with Erehwon.
	if erehwon_mount != null and not _hold_all_towns:
		erehwon_mount.set("defer_detail", false)
		erehwon_mount.set("direct_attach_on_load", false)
		if bool(erehwon_mount.get("auto")) or bool(erehwon_mount.call("is_busy")) or erehwon_mount.get("node") != null:
			erehwon_mount.call("update", cam.global_position)
	if citadel_mount != null and not _hold_all_towns and not _erehwon_build_busy():
		if bool(citadel_mount.get("auto")) or bool(citadel_mount.call("is_busy")) or citadel_mount.get("node") != null:
			citadel_mount.call("update", cam.global_position)
	var er_worker_busy := erehwon_mount != null and int(erehwon_mount.get("_task")) >= 0
	var cd_worker_busy := citadel_mount != null and int(citadel_mount.get("_task")) >= 0
	if not _hold_all_towns and not prewarm_busy and not ls_busy and not er_worker_busy and not cd_worker_busy:
		_step_settlement_mounts(cam.global_position)
	if erehwon_mount != null:
		erehwon_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if pher_mount != null:
		pher_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if lake_towns != null:
		lake_towns.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if south_sites_mount != null:
		south_sites_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if caves_of_ice_mount != null:
		caves_of_ice_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if upper_villages_mount != null:
		upper_villages_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if gihon_mount != null:
		gihon_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if landing_mount != null:
		landing_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if qiblai_mount != null:
		qiblai_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if lightwall_mount != null:
		lightwall_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if strongbow != null:
		strongbow.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if tuatara_mount != null:
		tuatara_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if komodo_mount != null:
		komodo_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if lower_villages_mount != null:
		lower_villages_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if thalaba_mount != null:
		thalaba_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if longsong_mount != null:
		longsong_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position,
			KInteriorsLight.sun_up(sky.sun))
	if placed_sites_mount != null:
		placed_sites_mount.call("tick", dt, float(sky.day), float(sky.hour), cam.global_position)
	if twins_tubes_mount != null:
		twins_tubes_mount.call("update_lighting", sky, cam)
		if flora_root != null:
			flora_root.visible = not bool(twins_tubes_mount.call("is_deep_underground", cam.global_position))
	if town_lods != null:
		town_lods.call("update", cam.global_position, dt)
	if qiblai_mount != null:
		qiblai_mount.call("update_lod", cam.global_position, dt)
		var q_alt := 0.78
		var q_hr := 12.0
		if sky != null and sky.get("sun") != null:
			var sun_dir := (sky.get("sun") as DirectionalLight3D).global_transform.basis.z.normalized()
			q_alt = asin(clampf(sun_dir.y, -1.0, 1.0))
		if sky != null and sky.get("hour") != null:
			q_hr = float(sky.get("hour"))
		qiblai_mount.call("update_lights", q_alt, q_hr, float(Time.get_ticks_msec()) * 0.001, cam.global_position)
	if gihon_mount != null:
		gihon_mount.call("update_lod", cam.global_position, dt)
	if kirstabal_mount != null:
		kirstabal_mount.call("update_lod", cam.global_position, dt)
	if landing_mount != null:
		landing_mount.call("update_lod", cam.global_position, dt)
	if lower_villages_mount != null:
		lower_villages_mount.call("update_lod", cam.global_position, dt)
	if highways != null and not perf_skip.has("highways"):
		highways.update(region.call("local_to_scene", cam.global_position))
	if rocks != null and not perf_skip.has("rocks"):
		rocks.call("update", region.call("local_to_scene", cam.global_position),
			region.call("local_to_scene", walker.global_position) if walk_mode and walker != null else Vector3(INF, 0.0, 0.0))
	# a shot waits for the plants round its eye (the library reads on a worker that needs these frames: xa_flora.gd)
	if flora != null and _batch_wait > 0 and _batch_wait < 40 and bool(flora.call("stale")):
		_batch_wait = 40
	if _batch_wait > 0 and _batch_wait < 36 and _any_mounted_crowd_dressing():
		_batch_wait = 36
	if Engine.get_process_frames() % 30 == 0:
		for k: String in (region.get("stats") as Dictionary).keys():
			stats[k] = (region.get("stats") as Dictionary)[k]


func _any_mounted_crowd_dressing() -> bool:
	for m_v: Variant in [erehwon_mount, pher_mount, caves_of_ice_mount, gihon_mount, qiblai_mount, lightwall_mount, thalaba_mount, strongbow, tuatara_mount, komodo_mount]:
		if m_v == null:
			continue
		var cr := (m_v as Object).get("crowd") as Node3D
		if cr == null or not is_instance_valid(cr) or not cr.is_inside_tree():
			continue
		var specs: Variant = cr.get("spawn_specs")
		if specs is Array and int(cr.get("_spawn_cursor")) < (specs as Array).size():
			return true
		if int(cr.get("_wear_task")) >= 0:
			return true
	for mm_v: Variant in [lake_towns, south_sites_mount, lower_villages_mount, upper_villages_mount]:
		if mm_v != null and (mm_v as Object).has_method("any_crowd_dressing") and bool((mm_v as Object).call("any_crowd_dressing")):
			return true
	return false


## THE WIND ON THE WATER (01-FLORA-AIR-PLAN.md P3): the one wind (the Atmos autoload's wind_now, which the grass, the crowns and
## the bark already sway by) roughens the lakes in drifting patches, the still water's breakup (lib/water_breakup.gdshaderinc:
## stripes that come and go over bk_env_size m) on, its chop growing with the wind and drifting downwind: cat's paws, glassy
## between them in a calm. Every 15 frames over the lakes standing
const WATER_CHOP := Vector2(0.018, 0.035)   # the chop's amplitude at no wind, and what each unit of wind adds
const WATER_DRIFT := 0.35                   # m/s of the patches' drift a unit of wind
var _chop_key := Vector3.INF
var _chop_n := -1


func _wind_water() -> void:
	var A := get_node_or_null("/root/Atmos")
	if A == null or water_root == null or Engine.get_process_frames() % 15 != 0:
		return
	var w: Vector2 = A.call("wind_now")
	var amp := WATER_CHOP.x + WATER_CHOP.y * clampf(w.length(), 0.0, 3.0)
	# hundreds of lakes stand round the basin: a pass only when the wind has moved or a lake has streamed in or out
	var key := Vector3(amp, w.x, w.y)
	var nk := water_root.get_child_count()
	if nk == _chop_n and key.distance_to(_chop_key) < 0.01:
		return
	_chop_key = key
	_chop_n = nk
	for n: Node in water_root.find_children("*", "MeshInstance3D", true, false):
		var m := (n as MeshInstance3D).material_override as ShaderMaterial
		if m == null or m.shader == null or not m.shader.resource_path.ends_with("water_still.gdshader"):
			continue
		m.set_shader_parameter("bk_on", true)
		m.set_shader_parameter("shore", not OS.get_cmdline_user_args().has("--no-water-shore"))
		# the region's clear look (KWaterBake.clear_material) on any lake brought into its water since (the dam's reservoir)
		if region != null and region.get("water_clear") == true and m.get_shader_parameter("clear_look") != true:
			KWaterBake.clear_material(m, 2.0)
		m.set_shader_parameter("bk_amp", amp)
		# the Sierra pass's baked waves (KWaterBake.sierra_material) grow with the same wind: 0.74x at the default breeze
		m.set_shader_parameter("waves_gain", clampf(0.35 + 0.45 * w.length(), 0.3, 1.5))
		m.set_shader_parameter("bk_env_size", 60.0)
		m.set_shader_parameter("bk_drift", w * WATER_DRIFT)
	stats["water_chop"] = snappedf(amp, 0.001)


## the weather cells in the world's frame, the air's layers, the look's shafts: each frame, before the children's own
## (the cells' host reads its frame_offset in its _process). The dawn's mist lies on the lowest ground round the eye: the
## lake in the basin, else the ground under the eye
func _update_air(dt: float) -> void:
	if wx != null:
		wx.set("frame_offset", region.get("origin"))
	if air == null or sky == null:
		return
	var A := get_node_or_null("/root/Atmos")
	var W: Dictionary = A.get("W") if A != null else {}
	var wx_d: Dictionary = W if A != null and bool(A.get("weather_on")) else sky.weather
	var cp := cam.global_position
	var floor_y := height_at(cp.x, cp.z)
	var under := floor_y
	var cs: Vector3 = region.call("local_to_scene", cp)
	if _mist_lake_floor:
		if Vector2(cs.x, cs.z).length() < 30000.0:
			floor_y = minf(floor_y, LAKE_Y)
	else:
		# the mist lies on the floor of the valley round the eye (the lowest ground or water within 1.2 km), not on Lake
		# Erehwon's level everywhere in the basin: that left benches bare and filled any gorge reaching towards -520 m
		if not is_finite(_mist_floor) or Vector2(cs.x - _mist_floor_at.x, cs.z - _mist_floor_at.y).length() > 60.0:
			var f := KratorAir.floor_round(
				func(x: float, z: float) -> float: return float(region.call("height_at", x, z)),
				func(x: float, z: float) -> float:
					var Lw: Dictionary = region.call("lake_at", x, z)
					return NAN if Lw.is_empty() else float(Lw["level"]),
				cs)
			if is_finite(f):
				_mist_floor = f
				_mist_floor_at = Vector2(cs.x, cs.z)
		if is_finite(_mist_floor):
			floor_y = _mist_floor
	if xlook != null and look.has("mist"):
		var asp: Dictionary = air.get("spec")
		if mist_base < 0.0:
			mist_base = float(look["mist"])
		asp["mist"] = xlook.call("mist_at", float(sky.hour), mist_base)
	air.call("update", sky.env, sky.sun, sky.state, float(sky.hour), wx_d, null, cp, dt, floor_y)
	if xlook != null:
		# the eye's height over what is under it (the lake's water where there is a lake)
		var L: Dictionary = region.call("lake_at", cs.x, cs.z)
		if not L.is_empty():
			under = maxf(under, float(L["level"]))
		xlook.call("frame", sky, cp.y - under)


## a shot job's points are in the scene frame (or name a town): the origin moves there first, the ground round it is built
## before the frames are counted
func _next_batch_job() -> void:
	var nxt := _batch_i + 1
	if region != null and nxt < _batch_jobs.size():
		var j: Dictionary = (_batch_jobs[nxt] as Dictionary).duplicate(true)
		# "dam_frame": true: eye, at and walk_pos in Theodiga's dam frame (metres from the dam's foot at its axis, +z down the
		# Alph: settlements/theodiga/world, its levels and its town), turned into the scene frame (the anchor's frame is the scene's)
		var dw: Node3D = anchor.get_node_or_null("TheodigaDam") if anchor != null else null
		if bool(j.get("dam_frame", false)) and dw != null:
			var dx := Transform3D(Basis(Vector3.UP, dw.rotation.y), dw.position)
			for key: String in ["eye", "at"]:
				if j.has(key):
					var q: Array = j[key]
					var s3: Vector3 = dx * Vector3(float(q[0]), float(q[1]), float(q[2]))
					j[key] = [s3.x, s3.y, s3.z]
			if j.has("walk_pos"):
				var w2: Array = j["walk_pos"]
				var s2: Vector3 = dx * Vector3(float(w2[0]), 0.0, float(w2[1]))
				j["walk_pos"] = [s2.x, s2.z]
			# a shot's jump: the town and levels built at once on the main thread (the mount's worker is for the camera's approach)
			XaDam.ensure_levels(anchor)
			if dw.has_meta("town_mount"):
				(dw.get_meta("town_mount") as RefCounted).call("mount_now")
		# "sb_frame": true: eye and at in Strongbow's own frame (xanadu/xa_strongbow_mount.gd: its foot at y 760, the cliff toward
		# -z), turned into the scene frame; the arcology built at once for the shot (the mount's worker is for the approach)
		if bool(j.get("sb_frame", false)) and strongbow != null:
			for key: String in ["eye", "at"]:
				if j.has(key):
					var q: Array = j[key]
					var s3: Vector3 = strongbow.transform * Vector3(float(q[0]), float(q[1]), float(q[2]))
					j[key] = [s3.x, s3.y, s3.z]
			if strongbow.is_inside_tree():
				strongbow.call("mount_now")
		# "lw_frame": true: eye and at in Lāitwāl's frame (xanadu/xa_lightwall_mount.gd: origin at shifted bench seat)
		if bool(j.get("lw_frame", false)) and lightwall_mount != null:
			var lwx: Transform3D = lightwall_mount.get("xf")
			for key: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key):
					var q: Array = j[key]
					var agl_lw: bool = key.ends_with("_agl")
					var s3: Vector3 = lwx * Vector3(float(q[0]), 0.0 if agl_lw else float(q[1]), float(q[2]))
					j[key] = [s3.x, float(q[1]) if agl_lw else s3.y, s3.z]
			if j.has("walk_pos"):
				var wlw2: Array = j["walk_pos"]
				var slw2: Vector3 = lwx * Vector3(float(wlw2[0]), 0.0, float(wlw2[1]))
				j["walk_pos"] = [slw2.x, slw2.z]
			lightwall_mount.call("mount_now")
		if bool(j.get("tuatara_frame", false)) and tuatara_mount != null:
			var tux: Transform3D = tuatara_mount.get("xf")
			for key_tu: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_tu):
					var qtu: Array = j[key_tu]
					var agl_tu: bool = key_tu.ends_with("_agl")
					var stu3: Vector3 = tux * Vector3(float(qtu[0]), 0.0 if agl_tu else float(qtu[1]), float(qtu[2]))
					j[key_tu] = [stu3.x, float(qtu[1]) if agl_tu else stu3.y, stu3.z]
			if j.has("walk_pos"):
				var wtu2: Array = j["walk_pos"]
				var stu2: Vector3 = tux * Vector3(float(wtu2[0]), 0.0, float(wtu2[1]))
				j["walk_pos"] = [stu2.x, stu2.z]
			tuatara_mount.call("mount_now")
		if bool(j.get("komodo_frame", false)) and komodo_mount != null:
			var kmx: Transform3D = komodo_mount.get("xf")
			for key_km: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_km):
					var qkm: Array = j[key_km]
					var agl_km: bool = key_km.ends_with("_agl")
					var skm3: Vector3 = kmx * Vector3(float(qkm[0]), 0.0 if agl_km else float(qkm[1]), float(qkm[2]))
					j[key_km] = [skm3.x, float(qkm[1]) if agl_km else skm3.y, skm3.z]
			if j.has("walk_pos"):
				var wkm2: Array = j["walk_pos"]
				var skm2: Vector3 = kmx * Vector3(float(wkm2[0]), 0.0, float(wkm2[1]))
				j["walk_pos"] = [skm2.x, skm2.z]
			komodo_mount.call("mount_now")
		# "oh_frame": "<biome>/<station>": eye and at in that station's page frame (xanadu/xa_oh_sites.gd: the station's own
		# builder's metres and heights; the testbed manifest's views), turned into the scene frame by the station node's transform
		if j.has("oh_frame") and oh_sites != null:
			var lk: Node3D = (oh_sites.get("looks") as Dictionary).get(str(j["oh_frame"]))
			if lk != null:
				for key: String in ["eye", "at"]:
					if j.has(key):
						var q: Array = j[key]
						var s3: Vector3 = lk.transform * Vector3(float(q[0]), float(q[1]), float(q[2]))
						j[key] = [s3.x, s3.y, s3.z]
				# "eye_agl" / "at_agl" in the page's x, z (metres over the drawn ground kept)
				for key2: String in ["eye_agl", "at_agl"]:
					if j.has(key2):
						var q2: Array = j[key2]
						var s4: Vector3 = lk.transform * Vector3(float(q2[0]), 0.0, float(q2[2]))
						j[key2] = [s4.x, float(q2[1]), s4.z]
		# "lake_town": "<key>": eye, at and walk_pos in that lake town's frame (towns.json's, xanadu_lake_town.gd's: the lake toward
		# -z, its heights absolute), turned into the scene frame by its mount (xsphere/xs_lake_towns_mount.gd)
		if bool(j.get("pher_frame", false)) and pher_mount != null:
			var px: Transform3D = pher_mount.get("xf")
			for key_p: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_p):
					var qp: Array = j[key_p]
					var agl_p: bool = key_p.ends_with("_agl")
					var sp3: Vector3 = px * Vector3(float(qp[0]), 0.0 if agl_p else float(qp[1]), float(qp[2]))
					j[key_p] = [sp3.x, float(qp[1]) if agl_p else sp3.y, sp3.z]
			if j.has("walk_pos"):
				var wp2: Array = j["walk_pos"]
				var sp2: Vector3 = px * Vector3(float(wp2[0]), 0.0, float(wp2[1]))
				j["walk_pos"] = [sp2.x, sp2.z]
			pher_mount.call("mount_now")
		if bool(j.get("thalaba_frame", false)) and thalaba_mount != null:
			var tx: Transform3D = thalaba_mount.get("xf")
			for key_t: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_t):
					var qt: Array = j[key_t]
					var agl_t: bool = key_t.ends_with("_agl")
					var st3: Vector3 = tx * Vector3(float(qt[0]), 0.0 if agl_t else float(qt[1]), float(qt[2]))
					j[key_t] = [st3.x, float(qt[1]) if agl_t else st3.y, st3.z]
			if j.has("walk_pos"):
				var wt2: Array = j["walk_pos"]
				var st2: Vector3 = tx * Vector3(float(wt2[0]), 0.0, float(wt2[1]))
				j["walk_pos"] = [st2.x, st2.z]
			thalaba_mount.call("mount_now")
		if bool(j.get("viridian_frame", false)) and viridian_mount != null:
			# "viridian_frame": true: eye, at and walk_pos in the estate's frame (metres from the pin, x east, z south, y over its datum)
			var vx: Transform3D = viridian_mount.get("xf")
			for key_v: String in ["eye", "at"]:
				if j.has(key_v):
					var qv: Array = j[key_v]
					var sv3: Vector3 = vx * Vector3(float(qv[0]), float(qv[1]), float(qv[2]))
					j[key_v] = [sv3.x, sv3.y, sv3.z]
			if j.has("walk_pos"):
				var wv2: Array = j["walk_pos"]
				var sv2: Vector3 = vx * Vector3(float(wv2[0]), 0.0, float(wv2[1]))
				j["walk_pos"] = [sv2.x, sv2.z]
			viridian_mount.call("mount_now")
		if bool(j.get("citadel_frame", false)) and citadel_mount != null:   # (eye and at in the citadel's plan, citadel/PLAN.md)
			for key_p: String in ["eye", "at"]:
				if j.has(key_p):
					var sp3: Vector3 = (citadel_mount.get("xf") as Transform3D) * Vector3(float(j[key_p][0]), float(j[key_p][1]), float(j[key_p][2]))
					j[key_p] = [sp3.x, sp3.y, sp3.z]
			citadel_mount.call("mount_now")
		if bool(j.get("erehwon_frame", false)) and erehwon_mount != null:
			var ex: Transform3D = erehwon_mount.get("xf")
			for key_e: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_e):
					var qe: Array = j[key_e]
					var agl_e: bool = key_e.ends_with("_agl")
					var se3: Vector3 = ex * Vector3(float(qe[0]), 0.0 if agl_e else float(qe[1]), float(qe[2]))
					j[key_e] = [se3.x, float(qe[1]) if agl_e else se3.y, se3.z]
			if j.has("walk_pos"):
				var we2: Array = j["walk_pos"]
				var se2: Vector3 = ex * Vector3(float(we2[0]), 0.0, float(we2[1]))
				j["walk_pos"] = [se2.x, se2.z]
			erehwon_mount.call("mount_now")
			if citadel_mount != null and bool(j.get("with_citadel", true)):
				citadel_mount.call("mount_now")
		if bool(j.get("longsong_frame", false)) and longsong_mount != null:
			# "longsong_frame": true: eye, at and walk_pos in the monastery's page frame (its interiors.json's metres)
			var lsx: Transform3D = longsong_mount.get("xf")
			for key_ls: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_ls):
					var qls: Array = j[key_ls]
					var agl: bool = key_ls.ends_with("_agl")
					var sls: Vector3 = lsx * Vector3(float(qls[0]), 0.0 if agl else float(qls[1]), float(qls[2]))
					j[key_ls] = [sls.x, float(qls[1]) if agl else sls.y, sls.z]
			if j.has("walk_pos"):
				var wls: Array = j["walk_pos"]
				var pls: Vector3 = lsx * Vector3(float(wls[0]), 0.0, float(wls[1]))
				j["walk_pos"] = [pls.x, pls.z]
			if not bool(j.get("longsong_far", false)):
				longsong_mount.call("mount_now")
		if bool(j.get("caves_of_ice_frame", false)) and caves_of_ice_mount != null:
			var cx: Transform3D = caves_of_ice_mount.get("xf")
			var c_datum := float(caves_of_ice_mount.get("datum_y"))
			for key_c: String in ["eye", "at"]:
				if j.has(key_c):
					var qc: Array = j[key_c]
					var sc3: Vector3 = cx * Vector3(float(qc[0]), c_datum + float(qc[1]), float(qc[2]))
					j[key_c] = [sc3.x, sc3.y, sc3.z]
			if j.has("walk_pos"):
				var wc2: Array = j["walk_pos"]
				var sc2: Vector3 = cx * Vector3(float(wc2[0]), 0.0, float(wc2[1]))
				j["walk_pos"] = [sc2.x, sc2.z]
			caves_of_ice_mount.call("mount_now")
		if bool(j.get("qiblai_frame", false)) and qiblai_mount != null:
			var qx: Transform3D = qiblai_mount.get("xf")
			for key_q: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_q):
					var qq: Array = j[key_q]
					var sq3: Vector3 = qx * Vector3(float(qq[0]), 0.0 if key_q.ends_with("_agl") else float(qq[1]), float(qq[2]))
					j[key_q] = [sq3.x, float(qq[1]) if key_q.ends_with("_agl") else sq3.y, sq3.z]
			if j.has("walk_pos"):
				var wq2: Array = j["walk_pos"]
				var sq2: Vector3 = qx * Vector3(float(wq2[0]), 0.0, float(wq2[1]))
				j["walk_pos"] = [sq2.x, sq2.z]
			qiblai_mount.call("mount_now")
		if bool(j.get("gihon_frame", false)) and gihon_mount != null:
			var gx: Transform3D = gihon_mount.get("xf")
			for key_g: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_g):
					var qg: Array = j[key_g]
					var sg3: Vector3 = gx * Vector3(float(qg[0]), 0.0 if key_g.ends_with("_agl") else float(qg[1]), float(qg[2]))
					j[key_g] = [sg3.x, float(qg[1]) if key_g.ends_with("_agl") else sg3.y, sg3.z]
			if j.has("walk_pos"):
				var wg2: Array = j["walk_pos"]
				var sg2: Vector3 = gx * Vector3(float(wg2[0]), 0.0, float(wg2[1]))
				j["walk_pos"] = [sg2.x, sg2.z]
			gihon_mount.call("mount_now")
		if bool(j.get("kirstabal_frame", false)) and kirstabal_mount != null:
			var kx: Transform3D = kirstabal_mount.get("xf")
			for key_k: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_k):
					var qk: Array = j[key_k]
					var sk3: Vector3 = kx * Vector3(float(qk[0]), 0.0 if key_k.ends_with("_agl") else float(qk[1]), float(qk[2]))
					j[key_k] = [sk3.x, float(qk[1]) if key_k.ends_with("_agl") else sk3.y, sk3.z]
			if j.has("walk_pos"):
				var wk2: Array = j["walk_pos"]
				var sk2: Vector3 = kx * Vector3(float(wk2[0]), 0.0, float(wk2[1]))
				j["walk_pos"] = [sk2.x, sk2.z]
			kirstabal_mount.call("mount_now")
		if bool(j.get("landing_frame", false)) and landing_mount != null:
			var ldx: Transform3D = landing_mount.get("xf")
			for key_l: String in ["eye", "at", "eye_agl", "at_agl"]:
				if j.has(key_l):
					var ql: Array = j[key_l]
					var sl3: Vector3 = ldx * Vector3(float(ql[0]), 0.0 if key_l.ends_with("_agl") else float(ql[1]), float(ql[2]))
					j[key_l] = [sl3.x, float(ql[1]) if key_l.ends_with("_agl") else sl3.y, sl3.z]
			if j.has("walk_pos"):
				var wl2: Array = j["walk_pos"]
				var sl2: Vector3 = ldx * Vector3(float(wl2[0]), 0.0, float(wl2[1]))
				j["walk_pos"] = [sl2.x, sl2.z]
			landing_mount.call("mount_now")
		if j.has("lower_village") and lower_villages_mount != null:
			var LV: Dictionary = lower_villages_mount.call("village_of", str(j["lower_village"]))
			if not LV.is_empty():
				var lvx: Transform3D = LV["xf"]
				for key_lv: String in ["eye", "at", "eye_agl", "at_agl"]:
					if j.has(key_lv):
						var qlv: Array = j[key_lv]
						var slv3: Vector3 = lvx * Vector3(float(qlv[0]), 0.0 if key_lv.ends_with("_agl") else float(qlv[1]), float(qlv[2]))
						j[key_lv] = [slv3.x, float(qlv[1]) if key_lv.ends_with("_agl") else slv3.y, slv3.z]
				if j.has("walk_pos"):
					var wlv2: Array = j["walk_pos"]
					var slv2: Vector3 = lvx * Vector3(float(wlv2[0]), 0.0, float(wlv2[1]))
					j["walk_pos"] = [slv2.x, slv2.z]
				lower_villages_mount.call("mount_now", str(LV["key"]))
		if j.has("upper_village") and upper_villages_mount != null:
			var UV: Dictionary = upper_villages_mount.call("village_of", str(j["upper_village"]))
			if not UV.is_empty():
				var uvx: Transform3D = UV["xf"]
				for key_uv: String in ["eye", "at", "eye_agl", "at_agl"]:
					if j.has(key_uv):
						var quv: Array = j[key_uv]
						var agl_uv: bool = key_uv.ends_with("_agl")
						var suv3: Vector3 = uvx * Vector3(float(quv[0]), 0.0 if agl_uv else float(quv[1]), float(quv[2]))
						j[key_uv] = [suv3.x, float(quv[1]) if agl_uv else suv3.y, suv3.z]
				if j.has("walk_pos"):
					var wuv2: Array = j["walk_pos"]
					var suv2: Vector3 = uvx * Vector3(float(wuv2[0]), 0.0, float(wuv2[1]))
					j["walk_pos"] = [suv2.x, suv2.z]
				upper_villages_mount.call("mount_now", str(UV["key"]))
		if j.has("south_site") and south_sites_mount != null:
			var SS: Dictionary = south_sites_mount.call("site_of", str(j["south_site"]))
			if not SS.is_empty():
				var sx_xf: Transform3D = SS["xf"]
				for key_s: String in ["eye", "at", "eye_agl", "at_agl"]:
					if j.has(key_s):
						var qs: Array = j[key_s]
						var agl_s: bool = key_s.ends_with("_agl")
						var ss3: Vector3 = sx_xf * Vector3(float(qs[0]), 0.0 if agl_s else float(qs[1]), float(qs[2]))
						j[key_s] = [ss3.x, float(qs[1]) if agl_s else ss3.y, ss3.z]
				if j.has("walk_pos"):
					var ws2: Array = j["walk_pos"]
					var ss2: Vector3 = sx_xf * Vector3(float(ws2[0]), 0.0, float(ws2[1]))
					j["walk_pos"] = [ss2.x, ss2.z]
				south_sites_mount.call("mount_now", str(SS["key"]))
		# "placed_site": "<key>": eye_agl, at_agl and walk_pos in that place's own frame (xa_placed_sites_mount.gd frame_of)
		if j.has("placed_site") and placed_sites_mount != null:
			var px_f: Transform3D = placed_sites_mount.call("frame_of", str(j["placed_site"]))
			if px_f.origin.is_finite():
				for key_p: String in ["eye", "at", "eye_agl", "at_agl"]:
					if j.has(key_p):
						var qp: Array = j[key_p]
						j[key_p] = [float(qp[0]) + px_f.origin.x, float(qp[1]) + (0.0 if key_p.ends_with("agl") else px_f.origin.y), float(qp[2]) + px_f.origin.z]
				if j.has("walk_pos"):
					j["walk_pos"] = [float((j["walk_pos"] as Array)[0]) + px_f.origin.x, float((j["walk_pos"] as Array)[1]) + px_f.origin.z]
				placed_sites_mount.call("mount_now", str(j["placed_site"]))
		if j.has("lake_town") and lake_towns != null:
			var LT: Dictionary = lake_towns.call("town_of", str(j["lake_town"]))
			if not LT.is_empty():
				var lx: Transform3D = LT["xf"]
				for key: String in ["eye", "at", "eye_agl", "at_agl"]:
					if j.has(key):
						var q: Array = j[key]
						var agl_lt: bool = key.ends_with("_agl")
						var s3: Vector3 = lx * Vector3(float(q[0]), 0.0 if agl_lt else float(q[1]), float(q[2]))
						j[key] = [s3.x, float(q[1]) if agl_lt else s3.y, s3.z]
				if j.has("walk_pos"):
					var w2: Array = j["walk_pos"]
					var s2: Vector3 = lx * Vector3(float(w2[0]), 0.0, float(w2[1]))
					j["walk_pos"] = [s2.x, s2.z]
				lake_towns.call("mount_now", str(LT["key"]))
		# "view": "<text>": the drop-down's view whose label holds that text (site_pois, the first, any case), as go_view frames it
		if j.has("view"):
			var want_v := _norm_place_search(str(j["view"]))
			for pv_v: Variant in site_pois():
				var pv: Dictionary = pv_v
				var lbl_s := str(pv["label"])
				if lbl_s.findn(str(j["view"])) >= 0 or _norm_place_search(lbl_s).contains(want_v):
					var vp := _view_points(pv)
					j["eye"] = [vp[0].x, vp[0].y, vp[0].z]
					j["at"] = [vp[1].x, vp[1].y, vp[1].z]
					j["view_label"] = lbl_s
					print("xanadu_open: shot view '%s' eye %s at %s" % [lbl_s, j["eye"], j["at"]])
					var g_aim: Vector3 = region.call("scene_to_local", vp[1])
					# Theodiga's town is built at once only for a dam-frame job (above): a view of it needs the same
					var thm: RefCounted = _theodiga_town_mount()
					for sm_m: Variant in [thm, qiblai_mount, gihon_mount, kirstabal_mount, landing_mount, erehwon_mount, pher_mount,
							thalaba_mount, caves_of_ice_mount, lightwall_mount, viridian_mount, tuatara_mount, komodo_mount]:
						if sm_m != null and float((sm_m as RefCounted).call("distance_to", g_aim)) < VIEW_DRAWN_R:
							(sm_m as RefCounted).call("mount_now")
					if longsong_mount != null and (longsong_mount.get("seat") as Vector2).distance_to(Vector2(vp[1].x, vp[1].z)) < VIEW_DRAWN_R:
						longsong_mount.call("mount_now")
					if strongbow != null and (strongbow.get("foot") as Vector2).distance_to(Vector2(vp[1].x, vp[1].z)) < VIEW_DRAWN_R * 2.0:
						strongbow.call("mount_now")
					if lower_villages_mount != null and float(lower_villages_mount.call("distance_to_nearest", g_aim)) < VIEW_DRAWN_R:
						for lv_v: Variant in (lower_villages_mount.get("villages") as Array):
							var lv_d: Dictionary = lv_v
							var lv_c: Vector3 = (lv_d["xf"] as Transform3D) * (lv_d["centre_local"] as Vector3)
							if Vector2(lv_c.x, lv_c.z).distance_to(Vector2(vp[1].x, vp[1].z)) < 1200.0:
								lower_villages_mount.call("mount_now", str(lv_d["key"]))
					if upper_villages_mount != null:
						for uv_v: Variant in (upper_villages_mount.get("villages") as Array):
							var uv_d: Dictionary = uv_v
							var uv_c: Vector3 = (uv_d["xf"] as Transform3D) * (uv_d["centre_local"] as Vector3)
							if Vector2(uv_c.x, uv_c.z).distance_to(Vector2(vp[1].x, vp[1].z)) < 1200.0:
								upper_villages_mount.call("mount_now", str(uv_d["key"]))
					if south_sites_mount != null and float(south_sites_mount.call("distance_to_nearest", g_aim)) < VIEW_DRAWN_R:
						south_sites_mount.call("mount_now", "", g_aim)
					if placed_sites_mount != null:
						placed_sites_mount.call("mount_now", "", g_aim)
					if bandit_camps_mount != null:
						bandit_camps_mount.call("mount_now", "", g_aim)
					if lake_towns != null:
						for lt_v: Variant in (lake_towns.get("towns") as Array):
							var lt_d: Dictionary = lt_v
							if (lt_d["pin"] as Vector2).distance_to(Vector2(vp[1].x, vp[1].z)) < 1000.0:
								lake_towns.call("mount_now", str(lt_d["key"]))
					break
			if not j.has("view_label"):
				print("xanadu_open: no view begins with '%s'" % str(j["view"]))
		if j.has("town"):
			var r := town_record(str(j["town"]))
			if not r.is_empty():
				var sx := float(r["sx"])
				var sz := float(r["sz"])
				var dx := float((j.get("town_off", [0, 220]) as Array)[0])
				var dz := float((j.get("town_off", [0, 220]) as Array)[1])
				if bool(j.get("walk", false)):
					j["walk_pos"] = [sx + dx, sz + dz]
				else:
					var gy: float = region.call("height_at", sx, sz)
					j["eye"] = [sx + dx, gy + float(j.get("rise", 160.0)), sz + dz]
					j["at"] = [sx, gy, sz]
		# "river": [id, fraction along, metres to its side, metres back up it, metres up]: a view down a drawn river from its bank
		# (its line as meandered, in the scene frame), the eye and the point looked at both over the ground there
		if j.has("river"):
			var rv: Array = j["river"]
			for S_v: Variant in (region.get("region_streams") as Array):
				var S: Dictionary = S_v
				var rp: Array = S["pts"]
				if str(S["id"]) != str(rv[0]) or rp.size() < 5:
					continue
				var k := clampi(int(float(rv[1]) * float(rp.size() - 1)), 2, rp.size() - 3)
				var P := Vector2(float(rp[k][0]), float(rp[k][1]))
				var dv := (Vector2(float(rp[k + 2][0]), float(rp[k + 2][1])) - Vector2(float(rp[k - 2][0]), float(rp[k - 2][1]))).normalized()
				var e2 := P + Vector2(-dv.y, dv.x) * float(rv[2]) - dv * float(rv[3])
				var a2 := P + dv * float(rv[3]) * 0.5
				j["eye_agl"] = [e2.x, float(rv[4]), e2.y]
				j["at_agl"] = [a2.x, 0.0, a2.y]
				break
		# "eye_agl" / "at_agl": [x, metres over the ground, z] (scene frame)
		for key0: String in ["eye", "at"]:
			if j.has(key0 + "_agl"):
				var pa: Array = j[key0 + "_agl"]
				j[key0] = [float(pa[0]), float(region.call("height_at", float(pa[0]), float(pa[2]))) + float(pa[1]), float(pa[2])]
		var c := Vector2.INF
		if j.has("walk_pos"):
			c = Vector2(float((j["walk_pos"] as Array)[0]), float((j["walk_pos"] as Array)[1]))
		elif j.has("eye"):
			c = Vector2(float((j["eye"] as Array)[0]), float((j["eye"] as Array)[2]))
		if c != Vector2.INF:
			var delta: Vector3 = region.call("rebase_to", c.x, c.y)
			for n: Node3D in [flora_root, wall_root, people_root]:
				n.position += delta
			var o: Vector2 = region.get("origin")
			if j.has("walk_pos"):
				j["walk_pos"] = [float((j["walk_pos"] as Array)[0]) - o.x, float((j["walk_pos"] as Array)[1]) - o.y]
			for key: String in ["eye", "at"]:
				if j.has(key):
					var p: Array = j[key]
					j[key] = [float(p[0]) - o.x, float(p[1]), float(p[2]) - o.y]
		_batch_jobs[nxt] = j
	super._next_batch_job()
	if region == null or _batch_i >= _batch_jobs.size():
		return
	# a shot with the chrome hidden hides the host's "restore UI" pill too (krator/host_ui.gd shows it whenever the chrome is off)
	var hui: Variant = host.get("ui") if host != null else null
	if hui != null and bool((_batch_jobs[_batch_i] as Dictionary).get("hide_ui", true)):
		((hui as Object).get("show_pill") as Control).visible = false
	var cp: Vector3 = region.call("local_to_scene", cam.global_position)
	gate_sites()
	_settle_ground(cp)
	# "rocks_frame": "<class>": the camera framed on the nearest planned rock of that class (krator/rocks; its audit shots),
	# "rocks_dist" m off on "rocks_yaw" (radians), "rocks_pitch" the rise per metre off; "rocks_min_r" the least radius
	var rj: Dictionary = _batch_jobs[_batch_i]
	if rocks != null and rj.has("rocks_frame"):
		rocks.call("plan_now", cp)
		var hit: Dictionary = rocks.call("nearest", str(rj["rocks_frame"]), cp, float(rj.get("rocks_min_r", 0.0)))
		if hit.is_empty():
			print("xanadu_open: rocks_frame finds no %s round %s" % [rj["rocks_frame"], cp])
		else:
			var o: Vector3 = (hit["xf"] as Transform3D).origin
			var d := float(rj.get("rocks_dist", maxf(float(hit["r"]) * 5.0, 10.0)))
			var yaw := float(rj.get("rocks_yaw", 0.7))
			var e := o + Vector3(cos(yaw), 0.0, sin(yaw)) * d
			e.y = maxf(float(region.call("height_at", e.x, e.z)) + 1.7, o.y + float(hit["h"]) * 0.5) + d * float(rj.get("rocks_pitch", 0.25))
			cam.global_position = region.call("scene_to_local", e)
			cam.look_at(region.call("scene_to_local", o + Vector3(0.0, float(hit["h"]) * 0.35, 0.0)))
			print("xanadu_open: rocks_frame %s at %s (r %.2f, %s), eye %s" % [rj["rocks_frame"], o, float(hit["r"]), hit["key"], e])
			cp = e
			_settle_ground(cp)
	# a shot's jump: the lake towns within their mount_r of the eye built at once (the worker is for the camera's approach)
	if bool((_batch_jobs[_batch_i] as Dictionary).get("mount_all_towns", false)) or _hold_all_towns:
		_hold_all_towns = true
		_mount_all_basin_towns()
	else:
		if lake_towns != null:
			lake_towns.call("mount_now", "", cam.global_position)
		if pher_mount != null and float(pher_mount.call("distance_to", cam.global_position)) < float(pher_mount.get("mount_r")):
			pher_mount.call("mount_now")
		if thalaba_mount != null and float(thalaba_mount.call("distance_to", cam.global_position)) < float(thalaba_mount.get("mount_r")):
			thalaba_mount.call("mount_now")
		if viridian_mount != null and float(viridian_mount.call("distance_to", cam.global_position)) < float(viridian_mount.get("mount_r")):
			viridian_mount.call("mount_now")
		if erehwon_mount != null and float(erehwon_mount.call("distance_to", cam.global_position)) < float(erehwon_mount.get("mount_r")):
			erehwon_mount.call("mount_now")
		if longsong_mount != null and float(longsong_mount.call("distance_to", cam.global_position)) < float(longsong_mount.get("mount_r")):
			longsong_mount.call("mount_now")
		var rj_cit: bool = bool((_batch_jobs[_batch_i] as Dictionary).get("citadel_frame", false))
		var er_up: bool = erehwon_mount != null and erehwon_mount.get("node") != null
		if citadel_mount != null and (rj_cit or er_up or float(citadel_mount.call("distance_to", cam.global_position)) < float(citadel_mount.call("near_r")) * 1.6):
			citadel_mount.call("mount_now")
		if caves_of_ice_mount != null and float(caves_of_ice_mount.call("distance_to", cam.global_position)) < float(caves_of_ice_mount.get("mount_r")):
			caves_of_ice_mount.call("mount_now")
		if south_sites_mount != null:
			south_sites_mount.call("mount_now", "", cam.global_position)
		if twins_tubes_mount != null:
			twins_tubes_mount.call("mount_now", "", cam.global_position)
		if qiblai_mount != null and float(qiblai_mount.call("distance_to", cam.global_position)) < float(qiblai_mount.get("mount_r")):
			qiblai_mount.call("mount_now")
		if gihon_mount != null and float(gihon_mount.call("distance_to", cam.global_position)) < float(gihon_mount.get("mount_r")):
			gihon_mount.call("mount_now")
		if kirstabal_mount != null and float(kirstabal_mount.call("distance_to", cam.global_position)) < float(kirstabal_mount.get("mount_r")):
			kirstabal_mount.call("mount_now")
		if landing_mount != null and float(landing_mount.call("distance_to", cam.global_position)) < float(landing_mount.get("mount_r")):
			landing_mount.call("mount_now")
		if lower_villages_mount != null:
			lower_villages_mount.call("mount_now", "", cam.global_position)
		if upper_villages_mount != null:
			upper_villages_mount.call("mount_now", "", cam.global_position)
		if placed_sites_mount != null:
			placed_sites_mount.call("mount_now", "", cam.global_position)
		if bandit_camps_mount != null:
			bandit_camps_mount.call("mount_now", "", cam.global_position)
		if strongbow != null and float(strongbow.call("distance_to", cam.global_position)) < float(strongbow.get("mount_r")):
			strongbow.call("mount_now")
	if town_lods != null:
		town_lods.call("update", cam.global_position, 1.0, true)
	if qiblai_mount != null:
		qiblai_mount.call("update_lod", cam.global_position, 1.0, true)
	if gihon_mount != null:
		gihon_mount.call("update_lod", cam.global_position, 1.0, true)
	if kirstabal_mount != null:
		kirstabal_mount.call("update_lod", cam.global_position, 1.0, true)
	if landing_mount != null:
		landing_mount.call("update_lod", cam.global_position, 1.0, true)
	if lower_villages_mount != null:
		lower_villages_mount.call("update_lod", cam.global_position, 1.0, true)
	if highways != null:
		highways.update(cp, true)
	if flora != null:
		# the plants round the new eye stand before the frames are counted
		flora.call("settle")
		flora.call("_request", flora.call("_eye"))
		flora.call("settle")
	# "flowers_frame": true: the camera moved to look across the nearest wildflower carpet's heart (the layer's cluster_points
	# round the eye), from "flowers_dist" m (5) at "flowers_eye" m over the ground (1.1): a flower close-up finds its flowers
	var fj: Dictionary = _batch_jobs[_batch_i]
	if flora != null and bool(fj.get("flowers_frame", false)):
		var wf: Node3D = flora.get("wildflowers")
		var cpts: PackedVector2Array = wf.get("cluster_points") if wf != null else PackedVector2Array()
		var best := Vector3.INF
		var bd := INF
		for q: Vector2 in cpts:
			var gp := wf.to_global(Vector3(q.x, 0.0, q.y))
			var dd := Vector2(gp.x - cam.global_position.x, gp.z - cam.global_position.z).length()
			if dd < bd and dd > 4.0:
				bd = dd
				best = gp
		if bd < INF:
			var fs: Vector3 = region.call("local_to_scene", best)
			var fdist := float(fj.get("flowers_dist", 5.0))
			var fdir := Vector2(cam.global_position.x - best.x, cam.global_position.z - best.z).normalized()
			var fe := Vector3(best.x + fdir.x * fdist, 0.0, best.z + fdir.y * fdist)
			var fes: Vector3 = region.call("local_to_scene", fe)
			fe.y = float(region.call("height_at", fes.x, fes.z)) + float(fj.get("flowers_eye", 1.1))
			cam.global_position = fe
			cam.look_at(Vector3(best.x, float(region.call("height_at", fs.x, fs.z)) + 0.35, best.z))
			flora.call("settle")
			flora.call("_request", flora.call("_eye"))
			flora.call("settle")
			print("xanadu_open: flowers_frame on a carpet at scene %.0f, %.0f (%.0f m off, %d carpets' points round the eye)" % [fs.x, fs.z, bd, cpts.size()])
		else:
			print("xanadu_open: flowers_frame finds no carpet round the eye (%d points)" % cpts.size())
	if west_rocks != null:
		var wr_at: Vector3 = region.call("local_to_scene", cam.global_position)
		west_rocks.call("settle_at", Vector2(wr_at.x, wr_at.z))
	if rocks != null:
		rocks.call("plan_now", region.call("local_to_scene", cam.global_position),
			region.call("local_to_scene", walker.global_position) if walk_mode else Vector3(INF, 0.0, 0.0))
	region.call("collide_now", region.call("local_to_scene", walker.global_position if walk_mode else cam.global_position))
	if walk_mode:
		_place_walker(walker.global_position.x, walker.global_position.z)
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	if grass != null:
		grass.call("rebuild_now", grass.call("_eye"))
	if bool((_batch_jobs[_batch_i] as Dictionary).get("open_nearest_door", false)):
		toggle_nearest_door(float((_batch_jobs[_batch_i] as Dictionary).get("open_door_range", 8.0)))
	_batch_wait = maxi(_batch_wait, 90)


## THE SHARED CITY (perf pass 2026-12-11; xsphere/xs_lake_town_build.gd set_shared_city): one KratorMultikitCity for every
## settlement mount, holding the union of all their lots' protos, so each kit pack is parsed and prepared once instead of
## once per mount (six copies of the ~2.5 GB of Xanadu packs paged a 16 GB machine down to 2 fps in Erehwon)
func _shared_city_lots() -> Array:
	var u: Array = []
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			u.append_array((((T_v as Dictionary)["town"]) as Dictionary).get("lots", []) as Array)
	if south_sites_mount != null:
		u.append_array(south_sites_mount.get("_all_proto_lots") as Array)
	if lower_villages_mount != null:
		u.append_array(lower_villages_mount.get("_all_proto_lots") as Array)
	if upper_villages_mount != null:
		u.append_array(upper_villages_mount.get("_all_proto_lots") as Array)
	for m_v: Variant in [pher_mount, thalaba_mount, caves_of_ice_mount, lightwall_mount, qiblai_mount, gihon_mount, kirstabal_mount, landing_mount]:
		if m_v == null:
			continue
		var ld: Dictionary = (m_v as RefCounted).get("laid")
		u.append_array(ld.get("lots", []) as Array)
		u.append_array(ld.get("garden_lots", []) as Array)
		var boats: Variant = ld.get("boats", [])
		if boats is Array:
			u.append_array(boats as Array)
		elif boats is Dictionary:
			for g_v: Variant in (boats as Dictionary).values():
				if g_v is Array:
					u.append_array(g_v as Array)
	return u


## THE DETAIL RADII (perf, 2026-12-13): the towns table's radii (lake towns 3.5 km, the city 9 km, the sites 6 km: the reach
## the party and the villages are cleared by) had every town in sight built whole, the lake seen from Mingal-Mejar's shore
## 7 lake towns and Erehwon at 46,000 draws (8 fps). Each settlement in the baked shells (xanadu/xa_town_lods.gd, one surface
## a town) is now built whole only within its DETAIL_R and dropped past DROP_K times that; the shell stands in beyond and
## crossfades as it goes. Each pack is still warmed where it was (warm_r, the old mount_r x its WARM_K), so a town reaches
## its detail radius with its kit parsed. --full-detail-radii keeps the table's radii
const DETAIL_R := {"lake": 900.0, "site": 1200.0, "erehwon": 1600.0, "lower_city": 1800.0, "lower_town": 1400.0}
const DETAIL_DROP_K := 1.45


func _narrow_detail_radii() -> void:
	var n := 0
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			var T: Dictionary = T_v
			var r := minf(float(T["mount_r"]), float(DETAIL_R["lake"]))
			T["warm_r"] = float(T["mount_r"]) * float(XsLakeTownsMount.WARM_K)
			T["mount_r"] = r
			T["drop_r"] = minf(float(T["drop_r"]), r * DETAIL_DROP_K)
			n += 1
	for pair: Array in [[erehwon_mount, "erehwon"], [pher_mount, "site"], [thalaba_mount, "site"], [caves_of_ice_mount, "site"], [lightwall_mount, "site"], [qiblai_mount, "lower_city"], [gihon_mount, "lower_city"], [kirstabal_mount, "lower_town"], [landing_mount, "lower_town"]]:
		var m: RefCounted = pair[0]
		if m == null:
			continue
		var r2 := minf(float(m.get("mount_r")), float(DETAIL_R[pair[1]]))
		m.set("warm_r", float(m.get("mount_r")) * float((m.get_script() as GDScript).get_script_constant_map().get("WARM_K", 2.0)))
		m.set("mount_r", r2)
		m.set("drop_r", minf(float(m.get("drop_r")), r2 * DETAIL_DROP_K))
		n += 1
	if south_sites_mount != null:
		var wk := float((south_sites_mount.get_script() as GDScript).get_script_constant_map().get("WARM_K", 2.0))
		for S_v: Variant in (south_sites_mount.get("sites") as Array):
			var S: Dictionary = S_v
			var r3 := minf(float(S["mount_r"]), float(DETAIL_R["site"]))
			S["warm_r"] = float(S["mount_r"]) * wk
			S["mount_r"] = r3
			S["drop_r"] = minf(float(S["drop_r"]), r3 * DETAIL_DROP_K)
			n += 1
	if citadel_mount != null and erehwon_mount != null:
		citadel_mount.set("mount_r", float(erehwon_mount.get("mount_r")))
		citadel_mount.set("drop_r", float(erehwon_mount.get("drop_r")))
	metrics["detail_radii"] = {"settlements": n, "r": DETAIL_R, "drop_k": DETAIL_DROP_K}


func _register_shared_city() -> void:
	if OS.get_cmdline_user_args().has("--no-shared-city"):
		XsLakeTownBuild.clear_shared_city()
		return
	var t0 := Time.get_ticks_msec()
	var lots := _shared_city_lots()
	var city := XsLakeTownBuild.set_shared_city(XsLakeTownBuild.kit_dir(), lots)
	metrics["shared_city"] = {"protos": city.only_protos.size(), "lots": lots.size(), "ms": Time.get_ticks_msec() - t0}
	# --town-prewarm: its packs parsed from now on a worker, under the rest of the load (THE PREWARM, xs_lake_town_build.gd).
	# Off by default: on a warm cache the parse beside the load took 217-277 s against the first mount's 144 s warm after it
	# (city done 305 s without, 338 s with; cold it saved 31 s of 374). Without it the first mount's warm parses, as before.
	if OS.get_cmdline_user_args().has("--town-prewarm"):
		metrics["shared_city"]["prewarm_kits"] = XsLakeTownBuild.prewarm_shared_city()


func _mount_all_basin_towns() -> void:
	if _all_towns_mounted or not _mount_all_queue.is_empty():
		return
	var t0 := Time.get_ticks_msec()
	var union_lots: Array = []
	if lake_towns != null:
		for U_v: Variant in (lake_towns.get("towns") as Array):
			union_lots.append_array((((U_v as Dictionary)["town"]) as Dictionary).get("lots", []) as Array)
	if south_sites_mount != null:
		union_lots.append_array(south_sites_mount.get("_all_proto_lots") as Array)
	if lightwall_mount != null:
		union_lots.append_array(lightwall_mount.get("_all_proto_lots") as Array)
	for m_laid: Variant in [pher_mount, thalaba_mount, caves_of_ice_mount]:
		if m_laid != null:
			var ld: Dictionary = (m_laid as RefCounted).get("laid")
			union_lots.append_array(ld.get("lots", []) as Array)
			union_lots.append_array(ld.get("garden_lots", []) as Array)
	var shared_city := XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), union_lots)
	shared_city.enable_lighting = false
	shared_city.enable_fixtures = false
	shared_city.birdseye_lightweight = true
	if erehwon_mount != null:
		erehwon_mount.set("auto", false)
	for m: Variant in [lake_towns, south_sites_mount, lightwall_mount, pher_mount, thalaba_mount, caves_of_ice_mount]:
		if m != null:
			(m as RefCounted).set("auto", false)
			(m as RefCounted).set("_city", shared_city)
	if erehwon_mount != null:
		_mount_all_queue.append(["erehwon", ""])
	if caves_of_ice_mount != null:
		_mount_all_queue.append(["caves_of_ice", ""])
	if pher_mount != null:
		_mount_all_queue.append(["pher", ""])
	if thalaba_mount != null:
		_mount_all_queue.append(["thalaba", ""])
	if lightwall_mount != null:
		_mount_all_queue.append(["lightwall", ""])
	if south_sites_mount != null:
		for S_v: Variant in (south_sites_mount.get("sites") as Array):
			_mount_all_queue.append(["south", str((S_v as Dictionary)["key"])])
	if qiblai_mount != null:
		_mount_all_queue.append(["qiblai", ""])
	if gihon_mount != null:
		_mount_all_queue.append(["gihon", ""])
	if kirstabal_mount != null:
		_mount_all_queue.append(["kirstabal", ""])
	if landing_mount != null:
		_mount_all_queue.append(["landing", ""])
	if lower_villages_mount != null:
		for LV_v: Variant in (lower_villages_mount.get("villages") as Array):
			_mount_all_queue.append(["lower_village", str((LV_v as Dictionary)["key"])])
	if upper_villages_mount != null:
		for UV_v: Variant in (upper_villages_mount.get("villages") as Array):
			_mount_all_queue.append(["upper_village", str((UV_v as Dictionary)["key"])])
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			_mount_all_queue.append(["lake", str((T_v as Dictionary)["key"])])
	metrics["mount_all_prep_ms"] = Time.get_ticks_msec() - t0


func _step_mount_all_queue(per_frame: int = 2) -> void:
	var n := 0
	while n < per_frame and not _mount_all_queue.is_empty():
		var item: Array = _mount_all_queue.pop_front()
		var kind := str(item[0])
		var k := str(item[1])
		match kind:
			"erehwon":
				if erehwon_mount != null:
					erehwon_mount.call("mount_now")
				if citadel_mount != null:
					citadel_mount.call("mount_now")
			"caves_of_ice":
				if caves_of_ice_mount != null:
					caves_of_ice_mount.call("mount_now")
			"pher":
				if pher_mount != null:
					pher_mount.call("mount_now")
			"thalaba":
				if thalaba_mount != null:
					thalaba_mount.call("mount_now")
			"lightwall":
				if lightwall_mount != null:
					lightwall_mount.call("mount_now")
			"tuatara":
				if tuatara_mount != null:
					tuatara_mount.call("mount_now")
			"komodo":
				if komodo_mount != null:
					komodo_mount.call("mount_now")
			"south":
				if south_sites_mount != null:
					south_sites_mount.call("mount_now", k)
			"qiblai":
				if qiblai_mount != null:
					qiblai_mount.call("mount_now")
			"gihon":
				if gihon_mount != null:
					gihon_mount.call("mount_now")
			"kirstabal":
				if kirstabal_mount != null:
					kirstabal_mount.call("mount_now")
			"landing":
				if landing_mount != null:
					landing_mount.call("mount_now")
			"lower_village":
				if lower_villages_mount != null:
					lower_villages_mount.call("mount_now", k)
			"upper_village":
				if upper_villages_mount != null:
					upper_villages_mount.call("mount_now", k)
			"lake":
				if lake_towns != null:
					lake_towns.call("mount_now", k)
		n += 1
	if _mount_all_queue.is_empty():
		for m2: Variant in [lake_towns, south_sites_mount, lightwall_mount, erehwon_mount, pher_mount, thalaba_mount, caves_of_ice_mount]:
			if m2 != null:
				(m2 as RefCounted).set("_city", null)
		_all_towns_mounted = true


func _hold_all_worker_shaders() -> void:
	var paths: Array = [
		"res://shaders/library.gdshader",
		"res://shaders/library_cutaway.gdshader",
		"res://shaders/library_cutout.gdshader",
		"res://shaders/library_interior.gdshader",
		"res://shaders/library_m1_array.gdshader",
		"res://shaders/library_twosided.gdshader",
		"res://shaders/window_interior_map.gdshader",
		"res://shaders/fountain_jet.gdshader",
		"res://shaders/road.gdshader",
		"res://shaders/foliage.gdshader",
		"res://shaders/bark.gdshader",
		"res://shaders/anim.gdshader",
		"res://shaders/anim_add.gdshader",
		"res://shaders/anim_phase.gdshader",
		"res://oidong/ov_flags.gdshader",
	]
	for dir_p: String in ["res://sanctum/shaders", "res://citadel/shaders", "res://bay_dome/shaders", "res://two_horns/shaders"]:
		var da := DirAccess.open(dir_p)
		if da == null:
			continue
		da.list_dir_begin()
		while true:
			var fn := da.get_next()
			if fn == "":
				break
			if not da.current_is_dir() and fn.ends_with(".gdshader"):
				paths.append(dir_p + "/" + fn)
		da.list_dir_end()
	KWorkers.hold(paths)


func _kick_spawn_settlement_early() -> void:
	var sys_a := OS.get_cmdline_args()
	if not drawn or DisplayServer.get_name() == "headless" or sys_a.has("--script") or sys_a.has("-s"):
		return
	if not _batch_jobs.is_empty() or _shot_path != "" or _hold_all_towns:
		return
	var st := _start_point()
	var gy := float(region.call("height_at", st.x, st.y))
	var start_global: Vector3 = anchor.global_transform * Vector3(st.x, gy + 2.0, st.y) if (anchor != null and anchor.is_inside_tree()) else Vector3(st.x, gy + 2.0, st.y)
	if erehwon_mount != null:
		erehwon_mount.set("defer_detail", false)
		erehwon_mount.set("direct_attach_on_load", loading)
		if bool(erehwon_mount.get("auto")):
			erehwon_mount.call("update", start_global)
	var er_busy := _erehwon_build_busy()
	if not er_busy:
		_step_settlement_mounts(start_global)


static func _mount_is_busy(m: RefCounted) -> bool:
	if m == null:
		return false
	if m.has_method("is_busy"):
		return bool(m.call("is_busy"))
	var t_v: Variant = m.get("_task")
	return t_v is int and int(t_v) >= 0


## Nearest-first settlement mount scheduler:
##   1. Any mount already building or staging continues its frame slice first.
##   2. Otherwise, settlements where the camera/PC is INSIDE `mount_r` run strictly ahead of distant `warm_r` prewarms,
##      ordered by distance to `cam_pos` so the town right around the player never waits behind 10-18 km kit prewarms.
func _mount_priority_score(m: RefCounted, cam_pos: Vector3) -> float:
	if m == null:
		return INF
	if m.has_method("distance_to"):
		var d := float(m.call("distance_to", cam_pos))
		var mr_v: Variant = m.get("mount_r")
		var mr := float(mr_v) if mr_v != null else 1400.0
		return d if d < mr else (100000.0 + d)
	if m.has_method("distance_to_nearest"):
		var dn := float(m.call("distance_to_nearest", cam_pos))
		var mrn_v: Variant = m.get("mount_r")
		var mrn := float(mrn_v) if mrn_v != null else 1650.0
		return dn if dn < mrn else (100000.0 + dn)
	for pair: Array in [["towns", "mount_r"], ["sites", "mount_r"], ["villages", "mount_r"]]:
		var arr_v: Variant = m.get(pair[0])
		if arr_v is Array:
			var best := INF
			for E_v: Variant in (arr_v as Array):
				var E: Dictionary = E_v
				if E.has("xf"):
					var origin_w: Vector3 = anchor.global_transform * ((E["xf"] as Transform3D).origin) if (anchor != null and anchor.is_inside_tree()) else (E["xf"] as Transform3D).origin
					var de := origin_w.distance_to(cam_pos)
					var emr := float(E.get(pair[1], 1000.0))
					var sc := de if de < emr else (100000.0 + de)
					if sc < best:
						best = sc
			return best
	return 50000.0


func _step_settlement_mounts(cam_pos: Vector3) -> void:
	var all_mounts: Array = [
		lake_towns, pher_mount, thalaba_mount, caves_of_ice_mount,
		south_sites_mount, lightwall_mount, qiblai_mount, gihon_mount, kirstabal_mount,
		landing_mount, lower_villages_mount, upper_villages_mount, viridian_mount,
		twins_tubes_mount, placed_sites_mount, bandit_camps_mount, longsong_mount,
		tuatara_mount, komodo_mount,
	]
	# Step any already-busy mount first; if one is busy, do not start a second heavy city worker simultaneously
	var any_busy := false
	for m_v: Variant in all_mounts:
		var m := m_v as RefCounted
		if m != null and _mount_is_busy(m):
			m.call("update", cam_pos)
			if _mount_is_busy(m):
				any_busy = true
	if any_busy:
		return
	var ranked: Array = []
	for m_v2: Variant in all_mounts:
		var m2 := m_v2 as RefCounted
		if m2 == null:
			continue
		if m2 in [viridian_mount, placed_sites_mount, bandit_camps_mount] and not bool(m2.get("auto")):
			continue
		ranked.append([_mount_priority_score(m2, cam_pos), m2])
	ranked.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for item: Array in ranked:
		var m3: RefCounted = item[1]
		m3.call("update", cam_pos)
		if _mount_is_busy(m3):
			break


func _is_city_root_node(n: Node3D) -> bool:
	return n.has_meta("door_rig") or n.has_meta("shadow_chunks") or n.has_meta("hlod_chunks") or n.has_meta("blind_interiors")


func _collect_city_roots_in(nd: Node3D, out: Array, ref_p: Vector3 = Vector3.INF) -> void:
	if nd == null or not is_instance_valid(nd):
		return
	for ch: Node in nd.get_children():
		if not (ch is Node3D):
			continue
		var ch3 := ch as Node3D
		if ref_p != Vector3.INF and (ch3.has_meta("furn_cells") or ch3.has_meta("blind_furn")):
			XaFurnish.update_cells(ch3, ref_p)
		if _is_city_root_node(ch3):
			out.append(ch3)
			continue
		for sub: Node in ch3.get_children():
			if not (sub is Node3D):
				continue
			var sub3 := sub as Node3D
			if ref_p != Vector3.INF and (sub3.has_meta("furn_cells") or sub3.has_meta("blind_furn")):
				XaFurnish.update_cells(sub3, ref_p)
			if _is_city_root_node(sub3):
				out.append(sub3)


func _active_city_roots() -> Array:
	var out: Array = []
	var ref_p: Vector3 = cam.global_position if cam != null else Vector3.INF
	for m: Variant in [erehwon_mount, caves_of_ice_mount, pher_mount, thalaba_mount, lightwall_mount, qiblai_mount, gihon_mount, kirstabal_mount, landing_mount, tuatara_mount, komodo_mount]:
		if m != null:
			var nd := (m as RefCounted).get("node") as Node3D
			if nd == null:
				var stg_m: Variant = (m as RefCounted).get("_stage")
				if stg_m is Dictionary and (stg_m as Dictionary).get("node") is Node3D:
					nd = (stg_m as Dictionary)["node"] as Node3D
			if nd != null and is_instance_valid(nd) and nd.is_inside_tree():
				_collect_city_roots_in(nd, out, ref_p)
	if lake_towns != null:
		var lt_stg: Variant = lake_towns.get("_stage")
		var lt_stg_nd: Node3D = (lt_stg as Dictionary).get("node") as Node3D if (lt_stg is Dictionary) else null
		for T_v: Variant in (lake_towns.get("towns") as Array):
			var nd_t := (T_v as Dictionary).get("node") as Node3D
			if nd_t != null and is_instance_valid(nd_t):
				_collect_city_roots_in(nd_t, out, ref_p)
		if lt_stg_nd != null and is_instance_valid(lt_stg_nd) and lt_stg_nd.is_inside_tree():
			_collect_city_roots_in(lt_stg_nd, out, ref_p)
	if south_sites_mount != null:
		for S_v: Variant in (south_sites_mount.get("sites") as Array):
			var nd_s := (S_v as Dictionary).get("node") as Node3D
			if nd_s != null and is_instance_valid(nd_s):
				_collect_city_roots_in(nd_s, out, ref_p)
	if lower_villages_mount != null:
		for LV_v: Variant in (lower_villages_mount.get("villages") as Array):
			var nd_lv := (LV_v as Dictionary).get("node") as Node3D
			if nd_lv != null and is_instance_valid(nd_lv):
				_collect_city_roots_in(nd_lv, out, ref_p)
	if upper_villages_mount != null:
		for UV_v: Variant in (upper_villages_mount.get("villages") as Array):
			var nd_uv := (UV_v as Dictionary).get("node") as Node3D
			if nd_uv != null and is_instance_valid(nd_uv):
				_collect_city_roots_in(nd_uv, out, ref_p)
	if placed_sites_mount != null:
		for P_v: Variant in (placed_sites_mount.get("sites") as Array):
			var nd_p := (P_v as Dictionary).get("node") as Node3D
			if nd_p != null and is_instance_valid(nd_p) and nd_p.visible:
				_collect_city_roots_in(nd_p, out, ref_p)
		for PC_v2: Variant in (placed_sites_mount.get("camps") as Array):
			var nd_pc := (PC_v2 as Dictionary).get("node") as Node3D
			if nd_pc != null and is_instance_valid(nd_pc) and nd_pc.visible:
				_collect_city_roots_in(nd_pc, out, ref_p)
		var es_sm: Variant = placed_sites_mount.get("sim")
		if es_sm is Node3D and is_instance_valid(es_sm):
			var rc_nd := (es_sm as Node3D).get_node_or_null("RaidCamp") as Node3D
			if rc_nd != null:
				_collect_city_roots_in(rc_nd, out, ref_p)
	if bandit_camps_mount != null:
		for BC_v2: Variant in (bandit_camps_mount.get("camps") as Array):
			var nd_bc := (BC_v2 as Dictionary).get("node") as Node3D
			if nd_bc != null and is_instance_valid(nd_bc) and nd_bc.visible:
				_collect_city_roots_in(nd_bc, out, ref_p)
	if anchor != null:
		var dw := anchor.get_node_or_null("TheodigaDam") as Node3D
		if dw != null and dw.has_meta("town_mount"):
			var tm := dw.get_meta("town_mount") as RefCounted
			if tm != null:
				var nd_d := tm.get("node") as Node3D
				if nd_d != null and is_instance_valid(nd_d):
					_collect_city_roots_in(nd_d, out, ref_p)
	return out


func _register_town_grass_paving(smp: RefCounted) -> void:
	if smp == null:
		return
	for G: Dictionary in settlement_grounds():
		smp.call("register_settlement_paving", G["xf"], G["lots"] as Array, G["ways"] as Array, G.get("pin", Vector2.INF))
	if twins_tubes_mount != null:
		twins_tubes_mount.call("register_grass_keeps", smp)
	if strongbow != null:
		strongbow.call("register_grass_keeps", smp)
	smp.call("rebuild_town_cores")


## every settlement on this land with the lots and the ways it was laid out by, as [{name, xf (its own frame to the scene's), lots, ways (a
## point: [x, z]), pin (a scene point, where it has one)}], known once the mounts are set up, built or not: what the sward keeps off (above),
## what a trail's bench leaves as it is (_bench_trails) and what a trail is laid round (tools/xanadu_trail_ground.gd)
func settlement_grounds() -> Array:
	var out: Array = []
	if lake_towns != null:
		for T_v: Variant in (lake_towns.get("towns") as Array):
			var T: Dictionary = T_v
			var t_d: Dictionary = T["town"]
			out.append({"name": str(T["key"]), "xf": T["xf"], "lots": t_d.get("lots", []), "ways": t_d.get("ways", []), "pin": T["pin"]})
	for nm: String in ["erehwon", "caves_of_ice", "pher", "thalaba", "lightwall", "qiblai", "gihon", "kirstabal", "landing", "tuatara", "komodo"]:
		var m := get(nm + "_mount") as RefCounted
		if m != null:
			var ld_raw: Variant = m.get("laid")
			if not (ld_raw is Dictionary):
				ld_raw = m.get("town_doc")
			var ld: Dictionary = ld_raw if ld_raw is Dictionary else {}
			var all_l: Array = (ld.get("all_lots", ld.get("lots", [])) as Array).duplicate()
			all_l.append_array(ld.get("garden_lots", []) as Array)
			out.append({"name": nm, "xf": m.get("xf"), "lots": all_l, "ways": ld.get("ways", [])})
	if south_sites_mount != null:
		for S_v: Variant in (south_sites_mount.get("sites") as Array):
			var S: Dictionary = S_v
			var ld_s: Dictionary = S["laid"]
			var all_ls: Array = (ld_s.get("lots", []) as Array).duplicate()
			all_ls.append_array(ld_s.get("garden_lots", []) as Array)
			out.append({"name": str(S["key"]), "xf": S["xf"], "lots": all_ls, "ways": ld_s.get("ways", []), "pin": S["pin"]})
	if lower_villages_mount != null:
		for V_v: Variant in (lower_villages_mount.get("villages") as Array):
			var V: Dictionary = V_v
			var ld_v: Dictionary = V["doc"]
			out.append({"name": str(V["key"]), "xf": V["xf"], "lots": ld_v.get("lots", []), "ways": ld_v.get("ways", [])})
	if upper_villages_mount != null:
		for UV_v: Variant in (upper_villages_mount.get("villages") as Array):
			var UV: Dictionary = UV_v
			var ld_uv: Dictionary = UV["doc"]
			out.append({"name": str(UV["key"]), "xf": UV["xf"], "lots": ld_uv.get("lots", []), "ways": ld_uv.get("ways", [])})
	# Theodiga's town (xanadu/xa_theodiga_mount.gd paving: its lots, ways, benches' streets, leat and cistern)
	var th_m := _theodiga_town_mount()
	if th_m != null:
		var P: Dictionary = th_m.call("paving")
		if not P.is_empty():
			out.append({"name": "theodiga", "xf": P["xf"], "lots": P["lots"], "ways": P["ways"]})
	# Misṭ-Gārḍan, its villages and its grange (xanadu/xa_viridian_mount.gd paving_sets)
	if viridian_mount != null:
		for VP_v: Variant in (viridian_mount.call("paving_sets") as Array):
			var VP: Dictionary = VP_v
			out.append({"name": "viridian", "xf": VP["xf"], "lots": VP["lots"], "ways": VP["ways"]})
	if longsong_mount != null:
		var LP: Dictionary = longsong_mount.call("paving")
		out.append({"name": "longsong", "xf": LP["xf"], "lots": LP["lots"], "ways": LP["ways"]})
	# Greater Xanadu's places built before (xanadu/xa_placed_sites_mount.gd paving_sets)
	if placed_sites_mount != null:
		for PP_v: Variant in (placed_sites_mount.call("paving_sets") as Array):
			var PP: Dictionary = PP_v
			out.append({"name": "placed", "xf": PP["xf"], "lots": PP["lots"], "ways": PP["ways"], "pin": PP["pin"]})
	if highways != null:
		var hw_ways := highways.paving_ways()
		if not hw_ways.is_empty():
			out.append({"name": "macro_highways", "xf": Transform3D.IDENTITY, "lots": [], "ways": hw_ways})
	return out


## Theodiga's town mount (xanadu/xa_dam.gd sets it on the dam's node), or null
func _theodiga_town_mount() -> RefCounted:
	var dw := anchor.get_node_or_null("TheodigaDam") as Node3D if anchor != null else null
	if dw != null and dw.has_meta("town_mount"):
		return dw.get_meta("town_mount") as RefCounted
	return null


func _under_ground_ok(p: Vector3) -> bool:
	if caves_of_ice_mount != null and caves_of_ice_mount.get("node") != null:
		if float(caves_of_ice_mount.call("distance_to", p)) < 450.0 and p.y > height_at(p.x, p.z) - 28.0:
			return true
	if twins_tubes_mount != null and bool(twins_tubes_mount.call("contains_point", p)):
		return true
	if strongbow != null and bool(strongbow.call("room_at", p)):
		return true
	if longsong_mount != null and bool(longsong_mount.call("contains_point", p)):
		return true
	if thalaba_mount != null and bool(thalaba_mount.call("contains_underground", p)):
		return true
	if qiblai_mount != null and bool(qiblai_mount.call("contains_underground", p)):
		return true
	if erehwon_mount != null and bool(erehwon_mount.call("contains_underground", p)):
		return true
	if pher_mount != null and bool(pher_mount.call("contains_underground", p)):
		return true
	if landing_mount != null and bool(landing_mount.call("contains_underground", p)):
		return true
	if gihon_mount != null and bool(gihon_mount.call("contains_underground", p)):
		return true
	if lake_towns != null and bool(lake_towns.call("contains_underground", p)):
		return true
	var th_ug := _theodiga_town_mount()
	if th_ug != null and bool(th_ug.call("contains_underground", p)):
		return true
	if walk_mode and walker != null and walker.is_on_floor() and p.y > height_at(p.x, p.z) - 8.5:
		return true
	return false


var _exit_drained := false
var _quitting := false


func _on_west_station_built(key: String, _look: Node3D) -> void:
	if not key.begins_with("rift:") or west_sites == null:
		return
	var rlib: Dictionary = west_sites.call("rift_library")
	if rlib.is_empty():
		return
	if flora != null:
		var lent: Variant = flora.call("lend_rift", rlib)
		if metrics.has("west_sites") and metrics["west_sites"] is Dictionary:
			(metrics["west_sites"] as Dictionary)["rift_flora"] = lent
	if rift_glow != null:
		var mats: Dictionary = rlib.get("mats", {})
		if mats.has("biolum_gill"):
			rift_glow.set("gill", mats.get("biolum_gill") as StandardMaterial3D)
		if mats.has("lantern_warm_pod"):
			rift_glow.set("lantern", mats.get("lantern_warm_pod") as StandardMaterial3D)


func _drain_untracked_scene_workers() -> void:
	if region != null:
		(region.get("_queue") as Array).clear()
		(region.get("_queue_wide") as Array).clear()
		var rt0 := Time.get_ticks_msec()
		while int(region.get("_tasks")) > 0 and Time.get_ticks_msec() - rt0 < 30000:
			region.call("_drain_results")
			RenderingServer.force_sync()
			OS.delay_usec(500)
	if flora != null and is_instance_valid(flora):
		for fk: String in ["_task", "_lib_task", "_oh_task"]:
			var ft: Variant = flora.get(fk)
			if ft is int and int(ft) >= 0:
				KWorkers.join(int(ft), "xa_flora " + fk)
				flora.set(fk, -1)
		var lh: Variant = flora.get("_lib_helper")
		if lh is Node and is_instance_valid(lh):
			(lh as Node).free()
			flora.set("_lib_helper", null)
	if grass != null and is_instance_valid(grass) and grass.has_method("_wait_all"):
		grass.call("_wait_all")
	if bushes != null and is_instance_valid(bushes):
		for bk: String in ["_task", "_far_task"]:
			var bt: Variant = bushes.get(bk)
			if bt is int and int(bt) >= 0:
				KWorkers.join(int(bt), "xa_bushes " + bk)
				bushes.set(bk, -1)


func _drain_workers_async(max_ms: int = 45000) -> void:
	_quitting = true
	for nd_v: Variant in [flora, grass, bushes]:
		if nd_v is Node and is_instance_valid(nd_v):
			(nd_v as Node).set_process(false)
	if region != null:
		(region.get("_queue") as Array).clear()
		(region.get("_queue_wide") as Array).clear()
	if citadel_mount != null:
		var drw: Variant = citadel_mount.get("_drawing")
		if drw is Object and is_instance_valid(drw):
			(drw as Object).set("aborted", true)
	KWorkers.request_cancel()
	var t0 := Time.get_ticks_msec()
	var mounts_list: Array = [erehwon_mount, citadel_mount, pher_mount, thalaba_mount, caves_of_ice_mount, lightwall_mount, qiblai_mount, gihon_mount, kirstabal_mount, landing_mount, south_sites_mount, lower_villages_mount, upper_villages_mount, lake_towns, twins_tubes_mount, longsong_mount, placed_sites_mount, bandit_camps_mount, tuatara_mount, komodo_mount, viridian_mount]
	while Time.get_ticks_msec() - t0 < max_ms:
		if region != null:
			region.call("_drain_results")
		var busy := KWorkers.has_running_tracked() or XsLakeTownBuild.prewarm_busy() or (region != null and int(region.get("_tasks")) > 0)
		if flora != null and is_instance_valid(flora):
			for fk: String in ["_task", "_lib_task", "_oh_task"]:
				var ft: Variant = flora.get(fk)
				if ft is int and int(ft) >= 0:
					if KWorkers.pump(int(ft)):
						KWorkers.join(int(ft), "xa_flora " + fk)
						flora.set(fk, -1)
					else:
						busy = true
			if int(flora.get("_lib_task")) < 0:
				var lh2: Variant = flora.get("_lib_helper")
				if lh2 is Node and is_instance_valid(lh2):
					(lh2 as Node).free()
					flora.set("_lib_helper", null)
		for m_v: Variant in mounts_list:
			if m_v == null:
				continue
			var tid: Variant = (m_v as Object).get("_task")
			if tid is int and int(tid) >= 0:
				if not KWorkers.pump(int(tid)):
					busy = true
		if not busy:
			break
		await get_tree().process_frame


func _drain_workers_on_exit() -> void:
	_quitting = true
	if _exit_drained:
		return
	_exit_drained = true
	if region != null and bool(region.get("_close_cache_when_settled")):
		region.set("_close_cache_when_settled", false)
		region.call("cache_end")
	for nd_v: Variant in [flora, grass, bushes]:
		if nd_v is Node and is_instance_valid(nd_v):
			(nd_v as Node).set_process(false)
	KWorkers.request_cancel()
	if citadel_mount != null:
		citadel_mount.call("shutdown")
		citadel_mount = null
	if erehwon_mount != null:
		erehwon_mount.call("shutdown")
	_drain_untracked_scene_workers()
	KWorkers.drain(120000)
	for m_v: Variant in [erehwon_mount, pher_mount, thalaba_mount, caves_of_ice_mount, lightwall_mount, qiblai_mount, gihon_mount, kirstabal_mount, landing_mount, south_sites_mount, lower_villages_mount, upper_villages_mount, lake_towns, twins_tubes_mount, longsong_mount, placed_sites_mount, tuatara_mount, komodo_mount, viridian_mount]:
		if m_v != null:
			var tid: Variant = (m_v as Object).get("_task")
			if tid is int and int(tid) >= 0:
				if KWorkers.join(int(tid), "settlement_mount", 30000):
					(m_v as Object).set("_task", -1)
	XsLakeTownBuild.clear_shared_city()
	KWorkers._held.clear()


func _exit_tree() -> void:
	_drain_workers_on_exit()
