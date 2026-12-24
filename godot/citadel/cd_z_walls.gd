extends RefCounted
## THE WALLS (2026-12-24): *with walls and towers were girdled round*. A kilometre and a third of red sandstone on a foot of slate cut to fit, white at the top, the Song's two
## lines about itself in letters as tall as a child from tower to tower; and thirty-two towers in the eight colours by turns, so that nobody need ever say "the
## third one along". The south wall is an aqueduct: over its walk stand arches, and on them the Alph comes in. Where the gardens need no more water, west of the
## temple's wheels, the arches stop, in steps: it was to go all the way round *(p)*.
## World axes: x east, z south, y up. The ground between the houses is drawn here too, for it is there in the open world as well.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Land := preload("res://citadel/cd_z_land.gd")
const Fore := preload("res://citadel/cd_fore.gd")
const EIGHT := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
const RED := {"lean": 0.055, "foot": [["poly", 2.7, 0.14]], "body": "reda", "bands": [[-0.34, -0.08, "cal", 0.03]], "frieze": {"key": "pt.wh", "h": 1.30, "disc": 0.0, "line": "cu.bk", "end": "pt.ma"}, "cap": "cal", "crest": ""}
const X := 208.0
const Z := 244.0
const T := 4.0                   # how thick at the walk
const WARM := Color(1.0, 0.78, 0.50)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the towers, sunwise from the north-west: [x, z, how big]. Between two of them runs a curtain, unless a gate is there
const NW := [[-208, 0, 1], [-171, 0, 0], [-134.5, 0, 0], [-98, 0, 0], [-61.5, 0, 0]]
const NE := [[61.5, 0, 0], [98, 0, 0], [134.5, 0, 0], [171, 0, 0], [208, 0, 1]]
const EAST := [[208, 0, 1], [208, 40.7, 0], [208, 81.3, 0], [208, 122, 0], [208, 162.7, 0], [208, 203.3, 0], [208, 244, 1]]
const SE := [[208, 244, 1], [185, 244, 0], [163, 244, 0], [134, 244, 0], [104, 244, 0], [56, 244, 0]]
const SW := [[-52, 244, 0], [-92, 244, 0], [-131, 244, 0], [-170, 244, 0], [-208, 244, 1]]
const WEST := [[-208, 244, 1], [-208, 206.5, 0], [-208, 187, 0], [-208, 149, 0], [-208, 111, 0], [-208, 74, 0], [-208, 37, 0], [-208, 0, 1]]


static func walk(z: float) -> float:      # the height of the wall-walk
	return lerpf(7.0, 8.5, clampf(z / Z, 0.0, 1.0))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_ground(z)
	var hue := 0
	var seen := {}
	for run: Array in [NW, NE, EAST, SE, SW, WEST]:
		for j in run.size():
			var c := v2(run[j][0], run[j][1])
			if not seen.has(c):
				seen[c] = true
				_tower(z, k, c, bool(run[j][2]), EIGHT[hue % 8])
				hue += 1
			if j < run.size() - 1:
				var d := v2(run[j + 1][0], run[j + 1][1])
				if c == v2(185, 244) or c == v2(-208, 206.5):      # the Gate of Loads, the hay gate: the yard's and the guard's own
					continue
				_curtain(z, k, c, d)
	_curtain(z, k, v2(-61.5, 0), v2(-24.6, 0))
	_curtain(z, k, v2(24.6, 0), v2(61.5, 0))
	_curtain(z, k, v2(56, 244), v2(12.8, 244))
	_curtain(z, k, v2(-9.4, 244), v2(-52, 244))
	_aqueduct(z, k)
	_company(z, k)
	Fore.draw(z)
	z.set_meta("start", [Vector3(0, -28.8, -36), 180.0])


