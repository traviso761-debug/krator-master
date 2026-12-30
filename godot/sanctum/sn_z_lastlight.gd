extends RefCounted
## THE HALL OF LAST LIGHT and what comes after it (module H, the north point): where an Heir withdraws. "The living turn at every
## door. The light goes straight." Four rooms on the building's meridian, each half as high as the one before (28, 15, 8, 4.6 m). In
## the walls between them there is no door: there is a shaft, lined with gilt, and the three shafts lie on one line that falls 28.7
## degrees, the sun's, at noon, on the shortest day. Eleven months of the year the top of the light stops somewhere on the far wall,
## under a gilt bar with that month's mark. On one day it reaches the highest opening, goes in, crosses the Unrobing over everybody's
## head, comes through the next wall and lands on the face of whoever is sitting in the carver's chair. The living go round: at each
## wall a door in one corner, a dark lobby with a bend in it, a way in at another corner; right, left, right. Two lines are let into
## the floors: the brass one is the light's and goes under the walls, the green one is the living's.
## Local axes: +z the prow's window (due north), -z back into the building. The gallery enters at -120 degrees.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const DR := 11.0                         # the drum
const DAP := 10.6252
const DH := 28.0
const UC := Vector2(0, -21.4)            # the Unrobing: a hexagon
const UR := 6.4
const UAP := 5.5426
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
const BORE := 0.62                       # half the shaft's own bore: the light does not touch it

const KEYS := ["cream", "ash", "ashd", "cal", "blk", "alab", "obs", "obs.v", "brz", "brzb", "brass", "gilt", "iron", "verd", "neph", "musl", "velv", "dam", "blkc", "mask", "wood", "woods", "cel", "parch", "rug",
	"f.pale", "f.black", "g.warm", "g.dim", "g.white", "g.neph", "g.off", "glass", "water", "hd.b", "hd.w", "hd.c", "hd.k", "brzd", "felt", "g.day"]


const RING := {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.60, 0.86, 1.0), "energy": 0.9, "tile": 0.9, "lit": 0.4}      # the line of light round the couch (chamber(): the Long Quiet has one too)


static func materials(mats: Object) -> void:
	mats.call("add", "white", {"lib": "stone.marble.calacatta", "tile": 3.0, "tint": "f2eee6", "sat": 0.35, "calm": 0.75, "rough_add": 0.2, "gi": Color(0.84, 0.82, 0.78)})
	# the colour of the four rooms is white, falling to grey, falling to black; nothing in them is amber but what the sun brings
	for q: Array in [["w.2", "d2d3d2"], ["w.3", "e2e2df"], ["w.4", "a9acad"], ["w.5", "b0b3b4"], ["w.6", "6d7276"]]:
		mats.call("add", q[0], {"lib": "stone.travertine", "tile": 2.4, "tint": q[1], "sat": 0.10, "calm": 0.45, "macro_k": 0.4, "rough_add": 0.08, "nscale": 0.55})
	mats.call("add", "line.l", {"lib": "stone.nephrite", "tile": 1.3, "tint": "3c6455", "sat": 0.55, "calm": 0.35, "rough_mul": 0.35, "nscale": 0.05, "spec": 0.4})      # the living's line
	mats.call("add", "rough", {"lib": "stone.travertine", "tile": 0.9, "tint": "f0ece4", "sat": 0.3, "rough_add": 0.3, "nscale": 1.6})
	mats.call("add", "alab.l", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.80, 0.55), "energy": 0.30, "tile": 1.15, "near": Vector2(1.25, 0.26), "lit": 0.5})      # (a lamp stands on the lintel behind it)
	mats.call("add", "alab.b", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.88, 0.94, 1.0), "energy": 0.85, "tile": 0.7, "lit": 0.4})
	mats.call("add", "g.ring", RING)
	mats.call("add", "linen", (mats.call("spec", "musl") as Dictionary).merged({"tint": "cfd0ca", "tile": 1.1}, true))
	mats.call("add", "seat", {"lib": "stone.marble.calacatta", "tile": 2.2, "tint": "a29f98", "sat": 0.35, "calm": 0.55, "rough_add": 0.18, "macro_k": 0.3})      # (it sits in the noon sun in a black room: of white stone it was a hole burnt in the picture)
	var r := ShaderMaterial.new()
	r.shader = load("res://sanctum/shaders/sn_beam.gdshader")
	for q: Array in [["col", Vector3(1.0, 0.95, 0.86)], ["dens", 0.050], ["scale", 0.8], ["k", 1.0], ["near_m", Vector2(0.5, 3.2)]]:
		r.set_shader_parameter(q[0], q[1])
	mats.call("add", "ray", {"mat": r, "cast": false, "gi": Color(0, 0, 0)})


## the height of the noon ray that ends on the sitter's face, at z
static func ray(z: float) -> float:
	return FACE.y + (z - FACE.z) * SLOPE


## where the light goes through a wall, on its face at zf: an opening for `Kit.wall`, its middle on the ray
static func eye(zf: float, s: float) -> Dictionary:
	return {"s": s, "w": BORE * 2.0, "y": ray(zf) - BORE, "h": BORE * 2.0, "shut": true}


## the shaft from the face at z0 to the one at z1, falling with the sun, lined with leaf
static func _shaft(k: Kit, z0: float, z1: float) -> void:
	var w := BORE + 0.01
	var a := ray(z0)
	var b := ray(z1)
	var up := Vector3(0, 1, -SLOPE).normalized()
	k.quad("gilt", Vector3(-w, a - w, z0), Vector3(w, a - w, z0), Vector3(w, b - w, z1), Vector3(-w, b - w, z1), up)
	k.quad("gilt", Vector3(-w, a + w, z0), Vector3(w, a + w, z0), Vector3(w, b + w, z1), Vector3(-w, b + w, z1), -up)
	# (its upper end lies a finger under the wall's own sill: the lip between the two, which one sees from below)
	k.quad("gilt", Vector3(-w, a - w - 0.03, z0 - 0.0205), Vector3(w, a - w - 0.03, z0 - 0.0205), Vector3(w, a - BORE + 0.03 * SLOPE, z0 - 0.0205), Vector3(-w, a - BORE + 0.03 * SLOPE, z0 - 0.0205), Vector3(0, 0, -1))
	for s: float in [-1.0, 1.0]:
		k.quad("gilt", Vector3(s * w, a - w, z0), Vector3(s * w, b - w, z1), Vector3(s * w, b + w, z1), Vector3(s * w, a + w, z0), Vector3(-s, 0, 0))


## the frame round that opening: three steps, the innermost gilt. s: 1 the wall looks toward +z, -1 the other way
static func _eye(k: Kit, zf: float, s: float, key: String) -> void:
	k.push(k.at(Vector3(0, ray(zf), zf), 0.0 if s > 0.0 else PI))
	for q in 3:
		var g := BORE + 0.15 * q
		var d := 0.12 - 0.04 * q
		var m := "gilt" if q == 0 else key
		for x: float in [-1.0, 1.0]:
			k.bx(m, minf(x * g, x * (g + 0.15)), -g - 0.15, 0.0, maxf(x * g, x * (g + 0.15)), g + 0.15, d, 0.0, "n")
		k.bx(m, -g, g, 0.0, g, g + 0.15, d, 0.0, "new")
		k.bx(m, -g, -g - 0.15, 0.0, g, -g, d, 0.0, "new")
	k.pop()


## a line let into the floor along pts, w wide, its corners mitred
static func _line(k: Kit, key: String, pts: PackedVector2Array, w: float, y: float) -> void:
	var l := PackedVector2Array()
	var r := PackedVector2Array()
	for i in pts.size():
		var d0 := (pts[i] - pts[maxi(i - 1, 0)]).normalized()
		var d1 := (pts[mini(i + 1, pts.size() - 1)] - pts[i]).normalized()
		d0 = d1 if i == 0 else d0
		d1 = d0 if i == pts.size() - 1 else d1
		var n := (Vector2(-d0.y, d0.x) + Vector2(-d1.y, d1.x)).normalized()
		n *= w * 0.5 / maxf(0.4, n.dot(Vector2(-d0.y, d0.x)))
		l.append(pts[i] + n)
		r.append(pts[i] - n)
	for i in pts.size() - 1:
		k.flat(key, PackedVector2Array([l[i], l[i + 1], r[i + 1], r[i]]), y)


