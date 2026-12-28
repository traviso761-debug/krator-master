extends RefCounted
## THE ENVOYS' THROAT (zone "envoys", in its own axes: x 6.6..8.8, z -21.0..-8.4), the way from their hall to the kitchen behind it. It is narrow and high and of red lime, and its ceiling is
## bent over like a hand behind an ear. The day comes down a slit along the head of one wall and finds the other: there every guest's room has a piece of wall of its own stone, and
## out of it come that room's horns. They are of brass, and how wide one is goes by how far it is from the door: from there they look all alike. It is no secret

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")

const THROAT := "lw.#573632"
const WOOD := "wal"
const MID := -14.7
const SPRING := 2.95                     # where the ceiling begins to bend
const CROWN := 4.90
const SLIT := 7.06                       # it is open from the wall to here
const TOP := 5.58
const LEAN := 0.46                       # so far the mouth of each is turned to the door
const SIZES := [0.045, 0.075, 0.12, 0.18, 0.27, 0.38, 0.52, 0.70, 0.92]
const SEG := [10, 12, 14, 18, 40, 48, 48, 60, 60]
const DEEP := [5, 6, 7, 9, 11, 12, 13, 14, 15]
const LEAVES := [0, 0, 0, 0, 8, 8, 8, 10, 10]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## how wide a horn is at x along the wall (from its middle; the door is at 6.3)
static func wide(x: float) -> float:
	return 0.040 + 0.080 * (6.0 - x)


## how far one of that width comes out of the wall
static func long(d: float) -> float:
	return 0.62 * pow(d / 0.92, 0.6)


## where the mouth of one lies that is d wide, from where it leaves the wall (x along the wall to the door, z into the room)
static func mouth(d: float) -> Vector3:
	var r := long(d) / LEAN
	return Vector3(r * (1.0 - cos(LEAN)), 0.0, r * sin(LEAN))


static var _list: Array = []
static var count := 0                    # (how many have been let into the wall: the words test holds the note to it)


## [x, y, how wide, whose stool stands before it or -1]: first the six one sits down at, then as many others as there is room for, the large ones first
static func horns() -> Array:
	if not _list.is_empty():
		return _list
	var l: Array = []
	for j in 6:
		var x := -4.6 + 1.84 * j
		l.append([x, maxf(1.22, 1.03 + wide(x) * 0.5), wide(x), j])
	var rng := RandomNumberGenerator.new()
	rng.seed = 611
	for i in 3600:
		var x := 6.30 - 0.5 * pow(12.2 / 0.5, rng.randf())
		var w := maxf(0.036, wide(x) * lerpf(1.0, 0.50, pow(i / 3600.0, 0.7)) * rng.randf_range(0.86, 1.0))
		var y := rng.randf_range(0.40 + w * 0.5, 2.84 - w * 0.5)
		if absf(x) > 6.23 - w * 0.5:
			continue
		var free := true
		for q: Array in l:
			if v2(x - float(q[0]), y - float(q[1])).length() < (w + float(q[2])) * 0.52 + 0.012:
				free = false
				break
		if free:
			l.append([x, y, w, -1])
	_list = l
	return l


## who sits before the j-th of the six has an ear at it: where the stool stands, in the room's own axes, and where they face
static func stool(j: int) -> Array:
	var x := -4.6 + 1.84 * j
	var m := mouth(wide(x)) + Vector3(x, 0.0, 0.0)
	var a := v2(sin(LEAN), cos(LEAN)) * (0.06 if wide(x) < 0.4 else 0.03)
	var f := v2(sin(LEAN), cos(LEAN))
	return [v2(8.8 - m.z - a.y, MID + m.x + a.x) - f * 0.06, f]


