extends Node3D
## The rock streamer (rock placement research, phase D): rings of draw blocks round the eye, each block planned on a worker
## by krock_scatter.gd (pure records) and drawn on the main thread as one MultiMesh per (piece, mirror, look) under this node,
## which hangs under SceneAnchor in the scene's frame, so a rebase moves nothing.
##   near ring  128 m blocks (2 x 2 of the planner's 64 m cells) to NEAR_R: talus, meadow scatter, riverbeds, field stones, small crags
##   far ring   512 m blocks (2 x 2 of 256 m cells) to FAR_R: erratics and formations (tors, outcrops), the large crags
## Each node takes a visibility range from its largest rock's on-screen size (KratorCells.size_range at PX pixels), measured
## from the block's centre as 4.7.2 measures a MultiMesh's; the meshes carry generated LODs for the mid distance. Shadows only
## from rocks over SHADOW_NEAR_R (near) or SHADOW_FAR_R (far). Collision only round the walker (COLLIDE_R), rocks over
## COLLIDE_MIN_R, as convex hulls baked with each rock's own scale (a scaled shape on a body is not reliable).
## Each node carries its records (`krator_records`: uid, class, piece) for pick, the inspector and an export.
##   var rs := KRockStream.new(); anchor.add_child(rs); rs.setup(region, {"seed": 1, "keep_rects": [...], ...})
##   rs.update(anchor.to_local(cam.global_position), walker_scene_pos)   # each frame
##   rs.plan_now(eye)                                                     # a shot or a test: every block, now

const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const Form := preload("res://krator/rocks/krock_formation.gd")
const Crag := preload("res://krator/rocks/krock_crag.gd")

const NEAR_BLOCK := 128.0
const FAR_BLOCK := 512.0
const NEAR_R := 420.0
const FAR_R := 2200.0
const REPLAN_NEAR := 64.0
const REPLAN_FAR := 256.0
const PX := 6.0
const SHADOW_NEAR_R := 0.5
const SHADOW_FAR_R := 2.0
const COLLIDE_R := 96.0
const COLLIDE_MIN_R := 0.5
const APPLY_PER_FRAME := 3

var G: Object = null
var ctx: Dictionary = {}
var _blocks := {}            # "n|bx|bz" or "f|bx|bz" -> {node: Node3D, recs: Array, body: StaticBody3D or null}
var _wanted := {}
var _queue: Array = []       # block keys to plan, nearest first
var _results: Array = []
var _rmutex := Mutex.new()
var _task := -1
var _asks: Array = []        # what stations asked for since the last plan
var _c_near := Vector2(INF, INF)
var _c_far := Vector2(INF, INF)
var stats := {"blocks": 0, "instances": 0, "nodes": 0, "bodies": 0, "shapes": 0, "plan_ms": 0.0, "cells": 0, "by_class": {}}


## whether the scanned rock stands on this ground, by the biomes' rules (`lie`): krock_crag.gd. Where it does, the sward's own boulders do not (xanadu/xa_flora.gd)
static func crags_on(ground: Object, lie: Object) -> bool:
	return lie != null and not OS.get_cmdline_user_args().has("--no-crags") and "land_shape" in ground and ground.get("land_shape") != null and Cat.crags()


## without the licensed submodule (a public checkout) the streamer has only the repo's own stones to lay, and those go by the biomes' rules:
## without them (opts.lie), or with --no-field-stones and --no-crags, it stays idle: G stays null, update and plan_now return.
## Standing rock (krock_crag.gd) needs ground that has a shape of its own to stand in (krator/land_shape.gd)
func setup(ground: Object, opts := {}) -> void:
	var packs := Cat.KTP.licensed_present()
	var own: bool = opts.get("lie") != null and not OS.get_cmdline_user_args().has("--no-field-stones") and Cat.own()
	var crags := crags_on(ground, opts.get("lie"))
	if not packs and not own and not crags:
		stats["off"] = "no licensed packs"
		return
	G = ground
	Cat.data()
	ctx = Scatter.make_ctx(int(opts.get("seed", 0x524F434B)), opts.merged({"own": own, "packs": packs}))
	ctx["crags"] = crags
	if crags:
		Cat.crag_walls(ground.get("mat_ground") if "mat_ground" in ground else null)


