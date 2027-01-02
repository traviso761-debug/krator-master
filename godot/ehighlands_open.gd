extends "res://guari.gd"
## THE EASTERN HIGHLANDS, OPEN (the owner, 2026-12-03: "it's extremely lazy to replace all settlements with boxes, and not lay out
## any vegetation or trail pieces ... my benchmark is a landscape as detailed and lush as Oidong"; "make sure the terrain is as
## good everywhere as that surrounding the settlements").
##
## Guari's scene (guari.gd: the sky, the light rig, the cloud sea, the weather cells, the puna's plants and stones, the sward,
## the megabreccia crags, the fauna, the trails and apachetas, the walker, the host) on the whole cluster's ground:
##   - krator/eh_region_ground.gd: the settlements' own ground bake run over the region (16 m tiles + the 4 m rubble at run time,
##     the streams, the lagunas, the wet field, every block's rock and beds), streamed in rings round the eye to the horizon,
##     each settlement's own bake blended in round its seat;
##   - the settlements' real towns (the laid records, built by each culture's own builders), mounted as the eye nears them;
##   - the region's trails, apachetas, megaliths and caravans: krator/ehighlands_trails.gd.
## The frame is Guari's (metres east and south of its seat, px 1095,911), so Guari's town, trails and fauna stand as in
## res://guari.tscn; the others are placed at their own seats in it.
##   godot --path godot res://ehighlands.tscn [-- --start=<site>|x,z] [--no-towns] [--no-rocks]

