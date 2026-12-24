extends RefCounted
## THE WINTER GARDEN (2026-12-24): under one leaf, after rain. Its glass roof is a leaf twenty-four metres long with the light coming through it, its beams are that
## leaf's veins, cased in copper that has gone green, and it is held up at one end by its own stalk. So whoever walks in here is as big as an ant: the clover comes to
## one's hip, daisies stand overhead like parasols and are the lamps in the evening, and the dandelions' clocks are as wide as an umbrella. All that is made, of
## enamelled copper and silver wire; the real clover grows between it, and one has to bend down for that. A silver trail leads from both the consorts' doors to a snail,
## which has looked round and gone in; the seat is where its face would be. The caterpillar, eight metres of green velvet round a toadstool, has eaten three holes in the
## roof, and through those the sun comes in as it is; it sleeps, and has somebody's face *(p)*.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const SnFace := preload("res://sanctum/sn_face.gd")
const DAY := Color(0.90, 0.955, 1.0)
const WARM := Color(1.0, 0.80, 0.54)
const EVE := {"role": "eve", "by": 0.0}
const X0 := -21.0
const X1 := 3.0
const Z0 := -46.0
const Z1 := -26.0
const ZM := -36.0
const BITES := [[6.4, 5.4, 0.95], [8.4, 5.0, 0.62], [15.2, 14.2, 0.80]]      # (tools/art.js gl_leaf: metres from its north-western corner, and how wide)
const PUDDLE := Vector2(-16.6, -36.2)
const SNAIL := Vector2(-17.9, -30.2)
const TURN := 0.90
const TABLE := Vector2(-8.4, -39.6)
const SWING := Vector2(-2.7, -42.4)
const BIRDS := Vector2(-0.1, -31.5)
const FOOT := Vector2(1.55, -36.0)      # of the stalk
const GREEN := ["gz.#2f7a3a", "gz.#4f9a3c", "gz.#7ab648", "gz.#256a48", "gz.#8fc04c", "gz.#1f5c3c"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the leaf: how wide it is, u from its stalk (0) to its tip (1); its veins j 0..9, s the side, t from the midrib to the margin (as tools/art.js draws them)
static func half(u: float) -> float:
	return 9.85 * pow(maxf(0.0, sin(PI * clampf(0.93 * u + 0.05, 0.0, 1.0))), 0.55)


static func vein(j: int, s: float, t: float) -> Vector2:
	var u := 0.07 + 0.088 * j + 0.145 * pow(t, 1.25)
	return v2(X0 + 24.0 * (1.0 - u), ZM + s * half(u) * t)


## how high it hangs (the roof outside takes the same: cd_shell_harem.gd)
static func roof(x: float, z: float) -> float:
	var u := 1.0 - (x - X0) / 24.0
	var v := clampf(absf(z - ZM) / 10.0, 0.0, 1.0)
	return 10.30 - 1.55 * pow(v, 1.7) - 1.30 * smoothstep(0.70, 1.0, u) - 0.35 * smoothstep(0.16, 0.0, u)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_walls(z, k)
	leaf(k, "gl.leaf", false)
	_veins(k)
	_drops(z, k)
	var ways := _ways(k)
	_puddle(z, k)
	_snail(z, k)
	_caterpillar(z, k)
	_chrysalis(z, k)
	_ladybirds(z, k)
	_dragonfly(z, k)
	_web(z, k)
	_planting(z, k, ways)
	z.probe(Vector3(-9.0, 4.6, ZM), Vector3(24.2, 11.0, 20.2), {"interior": true, "box": true, "off": Vector3(1.0, -2.4, 2.0)})
	z.area(Vector3(-9.0, 8.7, ZM), Vector3.DOWN, 20.0, 15.0, Color(0.74, 1.0, 0.46), 0.26, 14.0, {"role": "day", "gi": 1.4, "fog": 0.5})
	z.glass_sun("Leaf", Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0)), Vector3(-9.0, 9.6, ZM)), 24.0, 20.0, "gl_leaf", 70.0, Vector3(X0, 0, Z0), Vector3(X1, 9.4, Z1),
		{"k": 0.0005, "flip": false, "flip_y": true, "mean": Color(0.66, 1.0, 0.34), "back_r": 14.0})
	var holes: Array = []
	for q: Array in BITES:
		var p := v2(X0 + float(q[0]), Z0 + float(q[1]))
		holes.append([Vector3(p.x, roof(p.x, p.y) - 0.05, p.y), Vector3.DOWN, float(q[2]) * 0.92, Color(1.0, 0.97, 0.90)])
	z.stars("Bites", holes, {"mid": v2(-9.0, ZM), "floor": 0.02, "ap": 12.0, "top": 10.0, "half": v2(11.95, 9.95)}, {"air": 0.16, "spot": 1.5, "breath": 0.06, "kind": 2})
	z.thing({"id": "harem.winter.leaf", "p": Vector3(-9.0, 8.0, ZM), "kind": "look", "reach": 11.0})
	z.thing({"id": "harem.winter.bites", "p": Vector3(-13.6, 8.0, -40.8), "kind": "look", "reach": 10.0})


# ------------------------------------------------------------------ the walls: a meadow, from among its stalks
static func _walls(z: Node3D, k: Cd) -> void:
	var r := Rooms.rec(z, "harem.winter")
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	k.flat("moss", P, 0.0, true)
	Rooms.shade_top(z, P, 10.9)
	var deep := "ta.#1d4a30"
	var st := {"door": {"h": {"head": "persian", "orders": [[0.13, -0.06, "gz.#4f9a3c"], [0.04, 0.0, "gilt"]], "rev": "pt.#2c5a34"}}}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741
	for j in 4:
		var a: Vector2 = P[j]
		var b: Vector2 = P[(j + 1) % 4]
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, r["c"], 0.0)
		var ops: Array = Rooms.doors(r, a, b, st)
		var at := func(x: float, zz: float) -> float: return (fr.affine_inverse() * Vector3(x, 0.0, zz)).x
		var tall := {"y": 0.55, "w": 1.5, "h": 6.0, "head": "persian", "orders": [[0.10, -0.05, "gz.#2f7a3a"]], "rev": "pt.#2c5a34", "deep": 0.62, "open": true, "sill": "cu.gy"}
		if j == 0:
			for x: float in [-18.2, -13.9, -9.4, -4.9, -0.4]:
				ops.append(tall.merged({"s": at.call(x, Z0), "lamp": [DAY, 0.70, 10.0, 0.5]}))
		elif j == 1:
			for zz: float in [-43.2, -40.2, -31.9, -29.0]:
				ops.append(tall.merged({"s": at.call(X1, zz), "w": 1.2, "h": 5.4, "lamp": [DAY, 0.45, 8.0, 0.4]}, true))
		elif j == 2:      # where the consorts sit and look in
			for q: Array in [[-9.5, 1.9], [-3.7, 1.9], [2.5, 0.72]]:
				ops.append({"s": at.call(q[0], Z1), "y": 0.46, "w": q[1], "h": 2.6, "head": "trap", "orders": [[0.12, -0.05, "gz.#4f9a3c"], [0.03, 0.0, "gilt"]], "rev": "pt.#5f9440", "deep": 0.70, "open": true, "sill": "maho"})
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
		k.push(fr)
		k.skin(deep, 0.0, L, 0.0, 7.4, holes)
		var top := PackedVector2Array([v2(0.0, 7.4)])
		for i in 25:
			var s := L * i / 24.0
			var w := fr * Vector3(s, 0.0, 0.0)
			top.append(v2(s, roof(w.x, w.z) + 0.05))
		top.append(v2(L, 7.4))
		k.plate(deep, top, 0.0)
		for op: Dictionary in ops:
			k.opening(op)
			if op.has("lamp"):
				Rooms._window(z, fr, op)
		k.walls_solid(L, 0.0, 8.0, ops, 0.5)
		blades(k, L, ops, func(s: float) -> float: return roof((fr * Vector3(s, 0, 0)).x, (fr * Vector3(s, 0, 0)).z) - 0.5, rng, 0.23, 0.0 if j == 2 else 0.34)
		k.pop()
		Rooms._shade(z, L, 9.4, fr, ops)


## grass in relief on a wall L long, in the wall's own frame: blade by blade, `gap` apart, no higher than `top(s)`; it keeps clear of the ways out, and of the windows
## all but `share` of it
static func blades(k: Cd, L: float, ops: Array, top: Callable, rng: RandomNumberGenerator, gap: float, share: float) -> void:
	for i in int(L / gap):
		var s0 := (i + rng.randf()) * gap
		var H := minf(top.call(clampf(s0, 0.2, L - 0.2)), rng.randf_range(2.6, 9.6))
		var lean := rng.randf_range(-0.42, 0.42)
		var half_w := rng.randf_range(0.075, 0.17) * (0.6 + 0.05 * H)
		var zz := 0.010 + 0.05 * rng.randf()
		var through := rng.randf() < share
		var mid := PackedVector2Array()
		var ok := true
		for u in 11:
			var t := u / 10.0
			var c := v2(s0 + lean * H * 0.42 * t * t, H * (t - 0.10 * absf(lean) * t * t * t))
			mid.append(c)
			if c.x < half_w * 0.6 or c.x > L - half_w * 0.6:
				ok = false
			for op: Dictionary in ops:
				if op.has("y"):
					if not through and absf(c.x - float(op["s"])) < float(op["w"]) * 0.5 + 0.10 and c.y > float(op["y"]) - 0.1 and c.y < float(op["y"]) + float(op["h"]):
						ok = false
				elif absf(c.x - float(op["s"])) < float(op["w"]) * 0.5 + 0.22 and c.y < float(op["h"]) + 0.3:
					ok = false
		if not ok:
			continue
		var A := PackedVector3Array()
		var M := PackedVector3Array()
		var B := PackedVector3Array()
		for u in 11:
			var t := u / 10.0
			var d := (mid[mini(u + 1, 10)] - mid[maxi(u - 1, 0)]).normalized()
			var n := v2(d.y, -d.x) * half_w * (0.62 + 0.38 * minf(1.0, t * 5.0)) * maxf(0.02, 1.0 - pow(t, 2.4))
			A.append(Vector3(mid[u].x - n.x, mid[u].y - n.y, zz))
			M.append(Vector3(mid[u].x, mid[u].y, zz + 0.045 * (1.0 - t * 0.7)))
			B.append(Vector3(mid[u].x + n.x, mid[u].y + n.y, zz))
		var key: String = GREEN[rng.randi() % GREEN.size()]
		k.rule(key, A, M, -1.0)
		k.rule(key, M, B, -1.0)


