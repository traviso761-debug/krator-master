extends RefCounted
## THE HOUSEHOLD BELOW, what it keeps (cd_z_under.gd; the zone's own axes).
##   the linen cellar    A LABYRINTH OF FOLDED WHITE: five squares of shelves one inside the other, each with one gap, on the side away from the last. It is
##                       eighty metres to the middle, which is eight from the door. She who keeps it sits there
##   the lamp room       A THOUSAND LAMPS AND ONE FLAME. The lamps stand in banks round it like people round a stage, dark all day; each has the flame in it,
##                       very small. At dusk they are lit from it and carried up, and the banks are empty

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Old := preload("res://citadel/cd_old.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Way := preload("res://citadel/cd_z_way.gd")

const WOOD := "wd.#7d735f"
const DARK := "wal.o"
const WHITE := "wd.#a79f8c"
const DAY := Color(0.94, 0.94, 0.92)
const EVE := {"role": {"role": "eve", "by": 0.0}}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_linen(z)
	_lamps(z)


# ------------------------------------------------------------------ the linen cellar
const M0 := Vector2(-51.75, -20.4167)     # the labyrinth's corner ...
const CELL := Vector2(1.65, 1.58333)      # ... and its mesh: ten by ten, the room's four middle columns on it at 3 and 7
const DEEP := 0.46                        # a shelf seen from both sides
const LEVELS := [0.10, 0.52, 0.94, 1.36, 1.78, 2.20]


static func node(i: float, j: float) -> Vector2:
	return M0 + CELL * v2(i, j)


static func _linen(z: Node3D) -> void:
	var k: Cd = z.k
	Old.room(z, "under.linen", {"nx": 5, "nz": 3, "floor": "cu.#8f897b", "wall": {"old": 2.0, "keys": ["old.w"], "lime": "lime.w", "e": 0.8, "reach": 7.0}, "col": "old.w", "day": [DAY, 1.6, 22.0, 1.0],
		"more": {
			1: [Old.lamp(3.2).merged({"x": 3.2})],
			3: [Old.slot(0, 3.62, 1.3, 0.92, 0.55, 0.55).merged({"x": 6.33}), Old.slot(0, 3.62, 1.3, 0.92, 0.55, 0.55).merged({"x": 0.0}), Old.slot(0, 3.62, 1.3, 0.92, 0.55, 0.55).merged({"x": -6.33})]}})
	z.bounce(Vector3(-43.5, 3.0, -12.5), Vector3(33.6, 6.8, 19.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.75})
	z.probe(Vector3(-43.5, 2.8, -12.5), Vector3(33.0, 6.2, 19.0), {"box": true, "interior": true, "off": Vector3(0, 0.6, 0)})
	for i in 3:
		z.glass_sun("Linen%d" % i, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-62.35, 4.08, -12.5 + 6.33 * (i - 1))), 1.3, 0.92, "gl_open", 60.0, Vector3(-60.0, 0.0, -22.0), Vector3(-27.0, 5.8, -3.0),
			{"k": 0.0006, "mean": Color(1.0, 0.86, 0.66), "back": 0.4, "back_r": 8.0, "sat": 1.0})
	var rng := RandomNumberGenerator.new()
	rng.seed = 4011
	for q in 5:
		var a := q
		var b := 10 - q
		var gap := 5 if q % 2 == 0 else 4
		for i in range(a, b):
			if not (q % 2 == 0 and i == gap):
				_press(k, node(i, a), node(i + 1, a), rng, q == 1 and i == 7)
			if not (q % 2 == 1 and i == gap):
				_press(k, node(i, b), node(i + 1, b), rng)
			_press(k, node(a, i), node(a, i + 1), rng)
			_press(k, node(b, i), node(b, i + 1), rng)
		if q != 3:      # (its corners; at the fourth square the room's columns are the corners)
			for c: Vector2 in [node(a, a), node(b, a), node(b, b), node(a, b)]:
				k.bx(WHITE, c.x - 0.245, 0.0, c.y - 0.245, c.x + 0.245, 2.62, c.y + 0.245, 0.012, "b")
				k.sol_box(c.x - 0.245, 0.0, c.y - 0.245, c.x + 0.245, 2.62, c.y + 0.245)
	# lanterns, where one turns in
	for q: Array in [[5.5, 0.5], [4.5, 9.5], [0.5, 5.0], [9.5, 5.0], [5.5, 2.5], [4.5, 7.5], [2.5, 5.0], [7.5, 5.0], [5.0, 5.0]]:
		var p := node(q[0], q[1])
		var y := 3.05
		var up := Old.over([-60.0, -53.4, -46.8, -40.2, -33.6, -27.0], [-22.0, -15.6667, -9.3333, -3.0], 3.1, 1.7, p)
		k.put(_lantern(k), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(p.x, y, p.y)))
		k.tube("iron", PackedVector3Array([Vector3(p.x, y, p.y), Vector3(p.x, up, p.y)]), 0.005, 5)
		z.omni(Vector3(p.x, y - 0.18, p.y), Color(1.0, 0.86, 0.66), 0.75, 7.5, {"spec": 0.2, "fog": 0.5, "size": 0.12, "nogi": q[1] == 5.0 and q[0] != 5.0})
	# the middle: a chair, a table, a book, a shawl; and the sheet they have all been folded to
	var m := node(5, 5)
	k.push(Transform3D(Basis(Vector3.UP, 0.12), Vector3(m.x - 0.35, 0, m.y - 0.25)))
	k.bx(WOOD, -0.52, 0.70, -0.34, 0.52, 0.735, 0.34, 0.008)
	for x: float in [-0.45, 0.45]:
		for s: float in [-0.27, 0.27]:
			k.bx(WOOD, x - 0.025, 0.0, s - 0.025, x + 0.025, 0.70, s + 0.025, 0.005, "t")
	k.sol_box(-0.52, 0, -0.34, 0.52, 0.74, 0.34)
	k.bx("hide", -0.30, 0.736, -0.18, 0.08, 0.80, 0.12, 0.004)
	k.bx("paper", -0.292, 0.741, -0.172, 0.084, 0.795, 0.112, 0.0)
	k.put(_fold(k, 6), Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.30, 0.737, 0.08)))
	k.ball("river", Vector3(0.30, 0.80, 0.08), 0.045, 12, 0.6)
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(-0.36, 0.737, 0.24)))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -2.75), Vector3(m.x + 0.10, 0, m.y + 0.55)))
	_chair(k)
	k.pop()
	z.omni(Vector3(m.x - 0.7, 1.0, m.y), Old.WARM, 0.45, 3.4, {"nogi": true, "spec": 0.3, "flick": 0.3, "size": 0.02})
	z.thing({"id": "under.linen.keeper", "p": Vector3(m.x + 0.1, 0.6, m.y + 0.5), "kind": "sit"})
	z.thing({"id": "under.linen.book", "p": Vector3(m.x - 0.45, 0.8, m.y - 0.25), "kind": "read"})
	z.thing({"id": "under.linen.first", "p": Vector3(m.x - 0.05, 0.78, m.y - 0.15), "kind": "look"})
	z.thing({"id": "under.linen.walls", "p": Vector3(node(5.5, 0).x, 1.6, node(0, 0).y + 1.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "under.linen.missing", "p": Vector3(node(8, 0).x, 1.5, node(0, 1).y + 0.3), "kind": "look"})
	_airing(z, k)
	_screw(z, k)


## one mesh of shelf from a to b, seen from both sides, three stacks to a shelf
static func _press(k: Cd, a: Vector2, b: Vector2, rng: RandomNumberGenerator, missing := false) -> void:
	var L := a.distance_to(b)
	var along_x := absf(a.y - b.y) < 0.01
	var nm := "press_%d" % int(L * 100)
	if not k.has_part(nm):
		var p := k.piece(nm)
		for y: float in LEVELS:
			p.bx(WHITE, -L * 0.5, y - 0.028, -DEEP * 0.5, L * 0.5, y, DEEP * 0.5, 0.0, "ew")
		p.bx(WHITE, -L * 0.5, 0.0, -DEEP * 0.5 + 0.03, L * 0.5, 0.073, DEEP * 0.5 - 0.03, 0.0, "ewtb")
		p.bx(WHITE, -L * 0.5, 2.58, -DEEP * 0.5 - 0.02, L * 0.5, 2.62, DEEP * 0.5 + 0.02, 0.0, "ew")
		for x: float in [-L * 0.5, L * 0.5]:
			p.bx(WHITE, x - 0.018, 0.0, -DEEP * 0.5 - 0.004, x + 0.018, 2.585, DEEP * 0.5 + 0.004, 0.0, "tb")
		p.sol_box(-L * 0.5, 0.0, -DEEP * 0.5, L * 0.5, 2.62, DEEP * 0.5)
	var m := (a + b) * 0.5
	var fr := Transform3D(Basis(Vector3.UP, 0.0 if along_x else PI * 0.5), Vector3(m.x, 0, m.y))
	k.put(nm, fr)
	for i in LEVELS.size():
		for j in 3:
			if missing and i == 3 and j == 2:      # the one gap in all of it
				continue
			var at := Vector3((j - 1) * 0.50 + rng.randf_range(-0.012, 0.012), LEVELS[i] + 0.001, rng.randf_range(-0.012, 0.012))
			k.put(_fold(k, rng.randi() % 6), fr * Transform3D(Basis(Vector3.UP, rng.randf_range(-0.03, 0.03) + (PI if rng.randf() < 0.5 else 0.0)), at))
			if rng.randf() < 0.16:      # (a corner has come out and hangs)
				k.put(_corner(k, rng.randi() % 3), fr * Transform3D(Basis(Vector3.UP, 0.0 if rng.randf() < 0.5 else PI), at + Vector3(rng.randf_range(-0.10, 0.10), 0.0, 0.0)))


## a stack of folded sheets: their folds to the front and to the back. Some have the house's blue thread along the edge. (6: one alone)
static func _fold(k: Cd, j: int) -> String:
	var nm := "linenfold_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + j
	var n: int = [7, 6, 8, 7, 5, 8, 1][j]
	var y := 0.0
	for i in n:
		var t := rng.randf_range(0.036, 0.050) if j != 4 else rng.randf_range(0.052, 0.064)
		var d := 0.196 + rng.randf_range(-0.012, 0.010)
		var w := 0.218 + rng.randf_range(-0.014, 0.010)
		var ox := rng.randf_range(-0.007, 0.007)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for q: Vector2 in [v2(d - t * 0.42, 0.001), v2(d, t * 0.5), v2(d - t * 0.42, t - 0.001), v2(-d + t * 0.42, t - 0.001), v2(-d, t * 0.5), v2(-d + t * 0.42, 0.001)]:
			A.append(Vector3(ox - w, y + q.y, q.x))
			B.append(Vector3(ox + w, y + q.y, q.x))
		p.rule("linen", A, B, -1.0, false, 0.45)
		for s: float in [-1.0, 1.0]:
			p.quad("linen", Vector3(ox + s * w, y + 0.001, -d + t * 0.3), Vector3(ox + s * w, y + 0.001, d - t * 0.3), Vector3(ox + s * w, y + t - 0.001, d - t * 0.3), Vector3(ox + s * w, y + t - 0.001, -d + t * 0.3), Vector3(s, 0, 0))
			if j == 1 or j == 3:
				p.quad("wo.#2f3f68", Vector3(ox - w, y + t * 0.5 - 0.003, s * (d + 0.0012)), Vector3(ox + w, y + t * 0.5 - 0.003, s * (d + 0.0012)), Vector3(ox + w, y + t * 0.5 + 0.003, s * (d + 0.0012)), Vector3(ox - w, y + t * 0.5 + 0.003, s * (d + 0.0012)), Vector3(0, 0, s))
		y += t
	return nm


## a corner of a sheet, out of its fold: over the shelf's edge and down
static func _corner(k: Cd, j: int) -> String:
	var nm := "linencorner_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var rows: Array = []
	var L: float = [0.26, 0.19, 0.33][j]
	for i in 8:
		var t := i / 7.0
		var w := lerpf(0.13, 0.012, pow(t, 1.15))
		var row := PackedVector3Array()
		for u in 9:
			var a := u / 8.0 * 2.0 - 1.0
			row.append(Vector3(0.05 * t * (1.0 if j != 1 else -1.0) + a * w, 0.055 - maxf(t - 0.12, 0.0) * L, 0.196 + 0.048 * smoothstep(0.0, 0.2, t) + 0.014 * sin(a * 5.0 + j) * smoothstep(0.1, 0.6, t)))
		rows.append(row)
	p.sheet("linen", rows, false, -1.0, true)
	return nm


static func _lantern(k: Cd, lit := "sy.#d8c49a") -> String:      # (lit: "ln.#d8c49a" where it is lit at dusk only)
	var nm := "linenlantern" + ("" if lit.begins_with("sy") else "_eve")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	k.shadeless(nm)
	p.tube("iron", _ring_up(0.035), 0.004, 6)
	p.prism("fe", Cd.ring(4, 0.130, Vector2.ZERO, PI / 4), -0.105, -0.085, {"bot": true})
	p.lathe("fe", PackedVector2Array([v2(0.088, -0.085), v2(0.030, -0.045), v2(0.022, -0.030), v2(0.0, -0.028)]), 8)
	p.prism(lit, Cd.rect2(-0.072, -0.072, 0.072, 0.072), -0.295, -0.105, {"top": false, "bot": false})
	p.prism("fe", Cd.ring(4, 0.130, Vector2.ZERO, PI / 4), -0.315, -0.295, {"bot": true})
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			p.bx("iron", a * 0.076 - 0.007, -0.297, b * 0.076 - 0.007, a * 0.076 + 0.007, -0.103, b * 0.076 + 0.007, 0.0, "tb")
	return nm


static func _ring_up(r: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for j in 13:
		l.append(Vector3(cos(TAU * j / 12.0) * r, sin(TAU * j / 12.0) * r, 0.0))
	return l


## a high-backed chair with a shawl over it
static func _chair(k: Cd) -> void:
	for x: float in [-0.22, 0.22]:
		k.bx(WOOD, x - 0.022, 0.0, 0.16, x + 0.022, 0.44, 0.205, 0.005, "t")
		k.bx(WOOD, x - 0.022, 0.0, -0.225, x + 0.022, 1.12, -0.18, 0.005)
	k.bx(WOOD, -0.25, 0.44, -0.23, 0.25, 0.475, 0.225, 0.008)
	for y: float in [0.62, 0.80, 0.98]:
		k.bx(WOOD, -0.20, y, -0.213, 0.20, y + 0.085, -0.192, 0.004)
	k.put(Parts.cushion(k, "wo.#5a564b", 0.40, 0.38, 0.06, "wo.#464238"), Transform3D(Basis.IDENTITY, Vector3(0, 0.476, 0.0)))
	var rows: Array = []
	for i in 9:      # (over the top rail, down behind and before)
		var t := i / 8.0 * 2.0 - 1.0
		var row := PackedVector3Array()
		for u in 15:
			var a := u / 14.0 * 2.0 - 1.0
			row.append(Vector3(a * (0.25 + 0.02 * absf(t)), 1.135 - 0.62 * absf(t) * (1.0 if t > 0.0 else 0.7) - 0.02 * a * a, -0.203 + signf(t) * minf(absf(t) * 0.35, 0.030) + 0.008 * sin(a * 11.0) * absf(t)))
		rows.append(row)
	k.sheet("wo.#3b3f4c", rows, false, 1.0, true)
	k.sol_box(-0.25, 0, -0.23, 0.25, 1.1, 0.23)


## under the west windows: sheets on their lines, two tables to fold on, and a day's washing in baskets
static func _airing(z: Node3D, k: Cd) -> void:
	for q: Array in [[-58.3, -20.6, -14.6], [-56.6, -10.6, -4.4], [-58.3, -10.6, -4.4], [-54.9, -20.6, -14.6]]:
		var x: float = q[0]
		var a: float = q[1]
		var b: float = q[2]
		var y := 2.82
		var rope := PackedVector3Array()
		for j in 9:
			var t := j / 8.0
			rope.append(Vector3(x, y + 0.10 - 0.10 * 4.0 * t * (1.0 - t), lerpf(a - 0.3, b + 0.3, t)))
		k.tube("rope", rope, 0.006, 5)
		for e: float in [a - 0.3, b + 0.3]:
			k.tube("iron", PackedVector3Array([Vector3(x, y + 0.10, e), Vector3(x, 4.4, e)]), 0.006, 5)
		for i in 2:
			var c0 := lerpf(a, b, i * 0.5) + 0.06
			var c1 := lerpf(a, b, (i + 1) * 0.5) - 0.06
			var rows: Array = []
			for v in 9:
				var t := v / 8.0
				var row := PackedVector3Array()
				for u in 31:
					var s := u / 30.0
					var zz := lerpf(c0, c1, s)
					var g := (zz - a + 0.3) / (b - a + 0.6)
					var sag := y + 0.10 - 0.40 * g * (1.0 - g) - 0.006
					row.append(Vector3(x + 0.045 * sin(s * 19.0 + i * 2.0 + x) * t + 0.02 * sin(s * 43.0) * t * t, lerpf(sag, 0.62, t), zz + 0.03 * sin(s * 5.0 + 1.0) * t))
				rows.append(row)
			k.sheet("linen", rows, false, 1.0, true)
	for q: Array in [[-56.6, -17.6], [-54.6, -7.4]]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(q[0], 0, q[1])))
		k.bx(WHITE, -1.5, 0.78, -0.50, 1.5, 0.82, 0.50, 0.010)
		for x: float in [-1.3, 1.3]:
			for s: float in [-0.38, 0.38]:
				k.bx(WHITE, x - 0.035, 0.0, s - 0.035, x + 0.035, 0.78, s + 0.035, 0.006, "t")
		k.sol_box(-1.5, 0, -0.5, 1.5, 0.82, 0.5)
		for j in 3:
			k.put(_fold(k, (j + 2) % 6), Transform3D(Basis(Vector3.UP, 0.1 * j), Vector3(-1.1 + 0.52 * j, 0.821, 0.12)))
		k.pop()
	for q: Array in [[-59.0, -12.6, 0.30], [-58.2, -12.0, 0.26], [-59.1, -11.8, 0.24], [-53.4, -4.2, 0.28]]:
		k.put(Shed.basket(k, "linen", q[2]), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0], 0.0, q[1])))
	z.thing({"id": "under.linen.lines", "p": Vector3(-56.8, 1.7, -8.0), "kind": "look", "reach": 4.0})


