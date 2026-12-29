extends RefCounted
## THE COURT MINT AND THE TREASURER'S ROOM (2026-12-24; made new on the 25th), the rest of cd_z_mint.gd. The mint: a screw press as high as two people, on its beam
## two balls of lead and a rope for each of four; before it a pit, in which sits whoever lays the blanks, his face at the height of the die. The strips the coins have
## been cut out of hang across the room, and the one furnace that is lit shines through their holes. The Treasurer's room is papered, ceiling and all, with an earlier
## Sultan's paper money; the bed has iron doors that are bolted from inside; on the shelves lies one of everything that ever was enough.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Old := preload("res://citadel/cd_old.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.75, 0.48)
const DAY := Color(0.93, 0.97, 1.0)
const STONE := "old.d"
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl", "ceramic": "cu.#54504a", "reed": "plait"}      # the catalogue's pieces, as they are here
const HEARTHS := [Vector2(13.4, 9.6), Vector2(17.8, 9.6)]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the mint
static func press(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.04, "fe"]], "rev": "brk.s", "deep": 0.5, "open": true, "sill": STONE}
	var east: Array = []
	for x: float in [-2.475, 2.125]:
		east.append(pane.merged({"x": x, "y": 2.4, "w": 1.1, "h": 1.7, "lamp": [DAY, 3.2, 13.0, 0.8]}))
	var north: Array = []
	for x: float in [3.5, 8.1]:
		north.append(pane.merged({"x": x, "y": 2.4, "w": 1.1, "h": 1.7, "lamp": [DAY, 3.2, 13.0, 0.8]}))
	var r := Rooms.dress(z, "mint.press", {"floor": {"key": "flag.d", "border": [[0.45, STONE]], "wells": [Cd.rect2(3.65, 12.2, 4.75, 13.4)]}, "bands": [[0.0, 2.32, "brk.s"], [2.32, 2.42, STONE, 0.03], [2.42, 99.0, "mint.s"]],
		"door": {"o": {"head": "trap", "orders": [[0.22, -0.05, STONE]], "rev": STONE, "sill": STONE}},
		"ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.57, "board": "smok.w", "h": 0.40, "w": 0.28}}, {"win": {1: east, 0: north}})
	for j in 2:
		_furnace(z, k, HEARTHS[j], j == 0)
	_lace(z, k)
	_screw(z, k)
	_pit(z, k)
	_work(z, k, r)
	for q: float in [10.5, 15.1]:      # two lamps by the door, on shelves
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0, 1.62, q)))
		k.bx("fe", -0.07, -0.030, 0.0, 0.07, -0.018, 0.14, 0.002)
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(0, -0.018, 0.075)))
		k.put(Parts.soot(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.08, 0.004)))
		k.pop()
		z.omni(Vector3(0.45, 1.86, q), TALLOW, 1.5, 8.5, {"gi": 1.0, "fog": 0.4, "flick": 0.2})
	z.probe(Vector3(11.0, 2.8, 12.8), Vector3(22.2, 6.0, 10.6), {"interior": true, "box": true, "off": Vector3(-1.5, -0.8, 0)})


## a furnace: a drum of brick bound with iron, its crucible, a hood of sheet iron; it is fed from the south by an arched mouth. (Of the two one burns: there has
## not been gold for both since the Dome was begun)
static func _furnace(z: Node3D, k: Cd, c: Vector2, lit: bool) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	var ap := 0.92      # (eight-sided; the mouth is in the south side)
	var oct := Cd.ring(8, ap / cos(PI / 8.0), Vector2.ZERO, PI / 8.0)
	k.prism(STONE, Cd.ring(8, (ap + 0.12) / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 0.0, 0.14, {"ch": 0.015, "bot": false})
	var hw := ap * tan(PI / 8.0)
	for i in 8:
		var a := oct[i]
		var b := oct[(i + 1) % 8]
		var south := absf((a.y + b.y) * 0.5 - ap) < 0.01
		k.push(Cd.wall_frame(a, b, (a + b) * 3.0, 0.14))
		k.skin("brk.s", 0.0, hw * 2.0, 0.0, 0.98, [Cd.moved(Cd.outline("round", 0.40, 0.46, 8), v2(hw, 0.12))] if south else [], 0.0, {})
		k.pop()
	k.band(STONE, Cd.ring(8, (ap + 0.05) / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), Cd.ring(8, 0.56 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 1.20, true)
	k.taper(STONE, oct, 1.12, Cd.ring(8, (ap + 0.05) / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 1.20, {"bot": false, "top": false})
	for y: float in [0.36, 0.92]:
		if y > 0.5:
			k.taper("fe", Cd.ring(8, (ap + 0.012) / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), y, Cd.ring(8, (ap + 0.012) / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), y + 0.06, {})
	k.lathe("ash" if not lit else "kit.v", PackedVector2Array([v2(0.62, 1.20), v2(0.56, 0.90), v2(0.0, 0.88)]), 24)
	k.lathe("mill", PackedVector2Array([v2(0.17, 0.86), v2(0.27, 0.98), v2(0.31, 1.32), v2(0.29, 1.335), v2(0.265, 1.32), v2(0.24, 1.10)]), 22)      # the crucible
	k.lathe("g.melt" if lit else "bron.d", PackedVector2Array([v2(0.262, 1.25), v2(0.0, 1.255)]), 22)
	# the mouth
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.26, ap)))
	var arch := Cd.outline("round", 0.40, 0.46, 8)
	k.rule("brk.s", Cd.up3(arch, 0.0), Cd.up3(arch, -0.34), 1.0)
	k.quad("brk.s", Vector3(-0.2, 0.0, 0.0), Vector3(0.2, 0.0, 0.0), Vector3(0.2, 0.0, -0.36), Vector3(-0.2, 0.0, -0.36), Vector3.UP)
	k.quad("pt.#0c0907", Vector3(-0.24, 0.0, -0.33), Vector3(0.24, 0.0, -0.33), Vector3(0.24, 0.5, -0.33), Vector3(-0.24, 0.5, -0.33), Vector3.BACK)
	k.mould("fe", arch, Cd.prof_flat(0.0, 0.05, 0.02, 0.004), false)
	if lit:
		k.lathe_at("g.ember", v2(0.0, -0.16), PackedVector2Array([v2(0.17, 0.004), v2(0.10, 0.05), v2(0.0, 0.065)]), 14)
		k.put(_flames(k, 0.34, 0.36), Transform3D(Basis.IDENTITY, Vector3(0, 0.03, -0.17)))
	else:
		k.lathe_at("ash", v2(0.0, -0.10), PackedVector2Array([v2(0.19, 0.004), v2(0.10, 0.04), v2(0.0, 0.05)]), 14)
	k.pop()
	if lit:
		k.put(_flames(k, 1.0, 0.78), Transform3D(Basis.IDENTITY, Vector3(0, 0.98, 0.0)))
	# the hood, hung from the roof
	k.lathe("fe.w", PackedVector2Array([v2(1.16, 2.50), v2(1.20, 2.51), v2(1.20, 2.60), v2(1.14, 2.64), v2(0.44, 4.40), v2(0.44, 6.05)]), 24)
	k.lathe("pt.#0c0a08", PackedVector2Array([v2(0.42, 6.0), v2(0.42, 4.38), v2(1.16, 2.50)]), 24)
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		k.tube("fe", PackedVector3Array([Vector3(cos(a) * 1.12, 2.62, sin(a) * 1.12), Vector3(cos(a) * 1.0, 5.75, sin(a) * 1.0)]), 0.014, 5)
	k.sol_cyl(Vector3.ZERO, 1.02, 1.3)
	k.pop()
	if lit:      # how near one may come: a line for the new people, and further back, broad with use, the one for the old
		for q: Array in [[1.62, 0.016, 0.80, "bron"], [2.10, 0.042, 0.92, "fe.b"]]:
			var arc := PackedVector2Array()
			for e: float in [-1.0, 1.0]:
				for i in 23:
					var a := PI * 0.5 + e * float(q[2]) * (1.0 - 2.0 * i / 22.0)
					arc.append(c + Vector2(cos(a), sin(a)) * (float(q[0]) + e * float(q[1])))
			for i in 22:
				k.flat(q[3], PackedVector2Array([arc[i], arc[i + 1], arc[44 - i], arc[45 - i]]), 0.0035, true)
	else:            # under the hood of the other, stuck to the iron, a nest of clay and straw; and what falls from a nest
		var at := Vector3(c.x + 0.26, 2.80, c.y - 0.99)
		var bird := RandomNumberGenerator.new()
		bird.seed = 11
		for i in 7:
			var n := 5 + i * 2
			for j in n:
				var a := PI * (j + 0.5 * (i % 2)) / n
				var rr := 0.030 + 0.058 * sin(PI * 0.5 * i / 6.0)
				k.ball("ad.#7d6a52", at + Vector3(cos(a) * rr * 1.15, 0.017 * i, sin(a) * rr), bird.randf_range(0.011, 0.016), 6, 0.85)
		for i in 13:
			var a := bird.randf_range(0.2, PI - 0.2)
			var s0 := at + Vector3(cos(a) * 0.09, bird.randf_range(0.02, 0.10), sin(a) * 0.078)
			k.tube("straw", PackedVector3Array([s0, s0 + Vector3(cos(a) * 0.03 + bird.randf_range(-0.03, 0.03), -bird.randf_range(0.02, 0.10), sin(a) * 0.03)]), 0.0011, 4)
		for q: Array in [[0.05, 0.0, 0.020], [-0.06, 0.03, 0.013], [0.11, 0.05, 0.009], [0.0, 0.09, 0.008]]:
			k.flat("mu.#c9c3b2", Cd.moved(Cd.ring(9, q[2]), Vector2(at.x + float(q[0]), c.y - 0.80 + float(q[1]) * 0.6)), 1.2035, true)
	if lit:
		z.omni(Vector3(c.x, 1.74, c.y), FIRE, 6.0, 15.0, {"flick": 0.8, "gi": 1.4, "fog": 1.0, "shadow": true, "cube": true, "size": 0.05, "att": 1.0, "name": "Fire"})
		z.omni(Vector3(c.x, 0.55, c.y + 1.35), FIRE, 0.8, 4.5, {"flick": 0.8, "gi": 0.6, "fog": 0.3, "name": "Stoke"})
	z.thing({"id": "press.furnace.%d" % (1 if lit else 2), "p": Vector3(c.x, 1.2, c.y + 0.9), "kind": "look", "reach": 3.0})
	if lit:
		z.hears("fire", Vector3(c.x, 0.7, c.y + 0.5), 56.0, {"here": true, "pitch": 0.58})


