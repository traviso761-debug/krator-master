extends RefCounted
## THE CITADEL HUNG IN THE OPEN WORLD (2026-12-26; xanadu_open.gd, `--citadel`): in the place of the palace the town of Erehwon was laid out round (xa_erehwon_city_mount.gd).
## What the world has to give for it is little, and all of it is in cd_place.gd: the ground is let down where our floors are (`cut_record`, after the town's own cut), the
## town leaves out what stood on the site (`Place.trim`), no tree of the valley's is planted there (`keep_plants`). Then the citadel comes and goes with the town: drawn on a
## worker, a zone a frame into the scene (cd_mounted.gd), and away again when one is far off; its people, one's bag and what one has done there are kept for the next time.
const Place := preload("res://citadel/cd_place.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const HOST := "res://citadel/cd_mounted.gd"      # (read when it is wanted: some sixty scripts come with it)
const LAID := "res://data/erehwon-city/town-laid.json"
const SOONER := 1.6              # begun at so many times the distance at which the town is there
const STILL := 1200.0            # so near it the world's origin is brought here, once, and then stays
const BIN := 4.0                 # (the valley's plants keep off by cells of so many metres: xa_flora.gd trail_bins)

var region: RefCounted = null
var holder: Node3D = null
var world: Node = null
var town: RefCounted = null      # the town's own mount
var xf := Transform3D.IDENTITY   # the plan's nought in the scene's frame
var cut_record: Dictionary = {}
var mount_r := 1600.0            # (without a town to go by)
var drop_r := 2320.0
var node: Node3D = null
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "steps_ms": 0, "worst_step_ms": 0, "pins": 0}

var _task := -1
var _t0 := 0
var _coming := false             # it hangs in the scene, and its zones come in one by one
var _drawing: Node3D = null
var _kept := {}
var _failed := false


func setup(p_region: RefCounted, p_holder: Node3D, p_world: Node, p_town: RefCounted = null) -> bool:
	region = p_region
	holder = p_holder
	world = p_world
	town = p_town
	if region == null or holder == null or world == null:
		return false
	var at := Transform3D.IDENTITY
	if town != null:
		at = town.get("xf")
		mount_r = float(town.get("mount_r"))
		drop_r = float(town.get("drop_r"))
	else:
		var fr: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(LAID)) as Dictionary)["frame"]
		var o: Vector2 = region.call("sphere_to_scene", float(fr["origin_sphere"][0]), float(fr["origin_sphere"][1]))
		at = Transform3D(Basis(Vector3.UP, float(fr.get("rot_rad", 0.0))), Vector3(o.x, 0.0, o.y))
	if not at.basis.is_equal_approx(Basis.IDENTITY):
		push_warning("cd_mount: the town has been turned; the citadel can be shifted, not turned (cd_mounted.gd): it stays away")
		return false
	xf = Transform3D(Basis.IDENTITY, at.origin + Vector3(0.0, Place.LAKE + Place.OVER, Place.TOWN_Z))
	if absf(xf.origin.x - roundf(xf.origin.x / Place.STEP) * Place.STEP) + absf(xf.origin.z - roundf(xf.origin.z / Place.STEP) * Place.STEP) > 0.01:
		push_warning("cd_mount: the plan is off the ground's own lattice by a part of a cell: its edge will not follow the walls")
	cut_record = Place.cut(Vector2(xf.origin.x, xf.origin.z))
	return true


# ------------------------------------------------------------------ what keeps off
func keep_plants(flora: Object) -> void:
	if flora == null:
		return
	var bins: Dictionary = flora.get("trail_bins")
	for g: PackedVector2Array in Place.grounds():
		for p: PackedVector2Array in Geometry2D.offset_polygon(g, 2.5):
			var lo := p[0]
			var hi := p[0]
			for q: Vector2 in p:
				lo = lo.min(q)
				hi = hi.max(q)
			var o := Vector2(xf.origin.x, xf.origin.z)
			for i in range(floori((lo.x + o.x) / BIN), floori((hi.x + o.x) / BIN) + 1):
				for j in range(floori((lo.y + o.y) / BIN), floori((hi.y + o.y) / BIN) + 1):
					if Geometry2D.is_point_in_polygon(Vector2((i + 0.5) * BIN, (j + 0.5) * BIN) - o, p):
						bins[Vector2i(i, j)] = true


# ------------------------------------------------------------------ far and near
func _at() -> Vector3:
	return (holder.global_transform if holder.is_inside_tree() else holder.transform) * (xf * Vector3(0.0, 0.0, 122.0))


func distance_to(cam_global: Vector3) -> float:
	return INF if holder == null or not holder.is_inside_tree() else _at().distance_to(cam_global)


## the distance at which it is there: capped so distant cross-lake streaming never kicks off 37 indoor palace zones 12 km away
func near_r() -> float:
	return minf(float(town.get("mount_r")), 2400.0) if town != null else mount_r


func far_r() -> float:
	return float(town.get("drop_r")) if town != null else drop_r


