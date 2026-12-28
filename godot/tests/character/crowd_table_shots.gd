extends SceneTree
## People of a town's scripted crowd at their `idle` and `market` stops, for the eye (crowd_table_test.gd and crowd_activity_test.gd hold
## the numbers). Windowed, from the repo root:
##   python3 tools/harness.py lock --priority --lane rtx --desc "crowd shots" -- <godot> --path godot --resolution 960x720 --script res://tests/character/crowd_table_shots.gd -- --town=skywatch --out=<folder>
## (or --town=longsong). In play Skywatch's town sim moves its people and says what they do; here it is left out, and the scripted crowd
## walks its stops (KratorSimCrowd.step_crowd), the same people in the same places at the same moments on every run, so that two runs can
## be laid side by side. One picture for each line of SHOTS; only the people in them are dressed, and who comes within NEAR of them; a
## figure whose clothes are not in the checkout is left out. Longsong's ground is the open world's (KratorWorldStream) with only the
## chunk and the town under the pictures loaded, without its trees, under a plain sky: the walk (walk.tscn) keeps 20 km of it, over 10 GB.

const STEP := 0.05
const AFTER := 1.1                          # seconds after they have come to the stop, or in the middle of a clip that is over by then
const FRAMES := 6                           # drawn before a picture is taken
const NEAR := 7.0                           # metres
## town -> [person, the act of the stop, degrees the camera stands to the right of where they face, metres off]
const SHOTS := {
	"skywatch": [
		["sw_town_xanadu_1", "market", 30.0, 3.2],
		["sw_town_spice_2", "market", -35.0, 3.2],
		["sw_town_weaver_1", "market", 40.0, 3.2],
		["sw_town_cempu_2", "idle", 25.0, 3.2],
		["sw_town_guard_2", "idle", -25.0, 3.2],
		["sw_town_xanadu_3", "idle", 25.0, 3.2],
	],
	"longsong": [
		["ls_monk_tea_1", "market", 35.0, 3.2],
		["ls_monk_tea_1", "idle", -30.0, 3.2],
		["ls_monk_tea_2", "idle", 30.0, 3.2],
		["ls_gate_warden_1", "idle", 25.0, 3.2],
		["ls_bridge_pilgrim_1", "idle", -25.0, 3.2],
	],
}
const HOUR := {"skywatch": 11.0, "longsong": 10.0}
const LONGSONG := "res://data/world-oidong-highrift/index.json"

var town := "skywatch"
var out_dir := ""
var scene: Node3D = null
var stream: KratorWorldStream = null        # Longsong's
var cam: Camera3D = null
var crowd: KratorSimCrowd = null
var shot := 0
var wait := FRAMES                          # (the first of them for the colliders, which the people's floor is found on)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--town="):
			town = a.trim_prefix("--town=")
	root.disable_3d = true                  # (until the camera stands where the first picture is taken)
	if town == "skywatch":
		scene = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
		scene.set("enable_placeholder_crowd", false)
	else:
		scene = Node3D.new()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	if crowd == null:
		if town == "longsong":
			_open_longsong()
		elif scene.get("cam") != null:
			_open_skywatch()
		if crowd != null:
			_dress(root if stream == null else stream)
		return false
	if shot >= SHOTS[town].size():
		quit(0)
		return true
	var s: Array = SHOTS[town][shot]
	wait -= 1
	if wait == 0 and root.disable_3d:
		_stand(s)
	elif wait == 0:
		var path := "%s/%s-%d-%s-%s.png" % [out_dir, town, shot + 1, s[1], s[0]]
		root.get_texture().get_image().save_png(path)
		print("saved ", path)
		shot += 1
		if shot < SHOTS[town].size():
			_stand(SHOTS[town][shot])
	return false


## the crowd walks on until the person of this picture stands at the stop it is of, and the camera goes there
func _stand(s: Array) -> void:
	var e := _person(s[0])
	while not _stands_at(e, s[1]):
		crowd.step_crowd(STEP, HOUR[town], 0.0, _at(e))
	_look(e, s[2], s[3])
	root.disable_3d = false
	wait = FRAMES
	print("%s at %s, clip %s, holding %s" % [s[0], s[1], (e["fig"].get("player") as AnimationPlayer).current_animation, e["fig"].get("held")])


