extends RefCounted
## THE ENVOYS' SIX ROOMS (2026-12-24), and the pantry behind them where the envoys really live. (cd_z_envoys.gd builds the hall and calls these.)
## One thought to a room, taken as far as it goes, by people who mean it well: iron with right angles, two mud towers and no agreement which is the higher, a moment
## that has stopped, a bath for an enemy, a flower pot to sleep in, a beetle to sleep on.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const EVE := {"role": "eve", "by": 0.0}
const HUE := ["cr", "go", "sf", "gr", "vi", "tq"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func envoys() -> GDScript:      # (the hall's own file preloads this one)
	return load("res://citadel/cd_z_envoys.gd")


# ------------------------------------------------------------------ the Republic: iron, and nothing that is not square
static func iron(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for x: float in [-4.4, 4.4]:
		win.append({"x": x, "y": 1.7, "w": 1.6, "h": 1.6, "head": "flat", "orders": [[0.16, -0.06, "fe"], [0.04, 0.0, "fe.r"]], "rev": "fe", "deep": 0.8, "open": true, "sill": "fe", "lamp": [DAY, 4.2, 14.0, 0.5]})
	var r := Rooms.dress(z, "envoys.iron", {"floor": {"key": "fe.w", "border": [[0.5, "fe"]]}, "bands": [[0.0, 0.22, "fe", 0.03], [0.22, 4.60, "fe.w"], [4.60, 4.72, "fe", 0.05], [4.72, 99.0, "fe"]],
		"door": {"g": {"head": "flat", "orders": [[0.18, -0.05, "fe"]], "rev": "fe", "h": 2.4}},
		"ceil": {"k": "coffer", "cell": 1.6, "keys": ["fe", "fe", "fe.w", "fe.r"], "deep": 0.30}}, {"win": {0: win}})
	k.sol_floor(r["poly"], 0.0)
	Sets.on(z, r, 0, func(_L: float) -> void:
		for x: float in [-4.4, 4.4]:
			for i in 3:      # bars, and across them bars
				k.bx("fe", x - 0.4 + 0.4 * i - 0.025, 1.7, -0.30, x - 0.4 + 0.4 * i + 0.025, 3.3, -0.25, 0.0)
				k.bx("fe", x - 0.8, 2.1 + 0.4 * i - 0.025, -0.31, x + 0.8, 2.1 + 0.4 * i + 0.025, -0.24, 0.0)
			k.put(Parts.drapes(k, "fe.b", 2.7, 3.55, {"line": "fe.r", "rod": "fe", "tie": 1.35, "tail": ""}), Transform3D(Basis.IDENTITY, Vector3(x, 0.02, 0.17)))
			k.bx("fe", x - 1.5, 3.42, 0.0, x - 1.42, 3.62, 0.22, 0.004)
			k.bx("fe", x + 1.42, 3.42, 0.0, x + 1.5, 3.62, 0.22, 0.004)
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
		k.put(_square_cat(k), Transform3D(Basis(Vector3.UP, 0.0), Vector3(1.35, 0.0, 1.75)))
		k.bx("fe", -1.55, 0.0, 0.30, -1.0, 0.42, 0.85, 0.008, "t")      # coals, cut square
		for i in 9:
			k.bx("obs", -1.50 + 0.17 * (i % 3), 0.28, 0.36 + 0.16 * (i / 3), -1.36 + 0.17 * (i % 3), 0.42 + 0.03 * (i % 2), 0.49 + 0.16 * (i / 3), 0.01))
	z.omni(Vector3(-13.0, 0.75, -19.3), Color(1.0, 0.34, 0.10), 1.5, 6.0, {"gi": 1.0, "fog": 0.5, "flick": 0.7})
	# two beds against the west wall, and between them what hangs in every room there, one supposes
	Sets.on(z, r, 3, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			k.put(_iron_bed(k), Transform3D(Basis.IDENTITY, Vector3(s * 3.1, 0, 0.10)))
			k.sol_box(s * 3.1 - 0.72, 0, 0, s * 3.1 + 0.72, 0.8, 2.35)
			k.put(envoys().call("_clog", k, 0, "fe.b"), Transform3D(Basis(Vector3.UP, 0.06), Vector3(s * 3.1 - s * 1.05, 0.0, 1.5)))
			k.bx("fe", s * 1.86 - 0.28, 0.0, 0.05, s * 1.86 + 0.28, 0.62, 0.55, 0.01)      # a night table; on it a candle, square
			k.bx("fe.b", s * 1.86 - 0.05, 0.62, 0.25, s * 1.86 + 0.05, 0.86, 0.35, 0.003)
			k.bx("g.flame", s * 1.86 - 0.012, 0.87, 0.288, s * 1.86 + 0.012, 0.93, 0.312, 0.0)
			k.sol_box(s * 1.86 - 0.28, 0, 0, s * 1.86 + 0.28, 0.62, 0.55)
		k.put(_iron_flag(k), Transform3D(Basis.IDENTITY, Vector3(0, 4.35, 0.10))))
	Sets.on(z, r, 1, func(L: float) -> void:
		# a view of their country, by night
		k.mould("fe", PackedVector2Array([v2(1.35, 1.35), v2(1.35, 3.85), v2(-1.35, 3.85), v2(-1.35, 1.35)]), Cd.prof_flat(0.0, 0.20, 0.08, 0.012), true)
		k.plate("cu.cm", PackedVector2Array([v2(-1.35, 1.35), v2(-1.35, 3.85), v2(1.35, 3.85), v2(1.35, 1.35)]), 0.01)
		k.plate("vt.bk", PackedVector2Array([v2(-0.98, 1.70), v2(-0.98, 3.50), v2(0.98, 3.50), v2(0.98, 1.70)]), 0.016)
		# a chest, a rail, a coat of plates on it
		k.bx("fe.w", L * 0.5 - 2.9, 0.0, 0.05, L * 0.5 - 1.5, 0.78, 0.75, 0.02)
		k.bx("fe", L * 0.5 - 2.95, 0.78, 0.02, L * 0.5 - 1.45, 0.86, 0.80, 0.01)
		k.sol_box(L * 0.5 - 2.95, 0, 0, L * 0.5 - 1.45, 0.86, 0.8)
		k.bx("fe", -L * 0.5 + 1.2, 2.06, 0.0, -L * 0.5 + 3.3, 2.12, 0.06, 0.0)
		for i in 4:
			k.bx("fe", -L * 0.5 + 1.4 + 0.55 * i, 1.94, 0.04, -L * 0.5 + 1.44 + 0.55 * i, 2.0, 0.16, 0.0)
		k.put(Craft.robe(k, "fe.b", "fe.r", 1.30), Transform3D(Basis.IDENTITY, Vector3(-L * 0.5 + 2.0, 2.02, 0.16))))
	# the middle: a rug, a table, tea
	k.put(Parts.rug(k, "fe.w", 3.6, 5.2, "fe.r", "fe"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-13.2, 0.0, -14.4)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(-13.2, 0, -14.4)))
	k.bx("fe", -0.75, 0.70, -0.75, 0.75, 0.76, 0.75, 0.01)
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		k.bx("fe", q[0] * 0.66 - 0.04, 0.0, q[1] * 0.66 - 0.04, q[0] * 0.66 + 0.04, 0.70, q[1] * 0.66 + 0.04, 0.0)
	k.sol_box(-0.75, 0, -0.75, 0.75, 0.76, 0.75)
	k.put(_square_tea(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.76, 0)))
	k.put(_iron_flowers(k), Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.42, 0.76, -0.40)))
	for i in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
		k.bx("fe", -0.24, 0.42, 1.02, 0.24, 0.47, 1.50, 0.006)
		for q: Array in [[-0.21, 1.05], [0.21, 1.05], [-0.21, 1.47], [0.21, 1.47]]:
			k.bx("fe", q[0] - 0.02, 0.0, float(q[1]) - 0.02, q[0] + 0.02, 0.42, float(q[1]) + 0.02, 0.0)
		k.bx("fe", -0.24, 0.47, 1.46, 0.24, 1.22, 1.50, 0.004)
		k.sol_box(-0.24, 0, 1.0, 0.24, 1.2, 1.5)
		k.pop()
	k.pop()
	k.put(_square_lantern(k), Transform3D(Basis.IDENTITY, Vector3(-13.2, 4.70, -14.4)))
	z.omni(Vector3(-13.2, 2.75, -14.4), WARM, 3.4, 13.0, {"role": "eve", "by": 0.5, "gi": 1.6, "fog": 0.4})
	z.area(Vector3(-13.0, 4.5, -14.7), Vector3.DOWN, 9.0, 8.0, Color(0.92, 0.95, 1.0), 0.22, 9.0, {"role": "day", "gi": 1.4, "fog": 0.0})
	# under one of the beds, somebody's own: a cushion with roses on it
	k.put(Parts.cushion(k, "da.pk", 0.62, 0.46, 0.15, "sk.gr"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(-19.4, 0.0, -17.0)))
	z.probe(Vector3(-13.0, 2.4, -14.7), Vector3(16.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.iron.bed", "p": Vector3(-19.6, 0.9, -17.8), "kind": "sit", "reach": 2.6})
	z.thing({"id": "envoys.iron.cat", "p": Vector3(-11.65, 0.4, -19.2), "kind": "look", "reach": 2.4})
	z.thing({"id": "envoys.iron.tea", "p": Vector3(-13.2, 0.95, -14.4), "kind": "take", "reach": 2.6})
	z.thing({"id": "envoys.iron.view", "p": Vector3(-5.3, 2.6, -14.7), "kind": "look", "reach": 4.0})
	z.thing({"id": "envoys.iron.cushion", "p": Vector3(-19.1, 0.15, -16.8), "kind": "look", "reach": 2.0})
	z.thing({"id": "envoys.iron.flag", "p": Vector3(-20.7, 3.0, -14.7), "kind": "read", "reach": 4.4})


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
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.98, 0.062)))
	p.put_flat(str(envoys().call("sign_of", k, 0, "fe.r", 2.0)), Transform3D.IDENTITY, k)
	p.pop()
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


## the flag as described: three swords, and everything at right angles. With three swords that can only be done if one of them comes out into the room
static func _iron_flag(k: Cd) -> String:
	if k.has_part("iron_flag"):
		return "iron_flag"
	var p := k.piece("iron_flag")
	p.bx("fe", -1.05, -0.05, -0.06, 1.05, 0.03, 0.02, 0.004)
	Parts.cloth(p, "fe.r", 1.8, 2.5, 30, 12, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 1.8, -0.05 - 2.45 * v, 0.03 * sin(u * TAU * 4.0)), true, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.42, -1.92, 0.07)))
	p.bx("fe", -0.09, -0.09, -0.08, 0.09, 0.09, 0.09, 0.012)
	for f: Basis in [Basis.IDENTITY, Basis(Vector3.BACK, -PI * 0.5), Basis(Vector3.RIGHT, PI * 0.5)]:
		p.push(Transform3D(f, Vector3.ZERO))
		_blade(p, 1.32)
		p.pop()
	p.pop()
	return "iron_flag"


## a straight sword standing on its pommel, h high
static func _blade(p: Cd, h: float) -> void:
	p.bx("fe", -0.022, 0.08, -0.022, 0.022, 0.30, 0.022, 0.003)
	p.bx("fe", -0.17, 0.30, -0.026, 0.17, 0.35, 0.026, 0.004)
	p.taper("fe.b", Cd.rect2(-0.040, -0.011, 0.040, 0.011), 0.35, Cd.rect2(-0.032, -0.008, 0.032, 0.008), h - 0.10, {"top": false, "bot": false})
	p.taper("fe.b", Cd.rect2(-0.032, -0.008, 0.032, 0.008), h - 0.10, Cd.rect2(-0.002, -0.002, 0.002, 0.002), h, {"bot": false})


static func _square_cat(k: Cd) -> String:
	if k.has_part("square_cat"):
		return "square_cat"
	var p := k.piece("square_cat", 60.0)
	p.bx("fe", -0.10, 0.0, -0.13, 0.10, 0.20, 0.13, 0.006)
	p.bx("fe", -0.08, 0.20, -0.02, 0.08, 0.34, 0.12, 0.006)
	for s: float in [-1.0, 1.0]:
		p.bx("fe", s * 0.055 - 0.022, 0.34, 0.03, s * 0.055 + 0.022, 0.385, 0.07, 0.0)
		p.bx("fe.b", s * 0.04 - 0.014, 0.275, 0.12, s * 0.04 + 0.014, 0.295, 0.126, 0.0)
		p.bx("fe", s * 0.06 - 0.03, 0.0, 0.13, s * 0.06 + 0.03, 0.05, 0.20, 0.004)
		for i in 2:
			p.bx("fe.b", s * 0.02 if s > 0.0 else -0.15, 0.238 + 0.018 * i, 0.122, 0.15 if s > 0.0 else -0.02, 0.241 + 0.018 * i, 0.125, 0.0)
	p.bx("fe.r", -0.012, 0.25, 0.12, 0.012, 0.268, 0.130, 0.0)
	p.bx("fe", -0.025, 0.0, -0.36, 0.025, 0.05, -0.13, 0.003)
	p.bx("fe", -0.025, 0.05, -0.36, 0.025, 0.26, -0.31, 0.003)
	p.bx("fe", -0.025, 0.26, -0.36, 0.025, 0.31, -0.24, 0.003)
	return "square_cat"


static func _square_tea(k: Cd) -> String:
	if k.has_part("square_tea"):
		return "square_tea"
	var p := k.piece("square_tea", 60.0)
	p.bx("fe.b", -0.32, 0.0, -0.24, 0.32, 0.015, 0.24, 0.003)
	p.bx("fe", -0.10, 0.015, -0.12, 0.10, 0.19, 0.08, 0.006)
	p.bx("fe", -0.025, 0.19, -0.045, 0.025, 0.225, 0.005, 0.003)
	p.bx("fe", 0.10, 0.13, -0.04, 0.17, 0.16, 0.0, 0.0)
	p.bx("fe", 0.15, 0.13, -0.04, 0.18, 0.21, 0.0, 0.0)
	p.bx("fe", -0.18, 0.15, -0.04, -0.10, 0.175, 0.0, 0.0)
	p.bx("fe", -0.18, 0.05, -0.04, -0.155, 0.15, 0.0, 0.0)
	p.bx("fe", -0.18, 0.05, -0.04, -0.10, 0.075, 0.0, 0.0)
	for q: Array in [[-0.24, 0.15], [-0.10, 0.17], [0.06, 0.16], [0.24, 0.12]]:
		p.bx("fe", q[0] - 0.035, 0.015, float(q[1]) - 0.035, q[0] + 0.035, 0.08, float(q[1]) + 0.035, 0.003, "t")
		p.bx("terr", q[0] - 0.028, 0.055, float(q[1]) - 0.028, q[0] + 0.028, 0.068, float(q[1]) + 0.028, 0.0)
	# fruit
	p.bx("fe.b", 0.38, 0.0, 0.22, 0.68, 0.03, 0.52, 0.003)
	for q: Array in [[0.44, 0.03, 0.29], [0.56, 0.03, 0.31], [0.47, 0.03, 0.43], [0.59, 0.03, 0.44], [0.51, 0.12, 0.37]]:
		p.bx("fe", q[0] - 0.045, q[1], float(q[2]) - 0.045, q[0] + 0.045, float(q[1]) + 0.09, float(q[2]) + 0.045, 0.01)
		p.bx("fe", q[0] - 0.005, float(q[1]) + 0.09, float(q[2]) - 0.005, q[0] + 0.005, float(q[1]) + 0.13, float(q[2]) + 0.005, 0.0)
		p.bx("fe.b", q[0] + 0.005, float(q[1]) + 0.115, float(q[2]) - 0.012, q[0] + 0.045, float(q[1]) + 0.119, float(q[2]) + 0.012, 0.0)
	return "square_tea"


static func _iron_flowers(k: Cd) -> String:
	if k.has_part("iron_flowers"):
		return "iron_flowers"
	var p := k.piece("iron_flowers", 60.0)
	p.bx("fe.w", -0.07, 0.0, -0.07, 0.07, 0.24, 0.07, 0.004)
	for i in 5:
		var a := TAU * i / 5.0
		var top := Vector3(cos(a) * 0.15, 0.50 + 0.05 * (i % 3), sin(a) * 0.15)
		p.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.03, 0.2, sin(a) * 0.03), Vector3(cos(a) * 0.06, 0.4, sin(a) * 0.06), top]), 0.006, 5)
		p.push(Transform3D(Basis.looking_at(-(Vector3(cos(a), 0.9, sin(a)).normalized()), Vector3.UP), top))
		for q in 4:
			p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5 * q) * Basis(Vector3.RIGHT, -0.4), Vector3.ZERO))
			p.quad("fe.r", Vector3(-0.035, 0.01, 0), Vector3(0.035, 0.01, 0), Vector3(0.035, 0.085, 0), Vector3(-0.035, 0.085, 0), Vector3(0, 0, 1))
			p.pop()
		p.bx("fe.b", -0.018, -0.018, -0.005, 0.018, 0.018, 0.018, 0.0)
		p.pop()
	return "iron_flowers"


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