## at the other end: a screw press as tall as a man, for table cloths, and shelves of blankets along the wall
static func _screw(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-31.6, 0, -12.5)))
	k.bx(DARK, -1.0, 0.0, -0.42, 1.0, 0.34, 0.42, 0.02, "b")
	k.bx(DARK, -0.86, 0.34, -0.36, 0.86, 0.46, 0.36, 0.014)
	for x: float in [-0.86, 0.86]:
		k.bx(DARK, x - 0.09, 0.30, -0.10, x + 0.09, 2.34, 0.10, 0.012, "b")
	k.bx(DARK, -1.06, 2.10, -0.13, 1.06, 2.36, 0.13, 0.02)
	k.lathe_at(WOOD, v2(0, 0), PackedVector2Array([v2(0.0, 1.10), v2(0.10, 1.10), v2(0.10, 1.24), v2(0.062, 1.26), v2(0.062, 2.62), v2(0.0, 2.64)]), 16)
	for j in 26:      # (its thread)
		k.lathe_at(WOOD, v2(0, 0), PackedVector2Array([v2(0.060, 1.27 + 0.050 * j), v2(0.080, 1.295 + 0.050 * j), v2(0.060, 1.32 + 0.050 * j)]), 14)
	k.tube(WOOD, PackedVector3Array([Vector3(-0.66, 1.17, -0.06), Vector3(0.66, 1.17, 0.06)]), 0.030, 9, true)
	k.bx(DARK, -0.74, 1.00, -0.34, 0.74, 1.10, 0.34, 0.014)
	for i in 9:
		k.bx("linen", -0.62 + 0.01 * (i % 3), 0.462 + 0.0595 * i, -0.28, 0.62 - 0.012 * (i % 2), 0.518 + 0.0595 * i, 0.28, 0.018)
	k.sol_box(-1.06, 0, -0.42, 1.06, 2.4, 0.42)
	k.pop()
	z.thing({"id": "under.linen.press", "p": Vector3(-31.6, 1.2, -12.5), "kind": "use"})
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for j in 3:      # blankets
		for s: float in [-1.0, 1.0]:
			var c := v2(-27.36, -12.5 + s * (4.2 + 1.65 * j))
			k.put("press_165", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x, 0, c.y)))
			for i in LEVELS.size():
				for q in 3:
					k.put(_blanket(k, rng.randi() % 3), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x - 0.01, LEVELS[i] + 0.001, c.y + (q - 1) * 0.5)))
	for j in 7:      # and lavender, hung to dry against the moth
		var x := -33.0
		var zz := -20.6 + 2.6 * j
		if absf(zz + 12.5) < 1.6:
			continue
		k.push(Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(x - 0.2, 2.65, zz)))
		k.tube("rope", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.75, 0)]), 0.003, 4)
		for i in 12:
			var a := TAU * i / 12.0
			k.tube("cu.#6f7058", PackedVector3Array([Vector3(cos(a) * 0.012, 0.02, sin(a) * 0.012), Vector3(cos(a) * 0.035, -0.20, sin(a) * 0.035), Vector3(cos(a) * 0.055, -0.36, sin(a) * 0.055)]), 0.003, 4)
			k.ball("wo.#4b4760", Vector3(cos(a) * 0.056, -0.39, sin(a) * 0.056), 0.011, 6, 2.6)
		k.pop()


