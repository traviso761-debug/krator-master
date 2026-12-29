extends RefCounted
## WHAT IS SHOWN IN THE KORA (PLAN.md, section 4): what was taken from the Sultan, what the caravans paid, what the house has made. Every one is a thing with
## a story in it (one pole of the litter sawn through; a bell with no clapper; a camel on wheels that nobody came for), so none is a crate with a label. All
## take the kit, stand on the floor of their own axes and look to +z, unless they say otherwise; those that return a name are parts.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ to stand things on, and to keep hands off them
## a plinth: black stone, a carved panel to each side, a thread of gilt; its top at y h
static func plinth(k: Kit, w: float, d: float, h: float, key := "n.lac") -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	k.sb("n.bas", -hw - 0.05, 0.0, -hd - 0.05, hw + 0.05, 0.10, hd + 0.05, 0.012)
	k.sb(key, -hw, 0.10, -hd, hw, h - 0.05, hd, 0.006, "tb")
	k.bx("n.bas.b", -hw - 0.035, h - 0.05, -hd - 0.035, hw + 0.035, h, hd + 0.035, 0.010, "b")
	for y: float in [0.125, h - 0.085]:
		k.bx("n.giltb", -hw - 0.006, y, -hd - 0.006, hw + 0.006, y + 0.014, hd + 0.006, 0.0, "tb")


## a cage of black rods with a ring in its door, over what stands on a plinth; a lock on it
static func cage(k: Kit, w: float, d: float, y0: float, y1: float, gap := 0.085) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	for y: float in [y0, y1 - 0.02]:
		for s: float in [-1.0, 1.0]:
			k.bx("n.iron", -hw, y, s * hd - 0.010, hw, y + 0.02, s * hd + 0.010)
			k.bx("n.iron", s * hw - 0.010, y, -hd + 0.010, s * hw + 0.010, y + 0.02, hd - 0.010, 0.0, "ns")
	var rod := "rod_%d" % roundi((y1 - y0) * 1000.0)
	if not k.has_part(rod):
		k.part(rod, 26.0).lathe("n.iron", PackedVector2Array([V(0.0055, 0.0), V(0.0055, y1 - y0)]), 6)
	for s: float in [-1.0, 1.0]:
		var n := int(w / gap)
		for j in n + 1:
			k.put(rod, k.at(W(-hw + w * j / n, y0, s * hd)))
		n = int(d / gap)
		for j in range(1, n):
			k.put(rod, k.at(W(s * hw, y0, -hd + d * j / n)))
	k.tube("n.iron", PackedVector3Array([W(0.0, y1, 0.0), W(0.0, y1 + 0.05, 0.0)]), 0.008, 6)
	k.bx("n.brz", hw * 0.5 - 0.028, (y0 + y1) * 0.5 - 0.045, hd + 0.006, hw * 0.5 + 0.028, (y0 + y1) * 0.5 + 0.022, hd + 0.030, 0.006)
	k.tube("n.iron", PackedVector3Array([W(hw * 0.5 - 0.016, (y0 + y1) * 0.5 + 0.02, hd + 0.018), W(hw * 0.5 - 0.016, (y0 + y1) * 0.5 + 0.055, hd + 0.012), W(hw * 0.5 + 0.016, (y0 + y1) * 0.5 + 0.055, hd + 0.012), W(hw * 0.5 + 0.016, (y0 + y1) * 0.5 + 0.02, hd + 0.018)]), 0.0045, 5)
	k.sol_box(-hw, y0, -hd, hw, y1, hd)


## a small hanging lamp over a relic: an iron arm out of the wall behind, a chain, a brass bowl with a flame (the lamp itself is the zone's)
static func arm_lamp(k: Kit, p: Vector3, out := 0.55) -> Vector3:
	k.push(k.at(p))
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(0, 0, 0), W(0, 0.10, out * 0.5), W(0, 0.02, out)]), 0.12, 5), 0.011, 6)
	k.lathe_z("n.iron", W(0, 0, 0.0), 0.05, 0.016, 12)
	k.tube("n.iron", PackedVector3Array([W(0, 0.02, out), W(0, -0.20, out)]), 0.0035, 4)
	k.push(k.at(W(0, -0.27, out)))
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.03, 0.004), V(0.062, 0.03), V(0.070, 0.055), V(0.070, 0.055), V(0.062, 0.052), V(0.0, 0.040)]), 14)
	k.put(O.flame(k, 0.034, 0.10), k.at(W(0, 0.045, 0)))
	k.pop()
	k.pop()
	return p + W(0, -0.14, out)


# ------------------------------------------------------------------ taken from the Sultan
## one of his portraits, hung the wrong way up: the middle of its back on the wall at the origin
static func portrait(k: Kit, key: String, w: float, h: float, over := true) -> void:
	var hw := w * 0.5
	var hh := h * 0.5
	var z := 0.045
	if over:
		k.panel(key, W(hw, hh, z), W(-hw, hh, z), W(-hw, -hh, z), W(hw, -hh, z), Vector3.BACK)
	else:
		k.panel(key, W(-hw, -hh, z), W(hw, -hh, z), W(hw, hh, z), W(-hw, hh, z), Vector3.BACK)
	var f := 0.13
	for q: Array in [[-hw - f, -hh - f, hw + f, -hh], [-hw - f, hh, hw + f, hh + f], [-hw - f, -hh, -hw, hh], [hw, -hh, hw + f, hh]]:
		k.bx("n.gilt", q[0], q[1], 0.0, q[2], q[3], 0.085, 0.022, "n")
	for q: Array in [[-hw - 0.012, -hh - 0.012, hw + 0.012, -hh + 0.006], [-hw - 0.012, hh - 0.006, hw + 0.012, hh + 0.012], [-hw - 0.012, -hh, -hw + 0.006, hh], [hw - 0.006, -hh, hw + 0.012, hh]]:
		k.bx("n.giltb", q[0], q[1], 0.04, q[2], q[3], 0.098, 0.004, "n")
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			k.put(O.boss(k, 0.09), k.at(W(sx * (hw + f * 0.5), sy * (hh + f * 0.5), 0.082)))
	# (its cartouche, which is now on top, and the cord it hangs by, tied to what was its foot)
	k.bx("n.gilt", -0.22, -hh - f - 0.02 if not over else hh + f - 0.06, 0.05, 0.22, -hh - f + 0.10 if not over else hh + f + 0.06, 0.11, 0.02, "n")
	k.tube("n.rope", PackedVector3Array([W(-hw * 0.7, hh + f, 0.03), W(0.0, hh + f + 0.42, 0.02), W(hw * 0.7, hh + f, 0.03)]), 0.010, 5)
	k.lathe_z("n.iron", W(0.0, hh + f + 0.42, 0.03), 0.028, 0.05, 10)
	if over:      # at its foot, which was its top: two gilt eyes, and in them what is left of the silk it hung by at the Palace
		for s: float in [-1.0, 1.0]:
			var x := s * hw * 0.66
			var y := -hh - f
			k.lathe_z("n.gilt", W(x, y - 0.030, 0.028), 0.040, 0.018, 14)
			var foot := y - (0.34 if s < 0.0 else 0.22)
			k.tube("c.crimson", PackedVector3Array([W(x, y - 0.025, 0.050), W(x + 0.022, y - 0.10, 0.058), W(x - 0.006, foot + 0.02, 0.050)]), 0.011, 6)
			k.push(k.at(W(x - 0.006, foot, 0.050)))
			k.lathe("n.gilt", PackedVector2Array([V(0.0, -0.022), V(0.019, -0.012), V(0.019, 0.012), V(0.0, 0.024)]), 10)
			k.lathe("c.crimson", PackedVector2Array([V(0.0, -0.155), V(0.030, -0.150), V(0.021, -0.060), V(0.014, -0.016)]), 12)
			k.pop()


