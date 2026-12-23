extends RefCounted
## THE HALL OF LAST LIGHT and the three rooms after it (module H, the north point): where an Heir withdraws. "The living turn at
## every door. The light goes straight." Four rooms on the building's meridian, each half as high as the one before (28, 15, 8, 4.6 m),
## every door shut behind whoever has gone through it. Over the doors there is another row of openings, and they lie on a line that
## falls 28.7 degrees: the sun's, at noon, on the shortest day. Eleven months of the year the top of the light stops somewhere on the
## far wall, under a gilt bar with that month's mark. On one day it reaches the highest opening, goes in, crosses the Unrobing over
## everybody's head, comes through the next wall and lands on the face of whoever is sitting in the carver's chair.
## Local axes: +z the prow's window (due north), -z back into the building. The gallery enters at -120 degrees.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const DR := 11.0                         # the drum
const DAP := 10.6252
const DH := 28.0
const UC := Vector2(0, -20.2)            # the Unrobing: a hexagon
const UR := 7.0
const UAP := 6.0622
const UH := 14.6
const CC := Vector2(0, -35.5)            # the Carving Room
const CR := 6.2
const CAP := 5.3694
const CH := 7.2
const VC := Vector2(0, -47.8)            # the Chamber of Withdrawal
const VR := 3.8
const VAP := 3.727
const VH := 3.7
const S := Vector3(0.0, 0.4802, 0.8771)  # toward the noon sun of day 277: Plan.sun
const SLOPE := 0.5475
const FACE := Vector3(0, 1.32, -34.2)    # where the face of whoever sits in the chair is
const BEAM := 0.55                       # half the height of the shaft that gets there
const SW := 1.1                          # ... and its width

const KEYS := ["cream", "ash", "ashd", "cal", "blk", "alab", "obs", "brz", "brzb", "brass", "gilt", "iron", "verd", "neph", "musl", "velv", "dam", "blkc", "mask", "wood", "cel", "parch", "rug",
	"f.pale", "f.black", "g.warm", "g.dim", "g.white", "g.neph", "g.off", "glass", "water"]


static func materials(mats: Object) -> void:
	mats.call("add", "white", {"lib": "stone.marble.calacatta", "tile": 3.0, "tint": "f2eee6", "sat": 0.35, "calm": 0.75, "rough_add": 0.2, "gi": Color(0.84, 0.82, 0.78)})
	mats.call("add", "rough", {"lib": "stone.travertine", "tile": 0.9, "tint": "f0ece4", "sat": 0.3, "rough_add": 0.3, "nscale": 1.6})


## the height of the noon ray that ends on the sitter's face, at z
static func ray(z: float) -> float:
	return FACE.y + (z - FACE.z) * SLOPE


## the opening over a door for a wall between z0 (nearer the sun) and z1: what it needs on a face at zf that runs to zm
static func over(zf: float, zm: float, s: float) -> Dictionary:
	var y0 := minf(ray(zf), ray(zm)) - BEAM
	var y1 := maxf(ray(zf), ray(zm)) + BEAM
	return {"s": s, "w": SW, "y": y0, "h": y1 - y0, "shut": true}


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(-3.2, 0.1, -4.2), 150.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"sky": true, "sun": true, "sun_out": true, "ambe": 0.05, "ambc": Color(0.60, 0.73, 1.0), "skyc": 0.0, "haze": 0.0, "fog": 5.0, "gif": 0.08, "exp": 0.84}, true)
	z.set("spec", sp)
	# (the beam wants thick air; the rooms behind it want none, and an eye that has opened)
	z.set_meta("airs", [{"box": AABB(Vector3(-7.4, -0.5, -27.6), Vector3(14.8, 16.0, 14.4)), "fog": 1.7, "gif": 0.05, "exp": 1.26},
		{"box": AABB(Vector3(-6.6, -0.5, -42.4), Vector3(13.2, 10.0, 14.3)), "fog": 4.0, "gif": 0.08, "exp": 1.35},
		{"box": AABB(Vector3(-4.2, -0.5, -52.0), Vector3(8.4, 6.0, 9.2)), "fog": 5.0, "gif": 0.12, "exp": 1.18}])
	_drum(k, z)
	_unrobing(k, z)
	_carving(k, z)
	_withdrawal(k, z)
	_light(k, z)
	_uses(k, z)


