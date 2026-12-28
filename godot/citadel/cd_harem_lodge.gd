extends RefCounted
## THE CHAMBERLAINS' LODGE (2026-12-25, its second version). It is a room of doors. There is only one door in it, and it is there fifty-four times: walnut, an iron ring, an
## iron lock, shoulder to shoulder round four walls. Nine of them are three gates, and lead out: they open of themselves for whoever comes near, and shut again behind them,
## lamps, posts and all; from the middle of the room there is no telling which they were. Behind eight sleep the four who know; behind one there are bricks, behind one a
## broom, behind one another door *(p)*.
## Over every door burns the same small lamp, day and night: were one of them ever let go out, one would know something. Each has written the same black flame on the wall.
## On the table, under the only other light, lie fifty-four keys on one ring, all alike. The runner on the floor goes from a gate to a gate to a gate: one only has to look down.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const WARM := Color(1.0, 0.76, 0.46)
const DAY := Color(0.90, 0.955, 1.0)
const X0 := 6.1
const X1 := 19.6
const Z0 := -24.6
const Z1 := -13.4
const FRONT := -23.42                # behind this they sleep
const HIGH := 5.0
const HEAD := 2.62                   # so far up the walls are doors
const PITCH := 0.88
const LEAF := 0.76
const TALL := 2.26
const LIME := "pt.#ab9c82"
const WOOD := "wal.p"
const FLAME := Vector3(0.0, 2.455, 0.235)            # the lamp, from the foot of its door
const WINE := "rp.#3a1513"
const TABLE := Vector3(11.35, 0.0, -15.75)
const NEVER := false


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.lodge")
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	k.flat("floorw", P, 0.0, true)
	Rooms.ceiling(z, r, P, HIGH, {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.45, "board": "smok.w", "h": 0.32, "w": 0.24})
	Rooms.shade_top(z, P, HIGH + 0.25)
	var real := {"head": "flat", "orders": [], "rev": WOOD, "sill": "cu.#2b2a28"}
	var st := {"door": {"h": real}}
	# the south wall: six doors plain, two are the way to the school, six plain, three the way to the court; behind one there is what every house needs
	_wall(z, r, 2, st, _row(0.20, 4) + _row(0.20 + 6 * PITCH, 6), {2: "linen"}, [["School", 0.20 + 4 * PITCH, 2, 1], ["Court", 0.20 + 12 * PITCH, 3, 2]])
	# the west: none
	_wall(z, r, 3, st, _row(0.32, 12), {2: "bricks", 5: "doors", 8: "broom"}, [])
	# the east: four in the middle are the Golden Way
	_wall(z, r, 1, st, _row(0.32, 4) + _row(0.32 + 8 * PITCH, 4), {}, [["Golden", 0.32 + 4 * PITCH, 4, 2]])
	_north(z, k, r)
	_runner(k)
	_table(z, k)
	z.probe(Vector3(12.85, 2.4, -19.0), Vector3(13.7, 5.4, 11.6), {"interior": true, "box": true, "off": Vector3(0.6, -0.6, 1.8), "ambc": Color(0.62, 0.48, 0.33), "ambe": 0.16})
	_lamplight(z)
	z.area(Vector3(12.85, 4.5, -19.0), Vector3.DOWN, 10.0, 8.0, Color(1.0, 0.82, 0.60), 0.035, 7.0, {"gi": 0.6, "fog": 0.0, "spec": 0.0})
	z.thing({"id": "harem.lodge.doors", "p": Vector3(6.4, 1.6, -19.9), "kind": "look", "reach": 5.0})
	z.thing({"id": "harem.lodge.track", "p": Vector3(14.0, 0.05, -19.0), "kind": "look", "reach": 2.6})


## fifty-four flames are more than one can count, so they are four rows: what a row throws down its own wall, and what the room gives back to it from the other three
static func _lamplight(z: Node3D) -> void:
	for q: Array in [[Vector3(X0, 0, -18.6), Vector3.RIGHT, 9.6], [Vector3(12.85, 0, FRONT), Vector3.BACK, 13.0], [Vector3(X1, 0, -18.6), Vector3.LEFT, 9.6], [Vector3(12.85, 0, Z1), Vector3.FORWARD, 13.0]]:
		var n: Vector3 = q[1]
		var p: Vector3 = q[0]
		z.area(p + n * FLAME.z + Vector3(0, FLAME.y - 0.03, 0), (Vector3.DOWN - n * 0.42).normalized(), q[2], 0.05, WARM, 6.5, 3.2, {"gi": 1.6, "fog": 0.0, "spec": 0.35})
	for q: Array in [[Vector3(X0 + 3.6, 2.0, -18.6), Vector3.LEFT, 7.6], [Vector3(X1 - 3.6, 2.0, -18.6), Vector3.RIGHT, 7.6], [Vector3(12.85, 2.0, FRONT + 3.6), Vector3.FORWARD, 11.0], [Vector3(12.85, 2.0, Z1 - 3.6), Vector3.BACK, 11.0]]:
		z.area(q[0], q[1], q[2], 1.7, WARM, 0.115, 6.4, {"gi": 0.6, "fog": 0.0, "spec": 0.0})


