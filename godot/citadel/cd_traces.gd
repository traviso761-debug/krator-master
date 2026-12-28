extends RefCounted
## WHAT PEOPLE LEAVE BEHIND: things that keep a place in the queue, a game in chalk, what children draw on the wall they are allowed, felt overshoes by the still water, a mason's
## ladder under the gap in the lime, somebody's spectacles *(p)*. Each is put down by the zone it stands in; nothing here knows where it is.
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

## the stones of the great court on which something stands and nobody (tools/places.py `stones` has the others): their number -> what
const KEPT := {14: "basket", 23: "coat", 35: "hat", 49: "stool", 64: "jug", 73: "bundle", 79: "boots"}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## what keeps the place on a stone at p, whoever stands there looking along f
static func keeps(k: Cd, what: String, p: Vector2, f: Vector2) -> void:
	k.push(Transform3D(Basis(Vector3.UP, atan2(f.x, f.y) + 0.5 * sin(p.x * 7.0)), Vector3(p.x, 0.007, p.y)))
	match what:
		"basket":
			k.put(Shed.basket(k, "wo.#3b4a63", 0.17), Transform3D.IDENTITY)
			k.sol_cyl(Vector3.ZERO, 0.16, 0.20)
		"coat":
			k.put(Parts.folded(k, "wo.#54405a", 0.42, 0.33, 5, 0.022), Transform3D.IDENTITY)
			k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.62, 0.8)), Vector3(0.03, 0.138, -0.02)))
			k.ball("river", Vector3.ZERO, 0.046, 12, 1.0)
			k.pop()
			k.sol_box(-0.20, 0.0, -0.16, 0.20, 0.11, 0.16)
		"hat":
			k.put(Craft.hat(k, "wo.#7c2e24"), Transform3D(Basis.IDENTITY, Vector3(0, 0.014, 0)))
		"stool":
			k.put(stool(k), Transform3D.IDENTITY)
			k.sol_cyl(Vector3.ZERO, 0.15, 0.31)
		"jug":
			k.put(Parts.painted_jar(k, 0.30, "ja.b"), Transform3D.IDENTITY)
			k.sol_cyl(Vector3.ZERO, 0.10, 0.29)
		"bundle":
			k.put(bundle(k, "ab.blue"), Transform3D.IDENTITY)
			k.sol_box(-0.19, 0.0, -0.14, 0.19, 0.22, 0.14)
		_:
			k.put(Sets.boots(k, "le.#3a2a1c"), Transform3D.IDENTITY)
			k.sol_box(-0.13, 0.0, -0.14, 0.13, 0.24, 0.18)
	k.pop()


## three legs and a round of wood, a hand's breadth high: one carries it with one
static func stool(k: Cd) -> String:
	if k.has_part("stool3"):
		return "stool3"
	var p := k.piece("stool3", 40.0)
	p.lathe("wal.p", PackedVector2Array([v2(0.0, 0.285), v2(0.125, 0.285), v2(0.147, 0.294), v2(0.150, 0.312), v2(0.138, 0.320), v2(0.05, 0.313), v2(0.0, 0.311)]), 24)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		p.tube("wal.p", PackedVector3Array([Vector3(cos(a) * 0.075, 0.290, sin(a) * 0.075), Vector3(cos(a) * 0.150, 0.0, sin(a) * 0.150)]), [0.017, 0.012], 8, true)
	return "stool3"