## a fire's card (cd_fire.gdshader turns it to whoever looks): its foot is v 0
static func _flames(k: Cd, W: float, H: float) -> String:
	var nm := "mintfire_%d_%d" % [int(W * 100), int(H * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 160.0)
		p.piece_of("fire", Vector3(-W * 0.5, 0, 0), Vector3(W * 0.5, 0, 0), Vector3(W * 0.5, H, 0), Vector3(-W * 0.5, H, 0), Rect2(0, 0, 1, 1))
		var b: Variant = p.buf("fire")
		for i in b.u.size():
			b.u[i] = v2((b.v[i].x + W * 0.5) / W, b.v[i].y / H)
	return nm


## what is left of a strip when its coins have been bitten out of it: gold with holes in it, hung up until it is melted again
static func _strip(k: Cd, long: float) -> String:
	var nm := "scissel_%d" % roundi(long * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var w := 0.062
	var step := 0.112
	var R := 0.0475
	var n := roundi(long / step)
	for s in 2:
		var b := p.buf("goldn")
		var N := Vector3.BACK if s == 0 else Vector3.FORWARD
		for i in n:
			var c := v2(0.0, -step * (i + 0.5))
			var base := b.v.size()
			for m in 17:
				var a := TAU * m / 16.0
				var d := v2(cos(a), sin(a))
				var q := minf(w / maxf(absf(d.x), 1e-5), step * 0.5 / maxf(absf(d.y), 1e-5))
				for e: float in [q, R]:
					var at := c + d * e
					b.v.append(Vector3(at.x, at.y, 0.0012 * (1.0 if s == 0 else -1.0)))
					b.n.append(N)
					b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0 if s == 0 else -1.0]))
					b.u.append(at)
			for m in 16:
				var o := base + m * 2
				if s == 0:
					b.i.append_array(PackedInt32Array([o, o + 1, o + 3, o, o + 3, o + 2]))
				else:
					b.i.append_array(PackedInt32Array([o, o + 3, o + 1, o, o + 2, o + 3]))
	return nm


static func _lace(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var long: Array = [2.576, 2.24, 2.80, 3.136]
	# one curtain across the room, between the fire and the press; one along the south wall
	for q: Array in [[Vector3(10.55, 5.30, 8.2), Vector3(10.55, 5.30, 17.0), 0.150, 0.0], [Vector3(11.6, 5.30, 16.9), Vector3(21.0, 5.30, 16.9), 0.155, PI * 0.5]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var L := a.distance_to(b)
		k.tube("fe", PackedVector3Array([a, b]), 0.022, 8, true)
		for t: float in [0.06, 0.36, 0.66, 0.96]:
			var p := a.lerp(b, t)
			k.tube("fe", PackedVector3Array([p, Vector3(p.x, 5.9, p.z)]), 0.012, 5)
		var n := floori(L / float(q[2]))
		for i in n:
			var u := (i + 0.5) / n
			if sin(u * 21.0 + float(q[3])) > 0.62:      # (gaps one goes through, and sees the wall by)
				continue
			var p := a.lerp(b, u)
			var f := Transform3D(Basis(Vector3.UP, (PI * 0.5 if float(q[3]) == 0.0 else 0.0) + rng.randf_range(-0.22, 0.22)), p - Vector3(0, 0.03, 0))
			k.put(_strip(k, long[rng.randi_range(0, 3)]), f)
	z.thing({"id": "press.lace", "p": Vector3(10.55, 3.2, 12.4), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the press
## where it stands: x along its front, to the right of whoever comes in by the door; +z toward the door
const PRESS := Vector3(5.9, 0, 12.8)
const GAP := 0.105                       # how far the die comes down

static func _screw(z: Node3D, k: Cd) -> void:
	var F := Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), PRESS)
	k.push(F)
	k.prism(STONE, Cd.rect2(-1.62, -0.80, 1.62, 0.80), 0.0, 0.16, {"ch": 0.02, "bot": false})
	k.sol_box(-1.62, 0.0, -0.80, 1.62, 0.16, 0.80)
	k.sol_box(-1.36, 0.0, -0.48, 1.36, 3.35, 0.48)
	for s: float in [-1.0, 1.0]:      # two cheeks of stone, held to the oak above them by bolts as long as they are
		var a := minf(s * 0.74, s * 1.34)
		var b := maxf(s * 0.74, s * 1.34)
		k.prism(STONE, Cd.rect2(a, -0.46, b, 0.46), 0.16, 2.70, {"ch": 0.03, "bot": false, "top": false})
		for y: float in [0.60, 1.50, 2.44]:
			k.bx("fe", a - 0.012, y - 0.035, -0.472, b + 0.012, y + 0.035, 0.472, 0.004)
		for e: float in [-1.0, 1.0]:
			k.tube("fe", PackedVector3Array([Vector3(s * 1.04, 0.16, e * 0.51), Vector3(s * 1.04, 3.40, e * 0.51)]), 0.021, 8, true)
			k.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.04, 0.0, e * 0.51)))
			k.lathe("fe", PackedVector2Array([v2(0.05, 3.335), v2(0.05, 3.375), v2(0.0, 3.375)]), 6)
			k.pop()
	k.bx("oak", -1.62, 2.70, -0.44, 1.62, 3.30, 0.44, 0.03)
	for x: float in [-1.04, -0.44, 0.44, 1.04]:
		k.bx("fe", x - 0.05, 2.685, -0.455, x + 0.05, 3.315, 0.455, 0.004)
	k.lathe("bron", PackedVector2Array([v2(0.13, 2.60), v2(0.26, 2.60), v2(0.285, 2.63), v2(0.285, 2.70)]), 28)      # the nut, through the oak
	k.lathe("bron", PackedVector2Array([v2(0.285, 3.30), v2(0.285, 3.36), v2(0.24, 3.39), v2(0.125, 3.39)]), 28)
	for y: float in [1.00, 1.76]:      # the irons between which the ram goes
		for e: float in [-1.0, 1.0]:
			k.bx("fe", -0.74, y - 0.045, e * 0.17 - 0.032, 0.74, y + 0.045, e * 0.17 + 0.032, 0.006)
			k.bx("fe", e * 0.17 - 0.032, y - 0.044, -0.14, e * 0.17 + 0.032, y + 0.044, 0.14, 0.0)
	# the bed, and on it the lower die with the last coin
	k.prism(STONE, Cd.rect2(-0.36, -0.36, 0.36, 0.36), 0.16, 0.40, {"ch": 0.02, "bot": false})
	k.bx("fe", -0.21, 0.40, -0.21, 0.21, 0.47, 0.21, 0.01, "b")
	k.lathe("fe.b", PackedVector2Array([v2(0.082, 0.47), v2(0.066, 0.49), v2(0.056, 0.545), v2(0.0, 0.545)]), 20)
	k.lathe("goldn", PackedVector2Array([v2(0.0155, 0.545), v2(0.0155, 0.548), v2(0.0, 0.548)]), 14)
	k.pop()
	var m := Cd.new()
	m.bx("fe", -0.13, 0.82, -0.13, 0.13, 2.30, 0.13, 0.012)
	m.lathe("bron", PackedVector2Array([v2(0.0, 2.29), v2(0.17, 2.30), v2(0.18, 2.36), v2(0.15, 2.42), v2(0.10, 2.43)]), 22)
	m.lathe("fe.b", PackedVector2Array([v2(0.0, 0.655), v2(0.050, 0.655), v2(0.056, 0.70), v2(0.092, 0.72), v2(0.098, 0.79), v2(0.125, 0.83)]), 20)
	var ram: Node3D = z.mover("Ram", m, F)
	# the beam: a ball of lead at each end, ropes for four
	var b := Cd.new()
	b.lathe("fe.b", _thread(2.41, 3.70, 0.12), 20)
	b.bx("fe", -2.62, 3.69, -0.055, 2.62, 3.81, 0.055, 0.015)
	b.lathe("fe", PackedVector2Array([v2(0.19, 3.66), v2(0.205, 3.68), v2(0.205, 3.82), v2(0.15, 3.86), v2(0.055, 3.89), v2(0.05, 3.94), v2(0.0, 3.955)]), 20)
	for s: float in [-1.0, 1.0]:
		b.ball("pipe", Vector3(s * 2.60, 3.75, 0), 0.27, 28)
		b.lathe_at("fe", v2(s * 2.60, 0.0), PackedVector2Array([v2(0.0, 3.46), v2(0.05, 3.47), v2(0.06, 3.50)]), 10)
		for e: float in [-1.0, 1.0]:
			b.tube("rope", PackedVector3Array([Vector3(s * 2.30, 3.70, e * 0.05), Vector3(s * 2.36, 2.9, e * 0.22), Vector3(s * 2.40, 1.58, e * 0.34)]), 0.014, 6)
			b.tube("wd.#8a7f6b", PackedVector3Array([Vector3(s * 2.40 - 0.13, 1.56, e * 0.34), Vector3(s * 2.40 + 0.13, 1.56, e * 0.34)]), 0.016, 6, true)
	z.wants.append_array(["pipe", "fe", "fe.b", "bron", "rope", "wd.#8a7f6b"])
	var rest := F * Transform3D(Basis(Vector3.UP, 0.42), Vector3.ZERO)
	var beam: Node3D = z.mover("Beam", b, rest)
	var st := {"t": -1.0}
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		var t0 := float(st["t"])
		var t := t0 + dt
		st["t"] = t if t < 4.2 else -1.0
		var turn := -2.2 * pow(clampf(t, 0.0, 1.0), 2.2) if t < 1.0 else -2.2 + 2.2 * smoothstep(1.35, 4.1, t)
		var down := Vector3(0, GAP * turn / 2.2, 0)      # (one screw moves both)
		beam.transform = rest * Transform3D(Basis(Vector3.UP, turn), down)
		ram.transform = F * Transform3D(Basis.IDENTITY, down)
		if t0 < 1.0 and t >= 1.0 and z.host != null:
			z.host.call("sound", "door", F * Vector3(0, 0.6, 0.3), 1.0))
	z.use(F * Vector3(-1.9, 1.35, 1.0), "Swing the beam", func() -> bool:
		if float(st["t"]) < 0.0:
			st["t"] = 0.0
		return true, {"reach": 3.0})
	z.thing({"id": "press.screw", "p": F * Vector3(0, 2.0, 0.5), "kind": "look", "reach": 4.4})
	z.thing({"id": "press.beam", "p": F * Vector3(-2.3, 1.6, 0.6), "kind": "use", "reach": 3.0, "act": "Swing the beam"})


