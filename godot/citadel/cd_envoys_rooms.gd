extends RefCounted
## THE ENVOYS' HOUSE, its rooms (cd_z_envoys.gd builds the hall and calls these): in each the envoy is at home. One stone to a room, one colour, one light:
## iron and embers; smoothed earth and seven coins of sun; lime, one window and one long yellow cloth; a warm pool for guests who have never come; moss under a
## pane of green glass; a violet dark that is lit by a bowl of gold. And the kitchen behind them, where all six of them really live.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const COOL := Color(0.86, 0.93, 1.0)
const WOOD := "wal"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func envoys() -> GDScript:      # (the hall's own file preloads this one)
	return load("res://citadel/cd_z_envoys.gd")


# ------------------------------------------------------------------ the Republic: iron
static func iron(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for x: float in [-4.4, 4.4]:
		win.append({"x": x, "y": 1.7, "w": 1.6, "h": 1.6, "head": "flat", "orders": [[0.16, -0.06, "fe"]], "rev": "fe", "deep": 0.62, "open": true, "sill": "fe", "lamp": [DAY, 4.6, 14.0, 0.5]})
	var r := Rooms.dress(z, "envoys.iron", {"floor": {"key": "fe.w", "border": [[0.5, "fe"]]}, "bands": [[0.0, 0.22, "fe", 0.03], [0.22, 2.30, "fe.w"], [2.30, 2.42, "fe", 0.035], [2.42, 4.30, "fe.w"], [4.30, 4.44, "fe", 0.05], [4.44, 99.0, "fe"]],
		"door": {"g": {"head": "flat", "orders": [[0.18, -0.05, "fe"]], "rev": "fe"}}, "ceil": {"k": "flat", "key": "fe"}}, {"win": {0: win}})
	var rivet: String = envoys().call("rivet", k)
	for i in 5:      # rolled beams, and small ones between them
		var x := -19.4 + 3.2 * i
		k.bx("fe.w", x - 0.15, 4.52, -21.0, x + 0.15, 4.56, -8.4, 0.004)
		k.bx("fe.w", x - 0.025, 4.56, -21.0, x + 0.025, 5.0, -8.4, 0.0, "tb")
		for q in 25:
			for s: float in [-0.10, 0.10]:
				k.put(rivet, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x + s, 4.52, -20.75 + 0.5 * q)))
	for i in 8:
		k.bx("fe", -21.0, 4.84, -20.2 + 1.56 * i, -5.0, 5.0, -20.14 + 1.56 * i, 0.0, "t")
	Sets.on(z, r, 0, func(_L: float) -> void:
		for x: float in [-4.4, 4.4]:
			for i in 3:      # bars, and across them bars
				k.bx("fe", x - 0.4 + 0.4 * i - 0.025, 1.7, -0.30, x - 0.4 + 0.4 * i + 0.025, 3.3, -0.25, 0.0)
				k.bx("fe", x - 0.8, 2.1 + 0.4 * i - 0.025, -0.31, x + 0.8, 2.1 + 0.4 * i + 0.025, -0.24, 0.0)
		# between them the stove: a cube, and a pipe that will not take the short way
		k.bx("fe", -0.75, 0.0, 0.10, 0.75, 1.15, 1.10, 0.015)
		k.bx("fe.w", -0.85, 1.15, 0.02, 0.85, 1.25, 1.18, 0.01)
		k.bx("g.ember", -0.42, 0.34, 1.02, 0.42, 0.90, 1.105, 0.0)
		for i in 5:
			k.bx("fe", -0.42 + 0.21 * i - 0.02, 0.30, 1.10, -0.42 + 0.21 * i + 0.02, 0.94, 1.135, 0.0)
		for i in 4:
			k.bx("fe", -0.46, 0.32 + 0.19 * i, 1.10, 0.46, 0.36 + 0.19 * i, 1.138, 0.0)
		k.sol_box(-0.85, 0, 0, 0.85, 1.25, 1.18)
		var p := [Vector3(0, 1.25, 0.40), Vector3(0, 2.15, 0.40), Vector3(1.15, 2.15, 0.40), Vector3(1.15, 2.85, 0.40), Vector3(-1.15, 2.85, 0.40), Vector3(-1.15, 3.55, 0.40), Vector3(0.45, 3.55, 0.40), Vector3(0.45, 5.0, 0.40)]
		for i in p.size() - 1:
			var a: Vector3 = p[i]
			var b: Vector3 = p[i + 1]
			k.bx("fe.w", minf(a.x, b.x) - 0.12, minf(a.y, b.y) - (0.12 if i > 0 else 0.0), 0.28, maxf(a.x, b.x) + 0.12, maxf(a.y, b.y) + 0.12, 0.52, 0.006)
		k.bx("fe", -1.55, 0.0, 0.30, -1.0, 0.42, 0.85, 0.008, "t")
		for i in 9:
			k.bx("obs", -1.50 + 0.17 * (i % 3), 0.28, 0.36 + 0.16 * (i / 3), -1.36 + 0.17 * (i % 3), 0.42 + 0.03 * (i % 2), 0.49 + 0.16 * (i / 3), 0.01))
	z.omni(Vector3(-13.0, 0.75, -19.3), Color(1.0, 0.34, 0.10), 1.9, 6.5, {"gi": 1.0, "fog": 0.5, "flick": 0.7})
	Sets.on(z, r, 3, func(_L: float) -> void:      # two beds against the west wall, and between them the sign: three swords, straight
		for s: float in [-1.0, 1.0]:
			k.put(_iron_bed(k), Transform3D(Basis.IDENTITY, Vector3(s * 3.1, 0, 0.10)))
			z.bed(Vector3(s * 3.1, 0.40, 1.15), Vector3.BACK, {"quilt": true})
			k.sol_box(s * 3.1 - 0.72, 0, 0, s * 3.1 + 0.72, 0.8, 2.35)
			k.bx("fe", s * 1.86 - 0.28, 0.0, 0.05, s * 1.86 + 0.28, 0.62, 0.55, 0.01)
			k.bx("fe.b", s * 1.86 - 0.05, 0.62, 0.25, s * 1.86 + 0.05, 0.86, 0.35, 0.003)
			k.bx("g.flame", s * 1.86 - 0.012, 0.87, 0.288, s * 1.86 + 0.012, 0.93, 0.312, 0.0)
			k.sol_box(s * 1.86 - 0.28, 0, 0, s * 1.86 + 0.28, 0.62, 0.55)
		k.bx("wo.#4a1613", -0.95, 1.55, 0.02, 0.95, 4.10, 0.05, 0.0)
		k.mould("fe", Cd.moved(Cd.outline("flat", 1.9, 2.55, 2), v2(0, 1.55)), Cd.prof_flat(0.0, 0.05, 0.08, 0.008), false)
		k.lathe_z("fe", Vector3(0, 2.80, 0.05), 0.10, 0.06, 24)
		for i in 3:
			k.push(Transform3D(Basis(Vector3.BACK, TAU * i / 3.0), Vector3(0, 2.80, 0.08)))
			_blade(k, 1.0)
			k.pop())
	Sets.on(z, r, 1, func(L: float) -> void:
		k.bx("fe.w", L * 0.5 - 2.9, 0.0, 0.05, L * 0.5 - 1.5, 0.78, 0.75, 0.02)      # a chest, a rail, a coat of plates on it
		k.bx("fe", L * 0.5 - 2.95, 0.78, 0.02, L * 0.5 - 1.45, 0.86, 0.80, 0.01)
		k.sol_box(L * 0.5 - 2.95, 0, 0, L * 0.5 - 1.45, 0.86, 0.8)
		k.bx("fe", -L * 0.5 + 1.2, 2.06, 0.0, -L * 0.5 + 3.3, 2.12, 0.06, 0.0)
		for i in 4:
			k.bx("fe", -L * 0.5 + 1.4 + 0.55 * i, 1.94, 0.04, -L * 0.5 + 1.44 + 0.55 * i, 2.0, 0.16, 0.0)
		k.put(Craft.robe(k, "fe.b", "fe", 1.30), Transform3D(Basis.IDENTITY, Vector3(-L * 0.5 + 2.0, 2.02, 0.16)))
		k.mould("fe", Cd.moved(Cd.outline("flat", 3.2, 2.0, 2), v2(0.2, 1.35)), Cd.prof_flat(0.0, 0.09, 0.06, 0.008), false)      # the Vale, on a sheet of steel. It is a good map
		k.bx("fe", 0.2 - 1.69, 1.26, 0.0, 0.2 + 1.69, 1.35, 0.06, 0.0)
		k.bx("fe.b", 0.2 - 1.6, 1.35, 0.0, 0.2 + 1.6, 3.35, 0.012, 0.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 90
		for j in 9:      # etched: the rivers, the passes
			var l := PackedVector3Array()
			var c := v2(0.2 - 1.45 + 0.36 * j, 3.28)
			for i in 9:
				l.append(Vector3(clampf(c.x, -1.3, 1.7), c.y, 0.0125))
				c += v2(rng.randf_range(-0.14, 0.17), -0.235)
			k.tube("fe", l, 0.0045, 4)
		for q: Array in [[-0.62, 2.72], [0.10, 2.35], [0.92, 2.90], [1.22, 1.92], [-0.98, 1.80]]:
			k.lathe_z("cu.#8e2a1e", Vector3(q[0], q[1], 0.012), 0.022, 0.02, 10))
	# the middle: a table for maps, four seats at right angles
	k.push(Transform3D(Basis.IDENTITY, Vector3(-13.2, 0, -14.4)))
	k.bx("fe", -1.30, 0.72, -0.75, 1.30, 0.78, 0.75, 0.01)
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		k.bx("fe", q[0] * 1.2 - 0.04, 0.0, q[1] * 0.66 - 0.04, q[0] * 1.2 + 0.04, 0.72, q[1] * 0.66 + 0.04, 0.0)
	k.sol_box(-1.3, 0, -0.75, 1.3, 0.78, 0.75)
	k.push(Transform3D(Basis(Vector3.UP, 0.04), Vector3(0.05, 0.7815, 0.0)))
	k.flat("pp.wh", Cd.rect2(-0.95, -0.55, 0.95, 0.55), 0.0, true)
	k.pop()
	for q: Array in [[-0.88, -0.48], [0.92, -0.44], [0.90, 0.52], [-0.84, 0.50]]:
		k.bx("fe.b", q[0] - 0.045, 0.783, float(q[1]) - 0.045, q[0] + 0.045, 0.86, float(q[1]) + 0.045, 0.006)
	k.tube("fe.b", PackedVector3Array([Vector3(-0.2, 0.788, 0.1), Vector3(0.12, 0.90, -0.02), Vector3(0.36, 0.788, 0.16)]), 0.007, 6, true)
	for i in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
		var d := 1.02 if i % 2 == 0 else 1.55
		k.bx("fe", -0.24, 0.42, d, 0.24, 0.47, d + 0.48, 0.006)
		for q: Array in [[-0.21, 0.03], [0.21, 0.03], [-0.21, 0.45], [0.21, 0.45]]:
			k.bx("fe", q[0] - 0.02, 0.0, d + float(q[1]) - 0.02, q[0] + 0.02, 0.42, d + float(q[1]) + 0.02, 0.0)
		k.bx("fe", -0.24, 0.47, d + 0.44, 0.24, 1.22, d + 0.48, 0.004)
		k.sol_box(-0.24, 0, d, 0.24, 1.2, d + 0.48)
		k.pop()
	k.pop()
	k.put(_square_lantern(k), Transform3D(Basis.IDENTITY, Vector3(-13.0, 4.52, -14.4)))
	z.omni(Vector3(-13.0, 2.55, -14.4), WARM, 3.0, 13.0, {"role": "eve", "by": 0.45, "gi": 1.6, "fog": 0.4})
	z.area(Vector3(-13.0, 4.45, -14.7), Vector3.DOWN, 9.0, 8.0, COOL, 0.20, 9.0, {"role": "day", "gi": 1.4, "fog": 0.0})
	z.probe(Vector3(-13.0, 2.4, -14.7), Vector3(16.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.iron.bed", "p": Vector3(-19.6, 0.9, -17.8), "kind": "sit", "reach": 2.6})
	z.thing({"id": "envoys.iron.map", "p": Vector3(-5.2, 2.3, -14.7), "kind": "read", "reach": 3.4})
	z.thing({"id": "envoys.iron.table", "p": Vector3(-13.2, 0.9, -14.4), "kind": "read", "reach": 2.6})
	z.thing({"id": "envoys.iron.sign", "p": Vector3(-20.8, 2.8, -14.7), "kind": "look", "reach": 4.0})


static func _iron_bed(k: Cd) -> String:      # its head at z 0, its foot at 2.2
	if k.has_part("iron_bed"):
		return "iron_bed"
	var p := k.piece("iron_bed")
	for q: Array in [[-0.62, 0.04, 1.45], [0.62, 0.04, 1.45], [-0.62, 2.16, 0.95], [0.62, 2.16, 0.95]]:
		p.bx("fe", q[0] - 0.045, 0.0, float(q[1]) - 0.045, q[0] + 0.045, q[2], float(q[1]) + 0.045, 0.004)
		p.bx("fe.b", q[0] - 0.06, q[2], float(q[1]) - 0.06, q[0] + 0.06, float(q[2]) + 0.12, float(q[1]) + 0.06, 0.004)
	p.bx("fe.w", -0.60, 0.55, 0.02, 0.60, 1.38, 0.06, 0.0)
	p.bx("fe.w", -0.60, 0.30, 2.14, 0.60, 0.86, 2.18, 0.0)
	p.bx("fe", -0.60, 0.28, 0.06, 0.60, 0.42, 2.14, 0.0)
	# a quilt, sixty squares of sheet iron, each beaten up from behind and riveted at its corners
	var g := 0.20
	var at := func(s: float, t: float) -> Vector3:
		var puff := 0.042 * pow(absf(sin(PI * s / g) * sin(PI * t / g)), 0.55)
		var a := absf(s)
		if a < 0.54:
			return Vector3(s, 0.60 + puff + 0.05 * (1.0 - pow(a / 0.54, 4.0)), 0.55 + t)
		return Vector3(signf(s) * (0.555 + puff + 0.02 * (a - 0.54)), 0.60 - (a - 0.54), 0.55 + t)
	var rows: Array = []
	for j in 49:
		var row := PackedVector3Array()
		for i in 53:
			row.append(at.call(lerpf(-0.80, 0.80, i / 52.0), 1.56 * j / 48.0))
		rows.append(row)
	p.sheet("fe.b", rows, false, -1.0)
	for i in range(-3, 4):
		for j in range(0, 8):
			var c: Vector3 = at.call(g * i, g * j + 0.001)
			p.ball("fe", c + Vector3(0, 0.004, 0) if absi(i) < 3 else c + Vector3(signf(i) * 0.004, 0, 0), 0.012, 7)
	p.bx("fe", -0.55, 0.42, 0.08, 0.55, 0.60, 2.12, 0.02)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.18), Vector3(0, 0.64, 0.30)))
	p.put_flat(Parts.cushion(k, "fe.b", 0.80, 0.46, 0.17, "fe"), Transform3D.IDENTITY, k)
	p.pop()
	return "iron_bed"


