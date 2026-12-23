extends RefCounted
## THE LONG QUIET (module I, the north point, above the Hall of Last Light): where the Withdrawn live, if that is the word. One wakes
## in the room one lay down in; the door is on the other side. Then three rooms, each less than the last: the Withdrawn's, padded, under a
## morning that has been going on for thirty years; the proxy's, the one room in the building with a worn chair in it; and forty
## metres of shut doors. Everything is upholstered against sound. The tubes still bring the State's letters, and they lie where they
## fall. The last door opens inward: only a proxy is let out, so one takes the mask off its peg and leaves as somebody else.
## Local axes: +z north, the car of the lift at z = 14; -z back toward the well, the corridor turned 60 degrees (Plan.quiet_frame).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Petitions := preload("res://sanctum/sn_z_petitions.gd")
const Servant := preload("res://sanctum/sn_servant.gd")
const Last := preload("res://sanctum/sn_z_lastlight.gd")

const CAR := Vector2(0, 14.046)
const BH := 4.8                  # the Withdrawn's room: x -6..6, z 2.1..9.6
const MR := 5.0                  # the proxy's hexagon
const MH := 4.6
const BAY := 5.0
const NB := 6
const WH := 4.5                  # the corridor's walls, and its crown
const DN := Vector2(-0.5, -0.8660254)      # through the last door, toward the well

const KEYS := ["ash", "ashd", "blk", "bas", "brz", "brzb", "brass", "gilt", "verd", "obs", "mask", "musl", "dam", "velv", "blkc", "plas", "wood", "cel", "cal", "parch", "rug", "neph", "quilt", "felt", "carpet", "silk",
	"f.black", "g.warm", "g.lamp", "g.dim", "g.neph", "g.white", "g.off", "glass"]


static func materials(mats: Object) -> void:
	mats.call("add", "quilt", {"lib": "cloth.brocade.damask", "tile": 1.4, "tint": "d3d8d6", "gain": 1.9, "sat": 0.2, "rough_add": 0.2, "macro_k": 0.2})
	mats.call("add", "felt", {"lib": "cloth.velvet", "tile": 1.6, "tint": "8d9896", "gain": 1.2, "sat": 0.12, "rough_add": 0.2})
	mats.call("add", "carpet", {"lib": "cloth.damask.maze", "tile": 2.4, "tint": "a7adab", "sat": 0.2, "rough_add": 0.25})
	mats.call("add", "silk", {"lib": "cloth.cotton.muslin", "tile": 0.8, "tint": "f2f0ea", "gain": 2.4, "sat": 0.0, "rough_add": 0.1, "nscale": 0.5})
	mats.call("add", "g.dawn", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.72, 0.85, 1.0), "energy": 0.8, "tile": 2.4, "lit": 1.0})
	mats.call("add", "g.alive", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.62, 0.90, 1.0), "energy": 2.6, "tile": 0.9, "lit": 1.0})
	mats.call("add", "g.gone", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.5, 0.6, 0.7), "energy": 0.02, "tile": 0.9})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, 11.9), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"amb": 0.07, "ambc": Color(0.62, 0.75, 1.0), "fog": 3.5, "exp": 1.1}, true)
	z.set("spec", sp)
	Last.chamber(k, CAR, Vector2(0, -1))
	_bedroom(k, z)
	_proxy(k, z)
	_way(k, z)
	_light(k, z)


# ------------------------------------------------------------------ upholstery
## a tufted panel w by h, its foot at the origin, facing +z: nx by ny diamonds, d deep, a brass stud in every hollow
static func quilt(k: Kit, key: String, w: float, h: float, nx: int, ny: int, d := 0.05) -> String:
	var nm := "quilt_%s_%d_%d" % [key, int(w * 100), int(h * 100)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)
	var rows: Array = []
	for j in ny * 4 + 1:
		var row := PackedVector3Array()
		var v := j / 4.0
		for i in nx * 4 + 1:
			var u := i / 4.0
			var a := absf(sin(PI * 0.5 * (u + v))) * absf(sin(PI * 0.5 * (u - v)))
			var edge := minf(minf(u, nx - u), minf(v, ny - v))
			row.append(Vector3(-w * 0.5 + w * u / nx, h * v / ny, d * pow(maxf(a, 0.0), 0.45) * clampf(edge * 2.0, 0.0, 1.0)))
		rows.append(row)
	p.sheet(key, rows, false, 1.0)
	for j in range(1, ny):
		for i in range(1, nx):
			if (i + j) % 2 == 0:
				var o := Vector3(-w * 0.5 + w * i / nx, h * j / ny, 0.004)
				for q in 6:      # (a stud of six faces: there are two thousand of them)
					var a := TAU * q / 6.0
					var b := TAU * (q + 1) / 6.0
					p.face("brass", PackedVector3Array([o + Vector3(cos(a), sin(a), 0) * 0.010, o + Vector3(cos(b), sin(b), 0) * 0.010, o + Vector3(0, 0, 0.009)]), Vector3(cos((a + b) * 0.5), sin((a + b) * 0.5), 1.0).normalized())
	for s: float in [-1.0, 1.0]:
		p.bx("brzb", s * w * 0.5 - 0.014, 0.0, 0.0, s * w * 0.5 + 0.014, h, 0.035, 0.004, "n")
	p.bx("brzb", -w * 0.5, h - 0.014, 0.0, w * 0.5, h + 0.014, 0.035, 0.004, "n")
	p.bx("brzb", -w * 0.5, -0.014, 0.0, w * 0.5, 0.014, 0.035, 0.004, "n")
	return nm


## one capsule of the pneumatic post, 27 cm, green felt at its ends, a paper band
static func capsule(k: Kit) -> String:
	if k.has_part("capsule"):
		return "capsule"
	var p := k.part("capsule", 30.0)
	k.shadeless("capsule")
	p.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO))
	p.lathe("brass", PackedVector2Array([Vector2(0.029, -0.105), Vector2(0.029, -0.03)]), 8)
	p.lathe("parch", PackedVector2Array([Vector2(0.0295, -0.03), Vector2(0.0295, 0.03)]), 8)
	p.lathe("brass", PackedVector2Array([Vector2(0.029, 0.03), Vector2(0.029, 0.105)]), 8)
	p.lathe("velv", PackedVector2Array([Vector2(0.0, -0.132), Vector2(0.032, -0.126), Vector2(0.034, -0.106), Vector2(0.026, -0.103)]), 8)
	p.lathe("velv", PackedVector2Array([Vector2(0.026, 0.103), Vector2(0.034, 0.106), Vector2(0.032, 0.126), Vector2(0.0, 0.132)]), 8)
	p.pop()
	return "capsule"