## before it the pit, a board to sit on, and to either hand a dish: blanks, coins
static func _pit(z: Node3D, k: Cd) -> void:
	const X0 := 3.65
	const X1 := 4.75
	const Z0 := 12.2
	const Z1 := 13.4
	const DEEP := 0.86
	for q: Array in [[v2(X0, Z0), v2(X1, Z0)], [v2(X1, Z0), v2(X1, Z1)], [v2(X1, Z1), v2(X0, Z1)], [v2(X0, Z1), v2(X0, Z0)]]:
		var L := (q[0] as Vector2).distance_to(q[1])
		k.push(Cd.wall_frame(q[0], q[1], v2((X0 + X1) * 0.5, (Z0 + Z1) * 0.5), -DEEP))
		k.quad("brk.s", Vector3(0, 0, 0), Vector3(L, 0, 0), Vector3(L, DEEP - 0.06, 0), Vector3(0, DEEP - 0.06, 0), Vector3.BACK)
		k.pop()
	k.band(STONE, Cd.rect2(X0 - 0.10, Z0 - 0.10, X1 + 0.10, Z1 + 0.10), Cd.rect2(X0 + 0.03, Z0 + 0.03, X1 - 0.03, Z1 - 0.03), 0.004, true)
	var rim := Cd.rect2(X0 + 0.03, Z0 + 0.03, X1 - 0.03, Z1 - 0.03)
	for j in 4:
		var a := rim[j]
		var b := rim[(j + 1) % 4]
		var n := v2((X0 + X1) * 0.5, (Z0 + Z1) * 0.5) - (a + b) * 0.5
		k.quad(STONE, Vector3(a.x, -0.07, a.y), Vector3(b.x, -0.07, b.y), Vector3(b.x, 0.004, b.y), Vector3(a.x, 0.004, a.y), Vector3(n.x, 0, n.y).normalized())
	k.flat(STONE, Cd.rect2(X0, Z0, X1, Z1), -DEEP, true)
	k.bx("wd.#6b6152", X0, -0.47, Z0 + 0.05, X0 + 0.38, -0.425, Z1 - 0.05, 0.005)
	k.put(Bath.pad(k, "mu.#7d7362", 0.42, 0.34, 0.05), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X0 + 0.20, -0.425, 12.78)))
	k.bx(STONE, X1 - 0.34, -DEEP, Z1 - 0.40, X1, -0.44, Z1, 0.01)      # (a step out)
	# a rail on three sides
	for p: Vector2 in [v2(3.50, 12.05), v2(3.50, 13.55), v2(4.86, 12.05), v2(4.86, 13.55)]:
		k.tube("fe", PackedVector3Array([Vector3(p.x, 0.0, p.y), Vector3(p.x, 1.0, p.y)]), 0.017, 7, true)
	for y: float in [0.52, 0.985]:
		k.tube("fe", PackedVector3Array([Vector3(4.86, y, 12.05), Vector3(3.50, y, 12.05), Vector3(3.50, y, 13.55), Vector3(4.86, y, 13.55)]), 0.013, 6)
	for q: Array in [[3.46, 12.0, 3.54, 13.6], [3.46, 12.0, 4.9, 12.1], [3.46, 13.5, 4.9, 13.6], [4.8, 12.05, 5.1, 13.55]]:
		k.sol_box(q[0], -0.2, q[1], q[2], 1.05, q[3])
	k.sol_box(X0 - 0.1, -1.1, Z0 - 0.1, X1 + 0.1, -DEEP, Z1 + 0.1)
	# an apron over the rail
	var apron: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		var y := 1.002 - absf(t - 0.42) * 0.86
		for j in 7:
			var u := j / 6.0
			row.append(Vector3(3.50 + (0.016 if t > 0.42 else -0.016) * (1.0 + 0.5 * sin(u * 9.0) * absf(t - 0.42)), y, 12.98 + 0.44 * u + 0.02 * sin(t * 5.0)))
		apron.append(row)
	k.sheet("le.#2f2119", apron, false, 1.0, true)
	for q: Array in [[12.50, "bron.d", 7], [13.10, "goldn", 5]]:      # what goes in, and what has come out
		k.push(Transform3D(Basis.IDENTITY, Vector3(5.0, 0.0, q[0])))
		k.lathe("fe", PackedVector2Array([v2(0.0, 0.004), v2(0.10, 0.006), v2(0.135, 0.035), v2(0.128, 0.037), v2(0.09, 0.014), v2(0.0, 0.012)]), 20)
		k.put(_change(k, q[1], q[2]), Transform3D(Basis.IDENTITY, Vector3(0, 0.012, 0)))
		k.pop()
	k.put(Bath.stem(k, 1.30), Transform3D(Basis.IDENTITY, Vector3(4.95, 0.0, 11.72)))
	z.omni(Vector3(4.80, 1.46, 11.82), TALLOW, 1.6, 7.5, {"gi": 1.0, "fog": 0.4, "flick": 0.2})
	z.thing({"id": "press.pit", "p": Vector3(4.1, 0.2, 12.8), "kind": "look", "reach": 3.0})
	z.thing({"id": "press.coin", "p": Vector3(5.0, 0.1, 13.10), "kind": "take", "reach": 2.2})


## a heap of coins as large as coins are
static func _change(k: Cd, key: String, seed_: int) -> String:
	var nm := "change_%s_%d" % [key.replace(".", "_"), seed_]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 20.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	for i in 54:
		var d := 0.088 * sqrt(rng.randf())
		var a := rng.randf() * TAU
		var y := (0.088 - d) * 0.40 * rng.randf()
		p.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.4, 0.4)), Vector3(cos(a) * d, 0.004 + y, sin(a) * d)))
		p.lathe(key, PackedVector2Array([v2(0.0155, 0.0), v2(0.0155, 0.0028), v2(0.0, 0.0028)]), 12)
		p.pop()
	return nm


