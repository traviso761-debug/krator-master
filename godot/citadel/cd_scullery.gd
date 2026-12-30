extends RefCounted
## THE SCULLERY (kitchen.wash). Whatever breaks in this house is set into its walls, next to the last piece (shaders/cd_shards.gdshader). The walls are full, so they have begun on
## the vaults, from the springing upward, and have got as far as one reaches from a trestle.
##   the long trough    from one pillar to the other: it comes in at the upper end, goes out over a lip at the lower and on along the floor, between two rows of sherds, to the
##                      door on the Chasm and through it
##   the city of plates (note kitchen/plates) towers with streets between; what the house eats from now, all eight sets of it (cd_ware.gdshader)
##   the racks          two hundred of them on edge, a hand's breadth of air between any two
## The floor never dries (cd_wet.gdshader)
const Cd := preload("res://citadel/cd_kit.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Old := preload("res://citadel/cd_old.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const COOL := Color(0.86, 0.92, 1.0)
const EVE := {"role": {"role": "eve", "by": 0.0}}
const MZ := 12.6                         # the line of the two pillars, and of the trough
const HEAD := 5.92                       # its upper end
const FOOT := 11.30                      # and its lower one
const LIP := 0.76                        # how high the water stands in it
const RUN := [[10.75, 13.44], [10.75, 16.0], [18.52, 16.0]]      # what becomes of it
const RACKS := [0.5, 10.9]               # where the two begin, along the south wall
const LONG := 2.86


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var WALLS := {"old": 0.88, "keys": ["kit.w"], "lime": "shards", "e": 0.8, "reach": 6.5, "lamps": {}, "seed": 909}
	Old.room(z, "kitchen.wash", {"xs": [-1.8, 5.1333, 12.0667, 19.0], "zs": [6.2, 12.6, 19.0], "y": 2.9, "rise": Vector2(1.45, 1.45), "wall": WALLS, "floor": "wet.f", "col": "kit.w", "vault": {"n": 16, "key": "shards.v", "rib": "kit.w"}, "skip": ["street.smoke"],
		"more": {
			1: [{"x": 8.6 - 12.6, "y": 0.60, "w": 1.5, "h": 2.2, "head": "flat", "orders": [[0.18, -0.05, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.p", "open": true},
				{"x": 12.0 - 12.6, "y": 1.30, "w": 1.1, "h": 1.7, "head": "trap", "orders": [[0.18, -0.05, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.p", "open": true},
				{"x": 16.0 - 12.6, "y": 0.14, "door": true, "w": 2.4, "h": 2.6, "head": "round", "n": 14, "orders": [[0.22, -0.06, "old.d"]], "rev": "old.d", "deep": 2.35, "sill": "old.d", "shut": false, "open": true}],
			3: [Old.lamp(3.6).merged({"x": 3.6})]}})
	k.sol_box(18.0, -0.2, 14.8, 21.4, 0.14, 17.2)
	k.bx("old.d", 18.55, 0.0, 14.75, 19.02, 0.14, 17.25, 0.02, "be")
	z.bounce(Vector3(8.6, 2.9, 12.6), Vector3(21.4, 6.4, 13.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.8})
	z.probe(Vector3(8.6, 2.8, 12.6), Vector3(20.8, 6.2, 12.8), {"box": true, "interior": true, "off": Vector3(0.4, -0.4, 3.0), "ambc": Color(0.70, 0.71, 0.70), "ambe": 0.12})
	for q: Array in [[8.6, 1.7, 1.4, 2.0, 1.7], [12.0, 2.15, 1.0, 1.5, 1.1], [16.0, 1.5, 2.2, 2.4, 2.1]]:
		z.area(Vector3(18.92, q[1], q[0]), Vector3(-1, -0.12, 0).normalized(), q[2], q[3], COOL, q[4], 24.0, {"role": "day", "spec": 0.16, "fog": 0.4})
	z.omni(Vector3(8.0, 3.7, 12.6), COOL, 1.5, 15.0, {"role": "day", "spec": 0.0, "fog": 0.0, "att": 0.6})      # (what the pale stone gives back: without it the towers are lit from the floor only)
	z.glass_sun("Wash0", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.3, 1.5, 16.0)), 2.3, 2.5, "gl_open", 70.0, Vector3(-1.8, 0.0, 6.2), Vector3(19.0, 5.6, 19.0), {"k": 0.0008, "mean": Color(1.0, 0.86, 0.68), "back": 0.4, "back_r": 8.0, "sat": 1.0, "spec": 0.0})
	z.glass_sun("Wash1", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(21.3, 1.7, 8.6)), 1.5, 2.2, "gl_open", 70.0, Vector3(-1.8, 0.0, 6.2), Vector3(19.0, 5.6, 19.0), {"k": 0.0008, "mean": Color(1.0, 0.86, 0.68), "back": 0.4, "back_r": 8.0, "sat": 1.0, "spec": 0.0})
	for q: Array in [[1.6, 9.4], [8.6, 15.8]]:
		k.put(Old.hoop(k, 2.0, 0.40, "g.flame"), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 5.72, q[1])))
		z.omni(Vector3(q[0], 3.5, q[1]), Old.WARM, 2.0, 11.0, {"spec": 0.5, "fog": 0.6, "flick": 0.15, "size": 0.2, "role": "eve", "by": 0.45})
	_city(z, k)
	_trough(z, k)
	_basins(z, k)
	_racks(z, k)
	_trestle(z, k)
	_hatch(z, k)


# ------------------------------------------------------------------ plates
## one of them, face up, y the table it stands on, q its radius. whole: it is the topmost, and one sees into it
static func plate(p: Cd, ware: int, c: Vector2, y: float, q: float, seg := 16, whole := true) -> void:
	if whole:
		glazed(p, ware, c, PackedVector2Array([v2(0.0, y + 0.0035), v2(q * 0.56, y + 0.0035), v2(q * 0.57, y), v2(q * 0.61, y), v2(q * 0.63, y + 0.0040), v2(q, y + 0.0135), v2(q, y + 0.0135), v2(q, y + 0.0180), v2(q * 0.88, y + 0.0152),
			v2(q * 0.66, y + 0.0098), v2(q * 0.58, y + 0.0082), v2(0.0, y + 0.0078)]), q, 6, seg)
	else:      # (of those below one sees the rims, and a little way in between two)
		glazed(p, ware, c, PackedVector2Array([v2(q * 0.58, y - 0.0120), v2(q * 0.62, y + 0.0040), v2(q, y + 0.0135), v2(q, y + 0.0135), v2(q, y + 0.0180), v2(q * 0.60, y + 0.0092)]), q, 3, seg)


## turned, and painted as its set is: up to the point `from` of its profile it is seen from below
static func glazed(p: Cd, ware: int, c: Vector2, prof: PackedVector2Array, q: float, from: int, seg := 16) -> void:
	var key := "ware.%d" % ware
	var b: Variant = p.buf(key)
	var n0: int = b.v.size()
	p.lathe_at(key, c, prof, seg)
	var m := prof.size()
	for i in range(n0, b.v.size()):
		var j := (i - n0) % m
		var a := TAU * int((i - n0) / m) / seg
		var rho := prof[j].x / q
		b.u[i] = v2(cos(a) * rho + (4.0 if j < from else 0.0), sin(a) * rho)


## plate on plate, none quite over the one below; every so often somebody has put down a pile of another set, or of a smaller kind
static func stack(k: Cd, r: float, n: int, sort := 0) -> String:
	var nm := "plates_%d_%d_%d" % [int(r * 1000), n, sort]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7 + int(r * 1000) + sort * 331
	var y := 0.0
	var c := v2(0, 0)
	var q := r
	var ware: int = [0, 5, 3, 0, 1, 6, 0, 2, 5, 3][(sort + n) % 10]
	for j in n:
		if j > 0 and rng.randf() < 0.085:
			ware = [0, 0, 5, 3, 1, 6, 2, 5, 4, 0, 7][rng.randi() % 11]
			if rng.randf() < 0.6:
				q = maxf(0.115, q * rng.randf_range(0.82, 0.94))
		c = c * 0.86 + v2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * 0.0045
		plate(p, ware, c, y, q, 16, j == n - 1)
		y += rng.randf_range(0.0185, 0.0215)
	return nm


## bowls, one in the other
static func bowls(k: Cd, r: float, n: int, sort := 0) -> String:
	var nm := "bowls_%d_%d_%d" % [int(r * 1000), n, sort]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var ware: int = [5, 0, 6, 1, 3][sort % 5]
	for j in n:
		var y := 0.030 * j
		var c := v2(sin(j * 2.4 + sort), cos(j * 1.7 + sort)) * 0.0035
		var lo := [v2(r * 0.42, y), v2(r * 0.44, y + 0.012), v2(r * 0.80, y + 0.040)] if j == 0 else [v2(r * 0.88, y + 0.034), v2(r * 0.90, y + 0.038), v2(r * 0.93, y + 0.046)]
		var prof := PackedVector2Array(lo)
		prof.append_array(PackedVector2Array([v2(r * 0.985, y + 0.066), v2(r, y + 0.074), v2(r, y + 0.074), v2(r * 0.985, y + 0.077), v2(r * 0.93, y + 0.066)]))
		if j == n - 1:
			prof.append_array(PackedVector2Array([v2(r * 0.74, y + 0.036), v2(r * 0.40, y + 0.018), v2(0.0, y + 0.014)]))
		glazed(p, ware, c, prof, r, 5, 18)
	return nm


## a tureen with its lid on
static func tureen(k: Cd, sort: int) -> String:
	var nm := "tureen_%d" % sort
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	var key: String = ["gz.#a9aca6", "gz.#55231f", "gz.#7f9a86"][sort]
	p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.090, 0.016), v2(0.150, 0.060), v2(0.168, 0.120), v2(0.158, 0.165), v2(0.170, 0.172), v2(0.170, 0.180), v2(0.150, 0.186), v2(0.120, 0.214), v2(0.060, 0.236), v2(0.022, 0.242), v2(0.018, 0.256), v2(0.030, 0.270), v2(0.022, 0.284), v2(0.0, 0.288)]), 24)
	for s: float in [-1.0, 1.0]:
		p.tube(key, PackedVector3Array([Vector3(s * 0.160, 0.128, -0.035), Vector3(s * 0.200, 0.135, -0.022), Vector3(s * 0.200, 0.135, 0.022), Vector3(s * 0.160, 0.128, 0.035)]), 0.011, 8, true)
	return nm


