extends RefCounted
## INDOORS IN THE VALLEY: what stands in the one house of each hamlet that can be entered. A family's room: it is lived in, cooked in and slept in; everything in it has been mended;
## nothing in it is for show but the one shelf that is.
##
##   Hearth.stove(z, k, at, yaw)            a clay stove, lit, with what is on it, and its light
##   Hearth.bed(k, key)                      a box bed, made (part)            Hearth.shelf(k, w, rows, seed)   bowls, jars, a lid too many (part)
##   Hearth.cousin(z, k, xf, at_door, n)     THE COUSIN'S BED: every hamlet has one in the house one can enter, and a cord of `n` knots beside the door (HAMLETS.md, "the beds")
##   Hearth.churn, kettle, bowl, cup, loom, broom, coil, boots, wool, hooks                              parts, by name: k.put(Hearth.churn(k), xf)
##   Hearth.air(z, c, size)                  the room's own air: without it the sky shines through its ceiling
## Every part stands on its origin, its front to +z.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")

const GLOW := Color(1.0, 0.56, 0.25)


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


## a room's own air in a zone under the open sky: c its middle, s its whole size
static func air(z: Node3D, c: Vector3, s: Vector3, col := Color(0.30, 0.27, 0.23), k := 0.20) -> void:
	z.call("probe", c, s, {"ambc": col, "ambe": k, "blend": 0.6})


## ------------------------------------------------------------------ the stove
static func stove(z: Node3D, k: Kit, at: Vector3, yaw := 0.0, o := {}) -> Light3D:
	k.push(k.at(at, yaw))
	var w: float = o.get("w", 1.55)
	var hw := w * 0.5
	var key: String = o.get("key", "o.limed")
	# clay over stone, rounded by hands; three holes for pots; a mouth
	k.bx("m.chis", -hw - 0.12, 0.0, -0.06, hw + 0.12, 0.10, 0.98, 0.02, "b")
	var op := {"s": hw, "w": 0.36, "h": 0.34, "y": 0.20, "rise": 0.12, "deep": 0.42, "fill": "o.dark", "fill_d": 0.40}
	M.wall(k, key, M.Flat.new(V(-hw, 0.80), V(hw, 0.80), V(0, 5)), 0.10, 0.10, 0.70, [op], {"solid": false, "revkey": "o.dark"})
	for e: float in [-1.0, 1.0]:
		k.quad(key, Vector3(e * hw, 0.10, 0.80), Vector3(e * hw, 0.10, 0.0), Vector3(e * hw, 0.70, 0.0), Vector3(e * hw, 0.70, 0.80), Vector3(e, 0, 0))
	k.bx(key, -hw - 0.03, 0.70, 0.0, hw + 0.03, 0.78, 0.84, 0.035, "")
	k.bx(key, -hw, 0.78, 0.0, hw, 1.06, 0.13, 0.03, "b")      # what keeps the pots off the wall
	for i in 3:
		var x := (i - 1) * w * 0.31
		k.lathe_at("fm.iron", V(x, 0.46), PackedVector2Array([V(0.15, 0.775), V(0.155, 0.795), V(0.125, 0.795), V(0.12, 0.76)]), 16)
	k.put(kettle(k), k.at(Vector3(-w * 0.31, 0.79, 0.46), 0.7))
	k.put(pot(k), k.at(Vector3(0, 0.79, 0.46)))
	k.put(bowl(k), k.at(Vector3(w * 0.40, 0.78, 0.70)))
	k.put(bowl(k), k.at(Vector3(w * 0.40, 0.835, 0.70), 0.4))
	k.put(P.flame(k, 0.13, 0.24, "flame.b"), k.at(Vector3(0.0, 0.21, 0.60)))
	k.put(P.flame(k, 0.10, 0.18, "flame.b"), k.at(Vector3(0.07, 0.20, 0.66), 1.2))
	for i in 3:
		k.tube("fm.bark", PackedVector3Array([Vector3(-0.10 + 0.09 * i, 0.215, 0.50), Vector3(-0.05 + 0.06 * i, 0.235 + 0.01 * i, 0.98)]), 0.028, 6, true)
	k.sol_box(-hw - 0.05, 0.0, -0.05, hw + 0.05, 1.06, 0.90)
	k.pop()
	var f: Transform3D = k.xf * k.at(at, yaw)
	var l: Light3D = z.call("omni", f * Vector3(0, 0.52, 1.02), GLOW, o.get("e", 0.55), o.get("r", 4.6), {"att": 1.1, "live": true, "size": 0.12, "name": o.get("name", "Hearth"), "shadow": o.get("shadow", true)})
	return l