# ------------------------------------------------------------------ the leaf
## the pane, from below (or, for the outside, from above): its own picture once over it
static func leaf(k: Cd, key: String, above: bool, lift := 0.0) -> void:
	var b := k.buf(key)
	var nx := 40
	var nz := 32
	var base := b.v.size()
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(X0, X1, float(i) / nx)
			var zz := lerpf(Z0, Z1, float(j) / nz)
			var n := Vector3(roof(x + 0.1, zz) - roof(x - 0.1, zz), -0.2, 0.0) + Vector3(0.0, 0.0, roof(x, zz + 0.1) - roof(x, zz - 0.1))
			n = (n if not above else -n).normalized()
			b.v.append(k.xf * Vector3(x, roof(x, zz) + lift, zz))
			b.n.append((k.xf.basis * n).normalized())
			b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			b.u.append(v2(clampf(float(i) / nx, 0.0005, 0.9995), float(j) / nz))
	for j in nz:
		for i in nx:
			var a := base + j * (nx + 1) + i
			var q := [a, a + 1, a + nx + 2, a + nx + 1]
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				var f := (b.v[q[tri[1]]] - b.v[q[tri[0]]]).cross(b.v[q[tri[2]]] - b.v[q[tri[0]]])
				if f.dot(b.n[a]) < 0.0:
					b.i.append_array(PackedInt32Array([q[tri[0]], q[tri[1]], q[tri[2]]]))
				else:
					b.i.append_array(PackedInt32Array([q[tri[0]], q[tri[2]], q[tri[1]]]))


static func _veins(k: Cd) -> void:
	var key := "verd"
	var rows: Array = []
	for i in 41:
		var x := lerpf(X1 - 0.02, X0 + 0.02, i / 40.0)
		var u := i / 40.0
		var hw := lerpf(0.36, 0.10, u)
		var dp := lerpf(0.78, 0.22, u)
		var y := roof(x, ZM) + 0.02
		var row := PackedVector3Array()
		for q: Array in [[-1.0, 0.0], [-0.94, 0.30], [-0.70, 0.62], [-0.34, 0.90], [0.0, 1.0], [0.34, 0.90], [0.70, 0.62], [0.94, 0.30], [1.0, 0.0]]:
			row.append(Vector3(x, y - float(q[1]) * dp, ZM + float(q[0]) * hw))
		rows.append(row)
	k.sheet(key, rows, false, 1.0)
	for j in 10:
		for s: float in [-1.0, 1.0]:
			var pts := PackedVector3Array()
			var rad: Array = []
			for i in 17:
				var t := i / 16.0
				var p := vein(j, s, t)
				var rr := lerpf(0.135, 0.035, t)
				if p.x < X0 + 0.02 or absf(p.y - ZM) > 9.98:
					break
				pts.append(Vector3(p.x, roof(p.x, p.y) - rr * 0.55, p.y))
				rad.append(rr)
			if pts.size() > 2:
				k.tube(key, pts, rad, 8, true)
	# the margin, where it does not run into the walls
	for s: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		for i in 61:
			var u := i / 60.0
			var p := v2(X0 + 24.0 * (1.0 - u), ZM + s * minf(9.96, half(u) + 0.05 * sin(i * 1.9)))
			pts.append(Vector3(p.x, roof(p.x, p.y) - 0.03, p.y))
		k.tube(key, pts, 0.055, 6)
	# what the caterpillar has left of it
	for q: Array in BITES:
		var c := v2(X0 + float(q[0]), Z0 + float(q[1]))
		var pts := PackedVector3Array()
		for i in 65:
			var a := TAU * i / 64.0
			var rr := float(q[2]) * (1.0 + 0.045 * absf(sin(a * 7.0)))
			var p := c + v2(cos(a), sin(a)) * rr
			pts.append(Vector3(p.x, roof(p.x, p.y) - 0.02, p.y))
		k.tube("copr", pts, 0.050, 7)
	# its stalk
	k.tube(key, PackedVector3Array([Vector3(FOOT.x, -0.05, FOOT.y), Vector3(FOOT.x, 0.55, FOOT.y), Vector3(FOOT.x - 0.05, 2.4, FOOT.y - 0.06), Vector3(FOOT.x - 0.14, 5.0, FOOT.y - 0.03), Vector3(FOOT.x - 0.30, 7.2, FOOT.y), Vector3(FOOT.x - 0.80, 8.65, FOOT.y),
		Vector3(FOOT.x - 1.90, 9.38, FOOT.y), Vector3(FOOT.x - 3.6, 9.62, FOOT.y)]), [0.66, 0.54, 0.45, 0.41, 0.41, 0.43, 0.42, 0.36], 20)
	k.lathe_at("cu.gy", FOOT, PackedVector2Array([v2(1.02, 0.0), v2(1.0, 0.10), v2(0.86, 0.16), v2(0.60, 0.20)]), 28)
	k.sol_cyl(Vector3(FOOT.x, 0, FOOT.y), 0.62, 4.0)
	for i in 6:      # ridges up it
		var a := TAU * i / 6.0 + 0.4
		k.tube("gz.#4f9a3c", PackedVector3Array([Vector3(FOOT.x + cos(a) * 0.55, 0.5, FOOT.y + sin(a) * 0.55), Vector3(FOOT.x - 0.05 + cos(a) * 0.45, 2.4, FOOT.y - 0.06 + sin(a) * 0.45), Vector3(FOOT.x - 0.14 + cos(a) * 0.41, 5.0, FOOT.y - 0.03 + sin(a) * 0.41), Vector3(FOOT.x - 0.30 + cos(a) * 0.41, 7.2, FOOT.y + sin(a) * 0.41)]), 0.022, 6)


## a drop: one metre long from where it hangs, scaled where it is put
static func _drop(k: Cd, far := 0.0) -> String:
	var nm := "raindrop" if far == 0.0 else "dewdrop"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, far)
	if far == 0.0:
		p.lathe("drop", PackedVector2Array([v2(0.0, -1.0), v2(0.10, -0.985), v2(0.20, -0.94), v2(0.285, -0.855), v2(0.325, -0.74), v2(0.318, -0.62), v2(0.265, -0.47), v2(0.18, -0.31), v2(0.10, -0.17), v2(0.045, -0.07), v2(0.03, 0.0)]), 30)
		p.lathe("brass", PackedVector2Array([v2(0.032, -0.035), v2(0.045, -0.02), v2(0.045, 0.02), v2(0.0, 0.03)]), 12)
	else:
		p.lathe("drop", PackedVector2Array([v2(0.0, -1.0), v2(0.30, -0.82), v2(0.36, -0.60), v2(0.20, -0.25), v2(0.0, 0.0)]), 8)
	return nm


const HANG := [[1, -1.0, 0.62, 0.95], [2, 1.0, 0.44, 0.70], [2, -1.0, 0.86, 0.62], [3, 1.0, 0.78, 1.05], [4, -1.0, 0.40, 0.78], [4, 1.0, 0.30, 0.55], [5, -1.0, 0.72, 0.60], [5, 1.0, 0.62, 0.88], [6, 1.0, 0.86, 0.66], [7, -1.0, 0.46, 0.90],
	[7, 1.0, 0.40, 0.58], [8, -1.0, 0.80, 0.72], [8, 1.0, 0.66, 0.98], [0, 1.0, 0.70, 0.60], [0, -1.0, 0.44, 0.74]]