static func _blanket(k: Cd, j: int) -> String:
	var nm := "blanketfold_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 22.0)
	var y := 0.0
	for i in 4:
		var t := 0.075 + 0.008 * ((i + j) % 2)
		p.bx(["wo.#6b604c", "wo.#4c4a44", "wo.#7f7660"][(i + j) % 3], -0.215, y + 0.001, -0.20, 0.215, y + t, 0.20, 0.026)
		y += t
	return nm


# ------------------------------------------------------------------ the lamp room
const C := Vector2(-40.0, -42.9)          # the flame
const FAR := 3.98                         # from it to the first bank's front
const STEP := 0.36
const TIERS := 9
const HALF := 3.36                        # half a bank's length: it stands between two columns
const GATE := 0.72                        # half of the two ways in


static func _lamps(z: Node3D) -> void:
	var k: Cd = z.k
	Old.room(z, "under.lamps", {"xs": [-60.0, -52.0, -44.0, -36.0, -32.0, -25.5, -20.6], "zs": [-54.8, -46.9, -38.9, -31.0], "y": 3.0, "rise": 1.55, "wall": {"old": 2.3, "e": 0.55, "reach": 6.0}, "vault": {"key": "brk", "rib": "brk"},
		"more": {
			0: [{"x": -29.0 + 40.3, "y": 1.366, "w": 1.8, "h": 2.5, "head": "flat", "orders": [[0.22, -0.07, "old.d"]], "rev": "old.d", "sill": "", "deep": 0.5, "open": true, "door": true}],
			1: [Old.lamp(-5.0).merged({"x": -5.0})],
			2: [Old.lamp(-9.0).merged({"x": -9.0})],
			3: [Old.lamp(4.0).merged({"x": 4.0})]}})
	z.bounce(Vector3(-40.3, 2.8, -42.9), Vector3(39.8, 6.4, 24.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.6})
	z.probe(Vector3(-40.0, 2.7, -42.9), Vector3(14.0, 6.0, 14.0), {"box": true, "interior": true, "off": Vector3(0, 0.6, 0)})
	Sets.flight(z, Vector3(-29.0, 1.366, -54.8), v2(0, 1), 1.8, 1.366, 2.341, {"key": "old.d", "open": true, "rail": "iron"})
	# the four banks
	for e in 4:
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3(C.x, 0, C.y))      # (+z of its frame leads away from the flame: 0 south, 1 east, 2 north, 3 west)
		k.push(fr)
		for s: Array in ([[-HALF, -GATE], [GATE, HALF]] if e < 2 else [[-HALF, HALF]]):
			_bank(k, s[0], s[1])
		k.pop()
	# the thousand less one, in a drawing of their own: they are not here at night
	var c := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 999
	for p: Vector3 in places():
		if p.distance_to(GAP) > 0.05:
			c.put(_lamp(c, rng.randi() % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p + Vector3(rng.randf_range(-0.012, 0.012), 0, rng.randf_range(-0.012, 0.012))))
	var all: Node3D = z.mover("Thousand", c, Transform3D.IDENTITY)
	all.remove_meta("moves")
	# the thousandth has its place in the second row, and it is kept clean. Whoever finds the lamp can put it there
	k.lathe_at("wal", v2(GAP.x, GAP.z), PackedVector2Array([v2(0.066, GAP.y), v2(0.0, GAP.y)]), 24)
	var one := Cd.new()
	one.put(_lamp(one, 0), Transform3D.IDENTITY)
	var last: Node3D = z.mover("Lamp417", one, Transform3D(Basis.IDENTITY, GAP))
	last.visible = false
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		all.visible = float(z.host.daylight["dark"]) < 0.5
		last.visible = bool(z.host.flags.get("lamp:home", false)))
	# the flame
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(C.x, 0, C.y)))
	k.taper("old.d", Cd.rect2(-0.40, -0.40, 0.40, 0.40), 0.0, Cd.rect2(-0.30, -0.30, 0.30, 0.30), 0.86, {"top": true})
	k.sol_box(-0.4, 0, -0.4, 0.4, 1.1, 0.4)
	k.lathe("bron", PackedVector2Array([v2(0.0, 0.86), v2(0.17, 0.86), v2(0.18, 0.88), v2(0.10, 0.93), v2(0.11, 0.97), v2(0.26, 1.03), v2(0.31, 1.10), v2(0.32, 1.115), v2(0.295, 1.115), v2(0.24, 1.06), v2(0.0, 1.02)]), 36)
	k.lathe("lq.#120c08", PackedVector2Array([v2(0.275, 1.085), v2(0.0, 1.085)]), 30)
	k.pop()
	var f := Cd.new()
	f.lathe("g.flame", PackedVector2Array([v2(0.0, -0.01), v2(0.030, 0.012), v2(0.041, 0.055), v2(0.036, 0.115), v2(0.021, 0.185), v2(0.009, 0.250), v2(0.0, 0.300)]), 14)
	var flame: Node3D = z.mover("Flame", f, Transform3D(Basis.IDENTITY, Vector3(C.x, 1.09, C.y)))
	var clock := [0.0]
	z.tick(func(dt: float) -> void:
		clock[0] = float(clock[0]) + dt
		var t: float = clock[0]
		var s := 1.0 + 0.07 * sin(t * 7.3) + 0.05 * sin(t * 12.7 + 1.0)
		flame.basis = Basis(Vector3(0, 0, 1), 0.05 * sin(t * 2.9) + 0.03 * sin(t * 6.1)) * Basis(Vector3.RIGHT, 0.05 * sin(t * 2.3 + 2.0)) * Basis.IDENTITY.scaled(Vector3(2.0 - s, s, 2.0 - s)))
	z.omni(Vector3(C.x, 1.34, C.y), Color(1.0, 0.74, 0.44), 4.6, 15.0, {"shadow": true, "spec": 1.6, "fog": 1.2, "flick": 0.12, "size": 0.05, "gi": 1.2})
	z.thing({"id": "under.lamps.flame", "p": Vector3(C.x, 1.2, C.y), "kind": "look", "reach": 4.0})
	z.thing({"id": "under.lamps.thousand", "p": Vector3(C.x, 1.6, C.y - FAR - 1.2), "kind": "look", "reach": 7.0})
	z.thing({"id": "under.lamps.one", "p": Vector3(C.x - FAR - 0.2, 0.55, C.y + 1.0), "kind": "take"})
	_trimming(z, k)
	_oil(z, k)