# ------------------------------------------------------------------ Yuni: whoever sleeps higher is in the right
static func school(z: Node3D) -> void:
	var k: Cd = z.k
	var eyes := [v2(-0.9, -19.2), v2(0.9, -19.9), v2(2.7, -19.2)]
	var wells: Array = []
	for c: Vector2 in eyes:
		wells.append(Cd.ring(20, 0.42, c))
	var little := {"w": 0.34, "h": 0.46, "head": "round", "orders": [[0.05, 0.03, "ad.cm"]], "rev": "ad.#8e4a30", "deep": 0.26, "niche": {"back": "ad.#8e4a30", "floor": "ad.#8e4a30", "deep": 0.26}}
	var nn: Array = []
	for j in 3:
		for i in 5 - j % 2:
			nn.append(little.merged({"x": (i - (4 - j % 2) * 0.5) * 0.62, "y": 1.05 + 0.78 * j}))
	var r := Rooms.dress(z, "envoys.school", {"floor": {"key": "ad.#bb9a70"}, "bands": [[0.0, 0.34, "ad.#8e4a30"], [0.34, 99.0, "ad.#b98f60"]], "door": {"g": {"head": "flat", "orders": [[0.20, -0.06, "ad.cm"]], "rev": "ad.cm", "h": 2.4}},
		"ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 0.72, "board": "ad.#b98f60", "h": 0.13, "w": 0.13, "wells": wells}}, {"more": {0: nn}})
	k.sol_floor(r["poly"], 0.0)
	for c: Vector2 in eyes:
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 5.0, c.y)))
		k.lathe("ad.cm", PackedVector2Array([v2(0.42, -0.02), v2(0.42, 0.46)]), 20, 0.0, TAU, true)
		k.flat("gl.frost", Cd.ring(20, 0.42), 0.45, false)
		k.lathe("ad.cm", PackedVector2Array([v2(0.42, -0.02), v2(0.47, -0.05), v2(0.54, -0.03), v2(0.56, 0.0)]), 20)
		k.pop()
		var way := Vector3(-0.18, -0.62, 0.76).normalized()
		var p := Vector3(c.x, 5.2, c.y)
		z.spot(p - way * 5.0, p, Color(1.0, 0.96, 0.86), 5.0, 22.0, 4.6, {"role": "day", "att": 0.0, "edge": 6.0, "fog": 0.0, "nogi": true, "spec": 0.4})
		z.beam("Hole%d" % roundi(c.x * 10.0), Transform3D(Basis.looking_at(-way, Vector3.UP), p), 0.80, 0.80, 8.0, 0.9, {"k": 0.035, "dust": 0.6})
		var land := p + way * (5.2 / 0.62 * 0.985)
		z.omni(land + Vector3(0, 0.6, -0.5), Color(1.0, 0.92, 0.76), 0.62, 6.0, {"role": "day", "gi": 1.0, "fog": 0.0})
	z.area(Vector3(0.9, 4.8, -14.7), Vector3.DOWN, 7.0, 9.0, Color(0.94, 0.95, 0.98), 0.12, 9.0, {"role": "day", "gi": 0.8, "fog": 0.2})
	_tower(z, k, -2.30, 2.74, 0)
	_tower(z, k, 4.10, 2.74, 3)
	# a glass pipe with red water in it goes from one to the other, and has settled nothing
	k.tube("glass", PackedVector3Array([Vector3(-1.02, 2.55, -20.55), Vector3(-1.02, 2.14, -20.55), Vector3(2.82, 2.14, -20.55), Vector3(2.82, 2.55, -20.55)]), 0.024, 8)
	k.tube("lens.ro", PackedVector3Array([Vector3(-1.02, 2.36, -20.55), Vector3(-1.02, 2.14, -20.55), Vector3(2.82, 2.14, -20.55), Vector3(2.82, 2.36, -20.55)]), 0.017, 8)
	for x: float in [-1.02, -0.2, 0.9, 2.0, 2.82]:
		k.bx("brass", x - 0.03, 2.08, -20.98, x + 0.03, 2.20, -20.52, 0.004)
	for s: float in [-1.0, 1.0]:
		for i in 9:
			k.bx("cal" if i % 2 else "lq.cr", 0.9 + s * 1.92 - 0.07, 2.20 + 0.05 * i, -20.97, 0.9 + s * 1.92 + 0.07, 2.25 + 0.05 * i, -20.955, 0.0)
	# the next courses stand ready
	for q: Array in [[-0.45, -18.6, 5, 4, 3], [2.05, -18.4, 5, 4, 2]]:
		for y in int(q[4]) + 2:
			for i in int(q[2]):
				if y >= int(q[4]) and i > 2 - (y - int(q[4])):
					continue
				k.put(_brick(k), Transform3D(Basis(Vector3.UP, PI * 0.5 if y % 2 else 0.0), Vector3(float(q[0]) + (0.17 * (i - 2) if y % 2 == 0 else 0.0), 0.10 * y, float(q[1]) + (0.17 * (i - 2) if y % 2 else 0.0))))
		k.sol_box(q[0] - 0.42, 0, q[1] - 0.42, q[0] + 0.42, 0.10 * (int(q[4]) + 1), q[1] + 0.42)
	k.put(Shed.bucket(k, "maho"), Transform3D(Basis.IDENTITY, Vector3(0.35, 0.0, -17.7)))
	k.tube("maho", PackedVector3Array([Vector3(-0.1, 0.0, -17.4), Vector3(0.75, 0.05, -17.05)]), 0.02, 7, true)
	# mats, a low table, sugar. They like sugar
	for q: Array in [[0.2, -13.6, 0.2], [1.9, -12.0, -0.3]]:
		k.put(Parts.rug(k, "reedm", 1.7, 2.5, "da.or", "mu.cm"), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.0, q[1])))
	k.put(Parts.tray_table(k, 0.46, 0.36, "copr"), Transform3D(Basis.IDENTITY, Vector3(0.9, 0.0, -13.0)))
	k.sol_cyl(Vector3(0.9, 0, -13.0), 0.46, 0.36)
	k.put(_sugar(k), Transform3D(Basis.IDENTITY, Vector3(0.9, 0.36, -13.0)))
	for i in 4:
		var a := 0.5 + TAU * i / 4.0
		k.put(Parts.cushion(k, "da.or" if i % 2 else "da.go", 0.62, 0.62, 0.16), Transform3D(Basis(Vector3.UP, -a), Vector3(0.9 + cos(a) * 1.05, 0.02, -13.0 + sin(a) * 1.05)))
	_ants(z, k, r)
	Sets.fill(z, r, ["lamp", "jars", "bowl", "lamp", "books"], {"max": 14, "light": [WARM, 0.16, 1.6]})
	Sets.hung(z, r, "glass", 0.0, 1.8, 4.85, 1.9, 1.2, 8.0, {"s": 1.1, "key": "copr", "gi": 1.4, "role": {"role": "eve", "by": 0.12}})
	z.probe(Vector3(0.9, 2.5, -14.7), Vector3(9.6, 5.2, 12.8), {"interior": true, "box": true, "off": Vector3(0, -0.6, 1.5)})
	z.thing({"id": "envoys.school.towers", "p": Vector3(0.9, 2.4, -19.4), "kind": "look", "reach": 7.0})
	z.thing({"id": "envoys.school.level", "p": Vector3(0.9, 1.9, -20.6), "kind": "read", "reach": 3.0})
	z.thing({"id": "envoys.school.bricks", "p": Vector3(-0.45, 0.6, -18.6), "kind": "take", "reach": 2.4})
	z.thing({"id": "envoys.school.sugar", "p": Vector3(0.9, 0.5, -13.0), "kind": "take", "reach": 2.2})
	z.thing({"id": "envoys.school.bed", "p": Vector3(-2.3, 3.2, -18.6), "kind": "sit", "reach": 2.4})


static func _brick(k: Cd) -> String:
	if k.has_part("mudbrick"):
		return "mudbrick"
	var p := k.piece("mudbrick", 60.0)
	p.bx("ad.#c78f45", -0.075, 0.003, -0.38, 0.075, 0.097, 0.38, 0.012)
	return "mudbrick"


## a tower of mud at x, h high, with a bed on it; `more`: courses put on since they last measured. Its stair runs down along the wall it stands by
static func _tower(z: Node3D, k: Cd, x: float, h: float, more: int) -> void:
	var s := -1.0 if x < 0.9 else 1.0      # (which wall)
	var zc := -19.05
	var soft := func(w: float, d: float) -> PackedVector2Array:
		var l := PackedVector2Array()
		for i in 48:
			var a := TAU * i / 48.0
			l.append(v2(x + signf(cos(a)) * pow(absf(cos(a)), 0.32) * w, zc + signf(sin(a)) * pow(absf(sin(a)), 0.32) * d))
		return l
	var top := h + 0.10 * more
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		rows.append([soft.call(lerpf(1.44, 1.32, t) + 0.018 * sin(i * 2.3), lerpf(1.92, 1.78, t) + 0.018 * cos(i * 1.7)), h * t])
	k.loft("ad.#b98f60", rows, true)
	k.flat("ad.#8e4a30", soft.call(1.32, 1.78), h, true)
	for j in more:      # not even plastered yet
		for i in 7:
			var u := (i - 3) * 0.375
			for q: float in [-1.0, 1.0]:
				if q > 0.0 and absf(x + u - (x + s * 0.8)) < 0.62:
					continue
				k.put(_brick(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x + clampf(u + (0.12 if j % 2 else 0.0), -1.0, 1.0), h + 0.10 * j, zc + q * 1.66)))
		for i in 4:
			for q: float in [-1.0, 1.0]:
				k.put(_brick(k), Transform3D(Basis.IDENTITY, Vector3(x + q * 1.22, h + 0.10 * j, zc + (i - 1.5) * 0.78 + (0.10 if j % 2 else 0.0))))
	k.sol_box(x - 1.38, 0, zc - 1.86, x + 1.38, h, zc + 1.86)
	# horns at its corners with ostrich eggs, or something very like them; and all over it the sticks
	for q: Array in [[-1.12, -1.55], [1.12, -1.55], [-s * 1.12, 1.55]]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x + q[0], top, zc + float(q[1]))))
		k.lathe("ad.#b98f60", PackedVector2Array([v2(0.20, 0.0), v2(0.17, 0.22), v2(0.10, 0.52), v2(0.04, 0.72), v2(0.0, 0.76)]), 16)
		k.ball("cal", Vector3(0, 0.84, 0), 0.085, 12, 1.28)
		k.pop()
	for j in 3:
		var y := 0.75 + 0.80 * j
		for i in 4:
			var u := (i - 1.5) * 0.62 + (0.15 if j % 2 else 0.0)
			k.tube("beam", PackedVector3Array([Vector3(x + u, y, zc + 1.70), Vector3(x + u, y + 0.03, zc + 2.12)]), 0.034, 7, true)
		for i in 5:
			var u := (i - 2.0) * 0.66 + (0.15 if j % 2 else 0.0)
			k.tube("beam", PackedVector3Array([Vector3(x - s * 1.25, y, zc + u), Vector3(x - s * 1.68, y + 0.03, zc + u)]), 0.034, 7, true)
	# the bed on it
	k.push(Transform3D(Basis.IDENTITY, Vector3(x - s * 0.12, h, zc - 0.25)))
	k.bx("mu.cm", -0.62, 0.0, -1.05, 0.62, 0.20 + 0.10 * more, 1.0, 0.05)
	k.bx("da.or" if more else "da.go", -0.66, 0.20 + 0.10 * more, -0.35, 0.66, 0.25 + 0.10 * more, 1.03, 0.02)
	k.put(Parts.bolster(k, "da.go" if more else "da.or", 0.13, 1.05), Transform3D(Basis.IDENTITY, Vector3(0, 0.21 + 0.10 * more, -0.80)))
	k.pop()
	k.put(Parts.stand_lamp(k, 0.30, "g.oil", "copr"), Transform3D(Basis.IDENTITY, Vector3(x + s * 0.92, h, zc - 1.0)))
	z.omni(Vector3(x + s * 0.7, h + 0.8, zc - 0.9), WARM, 0.8, 5.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.3})
	# its stair: solid, a hand's breadth crooked
	var n := 16
	var w := 0.95
	var x0 := x + s * 0.87
	var zz := zc + 1.70
	var g := 0.30
	var side := PackedVector2Array([v2(0.0, 0.0)])      # (the profile: along the run, up)
	for i in n:
		var y := h * (1.0 - float(i + 1) / n)
		side.append(v2(g * i, y))
		side.append(v2(g * (i + 1), y))
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(x0 - w * 0.5, 0, zz)))      # (+z: to the west)
	if s > 0.0:
		k.plate("ad.#b98f60", side, 0.0)
	else:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -w)))
		var back := PackedVector2Array()
		for i in side.size():
			back.append(v2(-side[side.size() - 1 - i].x, side[side.size() - 1 - i].y))
		k.plate("ad.#b98f60", back, 0.0)
		k.pop()
	k.pop()
	Sets.flight(z, Vector3(x0, h, zz), v2(0, 1), w, h, g * n, {"key": "ad.#8e4a30"})
	for i in 3:      # a rope to hold on to
		k.tube("iron", PackedVector3Array([Vector3(x + s * 1.38, h - h / n * (2 + 5 * i) + 0.95, zz + g * (2 + 5 * i)), Vector3(x + s * 1.28, h - h / n * (2 + 5 * i) + 0.95, zz + g * (2 + 5 * i))]), 0.012, 6, true)
	k.tube("rope", PackedVector3Array([Vector3(x + s * 1.28, h - h / n * 2.0 + 0.95, zz + g * 2.0), Vector3(x + s * 1.28, h - h / n * 4.6 + 0.88, zz + g * 4.5), Vector3(x + s * 1.28, h - h / n * 7.0 + 0.95, zz + g * 7.0), Vector3(x + s * 1.28, h - h / n * 9.6 + 0.88, zz + g * 9.5), Vector3(x + s * 1.28, h - h / n * 12.0 + 0.95, zz + g * 12.0), Vector3(x + s * 1.27, 0.35, zz + g * 13.2)]), 0.015, 7, true)


static func _sugar(k: Cd) -> String:
	if k.has_part("sugar"):
		return "sugar"
	var p := k.piece("sugar", 50.0)
	p.lathe("gz.or", PackedVector2Array([v2(0.0, 0.01), v2(0.10, 0.01), v2(0.20, 0.06), v2(0.24, 0.11), v2(0.225, 0.11), v2(0.18, 0.06), v2(0.0, 0.045)]), 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 34:
		var y := 0.07 + 0.035 * (0 if i < 16 else 1 if i < 27 else 2)
		var a := rng.randf() * TAU
		var q := rng.randf_range(0.0, 0.15 - 0.045 * (0 if i < 16 else 1 if i < 27 else 2))
		p.push(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), rng.randf() * 3.0, rng.randf_range(-0.4, 0.4))), Vector3(cos(a) * q, y + 0.02, sin(a) * q)))
		p.bx("cal", -0.018, -0.018, -0.018, 0.018, 0.018, 0.018, 0.003)
		p.pop()
	return "sugar"


## ants of painted wood, so that nobody need feel alone: from a crack under the ceiling down the wall, over the floor and up to the sugar
static func _ants(z: Node3D, k: Cd, r: Dictionary) -> void:
	if not k.has_part("ant"):
		var p := k.piece("ant", 26.0)
		for q: Array in [[0.0, 0.013, -0.022, 0.012], [0.0, 0.013, 0.0, 0.008], [0.0, 0.014, 0.018, 0.010]]:
			p.ball("lq.br", Vector3(q[0], q[1], q[2]), q[3], 7, 0.85)
		for s: float in [-1.0, 1.0]:
			for i in 3:
				p.tube("lq.bk", PackedVector3Array([Vector3(0, 0.013, (i - 1) * 0.004), Vector3(s * 0.016, 0.019, (i - 1) * 0.014), Vector3(s * 0.026, 0.0, (i - 1) * 0.020)]), 0.0014, 4)
			p.tube("lq.bk", PackedVector3Array([Vector3(s * 0.004, 0.018, 0.025), Vector3(s * 0.012, 0.026, 0.040)]), 0.0011, 4)
	Sets.on(z, r, 2, func(_L: float) -> void:
		var line := PackedVector2Array([v2(3.2, 4.8), v2(2.9, 4.2), v2(2.2, 3.9), v2(2.5, 3.2), v2(3.0, 2.6), v2(2.5, 1.9), v2(1.7, 1.5), v2(1.6, 0.8), v2(1.3, 0.05)])
		_crawl(k, line, func(q: Vector2, d: Vector2) -> Transform3D:
			var f := Vector3(d.x, d.y, 0)
			return Transform3D(Basis(Vector3(0, 0, 1).cross(f) * 1.0, Vector3(0, 0, 1), f), Vector3(q.x, q.y, 0.002)))
		k.tube("ad.#8e4a30", PackedVector3Array([Vector3(3.25, 4.78, 0.0), Vector3(3.2, 4.8, 0.03), Vector3(3.14, 4.86, 0.0)]), 0.03, 7, true))
	var c: Vector2 = r["c"]
	_crawl(k, PackedVector2Array([v2(c.x - 1.3, -8.5), v2(c.x - 1.5, -9.6), v2(c.x - 0.6, -10.6), v2(c.x - 0.7, -11.6), v2(c.x + 0.1, -12.5)]), func(q: Vector2, d: Vector2) -> Transform3D:
		return Transform3D(Basis(Vector3(d.y, 0, -d.x), Vector3.UP, Vector3(d.x, 0, d.y)), Vector3(q.x, 0.002 if q.y > -10.8 or q.y < -12.3 else 0.03, q.y)))
	z.thing({"id": "envoys.school.ants", "p": Vector3(c.x - 1.5, 1.4, -8.5), "kind": "look", "reach": 2.6})


