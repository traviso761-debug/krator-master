extends RefCounted
## THE GRAND BATH (2026-12-24). Seven rooms, one idea each: towels like banners; the inside of a shell; a dome of glass stars whose light goes round the walls as
## the day does, and tells the hour there; a pool under a wave that never comes down; paper walls with the shadows of leaves; a pool that has itself for a floor;
## and the two beasts that heat it all. Everybody in the citadel comes here by turns, and all robes hang on pegs of one height.
## Axes: the zone's own (172, 0, 120): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const WARM := Color(1.0, 0.76, 0.48)
const PALE := Color(1.0, 0.88, 0.70)
const DAY := Color(1.0, 0.97, 0.90)
const FIRE := Color(1.0, 0.46, 0.14)
const FAR_BIT := 18                      # (the Sunless Sea's layer: what is seen in the cold pool. The two are never seen together)
const LEVEL := 0.16                      # the cold pool's water
const HOT := Vector2(7.0, 0.2)           # the hot room's middle ...
const SPRING := 7.0                      # ... where its dome begins, how wide it is and how high
const DR := 7.6
const DH := 6.8
const BATHER := 1.117                    # how far down from the crown the Bathers' Star sits (due north): on the longest day it lies at noon on the navel
const MARBLE := {"orders": [[0.08, -0.05, "cal"], [0.24, 0.05, "mb.cr"], [0.06, 0.05, "cal"]], "rev": "cal", "sill": "cal"}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_dress(z)
	_rest(z)
	_warm(z)
	_cold(z)
	_hot(z)
	_pool(z)
	_fire(z)
	z.bounce(Vector3(-21.0, 9.4, -6.6), Vector3(15.4, 20.0, 30.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-7.4, 3.2, -7.0), Vector3(11.6, 7.2, 29.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(7.4, 7.2, -6.8), Vector3(18.4, 15.2, 31.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-1.4, -0.4, -8.2), Vector3(16.8, 15.0, 16.8)), "exp": 1.2, "fog": 16.0}, {"box": AABB(Vector3(-12.8, -0.4, -7.0), Vector3(10.6, 6.6, 14.4)), "exp": 1.2, "fog": 9.0}])
	z.set_meta("start", [Vector3(-26.6, 0.05, 0.4), -90.0])


# ------------------------------------------------------------------ the undressing hall
static func _dress(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "bath.dress", {
		"floor": {"key": "cal", "border": [[0.42, "mb.cr"], [0.05, "brass"], [0.16, "cal"], [0.05, "mb.cr"]]},
		"bands": [[0.0, 0.16, "mb.cr"], [0.16, 3.0, "cal"], [3.0, 3.08, "gilt"], [3.08, 99.0, "pt.wh"]],
		"door": {"g": MARBLE},
		"wall": [{"what": "blind", "w": 2.5, "h": 7.3, "y": 3.7, "head": "persian", "n": 14, "gap": 0.72, "orders": [], "rev": "ta.wh", "deep": 0.30, "fill": "pt.wh", "fill_d": 0.29, "sill": "cal"}],
		"corn": {"steps": ["pt.wh", "pt.cr", "pt.wh"], "n": 3, "dx": 0.16, "dy": 0.16},
		"ceil": {"k": "dome", "r": 5.3, "soffit": "pt.wh", "ring": ["st.wh", "gz.cr"], "tiers": 3, "hi": 0.36, "out": 0.24, "drum": 1.7, "dkey": "ta.wh", "glass": "gl.frost", "panes": 16, "keys": ["ta.wh", "ta.cr"], "gores": 24, "h": 3.0, "rib": "gilt", "rw": 0.03, "eye": "gilt", "eye_r": 0.5}})
	# the day comes in by the drum over the towels; by the time it is down here it is rose
	z.area(Vector3(-21, 14.0, 0.2), Vector3(0, -1, 0), 9.5, 9.5, DAY, 0.34, 11.0, {"role": "day", "gi": 1.0, "fog": 0.6, "spec": 0.2})
	z.area(Vector3(-21, 6.6, 0.2), Vector3(0, -1, 0), 11.0, 12.0, Color(1.0, 0.62, 0.52), 0.10, 9.0, {"role": "day", "gi": 0.5, "fog": 0.6, "spec": 0.3})
	for w: Dictionary in r["walls"]:      # the arches over the clothes: one stone white, one crimson
		if w.is_empty():
			continue
		k.push(w["fr"])
		for op: Dictionary in w["ops"]:
			if str(op.get("what", "")) == "blind":
				k.voussoirs(["ta.cr", "ta.wh"], Cd.moved(Cd.outline("persian", 2.5, 7.3, 14), v2(op["s"], 3.7)), 0.44, 3.7 + 4.1, 0.05, 0.36, 0.28)
				for e: float in [-1.0, 1.0]:
					k.bx("cal", float(op["s"]) + e * 1.47 - 0.24, 3.7 + 3.90, 0.0, float(op["s"]) + e * 1.47 + 0.24, 3.7 + 4.10, 0.09, 0.012)
		k.pop()
	_towels(z, r)
	_rolls(z, r)
	_gallery(z, r)
	_pegs(z, r)
	_font(z)
	# the keeper of the pegs, and what he keeps
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-26.9, 0, -4.3)))
	k.sb("plank", -1.1, 0.0, -0.32, 1.1, 0.96, 0.32, 0.01)
	k.bx("cal", -1.16, 0.96, -0.38, 1.16, 1.01, 0.38, 0.012)
	for j in 6:
		k.bx("lq.cr", -1.0 + 0.345 * j, 0.14, 0.32, -0.725 + 0.345 * j, 0.82, 0.332, 0.004)
	k.put(Parts.dish(k, "soup", 0.17, "copr"), Transform3D(Basis.IDENTITY, Vector3(-0.7, 1.01, 0.1)))
	for j in 9:      # the counters one gets for one's clothes: bone, with a hole to wear them round the neck
		k.lathe_at("cal", v2(0.25 + 0.075 * (j % 3), -0.08 + 0.08 * (j / 3)), PackedVector2Array([v2(0.026, 1.01), v2(0.026, 1.022), v2(0.0, 1.022)]), 10)
	k.pop()
	k.sol_box(-27.4, 0.0, -5.5, -26.4, 1.0, -3.1)
	Sets.on(z, r, 3, func(_L: float) -> void:      # his board: sixty pegs, a counter on each that nobody has
		k.bx("plank", 2.6, 1.35, 0.0, 6.3, 2.85, 0.05, 0.01)
		k.mould("gilt", Cd.moved(Cd.outline("flat", 3.56, 1.36), v2(4.45, 1.42)), Cd.prof_flat(0.0, 0.05, 0.075, 0.01), true)
		for i in 12:
			for j in 5:
				var p := Vector3(2.88 + 0.285 * i, 1.58 + 0.255 * j, 0.05)
				k.tube("brass", PackedVector3Array([p, p + Vector3(0, 0.012, 0.055)]), 0.007, 6, true)
				if (i * 7 + j * 5) % 11 > 3:
					k.lathe_z("cal" if (i + j) % 7 else "mb.cr", p + Vector3(0, -0.042, 0.018), 0.034, 0.008, 12))
	_flies(z, r)
	for q: Array in [[-3.43, -3.4], [3.43, -3.4], [3.43, 3.0], [-3.43, 3.0]]:
		Sets.hung(z, r, "star", q[0], q[1], 12.6, 7.7, 0.95, 8.0, {"r": 0.30, "role": {"role": "eve", "by": 0.15}, "glow": "g.oil"})
	# where one sits to be dry and talk: two long sofas in the hall's stripes, back to back along the litter's way, and trees in pots to smell of something
	for q: Array in [[-18.2, 3.5, 0.0], [-23.6, 3.5, 0.0]]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, q[1])))
		k.sb("cal", -1.9, 0.0, -0.72, 1.9, 0.34, 0.72, 0.014)
		k.bx("mb.cr", -1.93, 0.0, -0.75, 1.93, 0.10, 0.75, 0.0, "b")
		for s: float in [-1.0, 1.0]:
			for j in 3:
				k.put(Parts.cushion(k, ["vt.cr", "vt.wh", "vt.cr"][j], 1.2, 0.60, 0.15, "vt.wh" if j != 1 else "vt.cr"), Transform3D(Basis.IDENTITY, Vector3(-1.24 + 1.24 * j, 0.34, s * 0.38)))
				k.put(Parts.bolster(k, ["sk.wh", "sk.cr", "sk.wh"][j], 0.12, 1.0, "sk.cr"), Transform3D(Basis.IDENTITY, Vector3(-1.24 + 1.24 * j, 0.61, s * 0.10)))
		k.pop()
	for q: Array in [[-27.2, -2.0], [-14.9, -2.05], [-27.2, 1.9], [-14.8, 1.95]]:
		Sets.pot(z, r, "treelily", float(q[0]) + 21.0, float(q[1]) - 0.2, 0.55, "gz.cr", "gilt", 1.2)
	_clogs(z)
	z.probe(Vector3(-21, 3.4, 0.2), Vector3(14.0, 13.0, 15.6), {"interior": true, "box": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "bath.towels", "p": Vector3(-21, 7.6, 0.2), "kind": "look", "reach": 9.0})
	z.thing({"id": "bath.rolls", "p": Vector3(-17.4, 1.4, -7.3), "kind": "take"})
	z.thing({"id": "bath.board", "p": Vector3(-27.6, 2.1, -4.3), "kind": "read"})


## thirty pairs of them by the door, for whoever goes on into the wet
static func _clogs(z: Node3D) -> void:
	var k: Cd = z.k
	var p := k.piece("bath_clog", 30.0)
	for s: float in [-0.075, 0.075]:
		p.bx("plank", s - 0.045, 0.045, -0.12, s + 0.045, 0.065, 0.12, 0.006)
		p.bx("plank", s - 0.045, 0.0, -0.08, s + 0.045, 0.045, -0.055, 0.0)
		p.bx("plank", s - 0.045, 0.0, 0.045, s + 0.045, 0.045, 0.07, 0.0)
		var band := PackedVector3Array()
		for j in 7:
			var a := PI * j / 6.0
			band.append(Vector3(s + cos(a) * 0.045, 0.062 + sin(a) * 0.048, -0.05))
		p.tube("lq.cr", band, 0.010, 5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 3:
		for j in 10:
			if rng.randf() < 0.12:
				continue
			k.put("bath_clog", Transform3D(Basis(Vector3.UP, -PI * 0.5 + rng.randf_range(-0.2, 0.2)), Vector3(-14.55 - 0.32 * i, 0.0, -4.9 + 0.29 * j)))


## one towel, 0.95 by 1.75, from two pegs of its line: v picks its stripes, and how it hangs
static func _towel(k: Cd, v: int) -> String:
	var nm := "bath_towel_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var s := v * 1.7
	Parts.cloth(p, "tow.%d" % (v % 5), 0.95, 1.75, 12, 14, func(u: float, w: float) -> Vector3:
		var q := u - 0.5
		var sag := 0.07 * (1.0 - 4.0 * q * q) * (1.0 - 0.6 * w)
		return Vector3(q * (0.95 - 0.07 * w), -sag - 1.75 * w, 0.045 * sin(u * 11.0 + s) * (0.25 + w) + 0.05 * w * sin(u * 5.0 + s * 2.0)), true, true)
	for e: float in [-0.45, 0.45]:
		p.bx("plank", e - 0.012, -0.05, -0.014, e + 0.012, 0.045, 0.014, 0.0)
	return nm


static func _towels(z: Node3D, _r: Dictionary) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for i in 12:
		var x := _line_x(i)
		var y := _line_y(i)
		var line := PackedVector3Array()
		for j in 15:
			var u := j / 14.0
			line.append(Vector3(x, y - 1.4 * u * (1.0 - u), -7.55 + 15.5 * u))
		k.tube("rope", line, 0.012, 5)
		for e: float in [-7.55, 7.95]:      # the pulley each line runs over
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x - 0.03, y - 0.08, e)))
			k.lathe_z("copr", Vector3.ZERO, 0.09, 0.06, 14)
			k.pop()
		for j in 12:
			var zz := -6.4 + 1.16 * j + rng.randf_range(-0.05, 0.05)
			if rng.randf() < 0.07:
				continue
			var u := (zz + 7.55) / 15.5
			k.put(_towel(k, rng.randi() % 10), Transform3D(Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.10, 0.10) + (PI if rng.randf() < 0.5 else 0.0)), Vector3(x, y - 1.4 * u * (1.0 - u), zz)))


static func _line_x(i: int) -> float:
	return -26.35 + 0.97 * i


static func _line_y(i: int) -> float:
	return 8.95 + 0.42 * cos(i * PI) + 0.22 * sin(i * 2.1)


