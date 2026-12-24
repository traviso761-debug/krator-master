extends RefCounted
## THE TREASURY AND THE COURT MINT (2026-12-24). The counting hall: a floor on which the realm is played out in counters, between walls hung with everybody's
## week; a hollow coin turns in the lantern and throws its light about. The strongroom: an endless vault of gold, nine metres long, painted and built in
## perspective for whoever is shown it from the door. The mint, where a gilded jaw bites every coin, and the Treasurer's room, papered with an earlier Sultan's
## paper money, are in cd_mint_rooms.gd.
## Axes: the zone's own (94, -1, 40): x east, z south. The street's door is in the south, the board under the lantern, the Treasurer's chair north of it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const More := preload("res://citadel/cd_mint_rooms.gd")
const WARM := Color(1.0, 0.76, 0.48)
const DAY := Color(1.0, 0.97, 0.90)
const VERD := "lq.#17493a"
const RED := "lq.#5c0f16"
const HUB := Vector2(-11.0, 5.5)         # the middle of the board, and of the lantern over it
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
	z.set_meta("airs", [{"box": AABB(Vector3(-0.2, -0.4, 7.4), Vector3(22.6, 6.8, 11.0)), "exp": 1.3, "fog": 14.0}, {"box": AABB(Vector3(-1.4, -0.4, -6.2), Vector3(11.6, 5.2, 12.4)), "exp": 1.3, "fog": 5.0}])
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
	var frame := {"head": "persian", "n": 12, "orders": [[0.09, -0.05, "gilt"], [0.26, 0.05, VERD], [0.06, 0.06, "gilt"]], "rev": "cal", "sill": "cal"}
	var pane := {"head": "trap", "orders": [[0.13, -0.04, VERD], [0.03, 0.02, "gilt"]], "rev": "cal", "deep": 0.5, "open": true, "sill": "cal"}
	var west: Array = []
	for x: float in [8.925, 4.525, 0.125, -4.275, -8.675]:
		west.append(pane.merged({"x": x, "y": 4.8, "w": 1.2, "h": 1.9, "lamp": [DAY, 0.50, 10.0, 0.4]}))
	var north: Array = []
	for x: float in [-6.6, -2.2, 2.2, 6.6]:
		north.append(pane.merged({"x": x, "y": 6.3, "w": 1.1, "h": 1.2, "lamp": [DAY, 0.42, 9.0, 0.4]}))
	var east: Array = []
	for x: float in [-4.525, -8.725]:
		east.append(pane.merged({"x": x, "y": 6.4, "w": 1.1, "h": 1.2, "lamp": [DAY, 0.40, 9.0, 0.4]}))
	var hole := Cd.rect2(-16.5, 1.9, -5.5, 9.1)
	var r := Rooms.dress(z, "mint.count", {
		"bands": [[0.0, 0.18, "cu.sl"], [0.18, 1.12, "jad"], [1.12, 1.19, "gilt", 0.03], [1.19, 4.62, "pt.#f3ead2"], [4.62, 4.70, "gilt", 0.03], [4.70, 99.0, "ta.#8fb8a0"]],
		"door": {"o": frame}, "at": {"mint.strong": {"w": 2.3, "h": 2.85, "head": "horse", "n": 16, "orders": [[0.10, -0.05, "gilt"], [0.34, 0.05, VERD], [0.06, 0.06, "gilt"]], "rev": "cu.sl", "deep": 0.27, "sill": "cu.sl"}},
		"ceil": {"k": "beams", "beam": "pt.#2f6f5c", "bracket": "pt.#f3ead2", "gold": "gilt", "gap": 1.5, "board": "pt.#efe4c8", "h": 0.42, "w": 0.28, "wells": [hole]}}, {"win": {3: west, 0: north, 1: east}})
	_floor(z, k, r)
	_lantern(z, k)
	_board(z, k)
	_chair(z, k)
	_purses(z, k)
	_pay(z, k, r)
	# the day: down through the lantern on the board, a little from the walls
	z.area(Vector3(HUB.x, 9.2, HUB.y), Vector3(0, -1, 0), 10.6, 6.8, DAY, 0.30, 14.0, {"role": "day", "gi": 1.0, "fog": 0.3, "spec": 0.3})
	for q: Array in [[-18.6, 0.2], [-3.4, 0.6], [-18.6, 12.0], [-3.4, 12.0]]:
		Sets.hung(z, r, "star", float(q[0]) + 11.0, float(q[1]) - 6.0, 7.58, 3.1, 1.3, 9.0, {"r": 0.30, "role": {"role": "eve", "by": 0.10}, "glow": "g.oil"})
	z.probe(Vector3(-11.0, 4.0, 6.0), Vector3(18.2, 8.4, 24.4), {"interior": true, "box": true, "off": Vector3(0, -1.8, 5.0)})


## flat stone, a rectangle of it
static func _slab(k: Cd, key: String, x0: float, z0: float, x1: float, z1: float, y := 0.0) -> void:
	k.flat(key, Cd.rect2(x0, z0, x1, z1), y, true)


static func _floor(_z: Node3D, k: Cd, r: Dictionary) -> void:
	var a: PackedVector2Array = r["poly"]
	var b := Cd.inset(a, 0.55)
	var c := Cd.inset(b, 0.05)
	k.band("jad", a, b, 0.0, true)
	k.band("brass", b, c, 0.0, true)
	var rim := Cd.rect2(-17.42, 1.08, -4.58, 9.92)
	var edge := Cd.rect2(-17.0, 1.5, -5.0, 9.5)
	for q: PackedVector2Array in Rooms.cut(c, [rim]):
		k.flat("cal", q, 0.0, true)
	k.band("jad", rim, edge, 0.0, true)
	var g := 0.012
	for i in 12:
		for j in 8:
			var x := -17.0 + i
			var w := 1.5 + j
			_slab(k, "amaz" if (i + j) % 2 else "cal", x + g, w + g, x + 1.0 - g, w + 1.0 - g)
			_slab(k, "brass", x + g, w - (0.0 if j == 0 else g), x + 1.0 - g, w + g)
			if j == 7:
				_slab(k, "brass", x + g, w + 1.0 - g, x + 1.0 - g, w + 1.0)
		_slab(k, "brass", -17.0 + i - (0.0 if i == 0 else g), 1.5, -17.0 + i + g, 9.5)
	_slab(k, "brass", -5.0 - g, 1.5, -5.0, 9.5)
	k.sol_floor(a, 0.0)
	# what is owed, along both ends of the board: one row for each of the eight dues; and the months along its sides, told by pips
	var up := Basis(Vector3.RIGHT, -PI * 0.5)
	for j in 8:
		for x: float in [-18.0, -4.0]:
			k.put(Craft.sign_of(k, j, "jad", 0.34, 0.004, "brass"), Transform3D(up, Vector3(x, 0.001, 2.0 + j)))
	for i in 12:
		for w: float in [1.29, 9.71]:
			for n in i + 1:
				var row := n / 6
				var many := mini(6, i + 1 - row * 6)
				k.lathe_at("brass", v2(-16.5 + i + (n % 6 - (many - 1) * 0.5) * 0.085, w + (row - (0.5 if i > 5 else 0.0)) * 0.09), PackedVector2Array([v2(0.026, 0.0), v2(0.024, 0.004), v2(0.0, 0.004)]), 10)


