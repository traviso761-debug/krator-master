extends RefCounted
## THE GRAND BATH (2026-12-24; made new 2026-12-25, PLAN.md 2a). Seven rooms, one quiet image to each; this file has the first and the hottest, cd_bath_rooms.gd the others.
## Here: a hall under a sky of linen, a hundred and fifty lengths of it on twelve lines, all at one height, and the day comes down through them; and a dome of glass stars
## whose light goes round the walls as the day does, and tells the hour there. Everybody in the citadel comes here by turns, and all robes hang on pegs of one height.
## Chord: white lime, grey stone and black, undyed linen, dark bronze. Axes: the zone's own (172, 0, 120): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Old := preload("res://citadel/cd_old.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Other := preload("res://citadel/cd_bath_rooms.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(0.91, 0.965, 1.0)
const HOT := Vector2(7.0, 0.2)           # the hot room's middle ...
const SPRING := 7.0                      # ... where its dome begins, how wide it is and how high
const DR := 7.6
const DH := 6.8
const BATHER := 1.117                    # how far down from the crown the Bathers' Star sits (due north): on the longest day it lies at noon on the navel
const LIME := "lime.w"
const GREY := "mb.#7c8082"
const SLATE := "mb.#3d454b"
const WOOD := "wd.#8a806c"
const CLOTH := "mu.#c4bba8"
const DOOR := {"head": "round", "n": 16, "orders": [[0.14, -0.05, "slab"], [0.06, 0.04, "slab"]], "rev": "slab", "sill": "slab"}
const LINES := 9.16                      # how high the lines are ...
const LONG := 2.10                       # ... and how long what hangs on them


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_dress(z)
	_hot(z)
	Other.build(z)
	z.bounce(Vector3(-21.0, 9.4, -6.6), Vector3(15.4, 20.0, 30.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-7.4, 3.2, -7.0), Vector3(11.6, 7.2, 29.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(7.4, 7.2, -6.8), Vector3(18.4, 15.2, 31.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(23.3, 1.4, 0.2), Vector3(13.8, 6.6, 16.2), {"sub": 1, "interior": true, "energy": 0.8, "prop": 0.6})
	z.set_meta("airs", [{"box": AABB(Vector3(-1.4, -0.4, -8.2), Vector3(16.8, 15.0, 16.8)), "exp": 1.2, "fog": 16.0}, {"box": AABB(Vector3(-12.8, -0.4, -7.0), Vector3(10.6, 6.6, 14.4)), "exp": 1.3, "fog": 5.0},
		{"box": AABB(Vector3(-0.8, -1.4, -22.2), Vector3(17.0, 11.0, 13.0)), "exp": 1.2, "fog": 2.0}, {"box": AABB(Vector3(16.4, -1.8, -7.8), Vector3(13.8, 6.6, 16.2)), "exp": 1.15, "fog": 5.0}])
	z.set_meta("start", [Vector3(-26.6, 0.05, 0.4), -90.0])


# ------------------------------------------------------------------ the undressing hall
static func _dress(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "bath.dress", {
		"bands": [[0.0, 0.16, SLATE], [0.16, 1.32, GREY], [1.32, 1.42, "slab", 0.025], [1.42, 99.0, LIME]],
		"door": {"g": DOOR},
		"wall": [{"what": "blind", "w": 2.5, "h": 7.3, "y": 3.7, "head": "persian", "n": 14, "gap": 0.72, "orders": [], "rev": LIME, "deep": 0.36, "fill": LIME, "fill_d": 0.35, "sill": "slab"}],
		"corn": {"steps": [LIME], "n": 3, "dx": 0.16, "dy": 0.16},
		"ceil": {"k": "dome", "r": 5.3, "soffit": LIME, "ring": [LIME], "edge": LIME, "tiers": 3, "hi": 0.36, "out": 0.24, "drum": 1.7, "dkey": LIME, "gold": "bron", "glass": "gl.frost", "panes": 16, "keys": [LIME], "gores": 24, "h": 3.0, "rib": LIME, "rw": 0.03, "eye": "bron", "eye_r": 0.34}})
	Other.slabs(k, "slab.g", r["poly"], 1.30, 2.60, 0.0, 3, {"from": v2(-21.65, -1.1)})
	k.sol_floor(r["poly"], 0.0)
	# the day comes in by the drum, over the linen, and down through it
	z.area(Vector3(-21, 14.0, 0.2), Vector3(0, -1, 0), 9.5, 9.5, DAY, 0.36, 11.0, {"role": "day", "gi": 1.0, "fog": 0.6, "spec": 0.1})
	z.area(Vector3(-21, 6.7, 0.2), Vector3(0, -1, 0), 8.0, 9.4, Color(0.95, 0.975, 1.0), 0.20, 7.6, {"role": "day", "gi": 0.6, "fog": 0.6, "spec": 0.12})
	z.area(Vector3(-21, 11.9, 0.2), Vector3(0, 1, 0), 8.4, 8.4, DAY, 0.34, 7.0, {"role": "day", "gi": 0.8, "fog": 0.0, "spec": 0.0})      # (and the dome over it has all of it)
	# ... and at night four lamps burn up there, where nobody sees them
	z.area(Vector3(-21, 12.4, 0.2), Vector3(0, -1, 0), 9.0, 10.0, TALLOW, 0.075, 12.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.5, "spec": 0.0})
	z.area(Vector3(-21, 6.7, 0.2), Vector3(0, -1, 0), 8.0, 9.4, TALLOW, 0.060, 7.6, {"role": "eve", "by": 0.0, "gi": 0.6, "fog": 0.5, "spec": 0.0})
	z.area(Vector3(-21, 11.9, 0.2), Vector3(0, 1, 0), 8.4, 8.4, TALLOW, 0.05, 7.0, {"role": "eve", "by": 0.0, "gi": 0.5, "fog": 0.0, "spec": 0.0})
	_linen(z)
	_rolls(z, r)
	_gallery(z, r)
	_pegs(z, r)
	_font(z)
	# the keeper of the pegs, and what he keeps
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-26.9, 0, -4.3)))
	k.sb(WOOD, -1.1, 0.0, -0.32, 1.1, 0.96, 0.32, 0.01)
	k.bx("slab", -1.16, 0.96, -0.38, 1.16, 1.01, 0.38, 0.012)
	for j in 6:
		k.bx(WOOD, -1.0 + 0.345 * j, 0.14, 0.32, -0.725 + 0.345 * j, 0.82, 0.332, 0.004, "n")
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(-0.8, 1.01, 0.1)))
	for j in 9:      # the counters one gets for one's clothes: bone, with a hole to wear them round the neck
		k.lathe_at("pt.#b5a98e", v2(0.25 + 0.075 * (j % 3), -0.08 + 0.08 * (j / 3)), PackedVector2Array([v2(0.026, 1.01), v2(0.026, 1.022), v2(0.0, 1.022)]), 10)
	k.pop()
	z.omni(Vector3(-26.7, 1.42, -3.5), TALLOW, 0.32, 4.0, {"gi": 0.6, "fog": 0.3, "flick": 0.2, "spec": 0.3})
	k.sol_box(-27.4, 0.0, -5.5, -26.4, 1.0, -3.1)
	Sets.on(z, r, 3, func(_L: float) -> void:      # his board: sixty pegs, a counter on each that nobody has
		k.bx(WOOD, 2.6, 1.55, 0.0, 6.3, 2.95, 0.05, 0.01)
		k.mould("bron", Cd.moved(Cd.outline("flat", 3.56, 1.26), v2(4.45, 1.62)), Cd.prof_flat(0.0, 0.03, 0.062, 0.006), true)
		for i in 12:
			for j in 5:
				var p := Vector3(2.88 + 0.285 * i, 1.76 + 0.235 * j, 0.05)
				k.tube("bron", PackedVector3Array([p, p + Vector3(0, 0.012, 0.055)]), 0.007, 6, true)
				if (i * 7 + j * 5) % 11 > 3:
					k.lathe_z("pt.#b5a98e", p + Vector3(0, -0.042, 0.018), 0.034, 0.008, 12))
	_flies(z, r)
	for q: Array in [[-13.95, -4.4], [-13.95, 4.6], [-28.0, -6.7], [-28.0, 2.6]]:      # lamps in the walls, each on its stone
		var e := 1.0 if float(q[0]) < -20.0 else -1.0
		var c := Vector3(-27.95 if e > 0.0 else -14.05, 2.42, q[1])
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), c))
		k.bx("slab", -0.12, -0.04, -0.06, 0.12, 0.0, 0.17, 0.010)
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.07)))
		k.put(Parts.soot(k, false, 1.3), Transform3D(Basis.IDENTITY, Vector3(0, 0.10, -0.038)))
		k.pop()
		z.omni(c + Vector3(0.4 * e, 0.18, 0), TALLOW, 0.80, 9.0, {"role": "eve", "by": 0.12, "gi": 1.2, "fog": 0.5, "flick": 0.2, "spec": 0.3})
	# where one sits to be dry and talk: two long stones along the litter's way
	for x: float in [-18.2, -23.6]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 3.5)))
		k.sb("slab", -1.9, 0.0, -0.72, 1.9, 0.34, 0.72, 0.014)
		k.bx(SLATE, -1.93, 0.0, -0.75, 1.93, 0.06, 0.75, 0.0, "b")
		k.put(Other.pad(k, CLOTH, 3.72, 1.36, 0.12), Transform3D(Basis.IDENTITY, Vector3(0, 0.34, 0)))
		for j in 3:
			k.put(Parts.bolster(k, "mu.#aaa18d", 0.12, 1.14, "mu.#aaa18d"), Transform3D(Basis(Vector3.UP, 0.02 * sin(j * 3.0 + x)), Vector3(-1.22 + 1.22 * j, 0.575, 0.0)))
		k.pop()
		k.put(Other.hamper(k), Transform3D(Basis(Vector3.UP, x), Vector3(x + 2.42, 0.0, 3.4)))
		k.sol_cyl(Vector3(x + 2.42, 0.0, 3.4), 0.36, 0.62)
	for q: Array in [[-27.2, -2.0], [-14.9, -2.05]]:
		Sets.pot(z, r, "paddle.d", float(q[0]) + 21.0, float(q[1]) - 0.2, 0.55, "cu.#55514a", "cu.#55514a", 1.1)
	_clogs(z)
	z.probe(Vector3(-21, 3.4, 0.2), Vector3(14.0, 13.0, 15.6), {"interior": true, "box": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "bath.linen", "p": Vector3(-21, 7.6, 0.2), "kind": "look", "reach": 9.0})
	z.thing({"id": "bath.rolls", "p": Vector3(-17.4, 1.4, -7.3), "kind": "take"})
	z.thing({"id": "bath.board", "p": Vector3(-27.6, 2.1, -4.3), "kind": "read"})


