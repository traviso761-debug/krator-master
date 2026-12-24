extends SceneTree
## HOW LONG A PLACE TAKES TO COME TO REST. A picture of a batch is taken so many frames after the camera arrives, and what is only taken once
## (a room's reflections: a probe is drawn over fourteen frames, one probe after another, and only when it has been seen) may not be there
## yet. This goes from view to view of a batch as the batch does, stays longer, and prints every few frames how bright each crop is and how
## much of the picture has changed since the last look: a place that is still moving after its picture was taken says so here.
##
##   godot --rendering-driver vulkan --path godot --resolution 320x180 --script res://sanctum/tools/settle.gd -- --zones=<its and its
##       neighbours'> --job=<file.json> [--frames=160] [--every=8] [--out=<folder>]
##
## The file is a list of {zone, eye, at, fov, crops: [[x0, y0, x1, y1], ...] in parts of the picture (0 to 1), frames}; `eye` and `at` in
## the world. The first and the last look at each view are kept in the folder.

const Host := preload("res://sanctum.gd")
var host: Node3D = null
var views: Array = []
var every := 8
var most := 160
var out := ""
var n := -12
var v := {}
var i := -1
var was: Image = null
var line := ""


func _arg(k: String, d := "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _initialize() -> void:
	views = JSON.parse_string(FileAccess.get_file_as_string(_arg("job")))
	every = int(_arg("every", "8"))
	most = int(_arg("frames", "160"))
	out = _arg("out")
	host = Host.new()
	root.add_child(host)


func _next() -> void:
	i += 1
	if i >= views.size():
		quit()
		return
	v = views[i]
	n = 0
	was = null
	var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
	var a := Vector3(v["at"][0], v["at"][1], v["at"][2])
	host.set("walk_mode", false)
	(host.get("cam") as Camera3D).fov = float(v.get("fov", 72.0))
	host.call("_look_from", e, a)
	print("SETTLE view %d, %s at %s" % [i, v["zone"], e.snapped(Vector3.ONE * 0.1)])


func _process(_d: float) -> bool:
	for c: Node in host.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	n += 1
	if v.is_empty():
		if n >= 0:
			_next()
		return false
	if n % every == 0 or n == int(v.get("frames", most)):
		_look()
	if n >= int(v.get("frames", most)):
		_next()
	return false


func _look() -> void:
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	var w := im.get_width()
	var h := im.get_height()
	var t := ""
	for c: Array in v.get("crops", [[0.0, 0.0, 1.0, 1.0]]):
		var s := 0.0
		var m := 0
		for y in range(int(float(c[1]) * h), int(float(c[3]) * h), 2):
			for x in range(int(float(c[0]) * w), int(float(c[2]) * w), 2):
				s += im.get_pixel(x, y).get_luminance()
				m += 1
		t += "  %6.2f" % (s / maxf(m, 1) * 255.0)
	var diff := 0.0
	var far := 0
	var m := 0
	if was != null:
		for y in range(0, h, 3):
			for x in range(0, w, 3):
				var d := absf(im.get_pixel(x, y).get_luminance() - was.get_pixel(x, y).get_luminance()) * 255.0
				diff += d
				far += 1 if d > 6.0 else 0
				m += 1
	print("SETTLE  frame %4d  crops%s   changed since: mean %.2f, plainly %.2f%% of it" % [n, t, diff / maxf(m, 1), 100.0 * far / maxf(m, 1)])
	if out != "" and (was == null or n + every > int(v.get("frames", most))):
		im.save_png("%s/settle_%d_%04d.png" % [out, i, n])
	was = im
