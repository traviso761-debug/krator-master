extends RefCounted
## THE ROOM OF DREAMS (second draft, 2026-12-27). Floor, walls, beds and doors had all been one blue, and nobody lay in it. Now there is a tent in the room: thirty-six gores of
## linen from the eave to a silver ring, and linen down the walls, dipped by lengths in the laundry's vats, night overhead and hardly blue at the hem; under it black wood and black
## felt, white beds, one lamp of stars and one warm candle where the dreams are written down. Four of the Azure Dream sleep here for the house (cd_sim_plan.gd `dreamer`).
## Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const COTS := [0.0, 42.0, 138.0, 180.0, 222.0, 318.0]      # how the couches lie round the lamp
const EAVE := 4.26
const HEM := 1.17
const CROWN := 6.10
const RING := 0.42
const HIGH := 2.78      # the lamp of stars
const GORES := [10, 8, 10, 8]
const BLACK := "wd.#1c191b"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D, stars: Texture2D) -> void:
	var k: Cd = z.k
	var door := {"orders": [[0.07, -0.05, "silv"], [0.20, 0.05, BLACK], [0.05, 0.05, "silv"]], "rev": "ta.bl"}
	var r := Rooms.dress(z, "wheel.blue", {
		"floor": {"key": "rp.#25252d", "border": [[0.35, "blk"], [0.03, "silv"]]},
		"bands": [[0.0, 0.14, "blk"], [0.14, 1.02, BLACK], [1.02, 1.05, "silv", 0.012], [1.05, 99.0, "lw.#1c2540"]], "wall_h": 4.6, "at": {"wheel.hub": {"h": 4.05}},
		"door": {"g": door, "h": door}, "wall": []})
	Rooms.shade_top(z, r["poly"], float(r["y"]) + float(r["h"]) + 0.45)
	var c: Vector2 = r["c"]
	var lamp := Vector3(c.x, 0.0, c.y)
	_panels(z, r)
	_tent(k, r["poly"], c)
	_walls(z, r)
	# the floor under the lamp: white felt, so that one sees on it what the lamp throws, and a black stone in the middle of that
	k.push(Transform3D(Basis.IDENTITY, lamp))
	k.band("felt.w", Cd.ring(64, 2.92), Cd.ring(64, 1.51), 0.012)
	k.lathe("felt.w", PackedVector2Array([v2(2.92, 0.0), v2(2.925, 0.006), v2(2.92, 0.012)]), 64)
	k.flat("blk", Cd.ring(48, 1.45), 0.012)
	k.band("silv", Cd.ring(48, 1.51), Cd.ring(48, 1.44), 0.0135)
	_lamp(k)
	k.pop()
	var o: Light3D = z.omni(lamp + Vector3(0, HIGH, 0), Color(0.84, 0.90, 1.0), 17.0, 10.0, {"shadow": true, "cube": false, "size": 0.0, "gi": 1.0, "fog": 0.25, "spec": 0.4, "name": "Stars", "raw": true})
	o.light_projector = stars
	# six couches, three a side, their heads to the walls and their feet to the lamp; between them the way to the garden stays free (he is carried through here)
	for j in 6:
		var a := deg_to_rad(COTS[j])
		var out := Vector3(cos(a), 0, sin(a))
		var at := lamp + out * 3.92
		var turn := atan2(-out.x, -out.z)      # (a bed's foot lies to its +z)
		k.put(couch(k, j), Transform3D(Basis(Vector3.UP, turn), at))
		k.push(Transform3D(Basis(Vector3.UP, turn), at))
		k.sol_box(-0.50, 0.0, -1.08, 0.50, 0.46, 1.06)
		if j in [1, 2, 4]:
			k.put(Sets.slippers(k, ["vt.#23242c", "da.#8f8c86", "vt.#20325c"][j % 3]), Transform3D(Basis(Vector3.UP, 0.3 + j), Vector3(0.74, 0.0, 0.35)))
		k.pop()
		z.bed(at + Vector3(0, 0.475, 0) - out * 0.02, -out)
	for j in 4:      # and for whoever writes the dreams down, a cushion between their feet
		var a := deg_to_rad([21.0, 159.0, 201.0, 339.0][j])
		Sets.put(z, r, Parts.cushion(k, ["vt.#23242c", "da.#8f8c86", "vt.#23242c", "da.#8f8c86"][j], 0.5, 0.5, 0.17), cos(a) * 2.35, sin(a) * 2.35, rad_to_deg(-a) + 7.0 * sin(j * 2.7), 0.012)
	Rooms.furnish(z, r, [["xanadu_works_scribe_desk", 5.2, 4.2, -120.0], ["xanadu_common_stool", 4.45, 3.7, 20.0], ["xanadu_court_incense_burner", -2.05, 0.0, 0.0]])
	Sets.stand(z, r, 6.05, 3.45, 1.12, 1.15, 5.0, {"key": "silv"})
	# the dreams of all the years there have been dreams here, along the wall by the garden door
	Sets.on(z, r, 2, func(_L: float) -> void:
		for x: float in [3.25, 4.95]:
			k.put(Craft.bookcase(k, 1.62, 0.92, 2, 17 + int(x), {"wood": "blkw", "d": 0.30, "keys": ["le.#20263c", "le.#2d3a5c", "le.#8f897c", "le.#141722", "le.#3c4a70", "le.#5d6478"]}), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.02)))
			k.sol_box(x - 0.81, 0.0, 0.0, x + 0.81, 0.92, 0.34))
	for q: Array in [[-6.1, 5.4], [-6.1, -5.3]]:
		Sets.pot(z, r, "night", q[0], q[1], 0.62, "gz.#1a1c24", "silv", 0.9)
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(14.2, 6.8, 12.7), {"box": true, "interior": true, "off": Vector3(0, -1.4, 0.6)})
	z.thing({"id": "wheel.dreams", "p": Rooms.p3(r, 5.2, 1.0, 4.2), "kind": "read"})
	z.thing({"id": "wheel.starlamp", "p": lamp + Vector3(0, HIGH - 0.2, 0), "kind": "look", "reach": 3.4})