## THE SULTAN'S CARRYING CHAIR, a seat for one and the width of two: pierced sides, a gilt dome on four turned posts, his cushions; two poles, and the front
## end of one of them sawn through. It leans: that corner stands on three books
static func litter(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, 0.035) * Basis(Vector3.RIGHT, 0.02), W(0, 0.0, 0)))
	var hw := 0.92
	var hd := 0.76
	var y := 0.56
	k.bx("l.crimson", -hw, y, -hd, hw, y + 0.13, hd, 0.012)
	for q: float in [y + 0.012, y + 0.105]:
		k.bx("n.gilt", -hw - 0.012, q, -hd - 0.012, hw + 0.012, q + 0.018, hd + 0.012)
	for sx: float in [-1.0, 1.0]:      # its feet are gilt claws
		for sz: float in [-1.0, 1.0]:
			k.push(k.at(W(sx * (hw - 0.10), 0.0, sz * (hd - 0.10))))
			k.lathe("n.gilt", PackedVector2Array([V(0.0, 0.0), V(0.075, 0.02), V(0.090, 0.07), V(0.055, 0.13), V(0.040, 0.26), V(0.060, 0.44), V(0.085, y)]), 12)
			k.pop()
			# the posts
			k.push(k.at(W(sx * (hw - 0.06), y + 0.13, sz * (hd - 0.06))))
			k.lathe("n.gilt", PackedVector2Array([V(0.045, 0.0), V(0.045, 0.05), V(0.024, 0.08), V(0.034, 0.30), V(0.022, 0.40), V(0.022, 0.44), V(0.040, 0.47), V(0.022, 0.50), V(0.030, 0.95), V(0.020, 1.30), V(0.045, 1.36), V(0.045, 1.42)]), 12)
			k.pop()
	# pierced sides, low before, high behind
	for sx: float in [-1.0, 1.0]:
		k.push(k.at(W(sx * (hw - 0.05), 0, 0), PI * 0.5))
		O.screen(k, "x.starg", -hd + 0.10, y + 0.16, hd - 0.10, y + 0.50, 0.0, {"frame": 0.03, "key": "n.gilt2", "solid": false})
		k.pop()
	O.screen(k, "x.starg", -hw + 0.10, y + 0.16, hw - 0.10, y + 0.96, -hd + 0.05, {"frame": 0.035, "key": "n.gilt2", "solid": false})
	# the cushions keep his shape
	k.push(k.at(W(0, y + 0.13, 0.02)))
	P.cushion(k, 1.44, 0.20, "c.violet")
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -1.28), W(0, y + 0.62, -hd + 0.26)))
	k.push(Transform3D(Basis.IDENTITY.scaled(W(1.0, 1.0, 0.52)), Vector3.ZERO))
	P.cushion(k, 1.30, 0.20, "c.gold")
	k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 0.63, y + 0.36, 0.10), PI * 0.5))
		k.lathe_z("c.crimson", W(0, 0, 0), 0.085, 0.60, 14)
		for e: float in [-1.0, 1.0]:
			k.lathe_z("n.gilt", W(0, 0, e * 0.31), 0.045, 0.03, 10)
		k.pop()
	# the canopy: a cornice, a fringe, the dome
	var yc := y + 0.13 + 1.40
	k.bx("n.gilt", -hw - 0.03, yc, -hd - 0.03, hw + 0.03, yc + 0.07, hd + 0.03, 0.014)
	k.bx("l.crimson", -hw + 0.02, yc + 0.07, -hd + 0.02, hw - 0.02, yc + 0.13, hd - 0.02, 0.01)
	for q: Array in [[W(0, yc, hd + 0.03), 0.0, hw], [W(0, yc, -hd - 0.03), PI, hw], [W(hw + 0.03, yc, 0), PI * 0.5, hd], [W(-hw - 0.03, yc, 0), -PI * 0.5, hd]]:
		k.push(k.at(q[0], q[1]))
		O.valance(k, "c.violet", -float(q[2]), float(q[2]), 0.0, 0.16, 0.01)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY.scaled(W(1.0, 1.0, 0.84)), W(0, yc + 0.13, 0)))
	k.lathe("n.gilt", PackedVector2Array([V(0.80, 0.0), V(0.86, 0.05), V(0.90, 0.16), V(0.88, 0.28), V(0.76, 0.43), V(0.52, 0.56), V(0.26, 0.66), V(0.10, 0.76), V(0.06, 0.82), V(0.10, 0.86), V(0.09, 0.92), V(0.03, 0.96), V(0.045, 1.00), V(0.02, 1.05), V(0.006, 1.16)]), 16)
	k.pop()
	# the poles. (the left one, seen by whoever sat in it, ends in a clean cut)
	for sx: float in [-1.0, 1.0]:
		var z1 := 1.02 if sx > 0.0 else 2.25
		k.tube("l.crimson", PackedVector3Array([W(sx * 0.72, y - 0.05, -2.25), W(sx * 0.72, y - 0.05, z1)]), 0.052, 12, sx < 0.0)
		k.lathe_z("n.gilt", W(sx * 0.72, y - 0.05, -2.28), 0.066, 0.10, 12)
		if sx < 0.0:
			k.lathe_z("n.gilt", W(sx * 0.72, y - 0.05, 2.28), 0.066, 0.10, 12)
		else:
			k.lathe_z("n.pale", W(sx * 0.72, y - 0.05, z1 + 0.001), 0.051, 0.004, 14)
	k.pop()
	# what it stands on where it wants to fall over: three volumes of the Household Accounts
	for j in 3:
		k.push(k.at(W(0.80 + 0.012 * j, 0.052 * j, 0.62), 0.1 + 0.17 * j))
		k.bx(["l.crimson", "n.hide", "l.green"][j], -0.17, 0.0, -0.12, 0.17, 0.052, 0.12, 0.004)
		k.bx("parch", -0.160, 0.006, -0.110, 0.172, 0.046, 0.123)
		k.pop()
	k.sol_box(-0.98, 0.0, -0.80, 0.98, 2.2, 0.80)
	for sx: float in [-1.0, 1.0]:
		k.sol_box(sx * 0.72 - 0.07, 0.3, -2.3, sx * 0.72 + 0.07, 0.62, 1.02 if sx > 0.0 else 2.3)


