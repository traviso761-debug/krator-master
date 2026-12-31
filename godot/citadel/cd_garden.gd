extends RefCounted
## WHAT GARDENS ARE MADE OF (2026-12-24): channels with raised kerbs, walks, walls to see flowers against, tunnels of blossom, flowers laid along a line as
## a painter lays colour, censers in the boughs, sunlight through leaves, a rainbow where there is spray, a floor to walk on. All in the zone's own axes.
const Cd := preload("res://citadel/cd_kit.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const WARM := Color(1.0, 0.78, 0.50)
const COOL := Color(0.78, 0.88, 1.0)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a line that bends through all the points, a corner every `step` metres
static func snake(pts: Array, step := 0.4, closed := false) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := pts.size()
	for i in n if closed else n - 1:
		var b: Vector2 = pts[i]
		var c: Vector2 = pts[(i + 1) % n]
		var a: Vector2 = pts[(i + n - 1) % n] if closed or i > 0 else b * 2.0 - c
		var d: Vector2 = pts[(i + 2) % n] if closed or i < n - 2 else c * 2.0 - b
		var m := maxi(1, ceili(b.distance_to(c) / step))
		for j in m:
			var t := float(j) / m
			out.append(0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	if not closed:
		out.append(pts[n - 1])
	return out


static func long(line: PackedVector2Array) -> float:
	var L := 0.0
	for j in line.size() - 1:
		L += line[j].distance_to(line[j + 1])
	return L


## the place and the way `s` metres along a line -> [Vector2, Vector2]
static func along(line: PackedVector2Array, s: float) -> Array:
	for j in line.size() - 1:
		var d := line[j].distance_to(line[j + 1])
		if s <= d or j == line.size() - 2:
			return [line[j].lerp(line[j + 1], clampf(s / maxf(d, 1e-5), 0.0, 1.0)), (line[j + 1] - line[j]).normalized()]
		s -= d
	return [line[0], Vector2.RIGHT]


## HOW FAR each place in a rectangle lies from the lines told to it (metres; 99 beyond their reach), and which of them is the nearest
class Near:
	var r: Rect2
	var cell := 0.2
	var nx := 0
	var nz := 0
	var d := PackedFloat32Array()
	var who := PackedInt32Array()

	func _init(r_: Rect2, cell_ := 0.2) -> void:
		r = r_
		cell = cell_
		nx = ceili(r.size.x / cell) + 1
		nz = ceili(r.size.y / cell) + 1
		d.resize(nx * nz)
		d.fill(99.0)
		who.resize(nx * nz)
		who.fill(-1)

	## square: measured as a mason does it, along the axes (for lines that go along them)
	func add(line: PackedVector2Array, reach: float, id := 0, square := false) -> void:
		for j in line.size() - 1:
			var a := line[j] - r.position
			var e := line[j + 1] - line[j]
			var ee := maxf(e.length_squared(), 1e-9)
			var i0 := maxi(0, int((minf(a.x, a.x + e.x) - reach) / cell))
			var i1 := mini(nx - 1, int((maxf(a.x, a.x + e.x) + reach) / cell) + 1)
			var k0 := maxi(0, int((minf(a.y, a.y + e.y) - reach) / cell))
			var k1 := mini(nz - 1, int((maxf(a.y, a.y + e.y) + reach) / cell) + 1)
			for k in range(k0, k1 + 1):
				for i in range(i0, i1 + 1):
					var p := Vector2(i * cell, k * cell) - a
					var q := p - e * clampf(p.dot(e) / ee, 0.0, 1.0)
					var l := maxf(absf(q.x), absf(q.y)) if square else q.length()
					if l < reach and l < d[k * nx + i]:
						d[k * nx + i] = l
						who[k * nx + i] = id

	func at(x: float, z: float) -> float:
		var u := clampf((x - r.position.x) / cell, 0.0, nx - 1.001)
		var v := clampf((z - r.position.y) / cell, 0.0, nz - 1.001)
		var i := int(u)
		var k := int(v)
		return lerpf(lerpf(d[k * nx + i], d[k * nx + i + 1], u - i), lerpf(d[(k + 1) * nx + i], d[(k + 1) * nx + i + 1], u - i), v - k)

	func which(x: float, z: float) -> int:
		return who[clampi(roundi((z - r.position.y) / cell), 0, nz - 1) * nx + clampi(roundi((x - r.position.x) / cell), 0, nx - 1)]


# ------------------------------------------------------------------ water in stone
## a channel along a line: its kerbs' heads at y, w wide between them. o: kb (a kerb's width), h (how far its outside goes down), deep, water (how far under the
## kerb), key (the kerbs), lining, run (the water's stuff, "" for none), closed
static func channel(k: Cd, line: PackedVector2Array, w: float, y: float, o := {}) -> void:
	var a := w * 0.5 + float(o.get("kb", 0.15))
	var b := w * 0.5
	var h: float = o.get("h", 0.30)
	var d: float = o.get("deep", 0.20)
	var c: bool = o.get("closed", false)
	var kerb: String = o.get("key", "cal")
	var ln: String = o.get("lining", "tl.tq")
	k.sweep(kerb, line, PackedVector2Array([v2(a, -h), v2(a, -0.02), v2(a - 0.02, 0.0), v2(b, 0.0)]), y, {"closed": c})
	k.sweep(kerb, line, PackedVector2Array([v2(-b, 0.0), v2(-a + 0.02, 0.0), v2(-a, -0.02), v2(-a, -h)]), y, {"closed": c})
	k.sweep(ln, line, PackedVector2Array([v2(b, 0.0), v2(b, -d), v2(-b, -d), v2(-b, 0.0)]), y, {"closed": c})
	if str(o.get("run", "wa.rill")) != "":
		Flow.ribbon(k, o.get("run", "wa.rill"), line, w, y - float(o.get("water", 0.07)), {"closed": c, "from": o.get("from", 0.0)})


## a walk along a line: w wide at y, a border on either hand (o.edge: its stuff, o.eb: how wide)
static func walk(k: Cd, line: PackedVector2Array, w: float, y: float, key: String, o := {}) -> void:
	Flow.ribbon(k, key, line, w, y, {"closed": o.get("closed", false)})
	if o.has("edge"):
		var b := w * 0.5
		var a := b + float(o.get("eb", 0.22))
		for q: Array in [[v2(a, -0.10), v2(a, 0.02), v2(b, 0.02), v2(b, -0.01)], [v2(-b, -0.01), v2(-b, 0.02), v2(-a, 0.02), v2(-a, -0.10)]]:
			k.sweep(o["edge"], line, PackedVector2Array(q), y, {"closed": o.get("closed", false)})


## the ground one walks on, over a rectangle: f(x, z) -> its height (under -90: none there). Round a hole it is laid in several maps: a map with holes in it (NAN) makes
## the engine warn at every step anybody takes, and one whose holes are pits has cliffs a hundred metres deep through whatever lies under the garden
static func floor_(z: Node3D, x0: float, z0: float, x1: float, z1: float, cell: float, f: Callable, nm := "Garden") -> void:
	var nx := roundi((x1 - x0) / cell) + 1
	var nz := roundi((z1 - z0) / cell) + 1
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		for i in nx:
			h[j * nx + i] = float(f.call(x0 + i * cell, z0 + j * cell))
	var w := nx - 1
	var free := PackedByteArray()
	free.resize(w * (nz - 1))
	for j in nz - 1:
		for i in w:
			var q := j * nx + i
			free[j * w + i] = 1 if h[q] > -90.0 and h[q + 1] > -90.0 and h[q + nx] > -90.0 and h[q + nx + 1] > -90.0 else 0
	var body := StaticBody3D.new()
	body.name = nm + "Body"
	z.add_child(body)
	for j in nz - 1:
		var i := 0
		while i < w:
			if free[j * w + i] == 0:
				i += 1
				continue
			var e := i
			while e < w and free[j * w + e] == 1:
				e += 1
			var b := j
			var whole := true
			while whole and b < nz - 1:
				for q in range(i, e):
					if free[b * w + q] == 0:
						whole = false
						break
				if whole:
					for q in range(i, e):
						free[b * w + q] = 0
					b += 1
			var part := PackedFloat32Array()
			for y in range(j, b + 1):
				for q in range(i, e + 1):
					part.append(h[y * nx + q] / cell)
			var sh := HeightMapShape3D.new()
			sh.map_width = e - i + 1
			sh.map_depth = b - j + 1
			sh.map_data = part
			var cs := CollisionShape3D.new()
			cs.name = nm
			cs.shape = sh
			cs.scale = Vector3.ONE * cell
			cs.position = Vector3(x0 + (i + e) * 0.5 * cell, 0, z0 + (j + b) * 0.5 * cell)
			body.add_child(cs)
			i = e


# ------------------------------------------------------------------ what grows as it is told
## a plant every `gap` metres over a rectangle, whichever f(x, z) says ("" none; a key; or [key, size]); y: a number or a Callable(x, z)
static func field(z: Node3D, r: Rect2, gap: float, f: Callable, y: Variant = 0.0, size := 1.0) -> int:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var cnt := 0
	for j in ceili(r.size.y / gap):
		for i in ceili(r.size.x / gap):
			var x := r.position.x + (i + 0.5 + (0.5 if j % 2 == 1 else 0.0) + rng.randf_range(-0.34, 0.34)) * gap
			var w := r.position.y + (j + 0.5 + rng.randf_range(-0.34, 0.34)) * gap
			var q: Variant = f.call(x, w)
			var key: String = q if q is String else str(q[0])
			if key == "":
				continue
			g.put(key, Vector3(x, float((y as Callable).call(x, w)) if y is Callable else float(y), w), INF, size * (1.0 if q is String else float(q[1])))
			cnt += 1
	return cnt


## a tunnel of blossom along a line: hoops w wide and h high of iron, rods between them, leaves over it, and what flowers hanging within. hues: keys of what
## hangs, from one end to the other, each running into the next. o: gap, key, green, over (what flowers on its back), dens, per (how many hang a metre)
static func tunnel(z: Node3D, line: PackedVector2Array, y: float, w: float, h: float, hues: Array, o := {}) -> void:
	var k: Cd = z.k
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	var L := long(line)
	var arch := Cd.outline(str(o.get("head", "round")), w, h, 10)
	var gap: float = o.get("gap", 2.2)
	var n := maxi(1, roundi(L / gap))
	var iron: String = o.get("key", "bron")
	var nm := "hoop_%d_%d_%s" % [int(w * 100), int(h * 100), str(o.get("head", "round"))]
	if not k.has_part(nm):
		var p := k.piece(nm)
		for zz: float in [-0.16, 0.16]:
			var pts := PackedVector3Array()
			for q in arch:
				pts.append(Vector3(q.x, q.y, zz))
			p.tube(iron, pts, 0.028, 6)
		for q in arch.size():
			if q % 2 == 1:
				p.tube(iron, PackedVector3Array([Vector3(arch[q].x, arch[q].y, -0.16), Vector3(arch[q].x, arch[q].y, 0.16)]), 0.016, 5)
		for s: float in [-1.0, 1.0]:
			p.bx("cu.cm", s * w * 0.5 - 0.16, 0.0, -0.26, s * w * 0.5 + 0.16, 0.34, 0.26, 0.02, "b")
			p.sol_box(s * w * 0.5 - 0.12, 0.0, -0.22, s * w * 0.5 + 0.12, 2.2, 0.22)
	var fr := func(s: float) -> Transform3D:
		var q := along(line, s)
		var d: Vector2 = q[1]
		return Transform3D(Basis(Vector3(-d.y, 0, d.x), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3((q[0] as Vector2).x, y, (q[0] as Vector2).y))
	for j in n + 1:
		k.put(nm, fr.call(L * j / n))
	for q: int in [2, arch.size() / 3, arch.size() / 2, arch.size() * 2 / 3, arch.size() - 3]:      # rods the whole way
		var pts := PackedVector3Array()
		for j in n + 1:
			pts.append((fr.call(L * j / n) as Transform3D) * Vector3(arch[q].x, arch[q].y, 0))
		k.tube(iron, pts, 0.016, 5)
	# round the arch: how far each corner is along it
	var run := PackedFloat32Array([0.0])
	for j in arch.size() - 1:
		run.append(run[j] + arch[j].distance_to(arch[j + 1]))
	var R := run[run.size() - 1]
	var hit := func(t: float) -> Array:
		for j in arch.size() - 1:
			if t <= run[j + 1]:
				var e := (arch[j + 1] - arch[j]).normalized()
				var p := arch[j].lerp(arch[j + 1], (t - run[j]) / maxf(1e-4, run[j + 1] - run[j]))
				var nn := v2(-e.y, e.x)
				return [p, nn if nn.dot(p - v2(0, h * 0.4)) > 0.0 else -nn]
		return [arch[0], Vector2.LEFT]
	var green: String = o.get("green", "sprig")
	var over: Array = o.get("over", [])
	for j in int(L * R * float(o.get("dens", 26.0))):
		var s := rng.randf() * L
		var t := rng.randf() * R
		var q: Array = hit.call(t)
		var p: Vector2 = q[0]
		if p.y < h * 0.5 and rng.randf() > 0.18 + p.y / h:      # (thin toward the foot)
			continue
		var f: Transform3D = fr.call(s)
		var nn := (Vector3((q[1] as Vector2).x, (q[1] as Vector2).y, rng.randf_range(-0.4, 0.4))).normalized()
		var x := nn.cross(Vector3.BACK).normalized()
		var bs := Basis(x, nn, x.cross(nn)) * Basis(Vector3.UP, rng.randf() * TAU)
		var key: String = green
		if not over.is_empty() and rng.randf() < 0.45:
			key = _hue(over, s / L, rng)
		if not g.at.has(key):
			g.at[key] = []
		(g.at[key] as Array).append(f * Transform3D(bs.scaled(Vector3.ONE * rng.randf_range(0.9, 1.4)), Vector3(p.x, p.y, 0) + nn * rng.randf_range(0.0, 0.14)))
	for j in int(L * float(o.get("per", 34.0))):
		var s := rng.randf() * L
		var t := R * (0.5 + 0.31 * rng.randf_range(-1.0, 1.0))
		var q: Array = hit.call(t)
		var p: Vector2 = q[0]
		var room := p.y - 2.05
		if room < 0.25:
			continue
		var f: Transform3D = fr.call(s)
		var key := _hue(hues, s / L, rng)
		if not g.at.has(key):
			g.at[key] = []
		(g.at[key] as Array).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * minf(rng.randf_range(0.7, 1.35), room / 0.9)), f * Vector3(p.x, p.y - 0.04, 0)))


