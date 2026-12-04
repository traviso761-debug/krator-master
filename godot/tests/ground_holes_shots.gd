extends SceneTree
## Shots of the ground streaming in after a teleport, windowed, for the eye (godot/CLAUDE.md: looks come from GPU shots):
##   python tools/harness.py lock --lane rtx '--' <godot> --path godot --script res://tests/ground_holes_shots.gd -- --out=<dir>
## The same place twice: away (settled, the tiles let go), the fallback off, away again, then on; each shot a fixed number of
## frames after the jump, RISE m up, looking out over the mid rings. Files: <dir>/<on|off>-f<frame>.png. The check is tests/ground_holes_test.gd; this is the look.

const SHOT_FRAMES := [2, 6, 12, 24, 60]
const JUMPS := [["away", -90000.0, -60000.0, true], ["off", 0.0, 16000.0, false], ["away", 90000.0, 80000.0, true], ["on", 0.0, 16000.0, true]]
## the same place both ways, looking north over Erehwon and its mountains; each "away" settles and lets the tiles go
const HEADING := 0.0
const PITCH := -3.0
const RISE := 400.0

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var frame := 0
var jump_i := -1
var since := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	if out_dir == "":
		print("FAIL give --out=<dir>")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _jump(j: Array) -> void:
	region.set("fallback_on", bool(j[3]))
	scene.call("jump_to", float(j[1]), float(j[2]), RISE, false)
	var cam: Camera3D = scene.get("cam")
	var eye := cam.global_position
	var dir := Vector3(sin(deg_to_rad(HEADING)), tan(deg_to_rad(PITCH)), -cos(deg_to_rad(HEADING)))
	scene.set("walk_mode", false)
	scene.call("_look_from", eye, eye + dir * 12000.0)
	var sky: Object = scene.get("sky")
	sky.set("hour", 12.0)
	sky.call("_update")
	var host: Object = scene.get("host")
	if host != null:
		host.call("set_chrome", false)
	since = 0


func _process(_dt: float) -> bool:
	frame += 1
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		return false
	if frame > 20000:
		print("FAIL timed out")
		quit(1)
		return true
	if jump_i < 0:
		if frame < 30 or not bool(region.call("is_settled")):
			return false
		scene.set("walk_mode", false)
		jump_i = 0
		_jump(JUMPS[0])
		return false
	since += 1
	if String(JUMPS[jump_i][0]) == "away":
		if since < 300 or not bool(region.call("is_settled")):
			return false
		since = 100000
	elif since in SHOT_FRAMES:
		var img := root.get_viewport().get_texture().get_image()
		var f := "%s/%s-f%02d.png" % [out_dir, String(JUMPS[jump_i][0]), since]
		img.save_png(f)
		print("shot ", f, " holes-visible frame ", since, " settled ", bool(region.call("is_settled")))
	if since >= int(SHOT_FRAMES[SHOT_FRAMES.size() - 1]):
		print("  %s: done after %d frames" % [String(JUMPS[jump_i][0]), since])
		jump_i += 1
		if jump_i >= JUMPS.size():
			region.set("fallback_on", true)
			print("ground_holes_shots: done")
			quit(0)
			return true
		_jump(JUMPS[jump_i])
	return false
