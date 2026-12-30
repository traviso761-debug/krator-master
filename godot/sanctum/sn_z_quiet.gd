extends RefCounted
## THE LONG QUIET (module I, the north point, above the Hall of Last Light): where the Withdrawn live, if that is the word. One wakes
## in the room one lay down in; the door is on the other side. Then three rooms, each less than the last: the Withdrawn's, padded, under a
## morning that does not end (it is the Heir who answered petitions, erratic for a generation and withdrawn this winter: LORE.md 6.19); the proxy's, the one room in the building with a worn chair in it; and forty
## metres of shut doors. Everything is upholstered against sound. The tubes still bring the State's letters, and they lie where they
## fall. The last door opens inward: only a proxy is let out, so one takes the mask off its peg and leaves as somebody else.
## Local axes: +z north, the car of the lift at z = 14; -z back toward the well, the corridor turned 60 degrees (Plan.quiet_frame).

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Petitions := preload("res://sanctum/sn_z_petitions.gd")
const Servant := preload("res://sanctum/sn_servant.gd")
const Last := preload("res://sanctum/sn_z_lastlight.gd")
const Refuge := preload("res://sanctum/sn_z_refuge.gd")
const Face := preload("res://sanctum/sn_face.gd")

const CAR := Vector2(0, 14.046)
const BH := 4.8                  # the Withdrawn's room: x -6..6, z 2.1..9.6
const MR := 5.0                  # the proxy's hexagon
const MH := 4.6
const BAY := 5.0
const NB := 6
const MINE := Vector3(4.42, 0.612, 5.32)      # on the heap: where the visitor's own petition is laid, if it is laid here
const WH := 4.5                  # the corridor's walls, and its crown
const DN := Vector2(-0.5, -0.8660254)      # through the last door, toward the well

const KEYS := ["g.cloth", "brass.l", "ash", "ashd", "blk", "bas", "brz", "brzb", "brass", "gilt", "verd", "obs", "obs.v", "mask", "musl", "dam", "velv", "blkc", "plas", "wood", "cel", "cal", "parch", "rug", "neph", "quilt", "felt.q", "carpet", "silk.wet", "parch.o", "parch.d", "parch.u", "w.sleep", "hd.w",
	"f.black", "g.warm", "g.lamp", "g.dim", "g.neph", "g.white", "g.off", "glass"]


static func materials(mats: Object) -> void:
	mats.call("add", "g.ring", Last.RING)      # (Last.chamber draws it)
	mats.call("add", "quilt", {"lib": "cloth.brocade.damask", "tile": 1.4, "tint": "d3d8d6", "gain": 1.9, "sat": 0.2, "rough_add": 0.2, "macro_k": 0.2})
	mats.call("add", "felt.q", {"lib": "cloth.velvet", "tile": 1.6, "tint": "8d9896", "gain": 1.2, "sat": 0.12, "rough_add": 0.2})
	mats.call("add", "carpet", {"lib": "cloth.damask.maze", "tile": 2.4, "tint": "a7adab", "sat": 0.2, "rough_add": 0.25})
	mats.call("add", "silk.wet", {"lib": "cloth.cotton.muslin", "tile": 0.8, "tint": "3a434b", "gain": 1.0, "sat": 0.0, "rough_mul": 0.62, "nscale": 0.30, "spec": 0.35})      # (white, it was milk on the water)
	mats.call("add", "parch.o", {"lib": "paper.parchment", "tile": 0.9, "tint": "bda679"})      # (forty years old, or never much good)
	mats.call("add", "parch.d", {"lib": "paper.parchment", "tile": 0.9, "tint": "5c513b"})      # (between them: the dark of a stack of paper)
	mats.call("add", "parch.u", {"lib": "paper.parchment", "tile": 0.9, "tint": "9a8d70", "cast": false})      # (and under them: more letters. With the dark of the stack there too, a heap had black holes in it from close by)
	var w := ShaderMaterial.new()
	w.shader = preload("res://sanctum/shaders/sn_water.gdshader")
	for q: Array in [["rough", 0.03], ["ripple", 0.0035], ["scale", 3.2], ["flow", 0.03], ["drop", Vector4(3.35 - 0.20, -146.0 - 5.75 - 0.36, 1.3, 0.085)], ["ring", Vector3(1.0 / 6.0, 6.0, 0.24)], ["ringk", Vector2(90.0, 14.0)]]:
		w.set_shader_parameter(q[0], q[1])
	mats.call("add", "w.sleep", {"mat": w, "gi": Color(0.01, 0.012, 0.013), "cast": false})
	mats.call("add", "g.slot", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.72, 0.85, 1.0), "energy": 0.30, "tile": 1.1, "rim": 0.0, "lit": 1.0})
	mats.call("add", "g.dawn", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.72, 0.85, 1.0), "energy": 0.56, "tile": 2.4, "rim": 0.75, "lit": 1.0})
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


## a petition as it comes: a sheet folded in three and sealed in the State's green. v: 0 this month's, 1 ten years', 2 thirty
static func packet(k: Kit, v: int) -> String:
	var nm := "packet%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 26.0)
	k.shadeless(nm)
	var key: String = ["parch", "parch", "parch.o"][v]
	var w: float = [0.104, 0.078, 0.104][v]
	var d: float = [0.050, 0.055, 0.050][v]
	var c := 0.006 if v == 1 else 0.003      # (never quite flat again)
	var rows: Array = []
	for z: float in [-d, 0.0, d]:
		rows.append(PackedVector3Array([Vector3(-w, 0.004 + c, z), Vector3(0.0, 0.004, z), Vector3(w, 0.004 + c * 0.6, z)]))
	p.sheet(key, rows, false, -1.0, true)      # (both sides of it: one that leans over the edge of the heap is seen from below)
	var o: Array = [Vector3(-w, 0.004 + c, d), Vector3(0, 0.004, d), Vector3(w, 0.004 + c * 0.6, d), Vector3(w, 0.004 + c * 0.6, -d), Vector3(0, 0.004, -d), Vector3(-w, 0.004 + c, -d)]
	for i in 6:      # its edge: what tells a folded sheet from a petal
		var a: Vector3 = o[i]
		var b: Vector3 = o[(i + 1) % 6]
		p.quad("parch.d", a + Vector3(0, -0.005, 0), b + Vector3(0, -0.005, 0), b, a, Vector3(a.x + b.x, 0, a.z + b.z).normalized())
	p.quad(key, Vector3(-w, 0.0062 + c, d * 0.30), Vector3(w, 0.0062 + c * 0.6, d * 0.30), Vector3(w, 0.0045 + c * 0.6, -d), Vector3(-w, 0.0045 + c, -d), Vector3.UP)      # (the flap)
	p.quad("parch.d", Vector3(-w, 0.0045 + c, d * 0.30), Vector3(w, 0.0045 + c * 0.6, d * 0.30), Vector3(w, 0.0062 + c * 0.6, d * 0.30), Vector3(-w, 0.0062 + c, d * 0.30), Vector3.BACK)
	var seal := PackedVector3Array()
	for i in 7:
		seal.append(Vector3(cos(TAU * i / 7.0) * 0.0115, 0.0078, d * 0.30 + sin(TAU * i / 7.0) * 0.0115))
	p.face("neph", seal, Vector3.UP)
	return nm


