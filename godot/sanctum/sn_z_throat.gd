extends RefCounted
## THE THROAT (the stalk, y 0 to 90): the one way up for a person, and it is walked. A white shaft thirty-eight metres across, a
## stair wound on its wall a turn and a half, and in the middle the paper mains, which pass every threshold without stopping. A
## round of black water at the foot holds all of it upside down.
## Three thresholds take three things: THE CLOSED EYE (y 30) one's eyes: the door opens to a bowed head; THE ROBING (y 45) one's
## face: a mask, held out to one beside a door that has the same mask let into it; THE VISOR (y 60) one's name: the old machine reads a mask and
## gives it a number. Going up they ask; coming down they ask nothing of anybody.
##   the light: amber sparks climbing the mains, lamps as far as the Heirs' stone goes, then the Ancients' white from above.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const R := 19.0
const AP := 18.8375           # the wall's apothem (24 sides)
const H := 90.0
const R0 := 14.6              # the stair's inner edge
const R1 := 18.75
const RISE := 1.0 / 6.0
const DTH := -0.017964        # a tread's angle: 0.30 m on the middle line
const T0 := 1.22173           # 70 degrees: the first tread, to the right of the door
const KEYS := ["dark", "ash", "ashd", "cream", "anc", "ancd", "blk", "bas", "brz", "brzb", "brass", "gilt", "carve", "mask", "musl", "blkc", "velv", "cer", "obs", "felt", "wood", "parch", "water", "g.lamp",
	"f.flag", "f.black", "f.cer", "g.warm", "g.dim", "g.cyan", "g.white", "g.line", "g.day"]

## the climb: flights of thirty treads, and after each a landing. Four landings are thresholds and have a name; the eleven others are for
## getting one's breath back, and each has a small thing on its wall (a stair of four hundred and fifty treads without a place to stop
## is a ladder). [first angle, first height, treads, the landing's two ends and height, its name or ""]
const FLIGHT := 30
const REST := 9.37            # degrees: 2.7 m (so that the Robing's two walls fall on two sides of the shaft)
static func climb() -> Array:
	var out: Array = []
	var a := T0
	var y := 0.0
	for f: Array in [[6, "eye", 24.0], [3, "robing", 48.0], [3, "visor", 24.0], [3, "top", 46.0]]:
		for j in int(f[0]):
			var last: bool = j == int(f[0]) - 1
			var a1 := a + DTH * FLIGHT
			var y1 := y + RISE * FLIGHT
			var a2 := a1 - deg_to_rad(float(f[2]) if last else REST)
			out.append({"a0": a, "y0": y, "n": FLIGHT, "a1": a1, "y1": y1, "a2": a2, "name": f[1] if last else ""})
			a = a2
			y = y1
	return out


## the i-th landing that has a name: 0 the Closed Eye, 1 the Robing, 2 the Visor, 3 the top
static func gate(i: int) -> Dictionary:
	return climb().filter(func(f: Dictionary) -> bool: return f["name"] != "")[i]


## the side of the shaft the trunk's car is in, at the top landing (radians)
static func car() -> float:
	var f := gate(3)
	return deg_to_rad(15.0 * roundf(rad_to_deg((float(f["a1"]) + float(f["a2"])) * 0.5) / 15.0))


## the tread's height at the angle a (between the flights: the landing's)
static func y_at(a: float) -> float:
	for f: Dictionary in climb():
		if a >= f["a1"]:
			return f["y0"] + (f["a0"] - a) / -DTH * RISE
		if a >= f["a2"]:
			return f["y1"]
	return 75.0


static func materials(mats: Object) -> void:
	mats.call("add", "musl.t", (mats.call("spec", "musl") as Dictionary).merged({"both": true}, true))
	mats.call("add", "ancd.l", (mats.call("spec", "ancd") as Dictionary).merged({"cast": false}, true))      # (the arm of a lamp: it would throw its own shadow round the shaft)
	mats.call("add", "g.line", (mats.call("spec", "g.white") as Dictionary).merged({"energy": 1.9}, true))      # (the line under the parapet: one leans over it, a hand's breadth away)
	mats.call("add", "g.wake", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.10, 0.80, 1.0), "energy": 0.03, "tile": 0.8, "lit": 0.5, "gi": Color(0.05, 0.10, 0.12)})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, 17.6), 0.0])
	_shaft(k)
	_mains(k)
	_stair(k, z)
	_eye(k, z)
	_robing(k, z)
	_visor(k, z)
	_top(k, z)
	_brackets(k)
	_light(z)