## the black wood below: panels as wide as a stride, a thin silver line in each
static func _panels(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	for j in 4:
		Sets.on(z, r, j, func(L: float) -> void:
			for u: Vector2 in _free(j, L):
				var n := maxi(1, roundi((u.y - u.x) / 0.92))
				var w := (u.y - u.x) / n
				for i in n:
					var f := Cd.rect2(u.x + w * i + 0.07, 0.25, u.x + w * (i + 1) - 0.07, 0.92)
					k.mould(BLACK, f, PackedVector2Array([v2(0.0, 0.0), v2(0.004, 0.018), v2(0.022, 0.024), v2(0.036, 0.010), v2(0.040, 0.0)]), true)
					k.mould("silv", Cd.inset(f, 0.030), PackedVector2Array([v2(-0.0025, 0.001), v2(0.0025, 0.001)]), true))


## what a wall has between its door and its corners
static func _free(j: int, L: float) -> Array:
	var d: float = [2.20, 0.0, 1.80, 0.0][j]
	return [v2(-L * 0.5 + 0.04, L * 0.5 - 0.04)] if d == 0.0 else [v2(-L * 0.5 + 0.04, -d), v2(d, L * 0.5 - 0.04)]


## the linen down the walls, in lengths, each on its own dip, with silver to weigh its hem
static func _walls(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var id := 1
	for j in 4:
		for u: Vector2 in _free(j, (r["poly"][j] as Vector2).distance_to(r["poly"][(j + 1) % 4])):
			var n := maxi(1, roundi((u.y - u.x) / 1.75))
			var w := (u.y - u.x) / n
			for i in n:
				var no := id
				id += 1
				Sets.on(z, r, j, func(_L: float) -> void:
					var x0 := u.x + w * i
					var rng := RandomNumberGenerator.new()
					rng.seed = 700 + no
					var folds := roundi(w / 0.21)
					var ph := rng.randf() * TAU
					var f := func(s: float, t: float) -> Vector3:      # (s across, t up from the hem)
						var a := s * folds * TAU + ph + 0.5 * sin(s * 9.0 + no)
						var d := (0.024 + 0.014 * (1.0 - t)) * sin(a) + 0.006 * sin(a * 2.0 + t * 3.0)
						return Vector3(x0 + w * s + 0.012 * sin(a + 1.4), HEM + (EAVE - HEM + 0.06) * t + 0.004 * sin(a), 0.062 + d)
					_sheet(k, f, 10.0 * no, w * 1.2, EAVE - HEM, folds * 6, 6)
					for g in folds:
						var p: Vector3 = f.call((g + 0.5) / folds, 0.0)
						k.ball("silv", p + Vector3(0, -0.012, 0), 0.011, 8, 1.2))


## one length of it: UV as the shader has it (metres across in its own ten, metres above the hem)
static func _sheet(k: Cd, f: Callable, u0: float, wide: float, high: float, nx: int, ny: int, v0 := 0.0) -> void:
	var b := k.buf("dip")
	var base := b.v.size()
	var P: Array = []
	for j in ny + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			row.append(f.call(float(i) / nx, float(j) / ny))
		P.append(row)
	for j in ny + 1:
		for i in nx + 1:
			var r: PackedVector3Array = P[j]
			var du := r[mini(i + 1, nx)] - r[maxi(i - 1, 0)]
			var dv: Vector3 = (P[mini(j + 1, ny)] as PackedVector3Array)[i] - (P[maxi(j - 1, 0)] as PackedVector3Array)[i]
			var n := (k.xf.basis * du.cross(dv)).normalized()
			var t := (k.xf.basis * du).normalized()
			b.v.append(k.xf * r[i])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(v2(u0 + 0.2 + float(i) / nx * wide, v0 + float(j) / ny * high))
	for j in ny:
		for i in nx:
			var a := base + j * (nx + 1) + i
			for tri: Array in [[a, a + 1, a + nx + 2], [a, a + nx + 2, a + nx + 1]]:
				var cw := (b.v[tri[1]] - b.v[tri[0]]).cross(b.v[tri[2]] - b.v[tri[0]]).dot(b.n[tri[0]]) < 0.0
				b.i.append_array(PackedInt32Array([tri[0], tri[1], tri[2]] if cw else [tri[0], tri[2], tri[1]]))


## overhead: each gore hangs in its own belly between two silver cords, from the walls up to the ring
static func _tent(k: Cd, room: PackedVector2Array, c: Vector2) -> void:
	var poly := Cd.inset(room, 0.02)
	var id := 40
	for j in 4:
		var a := poly[j]
		var b := poly[(j + 1) % 4]
		var n: int = GORES[j]
		for i in n:
			var p0 := a.lerp(b, float(i) / n)
			var p1 := a.lerp(b, float(i + 1) / n)
			var q0 := c + (p0 - c).normalized() * RING
			var q1 := c + (p1 - c).normalized() * RING
			var no := id
			id += 1
			var at := func(s: float, t: float) -> Vector3:
				var p := p0.lerp(p1, s).lerp(q0.lerp(q1, s), t)
				var belly := (0.17 + 0.03 * sin(no * 2.3)) * sin(PI * s) * pow(1.0 - t, 0.8)
				return Vector3(p.x, lerpf(EAVE, CROWN, t) - 0.40 * sin(PI * t) * (1.0 - 0.30 * t) - belly, p.y)
			_sheet(k, func(s: float, t: float) -> Vector3: return at.call(1.0 - s, t), 10.0 * no, p0.distance_to(p1), 5.0, 8, 12, 3.4)
			var cord := PackedVector3Array()
			for g in 13:
				cord.append((at.call(0.0, g / 12.0) as Vector3) + Vector3(0, -0.004, 0))
			k.tube("silv", cord, 0.0055, 5)
	# the rail it is all tied to, with a hem of points over the linen of the walls
	k.sweep(BLACK, poly, PackedVector2Array([v2(0.0, -0.03), v2(0.05, -0.03), v2(0.05, 0.05), v2(0.0, 0.05)]), EAVE, {"closed": true})
	k.sweep("silv", poly, PackedVector2Array([v2(0.0, -0.05), v2(0.055, -0.05), v2(0.060, -0.040), v2(0.055, -0.03), v2(0.0, -0.03)]), EAVE, {"closed": true})
	for j in 4:
		var a := poly[j]
		var b := poly[(j + 1) % 4]
		var d := (b - a).normalized()
		var m := (a + b) * 0.5
		var n2 := v2(-d.y, d.x) * signf(v2(-d.y, d.x).dot(c - m))
		var n := roundi(a.distance_to(b) / 0.25)
		var w := a.distance_to(b) / n
		for i in n:
			var p := a + d * w * (i + 0.5) + n2 * 0.125
			var h := 0.30 + (0.05 if i % 2 == 0 else 0.0)
			var e := d * w * 0.5
			var P := [Vector3(p.x - e.x, EAVE - 0.045, p.y - e.y), Vector3(p.x + e.x, EAVE - 0.045, p.y + e.y), Vector3(p.x + e.x, EAVE - h * 0.62, p.y + e.y), Vector3(p.x, EAVE - h, p.y), Vector3(p.x - e.x, EAVE - h * 0.62, p.y - e.y)]
			for s: float in [1.0, -1.0]:
				k.face("da.#0f1530", PackedVector3Array(P), Vector3(n2.x, 0, n2.y) * s)
			k.tube("silv", PackedVector3Array([P[2], P[3], P[4]]), 0.0035, 5)
			k.ball("silv", (P[3] as Vector3) + Vector3(0, -0.010, 0), 0.011, 8, 1.0)
	k.lathe_at("silv", c, PackedVector2Array([v2(RING + 0.05, CROWN + 0.06), v2(RING + 0.06, CROWN - 0.01), v2(RING + 0.02, CROWN - 0.05), v2(RING - 0.03, CROWN - 0.03), v2(RING - 0.03, CROWN + 0.06)]), 40)
	k.flat("nstar", Cd.ring(24, RING, c), CROWN + 0.05, false)


## the lamp of stars: a ball of milky glass in a silver hoop, on three wires; under it a pan for what drips
static func _lamp(k: Cd) -> void:
	k.ball("g.egg", Vector3(0, HIGH, 0), 0.205, 32, 1.0)
	k.lathe("silv", PackedVector2Array([v2(0.204, HIGH - 0.016), v2(0.219, HIGH - 0.012), v2(0.219, HIGH + 0.012), v2(0.204, HIGH + 0.016)]), 36)
	k.lathe("silv", PackedVector2Array([v2(0.0, HIGH - 0.345), v2(0.012, HIGH - 0.340), v2(0.016, HIGH - 0.325), v2(0.006, HIGH - 0.300), v2(0.030, HIGH - 0.268), v2(0.110, HIGH - 0.225), v2(0.118, HIGH - 0.212), v2(0.104, HIGH - 0.216), v2(0.0, HIGH - 0.236)]), 24)
	k.lathe("silv", PackedVector2Array([v2(0.070, HIGH + 0.192), v2(0.088, HIGH + 0.205), v2(0.074, HIGH + 0.225), v2(0.030, HIGH + 0.250), v2(0.0, HIGH + 0.255)]), 20)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("silv", PackedVector3Array([d * 0.115 + Vector3(0, HIGH - 0.215, 0), d * 0.219 + Vector3(0, HIGH, 0), d * 0.05 + Vector3(0, CROWN - 0.10, 0)]), 0.0035, 5)
		k.ball("silv", d * 0.221 + Vector3(0, HIGH, 0), 0.010, 8, 1.0)


## a couch for one: a low frame of black wood with a silver edge, a white mattress, a pillow, a length of damask over the foot. Its head at -z
static func couch(k: Cd, j: int) -> String:
	var nm := "dreamcouch_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for x: float in [-0.43, 0.43]:
		for y: float in [-0.98, 0.98]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, y)))
			p.lathe(BLACK, PackedVector2Array([v2(0.030, 0.0), v2(0.034, 0.02), v2(0.022, 0.06), v2(0.030, 0.17), v2(0.036, 0.20)]), 14)
			p.pop()
	p.bx(BLACK, -0.49, 0.20, -1.06, 0.49, 0.315, 1.04, 0.012, "")
	p.sweep("silv", Cd.rect2(-0.49, -1.06, 0.49, 1.04), PackedVector2Array([v2(0.0, 0.252), v2(0.006, 0.255), v2(0.006, 0.267), v2(0.0, 0.270)]), 0.0, {"closed": true})
	p.bx(BLACK, -0.49, 0.315, -1.10, 0.49, 0.74, -1.05, 0.012, "b")      # the head's board
	p.bx("silv", -0.40, 0.655, -1.048, 0.40, 0.661, -1.044, 0.0, "n")
	p.bx("ln.#a3a39f", -0.455, 0.315, -1.03, 0.455, 0.445, 1.00, 0.045, "b")
	p.put_flat(Parts.pillow(k, "ln.#b4b3ac", 0.62, 0.38, 0.10), Transform3D(Basis(Vector3.UP, 0.04 * sin(j * 2.1)), Vector3(0.0, 0.443, -0.80)), k)
	# over the foot of it a length of the same night as overhead, down on both sides
	var f := func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 1.22
		var over := absf(x) - 0.462
		var y := 0.4495 if over <= 0.0 else 0.4495 - over
		return Vector3(clampf(x, -0.468, 0.468), y + 0.0015 * sin(u * 31.0 + j), 0.50 + 0.44 * v + 0.010 * sin(u * 7.0 + j * 1.9))
	Parts.cloth(p, "da.#16214a", 1.22, 0.44, 24, 4, f, true, true)
	return nm