# ------------------------------------------------------------------ the ground between the houses
static func _ground(z: Node3D) -> void:
	var at := func(x: float, zz: float) -> Vector3:
		if Ground.dug(x, zz):
			return Vector3(x, -1000.0, zz)
		var q := Ground.inner(x, zz)
		return Vector3(x, q.x - 0.07 - 1.7 * smoothstep(1.6, 3.0, q.y), zz)
	var col := func(x: float, zz: float) -> Color:
		var edge := minf(X - 4.0 - absf(x), minf(zz - 4.0, Z - 4.0 - zz))
		return Color(0.55 * (1.0 - smoothstep(1.0, 4.5, edge)), 0.85 * smoothstep(62.0, 72.0, x), 0.0)
	Land.add(z, "Between", Ground.patch(-206, 2, 206, 242, 2.0, [], at, col), Land.stuff())
	var nx := 207
	var nz := 121
	var h := PackedFloat32Array()
	h.resize(nx * nz)
	for j in nz:
		for i in nx:
			h[j * nx + i] = maxf(-60.0, (at.call(-206.0 + i * 2.0, 2.0 + j * 2.0) as Vector3).y) / 2.0
	var sh := HeightMapShape3D.new()
	sh.map_width = nx
	sh.map_depth = nz
	sh.map_data = h
	var cs := CollisionShape3D.new()
	cs.name = "Between"
	cs.shape = sh
	cs.scale = Vector3.ONE * 2.0
	cs.position = Vector3(0, 0, 122)
	Land.solid(z, cs)


# ------------------------------------------------------------------ a curtain
## from tower to tower; the outside is the side away from the citadel's middle
static func _curtain(z: Node3D, k: Cd, a: Vector2, b: Vector2) -> void:
	var L := a.distance_to(b)
	if L < 6.0:
		return
	var m := (a + b) * 0.5
	var n := (b - a).orthogonal().normalized()
	if n.dot(m - v2(0, 122)) < 0.0:
		n = -n
	var top := walk(m.y) + 1.0
	var low := 1e9
	for j in 9:
		var p := a.lerp(b, j / 8.0) + n * 1.0
		low = minf(low, Ground.town(p.x, p.y))
	var y0 := low - 1.4
	var lean: float = RED["lean"]
	var foot := n * lean * (top - y0)
	var ops: Array = []
	var cnt := int((L - 9.0) / 5.6)
	for j in cnt:
		ops.append(Shell.window((j - (cnt - 1) * 0.5) * 5.6, top - y0 - 4.5, 0.62, 1.15, {"brow": EIGHT[j % 8]}))
	var w := Shell.wall(z, a + foot, b + foot, m + n * 40.0, y0, top, RED, ops, {"ends": [false, false], "solid": false})
	k.push(w["fr"])
	var H: float = w["H"]
	k.frieze("ink.r", ["miles", "girdled"], 3.4, L - 6.8, H - 1.44, 1.10, 0.07)
	k.pop()
	var d := (b - a) / L
	# its head: a coping, stepped merlons, the walk, a low wall on the inner side
	var A := a
	var B := b
	var quad := func(key: String, o0: float, o1: float, y: float, up := true) -> void:
		k.quad(key, V(A + n * o0, y), V(B + n * o0, y), V(B + n * o1, y), V(A + n * o1, y), Vector3.UP if up else Vector3.DOWN)
	quad.call("cal", 0.16, -0.62, top + 0.02)
	k.quad("cal", V(A + n * 0.16, top - 0.16), V(B + n * 0.16, top - 0.16), V(B + n * 0.16, top + 0.02), V(A + n * 0.16, top + 0.02), Vector3(n.x, 0, n.y))
	k.quad("pt.wh", V(A - n * 0.62, top - 1.0), V(B - n * 0.62, top - 1.0), V(B - n * 0.62, top + 0.02), V(A - n * 0.62, top + 0.02), Vector3(-n.x, 0, -n.y))
	k.crest("cal", PackedVector2Array([A - n * 0.24, B - n * 0.24]), top + 0.02, 1.12, 1.0, {"kind": "step", "t": 0.42, "far": 500.0})
	quad.call("terr", -0.62, -T, top - 1.0)
	# within: arch after arch, a colour to each
	var inn := a - n * T
	var g0 := Ground.inner(inn.x - n.x * 1.0, inn.y - n.y * 1.0).x
	var bays := maxi(1, roundi(L / 4.7))
	var fr := Cd.wall_frame(a - n * T, b - n * T, m - n * 40.0, 0.0)
	for j in bays:
		var s := (j + 0.5) * L / bays
		var p := fr * Vector3(s, 0, 0)
		var g := Ground.inner(p.x - n.x * 1.4, p.z - n.y * 1.4).x - 0.1
		k.put(_bay(k, EIGHT[j % 8]), Transform3D(fr.basis * Basis.from_scale(Vector3(L / bays / 4.7, (top - 1.0 - g) / 8.0, 1.0)), Vector3(p.x, g, p.z)))
	g0 = minf(g0, low)
	k.push(Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0, a.y)))
	var side := 1.0 if Vector3(-d.y, 0, d.x).dot(Vector3(n.x, 0, n.y)) > 0.0 else -1.0
	k.sol_box(0.0, y0, minf(side * 0.5, -side * T), L, top - 1.0, maxf(side * 0.5, -side * T))
	k.sol_box(0.0, top - 1.0, minf(side * 0.16, -side * 0.62), L, top + 0.6, maxf(side * 0.16, -side * 0.62))
	k.sol_box(0.0, top - 1.0, minf(-side * T, -side * (T - 0.3)), L, top - 0.1, maxf(-side * T, -side * (T - 0.3)))
	k.pop()


