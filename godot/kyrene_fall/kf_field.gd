extends RefCounted
## The debris field round one eye (kf_sites.gd is the host `h`): what lies there, how finely it is drawn, the sand under it and what of it is solid.
## Everything is a function of its place, so walking away and back finds the same field. Working it out takes a second or so, so on foot it is done
## on a worker thread each time the eye has gone MOVED metres, and put up whole when it is ready; a shot waits for it.
## An entry is [kind, Transform3D, metres across, place]; the kinds are kf_scrap.gd's.

const KRand := preload("res://tests/rand/krand.gd")
const Workers := preload("res://krator/kworkers.gd")
const Scrap := preload("res://kyrene_fall/kf_scrap.gd")
const Trail := preload("res://kyrene_fall/kf_trail.gd")
const Darling := preload("res://kyrene_fall/kf_darling.gd")
const MOVED := 60.0
const SECTORS := 8                          # each its own MultiMesh with its true bounds, so what is behind the eye is not drawn
const REACH := {"house": 9000.0, "car": 3000.0, "sheet": 600.0}
const FRAMES := ["girder", "window", "hoop", "carcass", "pile", "truss"]        # what lies round a window lattice: no hull, no floors
const WIND := 0.5                                                               # the way the sand moves
const LITTER := 20.0                        # metres of a litter cell
const TILE := 32.0                          # metres of a tile of solid ground

static var _forms := {}                     # kind + level -> ArrayMesh
static var _faces := {}                     # kind -> PackedVector3Array, the whole form's

var h: Node3D
var base := []                              # what was laid once: the towers, and what lies round a landmark
var at := Vector2.INF                       # where it was last put up for
var node := Node3D.new()
var litter := Node3D.new()
var solid := Node3D.new()                   # what can be bumped into, near the walker
var pieces := 0
var triangles := 0
var _cells := {}                            # [class, x, z] -> entries, the cells in reach
var _shed := {}                             # place of the piece that shed them -> entries
var _close := []                            # entries near enough to be walked to before the next round
var _live := {}                             # entry's name -> StaticBody3D
var _task := -1
var _next := {}
var _rise := []                             # a round being put up: [its pieces, its litter, sets to go, litter kinds to go]


func clear() -> void:
	drop()
	base.clear()
	_cells.clear()
	_shed.clear()
	_close = []
	at = Vector2.INF
	for n in node.get_children() + litter.get_children():
		n.free()
	unstand()


func unstand() -> void:
	for n in solid.get_children():
		n.free()
	_live.clear()


static func form(kind: String, level: int) -> ArrayMesh:
	var k := "%s/%d" % [kind, level]
	if not _forms.has(k):
		_forms[k] = Scrap.make(kind, level)
	return _forms[k]


# ---- what lies where ----

## the way up of the ground over r metres round w
func up(w: Vector2, r: float) -> Vector3:
	return Vector3(h.height(w.x - r, w.y) - h.height(w.x + r, w.y), 2.0 * r, h.height(w.x, w.y - r) - h.height(w.x, w.y + r)).normalized()


func _put(out: Array, kind: String, w: Vector2, d: float, b: Basis, y: float) -> void:
	out.append([kind, Transform3D(b.scaled(Vector3.ONE * d / 100.0), Vector3(w.x, y, w.y)), d, w])