# ------------------------------------------------------------------ the drum
static func _drum(k: Kit, z: Node3D) -> void:
	var p := Plan.ngon(12, DR, 15.0)
	# the floor: white, a black ring, the meridian, and the disc on which one turns
	k.flat("f.pale", Plan.ngon(12, DR + 0.6, 15.0), 0.0)
	k.sol_floor(Plan.ngon(12, DR + 1.6, 15.0), 0.0, 0.8)
	k.band("blk", Plan.ngon(12, DR - 0.55, 15.0), Plan.ngon(12, DR - 1.35, 15.0), 0.004)
	k.band("brass", Plan.ngon(12, DR - 1.35, 15.0), Plan.ngon(12, DR - 1.41, 15.0), 0.005)
	k.band("blk", Plan.ngon(72, 1.60), Plan.ngon(72, 1.12), 0.005)
	k.band("brass", Plan.ngon(72, 1.66), Plan.ngon(72, 1.60), 0.006)
	k.flat("brass", Plan.ngon(24, 0.20), 0.006)
	for q: Array in [[1.12, 9.62], [-9.62, -1.12]]:
		k.bx("brass", -0.035, 0.0, q[0], 0.035, 0.007, q[1], 0.0, "bnsew")
	# the gallery's line comes in and stops at the disc; the sill it crosses is as deep as the two walls and what lies between them
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(30.0)), Vector3.ZERO))
	k.bx("brass", -0.035, 0.0, -13.6, 0.035, 0.0065, -1.62, 0.0, "bnsew")
	k.flat("blk", Plan.rect(-2.32, -13.62, 2.32, -10.72), 0.003)
	k.sol_box(-3.0, -0.8, -14.2, 3.0, 0.0, -10.0)
	k.wall("white", Vector2(-4, -12.42), Vector2(4, -12.42), 1.18, 0.0, 9.6, [{"s": 4.0, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true}], {"at": Vector2.ZERO, "orders": 0, "revkey": "white"})
	k.pop()
	# where the top of the light falls at noon, month by month: six bars on the floor, four on the far wall, and the opening
	for j in 6:
		var alt := deg_to_rad(74.8 - 6.4 * j)
		var zz := DAP - 26.6 / tan(alt)
		k.bx("brass", -0.60 - 0.06 * j, 0.0, zz - 0.03, 0.60 + 0.06 * j, 0.008, zz + 0.03, 0.0, "bnsew")
		k.bx("blk", -0.60 - 0.06 * j - 0.14, 0.0, zz - 0.07, -0.60 - 0.06 * j - 0.02, 0.008, zz + 0.07, 0.0, "bnsew")
	# the walls: a window, a door under an opening, the gallery's mouth and its blind twin, eight panels of reeds
	for j in 12:
		var a := p[j]
		var b := p[(j + 1) % 12]
		var mid := (a + b) * 0.5
		var w := a.distance_to(b) * 0.5
		var o := {"at": Vector2.ZERO, "orders": 3, "od": 0.14, "os": 0.16, "revkey": "white", "sillkey": "brass"}
		if j == 2:
			k.wall("white", a, b, 1.45, 0.0, DH, [{"s": w, "w": 4.4, "y": 0.62, "h": 27.0, "head": "step", "n": 4, "rise": 4.6, "shut": true}], o)
		elif j == 8:
			k.wall("white", a, b, 1.757, 0.0, DH, [{"s": w, "w": 2.0, "y": 0.0, "h": 3.6}, over(-DAP, -12.38, w)], o.merged({"orders": 1, "od": 0.12, "os": 0.12}, true))
			_ladder(k)
		elif j == 7:
			k.wall("white", a, b, 1.8, 0.0, DH, [{"s": w, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true}], o.merged({"od": 0.10, "os": 0.12}, true))
		elif j == 9:
			k.wall("white", a, b, 0.8, 0.0, DH, [{"s": w, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true, "shut": true, "fill": "alab", "fill_d": 0.55, "metres": true}], o.merged({"od": 0.10, "os": 0.12}, true))
		else:
			k.wall("white", a, b, 0.8, 0.0, DH, [{"s": w, "w": 3.7, "y": 1.1, "h": 24.6, "head": "step", "n": 4, "rise": 2.6, "shut": true, "fill": "white", "fill_d": 0.72, "metres": true}], o)
			var n := -mid.normalized()
			k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y)))
			for q in 7:
				var x := -1.56 + 0.52 * q
				var top := 25.4 - 0.62 * absf(q - 3.0) - (0.4 if absf(q - 3.0) > 2.0 else 0.0)
				_reed(k, "white", x, 1.1, top, 0.235, -0.66)
			if j in [0, 4, 6, 10]:
				k.sb("blk", -1.7, 0.0, 0.10, 1.7, 0.46, 0.62, 0.02, "bn")
			k.pop()
		# a shaft at each corner, foot to roof
		var c := a.normalized() * (DR - 0.10)
		k.lathe_at("white", c, PackedVector2Array([Vector2(0.52, 0.0), Vector2(0.52, 0.55), Vector2(0.40, 0.62), Vector2(0.33, 0.70), Vector2(0.33, 26.4), Vector2(0.42, 26.5), Vector2(0.42, 26.9), Vector2(0.55, 27.0), Vector2(0.55, 28.0)]), 14)
		k.lathe_at("brass", c, PackedVector2Array([Vector2(0.335, 1.2), Vector2(0.35, 1.21), Vector2(0.35, 1.27), Vector2(0.335, 1.28)]), 14)
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.4, 6.0)
	# the roof: five rings, each a hand higher, and a white disc in the middle
	for q in 5:
		var r0 := DR + 0.2 - 1.75 * q
		var r1 := r0 - 1.75
		var y := DH + 0.36 * q
		k.band("white", Plan.ngon(12, r0, 15.0), Plan.ngon(12, r1, 15.0), y, false)
		var e := Plan.ngon(12, r1, 15.0)
		for j in 12:
			var a := e[j]
			var b := e[(j + 1) % 12]
			var n := -((a + b) * 0.5).normalized()
			k.quad("white", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.36, b.y), Vector3(a.x, y + 0.36, a.y), Vector3(n.x, 0, n.y))
	k.flat("white", Plan.ngon(12, DR + 0.2 - 8.75, 15.0), DH + 1.8, false)
	# the window's grid: bronze, thin, seven lights across
	var op := {"s": 0.0, "w": 4.4, "y": 0.62, "h": 27.0, "head": "step", "n": 4, "rise": 4.6}
	k.push(k.at(Vector3(0, 0, DAP + 1.15), PI))
	Parts.tracery(k, "brz", op, 4, 3.0, 0.09, 0.18)
	Parts.tracery(k, "brz", op, 8, 1.0, 0.026, 0.05)
	k.quad("glass", Vector3(-2.2, 0.62, -0.06), Vector3(2.2, 0.62, -0.06), Vector3(2.2, 27.6, -0.06), Vector3(-2.2, 27.6, -0.06), Vector3.BACK)
	k.pop()
	k.sol_box(-2.4, 0.0, DAP + 0.4, 2.4, 6.0, DAP + 1.0)
	z.call("bronze", "Unrobe", k.at(Vector3(0, 0, -12.38)), 2.0, 3.6, {"near": 2.6, "when": _only(z, -12.6), "key": "brzb"})


## a half-round reed on a wall at z = zb: x its middle, r its radius
static func _reed(k: Kit, key: String, x: float, y0: float, y1: float, r: float, zb: float) -> void:
	var r0 := PackedVector3Array()
	var r1 := PackedVector3Array()
	for j in 9:
		var a := PI * j / 8.0
		r0.append(Vector3(x - cos(a) * r, y0, zb + sin(a) * r))
		r1.append(Vector3(x - cos(a) * r, y1, zb + sin(a) * r))
	k.sheet(key, [r0, r1], false, 1.0)
	var cap := PackedVector2Array()
	for v: Vector3 in r1:
		cap.append(Vector2(v.x, v.z))
	k.flat(key, cap, y1)