## a letter: one sheet, folded once and never flat again
static func leaf(k: Kit) -> String:
	if k.has_part("letter"):
		return "letter"
	var p := k.part("letter", 30.0)
	k.shadeless("letter")
	var rows: Array = []
	for j in 5:
		var row := PackedVector3Array()
		for i in 4:
			var v := -1.0 + j * 0.5
			row.append(Vector3(-0.105 + 0.07 * i, 0.035 * absf(v) + 0.012 * sin(i * 2.0 + j), 0.15 * v))
		rows.append(row)
	p.sheet("parch", rows, false, -1.0)
	p.sheet("parch", rows, false, 1.0)
	return "letter"


## a drift of them against a wall: n on a heap rx by rz by h whose foot runs out along +z from t
static func drift(k: Kit, t: Transform3D, n: int, rx: float, rz: float, h: float, sd: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var top := func(u: float, v: float) -> float:      # u -1..1 along the wall, v 0..1 out from it
		var r := Vector2(u, v).length()
		return h * pow(maxf(0.0, 1.0 - r), 0.85) * (1.0 + 0.14 * sin(u * 9.0 + sd) * cos(v * 7.0))
	if h > 0.2:       # what lies under them
		k.push(t)
		var rows: Array = []
		for j in 7:
			var row := PackedVector3Array()
			for i in 13:
				var u := -0.9 + 1.8 * i / 12.0
				var v := 0.9 * j / 6.0
				row.append(Vector3(u * rx, maxf(0.004, float(top.call(u, v)) - 0.05), v * rz))
			rows.append(row)
		k.sheet("parch", rows, false, -1.0)
		k.pop()
		for i in n / 2:      # letters that came out of theirs
			var a := g.randf() * PI
			var r := pow(g.randf(), 0.55) * 1.05
			var u := cos(a) * r
			var v := sin(a) * r
			var b := Basis(Vector3.UP, g.randf() * TAU) * Basis(Vector3(1, 0, 0), g.randf_range(-0.5, 0.5)) * Basis(Vector3(0, 0, 1), g.randf_range(-0.5, 0.5))
			k.put(leaf(k), t * Transform3D(b, Vector3(u * rx, maxf(0.012, float(top.call(u, v)) + 0.015), maxf(0.10, v * rz))))
	for i in n:
		var a := g.randf() * PI
		var r := pow(g.randf(), 0.62) * 1.12
		var u := cos(a) * r
		var v := sin(a) * r
		var y: float = maxf(0.034, float(top.call(u, v)) + g.randf_range(-0.03, 0.03))
		var b := Basis(Vector3.UP, g.randf() * TAU)
		if y > 0.05:
			b = b * Basis(Vector3(0, 0, 1), g.randf_range(-0.55, 0.55))
		k.put(capsule(k), t * Transform3D(b, Vector3(u * rx, y, maxf(0.05, v * rz))))


# ------------------------------------------------------------------ the Withdrawn's room
static func _bedroom(k: Kit, z: Node3D) -> void:
	var r := Plan.rect(-6, 2.1, 6, 9.6)
	k.flat("carpet", r, 0.0)
	k.sol_box(-6.6, -0.6, 1.2, 6.6, 0.0, 10.4)
	k.quad("blk", Vector3(-0.75, 0.003, 10.35), Vector3(0.75, 0.003, 10.35), Vector3(0.75, 0.003, 9.55), Vector3(-0.75, 0.003, 9.55), Vector3.UP)
	k.wall("ashd", Vector2(-6, 9.6), Vector2(6, 9.6), 0.13, 0.0, BH, [{"s": 6.0, "w": 1.5, "y": 0.0, "h": 2.8}], {"at": Vector2(0, 6), "orders": 0, "revkey": "obs", "sillkey": "blk"})
	k.wall("ashd", Vector2(-6, 2.1), Vector2(6, 2.1), 0.40, 0.0, BH, [{"s": 6.0, "w": 1.4, "y": 0.0, "h": 2.8}], {"at": Vector2(0, 6), "orders": 1, "od": 0.08, "os": 0.10, "revkey": "ashd", "sillkey": "brass"})
	for s: float in [-1.0, 1.0]:
		k.wall("ashd", Vector2(s * 6, 2.1), Vector2(s * 6, 9.6), 0.4, 0.0, BH, [], {"at": Vector2(0, 6)})
		for j in 5:
			if s > 0.0 and j == 2:
				continue
			k.put(quilt(k, "quilt", 1.36, 3.5, 6, 16), k.at(Vector3(s * 5.99, 0.50, 2.85 + 1.5 * j), -s * PI * 0.5))
		k.bx("ashd", s * 6 - 0.10 if s > 0 else s * 6, 0.0, 2.1, s * 6 if s > 0 else s * 6 + 0.10, 0.46, 9.6, 0.02, "bns")
	for x: float in [-5.1, -3.6, -2.1, 2.1, 3.6, 5.1]:
		k.put(quilt(k, "quilt", 1.36, 3.5, 6, 16), k.at(Vector3(x, 0.50, 9.59), PI))
		k.put(quilt(k, "quilt", 1.36, 3.5, 6, 16), k.at(Vector3(x, 0.50, 2.11), 0.0))
	for q: Array in [[9.6, -1.0], [2.1, 1.0]]:
		for x: Array in [[-6.0, -1.05], [1.05, 6.0]]:
			k.bx("ashd", x[0], 0.0, minf(q[0], float(q[0]) + float(q[1]) * 0.10), x[1], 0.46, maxf(q[0], float(q[0]) + float(q[1]) * 0.10), 0.02, "b")
	k.sweep("ashd", r, Kit.prof_string(0.32, 0.16), 4.10, {"closed": true})
	# the ceiling: the same morning, for thirty years
	k.sweep("ashd", r, Kit.prof_coffer(3, 0.60, 0.20), BH, {"closed": true})
	k.flat("g.dawn", Plan.rect(-4.2, 3.9, 4.2, 7.8), 5.40, false)
	for j in 8:
		k.bx("brzb", -4.2 + 1.2 * j - 0.02, 5.33, 3.9, -4.2 + 1.2 * j + 0.02, 5.40, 7.8, 0.0, "tns")
	for j in 4:
		k.bx("brzb", -4.2, 5.34, 3.9 + 1.3 * j - 0.02, 4.2, 5.40, 3.9 + 1.3 * j + 0.02, 0.0, "tew")
	_sleeper(k, z, Vector3(-3.35, 0, 5.75))
	# the tube's mouth, and what thirty years of post come to
	k.push(k.at(Vector3(6.0, 2.35, 5.85), -PI * 0.5))
	k.bx("ashd", -0.68, -1.85, 0.0, 0.68, 1.65, 0.06, 0.02, "n")
	k.push(Transform3D(Basis(Vector3(1, 0, 0), PI * 0.62), Vector3(0, 0.10, 0.10)))
	k.lathe("brass", PackedVector2Array([Vector2(0.075, -0.25), Vector2(0.075, 0.12), Vector2(0.09, 0.26), Vector2(0.14, 0.36), Vector2(0.17, 0.39), Vector2(0.165, 0.40), Vector2(0.13, 0.36), Vector2(0.07, 0.22), Vector2(0.066, -0.1)]), 24)
	k.pop()
	k.lathe("brz", PackedVector2Array([Vector2(0.10, 0.2), Vector2(0.082, 0.24), Vector2(0.082, 2.2)]), 18)
	k.pop()
	drift(k, k.at(Vector3(5.92, 0, 5.85), -PI * 0.5), 760, 2.25, 2.5, 1.35, 7)
	k.sol_hull(PackedVector3Array([Vector3(6, 0, 4.6), Vector3(6, 0, 7.1), Vector3(4.7, 0, 5.2), Vector3(4.7, 0, 6.5), Vector3(6, 0.9, 5.4), Vector3(6, 0.9, 6.3)]))
	_post(k, z)
	# a tray, set down inside the door
	k.push(k.at(Vector3(1.55, 0, 2.62), 0.2))
	k.lathe("brz", PackedVector2Array([Vector2(0.0, 0.012), Vector2(0.24, 0.012), Vector2(0.26, 0.04), Vector2(0.25, 0.04), Vector2(0.23, 0.02), Vector2(0.0, 0.02)]), 28)
	for q: Array in [[0.08, 0.06, 0.055], [-0.09, 0.02, 0.040], [0.0, -0.11, 0.036]]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 0.02, q[1])))
		k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(float(q[2]) * 0.5, 0.0), Vector2(q[2], float(q[2]) * 1.1), Vector2(float(q[2]) * 0.9, float(q[2]) * 1.1), Vector2(0.0, float(q[2]) * 0.5)]), 14)
		k.pop()
	k.pop()