## the end of the pole, on a cushion of its own
static func pole_end(k: Kit) -> void:
	P.cushion(k, 0.46, 0.09, "c.crimson")
	k.push(k.at(W(0, 0.135, 0), 0.4))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
	k.lathe_z("l.crimson", W(0, 0, 0), 0.052, 0.42, 12)
	k.lathe_z("n.gilt", W(0, 0, 0.22), 0.066, 0.10, 12)
	k.lathe_z("n.pale", W(0, 0, -0.212), 0.051, 0.004, 14)
	k.pop()
	k.pop()


## A BELL WITHOUT A CLAPPER in a black frame: 1.8 m wide, 2.5 high. Whoever stoops sees the hook, polished by nothing
static func bell(k: Kit) -> void:
	for s: float in [-1.0, 1.0]:
		k.sb("n.lac", s * 0.86 - 0.09, 0.0, -0.09, s * 0.86 + 0.09, 2.30, 0.09, 0.012)
		k.sb("n.bas", s * 0.86 - 0.16, 0.0, -0.42, s * 0.86 + 0.16, 0.20, 0.42, 0.02)
		for z: float in [-1.0, 1.0]:
			O.slab(k, "n.lac", PackedVector2Array([V(-0.05, 0.0), V(0.05, 0.0), V(0.05, 0.02), V(-0.05, 0.02)]), 0.0, 0.01)
			k.tube("n.lac", PackedVector3Array([W(s * 0.86, 0.20, z * 0.34), W(s * 0.86, 1.05, z * 0.09)]), 0.035, 6)
	k.bx("n.lac", -1.12, 2.22, -0.11, 1.12, 2.42, 0.11, 0.014)
	k.bx("n.giltb", -1.13, 2.245, -0.118, 1.13, 2.262, 0.118)
	for s: float in [-1.0, 1.0]:
		k.bx("n.gilt", minf(s * 1.12, s * 1.17), 2.20, -0.125, maxf(s * 1.12, s * 1.17), 2.44, 0.125, 0.01)
	k.push(k.at(W(0, 1.02, 0)))
	var pr := PackedVector2Array([V(0.470, 0.0), V(0.476, 0.03), V(0.455, 0.075), V(0.425, 0.16), V(0.400, 0.30), V(0.385, 0.31), V(0.385, 0.33), V(0.396, 0.34), V(0.372, 0.52), V(0.345, 0.72), V(0.350, 0.73), V(0.350, 0.75), V(0.335, 0.76), V(0.290, 0.86), V(0.190, 0.925), V(0.0, 0.94)])
	k.lathe("n.brz", pr, 40)
	k.lathe("n.brz", PackedVector2Array([V(0.0, 0.86), V(0.18, 0.86), V(0.27, 0.80), V(0.31, 0.68), V(0.36, 0.30), V(0.40, 0.08), V(0.470, 0.0)]), 40)
	for j in 24:      # a line of the Decree round it in bosses
		var a := TAU * j / 24.0
		k.put(O.boss(k, 0.028), k.at(W(sin(a) * 0.350, 0.62, cos(a) * 0.350), a))
	k.lathe_z("n.brz", W(0, 1.02, 0), 0.085, 0.05, 16, true)
	k.tube("n.iron", PackedVector3Array([W(0, 0.86, 0.0), W(0, 0.80, 0.0), W(0.035, 0.76, 0), W(0.0, 0.72, 0), W(-0.03, 0.75, 0)]), 0.010, 6)
	k.pop()
	k.tube("n.ropek", PackedVector3Array([W(-0.05, 2.28, 0.10), W(-0.03, 2.02, 0.02), W(0.03, 2.02, -0.02), W(0.05, 2.28, -0.10)]), 0.022, 6)
	k.sol_box(-0.48, 0.95, -0.48, 0.48, 2.2, 0.48)


## the die of the Gihon Mint on its anvil, a hammer, nine blanks struck and one not
static func die(k: Kit) -> void:
	k.lathe("n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.12, 0.0), V(0.12, 0.05), V(0.075, 0.08), V(0.075, 0.16), V(0.085, 0.18), V(0.085, 0.18), V(0.0, 0.18)]), 20)
	k.lathe("n.iron", PackedVector2Array([V(0.0, 0.18), V(0.040, 0.18), V(0.040, 0.27), V(0.040, 0.27), V(0.036, 0.272), V(0.0, 0.268)]), 18)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), W(0, 0.2705, 0)))
	k.put(O.boss(k, 0.026), Transform3D.IDENTITY)
	k.pop()
	k.push(k.at(W(0.24, 0.0, 0.02), 0.5))      # the upper die lies beside it, with its face to be seen
	k.lathe_z("n.iron", W(0, 0.036, 0.0), 0.036, 0.15, 16)
	k.lathe_z("n.brz", W(0, 0.036, 0.078), 0.030, 0.004, 16)
	k.pop()
	k.push(k.at(W(-0.24, 0.0, 0.0), -0.3))
	k.tube("n.beam", PackedVector3Array([W(0, 0.03, -0.16), W(0, 0.03, 0.16)]), 0.013, 7, true)
	k.push(k.at(W(0, 0.035, 0.16), PI * 0.5))
	k.lathe_z("n.iron2", W(0, 0, 0), 0.034, 0.13, 12)
	k.pop()
	k.pop()
	for j in 10:
		var a := 0.4 + j * 0.30
		k.push(Transform3D(Basis(Vector3.UP, a * 2.0), W(sin(a - 1.7) * 0.20, 0.0, 0.10 + cos(a - 1.7) * 0.10)))
		k.lathe("n.gilt" if j != 6 else "n.iron2", PackedVector2Array([V(0.0, 0.0), V(0.0135, 0.0), V(0.0135, 0.0022), V(0.0, 0.0026)]), 12)
		k.pop()