static func _shaft(k: Kit) -> void:
	# one side of the wall five metres high: below, the Heirs' stone; above the first threshold, the thing they lined
	var W := 2.4801
	var lo := k.part("th_lo", 0.0)
	lo.quad("dark", Vector3(-W, 0, 0), Vector3(W, 0, 0), Vector3(W, 5, 0), Vector3(-W, 5, 0), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		lo.bx("ashd", minf(s * W, s * 2.12), 0.0, 0.0, maxf(s * W, s * 2.12), 5.0, 0.26, 0.03, "ntb")
		lo.sol_box(minf(s * W, s * 2.12), 0.0, -0.1, maxf(s * W, s * 2.12), 5.0, 0.26)
	lo.bx("ashd", -2.12, 4.62, 0.0, 2.12, 5.0, 0.20, 0.03, "nwet")
	lo.bx("ashd", -2.12, 0.0, 0.0, 2.12, 0.22, 0.14, 0.03, "nwe")
	lo.sol_box(-2.12, 4.62, -0.1, 2.12, 5.0, 0.20)
	lo.sol_box(-2.12, 0.0, -0.1, 2.12, 0.22, 0.14)
	for j in 2:
		var g := 0.30 + 0.34 * j
		var d := 0.10 - 0.05 * j
		for r: Array in [[-2.12 + g, 0.22 + g, 2.12 - g, 0.22 + g + 0.12], [-2.12 + g, 4.62 - g - 0.12, 2.12 - g, 4.62 - g], [-2.12 + g, 0.34 + g, -2.0 + g, 4.5 - g], [2.0 - g, 0.34 + g, 2.12 - g, 4.5 - g]]:
			lo.bx("ashd", r[0], r[1], 0.0, r[2], r[3], d, 0.0, "n")
	lo.quad("carve", Vector3(-1.2, 1.3, 0.02), Vector3(1.2, 1.3, 0.02), Vector3(1.2, 3.55, 0.02), Vector3(-1.2, 3.55, 0.02), Vector3.BACK)
	for v in 2:
		var hi := k.part("th_hi%d" % v, 0.0)
		hi.quad("anc", Vector3(-W, 0, 0), Vector3(W, 0, 0), Vector3(W, 5, 0), Vector3(-W, 5, 0), Vector3.BACK)
		for s: float in [-1.0, 1.0]:
			hi.bx("anc", minf(s * W, s * 2.25), 0.0, 0.0, maxf(s * W, s * 2.25), 5.0, 0.24, 0.05, "ntb")
			hi.sol_box(minf(s * W, s * 2.25), 0.0, -0.1, maxf(s * W, s * 2.25), 5.0, 0.24)
			hi.bx("anc", minf(s * 1.9, s * 0.42), 0.18, 0.0, maxf(s * 1.9, s * 0.42), 4.82, 0.07, 0.05, "n")
		hi.bx("ancd", -0.30, 0.0, 0.0, 0.30, 5.0, 0.03, 0.0, "ntb")
		hi.bx("g.cyan" if v == 1 else "ancd", -0.035, 0.0, 0.03, 0.035, 5.0, 0.05, 0.0, "ntb")
		hi.bx("ancd", -2.25, 4.94, 0.0, 2.25, 5.0, 0.056, 0.0, "nt")
	for i in 24:
		var a := deg_to_rad(15.0 * (i + 1))
		for j in 18:
			if i == 5 and j < 2:
				continue
			var live := (i * 7 + 3) % 24 in [3, 4, 10, 17] and j >= 6
			k.put("th_lo" if j < 6 else ("th_hi1" if live else "th_hi0"), Kit.facing_in(a, 5.0 * j, AP))
		k.push(Kit.facing_in(a, 0.0, AP))
		if i != 5:
			k.sol_box(-2.6, -1.0, -1.0, 2.6, H, 0.0)
		else:
			# (the Cut comes in through a door a person's size, in a stepped surround: one has to have been in something small)
			k.sol_box(-2.6, 3.0, -1.0, 2.6, H, 0.0)
			for s: float in [-1.0, 1.0]:
				k.sol_box(minf(s * 2.6, s * 1.1), -1.0, -1.0, maxf(s * 2.6, s * 1.1), 3.0, 0.0)
			k.wall("dark", Vector2(-2.48, 0), Vector2(2.48, 0), 0.6, 0.0, 10.0, [{"s": 2.48, "w": 2.2, "h": 3.0}], {"at": Vector2(0, 5), "sillkey": "bas", "solid": false, "orders": 3, "od": 0.12, "os": 0.22})
			k.bx("ashd", -2.6, 4.3, 0.0, 2.6, 4.8, 0.5, 0.05, "n")
			k.bx("ashd", -2.6, 4.8, 0.0, 2.6, 5.4, 0.3, 0.05, "n")
			k.bx("gilt", -1.9, 4.26, 0.02, 1.9, 4.30, 0.46, 0.0, "tn")
		k.pop()
	# where the Heirs' lining stops: three steps back to the white
	for j in 3:
		var rr := AP - 0.42 + 0.14 * j
		var o := Plan.ngon(24, rr / 0.99144, 7.5)
		var y0 := 29.59 + 0.4 * j      # (a finger under the landing's floor, which reaches in over the first)
		k.taper("ashd", Plan.ngon(24, R - 0.02, 7.5), y0, o, y0, {"top": false})
		k.band("ashd", Plan.ngon(24, R - 0.02, 7.5), o, y0 + 0.4)
		for i in 24:
			k.push(Kit.facing_in(deg_to_rad(15.0 * i), y0, AP))
			k.sol_box(-2.6, 0.0, -0.1, 2.6, 0.4, 0.42 - 0.14 * j)
			k.pop()
		for i in 24:
			var a := o[i]
			var b := o[(i + 1) % 24]
			k.quad("brz" if j == 1 else "ashd", Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y0 + 0.4, b.y), Vector3(a.x, y0 + 0.4, a.y), -Vector3(a.x + b.x, 0, a.y + b.y))
	# the floor: a ring to walk on, and the pool
	var ring := Plan.ngon(24, R + 0.4, 7.5)
	var pool := Plan.ngon(24, 11.6, 7.5)
	k.band("f.flag", ring, pool, 0.0)
	k.sol_box(-R - 1.0, -2.0, -R - 1.0, R + 1.0, -0.9, R + 1.0)
	for i in 24:
		var a := ring[i]
		var b := ring[(i + 1) % 24]
		var c := pool[(i + 1) % 24]
		var d := pool[i]
		k.sol_hull(PackedVector3Array([Vector3(a.x, -1, a.y), Vector3(b.x, -1, b.y), Vector3(c.x, -1, c.y), Vector3(d.x, -1, d.y), Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(c.x, 0, c.y), Vector3(d.x, 0, d.y)]))
		k.quad("bas", Vector3(d.x, -0.9, d.y), Vector3(c.x, -0.9, c.y), Vector3(c.x, 0.0, c.y), Vector3(d.x, 0.0, d.y), -Vector3(c.x + d.x, 0, c.y + d.y))
	k.sweep("bas", pool, PackedVector2Array([Vector2(-0.5, 0.0), Vector2(-0.5, 0.34), Vector2(-0.5, 0.34), Vector2(0.06, 0.34), Vector2(0.06, 0.34), Vector2(0.06, -0.1)]), 0.0, {"closed": true, "flip": -1.0})
	for i in 24:
		var a2 := deg_to_rad(15.0 * (i + 1))
		k.push(Kit.facing_in(a2, 0.0, 11.8))
		k.sol_box(-1.65, 0.0, -0.25, 1.65, 0.9, 0.25)
		k.pop()
	k.flat("water", pool, -0.22)


static func _mains(k: Kit) -> void:
	# six from the Cut's two sides, over one's head, to the middle and up
	for s: float in [-1.0, 1.0]:
		for j in 3:
			var y := 7.2 + 0.86 * j
			var to: Vector2 = [Vector2(0.95 * s, 1.65), Vector2(0.95 * s, -1.65), Vector2(1.9 * s, 0.0)][j]
			k.tube("main", Kit.bend(PackedVector3Array([Vector3(7.4 * s, y, 18.2), Vector3(7.4 * s, y, 5.5), Vector3(to.x, y, to.y), Vector3(to.x, H, to.y)]), 1.5, 7), 0.42, 16)
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(7.4 * s, y, 16.28)))      # a ring before each goes into the plate
			k.lathe("brass", PackedVector2Array([Vector2(0.415, -0.08), Vector2(0.447, -0.08), Vector2(0.447, -0.08), Vector2(0.447, 0.0), Vector2(0.447, 0.0), Vector2(0.415, 0.0)]), 24)
			k.pop()
		# the plate the three go into, across a corner of the wall: one casting (three flanges of their own would have stood in each other)
		k.push(Kit.facing_in(PI * 0.5 - s * deg_to_rad(22.5), 0.0, AP))
		k.bx("brz", -s * 0.476 - 0.72, 6.46, -0.10, -s * 0.476 + 0.72, 9.66, 0.42, 0.09, "n")
		k.bx("brzb", -s * 0.476 - 0.60, 6.58, 0.42, -s * 0.476 + 0.60, 9.54, 0.46, 0.03, "n")
		k.pop()
	k.prism("blk", Plan.ngon(6, 3.6, 0.0), -0.9, 0.35)
	k.prism("blk", Plan.ngon(6, 3.2, 0.0), 0.35, 0.8)
	k.prism("brz", Plan.ngon(6, 0.62, 0.0), 0.8, H, {"top": false})
	for j in 6:
		var a := TAU * j / 6.0
		k.tube("brass", PackedVector3Array([Vector3(cos(a) * 0.78, 0.8, sin(a) * 0.78), Vector3(cos(a) * 0.78, H, sin(a) * 0.78)]), 0.09, 8)
	var c := k.part("collar", 0.0)
	c.prism("brz", Plan.ngon(6, 3.05, 30.0), -0.20, 0.0, {"bot": true})
	c.prism("g.warm", Plan.ngon(6, 2.86, 30.0), 0.0, 0.14, {"top": false})
	c.prism("brz", Plan.ngon(6, 3.05, 30.0), 0.14, 0.34, {"bot": true})
	c.prism("brzb", Plan.ngon(6, 2.6, 30.0), 0.34, 0.6)
	c.prism("brzb", Plan.ngon(6, 2.6, 30.0), -0.46, -0.20, {"bot": true, "top": false})
	for j in 6:
		k.put("collar", k.at(Vector3(0, 14.0 + 14.0 * j, 0)))
	k.put("collar", k.at(Vector3(0, 10.6, 0)))


