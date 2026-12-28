extends RefCounted
## THE ROOMS ROUND THE COURT (second version, 2026-12-25; cd_z_court.gd calls it, in its own axes). THE PETITION CLERKS: a long yellow wall with eight holes in it at eight
## heights. One speaks into one of them; on the other side somebody has an ear to a pipe, and writes. THE GATE COMPANY: eight cloaks of felt so stiff that they stand by
## themselves, in a ring round a fire, and nobody in them. THE KEEPER OF WATERS lives over the shaft to the Sunless Sea, and her walls are papered with what the sea has
## written. THE TWO IWANS, the night's towards the Night Garden and the day's towards Counting Street, are one room in two lights. And THE LUNG, under the stairs: three
## black bellows, which are why the fountain breathes.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Water := preload("res://citadel/cd_water.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Old := preload("res://citadel/cd_old.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")
const Small := preload("res://citadel/cd_vizier_ledgers.gd")      # (its candles, ink-pots and chairs)
const Sea := preload("res://citadel/cd_z_sea.gd")
const DAY := Color(0.97, 0.965, 1.0)
const TALLOW := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.77, 0.52)
const EVE := {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.2}
const LIME := "lime.w"
const YELLOW := "lw.#b0955f"             # the petition clerks' lime: one is to see from across the court which door it is
const OAK := "oak"
const DARK := "oak.d"
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "lime.w", "sill": "old.d"}
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl", "ceramic": "cu.#54504a", "reed": "plait"}
# the wall with the holes in it: its two faces, how high, and how high each mouth is
const FRONT := -62.80
const BACK := -63.25
const TALL := 3.35
const MOUTHS := [1.42, 1.08, 1.50, 0.52, 1.36, 1.58, 2.34, 1.22]
const EAR := 1.18
# the ring of cloaks
const RING := Vector2(63.4, -28.0)
const AWAY := 2.05
# the Keeper's shaft, and what the sea has written over it (cd_tide.gdshader has the same numbers)
const SHAFT := Vector2(-63.5, 18.4)
const BEAT := 0.060


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_clerks(z)
	_company(z)
	_keeper(z)
	_iwan(z, -1.0)
	_iwan(z, 1.0)
	_lung(z)


# ------------------------------------------------------------------ the petition clerks
static func mouth(j: int) -> float:
	return -38.1 + 3.05 * j


static func _clerks(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for j in 7:
		win.append({"x": -11.4 + 3.8 * j, "y": 2.15, "w": 1.25, "h": 2.0, "head": "persian", "orders": [[0.10, -0.02, DARK]], "rev": LIME, "deep": 0.42, "fill": "ja.w", "fill_d": 0.36, "lamp": [DAY, 2.3, 10.5, 0.4]})
	var r := Rooms.dress(z, "court.clerks", {"bands": [[0.0, 0.16, "old.d", 0.02], [0.16, 9.0, YELLOW]], "door": {"o": FRAME},
		"wall_h": 4.7, "ceil": {"k": "beams", "beam": DARK, "bracket": DARK, "gold": DARK, "gap": 2.0, "board": "wd.#2b5a5e", "h": 0.28, "w": 0.20}}, {"win": {3: win}})
	k.sol_floor(r["poly"], 0.0)
	k.flat("inkf", Cd.rect2(-68.0, -42.0, BACK + 0.02, -14.0), 0.0)
	_mouths(z, k)
	for j in 8:
		_station(k, j)
	_bundles(z, k, r)
	_sorter(z, k)
	# what lights the one side is what comes over the wall from the other
	z.area(Vector3(FRONT + 0.05, 4.02, -28.0), Vector3(0.80, -0.60, 0.0), 27.0, 0.8, DAY, 2.3, 9.0, {"role": "day", "gi": 1.0, "fog": 0.3, "spec": 0.15})
	for w: float in [-36.0, -28.0, -20.0]:
		k.put(Old.hoop(k, 1.45, 0.40), Transform3D(Basis(Vector3.UP, w), Vector3(-65.7, 4.42, w)))
		z.omni(Vector3(-65.7, 2.80, w), TALLOW, 1.5, 7.5, EVE)
	for w: float in [-33.6, -21.0]:
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, Vector3(-60.4, 2.75, w)))
		k.tube("iron", PackedVector3Array([Vector3(-60.4, 2.75, w), Vector3(-60.4, 4.42, w)]), 0.005, 5)
		z.omni(Vector3(-60.4, 2.45, w), TALLOW, 1.1, 7.0, EVE)
	z.bounce(Vector3(-63.5, 2.4, -28.0), Vector3(9.7, 5.2, 28.6), {"sub": 1, "interior": true, "energy": 0.9, "prop": 0.7})
	z.probe(Vector3(-65.6, 2.35, -28.0), Vector3(4.9, 4.9, 28.4), {"box": true, "interior": true, "ambc": Color(0.72, 0.70, 0.66), "ambe": 0.16, "off": Vector3(0, -0.3, 1.0)})
	z.probe(Vector3(-60.9, 2.35, -28.0), Vector3(4.0, 4.9, 28.4), {"box": true, "interior": true, "ambc": Color(0.72, 0.70, 0.66), "ambe": 0.16, "off": Vector3(0, -0.3, 1.0)})
	z.thing({"id": "court.petitions.wall", "p": Vector3(FRONT, 1.6, -25.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "court.petitions.high", "p": Vector3(FRONT, 2.34, mouth(6)), "kind": "look", "reach": 2.6})
	z.thing({"id": "court.petitions.low", "p": Vector3(FRONT, 0.52, mouth(3)), "kind": "look", "reach": 2.2})
	z.thing({"id": "court.petitions.ledger", "p": Vector3(BACK - 0.7, 0.85, mouth(4) + 1.32), "kind": "read", "reach": 2.0})
	z.use(Vector3(FRONT + 0.05, 1.50, mouth(2)), "Say something into it", func() -> bool:
		if z.host != null:
			z.host.sound("paper", z.to_global(Vector3(BACK, 1.2, mouth(2))), -10.0)
		return true, {"reach": 1.9, "sub": "It is worn as smooth as a lip."})
	z.use(Vector3(BACK - 0.2, EAR, mouth(4) + 0.50), "Put an ear to it", func() -> bool:
		if z.host != null:
			z.host.sound("breath", z.to_global(Vector3(BACK, EAR, mouth(4))), -12.0)
		return true, {"reach": 1.9})


## the wall, from both sides, and what one stands on before it
static func _mouths(z: Node3D, k: Cd) -> void:
	var gate := Cd.outline("flat", 1.0, 2.1, 2)
	for e in 2:      # (0: from where one speaks, its x runs north; 1: from where one listens, its x runs south)
		var x := FRONT if e == 0 else BACK
		var on := func(w: float) -> float: return -14.0 - w if e == 0 else w + 42.0
		var door := Cd.moved(gate, v2(on.call(-40.6), 0.0))
		var holes: Array = [door]
		for j in 8:
			holes.append(Cd.ring(28, 0.205 if e == 0 else 0.030, v2(on.call(mouth(j)), MOUTHS[j])))
		k.on_wall(v2(x, -42.0), v2(x, -14.0), v2(-60.0 if e == 0 else -67.0, -28.0), 0.0)
		k.skin(YELLOW, 0.0, 28.0, 0.0, TALL, holes, 0.0)
		var a := minf(on.call(-40.6) - 0.5, on.call(-40.6) + 0.5)
		k.bx("old.d", 0.0, 0.0, 0.0, a - 0.12, 0.16, 0.02, 0.0, "nb")
		k.bx("old.d", a + 1.12, 0.0, 0.0, 28.0, 0.16, 0.02, 0.0, "nb")
		for q: Array in [[a - 0.12, 0.0, a, 2.22], [a + 1.0, 0.0, a + 1.12, 2.22], [a, 2.1, a + 1.0, 2.22]]:
			k.bx(DARK, q[0], q[1], -0.01, q[2], q[3], 0.03, 0.004, "n")
		if e == 0:
			for j in 8:
				_lip(k, on.call(mouth(j)), MOUTHS[j], j)
		k.pop()
	k.bx(DARK, BACK - 0.04, TALL, -42.0, FRONT + 0.04, TALL + 0.07, -14.0, 0.006)
	for s: float in [-41.1, -40.1]:      # the door's cheeks and its head
		k.quad(YELLOW, Vector3(BACK, 0, s), Vector3(FRONT, 0, s), Vector3(FRONT, 2.1, s), Vector3(BACK, 2.1, s), Vector3(0, 0, 1.0 if s < -40.6 else -1.0))
	k.flat(DARK, Cd.rect2(BACK, -41.1, FRONT, -40.1), 2.1, false)
	k.flat("old.d", Cd.rect2(BACK, -41.1, FRONT, -40.1), 0.003, true)
	k.sol_box(BACK, 0.0, -42.0, FRONT, TALL, -41.1)
	k.sol_box(BACK, 0.0, -40.1, FRONT, TALL, -14.0)
	k.sol_box(BACK, 2.1, -41.1, FRONT, TALL, -40.1)
	# the floor before it: a hollow in the stone where people have stood, and one where they have knelt; before the seventh there is none
	var dips: Array = []
	for j in 8:
		if j != 6:
			var x := FRONT + (0.64 if j != 3 else 0.84)
			dips.append([Rect2(x - 0.50, mouth(j) - 0.52, 1.00, 1.04), 0.034 if j != 3 else 0.044, 0.12 if j != 3 else 0.155, v2(j * 3.7, j * 1.9)])
	var cut: Array = []
	for q: Array in dips:
		var r: Rect2 = q[0]
		cut.append(Cd.rect2(r.position.x, r.position.y, r.end.x, r.end.y))
		k.flat("pt.#1a1815", cut[-1], -0.07)
		Parts.hollow(k, "old.d", r.grow(-0.0025), 0.0, q[1], q[3], q[2])
	Bath.slabs(k, "old.d", Cd.rect2(FRONT - 0.02, -42.0, -59.0, -14.0), 0.92, 0.62, 0.0, 71, {"holes": cut})
	# what they sit on until it is their turn, and what has been left lying there
	for q: Array in [[-41.6, -29.3], [-26.7, -14.4]]:
		k.bx(OAK, -59.44, 0.40, q[0], -59.02, 0.46, q[1], 0.010)
		var n := 4
		for i in n:
			var w := lerpf(float(q[0]) + 0.5, float(q[1]) - 0.5, i / float(n - 1))
			k.bx("old.d", -59.40, 0.0, w - 0.09, -59.02, 0.40, w + 0.09, 0.012, "b")
		k.sol_box(-59.44, 0.0, q[0], -59.0, 0.46, q[1])
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(-59.24, 0.46, -31.2)))      # a hat
	k.lathe("wo.#4b4033", PackedVector2Array([v2(0.17, 0.0), v2(0.175, 0.012), v2(0.105, 0.028), v2(0.098, 0.10), v2(0.060, 0.135), v2(0.0, 0.140)]), 20)
	k.pop()
	k.bx(OAK, FRONT + 0.36, 0.20, mouth(1) - 0.24, FRONT + 0.68, 0.24, mouth(1) + 0.24, 0.006)      # (for those who do not reach the second)
	for s: float in [-0.18, 0.18]:
		k.bx(DARK, FRONT + 0.40, 0.0, mouth(1) + s - 0.02, FRONT + 0.64, 0.20, mouth(1) + s + 0.02, 0.0)
	# where the answers are laid out: eight places, and one answer
	k.on_wall(v2(-62.8, -14.0), v2(-59.0, -14.0), v2(-60.9, -20.0), 0.0)
	for i in 9:
		k.bx(DARK, 0.46 + 0.36 * i - 0.009, 1.12, 0.0, 0.46 + 0.36 * i + 0.009, 1.46, 0.25, 0.0, "n")
	for y: float in [1.12, 1.46]:
		k.bx(DARK, 0.44, y - 0.012, 0.0, 3.36, y + 0.012, 0.265, 0.003, "n")
	k.quad("pt.#2a2520", Vector3(0.46, 1.12, 0.004), Vector3(3.34, 1.12, 0.004), Vector3(3.34, 1.46, 0.004), Vector3(0.46, 1.46, 0.004), Vector3(0, 0, 1))
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(0.46 + 0.36 * 4.5, 1.133, 0.14)))
	k.bx("pp.#9c8f73", -0.055, 0.0, -0.09, 0.055, 0.010, 0.09, 0.0, "b")
	k.lathe("wax.d", PackedVector2Array([v2(0.013, 0.010), v2(0.011, 0.014), v2(0.0, 0.0135)]), 11)
	k.pop()
	k.pop()
	z.thing({"id": "court.petitions.answers", "p": Vector3(-60.9, 1.3, -14.2), "kind": "read", "reach": 2.6})