## where they stand: a thousand places, on nine steps round the flame, a hand's breadth apart. (There would be room for eight more: the top rows stand a little wider for it.)
## GAP is one of them
const GAP := Vector3(-39.8958, 0.722, -47.42)
static func places() -> Array:
	var runs: Array = []
	var n := 0
	for i in TIERS:
		for e in 4:
			for s: Array in ([[-HALF, -GATE], [GATE, HALF]] if e < 2 else [[-HALF, HALF]]):
				var a: float = float(s[0]) + 0.13
				var b: float = float(s[1]) - 0.13
				var m := int((b - a) / 0.205) + 1
				runs.append([e, i, a, b, m])
				n += m
	for j in n - 1000:
		runs[runs.size() - 1 - j % runs.size()][4] -= 1
	var out: Array = []
	for q: Array in runs:
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 * float(q[0])), Vector3(C.x, 0, C.y))
		for j in int(q[4]):
			out.append(fr * Vector3(lerpf(q[2], q[3], float(j) / (int(q[4]) - 1)), STEP * (int(q[1]) + 1) + 0.002, FAR + STEP * (int(q[1]) + 0.5)))
	return out


## a bank of steps for lamps from a to b along x; it rises away from the flame, which is towards -z
static func _bank(k: Cd, a: float, b: float) -> void:
	for i in TIERS:
		var y0 := STEP * i
		var y1 := STEP * (i + 1)
		var z0 := FAR + STEP * i
		k.quad(DARK, Vector3(a, y0, z0), Vector3(b, y0, z0), Vector3(b, y1, z0), Vector3(a, y1, z0), Vector3(0, 0, -1))
		k.quad(DARK, Vector3(a, y1, z0), Vector3(b, y1, z0), Vector3(b, y1, z0 + STEP), Vector3(a, y1, z0 + STEP), Vector3.UP)
		k.bx(DARK, a, y1 - 0.035, z0 - 0.018, b, y1 + 0.004, z0 + 0.004, 0.004, "s")
		for s: Array in [[a, -1.0], [b, 1.0]]:
			k.quad("smok.w", Vector3(s[0], y0, z0), Vector3(s[0], y0, FAR + STEP * TIERS), Vector3(s[0], y1, FAR + STEP * TIERS), Vector3(s[0], y1, z0), Vector3(s[1], 0, 0))
	var back := FAR + STEP * TIERS
	var top := STEP * TIERS
	k.quad(DARK, Vector3(a, 0, back), Vector3(b, 0, back), Vector3(b, top, back), Vector3(a, top, back), Vector3(0, 0, 1))
	for j in int((b - a) / 0.62) + 1:      # (its back: battens, and what one puts lamps out with, and what one lights them with)
		var x := a + 0.05 + (b - a - 0.1) * j / float(int((b - a) / 0.62))
		k.bx(DARK, x - 0.05, 0.0, back - 0.004, x + 0.05, top, back + 0.022, 0.004, "n")
	k.bx(DARK, a, top - 0.06, back - 0.02, b, top + 0.004, back + 0.05, 0.006)
	for i in 3:
		var y0 := STEP * 3 * i
		k.sol_box(a, 0.0, FAR + STEP * 3 * i, b, STEP * 3 * (i + 1), back)