## THE PLEASURE DOME, woven, and burnt from one side: w by h, its upper edge at the origin
static func burnt(k: Kit, key: String, w: float, h: float) -> void:
	var b: Variant = k.buf(key)
	var ch: Variant = k.buf("n.tar")
	var n := 72
	var m := 26
	var low := PackedFloat32Array()
	for c in n + 1:
		var u := float(c) / n
		var f := 1.0 - 0.74 * smoothstep(0.42, 0.98, u + 0.05 * sin(u * 23.0) + 0.03 * sin(u * 61.0 + 1.0)) - 0.06 * absf(sin(u * 37.0)) * smoothstep(0.3, 0.6, u)
		low.append(clampf(f, 0.05, 1.0))
	var at := func(c: int, r: int) -> Vector3:
		var u := float(c) / n
		var v: float = low[c] * r / m
		return W(w * (u - 0.5), -h * v, 0.05 + 0.020 * sin(u * 31.0) * v + 0.16 * pow(maxf(0.0, u - 0.45), 2.0) * v)
	var base: int = b.v.size()
	for r in m + 1:
		for c in n + 1:
			var p: Vector3 = at.call(c, r)
			var du: Vector3 = (at.call(mini(c + 1, n), r) as Vector3) - (at.call(maxi(c - 1, 0), r) as Vector3)
			var dv: Vector3 = (at.call(c, maxi(r - 1, 0)) as Vector3) - (at.call(c, mini(r + 1, m)) as Vector3)
			var nn := (k.xf.basis * du.cross(dv)).normalized()
			var T := (k.xf.basis * du).normalized()
			b.v.append(k.xf * p)
			b.n.append(nn)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(V(float(c) / n, low[c] * r / m))
	for r in m:
		for c in n:
			var i := base + r * (n + 1) + c
			b.i.append_array(PackedInt32Array([i, i + 1, i + n + 1, i + 1, i + n + 2, i + n + 1]))
	# what the fire left at its edge
	var rim := PackedVector3Array()
	for c in n + 1:
		if low[c] < 0.97:
			rim.append((at.call(c, m) as Vector3) + W(0, 0.004, 0.004))
	if rim.size() > 2:
		var rad := PackedFloat32Array()
		for j in rim.size():
			rad.append(0.016 + 0.010 * absf(sin(j * 1.9)))
		k.tube("n.tar", rim, rad, 6, true)
	assert(ch != null)
	k.tube("n.lac", PackedVector3Array([W(-w * 0.5 - 0.12, 0.0, 0.05), W(w * 0.5 + 0.12, 0.0, 0.05)]), 0.030, 8, true)
	for s: float in [-1.0, 1.0]:
		k.ball("n.gilt", W(s * (w * 0.5 + 0.14), 0.0, 0.05), 0.046, 9)


## his slippers: he is a large man
static func slippers(k: Kit) -> void:
	P.cushion(k, 0.62, 0.10, "c.black")
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.10 * s).scaled(W(1.75, 1.5, 1.35)), W(s * 0.12, 0.10, -0.02)))
		P.shoe(k, 1, "c.gold", "n.gilt")
		k.pop()


# ------------------------------------------------------------------ paid by the caravans
## twenty-four camel bells on two straps under a beam: 1.5 m wide, the beam's middle at the origin
static func camel_bells(k: Kit) -> void:
	k.tube("n.beam", PackedVector3Array([W(-0.86, 0, 0), W(0.86, 0, 0)]), 0.045, 8, true)
	for j in 24:
		var u := j / 23.0
		var x := lerpf(-0.74, 0.74, u)
		var r := 0.034 + 0.040 * (0.5 + 0.5 * sin(j * 2.4))
		var l := 0.22 + 0.55 * absf(sin(j * 1.7)) + 0.10 * (j % 3)
		k.tube("n.hide", PackedVector3Array([W(x, -0.03, 0.0), W(x, -l, 0.0)]), 0.006, 4)
		k.push(k.at(W(x, -l - r * 2.5, 0.0)))
		k.lathe(["n.brz", "n.iron2", "n.gilt2"][j % 3], PackedVector2Array([V(r, 0.0), V(r * 0.96, r * 0.4), V(r * 0.74, r * 1.6), V(r * 0.45, r * 2.3), V(0.0, r * 2.5)]), 14)
		k.lathe("n.iron", PackedVector2Array([V(0.0, r * 2.2), V(r * 0.7, r * 1.5), V(r, 0.0)]), 12)
		k.tube("n.iron", PackedVector3Array([W(0, r * 1.8, 0), W(0, -r * 0.25, 0)]), 0.004, 4)
		k.ball("n.iron", W(0, -r * 0.25, 0), 0.010, 6)
		if j % 4 == 1:
			k.lathe("c.crimson", PackedVector2Array([V(0.0, -r * 0.9), V(0.020, -r * 0.85), V(0.012, -r * 0.35), V(0.0, -r * 0.3)]), 8)
		k.pop()