## a door for one direction, at the frame xf: only whoever is on the side its +z looks to is let through
static func _only(z: Node3D, xf: Transform3D) -> Callable:
	var host: Node = z.get("host")
	return func() -> bool:
		return (((z as Node3D).transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)).z > -0.35


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(-3.2, 0.1, -4.2), 150.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"sky": true, "sun": true, "sun_out": true, "ambe": 0.05, "ambc": Color(0.60, 0.73, 1.0), "skyc": 0.0, "haze": 0.0, "fog": 5.0, "gif": 0.08, "exp": 0.84}, true)
	z.set("spec", sp)
	# (the beam wants thick air; the rooms behind it want none, and an eye that has opened. The lobbies come first: they stand between)
	var still := {"fog": 0.8, "gif": 0.03, "exp": 1.30}
	z.set_meta("airs", [still.merged({"box": AABB(Vector3(5.5, -0.5, -19.6), Vector3(4.0, 6.0, 9.6))}), still.merged({"box": AABB(Vector3(-8.0, -0.5, -33.4), Vector3(2.7, 6.0, 9.4))}),
		still.merged({"box": AABB(Vector3(4.6, -0.5, -49.4), Vector3(3.6, 6.0, 11.4)), "exp": 1.24}, true),
		{"box": AABB(Vector3(-6.6, -0.5, -27.4), Vector3(13.2, 16.0, 11.9)), "fog": 1.5, "gif": 0.05, "exp": 1.24},
		{"box": AABB(Vector3(-6.4, -0.5, -41.2), Vector3(12.8, 10.0, 11.6)), "fog": 1.6, "gif": 0.05, "exp": 1.30},
		{"box": AABB(Vector3(-4.2, -0.5, -52.0), Vector3(8.6, 6.0, 8.6)), "fog": 1.2, "gif": 0.05, "exp": 1.18}])
	_drum(k, z)
	_unrobing(k, z)
	_carving(k, z)
	_withdrawal(k, z)
	for i in 3:
		_turn(k, z, i)
	_light(k, z)
	_uses(k, z)


# ------------------------------------------------------------------ the drum
static func _drum(k: Kit, z: Node3D) -> void:
	var p := Plan.ngon(12, DR, 15.0)
	# the floor: white, a black ring, the meridian, and the disc on which one turns
	k.flat("f.pale", Plan.ngon(12, DR + 0.6, 15.0), 0.0)
	k.sol_floor(Plan.ngon(12, DR + 1.6, 15.0), 0.0, 0.8)
	k.band("blk", Plan.ngon(12, DR - 0.55, 15.0), Plan.ngon(12, DR - 1.35, 15.0), 0.002)
	k.band("brass", Plan.ngon(12, DR - 1.35, 15.0), Plan.ngon(12, DR - 1.41, 15.0), 0.005)
	k.band("blk", Plan.ngon(72, 1.60), Plan.ngon(72, 1.12), 0.005)
	k.band("brass", Plan.ngon(72, 1.66), Plan.ngon(72, 1.60), 0.006)
	k.flat("brass", Plan.ngon(24, 0.20), 0.006)
	for q: Array in [[1.12, 9.62], [-DAP, -1.12]]:
		k.bx("brass", -0.035, 0.0, q[0], 0.035, 0.007, q[1], 0.0, "bnsew")
	var way := Kit.facing_in(deg_to_rad(-60.0), 0.0, DAP + 1.0)      # ... and the green one, the living's, to the door in the other arch
	_line(k, "line.l", PackedVector2Array([Vector2(0.83, -1.438), Vector2(way.origin.x, way.origin.z)]), 0.12, 0.0068)
	# the gallery's line comes in and stops at the disc; the sill it crosses is as deep as the two walls and what lies between them
	k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(30.0)), Vector3.ZERO))
	k.bx("brass", -0.035, 0.0, -13.6, 0.035, 0.0065, -1.62, 0.0, "bnsew")
	k.flat("blk", Plan.rect(-2.32, -13.551, 2.32, -10.72), 0.003)      # (13.551: where the Gallery's own wall ends)
	k.sol_box(-3.0, -0.8, -14.2, 3.0, 0.0, -10.0)
	k.wall("white", Vector2(-4, -12.42), Vector2(4, -12.42), 1.131, 0.0, 9.6, [{"s": 4.0, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true}], {"at": Vector2.ZERO, "orders": 0, "revkey": "white"})
	k.pop()
	# where the top of the light falls at noon, month by month: six bars on the floor, four on the far wall, and the opening
	for j in 6:
		var alt := deg_to_rad(74.8 - 6.4 * j)
		var zz := DAP - 26.6 / tan(alt)
		k.bx("brass", -0.60 - 0.06 * j, 0.0, zz - 0.03, 0.60 + 0.06 * j, 0.008, zz + 0.03, 0.0, "bnsew")
		k.bx("blk", -0.60 - 0.06 * j - 0.14, 0.0, zz - 0.07, -0.60 - 0.06 * j - 0.02, 0.008, zz + 0.07, 0.0, "bnsew")
	# the walls: a window; facing it a blank, with the ladder of days on it and the light's way out; to its two sides the gallery's mouth
	# and its twin, which is shut with alabaster and has the living's door in it; eight panels of reeds
	for j in 12:
		var a := p[j]
		var b := p[(j + 1) % 12]
		var mid := (a + b) * 0.5
		var w := a.distance_to(b) * 0.5
		var o := {"at": Vector2.ZERO, "orders": 3, "od": 0.14, "os": 0.16, "revkey": "white", "sillkey": "brass"}
		if j == 2:
			k.wall("white", a, b, 1.45, 0.0, DH, [{"s": w, "w": 4.4, "y": 0.62, "h": 27.0, "head": "step", "n": 4, "rise": 4.6, "shut": true}], o)
		elif j == 8:
			k.wall("white", a, b, 0.05, 0.0, DH, [eye(-DAP, w)], o.merged({"orders": 0}, true))
			k.sol_box(-3.4, 0.0, -DAP - 1.2, 3.4, 8.0, -DAP - 0.02)
			_ladder(k)
			_shaft(k, -DAP - 0.03, UC.y + UAP + 0.03)
		elif j == 7:
			k.wall("white", a, b, 1.8, 0.0, DH, [{"s": w, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true}], o.merged({"od": 0.10, "os": 0.12}, true))
		elif j == 9:
			k.wall("white", a, b, 0.45, 0.0, DH, [{"s": w, "w": 4.6, "y": 0.0, "h": 8.0, "head": "step", "n": 3, "rise": 1.2, "nosill": true}], o.merged({"od": 0.10, "os": 0.12}, true))
			k.push(Kit.facing_in(deg_to_rad(-60.0), 0.0, DAP + 0.45))
			# (it was a board of alabaster with a grid on it, the one cheap thing in the best wall of the building)
			var way_in := {"s": 2.6, "w": 2.0, "y": 0.0, "h": 6.3, "head": "step", "n": 2, "rise": 0.9, "nosill": true}
			k.wall("white", Vector2(-2.6, 0), Vector2(2.6, 0), 0.55, 0.0, 8.4, [way_in], {"at": Vector2(0, 4), "orders": 3, "od": 0.15, "os": 0.34, "revkey": "white", "sillkey": "brass"})
			k.fillet("gilt", way_in, 0.0, 0.0, -0.45, 0.035, 0.02)
			k.bx("white", -1.0, 3.6, -0.55, 1.0, 3.96, -0.41, 0.012, "ewn")      # the lintel, and over it a field of alabaster the light comes through
			k.quad("alab.l", Vector3(-1.0, 3.96, -0.54), Vector3(1.0, 3.96, -0.54), Vector3(1.0, 6.32, -0.54), Vector3(-1.0, 6.32, -0.54), Vector3.BACK, Vector2(0.0, 3.96))      # (in metres and counted from its foot: stretched over the whole field it had no veins left, and was a grey card)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.49)))
			Parts.tracery(k, "brz", {"s": 0.0, "w": 2.0, "y": 3.96, "h": 2.34, "head": "step", "n": 2, "rise": 0.9}, 5, 0.40, 0.036, 0.07)
			k.pop()
			k.pop()
		else:
			k.wall("white", a, b, 0.8, 0.0, DH, [{"s": w, "w": 3.7, "y": 1.1, "h": 24.6, "head": "step", "n": 4, "rise": 2.6, "shut": true, "fill": "white", "fill_d": 0.72, "metres": true}],
				o.merged({"orders": 2, "od": 0.21, "os": 0.24}, true))      # (two broad steps: three of 14 cm were four pixels each from the floor, a barcode up the wall)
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
	var d1 := Kit.facing_in(deg_to_rad(-60.0), 0.0, DAP + 0.74)
	z.call("tells", z.call("bronze", "Unrobe", d1, 2.0, 3.6, {"near": 2.8, "when": _only(z, d1), "key": "brz", "pulls": 1}), -1.0, "Look back at the door", "It has no handle on this side", "It does not open twice",
		"It opened as I came up to it, and shut behind me. On this side there is nothing to take hold of. But the green line in the floor goes on round the corner, and the next door opens to anybody who follows it.")


