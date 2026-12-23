extends RefCounted
## THE THROAT (the stalk, y 0 to 90): the one way up for a person, and it is walked. A white shaft thirty-eight metres across, a
## stair wound on its wall a turn and a half, and in the middle the paper mains, which pass every threshold without stopping. A
## round of black water at the foot holds all of it upside down.
## Three thresholds take three things: THE CLOSED EYE (y 30) one's eyes: the door opens to a bowed head; THE ROBING (y 45) one's
## face: a mask off the wall; THE VISOR (y 60) one's name: the old machine reads a mask and gives it a number.
##   the light: amber sparks climbing the mains, lamps as far as the Heirs' stone goes, then the Ancients' white from above.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

const R := 19.0
const AP := 18.8375           # the wall's apothem (24 sides)
const H := 90.0
const R0 := 14.6              # the stair's inner edge
const R1 := 18.75
const RISE := 1.0 / 6.0
const DTH := -0.017964        # a tread's angle: 0.30 m on the middle line
const T0 := 1.22173           # 70 degrees: the first tread, to the right of the door
const KEYS := ["dark", "ash", "ashd", "cream", "anc", "ancd", "blk", "bas", "brz", "brzb", "brass", "gilt", "carve", "mask", "musl", "blkc", "velv", "cer", "obs",
	"f.flag", "f.black", "f.cer", "g.warm", "g.dim", "g.cyan", "g.white", "g.day"]

## the climb: [first angle, first height, treads], then the landing after it: [name, its arc in degrees]
static func climb() -> Array:
	var out: Array = []
	var a := T0
	var y := 0.0
	for f: Array in [[180, "eye", 24.0], [90, "robing", 34.0], [90, "visor", 24.0], [90, "top", 46.0]]:
		var n: int = f[0]
		var a1 := a + DTH * n
		var y1 := y + RISE * n
		var a2 := a1 - deg_to_rad(f[2])
		out.append({"a0": a, "y0": y, "n": n, "a1": a1, "y1": y1, "a2": a2, "name": f[1]})
		a = a2
		y = y1
	return out


## the tread's height at the angle a (between the flights: the landing's)
static func y_at(a: float) -> float:
	for f: Dictionary in climb():
		if a >= f["a1"]:
			return f["y0"] + (f["a0"] - a) / -DTH * RISE
		if a >= f["a2"]:
			return f["y1"]
	return 75.0


static func materials(_mats: Object) -> void:
	pass


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, 0.1, 17.6), 0.0])
	_shaft(k)
	_mains(k)
	_stair(k)
	_eye(k, z)
	_robing(k, z)
	_visor(k, z)
	_top(k, z)
	_light(z)


