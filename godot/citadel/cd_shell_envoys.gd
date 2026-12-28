extends RefCounted
## THE ENVOYS' HOUSE from without: a house that takes nobody's side. Long lime walls on a stone foot, the same for all; no frieze, no emblem, no flag. Whose room is
## whose one can only tell from the wall-walk, by how each has asked to have its light: an iron pipe; seven clay pipes cut slantwise to the sun; a bare mast with one
## yellow cloth; a pane of green glass in a roof of moss; a black drum shut with a lid of gold; bamboo, and steam coming out of it. Over
## the kitchen, which belongs to all six, stands a chimney as large as the kitchen, under slates, with two wings that are shut when it snows. Over the hall five squares,
## each set crosswise on the last, and at the top nothing.
## Axes: the house's own (cd_z_envoys.gd), set down at AT.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Envoys := preload("res://citadel/cd_z_envoys.gd")
const Abroad := preload("res://citadel/cd_envoys_rooms.gd")
const Hearth := preload("res://citadel/cd_envoys_hearth.gd")
const Clay := preload("res://citadel/cd_envoys_clay.gd")
const Voth := preload("res://citadel/cd_envoys_voth.gd")

const AT := Vector3(-181.0, 0.4, 145.0)
const G := -0.3                          # the walls' foot, in the citadel's own height
const DECK := 5.60                       # the low roofs, over the house's floor
const LIME := {"lean": 0.03, "foot": [["poly", 0.95, 0.09]], "body": YELLOW, "frieze": {}, "cap": "cu.sl", "crest": ""}
const TIMBER := "beam.k"
const YELLOW := "pt.#cc8f17"      # (guests are to find the house by themselves)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a rectangle of the house, in the citadel's axes
static func at(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(x0 + AT.x, z0 + AT.z, x1 + AT.x, z1 + AT.z)


## the citadel's height of something that lies y over the house's floor
static func up(y: float) -> float:
	return y + AT.y


## an opening in a lime wall: y over the house's floor, foot = the wall's own; nothing stands in it, for one sees straight in
static func hole(x: float, y: float, w: float, h: float, foot: float, o := {}) -> Dictionary:
	var op := {"x": x, "y": y - foot, "w": w, "h": h, "head": "flat", "orders": [[0.11, -0.03, "cu.sl"]], "rev": "lime", "deep": 0.30, "sill": "cu.sl", "brow": "", "pic": false}
	op.merge(o, true)
	return op


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	_walls(z, k)
	k.push(Transform3D(Basis.IDENTITY, AT))
	_steps(z, k)
	_porch(z, k)
	_north(z, k)
	_south(z, k)
	_yard(z, k)
	k.pop()
	_firs(z, k)
	_grounds(z, k)


# ------------------------------------------------------------------ the walls
static func _walls(z: Node3D, k: Cd) -> void:
	var foot := G - AT.y
	var row: Array = []
	for i in 9:
		row.append(hole(-16.0 + 4.0 * i, 6.20, 1.2, 1.10, DECK - 0.1, {"orders": [], "rev": "trav", "sill": "trav", "deep": 0.42}))
	Shell.block(z, at(-21.9, -7.9, 18.9, 7.9), G, up(8.9), LIME, {0: row, 2: row.duplicate(true)}, {"behind": false, "gold": "", "from": {0: up(DECK - 0.1), 1: up(7.3), 2: up(DECK - 0.1)}, "bare": true})
	# the north range: iron, earth, lime; and before its east end the monk's one window
	var w := {"orders": [[0.14, -0.04, "cu.sl"]], "rev": "cu.sl", "deep": 0.36}
	Shell.block(z, at(-21.9, -21.9, 18.9, -7.9), G, up(DECK + 0.6), LIME, {0: [hole(-1.5 + 17.4, 1.7, 1.6, 1.6, foot, w), hole(-1.5 + 8.6, 1.7, 1.6, 1.6, foot, w),
			{"x": -1.5 - 7.7, "y": -foot, "w": 1.3, "h": 2.3, "head": "flat", "door": true, "shut": false, "orders": [], "rev": "lime", "deep": 0.5, "sill": "brk"}],
		1: [hole(0.1, 0.62, 1.15, 3.0, foot, {"orders": [], "deep": 0.26, "sill": "blkw"})]}, {"behind": false, "gold": "", "skip": [2], "bare": true})
	# the kitchen, a little lower
	var ops: Array = []
	for x: float in [6.6, 1.4, -4.2]:
		ops.append(hole(x, 1.35, 1.2, 1.5, foot, {"head": "trap", "orders": [[0.17, -0.03, "pt.bk"]], "deep": 0.26}))
	Shell.block(z, at(-4.7, -34.9, 18.9, -21.9), G, up(5.85), LIME, {0: ops, 1: [{"x": -0.4, "y": AT.y - G, "w": 1.4, "h": 2.4, "head": "flat", "door": true, "shut": false, "rev": "lime", "deep": 0.93, "sill": "cu.sl",
		"orders": [[0.17, -0.03, "pt.bk"], [0.05, 0.03, TIMBER]]}]}, {"behind": false, "gold": "", "skip": [2], "hole": at(foot_(0), foot_(1), foot_(2), foot_(3))})
	# the south range: water, moss, violet; one long window under its eave, and otherwise nothing
	Shell.block(z, at(-21.9, 7.9, 18.9, 21.9), G, up(DECK + 0.6), LIME, {2: [hole(-11.5, 3.60, 5.4, 0.55, foot, {"fill": "gl.frost", "fill_d": 0.16, "deep": 0.3})]}, {"behind": false, "gold": "", "skip": [0], "bare": true})
	Roofs.life(z, Rect2(AT.x - 20.6, AT.z - 6.6, 38.0, 13.2), up(8.3), 31, {"keep": [Rect2(AT.x - 8.6, AT.z - 6.6, 14.2, 13.2)], "fill": 0.40, "kinds": ["pots", "bed", "dry", "shade"]})
	Roofs.life(z, Rect2(AT.x - 3.9, AT.z - 34.0, 21.6, 11.2), up(5.25), 33, {"keep": [Rect2(AT.x + foot_(0) - 0.4, AT.z + foot_(1) - 0.4, foot_(2) - foot_(0) + 0.8, foot_(3) - foot_(1) + 0.8)], "fill": 0.70, "kinds": ["line", "dry", "line", "pots", "bed", "catch"]})


# ------------------------------------------------------------------ over the hall
static func _steps(_z: Node3D, k: Cd) -> void:
	var T: Vector2 = Envoys.T
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-21.3, -7.3, 18.3, 7.3), [Cd.moved(Cd.rect2(-5.2, -5.2, 5.2, 5.2), T)]):
		k.flat("clay", q, 8.30, true)
		k.sol_floor(q, 8.30, 0.4)
	k.push(Transform3D(Basis.IDENTITY, Vector3(T.x, 0, T.y)))
	for n in 5:
		var q: Array = Envoys.WELL[n]
		var d: float = float(q[0]) + 0.42
		var y0: float = 8.29 if n == 0 else float(q[2]) + 0.02
		var y1: float = float(q[3]) + 0.12 if n < 4 else 11.30
		if n == 0:
			y0 = 7.9
			y1 = 8.95
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.25 * float(q[1])), Vector3.ZERO))
		var inner: float = float(Envoys.WELL[n + 1][0]) if n < 4 else float(q[0]) + 0.02
		for i in 4:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
			if n < 4:      # lime over beams; on the beams' ends a slab of slate
				k.bx(YELLOW, -d, y0, inner * 0.70, d, y1, d, 0.02, "bn")
				k.bx("cu.sl", -d - 0.07, y1, d - 0.32, d + 0.07, y1 + 0.075, d + 0.07, 0.01, "b")
			else:
				k.bx(YELLOW, -d + 0.05, y0, inner, d - 0.05, y1, d - 0.05, 0.02, "bn")
				k.bx("cu.sl", -d, y1, inner - 0.01, d, y1 + 0.06, d, 0.01)
			k.pop()
		k.pop()
	k.pop()