## a wall of tea in bricks, w by h by one brick's length, with the gap somebody's cup has made in it
static func tea_wall(k: Kit, w: float, h: float) -> void:
	for j in 2:
		var nm := "teabrick%d" % j
		if not k.has_part(nm):
			var p := k.part(nm, 0.0)
			if j == 0:
				p.bx("n.dung", -0.118, 0.0, -0.068, 0.118, 0.052, 0.068, 0.008)
				p.bx("n.dung", -0.070, 0.050, -0.036, 0.070, 0.055, 0.036, 0.002, "b")
			else:
				p.bx("parch", -0.120, 0.0, -0.070, 0.120, 0.054, 0.070, 0.007)
				p.bx("l.crimson", -0.032, 0.012, 0.0695, 0.032, 0.042, 0.0712, 0.0, "n")
	var row := 0
	var y := 0.0
	while y < h - 0.02:
		var n := int(w / 0.245)
		for j in n:
			var x := -w * 0.5 + w * (j + 0.5) / n + (0.06 if row % 2 else -0.06)
			var hh := P.h1(j + row * 40, 31)
			if y > h * 0.62 and Vector2(x - w * 0.18, (y - h) * 0.8).length() < 0.42:
				continue
			for d in 2:
				k.put("teabrick%d" % (1 if hh > 0.72 else 0), Transform3D(Basis(Vector3.UP, (hh - 0.5) * 0.07), W(clampf(x, -w * 0.5 + 0.12, w * 0.5 - 0.12), y, -0.145 * d + 0.012 * (hh - 0.5))))
		y += 0.055
		row += 1
	k.sol_box(-w * 0.5, 0.0, -0.22, w * 0.5, h, 0.08)


## two hundred and three keys on a ring, the ring on a nail: the nail at the origin
static func keys(k: Kit) -> void:
	for j in 3:
		var nm := "oldkey%d" % j
		if not k.has_part(nm):
			var p := k.part(nm, 14.0)
			var l: float = [0.13, 0.17, 0.10][j]
			var key: String = ["n.iron2", "n.iron", "n.brz"][j]
			var bow := PackedVector3Array()
			for q in 13:
				var a := TAU * q / 12.0
				bow.append(W(sin(a) * 0.020, -0.012 - 0.022 + cos(a) * 0.022, 0))
			p.tube(key, bow, 0.0036, 5)
			p.tube(key, PackedVector3Array([W(0, -0.055, 0), W(0, -l, 0)]), 0.0046, 6, true)
			p.bx(key, 0.0, -l + 0.004, -0.0022, 0.026 + 0.006 * j, -l + 0.026, 0.0022)
			p.bx(key, 0.0, -l + 0.032, -0.0022, 0.018, -l + 0.044, 0.0022)
	k.tube("n.iron", PackedVector3Array([W(0, 0.0, 0.0), W(0, 0.012, 0.10), W(0, 0.035, 0.105)]), 0.009, 6)
	var ring := PackedVector3Array()
	for q in 33:
		var a := TAU * q / 32.0
		ring.append(W(sin(a) * 0.23, -0.23 + cos(a) * 0.23, 0.07))
	k.tube("n.iron", ring, 0.007, 6)
	for j in 203:
		var h := P.h1(j, 77)
		var a := PI + (h - 0.5) * 2.1 * (1.0 if j % 5 else 1.35)
		var p := W(sin(a) * 0.23, -0.23 + cos(a) * 0.23, 0.07)
		k.put("oldkey%d" % (j % 3), Transform3D(Basis(Vector3.BACK, -sin(a) * -0.35 + (P.h1(j, 5) - 0.5) * 0.5) * Basis(Vector3.RIGHT, (P.h1(j, 6) - 0.5) * 0.7) * Basis(Vector3.UP, P.h1(j, 7) * TAU), p))


## a camel on wheels, two hands high, with one ear and a string
static func toy_camel(k: Kit) -> void:
	k.bx("n.pale", -0.055, 0.045, -0.13, 0.055, 0.062, 0.13, 0.004)
	for sx: float in [-1.0, 1.0]:
		for z: float in [-0.095, 0.095]:
			k.push(k.at(W(sx * 0.066, 0.034, z), PI * 0.5 * sx))      # (each with its painted side out)
			k.lathe_z("l.crimson", W(0, 0, 0), 0.034, 0.014, 14)
			k.lathe_z("n.pale", W(0, 0, 0.008), 0.010, 0.004, 8)
			k.pop()
			k.tube("n.pale", PackedVector3Array([W(sx * 0.026, 0.062, z * 0.80), W(sx * 0.030, 0.115, z * 0.74), W(sx * 0.026, 0.175, z * 0.66)]), PackedFloat32Array([0.009, 0.008, 0.013]), 7)
	k.push(Transform3D(Basis.IDENTITY.scaled(W(0.72, 0.76, 1.5)), W(0, 0.200, 0)))
	k.ball("n.pale", Vector3.ZERO, 0.066, 14)
	k.pop()
	for z: float in [-0.045, 0.045]:
		k.push(Transform3D(Basis.IDENTITY.scaled(W(0.8, 1.35, 0.9)), W(0, 0.250, z)))
		k.ball("n.pale", Vector3.ZERO, 0.032, 10)
		k.pop()
	k.tube("n.pale", PackedVector3Array([W(0, 0.200, 0.085), W(0, 0.190, 0.125), W(0, 0.225, 0.155), W(0, 0.290, 0.160)]), PackedFloat32Array([0.026, 0.021, 0.017, 0.016]), 9)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.25).scaled(W(0.75, 0.8, 1.5)), W(0, 0.302, 0.180)))
	k.ball("n.pale", Vector3.ZERO, 0.022, 10)
	k.pop()
	k.bx("n.pale", 0.010, 0.312, 0.150, 0.016, 0.334, 0.160)
	k.push(k.at(W(0, 0.206, 0)))      # a painted saddle cloth
	k.sheet("c.stripe", [PackedVector3Array([W(-0.052, -0.02, -0.02), W(-0.050, 0.030, -0.02), W(0, 0.053, -0.02), W(0.050, 0.030, -0.02), W(0.052, -0.02, -0.02)]), PackedVector3Array([W(-0.052, -0.02, 0.02), W(-0.050, 0.030, 0.02), W(0, 0.053, 0.02), W(0.050, 0.030, 0.02), W(0.052, -0.02, 0.02)])], false, 1.0, true)
	k.pop()
	k.tube("n.rope", PackedVector3Array([W(0, 0.055, 0.13), W(0.02, 0.01, 0.20), W(0.09, 0.004, 0.26), W(0.16, 0.004, 0.22), W(0.13, 0.004, 0.14)]), 0.0025, 4)


