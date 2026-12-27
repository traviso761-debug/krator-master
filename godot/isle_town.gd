extends "res://esper.gd"
## An isle demo town, Godot-native (settlements/isle-demo; the owner, 2026-12-12: "port the isle demo ... a godot version
## covering the same ground"): Esper's scene (esper.gd) on the town's own data, as Battered Port's is. The town is the
## city page's plan, not a new layout: godot/data/<town>/ is written by settlements/isle-demo/tools/export-godot-town.js
## from ISLE.city on the owner's site file.
##   the ground   esper/es_ground.gd on ground.json (near ring the plan's own grid with its terraces; the far land the isle
##                region's, godot/data/isle-region), the Ring Sea one still water at 0 m
##   the town     isles/is_town.gd: the Islanders kit with Izanitown's and Ridertown's pieces, the coral wall's own pieces,
##                the streets
##   the harbour  isles/is_harbour.gd: the moored fleets and the trade landing's berths (the Ring Sea kit's hulls)
##   the people   the sim layer (isles/is_sim_layer.gd) when it is there, on Esper's crowd
## kautoa.gd and valapo.gd set the town. A loading screen when the player comes here; a test or a shot loads at once.
## Same CLI and --shot-batch as Esper's; --shot-pois=<dir> shoots every place of note (site_pois); --no-sim; --no-flora.
const IsTown := preload("res://isles/is_town.gd")
const IsHarbour := preload("res://isles/is_harbour.gd")
const IsWalkIn := preload("res://isles/is_walk_in.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const SIM_LAYER := "res://isles/is_sim_layer.gd"
const INTERIORS := "res://isles/is_interiors.gd"
const FLORA := "res://isles/is_flora.gd"

const LOAD_STEPS := [
	["sky", "The sky over the Ring Sea", 1.5],
	["materials", "Coral stone, thatch and timber", 1.0],
	["terrain", "The isle, the shore and the sea", 10.0],
	["town", "The houses, the wall and the harbour", 40.0],
	["flora", "The isle's plants", 14.0],
	["crowd", "The figures the townsfolk are drawn with", 8.0],
	["sim", "The town's people, ledgers and canoes", 20.0],
	["walker", "You, and the camera", 1.0],
	["ui", "Places of note and the screens", 1.5],
	["view", "The first look", 0.2],
]

var town_id := "kautoa"
var town_name := "Kautoa"
var loading := false
signal loaded()
var harbour: RefCounted = null
var walk_in: Node = null          # isles/is_walk_in.gd: the houses near the walker collide by their own boxes
var flora: Node3D = null
var shot_pois_dir := ""
var _cli_no_flora := false
var _cli_no_sim := false
var _ground_meta: Dictionary = {}


func _settlement_polity_id() -> String:
	return town_id


func _site_px() -> Vector2:
	if _ground_meta.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(_site_data_dir() + "ground.json"))
		_ground_meta = doc if doc is Dictionary else {}
	var px: Array = _ground_meta.get("px", [692.0, 395.0])
	return Vector2(float(px[0]), float(px[1]))


## the air at the Ring Sea, 1,500 m under the datum: about 1.9 atm (openworld/isle-demo/README.md)
func _site_pressure() -> float:
	return 1.9


func _site_data_dir() -> String:
	return "res://data/%s/" % town_id


func _site_laid_file() -> String:
	return "laid.json"


func site_title() -> String:
	return "%s — the Kautoan Kingdom on the Ring Sea isles" % town_name


func site_subtitle() -> String:
	return "%s, a town of the Kautoan Kingdom · click a townsperson to see theirs" % town_name


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot-pois="):
			shot_pois_dir = a.get_slice("=", 1)
		elif a == "--no-flora":
			_cli_no_flora = true
		elif a == "--no-sim":
			_cli_no_sim = true


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))
	loaded.emit()


func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty() or shot_pois_dir != "":
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_staged() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = town_name
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	for i: int in range(LOAD_STEPS.size()):
		ls.begin(i)
		await get_tree().process_frame
		await get_tree().process_frame
		var t0: int = Time.get_ticks_msec()
		_load_step(str((LOAD_STEPS[i] as Array)[0]))
		ls.done(i, Time.get_ticks_msec() - t0)
	await get_tree().process_frame
	var _wu: Node = preload("res://krator/kwarmup.gd").warm(self, self)
	await _wu.finished
	ls.finish()
	loading = false
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()