# ------------------------------------------------------------------ the porch: six posts of old timber between two ends of wall
static func _porch(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var a := minf(s * 9.02, s * 9.9)
		var b := maxf(s * 9.02, s * 9.9)
		k.sb("poly", 18.6, -1.6, a - (0.06 if s < 0.0 else 0.0), 24.62, 0.55, b + (0.06 if s > 0.0 else 0.0), 0.02)
		k.sb(YELLOW, 18.6, 0.55, a, 24.5, 7.0, b, 0.0)
	# beams' ends, a board, lime, slate
	for i in 27:
		var q := -9.7 + 0.746 * i
		k.bx(TIMBER, 24.2, 7.02, q - 0.075, 25.10 - 0.10, 7.20, q + 0.075, 0.012, "w")
	k.bx("smok.w", 18.6, 7.20, -10.35, 25.15, 7.255, 10.35, 0.0)
	for s: float in [-1.0, 1.0]:
		for i in 8:
			k.bx(TIMBER, 18.9 + 0.76 * i - 0.075, 7.02, minf(s * 9.6, s * 10.25), 18.9 + 0.76 * i + 0.075, 7.20, maxf(s * 9.6, s * 10.25), 0.012, "n" if s > 0.0 else "s")
	k.sb(YELLOW, 18.6, 7.255, -10.05, 24.85, 7.86, 10.05, 0.02, "b")
	k.bx("cu.sl", 18.6, 7.86, -10.18, 24.98, 7.95, 10.18, 0.012)
	k.flat("clay", Cd.rect2(18.8, -9.7, 24.5, 9.7), 7.955, true)
	# down to the garden: four risers the width of the way between the posts
	k.flat("trav", Cd.rect2(24.6, -3.35, 25.7, 3.35), 0.0, true)
	k.sol_floor(Cd.rect2(24.5, -3.35, 25.75, 3.35), 0.0, 1.2)
	for s: float in [-1.0, 1.0]:
		k.flat("trav", Cd.rect2(24.6, minf(s * 3.35, s * 9.9), 25.2, maxf(s * 3.35, s * 9.9)), 0.0, true)
		k.bx("poly", 24.6, -1.6, minf(s * 3.35, s * 9.9), 25.2, -0.02, maxf(s * 3.35, s * 9.9), 0.0, "tw")
		k.sol_floor(Cd.rect2(24.5, minf(s * 3.35, s * 9.9), 25.2, maxf(s * 3.35, s * 9.9)), 0.0, 1.2)
		k.sb("cu.sl", 24.6, -1.4, s * 3.62 - 0.25, 28.0, 0.10, s * 3.62 + 0.25, 0.02)
	Sets.flight(z, Vector3(25.7, 0.0, 0.0), v2(1, 0), 6.74, 0.62, 2.5, {"key": "trav", "sides": [-1, 1]})


# ------------------------------------------------------------------ the north range's roof
static func _north(z: Node3D, k: Cd) -> void:
	var holes: Array = []
	for q: Array in Clay.COINS:
		holes.append(Cd.ring(20, float(q[2]) + 0.02, v2(q[0], q[1])))
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-21.3, -21.3, 18.3, -7.6), holes):
		k.flat("clay", q, DECK, true)
	k.sol_floor(Cd.rect2(-21.3, -21.3, 18.3, -7.6), DECK, 0.4)
	# the Republic: a pipe
	var x := -12.55
	k.sb("fe", x - 0.62, DECK, -20.9, x + 0.62, DECK + 0.10, -19.66, 0.01)
	k.sb("fe", x - 0.26, DECK + 0.1, -20.54, x + 0.26, DECK + 4.1, -20.02, 0.01)
	for i in 4:
		k.bx("fe.w", x - 0.30, DECK + 0.6 + 1.0 * i, -20.58, x + 0.30, DECK + 0.72 + 1.0 * i, -19.98, 0.008)
	for q: Array in [[-0.2, -0.2], [0.2, -0.2], [-0.2, 0.2], [0.2, 0.2]]:
		k.bx("fe", x + float(q[0]) - 0.025, DECK + 4.1, -20.28 + float(q[1]) - 0.025, x + float(q[0]) + 0.025, DECK + 4.42, -20.28 + float(q[1]) + 0.025, 0.0)
	k.taper("fe", Cd.rect2(x - 0.48, -20.76, x + 0.48, -19.80), DECK + 4.42, Cd.rect2(x - 0.05, -20.33, x + 0.05, -20.23), DECK + 4.72, {})
	# over the way to the kitchen a slit of glass, as long as it is, tilted to the light
	for q: Array in [[6.52, 6.60, 0.10], [7.06, 7.14, 0.42]]:
		k.sb("cu.sl", q[0], DECK, -20.98, q[1], DECK + float(q[2]), -8.42, 0.012)
	for zz: float in [-20.98, -8.50]:
		k.prism("cu.sl", PackedVector2Array([v2(6.60, zz), v2(7.06, zz), v2(7.06, zz + 0.08), v2(6.60, zz + 0.08)]), DECK, DECK + 0.12)
	k.quad("gl.frost.o", Vector3(6.58, DECK + 0.11, -20.94), Vector3(6.58, DECK + 0.11, -8.46), Vector3(7.08, DECK + 0.43, -8.46), Vector3(7.08, DECK + 0.43, -20.94), Vector3(-0.54, 0.84, 0.0))
	for i in 14:
		var w := lerpf(-20.94, -8.46, i / 13.0)
		k.tube("fe.w", PackedVector3Array([Vector3(6.57, DECK + 0.115, w), Vector3(7.09, DECK + 0.445, w)]), 0.014, 5)
	# Yuni: seven pipes of clay, their mouths to the noon
	for q: Array in Clay.COINS:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], DECK - 0.02, q[1])))
		k.put(_cowl(k, q[2]), Transform3D.IDENTITY)
		k.sol_cyl(Vector3.ZERO, float(q[2]) + 0.14, 1.2)
		k.pop()
	# the History Monks: a mast
	k.lathe_at("cu.sl", v2(16.2, -19.4), PackedVector2Array([v2(0.42, DECK), v2(0.36, DECK + 0.36), v2(0.0, DECK + 0.36)]), 8)
	k.tube("blkw", PackedVector3Array([Vector3(16.2, DECK + 0.3, -19.4), Vector3(16.2, DECK + 9.2, -19.4)]), [0.095, 0.055], 10, true)
	k.sol_cyl(Vector3(16.2, DECK, -19.4), 0.36, 1.6)
	var L := 6.6
	Parts.cloth(k, "fl.sf", 0.85, L, 8, 40, func(u: float, v: float) -> Vector3:
		return Vector3(16.2 + 0.05 + 0.03 * sin(v * 7.0), DECK + 9.05 - v * L, -19.4 - 0.06 - u * 0.85), false, true)
	for e in 5:
		k.tube("rope", PackedVector3Array([Vector3(16.2, DECK + 9.05 - L * 0.25 * e, -19.4), Vector3(16.25, DECK + 9.05 - L * 0.25 * e, -19.47)]), 0.010, 5)
	Garden.steam(z, AT + Vector3(x, DECK + 4.4, -20.28), 0.35, {"n": 14, "size": 1.6, "up": 0.9, "a": 0.10, "life": 5.0, "col": Color(0.52, 0.52, 0.55), "far": 200.0})


