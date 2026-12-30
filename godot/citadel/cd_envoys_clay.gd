extends RefCounted
## THE ROOM FOR YUNI (zone "envoys", in its own axes: x -3.8..5.6, z -21.0..-8.4): clay, from the floor to the holes in the roof, and all of it put on by hand. Its ceiling comes out of the
## walls in one bend and goes up seven times into seven pipes, and round each of these whoever made it has drawn four fingers through it while it was wet, ring outside ring. Across the
## room a wall that goes in and out, with two ways in it, and behind each a place to sleep. On the floor lies what the two from Yuni are making: a town

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")

const EARTH := "ad.#a49989"
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const CHAIN := 2.45                      # how wide the two ways are; they have the line of a chain that hangs, turned over
const COINS := [[-1.9, -16.2, 0.30], [0.3, -15.3, 0.22], [1.6, -16.6, 0.34], [3.5, -15.6, 0.26], [4.6, -16.7, 0.18], [-2.9, -14.8, 0.17], [2.4, -14.6, 0.16]]
const X0 := -3.8
const X1 := 5.6
const ZW := -17.25                       # the wall with the ways
const Z0 := -21.0
const Z1 := -8.4
const BASE := 4.28
const EYE := 5.0
const T := Vector2(0.55, -13.2)          # the town


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func chain(w: float, h: float, n := 14) -> PackedVector2Array:
	var l := PackedVector2Array()
	for i in n + 1:
		var t := i / float(n) * 2.0 - 1.0
		l.append(v2(t * w * 0.5, h * (1.0 - (cosh(2.1 * t) - 1.0) / (cosh(2.1) - 1.0))))
	return l