static func V(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## a bay of the inner side, 4.7 m wide and 8 high: a deep blind arch with a bench in it, a panel of its colour, a gilt wheel where the arch closes
static func _bay(k: Cd, hue: String) -> String:
	var nm := "wallbay_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 420.0)
	var w := 4.7
	var op := {"s": 0.0, "w": 3.3, "h": 5.4, "head": "persian", "n": 10, "orders": [[0.10, -0.04, "cal"], [0.34, 0.10, "gz." + hue], [0.08, 0.05, "cal"]], "rev": "pt.wh", "deep": 0.85, "fill": "pt.wh", "fill_d": 0.85, "shut": true, "pic": false}
	p.opening(op)
	var hole := Cd.hole(op)
	p.skin("pt.wh", -w * 0.5, w * 0.5, 0.0, 6.6, [hole])
	p.skin("poly", -w * 0.5, w * 0.5, 0.0, 0.62, [hole], 0.10)
	p.bx("poly", -w * 0.5, 0.60, 0.0, -w * 0.5 + 0.3, 0.68, 0.12, 0.0, "nb")
	p.skin("tl." + hue, -w * 0.5, w * 0.5, 6.6, 7.35, [], 0.03)
	for y: float in [6.52, 7.35]:
		p.bx("cal", -w * 0.5, y, -0.01, w * 0.5, y + 0.12, 0.12, 0.02, "new")
	p.skin("pt.wh", -w * 0.5, w * 0.5, 7.47, 8.0, [])
	p.quad("pt.wh", Vector3(-w * 0.5, 8.0, 0), Vector3(w * 0.5, 8.0, 0), Vector3(w * 0.5, 8.8, 0), Vector3(-w * 0.5, 8.8, 0), Vector3(0, 0, 1))
	p.quad("pt.wh", Vector3(-w * 0.5, 8.0, -0.3), Vector3(w * 0.5, 8.0, -0.3), Vector3(w * 0.5, 8.8, -0.3), Vector3(-w * 0.5, 8.8, -0.3), Vector3(0, 0, -1))
	p.bx("cal", -w * 0.5, 8.78, -0.36, w * 0.5, 8.88, 0.08, 0.02, "ew")
	p.plate("gz." + hue, PackedVector2Array([v2(-1.1, 1.2), v2(1.1, 1.2), v2(1.1, 3.0), v2(0.0, 4.4), v2(-1.1, 3.0)]), -0.83)
	p.put_flat(p_wheel(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.62), Vector3(0, 2.7, -0.80)), k)
	p.bx("cu.cm", -1.5, 0.0, -0.84, 1.5, 0.44, -0.36, 0.03, "ewb")
	return nm