## thirty pairs of them by the door, for whoever goes on into the wet
static func _clogs(z: Node3D) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 3:
		for j in 10:
			if rng.randf() < 0.12:
				continue
			k.put(Other.clogs(k), Transform3D(Basis(Vector3.UP, -PI * 0.5 + rng.randf_range(-0.2, 0.2)), Vector3(-14.55 - 0.32 * i, 0.0, -4.9 + 0.29 * j)))


## one length of linen, a pace wide, from three pegs of its line: v picks its weaver, and how it hangs
static func _length(k: Cd, v: int) -> String:
	var nm := "bath_linen_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var s := v * 1.7
	Parts.cloth(p, "tow.%d" % [0, 1, 2, 3, 0, 4, 1, 3, 0, 2][v % 10], 1.10, LONG, 14, 16, func(u: float, w: float) -> Vector3:
		var q := u - 0.5
		var sag := 0.030 * (1.0 - absf(sin(u * TAU))) * (1.0 - w)
		return Vector3(q * (1.10 - 0.05 * w), -sag - LONG * w, 0.034 * sin(u * 10.0 + s) * (0.2 + w) + 0.045 * w * sin(u * 4.4 + s * 2.0)), true, true)
	for e: float in [-0.53, 0.0, 0.53]:
		p.bx(WOOD, e - 0.012, -0.05, -0.014, e + 0.012, 0.045, 0.014, 0.0)
	return nm