## a half-round reed on a wall at z = zb: x its middle, r its radius
static func _reed(k: Kit, key: String, x: float, y0: float, y1: float, r: float, zb: float) -> void:
	var r0 := PackedVector3Array()
	var r1 := PackedVector3Array()
	# (a shallow reed: sixty degrees to each side and no more. A half round one ends in a flank that faces the window full on and is seen
	# as a hair, and forty of them were forty broken white lines)
	var rr := r / sin(PI / 3.0)
	for j in 9:
		var a := deg_to_rad(-60.0 + 15.0 * j)
		r0.append(Vector3(x + sin(a) * rr, y0, zb + (cos(a) - 0.5) * rr))
		r1.append(Vector3(x + sin(a) * rr, y1, zb + (cos(a) - 0.5) * rr))
	k.sheet(key, [r0, r1], false, 1.0)
	var cap := PackedVector2Array()
	for v: Vector3 in r1:
		cap.append(Vector2(v.x, v.z))
	k.flat(key, cap, y1)


## the ladder of days on the far wall: how high the top of the light comes at noon, month by month, up to the opening
static func _ladder(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, -DAP)))
	for q: Array in [[6.0, 1.0], [8.4, 1.3], [10.6, 1.65], [12.3, 2.05]]:
		k.bx("gilt", -float(q[1]), float(q[0]) - 0.035, 0.0, float(q[1]), float(q[0]) + 0.035, 0.035, 0.0, "n")
		for s: float in [-1.0, 1.0]:
			k.bx("gilt", s * float(q[1]) - 0.05, float(q[0]) - 0.13, 0.0, s * float(q[1]) + 0.05, float(q[0]) + 0.13, 0.05, 0.0, "n")
	k.bx("gilt", -0.018, 2.9, 0.0, 0.018, ray(-DAP) - BORE - 0.45, 0.02, 0.0, "nb")
	k.pop()
	_eye(k, -DAP, 1.0, "white")


# ------------------------------------------------------------------ the turns
## a dark lobby by which one goes round a wall (Plan.TURNS): low, no window, one thing in a lit recess where the way bends
static func _turn(k: Kit, z: Node3D, i: int) -> void:
	var p := PackedVector2Array(Plan.TURNS[i])
	var c := Vector2.ZERO
	for v: Vector2 in p:
		c += v / p.size()
	var h: float = [4.6, 4.2, 3.8][i]
	var w: String = ["w.2", "w.4", "w.6"][i]      # (each a tone darker than the room one comes from)
	k.flat("blk", p, 0.0)      # (no pattern: the one line on this floor is the living's)
	var bb := Rect2(p[0], Vector2.ZERO)
	for v: Vector2 in p:
		bb = bb.expand(v)
	k.sol_box(bb.position.x - 1.0, -0.8, bb.position.y - 1.0, bb.end.x + 1.0, 0.0, bb.end.y + 1.0)
	# edge -> its gate [w, h], and the edge with the recess
	var gates: Dictionary = [{0: [2.0, 3.6], 4: [1.8, 3.2]}, {5: [1.8, 3.2], 3: [1.6, 2.9]}, {5: [1.6, 2.9], 3: [1.4, 2.8]}][i]
	var bay: int = [2, 1, 1][i]
	var at: float = [2.6, 4.0, 9.185][i]      # along it
	var o := {"at": c, "revkey": "dark", "sillkey": "blk"}
	# the living's line, bending: from the middle of the one door to the middle of the other
	var way: Array = [[Vector2(5.8126, -10.068), Vector2(7.3, -12.65), Vector2(7.3, -17.19), Vector2(5.579, -18.179)], [Vector2(-5.579, -24.621), Vector2(-6.3, -25.04), Vector2(-6.3, -31.86), Vector2(-5.429, -32.365)],
		[Vector2(5.429, -38.635), Vector2(6.1, -39.02), Vector2(6.1, -47.8), Vector2(4.33, -47.8)]][i]
	for j in 6:
		var a := p[j]
		var b := p[(j + 1) % 6]
		var l := a.distance_to(b)
		if gates.has(j):
			# (its opening is where the door is. In the middle of the edge it stood four centimetres beside the frame, and showed a slit of nothing)
			var t := (b - a) / l
			var sm := ((way[0 if gates.keys().find(j) == 0 else -1] as Vector2) - a).dot(t)
			k.wall(w, a, b, 0.005, 0.0, h, [{"s": sm, "w": gates[j][0], "y": 0.0, "h": gates[j][1], "nosill": true}], o.merged({"solid": false}, true))
			for e: float in [-1.0, 1.0]:      # (the wall it stands in belongs to the room beyond; what is left of this one is a collider either side)
				var m := a + t * sm
				var hw: float = float(gates[j][0]) * 0.5
				var q := m + t * e * (hw + 0.4)
				k.push(Transform3D(Basis(Vector3.UP, atan2(-t.y, t.x)), Vector3(q.x, 0, q.y)))
				k.sol_box(-0.4, 0.0, -0.10, 0.4, h, 0.10)
				k.pop()
		elif j == bay:
			k.wall(w, a, b, 0.55, 0.0, h, [{"s": at, "w": 2.14 if i == 2 else 2.2, "y": 0.52, "h": 2.05, "head": "step", "n": 3, "rise": 0.45, "shut": true, "fill": ["w.3", "w.3", "w.5"][i], "fill_d": 0.46, "metres": true}], o.merged({"orders": 1, "od": 0.07, "os": 0.10, "sillkey": "blk"}, true))
		elif i == 1 and j == 4:      # the slot (see below)
			k.wall(w, a, b, 0.04, 0.0, h, [{"s": absf(a.y + 28.6), "w": 0.30, "y": 1.44, "h": 0.22, "shut": true}], o)
		else:
			k.wall(w, a, b, 0.5, 0.0, h, [], o)
	k.sweep(w, p, Kit.prof_coffer(2, 0.22, 0.16), h - 0.32, {"closed": true, "at": c})
	k.flat(["w.4", "w.6", "w.6"][i], p, h, false)
	# the recess: its lamp is in its head, and it is all the light there is
	var a1 := p[bay]
	var d := (p[bay + 1] - a1).normalized()
	var n := Vector2(-d.y, d.x)
	if n.dot(c - a1) < 0.0:
		n = -n
	var f := k.at(Vector3(a1.x + d.x * at, 0, a1.y + d.y * at), atan2(n.x, n.y))
	var tone: Color = [Color(1.0, 0.97, 0.92), Color(0.98, 0.98, 1.0), Color(0.86, 0.93, 1.0)][i]
	k.push(f)
	k.bx("g.white", -0.55, 2.10, -0.30, 0.55, 2.13, -0.22, 0.0, "t")
	k.bx("brz", -0.60, 2.06, -0.22, 0.60, 2.16, -0.20, 0.0, "")
	match i:
		0:      # shoes, side by side, their toes to the wall: whoever went on, went on without them
			for q in 9:
				if q != 6:
					_shoes(k, Vector3(-0.92 + 0.23 * q, 0.525, -0.24 + 0.012 * sin(q * 2.7)), 0.05 * sin(q * 1.9), ["felt", "blkc", "velv", "musl"][q % 4])
		1:
			k.sb("blk", -0.95, 0.0, 0.02, 0.95, 0.46, 0.46, 0.02, "bn")
		2:      # white cloth, folded, and one more lamp than there need be
			for q in 7:
				for x: float in [-0.72, 0.0, 0.72]:
					if q < 7 - int(absf(x) * 3.0):
						k.bx("musl", x - 0.26 + 0.006 * sin(q * 3.1 + x), 0.522 + 0.034 * q, -0.40, x + 0.26 - 0.008 * sin(q * 2.3), 0.554 + 0.034 * q, -0.06 + 0.010 * sin(q * 1.7 + x), 0.010, "")
	k.pop()
	z.call("spot", f * Vector3(0, 2.05, -0.16), f * Vector3(0, 0.5, -0.22), tone, [2.6, 1.8, 2.2][i], 2.6, 58.0, {"shadow": false, "fog": 0.1, "spec": 0.4, "att": 0.8, "edge": 0.7})
	z.call("omni", f * Vector3(0, 1.75, 0.45), tone, [0.85, 0.62, 0.55][i], 6.5, {"shadow": true, "cube": true, "att": 1.0, "fog": 0.15, "spec": 0.0, "size": 0.10, "name": "Turn%d" % (i + 1)})      # (no gloss: a black floor shows a bare lamp as a white egg)
	if i == 2:      # ... but for a bowl of light on the floor where one comes in: past it there is a wall to put a hand on
		k.push(k.at(Vector3(7.02, 0.0, -39.7)))
		k.lathe("alab.b", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.085, 0.012), Vector2(0.150, 0.080), Vector2(0.158, 0.128), Vector2(0.148, 0.128), Vector2(0.136, 0.085), Vector2(0.0, 0.050)]), 28)
		k.pop()
		z.call("omni", Vector3(7.02, 0.42, -39.7), tone, 0.42, 5.5, {"shadow": true, "cube": true, "att": 1.0, "fog": 0.1, "spec": 0.0, "size": 0.12, "name": "Bowl"})
	_line(k, "line.l", PackedVector2Array(way), 0.12, 0.0068)
	if i == 1:      # a slot as long as two arms, rising through the wall to the shaft: at its end the light goes by
		var y0 := 1.44
		var x0 := -4.97
		var zz := -28.6
		var y1 := ray(zz) - 0.11
		for q: Array in [[0.0, Vector3.UP], [0.22, Vector3.DOWN]]:
			k.quad("gilt", Vector3(x0, y0 + float(q[0]), zz - 0.15), Vector3(x0, y0 + float(q[0]), zz + 0.15), Vector3(-BORE - 0.012, y1 + float(q[0]), zz + 0.15), Vector3(-BORE - 0.012, y1 + float(q[0]), zz - 0.15), q[1])
		for e: float in [-1.0, 1.0]:
			k.quad("gilt", Vector3(x0, y0, zz + 0.15 * e), Vector3(-BORE - 0.012, y1, zz + 0.15 * e), Vector3(-BORE - 0.012, y1 + 0.22, zz + 0.15 * e), Vector3(x0, y0 + 0.22, zz + 0.15 * e), Vector3(0, 0, -e))
		k.quad("g.day", Vector3(-BORE - 0.02, y1, zz - 0.15), Vector3(-BORE - 0.02, y1, zz + 0.15), Vector3(-BORE - 0.02, y1 + 0.22, zz + 0.15), Vector3(-BORE - 0.02, y1 + 0.22, zz - 0.15), Vector3.LEFT)
		k.push(k.at(Vector3(-4.965, 1.55, zz), -PI * 0.5))
		for x: float in [-1.0, 1.0]:
			k.bx("brz", x * 0.175 - 0.025, -0.135, 0.0, x * 0.175 + 0.025, 0.135, 0.025, 0.0, "n")
			k.bx("brz", -0.15, x * 0.1225 - 0.0125, 0.0, 0.15, x * 0.1225 + 0.0125, 0.025, 0.0, "n")
		k.pop()