static func _row(from: float, n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(from + PITCH * (i + 0.5))
	return out


## the door. It is drawn from its middle, its foot at the origin; hand: on which side its ring is; both: whether anybody will ever see its back
static func _leaf(p: Cd, hand := 1.0, both := false) -> void:
	var a := LEAF * 0.5
	p.bx(WOOD, -a, 0.012, -0.016, a, TALL, 0.016, 0.0, "" if both else "n")
	for s: float in ([1.0, -1.0] if both else [1.0]):
		var z0 := 0.010 if s > 0.0 else -0.026
		var z1 := 0.026 if s > 0.0 else -0.010
		var skip := "n" if s > 0.0 else "s"
		for q: Array in [[-a, 0.012, -a + 0.095, TALL], [a - 0.095, 0.012, a, TALL], [-a + 0.095, 0.012, a - 0.095, 0.22], [-a + 0.095, 0.98, a - 0.095, 1.13], [-a + 0.095, TALL - 0.12, a - 0.095, TALL]]:
			p.bx(WOOD, q[0], q[1], z0, q[2], q[3], z1, 0.004, skip)
		for q: Array in [[0.31, 0.89], [1.22, TALL - 0.21]]:      # a field in each half, a finger proud
			p.bx(WOOD, -a + 0.175, q[0], z0, a - 0.175, q[1], z1 - 0.004 * s, 0.008, skip)
		for y: float in [0.34, 1.86]:
			p.bx("iron", minf(-hand * a, -hand * 0.10), y, z1 - 0.003 if s > 0.0 else z0 - 0.003, maxf(-hand * a, -hand * 0.10), y + 0.034, z1 + 0.003 if s > 0.0 else z0 + 0.003, 0.0015)
		var f := z1 if s > 0.0 else z0
		p.push(Transform3D(Basis.IDENTITY if s > 0.0 else Basis(Vector3.UP, PI), Vector3(hand * (a - 0.050), 1.055, f)))
		p.lathe_z("iron", Vector3(0, 0, 0), 0.030, 0.010, 16)
		var ring := PackedVector3Array()
		for i in 17:
			ring.append(Vector3(sin(TAU * i / 16.0) * 0.040, -0.034 - cos(TAU * i / 16.0) * 0.040 + 0.006, 0.016))
		p.tube("iron", ring, 0.0052, 7)
		p.plate("iron", PackedVector2Array([v2(-0.020, -0.215), v2(0.020, -0.215), v2(0.024, -0.13), v2(0.0, -0.115), v2(-0.024, -0.13)]), 0.003)
		p.plate("cu.bk", PackedVector2Array([v2(-0.0035, -0.190), v2(0.0035, -0.190), v2(0.0030, -0.165), v2(0.0060, -0.158), v2(0.0, -0.149), v2(-0.0060, -0.158), v2(-0.0030, -0.165)]), 0.0036)
		p.pop()


## one of the fifty-four as it stands in the wall: leaf, post, what is over it. `leaf` false: somebody has opened it
static func _bay(k: Cd, leaf := true) -> String:
	var nm := "lodge_door" if leaf else "lodge_frame"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	if leaf:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.012)))
		_leaf(p)
		p.pop()
	var b := PITCH * 0.5
	for s: float in [-1.0, 1.0]:
		p.bx(WOOD, minf(s * (LEAF * 0.5 + 0.006), s * b), 0.0, 0.0, maxf(s * (LEAF * 0.5 + 0.006), s * b), HEAD - 0.10, 0.058, 0.005, "ntb")
	p.bx(WOOD, -LEAF * 0.5 - 0.006, TALL + 0.012, 0.0, LEAF * 0.5 + 0.006, HEAD - 0.10, 0.046, 0.004, "newt")
	# its lamp: a saucer of oil on an iron tongue
	p.bx("fe", -0.017, TALL + 0.075, 0.046, 0.017, TALL + 0.175, 0.052, 0.001, "n")
	p.tube("fe", PackedVector3Array([Vector3(0, TALL + 0.115, 0.050), Vector3(0, TALL + 0.105, 0.120), Vector3(0, TALL + 0.115, 0.190), Vector3(0, FLAME.y - 0.045, FLAME.z)]), [0.0065, 0.0055, 0.0050, 0.0045], 6)
	p.push(Transform3D(Basis.IDENTITY, FLAME))
	p.lathe("cu.#4a3a2c", PackedVector2Array([v2(0.0, -0.047), v2(0.020, -0.046), v2(0.043, -0.026), v2(0.048, -0.012), v2(0.044, -0.011), v2(0.036, -0.020), v2(0.0, -0.022)]), 18)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, -0.018), v2(0.0085, -0.006), v2(0.0085, 0.010), v2(0.004, 0.034), v2(0.0, 0.050)]), 9)
	p.pop()
	return nm