## a pack saddle of the high passes over its rack (part): a felt under it, two bows of wood, a rug
static func saddle(k: Kit, i := 0) -> String:
	var nm := "saddle%d" % i
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for q: Array in [[["n.felt", "c.wool"][i % 2], 0.33, 0.52, 0.0], [["c.rug", "c.khal", "c.stripe"][i % 3], 0.29, 0.44, 0.020]]:
		var rows: Array = []
		for r in 9:
			var z := lerpf(-float(q[1]), float(q[1]), r / 8.0)
			var row := PackedVector3Array()
			for c in 17:
				var v := lerpf(-1.0, 1.0, c / 16.0)
				var a := v * 1.9
				var x := sin(clampf(a, -1.5, 1.5)) * 0.20 + signf(v) * maxf(0.0, absf(a) - 1.5) * 0.05
				var y := cos(clampf(a, -1.5, 1.5)) * 0.18 - maxf(0.0, absf(a) - 1.5) * float(q[2])
				row.append(W(x, y + float(q[3]) + 0.05 * pow(z / 0.3, 2.0), z) + W(signf(v), 0.6, 0) * float(q[3]) * 0.5)
			rows.append(row)
		p.sheet(q[0], rows, false, -1.0, true)
	for z: float in [-0.20, 0.20]:
		var arc := PackedVector3Array()
		for c in 13:
			var a := lerpf(-1.15, 1.15, c / 12.0)
			arc.append(W(sin(a) * 0.25, cos(a) * 0.25 + 0.05 + (0.06 if c == 6 else 0.0), z))
		p.tube("n.lacr" if i % 2 else "n.beam", arc, 0.018, 7, true)
		p.ball("n.brz", W(0, 0.375, z), 0.020, 8)
	for s: float in [-1.0, 1.0]:
		p.tube("n.hide", PackedVector3Array([W(s * 0.24, 0.02, 0.05), W(s * 0.27, -0.22, 0.05), W(s * 0.26, -0.42, 0.05)]), 0.009, 5)
		var st := PackedVector3Array()
		for c in 11:
			var a := TAU * c / 10.0
			st.append(W(s * 0.26 + sin(a) * 0.012, -0.48 + cos(a) * 0.062, 0.05 + sin(a) * 0.055))
		p.tube("n.iron", st, 0.007, 5)
	return nm


# ------------------------------------------------------------------ made in the house
## THE FOUNDER'S ROBE on its pole: eight dyes, one after another, each to its full depth; the black has run down over all of them. 3.4 m across the sleeves;
## the pole's middle at the origin
static func robe8(k: Kit) -> void:
	var hues := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]
	k.tube("n.lac", PackedVector3Array([W(-1.95, 0, 0), W(1.95, 0, 0)]), 0.032, 9, true)
	for s: float in [-1.0, 1.0]:
		k.lathe_z("n.gilt", W(s * 1.97, 0, 0), 0.05, 0.05, 12)
	# the body, in eight gores; its sleeves of the outermost two
	var wide := 1.36
	var tall := 2.18
	for j in 8:
		var rows: Array = []
		for r in 15:
			var t := r / 14.0
			var row := PackedVector3Array()
			for c in 5:
				var u := (j + c / 4.0) / 8.0 - 0.5
				var spread := lerpf(1.0, 1.34, pow(t, 1.4))
				row.append(W(u * wide * spread, -tall * t + 0.03 * absf(u) * t, 0.055 + 0.030 * sin(u * 34.0) * t + 0.030 * cos(u * 6.0)))
			rows.append(row)
		O.cloth(k, "c." + str(hues[j]), rows)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[0.0, 0.46], [0.46, 1.0]]:
			var rows: Array = []
			for r in 9:
				var t := lerpf(q[0], q[1], r / 8.0)
				var row := PackedVector3Array()
				for c in 6:
					var x := lerpf(0.62, 1.72, c / 5.0)
					row.append(W(s * x, -0.02 - (0.66 + 0.14 * (x - 0.62)) * t, 0.050 + 0.016 * sin(x * 21.0 + t * 3.0)))
				rows.append(row)
			O.cloth(k, "c.black" if float(q[0]) < 0.1 else ("c.crimson" if s < 0.0 else "c.white"), rows)
	# the black: down from the shoulders in long tongues, as it ran
	for f: float in [1.0]:
		var rows: Array = []
		for r in 13:
			var t := r / 12.0
			var row := PackedVector3Array()
			for c in 65:
				var u := c / 64.0 - 0.5
				var tongue := 0.46 + 0.26 * absf(sin(u * 8.0 * PI)) + 0.13 * sin(u * 19.0 + 0.6)
				var y := tall * tongue * t
				var tt := y / tall
				var spread := lerpf(1.0, 1.34, pow(tt, 1.4))
				row.append(W(u * wide * spread, -y + 0.03 * absf(u) * tt, 0.063 + 0.030 * sin(u * 34.0) * tt + 0.030 * cos(u * 6.0)))
			rows.append(row)
		O.cloth(k, "c.black", rows)
	# collar, and the sash it was tied with: undyed
	for s: float in [-1.0, 1.0]:
		O.cloth(k, "c.black", [PackedVector3Array([W(s * 0.17, 0.02, 0.10), W(s * 0.09, 0.02, 0.115)]), PackedVector3Array([W(s * 0.12, -0.35, 0.112), W(s * 0.02, -0.38, 0.120)]), PackedVector3Array([W(s * 0.05, -0.80, 0.112), W(s * -0.05, -0.80, 0.118)])])
	k.tube("c.sack", PackedVector3Array([W(-0.70, -0.86, 0.115), W(-0.2, -0.88, 0.135), W(0.1, -0.88, 0.14), W(0.22, -1.10, 0.15), W(0.20, -1.48, 0.13)]), 0.018, 6)


## the first mask: a spade, and two holes in it (part, 0.42 m high, its middle at the origin)
static func spade_mask(k: Kit) -> String:
	var nm := "spademask"
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var rows: Array = []
	for r in 15:
		var t := r / 14.0
		var hw := 0.125 * (1.0 if t < 0.55 else sqrt(maxf(0.0, 1.0 - pow((t - 0.55) / 0.46, 2.0))))
		var row := PackedVector3Array()
		for c in 13:
			var u := c / 12.0 * 2.0 - 1.0
			row.append(W(u * hw, 0.20 - 0.42 * t, 0.045 * (1.0 - u * u * 0.9) - 0.02 * t))
		rows.append(row)
	p.sheet("n.iron2", rows, false, 1.0, true)
	p.tube("n.iron2", PackedVector3Array([W(0, 0.19, 0.035), W(0, 0.30, 0.03)]), PackedFloat32Array([0.026, 0.021]), 10, true)
	p.tube("n.beam", PackedVector3Array([W(0, 0.29, 0.03), W(0.004, 0.36, 0.03)]), 0.017, 8, true)
	for s: float in [-1.0, 1.0]:
		var hole := PackedVector3Array()
		for c in 13:
			var a := TAU * c / 12.0
			hole.append(W(s * 0.050 + sin(a) * 0.020, 0.055 + cos(a) * 0.015 * (1.2 if s > 0.0 else 0.8), 0.044 - 0.004 * absf(sin(a))))
		p.tube("n.iron", hole, 0.0042, 5)
		p.lathe_z("n.tar", W(s * 0.050, 0.055, 0.0405), 0.018, 0.003, 12)
	return nm