## the lantern: a gilt hip roof on four sides of windows, on four pillars; in it the coin turns
static func _lantern(z: Node3D, k: Cd) -> void:
	var c := Cd.rect2(-16.5, 1.9, -5.5, 9.1)
	var pane := {"head": "trap", "orders": [[0.12, -0.04, "gilt"]], "rev": "cal", "deep": 0.5, "sill": "cal"}
	for j in 4:
		var a := c[j]
		var b := c[(j + 1) % 4]
		var L := a.distance_to(b)
		var ops: Array = []
		for x: float in ([-4.2, -2.1, 0.0, 2.1, 4.2] if j % 2 == 0 else [-2.1, 0.0, 2.1]):
			ops.append(pane.merged({"s": L * 0.5 + x, "y": 1.95, "w": 1.1, "h": 1.2}))
		k.wall2(a, b, HUB, 7.55, 11.3, ops, [[7.55, 8.05, "pt.#2f6f5c"], [8.05, 8.12, "gilt", 0.03], [8.12, 11.12, "pt.#f3ead2"], [11.12, 11.3, "gilt", 0.03]], {"solid": false})
		for op: Dictionary in ops:
			(z.panes as Array).append({"p": z.transform * (Cd.wall_frame(a, b, HUB, 7.55) * Vector3(op["s"], 1.95, 0.0)), "n": z.transform.basis * -Cd.wall_frame(a, b, HUB, 7.55).basis.z, "w": 1.1, "h": 1.2, "head": "trap", "fill": ""})
	# the hip: four slopes to a ridge, painted, ribs of gilt wood
	var y0 := 11.3
	var y1 := 13.5
	var p := [Vector3(-16.5, y0, 1.9), Vector3(-5.5, y0, 1.9), Vector3(-5.5, y0, 9.1), Vector3(-16.5, y0, 9.1)]
	var q := [Vector3(-13.2, y1, 5.5), Vector3(-8.8, y1, 5.5)]
	k.face("pt.#2f6f5c", PackedVector3Array([p[0], p[1], q[1], q[0]]), Vector3(0, -1, 0.6))
	k.face("pt.#2f6f5c", PackedVector3Array([p[2], p[3], q[0], q[1]]), Vector3(0, -1, -0.6))
	k.face("pt.#2f6f5c", PackedVector3Array([p[1], p[2], q[1]]), Vector3(-0.6, -1, 0))
	k.face("pt.#2f6f5c", PackedVector3Array([p[3], p[0], q[0]]), Vector3(0.6, -1, 0))
	for e: Array in [[p[0], q[0]], [p[1], q[1]], [p[2], q[1]], [p[3], q[0]], [q[0], q[1]]]:
		k.tube("gilt", PackedVector3Array([e[0], e[1]]), 0.075, 8, true)
	for i in 9:
		var x := -15.4 + 1.1 * i
		for s: float in [-1.0, 1.0]:
			var t := clampf(1.0 - maxf(absf(x + 11.0) - 2.2, 0.0) / 3.3, 0.0, 1.0)
			k.tube("gilt", PackedVector3Array([Vector3(x, y0, 5.5 + 3.58 * s), Vector3(x, lerpf(y0, y1, t) - 0.02, 5.5 + 3.58 * s * (1.0 - t))]), 0.030, 6)
	Rooms.shade_top(z, c, 13.8)
	# the four that carry it
	for x: float in [-17.75, -4.25]:
		for w: float in [1.18, 9.82]:
			k.put(k.column("andes", 7.6, 0.30, {"key": "pt.#2f6f5c", "gold": "gilt", "base": "cu.sl", "bands": ["pt.#2f6f5c", "pt.#f3ead2", "pt.#2f6f5c"]}), Transform3D(Basis.IDENTITY, Vector3(x, 0, w)))
			k.sol_cyl(Vector3(x, 0, w), 0.42, 7.6)
	# the coin, hollow and gilded, heads and tails, turning on its chain; what the sun or the lamps throw at it goes round the walls
	var m := Cd.new()
	coin(m, "coin.w", "coin.e", "coin.m", 1.22, 0.16)
	m.tube("gilt", PackedVector3Array([Vector3(0, 1.20, 0), Vector3(0, 1.42, 0)]), 0.05, 8, true)
	var at := Vector3(HUB.x, 8.15, HUB.y)
	var disc: Node3D = z.mover("Coin", m, Transform3D(Basis.IDENTITY, at))
	k.tube("gilt", PackedVector3Array([at + Vector3(0, 1.4, 0), Vector3(HUB.x, y1, HUB.y)]), 0.018, 6)
	for s: float in [-1.0, 1.0]:
		var l: SpotLight3D = z.spot(at + Vector3(0, 0, 0.3 * s), at + Vector3(0, -2.9, 9.0 * s), Color(1.0, 0.80, 0.42), 5.0, 17.0, 9.5, {"role": "day", "gi": 0.0, "fog": 1.6, "att": 0.3, "edge": 0.25, "name": "Glint%d" % int(s)})
		l.get_parent().remove_child(l)
		disc.add_child(l)
		l.transform = Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI) * Basis(Vector3.RIGHT, -0.31), Vector3(0, 0, 0.3 * s))
	var turn := {"a": 0.7}
	z.tick(func(dt: float) -> void:
		turn["a"] = fposmod(float(turn["a"]) + dt * 0.21, TAU)
		disc.transform = Transform3D(Basis(Vector3.UP, float(turn["a"])), at))
	z.thing({"id": "mint.coin", "p": at, "kind": "look", "reach": 9.0})


## a counter as wide as a shield: so many pips
static func _counter(k: Cd, key: String, pip: String, n: int) -> String:
	var nm := "count_%s_%d" % [key.replace(".", "_"), n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	p.lathe(key, PackedVector2Array([v2(0.345, 0.0), v2(0.36, 0.012), v2(0.36, 0.056), v2(0.345, 0.07), v2(0.29, 0.07), v2(0.28, 0.062), v2(0.0, 0.062)]), 32)
	p.lathe(pip, PackedVector2Array([v2(0.318, 0.0702), v2(0.316, 0.0725), v2(0.304, 0.0725), v2(0.302, 0.0702)]), 32)
	var spots: Array = [[], [v2(0, 0)], [v2(-1, -1), v2(1, 1)], [v2(-1, -1), v2(0, 0), v2(1, 1)], [v2(-1, -1), v2(1, -1), v2(-1, 1), v2(1, 1)], [v2(-1, -1), v2(1, -1), v2(0, 0), v2(-1, 1), v2(1, 1)], [v2(-1, -1.1), v2(1, -1.1), v2(-1, 0), v2(1, 0), v2(-1, 1.1), v2(1, 1.1)]][n]
	for q: Vector2 in spots:
		p.lathe_at(pip, q * 0.125, PackedVector2Array([v2(0.052, 0.062), v2(0.050, 0.0675), v2(0.0, 0.0685)]), 14)
	return nm


## the year so far: ivory is what has come in, gold what is promised, red what is owed
static func _board(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in 12:
		for j in 8:
			var c := Vector3(-16.5 + i, 0.0, 2.0 + j)
			var h := 0
			var red := 0.06 if i < 5 else (0.30 if i < 8 else 1.0)
			if i < 8:
				h = 1 if rng.randf() < 0.80 else 0
				if rng.randf() < 0.22:
					h += rng.randi_range(1, 2)
			elif i == 8:
				h = [5, 9, 3, 7, 12, 4, 8, 6][j]      # (this month)
			elif rng.randf() < 0.34 - 0.08 * (i - 9):
				h = rng.randi_range(1, 3)      # (and what has been spent of the next ones)
			for n in h:
				var o := v2(rng.randf_range(-0.035, 0.035), rng.randf_range(-0.035, 0.035))
				var q := rng.randf()
				var key := "lq.cr" if q < red else ("cal.o" if q < red + (1.0 - red) * 0.68 else "gilt.2")
				k.put(_counter(k, key, "pt.bk" if key != "lq.cr" else "gilt", rng.randi_range(1, 6)), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), c + Vector3(o.x, 0.07 * n, o.y)))
			if h > 1:
				k.sol_cyl(c, 0.36, 0.07 * h)
	# the rakes they are pushed with: one at work, two in their rests
	var p := k.piece("rake", 90.0)
	p.tube("bamb", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, -3.5)]), 0.021, 8, true)
	p.bx("lq.cr", -0.34, -0.045, 0.0, 0.34, 0.045, 0.045, 0.012)
	p.bx("brass", -0.35, -0.050, 0.045, 0.35, 0.050, 0.058, 0.004)
	p.tube("brass", PackedVector3Array([Vector3(0, 0, -0.10), Vector3(0, 0, 0.0)]), 0.030, 10, true)
	k.put("rake", Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, 0.32), Vector3(-9.05, 0.055, 4.62)).translated_local(Vector3.ZERO))
	k.put("rake", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-6.6, 0.055, 10.75)))
	k.put("rake", Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.03), Vector3(-6.5, 0.055, 11.0)))
	z.thing({"id": "mint.board", "p": Vector3(-11.0, 0.2, 9.4), "kind": "look", "reach": 5.0})
	z.thing({"id": "mint.rake", "p": Vector3(-8.5, 0.4, 10.9), "kind": "use", "reach": 2.4})