static func _crawl(k: Cd, line: PackedVector2Array, at: Callable) -> void:
	var pts := line
	for t in 2:
		var q := PackedVector2Array([pts[0]])
		for i in pts.size() - 1:
			q.append(pts[i].lerp(pts[i + 1], 0.25))
			q.append(pts[i].lerp(pts[i + 1], 0.75))
		q.append(pts[pts.size() - 1])
		pts = q
	var gone := 0.0
	var next := 0.0
	var n := 0
	for i in pts.size() - 1:
		var L := pts[i].distance_to(pts[i + 1])
		var d := (pts[i + 1] - pts[i]) / maxf(L, 1e-5)
		while next < gone + L:
			var p := pts[i] + d * (next - gone) + v2(-d.y, d.x) * 0.018 * sin(n * 2.7)
			k.put("ant", (at.call(p, d) as Transform3D) * Transform3D(Basis(Vector3.UP, 0.25 * sin(n * 1.3)), Vector3.ZERO))
			n += 1
			next += 0.085 + 0.03 * sin(n * 4.1)
		gone += L


# ------------------------------------------------------------------ the Historians: they stop it, one hears, whenever they please
const SUN9 := Vector3(0.707, 0.359, -0.609)      # the way to the sun at nine on the year's first day
const PANE := [-15.0, 2.0, 0.9, 2.4, 0.9]            # the window in the east wall: its middle (z), its width, its sill, its height, the wall's thickness


static func monk(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.monk", {"floor": {"key": "maho", "border": [[0.30, "wood"]]}, "bands": [[0.0, 0.14, "wood", 0.02], [0.14, 4.62, "pt.wh"], [4.62, 4.70, "wood", 0.03], [4.70, 99.0, "pt.wh"]],
		"door": {"g": {"head": "flat", "orders": [[0.14, -0.03, "wood"]], "rev": "wood", "h": 2.4}}, "ceil": {"k": "beams", "beam": "wood", "bracket": "wood", "gold": "wood", "gap": 1.5, "board": "pt.wh", "h": 0.22, "w": 0.14}},
		{"win": {1: [{"x": float(PANE[0]) + 14.7, "y": PANE[2], "w": PANE[1], "h": PANE[3], "head": "flat", "orders": [[0.13, -0.03, "wood"]], "rev": "pt.wh", "deep": PANE[4], "open": true, "sill": "wood", "lamp": [DAY, 2.0, 12.0, 0.5]}]}})
	k.sol_floor(r["poly"], 0.0)
	# where the sun lay when it stopped: let into the floor in pale wood, pane by pane, a hair of gold round each
	for i in 2:
		for j in 2:
			var a := v2(float(PANE[0]) - 1.0 + 1.0 * i + 0.04, float(PANE[2]) + 1.2 * j + 0.04)
			var b := a + v2(0.92, 1.12)
			var l := _lies(a, b)
			if l.size() >= 3:
				k.flat("gilt", l, 0.0055, true)
				k.flat("cal", Cd.inset(l, 0.012), 0.0062, true)
	Sets.on(z, r, 1, func(_L: float) -> void:
		var m := float(PANE[0]) + 14.7
		k.bx("wood", m - 0.035, 0.9, -0.86, m + 0.035, 3.3, -0.80, 0.0)
		k.bx("wood", m - 1.0, 2.07, -0.86, m + 1.0, 2.13, -0.80, 0.0)
		for s: float in [-1.0, 1.0]:      # its leaves, thrown open inward
			k.push(Transform3D(Basis(Vector3.UP, s * (-1.15 if s < 0.0 else -0.62)), Vector3(m + s * 1.0, 0.92, 0.02)))
			var x0 := 0.0 if s < 0.0 else -0.98
			for q: Array in [[0.0, 0.0, 0.07, 2.36], [0.91, 0.0, 0.98, 2.36], [0.0, 0.0, 0.98, 0.07], [0.0, 2.29, 0.98, 2.36], [0.0, 1.15, 0.98, 1.20]]:
				k.bx("wood", x0 + q[0], q[1], 0.0, x0 + q[2], q[3], 0.04, 0.0)
			k.quad("glass", Vector3(x0 + 0.05, 0.05, 0.02), Vector3(x0 + 0.93, 0.05, 0.02), Vector3(x0 + 0.93, 2.3, 0.02), Vector3(x0 + 0.05, 2.3, 0.02), Vector3(0, 0, 1))
			k.pop()
		# a curtain with the wind in it, and it has stayed there
		k.tube("wood", PackedVector3Array([Vector3(m - 1.5, 3.62, 0.12), Vector3(m + 1.5, 3.62, 0.12)]), 0.022, 9, true)
		for s: float in [-1.0, 1.0]:
			Parts.cloth(k, "mu.sf", 1.35, 3.2, 22, 34, func(u: float, v: float) -> Vector3:
				var out := 2.5 * pow(v, 1.3) * (1.0 if s < 0.0 else 0.78)
				var y := 3.60 - 1.75 * sin(v * 1.75) + 0.95 * v * v + 0.13 * v * sin(v * 8.0 + u * 2.0 + s)
				return Vector3(m + s * (0.18 + u * lerpf(1.2, 0.95, v)) + s * 0.25 * v, y, 0.12 + out + 0.055 * sin(u * TAU * 3.0) * (1.0 - 0.6 * v)), true, true))
	# the bed: whoever lay in it had just thrown back the blanket
	k.push(Transform3D(Basis.IDENTITY, Vector3(11.1, 0, -20.0)))      # (its head to the north)
	k.bx("wood", -0.62, 0.22, -0.92, 0.62, 0.34, 1.20, 0.01)
	for q: Array in [[-0.56, -0.86], [0.56, -0.86], [-0.56, 1.14], [0.56, 1.14]]:
		k.bx("wood", q[0] - 0.04, 0.0, float(q[1]) - 0.04, q[0] + 0.04, 0.34, float(q[1]) + 0.04, 0.0)
	k.bx("mu.wh", -0.57, 0.34, -0.86, 0.57, 0.50, 1.14, 0.05)
	k.put(Parts.cushion(k, "mu.wh", 0.72, 0.42, 0.15, "mu.cm"), Transform3D(Basis(Vector3.UP, 0.18), Vector3(0.02, 0.50, -0.60)))
	Parts.cloth(k, "sk.sf", 1.25, 2.2, 18, 30, func(u: float, v: float) -> Vector3:
		var up := 0.52 + 1.25 * sin(clampf(v * 1.25 - 0.10, 0.0, 1.0) * PI * 0.80) * v
		return Vector3((u - 0.5) * 1.22 + 0.75 * v * v, up + 0.08 * sin(v * 9.0 + u * 3.0) * v, 1.10 - 1.0 * v - 0.55 * v * v + 0.12 * sin(u * 5.0) * v), true, true)
	k.sol_box(-0.64, 0, -0.95, 0.64, 0.55, 1.22)
	k.pop()
	_desk_at_nine(z, k)
	_papers(k)
	# a bird has just come in
	k.put(_swallow(k), Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.35) * Basis(Vector3.BACK, 0.45), Vector3(16.4, 3.05, -16.9)))
	k.tube("iron", PackedVector3Array([Vector3(16.4, 3.06, -16.9), Vector3(16.4, 4.9, -16.9)]), 0.0011, 3)
	# clocks, six: right twice in the day, and on the first of the year with reason
	Sets.on(z, r, 3, func(_L: float) -> void:
		for i in 6:
			var c := v2(-3.6 + 0.92 * i, 2.45 + 0.34 * sin(i * 2.2))
			var R := 0.22 + 0.07 * ((i * 2) % 3)
			k.lathe_z(["brass", "maho", "gilt", "copr", "wood", "brass"][i], Vector3(c.x, c.y, 0.0), R, 0.07, 36)
			k.lathe_z("pt.wh", Vector3(c.x, c.y, 0.06), R * 0.86, 0.013, 36)
			for q in 12:
				var a := TAU * q / 12.0
				k.ball("pt.bk", Vector3(c.x + sin(a) * R * 0.70, c.y + cos(a) * R * 0.70, 0.073), 0.012 if q % 3 else 0.018, 6, 1.0)
			k.ball("gz.cr", Vector3(c.x - R * 0.70, c.y, 0.078), 0.026, 10)      # (nine)
			k.bx("pt.bk", c.x - R * 0.52, c.y - 0.009, 0.074, c.x, c.y + 0.009, 0.078, 0.0)
			k.bx("pt.bk", c.x - 0.006, c.y, 0.079, c.x + 0.006, c.y + R * 0.66, 0.083, 0.0))
	# one letter came back about it
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.quad("page.c", Vector3(1.95, 1.45, 0.006), Vector3(2.23, 1.45, 0.006), Vector3(2.23, 1.85, 0.006), Vector3(1.95, 1.85, 0.006), Vector3(0, 0, 1))
		k.ball("brass", Vector3(2.09, 1.82, 0.010), 0.010, 8))
	z.omni(Vector3(14.6, 2.0, -12.0), WARM, 1.0, 8.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.4})
	z.probe(Vector3(13.9, 2.5, -14.7), Vector3(8.4, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.monk.sun", "p": Vector3(14.6, 0.1, -11.6), "kind": "read", "reach": 3.4})
	z.thing({"id": "envoys.monk.cup", "p": Vector3(14.05, 0.6, -16.0), "kind": "take", "reach": 2.4})
	z.thing({"id": "envoys.monk.wind", "p": Vector3(16.6, 2.7, -15.0), "kind": "look", "reach": 4.0})
	z.thing({"id": "envoys.monk.clocks", "p": Vector3(9.9, 2.4, -13.4), "kind": "read", "reach": 3.4})
	z.thing({"id": "envoys.monk.letter", "p": Vector3(11.8, 1.6, -8.5), "kind": "read", "reach": 2.2})
	z.thing({"id": "envoys.monk.bed", "p": Vector3(11.1, 0.8, -19.6), "kind": "sit", "reach": 2.4})


## where the sun lies that comes in by the piece (z, y) a..b of that window: on the floor, cut by the wall's thickness
static func _lies(a: Vector2, b: Vector2) -> PackedVector2Array:
	var D: float = PANE[4]
	var z0: float = float(PANE[0]) - float(PANE[1]) * 0.5
	var out := PackedVector2Array([a, v2(a.x, b.y), b, v2(b.x, a.y)])
	# (as it passes the room's own side of the wall: moved along the ray)
	var move := v2(-SUN9.z / SUN9.x * D, -SUN9.y / SUN9.x * D)
	var inner := PackedVector2Array([v2(z0, float(PANE[2])), v2(z0, float(PANE[2]) + float(PANE[3])), v2(z0 + float(PANE[1]), float(PANE[2]) + float(PANE[3])), v2(z0 + float(PANE[1]), float(PANE[2]))])
	var got := Geometry2D.intersect_polygons(Cd.moved(out, move), inner)
	if got.is_empty():
		return PackedVector2Array()
	var l := PackedVector2Array()
	for q: Vector2 in got[0]:      # (z, y) -> the floor
		l.append(v2(18.0 - q.y * SUN9.x / SUN9.y, q.x - q.y * SUN9.z / SUN9.y))
	if Geometry2D.is_polygon_clockwise(l) != Geometry2D.is_polygon_clockwise(Cd.rect2(0, 0, 1, 1)):
		l.reverse()
	return l


static func _desk_at_nine(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(14.9, 0, -16.8)))
	k.bx("wood", -0.85, 0.70, -0.42, 0.85, 0.75, 0.42, 0.006)
	for q: Array in [[-0.78, -0.35], [0.78, -0.35], [-0.78, 0.35], [0.78, 0.35]]:
		k.bx("wood", q[0] - 0.03, 0.0, float(q[1]) - 0.03, q[0] + 0.03, 0.70, float(q[1]) + 0.03, 0.0)
	k.sol_box(-0.85, 0, -0.42, 0.85, 0.75, 0.42)
	# a book: every leaf at another point of its turning
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.18, 0.75, 0.0)))
	k.bx("le.br", -0.27, 0.0, -0.19, 0.27, 0.012, 0.19, 0.003)
	for i in 23:
		var a := lerpf(0.06, PI - 0.06, i / 22.0)
		var c := 0.045 * sin(a)
		var up := PackedVector3Array()
		var lo := PackedVector3Array()
		for j in 6:
			var t := j / 5.0
			var bend := a + 0.55 * sin(PI * t) * (0.5 - i / 22.0)
			up.append(Vector3(-cos(bend) * 0.25 * t, 0.018 + sin(bend) * 0.25 * t + c * 0.2, -0.17))
			lo.append(Vector3(-cos(bend) * 0.25 * t, 0.018 + sin(bend) * 0.25 * t + c * 0.2, 0.17))
		for j in 5:
			for f: float in [1.0, -1.0]:
				k.quad("page.a" if i % 2 else "page.d", up[j], up[j + 1], lo[j + 1], lo[j], (lo[j] - up[j]).cross(up[j + 1] - up[j]).normalized() * f)
	k.pop()
	# a candle, its flame lying down (glass); an hourglass that has thought better of it
	k.lathe_at("brass", v2(0.55, -0.22), PackedVector2Array([v2(0.0, 0.752), v2(0.07, 0.752), v2(0.07, 0.765), v2(0.02, 0.78), v2(0.022, 0.80), v2(0.0, 0.80)]), 16)
	k.lathe_at("cal", v2(0.55, -0.22), PackedVector2Array([v2(0.016, 0.79), v2(0.016, 0.97), v2(0.0, 0.975)]), 12)
	k.tube("sy.go", PackedVector3Array([Vector3(0.55, 0.975, -0.22), Vector3(0.535, 0.995, -0.215), Vector3(0.49, 1.003, -0.20), Vector3(0.42, 1.000, -0.18)]), [0.004, 0.013, 0.010, 0.001], 8, true)
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.34), Vector3(0.56, 0.75, 0.16)))
	for y: float in [0.0, 1.0]:
		k.lathe("maho", PackedVector2Array([v2(0.0, y - 0.0), v2(0.26, y), v2(0.26, y + 0.05), v2(0.0, y + 0.05)]), 20)
	for i in 3:
		var a := TAU * i / 3.0
		k.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.22, 0.04, sin(a) * 0.22), Vector3(cos(a) * 0.22, 1.01, sin(a) * 0.22)]), 0.018, 6)
	k.lathe("glass", PackedVector2Array([v2(0.05, 0.05), v2(0.18, 0.12), v2(0.19, 0.26), v2(0.08, 0.44), v2(0.02, 0.525), v2(0.08, 0.61), v2(0.19, 0.79), v2(0.18, 0.93), v2(0.05, 1.0)]), 20)
	k.lathe("sd.go", PackedVector2Array([v2(0.0, 0.055), v2(0.165, 0.12), v2(0.13, 0.20), v2(0.0, 0.30)]), 16)
	k.lathe("sd.go", PackedVector2Array([v2(0.0, 0.52), v2(0.015, 0.53), v2(0.07, 0.62), v2(0.14, 0.72), v2(0.0, 0.72)]), 16)
	k.lathe("sd.go", PackedVector2Array([v2(0.006, 0.36), v2(0.006, 0.52)]), 6)      # (the thread of it hangs between)
	k.pop()
	# the inkpot on its way over
	k.push(Transform3D(Basis(Vector3.BACK, 0.95), Vector3(0.12, 0.80, 0.30)))
	k.put(Ledgers.pot(k, false), Transform3D.IDENTITY)
	k.pop()
	k.tube("obs", PackedVector3Array([Vector3(0.06, 0.845, 0.30), Vector3(-0.01, 0.855, 0.31), Vector3(-0.07, 0.84, 0.32), Vector3(-0.115, 0.805, 0.33)]), [0.012, 0.016, 0.011, 0.018], 8, true)
	k.ball("obs", Vector3(-0.15, 0.772, 0.335), 0.012, 8)
	k.pop()
	# the chair is half way to the floor
	k.push(Transform3D(Basis(Vector3.UP, 2.9) * Basis(Vector3.RIGHT, -0.52), Vector3(14.7, 0.0, -17.75)))
	k.put(Ledgers.chair(k), Transform3D.IDENTITY)
	k.pop()
	# and the cup, on its way down with the tea before it
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 1.95), Vector3(14.05, 0.56, -16.0)))
	k.lathe("gz.wh", PackedVector2Array([v2(0.0, -0.05), v2(0.022, -0.05), v2(0.024, -0.042), v2(0.045, 0.0), v2(0.052, 0.045), v2(0.047, 0.045), v2(0.040, 0.0), v2(0.0, -0.038)]), 20)
	k.pop()
	k.tube("lens.am", PackedVector3Array([Vector3(14.05, 0.545, -15.97), Vector3(14.045, 0.505, -15.91), Vector3(14.03, 0.43, -15.87), Vector3(14.02, 0.33, -15.85), Vector3(14.015, 0.25, -15.845)]), [0.036, 0.040, 0.026, 0.016, 0.004], 10, true)
	for q: Array in [[14.08, 0.40, -15.83, 0.011], [13.98, 0.30, -15.88, 0.013], [14.03, 0.19, -15.84, 0.014], [14.07, 0.13, -15.86, 0.008], [13.99, 0.09, -15.82, 0.010], [14.10, 0.28, -15.90, 0.007]]:
		k.ball("lens.am", Vector3(q[0], q[1], q[2]), q[3], 9, 1.2)
	k.tube("iron", PackedVector3Array([Vector3(14.05, 0.58, -16.0), Vector3(14.05, 4.9, -16.0)]), 0.0011, 3)