## a pipe of the roof's own clay over a round hole r wide, cut slantwise: its back stands up to the south, and the noon looks in over its lip
static func _cowl(k: Cd, r: float) -> String:
	var nm := "env_cowl_%d" % int(r * 100.0)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 160.0)
	var R := r + 0.11
	var top := func(z_: float) -> float:
		return 0.30 + (z_ + R) * 0.95
	var foot := PackedVector3Array()
	var out := PackedVector3Array()
	var lip := PackedVector3Array()
	var inn := PackedVector3Array()
	var low := PackedVector3Array()
	for j in 33:
		var b := TAU * j / 32.0
		var d := Vector3(cos(b), 0, sin(b))
		foot.append(d * (R + 0.05) + Vector3(0, 0.0, 0))
		out.append(d * R + Vector3(0, float(top.call(d.z * R)), 0))
		lip.append(d * r + Vector3(0, float(top.call(d.z * r)) - 0.01, 0))
		inn.append(d * r + Vector3(0, float(top.call(d.z * r)) - 0.01, 0))
		low.append(d * r + Vector3(0, -0.45, 0))
	p.sheet("clay", [foot, out], false, -1.0)
	p.sheet("cu.sl", [out, lip], false, -1.0)
	p.sheet("ad.#8a7358", [low, inn], false, 1.0)
	return nm