## the sky of it: twelve lines, thirteen lengths on each, every hem at the height of every other
static func _linen(z: Node3D) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for i in 12:
		var x := _line_x(i)
		var line := PackedVector3Array()
		for j in 15:
			var u := j / 14.0
			line.append(Vector3(x, LINES - 0.36 * u * (1.0 - u), -7.55 + 15.5 * u))
		k.tube("rope", line, 0.012, 5)
		for e: float in [-7.55, 7.95]:      # the wheel each line runs over
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x - 0.03, LINES - 0.08, e)))
			k.lathe_z("bron", Vector3.ZERO, 0.09, 0.06, 14)
			k.pop()
		for j in 13:
			var zz := -6.72 + 1.145 * j + rng.randf_range(-0.012, 0.012)
			if rng.randf() < 0.055:
				continue
			var u := (zz + 7.55) / 15.5
			k.put(_length(k, rng.randi() % 10), Transform3D(Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.045, 0.045) + (PI if rng.randf() < 0.5 else 0.0)), Vector3(x, LINES - 0.36 * u * (1.0 - u), zz)))


static func _line_x(i: int) -> float:
	return -26.35 + 0.97 * i


## a wall of rolled linen: three hundred spirals
static func _rolls(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	for c in 2:
		var p := k.piece("bath_roll%d" % c, 60.0)
		var key: String = [CLOTH, "mu.#a99f8a"][c]
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		var turns := 3.6 - 0.5 * c
		for j in 53:
			var t := j / 52.0
			var th := t * TAU * turns
			var R := 0.130 * (1.0 - 0.93 * t)
			a.append(Vector3(cos(th) * R, sin(th) * R, 0.0))
			b.append(Vector3(cos(th) * maxf(0.0, R - 0.130 * 0.93 / turns * 0.70), sin(th) * maxf(0.0, R - 0.130 * 0.93 / turns * 0.70), 0.004))
		p.sheet(key, [a, b], false, 1.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([v2(0.130, -0.24), v2(0.130, 0.0)]), 20)
		p.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	Sets.on(z, r, 0, func(L: float) -> void:
		for e: float in [-1.0, 1.0]:
			var x0 := 1.42 if e > 0.0 else -L * 0.5 + 0.12
			var x1 := L * 0.5 - 0.12 if e > 0.0 else -1.42
			var n := roundi((x1 - x0) / 0.30)
			var w := (x1 - x0) / n
			k.quad("pt.#2a251e", Vector3(x0, 0.42, 0.02), Vector3(x1, 0.42, 0.02), Vector3(x1, 3.16, 0.02), Vector3(x0, 3.16, 0.02), Vector3(0, 0, 1))
			k.bx(WOOD, x0 - 0.05, 0.36, 0.0, x1 + 0.05, 0.42, 0.40, 0.006)
			for i in n + 1:
				k.bx(WOOD, x0 + w * i - 0.010, 0.42, 0.02, x0 + w * i + 0.010, 3.16, 0.34, 0.0, "tb")
			for j in 10:
				k.bx(WOOD, x0, 0.42 + 0.30 * j - 0.010 + (0.02 if j == 0 else 0.0), 0.02, x1, 0.42 + 0.30 * j + 0.010 + (0.02 if j == 0 else 0.0), 0.345, 0.0)
			k.bx(WOOD, x0 - 0.07, 3.16, 0.0, x1 + 0.07, 3.24, 0.42, 0.01)
			k.sol_box(x0, 0.0, 0.0, x1, 3.2, 0.40)
			k.bx("slab", x0 - 0.05, 0.0, 0.0, x1 + 0.05, 0.36, 0.52, 0.012)      # a step to sit on, and to reach the top ones from
			for i in n:
				for j in 9:
					if rng.randf() < 0.10:
						continue
					k.put("bath_roll%d" % int(rng.randf() < 0.3), Transform3D(Basis(Vector3.BACK, rng.randf() * TAU), Vector3(x0 + w * (i + 0.5), 0.42 + 0.30 * j + 0.148, 0.27 + rng.randf() * 0.05))))


## a rail of plain uprights along x
static func _rail(k: Cd, x0: float, x1: float, y: float, zz: float) -> void:
	k.bx(WOOD, x0, y + 0.92, zz - 0.035, x1, y + 0.975, zz + 0.035, 0.012)
	k.bx(WOOD, x0, y + 0.08, zz - 0.022, x1, y + 0.13, zz + 0.022, 0.0)
	var n := maxi(1, roundi((x1 - x0) / 0.125))
	for j in range(1, n):
		var x := lerpf(x0, x1, float(j) / n)
		k.bx(WOOD, x - 0.013, y + 0.13, zz - 0.013, x + 0.013, y + 0.92, zz + 0.013, 0.0, "tb")
	var m := maxi(1, roundi((x1 - x0) / 1.75))
	for j in m + 1:
		var x := lerpf(x0, x1, float(j) / m)
		k.bx(WOOD, x - 0.04, y, zz - 0.04, x + 0.04, y + 1.03, zz + 0.04, 0.008, "b")
	k.sol_box(x0, y, zz - 0.05, x1, y + 1.0, zz + 0.05)


## the gallery along the south wall: below it and upon it the places where one undresses
static func _gallery(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	const Y := 3.4
	const Z0 := 5.6
	var hole := Cd.rect2(-26.75, 6.86, -21.6, 8.0)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-28.0, Z0, -14.0, 8.0), [hole]):
		k.flat("scrub", q, Y)
		k.flat(WOOD, q, Y - 0.16, false)
		k.sol_floor(q, Y, 0.16)
	k.bx(WOOD, -28.0, Y - 0.30, Z0 - 0.06, -14.0, Y + 0.004, Z0 + 0.10, 0.012)
	k.bx(WOOD, -26.75, Y - 0.18, 6.80, -21.6, Y + 0.004, 6.86, 0.0)
	for x: float in [-27.7, -23.7, -19.75, -14.3]:      # its posts: a stone foot, an arm to either side
		k.bx("slab", x - 0.13, 0.0, Z0 - 0.09, x + 0.13, 0.16, Z0 + 0.17, 0.016, "b")
		k.bx(WOOD, x - 0.085, 0.16, Z0 - 0.045, x + 0.085, Y - 0.30, Z0 + 0.125, 0.026, "tb")
		for s: float in [-1.0, 1.0]:
			if absf(x + s * 0.5 + 21.0) < 7.0:
				k.tube(WOOD, PackedVector3Array([Vector3(x + s * 0.06, Y - 0.86, Z0 + 0.04), Vector3(x + s * 0.50, Y - 0.32, Z0 + 0.04)]), 0.042, 4)
		k.sol_box(x - 0.1, 0.0, Z0 - 0.06, x + 0.1, Y, Z0 + 0.14)
	Sets.flight(z, Vector3(-21.6, Y, 7.42), v2(-1, 0), 1.04, Y, 5.8, {"key": "scrub", "nose": WOOD, "open": true, "soffit": WOOD, "rail": "bron", "sides": [1.0]})
	_rail(k, -27.96, -14.04, Y, Z0 + 0.06)
	_rail(k, -26.7, -21.7, Y, 6.80)
	# the places: three below, three above
	for up in 2:
		var y := Y * up
		var zf := 5.86 if up == 0 else 6.92
		var h := 2.75 if up == 0 else 2.45
		var x0 := -21.2 if up == 0 else -20.4
		var w := (-14.02 - x0) / 3.0
		for j in 4:
			var x := x0 + w * j
			k.sb(WOOD, x - 0.04, y + 0.005, zf, x + 0.04, y + h, 7.99, 0.006)
			k.bx(WOOD, x - 0.06, y + 0.005, zf - 0.07, x + 0.06, y + h + 0.10, zf + 0.03, 0.012)
		k.bx(WOOD, x0, y + h - 0.02, zf - 0.05, -14.02, y + h + 0.10, zf + 0.02, 0.01)
		if up == 1:
			k.bx(WOOD, x0, y + h + 0.0, zf, -14.02, y + h + 0.04, 7.99, 0.0)
		for j in 3:
			var x := x0 + w * (j + 0.5)
			var open := (j + up) % 3 != 1
			k.put(_curtain(k, w - 0.10, h - 0.10, open), Transform3D(Basis(Vector3.UP, PI if (j + up) % 2 else 0.0), Vector3(x, y, zf + 0.06)))
			# a bench, a glass, a peg or two
			var d := 7.98 - zf
			k.sb(WOOD, x - w * 0.5 + 0.05, y + 0.40, 7.98 - minf(0.55, d * 0.5), x + w * 0.5 - 0.05, y + 0.45, 7.98, 0.008)
			k.put(Parts.cushion(k, CLOTH, 0.6, 0.44, 0.10, CLOTH), Transform3D(Basis(Vector3.UP, 0.1 * j), Vector3(x - 0.3, y + 0.45, 7.72)))
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x + 0.45, y + 1.25, 7.985)))
			k.plate("mi", Cd.outline("round", 0.42, 0.72, 10), 0.012, {"pic": false})
			k.mould("bron", Cd.outline("round", 0.42, 0.72, 10), Cd.prof_flat(0.0, 0.030, 0.026, 0.006), true)
			k.pop()
			if up == 1 or j == 2:
				z.omni(Vector3(x, y + 1.35, 7.45), TALLOW, 0.24, 3.6, {"gi": 0.5, "fog": 0.2, "flick": 0.2, "spec": 0.3})
				k.bx("slab", x - 0.12, y + 1.16, 7.84, x + 0.12, y + 1.19, 7.99, 0.004)
				k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(x, y + 1.19, 7.91)))
	# under the stair a cupboard, with the brooms
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-22.4, 0, 6.88)))
	k.bx(WOOD, -0.85, 0.0, 0.0, 0.55, 2.2, 0.03, 0.006)
	k.bx(WOOD, -0.55, 0.06, 0.03, 0.15, 1.95, 0.05, 0.006)
	k.ball("bron", Vector3(0.06, 1.0, 0.07), 0.025, 10)
	k.pop()
	z.thing({"id": "bath.place", "p": Vector3(-20.0, 0.8, 6.8), "kind": "sit"})
	r["gallery"] = Y


