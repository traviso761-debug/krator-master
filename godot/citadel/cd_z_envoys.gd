extends RefCounted
## THE ENVOYS' HOUSE (design PLAN.md 7; zone "envoys", its own axes: x east, z south, y 0 the floor). "Ancestral voices prophesying war": here war is put off.
## A long hall of travertine, nearly empty. In its middle the roof is open: five squares of old timber, each turned on the one below it, and the sky in the
## last. Under the opening stands a round table, and the table is a dish of black water; three drawn swords hang over it by a hair each, so low that
## whoever sits down sees the other between them. Six doors of one size to a finger, each in the stone of its own country, all six behind the same linen. In the
## floor, in brass, a line from every door to the table, and across it the steps: twenty four on each, long ones for whoever has far to go and short ones
## for whoever has not, so that all arrive together. At the end water runs down a black wall, and nobody across the room hears what is said at the table.
## The rooms: cd_envoys_rooms.gd. The outside: cd_shell_envoys.gd.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Abroad := preload("res://citadel/cd_envoys_rooms.gd")
const Hearth := preload("res://citadel/cd_envoys_hearth.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const COOL := Color(0.86, 0.93, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const T := Vector2(-1.5, 0.0)            # the table, and the opening over it
const LEVEL := 0.745                     # the water in it
const RING_Y := 3.18
const FAR_BIT := 18                      # (the layer its mirror image is drawn in: the bath's pool has it too, a hundred metres off)
const ROOM := ["iron", "school", "monk", "god", "voth", "wet"]
const STONE := ["fe", "ad.#a8845c", "pt.wh", "ghat", "porph", "serp"]
const SILL := ["fe", "ad.#96744f", "blkw", "ghat.d", "porph", "serp"]      # (what one steps over: until 2026-12-26 there was nothing there, and one looked past the curtain's hem into the ground)
const DOOR := [[-13.0, -7.0], [2.0, -7.0], [13.0, -7.0], [2.0, 7.0], [13.0, 7.0], [-13.0, 7.0]]
const SILK := ["da.#94231a", "br.opal", "da.#d08d16", "da.#1c5234", "br.purp", "da.#137f88"]      # what each has sent for the walls: madder, waxed blue with the valley's gums on it, saffron, a green, murex and gold, and the colour of deep water
const TALL := 3.2                        # the doors
const TIMBER := "beam.k"
const WOOD := "wal"
const LINEN := "mu.cm"
const WELL := [[5.2, 0, 7.66, 8.30], [3.677, 1, 8.30, 8.95], [2.6, 0, 8.95, 9.60], [1.838, 1, 9.60, 10.25], [1.3, 0, 10.25, 11.10]]      # half a square's width; whether it stands on its corner; from; to


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a box given by any two corners
static func box(k: Cd, key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.0, skip := "") -> void:
	k.bx(key, minf(x0, x1), minf(y0, y1), minf(z0, z1), maxf(x0, x1), maxf(y0, y1), maxf(z0, z1), ch, skip)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_hall(z, k)
	z.outside(func(o: Cd) -> void: _porch(z, o), true)
	Abroad.iron(z)
	Abroad.school(z)
	Abroad.monk(z)
	Abroad.wet(z)
	Abroad.god(z)
	Abroad.voth(z)
	_passage(z, k)
	Hearth.draw(z)
	z.bounce(Vector3(1.4, 4.0, 0.0), Vector3(45.6, 8.6, 18.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-1.5, 2.5, -14.7), Vector3(39.6, 5.6, 13.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-1.5, 2.5, 14.7), Vector3(39.6, 5.6, 13.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	# (the kitchen in two: its chimney goes up to the sky, the rest of it is low)
	z.bounce(Vector3(2.30, 4.80, -28.1), Vector3(12.90, 10.2, 12.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(13.55, 1.45, -28.1), Vector3(9.60, 3.5, 12.4), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [
		{"box": AABB(Vector3(-21.4, -0.5, -7.6), Vector3(39.8, 9.0, 15.2)), "exp": 0.94, "fog": 1.6},      # (pale stone with the sun on it: the eye closes a little)
		{"box": AABB(Vector3(-21.4, -0.5, 8.0), Vector3(16.8, 6.0, 13.4)), "exp": 1.0, "fog": 5.0},
		{"box": AABB(Vector3(-21.4, -0.5, -21.4), Vector3(16.8, 6.0, 13.4)), "exp": 1.0, "fog": 1.0}])
	z.set_meta("start", [Vector3(17.2, 0.05, 0.0), 90.0])


# ------------------------------------------------------------------ the hall
static func _hall(z: Node3D, k: Cd) -> void:
	var win := {}
	for e: int in [0, 2]:
		var l: Array = []
		for i in 9:
			l.append({"x": -16.0 + 4.0 * i, "y": 6.20, "w": 1.2, "h": 1.10, "head": "flat", "orders": [], "rev": "trav", "deep": 0.62, "open": true, "sill": "trav", "lamp": [DAY, 0.40 if e == 0 else 0.30, 12.0, 0.4]})
		win[e] = l
	var at := {"envoys.porch": {"head": "persian", "orders": [[0.60, -0.12, "trav"], [0.10, -0.04, "basp"], [0.04, 0.03, "brass"]], "rev": "trav"},
		"envoys.pass": {"head": "flat", "orders": [[0.10, -0.02, "trav"]], "rev": "trav"}}
	for j in 6:
		at["envoys." + str(ROOM[j])] = {"head": "flat", "orders": [], "rev": STONE[j], "sill": SILL[j]}
	var hole := Cd.rect2(T.x - 5.2, T.y - 5.2, T.x + 5.2, T.y + 5.2)
	var r := Rooms.dress(z, "envoys.hall", {"floor": {"key": "trav.f", "border": [[0.45, "basp"], [0.03, "brass"], [0.84, "zel.b"], [0.03, "brass"]], "wells": [Cd.ring(48, 1.0, T)], "dots": [1.13, ["laz.d", "serp"]]},
		"bands": [[0.0, 0.40, "basp", 0.03], [0.40, 5.30, "trav"], [5.30, 5.35, "brass", 0.014], [5.35, 5.99, "ink.v"], [5.99, 6.04, "brass", 0.014], [6.04, 99.0, "trav"]],
		"frieze": {"ids": ["ancestral"], "y": 5.41, "h": 0.52, "key": "ink.v"}, "at": at,
		"ceil": {"k": "beams", "beam": TIMBER, "bracket": TIMBER, "gold": "brass", "gap": 1.5, "board": "wd.#1d5283", "h": 0.34, "w": 0.24, "wells": [hole]}}, {"win": win, "only": [0, 1, 2]})
	Sets.on(z, r, 0, func(_L: float) -> void:
		for j in 3:
			k.push(Transform3D(Basis.IDENTITY, Vector3([-11.5, 3.5, 14.5][j], 0, 0)))
			_front(z, k, j)
			_silks(k, j)
			k.pop()
		for q: Array in [[-18.6, -14.4], [-8.9, -4.8], [-3.2, 0.9], [5.6, 8.0], [10.5, 12.5], [16.6, 19.0]]:
			bench(k, q[0], q[1]))
	Sets.on(z, r, 2, func(_L: float) -> void:
		for j in 3:
			k.push(Transform3D(Basis.IDENTITY, Vector3([-3.5, -14.5, 11.5][j], 0, 0)))
			_front(z, k, j + 3)
			_silks(k, j + 3)
			k.pop()
		for q: Array in [[-19.0, -16.6], [-12.4, -10.0], [-8.0, -5.6], [-0.9, 3.2], [4.8, 8.9], [14.4, 18.6]]:
			bench(k, q[0], q[1]))
	for q: Array in [[-5.5, -6.45], [9.05, -6.6], [-5.5, 6.45], [7.5, 6.45], [-18.9, -6.3], [-18.9, 6.3]]:      # lamps that stand
		k.put(Parts.stand_lamp(k, 1.72, "g.oil", "brz"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		z.omni(Vector3(q[0], 1.95, q[1]), WARM, 0.8, 7.5, {"role": "eve", "by": 0.25, "gi": 1.2, "fog": 0.4})
	_lines(k)
	_table(z, k)
	_well(z, k)
	_ring(z, k)
	_ancestors(z, k)
	z.probe(Vector3(-1.5, 3.8, 0.0), Vector3(39.4, 8.4, 14.4), {"interior": true, "box": true, "off": Vector3(3.4, -2.0, 0.6)})
	z.thing({"id": "envoys.lines", "p": Vector3(8.2, 0.1, 0.0), "kind": "read", "reach": 4.6})
	for j in 6:
		var d: Array = DOOR[j]
		z.thing({"id": "envoys.front." + str(ROOM[j]), "p": Vector3(d[0], 2.4, float(d[1]) * 0.94), "kind": "look", "reach": 4.6})
	z.thing({"id": "envoys.silks", "p": Vector3(-8.6 - 1.5, 3.2, -6.9), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.bench", "p": Vector3(-8.3, 0.6, -6.6), "kind": "sit", "reach": 2.2})


## a cloth of theirs on either side of the door they were given, all of one size
static func _silks(k: Cd, j: int) -> void:
	for s: float in [-1.0, 1.0]:
		k.put(Parts.hanging(k, SILK[j], 2.05, 3.42, "brass", 1.3 * j + s), Transform3D(Basis.IDENTITY, Vector3(s * 2.93, 1.62, 0.02)))


static func bench(k: Cd, x0: float, x1: float) -> void:
	for x: float in [x0 + 0.30, x1 - 0.30] + ([(x0 + x1) * 0.5] if x1 - x0 > 3.0 else []):
		k.bx("basp", x - 0.09, 0.0, 0.10, x + 0.09, 0.36, 0.50, 0.012, "b")
	k.bx(WOOD, x0, 0.36, 0.05, x1, 0.42, 0.56, 0.010)
	k.bx("wo.#a89a82", x0 + 0.05, 0.42, 0.08, x1 - 0.05, 0.50, 0.53, 0.03, "b")
	k.sol_box(x0, 0.0, 0.0, x1, 0.5, 0.56)


# ------------------------------------------------------------------ the six doors
## each in the stone of its country, and all of one size; before every one the same linen
static func _front(z: Node3D, k: Cd, j: int) -> void:
	var w := 0.70 if j < 5 else 0.80      # (half the opening. The sixth was made a hand wider, for shoulders, and has not been used)
	var W := 1.62
	var H := 4.30
	match j:
		0:      # iron, riveted
			for s: float in [-1.0, 1.0]:
				box(k, "fe", s * w, 0.0, -0.02, s * W, H, 0.24, 0.0, "b")
				for i in 3:
					var y := 0.06 + 1.05 * i
					box(k, "fe", s * (w + 0.07), y, 0.24, s * (W - 0.05), y + 0.98, 0.285, 0.012, "n")
					for q in 5:
						for x: float in [w + 0.13, W - 0.11]:
							k.put(rivet(k), Transform3D(Basis.IDENTITY, Vector3(s * x, y + 0.07 + 0.21 * q, 0.285)))
			k.bx("fe", -w, TALL, -0.02, w, H, 0.24, 0.0, "")
			k.bx("fe", -W - 0.02, TALL + 0.02, 0.24, W + 0.02, H - 0.05, 0.32, 0.014, "n")
			for q in 15:
				for y: float in [TALL + 0.11, H - 0.14]:
					k.put(rivet(k), Transform3D(Basis.IDENTITY, Vector3(-1.54 + 0.22 * q, y, 0.32)))
		1:      # earth, that has been smoothed by hand every spring; and the sticks one climbs on to do it
			var l := Cd.outline("flat", w * 2.0, TALL, 2)
			k.mould(STONE[1], l, PackedVector2Array([v2(0.0, -0.02), v2(0.0, 0.10), v2(0.035, 0.19), v2(0.11, 0.27), v2(0.24, 0.315), v2(0.42, 0.32), v2(0.62, 0.28), v2(0.78, 0.19), v2(0.88, 0.08), v2(0.92, -0.01)]), false, 0.3)
			for q in 7:
				k.tube(TIMBER, PackedVector3Array([Vector3(-1.20 + 0.40 * q, 3.80, 0.20), Vector3(-1.20 + 0.40 * q + 0.01 * sin(q * 2.0), 3.82, 0.60 + 0.03 * sin(q * 3.1))]), [0.040, 0.034], 8, true)
		2:      # lime and a black line
			for s: float in [-1.0, 1.0]:
				box(k, "pt.wh", s * w, 0.0, -0.02, s * W, H, 0.10, 0.0, "b")
			k.bx("pt.wh", -w, TALL, -0.02, w, H, 0.10, 0.0, "")
			k.mould("blkw", Cd.outline("flat", w * 2.0, TALL, 2), Cd.prof_flat(-0.004, 0.079, 0.17, 0.006), false)
			k.mould("blkw", Cd.outline("flat", W * 2.0, H, 2), Cd.prof_flat(-0.026, 0.03, 0.13, 0.004), false)
		3:      # dark stones as they came, and what grows on them
			var rng := RandomNumberGenerator.new()
			rng.seed = 11
			for s: float in [-1.0, 1.0]:
				var y := 0.0
				for q in 5:
					var h: float = [0.74, 0.58, 0.70, 0.52, 0.66][(q + int(s)) % 5]
					box(k, "ghat", s * (w + rng.randf_range(0.0, 0.03)), y + 0.006, -0.02, s * (W + rng.randf_range(-0.16, 0.08)), y + h, 0.26 + rng.randf_range(-0.05, 0.08), 0.045, "b" if q == 0 else "")
					y += h
			k.bx("ghat", -W - 0.12, TALL, -0.02, W + 0.10, H - 0.06, 0.36, 0.06)
			for q in 26:      # moss along the top of it and down one side
				var x := lerpf(-1.70, 1.66, q / 25.0)
				k.ball("moss", Vector3(x, H - 0.075, 0.18 + 0.10 * sin(q * 2.3)), rng.randf_range(0.07, 0.14), 9, 0.42)
			for q in 9:
				k.ball("moss", Vector3(-1.52 + 0.05 * sin(q * 1.9), TALL - 0.24 * q, 0.27 + 0.02 * sin(q * 2.7)), rng.randf_range(0.05, 0.10), 8, 0.7)
			for q: Array in [[-1.2, 1.1], [-0.5, 0.8], [0.7, 1.0], [1.35, 1.25]]:
				z.grow().put("fern", (k.xf as Transform3D) * Vector3(q[0], H - 0.07, 0.16), INF, 0.55 * float(q[1]))
		4:      # porphyry, drawn in towards the top, and one small white stone
			for s: float in [-1.0, 1.0]:
				k.taper("porph", _span(s * w, s * (W + 0.10), -0.02, 0.36), 0.0, _span(s * w, s * (W - 0.10), -0.02, 0.24), TALL, {"top": false})
			k.taper("porph", _span(-W + 0.02, W - 0.02, -0.02, 0.30), TALL, _span(-W + 0.10, W - 0.10, -0.02, 0.22), H, {"top": true, "bot": true})
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.072), Vector3(0, 3.76, 0.262)))
			k.plate("cal", PackedVector2Array([v2(0, -0.17), v2(0.105, 0), v2(0, 0.17), v2(-0.105, 0)]), 0.003)
			k.pop()
		5:      # green stone, reeded
			for s: float in [-1.0, 1.0]:
				box(k, "serp", s * w, 0.0, -0.02, s * W, H, 0.16, 0.0, "b")
				for q in 4:
					var x := s * (w + 0.12 + 0.19 * q)
					k.tube("serp", PackedVector3Array([Vector3(x, 0.30, 0.15), Vector3(x, TALL + 0.06, 0.15)]), 0.088, 12)
				box(k, "serp", s * w, 0.0, 0.0, s * (W + 0.02), 0.30, 0.28, 0.012, "b")
			k.bx("serp", -w, TALL, -0.02, w, H, 0.16, 0.0, "")
			k.bx("serp", -W - 0.03, TALL + 0.06, 0.0, W + 0.03, H, 0.30, 0.014, "n")
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * w, s * W), 0.0, -0.1, maxf(s * w, s * W), H, 0.30)
	k.put(Parts.drapes(k, LINEN, w * 2.0 - 0.02, TALL - 0.05, {"line": LINEN, "rod": "brass", "tie": 1.30, "full": 0.40}), Transform3D(Basis.IDENTITY, Vector3(0, 0.02, -0.42)))


static func _span(x0: float, x1: float, z0: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(minf(x0, x1), z0, maxf(x0, x1), z1)


static func rivet(k: Cd) -> String:
	if not k.has_part("env_rivet"):
		k.piece("env_rivet", 30.0).ball("fe", Vector3.ZERO, 0.019, 8, 1.0)
	return "env_rivet"


# ------------------------------------------------------------------ in the floor
## who is to come how is inlaid in the floor: from each door a line to the table, and across it the steps
static func _lines(k: Cd) -> void:
	var y := 0.0045
	for q: Array in [[2.42, 0.030], [2.52, 0.012], [4.52, 0.040], [4.62, 0.012]]:
		k.band("brass", Cd.ring(96, float(q[0]) + float(q[1]), T), Cd.ring(96, q[0], T), y, true)
	for j in 6:
		var a := v2(DOOR[j][0], float(DOOR[j][1]) * 0.985)
		var d := T - a
		var L := d.length() - 2.45
		d = d.normalized()
		_strip(k, a, a + d * L, 0.020, y)
		var e := v2(-d.y, d.x)
		for i in range(1, 24):
			var c := a + d * (L * i / 24.0)
			if i % 8 == 0:      # (here one bows)
				k.flat("brass", PackedVector2Array([c - d * 0.13, c + e * 0.085, c + d * 0.13, c - e * 0.085]), y + 0.0010, true)
			else:
				_strip(k, c - e * 0.15, c + e * 0.15, 0.013, y + 0.0005)
	_strip(k, v2(-19.4, 0.0), v2(T.x - 2.45, 0.0), 0.020, y)      # and one from the water: with no steps on it


static func _strip(k: Cd, a: Vector2, b: Vector2, w: float, y: float) -> void:
	var d := (b - a).normalized() * w * 0.5
	var e := v2(-d.y, d.x)
	k.flat("brass", PackedVector2Array([a - e, b - e, b + e, a + e]), y, true)


# ------------------------------------------------------------------ the table
static func _table(z: Node3D, k: Cd) -> void:
	k.lathe_at("basp", T, PackedVector2Array([v2(1.12, 0.0), v2(1.12, 0.07), v2(1.23, 0.085), v2(1.245, 0.10), v2(1.245, 0.765), v2(1.23, 0.782), v2(1.175, 0.782), v2(1.16, 0.767), v2(1.16, 0.69)]), 80)
	k.lathe_at("void", T, PackedVector2Array([v2(1.163, 0.70), v2(1.163, -5.2), v2(0.0, -5.2)]), 48)      # (the dark one looks down into)
	k.flat("wa.table", Cd.ring(80, 1.162, T), LEVEL, true)
	k.sol_cyl(Vector3(T.x, 0.0, T.y), 1.245, 0.785)
	# three swords, points down. They are drawn twice, once as they are and once as the water has them
	var m: Cd = z.mirrored(LEVEL, FAR_BIT)
	for j in 3:
		var a := TAU * j / 3.0 + 0.45
		var p := Vector3(T.x + cos(a) * 0.23, 2.34, T.y + sin(a) * 0.23)
		m.put(Regalia.sword(m), Transform3D((Basis(Vector3.UP, 0.9 - a) * Basis(Vector3.BACK, PI)).scaled(Vector3(1.36, 1.36, 1.36)), p))
		m.tube("hair", PackedVector3Array([p + Vector3(0, -0.02, 0), p + Vector3(0, 1.2, 0), Vector3(p.x, 11.0, p.z)]), 0.0017, 4)
	_lamps(m, false)      # (and what else the water sees: the ring, and the square of sky)
	m.quad("gl.frost", Vector3(T.x - 1.3, 11.0, T.y - 1.3), Vector3(T.x + 1.3, 11.0, T.y - 1.3), Vector3(T.x + 1.3, 11.0, T.y + 1.3), Vector3(T.x - 1.3, 11.0, T.y + 1.3), Vector3.DOWN)
	var s: Light3D = z.spot(Vector3(T.x, 22.0, T.y), Vector3(T.x, 0.7, T.y), COOL, 3.4, 26.0, 5.6, {"role": "day", "att": 0.0, "edge": 0.8, "fog": 0.0, "nogi": true, "spec": 1.0, "name": "Sky"})
	z.lamp_under(s, LEVEL, FAR_BIT)
	var o: Light3D = z.omni(Vector3(T.x + 1.0, 3.05, T.y + 0.8), WARM, 0.9, 5.0, {"role": "eve", "by": 0.20, "gi": 0.6, "fog": 0.0})
	z.lamp_under(o, LEVEL, FAR_BIT)
	for e: float in [-1.0, 1.0]:      # two chairs of one height. It took two years
		k.put(_chair(k), Transform3D(Basis(Vector3.UP, -e * PI * 0.5), Vector3(T.x + e * 1.98, 0, T.y)))
		k.sol_box(T.x + e * 1.98 - 0.36, 0.0, T.y - 0.40, T.x + e * 1.98 + 0.36, 1.45, T.y + 0.40)
		k.put(_writing(k), Transform3D(Basis(Vector3.UP, -e * PI * 0.5), Vector3(T.x + e * 3.35, 0, T.y - e * 1.35)))
		k.sol_box(T.x + e * 3.35 - 0.30, 0.0, T.y - e * 1.35 - 0.5, T.x + e * 3.35 + 0.30, 0.36, T.y - e * 1.35 + 0.5)
	z.thing({"id": "envoys.table", "p": Vector3(T.x, 0.80, T.y), "kind": "look", "reach": 3.0})
	z.thing({"id": "envoys.swords", "p": Vector3(T.x, 1.7, T.y), "kind": "look", "reach": 4.2})
	z.thing({"id": "envoys.chair.east", "p": Vector3(T.x + 2.0, 0.6, T.y), "kind": "sit", "reach": 1.8})
	z.thing({"id": "envoys.chair.west", "p": Vector3(T.x - 2.0, 0.6, T.y), "kind": "sit", "reach": 1.8})
	z.thing({"id": "envoys.notes", "p": Vector3(T.x + 3.35, 0.4, T.y - 1.35), "kind": "read", "reach": 1.8})


static func _chair(k: Cd) -> String:      # (whoever sits on it looks to +z)
	if k.has_part("env_chair"):
		return "env_chair"
	var p := k.piece("env_chair")
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.RIGHT, -0.07), Vector3(s * 0.31, 0.44, -0.26)))      # (the back leans a little)
		p.bx(WOOD, -0.035, 0.0, -0.04, 0.035, 0.96, 0.04, 0.008)
		p.pop()
		p.bx(WOOD, s * 0.31 - 0.035, 0.0, -0.30, s * 0.31 + 0.035, 0.46, -0.22, 0.008, "b")
		p.bx(WOOD, s * 0.31 - 0.035, 0.0, 0.22, s * 0.31 + 0.035, 0.68, 0.30, 0.008, "b")
		p.bx(WOOD, s * 0.31 - 0.048, 0.68, -0.30, s * 0.31 + 0.048, 0.735, 0.35, 0.014)
		p.bx(WOOD, s * 0.31 - 0.022, 0.12, -0.22, s * 0.31 + 0.022, 0.19, 0.22, 0.004)
	p.bx(WOOD, -0.31, 0.38, -0.26, 0.31, 0.45, 0.28, 0.008)
	p.bx("le.bk", -0.285, 0.45, -0.21, 0.285, 0.505, 0.275, 0.022, "b")
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.07), Vector3(0, 0.44, -0.26)))
	p.bx("le.bk", -0.275, 0.18, -0.016, 0.275, 0.84, 0.020, 0.010)
	p.bx(WOOD, -0.275, 0.12, -0.022, 0.275, 0.18, 0.026, 0.004)
	p.bx(WOOD, -0.365, 0.84, -0.045, 0.365, 0.965, 0.045, 0.014)
	for i in 9:
		for y: float in [0.205, 0.815]:
			p.ball("brass", Vector3(-0.24 + 0.06 * i, y, 0.021), 0.007, 6, 1.0)
	p.pop()
	return "env_chair"


