extends RefCounted
## THE WAY UP, as it is built: bridge, gate, pool, broad steps, forecourt, the cliff and the stair folded across it, the terrace, the roof over the Hall. (Who stands there, what is written
## and what can be done is ls_z_front.gd's.)
##
##   ONE LINE OF WATER goes the whole way, and one walks up beside it. The house drinks its own roofs: what falls on eight thousand square metres of tile and lime comes out into a bowl at the end of the
##   terrace, runs down in the head of the stair's own wall (a hand can stay in it from the door to the forecourt), through a bowl at either turn, over the forecourt in the paving, down the middle of
##   the broad steps, lies still for a hundred and ten metres so that the house can stand in it, goes under the gate, and falls into the mere.
##
##   A WHITE LINE ON A GREY CLIFF: the stair is limewashed and what it is folded across is living granite. Where masonry begins nobody could say: a white wall goes down into the rock and the
##   rock comes up through it (`_rock`: a sheet worn out of the same plane the wall stands in; low down it is before the wall, high up behind it, and between the two chance decides).

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const Land := preload("res://longsong/ls_land.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const WARD := -7.5
const TOP := 31.0
const RISE := 0.155208              # a hundred and ninety-two of them from the first landing to the terrace
const T := 0.55                     # how thick the stair's wall is
const W := 5.45                     # from it to the rock
## the runs of the Great Stair: x and y at the foot, which way it climbs, z of its outer face, how long it is, [steps, landing, steps ...]
const RUNS := [
	[4.0, 1.2, 1.0, -14.0, 30.0, [22, 2.4, 21]],
	[34.0, 7.873944, -1.0, -8.0, 68.0, [33, 2.4, 33, 2.4, 33]],
	[-34.0, 23.239536, 1.0, -2.0, 34.0, [25, 2.4, 25]]]
const OLD_STEP := [1, 57]           # (one of them is from somewhere else: the hundred and first)
const BROAD := [-50.0, -30.0, 16, 0.36, 1.36, 18.0]      # the broad steps: z0, z1, steps in a flight (three), tread, landing, half their breadth
const POOL := [7.0, -174.4, -54.0, -7.535]                # half its breadth, z0, z1, its water
const CROSS := -110.0                                    # where one can go over it, or stand in the middle of it
const FALL_K := 0.15625


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	F.materials(m)
	(load("res://longsong/ls_out.gd") as GDScript).call("land_materials", m)
	for q: Array in [["w.still", 0.0035, 0.02, 1.0], ["w.pool", 0.0011, 0.0, 0.0]]:      # (a bowl, a basin; and the long one, which has to hold a house)
		if (m.get("added") as Dictionary).has(q[0]):
			LsMats.again(m, q[0])
			continue
		var w := ShaderMaterial.new()
		w.shader = load("res://longsong/shaders/ls_mirror.gdshader")
		w.set_shader_parameter("wave", q[1])
		w.set_shader_parameter("rough", q[2])
		w.set_shader_parameter("breath", q[3])
		m.call("add", q[0], {"mat": w, "gi": Color(0.03, 0.04, 0.04), "lit": 1.0, "cast": false})
	for q: Array in [["w.run", 1.5, 0.10, 0.0], ["w.fall", 3.2, 0.80, 1.0]]:
		if (m.get("added") as Dictionary).has(q[0]):
			LsMats.again(m, q[0])
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://longsong/shaders/ls_flow.gdshader")
		s.set_shader_parameter("speed", q[1])
		s.set_shader_parameter("white", q[2])
		s.set_shader_parameter("falls", q[3])
		m.call("add", q[0], {"mat": s, "gi": Color(0.05, 0.06, 0.06), "lit": 1.0, "cast": false})
	LsMats.variant(m, "m.sand", "w.burnt", {"tint": Vector3(0.36, 0.13, 0.085), "tile": 3.3, "nscale": 0.7, "macro_k": 1.0})
	# where people walk
	var worn_at := PackedVector4Array()
	for line: Array in [[[1.0, -249.0, 1.3], [0.4, -200.0, 1.3], [0.0, -178.0, 1.6]], [[0.6, -181.0, 1.4], [10.8, -173.5, 1.3], [11.0, -112.0, 1.3], [10.6, -56.0, 1.3], [8.0, -50.0, 1.4]],
			[[-0.6, -181.0, 1.4], [-10.8, -173.5, 1.3], [-11.0, -112.0, 1.3], [-10.6, -56.0, 1.3], [-8.0, -50.0, 1.4]], [[7.4, -30.0, 1.4], [3.0, -22.0, 1.6], [0.0, -14.0, 1.7]],
			[[-7.4, -30.0, 1.4], [-3.0, -22.0, 1.6], [0.0, -14.0, 1.7]], [[-0.6, 1.0, 1.4], [1.6, 4.6, 1.3], [0.2, 10.0, 1.3], [0.0, 13.6, 1.2]], [[-71.0, -26.0, 1.4], [-71.0, 6.0, 1.4]], [[71.0, -26.0, 1.4], [71.0, 6.0, 1.4]]]:
		for j in line.size():
			worn_at.append(Vector4(line[j][0], line[j][1], 1.0 if j == line.size() - 1 else 0.0, line[j][2]))
	var n := worn_at.size()
	worn_at.resize(36)
	var wet := PackedVector4Array([Vector4(-7.0, POOL[1], 7.0, POOL[2]), Vector4(-1.0, -51.3, 1.0, -30.0), Vector4(-5.8, -22.6, 5.8, -22.2), Vector4(-0.2, -30.0, 0.2, -22.4), Vector4(-5.8, -22.4, -5.4, -14.7), Vector4(5.4, -22.4, 5.8, -15.8), Vector4(-39.4, -14.2, -4.7, -7.4), Vector4(38.6, -2.0, 39.4, -1.4)])
	var walked := {"worn": worn_at, "worn_n": n, "wet": wet, "wet_n": wet.size()}
	lay(m, "w.walk", walked)
	lay(m, "w.walkz", walked.merged({"turned": true}))
	lay(m, "w.rim", {"tint": Vector3(0.40, 0.385, 0.355), "course": 40.0, "len": 40.0, "joint": 0.0, "moss": 0.0, "rough_mul": 0.62, "nscale": 0.25, "wet": wet, "wet_n": wet.size()})      # (what one sits on, and what goes round water: one long stone at a time)
	lay(m, "w.step", {"flight": FALL_K, "foot": WARD, "len": 1.75, "jag": 0.7, "moss": 0.25, "tint": Vector3(0.36, 0.347, 0.322), "wet": wet, "wet_n": wet.size()})
	lay(m, "w.stepg", {"flight": RISE, "foot": 1.2, "len": 1.60, "jag": 0.8, "moss": 0.20, "tint": Vector3(0.36, 0.347, 0.322)})
	lay(m, "w.stepr", {"flight": RISE, "foot": Land.ROADS.y, "len": 1.45, "jag": 0.8, "moss": 0.30, "tint": Vector3(0.36, 0.347, 0.322)})      # (the stair down to where the roads begin)
	lay(m, "w.arch", {"turned": true, "course": 0.62, "len": 1.35, "jag": 0.4, "joint": 0.010, "pillow": 0.030, "vary": 0.10, "moss": 0.0, "tint": Vector3(0.30, 0.29, 0.27)})
	lay(m, "w.block", {"course": 0.50, "len": 1.02, "jag": 0.62, "joint": 0.010, "pillow": 0.040, "vary": 0.12, "moss": 0.28, "lichen": 0.55, "tint": Vector3(0.315, 0.304, 0.282), "wet": wet, "wet_n": wet.size()})


## a granite of shaders/ls_lay.gdshader
static func lay(m: RefCounted, name: String, o: Dictionary) -> void:
	if (m.get("added") as Dictionary).has(name):
		LsMats.again(m, name)
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_lay.gdshader")
	for q: String in ["albedo", "normal", "roughness"]:
		s.set_shader_parameter({"albedo": "alb", "normal": "nrm", "roughness": "rgh"}[q], m.call("tex", "stone.chiselled", q))
	var c: Color = m.call("avg", "stone.chiselled")
	s.set_shader_parameter("mean_c", Vector3(c.r, c.g, c.b))
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	var t: Vector3 = o.get("tint", Vector3(0.34, 0.328, 0.305))
	m.call("add", name, {"mat": s, "gi": Color(t.x, t.y, t.z), "lit": 1.0})


# ------------------------------------------------------------------ rock
## what the cliff is worn to: metres out from a plane at (u along it, y up). Beds two metres thick, hardly ever level; blocks in them, each broken off where it liked
static func worn(u: float, y: float, sd: int) -> float:
	var a := Land.noise("cl_a", 90, 9.0, 2)
	var b := (y + 0.10 * u + 1.4 * a.get_noise_2d(u, y + 40.0 * sd)) / 2.1
	var ib := int(floorf(b))
	var r := 0.7 + 0.9 * F.rnd(ib, 3 + sd)
	var c := (u + 1.2 * a.get_noise_2d(y + 70.0, u + 40.0 * sd)) / (3.1 * r) + F.rnd(ib, 7 + sd) * 9.0
	var h := F.rnd(ib * 131 + int(floorf(c)), 11 + sd)
	return 0.30 + 0.80 * h + 0.62 * Land.noise("cl_b", 91, 15.0, 2).get_noise_2d(u + 90.0 * sd, y * 1.3) + 0.26 * Land.noise("cl_c", 92, 2.1, 3).get_noise_2d(u, y + 30.0 * sd)


## a sheet of it: u from u0 to u1, y from lo(u) to hi(u), at(u, y) -> where that point has come to lie. wet: a function of (u, y), how wet it is there
static func _rock(z: Node3D, nm: String, u0: float, u1: float, lo: Callable, hi: Callable, at: Callable, o := {}) -> void:
	var cell: float = o.get("cell", 0.44)
	var nu := maxi(1, ceili((u1 - u0) / cell))
	var top := 0.0
	for i in nu + 1:
		var u := lerpf(u0, u1, float(i) / nu)
		top = maxf(top, float(hi.call(u)) - float(lo.call(u)))
	var nv := maxi(1, ceili(top / cell))
	var m := nu + 1
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var t := PackedInt32Array()
	v.resize(m * (nv + 1))
	n.resize(v.size())
	c.resize(v.size())
	uv.resize(v.size())
	for i in m:
		var u := lerpf(u0, u1, float(i) / nu)
		var a: float = lo.call(u)
		var b: float = hi.call(u)
		for j in nv + 1:
			v[j * m + i] = at.call(u, lerpf(a, b, float(j) / nv))
	var wet: Callable = o.get("wet", Callable())
	var turn := 1.0
	for j in nv + 1:
		for i in m:
			var du := v[j * m + mini(i + 1, nu)] - v[j * m + maxi(i - 1, 0)]
			var dv := v[mini(j + 1, nv) * m + i] - v[maxi(j - 1, 0) * m + i]
			n[j * m + i] = du.cross(dv).normalized()
	# (whichever way its u runs: it is to be seen from outside)
	var out: Vector3 = o.get("out", Vector3.FORWARD)
	var sum := Vector3.ZERO
	for q in n:
		sum += q
	if sum.dot(out) < 0.0:
		turn = -1.0
	for j in nv + 1:
		for i in m:
			var q := j * m + i
			n[q] *= turn
			# how deep it lies between its neighbours: that much less of the sky
			var mid := (v[j * m + maxi(i - 3, 0)] + v[j * m + mini(i + 3, nu)] + v[maxi(j - 3, 0) * m + i] + v[mini(j + 3, nv) * m + i]) * 0.25
			var deep := (mid - v[q]).dot(n[q])
			c[q] = Color(0.10, 0.0, 0.10, clampf(1.0 - 0.85 * deep, 0.30, 1.0))
			uv[q] = Vector2(0.0, float(wet.call(v[q])) if wet.is_valid() else 0.0)
	for j in nv:
		for i in nu:
			var a := j * m + i
			if turn > 0.0:
				t.append_array([a, a + m, a + 1, a + 1, a + m, a + m + 1])
			else:
				t.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
	var mi: MeshInstance3D = (load("res://longsong/ls_out.gd") as GDScript).call("_mesh", z, nm, "land", v, n, c, uv, t, true)
	mi.set_meta("rock", true)


# ------------------------------------------------------------------ the stair's numbers
static func tread(q: int) -> float:
	var r: Array = RUNS[q]
	var n := 0
	var l: float = r[4]
	for e: Variant in r[5]:
		if e is int:
			n += e
		else:
			l -= float(e)
	return l / n


## the line a run climbs by, from its foot to its head: (x, y), through the middle of every step
static func line(q: int) -> PackedVector2Array:
	var r: Array = RUNS[q]
	var d: float = r[2]
	var t := tread(q)
	var x: float = r[0]
	var y: float = r[1]
	var out := PackedVector2Array([V(x, y + RISE * 0.5)])
	for e: Variant in r[5]:
		if e is int:
			if out.size() > 1:
				out.append(V(x - d * t * 0.5, y))
			x += d * t * int(e)
			y += RISE * int(e)
			out.append(V(x - d * t * 0.5, y))
		else:
			x += d * float(e)
	out.append(V(x, y))
	return out


static func level(q: int, x: float) -> float:
	var l := line(q)
	var d: float = RUNS[q][2]
	for j in l.size() - 1:
		if (x - l[j + 1].x) * d <= 0.0:
			return lerpf(l[j].y, l[j + 1].y, clampf((x - l[j].x) / (l[j + 1].x - l[j].x) if absf(l[j + 1].x - l[j].x) > 1e-4 else 0.0, 0.0, 1.0))
	return l[-1].y


## where the nth step of a run has its nose (from 0): (x, y of its top)
static func step_at(q: int, n: int) -> Vector2:
	var r: Array = RUNS[q]
	var x: float = r[0]
	var y: float = r[1]
	var left := n
	for e: Variant in r[5]:
		if e is int:
			if left < int(e):
				return V(x + float(r[2]) * tread(q) * left, y + RISE * (left + 1))
			left -= int(e)
			x += float(r[2]) * tread(q) * int(e)
			y += RISE * int(e)
		else:
			x += float(r[2]) * float(e)
	return V(x, y)


# ------------------------------------------------------------------ the wall with water in its head
## strips between two points of its section, (out, up) from the wall's outer line at the height one walks at; from the foot outside, over the head, and down inside
const WALL := [[[0.23, -2.1], [0.02, 0.34], "o.lime"], [[0.02, 0.34], [0.11, 0.36], "m.gran"], [[0.11, 0.36], [0.11, 0.42], "m.gran"], [[0.11, 0.42], [0.05, 0.43], "m.gran"], [[0.05, 0.43], [0.05, 0.80], "o.brush"], [[0.05, 0.80], [0.15, 0.82], "m.gran"],
	[[0.15, 0.82], [0.15, 0.90], "m.gran"], [[0.15, 0.90], [-0.08, 0.985], "m.hone"], [[-0.08, 0.985], [-0.12, 0.985], "m.hone"], [[-0.12, 0.985], [-0.135, 0.89], "m.hone"], [[-0.135, 0.89], [-0.355, 0.89], "m.hone"], [[-0.355, 0.89], [-0.37, 0.985], "m.hone"], [[-0.37, 0.985], [-0.48, 0.985], "m.hone"],
	[[-0.48, 0.985], [-0.62, 0.92], "m.hone"], [[-0.62, 0.92], [-0.62, 0.86], "m.gran"], [[-0.62, 0.86], [-0.55, 0.85], "m.gran"], [[-0.55, 0.85], [-0.55, -0.20], "o.lime"]]


## one straight piece of it, from a to b (on its outer line, at the height one walks at). wet: water runs in its head, from a to b (1), from b to a (-1), or not (0); down: how far its outer face goes
static func wall(k: Kit, a: Vector3, b: Vector3, out: Vector3, wet := 0, down := 2.1, inner := true) -> void:
	var flat := Vector3(b.x - a.x, 0, b.z - a.z)
	var L := flat.length()
	var e := flat / L
	var u0 := a.dot(e)
	var put := func(p: Vector2, q: Vector2, key: String, uv := []) -> void:
		var d := (q - p).normalized()
		var n2 := V(d.y, -d.x)
		var A := a + out * p.x + Vector3.UP * p.y
		var B := b + out * p.x + Vector3.UP * p.y
		var C := b + out * q.x + Vector3.UP * q.y
		var D := a + out * q.x + Vector3.UP * q.y
		var n := (B - A).cross(D - A).normalized()
		if n.dot(out * n2.x + Vector3.UP * n2.y) < 0.0:
			n = -n
		if uv.is_empty():
			var up := absf(n.y) > 0.7
			uv = [V(u0, -A.y if not up else 0.0), V(u0 + L, -B.y if not up else 0.0), V(u0 + L, -C.y if not up else p.distance_to(q)), V(u0, -D.y if not up else p.distance_to(q))]
		M.q4(k, key, [A, B, C, D], [n, n, n, n], uv)
	for q: Array in WALL:
		var p := V(q[0][0], q[0][1])
		if p.y < -1.0:
			if down <= 0.0:
				continue
			p = V(0.02 + 0.086 * (0.34 + down), -down)
		if not inner and float(q[0][0]) <= -0.55 and float(q[1][1]) < 0.0:
			continue
		put.call(p, V(q[1][0], q[1][1]), q[2])
	if wet != 0:
		var l := a.distance_to(b)
		put.call(V(-0.133, 0.935), V(-0.357, 0.935), "w.run", [V(0.0, u0 * wet), V(0.0, (u0 + l) * wet), V(0.224, (u0 + l) * wet), V(0.224, u0 * wet)])
	# (what keeps one in)
	var i0 := out * -T
	k.sol_hull(PackedVector3Array([a + Vector3.UP * -0.3, a + i0 + Vector3.UP * -0.3, b + Vector3.UP * -0.3, b + i0 + Vector3.UP * -0.3, a + Vector3.UP * 0.95, a + i0 + Vector3.UP * 0.95, b + Vector3.UP * 0.95, b + i0 + Vector3.UP * 0.95]))


## a post of the wall (part), at its corners, its ends, and where there is a landing: it stands out from it, so that the water goes by behind it. +z is outward. lamp: it carries a lantern of stone
static func post(k: Kit, lamp := true, deep := 3.4) -> String:
	var nm := "wu_post%d%s" % [int(lamp), "" if deep == 3.4 else "s"]
	if k.has_part(nm):
		return nm
	var q := k.part(nm)
	var w := 0.42
	var u := (deep + 1.08) / 4.48
	var b := w + 0.18 * u
	q.taper("o.lime", F.box(-b, -0.10 - 0.18 * u, b, 0.66 + 0.36 * u), -deep, F.box(-w, -0.10, w, 0.66), 1.08, {"top": false})
	q.bx("m.gran", -w - 0.05, 0.36, -0.10, w + 0.05, 0.44, 0.73, 0.0, "n")
	q.bx("o.brush", -w - 0.02, 0.44, -0.10, w + 0.02, 0.90, 0.69, 0.0, "tbn")
	q.taper("m.gran", F.box(-w - 0.12, -0.16, w + 0.12, 0.80), 1.00, F.box(-w - 0.12, -0.16, w + 0.12, 0.80), 1.10, {"bot": true, "top": false})
	q.taper("m.gran", F.box(-w - 0.12, -0.16, w + 0.12, 0.80), 1.10, F.box(-0.26, 0.06, 0.26, 0.58), 1.26)
	if lamp:
		q.push(q.at(Vector3(0, 1.26, 0.32)))
		lantern_stone(q)
		q.pop()
	return nm


## a lantern of granite: a foot, a box with four little arches, a roof. Its flame is g.oil's
static func lantern_stone(q: Kit) -> void:
	q.lathe("m.gran", PackedVector2Array([V(0.23, 0.0), V(0.23, 0.05), V(0.23, 0.05), V(0.12, 0.09), V(0.105, 0.16), V(0.20, 0.23), V(0.20, 0.23), V(0.20, 0.26), V(0.20, 0.26), V(0.0, 0.26)]), 8)
	for j in 4:
		q.push(Transform3D(Basis(Vector3.UP, TAU * j / 4.0), Vector3(0, 0.26, 0)))
		q.bx("m.gran", -0.18, 0.0, 0.11, -0.10, 0.34, 0.18, 0.0, "tb")
		q.bx("m.gran", 0.10, 0.0, 0.11, 0.18, 0.34, 0.18, 0.0, "tb")
		q.bx("m.gran", -0.10, 0.26, 0.12, 0.10, 0.34, 0.17, 0.0, "tew")
		q.quad("g.oil", Vector3(-0.10, 0.0, 0.125), Vector3(0.10, 0.0, 0.125), Vector3(0.10, 0.26, 0.125), Vector3(-0.10, 0.26, 0.125), Vector3.BACK)
		q.pop()
	q.lathe("m.gran", PackedVector2Array([V(0.0, 0.60), V(0.34, 0.60), V(0.34, 0.60), V(0.35, 0.66), V(0.35, 0.66), V(0.13, 0.80), V(0.08, 0.83), V(0.075, 0.90), V(0.03, 0.95), V(0.0, 0.98)]), 8)


# ------------------------------------------------------------------ THE GREAT STAIR
static func _ramp(k: Kit, x0: float, y0: float, x1: float, y1: float, z0: float, z1: float) -> void:
	k.sol_hull(PackedVector3Array([Vector3(x0, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y0 - 0.5, z0), Vector3(x1, y1 - 0.5, z0), Vector3(x0, y0 - 0.5, z1), Vector3(x1, y1 - 0.5, z1)]))


## a step (part): its front at x 0, climbing toward d; z from the wall (0) to the rock. It is worn where a hand is in the water, and a little where people come down
static func _step(k: Kit, nm: String, d: float, t: float, key: String, wide := W) -> String:
	if k.has_part(nm):
		return nm
	var q := k.part(nm)
	var m := 16
	var rows: Array = []
	for j in m + 1:
		var zz := wide * pow(float(j) / m, 1.25)
		var w := 0.024 * exp(-pow((zz - 0.62) / 0.40, 2.0)) + 0.012 * exp(-pow((zz - 2.3) / 0.8, 2.0))
		rows.append([Vector3(0.0, 0.0, zz), Vector3(0.0, RISE - 0.055, zz), Vector3(-0.03 * d, RISE - 0.050 - w * 0.7, zz), Vector3(-0.03 * d, RISE - 0.016 - w * 1.3, zz), Vector3(0.015 * d, RISE - w, zz), Vector3(t * 0.55 * d, RISE - w, zz), Vector3((t + 0.015) * d, RISE - w * 0.2, zz)])
	for j in m:
		var acc := 0.0
		for i in 6:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j + 1][i]
			var c: Vector3 = rows[j + 1][i + 1]
			var e: Vector3 = rows[j][i + 1]
			var n := (b - a).cross(e - a).normalized()
			if n.dot(Vector3(-d, 1.0, 0)) < 0.0:
				n = -n
			var l := a.distance_to(e)
			M.q4(q, key, [a, b, c, e], [n, n, n, n], [V(a.z, acc), V(b.z, acc), V(c.z, acc + l), V(e.z, acc + l)])
			acc += l
	return nm