## a wall of rolled towels, crimson on one side and white on the other: three hundred spirals
static func _rolls(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	if not k.has_part("bath_roll"):
		var p := k.piece("bath_roll", 40.0)
		for c in 2:
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			for j in 37:
				var t := j / 36.0
				var th := t * TAU * 2.6 + c * PI
				var R := 0.128 * (1.0 - 0.94 * t)
				var R1 := maxf(0.0, R - 0.128 * 0.94 / 2.6 * 0.5)
				a.append(Vector3(cos(th) * R, sin(th) * R, 0.0))
				b.append(Vector3(cos(th) * R1, sin(th) * R1, 0.0))
			p.sheet("mu.cr" if c == 0 else "mu.wh", [a, b], false, 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	Sets.on(z, r, 0, func(L: float) -> void:
		for e: float in [-1.0, 1.0]:
			var x0 := 1.42 if e > 0.0 else -L * 0.5 + 0.12
			var x1 := L * 0.5 - 0.12 if e > 0.0 else -1.42
			var n := roundi((x1 - x0) / 0.30)
			var w := (x1 - x0) / n
			k.bx("beam", x0 - 0.05, 0.36, 0.0, x1 + 0.05, 0.42, 0.40, 0.006)
			for i in n + 1:
				k.bx("plank", x0 + w * i - 0.010, 0.42, 0.02, x0 + w * i + 0.010, 3.16, 0.34, 0.0, "tb")
			for j in 10:
				k.bx("plank", x0, 0.42 + 0.30 * j - 0.010 + (0.02 if j == 0 else 0.0), 0.02, x1, 0.42 + 0.30 * j + 0.010 + (0.02 if j == 0 else 0.0), 0.345, 0.0)
			k.bx("beam", x0 - 0.07, 3.16, 0.0, x1 + 0.07, 3.24, 0.42, 0.01)
			k.sol_box(x0, 0.0, 0.0, x1, 3.2, 0.40)
			k.bx("cal", x0 - 0.05, 0.0, 0.0, x1 + 0.05, 0.36, 0.52, 0.012)      # a step to sit on, and to reach the top ones from
			for i in n:
				for j in 9:
					if rng.randf() < 0.10:
						continue
					k.put("bath_roll", Transform3D(Basis(Vector3.BACK, rng.randf() * TAU), Vector3(x0 + w * (i + 0.5), 0.42 + 0.30 * j + 0.148, 0.27 + rng.randf() * 0.05))))


## the gallery along the south wall: below it and upon it the places where one undresses
static func _gallery(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	const Y := 3.4
	const Z0 := 5.6
	var hole := Cd.rect2(-26.75, 6.86, -21.6, 8.0)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-28.0, Z0, -14.0, 8.0), [hole]):
		k.flat("plank", q, Y)
		k.flat("plank", q, Y - 0.16, false)
		k.sol_floor(q, Y, 0.16)
	k.bx("beam", -28.0, Y - 0.30, Z0 - 0.06, -14.0, Y + 0.004, Z0 + 0.10, 0.012)
	k.bx("gilt", -28.0, Y - 0.20, Z0 - 0.072, -14.0, Y - 0.17, Z0 - 0.05, 0.0)
	k.bx("beam", -26.75, Y - 0.18, 6.80, -21.6, Y + 0.004, 6.86, 0.0)
	for x: float in [-27.7, -23.7, -19.75, -14.3]:
		k.put(k.column("andes", Y - 0.30, 0.11, {"key": "lq.cr", "gold": "gilt", "base": "cal", "bell": "lq.wh", "name": "bath_post"}), Transform3D(Basis.IDENTITY, Vector3(x, 0, Z0 + 0.10)))
	Sets.flight(z, Vector3(-21.6, Y, 7.42), v2(-1, 0), 1.04, Y, 5.8, {"key": "plank", "nose": "brass", "open": true, "soffit": "plank", "rail": "brass", "sides": [1.0]})
	k.parapet("plank", "ja.wh", PackedVector3Array([Vector3(-27.96, Y, Z0 + 0.06), Vector3(-14.04, Y, Z0 + 0.06)]), 0.98, {"gold": "gilt", "bay": 1.74})
	k.parapet("plank", "ja.wh", PackedVector3Array([Vector3(-26.7, Y, 6.80), Vector3(-21.7, Y, 6.80)]), 0.98, {"gold": "gilt", "bay": 1.7})
	# the places: three below, three above
	for up in 2:
		var y := Y * up
		var zf := 5.86 if up == 0 else 6.92
		var h := 2.75 if up == 0 else 2.45
		var x0 := -21.2 if up == 0 else -20.4
		var w := (-14.02 - x0) / 3.0
		for j in 4:
			var x := x0 + w * j
			k.sb("plank", x - 0.04, y + 0.005, zf, x + 0.04, y + h, 7.99, 0.006)
			k.bx("lq.cr", x - 0.06, y + 0.005, zf - 0.07, x + 0.06, y + h + 0.10, zf + 0.03, 0.012)
			k.ball("gilt", Vector3(x, y + h + 0.17, zf - 0.02), 0.07, 12)
		k.bx("lq.cr", x0, y + h - 0.02, zf - 0.05, -14.02, y + h + 0.10, zf + 0.02, 0.01)
		k.bx("gilt", x0, y + h + 0.03, zf - 0.058, -14.02, y + h + 0.055, zf - 0.04, 0.0)
		if up == 1:
			k.bx("plank", x0, y + h + 0.0, zf, -14.02, y + h + 0.04, 7.99, 0.0)
		for j in 3:
			var x := x0 + w * (j + 0.5)
			var open := (j + up) % 3 != 1
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, y, zf)))
			k.put(Parts.drapes(k, "tow.%d" % [0, 4, 1][(j + up) % 3], w - 0.16, h - 0.06, {"tie": 0.42, "full": 1.7, "tail": ""} if open else {"full": 1.9, "tail": ""}), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
			k.pop()
			# a bench with a cushion, a glass, a peg or two
			var d := 7.98 - zf
			k.sb("plank", x - w * 0.5 + 0.05, y + 0.40, 7.98 - minf(0.55, d * 0.5), x + w * 0.5 - 0.05, y + 0.45, 7.98, 0.008)
			k.put(Parts.cushion(k, "vt.cr" if j % 2 else "vt.wh", 0.6, 0.44, 0.12), Transform3D(Basis(Vector3.UP, 0.1 * j), Vector3(x - 0.3, y + 0.45, 7.72)))
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x + 0.45, y + 1.25, 7.985)))
			k.plate("mi", Cd.outline("persian", 0.42, 0.72, 5), 0.012, {"pic": false})
			k.mould("gilt", Cd.outline("persian", 0.42, 0.72, 5), Cd.prof_rope(0.045, 0.03), true)
			k.pop()
			if up == 1 or j == 2:
				z.omni(Vector3(x, y + h - 0.45, 7.5), PALE, 0.22, 3.4, {"gi": 0.5, "fog": 0.2})
				k.put(Parts.glass_lamp(k, 0.22, 0.45, "g.oil"), Transform3D(Basis.IDENTITY, Vector3(x, y + h - 0.02, 7.5)))
	# under the stair a cupboard, with the brooms
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-22.4, 0, 6.88)))
	k.bx("plank", -0.85, 0.0, 0.0, 0.55, 2.2, 0.03, 0.006)
	k.bx("beam", -0.55, 0.06, 0.03, 0.15, 1.95, 0.05, 0.006)
	k.ball("brass", Vector3(0.06, 1.0, 0.07), 0.025, 10)
	k.pop()
	z.thing({"id": "bath.place", "p": Vector3(-20.0, 0.8, 6.8), "kind": "sit"})
	r["gallery"] = Y


## the pegs, all of one height. From the door: the kitchens', the guard's, the clerks', the court's; and at the end of them one robe on four
static func _pegs(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var kinds := [["mu.gy", "mu.br"], ["mu.oc", "mu.gy"], ["vt.bk", "sk.cr"], ["vt.br", "vt.or"], ["mu.wh", "ink"], ["mu.bk", "mu.wh"], ["da.tq", "br.gold"], ["sk.vi", "br.horn"], ["da.go", "sk.cr"], ["mu.gy", "mu.br"], ["sk.gr", "br.pang"], ["mu.oc", "mu.br"]]
	Sets.on(z, r, 1, func(L: float) -> void:
		for q: Array in [[-L * 0.5 + 0.5, -1.72], [1.72, 5.5 - 0.2]]:
			var x0: float = q[0]
			var x1: float = q[1]
			k.bx("plank", x0, 1.70, 0.0, x1, 1.86, 0.035, 0.008)
			k.bx("gilt", x0, 1.665, 0.0, x1, 1.70, 0.030, 0.0)
			k.bx("cal", x0, 0.0, 0.0, x1, 0.42, 0.42, 0.012)      # a marble step under them, with everybody's shoes
			k.sol_box(x0, 0.0, 0.0, x1, 0.42, 0.42)
			var n := roundi((x1 - x0) / 0.42)
			for j in n:
				var x := x0 + (x1 - x0) * (j + 0.5) / n
				k.tube("brass", PackedVector3Array([Vector3(x, 1.78, 0.03), Vector3(x, 1.77, 0.13), Vector3(x, 1.82, 0.16)]), 0.009, 7, true)
				if x0 > 0.0 and j >= 2 and j <= 5:      # his: it needs four
					if j == 4:
						k.put(Craft.robe(k, "br.pea", "sk.cr", 1.30), Transform3D(Basis.from_scale(Vector3(3.3, 0.96, 1.7)), Vector3(x - (x1 - x0) * 0.5 / n, 1.80, 0.20)))
						k.put(Craft.turban(k, "sk.wh", "gz.cr"), Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(x - (x1 - x0) * 0.5 / n, 1.88, 0.18)))
					continue
				if (j * 5 + roundi(x0 * 3.0)) % 7 == 3:
					continue
				var c: Array = kinds[(j + (0 if x0 < 0.0 else 5)) % kinds.size()]
				k.put(Craft.robe(k, c[0], "sk.nv" if c[1] == "ink" else c[1], 1.22 - 0.05 * (j % 3)), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.0)), Vector3(x, 1.77, 0.15)))
				k.put(Sets.boots(k, ["gy", "br", "bk", "cr", "tq", "or"][(j * 5) % 6]), Transform3D(Basis(Vector3.UP, PI + 0.2 * sin(j * 3.0)), Vector3(x, 0.42, 0.24))))
	z.thing({"id": "bath.pegs", "p": Vector3(-14.4, 1.4, 4.0), "kind": "look"})


## the lines come down to a rail by the door, as sails do: a pin for each, and which it is in pips
static func _flies(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	Sets.on(z, r, 3, func(_L: float) -> void:
		k.bx("plank", -5.32, 1.02, 0.02, -1.86, 1.14, 0.16, 0.012)
		k.bx("plank", -5.32, 0.62, 0.02, -1.86, 0.70, 0.10, 0.012)
		for j in 12:
			var x := -5.16 + 0.286 * j
			k.tube("brass", PackedVector3Array([Vector3(x, 0.86, 0.10), Vector3(x, 1.30, 0.10)]), 0.013, 8, true)
			k.ball("brass", Vector3(x, 1.32, 0.10), 0.024, 8)
			var up := 11.35 + 0.05 * j      # up the wall, round by the corner, along to its own line and down to the pulley
			k.tube("rope", PackedVector3Array([Vector3(x, 1.16, 0.135), Vector3(x, 3.0, 0.09), Vector3(x, up, 0.08), Vector3(-7.74, up, 0.08), Vector3(-7.74, up, 28.0 + _line_x(j)), Vector3(-7.74, _line_y(j) - 0.02, 28.0 + _line_x(j))]), 0.011, 5)
			for i in 3:      # what is left over, in a coil on its pin
				k.tube("rope", PackedVector3Array([Vector3(x - 0.05, 1.24, 0.125), Vector3(x - 0.085, 0.95, 0.15 + 0.01 * i), Vector3(x - 0.02, 0.70 - 0.05 * i, 0.16), Vector3(x + 0.07, 0.95, 0.15 + 0.01 * i), Vector3(x + 0.04, 1.24, 0.125)]), 0.010, 5)
			for i in j + 1:
				k.lathe_z("gilt", Vector3(x - 0.09 + 0.045 * (i % 5), 1.60 - 0.045 * (i / 5), 0.0), 0.014, 0.008, 8))
	z.thing({"id": "bath.lines", "p": Vector3(-27.6, 1.3, 3.8), "kind": "use"})


static func _font(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Vector3(-21.0, 0.0, -0.1 - 2.6)))
	k.lathe("mb.cr", PackedVector2Array([v2(1.62, 0.0), v2(1.62, 0.12), v2(1.52, 0.16)]), 48)
	k.lathe("cal", PackedVector2Array([v2(1.44, 0.16), v2(1.46, 0.40), v2(1.56, 0.47), v2(1.56, 0.55), v2(1.32, 0.55), v2(1.28, 0.50), v2(1.26, 0.20)]), 48)
	k.lathe("gilt", PackedVector2Array([v2(1.462, 0.30), v2(1.475, 0.33), v2(1.466, 0.36)]), 48)
	k.flat("wa.pool", Cd.ring(48, 1.27), 0.44)
	k.lathe("cal", PackedVector2Array([v2(0.34, 0.20), v2(0.30, 0.52), v2(0.14, 0.66), v2(0.11, 0.95), v2(0.16, 1.05), v2(0.52, 1.16), v2(0.66, 1.27), v2(0.64, 1.30), v2(0.56, 1.24), v2(0.0, 1.20)]), 40)
	k.flat("wa.pool", Cd.ring(32, 0.585), 1.255)
	k.lathe("gilt", PackedVector2Array([v2(0.05, 1.20), v2(0.045, 1.34), v2(0.09, 1.42), v2(0.0, 1.50)]), 16)
	k.pop()
	k.sol_cyl(Vector3(-21.0, 0.0, -2.7), 1.6, 0.56)
	var f := Flow.new()
	f.tulip(Vector3(-21.0, 1.50, -2.7), 0.35, 1.26, 8, 0.42)
	for j in 10:
		var a := TAU * j / 10
		f.arc(Vector3(-21.0 + cos(a) * 0.66, 1.29, -2.7 + sin(a) * 0.66), Vector3(cos(a) * 0.42, 0.0, sin(a) * 0.42), 0.44, 0.012, 0.020, 5, 8)
	f.build(z, "Font")
	z.thing({"id": "bath.font", "p": Vector3(-21.0, 1.0, -2.7), "kind": "use"})