const RegionGround := preload("res://krator/eh_region_ground.gd")
const EhTrails := preload("res://krator/ehighlands_trails.gd")
const EhSampler := preload("res://krator/eh_sampler.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const KRockStream := preload("res://krator/rocks/krock_stream.gd")

const LOAD_STEPS := [
	["sky", "The sky and high cloud sea over the puna", 0.5],
	["world", "Raising the Eastern Highlands plateau and Guari", 4.0],
	["puna", "Sowing the puna sward, crags, trails and apachetas", 2.0],
	["people", "Waking the silver-assay capital and its caravans", 1.2],
	["host", "Opening the maps, polities and first view", 0.8],
	["warm", "Warming the shaders", 0.8],
]

## the towns the open world mounts: each settlement's own builders and laid records (godot/data/<site>/), as its own scene does
const TOWNS := {
	"qoripata": {"town": "res://qoripata/qp_town.gd", "mats": "res://qoripata/qp_materials.gd", "laid": "qoripata-laid.json", "culture": "guari"},
	"tiguantin-viejo": {"town": "res://guari/gu_town.gd", "mats": "res://guari/gu_materials.gd", "laid": "viejo-laid.json", "culture": "guari"},
	"kallpamarca": {"town": "res://kallpamarca/km_town.gd", "mats": "res://kallpamarca/km_materials.gd", "laid": "kallpamarca-laid.json", "culture": "guari"},
	"umapampa": {"town": "res://umapampa/um_town.gd", "mats": "res://umapampa/um_materials.gd", "laid": "umapampa-laid.json", "culture": "guari"},
	"chakipunku": {"town": "res://chakipunku/ck_town.gd", "mats": "res://chakipunku/ck_materials.gd", "laid": "chakipunku-laid.json", "culture": "guari"},
	"airuna": {"town": "res://hill_talei/ht_town.gd", "mats": "res://hill_talei/ht_materials.gd", "laid": "airuna-laid.json", "culture": "hill-talei"},
	"furtxa": {"town": "res://hill_talei/ht_town.gd", "mats": "res://hill_talei/ht_materials.gd", "laid": "furtxa-laid.json", "culture": "hill-talei"},
	"samarfera": {"town": "res://hill_talei/ht_town.gd", "mats": "res://hill_talei/ht_materials.gd", "laid": "samarfera-laid.json", "culture": "hill-talei"},
	"nurzkeita": {"town": "res://hill_talei/ht_town.gd", "mats": "res://hill_talei/ht_materials.gd", "laid": "nurzkeita-laid.json", "culture": "hill-talei"},
	"uintarfera": {"town": "res://hill_talei/ht_town.gd", "mats": "res://hill_talei/ht_materials.gd", "laid": "uintarfera-laid.json", "culture": "hill-talei"},
}
const TOWN_MOUNT_R := 9000.0         # a town is built when the eye comes this near its seat
const TOWN_DROP_R := 16000.0         # and let go past this

var region: RefCounted = null        # the streamed ground (also `ground`)
var towns := {}                      # site -> {"node": Node3D, "town": RefCounted, "state": 0 none 1 built}
var _mats_cache := {}                # materials script path -> the built materials (shared by the towns of one culture)
var trails: Node3D = null
var highways: KratorMacroHighways = null
var rocks: Node3D = null             # the rock packs on the puna (krator/rocks/krock_stream.gd), as in xanadu_open; --no-rocks
var _cli_start := ""
var _no_towns := false
var _settle_ms := 0
var loading := false
signal loaded()
var _load_shot := ""
var _quit_after_load := false
var _quitting := false


func site_title() -> String:
	return "Eastern Highlands — the open plateau"


## esper.gd's start, each step timed (metrics["load_steps"], and printed: where the load's seconds go)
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
	for st: Array in [["sky", _setup_sky], ["world (ground, town, clouds)", _setup_world],
			["walker and camera", _setup_walker_and_camera], ["puna, sward, crags, fauna, trails", _setup_desert], ["host", _setup_hud],
			["people", _setup_sim], ["talk", _setup_talk], ["polities", _setup_polity_governance], ["first view", _apply_initial_view]]:
		(st[1] as Callable).call()
		var now := Time.get_ticks_msec()
		steps.append([st[0], now - t])
		t = now
	metrics["load_steps"] = steps
	metrics["load_ms"] = Time.get_ticks_msec() - t_all
	var line := ""
	for s_v: Variant in steps:
		line += "%s %d ms; " % [(s_v as Array)[0], int((s_v as Array)[1])]
	print("[ehighlands load] %d ms: %s" % [int(metrics["load_ms"]), line])


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty():
		return false
	if OS.get_cmdline_user_args().has("--no-load-screen"):
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_step(id: String) -> void:
	match id:
		"sky":
			_setup_sky()
		"world":
			_setup_world()
			_setup_walker_and_camera()
		"puna":
			_setup_desert()
		"people":
			_setup_sim()
			_setup_talk()
		"host":
			_setup_hud()
			_setup_polity_governance()
			_apply_initial_view()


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
			if sid == "world" and _load_shot != "":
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
	print("[ehighlands load] %d ms: %s" % [int(metrics["load_ms"]), line])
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
	if _town_task >= 0:
		KWorkers.join(_town_task, "eh town")
		_town_task = -1
	if region != null:
		region.set("settling_blocking", false)
		for _w in 250:
			if int(region.get("_tasks")) <= 0:
				break
			OS.delay_msec(4)
	KWorkers.drain()


## the whole region on M (krator/region_map.gd finds this)
var _region_map_src: RefCounted = null


func region_map_source() -> RefCounted:
	if _region_map_src == null and region != null:
		_region_map_src = preload("res://krator/region_map_ground.gd").of_region(self, region)
	return _region_map_src


func site_subtitle() -> String:
	return "The Guari and Hill Talei country · the megabreccia puna streamed to the horizon, its towns, trails, apachetas and megaliths"


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--start="):
			_cli_start = a.get_slice("=", 1)
		elif a == "--no-towns":
			_no_towns = true
		elif a.begins_with("--load-shot="):
			_load_shot = a.substr(12)
		elif a == "--quit-after-load":
			_quit_after_load = true


## the world: the region's streamed ground in the place of Guari's rings; Guari's town on it as guari.gd builds it
func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "EHighlandsWorld"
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
	region = RegionGround.new()
	region.set("data_dir", _site_data_dir())
	ground = region
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = region.call("load_data")
	if not metrics["ground_loaded"]:
		return
	region.call("build", terrain_root, water_root)
	var mat: ShaderMaterial = region.get("mat_ground")
	# guari.gd's look for the puna, the whole plateau over
	mat.set_shader_parameter("ground_tint", Vector3(1.0, 1.0, 1.0))
	mat.set_shader_parameter("desert_variety", 0.15)
	mat.set_shader_parameter("slope_soft", 2.4)
	mat.set_shader_parameter("strata_k", 1.0)
	mat.set_shader_parameter("rock_triplanar", 1.0)
	mat.set_shader_parameter("wet_tint", Vector3(0.40, 0.62, 0.30))
	mat.set_shader_parameter("wet_color", Vector3(0.07, 0.12, 0.03))
	mat.set_shader_parameter("wet_mix", 0.7)
	var clim: Dictionary = (region.get("meta") as Dictionary).get("climate", {})
	if not clim.is_empty():
		mat.set_shader_parameter("climate_on", 1.0)
		mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 800.0)))
		mat.set_shader_parameter("site_temp", float(clim.get("tm", 7.0)))
		mat.set_shader_parameter("site_h", float((region.get("meta") as Dictionary).get("datum_m", 3500.0)))
		var key: String = {"winter": "snowline_winter_m", "permanent": "snowline_permanent_m"}.get(snow_mode, "snowline_m")
		mat.set_shader_parameter("snow_line", 99999.0 if snow_mode == "none" else float(clim.get(key, 99999.0)))
	# the first look: the rings round the start built before the scene is shown (the loading screen's step)
	var start := _start_point()
	_settle_ground(Vector3(start.x, height_at(start.x, start.y) + 2.0, start.y))
	region.call("collide_now", Vector3(start.x, 0.0, start.y))
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	metrics["ground_settle_ms"] = _settle_ms
	if sky != null and sky.preset is Dictionary and (sky.preset as Dictionary).get("clouds") is Dictionary:
		(sky.preset["clouds"] as Dictionary)["height"] = 5150.0
		(sky.preset["clouds"] as Dictionary)["cirrusHeight"] = 10700.0
		sky._update()
	_setup_clouds()
	# Guari's town, as guari.gd builds it (its streets read Guari's own ground)
	town = GuariTown.new()
	metrics["town_loaded"] = false
	if build_town and not _no_towns and town.call("load_data", _site_data_dir() + _site_laid_file()):
		var mats: Dictionary = GuMaterials.new().build(repo_root)
		_mats_cache["res://guari/gu_materials.gd"] = mats
		set_meta("town_mats", mats)
		town.call("build", town_root, mats, func(x: float, z: float) -> float: return height_at(x, z))
		var gsite: RefCounted = _site_ground("guari")
		if gsite != null:
			town.call("build_streets", town_root, repo_root, gsite)
		hero_stations = KratorHeroStationRig.place_world_stations(town_root, "guari", Callable(self, "height_at"))
		metrics["town_loaded"] = true
		towns["guari"] = {"node": town_root, "town": town, "state": 1}
	for k: String in (region.get("stats") as Dictionary).keys():
		stats[k] = (region.get("stats") as Dictionary)[k]


