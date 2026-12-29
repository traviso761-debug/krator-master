extends RefCounted
## THE OUTSIDE: what one sees from the house under the open sky and by its windows, and what one sees of the house from the road. It is built like a zone (its frame is the house's
## own: x east, y up from the forecourt, z south) but nobody is ever in it: `front` is where one walks, the courts are their builders'. It is drawn whenever the zone one is in has
## the sky over it (longsong.gd, `_build_out`), and has the render layer 0 for itself.
##
##   the land      ls_land.gd's ground, near by as a fine sheet, and from three hundred metres out to forty kilometres in rings that grow with their distance
##   the water     the mere before the gate, the river, the becks and tarns of the valley
##   the house     every volume of ls_plan.gd as one sees it from outside
##   the ward      the town between the mere and the rock
##   the hamlets   far off: white, small, each with its landmark

const Kit := preload("res://sanctum/sn_kit.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Land := preload("res://longsong/ls_land.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const House := preload("res://longsong/ls_house.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const Marks := preload("res://longsong/ls_marks.gd")

const R0 := 300.0                 # where the fine sheet ends and the rings begin
const NEAR_HOLES := Land.LAID + [Land.CLOSE]      # what `front` lays itself, and what is cut finer


static func materials(m: RefCounted) -> void:
	F.materials(m)
	land_materials(m)
	Marks.far_materials(m)


## (the ground and its water: `front` and the ward draw with them too, and in a run without the outside they have to ask for them themselves)
static func land_materials(m: RefCounted) -> void:
	if (m.get("added") as Dictionary).has("land"):
		for q: String in ["land", "mere", "river"]:
			LsMats.again(m, q)
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_land.gdshader")
	for q: Array in [["grass", "ground.grass.lush"], ["turf", "ground.turf.native"], ["bare", "ground.gravel019"], ["rock", "rock.granite.tor"], ["wide", "rock.gneiss.banded"]]:
		s.set_shader_parameter(str(q[0]) + "_a", m.call("tex", q[1], "albedo"))
		s.set_shader_parameter(str(q[0]) + "_n", m.call("tex", q[1], "normal"))
	s.set_shader_parameter("snow_a", m.call("tex", "ground.snow.drift", "albedo"))
	m.call("add", "land", {"mat": s, "gi": Color(0.16, 0.17, 0.09), "lit": 1.0, "cast": true})
	var w := ShaderMaterial.new()
	w.shader = load("res://longsong/shaders/ls_mirror.gdshader")
	w.set_shader_parameter("shallow", 1.0)
	m.call("add", "mere", {"mat": w, "gi": Color(0.02, 0.03, 0.03), "lit": 1.0, "cast": false})
	var r := w.duplicate() as ShaderMaterial
	r.set_shader_parameter("shallow", 0.0)
	r.set_shader_parameter("rough", 0.16)
	r.set_shader_parameter("wave", 0.075)
	r.set_shader_parameter("deep", Vector3(0.030, 0.062, 0.058))
	m.call("add", "river", {"mat": r, "gi": Color(0.02, 0.03, 0.03), "lit": 1.0, "cast": false})


static func build(z: Node3D) -> void:
	if not Land.load_data():
		return
	near(z)
	close(z)
	far(z)
	water(z)
	House.build(z, z.get("k"))
	hamlets(z)
	(z.get("host") as Node).call("with_day", "o.pane", "energy", 0.0, 1.15)      # by day a window is a dark place in a wall


static func places() -> Array:
	return []


static func stores() -> Array:
	return []


# ------------------------------------------------------------------ the land
static func _mesh(z: Node3D, name: String, key: String, v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, uv: PackedVector2Array, t: PackedInt32Array, casts := false) -> MeshInstance3D:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	if not c.is_empty():
		a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = t
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = mesh
	mi.material_override = (z.get("mats") as Object).call("mat", key)
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(mi)
	return mi


## lines of a grid: `step` apart from `a` to `b`, finer where `fine` says so ([from, to, step]), and on every one of `also`
static func _lines(a: float, b: float, step: float, fine: Array, also: Array) -> PackedFloat32Array:
	var l: Array[float] = []
	var x := a
	while x < b - 0.01:
		l.append(x)
		var s := step
		for f: Array in fine:
			if x >= float(f[0]) - 0.01 and x < float(f[1]) - 0.01:
				s = minf(s, f[2])
		x += s
	l.append(b)
	for e: float in also:
		l.append(e)
	l.sort()
	var out := PackedFloat32Array()
	for e: float in l:
		if out.is_empty() or e - out[-1] > 0.35:
			out.append(e)
		elif also.has(e):
			out[-1] = e
	return out


## what grows, what is bare, what is wet at a place (COLOR and UV of ls_land.gdshader)
static func _dress(x: float, y: float, zz: float, n: Vector3, open: float) -> Array:
	var r := Vector2(x, zz).length()
	var bare := 0.0
	var wet := 0.0
	var grows := 1.0
	var tilled := 0.0
	var alt := y + Land.SEA
	if r < 800.0:
		var m := Land.mere(x, zz)
		if m.y > 0.0:
			var d := absf(m.x) - m.y
			wet = 1.0 - smoothstep(0.6, 7.0, d)
			bare = 0.75 * (1.0 - smoothstep(1.0, 4.5, d))
		var top := Land.back(x)      # (on the rock itself only what finds a crack)
		var on := smoothstep(1.5, 9.0, y - Land.plain(x, zz)) if top > 0.5 and zz > -30.0 else 0.0
		grows = 1.0 - 0.86 * on
		bare = maxf(bare, 0.30 * on)
		if zz < -247.0 and absf(x) < 30.0:
			bare = maxf(bare, 1.0 - smoothstep(3.6, 5.0, absf(x - road_x(zz))))
	else:
		grows = 1.0 - smoothstep(3300.0, 4100.0, alt)
	if zz < -247.0 and zz > -2400.0 and (zz > -768.0 or zz < -930.0):
		var way := absf(x - road_x(zz))
		bare = maxf(bare, 0.9 * (1.0 - smoothstep(3.4, 5.4 + 0.002 * r, way)))
	for h: Dictionary in Valley.HAMLETS:
		var d := Vector2(x - float(h["at"][0]), zz - float(h["at"][1])).length()
		if d < 1500.0:
			tilled = maxf(tilled, smoothstep(1250.0, 420.0, d) * smoothstep(0.985, 0.996, n.y))
	var snow := smoothstep(3150.0, 3950.0, alt + 420.0 * n.z)      # (the side the sun does not see keeps it longer: here that is the south)
	return [Color(clampf(bare, 0.0, 1.0), snow, grows, open), Vector2(tilled * (1.0 - bare) * (1.0 - wet), wet)]


## the road from the Nine Chains to the house's own bridge, and from Jang on into the north
static func road_x(z: float) -> float:
	if z > -752.0:
		var u := clampf((-250.0 - z) / 502.0, 0.0, 1.0)
		return (46.0 + 15.0 * sin(3.0 * PI * u)) * pow(sin(PI * u), 2.0)
	var t := clampf((-1130.0 - z) / 900.0, 0.0, 3.0)
	return 150.0 * t * t * (1.0 if t < 1.0 else 1.0 / t) + 34.0 * sin(t * 5.2) * smoothstep(0.05, 0.4, t)


static func near(z: Node3D) -> void:
	var xs := _lines(-R0 - 6.0, R0 + 6.0, 4.0, [[-236.0, 236.0, 2.0]], [-92.0, -84.0, -62.0, -44.0, -40.0, -14.0, 14.0, 40.0, 62.0, 84.0])
	var zs := _lines(-R0 - 6.0, R0 + 6.0, 4.0, [[-304.0, -186.0, 2.0], [-30.0, 150.0, 1.6]], [-200.0, -176.0, -62.0, -30.0, -14.0, 14.0])
	var nx := xs.size()
	var nz := zs.size()
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		for i in nx:
			h[j * nx + i] = Land.ground(xs[i], zs[j])
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	v.resize(nx * nz)
	n.resize(nx * nz)
	c.resize(nx * nz)
	uv.resize(nx * nz)
	for j in nz:
		for i in nx:
			var q := j * nx + i
			var a := maxi(0, i - 1)
			var b := mini(nx - 1, i + 1)
			var e := maxi(0, j - 1)
			var f := mini(nz - 1, j + 1)
			var y := h[q]
			v[q] = Vector3(xs[i], y, zs[j])
			n[q] = Vector3(-(h[j * nx + b] - h[j * nx + a]) / (xs[b] - xs[a]), 1.0, -(h[f * nx + i] - h[e * nx + i]) / (zs[f] - zs[e])).normalized()
			var m := (h[j * nx + maxi(0, i - 3)] + h[j * nx + mini(nx - 1, i + 3)] + h[maxi(0, j - 3) * nx + i] + h[mini(nz - 1, j + 3) * nx + i]) * 0.25
			var d := _dress(xs[i], y, zs[j], n[q], clampf(1.0 - 0.13 * (m - y), 0.35, 1.0))
			c[q] = d[0]
			uv[q] = d[1]
	var t := PackedInt32Array()
	for j in nz - 1:
		for i in nx - 1:
			var x := 0.5 * (xs[i] + xs[i + 1])
			var zz := 0.5 * (zs[j] + zs[j + 1])
			if x * x + zz * zz > (R0 + 3.0) * (R0 + 3.0):
				continue
			var hole := false
			for q: Array in NEAR_HOLES:
				hole = hole or (x > float(q[0]) and x < float(q[2]) and zz > float(q[1]) and zz < float(q[3]))
			if hole:
				continue
			var a := j * nx + i
			# (cut along the shorter way over a step, or a cliff is a saw)
			if absf(h[a] - h[a + nx + 1]) < absf(h[a + 1] - h[a + nx]):
				t.append_array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx])
			else:
				t.append_array([a, a + 1, a + nx, a + 1, a + nx + 1, a + nx])
	_mesh(z, "Hill", "land", v, n, c, uv, t, true)