## the ceiling's height over this place: it bends down to the walls, and up to the holes
static func high(x: float, w: float) -> float:
	var a := 1.0 - clampf(minf(x - X0, X1 - x) / 1.15, 0.0, 1.0)
	var b := 1.0 - clampf(minf(w - ZW, Z1 - w) / 1.15, 0.0, 1.0)
	var low := BASE - 1.05 * minf(1.25, a * a + b * b)
	var no := 1.0
	for q: Array in COINS:
		no *= 1.0 - exp(-pow(maxf(0.0, v2(x - float(q[0]), w - float(q[1])).length() - float(q[2])) / (0.30 + 0.6 * float(q[2])), 1.35))
	return lerpf(EYE, low, no)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.school", {"floor": {"key": "clay.red"}, "bands": [[0.0, 0.34, "ad.#3f2c23", 0.0], [0.34, 0.40, "ad.#2a2420", 0.004], [0.40, 1.98, "yuni.w", 0.0], [1.98, 2.04, "ad.#2a2420", 0.004], [2.04, 99.0, EARTH]],
		"door": {"g": {"head": "flat", "orders": [], "rev": EARTH, "sill": "clay.red"}}, "ceil": {"k": "none"}})
	_ceiling(z, k, r)
	_ways(z, k)
	# jars let into the floor along the east wall; shelves grown out of the west one
	for i in 4:
		var h: float = [1.06, 0.78, 1.18, 0.92][i]
		var c := Vector3(4.98 - 0.16 * (i % 2), -0.27 * h, -14.55 + [0.0, 1.02, 2.30, 3.42][i])
		k.put(_store(k, h, ["ad.#57443a", "ad.#978b77", "ad.#36302c", "ad.#5d4236"][i], i), Transform3D(Basis(Vector3.UP, i * 1.1), c))
		k.sol_cyl(Vector3(c.x, 0.0, c.z), 0.36 * h, 0.72 * h)
	Sets.on(z, r, 3, func(L: float) -> void:
		for i in 3:
			var x := -L * 0.5 + 6.3 + 1.75 * i
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.0, 0.0)))
			var o := chain(1.05, 1.15, 10)
			k.plate("ad.#6d5136", o, 0.006)
			k.mould(EARTH, o, PackedVector2Array([v2(0.0, 0.0), v2(0.015, 0.07), v2(0.06, 0.12), v2(0.13, 0.12), v2(0.21, 0.06), v2(0.27, 0.0)]), false, 0.3)
			k.bx(EARTH, -0.62, -0.10, 0.0, 0.62, 0.0, 0.32, 0.05)
			for q in 3:
				var h: float = [0.34, 0.24, 0.42][(q + i) % 3]
				k.put(Parts.jar(k, h, ["ad.#583f33", "ad.#988b75", "ad.#322d29"][(q + i * 2) % 3], "ad.#40342b"), Transform3D(Basis.IDENTITY, Vector3(-0.32 + 0.32 * q, 0.0, 0.16)))
			k.pop())
	_town(z, k)
	# what they came with: by the wall two bundles, a bed rolled up in each, with a hat on the one that lies; a can one boils tea in; boots before the bed, where they have been stepped out of
	k.put(_swag(k), Transform3D(Basis(Vector3.UP, 0.08) * Basis(Vector3.BACK, PI * 0.5), Vector3(-3.02, 0.178, -16.80)))
	k.put(_swag(k), Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, -0.16), Vector3(-3.50, 0.462, -16.98)))
	k.put(Craft.hat(k, "le.#3a2416"), Transform3D(Basis(Vector3.UP, 1.1) * Basis(Vector3.BACK, 0.10), Vector3(-2.90, 0.352, -16.79)))
	k.put(Sets.boots(k, "le.#4a3220"), Transform3D(Basis(Vector3.UP, 0.22), Vector3(3.72, 0.0, -17.62)))
	k.put(Sets.boots(k, "le.#2e2119"), Transform3D(Basis(Vector3.UP, -0.35), Vector3(-1.02, 0.0, -17.60)))
	k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(-2.38, 0.0, -16.52)))
	k.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(0.070, 0.0), v2(0.076, 0.006), v2(0.076, 0.150), v2(0.079, 0.155), v2(0.073, 0.156), v2(0.071, 0.020), v2(0.0, 0.018)]), 22)
	k.lathe("sootw", PackedVector2Array([v2(0.0765, 0.004), v2(0.0768, 0.052)]), 22)
	k.tube("iron", PackedVector3Array([Vector3(-0.078, 0.140, 0), Vector3(-0.080, 0.170, 0.016), Vector3(-0.054, 0.225, 0.040), Vector3(0.0, 0.246, 0.050), Vector3(0.054, 0.225, 0.040), Vector3(0.080, 0.170, 0.016), Vector3(0.078, 0.140, 0)]), 0.0026, 5)
	k.pop()
	z.omni(Vector3(T.x + 0.1, 2.0, T.y + 0.3), WARM, 0.8, 8.5, {"role": "eve", "by": 0.0, "gi": 1.4, "fog": 0.3})
	var top := high(T.x + 0.1, T.y + 0.3)
	k.put(Parts.gourd_lamp(k, 1.5, top - 1.95), Transform3D(Basis.IDENTITY, Vector3(T.x + 0.1, top, T.y + 0.3)))
	z.probe(Vector3(0.9, 2.4, -14.7), Vector3(9.6, 5.2, 12.8), {"interior": true, "box": true, "off": Vector3(0, -0.6, 2.0)})
	z.thing({"id": "envoys.school.town", "p": Vector3(T.x, 0.4, T.y), "kind": "look", "reach": 2.8})
	z.thing({"id": "envoys.school.wall", "p": Vector3(0.9, 1.5, -17.0), "kind": "look", "reach": 2.8})
	z.thing({"id": "envoys.school.paint", "p": Vector3(5.6, 1.3, -10.6), "kind": "look", "reach": 2.8})
	z.thing({"id": "envoys.school.ceiling", "p": Vector3(0.6, 3.6, -13.6), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.school.coins", "p": Vector3(0.6, 0.2, -10.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "envoys.school.jars", "p": Vector3(4.9, 0.7, -12.7), "kind": "open", "reach": 2.0})


## a bed that has been rolled up in canvas, and two straps round it (upright, its middle at the origin)
static func _swag(k: Cd) -> String:
	if k.has_part("env_swag"):
		return "env_swag"
	var p := k.piece("env_swag", 40.0)
	var rows: Array = []
	for q: Array in [[-0.455, 0.150], [-0.462, 0.163], [-0.450, 0.172], [-0.30, 0.173], [-0.215, 0.158], [-0.13, 0.173], [0.0, 0.176], [0.13, 0.172], [0.215, 0.157], [0.30, 0.174], [0.448, 0.171], [0.460, 0.162], [0.452, 0.149]]:
		var row := PackedVector3Array()
		for i in 41:
			var a := TAU * i / 40.0
			var r := float(q[1]) * (1.0 + 0.020 * sin(a * 2.0 + 0.8) + 0.010 * sin(a * 7.0 + float(q[0]) * 21.0)) + (0.013 if i < 3 or i == 40 else 0.0)      # (where the canvas ends)
			row.append(Vector3(cos(a) * r, q[0], sin(a) * r))
		rows.append(row)
	p.sheet("bu.#75684c", rows, true, -1.0)
	for s: float in [-1.0, 1.0]:      # its ends: blanket in canvas in blanket
		var coil := PackedVector3Array()
		for i in 90:
			var a := i / 89.0 * TAU * 4.2
			coil.append(Vector3(cos(a) * lerpf(0.012, 0.148, i / 89.0), s * 0.447, sin(a) * lerpf(0.012, 0.148, i / 89.0)))
		p.tube("wo.#5a2a22", coil, 0.0165, 6)
		p.face("bu.#5d523c", _disc(s * 0.440, 0.152, s), Vector3.UP * s)
	for y: float in [-0.215, 0.215]:
		p.lathe("le.#33200f", PackedVector2Array([v2(0.158, y - 0.016), v2(0.1665, y - 0.014), v2(0.1665, y + 0.014), v2(0.158, y + 0.016)]), 36)
		for i in 4:      # the buckle
			var a := [v2(-0.020, -0.022), v2(0.020, -0.022), v2(0.020, 0.022), v2(-0.020, 0.022)]
			var u: Vector2 = a[i]
			var w: Vector2 = a[(i + 1) % 4]
			p.tube("brass", PackedVector3Array([Vector3(u.x, y + u.y, 0.170), Vector3(w.x, y + w.y, 0.170)]), 0.0026, 5, true)
	return "env_swag"


static func _disc(y: float, r: float, s: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in 24:
		var a := TAU * i / 24.0 * s
		l.append(Vector3(cos(a) * r, y, sin(a) * r))
	return l


static func _ceiling(z: Node3D, k: Cd, r: Dictionary) -> void:
	var l := PackedVector3Array()
	for q: Array in COINS:
		l.append(Vector3(q[0], q[1], q[2]))
	var m: ShaderMaterial = z.mats.mat("comb.y")
	m.set_shader_parameter("at", l)
	m.set_shader_parameter("n", l.size())
	# the whole of it in a net; round the holes that keeps out of the way ...
	var nx := 80
	var nz := 76
	var rows: Array = []
	for j in nz + 1:
		var row := PackedVector3Array()
		for i in nx + 1:
			var x := lerpf(X0, X1, i / float(nx))
			var w := lerpf(ZW, Z1, j / float(nz))
			var off := INF
			for q: Array in COINS:
				off = minf(off, v2(x - float(q[0]), w - float(q[1])).length() - float(q[2]))
			row.append(Vector3(x, 5.95 if off < 0.21 else high(x, w) + (0.03 if off < 0.44 else 0.0), w))
		rows.append(row)
	k.sheet("comb.y", rows, false, 1.0)
	# ... and there it is drawn in rings
	var st: Array = []
	for q: Array in COINS:
		var c := v2(q[0], q[1])
		var R: float = q[2]
		var by: Array = []
		for d: float in [-0.004, 0.0, 0.02, 0.05, 0.09, 0.14, 0.20, 0.27, 0.35, 0.44, 0.54]:
			var row := PackedVector3Array()
			for j in 41:
				var a := TAU * (j % 40) / 40.0
				var x := c.x + cos(a) * (R + d)
				var w := c.y + sin(a) * (R + d)
				row.append(Vector3(x, high(x, w) + (0.03 if d < 0.0 else 0.0) + (0.028 if d > 0.5 else 0.0), w))
			by.append(row)
		k.sheet("comb.y", by, true, -1.0)
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		k.lathe("pt.wh", PackedVector2Array([v2(R, 4.98), v2(R, 5.7)]), 24, 0.0, TAU, true)
		k.flat("gl.sky", Cd.ring(24, R), 5.68, false)
		k.pop()
		st.append([Vector3(c.x, 4.97, c.y), Vector3.DOWN, R, Color(1.0, 0.90, 0.74)])
	Rooms.shade_top(z, r["poly"], 5.3)
	z.stars("Coins", st, {"mid": r["c"], "floor": 0.0, "n": 4, "ap": 6.3, "top": 5.0, "half": v2(4.7, 6.3)}, {"air": 0.07, "spot": 0.17, "breath": 0.10, "kind": 3})
	z.area(Vector3(0.9, 4.16, -15.3), Vector3.DOWN, 5.6, 2.0, DAY, 0.72, 11.0, {"role": "day", "gi": 1.6, "fog": 0.2, "spec": 0.2})


## across the room a wall one would like to put one's hand on
static func _ways(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.9, 0.0, ZW)))
	var ways: Array = []
	for s: float in [-1.0, 1.0]:
		ways.append(Cd.moved(chain(CHAIN, 3.05), v2(s * 2.28, 0.0)))
	k.skin(EARTH, -4.7, 4.7, 0.0, 5.0, ways, 0.0)
	for w: PackedVector2Array in ways:
		k.mould(EARTH, w, PackedVector2Array([v2(0.0, -0.30), v2(0.0, -0.02), v2(0.03, 0.09), v2(0.10, 0.18), v2(0.22, 0.23), v2(0.36, 0.23), v2(0.52, 0.17), v2(0.66, 0.08), v2(0.78, 0.015), v2(0.86, -0.01)]), false, 0.3)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.30)))
	k.skin(EARTH, -4.7, 4.7, 0.0, 5.0, ways, 0.0)
	k.pop()
	for q: Array in [[-4.7, -3.45], [-1.10, 1.10], [3.45, 4.7]]:
		k.sol_box(q[0], 0, -0.34, q[1], 3.0, 0.12)
	var back := Z0 - ZW
	for s: float in [-1.0, 1.0]:      # the clay is raised, and warmed from the kitchen; indigo on it
		k.bx("ad.#6b5a47", s * 2.28 - 1.72, 0.0, back, s * 2.28 + 1.72, 0.44, -0.62, 0.07, "bn")
		k.sol_box(s * 2.28 - 1.72, 0, back, s * 2.28 + 1.72, 0.44, -0.62)
		k.bx("wo.#151a2c", s * 2.28 - 1.02, 0.44, back + 0.25, s * 2.28 + 1.02, 0.56, -0.85, 0.05, "b")
		k.bx("mu.cm", s * 2.28 - 1.04, 0.445, back + 0.95, s * 2.28 + 1.04, 0.575, back + 1.25, 0.04, "b")
		k.put(Parts.pillow(k, "wo.#171d33", 1.10, 0.36, 0.12), Transform3D(Basis.IDENTITY, Vector3(s * 2.28, 0.555, back + 0.60)))
		z.bed(Vector3(s * 2.28, 0.56, back + 1.38), Vector3.BACK, {"quilt": true})
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 2.28, 1.35, back + 0.01)))      # a lamp in a hollow
		k.lathe_z("ad.#6d5136", Vector3.ZERO, 0.20, 0.004, 24)
		k.mould(EARTH, Cd.ring(24, 0.20), PackedVector2Array([v2(0.0, 0.0), v2(0.02, 0.05), v2(0.07, 0.07), v2(0.13, 0.04), v2(0.17, 0.0)]), true, 0.3)
		k.pop()
		k.lathe_at("terr", v2(s * 2.28, back + 0.13), PackedVector2Array([v2(0.0, 1.20), v2(0.05, 1.20), v2(0.06, 1.23), v2(0.035, 1.26), v2(0.0, 1.25)]), 14)
		k.ball("g.flame", Vector3(s * 2.28 + 0.03, 1.275, back + 0.14), 0.010, 8, 2.2)
		# it is low in there, and round, as the inside of a jar is
		var rows: Array = []
		for j in 17:
			var v := j / 16.0
			var row := PackedVector3Array()
			for i in 25:
				var u := i / 24.0 * 2.0 - 1.0
				row.append(Vector3(s * 2.49 + u * 2.21, 2.52 + 1.0 * (1.0 - pow(absf(u), 2.6)) * (1.0 - pow(maxf(0.0, 1.0 - 1.25 * v), 2.6)), lerpf(back, -0.30, v)))
			rows.append(row)
		k.sheet(EARTH, rows, false, 1.0)
	k.bx(EARTH, -0.28, 0.0, back, 0.28, 5.0, -0.32, 0.0, "tbns")      # (between the two)
	k.pop()
	for s: float in [-1.0, 1.0]:
		z.omni(Vector3(0.9 + s * 2.28, 1.45, -20.3), WARM, 0.9, 4.6, {"role": "eve", "by": 0.7, "gi": 1.1, "fog": 0.3, "shadow": true})


