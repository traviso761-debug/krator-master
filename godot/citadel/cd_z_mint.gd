extends RefCounted
## THE TREASURY AND THE COURT MINT (2026-12-24; made new on the 25th). The counting hall: on a pale floor under a lantern stands whatever the realm is still owed, in
## weights of bronze, a square to every month and every due; what is paid is taken away. So it looks like a city, and one tower in it stands far above the others:
## that is the Pleasure Dome, and it is not finished. The strongroom: a vault of gold sixty metres long, and nine, built in perspective for whoever is shown it from
## the door. The mint, and the Treasurer's room that is papered with an earlier Sultan's money, are in cd_mint_rooms.gd.
## Round its walls go the painted accounts (shaders/cd_dues.gdshader): the hundred and ninety-four years of the house, a year to a span of wall, every due a band in a colour of its
## own and as thick as what it brought, up to today; and where they stop, at arm's length from the last of them, hangs the first coin of the present reign *(p)*.
## Its colours are therefore the dues': orpiment, iron brown, madder, salt, copper green, indigo, opal, tea; the rest is slate, worn bronze and linen nobody dyed. One thread of red:
## what was owed last year already. Each due has a pattern of its own in its band, as a weaver would do it, and over the years stands a sky that nobody had ordered.
## Axes: the zone's own (94, -1, 40): x east, z south. The street's door is in the south, the board under the lantern, the Treasurer's stone north of it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Old := preload("res://citadel/cd_old.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const More := preload("res://citadel/cd_mint_rooms.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(0.93, 0.97, 1.0)
const SLATE := "mb.#33393d"
const LIME := "lime.w"
const STONE := "old.d"
const WOOD := "wd.#1c5b4b"               # the boards overhead: copper green
const LINEN := "mu.#b5aa94"
const BRONZE := "wght"
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl", "ceramic": "cu.#54504a", "reed": "plait"}      # the catalogue's pieces, as they are here
const HUB := Vector2(-11.0, 5.5)         # the middle of the board, and of the lantern over it
const DOME := Vector2(-12.0, 5.5)        # the middle of what is owed for the Dome
const EYE := 1.65                        # the strongroom is right for one eye: here, and at x -1, z 0 (in the door)
const NEAR := 4.5                        # it is as deep as it looks for so far from that eye ...
const FAR := 12.0                        # ... and after that no deeper than this, however far it seems to go


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_count(z)
	_strong(z)
	More.press(z)
	More.office(z)
	z.bounce(Vector3(-11.0, 5.8, 6.0), Vector3(19.4, 13.0, 25.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-11.0, 2.4, -13.8), Vector3(19.4, 6.4, 13.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(11.0, 2.9, 6.0), Vector3(23.4, 7.2, 25.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-0.2, -1.4, 7.4), Vector3(22.6, 7.8, 11.0)), "exp": 1.3, "fog": 9.0}, {"box": AABB(Vector3(-1.4, -0.4, -6.2), Vector3(11.6, 5.2, 12.4)), "exp": 1.3, "fog": 4.0}])
	z.set_meta("start", [Vector3(-11.0, 0.05, 16.9), 0.0])


## a disc like a coin in the pushed frame: its two faces look along +z and -z, its edge is milled (or stone)
static func coin(k: Cd, face: String, back: String, edge: String, r: float, t: float, n := 72) -> void:
	for s in 2:
		var b := k.buf(face if s == 0 else back)
		var base := b.v.size()
		var N := (k.xf.basis * (Vector3.BACK if s == 0 else Vector3.FORWARD)).normalized()
		var T := (k.xf.basis * (Vector3.RIGHT if s == 0 else Vector3.LEFT)).normalized()
		for i in n + 1:
			var a := TAU * i / n
			var p := v2(cos(a), sin(a)) if i < n else Vector2.ZERO
			b.v.append(k.xf * Vector3(p.x * r * (1.0 if s == 0 else -1.0), p.y * r, t * (0.5 if s == 0 else -0.5)))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(p)
		for i in n:
			b.i.append_array(PackedInt32Array([base + n, base + (i + 1) % n, base + i]))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe(edge, PackedVector2Array([v2(r, -t * 0.5), v2(r, t * 0.5)]), n)
	k.pop()


# ------------------------------------------------------------------ the counting hall
static func _count(z: Node3D) -> void:
	var k: Cd = z.k
	var frame := {"head": "persian", "n": 12, "orders": [[0.22, -0.055, STONE], [0.09, 0.09, STONE]], "rev": STONE, "sill": STONE}
	var low := {"head": "trap", "orders": [[0.24, -0.055, STONE], [0.09, 0.07, STONE]], "rev": STONE, "sill": STONE}
	var pane := {"head": "trap", "orders": [[0.11, -0.035, "wal.o"]], "rev": LIME, "deep": 0.5, "open": true, "sill": LIME}
	var west: Array = []
	for x: float in [8.925, 4.525, 0.125, -4.275, -8.675]:
		west.append(pane.merged({"x": x, "y": 4.8, "w": 1.2, "h": 1.9, "lamp": [DAY, 0.42, 10.0, 0.4]}))
	var north: Array = []
	for x: float in [-6.6, -2.2, 2.2, 6.6]:
		north.append(pane.merged({"x": x, "y": 6.3, "w": 1.1, "h": 1.2, "lamp": [DAY, 0.36, 9.0, 0.4]}))
	var east: Array = []
	for x: float in [-4.525, -8.725]:
		east.append(pane.merged({"x": x, "y": 6.4, "w": 1.1, "h": 1.2, "lamp": [DAY, 0.34, 9.0, 0.4]}))
	var hole := Cd.rect2(-16.5, 1.9, -5.5, 9.1)
	var r := Rooms.dress(z, "mint.count", {
		"bands": [[0.0, 1.10, SLATE], [1.10, 1.14, "fe", 0.018], [1.14, 99.0, "dues"]],
		"door": {"o": low}, "at": {"street.count": frame, "mint.strong": {"w": 2.3, "h": 2.85, "head": "flat", "orders": [[0.36, -0.07, STONE]], "rev": STONE, "deep": 0.27, "sill": STONE}},
		"ceil": {"k": "beams", "beam": "oak", "bracket": "oak", "gold": "oak", "gap": 1.5, "board": WOOD, "h": 0.42, "w": 0.28, "wells": [hole]}}, {"win": {3: west, 0: north, 1: east}})
	_floor(k, r)
	_lantern(z, k)
	_city(z, k)
	_seat(z, k)
	_first(z, k)
	_purses(z, k)
	_pay(z, k, r)
	# the day: down through the lantern on the board, a little from the walls
	z.area(Vector3(HUB.x, 9.2, HUB.y), Vector3(0, -1, 0), 10.6, 6.8, DAY, 0.34, 14.0, {"role": "day", "gi": 1.0, "fog": 0.3, "spec": 0.2})
	for q: Array in [[-18.6, 0.2], [-3.4, 0.6], [-18.6, 12.0], [-3.4, 12.0]]:
		k.put(Old.hoop(k, 3.3, 0.46), Transform3D(Basis.IDENTITY, Vector3(q[0], 7.58, q[1])))
		z.omni(Vector3(q[0], 4.45, q[1]), TALLOW, 1.7, 10.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.5, "flick": 0.12, "spec": 0.2})
	# and at night a hoop of lamps over all that is owed
	k.put(Old.hoop(k, 4.55, 1.70), Transform3D(Basis.IDENTITY, Vector3(-11.0, 11.02, 5.5)))
	z.omni(Vector3(-11.0, 6.30, 5.5), TALLOW, 3.4, 13.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.5, "flick": 0.10, "spec": 0.3, "shadow": true, "cube": true, "size": 0.10})
	z.probe(Vector3(-11.0, 4.0, 6.0), Vector3(18.2, 8.4, 24.4), {"interior": true, "box": true, "off": Vector3(0, -1.8, 5.0)})