## about the place where the roads begin, twice to a metre, with a round hole in it (ls_roads.gd lies in that)
static func close(z: Node3D) -> void:
	var b: Array = Land.CLOSE
	var e := 0.5
	var nx := int((float(b[2]) - float(b[0])) / e) + 1
	var nz := int((float(b[3]) - float(b[1])) / e) + 1
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var edge := Land.ROADR - 0.03
	for j in nz:
		for i in nx:
			var x := float(b[0]) + e * i
			var zz := float(b[1]) + e * j
			var y: float
			if i == 0 or i == nx - 1 or j == 0 or j == nz - 1:      # (its rim lies on the edges of the sheet round it, whose corners are two metres apart)
				var x0 := floorf(x / 2.0) * 2.0
				var z0 := floorf(zz / 2.0) * 2.0
				y = lerpf(Land.ground(x0, zz), Land.ground(x0 + 2.0, zz), (x - x0) * 0.5) if j == 0 or j == nz - 1 else lerpf(Land.ground(x, z0), Land.ground(x, z0 + 2.0), (zz - z0) * 0.5)
			else:
				y = Land.ground(x, zz)
			var q := Vector2(x - Land.ROADS.x, zz - Land.ROADS.z)
			if absf(q.length() - edge) < 0.36:
				q = q.normalized() * edge
				x = Land.ROADS.x + q.x
				zz = Land.ROADS.z + q.y
				if Land.on_stair(x, zz).x < 0.0 or absf(Land.on_stair(x, zz).y) > 1.80:
					y = Land.ROADS.y + 0.44
			var at := Vector3(x, y, zz)
			var nn := Vector3(Land.ground(x - 0.6, zz) - Land.ground(x + 0.6, zz), 1.2, Land.ground(x, zz - 0.6) - Land.ground(x, zz + 0.6)).normalized()
			if q.length() < Land.ROADR + 0.9:
				nn = Vector3.UP
			var d := _dress(x, y, zz, nn, 0.96)
			v.append(at)
			n.append(nn)
			c.append(d[0])
			uv.append(d[1])
	var t := PackedInt32Array()
	for j in nz - 1:
		for i in nx - 1:
			var a := j * nx + i
			var m := (v[a] + v[a + 1] + v[a + nx] + v[a + nx + 1]) * 0.25
			if Vector2(m.x - Land.ROADS.x, m.z - Land.ROADS.z).length() < edge - 0.05:
				continue
			if absf(v[a].y - v[a + nx + 1].y) < absf(v[a + 1].y - v[a + nx].y):
				t.append_array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx])
			else:
				t.append_array([a, a + 1, a + nx, a + 1, a + nx + 1, a + nx])
	_mesh(z, "Close", "land", v, n, c, uv, t, true)