## a rosary of twenty-seven caltrops round a cushion's middle
static func caltrop_beads(k: Kit) -> void:
	P.cushion(k, 0.44, 0.08, "c.crimson")
	if not k.has_part("caltropbead"):
		var p := k.part("caltropbead", 0.0)
		for d: Vector3 in [W(0, 1, 0), W(0.943, -0.333, 0), W(-0.471, -0.333, 0.816), W(-0.471, -0.333, -0.816)]:
			p.tube("n.iron", PackedVector3Array([Vector3.ZERO, d * 0.027]), PackedFloat32Array([0.0042, 0.0006]), 5)
	var loop := PackedVector3Array()
	for j in 28:
		var a := TAU * j / 27.0
		var p := W(sin(a) * 0.135 * (1.0 + 0.10 * sin(a * 3.0)), 0.098, cos(a) * 0.105)
		loop.append(p)
		if j < 27:
			k.put("caltropbead", Transform3D(Basis(Vector3.UP, a * 5.0) * Basis(Vector3.RIGHT, a * 3.0), p))
	k.tube("n.ropek", loop, 0.003, 4)


## dung-smoke pots in a row in their rope nets, w metres of them
static func smoke_pots(k: Kit, n := 5, gap := 0.24) -> void:
	if not k.has_part("smokepot"):
		var p := k.part("smokepot", 0.0)
		p.lathe("n.earth", PackedVector2Array([V(0.0, 0.0), V(0.05, 0.0), V(0.092, 0.06), V(0.10, 0.11), V(0.082, 0.165), V(0.044, 0.195), V(0.040, 0.222), V(0.052, 0.232), V(0.052, 0.232), V(0.034, 0.224), V(0.0, 0.214)]), 18)
		p.tube("n.rope", PackedVector3Array([W(0.0, 0.21, 0.0), W(0.008, 0.26, 0.004), W(0.028, 0.285, 0.012)]), 0.005, 5)
		for j in 8:
			var a := TAU * j / 8.0
			p.tube("n.ropek", PackedVector3Array([W(sin(a) * 0.052, 0.004, cos(a) * 0.052), W(sin(a + 0.4) * 0.103, 0.09, cos(a + 0.4) * 0.103), W(sin(a) * 0.086, 0.165, cos(a) * 0.086), W(sin(a + 0.2) * 0.050, 0.205, cos(a + 0.2) * 0.050)]), 0.0032, 4)
	for j in n:
		k.put("smokepot", k.at(W((j - (n - 1) * 0.5) * gap, 0.0, 0.01 * sin(j * 3.0)), j * 1.1))


## AN OPEN BOOK (its spine along z, the reader at +z): two swells of leaves, a cover under them. page: the key of what is written (UV 0..1 a side)
static func open_book(k: Kit, w: float, h: float, left: String, right: String, cover := "n.hide", thick := 0.035) -> void:
	var hw := w * 0.5
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		var under: Array = []
		for r in 2:
			var z := -h * 0.5 if r == 0 else h * 0.5
			var row := PackedVector3Array()
			for c in 13:
				var u := c / 12.0
				var x := lerpf(-hw, 0.0, u) if s < 0.0 else lerpf(0.0, hw, u)
				var q := absf(x) / hw
				row.append(W(x, 0.012 + thick * (0.55 + 0.75 * sin(minf(q * 2.2, PI * 0.5)) * (1.0 - q * 0.45)) * smoothstep(-0.02, 0.10, q), z))
			rows.append(row)
		O.cloth(k, left if s < 0.0 else right, rows)
		# the leaves' edge
		for z: float in [-h * 0.5, h * 0.5]:
			var row: PackedVector3Array = rows[0] if z < 0.0 else rows[1]
			for c in 12:
				k.quad("parch", W(row[c].x, 0.010, z), W(row[c + 1].x, 0.010, z), row[c + 1], row[c], W(0, 0, signf(z)))
		var e: Vector3 = (rows[0] as PackedVector3Array)[0 if s < 0.0 else 12]
		k.quad("parch", W(e.x, 0.010, -h * 0.5), W(e.x, 0.010, h * 0.5), W(e.x, e.y, h * 0.5), W(e.x, e.y, -h * 0.5), W(s, 0, 0))
		assert(under.is_empty())
	k.bx(cover, -hw - 0.012, 0.0, -h * 0.5 - 0.010, hw + 0.012, 0.010, h * 0.5 + 0.010, 0.002)


## a lectern of black lacquer, its desk sloped to whoever stands at +z: the top's middle at y 1.08
static func lectern(k: Kit, w := 0.62, d := 0.46) -> Transform3D:
	k.sb("n.bas", -0.26, 0.0, -0.22, 0.26, 0.08, 0.22, 0.012)
	k.lathe("n.lac", PackedVector2Array([V(0.15, 0.08), V(0.15, 0.12), V(0.06, 0.18), V(0.05, 0.42), V(0.085, 0.50), V(0.05, 0.58), V(0.055, 0.86), V(0.12, 0.96), V(0.14, 1.0), V(0.0, 1.0)]), 16)
	for q: Array in [[0.125, 0.016], [0.50, 0.050]]:
		k.lathe("n.giltb", PackedVector2Array([V(0.05, float(q[0]) - 0.012), V(0.088 if float(q[0]) > 0.2 else 0.152, float(q[0])), V(0.05, float(q[0]) + 0.012)]), 16)
	var t := Transform3D(Basis(Vector3.RIGHT, 0.36), W(0, 1.06, 0.0))
	k.push(t)
	k.bx("n.lac", -w * 0.5, -0.03, -d * 0.5, w * 0.5, 0.0, d * 0.5, 0.008)
	k.bx("n.giltb", -w * 0.5 - 0.004, -0.018, -d * 0.5 - 0.004, w * 0.5 + 0.004, -0.010, d * 0.5 + 0.004)
	k.bx("n.lac", -w * 0.5, 0.0, d * 0.5 - 0.03, w * 0.5, 0.035, d * 0.5, 0.006)
	k.pop()
	k.sol_box(-0.27, 0.0, -0.24, 0.27, 1.12, 0.24)
	return t