static func _drops(z: Node3D, k: Cd) -> void:
	for i in HANG.size():
		var q: Array = HANG[i]
		var c := vein(q[0], q[1], q[2])
		var y := roof(c.x, c.y) - 0.10
		var s: float = q[3]
		k.put(_drop(k), Transform3D(Basis(Vector3.UP, i * 1.0).scaled(Vector3.ONE * s), Vector3(c.x, y, c.y)))
		k.ball("ln.wh", Vector3(c.x, y - s * 0.40, c.y), 0.055 * s, 9)      # (a lamp in each, for the evening)
		if i in [0, 3, 7, 9, 12]:
			z.omni(Vector3(c.x, y - s - 0.15, c.y), Color(0.95, 0.96, 0.72), 1.5, 9.5, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.5, "shadow": i in [3, 9]})
	# and one that falls: from the leaf's tip into the puddle, every so often
	var top := Vector3(PUDDLE.x - 0.3, roof(PUDDLE.x - 0.3, ZM) - 0.30, ZM)
	var w := Cd.new()
	w.put(_drop(w), Transform3D(Basis.from_scale(Vector3.ONE * 0.42), Vector3.ZERO))
	var d: Node3D = z.mover("Drip", w, Transform3D(Basis.IDENTITY, top), false)
	var rings: Array = []
	for i in 3:
		var r := Cd.new()
		var hoop := PackedVector3Array()
		for u in 41:
			hoop.append(Vector3(cos(TAU * u / 40.0), 0.0, sin(TAU * u / 40.0)))
		r.tube("silv", hoop, 0.012, 5)
		var n: Node3D = z.mover("Ring%d" % i, r, Transform3D(Basis.IDENTITY, Vector3(top.x, 0.016, ZM)), false)
		n.visible = false
		rings.append(n)
	var st := {"t": 0.0}
	var fall := sqrt(2.0 * (top.y - 0.4) / 9.81)
	z.tick(func(dt: float) -> void:
		var t := float(st["t"]) + dt
		if t > 9.0:
			t = 0.0
		var hit := 4.5 + fall
		if float(st["t"]) < hit and t >= hit and z.host != null:
			z.host.sound("drip", Vector3(top.x, 0.1, ZM), 0.8)
		st["t"] = t
		if t < 4.5:      # (it gathers, it goes, it is a ring)
			var g := smoothstep(0.0, 1.0, t / 4.5)
			d.visible = true
			d.transform = Transform3D(Basis.from_scale(Vector3(0.35 + 0.65 * g, 0.35 + 0.65 * g + 0.25 * smoothstep(0.86, 1.0, g), 0.35 + 0.65 * g)), top)
		elif t < hit:
			d.transform = Transform3D(Basis.IDENTITY, top - Vector3(0, 4.905 * (t - 4.5) * (t - 4.5), 0))
		else:
			d.visible = false
		for i in 3:
			var a := (t - hit - 0.22 * i) / 1.9
			var n: Node3D = rings[i]
			n.visible = a > 0.0 and a < 1.0
			if n.visible:
				var s := lerpf(0.05, 1.65 - 0.25 * i, sqrt(a))
				n.transform = Transform3D(Basis.from_scale(Vector3(s, 1.0 - a, s)), Vector3(top.x, 0.014, ZM)))


# ------------------------------------------------------------------ the ground
static func _ways(k: Cd) -> Array:
	var ways := [Garden.snake([v2(1.0, -26.1), v2(0.7, -28.0), v2(-1.9, -29.4), v2(-4.0, -31.8), v2(-4.6, -34.6), v2(-7.4, -36.2), v2(-11.0, -35.6), v2(-12.9, -33.6), v2(-15.0, -33.1), v2(-17.4, -33.4), v2(-19.4, -32.6), v2(-20.3, -30.8), v2(-19.9, -29.2), v2(-19.2, -28.8)], 0.3),
		Garden.snake([v2(-6.5, -26.1), v2(-6.9, -27.8), v2(-9.4, -29.9), v2(-12.0, -31.6), v2(-14.8, -33.0)], 0.3), Garden.snake([v2(-4.7, -34.9), v2(-4.2, -37.4), v2(-3.4, -39.6), v2(-3.1, -41.2)], 0.3)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for i in ways.size():
		var l: PackedVector2Array = ways[i]
		var wide := func(j: int) -> float: return 0.52 * (1.0 + 0.13 * sin(j * 0.55 + i) + 0.06 * sin(j * 1.9)) * (smoothstep(l.size() - 0.5, l.size() - 9.0, float(j)) if i == 0 else 1.0)
		for j in l.size() - 1:
			var a := l[j]
			var b := l[j + 1]
			var n0 := (l[mini(j + 1, l.size() - 1)] - l[maxi(j - 1, 0)]).normalized().orthogonal()
			var n1 := (l[mini(j + 2, l.size() - 1)] - l[j]).normalized().orthogonal()
			var h0: float = wide.call(j)
			var h1: float = wide.call(j + 1)
			k.flat("pearl", PackedVector2Array([a - n0 * h0, a + n0 * h0, b + n1 * h1, b - n1 * h1]), 0.009 + 0.0009 * i, true)
			for s: float in [-1.0, 1.0]:      # and what has dripped off it
				if rng.randf() < 0.55:
					var p := a.lerp(b, rng.randf()) + n0 * s * (h0 + rng.randf_range(0.02, 0.14))
					k.put(_bead(k), Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.5, 1.4)), Vector3(p.x, 0.0, p.y)))
	return ways


static func _bead(k: Cd) -> String:
	if not k.has_part("bead"):
		var p := k.piece("bead", 14.0)
		p.lathe("pearl", PackedVector2Array([v2(0.040, 0.0), v2(0.052, 0.014), v2(0.044, 0.034), v2(0.022, 0.046), v2(0.0, 0.049)]), 12)
	return "bead"


static func _puddle(z: Node3D, k: Cd) -> void:
	var l := PackedVector2Array()
	for i in 56:
		var a := TAU * i / 56.0
		l.append(PUDDLE + v2(cos(a) * 2.15, sin(a) * 1.75) * (1.0 + 0.10 * sin(a * 3.0 + 0.8) + 0.05 * sin(a * 5.0)))
	k.band("pearl", Cd.scaled(l, 1.035, PUDDLE), l, 0.0075, true)
	k.flat("wa.still", l, 0.011, true)
	var g: RefCounted = z.grow()
	for q: Array in [[0.95, 0.75, 0.62], [-1.15, 0.45, 0.50], [1.25, -0.62, 0.40]]:
		g.put("victoria", Vector3(PUDDLE.x + float(q[0]), 0.018, PUDDLE.y + float(q[1])), float(q[0]) * 2.0, q[2])
	g.put("rainbowlily", Vector3(PUDDLE.x + 0.75, 0.02, PUDDLE.y + 1.05), 0.4, 1.5)
	for i in 9:      # stones round it, of the size of a loaf, which here is a hill
		var a := 0.5 + TAU * i / 9.0 + 0.2 * sin(i * 2.0)
		var p := PUDDLE + v2(cos(a) * 2.6, sin(a) * 2.15)
		k.put(Garden.boulder(k, i % 4), Transform3D(Basis(Vector3.UP, i * 1.3).scaled(Vector3.ONE * (0.30 + 0.20 * absf(sin(i * 1.9)))), Vector3(p.x, -0.03, p.y)))
	z.thing({"id": "harem.winter.puddle", "p": Vector3(PUDDLE.x, 0.1, PUDDLE.y), "kind": "look", "reach": 4.0})


# ------------------------------------------------------------------ who lives here
static func _snail(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, TURN), Vector3(SNAIL.x, 0.0, SNAIL.y)))      # (+x: the way it looks: over the whole garden; its spire is on the side of those who come)
	var ra := 0.88
	var RC := 1.16
	var axis := Vector3(0.0, ra + RC, 0.0)
	var grow := log(2.35) / TAU
	var at := func(f: float, b: float, inset: float) -> Vector3:
		var g := exp(-grow * f)
		var e := Vector3(-sin(f), -cos(f), 0.0)
		var rr := ra * g * (1.0 + 0.012 * sin(f * 24.0)) - inset
		return axis + e * RC * g + Vector3(0, 0, 0.46 * (1.0 - g)) + (e * cos(b) + Vector3(0, 0, 1) * sin(b)) * rr
	# (round the whorl, in degrees: yellow, and the five brown bands such a one has, no two of a width)
	var bands := [[-180.0, -128.0, "gz.#e8c040"], [-128.0, -112.0, "gz.#4a2618"], [-112.0, -84.0, "gz.#edcb58"], [-84.0, -58.0, "gz.#4a2618"], [-58.0, -40.0, "gz.#f2d87c"], [-40.0, -8.0, "gz.#5a2c1a"], [-8.0, 8.0, "gz.#f6e29a"],
		[8.0, 22.0, "gz.#4a2618"], [22.0, 52.0, "gz.#f2d87c"], [52.0, 88.0, "gz.#5a2c1a"], [88.0, 180.0, "gz.#e8c040"]]
	for q: Array in bands:
		var rows: Array = []
		var n := maxi(2, ceili((float(q[1]) - float(q[0])) / 14.0) + 1)
		for i in 125:
			var f := TAU * 2.6 * i / 124.0
			var row := PackedVector3Array()
			for v in n:
				row.append(at.call(f, deg_to_rad(lerpf(q[0], q[1], v / float(n - 1))), 0.0))
			rows.append(row)
		k.sheet(q[2], rows, false, 1.0)
	var inn: Array = []
	for i in 33:
		var row := PackedVector3Array()
		for v in 25:
			row.append(at.call(TAU * 0.52 * i / 32.0, TAU * v / 24.0, 0.05))
		inn.append(row)
	k.sheet("pearl", inn, false, -1.0)
	var lip := PackedVector3Array()
	for v in 41:
		lip.append(at.call(0.0, TAU * v / 40.0, 0.02))
	k.tube("pearl", lip, 0.075, 9)
	# the seat, and its foot, which has stayed out
	k.bx("hide.#c99a80", -1.05, 0.02, -0.60, -0.14, 0.34, 0.60, 0.05)
	k.put(Parts.cushion(k, "vt.#b5604e", 1.18, 0.92, 0.20, "vt.#e6c9a0"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.56, 0.34, 0.0)))
	for s: float in [-1.0, 1.0]:
		k.put(Parts.cushion(k, "vt.#dc9a3e" if s < 0.0 else "vt.#7a2a3a", 0.50, 0.46, 0.15, "vt.#e6c9a0"), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -1.1), Vector3(-0.98, 0.78, s * 0.30)))
	var foot := PackedVector2Array()
	for i in 36:
		var a := TAU * i / 36.0
		foot.append(v2(0.42 + cos(a) * 1.05, sin(a) * (0.62 + 0.05 * sin(a * 9.0))))
	k.loft("hide.#c99a80", [[foot, 0.0], [Cd.scaled(foot, 0.985, v2(0.42, 0.0)), 0.035], [Cd.scaled(foot, 0.93, v2(0.42, 0.0)), 0.085], [Cd.scaled(foot, 0.80, v2(0.42, 0.0)), 0.115]], true, {"top": true})
	for s: float in [-1.0, 1.0]:      # the eyes are where they were; whoever sits down has them
		k.tube("hide.#c99a80", PackedVector3Array([Vector3(-0.05, 1.62, s * 0.40), Vector3(0.12, 2.02, s * 0.50), Vector3(0.42, 2.38, s * 0.60), Vector3(0.62, 2.62, s * 0.66)]), [0.075, 0.058, 0.046, 0.052], 10)
		k.ball("ln.li", Vector3(0.66, 2.70, s * 0.67), 0.125, 16)
		k.ball("obs", Vector3(0.755, 2.725, s * 0.68), 0.048, 12)
		k.tube("hide.#c99a80", PackedVector3Array([Vector3(0.02, 0.92, s * 0.78), Vector3(0.30, 0.86, s * 0.86), Vector3(0.52, 0.92, s * 0.90)]), [0.050, 0.036, 0.040], 8, true)
	for q: Array in [[-1.75, 0.0, -0.95, -0.15, 3.0, 0.95], [-0.15, 0.0, -0.95, 0.05, 1.7, -0.72], [-0.15, 0.0, 0.72, 0.05, 1.7, 0.95]]:
		k.sol_box(q[0], q[1], q[2], q[3], q[4], q[5])
	k.pop()
	var fr := Transform3D(Basis(Vector3.UP, TURN), Vector3(SNAIL.x, 0.0, SNAIL.y))
	for s: float in [-1.0, 1.0]:
		z.omni(fr * Vector3(0.86, 2.70, s * 0.67), Color(0.86, 1.0, 0.56), 0.55, 4.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4})
	z.thing({"id": "harem.winter.snail", "p": fr * Vector3(-0.4, 0.9, 0.0), "kind": "sit", "reach": 2.6})
	z.thing({"id": "harem.winter.trail", "p": Vector3(-12.4, 0.05, -31.0), "kind": "look", "reach": 2.4})