## a house of theirs: a belly, a neck, a lip, and a way in as low as a sleeve. `wet`: made this morning
static func _flask(k: Cd, n: int, key: String) -> String:
	var nm := "env_flask_%d_%s" % [n, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 12.0)
	var w: float = [0.052, 0.066, 0.078, 0.060, 0.090][n]
	var h: float = [0.150, 0.125, 0.185, 0.235, 0.160][n]
	p.lathe(key, PackedVector2Array([v2(w * 0.86, -0.02), v2(w * 0.93, h * 0.10), v2(w, h * 0.27), v2(w * 0.93, h * 0.44), v2(w * 0.66, h * 0.61), v2(w * 0.41, h * 0.74), v2(w * 0.36, h * 0.86), v2(w * 0.43, h * 0.97), v2(w * 0.45, h), v2(w * 0.38, h * 1.01), v2(w * 0.31, h * 0.94)]), 14)
	p.lathe("void", PackedVector2Array([v2(w * 0.33, h * 0.95), v2(0.0, h * 0.95)]), 10)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0.0, h * 0.02, w * 0.955)))
	p.plate("void", chain(w * 0.46, h * 0.30, 8), 0.0)
	p.pop()
	for j in 3:      # and holes to look out of, up under the shoulder
		var a: float = [1.9, 3.4, 4.9][j] + n * 0.35
		p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -0.98), Vector3(sin(a), 0.0, cos(a)) * w * 0.815 + Vector3.UP * h * 0.53))
		p.plate("void", Cd.ring(7, w * 0.085), 0.0)
		p.pop()
	return nm


