extends RefCounted
## WHAT A HAMLET STANDS ON. Each of the fifteen is a zone of its own (`h_<id>`, ls_h_<id>.gd), built when one first sets out for it (longsong.gd, `travel`). Here is what every one
## of them begins with: a piece of the valley of its own, fine enough to walk on, in place of the house's far picture of it (ls_out.gd makes room for it); the ways trodden into that;
## the waymark at which one arrives and from which one goes on.
##
##   var g := Vale.ground(z, {"shape": func(x, zz, y) -> float: return y})      the zone's own metres: x east, z south, y over the hamlet's middle
##   g.tread(line, half)   g.yard(poly)   g.water(line, half)   g.keep(poly)     what is trodden, wet, built on (before `lay`)
##   g.lay()                                                                       draws it
##   g.at(x, z)   g.on(x, z)   g.lean(x, z)                                       how high it is there, as it is drawn
##   Vale.meadow(g, k, 110.0)                                                      grass in tufts, where nothing of all that is
##   Vale.waymark(z, k, g, Vector2(x, z), azimuth)                                four stones: the house, and the three hamlets nearest

const Kit := preload("res://sanctum/sn_kit.gd")
const Land := preload("res://longsong/ls_land.gd")
const Out := preload("res://longsong/ls_out.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const Roads := preload("res://longsong/ls_roads.gd")
const Marks := preload("res://longsong/ls_marks.gd")
const A := preload("res://longsong/ls_approach.gd")
const B := preload("res://longsong/ls_avenue.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const EACH := 2.0                 # a cell of it
const HALF := 256.0               # it is known so far
const N := 257
const PAINT := 160.0              # what is painted on it reaches so far
const PN := 1024
const EDGE := 300.0               # and from here on it is drawn in rings


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	Out.land_materials(m)
	A.materials(m)
	Flora.materials(m)
	F.materials(m)
	Roads.materials(m)


class Ground:
	var z: Node3D
	var c := Vector3.ZERO                     # its middle, in the house's metres
	var shape := Callable()
	var h := PackedFloat32Array()             # over that, row by row from the north, two metres apart
	var paint := PackedByteArray()            # trodden, wet, tilled
	var kept: Array = []                      # polygons with something on them

	## before it is measured: the valley's own ground, a swell or two that the survey was too coarse for, and what the hamlet has made of it
	func raw(x: float, y: float) -> float:
		var r := Vector2(x, y).length()
		var v: float = Land.ground(c.x + x, c.z + y) - c.y
		if r < 292.0:
			var s := 1.0 - smoothstep(235.0, 290.0, r)
			v = lerpf(v, Land.fine(c.x + x, c.z + y) - c.y, s)
			v += s * (0.55 * Land.noise("vale", 87, 46.0, 3).get_noise_2d(c.x + x, c.z + y) + 0.10 * Land.noise("vale2", 88, 9.0, 2).get_noise_2d(c.x + x, c.z + y))
			if shape.is_valid():
				v = lerpf(v, shape.call(x, y, v), s)
		return v

	func at(x: float, y: float) -> float:
		var u := (x + HALF) / EACH
		var w := (y + HALF) / EACH
		if u < 0.0 or w < 0.0 or u >= N - 1 or w >= N - 1:
			return raw(x, y)
		var i := int(u)
		var j := int(w)
		var a := h[j * N + i]
		var b := h[j * N + i + 1]
		var d := h[(j + 1) * N + i]
		var e := h[(j + 1) * N + i + 1]
		u -= i
		w -= j
		if absf(a - e) < absf(b - d):      # (cut as the drawn sheet is)
			return a + (b - a) * u + (e - b) * w if u > w else a + (e - d) * u + (d - a) * w
		return a + (b - a) * u + (d - a) * w if u + w < 1.0 else e + (d - e) * (1.0 - u) + (b - e) * (1.0 - w)

	func on(x: float, y: float) -> Vector3:
		return Vector3(x, at(x, y), y)

	func lean(x: float, y: float) -> Vector3:
		return Vector3(at(x - 0.8, y) - at(x + 0.8, y), 1.6, at(x, y - 0.8) - at(x, y + 0.8)).normalized()

	## the highest and the lowest of it under a polygon: what is built there stands on the one and goes down past the other
	func under(poly: PackedVector2Array) -> Vector2:
		var lo := INF
		var hi := -INF
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var n := maxi(1, ceili(a.distance_to(b) / 1.5))
			for j in n:
				var q := a.lerp(b, float(j) / n)
				var y := at(q.x, q.y)
				lo = minf(lo, y)
				hi = maxf(hi, y)
		return Vector2(lo, hi)

	func _dab(x0: float, y0: float, x1: float, y1: float, ch: int, how: Callable) -> void:
		var s := PN / (2.0 * PAINT)
		for j in range(clampi(floori((y0 + PAINT) * s), 0, PN - 1), clampi(ceili((y1 + PAINT) * s), 0, PN - 1) + 1):
			var y := (j + 0.5) / s - PAINT
			for i in range(clampi(floori((x0 + PAINT) * s), 0, PN - 1), clampi(ceili((x1 + PAINT) * s), 0, PN - 1) + 1):
				var v := int(255.0 * float(how.call(Vector2((i + 0.5) / s - PAINT, y))))
				var q := (j * PN + i) * 3 + ch
				if v > paint[q]:
					paint[q] = v

	## a way, as wide as twice `half`: k how much it is walked (1 bare earth, .5 grass with a line in it)
	func tread(line: PackedVector2Array, half: float, k := 1.0, ch := 0) -> void:
		var s := minf(0.9, half)
		for i in line.size() - 1:
			var a := line[i]
			var b := line[i + 1]
			var m := half + s
			_dab(minf(a.x, b.x) - m, minf(a.y, b.y) - m, maxf(a.x, b.x) + m, maxf(a.y, b.y) + m, ch, func(p: Vector2) -> float:
				return k * (1.0 - smoothstep(half - s * 0.5, half + s * 0.5, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))))

	func water(line: PackedVector2Array, half: float) -> void:
		tread(line, half, 1.0, 1)

	func yard(poly: PackedVector2Array, k := 1.0, ch := 0) -> void:
		var b := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			b = b.expand(q)
		b = b.grow(0.8)
		_dab(b.position.x, b.position.y, b.end.x, b.end.y, ch, func(p: Vector2) -> float:
			var d := INF
			for i in poly.size():
				d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
			return k * smoothstep(-0.7, 0.5, d if Geometry2D.is_point_in_polygon(p, poly) else -d))

	func field(poly: PackedVector2Array) -> void:
		yard(poly, 1.0, 2)

	## something is built here: no grass comes up through it
	func keep(poly: PackedVector2Array, grow := 0.3) -> void:
		var o := Geometry2D.offset_polygon(poly, grow)
		kept.append(o[0] if not o.is_empty() else poly)

	func painted(x: float, y: float) -> Vector3:
		var s := PN / (2.0 * PAINT)
		var i := floori((x + PAINT) * s)
		var j := floori((y + PAINT) * s)
		if i < 0 or j < 0 or i >= PN or j >= PN:
			return Vector3.ZERO
		var q := (j * PN + i) * 3
		return Vector3(paint[q], paint[q + 1], paint[q + 2]) / 255.0

	func open_at(x: float, y: float) -> bool:
		var p := Vector2(x, y)
		for q: PackedVector2Array in kept:
			if Geometry2D.is_point_in_polygon(p, q):
				return false
		return true

	## draws it, and makes it firm
	func lay() -> void:
		var id: String = z.get("id")
		var mats: Object = z.get("mats")
		var s := (mats.call("mat", "land") as ShaderMaterial).duplicate() as ShaderMaterial
		var img := Image.create_from_data(PN, PN, false, Image.FORMAT_RGB8, paint)
		img.generate_mipmaps()
		s.set_shader_parameter("paint", ImageTexture.create_from_image(img))
		s.set_shader_parameter("paint_box", Vector3(c.x - PAINT, c.z - PAINT, 0.5 / PAINT))
		_sheet(s)
		_rings(s)
		var body := StaticBody3D.new()
		body.name = "Ground_" + id
		body.add_child(Land.sheet_shape(h, N, N, EACH))
		z.add_child(body)

	func _own(name: String, s: ShaderMaterial, v: PackedVector3Array, n: PackedVector3Array, t: PackedInt32Array, casts: bool) -> void:
		var col := PackedColorArray()
		var uv := PackedVector2Array()
		var u2 := PackedVector2Array()
		for i in v.size():
			var p := v[i]
			var r := Vector2(p.x, p.z).length()
			var d := Out._dress(c.x + p.x, c.y + p.y, c.z + p.z, n[i], 1.0)
			var w: Vector2 = d[1]
			w.x *= smoothstep(120.0, 190.0, r)      # (round the houses the fields are real ones)
			col.append(d[0])
			uv.append(w)
			u2.append(Vector2(1.0, 0.0))
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = col
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_TEX_UV2] = u2
		a[Mesh.ARRAY_INDEX] = t
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.name = name
		mi.mesh = mesh
		mi.material_override = s
		mi.layers = z.call("layers")
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(mi)

	func _sheet(s: ShaderMaterial) -> void:
		var xs := Out._lines(-EDGE - 4.0, EDGE + 4.0, 4.0, [[-152.0, 152.0, 2.0]], [])
		var n := xs.size()
		var y := PackedFloat32Array()
		var v := PackedVector3Array()
		for j in n:
			for i in n:
				var q := at(xs[i], xs[j]) if absf(xs[i]) < HALF and absf(xs[j]) < HALF else raw(xs[i], xs[j])
				y.append(q)
				v.append(Vector3(xs[i], q, xs[j]))
		var nr := PackedVector3Array()
		for j in n:
			for i in n:
				var a := maxi(0, i - 1)
				var b := mini(n - 1, i + 1)
				var e := maxi(0, j - 1)
				var f := mini(n - 1, j + 1)
				nr.append(Vector3(-(y[j * n + b] - y[j * n + a]) / (xs[b] - xs[a]), 1.0, -(y[f * n + i] - y[e * n + i]) / (xs[f] - xs[e])).normalized())
		var t := PackedInt32Array()
		for j in n - 1:
			for i in n - 1:
				if Vector2(xs[i] + xs[i + 1], xs[j] + xs[j + 1]).length() * 0.5 > EDGE + 2.0:
					continue
				var a := j * n + i
				if absf(y[a] - y[a + n + 1]) < absf(y[a + 1] - y[a + n]):
					t.append_array([a, a + 1, a + n + 1, a, a + n + 1, a + n])
				else:
					t.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
		_own("Ground", s, v, nr, t, true)

	## and out into the house's far picture
	func _rings(s: ShaderMaterial) -> void:
		var room := Out.room_of(c)
		var far := Vector2(c.x, c.z).length()
		var last := room + far * 0.027 + 40.0
		var rs := PackedFloat32Array([EDGE - 5.0])
		while rs[-1] < last:
			rs.append(rs[-1] * 1.04)
		var na := 240
		var v := PackedVector3Array()
		for j in rs.size():
			for i in na:
				var a := TAU * i / na
				var x := sin(a) * rs[j]
				var zz := -cos(a) * rs[j]
				var y: float = Land.ground(c.x + x, c.z + zz)
				if j == rs.size() - 1:
					y = Out.coarse(c.x + x, c.z + zz) - 1.4
				else:
					y = lerpf(y, Out.coarse(c.x + x, c.z + zz) + 0.3, smoothstep(0.55, 0.95, rs[j] / room)) - (0.5 if j == 0 else 0.0)
				v.append(Vector3(x, y - c.y, zz))
		var nr := PackedVector3Array()
		var m := rs.size()
		for j in m:
			for i in na:
				var du := v[j * na + (i + 1) % na] - v[j * na + (i + na - 1) % na]
				var dv := v[mini(m - 1, j + 1) * na + i] - v[maxi(0, j - 1) * na + i]
				var q := dv.cross(du).normalized()
				nr.append(q if q.y > 0.0 else -q)
		var t := PackedInt32Array()
		for j in m - 1:
			for i in na:
				var a := j * na + i
				var b := j * na + (i + 1) % na
				t.append_array([a, a + na, b, b, a + na, b + na])
		_own("Meadow", s, v, nr, t, false)