## a straight sword standing on its pommel, h high
static func _blade(p: Cd, h: float) -> void:
	p.bx("fe", -0.022, 0.08, -0.022, 0.022, 0.30, 0.022, 0.003)
	p.bx("fe", -0.17, 0.30, -0.026, 0.17, 0.35, 0.026, 0.004)
	p.taper("fe.b", Cd.rect2(-0.040, -0.011, 0.040, 0.011), 0.35, Cd.rect2(-0.032, -0.008, 0.032, 0.008), h - 0.10, {"top": false, "bot": false})
	p.taper("fe.b", Cd.rect2(-0.032, -0.008, 0.032, 0.008), h - 0.10, Cd.rect2(-0.002, -0.002, 0.002, 0.002), h, {"bot": false})


static func _square_lantern(k: Cd) -> String:      # (hangs from its origin)
	if k.has_part("square_lantern"):
		return "square_lantern"
	var p := k.piece("square_lantern")
	p.bx("fe", -0.02, -1.35, -0.02, 0.02, 0.0, 0.02, 0.0)
	p.bx("fe", -0.36, -1.45, -0.36, 0.36, -1.35, 0.36, 0.01)
	p.bx("fe", -0.36, -2.10, -0.36, 0.36, -2.02, 0.36, 0.01)
	p.bx("g.oil", -0.27, -2.02, -0.27, 0.27, -1.45, 0.27, 0.0, "tb")
	for i in 4:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
		p.bx("fe", 0.27, -2.02, 0.27, 0.36, -1.45, 0.36, 0.0)
		for j in 2:
			p.bx("fe", -0.12 + 0.20 * j, -2.02, 0.29, -0.08 + 0.20 * j, -1.45, 0.33, 0.0)
		p.bx("fe", -0.27, -1.76, 0.285, 0.27, -1.71, 0.325, 0.0)
		p.pop()
	return "square_lantern"