## a wall of them. at: where (from its left end as one faces it); open_: which of these can be opened (their number in the row), and on what; gates: [name, from where, how
## many doors it is, how many of these hang on its left leaf]
static func _wall(z: Node3D, r: Dictionary, j: int, st: Dictionary, at: Array, open_: Dictionary, gates: Array) -> void:
	var k: Cd = z.k
	var fr := Cd.wall_frame(r["poly"][j], r["poly"][(j + 1) % 4], r["c"], 0.0)
	Valide._by_hand(z, r, j, st, HIGH, func(holes: Array, L: float) -> void:
		var all: Array = []
		for i: int in open_:
			var s: float = at[i]
			all.append(PackedVector2Array([v2(s - LEAF * 0.5, 0.0), v2(s + LEAF * 0.5, 0.0), v2(s + LEAF * 0.5, TALL + 0.012), v2(s - LEAF * 0.5, TALL + 0.012)]))
		for g: Array in gates:
			var a: float = g[1]
			all.append(PackedVector2Array([v2(a, 0.0), v2(a + PITCH * int(g[2]), 0.0), v2(a + PITCH * int(g[2]), HEAD - 0.10), v2(a, HEAD - 0.10)]))
		k.skin(WOOD, 0.0, L, 0.0, HEAD, all)
		k.skin(LIME, 0.0, L, HEAD, HIGH, [])
		_head(k, L)
		for i in at.size():
			var s: float = at[i]
			k.put(_bay(k, not open_.has(i)), Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.0)))
			k.put(Parts.soot(k, true, 2.10), Transform3D(Basis.IDENTITY, Vector3(s, FLAME.y, 0.006)))
		for g: Array in gates:
			_gate(z, k, fr, g, holes)
		for i: int in open_:
			var s: float = at[i]
			k.push(Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.0)))
			match str(open_[i]):
				"bricks": _closet(k, LEAF, TALL + 0.012, 0.07, WOOD, "brkr")
				"broom": _broom(k)
				"linen": _linen(k)
				"doors": _doors(z, k, fr * Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.0)))
			k.pop()
			if str(open_[i]) != "doors":
				_opens(z, "Lodge_%s" % open_[i], fr, s))


## a piece of the wall that is a gate: two, three or four of the doors, their posts and their lamps, on two leaves that swing in
static func _gate(z: Node3D, k: Cd, fr: Transform3D, g: Array, holes: Array) -> void:
	var a: float = g[1]
	var n: int = g[2]
	var m: int = g[3]
	var w := PITCH * n
	var h := HEAD - 0.10
	var c := a + w * 0.5
	var back := -0.066
	k.skin(WOOD, a, a + w, 0.0, h, holes, back)
	for q: Array in [[a, 1.0], [a + w, -1.0]]:
		k.quad(WOOD, Vector3(q[0], 0, 0), Vector3(q[0], 0, back), Vector3(q[0], h, back), Vector3(q[0], h, 0), Vector3(q[1], 0, 0))
	k.quad(WOOD, Vector3(a, h, 0), Vector3(a + w, h, 0), Vector3(a + w, h, back), Vector3(a, h, back), Vector3.DOWN)
	k.quad("cu.#2b2a28", Vector3(a, 0.001, 0), Vector3(a + w, 0.001, 0), Vector3(a + w, 0.001, back), Vector3(a, 0.001, back), Vector3.UP)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c, 0.0, -0.02)))      # (above it, from the other side)
	k.skin(WOOD, -w * 0.5, w * 0.5, h, 3.40, [])
	k.pop()
	for i in n:
		k.put(Parts.soot(k, true, 2.10), Transform3D(Basis.IDENTITY, Vector3(a + PITCH * (i + 0.5), FLAME.y, 0.006)))
	z.leaves("Lodge_%s" % g[0], fr * Transform3D(Basis.IDENTITY, Vector3(c, 0.0, -0.002)), w, h, func(q: Cd, side: float) -> void:
		var count := m if side < 0.0 else n - m
		var L := PITCH * count
		var x0 := 0.0 if side < 0.0 else -L
		for i in count:
			q.put(_bay(q), Transform3D(Basis.IDENTITY, Vector3(x0 + PITCH * (i + 0.5), 0.0, 0.0)))
		q.bx(WOOD, x0 + 0.003, 0.012, -0.050, x0 + L - 0.003, h - 0.004, 0.0, 0.0, "s")
		for y: float in [0.28, 1.12, 2.10]:      # (its other side is honest)
			q.bx(WOOD, x0 + 0.05, y - 0.07, -0.062, x0 + L - 0.05, y + 0.07, -0.050, 0.004, "s")
			for i in count * 3:
				q.lathe_z("iron", Vector3(x0 + L * (i + 0.5) / (count * 3.0), y, -0.062), 0.011, -0.006, 8), {"way": -1.0, "full": 1.48, "near": 3.1, "speed": 0.95, "split": PITCH * (m - n * 0.5), "sound": 0.6})


## the ledge over the doors
static func _head(k: Cd, L: float) -> void:
	k.bx(WOOD, 0.0, HEAD - 0.10, 0.0, L, HEAD, 0.085, 0.010, "n")
	k.bx(WOOD, 0.0, HEAD, 0.0, L, HEAD + 0.035, 0.110, 0.012, "n")