static func _writing(k: Cd) -> String:      # a low board, and on it what was agreed
	if k.has_part("env_writing"):
		return "env_writing"
	var p := k.piece("env_writing")
	p.bx(WOOD, -0.46, 0.25, -0.24, 0.46, 0.30, 0.24, 0.008)
	for s: float in [-1.0, 1.0]:
		p.bx(WOOD, s * 0.40 - 0.025, 0.0, -0.20, s * 0.40 + 0.025, 0.25, 0.20, 0.006, "b")
	for i in 5:
		p.push(Transform3D(Basis(Vector3.UP, 0.03 * sin(i * 2.7)), Vector3(-0.10, 0.301 + 0.0012 * i, 0.02)))
		p.flat("pp.wh", Cd.rect2(-0.15, -0.11, 0.15, 0.11), 0.0, true)
		p.pop()
	p.lathe_at("basp", v2(0.28, -0.10), PackedVector2Array([v2(0.0, 0.30), v2(0.05, 0.30), v2(0.055, 0.32), v2(0.035, 0.345), v2(0.03, 0.335), v2(0.0, 0.33)]), 18)
	p.tube("bamb", PackedVector3Array([Vector3(0.18, 0.309, 0.10), Vector3(0.38, 0.311, 0.04)]), 0.005, 6, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.62)))
	p.bx("wo.#a89a82", -0.30, 0.0, -0.28, 0.30, 0.10, 0.28, 0.04, "b")
	p.pop()
	return "env_writing"


