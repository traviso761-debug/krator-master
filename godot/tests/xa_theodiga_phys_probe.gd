extends SceneTree
## Where the frame goes at Theodiga (the perf gate's theodiga stop: about 20-27 fps, its "physics" phase 23 ms a frame,
## 2026-12-15/16). A diagnostic, not a gate. The scene at the stop, the town and villages mounted, then one of:
##   (default)  each part switched off in turn, the physics monitor read: scripts' _physics_process, colliders by subtree, the server
##   --series   the physics monitor and the world's counts every 30 frames, with direct timings of the fly floor and the movers
##   --frames   THE ONE TO TRUST: the real frame time (p50 of 240 frames) with each internal-process class, each nearby site
##              (Strongbow, the town, the villages, the dam, the levels) and the plants, sward and sky off in turn, between baselines
## What it found (2026-12-16):
##   - Performance.TIME_PHYSICS_PROCESS is the WORST physics tick of the last second, not a per-frame cost: its "25 ms" is
##     one tick a second; the physics step itself (server and scripts) is 0.3-1 ms (headless and windowed). The gate's
##     "physics_ms" phase (the physics signal to the gate's _process) holds the CPU's wait on a GPU-bound frame.
##   - The stop is GPU-bound: frame p50 22-25 ms here (37 ms in the gate at 12:00), GPU 21-27 ms; the plants (xa_flora) 10 ms
##     of it (13.7 ms with them off); the town, the villages, Strongbow, the dam each within the 2 ms noise.
##   python harness.py lock --priority --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/xa_theodiga_phys_probe.gd -- --drawn --frames
## It leaves by OS.kill when done: the open scene hangs on quit (2026-12-15).
const FRAMES := 120
var scene: Node3D
var region: Object
var step := 0
var frames := 0
var acc := 0.0
var t_last := 0
var results: Array = []
var cases: Array = []
var ci := -1
var hidden: Array = []   # [rid, space] of the bodies taken out, put back after each case
var off_scripts: Array = []
var samples: Array = []
var nav: Array = []
var ticks := 0
var tick_n: Array = []


func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	physics_frame.connect(func() -> void: ticks += 1)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)


func _dam() -> Node3D:
	var anc: Variant = scene.get("anchor")
	return (anc as Node3D).get_node_or_null("TheodigaDam") if anc is Node3D else null


func _count(n: Node, d: Dictionary) -> void:
	if n is CollisionObject3D:
		d["objects"] += 1
		if n is Area3D:
			d["areas"] += 1
		elif n is StaticBody3D:
			d["static"] += 1
		else:
			d["other"] += 1
		d["shapes"] += (n as CollisionObject3D).get_shape_owners().size()
	if n.is_physics_processing():
		var s: Variant = n.get_script()
		var k := (s as Script).resource_path.get_file() if s != null else n.get_class()
		d["phys_proc"][k] = int(d["phys_proc"].get(k, 0)) + 1
	for c in n.get_children():
		_count(c, d)