static func _shaft(k: Kit) -> void:
	# one side of the wall five metres high: below, the Heirs' stone; above the first threshold, the thing they lined
	var W := 2.4801
	var lo := k.part("th_lo", 0.0)
	lo.quad("dark", Vector3(-W, 0, 0), Vector3(W, 0, 0), Vector3(W, 5, 0), Vector3(-W, 5, 0), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		lo.bx("ashd", minf(s * W, s * 2.12), 0.0, 0.0, maxf(s * W, s * 2.12), 5.0, 0.26, 0.03, "ntb")
	lo.bx("ashd", -2.12, 4.62, 0.0, 2.12, 5.0, 0.20, 0.03, "nwe")
	lo.bx("ashd", -2.12, 0.0, 0.0, 2.12, 0.22, 0.14, 0.03, "nwe")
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
			hi.bx("anc", minf(s * 1.9, s * 0.42), 0.18, 0.0, maxf(s * 1.9, s * 0.42), 4.82, 0.07, 0.05, "n")
		hi.bx("ancd", -0.30, 0.0, 0.0, 0.30, 5.0, 0.03, 0.0, "ntb")
		hi.bx("g.cyan" if v == 1 else "ancd", -0.035, 0.0, 0.03, 0.035, 5.0, 0.05, 0.0, "ntb")
		hi.bx("ancd", -2.25, 4.94, 0.0, 2.25, 5.0, 0.05, 0.0, "n")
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
			k.sol_box(-2.6, 7.0, -1.0, 2.6, H, 0.0)
			for s: float in [-1.0, 1.0]:
				k.sol_box(minf(s * 2.6, s * 2.2), -1.0, -1.0, maxf(s * 2.6, s * 2.2), 7.0, 0.0)
			k.wall("dark", Vector2(-2.48, 0), Vector2(2.48, 0), 0.6, 0.0, 10.0, [{"s": 2.48, "w": 4.4, "h": 7.0}], {"at": Vector2(0, 5), "sillkey": "bas", "solid": false})
			k.bx("ashd", -2.6, 7.0, 0.0, 2.6, 7.5, 0.5, 0.05, "n")
			k.bx("ashd", -2.6, 7.5, 0.0, 2.6, 8.1, 0.3, 0.05, "n")
		k.pop()
	# where the Heirs' lining stops: three steps back to the white
	for j in 3:
		var rr := AP - 0.42 + 0.14 * j
		var o := Plan.ngon(24, rr / 0.99144, 7.5)
		k.taper("ashd", Plan.ngon(24, R - 0.02, 7.5), 29.6 + 0.4 * j, o, 29.6 + 0.4 * j, {"top": false})
		k.band("ashd", Plan.ngon(24, R - 0.02, 7.5), o, 30.0 + 0.4 * j)
		for i in 24:
			var a := o[i]
			var b := o[(i + 1) % 24]
			k.quad("brz" if j == 1 else "ashd", Vector3(a.x, 29.6 + 0.4 * j, a.y), Vector3(b.x, 29.6 + 0.4 * j, b.y), Vector3(b.x, 30.0 + 0.4 * j, b.y), Vector3(a.x, 30.0 + 0.4 * j, a.y), -Vector3(a.x + b.x, 0, a.y + b.y))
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
			k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(7.4 * s, y, 17.35)))
			k.lathe("brz", PackedVector2Array([Vector2(0.44, -0.6), Vector2(0.66, -0.6), Vector2(0.66, -0.6), Vector2(0.66, 0.0), Vector2(0.66, 0.0), Vector2(0.44, 0.0)]), 20)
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


static func _stair(k: Kit) -> void:
	for f: Dictionary in climb():
		var y0: float = f["y0"]
		var low := y0 < 29.0
		var key := "cream" if low else "anc"
		k.helix(key, Vector2.ZERO, R0, R1, y0, f["a0"], DTH, RISE, f["n"], {"thick": 0.62, "nose": "brass" if low else "ancd", "per": 5})
		var mm: int = maxi(3, int(rad_to_deg(float(f["a1"]) - float(f["a2"])) / 4.0))
		k.arc("f.flag" if low else "f.cer", Vector2.ZERO, R0, R1 + 0.2, f["a1"], f["a2"], f["y1"], 0.62, mm, {"under": key})
		# the parapet, following tread and landing, a bronze rail on it
		var a0: float = f["a0"]
		var a1: float = f["a1"]
		var a2: float = f["a2"]
		var rail := func(a: float) -> float: return y0 + (a0 - a) / -DTH * RISE
		k.helix_wall(key, Vector2.ZERO, R0 - 0.02, 0.30, 1.72, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) - 0.62)
		k.helix_wall("brass", Vector2.ZERO, R0 - 0.02, 0.36, 0.07, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) + 1.10, {"solid": false})
		var yl: float = f["y1"]
		k.helix_wall(key, Vector2.ZERO, R0 - 0.02, 0.30, 1.72, a1, a2, mm, func(_a: float) -> float: return yl - 0.62)
		k.helix_wall("brass", Vector2.ZERO, R0 - 0.02, 0.36, 0.07, a1, a2, mm, func(_a: float) -> float: return yl + 1.10, {"solid": false})
		# the line of light under its inner edge: from the floor it draws the whole climb
		var gl := "g.warm" if y0 < 44.0 else "g.white"
		k.helix_wall(gl, Vector2.ZERO, R0 - 0.20, 0.06, 0.13, a0, a1, int(int(f["n"]) / 3.0), func(a: float) -> float: return float(rail.call(a)) - 0.52, {"solid": false})
		k.helix_wall(gl, Vector2.ZERO, R0 - 0.20, 0.06, 0.13, a1, a2, mm, func(_a: float) -> float: return yl - 0.52, {"solid": false})
		# a stepped string of brackets where the stair meets the wall
		for q in 2:
			var d := 0.5 - 0.22 * q
			k.helix_wall(key, Vector2.ZERO, R1 - d * 0.5 + 0.1, d + 0.2, 0.42, a0, a1, int(int(f["n"]) / 4.0), func(a: float) -> float: return float(rail.call(a)) - 1.0 - 0.42 * q, {"solid": false})
			k.helix_wall(key, Vector2.ZERO, R1 - d * 0.5 + 0.1, d + 0.2, 0.42, a1, a2, mm, func(_a: float) -> float: return yl - 1.0 - 0.42 * q, {"solid": false})
	wall_lamps(k)
	k.push(Kit.radial(T0 + 0.004))
	k.sb("cream", R0 - 0.3, 0.0, -0.05, R0 + 0.26, 1.5, 0.5, 0.03, "b")
	k.bx("brass", R0 - 0.36, 1.5, -0.11, R0 + 0.32, 1.58, 0.56, 0.02)
	k.pop()