## a mouth of dark stone let into the lime, and how the lime looks round it
static func _lip(k: Cd, x: float, y: float, j: int) -> void:
	if j != 6:
		var f: float = 1.45 * float([1.0, 0.92, 1.12, 0.86, 1.05, 0.96, 1.0, 0.95][j])
		var lo := maxf(0.17, y - 1.0 * f)      # (as wide as whoever leans there)
		k.piece_of("stain.b", Vector3(x - 0.95 * f, lo, 0.0016), Vector3(x + 0.95 * f, lo, 0.0016), Vector3(x + 0.95 * f, y + 0.85 * f, 0.0016), Vector3(x - 0.95 * f, y + 0.85 * f, 0.0016), Rect2(-0.95, -0.85, 1.90, 0.85 + (y - lo) / f))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, y, 0)))
	k.lathe("old.d" if j == 6 else "old.p", PackedVector2Array([v2(0.212, 0.0), v2(0.212, 0.012), v2(0.204, 0.018), v2(0.150, 0.018), v2(0.122, 0.010), v2(0.100, -0.012), v2(0.074, -0.056), v2(0.050, -0.120), v2(0.036, -0.210), v2(0.033, -0.30)]), 40)
	k.lathe("void", PackedVector2Array([v2(0.034, -0.295), v2(0.0, -0.295)]), 16)
	k.pop()


## behind each: the pipe, the ear-piece, the chair with its side to the wall, and the desk
static func _station(k: Cd, j: int) -> void:
	var w := mouth(j)
	var h: float = MOUTHS[j]
	k.on_wall(v2(BACK, -42.0), v2(BACK, -14.0), v2(-67.0, -28.0), 0.0)
	var x := w + 42.0
	var line := PackedVector3Array([Vector3(x, h, -0.04), Vector3(x, h, 0.095)])
	if absf(h - EAR) > 0.12:
		line.append(Vector3(x + 0.24, h, 0.095))
		line.append(Vector3(x + 0.26, EAR, 0.095))
	line.append(Vector3(x + 0.50, EAR, 0.095))
	line.append(Vector3(x + 0.50, EAR, 0.175))
	k.tube("bron", Cd.bend(line, 0.055, 5), 0.0175, 10)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe_at("bron", v2(x, -h), PackedVector2Array([v2(0.062, 0.0), v2(0.060, 0.006), v2(0.018, 0.010)]), 18)
	k.lathe_at("bron", v2(x + 0.50, -EAR), PackedVector2Array([v2(0.0175, 0.165), v2(0.022, 0.180), v2(0.036, 0.205), v2(0.046, 0.214), v2(0.049, 0.219), v2(0.044, 0.221), v2(0.031, 0.209), v2(0.014, 0.185), v2(0.0, 0.180)]), 22)
	k.pop()
	k.bx("iron", x + 0.28, EAR - 0.026, 0.0, x + 0.30, EAR + 0.026, 0.115, 0.0, "n")
	k.pop()
	k.put(Small.chair(k), Transform3D(Basis(Vector3.UP, 0.10 * sin(j * 2.0)), Vector3(BACK - 0.40, 0, w + 0.42)))
	k.put(_desk(k), Transform3D(Basis.IDENTITY, Vector3(BACK - 0.64, 0, w + 1.26)))
	var at := Transform3D(Basis.IDENTITY, Vector3(BACK - 0.64, 0.752, w + 1.26))
	k.put(Small.pot(k, false), at * Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(0.40, 0, 0.10)))
	k.put(Small.candle(k), at * Transform3D(Basis(Vector3.UP, j * 0.7), Vector3(-0.44, 0, 0.14)))
	for i in 3 + j % 4:      # what has been said so far today
		k.push(at * Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 3.1 + j)), Vector3(0.0, 0.0022 * i, -0.06)))
		k.bx("pp.#b0a386" if i % 2 else "pp.#a79a7c", -0.115, 0.0, -0.165, 0.115, 0.0018, 0.165, 0.0, "b")
		if i == 2 + j % 4:
			for l in [9, 4, 12, 2, 7, 11, 0, 5][j]:
				k.flat("pt.#2b2520", Cd.rect2(-0.09, 0.135 - 0.021 * l, 0.09 - 0.02 * ((l * 3) % 4), 0.140 - 0.021 * l), 0.0026, true)
		k.pop()


static func _desk(k: Cd) -> String:
	if k.has_part("court_desk"):
		return "court_desk"
	var p := k.piece("court_desk")
	p.bx(OAK, -0.58, 0.712, -0.31, 0.58, 0.752, 0.31, 0.006)
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			p.bx(DARK, a * 0.53 - 0.026, 0.0, b * 0.26 - 0.026, a * 0.53 + 0.026, 0.712, b * 0.26 + 0.026, 0.0, "t")
		p.bx(DARK, a * 0.53 - 0.010, 0.60, -0.24, a * 0.53 + 0.010, 0.712, 0.24, 0.0, "t")
	p.bx(DARK, -0.51, 0.60, 0.255, 0.51, 0.712, 0.275, 0.0, "t")
	p.bx(DARK, -0.51, 0.15, 0.10, 0.51, 0.18, 0.24, 0.0)
	p.sol_box(-0.58, 0, -0.31, 0.58, 0.752, 0.31)
	return "court_desk"


## what has been written down so far, folded in three and tied up by the week: the cord goes in, and the paper stands up on both sides of it
static func _bundle(k: Cd, j: int) -> String:
	var nm := "court_bundle_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 45.0)
	k.shadeless(nm)
	var h: float = [0.112, 0.074, 0.126, 0.094, 0.058, 0.104][j]
	var hue: String = ["pp.#a39a84", "pp.#6f634e", "pp.#b8b09c", "pp.#887c65", "pp.#5b5040", "pp.#968a70"][j]
	var top := PackedVector3Array()
	var back := PackedVector3Array()
	var foot := PackedVector3Array()
	var lip := PackedVector3Array()
	for i in 11:
		var x := lerpf(-0.094, 0.094, i / 10.0)
		var g := exp(-pow(x / 0.021, 2.0))
		var e := 1.0 - 0.10 * pow(absf(x) / 0.094, 6.0)
		var y := h * (1.0 - 0.24 * g) * e
		var d := 0.285 - 0.013 * g + 0.004 * sin(x * 70.0 + j * 2.0)
		top.append(Vector3(x, y, d - 0.006))
		back.append(Vector3(x, y, 0.0))
		lip.append(Vector3(x, y - 0.004, d))
		foot.append(Vector3(x, h * 0.07 * g, d))
	p.sheet(hue, [back, top], false, -1.0)
	p.sheet(hue, [top, lip], false, -1.0)
	p.sheet("pack.o" if j % 2 else "pack", [foot, lip], false, 1.0)
	p.quad("pack.o" if j % 2 else "pack", Vector3(0.094, 0, 0.285), Vector3(0.094, 0, 0), Vector3(0.094, h * 0.90, 0), Vector3(0.094, h * 0.90, 0.285), Vector3(1, 0, 0))
	p.quad("pack.o" if j % 2 else "pack", Vector3(-0.094, 0, 0), Vector3(-0.094, 0, 0.285), Vector3(-0.094, h * 0.90, 0.285), Vector3(-0.094, h * 0.90, 0), Vector3(-1, 0, 0))
	p.tube("pt.#3f362b", PackedVector3Array([Vector3(0.0, h * 0.77, 0.02), Vector3(0.0, h * 0.772, 0.268), Vector3(0.0, h * 0.72, 0.2745), Vector3(0.0, h * 0.10, 0.2745)]), 0.0022, 4)
	if j % 3 == 0:      # (whose, and when)
		p.bx("pp.#c2b99f", 0.012, h * 0.16, 0.286, 0.046, h * 0.62, 0.2875, 0.0, "n")
	return nm