static func _stair(k: Kit, z: Node3D) -> void:
	for f: Dictionary in climb():
		var y0: float = f["y0"]
		var low := y0 < 29.0
		var key := "cream" if low else "anc"
		k.helix(key, Vector2.ZERO, R0, R1, y0, f["a0"], DTH, RISE, f["n"], {"thick": 0.62, "nose": "brass" if low else "ancd", "per": 5})
		var mm: int = maxi(3, int(rad_to_deg(float(f["a1"]) - float(f["a2"])) / 4.0))
		k.arc("f.flag" if low else "f.cer", Vector2.ZERO, R0, R1 + 0.2, f["a1"], f["a2"], f["y1"], 0.635, mm, {"under": key})      # (a finger deeper than the stair's own soffit, which runs on under it)
		# the parapet, following tread and landing, a bronze rail on it
		var a0: float = f["a0"]
		var a1: float = f["a1"]
		var a2: float = f["a2"]
		var rail := func(a: float) -> float: return y0 + (a0 - a) / -DTH * RISE
		k.helix_wall(key, Vector2.ZERO, R0 - 0.02, 0.30, 1.72, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) - 0.62)
		# (the rail is let into the coping: a lip over it, under light from straight above, throws a saw's edge down the whole wall)
		k.helix_wall("brass", Vector2.ZERO, R0 - 0.02, 0.20, 0.05, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) + 1.10, {"solid": false})
		var yl: float = f["y1"]
		var open: bool = is_equal_approx(yl, 65.0)      # (one landing has bars instead of a wall: whoever sits there looks down)
		k.helix_wall(key, Vector2.ZERO, R0 - 0.02, 0.30, 0.74 if open else 1.72, a1, a2, mm, func(_a: float) -> float: return yl - 0.62)
		k.helix_wall("brass", Vector2.ZERO, R0 - 0.02, 0.20, 0.05, a1, a2, mm, func(_a: float) -> float: return yl + 1.10, {"solid": false})
		if open:
			for a: float in [a1, a2]:      # (between two newels: a parapet that simply stopped had no end, and one looked into it)
				k.push(Kit.radial(a, yl, R0 - 0.02))
				k.prism(key, Kit.cruci(0.20, 0.20, 2, 0.04), -0.66, 1.18, {"bot": true})
				k.prism("brass", Kit.cruci(0.215, 0.215, 2, 0.04), 1.18, 1.205, {"bot": true})
				k.prism(key, Kit.cruci(0.15, 0.15, 2, 0.03), 1.205, 1.27)
				k.sol_box(-0.19, -0.6, -0.19, 0.19, 1.27, 0.19)
				k.pop()
			for q in 17:
				k.push(Kit.radial(lerpf(a1, a2, (q + 0.5) / 17.0), yl, R0 - 0.02))
				k.bx("brzb", -0.018, 0.12, -0.018, 0.018, 1.10, 0.018, 0.0, "tb")
				k.sol_box(-0.10, 0.0, -0.08, 0.10, 1.15, 0.08)
				k.pop()
			var at := (a1 + a2) * 0.5
			z.call("lean", Kit.radial(at, yl) * Vector3(14.95, 1.0, 0.0), Kit.radial(at, yl) * Vector3(13.9, 1.72, 0.0), Vector3(3.6, 26.0, 1.6), "Look down", "Lean out over the rail",
				"Three hundred and ninety treads", "I came up along that thin line of light. On most of its landings somebody is getting their breath, and none of them looks up: they are counting. My office is on the third floor. For twenty years I have thought of myself as a person who climbs stairs.", {"reach": 2.4})
		# the line of light under its inner edge: from the floor it draws the whole climb
		var gl := "g.warm" if y0 < 44.0 else "g.line"
		k.helix_wall(gl, Vector2.ZERO, R0 - 0.20, 0.06, 0.13, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) - 0.52, {"solid": false})
		k.helix_wall(gl, Vector2.ZERO, R0 - 0.20, 0.06, 0.13, a1, a2, mm, func(_a: float) -> float: return yl - 0.52, {"solid": false})
		# a stepped string of brackets where the stair meets the wall
		for q in 2:
			var d := 0.5 - 0.22 * q
			k.helix_wall(key, Vector2.ZERO, R1 - d * 0.5 + 0.1, d + 0.2, 0.42, a0, a1, int(int(f["n"]) / 4.0), func(a: float) -> float: return float(rail.call(a)) - 1.0 - 0.42 * q, {"solid": y0 < 1.0})      # (under the first flight one can stand)
			k.helix_wall(key, Vector2.ZERO, R1 - d * 0.5 + 0.1, d + 0.2, 0.42, a1, a2, mm, func(_a: float) -> float: return yl - 1.0 - 0.42 * q, {"solid": false})
	wall_lamps(k)
	for i in climb().size():
		if climb()[i]["name"] == "":
			_rest(k, z, i)
	k.push(Kit.radial(T0 + 0.004))
	k.sb("cream", R0 - 0.3, 0.0, -0.05, R0 + 0.26, 1.5, 0.5, 0.03, "b")
	k.bx("brass", R0 - 0.36, 1.5, -0.11, R0 + 0.32, 1.58, 0.56, 0.02)
	k.pop()


