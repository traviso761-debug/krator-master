extends "res://esper.gd"
## Bè-tõ-pò, the Battered Port (settlements/battered-port/PLAN-GODOT.md): the Exiles' crater-rim town on the Battered Isle over
## the Kettle, its drowned crater harbour. Esper's scene (esper.gd) on the port's site, as Guari's and Solta's are:
##   the ground   Esper's ground module (esper/es_ground.gd) on godot/data/battered-port (ground.json and its grids, the far
##                land the isle region's); the cave vault's mouth cut out of the near ground and its collision replaced
##   the town     battered_port/bp_town.gd from battered-port-laid.json (core/city baked by settlements/battered-port/bake_bp.js):
##                the Eternian kit dressed for the Exiles (blank lintels, no gold), the rim's terraces, the cliff stair, the
##                four hoists, the tsunami gong, the cisterns, the quay wall, the sea vault and the bolt-hole
##   the harbour  battered_port/bp_harbour.gd: the berthed hulls (on the Kettle, in the vault, up on two hoists' cradles) and
##                the chain boom across the jaws
##   the plants   battered_port/bp_flora.gd: the Battered Isle kit's testbed stations tiled over the ground off the town
##   the people   the sim layer (battered_port/bp_sim_layer.gd) when it is there, on Esper's crowd (mode "esper"); the two
##                interiors (battered_port/bp_interiors.gd: the Council of Bare Lintels' counting-court and a factor's house)
## A loading screen (krator/load_screen.gd) when the player comes here, in Skywatch's steps (LOAD_STEPS); a test or a shot
## gets every step at once in _ready. --perf-after-load=<s>: the frame rate each second for s seconds once loaded, then
## quit. Same CLI and --shot-batch as Esper's; --shot-pois=<dir> shoots every place of note (site_pois).
const BpTown := preload("res://battered_port/bp_town.gd")
const BpHost := preload("res://battered_port/bp_host.gd")
const BpFlora := preload("res://battered_port/bp_flora.gd")
const BpHarbour := preload("res://battered_port/bp_harbour.gd")
const BpInteriors := preload("res://battered_port/bp_interiors.gd")
const KKitSolids := preload("res://krator/kit_solids.gd")
const LoadScreen := preload("res://krator/load_screen.gd")
const SIM_LAYER := "res://battered_port/bp_sim_layer.gd"
const HEROES := "res://battered_port/bp_heroes.gd"

const LOAD_STEPS := [
	["sky", "The sky over the isle", 1.5],
	["materials", "Stone, timber and iron", 1.0],
	["terrain", "The crater, the Kettle and the sea", 12.0],
	["town", "The rim's houses, terraces, hoists and the vault", 30.0],
	["flora", "The isle's plants on the rim and the shores", 14.0],
	["crowd", "The figures the townsfolk are drawn with", 8.0],
	["sim", "The port's people, ledgers and berths", 14.0],
	["walker", "You, and the camera", 1.0],
	["ui", "Places of note and the screens", 1.5],
	["view", "The first look", 0.2],
]
var loading := false
signal loaded()
var harbour: RefCounted = null
var flora: Node3D = null
var shot_pois_dir := ""
var shot_hour := 10.5
var _cli_perf_s := 0.0
var _cli_no_flora := false
var _cli_no_sim := false


func _settlement_polity_id() -> String:
	return "battered_port"


func _site_px() -> Vector2:
	return Vector2(435.0, 259.0)


## the air at the sea's level on a storm-beaten isle: Mantis's 1.81 at -1,071 m and Esper's 1.45 at 763 m put sea level at ~1.6
func _site_pressure() -> float:
	return 1.6


func _site_data_dir() -> String:
	return "res://data/battered-port/"


func _site_laid_file() -> String:
	return "battered-port-laid.json"


func site_title() -> String:
	return "Bè-tõ-pò — the Battered Port on the crater rim"