static func stair(z: Node3D, k: Kit) -> void:
	# eight broad ones, and a place to look up from
	for j in 8:
		var zz := -14.0 - 0.66 * (8 - j)
		k.bx("w.step", -4.0, 0.15 * j, zz - 0.02, 4.0, 0.15 * (j + 1), -13.9, 0.014, "bs")
	k.sol_hull(PackedVector3Array([Vector3(-4, 0, -19.61), Vector3(4, 0, -19.61), Vector3(-4, 1.2, -14.33), Vector3(4, 1.2, -14.33), Vector3(-4, 0, -14.0), Vector3(4, 0, -14.0), Vector3(-4, 1.2, -14.0), Vector3(4, 1.2, -14.0)]))
	for e: float in [-1.0, 1.0]:      # their cheeks
		var x0 := minf(e * 4.0, e * 4.9)
		var x1 := maxf(e * 4.0, e * 4.9)
		k.bx("o.lime", x0, 0.0, -19.3, x1, 0.62, -14.0, 0.0, "b")
		k.bx("m.gran", x0 - 0.05, 0.62, -19.36, x1 + 0.05, 0.74, -13.95, 0.02, "b")
		k.sol_box(x0, 0, -19.3, x1, 0.74, -14.0)
		k.push(k.at(Vector3(e * 4.45, 0.74, -18.8)))
		lantern_stone(k)
		k.pop()
		k.sol_box(x0, 0.7, -19.25, x1, 1.75, -18.35)
	_flags(k, -4.0, -14.0, 4.6, -7.6, 1.2)
	for q in 3:
		var r: Array = RUNS[q]
		var d: float = r[2]
		var t := tread(q)
		var z0: float = r[3]
		var zi := z0 + T
		var x: float = r[0]
		var y: float = r[1]
		var nth := 0
		var nm := _step(k, "wu_step%d" % q, d, t, "w.stepg")
		for e: Variant in r[5]:
			if e is int:
				for j in int(e):
					var own := nm
					if q == int(OLD_STEP[0]) and nth == int(OLD_STEP[1]):
						own = _step(k, "wu_step_old", d, t, "w.burnt")
					k.put(own, Transform3D(Basis.IDENTITY, Vector3(x + d * t * j, y + RISE * j, zi)))
					nth += 1
				_ramp(k, x - d * t * 0.5, y, x + d * t * (int(e) - 0.5), y + RISE * int(e), z0, z0 + 6.4)
				x += d * t * int(e)
				y += RISE * int(e)
				k.sol_box(minf(x - d * t * 0.5, x), y - 0.4, z0, maxf(x - d * t * 0.5, x), y, z0 + 6.4)
			else:
				_flags(k, minf(x, x + d * float(e)), zi, maxf(x, x + d * float(e)), z0 + 6.4, y)
				x += d * float(e)
	# the turns
	_flags(k, 34.0, -13.45, 39.45, -1.6, 7.873944)
	_flags(k, -39.45, -7.45, -34.0, 4.4, 23.239536)
	# the wall, from the terrace down
	var up := TOP
	wall(k, Vector3(41.0, up, -2.0), Vector3(0.0, up, -2.0), Vector3.FORWARD, 1)
	for q: int in [2, 1, 0]:
		var l := line(q)
		var z0: float = RUNS[q][3]
		for j in range(l.size() - 1, 0, -1):
			if l[j].distance_to(l[j - 1]) > 0.02:
				wall(k, Vector3(l[j].x, l[j].y, z0), Vector3(l[j - 1].x, l[j - 1].y, z0), Vector3.FORWARD, 1)
	wall(k, Vector3(-34.0, 23.239536, -8.0), Vector3(-40.0, 23.239536, -8.0), Vector3.FORWARD, -1)
	wall(k, Vector3(-40.0, 23.239536, -8.0), Vector3(-40.0, 23.239536, 4.6), Vector3.LEFT, 0)
	wall(k, Vector3(34.0, 7.873944, -14.0), Vector3(40.0, 7.873944, -14.0), Vector3.FORWARD, -1)
	wall(k, Vector3(40.0, 7.873944, -14.0), Vector3(40.0, 7.873944, -1.4), Vector3.RIGHT, 0)
	wall(k, Vector3(-4.0, 1.2, -14.0), Vector3(-4.0, 1.2, -7.6), Vector3.LEFT, 0, 0.9)
	wall(k, Vector3(41.0, up, -2.0), Vector3(41.0, up, 4.0), Vector3.RIGHT, 0)
	# its posts
	var pn := post(k)
	var fw := Basis(Vector3.UP, PI)      # (+z of the part toward the north)
	for p: Vector3 in posts():
		_firm(k, Transform3D(fw, p))
		if p.x == 40.0 or p.x == -40.0:
			k.put(pn, Transform3D(Basis(Vector3.UP, PI * 0.5 if p.x > 0.0 else -PI * 0.5), p))
			_firm(k, Transform3D(Basis(Vector3.UP, PI * 0.5 if p.x > 0.0 else -PI * 0.5), p))
		k.put(pn if p.x != 40.0 and p.x != -40.0 else post(k, false), Transform3D(fw, p))
	# what is between the runs: rock with a white head
	var none := func(_u: float) -> float: return 0.0
	var head := func(q: int, x: float) -> float:
		return level(q, clampf(x, minf(RUNS[q][0], float(RUNS[q][0]) + float(RUNS[q][2]) * float(RUNS[q][4])), maxf(RUNS[q][0], float(RUNS[q][0]) + float(RUNS[q][2]) * float(RUNS[q][4]))))
	# (how far out the rock is, `h` metres under the head of a wall: behind the wall at first, then before it)
	var off := func(u: float, y: float, h: float, sd: int, most: float) -> float:
		var j := smoothstep(0.7, 3.0, h + 1.5 * Land.noise("cl_d", 93, 4.2, 2).get_noise_2d(u + 50.0 * sd, y))
		return minf(lerpf(-0.75, 0.10 + 0.055 * h, j) + worn(u, y, sd) * lerpf(0.15, 1.0, smoothstep(0.5, 5.0, h)), most)
	# under the first run
	_rock(z, "CliffA", 4.2, 41.2, none, func(x: float) -> float: return head.call(0, x) + 0.1, func(x: float, y: float) -> Vector3:
		return Vector3(x, y - 0.2, -14.0 - off.call(x, y, head.call(0, x) - y, 1, lerpf(1.25, 1.9, smoothstep(2.0, 4.0, y)))))
	_rock(z, "CliffAe", -14.6, 0.0, none, func(_u: float) -> float: return 7.9, func(u: float, y: float) -> Vector3:
		return Vector3(40.0 + off.call(u, y, 7.87 - y, 2, 1.6), y - 0.2, u), {"out": Vector3.RIGHT})
	# under the second: over the first run at one end, over the still basin at the other
	_rock(z, "CliffB", -41.0, 40.6, func(x: float) -> float: return (head.call(0, x) if x > 4.0 else (1.2 if x > -4.0 else 0.0)) - 0.25, func(x: float) -> float: return head.call(1, x) + 0.1, func(x: float, y: float) -> Vector3:
		var h: float = head.call(1, x) - y
		var free := smoothstep(-4.2, -6.5, x)
		var walk: float = y - (float(head.call(0, x)) if x > 4.0 else 1.2)
		return Vector3(x, y, -8.0 - off.call(x, y, h, 3, lerpf(lerpf(0.30, 1.0, smoothstep(2.6, 5.0, walk)), 2.6, free)) - free * 0.045 * h),
		{"wet": func(p: Vector3) -> float: return smoothstep(-4.0, -7.0, p.x) * smoothstep(2.2, 0.3, p.y) * 0.8 + 0.7 * smoothstep(0.55, 0.8, Land.noise("cl_w", 94, 3.4, 2).get_noise_2d(p.x, p.y * 0.12) + 0.4)})
	_rock(z, "CliffBw", -8.6, 4.4, none, func(_u: float) -> float: return 23.25, func(u: float, y: float) -> Vector3:
		return Vector3(-40.0 - off.call(u, y, 23.24 - y, 4, 2.2) - 0.03 * (23.24 - y), y - 0.2, u), {"out": Vector3.LEFT})
	# under the third and the lip of the terrace
	_rock(z, "CliffC", -40.6, 41.6, func(x: float) -> float: return head.call(1, x) - 0.25, func(x: float) -> float: return (head.call(2, x) if x < 0.0 else TOP) + 0.1, func(x: float, y: float) -> Vector3:
		return Vector3(x, y, -2.0 - off.call(x, y, (head.call(2, x) if x < 0.0 else TOP) - y, 5, lerpf(0.30, 1.0, smoothstep(2.6, 5.0, y - head.call(1, x))))),
		{"wet": func(p: Vector3) -> float: return 0.7 * smoothstep(0.55, 0.8, Land.noise("cl_w", 94, 3.4, 2).get_noise_2d(p.x + 60.0, p.y * 0.12) + 0.4)})
	_rock(z, "CliffCe", -2.6, 4.4, func(_u: float) -> float: return 6.0, func(_u: float) -> float: return TOP + 0.1, func(u: float, y: float) -> Vector3:
		return Vector3(41.0 + off.call(u, y, TOP - y, 6, 2.0), y, u), {"out": Vector3.RIGHT})
	# behind the third
	_rock(z, "CliffD", -41.0, 0.0, func(x: float) -> float: return head.call(2, x) - 0.25, func(_x: float) -> float: return TOP + 0.1, func(x: float, y: float) -> Vector3:
		return Vector3(x, y, 4.0 - off.call(x, y, TOP - y - 1.2, 7, 0.30)))
	# (nobody walks into it: under the runs it is hollow, and shut at both ends and along its back)
	k.sol_box(4.9, -0.5, -15.4, 41.0, 1.0, -14.0)
	k.sol_box(39.7, -0.3, -14.6, 41.5, 7.0, 0.5)
	k.sol_box(-42.2, -0.3, -8.4, -39.6, 20.0, 4.4)
	k.sol_box(-41.0, -0.3, -7.35, 41.0, 6.6, 12.0)
	_wall_x(k, 0, -8.35, -7.9, 3.0)
	_wall_x(k, 1, -2.35, -1.9, 3.0)
	_wall_x(k, 2, 3.65, 4.1, 9.0)
	k.sol_box(-4.0, 1.0, -8.35, 4.2, 5.0, -7.6)
	k.sol_box(34.0, 7.5, -2.35, 40.4, 11.0, -1.6)
	k.sol_box(-40.4, 23.0, 3.65, -34.0, 32.0, 4.1)
	# the still water at its foot, under the high face
	var b := [-39.4, -14.2, -4.7, -7.4]
	for q: Array in [[b[0] - 0.5, b[1] - 0.5, b[2] + 0.5, b[1]], [b[0] - 0.5, b[1], b[0], b[3]], [b[2], b[1], b[2] + 0.5, b[3]]]:
		k.bx("m.hone", q[0], 0.0, q[1], q[2], 0.50, q[3], 0.03, "b")
		k.sol_box(q[0], 0, q[1], q[2], 0.5, q[3])
	k.flat("w.still", F.box(b[0], b[1], b[2], b[3]), 0.42)
	k.sol_box(b[0], 0.0, b[1], b[2], 1.6, b[1] + 0.3)
	k.sol_box(b[0], 0.0, b[1], b[0] + 0.3, 1.6, b[3])
	# a bowl where the water leaves the wall: at the end of either run, and at the very foot
	for q: Array in [[Vector3(-33.1, 23.24, -2.95), 0.0], [Vector3(33.1, 7.874, -8.95), PI], [Vector3(5.6, 0.0, -15.2), 0.0]]:
		bowl(k, q[0])