## the start: --start=<site> or --start=x,z, else Guari's seat
func _start_point() -> Vector2:
	if _cli_start != "":
		if _cli_start.contains(","):
			return Vector2(float(_cli_start.get_slice(",", 0)), float(_cli_start.get_slice(",", 1)))
		for s_v: Variant in (region.get("sites") as Array):
			var s: Dictionary = s_v
			if str(s["site"]) == _cli_start:
				return Vector2(float(s["x"]), float(s["z"]) + 60.0)
	return Vector2(0.0, 60.0)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF and _cli_start != "":
		_cli_walk = _start_point()
	super._apply_initial_view()


## the rings round a point built now (the main thread waits on the workers: the scene's load, a jump)
func _settle_ground(at: Vector3) -> void:
	var t0 := Time.get_ticks_msec()
	var sys_args := OS.get_cmdline_args()
	var fast_settle := _batch_jobs.is_empty() and _shot_path == "" and not sys_args.has("--script") and not sys_args.has("-s") \
		and DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--full-settle")
	region.call("cache_begin", "ehighlands")
	region.set("settle_max_tile_lv", 0 if fast_settle else -1)
	region.set("settling_blocking", true)
	while true:
		region.call("update", at)
		if bool(region.call("is_near_settled", 0) if fast_settle else region.call("is_settled")):
			break
		if Time.get_ticks_msec() - t0 > 120000:
			push_warning("ehighlands: the ground did not settle in 120 s")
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
	var out := super._active_city_roots()
	for td_v: Variant in towns.values():
		var tw: Variant = (td_v as Dictionary).get("town")
		if tw is Object and (tw as Object).get("city_root") != null and not out.has((tw as Object).get("city_root")):
			out.append((tw as Object).get("city_root"))
	return out