## somebody lies here under a thin cloth, breathing four times a minute, and a servitor stands by with its head down
static func _sleeper(k: Kit, z: Node3D, at: Vector3) -> void:
	var host: Node = z.get("host")
	k.push(Transform3D(Basis.IDENTITY, at))
	k.prism("blk", Kit.cruci(0.92, 1.55, 3, 0.09), 0.0, 0.12)
	k.taper("blk", Kit.cruci(0.50, 1.10, 2, 0.08), 0.12, Kit.cruci(0.62, 1.26, 2, 0.08), 0.62, {})
	k.prism("gilt", Kit.cruci(0.635, 1.275, 2, 0.08), 0.585, 0.60, {"bot": true})
	k.sol_box(-0.66, 0.0, -1.3, 0.66, 0.95, 1.3)
	# the frame over it: four posts, a rail, three lines down to the cloth
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.prism("brz", Kit.cruci(0.022, 0.022, 2, 0.006, Vector2(s * 0.84, e * 1.42)), 0.12, 2.52)
			k.ball("brass", Vector3(s * 0.84, 2.55, e * 1.42), 0.034, 10)
		k.bx("brz", s * 0.84 - 0.016, 2.44, -1.42, s * 0.84 + 0.016, 2.48, 1.42, 0.0)
	for e: float in [-1.42, 0.55, 1.42]:
		k.bx("brz", -0.84, 2.44, e - 0.016, 0.84, 2.48, e + 0.016, 0.0)
	for q: Array in [[0.30, 0.18], [0.36, 0.42], [-0.32, 0.30]]:
		var x: float = q[0]
		k.tube("glass", Kit.bend(PackedVector3Array([Vector3(x * 0.6, 2.44, 0.55), Vector3(x * 1.6, 1.7, 0.50), Vector3(x * 1.9, 1.15, 0.38), Vector3(x, 0.86, q[1])]), 0.3), 0.007, 6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.30, 0.55)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, -0.17), Vector2(0.07, -0.15), Vector2(0.085, -0.04), Vector2(0.05, 0.06), Vector2(0.02, 0.10), Vector2(0.02, 0.14)]), 18)
	k.pop()
	k.pop()
	var c := Kit.new()
	var rows: Array = []
	# along the body: z, half width, height, how sharply the cloth falls to the bed
	for q: Array in [[1.22, 0.50, 0.03, 2.0], [1.12, 0.50, 0.12, 2.0], [1.00, 0.50, 0.225, 2.3], [0.90, 0.50, 0.245, 2.3], [0.80, 0.50, 0.20, 2.0], [0.70, 0.52, 0.13, 1.7], [0.56, 0.54, 0.19, 1.2], [0.38, 0.54, 0.235, 1.2],
			[0.18, 0.54, 0.215, 1.3], [-0.02, 0.53, 0.185, 1.4], [-0.24, 0.52, 0.18, 1.5], [-0.50, 0.50, 0.16, 1.6], [-0.74, 0.49, 0.14, 1.7], [-0.92, 0.48, 0.16, 1.9], [-1.02, 0.48, 0.21, 2.1], [-1.10, 0.48, 0.17, 2.1], [-1.20, 0.48, 0.03, 2.0]]:
		var row := PackedVector3Array()
		for i in 25:
			var u := -1.0 + i / 12.0
			var y: float = float(q[2]) * 1.35 * exp(-pow(absf(u) * float(q[3]), 2.0) * 1.6) + 0.006 * sin(u * 19.0 + float(q[0]) * 6.0)
			if absf(u) > 0.93:
				y = -0.10 - 0.02 * sin(float(q[0]) * 21.0)
			row.append(Vector3(u * (0.60 if absf(u) < 0.93 else 0.665), y, q[0]))
		rows.append(row)
	c.sheet("silk", rows, false, -1.0)
	var body: Node3D = z.call("mover", "Sleeper", c, Transform3D(Basis.IDENTITY, at + Vector3(0, 0.63, 0)))
	var bead := Kit.new()
	bead.ball("g.alive", Vector3.ZERO, 0.030, 12)
	bead.lathe("brass", PackedVector2Array([Vector2(0.034, -0.03), Vector2(0.036, -0.012), Vector2(0.032, -0.006)]), 12)
	var lamp: Node3D = z.call("mover", "Pulse", bead, Transform3D(Basis.IDENTITY, at + Vector3(0.84, 1.55, 1.42)))
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var b := 0.5 + 0.5 * sin(float(st["t"]) * TAU / 15.0)
		b = b * b * (3.0 - 2.0 * b)
		body.scale = Vector3(1.0, 1.0 + 0.075 * b, 1.0)
		for g: Node in lamp.get_children():
			if g is GeometryInstance3D:
				(g as GeometryInstance3D).set_instance_shader_parameter("dim", 0.25 + 0.95 * b))
	var a := Servant.steward(z, "Keeper", k.at(at + Vector3(-1.55, 0, 0.55), PI * 0.5), {"cloth": "musl", "sash": "dam", "glow": "g.alive"})
	a["bow"] = 0.9
	(a["head"] as Node3D).rotation = Vector3(0.40, 0.0, 0.0)
	z.call("use", at + Vector3(0.7, 0.9, 0.6), "Listen", func(_c: Dictionary) -> bool:
		host.call("toast", "Four breaths a minute", "Somebody is under the cloth. The servitor does not look round. It appears to have decided that you are a draught.", 9.0)
		return true, {"sub": "The morning on the ceiling has not moved", "reach": 2.6})