## the red ladder chair the Treasurer calls from, and behind it on the wall the first coin of the reign, a halo from wherever one is owed something
static func _chair(z: Node3D, k: Cd) -> void:
	var c := Vector3(-11.0, 0.0, -0.75)
	k.push(Transform3D(Basis.IDENTITY, c))
	var top := 2.72
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.tube("lq.cr", PackedVector3Array([Vector3(sx * 0.80, 0.0, sz * 0.78), Vector3(sx * 0.46, top, sz * 0.40)]), 0.052, 8, true)
			k.lathe_at("gilt", v2(sx * 0.80, sz * 0.78), PackedVector2Array([v2(0.085, 0.0), v2(0.085, 0.06), v2(0.060, 0.09)]), 12)
		for y: float in [0.62, 1.55]:
			var t := y / top
			k.tube("lq.cr", PackedVector3Array([Vector3(sx * lerpf(0.80, 0.46, t), y, -lerpf(0.78, 0.40, t)), Vector3(sx * lerpf(0.80, 0.46, t), y, lerpf(0.78, 0.40, t))]), 0.030, 6)
		k.tube("lq.cr", PackedVector3Array([Vector3(sx * lerpf(0.80, 0.46, 0.23), 0.62, -lerpf(0.78, 0.40, 0.23)), Vector3(sx * lerpf(0.80, 0.46, 0.57), 1.55, lerpf(0.78, 0.40, 0.57))]), 0.022, 6)
	for i in 9:      # the way up, at the back
		var y := 0.28 + 0.27 * i
		var t := y / top
		var w := lerpf(0.80, 0.46, t)
		k.tube("lq.cr", PackedVector3Array([Vector3(-w, y, -lerpf(0.78, 0.40, t)), Vector3(w, y, -lerpf(0.78, 0.40, t))]), 0.026, 6)
	k.bx("lq.cr", -0.56, top, -0.50, 0.56, top + 0.07, 0.50, 0.014)
	k.bx("lq.cr", -0.46, 2.16, 0.42, 0.46, 2.21, 0.86, 0.010)      # where the feet go
	for sx: float in [-1.0, 1.0]:
		k.tube("gilt", PackedVector3Array([Vector3(sx * 0.42, 2.18, 0.84), Vector3(sx * 0.50, top, 0.48)]), 0.012, 6)
	var y1 := top + 0.07
	k.put(Parts.cushion(k, "vt.#1f5a48", 0.92, 0.80, 0.16, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, y1, 0.02)))
	k.plate("lq.cr", Cd.moved(Cd.outline("persian", 1.04, 1.30, 12), v2(0, y1)), -0.40, {})
	k.plate("lq.cr", Cd.moved(Cd.outline("persian", 1.04, 1.30, 12), v2(0, y1)), -0.47, {"back": true})
	k.rule("lq.cr", Cd.up3(Cd.moved(Cd.outline("persian", 1.04, 1.30, 12), v2(0, y1)), -0.40), Cd.up3(Cd.moved(Cd.outline("persian", 1.04, 1.30, 12), v2(0, y1)), -0.47), 1.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.40)))
	k.mould("gilt", Cd.moved(Cd.outline("persian", 0.94, 1.22, 12), v2(0, y1)), Cd.prof_flat(0.0, 0.035, 0.045, 0.008), false)
	k.pop()
	for sx: float in [-1.0, 1.0]:
		k.tube("lq.cr", PackedVector3Array([Vector3(sx * 0.52, y1 + 0.36, -0.44), Vector3(sx * 0.53, y1 + 0.38, 0.30), Vector3(sx * 0.53, y1 + 0.30, 0.42), Vector3(sx * 0.52, y1, 0.44)]), 0.028, 8)
	# a board to write on, a bell, and a horn to be heard with at the other end of the hall
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0.0, y1 + 0.44, 0.44)))
	k.bx("maho", -0.50, 0.0, -0.17, 0.30, 0.03, 0.20, 0.008)
	k.bx("pp.cm", -0.40, 0.030, -0.13, 0.12, 0.036, 0.16, 0.0)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -0.55) * Basis(Vector3.RIGHT, 0.25), Vector3(0.62, y1 + 0.62, 0.40)))
	k.lathe_z("brass", Vector3(0, 0, 0.42), 0.17, 0.004, 20)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("brass", PackedVector2Array([v2(0.022, -0.30), v2(0.030, 0.0), v2(0.065, 0.24), v2(0.19, 0.42)]), 24)
	k.pop()
	k.tube("brass", PackedVector3Array([Vector3(0, -0.02, -0.05), Vector3(-0.03, -0.42, -0.02)]), 0.014, 6)
	k.pop()
	k.tube("brass", PackedVector3Array([Vector3(-0.54, y1 + 0.34, 0.30), Vector3(-0.60, y1 + 0.86, 0.36), Vector3(-0.66, y1 + 0.90, 0.40)]), 0.012, 6)
	k.lathe_at("brass", v2(-0.66, 0.40), PackedVector2Array([v2(0.085, y1 + 0.70), v2(0.070, y1 + 0.74), v2(0.058, y1 + 0.84), v2(0.030, y1 + 0.885), v2(0.0, y1 + 0.89)]), 18)
	k.sol_box(-0.82, 0.0, -0.82, 0.82, 2.8, 0.82)
	k.pop()
	# the coin on the wall
	var y := 4.45
	k.push(Transform3D(Basis.IDENTITY, Vector3(-11.0, y, -5.90)))
	coin(k, "coin.w", "gilt", "coin.m", 1.55, 0.18, 96)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -0.10)))
	k.lathe("pt.#2f6f5c", PackedVector2Array([v2(1.98, 0.0), v2(1.98, 0.05), v2(1.62, 0.05)]), 96)
	k.lathe("gilt", PackedVector2Array([v2(2.06, 0.0), v2(2.06, 0.08), v2(1.97, 0.08), v2(1.97, 0.0)]), 96)
	k.pop()
	for i in 32:      # rays
		var a := TAU * i / 32.0
		var o := Vector3(cos(a), sin(a), 0)
		var s := Vector3(-o.y, o.x, 0) * 0.055
		k.face("gilt", PackedVector3Array([o * 1.66 - s + Vector3(0, 0, -0.045), o * 1.66 + s + Vector3(0, 0, -0.045), o * 1.93 + Vector3(0, 0, -0.045)]), Vector3.BACK)
	k.pop()
	z.area(Vector3(-11.0, y, -3.2), Vector3(0, 0, -1), 2.4, 2.4, Color(1.0, 0.82, 0.5), 0.5, 5.0, {"gi": 0.4, "spec": 0.9, "fog": 0.0})
	z.thing({"id": "mint.chair", "p": c + Vector3(0, 1.6, 0.8), "kind": "look", "reach": 4.0})
	z.thing({"id": "mint.halo", "p": Vector3(-11.0, y, -5.8), "kind": "read", "reach": 6.0})