## which of the colours stands at u (0..1) of the way: each runs into the next
static func _hue(hues: Array, u: float, rng: RandomNumberGenerator) -> String:
	return hues[clampi(int(floor(u * hues.size() + rng.randfn(0.0, 0.28))), 0, hues.size() - 1)]


# ------------------------------------------------------------------ walls
## a garden wall from a to b, faced on both sides, with a coping. o: t (thick), foot (its stuff), cap, tiles (a little roof), back (the far side's stuff)
static func wall(z: Node3D, a: Vector2, b: Vector2, y0: float, h: float, key: String, o := {}) -> void:
	var k: Cd = z.k
	var L := a.distance_to(b)
	var t: float = o.get("t", 0.7)
	var d := (b - a).normalized()
	k.push(Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, y0, a.y)))
	var foot: String = o.get("foot", "poly")
	var deep: float = o.get("deep", 0.4)
	k.bx(foot, 0.0, -deep, -t * 0.5 - 0.06, L, 0.55, t * 0.5 + 0.06, 0.03, "b")
	k.quad(key, Vector3(0, 0.5, t * 0.5), Vector3(L, 0.5, t * 0.5), Vector3(L, h, t * 0.5), Vector3(0, h, t * 0.5), Vector3.BACK)
	var bk: String = o.get("back", key)
	k.quad(bk, Vector3(L, 0.5, -t * 0.5), Vector3(0, 0.5, -t * 0.5), Vector3(0, h, -t * 0.5), Vector3(L, h, -t * 0.5), Vector3.FORWARD)
	for e: float in [0.0, L]:
		var s := -1.0 if e == 0.0 else 1.0
		k.quad(key, Vector3(e, 0.5, -t * 0.5), Vector3(e, 0.5, t * 0.5), Vector3(e, h, t * 0.5), Vector3(e, h, -t * 0.5), Vector3(s, 0, 0))
	var cap: String = o.get("cap", "cal")
	k.bx(cap, -0.06, h, -t * 0.5 - 0.10, L + 0.06, h + 0.14, t * 0.5 + 0.10, 0.03)
	if o.get("tiles", "") != "":
		var r: String = o["tiles"]
		for s: float in [-1.0, 1.0]:
			k.quad(r, Vector3(-0.06, h + 0.12, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.12, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.52, 0), Vector3(-0.06, h + 0.52, 0), Vector3(0, 0.8, 0.5 * s).normalized())
			k.quad("cu.bk", Vector3(-0.06, h + 0.05, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.05, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.12, s * (t * 0.5 + 0.24)), Vector3(-0.06, h + 0.12, s * (t * 0.5 + 0.24)), Vector3(0, 0, s))
			k.quad("cu.bk", Vector3(-0.06, h + 0.05, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.05, s * (t * 0.5 + 0.24)), Vector3(L + 0.06, h + 0.05, 0), Vector3(-0.06, h + 0.05, 0), Vector3.DOWN)
		k.tube("gilt", PackedVector3Array([Vector3(-0.06, h + 0.53, 0), Vector3(L + 0.06, h + 0.53, 0)]), 0.055, 6, true)
	k.sol_box(0.0, -0.4, -t * 0.5, L, h, t * 0.5)
	k.pop()