# ------------------------------------------------------------------ the south range's roof
static func _south(z: Node3D, k: Cd) -> void:
	var P := v2(Abroad.PANE[0], Abroad.PANE[1])
	var R: float = Abroad.PANE[2]
	var B := Cd.rect2(-15.4, 13.2, -12.0, 15.6)
	var moss := Cd.rect2(-3.6, 8.2, 6.9, 21.3)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-21.3, 7.6, 18.3, 21.3), [B, moss]):
		k.flat("clay", q, DECK, true)
	k.sol_floor(Cd.rect2(-21.3, 7.6, 18.3, 21.3), DECK, 0.4)
	# the Dalab: moss up here as well, and the pane in it
	for q: PackedVector2Array in Rooms.cut(moss, [Cd.ring(48, R + 0.02, P)]):
		k.flat("moss", q, DECK + 0.10, true)
	for q: Array in [[-3.75, 8.2, -3.6, 21.3], [6.9, 8.2, 7.05, 21.3]]:
		k.bx("ghat", q[0], DECK - 0.02, q[1], q[2], DECK + 0.24, q[3], 0.02, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(P.x, 0, P.y)))
	k.lathe("ghat", PackedVector2Array([v2(R + 0.42, DECK + 0.08), v2(R + 0.40, DECK + 0.20), v2(R + 0.02, DECK + 0.20)]), 48)
	k.lathe("ghat", PackedVector2Array([v2(R + 0.02, DECK + 0.20), v2(R + 0.02, 5.32)]), 48)
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(P.x, 5.345, P.y)))
	k.plate("gl.moss.o", Cd.ring(48, R + 0.03), 0.0, {"pic": true})
	k.pop()
	var g: RefCounted = z.grow()
	for i in 34:
		var a := i * 2.39996
		var d := R + 0.75 + 0.12 * i
		var p := P + v2(cos(a), sin(a) * 1.35) * d
		if p.x > -3.3 and p.x < 6.6 and p.y > 8.6 and p.y < 21.0:
			g.put(["fern", "mondo", "fern", "tussock"][i % 4], AT + Vector3(p.x, DECK + 0.10, p.y), INF, 0.45 + 0.05 * (i % 5))
	# Voth: a drum, black, a ring of glass round its top, and a lid of gilt that lets in no more than that
	k.push(Transform3D(Basis.IDENTITY, Vector3(Voth.M.x, DECK, Voth.M.y)))
	k.lathe("basp", PackedVector2Array([v2(3.10, 0.0), v2(3.10, 0.16), v2(2.86, 0.22), v2(2.86, 0.30), v2(2.74, 0.30)]), 72)
	k.lathe("gl.frost.o", PackedVector2Array([v2(2.76, 0.30), v2(2.76, 0.96)]), 72)
	for i in 24:
		var a := TAU * (i + 0.5) / 24.0
		k.tube("fe.w", PackedVector3Array([Vector3(cos(a) * 2.78, 0.28, sin(a) * 2.78), Vector3(cos(a) * 2.78, 0.98, sin(a) * 2.78)]), 0.018, 5)
	k.lathe("basp", PackedVector2Array([v2(2.74, 0.96), v2(2.90, 0.96), v2(2.98, 1.02), v2(2.98, 1.10), v2(2.80, 1.14)]), 72)
	k.lathe("gbeat", PackedVector2Array([v2(2.82, 1.13), v2(2.80, 1.18), v2(2.1, 1.30), v2(1.2, 1.40), v2(0.0, 1.44)]), 72)
	k.sol_cyl(Vector3.ZERO, 2.9, 1.2)
	k.pop()
	# the Lizardmen: slats of bamboo, and the bath's breath between them
	k.push(Transform3D(Basis.IDENTITY, Vector3(-13.7, DECK, 14.4)))
	for q: Array in [[-1.7, -1.2], [1.7, -1.2], [1.7, 1.2], [-1.7, 1.2]]:
		k.bx(TIMBER, q[0] - 0.08, -0.3, float(q[1]) - 0.08, q[0] + 0.08, 1.45, float(q[1]) + 0.08, 0.01)
	for i in 8:
		var y := 0.10 + 0.17 * i
		for s: float in [-1.0, 1.0]:
			k.tube("bamb", PackedVector3Array([Vector3(-1.85, y, s * 1.2), Vector3(1.85, y, s * 1.2)]), 0.045, 7, true)
			k.tube("bamb", PackedVector3Array([Vector3(s * 1.7, y + 0.085, -1.35), Vector3(s * 1.7, y + 0.085, 1.35)]), 0.045, 7, true)
	k.flat("reedm", Cd.rect2(-1.7, -1.2, 1.7, 1.2), -0.25, true)
	for i in 14:
		k.tube("bamb", PackedVector3Array([Vector3(-2.1 + 0.323 * i, 1.52, -1.6), Vector3(-2.1 + 0.323 * i, 1.52, 1.6)]), 0.05, 7, true)
	k.sol_box(-1.8, 0, -1.3, 1.8, 1.5, 1.3)
	k.pop()
	Garden.steam(z, AT + Vector3(-13.7, DECK + 1.0, 14.4), 2.4, {"n": 26, "size": 2.0, "up": 0.7, "a": 0.13, "life": 6.0, "col": Color(0.92, 0.95, 0.95), "far": 300.0})