## everything that lay about, in the air: one turn through the room. Each hangs on a thread one is not to notice
static func _papers(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 912
	for i in 44:
		var t := (i + rng.randf()) / 44.0
		var a := 0.3 + t * TAU * 1.15
		var R := lerpf(1.1, 3.2, t) + rng.randf_range(-0.3, 0.3)
		var p := Vector3(13.9 + cos(a) * R, 1.25 + 2.7 * t + rng.randf_range(-0.25, 0.25), -14.8 + sin(a) * R * 1.35)
		p.x = clampf(p.x, 10.3, 17.4)
		p.z = clampf(p.z, -20.4, -9.1)
		if p.y < 2.35 and p.z > -13.6:
			p.y += 1.15
		k.put(str(envoys().call("leaf_of_paper", k, i % 3)), Transform3D(Basis.from_euler(Vector3(rng.randf_range(-1.2, 1.2), -a + rng.randf_range(-0.5, 0.5), rng.randf_range(-0.7, 0.7))), p))
		if i % 3 != 0:
			k.tube("iron", PackedVector3Array([p + Vector3(0, 0.1, 0), Vector3(p.x, 4.9, p.z)]), 0.0009, 3)


static func _swallow(k: Cd) -> String:      # (flies to +z)
	if k.has_part("swallow"):
		return "swallow"
	var p := k.piece("swallow", 60.0)
	p.tube("vt.nv", PackedVector3Array([Vector3(0, 0, -0.085), Vector3(0, 0.002, -0.03), Vector3(0, 0.004, 0.03), Vector3(0, 0.008, 0.065), Vector3(0, 0.010, 0.085)]), [0.008, 0.021, 0.024, 0.019, 0.014], 10, true)
	p.ball("vt.nv", Vector3(0, 0.012, 0.092), 0.019, 10)
	p.ball("vt.or", Vector3(0, 0.003, 0.100), 0.013, 8)
	p.tube("obs", PackedVector3Array([Vector3(0, 0.011, 0.108), Vector3(0, 0.009, 0.120)]), [0.004, 0.0006], 5, true)
	for s: float in [-1.0, 1.0]:
		var a := PackedVector3Array([Vector3(s * 0.015, 0.012, 0.045), Vector3(s * 0.075, 0.050, 0.060), Vector3(s * 0.150, 0.072, 0.020), Vector3(s * 0.220, 0.070, -0.060)])
		var b := PackedVector3Array([Vector3(s * 0.015, 0.010, -0.035), Vector3(s * 0.070, 0.042, -0.020), Vector3(s * 0.130, 0.064, -0.030), Vector3(s * 0.218, 0.070, -0.066)])
		for i in 3:
			for f: float in [1.0, -1.0]:
				p.quad("vt.nv" if f > 0.0 else "vt.cm", a[i], a[i + 1], b[i + 1], b[i], Vector3(0, f, 0))
		for f: float in [1.0, -1.0]:
			p.face("vt.nv", PackedVector3Array([Vector3(s * 0.002, 0, -0.07), Vector3(s * 0.016, 0, -0.10), Vector3(s * 0.042, 0.002, -0.185), Vector3(s * 0.010, 0, -0.115)]), Vector3(0, f, 0))
	return "swallow"


# ------------------------------------------------------------------ the Lizardmen: they have never come; it is made up for them every evening
const POOL := [-17.6, 12.7, -10.2, 18.5]            # (x0, z0, x1, z1)


static func wet(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.wet", {"bands": [[0.0, 0.30, "cu.gr", 0.02], [0.30, 3.30, "rf.cel"], [3.30, 3.42, "gz.go", 0.03], [3.42, 99.0, "ta.#1d4a3a"]], "door": {"g": {"head": "flat", "orders": [[0.16, -0.05, "gz.gr"], [0.05, 0.0, "gilt"]], "rev": "gz.gr", "h": 2.6}},
		"ceil": {"k": "beams", "beam": "bamb", "bracket": "bamb", "gold": "rope", "gap": 0.9, "board": "reedm", "h": 0.16, "w": 0.16}},
		{"win": {2: [{"x": 0.0, "y": 3.60, "w": 5.4, "h": 0.55, "head": "flat", "orders": [[0.08, -0.03, "gz.gr"]], "rev": "gz.gr", "deep": 0.6, "fill": "gl.frost", "fill_d": 0.3, "sill": "", "lamp": [Color(0.80, 1.0, 0.88), 2.6, 14.0, 0.8]}]}})
	var b := Cd.rect2(POOL[0], POOL[1], POOL[2], POOL[3])
	for q: PackedVector2Array in Rooms.cut(r["poly"], [Cd.inset(b, -0.34)]):
		k.flat("cu.#9db59c", q, 0.0, true)
		k.sol_floor(q, 0.0)
	# the pool: a hand and a half of kerb, two steps in, warm as blood (theirs)
	k.band("gz.gr", Cd.inset(b, -0.34), b, 0.20, true)
	for q: Array in [[Cd.inset(b, -0.34), true, 0.0], [b, false, -0.75]]:
		var l: PackedVector2Array = q[0]
		for i in 4:
			var a := l[i]
			var c := l[(i + 1) % 4]
			var m := (a + c) * 0.5 - v2((float(POOL[0]) + float(POOL[2])) * 0.5, (float(POOL[1]) + float(POOL[3])) * 0.5)
			var n := Vector3(signf(m.x) if absf(m.x) > 3.0 and absf(a.x - c.x) < 0.01 else 0.0, 0, signf(m.y) if absf(a.y - c.y) < 0.01 else 0.0) * (1.0 if q[1] else -1.0)
			k.quad("rf.cel" if not q[1] else "gz.gr", Vector3(a.x, q[2], a.y), Vector3(c.x, q[2], c.y), Vector3(c.x, 0.20, c.y), Vector3(a.x, 0.20, a.y), n)
	var o := Cd.inset(b, -0.34)
	k.sol_box(o[0].x, 0, o[0].y, o[1].x, 0.20, b[0].y)
	k.sol_box(o[0].x, 0, b[2].y, o[1].x, 0.20, o[2].y)
	k.sol_box(o[0].x, 0, b[0].y, b[0].x, 0.20, b[2].y)
	k.sol_box(b[1].x, 0, b[0].y, o[1].x, 0.20, b[2].y)
	k.sol_box(o[0].x, 0.2, o[0].y, o[1].x, 1.0, o[2].y)      # (nobody is to go in: it is reserved)
	k.flat("wa.foe", b, 0.09, true)
	for q: Vector2 in [v2(-15.6, 14.4), v2(-12.4, 16.6)]:
		Garden.steam(z, Vector3(q.x, 0.3, q.y), 4.0, {"n": 16, "size": 2.4, "up": 0.28, "a": 0.10, "life": 7.0, "col": Color(0.80, 1.0, 0.88), "far": 30.0})
	for q: Array in [[-16.9, 13.3, 0.46], [-16.2, 13.0, 0.32], [-10.8, 17.7, 0.42], [-11.5, 18.0, 0.30], [-10.9, 16.9, 0.26]]:      # leaves on it
		k.push(Transform3D(Basis(Vector3.UP, float(q[0]) * 3.0), Vector3(q[0], 0.10, q[1])))
		var pad := PackedVector2Array()
		for i in 19:
			var a := 0.22 + (TAU - 0.44) * i / 18.0
			pad.append(v2(cos(a), sin(a)) * float(q[2]))
		pad.append(Vector2.ZERO)
		k.flat("rp.gr", pad, 0.004, true)
		k.pop()
	# lamps low on the walls, green and gold, as light comes through leaves
	for q: Array in [[-8.6, 9.0, 1.0], [-17.4, 9.0, 1.0]]:
		k.put(Parts.glass_lamp(k, 2.6, 0.9, "g.amber", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.85, float(q[1]) + 0.9)))
		z.omni(Vector3(q[0], 2.1, float(q[1]) + 0.9), WARM, 1.5, 8.5, {"gi": 1.4, "fog": 0.2, "role": "eve", "by": 0.7})
	# a sun of brass over a warmed stone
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
	k.tube("brass", PackedVector3Array([Vector3(S.x, 4.9, S.y), Vector3(S.x, 3.72, S.y)]), 0.02, 7)
	k.push(Transform3D(Basis.IDENTITY, Vector3(S.x, 2.72, S.y)))
	k.lathe("gbeat", PackedVector2Array([v2(0.98, 0.0), v2(0.92, 0.32), v2(0.70, 0.66), v2(0.36, 0.90), v2(0.0, 1.0)]), 40)
	k.lathe("gilt", PackedVector2Array([v2(0.96, 0.0), v2(0.90, 0.31), v2(0.68, 0.64), v2(0.35, 0.87), v2(0.0, 0.965)]), 40, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([v2(0.95, -0.02), v2(1.01, -0.015), v2(1.02, 0.02), v2(0.97, 0.03)]), 40)
	k.flat("g.ember", Cd.ring(28, 0.52), 0.42, false)
	for i in 12:
		k.push(Transform3D(Basis(Vector3.UP, TAU * i / 12.0), Vector3.ZERO))
		k.lathe_at("gilt", v2(1.0, 0.0), PackedVector2Array([v2(0.05, 0.0), v2(0.04, 0.03), v2(0.0, 0.06)]), 8)
		k.pop()
	k.pop()
	z.spot(Vector3(S.x, 3.35, S.y), Vector3(S.x + 0.05, 0.0, S.y), Color(1.0, 0.50, 0.17), 16.0, 6.5, 47.0, {"gi": 1.5, "fog": 1.5, "edge": 0.8, "spec": 0.6})
	z.omni(Vector3(S.x + 0.2, 1.9, S.y), Color(1.0, 0.46, 0.15), 0.8, 7.0, {"gi": 0.8, "fog": 0.3})
	_sand_bed(z, k)
	# a chair for somebody with a tail; the book he is asked to sign; three-toed slippers; eggs, a dozen
	k.put(_tail_chair(k), Transform3D(Basis(Vector3.UP, -0.5), Vector3(-8.0, 0.0, 10.6)))
	k.sol_box(-8.5, 0, 10.1, -7.5, 1.3, 11.1)
	k.put(_lectern(k), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.2), Vector3(-10.9, 0.0, 10.3)))
	k.sol_box(-11.2, 0, 10.0, -10.6, 1.1, 10.6)
	k.put(str(envoys().call("_clog", k, 5)), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.4, 0.0, 10.9)))
	k.put(Parts.tray_table(k, 0.40, 0.52, "copr"), Transform3D(Basis.IDENTITY, Vector3(-6.4, 0.0, 10.4)))
	k.sol_cyl(Vector3(-6.4, 0, 10.4), 0.40, 0.52)
	k.lathe_at("gz.gr", v2(-6.4, 10.4), PackedVector2Array([v2(0.0, 0.525), v2(0.13, 0.525), v2(0.27, 0.60), v2(0.31, 0.68), v2(0.295, 0.68), v2(0.25, 0.61), v2(0.0, 0.56)]), 28)
	for i in 12:
		var a := TAU * i / 7.0
		var q := 0.17 if i < 7 else 0.085
		if i < 11:
			k.ball(["pt.cm", "pt.wh", "pt.#cfe0d0"][i % 3], Vector3(-6.4 + cos(a) * q, 0.635 + (0.0 if i < 7 else 0.055), 10.4 + sin(a) * q), 0.052, 10, 1.25)
	# towels: the one with the slit is his
	Sets.on(z, r, 0, func(L: float) -> void:
		for q: Array in [[-L * 0.5 + 1.0, 1.7, "tow"], [L * 0.5 - 4.2, 1.7, ""]]:
			k.tube("brass", PackedVector3Array([Vector3(q[0], q[1], 0.16), Vector3(float(q[0]) + 2.6, q[1], 0.16)]), 0.020, 8, true)
			for x: float in [float(q[0]) + 0.1, float(q[0]) + 2.5]:
				k.tube("brass", PackedVector3Array([Vector3(x, q[1], 0.0), Vector3(x, q[1], 0.16)]), 0.014, 6)
		var x0 := -L * 0.5 + 1.2      # (two lengths and between them the way for the tail)
		for s: float in [0.0, 1.0]:
			Parts.cloth(k, "mu.gr", 0.95, 1.35, 12, 14, func(u: float, v: float) -> Vector3:
				return Vector3(x0 + s * 1.12 + u * 0.95, 1.72 - v * 1.05, 0.175 + 0.02 * sin(u * 9.0 + s) + 0.02 * v), true, true)
			k.bx("mu.go", x0 + s * 1.12 + 0.02, 0.76, 0.17, x0 + s * 1.12 + 0.93, 0.80, 0.225, 0.0)
		Parts.cloth(k, "mu.gr", 2.07, 0.34, 20, 6, func(u: float, v: float) -> Vector3:
			return Vector3(x0 + u * 2.07, 1.735 - v * 0.30, 0.188 + 0.02 * sin(u * 19.0)), true, true)
		# what it is really for: a slot in a brass plate, a bell the size of a bucket
		k.lathe_z("gbeat", Vector3(1.9, 1.62, 0.0), 0.30, 0.03, 32)
		k.bx("obs", 1.70, 1.60, 0.03, 2.10, 1.64, 0.034, 0.0)
		k.mould("gilt", Cd.moved(Cd.ring(32, 0.30), v2(1.9, 1.62)), Cd.prof_flat(-0.02, 0.05, 0.05, 0.01), true)
		k.bx("iron", 2.62, 2.75, 0.0, 2.70, 2.81, 0.42, 0.004)
		k.push(Transform3D(Basis.IDENTITY, Vector3(2.66, 2.32, 0.34)))
		k.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.24, -0.02), v2(0.25, 0.02), v2(0.19, 0.12), v2(0.14, 0.30), v2(0.08, 0.40), v2(0.0, 0.42)]), 28)
		k.tube("sk.cr", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0.02, -0.5, 0.01), Vector3(0, -1.0, 0)]), 0.014, 7, true)
		Parts.tassel(k, "vt.cr", Vector3(0, -1.0, 0), 2.4)
		k.pop())
	# (they cannot abide clocks: this one has been given a hood)
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.lathe_z("maho", Vector3(-3.2, 2.35, 0.0), 0.40, 0.12, 32)
		Parts.cloth(k, "da.gr", 1.1, 1.15, 20, 16, func(u: float, v: float) -> Vector3:
			var x := (u - 0.5) * 1.08
			var top := 2.35 + sqrt(maxf(0.0, 0.176 - minf(x * x, 0.176))) + 0.02
			var y := top - v * (top - 1.80)
			var bulge := 0.15 * sqrt(maxf(0.0, 1.0 - pow((v2(x, y - 2.35).length()) / 0.62, 4.0))) + 0.02
			return Vector3(x * lerpf(0.86, 1.0, v), y, bulge + 0.022 * sin(u * TAU * 5.0) * v), true, true))
	# reeds
	var g: Object = z.grow()
	for q: Array in [[-20.4, 20.35, -5.8, 20.35], [-20.35, 18.2, -20.35, 20.0]]:
		var a := v2(q[0], q[1])
		var c := v2(q[2], q[3])
		var n := ceili(a.distance_to(c) / 0.36)
		for i in n + 1:
			var p := a.lerp(c, float(i) / n)
			g.call("put", ["thule.go", "cane", "thule.vi", "cane", "iris"][i % 5], Vector3(p.x, 0.40, p.y), INF, 1.25 + 0.25 * sin(i * 2.7))
	for q: Array in [[-20.9, 19.95, -5.1, 20.9], [-20.9, 17.9, -19.95, 19.95]]:
		k.bx("gz.gr", q[0], 0.0, q[1], q[2], 0.46, q[3], 0.02, "t")
		k.flat("soil", Cd.rect2(float(q[0]) + 0.02, float(q[1]) + 0.02, float(q[2]) - 0.02, float(q[3]) - 0.02), 0.40, true)
		k.sol_box(q[0], 0, q[1], q[2], 0.46, q[3])
	z.probe(Vector3(-13.0, 2.4, 14.7), Vector3(16.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.wet.pool", "p": Vector3(-13.9, 0.3, 12.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.wet.book", "p": Vector3(-10.9, 1.1, 10.3), "kind": "read", "reach": 2.2})
	z.thing({"id": "envoys.wet.chair", "p": Vector3(-8.0, 0.6, 10.6), "kind": "sit", "reach": 2.2})
	z.thing({"id": "envoys.wet.bed", "p": Vector3(-7.2, 0.4, 15.6), "kind": "look", "reach": 3.2})
	z.thing({"id": "envoys.wet.bell", "p": Vector3(-10.4, 1.6, 8.8), "kind": "use", "reach": 2.4})
	z.thing({"id": "envoys.wet.eggs", "p": Vector3(-6.4, 0.7, 10.4), "kind": "take", "reach": 2.2})
	z.thing({"id": "envoys.wet.clock", "p": Vector3(-5.3, 2.3, 11.5), "kind": "look", "reach": 3.0})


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
	k.tube("maho", PackedVector3Array([Vector3(w + 0.10, 0.44, 2.9), Vector3(w + 0.20, 1.75, 2.2)]), 0.018, 7, true)      # the rake
	k.bx("maho", w + 0.02, 0.42, 2.62, w + 0.10, 0.48, 3.12, 0.004)
	k.pop()
	z.omni(Vector3(c.x + 1.2, 1.25, c.y + 2.2), WARM, 1.1, 6.0, {"gi": 1.0, "fog": 0.3, "shadow": true})      # (low: so that one sees who is expected)
	k.put(Parts.glass_lamp(k, 3.5, 1.0, "g.lime", "brass"), Transform3D(Basis.IDENTITY, Vector3(c.x + 1.2, 4.85, c.y + 2.2)))