## a jar for corn, built up by hand from the ring of clay below: no two are the same width twice, and what they draw round them is a comb's work again
static func _store(k: Cd, h: float, key: String, n: int) -> String:
	var nm := "env_store_%d" % n
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var prof := PackedVector2Array()
	for i in 49:
		var t := i / 48.0
		var r := h * (0.17 + 0.20 * pow(sin(PI * pow(t, 0.80)), 0.85)) if t < 0.86 else h * (0.17 + 0.20 * pow(sin(PI * pow(0.86, 0.80)), 0.85)) - h * 0.05 * smoothstep(0.86, 0.93, t) + h * 0.055 * smoothstep(0.93, 1.0, t)
		if t > 0.40 and t < 0.44 or t > 0.60 and t < 0.80:
			r += 0.0035 * sin(t * h * 330.0)
		prof.append(v2(r, h * t))
	var lip := prof[-1]
	prof.append_array(PackedVector2Array([lip + v2(-0.008, 0.012), lip + v2(-0.026, 0.008), lip + v2(-0.060 * h, -0.10 * h), lip + v2(-0.050 * h, -0.16 * h)]))
	p.lathe(key, prof, 30)
	p.lathe("void", PackedVector2Array([v2(h * 0.17, h * 0.88), v2(0.0, h * 0.88)]), 18)
	if n % 2 == 0:      # a lid of the same clay with a knob, or the rag that does as well
		p.lathe(key, PackedVector2Array([v2(lip.x - 0.004, lip.y + 0.012), v2(lip.x - 0.01, lip.y + 0.026), v2(lip.x * 0.5, lip.y + 0.05), v2(0.030, lip.y + 0.060), v2(0.026, lip.y + 0.078), v2(0.036, lip.y + 0.096), v2(0.020, lip.y + 0.112), v2(0.0, lip.y + 0.115)]), 26)
	for j in 3:      # (how they are lifted)
		var a := TAU * j / 3.0
		var at := prof[36]
		p.ball(key, Vector3(cos(a) * (at.x + 0.004), at.y, sin(a) * (at.x + 0.004)), 0.030 * h, 10, 0.7)
	return nm