static func _floor(k: Cd, r: Dictionary) -> void:
	var a: PackedVector2Array = r["poly"]
	var rim := Cd.rect2(-17.42, 1.08, -4.58, 9.92)
	var edge := Cd.rect2(-17.0, 1.5, -5.0, 9.5)
	Bath.slabs(k, SLATE, a, 1.20, 1.80, 0.0, 17, {"holes": [rim], "from": v2(-11.6, 9.92), "joint": 0.005})
	k.flat(SLATE, Cd.inset(a, -0.15), -0.014, true)      # (what one sees in the joints, and along the foot of the walls)
	k.band("mb.#22272a", rim, edge, 0.0, true)
	k.band("bron", Cd.inset(rim, -0.009), Cd.inset(rim, 0.009), 0.0008, true)
	# twelve months from west to east, eight dues from north to south: grey stone, a line of bronze between
	k.flat("bron", edge, -0.0005, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 96
	var g := 0.008
	for i in 12:
		for j in 8:
			k.flat("slab.g", Cd.rect2(-17.0 + i + g, 1.5 + j + g, -16.0 + i - g, 2.5 + j - g), 0.0, true, v2(rng.randf(), rng.randf()) * 9.0)
	k.sol_floor(a, 0.0)
	# what is owed, along both ends of the board: a sign for each of the eight dues; and along its sides the months, told by pips
	var up := Basis(Vector3.RIGHT, -PI * 0.5)
	for j in 8:
		for x: float in [-17.21, -4.79]:
			k.put(Craft.sign_of(k, j, "mb.#22272a", 0.13, 0.002, "bron"), Transform3D(up, Vector3(x, 0.001, 2.0 + j)))
	for i in 12:
		for w: float in [1.29, 9.71]:
			for n in i + 1:
				var row := n / 6
				var many := mini(6, i + 1 - row * 6)
				k.lathe_at("bron", v2(-16.5 + i + (n % 6 - (many - 1) * 0.5) * 0.065, w + (row - (0.5 if i > 5 else 0.0)) * 0.075), PackedVector2Array([v2(0.017, 0.0), v2(0.016, 0.003), v2(0.0, 0.003)]), 10)


## the lantern: a hipped roof of boards on four sides of windows, two beams as long as the room, four posts. From its ridge hangs what the Dome's weights are lifted by
static func _lantern(z: Node3D, k: Cd) -> void:
	var c := Cd.rect2(-16.5, 1.9, -5.5, 9.1)
	var pane := {"head": "trap", "orders": [[0.10, -0.03, "wal.o"]], "rev": LIME, "deep": 0.5, "sill": LIME}
	for j in 4:
		var a := c[j]
		var b := c[(j + 1) % 4]
		var L := a.distance_to(b)
		var ops: Array = []
		for x: float in ([-4.2, -2.1, 0.0, 2.1, 4.2] if j % 2 == 0 else [-2.1, 0.0, 2.1]):
			ops.append(pane.merged({"s": L * 0.5 + x, "y": 1.95, "w": 1.1, "h": 1.2}))
		k.wall2(a, b, HUB, 7.55, 11.3, ops, [[7.55, 8.0, "oak", 0.03], [8.0, 11.08, "pt.#cf962c"], [11.08, 11.3, "oak", 0.05]], {"solid": false})
		for op: Dictionary in ops:
			(z.panes as Array).append({"p": z.transform * (Cd.wall_frame(a, b, HUB, 7.55) * Vector3(op["s"], 1.95, 0.0)), "n": z.transform.basis * -Cd.wall_frame(a, b, HUB, 7.55).basis.z, "w": 1.1, "h": 1.2, "head": "trap", "fill": ""})
	var y0 := 11.3
	var y1 := 13.5
	var p := [Vector3(-16.5, y0, 1.9), Vector3(-5.5, y0, 1.9), Vector3(-5.5, y0, 9.1), Vector3(-16.5, y0, 9.1)]
	var q := [Vector3(-13.2, y1, 5.5), Vector3(-8.8, y1, 5.5)]
	k.face(WOOD, PackedVector3Array([p[0], p[1], q[1], q[0]]), Vector3(0, -1, 0.6))
	k.face(WOOD, PackedVector3Array([p[2], p[3], q[0], q[1]]), Vector3(0, -1, -0.6))
	k.face(WOOD, PackedVector3Array([p[1], p[2], q[1]]), Vector3(-0.6, -1, 0))
	k.face(WOOD, PackedVector3Array([p[3], p[0], q[0]]), Vector3(0.6, -1, 0))
	for e: Array in [[p[0], q[0]], [p[1], q[1]], [p[2], q[1]], [p[3], q[0]], [q[0], q[1]]]:
		k.tube("oak", PackedVector3Array([e[0], e[1]]), 0.105, 4, true)
	for i in 9:
		var x := -15.4 + 1.1 * i
		for s: float in [-1.0, 1.0]:
			var t := clampf(1.0 - maxf(absf(x + 11.0) - 2.2, 0.0) / 3.3, 0.0, 1.0)
			k.tube("oak", PackedVector3Array([Vector3(x, y0, 5.5 + 3.58 * s), Vector3(x, lerpf(y0, y1, t) - 0.02, 5.5 + 3.58 * s * (1.0 - t))]), 0.065, 4)
	for x: float in [-13.2, -11.0, -8.8]:      # what ties its feet together
		k.bx("oak", x - 0.09, 11.02, 1.95, x + 0.09, 11.28, 9.05, 0.01, "ns")
		k.bx("oak", x - 0.07, 11.28, 5.41, x + 0.07, 13.42, 5.59, 0.01, "tb")
	Rooms.shade_top(z, c, 13.8)
	for w: float in [1.18, 9.82]:
		k.bx("oak", -20.0, 7.10, w - 0.19, -2.0, 7.60, w + 0.19, 0.015, "ew")
		for x: float in [-17.75, -4.25]:
			k.put(_post(k, 7.10), Transform3D(Basis.IDENTITY, Vector3(x, 0, w)))
			k.sol_cyl(Vector3(x, 0, w), 0.42, 7.1)
	# chain, block and hook, straight over the Dome's
	k.bx("fe", DOME.x - 0.05, 13.02, DOME.y - 0.14, DOME.x + 0.05, 13.40, DOME.y + 0.14, 0.01)
	for i in 2:
		k.tube("fe", PackedVector3Array([Vector3(DOME.x - 0.05 + 0.10 * i, 13.1, DOME.y), Vector3(DOME.x - 0.035 + 0.07 * i, 5.02, DOME.y)]), 0.0085, 5)
	k.push(Transform3D(Basis.IDENTITY, Vector3(DOME.x, 4.86, DOME.y)))
	k.bx("wal.o", -0.075, -0.13, -0.055, 0.075, 0.17, 0.055, 0.02)
	k.lathe_z("fe", Vector3(0, 0.02, 0.055), 0.03, 0.012, 12)
	var hook := PackedVector3Array([Vector3(0, -0.12, 0), Vector3(0, -0.24, 0)])
	for i in 10:
		var a := PI * 0.5 - (PI * 1.28) * i / 9.0
		hook.append(Vector3(cos(a) * 0.062, -0.302 + sin(a) * 0.062, 0))
	k.tube("fe", hook, [0.016, 0.016, 0.017, 0.018, 0.020, 0.021, 0.021, 0.020, 0.018, 0.015, 0.011, 0.006], 8, true)
	k.pop()


## a post of the lantern: a foot of old stone, an eight-sided trunk, two pairs of brackets under the beam
static func _post(k: Cd, h: float) -> String:
	if k.has_part("mint_post"):
		return "mint_post"
	var p := k.piece("mint_post", 0.0)
	p.prism(STONE, Cd.rect2(-0.40, -0.40, 0.40, 0.40), 0.0, 0.16, {"ch": 0.02, "bot": false})
	p.taper(STONE, Cd.rect2(-0.33, -0.33, 0.33, 0.33), 0.16, Cd.rect2(-0.285, -0.285, 0.285, 0.285), 0.72, {"bot": false})
	p.taper("oak", Cd.ring(8, 0.262, Vector2.ZERO, PI / 8.0), 0.72, Cd.ring(8, 0.212, Vector2.ZERO, PI / 8.0), h - 0.50, {"bot": false, "top": false})
	for q: Array in [[0.80, 0.266], [h - 0.66, 0.222]]:
		p.taper("fe", Cd.ring(8, q[1], Vector2.ZERO, PI / 8.0), q[0], Cd.ring(8, float(q[1]) - 0.001, Vector2.ZERO, PI / 8.0), float(q[0]) + 0.075, {})
	for q: Array in [[0.46, h - 0.50, h - 0.25], [0.98, h - 0.25, h]]:
		var l: float = q[0]
		for turn in 2 if float(q[0]) < 0.5 else 1:
			var line := PackedVector2Array([v2(-l, float(q[2])), v2(-l, float(q[2]) - 0.09), v2(-l + 0.10, float(q[1])), v2(l - 0.10, float(q[1])), v2(l, float(q[2]) - 0.09), v2(l, float(q[2]))])
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * turn), Vector3.ZERO))
			p.plate("oak", line, 0.155)
			p.plate("oak", line, -0.155, {"back": true})
			p.rule("oak", Cd.up3(line, 0.155), Cd.up3(line, -0.155), -1.0)
			p.pop()
	return "mint_post"


## a weight: a block of bronze as wide as w, and in its top the slot by which a rod lifts it
static func _weight(k: Cd, w: float, h: float) -> String:
	var nm := "weight_%d_%d" % [roundi(w * 1000.0), roundi(h * 1000.0)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var a := w * 0.5
	var c := clampf(w * 0.07, 0.006, 0.030)
	var b := a - h * 0.085      # (as it came from the mould: narrower on top, and its edge gone round)
	p.taper(BRONZE, Cd.rect2(-a, -a, a, a), 0.0, Cd.rect2(-b - c * 0.1, -b - c * 0.1, b + c * 0.1, b + c * 0.1), h - c, {"bot": false, "top": false})
	p.taper("bron", Cd.rect2(-b - c * 0.1, -b - c * 0.1, b + c * 0.1, b + c * 0.1), h - c, Cd.rect2(-b + c, -b + c, b - c, b - c), h, {"bot": false, "topkey": BRONZE})
	var s := minf(w, 0.42)
	p.flat("pt.#090807", Cd.rect2(-s * 0.26, -s * 0.050, s * 0.26, s * 0.050), h + 0.0006, true)
	p.lathe("pt.#090807", PackedVector2Array([v2(s * 0.105, h + 0.0008), v2(0.0, h + 0.0008)]), 14)
	return nm


## some of them one on the other, the widest first; how high that is
static func _pile(k: Cd, c: Vector2, widths: Array, rng: RandomNumberGenerator, flat := 0.58, y := 0.0) -> float:
	for w: float in widths:
		var h := snappedf(w * flat, 0.005)
		var o := v2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * 0.012
		k.put(_weight(k, w, h), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.045, 0.045)), Vector3(c.x + o.x, y, c.y + o.y)))
		y += h
	return y