func _load_step(id: String) -> void:
	var t0 := Time.get_ticks_msec()
	match id:
		"sky":
			_setup_sky()
		"materials":
			_make_roots()
			town = _make_town()
			town.repo_root = repo_root
			town.data_dir = _site_data_dir()
			town.laid_file = _site_laid_file()
			town.set("town_id", town_id)
			metrics["town_loaded"] = town.load_data()
		"terrain":
			_setup_ground()
		"town":
			_setup_town()
		"flora":
			_setup_desert()
		"crowd":
			_setup_crowd()
		"sim":
			_setup_sim()
		"walker":
			_setup_walker_and_camera()
		"ui":
			_setup_hud()
			_setup_talk()
			_setup_polity_governance()
		"view":
			_apply_initial_view()
	metrics["ms_" + id] = Time.get_ticks_msec() - t0


## the sea air: a wet isle's haze and clouds
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.28
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.00006
	sky._constants()
	sky._update()


func _make_town() -> RefCounted:
	return IsTown.new()


func _make_roots() -> void:
	if world_root != null:
		return
	world_root = Node3D.new()
	world_root.name = "EsperWorld"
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


## esper.gd's _setup_world in this scene's steps
func _setup_world() -> void:
	_load_step("materials")
	_setup_ground()
	_setup_town()


func _setup_ground() -> void:
	_make_roots()
	ground = EsperGround.new()
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		ground.build(terrain_root, water_root)
		if _cli_ground_debug > 0:
			(ground.get("mat_ground") as ShaderMaterial).set_shader_parameter("debug_mode", _cli_ground_debug)
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	for k: String in ground.stats.keys():
		stats[k] = ground.stats[k]


func _setup_town() -> void:
	if not metrics.get("town_loaded", false) or not metrics.get("ground_loaded", false):
		return
	var t1 := Time.get_ticks_msec()
	town.ground = ground
	town.build_all(town_root, wall_root, flora_root, water_root)
	metrics["town_ms"] = Time.get_ticks_msec() - t1
	var t2 := Time.get_ticks_msec()
	harbour = IsHarbour.new()
	harbour.build(town_root, town.get("laid"))
	# the houses one walks into: near the walker a lot's solid box gives way to its piece's own (isles/is_walk_in.gd)
	walk_in = IsWalkIn.new()
	walk_in.name = "WalkIn"
	town_root.add_child(walk_in)
	walk_in.setup(self, town)
	metrics["harbour_ms"] = Time.get_ticks_msec() - t2
	for k2: String in town.stats.keys():
		stats[k2] = town.stats[k2]
	for k3: String in (harbour.get("stats") as Dictionary).keys():
		stats["harbour_" + k3] = (harbour.get("stats") as Dictionary)[k3]


func _setup_crowd() -> void:
	if not metrics.get("town_loaded", false) or _cli_no_sim or not ResourceLoader.exists(SIM_LAYER):
		return
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "EsperSimCrowd"
		crowd.mode = "esper"
		crowd.ground_fn = Callable(self, "height_at")
		crowd.set("cloth_hero_dist", 0.0)


## the sim layer when it is there (is_sim_layer.gd, Esper's API), on the crowd; then the interiors and their seats
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false) or not metrics.get("ground_loaded", false):
		return
	var t2 := Time.get_ticks_msec()
	if not _cli_no_sim and ResourceLoader.exists(SIM_LAYER):
		var S: Script = load(SIM_LAYER)
		if S != null and S.can_instantiate():
			sim = S.new()
			sim.name = "IsleSim"
			people_root.add_child(sim)
			var d0: float = _cli_day if _cli_day >= 0.0 else float(sky.day)
			var h0: float = _cli_hour if _cli_hour >= 0.0 else float(sky.hour)
			sim.set("harbour", harbour)
			sim.call("setup_simulation", town, ground, d0, h0, crowd)
			if crowd != null:
				people_root.add_child(crowd)
			metrics["sim_layer"] = SIM_LAYER
	if sim == null and crowd != null:
		crowd.free()
		crowd = null
	metrics["sim_ms"] = Time.get_ticks_msec() - t2
	if ResourceLoader.exists(INTERIORS):
		var t3 := Time.get_ticks_msec()
		interiors = (load(INTERIORS) as Script).new()
		interiors.call("build", town_root, town, sim)
		metrics["interiors_ms"] = Time.get_ticks_msec() - t3
		for k: String in (interiors.get("stats") as Dictionary).keys():
			if k != "records":
				stats["interiors_" + k] = (interiors.get("stats") as Dictionary)[k]
		if sim != null:
			_make_seats()


