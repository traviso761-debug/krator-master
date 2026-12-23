extends RefCounted
## THE STAR FROM OUTSIDE (what one sees from the gate, the solars' windows, the last prow and the roof): the solid's three tiers, its
## prows, its spire and corner towers, the six ministries standing out of the cloud, the cloud. Drawn, not walked: single faces
## turned outward, so a room behind a lancet looks through them; they cast no shadow, the rooms have walls of their own for that.

const Kit := preload("res://sanctum/sn_kit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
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
		mats.call("add", q[0], {"mat": m, "gi": Color(0.7, 0.68, 0.64), "cast": false})
	var c := ShaderMaterial.new()
	c.shader = load("res://sanctum/shaders/sn_cloudsea.gdshader")
	mats.call("add", "cloudsea", {"mat": c, "gi": Color(0.85, 0.87, 0.9), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("no_gi", true)
	z.set("spec", {"title": "", "sky": true, "sun": true, "hour": 10.0, "exp": 1.0, "fog": 0.0})
	for i in 3:
		var t: Array = Plan.TIERS[i]
		var o := Plan.outline(i)
		_walls(k, "fac.star", "fac.prow", o, t[1], t[2], 20.0)
		# its cornice, its roof
		k.sweep("cream", o, PackedVector2Array([Vector2(0, -2.4), Vector2(0.7, -1.6), Vector2(0.7, -0.9), Vector2(1.5, -0.2), Vector2(1.5, 1.1), Vector2(-1.0, 1.1), Vector2(-1.0, 0.0)]), t[2], {"closed": true, "at": Vector2.ZERO, "flip": true})
		if i < 2:
			k.flat("ashd", o, float(t[2]) - 0.02)
	k.flat("ash", Plan.outline(0), 75.0, false)
	_roof(k)
	_star_tower(k, Vector2.ZERO, [[50.0, 42.0, 56.0, 0.0], [30.0, 20.0, 54.0, PI / 6.0]], 345.0, 46.0, 0.75, "fac.spire", 0.0)
	for j in 6:
		var a := PI / 6.0 + j * PI / 3.0
		var u := Vector2(cos(a), sin(a))
		_star_tower(k, u * (float(Plan.TIERS[2][0]) - 34.0), [[13.0, 8.0, 48.0, 0.0]], 345.0, 16.0, 0.75, "fac.min", a)
		var b := j * PI / 3.0
		_star_tower(k, Vector2(cos(b), sin(b)) * 340.0, [[52.0, 45.0, 70.0, 0.0], [40.0, 26.0, 90.0, 0.0]], 30.0, 34.0, 0.75, "fac.min", b)
	_sea(z)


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
					if not Geometry2D.is_polygon_clockwise(r) or true:
						k.flat("ash", r, 344.7)


## a tapering tower on a star's plan: tiers of [foot radius, head radius, height, turn], a stepped bronze roof, a gilt finial
static func _star_tower(k: Kit, c: Vector2, tiers: Array, y0: float, roof: float, q: float, key: String, turn: float) -> void:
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