## the ladder of days on the far wall: how high the top of the light comes at noon, month by month, up to the opening
static func _ladder(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, -DAP)))
	for q: Array in [[6.0, 1.0], [8.2, 1.3], [10.2, 1.65], [11.7, 2.05]]:
		k.bx("gilt", -float(q[1]), float(q[0]) - 0.035, 0.0, float(q[1]), float(q[0]) + 0.035, 0.035, 0.0, "n")
		for s: float in [-1.0, 1.0]:
			k.bx("gilt", s * float(q[1]) - 0.05, float(q[0]) - 0.13, 0.0, s * float(q[1]) + 0.05, float(q[0]) + 0.13, 0.05, 0.0, "n")
	k.bx("gilt", -0.018, 4.1, 0.0, 0.018, 12.3, 0.02, 0.0, "nb")
	var o := over(-DAP, -12.38, 0.0)
	for q in 3:      # the opening's own frame: three steps
		var g := 0.16 + 0.16 * q
		var y0: float = float(o["y"]) - g
		var y1: float = float(o["y"]) + float(o["h"]) + g
		var d := 0.12 - 0.04 * q
		for s: float in [-1.0, 1.0]:
			k.bx("gilt" if q == 0 else "white", s * (SW * 0.5 + g - 0.08) - 0.08, y0, 0.0, s * (SW * 0.5 + g - 0.08) + 0.08, y1, d, 0.0, "n")
		k.bx("gilt" if q == 0 else "white", -SW * 0.5 - g + 0.16, y1 - 0.16, 0.0, SW * 0.5 + g - 0.16, y1, d, 0.0, "new")
		k.bx("gilt" if q == 0 else "white", -SW * 0.5 - g + 0.16, y0, 0.0, SW * 0.5 + g - 0.16, y0 + 0.16, d, 0.0, "new")
	k.pop()


## a door for one direction: only whoever is on the sun's side of it is let through
static func _only(z: Node3D, zd: float) -> Callable:
	var host: Node = z.get("host")
	return func() -> bool:
		return ((z as Node3D).transform.affine_inverse() * (host.call("eye_feet") as Vector3)).z > zd - 0.35


## the piece of masonry between two faces' openings, seen from below: x half width, y0..y1, at zm
static func _plug(k: Kit, key: String, hx: float, y0: float, y1: float, zm: float) -> void:
	k.bx(key, -hx, y0, zm - 0.05, hx, y1, zm + 0.05, 0.0, "")


# ------------------------------------------------------------------ the Unrobing
static func _unrobing(k: Kit, z: Node3D) -> void:
	var p := Plan.hexagon(UR, 0.0, UC)
	k.flat("f.black", Plan.hexagon(UR + 0.5, 0.0, UC), 0.0)
	k.sol_floor(Plan.hexagon(UR + 1.4, 0.0, UC), 0.0, 0.8)
	k.sol_box(-1.6, -0.8, -15.0, 1.6, 0.0, -10.0)
	k.band("brass", Plan.hexagon(UR - 0.9, 0.0, UC), Plan.hexagon(UR - 0.95, 0.0, UC), 0.004)
	for q: Array in [[-18.95, -12.4], [-28.2, -21.45]]:
		k.bx("brass", -0.035, 0.0, q[0], 0.035, 0.007, q[1], 0.0, "bnsew")
	for j in 6:
		var a := p[j]
		var b := p[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (UC - mid).normalized()
		var o := {"at": UC, "orders": 2, "od": 0.12, "os": 0.14, "revkey": "ash", "sillkey": "brass"}
		if j == 1:
			k.wall("ash", a, b, 1.757, 0.0, UH, [{"s": 3.5, "w": 2.0, "y": 0.0, "h": 3.6}, over(-14.14, -12.38, 3.5)], o.merged({"orders": 1}, true))
		elif j == 4:
			k.wall("ash", a, b, 1.935, 0.0, UH, [{"s": 3.5, "w": 1.8, "y": 0.0, "h": 3.2}, over(-26.26, -28.2, 3.5)], o.merged({"orders": 1}, true))
		else:
			k.wall("ash", a, b, 1.7, 0.0, UH, [{"s": 3.5, "w": 3.4, "y": 0.0, "h": 8.2, "head": "step", "n": 5, "rise": 2.6, "nosill": true, "shut": true, "fill": "velv", "fill_d": 1.6, "metres": true}], o)      # (lined like an instrument's case: black glass behind the robes gave nothing back)
			k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y)))
			k.bx("blk", -1.7, 0.0, -1.6, 1.7, 0.16, -0.1, 0.012, "bnew")
			k.sol_box(-1.7, 0.0, -1.7, 1.7, 3.0, -0.5)
			_robe(k, z, j)
			k.pop()
	for j in 6:
		var c := UC + (p[j] - UC) * 0.975
		k.prism("ash", Plan.hexagon(0.46, 0.0, c), 0.0, UH, {"top": false})
		k.prism("blk", Plan.hexagon(0.56, 0.0, c), 0.0, 0.5)
	# the ceiling steps in twice
	var y := UH
	for q in 3:
		var r0 := UR + 0.1 - 1.35 * q
		var r1 := r0 - 1.35
		k.band("ash", Plan.hexagon(r0, 0.0, UC), Plan.hexagon(r1, 0.0, UC), y, false)
		var e := Plan.hexagon(r1, 0.0, UC)
		for j in 6:
			var a := e[j]
			var b := e[(j + 1) % 6]
			var n := (UC - (a + b) * 0.5).normalized()
			k.quad("ash", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.42, b.y), Vector3(a.x, y + 0.42, a.y), Vector3(n.x, 0, n.y))
		y += 0.42
	k.flat("ashd", Plan.hexagon(UR + 0.1 - 4.05, 0.0, UC), y, false)
	# where the two faces' openings do not meet
	var d0 := over(-DAP, -12.38, 0.0)
	var d1 := over(-14.14, -12.38, 0.0)
	_plug(k, "ash", SW * 0.5 + 0.2, float(d1["y"]) + float(d1["h"]), float(d0["y"]) + float(d0["h"]) + 0.3, -12.38)
	_plug(k, "ash", SW * 0.5 + 0.2, float(d1["y"]) - 0.3, d0["y"], -12.38)
	# water to put one's hands in, in the way
	k.push(Transform3D(Basis.IDENTITY, Vector3(UC.x, 0, UC.y)))
	k.prism("blk", Plan.hexagon(1.18), 0.0, 0.14)
	k.lathe("cal", PackedVector2Array([Vector2(0.30, 0.14), Vector2(0.22, 0.24), Vector2(0.20, 0.52), Vector2(0.52, 0.66), Vector2(0.92, 0.80), Vector2(0.96, 0.86), Vector2(0.92, 0.88), Vector2(0.80, 0.84)]), 40)
	k.lathe("blk", PackedVector2Array([Vector2(0.80, 0.84), Vector2(0.55, 0.74), Vector2(0.0, 0.70)]), 40)
	k.flat("water", Plan.ngon(40, 0.855), 0.855)
	k.sol_cyl(Vector3.ZERO, 1.0, 0.9)
	k.pop()
	z.call("bronze", "Carve", k.at(Vector3(0, 0, -28.2)), 1.8, 3.2, {"near": 2.4, "when": _only(z, -28.4), "key": "brzb"})


