extends SceneTree
## a batch of pictures in which lamps called Back... are turned up or down: the picture's name ends in _x05, _x1, _x2 ... (05: half)
var host: Node
var at := -1
var base := {}

func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	root.add_child(host)

var laid := false
var now := {}

func _lay() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--quads="):
			var how := {1: Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1, 4: Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4, 16: Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16, 64: Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_64}
			var q := a.get_slice("=", 1).split(",")
			for i in 4:
				root.get_viewport().set("positional_shadow_atlas_quad_%d" % i, how[int(q[i])])

func _say() -> void:
	if not now.is_empty():
		print("SPLIT %-16s seen %4d  shadows, frame by frame: %s" % [now["name"], now["seen"], " ".join((now["sh"] as Array).map(func(x: int) -> String: return str(x)))])

func _count() -> void:
	var r := root.get_viewport().get_viewport_rid()
	if not now.is_empty():
		now["seen"] = RenderingServer.viewport_get_render_info(r, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		(now["sh"] as Array).append(RenderingServer.viewport_get_render_info(r, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))

func _finalize() -> void:
	_say()

func _process(_dt: float) -> bool:
	if (host.get("zones") as Dictionary).is_empty():
		return false
	if not laid:
		laid = true
		_lay()
	_count()
	var jobs: Array = host.get("_batch_jobs")
	var i := int(host.get("_batch_i"))
	if i == at or i < 0 or i >= jobs.size():
		return false
	at = i
	var nm := str(jobs[i]["out"]).get_file().get_basename()
	_say()
	now = {"name": nm, "seen": 0, "sh": []}
	var s := nm.get_slice("_x", 1)
	var f := float("0." + s.substr(1)) if s.begins_with("0") else float(s)
	if not nm.contains("_x"):
		f = 1.0
	var z: Node = (host.get("zones") as Dictionary)[jobs[i]["zone"]]
	for q: Array in (z.get("hours") as Array):
		var l := q[0] as Light3D
		if is_instance_valid(l) and str(l.name).begins_with("Back"):
			if not base.has(l.name):
				base[l.name] = float(q[1])
			q[1] = float(base[l.name]) * f
			l.light_energy = float(q[1]) * maxf(float(q[4]), 0.0)
			q[4] = -1.0
	print("DIAL ", nm, " times ", f, " ", base.keys())
	return false