static func p_wheel(k: Cd) -> String:
	return k.wheel_part("gilt", 8, 0.16)


# ------------------------------------------------------------------ a tower
static func _tower(z: Node3D, k: Cd, c: Vector2, big: bool, hue: String) -> void:
	var y := walk(c.y)
	var g := 1e9
	for j in 8:
		var a := TAU * j / 8.0
		g = minf(g, Ground.town(c.x + cos(a) * 6.0, c.y + sin(a) * 6.0) if (absf(c.x + cos(a) * 6.0) > X or c.y + sin(a) * 6.0 < 0.0 or c.y + sin(a) * 6.0 > Z) else 9.0)
	var s := 1.42 if big else 1.0
	k.put(_tower_part(k, hue), Transform3D(Basis(Vector3.UP, PI / 8.0) * Basis.from_scale(Vector3(s, 1.22 if big else 1.0, s)), V(c, y)))
	k.sol_cyl(V(c, g - 1.0), 5.4 * s, y + 3.6 - g + 1.0)
	var out := (c - v2(0, 122)).normalized()
	z.omni(V(c + out * 7.4 * s, y + 0.4), WARM, 1.4, 11.0, {"role": "eve", "by": 0.0, "nogi": true})


## its foot is the wall-walk's height: it goes down 26 m, for some stand on the cliff's edge
static func _tower_part(k: Cd, hue: String) -> String:
	var nm := "walltower_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 2600.0)
	var R := func(y: float) -> float: return 5.05 - 0.055 * y
	var seg := 32
	var course := func(key: String, y0: float, y1: float, more: float) -> void:
		p.lathe(key, PackedVector2Array([v2(R.call(y0) + more, y0), v2(R.call(y1) + more, y1)]), seg)
	course.call("poly", -26.0, -6.4, 0.10)
	p.lathe("poly", PackedVector2Array([v2(R.call(-6.4) + 0.10, -6.4), v2(R.call(-6.2) - 0.02, -6.2)]), seg)
	course.call("reda", -6.3, -1.0, 0.0)
	course.call("cal", -1.0, -0.76, 0.04)
	course.call("tl." + hue, -0.76, 0.86, 0.02)
	course.call("cal", 0.86, 1.10, 0.05)
	course.call("reda", 1.10, 1.9, 0.0)
	for j in 16:      # slots, and blind panels between them
		var a := TAU * (j + 0.5) / 16.0
		for q: Array in ([[-4.6, 1.5, 0.16], [-2.6, 1.0, 0.16]] if j % 2 == 0 else [[-4.9, 2.9, 0.42]]):
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, -0.055), Vector3(cos(a) * (R.call(q[0]) + 0.02), q[0], sin(a) * (R.call(q[0]) + 0.02))))
			if j % 2 == 0:
				p.plate("cal", Cd.rect2(-0.30, -0.14, 0.30, float(q[1]) + 0.14), 0.0)
				p.plate("pt.bk", Cd.rect2(-float(q[2]) * 0.5, 0.0, float(q[2]) * 0.5, q[1]), 0.02)
			else:
				var l := Cd.outline("persian", 1.05, q[1], 6)
				p.mould("cal", l, Cd.prof_flat(0.0, 0.09, 0.05, 0.012), false)
			p.pop()
	# the head stands out on cells, white under the colour
	p.honey_ring(["cal", "tl." + hue, "cal"], "gilt.2", Vector2.ZERO, PackedFloat32Array([4.96, 5.24, 5.56, 5.92]), 1.9, 0.46, 24)
	p.lathe("reda", PackedVector2Array([v2(5.92, 3.26), v2(5.98, 3.3), v2(5.98, 4.2)]), seg)
	p.lathe("cal", PackedVector2Array([v2(5.98, 4.18), v2(6.10, 4.22), v2(6.10, 4.40), v2(5.5, 4.42)]), seg)
	p.lathe("pt.wh", PackedVector2Array([v2(5.5, 3.3), v2(5.5, 4.42)]), seg, 0.0, TAU, true)
	p.lathe("terr", PackedVector2Array([v2(5.6, 3.36), v2(0.0, 3.38)]), seg)
	var ring := Cd.ring(24, 5.8, Vector2.ZERO)
	p.crest("cal", ring, 4.40, 1.3, 0.95, {"kind": "step", "t": 0.36, "closed": true, "far": 0.0})
	# a round room under a dome of its colour
	p.lathe("pt.wh", PackedVector2Array([v2(3.5, 3.3), v2(3.42, 7.0)]), seg)
	for j in 8:
		var a := TAU * j / 8.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 3.45, 4.3, sin(a) * 3.45)))
		var l := Cd.outline("persian", 1.0, 1.9, 6)
		p.plate("win" if j % 2 == 0 else "glass", l, 0.05)
		p.mould("gz." + hue, l, Cd.prof_flat(0.0, 0.20, 0.13, 0.02), false)
		p.pop()
	p.lathe("cu.bk", PackedVector2Array([v2(3.4, 6.7), v2(4.5, 6.95), v2(4.5, 7.08), v2(3.3, 7.42)]), seg)
	p.lathe("gilt", PackedVector2Array([v2(3.3, 7.38), v2(3.48, 7.46), v2(3.30, 7.58)]), seg)
	var striped := {"cr": "wh", "tq": "wh", "vi": "go", "wh": "nv"}
	p.dome(["gz." + hue, "gz." + str(striped.get(hue, hue))], Vector3(0, 7.5, 0), Cd.dome_prof("onion", 3.35, 4.7, 14), 16, {"lobe": 0.10})
	var f := Cd.new()
	p.put_flat(Parts.finial(f, 2.2, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 12.1, 0)), f)
	p.tube("bron", PackedVector3Array([Vector3(0, 12.0, 0), Vector3(0, 16.4, 0)]), 0.05, 5)
	Parts.cloth(p, "fl." + hue, 3.4, 0.9, 12, 3, func(u: float, v: float) -> Vector3:
		return Vector3(0.05 + u * 3.4, 16.3 - v * 0.9 * (1.0 - 0.55 * u) - u * u * 0.5, 0.16 * sin(u * 7.0) * u), false, true)
	return nm