## As thick as a thumb where it leaves the wall, and it opens like a flower: the great ones are beaten of eight or ten leaves, and one sees where they have been joined
static func horn(k: Cd, n: int) -> String:
	var nm := "env_horn_%d" % n
	if k.has_part(nm):
		return nm
	var D: float = SIZES[n]
	var L := long(D)
	var p := k.piece(nm, clampf(D * 130.0, 9.0, 60.0))
	var seg: int = SEG[n]
	var deep: int = DEEP[n]
	var leaves: int = LEAVES[n]
	var rows: Array = []
	for i in deep + 1:
		var t := i / float(deep)
		var a := LEAN * t
		var c := Vector3(1.0 - cos(a), 0.0, sin(a)) * (L / LEAN)
		var e := Vector3(cos(a), 0.0, -sin(a))
		var out := Vector3(sin(a), 0.0, cos(a))
		var row := PackedVector3Array()
		for j in seg + 1:
			var u := TAU * (j % seg) / float(seg)
			var lobe := cos(leaves * u) * pow(t, 7.0) if leaves > 0 else 0.0
			var R := D * 0.5 * (0.105 + 0.19 * t + 0.705 * pow(t, 4.2)) * (1.0 + 0.040 * lobe)
			row.append(c + e * cos(u) * R + Vector3.UP * sin(u) * R + out * D * (-0.075 * smoothstep(0.84, 1.0, t) + 0.018 * lobe))
		rows.append(row)
	p.sheet("brass", rows, true, 1.0, true)
	if n >= 3:
		p.tube("bron", rows[deep], D * 0.0070, 5)
	if n >= 4:
		for q: int in [int(deep * 0.36), int(deep * 0.66)]:      # (where the smith has put one piece into the next)
			p.tube("brass", rows[q], 0.0022 + D * 0.002, 5)
		for i in leaves:
			var l := PackedVector3Array()
			for r in range(int(deep * 0.66), deep + 1):
				l.append(rows[r][int((i + 0.5) * seg / leaves)])
			p.tube("brass", l, 0.0012 + D * 0.0016, 5)
	p.face("void", Cd.up3(Cd.ring(10, D * 0.0535), 0.006), Vector3.BACK)
	p.lathe_z("brass", Vector3(0, 0, 0.007), D * 0.075 + 0.008, 0.012, 12 if n < 4 else 24)
	return nm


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