## what is taken off: a robe that stands by itself, sleeves out, nothing in it, a crown hung where the head was
static func _robe(k: Kit, z: Node3D, j: int) -> void:
	var cloth: String = {0: "dam", 2: "velv", 3: "musl", 5: "blkc"}[j]
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.16, -0.95)))
	k.prism("brz", Plan.hexagon(0.34), 0.0, 0.05)
	k.prism("brz", Kit.cruci(0.025, 0.025, 2, 0.007), 0.05, 1.72)
	if j == 5:        # one has not come back yet: the stand alone
		k.tube("brz", PackedVector3Array([Vector3(-0.72, 1.62, 0), Vector3(0.72, 1.62, 0)]), 0.018, 8, true)
		k.lathe_at("brz", Vector2(0, 0), PackedVector2Array([Vector2(0.03, 1.72), Vector2(0.045, 1.75), Vector2(0.0, 1.79)]), 10)
		k.pop()
		return
	Servant.pleats(k, cloth, PackedVector2Array([Vector2(0.62, 0.02), Vector2(0.56, 0.20), Vector2(0.45, 0.65), Vector2(0.34, 1.10), Vector2(0.27, 1.38)]), 21, Vector2(0.10, 0.03))
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.62)), Vector3.ZERO))
	k.lathe(cloth, PackedVector2Array([Vector2(0.28, 1.36), Vector2(0.30, 1.50), Vector2(0.33, 1.62), Vector2(0.24, 1.70), Vector2(0.15, 1.74)]), 26)
	k.lathe("gilt", PackedVector2Array([Vector2(0.155, 1.72), Vector2(0.20, 1.74), Vector2(0.21, 1.83), Vector2(0.17, 1.86), Vector2(0.14, 1.78)]), 26)
	k.lathe("obs", PackedVector2Array([Vector2(0.15, 1.77), Vector2(0.0, 1.73)]), 20)
	k.pop()
	k.lathe("gilt", PackedVector2Array([Vector2(0.625, 0.0), Vector2(0.635, 0.05), Vector2(0.60, 0.06)]), 36)
	for s: float in [-1.0, 1.0]:      # the sleeves, along the bar
		var rows: Array = []
		for q in 6:
			var t := q / 5.0
			var x := lerpf(0.24, 0.92, t)
			var drop := 0.09 + 0.62 * t * t
			var row := PackedVector3Array()
			for i in 17:
				var a := TAU * (i % 16) / 16.0
				var hang := drop if sin(a) < 0.0 else 0.09
				row.append(Vector3(s * x, 1.60 + sin(a) * hang + 0.012 * sin(a * 5.0 + t * 3.0), cos(a) * (0.12 + 0.05 * t)))
			rows.append(row)
		k.sheet(cloth, rows, true, -s, true)
		k.tube("gilt", PackedVector3Array([Vector3(s * 0.925, 1.69, -0.17), Vector3(s * 0.93, 1.60, -0.18), Vector3(s * 0.93, 1.30, -0.14), Vector3(s * 0.93, 0.94, 0.0), Vector3(s * 0.93, 1.30, 0.14), Vector3(s * 0.93, 1.60, 0.18), Vector3(s * 0.925, 1.69, 0.17)]), 0.010, 6)
	# the crown, on two wires, at the height it was worn
	for q: Array in [[0.150, 2.06, 2.12], [0.125, 2.12, 2.19], [0.090, 2.19, 2.27], [0.045, 2.27, 2.36]]:
		k.prism("gilt", Kit.cruci(q[0], q[0], 2, 0.022), q[1], q[2], {"bot": true})
	for s: float in [-1.0, 1.0]:
		k.tube("brass", PackedVector3Array([Vector3(s * 0.10, 2.2, 0), Vector3(s * 0.55, 7.0, 0)]), 0.0035, 4)
	k.pop()


# ------------------------------------------------------------------ the Carving Room
static func _carving(k: Kit, z: Node3D) -> void:
	var p := Plan.hexagon(CR, 0.0, CC)
	k.flat("f.black", Plan.hexagon(CR + 0.5, 0.0, CC), 0.0)
	k.sol_floor(Plan.hexagon(CR + 1.4, 0.0, CC), 0.0, 0.8)
	k.sol_box(-1.4, -0.8, -31.0, 1.4, 0.0, -25.5)
	k.bx("brass", -0.035, 0.0, FACE.z + 1.05, 0.035, 0.007, -28.2, 0.0, "bnsew")
	for j in 6:
		var a := p[j]
		var b := p[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (CC - mid).normalized()
		var o := {"at": CC, "orders": 1, "od": 0.12, "os": 0.13, "revkey": "ashd", "sillkey": "brass"}
		if j == 1:
			# the door and the opening are one here: the shaft has come down to the lintel
			k.wall("ashd", a, b, 1.93, 0.0, CH, [{"s": 3.1, "w": 1.8, "y": 0.0, "h": 5.2}], o)
		elif j == 4:
			k.wall("ashd", a, b, 2.62, 0.0, CH, [{"s": 3.1, "w": 1.6, "y": 0.0, "h": 2.8}], o)      # (as deep as the way to the Chamber's own wall)
		else:
			k.wall("ashd", a, b, 0.7, 0.0, CH, [{"s": 3.1, "w": 3.9, "y": 0.95, "h": 3.6, "head": "step", "n": 2, "rise": 0.5, "shut": true, "fill": "velv", "fill_d": 0.40, "metres": true}], o)
			k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y)))
			if j in [2, 3]:
				_chisels(k, j)
			else:
				_heads(k, j)
			k.bx("wood", -1.95, 0.95, -0.40, 1.95, 1.0, 0.10, 0.01, "nb")
			k.pop()
	for j in 6:
		var c := CC + (p[j] - CC) * 0.975
		k.prism("ashd", Plan.hexagon(0.40, 0.0, c), 0.0, CH, {"top": false})
		k.prism("blk", Plan.hexagon(0.50, 0.0, c), 0.0, 0.45)
	# the lintel over the leaves, and the cheeks where the opening narrows
	k.bx("brz", -0.92, 3.2, -28.32, 0.92, 3.34, -28.06, 0.01, "")
	var o4 := over(-26.26, -28.2, 0.0)
	_plug(k, "ashd", 0.95, 3.34, o4["y"], -28.2)
	for s: float in [-1.0, 1.0]:
		k.bx("ashd", minf(s * SW * 0.5, s * 0.95), o4["y"], -28.25, maxf(s * SW * 0.5, s * 0.95), 5.35, -28.15, 0.0, "")
	_plug(k, "ashd", 0.95, 5.2, 6.4, -28.2)
	var y := CH
	for q in 2:
		var r0 := CR + 0.1 - 1.4 * q
		var r1 := r0 - 1.4
		k.band("ashd", Plan.hexagon(r0, 0.0, CC), Plan.hexagon(r1, 0.0, CC), y, false)
		var e := Plan.hexagon(r1, 0.0, CC)
		for j in 6:
			var a := e[j]
			var b := e[(j + 1) % 6]
			var n := (CC - (a + b) * 0.5).normalized()
			k.quad("ashd", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.40, b.y), Vector3(a.x, y + 0.40, a.y), Vector3(n.x, 0, n.y))
		y += 0.40
	k.flat("ashd", Plan.hexagon(CR + 0.1 - 2.8, 0.0, CC), y, false)
	_chair(k)
	_machine(k, z)
	z.call("bronze", "Withdraw", k.at(Vector3(0, 0, -42.45)), 1.6, 2.8, {"near": 2.2, "when": _only(z, -42.6), "key": "brzb"})


