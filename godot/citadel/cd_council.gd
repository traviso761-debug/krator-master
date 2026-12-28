extends RefCounted
## THE COUNCIL'S FURNITURE (2026-12-28), for cd_z_divan.gd: eight chairs, each with the back its officer asked for, sawn open, so that whoever stands behind sees the country too; and over the
## country the giant, a ball of blue agate in a ring of silver, where it belongs, in the north-east: at night it is what the realm has for light, there as here.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const WOOD := "wal.p"
const LINE := "ivo.t"
const HIGH := 1.04              # how high a back stands over the seat
const WIDE := 1.12
const BALL := 0.42
## where the giant hangs from the realm's middle (north is -z): 43 degrees round to the east, as in the sky, and higher than in the sky
const HANGS := Vector3(1.60, 3.20, -1.72)
const POLE := Vector3(0.0, 0.8614, 0.5080)      # what it turns about: the pole of this latitude, and so its ring is seen edge on from the realm's lake


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## one bar of the fretwork, from a to b in the back's own plane, w wide, its faces at z0 and z1
static func _bar(p: Cd, key: String, a: Vector2, b: Vector2, w: float, z0: float, z1: float) -> void:
	var d := b - a
	if d.length() < 0.004:
		return
	d = d.normalized()
	var n := v2(-d.y, d.x) * w * 0.5
	var q := [a + n, a - n, b - n, b + n]
	var up := func(j: int, z: float) -> Vector3: return Vector3((q[j] as Vector2).x, (q[j] as Vector2).y, z)
	p.quad(key, up.call(0, z1), up.call(1, z1), up.call(2, z1), up.call(3, z1), Vector3.BACK)
	p.quad(key, up.call(0, z0), up.call(1, z0), up.call(2, z0), up.call(3, z0), Vector3.FORWARD)
	p.quad(key, up.call(0, z0), up.call(0, z1), up.call(3, z1), up.call(3, z0), Vector3(n.x, n.y, 0).normalized())
	p.quad(key, up.call(1, z0), up.call(1, z1), up.call(2, z1), up.call(2, z0), -Vector3(n.x, n.y, 0).normalized())


## the lines of a pattern over a board 1.2 wide and 1.2 high whose foot's middle is 0: [[points], which layer it lies in]
static func _fret(kind: int) -> Array:
	var out: Array = []
	var fam := func(a: float, gap: float, off: float, layer: int) -> void:      # a family of parallels
		var d := Vector2.from_angle(a)
		var n := v2(-d.y, d.x)
		for i in range(-14, 15):
			var c := v2(0.0, 0.5) + n * (gap * i + off)
			out.append([PackedVector2Array([c - d * 1.2, c + d * 1.2]), layer])
	match kind:
		0:      # hexagons with a star at each corner
			for j in 3:
				fam.call(PI * j / 3.0, 0.156, 0.078, j)
		1:      # steps, up and down again, row over row
			for r in range(-2, 9):
				var l := PackedVector2Array()
				var y := 0.135 * r
				for i in range(-7, 8):
					var x := 0.086 * i
					var hi := 0.045 * absf(fposmod(i + 3.0, 6.0) - 3.0)
					l.append(v2(x - 0.043, y + hi))
					l.append(v2(x + 0.043, y + hi))
				out.append([l, 0])
			for i in range(-2, 3):
				out.append([PackedVector2Array([v2(0.258 * i, -0.1), v2(0.258 * i, 1.2)]), 1])
		2:      # rays from the foot, and two arcs across them
			for i in 19:
				var a := lerpf(0.06, PI - 0.06, i / 18.0)
				out.append([PackedVector2Array([v2(0, 0.02) + Vector2.from_angle(a) * 0.20, v2(0, 0.02) + Vector2.from_angle(a) * 1.4]), 0])
			for r: float in [0.20, 0.44, 0.70, 0.94]:
				var l := PackedVector2Array()
				for i in 33:
					l.append(v2(0, 0.02) + Vector2.from_angle(PI * i / 32.0) * r)
				out.append([l, 1])
		3:      # the scales of a fish, or waves: the Keeper of the Waters did not say
			var R := 0.118
			for r in range(-1, 12):
				for i in range(-6, 7):
					var c := v2((i + 0.5 * absi(r % 2)) * R * 2.0, 0.096 * r)
					for e: float in [1.0, 0.56]:
						var l := PackedVector2Array()
						for q in 13:
							l.append(c + Vector2.from_angle(PI * q / 12.0) * R * e)
						out.append([l, absi(r) % 2])
		4:      # one door inside another
			for q: float in [0.80, 0.60, 0.40, 0.20]:
				var l := Cd.outline("cusp", WIDE * q, HIGH * lerpf(1.0, q, 0.86), 7)
				l.append(l[0])
				out.append([l, 0])
			for i in range(-3, 4):
				if i != 0:
					out.append([PackedVector2Array([v2(0.0, 0.40), v2(0.0, 0.40) + Vector2.from_angle(PI * 0.5 - i * 0.62) * 1.2]), 1])
		5:      # eight-sided fields, and a square between any four
			var s := 0.235
			var c := s * 0.2929
			for r in range(-1, 6):
				for i in range(-4, 5):
					var o := v2(i * s, r * s + 0.05)
					var l := PackedVector2Array()
					for q: Vector2 in [v2(c, 0), v2(s - c, 0), v2(s, c), v2(s, s - c)]:
						l.append(o + q)
					out.append([l, 0])
					out.append([PackedVector2Array([o + v2(c, 0), o + v2(0, c)]), 0])
					out.append([PackedVector2Array([o + v2(s - c, s), o + v2(s, s - c)]), 0])
					out.append([PackedVector2Array([o + v2(0, s - c), o + v2(c, s)]), 0])
		6:      # ice as it breaks
			var rng := RandomNumberGenerator.new()
			rng.seed = 77
			var todo: Array = [PackedVector2Array([v2(-0.6, -0.1), v2(0.6, -0.1), v2(0.6, 1.2), v2(-0.6, 1.2)])]
			while not todo.is_empty():
				var f: PackedVector2Array = todo.pop_back()
				if Cd.area2(f) < 0.030:
					continue
				var best := 0
				for j in f.size():
					if f[j].distance_to(f[(j + 1) % f.size()]) > f[best].distance_to(f[(best + 1) % f.size()]):
						best = j
				var a := f[best].lerp(f[(best + 1) % f.size()], rng.randf_range(0.36, 0.64))
				var n := v2(-(f[(best + 1) % f.size()] - f[best]).normalized().y, (f[(best + 1) % f.size()] - f[best]).normalized().x).rotated(rng.randf_range(-0.42, 0.42))
				var half := [PackedVector2Array(), PackedVector2Array()]
				var cut := PackedVector2Array()
				for j in f.size():
					var u := f[j]
					var w := f[(j + 1) % f.size()]
					var su := n.cross(u - a)
					var sw := n.cross(w - a)
					var e := 0 if su >= 0.0 else 1
					half[e] = _with(half[e], u)
					if su * sw < 0.0:
						var x := u.lerp(w, su / (su - sw))
						cut.append(x)
						half[0] = _with(half[0], x)
						half[1] = _with(half[1], x)
				if cut.size() == 2:
					out.append([cut, 0])
					todo.append(half[0])
					todo.append(half[1])
		_:      # two lines and two lines, crossing
			for a: float in [PI * 0.30, PI * 0.70]:
				for off: float in [-0.026, 0.026]:
					fam.call(a, 0.190, off, 0 if a < 1.5 else 1)
	return out