## a bale: a chest's worth of things in a cloth sewn shut, corded twice across and once along. Broad w, deep d, high h, and it gives a little where one sits on it
static func bale(k: Cd, key: String, w: float, d: float, h: float) -> String:
	var nm := "bale_%s_%d_%d_%d" % [key.replace(".", "_").replace("#", ""), roundi(w * 100), roundi(d * 100), roundi(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var prof := [[0.0, 0.84], [0.03, 0.93], [0.16, 1.02], [0.45, 1.05], [0.74, 1.01], [0.91, 0.91], [0.985, 0.74], [1.0, 0.44], [0.985, 0.0]]
	var at := func(a: float, y: float, wide: float, off: float) -> Vector3:
		var c := cos(a)
		var s := sin(a)
		var e := pow(pow(absf(c), 5.0) + pow(absf(s), 5.0), -0.2)
		var gives := 1.0 + 0.030 * sin(a * 3.0 + y * 9.0) + 0.018 * sin(a * 7.0 + y * 4.0)
		var low := 0.022 * smoothstep(0.8, 1.0, y) * sin(a * 2.0 + 0.8)
		return Vector3(c * e * w * 0.5 * wide * gives + c * off, (y - low) * h + (off if y > 0.95 else 0.0), s * e * d * 0.5 * wide * gives + s * off)
	var rows: Array = []
	for q: Array in prof:
		var row := PackedVector3Array()
		for i in 41:
			row.append(at.call(TAU * i / 40.0, q[0], q[1], 0.0))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	for q: Array in [[0.0, 0.26], [0.0, -0.24], [PI * 0.5, 0.0]]:      # (the cords)
		var line := PackedVector3Array()
		for half in 2:
			for j in prof.size():
				var g: Array = prof[j if half == 0 else prof.size() - 1 - j]
				if half == 1 and j == 0:
					continue
				var a := PI * 0.5 + PI * half + (0.0 if q[0] < 0.1 else PI * 0.5)
				var c: Vector3 = at.call(a, g[0], g[1], 0.004)
				line.append(c + (Vector3(w * float(q[1]) * (0.94 + 0.05 * float(g[1])), 0, 0) if q[0] < 0.1 else Vector3.ZERO))
		p.tube("rope", line, 0.0065, 6)
	p.settle()
	return nm


## all that one has with one, in a cloth with its corners knotted over it
static func bundle(k: Cd, key: String) -> String:
	var nm := "bundle_" + key.replace(".", "_").replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rows: Array = []
	for q: Array in [[0.0, 0.60], [0.004, 0.90], [0.045, 1.03], [0.110, 1.02], [0.165, 0.86], [0.196, 0.56], [0.212, 0.24], [0.222, 0.10]]:
		var row := PackedVector3Array()
		for i in 49:
			var a := TAU * i / 48.0
			var c := cos(a)
			var s := sin(a)
			var e := pow(pow(absf(c), 3.0) + pow(absf(s), 3.0), -1.0 / 3.0)
			var y: float = q[0]
			var up := smoothstep(0.07, 0.20, y)      # (drawn together toward the knot: folds)
			var w: float = float(q[1]) * e * (1.0 + 0.10 * up * sin(a * 8.0 + 0.6) + 0.03 * sin(a * 3.0 + y * 20.0))
			row.append(Vector3(c * 0.195 * w, y, s * 0.145 * w))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	p.push(Transform3D(Basis.from_scale(Vector3(1.25, 0.85, 0.9)), Vector3(0, 0.232, 0)))
	p.ball(key, Vector3.ZERO, 0.028, 12, 1.0)
	p.pop()
	for q: Array in [[0.35, 0.150, 0.048], [1.95, 0.105, 0.040], [3.55, 0.165, 0.050], [5.0, 0.115, 0.042]]:      # its four corners, lying down on it
		var d := v2(cos(q[0]), sin(q[0]))
		var strip: Array = []
		for i in 8:
			var t := i / 7.0
			var w: float = float(q[2]) * (0.35 + 1.1 * t - 1.35 * t * t)
			var out := d * (0.018 + float(q[1]) * t)
			var y := 0.236 + 0.018 * sin(PI * minf(1.0, t * 1.6)) - 0.075 * t * t
			var row := PackedVector3Array()
			for j in 5:
				var u := (j - 2) / 2.0
				row.append(Vector3(out.x - d.y * w * u, y + 0.008 * (1.0 - u * u), out.y + d.x * w * u))
			strip.append(row)
		p.sheet(key, strip, false, -1.0, true)
	return nm


## a hopping game in chalk, from a on along the way d: ten squares less one, and a flat stone in the seventh
static func hop(z: Node3D, k: Cd, id: String, a: Vector2, d: Vector2, y := 0.014) -> void:
	var r := v2(-d.y, d.x)
	var P := func(u: float, v: float) -> Vector3: return Vector3(a.x + r.x * u + d.x * v, y, a.y + r.y * u + d.y * v)
	k.piece_of("chalk.hop", P.call(-0.75, 0.0), P.call(0.75, 0.0), P.call(0.75, 4.3), P.call(-0.75, 4.3), Rect2(0, 0, 1, 1))
	k.push(Transform3D(Basis(Vector3.UP, 0.8) * Basis.from_scale(Vector3(1.0, 0.30, 0.78)), (P.call(0.27, 2.03) as Vector3) + Vector3(0, 0.004, 0)))
	k.ball("river", Vector3.ZERO, 0.048, 12, 1.0)
	k.pop()
	z.thing({"id": id, "p": P.call(0.0, 2.1), "kind": "look", "reach": 2.8})


## what children have drawn, 5.2 m of it and as high as they reach: k's frame is the wall's, x from its left end, y up, z into the room
static func kids(k: Cd, x: float, y: float, z := 0.004) -> void:
	k.piece_of("chalk.kids", Vector3(x, y, z), Vector3(x + 5.2, y, z), Vector3(x + 5.2, y + 1.15, z), Vector3(x, y + 1.15, z), Rect2(0, 0, 1, 1))


## a tray on the floor with ten pairs of felt overshoes, all of one size, and one more beside it, toes to where one goes. Its middle is k's origin, its open side +z; side: where the one pair stands
static func felts(k: Cd, side := 1.0) -> void:
	k.bx("wal", -0.56, 0.0, -0.31, 0.56, 0.022, 0.31, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx("wal", s * 0.55 - 0.011, 0.0, -0.32, s * 0.55 + 0.011, 0.085, 0.32, 0.004)
		k.bx("wal", -0.56, 0.0, s * 0.31 - 0.011, 0.56, 0.085 if s < 0.0 else 0.052, s * 0.31 + 0.011, 0.004)
	var big := Vector3(0.92, 1.25, 1.04)
	for j in 10:
		var x := -0.428 + 0.214 * (j % 5)
		var lie := Basis(Vector3.UP, PI + 0.10 * sin(j * 2.7)).scaled(big)
		k.put(Sets.slippers(k, "felt.b" if j % 4 else "felt.m"), Transform3D(lie, Vector3(x, 0.024, -0.155 + 0.305 * (j / 5) + 0.012 * sin(j * 5.0))))
	k.put(Sets.slippers(k, "felt.b"), Transform3D(Basis(Vector3.UP, 0.62 * side).scaled(big), Vector3(0.80 * side, 0.002, 0.42)))
	k.sol_box(-0.57, 0.0, -0.33, 0.57, 0.12, 0.33)


## a ladder against the wall (k's frame: the wall at z 0, the room +z), and under it the mason's bucket: the lime in it has set, and the trowel with it
static func mason(k: Cd, high := 2.75) -> void:
	k.put(Craft.ladder(k, high, 0.66), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.70)))
	k.sol_hull(PackedVector3Array([Vector3(-0.25, 0, 0.74), Vector3(0.25, 0, 0.74), Vector3(-0.25, 0, 0.60), Vector3(0.25, 0, 0.60), Vector3(-0.25, high, 0.08), Vector3(0.25, high, 0.08), Vector3(-0.25, high, 0.0), Vector3(0.25, high, 0.0)]))
	k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(0.52, 0.0, 0.62)))
	k.lathe("stave", PackedVector2Array([v2(0.0, 0.015), v2(0.13, 0.015), v2(0.13, 0.0), v2(0.145, 0.0), v2(0.175, 0.32), v2(0.158, 0.32), v2(0.150, 0.20)]), 22)
	for y: float in [0.06, 0.25]:
		k.lathe("iron", PackedVector2Array([v2(0.143 + 0.094 * y, y - 0.014), v2(0.152 + 0.094 * y, y - 0.012), v2(0.152 + 0.094 * y, y + 0.012), v2(0.146 + 0.094 * y, y + 0.014)]), 22)
	var top: Array = []      # the lime: it has shrunk from the staves as it dried
	for q: Array in [[0.146, 0.215], [0.140, 0.238], [0.085, 0.246], [0.0, 0.242]]:
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			row.append(Vector3(cos(a) * float(q[0]), float(q[1]) + 0.006 * sin(a * 3.0 + float(q[0]) * 40.0), sin(a) * float(q[0])))
		top.append(row)
	k.sheet("lime.c", top, true, -1.0)
	k.tube("iron", PackedVector3Array([Vector3(-0.172, 0.29, 0), Vector3(-0.19, 0.20, 0.07), Vector3(-0.09, 0.115, 0.185), Vector3(0.09, 0.115, 0.185), Vector3(0.19, 0.20, 0.07), Vector3(0.172, 0.29, 0)]), 0.006, 6)
	k.push(Transform3D(Basis.from_euler(Vector3(0.16, 0.5, -0.13)), Vector3(0.02, 0.215, -0.02)))      # the trowel, its point down
	k.plate("steel", PackedVector2Array([v2(0.0, -0.05), v2(0.052, 0.085), v2(-0.052, 0.085)]), 0.0012, {"back": -0.0012})
	k.tube("steel", PackedVector3Array([Vector3(0, 0.08, 0), Vector3(0, 0.115, 0.012), Vector3(0, 0.150, 0.0)]), 0.0055, 7)
	k.tube("wal.p", PackedVector3Array([Vector3(0, 0.145, 0), Vector3(0, 0.185, 0), Vector3(0, 0.262, 0)]), [0.011, 0.0165, 0.0135], 12, true)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.17, 0.33)
	k.pop()
	for q: Array in [[0.18, 1.02, 0.05], [0.83, 0.95, 0.035], [0.40, 1.16, 0.022], [-0.12, 0.98, 0.028]]:      # what fell while he still worked
		k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.16, 0.8)), Vector3(q[0], 0.003, q[1])))
		k.ball("lime.c", Vector3.ZERO, q[2], 10, 1.0)
		k.pop()