## a slide of them down from a mouth in the wall: n letters lying as paper lies, shingled down the slope, on a heap rx by rz by h whose
## foot runs out along +z from t; this month's at the top, the oldest at the foot. clear: Callable(x, z) -> bool, where something stands
static func slide(k: Kit, t: Transform3D, n: int, rx: float, rz: float, h: float, sd: int, clear := Callable()) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = sd
	var top := func(u: float, v: float) -> float:      # u -1..1 along the wall, v 0..1 out from it
		var r := Vector2(u, v).length()
		return h * pow(maxf(0.0, 1.0 - r), 1.05) * (1.0 + 0.12 * sin(u * 8.0 + sd) * cos(v * 6.0)) + 0.010 * maxf(0.0, 1.0 - r)
	if h > 0.10:       # what lies under them, round as they lie (a square of it had its corners on the carpet)
		k.push(t)
		var rows: Array = []
		for j in 9:
			var row := PackedVector3Array()
			for i in 17:
				var u := -cos(PI * i / 16.0) * lerpf(0.012, 0.97, j / 8.0)
				var v := sin(PI * i / 16.0) * lerpf(0.012, 0.97, j / 8.0)
				row.append(Vector3(u * rx, maxf(0.002, float(top.call(u, v)) - 0.022), v * rz))
			rows.append(row)
		k.sheet("parch.u", rows, false, -1.0)
		k.pop()
	for i in n:
		var a := g.randf() * PI
		var r := pow(g.randf(), 0.52) * 1.16
		var u := cos(a) * r
		var v := sin(a) * r
		var x := u * rx
		var zz := maxf(0.055, v * rz)
		var turn := g.randf() * TAU
		var lie := Vector2(g.randfn(0.0, 0.10), g.randfn(0.0, 0.10))
		var lift := g.randf()
		if clear.is_valid() and not bool(clear.call(x, zz)):
			continue
		var y: float = top.call(u, v)
		var e := 0.02
		var nn := Vector3(-(float(top.call(u + e, v)) - y) / (e * rx), 1.0, -(float(top.call(u, v + e)) - y) / (e * rz))
		nn = (nn + Vector3(lie.x, 0, lie.y) * (1.0 if r < 1.0 else 0.15)).normalized()
		var along := Vector3(cos(turn), 0, sin(turn))
		along = (along - nn * along.dot(nn)).normalized()
		var kind := 0 if r < 0.55 - 0.2 * lift else (1 if r < 0.86 + 0.2 * lift else 2)
		k.put(packet(k, kind), t * Transform3D(Basis(along, nn, along.cross(nn)), Vector3(x, maxf(0.003, y) + 0.012 * lift, zz)))


## the brass mouth the post comes out of, on a wall that faces +z: its pipe comes down from above, its lip leans out; stuffed: how many
## letters are stuck in it because the heap has reached it
static func mouth(k: Kit, drop: float, stuffed := 0) -> String:
	var nm := "mouth_%d_%d" % [int(drop * 100), stuffed]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	p.tube("brass", Kit.bend(PackedVector3Array([Vector3(0, drop, 0.085), Vector3(0, 0.12, 0.085), Vector3(0, -0.02, 0.20)]), 0.10, 4), 0.062, 14)
	p.push(Transform3D(Basis(Vector3(1, 0, 0), PI - 0.88), Vector3(0, -0.005, 0.185)))
	p.lathe("brass", PackedVector2Array([Vector2(0.064, -0.04), Vector2(0.066, 0.02), Vector2(0.082, 0.07), Vector2(0.115, 0.115), Vector2(0.122, 0.118), Vector2(0.120, 0.110), Vector2(0.088, 0.062), Vector2(0.058, 0.0)]), 20)
	p.lathe("obs", PackedVector2Array([Vector2(0.060, 0.002), Vector2(0.0, 0.002)]), 14)      # (where it goes dark)
	p.pop()
	p.bx("brz", -0.09, drop * 0.55 - 0.02, 0.0, 0.09, drop * 0.55 + 0.02, 0.10, 0.006, "n")
	p.sol_box(-0.12, -0.14, 0.0, 0.12, 0.14, 0.30)
	p.sol_box(-0.065, 0.14, 0.0, 0.065, drop, 0.15)
	var g := RandomNumberGenerator.new()
	g.seed = 90 + stuffed
	for i in stuffed:      # (each a plain sheet on edge: the part cannot hold parts)
		p.push(Transform3D(Basis(Vector3(1, 0, 0), PI - 0.88 + g.randf_range(-0.30, 0.30)) * Basis(Vector3(0, 1, 0), g.randf_range(-0.7, 0.7)) * Basis(Vector3(0, 0, 1), g.randf_range(-0.38, 0.38)), Vector3(0, -0.02, 0.20)))
		var x := g.randf_range(-0.03, 0.03)
		var l := g.randf_range(0.14, 0.24)
		p.bx("parch" if i % 3 != 0 else "parch.o", x - 0.048, 0.0, -0.002 + 0.007 * (i - stuffed * 0.5), x + 0.048, l, 0.002 + 0.007 * (i - stuffed * 0.5), 0.0)
		p.pop()
	return nm