## the post still comes: a capsule falls out of the mouth, turns over once on the heap and is one of them
static func _post(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var c := Kit.new()
	var src: Kit = k.parts[capsule(k)]
	for key: String in src.bufs:
		c.bufs[key] = src.bufs[key]
	var n: Node3D = z.call("mover", "Falling", c, Transform3D(Basis.IDENTITY, Vector3(5.55, 2.2, 5.85)))
	var st := {"t": 6.0, "at": Vector3(4.6, 0.7, 5.6), "sd": 1}
	z.call("tick", func(dt: float) -> void:
		var t: float = float(st["t"]) + dt
		if t > 17.0:
			t = 0.0
			st["sd"] = int(st["sd"]) + 1
			var h := posmod(int(st["sd"]) * 7919, 100) / 100.0
			st["at"] = Vector3(4.75 - 0.5 * h, 0.78 - 0.30 * h, 5.85 + 1.1 * (h - 0.5))
			host.call("sound", "capsule", (z as Node3D).transform * Vector3(5.5, 1.8, 5.85), 1.0)
		st["t"] = t
		var from := Vector3(5.52, 2.16, 5.85)
		var land := Vector3(5.30, 1.10, 5.85)
		if t < 0.46:
			n.transform = Transform3D(Basis(Vector3(0, 0, 1), 0.6 + t * 3.0), Vector3(lerpf(from.x, land.x, t / 0.46), from.y - 4.9 * t * t, 5.85))
		else:
			var q := clampf((t - 0.46) / 0.9, 0.0, 1.0)
			var to: Vector3 = st["at"]
			n.transform = Transform3D(Basis(Vector3.UP, q * 2.0) * Basis(Vector3(0, 0, 1), 2.0 + q * 4.4), land.lerp(to, 1.0 - (1.0 - q) * (1.0 - q)) + Vector3(0, 0.10 * sin(q * PI), 0)))
	z.call("use", Vector3(4.2, 0.7, 5.9), "Find your own", func(_c: Dictionary) -> bool:
		if not host.call("has", "tally"):
			host.call("toast", "There is none of yours", "You asked for nothing. Every one of the others did. No seal in the heap has been broken.", 10.0)
			return true
		host.call("set_flag", "found_petition", true)
		var f: Array = Petitions.FORMS[int(host.call("flag", "petition", 9))]
		host.call("toast", "It is on the top", "Number %s: the form %s, in your own hand. It got here before you did. The seal has not been broken. None of them has been." % [Petitions.TALLY, f[2]], 13.0)
		return true, {"sub": "Four thousand of the State's letters, as they fell", "reach": 3.0})


# ------------------------------------------------------------------ the proxy's room
static func _proxy(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var M := Plan.QM
	var hx := Plan.hexagon(MR, 0.0, M)
	k.flat("wood", Plan.hexagon(MR + 0.1, 0.0, M), 0.0)
	k.sol_floor(Plan.hexagon(MR + 0.9, 0.0, M), 0.0, 0.6)
	k.flat("rug", Plan.hexagon(2.6, 0.0, M), 0.012)
	k.band("wood", Plan.hexagon(2.68, 0.0, M), Plan.hexagon(2.6, 0.0, M), 0.010)
	for j in 6:
		var a := hx[j]
		var b := hx[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (M - mid).normalized()
		var o := {"at": M, "orders": 1, "od": 0.08, "os": 0.10, "revkey": "wood", "sillkey": "brass"}
		match j:
			1: k.wall("plas", a, b, 0.42, 0.0, MH, [{"s": 2.5, "w": 1.4, "y": 0.0, "h": 2.8}], o)
			3: k.wall("plas", a, b, 0.62, 0.0, MH, [{"s": 2.5, "w": 1.6, "y": 0.0, "h": 2.9}], o)
			4: k.wall("plas", a, b, 1.0, 0.0, MH, [{"s": 2.5, "w": 2.7, "y": 0.0, "h": 3.7, "head": "step", "n": 3, "rise": 0.8, "nosill": true, "shut": true, "fill": "velv", "fill_d": 0.95, "metres": true}], o.merged({"orders": 2, "revkey": "gilt"}, true))
			_: k.wall("plas", a, b, 0.3, 0.0, MH, [], o)
		var t: Transform3D = Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y))
		if j in [0, 2, 5]:       # a wainscot with a rail at the height of a chair's back
			k.push(t)
			k.bx("wood", -2.35, 0.0, 0.0, 2.35, 1.12, 0.045, 0.01, "bn")
			k.bx("wood", -2.38, 1.12, 0.0, 2.38, 1.18, 0.085, 0.012, "n")
			k.pop()
		k.prism("wood", Plan.hexagon(0.15, 0.0, M + (a - M) * 0.975), 0.0, MH, {"top": false})
	k.sweep("wood", hx, Kit.prof_coffer(2, 0.45, 0.20), MH, {"closed": true})
	k.flat("plas", Plan.hexagon(MR - 1.0, 0.0, M), MH + 0.40, false)
	for j in 3:
		var d := Vector2(cos(PI / 6.0 + j * PI / 3.0), sin(PI / 6.0 + j * PI / 3.0)) * 3.6
		var s := Vector2(-d.y, d.x).normalized() * 0.09
		k.prism("wood", PackedVector2Array([M + d + s, M + d - s, M - d - s, M - d + s]), MH + 0.22, MH + 0.40, {"bot": true, "top": false})
	k.put(Parts.pendant(k, 1.1, 0.30, "g.warm"), k.at(Vector3(M.x, MH + 0.40, M.y)))
	# j = 0: the desk, where the Heir's hand has been written for forty years
	var F := func(j: int, out: float, x: float, y := 0.0, turn := 0.0) -> Transform3D:
		var a := deg_to_rad(30.0 + 60.0 * j)
		return Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3(M.x + cos(a) * 4.33, 0, M.y + sin(a) * 4.33)) * Transform3D(Basis(Vector3.UP, turn), Vector3(x, y, out))
	k.put(Parts.desk(k, 1), F.call(0, 0.62, 0.0))
	var ch: Transform3D = F.call(0, 1.62, 0.1, 0.0, PI + 0.25)
	z.call("prop", "et_court_censorate_chair", ch.origin, ch.basis.get_euler().y)
	k.put(Parts.lamp(k, "g.lamp", 2.1), F.call(0, 0.45, -1.75))
	# j = 5: shelves of what was answered; j = 2: a bed no wider than its owner
	k.put(Parts.shelf(k, 3.0, 3.4, 3), F.call(5, 0.02, 0.0))
	var bd: Transform3D = F.call(2, 0.98, -0.35, 0.0, PI * 0.5)
	z.call("prop", "eternian_common_bed", bd.origin, bd.basis.get_euler().y, 0.92)
	var cs: Transform3D = F.call(2, 0.45, 1.7)
	z.call("prop", "eternian_common_chest", cs.origin, cs.basis.get_euler().y, 0.8)
	# j = 4: the robe on its stand, and over it the face
	k.push(F.call(4, -0.52, 0.0))
	k.bx("blk", -1.3, 0.0, -0.42, 1.3, 0.14, 0.40, 0.012, "bn")
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.0, -0.02, 0.92)))
	Last._robe(k, z, "dam", 0.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.bx("g.dim", s * 1.18 - 0.02, 0.5, -0.36, s * 1.18 + 0.02, 3.0, -0.33, 0.0, "n")
	k.sol_box(-1.3, 0.0, -0.5, 1.3, 2.4, 0.32)
	k.pop()
	var mk := Kit.new()
	mk.put(Parts.mask(mk, "gilt"), Transform3D.IDENTITY)
	var src: Kit = mk.parts[Parts.mask(mk, "gilt")]
	var face := Kit.new()
	for key: String in src.bufs:
		face.bufs[key] = src.bufs[key]
	face.tube("velv", PackedVector3Array([Vector3(-0.115, 0.02, 0.02), Vector3(-0.14, 0.20, -0.05), Vector3(0, 0.36, -0.10), Vector3(0.14, 0.20, -0.05), Vector3(0.115, 0.02, 0.02)]), 0.006, 6)
	var hung: Node3D = z.call("mover", "ProxysFace", face, (F.call(4, -0.02, 0.98, 1.66) as Transform3D) * Transform3D(Basis(Vector3(1, 0, 0), -0.10), Vector3.ZERO))
	k.push(F.call(4, 0.0, 0.98))      # the peg, on a post of the stand's own
	k.prism("brz", Kit.cruci(0.018, 0.018, 2, 0.005, Vector2(0, -0.10)), 0.14, 2.06)
	k.prism("brz", Plan.hexagon(0.13, 0.0, Vector2(0, -0.10)), 0.14, 0.17)
	k.pop()
	var mp: Vector3 = (F.call(4, 0.35, 0.98, 1.55) as Transform3D).origin
	z.call("use", mp, "Put on the proxy's face", func(_c: Dictionary) -> bool:
		host.call("set_flag", "proxy", true)
		host.call("wear_mask", true)
		hung.visible = false
		host.call("toast", "It fits", "From here on you are whoever lives in this room. The State has forty years of letters in your hand.", 9.0)
		return true, {"sub": "Gold, and warm from the lamp. The robe under it has been brushed", "reach": 2.6, "until": func() -> bool: return bool(host.call("has", "proxy"))})
	z.call("use", (F.call(0, 0.9, 0.0, 1.0) as Transform3D).origin, "Read what is on the desk", func(_c: Dictionary) -> bool:
		host.call("toast", "A fair copy", "\"The Heir thanks you for your patience. The matter is in hand.\" There are nine of these, and a place for a name on each. The ink on the last is wet.", 11.0)
		return true, {"sub": "A good, plain hand", "reach": 2.4})


# ------------------------------------------------------------------ forty metres of shut doors
static func _way(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var T := Plan.quiet_frame()
	var w := Plan.QW
	var ends := {1.0: -34.85, -1.0: -37.275}
	k.push(T)
	var fl := PackedVector2Array([Vector2(-w, 0.05), Vector2(w, 0.05), Vector2(w, -34.85), Vector2(-w, -37.275)])
	k.flat("blk", fl, 0.0)
	k.flat("carpet", PackedVector2Array([Vector2(-1.45, -0.2), Vector2(1.45, -0.2), Vector2(1.45, -34.9), Vector2(-1.45, -36.6)]), 0.018)
	for s: float in [-1.0, 1.0]:
		k.bx("verd", s * 1.46 - 0.02, 0.0, -34.9 if s > 0 else -36.6, s * 1.46 + 0.02, 0.022, -0.2, 0.0, "b")
	k.sol_box(-w - 1.2, -0.6, -38.2, w + 1.2, 0.0, 0.6)
	k.wall("ashd", Vector2(-w, 0), Vector2(w, 0), 0.05, 0.0, WH + 0.95, [{"s": w, "w": 1.6, "y": 0.0, "h": 2.9}], {"at": Vector2(0, -9), "revkey": "wood"})
	k.wall("ashd", Vector2(-w, -37.275), Vector2(w, -34.85), 0.5, 0.0, WH + 0.95, [{"s": 1.848, "w": 2.2, "y": 0.0, "h": 3.0}], {"at": Vector2(0, -20), "orders": 2, "od": 0.09, "os": 0.12, "revkey": "verd", "sillkey": "brass"})
	for s: float in [-1.0, 1.0]:
		var e: float = ends[s]
		k.sol_box(minf(s * w, s * (w + 0.8)), 0.0, e - 1.0, maxf(s * w, s * (w + 0.8)), WH, 0.0)
		for i in NB:
			var dark := s > 0.0 and i == 3
			var t := Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * w, 0, -0.5 - BAY * (i + 0.5)))
			k.put(_bay(k), t)
			k.put(_life(k, "g.gone" if dark else "g.alive"), t)
			var heap: int = [22, 60, 130, 12, 90, 34, 74, 150, 8, 48, 110, 20][(i * 2 + (1 if s > 0.0 else 0)) % 12]
			drift(k, t * Transform3D(Basis.IDENTITY, Vector3(1.72, 0, 0.10)), heap, 0.30 + 0.0032 * heap, 0.24 + 0.0024 * heap, 0.03 + 0.0026 * heap, 40 + i * 2 + int(s))
		# from the last pier to the end wall: cloth
		var z0 := -0.5 - BAY * NB - 0.35
		var L := absf(e - z0) - 0.1
		k.wall("ashd", Vector2(s * w, z0 + 0.36), Vector2(s * w, e - 0.05), 0.3, 0.0, WH, [], {"at": Vector2(0, -20)})
		k.bx("blk", minf(s * w, s * (w - 0.07)), 0.0, e, maxf(s * w, s * (w - 0.07)), 0.45, z0 + 0.36, 0.012, "bns")
		k.bx("ashd", minf(s * w, s * (w - 0.10)), 4.02, e, maxf(s * w, s * (w - 0.10)), 4.14, z0 + 0.36, 0.0, "ns")
		k.bx("ashd", minf(s * w, s * (w - 0.16)), 4.14, e, maxf(s * w, s * (w - 0.16)), WH, z0 + 0.36, 0.0, "ns")
		var n := maxi(1, int(roundf(L / 1.15)))
		for j in n:
			k.put(quilt(k, "quilt", 1.02, 3.3, 4, 14), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * (w - 0.01), 0.55, z0 - L * (j + 0.5) / n)))
		k.put(_post_pier(k), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * w, 0, -0.5)))
		k.sweep("ashd", PackedVector2Array([Vector2(s * w, 0), Vector2(s * w, e)]), Kit.prof_coffer(3, 0.45, 0.30), WH, {"at": Vector2(0, -18)})
		k.sweep("verd", PackedVector2Array([Vector2(s * (w - 0.42), 0), Vector2(s * (w - 0.42), e)]), PackedVector2Array([Vector2(-0.01, 0), Vector2(0.03, 0), Vector2(0.03, 0.035), Vector2(-0.01, 0.035)]), WH + 0.262, {"at": Vector2(0, -18)})
	# the crown: a slot of the same morning, crossed by the ribs
	k.flat("felt", PackedVector2Array([Vector2(-0.9, 0), Vector2(0.9, 0), Vector2(0.9, -35.7), Vector2(-0.9, -36.7)]), WH + 0.90, false)
	k.flat("g.dawn", PackedVector2Array([Vector2(-0.20, 0), Vector2(0.20, 0), Vector2(0.20, -35.7), Vector2(-0.20, -36.2)]), WH + 0.88, false)
	for i in NB + 1:
		var zz := -0.5 - BAY * i
		for q in 3:
			k.bx("ashd", -w + 0.45 * q, WH + 0.30 * q - 0.14, zz - 0.26 + 0.05 * q, w - 0.45 * q, WH + 0.30 * (q + 1) - 0.14, zz + 0.26 - 0.05 * q, 0.01, "ew")
	k.pop()
	# the last door, on the line between this wall and the well's
	var D := Vector3(Plan.QD.x - DN.x * 0.5, 0, Plan.QD.y - DN.y * 0.5)
	var past := func() -> bool:
		var e: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		return Vector2(e.x - D.x, e.z - D.z).dot(DN) > 0.0
	z.call("bronze", "Inward", k.at(D, PI / 6.0), 2.2, 3.0, {"key": "verd", "near": 2.6, "when": func() -> bool: return bool(host.call("has", "proxy")) or bool(past.call())})
	k.quad("blk", Vector3(D.x, 0.004, D.z) + Vector3(-1.1 * 0.866 + 0.25, 0, 1.1 * 0.5 + 0.433), Vector3(D.x, 0.004, D.z) + Vector3(1.1 * 0.866 + 0.25, 0, -1.1 * 0.5 + 0.433), Vector3(D.x, 0.004, D.z) + Vector3(1.1 * 0.866 - 0.25, 0, -1.1 * 0.5 - 0.433), Vector3(D.x, 0.004, D.z) + Vector3(-1.1 * 0.866 - 0.25, 0, 1.1 * 0.5 - 0.433), Vector3.UP)
	var din := D - Vector3(DN.x, 0, DN.y) * 0.9
	z.call("use", din + Vector3(0, 1.3, 0), "Push", func(_c: Dictionary) -> bool:
		if host.call("has", "proxy"):
			host.call("toast", "It lets you by", "A door that opens inward opens for a proxy. Behind it there are voices, and water.", 7.0)
		else:
			host.call("toast", "It opens inward", "There is no handle on this side. It would let somebody in. Under it there is a line of warm light, and it smells of tea.", 9.0)
		return true, {"sub": "The only door here that has been used today", "reach": 2.4})
	var P := func(x: float, y: float, zz: float) -> Vector3: return T * Vector3(x, y, zz)
	z.call("use", P.call(w - 0.4, 1.3, -0.5 - BAY * 3.5), "Listen at the door", func(_c: Dictionary) -> bool:
		host.call("toast", "Nothing", "The lamp over this one has gone out. The tray in front of it was set down this morning.", 8.0)
		return true, {"sub": "Bronze, leather, forty centimetres of felt", "reach": 2.2})
	z.call("use", P.call(-w + 0.4, 1.3, -0.5 - BAY * 1.5), "Listen at the door", func(_c: Dictionary) -> bool:
		host.call("toast", "A page is turned", "You wait to hear the next one. After a while you understand that you are holding your breath, and that they may be too.", 9.0)
		return true, {"sub": "There is a light over it", "reach": 2.2})
	k.push(T * k.at(Vector3(w - 0.75, 0, -0.5 - BAY * 3.5), 0.3))
	k.lathe("brz", PackedVector2Array([Vector2(0.0, 0.03), Vector2(0.22, 0.03), Vector2(0.24, 0.055), Vector2(0.23, 0.055), Vector2(0.21, 0.038), Vector2(0.0, 0.038)]), 24)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.03, 0.038, 0.02)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.04, 0.0), Vector2(0.075, 0.055), Vector2(0.06, 0.09), Vector2(0.0, 0.10)]), 16)
	k.pop()
	k.pop()
	# one that walks it with a lamp, all day
	var pts := PackedVector3Array()
	for zz: float in [-2.6, -9.0, -18.0, -27.0, -31.6]:
		pts.append(P.call(0.35, 0.0, zz))
	Servant.beat(z, Servant.steward(z, "Walker", k.at(pts[0]), {"cloth": "felt", "sash": "quilt", "holds": "lamp", "glow": "g.warm", "s": 0.96}), pts, 0.42, 15.0, 0.62)