## what one runs into where a post stands: its cap is wider than the wall
static func _firm(k: Kit, xf: Transform3D, lamp := true) -> void:
	var o := PackedVector3Array()
	for y: float in [-0.1, 2.1 if lamp else 1.24]:
		for x: float in [-0.54, 0.54]:
			for zz: float in [-0.16, 0.80]:
				o.append(xf * Vector3(x, y, zz))
	k.sol_hull(o)


static func posts() -> Array:
	return [Vector3(0.0, TOP, -2.0), Vector3(41.0, TOP, -2.0), Vector3(20.5, TOP, -2.0), Vector3(-34.0 + 25 * tread(2) + 1.2, 27.1197, -2.0), Vector3(-34.0, 23.24, -2.0), Vector3(-40.0, 23.24, -8.0), Vector3(34.0 - 66 * tread(1) - 3.6, 18.1176, -8.0), Vector3(34.0 - 33 * tread(1) - 1.2, 12.9958, -8.0),
		Vector3(34.0, 7.874, -8.0), Vector3(40.0, 7.874, -14.0), Vector3(4.0 + 22 * tread(0) + 1.2, 4.6146, -14.0), Vector3(4.6, 1.2, -14.0)]


## something solid all along a run, on its far side, as high as `h` over it
static func _wall_x(k: Kit, q: int, z0: float, z1: float, h: float) -> void:
	var l := line(q)
	for j in l.size() - 1:
		var a := l[j]
		var b := l[j + 1]
		if a.distance_to(b) > 0.02:
			k.sol_hull(PackedVector3Array([Vector3(a.x, a.y - 0.5, z0), Vector3(b.x, b.y - 0.5, z0), Vector3(a.x, a.y - 0.5, z1), Vector3(b.x, b.y - 0.5, z1), Vector3(a.x, a.y + h, z0), Vector3(b.x, b.y + h, z0), Vector3(a.x, a.y + h, z1), Vector3(b.x, b.y + h, z1)]))