const ROUNDS := 720               # the rings of the far sheet, so many corners each
static var _rs := PackedFloat32Array()
static func rings() -> PackedFloat32Array:
	if _rs.is_empty():
		_rs.append(R0 - 5.0)
		while _rs[-1] < 39000.0:
			_rs.append(_rs[-1] * (1.026 if _rs[-1] < 9000.0 else 1.020))
	return _rs


## how high the far sheet itself lies at a place (its corners are far apart, and between them it is flat): a hamlet's own ground runs out into it (ls_vale.gd)
static func coarse(x: float, z: float) -> float:
	var rs := rings()
	var r := Vector2(x, z).length()
	if r <= rs[0]:
		return Land.ground(x, z)
	var j := clampi(rs.bsearch(r) - 1, 0, rs.size() - 2)
	var i := floori(fposmod(atan2(x, -z), TAU) / TAU * ROUNDS)
	var q: Array[Vector3] = []
	for c: Array in [[j, i], [j + 1, i], [j, i + 1], [j + 1, i + 1]]:
		var a: float = TAU * (int(c[1]) % ROUNDS) / ROUNDS
		q.append(_corner(rs[c[0]], a, int(c[0]) == 0))
	for t: Array in [[q[0], q[1], q[2]], [q[2], q[1], q[3]]]:
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var d: Vector3 = t[2]
		var k := (b.x - a.x) * (d.z - a.z) - (d.x - a.x) * (b.z - a.z)
		var u := ((x - a.x) * (d.z - a.z) - (d.x - a.x) * (z - a.z)) / k
		var w := ((b.x - a.x) * (z - a.z) - (x - a.x) * (b.z - a.z)) / k
		if u >= -0.002 and w >= -0.002 and u + w <= 1.002:
			return a.y + (b.y - a.y) * u + (d.y - a.y) * w
	return (q[0].y + q[3].y) * 0.5


