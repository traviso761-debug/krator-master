extends SceneTree
## GPU shots of the Catch-Bowl Twins in the open world (xanadu_open.gd --drawn): the range from above, each cone, and every
## Twins and Catch station from its own builder (xa_twins_sites.gd). Never headless (godot/CLAUDE.md rule 1):
##   python tools/harness.py lock --priority --lane rtx --stall 60 -- <godot> --path godot --script res://tests/xanadu_twins_shots.gd
##     '--' --drawn --out=<dir> [--only=<station>[,<station>]] [--hour=<h>]
## The eyes are set from the drawn ground (height_at) once the stations stand, so they need no heights written in. Each shot waits
## WAIT frames for the ground's chunks round the new eye.

const WAIT := 240
const SKIP_UI := true

var scene: Node3D = null
var frame := 0
var out_dir := ""
var hour := 11.0
var only: Array = []
var jobs: Array = []                   # [name, eye (scene), at (scene)]
var job := -1
var wait := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			only = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--hour="):
			hour = float(a.get_slice("=", 1))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-twins")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if jobs.is_empty():
		var ts: Node = scene.get("twins_sites")
		if ts == null or (ts.get("records") as Array).is_empty():
			if frame > 20000:
				print("FAIL  no Twins stations in the open world")
				quit(1)
			return false
		_make_jobs(ts)
		var sky: Variant = scene.get("sky")
		if sky != null:
			(sky as Object).set("hour", hour)
			(sky as Object).call("_update")
		var host: Variant = scene.get("host")
		if host != null and SKIP_UI:
			(host as Object).call("set_chrome", false)
		_next()
		return false
	wait -= 1
	if wait > 0:
		return false
	var img: Image = root.get_viewport().get_texture().get_image()
	var p: String = out_dir.path_join("%02d-%s.png" % [job, str(jobs[job][0])])
	img.save_png(p)
	print("shot ", p)
	_next()
	return false


func _next() -> void:
	job += 1
	if job >= jobs.size():
		print("%d shots in %s" % [jobs.size(), out_dir])
		quit(0)
		return
	var ts: Node3D = scene.get("twins_sites")
	var eye: Vector3 = ts.to_global(jobs[job][1])
	var at: Vector3 = ts.to_global(jobs[job][2])
	scene.call("_look_from", eye, at)
	scene.set("walk_mode", false)
	wait = WAIT


func _make_jobs(ts: Node) -> void:
	var region: RefCounted = scene.get("region")
	var tw: RefCounted = scene.get("twins_relief")
	var h := func(x: float, z: float) -> float: return float(region.call("height_at", x, z))
	# the cones: the relief's two highest offsets, 3 km (drawn) apart at least
	if tw != null:
		var box: Rect2 = tw.get("box")
		var best: Array = []           # [offset, Vector2]
		var n := 96
		for j: int in n:
			for i: int in n:
				var p := box.position + Vector2((float(i) + 0.5) / n * box.size.x, (float(j) + 0.5) / n * box.size.y)
				best.append([float(tw.call("offset_at", p.x, p.y)), p])
		best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var cones: Array = [best[0][1]]
		for b: Array in best:
			if (b[1] as Vector2).distance_to(cones[0]) > 3000.0:
				cones.append(b[1])
				break
		var mid: Vector2 = (cones[0] + cones[cones.size() - 1]) * 0.5
		var span := maxf((cones[0] as Vector2).distance_to(cones[cones.size() - 1]), 2000.0)
		if only.is_empty() or only.has("range"):
			var e := mid + Vector2(0.9, 1.4).normalized() * span * 1.6
			jobs.append(["range", Vector3(e.x, h.call(mid.x, mid.y) + span * 0.75, e.y), Vector3(mid.x, h.call(mid.x, mid.y), mid.y)])
		for ci: int in cones.size():
			if not only.is_empty() and not only.has("cone"):
				continue
			var c: Vector2 = cones[ci]
			var e := c + Vector2(1.0, 0.6).normalized() * 1400.0
			jobs.append(["cone-%d" % ci, Vector3(e.x, h.call(e.x, e.y) + 160.0, e.y), Vector3(c.x, h.call(c.x, c.y) - 40.0, c.y)])
	# the stations: each from 70 m out and 28 m up, at the mean of its builder's elements (the hall: inside, at its floor)
	var by_sid := {}
	for e: Array in ts.call("elements"):
		var look: Node3D = e[3]
		var root_n: Node3D = look.get_node_or_null("TwinsTwoHornsGuidePathsPass")
		if root_n == null:
			root_n = look.get_node_or_null("CatchOasesAndCaravansPass")
		var nd: Node3D = root_n.get_node_or_null(str(e[1])) if root_n != null else null
		if nd == null:
			continue
		var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
		if not by_sid.has(e[0]):
			by_sid[e[0]] = []
		(by_sid[e[0]] as Array).append(q)
	for r: Dictionary in ts.get("records"):
		var sid: String = r["station"]
		if not only.is_empty() and not only.has(sid):
			continue
		var at3 := Vector3(float(r["at"][0]), float(r["at"][1]), float(r["at"][2]))
		if by_sid.has(sid):
			var acc := Vector3.ZERO
			for q: Vector3 in by_sid[sid]:
				acc += q
			at3 = acc / float((by_sid[sid] as Array).size())
		if sid == "route-a-tally-hall":
			jobs.append([sid, at3 + Vector3(14.0, 3.5, 10.0), at3 + Vector3(0.0, 1.0, 0.0)])
			continue
		var d := Vector2(0.8, 0.6)
		var e2 := Vector2(at3.x, at3.z) + d * 70.0
		jobs.append([sid, Vector3(e2.x, maxf(h.call(e2.x, e2.y), at3.y) + 28.0, e2.y), at3])
	print("jobs: ", jobs.size())