static func _bundles(z: Node3D, k: Cd, r: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 610
	Sets.on(z, r, 3, func(L: float) -> void:      # under the windows, the length of the room (its x runs north)
		var n := 20
		var w := L / n
		k.quad("pt.#1d1916", Vector3(-L * 0.5, 0.10, 0.024), Vector3(L * 0.5, 0.10, 0.024), Vector3(L * 0.5, 2.04, 0.024), Vector3(-L * 0.5, 2.04, 0.024), Vector3(0, 0, 1))
		for i in n + 1:
			k.bx(DARK, -L * 0.5 + w * i - 0.016, 0.0, 0.0, -L * 0.5 + w * i + 0.016, 2.04, 0.36, 0.0, "nbt")
		for q in 5:
			var y: float = [0.10, 0.585, 1.07, 1.555, 2.04][q]
			k.bx(DARK, -L * 0.5, y - 0.024, 0.0, L * 0.5, y, 0.37, 0.0, "new")
		for i in n:
			for q in 4:
				var y: float = [0.10, 0.585, 1.07, 1.555][q]
				if i < 2 and q > 1:      # (there is room yet for this month)
					continue
				var full := rng.randi_range(3, 5)
				for c in 6:
					var up := y
					var o := -L * 0.5 + w * i + 0.125 + 0.226 * c
					for l in full - (1 if rng.randf() < 0.35 else 0):
						var j := rng.randi_range(0, 5)
						var h: float = [0.112, 0.074, 0.126, 0.094, 0.058, 0.104][j]
						if up + h > y + 0.455:
							break
						k.put(_bundle(k, j), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)), Vector3(o + rng.randf_range(-0.006, 0.006), up, 0.045 + rng.randf_range(-0.012, 0.022))))
						up += h
		k.sol_box(-L * 0.5, 0.0, 0.0, L * 0.5, 2.04, 0.37))


## the wheel that decides: eight trays, a ministry each. It is given a turn, and what comes to lie uppermost goes there
static func _sorter(z: Node3D, k: Cd) -> void:
	var c := Vector3(-65.75, 1.30, -16.1)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.tube(DARK, PackedVector3Array([c + Vector3(s * 0.66, 0.02, 0.0), Vector3(c.x + s * 0.70, 0.0, c.z + t * 0.62)]), 0.045, 8, true)
		k.bx(DARK, c.x + minf(s * 0.60, s * 0.76), c.y - 0.12, c.z - 0.13, c.x + maxf(s * 0.60, s * 0.76), c.y + 0.10, c.z + 0.13, 0.012)
	k.tube("iron", PackedVector3Array([c - Vector3(0.80, 0, 0), c + Vector3(0.80, 0, 0)]), 0.028, 12, true)
	k.sol_box(c.x - 0.8, 0.0, c.z - 1.02, c.x + 0.8, 2.35, c.z + 1.02)
	var w := Cd.new()
	w.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))      # (y along the axle)
	w.prism(OAK, Cd.ring(8, 0.72 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), -0.50, 0.50, {})
	w.lathe("iron", PackedVector2Array([v2(0.0, 0.53), v2(0.10, 0.53), v2(0.12, 0.50)]), 16)
	w.pop()
	for j in 8:
		w.push(Transform3D(Basis(Vector3.RIGHT, TAU * j / 8.0), Vector3.ZERO))
		for s: float in [-1.0, 1.0]:
			w.bx(DARK, minf(s * 0.50, s * 0.525), 0.55, -0.40, maxf(s * 0.50, s * 0.525), 0.97, 0.40, 0.004)
		w.push(Transform3D(Basis(Vector3.RIGHT, PI / 8.0), Vector3.ZERO))      # (the board between this one and the next)
		w.bx(DARK, -0.51, 0.70, -0.012, 0.51, 1.045, 0.012, 0.003)
		w.pop()
		for i in j + 1:      # each its number, in nails
			w.ball("iron", Vector3(0.527, 0.66 + 0.045 * (i / 4), -0.07 + 0.045 * (i % 4)), 0.010, 7, 1.0)
		for i in [3, 1, 4, 0, 2, 5, 1, 2][j]:
			w.put(_bundle(w, i % 6), Transform3D(Basis(Vector3.UP, 0.1 * sin(i * 2.0 + j)), Vector3(-0.38 + 0.21 * (i % 4), 0.72 + 0.12 * (i / 4), -0.14)))
		w.tube("rope", PackedVector3Array([Vector3(-0.50, 0.90, 0.0), Vector3(0.0, 0.875, 0.0), Vector3(0.50, 0.90, 0.0)]), 0.005, 5)
		w.pop()
	var node: Node3D = z.mover("Sorter", w, Transform3D(Basis.IDENTITY, c))
	var st := {"a": 0.0, "v": 0.0, "n": 0}
	z.tick(func(dt: float) -> void:
		if float(st["v"]) <= 0.0:
			return
		var goal := TAU / 8.0 * ceilf((float(st["a"]) + 0.001) / (TAU / 8.0))
		st["v"] = maxf(float(st["v"]) - dt * 0.62, 0.0)
		st["a"] = float(st["a"]) + maxf(float(st["v"]), 0.16) * dt
		if float(st["v"]) <= 0.16 and float(st["a"]) >= goal - 0.004:
			st["a"] = goal
			st["v"] = 0.0
			if z.host != null:
				z.host.sound("wood_click", node.global_position, -2.0)
				z.host.toast("It stops at %s." % ["the physicians", "the Treasury", "the Chancellery", "the Keeper of Waters", "the temple", "the guard", "the gardens", "the Divan"][posmod(roundi(-goal / (TAU / 8.0)), 8)], "This week's go there.")
		node.basis = Basis(Vector3.RIGHT, float(st["a"])))
	z.use(c + Vector3(0.0, 0.2, -1.0), "Give it a turn", func() -> bool:
		st["n"] = int(st["n"]) + 1
		st["v"] = 1.9 + 0.6 * fposmod(int(st["n"]) * 0.618, 1.0)
		if z.host != null:
			z.host.sound("wood_creak", z.to_global(c), -4.0)
		return true, {"reach": 2.2, "sub": "It decides which ministry a petition goes to."})
	z.thing({"id": "court.sorter", "p": c + Vector3(0.0, 0.5, 0.0), "kind": "look", "reach": 2.8})