## leaves all over a face: p its corner, u and v its sides, n the way it looks
static func leafy(z: Node3D, p: Vector3, u: Vector3, v: Vector3, n: Vector3, key: String, step := 0.19) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	if not g.at.has(key):
		g.at[key] = []
	var L: Array = g.at[key]
	var a := maxi(1, ceili(u.length() / step))
	var b := maxi(1, ceili(v.length() / step))
	for i in a:
		for j in b:
			var up := (n + Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.2, 0.5), rng.randf_range(-0.5, 0.5))).normalized()
			var bs := Basis(Quaternion(Vector3.UP, up)) if up.y > -0.99 else Basis.IDENTITY
			L.append(Transform3D((bs * Basis(Vector3.UP, rng.randf() * TAU)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2)), p + u * (i + rng.randf()) / a + v * (j + rng.randf()) / b - n * 0.03))


## a hedge like a house's wall, clipped, h high and w thick, with an arched place cut into it every `bay` metres on its left hand going from a to b
## (o.in: Callable(p, yaw) puts something there). o: leaf (what is inside it), key (its leaves), bay, nw, nh (a place's breadth and height)
static func high_hedge(z: Node3D, a: Vector2, b: Vector2, h: float, w: float, o := {}) -> void:
	var k: Cd = z.k
	var L := a.distance_to(b)
	var d := (b - a) / L
	var fr := Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0, a.y))
	var leaf: String = o.get("leaf", "leafdark")
	var key: String = o.get("key", "sprig")
	var bay: float = o.get("bay", 0.0)
	var nw: float = o.get("nw", 1.7)
	var nh: float = o.get("nh", 3.5)
	var nd := w * 0.62
	var n := int(L / bay) if bay > 0.0 else 0
	var hw := w * 0.5
	k.push(fr)
	k.bx(leaf, 0.05, 0.0, -hw + 0.05, L - 0.05, h - 0.05, hw - nd, 0.0, "b")
	k.sol_box(0.0, 0.0, -hw, L, h, hw - nd)
	var x := 0.0
	for j in n + 1:
		var c := L * (j + 0.5) / maxi(n, 1) if j < n else L
		var x1 := c - nw * 0.5 if j < n else L
		k.bx(leaf, x + 0.05, 0.0, hw - nd - 0.1, x1 - 0.05, h - 0.05, hw - 0.05, 0.0, "bn")
		k.sol_box(x, 0.0, hw - nd, x1, h, hw)
		if j < n:
			k.bx(leaf, x1 - 0.1, nh, hw - nd - 0.1, x1 + nw + 0.1, h - 0.05, hw - 0.05, 0.0, "new")
		x = x1 + nw
	k.pop()
	var B := fr.basis
	leafy(z, fr * Vector3(0, h, -hw), B.x * L, B.z * w, Vector3.UP, key)
	leafy(z, fr * Vector3(0, 0, -hw), B.x * L, Vector3.UP * h, -B.z, key, 0.24)
	leafy(z, fr * Vector3(0, 0, -hw), B.z * w, Vector3.UP * h, -B.x, key)
	leafy(z, fr * Vector3(L, 0, -hw), B.z * w, Vector3.UP * h, B.x, key)
	x = 0.0
	for j in n + 1:
		var c := L * (j + 0.5) / maxi(n, 1) if j < n else L
		var x1 := c - nw * 0.5 if j < n else L
		leafy(z, fr * Vector3(x, 0, hw), B.x * (x1 - x), Vector3.UP * h, B.z, key)
		if j < n:
			leafy(z, fr * Vector3(x1, nh, hw), B.x * nw, Vector3.UP * (h - nh), B.z, key)
			for q in 5:      # the head of it is round
				var t := nw * 0.5 * (1.0 - sin(PI * 0.5 * (q + 0.5) / 5.0))
				for s: float in [-1.0, 1.0]:
					leafy(z, fr * Vector3(c + s * nw * 0.5, nh - nw * 0.5 * (1.0 - (q + 0.5) / 5.0) * 0.9 - 0.10, hw - 0.12), B.x * -s * t * 0.9, Vector3.UP * 0.2, B.z, key, 0.13)
			leafy(z, fr * Vector3(x1, 0, hw - nd), B.z * nd, Vector3.UP * nh, B.x, key, 0.22)
			leafy(z, fr * Vector3(x1 + nw, 0, hw - nd), B.z * nd, Vector3.UP * nh, -B.x, key, 0.22)
			leafy(z, fr * Vector3(x1, nh, hw - nd), B.x * nw, B.z * nd, Vector3.DOWN, key, 0.22)
			leafy(z, fr * Vector3(x1, 0, hw - nd), B.x * nw, Vector3.UP * nh, B.z, key, 0.22)
			if o.has("in"):
				(o["in"] as Callable).call(fr * Vector3(c, 0, hw - nd * 0.55), atan2(B.z.x, B.z.z))
		x = x1 + nw