# ------------------------------------------------------------------ behind: the kitchen's door
static func _yard(z: Node3D, k: Cd) -> void:
	_chimney(z, k)
	# a bench, boots, a broom, a lamp
	k.sb("cu.sl", 19.0, -0.9, -26.6, 19.5, 0.44, -24.6, 0.02)
	for j in 3:
		k.put(Sets.boots(k, ["br", "gy", "br"][j]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2 * j), Vector3(19.25, -0.02, -29.35 - 0.52 * j)))
	k.tube("wood", PackedVector3Array([Vector3(19.35, -0.05, -31.4), Vector3(19.02, 1.55, -31.3)]), 0.015, 6, true)
	k.lathe_at("straw", v2(19.35, -31.4), PackedVector2Array([v2(0.16, -0.10), v2(0.05, 0.34), v2(0.0, 0.36)]), 12)
	Garden.lamp(z, AT + Vector3(20.1, 0.0, -29.3), 1.3, "g.amber", "fe", 1.0, 8.0)


const ROOF := 5.25                       # the kitchen's own, over the house's floor
const OUT := 0.30                        # so much thicker than its boards is the chimney

## where it comes out of the roof: x0, z0, x1, z1
static func foot_(i: int) -> float:
	var h: Vector2 = Hearth.wide(ROOF) + Vector2.ONE * OUT
	return [Hearth.M.x - h.x, Hearth.M.y - h.y, Hearth.M.x + h.x, Hearth.M.y + h.y][i]


