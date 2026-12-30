extends RefCounted
## THE VALIDE'S NIGHT ROOM (2026-12-25, its second version). *A poor house on a salt flat at night, inside a room.*
## The mother of the Sultan is a salt farmer's child. When her son took his seat she had her mother's house fetched from the flats, block by block; and since it is built of salt,
## and in the Vale it rains, it could not stand anywhere but indoors *(p)*. So there is a room round it. The floor is what lies round such a house, brought with it: a crust that
## dries in plates and pushes up a ridge at every seam. On the walls it goes on, plate for plate, to a line at the height of one's eyes. The painter was paid for that one line
## *(p)*. Over it there is nothing; and then one sees that there are stars.
## Two lights: one star that is larger than the others, and the fire in the house, whose door stands open.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const EYE := Vector3(14.6, 1.65, 20.6)               # from here the walls are not there (shaders/cd_salt.gdshader has the same numbers, and the star's, and the heaps')
const STAR := Vector3(14.6, 5.80, 19.6)
const HOUSE := Vector3(15.1, 0.0, 26.9)              # its middle: 4.6 by 5.2, the door to the north
const X := 2.30
const Z := 2.60
const T := 0.36
const E := 2.30                                      # the walls' heads
const TOP := 4.05                                    # the ridge, running north and south
const ROW := 0.2875                                  # a course of blocks
const HEAPS := [Vector2(17.3, 17.4), Vector2(16.1, 14.8)]      # the two that are there. The next would stand at (14.9, 12.2), which is outside
const HIDE := "beam"                                 # wood is what nobody has out there: driftwood, and the ribs of the great cactus


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.night")
	var P: PackedVector2Array = r["poly"]
	var H: float = r["h"]
	k.sol_floor(P, 0.0)
	var black := {"head": "flat", "orders": [[0.065, -0.035, "pt.#0d0c0b"]], "rev": "pt.#0d0c0b"}      # three doors in the middle of nowhere
	var st := {"door": {"h": black, "o": black, "g": black}, "at": {"night.garden": {"deep": 1.40}}}
	for j in 4:
		Valide._by_hand(z, r, j, st, H, func(holes: Array, L: float) -> void: k.skin("salt.w", 0.0, L, 0.0, H, holes))
	k.flat("salt.w", P, H, false)
	k.flat("salt.f", P, 0.0, true)
	Rooms.shade_top(z, P, H + 0.4)
	# where they walk: from the salon to the garden, and to the house; round it to the maid's bed
	var ways := [[10.0, 18.0, 12.5, 18.3], [12.5, 18.3, 15.1, 19.3], [15.1, 19.3, 17.4, 19.95], [17.4, 19.95, 20.2, 20.0], [15.1, 19.3, 14.75, 22.0], [14.75, 22.0, 14.90, 24.6], [14.75, 22.6, 12.0, 24.2], [12.0, 24.2, 11.8, 27.6]]
	var list := PackedVector4Array()
	for q: Array in ways:
		list.append(Vector4(q[0], q[1], q[2], q[3]))
	var m: ShaderMaterial = z.mats.mat("salt.f")
	m.set_shader_parameter("way", list)
	m.set_shader_parameter("ways", list.size())
	var w: ShaderMaterial = z.mats.mat("salt.w")      # (where a way goes on, on the wall, there is a door)
	w.set_shader_parameter("ways", 0)
	_stars(z, k, H)
	_heaps(z, k)
	_house(z, k)
	_before(z, k)
	z.probe(Vector3(15.0, 2.9, 22.3), Vector3(9.4, 6.2, 17.6), {"interior": true, "box": true, "off": Vector3(-0.6, -0.9, -2.0), "ambc": Color(0.50, 0.62, 1.0), "ambe": 0.022})
	z.thing({"id": "harem.night.house", "p": HOUSE + Vector3(0, 2.0, -2.8), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.night.line", "p": Vector3(14.9, 1.65, 13.8), "kind": "look", "reach": 7.0})
	z.thing({"id": "harem.night.floor", "p": Vector3(17.6, 0.05, 21.6), "kind": "look", "reach": 3.0})


## three hundred of them, as a sky is strewn: evenly for whoever stands under it, few that are bright. Beads of glass in the lime, each with a wick's light behind it
static func _stars(z: Node3D, k: Cd, H: float) -> void:
	for q: Array in [["night_star_b", "g.starb"], ["night_star_y", "g.stary"]]:
		var p := k.piece(q[0], 0.0)
		p.shadeless(q[0])
		k.shadeless(q[0])
		p.lathe(q[1], PackedVector2Array([v2(1.0, 0.0), v2(0.70, 0.62), v2(0.0, 0.92)]), 8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for i in 330:
		var up := rng.randf_range(0.055, 1.0)
		var a := rng.randf() * TAU
		var d := Vector3(cos(a) * sqrt(1.0 - up * up), up, sin(a) * sqrt(1.0 - up * up))
		var t := (H - EYE.y) / d.y
		var b := Basis(Vector3.RIGHT, PI)
		var tx := ((19.6 if d.x > 0.0 else 10.4) - EYE.x) / (d.x if absf(d.x) > 1e-4 else 1e-4)
		var tz := ((31.0 if d.z > 0.0 else 13.6) - EYE.z) / (d.z if absf(d.z) > 1e-4 else 1e-4)
		if tx < t and tx < tz:
			t = tx
			b = Basis(Vector3.BACK, PI * 0.5 * signf(d.x))
		elif tz < t:
			t = tz
			b = Basis(Vector3.RIGHT, -PI * 0.5 * signf(d.z))
		var at := EYE + d * t
		if at.y < 2.75 and (absf(at.x - 10.4) < 0.1 and absf(at.z - 18.0) < 1.1 or absf(at.x - 19.6) < 0.1 and absf(at.z - 20.0) < 0.9):
			continue
		var s := t * (0.00062 + 0.00125 * pow(rng.randf(), 5.0))      # (as large as it looks from the middle)
		k.put("night_star_y" if rng.randf() < 0.22 else "night_star_b", Transform3D(b.scaled(Vector3.ONE * s), at))
	k.put("night_star_b", Transform3D(Basis(Vector3.RIGHT, PI).scaled(Vector3.ONE * 0.030), Vector3(STAR.x, H, STAR.z)))
	z.omni(STAR, Color(0.60, 0.73, 1.0), 1.75, 14.0, {"shadow": true, "size": 0.05, "gi": 1.3, "fog": 0.10, "spec": 0.15, "name": "TheStar"})
	z.thing({"id": "harem.night.star", "p": Vector3(STAR.x, H - 0.1, STAR.z), "kind": "look", "reach": 7.0})


## what was raked up last, before they came with the carts
static func _heaps(z: Node3D, k: Cd) -> void:
	for i in HEAPS.size():
		var c: Vector2 = HEAPS[i]
		k.lathe_at("salt.h", c, PackedVector2Array([v2(0.90, 0.0), v2(0.62, 0.245), v2(0.34, 0.490), v2(0.10, 0.705), v2(0.045, 0.752), v2(0.0, 0.768)]), 64)
		k.sol_cyl(Vector3(c.x, 0.0, c.y), 0.66, 0.60)
	# the rake, where it was put down: a board on a pole
	var A := Vector3(18.32, 0.05, 18.92)
	var B := Vector3(17.38, 0.71, 17.02)
	k.tube(HIDE, PackedVector3Array([A, A.lerp(B, 0.5) + Vector3(0, 0.012, 0), A + (B - A) * 1.18]), 0.0165, 9, true)
	var d := (B - A).normalized()
	k.push(Transform3D(Basis.looking_at(-d, Vector3.UP), A - d * 0.01))
	k.bx(HIDE, -0.34, -0.055, -0.012, 0.34, 0.10, 0.014, 0.006)
	k.tube("rope", PackedVector3Array([Vector3(-0.022, -0.02, 0.016), Vector3(0.024, 0.045, 0.030), Vector3(-0.024, 0.05, 0.030), Vector3(0.022, -0.02, 0.016)]), 0.005, 5)
	k.pop()
	# blocks that were cut and never fetched, and the axe they were cut with
	k.push(Transform3D(Basis(Vector3.UP, 0.34), Vector3(12.05, 0.0, 15.15)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for q: Array in [[0, 4, 2], [1, 3, 2], [2, 2, 1]]:
		for i in int(q[1]):
			for j in int(q[2]):
				var x := (i - (int(q[1]) - 1) * 0.5) * 0.545 + rng.randf_range(-0.012, 0.012)
				var w := (j - (int(q[2]) - 1) * 0.5) * 0.375 + rng.randf_range(-0.012, 0.012)
				k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.03, 0.03)), Vector3(x, 0.286 * int(q[0]), w)))
				k.bx("salt.b%d" % (rng.randi() % 4), -0.262, 0.0, -0.178, 0.262, 0.283, 0.178, 0.013)
				k.pop()
	k.sol_box(-1.10, 0.0, -0.38, 1.10, 0.57, 0.38)
	k.push(Transform3D(Basis(Vector3.BACK, 0.40) * Basis(Vector3.UP, 0.2), Vector3(1.52, 0.02, 0.10)))
	k.tube(HIDE, PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0.012, 0.42, 0), Vector3(0, 0.86, 0)]), [0.017, 0.014, 0.016], 9, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.80, 0)))
	k.bx("iron", -0.030, -0.030, -0.019, 0.045, 0.030, 0.019, 0.003)
	k.face("iron", PackedVector3Array([Vector3(-0.030, 0.028, 0.017), Vector3(-0.030, -0.028, 0.017), Vector3(-0.165, -0.074, 0.001), Vector3(-0.165, 0.062, 0.001)]), Vector3(-0.1, 0, 1))
	k.face("iron", PackedVector3Array([Vector3(-0.030, 0.028, -0.017), Vector3(-0.165, 0.062, -0.001), Vector3(-0.165, -0.074, -0.001), Vector3(-0.030, -0.028, -0.017)]), Vector3(-0.1, 0, -1))
	k.pop()
	k.pop()
	k.pop()
	z.thing({"id": "harem.night.heap", "p": Vector3(HEAPS[0].x, 0.6, HEAPS[0].y), "kind": "look", "reach": 2.6})
	z.thing({"id": "harem.night.blocks", "p": Vector3(12.05, 0.6, 15.15), "kind": "look", "reach": 2.6})