# ------------------------------------------------------------------ the Withdrawn's room
static func _bedroom(k: Kit, z: Node3D) -> void:
	var r := Plan.rect(-6, 2.1, 6, 9.6)
	k.flat("carpet", r, 0.0)
	k.sol_box(-6.6, -0.6, 1.2, 6.6, 0.0, 10.4)
	k.quad("blk", Vector3(-0.75, -0.004, 10.35), Vector3(0.75, -0.004, 10.35), Vector3(0.75, -0.004, 9.55), Vector3(-0.75, -0.004, 9.55), Vector3.UP)      # (under the car's brass threshold, not in its plane)
	k.wall("ashd", Vector2(-6, 9.6), Vector2(6, 9.6), 0.13, 0.0, BH, [{"s": 6.0, "w": 1.5, "y": 0.0, "h": 2.8}], {"at": Vector2(0, 6), "orders": 0, "revkey": "obs", "sillkey": "blk"})
	for s: float in [-1.0, 1.0]:      # (between that jamb and the car's own there is a finger's width)
		k.quad("obs", Vector3(s * 0.738, 0.0, 10.316), Vector3(s * 0.80, 0.0, 10.316), Vector3(s * 0.80, 2.8, 10.316), Vector3(s * 0.738, 2.8, 10.316), Vector3(0, 0, -1))
		k.quad("obs", Vector3(s * 0.706, 0.0, 9.716), Vector3(s * 0.76, 0.0, 9.716), Vector3(s * 0.76, 2.8, 9.716), Vector3(s * 0.706, 2.8, 9.716), Vector3(0, 0, -1))      # (... and at the wall's own jamb, two)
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
	# the ceiling: the same morning, whatever the hour
	k.sweep("ashd", r, Kit.prof_coffer(3, 0.60, 0.20), BH, {"closed": true})
	var sky := Plan.rect(-4.2, 3.9, 4.2, 7.8)
	k.flat("g.dawn", sky, 5.58, false)
	for i in 4:
		var a := sky[i]
		var b := sky[(i + 1) % 4]
		var n := (Vector2(0, 5.85) - (a + b) * 0.5).normalized()
		k.quad("ashd", Vector3(a.x, 5.40, a.y), Vector3(b.x, 5.40, b.y), Vector3(b.x, 5.58, b.y), Vector3(a.x, 5.58, a.y), Vector3(signf(n.x) if absf(n.x) > absf(n.y) else 0.0, 0, signf(n.y) if absf(n.y) >= absf(n.x) else 0.0))
	for j in 8:
		k.bx("brzb", -4.2 + 1.2 * j - 0.02, 5.33, 3.9, -4.2 + 1.2 * j + 0.02, 5.40, 7.8, 0.0, "tns")
	for j in 4:
		k.bx("brzb", -4.2, 5.34, 3.9 + 1.3 * j - 0.02, 4.2, 5.40, 3.9 + 1.3 * j + 0.02, 0.0, "tew")
	_sleeper(k, z, Vector3(-3.35, 0, 5.75))
	# the tube's mouth, and what a generation's unopened petitions come to: the old ones, at the foot, were sent up after the Heir, and this winter's
	# fall on top. They have reached the mouth, and still they come. A lamp on it, so that nobody can say it was not seen
	k.push(k.at(Vector3(6.0, 0, 5.85), -PI * 0.5))
	k.bx("ashd", -0.68, 0.50, 0.0, 0.68, 4.0, 0.06, 0.02, "n")
	k.push(Transform3D(Basis.from_scale(Vector3(1.55, 1.55, 1.55)), Vector3(0, 1.86, 0.05)))
	k.put(mouth(k, 1.38, 14), Transform3D.IDENTITY)
	k.pop()
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(0.44, 2.95, 0.05), Vector3(0.44, 2.95, 0.30), Vector3(0.44, 3.30, 0.42), Vector3(0.10, 3.36, 1.30)]), 0.16, 5), 0.014, 8)
	k.lathe_at("brass", Vector2(0.10, 1.30), PackedVector2Array([Vector2(0.018, 3.40), Vector2(0.034, 3.36), Vector2(0.050, 3.31), Vector2(0.150, 3.20), Vector2(0.154, 3.185), Vector2(0.146, 3.19), Vector2(0.045, 3.30)]), 24)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.10, 3.225, 1.30)))
	k.ball("g.lamp", Vector3.ZERO, 0.045, 12)
	k.pop()
	k.pop()
	slide(k, k.at(Vector3(5.94, 0, 5.85), -PI * 0.5), 1900, 2.35, 2.55, 1.52, 7)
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