## a pair of soft shoes, their heels toward +z
static func _shoes(k: Kit, at: Vector3, yaw: float, key: String) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw), at))
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for q: Array in [[-0.135, 0.012, 0.022], [-0.125, 0.034, 0.040], [-0.08, 0.045, 0.052], [-0.01, 0.040, 0.066], [0.06, 0.036, 0.070], [0.115, 0.034, 0.066], [0.132, 0.020, 0.050]]:
			var row := PackedVector3Array()
			for i in 9:
				var a := PI * i / 8.0
				row.append(Vector3(s * 0.048 + cos(a) * float(q[1]), sin(a) * float(q[2]), q[0]))
			rows.append(row)
		k.sheet(key, rows, false, 1.0, true)
		k.ball("obs", Vector3(s * 0.048, 0.054, 0.062), 0.026, 8, 0.5)
	k.pop()


# ------------------------------------------------------------------ the Unrobing
static func _unrobing(k: Kit, z: Node3D) -> void:
	var p := Plan.hexagon(UR, 0.0, UC)
	k.flat("f.black", Plan.hexagon(UR + 0.5, 0.0, UC), 0.0)
	k.sol_floor(Plan.hexagon(UR + 1.4, 0.0, UC), 0.0, 0.8)
	k.band("brass", Plan.hexagon(UR - 0.9, 0.0, UC), Plan.hexagon(UR - 0.95, 0.0, UC), 0.004)
	for q: Array in [[UC.y + 1.25, UC.y + UAP], [UC.y - UAP, UC.y - 1.25]]:
		k.bx("brass", -0.035, 0.0, q[0], 0.035, 0.007, q[1], 0.0, "bnsew")
	# the living's line comes in at one corner, goes round the water and out at the other
	var ring := Plan.ngon(72, 1.72, 0.0, UC)
	k.band("line.l", ring, Plan.ngon(72, 1.60, 0.0, UC), 0.0068)
	for a: float in [30.0, 210.0]:
		var e := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
		_line(k, "line.l", PackedVector2Array([UC + e * 1.66, UC + e * (UAP + 0.9)]), 0.12, 0.0066)
	for j in 6:
		var a := p[j]
		var b := p[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (UC - mid).normalized()
		var w := UR * 0.5
		var o := {"at": UC, "orders": 2, "od": 0.12, "os": 0.14, "revkey": "w.3", "sillkey": "brass"}
		if j == 0 or j == 3:      # the ways in and out
			k.wall("w.3", a, b, 0.9, 0.0, UH, [{"s": w, "w": 1.8, "y": 0.0, "h": 3.2}], o.merged({"orders": 1}, true))
			continue
		var t := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y))
		if j == 4:                # the light goes out over the stand that is still bare
			k.wall("w.3", a, b, 1.25, 0.0, 4.3, [{"s": w, "w": 2.6, "y": 0.0, "h": 3.5, "head": "step", "n": 3, "rise": 0.8, "nosill": true, "shut": true, "fill": "velv", "fill_d": 1.18, "metres": true}], o.merged({"od": 0.10, "os": 0.12}, true))
			k.wall("w.3", a, b, 0.05, 4.3, UH, [eye(mid.y, w)], o.merged({"orders": 0}, true))
			_eye(k, mid.y, 1.0, "w.3")
			_shaft(k, mid.y - 0.03, CC.y + CAP + 0.03)
			k.push(t)
			k.bx("blk", -1.3, 0.0, -1.18, 1.3, 0.16, -0.06, 0.012, "bn")      # (with its ends: the recess widens toward the room, and one sees past them)
			k.sol_box(-1.3, 0.0, -1.25, 1.3, 3.0, -0.4)
			_robe(k, z, "", 0.30)
			k.pop()
			continue
		if j == 1:                # ... and comes in over a robe
			k.wall("w.3", a, b, 1.7, 0.0, 9.6, [{"s": w, "w": 3.4, "y": 0.0, "h": 8.2, "head": "step", "n": 5, "rise": 2.6, "nosill": true, "shut": true, "fill": "velv", "fill_d": 1.6, "metres": true}], o)
			k.wall("w.3", a, b, 0.05, 9.6, UH, [eye(mid.y, w)], o.merged({"orders": 0}, true))
			_eye(k, mid.y, -1.0, "w.3")
		elif j == 2:              # no robe here: the ancestors' gallery goes by behind this wall, and before it hangs a cloth. (Black glass here had only the beam in it: a hole with a ghost)
			k.wall("w.3", a, b, 0.42, 0.0, UH, [{"s": w, "w": 3.4, "y": 0.0, "h": 8.2, "head": "step", "n": 5, "rise": 2.6, "nosill": true, "shut": true, "fill": "w.3", "fill_d": 0.34, "metres": true}], o.merged({"od": 0.10, "os": 0.14}, true))
			k.push(t)
			k.bx("blk", -1.7, 0.0, -0.34, 1.7, 0.16, 0.02, 0.012, "bn")
			k.tube("brz", PackedVector3Array([Vector3(-1.72, 5.56, -0.17), Vector3(1.72, 5.56, -0.17)]), 0.024, 8)
			for q in 14:
				var hoop := PackedVector3Array()
				for i in 13:
					hoop.append(Vector3(-1.56 + 0.24 * q, 5.530 + 0.042 * cos(TAU * i / 12.0), -0.17 + 0.042 * sin(TAU * i / 12.0)))
				k.tube("brz", hoop, 0.005, 4, true)
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 5.50, -0.17)))
			Parts.curtain(k, "linen", 3.24, 5.32, 14, 0.095, 0.4)
			k.pop()
			k.sol_box(-1.8, 0.0, -0.45, 1.8, 6.0, 0.02)
			k.pop()
			continue
		else:
			k.wall("w.3", a, b, 1.7, 0.0, UH, [{"s": w, "w": 3.4, "y": 0.0, "h": 8.2, "head": "step", "n": 5, "rise": 2.6, "nosill": true, "shut": true, "fill": "velv", "fill_d": 1.6, "metres": true}], o)      # (lined like an instrument case)
		k.push(t)
		k.bx("blk", -1.7, 0.0, -1.6, 1.7, 0.16, -0.1, 0.012, "bn")
		k.sol_box(-1.7, 0.0, -1.7, 1.7, 3.0, -0.5)
		_robe(k, z, "dam" if j == 1 else "musl", 0.0)
		k.pop()
	for j in 6:
		var c := UC + (p[j] - UC) * 0.975
		k.prism("w.3", Plan.hexagon(0.46, 0.0, c), 0.0, UH, {"top": false})
		k.prism("blk", Plan.hexagon(0.56, 0.0, c), 0.0, 0.5)
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.53, 0.5)
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.44, 5.0)
	# the ceiling steps in twice
	var y := UH
	for q in 3:
		var r0 := UR + 0.1 - 1.35 * q
		var r1 := r0 - 1.35
		k.band("w.3", Plan.hexagon(r0, 0.0, UC), Plan.hexagon(r1, 0.0, UC), y, false)
		var e := Plan.hexagon(r1, 0.0, UC)
		for j in 6:
			var a := e[j]
			var b := e[(j + 1) % 6]
			var n := (UC - (a + b) * 0.5).normalized()
			k.quad("w.3", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.42, b.y), Vector3(a.x, y + 0.42, a.y), Vector3(n.x, 0, n.y))
		y += 0.42
	k.flat("w.3", Plan.hexagon(UR + 0.1 - 4.05, 0.0, UC), y, false)
	# water to put one's hands in, in the way
	k.push(Transform3D(Basis.IDENTITY, Vector3(UC.x, 0, UC.y)))
	k.prism("blk", Plan.hexagon(1.18), 0.0, 0.14)
	k.lathe("cal", PackedVector2Array([Vector2(0.30, 0.14), Vector2(0.22, 0.24), Vector2(0.20, 0.52), Vector2(0.52, 0.66), Vector2(0.92, 0.80), Vector2(0.96, 0.86), Vector2(0.92, 0.88), Vector2(0.80, 0.84)]), 40)
	k.lathe("blk", PackedVector2Array([Vector2(0.80, 0.84), Vector2(0.55, 0.74), Vector2(0.0, 0.70)]), 40)
	k.flat("water", Plan.ngon(40, 0.855), 0.855)
	k.sol_cyl(Vector3.ZERO, 1.0, 0.9)
	k.pop()
	var d2 := Kit.facing_in(deg_to_rad(210.0), 0.0, UAP + 0.45, UC)
	z.call("tells", z.call("bronze", "Carve", d2, 1.8, 3.2, {"near": 2.4, "when": _only(z, d2), "key": "brz", "pulls": 1}), -1.0, "Look back at the door", "It has no handle on this side", "Nor does this one",
		"The robes stay on that side, and I on this. The green line goes on round the corner, to where stone is being cut.")