static var _corners := {}
static func _corner(r: float, a: float, first: bool) -> Vector3:
	var k := Vector2(r, a)
	if not _corners.has(k):
		var x := sin(a) * r
		var z := -cos(a) * r
		_corners[k] = Vector3(x, Land.ground(x, z) - (0.5 if first else 0.0), z)
	return _corners[k]


## the far sheet sinks where a hamlet has its own ground (at: its middle; INF: nowhere)
static func make_room(z: Node3D, at: Vector3) -> void:
	var m := (z.get("mats") as RefCounted).call("mat", "land") as ShaderMaterial
	if m != null:
		m.set_shader_parameter("room", Vector3(at.x, at.z, room_of(at)) if at != Vector3.INF else Vector3(0.0, 0.0, -1.0))
	for h: Dictionary in Valley.HAMLETS:
		var q := z.get_node_or_null("Far_" + str(h["id"])) as Node3D
		if q != null:
			q.visible = Valley.at(h["id"]).distance_to(at) > 1.0 if at != Vector3.INF else true


static func room_of(at: Vector3) -> float:
	return clampf(Vector2(at.x, at.z).length() * 0.5, 600.0, 1000.0)


static func far(z: Node3D) -> void:
	var rs := rings()
	var na := ROUNDS
	var nr := rs.size()
	var h := PackedFloat32Array()
	h.resize(na * nr)
	var v := PackedVector3Array()
	v.resize(na * nr)
	for j in nr:
		for i in na:
			var a := TAU * i / na
			var x := sin(a) * rs[j]
			var zz := -cos(a) * rs[j]
			var y := Land.ground(x, zz) - (0.5 if j == 0 else 0.0)
			h[j * na + i] = y
			v[j * na + i] = Vector3(x, y, zz)
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	n.resize(na * nr)
	c.resize(na * nr)
	uv.resize(na * nr)
	for j in nr:
		for i in na:
			var q := j * na + i
			var du := v[j * na + (i + 1) % na] - v[j * na + (i + na - 1) % na]
			var dv := v[mini(nr - 1, j + 1) * na + i] - v[maxi(0, j - 1) * na + i]
			var nn := dv.cross(du).normalized()
			if nn.y < 0.0:
				nn = -nn
			n[q] = nn
			var m := (h[j * na + (i + 3) % na] + h[j * na + (i + na - 3) % na] + h[mini(nr - 1, j + 2) * na + i] + h[maxi(0, j - 2) * na + i]) * 0.25
			var d := _dress(v[q].x, h[q], v[q].z, nn, clampf(1.0 - 3.2 * (m - h[q]) / rs[j] * 4.0, 0.45, 1.0))
			c[q] = d[0]
			uv[q] = d[1]
	var t := PackedInt32Array()
	for j in nr - 1:
		for i in na:
			var a := j * na + i
			var b := j * na + (i + 1) % na
			t.append_array([a, a + na, b, b, a + na, b + na])
	_mesh(z, "Valley", "land", v, n, c, uv, t)