## the wall across the stair a threshold is: its frame (x outward, z toward the climber), the way through at x = 16.7
static func _bar(k: Kit, key: String, trim: String, th: float, y: float, w: float, h: float, o := {}) -> Transform3D:
	var t := Kit.radial(th, y)
	k.push(t)
	k.wall(key, Vector2(13.7, 0), Vector2(18.95, 0), 1.7, 0.0, 9.0, [{"s": 3.0, "w": w, "h": h, "head": o.get("head", "flat"), "n": 4, "rise": o.get("rise", 0.0)}], {"at": Vector2(16.7, 9), "orders": 3, "od": 0.16, "os": 0.17, "back": true, "revkey": trim, "sillkey": o.get("sill", "blk")})
	# its inner end, a stepped pier that hangs below the landing, and its stepped head
	k.prism(key, Kit.cruci(0.75, 1.15, 2, 0.16, Vector2(13.4, -0.85)), -1.6, 9.6)
	for j in 4:
		k.taper(key, Kit.cruci(0.75 - 0.16 * (j + 1), 1.15 - 0.2 * (j + 1), 2, 0.06, Vector2(13.4 + 0.12 * (j + 1), -0.85)), -1.6 - 0.8 * (j + 1), Kit.cruci(0.75 - 0.16 * j, 1.15 - 0.2 * j, 2, 0.08, Vector2(13.4 + 0.12 * j, -0.85)), -1.6 - 0.8 * j, {"bot": true, "top": false})
	k.sol_box(12.65, -1.0, -2.0, 14.15, 9.6, 0.3)
	for j in 3:
		var g := 0.30 - 0.10 * j
		k.bx(trim if j == 1 else key, 13.0 - g, 9.0 + 0.42 * j, -1.7 - g, 18.95, 9.42 + 0.42 * j, g, 0.03, "be" if j > 0 else "e")
	k.bx(key, 13.3, 10.26, -1.5, 18.95, 11.2, -0.2, 0.05, "be")
	k.pop()
	return t


static func _eye(k: Kit, z: Node3D) -> void:
	var f: Dictionary = climb()[0]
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
		{"near": 5.0, "speed": 0.34, "travel": 0.94, "when": func() -> bool: return bool(host.call("bowed"))})
	z.set_meta("eye_door", d)
	z.call("use", t * Vector3(16.7, 1.5, 0.6), "Lower your eyes", func(_c: Dictionary) -> bool:
		host.call("bow")
		return true, {"sub": "It does not open to a face that looks at it", "reach": 4.4, "until": func() -> bool: return float(d["open"]) > 0.3})
	for s: float in [-1.0, 1.0]:
		k.put(Parts.sconce(k), t * Transform3D(Basis.IDENTITY, Vector3(16.7 + s * 1.98, 2.0, 0.0)))