# ------------------------------------------------------------------ small things
## a lamp on a post, by the way
static func lamp(z: Node3D, p: Vector3, h := 1.5, glow := "g.amber", key := "gilt", e := 1.2, r := 8.0, col := WARM) -> void:
	var k: Cd = z.k
	k.put(Parts.stand_lamp(k, h, glow, key), Transform3D(Basis.IDENTITY, p))
	k.sol_cyl(p, 0.12, h)
	if e > 0.0:
		z.omni(p + Vector3(0, h + 0.15, 0), col, e, r, EVE)


## a pot with something in it
static func pot(z: Node3D, p: Vector3, plant: String, h := 0.6, key := "gz.go", trim := "gz.nv", s := 1.0, solid := true) -> void:
	var k: Cd = z.k
	var nm := "gpot_%d_%s_%s" % [roundi(h * 100), key, trim]
	if not k.has_part(nm):
		var q := k.piece(nm)
		var w := h * 0.46
		q.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(w * 0.62, 0.0), v2(w * 0.66, h * 0.06), v2(w * 0.62, h * 0.12), v2(w * 0.86, h * 0.45), v2(w * 0.90, h * 0.70), v2(w * 0.80, h * 0.86)]), 22)
		q.lathe(trim, PackedVector2Array([v2(w * 0.80, h * 0.86), v2(w * 0.96, h * 0.92), v2(w * 0.98, h), v2(w * 0.84, h), v2(w * 0.80, h * 0.90)]), 22)
		q.lathe("soil", PackedVector2Array([v2(w * 0.82, h * 0.91), v2(0.0, h * 0.94)]), 16)
	k.put(nm, Transform3D(Basis.IDENTITY, p))
	if solid:
		k.sol_cyl(p, h * 0.42, h)
	if plant != "":
		z.grow().put(plant, p + Vector3(0, h * (1.02 if lies(plant) else 0.92), 0), INF, s)


## does it lie flat? (then it must be over the rim of its pot to be seen at all)
static func lies(plant: String) -> bool:
	return Plants.CARDS.has(plant) and str(Plants.CARDS[plant][2]) in ["mat", "pad"]


## A PIECE OF WALL WITH A WAY THROUGH IT: fr's x runs along the wall, its z looks out of its front, its origin lies in the middle of its foot. op: an opening (Cd's), cut
## right through, the same from both sides. o: key, foot, cap, frieze (stuffs), foot_h, crest: [kind, stuff, a leaf's width, its height]
static func arch(k: Cd, fr: Transform3D, hw: float, h: float, t: float, op: Dictionary, o := {}) -> void:
	var key: String = o.get("key", "pt.wh")
	var fh: float = o.get("foot_h", 0.55)
	var band: String = o.get("frieze", "cu.cm")
	var bh: float = o.get("band", 0.36)
	var q := op.duplicate(true)
	q["s"] = 0.0
	q["deep"] = t * 0.5
	for side in 2:
		k.push(fr * Transform3D(Basis(Vector3.UP, PI * side), Vector3(0, 0, t * (0.5 if side == 0 else -0.5))))
		var holes := [Cd.hole(q)]
		k.skin(o.get("foot", "poly"), -hw, hw, -0.3, fh, holes)
		k.skin(key, -hw, hw, fh, h - bh, holes)
		k.skin(band, -hw, hw, h - bh, h, holes)
		k.opening(q)
		k.pop()
	k.push(fr)
	for s: float in [-1.0, 1.0]:
		for b: Array in [[-0.3, fh, o.get("foot", "poly")], [fh, h - bh, key], [h - bh, h, band]]:
			k.quad(b[2], Vector3(s * hw, b[0], t * 0.5), Vector3(s * hw, b[0], -t * 0.5), Vector3(s * hw, b[1], -t * 0.5), Vector3(s * hw, b[1], t * 0.5), Vector3(s, 0, 0))
		k.sol_box(minf(s * hw, s * float(op["w"]) * 0.5), -0.3, -t * 0.5, maxf(s * hw, s * float(op["w"]) * 0.5), h, t * 0.5)
	k.sol_box(-float(op["w"]) * 0.5, float(op["h"]) + float(op.get("y", 0.0)), -t * 0.5, float(op["w"]) * 0.5, h, t * 0.5)
	k.bx(o.get("cap", "cu.bk"), -hw - 0.07, h - 0.01, -t * 0.5 - 0.10, hw + 0.07, h + 0.13, t * 0.5 + 0.10, 0.02)
	if o.has("crest"):
		var c: Array = o["crest"]
		k.crest(c[1], PackedVector2Array([v2(-hw + 0.1, 0.0), v2(hw - 0.1, 0.0)]), h + 0.13, c[2], c[3], {"kind": c[0], "t": minf(0.4, t * 0.5)})
	k.pop()