## a settlement's own ground (its bake, read by the region ground when the eye came near it), or null
func _site_ground(site: String) -> RefCounted:
	for s_v: Variant in (region.get("sites") as Array):
		var s: Dictionary = s_v
		if str(s["site"]) == site and int(s["state"]) == 2:
			return s["g"]
	return null


func _site_record(site: String) -> Dictionary:
	for s_v: Variant in (region.get("sites") as Array):
		var s: Dictionary = s_v
		if str(s["site"]) == site:
			return s
	return {}


## the towns near the eye built on a worker (a town is seconds of its kit's builders: built off the tree, then put in it in one
## step, so the walk does not stop), the far ones let go
var _town_task := -1
var _town_job := {}
var _town_mutex := Mutex.new()


func _update_towns(cp: Vector3) -> void:
	if _no_towns or not build_town:
		return
	if _town_task >= 0:
		if not WorkerThreadPool.is_task_completed(_town_task):
			return
		KWorkers.join(_town_task, "eh town")
		_town_task = -1
		_finish_town(_town_job)
		_town_job = {}
	var mount_cands: Array = []
	for site: String in TOWNS.keys():
		var s := _site_record(site)
		if s.is_empty():
			continue
		var d := Vector2(cp.x - float(s["x"]), cp.z - float(s["z"])).length()
		var T: Variant = towns.get(site)
		if T == null and d < TOWN_MOUNT_R and int(s["state"]) == 2:
			mount_cands.append([d, site, s])
		elif T != null and d > TOWN_DROP_R and site != "guari":
			((T as Dictionary)["node"] as Node).queue_free()
			towns.erase(site)
	if not mount_cands.is_empty():
		mount_cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var pick: Array = mount_cands[0]
		_town_job = _start_town(str(pick[1]), pick[2] as Dictionary)
		if not _town_job.is_empty():
			_town_task = KWorkers.track(WorkerThreadPool.add_task(_build_town_job.bind(_town_job), false, "eh town " + str(pick[1])), "eh town " + str(pick[1]))


func _start_town(site: String, s: Dictionary) -> Dictionary:
	var spec: Dictionary = TOWNS[site]
	var holder := Node3D.new()
	holder.name = "Town_" + site
	holder.position = Vector3(float(s["x"]), 0.0, float(s["z"]))
	var laid := str(s["dir"]) + str(spec["laid"])
	towns[site] = {"node": holder, "town": null, "state": 0}
	if not FileAccess.file_exists(laid):
		town_root.add_child(holder)
		towns[site]["state"] = 1
		return {}
	return {"site": site, "spec": spec, "holder": holder, "laid": laid, "x": float(s["x"]), "z": float(s["z"]), "sg": _site_ground(site), "t0": Time.get_ticks_msec()}


## on a worker: the town's records read, its culture's materials made once, its pieces built under the holder (not yet in the tree)
func _build_town_job(J: Dictionary) -> void:
	var spec: Dictionary = J["spec"]
	var tw: RefCounted = (load(str(spec["town"])) as GDScript).new()
	if not tw.call("load_data", str(J["laid"])):
		return
	var mp := str(spec["mats"])
	_town_mutex.lock()
	var mats: Dictionary = _mats_cache.get(mp, {})
	_town_mutex.unlock()
	if mats.is_empty():
		mats = ((load(mp) as GDScript).new()).call("build", repo_root)
		_town_mutex.lock()
		_mats_cache[mp] = mats
		_town_mutex.unlock()
	var sx: float = J["x"]
	var sz: float = J["z"]
	var holder: Node3D = J["holder"]
	# the town is laid in its own frame (metres from its seat): its builders read the open world's ground shifted there
	tw.call("build", holder, mats, func(x: float, z: float) -> float: return height_at(x + sx, z + sz))
	var sg: RefCounted = J["sg"]
	if sg != null and tw.has_method("build_streets"):
		tw.call("build_streets", holder, repo_root, sg)
	J["town"] = tw


func _finish_town(J: Dictionary) -> void:
	var site := str(J.get("site", ""))
	if site == "" or not towns.has(site):
		return
	var holder: Node3D = J["holder"]
	town_root.add_child(holder)
	towns[site] = {"node": holder, "town": J.get("town"), "state": 1}
	if J.get("town") != null:
		_exclude_town(J["town"], float(J["x"]), float(J["z"]))
	stats["towns_mounted"] = int(stats.get("towns_mounted", 0)) + 1
	stats["town_ms_" + site] = Time.get_ticks_msec() - int(J["t0"])