## it can be opened: with a key, and by whoever is curious
static func _opens(z: Node3D, nm: String, fr: Transform3D, s: float) -> void:
	var d: Dictionary = z.leaves(nm, fr * Transform3D(Basis.IDENTITY, Vector3(s + LEAF * 0.5, 0.0, 0.012)), LEAF * 2.0, TALL, func(q: Cd, _s: float) -> void:
		q.push(Transform3D(Basis.IDENTITY, Vector3(LEAF * 0.5, 0.0, 0.0)))
		_leaf(q, 1.0, true)
		q.pop(), {"one": true, "way": -1.0, "full": 1.85, "speed": 0.8, "when": func() -> bool: return NEVER})
	z.use(fr * Vector3(s, 1.15, 0.0), "Try the door", func() -> bool:
		d["want"] = not d["want"]
		return true, {"reach": 1.7})
	z.thing({"id": nm.to_lower().replace("lodge_", "harem.lodge."), "p": fr * Vector3(s, 1.15, 0.0), "kind": "use", "reach": 1.7})


## a hole in a wall, w wide, h high and so deep
static func _closet(k: Cd, w: float, h: float, deep: float, side: String, back: String) -> void:
	var a := w * 0.5
	k.quad(side, Vector3(-a, 0, 0), Vector3(-a, 0, -deep), Vector3(-a, h, -deep), Vector3(-a, h, 0), Vector3.RIGHT)
	k.quad(side, Vector3(a, 0, 0), Vector3(a, 0, -deep), Vector3(a, h, -deep), Vector3(a, h, 0), Vector3.LEFT)
	k.quad(side, Vector3(-a, h, 0), Vector3(a, h, 0), Vector3(a, h, -deep), Vector3(-a, h, -deep), Vector3.DOWN)
	k.quad("floorw", Vector3(-a, 0.001, 0), Vector3(a, 0.001, 0), Vector3(a, 0.001, -deep), Vector3(-a, 0.001, -deep), Vector3.UP)
	if back != "":
		k.quad(back, Vector3(-a, 0, -deep), Vector3(a, 0, -deep), Vector3(a, h, -deep), Vector3(-a, h, -deep), Vector3.BACK)


static func _broom(k: Cd) -> void:
	_closet(k, LEAF, TALL + 0.012, 0.46, LIME, LIME)
	k.push(Transform3D(Basis(Vector3.BACK, -0.10) * Basis(Vector3.RIGHT, -0.12), Vector3(-0.20, 0.02, -0.20)))
	k.tube("beam", PackedVector3Array([Vector3(0, 0.30, 0), Vector3(0, 1.52, 0)]), 0.012, 7, true)
	for i in 42:
		var a := i * 2.4
		var w := 0.020 * sqrt(i / 42.0)
		k.tube("willow", PackedVector3Array([Vector3(cos(a) * w, 0.44, sin(a) * w), Vector3(cos(a) * w * 2.6, 0.22, sin(a) * w * 2.0), Vector3(cos(a) * w * 5.2, 0.01 * (i % 3), sin(a) * w * 3.4)]), [0.0035, 0.0032, 0.0020], 4)
	for y: float in [0.38, 0.42]:
		k.lathe("rope", PackedVector2Array([v2(0.024, y - 0.008), v2(0.029, y), v2(0.024, y + 0.008)]), 10)
	k.pop()
	k.put(Shed.bucket(k, "beam"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.14, 0.0, -0.22)))
	k.tube("fe", PackedVector3Array([Vector3(0.16, 1.62, -0.46), Vector3(0.16, 1.64, -0.40)]), 0.004, 5, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, 1.35), Vector3(0.16, 1.58, -0.445)))      # a hat. Nobody has asked for it
	k.lathe("felt.b", PackedVector2Array([v2(0.0, 0.115), v2(0.055, 0.112), v2(0.078, 0.090), v2(0.086, 0.012), v2(0.150, 0.006), v2(0.150, 0.0), v2(0.08, 0.0)]), 22)
	k.pop()


static func _linen(k: Cd) -> void:
	_closet(k, LEAF, TALL + 0.012, 0.46, WOOD, WOOD)
	var rng := RandomNumberGenerator.new()
	rng.seed = 48
	for j in 6:
		var y := 0.10 + 0.36 * j
		k.bx("wal", -LEAF * 0.5, y - 0.018, -0.46, LEAF * 0.5, y, -0.03, 0.002, "new")
		for s: float in [-0.185, 0.185]:
			var n := 5 + rng.randi() % 4
			for i in n:
				var e := rng.randf_range(-0.008, 0.008)
				k.bx(["mu.cm", "mu.wh", "wo.#6f7274", "mu.cm"][(j + i / 4) % 4], s - 0.155 + e, y + 0.031 * i, -0.40, s + 0.155 + e, y + 0.031 * i + 0.029, -0.07 + e, 0.012)