static func kettle(k: Kit) -> String:
	var nm := "hh_kettle"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 36.0)
	q.lathe("fm.copper", PackedVector2Array([V(0.0, 0.0), V(0.095, 0.0), V(0.125, 0.045), V(0.13, 0.10), V(0.10, 0.165), V(0.055, 0.195), V(0.05, 0.215), V(0.062, 0.222), V(0.03, 0.245), V(0.012, 0.25), V(0.016, 0.27), V(0.0, 0.28)]), 18)
	q.tube("fm.copper", PackedVector3Array([Vector3(0.115, 0.07, 0), Vector3(0.18, 0.115, 0), Vector3(0.21, 0.20, 0), Vector3(0.235, 0.215, 0)]), [0.026, 0.020, 0.014, 0.012], 8)
	q.tube("fm.iron", PackedVector3Array([Vector3(-0.085, 0.18, 0), Vector3(-0.10, 0.28, 0), Vector3(0.0, 0.35, 0), Vector3(0.10, 0.28, 0), Vector3(0.085, 0.18, 0)]), 0.008, 6)
	return nm


static func pot(k: Kit, r := 0.17) -> String:
	var nm := "hh_pot_%d" % int(r * 100.0)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 36.0)
	q.lathe("fm.iron", PackedVector2Array([V(0.0, 0.0), V(r * 0.7, 0.01), V(r, r * 0.55), V(r * 1.02, r * 1.05), V(r * 1.08, r * 1.10), V(r * 0.95, r * 1.10), V(r * 0.92, r * 0.9)]), 18)
	q.lathe("m.plank", PackedVector2Array([V(r * 0.99, r * 1.11), V(r * 0.99, r * 1.20), V(0.0, r * 1.22)]), 18)
	q.bx("fm.grey", -0.055, r * 1.21, -0.016, 0.055, r * 1.21 + 0.035, 0.016, 0.006, "b")
	return nm


## a bowl of birch; down: turned over
static func bowl(k: Kit, down := false, key := "m.pale") -> String:
	var nm := "hh_bowl%d%s" % [int(down), key.replace(".", "")]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 32.0)
	var o := PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.032, 0.010), V(0.056, 0.028), V(0.066, 0.056), V(0.062, 0.057), V(0.050, 0.032), V(0.0, 0.016)])
	if down:
		o = PackedVector2Array([V(0.066, 0.0), V(0.057, 0.028), V(0.032, 0.046), V(0.031, 0.056), V(0.026, 0.056), V(0.024, 0.050), V(0.0, 0.050)])
	q.lathe(key, o, 18)
	return nm


## what tea is beaten in with butter and salt: as high as a child, hooped with brass
static func churn(k: Kit) -> String:
	var nm := "hh_churn"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 45.0)
	q.lathe("m.plank", PackedVector2Array([V(0.105, 0.0), V(0.088, 0.86), V(0.074, 0.86), V(0.074, 0.80), V(0.0, 0.80)]), 16)
	for y: float in [0.03, 0.30, 0.56, 0.82]:
		q.lathe("m.brass2", PackedVector2Array([V(0.106 - y * 0.0198, y), V(0.111 - y * 0.0198, y + 0.006), V(0.111 - y * 0.0198, y + 0.032), V(0.106 - y * 0.0198, y + 0.038)]), 16)
	q.tube("fm.grey", PackedVector3Array([Vector3(0.02, 0.6, 0), Vector3(0.0, 1.24, 0.03)]), 0.013, 6, true)
	return nm