## sixty chisels, by width, in green velvet
static func _chisels(k: Kit, j: int) -> void:
	for r in 3:
		for q in 15:
			var x := -1.66 + 0.237 * q
			var l := 0.52 - 0.016 * q - 0.03 * r
			var y := 1.42 + 0.92 * r
			k.bx("brass", x - 0.012 - 0.0007 * q, y, -0.39, x + 0.012 + 0.0007 * q, y + l * 0.62, -0.365, 0.003)
			k.bx("wood", x - 0.020, y + l * 0.62, -0.395, x + 0.020, y + l, -0.355, 0.008)
			k.bx("brz", x - 0.018 - 0.0012 * q, y - 0.05, -0.386, x + 0.018 + 0.0012 * q, y, -0.372, 0.0)
		k.bx("brz", -1.8, 1.60 + 0.92 * r, -0.40, 1.8, 1.63 + 0.92 * r, -0.345, 0.004, "n")


## what has been made here: heads on a shelf, the newest still white
static func _heads(k: Kit, j: int) -> void:
	for q in 3:
		var key: String = [["brz", "cel", "cal"], ["verd", "brz", "cal"]][0 if j == 0 else 1][q]
		if j == 5 and q == 2:
			continue
		k.push(Transform3D(Basis.IDENTITY, Vector3(-1.15 + 1.15 * q, 1.0, -0.12)))
		k.put(Parts.bust(k, key, false), Transform3D.IDENTITY)
		k.pop()


## the seat: a block of pale stone facing the door and the light, a rest for the head with two pads
static func _chair(k: Kit) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, FACE.z - 0.42)))
	k.prism("blk", Kit.cruci(0.80, 0.90, 3, 0.07, Vector2(0, 0.10)), 0.0, 0.10)
	k.bx("cal", -0.42, 0.10, -0.40, 0.42, 0.50, 0.44, 0.02, "b")
	k.bx("velv", -0.31, 0.50, -0.30, 0.31, 0.56, 0.42, 0.025, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("cal", minf(s * 0.32, s * 0.46), 0.50, -0.40, maxf(s * 0.32, s * 0.46), 0.78, 0.40, 0.02, "b")
		k.bx("gilt", minf(s * 0.33, s * 0.45), 0.78, -0.36, maxf(s * 0.33, s * 0.45), 0.79, 0.36, 0.0, "b")
	k.bx("cal", -0.46, 0.50, -0.56, 0.46, 1.08, -0.36, 0.02, "b")
	k.bx("cal", -0.30, 1.08, -0.54, 0.30, 1.30, -0.38, 0.02, "b")
	k.bx("velv", -0.27, 0.60, -0.36, 0.27, 1.06, -0.32, 0.02, "n")
	k.tube("brz", PackedVector3Array([Vector3(0, 1.25, -0.46), Vector3(0, 1.40, -0.44)]), 0.022, 8, true)
	k.tube("brz", PackedVector3Array([Vector3(-0.15, 1.36, -0.18), Vector3(-0.16, 1.40, -0.36), Vector3(0, 1.41, -0.44), Vector3(0.16, 1.40, -0.36), Vector3(0.15, 1.36, -0.18)]), 0.014, 8, true)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(s * 0.125, 1.36, -0.18)))
		k.lathe("velv", PackedVector2Array([Vector2(0.0, -0.02), Vector2(0.045, -0.02), Vector2(0.045, 0.02), Vector2(0.0, 0.02)]), 12)
		k.pop()
	k.sol_box(-0.46, 0.0, -0.56, 0.46, 1.0, 0.44)
	k.pop()