# ------------------------------------------------------------------ the History Monks: a white room, a window, a cloth
static func monk(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.monk", {"floor": {"key": "blkw"}, "bands": [[0.0, 0.10, "blkw", 0.012], [0.10, 99.0, "lime"]],
		"door": {"g": {"head": "flat", "orders": [], "rev": "lime", "sill": "blkw"}}, "ceil": {"k": "flat", "key": "lime"}},
		{"win": {1: [{"x": -0.3, "y": 0.62, "w": 1.15, "h": 3.0, "head": "flat", "orders": [], "rev": "lime", "deep": 0.70, "open": true, "sill": "blkw", "lamp": [DAY, 2.6, 15.0, 1.4]}]}})
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.bx("blkw", -0.3 - 0.013, 0.62, -0.72, -0.3 + 0.013, 3.62, -0.68, 0.0))
	# five metres of thin silk, saffron, over a black pole; the air that comes in at the window is enough for it
	var c := Vector3(14.9, 0.0, -15.6)
	k.tube("blkw", PackedVector3Array([Vector3(c.x - 1.05, 4.62, c.z), Vector3(c.x + 1.05, 4.62, c.z)]), 0.022, 10, true)
	for s: float in [-0.9, 0.9]:
		k.tube("iron", PackedVector3Array([Vector3(c.x + s, 5.0, c.z), Vector3(c.x + s, 4.62, c.z)]), 0.005, 5)
	k.push(Transform3D(Basis(Vector3.UP, 0.10), c))
	Parts.cloth(k, "dr.#c9780c", 1.62, 3.55, 26, 40, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * (1.62 - 0.10 * sin(v * PI)), 4.64 - 3.52 * v, 0.030 + (0.035 + 0.05 * v) * sin(u * 11.0 + 1.6 * v) + 0.10 * v * v * sin(v * 5.0)), true, false)
	Parts.cloth(k, "dr.#c9780c", 1.62, 1.45, 26, 16, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 1.62, 4.64 - 1.43 * v, -0.030 - 0.03 * sin(u * 9.0) * v), true, false)
	k.pop()
	# a board to write on, low; the book that is open has nothing in it
	k.push(Transform3D(Basis(Vector3.UP, -0.0), Vector3(12.0, 0.0, -18.6)))
	k.bx("blkw", -0.95, 0.30, -0.32, 0.95, 0.355, 0.32, 0.006)
	for s: float in [-0.78, 0.78]:
		k.bx("blkw", s - 0.03, 0.0, -0.28, s + 0.03, 0.30, 0.28, 0.004, "t")
	k.sol_box(-0.95, 0, -0.32, 0.95, 0.36, 0.32)
	k.put(_blank_book(k), Transform3D(Basis(Vector3.UP, PI + 0.05), Vector3(0.05, 0.356, 0.02)))
	k.put(_tied_book(k), Transform3D(Basis(Vector3.UP, 0.16), Vector3(-0.66, 0.356, 0.0)))
	k.put(_hourglass(k), Transform3D(Basis.IDENTITY, Vector3(0.70, 0.356, -0.05)))
	k.pop()
	k.bx("wo.#cfc6b4", 11.55, 0.0, -20.35, 12.45, 0.055, -19.45, 0.02, "b")
	# where he sleeps, he says
	k.bx("mu.cm", 10.35, 0.0, -13.9, 11.35, 0.045, -11.4, 0.016, "b")
	k.bx("wo.#cfc6b4", 10.45, 0.035, -12.05, 11.25, 0.115, -11.50, 0.025, "b")
	k.put(Parts.pillow(k, "wo.#4a3018", 0.40, 0.26, 0.08), Transform3D(Basis.IDENTITY, Vector3(10.85, 0.045, -13.72)))
	z.bed(Vector3(10.85, 0.05, -12.95), Vector3.BACK)
	for q in 7:      # and the rest of his books, along the wall, their backs to it
		k.bx(["pp.wh", "mu.cm", "pp.wh"][q % 3], 10.0 + 0.0, 0.10 * q + 0.002, -16.95 + 0.01 * sin(q * 3.0), 10.34, 0.10 * q + 0.092, -16.45 + 0.012 * sin(q * 2.0), 0.004)
	k.put(Parts.stand_lamp(k, 1.15, "ln.wh", "blk"), Transform3D(Basis.IDENTITY, Vector3(13.6, 0, -19.3)))
	z.omni(Vector3(13.55, 1.45, -19.2), WARM, 1.2, 8.5, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.3, "shadow": true})
	z.area(Vector3(17.6, 2.2, -15.0), Vector3(-1, -0.22, 0), 1.0, 2.8, COOL, 1.2, 9.0, {"role": "day", "gi": 0.0, "nogi": true, "fog": 1.0})
	z.probe(Vector3(13.9, 2.4, -14.7), Vector3(8.4, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.monk.cloth", "p": Vector3(14.9, 2.0, -15.6), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.monk.blank", "p": Vector3(12.05, 0.5, -18.6), "kind": "read", "reach": 2.2})
	z.thing({"id": "envoys.monk.tied", "p": Vector3(11.34, 0.5, -18.6), "kind": "look", "reach": 2.0})
	z.thing({"id": "envoys.monk.glass", "p": Vector3(12.7, 0.6, -18.65), "kind": "look", "reach": 2.0})