## a piece of wreckage d metres across, with the sand it has gathered and the scar it made
func lay(out: Array, w: Vector2, d: float, u: float, yaw: float) -> void:
	var r := func(k: int) -> float: return KRand.unit(KRand.hash_ints(4400, [roundi(w.x * 10.0), roundi(w.y * 10.0), k]))
	var kinds: Array = FRAMES if h.site.begins_with("kf-lattice") and d >= 8.0 else (Scrap.BIG if d >= 8.0 else Scrap.SMALL)
	var kind: String = kinds[int(u * 997.0) % kinds.size()]
	if d >= 60.0 and kind == "tank":                                            # no vessel was a hundred metres through
		kind = "hoop"
	var way := up(w, d * 0.4)
	var tilt: float = (0.40 if d < 8.0 else 0.12) * (r.call(0) - 0.5)
	var b := Basis(Quaternion(Vector3.UP, way)) if d < 8.0 else Basis.IDENTITY    # small things lie with the slope; big ones went into it
	b = b * Basis(Vector3.RIGHT.rotated(Vector3.UP, TAU * r.call(1)), tilt) * Basis(Vector3.UP, yaw)
	var here: float = h.height(w.x, w.y)
	var low := here
	if d >= 8.0:                                                                # on the lowest ground under it
		low = INF
		for a in 4:
			var o := w + Vector2.from_angle(TAU * a / 4.0) * d * 0.4
			low = minf(low, h.height(o.x, o.y))
	_put(out, kind, w, d, b, low - d * (0.02 + 0.25 * absf(tilt) + 0.05 * r.call(2)))
	if d < 2.5:
		return
	var lie := Basis(Quaternion(Vector3.UP, way))
	var flat := 1.0 if d < 60.0 else 0.55
	_put(out, "drift", w, d * (0.85 + 0.4 * r.call(3)), lie * Basis(Vector3.UP, WIND + 0.7 * (r.call(4) - 0.5)) * Basis.from_scale(Vector3(1, flat * (0.6 + 0.7 * r.call(5)), 1)), here)
	if d >= 8.0 and d < 60.0 and r.call(6) < 0.7:
		_put(out, "scar", w, d * 0.95, lie * Basis(Vector3.UP, atan2(-Trail.TRACK.y, Trail.TRACK.x) + 0.3 * (r.call(7) - 0.5)), here)


## everything within reach of e, made or remembered; what is out of reach is let go
func gather(e: Vector2) -> Array:
	var out := base.duplicate()
	var o: Vector2 = h._px * 2000.0
	var keep := {}
	if h.on_trail():
		for kind: String in REACH:
			var s: float = Trail.CELL[kind]
			var r: float = REACH[kind]
			for cz in range(floori((o.y + e.y - r) / s), floori((o.y + e.y + r) / s) + 1):
				for cx in range(floori((o.x + e.x - r) / s), floori((o.x + e.x + r) / s) + 1):
					if Vector2((cx + 0.5) * s, (cz + 0.5) * s).distance_to(o + e) > r + s * 0.5:
						continue
					var k := [kind, cx, cz]
					if not _cells.has(k):
						var got := []
						for t: Array in h._trail.cell(kind, cx, cz):
							var w := Vector2(t[0], t[1]) - o
							if w.length() > 12.0 + t[2] * 1.5:                    # the stop itself is clear
								lay(got, w, t[2], t[3], t[4])
						_cells[k] = got
					keep[k] = _cells[k]
					out.append_array(_cells[k])
		_cells = keep
	var shed := {}
	for q: Array in out.duplicate():
		if q[2] < 8.0 or q[0] in ["drift", "scar"] or q[3].distance_to(e) > 1400.0 + q[2] * 8.0:
			continue
		var k: Vector2 = q[3]
		if not _shed.has(k):
			var got := []
			for t: Array in Trail.spill(k.x + o.x, k.y + o.y, q[2]):
				var w := Vector2(t[0], t[1]) - o
				if not h._cleared(w):
					lay(got, w, t[2], t[3], t[4])
			_shed[k] = got
		shed[k] = _shed[k]
		out.append_array(_shed[k])
	_shed = shed
	return out


# ---- how it is drawn ----

## which form at so many times its own size away: 0 whole, 1 plain, 2 bare, -1 a speck
static func level(times: float, d: float, sand: bool) -> int:
	if times > (150.0 if sand else 600.0):
		return -1
	return 0 if times < (40.0 if d >= 8.0 else 22.0) else (1 if sand or times < 110.0 else 2)


func _row(b: PackedFloat32Array, t: Transform3D) -> void:
	b.append_array([t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z])


## the round for e, worked out away from the scene tree: runs on a worker
func _work(e: Vector2, bits: bool, ground: bool) -> void:
	var sets := {}                                                              # [kind, level, sector] -> PackedFloat32Array
	var close := []
	var n := 0
	for q: Array in gather(e):
		var sand: bool = q[0] in ["drift", "scar"]
		n += 0 if sand else 1
		var far: float = q[3].distance_to(e)
		if far < 120.0 + q[2] * (3.6 if q[0] == "scar" else 1.0):
			close.append(q)
		var l := level(far / q[2], q[2], sand)
		if l < 0:
			continue
		var k := [q[0], l, int((q[3] - e).angle() / TAU * SECTORS + SECTORS) % SECTORS]
		if not sets.has(k):
			sets[k] = PackedFloat32Array()
		_row(sets[k], q[1])
	var small := _bits(e) if bits else {}
	for k: String in small:
		for q: Array in small[k]:
			if k != "stone" and q[2] > 0.9 and q[3].distance_to(e) < 120.0 and not h._cleared(q[3]):   # the town keeps its lanes clear
				close.append(q)
	_next = {"at": e, "sets": sets, "close": close, "pieces": n, "bits": small, "ground": h.ground_arrays(e) if ground else []}