## a purse on a peg: gathered at its neck, sealed, a bone tag at it. It hangs from its origin, half a metre long
static func _purse(k: Cd, key: String, j: int) -> String:
	var nm := "purse_%s_%d" % [key.replace(".", "_").replace("#", ""), j]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 42.0)
	var fat: float = [1.0, 0.86, 1.10][j]
	var rows: Array = []
	for q: Array in [[-0.055, 0.075, 0.30, 0.35], [-0.100, 0.034, 0.10, 0.6], [-0.125, 0.036, 0.10, 0.6], [-0.18, 0.080, 0.20, 0.55], [-0.27, 0.128, 0.10, 0.52], [-0.36, 0.135, 0.04, 0.55], [-0.43, 0.100, 0.03, 0.62], [-0.462, 0.010, 0.0, 0.8]]:
		var row := PackedVector3Array()
		for i in 15:
			var a := TAU * i / 14.0
			var w := float(q[1]) * fat * (1.0 + float(q[2]) * cos(a * 7.0) * 0.5)
			row.append(Vector3(cos(a) * w, q[0], 0.075 + sin(a) * w * float(q[3])))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	p.tube("rope", PackedVector3Array([Vector3(0, 0.005, 0.03), Vector3(-0.03, -0.06, 0.06), Vector3(-0.036, -0.112, 0.075), Vector3(0.036, -0.112, 0.080), Vector3(0.03, -0.06, 0.06), Vector3(0, 0.005, 0.03)]), 0.006, 4)
	p.bx("cal.o", 0.022, -0.225, 0.118, 0.062, -0.135, 0.124, 0.0)
	for i in 2 + j:
		p.lathe_z("pt.bk", Vector3(0.042, -0.205 + 0.024 * i, 0.124), 0.006, 0.001, 5)
	p.lathe_z("pt.cr", Vector3(-0.02, -0.128, 0.098), 0.019, 0.012, 9)
	return nm


## a week of everybody's, on two walls: they hang over each other like the scales of a fish, green below and gold above. Pay is on Accounts day; by that evening
## the walls are bare
static func _purses(z: Node3D, k: Cd) -> void:
	var hues := ["le.#e8b02c", "le.#e2c468", "le.#dcd6a4", "le.#a9cfa8", "le.#62a88c", "le.#2f7f69", "le.#164f42"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for w: Array in [[-20.0, 1.0, -5.55, 17.55], [-2.0, -1.0, -5.55, -1.85], [-2.0, -1.0, 1.95, 11.85]]:
		var n := floori((float(w[3]) - float(w[2])) / 0.405)
		var g := (float(w[3]) - float(w[2])) / n
		for j in 7:
			var y := 4.45 - 0.42 * j
			var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 * float(w[1])), Vector3(w[0], y, 0.0))
			for i in n - (j % 2):
				var at := Vector3(float(w[0]) + 0.004 * float(w[1]), y, float(w[2]) + g * (i + 0.5 + 0.5 * (j % 2)))
				var f := Transform3D(fr.basis, at)
				k.put(_peg(k), f)
				if rng.randf() < 0.045:
					continue
				k.put(_purse(k, hues[j], rng.randi_range(0, 2)), f * Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)).scaled(Vector3.ONE * rng.randf_range(1.34, 1.46)), Vector3(0, 0, 0.004 + 0.007 * (6 - j) + rng.randf_range(0.0, 0.012))))
	z.thing({"id": "mint.purses", "p": Vector3(-19.7, 2.6, 6.0), "kind": "read", "reach": 4.0})
	z.thing({"id": "mint.purses2", "p": Vector3(-2.3, 2.6, 7.0), "kind": "read", "reach": 4.0})


static func _peg(k: Cd) -> String:
	if not k.has_part("mint_peg"):
		var p := k.piece("mint_peg", 26.0)
		p.tube("brass", PackedVector3Array([Vector3(0, -0.012, 0), Vector3(0, 0.0, 0.055), Vector3(0, 0.030, 0.066)]), 0.008, 5, true)
	return "mint_peg"


## where one is paid: two counters by the door, their fronts nailed over with every false coin that ever was handed across them
static func _pay(z: Node3D, k: Cd, r: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var c := -11.0 + s * 5.55
		k.push(Transform3D(Basis.IDENTITY, Vector3(c, 0.0, 14.7)))
		k.sb("maho", -2.95, 0.0, -0.36, 2.95, 1.02, 0.36, 0.012)
		k.bx("cu.sl", -3.0, 0.0, -0.41, 3.0, 0.14, 0.43, 0.0, "b")
		k.bx("jad", -3.06, 1.02, -0.46, 3.06, 1.08, 0.50, 0.016)
		k.panel("hoard.f", Vector3(-2.80, 0.20, 0.366), Vector3(2.80, 0.20, 0.366), Vector3(2.80, 0.96, 0.366), Vector3(-2.80, 0.96, 0.366), Vector3.BACK, v2(5.6, 0.76))
		k.mould("brass", Cd.moved(Cd.outline("flat", 5.6, 0.76), v2(0, 0.20)), Cd.prof_flat(0.0, 0.04, 0.39, 0.004), true)
		for i in 4:      # a lattice between one hand and the other, with room for the hand
			var x := -2.2 + 1.467 * i
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.08, 0.06)))
			k.plate("ja.g", PackedVector2Array([v2(-0.65, 0.0), v2(-0.65, 0.86), v2(0.65, 0.86), v2(0.65, 0.0), v2(0.30, 0.0), v2(0.30, 0.26), v2(-0.30, 0.26), v2(-0.30, 0.0)]), 0.0, {})
			k.plate("ja.g", PackedVector2Array([v2(-0.65, 0.0), v2(-0.65, 0.86), v2(0.65, 0.86), v2(0.65, 0.0), v2(0.30, 0.0), v2(0.30, 0.26), v2(-0.30, 0.26), v2(-0.30, 0.0)]), -0.012, {"back": true})
			k.pop()
		for i in 5:
			k.tube("brass", PackedVector3Array([Vector3(-2.934 + 1.467 * i, 1.08, 0.055), Vector3(-2.934 + 1.467 * i, 2.02, 0.055)]), 0.022, 8, true)
			k.ball("brass", Vector3(-2.934 + 1.467 * i, 2.05, 0.055), 0.045, 10)
		k.tube("brass", PackedVector3Array([Vector3(-2.95, 1.95, 0.055), Vector3(2.95, 1.95, 0.055)]), 0.016, 6)
		for i in 3:      # what lies on the clerk's side: a tray in piles, a scale, a book
			var x := -2.2 + 1.467 * (i + (0 if s < 0.0 else 1))
			_tray(k, Vector3(x, 1.08, -0.20), i + int(s))
		k.pop()
		k.sol_box(c - 3.0, 1.0, 14.65, c + 3.0, 2.0, 14.85)
		Rooms.furnish(z, r, [["xanadu_common_stool", s * 4.1, 7.75, 0.0], ["xanadu_common_stool", s * 6.6, 7.65, 30.0]])
		Rooms.furnish(z, r, [["xanadu_common_bench", s * 4.6, 11.55, 180.0], ["xanadu_common_bench", s * 7.0, 11.55, 180.0]])
	Rooms.furnish(z, r, [["xanadu_assay_weighing_table", -6.4, 5.55, 180.0], ["xanadu_mint_pyx_cabinet", -8.55, 4.9, 90.0], ["xanadu_works_tally_board", 8.72, 8.6, -90.0], ["xanadu_treasury_coin_shelving", -3.6, -11.62, 0.0], ["xanadu_treasury_coin_shelving", 3.6, -11.62, 0.0], ["xanadu_works_scribe_desk", -6.6, -9.9, 20.0], ["xanadu_common_stool", -6.8, -10.8, 0.0], ["xanadu_works_scribe_desk", 6.6, -9.9, -20.0], ["xanadu_common_stool", 6.8, -10.8, 0.0]])
	for q: Array in [[-3.0, 11.2, 0, 0.4], [-3.45, 11.05, 1, 1.9], [-3.1, 11.7, 2, 3.0], [-19.2, 12.2, 1, 0.2], [-19.0, 12.85, 0, 1.2]]:      # sacks on their way from the mint to the counters
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.26, 0.7)
	k.put(Craft.abacus(k, 1.5, 1.7, 9, 3), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-19.72, 0.0, -4.1)))
	k.sol_box(-20.0, 0.0, -4.9, -19.55, 1.7, -3.3)
	# the waiting side: a runner from the door to the board
	k.put(Parts.rug(k, "rp.#1d5a4c", 2.0, 4.6, "rp.go"), Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.006, 13.4)))
	z.thing({"id": "mint.counter", "p": Vector3(-16.5, 0.7, 15.1), "kind": "read", "reach": 3.0})
	z.thing({"id": "mint.pay", "p": Vector3(-5.5, 1.3, 15.1), "kind": "use", "reach": 2.6})