## a toadstool: r wide, h high, flat enough on top to put a cup on
static func _toadstool(k: Cd, r: float, h: float) -> void:
	k.lathe("gz.#f0e6d0", PackedVector2Array([v2(r * 0.36, 0.0), v2(r * 0.30, 0.04), v2(r * 0.20, h * 0.35), v2(r * 0.22, h * 0.72)]), 20)
	k.lathe("gz.#e9d2b6", PackedVector2Array([v2(r * 0.22, h * 0.72), v2(r * 0.98, h * 0.80)]), 40)
	k.lathe("lq.#c4202a", PackedVector2Array([v2(r * 0.98, h * 0.795), v2(r * 1.02, h * 0.86), v2(r * 0.94, h * 0.955), v2(r * 0.80, h), v2(0.0, h)]), 44)
	for i in 13:
		var a := i * 2.4
		var q := r * (0.80 + 0.16 * absf(sin(i * 1.7)))
		k.lathe_at("pt.#f6f0e2", v2(cos(a) * q, sin(a) * q), PackedVector2Array([v2(0.055 * r + 0.012 * (i % 3), h * (0.985 if q < 0.86 * r else 0.925)), v2(0.035 * r, h * (1.012 if q < 0.86 * r else 0.985)), v2(0.0, h * (1.016 if q < 0.86 * r else 0.99))]), 12)
	k.sol_cyl(Vector3.ZERO, r * 0.9, h)


static func _caterpillar(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(TABLE.x, 0.0, TABLE.y)))
	_toadstool(k, 0.66, 0.50)
	k.put(Parts.ewer(k, 0.30, "brass"), Transform3D(Basis(Vector3.UP, 0.9), Vector3(0.05, 0.50, -0.20)))
	for i in 4:
		k.put(Parts.cup(k, ["gz.#7ab648", "gz.#dc9a3e", "gz.#c4202a", "gz.#4f9a9c"][i], 0.07), Transform3D(Basis.IDENTITY, Vector3(cos(i * 1.5 + 0.4) * 0.38, 0.50, sin(i * 1.5 + 0.4) * 0.38)))
	k.put(Parts.dish(k, "pear", 0.17, "gz.#f0e6d0"), Transform3D(Basis.IDENTITY, Vector3(0.10, 0.50, 0.14)))
	k.pop()
	if not k.has_part("larva"):
		for q: Array in [["larva", "vt.#6fae3c", "vt.#e0c83a"], ["larva2", "vt.#a9cc4a", "vt.#1d2a1c"]]:
			var p := k.piece(q[0], 60.0)
			p.lathe(q[1], PackedVector2Array([v2(0.27, 0.0), v2(0.36, 0.06), v2(0.405, 0.18), v2(0.395, 0.31), v2(0.325, 0.41), v2(0.18, 0.455), v2(0.0, 0.462)]), 28)
			p.lathe(q[2], PackedVector2Array([v2(0.395, 0.145), v2(0.418, 0.165), v2(0.418, 0.205), v2(0.395, 0.225)]), 28)
			p.lathe("gilt", PackedVector2Array([v2(0.030, 0.455), v2(0.032, 0.470), v2(0.0, 0.478)]), 10)
	var n := 13
	for i in n:
		var a := deg_to_rad(132.0 + 276.0 * i / float(n - 1))
		var c := TABLE + v2(cos(a), sin(a)) * 1.86
		k.put("larva" if i % 2 else "larva2", Transform3D(Basis(Vector3.UP, -a).scaled(Vector3(1.0, 1.0 if i > 0 else 0.86, 1.0)), Vector3(c.x, 0.0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.40, 0.46)
		var out := v2(cos(a), sin(a))
		for s: float in [-1.0, 1.0]:      # it has feet, in black lacquer
			var f := c + out * 0.40 + out.orthogonal() * 0.13 * s
			k.push(Transform3D(Basis.IDENTITY, Vector3(f.x, 0.0, f.y)))
			k.lathe("lq.bk", PackedVector2Array([v2(0.045, 0.0), v2(0.052, 0.03), v2(0.036, 0.11), v2(0.0, 0.15)]), 10)
			k.pop()
		if i % 3 == 1:
			z.thing({"id": "harem.winter.caterpillar.%d" % (i / 3 + 1), "p": Vector3(c.x, 0.5, c.y), "kind": "sit", "reach": 1.7})
	# its head is up: it is looking at the roof
	var a1 := deg_to_rad(132.0 + 276.0)
	var h := TABLE + v2(cos(a1), sin(a1)) * 1.86 + v2(cos(a1 + PI * 0.5), sin(a1 + PI * 0.5)) * 0.42
	k.push(Transform3D(Basis(Vector3.UP, -1.93) * Basis(Vector3.RIGHT, -0.24), Vector3(h.x, 0.74, h.y)))      # (its face to +z: toward the two holes)
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.06, 0.92)), Vector3.ZERO))
	k.ball("vt.#1f5c3c", Vector3.ZERO, 0.43, 28)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.01, 0.305)))      # a face of ivory in a hood of velvet; it has shut its eyes
	var round_ := PackedVector3Array()
	var back := PackedVector3Array()
	for i in 49:
		var a := TAU * i / 48.0
		var y := -0.02 + 1.27 * sin(a)
		var x := SnFace.outline(clampf(y, -1.29, 1.25)) * signf(cos(a)) if absf(cos(a)) > 0.01 else 0.0
		round_.append(Vector3(x * 0.285, y * 0.285, 0.004))
		back.append(Vector3(x * 0.285 * 1.05, y * 0.285 * 1.04, -0.16))
	k.rule("gz.#f1e7d4", back, round_, 1.0)
	SnFace.draw(k, "gz.#f1e7d4", 0.285, 0.27, 26, 38)
	for s: float in [-1.0, 1.0]:
		for q: Array in [["obs", 0.0075, "lash"], ["gilt", 0.0065, "brow"]]:
			var l := PackedVector3Array()
			for i in 11:
				var ax := lerpf(0.13, 0.66, i / 10.0)
				var y := SnFace.lash(ax) if q[2] == "lash" else SnFace.brow(ax)
				l.append(Vector3(s * ax * 0.285, y * 0.285, maxf(SnFace.z(ax, y), 0.0) * 0.27 + 0.004))
			k.tube(q[0], l, q[1], 6, true)
		k.push(Transform3D(Basis.looking_at(-Vector3(s * 0.62, -0.10, 0.78).normalized(), Vector3.UP), Vector3(s * 0.50 * 0.285, -0.22 * 0.285, maxf(SnFace.z(0.50, -0.22), 0.0) * 0.27 - 0.002)))
		k.lathe_z("pt.#c4544a", Vector3.ZERO, 0.040, 0.006, 16)
		k.pop()
	var lip := PackedVector3Array()
	for i in 13:
		var x := lerpf(-0.27, 0.27, i / 12.0)
		lip.append(Vector3(x * 0.285, SnFace.lip(absf(x)) * 0.285, maxf(SnFace.z(x, SnFace.lip(absf(x))), 0.0) * 0.27 + 0.003))
	k.tube("pt.#a3202f", lip, 0.0085, 6, true)
	k.pop()
	var rim := PackedVector3Array()      # the hood's edge, corded, and pearls along it
	for i in 41:
		var a := TAU * i / 40.0
		var d := Vector3(sin(a) * 0.62, cos(a) * 0.80, 0.0)
		d.z = sqrt(maxf(0.0, 1.0 - d.x * d.x - d.y * d.y * 0.86))
		rim.append(Vector3(d.x * 0.435, d.y * 0.456, d.z * 0.405))
		if i % 2 == 0 and i < 40:
			k.ball("pearl", rim[i] * 1.045, 0.020, 8)
	k.tube("gilt", rim, 0.017, 7)
	for s: float in [-1.0, 1.0]:      # what it wears for the theatre
		var horn := PackedVector3Array([Vector3(s * 0.13, 0.42, 0.02), Vector3(s * 0.20, 0.66, 0.04), Vector3(s * 0.36, 0.86, 0.10), Vector3(s * 0.52, 0.90, 0.22)])
		k.tube("lq.bk", horn, [0.026, 0.020, 0.015, 0.012], 8)
		k.ball("vt.#c4202a", horn[3], 0.060, 12)
		for i in 3:
			k.ball("gilt", horn[1].lerp(horn[2], 0.2 + 0.35 * i), 0.026, 8)
	k.pop()
	k.sol_cyl(Vector3(h.x, 0, h.y), 0.45, 1.2)
	k.lathe_at("vt.#6fae3c", h, PackedVector2Array([v2(0.30, 0.0), v2(0.37, 0.08), v2(0.36, 0.30), v2(0.22, 0.42)]), 24)
	z.thing({"id": "harem.winter.caterpillar", "p": Vector3(h.x, 0.8, h.y), "kind": "look", "reach": 4.0})


