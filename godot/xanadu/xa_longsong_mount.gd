extends RefCounted
## LONGSONG (`sq80bzd7ep`, the History Monks' head house) in the Xanadu Sphere's open world (`xanadu_open.tscn -- --drawn`):
## the monastery the Oidong valley's own scene builds (oidong/ov_monastery.gd: the same case, its rooms, its Vault), and the
## people, economy, affairs and operations that scene runs in it (godot/oidong.gd _setup_sim), on the sphere's drawn ground.
##   the seat     data/longsong-open/site.json (openworld/xanadu-sphere/tools/bake_longsong_site.py): the pin's drawn point,
##                moved about 400 m to level ground clear of the Lotus Mirror station, whose box covers part of the pin's
##   the ground   the monastery's own terrain laid into the region (`lay_ground`, after the stations): sunk under its rooms and
##                3 m under its courts, level with it at the box's edge, eased into the drawn ground over APRON past that
##   far off      its rock and buildings as one plain mesh (`far_node`), until it stands
##   near         the building, its props and its sims made on a worker, then its rigged figures one a frame. It stays once made: past
##                sleep_r it is hidden and still, its people and books as they were, and the clock moves them on when it wakes
## The monastery's code reads "world" points of the scene that seats it, its pin at the origin: here that is `frame`, a node at the
## seat, and every eye and height handed to it is in the frame's metres.
## Not here: the Shingkha lodge (its hamlet is the valley's; the Lotus Mirror lies there), and the walkers' navmesh (nothing in
## this world reads it: the people walk the plan's own graph). --no-longsong, --no-longsong-sim

const KWorkers := preload("res://krator/kworkers.gd")
const Monastery := preload("res://oidong/ov_monastery.gd")
const People := preload("res://oidong/ov_monastery_sim.gd")
const Econ := preload("res://oidong/ov_monastery_econ.gd")
const Affairs := preload("res://oidong/ov_monastery_affairs.gd")
const Ops := preload("res://oidong/ov_monastery_ops.gd")
const Cham := preload("res://oidong/ov_monastery_cham.gd")
const Audio := preload("res://oidong/ov_monastery_audio.gd")

const SITE := "res://data/longsong-open/site.json"
const APRON := 240.0             # metres past the box the drawn ground is eased over
const LOTUS_EASE := 50.0         # the apron ends this far short of the Lotus Mirror's box (its pieces stand on its own ground)
const TREE_CLEAR := 30.0         # no wild tree this near the box (oidong.gd MONASTERY_TREE_CLEAR)
const KEEP_BIN := 4.0
const WALKER_R := 0.30           # a person's width: its doors are 0.9 m (oidong.gd _narrow_walker)
const MASS_COLS := [Color(0.50, 0.46, 0.39), Color(0.62, 0.60, 0.55), Color(0.24, 0.07, 0.05)]

var region: RefCounted = null
var holder: Node3D = null
var site: Dictionary = {}
var seat := Vector2.ZERO          # the seat in the scene's frame
var xf := Transform3D.IDENTITY    # the monastery's page frame to the scene's
var box := Rect2()                # its ground, in the page's metres
var frame: Node3D = null
var far_node: MeshInstance3D = null
var mount_r := 2600.0
var sleep_r := 3400.0
var shape: Dictionary = {}

var monastery: RefCounted = null
var node: Node3D = null
var sim: Node3D = null
var econ: Node3D = null
var affairs: Node3D = null
var ops: Node3D = null
var cham: Node3D = null
var audio: RefCounted = null
var people: Node3D = null         # what the drawn people stand under

var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-longsong-sim")
var with_crowd := true
var stats := {"built": 0, "build_ms": 0, "step_ms_max": 0.0, "step_max": "", "steps": []}

var _host: Node = null            # the open world: its sky and its walker
var _task := -1
var _failed := false
var _job: Dictionary = {}
var _steps: Array = []            # [name, Callable]: what is left to do on the main thread
var _awake := false
var _masks: Array = []            # the sun's and the giant's light masks and the walker's radius as they were