# ------------------------------------------------------------------ the opening in the roof
## five squares of timber, each laid across the corners of the one below: so the houses of the high valleys are roofed, one square for each thing a man can promise
static func _well(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(T.x, 0, T.y)))
	for n in 5:
		var q: Array = WELL[n]
		var d: float = q[0]
		var y0: float = q[2]
		var y1: float = q[3]
		var last := n == 4
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.25 * float(q[1])), Vector3.ZERO))
		for i in 4:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * i), Vector3.ZERO))
			if last:      # the last is lime and has no thickness, so that the sky seems to lie in it like a pane
				k.quad("pt.wh", Vector3(-d, y0, d), Vector3(d, y0, d), Vector3(d, y1, d), Vector3(-d, y1, d), Vector3(0, 0, -1))
				k.bx(TIMBER, -d - 0.22, y0 - 0.02, d, d + 0.22, y0 + 0.22, d + 0.24, 0.0, "ts")
			else:
				k.bx(TIMBER, -d - 0.06, y0, d - 0.05, d + 0.06, y1 + 0.02, d + 0.24, 0.016, "ts")
			var tri := PackedVector2Array([v2(d, d), v2(0.0, d), v2(d, 0.0)])
			if not last:
				k.flat("gceil", tri, y1, false)
				var a := Cd.inset(_wound(tri), minf(0.30, d * 0.10))
				k.band("brass", a, Cd.inset(a, 0.022), y1 - 0.006, false)
			k.pop()
		k.pop()
	k.pop()
	Rooms.shade_top(z, Cd.rect2(-21.0, -7.0, T.x - 5.2, 7.0), 8.25)
	z.glass_sun("Opening", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(T.x, 11.0, T.y)), 2.6, 2.6, "gl_open", 95.0, Vector3(-21.0, 0, -7.0), Vector3(18.0, 11.0, 7.0), {"k": 0.0018, "mean": DAY, "back": 0.9, "back_r": 12.0, "floor": 0.0})
	z.beam("Down", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(T.x, 11.0, T.y)), 2.6, 2.6, 11.0, 0.55, {"k": 0.020, "dust": 0.5, "round": false, "col": COOL})
	z.area(Vector3(T.x, 10.9, T.y), Vector3.DOWN, 2.6, 2.6, COOL, 3.0, 15.0, {"role": "day", "gi": 1.6, "fog": 0.3, "name": "Opening"})
	z.area(Vector3(T.x, 7.4, T.y), Vector3.UP, 6.0, 6.0, COOL, 0.10, 5.0, {"role": "day", "gi": 0.0, "fog": 0.0, "nogi": true})      # (what the floor sends back up into the timber)
	z.thing({"id": "envoys.opening", "p": Vector3(T.x, 4.6, T.y), "kind": "look", "reach": 7.0})