func site_subtitle() -> String:
	return "Bè-tõ-pò, the Exiles' port over the Kettle · click a townsperson to see theirs"


func _parse_cli_args() -> void:
	super._parse_cli_args()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--perf-after-load="):
			_cli_perf_s = float(a.get_slice("=", 1))
		elif a.begins_with("--shot-pois="):
			shot_pois_dir = a.get_slice("=", 1)
		elif a.begins_with("--shot-hour="):
			shot_hour = float(a.get_slice("=", 1))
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
	if _cli_perf_s > 0.0:
		_perf_after_load()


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
	ls.title = "Bè-tõ-pò"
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
	if _cli_perf_s > 0.0:
		_perf_after_load()


## the frame rate once the port is up, a line a second, then quit
func _perf_after_load() -> void:
	var t_end: float = float(Time.get_ticks_msec()) / 1000.0 + _cli_perf_s
	while float(Time.get_ticks_msec()) / 1000.0 < t_end:
		await get_tree().create_timer(1.0).timeout
		print("[battered_port perf] %3d fps  process %.1f ms  physics %.1f ms  draws %d  objects %d  prims %.2fM  nodes %d" % [int(Engine.get_frames_per_second()),
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	get_tree().quit(0)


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
			metrics["town_loaded"] = town.load_data()
			if metrics["town_loaded"]:
				for m: String in ["basalt", "scoria", "tuff", "flag", "earth", "timber", "planks", "iron", "bronze", "cave", "rope"]:
					town.call("_mat_for", m)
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


## the sea air: a little haze off the Kettle, the clouds of a wet isle
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.22
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.00005
	sky._constants()
	sky._update()


func _make_town() -> RefCounted:
	return BpTown.new()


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


## esper.gd's _setup_world in this scene's steps (materials, terrain, town)
func _setup_world() -> void:
	_load_step("materials")
	_setup_ground()
	_setup_town()


func _setup_ground() -> void:
	_make_roots()
	ground = EsperGround.new()
	ground.laid_down = []               # (the sim keeps its people out of the rills as they are drawn)
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		# the vault's mouth: the near collision opened over the cave (es_ground's one hole), its ground put back after
		if town != null and metrics.get("town_loaded", false):
			town.set("ground", ground)
			var H: Dictionary = town.call("vault_hole")
			if not H.is_empty():
				(ground.get("meta") as Dictionary)["holes"] = [H]
			(ground.get("meta") as Dictionary)["streams_lines"] = town.call("open_rills", (ground.get("meta") as Dictionary).get("streams_lines", []))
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
	stats["vault_ground_cut"] = town.call("cut_ground_for_vault", terrain_root)
	town.call("build_vault_hole_collision", terrain_root)
	metrics["town_ms"] = Time.get_ticks_msec() - t1
	var t2 := Time.get_ticks_msec()
	harbour = BpHarbour.new()
	harbour.build(town_root, town)
	town.set("harbour", harbour)
	metrics["harbour_ms"] = Time.get_ticks_msec() - t2
	for k2: String in town.stats.keys():
		stats[k2] = town.stats[k2]
	for k3: String in (harbour.get("stats") as Dictionary).keys():
		stats["harbour_" + k3] = (harbour.get("stats") as Dictionary)[k3]


func _setup_crowd() -> void:
	if not metrics.get("town_loaded", false) or _cli_no_sim:
		return
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "EsperSimCrowd"
		crowd.mode = "esper"
		crowd.ground_fn = Callable(self, "height_at")
		crowd.set("cloth_hero_dist", 0.0)


## the sim layer when it is there (bp_sim_layer.gd, Esper's API), on the crowd; then the interiors (the bunks under its beds)
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false) or not metrics.get("ground_loaded", false):
		return
	var t2 := Time.get_ticks_msec()
	if not _cli_no_sim and ResourceLoader.exists(SIM_LAYER):
		var S: Script = load(SIM_LAYER)
		if S != null and S.can_instantiate():
			sim = S.new()
			sim.name = "BpSim"
			people_root.add_child(sim)
			var d0: float = _cli_day if _cli_day >= 0.0 else float(sky.day)
			var h0: float = _cli_hour if _cli_hour >= 0.0 else float(sky.hour)
			sim.call("setup_simulation", town, ground, d0, h0, crowd)
			if crowd != null:
				people_root.add_child(crowd)
			metrics["sim_layer"] = SIM_LAYER
	if sim == null and crowd != null:
		crowd.free()
		crowd = null
	metrics["sim_ms"] = Time.get_ticks_msec() - t2
	var t3 := Time.get_ticks_msec()
	interiors = BpInteriors.new()
	interiors.build(town_root, town, sim)
	metrics["interiors_ms"] = Time.get_ticks_msec() - t3
	for k: String in (interiors.get("stats") as Dictionary).keys():
		if k != "records":
			stats["interiors_" + k] = (interiors.get("stats") as Dictionary)[k]


## the isle's plants (bp_flora.gd) in the place of Esper's desert
func _setup_desert() -> void:
	if _cli_no_desert or _cli_no_flora or not metrics.get("ground_loaded", false) or not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	flora = BpFlora.new()
	flora.name = "IsleFlora"
	flora_root.add_child(flora)
	flora.setup(self, ground, cam)
	desert = flora
	metrics["flora_ms"] = Time.get_ticks_msec() - t0
	for k: String in (flora.get("stats") as Dictionary).keys():
		stats["flora_" + k] = (flora.get("stats") as Dictionary)[k]


func _setup_hud() -> void:
	host = BpHost.new()
	host.name = "BpHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## the talk window over the crowd, and the port's heroes (bp_heroes.gd) when the sim layer and they are there
func _setup_talk() -> void:
	if crowd == null or sim == null:
		return
	talk = KratorNpcTalk.new()
	talk.name = "Talk"
	add_child(talk)
	talk.call("setup", crowd, cam, null)
	talk.set("sim_layer", sim)
	if sim.has_signal("hero_recruited"):
		sim.connect("hero_recruited", _on_hero_recruited)
	if sim.has_signal("body_made"):
		sim.connect("body_made", _on_body_made)
	if sim.has_signal("raid_struck"):
		sim.connect("raid_struck", _on_raid_struck)
	if ResourceLoader.exists(HEROES):
		var Hs: Script = load(HEROES)
		if Hs != null and Hs.can_instantiate():
			heroes = Hs.new()
			people_root.add_child(heroes)
			heroes.call("setup", self, sim, talk)


func _on_hero_recruited(ci: int) -> void:
	if sim != null and sim.has_method("hero_index") and ci == int(sim.call("hero_index", "kamal")):
		start_raid_with_kamal()
	else:
		start_defence(ci)


## the party stands on what is drawn, as the captain who joins it and all the town do: on the quay's deck, not on the ground under it
func _make_party(hero_id: String, who: Dictionary = {}) -> void:
	super._make_party(hero_id, who)
	if sim != null and sim.get("footing") != null:
		var floor_y := Callable(sim, "foot_y")
		party.set("ground_y", floor_y)
		for m: Node3D in party.get("members"):
			m.set("ground_y", floor_y)


# ------------------------------------------------------------------------------------------------------------ the vault
## under the ground is allowed in the sea vault (under its dome) and along the bolt-hole (within its width, under its crown)
func _under_ground_ok(p: Vector3) -> bool:
	if town == null:
		return false
	var v: Dictionary = town.get("vault")
	if not v.is_empty():
		var roof: float = float(town.call("vault_roof_y", p.x, p.z))
		if roof > -INF and p.y < roof + 1.0:
			return true
	var b: Dictionary = town.get("bolt")
	if not b.is_empty():
		var pts: Array = b["pts"]
		var q := Vector2(p.x, p.z)
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var c := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, c)) < float(b.get("widthM", 11.0)) * 0.5 + 1.0 and p.y < float(b.get("crownY", 9.5)) + 1.0:
				return true
	return false


