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

const XaRegion := preload("res://krator/xa_region_ground.gd")
const TOWN_TABLE := "res://data/xanadu-sphere/towns.json"
const ER_PX := Vector2(841.0, 1507.9)

var region: RefCounted = null
var anchor: Node3D = null              # the scene frame's content, at -origin
var towns_table: Array = []            # towns.json's records, each with "sx", "sz": its seat in the scene frame
var _cli_start := ""
var _settle_ms := 0
var drawn := false                     # --drawn: the drawn world's bake


func _settlement_polity_id() -> String:
	return "erewhon"


func _site_px() -> Vector2:
	return ER_PX


func _site_pressure() -> float:
	return 1.70                        # Lake Erehwon's basin at -520 m


func _site_data_dir() -> String:
	return XaRegion.STATION_DIR


func site_title() -> String:
	return "The Xanadu sphere — open"


func site_subtitle() -> String:
	return "Erehwon's lake, the Vale and the Sultanate's provinces, streamed round the eye"


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var steps: Array = []
	var t := Time.get_ticks_msec()
	var t_all := t
	for st: Array in [["args", _parse_cli_args], ["sky", _setup_sky], ["world (ground, water)", _setup_world],
			["walker and camera", _setup_walker_and_camera], ["host", _setup_hud], ["polities", _setup_polity_governance],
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


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--start="):
			_cli_start = a.get_slice("=", 1)
		elif a == "--drawn":
			drawn = true


func _setup_world() -> void:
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
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = region.call("load_data")
	if not metrics["ground_loaded"]:
		push_error("xanadu_open: no ground (python openworld/xanadu-sphere/tools/%s.py)" % ("bake_drawn_ground" if drawn else "bake_xanadu_ground"))
		return
	region.call("build", terrain_root, water_root)
	ground_look(region.get("mat_ground"), region.get("meta"))
	if drawn:
		# the drawn world's slopes are about 3x the real ones: the corridor's look pass (tests/xanadu_strip_shots.gd CORR_*), so
		# grassed hills do not cross the scree and rock thresholds and draw pale; a real cliff still draws as rock
		var mg: ShaderMaterial = region.get("mat_ground")
		mg.set_shader_parameter("slope_soft", 3.0)
		mg.set_shader_parameter("slope_shift", 0.15)
		mg.set_shader_parameter("far_rock_a", Vector3(0.075, 0.072, 0.058))
		mg.set_shader_parameter("far_rock_b", Vector3(0.13, 0.125, 0.095))
	_load_towns()
	# the first look: the origin at the start, the rings round it built before the scene is shown
	var start := _start_point()
	region.call("rebase_to", start.x, start.y)
	_settle_ground(Vector3(start.x, region.call("height_at", start.x, start.y) + 2.0, start.y))
	region.call("collide_now", Vector3(start.x, 0.0, start.y))
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	metrics["ground_settle_ms"] = _settle_ms
	for k: String in (region.get("stats") as Dictionary).keys():
		stats[k] = (region.get("stats") as Dictionary)[k]


## the town table, its seats carried into the scene frame
func _load_towns() -> void:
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


## the start (scene frame): --start=<town>|x,z, else just south of Erehwon's seat (its quay is 82 m north)
func _start_point() -> Vector2:
	if _cli_start != "":
		if _cli_start.contains(","):
			return Vector2(float(_cli_start.get_slice(",", 0)), float(_cli_start.get_slice(",", 1)))
		var r := town_record(_cli_start)
		if not r.is_empty():
			return Vector2(float(r["sx"]), float(r["sz"]) + 40.0)
	return Vector2(0.0, 60.0)


## the rings round a scene point built now (the main thread waits on the workers: the load, a jump)
func _settle_ground(at_scene: Vector3) -> void:
	var t0 := Time.get_ticks_msec()
	var at_local: Vector3 = region.call("scene_to_local", at_scene)
	while true:
		region.call("update_local", at_local)
		if bool(region.call("is_settled")):
			break
		if Time.get_ticks_msec() - t0 > 120000:
			push_warning("xanadu_open: the ground did not settle in 120 s")
			break
		OS.delay_msec(4)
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
	super._apply_initial_view()


## the ground under a local-frame point (every esper.gd caller passes local metres)
func height_at(x: float, z: float) -> float:
	if region == null or not metrics.get("ground_loaded", false):
		return -512.0
	return float(region.call("local_h", x, z))


## the floating origin: the eye 4 km from zero brings the origin to it; everything in the local frame moves by the delta
func _rebase_locals() -> void:
	var eye: Vector3 = cam.global_position
	var delta: Vector3 = region.call("maybe_rebase", eye)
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
	mat.set_shader_parameter("rock_triplanar", 1.0)
	var clim: Dictionary = meta.get("climate", {})
	if clim.is_empty():
		return
	mat.set_shader_parameter("climate_on", 1.0)
	mat.set_shader_parameter("site_rain", float(clim.get("rain_mm", 1150.0)))
	mat.set_shader_parameter("site_temp", float(clim.get("tm", 20.0)))
	mat.set_shader_parameter("site_h", float(meta.get("datum_m", -512.0)))
	mat.set_shader_parameter("snow_line", float(clim.get("snowline_m", 99999.0)))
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


func _process(dt: float) -> void:
	super._process(dt)
	if region == null or cam == null or not metrics.get("ground_loaded", false):
		return
	var u0 := Time.get_ticks_usec()
	_rebase_locals()
	var u1 := Time.get_ticks_usec()
	region.call("update_local", cam.global_position, walker.global_position if walk_mode and walker != null else Vector3(INF, 0.0, 0.0))
	var last: Dictionary = metrics.get_or_add("last_us", {})
	last["us_rebase"] = u1 - u0
	last["us_region"] = Time.get_ticks_usec() - u1
	if Engine.get_process_frames() % 30 == 0:
		for k: String in (region.get("stats") as Dictionary).keys():
			stats[k] = (region.get("stats") as Dictionary)[k]


## a shot job's points are in the scene frame (or name a town): the origin moves there first, the ground round it is built
## before the frames are counted
func _next_batch_job() -> void:
	var nxt := _batch_i + 1
	if region != null and nxt < _batch_jobs.size():
		var j: Dictionary = (_batch_jobs[nxt] as Dictionary).duplicate(true)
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
	var cp: Vector3 = region.call("local_to_scene", cam.global_position)
	_settle_ground(cp)
	region.call("collide_now", region.call("local_to_scene", walker.global_position if walk_mode else cam.global_position))
	if walk_mode:
		_place_walker(walker.global_position.x, walker.global_position.z)
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	_batch_wait = maxi(_batch_wait, 90)


func _under_ground_ok(_p: Vector3) -> bool:
	return false