func setup(p_region: RefCounted, p_holder: Node3D) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(SITE):
		return false
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SITE))
	if not (d is Dictionary) or not Monastery.present(d as Dictionary):
		return false
	site = d
	var s: Array = site["seat_drawn"]
	seat = region.call("sphere_to_scene", float(s[0]), float(s[1]))
	xf = Transform3D(Basis(Vector3.UP, float(site["ry"])), Vector3(seat.x, float(site["y"]), seat.y))
	var g: Dictionary = site["grid"]
	box = Rect2(float(g["x0"]), float(g["z0"]), float(int(g["nx"]) - 1) * float(g["cell"]), float(int(g["nz"]) - 1) * float(g["cell"]))
	site["box"] = [box.position.x, box.position.y, box.end.x, box.end.y]
	frame = Node3D.new()
	frame.name = "LongsongFrame"
	frame.position = Vector3(seat.x, 0.0, seat.y)
	holder.add_child(frame)
	far_node = _far_mesh()
	frame.add_child(far_node)
	return true


static func _heights(b64: String) -> PackedFloat32Array:
	var raw := Marshalls.base64_to_raw(b64)
	var out := PackedFloat32Array()
	out.resize(raw.size() / 2)
	for k in range(out.size()):
		out[k] = float(raw.decode_s16(k * 2)) * 0.01
	return out


## the monastery's ground in the region's: after the stations' own (the Lotus Mirror's reaches 600 m past its box, over this).
## Inside the box its own; past it the edge's height, eased into what is drawn there
func lay_ground() -> void:
	if site.is_empty() or not shape.is_empty():
		return
	var g: Dictionary = site["grid"]
	var cell := float(g["cell"])
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var src := _heights(str(g["open"]))
	var pad := int(round(APRON / cell))
	var mx := nx + 2 * pad
	var mz := nz + 2 * pad
	var y := float(site["y"])
	var lot: Array = site["lotus_drawn"]
	var lc: Vector2 = region.call("sphere_to_scene", float(lot[0]), float(lot[1]))
	var lh := float(site["lotus_half"])
	var H := PackedFloat32Array()
	var W := PackedFloat32Array()
	H.resize(mx * mz)
	W.resize(mx * mz)
	for j in range(mz):
		var cj := clampi(j - pad, 0, nz - 1)
		for i in range(mx):
			var ci := clampi(i - pad, 0, nx - 1)
			var out := Vector2(float(i - pad - ci), float(j - pad - cj)).length() * cell
			var w := 1.0 - smoothstep(0.0, APRON, out)
			if out > 0.0 and w > 0.0:
				var p := xf * Vector3(box.position.x + float(i - pad) * cell, 0.0, box.position.y + float(j - pad) * cell)
				w *= smoothstep(0.0, LOTUS_EASE, maxf(absf(p.x - lc.x), absf(p.z - lc.y)) - lh)
			H[j * mx + i] = y + src[cj * nx + ci]
			W[j * mx + i] = w
	var ax := xf.basis * Vector3(1, 0, 0)
	var az := xf.basis * Vector3(0, 0, 1)
	shape = region.call("add_shape", {"c": seat, "ax": Vector2(ax.x, ax.z), "az": Vector2(az.x, az.z),
		"gx0": box.position.x - float(pad) * cell, "gz0": box.position.y - float(pad) * cell, "cell": cell, "nx": mx, "nz": mz,
		"H": H, "W": W, "id": "longsong"})