## what is taken off: a robe that stands by itself, sleeves out, nothing in it, a crown hung where the head was
static func _robe(k: Kit, _z: Node3D, cloth: String, fore: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.16, -0.95 + fore)))
	k.prism("brz", Plan.hexagon(0.34), 0.0, 0.05)
	k.prism("brz", Kit.cruci(0.025, 0.025, 2, 0.007), 0.05, 1.72)
	if cloth == "":        # nobody's yet: the stand alone
		Parts.yoke(k, "brz", 1.66, 0.72, Vector2(0.13, 0.10), 0.018)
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
	k.bx("brass", -0.035, 0.0, FACE.z + 1.05, 0.035, 0.007, CC.y + CAP, 0.0, "bnsew")
	# the living's line crosses the light's in front of the seat: whoever goes on puts their shadow on it once
	_line(k, "line.l", PackedVector2Array([Vector2(-5.429, -32.365), Vector2(-3.2, -32.55), Vector2(3.5, -32.55), Vector2(4.35, -34.9), Vector2(4.35, -38.012), Vector2(5.429, -38.635)]), 0.12, 0.0068)
	for j in 6:
		var a := p[j]
		var b := p[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := (CC - mid).normalized()
		var o := {"at": CC, "orders": 1, "od": 0.12, "os": 0.13, "revkey": "w.5", "sillkey": "brass"}
		if j == 1:                  # a blank, and the light's way in, with nothing under it
			k.wall("w.5", a, b, 0.05, 0.0, CH, [eye(mid.y, 3.1)], o.merged({"orders": 0}, true))
			k.sol_box(-3.6, 0.0, mid.y + 0.02, 3.6, CH, mid.y + 0.6)
			_eye(k, mid.y, -1.0, "w.5")
		elif j == 2 or j == 5:
			k.wall("w.5", a, b, 0.9, 0.0, CH, [{"s": 3.1, "w": 1.6, "y": 0.0, "h": 2.9}], o)
		else:
			k.wall("w.5", a, b, 0.7, 0.0, CH, [{"s": 3.1, "w": 3.9, "y": 0.95, "h": 3.6, "head": "step", "n": 2, "rise": 0.5, "shut": true, "fill": "velv", "fill_d": 0.40, "metres": true}], o)
			k.push(Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y)))
			if j == 0:
				_chisels(k, j)
			else:
				_heads(k, j)
			k.bx("wood", -1.95, 0.95, -0.40, 1.95, 1.0, 0.10, 0.01, "nb")
			k.pop()
	for j in 6:
		var c := CC + (p[j] - CC) * 0.975
		k.prism("w.5", Plan.hexagon(0.40, 0.0, c), 0.0, CH, {"top": false})
		k.prism("blk", Plan.hexagon(0.50, 0.0, c), 0.0, 0.45)
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.48, 0.45)
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.38, CH)
	var y := CH
	for q in 2:
		var r0 := CR + 0.1 - 1.4 * q
		var r1 := r0 - 1.4
		k.band("w.5", Plan.hexagon(r0, 0.0, CC), Plan.hexagon(r1, 0.0, CC), y, false)
		var e := Plan.hexagon(r1, 0.0, CC)
		for j in 6:
			var a := e[j]
			var b := e[(j + 1) % 6]
			var n := (CC - (a + b) * 0.5).normalized()
			k.quad("w.5", Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(b.x, y + 0.40, b.y), Vector3(a.x, y + 0.40, a.y), Vector3(n.x, 0, n.y))
		y += 0.40
	k.flat("w.5", Plan.hexagon(CR + 0.1 - 2.8, 0.0, CC), y, false)
	_chair(k)
	_machine(k, z)
	var d3 := Kit.facing_in(deg_to_rad(330.0), 0.0, CAP + 0.45, CC)
	z.call("tells", z.call("bronze", "Withdraw", d3, 1.6, 2.9, {"near": 2.2, "when": _only(z, d3), "key": "brz", "pulls": 1}), -1.0, "Look back at the door", "It has no handle on this side", "The third of them",
		"Three doors, and each let me by and none lets me back. The green line has one room left to go to.")