static func _wound(p: PackedVector2Array) -> PackedVector2Array:
	if Cd.area2(p) < 0.0:
		var q := p.duplicate()
		q.reverse()
		return q
	return p


## round the table, low enough to touch, forty eight small lamps on one ring
static func _ring(z: Node3D, k: Cd) -> void:
	_lamps(k, true)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		z.omni(Vector3(T.x + cos(a) * 3.7, RING_Y - 0.25, T.y + sin(a) * 3.7), WARM, 1.5, 10.5, {"role": "eve", "by": 0.16, "gi": 1.5, "fog": 0.5})
	z.thing({"id": "envoys.lamps", "p": Vector3(T.x + 3.2, RING_Y, T.y + 3.0), "kind": "look", "reach": 4.0})


static func _lamps(k: Cd, rods: bool) -> void:
	var R := 4.45
	var y := RING_Y
	for q: Array in [[R, 0.024], [R - 0.17, 0.012]]:
		var l := PackedVector3Array()
		for i in 97:
			var a := TAU * i / 96.0
			l.append(Vector3(T.x + cos(a) * float(q[0]), y, T.y + sin(a) * float(q[0])))
		k.tube("iron", l, q[1], 8)
	for i in 48:
		var a := TAU * (i + 0.5) / 48.0
		var c := Vector3(T.x + cos(a) * (R - 0.085), y, T.y + sin(a) * (R - 0.085))
		k.put(_cup(k), Transform3D(Basis(Vector3.UP, -a), c))
		if rods and i % 3 == 0:
			var b := TAU * i / 48.0
			var over := absf(cos(b)) + absf(sin(b))
			k.tube("iron", PackedVector3Array([Vector3(T.x + cos(b) * R, y, T.y + sin(b) * R), Vector3(T.x + cos(b) * R, 8.32 if over * R > 5.2 else 8.97, T.y + sin(b) * R)]), 0.0065, 5)