## a plain curtain on rings, w wide and h high: drawn, or pushed to its left. Its foot is at y 0
static func _curtain(k: Cd, w: float, h: float, open: bool) -> String:
	var nm := "bath_curtain_%d_%d_%d" % [int(w * 100), int(h * 100), int(open)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.tube("bron", PackedVector3Array([Vector3(-w * 0.5, h, 0), Vector3(w * 0.5, h, 0)]), 0.013, 8, true)
	var W := 0.40 if open else w - 0.03
	var folds := 8 if open else roundi(w / 0.19)
	var deep := 0.092 if open else 0.036
	var f := func(u: float, v: float) -> Vector3:
		var full := 0.55 + 0.45 * smoothstep(0.0, 0.35, v)
		var a := u * folds * TAU
		var lean := 0.06 * sin(PI * v) if open else 0.0      # (pushed aside it bellies a little)
		return Vector3(-w * 0.5 + 0.02 + W * u + lean * u + 0.014 * sin(a * 2.0 + 0.6) * full, h - 0.045 - (h - 0.075 - 0.010 * sin(a + u * 5.0)) * v, deep * full * (sin(a) + 0.22 * sin(a * 0.5 + 1.3) + 0.10 * sin(v * 5.0 + u * 11.0)))
	Parts.cloth(p, "tow.3", w * 1.5, h - 0.08, folds * 10, 14, f, true, true)
	for j in folds + 1:
		var x := -w * 0.5 + 0.02 + W * j / folds
		var ring := PackedVector3Array()
		for i in 9:
			var a := TAU * i / 8.0
			ring.append(Vector3(x, h + cos(a) * 0.024 - 0.008, sin(a) * 0.024))
		p.tube("bron", ring, 0.0035, 4)
	return nm


## the pegs, all of one height. From the door: the kitchens', the guard's, the clerks', the court's; and at the end of them one robe on four
static func _pegs(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var kinds := [["wo.#6b6252", "wo.#4a4337"], ["wo.#3c3830", "wo.#2a2722"], ["wo.#2b3040", "wo.#20242f"], ["wo.#574b3b", "wo.#3a3229"], ["mu.#a69c88", "mu.#8b8270"], ["wo.#23211e", "wo.#3c3830"], ["da.#3a4246", "wo.#20242f"], ["wo.#4b2a22", "wo.#2c1a16"], ["wo.#6f6a5d", "wo.#574b3b"], ["wo.#33373a", "wo.#22252a"]]
	Sets.on(z, r, 1, func(L: float) -> void:
		for q: Array in [[-L * 0.5 + 0.5, -1.72], [1.72, 5.5 - 0.2]]:
			var x0: float = q[0]
			var x1: float = q[1]
			k.bx(WOOD, x0, 1.70, 0.0, x1, 1.86, 0.035, 0.008)
			k.bx("slab", x0, 0.0, 0.0, x1, 0.42, 0.42, 0.012)      # a stone step under them, with everybody's shoes
			k.sol_box(x0, 0.0, 0.0, x1, 0.42, 0.42)
			var n := roundi((x1 - x0) / 0.42)
			for j in n:
				var x := x0 + (x1 - x0) * (j + 0.5) / n
				k.tube("bron", PackedVector3Array([Vector3(x, 1.78, 0.03), Vector3(x, 1.77, 0.13), Vector3(x, 1.82, 0.16)]), 0.009, 7, true)
				if x0 > 0.0 and j >= 2 and j <= 5:      # his: it needs four
					if j == 4:
						k.put(Craft.robe(k, "da.#26292c", "da.#7d6a43", 1.34), Transform3D(Basis.from_scale(Vector3(2.7, 0.98, 1.7)), Vector3(x - (x1 - x0) * 0.5 / n, 1.80, 0.20)))
					continue
				if (j * 5 + roundi(x0 * 3.0)) % 7 == 3:
					continue
				var c: Array = kinds[(j * 3 + (0 if x0 < 0.0 else 5)) % kinds.size()]
				k.put(Craft.robe(k, c[0], c[1], 1.22 - 0.05 * (j % 3)), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.0)), Vector3(x, 1.77, 0.15)))
				for s: float in [-1.0, 1.0]:
					k.put(Homes._shoes(k, (j * 5) % 6), Transform3D(Basis(Vector3.UP, 0.10 * sin(j * 3.0 + s)), Vector3(x + s * 0.058, 0.42, 0.22))))
	z.thing({"id": "bath.pegs", "p": Vector3(-14.4, 1.4, 4.0), "kind": "look"})