# ------------------------------------------------------------------ the gate company, who are called the Biwer after their cry
static func _company(z: Node3D) -> void:
	var k: Cd = z.k
	var C := RING
	var win: Array = []
	for j in 5:
		win.append({"x": -10.4 + 5.2 * j, "y": 2.6, "w": 0.9, "h": 1.4, "head": "trap", "orders": [[0.12, -0.02, DARK]], "rev": "wax.w", "deep": 0.42, "fill": "ja.k", "fill_d": 0.36, "lamp": [DAY, 6.2, 12.0, 0.5]})
	var hole := Cd.rect2(C.x - 0.62, C.y - 0.62, C.x + 0.62, C.y + 0.62)
	var r := Rooms.dress(z, "court.company", {"bands": [[0.0, 0.16, "old.d", 0.02], [0.16, 1.46, "lw.#6e4334"], [1.46, 1.52, "pt.bk", 0.012], [1.52, 9.0, "wax.w"]], "door": {"o": FRAME.merged({"rev": "wax.w"}, true)},
		"wall_h": 4.6, "ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.75, "board": "smok.w", "h": 0.30, "w": 0.24, "wells": [hole]}}, {"win": {1: win}})
	k.sol_floor(r["poly"], 0.0)
	# up to the wall: whoever goes on watch goes by this door, and is not seen again for four hours
	k.put(Old.postern(k), Transform3D(Basis.IDENTITY, Vector3(65.15, 0.0, -42.0)))
	# the floor, and the path they have worn round the fire: three times, whoever goes on watch
	k.flat("flag.d", r["poly"], 0.0)
	var way: Array = [PackedVector3Array(), PackedVector3Array()]
	for j in 97:
		for e in 2:
			var a := TAU * j / 96.0
			var p := C + v2(cos(a), sin(a)) * (2.52 if e == 0 else 3.42)
			way[e] = (way[e] as PackedVector3Array) + PackedVector3Array([Vector3(p.x, 0.003, p.y)])
	k.ribbon("worn.p", way[0], way[1])
	# the fire
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0, C.y)))
	k.lathe("old.d", PackedVector2Array([v2(0.84, 0.0), v2(0.82, 0.30), v2(0.79, 0.34), v2(0.60, 0.34), v2(0.57, 0.30), v2(0.55, 0.18)]), 28)
	k.lathe("ash", PackedVector2Array([v2(0.56, 0.20), v2(0.30, 0.245), v2(0.0, 0.26)]), 24)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		k.tube("burnt", PackedVector3Array([Vector3(cos(a) * 0.48, 0.27, sin(a) * 0.48), Vector3(cos(a + 0.2) * 0.06, 0.33 + 0.03 * (i % 2), sin(a + 0.2) * 0.06)]), 0.036, 8, true)
	k.lathe("g.ember", PackedVector2Array([v2(0.17, 0.262), v2(0.09, 0.290), v2(0.0, 0.296)]), 14)
	k.pop()
	k.sol_cyl(Vector3(C.x, 0, C.y), 0.84, 0.34)
	for a: float in [0.0, PI * 0.5]:
		k.put(Kitchen.flames(k, 0.52, 0.52), Transform3D(Basis(Vector3.UP, a), Vector3(C.x, 0.29, C.y)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 1.02, C.y)))      # a kettle on a chain out of the smoke hole
	k.lathe("fe.b", PackedVector2Array([v2(0.0, -0.02), v2(0.13, 0.0), v2(0.19, 0.08), v2(0.185, 0.16), v2(0.12, 0.23), v2(0.075, 0.25), v2(0.075, 0.27), v2(0.02, 0.29), v2(0.018, 0.32), v2(0.0, 0.325)]), 24)
	k.tube("fe.b", PackedVector3Array([Vector3(0.17, 0.12, 0), Vector3(0.25, 0.16, 0), Vector3(0.29, 0.25, 0)]), PackedFloat32Array([0.024, 0.018, 0.013]), 8, true)
	var bow := PackedVector3Array()
	for i in 13:
		bow.append(Vector3(0, 0.20 + 0.24 * sin(PI * i / 12.0), cos(PI * i / 12.0) * 0.165))
	k.tube("iron", bow, 0.008, 6)
	k.tube("iron", PackedVector3Array([Vector3(0, 0.44, 0), Vector3(0, 4.86, 0)]), 0.007, 6)
	k.pop()
	for e in 4:      # the smoke hole: a shaft of black boards
		k.on_wall(hole[e], hole[(e + 1) % 4], C, 0.0)
		k.quad("beam.k", Vector3(0, 4.3, 0), Vector3(1.24, 4.3, 0), Vector3(1.24, 5.9, 0), Vector3(0, 5.9, 0), Vector3.BACK)
		k.pop()
	k.flat("gl.frost", Cd.inset(hole, -0.02), 5.88, false)
	z.area(Vector3(C.x, 5.8, C.y), Vector3.DOWN, 1.1, 1.1, DAY, 19.0, 11.0, {"role": "day", "gi": 0.5, "fog": 0.8, "spec": 0.15})
	z.beam("Smoke", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(C.x, 5.7, C.y)), 1.15, 1.15, 5.2, 1.1, {"k": 0.05, "dust": 0.9, "col": DAY, "round": false})
	z.omni(Vector3(C.x, 0.72, C.y), FIRE, 5.6, 12.5, {"shadow": true, "gi": 1.4, "fog": 0.6, "flick": 0.30, "spec": 0.2, "size": 0.05})
	# eight cloaks. The one towards the door is turned the other way
	for j in 8:
		var a := PI + TAU * j / 8.0 + 0.05 * sin(j * 2.3)
		var d := v2(cos(a), sin(a))
		var at := C + d * (AWAY + 0.05 * sin(j * 1.7))
		var face := d if j == 0 else -d
		k.put(_cloak(k, j), Transform3D(Basis(Vector3.UP, atan2(face.x, face.y) + 0.10 * sin(j * 3.1)), Vector3(at.x, 0, at.y)))
		k.sol_cyl(Vector3(at.x, 0, at.y), 0.40, 1.7)
	z.use(Vector3(C.x + AWAY * cos(PI * 0.75), 1.3, C.y - AWAY * sin(PI * 0.75)), "Step into it", func() -> bool:
		return true, {"reach": 1.9, "sub": "a cloak of felt, as stiff as a board"})
	_shelf(z, k, r)
	_mess(z, k, r)
	z.bounce(Vector3(63.5, 2.3, -28.0), Vector3(9.7, 5.1, 28.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(63.5, 2.3, -28.0), Vector3(9.4, 5.0, 28.4), {"box": true, "interior": true, "ambc": Color(0.60, 0.58, 0.56), "ambe": 0.23, "off": Vector3(-2.0, -0.4, -5.0)})
	z.thing({"id": "court.company.cloaks", "p": Vector3(C.x - AWAY, 1.2, C.y), "kind": "look", "reach": 4.0})
	z.thing({"id": "court.company.ring", "p": Vector3(C.x, 0.05, C.y + 2.95), "kind": "look", "reach": 2.4})


## a shepherd's cloak, hood and all, of one piece of felt: it is worn by standing in it. Its front is +z; there is nobody in it. (Each as its owner has stood in it so far:
## height, half width, half depth, how far it gapes, how far it leans back)
const CUT := [[0.00, 0.505, 0.350, 0.34, 0.0], [0.22, 0.494, 0.338, 0.32, 0.0], [0.50, 0.480, 0.320, 0.29, 0.0], [0.80, 0.466, 0.300, 0.25, 0.0], [1.05, 0.456, 0.280, 0.22, 0.0], [1.20, 0.444, 0.258, 0.21, 0.0],
	[1.295, 0.414, 0.232, 0.22, -0.005], [1.355, 0.358, 0.206, 0.25, -0.010], [1.400, 0.280, 0.180, 0.32, -0.015], [1.430, 0.212, 0.160, 0.44, -0.015], [1.460, 0.172, 0.151, 0.62, -0.012], [1.510, 0.158, 0.157, 0.76, -0.008],
	[1.580, 0.154, 0.169, 0.84, -0.006], [1.650, 0.141, 0.170, 0.87, -0.012], [1.710, 0.112, 0.150, 0.85, -0.028], [1.755, 0.070, 0.108, 0.79, -0.052], [1.785, 0.026, 0.054, 0.70, -0.080]]
static func _felt(j: int, y: float, t: float, inward := 0.0) -> Vector3:
	var i := 0
	while i < CUT.size() - 2 and y > float(CUT[i + 1][0]):
		i += 1
	var u := clampf((y - float(CUT[i][0])) / (float(CUT[i + 1][0]) - float(CUT[i][0])), 0.0, 1.0)
	var w := lerpf(CUT[i][1], CUT[i + 1][1], u) - inward
	var d := lerpf(CUT[i][2], CUT[i + 1][2], u) - inward
	var e := lerpf(0.86, 0.72, smoothstep(0.5, 1.25, y)) if y < 1.40 else 0.95      # (squarer than an oval, and most so at the shoulders)
	var stiff := 1.0 - smoothstep(0.95, 1.38, y)
	var f := 1.0 + stiff * (0.045 * sin(t * 5.0 + j * 1.7) + 0.026 * sin(t * 9.0 + j * 2.9 + y * 0.8)) + 0.012 * sin(t * 3.0 + j + y * 3.0)
	return Vector3(signf(cos(t)) * pow(absf(cos(t)), e) * w * f, y, signf(sin(t)) * pow(absf(sin(t)), e) * d * f + lerpf(CUT[i][4], CUT[i + 1][4], u))


static func _cloak(k: Cd, j: int) -> String:
	var nm := "felt_cloak_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var key: String = ["wo.#6b655b", "wo.#37312a", "wo.#524b42", "wo.#8b8578"][j % 4]
	var outer: Array = []
	var inner: Array = []
	var lip: Array = [[], []]
	var M := 44
	for i in CUT.size():
		var y: float = CUT[i][0]
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for l in M + 1:
			var t := PI * 0.5 + float(CUT[i][3]) + (TAU - 2.0 * float(CUT[i][3])) * l / M
			var foot := 0.018 * sin(t * 2.0 + j) + 0.018 if i == 0 else 0.0      # (it does not hang quite even)
			a.append(_felt(j, y, t) + Vector3(0, foot, 0))
			b.append(_felt(j, y, t, 0.018) + Vector3(0, foot - (0.010 if y > 1.6 else 0.0), 0))
		outer.append(a)
		inner.append(b)
		(lip[0] as Array).append(PackedVector3Array([a[0], b[0]]))
		(lip[1] as Array).append(PackedVector3Array([a[M], b[M]]))
	p.sheet(key, outer, false, -1.0)
	p.sheet("wo.#14110e", inner, false, 1.0)
	for e in 2:
		p.sheet(key, lip[e], false, 1.0, true)
	p.sheet(key, [outer[outer.size() - 1], inner[inner.size() - 1]], false, 1.0, true)
	# the seam round the hood's foot; the cord it is shut with, which hangs down; and whose it is, in felt, between the shoulders
	var seam := PackedVector3Array()
	for l in M + 1:
		seam.append(_felt(j, 1.462, PI * 0.5 + 0.64 + (TAU - 1.28) * l / M, -0.002))
	p.tube("wo.#2a241d", seam, 0.0036, 5)
	var from := _felt(j, 1.33, PI * 0.5 - 0.27, -0.004)
	p.tube("rope", PackedVector3Array([from, from + Vector3(0.004, -0.14, 0.026), from + Vector3(-0.008, -0.31, 0.040)]), 0.0045, 5, true)
	for i in j + 1:
		var q := _felt(j, 1.13 - 0.042 * (i / 4), PI * 1.5 - (-0.0525 + 0.035 * (i % 4) + (0.0525 - 0.0175 * mini(j, 3))) / 0.40, -0.003)
		p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), q))
		p.lathe("wo.#1b1612" if j % 4 != 1 else "wo.#8b8578", PackedVector2Array([v2(0.0115, -0.006), v2(0.0105, 0.004), v2(0.0, 0.005)]), 9)
		p.pop()
	return nm