## grass, coiled and sewn, as they make them at home: one sits on it a hand's breadth over the floor
static func _seat(k: Cd) -> String:
	if k.has_part("env_coil"):
		return "env_coil"
	var p := k.piece("env_coil", 40.0)
	var prof := PackedVector2Array()
	for i in 5:      # up the side, a coil on a coil ...
		for j in 5:
			var a := -PI * 0.5 + PI * j / 4.0
			prof.append(v2(0.262 - 0.006 * absf(i - 2.0) + 0.016 * cos(a), 0.018 + 0.034 * i + 0.017 * sin(a)))
	for i in 8:      # ... and over the top to the middle
		for j in 4:
			var a := PI * j / 4.0
			prof.append(v2(maxf(0.0, 0.252 - 0.031 * i + 0.0155 * (cos(a) - 1.0)), 0.158 - 0.010 * sin(i * 0.42) + 0.014 * sin(a)))
	prof.append(v2(0.0, 0.158))
	p.lathe("wick", prof, 28)
	p.sol_cyl(Vector3.ZERO, 0.26, 0.17)
	return "env_coil"


## how high the earth lies on the board, there (from its middle)
static func _lie(x: float, w: float) -> float:
	return 0.115 + 0.040 * sin(x * 2.9 + 0.7) * cos(w * 2.3) + 0.026 * sin(x * 5.1 - w * 4.3) + 0.050 * exp(-((x + 0.55) * (x + 0.55) + (w + 0.2) * (w + 0.2)) * 3.0)