# ------------------------------------------------------------------ the arches
const BAY := 8.2
const HW := 1.25                 # half the arches' depth
const MID := 241.6               # where the channel runs
static func water(x: float) -> float:      # the channel's water
	return lerpf(19.5, 20.4, clampf(x / X, 0.0, 1.0)) if x > 0.0 else lerpf(19.5, 19.2, clampf(-x / 112.0, 0.0, 1.0))


static func _aqueduct(z: Node3D, k: Cd) -> void:
	var arch := _arch(k)
	var pier := func(x: float, y: float, foot: float, turn: float, zz: float) -> void:
		k.put(_pier(k), Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1, y - 0.55 - foot, 1)), Vector3(x, foot, zz)))
	var W := walk(Z)
	for run: Array in [[205.0, 13.0], [-9.6, -116.0]]:      # inbound from the corner to the tower; on from there to the leat
		var n := roundi(absf(float(run[1]) - float(run[0])) / BAY)
		var b := absf(float(run[1]) - float(run[0])) / n
		var sg := signf(float(run[1]) - float(run[0]))
		for j in n:
			var x := float(run[0]) + sg * b * (j + 0.5)
			k.put(arch, Transform3D(Basis.from_scale(Vector3(b / BAY, 1, 1)), Vector3(x, water(x), MID)))
			if j > 0:
				var xp := float(run[0]) + sg * b * j
				pier.call(xp, water(xp) - 6.9, W, 0.0, MID)
				_star(k, Vector3(xp, water(xp) - 3.1, MID), EIGHT[j % 8])
		for x: float in [float(run[0]) + sg * 0.55, float(run[1]) - sg * 0.55]:
			pier.call(x, water(x) - 6.9, W, 0.0, MID)
		var line := PackedVector2Array([v2(run[0], MID), v2((float(run[0]) + float(run[1])) * 0.5, MID), v2(run[1], MID)])
		Flow.ribbon(k, "wa.brook", line, 0.92, [water(line[0].x), water(line[1].x), water(line[2].x)])
		k.sol_box(minf(run[0], run[1]), 12.0, MID - HW, maxf(run[0], run[1]), 21.0, MID + HW)
	# where nobody needed any more of it, it stops, in steps
	for j in 3:
		var x := -116.0 - 3.4 * (j + 0.5)
		var h := 15.4 - 2.3 * j
		k.bx("reda", x - 1.7, W, MID - HW, x + 1.7, h, MID + HW, 0.0, "tb")
		k.bx("cal", x - 1.78, h, MID - HW - 0.08, x + 1.78, h + 0.24, MID + HW + 0.08, 0.03, "b")
		k.crest("cal", PackedVector2Array([v2(x - 1.6, MID), v2(x + 1.6, MID)]), h + 0.24, 1.05, 0.95, {"kind": "step", "t": 0.42, "far": 500.0})
	_leaks(z, k)
	# the arches that bring it: from the settling pool over the fields to the corner
	var a := v2(262, 398)
	var c := v2(209.5, 246.0)
	var L := a.distance_to(c)
	var n := roundi(L / BAY)
	var turn := -atan2(c.y - a.y, c.x - a.x)
	for j in n:
		var t := (j + 0.5) / n
		var p := a.lerp(c, t)
		var y := lerpf(21.3, 20.45, t)
		k.put(arch, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(L / n / BAY, 1, 1)), V(p, y)))
		var q := a.lerp(c, float(j) / n)
		var gr := Ground.town(q.x, q.y)
		if y - 7.4 > gr:
			k.put(_pier(k), Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1, y - 6.9 - gr + 1.0, 1)), V(q, gr - 1.0)))
			k.push(Transform3D(Basis(Vector3.UP, turn), V(q, 0)))
			k.sol_box(-1.1, gr - 1.0, -HW, 1.1, y - 6.0, HW)
			k.pop()
	Flow.ribbon(k, "wa.brook", PackedVector2Array([a, a.lerp(c, 0.5), c]), 0.92, [21.3, 20.87, 20.45])
	# the settling pool, eight-sided, and the cut that feeds it from the river
	var pool := Cd.ring(8, 6.4, a, PI / 8)
	k.prism("poly", Cd.ring(8, 7.4, a, PI / 8), 12.0, 21.9, {"top": false, "bot": false})
	k.band("cal", Cd.ring(8, 7.5, a, PI / 8), pool, 21.9)
	k.prism("tl.tq", pool, 20.0, 21.9, {"top": false, "bot": false, "in": true})
	k.flat("wa.pool", pool, 21.3)
	k.sol_cyl(V(a, 12.0), 7.3, 9.9)
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(305, 408), v2(284, 404), v2(268.6, 399.4)]), 1.3, [21.7, 21.5, 21.32])
	for s: float in [-1.0, 1.0]:
		for e: Array in [[v2(305, 408), v2(284, 404)], [v2(284, 404), v2(268.6, 399.4)]]:
			var u: Vector2 = e[0]
			var w: Vector2 = e[1]
			var o := (w - u).orthogonal().normalized() * s
			k.quad("poly", V(u + o * 0.65, 22.0), V(w + o * 0.65, 21.9), V(w + o * 1.3, 21.9), V(u + o * 1.3, 22.0), Vector3.UP)
			k.quad("poly", V(u + o * 0.65, 20.8), V(w + o * 0.65, 20.8), V(w + o * 0.65, 21.9), V(u + o * 0.65, 22.0), Vector3(-o.x, 0, -o.y))
			k.quad("poly", V(u + o * 1.3, 18.0), V(w + o * 1.3, 18.0), V(w + o * 1.3, 21.9), V(u + o * 1.3, 22.0), Vector3(o.x, 0, o.y))