static func _blank_book(k: Cd) -> String:
	if k.has_part("env_blank"):
		return "env_blank"
	var p := k.piece("env_blank", 40.0)
	p.bx("le.bk", -0.27, 0.0, -0.18, 0.27, 0.008, 0.18, 0.002)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for j in 2:
			var row := PackedVector3Array()
			for i in 11:
				var t := i / 10.0
				row.append(Vector3(s * 0.255 * t, 0.012 + 0.030 * sin(PI * pow(t, 0.55)) * (1.0 - 0.45 * t), -0.17 + 0.34 * j))
			rows.append(row)
		p.sheet("pp.wh", rows, false, -s)
	return "env_blank"


static func _tied_book(k: Cd) -> String:      # shut, a cord round it both ways, and eight seals on the cord
	if k.has_part("env_tied"):
		return "env_tied"
	var p := k.piece("env_tied", 40.0)
	p.bx("le.#5a2f1e", -0.15, 0.0, -0.21, 0.15, 0.014, 0.21, 0.004)
	p.bx("pp.wh", -0.140, 0.014, -0.200, 0.143, 0.082, 0.200, 0.0, "tb")
	p.bx("le.#5a2f1e", -0.15, 0.082, -0.21, 0.15, 0.096, 0.21, 0.004)
	p.bx("le.#5a2f1e", -0.156, 0.004, -0.205, -0.142, 0.092, 0.205, 0.004)
	for x: float in [-0.05, 0.05]:
		p.bx("rope", x - 0.004, -0.0, -0.214, x + 0.004, 0.101, 0.214, 0.0)
	for q: float in [-0.10, 0.10]:
		p.bx("rope", -0.160, 0.0, q - 0.004, 0.154, 0.1012, q + 0.004, 0.0)
	for i in 8:
		p.lathe_at("cu.#7a1c16", v2([-0.05, 0.05][i % 2] + (0.0 if i < 4 else [-0.055, 0.055][i % 2]), [-0.10, -0.10, 0.10, 0.10, -0.03, -0.03, 0.03, 0.03][i]), PackedVector2Array([v2(0.0, 0.110), v2(0.012, 0.109), v2(0.019, 0.106), v2(0.021, 0.1005)].duplicate()), 12)
	return "env_tied"


static func _hourglass(k: Cd) -> String:      # the thread of sand in it stands still
	if k.has_part("env_hourglass"):
		return "env_hourglass"
	var p := k.piece("env_hourglass", 40.0)
	for y: float in [0.0, 0.245]:
		p.lathe("blkw", PackedVector2Array([v2(0.078, y), v2(0.078, y + 0.014), v2(0.0, y + 0.014)]), 20)
	p.lathe("blkw", PackedVector2Array([v2(0.0, 0.245), v2(0.078, 0.245)]), 20)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		p.tube("blkw", PackedVector3Array([Vector3(cos(a) * 0.068, 0.01, sin(a) * 0.068), Vector3(cos(a) * 0.068, 0.25, sin(a) * 0.068)]), 0.005, 6)
	p.lathe("glass", PackedVector2Array([v2(0.052, 0.016), v2(0.056, 0.05), v2(0.044, 0.095), v2(0.006, 0.128), v2(0.006, 0.132), v2(0.044, 0.165), v2(0.056, 0.21), v2(0.052, 0.244)]), 20)
	p.lathe("sd.cm", PackedVector2Array([v2(0.050, 0.016), v2(0.053, 0.040), v2(0.030, 0.056), v2(0.0, 0.076)]), 18)
	p.lathe("sd.cm", PackedVector2Array([v2(0.004, 0.131), v2(0.040, 0.166), v2(0.049, 0.185), v2(0.030, 0.178), v2(0.0, 0.172)]), 18)
	p.tube("sd.cm", PackedVector3Array([Vector3(0, 0.075, 0), Vector3(0, 0.131, 0)]), 0.0011, 5)
	return "env_hourglass"


# ------------------------------------------------------------------ the Lizardmen: they have never come; it is made up for them every evening
const POOL := [-17.6, 12.7, -10.2, 18.5]            # (x0, z0, x1, z1)