# ------------------------------------------------------------------ the hamlets, from far off
## white, small, a light in a window, and what each is known by. Where its houses stand its own builder says (ls_h_<id>.gd, `far()`: {"lots": [[x, z, azimuth, broad, deep, high], ...],
## "mark": [x, z, azimuth]}, in its own metres); one that has none yet gets as many as it has homes, round about
static func hamlets(z: Node3D) -> void:
	for h: Dictionary in Valley.HAMLETS:
		var id: String = h["id"]
		var c := Valley.at(id)
		var say := {}
		var path := "res://longsong/ls_h_%s.gd" % id
		if ResourceLoader.exists(path):
			var b := load(path) as GDScript
			if b != null and b.has_method("far"):
				say = b.call("far")
		var lots: Array = say.get("lots", [])
		if lots.is_empty():
			for j in int(h["homes"]):
				var a := j * 2.39996 + float(h["sign"])
				var r := 26.0 + 13.5 * sqrt(float(j))
				lots.append([sin(a) * r, -cos(a) * r, rad_to_deg(a) + 180.0 + 40.0 * (F.rnd(j, 91) - 0.5), 8.0 + 4.0 * F.rnd(j, 92), 6.5 + 2.0 * F.rnd(j, 93), 5.2 + 2.6 * F.rnd(j, 94)])
		var k := Kit.new()
		for j in lots.size():
			var q: Array = lots[j]
			var y := Land.ground(c.x + float(q[0]), c.z + float(q[1])) - c.y
			k.push(Transform3D(Basis(Vector3.UP, P.face(q[2])), Vector3(q[0], y, q[1])))
			_far_house(k, q[3], q[4], q[5], j)
			k.pop()
		var s: Array = say.get("mark", {"jang": [0.0, 113.0, 0.0]}.get(id, [0.0, 0.0, rad_to_deg(atan2(-c.x, c.z)) if id != "jang" else 0.0]))
		k.push(Transform3D(Basis(Vector3.UP, P.face(s[2])), Vector3(s[0], Land.ground(c.x + float(s[0]), c.z + float(s[1])) - c.y if id != "jang" else 0.0, s[1])))
		Marks.mark(k, id, Marks.FAR)
		k.pop()
		var n: Node3D = z.call("mover", "Far_" + id, k, Transform3D(Basis(), c))
		for m: Node in n.get_children():
			if m is GeometryInstance3D:
				(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _far_house(k: Kit, w: float, d: float, h: float, j: int) -> void:
	var a := w * 0.5
	var b := d * 0.5
	k.taper("o.lime", F.box(-a, -b, a, b), -3.0, F.box(-a * 0.95, -b * 0.95, a * 0.95, b * 0.95), h, {"top": false})
	k.bx("o.brush", -a * 0.96, h, -b * 0.96, a * 0.96, h + 0.7, b * 0.96, 0.0, "b")
	for e in 3:
		if F.rnd(j * 3 + e, 95) < 0.7:
			var x := (e - 1) * a * 0.56
			k.quad("o.pane", Vector3(x - 0.5, h * 0.55, b * 0.985), Vector3(x + 0.5, h * 0.55, b * 0.985), Vector3(x + 0.5, h * 0.55 + 1.3, b * 0.975), Vector3(x - 0.5, h * 0.55 + 1.3, b * 0.975), Vector3.BACK)


# ------------------------------------------------------------------ the water
static func water(z: Node3D) -> void:
	# the mere: across it from bank to bank, all along its bend
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var t := PackedInt32Array()
	var az := -66.0
	while az <= 82.0:
		var a := deg_to_rad(az)
		var sa := sin(a) / 345.0
		var ca := cos(a) / 266.0
		var r := 1.0 / sqrt(sa * sa + ca * ca)
		var d := Vector2(sin(a), -cos(a))
		var p := Land.MC + d * r
		var w := maxf(0.0, Land.mere(p.x, p.y).y * 1.25) + 3.0
		for e: float in [-w, 0.0, w]:
			var q := Land.MC + d * (r + e)
			v.append(Vector3(q.x, Land.MERE, q.y))
			n.append(Vector3.UP)
			uv.append(Vector2(e / w, az))
		var m := v.size()
		if m >= 6:
			for s in 2:
				t.append_array([m - 6 + s, m - 6 + s + 1, m - 3 + s, m - 6 + s + 1, m - 3 + s + 1, m - 3 + s])
		az += 1.5
	_mesh(z, "Mere", "mere", v, n, PackedColorArray(), uv, _up(v, t))
	# the river and its becks
	for s: Dictionary in Land.meta.get("streams_lines", []):
		_ribbon(z, s)
	for l: Dictionary in Land.meta.get("lakes", []):
		if str(l["id"]) == "ov.tarn.13":      # (that one was the mere, before the house stood behind it)
			continue
		var b: Array = l["box"]
		var y := float(l["level"]) - Land.SEA
		var q := PackedVector3Array([Vector3(b[0], y, b[1]), Vector3(b[2], y, b[1]), Vector3(b[2], y, b[3]), Vector3(b[0], y, b[3])])
		_mesh(z, "Tarn", "river", q, PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP]), PackedColorArray(), PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), _up(q, PackedInt32Array([0, 1, 2, 0, 2, 3])))


