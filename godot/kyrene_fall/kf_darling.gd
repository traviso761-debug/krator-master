extends RefCounted
## Darling, the scrap town (openworld/kyrene-fall/PLAN-DARLING.md), a massing at true scale: the sun tube, rolled crosswise, is its west wall
## and its market hall, the break in it the gate; the terraced end cap its east side; hull-plate walls close the two ends.
## Houses are the frontier Yuni pack (data/modhouse/yuni-frontier.json, KModDraw). `s` is metres along the slide, `c` across it.

const KModDraw := preload("res://krator/modhouse/kmod_draw.gd")
const TUBE_S := -430.0                      # the tube's axis
const FOOT_S := -150.0                      # the terrace's first step
const TREAD := 27.0
const RISE := 9.5
const STREETS := [-362.0, -300.0, -238.0]   # three streets along the tube, then the foot street under the first step
const END_C := 338.0                        # the end walls
const STEP_ROWS := 3                        # steps with houses; the ones above are fields

var h: Node3D                               # kf_sites
var sh: RefCounted
var at := {}                                # house id -> [Transform3D]
var count := {"poor": 0, "middle": 0, "rich": 0, "civic": 0}


func build(host: Node3D, shell: RefCounted, pos: Callable, g: Dictionary) -> void:
	h = host
	sh = shell
	_streets()
	_steps(pos, g)
	_walls()
	_hall()
	_yard()
	_houses()
	print("Darling: %s houses, about %d people at 5.5 a house" % [count, int((count.poor + count.middle + count.rich) * 5.5)])


func _lot(kind: String, s: float, c: float, y: float, face: float, a: int, b: int) -> void:
	var id := "yu_fr_%s#%d" % [kind, 1 if h._r(a, b, "pick") < 0.6 else 0]      # 1 is the basalt one of the poor pair
	if kind == "civic":
		id = "yu_fr_civic#%d" % b
	count[kind] += 1
	var w: Vector2 = h._xz(s, c)
	var f: Vector2 = h._ax * face                                               # the front looks up or down the slide
	var z := Vector3(f.x, 0, f.y).rotated(Vector3.UP, (h._r(a, b, "turn") - 0.5) * 0.10)
	if kind != "civic" and h._r(a, b, "plate") < 0.75:                          # hull plate: a shade over the yard and a length of fence
		var x := Vector3.UP.cross(z)
		var o := Vector3(w.x, y, w.y) + x * (4.6 if h._r(a, b, "hand") < 0.5 else -4.6) + z * 5.2
		var e: float = 1.9 + 1.2 * h._r(a, b, "wide")
		for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			sh.beam(o + x * q.x * e * 0.9 + z * q.y * 1.7 - Vector3(0, 0.5, 0), o + x * q.x * e * 0.9 + z * q.y * 1.7 + Vector3(0, 3.0 - 0.35 * q.y, 0), 0.14)
		sh.quad(o + x * -e + z * -2.1 + Vector3(0, 3.45, 0), o + x * e + z * -2.1 + Vector3(0, 3.45, 0), o + x * e + z * 2.1 + Vector3(0, 2.65, 0), o + x * -e + z * 2.1 + Vector3(0, 2.65, 0))
		var f0 := Vector3(w.x, y, w.y) + z * 7.4 - x * 6.0
		sh.quad(f0 - Vector3(0, 0.6, 0), f0 + x * 4.6 - Vector3(0, 0.6, 0), f0 + x * 4.6 + Vector3(0, 1.9, 0), f0 + Vector3(0, 2.3, 0))
	at.get_or_add(id, []).append(Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), Vector3(w.x, y, w.y)))


func _low(s: float, c: float, r: float) -> float:
	var y := INF
	for k in 4:
		var w: Vector2 = h._xz(s + (r if k < 2 else -r), c + (r if k % 2 == 0 else -r))
		y = minf(y, h.height(w.x, w.y))
	return y


func _streets() -> void:
	for k in STREETS.size():
		for side in [-1.0, 1.0]:
			var s: float = STREETS[k] + side * 15.0
			var row := k * 2 + (1 if side > 0 else 0)
			var c := -END_C + 16.0
			var n := 0
			while c < END_C - 14.0:
				n += 1
				var u: float = h._r(row, n, "lot")
				var near := absf(c)
				var kind := "poor"
				if near < 130.0 and u < 0.42:
					kind = "middle"
				if near < 80.0 and u < 0.10:
					kind = "rich"
				var w: float = {"poor": 14.4, "middle": 16.8, "rich": 20.4}[kind]
				var mid := c + w * 0.5
				c += w + 0.6 + 2.0 * h._r(row, n, "gap")
				if absf(mid) < w * 0.5 + 6.0:
					continue                                                    # Gate Street, 12 m
				if k == 1 and side > 0 and absf(mid) < 62.0:
					continue                                                    # Scrap Market, between the second and third streets
				if k == 2 and side < 0 and absf(mid) < 62.0:
					continue
				if h._r(row, n, "empty") < 0.10:
					_heap(s, mid, 5.0 + 4.0 * h._r(row, n, "heap"), n)
					continue
				_lot(kind, s, mid, _low(s, mid, w * 0.4), -side, row, n)
	_lot("civic", -262.0, -47.0, _low(-262.0, -47.0, 9.0), -1.0, 90, 0)          # the waypost on the market
	_lot("civic", -262.0, 47.0, _low(-262.0, 47.0, 9.0), -1.0, 91, 1)            # the granary across from it
	for i in 26:                                                                # stalls under sheets of hull
		var s : float = -291.0 + 9.0 * (i % 4) + 3.0 * h._r(i, 1, "st")
		var c : float = -30.0 + 9.5 * (i / 4) + 3.0 * h._r(i, 2, "st")
		if absf(c) > 4.5:
			_stall(s, c, _low(s, c, 1.0), i)