## its rock, its terraces and a block a room, one mesh of plain colours: what is seen of it from past mount_r
func _far_mesh() -> MeshInstance3D:
	var g: Dictionary = site["grid"]
	var cell := float(g["cell"])
	var nx := int(g["nx"])
	var nz := int(g["nz"])
	var h := _heights(str(g["far"]))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(nz):
		for i in range(nx):
			var a := j * nx + i
			var gx := (h[j * nx + mini(i + 1, nx - 1)] - h[j * nx + maxi(i - 1, 0)]) / (2.0 * cell)
			var gz := (h[mini(j + 1, nz - 1) * nx + i] - h[maxi(j - 1, 0) * nx + i]) / (2.0 * cell)
			st.set_normal(Vector3(-gx, 1.0, -gz).normalized())
			st.set_color(Color(0.10, 0.13, 0.05).lerp(Color(0.29, 0.28, 0.26), smoothstep(0.35, 1.1, Vector2(gx, gz).length())))
			st.add_vertex(Vector3(box.position.x + float(i) * cell, h[a], box.position.y + float(j) * cell))
	for j in range(nz - 1):
		for i in range(nx - 1):
			var a := j * nx + i
			for k: int in [a, a + 1, a + nx, a + 1, a + nx + 1, a + nx]:
				st.add_index(k)
	var base := nx * nz
	for m_v: Variant in (site["mass"] as Array):
		var m: Array = m_v
		var lo := Vector3(float(m[0]), float(m[1]), float(m[2])) * 0.1
		var hi := Vector3(float(m[3]), float(m[4]), float(m[5])) * 0.1 + Vector3(0, 0.8, 0)
		st.set_color(MASS_COLS[int(m[6])])
		# (the four walls and the top; clockwise seen from outside)
		for f: Array in [[Vector3(0, 0, -1), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, lo.y, lo.z)],
				[Vector3(0, 0, 1), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, lo.y, hi.z)],
				[Vector3(-1, 0, 0), Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, lo.y, hi.z)],
				[Vector3(1, 0, 0), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, lo.y, lo.z)],
				[Vector3(0, 1, 0), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z)]]:
			st.set_normal(f[0])
			for k in range(1, 5):
				st.add_vertex(f[k])
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.add_index(base + k)
			base += 4
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	st.set_material(mat)
	var mi := MeshInstance3D.new()
	mi.name = "LongsongFar"
	mi.mesh = st.commit()
	mi.transform = Transform3D(xf.basis, Vector3(0.0, xf.origin.y, 0.0))
	return mi


## no wild tree or scatter in its walls or within TREE_CLEAR of them
func keep_plants(flora: Object) -> void:
	if flora == null or site.is_empty():
		return
	var tb: Dictionary = flora.get("trail_bins")
	var b := box.grow(TREE_CLEAR)
	var n := 0
	var z := b.position.y
	while z <= b.end.y:
		var x := b.position.x
		while x <= b.end.x:
			var p := xf * Vector3(x, 0.0, z)
			tb[Vector2i(floori(p.x / KEEP_BIN), floori(p.z / KEEP_BIN))] = true
			n += 1
			x += KEEP_BIN * 0.7
		z += KEEP_BIN * 0.7
	stats["keep_stamps"] = n


## its ground as one paved lot (the world's grass stays out: the ground it would grow on lies under the monastery's own)
func paving() -> Dictionary:
	var c := box.get_center()
	return {"xf": xf, "lots": [{"x": c.x, "z": c.y, "w": box.size.x, "d": box.size.y, "ry": 0.0}], "ways": []}


## its box in the scene's frame
func scene_rect() -> Rect2:
	var a := xf * AABB(Vector3(box.position.x, 0.0, box.position.y), Vector3(box.size.x, 1.0, box.size.y))
	return Rect2(a.position.x, a.position.z, a.size.x, a.size.z)


## the drawn ground under a point of the frame's
func ground_in_frame(x: float, z: float) -> float:
	return float(region.call("height_at", x + seat.x, z + seat.y))


func _to_frame(p: Vector3) -> Vector3:
	return frame.global_transform.affine_inverse() * p


func distance_to(cam_global: Vector3) -> float:
	if frame == null or not frame.is_inside_tree():
		return INF
	return frame.global_position.distance_to(cam_global)


## under its own ground or in a room of it: a walker there is where they should be
func contains_point(p: Vector3) -> bool:
	if monastery == null or not _awake:
		return false
	var q := _to_frame(p)
	return float(monastery.call("inside", q.x, q.z)) > 0.0