## a box bed: a frame, straw, a pad of felt, a blanket, a pillow. Its head is at -x, its open side +z. key: the blanket
static func bed(k: Kit, key := "c.wool", made := true) -> String:
	var nm := "hh_bed_%s%d" % [key.replace(".", ""), int(made)]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 60.0)
	q.bx("m.timb", -1.02, 0.0, -0.46, 1.02, 0.30, 0.46, 0.012, "b")
	for i in 3:
		q.bx("m.beam", -0.94 + 0.64 * i, 0.06, 0.46, -0.94 + 0.64 * i + 0.58, 0.25, 0.472, 0.006, "n")
	q.bx("m.timb", -1.06, 0.0, -0.48, -1.0, 0.74, 0.48, 0.015, "b")
	q.bx("m.timb", 1.0, 0.0, -0.48, 1.06, 0.52, 0.48, 0.015, "b")
	q.bx("c.felt", -0.99, 0.30, -0.44, 0.99, 0.39, 0.44, 0.035, "b")
	# the blanket, drawn over the edge; a fold at its head
	var rows: Array = []
	for j in 9:
		var x := -0.56 + 1.545 * j / 8.0
		var l := PackedVector3Array()
		for c: Array in [[-0.455, 0.40], [-0.43, 0.425], [-0.2, 0.432], [0.1, 0.430], [0.36, 0.428], [0.455, 0.405], [0.478, 0.33], [0.482, 0.20 + 0.018 * sin(j * 1.9)]]:
			l.append(Vector3(x, float(c[1]) + 0.006 * sin(j * 2.3 + float(c[0]) * 9.0), float(c[0])))
		rows.append(l)
	q.sheet(key, rows, false, 1.0, true)
	q.bx(key, -0.60, 0.424, -0.445, -0.46, 0.452, 0.46, 0.013, "")
	q.bx("c.white", -0.93, 0.39, -0.30, -0.66, 0.49, 0.30, 0.045, "b")
	return nm


## a plank on two pegs with what a kitchen has: w wide, so many planks, .30 apart; it hangs with its lowest plank at its origin, its back at z 0
static func shelf(k: Kit, w := 1.4, rows := 2, seed_ := 0) -> String:
	var nm := "hh_shelf_%d_%d_%d" % [int(w * 100.0), rows, seed_]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 40.0)
	for j in rows:
		var y := 0.34 * j
		q.bx("m.plank", -w * 0.5, y - 0.028, 0.0, w * 0.5, y, 0.25, 0.005, "")
		for e: float in [-1.0, 1.0]:
			q.bx("m.beam", e * (w * 0.5 - 0.14) - 0.02, y - 0.15, 0.0, e * (w * 0.5 - 0.14) + 0.02, y - 0.028, 0.05, 0.0, "nt")
			q.bx("m.beam", e * (w * 0.5 - 0.14) - 0.02, y - 0.07, 0.05, e * (w * 0.5 - 0.14) + 0.02, y - 0.028, 0.21, 0.0, "nt")
		var x := -w * 0.5 + 0.12
		var i := 0
		while x < w * 0.5 - 0.10:
			var r := F.rnd(i + 17 * j, seed_ + 81)
			if r < 0.42:      # bowls, one in another
				for n in 1 + int(4.0 * F.rnd(i + 5 * j, seed_ + 82)):
					q.lathe_at("m.pale" if i % 3 > 0 else "m.pot", V(x, 0.125), PackedVector2Array([V(0.03, y + 0.022 * n), V(0.056, y + 0.026 + 0.022 * n), V(0.066, y + 0.056 + 0.022 * n), V(0.058, y + 0.050 + 0.022 * n), V(0.0, y + 0.02 + 0.022 * n)]), 12)
				x += 0.16
			elif r < 0.72:      # a jar with a cloth over it
				var h := 0.13 + 0.10 * F.rnd(i, seed_ + 83)
				q.lathe_at("m.pot" if i % 2 == 0 else "m.tuff", V(x, 0.125), PackedVector2Array([V(0.04, y), V(0.068, y + h * 0.45), V(0.05, y + h * 0.9), V(0.052, y + h)]), 12)
				q.lathe_at("c.white" if i % 3 > 0 else "c.wool", V(x, 0.125), PackedVector2Array([V(0.066, y + h * 0.84), V(0.058, y + h + 0.004), V(0.0, y + h + 0.012)]), 10)
				x += 0.165
			elif r < 0.86:      # a box
				q.bx("m.pale", x - 0.06, y, 0.05, x + 0.09, y + 0.09, 0.19, 0.004, "b")
				x += 0.20
			else:
				x += 0.10
			i += 1
	return nm