## stones and scrap too small for the trail's own classes, a cell at a time, thinner further out
func _bits(e: Vector2) -> Dictionary:
	var out := {}
	var salt: int = String(h.site).hash() & 0x7fffffff
	for cz in range(floori((e.y - 150.0) / LITTER), floori((e.y + 150.0) / LITTER) + 1):
		for cx in range(floori((e.x - 150.0) / LITTER), floori((e.x + 150.0) / LITTER) + 1):
			var r := func(m: int, k: int) -> float: return KRand.unit(KRand.hash_ints(salt, [cx, cz, m, k]))
			var far := Vector2((cx + 0.5) * LITTER, (cz + 0.5) * LITTER).distance_to(e)
			for m in int(56.0 * clampf(1.25 - far / 130.0, 0.0, 1.0)):
				var w := Vector2(cx + r.call(m, 0), cz + r.call(m, 1)) * LITTER
				var stone := m % 9 < 5
				if h._noise.get_noise_2d(w.x * 14.0, w.y * 14.0) < (-0.10 if stone else 0.0):
					continue                                                    # it lies in drifts, not evenly
				if h.site == "kf-darling" and Darling.taken(w.dot(h._ax), w.dot(h._side), 1.5):
					continue
				var kind: String = "stone" if stone else Scrap.SMALL[int(r.call(m, 2) * 97.0) % Scrap.SMALL.size()]
				var z: float = (0.10 + 0.5 * pow(r.call(m, 3), 4.0)) if stone else (0.35 + 1.6 * pow(r.call(m, 3), 4.0))
				var b := Basis(Quaternion(Vector3.UP, up(w, 1.0))) * Basis(Vector3.UP, TAU * r.call(m, 4))
				out.get_or_add(kind, []).append([kind, Transform3D(b.scaled(Vector3.ONE * z / 100.0), Vector3(w.x, h.height(w.x, w.y) - 0.04 * z, w.y)), z, w])
	return out


## put the finished round up: out of sight, for up to `ms` a call (-1: all of it), then changed for the old one at once. True when it is done
func _put_up(ms := -1.0) -> bool:
	var t0 := Time.get_ticks_usec()
	if _rise.is_empty():
		_rise = [Node3D.new(), Node3D.new(), _next.sets.keys(), _next.bits.keys()]
		for k in 2:
			_rise[k].visible = false
			[node, litter][k].add_child(_rise[k])
		triangles = 0
	while not (_rise[2].is_empty() and _rise[3].is_empty()):
		if not _rise[2].is_empty():
			var k: Array = _rise[2].pop_back()
			_many(k[0], k[1], _next.sets[k], _rise[0])
		else:
			var kind: String = _rise[3].pop_back()
			var b := PackedFloat32Array()
			for q: Array in _next.bits[kind]:
				_row(b, q[1])
			_many(kind, 0, b, _rise[1])
		if ms >= 0.0 and Time.get_ticks_usec() - t0 > ms * 1000.0:
			return false
	for k in 2:
		for n in [node, litter][k].get_children():
			if n != _rise[k]:
				n.queue_free()
				n.visible = false
		_rise[k].visible = true
	at = _next.at
	_close = _next.close
	pieces = _next.pieces
	if not _next.ground.is_empty():
		h.ground_up(_next.ground)
	_next = {}
	_rise = []
	return true


func _many(kind: String, l: int, rows: PackedFloat32Array, to: Node3D) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = form(kind, l)
	mm.instance_count = rows.size() / 12
	mm.buffer = rows
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = h._earth if kind in ["drift", "scar", "stone"] else h._steel
	n.extra_cull_margin = 120.0                                                 # Krator's curve, as far as any of it is drawn
	if l == 2 or kind == "stone":
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF              # a dozen pixels high at most
	to.add_child(n)
	triangles += mm.mesh.surface_get_array_len(0) / 3 * mm.instance_count