## coins in piles on a tray
static func _tray(k: Cd, at: Vector3, seed_: int) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.bx("maho", -0.34, 0.0, -0.17, 0.34, 0.022, 0.17, 0.006)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_ + 90
	for i in 7:
		for j in 3:
			var h := 0.012 + 0.011 * rng.randi_range(0, 9)
			k.lathe_at("gilt.2" if j else "silv", v2(-0.27 + 0.09 * i, -0.10 + 0.10 * j), PackedVector2Array([v2(0.018, 0.022), v2(0.018, 0.022 + h), v2(0.0, 0.022 + h)]), 12)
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


static func _strong(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "mint.strong", {"bands": [[0.0, 99.0, "brk"]], "door": {"o": {"head": "flat", "orders": [[0.16, -0.045, "gilt.2"], [0.03, 0.02, "iron"]], "rev": "cu.sl", "deep": 1.27, "sill": "cu.sl"}},
		"ceil": {"k": "flat", "key": "ramm"}})
	var q := Cd.new()
	_vault(q)
	_guard(q)
	_ranks(q)
	_fold(k, q)
	# the floor one stands on, and the lanes behind the scenery
	for s: float in [-1.0, 1.0]:
		k.flat("cu.sl", PackedVector2Array([v2(3.55, 5.0 * s), v2(10.0, 0.7 * s), v2(10.0, 6.0 * s), v2(3.55, 6.0 * s)]), 0.0, true)
	k.sol_floor(r["poly"], 0.0)
	k.sol_hull(PackedVector3Array([Vector3(3.4, -0.3, -6), Vector3(3.4, 0, -6), Vector3(3.4, -0.3, 6), Vector3(3.4, 0, 6), Vector3(9.75, 1.375, -1), Vector3(9.75, 1.375, 1), Vector3(9.75, 0.9, -1), Vector3(9.75, 0.9, 1), Vector3(4.62, 0.23, -6), Vector3(4.62, 0.23, 6)]))
	# the wall with the door in it, lined like the rest
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.05, 0, 0)))
	var line := _section(5.90, 2.3, 2.1)
	var w := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
	for poly: PackedVector2Array in Geometry2D.clip_polygons(w, Cd.rect2(-0.76, -0.1, 0.76, 2.40)):
		if not Geometry2D.is_polygon_clockwise(poly) or poly.size() > 5:
			k.plate(RED, poly, 0.0, {})
	k.pop()
	# the first arch, real: whoever goes round behind its foot sees what the rest is made of
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(3.40, 0, 0)))
	var arch := PackedVector2Array([v2(-4.1, 0.0)]) + _turned(_section(4.1, 2.3, 1.72)) + PackedVector2Array([v2(4.1, 0.0)])
	for e in 2:
		var o := PackedVector2Array([v2(-5.92, 0.0)]) + _turned(_section(5.92, 2.3, 2.12)) + PackedVector2Array([v2(5.92, 0.0)])
		for i in arch.size() - 1:
			var j := i
			var A := Vector3(o[j].x, o[j].y, -0.2 * e)
			var B := Vector3(o[j + 1].x, o[j + 1].y, -0.2 * e)
			var C := Vector3(arch[j + 1].x, arch[j + 1].y, -0.2 * e)
			var D := Vector3(arch[j].x, arch[j].y, -0.2 * e)
			k.quad("cu.bk", A, B, C, D, Vector3.BACK if e == 0 else Vector3.FORWARD)
	k.rule("gilt", Cd.up3(arch, 0.0), Cd.up3(arch, -0.2), -1.0)
	k.mould("gilt", arch, Cd.prof_flat(0.02, 0.30, 0.05, 0.012), false)
	for s: float in [-1.0, 1.0]:
		k.bx("gilt", s * 4.12 - (0.0 if s > 0.0 else 0.42), 2.20, -0.02, s * 4.12 + (0.42 if s > 0.0 else 0.0), 2.36, 0.12, 0.012)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_box(3.38, 0.0, 4.1 if s > 0.0 else -6.0, 3.62, 4.4, 6.0 if s > 0.0 else -4.1)
	_solids(k)
	_behind(z, k)
	_stone(z, k)
	# lamps in a row down the middle: each is smaller than the last, and burns less
	for q2: Array in [[1.2, 1.5], [6.5, 1.0], [12.5, 1.0], [18.5, 1.0], [30.5, 1.0]]:
		var p := Vector3(float(q2[0]), 2.95, 0.0)
		var s := shrink(p.x + 1.0)
		z.omni(really(p), WARM, float(q2[1]) * (1.15 * s * s + 0.10), 7.5 * s + 0.6, {"gi": 1.0, "fog": 0.5 * s, "flick": 0.5, "att": 1.0})
	z.omni(Vector3(9.90, 1.62, 0.0), Color(1.0, 0.85, 0.6), 0.5, 1.4, {"gi": 0.2, "fog": 0.0})
	z.probe(Vector3(1.9, 2.2, 0.0), Vector3(4.2, 4.6, 12.2), {"interior": true, "box": true})
	z.probe(Vector3(6.8, 2.2, 0.0), Vector3(6.6, 4.6, 12.2), {"interior": true, "box": true, "off": Vector3(-2.2, 0.0, 0)})
	z.thing({"id": "strong.vault", "p": Vector3(2.4, 1.5, 0.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "strong.guard", "p": really(Vector3(33.0, 1.0, 1.34)), "kind": "look", "reach": 3.0})
	z.thing({"id": "strong.end", "p": Vector3(9.7, 1.6, 0.0), "kind": "look", "reach": 2.6})


static func _turned(l: PackedVector2Array) -> PackedVector2Array:
	var out := l.duplicate()
	out.reverse()
	return out


## the vault as it seems: walls, ribs, floor and a door at the end of it. x + 1 is how far from the eye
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
			q.quad(RED, pt.call(a, x0), pt.call(a, x1), pt.call(b, x1), pt.call(b, x0), n)
		for s: float in [-1.0, 1.0]:
			if x0 < 3.39 or x0 > 5.45:      # (between the first arch and the next bay there is no wall)
				q.quad(RED, Vector3(x0, 0, 5.9 * s), Vector3(x1, 0, 5.9 * s), Vector3(x1, 2.3, 5.9 * s), Vector3(x0, 2.3, 5.9 * s), Vector3(0, 0, -s))
		# the floor: a red runner between two lines of brass, black slabs under the chests
		var f0 := x0 if x0 > 0.06 else 0.0
		for b: Array in [[-0.95, 0.95, "rp.#8f1622"], [0.95, 1.08, "rp.go"], [-1.08, -0.95, "rp.go"], [1.08, 1.30, "cu.sl"], [-1.30, -1.08, "cu.sl"], [1.30, 7.2 if x0 > 3.39 and x0 < 5.45 else 5.9, "cu.bk"], [-(7.2 if x0 > 3.39 and x0 < 5.45 else 5.9), -1.30, "cu.bk"]]:
			q.quad(str(b[2]), Vector3(f0, 0.004, b[0]), Vector3(x1, 0.004, b[0]), Vector3(x1, 0.004, b[1]), Vector3(f0, 0.004, b[1]), Vector3.UP)
	# ribs, gilt; further in, yellow
	for i in 10:
		var x := 9.5 + 6.0 * i
		var key := "gilt" if i < 2 else "pt.#dfa21c"
		var out := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
		for j in out.size() - 1:
			var a := out[j]
			var b := out[j + 1]
			var a1 := v2(a.x * 0.955, a.y - (0.14 if a.y > 2.31 else 0.0))
			var b1 := v2(b.x * 0.955, b.y - (0.14 if b.y > 2.31 else 0.0))
			q.quad(key, pt.call(a1, x - 0.32), pt.call(a1, x + 0.32), pt.call(b1, x + 0.32), pt.call(b1, x - 0.32), Vector3(0, -(a.y + b.y - 4.6) / 4.4 if a.y > 2.2 else 0.0, -(a.x + b.x) / 11.8))
			q.quad(key, pt.call(a, x - 0.32), pt.call(b, x - 0.32), pt.call(b1, x - 0.32), pt.call(a1, x - 0.32), Vector3.LEFT)
			q.quad(key, pt.call(a, x + 0.32), pt.call(b, x + 0.32), pt.call(b1, x + 0.32), pt.call(a1, x + 0.32), Vector3.RIGHT)
	# lamps on chains
	for i in 10:
		var x := 0.5 + 6.0 * i if i > 0 else 1.2
		q.tube("iron", PackedVector3Array([Vector3(x, 4.42, 0), Vector3(x, 3.26, 0)]), 0.014, 5)
		_globe(q, x)
	# at the end of it a door, standing open, somebody's lamp behind it
	var e := 63.5
	var wall := PackedVector2Array([v2(5.9, 0.0)]) + line + PackedVector2Array([v2(-5.9, 0.0)])
	q.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(e, 0, 0)))
	for poly: PackedVector2Array in Geometry2D.clip_polygons(wall, Cd.rect2(-0.85, -0.1, 0.85, 2.7)):
		q.plate(RED, poly, 0.0, {})
	q.mould("gilt", Cd.outline("flat", 1.7, 2.7), Cd.prof_flat(0.0, 0.30, 0.10, 0.02), false)
	q.quad("g.amber", Vector3(-0.85, 0.0, -0.30), Vector3(0.85, 0.0, -0.30), Vector3(0.85, 2.7, -0.30), Vector3(-0.85, 2.7, -0.30), Vector3.BACK)
	q.pop()