## behind the door is a door, and behind that one is a door
static func _doors(z: Node3D, k: Cd, fr: Transform3D) -> void:
	var leaf: Array = []
	var nail: Node3D
	var deep := 0.0
	var f := 1.0
	for i in 3:
		var w := LEAF * f
		var h := TALL * f
		var next := f * 0.84
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -deep)))
		if i < 2:
			_closet(k, w, h + (0.012 if i == 0 else 0.0), 0.36, WOOD, "")
			var hole := PackedVector2Array([v2(-LEAF * next * 0.5, 0.0), v2(LEAF * next * 0.5, 0.0), v2(LEAF * next * 0.5, TALL * next), v2(-LEAF * next * 0.5, TALL * next)])
			k.skin(WOOD, -w * 0.5, w * 0.5, 0.0, h + 0.012, [hole], -0.36)
		else:      # and behind that one a nail, and on it a key that fits none of them
			_closet(k, w, h, 0.24, LIME, LIME)
			k.tube("fe", PackedVector3Array([Vector3(0, 1.02, -0.24), Vector3(0, 1.032, -0.205)]), 0.003, 5, true)
			var one := Cd.new()
			one.put(_key(one), Transform3D.IDENTITY)
			nail = z.mover("KeyOnNail", one, fr * Transform3D(Basis(Vector3.BACK, 0.04), Vector3(0, 1.025, -deep - 0.222)))
		k.pop()
		var F := f
		leaf.append(z.leaves("Lodge_in_%d" % i, fr * Transform3D(Basis.IDENTITY, Vector3(w * 0.5, 0.0, -deep + 0.012 * f)), w * 2.0, h, func(q: Cd, _s: float) -> void:
			q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(F, F, 1.0)), Vector3(LEAF * F * 0.5, 0.0, 0.0)))
			_leaf(q, 1.0, true)
			q.pop(), {"one": true, "way": -1.0, "full": 1.95 - 0.22 * i, "speed": 0.8, "when": func() -> bool: return NEVER}))
		deep += 0.36
		f = next
	z.use(fr * Vector3(0, 1.15, 0.0), "Try the door", func() -> bool:
		for i in 3:
			if not leaf[i]["want"]:
				leaf[i]["want"] = true
				return true
		for i in 3:
			leaf[i]["want"] = false
		return true, {"reach": 1.7})
	z.thing({"id": "harem.lodge.again", "p": fr * Vector3(0, 1.15, 0.0), "kind": "use", "reach": 1.7})
	z.thing({"id": "harem.lodge.nail", "p": fr * Vector3(0, 1.0, -0.9), "kind": "take", "reach": 1.9, "nodes": [nail]})


# ------------------------------------------------------------------ who sleeps behind eight of them
static func _north(z: Node3D, k: Cd, r: Dictionary) -> void:
	var fr := Transform3D(Basis.IDENTITY, Vector3(X0, 0.0, FRONT))
	var L := X1 - X0
	var pairs := [1.91, 5.43, 8.07, 11.59]
	var holes: Array = []
	for c: float in pairs:
		holes.append(PackedVector2Array([v2(c - PITCH, 0.0), v2(c + PITCH, 0.0), v2(c + PITCH, TALL + 0.012), v2(c - PITCH, TALL + 0.012)]))
	k.push(fr)
	k.skin(WOOD, 0.0, L, 0.0, HEAD, holes)
	k.skin(LIME, 0.0, L, HEAD, HIGH, [])
	_head(k, L)
	for s: float in _row(0.15, 15):
		var bed := false
		for c: float in pairs:
			bed = bed or absf(s - c) < PITCH
		k.put(_bay(k, not bed), Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.0)))
		k.put(Parts.soot(k, true, 2.10), Transform3D(Basis.IDENTITY, Vector3(s, FLAME.y, 0.006)))
	k.sol_box(0.0, 0.0, -1.15, L, HIGH, -0.02)
	for i in 4:
		var c: float = pairs[i]
		k.push(Transform3D(Basis.IDENTITY, Vector3(c, 0.0, 0.0)))
		_berth(k, i)
		z.bed(Vector3(0.0, 0.58, -0.60), Vector3(1.0 if i % 2 else -1.0, 0, 0), {"shut": i != 2})
		k.pop()
		var d: Dictionary = z.leaves("Berth%d" % i, fr * Transform3D(Basis.IDENTITY, Vector3(c, 0.0, 0.012)), PITCH * 2.0 - 0.01, TALL, func(q: Cd, s: float) -> void:
			q.push(Transform3D(Basis.IDENTITY, Vector3(-s * PITCH * 0.5, 0.0, 0.0)))
			_leaf(q, -s, true)
			q.pop(), {"way": -1.0, "full": [1.92, 1.92, 1.25, 1.92][i], "speed": 0.8, "stay": i == 2, "when": func() -> bool: return NEVER})
		z.use(fr * Vector3(c, 1.15, 0.0), "Try the door", func() -> bool:
			d["want"] = not d["want"]
			return true, {"reach": 1.7})
		z.thing({"id": "harem.lodge.bed.%d" % (i + 1), "p": fr * Vector3(c, 0.75, -0.3), "kind": "sit", "reach": 2.0})
		z.omni(fr * Vector3(c + 0.66, 1.42, -0.62), WARM, 0.42, 2.6, {"role": "eve", "by": 0.55 if i == 2 else 0.0, "gi": 0.8, "fog": 0.0, "shadow": i == 2})
	k.pop()
	Rooms._shade(z, L, HIGH, Cd.wall_frame(r["poly"][0], r["poly"][1], r["c"], 0.0), [])