# ------------------------------------------------------------------ the cooling room
## two walls of paper with the shadows of leaves going over them, low beds, tea: nothing else
static func _rest(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.rest")
	Rooms.floor_(z, r, {"key": "plank", "border": [[0.5, "cal"], [0.04, "beam"]]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.46, "beam"], [0.46, 4.3, "paper"], [4.3, 4.46, "beam"], [4.46, 99.0, "pt.wh"]], "door": {"g": MARBLE}}, {"only": [0, 3]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.16, "beam"], [0.16, 4.3, "pt.wh"], [4.3, 4.46, "beam"], [4.46, 99.0, "pt.wh"]], "door": {"g": {"orders": [[0.14, -0.04, "beam"]], "rev": "pt.wh", "sill": "cal"}}}, {"only": [1, 2]})
	r["top"] = r["poly"]
	Rooms.ceiling(z, r, r["poly"], 6.0, {"k": "beams", "beam": "plank", "bracket": "beam", "gold": "beam", "gap": 1.16, "w": 0.15, "h": 0.20, "board": "pt.wh"})
	for j: int in [0, 3]:
		Sets.on(z, r, j, func(L: float) -> void:
			var n := roundi(L / 1.0)
			for i in n + 1:
				var x := -L * 0.5 + L * i / n
				k.bx("beam", x - 0.032, 0.46, 0.0, x + 0.032, 4.3, 0.06, 0.006)
			for y: float in [0.46 + 0.96, 0.46 + 1.92, 0.46 + 2.88]:
				k.bx("beam", -L * 0.5, y - 0.013, 0.0, L * 0.5, y + 0.013, 0.036, 0.0)
			k.bx("beam", -L * 0.5, 0.40, 0.0, L * 0.5, 0.48, 0.10, 0.008))
	z.area(Vector3(-21, 2.4, -20.86), Vector3(0, -0.08, 1), 13.0, 3.6, Color(1.0, 0.98, 0.90), 0.42, 11.0, {"role": "day", "gi": 1.3, "fog": 0.3, "spec": 0.3})
	z.area(Vector3(-27.86, 2.4, -15), Vector3(1, -0.08, 0), 11.0, 3.6, Color(1.0, 0.98, 0.90), 0.36, 10.0, {"role": "day", "gi": 1.2, "fog": 0.3, "spec": 0.3})
	z.area(Vector3(-21, 2.4, -20.8), Vector3(0, -0.08, 1), 13.0, 3.2, Color(1.0, 0.80, 0.52), 0.12, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.2})
	# the beds: low, white, each as its sleeper left it
	var beds := [[-26.9, -18.2, 90.0], [-26.9, -15.0, 90.0], [-26.9, -11.8, 90.0], [-23.6, -19.9, 0.0], [-20.4, -19.9, 0.0], [-17.2, -19.9, 0.0]]
	for j in beds.size():
		var q: Array = beds[j]
		k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), Vector3(q[0], 0, q[1])))
		for s: float in [-0.44, 0.44]:
			k.bx("plank", -1.05, 0.12, s - 0.035, 1.05, 0.22, s + 0.035, 0.008)
			for x: float in [-0.95, 0.95]:
				k.bx("plank", x - 0.04, 0.0, s - 0.04, x + 0.04, 0.24, s + 0.04, 0.006)
		for i in 9:
			k.bx("plank", -0.98 + 0.245 * i - 0.04, 0.19, -0.42, -0.98 + 0.245 * i + 0.04, 0.215, 0.42, 0.0, "b")
		k.put(Parts.cushion(k, "mu.wh", 2.0, 0.86, 0.14, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0)))
		k.put(Parts.bolster(k, "mu.wh", 0.11, 0.7, "mu.cr"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.82, 0.45, 0)))
		k.sol_box(-1.05, 0.0, -0.46, 1.05, 0.36, 0.46)
		if j % 2 == 0:      # a towel thrown off
			Parts.cloth(k, "tow.%d" % [0, 1, 3][j / 2], 0.95, 1.3, 12, 20, func(u: float, v: float) -> Vector3:
				var over := maxf(0.0, (u - 0.5) * 1.1 - 0.12)
				return Vector3(0.75 - v * 1.05 + 0.05 * sin(u * 6.0), 0.372 - 0.85 * maxf(0.0, over - 0.02) + 0.03 * sin(v * 13.0 + u * 4.0) * sin(u * 9.0) + 0.015, (u - 0.5) * 0.92 + 0.02 * sin(v * 9.0)), true, true)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(-19.9, 0, -14.4)))
	for q: Array in [[-2.0, -2.0, 2.0, -0.55], [-2.0, 0.55, 2.0, 2.0], [-2.0, -0.55, -0.55, 0.55], [0.55, -0.55, 2.0, 0.55]]:
		k.sb("plank", q[0], 0.0, q[1], q[2], 0.26, q[3], 0.010)
		k.bx("plait", float(q[0]) + 0.05, 0.26, float(q[1]) + 0.05, float(q[2]) - 0.05, 0.292, float(q[3]) - 0.05, 0.008)
	k.bx("beam", -0.62, 0.20, -0.62, 0.62, 0.31, -0.50, 0.008)
	k.bx("beam", -0.62, 0.20, 0.50, 0.62, 0.31, 0.62, 0.008)
	k.bx("beam", -0.62, 0.20, -0.50, -0.50, 0.31, 0.50, 0.008)
	k.bx("beam", 0.50, 0.20, -0.50, 0.62, 0.31, 0.50, 0.008)
	k.flat("smok", Cd.rect2(-0.52, -0.52, 0.52, 0.52), 0.16)
	for j in 9:
		k.ball("g.ember" if j % 2 else "pt.bk", Vector3(0.10 * sin(j * 2.1), 0.18, 0.10 * cos(j * 2.9)), 0.045, 8, 0.7)
	k.tube("iron", PackedVector3Array([Vector3(0, 5.7, 0), Vector3(0, 1.10, 0)]), 0.010, 6)      # the kettle hangs from the beams on a hook in the likeness of a fish
	k.tube("plank", PackedVector3Array([Vector3(-0.24, 1.40, 0), Vector3(-0.10, 1.46, 0), Vector3(0.10, 1.44, 0), Vector3(0.20, 1.40, 0), Vector3(0.30, 1.47, 0)]), [0.012, 0.055, 0.045, 0.015, 0.045], 8, true)
	k.tube("iron", Cd.bend(PackedVector3Array([Vector3(-0.16, 0.66, 0), Vector3(-0.15, 0.95, 0), Vector3(0, 1.10, 0), Vector3(0.15, 0.95, 0), Vector3(0.16, 0.66, 0)]), 0.10, 4), 0.010, 6)
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.44), v2(0.12, 0.45), v2(0.20, 0.53), v2(0.20, 0.61), v2(0.13, 0.70), v2(0.05, 0.71), v2(0.03, 0.74), v2(0.0, 0.76)]), 20)
	k.tube("iron", PackedVector3Array([Vector3(0, 0.58, 0.17), Vector3(0, 0.64, 0.28), Vector3(0, 0.72, 0.32)]), [0.030, 0.022, 0.014], 8, true)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var R := 1.42
		k.put(Parts.cushion(k, "mu.cm" if j % 2 else "mu.wh", 0.56, 0.56, 0.10), Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * R, 0.292, sin(a) * R)))
		if j % 3 != 1:
			k.put(Parts.cup(k, "gz.wh", 0.055), Transform3D(Basis.IDENTITY, Vector3(cos(a + 0.2) * 0.92, 0.292, sin(a + 0.2) * 0.92)))
	k.put(Parts.dish(k, "melon", 0.20, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-0.85, 0.292, -0.85)))
	k.pop()
	z.omni(Vector3(-19.9, 0.62, -14.4), Color(1.0, 0.55, 0.25), 0.30, 4.0, {"gi": 0.8, "fog": 0.2, "flick": 1.0})
	Garden.steam(z, Vector3(-19.9, 0.85, -14.05), 0.12, {"n": 8, "size": 0.5, "up": 0.35, "a": 0.10, "life": 3.0, "far": 16.0})
	z.prop("xanadu_common_water_clock", Vector3(-15.1, 0, -19.9), -PI * 0.5 + 0.4)
	Sets.shelves(z, r, 2, -6.6, -4.4, 1.9, ["cloth", "plate"], {"n": 3, "d": 0.36, "wood": "plank"})
	Sets.stand(z, r, 5.9, 0.0, 1.35, 0.30, 5.0, {"key": "beam", "glow": "g.oil", "role": {"role": "eve", "by": 0.0}})
	Sets.pot(z, r, "fern", 5.8, -2.9, 0.42, "gz.wh", "gz.wh", 0.9)
	z.probe(Vector3(-21, 2.4, -15), Vector3(14, 6, 12), {"interior": true, "box": true})
	z.thing({"id": "bath.leaves", "p": Vector3(-24.0, 1.9, -20.8), "kind": "look"})
	z.thing({"id": "bath.bed", "p": Vector3(-26.9, 0.5, -15.0), "kind": "sit"})
	z.thing({"id": "bath.tea", "p": Vector3(-19.9, 0.7, -14.4), "kind": "take"})
	z.thing({"id": "bath.clock", "p": Vector3(-15.1, 1.5, -19.9), "kind": "look"})


# ------------------------------------------------------------------ the warm room
## a shell on its side: its ribs run from a hinge of light low on the south wall over the whole room; in it lies a pearl
static func _scallop(k: Cd) -> void:
	var H := v2(-7.6, 6.98)
	const N := 19
	var x0 := -12.6
	var x1 := -2.6
	var z0 := -6.6
	const YEARS := [0.0, 0.13, 0.22, 0.36, 0.46, 0.64, 0.76, 1.0]
	for j in N:
		for part in 7:      # it has grown: a band for every year, good ones and lean ones
			var t0: float = YEARS[part]
			var t1: float = YEARS[part + 1]
			var rows: Array = []
			var m: int = [4, 3, 4, 3, 5, 3, 6][part]
			for i in m + 1:
				var t := lerpf(t0, t1, float(i) / m)
				var row := PackedVector3Array()
				for q in 9:
					var u := q / 8.0
					row.append(_shell_at(H, lerpf(-1.545, 1.545, (j + u) / N), t, pow(absf(2.0 * u - 1.0), 2.2), x0, x1, z0))
				rows.append(row)
			k.sheet(["ta.or", "ta.cm", "ta.pk", "ta.cm", "ta.or", "ta.cm", "ta.pk"][part], rows, false, -1.0)
	for j in range(1, N):      # a gilt thread down every groove
		var a := lerpf(-1.545, 1.545, float(j) / N)
		var line := PackedVector3Array()
		var rr: Array = []
		for i in 27:
			var t := 0.04 + 0.95 * i / 26.0
			var q := _shell_at(H, a, t, 1.0, x0, x1, z0)
			line.append(q - Vector3(0, 0.006, 0))
			rr.append(0.007 + 0.016 * t)
		k.tube("gilt", line, rr, 5)


## a point of the shell: a from north, t of the way from its hinge H to the wall; groove: 0 the hollow of a rib, 1 the seam between two
static func _shell_at(H: Vector2, a: float, t: float, groove: float, x0: float, x1: float, z0: float) -> Vector3:
	var d := v2(sin(a), -cos(a))
	var L := 99.0
	if d.x > 1e-4:
		L = minf(L, (x1 - H.x) / d.x)
	if d.x < -1e-4:
		L = minf(L, (x0 - H.x) / d.x)
	if d.y < -1e-4:
		L = minf(L, (z0 - H.y) / d.y)
	var rise := 3.0 * pow(clampf(L / 9.0, 0.0, 1.0), 0.6)
	var y := lerpf(1.55, 3.0, smoothstep(0.0, 0.55, t)) + rise * pow(sin(PI * pow(t, 0.62)), 0.85)
	y -= groove * (0.05 + 0.42 * sqrt(t)) * minf(1.0, 0.35 + L * 0.09)
	var p := H + d * L * t
	return Vector3(p.x, maxf(y, 1.5), p.y)