## what he works with, a kind to a rail: below, the mallets, heads up, and what he measures with; then the chisels, a flat one and a toothed one by
## turns, from the broad one down to the one for eyelids; over them rasps and rifflers. One hook is empty: that one is in his hand
static func _chisels(k: Kit, _j: int) -> void:
	for r in 3:
		k.bx("brz", -1.8, 1.60 + 0.92 * r, -0.40, 1.8, 1.63 + 0.92 * r, -0.345, 0.004, "n")
	k.bx("brz", -1.76, 1.60, -0.312, 0.02, 1.63, -0.300, 0.0, "")      # (the mallets hang in a slot)
	for x: float in [-1.76, -0.87, 0.02]:
		k.bx("brz", x - 0.008, 1.60, -0.35, x + 0.008, 1.63, -0.300, 0.0, "")
	for q in 5:
		var m := 1.0 - 0.10 * q
		k.push(Transform3D(Basis(Vector3.UP, q * 1.7), Vector3(-1.56 + 0.345 * q, 1.63, -0.328)))
		k.lathe("wood", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.034, 0.0), Vector2(0.050 * m, 0.012), Vector2(0.058 * m, 0.115 * m), Vector2(0.052 * m, 0.150 * m), Vector2(0.030 * m, 0.168 * m), Vector2(0.0, 0.170 * m)]), 18)
		k.lathe("woods", PackedVector2Array([Vector2(0.0, -0.24 * m), Vector2(0.013, -0.238 * m), Vector2(0.0145, -0.17 * m), Vector2(0.0115, -0.03), Vector2(0.0115, 0.0)]), 10)
		k.pop()
	for q in 4:      # callipers, each set to something
		var x := 0.36 + 0.38 * q
		var o := 0.105 - 0.014 * q
		var gap: float = [0.030, 0.012, 0.045, 0.004][q]
		for e: float in [-1.0, 1.0]:
			k.tube("brass", Kit.bend(PackedVector3Array([Vector3(x, 1.612, -0.330), Vector3(x + e * o, 1.53, -0.330), Vector3(x + e * o, 1.36 + 0.02 * q, -0.330), Vector3(x + e * gap, 1.24 + 0.03 * q, -0.330)]), 0.07, 5), 0.0052, 6, true)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 1.612, -0.342)))
		k.lathe("gilt", PackedVector2Array([Vector2(0.016, 0.0), Vector2(0.016, 0.020), Vector2(0.0, 0.022)]), 14)
		k.pop()
	for q in 15:
		var x := -1.66 + 0.237 * q
		var y := 2.34
		if q != 9:
			var l := 0.50 - 0.014 * q
			var w := lerpf(0.034, 0.007, q / 14.0)
			k.bx("iron", x - 0.0085, y, -0.387, x + 0.0085, y + l * 0.62, -0.369, 0.003)
			k.bx("wood", x - 0.018, y + l * 0.62, -0.396, x + 0.018, y + l, -0.360, 0.008)
			k.bx("brass", x - 0.0195, y + l * 0.62 - 0.004, -0.3975, x + 0.0195, y + l * 0.62 + 0.014, -0.3585, 0.0)
			k.bx("brz", x - w, y - 0.055, -0.384, x + w, y, -0.372, 0.0)
			if q % 2 == 1 and w > 0.012:
				for e in 3:
					k.bx("brz", x + (e - 1) * w * 0.70 - w * 0.22, y - 0.072, -0.384, x + (e - 1) * w * 0.70 + w * 0.22, y - 0.055, -0.372, 0.0)
		y = 3.24
		var h: float = [0.52, 0.40, 0.31, 0.46, 0.34][q % 5]
		if q % 3 == 2:      # a riffler: round, and bent at its end
			k.tube("iron", PackedVector3Array([Vector3(x, y + 0.24, -0.378), Vector3(x, y + 0.26 - h * 0.62, -0.378), Vector3(x + 0.010, y + 0.22 - h * 0.76, -0.372), Vector3(x + 0.026, y + 0.20 - h * 0.86, -0.368)]), [0.007, 0.0075, 0.0085, 0.003], 7)
		else:
			var w := 0.021 - 0.008 * float(q % 2)
			k.bx("iron", x - w, y + 0.24 - h * 0.80, -0.385, x + w, y + 0.24, -0.373, 0.0)
		k.lathe_at("woods" if q % 2 == 0 else "wood", Vector2(x, -0.377), PackedVector2Array([Vector2(0.0, y + 0.225), Vector2(0.011, y + 0.225), Vector2(0.018, y + 0.25), Vector2(0.0205, y + 0.31), Vector2(0.014, y + 0.36), Vector2(0.0, y + 0.368)]), 12)


## what has been made here: heads on a shelf, the newest still white, and a space for the next
static func _heads(k: Kit, j: int) -> void:
	for q in 3:
		if j == 4 and q == 1:
			continue
		var h: Array = [[["hd.b", 1], ["hd.c", 2], ["hd.k", 3]], [["brzd", 2], [], ["hd.w", 1]]][0 if j == 3 else 1][q]
		k.push(Transform3D(Basis(Vector3.UP, 0.10 * (1 - q)), Vector3(-1.15 + 1.15 * q, 1.0, -0.12)))
		k.put(Parts.bust(k, h[0], false, h[1]), Transform3D.IDENTITY)
		k.pop()