## somebody lies here in black water, masked, breathing four times a minute: the wet silk over the chest comes up out of it and the water
## closes again. The head is at the far end, on a stone, so that the shut face looks at whoever comes in from the car. A servitor stands by
const LEVEL := 0.58          # the water; the rim is forty millimetres over it
static func _sleeper(k: Kit, z: Node3D, at: Vector3) -> void:
	var host: Node = z.get("host")
	k.push(Transform3D(Basis.IDENTITY, at))
	k.prism("blk", Kit.cruci(0.92, 1.55, 3, 0.09), 0.0, 0.12)
	var out := Kit.cruci(0.72, 1.40, 2, 0.08)
	var inn := Kit.cruci(0.585, 1.265, 2, 0.08)
	k.taper("blk", Kit.cruci(0.50, 1.14, 2, 0.08), 0.12, out, 0.56, {})
	k.prism("blk", out, 0.56, LEVEL + 0.04, {"top": false})
	k.band("blk", out, inn, LEVEL + 0.04, true)
	k.band("gilt", Kit.cruci(0.662, 1.342, 2, 0.08), Kit.cruci(0.648, 1.328, 2, 0.08), LEVEL + 0.044, true)
	for i in inn.size():      # inside, down to the water and a little under it
		var a := inn[i]
		var b := inn[(i + 1) % inn.size()]
		var n := Vector2(b.y - a.y, a.x - b.x)
		n = n if n.dot(a + b) < 0.0 else -n
		k.quad("blk", Vector3(a.x, LEVEL - 0.05, a.y), Vector3(b.x, LEVEL - 0.05, b.y), Vector3(b.x, LEVEL + 0.04, b.y), Vector3(a.x, LEVEL + 0.04, a.y), Vector3(n.x, 0, n.y).normalized())
	k.flat("w.sleep", inn, LEVEL)
	k.sol_box(-0.72, 0.0, -1.40, 0.72, LEVEL + 0.04, 1.40)
	# the stone under the head, the head, and the cowl's hem afloat round it
	k.push(Transform3D(Basis(Vector3(1, 0, 0), 0.32), Vector3(0, LEVEL - 0.02, -1.00)))
	k.bx("blk", -0.15, -0.10, -0.07, 0.15, 0.085, 0.07, 0.03)
	k.pop()
	var hd := Transform3D(Basis(Vector3(1, 0, 0), -0.94), Vector3(0, LEVEL + 0.078, -0.84))
	k.push(hd)
	Face.draw(k, "hd.w", 0.092, 0.118, 46, 66)
	k.pop()
	var cowl: Array = []
	var g := RandomNumberGenerator.new()
	g.seed = 41
	var ph := g.randf() * TAU
	for q in 8:      # out from the edge of the face, down to the water, and away over it
		var row := PackedVector3Array()
		var f := q / 7.0
		for i in 57:
			var a := TAU * (i % 56) / 56.0
			var o := Vector2(cos(a) * 0.80, sin(a) * 1.24 - 0.02) * 0.092
			var in3: Vector3 = hd * Vector3(o.x * (1.0 + 0.10 * f), o.y * (1.0 + 0.08 * f), -0.010 - 0.075 * f)
			var far := (0.135 + 0.125 * f) * (1.0 + 0.07 * sin(a * 3.0 + ph) + 0.03 * sin(a * 8.0 + ph * 2.0))
			var on := Vector3(cos(a) * far * 0.95, LEVEL + 0.008 + 0.0025 * sin(a * 14.0 + f * 4.0) - 0.030 * smoothstep(0.45, 1.0, f), -0.86 - sin(a) * far * 1.02)
			row.append(in3.lerp(on, smoothstep(0.10, 0.62, f)))
		cowl.append(row)
	k.sheet("silk.wet", cowl, true, -1.0, true)
	# two hands, open, as they were left
	for s: float in [-1.0, 1.0]:
		# (they are of the Refuge's make, jointed at the wrist; the wrist lies lower than the palm, and the water has the arm)
		k.push(Transform3D(Basis(Vector3.UP, PI + s * 0.16) * Basis(Vector3(1, 0, 0), 0.40) * Basis(Vector3(0, 0, 1), s * 0.12), Vector3(s * 0.285, LEVEL - 0.016, 0.10 - 0.05 * s)))
		Refuge._hand(k, -s, "hd.w", "hd.w")
		k.pop()
	# the frame over it: four posts, a rail, a lamp drawn down over the face, three lines from the vessel, one of which drips
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.prism("brz", Kit.cruci(0.022, 0.022, 2, 0.006, Vector2(s * 0.84, e * 1.42)), 0.12, 2.52)
			if not (s > 0.0 and e > 0.0):
				k.ball("brass", Vector3(s * 0.84, 2.55, e * 1.42), 0.034, 10)
		k.bx("brz", s * 0.84 - 0.016, 2.44, -1.42, s * 0.84 + 0.016, 2.48, 1.42, 0.0)
	for e: float in [-1.42, -1.02, 0.42, 1.42]:
		k.bx("brz", -0.84, 2.44, e - 0.016, 0.84, 2.48, e + 0.016, 0.0)
	k.tube("brz", PackedVector3Array([Vector3(0.24, 2.46, -1.02), Vector3(0.24, 2.06, -1.02)]), 0.008, 8)
	k.lathe_at("brass", Vector2(0.24, -1.02), PackedVector2Array([Vector2(0.012, 2.10), Vector2(0.034, 2.07), Vector2(0.040, 2.03), Vector2(0.092, 1.955), Vector2(0.095, 1.945), Vector2(0.088, 1.95), Vector2(0.034, 2.02)]), 22)
	k.ball("g.white", Vector3(0.24, 1.972, -1.02), 0.026, 10)
	for q: Array in [[0.16, 0.20, 0.10], [0.24, 0.42, -0.08], [-0.20, 0.36, LEVEL + 0.10]]:
		var x: float = q[0]
		var foot := Vector3(x * 1.5, LEVEL - 0.03, q[1]) if float(q[2]) < 0.5 else Vector3(-0.20, q[2], 0.36)
		k.tube("glass", Kit.bend(PackedVector3Array([Vector3(x * 0.3, 2.20, 0.42), Vector3(x * 1.7, 1.62, 0.42), Vector3(x * 1.8, 1.05, 0.40), foot]), 0.3), 0.006, 6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.30, 0.42)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, -0.17), Vector2(0.07, -0.15), Vector2(0.085, -0.04), Vector2(0.05, 0.06), Vector2(0.02, 0.10), Vector2(0.02, 0.14)]), 18)
	k.pop()
	k.pop()
	# the silk over the breast, the knees and the feet: what shows of a body that has been let go of
	var c := Kit.new()
	var rest := Kit.new()
	var hgt := func(x: float, zz: float) -> float:
		var y := -0.050
		y = maxf(y, 0.030 - pow(absf(x) / 0.20, 2.2) * 0.070 - pow(absf(zz + 0.40) / 0.25, 2.4) * 0.070)        # the breast
		return y
	var legs := func(x: float, zz: float) -> float:
		var y := -0.050
		for s: float in [-1.0, 1.0]:
			y = maxf(y, 0.028 - pow((x - s * 0.095) / 0.085, 2.0) * 0.050 - pow((zz - 0.44) / 0.17, 2.0) * 0.050)
			y = maxf(y, 0.040 - pow((x - s * 0.070) / 0.055, 2.0) * 0.050 - pow((zz - 0.90) / 0.060, 2.0) * 0.050)
		return y
	for q: Array in [[c, hgt, -0.66, -0.10], [rest, legs, 0.22, 1.02]]:
		var rows: Array = []
		for j in 29:
			var zz := lerpf(q[2], q[3], j / 28.0)
			var row := PackedVector3Array()
			for i in 33:
				var x := -0.24 + 0.48 * i / 32.0
				var y: float = (q[1] as Callable).call(x, zz)
				row.append(Vector3(x, y + 0.0035 * sin(x * 74.0 + zz * 9.0 + 1.3 * sin(zz * 13.0)) + 0.002 * sin(x * 31.0 - zz * 40.0), zz))
			rows.append(row)
		(q[0] as Kit).sheet("silk.wet", rows, false, -1.0)
	z.call("mover", "SleepersKnees", rest, Transform3D(Basis.IDENTITY, at + Vector3(0, LEVEL, 0)))
	var body: Node3D = z.call("mover", "Sleeper", c, Transform3D(Basis.IDENTITY, at + Vector3(0, LEVEL, 0)))
	var bead := Kit.new()      # (the same lamp as over the doors outside: alive)
	bead.ball("g.alive", Vector3.ZERO, 0.036, 12, 1.2)
	bead.lathe("brass", PackedVector2Array([Vector2(0.030, -0.055), Vector2(0.040, -0.030), Vector2(0.036, -0.018)]), 12)
	var lamp: Node3D = z.call("mover", "Pulse", bead, Transform3D(Basis.IDENTITY, at + Vector3(0.84, 2.575, 1.42)))
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var b := 0.5 + 0.5 * sin(float(st["t"]) * TAU / 15.0)
		b = b * b * (3.0 - 2.0 * b)
		body.position.y = at.y + LEVEL - 0.022 + 0.030 * b
		for q: Node in lamp.get_children():
			if q is GeometryInstance3D:
				(q as GeometryInstance3D).set_instance_shader_parameter("dim", 0.25 + 0.95 * b))
	var a := Servant.steward(z, "Keeper", k.at(at + Vector3(-1.60, 0, -0.35), PI * 0.5), {"cloth": "musl", "sash": "dam", "glow": "g.alive"})
	a["bow"] = 0.9
	(a["head"] as Node3D).rotation = Vector3(0.40, 0.0, 0.0)
	z.call("use", at + Vector3(0.75, 0.9, 0.0), "Listen", func(_c: Dictionary) -> bool:
		host.call("toast", "Four breaths a minute", "The silk comes up out of the water, and the water closes over it again. So this is who hears petitions. I stood there and listened in my turn. The servitor did not look round. It appears to have decided that I am a draught.", 11.0)
		return true, {"sub": "The face is the one on the seals. The hands are the Refuge's work", "reach": 2.6})