## and its other half underfoot, laid in three marbles between brass, from the same hinge
static func _shell_floor(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var H := v2(-7.6, 6.98)
	var room: PackedVector2Array = Cd.inset(r["poly"], 0.30)
	k.band("mb.or", r["poly"], room, 0.0)
	k.flat("brass", room, -0.004)
	k.sol_floor(r["poly"], 0.0)
	const N := 19
	const R := [0.0, 1.1, 1.9, 3.1, 3.9, 5.4, 6.3, 8.2, 9.3, 11.6, 16.0]
	for j in N:
		var a0 := lerpf(-1.571, 1.571, float(j) / N)
		var a1 := lerpf(-1.571, 1.571, float(j + 1) / N)
		for i in R.size() - 1:
			var q := PackedVector2Array()
			for s in 7:
				var u := s / 6.0
				var a := lerpf(a0, a1, u)
				q.append(H + v2(sin(a), -cos(a)) * float(R[i]) * (1.0 + 0.035 * sin(PI * u)))
			for s in 7:
				var u := 1.0 - s / 6.0
				var a := lerpf(a0, a1, u)
				q.append(H + v2(sin(a), -cos(a)) * float(R[i + 1]) * (1.0 + 0.035 * sin(PI * u)))
			if i == 0:
				q = PackedVector2Array([H, q[7], q[8], q[9], q[10], q[11], q[12], q[13]])
			for c: PackedVector2Array in Geometry2D.offset_polygon(q, -0.009):
				for p: PackedVector2Array in Geometry2D.intersect_polygons(c, room):
					if absf(Cd.area2(p)) > 2e-3:
						k.flat(["mb.or", "mb.cm", "mb.pk", "mb.cm"][i % 4], p, 0.0)


static func _shell_basin(k: Cd) -> String:
	if k.has_part("shell_basin"):
		return "shell_basin"
	var p := k.piece("shell_basin")
	# half a scallop, hinge to the wall, of white marble; it holds water
	const N := 11
	for face in 2:
		var rows: Array = []
		for i in 9:
			var t := i / 8.0
			var row := PackedVector3Array()
			for q in N * 4 + 1:
				var u := float(q) / (N * 4)
				var a := lerpf(-1.42, 1.42, u)
				var rib := absf(fposmod(u * N, 1.0) * 2.0 - 1.0)
				var R := (0.06 + 0.40 * t) * (1.0 - 0.10 * absf(a) / 1.4)
				var y := 0.80 + 0.17 * t * t - 0.030 * rib * t - (0.035 if face == 1 else 0.0) * (1.0 - 0.4 * t)
				row.append(Vector3(sin(a) * R, y, 0.03 + cos(a) * R))
			rows.append(row)
		p.sheet("cal", rows, false, 1.0 if face == 0 else -1.0)
	var rim := PackedVector3Array()
	for q in N * 4 + 1:
		var u := float(q) / (N * 4)
		var a := lerpf(-1.42, 1.42, u)
		var rib := absf(fposmod(u * N, 1.0) * 2.0 - 1.0)
		var R := 0.46 * (1.0 - 0.10 * absf(a) / 1.4)
		rim.append(Vector3(sin(a) * R, 0.955 - 0.030 * rib, 0.03 + cos(a) * R))
	p.tube("gilt", rim, 0.010, 6)
	var w := PackedVector2Array([v2(-0.30, 0.02)])
	for q in 13:
		var a := lerpf(-1.42, 1.42, q / 12.0)
		w.append(v2(sin(a) * 0.36, 0.03 + cos(a) * 0.36))
	w.append(v2(0.30, 0.02))
	p.flat("wa.pool", w, 0.895)
	p.lathe("cal", PackedVector2Array([v2(0.19, 0.0), v2(0.17, 0.10), v2(0.09, 0.22), v2(0.08, 0.60), v2(0.15, 0.80)]), 16)
	for s: float in [-1.0, 1.0]:      # two cocks: the red bird is hot
		p.tube("brass", PackedVector3Array([Vector3(s * 0.12, 1.18, 0.0), Vector3(s * 0.12, 1.18, 0.12), Vector3(s * 0.10, 1.13, 0.17)]), 0.016, 8, true)
		p.ball("gz.cr" if s < 0.0 else "gz.bl", Vector3(s * 0.12, 1.225, 0.07), 0.028, 10)
	p.sol_box(-0.42, 0.0, 0.0, 0.42, 0.96, 0.44)
	return "shell_basin"


static func _warm(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.warm")
	_shell_floor(z, r)
	Rooms.walls(z, r, {"bands": [[0.0, 0.14, "mb.or"], [0.14, 2.96, "ta.pk"], [2.96, 3.04, "gilt"], [3.04, 99.0, "ta.or"]], "door": {"g": {"orders": [[0.08, -0.05, "gilt"], [0.22, 0.05, "ta.cm"]], "rev": "ta.pk", "sill": "cal"}}, "wall": []}, {})
	_scallop(k)
	Rooms.shade_top(z, r["poly"], 6.3)
	# the hinge: a boss of alabaster with a lamp in it
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-7.6, 1.30, 6.99)))
	k.ball("g.amber", Vector3(0, 0.10, 0.06), 0.30, 24, 0.8)
	for j in 9:
		var a := PI * (0.06 + 0.88 * j / 8.0)
		k.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.33, 0.10 + sin(a) * 0.28, 0.02), Vector3(cos(a) * 0.52, 0.10 + sin(a) * 0.46, 0.05), Vector3(cos(a) * 0.74, 0.10 + sin(a) * 0.62, 0.03)]), [0.030, 0.024, 0.008], 8, true)
	k.pop()
	z.area(Vector3(-7.6, 1.75, 6.55), Vector3(0, 0.55, -1), 2.4, 0.8, Color(1.0, 0.66, 0.34), 1.9, 13.0, {"gi": 1.3, "fog": 0.5, "spec": 0.6})
	z.omni(Vector3(-7.6, 1.6, 6.2), Color(1.0, 0.58, 0.24), 0.20, 5.0, {"gi": 0.6, "fog": 0.4})
	# the pearl, on a tongue of red marble: warm; people lean their backs on it
	k.push(Transform3D(Basis.IDENTITY, Vector3(-7.6, 0.0, 3.6)))
	var tongue := PackedVector2Array()
	for j in 40:
		var a := TAU * j / 40
		tongue.append(v2(cos(a) * (1.55 + 0.12 * cos(a * 3.0)), sin(a) * 1.35 + 0.1))
	k.prism("mb.cr", tongue, 0.0, 0.30, {"bot": false})
	k.band("gilt", Cd.scaled(tongue, 1.012, v2(0, 0.1)), Cd.scaled(tongue, 0.98, v2(0, 0.1)), 0.304)
	k.ball("pearl", Vector3(0, 1.04, 0), 0.76, 48)
	k.sol_cyl(Vector3.ZERO, 1.25, 0.30)
	k.sol_cyl(Vector3(0, 0.3, 0), 0.72, 1.4)
	k.pop()
	z.omni(Vector3(-7.6, 2.5, 1.6), Color(1.0, 0.88, 0.82), 0.62, 6.0, {"gi": 0.8, "fog": 0.3})
	# warm benches down the long sides, and a shell to wash in between every two sitters
	for q: Array in [[1, -5.9, -2.1, 1.0], [3, -5.9, -2.1, 1.0], [1, 2.1, 5.9, 1.0], [3, 2.1, 5.9, 1.0]]:
		Sets.on(z, r, q[0], func(_L: float) -> void:
			var a: float = q[1]
			var b: float = q[2]
			for i in 2:
				k.put(_shell_basin(k), Transform3D(Basis.IDENTITY, Vector3(lerpf(a, b, 0.2 + 0.6 * i), 0.0, 0.0)))
			k.sb("mb.pk", lerpf(a, b, 0.5) - 0.62, 0.0, 0.0, lerpf(a, b, 0.5) + 0.62, 0.42, 0.52, 0.03))
	var f := Flow.new()
	for q: Array in [[-2.62, -4.3, -1.0], [-12.58, 4.2, 1.0], [-2.62, 4.7, -1.0]]:
		f.arc(Vector3(float(q[0]) + float(q[2]) * 0.18, 1.13, float(q[1]) - 0.12), Vector3(float(q[2]) * 0.15, -0.2, 0.0), 0.90, 0.010, 0.014, 6, 6)
	f.build(z, "Cocks")
	for q: Array in [[-10.9, -5.0], [-4.3, -5.2]]:
		Sets.put(z, r, _stool(k), float(q[0]) + 7.6, float(q[1]) - 0.2)
	z.prop("xanadu_court_towel_rack", Vector3(-10.0, 0, -6.1), 0.0, 0.9)
	Garden.steam(z, Vector3(-7.6, 1.0, 0.6), 3.0, {"n": 12, "size": 2.6, "up": 0.16, "a": 0.05, "life": 9.0, "col": Color(1.0, 0.90, 0.80), "far": 30.0})
	z.probe(Vector3(-7.6, 2.4, 0.2), Vector3(10, 6, 13.6), {"interior": true, "box": true, "off": Vector3(0, 0, -2.0)})
	z.thing({"id": "bath.pearl", "p": Vector3(-7.6, 1.2, 2.9), "kind": "sit"})
	z.thing({"id": "bath.shell", "p": Vector3(-7.6, 1.6, 6.6), "kind": "look"})


static func _stool(k: Cd) -> String:
	if k.has_part("bath_stool"):
		return "bath_stool"
	var p := k.piece("bath_stool")
	p.lathe("plank", PackedVector2Array([v2(0.17, 0.0), v2(0.18, 0.02), v2(0.185, 0.26), v2(0.16, 0.28), v2(0.15, 0.26), v2(0.0, 0.25)]), 18)
	for y: float in [0.06, 0.21]:
		p.lathe("copr", PackedVector2Array([v2(0.184, y - 0.012), v2(0.190, y), v2(0.186, y + 0.012)]), 18)
	return "bath_stool"


# ------------------------------------------------------------------ the cold pool
## the wave's face from its foot (0) to its lip (1): x and y; `out`: its back, so much thicker
static func _curl(v: float, out := 0.0) -> Vector2:
	const UP := 0.22
	if v < UP:
		return v2(-12.575 - out, 2.7 * v / UP)
	var t := (v - UP) / (1.0 - UP)
	var a := lerpf(PI, 0.10, t)
	return v2(-8.5 + (lerpf(4.075, 3.0, t) + out) * cos(a), 2.7 + (3.10 + out) * sin(a))


const BREAK := [["gz.nv", 0.95], ["gz.bl", 0.62], ["gz.wh", 0.15], ["gz.bl", 0.50], ["gz.tq", 0.46], ["gz.wh", 0.11], ["gz.nv", 0.70], ["gz.tq", 0.36], ["gz.wh", 0.20], ["gz.bl", 0.75], ["gz.nv", 0.44], ["gz.tq", 0.30], ["gz.wh", 0.12]]