## a round lamp cut in a pattern, on a chain h long
static func censer(k: Cd, h := 0.7) -> String:
	var nm := "censer_%d" % int(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.tube("gilt", PackedVector3Array([Vector3.ZERO, Vector3(0, -h + 0.30, 0)]), 0.010, 5)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("gilt", PackedVector3Array([Vector3(0, -h + 0.30, 0), Vector3(cos(a) * 0.17, -h - 0.02, sin(a) * 0.17)]), 0.007, 4)
	var c := Vector3(0, -h - 0.06, 0)
	p.ball("gilt", c, 0.17, 16, 0.92)
	for j in 8:
		var a := TAU * j / 8.0
		p.push(Transform3D(Basis(Vector3.UP, a), c))
		p.lathe_z("g.ember", Vector3(0, 0.0, 0.150), 0.036, 0.014, 6)
		p.lathe_z("g.ember", Vector3(0, 0.075, 0.130), 0.018, 0.010, 5)
		p.pop()
	p.lathe("gbeat", PackedVector2Array([v2(0.0, -h - 0.30), v2(0.035, -h - 0.26), v2(0.07, -h - 0.20)]), 10)
	var q := p.buf("smok")      # its smoke: a card that turns to the eye
	var base: int = q.v.size()
	for t: Array in [[-0.45, 0.0, 0.0, 0.0], [0.45, 0.0, 1.0, 0.0], [0.45, 1.9, 1.0, 1.0], [-0.45, 1.9, 0.0, 1.0]]:
		q.v.append(Vector3(t[0], c.y + 0.12 + float(t[1]), 0))
		q.n.append(Vector3.UP)
		q.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		q.u.append(v2(t[2], t[3]))
	q.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
	return nm


## a gilt collar round a trunk with arms, and a censer on each
static func collar(z: Node3D, p: Vector3, y := 3.3, r := 1.15, n := 4, turn := 0.4) -> void:
	var k: Cd = z.k
	k.lathe_at("gilt", v2(p.x, p.z), PackedVector2Array([v2(0.12, p.y + y - 0.03), v2(0.34, p.y + y - 0.05), v2(0.36, p.y + y), v2(0.34, p.y + y + 0.05), v2(0.12, p.y + y + 0.03)]), 20)
	for j in n:
		var a := TAU * j / n + turn
		var o := Vector3(cos(a), 0, sin(a))
		var at := p + Vector3(0, y, 0)
		k.tube("gilt", PackedVector3Array([at + o * 0.32, at + o * r * 0.55 + Vector3(0, 0.22, 0), at + o * r + Vector3(0, 0.16, 0), at + o * (r + 0.10) + Vector3(0, 0.04, 0)]), [0.030, 0.024, 0.018, 0.012], 6, true)
		k.put(censer(k, 0.55), Transform3D(Basis(Vector3.UP, a), at + o * (r + 0.10) + Vector3(0, 0.05, 0)))


## a bench of stone with a back that curls over at its ends. Faces +z
static func bench(k: Cd, w := 1.9, key := "cal") -> String:
	var nm := "gbench_%s_%d" % [key, int(w * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx(key, -w * 0.5, 0.36, -0.28, w * 0.5, 0.45, 0.28, 0.02)
	for s: float in [-1.0, 1.0]:
		p.taper(key, Cd.rect2(s * w * 0.36 - 0.16, -0.22, s * w * 0.36 + 0.16, 0.22), 0.0, Cd.rect2(s * w * 0.36 - 0.10, -0.24, s * w * 0.36 + 0.10, 0.24), 0.36, {"top": false})
		p.push(Transform3D(Basis.IDENTITY, Vector3(s * (w * 0.5 + 0.02), 0.62, 0)))
		p.tube(key, PackedVector3Array([Vector3(0, 0, -0.27), Vector3(0, 0, 0.27)]), 0.085, 12, true)
		p.bx(key, -0.05, -0.20, -0.22, 0.05, 0.0, 0.22, 0.01, "tb")
		p.pop()
	p.sol_box(-w * 0.5, 0.0, -0.28, w * 0.5, 0.45, 0.28)
	return nm


# ------------------------------------------------------------------ the sun out of doors
static func _sun(z: Node3D) -> Array:      # -> [the way to it, its light]
	var h: Variant = z.host.get("daylight") if z.host != null else null
	if h is Dictionary and (h as Dictionary).has("to"):
		return [h["to"], h["sun"]]
	return [Vector3(0, 0.5, -0.86), Vector3.ONE]


## a rainbow in the drops about c (half its breadth, height and depth in `half`)
static func bow(z: Node3D, c: Vector3, half: Vector3, k_ := 0.5) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_bow.gdshader")
	m.set_shader_parameter("half_", half)
	m.set_shader_parameter("k", k_)
	var s := SphereMesh.new()
	s.radius = 1.02
	s.height = 2.04
	s.radial_segments = 20
	s.rings = 10
	var mi := MeshInstance3D.new()
	mi.name = "Bow"
	mi.mesh = s
	mi.material_override = m
	mi.transform = Transform3D(Basis.from_scale(half), c)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = z.call("layers")
	z.add_child(mi)
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) - dt
		if float(t[0]) > 0.0:
			return
		t[0] = 0.5
		var q := _sun(z)
		var up := clampf(((q[0] as Vector3).y - 0.03) * 12.0, 0.0, 1.0)
		mi.visible = up > 0.0 and (q[0] as Vector3).y < 0.70
		m.set_shader_parameter("sun", q[0])
		m.set_shader_parameter("light", (q[1] as Vector3) * up))


const FALL := preload("res://citadel/shaders/cd_fall.gdshader")
## leaves that let go in a crown and come down to the ground. c: the middle of where they let go, wide: half that box, deep: how far under c the ground lies; o: n, col,
## col2, s (a leaf's length), fall (metres a second), rest (seconds it lies there), far
static func leaves(z: Node3D, c: Vector3, wide: Vector3, deep: float, o := {}) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.name = "Leaves"
	g.position = c
	g.amount = o.get("n", 24)
	var fall: float = o.get("fall", 0.5)
	g.lifetime = (deep + wide.y) / (fall * 0.75) + float(o.get("rest", 14.0))
	g.preprocess = g.lifetime * 0.9
	g.local_coords = true
	g.fixed_fps = 30
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.layers = z.call("layers")
	g.visibility_range_end = o.get("far", 45.0)
	g.visibility_aabb = AABB(Vector3(-wide.x - 0.6, -deep - 0.2, -wide.z - 0.6), Vector3(wide.x * 2.0 + 1.2, deep + wide.y + 0.8, wide.z * 2.0 + 1.2))
	var m := ShaderMaterial.new()
	m.shader = FALL
	m.set_shader_parameter("wide", wide)
	m.set_shader_parameter("deep", deep)
	m.set_shader_parameter("fall", fall)
	m.set_shader_parameter("one", o.get("col", Color("b07c14")))
	m.set_shader_parameter("two", o.get("col2", Color("dcb03a")))
	g.process_material = m
	# a leaf: a fan on a stalk, a little hollow
	var s: float = o.get("s", 0.06)
	var V := PackedVector3Array([Vector3(0, 0, 0)])
	var I := PackedInt32Array()
	for q in 9:
		var a := lerpf(-1.05, 1.05, q / 8.0)
		var r := s * (0.94 + 0.06 * cos(q * PI) - (0.16 if q == 4 else 0.0))
		V.append(Vector3(sin(a) * r, s * 0.16 * absf(sin(a)), cos(a) * r))
		if q > 0:
			I.append_array(PackedInt32Array([0, q, q + 1]))
	var N := PackedVector3Array()
	N.resize(V.size())
	N.fill(Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var leaf := ArrayMesh.new()
	leaf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var stuff := StandardMaterial3D.new()
	stuff.vertex_color_use_as_albedo = true
	stuff.cull_mode = BaseMaterial3D.CULL_DISABLED
	stuff.roughness = 0.7
	stuff.metallic_specular = 0.25
	stuff.backlight_enabled = true
	stuff.backlight = Color(0.30, 0.20, 0.04)
	leaf.surface_set_material(0, stuff)
	g.draw_pass_1 = leaf
	z.add_child(g)
	return g


## sunlight coming down through a gap in the leaves onto a round place at c, r wide, from h metres up
## steam, or the smoke off a great fall: big soft puffs that rise, spread and go. wide: how far apart they start; o: n, size (metres across), up (metres a second), a (how thick), col, life
static func steam(z: Node3D, p: Vector3, wide: float, o := {}) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.name = "Steam"
	g.position = p
	g.amount = o.get("n", 20)
	g.lifetime = o.get("life", 6.0)
	g.preprocess = g.lifetime
	g.randomness = 0.5
	g.fixed_fps = 20
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	g.layers = z.call("layers")
	g.visibility_range_end = o.get("far", 160.0)
	var size: float = o.get("size", 3.0)
	var up: float = o.get("up", 0.4)
	g.visibility_aabb = AABB(Vector3(-wide - size, -size, -wide - size), Vector3((wide + size) * 2.0, up * g.lifetime + size * 2.0, (wide + size) * 2.0))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = wide
	m.direction = Vector3.UP
	m.spread = 24.0
	m.initial_velocity_min = up * 0.6
	m.initial_velocity_max = up * 1.3
	m.gravity = Vector3.ZERO
	m.angle_min = 0.0
	m.angle_max = 360.0
	m.angular_velocity_min = -6.0
	m.angular_velocity_max = 6.0
	m.scale_min = 0.6
	m.scale_max = 1.25
	var c: Color = o.get("col", Color(0.93, 0.96, 1.0))
	var a: float = o.get("a", 0.12)
	var q := Gradient.new()
	q.offsets = PackedFloat32Array([0.0, 0.25, 0.65, 1.0])
	q.colors = PackedColorArray([Color(c.r, c.g, c.b, 0.0), Color(c.r, c.g, c.b, a), Color(c.r, c.g, c.b, a * 0.6), Color(c.r, c.g, c.b, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = q
	m.color_ramp = gt
	g.process_material = m
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var mm := StandardMaterial3D.new()
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mm.vertex_color_use_as_albedo = true
	mm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mm.billboard_keep_scale = true
	mm.proximity_fade_enabled = true
	mm.proximity_fade_distance = 0.8
	mm.disable_receive_shadows = true
	mm.albedo_texture = _puff()
	quad.material = mm
	if o.has("level"):      # (over water, and how high that lies)
		var w := ShaderMaterial.new()
		w.shader = load("res://citadel/shaders/cd_puff.gdshader")
		w.set_shader_parameter("puff", _puff())
		w.set_shader_parameter("under", p.y - float(o["level"]))
		w.set_shader_parameter("soft", minf(0.9, size * 0.30))
		quad.material = w
	g.draw_pass_1 = quad
	z.add_child(g)
	return g


static var _puff_t: ImageTexture = null
## one soft puff: thick in the middle, ragged at its edge
static func _puff() -> ImageTexture:
	if _puff_t != null:
		return _puff_t
	var ns := FastNoiseLite.new()
	ns.seed = 12
	ns.frequency = 0.030
	ns.fractal_octaves = 4
	var im := Image.create(128, 128, true, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := v2(x - 63.5, y - 63.5).length() / 63.5
			var n := ns.get_noise_2d(x, y)
			im.set_pixel(x, y, Color(1, 1, 1, clampf(smoothstep(1.0, 0.15, d + 0.45 * n) * (0.75 + 0.5 * n), 0.0, 1.0) * smoothstep(1.0, 0.82, d)))
	im.generate_mipmaps()
	_puff_t = ImageTexture.create_from_image(im)
	return _puff_t


static func ray(z: Node3D, c: Vector3, r: float, h: float, k_ := 0.03) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_shaft.gdshader")
	m.set_shader_parameter("pic", _white())
	m.set_shader_parameter("half_size", Vector2(r, r))
	m.set_shader_parameter("round_", true)
	m.set_shader_parameter("k", k_)
	m.set_shader_parameter("dust", 0.62)
	var far := h * 1.9 + r
	var half := Vector3(far, h * 0.5 + 0.5, far)
	m.set_shader_parameter("lo", -half)
	m.set_shader_parameter("hi", half)
	var cube := BoxMesh.new()
	cube.size = half * 2.0
	var mi := MeshInstance3D.new()
	mi.name = "Ray"
	mi.mesh = cube
	mi.material_override = m
	mi.position = c + Vector3(0, half.y, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = z.call("layers")
	mi.visibility_range_end = 120.0
	z.add_child(mi)
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) - dt
		if float(t[0]) > 0.0:
			return
		t[0] = 0.5
		var q := _sun(z)
		var to: Vector3 = z.global_basis.inverse() * (q[0] as Vector3)
		var up := clampf((to.y - 0.10) * 6.0, 0.0, 1.0)
		mi.visible = up > 0.0
		if up <= 0.0:
			return
		var s := to / to.y      # the gap lies where the sun must come through to reach c, but never farther off than the box goes
		var fl := v2(s.x, s.z)
		if fl.length() > 1.75:
			fl = fl.normalized() * 1.75
		var sun := Vector3(fl.x, 1.0, fl.y)
		# the gap's axes: x east, y north, z down
		var fr := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)), Vector3(sun.x * h, h - half.y, sun.z * h))
		m.set_shader_parameter("to_win", Projection(fr.affine_inverse()))
		m.set_shader_parameter("sun", (fr.basis.inverse() * sun).normalized())
		m.set_shader_parameter("col", (q[1] as Vector3) * up))


## the sun itself on one round place at c, r wide, though the wood round it stands in the shade: a lamp far along the sun's own way, which goes with it. The place
## stays nearly round: the light never comes in flatter than two up for one along
static func sunspot(z: Node3D, c: Vector3, r: float, e := 2.2, fog := 0.0) -> void:
	const FAR := 60.0
	var l: SpotLight3D = z.spot(c + Vector3(0, FAR, 0), c, Color.WHITE, e, FAR * 1.4, rad_to_deg(atan(r * 1.12 / FAR)), {"att": 0.0, "edge": 0.35, "nogi": true, "fog": fog, "spec": 0.4, "name": "Sunspot"})
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) - dt
		if float(t[0]) > 0.0:
			return
		t[0] = 0.5
		var q := _sun(z)
		var to: Vector3 = z.global_basis.inverse() * (q[0] as Vector3)
		var up := clampf((to.y - 0.05) * 5.0, 0.0, 1.0)
		var fl := v2(to.x, to.z) / maxf(to.y, 0.05)
		if fl.length() > 0.5:
			fl = fl.normalized() * 0.5
		var d := Vector3(fl.x, 1.0, fl.y).normalized()
		l.transform = Transform3D(Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.99 else Vector3.FORWARD), c + d * FAR)
		var s: Vector3 = q[1]
		var m := maxf(0.001, maxf(s.x, maxf(s.y, s.z)))
		l.light_color = Color(s.x / m, s.y / m, s.z / m)
		l.light_energy = e * m / 1.7 * up
		l.visible = up > 0.0)