static func bowl(k: Kit, p: Vector3) -> void:
	k.push(k.at(p))
	k.lathe("m.hone", PackedVector2Array([V(0.30, 0.0), V(0.34, 0.10), V(0.26, 0.30), V(0.40, 0.52), V(0.62, 0.64), V(0.66, 0.72), V(0.66, 0.72), V(0.60, 0.74), V(0.60, 0.74), V(0.55, 0.66), V(0.30, 0.56), V(0.0, 0.54)]), 28)
	k.lathe("w.still", PackedVector2Array([V(0.575, 0.700), V(0.0, 0.700)]), 28)
	k.pop()
	k.sol_cyl(p, 0.6, 0.74)


## paving at a height, and something to stand on
static func _flags(k: Kit, x0: float, z0: float, x1: float, z1: float, y: float, key := "w.walk") -> void:
	k.flat(key, F.box(x0, z0, x1, z1), y)
	k.sol_box(x0, y - 0.5, z0, x1, y, z1)


# ------------------------------------------------------------------ THE CLIFF TO EITHER SIDE, and what is built in it
## the houses of the Tithe Barn (east) and the Printing Hall (west) come out of the rock with one white face each: it is their north light. Two great props of masonry hold the terrace's ends
static func sides(z: Node3D, k: Kit) -> void:
	for e: float in [-1.0, 1.0]:
		var u0 := 40.2 if e < 0.0 else 40.9
		var cleft := func(u: float, y: float) -> float:
			var n := 0.9 * Land.noise("cl_d", 93, 4.2, 2).get_noise_2d(u * 1.3 + 200.0 * e, y)
			return smoothstep(42.4, 44.2, u + n) * (1.0 - smoothstep(53.2, 54.6, u + n)) * smoothstep(1.2, 3.6, y + 1.6 * n)
		_rock(z, "Side%d" % int(e), u0, 58.0, func(_u: float) -> float: return -0.2, func(_u: float) -> float: return TOP + 0.1, func(u: float, y: float) -> Vector3:
			var h := TOP - y
			var c: float = cleft.call(u, y)
			var base := 3.95 - 9.6 * pow(clampf(h / 31.0, 0.0, 1.0), 1.55)
			var off := worn(u, y, 20 + int(e)) * lerpf(0.15, 1.35, smoothstep(0.4, 5.0, h)) + 1.5 * Land.noise("cl_b", 91, 15.0, 2).get_noise_2d(u + 400.0 * e, y) * smoothstep(1.5, 9.0, h)
			return Vector3(u * e, y, lerpf(base - off, 4.6 - 0.35 * worn(u, y, 30), c)),
			{"wet": func(p: Vector3) -> float: return 0.6 * smoothstep(0.55, 0.8, Land.noise("cl_w", 94, 3.4, 2).get_noise_2d(p.x, p.y * 0.12) + 0.35)})
		# the white face in its cleft
		var x0 := minf(43.4 * e, 53.8 * e)
		var x1 := maxf(43.4 * e, 53.8 * e)
		F.block(k, F.box(x0, -1.2, x1, 5.0), 1.0, 14.6, {"lean": 0.08, "band": 0.92, "skip": [2], "rows": [[0, 5.0, "g", 3.3, 1.0, 1.3, 1.3], [0, 10.9, "s", 2.2, 0.6, 1.4, 1.4]]})
		# the prop
		F.block(k, F.box(minf(55.6 * e, 62.3 * e), 3.4, maxf(55.6 * e, 62.3 * e), 14.0), -0.3, TOP - 0.02, {"lean": 0.10, "bare": true, "roof": "", "skip": [2], "rows": [[0, 21.5, "s", 2.6, 0.5], [0, 25.6, "s", 2.6, 0.8], [1 if e < 0.0 else 3, 25.6, "s", 2.8, 0.6]]})
		k.sol_box(minf(52.0 * e, 65.5 * e), -0.3, 0.2, maxf(52.0 * e, 65.5 * e), 6.0, 12.0)