static func _thread(y0: float, y1: float, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := roundi((y1 - y0) / 0.05)
	for i in n:
		out.append(v2(r - 0.018, y0 + 0.05 * i))
		out.append(v2(r, y0 + 0.05 * i + 0.025))
	return out


## the rest of it, from the furnaces to the door: strips cooling, blanks, scales
static func _work(z: Node3D, k: Cd, r: Dictionary) -> void:
	# strips as they come from the moulds, on a slab
	k.bx(STONE, 14.2, 0.0, 13.6, 17.6, 0.80, 14.7, 0.02)
	k.sol_box(14.2, 0.0, 13.6, 17.6, 0.84, 14.64)
	k.bx("fe", 14.14, 0.80, 13.54, 17.66, 0.84, 14.76, 0.01)
	for i in 13:
		var x := 14.42 + 0.245 * i
		k.bx("g.cool" if i < 2 else "goldn", x - 0.055, 0.845, 13.70, x + 0.055, 0.857, 14.60, 0.0, "b")
	z.omni(Vector3(14.6, 1.1, 14.15), FIRE, 0.35, 2.4, {"gi": 0.4, "fog": 0.2})
	# bars, as they arrive
	for i in 4:
		for j in 7 if i % 2 == 0 else 2:
			k.push(Transform3D(Basis.IDENTITY if i % 2 == 0 else Basis(Vector3.UP, PI * 0.5), Vector3(20.75 + 0.099 * j, 0.0515 * i, 13.2) if i % 2 == 0 else Vector3(21.05, 0.0515 * i, 13.12 + 0.16 * j)))
			k.taper("goldm", Cd.rect2(-0.044, -0.18, 0.044, 0.18), 0.0, Cd.rect2(-0.035, -0.172, 0.035, 0.172), 0.05, {})
			k.pop()
	k.sol_box(20.65, 0.0, 12.95, 21.5, 0.25, 13.45)
	Rooms.furnish(z, r, [["xanadu_assay_charcoal_bin", 10.3, -4.2, -90.0], ["xanadu_assay_crucible_shelf", 10.6, -0.35, -90.0], ["xanadu_assay_cupel_mould_bench", 10.5, 4.0, -90.0], ["xanadu_assay_bone_ash_bin", 9.2, 4.6, 180.0],
		["xanadu_mint_blank_sorting_table", -2.6, 4.2, 180.0], ["xanadu_common_stool", -2.6, 3.2, 0.0], ["xanadu_common_press", 1.6, 1.3, 90.0], ["xanadu_trade_anvil", 0.6, -2.0, 30.0], ["xanadu_mint_die_chest", -10.4, -3.9, 90.0],
		["xanadu_works_weigh_scale", -9.9, 4.3, 90.0], ["xanadu_common_tool_rack", -4.4, -4.85, 0.0], ["xanadu_common_stool", -8.3, 1.95, 40.0], ["xanadu_common_tool_rack", -0.6, -4.85, 0.0]], PALE)
	for q: Array in [[2.3, 17.1, 0, 0.3], [2.9, 17.4, 1, 1.4], [2.25, 17.6, 2, 2.2]]:
		k.put(Shed.sack(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.26, 0.7)
	for i in 14:      # what was dropped, and shines
		var a := i * 2.399
		var c := v2(9.0 + 5.2 * cos(a) * sqrt((i + 0.5) / 14.0), 14.4 + 2.4 * sin(a) * sqrt((i + 0.5) / 14.0))
		if c.x < 8.0 or c.x > 9.6 or c.y < 11.0:
			k.lathe_at("goldn", c, PackedVector2Array([v2(0.0155, 0.001), v2(0.0150, 0.004), v2(0.0, 0.004)]), 10)
	# the broom: the floor is swept for its gold each evening, and burnt for it once a year
	k.tube("wd.#8a7f6b", PackedVector3Array([Vector3(21.7, 0.35, 16.2), Vector3(21.92, 1.75, 16.35)]), 0.016, 6, true)
	k.push(Transform3D(Basis(Vector3.BACK, -0.15), Vector3(21.66, 0.0, 16.18)))
	k.lathe("straw", PackedVector2Array([v2(0.15, 0.0), v2(0.10, 0.22), v2(0.03, 0.40), v2(0.0, 0.41)]), 12)
	k.pop()
	z.thing({"id": "press.strips", "p": Vector3(15.8, 1.0, 14.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "press.bars", "p": Vector3(21.0, 0.3, 13.2), "kind": "use", "reach": 2.4})
	z.thing({"id": "press.broom", "p": Vector3(21.8, 0.9, 16.2), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the Treasurer's room
const PAPER := "pi.money"

## one papered room without a corner to it overhead: the walls lean in above the windows, and go on as the ceiling
const COVE := [3.95, 1.05, 2.45]            # where the walls begin to lean over; how much higher the middle is; how far in from the wall it is level
const PEEP := Vector2(0.17, 0.34)           # the corner of the pane by the desk that has been torn out, from the middle of the sill

static func office(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.04, "wal.o"]], "rev": "pi.money.0", "deep": 0.5, "open": true, "sill": "wal.o"}
	var win := {}
	for q: Array in [[3, [4.2, 0.4, -3.4]], [1, [-4.2, -0.4, 3.4]], [0, [-6.6, -2.2, 2.2, 6.6]]]:
		var l: Array = []
		for x: float in q[1]:
			l.append(pane.merged({"x": x, "y": 2.1, "w": 1.1, "h": 1.7, "lamp": [Color(1.0, 0.92, 0.87), 4.6 if int(q[0]) == 0 else 3.8, 12.0, 0.5]}))
		win[int(q[0])] = l
	# (boards that were painted once, and where he goes to and fro between the door, the desk, the armchair and the bed there is no paint left)
	z.mats.call("like", "boards.mint", "boards", {"coat": "3a4f4e", "wood": "81766a", "broad": 0.19, "longest": 3.4, "wide": 0.58, "worn": 0.27, "along": false, "gi": Color(0.09, 0.10, 0.09)})
	var trod := []
	for q: Array in [[-11.0, -7.2, -12.3, -9.6], [-12.3, -9.6, -15.6, -12.4], [-15.6, -12.4, -17.6, -14.2], [-12.3, -9.6, -12.4, -12.2], [-15.6, -12.4, -11.6, -16.0], [-11.6, -16.0, -11.0, -18.2], [-12.4, -12.2, -9.2, -9.4], [-9.2, -9.4, -4.6, -10.0], [-4.6, -10.0, -4.2, -13.0]]:
		trod.append(Vector4(q[0], q[1], q[2], q[3]))
	var boards: ShaderMaterial = z.mats.mat("boards.mint")
	boards.set_shader_parameter("way", trod)
	boards.set_shader_parameter("ways", trod.size())
	var r := Rooms.dress(z, "mint.office", {"wall_h": float(COVE[0]), "floor": {"key": "boards.mint", "border": [[0.35, "oak"]]}, "bands": [[0.0, 0.16, "oak", 0.025], [0.16, 99.0, "notes"]],
		"door": {"o": {"head": "trap", "orders": [[0.22, -0.05, STONE]], "rev": STONE, "sill": STONE}}}, {"win": win})
	_cove(z, k, r)
	for q: Array in [[3, [4.2, 0.4, -3.4]], [1, [-4.2, -0.4, 3.4]], [0, [-6.6, -2.2, 2.2, 6.6]]]:
		Sets.on(z, r, int(q[0]), func(_L: float) -> void:
			for j in (q[1] as Array).size():
				_pane(k, float(q[1][j]), int(q[0]) * 5 + j, int(q[0]) == 3 and j == 1))
	# the north sun brings two of them down on to the floor
	for x: float in [-8.8, -4.4]:
		z.glass_sun("Issue%d" % int(-x), Transform3D(Basis.IDENTITY, Vector3(x, 2.95, -20.0)), 1.1, 1.7, "gl_notes", 2.6, Vector3(-20.0, 0, -20.0), Vector3(-2.0, 5.0, -7.4), {"k": 0.0, "mean": Color(0.90, 0.46, 0.40), "back_r": 7.0, "spec": 0.0})
	_pink(z, k)
	_box_bed(z, k)
	_shelves(z, k, r)
	# a stone nobody could carry off, which is why it was money
	k.push(Transform3D(Basis(Vector3.BACK, 0.13) * Basis(Vector3.UP, -PI * 0.5), Vector3(-2.47, 1.205, -12.2)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("mill", PackedVector2Array([v2(0.17, -0.11), v2(1.10, -0.10), v2(1.20, -0.04), v2(1.20, 0.04), v2(1.10, 0.10), v2(0.17, 0.11), v2(0.17, -0.11)]), 48)
	k.pop()
	k.tube("wd.#7d725f", PackedVector3Array([Vector3(-0.12, -0.08, 0.85), Vector3(0.10, 0.10, -0.24)]), 0.045, 8, true)
	k.pop()
	k.sol_box(-2.75, 0.0, -13.3, -2.0, 2.3, -11.1)
	# the work: a desk by the west windows, the ledger, a chair of bundled notes
	_desk(z, k)
	Rooms.furnish(z, r, [["xanadu_court_ledger_chest", -8.5, 5.1, 90.0], ["xanadu_common_robe_rack", 4.6, -5.8, 0.0], ["xanadu_court_strongbox", 8.3, 5.4, -90.0]], PALE)
	for q: Array in [[-17.4, -11.5, 0.1], [-9.7, -11.3, 0.4], [-11.4, -10.45, 0.2]]:
		_bundle(k, Vector3(q[0], 0.0, q[1]), q[2], 0.46)
	_armchair(k, Transform3D(Basis(Vector3.UP, 2.15), Vector3(-12.75, 0.0, -12.9)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 7:      # ... and a wall of it along the west, which nobody has found another use for
		for h in [2, 2, 3, 2, 3, 2, 1][i]:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.05, 0.05)), Vector3(-19.74, 0.426 * h, -12.85 + 0.49 * i)))
			_block(k, 0.46, i * 3 + h)
			k.pop()
	k.sol_box(-20.0, 0.0, -13.1, -19.5, 0.9, -9.7)
	k.put(Parts.rug(k, "kl.brown", 2.6, 3.4, "wo.#3b352f", ""), Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.006, -12.0)))
	k.put(Parts.tray_table(k, 0.42, 0.44, "bron"), Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.012, -11.8)))
	k.put(Parts.cup(k, "dish", 0.07), Transform3D(Basis.IDENTITY, Vector3(-11.15, 0.47, -11.75)))
	k.put(Parts.ewer(k, 0.26, "bron"), Transform3D(Basis.IDENTITY, Vector3(-10.85, 0.47, -11.9)))
	for j in [0, 1, 3]:      # they come off the walls when it is damp
		Sets.on(z, r, j, func(L: float) -> void:
			for i in 26:
				var x := (fposmod(i * 0.6180 + 0.13 * j, 1.0) - 0.5) * (L - 0.6)
				var y := 0.62 + 3.9 * fposmod(i * 0.7549 + 0.31 * j, 1.0)
				if y > 1.75 and y < 4.25 and [0, 1, 3].has(j) and _by_window(j, x):
					continue
				var sort := clampi(floori((y - 0.2 + 1.1 * sin(i * 5.1 + j)) / 1.9), 0, 3)
				k.put(_loose(k, sort + 4 * (i % 5)), Transform3D(Basis(Vector3.BACK, 0.10 * sin(i * 3.7)).scaled(Vector3.ONE * float([0.70, 0.86, 1.04, 1.36][sort])), Vector3(x, y, 0.0))))
	for i in 11:      # and from the ceiling: these are the large ones, and none of them has more than one edge off
		var a := i * 2.399 + 0.4
		var d := sqrt((i + 0.5) / 11.0)
		k.put(_loose(k, [11, 15, 19, 10][i % 4]), Transform3D(Basis(Vector3.UP, i * 1.9) * Basis(Vector3.RIGHT, 1.46).scaled(Vector3.ONE * 1.36), Vector3(-11.0 + 6.3 * cos(a) * d, float(COVE[0]) + float(COVE[1]) - 0.004, -13.7 + 3.6 * sin(a) * d)))
	for i in 34:
		var a := i * 2.399
		var d := sqrt((i + 0.5) / 34.0)
		if v2(-11.0 + 7.6 * cos(a) * d, -12.9 + 4.2 * sin(a) * d).distance_to(v2(GAME.x, GAME.z)) < 1.35:
			continue
		k.push(Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(-11.0 + 7.6 * cos(a) * d, 0.012 + 0.0006 * i, -12.9 + 4.2 * sin(a) * d)))
		_note(k, 0.30, i * 5 % 8, i * 3 % 4)
		k.pop()
	_patience(z, k)
	# the lamp: it is the only thing they were ever good for
	var at := Vector3(-11.0, 3.05, -12.2)
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe("gl.money", PackedVector2Array([v2(0.40, -0.45), v2(0.40, 0.45)]), 32)
	k.lathe("gl.money", PackedVector2Array([v2(0.396, -0.45), v2(0.396, 0.45)]), 32, 0.0, TAU, true)      # (and from below one looks into it)
	for y: float in [-0.45, 0.45]:
		k.lathe("wal.o", PackedVector2Array([v2(0.385, y - 0.018), v2(0.415, y - 0.018), v2(0.415, y + 0.018), v2(0.385, y + 0.018), v2(0.385, y - 0.018)]), 32)
	k.tube("fe", PackedVector3Array([Vector3(0, 0.80, 0), Vector3(0, 1.68, 0)]), 0.008, 5)
	for i in 3:
		var a := TAU * i / 3.0
		k.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.40, 0.45, sin(a) * 0.40), Vector3(0, 0.80, 0)]), 0.004, 4)
	k.pop()
	z.omni(at + Vector3(0, -0.1, 0), TALLOW, 2.0, 9.5, {"gi": 1.0, "fog": 0.4, "role": "eve", "by": 0.0, "flick": 0.15, "spec": 0.2})
	z.probe(Vector3(-11.0, 2.4, -13.7), Vector3(18.2, 5.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "office.panes", "p": Vector3(-19.9, 2.6, -13.3), "kind": "look", "reach": 3.4})
	z.thing({"id": "office.wall", "p": Vector3(-7.7, 1.2, -14.6), "kind": "look", "reach": 2.8})
	z.thing({"id": "office.notes", "p": Vector3(-19.7, 1.7, -9.0), "kind": "look", "reach": 4.0})
	z.thing({"id": "office.stone", "p": Vector3(-2.6, 1.3, -12.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "office.seat", "p": Vector3(-12.7, 0.5, -12.6), "kind": "sit", "reach": 2.2})
	z.thing({"id": "office.note", "p": Vector3(-9.5, 0.1, -13.4), "kind": "take", "reach": 2.0})
	z.thing({"id": "office.lamp", "p": at, "kind": "look", "reach": 5.0})


## what leans in over the windows, and closes: four sides that turn over, each from its own wall to the middle of the room, papered on as the walls are (u along the wall, v on from the floor)
static func _cove(z: Node3D, k: Cd, r: Dictionary) -> void:
	var P: PackedVector2Array = r["poly"]
	var b := Rect2(P[0], Vector2.ZERO)
	for p in P:
		b = b.expand(p)
	var c := b.get_center()
	var far := minf(b.size.x, b.size.y) * 0.5
	for j in 4:
		var fr := Cd.wall_frame(P[j], P[(j + 1) % 4], c, 0.0)
		var L := P[j].distance_to(P[(j + 1) % 4])
		var rows: Array = []
		var up := PackedFloat32Array()
		var was := v2(0.0, COVE[0])
		var way := float(COVE[0])
		for i in 20:
			var a := minf(i / 15.0, 1.0) * PI * 0.5
			var q := v2(float(COVE[2]) * (1.0 - cos(a)), float(COVE[0]) + float(COVE[1]) * sin(a))
			if i > 15:
				q.x = lerpf(COVE[2], far, (i - 15) / 4.0)
			way += q.distance_to(was)
			was = q
			var row := PackedVector3Array()
			for e in 19:
				row.append(Vector3(lerpf(q.x, L - q.x, e / 18.0), q.y, q.x))
			rows.append(row)
			up.append(way)
		var buf := k.buf("notes")
		var from := buf.v.size()
		k.push(fr)
		k.sheet("notes", rows, false, 1.0)
		k.pop()
		var home := (k.xf * fr).affine_inverse()
		var o := fr.origin.dot(fr.basis.x)
		for i in range(from, buf.v.size()):
			var p: Vector3 = home * buf.v[i]
			# (how far up the paper: along the cove by its angle, over the level part by the way in)
			var a := acos(clampf(1.0 - p.z / float(COVE[2]), 0.0, 1.0)) / (PI * 0.5) * 15.0
			var s: float = lerpf(up[floori(a)], up[mini(floori(a) + 1, 15)], a - floorf(a)) if p.z < float(COVE[2]) - 1e-3 else up[15] + p.z - float(COVE[2])
			buf.u[i] = v2(o + p.x, -s)
	Rooms.shade_top(z, P, float(COVE[0]) + float(COVE[1]) + 0.4)


## a window with the same paper over its panes: bars, and behind them what the day comes through. In the one by the desk a corner has been torn out
static func _pane(k: Cd, x: float, nr: int, torn: bool) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, 2.1, -0.27)))
	var o := Cd.outline("trap", 1.1, 1.7, 2)
	var holes: Array = []
	if torn:
		holes.append(PackedVector2Array([v2(PEEP.x - 0.155, PEEP.y - 0.115), v2(PEEP.x + 0.150, PEEP.y - 0.115), v2(PEEP.x + 0.152, PEEP.y + 0.10), v2(PEEP.x + 0.095, PEEP.y + 0.075), v2(PEEP.x + 0.04, PEEP.y + 0.012), v2(PEEP.x - 0.03, PEEP.y - 0.010), v2(PEEP.x - 0.10, PEEP.y - 0.065)]))
	for q: PackedVector2Array in Rooms.cut(o, holes):
		k.plate("gl.notes", q, 0.0, {"uo": v2(0.37 * nr, 0.61 * nr)})
	for i in 2:
		k.bx("wal.o", -0.55 / 3.0 + 1.1 / 3.0 * i - 0.014, 0.0, 0.004, -0.55 / 3.0 + 1.1 / 3.0 * i + 0.014, 1.70, 0.034, 0.004, "tbn")
	for y: float in [0.43, 0.86, 1.29]:
		k.bx("wal.o", -0.55, y - 0.014, 0.002, 0.55, y + 0.014, 0.030, 0.004, "ewn")
	k.pop()