## the ground of its courts (they lie over the region's), NAN off them
func terrain_h(x: float, z: float) -> float:
	if monastery == null or not _awake:
		return NAN
	var q := _to_frame(Vector3(x, 0.0, z))
	return float(monastery.call("terrain_h", q.x, q.z))


func is_busy() -> bool:
	return _task >= 0


# ------------------------------------------------------------------------------------------------- building it
func update(cam_global: Vector3) -> void:
	if frame == null or not frame.is_inside_tree():
		return
	var d := distance_to(cam_global)
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
		return
	if not _steps.is_empty():
		_run_steps(1)
		return
	if monastery != null:
		if _awake and d > sleep_r:
			_wake(false)
		elif not _awake and d < mount_r:
			_wake(true)
		return
	if auto and not _failed and d < mount_r:
		_start()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build.bind(_job), false, "longsong"), "longsong")


func mount_now() -> void:
	if frame == null or _failed:
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	elif monastery == null:
		_start()
		_build(_job)
		_finish()
	_run_steps(_steps.size())
	if not _awake and monastery != null:
		_wake(true)


func _start() -> void:
	var town := Node3D.new()
	town.name = "Longsong"
	town.visible = false      # (till _wake)
	_job = {"town": town, "t0": Time.get_ticks_msec(), "clock": _clock()}


## on a worker, all but the rigged figures: `town` is outside the tree till _finish. The parts are set up in the scene's own order
## (godot/oidong.gd _setup_sim): the people, the economy on their clock, then what reads it
func _build(J: Dictionary) -> void:
	var town: Node3D = J["town"]
	var mo := Monastery.new()
	if not mo.build_shell(town, site):
		return
	mo.dress(true)
	J["monastery"] = mo
	if not with_sim:
		return
	var day := int(J["clock"][0])
	var hour := float(J["clock"][1])
	var part := func(key: String, script: GDScript, node_name: String, before: Callable, args: Array) -> Node3D:
		var n: Node3D = script.new()
		n.name = node_name
		town.add_child(n)
		if before.is_valid():
			before.call(n)
		if not bool(n.callv("setup", args)):
			n.free()
			return null
		J[key] = n
		return n
	var pe: Node3D = part.call("sim", People, "MonasterySim", Callable(), [mo, null, day, hour])
	var ec: Node3D = part.call("econ", Econ, "MonasteryEcon", func(n: Node3D) -> void: n.set("ground_fn", Callable(self, "ground_in_frame")), [mo, hour])
	if pe != null and ec != null:
		pe.call("bind_econ", ec)
	var af: Node3D = part.call("affairs", Affairs, "MonasteryAffairs", Callable(), [mo, ec, day, hour])
	var op: Node3D = part.call("ops", Ops, "MonasteryOps", Callable(), [mo, ec, null, Callable(), day, hour])
	if op != null and ec != null:
		ec.set("ops_wing", op)
	if op != null and mo.vault != null:
		mo.vault.set("ops_wing", op)
	part.call("cham", Cham, "MonasteryCham", func(n: Node3D) -> void: n.set("defer_dancers", true), [mo, ec, af, false])