static func _with(a: PackedVector2Array, p: Vector2) -> PackedVector2Array:
	var b := PackedVector2Array(a)
	b.append(p)
	return b


## an officer's chair: he sits with his legs under him, 1.24 by .94, and looks to +z
static func chair(k: Cd, j: int, hue: String, head: String) -> String:
	var nm := "council_chair_%d" % j
	if k.has_part(nm):
		return nm
	var bed := Parts.cushion(k, "vt." + hue, 1.04, 0.80, 0.16, "gilt.2")
	var pillow := Parts.bolster(k, "vt." + hue, 0.085, 0.62, "gilt.2")
	var p := k.piece(nm, 60.0)
	# the seat: four feet, a frame, and between the feet a rail that is cut away in an arch
	for q: Array in [[-0.55, -0.42], [0.55, -0.42], [-0.55, 0.37], [0.55, 0.37]]:
		p.bx(WOOD, q[0] - 0.045, 0.0, q[1] - 0.045, q[0] + 0.045, 0.26, q[1] + 0.045, 0.006, "tb")
	p.sb(WOOD, -0.62, 0.26, -0.49, 0.62, 0.33, 0.44, 0.010)
	for q: Array in [[-0.505, 0.505, 0.396, 1.0], [-0.505, 0.505, -0.446, -1.0]]:
		var l := PackedVector2Array([v2(q[0], 0.26), v2(q[0], 0.10)])
		for i in 13:
			var t := i / 12.0
			l.append(v2(lerpf(float(q[0]) + 0.05, float(q[1]) - 0.05, t), 0.10 + 0.105 * pow(sin(PI * t), 0.45)))
		l.append(v2(q[1], 0.10))
		l.append(v2(q[1], 0.26))
		p.plate(WOOD, l, float(q[2]) + 0.008, {"back": false})
		p.plate(WOOD, l, float(q[2]) - 0.008, {"back": true})
	p.bx(LINE, -0.622, 0.285, 0.4405, 0.622, 0.292, 0.4415, 0.0, "nb")
	p.bx(LINE, -0.622, 0.303, 0.4405, 0.622, 0.306, 0.4415, 0.0, "nb")
	# the back: a frame a hand wide, a line of bone let into both its faces, and the fretwork in it
	var out := Cd.outline(head, WIDE, HIGH, 10)
	var inn := Cd.moved(Cd.outline(head, WIDE - 0.17, HIGH - 0.15, 10), v2(0.0, 0.075))
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.11), Vector3(0, 0.325, -0.455)))
	for q: Array in [[out, true], [inn, false]]:
		var l: PackedVector2Array = q[0]
		var c := PackedVector2Array([v2(0.0, 0.022), v2(0.004, 0.018), v2(0.004, -0.018), v2(0.0, -0.022)])
		if not q[1]:
			for i in c.size():
				c[i] = v2(-c[i].x, -c[i].y)
		p.mould(WOOD, l, c, true)
	_ring(p, WOOD, out, inn, 0.022)
	for s: float in [1.0, -1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
		for q: float in [-0.022, -0.030, -0.070]:
			p.mould(LINE, Cd.grow(out, q, true), PackedVector2Array([v2(-0.0024, 0.0225), v2(0.0024 if q != -0.022 else 0.0010, 0.0225)]), true)
		p.pop()
	for q: Array in _fret(j):
		var l: PackedVector2Array = q[0]
		var z := 0.011 - 0.0016 * int(q[1])
		for piece: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(l, Cd.grow(inn, 0.010, true)):
			for i in piece.size() - 1:
				_bar(p, WOOD, piece[i], piece[i + 1], 0.0135, -z, z)
	p.pop()
	for s: float in [-1.0, 1.0]:      # what holds it: two irons, let into the frame
		p.bx("bron", s * 0.40 - 0.014, 0.22, -0.505, s * 0.40 + 0.014, 0.50, -0.488, 0.003)
	p.put_flat(bed, Transform3D(Basis.IDENTITY, Vector3(0, 0.33, 0.0)), k)
	p.put_flat(pillow, Transform3D(Basis.IDENTITY, Vector3(0, 0.49, -0.27)), k)
	return nm


## the two faces of a frame between two lines of the same number of points
static func _ring(p: Cd, key: String, out: PackedVector2Array, inn: PackedVector2Array, z: float) -> void:
	for s: float in [1.0, -1.0]:
		for j in out.size():
			var i := (j + 1) % out.size()
			p.quad(key, Vector3(out[j].x, out[j].y, s * z), Vector3(out[i].x, out[i].y, s * z), Vector3(inn[i].x, inn[i].y, s * z), Vector3(inn[j].x, inn[j].y, s * z), Vector3(0, 0, s))


## the giant: its middle at 0, its belts and its ring about POLE; what it hangs by goes up from it by `drop`
static func giant(k: Cd, drop: float) -> String:
	var nm := "council_giant"
	if k.has_part(nm):
		return nm
	k.shadeless(nm)
	var p := k.piece(nm, 80.0)
	var x := Vector3.RIGHT
	var tilt := Transform3D(Basis(x, POLE, x.cross(POLE)), Vector3.ZERO)
	p.push(tilt)
	var prof := PackedVector2Array()
	for i in 41:
		var a := PI * i / 40.0
		prof.append(v2(sin(a) * BALL, -cos(a) * BALL))
	p.lathe("agate", prof, 64)
	# its ring: hoops of beaten silver, as many as one counts with a glass, and gaps between them; a dozen thin ribs hold them
	for q: Array in [[0.560, 0.640], [0.652, 0.742], [0.750, 0.770], [0.800, 0.884], [0.890, 0.930], [0.962, 0.972]]:
		var l := PackedVector2Array([v2(q[0], -0.0015), v2(q[1], -0.0015), v2(q[1], 0.0015), v2(q[0], 0.0015)])
		for i in 4:
			var a := l[i]
			var b := l[(i + 1) % 4]
			p.lathe("silv", PackedVector2Array([a, b]), 96, 0.0, TAU)
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var d := Vector3(cos(a), 0, sin(a))
		p.tube("silv", PackedVector3Array([d * (0.418 if i % 3 == 0 else 0.558), d * 0.974]), 0.0042, 5, true)
	p.pop()
	# three wires from the ring's edge to a hook, and a cord
	var hub := Vector3(0, 1.10, 0)
	for i in 3:
		var a := TAU * (i * 4 + 1.5) / 12.0
		var at := tilt * (Vector3(cos(a), 0, sin(a)) * 0.968)
		p.tube("silv", PackedVector3Array([at, hub]), 0.0022, 4)
		p.ball("silv", at, 0.011, 8)
	p.lathe("silv", PackedVector2Array([v2(0.0, 1.07), v2(0.018, 1.08), v2(0.022, 1.10), v2(0.012, 1.13), v2(0.0, 1.15)]), 12)
	p.tube("sk.#20303a", PackedVector3Array([Vector3(0, 1.14, 0), Vector3(0, drop, 0)]), 0.006, 6)
	return nm