## o: "shape": what the hamlet has made of the valley's ground: (x, z, how high it lies there by itself) -> how high it is to lie
static func ground(z: Node3D, o := {}) -> Ground:
	Land.load_data()
	var g := Ground.new()
	g.z = z
	g.c = z.transform.origin
	g.shape = o.get("shape", Callable())
	g.h.resize(N * N)
	for j in N:
		for i in N:
			g.h[j * N + i] = g.raw(-HALF + EACH * i, -HALF + EACH * j)
	g.paint.resize(PN * PN * 3)
	z.set_meta("ground", g)
	return g


## the grass one walks through, out to `r`: less of it the further from the houses. o: "h" how high, "key" which, "thin" 0..1, "but" (x, z) -> true where there is none
static func meadow(g: Ground, k: Kit, r := 110.0, o := {}) -> int:
	var n := 0
	var m := int(r / 2.0)
	var but: Callable = o.get("but", Callable())
	var tall: float = o.get("h", 0.17)
	for j in range(-m, m + 1):
		for i in range(-m, m + 1):
			var x := 2.0 * i + 0.7 * (F.rnd(i * 71 + j, 11) - 0.5)
			var y := 2.0 * j + 0.7 * (F.rnd(i * 37 + j, 12) - 0.5)
			var d := Vector2(x, y).length()
			if d > r or F.rnd(i * 53 + j * 7, 13) > float(o.get("thin", 0.86)) * (1.0 - 0.55 * d / r):
				continue
			var q := g.painted(x, y)
			if maxf(q.x, maxf(q.y, q.z)) > 0.30 or not g.open_at(x, y) or (but.is_valid() and but.call(x, y)):
				continue
			var up := g.lean(x, y)
			if up.y < 0.90:
				continue
			var b := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, 1.3 * i + j)
			k.put(Flora.grass(k, posmod(i + 3 * j, 4), tall, 30, o.get("key", "l.grass"), 44.0), Transform3D(b, Vector3(x, g.at(x, y) - 0.01, y)))
			n += 1
	return n


