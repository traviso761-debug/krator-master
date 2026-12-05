extends SceneTree
## The Xanadu sphere's lakeside villages, as drawn (krator/xanadu_sphere_populator.gd): GPU shots, never headless.
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_sphere_village_shots.gd -- --out=<dir>
## Views: quay (Erehwon's shore at 1.7 m, toward the nearest village), quay-high (the same from 60 m), village (a village
## from 140 m away, 30 m up), village-oblique (from 700 m, 250 m up).

const ER_PX := Vector2(841.0, 1507.9)
const SETTLE := 60
const VIEW_FRAMES := 20

var out_dir := ""
var host: Node = null
var pop: Node = null
var cam: Camera3D = null
var views: Array = []
var vi := 0
var wait := 0
var phase := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-sphere-villages")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	DisplayServer.window_set_size(Vector2i(1600, 900))
	host = (load("res://xanadu_sphere.tscn") as PackedScene).instantiate()
	root.add_child(host)


## the drawn ground, or the drawn water where the coarse ground sinks under it (a camera there sees the sheet from below)
func _ground(x: float, z: float) -> float:
	return maxf(float(host.call("drawn_height_at", x, z)), float(host.call("drawn_water_at", x, z)))


func _plan() -> void:
	pop = host.get("populator") as Node
	host.call("fly_to_subregion", "erehwon_vale")
	var er: Vector2 = host.call("px_to_world", ER_PX.x, ER_PX.y)
	# the quay: the shore point nearest Erehwon's pin (coast field between 5 and 40 m)
	var quay := er
	var best := INF
	for r: int in range(1, 160):
		for k: int in range(48):
			var q := er + Vector2(cos(k * TAU / 48.0), sin(k * TAU / 48.0)) * (100.0 * r)
			var c := float(host.call("coast_c_at", q.x, q.y))
			if c > 5.0 and c < 40.0 and q.distance_to(er) < best and not bool(pop.call("under_drawn_water", host, q.x, q.y)):
				best = q.distance_to(er)
				quay = q
		if best < INF:
			break
	var houses: Array = pop.get("_last_houses") as Array
	var near := Vector2.ZERO
	var nd := INF
	for h: Array in houses:
		var p: Vector2 = h[0]
		if p.distance_to(quay) < nd:
			nd = p.distance_to(quay)
			near = p
	print("quay %s (%.0f m from the pin), nearest house %.0f m away, %d houses" % [quay, best, nd, houses.size()])
	var qy := _ground(quay.x, quay.y)
	var ny := _ground(near.x, near.y)
	views.append(["quay", Vector3(quay.x, qy + 1.7, quay.y), Vector3(near.x, ny + 4.0, near.y)])
	views.append(["quay-high", Vector3(quay.x, qy + 60.0, quay.y), Vector3(near.x, ny, near.y)])
	var dir := (near - quay).normalized()
	var v1 := near - dir * 140.0
	views.append(["village", Vector3(v1.x, _ground(v1.x, v1.y) + 30.0, v1.y), Vector3(near.x, ny + 3.0, near.y)])
	var v2 := near - dir * 700.0
	views.append(["village-oblique", Vector3(v2.x, _ground(v2.x, v2.y) + 250.0, v2.y), Vector3(near.x, ny, near.y)])
	# the forest: 140 m from the tree nearest the quay, 20 m up, toward it; and the whole slope from 1.5 km
	# a clump deep in a wood (forest field > 0.7), the one nearest the quay
	var tr_near := quay
	var td := INF
	for c: Vector2 in (pop.get("_last_clumps") as Array):
		if float(pop.call("forest_at", c.x, c.y)) > 0.7 and c.distance_to(quay) < td:
			td = c.distance_to(quay)
			tr_near = c
	print("wood clump %.0f m from the quay (forest %.2f)" % [td, float(pop.call("forest_at", tr_near.x, tr_near.y))])
	var fd := (tr_near - quay).normalized()
	var f1 := tr_near - fd * 140.0
	views.append(["forest", Vector3(f1.x, _ground(f1.x, f1.y) + 20.0, f1.y), Vector3(tr_near.x, _ground(tr_near.x, tr_near.y) + 6.0, tr_near.y)])
	var f2 := tr_near - fd * 1500.0
	views.append(["forest-far", Vector3(f2.x, _ground(f2.x, f2.y) + 120.0, f2.y), Vector3(tr_near.x, _ground(tr_near.x, tr_near.y), tr_near.y)])
	# the same from the other side (the first pair can face a low sun)
	var b1 := tr_near + fd * 140.0
	views.append(["forest-b", Vector3(b1.x, _ground(b1.x, b1.y) + 20.0, b1.y), Vector3(tr_near.x, _ground(tr_near.x, tr_near.y) + 6.0, tr_near.y)])
	var b2 := tr_near + fd * 1500.0
	views.append(["forest-far-b", Vector3(b2.x, _ground(b2.x, b2.y) + 120.0, b2.y), Vector3(tr_near.x, _ground(tr_near.x, tr_near.y), tr_near.y)])
	var f3 := tr_near - fd * 9000.0
	views.append(["forest-high", Vector3(f3.x, _ground(f3.x, f3.y) + 5000.0, f3.y), Vector3(tr_near.x, _ground(tr_near.x, tr_near.y), tr_near.y)])
	cam = Camera3D.new()
	cam.near = 0.3
	cam.far = 200000.0
	cam.fov = 60.0
	root.add_child(cam)
	cam.current = true


func _process(_delta: float) -> bool:
	if phase == 0:
		wait += 1
		if wait < SETTLE:
			return false
		_plan()
		phase = 1
		wait = 0
		return false
	if vi >= views.size():
		print("xanadu_sphere_village_shots: %d shots in %s" % [views.size(), out_dir])
		return true
	var v: Array = views[vi]
	if wait == 0:
		cam.current = true
		cam.global_position = v[1]
		cam.look_at(v[2], Vector3.UP)
	wait += 1
	if wait >= VIEW_FRAMES:
		var img := root.get_viewport().get_texture().get_image()
		var path := out_dir.path_join("%s.png" % String(v[0]))
		img.save_png(path)
		print("shot %s" % path)
		vi += 1
		wait = 0
	return false