## the last issue, which was never given out: a wall of it, bent like a river, from the north wall into the room, and lower the further it comes
static func _pink(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var line := PackedVector2Array()
	for i in 121:
		var t := i / 120.0
		line.append(v2(-5.1 - 2.6 * sin(t * PI * 0.92) + 1.15 * sin(t * PI * 2.0) * (1.0 - 0.3 * t), lerpf(-19.72, -10.75, t)))
	var at := 0.24
	var way := 0.0
	var n := 0
	for i in range(1, line.size()):
		var d := line[i].distance_to(line[i - 1])
		while way + d >= at:
			var p := line[i - 1].lerp(line[i], (at - way) / d)
			var a := (line[i] - line[i - 1]).angle()
			var high: int = [5, 5, 4, 4, 4, 4, 3, 4, 4, 3, 3, 4, 3, 3, 3, 2, 3, 2, 2, 1, 1, 1, 1, 1][mini(n, 23)]
			for h in high:
				if h > 0 and h == high - 1 and n % 5 == 3:
					continue
				var off := 0.235 if h % 2 else 0.0      # (laid as one lays bricks)
				var q := p + v2(cos(a), sin(a)) * off
				k.push(Transform3D(Basis(Vector3.UP, -a + rng.randf_range(-0.05, 0.05)), Vector3(q.x + rng.randf_range(-0.02, 0.02), 0.426 * h, q.y)))
				_block(k, 0.46, 3 if rng.randf() < 0.5 else 7)
				k.pop()
			k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(p.x, 0, p.y)))
			k.sol_box(-0.25, 0.0, -0.21, 0.25, 0.426 * high, 0.21)
			k.pop()
			at += 0.485
			n += 1
		way += d
	for q: Array in [[-6.9, -9.95, 0.5, 3], [-5.0, -10.3, 1.2, 7], [-8.35, -11.7, 2.2, 3]]:      # (and some that have come down)
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.0, q[1])))
		_block(k, 0.46, q[3])
		k.pop()
		k.sol_cyl(Vector3(q[0], 0.0, q[1]), 0.24, 0.42)
	k.put(Street._cat(k, 1), Transform3D(Basis(Vector3.UP, 1.9), Vector3(-7.52, 0.426 * 3.0 + 0.008, -14.9)))


## whether something at x (from the middle of wall j) hangs before a window
static func _by_window(j: int, x: float) -> bool:
	for w: float in {0: [-6.6, -2.2, 2.2, 6.6], 1: [-4.2, -0.4, 3.4], 3: [4.2, 0.4, -3.4]}[j]:
		if absf(x - w) < 0.85:
			return true
	return j == 0 and absf(x) < 1.6