static func _cup(k: Cd) -> String:
	if k.has_part("env_cup"):
		return "env_cup"
	var p := k.piece("env_cup")
	k.shadeless("env_cup")
	p.bx("iron", -0.09, -0.004, -0.008, 0.09, 0.004, 0.008, 0.0)
	p.lathe("glass", PackedVector2Array([v2(0.0, -0.125), v2(0.024, -0.122), v2(0.036, -0.06), v2(0.044, 0.030), v2(0.040, 0.030), v2(0.032, -0.05), v2(0.0, -0.10)]), 14)
	p.lathe("g.oil", PackedVector2Array([v2(0.0, -0.110), v2(0.022, -0.108), v2(0.031, -0.06), v2(0.0, -0.058)]), 12)
	p.ball("g.flame", Vector3(0, -0.028, 0), 0.0085, 8, 2.4)
	return "env_cup"


# ------------------------------------------------------------------ the end of the hall
## a black wall with water running down it. They call it the Ancestors: it speaks without a pause and one does not understand a word
static func _ancestors(z: Node3D, k: Cd) -> void:
	var L := k.on_wall(v2(-21.0, 7.0), v2(-21.0, -7.0), v2(0, 0), 0.0)
	var m := L * 0.5
	var W := 2.55
	var H := 7.05
	var D := 0.50
	var hole := [Cd.rect2(m - W, -0.01, m + W, H)]
	for b: Array in [[0.0, 0.40, "basp", 0.03], [0.40, 5.30, "trav", 0.0], [5.30, 5.35, "brass", 0.014], [5.35, 5.99, "trav", 0.0], [5.99, 6.04, "brass", 0.014], [6.04, 8.0, "trav", 0.0]]:
		k.skin(b[2], 0.0, L, b[0], b[1], hole, b[3])
	for s: float in [-1.0, 1.0]:      # the sides, the head, and the lip that hides the slot
		k.quad("trav", Vector3(m + s * W, 0.0, -D), Vector3(m + s * W, 0.0, 0.03), Vector3(m + s * W, H, 0.03), Vector3(m + s * W, H, -D), Vector3(-s, 0, 0))
		k.sol_box(minf(m + s * W, m + s * L * 0.5), 0.0, -0.9, maxf(m + s * W, m + s * L * 0.5), 8.0, 0.0)
	k.quad("trav", Vector3(m - W, H, -D), Vector3(m + W, H, -D), Vector3(m + W, H, 0.03), Vector3(m - W, H, 0.03), Vector3.DOWN)
	k.bx("trav", m - W, H - 0.42, -0.07, m + W, H + 0.01, 0.0, 0.0, "s")
	k.quad("pt.bk", Vector3(m - W, 0.0, -D), Vector3(m + W, 0.0, -D), Vector3(m + W, H, -D), Vector3(m - W, H, -D), Vector3(0, 0, 1))
	k.sol_box(m - W, 0.0, -0.95, m + W, 8.0, -D + 0.08)
	# the stone leans back by a hand, and the water stays on it
	var foot := Vector3(0, 0.30, -D + 0.24)
	var head := Vector3(0, H - 0.34, -D + 0.05)
	var up := (head - foot).length()
	k.push(Transform3D(Basis(Vector3.RIGHT, -atan2(foot.z - head.z, head.y - foot.y)), Vector3(m, foot.y, foot.z)))
	k.bx("basp", -W, -0.30, -0.12, W, up, 0.0, 0.0, "nb")
	var rows: Array = []      # (the film is thickest where it has gathered)
	for j in 29:
		var row := PackedVector3Array()
		for i in 41:
			var x := lerpf(-W + 0.05, W - 0.05, i / 40.0)
			var y := lerpf(0.0, up, j / 28.0)
			row.append(Vector3(x, y, 0.007 + 0.004 * sin(x * 5.0 + 0.8 * sin(y * 1.1)) + 0.003 * sin(x * 13.0 + y * 0.7)))
		rows.append(row)
	k.sheet("wa.sheet", rows, false, 1.0)
	k.pop()
	# what it runs into: a trough, brim full
	k.bx("basp", m - W - 0.45, 0.0, 0.03, m + W + 0.45, 0.42, 1.10, 0.016, "tb")
	var out := Cd.rect2(m - W - 0.434, 0.03, m + W + 0.434, 1.084)
	var inn := Cd.rect2(m - W - 0.28, -D + 0.22, m + W + 0.28, 0.94)
	k.band("basp", out, Cd.rect2(m - W - 0.28, 0.03, m + W + 0.28, 0.94), 0.42, true)
	for q: Array in [[Vector3(m - W - 0.28, 0, 0.94), Vector3(m + W + 0.28, 0, 0.94), Vector3(0, 0, -1)], [Vector3(m - W - 0.28, 0, 0.03), Vector3(m - W - 0.28, 0, 0.94), Vector3(1, 0, 0)], [Vector3(m + W + 0.28, 0, 0.03), Vector3(m + W + 0.28, 0, 0.94), Vector3(-1, 0, 0)]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		k.quad("basp", a + Vector3(0, 0.20, 0), b + Vector3(0, 0.20, 0), b + Vector3(0, 0.42, 0), a + Vector3(0, 0.42, 0), q[2])
	k.flat("wa.black", inn, 0.392, true)
	k.flat("wa.foam", Cd.rect2(m - W + 0.05, -D + 0.24, m + W - 0.05, -D + 0.30), 0.396, true)
	k.sol_box(m - W - 0.45, 0.0, 0.0, m + W + 0.45, 0.42, 1.10)
	k.pop()
	z.area(Vector3(-21.17, H - 0.12, 0.0), Vector3(-0.10, -1.0, 0.0).normalized(), 4.8, 0.16, COOL, 9.0, 9.0, {"role": "day", "gi": 0.5, "fog": 0.3, "spec": 1.6, "name": "Slot"})
	z.area(Vector3(-21.17, H - 0.12, 0.0), Vector3(-0.10, -1.0, 0.0).normalized(), 4.8, 0.16, WARM, 5.0, 9.0, {"role": "eve", "by": 0.0, "gi": 0.5, "fog": 0.3, "spec": 1.6})
	z.omni(Vector3(-19.2, 1.2, 0.0), COOL, 0.30, 6.0, {"role": "day", "gi": 0.6, "fog": 0.0})
	z.thing({"id": "envoys.ancestors", "p": Vector3(-20.4, 2.0, 0.0), "kind": "look", "reach": 4.6})


# ------------------------------------------------------------------ the porch
static func _porch(z: Node3D, k: Cd) -> void:
	var r := Rooms.rec(z, "envoys.porch")
	r["walls"] = Rooms.walls(z, r, {"bands": [[0.0, 0.40, "basp", 0.03], [0.40, 99.0, "haz"]],
		"at": {"envoys.hall": {"head": "persian", "orders": [[0.66, -0.14, "trav"], [0.10, -0.05, "basp"], [0.04, 0.03, "brass"]], "rev": "trav"}}}, {"only": [3]})
	k.flat("trav", Cd.rect2(19.2, -9.0, 24.6, 9.0), 0.0, true)
	k.band("basp", Cd.rect2(19.2, -9.0, 24.6, 9.0), Cd.rect2(19.5, -8.7, 24.3, 8.7), 0.005, true)
	k.sol_floor(Cd.rect2(19.2, -9.0, 24.7, 9.0), 0.0)
	open_side(k)
	k.flat("smok.w", Cd.rect2(19.2, -9.0, 24.6, 9.0), 7.0, false)
	for i in 14:
		k.bx(TIMBER, 19.2, 6.74, -8.45 + 1.3 * i - 0.08, 24.1, 7.0, -8.45 + 1.3 * i + 0.08, 0.01, "t")
	# twenty four pairs of slippers, of grey felt and of one size
	Sets.on(z, r, 3, func(_L: float) -> void:
		for s: float in [-1.0, 1.0]:
			bench(k, s * 5.5 - 2.9, s * 5.5 + 2.9)
			k.sol_box(s * 5.5 - 2.9, 0, 0.5, s * 5.5 + 2.9, 0.12, 1.0)
			for i in 12:
				k.put(_slippers(k), Transform3D(Basis(Vector3.UP, PI + 0.03 * sin(i * 2.9 + s)), Vector3(s * 5.5 - 2.53 + 0.46 * i, 0.0, 0.80))))
	for q: Array in [[21.4, -4.4], [21.4, 4.4]]:
		k.put(Parts.glass_lamp(k, 2.7, 1.15, "ln.wh", "iron"), Transform3D(Basis.IDENTITY, Vector3(q[0], 6.98, q[1])))
		z.omni(Vector3(q[0], 3.9, q[1]), WARM, 1.6, 11.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.6, "out": true})
	z.area(Vector3(24.4, 3.4, 0.0), Vector3(-1, -0.1, 0), 16.0, 5.0, Color(0.92, 0.96, 1.0), 0.16, 12.0, {"role": "day", "nogi": true, "fog": 0.3, "out": true})
	z.probe(Vector3(21.8, 3.4, 0.0), Vector3(5.6, 7.2, 18.4), {"box": true, "off": Vector3(0.2, -1.4, 0.0)})
	z.thing({"id": "envoys.slippers", "p": Vector3(19.9, 0.3, -5.5), "kind": "take", "reach": 2.6})