## a coil of rope on a peg
static func coil(k: Kit) -> String:
	var nm := "hh_coil"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 45.0)
	q.tube("m.beam", PackedVector3Array([Vector3(0, 0, -0.02), Vector3(0, 0.02, 0.10)]), 0.012, 6, true)
	for j in 5:
		var pts := PackedVector3Array()
		var r := 0.17 + 0.008 * j
		for i in 17:
			var a := TAU * i / 16.0
			pts.append(Vector3(r * sin(a) + 0.006 * j, -r * 1.25 + r * 1.25 * cos(a) + 0.02, 0.025 + 0.014 * j + 0.008 * sin(a * 3.0 + j)))
		q.tube("m.rope", pts, 0.009, 5)
	return nm


## a pair of felt boots; wet: they have been where the river is
static func boots(k: Kit, wet := false) -> String:
	var nm := "hh_boots%d" % int(wet)
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 34.0)
	for e: float in [-1.0, 1.0]:
		q.push(q.at(Vector3(0.085 * e, 0, 0), 0.10 * e))
		q.bx("m.beamd", -0.045, 0.0, -0.10, 0.045, 0.022, 0.155, 0.010, "")
		q.push(Transform3D(Basis.IDENTITY.scaled(Vector3(0.85, 1, 1)), Vector3.ZERO))
		q.lathe_at("c.felt" if not wet else "c.dark", V(0, -0.045), PackedVector2Array([V(0.058, 0.02), V(0.056, 0.12), V(0.066, 0.30), V(0.060, 0.30), V(0.050, 0.20)]), 12)
		q.pop()
		q.ball("c.felt" if not wet else "c.dark", Vector3(0, 0.045, 0.06), 0.052, 10, 0.85)
		q.ball("c.felt" if not wet else "c.dark", Vector3(0, 0.040, 0.105), 0.046, 10, 0.80)
		q.pop()
	return nm


## a heddle loom against a wall, with a cloth begun: 1.2 wide, 1.7 high
static func loom(k: Kit, key := "c.wool") -> String:
	var nm := "hh_loom_" + key.replace(".", "")
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 50.0)
	for e: float in [-1.0, 1.0]:
		q.bx("m.timb", e * 0.60 - 0.035, 0.0, 0.0, e * 0.60 + 0.035, 1.72, 0.08, 0.006, "b")
		q.bx("m.timb", e * 0.60 - 0.035, 0.0, 0.08, e * 0.60 + 0.035, 0.07, 0.75, 0.006, "b")
		q.bx("m.timb", e * 0.60 - 0.03, 0.55, 0.08, e * 0.60 + 0.03, 0.61, 0.62, 0.006, "")
	for q_: Array in [[1.62, 0.04], [0.60, 0.60], [1.10, 0.22]]:
		q.tube("m.beam", PackedVector3Array([Vector3(-0.66, q_[0], q_[1]), Vector3(0.66, q_[0], q_[1])]), 0.032, 8, true)
	for i in 30:
		var x := -0.45 + 0.9 * i / 29.0
		q.tube("c.white", PackedVector3Array([Vector3(x, 1.63, 0.07), Vector3(x, 0.93, 0.40)]), 0.0022, 3)
	q.quad(key, Vector3(-0.46, 0.63, 0.625), Vector3(0.46, 0.63, 0.625), Vector3(0.46, 0.95, 0.395), Vector3(-0.46, 0.95, 0.395), Vector3(0, 0.6, 0.8))
	q.quad(key, Vector3(0.46, 0.63, 0.620), Vector3(-0.46, 0.63, 0.620), Vector3(-0.46, 0.95, 0.390), Vector3(0.46, 0.95, 0.390), Vector3(0, -0.6, -0.8))
	return nm


## balls of spun wool in a basket
static func wool(k: Kit) -> String:
	var nm := "hh_wool"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 36.0)
	q.lathe("m.reed", PackedVector2Array([V(0.0, 0.01), V(0.15, 0.0), V(0.20, 0.18), V(0.205, 0.20), V(0.185, 0.19), V(0.14, 0.05), V(0.0, 0.05)]), 16)
	for i in 6:
		var a := TAU * i / 5.0
		var r := 0.10 if i < 5 else 0.0
		q.ball(["c.wool", "c.white", "c.maro", "c.felt", "c.white", "c.wool"][i], Vector3(r * cos(a), 0.17 + (0.05 if i == 5 else 0.0), r * sin(a)), 0.062, 9)
	return nm