## a bay of the channel on its arch: from pier to pier along x, 0 its water
static func _arch(k: Cd) -> String:
	var nm := "aqueduct"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 1600.0)
	var h := BAY * 0.5
	var hole := Cd.moved(Cd.outline("persian", 6.1, 4.4, 14), v2(0, -7.5))
	for s: float in [1.0, -1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * HW)))
		p.skin("reda", -h, h, -7.5, -0.9, [hole])
		p.voussoirs(["cal", "reda"], hole, 0.52, -6.3, 0.05, 0.42)
		p.skin("cal", -h, h, -0.9, -0.62, [], 0.06)
		p.skin("reda", -h, h, -0.62, 0.42, [], 0.0)
		p.bx("cal", -h, 0.42, -0.79, h, 0.62, 0.12, 0.02, "ew")
		p.quad("cal", Vector3(-h, -0.5, -0.79), Vector3(h, -0.5, -0.79), Vector3(h, 0.44, -0.79), Vector3(-h, 0.44, -0.79), Vector3(0, 0, -1))
		for j in 9:      # beam ends under the coping
			p.bx("cu.bk", -h + (j + 0.5) * BAY / 9.0 - 0.09, -0.86, 0.05, -h + (j + 0.5) * BAY / 9.0 + 0.09, -0.68, 0.24, 0.0, "nb")
		p.pop()
	p.throat("reda", hole, -HW, HW)
	return nm