## what is owed. The older a debt, the higher it stands; the months that have not come yet are bare
static func _city(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	const W := [0.68, 0.60, 0.52, 0.45, 0.38, 0.32, 0.26, 0.21, 0.17, 0.13]
	for i in 9:
		for j in 8:
			if i in [4, 5] and j in [3, 4] or i == 7 and j == 7:
				continue
			var c := v2(-16.5 + i, 2.0 + j)
			var age := 8 - i
			if age > 0 and rng.randf() > 0.44 + 0.055 * i:      # (paid)
				continue
			var want := 0.10 + 0.50 * rng.randf() + age * 0.19 * pow(rng.randf(), 1.3)
			var a := clampi(roundi(7.0 - want * 5.2 + rng.randf_range(-0.6, 0.6)), 0, 7)
			var list: Array = []
			var y := 0.0
			while y < want and list.size() < 9:
				list.append(W[mini(a, 9)])
				y += float(W[mini(a, 9)]) * 0.58
				if rng.randf() < 0.62:
					a += 1
			var top := _pile(k, c, list, rng)
			var w: float = float(list[0]) * 0.5
			if top > 0.13:
				k.sol_box(c.x - w, 0.0, c.y - w, c.x + w, top, c.y + w)
	# the Dome's: a weight for every year, on four squares, since it would not go on one. Each is a little smaller than the one before
	var y := 0.0
	for q: Array in [[1.66, 0.46], [1.48, 0.43], [1.31, 0.40], [1.15, 0.37], [1.00, 0.34], [0.86, 0.31], [0.73, 0.28], [0.61, 0.25], [0.50, 0.22], [0.40, 0.19], [0.31, 0.16]]:
		k.put(_weight(k, q[0], q[1]), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.012, 0.012)), Vector3(DOME.x, y, DOME.y)))
		k.sol_box(DOME.x - float(q[0]) * 0.5, y, DOME.y - float(q[0]) * 0.5, DOME.x + float(q[0]) * 0.5, y + float(q[1]), DOME.y + float(q[0]) * 0.5)
		y += float(q[1])
	k.put(_ladder(k, 2.9), Transform3D(Basis(Vector3.UP, PI), Vector3(DOME.x + 0.38, 0.0, DOME.y - 1.36)))
	# round what was owed last year already goes a thread, on pins
	var pins := PackedVector2Array([v2(-14, 4.5), v2(-12.5, 4.5), v2(-11, 4.5), v2(-11, 6.0), v2(-11, 7.5), v2(-12.5, 7.5), v2(-14, 7.5), v2(-14, 6.0)])
	var line := PackedVector3Array()
	for j in pins.size():
		var a := pins[j]
		var b := pins[(j + 1) % pins.size()]
		k.lathe_at("bron", a, PackedVector2Array([v2(0.026, 0.0), v2(0.024, 0.010), v2(0.006, 0.016), v2(0.005, 0.20), v2(0.009, 0.21), v2(0.0, 0.217)]), 10)
		for t in 6:
			var u := t / 6.0
			line.append(Vector3(lerpf(a.x, b.x, u), 0.19 - 0.055 * sin(PI * u), lerpf(a.y, b.y, u)))
	line.append(line[0])
	k.tube("thread.d", line, 0.0065, 5)
	# one that can be lifted: it is a village's, for one month
	var at := v2(-9.5, 9.0)
	var top := _pile(k, at, [0.45, 0.38, 0.32], rng)
	k.sol_box(at.x - 0.225, 0.0, at.y - 0.225, at.x + 0.225, top, at.y + 0.225)
	var m := Cd.new()
	m.put(_weight(m, 0.26, 0.15), Transform3D.IDENTITY)
	var on := Transform3D(Basis(Vector3.UP, 0.03), Vector3(at.x, top, at.y))
	var off := Transform3D(Basis(Vector3.UP, 0.5), Vector3(-9.05, 0.0, 10.42))
	var node: Node3D = z.mover("Lifted", m, on)
	var st := {"off": false, "day": -1, "u": 0.0}
	z.use(Vector3(at.x, 0.8, at.y + 0.5), "Lift the top one off", func() -> bool:
		st["off"] = not bool(st["off"])
		st["day"] = int(z.host.sim_day)
		z.host.call("sound", "stone_drag", z.transform * Vector3(at.x, 0.8, at.y), 0.5)
		if bool(st["off"]):
			z.host.call("toast", "Tea, for one month, from one village.", "Nobody owes it any more. Nobody will tell them.")
		return true, {"reach": 2.8})
	z.tick(func(dt: float) -> void:
		if bool(st["off"]) and z.host != null and int(z.host.sim_day) != int(st["day"]):
			st["off"] = false      # (the clerks have put it back)
		var u := move_toward(float(st["u"]), 1.0 if bool(st["off"]) else 0.0, dt * 0.8)
		if u != float(st["u"]):
			st["u"] = u
			var e := u * u * (3.0 - 2.0 * u)
			node.transform = on.interpolate_with(off, e).translated(Vector3(0, 0.55 * sin(PI * e), 0)))
	# the rods: whoever moves a weight stands on slate
	for x: float in [-17.0, -13.9]:
		k.bx("fe", x - 0.03, 0.0, 10.72, x + 0.03, 1.02, 10.78, 0.004)
		k.bx("fe", x - 0.14, 0.0, 10.60, x + 0.14, 0.02, 10.90, 0.004)
		for y2: float in [0.48, 0.74, 1.00]:
			k.tube("fe", PackedVector3Array([Vector3(x, y2, 10.72), Vector3(x, y2 - 0.02, 10.62), Vector3(x, y2 + 0.035, 10.585)]), 0.011, 6, true)
	for j in 3:
		if j != 1:      # (one is somewhere)
			k.put(_rod(k), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.012 * j), Vector3(-17.55 + 0.2 * j, 0.50 + 0.26 * j, 10.645)))
	k.sol_box(-17.2, 0.0, 10.5, -13.7, 1.05, 10.9)
	z.thing({"id": "mint.board", "p": Vector3(-11.0, 0.3, 9.4), "kind": "look", "reach": 5.0})
	z.thing({"id": "mint.dome", "p": Vector3(DOME.x, 2.4, DOME.y), "kind": "look", "reach": 7.0})
	z.thing({"id": "mint.thread", "p": Vector3(-12.5, 0.25, 7.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "mint.lift", "p": Vector3(at.x, 0.8, at.y), "kind": "use", "reach": 2.8, "act": "Lift the top one off"})
	z.thing({"id": "mint.rods", "p": Vector3(-15.4, 0.8, 10.7), "kind": "look", "reach": 2.4})


## a rod with an iron tee: it goes into the slot, is turned, and lifts. It runs along +z
static func _rod(k: Cd) -> String:
	if not k.has_part("mint_rod"):
		var p := k.piece("mint_rod", 90.0)
		p.tube("wd.#8a7f6b", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.004, 1.9), Vector3(0, 0, 3.8)]), 0.019, 8, true)
		p.tube("fe", PackedVector3Array([Vector3(0, 0, 3.70), Vector3(0, 0, 4.02)]), 0.013, 8, true)
		p.tube("fe", PackedVector3Array([Vector3(-0.05, 0, 4.0), Vector3(0.05, 0, 4.0)]), 0.011, 6, true)
	return "mint_rod"


## The Treasurer's place: three steps of old stones, older than the house, which was built round them because nobody could move them; up their front a stair of
## eleven, and at the top a stone to sit on. From there the moves are called
static func _seat(z: Node3D, k: Cd) -> void:
	const X := -11.0
	var seed_ := 60
	for q: Array in [[2.05, -4.45, -0.55, 0.0, 0.733], [1.58, -4.17, -1.42, 0.733, 1.467], [1.12, -3.90, -2.30, 1.467, 2.20]]:
		var hw: float = q[0]
		var z0: float = q[1]
		var z1: float = q[2]
		var y0: float = q[3]
		var y1: float = q[4]
		for e: Array in [[v2(X - hw, z1), v2(X + hw, z1), v2(X, z1 + 5.0)], [v2(X - hw, z0), v2(X + hw, z0), v2(X, z0 - 5.0)], [v2(X - hw, z0), v2(X - hw, z1), v2(X - hw - 5.0, 0.0)], [v2(X + hw, z0), v2(X + hw, z1), v2(X + hw + 5.0, 0.0)]]:
			k.push(Cd.wall_frame(e[0], e[1], e[2], y0))
			seed_ += 1
			Old.lay(k, (e[0] as Vector2).distance_to(e[1]), y1 - y0 - 0.06, seed_, [], {"big": 0.40, "deep": 0.040, "ragged": false, "back": true})
			k.pop()
		k.bx(STONE, X - hw - 0.03, y1 - 0.075, z0 - 0.03, X + hw + 0.03, y1, z1 + 0.03, 0.02, "")
		k.sol_box(X - hw, y0, z0, X + hw, y1, z1)
	const N := 11
	const RISE := 0.2
	const GO := 0.27
	const FOOT := 0.55
	for i in N:
		var a := FOOT - GO * i
		k.bx(STONE, X - 0.56, RISE * i - (0.0 if i == 0 else 0.02), a - GO - 0.05, X + 0.56, RISE * (i + 1), a, 0.016, "nb")
	for s: float in [-1.0, 1.0]:      # the cheeks
		var x0 := X + s * 0.56
		var x1 := X + s * 0.76
		var lo := minf(x0, x1)
		var hi := maxf(x0, x1)
		var A := v2(FOOT + 0.10, 0.0)
		var B := v2(FOOT + 0.10, 0.20)
		var C := v2(FOOT - GO * N - 0.02, RISE * N + 0.14)
		var D := v2(FOOT - GO * N - 0.02, 0.0)
		for x: float in [lo, hi]:
			k.quad(STONE, Vector3(x, A.y, A.x), Vector3(x, B.y, B.x), Vector3(x, C.y, C.x), Vector3(x, D.y, D.x), Vector3(-1.0 if x == lo else 1.0, 0, 0))
		k.quad(STONE, Vector3(lo, B.y, B.x), Vector3(hi, B.y, B.x), Vector3(hi, C.y, C.x), Vector3(lo, C.y, C.x), Vector3(0, 0.8, 0.6))
		k.quad(STONE, Vector3(lo, 0, A.x), Vector3(hi, 0, A.x), Vector3(hi, B.y, B.x), Vector3(lo, B.y, B.x), Vector3.BACK)
		k.quad(STONE, Vector3(lo, D.y + 1.9, D.x), Vector3(hi, D.y + 1.9, D.x), Vector3(hi, C.y, C.x), Vector3(lo, C.y, C.x), Vector3.FORWARD)
		k.sol_hull(PackedVector3Array([Vector3(lo, 0, A.x), Vector3(hi, 0, A.x), Vector3(lo, B.y, B.x), Vector3(hi, B.y, B.x), Vector3(lo, C.y + 0.3, C.x), Vector3(hi, C.y + 0.3, C.x), Vector3(lo, 0, D.x), Vector3(hi, 0, D.x)]))
	k.sol_hull(PackedVector3Array([Vector3(X - 0.56, 0, FOOT), Vector3(X + 0.56, 0, FOOT), Vector3(X - 0.56, 2.2, FOOT - GO * N), Vector3(X + 0.56, 2.2, FOOT - GO * N), Vector3(X - 0.56, 0, FOOT - GO * N), Vector3(X + 0.56, 0, FOOT - GO * N)]))
	# the seat, one stone, and what has been laid on it
	k.push(Transform3D(Basis.IDENTITY, Vector3(X, 2.2, -3.42)))
	k.bx(STONE, -0.56, 0.0, -0.34, 0.56, 0.42, 0.30, 0.035, "b")
	k.bx(STONE, -0.56, 0.0, -0.50, 0.56, 1.16, -0.30, 0.045, "b")
	k.put(Bath.pad(k, "wo.#3b352f", 0.92, 0.52, 0.07), Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0.01)))
	k.sol_box(-0.56, 0.0, -0.50, 0.56, 0.45, 0.30)
	k.sol_box(-0.56, 0.0, -0.50, 0.56, 1.16, -0.30)
	k.bx(STONE, 0.70, 0.0, -0.10, 1.02, 0.60, 0.22, 0.025, "b")      # beside it a stone for the book and the bell
	k.push(Transform3D(Basis(Vector3.UP, -0.12), Vector3(0.86, 0.60, 0.08)))
	k.bx("le.#2a2018", -0.105, 0.0, -0.150, 0.105, 0.030, 0.0, 0.003)
	k.bx("page.n", -0.100, 0.004, -0.146, 0.106, 0.026, -0.004, 0.0)
	k.pop()
	k.lathe_at("bron", v2(0.86, 0.14), PackedVector2Array([v2(0.050, 0.600), v2(0.046, 0.612), v2(0.038, 0.640), v2(0.030, 0.668), v2(0.010, 0.682), v2(0.012, 0.700), v2(0.0, 0.706)]), 16)
	k.pop()
	# and the stone for a twelfth, by the street's door, on two laths; it has never been trodden on
	k.push(Transform3D(Basis(Vector3.UP, 0.05), Vector3(-8.42, 0.0, 17.62)))
	for x: float in [-0.36, 0.36]:
		k.bx("oak", x - 0.03, 0.0, -0.20, x + 0.03, 0.035, 0.20, 0.003, "b")
	k.bx("cal", -0.56, 0.035, -0.17, 0.56, 0.235, 0.17, 0.012)
	k.sol_box(-0.58, 0.0, -0.19, 0.58, 0.24, 0.19)
	k.pop()
	z.thing({"id": "mint.seat", "p": Vector3(X, 2.8, -3.2), "kind": "sit", "reach": 2.4})
	z.thing({"id": "mint.steps", "p": Vector3(X, 0.9, 0.2), "kind": "look", "reach": 4.0})