## a bed in a cupboard: as long as a man if he is not a tall one
static func _berth(k: Cd, i: int) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.03)))
	var a := 1.02
	var d := 1.05
	k.quad("wd.#8f8672", Vector3(-a, 0.5, -d), Vector3(a, 0.5, -d), Vector3(a, TALL + 0.05, -d), Vector3(-a, TALL + 0.05, -d), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.quad("wd.#8f8672", Vector3(s * a, 0.5, 0), Vector3(s * a, 0.5, -d), Vector3(s * a, TALL + 0.05, -d), Vector3(s * a, TALL + 0.05, 0), Vector3(-s, 0, 0))
		k.quad(WOOD, Vector3(s * a, 0.0, 0.0), Vector3(s * PITCH, 0.0, 0.0), Vector3(s * PITCH, TALL + 0.05, 0.0), Vector3(s * a, TALL + 0.05, 0.0), Vector3.FORWARD)
	k.quad("wd.#8f8672", Vector3(-a, TALL + 0.04, 0), Vector3(a, TALL + 0.04, 0), Vector3(a, TALL + 0.04, -d), Vector3(-a, TALL + 0.04, -d), Vector3.DOWN)
	k.bx(WOOD, -a, 0.0, -0.10, a, 0.56, -0.05, 0.008, "newb")
	for s: float in [-0.48, 0.48]:      # (two drawers under it)
		k.bx(WOOD, s - 0.36, 0.09, -0.052, s + 0.36, 0.40, -0.038, 0.006, "n")
		k.lathe_z("iron", Vector3(s, 0.25, -0.038), 0.020, 0.020, 12)
	k.quad("wd.#8f8672", Vector3(-a, 0.42, -0.08), Vector3(a, 0.42, -0.08), Vector3(a, 0.42, -d), Vector3(-a, 0.42, -d), Vector3.UP)
	var h := -1.0 if i % 2 else 1.0
	k.put(Parts.cushion(k, "mu.cm", 1.98, 0.90, 0.15, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.42, -0.57)))
	k.put(Parts.cushion(k, ["wo.#4b2320", "wo.#39424a", "wo.#4a4334", "wo.#2e2a28"][i], 1.36, 0.92, 0.075, "wo.#2a2624"), Transform3D(Basis.IDENTITY, Vector3(-h * 0.28, 0.555, -0.57)))
	k.put(Parts.pillow(k, "mu.wh", 0.60, 0.38, 0.12), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05 * i), Vector3(h * 0.77, 0.56, -0.57)))
	k.bx(WOOD, 0.30, 1.32, -d, 0.98, 1.345, -d + 0.20, 0.003, "n")
	k.put(Winter._light(k), Transform3D(Basis.IDENTITY, Vector3(0.66, 1.345, -d + 0.10)))
	match i:
		0:
			for b in 4:
				k.bx(["le.#241f1b", "le.#4a2018", "le.#3a3427", "le.#241f1b"][b], 0.34 + 0.040 * b, 1.345, -d + 0.03, 0.375 + 0.040 * b, 1.52 + 0.012 * (b % 3), -d + 0.16, 0.003)
		1:
			k.put(Parts.cup(k, "cu.#3b3733", 0.08), Transform3D(Basis.IDENTITY, Vector3(0.42, 1.345, -d + 0.10)))
		2:      # one of them carves chessmen that nobody has asked him for
			for b in 5:
				k.lathe_at("horn", v2(0.35 + 0.045 * b, -d + 0.09), PackedVector2Array([v2(0.012, 1.345), v2(0.012, 1.350), v2(0.006, 1.360), v2(0.005, 1.375 + 0.004 * b), v2(0.009, 1.382 + 0.004 * b), v2(0.0, 1.392 + 0.004 * b)]), 10)
		3:
			k.bx("wo.#4a4334", 0.33, 1.345, -d + 0.03, 0.50, 1.385, -d + 0.17, 0.010)
	k.pop()


# ------------------------------------------------------------------ the floor, the table, the ring
static func _runner(k: Cd) -> void:
	var a := 0.55
	var y := 0.010
	var x0 := 7.6
	var L := [PackedVector2Array([v2(X1 - 0.02, -19.0 - a), v2(X1 - 0.02, -19.0 + a), v2(15.0 + a, -19.0 + a), v2(15.0 + a, Z1 + 0.02), v2(15.0 - a, Z1 + 0.02), v2(15.0 - a, -19.0 + a), v2(x0 + a, -19.0 + a), v2(x0 + a, Z1 + 0.02), v2(x0 - a, Z1 + 0.02), v2(x0 - a, -19.0 - a)])]
	k.flat(WINE, L[0], y, true)
	for q: Array in [[0.055, 0.075], [0.105, 0.150]]:
		k.band("rp.#8c7a58" if float(q[0]) < 0.08 else "rp.#1f1513", Cd.inset(L[0], q[0]), Cd.inset(L[0], q[1]), y + 0.0015, true)