static func _wave(w: Cd, foam := true) -> void:
	var sum := 0.0
	for q: Array in BREAK:
		sum += float(q[1])
	var cuts: Array = [0.0]
	var keys: Array = []
	var s := 0.0
	while s < 12.0 - 0.02:
		for q: Array in BREAK:
			s = minf(12.0, s + float(q[1]) * 12.0 / (sum * 2.0) * (1.0 + 0.25 * sin(s * 2.3)))
			cuts.append(s)
			keys.append(q[0])
			if s >= 12.0 - 1e-4:
				break
	if 12.0 - float(cuts[cuts.size() - 1]) > 1e-3:
		cuts[cuts.size() - 1] = 12.0
	var edge := func(c: float, v: float) -> float:      # (they run together toward the lip, and waver)
		var in_ := minf(1.0, minf(c, 12.0 - c) / 0.5)
		return -21.0 + c + in_ * smoothstep(0.24, 1.0, v) * (0.30 * sin(v * 5.0 + c * 0.9) + 0.13 * sin(v * 13.0 + c * 2.1))
	for back in 2:
		for i in keys.size():
			var a: float = cuts[i]
			var b: float = cuts[i + 1]
			if b - a < 0.004:
				continue
			var rows: Array = []
			var door := back == 0 and b > 4.72 and a < 7.28      # (one comes in through it from the cooling room)
			for j in 41:
				var v := j / 40.0
				if back == 1:
					v = lerpf(0.52, 1.0, j / 40.0)
				elif door:
					v = lerpf(0.253, 1.0, j / 40.0)
				var p := _curl(v, 0.0 if back == 0 else 0.36 * (1.0 - smoothstep(0.75, 1.0, v)) + 0.02)
				var za: float = edge.call(a, v)
				var zb: float = edge.call(b, v)
				rows.append(PackedVector3Array([Vector3(p.x, p.y, za), Vector3(p.x, p.y, (za + zb) * 0.5), Vector3(p.x, p.y, zb)]))
			w.sheet(keys[i], rows, false, -1.0 if back == 0 else 1.0)
	if not foam:
		return
	# where it breaks: a white edge, and out of it claws
	var lip := PackedVector3Array()
	var rad: Array = []
	for j in 61:
		var zz := -20.98 + 11.96 * j / 60.0
		var p := _curl(1.0)
		lip.append(Vector3(p.x + 0.02 + 0.05 * sin(j * 1.9), p.y + 0.02 + 0.05 * sin(j * 2.7), zz))
		rad.append(0.085 + 0.035 * sin(j * 1.3) * sin(j * 0.7))
	w.tube("gz.wh", lip, rad, 8, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1831
	for row in 3:
		var n: int = [46, 30, 20][row]
		for i in n:
			var zz := -20.8 + 11.6 * (i + rng.randf()) / n
			var v: float = [1.0, 0.955, 0.90][row]
			var p := _curl(v, 0.02 + 0.05 * row)
			var big := rng.randf_range(0.55, 1.15) * (1.0 - 0.18 * row)
			var out := Vector3(1, 0, rng.randf_range(-0.45, 0.45))
			var P := Vector3(p.x, p.y, zz)
			var pts := PackedVector3Array()
			var rr: Array = []
			for j in 7:
				var t := j / 6.0
				var th := t * 2.5
				pts.append(P + out * (0.30 * big * sin(th)) + Vector3(0, 0.10 * row * (1.0 - t) + 0.20 * big * (cos(th) - 1.0) * 0.72 + 0.10 * big * sin(th * 1.2), 0))
				rr.append(0.060 * big * (1.0 - 0.88 * t) + 0.004)
			w.tube("gz.wh" if rng.randf() < 0.82 else "gz.tq", pts, rr, 6, true)
			for j in 2:
				w.ball("gz.wh", pts[6] + Vector3(rng.randf_range(0.02, 0.30), rng.randf_range(-0.10, 0.18), rng.randf_range(-0.12, 0.12)), rng.randf_range(0.012, 0.034), 7)


static func _cold(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.cold")
	var pool := Cd.rect2(-9.4, -19.0, -5.0, -11.0)
	Rooms.floor_(z, r, {"key": "mb.nv", "border": [[0.3, "cal"]], "wells": [pool]})
	k.sol_floor(pool, 0.0)
	var white := {"bands": [[0.0, 0.14, "mb.nv"], [0.14, 99.0, "ta.wh"]], "door": {"g": {"orders": [[0.16, -0.045, "cal"]], "rev": "cal", "sill": "cal"}, "h": {"orders": [[0.16, -0.045, "cal"], [0.05, 0.04, "gilt"]], "rev": "cal", "sill": "cal"}}}
	Rooms.walls(z, r, white, {"only": [0, 1, 2]})
	white["bands"] = [[0.0, 99.0, "gz.nv"]]
	Rooms.walls(z, r, white, {"only": [3]})
	# over the wave the roof is open along a slot, and glazed: the day falls on its back and through its foam
	var slot := Cd.rect2(-6.3, -20.4, -3.2, -9.6)
	Rooms.flat_hole(k, "ta.wh", r["poly"], slot, 6.0, false)
	var S := [slot[0], slot[1], slot[2], slot[3]]
	for j in 4:
		var a: Vector2 = S[j]
		var b: Vector2 = S[(j + 1) % 4]
		k.quad("ta.wh", Vector3(a.x, 6.0, a.y), Vector3(b.x, 6.0, b.y), Vector3(b.x, 7.0, b.y), Vector3(a.x, 7.0, a.y), Vector3(-4.75 - (a.x + b.x) * 0.5, 0, -15.0 - (a.y + b.y) * 0.5).normalized())
	k.flat("lens.wh", slot, 7.0, false)
	for j in 9:
		k.bx("silv", -6.3, 6.86, -20.4 + 1.2 * (j + 0.5) - 0.02, -3.2, 6.94, -20.4 + 1.2 * (j + 0.5) + 0.02, 0.0)
	Rooms.shade_top(z, r["poly"], 7.3)
	# the wave stands in the kit that is seen in the water too; with it what else one sees there, a hand's breadth behind the room's own faces
	var m: Cd = z.mirrored(LEVEL, FAR_BIT)
	_wave(m, true)
	Rooms.flat_hole(m, "ta.wh", Cd.rect2(-7.4, -21.0, -1.97, -9.0), slot, 6.03, false)
	m.flat("lens.wh", slot, 7.03, false)
	m.quad("ta.wh", Vector3(-1.97, 0.0, -21.0), Vector3(-1.97, 0.0, -9.0), Vector3(-1.97, 6.0, -9.0), Vector3(-1.97, 6.0, -21.0), Vector3(-1, 0, 0))
	for q: Array in [[-21.03, 1.0], [-8.97, -1.0]]:
		m.quad("ta.wh", Vector3(-12.6, 0.0, q[0]), Vector3(-2.0, 0.0, q[0]), Vector3(-2.0, 6.0, q[0]), Vector3(-12.6, 6.0, q[0]), Vector3(0, 0, q[1]))
	# the pool: black and level, with a kerb one steps over, and a rail to think better of it by
	k.band("cal", Cd.inset(pool, -0.36), pool, 0.34)
	k.sweep("cal", Cd.inset(pool, -0.36), PackedVector2Array([v2(0, 0.0), v2(0, 0.34)]), 0.0, {"closed": true})
	k.sweep("gz.nv", PackedVector2Array([pool[3], pool[2], pool[1], pool[0]]), PackedVector2Array([v2(0, -0.1), v2(0, 0.34)]), 0.0, {"closed": true})
	k.band("gilt", Cd.inset(pool, -0.09), Cd.inset(pool, -0.05), 0.344)
	k.flat("wa.cold", pool, LEVEL)
	for q: Array in [[-9.76, -19.36, -9.4, -10.64], [-5.0, -19.36, -4.64, -10.64], [-9.4, -19.36, -5.0, -19.0], [-9.4, -11.0, -5.0, -10.64]]:
		k.sol_box(q[0], 0.0, q[1], q[2], 0.34, q[3])
	for s: float in [-7.7, -6.7]:
		k.tube("brass", Cd.bend(PackedVector3Array([Vector3(s, 0.34, -10.8), Vector3(s, 1.22, -10.8), Vector3(s, 1.22, -11.25), Vector3(s, 0.2, -11.7)]), 0.18, 5), 0.022, 10, true)
	for j in 2:
		k.bx("cal", -7.62, 0.0, -10.64 + 0.0 + 0.30 * j, -6.78, 0.23 - 0.115 * j, -10.34 + 0.30 * j, 0.008, "b")
	var l: Light3D = z.area(Vector3(-4.75, 6.7, -15), Vector3(-0.22, -1, 0), 2.7, 10.4, Color(0.80, 0.93, 1.0), 0.95, 11.0, {"role": "day", "gi": 1.1, "fog": 1.2, "spec": 0.8})
	z.lamp_under(l, LEVEL, FAR_BIT)
	var o: Light3D = z.area(Vector3(-2.3, 2.4, -15), Vector3(-1, 0.25, 0), 9.0, 2.6, Color(0.70, 0.88, 1.0), 0.16, 11.0, {"role": "day", "gi": 0.6, "fog": 0.2, "spec": 1.0})
	z.lamp_under(o, LEVEL, FAR_BIT)
	for q: Array in [[-3.0, -20.6], [-3.0, -9.4]]:
		var e: Light3D = z.omni(Vector3(q[0], 2.5, q[1]), Color(1.0, 0.86, 0.66), 0.85, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.5})
		z.lamp_under(e, LEVEL, FAR_BIT)
	Sets.on(z, r, 0, func(L: float) -> void: k.put(Parts.arm_lamp(k, "g.oil", "silv"), Transform3D(Basis.IDENTITY, Vector3(L * 0.5 - 1.0, 2.2, 0.0))))
	Sets.on(z, r, 2, func(L: float) -> void: k.put(Parts.arm_lamp(k, "g.oil", "silv"), Transform3D(Basis.IDENTITY, Vector3(-L * 0.5 + 1.0, 2.2, 0.0))))
	# and it does drip
	var f := Flow.new()
	for j in 9:
		f.arc(Vector3(-5.28, 2.62 + 0.05 * sin(j * 3.0), -20.0 + 1.24 * j + 0.3 * sin(j * 2.0)), Vector3(0.06, 0.0, 0.0), LEVEL, 0.005, 0.012, 5, 8)
	f.build(z, "Drip", {"opacity": 0.7})
	# the attendant's tally of shouts, on the wall across from it
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.put(Craft.abacus(k, 1.1, 0.8, 6, 9), Transform3D(Basis.IDENTITY, Vector3(3.6, 1.25, 0.02))))
	Sets.seat(z, r, 1, -5.6, -2.0, {"base": "cal", "bed": "vt.nv", "cushions": ["vt.wh", "vt.bl"], "d": 0.6, "h": 0.42})
	z.prop("xanadu_court_towel_rack", Vector3(-2.6, 0, -11.2), -PI * 0.5, 0.9)
	z.probe(Vector3(-7.3, 2.6, -15), Vector3(10.6, 6, 12), {"interior": true, "box": true, "off": Vector3(3.0, -0.4, 0)})
	z.thing({"id": "bath.wave", "p": Vector3(-5.6, 2.4, -15.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "bath.cold", "p": Vector3(-7.2, 0.5, -11.2), "kind": "use"})
	z.thing({"id": "bath.shouts", "p": Vector3(-2.2, 1.6, -11.4), "kind": "read"})


# ------------------------------------------------------------------ the hot room
## a place on the dome's inside: f down from its crown, a round it (0 east, a quarter south)
static func on_dome(f: float, a: float, lift := 0.0) -> Vector3:
	return Vector3(HOT.x + (DR - lift) * sin(f) * cos(a), SPRING + (DH - lift) * cos(f), HOT.y + (DR - lift) * sin(f) * sin(a))


static func inward(f: float, a: float) -> Vector3:
	return -Vector3(sin(f) * cos(a) / DR, cos(f) / DH, sin(f) * sin(a) / DR).normalized()


## the glass stars: [down from the crown, round it, radius, glass]. Eight arms that turn as they come down, eight thinner ones between them, a circle at the foot;
## the great one at the crown, and due north the Bathers' (the shell outside draws them too: cd_shell_bath.gd)
static func stars() -> Array:
	var out: Array = [[0.0, 0.0, 0.56, "wh"], [BATHER, -PI * 0.5, 0.30, "am"]]
	var tints := ["wh", "wh", "go", "ro", "aq", "sk", "sk"]
	for arm in 8:
		for i in 7:
			out.append([0.20 + 0.172 * i, -PI * 0.5 + TAU * arm / 8 + 0.20 * i, 0.135 + 0.032 * i, tints[i]])
		for i in 4:
			out.append([0.62 + 0.18 * i, -PI * 0.5 + TAU * (arm + 0.5) / 8 + 0.20 * (i + 2.4), 0.085 + 0.022 * i, ["go", "wh", "aq", "wh"][i]])
	for j in 32:
		out.append([1.43, TAU * (j + 0.5) / 32, 0.11, "sk"])
	var B := on_dome(BATHER, -PI * 0.5)
	return out.filter(func(q: Array) -> bool: return q[3] == "am" or on_dome(q[0], q[1]).distance_to(B) > 0.36 + float(q[2]))


static func star8(r: float, deep := 0.56, n := 8) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n * 2:
		var a := TAU * j / (n * 2) + PI * 0.5
		p.append(v2(cos(a), sin(a)) * r * (1.0 if j % 2 == 0 else deep))
	return p


## the way to the sun at hour h when it stands dec north of the line (radians), in the house's axes: the masons' own reckoning, and right to a finger's breadth
static func to_sun(h: float, dec: float) -> Vector3:
	var H := (h - 12.0) * PI / 12.0
	var la := deg_to_rad(-59.47)
	return Vector3(-cos(dec) * sin(H), sin(la) * sin(dec) + cos(la) * cos(dec) * cos(H), -(cos(la) * sin(dec) - sin(la) * cos(dec) * cos(H)))


## where the light of a star at p lands: [place, the way that face looks, which wall (-1: the floor)]
static func lands(p: Vector3, to: Vector3) -> Array:
	var d := -to
	var t := (0.0 - p.y) / d.y if d.y < -0.01 else 99.0
	var n := Vector3.UP
	var wall := -1
	for j in 8:
		var a := TAU * j / 8
		var m := v2(cos(a), sin(a))
		var v := d.x * m.x + d.z * m.y
		if v > 1e-3:
			var s := (8.0 - (v2(p.x, p.z) - HOT).dot(m)) / v
			if s < t:
				t = s
				n = -Vector3(m.x, 0, m.y)
				wall = j
	return [p + d * t, n, wall]


static func _hot(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector3(HOT.x, 0, HOT.y)
	var alcove := {"x": 0.0, "y": 0.44, "w": 2.5, "h": 3.2, "head": "persian", "n": 10, "orders": [[0.12, -0.04, "cal"], [0.10, 0.05, "mb.bl"]], "sill": "cal",
		"niche": {"back": "gz.wh", "hood": ["gz.wh", "gz.tq"], "edge": "silv", "deep": 0.85, "floor": "cal", "tiers": 5}}
	var r := Rooms.dress(z, "bath.hot", {"wall_h": 6.92,
		"floor": {"key": "cal"},
		"bands": [[0.0, 0.18, "mb.bl"], [0.18, 6.92, "cal"]], "door": {"g": MARBLE_B, "h": MARBLE_B}, "wall": [],
		"corn": {"honey": ["st.wh", "ta.wh"], "edge": "st.wh", "tiers": 2, "hi": 0.36, "out": 0.17}},
		{"more": {0: [alcove], 5: [alcove], 7: [alcove]}})
	# the dome
	Rooms.flat_hole(k, "ta.wh", r["top"], Cd.ring(96, DR, HOT), 6.92, false)
	k.push(Transform3D(Basis.IDENTITY, c))
	var prof := PackedVector2Array([v2(DR, 6.92), v2(DR, SPRING)])
	for j in 28:
		var f := PI * 0.5 * (1.0 - (j + 1) / 28.0)
		prof.append(v2(DR * sin(f), SPRING + DH * cos(f)))
	k.lathe("ta.wh", prof, 96, 0.0, TAU, true)
	k.pop()
	(z.sh as Cd).lathe_at("shade", HOT, PackedVector2Array([v2(DR + 0.9, 6.7), v2(DR + 0.9, 9.6), v2(DR * 0.72, 13.4), v2(0.0, 15.0)]), 24)
	Rooms.flat_hole(z.sh, "shade", Cd.inset(r["poly"], -0.6), Cd.ring(24, DR + 0.88, HOT), 7.2, true)
	var list: Array = []
	for q: Array in stars():
		var nm := "lens_%s_%d" % [q[3], roundi(float(q[2]) * 1000)]
		if not k.has_part(nm):
			var p := k.piece(nm)
			var R: float = q[2]
			var l := star8(R)
			p.plate("lens." + str(q[3]), l, 0.030, {"pic": true, "metres": false})
			p.mould("ta.wh", l, Cd.prof_flat(0.0, 0.035 + R * 0.10, 0.050, 0.012), true)
		var n := inward(q[0], q[1])
		k.put(nm, Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.97 else Vector3.FORWARD), on_dome(q[0], q[1])))
		list.append([on_dome(q[0], q[1], 0.05), n, q[2], TINT[q[3]]])
	z.stars("Star", list, {"mid": HOT, "floor": 0.0, "n": 8, "ap": 8.0, "turn": 0.0, "top": SPRING + DH}, {"air": 0.17, "spot": 1.05, "breath": 0.10})
	z.area(Vector3(HOT.x, 12.2, HOT.y), Vector3(0, -1, 0), 6.0, 6.0, Color(0.92, 0.97, 1.0), 0.26, 13.0, {"role": "day", "gi": 1.3, "fog": 0.9, "spec": 0.4})
	_navel(z)
	_hours(z)
	# in three of its walls somewhere to wash, with a basin and a cock; on the furnace's side a hand to knock with
	for j: int in [0, 5, 7]:
		Sets.on(z, r, j, func(_L: float) -> void:
			k.put(_shell_basin(k), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.44, -0.84)))
			k.sb("cal", -1.35, 0.0, 0.0, 1.35, 0.22, 0.42, 0.012)
			for s: float in [-0.75, 0.8]:
				k.put(_stool(k), Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.95)))
			for s: float in [-2.15, 2.15]:
				k.put(Parts.arm_lamp(k, "g.oil", "silv"), Transform3D(Basis.IDENTITY, Vector3(s, 2.3, 0.0))))
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.lathe_z("brass", Vector3(2.55, 1.30, 0.0), 0.11, 0.012, 20)
		k.tube("brass", PackedVector3Array([Vector3(2.55, 1.44, 0.02), Vector3(2.55, 1.42, 0.07), Vector3(2.55, 1.34, 0.085), Vector3(2.55, 1.24, 0.07)]), [0.016, 0.02, 0.028, 0.034], 10, true)
		for q in 4:
			k.tube("brass", PackedVector3Array([Vector3(2.526 + 0.016 * q, 1.25, 0.075), Vector3(2.524 + 0.017 * q, 1.20, 0.085), Vector3(2.527 + 0.015 * q, 1.165, 0.06)]), [0.009, 0.009, 0.007], 6, true))
	for q: Array in [[14.1, 0.2], [3.0, -6.0], [11.0, -6.0]]:
		z.omni(Vector3(q[0], 2.75, q[1]), PALE, 0.55, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.8})
	for q: Array in [[6.0, -0.6], [9.0, 1.4]]:
		Garden.steam(z, Vector3(q[0], 1.2, q[1]), 2.8, {"n": 14, "size": 3.4, "up": 0.30, "a": 0.055, "life": 9.0, "far": 40.0})
	z.probe(Vector3(HOT.x, 3.0, HOT.y), Vector3(16, 13.8, 16), {"interior": true, "box": true, "off": Vector3(0, 0.0, -3.2)})
	z.thing({"id": "bath.stars", "p": Vector3(7.0, 6.0, 0.2), "kind": "look", "reach": 8.0})
	z.thing({"id": "bath.hours", "p": Vector3(7.0, 1.6, 8.1), "kind": "read", "reach": 3.0})
	z.thing({"id": "bath.navel", "p": Vector3(7.0, 0.6, 1.8), "kind": "sit"})
	z.thing({"id": "bath.knock", "p": Vector3(14.9, 1.3, 2.75), "kind": "use"})