static func _slippers(k: Cd) -> String:      # (their toes to +z)
	if k.has_part("env_slippers"):
		return "env_slippers"
	var p := k.piece("env_slippers", 40.0)
	for s: float in [-1.0, 1.0]:
		var c := s * 0.066
		var sole := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			sole.append(v2(c + cos(a) * (0.044 + 0.008 * sin(a)) , sin(a) * 0.135))
		p.loft("wo.#85817a", [[sole, 0.0], [Cd.scaled(sole, 1.03, v2(c, 0)), 0.012], [Cd.scaled(sole, 0.98, v2(c, 0)), 0.022]], true, {"top": true})
		var rows: Array = []      # the upper: open at the heel
		for j in 9:
			var t := j / 8.0
			var zz := lerpf(-0.010, 0.128, t)
			var w := 0.047 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (zz - 0.02) / 0.118), 2.2)))
			var row := PackedVector3Array()
			for i in 11:
				var b := PI * i / 10.0
				row.append(Vector3(c + cos(b) * maxf(w, 0.002), 0.014 + sin(b) * lerpf(0.058, 0.014, t * t), zz))
			rows.append(row)
		p.sheet("wo.#85817a", rows, false, 1.0, true)
	return "env_slippers"


## the porch's open side: six posts, alike, and what lies on them
static func open_side(k: Cd) -> void:
	for q: float in [-8.3, -6.0, -3.6, 3.6, 6.0, 8.3]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(24.05, 0.0, q)))
		k.lathe("trav", PackedVector2Array([v2(0.36, 0.0), v2(0.36, 0.10), v2(0.29, 0.20), v2(0.26, 0.34), v2(0.0, 0.34)]), 8)
		k.lathe(TIMBER, PackedVector2Array([v2(0.205, 0.34), v2(0.225, 1.5), v2(0.180, 5.92), v2(0.235, 6.0), v2(0.235, 6.10)]), 8)
		k.bx(TIMBER, -0.17, 6.10, -0.52, 0.17, 6.26, 0.52, 0.03)
		k.bx(TIMBER, -0.19, 6.26, -0.88, 0.19, 6.42, 0.88, 0.03)
		k.pop()
		k.sol_cyl(Vector3(24.05, 0, q), 0.30, 6.2)
	k.bx(TIMBER, 23.80, 6.42, -9.3, 24.30, 6.76, 9.3, 0.014)
	k.bx("trav", 23.84, 6.76, -9.3, 24.26, 7.02, 9.3, 0.0)