## the first coin of the reign, on the largest empty wall of the house: one lamp under it, day and night, and it is the only clean thing in what the lamp has written
static func _first(z: Node3D, k: Cd) -> void:
	var fr := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-2.0, 1.30, 6.6))
	k.push(fr)
	k.bx("fe", -0.075, -0.030, 0.0, 0.075, -0.018, 0.135, 0.002)
	k.tube("fe", PackedVector3Array([Vector3(0, -0.12, 0.004), Vector3(0, -0.10, 0.05), Vector3(0, -0.03, 0.115)]), 0.006, 6)
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(0, -0.018, 0.072)))
	k.put(Parts.soot(k, false, 3.4), Transform3D(Basis.IDENTITY, Vector3(0, 0.06, 0.003)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.36, 0.0065)))
	coin(k, "coin.w", "coin.w", "coin.m", 0.0155, 0.003, 40)
	for a: float in [PI * 0.5, -PI * 0.5]:
		k.lathe_z("fe", Vector3(0, 0.0172 * sin(a), -0.004), 0.0028, 0.007, 7)
	k.pop()
	k.pop()
	# this year's eight pots, and the brushes; nobody has said yet that they may
	for i in 8:
		var hue: String = ["c98a1a", "3a2331", "9a2415", "ddd3bb", "1b6a4b", "173a88", "2b9a93", "bd5f34"][i]
		var at := v2(-2.34 - 0.05 * (i % 2), 3.55 + 0.30 * i)
		k.lathe_at("ad.#8a5a3c", at, PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.118, 0.05), v2(0.124, 0.11), v2(0.104, 0.165), v2(0.112, 0.185), v2(0.112, 0.185), v2(0.094, 0.185), v2(0.092, 0.150)]), 20)
		k.flat("pt.#" + hue, Cd.ring(20, 0.0935, at), 0.150, true)
	for i in 3:
		k.tube("wal.p", PackedVector3Array([Vector3(-2.30, 0.012, 6.10 + 0.05 * i), Vector3(-2.62 - 0.03 * i, 0.014, 6.02 + 0.07 * i)]), 0.007, 6, true)
		k.bx("hair", -2.70 - 0.03 * i, 0.002, 5.99 + 0.07 * i, -2.60 - 0.03 * i, 0.022, 6.05 + 0.07 * i, 0.004)
	z.omni(Vector3(-2.40, 1.52, 6.6), TALLOW, 0.42, 5.0, {"gi": 0.8, "fog": 0.3, "flick": 0.2, "spec": 0.4})
	z.thing({"id": "mint.first", "p": Vector3(-2.05, 1.66, 6.6), "kind": "look", "reach": 3.4})
	z.thing({"id": "mint.chart", "p": Vector3(-8.0, 2.5, -5.95), "kind": "look", "reach": 9.0})
	z.thing({"id": "mint.years", "p": Vector3(-2.05, 2.6, 3.4), "kind": "look", "reach": 4.0})


## the household's pay, a purse for everybody it feeds, along the west wall: filled in the course of the week, called out on Accounts day from three o'clock on, and
## by the evening there are only the pegs
static func _purses(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var m := Cd.new()
	var n := 56
	var g := (17.35 + 5.35) / n
	for j in 7:
		var y := 4.24 - 0.40 * j
		k.bx("oak", -20.0, y - 0.055, -5.55, -19.972, y + 0.055, 17.55, 0.004, "w")
		for i in n - (j % 2):
			var f := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-19.972, y, -5.35 + g * (i + 0.5 + 0.5 * (j % 2))))
			k.put(_peg(k), f)
			if rng.randf() < 0.03:
				continue
			m.put(_purse(m, rng.randi_range(0, 3)), f * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.09, 0.09)).scaled(Vector3.ONE * rng.randf_range(0.88, 1.14)), Vector3(0, 0, 0.004 + rng.randf_range(0.0, 0.008))))
	m.cols = []
	var node: Node3D = z.mover("Purses", m, Transform3D.IDENTITY)
	node.remove_meta("moves")
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		var w := posmod(int(z.host.sim_day), 7)      # (the first day of the game is a Manḍē)
		node.visible = not (w == 4 and float(z.host.sim_hour) >= 15.0 or w == 5 and float(z.host.sim_hour) < 8.0))
	z.thing({"id": "mint.purses", "p": Vector3(-19.7, 2.0, 6.0), "kind": "look", "reach": 4.0})


## a peg, and over it on a slip of bone whose it is
static func _peg(k: Cd) -> String:
	if not k.has_part("mint_peg"):
		var p := k.piece("mint_peg", 30.0)
		p.tube("fe", PackedVector3Array([Vector3(0, -0.012, 0), Vector3(0, 0.0, 0.050), Vector3(0, 0.022, 0.060)]), 0.006, 5, true)
		p.plate("pt.#8d8370", PackedVector2Array([v2(-0.012, 0.022), v2(-0.012, 0.047), v2(0.012, 0.047), v2(0.012, 0.022)]), 0.0015, {})
	return "mint_peg"


static func _purse(k: Cd, j: int) -> String:
	var nm := "purse_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 46.0)
	var key: String = [LINEN, "mu.#a59a84", "mu.#bdb4a1", "mu.#978b76"][j]
	var fat: float = [1.0, 1.16, 0.82, 1.05][j]
	var rows: Array = []
	for q: Array in [[-0.300, 0.0], [-0.297, 0.030], [-0.280, 0.056], [-0.245, 0.068], [-0.200, 0.066], [-0.155, 0.050], [-0.118, 0.029], [-0.100, 0.0165], [-0.086, 0.021], [-0.062, 0.030], [-0.058, 0.027]]:
		var row := PackedVector3Array()
		var neck := clampf((float(q[0]) + 0.21) / 0.11, 0.0, 1.0)
		for i in 15:
			var a := TAU * (i % 14) / 14.0
			var r := float(q[1]) * lerpf(fat, 1.0, neck) * (1.0 + 0.16 * neck * sin(7.0 * a) + 0.05 * sin(2.0 * a + j))
			row.append(Vector3(sin(a) * r, float(q[0]), 0.040 + cos(a) * r * 0.72))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	p.tube("wal.o", PackedVector3Array([Vector3(-0.017, -0.100, 0.045), Vector3(-0.007, -0.03, 0.050), Vector3(0.0, 0.006, 0.050), Vector3(0.007, -0.03, 0.050), Vector3(0.017, -0.100, 0.045)]), 0.0028, 4)
	return nm