## a landing without a name: a stepped frame on the wall, a slab to sit on, a lamp in its head, and what somebody has left there. Below
## the first threshold it is the Heirs' stone, above it the Ancients' white, with the Heirs' things in it all the same
static func _rest(k: Kit, z: Node3D, i: int) -> void:
	var host: Node = z.get("host")
	var f: Dictionary = climb()[i]
	var y: float = f["y1"]
	var low := y < 29.0
	var st := "ashd" if low else "anc"
	var hd := "cream" if low else "ancd"
	var gl := "g.warm" if y < 44.0 else "g.white"
	var col := Color(1.0, 0.80, 0.54) if y < 44.0 else Color(0.90, 0.96, 1.0)
	var fr := Kit.facing_in((float(f["a1"]) + float(f["a2"])) * 0.5, y, 18.40)
	k.push(fr)
	k.bx("dark" if low else "ancd", -0.87, 0.0, -0.30, 0.87, 2.66, -0.06, 0.0, "nwetb")
	for s: float in [-1.0, 1.0]:
		k.bx(st, minf(s * 0.86, s * 1.10), 0.0, -0.70, maxf(s * 0.86, s * 1.10), 2.86, 0.16, 0.015, "nb")
		k.bx(hd, minf(s * 1.10, s * 1.22), 0.0, -0.70, maxf(s * 1.10, s * 1.22), 2.70, 0.08, 0.012, "nb")
	k.bx(st, -0.86, 2.62, -0.70, 0.86, 2.86, 0.16, 0.0, "nwe")
	k.bx(st, -0.98, 2.86, -0.70, 0.98, 3.02, 0.20, 0.015, "n")
	k.bx(hd, -0.70, 3.02, -0.70, 0.70, 3.14, 0.12, 0.015, "n")
	k.bx("brzb", -0.66, 2.585, 0.075, 0.66, 2.62, 0.095, 0.0, "t")
	k.bx(gl, -0.62, 2.60, 0.0, 0.62, 2.62, 0.07, 0.0, "t")
	k.bx("blk" if low else "anc", -0.86, 0.45, -0.10, 0.86, 0.54, 0.44, 0.014, "n")
	for s: float in [-1.0, 1.0]:
		k.bx(st, s * 0.56 - 0.11, 0.0, -0.10, s * 0.56 + 0.11, 0.45, 0.34, 0.012, "nb")
	k.sol_box(-1.22, 0.0, -0.75, 1.22, 3.1, 0.16)
	k.sol_box(-0.86, 0.0, 0.16, 0.86, 0.54, 0.44)
	match i:
		0:      # water, that comes down from the roof by its own weight, and a cup on a chain
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.98, 0.16)))
			k.lathe("brz", PackedVector2Array([Vector2(0.0, -0.44), Vector2(0.16, -0.44), Vector2(0.16, -0.40), Vector2(0.06, -0.34), Vector2(0.05, -0.18), Vector2(0.20, -0.08), Vector2(0.27, 0.05), Vector2(0.29, 0.07), Vector2(0.27, 0.07), Vector2(0.24, 0.03)]), 28)
			k.flat("water", Plan.ngon(28, 0.262), 0.045)
			k.pop()
			k.bx("brz", -0.10, 1.36, -0.06, 0.10, 1.56, -0.04, 0.01, "n")
			k.tube("brz", Kit.bend(PackedVector3Array([Vector3(0, 1.46, -0.05), Vector3(0, 1.46, 0.12), Vector3(0, 1.38, 0.13)]), 0.04, 4), 0.016, 8)
			k.tube("brass", PackedVector3Array([Vector3(0.46, 1.50, -0.05), Vector3(0.455, 1.18, 0.02), Vector3(0.46, 0.90, 0.10)]), 0.004, 5)
			k.push(Transform3D(Basis(Vector3.FORWARD, 0.10), Vector3(0.46, 0.80, 0.12)))
			k.lathe("brass", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.030, 0.0), Vector2(0.042, 0.05), Vector2(0.046, 0.09), Vector2(0.042, 0.09), Vector2(0.036, 0.05), Vector2(0.0, 0.012)]), 16)
			k.pop()
		2:      # a bundle, tied in a cloth, and the stick it was carried on
			k.ball("musl", Vector3(-0.30, 0.74, 0.14), 0.235, 18, 0.86)
			for e: float in [-1.0, 1.0]:
				k.tube("musl", PackedVector3Array([Vector3(-0.30, 0.92, 0.14), Vector3(-0.30 + 0.09 * e, 0.985, 0.15), Vector3(-0.30 + 0.17 * e, 0.955 - 0.02 * e, 0.17)]), [0.034, 0.042, 0.010], 8, true)
			k.tube("wood", PackedVector3Array([Vector3(0.42, 0.54, 0.30), Vector3(0.36, 1.86, -0.03)]), 0.017, 8, true)
			k.bx("parch", 0.02, 0.541, 0.16, 0.20, 0.543, 0.28, 0.0, "b")
		3:      # what is cut here in every script the State reads: up
			k.bx("brz", -0.40, 1.18, -0.06, 0.40, 1.98, -0.035, 0.012, "n")
		4:      # linen for the eyes, before the door that wants them shut: three rows of pegs, and some have been taken
			for r in 3:
				k.bx("brzb", -0.72, 1.235 + 0.42 * r, -0.06, 0.72, 1.285 + 0.42 * r, -0.04, 0.0, "n")
				for q in 7:
					var x := -0.60 + 0.20 * q
					var yy := 1.26 + 0.42 * r
					k.bx("brass", x - 0.008, yy - 0.008, -0.04, x + 0.008, yy + 0.008, 0.05, 0.0, "n")
					if (q * 5 + r * 3) % 7 in [2, 5]:
						continue
					for e: float in [-1.0, 1.0]:
						var l := 0.30 + 0.035 * sin(q * 2.1 + r * 1.3 + e)
						k.quad("musl.t", Vector3(x + e * 0.004 - 0.026, yy + 0.01, 0.022 + 0.012 * e), Vector3(x + e * 0.004 + 0.026, yy + 0.01, 0.022 + 0.012 * e), Vector3(x + e * 0.010 + 0.024, yy - l, 0.030 + 0.014 * e), Vector3(x + e * 0.010 - 0.028, yy - l, 0.030 + 0.014 * e), Vector3(0, 0, e))
		6:      # the first of the old white. Its strip has gone out; somebody sees to it that it is not dark
			k.bx("ancd", -0.05, 0.62, -0.06, 0.05, 2.50, -0.045, 0.0, "n")
			for q in 7:
				var x := -0.66 + 0.22 * q
				k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.54, 0.10 + 0.03 * sin(q * 2.4))))
				k.lathe("cer", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.028, 0.0), Vector2(0.046, 0.026), Vector2(0.040, 0.040), Vector2(0.0, 0.030)]), 14)
				if q != 4:
					k.ball("g.lamp", Vector3(0, 0.060, 0), 0.010, 8, 2.0)
				k.pop()
			z.call("omni", fr * Vector3(0, 0.80, 0.20), Color(1.0, 0.78, 0.50), 0.42, 3.4, {"att": 1.1, "fog": 0.3, "far": 40.0})
		10:     # ... and one that has not: it comes up when somebody is near
			for x: float in [-0.44, 0.0, 0.44]:
				k.bx("g.wake", x - 0.022, 0.74, -0.06, x + 0.022, 2.44, -0.045, 0.0, "n")
		12:     # the seat over the drop
			k.bx("felt", -0.60, 0.54, -0.02, 0.60, 0.565, 0.40, 0.010, "b")
		13:     # past the last threshold: a mask, taken off, with its face to the wall
			k.put(Parts.mask(k), Transform3D(Basis(Vector3.UP, PI + 0.18) * Basis(Vector3.RIGHT, 0.30), Vector3(0.24, 0.665, 0.10)))
	k.pop()
	if i == 3:
		var pm: Material = preload("res://krator/kscript_plaques.gd").eternian_plaque_mat(["up", "stop", "up"], "v", "heir" if low else "stone")
		var mi := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.70, 0.70)
		mi.mesh = qm
		mi.material_override = pm
		mi.transform = fr * Transform3D(Basis.IDENTITY, Vector3(0, 1.58, -0.030))
		mi.layers = z.call("layers")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 60.0
		z.add_child(mi)
	z.call("spot", fr * Vector3(0, 2.52, 0.06), fr * Vector3(0, 0.4, 0.12), col, 2.4 if y < 44.0 else 1.9, 3.2, 54.0, {"spec": 0.3, "fog": 0.2, "att": 0.8, "edge": 0.8, "far": 60.0})
	z.call("omni", fr * Vector3(0, 1.7, 1.0), col, 0.55, 6.0, {"att": 1.1, "fog": 0.4, "far": 70.0})
	match i:
		10:
			var ml: ShaderMaterial = (z.get("mats") as Object).call("mat", "g.wake")
			var cy: Light3D = z.call("omni", fr * Vector3(0, 1.6, 0.35), Color(0.20, 0.85, 1.0), 0.0, 5.0, {"nogi": true, "fog": 0.8, "spec": 0.3, "live": true, "name": "Wakes"})
			var at := (z as Node3D).transform * (fr * Vector3(0, 0.6, 1.2))
			var st2 := [0.0]
			z.call("tick", func(dt: float) -> void:
				var d := (host.call("eye_feet") as Vector3).distance_to(at)
				st2[0] = move_toward(float(st2[0]), 1.0 - smoothstep(2.0, 6.5, d), dt * 0.8)
				ml.set_shader_parameter("energy", 0.03 + 3.2 * float(st2[0]) * float(st2[0]))
				cy.light_energy = 0.9 * float(st2[0]))
		0:
			z.call("use", fr * Vector3(0, 1.1, 0.5), "Drink", func(_c: Dictionary) -> bool:
				host.call("sound", "water", (z as Node3D).transform * (fr * Vector3(0, 1.1, 0.2)), 0.5)
				host.call("toast", "It tastes of iron", "It has come down ninety metres of pipe by its own weight, and it is very cold. The cup is on a chain. That was my doing, after the fourth cup. It was pointed out to me then that nobody had stolen them. They had gone on up, and had not noticed that they were still holding on to something.", 7.0)
				return true, {"sub": "Thirty treads. There are four hundred and twenty more", "reach": 2.6})
		2:
			z.call("use", fr * Vector3(0, 0.9, 0.5), "Look at what is left here", func(_c: Dictionary) -> bool:
				host.call("toast", "A bundle and a stick", "The slip beside it has a number on it and a day. The day was some time ago. Nobody has moved it: it may be called for. Whoever comes up to serve comes for life, and brings what they own, and by the third landing they have found out how much of it they need.", 9.0)
				return true, {"sub": "Tied in a cloth, by somebody who ties things well", "reach": 2.6})
		13:
			z.call("use", fr * Vector3(0, 0.9, 0.5), "Look at the mask", func(_c: Dictionary) -> bool:
				host.call("toast", "It fits everyone", "The inside of it is a little worn at the chin. Whoever it was had been read, and had a number and an open door, and thirty treads left. It has been set down with care, as one sets down somebody else's cup. The form for this is “mask, returned”. It has no line for the reason. I drew it, and it never occurred to me that there would be one.", 10.0)
				return true, {"sub": "Somebody has set it down with its face to the wall", "reach": 2.6})