## the post still comes: a letter is pushed out past the others, swings down on the air, and is one of them
static func _post(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	var c := Kit.new()
	var src: Kit = k.parts[packet(k, 0)]
	for key: String in src.bufs:
		c.bufs[key] = src.bufs[key]
	var n: Node3D = z.call("mover", "Falling", c, Transform3D(Basis.IDENTITY, Vector3(4.9, 0.93, 5.75)))
	var st := {"t": 6.0, "sd": 1}
	z.call("tick", func(dt: float) -> void:
		var t: float = float(st["t"]) + dt
		if t > 17.0:
			t = 0.0
			st["sd"] = int(st["sd"]) + 1
			host.call("sound", "capsule", (z as Node3D).transform * Vector3(5.6, 1.8, 5.85), 0.8)
		st["t"] = t
		if t > 4.0:
			return
		var h := posmod(int(st["sd"]) * 7919, 100) / 100.0
		var from := Vector3(5.50, 1.74, 5.85)
		var land := Vector3(4.62 - 0.45 * h, 0.80 - 0.33 * h, 5.85 + 1.0 * (h - 0.5))
		var f := clampf(t / 1.5, 0.0, 1.0)      # paper falls at its own pace, and not straight
		var p := Vector3(lerpf(from.x, land.x, sqrt(f)), lerpf(from.y, land.y, f), lerpf(from.z, land.z, f) + 0.10 * sin(f * 7.0) * (1.0 - f))
		var s2 := clampf((t - 1.5) / 0.9, 0.0, 1.0)      # ... and slides a little when it is down
		s2 = 1.0 - (1.0 - s2) * (1.0 - s2)
		p += Vector3(-0.22, -0.135, 0.0) * s2
		var sway := (1.0 - f) * sin(f * 11.0)
		n.transform = Transform3D(Basis(Vector3(0, 0, 1), 0.52 * f + 0.7 * sway) * Basis(Vector3(1, 0, 0), 0.5 * (1.0 - f) * cos(f * 9.0)) * Basis(Vector3.UP, h * 5.0 + 2.2 * f), p + Vector3(0, 0.018, 0)))
	z.call("use", Vector3(4.2, 0.7, 5.0), "Lay my own on the heap", func(_c: Dictionary) -> bool:
		host.call("leave", "petition", z, MINE, 0.5, "It is the only one here that was brought by hand", Vector3(-0.55, 1.0, -0.12).normalized())
		host.call("sound", "paper", (z as Node3D).transform * MINE, 0.5)
		host.call("toast", "I laid it on the top", "The seal has not been broken, and will not be. It is, however, the only one here that was brought by hand." + (" It has had its answer. I thought that it ought to be filed." if host.call("has", "sister") else ""), 10.0)
		return true, {"sub": "To be told a name", "reach": 2.4, "until": func() -> bool: return not host.call("carries", "petition")})
	z.call("use", Vector3(4.2, 0.7, 5.9), "Look through the letters", func(_c: Dictionary) -> bool:
		if not host.call("has", "tally"):
			host.call("toast", "There is none of mine", "I asked for nothing. Every one of the others did. No seal in the heap has been broken.", 10.0)
			return true
		host.call("set_flag", "found_petition", true)
		var f: Array = Petitions.FORMS[int(host.call("flag", "petition", 9))]
		host.call("toast", "It is on the top", "Number %s: the form %s, in my own hand. It got here before I did. The seal has not been broken. None of them has been." % [Petitions.TALLY, f[2]], 13.0)
		return true, {"sub": "Four thousand of the State's letters, as they fell", "reach": 3.0, "first": 0.3})      # (one heap, two deeds: from in front of either that one is offered)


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
			1: k.wall("plas", a, b, 0.4059, 0.0, MH, [{"s": 2.5, "w": 1.4, "y": 0.0, "h": 2.8}], o)
			3: k.wall("plas", a, b, 0.62, 0.0, MH, [{"s": 2.5, "w": 1.6, "y": 0.0, "h": 2.9}], o)
			4: k.wall("plas", a, b, 1.0, 0.0, MH, [{"s": 2.5, "w": 2.7, "y": 0.0, "h": 3.7, "head": "step", "n": 3, "rise": 0.8, "nosill": true, "shut": true, "fill": "velv", "fill_d": 0.95, "metres": true}], o.merged({"orders": 1, "od": 0.16, "os": 0.14, "revkey": "gilt"}, true))
			_: k.wall("plas", a, b, 0.3, 0.0, MH, [], o)
		var t: Transform3D = Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y))
		if j == 4:               # (the floor goes on into the niche)
			k.push(t)
			k.flat("wood", Plan.rect(-1.60, -1.20, 1.60, 0.0), 0.0)
			k.pop()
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
	k.put(Parts.drum(k, 1.1, 0.34), k.at(Vector3(M.x, MH + 0.40, M.y)))
	# j = 0: the desk, where the Heir's hand has been written for forty years: first to dictation, and then without
	var F := func(j: int, out: float, x: float, y := 0.0, turn := 0.0) -> Transform3D:
		var a := deg_to_rad(30.0 + 60.0 * j)
		return Transform3D(Basis(Vector3.UP, atan2(-cos(a), -sin(a))), Vector3(M.x + cos(a) * 4.33, 0, M.y + sin(a) * 4.33)) * Transform3D(Basis(Vector3.UP, turn), Vector3(x, y, out))
	k.put(Parts.desk(k, 1), F.call(0, 0.62, 0.0))
	var ch: Transform3D = F.call(0, 1.62, 0.1, 0.0, PI + 0.25)
	z.call("prop", "et_court_censorate_chair", ch.origin, ch.basis.get_euler().y)
	k.put(Parts.lamp(k, "g.lamp", 2.1), F.call(0, 0.45, -1.75))
	# j = 5: what was answered, forty years of it, tied up by the quarter; j = 2: a bed no wider than its owner
	k.push(F.call(5, 0.0, 0.0))
	_answers(k)
	k.pop()
	var bd: Transform3D = F.call(2, 0.98, -0.35, 0.0, PI * 0.5)
	z.call("prop", "eternian_common_bed", bd.origin, bd.basis.get_euler().y, 0.92)
	var cs: Transform3D = F.call(2, 0.45, 1.7)
	z.call("prop", "eternian_common_chest", cs.origin, cs.basis.get_euler().y, 0.8)
	# j = 4: the robe on its stand; the face that goes over it hangs by itself, beside the way out
	k.push(F.call(4, -0.52, 0.0))
	k.bx("blk", -1.3, 0.0, -0.42, 1.3, 0.14, 0.40, 0.012, "bn")
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.0, -0.02, 0.92)))
	Last._robe(k, z, "dam", 0.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.bx("g.dim", s * 1.18 - 0.02, 0.5, -0.36, s * 1.18 + 0.02, 3.0, -0.33, 0.0, "n")
	k.sol_box(-1.3, 0.0, -0.5, 1.3, 2.4, 0.32)
	k.pop()
	# a board of black velvet, a hook, one lamp: white, shut-eyed, the face of the one who lies in the next room, at the height of a face
	k.push(F.call(3, 0.0, 1.62, 1.62))
	k.bx("velv", -0.24, -0.40, 0.0, 0.24, 0.36, 0.030, 0.0, "n")
	for q: Array in [[-0.265, -0.425, -0.235, 0.385], [0.235, -0.425, 0.265, 0.385], [-0.235, -0.425, 0.235, -0.395], [-0.235, 0.355, 0.235, 0.385]]:
		k.bx("gilt", q[0], q[1], 0.0, q[2], q[3], 0.045, 0.006, "n")
	k.tube("brass", PackedVector3Array([Vector3(0, 0.245, 0.02), Vector3(0, 0.245, 0.075), Vector3(0, 0.262, 0.080)]), 0.006, 8, true)
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(0, 0.60, 0.0), Vector3(0, 0.60, 0.16), Vector3(0, 0.86, 0.34), Vector3(0, 0.86, 0.98)]), 0.10, 4), 0.009, 8)
	k.bx("brass", -0.05, 0.55, 0.0, 0.05, 0.65, 0.012, 0.004, "n")
	k.push(Transform3D(Basis(Vector3(1, 0, 0), 0.82), Vector3(0, 0.86, 0.98)))
	k.lathe("brass", PackedVector2Array([Vector2(0.012, 0.03), Vector2(0.030, 0.0), Vector2(0.036, -0.045), Vector2(0.072, -0.10), Vector2(0.075, -0.11), Vector2(0.068, -0.105), Vector2(0.030, -0.05)]), 20)
	k.ball("g.white", Vector3(0, -0.086, 0), 0.022, 10)
	k.pop()
	k.pop()
	var face := Kit.new()
	Face.draw(face, "hd.w", 0.105, 0.125, 46, 66)
	face.tube("velv", PackedVector3Array([Vector3(-0.088, 0.03, -0.012), Vector3(-0.075, 0.16, -0.020), Vector3(0, 0.244, -0.006), Vector3(0.075, 0.16, -0.020), Vector3(0.088, 0.03, -0.012)]), 0.0045, 6)
	var hung: Node3D = z.call("mover", "ProxysFace", face, (F.call(3, 0.066, 1.62, 1.62) as Transform3D) * Transform3D(Basis(Vector3(1, 0, 0), -0.08), Vector3.ZERO))
	z.call("use", (F.call(3, 0.30, 1.62, 1.55) as Transform3D).origin, "Put on the proxy's face", func(_c: Dictionary) -> bool:
		host.call("set_flag", "proxy", true)
		host.call("wear_mask", true)
		hung.visible = false
		host.call("toast", "It fits", "From here on I am whoever lives in this room. For forty years the State has had letters from me, in a good, plain hand. At first I put what I was told. Later I put what must have been meant. Since the frost I put that it is in hand.", 11.0)
		return true, {"sub": "White, and shut. It is the face in the water", "reach": 2.6, "until": func() -> bool: return bool(host.call("has", "proxy"))})
	z.call("use", (F.call(0, 0.9, 0.0, 1.0) as Transform3D).origin, "Read what is on the desk", func(_c: Dictionary) -> bool:
		host.call("toast", "A fair copy", "“The Heir thanks you for your patience. The matter is in hand.” There are nine of these, with a place for a name on each. The ink on the last is still wet, and the name on it is mine. I wrote to them once, by mistake, in my first year. I had asked whether one gets used to it.", 11.0)
		return true, {"sub": "A good, plain hand", "reach": 2.4})