static func wet(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.wet", {"bands": [[0.0, 0.34, "serp", 0.03], [0.34, 3.20, "rf.cel"], [3.20, 3.30, "serp", 0.03], [3.30, 99.0, "ta.#1b3a30"]], "door": {"g": {"head": "flat", "orders": [[0.16, -0.05, "serp"]], "rev": "serp"}},
		"ceil": {"k": "beams", "beam": "bamb", "bracket": "bamb", "gold": "rope", "gap": 0.9, "board": "reedm", "h": 0.16, "w": 0.16}},
		{"win": {2: [{"x": 0.0, "y": 3.60, "w": 5.4, "h": 0.55, "head": "flat", "orders": [[0.08, -0.03, "serp"]], "rev": "serp", "deep": 0.6, "fill": "gl.frost", "fill_d": 0.3, "sill": "", "lamp": [Color(0.86, 1.0, 0.92), 2.8, 14.0, 0.5]}]}})
	var b := Cd.rect2(POOL[0], POOL[1], POOL[2], POOL[3])
	for q: PackedVector2Array in Rooms.cut(r["poly"], [Cd.inset(b, -0.34)]):
		k.flat("serp", q, 0.0, true)
		k.sol_floor(q, 0.0)
	# the pool: a hand and a half of kerb, two steps in, warm as blood (theirs)
	k.band("serp", Cd.inset(b, -0.34), b, 0.20, true)
	for q: Array in [[Cd.inset(b, -0.34), true, 0.0], [b, false, -0.75]]:
		var l: PackedVector2Array = q[0]
		for i in 4:
			var a := l[i]
			var c := l[(i + 1) % 4]
			var m := (a + c) * 0.5 - v2((float(POOL[0]) + float(POOL[2])) * 0.5, (float(POOL[1]) + float(POOL[3])) * 0.5)
			var n := Vector3(signf(m.x) if absf(m.x) > 3.0 and absf(a.x - c.x) < 0.01 else 0.0, 0, signf(m.y) if absf(a.y - c.y) < 0.01 else 0.0) * (1.0 if q[1] else -1.0)
			k.quad("rf.cel" if not q[1] else "serp", Vector3(a.x, q[2], a.y), Vector3(c.x, q[2], c.y), Vector3(c.x, 0.20, c.y), Vector3(a.x, 0.20, a.y), n)
	var o := Cd.inset(b, -0.34)
	k.sol_box(o[0].x, 0, o[0].y, o[1].x, 0.20, b[0].y)
	k.sol_box(o[0].x, 0, b[2].y, o[1].x, 0.20, o[2].y)
	k.sol_box(o[0].x, 0, b[0].y, b[0].x, 0.20, b[2].y)
	k.sol_box(b[1].x, 0, b[0].y, o[1].x, 0.20, b[2].y)
	k.sol_box(o[0].x, 0.2, o[0].y, o[1].x, 1.0, o[2].y)      # (nobody is to go in: it is reserved)
	k.flat("wa.foe", b, 0.09, true)
	for q: Vector2 in [v2(-15.6, 14.4), v2(-12.4, 16.6)]:
		Garden.steam(z, Vector3(q.x, 0.3, q.y), 4.0, {"n": 16, "size": 2.4, "up": 0.28, "a": 0.10, "life": 7.0, "col": Color(0.86, 1.0, 0.92), "far": 30.0, "level": 0.09})
	for q: Array in [[-8.6, 9.0, 1.0], [-17.4, 9.0, 1.0]]:
		k.put(Parts.glass_lamp(k, 2.6, 0.9, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.85, float(q[1]) + 0.9)))
		z.omni(Vector3(q[0], 2.1, float(q[1]) + 0.9), WARM, 1.5, 8.5, {"gi": 1.4, "fog": 0.2, "role": "eve", "by": 0.7})
	# a bowl of beaten copper with a fire in it, over a warmed stone
	var S := v2(-19.35, 15.6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(S.x, 0, S.y)))
	var rows: Array = []
	for i in 7:
		var t := i / 6.0
		var l := PackedVector2Array()
		for j in 28:
			var a := TAU * j / 28.0
			l.append(v2(cos(a) * lerpf(1.02, 0.86, t * t), sin(a) * lerpf(1.62, 1.40, t * t)) * (1.0 + 0.035 * sin(a * 3.0 + 1.0) + 0.02 * sin(a * 7.0)))
		rows.append([l, 0.44 * sin(t * PI * 0.5)])
	k.loft("boul", rows, true, {"top": true})
	k.sol_box(-0.95, 0, -1.5, 0.95, 0.44, 1.5)
	k.pop()
	k.tube("iron", PackedVector3Array([Vector3(S.x, 4.9, S.y), Vector3(S.x, 3.72, S.y)]), 0.02, 7)
	k.push(Transform3D(Basis.IDENTITY, Vector3(S.x, 2.72, S.y)))
	k.lathe("copr", PackedVector2Array([v2(0.98, 0.0), v2(0.92, 0.32), v2(0.70, 0.66), v2(0.36, 0.90), v2(0.0, 1.0)]), 40)
	k.lathe("copr", PackedVector2Array([v2(0.96, 0.0), v2(0.90, 0.31), v2(0.68, 0.64), v2(0.35, 0.87), v2(0.0, 0.965)]), 40, 0.0, TAU, true)
	k.lathe("copr", PackedVector2Array([v2(0.95, -0.02), v2(1.01, -0.015), v2(1.02, 0.02), v2(0.97, 0.03)]), 40)
	k.flat("g.ember", Cd.ring(28, 0.52), 0.42, false)
	k.pop()
	z.spot(Vector3(S.x, 3.35, S.y), Vector3(S.x + 0.05, 0.0, S.y), Color(1.0, 0.50, 0.17), 16.0, 6.5, 47.0, {"gi": 1.5, "fog": 1.5, "edge": 0.8, "spec": 0.6})
	z.omni(Vector3(S.x + 0.2, 1.9, S.y), Color(1.0, 0.46, 0.15), 0.8, 7.0, {"gi": 0.8, "fog": 0.3})
	_sand_bed(z, k)
	# a chair for somebody with a tail; the book he is asked to sign
	k.put(_tail_chair(k), Transform3D(Basis(Vector3.UP, -0.5), Vector3(-8.0, 0.0, 10.6)))
	k.sol_box(-8.5, 0, 10.1, -7.5, 1.3, 11.1)
	k.put(_lectern(k), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2), Vector3(-10.9, 0.0, 10.3)))
	k.sol_box(-11.2, 0, 10.0, -10.6, 1.1, 10.6)
	Sets.on(z, r, 0, func(L: float) -> void:      # linen, warmed
		k.tube("brass", PackedVector3Array([Vector3(-L * 0.5 + 1.0, 1.7, 0.16), Vector3(-L * 0.5 + 3.6, 1.7, 0.16)]), 0.020, 8, true)
		for s: float in [0.0, 1.0]:
			k.tube("brass", PackedVector3Array([Vector3(-L * 0.5 + 1.1 + 2.4 * s, 1.7, 0.0), Vector3(-L * 0.5 + 1.1 + 2.4 * s, 1.7, 0.16)]), 0.014, 6)
			Parts.cloth(k, "mu.cm", 0.95, 1.35, 12, 14, func(u: float, v: float) -> Vector3:
				return Vector3(-L * 0.5 + 1.2 + s * 1.12 + u * 0.95, 1.72 - v * 1.05, 0.175 + 0.02 * sin(u * 9.0 + s) + 0.02 * v), true, true))
	var g: Object = z.grow()      # reeds
	for q: Array in [[-20.4, 20.35, -5.8, 20.35], [-20.35, 18.2, -20.35, 20.0]]:
		var a := v2(q[0], q[1])
		var c := v2(q[2], q[3])
		var n := ceili(a.distance_to(c) / 0.36)
		for i in n + 1:
			var p := a.lerp(c, float(i) / n)
			g.call("put", ["cane", "thule.go", "cane", "cane", "paddle"][i % 5], Vector3(p.x, 0.40, p.y), INF, (1.25 if i % 5 < 4 else 0.8) + 0.25 * sin(i * 2.7))
	for q: Array in [[-20.9, 19.95, -5.1, 20.9], [-20.9, 17.9, -19.95, 19.95]]:
		k.bx("serp", q[0], 0.0, q[1], q[2], 0.46, q[3], 0.02, "t")
		k.flat("soil", Cd.rect2(float(q[0]) + 0.02, float(q[1]) + 0.02, float(q[2]) - 0.02, float(q[3]) - 0.02), 0.40, true)
		k.sol_box(q[0], 0, q[1], q[2], 0.46, q[3])
	z.probe(Vector3(-13.0, 2.4, 14.7), Vector3(16.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.wet.pool", "p": Vector3(-13.9, 0.3, 12.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.wet.book", "p": Vector3(-10.9, 1.1, 10.3), "kind": "read", "reach": 2.2})
	z.thing({"id": "envoys.wet.chair", "p": Vector3(-8.0, 0.6, 10.6), "kind": "sit", "reach": 2.2})
	z.thing({"id": "envoys.wet.bed", "p": Vector3(-7.2, 0.4, 15.6), "kind": "look", "reach": 3.2})