## the guard, thirty-four metres off as it seems: as tall as a hand is long, of painted wood, and never yet relieved
static func _guard(q: Cd) -> void:
	q.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(33.0, 0.0, 1.34)))
	q.lathe("lq.gr", PackedVector2Array([v2(0.0, 0.0), v2(0.40, 0.0), v2(0.42, 0.10), v2(0.36, 0.14)]), 14)
	for s: float in [-1.0, 1.0]:
		q.lathe_at("lq.bk", v2(0.11 * s, 0.02), PackedVector2Array([v2(0.10, 0.13), v2(0.09, 0.24), v2(0.075, 0.52)]), 10)
	q.lathe("lq.bl", PackedVector2Array([v2(0.17, 0.46), v2(0.33, 0.48), v2(0.31, 0.62), v2(0.22, 0.95), v2(0.19, 1.06), v2(0.25, 1.24), v2(0.27, 1.40), v2(0.20, 1.50), v2(0.07, 1.54)]), 16)
	q.lathe("lq.cr", PackedVector2Array([v2(0.205, 0.97), v2(0.225, 1.02), v2(0.205, 1.08)]), 16)
	q.bx("lq.go", -0.02, 0.50, 0.17, 0.02, 1.46, 0.29, 0.0)
	q.ball("lq.#c98a5a", Vector3(0, 1.65, 0), 0.125, 14, 1.12)
	for s: float in [-1.0, 1.0]:
		q.ball("lq.wh", Vector3(0.045 * s, 1.675, 0.108), 0.022, 8)
		q.ball("lq.bk", Vector3(0.045 * s, 1.675, 0.124), 0.011, 6)
		q.tube("lq.bk", PackedVector3Array([Vector3(0.005 * s, 1.605, 0.128), Vector3(0.05 * s, 1.60, 0.125), Vector3(0.10 * s, 1.64, 0.10)]), [0.013, 0.012, 0.004], 5)
	q.ball("lq.#c98a5a", Vector3(0, 1.64, 0.13), 0.020, 8, 1.4)
	q.lathe("lq.wh", PackedVector2Array([v2(0.12, 1.72), v2(0.18, 1.74), v2(0.19, 1.80), v2(0.16, 1.87), v2(0.08, 1.91), v2(0.0, 1.92)]), 14)
	q.tube("lq.cr", PackedVector3Array([Vector3(0.0, 1.88, 0.10), Vector3(0.02, 2.02, 0.12), Vector3(0.05, 2.12, 0.07)]), [0.014, 0.022, 0.003], 5)
	q.tube("lq.bl", PackedVector3Array([Vector3(-0.24, 1.42, 0.0), Vector3(-0.33, 1.16, 0.05), Vector3(-0.27, 0.98, 0.24)]), [0.075, 0.062, 0.05], 8, true)
	q.tube("lq.bl", PackedVector3Array([Vector3(0.24, 1.42, 0.0), Vector3(0.34, 1.18, 0.02), Vector3(0.33, 1.20, 0.22)]), [0.075, 0.062, 0.05], 8, true)
	q.tube("maho", PackedVector3Array([Vector3(0.36, 0.16, 0.20), Vector3(0.345, 0.70, 0.235)]), [0.045, 0.028], 7, true)
	q.tube("iron", PackedVector3Array([Vector3(0.345, 0.70, 0.235), Vector3(0.32, 1.86, 0.27)]), 0.018, 7, true)
	q.pop()