## one bay of one side: a padded door in a stepped frame, barred and sealed, a slot for the post, cloth on either hand
static func _bay(k: Kit) -> String:
	if k.has_part("qbay"):
		return "qbay"
	quilt(k, "quilt", 0.80, 3.3, 4, 14)
	var p := k.part("qbay", 0.0)
	p.wall("ashd", Vector2(-2.5, 0), Vector2(2.5, 0), 0.8, 0.0, WH, [{"s": 2.5, "w": 1.9, "y": 0.0, "h": 3.1, "shut": true, "nosill": true, "fill": "brzb", "fill_d": 0.58, "metres": true}], {"at": Vector2(0, 5), "orders": 3, "od": 0.10, "os": 0.10, "revkey": "ashd", "sillkey": "blk", "solid": false})
	p.quad("blk", Vector3(-1.30, 0.0, 0.01), Vector3(1.30, 0.0, 0.01), Vector3(1.30, 0.0, -0.62), Vector3(-1.30, 0.0, -0.62), Vector3.UP)      # (the floor goes in under the door)
	p.bx("brass", -0.95, 0.0, -0.56, 0.95, 0.012, -0.50, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		quilt(q, "felt", 0.84, 2.86, 6, 20, 0.04)
		var src: Kit = q.parts["quilt_felt_84_286"]
		_lay(p, src, Transform3D(Basis.IDENTITY, Vector3(s * 0.46, 0.12, -0.55)))
		var c := Kit.new()
		quilt(c, "quilt", 0.80, 3.3, 4, 14)
		_lay(p, c.parts["quilt_quilt_80_330"], Transform3D(Basis.IDENTITY, Vector3(s * 1.72, 0.55, 0.005)))
		p.bx("blk", minf(s * 1.27, s * 2.5), 0.0, 0.0, maxf(s * 1.27, s * 2.5), 0.45, 0.07, 0.012, "bn")
	p.bx("verd", -0.98, 1.36, -0.50, 0.98, 1.50, -0.40, 0.012)
	for s: float in [-1.0, 1.0]:
		p.bx("brz", s * 0.86 - 0.05, 1.28, -0.52, s * 0.86 + 0.05, 1.58, -0.37, 0.01)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.43, -0.40)))
	p.push(Transform3D(Basis(Vector3(1, 0, 0), PI * 0.5), Vector3.ZERO))
	p.prism("gilt", Plan.hexagon(0.145), 0.0, 0.022, {"bot": true})
	p.pop()
	Parts.face(p, "gilt", 0.075, 0.075, 12, 16)
	p.pop()
	# the slot, its flap, a plate with a number
	p.bx("brz", 1.53, 1.02, 0.05, 1.91, 1.30, 0.075, 0.006, "n")
	p.bx("obs", 1.58, 1.09, 0.075, 1.86, 1.20, 0.080, 0.0, "n")
	p.bx("brass", 1.57, 1.19, 0.07, 1.87, 1.23, 0.115, 0.004)
	p.bx("ashd", -2.5, 4.02, 0.0, 2.5, 4.14, 0.10, 0.0, "new")
	p.bx("ashd", -2.5, 4.14, 0.0, 2.5, WH, 0.16, 0.0, "new")
	_pier_at(p, 2.5)
	return "qbay"