# ------------------------------------------------------------------ THE THRESHOLD: nine metres deep, a hundred and twenty-four long, and nothing on it
static func terrace(z: Node3D, k: Kit) -> void:
	_flags(k, 0.0, -1.45, 40.45, 4.5, TOP, "w.walkz")
	for q: Array in [[-61.5, 4.5, -41.0, 13.9], [-41.0, 4.5, 0.0, 13.9], [0.0, 4.5, 41.0, 13.9], [41.0, 4.5, 61.5, 13.9]]:
		_flags(k, q[0], q[1], q[2], q[3], TOP, "w.walkz")
	for q: Array in [[Vector3(0.0, TOP, 4.0), Vector3(-62.0, TOP, 4.0), Vector3.FORWARD], [Vector3(-62.0, TOP, 4.0), Vector3(-62.0, TOP, 13.8), Vector3.LEFT], [Vector3(62.0, TOP, 4.0), Vector3(41.0, TOP, 4.0), Vector3.FORWARD], [Vector3(62.0, TOP, 4.0), Vector3(62.0, TOP, 13.8), Vector3.RIGHT]]:
		wall(k, q[0], q[1], q[2], 0)
	var fw := Basis(Vector3.UP, PI)
	for x: float in [-20.5, -41.0, 51.0]:
		k.put(post(k, true, 1.2 if x == -20.5 else 3.4), Transform3D(fw, Vector3(x, TOP, 4.0)))      # (the one over the third run may not hang down into it)
		_firm(k, Transform3D(fw, Vector3(x, TOP, 4.0)))
	for e: float in [-1.0, 1.0]:
		k.put(post(k), Transform3D(fw, Vector3(62.0 * e, TOP, 4.0)))
		k.put(post(k, false), Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3(62.0 * e, TOP, 4.0)))
	# where the water comes from: a box of stone at the wall's end, and a lip of bronze
	k.bx("m.hone", 39.3, TOP, -2.05, 41.05, TOP + 1.62, -0.35, 0.05, "b")
	k.bx("m.grand", 39.2, TOP + 1.62, -2.15, 41.15, TOP + 1.78, -0.25, 0.03, "")
	k.sol_box(39.2, TOP, -2.15, 41.15, TOP + 1.78, -0.25)
	k.tube("m.verd", Kit.bend(PackedVector3Array([Vector3(39.5, TOP + 1.30, -1.75), Vector3(38.95, TOP + 1.30, -1.75), Vector3(38.90, TOP + 1.16, -1.75)]), 0.10, 5), 0.055, 12)
	M.q4(k, "w.fall", [Vector3(38.90, TOP + 1.18, -1.79), Vector3(38.90, TOP + 1.18, -1.71), Vector3(38.84, TOP + 0.93, -1.70), Vector3(38.84, TOP + 0.93, -1.80)], [Vector3.LEFT, Vector3.LEFT, Vector3.LEFT, Vector3.LEFT], [V(0, 0), V(0.08, 0), V(0.10, 0.25), V(0, 0.25)])
	# two lamps, two long seats, a bowl to drink from
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(5.6 * e, TOP, 11.3)))
		_bronze_lamp(k)
		k.pop()
		k.sol_cyl(Vector3(5.6 * e, TOP, 11.3), 0.5, 2.4)
		k.sb("w.rim", minf(14.2 * e, 25.2 * e), TOP, 12.55, maxf(14.2 * e, 25.2 * e), TOP + 0.44, 13.1, 0.04, "b")
	bowl(k, Vector3(10.6, TOP, 11.45))
	# (the house's own face is ls_house.gd's; this is what one leans against)
	for e: float in [-1.0, 1.0]:
		for q: Array in [[2.75, 13.3, 12.2, 14.4], [1.48, 2.75, 13.32, 14.4], [13.3, 26.0, 13.45, 14.4], [26.0, 62.5, 13.25, 14.4]]:
			k.sol_box(minf(float(q[0]) * e, float(q[1]) * e), TOP - 0.2, q[2], maxf(float(q[0]) * e, float(q[1]) * e), TOP + 8.0, q[3])