## the lines come down to a rail by the door, as sails do: a pin for each, and which it is in pips
static func _flies(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	Sets.on(z, r, 3, func(_L: float) -> void:
		k.bx(WOOD, -5.32, 1.02, 0.02, -1.86, 1.14, 0.16, 0.012)
		k.bx(WOOD, -5.32, 0.62, 0.02, -1.86, 0.70, 0.10, 0.012)
		for j in 12:
			var x := -5.16 + 0.286 * j
			k.tube("bron", PackedVector3Array([Vector3(x, 0.86, 0.10), Vector3(x, 1.30, 0.10)]), 0.013, 8, true)
			k.ball("bron", Vector3(x, 1.32, 0.10), 0.024, 8)
			var up := 11.35 + 0.05 * j      # up the wall, round by the corner, along to its own line and down to the wheel
			k.tube("rope", PackedVector3Array([Vector3(x, 1.16, 0.135), Vector3(x, 3.0, 0.09), Vector3(x, up, 0.08), Vector3(-7.74, up, 0.08), Vector3(-7.74, up, 28.0 + _line_x(j)), Vector3(-7.74, LINES - 0.02, 28.0 + _line_x(j))]), 0.011, 5)
			for i in 3:      # what is left over, in a coil on its pin
				k.tube("rope", PackedVector3Array([Vector3(x - 0.05, 1.24, 0.125), Vector3(x - 0.085, 0.95, 0.15 + 0.01 * i), Vector3(x - 0.02, 0.70 - 0.05 * i, 0.16), Vector3(x + 0.07, 0.95, 0.15 + 0.01 * i), Vector3(x + 0.04, 1.24, 0.125)]), 0.010, 5)
			for i in j + 1:
				k.lathe_z("bron", Vector3(x - 0.09 + 0.045 * (i % 5), 1.66 - 0.045 * (i / 5), 0.0), 0.014, 0.008, 8))
	z.thing({"id": "bath.lines", "p": Vector3(-27.6, 1.3, 3.8), "kind": "use"})


## where one washes one's feet: a drum of black stone so full that the water stands on it like a lid and goes down its sides without a sound
static func _font(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector3(-21.0, 0.0, -2.7)
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe("wa.sheet", PackedVector2Array([v2(1.150, 0.0), v2(1.105, 0.44), v2(1.095, 0.490), v2(1.070, 0.512), v2(1.040, 0.516)]), 72)
	k.flat("wa.brim", Cd.ring(72, 1.042), 0.516)
	k.lathe("void", PackedVector2Array([v2(1.235, 0.0015), v2(1.140, 0.0015)]), 72)      # a slot round its foot takes it away
	k.lathe(SLATE, PackedVector2Array([v2(1.50, 0.0), v2(1.49, 0.012), v2(1.235, 0.012), v2(1.225, 0.0)]), 72)
	k.pop()
	k.sol_cyl(c, 1.12, 0.52)
	z.thing({"id": "bath.font", "p": c + Vector3(0, 0.6, 0), "kind": "use"})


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
	var alcove := {"x": 0.0, "y": 0.44, "w": 2.5, "h": 3.2, "head": "persian", "n": 10, "orders": [[0.14, -0.05, "slab"], [0.06, 0.04, "slab"]], "sill": "slab",
		"niche": {"back": "ta.wh", "hood": ["ta.wh", LIME], "edge": LIME, "deep": 0.85, "floor": "slab", "tiers": 5}}
	var r := Rooms.dress(z, "bath.hot", {"wall_h": 6.92,
		"bands": [[0.0, 0.18, SLATE], [0.18, 6.92, "hotm", 0.0, v2(1.66, 2.25)]], "door": {"g": DOOR, "h": DOOR}, "wall": [],
		"corn": {"honey": ["st.wh", "ta.wh"], "edge": "st.wh", "tiers": 2, "hi": 0.36, "out": 0.17}},
		{"more": {0: [alcove], 5: [alcove], 7: [alcove]}})
	Other.slabs(k, "hotm", r["poly"], 1.25, 2.5, 0.0, 9, {"holes": [Cd.ring(48, 2.30, HOT)], "from": HOT - v2(0.625, 1.25), "joint": 0.004, "under": "pt.#4a463e"})
	k.sol_floor(r["poly"], 0.0)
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
	z.stars("Star", list, {"mid": HOT, "floor": 0.0, "n": 8, "ap": 8.0, "turn": 0.0, "top": SPRING + DH}, {"air": 0.17, "spot": 0.72, "breath": 0.10})
	z.area(Vector3(HOT.x, 12.2, HOT.y), Vector3(0, -1, 0), 6.0, 6.0, Color(0.92, 0.97, 1.0), 0.26, 13.0, {"role": "day", "gi": 1.3, "fog": 0.9, "spec": 0.4})
	_navel(z)
	_hours(z)
	# in three of its walls somewhere to wash, with a basin and a cock; on the furnace's side a hand to knock with
	for j: int in [0, 5, 7]:
		Sets.on(z, r, j, func(_L: float) -> void:
			k.put(_basin(k), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.44, -0.44)))
			k.sb("slab", -1.35, 0.0, 0.0, 1.35, 0.22, 0.42, 0.012)
			for s: float in [-0.75, 0.8]:
				k.put(Other.stool(k), Transform3D(Basis.IDENTITY, Vector3(s, 0.0, 0.95)))
			for s: float in [-2.15, 2.15]:
				k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D(Basis.IDENTITY, Vector3(s, 2.3, 0.0))))
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.lathe_z("bron", Vector3(2.55, 1.30, 0.0), 0.11, 0.012, 20)
		k.tube("bron", PackedVector3Array([Vector3(2.55, 1.44, 0.02), Vector3(2.55, 1.42, 0.07), Vector3(2.55, 1.34, 0.085), Vector3(2.55, 1.24, 0.07)]), [0.016, 0.02, 0.028, 0.034], 10, true)
		for q in 4:
			k.tube("bron", PackedVector3Array([Vector3(2.526 + 0.016 * q, 1.25, 0.075), Vector3(2.524 + 0.017 * q, 1.20, 0.085), Vector3(2.527 + 0.015 * q, 1.165, 0.06)]), [0.009, 0.009, 0.007], 6, true))
	for j in 4:      # and where there is no basin, four lamps stand in the corners
		var a := PI * (j * 2 + 1) / 8.0
		var in_ := HOT + Vector2.from_angle(a) * 7.95
		k.put(Other.stem(k, 1.35), Transform3D(Basis(Vector3.UP, -a), Vector3(in_.x, 0.0, in_.y)))
		k.sol_cyl(Vector3(in_.x, 0, in_.y), 0.13, 1.35)
		z.omni(Vector3(in_.x, 1.62, in_.y), TALLOW, 0.62, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.8, "flick": 0.15, "size": 0.02, "spec": 0.3})
	for q: Array in [[14.1, 0.2], [3.0, -6.0], [11.0, -6.0]]:
		z.omni(Vector3(q[0], 2.75, q[1]), TALLOW, 0.55, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.8})
	for q: Array in [[6.0, -0.6], [9.0, 1.4]]:
		Garden.steam(z, Vector3(q[0], 1.2, q[1]), 2.8, {"n": 14, "size": 3.4, "up": 0.30, "a": 0.055, "life": 9.0, "far": 40.0})
	z.probe(Vector3(HOT.x, 3.0, HOT.y), Vector3(16, 13.8, 16), {"interior": true, "box": true, "off": Vector3(0, 0.0, -3.2)})
	z.thing({"id": "bath.stars", "p": Vector3(7.0, 6.0, 0.2), "kind": "look", "reach": 8.0})
	z.thing({"id": "bath.hours", "p": Vector3(7.0, 1.6, 8.1), "kind": "read", "reach": 3.0})
	z.thing({"id": "bath.navel", "p": Vector3(7.0, 0.6, 1.8), "kind": "sit"})
	z.thing({"id": "bath.knock", "p": Vector3(14.9, 1.3, 2.75), "kind": "use"})