## the walker set down on what is under it: a walked-in room's floor, a landing's deck, else the first solid face down from 3 m over
## the ground (a terrace, the stair), else the ground
func _place_walker(x: float, z: float) -> void:
	var y: float = height_at(x, z) + 0.6
	if town != null:
		for L_v: Variant in (town.call("_plan_lots") as Array):
			var L: Dictionary = L_v
			if not (town.get("walk_in_lots") as Dictionary).has(str(L["id"])):
				continue
			var ib: Array = town.call("_interior_box", L)
			if ib.size() < 6:
				continue
			var ry: float = float(L.get("ry", 0.0))
			var d := Vector2(x - float(L["x"]), z - float(L["z"]))
			var u: float = d.x * cos(ry) - d.y * sin(ry)
			var v: float = d.x * sin(ry) + d.y * cos(ry)
			if u > float(ib[0]) and u < float(ib[3]) and v > float(ib[2]) and v < float(ib[5]):
				y = float(L["y"]) + float(ib[1]) + 0.08
	if y == height_at(x, z) + 0.6 and is_inside_tree():
		var ss := get_world_3d().direct_space_state
		var g := height_at(x, z)
		if town != null and KKitSolids.set_down(walker, town.call("_plan_lots"), town.get("LANDINGS"), x, z, g + 3.0):
			y = walker.global_position.y
		else:
			var hit := ss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, g + 3.0, z), Vector3(x, g - 4.0, z)))
			if not hit.is_empty():
				y = (hit["position"] as Vector3).y + 0.05
	walker.global_position = Vector3(x, y, z)
	walker.velocity = Vector3.ZERO
	_vel_y = 0.0