## split tallies on their pegs, w by h: the left halves (the right ones are with whoever paid)
static func tallies(k: Kit, w: float, h: float) -> void:
	k.bx("n.tar", -w * 0.5, 0.0, 0.0, w * 0.5, h, 0.03, 0.006, "n")
	if not k.has_part("tally"):
		var p := k.part("tally", 22.0)
		p.bx("n.tar", -0.013, -0.17, 0.0, 0.011, -0.004, 0.010, 0.002)
		p.bx("n.pale", 0.0109, -0.168, 0.001, 0.0125, -0.006, 0.009)
		for y: float in [-0.150, -0.138, -0.126, -0.10]:
			p.bx("n.pale", -0.009, y, 0.0099, 0.011, y + 0.004, 0.0108)
		p.tube("n.ropek", PackedVector3Array([W(0, 0.018, 0.0), W(-0.002, -0.010, 0.006)]), 0.0022, 4)
	var rows := int(h / 0.215)
	var n := int(w / 0.042)
	for r in rows:
		var y := h - 0.05 - 0.215 * r
		k.bx("n.iron", -w * 0.5 + 0.02, y + 0.012, 0.028, w * 0.5 - 0.02, y + 0.018, 0.034)
		for j in n:
			if P.h1(j + r * 90, 14) < 0.10:
				continue
			k.put("tally", Transform3D(Basis(Vector3.BACK, (P.h1(j, r) - 0.5) * 0.16), W(-w * 0.5 + 0.035 + (w - 0.07) * j / (n - 1), y, 0.034 + 0.006 * (j % 2))))


## a turned wheel no higher than a man, black, on two feet: what the forge gives a novice to hang up when he is sworn
static func small_wheel(k: Kit, R := 0.62) -> void:
	k.push(k.at(W(0, R * 1.42 + 0.12, 0)))
	O.wheel(k, R, {"rim": "n.iron", "spoke": "n.iron2", "iron": "n.gilt", "grip": "n.gilt", "beads": false, "seg": 48})
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sb("n.lac", s * R * 0.7 - 0.05, 0.0, -0.20, s * R * 0.7 + 0.05, 0.14, 0.20, 0.012)
		k.bx("n.lac", s * R * 0.7 - 0.035, 0.14, -0.05, s * R * 0.7 + 0.035, R * 0.86, 0.05, 0.008)


# ------------------------------------------------------------------ prayer wheels
## one of the wheels along the way round (a kit of its own: it is what turns), r wide, h high, its foot at the origin
static func mani(r := 0.15, h := 0.52) -> Kit:
	var q := Kit.new()
	q.lathe("n.mantra", PackedVector2Array([V(r, h * 0.12), V(r, h * 0.84)]), 20)
	q.lathe("n.gilt", PackedVector2Array([V(0.0, h * 0.02), V(r * 0.5, h * 0.02), V(r * 0.7, h * 0.06), V(r * 1.08, h * 0.085), V(r * 1.10, h * 0.115), V(r * 1.0, h * 0.135)]), 20)
	q.lathe("n.gilt", PackedVector2Array([V(r * 1.0, h * 0.825), V(r * 1.10, h * 0.845), V(r * 1.08, h * 0.875), V(r * 0.7, h * 0.93), V(r * 0.24, h * 0.96), V(r * 0.24, h * 1.0), V(0.0, h * 1.0)]), 20)
	for j in 3:      # knobs one takes hold of
		var a := TAU * j / 3.0
		q.ball("n.gilt", W(sin(a) * r * 1.13, h * 0.10, cos(a) * r * 1.13), r * 0.10, 6)
	return q


# ------------------------------------------------------------------ the turntable
static func shelf_a(k: Kit) -> void:
	k.push(k.at(W(-3.2, 0, 0), 0.5))
	litter(k)
	k.pop()
	k.push(k.at(W(0.4, 0, 0), 0.1))
	bell(k)
	k.pop()
	k.push(k.at(W(2.6, 0, 0), -0.15))
	plinth(k, 0.8, 0.6, 1.0)
	k.push(k.at(W(0, 1.0, 0)))
	die(k)
	k.pop()
	cage(k, 0.8, 0.6, 1.0, 1.6)
	k.pop()
	k.push(k.at(W(4.4, 0, 0), -0.3))
	plinth(k, 0.7, 0.7, 0.9)
	k.push(k.at(W(0, 0.9, 0)))
	slippers(k)
	k.pop()
	k.pop()


static func shelf_b(k: Kit) -> void:
	k.push(k.at(W(-4.0, 0, 0), 0.2))
	tea_wall(k, 1.6, 1.7)
	k.pop()
	k.push(k.at(W(-2.0, 2.0, 0)))
	camel_bells(k)
	k.pop()
	k.push(k.at(W(-0.5, 1.7, 0)))
	keys(k)
	k.pop()
	k.push(k.at(W(0.6, 0, 0.4), -0.5))
	plinth(k, 0.5, 0.5, 0.9)
	k.push(k.at(W(0, 0.9, 0), 0.6))
	toy_camel(k)
	k.pop()
	k.pop()
	for j in 3:
		k.put(saddle(k, j), k.at(W(2.0 + 0.9 * j, 1.0, 0), 0.7))


static func shelf_c(k: Kit) -> void:
	k.push(k.at(W(-2.6, 2.7, 0)))
	robe8(k)
	k.pop()
	k.put(spade_mask(k), k.at(W(0.1, 1.6, 0), 0.2))
	k.push(k.at(W(0.1, 0.8, 0)))
	caltrop_beads(k)
	k.pop()
	k.push(k.at(W(1.3, 0, 0), -0.1))
	var t := lectern(k)
	k.push(t)
	open_book(k, 0.54, 0.36, "parch", "parch")
	k.pop()
	k.pop()
	k.push(k.at(W(2.8, 0.3, 0), -0.2))
	tallies(k, 1.3, 1.6)
	k.pop()
	k.push(k.at(W(4.4, 0.0, 0), -0.3))
	small_wheel(k)
	k.pop()
	k.push(k.at(W(1.3, 0.0, 0.9)))
	smoke_pots(k)
	k.pop()