## a lamp of bronze, as high as a tall man can reach: a foot like a bell, a cage of eight bars with a glass in it, a roof
static func _bronze_lamp(k: Kit) -> void:
	k.lathe("m.gran", PackedVector2Array([V(0.62, 0.0), V(0.62, 0.16), V(0.62, 0.16), V(0.54, 0.20), V(0.0, 0.20)]), 8)
	k.lathe("m.brz2", PackedVector2Array([V(0.44, 0.20), V(0.42, 0.26), V(0.24, 0.40), V(0.13, 0.62), V(0.10, 1.10), V(0.14, 1.22), V(0.10, 1.34), V(0.13, 1.52), V(0.34, 1.66), V(0.40, 1.70), V(0.40, 1.70), V(0.40, 1.76), V(0.40, 1.76), V(0.0, 1.76)]), 32)
	for j in 8:
		var a := TAU * j / 8.0
		k.tube("m.brz2", PackedVector3Array([Vector3(cos(a) * 0.36, 1.74, sin(a) * 0.36), Vector3(cos(a) * 0.38, 2.10, sin(a) * 0.38), Vector3(cos(a) * 0.33, 2.44, sin(a) * 0.33)]), 0.016, 6)
	k.lathe("g.oil", PackedVector2Array([V(0.10, 1.80), V(0.19, 1.96), V(0.17, 2.20), V(0.09, 2.34)]), 20)
	k.lathe("m.brz2", PackedVector2Array([V(0.0, 2.42), V(0.42, 2.42), V(0.47, 2.40), V(0.47, 2.40), V(0.48, 2.45), V(0.30, 2.62), V(0.13, 2.74), V(0.08, 2.84), V(0.10, 2.92), V(0.03, 3.02), V(0.0, 3.06)]), 32)