## the seat: a block of pale stone facing the door and the light, a rest for the head with two pads
static func _chair(k: Kit) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, FACE.z - 0.42)))
	k.prism("blk", Kit.cruci(0.80, 0.90, 3, 0.07, Vector2(0, 0.10)), 0.0, 0.10)
	k.bx("seat", -0.42, 0.10, -0.40, 0.42, 0.50, 0.44, 0.02, "b")
	k.bx("velv", -0.31, 0.50, -0.30, 0.31, 0.56, 0.42, 0.025, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("seat", minf(s * 0.32, s * 0.46), 0.50, -0.40, maxf(s * 0.32, s * 0.46), 0.78, 0.40, 0.02, "b")
		k.bx("gilt", minf(s * 0.33, s * 0.45), 0.78, -0.36, maxf(s * 0.33, s * 0.45), 0.79, 0.36, 0.0, "b")
	k.bx("seat", -0.46, 0.50, -0.56, 0.46, 1.08, -0.36, 0.02, "b")
	k.bx("seat", -0.30, 1.08, -0.54, 0.30, 1.30, -0.38, 0.02, "b")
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
	Parts.face(k, "hd.w", 0.30, 0.40, 40, 56, false, -0.86, 0.10)       # (the half that is done is smooth, the other is still in facets)
	Parts.face(k, "rough", 0.30, 0.34, 10, 16, true, 0.10, 0.86)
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
	chamber(k, VC, Vector2(1, 0))
	# its door: two leaves of the wall's own black, that run in a rail and meet on a hair of brass. There is no handle on this side
	var xf := Kit.facing_in(0.0, 0.0, VAP + 0.20, VC)
	var d: Dictionary = z.call("door", "Chamber", xf, 1.42, 2.8, func(q: Kit) -> void:
		q.bx("obs", -0.735, 0.0, -0.04, -0.004, 2.80, 0.04, 0.004, "")
		q.bx("brass", -0.010, 0.02, -0.043, -0.002, 2.78, 0.043, 0.0, ""), func(q: Kit) -> void:
		q.bx("obs", 0.004, 0.0, -0.04, 0.735, 2.80, 0.04, 0.004, "")
		q.bx("brass", 0.002, 0.02, -0.043, 0.010, 2.78, 0.043, 0.0, ""), {"near": 2.0, "speed": 0.6, "when": func() -> bool:
		return ((z.transform * xf).affine_inverse() * ((z.get("host") as Node).call("eye_feet") as Vector3)).z < 0.55})
	z.call("tells", d, 1.0, "Look at the door", "Two leaves, and no handle", "It has shut",
		"Black, like the wall, with a hair of brass where the leaves meet. It has shut so well that a sheet of paper would not go in. There is one thing in this room, and it is as long as a person.")


## the room one lies down in, round `at`, its one door on the side `door`. It is the car of a lift: sn_z_quiet.gd draws the same room
## thirty metres up with the door on another side, and whoever wakes there has not seen anything change
static func chamber(k: Kit, at: Vector2, door: Vector2) -> void:
	var p := Plan.ngon(16, VR, 11.25, at)
	k.flat("f.black", Plan.ngon(16, VR + 0.3, 11.25, at), 0.0)
	k.sol_floor(Plan.ngon(16, VR + 1.0, 11.25, at), 0.0, 0.8)
	for j in 16:
		var a := p[j]
		var b := p[(j + 1) % 16]
		var mid := (a + b) * 0.5
		if (mid - at).normalized().dot(door) > 0.99:
			var w := a.distance_to(b) * 0.5
			k.wall("obs.v", a, b, 0.6, 0.0, VH, [{"s": w, "w": minf(1.42, w * 2.0 - 0.04), "y": 0.0, "h": 2.8}], {"at": at, "revkey": "obs", "sillkey": "brass"})
			k.push(Transform3D(Basis(Vector3.UP, atan2(-door.x, -door.y)), Vector3(mid.x, 0, mid.y)))      # the frame, and the rail the leaves run in
			for x: float in [-1.0, 1.0]:
				k.bx("brass", x * 0.70 - 0.012, 0.0, -0.012, x * 0.70 + 0.012, 2.8, 0.014, 0.0, "b")
			k.bx("brass", -0.712, 2.788, -0.012, 0.712, 2.812, 0.014, 0.0, "")
			for y: float in [0.004, 2.74]:
				k.bx("brz", -0.70, y, -0.30, 0.70, y + 0.05 * float(y > 1.0) + 0.004, -0.10, 0.0, "ew")
			k.pop()
		else:
			k.wall("obs.v", a, b, 0.3, 0.0, VH, [], {"at": at})
		var c := at + (a - at) * 0.985
		k.prism("gilt.t", Kit.scaled(Plan.hexagon(0.022, 0.0, c), 1.0, c), 0.0, VH, {"top": false})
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
	k.sheet("obs.v", rows, true, 1.0)
	var g := RandomNumberGenerator.new()
	g.seed = 277
	for q in 150:
		var a := g.randf() * TAU
		var e := asin(sqrt(g.randf()))
		var r := VR * 0.96 * cos(e)
		var s := g.randf_range(0.004, 0.010)
		var v := Vector3(at.x + cos(a) * r, VH + 0.87 * sin(e), at.y + sin(a) * r)
		k.quad("g.white", v + Vector3(-s, 0, s), v + Vector3(s, 0, s), v + Vector3(s, 0, -s), v + Vector3(-s, 0, -s), Vector3.DOWN)
	# a couch for one, cut from one white stone, on a black step in the middle: a hollow for the head, one for the heels, a cloth folded
	# where the feet come, which somebody is going to draw up
	k.push(Transform3D(Basis.IDENTITY, Vector3(at.x, 0, at.y)))
	k.prism("blk", Kit.cruci(0.92, 1.62, 3, 0.09), 0.0, 0.15)
	k.prism("blk", Kit.cruci(0.68, 1.38, 3, 0.08), 0.15, 0.30)
	k.bx("brass", -0.44, 0.30, -1.14, 0.44, 0.318, 1.14, 0.0, "b")
	var c := Curve3D.new()
	for q: Array in [[-1.10, 0.72], [-0.92, 0.715], [-0.70, 0.70], [-0.42, 0.62], [-0.05, 0.575], [0.30, 0.60], [0.62, 0.625], [0.92, 0.575], [1.10, 0.57]]:
		c.add_point(Vector3(0, q[1], q[0]))
	for i in range(1, c.point_count - 1):
		var t := (c.get_point_position(i + 1) - c.get_point_position(i - 1)) / 6.0
		c.set_point_in(i, -t)
		c.set_point_out(i, t)
	var rows2: Array = []
	for i in 41:
		var p0 := c.sample_baked(c.get_baked_length() * i / 40.0, true)
		var w := 0.40 * (1.0 - 0.10 * pow(absf(i / 20.0 - 1.0), 5.0))
		var row := PackedVector3Array()
		row.append(Vector3(-w + 0.05, 0.318, p0.z * 0.985))
		row.append(Vector3(-w, 0.34, p0.z))
		for u in 13:
			var x := -1.0 + u / 6.0
			var y := p0.y + 0.055 * pow(absf(x), 4.0) - 0.010 - 0.055 * exp(-pow(x * w / 0.105, 2.0) - pow((p0.z + 0.90) / 0.120, 2.0))
			row.append(Vector3(x * w * (0.985 if u in [0, 12] else 1.0), y - (0.018 if u in [0, 12] else 0.0), p0.z))
		row.append(Vector3(w, 0.34, p0.z))
		row.append(Vector3(w - 0.05, 0.318, p0.z * 0.985))
		rows2.append(row)
	k.sheet("hd.w", rows2, false, -1.0)
	for e: int in [0, 40]:
		var cap: PackedVector3Array = rows2[e]
		var f := PackedVector3Array()
		for v: Vector3 in cap:
			f.append(v)
		for q in range(1, f.size() - 1):
			k.face("hd.w", PackedVector3Array([f[0], f[q], f[q + 1]]), Vector3(0, 0, -1.0 if e == 0 else 1.0))
	for q in 4:
		k.bx("musl", -0.29 + 0.006 * q, 0.590 + 0.030 * q, 0.70 + 0.008 * q, 0.29 - 0.008 * q, 0.619 + 0.030 * q, 0.99 - 0.004 * q, 0.010, "")
	k.band("g.ring", Plan.ngon(96, 2.05), Plan.ngon(96, 2.02), 0.004)
	k.sol_box(-0.42, 0.0, -1.14, 0.42, 0.62, 1.14)
	k.sol_box(-0.68, 0.0, -1.38, 0.68, 0.30, 1.38)
	k.sol_box(-0.92, 0.0, -1.62, 0.92, 0.15, 1.62)
	k.pop()


## ... and what one sees it by, the same down here and up there
static func chamber_light(z: Node3D, at: Vector2) -> void:
	# what comes down is no more than a starlit night has, and it lies on the couch
	z.call("spot", Vector3(at.x, VH + 0.55, at.y + 0.2), Vector3(at.x, 0.4, at.y), Color(0.86, 0.93, 1.0), 2.1, 5.5, 33.0, {"shadow": true, "fog": 0.5, "spec": 0.5, "att": 0.6, "edge": 0.9, "size": 0.12, "name": "Couch"})
	# ... and from the ring in the floor comes as much as draws the room: sixteen gold threads, a line of brass, the edge of a step. (It stands in the
	# middle of the couch, so that no patch of floor gives it away, and has no gloss: every wall is a mirror)
	z.call("omni", Vector3(at.x, 0.55, at.y), Color(0.80, 0.90, 1.0), 1.4, 5.6, {"att": 0.8, "fog": 0.05, "spec": 0.0, "name": "Ring", "stands": "the line of light round the Chamber's floor"})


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
	# the masonry between the rooms: in each a hole the size of the light, a little less than the shaft's bore, so that no gilt is touched
	for zz: float in [-13.2, -28.5]:
		var y := ray(zz)
		for s: float in [-1.0, 1.0]:
			box.call(s * SW * 0.5, s * 14.0, -1.0, 30.0, zz - 0.15, zz + 0.15)
		box.call(-SW * 0.5, SW * 0.5, -1.0, y - BEAM, zz - 0.15, zz + 0.15)
		box.call(-SW * 0.5, SW * 0.5, y + BEAM, 30.0, zz - 0.15, zz + 0.15)
	box.call(-12.0, 12.0, 17.0, 17.4, -30.0, -12.3)
	box.call(-9.0, 9.0, 9.0, 9.4, -50.0, -28.3)
	# (a lamp that stands for the sun has to stand on the line of the ray it is there for: from anywhere else its rays, which spread, miss)
	# ... its cone no wider than the window (134 m from it): every metre it lights in vain is taken from the sharpness of the rest
	var noon: Light3D = z.call("spot", FACE + S * 186.0, Vector3(0, 14.8, 11.5), Color(1.0, 0.93, 0.80), 6.6, 260.0, 5.6, {"shadow": true, "fog": 0.0, "att": 0.0, "edge": 0.15, "size": 1.0, "soft": 0.08, "gi": 0.9, "bias": 0.03, "nbias": 0.8, "blur": 0.8, "name": "Noon"})
	# (in the drum's air: one shaft, in the window's own shape)
	z.call("shafts", "Air", Transform3D(Basis.IDENTITY, Vector3(0, 0, wz0)), [[0.0, 4.4, 0.62, 27.0, 4.6, 4]], noon, Vector3(-DR, 0, -DAP), Vector3(DR, DH, wz0),
		{"thick": wz1 - wz0, "k": 0.0026, "fwd": 0.25, "dust": 0.35, "glass": 0.35})
	z.call("area", Vector3(0, 13.5, DAP + 0.2), Vector3(0, -0.15, -1), 4.2, 25.0, Color(0.74, 0.86, 1.0), 0.26, 21.0, {"fog": 0.4, "spec": 0.3, "nogi": true})      # (no farther than the far wall: it throws no shadow)
	# what one sees of it in the air of the two rooms behind
	var rk := Kit.new()
	for q: Array in [[UC.y + UAP + 1.3, UC.y - UAP - 1.3], [CC.y + CAP + 1.3, FACE.z - 0.80]]:      # (out of one bore and into the next, and at the last against the back of the seat: its ends are never seen)
		var m: float = (float(q[0]) + float(q[1])) * 0.5
		rk.tube("ray", PackedVector3Array([Vector3(0, ray(q[0]), q[0]), Vector3(0, ray(m), m), Vector3(0, ray(q[1]), q[1])]), [0.60, 0.60, 0.60 if float(q[1]) > -30.0 else 0.50], 20)
	z.call("mover", "NoonRay", rk, Transform3D.IDENTITY)
	# (these rooms are white falling to grey: no lamp in them is amber)
	var wh := Color(0.95, 0.975, 1.0)
	# the Unrobing: a lamp in the head of each niche, on what stands in it, and what the shaft leaves in the air
	for q: Array in [[90.0, 6.6, 1.7, 7.4, 24.0], [330.0, 6.6, 1.7, 7.4, 24.0], [270.0, 3.15, 1.25, 3.2, 34.0]]:
		var a := deg_to_rad(float(q[0]))
		var d := Vector2(cos(a), sin(a))
		var u := UC + d * (UAP - 0.10)
		var r := UC + d * (UAP + float(q[2]) * 0.56)
		z.call("spot", Vector3(u.x, q[1], u.y), Vector3(r.x, 1.1, r.y), wh, q[3], float(q[1]) + 1.6, q[4], {"shadow": true, "fog": 0.6, "spec": 0.12, "att": 0.7, "size": 0.05, "name": "OnRobe%d" % int(q[0])})
		z.call("omni", Vector3(u.x, 0.45, u.y), wh, 0.22, 2.8, {"att": 1.0, "fog": 0.05, "spec": 0.05})
	# ... and in the head of the fourth one that lies down the folds of its cloth
	var dc := Vector2(cos(deg_to_rad(150.0)), sin(deg_to_rad(150.0)))
	var c0 := UC + dc * (UAP - 0.30)
	var c1 := UC + dc * (UAP + 0.17)
	z.call("spot", Vector3(c0.x, 7.5, c0.y), Vector3(c1.x, 0.4, c1.y), wh, 8.0, 9.0, 40.0, {"shadow": true, "fog": 0.4, "spec": 0.05, "att": 0.5, "edge": 0.8, "size": 0.05, "nogi": true, "name": "OnCloth"})
	z.call("omni", Vector3(0, 7.8, UC.y), Color(0.93, 0.965, 1.0), 0.50, 10.0, {"att": 0.8, "fog": 0.05, "spec": 0.0})
	# the Carving Room: a work light on the stone, a glow back from the lit seat, a lamp before each shelf, above it and in front
	z.call("spot", Vector3(1.0, 2.76, FACE.z - 1.6), Vector3(1.95, 1.2, FACE.z + 0.2), wh, 5.0, 4.5, 40.0, {"shadow": true, "fog": 0.8, "size": 0.05, "spec": 0.6, "name": "Work"})
	z.call("omni", Vector3(0, 2.0, FACE.z + 1.2), Color(1.0, 0.975, 0.94), 0.46, 6.5, {"att": 0.9, "fog": 0.2, "spec": 0.0})
	z.call("omni", Vector3(0, 4.6, CC.y + 0.6), Color(0.93, 0.965, 1.0), 0.21, 11.0, {"att": 0.6, "fog": 0.05, "spec": 0.0, "nogi": true, "name": "Room"})      # (what the lit seat and the ray leave in it: a ceiling, and that it has corners)
	for a: float in [30.0, 210.0, 270.0]:
		var d := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
		var u := CC + d * (CAP - 1.75)
		var r := CC + d * (CAP + 0.1)
		z.call("spot", Vector3(u.x, 3.9, u.y), Vector3(r.x, 1.65, r.y), wh, 6.0, 5.0, 46.0, {"shadow": true, "fog": 0.2, "spec": 0.7, "att": 0.8, "edge": 0.6, "size": 0.05, "name": "Shelf%d" % int(a)})
	chamber_light(z, VC)
	z.call("bounce", Vector3(0, 14.0, -20.4), Vector3(25.5, 32.0, 66.0), {"interior": true, "energy": 0.5, "prop": 0.55})
	for q: Array in [[Vector3(0, 14.4, 0), Vector3(23.0, 30.0, 23.4), -10.0], [Vector3(0, 7.4, UC.y), Vector3(13.0, 16.0, 11.3), -5.4], [Vector3(0, 3.8, CC.y), Vector3(12.6, 8.6, 10.9), -1.8], [Vector3(0, 2.2, VC.y), Vector3(8.2, 5.2, 8.2), -0.6],
			[Vector3(7.0, 2.2, -14.4), Vector3(4.4, 4.8, 10.4), -0.7], [Vector3(-6.2, 2.0, -28.5), Vector3(2.8, 4.4, 9.8), -0.5], [Vector3(6.0, 1.8, -43.4), Vector3(3.4, 4.0, 11.6), -0.4]]:
		z.call("probe", q[0], q[1], {"off": Vector3(0, q[2], 0.8), "far": 60.0, "blend": 0.4})
	z.call("dust", Vector3(0, 9.0, -1.0), Vector3(6.0, 17.0, 18.0), 380, Color(1.0, 0.97, 0.9), 0.010)
	z.call("dust", Vector3(0, ray(UC.y), UC.y), Vector3(1.1, 5.0, 10.0), 90, Color(1.0, 0.95, 0.86), 0.007)


# ------------------------------------------------------------------ who is here, and what one can do
static func _uses(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	for s: float in [-1.0, 1.0]:      # two in black cloth at the door, their faces under it
		Servant.stand(z, Servant.steward(z, "Mourner%d" % int(s), Kit.facing_in(deg_to_rad(-60.0), 0.0, DAP - 0.55) * k.at(Vector3(s * 1.95, 0, 0), -s * 0.25), {"cloth": "blkc", "sash": "blkc", "glow": "g.off"}))
	z.call("use", Vector3(0, 1.0, 0.0), "Turn round", func(_c: Dictionary) -> bool:
		host.call("toast", "The Turn", "Whoever goes on has the window behind them. My shadow lay on the floor in front of me, and pointed at the opening with the gilt bars. The light goes straight through there. I went round.", 10.0)
		return true, {"sub": "The gallery's line ends here. The other begins", "reach": 2.2})
	z.call("use", Vector3(0, 1.6, DAP - 0.6), "Look out", func(_c: Dictionary) -> bool:
		host.call("toast", "The last window", "The prow of the star, and past it nothing but light. It is the only window in the building that nobody has ever been seen to look out of twice.", 8.0)
		return true, {"sub": "Twenty-seven metres of glass, due north", "reach": 3.0})
	z.call("use", Vector3(UC.x, 0.9, UC.y), "Dip both hands in", func(_c: Dictionary) -> bool:
		host.call("toast", "Very cold", "Over one's head a bar of light as thick as a door crosses the room from wall to wall. It does not touch anything in here.", 8.0)
		return true, {"sub": "Black water, in the way", "reach": 2.4})
	z.call("use", Vector3(8.6, 1.0, -15.2), "Leave the shoes here", func(_c: Dictionary) -> bool:
		host.call("toast", "Eight pairs" if not host.call("has", "barefoot") else "Nine pairs", "They stand side by side with their toes to the wall, and there is a space. The stone is not as cold as I had expected." if not host.call("has", "barefoot") else "Mine are the ones that are still warm.", 9.0)
		host.call("set_flag", "barefoot", true)
		return true, {"sub": "Somebody has left a space on the shelf", "reach": 2.4})
	z.call("use", Vector3(-5.0, 1.5, -28.6), "Look into the slot", func(_c: Dictionary) -> bool:
		host.call("toast", "It goes by", "At the far end of the slot, as far off as I am tall and as far again, something white goes past without stopping. It has gone past there since before I was born, every fine day, on its way down.", 11.0)
		return true, {"sub": "As wide as a hand, and it runs uphill through the wall", "reach": 2.2})
	z.call("use", Vector3(-3.95, 1.5, -18.9), "Look behind the cloth", func(_c: Dictionary) -> bool:
		host.call("sound", "cloth", Vector3(-3.95, 1.5, -18.9), 0.3)
		host.call("toast", "A wall", "The ancestors' gallery goes by on the other side of it. I put my ear to the stone. There are eight thousand of them, and nobody is walking up and down.", 9.0)
		return true, {"sub": "Where a fourth robe would stand", "reach": 2.6})
	z.call("use", FACE + Vector3(0, -0.4, 0), "Sit in the light", func(_c: Dictionary) -> bool:
		host.call("set_flag", "carved", true)
		host.call("toast", "It is noon", "Something cold and round came to rest on my brow, and began, very gently, to go down the side of my nose. On my left I heard stone being cut.", 11.0)
		return true, {"sub": "The seat faces the way one came. The machine is already moving", "reach": 2.4})
	z.call("use", Vector3(1.95, 1.4, FACE.z), "Look at the stone", func(_c: Dictionary) -> bool:
		host.call("toast", "My own ear" if host.call("has", "carved") else "Half a face", "It is a good likeness. The eyes are shut." if host.call("has", "carved") else "The other half has not been met yet.", 8.0)
		return true, {"sub": "It is still warm from the cutting", "reach": 2.2})
	z.call("use", Vector3(VC.x, 0.7, VC.y), "Lie down", func(_c: Dictionary) -> bool:
		host.call("ride", "quiet", Vector3(0.0, 0.1, 12.2), 0.0, "The door by which I came is not there any more, and nobody has moved it. The stars do not move either. The floor does.")
		return true, {"sub": "There is no handle on the door", "reach": 2.2})