## whether a station may leave its plain rock to the land's scans (krock_asks.gd)
func takes_asks() -> bool:
	return G != null and bool(ctx["crags"])


## the boulders of a station just built (krock_asks.gd `take`, this node's frame), laid with the next plan
func ask(rows: Array) -> void:
	_asks.append_array(rows)


## what was asked for goes into the cells it lies in, and their blocks are planned again. (Never while a worker reads them: no task runs here.
## A station is built 3.2 km off, past the rings, or before the first plan: a block is seldom drawn by then)
func _take_asks() -> void:
	if _asks.is_empty():
		return
	var by: Dictionary = ctx.get_or_add("asks", {})
	var again := {}
	for a: Array in _asks:
		var far := 2.0 * float(a[2]) >= Crag.ASKED_FAR
		var cm := Scatter.cell_m("far" if far else "near")
		var at := Vector3i(floori(float(a[0]) / cm), floori(float(a[1]) / cm), int(far))
		(by.get_or_add(at, []) as Array).append(a)
		again[_bkey("f" if far else "n", floori(at.x / 2.0), floori(at.y / 2.0))] = true
	_asks = []
	_results = _results.filter(func(r: Array) -> bool: return not again.has(r[0]))
	for bk: String in again:
		if _blocks.has(bk):
			_drop(bk)
		if _wanted.has(bk) and not _queue.has(bk):
			_queue.push_front(bk)


func _exit_tree() -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1


static func _bkey(tier: String, bx: int, bz: int) -> String:
	return "%s|%d|%d" % [tier, bx, bz]


func _want(eye: Vector2) -> Array:
	var keys: Array = []
	for t: Array in [["n", NEAR_BLOCK, NEAR_R], ["f", FAR_BLOCK, FAR_R]].slice(0, 2 if bool(ctx["packs"]) or bool(ctx["crags"]) else 1):
		var bs: float = t[1]
		var R: float = t[2]
		for bz in range(floori((eye.y - R) / bs), floori((eye.y + R) / bs) + 1):
			for bx in range(floori((eye.x - R) / bs), floori((eye.x + R) / bs) + 1):
				var c := Vector2((bx + 0.5) * bs, (bz + 0.5) * bs)
				var d := maxf(absf(c.x - eye.x), absf(c.y - eye.y)) - bs * 0.5
				if d <= R:
					keys.append([c.distance_to(eye), _bkey(str(t[0]), bx, bz)])
	keys.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var out: Array = []
	for k: Array in keys:
		out.append(k[1])
	return out


## plan one block (any thread): its four planner cells
func plan_block(bk: String) -> Array:
	var p := bk.split("|")
	var tier := "near" if p[0] == "n" else "far"
	var bx := int(p[1])
	var bz := int(p[2])
	var recs: Array = []
	for dz in 2:
		for dx in 2:
			recs.append_array(Scatter.plan_cell(G, tier, bx * 2 + dx, bz * 2 + dz, ctx))
			if bool(ctx["crags"]):
				recs.append_array(Crag.plan_cell(G, tier, bx * 2 + dx, bz * 2 + dz, ctx))
	return recs


func update(eye: Vector3, walker := Vector3(INF, 0.0, 0.0)) -> void:
	if G == null:
		return
	var e2 := Vector2(eye.x, eye.z)
	if _task < 0 and (e2.distance_to(_c_near) > REPLAN_NEAR or e2.distance_to(_c_far) > REPLAN_FAR):
		_c_near = e2
		_c_far = e2
		var want := _want(e2)
		_wanted = {}
		for k: String in want:
			_wanted[k] = true
		for k: String in _blocks.keys():
			if not _wanted.has(k):
				_drop(k)
		_queue = []
		for k: String in want:
			if not _blocks.has(k):
				_queue.append(k)
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	if _task < 0:
		_take_asks()
	if _task < 0 and not _queue.is_empty():
		var batch: Array = _queue.slice(0, 6)
		_queue = _queue.slice(6)
		_task = WorkerThreadPool.add_task(func() -> void:
			for bk: String in batch:
				var t0 := Time.get_ticks_usec()
				var recs := plan_block(bk)
				_rmutex.lock()
				_results.append([bk, recs, (Time.get_ticks_usec() - t0) / 1000.0])
				_rmutex.unlock())
	_rmutex.lock()
	var take: Array = _results.slice(0, APPLY_PER_FRAME)
	_results = _results.slice(APPLY_PER_FRAME)
	_rmutex.unlock()
	for r: Array in take:
		if _wanted.has(r[0]):
			_apply(r[0], r[1], float(r[2]))
	_collide(walker)


