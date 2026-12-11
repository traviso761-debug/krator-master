extends RefCounted
## Theodiga's town mounted from the town table (openworld/xanadu-sphere: godot/data/xanadu-sphere/towns.json, entry s4zvgepuru,
## kind arcology): built on a worker when the camera comes within the entry's mount_r of the town, added to the tree whole when
## done (no pop-in inside the radius: at 9 km the town is under the horizon's haze and the far LOD), dropped past drop_r. The
## pattern is ehighlands_open.gd's (_update_towns, _build_town_job, _finish_town): one task at a time, the node built out of the
## tree. The town stands in the dam frame (the levels' holder: the dam's foot and turn, scale 1), on the bench where
## settlements/theodiga/world/lay_town.js laid it; its seat is the bake's ground (town-ground.bin), not a table height.
const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
const TABLE := "res://data/xanadu-sphere/towns.json"
const TABLE_ID := "s4zvgepuru"

var holder: Node3D = null          # the dam frame (a sibling of the ruin, under the anchor)
var centre := Vector3.ZERO         # the town's centre in the dam frame (the bake's placement)
var box := Vector4.ZERO            # the town's lots' extent in the dam frame (x0, z0, x1, z1): the distance gate's box (xa_dam.gd gate)
var mount_r := 9000.0
var drop_r := 16000.0
var town: RefCounted = null
var node: Node3D = null
var _task := -1
## driven by the camera each frame (xanadu_open); a test drives it itself. Off in a headless run (the tools, the tests): a scene
## that quits while the worker builds never exits (the build's RenderingServer calls wait on a main thread that has stopped:
## settlements/theodiga/KNOWN_ISSUES.md), and a headless run that wants the town calls mount_now or drives update itself
var auto := DisplayServer.get_name() != "headless"
var _job: Dictionary = {}
var stats := {"mounted": 0, "dropped": 0, "build_ms": 0, "failed": 0}
var _failed := false   # a build that failed is not retried (its records or packs are missing: the warning says which)


func setup(dam_holder: Node3D) -> bool:
	holder = dam_holder
	var L: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/town-laid.json"))
	if not (L is Dictionary):
		return false
	var P: Dictionary = (L as Dictionary).get("place", {})
	var y := 0.0
	box = Vector4(INF, INF, -INF, -INF)
	for l_v: Variant in ((L as Dictionary).get("lots", []) as Array):
		var l := l_v as Dictionary
		y += float(l["y"])
		var r := 0.5 * maxf(float(l.get("w", 0.0)), float(l.get("d", 0.0)))
		box = Vector4(minf(box.x, float(l["x"]) - r), minf(box.y, float(l["z"]) - r), maxf(box.z, float(l["x"]) + r), maxf(box.w, float(l["z"]) + r))
	y /= maxf(1.0, float(((L as Dictionary).get("lots", []) as Array).size()))
	centre = Vector3(float(P.get("x", 0.0)), y, float(P.get("z", 0.0)))
	var T: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if T is Dictionary:
		for r_v: Variant in ((T as Dictionary).get("towns", []) as Array):
			if str((r_v as Dictionary).get("id", "")) == TABLE_ID:
				mount_r = float((r_v as Dictionary).get("mount_r", mount_r))
				drop_r = float((r_v as Dictionary).get("drop_r", drop_r))
	return true


func distance_to(cam_global: Vector3) -> float:
	return (holder.global_transform * centre).distance_to(cam_global) if holder != null and holder.is_inside_tree() else INF


## each frame: a finished build added, a new one started within mount_r, the town dropped past drop_r
func update(cam_global: Vector3) -> void:
	if holder == null:
		return
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	var d := distance_to(cam_global)
	if node == null and d < mount_r and not _failed:
		_job = {"node": Node3D.new(), "t0": Time.get_ticks_msec()}
		(_job["node"] as Node3D).name = "TheodigaTown"
		_task = WorkerThreadPool.add_task(_build.bind(_job), false, "theodiga town")
	elif node != null and d > drop_r:
		node.queue_free()
		node = null
		town = null
		stats["dropped"] += 1


## at once on the main thread (a shot's jump, a test)
func mount_now() -> void:
	if node != null or holder == null:
		return
	_job = {"node": Node3D.new(), "t0": Time.get_ticks_msec()}
	(_job["node"] as Node3D).name = "TheodigaTown"
	_build(_job)
	_finish()


func _build(J: Dictionary) -> void:
	var T := XaTown.new()
	if not T.load_data():
		return
	T.build(J["node"])
	J["town"] = T


func _finish() -> void:
	if _job.is_empty() or _job.get("town") == null:
		if not _job.is_empty():
			_failed = true
			stats["failed"] += 1
			push_warning("xa_theodiga_mount: the town did not build (res://data/theodiga/town-laid.json, town-ground.bin)")
		_job = {}
		return
	node = _job["node"]
	town = _job["town"]
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	_job = {}