const MARBLE_B := {"orders": [[0.08, -0.05, "cal"], [0.22, 0.05, "mb.bl"], [0.06, 0.05, "cal"]], "rev": "cal", "sill": "cal"}
const TINT := {"wh": Color(1.0, 0.94, 0.84), "go": Color(1.0, 0.66, 0.20), "ro": Color(1.0, 0.36, 0.34), "aq": Color(0.16, 0.90, 0.72), "sk": Color(0.20, 0.48, 1.0), "am": Color(1.0, 0.42, 0.04)}


## the stone one lies on: a belly with a navel, and the floor's blue lines, which are the dome's arms drawn on the ground, run in under it
static func _navel(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Vector3(HOT.x, 0, HOT.y)))
	var top := PackedVector2Array()
	for j in 15:
		var u := j / 14.0
		var x := 2.22 * (1.0 - u)
		var y := 0.40 + 0.17 * (1.0 - pow(x / 2.22, 2.0)) - 0.13 * exp(-pow(x / 0.16, 2.0))
		top.append(v2(x, y))
	k.lathe("mb.bl", PackedVector2Array([v2(2.36, 0.0), v2(2.36, 0.10), v2(2.26, 0.13)]), 72)
	k.lathe("cal", PackedVector2Array([v2(2.14, 0.13), v2(2.14, 0.33), v2(2.22, 0.40)]), 72)
	k.lathe("cal", top, 72)
	k.lathe("gilt", PackedVector2Array([v2(0.105, 0.462), v2(0.095, 0.470), v2(0.080, 0.462)]), 24)
	k.sol_cyl(Vector3.ZERO, 2.25, 0.46)
	for arm in 8:
		var a := PackedVector3Array()
		var ns := PackedVector3Array()
		for j in 34:
			var R := lerpf(7.45, 2.42, j / 33.0)
			var th := -PI * 0.5 + TAU * arm / 8 + 0.20 * (asin(R / DR) - 0.20) / 0.172
			a.append(Vector3(cos(th) * R, 0.004, sin(th) * R))
			ns.append(Vector3.UP)
		k.strap("mb.bl", a, ns, 0.13, 0.004)
		var b := PackedVector3Array()
		var nb := PackedVector3Array()
		for j in 22:
			var R := lerpf(2.12, 0.20, j / 21.0)
			var th := -PI * 0.5 + TAU * arm / 8 + 0.20 * (asin(R / DR) - 0.20) / 0.172 + 1.1 * (1.0 - R / 2.12)
			b.append(Vector3(cos(th) * R, 0.404 + 0.17 * (1.0 - pow(R / 2.22, 2.0)) - 0.13 * exp(-pow(R / 0.16, 2.0)), sin(th) * R))
			nb.append(Vector3(cos(th) * R * 0.07, 1.0, sin(th) * R * 0.07).normalized())
		k.strap("mb.bl", b, nb, 0.055, 0.003)
	# under every star of the arms its place on the floor, in brass
	for q: Array in stars():
		var R := DR * sin(float(q[0]))
		if R < 2.7 or R > 7.4:
			continue
		k.push(Transform3D(Basis.IDENTITY, Vector3(cos(q[1]) * R, 0, sin(q[1]) * R)))
		k.prism("brass" if q[3] != "am" else "gilt", star8(float(q[2]) * 0.62), 0.0, 0.010, {"bot": false})
		k.pop()
	k.pop()


## the Bathers' Star tells the hour: its light goes along these lines, one for each season, and crosses an upright one on every hour from eight till four
static func _hours(z: Node3D) -> void:
	var k: Cd = z.k
	var p := on_dome(BATHER, -PI * 0.5, 0.05)
	for d: float in [-23.4, -16.5, -8.5, 0.0, 6.5]:
		var run := PackedVector3Array()
		var ns := PackedVector3Array()
		var on := -9
		for i in 201:
			var q := lands(p, to_sun(7.0 + 10.0 * i / 200.0, deg_to_rad(d)))
			var at: Vector3 = q[0]
			var ok := at.y < 6.0 and (int(q[2]) in [1, 2, 3] or int(q[2]) == -1 and v2(at.x - HOT.x, at.z - HOT.y).length() > 2.45)
			if not ok or int(q[2]) != on:
				if run.size() > 2:
					k.strap("gilt", run, ns, 0.030 if absf(d) < 0.1 else 0.018, 0.006)
				run = PackedVector3Array()
				ns = PackedVector3Array()
				on = int(q[2]) if ok else -9
			if ok:
				run.append(at + (q[1] as Vector3) * 0.002)
				ns.append(q[1])
		if run.size() > 2:
			k.strap("gilt", run, ns, 0.030 if absf(d) < 0.1 else 0.018, 0.006)
	for h in range(8, 17):
		var run := PackedVector3Array()
		var ns := PackedVector3Array()
		var head := Vector3.ZERO
		var hn := Vector3.ZERO
		for i in 40:
			var q := lands(p, to_sun(h, deg_to_rad(-14.0 + 21.0 * i / 39.0)))
			var at: Vector3 = q[0]
			if int(q[2]) in [1, 2, 3] and at.y < 5.6 and at.y > 0.35 and (run.is_empty() or (q[1] as Vector3).is_equal_approx(hn)):
				run.append(at + (q[1] as Vector3) * 0.002)
				ns.append(q[1])
				hn = q[1]
				head = at
		if run.size() < 3:
			continue
		k.strap("gilt" if h == 12 else "brass", run, ns, 0.034 if h == 12 else 0.016, 0.006)
		var up := (run[run.size() - 1] - run[0]).normalized()
		k.push(Transform3D(Basis.looking_at(-hn, Vector3.UP), head + up * 0.16))
		for i in h - 7:      # how many hours of light have gone, in pips
			k.lathe_z("gilt", Vector3(-0.075 + 0.075 * (i % 3), 0.03 + 0.075 * (i / 3), 0.0), 0.024, 0.008, 10)
		k.pop()