static func _robing(k: Kit, z: Node3D) -> void:
	var f: Dictionary = climb()[1]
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
	var mid := deg_to_rad(15.0 * (ai - 0.0))
	for q in 2:
		var a := deg_to_rad(15.0 * (ai - q))
		var fr := Kit.facing_in(a, y, AP)
		k.push(fr)
		k.bx("brz", -2.16, 0.70, 0.0, 2.16, 3.42, 0.07, 0.02, "n")
		k.bx("velv", -2.08, 0.78, 0.07, 2.08, 3.36, 0.085, 0.0, "n")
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
	var fr2 := Kit.facing_in(deg_to_rad(15.0 * (ai - 2)), y, AP)
	k.push(fr2)
	k.tube("brass", PackedVector3Array([Vector3(-1.9, 2.05, 0.55), Vector3(1.9, 2.05, 0.55)]), 0.022, 6)
	for x: float in [-1.85, 1.85]:
		k.tube("brass", PackedVector3Array([Vector3(x, 2.05, 0.0), Vector3(x, 2.05, 0.55)]), 0.022, 6)
	k.pop()
	var rb := k.part("robe", 60.0)
	rb.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 1.88, 0)))
	Parts.curtain(rb, "blkc", 0.52, 1.55, 4, 0.055, 0.7)
	rb.pop()
	rb.tube("brass", PackedVector3Array([Vector3(0, 2.05, 0), Vector3(0, 1.9, 0)]), 0.008, 5)
	for j in 9:
		k.put("robe", fr2 * Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.1)), Vector3(-1.6 + 0.4 * j, 0, 0.55)))
	var mp := Kit.facing_in(mid, y, AP)
	z.call("use", mp * Vector3(0, 1.4, 0.8), "Take a mask", func(_c: Dictionary) -> bool:
		host.call("wear_mask", true)
		return true, {"sub": "Porcelain, unmarked. It fits everyone.", "reach": 3.0, "until": func() -> bool: return bool(host.call("has", "mask"))})
	# out by a door that wants no face
	var t2 := _bar(k, "anc", "brzb", a1 - deg_to_rad(27.5), y, 2.7, 4.6, {"sill": "anc"})
	z.call("bronze", "Robing", t2 * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, -0.95)), 2.7, 4.6, {"near": 4.6, "when": func() -> bool: return bool(host.call("has", "mask"))})
	z.set_meta("robing", [t, t2, mp])


static func _visor(k: Kit, z: Node3D) -> void:
	var f: Dictionary = climb()[2]
	var y: float = f["y1"]
	var th: float = float(f["a1"]) - deg_to_rad(16.5)
	var t := _bar(k, "anc", "ancd", th, y, 2.6, 4.4, {"sill": "anc"})
	var host: Node = z.get("host")
	# rings of the old white one walks through before the door, and the plane of light that reads
	for j in 4:
		k.push(t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, 1.0 + 1.05 * j)))
		k.rib("anc", Vector2(-1.95, 0), Vector2(1.95, 0), 0.36, 0.0, 4.6, {"s": 1.95, "w": 2.9, "h": 4.0, "head": "step", "n": 4, "rise": 0.8}, {"orders": 1, "od": 0.05, "os": 0.14, "revkey": "ancd"})
		k.bx("anc", -1.95, 4.6, -0.18, 1.95, 4.75, 0.18, 0.02)
		for s: float in [-1.0, 1.0]:
			k.bx("anc", minf(s * 1.95, s * 1.96), 0.0, -0.18, maxf(s * 1.95, s * 1.96), 4.6, 0.18, 0.0, "tb")
			k.bx("g.cyan", minf(s * 1.435, s * 1.45), 0.4, -0.02, maxf(s * 1.435, s * 1.45), 3.0, 0.02, 0.0)
			k.sol_box(minf(s * 1.45, s * 1.95), 0.0, -0.18, maxf(s * 1.45, s * 1.95), 4.6, 0.18)
		k.pop()
	var sc := Kit.new()
	sc.panel("scan", Vector3(-1.42, 0, 0), Vector3(1.42, 0, 0), Vector3(1.42, 3.9, 0), Vector3(-1.42, 3.9, 0), Vector3.BACK)
	var sm: Node3D = z.call("mover", "Scan", sc, t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0.02, 2.6)))
	var scl: Light3D = z.call("omni", t * Vector3(16.7, 1.8, 2.6), Color(0.2, 0.85, 1.0), 0.0, 7.0, {"nogi": true, "fog": 1.5, "name": "ScanLamp"})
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
				host.call("toast", "Read", "One mask. No name behind it that the Roll knows. You are given a number, and the door.", 7.0)
		var q := float(st["t"])
		var on := 0.10 if q < 0.0 else (0.35 + 0.65 * absf(sin(q * 2.2)))
		sm.transform = t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0.02, (2.6 if q < 0.0 else 4.0 - 3.0 * absf(sin(q * 1.9)))))
		scl.position = sm.position + Vector3(0, 1.8, 0)
		scl.light_energy = on * 1.6
		((z.get("mats") as Object).call("mat", "scan") as ShaderMaterial).set_shader_parameter("k", on))
	z.call("door", "Visor", t * Transform3D(Basis.IDENTITY, Vector3(16.7, 0, -0.95)), 2.6, 4.4, func(q: Kit) -> void: _white_leaf(q, 1.296, 4.4, -1.0), func(q: Kit) -> void: _white_leaf(q, 1.296, 4.4, 1.0), {"near": 4.0, "when": gate, "speed": 1.4})
	z.set_meta("visor", t)