## plates by the tower: streets between, and highest in the middle, as in a town
static func _city(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4000
	var heights := [12, 18, 26, 34, 42, 52]
	for q: Array in [[0.5, 7.5, 10, 4], [0.5, 14.1, 10, 3], [12.6, 8.6, 7, 4]]:      # (its corner, how many streets each way)
		var x0: float = q[0]
		var z0: float = q[1]
		var nx: int = q[2]
		var nz: int = q[3]
		var W := 0.50 * nx + 0.24
		var D := 0.50 * nz + 0.24
		k.bx("oak", x0, 0.30, z0, x0 + W, 0.38, z0 + D, 0.015)
		k.bx("old.d", x0 + 0.10, 0.0, z0 + 0.10, x0 + W - 0.10, 0.302, z0 + D - 0.10, 0.02, "tb")
		k.sol_box(x0, 0.0, z0, x0 + W, 0.38, z0 + D)
		k.sol_box(x0 + 0.2, 0.3, z0 + 0.2, x0 + W - 0.2, 1.2, z0 + D - 0.2)
		for i in nx:
			for j in nz:
				if i == nx / 2 or (nz > 3 and j == 1 and i > nx / 2):
					continue
				var far := absf(i - nx / 2.0) / nx + absf(j - nz / 2.0) / nz
				var at := Vector3(x0 + 0.37 + 0.50 * i + rng.randf_range(-0.02, 0.02), 0.381, z0 + 0.37 + 0.50 * j + rng.randf_range(-0.02, 0.02))
				var turn := Basis(Vector3.UP, rng.randf() * TAU)
				var dice := rng.randf()
				if dice < 0.17:
					for e in 3:      # (three little towers where one big one would stand)
						k.put(bowls(k, 0.075, [6, 9, 13][(i + j + e) % 3], (i + j * 2 + e) % 5), Transform3D(turn, at + turn * Vector3(cos(e * 2.094) * 0.105, 0.0, sin(e * 2.094) * 0.105)))
				elif dice < 0.24:
					k.put(tureen(k, (i + j) % 3), Transform3D(turn, at))
				elif dice > 0.96:
					continue
				else:
					var h: int = heights[clampi(int(6.2 - 7.0 * far + rng.randf_range(-1.6, 1.6)), 0, 5)]
					k.put(stack(k, [0.205, 0.180, 0.155][rng.randi() % 3], h, rng.randi() % 2), Transform3D(turn * Basis(Vector3.RIGHT, rng.randf_range(-0.008, 0.008)), at))
	z.thing({"id": "kitchen.plates", "p": Vector3(3.2, 1.2, 9.7), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ water
static func _trough(z: Node3D, k: Cd) -> void:
	const HALF := 0.66
	var mid := (HEAD + FOOT) * 0.5
	for s: float in [-1.0, 1.0]:      # its two long sides, faced with sherds, and a rim of the old stone that is hollow where the forearms lie
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(mid, 0.0, MZ + s * HALF)))
		var L := (FOOT - HEAD) * 0.5
		k.skin("shards.t", -L, L, 0.10, 0.745, [], 0.0)
		k.bx("old.d", -L, 0.0, -0.10, L, 0.10, 0.025, 0.012, "nb")
		k.pop()
		k.bx("old.p", HEAD, 0.745, minf(MZ + s * HALF, MZ + s * (HALF - 0.13)) - 0.02, FOOT, 0.835, maxf(MZ + s * HALF, MZ + s * (HALF - 0.13)) + 0.02, 0.028)
		k.quad("old.d", Vector3(HEAD, 0.46, MZ + s * (HALF - 0.12)), Vector3(FOOT, 0.46, MZ + s * (HALF - 0.12)), Vector3(FOOT, 0.76, MZ + s * (HALF - 0.12)), Vector3(HEAD, 0.76, MZ + s * (HALF - 0.12)), Vector3(0, 0, -s))
	for e: float in [HEAD, FOOT]:
		var o := -1.0 if e == HEAD else 1.0
		k.bx("old.d", minf(e, e - o * 0.14), 0.0, MZ - HALF - 0.03, maxf(e, e - o * 0.14), 0.845, MZ + HALF + 0.03, 0.024, "b")
	k.sol_box(HEAD - 0.05, 0.0, MZ - HALF - 0.02, FOOT + 0.05, 0.84, MZ + HALF + 0.02)
	Flow.ribbon(k, "wash.water", PackedVector2Array([v2(HEAD + 0.12, MZ), v2(FOOT - 0.12, MZ)]), 1.10, LIP)
	# it comes up through the floor beside the pillar, over the edge and in
	k.tube("rf.pb", Cd.bend(PackedVector3Array([Vector3(HEAD - 0.17, 0.0, MZ + 0.10), Vector3(HEAD - 0.17, 1.24, MZ + 0.10), Vector3(HEAD + 0.24, 1.24, MZ + 0.10), Vector3(HEAD + 0.30, 1.12, MZ + 0.10)]), 0.11, 6), 0.036, 12)
	for y: float in [0.03, 0.62, 1.10]:
		k.lathe_at("rf.pb", v2(HEAD - 0.17, MZ + 0.10), PackedVector2Array([v2(0.036, y - 0.03), v2(0.050, y - 0.022), v2(0.050, y + 0.022), v2(0.036, y + 0.03)]), 14)
	var f := Flow.new()
	f.arc(Vector3(HEAD + 0.31, 1.13, MZ + 0.10), Vector3(0.38, -0.5, 0.0), LIP, 0.026, 0.040, 10, 12, 0.6, 0.35)
	# and goes out over a lip on the side toward the racks
	k.bx("old.p", 10.52, 0.735, MZ + HALF - 0.14, 10.98, 0.752, MZ + HALF + 0.115, 0.012)
	k.bx("void", 10.57, 0.752, MZ + HALF - 0.135, 10.93, 0.836, MZ + HALF + 0.0225, 0.0, "tb")
	var lip := MZ + HALF      # a gutter of copper let into the stone, green where the water does not reach: what comes out of it is as thick as a wrist
	for s: float in [-1.0, 1.0]:
		k.bx("copr", 10.75 + s * 0.052 - 0.003, 0.752, lip - 0.135, 10.75 + s * 0.052 + 0.003, 0.806, lip + 0.205, 0.0015)
		k.quad("wa.strand", Vector3(10.75 + minf(0.0, s) * 0.17 + maxf(0.0, s) * 0.055, 0.770, lip - 0.13), Vector3(10.75 + maxf(0.0, s) * 0.17 + minf(0.0, s) * 0.055, 0.770, lip - 0.13), Vector3(10.75 + maxf(0.0, s) * 0.17 + minf(0.0, s) * 0.055, 0.768, lip - 0.02), Vector3(10.75 + minf(0.0, s) * 0.17 + maxf(0.0, s) * 0.055, 0.768, lip - 0.02), Vector3.UP)
	k.bx("copr", 10.695, 0.750, lip - 0.135, 10.805, 0.756, lip + 0.205, 0.0015)
	k.quad("wa.strand", Vector3(10.701, 0.782, lip - 0.13), Vector3(10.799, 0.782, lip - 0.13), Vector3(10.799, 0.774, lip + 0.20), Vector3(10.701, 0.774, lip + 0.20), Vector3.UP)
	f.pour(Vector3(10.75, 0.766, lip + 0.200), Vector3(0.0, 0.0, 0.46), 0.012, 0.034, 16)
	f.build(z, "Trough", {"rate": 1.0, "opacity": 0.6})
	Flow.foam(z, Vector3(HEAD + 0.52, LIP + 0.006, MZ + 0.10), 0.30)
	z.hears("rill", Vector3(10.75, 0.3, MZ + 1.0), 52.0)
	var line := PackedVector2Array()
	for q: Array in RUN:
		line.append(v2(q[0], q[1]))
	Flow.ribbon(k, "wash.water", line, 0.24, 0.005)
	for s: float in [-1.0, 1.0]:
		Flow.ribbon(k, "shards.f", _beside(line, s * 0.24), 0.24, 0.0065)
	k.bx("void", 18.51, 0.0, 15.88, 18.556, 0.075, 16.12, 0.0, "tbe")      # (under the step)
	# what is in it: a dinner for sixty
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for j in 22:
		var x := HEAD + 0.75 + (FOOT - HEAD - 1.15) * (j + rng.randf() * 0.8) / 22.0
		var s := 1.0 if j % 2 else -1.0
		if x > 10.3 and s > 0.0:
			continue
		var lean := Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(0.5, 1.25))
		k.put(_one(k, [0, 0, 5, 3, 0, 6, 1, 0][j % 8], 0.165 if j % 3 else 0.195), Transform3D(lean, Vector3(x, LIP - rng.randf_range(0.0, 0.07), MZ + s * rng.randf_range(0.16, 0.38))))
	for j in 5:
		Flow.suds(k, Vector3([7.0, 8.35, 8.9, 9.8, 7.7][j], LIP - 0.004, MZ + [0.22, -0.30, 0.12, -0.18, -0.10][j]), 0.20 + 0.05 * (j % 3), 0.13 + 0.02 * (j % 2), 0.035 + 0.012 * (j % 3), j * 1.9)
	for q: Array in [[6.6, 1, 24, 0.180], [9.2, -1, 16, 0.155], [9.75, -1, 9, 0.205]]:      # (what is waiting on the edge)
		k.put(stack(k, q[3], q[2], 1), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 0.836, MZ + float(q[1]) * (HALF - 0.02))))
	k.put(Shed.bucket(k, "stave"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(11.75, 0.0, 14.1)))
	z.thing({"id": "kitchen.trough", "p": Vector3(8.6, 0.8, MZ), "kind": "look", "reach": 3.0})