static func _pier_at(p: Kit, x: float) -> void:
	p.bx("ashd", x - 0.32, 0.0, 0.0, x + 0.32, WH - 0.10, 0.20, 0.02, "bnt")
	p.bx("ashd", x - 0.20, 0.0, 0.20, x + 0.20, WH - 0.10, 0.27, 0.015, "bnt")
	p.bx("verd", x - 0.012, 0.7, 0.27, x + 0.012, WH - 0.8, 0.277, 0.0, "tbn")
	p.bx("blk", x - 0.38, 0.0, 0.0, x + 0.38, 0.45, 0.33, 0.012, "bn")


static func _post_pier(k: Kit) -> String:
	if not k.has_part("qpier"):
		_pier_at(k.part("qpier", 0.0), 0.0)
	return "qpier"


## another kit's drawing copied into this one, moved by t (a part cannot hold parts)
static func _lay(p: Kit, src: Kit, t: Transform3D) -> void:
	for key: String in src.bufs:
		var b: Variant = src.bufs[key]
		var to: Variant = p.buf(key)
		var base: int = to.v.size()
		for q: Vector3 in b.v:
			to.v.append(t * q)
		for q: Vector3 in b.n:
			to.n.append(t.basis * q)
		for q in b.v.size():
			var tg := t.basis * Vector3(b.t[q * 4], b.t[q * 4 + 1], b.t[q * 4 + 2])
			to.t.append_array([tg.x, tg.y, tg.z, b.t[q * 4 + 3]])
		to.u.append_array(b.u)
		for i: int in b.i:
			to.i.append(base + i)