## a wall of blocks in the pushed frame: x from a to b, y from y0 to y1 (whole courses from the ground), thick from z -T to 0. holes: [[x0, y0, x1, y1]..]; through: whether it has
## the corner in its even courses. Each block a hair out of line with its neighbour, and in the joints more salt
static func _blocks(k: Cd, a: float, b: float, y1: float, holes: Array, through: bool, rng: RandomNumberGenerator, o := {}) -> void:
	var n := roundi(y1 / ROW)
	for j in n:
		var y := ROW * j
		var first := a + (0.0 if (j % 2 == 0) == through else T)
		var last := b - (0.0 if (j % 2 == 0) == through else T)
		var cuts: Array = [[first, last]]
		for h: Array in holes:
			if y + ROW * 0.5 < float(h[1]) or y + ROW * 0.5 > float(h[3]):
				continue
			var left: Array = []
			for c: Array in cuts:
				if float(h[0]) > float(c[0]) + 0.05:
					left.append([c[0], minf(float(c[1]), float(h[0]))])
				if float(h[2]) < float(c[1]) - 0.05:
					left.append([maxf(float(c[0]), float(h[2])), c[1]])
			cuts = left
		for c: Array in cuts:
			var L := float(c[1]) - float(c[0])
			if L < 0.05:
				continue
			k.bx("salt.b0", float(c[0]) + 0.02, y, -T + 0.032, float(c[1]) - 0.02, y + ROW, -0.032, 0.0, "tb")      # (what is in the joints)
			var m := maxi(1, roundi(L / 0.52))
			var x: float = c[0]
			for i in m:
				var x1 := float(c[1]) if i == m - 1 else float(c[0]) + L * (i + 1 + (0.24 if j % 2 else -0.24) * (1.0 if m > 2 else 0.3)) / m
				var out := rng.randf_range(-0.009, 0.006)
				k.bx("salt.b%d" % (rng.randi() % 4), x + 0.003, y + 0.0035, -T - out, x1 - 0.003, y + ROW - 0.0035, out, rng.randf_range(0.010, 0.020))
				x = x1