## the carver: a pantograph. One arm goes over the sitter's face with a ball of ivory; the other, joined to it, cuts the stone
static func _machine(k: Kit, z: Node3D) -> void:
	var bx := 1.95                    # the block's middle
	var bz := FACE.z - 0.10
	# the stone on its turntable: a face half out of it
	k.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0, bz)))
	k.prism("brzb", Plan.ngon(20, 0.62), 0.0, 0.16)
	k.prism("brz", Plan.ngon(20, 0.52), 0.16, 0.22)
	k.lathe("brz", PackedVector2Array([Vector2(0.30, 0.22), Vector2(0.12, 0.30), Vector2(0.12, 0.62), Vector2(0.34, 0.72), Vector2(0.44, 0.74), Vector2(0.44, 0.80), Vector2(0.0, 0.80)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.55, 1.6)
	var pts := PackedVector2Array([Vector2(-0.38, -0.44), Vector2(0.36, -0.46), Vector2(0.41, 0.02), Vector2(0.33, 0.08), Vector2(-0.33, 0.08), Vector2(-0.40, 0.03)])
	k.taper("rough", pts, 0.80, Kit.scaled(pts, 0.94), 1.98, {"bot": false})
	k.push(Transform3D(Basis.IDENTITY, Vector3(-0.01, 1.42, 0.06)))
	Parts.face(k, "cal", 0.30, 0.36, 20, 30, true, -0.86, 0.10)       # (the half that is done is smooth, the other is still in facets)
	Parts.face(k, "rough", 0.30, 0.30, 7, 11, true, 0.10, 0.86)
	k.pop()
	var g := RandomNumberGenerator.new()
	g.seed = 99
	for q in 46:
		var a := g.randf() * TAU
		var r := 0.60 + 0.75 * sqrt(g.randf())
		var e := g.randf_range(0.012, 0.05)
		k.push(Transform3D(Basis.from_euler(Vector3(g.randf() * TAU, g.randf() * TAU, 0)), Vector3(cos(a) * r, e * 0.4, sin(a) * r + 0.25)))
		k.taper("rough", PackedVector2Array([Vector2(-e, -e * 0.7), Vector2(e, -e * 0.5), Vector2(e * 0.3, e)]), -e * 0.3, PackedVector2Array([Vector2(-e * 0.6, -e * 0.4), Vector2(e * 0.7, -e * 0.3), Vector2(e * 0.2, e * 0.7)]), e * 0.35, {"bot": true})
		k.pop()
	k.pop()
	# its stand: two posts and a beam behind the seat, a carriage on it
	for x: float in [-1.35, 3.0]:
		k.prism("brzb", Kit.cruci(0.24, 0.24, 2, 0.05, Vector2(x, FACE.z - 1.75)), 0.0, 0.14)
		k.prism("brz", Kit.cruci(0.075, 0.075, 2, 0.02, Vector2(x, FACE.z - 1.75)), 0.14, 3.05)
		k.sol_box(x - 0.24, 0.0, FACE.z - 2.0, x + 0.24, 3.0, FACE.z - 1.5)
	k.bx("brz", -1.55, 2.92, FACE.z - 1.84, 3.2, 3.08, FACE.z - 1.66, 0.012)
	k.bx("brass", -1.45, 3.08, FACE.z - 1.78, 3.1, 3.11, FACE.z - 1.72, 0.0)
	k.bx("g.warm", 0.62, 2.80, FACE.z - 1.70, 1.42, 2.83, FACE.z - 1.62, 0.0)
	# the two arms, alike to a hair: each a jointed pair of rods from its own carriage, moved together
	var arms: Array = []
	for q: Array in [[0.0, FACE.y + 0.02, FACE.z + 0.16, "mask"], [bx - 0.05, 1.50, bz + 0.40, "brass"]]:
		var tip := Vector3(q[0], q[1], q[2])
		var hub := Vector3(tip.x + 0.16, 2.72, FACE.z - 1.52)
		var a := Kit.new()
		var elbow := Vector3(tip.x + 0.16, 2.62, tip.z + 0.55) - tip
		var hb := hub - tip
		for dx: float in [-0.055, 0.055]:
			a.tube("brass", PackedVector3Array([hb + Vector3(dx, 0, 0), elbow + Vector3(dx, 0, 0)]), 0.014, 8, true)
			a.tube("brz", PackedVector3Array([elbow + Vector3(dx, 0, 0), Vector3(dx * 0.4, 0.10, 0.20)]), 0.012, 8, true)
		for v: Vector3 in [hb, elbow]:
			a.push(Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), v))
			a.lathe("brz", PackedVector2Array([Vector2(0.0, -0.09), Vector2(0.048, -0.09), Vector2(0.048, 0.09), Vector2(0.0, 0.09)]), 16)
			a.lathe("gilt", PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.022, -0.10), Vector2(0.022, 0.10), Vector2(0.0, 0.10)]), 10)
			a.pop()
		a.tube("brass", PackedVector3Array([Vector3(0, 0.10, 0.20), Vector3(0, 0.0, 0.03)]), PackedFloat32Array([0.016, 0.007]), 8, true)
		if q[3] == "mask":
			a.ball("mask", Vector3(0, -0.004, 0.018), 0.017, 12)
		var n: Node3D = z.call("mover", "Arm%d" % arms.size(), a, Transform3D(Basis.IDENTITY, tip))
		arms.append([n, tip])
	k.bx("brz", -0.02, 2.62, FACE.z - 1.66, 0.34, 2.92, FACE.z - 1.44, 0.01)
	k.bx("brz", bx - 0.07, 2.62, FACE.z - 1.66, bx + 0.29, 2.92, FACE.z - 1.44, 0.01)
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		# down one side of a nose that is not there, across a lid, and back
		var d := Vector3(0.055 * sin(t * 0.31) + 0.012 * sin(t * 1.3), 0.085 * sin(t * 0.23 + 1.0), 0.0)
		d.z = 0.045 * cos(d.x * 16.0) - 0.04 + 0.002 * sin(t * 21.0) * maxf(0.0, sin(t * 0.9))
		for a: Array in arms:
			(a[0] as Node3D).position = (a[1] as Vector3) + d)
	var dust: GPUParticles3D = z.call("dust", Vector3(bx, 1.1, bz + 0.45), Vector3(0.4, 1.2, 0.4), 60, Color(1.0, 0.98, 0.94), 0.010)
	dust.name = "StoneDust"


# ------------------------------------------------------------------ the Chamber of Withdrawal
static func _withdrawal(k: Kit, z: Node3D) -> void:
	chamber(k, VC, 1.0)
	k.sol_box(-1.3, -0.8, -44.5, 1.3, 0.0, -40.0)
	k.put(Parts.lamp(k, "g.dim", 1.9), k.at(Vector3(-1.75, 0, -45.35)))