## every wanted block planned and drawn now (a shot, a test); planned on the worker pool in parallel
func plan_now(eye: Vector3, walker := Vector3(INF, 0.0, 0.0)) -> void:
	if G == null:
		return
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
	_take_asks()
	var e2 := Vector2(eye.x, eye.z)
	_c_near = e2
	_c_far = e2
	var want := _want(e2)
	_wanted = {}
	for k: String in want:
		_wanted[k] = true
	for k: String in _blocks.keys():
		if not _wanted.has(k):
			_drop(k)
	var todo: Array = []
	for k: String in want:
		if not _blocks.has(k):
			todo.append(k)
	var res: Array = []
	res.resize(todo.size())
	const KWorkers := preload("res://krator/kworkers.gd")
	var gt := KWorkers.group(func(i: int) -> void:
		var t0 := Time.get_ticks_usec()
		var one := [todo[i], plan_block(todo[i]), (Time.get_ticks_usec() - t0) / 1000.0]
		_rmutex.lock()
		res[i] = one
		_rmutex.unlock(), todo.size())
	KWorkers.join_group(gt)
	_rmutex.lock()
	_results = []
	_rmutex.unlock()
	_queue = []
	for r: Array in res:
		_apply(r[0], r[1], float(r[2]))
	_collide(walker)


## the nearest drawn record of a class to a scene point (a shot's framing, an audit), {} when none
func nearest(cls: String, at: Vector3, min_r := 0.0) -> Dictionary:
	var best := {}
	var bd := INF
	for bk: String in _blocks:
		for r: Dictionary in (_blocks[bk]["recs"] as Array):
			if str(r["cls"]) != cls or float(r["r"]) < min_r:
				continue
			var d := Vector2((r["xf"] as Transform3D).origin.x - at.x, (r["xf"] as Transform3D).origin.z - at.z).length()
			if d < bd:
				bd = d
				best = r
	return best


func _drop(bk: String) -> void:
	var b: Dictionary = _blocks[bk]
	stats["instances"] -= (b["recs"] as Array).size()
	stats["nodes"] -= (b["node"] as Node).get_child_count()
	var tk := "nodes_far" if bk.begins_with("f|") else "nodes_near"
	stats[tk] = int(stats.get(tk, 0)) - (b["node"] as Node).get_child_count()
	(b["node"] as Node).queue_free()
	if b["body"] != null:
		(b["body"] as Node).queue_free()
	_blocks.erase(bk)
	stats["blocks"] = _blocks.size()