## the wall across the stair a threshold is: its frame (x outward, z toward the climber), the way through at x = 16.7
static func _bar(k: Kit, key: String, trim: String, th: float, y: float, w: float, h: float, o := {}) -> Transform3D:
	var t := Kit.radial(th, y)
	k.push(t)
	k.wall(key, Vector2(13.7, 0), Vector2(18.95, 0), 1.7, 0.0, 9.0, [{"s": 3.0, "w": w, "h": h, "head": o.get("head", "flat"), "n": 4, "rise": o.get("rise", 0.0)}], {"at": Vector2(16.7, 9), "orders": 3, "od": 0.16, "os": 0.17, "back": true, "revkey": trim, "sillkey": o.get("sill", "blk")})
	# its inner end, a stepped pier that hangs below the landing, and its stepped head
	k.prism(key, Kit.cruci(1.02, 1.15, 2, 0.16, Vector2(13.76, -0.85)), -1.6, 9.6, {"bot": true})
	for j in 4:
		k.taper(key, Kit.cruci(0.75 - 0.16 * (j + 1), 1.15 - 0.2 * (j + 1), 2, 0.06 if j < 3 else 0.03, Vector2(13.4 + 0.12 * (j + 1), -0.85)), -1.6 - 0.8 * (j + 1), Kit.cruci(0.75 - 0.16 * j, 1.15 - 0.2 * j, 2, 0.08, Vector2(13.4 + 0.12 * j, -0.85)), -1.6 - 0.8 * j, {"bot": true, "top": false})
	k.sol_box(12.74, -1.0, -2.0, 14.78, 9.6, 0.3)
	# where the stair's parapet meets it, a newel on either side: a curved coping cut by a straight wall ends in a needle
	for q: Vector2 in [Vector2(14.565, 0.44), Vector2(14.41, -2.16)]:
		k.prism(key, Kit.cruci(0.28, 0.28, 2, 0.05, q), -0.64, 1.24, {"bot": true})
		k.prism(trim, Kit.cruci(0.31, 0.31, 2, 0.05, q), 1.24, 1.30, {"bot": true})
		k.prism(key, Kit.cruci(0.21, 0.21, 2, 0.05, q), 1.30, 1.40)
		k.sol_box(q.x - 0.28, -0.6, q.y - 0.28, q.x + 0.28, 1.4, q.y + 0.28)
	for j in 3:
		var g := 0.30 - 0.10 * j
		k.bx(trim if j == 1 else key, 13.0 - g, 9.0 + 0.42 * j, -1.7 - g, 18.95, 9.42 + 0.42 * j, g, 0.03, "be" if j > 0 else "e")
	k.bx(key, 13.3, 10.26, -1.5, 18.95, 11.2, -0.2, 0.05, "be")
	k.pop()
	return t


static func _eye(k: Kit, z: Node3D) -> void:
	var f: Dictionary = gate(0)
	var th: float = float(f["a1"]) - deg_to_rad(17.5)
	var y: float = f["y1"]
	var t := _bar(k, "ash", "brzb", th, y, 2.7, 5.2)
	var fr := t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, -0.95))
	var half := func(q: Kit, s: float) -> void:
		q.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.35, 0, 0)))
		Parts.leaf(q, 1.346, 5.2, "brzb", s > 0.0)
		q.pop()
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.45, 0.05)))
		Parts.face(q, "brz", 1.52, 1.05, 22, 54, false, 0.0 if s > 0.0 else -0.86, 0.86 if s > 0.0 else 0.0)
		q.pop()
	var host: Node = z.get("host")
	var d: Dictionary = z.call("door", "ClosedEye", fr, 2.7, 5.2, func(q: Kit) -> void: half.call(q, -1.0), func(q: Kit) -> void: half.call(q, 1.0),
		{"near": 5.0, "speed": 0.34, "travel": 0.94, "out": true, "when": func() -> bool: return bool(host.call("bowed"))})
	z.set_meta("eye_door", d)
	z.call("use", t * Vector3(16.7, 1.5, 0.6), "Lower the eyes", func(_c: Dictionary) -> bool:
		host.call("bow")
		return true, {"sub": "It does not open to a face that looks at it", "reach": 2.9, "until": func() -> bool: return float(d["open"]) > 0.3})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.sconce(k), t * Transform3D(Basis.IDENTITY, Vector3(16.7 + s * 1.98, 2.0, 0.0)))