static func _chrysalis(z: Node3D, k: Cd) -> void:
	var y1 := roof(SWING.x, SWING.y) - 0.12
	var w := Cd.new()
	var prof: Array = [[0.0, 0.06], [0.10, 0.10], [0.30, 0.34], [0.56, 0.72], [0.74, 1.18], [0.80, 1.70], [0.72, 2.16], [0.53, 2.56], [0.25, 2.82], [0.09, 3.00], [0.05, 3.14]]
	var out := PackedVector2Array()
	var inn := PackedVector2Array()
	for q: Array in prof:
		out.append(v2(q[0], float(q[1]) - y1))
		inn.append(v2(maxf(0.0, float(q[0]) - 0.035), float(q[1]) - y1))
	var a0 := deg_to_rad(128.0 + 62.0)      # (open to the south-west)
	var a1 := deg_to_rad(128.0 + 298.0)
	w.lathe("gz.#3f9a78", out, 40, a0, a1)
	w.lathe("vt.#e9dcc0", inn, 32, a0, a1, true)
	for q: int in range(0, 4):      # whole below the seat
		if q < 3:
			w.lathe("gz.#3f9a78", PackedVector2Array([out[q], out[q + 1]]), 18, a1, a0 + TAU)
	w.lathe("gz.#3f9a78", PackedVector2Array([out[8], out[9], out[10]]), 18, a1, a0 + TAU)
	for a: float in [a0, a1]:
		var l := PackedVector3Array()
		for q in out:
			l.append(Vector3(cos(a) * q.x, q.y, sin(a) * q.x))
		w.tube("gilt", l, 0.028, 8, true)
	for y: Array in [[0.735, 2.12, "gilt", 0.018], [0.728, 2.19, "gz.bk", 0.014], [0.565, 0.72, "gilt", 0.012]]:
		var l := PackedVector3Array()
		for i in 41:
			var a := lerpf(a0, a1, i / 40.0)
			l.append(Vector3(cos(a) * float(y[0]), float(y[1]) - y1, sin(a) * float(y[0])))
		w.tube(y[2], l, y[3], 7, true)
	for i in 24:      # gold on it, as they have
		var a := lerpf(a0 + 0.15, a1 - 0.15, fposmod(i * 0.618, 1.0))
		var t := 0.75 + 1.9 * fposmod(i * 0.755, 1.0)
		var rr := 0.0
		for q in prof.size() - 1:
			if t >= float(prof[q][1]) and t < float(prof[q + 1][1]):
				rr = lerpf(prof[q][0], prof[q + 1][0], (t - float(prof[q][1])) / (float(prof[q + 1][1]) - float(prof[q][1])))
		w.ball("gilt", Vector3(cos(a) * rr, t - y1, sin(a) * rr), 0.026 + 0.010 * (i % 2), 9)
	w.put(Parts.cushion(w, "vt.#3f8a6c", 1.10, 1.06, 0.20, "gilt"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(0, 0.70 - y1, 0)))
	w.lathe("vt.#e9dcc0", PackedVector2Array([v2(0.60, 0.70 - y1), v2(0.0, 0.70 - y1)]), 24)
	for i in 3:
		var a := (a0 + a1) * 0.5 + (i - 1) * 0.75
		w.put(Parts.cushion(w, ["vt.#dc9a3e", "vt.#e9dcc0", "vt.#7a2a3a"][i], 0.46, 0.44, 0.15, "gilt"), Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -1.15), Vector3(cos(a) * 0.52, 1.10 - y1, sin(a) * 0.52)))
	w.tube("rope", PackedVector3Array([Vector3(0, 3.10 - y1, 0), Vector3(0, 0.0, 0)]), 0.035, 8)
	for i in 5:
		w.lathe("gz.#2a6a50", PackedVector2Array([v2(0.034, 3.08 - y1 + 0.045 * i), v2(0.062, 3.10 - y1 + 0.045 * i), v2(0.034, 3.12 - y1 + 0.045 * i)]), 14)
	var pod: Node3D = z.mover("Chrysalis", w, Transform3D(Basis.IDENTITY, Vector3(SWING.x, y1, SWING.y)), false)
	k.lathe_at("verd", SWING, PackedVector2Array([v2(0.0, y1 - 0.02), v2(0.11, y1 + 0.02), v2(0.12, y1 + 0.16)]), 16)
	k.sol_cyl(Vector3(SWING.x + 0.15, 0.1, SWING.y - 0.12), 0.62, 2.7)
	k.put(Garden.boulder(k, 1), Transform3D(Basis.from_scale(Vector3(0.72, 0.36, 0.60)), Vector3(SWING.x - 0.62, -0.05, SWING.y + 0.86)))
	var st := {"e": 0.02, "p": 0.0}
	z.tick(func(dt: float) -> void:
		st["p"] = float(st["p"]) + dt * 1.05
		st["e"] = lerpf(0.004, float(st["e"]), exp(-dt * 0.10))
		pod.rotation = Vector3(float(st["e"]) * sin(st["p"]), 0.05 * sin(float(st["p"]) * 0.23), float(st["e"]) * 0.8 * sin(float(st["p"]) + 0.5)))
	z.use(Vector3(SWING.x - 0.5, 1.2, SWING.y + 0.6), "Give it a push", func() -> bool:
		st["e"] = 0.055
		if z.host != null:
			z.host.sound("wood_creak", Vector3(SWING.x, 2.0, SWING.y), 0.5)
		return true, {"reach": 2.6, "sub": "gently; there is somebody in it, as a rule"})
	z.thing({"id": "harem.winter.chrysalis", "p": Vector3(SWING.x, 1.6, SWING.y), "kind": "sit", "reach": 3.0})