const TINT := {"wh": Color(1.0, 0.97, 0.92), "go": Color(1.0, 0.91, 0.74), "ro": Color(1.0, 0.88, 0.80), "aq": Color(0.78, 0.95, 0.88), "sk": Color(0.78, 0.89, 1.0), "am": Color(1.0, 0.42, 0.04)}      # the glass is what glass was: green, blue or honey according to the sand it came from. One was coloured on purpose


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
	k.lathe(SLATE, PackedVector2Array([v2(2.36, 0.0), v2(2.36, 0.10), v2(2.26, 0.13), v2(2.10, 0.13)]), 72)
	k.flat("pt.#14110e", Cd.ring(48, 2.34), 0.02, true)
	k.lathe("hotm", PackedVector2Array([v2(2.14, 0.13), v2(2.14, 0.33), v2(2.22, 0.40)]), 72)
	k.lathe("hotm", top, 72)
	k.lathe("bron", PackedVector2Array([v2(0.105, 0.462), v2(0.095, 0.470), v2(0.080, 0.462)]), 24)
	k.sol_cyl(Vector3.ZERO, 2.25, 0.46)
	for arm in 8:
		var a := PackedVector3Array()
		var ns := PackedVector3Array()
		for j in 34:
			var R := lerpf(7.45, 2.42, j / 33.0)
			var th := -PI * 0.5 + TAU * arm / 8 + 0.20 * (asin(R / DR) - 0.20) / 0.172
			a.append(Vector3(cos(th) * R, 0.004, sin(th) * R))
			ns.append(Vector3.UP)
		k.strap(SLATE, a, ns, 0.13, 0.004)
		var b := PackedVector3Array()
		var nb := PackedVector3Array()
		for j in 22:
			var R := lerpf(2.12, 0.20, j / 21.0)
			var th := -PI * 0.5 + TAU * arm / 8 + 0.20 * (asin(R / DR) - 0.20) / 0.172 + 1.1 * (1.0 - R / 2.12)
			b.append(Vector3(cos(th) * R, 0.404 + 0.17 * (1.0 - pow(R / 2.22, 2.0)) - 0.13 * exp(-pow(R / 0.16, 2.0)), sin(th) * R))
			nb.append(Vector3(cos(th) * R * 0.07, 1.0, sin(th) * R * 0.07).normalized())
		k.strap(SLATE, b, nb, 0.055, 0.003)
	# under every star of the arms its place on the floor, in brass
	for q: Array in stars():
		var R := DR * sin(float(q[0]))
		if R < 2.7 or R > 7.4:
			continue
		k.push(Transform3D(Basis.IDENTITY, Vector3(cos(q[1]) * R, 0, sin(q[1]) * R)))
		k.prism("bron" if q[3] != "am" else "bron", star8(float(q[2]) * 0.62), 0.0, 0.010, {"bot": false})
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
					k.strap("bron", run, ns, 0.030 if absf(d) < 0.1 else 0.018, 0.006)
				run = PackedVector3Array()
				ns = PackedVector3Array()
				on = int(q[2]) if ok else -9
			if ok:
				run.append(at + (q[1] as Vector3) * 0.002)
				ns.append(q[1])
		if run.size() > 2:
			k.strap("bron", run, ns, 0.030 if absf(d) < 0.1 else 0.018, 0.006)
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
		k.strap("bron" if h == 12 else "bron", run, ns, 0.034 if h == 12 else 0.016, 0.006)
		var up := (run[run.size() - 1] - run[0]).normalized()
		k.push(Transform3D(Basis.looking_at(-hn, Vector3.UP), head + up * 0.16))
		for i in h - 7:      # how many hours of light have gone, in pips
			k.lathe_z("bron", Vector3(-0.075 + 0.075 * (i % 3), 0.03 + 0.075 * (i / 3), 0.0), 0.024, 0.008, 10)
		k.pop()