# ------------------------------------------------------------------ old wood
## A GREAT TRUNK, or the skin of one: f(angle, height) -> how far it stands from its middle; ys: the heights of its rows. o: gaps [[angle, [[half its width, from,
## to], ...]], ...] (openings like the scars of old fires, metres along the skin), inn (Callable: the inner skin), key2 (the inner's stuff), key3 (the edges'), seg
static func trunk(k: Cd, key: String, f: Callable, ys: Array, o := {}) -> void:
	var gaps: Array = o.get("gaps", [])
	var seg: int = o.get("seg", 56)
	var inn: Callable = o.get("inn", Callable())
	var half := func(g: Array, y: float, r: float) -> float:
		var w := 0.0
		for q: Array in g[1]:
			var m := (float(q[1]) + float(q[2])) * 0.5
			var h := (float(q[2]) - float(q[1])) * 0.5
			var u := absf(y - m) / h
			if u < 1.0:
				w = maxf(w, float(q[0]) * pow(1.0 - pow(u, 2.4), 0.62))
		return asin(clampf(w / r, 0.0, 0.96))
	var n := maxi(1, gaps.size())
	for i in n:
		var a: Array = gaps[i] if not gaps.is_empty() else []
		var b: Array = gaps[(i + 1) % n] if not gaps.is_empty() else []
		var from: float = a[0] if not a.is_empty() else 0.0
		var to: float = (b[0] if not b.is_empty() else 0.0) + (TAU if i == n - 1 else 0.0)
		var m := maxi(6, roundi(seg * (to - from) / TAU))
		var out: Array = []
		var ins: Array = []
		var e0: Array = []
		var e1: Array = []
		for y: float in ys:
			var h0 := 0.0
			var h1 := 0.0
			if not gaps.is_empty():
				h0 = half.call(a, y, float(f.call(from, y)))
				h1 = half.call(b, y, float(f.call(to, y)))
			var row := PackedVector3Array()
			var rin := PackedVector3Array()
			for c in m + 1:
				var t := lerpf(from + h0, to - h1, float(c) / m)
				var r: float = f.call(t, y)
				row.append(Vector3(cos(t) * r, y, sin(t) * r))
				if inn.is_valid():
					var q: float = inn.call(t, y)
					rin.append(Vector3(cos(t) * q, y, sin(t) * q))
			out.append(row)
			if inn.is_valid():
				ins.append(rin)
				if h0 > 0.004 or (not e0.is_empty() and e0.size() < 2):
					e0.append(PackedVector3Array([row[0], rin[0]]))
				if h1 > 0.004 or (not e1.is_empty() and e1.size() < 2):
					e1.append(PackedVector3Array([row[m], rin[m]]))
		k.sheet(key, out, gaps.is_empty(), -1.0)
		if inn.is_valid():
			k.sheet(o.get("key2", "gnarl"), ins, gaps.is_empty(), 1.0)
			if e0.size() > 1:
				k.sheet(o.get("key3", "gnarl.d"), e0, false, 1.0)
			if e1.size() > 1:
				k.sheet(o.get("key3", "gnarl.d"), e1, false, -1.0)