static func _tail_chair(k: Cd) -> String:
	if k.has_part("tail_chair"):
		return "tail_chair"
	var p := k.piece("tail_chair")
	for s: float in [-1.0, 1.0]:
		p.bx("lq.gr", s * 0.42 - 0.05, 0.0, 0.30, s * 0.42 + 0.05, 0.86, 0.40, 0.01)
		p.bx("lq.gr", s * 0.42 - 0.05, 0.0, -0.44, s * 0.42 + 0.05, 1.62, -0.34, 0.01)
		p.bx("lq.gr", s * 0.42 - 0.06, 0.80, -0.36, s * 0.42 + 0.06, 0.88, 0.46, 0.012)
		p.ball("gilt", Vector3(s * 0.42, 1.68, -0.39), 0.06, 12)
		p.ball("gilt", Vector3(s * 0.42, 0.84, 0.47), 0.05, 12)
	p.bx("lq.gr", -0.42, 0.44, -0.36, 0.42, 0.52, 0.40, 0.008)
	p.bx("vt.gr", -0.38, 0.52, -0.30, 0.38, 0.60, 0.38, 0.03)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.56, -0.38)))
	var hole := Cd.moved(Cd.ring(24, 0.19), v2(0, 0.26))
	p.skin("lq.gr", -0.38, 0.38, 0.0, 1.0, [hole], 0.0)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.03)))
	p.skin("lq.gr", -0.38, 0.38, 0.0, 1.0, [hole], 0.0)
	p.pop()
	p.mould("gilt", hole, Cd.prof_flat(0.0, 0.05, 0.03, 0.008), true)
	p.pop()
	p.bx("lq.gr", -0.42, 1.52, -0.44, 0.42, 1.66, -0.34, 0.01)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.95)))      # and a stool behind it, for the tail
	for q: Array in [[-0.16, -0.16], [0.16, -0.16], [-0.16, 0.16], [0.16, 0.16]]:
		p.bx("lq.gr", q[0] - 0.025, 0.0, float(q[1]) - 0.025, q[0] + 0.025, 0.50, float(q[1]) + 0.025, 0.0)
	p.bx("lq.gr", -0.20, 0.50, -0.20, 0.20, 0.55, 0.20, 0.006)
	p.put_flat(Parts.cushion(k, "vt.gr", 0.40, 0.40, 0.13, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0.55, 0)), k)
	p.pop()
	return "tail_chair"


static func _lectern(k: Cd) -> String:      # with the guests' book on it: four hundred years, and not a name
	if k.has_part("guest_book"):
		return "guest_book"
	var p := k.piece("guest_book")
	p.lathe("lq.gr", PackedVector2Array([v2(0.0, 0.0), v2(0.24, 0.0), v2(0.24, 0.04), v2(0.06, 0.10), v2(0.045, 0.5), v2(0.07, 0.90), v2(0.0, 0.92)]), 18)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0, 0.98, 0)))
	p.bx("lq.gr", -0.32, -0.03, -0.22, 0.32, 0.0, 0.22, 0.006)
	p.bx("le.gr", -0.29, 0.0, -0.20, 0.29, 0.012, 0.20, 0.003)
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


# ------------------------------------------------------------------ Dalab: they are green, so they will want planting
const POTS := [[-0.75, 17.6], [4.0, 18.0]]


static func god(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.god", {"bands": [[0.0, 0.40, "terr", 0.03], [0.40, 4.66, "pt.#e7efc6"], [4.66, 4.76, "wd.gr", 0.03], [4.76, 99.0, "pt.#a9d8e4"]], "door": {"g": {"head": "flat", "orders": [[0.15, -0.04, "wd.gr"]], "rev": "wd.gr", "h": 2.4}}},
		{"win": {2: [{"x": 0.0, "y": 1.3, "w": 1.5, "h": 1.9, "head": "round", "orders": [[0.13, -0.03, "wd.gr"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "terr", "lamp": [DAY, 1.1, 9.0, 0.6]}]}})
	k.sol_floor(r["poly"], 0.0)
	k.flat("lawn", r["poly"], 0.0, true)
	var c := v2(1.6, 12.0)
	# the ceiling is sky, and in it, open, the eye they answer to. At noon it looks at the beds
	var eye := PackedVector2Array([v2(c.x - 1.8, c.y - 1.0), v2(c.x + 1.8, c.y - 1.0), v2(c.x + 1.8, c.y + 1.0), v2(c.x - 1.8, c.y + 1.0)])
	Rooms.flat_hole(k, "pt.#a9d8e4", r["top"], eye, 5.0, false)
	Rooms.shade_top(z, r["poly"], 5.7)
	k.panel("gl.eye", Vector3(c.x + 1.8, 5.30, c.y + 1.0), Vector3(c.x - 1.8, 5.30, c.y + 1.0), Vector3(c.x - 1.8, 5.30, c.y - 1.0), Vector3(c.x + 1.8, 5.30, c.y - 1.0), Vector3.DOWN)
	k.sweep("gilt", eye, PackedVector2Array([v2(0.10, 0.02), v2(0.12, -0.05), v2(0.02, -0.09), v2(-0.02, -0.06), v2(-0.02, 0.02)]), 5.0, {"closed": true})
	for i in 4:
		var a := eye[i]
		var b := eye[(i + 1) % 4]
		var n := c - (a + b) * 0.5
		k.quad("wd.gr", Vector3(a.x, 5.0, a.y), Vector3(b.x, 5.0, b.y), Vector3(b.x, 5.32, b.y), Vector3(a.x, 5.32, a.y), Vector3(n.x, 0, n.y).normalized())
	z.glass_sun("Eye", Transform3D(Basis(Vector3.RIGHT, Vector3(0, 0, -1), Vector3.DOWN), Vector3(c.x, 5.28, c.y)), 3.6, 2.0, "gl_eye", 95.0, Vector3(-3.8, 0, 8.4), Vector3(7.0, 5.0, 21.0), {"k": 0.010, "back": 1.4, "back_r": 9.0, "floor": 0.0})
	z.area(Vector3(c.x, 5.22, c.y), Vector3.DOWN, 3.4, 1.8, Color(1.0, 0.92, 0.62), 0.9, 9.0, {"role": "day", "gi": 1.2, "fog": 0.8})
	for j in 2:
		_flowerpot(z, k, v2(POTS[j][0], POTS[j][1]), j)
	# cans on pulleys: one pulls, it rains
	k.tube("wd.gr", PackedVector3Array([Vector3(-3.7, 4.15, 17.9), Vector3(6.9, 4.15, 17.9)]), 0.045, 9, true)
	for j in 2:
		for i in 3:
			var x: float = POTS[j][0] + (i - 1) * 0.62
			k.lathe_z("iron", Vector3(x, 4.10, 17.93), 0.07, 0.035, 14)
			k.tube("rope", PackedVector3Array([Vector3(x - 0.06, 4.10, 17.95), Vector3(x - 0.06, 3.52 + 0.10 * (i % 2), 17.95)]), 0.008, 5)
			k.push(Transform3D(Basis(Vector3.UP, 0.7 + i * 0.9) * Basis(Vector3.BACK, -0.62 if i == 1 else -0.12), Vector3(x - 0.06, 3.06 + 0.10 * (i % 2), 17.95)))
			k.put(can(k), Transform3D.IDENTITY)
			k.pop()
		k.tube("rope", PackedVector3Array([Vector3(float(POTS[j][0]) + 0.9, 4.06, 17.95), Vector3(float(POTS[j][0]) + 1.12, 2.4, 17.7), Vector3(float(POTS[j][0]) + 1.18, 1.35, 17.4)]), 0.009, 6, true)
		Parts.tassel(k, "vt.gr", Vector3(float(POTS[j][0]) + 1.18, 1.37, 17.4), 1.6)
	Sets.on(z, r, 1, func(_L: float) -> void: _fare(k))
	# trellis, and what climbs on it
	var g: Object = z.grow()
	for e: int in [1, 3]:
		Sets.on(z, r, e, func(L: float) -> void:
			for q: Array in ([[-L * 0.5 + 0.5, -2.4], [2.6, L * 0.5 - 0.5]] if e == 1 else [[-L * 0.5 + 0.5, L * 0.5 - 0.5]]):
				var a: float = q[0]
				var b: float = q[1]
				var n := maxi(1, roundi((b - a) / 0.5))
				for i in n + 1:
					var x := lerpf(a, b, float(i) / n)
					k.bx("wd.gr", x - 0.014, 0.42, 0.03, x + 0.014, 4.3, 0.05, 0.0)
				for i in 9:
					k.bx("wd.gr", a, 0.62 + 0.45 * i, 0.05, b, 0.648 + 0.45 * i, 0.065, 0.0)
				for i in maxi(1, n / 3):
					var x := lerpf(a + 0.5, b - 0.5, (i + 0.5) / maxi(1, n / 3))
					g.call("climb", k.xf, PackedVector2Array([v2(x, 0.3), v2(x + 0.35 * sin(i * 2.0), 1.7), v2(x - 0.3, 3.0), v2(x + 0.25, 4.2)]), 0.55, ["trumpetflower", "boon.wh", "sprig", "boon.go"][i % 4] if e == 3 else ["sprig", "boon.sf"][i % 2], {"gap": 0.24, "share": 0.35, "deep": 0.16}))
	var rng := RandomNumberGenerator.new()      # the floor is mown on Tarsdays, round the flowers: one does not mow what may be somebody's cousin
	rng.seed = 77
	for q: Array in [["daisy", -2.2, 11.0, 0.9, 17], ["clover", 2.2, 9.9, 1.1, 24], ["daisy", 5.4, 12.6, 0.8, 14], ["dande", 0.4, 14.9, 1.3, 9], ["clover", -2.9, 14.6, 0.6, 12], ["daisy", 1.7, 19.6, 0.9, 15], ["dande", 5.9, 15.6, 0.7, 5], ["clover", -0.6, 9.4, 0.6, 9]]:
		for i in int(q[4]):
			var t := rng.randf() * TAU
			var d := float(q[3]) * sqrt(rng.randf())
			var p := v2(float(q[1]) + cos(t) * d, float(q[2]) + sin(t) * d * 0.8)
			if p.distance_to(v2(POTS[0][0], POTS[0][1])) < 1.45 or p.distance_to(v2(POTS[1][0], POTS[1][1])) < 1.45 or p.x < -3.5 or p.x > 6.8 or p.y < 8.7 or p.y > 20.7:
				continue
			g.call("put", q[0], Vector3(p.x, -0.02, p.y), INF, rng.randf_range(0.42, 0.66))
	# manure, with a bow on it; a rake; a spade; gloves are not needed
	k.put(Shed.sack(k, 1), Transform3D(Basis(Vector3.UP, 0.4), Vector3(5.9, 0.0, 10.2)))
	k.sol_cyl(Vector3(5.9, 0, 10.2), 0.42, 0.9)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.BACK, s * 0.5), Vector3(5.9, 0.98, 10.28)))
		k.ball("sk.pk", Vector3(s * 0.13, 0.0, 0.0), 0.10, 12, 0.6)
		k.quad("sk.pk", Vector3(-0.03 + s * 0.05, -0.34, 0.05), Vector3(0.05 + s * 0.05, -0.32, 0.06), Vector3(0.04, 0, 0.02), Vector3(-0.04, 0, 0.02), Vector3(0, 0, 1))
		k.pop()
	k.ball("sk.pk", Vector3(5.9, 0.98, 10.28), 0.045, 9)
	for q: Array in [[-3.45, 10.0], [-3.45, 10.5]]:
		k.tube("maho", PackedVector3Array([Vector3(float(q[0]) + 0.30, 0.02, q[1]), Vector3(q[0], 1.62, q[1])]), 0.017, 7, true)
	k.bx("iron", -3.24, 0.0, 9.78, -3.12, 0.06, 10.22, 0.0)
	k.bx("iron", -3.22, 0.0, 10.38, -3.13, 0.30, 10.62, 0.0)
	z.omni(Vector3(1.6, 3.2, 14.0), WARM, 1.1, 10.0, {"role": "eve", "by": 0.0, "gi": 1.3, "fog": 0.4})
	z.probe(Vector3(1.6, 2.5, 14.7), Vector3(11.0, 5.4, 12.8), {"interior": true, "box": true, "off": Vector3(0, -0.7, -2.5)})
	z.thing({"id": "envoys.god.eye", "p": Vector3(c.x, 4.6, c.y), "kind": "look", "reach": 6.0})
	z.thing({"id": "envoys.god.pot", "p": Vector3(POTS[0][0], 1.1, POTS[0][1]), "kind": "sit", "reach": 2.8})
	z.thing({"id": "envoys.god.tag", "p": Vector3(float(POTS[1][0]) - 0.95, 1.2, float(POTS[1][1]) - 0.95), "kind": "read", "reach": 2.2})
	z.thing({"id": "envoys.god.cans", "p": Vector3(0.45, 1.5, 17.3), "kind": "use", "reach": 2.2})
	z.thing({"id": "envoys.god.fare", "p": Vector3(6.8, 1.9, 14.7), "kind": "read", "reach": 3.2})
	z.thing({"id": "envoys.god.gift", "p": Vector3(5.9, 0.9, 10.2), "kind": "look", "reach": 2.2})


static func can(k: Cd) -> String:      # hangs by its handle at y 0.46
	if k.has_part("water_can"):
		return "water_can"
	var p := k.piece("water_can", 60.0)
	p.lathe("copr", PackedVector2Array([v2(0.0, 0.0), v2(0.125, 0.0), v2(0.130, 0.02), v2(0.115, 0.22), v2(0.105, 0.25), v2(0.09, 0.25), v2(0.10, 0.21), v2(0.0, 0.20)]), 22)
	p.tube("copr", PackedVector3Array([Vector3(0.11, 0.05, 0), Vector3(0.20, 0.12, 0), Vector3(0.32, 0.27, 0)]), [0.028, 0.020, 0.014], 9, true)
	p.push(Transform3D(Basis(Vector3.BACK, -0.72), Vector3(0.325, 0.275, 0)))
	p.lathe("brass", PackedVector2Array([v2(0.014, -0.02), v2(0.055, 0.05), v2(0.055, 0.058), v2(0.0, 0.070)]), 16)
	p.pop()
	p.tube("brass", PackedVector3Array([Vector3(-0.105, 0.23, 0), Vector3(-0.07, 0.40, 0), Vector3(0.0, 0.46, 0), Vector3(0.07, 0.40, 0), Vector3(0.10, 0.24, 0)]), 0.010, 7)
	p.tube("brass", PackedVector3Array([Vector3(-0.118, 0.20, 0), Vector3(-0.20, 0.17, 0), Vector3(-0.19, 0.07, 0), Vector3(-0.125, 0.04, 0)]), 0.010, 7)
	return "water_can"