## (every triangle turned so that its face is seen from above)
static func _up(v: PackedVector3Array, t: PackedInt32Array) -> PackedInt32Array:
	for j in range(0, t.size(), 3):
		if (v[t[j + 1]] - v[t[j]]).cross(v[t[j + 2]] - v[t[j]]).y > 0.0:
			var e := t[j + 1]
			t[j + 1] = t[j + 2]
			t[j + 2] = e
	return t


static func _ribbon(z: Node3D, s: Dictionary) -> void:
	var pts: Array = s["pts"]
	var w := float(s["w"]) * 0.5
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var t := PackedInt32Array()
	var along := 0.0
	var last := Vector3.INF
	var on := false
	for j in pts.size():
		var p := Vector3(pts[j][0], float(pts[j][2]) - Land.SEA, pts[j][1])
		var r := Vector2(p.x, p.z).length()
		if r > (26000.0 if w > 20.0 else 6500.0) or (last != Vector3.INF and p.distance_to(last) < clampf(r * 0.02, 8.0, 160.0)):
			if r > 26000.0:
				on = false
				last = Vector3.INF
			continue
		var q := Vector3(pts[mini(j + 1, pts.size() - 1)][0], 0, pts[mini(j + 1, pts.size() - 1)][1]) - Vector3(pts[maxi(j - 1, 0)][0], 0, pts[maxi(j - 1, 0)][1])
		if q.length() < 0.1:
			continue
		var side := Vector3(-q.z, 0, q.x).normalized() * w
		along += p.distance_to(last) if on else 0.0
		for e: float in [-1.0, 1.0]:
			v.append(p + side * e + Vector3(0, 0.12, 0))
			n.append(Vector3.UP)
			uv.append(Vector2(e, along))
		var m := v.size()
		if on:
			t.append_array([m - 4, m - 3, m - 2, m - 3, m - 1, m - 2])
		on = true
		last = p
	if t.size() > 0:
		_mesh(z, "River" if w > 20.0 else "Beck", "river", v, n, PackedColorArray(), uv, _up(v, t))