## a line that keeps by the side of another
static func _beside(l: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in l.size():
		var a := (l[j] - l[j - 1]).normalized() if j > 0 else (l[1] - l[0]).normalized()
		var b := (l[j + 1] - l[j]).normalized() if j < l.size() - 1 else a
		var n := Vector2(-a.y, a.x)
		var m := (n + Vector2(-b.y, b.x)).normalized()
		out.append(l[j] + m * d / maxf(m.dot(n), 0.3))
	return out


static func _one(k: Cd, ware: int, q: float) -> String:
	var nm := "plate_%d_%d" % [ware, int(q * 1000)]
	if not k.has_part(nm):
		plate(k.piece(nm, 40.0), ware, Vector2.ZERO, 0.0, q, 22)
	return nm


## three along the west wall, lined with lead: hot, warm, and as it comes. One pipe feeds them, along the wall
static func _basins(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.8, 0, 12.6)))
	k.tube("rf.pb", PackedVector3Array([Vector3(-5.7, 1.30, 0.07), Vector3(5.7, 1.30, 0.07)]), 0.032, 10)
	for i in 9:
		k.lathe_z("iron", Vector3(-5.2 + 1.3 * i, 1.30, 0.0), 0.046, 0.04, 10)
	k.pop()
	for j in 3:
		var c := 8.4 + 4.2 * j
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-1.8, 0, c)))      # (x along the wall, +z into the room)
		k.bx("old.d", -1.55, 0.0, 0.0, 1.55, 0.62, 1.10, 0.02, "tbn")
		for e: Array in [[-1.55, 0.0, 1.55, 0.12], [-1.55, 0.98, 1.55, 1.10], [-1.55, 0.12, -1.42, 0.98], [1.42, 0.12, 1.55, 0.98]]:
			k.bx("rf.pb", e[0], 0.62, e[1], e[2], 0.90, e[3], 0.008, "b")
		k.quad(["wa.trough", "wa.trough", "wa.basin"][j], Vector3(-1.42, 0.78, 0.12), Vector3(1.42, 0.78, 0.12), Vector3(1.42, 0.78, 0.98), Vector3(-1.42, 0.78, 0.98), Vector3.UP)
		k.sol_box(-1.55, 0.0, 0.0, 1.55, 0.9, 1.10)
		k.tube("bron", Cd.bend(PackedVector3Array([Vector3(0, 1.30, 0.09), Vector3(0, 1.30, 0.36), Vector3(0, 1.18, 0.38)]), 0.05, 4), 0.022, 9, true)
		k.tube("bron", PackedVector3Array([Vector3(-0.08, 1.37, 0.18), Vector3(0.08, 1.37, 0.18)]), 0.011, 7, true)
		k.tube("bron", PackedVector3Array([Vector3(0, 1.31, 0.18), Vector3(0, 1.37, 0.18)]), 0.009, 7, true)
		k.tube("wa.strand", PackedVector3Array([Vector3(0, 1.18, 0.38), Vector3(0, 0.78, 0.40)]), 0.010, 7)
		if j < 2:
			Garden.steam(z, k.xf * Vector3(0, 0.80, 0.55), 1.0, {"n": 22, "size": 0.8, "up": 0.30, "a": 0.09 - 0.03 * j, "life": 4.0})
		for i in 9:      # (what is in it)
			k.put(_one(k, [0, 5, 3, 0, 1, 0, 6, 0, 5][(i + j * 2) % 9], 0.180), Transform3D(Basis(Vector3(0, 0, 1), 1.18), Vector3(-1.0 + 0.10 * i, 0.74, 0.55)))
		Flow.suds(k, Vector3(0.75, 0.776, 0.62), 0.42 - 0.10 * j, 0.22, 0.06, j * 2.0)
		k.pop()
	for q: Array in [[0.25, 10.5], [0.30, 14.72]]:      # between them, for what is still too bad to be put to the rest
		k.put(_soak(k), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0] - 1.42, 0.0, q[1])))
		k.sol_cyl(Vector3(q[0] - 1.42, 0.0, q[1]), 0.36, 0.46)
	z.thing({"id": "kitchen.sinks", "p": Vector3(-1.0, 1.0, 12.6), "kind": "use", "reach": 3.0})