## a town at once on the main thread (a shot job's jump)
func _mount_town(site: String, s: Dictionary) -> void:
	var J := _start_town(site, s)
	if J.is_empty():
		return
	_build_town_job(J)
	_finish_town(J)

func _setup_life() -> void:
	if not metrics.get("ground_loaded", false):
		super._setup_life()
		return
	# the region's trails, apachetas, megaliths and caravans (Guari's own trails come from guari.gd's GuariApacheta below); built
	# before the sward and the puna's plants are bound, so the cairns are kept clear of them
	var t0 := Time.get_ticks_msec()
	trails = EhTrails.new()
	trails.name = "RegionTrails"
	world_root.add_child(trails)
	trails.call("build", self, region)
	var boxes: Array = []
	for C_v: Variant in (trails.get("cairn_recs") as Array):
		var C: Dictionary = (C_v as Dictionary)["rec"]
		var hd := float(C.get("heading", 0.0))
		# the cairn stands 1.6 m to the trail's left (gu_apacheta.gd _cairn); its loose stones reach ~2 m round it
		boxes.append([float(C["x"]) + cos(hd) * 1.6, float(C["z"]) - sin(hd) * 1.6, 2.6, 2.6, 0.0])
	_exclude(boxes, [])
	super._setup_life()
	apachetas = GuariApacheta.new()
	apachetas.name = "GuariTrails"
	world_root.add_child(apachetas)
	apachetas.call("build", self, region)
	highways = KratorMacroHighways.new()
	highways.name = "MacroHighways"
	world_root.add_child(highways)
	if highways.setup(region, "ehighlands"):
		metrics["highways"] = highways.stats.duplicate()
	else:
		highways.queue_free()
		highways = null
	metrics["trails_ms"] = Time.get_ticks_msec() - t0
	_setup_rocks()


## THE ROCKS (krator/rocks/krock_stream.gd, as xanadu_open.gd runs it): the owner's rock packs by the ground's own roles (talus
## under the rock the ground draws, riverbed bars, erratics, tors and outcrops on the crests). Kept out of every settlement's
## seat box (its own bake and town place its stones: rule 8), off the region's trails (EhTrails.trail_near), clear of the
## cairns and the megaliths. Idle without the licensed submodule. --no-rocks
func _setup_rocks() -> void:
	if OS.get_cmdline_user_args().has("--no-rocks"):
		return
	var opts := rock_opts(region, trails)
	rocks = KRockStream.new()
	rocks.name = "Rocks"
	world_root.add_child(rocks)
	rocks.call("setup", region, opts)
	metrics["rocks"] = {"keep_rects": (opts["keep_rects"] as Array).size(), "keep_discs": (opts["keep_discs"] as Array).size(),
		"off": (rocks.get("stats") as Dictionary).get("off", "")}
	print("ehighlands: rocks ", metrics["rocks"])


## the streamer's options: the keep-outs above and the trails' distance (tests/third_party/ehighlands_rocks_test.gd reads it)
static func rock_opts(region: Object, trails: Object) -> Dictionary:
	var keep_rects: Array = []
	for s_v: Variant in (region.get("sites") as Array):
		var sd: Dictionary = s_v
		var hf := float(sd["half"])
		keep_rects.append(Rect2(float(sd["x"]) - hf, float(sd["z"]) - hf, hf * 2.0, hf * 2.0))
	var keep_discs: Array = []
	if trails != null:
		for C_v: Variant in (trails.get("cairn_recs") as Array):
			var c: Vector2 = (C_v as Dictionary)["c"]
			keep_discs.append([c.x, c.y, 4.0])
		for M_v: Variant in (trails.get("mega_recs") as Array):
			var c: Vector2 = (M_v as Dictionary)["c"]
			keep_discs.append([c.x, c.y, float(((M_v as Dictionary)["rec"] as Dictionary).get("r", 12.0)) + 4.0])
	var opts := {"seed": 0x524F434B ^ 0x4548, "slope_shift": 0.15, "keep_rects": keep_rects, "keep_discs": keep_discs}
	if trails != null:
		opts["trail_near"] = Callable(trails, "trail_near")
	return opts