static func _ladybirds(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(BIRDS.x, 0.0, BIRDS.y)))
	_toadstool(k, 0.50, 0.46)
	k.put(Parts.dish(k, "sweets", 0.15, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(0.05, 0.46, 0.04)))
	k.put(Parts.cup(k, "gz.#4f9a9c", 0.07), Transform3D(Basis.IDENTITY, Vector3(-0.20, 0.46, 0.16)))
	k.put(Parts.cup(k, "gz.#dc9a3e", 0.07), Transform3D(Basis.IDENTITY, Vector3(0.22, 0.46, -0.18)))
	k.pop()
	if not k.has_part("ladybird"):
		for kind in 2:
			var p := k.piece(["ladybird", "ladybird2"][kind], 60.0)
			p.push(Transform3D(Basis.from_scale(Vector3(0.92, 1.0, 1.05)), Vector3.ZERO))
			p.lathe("lq.bk", PackedVector2Array([v2(0.30, 0.0), v2(0.335, 0.05), v2(0.33, 0.09)]), 28)
			p.lathe(["lq.#b5161f", "lq.#d99a1c"][kind], PackedVector2Array([v2(0.345, 0.085), v2(0.345, 0.16), v2(0.305, 0.28), v2(0.215, 0.375), v2(0.10, 0.415), v2(0.0, 0.420)]), 32)
			p.pop()
			var line := PackedVector3Array()
			for i in 13:
				var a := lerpf(0.05, PI * 0.62, i / 12.0)
				line.append(Vector3(0, 0.085 + 0.342 * sin(minf(a, PI * 0.5)) if a < PI * 0.5 else 0.085 + 0.342 * sin(a), -0.362 * cos(a)))
			p.tube("lq.bk", line, 0.010, 6)
			for q: Array in [[0.17, 0.10], [0.14, -0.13], [0.25, -0.01], [0.09, 0.0], [0.235, -0.18]]:
				for s: float in [-1.0, 1.0]:
					var c := v2(s * float(q[0]), q[1])
					var rr := c.length()
					var y := 0.42 * sqrt(maxf(0.0, 1.0 - pow(rr / 0.350, 2.4)))
					var n := Vector3(c.x * 1.25, maxf(0.12, y), c.y * 1.25).normalized()
					p.push(Transform3D(Basis(Quaternion(Vector3.UP, n)), Vector3(c.x, maxf(0.14, y), c.y) - n * 0.012))
					p.lathe("lq.bk", PackedVector2Array([v2(0.050, 0.0), v2(0.040, 0.018), v2(0.0, 0.026)]), 14)
					p.pop()
			p.push(Transform3D(Basis.from_scale(Vector3(1.25, 0.9, 0.9)), Vector3(0, 0.17, 0.33)))
			p.ball("lq.bk", Vector3.ZERO, 0.135, 18)
			p.pop()
			for s: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis.looking_at(-Vector3(s * 0.55, 0.45, 0.70).normalized(), Vector3.UP), Vector3(s * 0.100, 0.232, 0.402)))
				p.lathe_z("lq.#f0e6d0", Vector3.ZERO, 0.040, 0.010, 12)
				p.pop()
				p.tube("lq.bk", PackedVector3Array([Vector3(s * 0.05, 0.27, 0.40), Vector3(s * 0.09, 0.35, 0.46), Vector3(s * 0.14, 0.38, 0.52)]), [0.008, 0.006, 0.010], 6, true)
	for i in 5:
		var a := 0.6 + TAU * i / 5.0
		var c := BIRDS + v2(cos(a), sin(a)) * (1.06 + 0.10 * sin(i * 2.0))
		k.put("ladybird" if i != 3 else "ladybird2", Transform3D(Basis(Vector3.UP, -a + PI * 0.5 + PI + 0.4 * sin(i * 1.7)), Vector3(c.x, 0.0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.33, 0.42)
		z.thing({"id": "harem.winter.ladybird.%d" % (i + 1), "p": Vector3(c.x, 0.45, c.y), "kind": "sit", "reach": 1.6})


## over the puddle: four wings of film in brass, a body as long as two men, its joints alight in the evening
static func _dragonfly(z: Node3D, k: Cd) -> void:
	var c := Vector3(-12.4, 5.35, -37.6)
	var fr := Transform3D(Basis(Vector3.UP, 0.62) * Basis(Vector3.RIGHT, -0.10), c)
	k.push(fr)      # (its head to +z)
	k.push(Transform3D(Basis.from_scale(Vector3(0.9, 0.95, 1.35)), Vector3(0, 0, 0.0)))
	k.ball("gz.#1f6a8c", Vector3.ZERO, 0.20, 18)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.ball("gz.#2fae7a", Vector3(s * 0.105, 0.05, 0.36), 0.115, 16)
		k.tube("gilt", PackedVector3Array([Vector3(s * 0.03, 0.0, 0.10), Vector3(s * 0.05, -0.20, 0.20), Vector3(s * 0.03, -0.32, 0.36)]), 0.010, 6)
		k.tube("gilt", PackedVector3Array([Vector3(s * 0.05, 0.0, -0.05), Vector3(s * 0.11, -0.24, 0.02), Vector3(s * 0.08, -0.40, 0.16)]), 0.010, 6)
	k.ball("gz.#1f6a8c", Vector3(0, -0.01, 0.35), 0.075, 12)
	for i in 9:
		var zz := -0.26 - 0.265 * i
		var rr := 0.078 - 0.0045 * i + (0.016 if i == 7 else 0.0)
		var y := 0.02 + 0.010 * i * i * 0.35
		k.tube(["gz.#1f6a8c", "gz.#2f9a9c"][i % 2], PackedVector3Array([Vector3(0, y, zz + 0.12), Vector3(0, y + 0.01, zz), Vector3(0, y + 0.02, zz - 0.12)]), [rr * 0.82, rr, rr * 0.82], 14, true)
		k.tube("ln.tq", PackedVector3Array([Vector3(0, y + 0.02, zz - 0.115), Vector3(0, y + 0.026, zz - 0.155)]), rr * 0.86, 12, true)
	for w in 4:
		var s := -1.0 if w % 2 else 1.0
		var back := w / 2
		k.push(Transform3D(Basis(Vector3.UP, s * (-0.16 if back == 0 else 0.20)) * Basis(Vector3.BACK, s * (0.13 if back == 0 else 0.05)), Vector3(s * 0.10, 0.13, 0.05 - 0.20 * back)))
		var L := 1.95 if back == 0 else 1.80
		var W := 0.40 if back == 0 else 0.52
		var lead := func(t: float) -> float: return 0.05 + 0.10 * sin(PI * minf(1.0, t * 1.1)) * (0.6 if back == 1 else 1.0)
		var trail := func(t: float) -> float: return 0.05 - W * pow(sin(PI * clampf(0.10 + 0.86 * t, 0.0, 1.0)), 0.8) * (1.0 - 0.35 * t)
		var poly := PackedVector2Array()
		for i in 21:
			poly.append(v2(s * L * i / 20.0, -float(lead.call(i / 20.0))))
		for i in range(19, 0, -1):
			poly.append(v2(s * L * i / 20.0, -float(trail.call(i / 20.0))))
		k.flat("bubb", poly, 0.0, true)
		k.flat("bubb", poly, -0.004, false)
		var rim := PackedVector3Array()
		for q in poly:
			rim.append(Vector3(q.x, 0.0, q.y))
		rim.append(rim[0])
		k.tube("brass", rim, 0.0085, 6)
		for v in range(1, 5):
			var l := PackedVector3Array()
			for i in 15:
				var t := i / 14.0
				l.append(Vector3(s * L * t * 0.99, 0.0, -lerpf(lead.call(t), trail.call(t), v / 5.0)))
			k.tube("brass", l, 0.0045, 4)
		for i in 17:
			var t := 0.06 + 0.055 * i
			for v in 5:
				var u0 := v / 5.0
				var u1 := (v + 1) / 5.0
				if (i + v) % 2:
					continue
				k.tube("brass", PackedVector3Array([Vector3(s * L * t, 0.0, -lerpf(lead.call(t), trail.call(t), u0)), Vector3(s * L * (t + 0.022), 0.0, -lerpf(lead.call(t + 0.022), trail.call(t + 0.022), u1))]), 0.0032, 3)
		k.bx("gz.#1f6a8c", minf(s * L * 0.80, s * L * 0.88), -0.007, -float(lead.call(0.84)) + 0.004, maxf(s * L * 0.80, s * L * 0.88), 0.007, -float(lead.call(0.84)) + 0.045, 0.0)
		k.pop()
	k.pop()
	for q: Array in [[0.0, 0.18, 0.05], [0.0, 0.16, -1.9]]:
		var p := fr * Vector3(q[0], q[1], q[2])
		k.tube("silv", PackedVector3Array([p, Vector3(p.x, roof(p.x, p.z), p.z)]), 0.004, 4)
	z.omni(fr * Vector3(0, -0.35, -1.2), Color(0.50, 1.0, 0.92), 0.8, 6.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4})
	z.thing({"id": "harem.winter.dragonfly", "p": c, "kind": "look", "reach": 8.0})


## a web with the dew still on it, before the eastern windows. In the middle of it a cushion: whoever made it is out
static func _web(z: Node3D, k: Cd) -> void:
	var c := Vector3(2.28, 3.25, -30.45)
	var spokes := 19
	var ang: Array = []
	var far: Array = []
	for i in spokes:
		var a := TAU * (i + 0.22 * sin(i * 2.7)) / spokes
		ang.append(a)
		far.append(2.35 + 0.42 * sin(a * 2.0 + 0.7) + 0.24 * sin(i * 1.9))
	var at := func(i: int, t: float) -> Vector3:
		var a: float = ang[i % spokes]
		return c + Vector3(0.10 * sin(a * 3.0) * t * t, sin(a) * float(far[i % spokes]) * t * 1.12, cos(a) * float(far[i % spokes]) * t)
	for i in spokes:
		k.tube("silv", PackedVector3Array([at.call(i, 0.03), at.call(i, 1.0)]), 0.0050, 3)
	var turns := 21
	for q in turns:
		for i in spokes:
			var t0 := 0.10 + 0.84 * (q + float(i) / spokes) / turns
			var t1 := 0.10 + 0.84 * (q + float(i + 1) / spokes) / turns
			var a: Vector3 = at.call(i, t0)
			var b: Vector3 = at.call(i + 1, t1)
			var m := (a + b) * 0.5 + (c - (a + b) * 0.5) * 0.035 - Vector3(0, 0.006, 0)
			k.tube("silv", PackedVector3Array([a, m, b]), 0.0034, 3)
			for u in 2 if q > 6 else 1:
				var p := a.lerp(b, 0.5 if q <= 6 else 0.28 + 0.44 * u)
				k.put(_drop(k, 16.0), Transform3D(Basis.from_scale(Vector3.ONE * (0.046 + 0.028 * fposmod((q * 19 + i * 7 + u * 3) * 0.618, 1.0))), p))
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), c + Vector3(0.10, 0, 0)))
	k.lathe("vt.#3a2458", PackedVector2Array([v2(0.0, 0.0), v2(0.16, 0.015), v2(0.225, 0.065), v2(0.16, 0.115), v2(0.02, 0.105), v2(0.0, 0.085)]), 24)
	k.ball("silv", Vector3(0, 0.10, 0), 0.028, 10)
	for i in 12:
		var a := TAU * i / 12.0
		k.tube("silv", PackedVector3Array([Vector3(cos(a) * 0.03, 0.108, sin(a) * 0.03), Vector3(cos(a) * 0.16, 0.118, sin(a) * 0.16), Vector3(cos(a) * 0.226, 0.068, sin(a) * 0.226)]), 0.004, 4)
	k.pop()
	for i in 5:      # what holds it
		var a: Vector3 = at.call(i * 4, 1.0)
		var o := Vector3(2.98, clampf(a.y + (a.y - c.y) * 0.35, 0.05, 8.2), a.z + (a.z - c.z) * 0.30)
		k.tube("silv", PackedVector3Array([a, o]), 0.0062, 3)
	z.thing({"id": "harem.winter.web", "p": c, "kind": "look", "reach": 4.6})