## a slope of thatch in the pushed frame: x along the eaves from -L to L, y up, from (z R, y0) at the eaves to (0, y1) at the ridge, +z out. Six rows of bundles, each lying on the
## one under it, their ends cut by eye
static func _thatch(k: Cd, L: float, R: float, y0: float, y1: float, rng: RandomNumberGenerator) -> void:
	var up := (Vector3(0, y1, 0) - Vector3(0, y0, R))
	var long := up.length()
	up = up.normalized()
	var n := Vector3(0, up.z * -1.0, up.y).normalized()
	n = n if n.y > 0.0 else -n
	const M := 150
	for j in 6:
		var l0 := long * j / 6.0 - (0.14 if j else 0.0)
		var l1 := minf(long + 0.05, long * (j + 1) / 6.0 + 0.10)
		var rag := PackedFloat32Array()
		var lift := PackedFloat32Array()
		for i in M + 1:
			var bundle := 0.030 * absf(sin(i * 0.41 + j * 1.3)) + 0.018 * sin(i * 0.107 + j)
			rag.append(bundle + rng.randf_range(0.0, 0.040))
			lift.append(0.012 * sin(i * 0.33 + j * 2.1) + rng.randf_range(-0.006, 0.006))
		var rows: Array = []
		for q: Array in [[l0 + 0.10, 0.010, 1.0], [l0, 0.020, 1.0], [l0, 0.105, 1.0], [l0 + 0.10, 0.125, 0.7], [lerpf(l0, l1, 0.6), 0.095, 0.4], [l1, 0.055, 0.2]]:
			var row := PackedVector3Array()
			for i in M + 1:
				var x := lerpf(-L, L, float(i) / M)
				row.append(Vector3(x, y0, R) + up * (float(q[0]) + rag[i] * float(q[2]) * (1.0 if float(q[0]) < l0 + 0.05 else 0.0)) + n * (float(q[1]) + lift[i] * (1.0 if float(q[1]) > 0.05 else 0.0)))
			rows.append(row)
		k.sheet("thatch", rows, false, 1.0)
		for s: float in [-1.0, 1.0]:      # its end, over the gable
			var side := PackedVector3Array()
			var i := 0 if s < 0.0 else M
			for row: PackedVector3Array in rows:
				side.append(row[i])
			side.append(Vector3(s * L, y0, R) + up * l1 + n * 0.005)
			k.face("thatch", side, Vector3(s, 0, 0))
	k.quad("thatch.u", Vector3(-L, y0, R) + up * 0.05, Vector3(L, y0, R) + up * 0.05, Vector3(L, y1, 0), Vector3(-L, y1, 0), -n)      # from under it
	for i in 130:      # stalks that have come loose
		var x := rng.randf_range(-L, L)
		var A := Vector3(x, y0, R) + up * 0.05 + n * rng.randf_range(0.02, 0.10)
		var B := A - up * rng.randf_range(0.08, 0.20) + Vector3(rng.randf_range(-0.04, 0.04), -rng.randf_range(0.01, 0.06), 0.0)
		k.tube("thatch", PackedVector3Array([A, B]), [0.0035, 0.0012], 4)