## where they sleep: a shelf of clay along the wall with the fire's flue in it, eight mats, and over each a peg
## a blanket a head, from home: no two of them come from one village
const WOOL := [["wo.#8a2417", "wo.#6d1a12"], ["wo.#16506a", "wo.#103c52"], ["wo.#b0762a", "wo.#8f5c1f"], ["wo.#2f5a34", "wo.#234628"], ["wo.#6a2348", "wo.#521a38"], ["wo.#a5511f", "wo.#833e17"], ["wo.#1f6f6a", "wo.#175552"], ["wo.#5b5146", "wo.#4a4138"]]
static func _shelf(z: Node3D, k: Cd, r: Dictionary) -> void:
	var c: Vector2 = r["c"]
	var y := 0.52
	var x0 := c.x + 2.15
	k.sb("ta.#54463a.m", x0 + 0.06, 0.0, -25.2, c.x + 4.5, y - 0.05, -14.05, 0.0, "tbe")
	k.bx(DARK, x0, y - 0.06, -25.28, c.x + 4.5, y, -14.0, 0.014, "be")
	k.bx("fe", x0 + 0.045, 0.10, -24.7, x0 + 0.062, 0.36, -24.3, 0.004, "e")      # (one stokes it here)
	k.bx("fe", x0 + 0.02, 0.21, -24.46, x0 + 0.05, 0.25, -24.40, 0.002)
	k.quad("g.ember", Vector3(x0 + 0.043, 0.115, -24.62), Vector3(x0 + 0.043, 0.115, -24.38), Vector3(x0 + 0.043, 0.130, -24.38), Vector3(x0 + 0.043, 0.130, -24.62), Vector3(-1, 0, 0))
	for j in 8:
		var w := -24.45 + 1.38 * j
		var at := Transform3D(Basis(Vector3.UP, 0.015 * sin(j * 2.0)), Vector3(c.x + 3.40, y, w))
		k.put(Bath.pad(k, "wo.#857d6e", 1.92, 0.80, 0.07), at)
		var own: Array = WOOL[j]
		k.put(Parts.pillow(k, "mu.#a89f8c", 0.50, 0.30, 0.09), at * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.76, 0.068, 0.0)))
		z.bed(at * Vector3(0.0, 0.072, 0.0), Vector3.LEFT)
		if j % 3 != 2:      # a blanket folded in four, or as it was thrown off
			k.push(at * Transform3D(Basis.IDENTITY, Vector3(-0.72, 0.06, 0)))
			for i in 3:
				k.bx(str(own[i % 2]), -0.20 + 0.004 * i, 0.034 * i, -0.33, 0.20 - 0.003 * i, 0.034 * (i + 1) - 0.002, 0.33, 0.012)
			k.pop()
		else:
			k.put(_thrown(k, str(own[0])), at * Transform3D(Basis.IDENTITY, Vector3(-0.35, 0.058, 0)))
		k.push(at * Transform3D(Basis.IDENTITY, Vector3(0.76, 0.06, 0)))      # what one lays one's neck on
		k.loft(OAK, [[Cd.rect2(-0.065, -0.14, 0.065, 0.14), 0.0], [Cd.rect2(-0.048, -0.12, 0.048, 0.12), 0.06], [Cd.rect2(-0.055, -0.15, 0.055, 0.15), 0.105]], false, {"top": true})
		k.pop()
		if j != 5:      # a cap on its peg; one is out
			k.push(Transform3D(Basis(Vector3.BACK, 0.35), Vector3(c.x + 4.38, 1.72, w)))
			k.lathe("wo.#5c1712", PackedVector2Array([v2(0.105, -0.10), v2(0.108, -0.04), v2(0.095, 0.02), v2(0.06, 0.055), v2(0.0, 0.066)]), 18)
			k.pop()
		k.tube("iron", PackedVector3Array([Vector3(c.x + 4.5, 1.74, w), Vector3(c.x + 4.40, 1.74, w), Vector3(c.x + 4.38, 1.78, w)]), 0.008, 6, true)
	for w: float in [-20.0, -15.4]:
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.4, 2.80, w)))
		k.tube("iron", PackedVector3Array([Vector3(c.x + 0.4, 2.80, w), Vector3(c.x + 0.4, 4.30, w)]), 0.005, 5)
		z.omni(Vector3(c.x + 0.4, 2.52, w), TALLOW, 0.9, 6.5, EVE)
	z.thing({"id": "court.company.beds", "p": Vector3(c.x + 2.6, 0.7, -19.6), "kind": "sit", "reach": 2.6})
	z.thing({"id": "court.company.cap", "p": Vector3(c.x + 4.3, 1.74, -24.45 + 1.38 * 5), "kind": "look", "reach": 3.2})


static func _thrown(k: Cd, key: String) -> String:
	var nm := "court_thrown_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	Parts.cloth(p, key, 1.1, 0.74, 26, 18, func(u: float, v: float) -> Vector3:
		var a := u * 1.10 - 0.55
		var b := v * 0.74 - 0.37
		var lift := 0.028 + 0.045 * maxf(0.0, sin(a * 11.0 + b * 4.0)) * (1.0 - absf(b) * 1.6) + 0.03 * maxf(0.0, sin(b * 13.0 - a * 5.0 + 1.0))
		return Vector3(a * (1.0 - 0.16 * absf(sin(b * 5.0))), lift * minf(1.0, 6.0 * minf(minf(u, 1.0 - u), minf(v, 1.0 - v)) + 0.15), b), true, false)
	return nm


## the other end: a table, their pikes, the drum by which the hours are told
static func _mess(z: Node3D, k: Cd, r: Dictionary) -> void:
	var c: Vector2 = r["c"]
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x - 0.6, 0, -37.0)))
	for i in 3:
		k.bx(OAK, -0.42 + 0.282 * i, 0.71, -1.7, -0.42 + 0.282 * i + 0.277, 0.755, 1.7, 0.006)
	for w: float in [-1.35, 1.35]:
		k.bx(DARK, -0.36, 0.64, w - 0.04, 0.36, 0.71, w + 0.04, 0.0)
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, s * 0.31 - 0.035, 0.0, w - 0.035, s * 0.31 + 0.035, 0.64, w + 0.035, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx(OAK, s * 0.80 - 0.14, 0.41, -1.6, s * 0.80 + 0.14, 0.45, 1.6, 0.006)
		for w: float in [-1.3, 1.3]:
			k.bx(DARK, s * 0.80 - 0.11, 0.0, w - 0.03, s * 0.80 + 0.11, 0.41, w + 0.03, 0.0)
		k.sol_box(s * 0.80 - 0.14, 0, -1.6, s * 0.80 + 0.14, 0.45, 1.6)
	k.sol_box(-0.42, 0, -1.7, 0.42, 0.755, 1.7)
	for i in 8:
		k.put(Small._empty(k), Transform3D(Basis.IDENTITY, Vector3((1.0 if i % 2 else -1.0) * 0.27, 0.755, -1.2 + 0.78 * (i / 2) + 0.03 * sin(i * 4.0))))
	k.put(Kitchen.platter(k, "food.bread", 0.16), Transform3D(Basis.IDENTITY, Vector3(0.02, 0.755, 0.55)))
	k.put(Parts.ewer(k, 0.32, "tin"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.03, 0.755, -0.75)))
	k.put(Small.candle(k), Transform3D(Basis.IDENTITY, Vector3(-0.02, 0.755, 0.0)))
	k.pop()
	z.omni(Vector3(c.x - 0.6, 1.15, -37.0), TALLOW, 1.0, 6.0, EVE)
	Sets.on(z, r, 0, func(_L: float) -> void:
		for y: float in [0.34, 2.30]:
			k.bx(DARK, -3.9, y, 0.0, 0.9, y + 0.09, 0.12, 0.006, "n")
		k.bx(DARK, -3.9, 0.0, 0.0, 0.9, 0.06, 0.34, 0.006, "nb")
		for i in 23:
			if i != 14:
				k.put(Arms._pike(k), Transform3D(Basis(Vector3.BACK, 0.004 * sin(i * 2.3)) * Basis(Vector3.RIGHT, -0.045) * Basis.from_scale(Vector3(0.92, 0.80, 0.92)), Vector3(-3.78 + 0.205 * i, 0.06, 0.24)))
		k.sol_box(-3.9, 0.0, 0.0, 0.9, 3.0, 0.36))
	z.prop("xanadu_common_hour_drum", Vector3(c.x + 3.2, 0, -40.3), -0.5, 1.0, PALE)
	z.prop("xanadu_common_alarm_gong", Vector3(c.x - 3.5, 0, -32.6), PI * 0.5, 1.0, PALE)
	z.thing({"id": "court.company.pikes", "p": Vector3(c.x - 1.5, 1.6, -41.7), "kind": "look", "reach": 3.0})
	z.use(Vector3(c.x + 3.2, 1.0, -40.3), "Strike the hour", func() -> bool:
		if z.host != null:
			z.host.sound("drum_low", z.to_global(Vector3(c.x + 3.2, 1.0, -40.3)), 0.0)
		return true, {"reach": 2.0})
	z.thing({"id": "court.company.drum", "p": Vector3(c.x + 3.2, 1.0, -40.3), "kind": "use", "reach": 2.6})


# ------------------------------------------------------------------ the Keeper of Waters
## how deep the sea breathes at an hour (counted from the first), -1 to 1: the line on her walls (cd_tide.gdshader)
static func tide(hours: float) -> float:
	var t := hours / 12.0
	return (sin(TAU * fposmod(t, 1.0)) + 0.42 * sin(TAU * fposmod(t * 1.0345 + 0.19, 1.0)) + 0.20 * sin(TAU * fposmod(t * 0.5 + 0.06, 1.0))) / 1.62