static func _white_leaf(q: Kit, w: float, h: float, s: float) -> void:
	q.bx("anc", minf(s * 0.004, s * w), 0.0, -0.07, maxf(s * 0.004, s * w), h, 0.07, 0.03)
	for f: float in [-1.0, 1.0]:
		q.bx("anc", minf(s * 0.16, s * (w - 0.16)), 0.25, minf(f * 0.07, f * 0.11), maxf(s * 0.16, s * (w - 0.16)), h * 0.46, maxf(f * 0.07, f * 0.11), 0.03)
		q.bx("anc", minf(s * 0.16, s * (w - 0.16)), h * 0.5, minf(f * 0.07, f * 0.11), maxf(s * 0.16, s * (w - 0.16)), h - 0.25, maxf(f * 0.07, f * 0.11), 0.03)
		q.bx("ancd", minf(s * 0.004, s * 0.05), 0.0, minf(f * 0.07, f * 0.08), maxf(s * 0.004, s * 0.05), h, maxf(f * 0.07, f * 0.08), 0.0)


static func _top(k: Kit, z: Node3D) -> void:
	# where the landing ends, and with it the climb: the parapet comes round
	k.push(Kit.radial(float(climb()[3]["a2"]), 75.0))
	k.sb("anc", R0 - 0.17, -0.62, 0.0, R1 + 0.25, 1.10, 0.30, 0.02, "b")
	k.bx("brass", R0 - 0.20, 1.10, -0.03, R1 + 0.25, 1.17, 0.33, 0.012, "b")
	k.pop()
	# the landing under the lantern: the trunk's car, in the wall
	var a := deg_to_rad(-495.0)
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
	k.flat("anc", Plan.ngon(24, 4.7, 7.5), H + 3.2, false)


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
		var a: float = (float(f["a1"]) + float(f["a2"])) * 0.5
		var c: Color = am if f["name"] in ["eye", "robing"] else wh
		z.call("omni", Kit.radial(a, float(f["y1"]) + 4.4) * Vector3(16.4, 0, 0), c, 2.6, 12.0, {"att": 1.1, "fog": 0.8, "shadow": true, "far": 70.0})
	for a: float in [deg_to_rad(112.0), deg_to_rad(68.0)]:
		z.call("omni", Kit.radial(a, 3.4) * Vector3(17.6, 0, 0), am, 1.6, 10.0, {"att": 1.2, "fog": 0.8})
	for i in 6:   # under the kerb of the pool
		var a := TAU * i / 6.0 + 0.5
		z.call("omni", Kit.radial(a, 1.4) * Vector3(10.8, 0, 0), am, 0.9, 12.0, {"att": 1.0, "fog": 0.8})
	# a lamp at every tenth tread of the first climb, let into the wall
	for q: Array in lamps_at():
		z.call("omni", Kit.radial(q[0], float(q[1]) + 2.6) * Vector3(17.6, 0, 0), am if float(q[1]) < 46.0 else wh, 1.15, 8.5, {"att": 1.1, "fog": 0.7, "far": 90.0})
	var face: Dictionary = climb()[0]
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
	z.call("bounce", Vector3(0, 46.0, 0), Vector3(39.0, 95.0, 39.0), {"interior": true, "energy": 0.9, "prop": 0.6})
	z.call("probe", Vector3(0, 46.0, 0), Vector3(38.0, 94.0, 38.0), {"off": Vector3(8.0, -40.0, 0)})
	z.call("dust", Vector3(0, 40.0, 0), Vector3(26, 80, 26), 500, Color(0.95, 0.96, 1.0), 0.02)


## the lamps let into the wall by the first climb (parts, put by _stair's caller)
static func lamps_at() -> Array:
	var out: Array = []
	for f: Dictionary in climb():
		for i in int(int(f["n"]) / 22):
			var a := float(f["a0"]) + DTH * (11.0 + 22.0 * i)
			out.append([a, y_at(a)])
	return out


static func wall_lamps(k: Kit) -> void:
	for q: Array in lamps_at():
		k.put(Parts.sconce(k, "g.warm" if float(q[1]) < 46.0 else "g.white"), Kit.facing_in(q[0], float(q[1]) + 1.9, 18.62))