func _collect(n: Node, out: Array) -> void:
	if n is CollisionObject3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _process(_dt: float) -> bool:
	if region == null:
		region = scene.get("region")
		return false
	step += 1
	if step == 5:
		var dw := _dam()
		if dw == null:
			if Time.get_ticks_msec() > 600000:
				print("PROBE: no TheodigaDam")
				return true
			step = 4
			return false
		var dx := Transform3D(Basis(Vector3.UP, dw.rotation.y), dw.position)
		var e3: Vector3 = dx * Vector3(1150.0, 720.0, -380.0)
		var t3: Vector3 = dx * Vector3(1050.0, 560.0, 200.0)
		var o: Vector2 = region.get("origin")
		var gy: float = float(region.call("height_at", e3.x, e3.z)) if region.has_method("height_at") else 0.0
		scene.call("jump_to", e3.x, e3.z, e3.y - gy, false)
		scene.set("walk_mode", false)
		scene.call("_look_from", Vector3(e3.x - o.x, e3.y, e3.z - o.y), Vector3(t3.x - o.x, t3.y, t3.z - o.y))
		return false
	if step == 30:
		var dw := _dam()
		if dw.has_meta("town_mount"):
			(dw.get_meta("town_mount") as RefCounted).call("mount_now")
		return false
	if step < 400 or not bool(region.call("is_settled")):
		return false
	if ci < 0:
		# the counts, then the cases
		var tops: Array = []
		var anc: Node3D = scene.get("anchor")
		for c in scene.get_children():
			tops.append(c)
		for c in anc.get_children():
			tops.append(c)
		var dw := _dam()
		for c in dw.get_children():
			tops.append(c)
			for cc in c.get_children():
				tops.append(cc)
		for t: Node in tops:
			var d := {"objects": 0, "areas": 0, "static": 0, "other": 0, "shapes": 0, "phys_proc": {}}
			_count(t, d)
			if d["objects"] > 0 or not (d["phys_proc"] as Dictionary).is_empty():
				print("  %s: %s" % [str(t.get_path()).replace(str(scene.get_path()), ""), JSON.stringify(d)])
		if OS.get_cmdline_user_args().has("--frames"):
			ci = 777
			_fr_setup()
			return false
		if OS.get_cmdline_user_args().has("--series"):
			ci = 999
			return false
		_bounds()
		if OS.get_cmdline_user_args().has("--bounds-only"):
			print("PROBE done")
			OS.kill(OS.get_process_id())
			return true
		cases = [["baseline", null]]
		cases.append(["no _physics_process", "scripts"])
		var kinds := {}
		_kinds(scene, kinds)
		for k: String in kinds.keys():
			cases.append(["no _physics_process in " + k, "script:" + k])
		print("PROBE engine %s, ticks %d/s, max steps %d" % [str(ProjectSettings.get_setting("physics/3d/physics_engine")), Engine.physics_ticks_per_second, Engine.max_physics_steps_per_frame])
		var tfn: Node = scene.get("anchor").get_node_or_null("TheodigaTownFrame")
		for nm: String in ["BenchWallsBody", "PlinthColliders", "Body", "DoorBody"]:
			cases.append(["no %s under the town frame" % nm, "named:" + nm])
		var tl: Array = []
		_collect(tfn, tl)
		var moved := 0
		for o: CollisionObject3D in tl:
			if o is AnimatableBody3D or o is RigidBody3D or o is CharacterBody3D:
				moved += 1
		print("PROBE town frame: %d collision objects, %d animatable/rigid/character" % [tl.size(), moved])
		for t: Node in tops:
			var l: Array = []
			_collect(t, l)
			if l.size() >= 50 and not OS.get_cmdline_user_args().has("--named-only"):
				cases.append(["no colliders under " + str(t.get_path()).replace(str(scene.get_path()), ""), t])
		cases.append(["server inactive", "server"])
		var inter: Array = []
		for c2: Array in cases:
			inter.append(c2)
			if c2[1] != null:
				inter.append(["  baseline", null])
		cases = inter
		cases.append(["baseline again", null])
		ci = 0
		_begin()
		return false
	if ci == 999:
		return _series()
	if ci == 777:
		return _frames()
	var now := Time.get_ticks_usec()
	if frames >= 10:
		samples.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
		nav.append(Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0)
		tick_n.append(ticks)
	ticks = 0
	frames += 1
	if frames < FRAMES + 10:
		return false
	samples.sort()
	nav.sort()
	tick_n.sort()
	var ms: float = samples[samples.size() / 2]
	print("PROBE  %-60s physics p50 %.2f p90 %.2f ms, navigation p50 %.2f p90 %.2f ms, ticks/frame p50 %d" % [cases[ci][0], ms, samples[int(samples.size() * 0.9)], nav[nav.size() / 2], nav[int(nav.size() * 0.9)], tick_n[tick_n.size() / 2]])
	results.append([cases[ci][0], snappedf(ms, 0.01)])
	_end()
	ci += 1
	if ci >= cases.size():
		print("PROBE kinds " + JSON.stringify(_kinds_now()))
		print("PROBE done")
		OS.kill(OS.get_process_id())   # the open scene hangs on quit (2026-12-15, the perf gate's runs): leave at once
		return true
	_begin()
	return false