## one leaf of clover, its root at (0, y, 0), lying out toward the angle a: a heart, folded a little along its middle, with the pale arrow on it
static func _leaflet(p: Cd, a: float, y: float, keys: Array, L: float, W: float) -> void:
	p.push(Transform3D(Basis(Vector3.UP, a), Vector3(0, y, 0)))
	var cs := [-1.0, -0.6, 0.0, 0.6, 1.0]
	var row := func(t: float, vee: float) -> PackedVector3Array:
		var o := PackedVector3Array()
		for c: float in cs:
			var m := 1.0 - absf(c)
			var u := clampf(t + vee * m, 0.0, 1.0)
			var w := W * sin(PI * clampf(0.07 + 0.76 * u, 0.0, 1.0))
			o.append(Vector3(c * w, 0.10 * absf(c) * w / W * 0.8 - 0.20 * L * u * u + 0.02, L * u * (1.0 - (0.15 * m * m + 0.11 * c * c) * u * u * u) + 0.012))
		return o
	p.sheet(keys[0], [row.call(0.0, 0.0), row.call(0.20, 0.05), row.call(0.36, 0.16)], false, -1.0, true)
	p.sheet(keys[1], [row.call(0.36, 0.16), row.call(0.50, 0.16)], false, -1.0, true)
	p.sheet(keys[0], [row.call(0.50, 0.16), row.call(0.78, 0.08), row.call(1.0, 0.0)], false, -1.0, true)
	p.pop()


static func _green(k: Cd) -> void:
	for q: Array in [["clover0", "gz.#2f7f3c", "gz.#a8d08a", 3], ["clover1", "gz.#4f9c3a", "gz.#cfe39a", 3], ["clover4", "gz.#2f7f3c", "gz.#e8efb0", 4]]:
		var p := k.piece(q[0], 34.0)
		p.tube("gz.#6f9c48", PackedVector3Array([Vector3(0.10, 0.0, 0.04), Vector3(0.03, 0.40, 0.02), Vector3(0.0, 0.80, 0.0), Vector3(0.0, 1.0, 0.0)]), [0.020, 0.016, 0.013, 0.012], 5)
		for j in int(q[3]):
			_leaflet(p, TAU * j / float(q[3]) + 0.3, 1.0, [q[1], q[2]], 0.44, 0.27)
	for j in 3:      # grass, that stands by itself
		var p := k.piece("blade%d" % j, 40.0)
		var rows: Array = []
		var lean: float = float([0.24, 0.42, 0.10][j])
		for i in 9:
			var t := i / 8.0
			var w := 0.075 * (0.7 + 0.3 * minf(1.0, t * 5.0)) * maxf(0.02, 1.0 - pow(t, 2.6))
			var y := 2.4 * (t - 0.16 * lean / 0.42 * t * t * t)
			var zz := lean * 2.4 * t * t
			rows.append(PackedVector3Array([Vector3(w, y, zz + 0.030 * (1.0 - t)), Vector3(0.0, y - 0.008, zz), Vector3(-w, y, zz + 0.030 * (1.0 - t))]))
		p.sheet(["gz.#4f9a3c", "gz.#7ab648", "gz.#2f7a3a"][j], rows, false, 1.0, true)
	# a clover's flower
	var f := k.piece("clovhead", 34.0)
	for i in 74:
		var y := 1.0 - 1.72 * (i + 0.5) / 74.0
		var a := i * 2.39996
		var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var up := (d + Vector3(0, 0.75, 0)).normalized()
		f.tube("gz.#d784b4" if y > -0.1 else "gz.#eec6da", PackedVector3Array([d * 0.11, d * 0.15 + up * 0.03, d * 0.165 + up * 0.085]), [0.013, 0.017, 0.004], 4)
	f.ball("gz.#7ab648", Vector3.ZERO, 0.115, 10)
	# a daisy as wide as a cart's wheel: enamel petals round a disc of yellow glass, which is a lamp
	var d2 := k.piece("daisyhead", 0.0)
	for i in 23:
		var rows: Array = []
		for j in 6:
			var t := j / 5.0
			var w := 0.073 * sin(PI * clampf(0.16 + 0.72 * t, 0.0, 1.0)) * (1.0 if t < 0.95 else 0.7)
			var r := 0.13 + (0.47 + 0.03 * sin(i * 2.3)) * t
			var y := 0.03 + (0.012 if i % 2 else 0.0) + 0.05 * sin(PI * 0.5 * t) - 0.11 * t * t + 0.018 * sin(i * 1.7) * t
			rows.append(PackedVector3Array([Vector3(-w, y - 0.012, r), Vector3(0, y + 0.006, r), Vector3(w, y - 0.012, r)]))
		d2.push(Transform3D(Basis(Vector3.UP, TAU * i / 23.0), Vector3.ZERO))
		d2.sheet("gz.#f7f3ea", rows, false, -1.0, true)
		d2.pop()
	d2.lathe("ln.go", PackedVector2Array([v2(0.19, 0.045), v2(0.185, 0.085), v2(0.13, 0.125), v2(0.06, 0.140), v2(0.0, 0.142)]), 26)
	d2.lathe("ln.go", PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.010)]), 22)
	d2.lathe("gz.#4f9a3c", PackedVector2Array([v2(0.03, -0.10), v2(0.07, -0.05), v2(0.10, 0.0), v2(0.11, 0.02)]), 14)
	# a dandelion's clock: silver wire, and at each wire's end a wheel of down
	for q: Array in [["clock", 150, -0.80], ["clockhalf", 150, 0.05]]:
		var p := k.piece(q[0], 0.0)
		p.ball("gz.#c9a86a", Vector3.ZERO, 0.055, 14)
		for i in int(q[1]):
			var y := 1.0 - 1.86 * (i + 0.5) / float(q[1])
			var a := i * 2.39996
			var d := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
			if q[0] == "clockhalf" and d.x * 0.8 + d.y * 0.6 > float(q[2]):
				continue
			_seed(p, d * 0.05, d * (0.47 + 0.02 * sin(i * 3.1)), 0.15)
	_seed(k.piece("seed", 0.0), Vector3(0, -0.30, 0), Vector3(0, 0.10, 0), 0.16)
	k.piece("seed").ball("gz.#8a5a34", Vector3(0, -0.32, 0), 0.016, 6)


## one seed: its wire from a to b, and round b the down
static func _seed(p: Cd, a: Vector3, b: Vector3, r: float) -> void:
	p.tube("silv", PackedVector3Array([a, b]), 0.0024, 3)
	var d := (b - a).normalized()
	var u := d.cross(Vector3(0.3, 0.2, 0.93)).normalized()
	var w := d.cross(u)
	for i in 11:
		var t := TAU * i / 11.0
		var o := u * cos(t) + w * sin(t)
		var s := d.cross(o) * 0.0036
		var e := b + o * r + d * r * 0.42
		p.face("pt.#f6f6f0", PackedVector3Array([b - s, b + s, e]), d)
		p.face("pt.#f6f6f0", PackedVector3Array([b + s, b - s, e]), -d)


## a stem from the ground to under a flower's head, and the head's own frame
static func _stem(k: Cd, foot: Vector3, top: Vector3, tilt: Vector3, r: float, key: String) -> Transform3D:
	var n := (Vector3.UP + tilt).normalized()
	k.tube(key, PackedVector3Array([foot, foot.lerp(top, 0.34) + Vector3((top.x - foot.x) * -0.22, 0, (top.z - foot.z) * -0.22), foot.lerp(top, 0.70) + Vector3((top.x - foot.x) * -0.10, 0, (top.z - foot.z) * -0.10), top - n * 0.16, top]), [r * 1.5, r * 1.15, r, r * 0.9, r * 0.9], 8)
	k.sol_cyl(foot, r * 2.0, 2.0)
	return Transform3D(Basis(Quaternion(Vector3.UP, n)), top)