# ------------------------------------------------------------------ where one comes in, and goes on from
## Four stones on a low wall of the house's granite, as they stand in the valley underfoot. az: which way they look. One arrives before them
static func waymark(z: Node3D, k: Kit, g: Ground, at: Vector2, az: float) -> void:
	var id := (z.get("id") as String).trim_prefix("h_")
	var host: Node = z.get("host")
	var fr := Transform3D(Basis(Vector3.UP, P.face(az)), Vector3(at.x, 0, at.y))      # (its +z: whoever reads it stands there)
	var half := 1.72
	var foot := PackedVector2Array()
	for q: Vector2 in [V(-half, -0.36), V(half, -0.36), V(half, 0.36), V(-half, 0.36)]:
		var w := fr * Vector3(q.x, 0, q.y)
		foot.append(V(w.x, w.z))
	var lie := g.under(foot)
	fr.origin.y = lie.y + 0.02
	k.push(fr)
	var deep := lie.y - lie.x + 0.4
	k.bx("w.block", -half, -deep, -0.30, half, 0.46, 0.30, 0.012, "b")
	k.bx("w.rim", -half - 0.05, 0.46, -0.35, half + 0.05, 0.58, 0.35, 0.02)
	k.sol_box(-half - 0.05, -deep, -0.35, half + 0.05, 0.58, 0.35)
	k.pop()
	var sh := Roads.Sheet.new()
	var to: Array = [""] + Valley.near_to(id).map(func(h: Dictionary) -> String: return h["id"])
	for j in to.size():
		var t: String = to[j]
		var x := (j - 1.5) * 0.86
		var h := Valley.hours(id, t)
		var s := fr * Transform3D(Basis(), Vector3(x, 0.58, 0))
		Roads.stone(k, sh, s, Roads.LANDS.find(t), t, roundi(h * 4.0), false)
		var said := Valley.said(h)
		var name: String = "Longsong" if t == "" else str(Valley.of(t)["name"])
		var b := AABB(s * Vector3(-0.17, 0, -0.17), Vector3.ZERO).expand(s * Vector3(0.17, 1.0, 0.17)).expand(s * Vector3(-0.17, 0, 0.17)).expand(s * Vector3(0.17, 0, -0.17))
		z.call("use", s * Vector3(0, 0.55, 0.1), "Take the road up to Longsong" if t == "" else "Take the road to " + name, func() -> void: host.call("travel", t),
			{"id": "road_" + (t if t != "" else "home"), "name": name if t == "" else str(Valley.of(t)["called"]), "sub": "%s on foot" % (said.left(1).to_upper() + said.substr(1)), "reach": 2.2,
			"toward": fr.basis.z, "box": [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z],
			"when": func() -> bool: return t == "" or (host.get("its_builders") as Dictionary).has("h_" + t)})
	var mi := MeshInstance3D.new()
	mi.name = "Waymark"
	mi.mesh = sh.mesh()
	mi.material_override = (z.get("mats") as Object).call("mat", "rd.land")
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	var stand := fr * Vector3(0, 0, 1.6)
	var into := V(0, 0) - V(stand.x, stand.z)      # (one arrives with one's back to it)
	z.set_meta("start", [Vector3(stand.x, g.at(stand.x, stand.z) + 0.06, stand.z), -rad_to_deg(atan2(into.x, -into.y))])
	g.keep(foot, 0.5)