## the lamp over a door that says whoever is behind it is alive
static func _life(k: Kit, key: String) -> String:
	var nm := "life_" + key.replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.bx("brz", -0.09, 3.44, 0.0, 0.09, 3.52, 0.10, 0.008, "n")
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 3.52, 0.055)))
	p.lathe("brass", PackedVector2Array([Vector2(0.045, 0.0), Vector2(0.050, 0.035), Vector2(0.046, 0.04)]), 12)
	p.ball(key, Vector3(0, 0.055, 0), 0.040, 12, 1.25)
	p.pop()
	return nm


# ------------------------------------------------------------------ the light
static func _light(k: Kit, z: Node3D) -> void:
	var T := Plan.quiet_frame()
	var cool := Color(0.72, 0.85, 1.0)
	var warm := Color(1.0, 0.76, 0.48)
	# the car: as it was
	z.call("omni", Vector3(CAR.x, 0.16, CAR.y), cool, 0.55, 4.2, {"att": 0.9, "fog": 0.5, "spec": 1.0})
	# the morning
	z.call("area", Vector3(0, 4.72, 5.85), Vector3.DOWN, 8.2, 3.7, cool, 0.17, 9.0, {"fog": 0.8, "spec": 0.5, "shadow": true})
	z.call("omni", Vector3(-3.35, 1.75, 7.35), Color(0.80, 0.92, 1.0), 0.55, 3.4, {"att": 1.0, "fog": 0.3, "spec": 0.3, "shadow": true, "name": "AtTheHead"})
	z.call("omni", Vector3(4.2, 2.6, 5.85), Color(1.0, 0.86, 0.66), 0.35, 3.6, {"att": 1.1, "fog": 0.2, "spec": 0.6})
	# the proxy's lamps, the only warm ones
	z.call("omni", Vector3(Plan.QM.x, 3.45, Plan.QM.y), warm, 0.95, 7.0, {"att": 1.0, "fog": 0.4, "spec": 0.4, "shadow": true, "size": 0.12, "cube": true})
	z.call("omni", Vector3(2.4, 1.75, -1.0), warm, 0.55, 4.0, {"att": 1.1, "fog": 0.4, "spec": 0.4})
	z.call("spot", Vector3(Plan.QM.x + 0.4, 4.1, Plan.QM.y - 2.6), Vector3(Plan.QM.x + 0.2, 1.4, Plan.QM.y - 4.8), Color(1.0, 0.84, 0.60), 2.6, 5.5, 34.0, {"fog": 0.3, "spec": 0.9, "name": "OnTheFace"})
	# the corridor: a long thin sky, a bead over every door, and at the end a line of the Forum's day under the door
	var l: Light3D = z.call("area", Vector3(0, WH + 0.80, -17.9), Vector3.DOWN, 0.5, 34.0, cool, 0.34, 9.0, {"fog": 0.8, "spec": 0.4})
	l.transform = T * l.transform
	for i in NB:
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and i == 3:
				continue
			z.call("omni", T * Vector3(s * (Plan.QW - 0.16), 3.62, -0.5 - BAY * (i + 0.5)), Color(0.62, 0.90, 1.0), 0.30, 2.2, {"att": 1.1, "fog": 0.8, "spec": 0.5})
	var din := Vector3(Plan.QD.x, 0.10, Plan.QD.y) - Vector3(DN.x, 0, DN.y) * 1.12
	z.call("area", din, -Vector3(DN.x, -0.12, DN.y), 2.0, 0.12, Color(1.0, 0.84, 0.58), 9.0, 5.0, {"fog": 0.6, "spec": 0.8})
	z.call("bounce", Vector3(0, 2.7, 5.0), Vector3(13.6, 7.0, 27.0), {"interior": true, "energy": 0.9, "prop": 0.55, "sub": VoxelGI.SUBDIV_64})
	z.call("bounce", T * Vector3(0, 2.7, -18.6), Vector3(7.0, 7.0, 40.0), {"interior": true, "energy": 0.9, "prop": 0.55, "yaw": PI / 3.0, "more": true, "sub": VoxelGI.SUBDIV_64})
	for q: Array in [[Vector3(0, 2.2, CAR.y), Vector3(8.2, 5.2, 8.0), 0.0], [Vector3(0, 2.6, 5.85), Vector3(12.6, 6.0, 8.2), -0.8], [Vector3(Plan.QM.x, 2.4, Plan.QM.y), Vector3(10.2, 5.4, 9.2), -0.6]]:
		z.call("probe", q[0], q[1], {"off": Vector3(0, q[2], 0.6), "far": 30.0, "blend": 0.4})
	for q in 2:
		var p: ReflectionProbe = z.call("probe", T * Vector3(0, 2.6, -9.3 - 18.6 * q), Vector3(5.6, 5.8, 19.0), {"off": Vector3(0, -0.8, 0), "far": 40.0, "blend": 0.8})
		p.rotation.y = PI / 3.0
	z.call("dust", Vector3(0, 2.4, 5.85), Vector3(9.0, 4.0, 6.0), 90, Color(0.86, 0.93, 1.0), 0.010)