func _begin() -> void:
	frames = 0
	samples = []
	nav = []
	tick_n = []
	var c: Variant = cases[ci][1]
	if c is String and c == "scripts":
		_scripts_off(scene)
	elif c is String and (c as String).begins_with("script:"):
		_scripts_off(scene, (c as String).trim_prefix("script:"))
	elif c is String and c == "server":
		PhysicsServer3D.set_active(false)
	elif c is Node or (c is String and (c as String).begins_with("named:")):
		var l: Array = []
		if c is Node:
			_collect(c, l)
		else:
			var all: Array = []
			_collect(scene.get("anchor").get_node_or_null("TheodigaTownFrame"), all)
			l = all.filter(func(o: Node) -> bool: return str(o.name) == (c as String).trim_prefix("named:"))
		for o: CollisionObject3D in l:
			var rid := o.get_rid()
			var sp: RID = PhysicsServer3D.area_get_space(rid) if o is Area3D else PhysicsServer3D.body_get_space(rid)
			hidden.append([o, rid, sp])
			if o is Area3D:
				PhysicsServer3D.area_set_space(rid, RID())
			else:
				PhysicsServer3D.body_set_space(rid, RID())


func _kind(n: Node) -> String:
	var s: Variant = n.get_script()
	return (s as Script).resource_path.get_file() if s != null else n.get_class()


func _kinds(n: Node, out: Dictionary) -> void:
	if n.is_physics_processing():
		out[_kind(n)] = int(out.get(_kind(n), 0)) + 1
	for c in n.get_children():
		_kinds(c, out)


func _scripts_off(n: Node, only := "") -> void:
	if n.is_physics_processing() and (only == "" or _kind(n) == only):
		n.set_physics_process(false)
		off_scripts.append(n)
	for c in n.get_children():
		_scripts_off(c, only)


func _end() -> void:
	for h: Array in hidden:
		if is_instance_valid(h[0]):
			if h[0] is Area3D:
				PhysicsServer3D.area_set_space(h[1], h[2])
			else:
				PhysicsServer3D.body_set_space(h[1], h[2])
	hidden = []
	for n: Node in off_scripts:
		if is_instance_valid(n):
			n.set_physics_process(true)
	off_scripts = []
	PhysicsServer3D.set_active(true)


func _kinds_now() -> Dictionary:
	var k := {}
	_kinds(scene, k)
	return k


## a collision object's shapes' world box
func _box(o: CollisionObject3D) -> AABB:
	var b := AABB()
	var first := true
	for so in o.get_shape_owners():
		var xf: Transform3D = o.global_transform * o.shape_owner_get_transform(so)
		for k in o.shape_owner_get_shape_count(so):
			var sh: Shape3D = o.shape_owner_get_shape(so, k)
			var bb := xf * sh.get_debug_mesh().get_aabb()
			b = bb if first else b.merge(bb)
			first = false
	return b