static func _robing(k: Kit, z: Node3D) -> void:
	var f: Dictionary = gate(1)
	var y: float = f["y1"]
	var a1: float = f["a1"]
	# the way in: an arch, a curtain tied to each side
	var t := _bar(k, "anc", "brzb", a1 - deg_to_rad(3.0), y, 3.0, 5.6, {"head": "step", "rise": 1.6, "sill": "anc"})
	for s: float in [-1.0, 1.0]:
		k.push(t * Transform3D(Basis.IDENTITY, Vector3(16.7 + s * 1.18, 4.0, -1.0)))
		Parts.curtain(k, "musl", 0.62, 3.95, 4, 0.07, s)
		k.pop()
	k.push(t)
	k.tube("brass", PackedVector3Array([Vector3(15.2, 4.02, -1.0), Vector3(18.2, 4.02, -1.0)]), 0.025, 6)
	k.pop()
	# the wall of masks, on two sides of the shaft: green velvet in a bronze frame, thin brass rods, the same white face a hundred times over,
	# and here and there the peg of one that is out. (The Heirs' antechamber has the same wall, with a different face on every peg.)
	var host: Node = z.get("host")
	var n := 0
	var ai := int(ceilf(rad_to_deg(a1 - deg_to_rad(9.0)) / 15.0)) - 1
	for q in 1:
		var a := deg_to_rad(15.0 * (ai - q))
		var fr := Kit.facing_in(a, y, AP - 0.02)      # (its frame a finger before the wall's own panels)
		k.push(fr)
		k.bx("brz", -2.16, 0.70, 0.0, 2.16, 3.42, 0.07, 0.02, "n")
		k.bx("velv", -2.08, 0.78, 0.07, 2.08, 3.36, 0.085, 0.0, "n")
		k.sol_box(-2.24, 0.0, 0.0, 2.24, 3.6, 0.30)
		for x in 10:
			k.bx("brass", -2.07 + 0.46 * x - 0.009, 0.78, 0.085, -2.07 + 0.46 * x + 0.009, 3.36, 0.115, 0.0, "ntb")
		for r in 7:
			k.bx("brass", -2.08, 0.78 + 0.43 * r - 0.009, 0.085, 2.08, 0.78 + 0.43 * r + 0.009, 0.125, 0.0, "nwe")
		k.prism("brz", PackedVector2Array([Vector2(-2.24, 0.0), Vector2(2.24, 0.0), Vector2(2.24, 0.46), Vector2(-2.24, 0.46)]), 3.42, 3.52, {"bot": true})
		k.bx("brz", -2.30, 3.52, 0.0, 2.30, 3.60, 0.54, 0.02, "n")
		k.bx("g.warm", -2.0, 3.408, 0.30, 2.0, 3.42, 0.40, 0.0, "t")
		k.bx("brz", -2.24, 0.58, 0.0, 2.24, 0.70, 0.30, 0.02, "n")
		for r in 6:
			for x in 9:
				n += 1
				var c := Vector3(-1.84 + 0.46 * x, 0.995 + 0.43 * r, 0.085)
				if (n * 7) % 17 == 0:
					k.bx("brass", c.x - 0.012, c.y - 0.012, c.z, c.x + 0.012, c.y + 0.012, c.z + 0.07)
					continue
				k.put(Parts.mask(k), Transform3D(Basis.IDENTITY, c))      # (`put` stands in the pushed frame already)
		k.pop()
		z.call("area", fr * Vector3(0, 3.40, 0.62), fr.basis * Vector3(0, -1.0, -0.42), 3.9, 0.12, Color(1.0, 0.86, 0.66), 7.5, 4.6, {"fog": 0.3, "spec": 0.8, "att": 0.8, "shadow": true, "name": "MaskLight"})
		k.put(Parts.bench(k, 2.2, "blk", "anc"), fr * Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.5)))
	# robes on a rail, the grey of those who serve
	var fr2 := Kit.facing_in(deg_to_rad(15.0 * (ai - 1)), y, AP)
	k.push(fr2)
	k.tube("brass", PackedVector3Array([Vector3(-0.72, 2.05, 0.55), Vector3(1.9, 2.05, 0.55)]), 0.022, 6)
	for x: float in [-0.67, 1.85]:
		k.tube("brass", PackedVector3Array([Vector3(x, 2.05, 0.0), Vector3(x, 2.05, 0.55)]), 0.022, 6)
	k.sol_box(-0.72, 0.0, 0.0, 1.9, 2.1, 0.80)
	k.pop()
	for j in 6:
		var at := fr2 * Transform3D(Basis(Vector3.UP, [0.05, -0.17, 0.31, 0.0, 0.16, -0.27][j]), Vector3(-0.41 + 0.405 * j, 0, 0.55))
		if j == 3:      # (one is out)
			k.put("hook", at)
		else:
			k.put(Parts.cape(k, "felt", [0, 2, 1, 0, 2, 1][j]), at)
	k.part("hook", 30.0).tube("brass", PackedVector3Array([Vector3(0, 1.925, 0), Vector3(0, 2.045, 0), Vector3(0.022, 2.075, 0), Vector3(0.030, 2.055, 0)]), 0.0055, 5)
	# THE ONE THAT IS TO BE TAKEN. (Until 2026-12-25 it was any of the fifty-one on the wall, and the owner stood before a shut door with the whole wall
	# outlined behind them.) A steward of the robing stands between the robes and the door and holds one out on a cushion, under a lamp of its own
	var st := fr2 * Transform3D(Basis(Vector3.UP, 0.95), Vector3(-1.42, 0.0, 0.66))
	var dr: Dictionary = Servant.steward(z, "Dresser", st, {"cloth": "blkc", "sash": "velv", "holds": "mask"})
	Servant.stand(z, dr)
	var gift: Node3D = dr["gift"]
	var held := st * Vector3(0, 1.44, 0.40)
	z.call("use", held, "Put on the mask", func(_c: Dictionary) -> bool:
		host.call("wear_mask", true)
		dr["bow"] = 1.0
		return true, {"sub": "It is being held out to me", "name": "The mask", "reach": 3.0, "shapes": [dr["arms"]], "until": func() -> bool: return bool(host.call("has", "mask"))})
	z.call("tick", func(dt: float) -> void:
		gift.visible = not bool(host.call("has", "mask"))
		dr["bow"] = maxf(0.0, float(dr["bow"]) - dt * 0.4))
	var lamp := st * Vector3(0.0, 3.02, 0.98)
	k.push(fr2)
	var lp := fr2.affine_inverse() * lamp
	k.bx("brass", lp.x - 0.06, 3.20, 0.0, lp.x + 0.06, 3.34, 0.020, 0.006, "n")
	k.tube("brass", Kit.bend(PackedVector3Array([Vector3(lp.x, 3.27, 0.0), Vector3(lp.x, 3.27, lp.z), Vector3(lp.x, 3.10, lp.z)]), 0.10, 5), 0.011, 8)
	k.push(Transform3D(Basis.IDENTITY, Vector3(lp.x, 3.02, lp.z)))
	k.lathe("brass", PackedVector2Array([Vector2(0.012, 0.10), Vector2(0.034, 0.07), Vector2(0.042, 0.02), Vector2(0.088, -0.045), Vector2(0.092, -0.058), Vector2(0.084, -0.052), Vector2(0.034, 0.01)]), 22)
	k.ball("g.warm", Vector3(0, -0.028, 0), 0.026, 10)
	k.pop()
	k.pop()
	z.call("spot", lamp - Vector3(0, 0.06, 0), held + Vector3(0, -0.10, 0), Color(1.0, 0.93, 0.82), 4.2, 4.4, 17.0, {"att": 0.7, "fog": 0.5, "spec": 0.5, "shadow": true, "size": 0.02, "edge": 1.1, "name": "OnTheMask"})
	# out by a door that has the same face on it: a piece of the wall of masks let into its two leaves, lit from the lintel, and no handle on this side
	var t2 := _bar(k, "anc", "brzb", a1 - deg_to_rad(41.0), y, 2.7, 4.6, {"sill": "anc"})
	var half := func(q: Kit, s: float) -> void:
		q.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.35, 0, 0)))
		Parts.leaf(q, 1.346, 4.6, "brz", s > 0.0, 2)
		q.pop()
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.80, 0.035)))
		q.bx("velv", minf(s * 0.003, s * 0.50), -0.62, 0.0, maxf(s * 0.003, s * 0.50), 0.62, 0.034, 0.0, "n")
		q.bx("brzb", minf(s * 0.50, s * 0.57), -0.69, 0.0, maxf(s * 0.50, s * 0.57), 0.69, 0.062, 0.010, "n")
		for e: float in [-1.0, 1.0]:
			q.bx("brzb", minf(s * 0.003, s * 0.50), minf(e * 0.62, e * 0.69), 0.0, maxf(s * 0.003, s * 0.50), maxf(e * 0.62, e * 0.69), 0.062, 0.0, "n")
		q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.034)))
		Parts.face(q, "mask", 0.40, 0.30, 34, 50, false, 0.0 if s > 0.0 else -0.86, 0.86 if s > 0.0 else 0.0)
		q.pop()
		q.pop()
	var d: Dictionary = z.call("door", "Robing", t2 * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, -0.95)), 2.7, 4.6, func(q: Kit) -> void: half.call(q, -1.0), func(q: Kit) -> void: half.call(q, 1.0),
		{"near": 4.6, "out": true, "when": func() -> bool: return bool(host.call("has", "mask"))})
	z.call("tells", d, 1.0, "Try the door", "It stays shut to a bare face", "It wants a face", "There is no handle. There is a mask, let into the bronze where the two halves meet, and I am looking at it with a bare face. The same mask lies on the cushion that the tall one is holding out to me, here beside the door.")
	k.push(t2)
	k.bx("brass", 16.7 - 0.34, 4.582, -0.70, 16.7 + 0.34, 4.60, -0.50, 0.0, "t")
	k.bx("g.warm", 16.7 - 0.29, 4.574, -0.66, 16.7 + 0.29, 4.583, -0.54, 0.0, "t")
	k.pop()
	z.call("spot", t2 * Vector3(16.7, 4.55, -0.46), t2 * Vector3(16.7, 1.74, -0.92), Color(1.0, 0.90, 0.74), 4.6, 5.2, 21.0, {"att": 0.6, "fog": 0.4, "spec": 0.5, "shadow": true, "size": 0.03, "edge": 1.0, "name": "OnTheDoor"})
	z.set_meta("robing", [t, t2, st])