## one of the thousand: a foot of brass, a belly of smoked glass, a neck; three makes
static func _lamp(k: Cd, j: int) -> String:
	var nm := "darklamp_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	k.shadeless(nm)
	p.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.054, 0.0), v2(0.056, 0.006), v2(0.026, 0.018), v2(0.024, 0.034), v2(0.034, 0.042)]), 10)
	var g: Array = [
		[v2(0.034, 0.042), v2(0.066, 0.075), v2(0.076, 0.115), v2(0.062, 0.158), v2(0.036, 0.190), v2(0.030, 0.225), v2(0.036, 0.262), v2(0.030, 0.262), v2(0.0, 0.250)],
		[v2(0.034, 0.042), v2(0.060, 0.062), v2(0.070, 0.092), v2(0.056, 0.128), v2(0.034, 0.150), v2(0.031, 0.210), v2(0.031, 0.285), v2(0.026, 0.285), v2(0.0, 0.275)],
		[v2(0.034, 0.042), v2(0.052, 0.070), v2(0.066, 0.125), v2(0.066, 0.170), v2(0.046, 0.205), v2(0.034, 0.215), v2(0.038, 0.238), v2(0.032, 0.238), v2(0.0, 0.226)]][j]
	p.lathe("smoky", PackedVector2Array(g), 12)
	return nm