func is_busy() -> bool:
	return _task >= 0 or _coming


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or _failed:
		return
	var d := distance_to(cam_global)
	if node != null:
		if _coming:
			_step()
		elif d > maxf(far_r(), near_r() * SOONER * 1.15):
			drop()
		else:
			node.visible = town == null or town.get("node") != null      # (they stand together: until the town itself is there its likeness from afar has the old palace in it)
		return
	if _task >= 0:
		var too_far := d > maxf(far_r(), near_r() * SOONER * 1.15)
		if too_far and _drawing != null:
			_drawing.set("aborted", true)
		if KWorkers.pump(_task):
			KWorkers.join(_task, "citadel")
			_task = -1
			if _drawing != null and (too_far or bool(_drawing.get("aborted"))):
				_drawing.free()
				_drawing = null
				stats["dropped"] += 1
			else:
				_hang()
		return
	if auto and d < near_r() * SOONER:
		_begin()
		_task = KWorkers.track(WorkerThreadPool.add_task(_draw.bind(_drawing, float(world.get("sky").day), float(world.get("sky").hour), _kept.has("sim")), false, "citadel"), "citadel")


## at once, here and now (a picture, a test)
func mount_now() -> void:
	if holder == null or node != null and not _coming or _failed:
		return
	if node == null:
		if _task >= 0:
			KWorkers.join(_task, "citadel")
			_task = -1
		else:
			_begin()
			_draw(_drawing, float(world.get("sky").day), float(world.get("sky").hour), _kept.has("sim"))
		_hang()
	while _coming:
		_step()


func drop() -> void:
	if _drawing != null:
		_drawing.set("aborted", true)
	if node == null:
		return
	_free_detached(node)
	_kept = node.call("leave")
	node.queue_free()
	node = null
	_coming = false
	stats["dropped"] += 1


func _begin() -> void:
	_t0 = Time.get_ticks_msec()
	_drawing = (load(HOST) as GDScript).new()
	_drawing.name = "Citadel"
	_drawing.transform = xf


static func _draw(host: Node3D, day: float, hour: float, back: bool) -> void:
	host.call("draw", day, hour, back)


func _hang() -> void:
	node = _drawing
	_drawing = null
	node.visible = town == null or town.get("node") != null
	holder.add_child(node)
	node.call("arrive", world, _kept)
	_kept = {}
	_coming = true
	stats["draw_ms"] = Time.get_ticks_msec() - _t0


func _step() -> void:
	var t := Time.get_ticks_msec()
	var done: bool = node.call("step")
	t = Time.get_ticks_msec() - t
	stats["steps_ms"] += t
	stats["worst_step_ms"] = maxi(int(stats["worst_step_ms"]), t)
	if done:
		_coming = false
		stats["mounted"] += 1
		stats["build_ms"] = Time.get_ticks_msec() - _t0
		stats["citadel"] = ((node.get("stats") as Dictionary).get("citadel", {}) as Dictionary).duplicate()


## The world shifts its origin whenever the eye is four kilometres from it. Whoever comes near the citadel has it done then and there, once, on the road, and not among some
## twelve thousand colliders in the middle of a room. Returns what the world has to move the rest by (nought: nothing was done), as the region's own rule does
func hold_still(eye: Vector3) -> Vector3:
	if holder == null or not holder.is_inside_tree() or distance_to(eye) > STILL:
		return Vector3.ZERO
	var o: Vector2 = region.get("origin")
	var c := Vector2(xf.origin.x, xf.origin.z + 122.0)
	if (o - c).length() < 256.0:
		return Vector3.ZERO
	stats["pins"] += 1
	return region.call("rebase_to", c.x, c.y)


var _shut_down := false


static func _free_detached(host: Node) -> void:
	if host == null or not is_instance_valid(host):
		return
	var dr_v: Variant = host.get("_drawn")
	if dr_v is Array:
		for item_v: Variant in (dr_v as Array):
			if item_v is Array:
				for idx: int in [1, 2]:
					if idx < (item_v as Array).size() and (item_v as Array)[idx] is Node and is_instance_valid((item_v as Array)[idx]):
						var n_orphan := (item_v as Array)[idx] as Node
						if n_orphan.get_parent() == null:
							n_orphan.free()
		(dr_v as Array).clear()
	var fn_v: Variant = host.get("_first")
	if fn_v is Node and is_instance_valid(fn_v) and (fn_v as Node).get_parent() == null:
		(fn_v as Node).free()
		host.set("_first", null)


func shutdown() -> void:
	if _shut_down:
		return
	_shut_down = true
	if _drawing != null and is_instance_valid(_drawing):
		_drawing.set("aborted", true)
	if _task >= 0:
		KWorkers.join(_task, "citadel")
		_task = -1
	_free_detached(node)
	_free_detached(_drawing)
	var sim: Variant = _kept.get("sim")
	if is_instance_valid(sim) and sim is Node:
		(sim as Node).free()
	_kept.clear()
	if _drawing != null and is_instance_valid(_drawing):
		_drawing.free()
	_drawing = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and not _shut_down:
		shutdown()
