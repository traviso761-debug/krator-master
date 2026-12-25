extends RefCounted
## THE STAR FROM OUTSIDE (what one sees from the gate, the solars' windows, the last prow and the roof): the solid's three tiers, its
## prows, its spire and corner towers, the six ministries standing out of the cloud, the cloud. Drawn, not walked: single faces
## turned outward, so a room behind a lancet looks through them; they cast no shadow, the rooms have walls of their own for that.

const Kit := preload("res://sanctum/sn_kit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Roof := preload("res://sanctum/sn_z_roof.gd")
const KEYS := ["ash", "ashd", "cream", "brzb", "verd", "gilt", "scale", "brz"]
const SEA := 58.0


static func materials(mats: Object) -> void:
	for q: Array in [["fac.star", "f0ece4", 24.5, 5.5, 4.9, 0.06], ["fac.prow", "f4f0e8", 24.5, 0.0, 4.0, 0.0], ["fac.min", "d9d4c8", 24.5, 0.0, 4.2, 0.22], ["fac.spire", "f2eee4", 24.5, 3.0, 4.9, 0.08]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://sanctum/shaders/sn_facade.gdshader")
		m.set_shader_parameter("alb", mats.call("tex", "stone.marble.ashlar", "albedo"))
		m.set_shader_parameter("tint", mats.call("lin", q[1]))
		m.set_shader_parameter("bay", q[2])
		m.set_shader_parameter("win", q[3])
		m.set_shader_parameter("rib", q[4])
		m.set_shader_parameter("lit", q[5])
		m.set_shader_parameter("tall", 1.0 if q[0] in ["fac.min", "fac.spire"] else 0.0)
		mats.call("add", q[0], {"mat": m, "gi": Color(0.7, 0.68, 0.64), "cast": false})
	var c := ShaderMaterial.new()
	c.shader = load("res://sanctum/shaders/sn_cloudsea.gdshader")
	mats.call("add", "cloudsea", {"mat": c, "gi": Color(0.85, 0.87, 0.9), "cast": false})
	var gp := ShaderMaterial.new()
	gp.shader = load("res://sanctum/shaders/sn_plate.gdshader")
	gp.set_shader_parameter("alb", mats.call("tex", "metal.gilt.leaf", "albedo"))
	gp.set_shader_parameter("rgh", mats.call("tex", "metal.gilt.leaf", "roughness"))
	mats.call("add", "gold.plate", {"mat": gp, "gi": Color(0.62, 0.42, 0.14)})
	var rg := ShaderMaterial.new()
	rg.shader = load("res://sanctum/shaders/sn_ridge.gdshader")
	mats.call("add", "ridge", {"mat": rg, "gi": Color(0.4, 0.45, 0.5), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("no_gi", true)
	z.set("spec", {"title": "", "sky": true, "sun": true, "hour": 10.0, "exp": 1.0, "fog": 0.0})
	for i in 3:
		var t: Array = Plan.TIERS[i]
		var o := Plan.outline(i)
		_walls(k, "fac.star", "fac.prow", o, t[1], t[2], 20.0)
		# its cornice, its roof
		var rim := o if i < 2 else _round_the_garden(o)
		var before: Vector3 = (Plan.frames()["roof"] as Transform3D) * Vector3(0, 0, -150.0)      # (in the valley the belvedere looks down)
		k.sweep("cream", rim, PackedVector2Array([Vector2(0, -2.4), Vector2(0.7, -1.6), Vector2(0.7, -0.9), Vector2(1.5, -0.2), Vector2(1.5, 1.1), Vector2(-1.0, 1.1), Vector2(-1.0, 0.0)]), t[2], {"closed": i < 2, "caps": true, "at": (o[0] + o[1]) * 0.75 if i < 2 else Vector2(before.x, before.z)})      # (`at` lies outside: it stood inward, and from the road the terraces had no edge)
		if i < 2:
			k.band("ashd", o, Plan.outline(i + 1, -0.6), float(t[2]) - 0.02)      # (a ring, not a lid: the wells go down through all three)
	k.flat("ash", Plan.outline(0), 75.0, false)
	_roof(k)
	_star_tower(k, Vector2.ZERO, [[50.0, 42.0, 56.0, 0.0], [30.0, 20.0, 54.0, PI / 6.0]], 345.0, 46.0, 0.75, "fac.spire", 0.0, 4)
	# the stalk under it, flaring to carry it, and the podium's face either side of what the gate draws for itself
	for q: Array in [[66.7, 30.0, 66.7, 50.0], [66.7, 50.0, 80.0, 62.0], [80.0, 62.0, 112.0, 75.0]]:
		_skirt(k, "fac.min", q[0], q[1], q[2], q[3])
	for s: float in [-1.0, 1.0]:
		# (from where the Gate's last bay ends, behind its last buttress)
		k.quad("fac.min", Vector3(s * 156.0, 0, 346.41), Vector3(s * 200.0, 0, 346.41), Vector3(s * 200.0, 30.0, 346.41), Vector3(s * 156.0, 30.0, 346.41), Vector3.BACK)
	for j in 6:
		var a := PI / 6.0 + j * PI / 3.0
		var u := Vector2(cos(a), sin(a))
		# on each point: a gold face over its gate on the lower terrace, a pinnacle on the upper
		z.call("figure", "res://data/statues/eternian/et_head_colossus_crowned_gold_lod1.glb", Vector3(u.x * 252.0, 195.0 - 5.7, u.y * 252.0), PI * 0.5 - a, 21.7, {"body": "gold.plate", "foot": "cream"})
		if j != 4:      # (not on the north point: it would stand sixteen metres before the Hall of Last Light's one window, and between it and the noon)
			_star_tower(k, u * 235.0, [[5.5, 3.6, 24.0, 0.0]], 285.0, 10.0, 0.75, "fac.min", a)
		_star_tower(k, u * (float(Plan.TIERS[2][0]) - 34.0), [[13.0, 8.0, 48.0, 0.0]], 345.0, 16.0, 0.75, "fac.min", a, 3)
		var b := j * PI / 3.0
		_star_tower(k, Vector2(cos(b), sin(b)) * 340.0, [[52.0, 45.0, 70.0, 0.0], [40.0, 26.0, 90.0, 0.0]], 30.0, 34.0, 0.75, "fac.min", b)
	_sea(z)
	_ridges(z)


## the rim of the upper roof, broken where the Lantern's belvedere lies across the head of its valley: from behind the one end of that deck's
## parapet all the way round to the other. (Whole, it stood a metre high across the garden's floor, and people stood in it to the chest; every
## picture of the garden had been made without the tower, to save memory)
static func _round_the_garden(o: PackedVector2Array) -> PackedVector2Array:
	var f: Transform3D = Plan.frames()["roof"]
	var l: Array = Array(o).map(func(p: Vector2) -> Vector2:
		var q := f.affine_inverse() * Vector3(p.x, f.origin.y, p.y)
		return Vector2(q.x, q.z))
	var n := l.size()
	var out := PackedVector2Array()
	var cut := Roof.NZ - 1.4
	for j in n:      # the edge on which one comes out from under the deck
		var a: Vector2 = l[j]
		var b: Vector2 = l[(j + 1) % n]
		if a.y > cut and b.y < cut and absf(a.x) < 48.0:
			out.append(o[j].lerp(o[(j + 1) % n], (a.y - cut) / (a.y - b.y)))
			for q in range(1, n + 1):
				var c: Vector2 = l[(j + q) % n]
				var d: Vector2 = l[(j + q + 1) % n]
				out.append(o[(j + q) % n])
				if c.y < cut and d.y > cut and absf(d.x) < 48.0:
					out.append(o[(j + q) % n].lerp(o[(j + q + 1) % n], (c.y - cut) / (c.y - d.y)))
					return out
	push_error("the upper rim does not cross the belvedere")
	return o


## a tier's walls, an edge a quad (its u from its own left end), the short faces of the prows plain
static func _walls(k: Kit, key: String, plain: String, o: PackedVector2Array, y0: float, y1: float, short: float) -> void:
	for j in o.size():
		var a := o[j]
		var b := o[(j + 1) % o.size()]
		var m := (a + b) * 0.5
		var L := a.distance_to(b)
		var nrm := Vector2(b.y - a.y, a.x - b.x).normalized()
		if nrm.dot(m) < 0.0:
			nrm = -nrm
		var q := key if L > short else plain
		var u0 := -L * 0.5 + 12.25 if L > short else 0.0
		k.quad(q, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(nrm.x, 0, nrm.y), Vector2(u0, 0))


## a star's skirt between two heights: r the points, its valleys at 0.7 of them
static func _skirt(k: Kit, key: String, r0: float, y0: float, r1: float, y1: float) -> void:
	var P := func(r: float, i: int) -> Vector2:
		var a := PI / 6.0 + i * PI / 6.0
		return Vector2(cos(a), sin(a)) * r * (1.0 if i % 2 == 0 else 0.7)
	for i in 12:
		var a: Vector2 = P.call(r0, i)
		var b: Vector2 = P.call(r0, i + 1)
		var c: Vector2 = P.call(r1, i + 1)
		var d: Vector2 = P.call(r1, i)
		var n := Vector2(b.y - a.y, a.x - b.x).normalized()
		if n.dot(a + b) < 0.0:
			n = -n
		k.quad(key, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y1, c.y), Vector3(d.x, y1, d.y), Vector3(n.x, -0.3 if r1 > r0 else 0.0, n.y).normalized())


## the roof's deck, a hole at each well
static func _roof(k: Kit) -> void:
	var o := Plan.outline(2)
	for j in 6:
		var a := j * PI / 3.0
		var c := Plan.well_centre(j)
		var h := Plan.hexagon(28.0, 0.0, c)
		for s: float in [-1.0, 1.0]:
			var w := PackedVector2Array([Vector2.ZERO, Vector2(cos(a), sin(a)) * 400.0, Vector2(cos(a + s * PI / 6.0), sin(a + s * PI / 6.0)) * 462.0])
			for p: PackedVector2Array in Geometry2D.intersect_polygons(w, o):
				for r: PackedVector2Array in Geometry2D.clip_polygons(p, h):
					k.flat("ash", r, 344.7)


## a tapering tower on a star's plan: tiers of [foot radius, head radius, height, turn], a stepped bronze roof, a gilt finial
static func _star_tower(k: Kit, c: Vector2, tiers: Array, y0: float, roof: float, q: float, key: String, turn: float, ribs := 0) -> void:
	var y := y0
	var star := func(R: float, a0: float) -> PackedVector2Array:
		var p := PackedVector2Array()
		for i in 12:
			var r := R * (1.0 if i % 2 == 0 else q)
			p.append(c + Vector2(cos(a0 + i * PI / 6.0), sin(a0 + i * PI / 6.0)) * r)
		return p
	var R := 0.0
	var a0 := 0.0
	for t: Array in tiers:
		a0 = turn + float(t[3])
		var lo: PackedVector2Array = star.call(t[0], a0)
		var hi: PackedVector2Array = star.call(t[1], a0)
		for i in 12:
			var a := lo[i]
			var b := lo[(i + 1) % 12]
			var a2 := hi[i]
			var b2 := hi[(i + 1) % 12]
			var m := (a + b) * 0.5 - c
			var nn := Vector2(b.y - a.y, a.x - b.x).normalized()
			if nn.dot(m) < 0.0:
				nn = -nn
			k.quad(key, Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b2.x, y + float(t[2]), b2.y), Vector3(a2.x, y + float(t[2]), a2.y), Vector3(nn.x, 0.1, nn.y))
			if ribs > 0:
				var d3 := Vector3(b.x - a.x, 0, b.y - a.y).normalized()
				var o3 := Vector3(nn.x, 0, nn.y)
				for e in ribs + 1:
					var f := float(e) / ribs
					var hw: float = (0.75 if e in [0, ribs] else 0.42) * float(t[0]) / 40.0
					var dp := hw * 1.7
					var A := Vector3(lerpf(a.x, b.x, f), y, lerpf(a.y, b.y, f))
					var B := Vector3(lerpf(a2.x, b2.x, f), y + float(t[2]), lerpf(a2.y, b2.y, f))
					k.quad("cream", A - d3 * hw + o3 * dp, A + d3 * hw + o3 * dp, B + d3 * hw * 0.7 + o3 * dp * 0.7, B - d3 * hw * 0.7 + o3 * dp * 0.7, o3)
					for s: float in [-1.0, 1.0]:
						k.quad("cream", A + d3 * hw * s, A + d3 * hw * s + o3 * dp, B + d3 * hw * 0.7 * s + o3 * dp * 0.7, B + d3 * hw * 0.7 * s, d3 * s)
		for e in ribs:        # belts, a gold line under each
			var f := (e + 1.0) / (ribs + 1.0)
			var yb := y + float(t[2]) * f
			var rb: float = lerpf(float(t[0]), float(t[1]), f)
			k.prism("cream", star.call(rb + 1.1, a0), yb, yb + 0.9, {"bot": true})
			k.prism("gilt", star.call(rb + 1.15, a0), yb - 0.05, yb + 0.12, {"bot": true, "top": false})
		y += float(t[2])
		R = t[1]
		k.taper("cream", star.call(R + 0.8, a0), y - 1.6, star.call(R + 2.2, a0), y + 0.4, {"bot": true, "top": true})
	var n := 7
	for i in n:      # the roof: steps of green bronze, a gold lip on each
		var f0 := 1.0 - float(i) / n
		var h := roof / (n + 1.5)
		k.taper("verd", star.call(R * f0, a0), y + 0.4 + h * i, star.call(R * f0 * 0.90, a0), y + 0.4 + h * (i + 1), {"top": true})
		k.prism("gilt", star.call(R * f0 * 0.905 + 0.15, a0), y + 0.4 + h * (i + 1) - 0.3, y + 0.4 + h * (i + 1) + 0.05, {"bot": true})
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("gilt", PackedVector2Array([Vector2(R * 0.07, y + roof * 0.82), Vector2(R * 0.03, y + roof * 0.90), Vector2(R * 0.05, y + roof * 0.93), Vector2(0.0, y + roof * 1.06)]), 10)
	k.pop()


## the mountains, seeded by their place, in three planes that differ in kind, not only in tone: rocks that just break the cloud at four
## kilometres, a broken chain at seven, and at fourteen a few great massifs, one of them half as high again as all the others
static func _ridges(z: Node3D) -> void:
	var fn := FastNoiseLite.new()
	fn.seed = 409621
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX
	fn.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	fn.fractal_octaves = 6
	fn.fractal_gain = 0.46
	fn.domain_warp_enabled = true
	fn.domain_warp_amplitude = 420.0
	fn.domain_warp_frequency = 0.0007
	var lone := Vector2(cos(-2.02), sin(-2.02)) * 14200.0      # (the one that has a name: left of the noon sun, from the last parapet)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for q: Array in [[3300.0, 4900.0, 1000, 16, 250.0, 0.00105, 0.10], [6000.0, 8600.0, 1000, 18, 640.0, 0.00055, -0.02], [11200.0, 16800.0, 1000, 20, 1500.0, 0.00023, 0.06]]:
		fn.frequency = q[5]
		var n: int = q[2]
		var m: int = q[3]
		for j in m + 1:
			var r := lerpf(q[0], q[1], float(j) / m)
			for i in n:
				var a := TAU * i / n
				var x := cos(a) * r
				var y := sin(a) * r
				var e := sin(PI * float(j) / m)      # nothing at the ring's two edges
				# where there are any, and how high they are allowed: slowly, over a third of the horizon
				var gap := smoothstep(-0.25, 0.55, fn.get_noise_2d(x * 0.14 + 900.0, y * 0.14) + float(q[6]))
				var h := maxf(0.0, fn.get_noise_2d(x, y) * 0.5 + 0.5)
				var y1 := float(q[4]) * pow(h, 1.9) * e * lerpf(0.12, 1.9, gap)
				if float(q[4]) > 1000.0:
					var d := (Vector2(x, y) - lone).length()
					y1 += 2100.0 * pow(maxf(0.0, 1.0 - d / 4300.0), 1.55) * (0.72 + 0.42 * h)
				st.set_uv(Vector2(x, y) * 0.01)
				st.add_vertex(Vector3(x, SEA - 60.0 + y1, y))
		for j in m:
			for i in n:
				var a := base + j * n + i
				var b := base + j * n + (i + 1) % n
				for v: int in [a, b, a + n, b, b + n, a + n]:
					st.add_index(v)
		base += (m + 1) * n
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Ridges"
	mi.mesh = st.commit()
	mi.material_override = (z.get("mats") as Object).call("mat", "ridge")
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	z.set_meta("ridges", mi)


static func _sea(z: Node3D) -> void:
	var mats: Object = z.get("mats")
	var rs := [0.0, 40.0, 90.0, 150.0, 210.0, 270.0, 330.0, 400.0, 480.0, 570.0, 680.0, 820.0, 1000.0, 1250.0, 1600.0, 2100.0, 2800.0, 3800.0, 5200.0, 7400.0, 11000.0]
	var n := 96
	var v := PackedVector3Array()
	var nn := PackedVector3Array()
	var idx := PackedInt32Array()
	for r: float in rs:
		for i in n:
			var a := TAU * i / n
			v.append(Vector3(cos(a) * r, 0, sin(a) * r))
			nn.append(Vector3.UP)
	for j in rs.size() - 1:
		for i in n:
			var a := j * n + i
			var b := j * n + (i + 1) % n
			idx.append_array([a, b, a + n, b, b + n, a + n])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "CloudSea"
	mi.mesh = am
	mi.material_override = mats.call("mat", "cloudsea")
	mi.position = Vector3(0, SEA, 0)
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(Vector3(-11000, -40, -11000), Vector3(22000, 80, 22000))
	z.add_child(mi)
	z.set_meta("sea", mi)