## to the east: two long benches where they are filled and trimmed, a rack of poles, a drum of wick
static func _trimming(z: Node3D, k: Cd) -> void:
	for q: Array in [[-24.0, -38.0], [-24.0, -46.0]]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(q[0], 0, q[1])))
		k.bx(WOOD, -2.4, 0.80, -0.42, 2.4, 0.85, 0.42, 0.010)
		k.bx("tin", -2.38, 0.850, -0.40, 2.38, 0.854, 0.40, 0.0, "b")
		for x: float in [-2.2, 0.0, 2.2]:
			k.bx(WOOD, x - 0.04, 0.0, -0.36, x + 0.04, 0.80, 0.36, 0.008, "t")
		k.sol_box(-2.4, 0, -0.42, 2.4, 0.86, 0.42)
		for j in 7:
			k.put(_lamp(k, j % 3), Transform3D(Basis(Vector3.UP, j), Vector3(-2.1 + 0.26 * j, 0.855, 0.20)))
		for j in 3:
			k.lathe_at("tin", v2(0.35 + 0.42 * j, 0.10), PackedVector2Array([v2(0.0, 0.855), v2(0.085, 0.855), v2(0.09, 0.86), v2(0.09, 1.02), v2(0.03, 1.09), v2(0.03, 1.13), v2(0.024, 1.13), v2(0.0, 1.10)]), 16)
			k.tube("tin", PackedVector3Array([Vector3(0.43 + 0.42 * j, 0.90, 0.10), Vector3(0.52 + 0.42 * j, 1.06, 0.10), Vector3(0.55 + 0.42 * j, 1.13, 0.10)]), 0.009, 7, true)
		k.lathe_at("rope", v2(1.95, -0.05), PackedVector2Array([v2(0.0, 0.856), v2(0.13, 0.856), v2(0.145, 0.88), v2(0.145, 0.97), v2(0.13, 0.99), v2(0.0, 0.99)]), 20)      # wick, by the drum
		for j in 2:
			k.put(Craft.shears(k, 0.18, "iron"), Transform3D(Basis(Vector3.UP, 0.5 + 1.9 * j), Vector3(-0.30 - 0.62 * j, 0.855, -0.20 + 0.05 * j)))
		k.pop()
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(float(q[0]) - 0.1, 0.856, float(q[1]))))
		z.omni(Vector3(float(q[0]) - 0.1, 1.52, float(q[1])), Old.WARM, 1.7, 9.0, {"nogi": true, "spec": 0.5, "fog": 0.6, "flick": 0.2, "size": 0.02})
	for j in 9:      # the lighters' poles: a hook, a snuffer, and a wick at the end
		var zz := -51.6 + 0.24 * j
		k.tube(WOOD, PackedVector3Array([Vector3(-21.6, 0.0, zz), Vector3(-20.85, 2.9, zz)]), 0.012, 7)
		k.tube("bron", PackedVector3Array([Vector3(-20.85, 2.9, zz), Vector3(-20.80, 3.08, zz)]), 0.007, 6, true)
		k.tube("wick", PackedVector3Array([Vector3(-20.80, 3.08, zz), Vector3(-20.785, 3.13, zz)]), 0.0055, 6, true)
		k.tube("bron", PackedVector3Array([Vector3(-20.853, 2.90, zz), Vector3(-20.855, 2.96, zz - 0.045), Vector3(-20.845, 3.00, zz - 0.080), Vector3(-20.850, 2.965, zz - 0.105), Vector3(-20.858, 2.935, zz - 0.088)]), 0.0045, 6, true)      # the hook
		k.tube("bron", PackedVector3Array([Vector3(-20.853, 2.90, zz), Vector3(-20.840, 2.985, zz + 0.055)]), 0.0045, 6)
		k.push(Transform3D(Basis(Vector3(0, 0, 1), -0.25), Vector3(-20.838, 2.985, zz + 0.056)))      # the snuffer: a small bell
		k.lathe("bron", PackedVector2Array([v2(0.026, -0.030), v2(0.020, 0.010), v2(0.008, 0.030), v2(0.0, 0.034)]), 12)
		k.lathe("bron", PackedVector2Array([v2(0.0, 0.026), v2(0.017, 0.004), v2(0.0235, -0.030), v2(0.026, -0.030)]), 12)
		k.pop()
	k.bx(DARK, -20.95, 2.30, -52.0, -20.66, 2.36, -49.3, 0.006)
	z.thing({"id": "under.lamps.bench", "p": Vector3(-24.2, 0.95, -38.0), "kind": "use"})
	# the book of what goes out, and with whom: open on the far bench, at an old page
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10), Vector3(-24.16, 0.856, -45.05)))
	(load("res://citadel/cd_z_seals.gd") as GDScript).call("_book", k, 0.21, 0.30, 0.040)
	k.pop()
	z.thing({"id": "under.lamps.book", "p": Vector3(-24.16, 0.92, -45.05), "kind": "read", "reach": 2.2})
	z.thing({"id": "under.lamps.poles", "p": Vector3(-21.2, 1.4, -50.6), "kind": "take"})