## a tub of staves with a boy's work in it
static func _soak(k: Cd) -> String:
	var nm := "soaktub"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("stave", PackedVector2Array([v2(0.31, 0.0), v2(0.36, 0.44), v2(0.338, 0.445), v2(0.338, 0.40), v2(0.30, 0.10)]), 26)
	for y: float in [0.07, 0.34]:
		p.lathe("iron", PackedVector2Array([v2(0.311 + y * 0.114, y), v2(0.3155 + y * 0.114, y + 0.002), v2(0.3175 + y * 0.114, y + 0.028), v2(0.314 + y * 0.114, y + 0.030)]), 26)
	p.lathe("wa.trough", PackedVector2Array([v2(0.334, 0.36), v2(0.0, 0.36)]), 26)
	for i in 5:
		p.put_flat(_one(k, [0, 6, 0, 3, 5][i], 0.180), Transform3D(Basis(Vector3.UP, 1.2 * i) * Basis(Vector3.RIGHT, 0.55 + 0.16 * i), Vector3(cos(i * 1.3) * 0.12, 0.34 + 0.01 * i, sin(i * 1.3) * 0.12)), k)
	Flow.suds(p, Vector3(-0.10, 0.356, 0.13), 0.16, 0.11, 0.04, 3.0)
	return nm


