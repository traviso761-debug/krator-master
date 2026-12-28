extends SceneTree
## Skywatch's serai with its people at their `market` stops, for the eye (crowd_activity_test.gd holds the numbers).
## Windowed, on the GPU, from the repo root:
##   python3 tools/harness.py lock --desc "crowd activity shots" --priority --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/crowd_activity_shots.gd -- --out=<folder>
## In play Skywatch's town sim moves its people and fills their hands itself; here it is left out and the scripted crowd walks
## its waypoints (KratorSimCrowd.step_crowd): the same people in the same places on every run, so two runs can be laid side by
## side. One picture for each line of SHOTS, in the order of their seconds. Whoever's clothes are not in the checkout
## (data/characters/pieces is not in git) is left out.
const HOUR := 11.0
const STEP := 0.05
# [name, seconds into the round, eye, looked at, fov]
const SHOTS := [
	["1-serai", 12.5, Vector3(48.0, 4.5, 230.0), Vector3(44.0, 3.7, 232.8), 50.0],
	["2-merchant", 12.5, Vector3(45.6, 4.4, 230.9), Vector3(43.2, 3.85, 231.6), 45.0],
	["3-merchant", 12.5, Vector3(46.7, 4.4, 232.3), Vector3(44.7, 3.85, 234.0), 45.0],
]
const SETTLE := 6     # frames drawn before a picture is taken
var sw: Node3D = null
var crowd: KratorSimCrowd = null
var cam: Camera3D = null
var out_dir := ""
var clock := 0.0
var shot := 0
var wait := -1


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	root.disable_3d = true     # (until the camera stands where the first picture is taken)
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	sw.set("enable_placeholder_crowd", false)
	root.add_child(sw)


func _process(_dt: float) -> bool:
	if crowd == null:
		if sw.get("cam") == null:
			return false
		cam = sw.get("cam")
		sw.set_process(false)
		sw.set_physics_process(false)
		(sw.get("host_ui") as Node).set("visible", false)
		(sw.get("sky") as Object).set("hour", HOUR)
		sw.set("clock_rate", 0.0)
		sw.set("sim_layer", null)
		sw.call("_process", 0.1)     # (one step of its own, for the sun and the lamps of that hour)
		crowd = KratorSimCrowd.make_skywatch(Callable(sw, "height_at"))
		crowd.external_sim_driven = true     # (nothing but the loop below moves them)
		crowd.current_hour = HOUR
		root.add_child(crowd)
		crowd.flush_spawns()
		for e: Dictionary in crowd.npcs:
			if e["fig"] is KCharFigure and KChar.item((e["fig"] as KCharFigure).record, (e["fig"] as KCharFigure).kit, "torso") == null:
				(e["fig"] as Node3D).visible = false
		return false
	if shot >= SHOTS.size():
		quit(0)
		return true
	var s: Array = SHOTS[shot]
	if wait < 0:
		while clock < float(s[1]):
			crowd.step_crowd(STEP, HOUR, 0.0, s[2])
			clock += STEP
		cam.global_position = s[2]
		cam.look_at(s[3])
		cam.fov = s[4]
		root.disable_3d = false
		for e: Dictionary in crowd.npcs:
			var d := (e["world_pos"] as Vector3).distance_to(s[3])
			if d < 6.0 and (e["fig"] as Node3D).visible:
				print("%s: %s at %s %s, clip %s, holding %s" % [s[0], e["id"], (e["world_pos"] as Vector3).snappedf(0.1), "walks" if e["moving"] else "stands",
					(e["fig"].get("player") as AnimationPlayer).current_animation, e["fig"].get("held")])
		wait = SETTLE
		return false
	wait -= 1
	if wait == 0:
		var path := "%s/%s.png" % [out_dir, s[0]]
		root.get_texture().get_image().save_png(path)
		print("saved ", path)
		wait = -1
		shot += 1
	return false