## a pair of spectacles, folded, lying on their arms: two rounds of horn and a bow between them
static func spectacles(k: Cd) -> String:
	if k.has_part("spectacles"):
		return "spectacles"
	var p := k.piece("spectacles", 14.0)
	for s: float in [-1.0, 1.0]:
		var c := v2(s * 0.0305, 0.0)
		var round_ := Cd.lay3(Cd.ring(28, 0.0225, c), 0.0085)
		round_.append(round_[0])
		p.tube("le.#2a180f", round_, 0.0026, 8)
		p.lathe_at("glass", c, PackedVector2Array([v2(0.0215, 0.0085), v2(0.012, 0.0096), v2(0.0, 0.0100)]), 24)
		p.tube("le.#2a180f", PackedVector3Array([Vector3(s * 0.053, 0.0085, 0.0), Vector3(s * 0.0565, 0.0070, -0.004), Vector3(s * 0.045, 0.0030, -0.0085 - 0.003 * s), Vector3(-s * 0.050, 0.0022, -0.0125 - 0.004 * s), Vector3(-s * 0.062, 0.0022, -0.0070 - 0.004 * s)]), 0.0014, 6, true)
	p.tube("le.#2a180f", Cd.bend(PackedVector3Array([Vector3(-0.0085, 0.0085, 0.004), Vector3(0.0, 0.0085, 0.0085), Vector3(0.0085, 0.0085, 0.004)]), 0.004, 5), 0.0017, 6)
	return "spectacles"