## a bed of warm sand, raked, and in the middle the hollow of whoever is going to lie there: body, arms, the whole tail
static func _sand_bed(z: Node3D, k: Cd) -> void:
	var c := v2(-7.05, 15.5)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	var w := 1.65
	var d := 3.1
	for q: Array in [[-w - 0.22, -d - 0.22, w + 0.22, -d], [-w - 0.22, d, w + 0.22, d + 0.22], [-w - 0.22, -d, -w, d], [w, -d, w + 0.22, d]]:
		k.bx("bamb", q[0], 0.0, q[1], q[2], 0.42, q[3], 0.03)
	var limb := func(p: Vector2, a: Vector2, b: Vector2, r0: float, r1: float) -> float:
		var e := b - a
		var t := clampf((p - a).dot(e) / e.length_squared(), 0.0, 1.0)
		return 1.0 - clampf((p - a - e * t).length() / lerpf(r0, r1, t), 0.0, 1.0)
	var tail := PackedVector2Array([v2(0.0, 0.55), v2(0.10, 1.10), v2(0.45, 1.60), v2(0.55, 2.10), v2(0.20, 2.55), v2(-0.35, 2.68)])
	var H := func(x: float, y: float) -> float:
		var p := v2(x, y)
		var h: float = 0.34 + 0.012 * sin(y * 42.0 + 1.6 * sin(x * 2.4))      # the rake's lines go round him
		var deep: float = limb.call(p, v2(0.0, -1.15), v2(0.0, 0.45), 0.42, 0.44)
		deep = maxf(deep, limb.call(p, v2(0.0, -1.75), v2(0.0, -1.95), 0.26, 0.20))
		for s: float in [-1.0, 1.0]:
			deep = maxf(deep, 0.8 * float(limb.call(p, v2(s * 0.32, -1.05), v2(s * 0.95, -0.55), 0.17, 0.14)))
			deep = maxf(deep, 0.8 * float(limb.call(p, v2(s * 0.28, 0.45), v2(s * 0.92, 1.05), 0.20, 0.15)))
			for i in 3:
				deep = maxf(deep, 0.55 * float(limb.call(p, v2(s * 0.95, -0.55), v2(s * (1.10 + 0.10 * i), -0.42 + 0.16 * (i - 1)), 0.075, 0.04)))
				deep = maxf(deep, 0.55 * float(limb.call(p, v2(s * 0.92, 1.05), v2(s * (1.02 + 0.10 * i), 1.24 - 0.10 * (i - 1)), 0.075, 0.04)))
		for i in tail.size() - 1:
			deep = maxf(deep, 0.85 * float(limb.call(p, tail[i], tail[i + 1], 0.24 - 0.036 * i, 0.24 - 0.036 * (i + 1))))
		return h - 0.27 * smoothstep(0.0, 0.8, deep) + 0.055 * smoothstep(0.0, 0.12, deep) * (1.0 - smoothstep(0.12, 0.30, deep))
	var rows: Array = []
	for j in 125:
		var row := PackedVector3Array()
		var y := lerpf(-d, d, j / 124.0)
		for i in 67:
			var x := lerpf(-w, w, i / 66.0)
			row.append(Vector3(x, H.call(x, y), y))
		rows.append(row)
	k.sheet("dune", rows, false, -1.0)
	k.sol_box(-w - 0.22, 0, -d - 0.22, w + 0.22, 0.42, d + 0.22)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, 0.30, -2.52)))
	k.put(Parts.cushion(k, "vt.gr", 0.80, 0.50, 0.17, "gilt"), Transform3D.IDENTITY)
	k.pop()
	k.tube("bamb", PackedVector3Array([Vector3(w + 0.10, 0.44, 2.9), Vector3(w + 0.20, 1.75, 2.2)]), 0.018, 7, true)      # the rake
	k.bx("bamb", w + 0.02, 0.42, 2.62, w + 0.10, 0.48, 3.12, 0.004)
	k.pop()
	z.omni(Vector3(c.x + 1.2, 1.25, c.y + 2.2), WARM, 1.1, 6.0, {"gi": 1.0, "fog": 0.3, "shadow": true})      # (low: so that one sees who is expected)
	k.put(Parts.glass_lamp(k, 3.5, 1.0, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(c.x + 1.2, 4.85, c.y + 2.2)))


static func _tail_chair(k: Cd) -> String:
	if k.has_part("tail_chair"):
		return "tail_chair"
	var p := k.piece("tail_chair")
	for s: float in [-1.0, 1.0]:
		p.bx(WOOD, s * 0.42 - 0.05, 0.0, 0.30, s * 0.42 + 0.05, 0.86, 0.40, 0.01)
		p.bx(WOOD, s * 0.42 - 0.05, 0.0, -0.44, s * 0.42 + 0.05, 1.62, -0.34, 0.01)
		p.bx(WOOD, s * 0.42 - 0.06, 0.80, -0.36, s * 0.42 + 0.06, 0.88, 0.46, 0.012)
		p.ball("brass", Vector3(s * 0.42, 1.68, -0.39), 0.06, 12)
		p.ball("brass", Vector3(s * 0.42, 0.84, 0.47), 0.05, 12)
	p.bx(WOOD, -0.42, 0.44, -0.36, 0.42, 0.52, 0.40, 0.008)
	p.bx("le.#3f3a2c", -0.38, 0.52, -0.30, 0.38, 0.60, 0.38, 0.03)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.56, -0.38)))
	var hole := Cd.moved(Cd.ring(24, 0.19), v2(0, 0.26))
	p.skin(WOOD, -0.38, 0.38, 0.0, 1.0, [hole], 0.0)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.03)))
	p.skin(WOOD, -0.38, 0.38, 0.0, 1.0, [hole], 0.0)
	p.pop()
	p.mould("brass", hole, Cd.prof_flat(0.0, 0.05, 0.03, 0.008), true)
	p.pop()
	p.bx(WOOD, -0.42, 1.52, -0.44, 0.42, 1.66, -0.34, 0.01)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.95)))      # and a stool behind it, for the tail
	for q: Array in [[-0.16, -0.16], [0.16, -0.16], [-0.16, 0.16], [0.16, 0.16]]:
		p.bx(WOOD, q[0] - 0.025, 0.0, float(q[1]) - 0.025, q[0] + 0.025, 0.50, float(q[1]) + 0.025, 0.0)
	p.bx(WOOD, -0.20, 0.50, -0.20, 0.20, 0.55, 0.20, 0.006)
	p.put_flat(Parts.cushion(k, "le.#3f3a2c", 0.40, 0.40, 0.13, "brass"), Transform3D(Basis.IDENTITY, Vector3(0, 0.55, 0)), k)
	p.pop()
	return "tail_chair"