## to the west: what they burn. Three racks of casks lying on their sides, a tap in each
static func _oil(z: Node3D, k: Cd) -> void:
	var nm := Way.barrel(k, 1.02)
	for r in 3:
		var zz := -51.2 + 6.4 * r
		for i in 2:
			for j in 4:
				var x := -58.6 + 0.92 * j + (0.46 if i == 1 else 0.0)
				if i == 1 and j == 3:
					continue
				k.put(nm, Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, j * 1.3), Vector3(x, 0.62 + 0.76 * i, zz - 0.51)))
				k.tube("bron", PackedVector3Array([Vector3(x, 0.36 + 0.76 * i, zz + 0.50), Vector3(x, 0.35 + 0.76 * i, zz + 0.60), Vector3(x, 0.29 + 0.76 * i, zz + 0.605)]), 0.012, 7, true)
		for s: float in [-0.34, 0.34]:
			k.bx(DARK, -59.2, 0.0, zz + s - 0.05, -55.4, 0.24, zz + s + 0.05, 0.01, "b")
		k.sol_box(-59.2, 0, zz - 0.55, -55.4, 1.75, zz + 0.55)
	for j in 6:
		k.put(Parts.jar(k, 0.62, "terrw", "terrw"), Transform3D(Basis(Vector3.UP, j), Vector3(-53.6 + 0.55 * (j % 3), 0.0, -53.9 + 0.6 * int(j / 3))))
		k.sol_box(-53.8 + 0.55 * (j % 3), 0, -54.1 + 0.6 * int(j / 3), -53.4 + 0.55 * (j % 3), 0.6, -53.7 + 0.6 * int(j / 3))
	k.put(Way.barrel(k, 0.52), Transform3D(Basis.IDENTITY, Vector3(-54.72, 0.0, -47.35)))      # and the one that does not smoke
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(-54.72, 0.522, -47.35)))
	Parts.over_round(k, "mu.#b9ab8e", 0.66, 0.172)
	k.pop()
	k.sol_cyl(Vector3(-54.72, 0, -47.35), 0.20, 0.52)
	k.put(_lantern(k), Transform3D(Basis.IDENTITY, Vector3(-55.0, 2.72, -44.8)))      # (glass all round: nobody brings a bare flame in here)
	k.tube("iron", PackedVector3Array([Vector3(-55.0, 2.72, -44.8), Vector3(-55.0, 4.6, -44.8)]), 0.005, 5)
	z.omni(Vector3(-55.0, 2.45, -44.8), Old.WARM, 2.0, 10.0, {"nogi": true, "spec": 0.4, "fog": 0.5, "size": 0.05})
	z.thing({"id": "under.lamps.oil", "p": Vector3(-57.2, 1.0, -44.6), "kind": "look", "reach": 3.0})