## where one is paid: two counters by the door, their fronts nailed over with every false coin that was ever handed across them
static func _pay(z: Node3D, k: Cd, r: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var c := -11.0 + s * 5.55
		k.push(Transform3D(Basis.IDENTITY, Vector3(c, 0.0, 14.7)))
		k.sb("oak", -2.95, 0.0, -0.12, 2.95, 1.00, 0.36, 0.012)
		k.bx(SLATE, -3.0, 0.0, -0.16, 3.0, 0.14, 0.43, 0.0, "b")
		for x: float in [-2.90, 0.0, 2.90]:      # on the clerks' side the slab stands on legs, there one has one's knees; and on a rail, with a shine to it, one's feet
			k.bx("oak", x - 0.035, 0.0, -0.44, x + 0.035, 1.00, -0.37, 0.008, "bt")
			k.bx("oak", x - 0.030, 0.90, -0.38, x + 0.030, 1.00, -0.11, 0.0, "tns")
		k.tube("brass", PackedVector3Array([Vector3(-2.90, 0.232, -0.405), Vector3(0.0, 0.232, -0.405), Vector3(2.90, 0.232, -0.405)]), 0.016, 10)
		k.sol_box(-3.0, 0.0, -0.46, 3.0, 1.07, -0.10)
		k.bx(SLATE, -3.06, 1.00, -0.46, 3.06, 1.07, 0.50, 0.014)
		k.panel("hoard.f", Vector3(-2.80, 0.20, 0.366), Vector3(2.80, 0.20, 0.366), Vector3(2.80, 0.94, 0.366), Vector3(-2.80, 0.94, 0.366), Vector3.BACK, v2(5.6, 0.74))
		k.mould("fe", Cd.moved(Cd.outline("flat", 5.6, 0.74), v2(0, 0.20)), Cd.prof_flat(0.0, 0.035, 0.385, 0.004), true)
		if s < 0.0:      # and one by itself, on the edge of the slab at the left: that one is of gold
			k.lathe_z("goldn", Vector3(-2.66, 1.036, 0.4985), 0.0165, 0.0030, 26)
			k.lathe_z("goldn", Vector3(-2.66, 1.036, 0.5010), 0.0125, 0.0012, 22)
			k.lathe_z("fe", Vector3(-2.66, 1.0365, 0.5018), 0.0030, 0.0022, 8)
		# bars between one hand and the other, and room for the hand
		for i in 46:
			var x := -2.925 + 0.13 * i
			var at := absf(fposmod(x + 2.2 + 0.7335, 1.467) - 0.7335)
			k.tube("fe", PackedVector3Array([Vector3(x, 1.07 if at > 0.21 else 1.30, 0.06), Vector3(x, 2.02, 0.06)]), 0.0075, 6)
		for i in 4:
			var x := -2.2 + 1.467 * i
			k.bx("fe", x - 0.27, 1.288, 0.046, x + 0.27, 1.308, 0.074, 0.002)
		for y: float in [2.02, 1.66]:
			k.bx("fe", -2.95, y - 0.014, 0.044, 2.95, y + 0.014, 0.076, 0.003)
		for i in 5:
			var x := -2.934 + 1.467 * i
			k.bx("oak", x - 0.045, 1.07, 0.015, x + 0.045, 2.12, 0.105, 0.012, "b")
		for i in 3:      # what lies on the clerk's side: a tray in piles
			_tray(k, Vector3(-2.2 + 1.467 * (i + (0 if s < 0.0 else 1)), 1.07, -0.20), i + int(s))
		k.pop()
		k.sol_box(c - 3.0, 1.0, 14.65, c + 3.0, 2.1, 14.85)
		Rooms.furnish(z, r, [["jn_high_stool", s * 4.1, 7.75, 0.0], ["jn_high_stool", s * 6.75, 7.75, 30.0], ["xanadu_common_bench", s * 4.6, 11.55, 180.0], ["xanadu_common_bench", s * 7.0, 11.55, 180.0]], PALE)
	Rooms.furnish(z, r, [["xanadu_assay_weighing_table", -6.4, 5.55, 180.0], ["xanadu_mint_pyx_cabinet", -8.55, 4.9, 90.0], ["xanadu_works_tally_board", 8.72, 8.6, -90.0], ["xanadu_treasury_coin_shelving", -5.4, -11.62, 0.0], ["xanadu_treasury_coin_shelving", 5.4, -11.62, 0.0],
		["xanadu_works_scribe_desk", -6.6, -9.0, 200.0], ["jn_high_stool", -6.8, -9.9, 0.0], ["xanadu_works_scribe_desk", 6.6, -9.0, 160.0], ["jn_high_stool", 6.8, -9.9, 0.0]], PALE)
	for q: Array in [[-3.0, 11.2, 0, 0.4], [-3.45, 11.05, 1, 1.9], [-3.1, 11.7, 2, 3.0], [-19.2, 12.2, 1, 0.2], [-19.0, 12.85, 0, 1.2]]:      # sacks on their way from the mint to the counters
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.26, 0.7)
	k.put(Craft.abacus(k, 1.5, 1.7, 9, 3), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-2.28, 0.0, -4.1)))
	k.sol_box(-2.45, 0.0, -4.9, -2.0, 1.7, -3.3)
	z.thing({"id": "mint.counter", "p": Vector3(-16.5, 0.7, 15.1), "kind": "look", "reach": 3.0})
	z.thing({"id": "mint.pay", "p": Vector3(-5.5, 1.3, 15.1), "kind": "use", "reach": 2.6})


## coins in piles on a tray
static func _tray(k: Cd, at: Vector3, seed_: int) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.bx("oak", -0.34, 0.0, -0.17, 0.34, 0.022, 0.17, 0.006)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 90
	for i in 7:
		for j in 3:
			var h := 0.012 + 0.011 * rng.randi_range(0, 9)
			k.lathe_at("goldn" if j == 1 else ("bron" if j else "silv"), v2(-0.27 + 0.09 * i, -0.10 + 0.10 * j), PackedVector2Array([v2(0.018, 0.022), v2(0.018, 0.022 + h), v2(0.0, 0.022 + h)]), 12)
	k.pop()


# ------------------------------------------------------------------ the strongroom
## how large things are drawn at so far from the eye
static func shrink(d: float) -> float:
	return 1.0 if d <= NEAR else 1.0 / (d / FAR + 1.0 - NEAR / FAR)


## where a point of the vault as it seems stands in the room as it is (x + 1 is how far from the eye it seems)
static func really(p: Vector3) -> Vector3:
	var s := shrink(p.x + 1.0)
	return Vector3((p.x + 1.0) * s - 1.0, EYE + (p.y - EYE) * s, p.z * s)


## everything drawn in q, a vault sixty-four metres long, folded into k, where there are nine
static func _fold(k: Cd, q: Cd) -> void:
	var a := 1.0 / FAR
	var b := 1.0 - NEAR / FAR
	for key: String in q.bufs:
		var f: Cd.Buf = q.bufs[key]
		var g := k.buf(key)
		var base := g.v.size()
		for i in f.v.size():
			var p := f.v[i]
			var n := f.n[i]
			var t := Vector3(f.t[i * 4], f.t[i * 4 + 1], f.t[i * 4 + 2])
			if p.x + 1.0 > NEAR:
				var s := shrink(p.x + 1.0)
				var y := p.y - EYE
				n = Vector3((n.x + a * s * (y * n.y + p.z * n.z)) / (b * s * s), n.y / s, n.z / s)
				t = Vector3(b * s * s * t.x, s * t.y - a * s * s * y * t.x, s * t.z - a * s * s * p.z * t.x)
				p = really(p)
			n = (k.xf.basis * n).normalized()
			t = (k.xf.basis * t).normalized()
			g.v.append(k.xf * p)
			g.n.append(n)
			g.t.append_array(PackedFloat32Array([t.x, t.y, t.z, f.t[i * 4 + 3]]))
			g.u.append(f.u[i])
		for i in f.i:
			g.i.append(base + i)