## the wall of answers: a case of pigeonholes from the floor to over one's head, a quarter's fair copies tied with green tape in each, so a
## hundred and sixty for the forty years: the oldest brown and as thick as the hole will take, the latest a sheet; four columns are empty still
static func _answers(k: Kit) -> void:
	var W := 3.12
	var H := 3.42
	var nx := 13
	var ny := 18
	var dx := W / nx
	var y0 := 0.16
	var dy := (H - y0 - 0.06) / ny
	k.bx("wood", -W * 0.5 - 0.07, 0.0, 0.0, W * 0.5 + 0.07, y0, 0.34, 0.01, "bn")
	k.bx("wood", -W * 0.5 - 0.09, H - 0.06, 0.0, W * 0.5 + 0.09, H + 0.03, 0.36, 0.014, "n")
	k.bx("velv", -W * 0.5, y0, 0.0, W * 0.5, H - 0.06, 0.03, 0.0, "tbnew")      # (lined: on wood the lamp drew a lit strip in every empty hole, and one took it for paper)
	for i in nx + 1:
		var x := -W * 0.5 + dx * i
		var t := 0.035 if i in [0, nx] else 0.009
		k.bx("wood", x - t, y0, 0.03, x + t, H - 0.06, 0.315 if t > 0.02 else 0.30, 0.0, "tbn")
	for j in range(1, ny):
		k.bx("wood", -W * 0.5, y0 + dy * j - 0.007, 0.03, W * 0.5, y0 + dy * j + 0.007, 0.295, 0.0, "new")
	k.sol_box(-W * 0.5 - 0.07, 0.0, 0.0, W * 0.5 + 0.07, H, 0.34)
	var g := RandomNumberGenerator.new()
	g.seed = 1960
	for i in nx:
		for j in ny:
			var n := i * ny + (ny - 1 - j)      # (they were begun at the top left)
			var full := g.randf()
			var skew := g.randf_range(-0.10, 0.10)
			var back := g.randf_range(0.0, 0.05)
			if n >= 160:
				continue
			var much := 1.0 - smoothstep(62.0, 150.0, float(n) + 14.0 * (full - 0.5))      # (how much there still was to say)
			var h := maxf(dy * (0.52 + 0.38 * full) * much, 0.004)
			var yb := y0 + dy * j + 0.0075
			k.push(Transform3D(Basis(Vector3.UP, skew), Vector3(-W * 0.5 + dx * (i + 0.5), yb, 0.165 - back)))
			var key: String = "parch.o" if n < 96 + int(full * 40.0) else "parch"
			k.bx(key, -0.097, 0.0, -0.09, 0.097, h, 0.10, 0.004, "bn")
			for q in 2 if h > 0.03 else 0:      # (the edges of the sheets, and the tape round them)
				k.bx("parch.d", -0.0975, h * (0.30 + 0.36 * q), -0.09, 0.0975, h * (0.30 + 0.36 * q) + 0.0025, 0.1008, 0.0, "tbn")
			k.bx("neph", -0.010, -0.001, -0.09, 0.010, h + 0.003, 0.1035, 0.0, "bn")
			k.pop()


## half of the last door, and on it, in white, half of the face a proxy wears: it parts down the middle to let one by
static func _half(q: Kit, s: float) -> void:
	q.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.1, 0, 0)))
	Parts.leaf(q, 1.096, 3.0, "verd", s > 0.0, 2)      # (no handle on this side)
	q.pop()
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.66, 0.030)))
	q.bx("verd", minf(s * 0.40, s * 0.004), -0.62, 0.0, maxf(s * 0.40, s * 0.004), 0.58, 0.042, 0.010, "n")
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.040)))
	Face.draw(q, "hd.w", 0.36, 0.20, 52, 84, false, -0.86 if s < 0.0 else 0.0, 0.0 if s < 0.0 else 0.86)
	q.pop()
	q.pop()