func _min_walker_y(x: float, z: float) -> float:
	if town != null and bool(town.call("in_vault", x, z)):
		# (height_at says the gallery's height all over the sea vault: its wharf, the beach at its mouth and its bed are lower)
		return float(town.call("vault_bed")) - 2.0
	return height_at(x, z) - 2.0


# ------------------------------------------------------------------------------------------------------------ the view
## the walker starts at the head of the cliff stair, looking down it over the Kettle
func _apply_initial_view() -> void:
	if shot_pois_dir != "":
		_batch_jobs = []
		var i := 0
		for p_v: Variant in site_pois():
			var P: Dictionary = p_v
			var slug := str(P["label"]).to_lower().replace(" (walk)", "").replace("'", "").replace(",", "").replace(" ", "_").left(40)
			var J := {"out": shot_pois_dir.path_join("%02d_%s.png" % [i, slug]), "hour": float(P.get("hour", shot_hour)), "wait": 60}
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
	if _cli_walk.x == INF:
		var s := stair_head()
		_cli_walk = Vector2(s.x, s.z)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(float(s.w))
	super._apply_initial_view()


## the head of the cliff stair, a few metres back from its first step: (x, y, z, yaw degrees looking down it)
func stair_head() -> Vector4:
	if town != null:
		for w_v: Variant in ((town.get("laid") as Dictionary).get("ways", []) as Array):
			var w: Dictionary = w_v
			if str(w.get("cls", "")) == "stair":
				var p: Array = w["pts"]
				var a := Vector2(float(p[0][0]), float(p[0][1]))
				var b := Vector2(float(p[1][0]), float(p[1][1]))
				var d := (b - a).normalized()
				# back from the head up to 6 m, short of any house (a lot may stand close behind it); else on its top step
				var s := a + d * 1.0
				for k: float in [6.0, 4.5, 3.0, 2.0]:
					var c := a - d * k
					if not bool(town.call("in_lot", c.x, c.y, 0.6)):
						s = c
						break
				return Vector4(s.x, height_at(s.x, s.y), s.y, rad_to_deg(atan2(-d.x, -d.y)))
	return Vector4(0.0, height_at(0.0, -400.0), -400.0, 180.0)