## three tiers of rails with a peg between any two plates, a lead gutter under them, and it drips
static func _racks(z: Node3D, k: Cd) -> void:
	for a: float in RACKS:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(a + LONG, 0, 19.0)))
		var R := [0.205, 0.180, 0.150]
		var y := 0.80
		var way := 1.0 if a > 8.0 else -1.0      # (they look toward the middle of the room)
		for i in 3:
			var r: float = R[i]
			var n := 20      # wide enough between pegs that each ceramic plate silhouette and glazed face reads cleanly
			for q: Array in [[0.13, 0.0], [0.41, 0.0], [0.27, r * 1.42]]:
				k.tube("oak", PackedVector3Array([Vector3(0.0, y + float(q[1]), q[0]), Vector3(LONG, y + float(q[1]), q[0])]), 0.015, 7, true)
			for j in n + 1:
				var x := 0.09 + (LONG - 0.18) * j / n
				k.put(_peg(k), Transform3D(Basis.IDENTITY, Vector3(x, y, 0.41)))
				k.put(_peg(k), Transform3D(Basis.IDENTITY, Vector3(x, y, 0.13)))
				if j == n or (j * 7 + i * 13) % 11 in [2, 5]:
					continue
				var ware: int = [0, 0, 0, 0, 5, 5, 5, 0, 3, 3, 3, 1, 1, 6, 6][(j / 2 + i * 4 + int(a)) % 15]
				var gap := (LONG - 0.18) / n
				k.put(_one(k, ware, r), Transform3D(Basis(Vector3.UP, 0.07 * sin(j * 3.1 + i)) * Basis(Vector3(0, 0, 1), way * (-PI * 0.5 + 0.27 + 0.03 * sin(j * 1.9))), Vector3(x + gap * 0.5 - 0.016 * way, y + sqrt(maxf(r * r - 0.0196, 0.0)) + 0.014, 0.27)))
			y += r * 2.0 + 0.155
		for x: float in [0.0, LONG]:
			k.bx("oak", x - 0.028, 0.0, 0.08, x + 0.028, 2.22, 0.13, 0.006, "b")
			k.bx("oak", x - 0.028, 0.0, 0.40, x + 0.028, 2.22, 0.45, 0.006, "b")
			for h: float in [0.42, 1.20, 2.12]:
				k.bx("oak", x - 0.022, h, 0.12, x + 0.022, h + 0.05, 0.41, 0.004)
		k.bx("rf.pb", 0.0, 0.54, 0.04, LONG, 0.575, 0.56, 0.006)
		k.bx("rf.pb", 0.0, 0.575, 0.53, LONG, 0.635, 0.56, 0.004, "b")
		k.sol_box(0.0, 0.0, 0.0, LONG, 2.2, 0.56)
		k.pop()
	z.thing({"id": "kitchen.shards", "p": Vector3(7.7, 1.85, 18.96), "kind": "look", "reach": 3.4})
	z.thing({"id": "kitchen.racks", "p": Vector3(1.9, 1.5, 18.7), "kind": "look", "reach": 3.0})