static func _keeper(z: Node3D) -> void:
	var k: Cd = z.k
	var c := SHAFT
	var frame := {"head": "persian", "orders": [[0.10, -0.02, DARK]], "rev": LIME, "deep": 0.42, "fill": "ja.w", "fill_d": 0.36, "y": 1.7, "w": 1.2, "h": 2.1, "lamp": [DAY, 3.4, 11.0, 0.5]}
	var r := Rooms.dress(z, "court.keeper", {"bands": [[0.0, 0.10, "old.d", 0.02], [0.10, 0.78, "oak.d", 0.012], [0.78, 0.82, DARK, 0.03], [0.82, 4.50, "tide"], [4.50, 9.0, LIME]], "door": {"w": FRAME},
		"wall_h": 4.6, "ceil": {"k": "beams", "beam": DARK, "bracket": DARK, "gold": DARK, "gap": 1.45, "board": LIME, "h": 0.24, "w": 0.17}},
		{"win": {3: [frame.merged({"x": -2.6}), frame.merged({"x": 2.6})]}})
	# the floor, and the shaft in the middle of it: the light in the room comes up out of it
	var hole := Cd.ring(48, 1.72, c)
	for q: PackedVector2Array in Rooms.cut(r["poly"], [hole]):
		k.flat("scrub", q, 0.0)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(c.x - 4.6, c.y - 5.1, c.x + 4.6, c.y + 5.1), [Cd.ring(12, 1.72, c)]):
		k.sol_floor(q, 0.0)
	k.lathe_at("old.d", c, PackedVector2Array([v2(2.02, 0.0), v2(2.0, 0.035), v2(1.76, 0.035), v2(1.70, 0.015), v2(1.70, -0.5)]), 48)
	var rail := PackedVector3Array()
	for j in 45:      # (the stair comes up on the south-east, and there it is open)
		var th := 1.35 + (TAU - 1.15) * j / 44.0
		rail.append(Vector3(c.x + cos(th) * 1.86, 0.95, c.y + sin(th) * 1.86))
		if j % 4 == 0:
			k.tube("iron", PackedVector3Array([rail[-1] - Vector3(0, 0.92, 0), rail[-1]]), 0.012, 6)
			if j < 44:
				var t2 := 1.35 + (TAU - 1.15) * (j + 2) / 44.0
				k.sol_cyl(Vector3(c.x + cos(t2) * 1.86, 0.0, c.y + sin(t2) * 1.86), 0.27, 1.0)
	k.tube(OAK, rail, 0.022, 8, true)
	var down: Cd = z.stand_in("sea")
	down.push(Transform3D(Basis.IDENTITY, Vector3(0, -7.0, 0)))
	Sea.shaft(down, c, 7.0)
	down.pop()
	down.cols.clear()
	z.omni(Vector3(c.x + 1.9, -5.6, c.y), Color(0.52, 0.80, 0.88), 3.4, 9.0, {"gi": 0.8, "flick": 0.10, "spec": 0.3})
	z.spot(Vector3(c.x + 0.7, -4.6, c.y - 0.6), Vector3(c.x, 4.6, c.y), Color(0.56, 0.84, 0.92), 7.0, 11.5, 30.0, {"fog": 0.6, "gi": 1.2, "flick": 0.16, "edge": 0.7, "spec": 0.2})
	_valves(z, k, r)
	_pen(z, k)
	# how she lives
	Rooms.furnish(z, r, [["xanadu_common_bed", -3.75, 3.7, 0.0], ["xanadu_common_robe_rack", 4.0, 3.2, -90.0], ["xanadu_common_chest", -3.95, 1.2, 90.0]], PALE)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x + 1.55, 0, c.y + 4.45)))      # her desk stands to the wall, and she sits with her back to the shaft
	k.put(_desk(k), Transform3D.IDENTITY)
	k.put(Small.pot(k, false), Transform3D(Basis.IDENTITY, Vector3(0.40, 0.752, 0.02)))
	k.put(Small.candle(k), Transform3D(Basis.IDENTITY, Vector3(-0.46, 0.752, -0.10)))
	k.push(Transform3D(Basis(Vector3.UP, 0.1), Vector3(0.02, 0.754, 0.06)))
	for i in 3:
		k.bx("pp.#a99c7e", -0.20 + 0.01 * i, 0.002 * i, -0.13, 0.19 + 0.01 * i, 0.002 * i + 0.0018, 0.12, 0.0, "b")
	k.pop()
	k.put(Small.chair(k), Transform3D(Basis(Vector3.UP, PI + 0.2), Vector3(0.0, 0, 0.78)))
	k.pop()
	z.omni(Vector3(c.x + 1.9, 1.35, c.y + 4.2), TALLOW, 0.9, 5.0, EVE)
	k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, Vector3(c.x - 2.7, 2.55, c.y - 2.9)))
	k.tube("iron", PackedVector3Array([Vector3(c.x - 2.7, 2.55, c.y - 2.9), Vector3(c.x - 2.7, 4.36, c.y - 2.9)]), 0.005, 5)
	z.omni(Vector3(c.x - 2.7, 2.25, c.y - 2.9), TALLOW, 1.1, 7.0, EVE)
	# she is as far as that with the pasting: a ladder, a pot of paste, a brush
	k.put(Small.ladder(k, 3.2, 0.75), Transform3D(Basis(Vector3.UP, PI), Vector3(-62.55, 0, 23.38 - 0.78)))
	k.put(Shed.bucket(k, "stave"), Transform3D(Basis.IDENTITY, Vector3(-63.25, 0, 23.0)))
	k.lathe_at("pt.#b3ab97", v2(-63.25, 23.0), PackedVector2Array([v2(0.162, 0.243), v2(0.10, 0.246), v2(0.0, 0.244)]), 14)
	k.tube(OAK, PackedVector3Array([Vector3(-63.3, 0.10, 23.0), Vector3(-63.12, 0.52, 23.10)]), 0.010, 6, true)
	z.bounce(Vector3(c.x, 2.3, c.y), Vector3(9.6, 5.0, 10.6), {"sub": 1, "interior": true, "energy": 0.9, "prop": 0.7})
	z.probe(Vector3(c.x, 2.3, c.y), Vector3(9.4, 5.0, 10.4), {"box": true, "interior": true, "ambc": Color(0.55, 0.66, 0.70), "ambe": 0.12, "off": Vector3(2.6, 0.0, -2.4)})
	z.thing({"id": "court.keeper.sea", "p": Vector3(-59.2, 1.8, 21.4), "kind": "read", "reach": 4.0})
	z.thing({"id": "court.keeper.quiet", "p": Vector3(-64.4, 1.525, 23.3), "kind": "read", "reach": 2.4})
	z.thing({"id": "court.keeper.shaft", "p": Vector3(c.x - 1.2, 0.0, c.y - 0.9), "kind": "look", "reach": 3.2})
	z.thing({"id": "court.waterbook", "p": Vector3(c.x + 1.55, 0.85, c.y + 4.4), "kind": "read", "reach": 2.2})


## the eight wheels, all alike, each its number in nails; beside each a glass shows how much it lets run
static func _valves(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(L: float) -> void:
		k.tube("pipe", PackedVector3Array([Vector3(-L * 0.5 + 0.1, 0.42, 0.20), Vector3(L * 0.5 - 0.1, 0.42, 0.20)]), 0.115, 18, true)
		for j in 8:
			var x := -3.64 + 1.04 * j
			k.tube("bron", PackedVector3Array([Vector3(x - 0.10, 0.42, 0.20), Vector3(x + 0.10, 0.42, 0.20)]), 0.132, 18, true)
			k.tube("pipe", PackedVector3Array([Vector3(x, 0.42, 0.20), Vector3(x, 4.40, 0.20)]), 0.050, 14)
			k.tube("bron", PackedVector3Array([Vector3(x, 1.10, 0.20), Vector3(x, 1.32, 0.20)]), 0.088, 16, true)
			k.tube("bron", PackedVector3Array([Vector3(x, 1.21, 0.20), Vector3(x, 1.21, 0.42)]), 0.020, 8)
			k.put(k.wheel_part("bron", 6, 0.10), Transform3D(Basis(Vector3(0, 0, 1), j * 0.41).scaled(Vector3.ONE * 0.22), Vector3(x, 1.21, 0.40)))
			var full := 0.10 + 0.80 * fposmod(j * 0.377 + 0.2, 1.0)
			k.tube("glass", PackedVector3Array([Vector3(x + 0.30, 1.0, 0.16), Vector3(x + 0.30, 2.0, 0.16)]), 0.026, 12, true)
			k.tube("cu.#1c2a30", PackedVector3Array([Vector3(x + 0.30, 1.005, 0.16), Vector3(x + 0.30, 1.0 + 0.95 * full, 0.16)]), 0.019, 10, true)
			for y: float in [0.98, 2.0]:
				k.tube("bron", PackedVector3Array([Vector3(x + 0.30, y - 0.02, 0.16), Vector3(x + 0.30, y + 0.04, 0.16)]), 0.034, 12, true)
				k.tube("bron", PackedVector3Array([Vector3(x + 0.30, y + 0.01, 0.16), Vector3(x + 0.03, y + 0.01, 0.19)]), 0.009, 6)
			k.bx("bron.d", x - 0.085, 2.22, 0.245, x + 0.085, 2.36, 0.256, 0.003)
			for i in j + 1:
				k.lathe_z("tin", Vector3(x - 0.051 + 0.034 * (i % 4), 2.31 - 0.040 * (i / 4), 0.255), 0.0085, 0.005, 8)
			k.tube("iron", PackedVector3Array([Vector3(x, 2.29, 0.20), Vector3(x, 2.29, 0.25)]), 0.02, 6)
		k.sol_box(-L * 0.5, 0.0, 0.0, L * 0.5, 2.4, 0.45))
	z.thing({"id": "court.valves", "p": Rooms.p3(r, 0.0, 1.3, -4.4), "kind": "use", "reach": 2.6})