static func _table(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, TABLE))
	var W := 1.45
	k.bx("wal", -W, 0.735, -0.48, W, 0.778, 0.48, 0.007, "")
	k.bx("wal", -W + 0.10, 0.655, -0.40, W - 0.10, 0.735, 0.40, 0.004, "t")
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.lathe_at("wal", v2(s * (W - 0.16), t * 0.34), PackedVector2Array([v2(0.032, 0.0), v2(0.044, 0.03), v2(0.030, 0.07), v2(0.030, 0.13), v2(0.052, 0.20), v2(0.056, 0.34), v2(0.032, 0.52), v2(0.046, 0.56), v2(0.046, 0.66)]), 16)
		k.bx("wal", s * (W - 0.16) - 0.022, 0.085, -0.34, s * (W - 0.16) + 0.022, 0.125, 0.34, 0.004)
	k.bx("wal", -W + 0.16, 0.085, -0.022, W - 0.16, 0.125, 0.022, 0.004)
	k.sol_box(-W, 0.0, -0.48, W, 0.78, 0.48)
	# the ring
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(-0.72, 0.785, -0.04)))
	var ring := PackedVector3Array()
	for i in 49:
		ring.append(Vector3(cos(TAU * i / 48.0) * 0.135, 0.004, sin(TAU * i / 48.0) * 0.135))
	k.tube("iron", ring, 0.0065, 8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 54:
		var a := TAU * i / 54.0
		k.put(_key(k), Transform3D(Basis(Vector3.UP, -a - PI * 0.5 + rng.randf_range(-0.10, 0.10)) * Basis(Vector3.RIGHT, -PI * 0.5 + 0.03) * Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(cos(a) * 0.140, 0.004 + 0.007 * (i % 3), sin(a) * 0.140)))
	k.pop()
	# the book, a bell, a cup, what he writes with
	k.push(Transform3D(Basis(Vector3.UP, -0.05), Vector3(0.10, 0.778, 0.13)))
	k.bx("le.#241f1b", -0.29, 0.0, -0.19, 0.29, 0.008, 0.19, 0.002, "b")
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for j in 2:
			var row := PackedVector3Array()
			for i in 9:
				var t := i / 8.0
				row.append(Vector3(s * 0.28 * t, 0.010 + 0.020 * sin(PI * pow(t, 0.6)) * (1.0 - 0.35 * t), -0.18 + 0.36 * j))
			rows.append(row)
		k.sheet("page.b", rows, false, -s, true)
		for i in 17:
			var w := -0.150 + 0.0185 * i
			if s > 0.0 and i > 9:
				break
			k.flat("cu.bk", Cd.rect2(minf(s * 0.05, s * (0.17 + 0.012 * ((i * 5) % 6))), w, maxf(s * 0.05, s * (0.17 + 0.012 * ((i * 5) % 6))), w + 0.0018), 0.0335, true)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.62, 0.778, -0.14)))
	k.lathe("bron", PackedVector2Array([v2(0.052, 0.0), v2(0.054, 0.008), v2(0.040, 0.030), v2(0.033, 0.062), v2(0.018, 0.078), v2(0.008, 0.082), v2(0.008, 0.10), v2(0.014, 0.115), v2(0.012, 0.150), v2(0.0, 0.158)]), 22)
	k.pop()
	k.put(Parts.cup(k, "cu.#3b3733", 0.08), Transform3D(Basis.IDENTITY, Vector3(1.10, 0.778, 0.20)))
	k.lathe_at("gz.#143e46", v2(0.52, 0.12), PackedVector2Array([v2(0.030, 0.778), v2(0.032, 0.808), v2(0.012, 0.820), v2(0.013, 0.830), v2(0.0, 0.824)]), 14)
	k.tube("mu.cm", PackedVector3Array([Vector3(0.58, 0.782, 0.22), Vector3(0.52, 0.786, 0.28), Vector3(0.45, 0.783, 0.33)]), [0.0008, 0.0022, 0.0035], 5, true)
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, PI + 0.12), Vector3(0.06, 0.0, 0.92)))
	# the lamp: a hood of blackened copper over a flame, and it hangs low
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.10, 0.0, 0.0)))
	k.tube("fe", PackedVector3Array([Vector3(0, HIGH - 0.32, 0), Vector3(0, 2.34, 0)]), 0.006, 6)
	var pan := k.piece("lodge_pan", 60.0)
	k.shadeless("lodge_pan")
	k.put("lodge_pan", Transform3D.IDENTITY)
	k.lathe("fe", PackedVector2Array([v2(0.300, 1.985), v2(0.304, 1.990), v2(0.215, 2.115), v2(0.105, 2.215), v2(0.060, 2.250), v2(0.055, 2.330), v2(0.0, 2.345)]), 36)
	k.lathe("goldk", PackedVector2Array([v2(0.0, 2.245), v2(0.052, 2.240), v2(0.100, 2.208), v2(0.210, 2.108), v2(0.298, 1.986)]), 36)
	pan.lathe("brass", PackedVector2Array([v2(0.0, 1.995), v2(0.030, 2.000), v2(0.040, 2.022), v2(0.020, 2.040), v2(0.0, 2.042)]), 18)
	for i in 3:
		var a := TAU * i / 3.0
		pan.tube("fe", PackedVector3Array([Vector3(cos(a) * 0.036, 2.022, sin(a) * 0.036), Vector3(cos(a) * 0.235, 2.085, sin(a) * 0.235)]), 0.0025, 5)
	pan.lathe("g.flame", PackedVector2Array([v2(0.0, 2.040), v2(0.011, 2.058), v2(0.011, 2.076), v2(0.005, 2.104), v2(0.0, 2.126)]), 10)
	k.pop()
	k.pop()
	var F := TABLE + Vector3(-0.10, 2.07, 0.0)
	z.spot(F, F - Vector3(0, 2.0, 0), WARM, 6.0, 7.5, 58.0, {"shadow": true, "att": 1.0, "gi": 1.8, "fog": 1.6, "edge": 0.35, "flick": 0.25, "size": 0.03, "name": "OverTheKeys"})
	_tally(z, k)
	z.thing({"id": "harem.lodge.keys", "p": TABLE + Vector3(-0.72, 0.85, 0.0), "kind": "take", "reach": 2.2})
	z.thing({"id": "harem.lodge.book", "p": TABLE + Vector3(0.10, 0.85, 0.13), "kind": "read", "reach": 2.2})
	z.thing({"id": "harem.lodge.bell", "p": TABLE + Vector3(0.62, 0.9, -0.14), "kind": "use", "reach": 2.0})
	z.use(TABLE + Vector3(0.62, 0.9, -0.14), "Ring", func() -> bool:
		if z.host != null:
			z.host.sound("bell_small", z.to_global(TABLE + Vector3(0.62, 0.9, -0.14)), 0.8)
		return true, {"reach": 1.6})