## the vault's section: from the foot of the south wall over the crown to the foot of the north wall, w half its width
static func _section(w: float, spring: float, rise: float, n := 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var t := PI * i / n
		out.append(v2(cos(t) * w, spring + sin(t) * rise))
	return out


static func _turned(l: PackedVector2Array) -> PackedVector2Array:
	var out := l.duplicate()
	out.reverse()
	return out


static func _strong(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "mint.strong", {"bands": [[0.0, 99.0, WALL]], "door": {"o": {"head": "flat", "orders": [[0.16, -0.045, STONE]], "rev": STONE, "deep": 1.27, "sill": STONE}},
		"ceil": {"k": "flat", "key": "ramm"}})
	var q := Cd.new()
	_vault(q)
	_racks(q)
	_guard(q)
	_fold(k, q)
	# the floor one stands on, and the lanes behind the scenery
	for s: float in [-1.0, 1.0]:
		k.flat(SLATE, PackedVector2Array([v2(3.55, 5.0 * s), v2(10.0, 0.7 * s), v2(10.0, 6.0 * s), v2(3.55, 6.0 * s)]), 0.0, true)
	k.sol_floor(r["poly"], 0.0)
	k.sol_hull(PackedVector3Array([Vector3(3.4, -0.3, -6), Vector3(3.4, 0, -6), Vector3(3.4, -0.3, 6), Vector3(3.4, 0, 6), Vector3(9.75, 1.375, -1), Vector3(9.75, 1.375, 1), Vector3(9.75, 0.9, -1), Vector3(9.75, 0.9, 1), Vector3(4.62, 0.23, -6), Vector3(4.62, 0.23, 6)]))
	# the wall with the door in it, lined like the rest
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.05, 0, 0)))
	var line := _section(5.90, 2.3, 2.1)
	var w := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
	for poly: PackedVector2Array in Geometry2D.clip_polygons(w, Cd.rect2(-0.76, -0.1, 0.76, 2.40)):
		if not Geometry2D.is_polygon_clockwise(poly) or poly.size() > 5:
			k.plate(WALL, poly, 0.0, {})
	k.pop()
	# the first arch, real: whoever goes round behind its foot sees what the rest is made of
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(3.40, 0, 0)))
	var arch := PackedVector2Array([v2(-4.1, 0.0)]) + _turned(_section(4.1, 2.3, 1.72)) + PackedVector2Array([v2(4.1, 0.0)])
	for e in 2:
		var o := PackedVector2Array([v2(-5.92, 0.0)]) + _turned(_section(5.92, 2.3, 2.12)) + PackedVector2Array([v2(5.92, 0.0)])
		for i in arch.size() - 1:
			var A := Vector3(o[i].x, o[i].y, -0.2 * e)
			var B := Vector3(o[i + 1].x, o[i + 1].y, -0.2 * e)
			var C := Vector3(arch[i + 1].x, arch[i + 1].y, -0.2 * e)
			var D := Vector3(arch[i].x, arch[i].y, -0.2 * e)
			k.quad(STONE, A, B, C, D, Vector3.BACK if e == 0 else Vector3.FORWARD)
	k.rule(STONE, Cd.up3(arch, 0.0), Cd.up3(arch, -0.2), -1.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_box(3.38, 0.0, 4.1 if s > 0.0 else -6.0, 3.62, 4.4, 6.0 if s > 0.0 else -4.1)
	_solids(k)
	_behind(z, k)
	_stone(z, k)
	# lamps in a row down the middle: each is smaller than the last, and burns less
	for q2: Array in [[1.2, 1.9], [6.5, 1.5], [12.5, 1.6], [18.5, 1.7], [30.5, 1.9], [48.5, 2.0]]:
		var p := Vector3(float(q2[0]), 2.86, 0.0)
		var s := shrink(p.x + 1.0)
		z.omni(really(p), TALLOW, float(q2[1]) * (1.15 * s * s + 0.10), 7.5 * s + 0.6, {"gi": 1.0, "fog": 0.4 * s, "flick": 0.4, "att": 1.0, "spec": 0.5})
	z.omni(really(Vector3(62.2, 1.5, 0.0)), TALLOW, 0.22, 0.9, {"nogi": true, "fog": 0.0})
	z.probe(Vector3(1.9, 2.2, 0.0), Vector3(4.2, 4.6, 12.2), {"interior": true, "box": true})
	z.probe(Vector3(6.8, 2.2, 0.0), Vector3(6.6, 4.6, 12.2), {"interior": true, "box": true, "off": Vector3(-2.2, 0.0, 0)})
	z.thing({"id": "strong.vault", "p": Vector3(2.4, 1.5, 0.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "strong.guard", "p": really(Vector3(40.0, 1.0, 0.42)), "kind": "look", "reach": 3.0})
	z.thing({"id": "strong.end", "p": Vector3(9.7, 1.6, 0.0), "kind": "look", "reach": 2.6})


const WALL := "brk.s"
const BAY := 1.2                         # from post to post of the racks
const RACK := [1.52, 2.40]               # from the lane to the racks' back
const SHELVES := [0.10, 0.62, 1.14, 1.66, 2.18]


## the vault as it seems: walls, ribs, floor, a row of lamps, and a door at the end of it. x + 1 is how far from the eye
static func _vault(q: Cd) -> void:
	var line := _section(5.9, 2.3, 2.1)
	var xs := PackedFloat32Array([0.05, 1.2, 2.4, 3.40, 3.50, 4.4, 5.453])
	for i in 24:
		xs.append(6.8 + 2.46 * i)
	xs.append(63.5)
	var pt := func(p: Vector2, x: float) -> Vector3: return Vector3(x, p.y, p.x)
	for i in xs.size() - 1:
		var x0 := xs[i]
		var x1 := xs[i + 1]
		for j in 0 if x0 > 3.39 and x1 < 3.51 else line.size() - 1:      # (there stands the first arch)
			var a := line[j]
			var b := line[j + 1]
			var n := Vector3(0, -(a.y + b.y - 4.6) / 4.4 - 0.25, -(a.x + b.x) / 11.8)
			q.quad(WALL, pt.call(a, x0), pt.call(a, x1), pt.call(b, x1), pt.call(b, x0), n)
		for s: float in [-1.0, 1.0]:
			if x0 < 3.39 or x0 > 5.45:      # (between the first arch and the next bay there is no wall)
				q.quad(WALL, Vector3(x0, 0, 5.9 * s), Vector3(x1, 0, 5.9 * s), Vector3(x1, 2.3, 5.9 * s), Vector3(x0, 2.3, 5.9 * s), Vector3(0, 0, -s))
		var f0 := x0 if x0 > 0.06 else 0.0
		var far := 7.2 if x0 > 3.39 and x0 < 5.45 else 5.9
		for b: Array in [[1.30, far], [-far, -1.30]]:
			q.quad("mb.#22272a", Vector3(f0, 0.0, b[0]), Vector3(x1, 0.0, b[0]), Vector3(x1, 0.0, b[1]), Vector3(f0, 0.0, b[1]), Vector3.UP)
		q.quad("pt.#1a1815", Vector3(f0, -0.004, 1.30), Vector3(x1, -0.004, 1.30), Vector3(x1, -0.004, -1.30), Vector3(f0, -0.004, -1.30), Vector3.UP)
	Bath.slabs(q, "slab.g", Cd.rect2(0.0, -1.30, 63.5, 1.30), 1.2, 0.65, 0.0, 9, {"from": v2(-0.10, -1.30), "joint": 0.008, "under": ""})      # (a joint lies where the fold begins)
	for i in 10:      # ribs
		var x := 9.5 + 6.0 * i
		var out := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
		for j in out.size() - 1:
			var a := out[j]
			var b := out[j + 1]
			var a1 := v2(a.x * 0.955, a.y - (0.16 if a.y > 2.31 else 0.0))
			var b1 := v2(b.x * 0.955, b.y - (0.16 if b.y > 2.31 else 0.0))
			q.quad(STONE, pt.call(a1, x - 0.22), pt.call(a1, x + 0.22), pt.call(b1, x + 0.22), pt.call(b1, x - 0.22), Vector3(0, -(a.y + b.y - 4.6) / 4.4 if a.y > 2.2 else 0.0, -(a.x + b.x) / 11.8))
			q.quad(STONE, pt.call(a, x - 0.22), pt.call(b, x - 0.22), pt.call(b1, x - 0.22), pt.call(a1, x - 0.22), Vector3.LEFT)
			q.quad(STONE, pt.call(a, x + 0.22), pt.call(b, x + 0.22), pt.call(b1, x + 0.22), pt.call(a1, x + 0.22), Vector3.RIGHT)
	for i in 11:
		_dish(q, 0.5 + 6.0 * i if i > 0 else 1.2)
	# at the end of it a door, standing open, somebody's lamp behind it
	var wall := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
	q.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(63.5, 0, 0)))
	for poly: PackedVector2Array in Geometry2D.clip_polygons(wall, Cd.rect2(-0.62, -0.1, 0.62, 2.25)):
		q.plate(WALL, poly, 0.0, {})
	q.mould(STONE, Cd.outline("flat", 1.24, 2.25), Cd.prof_flat(0.0, 0.26, 0.08, 0.02), false)
	q.quad("g.amber", Vector3(-0.62, 0.0, -0.30), Vector3(0.62, 0.0, -0.30), Vector3(0.62, 2.25, -0.30), Vector3(-0.62, 2.25, -0.30), Vector3.BACK)
	q.pop()


## a flat iron dish on three chains, one flame in it
static func _dish(q: Cd, x: float) -> void:
	q.tube("fe", PackedVector3Array([Vector3(x, 4.42, 0), Vector3(x, 3.42, 0)]), 0.012, 5)
	for i in 3:
		var a := TAU * i / 3.0 + 0.5
		q.tube("fe", PackedVector3Array([Vector3(x, 3.42, 0), Vector3(x + cos(a) * 0.21, 2.93, sin(a) * 0.21)]), 0.006, 4)
	q.lathe_at("fe", v2(x, 0.0), PackedVector2Array([v2(0.0, 2.855), v2(0.10, 2.865), v2(0.19, 2.900), v2(0.225, 2.935), v2(0.215, 2.937), v2(0.16, 2.910), v2(0.0, 2.892)]), 18)
	q.lathe_at("g.flame", v2(x + 0.02, 0.0), PackedVector2Array([v2(0.0, 2.895), v2(0.017, 2.915), v2(0.019, 2.94), v2(0.011, 2.98), v2(0.0, 3.02)]), 8)


