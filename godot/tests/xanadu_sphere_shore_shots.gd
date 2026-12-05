extends SceneTree
## The Xanadu sphere's shore cells (xanadu_sphere.gd), as drawn: GPU shots of two former pits, and the frame-time cost.
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_sphere_shore_shots.gd -- --out=<dir>
##   (add --shore-sub=0 for the plain step-2 mesh: the same views and the same timing, for the comparison)
## Views: pit-a (the plain mesh's worst pit, on the high lake east of the Catch), pit-b (a pit on the shore west of
## Erehwon's bay), each from the water 900 m off and 60 m over the lake, looking inland; pit-a-high from 2 km and 600 m up.
## Timing: the GPU and CPU render time over 240 frames at pit-a-high and at a wide view (vsync off).

const SETTLE := 60
const VIEW_FRAMES := 20
const TIME_FRAMES := 240
const PITS := {"pit-a": Vector2(1255875.0, 495625.0), "pit-b": Vector2(944625.0, 519875.0)}

var out_dir := ""
var tag := "refined"
var host: Node = null
var cam: Camera3D = null
var views: Array = []
var timings: Array = []
var vi := 0
var wait := 0
var phase := 0
var acc_gpu := 0.0
var acc_cpu := 0.0
var acc_n := 0
var t_start := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		if a == "--shore-sub=0":
			tag = "plain"
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-sphere-shores")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	DisplayServer.window_set_size(Vector2i(1600, 900))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	host = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _ground(x: float, z: float) -> float:
	return maxf(float(host.call("drawn_height_at", x, z)), float(host.call("drawn_water_at", x, z)))


## the way inland: up the coast field's slope
func _inland(p: Vector2) -> Vector2:
	var d := 200.0
	var g := Vector2(float(host.call("coast_c_at", p.x + d, p.y)) - float(host.call("coast_c_at", p.x - d, p.y)),
		float(host.call("coast_c_at", p.x, p.y + d)) - float(host.call("coast_c_at", p.x, p.y - d)))
	return g.normalized() if g.length() > 0.0 else Vector2(1.0, 0.0)


func _plan() -> void:
	var first := true
	for k: String in PITS:
		var p: Vector2 = PITS[k]
		var dir := _inland(p)
		var gy := float(host.call("drawn_height_at", p.x, p.y))
		print("%s %s: coast %.0f m, drawn ground %.1f, drawn water %.1f (%s mesh)" % [k, p, float(host.call("coast_c_at", p.x, p.y)),
			gy, float(host.call("drawn_water_at", p.x, p.y)), tag])
		# aimed at the lake level over the point, so the plain and refined runs frame the same view
		var wy := float(host.call("drawn_water_at", p.x, p.y))
		var c1 := p - dir * 900.0
		views.append([k, Vector3(c1.x, wy + 60.0, c1.y), Vector3(p.x, wy, p.y)])
		if first:
			var c2 := p - dir * 2000.0
			views.append([k + "-high", Vector3(c2.x, wy + 600.0, c2.y), Vector3(p.x, wy, p.y)])
			first = false
	cam = Camera3D.new()
	cam.near = 0.3
	cam.far = 200000.0
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true
	RenderingServer.viewport_set_measure_render_time(root.get_viewport().get_viewport_rid(), true)
	var a: Vector2 = PITS["pit-a"]
	var ay := float(host.call("drawn_height_at", a.x, a.y))
	timings.append(["pit-a-high", views[1][1], views[1][2]])
	timings.append(["wide", Vector3(a.x - 40000.0, ay + 15000.0, a.y + 30000.0), Vector3(a.x, ay, a.y)])


func _process(_delta: float) -> bool:
	if phase == 0:
		wait += 1
		if wait < SETTLE:
			return false
		_plan()
		phase = 1
		wait = 0
		return false
	if phase == 1:
		if vi >= views.size():
			phase = 2
			vi = 0
			wait = 0
			return false
		var v: Array = views[vi]
		if wait == 0:
			cam.global_position = v[1]
			cam.look_at(v[2], Vector3.UP)
		wait += 1
		if wait >= VIEW_FRAMES:
			var path := out_dir.path_join("%s-%s.png" % [String(v[0]), tag])
			root.get_viewport().get_texture().get_image().save_png(path)
			print("shot %s" % path)
			vi += 1
			wait = 0
		return false
	if vi >= timings.size():
		var tris: int = (host.get("terrain") as MeshInstance3D).mesh.surface_get_array_index_len(0) / 3
		print("terrain triangles (%s): %d" % [tag, tris])
		print("xanadu_sphere_shore_shots: done (%s)" % tag)
		return true
	var t: Array = timings[vi]
	if wait == 0:
		cam.global_position = t[1]
		cam.look_at(t[2], Vector3.UP)
		acc_gpu = 0.0
		acc_cpu = 0.0
		acc_n = 0
	wait += 1
	if wait == VIEW_FRAMES:
		t_start = Time.get_ticks_usec()
	if wait > VIEW_FRAMES:
		var vp := root.get_viewport().get_viewport_rid()
		acc_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		acc_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
		acc_n += 1
	if wait >= VIEW_FRAMES + TIME_FRAMES:
		var wall := float(Time.get_ticks_usec() - t_start) / 1000.0 / float(TIME_FRAMES)
		print("timing %s (%s): gpu %.3f ms, cpu %.3f ms, wall %.3f ms a frame over %d frames" % [String(t[0]), tag,
			acc_gpu / acc_n, acc_cpu / acc_n, wall, acc_n])
		vi += 1
		wait = 0
	return false