func _finish() -> void:
	var J := _job
	_job = {}
	var town: Node3D = J["town"]
	if J.get("monastery") == null:
		_failed = true
		town.free()
		push_warning("xa_longsong_mount: Longsong did not build")
		return
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	var mo: RefCounted = J["monastery"]
	_steps = [["the building", func() -> void:
		frame.add_child(town)
		node = town]]
	for _k in range((mo.get("vault") as RefCounted).get("_due").size()):
		_steps.append(["a sealed one", func() -> void: (mo.get("vault") as RefCounted).call("spawn_next")])
	if J.get("cham") != null and with_crowd and KratorSimCrowd.has_character_pieces():
		for _k in range(Cham.DANCER_COUNT):
			_steps.append(["a dancer", func() -> void: (J["cham"] as Node).call("spawn_next")])
	if with_sim:
		_steps.append(["the drawn people", func() -> void:
			people = Node3D.new()
			people.name = "LongsongPeople"
			people.visible = false
			frame.add_child(people)
			if J.get("sim") != null and with_crowd and KratorSimCrowd.has_character_pieces():
				(J["sim"] as Node).call("setup_crowd", people)
			audio = Audio.new()
			audio.call("setup", town, mo)])
	_steps.append(["awake", func() -> void:
		monastery = mo
		sim = J.get("sim")
		econ = J.get("econ")
		affairs = J.get("affairs")
		ops = J.get("ops")
		cham = J.get("cham")
		stats["built"] = 1
		stats["monastery"] = mo.get("stats")
		stats["sim"] = sim.get("metrics") if sim != null else {}
		_wake(true)])


func _run_steps(n: int) -> void:
	for _k in range(mini(n, _steps.size())):
		var s: Array = _steps.pop_front()
		var t := Time.get_ticks_usec()
		(s[1] as Callable).call()
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		stats["ms: " + str(s[0])] = maxf(ms, float(stats.get("ms: " + str(s[0]), 0.0)))
		(stats["steps"] as Array).append(roundi(ms))
		if ms > float(stats["step_ms_max"]):
			stats["step_ms_max"] = ms
			stats["step_max"] = s[0]


func _clock() -> Array:
	var h := _find_host()
	if h == null:
		return [0, 9.5]
	var sky: Object = h.get("sky")
	return [int(floorf(float(sky.get("day")))), float(sky.get("hour"))]


func _find_host() -> Node:
	if _host == null and holder != null:
		var h := holder.get_parent()
		while h != null and not ("sky" in h and h.get("sky") != null):
			h = h.get_parent()
		_host = h
	return _host


## awake: drawn, solid and living, the far mesh put away, the sun and the giant kept out of its rooms (the indoor layer has the
## rooms' own light). Asleep: none of it drawn or stepped, all of it kept
func _wake(on: bool) -> void:
	_awake = on
	far_node.visible = not on
	for n: Node3D in [node, people]:
		if n != null:
			n.visible = on
			n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	var h := _find_host()
	if h == null:
		return
	var sky: Object = h.get("sky")
	var lights: Array = [sky.get("sun"), sky.get("shine")]
	var cap := _walker_shape(h)
	if on:
		_masks = []
		for L: Variant in lights:
			_masks.append((L as Light3D).light_cull_mask if L != null else 0)
			if L != null:
				(L as Light3D).light_cull_mask = 1
		_masks.append(cap.radius if cap != null else 0.0)
		if cap != null:
			cap.radius = minf(cap.radius, WALKER_R)
	elif _masks.size() == 3:
		for k in range(2):
			if lights[k] != null:
				(lights[k] as Light3D).light_cull_mask = int(_masks[k])
		if cap != null:
			cap.radius = float(_masks[2])


static func _walker_shape(h: Node) -> CapsuleShape3D:
	var w: Variant = h.get("walker")
	if w is Node:
		for c in (w as Node).get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is CapsuleShape3D:
				return (c as CollisionShape3D).shape
	return null


## a frame of it (godot/oidong.gd _process): the rooms' light, then the people, who step the economy on their own clock
func tick(dt: float, day: float, hour: float, cam: Vector3, sun_up: float) -> void:
	if monastery == null or not _awake:
		return
	var eye := _to_frame(cam)
	var d := int(floorf(day))
	monastery.call("update", sun_up, eye, dt)
	if sim != null:
		sim.call("step", dt, d, hour, eye)
	elif econ != null:
		econ.call("advance_to", float(d) * 1440.0 + hour * 60.0)
	if affairs != null:
		affairs.call("step", dt, d, hour)
	if ops != null:
		ops.call("step", dt, d, hour)
	if cham != null:
		cham.call("step", dt, d, hour)
	if audio != null:
		audio.call("step", dt, monastery, affairs, cham)