## gold in bars, laid crosswise layer on layer, on iron racks along both sides of the lane; nobody has ever counted further than the third post
static func _racks(q: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var xs: Array = [0.35, 0.35 + BAY]
	for i in 47:
		xs.append(5.56 + BAY * i)
	var y1 := 2.72
	for s: float in [-1.0, 1.0]:
		for j in xs.size():
			var x: float = xs[j]
			var near := x < 14.0
			for e: float in ([x, x + BAY] if j == 1 or j == xs.size() - 1 else [x]):
				for d: float in RACK:
					q.bx("fe", e - 0.024, 0.0, s * d - 0.024, e + 0.024, y1, s * d + 0.024, 0.0, "b" if near else "btns")
			# the back of it, and the dark that is between the bars
			q.quad("pt.#12100d", Vector3(x, 0.0, (float(RACK[1]) - 0.026) * s), Vector3(x + BAY, 0.0, (float(RACK[1]) - 0.026) * s), Vector3(x + BAY, y1, (float(RACK[1]) - 0.026) * s), Vector3(x, y1, (float(RACK[1]) - 0.026) * s), Vector3(0, 0, -s))
			for f in SHELVES.size():
				var y: float = SHELVES[f]
				var a := minf(s * 1.50, s * 2.38)
				q.bx("fe", x, y - 0.030, a, x + BAY, y, a + 0.88, 0.0, "" if near else "ew")
				if f == 4:      # (on the top of it stand boxes, some)
					if rng.randf() < 0.62:
						var bx := x + rng.randf_range(0.10, 0.50)
						q.bx("oak", bx, y, s * 1.95 - 0.21, bx + 0.56, y + 0.31, s * 1.95 + 0.21, 0.006, "b")
						for u: float in [0.07, 0.45]:
							q.bx("fe", bx + u, y, s * 1.95 - 0.217, bx + u + 0.045, y + 0.317, s * 1.95 + 0.217, 0.0, "b")
					continue
				var layers := 6 - int(rng.randf() < 0.30) - int(rng.randf() < 0.12) * 3
				if rng.randf() < 0.05:
					layers = 0
				var key := "bar" if rng.randf() < 0.7 or x < 3.0 else "bar.f"
				for l in layers:
					var yl := y + 0.0515 * l
					var top := l == layers - 1
					if l % 2 == 0:
						for b in 11:
							_bar(q, key, x + 0.105 + 0.099 * b, yl, (1.555 + rng.randf_range(-0.006, 0.006)) * s, s, near, top)
					else:
						for b in 3:
							var b0 := x + 0.055 + 0.365 * b
							var zf := (1.560 + rng.randf_range(-0.005, 0.005)) * s
							q.quad(key, Vector3(b0, yl, zf), Vector3(b0 + 0.352, yl, zf), Vector3(b0 + 0.343, yl + 0.05, zf + 0.009 * s), Vector3(b0 + 0.009, yl + 0.05, zf + 0.009 * s), Vector3(0, 0.18, -s))
							if top:
								for d in 6 if near else 1:
									q.quad(key, Vector3(b0 + 0.009, yl + 0.05, zf + (0.009 + 0.099 * d) * s), Vector3(b0 + 0.343, yl + 0.05, zf + (0.009 + 0.099 * d) * s), Vector3(b0 + 0.343, yl + 0.05, zf + (0.079 + 0.099 * d) * s), Vector3(b0 + 0.009, yl + 0.05, zf + (0.079 + 0.099 * d) * s), Vector3.UP)
				if layers > 0:
					q.quad("pt.#0b0906", Vector3(x + 0.03, y, 1.60 * s), Vector3(x + BAY - 0.03, y, 1.60 * s), Vector3(x + BAY - 0.03, y + 0.0515 * layers - 0.012, 1.60 * s), Vector3(x + 0.03, y + 0.0515 * layers - 0.012, 1.60 * s), Vector3(0, 0, -s))


## a bar that lies with its end to the lane: as it comes out of the mould, narrower on top
static func _bar(q: Cd, key: String, x: float, y: float, z0: float, s: float, near: bool, top: bool) -> void:
	const A := 0.044
	const B := 0.035
	const H := 0.050
	q.quad(key, Vector3(x - A, y, z0), Vector3(x + A, y, z0), Vector3(x + B, y + H, z0 + 0.007 * s), Vector3(x - B, y + H, z0 + 0.007 * s), Vector3(0, 0.14, -s))
	if near:
		for e: float in [-1.0, 1.0]:
			q.quad(key, Vector3(x + A * e, y, z0), Vector3(x + A * e, y, z0 + 0.06 * s), Vector3(x + B * e, y + H, z0 + 0.06 * s), Vector3(x + B * e, y + H, z0 + 0.007 * s), Vector3(e, 0.18, 0))
	if top:
		for d in 2 if near else 1:
			q.quad(key, Vector3(x - B, y + H, z0 + (0.007 + 0.37 * d) * s), Vector3(x + B, y + H, z0 + (0.007 + 0.37 * d) * s), Vector3(x + B, y + H, z0 + (0.353 + 0.37 * d) * s), Vector3(x - B, y + H, z0 + (0.353 + 0.37 * d) * s), Vector3.UP)


## the guard, forty metres off as it seems, with his back to whoever looks in: a cloak, a helmet, a pike. In truth he comes up to one's knee, has been standing there for
## ninety years and has no face, since nobody could ever have seen it
static func _guard(q: Cd) -> void:
	q.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(40.0, 0.0, 0.42)))
	var rows: Array = []
	for c: Array in [[0.05, 0.335, 0.300], [0.30, 0.325, 0.285], [0.62, 0.300, 0.262], [0.95, 0.275, 0.232], [1.20, 0.268, 0.205], [1.36, 0.262, 0.180], [1.45, 0.225, 0.155], [1.51, 0.150, 0.120], [1.56, 0.085, 0.085]]:
		var row := PackedVector3Array()
		var fall := 1.0 - clampf(float(c[0]) / 1.35, 0.0, 1.0)
		for i in 37:
			var a := TAU * (i % 36) / 36.0
			var f := 1.0 + (0.025 + 0.075 * fall) * sin(9.0 * a + 0.9 * sin(2.0 * a) + 0.4 * fall)
			row.append(Vector3(sin(a) * float(c[1]) * f, float(c[0]), cos(a) * float(c[2]) * f))
		rows.append(row)
	q.sheet("wo.#2e2b28", rows, true, 1.0)
	for s: float in [-1.0, 1.0]:
		q.bx("le.#1c1511", s * 0.11 - 0.05, 0.0, -0.10, s * 0.11 + 0.05, 0.09, 0.15, 0.012, "b")
	q.lathe("mail", PackedVector2Array([v2(0.155, 1.49), v2(0.140, 1.56), v2(0.122, 1.68), v2(0.120, 1.72)]), 18)
	q.lathe("fe.b", PackedVector2Array([v2(0.128, 1.695), v2(0.134, 1.705), v2(0.134, 1.735), v2(0.126, 1.80), v2(0.098, 1.875), v2(0.052, 1.925), v2(0.014, 1.950), v2(0.012, 1.985), v2(0.0, 1.995)]), 20)
	q.tube("wd.#4a4238", PackedVector3Array([Vector3(0.355, 0.0, 0.02), Vector3(0.345, 2.36, 0.02)]), 0.016, 7, true)
	q.lathe_at("fe.b", v2(0.3445, 0.02), PackedVector2Array([v2(0.021, 2.34), v2(0.022, 2.42), v2(0.012, 2.46), v2(0.030, 2.52), v2(0.0, 2.74)]), 6)
	q.pop()