## a flower pot one sleeps in: good soil, a leaf to pull over oneself, a stake with one's picture on it and how much water one gets
static func _flowerpot(z: Node3D, k: Cd, c: Vector2, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -0.35 if j == 0 else 0.45), Vector3(c.x, 0, c.y)))
	k.lathe("terr", PackedVector2Array([v2(0.0, 0.0), v2(0.98, 0.0), v2(1.00, 0.03), v2(1.17, 0.52), v2(1.17, 0.54)]), 48)
	k.lathe("terr", PackedVector2Array([v2(1.17, 0.52), v2(1.30, 0.52), v2(1.33, 0.55), v2(1.35, 0.78), v2(1.32, 0.81), v2(1.22, 0.81), v2(1.19, 0.78), v2(1.18, 0.66)]), 48)
	k.lathe("terr", PackedVector2Array([v2(0.0, 0.0), v2(1.38, 0.0), v2(1.42, 0.05), v2(1.38, 0.06), v2(1.10, 0.032), v2(0.95, 0.032)]), 48)
	k.sol_cyl(Vector3.ZERO, 1.35, 0.8)
	var rows: Array = []      # the soil, dug over, with a place in it for one
	for i in 11:
		var row := PackedVector3Array()
		var q := 1.0 - i / 10.0
		for h in 41:
			var a := TAU * h / 40.0
			var p := v2(cos(a), sin(a)) * 1.20 * q
			var lie := 1.0 - smoothstep(0.75, 1.0, maxf(absf(p.x) / 0.52, absf(p.y) / 1.02))
			row.append(Vector3(p.x, 0.69 + 0.05 * sin(p.x * 11.0 + p.y * 4.0) * sin(p.y * 9.0) * (1.0 - lie) + 0.07 * (1.0 - q * q) - 0.10 * lie, p.y))
		rows.append(row)
	k.sheet("till", rows, false, -1.0)
	k.put(Parts.cushion(k, "vt.gr", 0.62, 0.40, 0.15, "wd.gr"), Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.71, -0.74)))
	# the blanket is a leaf
	var leaf: Array = []
	for i in 21:
		var t := i / 20.0
		var w := 0.78 * pow(sin(PI * clampf(t * 0.93 + 0.05, 0.0, 1.0)), 0.7)
		var row := PackedVector3Array()
		for h in 15:
			var u := h / 7.0 - 1.0
			row.append(Vector3(u * w, 0.80 + 0.045 * (1.0 - absf(u)) - 0.09 * u * u + 0.018 * cos((absf(u) * 7.0 + t * 15.0)) * absf(u) + (0.13 * pow(maxf(0.0, t - 0.86) / 0.14, 2.0)), -0.42 + 1.42 * t))
		leaf.append(row)
	k.sheet("vt.#4f9a3a" if j == 0 else "vt.#2f7d4e", leaf, false, -1.0, true)
	k.tube("vt.li", PackedVector3Array([Vector3(0, 0.853, -0.40), Vector3(0, 0.855, 0.3), Vector3(0, 0.86, 0.80), Vector3(0, 0.99, 1.02), Vector3(0.02, 1.05, 1.16)]), [0.008, 0.013, 0.016, 0.018, 0.020], 8, true)
	# the stake
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.1) * Basis(Vector3.RIGHT, 0.10), Vector3(0.86, 0.60, -0.62)))
	k.bx("plank", -0.035, 0.0, -0.012, 0.035, 0.90, 0.012, 0.0)
	k.bx("cal", -0.20, 0.44, 0.012, 0.20, 0.98, 0.026, 0.004)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.44, 0.027)))
	k.plate("pt.gr", Cd.moved(Cd.ring(14, 0.050), v2(-0.09, 0.41)), 0.001)
	k.plate("pt.gr", PackedVector2Array([v2(-0.125, 0.16), v2(-0.115, 0.33), v2(-0.065, 0.33), v2(-0.055, 0.16)]), 0.001)
	k.plate("terr", PackedVector2Array([v2(-0.14, 0.05), v2(-0.155, 0.16), v2(-0.025, 0.16), v2(-0.04, 0.05)]), 0.001)
	k.plate("gilt", Cd.moved(Cd.ring(12, 0.035), v2(0.10, 0.43)), 0.001)
	for i in 3 + j:
		k.plate("pt.bl", Cd.moved(Cd.outline("almond", 0.035, 0.07, 5), v2(0.06 + 0.055 * (i % 3), 0.24 - 0.10 * (i / 3))), 0.001)
	k.pop()
	k.pop()
	k.pop()
	k.put(can(k), Transform3D(Basis(Vector3.UP, 2.0 + j), Vector3(c.x - 1.7, 0.0, c.y - 0.7)))
	z.omni(Vector3(c.x, 1.9, c.y), WARM, 0.35, 3.5, {"role": "eve", "by": 0.0, "gi": 0.6, "fog": 0.0})


## the bill of fare: light, in five sizes; water, still or from above; and earth, which is what the house recommends
static func _fare(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 1.15, 0.02)))
	k.plate("cu.bk", PackedVector2Array([v2(-0.95, 0.0), v2(-0.95, 2.0), v2(0.95, 2.0), v2(0.95, 0.0)]), 0.02)
	k.mould("wd.gr", PackedVector2Array([v2(0.95, 0.0), v2(0.95, 2.0), v2(-0.95, 2.0), v2(-0.95, 0.0)]), Cd.prof_flat(0.0, 0.11, 0.05, 0.012), true)
	for i in 5:
		var y := 1.72 - 0.25 * i
		var R := 0.10 - 0.013 * i
		k.plate("pt.go", Cd.moved(Cd.ring(16, R * 0.62), v2(-0.62, y)), 0.023)
		for q in 10:
			var d := v2(cos(TAU * q / 10.0), sin(TAU * q / 10.0))
			var e := v2(-d.y, d.x) * 0.006
			k.plate("pt.go", PackedVector2Array([v2(-0.62, y) + d * R * 0.75 - e, v2(-0.62, y) + d * R * 1.15, v2(-0.62, y) + d * R * 0.75 + e]), 0.023)
		for q in 5 - i:
			k.plate("pt.wh", Cd.moved(Cd.ring(8, 0.014), v2(0.30 + 0.075 * q, y)), 0.023)
	for i in 3:
		k.plate("pt.tq", Cd.moved(Cd.outline("almond", 0.07, 0.13, 6), v2(-0.72 + 0.10 * i, 0.38)), 0.023)
	for q in 2:
		k.plate("pt.wh", Cd.moved(Cd.ring(8, 0.014), v2(0.30 + 0.075 * q, 0.44)), 0.023)
	k.plate("pt.br", PackedVector2Array([v2(-0.78, 0.13), v2(-0.62, 0.27), v2(-0.46, 0.13)]), 0.023)
	k.plate("pt.wh", Cd.moved(Cd.outline("star", 0.10, 0.10, 8), v2(-0.10, 0.14)), 0.023)
	k.plate("pt.wh", Cd.moved(Cd.ring(8, 0.014), v2(0.30, 0.19)), 0.023)
	k.bx("wd.gr", -0.95, -0.04, 0.0, 0.95, 0.0, 0.12, 0.004)
	k.bx("cal", 0.40, 0.0, 0.03, 0.50, 0.02, 0.05, 0.003)
	k.pop()


# ------------------------------------------------------------------ Voth: they have beetles, and are said to be fond of them
static func voth(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"w": 1.25, "h": 2.05, "y": 1.35, "head": "trap", "orders": [[0.15, -0.05, "gilt"], [0.05, 0.0, "ta.#2a0f4a"]], "rev": "ta.#2a0f4a", "deep": 0.6, "fill": "gl.loz", "fill_d": 0.30, "sill": "gilt", "lamp": [Color(0.86, 0.50, 1.0), 1.2, 9.0, 0.8]}
	var r := Rooms.dress(z, "envoys.voth", {"floor": {"key": "blk", "border": [[0.35, "ta.#2a0f4a"], [0.05, "gilt"]]}, "bands": [[0.0, 0.30, "gilt.2", 0.05], [0.30, 0.60, "ta.#2a0f4a", 0.03], [0.60, 4.45, "ta.#6b3a94"], [4.45, 4.62, "gilt.2", 0.04], [4.62, 99.0, "ta.#2a0f4a"]],
		"door": {"g": {"head": "flat", "orders": [[0.16, -0.06, "gilt"], [0.06, 0.0, "ta.#2a0f4a"]], "rev": "ta.#2a0f4a", "h": 2.4}}, "ceil": {"k": "flat", "key": "ta.#2a0f4a", "border": [[0.40, "ta.#4b2170"], [0.06, "gilt"]]}},
		{"win": {1: [pane.merged({"x": -2.9}), pane.merged({"x": 2.9})]}})
	k.sol_floor(r["poly"], 0.0)
	# lozenges in the floor
	for i in 5:
		for j in 7:
			var c := v2(13.1 + (i - 2) * 1.62, 14.7 + (j - 3) * 1.66)
			var l := PackedVector2Array([c + v2(0, -0.80), c + v2(0.78, 0), c + v2(0, 0.80), c + v2(-0.78, 0)])
			k.band("gilt", l, Cd.scaled(l, 0.955, c), 0.004, true)
			if (i + j) % 2 == 0:
				k.flat("cu.vi", Cd.scaled(l, 0.52, c), 0.004, true)
	# the sun they are so afraid for: it takes up most of the ceiling
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(13.1, 4.98, 14.4)))
	k.lathe_z("gbeat", Vector3.ZERO, 1.05, 0.14, 48)
	k.mould("gilt", Cd.ring(48, 1.05), Cd.prof_flat(-0.10, 0.13, 0.19, 0.02), true)
	for i in 24:
		var a := TAU * i / 24.0
		var L := 2.55 if i % 2 == 0 else 1.75
		var d := v2(cos(a), sin(a))
		var n := v2(-d.y, d.x)
		var ray := PackedVector2Array()
		for q in 9:
			var t := q / 8.0
			ray.append(d * lerpf(1.10, L, t) + n * (0.13 * (1.0 - t) + 0.055 * sin(t * TAU) * (1.0 if i % 2 else 0.0)))
		for q in range(7, -1, -1):
			var t := q / 8.0
			ray.append(d * lerpf(1.10, L, t) - n * (0.13 * (1.0 - t) - 0.055 * sin(t * TAU) * (1.0 if i % 2 else 0.0)))
		Parts.raised(k, "gilt", ray, 0.0, 0.06)
	for s: float in [-1.0, 1.0]:      # it is watching both beds
		k.ball("cal", Vector3(s * 0.36, 0.16, 0.12), 0.17, 18, 0.62)
		k.ball("pt.bk", Vector3(s * 0.40, 0.13, 0.24), 0.075, 12, 0.7)
		k.tube("gilt", PackedVector3Array([Vector3(s * 0.12, 0.30, 0.18), Vector3(s * 0.36, 0.42, 0.20), Vector3(s * 0.60, 0.30, 0.17)]), 0.035, 8, true)
	k.tube("gilt", PackedVector3Array([Vector3(0, 0.30, 0.16), Vector3(0.0, -0.10, 0.24), Vector3(-0.10, -0.16, 0.18)]), [0.03, 0.05, 0.03], 8, true)
	k.tube("lq.cr", PackedVector3Array([Vector3(-0.34, -0.42, 0.14), Vector3(-0.1, -0.38, 0.18), Vector3(0.1, -0.46, 0.18), Vector3(0.34, -0.42, 0.14)]), 0.045, 8, true)
	k.pop()
	z.omni(Vector3(13.1, 3.6, 14.4), Color(1.0, 0.80, 0.46), 3.0, 12.0, {"role": "eve", "by": 0.7, "gi": 1.5, "fog": 0.5})
	for q: Array in [[10.55, 16.9, 0.0], [15.65, 16.9, 0.0]]:
		k.put(_beetle(k), Transform3D(Basis(Vector3.UP, PI + q[2]), Vector3(q[0], 0, q[1])))
		k.sol_box(float(q[0]) - 0.95, 0, float(q[1]) - 1.7, float(q[0]) + 0.95, 0.95, float(q[1]) + 2.3)
	_altar(z, k, r)
	Sets.on(z, r, 3, func(_L: float) -> void:
		# the year, in lozenges; one is red
		for i in 7:
			for j in 7:
				var c := v2(-1.35 + 0.44 * i, 1.55 + 0.33 * j)
				var red := i == 4 and j == 2
				var l := PackedVector2Array([c + v2(0, -0.14), c + v2(-0.18, 0), c + v2(0, 0.14), c + v2(0.18, 0)])
				k.plate("lq.cr" if red else "gilt", l, 0.012)
				if red:
					k.mould("cal", Cd.moved(Cd.ring(24, 0.24), c), Cd.prof_flat(0.0, 0.03, 0.02, 0.005), true)
		k.put(Parts.arm_lamp(k, "g.violet", "gilt"), Transform3D(Basis.IDENTITY, Vector3(-3.4, 1.9, 0)))
		k.put(Parts.arm_lamp(k, "g.violet", "gilt"), Transform3D(Basis.IDENTITY, Vector3(3.4, 1.9, 0))))
	z.probe(Vector3(13.1, 2.5, 14.7), Vector3(10.0, 5.2, 12.8), {"interior": true, "box": true, "off": Vector3(0, -0.2, -2.4)})
	z.thing({"id": "envoys.voth.beetle", "p": Vector3(10.55, 0.9, 16.0), "kind": "sit", "reach": 3.0})
	z.thing({"id": "envoys.voth.sun", "p": Vector3(13.1, 4.4, 14.4), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.voth.knife", "p": Vector3(13.1, 1.3, 20.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "envoys.voth.year", "p": Vector3(8.4, 2.4, 14.7), "kind": "read", "reach": 3.4})


## a beetle one may lie on: its head to +z, 3.9 m with the horn, the bed in its back between the lifted wing cases
static func _beetle(k: Cd) -> String:
	if k.has_part("beetle_bed"):
		return "beetle_bed"
	var p := k.piece("beetle_bed")
	var body := func(s: float, half: float, y0: float, y1: float) -> PackedVector3Array:      # a ring of it at z
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			row.append(Vector3(cos(a) * half, lerpf(y0, y1, 0.5 + 0.5 * sin(a)), s))
		return row
	var rows: Array = []
	for i in 21:
		var t := i / 20.0
		var zz := lerpf(-2.05, 0.95, t)
		rows.append(body.call(zz, 0.86 * pow(sin(PI * clampf(0.07 + 0.80 * t, 0.0, 1.0)), 0.55), 0.24, 0.24 + 0.40 * pow(sin(PI * clampf(0.10 + 0.80 * t, 0.0, 1.0)), 0.6)))
	p.sheet("elyt", rows, false, 1.0)
	rows = []      # the shield behind the head
	for i in 13:
		var t := i / 12.0
		rows.append(body.call(lerpf(0.78, 1.52, t), lerpf(0.86, 0.50, t * t) * sqrt(sin(PI * clampf(0.12 + 0.76 * t, 0.0, 1.0))), 0.26, 0.40 + 0.52 * pow(sin(PI * clampf(0.10 + 0.72 * t, 0.0, 1.0)), 0.7)))
	p.sheet("elyt", rows, false, 1.0)
	rows = []      # the head, bent
	for i in 9:
		var t := i / 8.0
		rows.append(body.call(lerpf(1.42, 1.88, t), 0.40 * sqrt(sin(PI * clampf(0.16 + 0.80 * t, 0.0, 1.0))), 0.28 - 0.02 * t, 0.62 - 0.16 * t))
	p.sheet("elyt", rows, false, 1.0)
	for s: float in [-1.0, 1.0]:
		p.ball("gz.bk", Vector3(s * 0.33, 0.52, 1.62), 0.105, 14)
		p.tube("gilt", PackedVector3Array([Vector3(s * 0.18, 0.52, 1.78), Vector3(s * 0.34, 0.66, 1.98), Vector3(s * 0.50, 0.70, 2.12)]), [0.018, 0.013, 0.010], 7, true)
		for i in 3:
			p.push(Transform3D(Basis(Vector3.UP, s * (0.4 + 0.3 * i)), Vector3(s * 0.50, 0.70, 2.12)))
			p.ball("gilt", Vector3(0, 0, 0.07), 0.035, 8, 0.4)
			p.pop()
		for i in 3:      # legs of gold
			var z0 := 0.70 - 0.95 * i
			var out := 1.24 + 0.06 * (1 - absi(i - 1))
			var fz := z0 + (0.42 if i == 0 else 0.05 if i == 1 else -0.50)
			p.tube("gilt", PackedVector3Array([Vector3(s * 0.66, 0.34, z0), Vector3(s * 1.06, 0.62, (z0 + fz) * 0.5), Vector3(s * out, 0.06, fz)]), [0.075, 0.062, 0.028], 9, true)
			p.ball("gilt", Vector3(s * 1.06, 0.62, (z0 + fz) * 0.5), 0.078, 10)
			p.tube("gilt", PackedVector3Array([Vector3(s * out, 0.06, fz), Vector3(s * (out + 0.14), 0.02, fz + 0.08)]), [0.026, 0.006], 6, true)
			p.tube("gilt", PackedVector3Array([Vector3(s * out, 0.06, fz), Vector3(s * (out + 0.14), 0.02, fz - 0.06)]), [0.026, 0.006], 6, true)
		# a wing case, lifted
		p.push(Transform3D(Basis(Vector3.UP, s * 0.30) * Basis(Vector3.BACK, s * 0.62) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.40), Vector3(s * 0.30, 0.66, 0.86)))
		envoys().call("wing_case", p, 0.72, 2.75, s)
		p.pop()
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.62, 1.62), Vector3(0, 0.98, 1.92), Vector3(0, 1.42, 1.98), Vector3(0, 1.74, 1.78)]), [0.085, 0.068, 0.045, 0.012], 12, true)
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.88, 1.12), Vector3(0, 1.14, 1.34), Vector3(0, 1.36, 1.40)]), [0.075, 0.050, 0.010], 10, true)
	# the bed
	p.bx("vt.vi", -0.56, 0.52, -1.80, 0.56, 0.80, 0.62, 0.06)
	p.bx("da.go", -0.59, 0.80, -1.82, 0.59, 0.84, -0.20, 0.02)
	p.put_flat(Parts.cushion(k, "vt.pk", 0.78, 0.44, 0.17), Transform3D(Basis(Vector3.RIGHT, -0.15), Vector3(0, 0.80, 0.36)), k)
	p.put_flat(Parts.bolster(k, "da.vi", 0.11, 0.95), Transform3D(Basis.IDENTITY, Vector3(0, 0.80, 0.06)), k)
	return "beetle_bed"