static func _house(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	k.push(Transform3D(Basis.IDENTITY, HOUSE))
	k.flat("cu.#57503f", Cd.rect2(-X + 0.1, -Z + 0.1, X - 0.1, Z - 0.1), 0.012, true)      # (trodden earth: the one thing in it that is not salt)
	# four walls. Seen from outside, left to right
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -Z)))      # north: the door left of its middle, a window
	var door := [-0.25, 0.0, 0.65, 1.95]
	_blocks(k, -X, X, E, [door, [-1.55, ROW * 3, -0.95, ROW * 5]], true, rng)
	k.bx(HIDE, -0.42, 1.95, -T - 0.02, 0.82, ROW * 7 + 0.004, 0.02, 0.010)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, Z)))
	_blocks(k, -X, X, E, [], true, rng)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-X, 0, 0)))      # west
	_blocks(k, -Z, Z, E, [], false, rng)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X, 0, 0)))      # east: a hole to look out by, the size of a block
	_blocks(k, -Z, Z, E, [[-0.86, ROW * 4, -0.30, ROW * 5]], false, rng)
	k.pop()
	for s: float in [-1.0, 1.0]:      # its gables
		k.push(Transform3D(Basis(Vector3.UP, PI if s < 0.0 else 0.0), Vector3(0, 0, s * Z)))
		for f: Array in [[-0.03, 1.0], [-T + 0.03, -1.0]]:
			k.face("salt.b0", PackedVector3Array([Vector3(-X, E, f[0]), Vector3(X, E, f[0]), Vector3(X, E + 0.10, f[0]), Vector3(0.0, TOP + 0.09, f[0]), Vector3(-X, E + 0.10, f[0])]), Vector3(0, 0, f[1]))
		for j in 6:
			var y := E + ROW * j
			var half := X * (1.0 - (y + ROW - E) / (TOP - E))
			if half < 0.12:
				break
			var m := maxi(1, roundi(half * 2.0 / 0.52))
			for i in m:
				var out := rng.randf_range(-0.009, 0.006)
				k.bx("salt.b%d" % (rng.randi() % 4), lerpf(-half, half, float(i) / m) + 0.003, y + 0.0035, -T - out, lerpf(-half, half, float(i + 1) / m) - 0.003, y + ROW - 0.0035, out, rng.randf_range(0.010, 0.020))
		k.pop()
	for q: Array in [[-X, -Z, -0.65, -Z + T], [0.25, -Z, X, -Z + T], [-X, -Z + T, -X + T, Z - T], [X - T, -Z + T, X, Z - T], [-X, Z - T, X, Z]]:
		k.sol_box(q[0], 0.0, q[1], q[2], E, q[3])
	k.sol_box(-0.65, 1.95, -Z, 0.25, E, -Z + T)
	# five pairs of poles, and the thatch on them
	for i in 5:
		var w := lerpf(-Z + 0.45, Z - 0.45, i / 4.0)
		for s: float in [-1.0, 1.0]:
			k.tube(HIDE, PackedVector3Array([Vector3(s * (X + 0.10), E + 0.02, w), Vector3(-s * 0.10, TOP + 0.05, w + s * 0.045)]), 0.038, 8)
		k.tube(HIDE, PackedVector3Array([Vector3(-X + 0.1, E - 0.045, w), Vector3(X - 0.1, E - 0.045, w)]), 0.045, 9)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3.ZERO))
		_thatch(k, Z + 0.34, X + 0.44, E - 0.22, TOP + 0.10, rng)
		k.pop()
	var rows: Array = []      # over the ridge, one bundle bent to both sides and tied down
	for j in 9:
		var a := lerpf(-1.0, 1.0, j / 8.0)
		var row := PackedVector3Array()
		for i in 60:
			var w := lerpf(-Z - 0.36, Z + 0.36, i / 59.0)
			row.append(Vector3(a * (0.44 + 0.035 * sin(i * 1.7 + j) * absf(a)), TOP + 0.315 - 0.42 * pow(absf(a), 1.35) + 0.012 * sin(i * 0.9), w))
		rows.append(row)
	k.sheet("thatch", rows, false, -1.0, true)
	for s: float in [-1.0, 1.0]:      # (and at its ends one sees how thick it is)
		var end := PackedVector3Array()
		for row: PackedVector3Array in rows:
			end.append(row[0 if s < 0.0 else row.size() - 1])
		end.append(Vector3(0.0, TOP - 0.02, end[0].z))
		k.face("thatch", end, Vector3(0, 0, s))
	for i in 8:
		var w := lerpf(-Z - 0.1, Z + 0.1, i / 7.0)
		var l := PackedVector3Array()
		for j in 9:
			var a := lerpf(-1.0, 1.0, j / 8.0)
			l.append(Vector3(a * 0.45, TOP + 0.327 - 0.42 * pow(absf(a), 1.35), w))
		k.tube("rope", l, 0.007, 5)
	# its door, of cactus ribs, open as always
	k.push(Transform3D(Basis(Vector3.UP, -1.95), Vector3(-0.62, 0.0, -Z + T)))
	for i in 7:
		k.bx(HIDE, 0.02 + 0.118 * i, 0.03, -0.014, 0.128 + 0.118 * i, 1.82 + 0.035 * sin(i * 2.0), 0.014, 0.004)
	for y: float in [0.32, 1.46]:
		k.bx(HIDE, 0.03, y, 0.014, 0.83, y + 0.075, 0.040, 0.004)
	k.pop()
	# within: a hearth of clay, a bed built on to the wall, a shelf, a cradle, two stools
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.28, 0.012, 1.52)))
	k.lathe("cu.#3a2d22", PackedVector2Array([v2(0.40, 0.0), v2(0.385, 0.10), v2(0.34, 0.20), v2(0.30, 0.215), v2(0.265, 0.20), v2(0.25, 0.10), v2(0.0, 0.06)]), 28, 0.35 - PI, PI - 1.25)
	for i in 13:
		k.ball("g.ember" if i % 3 else "obs", Vector3(cos(i * 2.4) * 0.036 * sqrt(i * 2.0), 0.075 + 0.012 * (i % 3), sin(i * 2.4) * 0.036 * sqrt(i * 2.0)), 0.030 + 0.008 * (i % 2), 7)
	for i in 3:      # llama bushes and the dung of whatever carried the salt: there is nothing else to burn
		var a := i * 2.2 + 0.5
		k.tube("gnarl", PackedVector3Array([Vector3(cos(a), 0, sin(a)) * 0.20 + Vector3(0, 0.12, 0), Vector3(-cos(a), 0, -sin(a)) * 0.05 + Vector3(0, 0.10, 0)]), [0.016, 0.010], 7, true)
	k.lathe("cu.#1f1b18", PackedVector2Array([v2(0.0, 0.20), v2(0.12, 0.215), v2(0.185, 0.30), v2(0.18, 0.39), v2(0.135, 0.455), v2(0.155, 0.485), v2(0.135, 0.48), v2(0.12, 0.44), v2(0.0, 0.42)]), 26)
	k.sol_cyl(Vector3.ZERO, 0.38, 0.45)
	k.pop()
	for i in 3:
		k.bx("salt.b%d" % i, -X + T, 0.012, 0.45 + 0.597 * i + 0.003, -X + T + 0.95, 0.40, 0.45 + 0.597 * (i + 1) - 0.003, 0.016)
	k.sol_box(-X + T, 0.0, 0.45, -X + T + 0.95, 0.40, Z - T)
	k.put(Parts.cushion(k, "wo.#8f8672", 0.86, 1.72, 0.13, "wo.#8f8672"), Transform3D(Basis.IDENTITY, Vector3(-X + T + 0.47, 0.40, 1.34)))
	var patch := ["wo.#8f8672", "wo.#5c5344", "wo.#2b3348", "wo.#a79d8a", "wo.#3f3428", "wo.#39435c", "wo.#6d6048"]
	for j in 7:      # a quilt out of everybody's shirts
		for i in 5:
			var x := -X + T + 0.045 + 0.176 * i
			var w := 0.80 + 0.176 * j
			var y := 0.546 + 0.012 * sin(i * 1.7 + j) - (0.012 if i == 0 or i == 4 else 0.0)
			k.quad(patch[(i * 3 + j * 5 + i * j) % 7], Vector3(x, y, w), Vector3(x + 0.1765, y, w), Vector3(x + 0.1765, y, w + 0.1765), Vector3(x, y, w + 0.1765), Vector3.UP)
	k.put(Parts.pillow(k, "wo.#a79d8a", 0.56, 0.35, 0.11), Transform3D(Basis(Vector3.UP, 0.06), Vector3(-X + T + 0.47, 0.535, 2.02)))
	z.bed(Vector3(-X + T + 0.47, 0.54, 1.24), Vector3.FORWARD)
	k.bx(HIDE, 0.1, 1.42, Z - T - 0.26, 1.75, 1.455, Z - T, 0.006)
	for x: float in [0.30, 1.52]:
		k.bx(HIDE, x - 0.02, 1.18, Z - T - 0.20, x + 0.02, 1.42, Z - T, 0.004)
	for i in 5:
		k.put(Parts.jar(k, 0.19 + 0.045 * (i % 3), ["cu.#4a3a30", "cu.#2f2823", "cu.#6b5a4a"][i % 3], ["cu.#4a3a30", "cu.#2f2823", "cu.#6b5a4a"][i % 3]), Transform3D(Basis.IDENTITY, Vector3(0.30 + 0.31 * i, 1.455, Z - T - 0.13)))
	_cradle(k, Vector3(0.62, 0.012, 0.30))
	k.put(_stool(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.52, 0.012, 1.66)))
	k.put(_stool(k), Transform3D(Basis(Vector3.UP, 1.6), Vector3(1.40, 0.012, 0.72)))
	k.put(Homes._little_lamp(k, true), Transform3D(Basis.IDENTITY, Vector3(1.25, ROW * 3 + 0.004, -Z + 0.16)))      # in the window
	k.pop()
	# its fire is the room's lamp
	z.omni(HOUSE + Vector3(1.05, 0.85, 1.30), Color(1.0, 0.60, 0.30), 2.1, 5.2, {"shadow": true, "gi": 1.6, "fog": 0.5, "flick": 1.0, "size": 0.05})
	z.omni(HOUSE + Vector3(-0.2, 1.75, 0.1), Color(1.0, 0.70, 0.42), 0.70, 3.6, {"gi": 1.0, "fog": 0.2, "spec": 0.2})
	z.spot(HOUSE + Vector3(-0.1, 1.35, 1.10), HOUSE + Vector3(-0.28, 0.0, -5.4), Color(1.0, 0.66, 0.36), 7.5, 10.5, 24.0, {"shadow": true, "att": 0.9, "gi": 1.4, "fog": 0.35, "edge": 1.0})
	z.thing({"id": "harem.night.bed", "p": HOUSE + Vector3(-1.4, 0.7, 1.4), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.night.cradle", "p": HOUSE + Vector3(0.62, 0.8, 0.30), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.night.hearth", "p": HOUSE + Vector3(1.28, 0.5, 1.52), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.night.quilt", "p": HOUSE + Vector3(-1.5, 0.6, 1.0), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.night.wall", "p": HOUSE + Vector3(-2.3, 1.2, -1.6), "kind": "look", "reach": 2.0})