## things the puna's plants and the sward keep off (guari/gu_puna.gd's far hash, which both read through _ex_at): boxes
## [cx, cz, hx, hz, yaw] and segments [ax, az, bx, bz, half width], scene frame. The hash is swapped whole (its rings are built
## on workers that read it: a new dictionary, never the one they hold, is the one changed)
func _exclude(boxes: Array, segs: Array) -> void:
	if desert == null or desert.get("_far") == null:
		return
	var cellm := 64.0                 # gu_puna.gd FAR_CELL
	var f: Dictionary = (desert.get("_far") as Dictionary).duplicate()
	var put := func(x0: float, z0: float, x1: float, z1: float, e: Array) -> void:
		for j in range(floori(z0 / cellm), floori(z1 / cellm) + 1):
			for i in range(floori(x0 / cellm), floori(x1 / cellm) + 1):
				var k := Vector2i(i, j)
				var lst: Array = (f[k] as Array).duplicate() if f.has(k) else []
				lst.append(e)
				f[k] = lst
	for b_v: Variant in boxes:
		var b: Array = b_v
		var r := sqrt(float(b[2]) * float(b[2]) + float(b[3]) * float(b[3]))
		put.call(float(b[0]) - r, float(b[1]) - r, float(b[0]) + r, float(b[1]) + r, [float(b[0]), float(b[1]), float(b[2]), float(b[3]), cos(float(b[4])), sin(float(b[4]))])
	for s_v: Variant in segs:
		var s: Array = s_v
		var hw: float = s[4]
		put.call(minf(float(s[0]), float(s[2])) - hw, minf(float(s[1]), float(s[3])) - hw, maxf(float(s[0]), float(s[2])) + hw, maxf(float(s[1]), float(s[3])) + hw,
			[float(s[0]), float(s[1]), float(s[2]), float(s[3]), hw])
	desert.set("_far", f)
	stats["excluded_boxes"] = int(stats.get("excluded_boxes", 0)) + boxes.size()


## a mounted town's ground kept clear of the puna's plants and the sward: its laid zone's box (or its records' boxes) and its
## roads out, shifted to its seat
func _exclude_town(tw: RefCounted, sx: float, sz: float) -> void:
	var laid: Variant = tw.get("laid")
	if not (laid is Dictionary):
		return
	var L: Dictionary = laid
	var boxes: Array = []
	var segs: Array = []
	var zone: Array = L.get("zone", [])
	if zone.size() > 2:
		var x0 := INF
		var z0 := INF
		var x1 := -INF
		var z1 := -INF
		for p_v: Variant in zone:
			var p: Array = p_v
			x0 = minf(x0, float(p[0])); z0 = minf(z0, float(p[1])); x1 = maxf(x1, float(p[0])); z1 = maxf(z1, float(p[1]))
		boxes.append([sx + (x0 + x1) * 0.5, sz + (z0 + z1) * 0.5, (x1 - x0) * 0.5 + 8.0, (z1 - z0) * 0.5 + 8.0, 0.0])
	for key: String in ["lots", "fixed"]:
		for r_v: Variant in (L.get(key, []) as Array):
			if not (r_v is Dictionary):
				continue
			var r: Dictionary = r_v
			if not r.has("x") or not r.has("z"):
				continue
			var hx := float(r.get("hx", float(r.get("w", 10.0)) * 0.5)) + 2.0
			var hz := float(r.get("hz", float(r.get("d", 10.0)) * 0.5)) + 2.0
			boxes.append([sx + float(r["x"]), sz + float(r["z"]), hx, hz, float(r.get("ry", r.get("yaw", 0.0)))])
	for w_v: Variant in (L.get("ways", []) as Array) + (L.get("roads_out", []) as Array):
		if not (w_v is Dictionary):
			continue
		var pts: Array = (w_v as Dictionary).get("pts", [])
		var hw := float((w_v as Dictionary).get("w", 5.0)) * 0.5 + 1.0
		for i in range(1, pts.size()):
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			segs.append([sx + float(a[0]), sz + float(a[1]), sx + float(b[0]), sz + float(b[1]), hw])
	_exclude(boxes, segs)