static func _visor(k: Kit, z: Node3D) -> void:
	var f: Dictionary = gate(2)
	var y: float = f["y1"]
	var th: float = float(f["a1"]) - deg_to_rad(16.5)
	var t := _bar(k, "anc", "ancd", th, y, 2.6, 4.4, {"sill": "anc"})
	var host: Node = z.get("host")
	# rings of the old white one walks through before the door, and the plane of light that reads
	for j in 4:
		k.push(t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, 1.0 + 1.05 * j)))
		k.rib("anc", Vector2(-1.95, 0), Vector2(1.95, 0), 0.36, 0.0, 4.6, {"s": 1.95, "w": 2.9, "h": 3.9}, {"orders": 1, "od": 0.05, "os": 0.14, "revkey": "ancd"})
		k.bx("anc", -1.95, 4.6, -0.18, 1.95, 4.75, 0.18, 0.02)
		k.bx("g.white", -1.30, 3.885, -0.035, 1.30, 3.902, 0.035, 0.0, "t")
		for s: float in [-1.0, 1.0]:
			k.bx("anc", minf(s * 1.95, s * 1.96), 0.0, -0.18, maxf(s * 1.95, s * 1.96), 4.6, 0.18, 0.0, "tb")
			k.bx("g.cyan" if (j + int(s > 0.0)) % 4 in [0, 3] else "ancd", minf(s * 1.435, s * 1.45), 0.4, -0.02, maxf(s * 1.435, s * 1.45), 3.0, 0.02, 0.0)
			k.sol_box(minf(s * 1.45, s * 1.95), 0.0, -0.18, maxf(s * 1.45, s * 1.95), 4.6, 0.18)
		k.pop()
	var sc := Kit.new()
	sc.panel("scan", Vector3(-1.42, 0, 0), Vector3(1.42, 0, 0), Vector3(1.42, 3.9, 0), Vector3(-1.42, 3.9, 0), Vector3.BACK)
	var sm: Node3D = z.call("mover", "Scan", sc, t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0.02, 2.05)))
	var scl: Light3D = z.call("omni", t * Vector3(16.7, 1.8, 2.05), Color(0.2, 0.85, 1.0), 0.0, 7.0, {"nogi": true, "fog": 1.5, "name": "ScanLamp"})
	var st := {"t": -1.0}
	var gate := func() -> bool: return bool(host.call("has", "read"))
	z.call("tick", func(dt: float) -> void:
		var v: Vector3 = (z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)
		var l: Vector3 = t.affine_inverse() * v
		var inside := absf(l.x - 16.7) < 1.6 and l.z > 0.8 and l.z < 4.4 and absf(l.y) < 2.0
		if inside and float(st["t"]) < 0.0 and not bool(host.call("has", "read")):
			if bool(host.call("has", "mask")):
				st["t"] = 0.0
				host.call("sound", "scan", (z as Node3D).transform * (t * Vector3(16.7, 2, 2.6)), 1.0)
		if float(st["t"]) >= 0.0:
			st["t"] = float(st["t"]) + dt
			if float(st["t"]) > 3.2:
				st["t"] = -1.0
				host.call("set_flag", "read", true)
				host.call("toast", "Read", "One mask, and no name behind it that the Roll knows. I am given a number, and the door.", 7.0)
		var q := float(st["t"])
		var on := 0.30 if q < 0.0 else (0.35 + 0.65 * absf(sin(q * 2.2)))
		sm.transform = t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0.02, (2.05 if q < 0.0 else 4.0 - 3.0 * absf(sin(q * 1.9)))))
		scl.position = sm.position + Vector3(0, 1.8, 0)
		scl.light_energy = on * 0.9
		((z.get("mats") as Object).call("mat", "scan") as ShaderMaterial).set_shader_parameter("k", on))
	var d: Dictionary = z.call("door", "Visor", t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, -0.95)), 2.6, 4.4, func(q: Kit) -> void: _white_leaf(q, 1.296, 4.4, -1.0), func(q: Kit) -> void: _white_leaf(q, 1.296, 4.4, 1.0), {"near": 4.0, "when": gate, "speed": 1.4, "out": true})
	z.call("tells", d, 1.0, "Try the door", "It waits for the light to have read me", "It waits for the light", func() -> String:
		return "The light is still reading. It goes over me twice, and one stands still for it." if bool(host.call("has", "mask")) else "The light went through me, and stopped at nothing. What it reads is a mask, and I am wearing none. They are held out to one on the landing below this, beside the bronze door.")
	z.set_meta("visor", t)


static func _white_leaf(q: Kit, w: float, h: float, s: float) -> void:
	q.bx("anc", minf(s * 0.004, s * w), 0.0, -0.07, maxf(s * 0.004, s * w), h, 0.07, 0.03)
	for f: float in [-1.0, 1.0]:
		q.bx("anc", minf(s * 0.16, s * (w - 0.16)), 0.25, minf(f * 0.07, f * 0.11), maxf(s * 0.16, s * (w - 0.16)), h * 0.46, maxf(f * 0.07, f * 0.11), 0.03)
		q.bx("anc", minf(s * 0.16, s * (w - 0.16)), h * 0.5, minf(f * 0.07, f * 0.11), maxf(s * 0.16, s * (w - 0.16)), h - 0.25, maxf(f * 0.07, f * 0.11), 0.03)
		q.bx("ancd", minf(s * 0.004, s * 0.05), 0.0, minf(f * 0.07, f * 0.08), maxf(s * 0.004, s * 0.05), h, maxf(f * 0.07, f * 0.08), 0.0)


static func _top(k: Kit, z: Node3D) -> void:
	# where the landing ends, and with it the climb: the parapet comes round
	k.push(Kit.radial(float(gate(3)["a2"]), 75.0))
	k.sb("anc", R0 - 0.17, -0.62, 0.0, R1 + 0.25, 1.10, 0.30, 0.02, "b")
	k.bx("brass", R0 - 0.20, 1.10, -0.03, R1 + 0.25, 1.17, 0.33, 0.012, "b")
	k.pop()
	# the landing under the lantern: the trunk's car, in the wall
	var a := car()
	var fr := Kit.facing_in(a, 75.0, AP)
	k.push(fr)
	k.wall("anc", Vector2(-2.3, 0.28), Vector2(2.3, 0.28), 0.5, 0.0, 5.2, [{"s": 2.3, "w": 2.4, "h": 3.2}], {"at": Vector2(0, 5), "orders": 2, "od": 0.1, "os": 0.16, "sillkey": "ancd"})
	k.bx("anc", -2.42, 5.2, 0.0, 2.42, 5.6, 0.62, 0.05, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("g.cyan", s * 1.75 - 0.03, 0.6, 0.28, s * 1.75 + 0.03, 2.6, 0.30, 0.0, "n")
	k.pop()
	var car := fr * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.16))
	z.call("door", "Trunk", car, 2.4, 3.2, func(q: Kit) -> void: _white_leaf(q, 1.196, 3.2, -1.0), func(q: Kit) -> void: _white_leaf(q, 1.196, 3.2, 1.0), {"near": 0.0, "when": func() -> bool: return false})
	var host: Node = z.get("host")
	z.call("use", fr * Vector3(0, 1.4, 1.0), "Call the trunk car", func(_c: Dictionary) -> bool:
		host.call("ride", "roll", Vector3(0, 0.1, 1.6), 0.0, "Sixty metres of storeys nobody lives in")
		return true, {"sub": "To the Roll, and the Forum", "reach": 3.4})
	# the lantern: a ring of light round the mains, the lid's stepped white
	k.band("anc", Plan.ngon(24, R + 0.2, 7.5), Plan.ngon(24, 9.0, 7.5), H, false)
	for j in 4:
		var r := 9.0 - 1.1 * j
		var o := Plan.ngon(24, r, 7.5)
		var i2 := Plan.ngon(24, r - 1.1, 7.5)
		for i in 24:
			var a3 := o[i]
			var b3 := o[(i + 1) % 24]
			k.quad("anc", Vector3(a3.x, H + 0.8 * j, a3.y), Vector3(b3.x, H + 0.8 * j, b3.y), Vector3(b3.x, H + 0.8 * (j + 1), b3.y), Vector3(a3.x, H + 0.8 * (j + 1), a3.y), -Vector3(a3.x + b3.x, 0, a3.y + b3.y))
		k.band("g.day" if j in [1, 3] else "anc", o, i2, H + 0.8 * (j + 1), false)
	k.flat("anc", Plan.ngon(24, 4.6, 7.5), H + 3.2, false)