## the pen: a wire over two wheels to a float on the sea, a drum of paper that a clock turns round
static func _pen(z: Node3D, k: Cd) -> void:
	var c := SHAFT
	var at := Vector3(c.x - 2.36, 0, c.y)
	k.push(Transform3D(Basis.IDENTITY, at))
	k.bx("old.d", -0.24, 0.0, -0.24, 0.24, 0.80, 0.24, 0.012, "b")
	k.bx("bron.d", -0.20, 0.80, -0.20, 0.20, 0.93, 0.20, 0.008, "b")
	k.lathe("bron", PackedVector2Array([v2(0.155, 0.93), v2(0.155, 0.945), v2(0.142, 0.948)]), 32)
	k.lathe("tide", PackedVector2Array([v2(0.140, 0.945), v2(0.140, 1.165)]), 32)
	k.lathe("bron", PackedVector2Array([v2(0.142, 1.162), v2(0.155, 1.165), v2(0.155, 1.180), v2(0.02, 1.184), v2(0.012, 1.24), v2(0.0, 1.245)]), 32)
	for s: float in [-0.13, 0.13]:      # the two rods the pen runs on
		k.tube("tin", PackedVector3Array([Vector3(0.215, 0.90, s), Vector3(0.215, 1.62, s)]), 0.005, 7)
	k.bx("bron", 0.195, 1.60, -0.15, 0.235, 1.63, 0.15, 0.003)
	k.pop()
	k.sol_box(at.x - 0.26, 0.0, at.z - 0.26, at.x + 0.26, 1.2, at.z + 0.26)
	# the wire: up from the pen, over two wheels under the beam, and down the shaft between the stair and the rock
	var over := 3.86
	var a := at.x + 0.215
	var b := c.x - 1.635
	k.bx(DARK, a - 0.20, over + 0.10, c.y - 0.035, b + 0.20, over + 0.19, c.y + 0.035, 0.004)
	for x: float in [a - 0.12, b + 0.12]:
		k.tube("iron", PackedVector3Array([Vector3(x, over + 0.19, c.y), Vector3(x, 4.40, c.y)]), 0.010, 6)
	for x: float in [a + 0.06, b - 0.06]:
		k.put(k.wheel_part("bron", 5, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(0.06, 0.06, 0.06)), Vector3(x, over, c.y)))
		k.tube("iron", PackedVector3Array([Vector3(x, over, c.y - 0.02), Vector3(x, over, c.y + 0.02), Vector3(x, over + 0.11, c.y + 0.02)]), 0.004, 5)
	k.tube("iron", PackedVector3Array([Vector3(a + 0.06, over + 0.062, c.y), Vector3(b - 0.06, over + 0.062, c.y)]), 0.0022, 4)
	k.tube("iron", PackedVector3Array([Vector3(b, over, c.y), Vector3(b, -6.9, c.y)]), 0.0022, 4)
	var pen := Cd.new()
	pen.bx("bron", -0.018, -0.022, -0.145, 0.018, 0.022, 0.145, 0.003)
	pen.bx("bron.d", -0.020, 0.022, -0.03, 0.020, 0.075, 0.03, 0.003)      # (a weight on it, or the sea would not be able to lower it)
	pen.tube("pt.#a99f8c", PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(-0.045, 0.012, 0.0), Vector3(-0.0725, 0.0, 0.0)]), PackedFloat32Array([0.006, 0.004, 0.0012]), 7, true)
	pen.tube("iron", PackedVector3Array([Vector3(0, 0.075, 0), Vector3(0, 2.80, 0)]), 0.0022, 4)
	var node: Node3D = z.mover("Pen", pen, Transform3D(Basis.IDENTITY, Vector3(a, 1.055, c.y)))
	z.tick(func(_dt: float) -> void:
		if z.host != null:
			node.position.y = 1.055 + 0.075 * tide(float(z.host.sim_day) * 24.0 + float(z.host.sim_hour)))
	z.thing({"id": "court.keeper.pen", "p": Vector3(at.x + 0.1, 1.1, at.z), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the two iwans
static func _iwan(z: Node3D, e: float) -> void:
	var k: Cd = z.k
	var night := e < 0.0
	var metal := "silv" if night else "bron"
	# (by night the tiles are the other way about: the stars nearly black, and on them silver, one flower in three bright)
	var wall: String = z.mats.call("like", "iwan.night", "sx.#1c3a7a", {"white": Vector3(0.016, 0.026, 0.085), "pen": Vector3(0.34, 0.38, 0.46), "gold": Vector3(0.62, 0.65, 0.70)}) if night else "lw.#b07d50"
	var above := "ta.#16307c.m" if night else "lw.#b99558"
	var cells: Array = ["tl.bl", "gn.nv"] if night else ["gn.go", "gn.wh"]
	var jamb := {"head": "persian", "orders": [[0.07, -0.05, metal], [0.36, 0.04, "mbro" if night else "kash"], [0.05, 0.06, metal]], "rev": "cu.#30343b" if night else "cu.#8c8371"}
	var r := Rooms.dress(z, "court.iwan_w" if night else "court.iwan_e", {
		"floor": {"key": "cu.sl" if night else "cu.#8c8371", "border": [[0.4, "noir" if night else "cu.#5f584b"], [0.05, "silv" if night else "brass"]], "pic": ["fi.wave" if night else "fi.waved", 6.4, 6.4, "circle"], "rim": "silv" if night else "brass"},
		"bands": [[0.0, 0.2, "noir" if night else "cu.#4a4336", 0.03], [0.2, 1.7, "zel.b" if night else "kash"], [1.7, 1.76, metal, 0.03], [1.76, 7.4, wall], [7.4, 7.44, metal, 0.03], [7.44, 9.0, above]],
		"frieze": {"ids": ["midway", "mingled"] if night else ["miles", "mazy"], "y": 7.55, "h": 0.72, "key": "ink.o" if night else "ink.s", "gold": metal},
		"at": {"court.arc_w": jamb, "court.arc_e": jamb, "night.garden": jamb.merged({"deep": 0.9}), "street.count": jamb.merged({"deep": 0.9})},
		"wall": [{"what": "niche", "w": 1.3, "h": 2.7, "y": 2.3, "head": "persian", "gap": 1.1, "orders": [[0.04, -0.03, metal], [0.11, 0.04, "cu.#30343b" if night else "cu.#5b5140"]], "niche": {"back": "pi.deep" if night else "pi.dawn", "hood": cells, "edge": metal, "deep": 0.13, "tiers": 4, "cells": 5, "floor": "noir" if night else "cu.cm"}, "rev": "gz.nv" if night else "gn.go"}],
		"wall_h": 8.5, "ceil": {"k": "dome", "r": 3.8, "soffit": above, "ring": cells, "tiers": 4, "hi": 1.3, "out": 0.2, "drum": 0.6, "dkey": above, "h": 2.9, "cells_dome": cells, "dtiers": 9, "dcells": 24, "edge": metal}})
	k.sol_floor(r["poly"], 0.0)
	# the gardens lie a foot higher: a step across the arch, and its sill. (On the street's side the way bends in here: the arch out stands four metres south of the one in,
	# so that nobody in the street looks into the court)
	var zc := 0.0 if night else 4.0
	var sill := "cu.#30343b" if night else "cu.#8c8371"
	k.bx(sill, minf(e * 67.95, e * 68.5), 0.0, zc - 2.75, maxf(e * 67.95, e * 68.5), 0.15, zc + 2.75, 0.02, "b")
	k.bx(sill, minf(e * 68.49, e * 69.85), 0.0, zc - 2.5, maxf(e * 68.49, e * 69.85), 0.302, zc + 2.5, 0.015, "b")
	var ramp := PackedVector3Array()
	for q: Array in [[67.7, 0.0], [68.5, 0.302], [69.85, 0.302]]:
		for s: float in [-2.75, 2.75]:
			ramp.append(Vector3(e * float(q[0]), q[1], zc + s))
			ramp.append(Vector3(e * float(q[0]), -0.2, zc + s))
	k.sol_hull(ramp)
	Sets.niches(z, r, func(j: int, _op: Dictionary) -> void:
		if j % 2 == 0:
			k.put(Parts.jar(k, 1.15, "gz.#141c2c" if night else "terr", metal), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.42)))
		else:
			k.put(Bath.stem(k, 1.25), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.40))))
	for j: int in [0, 2]:      # who waits for a friend waits here
		Sets.seat(z, r, j, -4.0, 4.0, {"base": "cu.#262a32" if night else "cu.#5b5140", "bed": "vt.nv" if night else "vt.#8a2a14", "cushions": ["br.opal", "ab.blue", "da.vi", "rd.sea"] if night else ["br.suns", "ab.gold", "rd.madder", "br.horn"], "d": 0.9})
		Sets.tray(z, r, 0.0, -5.2 if j == 0 else 5.2, ["nuts", "fruit"] if j == 0 else ["bread", "nuts"], {"r": 0.36, "h": 0.40, "key": "tin" if night else "bron", "ewer": true})
	var c: Vector2 = r["c"]
	k.put(_crown(k, night), Transform3D(Basis.IDENTITY, Vector3(c.x, 5.3, c.y)))
	k.tube("iron", PackedVector3Array([Vector3(c.x, 6.7, c.y), Vector3(c.x, 11.6, c.y)]), 0.010, 6)
	z.omni(Vector3(c.x, 5.1, c.y), Color(0.92, 0.92, 0.94) if night else TALLOW, 4.4, 13.0, EVE.merged({"shadow": true, "by": 0.55 if night else 0.22}, true))
	for s: float in [-1.0, 1.0]:
		for x: float in [-3.7, 3.7]:
			var p := Vector3(c.x + x, 0, c.y + s * 3.5)
			k.put(Bath.stem(k, 1.55), Transform3D(Basis.IDENTITY, p))
			k.sol_cyl(p, 0.10, 1.5)
			z.omni(p + Vector3(0, 1.7, 0), TALLOW, 0.55, 4.0, {"role": "eve", "by": 0.25, "gi": 0.6, "flick": 0.2, "spec": 0.2, "nogi": true})
	z.probe(Rooms.p3(r, 0, 5.0, 0), Vector3(9.9, 12.0, 14.4), {"box": true, "interior": true, "ambc": Color(0.46, 0.52, 0.66) if night else Color(0.82, 0.74, 0.60), "ambe": 0.34, "off": Vector3(0, -3.0, 0)})
	z.thing({"id": "court.iwan." + ("w" if night else "e"), "p": Rooms.p3(r, 0, 1.4, 0), "kind": "look", "reach": 3.0})