func _process(dt: float) -> void:
	if _quitting:
		return
	super._process(dt)
	if region == null or cam == null:
		return
	var cp := cam.global_position
	region.call("update", cp, walker.global_position if walker != null else cp)
	_update_towns(cp)
	if trails != null:
		trails.call("update", cp)
	if highways != null:
		highways.update(cp)
	if rocks != null:
		rocks.call("update", cp, walker.global_position if walker != null else cp)
		if Engine.get_process_frames() % 120 == 0 and OS.get_environment("KRATOR_ROCK_DEBUG") == "1":
			print("ehighlands: rocks at ", cp, " ", rocks.get("stats"))
			for cls: String in ["talus", "outcrop", "erratic", "meadow"]:
				var nr: Dictionary = rocks.call("nearest", cls, cp, 0.0)
				if not nr.is_empty():
					print("ehighlands: nearest ", cls, " ", (nr["xf"] as Transform3D).origin, " r ", nr["r"], " ", nr["key"])
	if Engine.get_process_frames() % 30 == 0:
		for k: String in (region.get("stats") as Dictionary).keys():
			stats[k] = (region.get("stats") as Dictionary)[k]


func _make_sampler() -> RefCounted:
	return EhSampler.new(ground)


## a flat spot near (x, z): the gentlest ground on a 40 m lattice within r (a walk view should stand on the puna, not a face)
func flat_near(x: float, z: float, r: float) -> Vector2:
	var best := Vector2(x, z)
	var bs := INF
	var k := int(r / 40.0)
	for j in range(-k, k + 1):
		for i in range(-k, k + 1):
			var px := x + i * 40.0
			var pz := z + j * 40.0
			var s := absf(height_at(px + 6.0, pz) - height_at(px - 6.0, pz)) + absf(height_at(px, pz + 6.0) - height_at(px, pz - 6.0))
			if s < bs and float(region.call("wet_at", px, pz)) < 0.3 and (region.call("lake_at", px, pz) as Dictionary).is_empty():
				bs = s
				best = Vector2(px, pz)
	return best


## a walker 2 m under the ground is put back on it (esper.gd) only where the walker's ground is built round it
func _under_ground_ok(_p: Vector3) -> bool:
	return false


## a shot job's jump: the ground round the new eye built and the town there mounted before the frames are counted, so a shot
## never catches the rings still streaming in
func _next_batch_job() -> void:
	super._next_batch_job()
	if region == null or cam == null or _batch_i >= _batch_jobs.size():
		return
	var cp := cam.global_position
	_settle_ground(cp)
	region.call("collide_now", walker.global_position if walk_mode else cp)
	for site: String in TOWNS.keys():
		var s := _site_record(site)
		if not s.is_empty() and not towns.has(site) and Vector2(cp.x - float(s["x"]), cp.z - float(s["z"])).length() < TOWN_MOUNT_R and int(s["state"]) == 2:
			_mount_town(site, s)
	if trails != null:
		trails.set("_last", Vector2(INF, INF))
		for q in range(40):
			trails.call("update", cp)
			trails.set("_last", Vector2(INF, INF))
	if highways != null:
		highways.update(cp, true)
	if walk_mode:
		_place_walker(walker.global_position.x, walker.global_position.z)
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	_batch_wait = maxi(_batch_wait, 120)