## a dressing table: seven steps up to a glass, with a pomegranate, a comb and a knife (it is for the pomegranate)
static func _altar(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 2, func(_L: float) -> void:
		for i in 5:
			var w := 1.60 - 0.24 * i
			k.bx("ta.#4b2170" if i % 2 else "blk", -w, 0.20 * i, 0.0, w, 0.20 * (i + 1), 1.05 - 0.17 * i, 0.004, "b")
			k.bx("gilt", -w - 0.012, 0.20 * (i + 1) - 0.03, 0.0, w + 0.012, 0.20 * (i + 1) + 0.004, 1.062 - 0.17 * i, 0.003)
		k.sol_box(-1.6, 0, 0, 1.6, 1.0, 1.05)
		var c := v2(0, 2.02)
		k.lathe_z("mi", Vector3(c.x, c.y, 0.02), 0.62, 0.03, 40)
		k.mould("gilt", Cd.moved(Cd.ring(40, 0.62), c), Cd.prof_flat(-0.02, 0.10, 0.09, 0.02), true)
		for i in 16:
			var a := TAU * i / 16.0
			var d := v2(cos(a), sin(a))
			var e := v2(-d.y, d.x) * 0.06
			Parts.raised(k, "gilt", PackedVector2Array([c + d * 0.72 - e, c + d * (1.02 if i % 2 == 0 else 0.88), c + d * 0.72 + e]), 0.0, 0.05)
		k.put(Parts.dish(k, "pome", 0.17, "gilt"), Transform3D(Basis.IDENTITY, Vector3(-0.30, 1.004, 0.20)))
		k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(0.20, 1.012, 0.22)))
		k.face("mi", PackedVector3Array([Vector3(-0.02, 0.004, -0.24), Vector3(0.022, 0.004, -0.16), Vector3(0.022, 0.004, 0.02), Vector3(-0.02, 0.004, 0.02)]), Vector3.UP)
		k.tube("gz.vi", PackedVector3Array([Vector3(0, 0.010, 0.02), Vector3(0, 0.012, 0.14)]), 0.013, 8, true)
		k.ball("gilt", Vector3(0, 0.012, 0.15), 0.017, 8)
		k.pop()
		for s: float in [-1.0, 1.0]:
			for q: Array in [[0.86, 0.80, 0.16, 0.34], [1.10, 0.60, 0.22, 0.26], [1.34, 0.40, 0.24, 0.40]]:
				k.lathe_at("gilt", v2(s * float(q[0]), q[2]), PackedVector2Array([v2(0.0, q[1]), v2(0.055, q[1]), v2(0.055, float(q[1]) + 0.012), v2(0.014, float(q[1]) + 0.03), v2(0.014, float(q[1]) + 0.07), v2(0.045, float(q[1]) + 0.09), v2(0.0, float(q[1]) + 0.09)]), 16)
				k.lathe_at("cal", v2(s * float(q[0]), q[2]), PackedVector2Array([v2(0.021, float(q[1]) + 0.09), v2(0.021, float(q[1]) + 0.09 + float(q[3])), v2(0.0, float(q[1]) + 0.09 + float(q[3]))]), 12)
				k.ball("g.flame", Vector3(s * float(q[0]), float(q[1]) + 0.125 + float(q[3]), q[2]), 0.012, 8, 2.2))
	z.omni(Vector3(13.1, 1.9, 19.7), WARM, 1.9, 7.0, {"role": "eve", "by": 0.6, "gi": 1.0, "fog": 0.3, "flick": 0.5})


# ------------------------------------------------------------------ the pantry
## along the west wall and the south: what it takes to keep six peoples as they are, a press to each, and over it whose
static func stores(z: Node3D, k: Cd, r: Dictionary) -> void:
	var c: Vector2 = r["c"]
	Sets.on(z, r, 3, func(L: float) -> void:
		for j in 6:
			var x := -L * 0.5 + 1.05 + (L - 2.1) * j / 5.0
			_press(k, x, j))
	z.thing({"id": "envoys.back.stores", "p": Vector3(c.x - 10.2, 1.5, c.y), "kind": "read", "reach": 3.6})
	z.thing({"id": "envoys.back.starch", "p": Vector3(c.x - 10.2, 0.9, c.y - 1.2), "kind": "take", "reach": 2.4})


static func _press(k: Cd, x: float, j: int) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
	var w := 0.92
	for s: float in [-1.0, 1.0]:
		k.bx("plank", s * w - 0.025, 0.0, 0.0, s * w + 0.025, 2.35, 0.46, 0.0)
	for y: float in [0.10, 0.72, 1.24, 1.74]:
		k.bx("plank", -w, y - 0.035, 0.0, w, y, 0.45, 0.0)
	k.bx("plank", -w - 0.03, 2.33, 0.0, w + 0.03, 2.38, 0.49, 0.0)
	k.sol_box(-w, 0, 0, w, 2.38, 0.46)
	k.put(str(envoys().call("sign_of", k, j, "", 1.5)), Transform3D(Basis.IDENTITY, Vector3(0, 2.72, 0.008)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + j
	var pots := func(y: float, keys: Array, h: float, n: int) -> void:
		for i in n:
			k.put(Parts.jar(k, h, keys[i % keys.size()], "terr"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(lerpf(-w + 0.18, w - 0.18, (i + 0.5) / n), y, 0.22)))
	var bales := func(y: float, keys: Array, n: int, high: int) -> void:
		for i in n:
			for q in high:
				var u := lerpf(-w + 0.22, w - 0.22, (i + 0.5) / n)
				k.bx(keys[(i + q) % keys.size()], u - 0.20, y + 0.085 * q, 0.06, u + 0.20, y + 0.085 * q + 0.082, 0.40, 0.014)
	match j:
		0:      # against rust; for shine; more rivets
			pots.call(0.10, ["fe", "gz.bk"], 0.40, 3)
			for i in 26:
				k.ball("fe.b", Vector3(-0.6 + 0.30 * rng.randf(), 0.75 + 0.03 * rng.randf(), 0.14 + 0.2 * rng.randf()), 0.022, 7)
			k.bx("fe", 0.0, 0.72, 0.08, 0.75, 1.0, 0.38, 0.01)
			k.put(_square_cat(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.45, 1.24, 0.24)))
			k.put(_square_cat(k), Transform3D(Basis(Vector3.UP, -0.3), Vector3(0.0, 1.24, 0.24)))
			bales.call(1.74, ["fe.b", "fe.r"], 3, 3)
		1:
			for i in 5:
				for q in 4:
					k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.42 + (0.8 if i % 2 else 0.0), 0.10 + 0.10 * (i / 2), 0.10 + 0.085 * q)))
					k.put(_brick(k), Transform3D.IDENTITY)
					k.pop()
			for i in 13:
				k.tube("beam", PackedVector3Array([Vector3(-0.85, 0.76 + 0.036 * (i % 4), 0.08 + 0.026 * i), Vector3(0.1, 0.76 + 0.036 * (i % 4), 0.08 + 0.026 * i)]), 0.018, 6, true)
			k.put(_sugar(k), Transform3D(Basis.IDENTITY, Vector3(0.5, 0.72, 0.22)))
			pots.call(1.24, ["terr", "gz.go"], 0.34, 4)
			for i in 7:
				k.ball("cal", Vector3(-0.7 + 0.23 * i, 1.84, 0.22), 0.085, 12, 1.2)
		2:      # starch
			for i in 3:
				k.put(Shed.sack(k, i % 4), Transform3D(Basis(Vector3.UP, i * 1.1).scaled(Vector3(0.55, 0.55, 0.55)), Vector3(-0.58 + 0.56 * i, 0.10, 0.22)))
			bales.call(0.72, ["mu.sf", "mu.wh"], 4, 4)
			for i in 6:      # flames, drops, a spare bird
				k.tube("sy.go", PackedVector3Array([Vector3(-0.7 + 0.14 * i, 1.26, 0.2), Vector3(-0.7 + 0.14 * i, 1.30, 0.2), Vector3(-0.7 + 0.14 * i, 1.36, 0.2)]), [0.004, 0.013, 0.001], 7, true)
			for i in 9:
				k.ball("lens.am", Vector3(0.25 + 0.07 * i, 1.262, 0.14 + 0.05 * (i % 3)), 0.018, 8)
			k.put(_swallow(k), Transform3D(Basis(Vector3.UP, 0.8), Vector3(-0.45, 1.80, 0.24)))
			k.put(_swallow(k), Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.05, 1.79, 0.22)))
			k.ball("wo.wh", Vector3(0.55, 1.86, 0.2), 0.10, 12)
		3:
			for i in 2:
				k.put(Shed.sack(k, 1 + i), Transform3D(Basis(Vector3.UP, i * 2.0).scaled(Vector3(0.6, 0.6, 0.6)), Vector3(-0.45 + 0.85 * i, 0.10, 0.22)))
			for i in 5:
				k.lathe_at("terr", v2(-0.68 + 0.34 * i, 0.22), PackedVector2Array([v2(0.0, 0.72), v2(0.08, 0.72), v2(0.11, 0.90), v2(0.125, 0.90), v2(0.125, 0.94), v2(0.10, 0.94), v2(0.095, 0.86), v2(0.0, 0.84)]), 16)
			k.put(can(k), Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.45, 1.24, 0.22)))
			k.put(can(k), Transform3D(Basis(Vector3.UP, -0.2), Vector3(0.35, 1.24, 0.22)))
			bales.call(1.74, ["vt.gr", "vt.li"], 3, 3)
		4:
			k.put(Shed.basket(k, "pome", 0.30), Transform3D(Basis.IDENTITY, Vector3(-0.45, 0.10, 0.22)))
			k.put(Shed.basket(k, "pome", 0.30), Transform3D(Basis(Vector3.UP, 1.0), Vector3(0.40, 0.10, 0.22)))
			pots.call(0.72, ["gilt", "gz.vi"], 0.30, 5)
			for i in 6:      # a leg for one, in case
				k.tube("gilt", PackedVector3Array([Vector3(-0.75 + 0.26 * i, 1.28, 0.10), Vector3(-0.62 + 0.26 * i, 1.44, 0.22), Vector3(-0.66 + 0.26 * i, 1.27, 0.38)]), [0.03, 0.026, 0.010], 7, true)
			bales.call(1.74, ["vt.vi", "da.go"], 3, 3)
		5:
			k.put(Shed.basket(k, "wo.wh", 0.30), Transform3D(Basis.IDENTITY, Vector3(-0.45, 0.10, 0.22)))
			k.put(Shed.bucket(k, "copr"), Transform3D(Basis.IDENTITY, Vector3(0.40, 0.10, 0.22)))
			k.put(str(envoys().call("_clog", k, 5)), Transform3D(Basis(Vector3.UP, 0.2), Vector3(-0.35, 0.72, 0.22)))
			k.put(str(envoys().call("_clog", k, 5)), Transform3D(Basis(Vector3.UP, -0.1), Vector3(0.45, 0.72, 0.22)))
			for i in 9:
				k.ball("pt.cm", Vector3(-0.68 + 0.17 * i, 1.295, 0.16 + 0.10 * (i % 2)), 0.052, 10, 1.25)
			bales.call(1.74, ["mu.gr", "mu.gr"], 3, 4)
	k.pop()