func _stall(s: float, c: float, y: float, i: int) -> void:
	var w: float = 2.0 + h._r(i, 3, "st")
	for k in 4:
		var p: Vector2 = h._xz(s + (w if k < 2 else -w), c + (w if k % 2 == 0 else -w))
		sh.beam(Vector3(p.x, y - 0.4, p.y), Vector3(p.x, y + (2.9 if k < 2 else 2.3), p.y), 0.14)
	var q: Array[Vector3] = []
	for k in [0, 1, 3, 2]:
		var p: Vector2 = h._xz(s + (w + 0.4 if k < 2 else -w - 0.4), c + (w + 0.4 if k % 2 == 0 else -w - 0.4))
		q.append(Vector3(p.x, y + (2.95 if k < 2 else 2.3), p.y))
	sh.quad(q[0], q[1], q[2], q[3], Color(0, 0.3 * h._r(i, 4, "st"), 0))


## the end cap's steps: houses on the lowest, fields above, the great stair up the middle, a cistern at the foot of each riser
func _steps(pos: Callable, g: Dictionary) -> void:
	var whole := func(k: int, j: int) -> bool:
		for d in range(-1, 2):
			if not (g.up.has((k * 4) * g.w + j + d) and g.up.has((k * 4 + 2) * g.w + j + d)):
				return false
		return true
	var green := []
	for k in 13:
		for j in range(3, 68):
			if not whole.call(k, j) or absi(j - 35) < 2:
				continue
			var a: Vector3 = pos.call(k * 4, j)
			var b: Vector3 = pos.call(k * 4 + 3, j)
			if k >= 1 and k <= STEP_ROWS:
				if j % 2 == 0 and h._r(k, j, "step") < 0.45:
					var m := a.lerp(b, 0.52)
					var p := Vector2(m.x, m.z)
					_lot("middle" if h._r(k, j, "rank") < 0.2 else "poor", p.dot(h._ax), p.dot(h._side), m.y - 0.1, -1.0, 100 + k, j)
			elif k > STEP_ROWS and h._r(k, j / 4, "fallow") < 0.8:
				green.append([a, b, pos.call(k * 4, j + 1), pos.call(k * 4 + 3, j + 1), h._r(k, j / 4, "crop")])
			if k > 0 and k < 9 and j % 13 == 6:                                 # a tank of old hull on the tread, under the riser that fills it
				var o := a.lerp(b, 0.90)
				sh.beam(o - Vector3(0, 0.3, 0), o + Vector3(0, 3.4, 0), 3.6)
	_fields(green)
	for k in range(0, 9):                                                       # the great stair: 24 treads a riser, cut into the step below
		if not g.up.has(k * 4 * g.w + 35):
			break
		for t in 24:
			var top := (k + 1) * RISE * 1.0
			var y := k * RISE + 1.5 + RISE * (t + 1) / 24.0 if k + 1 < 13 else top
			var s := FOOT_S + (k + 1) * TREAD - 13.0 + 0.54 * t
			var p: Vector3 = h._p(s, 0.0, y - 0.2)
			var q: Vector3 = h._p(s + 0.6, 0.0, y - 0.2)
			sh.beam(p, q, 6.0, Color(0, 0.2, 0), 0.4)
	for t in 8:                                                                 # and up onto the first step from the foot street
		var s := FOOT_S - 5.0 + 0.6 * t
		sh.beam(h._p(s, 0.0, 1.5 * (t + 1) / 8.0 - 0.6), h._p(s + 0.7, 0.0, 1.5 * (t + 1) / 8.0 - 0.6), 6.0, Color(0, 0.2, 0), 1.2)