## a pier, a metre high: it is drawn out to what is wanted
static func _pier(k: Cd) -> String:
	var nm := "aqueduct_pier"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 1600.0)
	p.bx("reda", -1.05, 0.0, -HW, 1.05, 1.0, HW, 0.0, "tb")
	return nm


static func _star(k: Cd, at: Vector3, hue: String) -> void:
	var nm := "aqueduct_star_" + hue
	if not k.has_part(nm):
		var p := k.piece(nm, 700.0)
		for s: float in [1.0, -1.0]:
			p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * (HW + 0.02))))
			p.lathe_z("cal", Vector3(0, 0, 0.0), 0.86, 0.03, 24)
			var l := PackedVector2Array()
			for j in 16:
				l.append(Vector2.from_angle(TAU * j / 16.0) * (0.76 if j % 2 == 0 else 0.56))
			p.plate("gz." + hue, l, 0.045)
			p.pop()
	k.put(nm, Transform3D(Basis.IDENTITY, at))


## it leaks at three places, and always has: what grows under them is the Keeper's, and she will not have it mended
static func _leaks(z: Node3D, k: Cd) -> void:
	var f := Flow.new()
	var W := walk(Z)
	for x: float in [126.0, 39.5, -73.0]:
		var y := water(x) - 0.62
		for s: float in [-1.0, 1.0]:
			for j in 4:
				var p := Vector3(x + (j - 1.5) * 0.5 + sin(j * 3.1 + x) * 0.2, y, MID + s * (HW + 0.16))
				f.arc(p, Vector3(0, 0, s * (0.25 + 0.1 * j)), W + 0.05, 0.010, 0.05, 4, 10)
			z.grow().bed(["fern", "snail", "curtain2"], Cd.rect2(x - 1.9, minf(MID + s * (HW + 0.2), MID + s * (HW + 0.95)), x + 1.9, maxf(MID + s * (HW + 0.2), MID + s * (HW + 0.95))), W, 0.32)
	f.build(z, "Leaks", {"rate": 1.3, "opacity": 0.6, "far": 160.0})