## half of it stands; the other half is only drawn in the sand
static func _town(z: Node3D, k: Cd) -> void:
	k.put(Parts.rug(k, "rp.#191e30", 3.4, 4.3, "rp.#101320", "mu.cm"), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.03), Vector3(T.x, 0.0, T.y)))
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(T.x, 0.0, T.y)))
	const W := 1.42
	const D := 1.02
	for s: float in [-1.0, 1.0]:      # four planks, and earth between them
		k.bx("floorw", -W - 0.03, 0.012, s * D - 0.03, W + 0.03, 0.15, s * D + 0.03, 0.006, "b")
		k.bx("floorw", s * W - 0.03, 0.012, -D + 0.03, s * W + 0.03, 0.15, D - 0.03, 0.006, "bns")
	var rows: Array = []
	for j in 25:
		var row := PackedVector3Array()
		for i in 33:
			var x := lerpf(-W + 0.03, W - 0.03, i / 32.0)
			var w := lerpf(-D + 0.03, D - 0.03, j / 24.0)
			row.append(Vector3(x, _lie(x, w), w))
		rows.append(row)
	k.sheet("ad.#a08c6f", rows, false, -1.0)
	k.sol_box(-W - 0.03, 0.0, -D - 0.03, W + 0.03, 0.20, D + 0.03)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var put: Array = []
	const WIDE := [0.052, 0.066, 0.078, 0.060, 0.090]
	# two lanes that wind, no wider than a sleeve; the houses stand as close along them as they can
	var lane := func(x: float, w: float) -> float:
		return minf(absf(w - 0.10 - 0.20 * sin(x * 2.6 + 0.4)), absf(x + 0.50 - 0.16 * sin(w * 3.4)))
	for i in 5200:
		var x := rng.randf_range(-W + 0.12, 0.62)
		var w := rng.randf_range(-D + 0.12, D - 0.12)
		if x > 0.30 + 0.24 * sin(w * 2.7 + 1.0):
			continue
		var n: int = [4, 2, 3, 0, 1][mini(4, i / 700)] if i < 3500 else rng.randi() % 2
		var a: float = float(WIDE[n]) * 1.0
		if float(lane.call(x, w)) < a + 0.022 or v2(x - 0.50, w + 0.66).length() < 0.26:
			continue
		var free := true
		for q: Array in put:
			if v2(x - float(q[0]), w - float(q[1])).length() < a + float(WIDE[q[2]]) + 0.004:
				free = false
				break
		if not free:
			continue
		put.append([x, w, n])
		k.put(_flask(k, n, ["ad.#b9a283", "ad.#a78c6a", "ad.#cbb899"][rng.randi() % 3]), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.93, 1.06)), Vector3(x, _lie(x, w), w)))
	for i in put.size():      # where two stand close there is a wall from one to the other, and behind it a yard
		for j in i:
			var a := v2(put[i][0], put[i][1])
			var b := v2(put[j][0], put[j][1])
			var gap := a.distance_to(b) - float(WIDE[put[i][2]]) - float(WIDE[put[j][2]])
			if gap < 0.040 and float(lane.call((a.x + b.x) * 0.5, (a.y + b.y) * 0.5)) > 0.03:
				k.push(Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3(a.x, _lie((a.x + b.x) * 0.5, (a.y + b.y) * 0.5), a.y)))
				k.bx("ad.#b29a7a", 0.0, -0.02, -0.007, a.distance_to(b), 0.034 + 0.018 * fposmod(i * 0.37 + j * 0.21, 1.0), 0.007, 0.003, "bew")
				k.pop()
	# what is to come: rings in the sand, where each of them will stand, and the lane between them, drawn with a stick
	var drawn: Array = []
	for i in 900:
		var x := rng.randf_range(0.34, W - 0.14)
		var w := rng.randf_range(-D + 0.12, D - 0.14)
		var a: float = [0.085, 0.072, 0.060][mini(2, i / 260)]
		if absf(w - 0.10 - 0.20 * sin(x * 2.6 + 0.4)) < a + 0.03 or v2(x - 0.50, w + 0.66).length() < 0.27 or x > W - 0.52 and w > D - 0.62:
			continue
		var free := x > 0.44 + 0.24 * sin(w * 2.7 + 1.0)
		for q: Array in drawn:
			free = free and v2(x - float(q[0]), w - float(q[1])).length() > a + float(q[2]) + 0.012
		if not free:
			continue
		drawn.append([x, w, a])
		var o := PackedVector3Array()
		for j in 21:
			var b := TAU * j / 20.0 + i
			var e := v2(x + cos(b) * a * (1.0 + 0.04 * sin(b * 3.0 + i)), w + sin(b) * a)
			o.append(Vector3(e.x, _lie(e.x, e.y) + 0.0005, e.y))
		k.tube("ad.#66533c", o.slice(0, 20), 0.0034, 4)
	for s: float in [-0.035, 0.035]:
		var o := PackedVector3Array()
		for j in 25:
			var x := lerpf(0.40, W - 0.06, j / 24.0)
			var w := 0.10 + 0.20 * sin(x * 2.6 + 0.4) + s
			o.append(Vector3(x, _lie(x, w) + 0.0005, w))
		k.tube("ad.#66533c", o, 0.0034, 4)
	# ours: square, as nothing else here is, and they have given it a tower
	var y := _lie(0.50, -0.66)
	k.push(Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.50, y, -0.66)))
	k.bx("ad.#c9bda6", -0.115, -0.03, -0.085, 0.115, 0.115, 0.085, 0.008, "b")
	k.taper("ad.#c9bda6", Cd.rect2(-0.115, -0.045, -0.035, 0.040), 0.10, Cd.rect2(-0.103, -0.034, -0.047, 0.028), 0.335, {})
	k.bx("ad.#c9bda6", -0.112, 0.335, -0.043, -0.038, 0.350, 0.037, 0.004)
	k.plate("void", Cd.moved(chain(0.036, 0.056, 8), v2(0.03, 0.0)), 0.0858)
	k.plate("void", Cd.moved(chain(0.020, 0.032, 8), v2(-0.075, 0.27)), 0.0335)
	k.pop()
	# and in the corner that is still empty their board: a lump of wet clay with thumbs in it, five houses that have to dry, a bowl of water, the stick
	k.push(Transform3D(Basis(Vector3.UP, -0.3), Vector3(W - 0.30, _lie(W - 0.30, D - 0.34) + 0.004, D - 0.34)))
	k.bx("scrub", -0.23, 0.0, -0.17, 0.23, 0.018, 0.17, 0.003)
	var lump := PackedVector2Array([v2(0.070, 0.018), v2(0.083, 0.045), v2(0.076, 0.082), v2(0.050, 0.104), v2(0.0, 0.106)])
	k.lathe_at("clay.wet", v2(-0.13, 0.02), lump, 11)
	for j in 5:
		k.put(_flask(k, [0, 1, 0, 3, 1][j], "clay.wet"), Transform3D(Basis(Vector3.UP, j * 1.9), Vector3([0.02, 0.10, 0.18, 0.05, 0.155][j], 0.036, [-0.09, -0.10, -0.08, 0.05, 0.06][j])))
	k.pop()
	k.lathe_at("terr", v2(W + 0.30, D - 0.30), PackedVector2Array([v2(0.06, 0.012), v2(0.115, 0.05), v2(0.135, 0.092), v2(0.128, 0.094), v2(0.105, 0.052), v2(0.0, 0.035)]), 26)
	k.flat("wa.trough", Cd.ring(26, 0.121, v2(W + 0.30, D - 0.30)), 0.076, true)
	k.tube("wick", PackedVector3Array([Vector3(W - 0.62, _lie(W - 0.62, 0.62) + 0.006, 0.62), Vector3(W - 0.36, _lie(W - 0.36, 0.44) + 0.006, 0.44)]), 0.0045, 6, true)
	k.pop()
	for q: Array in [[-1.55, -12.2, 0.5], [2.55, -14.3, 2.2]]:
		k.put(_seat(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.006, q[1])))