func _fields(rows: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rows:
		for t in 11:                                                            # crop rows 1 m wide along the step
			var a: Vector3 = r[0].lerp(r[1], 0.08 + 0.076 * t)
			var b: Vector3 = r[2].lerp(r[3], 0.08 + 0.076 * t)
			var f: Vector3 = (r[1] - r[0]).normalized() * 0.75
			var up := Vector3(0, 0.35 + 0.5 * r[4], 0)
			st.set_color(Color(0.045, 0.075, 0.022).lerp(Color(0.17, 0.14, 0.045), r[4]))
			for q in [[a - f, a + up, b + up, b - f], [a + up, a + f, b + f, b + up]]:
				st.set_normal((Vector3.UP + (q[0] - q[1]).normalized() * 0.4).normalized())
				for k in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(q[k])
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	m.material_override = mat
	h._piece.add_child(m)


## hull plate on posts, tube to terrace, a gate in the south one for the breakers' yard
func _walls() -> void:
	for side in [-1.0, 1.0]:
		var n := 38
		for i in n:
			var s0 := lerpf(TUBE_S + 20.0, FOOT_S + 45.0, float(i) / n)
			var s1 := lerpf(TUBE_S + 20.0, FOOT_S + 45.0, float(i + 1) / n)
			if side > 0 and i in [18, 19]:
				continue
			var a: Vector2 = h._xz(s0, side * END_C)
			var b: Vector2 = h._xz(s1, side * END_C)
			var ya: float = h.height(a.x, a.y)
			var yb: float = h.height(b.x, b.y)
			var t: float = 6.0 + 3.2 * h._r(i, int(side), "plate")
			sh.quad(Vector3(a.x, ya - 1.0, a.y), Vector3(b.x, yb - 1.0, b.y), Vector3(b.x, ya + t, b.y), Vector3(a.x, ya + t, a.y), Color(0, 0, 0))
			sh.beam(Vector3(a.x, ya - 1.0, a.y), Vector3(a.x, ya + 9.4, a.y), 0.6)


## the market hall inside the tube: two lines of stalls and huts down a street, either side of the gate
func _hall() -> void:
	var fr := Basis(h._p(1, 0, 0) - h._p(0, 0, 0), Vector3.UP, h._p(0, 1, 0) - h._p(0, 0, 0))
	for i in 44:
		var c : float = -400.0 + 24.0 * (i / 2) + 6.0 * h._r(i, 7, "hall")
		if absf(c) < 45.0 or c > 330.0:
			continue
		var s: float = TUBE_S + h.tube_kink(c) + (14.0 if i % 2 == 0 else -14.0)
		var w: Vector2 = h._xz(s, c)
		if h._r(i, 8, "hall") < 0.6:
			_stall(s, c, h.height(w.x, w.y), 200 + i)
		else:
			h._hut(sh, Vector3(w.x, h.height(w.x, w.y), w.y), fr, 300 + i, 1)


## the breakers' yard outside the south wall, under the tube's far length: heaps by kind, two shear-leg cranes, a chunk half cut up
func _yard() -> void:
	for i in 34:
		var s : float = -375.0 + 38.0 * (i % 6) + 14.0 * h._r(i, 1, "y")
		var c : float = 372.0 + 44.0 * (i / 6) + 16.0 * h._r(i, 2, "y")
		_heap(s, c, 7.0 + 10.0 * h._r(i, 3, "y"), i)
	for k in 2:
		var s := -330.0 + 110.0 * k
		var c := 430.0 + 90.0 * k
		var top: Vector3 = h._p(s, c, 34.0)
		for q in [Vector2(-9, -8), Vector2(9, -8), Vector2(0, 15)]:
			var f: Vector2 = h._xz(s + q.x, c + q.y)
			sh.beam(Vector3(f.x, h.height(f.x, f.y) - 0.5, f.y), top, 0.9)
		sh.beam(top, top - Vector3(0, 17.0, 0), 0.15)
		sh.beam(top - Vector3(3.0, 18.0, 0), top - Vector3(-3.0, 17.0, 0), 2.6)


var heaps := []


func _heap(s: float, c: float, d: float, i: int) -> void:
	var w: Vector2 = h._xz(s, c)
	for k in 7:                                                                 # a heap is seven sheets and frames thrown on one another
		var o := w + Vector2.from_angle(TAU * k / 6.0) * d * (0.0 if k == 6 else 0.36)
		var b := Basis.from_euler(Vector3(0.5 * (h._r(i, k, "hx") - 0.5), TAU * h._r(i, k, "hy"), 0.5 * (h._r(i, k, "hz") - 0.5))).scaled(Vector3.ONE * d / 100.0)
		heaps.append([[13, 8, 13, 12, 7, 13, 12][(i + k) % 7], Transform3D(b, Vector3(o.x, h.height(o.x, o.y), o.y))])


func _houses() -> void:
	var packs := KModDraw.load_kit("yuni-frontier")
	for id in at:
		var tmp := Node3D.new()
		KModDraw.new().draw(tmp, KModDraw.house(packs, id), [], {"interior": false, "lights": false})
		_instance(tmp, Transform3D.IDENTITY, at[id])
		tmp.free()
	for k in range(7, 14):
		h._many(h._shapes[k], heaps.filter(func(q: Array) -> bool: return q[0] == k).map(func(q: Array) -> Transform3D: return q[1]), h._piece)


func _instance(n: Node, t: Transform3D, places: Array) -> void:
	if n is Node3D:
		t = t * (n as Node3D).transform
	if n is MeshInstance3D:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = n.mesh
		mm.instance_count = places.size()
		for i in places.size():
			mm.set_instance_transform(i, places[i] * t)
		var o := MultiMeshInstance3D.new()
		o.multimesh = mm
		o.material_override = n.material_override
		h._piece.add_child(o)
	for q in n.get_children():
		_instance(q, t, places)