## a hoop as wide as a man is tall, with eighteen dishes of oil on it
static func _crown(k: Cd, night: bool) -> String:
	var nm := "court_crown_%d" % int(night)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 200.0)
	k.shadeless(nm)
	var key := "tin" if night else "bron"
	for q: Array in [[0.95, 0.0], [0.95, 0.10]]:
		var c := PackedVector3Array()
		for j in 49:
			c.append(Vector3(cos(TAU * j / 48.0) * float(q[0]), q[1], sin(TAU * j / 48.0) * float(q[0])))
		p.tube(key, c, 0.011, 7)
	for j in 18:
		var a := TAU * j / 18.0
		var d := v2(cos(a), sin(a)) * 0.95
		p.tube(key, PackedVector3Array([Vector3(d.x, 0.0, d.y), Vector3(d.x, 0.13, d.y)]), 0.005, 5)
		p.lathe_at(key, d, PackedVector2Array([v2(0.0, 0.125), v2(0.020, 0.130), v2(0.050, 0.156), v2(0.052, 0.163), v2(0.045, 0.161), v2(0.0, 0.142)]), 12)
		p.lathe_at("ln.#e8a456", d, PackedVector2Array([v2(0.0, 0.150), v2(0.011, 0.170), v2(0.010, 0.200), v2(0.0, 0.240)]), 7)
		if j % 6 == 0:
			p.tube("iron", PackedVector3Array([Vector3(d.x, 0.10, d.y), Vector3(0, 1.42, 0)]), 0.005, 5)
	return nm


# ------------------------------------------------------------------ the Lung
static func _lung(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "court.lung", {
		"floor": {"key": "flag.d"}, "bands": [[0.0, 1.0, "poly"], [1.0, 9.0, "wax.w"]], "door": {"w": FRAME.merged({"rev": "wax.w"}, true)},
		"wall_h": 2.7, "ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.5, "board": "poly", "h": 0.16, "w": 0.24}})
	k.sol_floor(r["poly"], 0.0)
	k.flat("old.d", Cd.rect2(14.12, 32.86, 14.86, 33.94), 0.0)      # (the sill, through the terrace's own wall)
	var c: Vector2 = r["c"]
	# the pipe from the tank on the south wall, forty centimetres of lead, and what goes on to the fountain
	const PIPE := 1.61      # how far off the room's middle it lies: between it and the bellows somebody has to get past with a can of grease
	k.tube("pipe", PackedVector3Array([Vector3(c.x - 13.4, 0.55, c.y + PIPE), Vector3(c.x + 9.8, 0.55, c.y + PIPE)]), 0.20, 20, true)
	for j in 12:
		k.tube("bron.d", PackedVector3Array([Vector3(c.x - 12.6 + 2.0 * j, 0.55, c.y + PIPE), Vector3(c.x - 12.5 + 2.0 * j, 0.55, c.y + PIPE)]), 0.245, 20, true)
		k.bx("old.d", c.x - 12.65 + 2.0 * j, 0.0, c.y + PIPE - 0.23, c.x - 12.45 + 2.0 * j, 0.34, c.y + PIPE + 0.23, 0.01, "b")
	k.sol_box(c.x - 13.5, 0.0, c.y + PIPE - 0.23, c.x + 9.9, 0.8, c.y + 1.95)
	# three bellows of black oxhide with iron hoops: they fill for a minute, and then they are let go
	var bag := Cd.new()
	var prof := PackedVector2Array([v2(0.0, 0.0), v2(0.84, 0.0)])
	for j in 9:
		for q: Array in [[0.905, 0.022], [0.952, 0.055], [0.905, 0.088], [0.822, 0.110]]:
			prof.append(v2(q[0], 0.11 * j + float(q[1])))
	prof.append(v2(0.0, 0.99))
	bag.lathe("le.#241c16", prof, 48)
	for j in 9:
		bag.lathe("iron", PackedVector2Array([v2(0.946, 0.11 * j + 0.044), v2(0.964, 0.11 * j + 0.055), v2(0.946, 0.11 * j + 0.066)]), 48)
	var bags: Array = []
	for j in 3:
		var p := Vector3(c.x - 7.4 + 5.2 * j, 0.34, c.y - 0.72)
		k.push(Transform3D(Basis.IDENTITY, p))
		k.lathe("old.d", PackedVector2Array([v2(1.12, -0.34), v2(1.12, -0.08), v2(1.02, -0.02), v2(0.0, -0.02)]), 40)
		k.tube("pipe", Cd.bend(PackedVector3Array([Vector3(0, -0.17, 1.0), Vector3(0, -0.17, 1.24), Vector3(0, -0.46, 1.24)]), 0.09, 4), 0.09, 14)      # (it goes over under the floor)
		k.bx("iron", -0.20, -0.36, 1.32, 0.20, -0.325, 1.98, 0.006, "b")
		for i in 5:
			k.bx("fe", -0.16, -0.326, 1.40 + i * 0.115, 0.16, -0.318, 1.44 + i * 0.115, 0.0, "b")
		k.tube("pipe", PackedVector3Array([Vector3(0, -0.46, 2.12), Vector3(0, 0.16, 2.12), Vector3(0, 0.21, 2.30)]), 0.09, 14)
		for a in 3:      # the guides its lid runs on
			var th := TAU * a / 3.0 + 0.5
			k.tube("iron", PackedVector3Array([Vector3(cos(th) * 1.06, -0.05, sin(th) * 1.06), Vector3(cos(th) * 1.06, 2.05, sin(th) * 1.06)]), 0.020, 8)
		k.sol_cyl(Vector3(0, -0.34, 0), 1.12, 2.2)
		k.pop()
		var m: Node3D = z.mover("Bellows%d" % j, bag, Transform3D(Basis.IDENTITY, p))
		var lid := Cd.new()
		lid.lathe("bron.d", PackedVector2Array([v2(1.10, -0.03), v2(1.13, 0.0), v2(1.10, 0.04), v2(0.95, 0.055), v2(0.30, 0.075), v2(0.10, 0.09), v2(0.0, 0.09)]), 48)
		for i in 6:      # (stones on it, to press it down)
			lid.push(Transform3D(Basis(Vector3.UP, i * 1.9), Vector3(cos(i * 1.05) * 0.55, 0.062, sin(i * 1.05) * 0.55)))
			lid.prism("old.b", Cd.ring(7, 0.17 + 0.03 * sin(i * 2.0), Vector2.ZERO, i), 0.0, 0.13 + 0.03 * (i % 2), {"ch": 0.03})
			lid.pop()
		var top: Node3D = z.mover("Lid%d" % j, lid, Transform3D(Basis.IDENTITY, p + Vector3(0, 1.0, 0)))
		bags.append([m, top, p])
	z.tick(func(_dt: float) -> void:
		var st: Dictionary = z.get_meta("breath", {"t": 0.0})
		var t := fposmod(float(st["t"]), Water.FILL + Water.BURST)
		var full := 0.0
		if t < Water.FILL:
			full = smoothstep(0.0, 1.0, t / Water.FILL)
		else:
			full = 1.0 - clampf((t - Water.FILL) / Water.BURST, 0.0, 1.0)
		for q: Array in bags:
			var h := lerpf(0.42, 1.42, full)
			(q[0] as Node3D).scale = Vector3(1.0, h, 1.0)
			(q[1] as Node3D).position = (q[2] as Vector3) + Vector3(0, 0.99 * h, 0))
	# the valve of the Breath, as wide as a man's arms: seven nails
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x + 8.2, 1.35, c.y + 1.1)))
	k.tube("bron", PackedVector3Array([Vector3(0, -0.7, -0.3), Vector3(0, 0.0, -0.3), Vector3(0, 0.0, 0.0)]), 0.05, 10)
	k.put(k.wheel_part("bron", 8, 0.07), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3.ZERO))
	k.pop()
	Rooms.furnish(z, r, [["xanadu_common_stool", 9.4, -0.6, 0.0]], PALE)
	k.bx(OAK, c.x + 10.9, 0.42, c.y - 1.86, c.x + 12.9, 0.46, c.y - 1.46, 0.006)
	for x: float in [11.1, 12.7]:
		k.bx(DARK, c.x + x - 0.05, 0.0, c.y - 1.84, c.x + x + 0.05, 0.42, c.y - 1.5, 0.0)
	k.sol_box(c.x + 10.9, 0.0, c.y - 1.9, c.x + 12.9, 0.46, c.y - 1.46)
	k.put(Shed.bucket(k, "stave"), Transform3D(Basis.IDENTITY, Vector3(c.x + 10.2, 0, c.y - 1.5)))      # (grease)
	for x: float in [-10.0, -4.8, 0.4, 5.6, 11.4]:
		k.put(Stores._lantern(k), Transform3D(Basis(Vector3.UP, x), Vector3(c.x + x, 2.46, c.y + 0.75)))
		z.omni(Vector3(c.x + x, 2.02, c.y + 0.75), TALLOW, 1.15, 5.6, {"gi": 1.0, "fog": 0.5, "flick": 0.15, "spec": 0.25})
	z.probe(Rooms.p3(r, 0, 1.3, 0), Vector3(27.6, 3.0, 4.2), {"box": true, "interior": true, "ambc": Color(0.60, 0.56, 0.52), "ambe": 0.12, "off": Vector3(4.0, 0.2, 0)})
	z.thing({"id": "court.lung", "p": Rooms.p3(r, 0.4, 1.4, -0.9), "kind": "look", "reach": 2.6})
	z.thing({"id": "court.breath", "p": Rooms.p3(r, 8.2, 1.35, 0.9), "kind": "use"})