## the open world's views: the capital, a trail's apacheta, the open puna far from any town, the blocks from a summit, the
## towns of the cluster, a megalith circle, an Ancient highway, a laguna
func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var out: Array = []
	var y0: float = y.call(0.0, 0.0)
	out.append({"label": "Guari from above", "eye": Vector3(-520.0, y0 + 330.0, 560.0), "target": Vector3(0.0, y0, 0.0)})
	# an apacheta on a region trail near the capital, seen from down its trail
	var tr: Dictionary = {}
	if trails != null:
		var best := INF
		for C_v: Variant in (trails.get("cairn_recs") as Array):
			var C: Dictionary = C_v
			var c: Vector2 = C["c"]
			if c.length() < best and c.length() > 1500.0:
				best = c.length()
				tr = C["rec"]
	if not tr.is_empty():
		var cx := float(tr["x"])
		var cz := float(tr["z"])
		var hd := float(tr.get("heading", 0.0))
		var ex := cx - cos(hd) * 14.0
		var ez := cz + sin(hd) * 14.0
		out.append({"label": "An apacheta on the Guari trails' crest (walk)", "walk": true, "walk_pos": Vector3(ex, 0, ez),
			"yaw_deg": rad_to_deg(atan2(-(cx - ex), -(cz - ez))), "pitch_deg": -2.0})
		out.append({"label": "An apacheta close", "eye": Vector3(cx + 2.6, y.call(cx, cz) + 1.5, cz + 2.2), "target": Vector3(cx, y.call(cx, cz) + 0.7, cz)})
		out.append({"label": "The trail over the crest from above", "eye": Vector3(cx - 220.0, y.call(cx, cz) + 120.0, cz + 180.0), "target": Vector3(cx, y.call(cx, cz), cz)})
	# the open puna, 60 km from any town: walked from its flattest ground near the point
	var fp := flat_near(90000.0, -90000.0, 600.0)
	var fx := fp.x
	var fz := fp.y
	out.append({"label": "The open puna far from the towns (walk)", "walk": true, "walk_pos": Vector3(fx, 0, fz), "yaw_deg": 35.0, "pitch_deg": -3.0})
	out.append({"label": "The open puna far from the towns from above", "eye": Vector3(fx - 600.0, y.call(fx, fz) + 260.0, fz + 500.0), "target": Vector3(fx + 600.0, y.call(fx + 600.0, fz - 500.0), fz - 500.0)})
	var top := summit_near(fx, fz, 6000.0)
	out.append({"label": "Over the blocks from a summit", "eye": Vector3(top.x, top.y + 40.0, top.z), "target": Vector3(top.x + 9000.0, top.y - 300.0, top.z - 6000.0)})
	# the towns
	for site: String in ["qoripata", "kallpamarca", "umapampa", "chakipunku", "tiguantin-viejo"]:
		var s := _site_record(site)
		if s.is_empty():
			continue
		var sx: float = s["x"]
		var sz: float = s["z"]
		var sy: float = y.call(sx, sz)
		out.append({"label": "%s from above" % site.capitalize(), "eye": Vector3(sx - 420.0, sy + 260.0, sz + 460.0), "target": Vector3(sx, sy, sz)})
	# a megalith group
	if trails != null and not (trails.get("mega_recs") as Array).is_empty():
		var Mg: Dictionary = (trails.get("mega_recs") as Array)[0]
		var mc: Vector2 = Mg["c"]
		var my: float = y.call(mc.x, mc.y)
		out.append({"label": "The megaliths (walk)", "walk": true, "walk_pos": Vector3(mc.x + 40.0, 0, mc.y + 30.0), "yaw_deg": rad_to_deg(atan2(40.0, 30.0)), "pitch_deg": 2.0})
		out.append({"label": "The megaliths from above", "eye": Vector3(mc.x - 90.0, my + 60.0, mc.y + 80.0), "target": Vector3(mc.x, my, mc.y)})
	# an Ancient highway
	if trails != null:
		for T_v: Variant in (trails.get("trails") as Array):
			var T: Dictionary = T_v
			if str(T["kind"]) == "highway":
				var P: Array = T["pts"]
				var p: Array = P[P.size() / 3]
				var hx := float(p[0])
				var hz := float(p[1])
				out.append({"label": "An Ancient highway across the puna", "eye": Vector3(hx - 60.0, y.call(hx, hz) + 30.0, hz + 50.0), "target": Vector3(hx + 120.0, y.call(hx + 120.0, hz - 100.0), hz - 100.0)})
				break
	# a laguna in the blocks
	var lg := {}
	var bl := INF
	for L_v: Variant in (region.get("region_lakes") as Array):
		var L: Dictionary = L_v
		var dl := Vector2(float(L["x"]) - fx, float(L["z"]) - fz).length()
		if dl < bl and float(L.get("km2", 0.0)) > 0.15:
			bl = dl
			lg = L
	if not lg.is_empty():
		var lx := float(lg["x"])
		var lz := float(lg["z"])
		out.append({"label": "A laguna in the blocks' hollow", "eye": Vector3(lx + 300.0, float(lg["level"]) + 40.0, lz + 260.0), "target": Vector3(lx, float(lg["level"]), lz)})
	# --shot-only=<words>: just the views whose label holds them (a quick look at one thing)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot-only="):
			var want := a.get_slice("=", 1).to_lower()
			out = out.filter(func(P: Dictionary) -> bool: return str(P["label"]).to_lower().contains(want))
	return out