static func broom(k: Kit) -> String:
	var nm := "hh_broom"
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 36.0)
	q.push(Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3.ZERO))
	q.tube("m.timb", PackedVector3Array([Vector3(0, 0.30, 0), Vector3(0.01, 1.36, 0)]), 0.012, 6, true)
	for i in 14:
		var a := TAU * i / 14.0
		q.tube("fm.straw", PackedVector3Array([Vector3(0.012 * cos(a), 0.46, 0.012 * sin(a)), Vector3(0.05 * cos(a), 0.22, 0.03 * sin(a)), Vector3(0.10 * cos(a), 0.0, 0.05 * sin(a))]), [0.012, 0.014, 0.006], 4)
	q.lathe("m.rope", PackedVector2Array([V(0.030, 0.36), V(0.034, 0.37), V(0.034, 0.41), V(0.028, 0.42)]), 10)
	q.pop()
	return nm


## a row of pegs with coats on them (some with nothing): w wide, 1.7 above the floor it is made for its origin is at the pegs' height
static func hooks(k: Kit, w := 1.2, what := ["c.wool", "", "c.felt", "c.dark"]) -> String:
	var nm := "hh_hooks_%d_%d" % [int(w * 100.0), hash(what) & 0xffff]
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 42.0)
	q.bx("m.plank", -w * 0.5, -0.05, 0.0, w * 0.5, 0.05, 0.022, 0.004, "n")
	for i in what.size():
		var x := -w * 0.5 + w * (i + 0.5) / what.size()
		q.tube("m.beam", PackedVector3Array([Vector3(x, 0, 0.0), Vector3(x, 0.025, 0.10)]), 0.012, 6, true)
		if what[i] == "":
			continue
		var rows: Array = []
		for j in 7:
			var t := j / 6.0
			var l := PackedVector3Array()
			var hw := 0.05 + 0.17 * pow(t, 0.55)
			for c in 9:
				var u := c / 8.0 * 2.0 - 1.0
				l.append(Vector3(x + hw * u, 0.015 - 0.98 * t, 0.035 + 0.075 * (1.0 - u * u) * (0.6 + 0.4 * t) + 0.018 * cos(u * 9.0 + i) * t))
			rows.append(l)
		q.sheet(what[i], rows, false, 1.0, true)
	return nm


# ------------------------------------------------------------------ the cousin's
## a cord with so many knots in it, doubled over a nail: about .8 m long
static func cord(k: Kit, n: int) -> String:
	var nm := "hh_cord_%d" % n
	if k.has_part(nm):
		return nm
	var q := k.part(nm, 26.0)
	q.tube("fm.iron", PackedVector3Array([Vector3(0, 0.0, -0.01), Vector3(0, 0.006, 0.045)]), 0.0045, 5, true)
	var l := n * 0.024 + 0.12
	var pts := PackedVector3Array()
	var m := 40
	for i in m + 1:
		var s := l * i / m
		var half := l * 0.5
		var side := -1.0 if s < half else 1.0
		var down := absf(s - half)
		pts.append(Vector3(side * minf(0.022, down * 0.4) + 0.004 * sin(s * 31.0), 0.006 - down, 0.024 + 0.003 * cos(s * 23.0)))
	q.tube("m.rope", pts, 0.0035, 5)
	for i in n:
		var s := 0.06 + 0.024 * i
		var half := l * 0.5
		var side := -1.0 if s < half else 1.0
		var down := absf(s - half)
		q.ball("m.rope", Vector3(side * minf(0.022, down * 0.4) + 0.004 * sin(s * 31.0), 0.006 - down, 0.024 + 0.003 * cos(s * 23.0)), 0.0078, 6, 1.1)
	return nm


## xf: where the bed stands (its head at -x, its open side +z); door: the wall's face beside the door, about 1.55 above the floor, +z into the room; n: the hamlet's beds
static func cousin(z: Node3D, k: Kit, xf: Transform3D, door: Transform3D, n: int) -> void:
	k.put(bed(k, "c.white"), xf)
	k.put(bowl(k, true), xf * Transform3D(Basis.IDENTITY, Vector3(0.12, 0.432, 0.02)))
	k.push(xf)
	k.sol_box(-1.06, 0.0, -0.48, 1.06, 0.44, 0.48)
	k.pop()
	k.put(cord(k, n), door)


## what is written of the two, for a builder's NOTES: `NOTES := [...] + Hearth.cousins(...)` is not possible in a const: put the two rows in by hand, with these words
const BED := "It has been made for some time. The blanket is of the undyed kind. The bowl on it is upside down, so that no dust gets in."
const BED_ASKED := "\"That is my cousin's.\""