## THE CHIMNEY OF THE SIX from without: four slopes of slate with lead over their edges, a collar of oak, and on the collar two wings of boards that stand open like the covers of a book. The
## noon looks in between them
static func _chimney(z: Node3D, k: Cd) -> void:
	var top: float = Hearth.TOP
	var R: float = Hearth.SKY + OUT
	var hull := PackedVector3Array()
	for j in 4:
		var q: Array = Hearth.slope(j, OUT, ROOF - 0.10)
		var W: float = q[1]
		var L: float = q[2]
		k.push(q[0])
		k.plate("rf.sl", PackedVector2Array([v2(-W, 0.0), v2(W, 0.0), v2(q[3], L), v2(-float(q[3]), L)]), 0.0, {"back": true})
		k.bx("lead.p", -W - 0.02, 0.0, -0.035, W + 0.02, 0.24, 0.0, 0.0, "stb")      # (a strip of lead where it meets the roof)
		k.pop()
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			var lo := Vector3(foot_(2) if a > 0.0 else foot_(0), ROOF, foot_(3) if b > 0.0 else foot_(1))
			var hi := Vector3(Hearth.M.x + a * R, top, Hearth.M.y + b * R)
			k.tube("lead.p", PackedVector3Array([lo, hi]), 0.060, 7)
			hull.append(lo)
			hull.append(hi + Vector3(0, 0.4, 0))
	k.sol_hull(hull)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-4.1, -34.3, 18.3, -21.9), [Cd.rect2(foot_(0), foot_(1), foot_(2), foot_(3))]):
		k.sol_floor(q, ROOF, 0.4)
	# the collar, black within
	k.push(Transform3D(Basis.IDENTITY, Vector3(Hearth.M.x, 0.0, Hearth.M.y)))
	var s: float = Hearth.SKY
	for i in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
		k.quad("tue", Vector3(-s, top - 0.02, -s), Vector3(s, top - 0.02, -s), Vector3(s, top + 0.42, -s), Vector3(-s, top + 0.42, -s), Vector3(0, 0, 1))
		k.quad("smok.w", Vector3(-R - 0.05, top - 0.08, R + 0.05), Vector3(R + 0.05, top - 0.08, R + 0.05), Vector3(R + 0.05, top + 0.42, R + 0.05), Vector3(-R - 0.05, top + 0.42, R + 0.05), Vector3(0, 0, 1))
		k.pop()
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-R - 0.05, -R - 0.05, R + 0.05, R + 0.05), [Cd.rect2(-s, -s, s, s)]):
		k.flat("lead.p", q, top + 0.42, true)
		k.flat("smok.w", q, top - 0.08, false)
	# the wings: boards on two battens, an iron stay to each, and the rope that pulls it to
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.BACK, -e * 0.62), Vector3(e * (s + 0.06), top + 0.43, 0.0)))
		for i in 9:
			var a := -s - 0.22 + (2.0 * s + 0.44) * i / 9.0
			k.bx("smok.w", -0.018, 0.0, a + 0.004, 0.018, 1.62 - 0.02 * (i % 3), a + (2.0 * s + 0.44) / 9.0 - 0.004, 0.003)
		for y: float in [0.30, 1.22]:
			k.bx("beam.k", minf(e * 0.018, e * 0.075), y, -s - 0.16, maxf(e * 0.018, e * 0.075), y + 0.11, s + 0.16, 0.006)
		k.pop()
		var tip := Vector3(e * (s + 0.06), top + 0.43, 0.0) + Basis(Vector3.BACK, -e * 0.62) * Vector3(0, 1.10, 0)
		for b: float in [-1.0, 1.0]:
			k.tube("fe", PackedVector3Array([Vector3(e * (R - 0.02), top + 0.43, b * (s + 0.12)), tip + Vector3(0, 0, b * (s + 0.12))]), 0.013, 6)
		k.tube("rope", PackedVector3Array([tip + Vector3(0, 0.36, 0.60), Vector3(e * 0.62, top + 0.2, 0.70)]), 0.008, 5)
	k.pop()
	Garden.steam(z, AT + Vector3(Hearth.M.x, top + 0.9, Hearth.M.y), 0.9, {"n": 26, "size": 3.2, "up": 1.1, "a": 0.12, "life": 8.0, "col": Color(0.70, 0.71, 0.75), "far": 300.0})


# ------------------------------------------------------------------ the ground between the house and the garden
static func land(x: float, z: float) -> float:
	if z < -9.9 and z > -21.85:      # (the monk's gravel lies level, behind a kerb)
		return -0.05
	var far := -0.70 + 0.0255 * (z + 9.0)
	return lerpf(-0.02, far, smoothstep(23.9, 26.2, x))