static func _peg(k: Cd) -> String:
	var nm := "rackpeg"
	if not k.has_part(nm):
		k.piece(nm, 16.0).tube("oak", PackedVector3Array([Vector3(0, -0.012, 0), Vector3(0, 0.105, 0)]), 0.0060, 5, true)
	return nm


# ------------------------------------------------------------------ and what does not come clean
## the trestle they do the ceiling from, a box of lime, a basket of sherds; and behind the basket a plate that is whole, but for a crack
static func _trestle(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(5.6, 0.0, 18.66)))      # (x to the left along the wall, +z into the room)
	for s: float in [-1.0, 1.0]:
		k.bx("oak", s * 0.86 - 0.035, 1.02, -0.27, s * 0.86 + 0.035, 1.10, 0.27, 0.006)
		for e: float in [-1.0, 1.0]:
			k.tube("oak", PackedVector3Array([Vector3(s * 0.80, 0.0, e * 0.34), Vector3(s * 0.86, 1.04, e * 0.15)]), 0.028, 8, true)
		k.tube("oak", PackedVector3Array([Vector3(s * 0.822, 0.36, -0.275), Vector3(s * 0.822, 0.36, 0.275)]), 0.018, 7, true)
	for i in 3:
		k.bx("scrub", -1.18 + 0.03 * i, 1.10, -0.29 + 0.195 * i, 1.16 + 0.05 * (i % 2), 1.132, -0.105 + 0.195 * i, 0.004)
	k.sol_box(-1.15, 0.0, -0.32, 1.15, 1.13, 0.32)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.62, 1.132, 0.02)))      # the lime, in a box with a stick in it
	k.bx("oak", -0.17, 0.0, -0.12, 0.17, 0.10, -0.105, 0.003)
	k.bx("oak", -0.17, 0.0, 0.105, 0.17, 0.10, 0.12, 0.003)
	k.bx("oak", -0.17, 0.0, -0.105, -0.155, 0.10, 0.105, 0.003)
	k.bx("oak", 0.155, 0.0, -0.105, 0.17, 0.10, 0.105, 0.003)
	Flow.suds(k, Vector3(0.0, 0.030, 0.0), 0.148, 0.100, 0.055, 1.0, "lime.c")
	k.tube("oak", PackedVector3Array([Vector3(0.05, 0.05, 0.02), Vector3(0.15, 0.21, -0.03)]), 0.008, 6, true)
	k.pop()
	for i in 5:
		_sherd(k, i + 3, Transform3D(Basis(Vector3.UP, i * 1.4), Vector3(-0.55 + 0.14 * i, 1.134, 0.04 + 0.06 * sin(i * 2.0))))
	k.pop()
	# the basket, and what is in it
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(7.25, 0.0, 18.42)))
	k.lathe("wick", PackedVector2Array([v2(0.18, 0.0), v2(0.215, 0.10), v2(0.245, 0.24), v2(0.250, 0.262), v2(0.235, 0.262), v2(0.225, 0.22), v2(0.17, 0.10)]), 22)
	for q: Array in [[0.252, 0.262, 0.011], [0.226, 0.12, 0.006], [0.186, 0.008, 0.009]]:
		var hoop := Cd.lay3(Cd.ring(22, q[0]), q[1])
		hoop.append(hoop[0])
		k.tube("straw", hoop, q[2], 5)
	k.lathe("void", PackedVector2Array([v2(0.225, 0.19), v2(0.0, 0.20)]), 16)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 58:
		var a := i * 2.39996
		var d := 0.205 * sqrt((i % 29 + 0.5) / 29.0)
		_sherd(k, i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.7, 0.7)), Vector3(cos(a) * d, 0.205 + (0.055 if i < 29 else 0.0) + 0.075 * (1.0 - d / 0.205) + rng.randf() * 0.02, sin(a) * d)), 0 if i < 29 else [5, 3, 6, 1][i % 4])
	k.sol_cyl(Vector3.ZERO, 0.24, 0.28)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI - 0.12) * Basis(Vector3.RIGHT, PI * 0.5 - 0.20), Vector3(7.52, 0.186, 18.86)))
	k.put(_one(k, 3, 0.195), Transform3D.IDENTITY)
	k.tube("ink.k", PackedVector3Array([Vector3(0.150, 0.0168, 0.122), Vector3(0.118, 0.0125, 0.085), Vector3(0.070, 0.0092, 0.050), Vector3(0.012, 0.0086, 0.036), Vector3(-0.030, 0.0086, 0.006)]), 0.0009, 4)
	k.pop()
	z.thing({"id": "kitchen.trestle", "p": Vector3(6.9, 0.7, 18.5), "kind": "look", "reach": 2.6})