static func _planting(z: Node3D, k: Cd, ways: Array) -> void:
	var g: RefCounted = z.grow()
	var near: RefCounted = Garden.Near.new(Rect2(X0, Z0, 24.0, 20.0), 0.25)
	for l: PackedVector2Array in ways:
		near.add(l, 3.0)
	var mouth := SNAIL + v2(cos(TURN), -sin(TURN)) * 1.5
	var rings := [[PUDDLE, 2.45], [SNAIL, 1.55], [mouth, 1.05], [TABLE, 2.45], [SWING, 1.15], [BIRDS, 1.65], [FOOT, 1.05], [v2(-6.5, -26.6), 1.0], [v2(1.0, -26.6), 1.0], [v2(-9.5, -26.2), 0.8], [v2(-3.7, -26.2), 0.8]]
	var taken := func(x: float, zz: float, more: float) -> bool:
		if float(near.at(x, zz)) < 0.60 + more:
			return true
		for q: Array in rings:
			if v2(x, zz).distance_to(q[0]) < float(q[1]) + more:
				return true
		return false
	var room := Cd.rect2(X0 + 0.25, Z0 + 0.25, X1 - 0.25, Z1 - 0.25)
	_green(k)
	# the real clover, in the moss, a finger high
	g.bed(["clover", "mossh", "clover", "clover", "tussock"], room, 0.0, 0.62, {"drift": 2.0, "s": 0.8, "keep": func(x: float, y: float) -> bool: return taken.call(x, y, 0.02)})
	var edge := func(x: float, zz: float) -> float: return minf(minf(x - X0, X1 - x), minf(zz - Z0, Z1 - zz))
	g.bed(["fern", "snail", "paddle", "snail", "bromel", "fern", "fan.t", "pitcher"], room, 0.0, 1.25, {"drift": 2.0, "s": 1.75, "keep": func(x: float, y: float) -> bool: return taken.call(x, y, 0.45) or float(edge.call(x, y)) > 1.9})
	# the made one, a hip high, in drifts, with grass standing in it
	var rng := RandomNumberGenerator.new()
	rng.seed = 4111
	var nz := FastNoiseLite.new()
	nz.seed = 9
	nz.frequency = 0.16
	var fours := 0
	for j in 27:
		for i in 33:
			var x := X0 + 0.5 + (i + rng.randf_range(0.08, 0.92)) * 0.70
			var zz := Z0 + 0.5 + (j + rng.randf_range(0.08, 0.92)) * 0.70
			var how := nz.get_noise_2d(x, zz)
			var s := clampf(0.86 + how * 0.9 + rng.randf_range(-0.16, 0.16), 0.42, 1.42)
			var dice := rng.randf()
			if dice >= 0.80 and taken.call(x, zz, 0.95):      # (grass is not let grow by the way)
				dice = 0.5
			if taken.call(x, zz, 0.10 + 0.22 * s) or x > X1 - 0.4 or zz > Z1 - 0.35:
				continue
			if how < -0.16 and dice < 0.65:      # (clearings, where one sees the moss)
				continue
			var bas := Basis(Vector3.UP, rng.randf() * TAU)
			if dice < 0.80:
				var four := fours == 0 and j > 14 and i > 16
				fours += 1 if four else 0
				k.put("clover4" if four else "clover%d" % (rng.randi() % 2), Transform3D((bas * Basis(Vector3.RIGHT, rng.randf_range(-0.10, 0.10))).scaled(Vector3.ONE * s), Vector3(x, -0.02, zz)))
				if four:
					z.thing({"id": "harem.winter.four", "p": Vector3(x, 0.8 * s, zz), "kind": "look", "reach": 2.2})
				elif dice < 0.10:
					var top := Vector3(x + rng.randf_range(-0.2, 0.2), s * rng.randf_range(1.15, 1.6), zz + rng.randf_range(-0.2, 0.2))
					k.tube("gz.#6f9c48", PackedVector3Array([Vector3(x, 0, zz), Vector3(x, 0, zz).lerp(top, 0.6) + Vector3(0.03, 0, -0.02), top]), [0.022, 0.016, 0.014], 5)
					k.put("clovhead", Transform3D(Basis(Vector3.UP, dice * 60.0).scaled(Vector3.ONE * rng.randf_range(0.9, 1.35)), top + Vector3(0, 0.10, 0)))
			else:
				for q in 3 + rng.randi() % 3:
					k.put("blade%d" % (rng.randi() % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, 1.0, 1.0) * rng.randf_range(0.55, 1.15)), Vector3(x + rng.randf_range(-0.16, 0.16), -0.03, zz + rng.randf_range(-0.16, 0.16))))
	# daisies for parasols, their faces to the north, where the sun is; at night they are the lamps
	for q: Array in [[-10.9, -28.0, 2.9, 1.25], [-12.2, -27.4, 3.5, 1.0], [-5.6, -32.9, 2.7, 1.1], [-12.2, -43.6, 3.7, 1.45], [-6.0, -42.6, 3.2, 1.2], [1.2, -39.8, 3.4, 1.3], [-0.6, -43.8, 2.8, 1.05], [-19.4, -39.6, 3.3, 1.35], [-14.6, -29.4, 3.6, 1.2], [-2.4, -28.0, 2.6, 0.95], [-10.4, -33.4, 3.0, 1.1], [-16.2, -40.0, 2.7, 1.0]]:
		var top := Vector3(float(q[0]) + 0.3 * sin(float(q[1]) * 3.0), q[2], float(q[1]) - 0.35)
		var fr := _stem(k, Vector3(q[0], 0, q[1]), top, Vector3(0.22 * sin(float(q[0]) * 2.0), 0.0, -0.42), 0.030, "gz.#5f9440")
		k.put("daisyhead", Transform3D(fr.basis.scaled(Vector3.ONE * float(q[3])), fr.origin))
		if q[3] >= 1.1:
			z.omni(fr * Vector3(0, -0.34, 0), Color(1.0, 0.88, 0.50), 0.85, 5.6, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.5})
	# the clocks; at one of them somebody has blown
	for q: Array in [[-19.7, -34.2, 2.5, 1.0], [-10.2, -44.2, 3.0, 1.25], [-5.2, -28.9, 2.2, 0.85], [1.6, -37.9, 2.7, 1.1], [-13.0, -40.9, 2.1, 0.80], [-8.0, -32.0, 2.4, 1.1]]:
		var blown: bool = q[0] == -8.0
		var top := Vector3(float(q[0]) + 0.16, q[2], float(q[1]) + 0.10)
		var fr := _stem(k, Vector3(q[0], 0, q[1]), top, Vector3(0.05, 0, 0.03), 0.026, "gz.#8a9c50")
		k.put("clockhalf" if blown else "clock", Transform3D(Basis(Vector3.UP, float(q[1])).scaled(Vector3.ONE * float(q[3])) if not blown else Basis(Vector3.UP, 2.6).scaled(Vector3.ONE * float(q[3])), fr.origin + Vector3(0, 0.05, 0)))
		if blown:
			z.thing({"id": "harem.winter.clock", "p": top, "kind": "look", "reach": 3.4})
			for i in 15:      # they have got as far as that; they hang on hairs
				var t := 0.14 + 0.058 * i
				var p := top + Vector3(-7.4 * t, 1.1 * t + 0.9 * sin(i * 2.4) * t + 0.2, -2.6 * t + 1.7 * sin(i * 1.3) * t)
				k.put("seed", Transform3D(Basis(Vector3.BACK, 0.5 + 0.5 * sin(i * 1.9)) * Basis(Vector3.RIGHT, 0.4 * sin(i * 2.7)), p))
				k.tube("silv", PackedVector3Array([p + Vector3(0, 0.1, 0), Vector3(p.x, roof(p.x, p.z) - 0.05, p.z)]), 0.0012, 3)
	# what is only as large as it is: flowers in the moss by the way
	for i in 60:
		var l: PackedVector2Array = ways[i % 3]
		var j := (i * 13 + 5) % (l.size() - 2)
		var n := (l[j + 1] - l[j]).normalized().orthogonal() * (1.0 if i % 2 else -1.0)
		var p := l[j] + n * rng.randf_range(0.70, 1.05)
		if absf(p.x - X0) > 0.4 and p.y < Z1 - 0.5:
			g.put(["cup.vi", "cup.wh", "bloom", "cup.bl", "cup.mg"][(i / 5) % 5], Vector3(p.x, 0.0, p.y), INF, rng.randf_range(0.8, 1.2))
	for q: Array in [["cobra", -19.7, -36.6, 2.4], ["cobra", -20.1, -35.4, 2.0], ["claw", -13.4, -27.0, 2.2], ["spiral", -10.0, -34.4, 1.8]]:
		g.put(q[0], Vector3(q[1], 0.0, q[2]), float(q[1]) * 1.7, q[3])
	# toadstools as tall as a man, with a lamp under each
	for q: Array in [[-18.6, -44.3, 1.55], [-16.4, -44.8, 1.20], [-20.0, -42.2, 1.30], [-17.6, -42.4, 0.90], [-15.0, -43.0, 0.72], [1.9, -44.9, 1.0]]:
		g.put("mooncap", Vector3(q[0], 0.0, q[1]), float(q[0]), q[2])
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.16 * float(q[2]), 1.6)
	for q: Array in [[-18.2, 1.5, -43.4], [-15.8, 1.1, -44.0]]:
		z.omni(Vector3(q[0], q[1], q[2]), Color(1.0, 0.70, 0.86), 0.9, 5.5, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.5})
	# and what hangs down from the veins
	for i in 18:
		var p := vein(i % 10, -1.0 if (i / 10) % 2 else 1.0, 0.18 + 0.70 * fposmod(i * 0.618, 1.0))
		if p.x < X0 + 0.6 or absf(p.y - ZM) > 9.4:
			continue
		g.put(["lure", "trumpetflower", "curtain2", "lure", "trumpetflower"][i % 5], Vector3(p.x, roof(p.x, p.y) - 0.10, p.y), i * 1.3, [2.6, 2.8, 1.5, 2.2, 3.2][i % 5])