# ------------------------------------------------------------------ behind it, between the iron room and the kitchen
## a few firs, black by noon, and the needles of a great many years
static func _firs(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	Ground.sheet(k, Vector3.ZERO, "needl", -200.6, 111.6, -185.9, 122.95, 0.035)
	var y := func(x: float, w: float) -> float: return Ground.inner(x, w).x - 0.07
	for q: Array in [[-198.3, 113.4, "cedar.s", 0.86], [-194.2, 114.6, "pagfir", 0.66], [-189.4, 113.6, "cedar.s", 1.0], [-197.0, 118.4, "pagfir", 0.74], [-191.8, 118.9, "cedar.s", 0.92], [-188.0, 117.9, "cedar", 0.46]]:
		g.put(q[2], Vector3(q[0], float(y.call(q[0], q[1])) - 0.05, q[1]), INF, q[3])
	for q: Array in [[-195.3, 116.6, 1.45, 0], [-194.3, 117.7, 0.80, 1], [-189.6, 120.9, 1.7, 2], [-190.6, 115.7, 1.05, 3]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[2]) * 9.0).scaled(Vector3(q[2], float(q[2]) * 0.8, q[2])), Vector3(q[0], float(y.call(q[0], q[1])) - 0.08, q[1])))
		k.put(Garden.boulder(k, q[3], "river.d"), Transform3D.IDENTITY)
		k.pop()
		k.sol_cyl(Vector3(q[0], -0.4, q[1]), float(q[2]) * 0.52, 0.72 + float(q[2]) * 0.28)
	for j in 95:
		var p := v2(rng.randf_range(-200.2, -186.4), rng.randf_range(111.8, 122.4))
		g.put("fern.d", Vector3(p.x, float(y.call(p.x, p.y)), p.y), INF, rng.randf_range(0.55, 1.0))