## the room one lies down in, round `at`, its one door on the side `door` (1: +z). It is the car of a lift: sn_z_quiet.gd draws the
## same room thirty metres up with the door on the other side, and whoever wakes there has not seen anything change
static func chamber(k: Kit, at: Vector2, door: float) -> void:
	var p := Plan.ngon(16, VR, 11.25, at)
	k.flat("f.black", Plan.ngon(16, VR + 0.3, 11.25, at), 0.0)
	k.sol_floor(Plan.ngon(16, VR + 1.0, 11.25, at), 0.0, 0.8)
	for j in 16:
		var a := p[j]
		var b := p[(j + 1) % 16]
		var mid := (a + b) * 0.5
		if absf(mid.x - at.x) < 0.1 and (mid.y - at.y) * door > 0.0:
			var w := a.distance_to(b) * 0.5
			k.wall("obs", a, b, 0.6, 0.0, VH, [{"s": w, "w": minf(1.42, w * 2.0 - 0.04), "y": 0.0, "h": 2.8}], {"at": at, "revkey": "obs", "sillkey": "brass"})
		else:
			k.wall("obs", a, b, 0.3, 0.0, VH, [], {"at": at})
		var c := at + (a - at) * 0.985
		k.prism("gilt", Kit.scaled(Plan.hexagon(0.022, 0.0, c), 1.0, c), 0.0, VH, {"top": false})
	# a shallow dome of black glass with the winter sky pricked in it
	var rows: Array = []
	for q in 6:
		var t := q / 5.0
		var row := PackedVector3Array()
		for i in 33:
			var a := TAU * (i % 32) / 32.0
			var r := VR * cos(t * PI * 0.5)
			row.append(Vector3(at.x + cos(a) * r, VH + 0.9 * sin(t * PI * 0.5), at.y + sin(a) * r))
		rows.append(row)
	k.sheet("obs", rows, true, 1.0)
	var g := RandomNumberGenerator.new()
	g.seed = 277
	for q in 150:
		var a := g.randf() * TAU
		var e := asin(sqrt(g.randf()))
		var r := VR * 0.96 * cos(e)
		var s := g.randf_range(0.004, 0.010)
		var v := Vector3(at.x + cos(a) * r, VH + 0.87 * sin(e), at.y + sin(a) * r)
		k.quad("g.white", v + Vector3(-s, 0, s), v + Vector3(s, 0, s), v + Vector3(s, 0, -s), v + Vector3(-s, 0, -s), Vector3.DOWN)
	# a couch for one, white and seamless, in the middle
	k.push(Transform3D(Basis.IDENTITY, Vector3(at.x, 0, at.y)))
	k.prism("blk", Plan.ngon(72, 1.5), 0.0, 0.08)
	var c := Curve3D.new()
	for q: Array in [[-1.06, 1.00], [-0.86, 0.86], [-0.52, 0.60], [-0.20, 0.49], [0.18, 0.50], [0.52, 0.57], [0.86, 0.47], [1.08, 0.36]]:
		c.add_point(Vector3(0, q[1], q[0]))
	for i in range(1, c.point_count - 1):
		var t := (c.get_point_position(i + 1) - c.get_point_position(i - 1)) / 6.0
		c.set_point_in(i, -t)
		c.set_point_out(i, t)
	var rows2: Array = []
	for i in 33:
		var p0 := c.sample_baked(c.get_baked_length() * i / 32.0, true)
		var w := 0.37 * (1.0 - 0.35 * pow(absf(i / 16.0 - 1.0), 4.0))
		var row := PackedVector3Array()
		for u: float in [-0.94, -0.72, -0.4, 0.0, 0.4, 0.72, 0.94, 1.0, 0.98, 0.70, 0.0, -0.70, -0.98, -1.0, -0.94]:      # over the top, round the rim, back under
			var j := row.size()
			var up: float = [0.045, 0.012, -0.004, -0.010, -0.004, 0.012, 0.045, 0.030, -0.010, -0.075, -0.095, -0.075, -0.010, 0.030, 0.045][j]
			row.append(p0 + Vector3(u * w, up, 0))
		rows2.append(row)
	k.sheet("mask", rows2, true, -1.0)
	k.taper("blk", Kit.cruci(0.20, 0.62, 2, 0.05), 0.08, Kit.cruci(0.13, 0.44, 2, 0.04), 0.46, {})
	k.band("g.neph", Plan.ngon(72, 1.44), Plan.ngon(72, 1.40), 0.083)
	k.sol_box(-0.4, 0.0, -1.0, 0.4, 0.55, 1.0)
	k.pop()