## his desk: a board over four piles of it, by the windows; the ledger, a lamp, and in a dish what money is now
static func _desk(z: Node3D, k: Cd) -> void:
	var c := Vector3(-17.1, 0.0, -15.1)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), c))
	for x: float in [-0.92, 0.92]:
		for w: float in [-0.21, 0.21]:
			for h in 2:
				k.push(Transform3D(Basis(Vector3.UP, 0.02 * sin(x * 7.0 + w * 31.0 + h * 3.0)), Vector3(x, 0.373 * h, w)))
				_block(k, 0.404, roundi(x * 5.0 + w * 20.0) + h * 3 + 40)
				k.pop()
	k.bx("oak", -1.24, 0.756, -0.46, 1.24, 0.806, 0.46, 0.008)
	k.sol_box(-1.24, 0.0, -0.46, 1.24, 0.80, 0.46)
	for s: float in [-1.0, 1.0]:      # the ledger lies open
		var rows: Array = []
		for i in 7:
			var t := i / 6.0
			var y := 0.812 + 0.035 * pow(sin(PI * (0.10 + 0.90 * t)), 0.7) * (1.0 - 0.4 * t)
			rows.append(PackedVector3Array([Vector3(s * 0.27 * t, y, -0.20), Vector3(s * 0.27 * t, y, 0.20)]))
		k.sheet("page.n", rows, false, s)
	k.bx("le.#2f2119", -0.285, 0.806, -0.212, 0.285, 0.813, 0.212, 0.002)
	k.put(Bath.stem(k, 0.42), Transform3D(Basis.IDENTITY, Vector3(-0.62, 0.806, -0.18)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.66, 0.806, -0.10)))
	k.lathe("bron.d", PackedVector2Array([v2(0.0, 0.002), v2(0.07, 0.004), v2(0.115, 0.030), v2(0.108, 0.032), v2(0.07, 0.012), v2(0.0, 0.010)]), 20)
	k.put(_change(k, "goldn", 21), Transform3D(Basis.IDENTITY.scaled(Vector3(0.9, 0.9, 0.9)), Vector3(0, 0.010, 0)))
	k.pop()
	k.lathe_at("jar", v2(0.40, -0.24), PackedVector2Array([v2(0.035, 0.806), v2(0.042, 0.83), v2(0.036, 0.862), v2(0.018, 0.872), v2(0.022, 0.884), v2(0.014, 0.886), v2(0.0, 0.872)]), 14)
	k.pop()
	z.omni(c + Vector3(0.35, 1.36, 0.62), TALLOW, 0.8, 4.5, {"gi": 0.8, "fog": 0.2, "flick": 0.2, "spec": 0.2, "role": "eve", "by": 0.0})
	_bundle(k, c + Vector3(-0.95, 0.0, 0.05), 0.12, 0.46)
	z.thing({"id": "office.desk", "p": c + Vector3(0, 0.9, 0), "kind": "read", "reach": 2.6})


## the bed: a cupboard against the north wall, boards without, paper within, and two doors of iron whose bolts are on the sleeper's side
static func _box_bed(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(-11.0, 0.0, -20.0)))
	const W := 1.12
	const D := 1.42
	const H := 2.32
	const Y0 := 0.52
	const Y1 := 1.98
	for s: float in [-1.0, 1.0]:      # its sides, of upright boards
		k.sb("oak", minf(s * W, s * (W + 0.05)), 0.0, 0.0, maxf(s * W, s * (W + 0.05)), H, D, 0.0, "b")
		for i in 4:
			k.bx("oak", minf(s * (W + 0.05), s * (W + 0.062)), 0.10, 0.02 + 0.35 * i, maxf(s * (W + 0.05), s * (W + 0.062)), H - 0.02, 0.355 + 0.35 * i, 0.004)
	k.skin("oak", -W - 0.05, W + 0.05, 0.0, H, [Cd.moved(Cd.outline("flat", 1.90, Y1 - Y0), v2(0.0, Y0))], D + 0.03, {})
	k.mould("fe", Cd.moved(Cd.outline("flat", 1.90, Y1 - Y0), v2(0.0, Y0)), Cd.prof_flat(0.0, 0.045, D + 0.045, 0.004), true)
	for e: Array in [[-0.95, Y0, 0.95, Y0, Vector3.UP], [-0.95, Y1, 0.95, Y1, Vector3.DOWN], [-0.95, Y0, -0.95, Y1, Vector3.RIGHT], [0.95, Y0, 0.95, Y1, Vector3.LEFT]]:
		k.quad("oak", Vector3(e[0], e[1], D + 0.03), Vector3(e[2], e[3], D + 0.03), Vector3(e[2], e[3], D - 0.05), Vector3(e[0], e[1], D - 0.05), e[4])
	k.bx("oak", -W - 0.13, H, 0.0, W + 0.13, H + 0.09, D + 0.12, 0.02)
	k.sol_box(-W - 0.05, 0.0, 0.0, W + 0.05, Y0, D + 0.03)
	k.sol_box(-W - 0.05, 0.0, 0.0, W + 0.05, H, D - 0.2)
	# within
	k.quad("notes", Vector3(-W, Y0 - 0.06, 0.012), Vector3(W, Y0 - 0.06, 0.012), Vector3(W, H, 0.012), Vector3(-W, H, 0.012), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("notes", Vector3(s * (W - 0.004), Y0 - 0.06, 0.0), Vector3(s * (W - 0.004), Y0 - 0.06, D), Vector3(s * (W - 0.004), H, D), Vector3(s * (W - 0.004), H, 0.0), Vector3(-s, 0, 0))
	k.quad("oak", Vector3(-W, H - 0.02, 0.0), Vector3(W, H - 0.02, 0.0), Vector3(W, H - 0.02, D), Vector3(-W, H - 0.02, D), Vector3.DOWN)
	k.quad("oak", Vector3(-W, H, D - 0.02), Vector3(W, H, D - 0.02), Vector3(W, Y1, D - 0.02), Vector3(-W, Y1, D - 0.02), Vector3.FORWARD)
	k.quad("oak", Vector3(-W, Y0 - 0.06, 0.0), Vector3(W, Y0 - 0.06, 0.0), Vector3(W, Y0 - 0.06, D), Vector3(-W, Y0 - 0.06, D), Vector3.UP)
	k.put(Bath.pad(k, "mu.#a59a84", 2.16, 1.20, 0.13), Transform3D(Basis.IDENTITY, Vector3(0.0, Y0 - 0.06, 0.66)))
	k.put(Bath.pad(k, "wo.#3b352f", 1.36, 1.22, 0.05), Transform3D(Basis(Vector3.UP, 0.015), Vector3(0.36, Y0 + 0.068, 0.67)))
	k.put(Bath.pad(k, "mu.#b5aa94", 0.38, 0.72, 0.12), Transform3D(Basis(Vector3.UP, 0.06), Vector3(-0.84, Y0 + 0.07, 0.66)))
	z.bed(Vector3(-0.02, Y0 + 0.08, 0.66), Vector3.RIGHT)
	k.bx("oak", -0.30, 1.40, 0.012, 0.30, 1.42, 0.17, 0.003)      # a shelf: a lamp, a key
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(-0.12, 1.42, 0.09)))
	k.tube("fe", PackedVector3Array([Vector3(0.05, 1.427, 0.10), Vector3(0.20, 1.427, 0.075)]), 0.005, 5, true)
	k.lathe_at("fe", v2(0.045, 0.101), PackedVector2Array([v2(0.018, 1.422), v2(0.018, 1.431), v2(0.010, 1.431), v2(0.010, 1.422)]), 12)
	# the doors: one back against the front, one half open
	for s: float in [-1.0, 1.0]:
		var turn := 2.86 if s < 0.0 else 1.25
		k.push(Transform3D(Basis(Vector3.UP, -turn if s < 0.0 else turn), Vector3(s * 0.96, Y0, D + 0.055)))
		var a := minf(0.0, -s * 0.935)
		var b := maxf(0.0, -s * 0.935)
		k.bx("fe.w", a, 0.01, -0.012, b, Y1 - Y0 - 0.01, 0.012, 0.0)
		for y: float in [0.10, 0.73, 1.36]:
			k.bx("fe", a, y - 0.035, 0.012, b, y + 0.035, 0.020, 0.002)
			for i in 6:
				k.lathe_z("fe", Vector3(lerpf(a, b, (i + 0.5) / 6.0), y, 0.020), 0.012, 0.006, 7)
		for y: float in [0.36, 0.73, 1.10]:      # the bolts
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3((a + b) * 0.5, y, -0.012)))
			k.tube("iron", PackedVector3Array([Vector3(-0.40, 0, 0.022), Vector3(0.36, 0, 0.022)]), 0.016, 8, true)
			for x: float in [-0.30, 0.0, 0.26]:
				k.bx("fe", x - 0.020, -0.030, 0.0, x + 0.020, 0.030, 0.042, 0.003)
			k.tube("iron", PackedVector3Array([Vector3(-0.14, 0, 0.022), Vector3(-0.14, -0.05, 0.060)]), 0.009, 6, true)
			k.pop()
		k.pop()
	k.bx("oak", -0.42, 0.0, D + 0.16, 0.42, 0.26, D + 0.48, 0.01, "b")
	k.sol_box(-0.42, 0.0, D + 0.1, 0.42, 0.26, D + 0.48)
	k.pop()
	z.omni(Vector3(-11.12, 1.62, -19.62), TALLOW, 0.42, 2.6, {"gi": 0.6, "fog": 0.2, "flick": 0.2, "spec": 0.2})
	z.thing({"id": "office.bed", "p": Vector3(-11.0, 0.8, -19.2), "kind": "sit", "reach": 2.8})
	z.thing({"id": "office.bolts", "p": Vector3(-9.8, 1.3, -18.3), "kind": "look", "reach": 2.6})


## one note, the i-th by j-th of those on the walls, lying on the floor (or on anything level), its long side w along x
const BAND := "pp.#7a2f27"
const PINCH := [[-0.5, 0.0], [-0.34, 0.06], [-0.14, 0.84], [0.0, 1.0], [0.14, 0.84], [0.34, 0.06], [0.5, 0.0]]      # along a pack of notes: how far its band has drawn it in