## and where they live, all six, round one stove: a table, a pot of soup, a game nobody will finish, four beds that are only beds
static func at_home(z: Node3D, k: Cd, r: Dictionary) -> void:
	# the stove, in the wall to the south
	Sets.on(z, r, 2, func(L: float) -> void:
		var x := 4.6
		k.bx("brk", x - 1.5, 0.0, 0.0, x + 1.5, 0.86, 1.05, 0.0)
		k.bx("cu.sl", x - 1.55, 0.86, 0.0, x + 1.55, 0.93, 1.10, 0.008)
		k.taper("pt.wh", Cd.rect2(x - 1.6, 0.0, x + 1.6, 1.15), 2.05, Cd.rect2(x - 0.45, 0.0, x + 0.45, 0.6), 3.6, {"top": false, "bot": false})
		k.bx("beam", x - 1.68, 1.95, 0.0, x + 1.68, 2.09, 1.22, 0.01)
		k.bx("pt.wh", x - 0.45, 3.6, 0.0, x + 0.45, 5.0, 0.6, 0.0)
		k.flat("fe", Cd.rect2(x - 1.58, 0.02, x + 1.58, 1.12), 2.052, false)
		for i in 2:
			var u := x - 0.72 + 1.44 * i
			k.bx("fe", u - 0.36, 0.22, 1.045, u + 0.36, 0.66, 1.07, 0.004)
			k.bx("g.ember", u - 0.28, 0.28, 1.068, u + 0.28, 0.58, 1.076, 0.0)
			for q in 6:
				k.bx("fe", u - 0.26 + 0.10 * q, 0.26, 1.074, u - 0.24 + 0.10 * q, 0.60, 1.090, 0.0)
		k.lathe_at("copr", v2(x - 0.7, 0.55), PackedVector2Array([v2(0.0, 0.935), v2(0.30, 0.94), v2(0.35, 1.05), v2(0.34, 1.30), v2(0.36, 1.32), v2(0.33, 1.32), v2(0.31, 1.24), v2(0.0, 1.22)]), 28)
		k.flat("food.soup", Cd.ring(24, 0.31, v2(x - 0.7, 0.55)), 1.225, true)
		k.tube("maho", PackedVector3Array([Vector3(x - 0.62, 1.1, 0.55), Vector3(x - 0.34, 1.62, 0.70)]), 0.013, 6, true)
		k.put(Parts.ewer(k, 0.34, "copr"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(x + 0.55, 0.935, 0.5)))
		k.put(Parts.dish(k, "bread", 0.22, "terr"), Transform3D(Basis.IDENTITY, Vector3(x + 1.12, 0.935, 0.45)))
		k.sol_box(x - 1.55, 0, 0, x + 1.55, 0.93, 1.1)
		for i in 5:      # pans
			k.push(Transform3D(Basis.IDENTITY, Vector3(x - 1.2 + 0.6 * i, 1.70, 1.235)))
			k.lathe_z("copr", Vector3(0, 0, 0), 0.11 + 0.02 * (i % 3), 0.03, 20)
			k.bx("copr", -0.012, 0.10, 0.0, 0.012, 0.27, 0.012, 0.0)
			k.pop()
		k.put(Street._cat(k, 0), Transform3D(Basis(Vector3.UP, 0.6), Vector3(x + 1.95, 0.0, 0.75)))
		# washing: a line of it, and one can see whose is what
		k.tube("rope", PackedVector3Array([Vector3(x + 1.7, 3.0, 0.9), Vector3((x + 1.7 + L * 0.5) * 0.5, 2.92, 1.2), Vector3(L * 0.5 - 0.1, 3.0, 1.6)]), 0.008, 5))
	z.omni(Vector3(2.5, 0.75, -23.7), Color(1.0, 0.42, 0.14), 1.4, 6.0, {"gi": 1.0, "fog": 0.4, "flick": 0.8})
	# the table; at it six chairs of six sorts
	k.push(Transform3D(Basis.IDENTITY, Vector3(3.4, 0, -28.2)))
	k.bx("plank", -1.35, 0.72, -0.62, 1.35, 0.78, 0.62, 0.008)
	for q: Array in [[-1.2, -0.5], [1.2, -0.5], [-1.2, 0.5], [1.2, 0.5]]:
		k.bx("plank", q[0] - 0.045, 0.0, float(q[1]) - 0.045, q[0] + 0.045, 0.72, float(q[1]) + 0.045, 0.0)
	k.sol_box(-1.35, 0, -0.62, 1.35, 0.78, 0.62)
	k.put(_game(k), Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.10, 0.78, 0.02)))
	var seats := [[-0.75, 1.02, PI], [0.55, 1.05, PI - 0.15], [-0.60, -1.02, 0.1], [0.70, -1.05, -0.05], [-1.85, 0.05, PI * 0.5], [1.85, -0.1, -PI * 0.5]]
	for j in 6:
		var q: Array = seats[j]
		var fr := Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0, q[1]))
		k.push(fr)
		match j % 3:
			0:
				k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
			1:
				for i in 3:
					var a := TAU * i / 3.0
					k.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.19, 0, sin(a) * 0.19), Vector3(cos(a) * 0.09, 0.46, sin(a) * 0.09)]), 0.018, 7, true)
				k.lathe("maho", PackedVector2Array([v2(0.0, 0.45), v2(0.19, 0.45), v2(0.195, 0.48), v2(0.0, 0.49)]), 18)
			2:
				k.bx("plank", -0.22, 0.0, -0.16, 0.22, 0.46, 0.16, 0.01)
				k.put(Parts.cushion(k, "da." + str(HUE[j]), 0.44, 0.36, 0.09), Transform3D(Basis.IDENTITY, Vector3(0, 0.46, 0)))
		k.pop()
		# a mug each
		var m := Vector3(clampf(q[0], -1.05, 1.05), 0.78, clampf(q[1], -0.42, 0.42))
		k.put(_mug(k, j), Transform3D(Basis(Vector3.UP, j * 1.3), m))
	k.put(Parts.dish(k, "bread", 0.20, "terr"), Transform3D(Basis.IDENTITY, Vector3(0.85, 0.78, 0.0)))
	k.pop()
	k.put(Parts.glass_lamp(k, 2.35, 1.25, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(3.4, 4.72, -28.2)))
	z.omni(Vector3(3.4, 1.95, -28.2), WARM, 1.9, 10.0, {"gi": 1.5, "fog": 0.5, "role": "eve", "by": 0.45})
	# four beds along the east; boxes under them, a picture over each: home
	for j in 4:
		var x := 9.0 + 2.55 * j
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, -33.95)))
		k.put(_plain_bed(k, j), Transform3D.IDENTITY)
		k.sol_box(-0.52, 0, 0, 0.52, 0.55, 2.1)
		k.pop()
	Sets.on(z, r, 1, func(_L: float) -> void:
		for j in 6:      # six coats, and the hats they are received in
			var x := 2.1 + 0.56 * j
			k.tube("brass", PackedVector3Array([Vector3(x, 1.95, 0.0), Vector3(x, 1.93, 0.09), Vector3(x, 1.98, 0.11)]), 0.009, 6, true)
			if j < 5:
				k.put(Craft.robe(k, "wo.#" + ["8a2a24", "b88a3a", "c9702a", "3f6b46", "54386b"][j], "mu.cm", 1.25), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(0.8, 1.0, 0.8)), Vector3(x, 1.94, 0.24))))
	# what hangs on the line
	for j in 5:
		var t := (j + 0.5) / 5.0
		var p := Vector3(lerpf(0.4, -3.2, t), 2.93, lerpf(-23.3, -23.8, t))
		k.push(Transform3D(Basis(Vector3.UP, 0.12), p))
		var kk: String = ["mu.cr", "mu.go", "mu.sf", "mu.gr", "mu.vi"][j]
		Parts.cloth(k, kk, 0.42, 0.55, 6, 6, func(u: float, v: float) -> Vector3: return Vector3((u - 0.5) * (0.42 - 0.10 * v), -v * 0.55, 0.03 * sin(v * 4.0 + u * 5.0 + j)), true, true)
		k.pop()
	z.probe(Vector3(7.1, 2.5, -28.1), Vector3(22.0, 5.2, 12.0), {"interior": true, "box": true, "off": Vector3(-3.0, -0.4, 1.0)})
	_homely(z, k, r)
	z.thing({"id": "envoys.back.game", "p": Vector3(3.3, 0.9, -28.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "envoys.back.mugs", "p": Vector3(4.1, 0.9, -28.6), "kind": "look", "reach": 2.2})
	z.thing({"id": "envoys.back.soup", "p": Vector3(3.2, 1.3, -23.3), "kind": "take", "reach": 2.4})
	z.thing({"id": "envoys.back.bed", "p": Vector3(11.6, 0.7, -32.8), "kind": "sit", "reach": 2.4})
	z.thing({"id": "envoys.back.stove", "p": Vector3(1.8, 0.8, -23.4), "kind": "use", "reach": 2.6})


## what makes it home: a rug of everybody's rags, a scarf everybody has knitted at, whose turn it is to cook, half a crocodile waiting for its paint
static func _homely(z: Node3D, k: Cd, r: Dictionary) -> void:
	# the rug: rings of rag, one country's after the other's
	for i in 11:
		var R := 2.55 - 0.23 * i
		k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.25, 1.0, 1.0)), Vector3(3.4, 0.004 + 0.0004 * i, -28.2)))
		k.band("wo." + str(HUE[i % 6]), Cd.ring(56, R), Cd.ring(56, R - 0.21), 0.008, true)
		k.band("wo.cm", Cd.ring(56, R - 0.21), Cd.ring(56, R - 0.23), 0.008, true)
		k.pop()
	# a settle by the stove; on it the scarf, which has got rather long
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.2), Vector3(6.6, 0, -24.6)))
	k.bx("maho", -0.95, 0.40, -0.26, 0.95, 0.46, 0.26, 0.006)
	k.bx("maho", -0.95, 0.46, -0.30, 0.95, 1.42, -0.25, 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("maho", s * 0.95 - 0.03, 0.0, -0.30, s * 0.95 + 0.03, 1.50, -0.18, 0.006)
		k.bx("maho", s * 0.95 - 0.03, 0.0, 0.16, s * 0.95 + 0.03, 0.72, 0.26, 0.006)
		k.bx("maho", s * 0.95 - 0.035, 0.70, -0.24, s * 0.95 + 0.035, 0.75, 0.30, 0.008)
	k.sol_box(-0.98, 0, -0.30, 0.98, 0.75, 0.30)
	k.bx("wo.tq", -0.88, 0.46, -0.22, 0.88, 0.54, 0.25, 0.03)
	k.put(Parts.cushion(k, "wo.sf", 0.42, 0.42, 0.14, "wo.cr"), Transform3D(Basis(Vector3.RIGHT, -1.15), Vector3(-0.62, 0.78, -0.12)))
	k.put(Street._cat(k, 3), Transform3D(Basis(Vector3.UP, 0.4), Vector3(-0.35, 0.545, 0.03)))
	var line := PackedVector3Array()
	for i in 61:
		var t := i / 60.0
		if t < 0.25:
			line.append(Vector3(0.45 + 0.03 * sin(t * 40.0), 0.58, -0.18 + 1.75 * t))
		elif t < 0.32:
			line.append(Vector3(0.45, 0.58 - 0.56 * (t - 0.25) / 0.07, 0.272 + 0.05 * sin(PI * (t - 0.25) / 0.07)))
		else:
			var a := (t - 0.32) * 10.5
			line.append(Vector3(0.45 - 0.62 * sin(a) * (0.4 + a * 0.10), 0.022, 0.36 + 0.11 * a + 0.16 * (1.0 - cos(a))))
	for i in 60:
		var a := line[i]
		var b := line[i + 1]
		var d := (b - a).normalized()
		var e := d.cross(Vector3.UP).normalized() if absf(d.y) < 0.9 else Vector3.RIGHT
		if e.x < 0.0 and i < 20:
			e = -e
		var n := e.cross(d)
		if n.y < 0.0 or (absf(n.y) < 0.2 and n.z < 0.0):
			n = -n
		e *= 0.12
		k.quad("wo." + str(HUE[(i / 5) % 6]), a - e + n * 0.012, b - e + n * 0.012, b + e + n * 0.012, a + e + n * 0.012, n)
	k.put(Shed.basket(k, "wo.cr", 0.24), Transform3D(Basis.IDENTITY, Vector3(1.35, 0.0, 0.05)))
	for i in 5:
		k.ball("wo." + str(HUE[(i * 2 + 1) % 6]), Vector3(1.35 + 0.11 * cos(i * 1.4), 0.36, 0.05 + 0.11 * sin(i * 1.4)), 0.075, 10)
	k.pop()
	# whose turn it is: the week down, the six across, a peg for each
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(1.05, 1.62, 0.0)))
		k.bx("plank", -0.62, -0.02, 0.0, 0.62, 1.22, 0.025, 0.004)
		k.bx("cu.bk", -0.57, 0.03, 0.02, 0.57, 0.95, 0.032, 0.0)
		for j in 6:
			k.put(str(envoys().call("sign_of", k, j, "", 0.45)), Transform3D(Basis.IDENTITY, Vector3(-0.44 + 0.176 * j, 1.08, 0.026)))
		for i in 7:
			for j in 6:
				k.lathe_z("cal", Vector3(-0.44 + 0.176 * j, 0.88 - 0.13 * i, 0.032), 0.010, 0.006, 8)
			var who: int = [2, 3, 1, 1, 0, 4, 1][i]
			k.tube("lq." + str(HUE[who]), PackedVector3Array([Vector3(-0.44 + 0.176 * who, 0.88 - 0.13 * i, 0.03), Vector3(-0.44 + 0.176 * who, 0.88 - 0.13 * i, 0.10)]), 0.018, 8, true)
		k.pop()
		# from the beams by the stove: onions, peppers, a ham (she from Dalab eats twice a day like everyone else)
		for i in 5:
			k.put(Street._hung(k, [3, 2, 0, 3, 2][i], i % 2), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(7.0 + 0.34 * i, 2.95, 0.85))))
	# the bench where they keep the hall in repair
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(12.6, 0, -25.4)))
	k.put(_trestle(k), Transform3D.IDENTITY)
	k.sol_box(-1.1, 0, -0.42, 1.1, 0.78, 0.42)
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.5), Vector3(-0.35, 1.02, 0.0)))      # one of the crocodile's eyes
	k.ball("pt.wh", Vector3.ZERO, 0.24, 20)
	k.ball("lq.go", Vector3(0, 0.04, 0.10), 0.165, 16)
	k.ball("pt.bk", Vector3(0, 0.05, 0.205), 0.065, 12, 2.2)
	k.pop()
	for i in 5:
		var hue: String = HUE[i]
		k.lathe_at("copr", v2(0.35 + 0.15 * (i % 3), -0.18 + 0.20 * (i / 3)), PackedVector2Array([v2(0.0, 0.78), v2(0.055, 0.78), v2(0.060, 0.90), v2(0.054, 0.90), v2(0.050, 0.86), v2(0.0, 0.86)]), 14)
		k.flat("lq." + hue, Cd.ring(12, 0.050, v2(0.35 + 0.15 * (i % 3), -0.18 + 0.20 * (i / 3))), 0.872, true)
		k.tube("maho", PackedVector3Array([Vector3(0.35 + 0.15 * (i % 3), 0.86, -0.18 + 0.20 * (i / 3)), Vector3(0.40 + 0.15 * (i % 3), 1.06, -0.20 + 0.20 * (i / 3))]), 0.007, 5, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -0.5), Vector3(14.9, 0.0, -24.0)))      # and a tooth, and a spare wing for the house at the end
	for i in 3:
		k.lathe_at("cal", v2(0.28 * i, 0.1 * (i % 2)), PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.10, 0.18), v2(0.0, 0.42)]), 12)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.14), Vector3(16.2, 0.0, -22.75)))
	envoys().call("wing_case", k, 0.62, 2.35, 1.0)
	k.pop()
	# between the beds a curtain each, for when somebody's country is being impossible
	for j in 3:
		var x := 10.27 + 2.55 * j
		k.tube("brass", PackedVector3Array([Vector3(x, 2.12, -33.95), Vector3(x, 2.12, -31.65)]), 0.011, 7, true)
		k.tube("brass", PackedVector3Array([Vector3(x, 0.0, -31.65), Vector3(x, 2.12, -31.65)]), 0.013, 7, true)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 2.10, -33.35)))
		Parts.cloth(k, ["wo.#9c3b2e", "wo.#4d7352", "wo.#c9803a"][j], 1.1, 1.72, 30, 8, func(u: float, v: float) -> Vector3:
			return Vector3((u - 0.5) * (1.05 + 0.05 * v), -v * 1.72, (0.045 + 0.02 * v) * sin(u * TAU * 5.0)), true, true)
		k.pop()
	for j in 4:      # a mat beside each
		k.put(Parts.rug(k, ["wo.sf", "wo.tq", "wo.cr", "wo.go"][j], 0.62, 1.25, "wo.cm", "wo.cm"), Transform3D(Basis.IDENTITY, Vector3(9.0 + 2.55 * j - 0.88, 0.005, -32.9)))
	# lamps with cloth round them
	for q: Array in [[10.4, -29.6, 2.5], [-0.6, -30.6, 2.6]]:
		k.put(Parts.glass_lamp(k, 4.72 - float(q[2]), 1.0, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.72, q[1])))
		z.omni(Vector3(q[0], float(q[2]) - 0.25, q[1]), WARM, 1.0, 9.0, {"gi": 1.2, "fog": 0.4, "role": "eve", "by": 0.3})
	z.thing({"id": "envoys.back.scarf", "p": Vector3(6.4, 0.7, -25.2), "kind": "look", "reach": 2.4})
	z.thing({"id": "envoys.back.turns", "p": Vector3(6.0, 2.2, -22.4), "kind": "read", "reach": 2.8})
	z.thing({"id": "envoys.back.eye", "p": Vector3(12.3, 1.0, -25.4), "kind": "look", "reach": 2.4})


static func _trestle(k: Cd) -> String:
	if k.has_part("env_trestle"):
		return "env_trestle"
	var p := k.piece("env_trestle")
	p.bx("plank", -1.1, 0.73, -0.42, 1.1, 0.78, 0.42, 0.005)
	for s: float in [-0.8, 0.8]:
		for q: float in [-1.0, 1.0]:
			p.tube("beam", PackedVector3Array([Vector3(s - 0.12, 0.0, q * 0.36), Vector3(s, 0.72, q * 0.10)]), 0.024, 6, true)
			p.tube("beam", PackedVector3Array([Vector3(s + 0.12, 0.0, q * 0.36), Vector3(s, 0.72, q * 0.10)]), 0.024, 6, true)
		p.bx("beam", s - 0.03, 0.68, -0.30, s + 0.03, 0.73, 0.30, 0.0)
	return "env_trestle"


static func _mug(k: Cd, j: int) -> String:
	var nm := "mug_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var c: String = "gz." + str(HUE[j])
	var R := 0.042
	if j == 0:
		p.bx(c, -R, 0.0, -R, R, 0.10, R, 0.004, "t")
		p.bx("fe", -R - 0.004, 0.07, -R - 0.004, R + 0.004, 0.08, R + 0.004, 0.0)
	else:
		p.lathe(c, PackedVector2Array([v2(0.0, 0.0), v2(R * 0.9, 0.0), v2(R * (1.0 if j != 1 else 0.75), 0.05), v2(R, 0.10), v2(R * 0.86, 0.10), v2(R * 0.80, 0.02)]), 18)
	p.flat("terr", Cd.ring(12, R * 0.84), 0.075, true)
	p.tube(c, PackedVector3Array([Vector3(R, 0.08, 0), Vector3(R + 0.028, 0.07, 0), Vector3(R + 0.028, 0.035, 0), Vector3(R * 0.95, 0.025, 0)]), 0.006, 6)
	return nm


## the board of the province, six sides to it, men in six colours; whoever is losing is being helped
static func _game(k: Cd) -> String:
	if k.has_part("their_game"):
		return "their_game"
	var p := k.piece("their_game", 40.0)
	p.prism("plank", Cd.ring(6, 0.40), 0.0, 0.018)
	for i in 3:
		p.band("maho", Cd.ring(6, 0.38 - 0.10 * i), Cd.ring(6, 0.372 - 0.10 * i), 0.0186, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 66
	for j in 6:
		for i in 5:
			var a := TAU * (j + 0.5) / 6.0 + rng.randf_range(-0.5, 0.5)
			var q := rng.randf_range(0.06, 0.32)
			p.lathe_at("gz." + str(HUE[j]), v2(cos(a) * q, sin(a) * q), PackedVector2Array([v2(0.0, 0.018), v2(0.014, 0.018), v2(0.012, 0.03), v2(0.005, 0.04), v2(0.009, 0.05), v2(0.0, 0.06)]), 9)
	for q: Array in [[0.07, 0.02], [0.03, 0.09]]:
		p.bx("cal", q[0] - 0.008, 0.0187, float(q[1]) - 0.008, q[0] + 0.008, 0.035, float(q[1]) + 0.008, 0.002)
	return "their_game"


static func _plain_bed(k: Cd, j: int) -> String:
	var nm := "plain_bed_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for q: Array in [[-0.48, 0.05, 0.95], [0.48, 0.05, 0.95], [-0.48, 2.05, 0.60], [0.48, 2.05, 0.60]]:
		p.bx("plank", q[0] - 0.035, 0.0, float(q[1]) - 0.035, q[0] + 0.035, q[2], float(q[1]) + 0.035, 0.004)
	p.bx("plank", -0.46, 0.50, 0.03, 0.46, 0.88, 0.06, 0.0)
	p.bx("plank", -0.46, 0.26, 2.03, 0.46, 0.52, 2.06, 0.0)
	p.bx("plank", -0.48, 0.24, 0.06, 0.48, 0.34, 2.04, 0.0)
	p.bx("mu.wh", -0.46, 0.34, 0.08, 0.46, 0.50, 2.02, 0.04)
	p.bx(["wo.#a5372c", "wo.#3f6b46", "wo.#c9702a", "wo.#54386b"][j], -0.50, 0.42, 0.72, 0.50, 0.55, 2.04, 0.04)
	p.bx("mu.cm", -0.505, 0.44, 0.70, 0.505, 0.555, 0.84, 0.03)
	p.put_flat(Parts.cushion(k, "mu.wh", 0.66, 0.38, 0.14, "mu.cm"), Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 0.50, 0.34)), k)
	p.bx("maho", -0.34, 0.0, 1.30, 0.30, 0.20, 1.86, 0.01)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.05, 1.42, -0.02)))      # home: a hill, a house, a sun, in four hands
	p.plate("maho", PackedVector2Array([v2(-0.24, -0.02), v2(-0.24, 0.38), v2(0.24, 0.38), v2(0.24, -0.02)]), 0.0)
	p.plate("pp.wh", PackedVector2Array([v2(-0.21, 0.01), v2(-0.21, 0.35), v2(0.21, 0.35), v2(0.21, 0.01)]), 0.004)
	p.plate(["pt.cr", "pt.gr", "pt.sf", "pt.vi"][j], PackedVector2Array([v2(-0.20, 0.02), v2(-0.20, 0.10 + 0.03 * j), v2(-0.05, 0.17), v2(0.09, 0.09), v2(0.20, 0.14), v2(0.20, 0.02)]), 0.006)
	p.plate("pt.go", Cd.moved(Cd.ring(10, 0.032), v2(0.11 - 0.07 * j, 0.27)), 0.006)
	p.plate("pt.bk", PackedVector2Array([v2(-0.09, 0.08), v2(-0.09, 0.15), v2(-0.05, 0.19), v2(-0.01, 0.15), v2(-0.01, 0.08)]), 0.008)
	p.pop()
	return nm