## `stone`: of what each room is, from the Republic's at the far end to the Lizardmen's at the door: iron, clay, lime, grey stone, porphyry, green stone
static func draw(z: Node3D, stone: Array) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "envoys.pass", {"wall_h": TOP, "floor": {"key": "brk"}, "bands": [[0.0, 0.16, "smok.w", 0.02], [0.16, 99.0, THROAT]], "ceil": {"k": "none"},
		"door": {"s": {"head": "flat", "orders": [[0.09, -0.02, WOOD]], "rev": THROAT}}})
	_ceiling(z, k, r)
	Sets.on(z, r, 1, func(_L: float) -> void: _wall(z, k, stone))
	Sets.on(z, r, 3, func(_L: float) -> void: _bells(k, stone))
	for j in 6:
		var s := stool(j)
		k.put(_stool(k), Transform3D(Basis(Vector3.UP, 1.3 * j), Vector3((s[0] as Vector2).x, 0.0, (s[0] as Vector2).y)))
	for s: float in [-4.6, 0.0, 4.6]:
		Sets.arm(z, r, 3, s, 2.12 if s != 0.0 else 2.45, 0.85, 7.0, {"key": "bron.m", "role": {"role": "eve", "by": 0.25, "spec": 0.7}})
	z.probe(Vector3(7.7, 2.6, MID), Vector3(2.4, 5.8, 12.8), {"interior": true, "box": true, "off": Vector3(-0.5, -0.8, 1.6)})
	z.thing({"id": "envoys.horns", "p": Vector3(8.7, 1.95, MID), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.bells", "p": Vector3(6.8, 1.8, MID), "kind": "read", "reach": 2.6})


## one bend from the wall of horns up to the slit, and the slit
static func _ceiling(z: Node3D, k: Cd, r: Dictionary) -> void:
	const Z0 := -21.0
	const Z1 := -8.4
	var rows: Array = []
	for i in 19:
		var a := PI * 0.5 * i / 18.0
		var row := PackedVector3Array()
		for j in 9:
			row.append(Vector3(SLIT + (8.8 - SLIT) * cos(a), SPRING + (CROWN - SPRING) * sin(a), lerpf(Z0, Z1, j / 8.0)))
		rows.append(row)
	k.sheet(THROAT, rows, false, 1.0)
	k.tube(THROAT, PackedVector3Array([Vector3(SLIT + 0.01, CROWN + 0.034, Z0), Vector3(SLIT + 0.01, CROWN + 0.034, Z1)]), 0.036, 10)
	k.quad(THROAT, Vector3(SLIT - 0.02, CROWN + 0.03, Z0), Vector3(SLIT - 0.02, CROWN + 0.03, Z1), Vector3(SLIT - 0.02, TOP, Z1), Vector3(SLIT - 0.02, TOP, Z0), Vector3.LEFT)
	k.flat("gl.frost", Cd.rect2(6.60, Z0, SLIT, Z1), TOP - 0.02, false)
	for i in 13:
		var zz := lerpf(Z0, Z1, (i + 1) / 14.0)
		k.bx("iron", 6.60, TOP - 0.065, zz - 0.012, SLIT, TOP - 0.02, zz + 0.012, 0.0, "tew")
	Rooms.shade_top(z, r["poly"], TOP + 0.06)
	z.area(Vector3(6.83, TOP - 0.12, MID), Vector3.DOWN, 0.42, 12.2, Color(1.0, 0.98, 0.94), 1.25, 9.0, {"role": "day", "gi": 1.3, "fog": 0.9, "att": 0.8, "shadow": true, "spec": 0.9, "name": "Slit"})


static func _wall(z: Node3D, k: Cd, stone: Array) -> void:
	for j in 6:
		var x0 := -5.52 + 1.84 * j if j > 0 else -6.3
		var x1 := -3.68 + 1.84 * j if j < 5 else 6.3
		k.bx(stone[j], x0, 0.16, 0.0, x1, SPRING, 0.014, 0.0, "nbew")
		if j > 0:
			k.bx("brass", x0 - 0.007, 0.16, 0.0, x0 + 0.007, SPRING, 0.022, 0.002, "nb")
	count = 0
	for q: Array in horns():
		count += 1
		var d: float = q[2]
		var n := 0
		for i in SIZES.size():      # (each is one of nine, made a little larger or smaller)
			if absf(log(d / float(SIZES[i]))) < absf(log(d / float(SIZES[n]))):
				n = i
		var turn := 0.0
		if int(q[3]) < 0:      # (and they look down, or up, at whoever comes in)
			turn = clampf((1.55 - float(q[1])) * 0.42, -0.6, 0.5) + 0.16 * sin(float(q[0]) * 7.3 + float(q[1]) * 11.0)
		k.put(horn(k, n), Transform3D(Basis(Vector3.BACK, turn).scaled(Vector3.ONE * (d / float(SIZES[n]))), Vector3(q[0], q[1], 0.014)))
		if d > 0.40 and float(q[1]) - d * 0.5 < 1.75:
			var m := mouth(d)
			k.sol_box(float(q[0]) + m.x - d * 0.34, float(q[1]) - d * 0.34, 0.0, float(q[0]) + m.x + d * 0.34, float(q[1]) + d * 0.34, m.z)
		if int(q[3]) >= 0:
			z.thing({"id": "envoys.horn.%d" % (int(q[3]) + 1), "p": (k.xf as Transform3D) * (Vector3(q[0], q[1], 0.0) + mouth(d)), "kind": "use", "reach": 1.7})


## over against them a bell for each room, and under it a piece of that room's stone
static func _bells(k: Cd, stone: Array) -> void:
	k.bx(WOOD, -2.6, 1.95, 0.0, 2.6, 2.07, 0.03, 0.004)
	for j in 6:
		var x := -2.2 + 0.88 * j
		k.tube("iron", PackedVector3Array([Vector3(x, 2.01, 0.03), Vector3(x, 2.05, 0.10), Vector3(x + 0.06, 1.99, 0.13), Vector3(x + 0.10, 1.90, 0.12)]), 0.007, 6)
		if j in [1, 4]:      # (the two that are used)
			k.ball("mu.cm", Vector3(x + 0.10, 1.785, 0.12), 0.024, 9, 1.2)
		k.bx("page.a", x + 0.13, 1.70, 0.115, x + 0.165, 1.79, 0.117, 0.0)
		k.tube("rope", PackedVector3Array([Vector3(x + 0.10, 1.90, 0.12), Vector3(x + 0.147, 1.79, 0.116)]), 0.0012, 3)
		k.lathe_at("brass", v2(x + 0.10, 0.12), PackedVector2Array([v2(0.0, 1.83), v2(0.058, 1.80), v2(0.062, 1.80), v2(0.045, 1.85), v2(0.03, 1.90), v2(0.0, 1.91)]), 14)
		k.bx(stone[j], x - 0.05, 1.50, 0.0, x + 0.15, 1.64, 0.022, 0.006, "n")