## the lamp over a landing: a shallow bowl on an arm out of the wall, white in the old fabric, warm in the Heirs'
static func _brackets(k: Kit) -> void:
	for f: Dictionary in climb():
		if f["name"] in ["", "visor"]:      # (the visors light their own landing. Until 2026-12-24 a lamp hung over their heads, where nobody could see it, and threw a second light)
			continue
		var warm: bool = f["name"] in ["eye", "robing"]
		var a: float = (float(f["a1"]) + float(f["a2"])) * 0.5
		var m := "brass.l" if warm else "ancd.l"
		k.push(Kit.radial(a, float(f["y1"]) + 4.4))
		k.tube(m, Kit.bend(PackedVector3Array([Vector3(AP + 0.1, 0.55, 0), Vector3(16.4, 1.35, 0), Vector3(16.4, 0.42, 0)]), 0.5, 7), 0.026, 8)
		k.tube(m, PackedVector3Array([Vector3(AP + 0.1, 1.55, 0), Vector3(16.95, 1.16, 0)]), 0.014, 6)
		k.push(Transform3D(Basis.IDENTITY, Vector3(16.4, 0.0, 0)))
		k.lathe("g.bowl" if warm else "g.white", PackedVector2Array([Vector2(0.0, 0.10), Vector2(0.20, 0.115), Vector2(0.38, 0.17), Vector2(0.48, 0.26)]), 32)
		k.lathe(m, PackedVector2Array([Vector2(0.475, 0.25), Vector2(0.505, 0.26), Vector2(0.505, 0.30), Vector2(0.46, 0.30)]), 32)
		for j in 3:
			var b := TAU * j / 3.0
			k.tube(m, PackedVector3Array([Vector3(cos(b) * 0.02, 0.62, sin(b) * 0.02), Vector3(cos(b) * 0.48, 0.29, sin(b) * 0.48)]), 0.008, 5)
		k.pop()
		k.pop()


static func _light(z: Node3D) -> void:
	var am := Color(1.0, 0.76, 0.48)
	var wh := Color(0.86, 0.94, 1.0)
	for i in 3:   # the mains fill the middle of the lid: the day comes down round them
		var a := deg_to_rad(40.0 + 120.0 * i)
		z.call("spot", Vector3(cos(a) * 7.4, 91.0, sin(a) * 7.4), Vector3(cos(a) * 5.0, 0, sin(a) * 5.0), wh, 17.0, 104.0, 13.0, {"shadow": true, "fog": 2.4, "att": 0.35, "edge": 0.6, "size": 0.6, "gi": 1.4, "name": "Lantern%d" % i})
	for i in 4:
		var a := TAU * i / 4.0 + 0.3
		z.call("omni", Vector3(cos(a) * 9.0, 84.0, sin(a) * 9.0), wh, 2.2, 26.0, {"att": 0.8, "fog": 0.4})
	for f: Dictionary in climb():
		if f["name"] in ["", "visor"]:
			continue
		var a: float = (float(f["a1"]) + float(f["a2"])) * 0.5
		z.call("omni", Kit.radial(a, float(f["y1"]) + 4.4) * Vector3(16.4, 0, 0), am if f["name"] in ["eye", "robing"] else wh, 2.6, 12.0, {"att": 1.1, "fog": 0.8, "shadow": true, "cube": true, "size": 0.35, "blur": 1.4, "far": 70.0, "name": "Landing"})
	# the visor's passage is lit by its own frames, from inside their heads
	var vf: Dictionary = gate(2)
	var vt := Kit.radial(float(vf["a1"]) - deg_to_rad(16.5), vf["y1"])
	z.call("area", vt * Vector3(16.7, 3.80, 2.55), vt.basis * Vector3(0, -1, 0.0001), 2.2, 3.3, wh, 1.5, 7.0, {"att": 1.0, "fog": 0.3, "spec": 0.2, "nogi": true, "far": 70.0, "name": "Frames"})
	for a: float in [deg_to_rad(112.0), deg_to_rad(68.0)]:
		z.call("omni", Kit.radial(a, 3.4) * Vector3(17.6, 0, 0), am, 1.6, 10.0, {"att": 1.2, "fog": 0.8})
	for i in 6:   # under the kerb of the pool
		var a := TAU * i / 6.0 + 0.5
		z.call("omni", Kit.radial(a, 1.4) * Vector3(10.8, 0, 0), am, 0.9, 12.0, {"att": 1.0, "fog": 0.8})
	# a lamp at every tenth tread of the first climb, let into the wall
	for q: Array in lamps_at():
		z.call("omni", Kit.radial(q[0], float(q[1]) + 2.6) * Vector3(17.6, 0, 0), am if float(q[1]) < 46.0 else wh, 1.15, 8.5, {"att": 1.1, "fog": 0.7, "far": 90.0})
	var face: Dictionary = gate(0)
	var t := Kit.radial(float(face["a1"]) - deg_to_rad(17.5), face["y1"])
	z.call("spot", t * Vector3(15.3, 0.5, 3.4), t * Vector3(16.7, 3.0, -0.8), am, 3.2, 9.0, 34.0, {"shadow": true, "fog": 0.4})
	# four sparks that climb with the paper
	var run: Array = []
	for i in 5:
		run.append(z.call("omni", Vector3(0, 10, 0), am, 1.4, 17.0, {"nogi": true, "fog": 1.2, "att": 1.1, "spec": 0.8}))
	var t0 := [0.0]
	z.call("tick", func(dt: float) -> void:
		t0[0] = float(t0[0]) + dt
		for i in 5:
			var q := fposmod(float(t0[0]) * 9.0 + 16.4 * i, 82.0)
			var a := 2.1 * i
			(run[i] as Node3D).position = Vector3(cos(a) * 3.2, 9.0 + (q if i % 2 == 0 else 82.0 - q), sin(a) * 3.2)
			(run[i] as Light3D).light_energy = 1.4 * smoothstep(0.0, 6.0, q) * smoothstep(82.0, 74.0, q))
	z.call("bounce", Vector3(0, 46.0, 0), Vector3(39.0, 95.0, 39.0), {"interior": true, "energy": 0.63, "prop": 0.6})
	z.call("probe", Vector3(0, 46.0, 0), Vector3(38.0, 94.0, 38.0), {"off": Vector3(8.0, -40.0, 0)})
	z.call("dust", Vector3(0, 40.0, 0), Vector3(26, 80, 26), 500, Color(0.95, 0.96, 1.0), 0.02)


## the lamps let into the wall by the first climb (parts, put by _stair's caller)
static func lamps_at() -> Array:
	var out: Array = []
	for f: Dictionary in climb():
		# (on the pilaster nearest the middle of the flight: between two of them there is a sunk panel, and a lamp hung there stood off its wall)
		var a := deg_to_rad(7.5 + 15.0 * roundf((rad_to_deg(float(f["a0"]) + DTH * FLIGHT * 0.5) - 7.5) / 15.0))
		out.append([a, y_at(a)])
	return out


static func wall_lamps(k: Kit) -> void:
	for q: Array in lamps_at():
		k.put(Parts.sconce(k, "g.warm" if float(q[1]) < 46.0 else "g.white"), Kit.facing_in(q[0], float(q[1]) + 1.9, (AP - 0.26) / cos(deg_to_rad(7.5)) - 0.003))