## one piece of one plate: n which, ware of which set
static func _sherd(k: Cd, n: int, at: Transform3D, ware := -1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + n
	var w: int = ware if ware >= 0 else [0, 3, 5, 0, 6, 1, 7][n % 7]
	var o := v2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6))
	var m := 4 + n % 3
	var poly := PackedVector2Array()
	for j in m:
		poly.append(Vector2.from_angle(TAU * (j + rng.randf() * 0.55) / m) * rng.randf_range(0.024, 0.048))
	var key := "ware.%d" % w
	var b: Variant = k.buf(key)
	var n0: int = b.v.size()
	k.push(at)
	k.prism(key, poly, 0.0, 0.006, {"bot": true})
	var back := k.xf.affine_inverse()
	for i in range(n0, b.v.size()):
		var q: Vector3 = back * (b.v[i] as Vector3)
		b.u[i] = v2(q.x / 0.19 + o.x, q.z / 0.19 + o.y)
	k.pop()


## half way through the wall toward the Chasm a small shelf, and what has been left on it, from up there and from down here
static func _hatch(z: Node3D, k: Cd) -> void:
	k.bx("wal.p", 19.92, 1.40, 9.10, 20.34, 1.424, 9.352, 0.004, "s")
	for x: float in [20.00, 20.26]:
		k.prism("wal.p", Cd.rect2(x - 0.010, 9.16, x + 0.010, 9.352), 1.31, 1.40, {})
	k.lathe_at("gz.#2f7f86", v2(20.02, 9.21), PackedVector2Array([v2(0.0, 1.425), v2(0.030, 1.425), v2(0.052, 1.436), v2(0.050, 1.438), v2(0.028, 1.429), v2(0.0, 1.429)]), 16)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(20.02, 1.429, 9.21)))
	k.bx("food.white", -0.013, 0.0, -0.010, 0.013, 0.019, 0.010, 0.003)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.22) * Basis(Vector3.RIGHT, -0.20), Vector3(20.24, 1.426, 9.225)))      # (x across the sheet, y up it; it leans against the jamb and looks into the room)
	k.quad("paper", Vector3(-0.085, 0.120, 0.0), Vector3(0.085, 0.120, 0.0), Vector3(0.085, 0.0, 0.0), Vector3(-0.085, 0.0, 0.0), Vector3(0, 0, 1))
	k.quad("paper", Vector3(0.085, 0.120, -0.0008), Vector3(-0.085, 0.120, -0.0008), Vector3(-0.085, 0.0, -0.0008), Vector3(0.085, 0.0, -0.0008), Vector3(0, 0, -1))
	for line: Array in [      # a duck on a pond, as somebody drew it who has seen one from below
			[[-0.052, 0.052], [-0.040, 0.040], [-0.012, 0.034], [0.018, 0.036], [0.034, 0.048], [0.034, 0.062], [0.024, 0.072], [0.026, 0.084], [0.036, 0.091], [0.046, 0.086], [0.047, 0.079], [0.061, 0.076], [0.046, 0.073], [0.041, 0.068]],
			[[0.024, 0.072], [0.004, 0.066], [-0.022, 0.066], [-0.044, 0.060], [-0.060, 0.068], [-0.052, 0.052]], [[-0.026, 0.056], [-0.006, 0.050], [0.012, 0.056]],
			[[-0.074, 0.030], [-0.056, 0.027], [-0.036, 0.031], [-0.014, 0.027], [0.010, 0.030], [0.034, 0.026], [0.066, 0.031]], [[-0.050, 0.016], [-0.020, 0.013], [0.016, 0.017], [0.050, 0.013]], [[0.0375, 0.0835], [0.0385, 0.0825]]]:
		var pts := PackedVector3Array()
		for q: Array in line:
			pts.append(Vector3(q[0], q[1], 0.0008))
		k.tube("ink.k", pts, 0.0011, 4)
	k.pop()
	z.thing({"id": "kitchen.hatch", "p": Vector3(19.0, 1.4, 8.6), "kind": "look", "reach": 3.0})