## a block with a bowl cut in it, two cocks over it: hot, and hotter
static func _basin(k: Cd) -> String:
	if k.has_part("bath_basin"):
		return "bath_basin"
	var p := k.piece("bath_basin", 60.0)
	var out := Cd.rect2(-0.36, -0.24, 0.36, 0.24)
	var inn := Cd.ring(28, 0.185)
	p.prism("slab", out, 0.0, 0.34, {"bot": false, "top": false, "ch": 0.0})
	Rooms.flat_hole(p, "slab", out, inn, 0.34)
	p.lathe("slab", PackedVector2Array([v2(0.0, 0.17), v2(0.09, 0.18), v2(0.155, 0.23), v2(0.182, 0.31), v2(0.185, 0.34)]), 28, 0.0, TAU, true)
	p.flat("wa.basin", Cd.ring(28, 0.176), 0.285)
	for s: float in [-1.0, 1.0]:
		p.tube("bron", PackedVector3Array([Vector3(s * 0.10, 0.62, -0.40), Vector3(s * 0.10, 0.62, -0.16), Vector3(s * 0.095, 0.60, -0.09), Vector3(s * 0.09, 0.55, -0.07)]), [0.020, 0.018, 0.016, 0.014], 10, true)
		p.lathe_at("bron", v2(s * 0.10, -0.24), PackedVector2Array([v2(0.0, 0.70), v2(0.010, 0.70), v2(0.010, 0.63), v2(0.0, 0.62)]), 8)
		p.bx("bron", s * 0.10 - 0.055, 0.695, -0.250, s * 0.10 + 0.055, 0.712, -0.230, 0.004)
	return "bath_basin"