static func _stool(k: Cd) -> String:
	if k.has_part("farm_stool"):
		return "farm_stool"
	var p := k.piece("farm_stool", 30.0)
	p.lathe(HIDE, PackedVector2Array([v2(0.16, 0.27), v2(0.17, 0.28), v2(0.17, 0.31), v2(0.155, 0.32), v2(0.0, 0.315)]), 20)
	for i in 3:
		var a := TAU * i / 3.0
		p.tube(HIDE, PackedVector3Array([Vector3(cos(a) * 0.10, 0.28, sin(a) * 0.10), Vector3(cos(a) * 0.17, 0.0, sin(a) * 0.17)]), [0.020, 0.015], 7, true)
	return "farm_stool"


## it was his. It has held
static func _cradle(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.25), c))
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 13:
			var a := lerpf(-0.85, 0.85, i / 12.0)
			l.append(Vector3(sin(a) * 0.42, 0.44 - cos(a) * 0.42, s * 0.34))
		k.tube(HIDE, l, 0.022, 7, true)
		var head := 0.60 if s > 0.0 else 0.50
		var line := PackedVector2Array([v2(-0.20, 0.10), v2(0.20, 0.10), v2(0.30, 0.46), v2(0.20, head), v2(-0.20, head), v2(-0.30, 0.46)])
		k.plate(HIDE, line, s * 0.36 + 0.010)
		k.plate(HIDE, line, s * 0.36 - 0.010, {"back": true})
		for f: float in [-1.0, 1.0]:
			k.quad(HIDE, Vector3(s * 0.20, 0.10, -0.35), Vector3(s * 0.20, 0.10, 0.35), Vector3(s * 0.29, 0.44, 0.35), Vector3(s * 0.29, 0.44, -0.35), Vector3(f * s, -0.2 * f, 0))
	k.put(Parts.cushion(k, "wo.#5c5344", 0.44, 0.62, 0.16, "wo.#5c5344"), Transform3D(Basis.IDENTITY, Vector3(0, 0.14, 0)))
	k.put(Parts.cushion(k, "wo.#a79d8a", 0.26, 0.18, 0.09, "wo.#a79d8a"), Transform3D(Basis.IDENTITY, Vector3(0, 0.27, 0.20)))
	k.pop()