## the isle's plants (is_flora.gd) when it is there
func _setup_desert() -> void:
	if _cli_no_desert or _cli_no_flora or not metrics.get("ground_loaded", false) or not metrics.get("town_loaded", false) or not ResourceLoader.exists(FLORA):
		return
	var t0 := Time.get_ticks_msec()
	flora = (load(FLORA) as Script).new()
	flora.name = "IsleFlora"
	flora_root.add_child(flora)
	flora.call("setup", self, ground, cam)
	desert = flora
	metrics["flora_ms"] = Time.get_ticks_msec() - t0
	for k: String in (flora.get("stats") as Dictionary).keys():
		stats["flora_" + k] = (flora.get("stats") as Dictionary)[k]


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


## the first look: on the market nearest the harbour (the town's first market lot), facing the sea
func _apply_initial_view() -> void:
	if _cli_walk.x == INF and not _cli_has_eye:
		var m: Dictionary = _first_lot(["ie-market"])
		if not m.is_empty():
			var ry := float(m["ry"])
			var off := Vector2(sin(ry), cos(ry)) * (float(m["d"]) * 0.5 + 6.0)
			_cli_walk = Vector2(float(m["x"]) + off.x, float(m["z"]) + off.y)
	_queue_poi_shots()
	super._apply_initial_view()


func _first_lot(keys: Array) -> Dictionary:
	if town == null:
		return {}
	for L_v: Variant in (town.get("laid") as Dictionary).get("lots", []):
		var L: Dictionary = L_v
		if keys.has(str(L["key"])):
			return L
	return {}


## --shot-pois=<dir>: every place of note (site_pois) as a batch job, shot at half past ten, then the batch runs
func _queue_poi_shots() -> void:
	if shot_pois_dir != "" and _batch_jobs.is_empty():
		var i := 0
		for p_v: Variant in site_pois():
			var p: Dictionary = p_v
			var job := {"out": shot_pois_dir.path_join("poi_%02d_%s.png" % [i, str(p["label"]).to_lower().validate_filename().replace(" ", "_")]),
				"wait": 6, "hour": 10.5, "hide_ui": true}
			if bool(p.get("walk", false)):
				var w: Vector3 = p["walk_pos"]
				job["walk_pos"] = [w.x, w.z]
				job["yaw_deg"] = float(p.get("yaw_deg", 0.0))
				job["pitch_deg"] = float(p.get("pitch_deg", -4.0))
			else:
				var e: Vector3 = p["eye"]
				var t: Vector3 = p["target"]
				job["eye"] = [e.x, e.y, e.z]
				job["at"] = [t.x, t.y, t.z]
			_batch_jobs.append(job)
			i += 1
		print("shot-pois: %d places of note" % i)


## places of note: the palace, the markets, the quays and the landing, the temple, the fish dock, the gates
func site_pois() -> Array:
	var out: Array = []
	if town == null or not metrics.get("town_loaded", false):
		return out
	var laid: Dictionary = town.get("laid")
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var seen := {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key := str(L["key"])
		if not key in ["ip-palace", "ie-market", "ie-temple", "ie-quay", "ie-fishdock", "ie-hall", "ie-harbourmaster", "vern_governor_palace", "ie-square"]:
			continue
		if int(seen.get(key, 0)) >= (2 if key == "ie-market" else 1):
			continue
		seen[key] = int(seen.get(key, 0)) + 1
		var x := float(L["x"])
		var z := float(L["z"])
		var r: float = maxf(float(L["w"]), float(L["d"]))
		var gy: float = y.call(x, z)
		out.append({"label": str(L.get("name", key)) if L.has("name") else key, "eye": Vector3(x + r * 1.1, gy + r * 0.7 + 8.0, z + r * 1.3), "target": Vector3(x, gy + float(L["h"]) * 0.4, z)})
	for L2_v: Variant in (laid.get("landings", []) as Array):
		var L2: Dictionary = L2_v
		out.append({"label": "The trade landing (walk)", "walk": true, "walk_pos": Vector3(float(L2["x"]), 0.0, float(L2["z"]) - 14.0), "yaw_deg": 180.0, "pitch_deg": -4.0})
	for g_v: Variant in (laid.get("gate_marks", []) as Array):
		var g: Dictionary = g_v
		var gx := float(g["x"])
		var gz := float(g["z"])
		out.append({"label": str(g["name"]), "eye": Vector3(gx + 40.0, y.call(gx, gz) + 22.0, gz + 40.0), "target": Vector3(gx, y.call(gx, gz) + 3.0, gz)})
		break
	return out