## Skywatch's own scene, its clock and its town sim stopped
func _open_skywatch() -> void:
	scene.set_process(false)
	scene.set_physics_process(false)
	(scene.get("host_ui") as Node).set("visible", false)
	(scene.get("sky") as Object).set("hour", HOUR[town])
	scene.set("clock_rate", 0.0)
	scene.set("sim_layer", null)
	scene.call("_process", 0.1)             # (one step of its own, for the sun and the lamps of that hour)
	cam = scene.get("cam")
	crowd = KratorSimCrowd.make_skywatch(Callable(scene, "height_at"))


func _open_longsong() -> void:
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_SKY
	we.environment.sky = Sky.new()
	we.environment.sky.sky_material = ProceduralSkyMaterial.new()
	we.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	scene.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	scene.add_child(sun)
	stream = KratorWorldStream.open(LONGSONG)
	stream.collide = true                   # (the people's floor is found on the colliders)
	stream.threaded = false
	stream.auto_places = true
	stream.villages_enabled = false
	stream.flora_enabled = false
	scene.add_child(stream)
	stream.update(Vector2(KratorSimCrowd.LS_AT.x, KratorSimCrowd.LS_AT.z), 10.0, 20.0)
	cam = Camera3D.new()
	cam.far = 4000.0
	scene.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.make_oidong(stream)


## the people of the pictures (chosen before the crowd is in the tree, where it dresses its first ones), and nothing but _stand moves them
func _dress(at: Node) -> void:
	crowd.external_sim_driven = true
	crowd.spawn_specs = crowd.spawn_specs.filter(_is_seen)
	at.add_child(crowd)
	crowd.flush_spawns()
	for e: Dictionary in crowd.npcs:
		if e["fig"] is KCharFigure and KChar.item((e["fig"] as KCharFigure).record, (e["fig"] as KCharFigure).kit, "torso") == null:
			(e["fig"] as Node3D).visible = false
	print("%s: %d people" % [town, crowd.npcs.size()])


## whether one of the pictures is of this person, or of somebody at whose stop they come by
func _is_seen(spec: Dictionary) -> bool:
	for s: Array in SHOTS[town]:
		if s[0] == spec["id"]:
			return true
		for of: Dictionary in crowd.spawn_specs:
			if of["id"] != s[0]:
				continue
			for there: Dictionary in of["schedules"]["day"]:
				if there.get("act") == s[1] and (spec["schedules"]["day"] as Array).any(func(w: Dictionary) -> bool: return (w["pos"] as Vector3).distance_to(there["pos"]) < NEAR):
					return true
	return false


func _person(id: String) -> Dictionary:
	for e: Dictionary in crowd.npcs:
		if String(e["id"]) == id:
			return e
	return {}


func _at(e: Dictionary) -> Vector3:
	return e["reg_pos"] if crowd.mode == "oidong" else e["world_pos"]


## whether somebody has stood for AFTER seconds at a stop that says this (e["_stood"] counts them), or is in the middle of a short clip there:
## a reach for something on a table takes 0.8 s, and then they stand until the next
func _stands_at(e: Dictionary, act: String) -> bool:
	var stop: Dictionary = (e["schedules"][e["active_sched"]] as Array)[int(e["wp_idx"])]
	e["_stood"] = 0.0 if bool(e["moving"]) or String(stop.get("act", "")) != act or e.get("_stop") != stop["pos"] else float(e.get("_stood", 0.0)) + STEP
	e["_stop"] = stop["pos"]
	var clip: AnimationPlayer = e["fig"].get("player")
	var short: bool = clip.current_animation != "" and clip.current_animation_length < 2.0 * AFTER
	return float(e["_stood"]) >= AFTER or (float(e["_stood"]) > 0.0 and short and clip.current_animation_position > 0.5 * clip.current_animation_length)


func _look(e: Dictionary, aside: float, off: float) -> void:
	var way := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, float(e["yaw"]) + deg_to_rad(aside))
	var at := _at(e)
	if stream != null:
		at = stream.local(at.x, at.y, at.z)
	cam.fov = 42.0
	cam.global_position = at + way * off + Vector3.UP * 1.45
	cam.look_at(at + Vector3.UP * 0.95)