## what stops one in it
static func _solids(k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		k.sol_box(0.1, 0.0, 1.46 if s > 0.0 else -6.0, 2.82, 2.75, 6.0 if s > 0.0 else -1.46)
		for q: Array in [[1.46, 0.0, 1.0], [5.9, 0.0, 2.4]]:      # the racks' fronts, the false wall
			var pts := PackedVector3Array()
			for x: float in [5.5, 63.5]:
				for e: Array in ([[1.46, 0.0], [1.46, 2.7], [5.9, 0.0], [5.9, 2.7]] if float(q[0]) < 2.0 else [[5.9, 0.0], [5.9, 2.4], [6.1, 0.0], [6.1, 2.4]]):
					pts.append(really(Vector3(x, float(e[1]), float(e[0]) * s)))
			k.sol_hull(pts)
		var top := PackedVector3Array()
		for x: float in [3.7, 63.5]:
			for e: Array in [[5.9, 2.35], [3.0, 4.15], [0.0, 4.42], [5.9, 2.7], [0.0, 4.8]]:
				top.append(really(Vector3(x, float(e[1]), float(e[0]) * s)))
		k.sol_hull(top)
		k.sol_hull(PackedVector3Array([Vector3(4.55, 0.23, 5.1 * s), Vector3(4.55, 0.23, 6.0 * s), Vector3(4.55, 0.0, 5.1 * s), Vector3(4.55, 0.0, 6.0 * s), Vector3(5.9, 0.0, 5.0 * s), Vector3(5.9, 0.0, 6.0 * s)]))      # a plank down
		k.quad("oak", Vector3(4.55, 0.235, 5.15 * s), Vector3(4.55, 0.235, 5.98 * s), Vector3(5.9, 0.008, 5.98 * s), Vector3(5.9, 0.008, 5.15 * s), Vector3.UP)
	k.sol_box(9.74, 0.0, -1.2, 10.0, 2.4, 1.2)


## the other side of all that gold: boards, laths, props, a pot of ochre; and what lies in the boxes of the second rank
static func _behind(z: Node3D, k: Cd) -> void:
	var q := Cd.new()
	var line := _section(6.02, 2.3, 2.2)
	var pt := func(p: Vector2, x: float) -> Vector3: return Vector3(x, p.y, p.x)
	var xs := PackedFloat32Array([5.453, 8.0, 11.0, 16.0, 24.0, 38.0, 63.6])
	for i in xs.size() - 1:
		for j in line.size() - 1:
			var a := line[j]
			var b := line[j + 1]
			q.quad(LATH, pt.call(a, xs[i]), pt.call(a, xs[i + 1]), pt.call(b, xs[i + 1]), pt.call(b, xs[i]), Vector3(0, (a.y + b.y - 4.6) / 4.4 + 0.25, (a.x + b.x) / 12.0))
		for s: float in [-1.0, 1.0]:
			q.quad(LATH, Vector3(xs[i], -0.9, 6.02 * s), Vector3(xs[i + 1], -3.0, 6.02 * s), Vector3(xs[i + 1], 2.3, 6.02 * s), Vector3(xs[i], 2.3, 6.02 * s), Vector3(0, 0, s))
	for s: float in [-1.0, 1.0]:      # where the scenery begins, and where the real racks end, it is boarded up from the racks to the wall, and the racks have cheeks of iron
		for w: Array in [[5.50, -1.0], [1.60 + BAY, 1.0]]:
			var xc: float = 5.532 if float(w[1]) < 0.0 else 2.778
			for e: float in [-1.0, 1.0]:      # (and one sees them from between the shelves too)
				var xe: float = xc + 0.004 * e
				q.quad("fe", Vector3(xe, 0.0, (float(RACK[0]) - 0.024) * s), Vector3(xe, 0.0, 2.44 * s), Vector3(xe, 2.72, 2.44 * s), Vector3(xe, 2.72, (float(RACK[0]) - 0.024) * s), Vector3(e, 0, 0))
			var xb: float = float(w[0]) - 0.02 * float(w[1])
			q.quad("pt.#12100d", Vector3(xb, 0.0, 2.42 * s), Vector3(xb, 0.0, 5.88 * s), Vector3(xb, 2.60, 5.88 * s), Vector3(xb, 2.60, 2.42 * s), Vector3(w[1], 0, 0))      # (no light comes through between them)
			for i in 12:
				var a := 2.42 + 0.29 * i
				var b := minf(a + 0.292, 5.88)
				if a < 5.80:
					var x: float = float(w[0]) + 0.012 * (i % 2)
					q.quad("oak", Vector3(x, 0.0, a * s), Vector3(x, 0.0, b * s), Vector3(x, 2.62 + 0.03 * sin(i * 2.1), b * s), Vector3(x, 2.62 + 0.03 * sin(i * 2.1), a * s), Vector3(w[1], 0, 0))
	_fold(k, q)
	for s: float in [-1.0, 1.0]:      # posts, and props from the floor
		for x: float in [4.62, 5.9, 7.2, 8.5, 9.62]:
			var w := lerpf(5.12, 0.98, (x - 4.55) / 5.2) + 0.10
			var y := lerpf(2.21, 1.76, (x - 4.55) / 5.2)
			k.tube("oak", PackedVector3Array([Vector3(x, 0.0, w * s), Vector3(x, y + 0.1, w * s)]), 0.045, 4, true)
			if w < 4.6:
				k.tube("oak", PackedVector3Array([Vector3(x, 0.02, (w + 1.15) * s), Vector3(x, y, (w + 0.04) * s)]), 0.032, 4, true)
		k.tube("oak", PackedVector3Array([Vector3(4.6, 2.18, 5.18 * s), Vector3(9.7, 1.72, 1.12 * s)]), 0.040, 4, true)
	# on the north side somebody has been touching up the gold
	k.put(_ladder(k, 2.2), Transform3D(Basis(Vector3.UP, 2.2), Vector3(7.4, 0, -4.6)))
	Rooms.furnish(z, {"c": v2(0, 0), "y": 0.0}, [["xanadu_common_stool", 6.2, -4.9, 20.0]], PALE)
	for i in 3:
		var c := Vector3(6.75 + 0.30 * i, 0.0, -5.35 + 0.12 * i)
		k.lathe_at("jar", v2(c.x, c.z), PackedVector2Array([v2(0.085, 0.0), v2(0.115, 0.06), v2(0.110, 0.16), v2(0.090, 0.185), v2(0.082, 0.18), v2(0.092, 0.14)]), 18)
		k.lathe_at(["pt.#80601f", "pt.#80601f", "pt.#4a2c12"][i], v2(c.x, c.z), PackedVector2Array([v2(0.095, 0.148), v2(0.0, 0.148)]), 18)
	k.tube("wd.#6b6152", PackedVector3Array([Vector3(6.78, 0.16, -5.33), Vector3(6.94, 0.44, -5.22)]), 0.011, 5, true)
	for i in 9:      # what dripped
		k.lathe_at("pt.#80601f", v2(6.2 + 0.23 * i, -5.0 + 0.5 * sin(i * 2.3)), PackedVector2Array([v2(0.03 + 0.02 * (i % 3), 0.0), v2(0.02 + 0.02 * (i % 3), 0.003), v2(0.0, 0.003)]), 9)
	# on the south side the second rank's boxes as they are: sand, and one layer over it
	for i in 3:
		var c := Vector3(6.3 + 1.15 * i, 0.0, 5.2 - 0.62 * i)
		k.bx("oak", c.x, 0.0, c.z - 0.35, c.x + 0.95, 0.52, c.z - 0.325, 0.004, "b")
		k.bx("oak", c.x, 0.0, c.z - 0.33, c.x + 0.025, 0.52, c.z + 0.30, 0.0, "b")
		k.bx("oak", c.x + 0.925, 0.0, c.z - 0.33, c.x + 0.95, 0.52, c.z + 0.30, 0.0, "b")
		if i != 1:
			k.bx("oak", c.x, 0.0, c.z + 0.28, c.x + 0.95, 0.52, c.z + 0.30, 0.0, "b")
		k.bx("sd.#8f8468", c.x + 0.026, 0.02, c.z - 0.324, c.x + 0.924, 0.44, c.z + 0.26, 0.0)
		for b in 9:
			if i != 1 or b < 5:
				k.push(Transform3D(Basis.IDENTITY, Vector3(c.x + 0.075 + 0.098 * b, 0.441, c.z - 0.30)))
				_bar(k, "bar", 0.0, 0.0, 0.0, 1.0, true, true)
				k.quad("bar", Vector3(-0.035, 0.05, 0.35), Vector3(0.035, 0.05, 0.35), Vector3(0.035, 0.05, 0.50), Vector3(-0.035, 0.05, 0.50), Vector3.UP)
				k.pop()
		k.sol_box(c.x, 0.0, c.z - 0.35, c.x + 0.95, 0.52, c.z + 0.30)
	k.lathe_at("sd.#8f8468", v2(7.92, 5.02), PackedVector2Array([v2(0.62, 0.0), v2(0.34, 0.13), v2(0.10, 0.24), v2(0.0, 0.25)]), 24)      # (one of them has come open)
	for q2: Array in [[9.3, 4.9, 0], [9.5, 4.3, 1], [9.1, 5.4, 2]]:
		k.put(Shed.sack(k, q2[2]), Transform3D(Basis(Vector3.UP, float(q2[1])), Vector3(q2[0], 0, q2[1])))
	z.omni(Vector3(6.9, 1.9, -4.9), TALLOW, 0.75, 5.5, {"gi": 1.0, "fog": 0.3, "flick": 0.5})
	z.omni(Vector3(7.6, 1.9, 5.3), TALLOW, 0.60, 5.5, {"gi": 1.0, "fog": 0.3, "flick": 0.5})
	for p: Vector3 in [Vector3(6.9, 1.62, -5.86), Vector3(7.6, 1.62, 5.86)]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if p.z < 0.0 else PI), Vector3(p.x, p.y, p.z + (-0.13 if p.z < 0.0 else 0.13))))
		k.bx("fe", -0.07, -0.030, 0.0, 0.07, -0.018, 0.14, 0.002)
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(0, -0.018, 0.075)))
		k.pop()
	z.thing({"id": "strong.paint", "p": Vector3(6.9, 0.5, -5.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "strong.sand", "p": Vector3(7.8, 0.6, 5.0), "kind": "look", "reach": 2.6})

const LATH := "oak"


## a ladder of plain poles, its foot at z 0, its head at z -lean
static func _ladder(k: Cd, h: float, lean := 0.62) -> String:
	var nm := "mintladder_%d" % roundi(h * 100.0)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	for s: float in [-0.21, 0.21]:
		p.tube("wd.#7d725f", PackedVector3Array([Vector3(s, 0.0, 0), Vector3(s * 0.92, h, -lean)]), 0.024, 7, true)
	var n := int(h / 0.29)
	for j in range(1, n):
		var t := (j + 0.3) / n
		p.tube("wd.#8a7f6b", PackedVector3Array([Vector3(-0.235, h * t, -lean * t), Vector3(0.235, h * t, -lean * t)]), 0.015, 6, true)
	return nm


## the strongroom's door: a millstone, nearly as high as two people, that rolls aside into the wall
static func _stone(z: Node3D, k: Cd) -> void:
	var R := 1.40
	# the slot it runs in, and what one sees of it
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(-1.29, 0, 0)))
	k.skin(STONE, -1.9, 3.9, 0.0, 3.05, [Cd.outline("flat", 1.10, 2.2)], 0.0, {})
	k.pop()
	k.quad(STONE, Vector3(-1.75, 0.003, -1.9), Vector3(-1.27, 0.003, -1.9), Vector3(-1.27, 0.003, 3.9), Vector3(-1.75, 0.003, 3.9), Vector3.UP)
	k.quad(STONE, Vector3(-1.75, 3.05, -1.9), Vector3(-1.27, 3.05, -1.9), Vector3(-1.27, 3.05, 3.9), Vector3(-1.75, 3.05, 3.9), Vector3.DOWN)
	k.quad(STONE, Vector3(-1.75, 0.0, -1.7), Vector3(-1.27, 0.0, -1.7), Vector3(-1.27, 3.05, -1.7), Vector3(-1.75, 3.05, -1.7), Vector3.BACK)
	for w: Array in [[-1.9, -0.55], [0.55, 3.9]]:
		k.sol_box(-1.29, 0.0, w[0], -0.4, 3.0, w[1])
	k.sol_box(-1.29, 2.2, -0.6, -0.4, 3.0, 0.6)
	var m := Cd.new()
	m.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	m.lathe("kit.w", PackedVector2Array([v2(0.150, -0.155), v2(0.46, -0.160), v2(0.48, -0.150), v2(1.34, -0.140), v2(1.385, -0.105), v2(1.40, -0.05), v2(1.40, 0.05), v2(1.385, 0.105), v2(1.34, 0.140), v2(0.48, 0.150), v2(0.46, 0.160), v2(0.150, 0.155), v2(0.135, 0.13), v2(0.135, -0.13), v2(0.150, -0.155)]), 96)
	m.pop()
	z.wants.append("kit.w")
	var base := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-1.52, R, 0.0))      # (its face looks into the hall)
	var disc: Node3D = z.mover("Millstone", m, base)
	var b := Cd.new()
	b.sol_box(-0.17, -R, -1.05, 0.17, R * 0.75, 1.05)
	var block: Node3D = z.mover("MillstoneSolid", b, Transform3D(Basis.IDENTITY, Vector3(-1.52, R, 0.0)), true)
	var st := {"open": 1.0, "hand": false, "was": true}
	var set_at := func(e: float) -> void:
		var s := 2.45 * e * e * (3.0 - 2.0 * e)
		disc.transform = Transform3D(Basis(Vector3.RIGHT, s / R) * base.basis, base.origin + Vector3(0, 0, s))
		block.position = base.origin + Vector3(0, 0, s)
	set_at.call(1.0)
	z.tick(func(dt: float) -> void:
		var h: float = 12.0 if z.host == null else z.host.sim_hour
		var day := h > 8.0 and h < 17.5
		if day != bool(st["was"]):      # (it is rolled away every morning and rolled to at dusk, whoever has touched it since)
			st["was"] = day
			st["hand"] = false
		var want := 1.0 if day != bool(st["hand"]) else 0.0
		var now := move_toward(float(st["open"]), want, dt * 0.30)
		if now != float(st["open"]):
			st["open"] = now
			set_at.call(now))
	z.use(Vector3(-2.2, 1.3, 0.0), "Roll the stone", func() -> bool:
		st["hand"] = not bool(st["hand"])
		z.host.call("sound", "door", z.transform * Vector3(-1.6, 1.0, 0.0), 0.9)
		return true, {"reach": 3.0})
	z.thing({"id": "strong.stone", "p": Vector3(-1.8, 1.5, 0.0), "kind": "use", "reach": 3.0, "act": "Roll the stone"})