func _apply(bk: String, recs: Array, ms: float) -> void:
	if _blocks.has(bk):
		_drop(bk)
	var far := bk.begins_with("f|")
	var holder := Node3D.new()
	holder.name = "Rocks_" + bk.replace("|", "_").replace("-", "m")
	add_child(holder)
	var groups := {}
	for r: Dictionary in recs:
		var gk := "%s|%s|%s|%s|%s" % [r["key"], r["mir"], r["set"], r["geo"], r["cover"]]
		(groups.get_or_add(gk, []) as Array).append(r)
		(stats["by_class"] as Dictionary)[r["cls"]] = int((stats["by_class"] as Dictionary).get(r["cls"], 0)) + 1
	for gk: String in groups:
		var L: Array = groups[gk]
		var r0: Dictionary = L[0]
		var mesh: Mesh = null
		var key: String = r0["key"]
		if key.begins_with("F:"):
			var p := key.split(":")
			mesh = Form.bake(ctx["D"], p[1], p[2], int(p[3])).get("mesh")
		else:
			mesh = Cat.variant(key, bool(r0["mir"])).get("mesh")
		if mesh == null:
			continue
		var buf := PackedFloat32Array()
		var rmax := 0.0
		var smax := 0.0
		var rows: Array = []
		for r: Dictionary in L:
			var xf: Transform3D = r["xf"]
			var b := xf.basis
			var c: Color = r["color"]
			var u: Color = r["custom"]
			buf.append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, xf.origin.x, b.x.y, b.y.y, b.z.y, xf.origin.y, b.x.z, b.y.z, b.z.z, xf.origin.z,
				c.r, c.g, c.b, c.a, u.r, u.g, u.b, u.a]))
			rmax = maxf(rmax, float(r["r"]))
			smax = maxf(smax, maxf(b.x.length_squared(), maxf(b.y.length_squared(), b.z.length_squared())))
			rows.append({"uid": r["uid"], "cls": r["cls"], "piece": key, "mir": r["mir"], "at": xf.origin})
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = L.size()
		mm.buffer = buf
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = Cat.material(str(r0["set"]), str(r0["geo"]), str(r0["cover"]))
		mmi.visibility_range_end = KratorCells.size_range(rmax, PX)
		mmi.visibility_range_end_margin = mmi.visibility_range_end * 0.1
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if r0["set"] == "own":
			# (the engine picks a mesh's coarser stage by the size it was made in, and does not know that a cliff of 22 m stands here at a third of it)
			mmi.lod_bias = clampf(sqrt(smax), 0.05, 4.0)
		var smin := SHADOW_FAR_R if far else SHADOW_NEAR_R
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if rmax >= smin else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.set_meta("krator_records", rows)
		holder.add_child(mmi)
	_blocks[bk] = {"node": holder, "recs": recs, "body": null}
	stats["blocks"] = _blocks.size()
	stats["instances"] += recs.size()
	stats["nodes"] += holder.get_child_count()
	var tk := "nodes_far" if far else "nodes_near"
	stats[tk] = int(stats.get(tk, 0)) + holder.get_child_count()
	stats["cells"] += 4
	stats["plan_ms"] += ms


## convex bodies for the near blocks round the walker; the rest dropped
func _collide(walker: Vector3) -> void:
	var w := Vector2(walker.x, walker.z)
	for bk: String in _blocks:
		var b: Dictionary = _blocks[bk]
		var p := bk.split("|")
		var bs := NEAR_BLOCK if p[0] == "n" else FAR_BLOCK
		var c := Vector2((int(p[1]) + 0.5) * bs, (int(p[2]) + 0.5) * bs)
		var near_w := is_finite(walker.x) and maxf(absf(c.x - w.x), absf(c.y - w.y)) - bs * 0.5 <= COLLIDE_R
		if near_w and b["body"] == null:
			var body := StaticBody3D.new()
			body.name = "RockBody_" + str(p[0]) + str(p[1]) + "_" + str(p[2])
			var n := 0
			for r: Dictionary in (b["recs"] as Array):
				if float(r["r"]) < COLLIDE_MIN_R:
					continue
				var xf: Transform3D = r["xf"]
				var hulls: Array = []
				var key: String = r["key"]
				if key.begins_with("F:"):
					var q := key.split(":")
					hulls = Form.bake(ctx["D"], q[1], q[2], int(q[3])).get("hulls", [])
				else:
					hulls = [Cat.variant(key, bool(r["mir"])).get("hull", PackedVector3Array())]
				for hp: PackedVector3Array in hulls:
					if hp.size() < 4:
						continue
					var pts := PackedVector3Array()
					for v in hp:
						pts.append(xf * v)
					var sh := ConvexPolygonShape3D.new()
					sh.points = pts
					var cs := CollisionShape3D.new()
					cs.shape = sh
					body.add_child(cs)
					n += 1
			add_child(body)
			b["body"] = body
			stats["bodies"] += 1
			stats["shapes"] += n
		elif not near_w and b["body"] != null:
			stats["bodies"] -= 1
			stats["shapes"] -= (b["body"] as Node).get_child_count()
			(b["body"] as Node).queue_free()
			b["body"] = null