static func _globe(q: Cd, x: float) -> void:
	q.lathe_at("g.oil", v2(x, 0.0), PackedVector2Array([v2(0.0, 2.74), v2(0.10, 2.78), v2(0.17, 2.90), v2(0.17, 3.02), v2(0.09, 3.14)]), 14)
	q.lathe_at("gilt", v2(x, 0.0), PackedVector2Array([v2(0.10, 3.13), v2(0.11, 3.17), v2(0.03, 3.28), v2(0.0, 3.29)]), 12)


## chests in ranks along the runner, and the hills of coin behind them
static func _ranks(q: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for s: float in [-1.0, 1.0]:
		# the hills
		for part: Array in [[0.10, 3.36, 5], [5.47, 63.4, 74]]:
			var rows: Array = []
			var n: int = part[2]
			for i in n + 1:
				var x := lerpf(float(part[0]), float(part[1]), float(i) / n)
				var row := PackedVector3Array()
				for j in 9:
					var w := 2.55 + (5.9 - 2.55) * j / 8.0
					var h := 0.42 + 1.30 * smoothstep(0.0, 1.0, j / 7.0) + 0.24 * sin(x * 0.9 + 2.0 * s) * sin(w * 1.7 + x * 0.31) + 0.12 * sin(x * 2.3 + w * 2.9) + 0.30 * sin(x * 0.37 + s)
					var run := smoothstep(5.47, 7.3, x) if x > 4.0 else 1.0      # (it runs out before the first arch)
					row.append(Vector3(x, maxf(0.16 * run, h * run) if j > 0 else 0.02, w * s))
				rows.append(row)
			q.sheet("hoard", rows, false, s)
		# the chests
		var xs: Array = [0.55, 2.0]
		for i in 33:
			xs.append(6.0 + 1.75 * i)
		for i in xs.size():
			_chest(q, float(xs[i]), s, i, rng)
	# what else is in the hills: jars, a throne nobody asked for, ewers
	for i in 26:
		var x := 5.9 + 2.2 * i + rng.randf_range(-0.5, 0.5)
		var s := -1.0 if i % 2 else 1.0
		var c := v2(x, s * rng.randf_range(3.7, 5.0))
		var y := 1.15 + rng.randf_range(-0.15, 0.25)
		var f := rng.randf_range(0.8, 1.35)
		q.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5)), Vector3(c.x, y, c.y)))
		q.lathe("gilt" if i % 3 else "silv", PackedVector2Array([v2(0.10 * f, -0.5), v2(0.24 * f, -0.1 * f), v2(0.27 * f, 0.12 * f), v2(0.16 * f, 0.34 * f), v2(0.07 * f, 0.42 * f), v2(0.08 * f, 0.52 * f), v2(0.15 * f, 0.58 * f), v2(0.06 * f, 0.58 * f)]), 12)
		q.pop()


## a chest with its lid thrown back, heaped; s the side it stands on
static func _chest(q: Cd, x: float, s: float, i: int, rng: RandomNumberGenerator) -> void:
	var w := 1.24
	var d0 := 1.42
	var d1 := 2.30
	var wood: String = ["maho", "lq.nv", "maho", "lq.#1f5a48"][i % 4]
	var z0 := minf(d0 * s, d1 * s)
	var z1 := maxf(d0 * s, d1 * s)
	q.bx(wood, x, 0.0, z0, x + w, 0.72, z1, 0.014, "b")
	for t: float in [0.08, 0.5, 0.92]:
		q.bx("gilt.2", x + w * t - 0.03, 0.0, z0 - 0.012, x + w * t + 0.03, 0.735, z1 + 0.012, 0.0, "b")
	q.bx("gilt.2", x + w * 0.5 - 0.09, 0.44, minf(d0 * s, d0 * s - 0.03 * s), x + w * 0.5 + 0.09, 0.66, maxf(d0 * s, d0 * s - 0.03 * s), 0.006)
	# the lid, leaning back against the hill
	var lid: Array = []
	for j in 7:
		var a := PI * j / 6.0
		var p := v2(d1 + 0.10 + 0.28 * sin(a), 0.74 + 0.43 * (1.0 - cos(a)))
		lid.append(PackedVector3Array([Vector3(x, p.y, p.x * s), Vector3(x + w, p.y, p.x * s)]))
	q.sheet(wood, lid, false, s, true)
	q.quad("vt.cr", Vector3(x + 0.03, 0.76, (d1 + 0.09) * s), Vector3(x + w - 0.03, 0.76, (d1 + 0.09) * s), Vector3(x + w - 0.03, 1.58, (d1 + 0.09) * s), Vector3(x + 0.03, 1.58, (d1 + 0.09) * s), Vector3(0, 0, -s))
	# the heap
	var key := "hoard.s" if i % 5 == 3 else "hoard"
	var hi := 0.20 + 0.10 * rng.randf()
	var rows: Array = []
	for a in 6:
		var row := PackedVector3Array()
		for b in 7:
			var u := a / 5.0
			var v := b / 6.0
			var h := 0.70 + hi * pow(sin(PI * u) * sin(PI * v), 0.7) + 0.035 * sin(a * 2.7 + i) * sin(b * 1.9 + i)
			row.append(Vector3(x + 0.03 + (w - 0.06) * u, h if a > 0 and a < 5 and b > 0 and b < 6 else 0.69, lerpf(d0 + 0.03, d1 - 0.03, v) * s))
		rows.append(row)
	q.sheet(key, rows, false, s)