## a man's shirt, washed so often that it is no colour, hung up by its shoulders and heavy with water. In the frame of the line
static func _shirt(k: Cd) -> void:
	var key := "wo.#d6cebd"
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for i in 25:
			var u := lerpf(-1.0, 1.0, i / 24.0)
			var neck := 0.055 * maxf(0.0, cos(clampf(u / 0.34, -1.0, 1.0) * PI * 0.5))
			var y := -0.012 - 0.026 * absf(u) - neck * (1.0 - t) * (1.0 - t) - 0.80 * t
			var fold := (0.010 + 0.016 * t) * sin(u * 8.0 + 0.6 * sin(t * 3.0)) + 0.007 * t * sin(u * 19.0 + 1.0)
			row.append(Vector3(u * (0.245 + 0.045 * t), y + 0.008 * sin(u * 5.0) * t, fold))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)
	for s: float in [-1.0, 1.0]:      # its sleeves: they hang straight down, for there is nobody in them
		rows = []
		for j in 11:
			var t := j / 10.0
			var row := PackedVector3Array()
			for i in 9:
				var u := lerpf(-1.0, 1.0, i / 8.0)
				var c := Vector3(s * (0.262 + 0.055 * sin(minf(t * 2.0, 1.0) * PI * 0.5)), -0.075 - 0.62 * t, 0.012)
				row.append(c + Vector3(u * lerpf(0.095, 0.062, t) * (1.0 if t > 0.12 else 0.62), 0.050 * -s * u * (1.0 - minf(t * 3.0, 1.0)), 0.014 * sin(u * 6.0 + t * 5.0)))
			rows.append(row)
		k.sheet(key, rows, false, 1.0, true)
		k.bx(HIDE, s * 0.205 - 0.006, -0.055, -0.014, s * 0.205 + 0.006, 0.030, 0.014, 0.002)