## what stands in this room's doorway on the Well while the room itself is not drawn: its door, shut
static func blind(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI / 6.0), Vector3(Plan.QD.x - DN.x * 0.5, 0, Plan.QD.y - DN.y * 0.5)))
	for s: float in [-1.0, 1.0]:
		_half(k, s)
	k.pop()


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
		for q: Array in [[-0.5, 0.0], [e - 1.0, -0.5 - BAY * NB]]:      # (before the first door and after the last: between them each bay stops one as deep as its door lies)
			k.sol_box(minf(s * w, s * (w + 0.8)), 0.0, q[0], maxf(s * w, s * (w + 0.8)), WH, q[1])
		for i in NB:
			var dark := s > 0.0 and i == 3
			var t := Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * w, 0, -0.5 - BAY * (i + 0.5)))
			k.put(_bay(k), t)
			k.put(_life(k, "g.gone" if dark else "g.alive"), t)
			var heap: int = [22, 60, 130, 12, 90, 34, 74, 150, 8, 48, 110, 20][(i * 2 + (1 if s > 0.0 else 0)) % 12]
			k.put(mouth(k, 2.52, 0 if heap < 24 else (5 if heap < 60 else 12)), t * Transform3D(Basis.IDENTITY, Vector3(1.72, 1.50, 0.0)))
			slide(k, t * Transform3D(Basis.IDENTITY, Vector3(1.72, 0, 0.06)), int(heap * 2.4), 0.34 + 0.0038 * heap, 0.30 + 0.0034 * heap, 0.03 + 0.0062 * heap, 40 + i * 2 + int(s),
				func(x: float, zz: float) -> bool: return not (absf(x - 0.78) < 0.42 and zz < 0.34))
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
		# ... and from the door to the first pier: half a metre of wall, without which the sky stood in both corners, floor to ceiling
		k.wall("ashd", Vector2(s * w, 0.0), Vector2(s * w, -0.5), 0.3, 0.0, WH, [], {"at": Vector2(0, -20), "solid": false})
		k.bx("blk", minf(s * w, s * (w - 0.07)), 0.0, -0.5, maxf(s * w, s * (w - 0.07)), 0.45, 0.0, 0.012, "bns")
		k.bx("ashd", minf(s * w, s * (w - 0.10)), 4.02, -0.5, maxf(s * w, s * (w - 0.10)), 4.14, 0.0, 0.0, "ns")
		k.bx("ashd", minf(s * w, s * (w - 0.16)), 4.14, -0.5, maxf(s * w, s * (w - 0.16)), WH, 0.0, 0.0, "ns")
		# (a bay brings its pier on its left: the right-hand wall wants one more at the far end, the left-hand one at the near)
		k.put(_post_pier(k), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * w, 0, -0.5 - (BAY * NB if s > 0.0 else 0.0))))
		# (the end wall stands askew: on the short side the steps of the ceiling go on into it, or a corner of the ceiling is missing)
		var ec := e - (0.82 if s > 0.0 else 0.0)
		k.sweep("ashd", PackedVector2Array([Vector2(s * w, 0), Vector2(s * w, ec)]), Kit.prof_coffer(3, 0.45, 0.30), WH, {"at": Vector2(0, -18)})
		k.sweep("verd", PackedVector2Array([Vector2(s * (w - 0.42), 0), Vector2(s * (w - 0.42), ec)]), PackedVector2Array([Vector2(-0.01, 0), Vector2(0.040, 0), Vector2(0.040, 0.035), Vector2(-0.01, 0.035)]), WH + 0.262, {"at": Vector2(0, -18)})
	# the crown: a slot of the same morning, crossed by the ribs
	k.flat("felt.q", PackedVector2Array([Vector2(-0.9, 0), Vector2(0.9, 0), Vector2(0.9, -35.7), Vector2(-0.9, -36.7)]), WH + 0.90, false)
	k.flat("g.slot", PackedVector2Array([Vector2(-0.20, 0), Vector2(0.20, 0), Vector2(0.20, -35.7), Vector2(-0.20, -36.2)]), WH + 0.88, false)
	for s: float in [-1.0, 1.0]:                  # (the panes lie in a frame, a bar to every ell of them)
		k.bx("verd", minf(s * 0.18, s * 0.25), WH + 0.80, -35.6, maxf(s * 0.18, s * 0.25), WH + 0.90, -0.1, 0.0, "tns")
	for i in 38:
		k.bx("verd", -0.20, WH + 0.835, -0.95 * i - 0.52, 0.20, WH + 0.88, -0.95 * i - 0.48, 0.0, "tew")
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
	z.call("door", "Inward", k.at(D, PI / 6.0), 2.2, 3.0, func(q: Kit) -> void: _half(q, -1.0), func(q: Kit) -> void: _half(q, 1.0),
		{"near": 2.6, "when": func() -> bool: return bool(host.call("has", "proxy")) or bool(past.call())})
	k.quad("blk", Vector3(D.x, 0.001, D.z) + Vector3(-1.1 * 0.866 + 0.25, 0, 1.1 * 0.5 + 0.433), Vector3(D.x, 0.001, D.z) + Vector3(1.1 * 0.866 + 0.25, 0, -1.1 * 0.5 + 0.433), Vector3(D.x, 0.001, D.z) + Vector3(1.1 * 0.866 - 0.25, 0, -1.1 * 0.5 - 0.433), Vector3(D.x, 0.001, D.z) + Vector3(-1.1 * 0.866 - 0.25, 0, 1.1 * 0.5 - 0.433), Vector3.UP)
	var din := D - Vector3(DN.x, 0, DN.y) * 0.9
	z.call("use", din + Vector3(0, 1.3, 0), "Push", func(_c: Dictionary) -> bool:
		if host.call("has", "proxy"):
			host.call("toast", "It gives way", "A door that opens inward opens for a proxy. Behind it there are voices, and water.", 7.0)
		else:
			host.call("toast", "It opens inward", "There is no handle on this side. It would let somebody in. Under it there is a line of warm light, and it smells of tea.", 9.0)
		return true, {"sub": "The only door here that has been used today", "reach": 2.4})
	var P := func(x: float, y: float, zz: float) -> Vector3: return T * Vector3(x, y, zz)
	z.call("use", P.call(w - 0.4, 1.3, -0.5 - BAY * 3.5), "Listen at the door", func(_c: Dictionary) -> bool:
		host.call("toast", "Nothing", "The lamp over this one has gone out. The tray in front of it was set down this morning.", 8.0)
		return true, {"sub": "Bronze, leather, forty centimetres of felt", "reach": 2.2})
	z.call("use", P.call(-w + 0.4, 1.3, -0.5 - BAY * 1.5), "Listen at the door", func(_c: Dictionary) -> bool:
		host.call("toast", "A page is turned", "I waited to hear the next one. After a while I understood that I was holding my breath, and that they might be too.", 9.0)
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
	Servant.beat(z, Servant.steward(z, "Walker", k.at(pts[0]), {"cloth": "felt.q", "sash": "quilt", "holds": "lamp", "glow": "g.warm", "s": 0.96}), pts, 0.42, 15.0, 0.62)


## one bay of one side: a padded door in a stepped frame, barred and sealed, a mouth for the post, cloth on either hand
static func _bay(k: Kit) -> String:
	if k.has_part("qbay"):
		return "qbay"
	quilt(k, "quilt", 0.80, 3.3, 4, 14)
	var p := k.part("qbay", 0.0)
	p.wall("ashd", Vector2(-2.5, 0), Vector2(2.5, 0), 0.8, 0.0, WH, [{"s": 2.5, "w": 1.9, "y": 0.0, "h": 3.1, "shut": true, "nosill": true, "fill": "brzb", "fill_d": 0.58, "metres": true}], {"at": Vector2(0, 5), "orders": 3, "od": 0.10, "os": 0.10, "revkey": "ashd", "sillkey": "blk", "solid": false})
	p.quad("blk", Vector3(-1.30, 0.0, 0.0), Vector3(1.30, 0.0, 0.0), Vector3(1.30, 0.0, -0.62), Vector3(-1.30, 0.0, -0.62), Vector3.UP)      # (the floor goes in under the door)
	p.bx("brass", -0.95, 0.0, -0.56, 0.95, 0.012, -0.50, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		p.sol_prism(PackedVector2Array([Vector2(s * 2.5, 0.0), Vector2(s * 1.25, 0.0), Vector2(s * 0.95, -0.3), Vector2(s * 0.95, -0.8), Vector2(s * 2.5, -0.8)]), 0.0, WH)
	p.sol_box(-0.95, 0.0, -0.8, 0.95, WH, -0.38)      # (its bar, not its leaf: one leans against that)
	for s: float in [-1.0, 1.0]:
		var q := Kit.new()
		quilt(q, "felt.q", 0.84, 2.86, 6, 20, 0.04)
		var src: Kit = q.parts["quilt_felt.q_84_286"]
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
	p.bx("ashd", -2.5, 4.02, 0.0, 2.5, 4.14, 0.10, 0.0, "new")
	p.bx("ashd", -2.5, 4.14, 0.0, 2.5, WH, 0.16, 0.0, "new")
	_pier_at(p, 2.5)
	return "qbay"


static func _pier_at(p: Kit, x: float) -> void:
	p.bx("ashd", x - 0.32, 0.0, 0.0, x + 0.32, WH - 0.10, 0.20, 0.02, "bnt")
	p.bx("ashd", x - 0.20, 0.0, 0.20, x + 0.20, WH - 0.10, 0.27, 0.015, "bnt")
	p.bx("verd", x - 0.012, 0.7, 0.27, x + 0.012, WH - 0.8, 0.277, 0.0, "tbn")
	p.bx("blk", x - 0.38, 0.0, 0.0, x + 0.38, 0.45, 0.33, 0.012, "bn")
	p.sol_box(x - 0.38, 0.0, -0.1, x + 0.38, 0.45, 0.33)
	p.sol_box(x - 0.32, 0.45, -0.1, x + 0.32, WH - 0.1, 0.20)
	p.sol_box(x - 0.20, 0.45, 0.20, x + 0.20, WH - 0.1, 0.27)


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
	Last.chamber_light(z, CAR)
	# the morning
	z.call("area", Vector3(0, 4.72, 5.85), Vector3.DOWN, 8.2, 3.7, cool, 0.17, 9.0, {"fog": 0.8, "spec": 0.5, "shadow": true})
	z.call("spot", Vector3(-3.11, 1.94, 4.73), Vector3(-3.35, 0.64, 5.06), Color(1.0, 0.94, 0.84), 2.6, 3.2, 40.0, {"att": 0.8, "fog": 0.5, "spec": 0.5, "shadow": true, "size": 0.03, "edge": 1.4, "name": "OnTheWater"})
	z.call("omni", Vector3(-3.11, 1.86, 4.73), Color(1.0, 0.94, 0.84), 0.10, 2.4, {"att": 1.0, "fog": 0.0, "spec": 0.0})
	z.call("spot", Vector3(4.70, 3.17, 5.75), Vector3(5.05, 0.60, 5.85), Color(1.0, 0.90, 0.72), 3.4, 5.2, 42.0, {"att": 0.8, "fog": 0.5, "spec": 0.3, "shadow": true, "size": 0.04, "edge": 1.2, "name": "OnTheHeap"})
	z.call("omni", Vector3(4.70, 3.06, 5.75), Color(1.0, 0.90, 0.72), 0.14, 3.0, {"att": 1.0, "fog": 0.0, "spec": 0.0})
	# the proxy's lamps, the only warm ones
	z.call("omni", Vector3(Plan.QM.x, 3.45, Plan.QM.y), Color(1.0, 0.82, 0.60), 1.45, 7.6, {"att": 0.95, "fog": 0.2, "spec": 0.4, "shadow": true, "size": 0.12, "cube": true})
	z.call("omni", Vector3(2.4, 1.75, -1.0), warm, 0.55, 4.0, {"att": 1.1, "fog": 0.4, "spec": 0.4})
	z.call("spot", Vector3(Plan.QM.x + 0.4, 4.1, Plan.QM.y - 2.6), Vector3(Plan.QM.x - 0.1, 1.2, Plan.QM.y - 4.8), Color(1.0, 0.84, 0.60), 1.9, 5.5, 26.0, {"fog": 0.3, "spec": 0.9, "shadow": true, "name": "OnTheRobe"})
	# ... and one white: on the face (its own lamp stands where the wall j = 3 has it)
	var a3 := deg_to_rad(210.0)
	var fx := Transform3D(Basis(Vector3.UP, atan2(-cos(a3), -sin(a3))), Vector3(Plan.QM.x + cos(a3) * 4.33, 0, Plan.QM.y + sin(a3) * 4.33))
	z.call("spot", fx * Vector3(1.62, 2.40, 0.92), fx * Vector3(1.62, 1.58, 0.06), Color(1.0, 0.96, 0.90), 2.8, 2.8, 27.0, {"att": 0.8, "fog": 0.4, "spec": 0.5, "shadow": true, "size": 0.02, "edge": 1.4, "name": "OnTheFace"})
	# the corridor: a long thin sky, a bead over every door, and at the end a line of the Forum's day under the door
	var l: Light3D = z.call("area", Vector3(0, WH + 0.80, -17.9), Vector3.DOWN, 0.5, 34.0, cool, 0.62, 9.0, {"fog": 0.8, "spec": 0.4})
	l.transform = T * l.transform
	for i in NB:
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and i == 3:
				continue
			z.call("omni", T * Vector3(s * (Plan.QW - 0.20), 3.56, -0.5 - BAY * (i + 0.5)), Color(0.62, 0.90, 1.0), 0.62, 3.2, {"att": 1.0, "fog": 0.6, "spec": 0.5})
	# ... and one white, as over the desk where its likeness hangs: on the face across the last door
	var fd := Vector3(Plan.QD.x - DN.x * 0.62, 0, Plan.QD.y - DN.y * 0.62)
	z.call("spot", fd - Vector3(DN.x, 0, DN.y) * 1.35 + Vector3(0, 3.55, 0), fd + Vector3(0, 1.60, 0), Color(1.0, 0.97, 0.92), 3.6, 4.2, 20.0, {"att": 0.7, "fog": 0.3, "spec": 0.4, "shadow": true, "size": 0.04, "edge": 1.0, "name": "OnTheLastFace"})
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