# ------------------------------------------------------------------ the gate company's roof
## behind the north wall either side of the gate their rooms lie under a flat roof, on which in summer they live
static func _company(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 25.8, s * 69.4)
		var x1 := maxf(s * 25.8, s * 69.4)
		var r := Cd.rect2(x0, T, x1, 14.5)
		Shell.block(z, r, -1.6, 5.9, Shell.PLAIN, {}, {"skip": [0, 2, 3 if s > 0.0 else 1], "gold": "", "behind": false})
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 + int(s)
		for j in 4:      # awnings on poles, no two alike, a rug under each
			var c := v2(s * (32.0 + j * 9.6), 8.6 + rng.randf_range(-0.6, 0.6))
			var hue: String = EIGHT[(j * 3 + int(s) + 8) % 8]
			var hw := 2.0
			var hd := 1.6
			var y := 5.3
			for e: Vector2 in [v2(-1, -1), v2(1, -1), v2(1, 1), v2(-1, 1)]:
				k.tube("maho", PackedVector3Array([Vector3(c.x + e.x * hw, y, c.y + e.y * hd), Vector3(c.x + e.x * hw, y + 2.3 + 0.4 * e.y * -1.0, c.y + e.y * hd)]), 0.05, 6)
			var pc := k.piece("awning_%d_%d" % [j, int(s)], 260.0)
			Parts.cloth(pc, "mu." + hue, 4.5, 3.7, 10, 8, func(u: float, v: float) -> Vector3:
				return Vector3((u - 0.5) * 4.5, 2.72 - v * 0.85 - 0.42 * sin(PI * u) * sin(PI * v) + 0.1 * sin(u * 9.0 + v * 4.0), (v - 0.5) * 3.7), true, true)
			k.put("awning_%d_%d" % [j, int(s)], Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))
			k.put(Parts.rug(k, ["rg.andes", "rg.eye", "rg.temple", "rg.andes"][j], 2.4, 1.6, "rp." + hue), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)), Vector3(c.x, y + 0.01, c.y)))
			for i in 3:
				k.put(Parts.cushion(k, "sk." + str(EIGHT[(j + i * 2) % 8]), 0.6, 0.5, 0.18, "gilt.2"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(c.x + rng.randf_range(-1.2, 1.2), y + 0.02, c.y + rng.randf_range(-0.8, 0.8))))
			if j < 3:      # and between them the washing
				var a := Vector3(c.x + s * 3.2, y + 2.0, c.y - 1.8)
				var b := Vector3(c.x + s * 6.6, y + 2.0, c.y + 1.6)
				k.tube("maho", PackedVector3Array([a - Vector3(0, 2.0, 0), a]), 0.035, 6)
				k.tube("maho", PackedVector3Array([b - Vector3(0, 2.0, 0), b]), 0.035, 6)
				k.tube("musl", PackedVector3Array([a, a.lerp(b, 0.5) - Vector3(0, 0.16, 0), b]), 0.012, 4)
				var q := k.piece("washing_%d_%d" % [j, int(s)], 160.0)
				for i in 5:
					var wd := 0.5 + 0.12 * (i % 3)
					var x := -1.9 + i * 0.95
					Parts.cloth(q, "mu." + str(["cr", "wh", "sf", "bl", "wh"][(i + j) % 5]), wd, 0.95, 4, 4, func(u: float, v: float) -> Vector3:
						return Vector3(x + (u - 0.5) * wd, -0.04 - v * 0.95 - 0.10 * sin(PI * (x + 2.3) / 4.6), 0.05 * sin(u * 5.0 + i) * v), true, true)
				k.put("washing_%d_%d" % [j, int(s)], Transform3D(Basis(Vector3.UP, -atan2(b.z - a.z, b.x - a.x)), a.lerp(b, 0.5)))