static func _note(k: Cd, w: float, i := 0, j := 0, h := 0.0, dip := 0.0) -> void:
	h = h if h > 0.0 else w * 0.5
	var b := k.buf(PAPER + ".%d" % posmod(j, 4))
	var N := (k.xf.basis * Vector3.UP).normalized()
	var T := (k.xf.basis * Vector3.FORWARD).normalized()
	var line: Array = PINCH if dip > 0.0 else [[-0.5, 0.0], [0.5, 0.0]]
	var base := b.v.size()
	for q: Array in line:
		for e: float in [0.5, -0.5]:
			b.v.append(k.xf * Vector3(float(q[0]) * w, -dip * float(q[1]), e * h))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(v2(0.15 * (i + 0.5 - e * 0.93), 0.30 * (j + 0.5 + float(q[0]) * 0.95)))
	for l in line.size() - 1:
		var o := base + l * 2
		for tri: Array in [[o, o + 2, o + 3], [o, o + 3, o + 1]]:
			var c := (b.v[int(tri[1])] - b.v[int(tri[0])]).cross(b.v[int(tri[2])] - b.v[int(tri[0])])
			b.i.append_array(PackedInt32Array(tri if c.dot(N) < 0.0 else [tri[0], tri[2], tri[1]]))


## one that has let go of the wall from below, and hangs by its head: the wall is at z 0, it hangs from y 0 down
static func _loose(k: Cd, j: int) -> String:
	var nm := "loosenote_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var far: float = [0.5, 1.1, 1.7, 2.3, 0.8][j % 5]
	var u0 := 0.15 * posmod(j * 3, 8)
	var v0 := 0.30 * posmod(j, 4)
	for side: float in [1.0, -1.0]:
		var key := PAPER + ".%d" % posmod(j, 4) if side > 0.0 else "pp.#8d7a57"
		var b := p.buf(key)
		var base := b.v.size()
		var at := Vector3(0, 0, 0.002 * side + 0.004)
		var n := 8
		for i in n + 1:
			var t := float(i) / n
			var a := far * t * t
			for s: float in [-0.5, 0.5]:
				b.v.append(at + Vector3(0.142 * s, 0, 0.020 * sin(far) * s * t))
				b.n.append(Vector3(0, sin(a), cos(a)) * side)
				b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				b.u.append(v2(u0 + 0.075 + 0.142 * s, v0 + 0.010 + 0.28 * t))
			at += Vector3(0, -cos(a), sin(a)) * 0.29 / n
			if i < n:
				var o := base + i * 2
				b.i.append_array(PackedInt32Array([o, o + 1, o + 3, o, o + 3, o + 2] if side > 0.0 else [o, o + 3, o + 1, o, o + 2, o + 3]))
	return nm


## a block of them, as high as a stool: packs of a hundred, two long and three broad, one lying on the other, and each drawn in by the band round its middle; a province's worth, once.
## Only what shows is drawn: the outer sides, the uppermost notes, and something dark in the gaps
static func _block(k: Cd, s: float, j: int) -> void:
	var nm := "moneyblock_%d_%d" % [int(s * 100), posmod(j, 8)]
	if not k.has_part(nm):
		var p := k.piece(nm, 90.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 300 + posmod(j, 8)
		var high := s * 0.92
		var n := roundi(high / 0.031)
		var t := high / n
		var L := s * 0.5 - 0.005
		var W := s * 0.28 - 0.004
		var dip := t * 0.30
		p.bx("pp.#1d1712", -s * 0.5 + 0.024, 0.0, -s * 0.42 + 0.024, s * 0.5 - 0.024, high - t * 0.45, s * 0.42 - 0.024, 0.0, "tb")
		for l in n:
			for u: float in [-0.5, 0.5]:
				for w: int in [-1, 0, 1]:
					var sort := posmod(j, 4) if rng.randf() < 0.86 else rng.randi() % 4
					var key := "pack.%d" % sort
					p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.022, 0.022)), Vector3(s * 0.5 * u + rng.randf_range(-0.004, 0.003) * signf(u), t * l, s * 0.28 * w + rng.randf_range(-0.004, 0.003) * w)))
					if w != 0:
						var z := W * 0.5 * w
						for q in PINCH.size() - 1:
							var a: Array = PINCH[q]
							var b: Array = PINCH[q + 1]
							p.quad(key, Vector3(L * float(a[0]), dip * 0.45 * float(a[1]), z), Vector3(L * float(b[0]), dip * 0.45 * float(b[1]), z), Vector3(L * float(b[0]), t - 0.0008 - dip * 0.55 * float(b[1]), z), Vector3(L * float(a[0]), t - 0.0008 - dip * 0.55 * float(a[1]), z), Vector3(0, 0, w))
						p.quad(BAND, Vector3(-0.011, dip * 0.40, z + 0.0012 * w), Vector3(0.011, dip * 0.40, z + 0.0012 * w), Vector3(0.011, t - dip * 0.50, z + 0.0012 * w), Vector3(-0.011, t - dip * 0.50, z + 0.0012 * w), Vector3(0, 0, w))
					var x := L * u
					p.quad(key, Vector3(x, 0.0, -W * 0.5), Vector3(x, 0.0, W * 0.5), Vector3(x, t - 0.0008, W * 0.5), Vector3(x, t - 0.0008, -W * 0.5), Vector3(signf(u), 0, 0))
					if l == n - 1:
						p.push(Transform3D(Basis.IDENTITY, Vector3(0, t - 0.0004, 0)))
						_note(p, L, posmod(j * 3 + w + 1, 8), posmod(j, 4), W, dip * 0.55)
						p.pop()
						p.quad(BAND, Vector3(-0.011, t - dip * 0.50, W * 0.5 + 0.0012), Vector3(0.011, t - dip * 0.50, W * 0.5 + 0.0012), Vector3(0.011, t - dip * 0.50, -W * 0.5 - 0.0012), Vector3(-0.011, t - dip * 0.50, -W * 0.5 - 0.0012), Vector3.UP)
					p.pop()
	k.put(nm, Transform3D.IDENTITY)


static func _bundle(k: Cd, c: Vector3, turn: float, s: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn), c))
	_block(k, s, roundi(c.x * 3.0) + 60)
	k.pop()
	k.sol_box(c.x - s * 0.45, 0.0, c.z - s * 0.45, c.x + s * 0.45, s * 0.9, c.z + s * 0.45)


## a game for one, played with what there is most of: seven columns on the bare boards, blue on red, red on violet, violet on pink. The heads lie away from whoever kneels to it
const GAME := Vector3(-5.5, 0.0, -13.3)

static func _patience(z: Node3D, k: Cd) -> void:
	const COLS := [[3, 2, 1, 0], [3, 3, 2], [3, 2, 1], [3, 3, 3, 3, 2], [3, 2], [3, 3, 3], [3, 3, 2, 1, 0]]
	k.push(Transform3D(Basis(Vector3.UP, 0.07), GAME))
	for c in COLS.size():
		for n in (COLS[c] as Array).size():
			var e := sin(c * 3.1 + n * 1.7)
			k.push(Transform3D(Basis(Vector3.UP, 0.030 * e), Vector3(-0.36 + 0.092 * n, 0.007 + 0.0014 * n, (c - 3) * 0.205 + 0.004 * e)))
			_note(k, 0.27, (c * 3 + n * 5) % 8, int(COLS[c][n]))
			k.pop()
	for q: Array in [[-0.62, -0.42, 0.045, 0.10], [-0.62, -0.14, 0.012, -0.06]]:      # the pack that he draws from, and what he has drawn
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + float(q[3])), Vector3(q[0], 0.0, q[1])))
		k.bx("pack.3", -0.135, 0.004, -0.0675, 0.135, float(q[2]), 0.0675, 0.0, "tb")
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, float(q[2]) + 0.0004, 0)))
		_note(k, 0.27, 2, 3 if float(q[2]) > 0.02 else 1)
		k.pop()
		k.pop()
	k.put(Parts.cushion(k, "wo.#2c4347", 0.52, 0.52, 0.13, "wo.#8a6a34"), Transform3D(Basis(Vector3.UP, 0.2), Vector3(0.74, 0.004, 0.02)))
	k.pop()
	z.thing({"id": "office.patience", "p": GAME + Vector3(0, 0.02, 0), "kind": "look", "reach": 2.6})


## twelve of them make an armchair
static func _armchair(k: Cd, xf: Transform3D) -> void:
	k.push(xf)
	var s := 0.46
	for q: Array in [[-0.232, 0.0, 0.0], [0.232, 0.0, 0.0], [-0.232, 0.0, -0.392], [0.232, 0.0, -0.392], [-0.232, 0.426, -0.402], [0.232, 0.426, -0.402], [-0.225, 0.852, -0.425], [0.225, 0.852, -0.425], [-0.700, 0.0, -0.05], [0.700, 0.0, -0.05], [-0.700, 0.426, -0.10], [0.700, 0.426, -0.10]]:
		k.push(Transform3D(Basis(Vector3.UP, 0.03 * sin(float(q[0]) * 9.0 + float(q[1]) * 5.0)), Vector3(q[0], q[1], q[2])))
		_block(k, s, roundi(float(q[0]) * 10.0 + float(q[1]) * 7.0) + 40)
		k.pop()
	k.put(Bath.pad(k, "wo.#3b352f", 0.86, 0.40, 0.05), Transform3D(Basis.IDENTITY, Vector3(0, 0.424, 0.0)))
	k.pop()
	k.sol_cyl(xf.origin, 0.72, 0.86)