# ------------------------------------------------------------------ the Sultan's pool
static func _pool(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.pool")
	var bed := Cd.rect2(7.7 - 4.8, -15.7 - 3.73, 7.7 + 4.8, -15.7 + 3.73)
	# the floor goes on where the picture leaves off: the same squares
	var out := Cd.inset(bed, -0.42)
	var pieces: Array = Rooms.cut(r["poly"], [out])
	var nx := 20
	var nz := 15
	var b: Rect2 = r["b"]
	for i in nx:
		for j in nz:
			var a := b.position + v2(b.size.x * i / nx, b.size.y * j / nz)
			var e := b.position + v2(b.size.x * (i + 1) / nx, b.size.y * (j + 1) / nz)
			var key := "mb.wh" if (i + j) % 2 else ("mb.go" if (i * 3 + j) % 5 == 0 else "mb.cr")
			for q: PackedVector2Array in Geometry2D.clip_polygons(Cd.rect2(a.x, a.y, e.x, e.y), out):
				if Cd.area2(q) != 0.0 and absf(Cd.area2(q)) > 1e-3:
					k.flat(key, q, 0.0)
	for q: PackedVector2Array in pieces:
		k.sol_floor(q, 0.0)
	k.sol_floor(bed, 0.0)
	var win := []
	for j in 5:
		win.append({"x": -6.2 + 3.1 * j, "y": 1.0, "w": 1.7, "h": 5.0, "head": "persian", "n": 10, "orders": [[0.10, -0.05, "gilt"], [0.16, 0.05, "gz.tq"]], "rev": "ta.wh", "deep": 0.62, "fill": "glass", "fill_d": 0.42, "open": true, "shut": true, "sill": "cal", "lamp": [Color(0.90, 0.97, 1.0), 0.40, 11.0, 0.5]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.20, "mb.tq"], [0.20, 0.34, "gilt"], [0.34, 3.8, "agat"], [3.8, 3.94, "gilt"], [3.94, 7.4, "agat.2"], [7.4, 7.6, "gilt"], [7.6, 99.0, "gz.tq"]],
		"door": {"h": {"orders": [[0.09, -0.05, "gilt"], [0.24, 0.06, "gz.tq"], [0.06, 0.06, "gilt"]], "rev": "cal", "sill": "cal"}}, "wall": []}, {"win": {0: win}})
	# the ceiling: gilt coffers; over the pool a looking-glass, so that whoever floats sees who floats
	var top := Rooms.cornice(k, r["poly"], 9.6, {"honey": ["gz.wh", "gz.tq"], "edge": "gilt", "tiers": 2, "hi": 0.30, "out": 0.20})
	var glass := Cd.rect2(7.7 - 3.6, -15.7 - 2.7, 7.7 + 3.6, -15.7 + 2.7)
	for q: PackedVector2Array in Rooms.cut(top, [glass]):
		var g := Rect2(q[0], Vector2.ZERO)
		for v in q:
			g = g.expand(v)
		if g.size.x > 0.3 and g.size.y > 0.3:
			Rooms.ceiling(z, {"poly": q, "y": 0.0, "h": 9.6, "id": "bath.pool"}, q, 9.6, {"k": "coffer", "cell": 1.32, "keys": ["gilt", "gz.tq", "ta.cr", "gilt.2"], "deep": 0.40})
	k.flat("mi.pool", glass, 9.42, false, -glass[0])
	k.sweep("gilt", PackedVector2Array([glass[3], glass[2], glass[1], glass[0]]), PackedVector2Array([v2(-0.16, 9.60), v2(-0.16, 9.34), v2(0.10, 9.34), v2(0.10, 9.43)]), 0.0, {"closed": true})
	k.flat("cau.sun", Cd.inset(top, 0.3), 9.30, false)
	Rooms.shade_top(z, r["poly"], 10.2)
	# the pool: its bed under a man's height of water, two gilt lines round it, no thicker apart than a coin
	k.flat("wa.bed", bed, 0.36, true, -bed[0])
	k.band("cal", out, bed, 0.50)
	k.sweep("cal", out, PackedVector2Array([v2(0, 0.0), v2(0, 0.50)]), 0.0, {"closed": true})
	k.sweep("gz.nv", PackedVector2Array([bed[3], bed[2], bed[1], bed[0]]), PackedVector2Array([v2(0, 0.30), v2(0, 0.50)]), 0.0, {"closed": true})
	for y: float in [0.386, 0.402]:
		k.sweep("gilt", PackedVector2Array([bed[3], bed[2], bed[1], bed[0]]), PackedVector2Array([v2(0.003, y - 0.004), v2(0.006, y - 0.004), v2(0.006, y + 0.004), v2(0.003, y + 0.004)]), 0.0, {"closed": true})
	k.band("gilt", Cd.inset(bed, -0.12), Cd.inset(bed, -0.07), 0.504)
	for q: Array in [[out[0].x, out[0].y, bed[0].x, out[2].y], [bed[1].x, out[0].y, out[1].x, out[2].y], [bed[0].x, out[0].y, bed[1].x, bed[0].y], [bed[0].x, bed[2].y, bed[1].x, out[2].y]]:
		k.sol_box(q[0], 0.0, q[1], q[2], 0.50, q[3])
	# steps up to it from the door, wide enough for four bearers and what they bear
	for j in 2:
		k.bx("cal", 5.2, 0.0, -11.55 + 0.34 * (1 - j) - 0.34 + 0.0, 8.8, 0.17 * (j + 1), -11.55 + 0.34 * (2 - j) - 0.34 + 0.0, 0.010, "b")
	k.sol_hull(PackedVector3Array([Vector3(5.2, 0, -10.87), Vector3(8.8, 0, -10.87), Vector3(5.2, 0.5, -11.55), Vector3(8.8, 0.5, -11.55), Vector3(5.2, 0, -11.55), Vector3(8.8, 0, -11.55)]))
	var f := Flow.new()      # it is fed by four gilt fish, and never stirs the picture much
	for q: Array in [[2.9, -18.6, 1.0], [2.9, -12.8, 1.0], [12.5, -18.6, -1.0], [12.5, -12.8, -1.0]]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if float(q[2]) < 0.0 else PI), Vector3(float(q[0]) - float(q[2]) * 0.21, 0.50, q[1])))
		k.tube("gilt", PackedVector3Array([Vector3(0.34, 0.30, 0), Vector3(0.24, 0.16, 0), Vector3(0.08, 0.12, 0), Vector3(-0.10, 0.17, 0), Vector3(-0.20, 0.17, 0)]), [0.012, 0.055, 0.085, 0.062, 0.034], 12, true)
		for s: float in [-1.0, 1.0]:
			k.tube("gilt", PackedVector3Array([Vector3(0.32, 0.27, 0), Vector3(0.40, 0.40, s * 0.09), Vector3(0.43, 0.52, s * 0.13)]), [0.012, 0.030, 0.004], 7, true)
			k.ball("gz.nv", Vector3(-0.12, 0.20, s * 0.055), 0.014, 8)
		k.pop()
		f.arc(Vector3(float(q[0]) + float(q[2]) * 0.02, 0.67, q[1]), Vector3(float(q[2]) * 0.9, 0.35, 0.0), 0.36, 0.022, 0.034, 6, 8)
	f.build(z, "Fish")
	# his things: the crane and its silk straps, a long couch, a fleet
	z.prop("xanadu_court_hoist", Vector3(13.6, 0, -15.0), -PI * 0.5)
	z.prop("xanadu_court_towel_rack", Vector3(15.3, 0, -18.9), -PI * 0.5)
	z.prop("xanadu_court_kurna", Vector3(15.4, 0, -12.6), -PI * 0.5)
	Sets.seat(z, r, 3, -5.9, -2.4, {"base": "cal", "bed": "vt.tq", "cushions": ["da.cr", "br.gold", "da.go"], "d": 1.0, "h": 0.42})
	Sets.seat(z, r, 2, -7.9, -4.0, {"base": "cal", "bed": "vt.tq", "cushions": ["da.go", "br.gold", "da.cr"], "d": 0.9, "h": 0.42})
	Sets.tray(z, r, 5.0, 4.4, ["sweets", "fruit", "melon"], {"r": 0.42, "h": 0.42, "key": "gilt"})
	for q: Array in [[5.1, -13.4, 0.5], [6.2, -14.4, 0.9], [10.3, -17.4, 2.4], [4.4, -16.6, -0.4], [11.2, -13.9, 3.6]]:
		k.put(_boat(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.355, q[1])))
	for q: Array in [["treelily", 0.3, -21.2], ["paddle", 15.2, -21.2], ["firelily", 15.2, -10.4], ["treelily", 0.3, -10.3]]:
		Sets.pot(z, r, q[0], float(q[1]) - 7.7, float(q[2]) + 15.7, 0.62, "gz.tq", "gilt", 0.95)
	z.area(Vector3(-0.35, 4.6, -15.7), Vector3(1, 0, 0), 11.6, 6.0, Color(1.0, 0.62, 0.30), 0.11, 11.0, {"gi": 1.2, "fog": 0.3, "spec": 0.2})
	z.area(Vector3(15.75, 4.6, -15.7), Vector3(-1, 0, 0), 11.6, 6.0, Color(1.0, 0.62, 0.30), 0.11, 11.0, {"gi": 1.2, "fog": 0.3, "spec": 0.2})
	z.area(Vector3(7.7, 4.6, -9.65), Vector3(0, 0, -1), 15.0, 6.0, Color(1.0, 0.62, 0.30), 0.09, 11.0, {"gi": 1.2, "fog": 0.3, "spec": 0.2})
	for s: float in [-4.6, 4.6]:
		Sets.hung(z, r, "star", s, 0.0, 9.3, 3.6, 0.9, 9.0, {"r": 0.34, "role": {"role": "eve", "by": 0.0}})
	z.probe(Vector3(7.7, 4.0, -15.7), Vector3(16.6, 9.4, 12.6), {"interior": true, "box": true, "off": Vector3(0, 1.2, 0)})
	z.thing({"id": "bath.bed_picture", "p": Vector3(7.0, 0.7, -12.0), "kind": "look", "reach": 3.2})
	z.thing({"id": "bath.lines_gilt", "p": Vector3(3.0, 0.6, -14.0), "kind": "read"})
	z.thing({"id": "bath.fleet", "p": Vector3(4.4, 0.6, -16.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "bath.crane", "p": Vector3(13.6, 1.4, -15.0), "kind": "use"})
	z.thing({"id": "bath.agate", "p": Vector3(15.8, 1.8, -16.2), "kind": "look"})


## one of the Sultan's: a hand long, gilt, a scrap of silk for a sail
static func _boat(k: Cd) -> String:
	if k.has_part("bath_boat"):
		return "bath_boat"
	var p := k.piece("bath_boat", 40.0)
	var rows: Array = []
	for i in 9:
		var t := i / 8.0 * 2.0 - 1.0
		var w := 0.060 * sqrt(maxf(0.0, 1.0 - t * t)) + 0.002
		var y := 0.045 + 0.075 * t * t * t * t
		var row := PackedVector3Array()
		for j in 9:
			var a := PI * j / 8.0
			row.append(Vector3(t * 0.20, y - sin(a) * (0.055 + 0.04 * t * t), cos(a) * w))
		rows.append(row)
	p.sheet("gilt", rows, false, 1.0, true)
	p.tube("plank", PackedVector3Array([Vector3(0.02, 0.0, 0), Vector3(0.02, 0.27, 0)]), 0.004, 5)
	Parts.cloth(p, "sk.cr", 0.17, 0.17, 5, 5, func(u: float, v: float) -> Vector3: return Vector3(0.02 + 0.045 * sin(PI * u) * (0.4 + v), 0.26 - 0.17 * v, (u - 0.5) * 0.17), true, true)
	return "bath_boat"


# ------------------------------------------------------------------ the furnace
## two beasts of copper with the fire in their mouths; the only room of the bath that nobody has decorated, unless one counts the soot
static func _fire(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "bath.fire", {
		"floor": {"key": "brkr"}, "bands": [[0.0, 2.3, "brkr"], [2.3, 99.0, "pt.bk"]],
		"door": {"s": {"orders": [[0.20, -0.03, "cu.gy"]], "rev": "cu.gy", "head": "flat"}}, "wall": [],
		"ceil": {"k": "beams", "beam": "pt.bk", "bracket": "pt.bk", "gold": "iron", "gap": 1.5, "w": 0.20, "h": 0.24, "board": "pt.bk"}})
	var y: float = r["y"]
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(16.6, y, 0.2 + 3.7 * s)))      # (it looks east; x runs to the north)
		_beast(z, k, s)
		k.pop()
		z.omni(Vector3(19.7, y + 1.0, 0.2 + 3.7 * s), FIRE, 2.2, 8.5, {"flick": 1.0, "gi": 1.4, "fog": 1.6, "shadow": true, "cube": true, "size": 0.12, "name": "Fire%d" % int(s)})
	# what they eat, in bins along the far wall: pine, nut shells, the dried dung of the glyptodonts; and what it is worked with
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(30.0, y, 0.2)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for q: Array in [[-6.6, -2.6, 0], [-2.2, 1.2, 1], [1.6, 4.4, 2]]:
		for x: float in [q[0], q[1]]:
			k.sb("beam", x - 0.05, 0.0, 0.0, x + 0.05, 1.7, 1.3, 0.008)
		k.sb("beam", q[0], 0.0, 1.24, q[1], 0.62, 1.30, 0.008)
		match int(q[2]):
			0:
				_logs(k, float(q[0]) + 0.1, float(q[1]) - 0.1, rng)
			1:
				_heap(k, "soil", float(q[0]) + 0.05, float(q[1]) - 0.05, 0.52, 1.35, 0.04)
			2:
				for i in 60:
					var c := Vector3(lerpf(float(q[0]) + 0.25, float(q[1]) - 0.25, rng.randf()), 0.05 + 0.095 * (i / 8), 0.15 + 1.0 * rng.randf() * (1.0 - 0.05 * (i / 8)))
					k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), c))
					k.lathe("ramm", PackedVector2Array([v2(0.17, 0.0), v2(0.18, 0.04), v2(0.12, 0.085), v2(0.0, 0.095)]), 10)
					k.pop()
	for j in 5:      # rakes, a peel, a poker with a curl to it
		var x := 5.2 + 0.32 * j
		k.tube("beam" if j != 3 else "iron", PackedVector3Array([Vector3(x, 0.02, 0.55 + 0.03 * j), Vector3(x + 0.05, 2.3, 0.05)]), 0.018, 7, true)
		if j % 2 == 0:
			k.bx("iron", x - 0.16, 0.0, 0.52 + 0.03 * j, x + 0.16, 0.10, 0.60 + 0.03 * j, 0.004)
	k.pop()
	_pipes(z, k, r)
	# the stokers' end of it: a bench, a kettle on the warm pipe, a game of dice, three cats who live here
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.sb("plank", 1.4, 0.38, 0.1, 5.2, 0.44, 0.52, 0.008)
		for x: float in [1.6, 5.0]:
			k.bx("plank", x - 0.04, 0.0, 0.14, x + 0.04, 0.39, 0.48, 0.0)
		for x: float in [2.0, 2.5, 4.4]:
			k.put(Craft.robe(k, "mu.gy", "mu.br", 1.0), Transform3D(Basis.IDENTITY, Vector3(x, 1.85, 0.10))))
	k.put(Parts.tray_table(k, 0.34, 0.42, "copr"), Transform3D(Basis.IDENTITY, Vector3(24.2, y, 5.9)))
	k.put(Parts.dish(k, "bread", 0.16, "terr"), Transform3D(Basis.IDENTITY, Vector3(24.1, y + 0.43, 5.85)))
	for q: Array in [[20.9, 5.4, 0, 0.4], [21.3, 0.2, 1, 2.2], [21.0, -1.0, 5, 4.0]]:
		k.put(Street._cat(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], y, q[1])))
	for q: Array in [[3.4, 3.8, 0.9], [4.2, -3.8, 1.8]]:
		Sets.hung(z, r, "glass", q[0], q[1], 5.7, 2.6, q[2], 7.5, {"role": {}, "glow": "g.oil", "key": "iron", "s": 0.9})
	# a barrow half unloaded, buckets, what was swept up
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(25.6, y, -2.4)))
	for s: float in [-0.36, 0.36]:
		k.tube("beam", PackedVector3Array([Vector3(-1.25, 0.72, s * 0.9), Vector3(-0.5, 0.52, s), Vector3(0.75, 0.42, s * 0.8)]), 0.032, 7, true)
		k.tube("beam", PackedVector3Array([Vector3(-0.45, 0.52, s), Vector3(-0.55, 0.0, s * 1.15)]), 0.028, 6, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(0.82, 0.30, -0.05)))
	k.lathe_z("beam", Vector3.ZERO, 0.30, 0.10, 20)
	k.lathe_z("iron", Vector3(0, 0, 0.10), 0.09, 0.02, 12)
	k.pop()
	k.bx("plank", -0.55, 0.50, -0.42, 0.50, 0.54, 0.42, 0.0)
	for s: float in [-0.42, 0.40]:
		k.bx("plank", -0.55, 0.54, s, 0.50, 0.86, s + 0.025, 0.0)
	k.sol_box(-0.6, 0.0, -0.45, 1.1, 0.8, 0.45)
	for j in 5:
		_logs_one(k, Vector3(-0.45 + 0.19 * j, 0.63 + 0.02 * (j % 2), 0.0), 0.085)
	k.pop()
	for q: Array in [[23.4, -5.6], [23.8, -5.2], [27.2, 5.2]]:
		k.put(_stool(k), Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3(q[0], y, q[1])))
	z.probe(Vector3(23.3, y + 2.6, 0.2), Vector3(13.4, 6, 15.6), {"interior": true, "box": true, "ambc": Color(0.5, 0.25, 0.12), "ambe": 0.05})
	z.thing({"id": "bath.beasts", "p": Vector3(19.4, y + 1.2, -3.5), "kind": "look"})
	z.thing({"id": "bath.fuel", "p": Vector3(28.6, y + 0.8, -4.4), "kind": "use"})
	z.thing({"id": "bath.valves", "p": Vector3(22.0, y + 1.4, -7.2), "kind": "use"})
	z.thing({"id": "bath.whistle", "p": Vector3(25.6, y + 1.7, -7.3), "kind": "use"})
	z.thing({"id": "bath.cats", "p": Vector3(21.2, y + 0.2, -0.4), "kind": "look"})