## heights for a trunk's rows: close together as far as `fine`, then farther and farther apart
static func rows_to(y0: float, y1: float, fine: float, step := 0.26) -> Array:
	var ys: Array = [y0]
	var d := step
	while float(ys[-1]) + d < y1 - 0.01:
		ys.append(float(ys[-1]) + d)
		if float(ys[-1]) > fine:
			d *= 1.32
	ys.append(y1)
	return ys


## a slice of a trunk to step on, half a metre across; there are five
static func slice(k: Cd, j: int) -> String:
	var nm := "slice_%d" % (j % 5)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var poly := PackedVector2Array()
	for q in 15:
		var a := TAU * q / 15.0
		poly.append(v2(cos(a), sin(a)) * 0.25 * (1.0 + 0.07 * sin(a * 2.0 + j) + 0.045 * sin(a * 5.0 + j * 2.3)))
	p.prism("bark.r", poly, -0.10, 0.045, {"top": false, "bot": false})
	var b := p.buf("endg")      # (its rings about its own middle)
	var base: int = b.v.size()
	b.v.append(Vector3(0, 0.050, 0))
	for q in poly:
		b.v.append(Vector3(q.x, 0.045, q.y))
	for q in 16:
		var at: Vector2 = Vector2.ZERO if q == 0 else poly[q - 1]
		b.n.append(Vector3.UP)
		b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		b.u.append(at * 1.62 + v2(0.5 + j, 0.5))
	for q in 15:
		b.i.append_array(PackedInt32Array([base, base + 1 + q, base + 1 + (q + 1) % 15]))
	return nm