func _fixed(kind: String) -> Dictionary:
	for f_v: Variant in ((town.get("laid") as Dictionary).get("fixed", []) as Array):
		if str((f_v as Dictionary).get("kind", "")) == kind:
			return f_v
	return {}


## the places of note (the host's menu and --shot-pois), found on the laid town and the ground (a re-bake moves them with it)
func site_pois() -> Array:
	var out: Array = []
	if town == null or not metrics.get("town_loaded", false):
		return out
	var laid: Dictionary = town.get("laid")
	var ex: Dictionary = laid.get("extras", {}) if laid.get("extras") is Dictionary else {}
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var sh := stair_head()
	out.append({"label": "The rim and the Kettle from above", "eye": Vector3(260.0, 260.0, 380.0), "target": Vector3(-80.0, 80.0, -300.0)})
	out.append({"label": "The head of the cliff stair (walk)", "walk": true, "walk_pos": Vector3(sh.x, 0.0, sh.z), "yaw_deg": sh.w, "pitch_deg": -12.0})
	var cit := _fixed("citadel")
	if not cit.is_empty():
		var cx := float(cit["x"])
		var cz := float(cit["z"])
		out.append({"label": "Bare-Stone Head and the Council of Bare Lintels", "eye": Vector3(cx + 70.0, y.call(cx, cz) + 26.0, cz + 80.0), "target": Vector3(cx, y.call(cx, cz) + 8.0, cz)})
	var gt := _fixed("gong_tower")
	if not gt.is_empty() and gt.get("gong") is Dictionary:
		var g: Dictionary = gt["gong"]
		var gx := float(g["x"])
		var gz := float(g["z"])
		var gy: float = y.call(gx, gz)
		var yaw := float(g.get("yaw", 0.0))
		var nrm := Vector2(sin(yaw), cos(yaw))
		# square to the disc, from whichever face has no house between (the beacon tower stands beside it)
		var eye := Vector3(gx + nrm.x * 16.0, gy + 6.0, gz + nrm.y * 16.0)
		for sg: float in [1.0, -1.0]:
			for dd: float in [16.0, 12.0, 20.0]:
				var ok_all := true
				for k in range(1, 5):
					var q := Vector2(gx, gz) + nrm * sg * dd * float(k) / 4.0
					if k > 1 and bool(town.call("in_lot", q.x, q.y, 1.0)):
						ok_all = false
						break
				if ok_all:
					eye = Vector3(gx + nrm.x * sg * dd, gy + 5.0, gz + nrm.y * sg * dd)
					break
			if eye.distance_to(Vector3(gx + nrm.x * 16.0, gy + 6.0, gz + nrm.y * 16.0)) > 0.1:
				break
		eye.y = maxf(eye.y, float(y.call(eye.x, eye.z)) + 1.7)
		out.append({"label": "The tsunami gong", "eye": eye, "target": Vector3(gx, gy + 4.0, gz)})
	out.append({"label": "The Kettle from the rim", "eye": Vector3(sh.x + 20.0, sh.y + 14.0, sh.z + 30.0), "target": Vector3(0.0, 0.0, 200.0)})
	var q: Dictionary = ex.get("quay", {})
	if q.has("edge"):
		out.append({"label": "The quay and the hoists' feet", "eye": Vector3(-30.0, 16.0, -30.0), "target": Vector3(-60.0, 6.0, -150.0)})
		out.append({"label": "On the quay (walk)", "walk": true, "walk_pos": Vector3(-20.0, 0.0, -112.0), "yaw_deg": 90.0, "pitch_deg": -2.0})
	for h_v: Variant in (town.get("hoist_recs") as Array):
		var H: Dictionary = h_v
		var hx := float(H["x"])
		var zm := (float(H["zb"]) + float(H["zt"])) * 0.5
		var ym := (float(H["ybot"]) + float(H["ytop"])) * 0.5
		out.append({"label": "Hoist %s" % str(H["id"]).trim_prefix("hoist_"), "eye": Vector3(hx + 46.0, ym + 22.0, zm + 70.0), "target": Vector3(hx, ym - 4.0, zm)})
	if ex.get("vault") is Dictionary:
		var V: Dictionary = ex["vault"]
		var vx := float(V["cx"])
		var vz := float(V["cz"])
		out.append({"label": "Inside the sea vault", "eye": Vector3(vx + float(V["rx"]) * 0.55, float(V.get("galleryY", 5.2)) + 2.2, vz + 6.0), "target": Vector3(vx - float(V["rx"]) * 0.6, 2.0, vz - 2.0)})
		var m: Dictionary = V.get("mouth", {})
		if not m.is_empty():
			out.append({"label": "The vault's mouth from the water", "eye": Vector3(float(m["x"]) + 60.0, 6.0, float(V["cz"]) + 20.0), "target": Vector3(float(m["x"]) - 10.0, 6.0, float(V["cz"]))})
	if ex.get("boom") is Dictionary:
		var B: Dictionary = ex["boom"]
		var bz := float(B["a"][1])
		out.append({"label": "The jaws and the chain boom", "eye": Vector3(30.0, 18.0, bz - 70.0), "target": Vector3(0.0, 2.0, bz)})
	out.append({"label": "The west rampart shore", "eye": Vector3(-560.0, y.call(-560.0, -420.0) + 30.0, -300.0), "target": Vector3(-820.0, y.call(-820.0, -500.0), -520.0)})
	var c_lot: Dictionary = town.call("council_lot")
	if not c_lot.is_empty():
		out.append({"label": "In the Council's counting-court (walk)", "walk": true, "walk_pos": Vector3(float(c_lot["x"]), 0.0, float(c_lot["z"])), "yaw_deg": rad_to_deg(float(c_lot.get("ry", 0.0))), "pitch_deg": -8.0})
	var f_lot: Dictionary = town.call("factor_lot")
	if not f_lot.is_empty():
		out.append({"label": "In the factor's counting house (walk)", "walk": true, "walk_pos": Vector3(float(f_lot["x"]), 0.0, float(f_lot["z"])), "yaw_deg": rad_to_deg(float(f_lot.get("ry", 0.0))), "pitch_deg": -8.0})
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) == "avenue":
			var p: Array = w["pts"]
			var a := Vector2(float(p[0][0]), float(p[0][1]))
			var b := Vector2(float(p[1][0]), float(p[1][1]))
			out.append({"label": "A rim avenue (walk)", "walk": true, "walk_pos": Vector3(a.x, 0.0, a.y), "yaw_deg": rad_to_deg(atan2(-(b.x - a.x), -(b.y - a.y))), "pitch_deg": -3.0})
			break
	return out


## the ground, or under the rock the floor one stands on there (the vault's gallery, the bolt-hole's towpath): the sim's
## heroes are stood at height_at, and the turncoat stands in the vault
func height_at(x: float, z: float) -> float:
	if town != null:
		var f: float = float(town.call("floor_at", x, z))
		if not is_nan(f):
			return f
	return super.height_at(x, z)


## Esper's defence and raid, worded for the port (the sim layer runs them: the cutter in the jaws, the passage)
func start_defence(ci: int) -> Dictionary:
	var r: Dictionary = super.start_defence(ci)
	if party_hud != null:
		party_hud.call("say", "Dò-wen joins you. The Censorate's cutter is in the jaws: to the manifest shed.")
	return r


func start_raid_with_kamal() -> Dictionary:
	var r: Dictionary = super.start_raid_with_kamal()
	if party_hud != null and not r.is_empty():
		party_hud.call("say", "Mì-sà Hèn's men go through the passage now: run with them.")
	return r