# ------------------------------------------------------------------ noon
static func _light(k: Kit, z: Node3D) -> void:
	var co: Array = z.get("cast_only")
	var box := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		co.append([Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)), Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0))])
	var wz0 := DAP + 0.45
	var wz1 := DAP + 1.40
	for s: float in [-1.0, 1.0]:
		box.call(s * 2.2, s * 16.0, -1.0, 46.0, wz0, wz1)
		for r: Array in Kit._op_rows({"w": 4.4, "y": 0.62, "h": 27.0, "head": "step", "n": 4, "rise": 4.6}, 0.0):
			if float(r[2]) < 2.19:
				box.call(s * float(r[2]), s * 2.25, r[0], r[1], wz0, wz1)
	box.call(-2.3, 2.3, -1.0, 0.62, wz0, wz1)
	box.call(-2.3, 2.3, 27.62, 46.0, wz0, wz1)
	for w: Array in [[-12.38, 1.0, 3.6, over(-14.14, -12.38, 0.0), over(-DAP, -12.38, 0.0), 30.0], [-28.2, 0.9, 3.2, over(-26.26, -28.2, 0.0), over(-26.26, -28.2, 0.0), 18.0]]:
		var zz: float = w[0]
		var y0: float = maxf(float(w[3]["y"]), float(w[4]["y"]))
		var y1: float = minf(float(w[3]["y"]) + float(w[3]["h"]), float(w[4]["y"]) + float(w[4]["h"]))
		for s: float in [-1.0, 1.0]:
			box.call(s * float(w[1]), s * 14.0, -1.0, w[5], zz - 0.15, zz + 0.15)
			box.call(s * SW * 0.5, s * float(w[1]), w[2], w[5], zz - 0.15, zz + 0.15)
		box.call(-SW * 0.5, SW * 0.5, w[2], y0, zz - 0.15, zz + 0.15)
		box.call(-SW * 0.5, SW * 0.5, y1, w[5], zz - 0.15, zz + 0.15)
	box.call(-12.0, 12.0, 17.0, 17.4, -30.0, -12.3)
	box.call(-8.0, 8.0, 9.0, 9.4, -44.0, -28.3)
	var to := Vector3(0, 8.0, -12.0)
	z.call("spot", to + S * 160.0, to, Color(1.0, 0.93, 0.80), 9.5, 240.0, 9.4, {"shadow": true, "fog": 1.1, "att": 0.0, "edge": 0.15, "size": 0.2, "gi": 0.9, "bias": 0.03, "nbias": 0.8, "blur": 0.8, "name": "Noon"})
	z.call("area", Vector3(0, 13.5, DAP + 0.2), Vector3(0, -0.15, -1), 4.2, 25.0, Color(0.74, 0.86, 1.0), 0.26, 21.0, {"fog": 0.4, "spec": 0.3, "nogi": true})      # (no farther than the far wall: it throws no shadow)
	var am := Color(1.0, 0.78, 0.50)
	# the Unrobing: a lamp in the head of each niche, on its robe, a glow at its foot, and what the shaft leaves in the air
	for a: float in [30.0, 150.0, 210.0, 330.0]:
		var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
		var q := UC + d * 6.0
		var r := UC + d * 7.05
		z.call("spot", Vector3(q.x, 6.6, q.y), Vector3(r.x, 1.2, r.y), Color(1.0, 0.84, 0.60), 7.4, 8.0, 24.0, {"shadow": true, "fog": 0.8, "spec": 0.7, "att": 0.7, "size": 0.05, "name": "OnRobe%d" % int(a)})
		z.call("omni", Vector3(q.x, 0.5, q.y), am, 0.42, 3.2, {"att": 1.0, "fog": 0.05, "spec": 0.5})
	z.call("omni", Vector3(0, 7.8, UC.y), Color(1.0, 0.94, 0.84), 0.20, 9.0, {"att": 0.8, "fog": 0.05, "spec": 0.1})
	# the Carving Room: a work light on the stone, a glow back from the lit seat
	z.call("spot", Vector3(1.0, 2.76, FACE.z - 1.6), Vector3(1.95, 1.2, FACE.z + 0.2), Color(1.0, 0.86, 0.64), 5.5, 4.5, 40.0, {"shadow": true, "fog": 0.8, "size": 0.05, "spec": 0.6, "name": "Work"})
	z.call("omni", Vector3(0, 2.0, FACE.z + 1.2), Color(1.0, 0.94, 0.84), 0.50, 6.0, {"att": 0.9, "fog": 0.3, "spec": 0.2})
	for a: float in [30.0, 150.0, 210.0, 330.0]:
		var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
		var q := CC + d * 4.7
		z.call("omni", Vector3(q.x, 4.1, q.y), am, 0.55, 3.6, {"att": 1.0, "fog": 0.3, "spec": 0.6})
		z.call("spot", Vector3(q.x - d.x * 1.1, 4.4, q.y - d.y * 1.1), Vector3(q.x + d.x * 0.6, 1.7, q.y + d.y * 0.6), Color(1.0, 0.85, 0.62), 4.2, 5.0, 40.0, {"fog": 0.3, "spec": 0.7, "att": 0.8, "edge": 0.7})
	z.call("omni", Vector3(-1.75, 1.6, -45.35), am, 0.60, 5.0, {"att": 1.0, "fog": 0.6, "spec": 0.8, "name": "LastLamp"})
	z.call("omni", Vector3(VC.x, 0.16, VC.y), Color(0.72, 0.88, 1.0), 0.55, 4.2, {"att": 0.9, "fog": 0.5, "spec": 1.0})
	z.call("bounce", Vector3(0, 14.0, -20.4), Vector3(25.5, 32.0, 66.0), {"interior": true, "energy": 0.5, "prop": 0.55})
	for q: Array in [[Vector3(0, 14.4, 0), Vector3(23.0, 30.0, 23.4), -10.0], [Vector3(0, 7.4, UC.y), Vector3(14.4, 16.0, 13.0), -5.4], [Vector3(0, 3.8, CC.y), Vector3(12.8, 8.6, 11.6), -1.8], [Vector3(0, 2.2, VC.y), Vector3(8.2, 5.2, 8.2), -0.4]]:
		z.call("probe", q[0], q[1], {"off": Vector3(0, q[2], 0.8), "far": 60.0, "blend": 0.4})
	z.call("dust", Vector3(0, 9.0, -1.0), Vector3(6.0, 17.0, 18.0), 380, Color(1.0, 0.97, 0.9), 0.015)
	z.call("dust", Vector3(0, 5.0, UC.y), Vector3(3.0, 6.0, 9.0), 60, Color(0.30, 0.26, 0.20), 0.009)


# ------------------------------------------------------------------ who is here, and what one can do
static func _uses(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	for s: float in [-1.0, 1.0]:      # two in black cloth at the door, their faces under it
		Servant.stand(z, Servant.steward(z, "Mourner%d" % int(s), k.at(Vector3(s * 2.15, 0, -9.35), -s * 0.25), {"cloth": "blkc", "sash": "blkc", "glow": "g.off"}))
	z.call("use", Vector3(0, 1.0, 0.0), "Turn round", func(_c: Dictionary) -> bool:
		host.call("toast", "The Turn", "Whoever goes on goes with the window behind them. Your shadow is already at the door.", 8.0)
		return true, {"sub": "The gallery's line ends here. The other begins", "reach": 2.2})
	z.call("use", Vector3(0, 1.6, DAP - 0.6), "Look out", func(_c: Dictionary) -> bool:
		host.call("toast", "The last window", "The prow of the star, and past it nothing but light. It is the only window in the building that nobody has ever been seen to look out of twice.", 8.0)
		return true, {"sub": "Twenty-seven metres of glass, due north", "reach": 3.0})
	z.call("use", Vector3(UC.x, 0.9, UC.y), "Wash your hands", func(_c: Dictionary) -> bool:
		host.call("toast", "Very cold", "Over your head a bar of light as thick as a door crosses the room from wall to wall. It does not touch anything in here.", 8.0)
		return true, {"sub": "Black water, in the way", "reach": 2.4})
	z.call("use", FACE + Vector3(0, -0.4, 0), "Sit in the light", func(_c: Dictionary) -> bool:
		host.call("set_flag", "carved", true)
		host.call("toast", "It is noon", "Something cold and round comes to rest on your brow and begins, very gently, to go down the side of your nose. To your left you hear stone being cut.", 11.0)
		return true, {"sub": "The seat faces the way you came. The machine is already moving", "reach": 2.4})
	z.call("use", Vector3(1.95, 1.4, FACE.z), "Look at the stone", func(_c: Dictionary) -> bool:
		host.call("toast", "Your own ear" if host.call("has", "carved") else "Half a face", "It is a good likeness. The eyes are shut." if host.call("has", "carved") else "The other half has not been met yet.", 8.0)
		return true, {"sub": "It is still warm from the cutting", "reach": 2.2})
	z.call("use", Vector3(VC.x, 0.7, VC.y), "Lie down and close your eyes", func(_c: Dictionary) -> bool:
		host.call("ride", "quiet", Vector3(0.0, 0.1, 12.2), 0.0, "The door does not open again from this side. The stars do not move, and the floor does.")
		return true, {"sub": "There is no handle on the door", "reach": 2.2})