static func _lectern(k: Cd) -> String:      # with the guests' book on it: four hundred years, and not a name
	if k.has_part("guest_book"):
		return "guest_book"
	var p := k.piece("guest_book")
	p.lathe(WOOD, PackedVector2Array([v2(0.0, 0.0), v2(0.24, 0.0), v2(0.24, 0.04), v2(0.06, 0.10), v2(0.045, 0.5), v2(0.07, 0.90), v2(0.0, 0.92)]), 18)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, 0.98, 0)))
	p.bx(WOOD, -0.32, -0.03, -0.22, 0.32, 0.0, 0.22, 0.006)
	p.bx("le.#3f3a2c", -0.29, 0.0, -0.20, 0.29, 0.012, 0.20, 0.003)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for j in 2:
			var row := PackedVector3Array()
			for i in 9:
				var t := i / 8.0
				row.append(Vector3(s * 0.27 * t, 0.030 + 0.022 * sin(PI * pow(t, 0.6)) * (1.0 - 0.5 * t), -0.18 + 0.36 * j))
			rows.append(row)
		p.sheet("pp.wh", rows, false, -s)
	p.tube("brass", PackedVector3Array([Vector3(0.16, 0.062, 0.10), Vector3(0.24, 0.058, -0.06)]), 0.005, 6, true)
	p.pop()
	return "guest_book"


# ------------------------------------------------------------------ the Dalab: moss, and a pane of green glass
const PANE := [1.6, 14.4, 1.55]            # its middle, and how wide it is


static func god(z: Node3D) -> void:
	var k: Cd = z.k
	var P := v2(PANE[0], PANE[1])
	var r := Rooms.dress(z, "envoys.god", {"floor": {"key": "moss.d"}, "bands": [[0.0, 99.0, "ghat.d"]], "door": {"g": {"head": "flat", "orders": [], "rev": "ghat.d", "sill": "ghat.d"}}, "ceil": {"k": "none"}})
	# a roof of old beams; two of them and two short ones between carry the curb the pane lies on
	var hole := Cd.ring(48, PANE[2], P)
	for q: PackedVector2Array in Rooms.cut(r["poly"], [hole]):
		k.flat("oak.d", q, 4.98, false)
	for zc: float in [8.55, 10.75, P.y - 1.74, P.y + 1.74, 18.25, 20.35]:
		k.bx("beam.k", -3.98, 4.62, zc - 0.13, 6.98, 4.99, zc + 0.13, 0.018, "t")
	for s: float in [-1.0, 1.0]:
		k.bx("beam.k", P.x + s * 1.72 - 0.12, 4.68, P.y - 1.62, P.x + s * 1.72 + 0.12, 4.99, P.y + 1.62, 0.016, "tns")
	k.push(Transform3D(Basis.IDENTITY, Vector3(P.x, 0, P.y)))
	k.lathe("ghat.d", PackedVector2Array([v2(PANE[2], 4.97), v2(PANE[2], 5.60)]), 48, 0.0, TAU, true)
	k.lathe("iron", PackedVector2Array([v2(float(PANE[2]) - 0.045, 5.30), v2(float(PANE[2]) - 0.045, 5.25), v2(PANE[2], 5.25)]), 48)
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(P.x, 5.30, P.y)))
	k.plate("gl.moss", Cd.ring(48, float(PANE[2]) + 0.01), 0.0, {"pic": true})
	k.pop()
	Rooms.shade_top(z, r["poly"], 5.45)
	z.glass_sun("Crown", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(P.x, 5.32, P.y)), 3.1, 3.1, "gl_moss", 74.0, Vector3(-3.8, 0, 8.4), Vector3(7.0, 5.0, 21.0), {"round": true, "k": 0.004, "mean": Color(0.82, 1.0, 0.70), "back": 0.35, "back_r": 9.0})
	z.area(Vector3(P.x, 5.0, P.y), Vector3.DOWN, 2.6, 2.6, Color(0.86, 1.0, 0.76), 1.25, 11.0, {"role": "day", "gi": 1.1, "fog": 0.7, "name": "Pane", "spec": 0.10})
	z.spot(Vector3(P.x, 5.15, P.y), Vector3(P.x, 0.0, P.y), Color(0.90, 1.0, 0.78), 5.0, 8.5, 34.0, {"role": "day", "shadow": true, "size": 0.7, "edge": 0.7, "att": 0.6, "gi": 1.0, "fog": 0.3, "spec": 0.12})
	# two stones under it, as the river left them but for the top; linen on them. They sleep by day, in the light, and it is all they take before noon
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, s * 0.06), Vector3(P.x + s * 0.95, 0, P.y)))
		var ring := func(y: float, wide: float) -> PackedVector3Array:
			var l := PackedVector3Array()
			for i in 37:
				var a := TAU * (i % 36) / 36.0
				var w := (1.0 + 0.030 * sin(a * 2.0 + s * 2.1) + 0.022 * sin(a * 3.0 + 1.0 + s) + 0.012 * sin(a * 7.0 + s * 4.0)) * wide
				l.append(Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.42) * 0.66 * w, y + (0.012 * sin(a * 3.0 + s) if wide > 0.98 else 0.0), signf(sin(a)) * pow(absf(sin(a)), 0.36) * 1.20 * w))
			return l
		var side: int = k.buf("river.d").v.size()
		k.sheet("river.d", [ring.call(-0.05, 1.00), ring.call(0.10, 1.045), ring.call(0.26, 1.04), ring.call(0.36, 1.0)], true, -1.0)
		k.upright("river.d", side, 37)
		var from: int = k.buf("river.d").v.size()
		k.sheet("river.d", [ring.call(0.36, 1.0), ring.call(0.405, 0.955), ring.call(0.42, 0.90), ring.call(0.42, 0.55), ring.call(0.42, 0.10)], true, -1.0)
		k.lie_flat("river.d", from)
		k.put(Parts.pillow(k, "mu.#a89f84", 1.10, 2.10, 0.075, 0.0), Transform3D(Basis.IDENTITY, Vector3(0, 0.418, 0)))
		k.put(Parts.pillow(k, "mu.#b9b093", 0.52, 0.34, 0.085), Transform3D(Basis(Vector3.UP, s * 0.07), Vector3(0.01 * s, 0.488, -0.77)))
		z.bed(Vector3(0, 0.50, 0.04), Vector3.BACK)
		k.sol_box(-0.62, 0, -1.16, 0.62, 0.48, 1.16)
		k.pop()
	const STEPS := [[2.0, 9.2, 0.46], [1.6, 10.3, 0.42], [2.1, 11.4, 0.50], [1.5, 12.5, 0.44], [-0.9, 13.4, 0.40], [-1.2, 14.7, 0.44], [-0.6, 16.0, 0.42], [0.7, 17.0, 0.46], [2.2, 17.2, 0.42], [3.6, 16.6, 0.40]]
	for q: Array in STEPS:
		var l := PackedVector2Array()      # stones to walk on, sunk in it
		for i in 17:
			var a := TAU * i / 17.0
			l.append(v2(q[0], q[1]) + v2(cos(a), sin(a) * 0.86) * float(q[2]) * (1.0 + 0.10 * sin(a * 2.0 + float(q[1])) + 0.05 * sin(a * 5.0 + float(q[0]))))
		k.prism("river.d", l, 0.0, 0.026, {"bot": false, "ch": 0.014})
	# moss as it grows where nobody stops it: cushion against cushion over the whole floor, low where one walks, knee high along the walls
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var near := func(p: Vector2) -> float:      # (how far from where one lies, washes or walks)
		var d := maxf(absf(p.x - P.x) - 1.72, absf(p.y - P.y) - 1.28)
		d = minf(d, p.distance_to(v2(4.9, 13.6)) - 0.72)
		for q: Array in STEPS:
			d = minf(d, (p.distance_to(v2(q[0], q[1])) - float(q[2]) * 0.93) * 2.3)      # (it comes up close about the stones, and over their edges)
		return d
	_moss(k, "moss.o", Rect2(-4.0, 8.0, 11.0, 13.0), near, v2(1.9, 8.0), rng)
	# tree ferns, and what else likes it wet and dark
	var g: Object = z.grow()
	for q: Array in [[-2.5, 11.2, 2.5], [-2.7, 17.9, 1.9], [5.5, 10.2, 2.2], [5.9, 16.6, 2.8], [4.6, 19.6, 1.7]]:
		_fern(k, v2(q[0], q[1]), q[2], rng)
	for i in 90:
		var p := v2(rng.randf_range(-3.6, 6.6), rng.randf_range(8.5, 20.6))
		var wall := minf(minf(p.x + 4.0, 7.0 - p.x), minf(p.y - 8.0, 21.0 - p.y))
		if near.call(p) < 0.45 or wall > 1.5 or absf(p.x - 1.9) < 1.3 and p.y < 10.0:
			continue
		g.call("put", ["ferng.d", "fern.d", "ferng.d"][i % 3], Vector3(p.x, 0.02, p.y), INF, rng.randf_range(0.45, 0.95))
	# water, for the mouth and for the feet
	k.push(Transform3D(Basis.IDENTITY, Vector3(4.9, 0, 13.6)))
	k.lathe("river", PackedVector2Array([v2(0.52, -0.02), v2(0.565, 0.12), v2(0.55, 0.30), v2(0.51, 0.45), v2(0.475, 0.495), v2(0.44, 0.505), v2(0.405, 0.49), v2(0.34, 0.38), v2(0.0, 0.34)]), 32)
	k.flat("wa.black", Cd.ring(32, 0.40), 0.455, true)
	k.sol_cyl(Vector3.ZERO, 0.54, 0.5)
	k.pop()
	z.omni(Vector3(1.9, 3.2, 10.4), Color(1.0, 0.86, 0.60), 0.55, 9.0, {"role": "eve", "by": 0.3, "gi": 1.4, "fog": 0.4})
	k.put(Parts.glass_lamp(k, 1.55, 0.8, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(1.9, 5.0, 10.4)))
	z.probe(Vector3(1.6, 2.4, 14.7), Vector3(11.0, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.god.pane", "p": Vector3(P.x, 4.4, P.y), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.god.bed", "p": Vector3(P.x + 0.95, 0.5, P.y), "kind": "sit", "reach": 2.2})
	z.thing({"id": "envoys.god.basin", "p": Vector3(4.9, 0.6, 13.6), "kind": "use", "reach": 2.0})