## the town frame's largest collider boxes, the movers' boxes, and how many town boxes each mover's box meets
func _bounds() -> void:
	var tf: Node = scene.get("anchor").get_node_or_null("TheodigaTownFrame")
	var sb: Node = scene.get("anchor").get_node_or_null("Strongbow")
	var town: Array = []
	_collect(tf, town)
	var boxes: Array = []
	for o: CollisionObject3D in town:
		boxes.append([o, _box(o)])
	boxes.sort_custom(func(a: Array, b: Array) -> bool: return (a[1] as AABB).get_longest_axis_size() > (b[1] as AABB).get_longest_axis_size())
	for i in mini(8, boxes.size()):
		var o: CollisionObject3D = boxes[i][0]
		var kinds := {}
		for so in o.get_shape_owners():
			for k in o.shape_owner_get_shape_count(so):
				var c := o.shape_owner_get_shape(so, k).get_class()
				kinds[c] = int(kinds.get(c, 0)) + 1
		print("PROBE town box %s %s size %s at %s shapes %s" % [o.name, str(o.get_parent().name), str((boxes[i][1] as AABB).size.round()), str((boxes[i][1] as AABB).get_center().round()), JSON.stringify(kinds)])
	if sb != null:
		var mv: Array = []
		_collect(sb, mv)
		for o: CollisionObject3D in mv:
			if o is AnimatableBody3D:
				var bb := _box(o)
				var n := 0
				for e: Array in boxes:
					if (e[1] as AABB).intersects(bb):
						n += 1
				print("PROBE mover %s size %s at %s meets %d town boxes" % [o.get_path(), str(bb.size.round()), str(bb.get_center().round()), n])


## --series: the physics time against the lifts' states, 30-frame windows, 1,800 frames as built, then 1,800 with the cars'
## collision mask cleared (they no longer test themselves against the static world; a walker still meets them on its mask)
var _ser_f := 0
var _ser_buf: Array = []
func _series() -> bool:
	var lifts: Array = []
	_find_script(scene, "cliff_lift.gd", lifts)
	_ser_buf.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	_ser_f += 1
	if _ser_f == 1800 and OS.get_cmdline_user_args().has("--mask0"):
		for L: Node in lifts:
			var car: CollisionObject3D = L.get("car")
			if car != null:
				print("PROBE car %s layer %d mask %d -> mask 0" % [car.name, car.collision_layer, car.collision_mask])
				car.collision_mask = 0
	if _ser_f == 150 or _ser_f == 1500:
		var cen := {}
		_census(scene, cen)
		print("PROBE census f%d %s" % [_ser_f, JSON.stringify(cen)])
	if _ser_f == 100:
		var ll: Array = []
		_find_script(scene, "cliff_lift.gd", ll)
		for L: Node in ll:
			var car: Node3D = L.get("car")
			var gate: Node3D = L.get("gate_node")
			for pair: Array in [["car", car], ["gate", gate]]:
				var nd: Node3D = pair[1]
				if nd == null:
					continue
				var cls := {}
				_classes(nd, cls)
				var t0 := Time.get_ticks_usec()
				for i in 5:
					nd.position.y += 0.001
				var t1 := Time.get_ticks_usec()
				for i in 5:
					nd.position.y -= 0.001
				var t2 := Time.get_ticks_usec()
				print("PROBE %s %s: move %.2f ms each; parent %s; subtree %s; listeners %s" % [L.name, pair[0], (t2 - t0) / 10000.0, nd.get_parent().get_class(), JSON.stringify(cls), str(nd.is_transform_notification_enabled())])
	if _ser_f % 300 == 200:
		# every node that runs _process, by script: one _process(1/60) call each, timed (no tree walk inside the timing)
		var procs: Array = []
		_processing(scene, procs)
		var by := {}
		for n: Node in procs:
			if not n.has_method("_process"):
				continue
			var t0 := Time.get_ticks_usec()
			n.call("_process", 1.0 / 60.0)
			var k := _kind(n)
			by[k] = int(by.get(k, 0)) + (Time.get_ticks_usec() - t0)
		var ks := by.keys()
		ks.sort_custom(func(a2: String, b2: String) -> bool: return int(by[a2]) > int(by[b2]))
		var top := []
		for k: String in ks.slice(0, 12):
			top.append("%s %.2f" % [k, int(by[k]) / 1000.0])
		print("PROBE process f%04d (%d nodes, ms): %s" % [_ser_f, procs.size(), ", ".join(top)])
	if _ser_f % 30 == 15:
		var cam: Camera3D = scene.get("cam")
		var p := cam.global_position
		var t0 := Time.get_ticks_usec()
		for i in 5:
			scene.call("_min_fly_y", p.x, p.z)
		var t1 := Time.get_ticks_usec()
		for i in 5:
			scene.call("_under_ground_ok", p)
		var t2 := Time.get_ticks_usec()
		var sbm: Node = scene.get("anchor").get_node_or_null("Strongbow")
		if sbm != null:
			sbm.call("step_caravan_trains", 1.0 / 60.0)
		var t3 := Time.get_ticks_usec()
		for L: Node in lifts:
			L.call("step_lift", 1.0 / 60.0)
		var t4 := Time.get_ticks_usec()
		print("PROBE timed f%04d min_fly_y %.2f ms, under_ground_ok %.2f ms (each), caravans %.2f ms, lifts %.2f ms" % [_ser_f, (t1 - t0) / 5000.0, (t2 - t1) / 5000.0, (t3 - t2) / 1000.0, (t4 - t3) / 1000.0])
	if _ser_f % 30 == 0:
		_ser_buf.sort()
		var st := []
		for L: Node in lifts:
			var car: Node3D = L.get("car")
			st.append("%s %s y%.0f" % [str(L.name).trim_prefix("CliffLift_"), str(L.get("_state")), car.global_position.y if car != null else 0.0])
		var rs: Dictionary = region.get("stats")
		var ex := {"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "objs": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			"active": int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), "pairs": int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)),
			"islands": int(Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT)), "proc": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1)}
		for k: String in ["ground_chunks", "tiles_loaded", "collision_moves", "sites_loaded", "streams_drawn"]:
			ex[k] = int(rs.get(k, 0))
		var wk: Variant = scene.get("walker")
		if wk is Node3D:
			ex["walker_y"] = snappedf((wk as Node3D).global_position.y, 0.1)
			if wk is CharacterBody3D:
				ex["walker_v"] = snappedf((wk as CharacterBody3D).velocity.length(), 0.1)
				ex["walker_pp"] = (wk as Node).is_physics_processing()
		print("PROBE f%04d physics p50 %.2f max %.2f %s  %s" % [_ser_f, _ser_buf[_ser_buf.size() / 2], _ser_buf[-1], JSON.stringify(ex), " | ".join(st)])
		_ser_buf = []
	if _ser_f >= 3600:
		print("PROBE done")
		OS.kill(OS.get_process_id())
		return true
	return false