## a way of slices along a line, w wide. y: Callable(x, z)
static func slices(z: Node3D, line: PackedVector2Array, w: float, y: Callable) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = int(line[0].x * 31.0 + line[0].y * 17.0) + line.size()
	var L := long(line)
	var across := maxi(1, roundi(w / 0.55))
	var n := roundi(L / 0.50)
	for j in n:
		var q := along(line, L * (j + 0.5) / n)
		var p: Vector2 = q[0]
		var d: Vector2 = q[1]
		for i in across:
			var o := ((i + 0.5) / across - 0.5) * w + (0.13 if j % 2 == 1 else -0.13) + rng.randf_range(-0.05, 0.05)
			var at := p + v2(-d.y, d.x) * o + d * rng.randf_range(-0.07, 0.07)
			var s := rng.randf_range(0.80, 1.12)
			k.put(slice(k, rng.randi() % 5), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, rng.randf_range(0.85, 1.05), s)), Vector3(at.x, float(y.call(at.x, at.y)), at.y)))


## a boulder about a metre across, its foot in the ground; there are four
static func boulder(k: Cd, j: int, key := "boul") -> String:
	var nm := "boulder_%s_%d" % [key, j % 4]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var ns := FastNoiseLite.new()
	ns.seed = 40 + j
	ns.frequency = 0.9
	var rows: Array = []
	for r in 10:
		var a := -0.45 + (PI * 0.5 + 0.45) * r / 9.0
		var row := PackedVector3Array()
		for c in 17:
			var b := TAU * c / 16.0
			var d := Vector3(cos(b) * cos(a), sin(a), sin(b) * cos(a))
			row.append(d * Vector3(0.56, 0.40, 0.48) * (1.0 + 0.42 * ns.get_noise_3dv(d * 1.3 + Vector3(j * 3.0, 0, 0))))
		rows.append(row)
	p.rock(key, rows)
	return nm


## shelves of fungus out of a trunk's side, one over another. Its back is z = 0, it stands out toward +z
static func bracket(k: Cd) -> String:
	var nm := "bracket"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for q: Array in [[0.0, 0.0, 0.20], [0.10, 0.16, 0.15], [-0.09, 0.29, 0.17], [0.05, 0.44, 0.11], [-0.03, 0.55, 0.08]]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(q[0], q[1], -0.03)))
		var r: float = q[2]
		p.lathe("ta.oc", PackedVector2Array([v2(r, 0.0), v2(r * 0.96, 0.022), v2(r * 0.62, 0.036), v2(0.0, 0.05)]), 10, 0.0, PI)
		p.lathe("cream", PackedVector2Array([v2(0.0, -0.05), v2(r * 0.7, -0.02), v2(r, 0.0)]), 10, 0.0, PI)
		p.pop()
	return nm


## little flags on a cord from a to b, in the eight colours by turns
static func flags(k: Cd, a: Vector3, b: Vector3, sag := 0.8, gap := 0.36) -> void:
	# cotton that has been printed with the same line and then rained on, some of it longer than the rest; now and then one that was dyed
	var keys := ["flag.a", "flag.b", "flag.c", "flag.b", "flag.a", "flag.c", "flag.r", "flag.a"]
	var L := a.distance_to(b)
	var n := maxi(4, roundi(L / gap))
	var pts := PackedVector3Array()
	for j in n + 1:
		var t := float(j) / n
		pts.append(a.lerp(b, t) - Vector3(0, 4.0 * sag * t * (1.0 - t), 0))
	k.tube("cu.bk", pts, 0.007, 4)
	for j in n:
		var c := (j * 5 + int(L * 10.0)) % 8
		var nm := "pflag_%d" % c
		if not k.has_part(nm):
			var p := k.piece(nm, 90.0)
			var low := -0.33 + 0.05 * sin(c * 2.3)
			var rows := [[Vector3(-0.14, 0, 0), Vector3(0.14, 0, 0)], [Vector3(-0.136, -0.10, 0.016), Vector3(0.138, -0.10, 0.012)], [Vector3(-0.138, -0.21, 0.008), Vector3(0.132, -0.20, 0.024)], [Vector3(-0.130, low + 0.02, 0.030), Vector3(0.140, low, 0.002)]]
			for q in 3:
				var up: Array = rows[q]
				var dn: Array = rows[q + 1]
				var uv := Rect2(0.0, [0.0, 0.31, 0.63][q], 1.0, [0.31, 0.32, 0.37][q])
				p.piece_of(str(keys[c]), dn[0], dn[1], up[1], up[0], uv)
				p.piece_of(str(keys[c]), dn[1], dn[0], up[0], up[1], uv)
		var m := (pts[j] + pts[j + 1]) * 0.5
		var d := (pts[j + 1] - pts[j]).normalized()
		var side := d.cross(Vector3.UP).normalized()
		var bl := 0.25 * sin(j * 1.7) + 0.15
		k.put(nm, Transform3D(Basis(d, (side.cross(d) as Vector3).normalized().rotated(d, bl), side.rotated(d, bl)), m))


static var _wh: ImageTexture = null
static func _white() -> Texture2D:
	if _wh == null:
		var im := Image.create(8, 8, false, Image.FORMAT_RGB8)
		im.fill(Color.WHITE)
		im.generate_mipmaps()
		_wh = ImageTexture.create_from_image(im)
	return _wh