## a face in brick, as wide as a cart, its mouth the fire's door; on its back the boiler
static func _beast(z: Node3D, k: Cd, s: float) -> void:
	var mouth := PackedVector2Array()
	for j in 25:
		var a := PI * j / 24.0
		mouth.append(v2(cos(a) * 0.74, 0.62 + sin(a) * 0.62))
	mouth.append(v2(-0.66, 0.42))
	mouth.append(v2(0.66, 0.42))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 2.6)))
	k.skin("brkr", -1.75, 1.75, 0.0, 2.35, [mouth], 0.0)
	k.mould("iron", mouth, Cd.prof_flat(0.0, 0.16, 0.07, 0.012), true)
	k.bx("iron", -0.62, 0.42, -0.5, 0.62, 0.47, 0.10, 0.0)
	for j in 7:      # its teeth
		var x := -0.54 + 0.18 * j
		k.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(x, 1.20 - 0.55 * x * x, 0.03)))
		k.lathe("iron", PackedVector2Array([v2(0.055, 0.0), v2(0.035, 0.12), v2(0.0, 0.22)]), 8)
		k.pop()
	for e: float in [-1.0, 1.0]:      # its eyes are where one looks to see how it burns
		k.lathe_z("iron", Vector3(e * 0.78, 1.72, 0.0), 0.25, 0.05, 24)
		k.lathe_z("g.ember", Vector3(e * 0.78, 1.72, 0.05), 0.15, 0.012, 20)
		k.lathe_z("iron", Vector3(e * 0.78 - e * 0.02, 1.72, 0.062), 0.05, 0.012, 14)
		k.tube("copr", PackedVector3Array([Vector3(e * 1.02, 2.05, -0.05), Vector3(e * 1.35, 2.30, 0.12), Vector3(e * 1.62, 2.75, 0.10), Vector3(e * 1.50, 3.25, -0.10)]), [0.17, 0.14, 0.09, 0.015], 14, true)      # horns
		k.lathe_z("iron", Vector3(e * 0.20, 1.45, 0.0), 0.075, 0.03, 14)
	k.pop()
	# the fire itself, well back
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.55)))
	k.plate("g.flame", Cd.outline("round", 1.5, 1.35), 0.0)
	k.pop()
	k.bx("pt.bk", -0.80, 0.40, 1.5, -0.74, 1.4, 2.6, 0.0)
	k.bx("pt.bk", 0.74, 0.40, 1.5, 0.80, 1.4, 2.6, 0.0)
	for j in 6:
		k.push(Transform3D(Basis(Vector3.UP, 0.6 * sin(j * 2.0)) * Basis(Vector3.BACK, PI * 0.5), Vector3(-0.30 + 0.12 * j, 0.52 + 0.06 * (j % 3), 1.95 + 0.09 * (j % 2))))
		k.lathe("g.ember" if j % 2 else "pt.bk", PackedVector2Array([v2(0.0, -0.36), v2(0.055, -0.36), v2(0.055, 0.36), v2(0.0, 0.36)]), 9)
		k.pop()
	# its body: brick to the shoulder, then copper
	for e: float in [-1.0, 1.0]:
		k.quad("brkr", Vector3(e * 1.75, 0.0, 0.0), Vector3(e * 1.75, 0.0, 2.6), Vector3(e * 1.75, 2.35, 2.6), Vector3(e * 1.75, 2.35, 0.0), Vector3(e, 0, 0))
	k.flat("brkr", Cd.rect2(-1.75, 0.0, 1.75, 2.6), 2.35)
	k.sol_box(-1.75, 0.0, 0.0, 1.75, 2.35, 2.6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.35, 1.32)))
	k.lathe("copr", PackedVector2Array([v2(1.24, 0.0), v2(1.28, 0.08), v2(1.28, 0.62), v2(1.12, 1.12), v2(0.74, 1.52), v2(0.30, 1.70), v2(0.17, 1.74), v2(0.17, 3.7)]), 48)
	for h: float in [0.10, 0.56]:
		k.lathe("brass", PackedVector2Array([v2(1.282, h - 0.05), v2(1.31, h), v2(1.282, h + 0.05)]), 48)
		for j in 36:
			var a := TAU * j / 36
			k.ball("brass", Vector3(cos(a) * 1.30, h, sin(a) * 1.30), 0.020, 6)
	k.pop()
	if z != null:
		z.area((k.xf as Transform3D) * Vector3(0, 0.95, 2.35), (k.xf as Transform3D).basis.z, 1.2, 0.9, FIRE, 5.0 + 0.0 * s, 9.0, {"gi": 1.6, "fog": 0.8, "spec": 0.6})


static func _pipes(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:      # the north wall: six ways the hot water goes, a wheel to each, and the whistle
		k.tube("copr", PackedVector3Array([Vector3(-6.6, 2.7, 0.35), Vector3(3.4, 2.7, 0.35)]), 0.13, 16, true)
		for j in 6:
			var x := -5.6 + 1.25 * j
			var hue: String = ["cr", "or", "go", "tq", "bl", "wh"][j]
			k.tube("copr", PackedVector3Array([Vector3(x, 2.7, 0.35), Vector3(x, 1.75, 0.35), Vector3(x, 1.05, 0.35), Vector3(x, 0.55, 0.30), Vector3(x, 0.42, -0.05)]), 0.065, 12)
			k.ball("brass", Vector3(x, 1.40, 0.35), 0.105, 14)
			k.tube("brass", PackedVector3Array([Vector3(x, 1.40, 0.40), Vector3(x, 1.40, 0.56)]), 0.018, 8)
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.40, 0.56)))
			k.put(k.wheel_part("lq." + hue, 6, 0.10), Transform3D(Basis.from_scale(Vector3(0.20, 0.20, 0.20)), Vector3.ZERO))
			k.pop()
			k.lathe_z("gz." + hue, Vector3(x, 2.05, 0.42), 0.055, 0.02, 14)
		k.tube("brass", PackedVector3Array([Vector3(3.0, 2.8, 0.35), Vector3(3.0, 3.35, 0.35)]), 0.035, 10)
		k.push(Transform3D(Basis.IDENTITY, Vector3(3.0, 3.35, 0.35)))
		k.lathe("brass", PackedVector2Array([v2(0.09, 0.0), v2(0.11, 0.06), v2(0.05, 0.12), v2(0.05, 0.18), v2(0.10, 0.20), v2(0.11, 0.48), v2(0.05, 0.58), v2(0.0, 0.60)]), 20)
		k.pop()
		k.tube("iron", PackedVector3Array([Vector3(3.11, 3.45, 0.35), Vector3(3.40, 3.50, 0.40)]), 0.012, 6)
		k.tube("rope", PackedVector3Array([Vector3(3.38, 3.50, 0.40), Vector3(3.40, 1.75, 0.42)]), 0.009, 5)
		k.ball("lq.cr", Vector3(3.40, 1.70, 0.42), 0.045, 10))


static func _log(k: Cd, i: int) -> String:
	var nm := "bath_log_%d" % i
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe("bark.o", PackedVector2Array([v2(1.0, 0.0), v2(1.0, 1.0)]), 9)
		p.lathe("endg", PackedVector2Array([v2(1.0, 1.0), v2(0.0, 1.0)]), 9)
		p.pop()
	return nm


static func _logs_one(k: Cd, at: Vector3, r: float) -> void:
	k.put(_log(k, 0), Transform3D(Basis.IDENTITY.scaled(Vector3(r, r, 0.76)), at - Vector3(0, 0, 0.38)))


static func _logs(k: Cd, x0: float, x1: float, rng: RandomNumberGenerator) -> void:
	var y := 0.02
	while y < 1.35:
		var x := x0
		var rr := 0.10
		while x < x1 - 0.12:
			var q := rng.randf_range(0.075, 0.12)
			k.put(_log(k, rng.randi() % 3), Transform3D(Basis.IDENTITY.scaled(Vector3(q, q, 1.08)), Vector3(x + q, y + 0.10, 0.10 + rng.randf_range(-0.03, 0.03))))
			x += q * 1.92
		y += rr * 1.72


## a heap in a bin, from x0 to x1, high at the back
static func _heap(k: Cd, key: String, x0: float, x1: float, front: float, back: float, rough: float) -> void:
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		for j in 13:
			var u := j / 12.0
			row.append(Vector3(lerpf(x0, x1, u), lerpf(back, front, smoothstep(0.1, 1.0, t)) + rough * sin(u * 23.0 + i * 2.0) + 0.08 * sin(u * 5.0 + 1.0), 0.02 + 1.2 * t))
		rows.append(row)
	k.sheet(key, rows, false, -1.0)