## something that was money once, for some people, somewhere
static func _money(k: Cd, j: int) -> String:
	var nm := "money_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	match j:
		0:      # shells, in a bowl and on a string
			p.lathe("jar", PackedVector2Array([v2(0.05, 0.0), v2(0.06, 0.02), v2(0.15, 0.09), v2(0.14, 0.09), v2(0.05, 0.04), v2(0.0, 0.04)]), 18)
			for i in 26:
				var a := i * 2.399
				var d := 0.115 * sqrt((i + 0.5) / 26.0)
				p.ball("pt.#a89f8b", Vector3(cos(a) * d, 0.10 + 0.05 * (1.0 - d / 0.115), sin(a) * d), 0.024, 7, 0.65)
		1:      # salt, in cones, wrapped in straw
			for q: Array in [[-0.14, 0.0], [0.0, 0.03], [0.14, -0.01]]:
				p.lathe_at("pt.#b9b3a5", v2(q[0], q[1]), PackedVector2Array([v2(0.066, 0.0), v2(0.062, 0.10), v2(0.030, 0.26), v2(0.0, 0.30)]), 14)
				p.lathe_at("straw", v2(q[0], q[1]), PackedVector2Array([v2(0.070, 0.0), v2(0.070, 0.08), v2(0.062, 0.09)]), 14)
		2:      # tea, pressed into bricks
			for i in 7:
				p.push(Transform3D(Basis(Vector3.UP, 0.06 * sin(i * 2.0)), Vector3(-0.10 if i < 4 else 0.12, 0.046 * (i % 4), 0.0)))
				p.bx("pt.#33301c", -0.095, 0.0, -0.062, 0.095, 0.044, 0.062, 0.006)
				p.pop()
			p.lathe_at("bron", v2(-0.10, 0.0), PackedVector2Array([v2(0.03, 0.184), v2(0.03, 0.187), v2(0.0, 0.187)]), 12)
		3:      # a rope of red feathers, nine arms long
			for i in 4:
				var ring := PackedVector3Array()
				for m in 25:
					var a := TAU * m / 24.0
					ring.append(Vector3(cos(a) * (0.15 - 0.012 * i), 0.034 + 0.050 * i, sin(a) * (0.105 - 0.008 * i)))
				p.tube("wo.#451a15", ring, 0.034, 8)
		4:      # iron spits, a handful of them
			for i in 13:
				var a := TAU * i / 13.0
				var d := v2(cos(a), sin(a)) * (0.030 if i % 2 else 0.016)
				p.tube("fe", PackedVector3Array([Vector3(-0.24, 0.045 + d.x, d.y), Vector3(0.25 + 0.02 * sin(i * 3.0), 0.045 + d.x * 1.3, d.y * 1.3)]), 0.0065, 5, true)
			p.tube("rope", PackedVector3Array([Vector3(0, 0.005, 0.0), Vector3(0, 0.045, 0.05), Vector3(0, 0.088, 0.0), Vector3(0, 0.045, -0.05), Vector3(0, 0.005, 0.0)]), 0.007, 4)
		5:      # glass beads on strings
			for i in 5:
				var hue: String = ["gz.#1d2b45", "gz.#2a2d30", "gz.#3b2a20", "gz.#243b36", "gz.#8d8370"][i]
				for m in 9:
					p.ball(hue, Vector3(-0.19 + 0.095 * i + 0.010 * sin(m * 0.8), 0.022, -0.10 + 0.026 * m), 0.0135, 7)
		6:      # beans for a drink nobody may have twice a day
			p.lathe("jar", PackedVector2Array([v2(0.07, 0.0), v2(0.12, 0.06), v2(0.13, 0.14), v2(0.09, 0.22), v2(0.10, 0.25), v2(0.08, 0.25), v2(0.07, 0.21), v2(0.0, 0.21)]), 20)
			for i in 12:
				var a := i * 2.399
				p.ball("pt.#4a2615", Vector3(cos(a) * 0.05 * sqrt(i / 12.0), 0.222 + 0.006 * (i % 3), sin(a) * 0.05 * sqrt(i / 12.0)), 0.014, 6, 0.6)
			for i in 7:
				p.ball("pt.#4a2615", Vector3(0.15 + 0.018 * (i % 3), 0.008, 0.02 * i - 0.05), 0.014, 6, 0.6)
		7:      # cloth, by the arm
			for i in 5:
				p.push(Transform3D(Basis.IDENTITY, Vector3(-0.09 + 0.09 * (i % 3) + (0.045 if i > 2 else 0.0), 0.046 + (0.078 if i > 2 else 0.0), 0.0)))
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
				p.lathe(["wo.#57493a", "wo.#8a7f6b", "wo.#2b3340", "wo.#6a5c49", "wo.#a79c86"][i], PackedVector2Array([v2(0.0, -0.13), v2(0.044, -0.13), v2(0.044, 0.13), v2(0.0, 0.13)]), 12)
				p.pop()
				p.pop()
		8:      # axes too thin to cut with
			for i in 4:
				p.push(Transform3D(Basis(Vector3.UP, 0.12 * (i - 1.5)) * Basis(Vector3.RIGHT, -0.16), Vector3(-0.17 + 0.115 * i, 0.0, -0.02 + 0.02 * i)))
				var o := PackedVector2Array([v2(-0.012, 0.0), v2(-0.014, 0.17), v2(-0.055, 0.215), v2(-0.050, 0.245), v2(0.0, 0.255), v2(0.050, 0.245), v2(0.055, 0.215), v2(0.014, 0.17), v2(0.012, 0.0)])
				Parts.raised(p, "bron", o, 0.0, 0.007)
				p.plate("bron", o, 0.0, {"back": true})
				p.pop()
		9:      # knives of bronze, with a ring to string them by
			for i in 5:
				var x := -0.17 + 0.082 * i
				p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.06 * (i - 2)), Vector3(x, 0.004, 0.11)))
				Parts.raised(p, "bron.d", PackedVector2Array([v2(-0.008, 0.04), v2(-0.020, 0.10), v2(-0.024, 0.20), v2(0.004, 0.235), v2(0.016, 0.20), v2(0.010, 0.10), v2(0.008, 0.04)]), 0.0, 0.006)
				var ring := PackedVector3Array()
				for m in 13:
					ring.append(Vector3(cos(TAU * m / 12.0) * 0.022, 0.020 + sin(TAU * m / 12.0) * 0.022, 0.004))
				p.tube("bron.d", ring, 0.005, 5)
				p.pop()
		10:      # opals. They still are
			p.bx("wo.#2b2a2e", -0.17, 0.0, -0.09, 0.17, 0.035, 0.09, 0.010)
			for q: Array in [[-0.10, 0.032], [0.0, 0.042], [0.10, 0.028]]:
				p.ball("opal", Vector3(q[0], 0.035 + float(q[1]) * 0.7, 0.0), q[1], 16, 0.85)
		11:      # the bulb of a flower. One of these was a house
			p.lathe("jar", PackedVector2Array([v2(0.055, 0.0), v2(0.085, 0.13), v2(0.095, 0.14), v2(0.080, 0.14), v2(0.075, 0.12), v2(0.0, 0.12)]), 18)
			p.lathe("pt.#9a6432", PackedVector2Array([v2(0.030, 0.12), v2(0.052, 0.15), v2(0.040, 0.19), v2(0.012, 0.215), v2(0.0, 0.22)]), 14)
			p.tube("pt.#7fa04a", PackedVector3Array([Vector3(0, 0.20, 0), Vector3(0.004, 0.27, 0.0)]), [0.012, 0.002], 6)
		12:      # the tooth of something out of the sea
			p.tube("pt.#a89f8b", PackedVector3Array([Vector3(-0.20, 0.05, 0.0), Vector3(-0.08, 0.05, 0.03), Vector3(0.06, 0.08, 0.03), Vector3(0.16, 0.16, 0.0)]), [0.045, 0.040, 0.026, 0.003], 10, true)
			p.bx("oak", -0.14, 0.0, -0.03, 0.02, 0.02, 0.07, 0.004)
		_:      # paper
			for i in 3:
				p.bx("page.n", -0.17, 0.052 * i, -0.09, 0.17, 0.052 * i + 0.047, 0.09, 0.002)
				p.bx("pt.#4a1d17", -0.025, 0.052 * i - 0.001, -0.0915, 0.025, 0.052 * i + 0.049, 0.0915, 0.0)
	return nm


static func _shelves(z: Node3D, k: Cd, r: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	const B := "oak"
	Sets.on(z, r, 2, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			var x0 := 1.55 if s > 0.0 else -8.75
			for i in 9:
				var x := x0 + 0.90 * i
				k.bx(B, x - 0.022, 0.0, 0.0, x + 0.022, 3.30, 0.36, 0.004, "b")
			for m in 6:
				var y := 0.30 + 0.575 * m
				k.bx(B, x0, y - 0.03, 0.0, x0 + 7.2, y, 0.36, 0.004)
				if m == 5:
					continue
				for i in 8:
					var x := x0 + 0.45 + 0.90 * i
					var j := (i * 5 + m * 3 + (7 if s > 0.0 else 0)) % 14
					k.put(_money(k, j), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), Vector3(x + rng.randf_range(-0.06, 0.06), y, 0.19)))
					k.bx("pt.#8d8370", x - 0.040, y - 0.026, 0.36, x + 0.040, y - 0.004, 0.363, 0.0)      # (what one of it bought, in pips)
					for n in 1 + (i * 3 + m) % 5:
						k.lathe_z("pt.#1f1914", Vector3(x - 0.028 + 0.014 * n, y - 0.015, 0.363), 0.0045, 0.0008, 5)
			k.bx(B, x0, 0.0, 0.0, x0 + 7.2, 0.27, 0.34, 0.0, "b")
			k.bx(B, x0 - 0.05, 3.28, 0.0, x0 + 7.25, 3.36, 0.42, 0.012)
			k.sol_box(x0, 0.0, 0.0, x0 + 7.2, 3.3, 0.38))
	z.thing({"id": "office.shelves", "p": Vector3(-15.8, 1.6, -7.8), "kind": "look", "reach": 3.4})
	z.thing({"id": "office.shelves2", "p": Vector3(-6.2, 1.6, -7.8), "kind": "look", "reach": 3.4})
	z.thing({"id": "office.bulb", "p": Vector3(-8.1, 2.1, -7.8), "kind": "look", "reach": 2.0})