static func _grounds(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	var sheet := func(key: String, x0: float, z0: float, x1: float, z1: float, cell: float, f: Callable) -> void:
		var nx := ceili((x1 - x0) / cell)
		var nz := ceili((z1 - z0) / cell)
		var rows: Array = []
		for j in nz + 1:
			var row := PackedVector3Array()
			for i in nx + 1:
				var x := lerpf(x0, x1, float(i) / nx)
				var q := lerpf(z0, z1, float(j) / nz)
				row.append(Vector3(x, land(x, q) + float(f.call(x, q)), q))
			rows.append(row)
		k.sheet(key, rows, false, -1.0)
	# before the monk's window: sand, raked, and nobody has walked on it
	var stones := [Vector3(21.5, 0.50, -17.9), Vector3(23.3, 0.80, -12.7), Vector3(24.2, 0.50, -14.0)]
	k.flat("rake.p", Cd.rect2(18.9, -21.8, 26.12, -10.0), -0.05, true)
	var at_ := PackedVector3Array()
	for s: Vector3 in stones:
		at_.append(Vector3(s.x + AT.x, s.z + AT.z, s.y))
	var m: ShaderMaterial = z.mats.mat("rake.p")
	m.set_shader_parameter("at", at_)
	m.set_shader_parameter("n", at_.size())
	for j in 3:
		var s: Vector3 = stones[j]
		k.push(Transform3D(Basis(Vector3.UP, [0.4, 2.2, 1.1][j]).scaled(Vector3(s.y / 0.54, [2.9, 1.35, 0.75][j], s.y / 0.60)), Vector3(s.x, -0.12, s.z)))
		k.put(Garden.boulder(k, j), Transform3D.IDENTITY)
		k.pop()
		k.sol_cyl(Vector3(s.x, -0.8, s.z), s.y * 0.95, 1.6)
	k.lathe_at("food.crust", v2(22.15, -15.75), PackedVector2Array([v2(0.0385, -0.052), v2(0.0400, -0.046), v2(0.0375, -0.041), v2(0.030, -0.0395), v2(0.0, -0.0390)]), 22)      # a biscuit
	for i in 7:
		k.lathe_at("food.nut", v2(22.15, -15.75) + (v2(cos(TAU * i / 6.0), sin(TAU * i / 6.0)) * 0.021 if i < 6 else Vector2.ZERO), PackedVector2Array([v2(0.0022, -0.0398), v2(0.0, -0.0385)]), 6)
	k.sb("cu.sl", 26.12, -1.5, -21.8, 26.40, 0.06, -10.0, 0.02)
	k.sb("cu.sl", 18.9, -1.5, -10.0, 26.40, 0.06, -9.86, 0.02)
	# before the kitchen: what one eats, and a path down to the garden's little gate
	sheet.call("soil", 18.9, -36.0, 26.3, -21.8, 0.6, func(_x: float, _q: float) -> float: return 0.0)
	sheet.call("cu.cm", 18.9, -28.9, 26.5, -27.1, 0.6, func(_x: float, _q: float) -> float: return 0.03)
	var g: RefCounted = z.grow()
	for i in 5:
		var q: float = [-23.0, -24.5, -26.0, -30.3, -31.8][i]
		for j in 9:
			var x := 20.6 + 0.62 * j
			g.put(["cabb.vi", "beans", "greens", "melon", "tea"][i], AT + Vector3(x, land(x, q), q), INF, 0.85)
	for i in 6:
		var x := 20.4 + 1.0 * i
		g.put("tea", AT + Vector3(x, land(x, -34.2), -34.2), INF, 1.1)
	# before the violet room: black gravel, black stones, and iris standing in it as if it were water
	sheet.call("grav", 18.9, 9.95, 26.3, 22.2, 0.6, func(_x: float, _q: float) -> float: return 0.0)
	sheet.call("obs", 19.9, 11.0, 25.4, 21.2, 0.4, func(_x: float, _q: float) -> float: return 0.03)
	for i in 46:
		var x := 20.3 + 4.7 * fposmod(i * 0.754877, 1.0)
		var q := 11.4 + 9.4 * fposmod(i * 0.569840, 1.0)
		var near := absf(sin(q * 0.55 + x * 0.35))
		if near < 0.62:
			g.put("iris", AT + Vector3(x, land(x, q) + 0.03, q), INF, 0.95)
	k.sweep("cu.sl", PackedVector2Array([v2(26.3, 22.2), v2(26.3, 9.95)]), PackedVector2Array([v2(0.0, -0.4), v2(0.12, -0.4), v2(0.12, 0.10), v2(0.0, 0.10)]), -0.40, {})
	k.pop()
	Garden.lamp(z, AT + Vector3(24.6, land(24.6, 10.6), 10.6), 1.1, "g.amber", "fe", 0.9, 8.0)
	Garden.lamp(z, AT + Vector3(24.6, land(24.6, -20.9), -20.9), 1.1, "g.amber", "fe", 0.9, 8.0)
	for q: float in [-5.2, 5.2]:
		Garden.lamp(z, AT + Vector3(26.6, -0.62, q), 1.0, "g.amber", "fe", 0.9, 8.0)
	var A := AT
	Garden.floor_(z, A.x + 18.6, A.z - 36.6, A.x + 26.6, A.z - 9.6, 0.6, func(x: float, q: float) -> float: return A.y + land(x - A.x, q - A.z), "EnvoysNorth")
	Garden.floor_(z, A.x + 18.6, A.z + 9.6, A.x + 26.6, A.z + 22.8, 0.6, func(x: float, q: float) -> float: return A.y + land(x - A.x, q - A.z), "EnvoysSouth")
	z.thing({"id": "envoys.front", "p": A + Vector3(24.0, 4.2, 0.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "envoys.gravel", "p": A + Vector3(22.6, 0.4, -15.2), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ what one sees of it when nobody is in
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	Envoys.open_side(k)
	k.flat("trav", Cd.rect2(19.0, -9.0, 24.6, 9.0), -0.01, true)
	k.flat("smok.w", Cd.rect2(19.0, -9.0, 24.6, 9.0), 7.0, false)
	k.on_wall(v2(19.1, -9.05), v2(19.1, 9.05), v2(40, 0), 0.0)
	var arch := Cd.moved(Cd.outline("persian", 3.0, 5.0, 12), v2(9.05, 0.0))
	k.skin("basp", 0.0, 18.1, 0.0, 0.40, [Cd.moved(Cd.rect2(-1.5, -0.01, 1.5, 0.40), v2(9.05, 0.0))])
	k.skin("haz", 0.0, 18.1, 0.40, 7.0, [arch])
	k.mould("trav", arch, Cd.prof_flat(0.14, 0.60, 0.14, 0.02), false)
	k.plate("pt.#17130f", arch, -0.6)
	k.pop()
	for q: Array in [[21.4, -4.4], [21.4, 4.4]]:
		k.put(Parts.glass_lamp(k, 2.7, 1.15, "ln.wh", "iron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 6.98, q[1])))
	# the rooms' windows, dark
	k.quad("win", Vector3(18.3, 0.5, -15.7), Vector3(18.3, 0.5, -14.3), Vector3(18.3, 3.7, -14.3), Vector3(18.3, 3.7, -15.7), Vector3.RIGHT)
	for x: float in [-17.4, -8.6, 0.5, 5.7, 11.3]:
		var zz := -21.3 if x < -5.0 else -34.3
		k.quad("win", Vector3(x - 1.0, 1.1, zz), Vector3(x + 1.0, 1.1, zz), Vector3(x + 1.0, 3.5, zz), Vector3(x - 1.0, 3.5, zz), Vector3.FORWARD)
	for s: float in [-1.0, 1.0]:
		for i in 9:
			k.quad("win", Vector3(-18.4 + 4.0 * i, 6.0, s * 7.2), Vector3(-16.6 + 4.0 * i, 6.0, s * 7.2), Vector3(-16.6 + 4.0 * i, 7.5, s * 7.2), Vector3(-18.4 + 4.0 * i, 7.5, s * 7.2), Vector3(0, 0, s))
	k.pop()