## put it up for e now, and wait for it
func now(e: Vector2, bits: bool, ground := true) -> void:
	drop()
	_work(e, bits, ground)
	_put_up()
	print("field: %d pieces, %d thousand triangles from here" % [pieces, triangles / 1000])


## keep up with an eye on the move
func follow(e: Vector2, bits: bool, ground: bool) -> void:
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			wait()
	elif not _next.is_empty():
		_put_up(3.0)
	elif at != Vector2.INF and e.distance_to(at) > MOVED:
		_task = Workers.track(WorkerThreadPool.add_task(_work.bind(e, bits, ground), false, "Kyrene's debris field"), "Kyrene's debris field")


func wait() -> void:
	if _task >= 0:
		Workers.join(_task)
		_task = -1


## finish what is under way and throw it away
func drop() -> void:
	wait()
	_next = {}
	for k in mini(2, _rise.size()):
		_rise[k].free()
	_rise = []


## the nearest big piece to the middle from lo to hi metres across: its entry, or []
func nearest(lo: float, hi: float, e := Vector2.ZERO) -> Array:
	var best := []
	for q: Array in gather(e):
		if q[0] in Scrap.BIG and q[2] >= lo and q[2] <= hi and (best.is_empty() or q[3].distance_to(e) < best[3].distance_to(e)):
			best = q
	return best


# ---- what can be bumped into ----

## stand up whatever is near p, 3 ms of it at a time (all of it with `all`), and take down what is far behind
func stand(p: Vector2, all := false) -> void:
	var t0 := Time.get_ticks_usec()
	var more := func() -> bool: return all or Time.get_ticks_usec() - t0 < 3000
	var tile := Vector2i(floori(p.x / TILE), floori(p.y / TILE))
	var want := {}
	for a in range(-1, 2):
		for b in range(-1, 2):
			var c := tile + Vector2i(a, b)
			want[c] = true
			if not _live.has(c) and not h.paved(Rect2(Vector2(c) * TILE, Vector2(TILE, TILE))) and (c == tile or more.call()):
				_body(c, _tile(c))
	for q: Array in _close:
		var off: float = q[3].distance_to(p) - q[2] * (3.6 if q[0] == "scar" else (1.4 if q[0] == "drift" else 0.8))
		if q[2] < 0.9 or off > 45.0:
			continue
		var k := [q[0], q[3]]
		want[k] = true
		if off < 30.0 and not _live.has(k) and more.call():
			if not _faces.has(q[0]):
				_faces[q[0]] = form(q[0], 0).get_faces()
			_body(k, q[1] * (_faces[q[0]] as PackedVector3Array)).set_meta("piece", q)
	for k: Variant in _live.keys():
		if not want.has(k):
			_live[k].queue_free()
			_live.erase(k)


func standing() -> int:
	return _live.size()


func _body(k: Variant, faces: PackedVector3Array) -> StaticBody3D:
	var m := ConcavePolygonShape3D.new()
	m.backface_collision = true                                                 # plate is solid from either side
	m.set_faces(faces)
	var c := CollisionShape3D.new()
	c.shape = m
	var b := StaticBody3D.new()
	b.add_child(c)
	solid.add_child(b)
	_live[k] = b
	return b


func _tile(c: Vector2i) -> PackedVector3Array:
	var pt := PackedVector3Array()
	for i in 17:
		for j in 17:
			var w := (Vector2(c) + Vector2(i, j) / 16.0) * TILE
			pt.append(Vector3(w.x, h.height(w.x, w.y), w.y))
	var f := PackedVector3Array()
	for i in 16:
		for j in 16:
			var a := i * 17 + j
			f.append_array([pt[a], pt[a + 1], pt[a + 18], pt[a], pt[a + 18], pt[a + 17]])
	return f


## the nearest place to p with nothing big on it
func open(p: Vector2) -> Vector2:
	for k in 400:
		var o := p + Vector2.from_angle(k * 2.4) * 1.5 * sqrt(k)
		if _close.all(func(q: Array) -> bool: return q[2] < 0.9 or q[0] in ["drift", "scar"] or q[3].distance_to(o) > q[2] * 0.7 + 1.0):
			return o
	return p