# ------------------------------------------------------------------ behind it
const THROAT := "lw.#573632"


## a horn to listen at: as thick as a thumb where it leaves the wall, and it opens like a flower
static func _lily(k: Cd) -> String:
	if k.has_part("env_lily"):
		return "env_lily"
	var p := k.piece("env_lily")
	var rows: Array = []
	for i in 19:
		var t := i / 18.0
		var row := PackedVector3Array()
		for j in 65:
			var a := TAU * j / 64.0
			var lobe := cos(8.0 * a) * pow(t, 10.0)
			var R := (0.019 + 0.034 * t + 0.128 * pow(t, 4.0)) * (1.0 + 0.075 * lobe)
			row.append(Vector3(cos(a) * R, sin(a) * R, 0.40 * (1.0 - pow(1.0 - t, 1.7)) - 0.030 * smoothstep(0.86, 1.0, t) - 0.010 * pow(t, 11.0) * (1.0 + cos(8.0 * a))))
		rows.append(row)
	p.sheet("brass", rows, true, 1.0, true)
	p.tube("bron.m", rows[18], 0.0032, 6)
	for q: Array in [[5, 0.0022], [9, 0.0026], [13, 0.0026]]:      # (where the smith has put one piece into the next)
		p.tube("bron.m", rows[q[0]], q[1], 5)
	p.face("void", Cd.up3(Cd.ring(16, 0.0195), 0.004), Vector3.BACK)
	p.lathe_z("brass", Vector3(0, 0, 0.012), 0.050, 0.016, 24)
	return "env_lily"