## what stops one in it
static func _solids(k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		k.sol_box(0.1, 0.0, 1.40 if s > 0.0 else -6.0, 3.36, 1.3, 6.0 if s > 0.0 else -1.40)
		for q: Array in [[1.40, 0.0, 1.0], [5.9, 0.0, 2.4]]:      # the chests' fronts, the false wall
			var pts := PackedVector3Array()
			for x: float in [5.5, 63.5]:
				for e: Array in ([[1.40, 0.0], [1.40, 0.9], [5.9, 0.0], [5.9, 2.0]] if float(q[0]) < 2.0 else [[5.9, 0.0], [5.9, 2.4], [6.1, 0.0], [6.1, 2.4]]):
					pts.append(really(Vector3(x, float(e[1]), float(e[0]) * s)))
			k.sol_hull(pts)
		var top := PackedVector3Array()
		for x: float in [3.7, 63.5]:
			for e: Array in [[5.9, 2.35], [3.0, 4.15], [0.0, 4.42], [5.9, 2.7], [0.0, 4.8]]:
				top.append(really(Vector3(x, float(e[1]), float(e[0]) * s)))
		k.sol_hull(top)
		k.sol_hull(PackedVector3Array([Vector3(4.55, 0.23, 5.1 * s), Vector3(4.55, 0.23, 6.0 * s), Vector3(4.55, 0.0, 5.1 * s), Vector3(4.55, 0.0, 6.0 * s), Vector3(5.9, 0.0, 5.0 * s), Vector3(5.9, 0.0, 6.0 * s)]))      # a plank down
		k.quad("plank", Vector3(4.55, 0.235, 5.15 * s), Vector3(4.55, 0.235, 5.98 * s), Vector3(5.9, 0.008, 5.98 * s), Vector3(5.9, 0.008, 5.15 * s), Vector3.UP)
	k.sol_box(9.74, 0.0, -1.2, 10.0, 2.4, 1.2)


## the other side of all that gold: laths, props, a pot of yellow, and the chests of the second rank from behind
static func _behind(z: Node3D, k: Cd) -> void:
	var q := Cd.new()
	var line := _section(6.02, 2.3, 2.2)
	var pt := func(p: Vector2, x: float) -> Vector3: return Vector3(x, p.y, p.x)
	var xs := PackedFloat32Array([5.453, 8.0, 11.0, 16.0, 24.0, 38.0, 63.6])
	for i in xs.size() - 1:
		for j in line.size() - 1:
			var a := line[j]
			var b := line[j + 1]
			q.quad("lath", pt.call(a, xs[i]), pt.call(a, xs[i + 1]), pt.call(b, xs[i + 1]), pt.call(b, xs[i]), Vector3(0, (a.y + b.y - 4.6) / 4.4 + 0.25, (a.x + b.x) / 12.0))
		for s: float in [-1.0, 1.0]:
			q.quad("lath", Vector3(xs[i], -0.9, 6.02 * s), Vector3(xs[i + 1], -3.0, 6.02 * s), Vector3(xs[i + 1], 2.3, 6.02 * s), Vector3(xs[i], 2.3, 6.02 * s), Vector3(0, 0, s))
	_fold(k, q)
	for s: float in [-1.0, 1.0]:      # posts, and props from the floor
		for x: float in [4.62, 5.9, 7.2, 8.5, 9.62]:
			var w := lerpf(5.12, 0.98, (x - 4.55) / 5.2) + 0.10
			var y := lerpf(2.21, 1.76, (x - 4.55) / 5.2)
			k.tube("plank", PackedVector3Array([Vector3(x, 0.0, w * s), Vector3(x, y + 0.1, w * s)]), 0.045, 4, true)
			if w < 4.6:
				k.tube("plank", PackedVector3Array([Vector3(x, 0.02, (w + 1.15) * s), Vector3(x, y, (w + 0.04) * s)]), 0.032, 4, true)
		k.tube("plank", PackedVector3Array([Vector3(4.6, 2.18, 5.18 * s), Vector3(9.7, 1.72, 1.12 * s)]), 0.040, 4, true)
	# on the north side somebody has been touching up the gold
	k.put(Craft.ladder(k, 2.4), Transform3D(Basis(Vector3.UP, 2.2), Vector3(7.4, 0, -4.6)))
	Rooms.furnish(z, {"c": v2(0, 0), "y": 0.0}, [["xanadu_common_stool", 6.2, -4.9, 20.0]])
	for i in 3:
		var c := Vector3(6.75 + 0.30 * i, 0.0, -5.35 + 0.12 * i)
		k.lathe_at("copp", v2(c.x, c.z), PackedVector2Array([v2(0.10, 0.0), v2(0.12, 0.19), v2(0.112, 0.19), v2(0.10, 0.15)]), 18)
		k.lathe_at(["pt.#e8a812", "pt.#e8a812", "pt.#7a1420"][i], v2(c.x, c.z), PackedVector2Array([v2(0.108, 0.155), v2(0.0, 0.155)]), 18)
	k.tube("plank", PackedVector3Array([Vector3(6.78, 0.16, -5.33), Vector3(6.94, 0.44, -5.22)]), 0.011, 5, true)
	for i in 9:      # what dripped
		k.lathe_at("pt.#e8a812", v2(6.2 + 0.23 * i, -5.0 + 0.5 * sin(i * 2.3)), PackedVector2Array([v2(0.03 + 0.02 * (i % 3), 0.0), v2(0.02 + 0.02 * (i % 3), 0.003), v2(0.0, 0.003)]), 9)
	# on the south side the second rank's chests as they are: sand, and one layer over it
	for i in 3:
		var c := Vector3(6.3 + 1.15 * i, 0.0, 5.2 - 0.62 * i)
		k.bx("plank", c.x, 0.0, c.z - 0.35, c.x + 0.95, 0.52, c.z + 0.30, 0.01, "bs")
		if i != 1:
			k.bx("plank", c.x, 0.0, c.z + 0.28, c.x + 0.95, 0.52, c.z + 0.30, 0.0, "b")
		k.bx("sd.#d9c48e", c.x + 0.03, 0.02, c.z - 0.32, c.x + 0.92, 0.47, c.z + 0.26, 0.0)
		k.bx("hoard", c.x + 0.03, 0.47, c.z - 0.32, c.x + 0.92, 0.50, c.z + 0.26, 0.0)
		k.sol_box(c.x, 0.0, c.z - 0.35, c.x + 0.95, 0.52, c.z + 0.30)
	k.lathe_at("sd.#d9c48e", v2(7.92, 5.02), PackedVector2Array([v2(0.62, 0.0), v2(0.34, 0.13), v2(0.10, 0.24), v2(0.0, 0.25)]), 24)      # (one of them has come open)
	for q2: Array in [[9.3, 4.9, 0], [9.5, 4.3, 1], [9.1, 5.4, 2]]:
		k.put(Shed.sack(k, q2[2]), Transform3D(Basis(Vector3.UP, float(q2[1])), Vector3(q2[0], 0, q2[1])))
	z.omni(Vector3(6.9, 1.9, -4.9), WARM, 0.55, 5.0, {"gi": 1.0, "fog": 0.4, "flick": 1.0})
	z.omni(Vector3(7.6, 1.9, 5.3), WARM, 0.40, 5.0, {"gi": 1.0, "fog": 0.4, "flick": 1.0})
	for p: Vector3 in [Vector3(6.9, 1.62, -5.86), Vector3(7.6, 1.62, 5.86)]:
		k.put(Parts.arm_lamp(k, "g.oil", "iron"), Transform3D(Basis(Vector3.UP, 0.0 if p.z < 0.0 else PI), Vector3(p.x, p.y, p.z + (-0.13 if p.z < 0.0 else 0.13))))
	z.thing({"id": "strong.paint", "p": Vector3(6.9, 0.5, -5.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "strong.sand", "p": Vector3(7.8, 0.6, 5.0), "kind": "look", "reach": 2.6})


## the strongroom's door: a coin of stone, nearly as high as two people, that rolls aside into the wall
static func _stone(z: Node3D, k: Cd) -> void:
	var R := 1.40
	# the slot it runs in, and what one sees of it
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(-1.29, 0, 0)))
	k.skin("cu.gy", -1.9, 3.9, 0.0, 3.05, [Cd.outline("flat", 1.10, 2.2)], 0.0, {})
	k.pop()
	k.quad("cu.sl", Vector3(-1.75, 0.003, -1.9), Vector3(-1.27, 0.003, -1.9), Vector3(-1.27, 0.003, 3.9), Vector3(-1.75, 0.003, 3.9), Vector3.UP)
	k.quad("cu.gy", Vector3(-1.75, 3.05, -1.9), Vector3(-1.27, 3.05, -1.9), Vector3(-1.27, 3.05, 3.9), Vector3(-1.75, 3.05, 3.9), Vector3.DOWN)
	k.quad("cu.gy", Vector3(-1.75, 0.0, -1.7), Vector3(-1.27, 0.0, -1.7), Vector3(-1.27, 3.05, -1.7), Vector3(-1.75, 3.05, -1.7), Vector3.BACK)
	for w: Array in [[-1.9, -0.55], [0.55, 3.9]]:
		k.sol_box(-1.29, 0.0, w[0], -0.4, 3.0, w[1])
	k.sol_box(-1.29, 2.2, -0.6, -0.4, 3.0, 0.6)
	var m := Cd.new()
	coin(m, "coin.s", "coin.s", "coin.sm", R, 0.34, 96)
	var base := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-1.52, R, 0.0))      # (its face looks into the hall)
	var disc: Node3D = z.mover("StoneCoin", m, base)
	var b := Cd.new()
	b.sol_box(-0.17, -R, -1.05, 0.17, R * 0.75, 1.05)
	var block: Node3D = z.mover("StoneCoinSolid", b, Transform3D(Basis.IDENTITY, Vector3(-1.52, R, 0.0)), true)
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