## before the door: a bench, beans, a line with one shirt on it. And behind the house a bed that belongs to another story
static func _before(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(13.52, 0.0, 23.98)))
	for x: float in [-0.52, 0.50]:
		k.bx("salt.b%d" % (1 if x < 0.0 else 3), x - 0.13, 0.0, -0.165, x + 0.13, 0.40, 0.165, 0.016)
	k.bx(HIDE, -0.80, 0.40, -0.165, 0.78, 0.445, 0.165, 0.0, "t")
	k.sol_box(-0.80, 0.40, -0.165, 0.78, 0.445, 0.165)
	var lid: Array = []      # two hollows are worn into it: a large one, and a small one
	for j in 9:
		var zz := -0.165 + 0.33 * j / 8.0
		var row := PackedVector3Array()
		for i in 49:
			var xx := -0.80 + 1.58 * i / 48.0
			var e := 1.0 - pow(absf(zz) / 0.165, 6.0) * 0.45
			row.append(Vector3(xx, 0.445 - (0.021 * exp(-pow((xx - 0.36) / 0.23, 4.0)) + 0.012 * exp(-pow((xx + 0.66) / 0.10, 4.0))) * e, zz))
		lid.append(row)
	k.sheet(HIDE, lid, false, -1.0, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.34, 0.445, 0.0)))
	k.lathe("cu.#1f1b18", PackedVector2Array([v2(0.08, 0.0), v2(0.15, 0.045), v2(0.185, 0.095), v2(0.176, 0.098), v2(0.14, 0.055), v2(0.0, 0.045)]), 24)
	for i in 34:
		k.push(Transform3D(Basis(Vector3.UP, i * 1.9).scaled(Vector3(1.0, 0.72, 1.55)), Vector3(cos(i * 2.4) * 0.021 * sqrt(i), 0.058 + 0.0055 * sin(i * 1.7), sin(i * 2.4) * 0.021 * sqrt(i))))
		k.ball("cu.#8f8776", Vector3.ZERO, 0.0095, 6)
		k.pop()
	k.pop()
	for i in 46:      # the pods, on the ground before it: his heap, and hers. His is the smaller, but he has been at it only since dusk
		var big := i % 6 != 0
		var p := Vector3(-0.60 + 0.05 * sin(i * 3.1) + 0.13 * sin(i * 1.9), 0.006 + 0.0013 * i, -0.36 + 0.075 * cos(i * 2.3)) if big else Vector3(0.34 + 0.08 * sin(i), 0.006 + 0.0006 * i, -0.38 + 0.07 * cos(i))
		var a := i * 1.3
		var d := Vector3(cos(a), 0, sin(a))
		k.tube(["wo.#6d6048", "wo.#7f7357", "wo.#57493a"][i % 3], PackedVector3Array([p + d * 0.062, p + d * 0.02 + Vector3(0, 0.008, 0) + Vector3(-d.z, 0, d.x) * 0.006, p - d * 0.058]), [0.0022, 0.0066, 0.0022], 5, true)
	k.pop()
	# the line, from the house to a post that stands in the salt
	var A := HOUSE + Vector3(-X - 0.02, 2.16, -Z + 0.30)
	var B := Vector3(11.55, 2.10, 21.35)
	k.tube(HIDE, PackedVector3Array([Vector3(B.x, 0.0, B.z), Vector3(B.x + 0.015, 1.2, B.z), B + Vector3(-0.01, 0.10, 0)]), [0.034, 0.030, 0.026], 9, true)
	k.lathe_at("salt.h", v2(B.x, B.z), PackedVector2Array([v2(0.24, 0.0), v2(0.12, 0.09), v2(0.03, 0.13)]), 24)
	k.sol_cyl(Vector3(B.x, 0, B.z), 0.06, 2.1)
	var M := (A + B) * 0.5 - Vector3(0, 0.075, 0)
	k.tube("rope", PackedVector3Array([A, A.lerp(B, 0.25) - Vector3(0, 0.055, 0), M, A.lerp(B, 0.75) - Vector3(0, 0.055, 0), B]), 0.0045, 5)
	k.push(Transform3D(Basis(Vector3.UP, -atan2(B.z - A.z, B.x - A.x)), M))
	_shirt(k)
	k.pop()
	# somebody has to be within call. Her bed is of the palace, her blanket too. The bell hangs on the horizon
	k.push(Transform3D(Basis.IDENTITY, Vector3(11.10, 0.0, 28.75)))
	for x: float in [-0.46, 0.46]:
		for w: float in [-0.98, 0.98]:
			k.tube("iron", PackedVector3Array([Vector3(x, 0.0, w), Vector3(x, 0.96 if w > 0.0 else 0.70, w)]), 0.013, 8, true)
			k.ball("iron", Vector3(x, 0.96 if w > 0.0 else 0.70, w), 0.019, 10)
	for w: float in [-0.98, 0.98]:
		var y := 0.90 if w > 0.0 else 0.64
		k.tube("iron", PackedVector3Array([Vector3(-0.46, y, w), Vector3(0.46, y, w)]), 0.010, 7)
		for i in 5:
			k.tube("iron", PackedVector3Array([Vector3(-0.30 + 0.15 * i, 0.34, w), Vector3(-0.30 + 0.15 * i, y, w)]), 0.006, 6)
	k.bx("iron", -0.46, 0.315, -0.98, 0.46, 0.345, 0.98, 0.004)
	k.put(Parts.cushion(k, "mu.cm", 0.88, 1.90, 0.15, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.345, 0.0)))
	k.put(Parts.cushion(k, "wo.#514f4b", 0.93, 1.30, 0.08, "wo.#3a3733"), Transform3D(Basis.IDENTITY, Vector3(0, 0.47, -0.30)))
	k.put(Parts.pillow(k, "mu.cm", 0.58, 0.35, 0.11), Transform3D(Basis(Vector3.UP, -0.08), Vector3(0.0, 0.48, 0.70)))
	k.sol_box(-0.48, 0.0, -1.0, 0.48, 0.52, 1.0)
	k.put(Homes._shoes(k, 1), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2).scaled(Vector3.ONE * 0.88), Vector3(0.66, 0.0, 0.30)))
	z.bed(Vector3(0, 0.50, -0.06), Vector3.FORWARD)
	k.pop()
	var bell := Vector3(10.47, 1.65, 28.20)
	k.tube("iron", PackedVector3Array([Vector3(10.40, 2.20, 28.20), Vector3(10.47, 2.20, 28.20)]), 0.006, 6, true)
	k.tube("rope", PackedVector3Array([HOUSE + Vector3(-X + 0.05, 2.245, 1.30), Vector3(11.6, 2.215, 28.20), Vector3(10.47, 2.205, 28.20), bell + Vector3(0, 0.055, 0)]), 0.0024, 5)
	k.push(Transform3D(Basis.IDENTITY, bell))
	k.lathe("bron", PackedVector2Array([v2(0.038, -0.030), v2(0.036, -0.022), v2(0.024, 0.006), v2(0.021, 0.032), v2(0.010, 0.046), v2(0.0, 0.050)]), 22)
	k.ball("iron", Vector3(0, -0.030, 0), 0.008, 8)
	k.pop()
	z.thing({"id": "harem.night.bench", "p": Vector3(13.6, 0.5, 23.9), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.night.beans", "p": Vector3(13.18, 0.6, 23.98), "kind": "take", "reach": 1.9})
	z.thing({"id": "harem.night.shirt", "p": M - Vector3(0, 0.5, 0), "kind": "look", "reach": 2.6})
	z.thing({"id": "harem.night.maid", "p": Vector3(11.1, 0.5, 28.75), "kind": "sit", "reach": 1.9})
	z.thing({"id": "harem.night.bell", "p": bell, "kind": "look", "reach": 2.2})