static func _stool(k: Cd) -> String:
	if k.has_part("env_stool"):
		return "env_stool"
	var p := k.piece("env_stool", 40.0)
	p.lathe("floorw", PackedVector2Array([v2(0.0, 0.40), v2(0.165, 0.40), v2(0.172, 0.41), v2(0.172, 0.436), v2(0.160, 0.446), v2(0.10, 0.440), v2(0.0, 0.434)]), 20)
	for j in 3:
		var d := Vector3(cos(TAU * j / 3.0), 0.0, sin(TAU * j / 3.0))
		p.tube("floorw", PackedVector3Array([d * 0.19, d * 0.105 + Vector3(0, 0.405, 0)]), [0.014, 0.018], 7, true)
	p.sol_cyl(Vector3.ZERO, 0.17, 0.44)
	return "env_stool"


static func _passage(z: Node3D, k: Cd) -> void:
	var r := Rooms.dress(z, "envoys.pass", {"floor": {"key": "brk"}, "bands": [[0.0, 0.16, "smok.w", 0.02], [0.16, 99.0, THROAT]], "ceil": {"k": "flat", "key": THROAT},
		"door": {"s": {"head": "flat", "orders": [[0.09, -0.02, WOOD]], "rev": THROAT}}})
	# along the other wall six horns, and each comes out of another guest's room. It is no secret; one of the guests reads aloud in the evenings, for the passage
	Sets.on(z, r, 1, func(_L: float) -> void:
		for j in 6:
			var x := -4.6 + 1.84 * j
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.20, 0.0)))
			k.plate(STONE[j], Cd.ring(48, 0.31), 0.012)
			k.rule(STONE[j], Cd.up3(Cd.ring(48, 0.31), 0.0), Cd.up3(Cd.ring(48, 0.31), 0.012), 1.0, true)
			k.mould("brass", Cd.ring(48, 0.31), Cd.prof_rope(0.016, 0.022), true)
			k.put(_lily(k), Transform3D(Basis(Vector3.BACK, 0.4 * j), Vector3.ZERO))
			k.pop()
			k.put(_stool(k), Transform3D(Basis(Vector3.UP, 1.3 * j), Vector3(x - 0.16, 0.0, 0.52)))
			z.thing({"id": "envoys.horn.%d" % (j + 1), "p": (k.xf as Transform3D) * Vector3(x, 1.20, 0.36), "kind": "use", "reach": 1.7}))
	z.thing({"id": "envoys.horns", "p": Vector3(8.8, 1.85, -14.7), "kind": "look", "reach": 3.2})
	Sets.on(z, r, 3, func(_L: float) -> void:      # a bell for each room, and under it a piece of that room's stone
		k.bx(WOOD, -2.6, 1.95, 0.0, 2.6, 2.07, 0.03, 0.004)
		for j in 6:
			var x := -2.2 + 0.88 * j
			k.tube("iron", PackedVector3Array([Vector3(x, 2.01, 0.03), Vector3(x, 2.05, 0.10), Vector3(x + 0.06, 1.99, 0.13), Vector3(x + 0.10, 1.90, 0.12)]), 0.007, 6)
			if j in [1, 4]:      # (the two that are used)
				k.ball("mu.cm", Vector3(x + 0.10, 1.785, 0.12), 0.024, 9, 1.2)
			k.bx("page.a", x + 0.13, 1.70, 0.115, x + 0.165, 1.79, 0.117, 0.0)
			k.tube("rope", PackedVector3Array([Vector3(x + 0.10, 1.90, 0.12), Vector3(x + 0.147, 1.79, 0.116)]), 0.0012, 3)
			k.lathe_at("brass", v2(x + 0.10, 0.12), PackedVector2Array([v2(0.0, 1.83), v2(0.058, 1.80), v2(0.062, 1.80), v2(0.045, 1.85), v2(0.03, 1.90), v2(0.0, 1.91)]), 14)
			k.bx(STONE[j], x - 0.05, 1.50, 0.0, x + 0.15, 1.64, 0.022, 0.006, "n"))
	for zz: float in [-18.4, -14.7, -11.0]:
		z.omni(Vector3(7.7, 2.5, zz), Color(1.0, 0.86, 0.66), 1.0, 6.0, {"gi": 1.0, "fog": 0.2, "spec": 0.7})
		k.put(Parts.glass_lamp(k, 0.35, 0.7, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(7.7, 3.0, zz)))
	z.probe(Vector3(7.7, 1.5, -14.7), Vector3(2.4, 3.2, 12.8), {"interior": true, "box": true})
	z.thing({"id": "envoys.bells", "p": Vector3(6.8, 1.8, -14.7), "kind": "read", "reach": 2.6})