## a ground of moss over the floor r: cushions grown into one another, with the crease between two of them where neither will give way. near(p): how far p is from where people go;
## door: it stays low there too
static func _moss(k: Cd, key: String, r: Rect2, near: Callable, door: Vector2, rng: RandomNumberGenerator) -> void:
	const G := 0.36      # (a cushion to every square of it)
	var cx := int(ceil(r.size.x / G)) + 2
	var cz := int(ceil(r.size.y / G)) + 2
	var at := PackedVector2Array()
	var size := PackedVector2Array()
	for j in cz:
		for i in cx:
			at.append(r.position + Vector2((i - 1 + rng.randf()) * G, (j - 1 + rng.randf()) * G))
			var R := rng.randf_range(0.19, 0.44) * (1.35 if rng.randf() < 0.14 else 1.0)
			size.append(Vector2(R, R * rng.randf_range(0.34, 0.56)))
	const S := 0.082
	var nx := int(ceil(r.size.x / S))
	var nz := int(ceil(r.size.y / S))
	var rows: Array = []
	for j in nz + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			var p := r.position + Vector2(r.size.x * i / nx, r.size.y * j / nz)
			var qx := int((p.x - r.position.x) / G) + 1
			var qz := int((p.y - r.position.y) / G) + 1
			var h := 0.0
			for b in range(maxi(0, qz - 2), mini(cz, qz + 3)):
				for a in range(maxi(0, qx - 2), mini(cx, qx + 3)):
					var o := b * cx + a
					var t := 1.0 - at[o].distance_squared_to(p) / (size[o].x * size[o].x)
					if t > 0.0:
						h = maxf(h, size[o].y * pow(t, 0.62))
			var wall := minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))
			var d := minf(near.call(p), maxf(absf(p.x - door.x) - 0.7, absf(p.y - door.y) - 0.5))
			h = (h + 0.035 * (1.0 + sin(p.x * 1.7 + 2.0) * sin(p.y * 1.3))) * lerpf(1.35, 0.85, smoothstep(0.0, 1.6, wall)) * smoothstep(-0.02, 0.75, d)
			row.append(Vector3(p.x, 0.007 + h, p.y))
		rows.append(row)
	var from: int = k.buf(key).v.size()
	k.sheet(key, rows, false, -1.0)
	k.lie_flat(key, from)


## a tree fern h high: the trunk is old leaf stalks, and roots that have come down over them
static func _fern(k: Cd, p: Vector2, h: float, rng: RandomNumberGenerator) -> void:
	var l := PackedVector3Array()
	var rr := PackedFloat32Array()
	var lean := v2(rng.randf_range(-0.16, 0.16), rng.randf_range(-0.16, 0.16))
	for j in 13:
		var t := j / 12.0
		l.append(Vector3(p.x + lean.x * t * t * h, h * t - 0.03, p.y + lean.y * t * t * h))
		rr.append(lerpf(0.19, 0.092, sqrt(t)) * (1.0 + 0.07 * sin(j * 2.6)))
	k.tube("fernt", l, rr, 13, true)
	k.sol_cyl(Vector3(p.x, 0, p.y), 0.16, h)
	Winter._fronds(k, l[12], 15, 1.05 + 0.34 * h, rng, Rect2(-3.95, 8.05, 10.9, 12.9))