# ------------------------------------------------------------------ OVER THE HALL
static func over(z: Node3D, k: Kit) -> void:
	var y := 49.0
	for q: Array in [[-26.6, 27.4, 0.0, 47.0], [0.0, 27.4, 26.6, 47.0], [-26.6, 47.0, 0.0, 66.2], [0.0, 47.0, 26.6, 66.2], [-6.0, 66.2, 6.0, 68.2]]:
		k.flat("o.roof", F.box(q[0], q[1], q[2], q[3]), y + 0.012)
		k.sol_box(q[0], y - 0.5, q[1], q[2], y + 0.012, q[3])
	for q: Array in [[-28.6, 25.9, 28.6, 27.45], [-28.6, 25.9, -26.55, 68.0], [26.55, 25.9, 28.6, 68.0]]:      # (behind its parapet)
		k.sol_box(q[0], y - 0.2, q[1], q[2], y + 1.2, q[3])
	k.sol_box(-26.6, y - 0.2, 66.15, -6.0, y + 3.0, 68.0)
	k.sol_box(6.0, y - 0.2, 66.15, 26.6, y + 3.0, 68.0)
	# the way across it: flat stones on the lime, since the lime is thrown again every autumn by whoever is late for something
	for j in 26:
		k.bx("m.hone", -0.62 + 0.10 * F.rnd(j, 5), y, 28.6 + 1.46 * j, 0.62 + 0.10 * F.rnd(j, 6), y + 0.045, 29.9 + 1.46 * j, 0.012, "b")
	# two horns, twice as long as whoever blows them, at the edge
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(2.9 * e, y, 30.6)))
		for q: Array in [[-2.0, 0.92], [1.5, 0.86]]:
			k.bx("m.lacr", -0.05, 0.0, float(q[0]) - 0.05, 0.05, float(q[1]) - 0.10, float(q[0]) + 0.05, 0.01, "b")
			k.bx("m.lacr", -0.28, 0.0, float(q[0]) - 0.08, 0.28, 0.07, float(q[0]) + 0.08, 0.01, "b")
			k.tube("m.lacr", Kit.bend(PackedVector3Array([Vector3(-0.13, float(q[1]) + 0.06, q[0]), Vector3(-0.09, float(q[1]) - 0.10, q[0]), Vector3(0.09, float(q[1]) - 0.10, q[0]), Vector3(0.13, float(q[1]) + 0.06, q[0])]), 0.05, 4), 0.022, 7)
		var pts := PackedVector3Array()
		var rs := PackedFloat32Array()
		for j in 25:
			var u := j / 24.0
			pts.append(Vector3(0, lerpf(0.98, 1.10, u), lerpf(2.0, -2.35, u)))
			rs.append(0.014 + 0.075 * u + 0.13 * pow(u, 9.0))
		k.tube("m.brass2", pts, rs, 20)
		for u: float in [0.24, 0.52, 0.80]:
			k.lathe_z("m.gilt", Vector3(0, lerpf(0.98, 1.10, u), lerpf(2.0, -2.35, u)), 0.014 + 0.075 * u + 0.030, 0.05, 20, true)
		k.pop()
		k.sol_box(2.9 * e - 0.3, y, 28.2, 2.9 * e + 0.3, y + 1.2, 32.8)
	# the long box: what hangs from the wall one day in seven lies in it for six
	k.bx("m.lacr", -24.4, y + 0.10, 27.9, -11.0, y + 0.80, 28.7, 0.03, "")
	for x: float in [-24.0, -19.8, -15.6, -11.4]:
		k.bx("m.brass", x - 0.05, y + 0.08, 27.88, x + 0.05, y + 0.825, 28.72, 0.0, "")
		k.bx("m.grand", x - 0.16, y, 27.95, x + 0.16, y + 0.10, 28.65, 0.01, "b")
	k.sol_box(-24.4, y, 27.9, -11.0, y + 0.82, 28.7)