func _find_script(n: Node, file: String, out: Array) -> void:
	if n.get_script() != null and (n.get_script() as Script).resource_path.get_file() == file:
		out.append(n)
	for c in n.get_children():
		_find_script(c, file, out)


## the nodes that work in the physics tick: internal physics processing (animation mixers on the physics callback, skeleton
## modifiers, physics-mode timers), scripted _physics_process, by class (a script's file where it has one)
func _census(n: Node, out: Dictionary) -> void:
	var k := ""
	if n.is_physics_processing_internal():
		k = "internal:" + n.get_class()
		if n is AnimationMixer:
			k += ":cb%d" % (n as AnimationMixer).callback_mode_process
	elif n.is_physics_processing():
		k = "script:" + _kind(n)
	if k != "":
		out[k] = int(out.get(k, 0)) + 1
	for c in n.get_children():
		_census(c, out)


func _classes(n: Node, out: Dictionary) -> void:
	out[n.get_class()] = int(out.get(n.get_class(), 0)) + 1
	for c in n.get_children():
		_classes(c, out)


func _processing(n: Node, out: Array) -> void:
	if n.is_processing() and n.get_script() != null:
		out.append(n)
	for c in n.get_children():
		_processing(c, out)


## --frames: the real frame time (p50 of 240 frames, usec between this script's _process calls) with each part off in turn:
## each internal-process class (set_process_internal false), each site near the stop (process disabled and hidden), between
## baselines. What holds the frame, not what a monitor's once-a-second max says
var _fr_cases: Array = []
var _fr_i := -1
var _fr_n := 0
var _fr_t := 0
var _fr_buf: Array = []
var _fr_undo: Array = []