## a key: hung by its bow at the origin, a hand long, its bit to +x
static func _key(k: Cd) -> String:
	var nm := "lodge_key"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var bow := PackedVector3Array()
	for i in 15:
		bow.append(Vector3(sin(TAU * i / 14.0) * 0.013, -0.013 + cos(TAU * i / 14.0) * 0.015, 0.0))
	p.tube("iron", bow, 0.0026, 5)
	p.tube("iron", PackedVector3Array([Vector3(0, -0.028, 0), Vector3(0, -0.118, 0)]), 0.0036, 6, true)
	p.bx("iron", 0.0, -0.113, -0.0016, 0.019, -0.094, 0.0016, 0.0)
	p.bx("iron", 0.0, -0.090, -0.0016, 0.013, -0.084, 0.0016, 0.0)
	return nm


## who is in: a frame with a wire for every kinship, and on the wires a tag for everybody. One side of it is bone, the other black. Whoever goes out turns themselves over
static func _tally(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.25), Vector3(17.6, 0.0, -16.0)))
	var W := 0.86
	for s: float in [-1.0, 1.0]:
		k.bx("wal", s * W - 0.030, 0.0, -0.030, s * W + 0.030, 2.02, 0.030, 0.005, "b")
		k.bx("wal", s * W - 0.035, 0.0, -0.26, s * W + 0.035, 0.06, 0.26, 0.010, "b")
	for y: float in [0.56, 1.94]:
		k.bx("wal", -W, y - 0.030, -0.022, W, y + 0.030, 0.022, 0.004, "ew")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1217
	for j in 19:
		var y := 1.855 - 0.066 * j
		k.tube("fe", PackedVector3Array([Vector3(-W, y, 0), Vector3(W, y, 0)]), 0.0016, 4)
		var x := -W + 0.060
		var n := 0
		while x < W - 0.06 and n < 26 - (j * 7) % 5:
			var out := rng.randf() < 0.23
			var lean := rng.randf_range(-0.10, 0.10)
			for f: float in [1.0, -1.0]:
				var key := "pt.#b9ab8c" if (f > 0.0) != out else "pt.#1d1a18"
				var u := Vector3(cos(lean), 0.0, sin(lean)) * 0.0205
				var o := Vector3(x, y - 0.018, 0.0) + Vector3(-u.z, 0, u.x) * f * 0.07
				k.quad(key, o - u + Vector3(0, -0.026, 0), o + u + Vector3(0, -0.026, 0), o + u + Vector3(0, 0.026, 0), o - u + Vector3(0, 0.026, 0), Vector3(-sin(lean), 0, cos(lean)) * f)
			x += 0.0455 + (0.05 if rng.randf() < 0.11 else 0.0)
			n += 1
	k.sol_box(-W - 0.04, 0.0, -0.10, W + 0.04, 2.0, 0.10)
	k.pop()
	z.thing({"id": "harem.lodge.tally", "p": Vector3(17.6, 1.4, -16.0), "kind": "read", "reach": 2.4})