func _fr_setup() -> void:
	var cen := {}
	var internal := {}
	_internal(scene, internal)
	var line := []
	for k: String in internal.keys():
		line.append("%s %d" % [k, (internal[k] as Array).size()])
	print("PROBE internal process: " + ", ".join(line))
	_fr_cases.append(["baseline", null])
	for k: String in internal.keys():
		if (internal[k] as Array).size() >= 3:
			_fr_cases.append(["no internal process: " + k, ["internal", internal[k]]])
			_fr_cases.append(["  baseline", null])
	var anc: Node = scene.get("anchor")
	for path: String in ["Strongbow", "TheodigaTownFrame", "TheodigaLevels", "TheodigaDam", "GodsHearthSites", "OidongHighRiftSites", "OpalValleySites"]:
		var nd := anc.get_node_or_null(path)
		if nd != null:
			_fr_cases.append(["site off: " + path, ["site", nd]])
			_fr_cases.append(["  baseline", null])
	for nm: String in ["TheodigaVillages", "TheodigaTown"]:
		var f := scene.find_child(nm, true, false)
		if f != null:
			_fr_cases.append(["site off: " + nm, ["site", f]])
			_fr_cases.append(["  baseline", null])
	for k: String in ["flora", "grass", "sky", "weather", "atmos"]:
		var v: Variant = scene.get(k)
		if v is Node:
			_fr_cases.append(["scene part off: " + k, ["site", v]])
			_fr_cases.append(["  baseline", null])
	_fr_next()


func _internal(n: Node, out: Dictionary) -> void:
	if n.is_processing_internal():
		var k := n.get_class()
		if not out.has(k):
			out[k] = []
		(out[k] as Array).append(n)
	for c in n.get_children():
		_internal(c, out)


func _fr_next() -> void:
	for u: Array in _fr_undo:
		var nd: Node = u[0]
		if not is_instance_valid(nd):
			continue
		if u[1] == "internal":
			nd.set_process_internal(true)
		else:
			nd.process_mode = u[2]
			if nd is Node3D:
				(nd as Node3D).visible = u[3]
	_fr_undo = []
	_fr_i += 1
	_fr_n = 0
	_fr_buf = []
	if _fr_i >= _fr_cases.size():
		return
	var c: Variant = _fr_cases[_fr_i][1]
	if c is Array:
		if c[0] == "internal":
			for nd: Node in (c[1] as Array):
				nd.set_process_internal(false)
				_fr_undo.append([nd, "internal"])
		else:
			var nd: Node = c[1]
			_fr_undo.append([nd, "site", nd.process_mode, (nd as Node3D).visible if nd is Node3D else true])
			nd.process_mode = Node.PROCESS_MODE_DISABLED
			if nd is Node3D:
				(nd as Node3D).visible = false


func _frames() -> bool:
	var now := Time.get_ticks_usec()
	if _fr_n >= 30:
		_fr_buf.append((now - _fr_t) / 1000.0)
	_fr_t = now
	_fr_n += 1
	if _fr_n < 270:
		return false
	_fr_buf.sort()
	print("PROBE frame %-55s p50 %.1f ms  p90 %.1f ms  gpu %.1f ms" % [_fr_cases[_fr_i][0], _fr_buf[_fr_buf.size() / 2], _fr_buf[int(_fr_buf.size() * 0.9)], RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())])
	_fr_next()
	if _fr_i >= _fr_cases.size():
		print("PROBE done")
		OS.kill(OS.get_process_id())
		return true
	return false
