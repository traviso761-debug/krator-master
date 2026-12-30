extends RefCounted
## THE TWO SMALL ROOMS behind the south ends of the kora (bn_z_kora.gd calls them; their notes, chests and loose things stand with the kora's).
## A room's own axes here: its middle on the floor, seven metres each way, 4.6 high; its door in the north wall (z -3.5), one comes in walking towards +z.
##   vault   The Pledges: nine hundred holes, each with somebody's something in it, and one lamp over one book. The Keeper sits behind it, facing the door
##   bench   The Maskmaker: one lamp over one bench, and behind him in the dark, row over row, everybody he has made, looking at whoever comes in

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const R := preload("res://black_ninth/bn_relics.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const KEYS := ["parch", "g.oil", "flame", "l.crimson", "l.saffron", "l.gold", "l.green", "l.turquoise", "l.blue", "l.violet", "l.white", "c.crimson", "c.saffron", "c.gold", "c.green", "c.turquoise", "c.blue", "c.violet", "c.white"]
const HUES := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]
const DAYS := ["sande", "mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde"]
const WARM := Color(1.0, 0.77, 0.50)
const H := 4.6
const HW := 3.5


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## floor, four walls and a boarded ceiling on beams; the door's way out to the kora's own wall is the room's
static func _room(z: Node3D, k: Kit, xf: Transform3D, wall: String, floor_: String) -> void:
	var sq := PackedVector2Array([V(-HW, -HW), V(HW, -HW), V(HW, HW), V(-HW, HW)])
	k.sol_floor(PackedVector2Array([V(-HW - 0.4, -HW - 0.8), V(HW + 0.4, -HW - 0.8), V(HW + 0.4, HW + 0.4), V(-HW - 0.4, HW + 0.4)]), 0.0, 0.5)
	k.flat(floor_, sq, 0.0)
	k.flat(floor_, PackedVector2Array([V(-0.68, -HW - 0.74), V(0.68, -HW - 0.74), V(0.68, -HW), V(-0.68, -HW)]), 0.0)      # (the kora's own floor comes 86 cm in through the wall)
	k.wall(wall, V(-HW, -HW), V(HW, -HW), 0.8, 0.0, H, [{"s": HW, "w": 1.3, "h": 2.4}], {"at": V(0, 0), "revkey": "n.lac"})
	for q: Array in [[V(HW, -HW), V(HW, HW)], [V(HW, HW), V(-HW, HW)], [V(-HW, HW), V(-HW, -HW)]]:
		k.wall(wall, q[0], q[1], 0.5, 0.0, H, [], {"at": V(0, 0)})
	k.flat("n.plank", sq, H, false)
	for j in 5:
		k.bx("n.beam", -HW - 0.02, H - 0.26, -2.8 + 1.4 * j - 0.11, HW + 0.02, H + 0.02, -2.8 + 1.4 * j + 0.11, 0.012, "tew")
	k.push(k.at(W(0, 0, -HW)))
	O.frame(k, 1.3, 2.4, {"hue": "none", "out": 0.14, "hood": false})
	k.pop()
	z.get("cast_only").append([xf * Transform3D(Basis.IDENTITY, W(0, H + 0.4, 0)), Vector3(8.4, 0.3, 8.4)])


# ------------------------------------------------------------------ The Pledges
## what somebody has left in a hole (parts, their foot at the origin, not wider than 0.24 nor higher than 0.19)
static func _pledge(k: Kit, i: int) -> String:
	var kind := i % 11
	var nm := "pledge_%d" % kind if kind in [0, 1, 2, 6, 7, 8, 9, 10] else "pledge_%d_%d" % [kind, i / 11 % 8]
	if k.has_part(nm):
		return nm
	var hue: String = HUES[i / 11 % 8]
	var p := k.part(nm, 16.0)
	match kind:
		0:      # three rolled letters
			for q: Array in [[-0.05, 0.022], [0.0, 0.022], [-0.025, 0.060]]:
				p.tube("parch", PackedVector3Array([W(q[0], q[1], -0.13), W(q[0], q[1], 0.12)]), 0.021, 9, true)
			p.tube("c.crimson", PackedVector3Array([W(-0.078, 0.03, 0.02), W(-0.05, 0.075, 0.02), W(-0.0, 0.075, 0.02), W(0.024, 0.03, 0.02)]), 0.004, 5)
		1:      # a purse, tied
			p.lathe("n.hide", PackedVector2Array([V(0.0, 0.0), V(0.062, 0.004), V(0.078, 0.035), V(0.066, 0.075), V(0.026, 0.103), V(0.018, 0.112), V(0.040, 0.140), V(0.030, 0.142), V(0.0, 0.118)]), 13)
			p.lathe("n.rope", PackedVector2Array([V(0.020, 0.104), V(0.026, 0.109), V(0.020, 0.114)]), 11)
		2:      # a casket with a brass lock
			p.bx("n.lacr", -0.10, 0.0, -0.07, 0.10, 0.075, 0.07, 0.004)
			p.bx("n.lacr", -0.104, 0.078, -0.074, 0.104, 0.108, 0.074, 0.012)
			p.bx("n.giltb", -0.014, 0.052, 0.070, 0.014, 0.090, 0.077, 0.002)
			p.bx("n.giltb", -0.086, 0.002, 0.0702, -0.070, 0.106, 0.0752, 0.0)
			p.bx("n.giltb", 0.070, 0.002, 0.0702, 0.086, 0.106, 0.0752, 0.0)
		3:      # a shawl, folded
			for j in 4:
				p.bx("c." + hue, -0.11 + 0.003 * j, 0.021 * j, -0.10, 0.11 - 0.002 * j, 0.021 * j + 0.0205, 0.10 - 0.004 * j, 0.009)
		4:      # a cup of coloured glaze
			p.lathe("l." + hue, PackedVector2Array([V(0.0, 0.0), V(0.030, 0.0), V(0.028, 0.012), V(0.050, 0.040), V(0.060, 0.085), V(0.056, 0.085), V(0.045, 0.043), V(0.0, 0.018)]), 17)
		5:      # shoes of somebody's child's
			for s: float in [-1.0, 1.0]:
				p.push(p.at(W(s * 0.042, 0.0, -0.08), 0.06 * s))
				P.shoe(p, 3, "c." + hue)
				p.pop()
		6:      # a knife in its sheath
			p.push(Transform3D(Basis(Vector3.UP, 0.7), W(0, 0.016, 0)))
			p.tube("n.hide", PackedVector3Array([W(-0.13, 0, 0), W(-0.02, 0, 0), W(0.03, 0, 0)]), PackedFloat32Array([0.010, 0.017, 0.019]), 8, true)
			p.tube("n.bone", PackedVector3Array([W(0.045, 0, 0), W(0.10, 0.002, 0), W(0.13, 0.005, 0)]), PackedFloat32Array([0.011, 0.013, 0.016]), 9, true)
			p.bx("n.giltb", 0.030, -0.020, -0.024, 0.045, 0.020, 0.024, 0.003)
			p.pop()
		7:      # a string of beads, dropped
			for j in 22:
				var a := TAU * j / 22.0
				p.ball("n.lacr" if j % 7 else "n.giltb", W(cos(a) * 0.070 + 0.012 * sin(a * 3.0), 0.010, sin(a) * 0.055), 0.0105, 6)
		8:      # a hand wheel
			p.tube("n.plank", PackedVector3Array([W(-0.02, 0.0, 0.07), W(0.0, 0.17, -0.02)]), 0.007, 6, true)
			p.push(Transform3D(Basis(Vector3.RIGHT, -0.48), W(-0.007, 0.105, 0.018)))
			p.lathe("n.mantra", PackedVector2Array([V(0.0, 0.0), V(0.034, 0.0), V(0.034, 0.050), V(0.0, 0.066)]), 13)
			p.pop()
		9:      # a doll of felt and a stick
			p.lathe("c.sack", PackedVector2Array([V(0.0, 0.0), V(0.046, 0.002), V(0.030, 0.060), V(0.015, 0.100), V(0.0, 0.108)]), 9)
			p.ball("n.pale", W(0, 0.122, 0), 0.023, 9)
			p.tube("c.fur", PackedVector3Array([W(-0.022, 0.135, 0), W(0, 0.150, -0.004), W(0.022, 0.135, 0)]), 0.008, 5, true)
			p.tube("c.sack", PackedVector3Array([W(-0.06, 0.072, 0.008), W(0, 0.090, 0), W(0.06, 0.066, 0.01)]), 0.008, 5, true)
		10:      # a horse bit and its ring
			for s: float in [-1.0, 1.0]:
				var c := PackedVector3Array()
				for j in 13:
					c.append(W(s * 0.060 + cos(TAU * j / 12.0) * 0.032, 0.006, sin(TAU * j / 12.0) * 0.032))
				p.tube("n.iron", c, 0.0045, 6)
			p.tube("n.iron", PackedVector3Array([W(-0.03, 0.008, 0), W(0, 0.014, 0.004), W(0.03, 0.008, 0)]), 0.006, 6)
	return nm


## a wall of holes w by h, n across and m up, standing on a plinth, its back at z 0; out of ten holes `full` have something in them
static func holes(k: Kit, w: float, h: float, n: int, m: int, y0: float, o := {}) -> int:
	var d: float = o.get("d", 0.36)
	var cw := w / n
	var ch := h / m
	k.sb("n.lac", -w * 0.5, 0.0, 0.0, w * 0.5, y0, d + 0.04, 0.012, "n")
	k.bx("n.giltb", -w * 0.5, y0 - 0.05, d + 0.04, w * 0.5, y0 - 0.032, d + 0.045, 0.0, "nbt")
	k.quad("n.ox", W(-w * 0.5, y0, 0.012), W(w * 0.5, y0, 0.012), W(w * 0.5, y0 + h, 0.012), W(-w * 0.5, y0 + h, 0.012), Vector3.BACK)
	for j in n + 1:
		var x := -w * 0.5 + cw * j
		k.bx("n.lac", x - 0.011, y0, 0.012, x + 0.011, y0 + h, d, 0.0, "nbt")
	for j in m + 1:
		k.bx("n.lac", -w * 0.5, y0 + ch * j - 0.010, 0.013, w * 0.5, y0 + ch * j + 0.010, d + 0.004, 0.0, "nwe")
	k.bx("n.lac", -w * 0.5 - 0.01, y0 + h + 0.010, 0.0, w * 0.5 + 0.01, y0 + h + 0.10, d + 0.06, 0.012, "n")
	k.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, y0 + h, d + 0.02)
	var seed: int = o.get("seed", 0)
	var c := 0
	for r in m:
		for j in n:
			var i := seed + r * n + j
			if P.h1(i, 60) > float(o.get("full", 0.8)):
				continue
			c += 1
			var p := W(-w * 0.5 + cw * (j + 0.5), y0 + ch * r + 0.010, d * 0.55)
			k.put(_pledge(k, int(P.h1(i, 61) * 88.0)), k.at(p + W((P.h1(i, 62) - 0.5) * 0.05, 0, 0), (P.h1(i, 63) - 0.5) * 0.7))
			k.put(P.tag(k), k.at(W(p.x + cw * 0.30, y0 + ch * (r + 1) - 0.012, d + 0.007), 0.12 * (P.h1(i, 64) - 0.5)))
	return c


static func vault(z: Node3D, k: Kit, xf: Transform3D) -> void:
	_room(z, k, xf, "n.wash", "f.boardk")
	# three walls of them, floor to ceiling: twenty by fifteen, three times
	k.push(k.at(W(0, 0, HW), PI))
	var c := holes(k, 7.0, 3.78, 20, 15, 0.34, {"seed": 0})
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * HW, 0, -0.21), -s * PI * 0.5))
		c += holes(k, 6.58, 3.78, 20, 15, 0.34, {"seed": 300 if s < 0.0 else 600})
		k.pop()
	z.set_meta("pledges", c)
	k.flat("c.rug", PackedVector2Array([V(-1.7, -1.5), V(1.7, -1.5), V(1.7, 1.9), V(-1.7, 1.9)]), 0.006)
	# the desk stands across the room; the book on it is turned to whoever sits behind
	k.push(k.at(W(0, 0, 0.55)))
	k.sb("n.lac", -1.05, 0.0, -0.36, 1.05, 0.70, 0.22, 0.010)
	for x: float in [-0.70, 0.0, 0.70]:
		k.bx("n.giltb", x - 0.29, 0.12, -0.366, x + 0.29, 0.135, -0.36, 0.0, "s")
		k.bx("n.giltb", x - 0.29, 0.58, -0.366, x + 0.29, 0.595, -0.36, 0.0, "s")
		k.bx("n.giltb", x - 0.29, 0.135, -0.366, x - 0.275, 0.58, -0.36, 0.0, "s")
		k.bx("n.giltb", x + 0.275, 0.135, -0.366, x + 0.29, 0.58, -0.36, 0.0, "s")
	k.bx("n.lac", -1.16, 0.70, -0.44, 1.16, 0.76, 0.46, 0.014)
	k.bx("n.giltb", -1.164, 0.722, -0.444, 1.164, 0.738, 0.464, 0.0)
	k.sol_box(-1.16, 0.0, -0.44, 1.16, 0.80, 0.46)
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.10), W(0.05, 0.775, 0.02)))
	R.open_book(k, 1.02, 0.66, "leaf.left", "leaf.left2", "n.hide", 0.075)
	k.pop()
	k.lathe_at("n.bas", V(0.74, 0.02), PackedVector2Array([V(0.0, 0.76), V(0.085, 0.76), V(0.090, 0.785), V(0.070, 0.790), V(0.060, 0.775), V(0.0, 0.772)]), 18)
	k.tube("n.plank", PackedVector3Array([W(0.60, 0.768, 0.22), W(0.80, 0.774, 0.18)]), 0.006, 6, true)
	k.tube("c.fur", PackedVector3Array([W(0.80, 0.774, 0.18), W(0.845, 0.772, 0.170)]), PackedFloat32Array([0.008, 0.002]), 6, true)
	k.push(k.at(W(-0.80, 0.76, 0.10), 0.3))      # what has come in since *Tyūsḍē*, and has no number yet
	k.put(_pledge(k, 8), k.at(W(0.02, 0, 0.10), 0.5))
	k.put(_pledge(k, 1), k.at(W(-0.12, 0, -0.12), 0.2))
	k.put(_pledge(k, 10), k.at(W(0.14, 0, -0.16), 1.0))
	for j in 9:
		k.put(P.tag(k), Transform3D(Basis(Vector3.UP, 0.4 * j) * Basis(Vector3.RIGHT, -PI * 0.5), W(-0.24 + 0.012 * j, 0.004 + 0.002 * j, 0.16)))
	k.pop()
	# the lamp: an arm that can be pulled down to the page, with a tally for a counterweight
	var foot := W(1.02, 0.76, 0.30)
	k.lathe_at("n.iron", V(foot.x, foot.z), PackedVector2Array([V(0.07, 0.76), V(0.07, 0.785), V(0.018, 0.80), V(0.016, 1.46), V(0.026, 1.48), V(0.0, 1.50)]), 14)
	k.tube("n.iron", PackedVector3Array([foot + W(0.30, 0.66, 0.09), foot + W(0, 0.72, 0), W(0.02, 1.62, -0.02)]), 0.010, 7, true)
	k.tube("n.iron", PackedVector3Array([W(0.02, 1.62, -0.02), W(0.02, 1.50, -0.02)]), 0.005, 5)
	k.bx("n.bas", foot.x + 0.25, foot.y + 0.42, foot.z + 0.05, foot.x + 0.35, foot.y + 0.64, foot.z + 0.13, 0.008)
	if not k.has_part("pagelamp"):
		var p := k.part("pagelamp", 0.0)
		p.lathe("n.brz", PackedVector2Array([V(0.0, -0.045), V(0.05, -0.040), V(0.085, -0.01), V(0.090, 0.01), V(0.078, 0.01), V(0.05, -0.02), V(0.0, -0.025)]), 20)
		p.lathe("n.brz", PackedVector2Array([V(0.21, 0.08), V(0.05, 0.155), V(0.02, 0.17)]), 22)
		p.lathe("n.giltb", PackedVector2Array([V(0.02, 0.166), V(0.05, 0.151), V(0.21, 0.076)]), 22)
		k.shadeless("pagelamp")
	k.put("pagelamp", k.at(W(0.02, 1.43, -0.02)))
	k.put(O.flame(k, 0.030, 0.075), k.at(W(0.02, 1.43, -0.02)))
	k.pop()
	z.call("omni", xf * W(0.02, 1.62, 0.53), WARM, 1.65, 8.5, {"shadow": true, "cube": true, "att": 1.15, "fog": 0.35, "spec": 0.10, "bias": 0.03, "gi": 1.95, "name": "Page"})
	z.call("omni", xf * W(0.0, 0.90, -0.85), WARM, 0.45, 3.6, {"shadow": false, "att": 1.1, "fog": 0.08, "spec": 0.05, "nogi": true, "name": "DeskFill"})
	k.put(P.stool(k), k.at(W(0, 0, 1.45)))
	# a ladder on a rail, left where the last pledge went up
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.20), W(2.45, 0.0, 1.5)))
	for s: float in [-1.0, 1.0]:
		k.bx("n.pale", s * 0.22 - 0.02, 0.05, -0.03, s * 0.22 + 0.02, 3.75, 0.03, 0.004)
		k.lathe_z("n.iron", W(s * 0.22, 0.05, -0.02), 0.05, 0.04, 14, true)
	for j in 12:
		k.bx("n.pale", -0.21, 0.32 + 0.29 * j, -0.022, 0.21, 0.345 + 0.29 * j, 0.022, 0.003, "ew")
	k.pop()
	k.tube("n.iron", PackedVector3Array([W(3.08, 3.80, -3.3), W(3.08, 3.80, 3.0)]), 0.016, 8, true)
	k.sol_box(2.35, 0.0, 1.2, 3.1, 2.2, 1.8)
	# THE WEEK, on the wall one has at one's back: seven little boards, and on hooks under each what goes out and who comes in
	k.push(k.at(W(-2.12, 0, -HW)))
	k.bx("n.lac", -0.98, 1.02, 0.0, 0.98, 2.30, 0.03, 0.006, "n")
	k.bx("n.giltb", -0.95, 2.255, 0.03, 0.95, 2.268, 0.034, 0.0, "n")
	k.bx("n.giltb", -0.95, 1.052, 0.03, 0.95, 1.065, 0.034, 0.0, "n")
	for j in 7:
		var x := -0.78 + 0.26 * j
		k.bx("n.pale" if j != 2 else "l.crimson", x - 0.115, 1.98, 0.03, x + 0.115, 2.20, 0.042, 0.003, "n")
		k.panel("sign.%s.%s.22.16" % [DAYS[j], "wood"], W(x - 0.10, 2.01, 0.0435), W(x + 0.10, 2.01, 0.0435), W(x + 0.10, 2.17, 0.0435), W(x - 0.10, 2.17, 0.0435), Vector3.BACK)
		for r in 3:
			k.tube("n.iron", PackedVector3Array([W(x, 1.86 - 0.28 * r, 0.03), W(x, 1.855 - 0.28 * r, 0.05), W(x, 1.87 - 0.28 * r, 0.058)]), 0.003, 5)
			var w: String = [["r", "", ""], ["", "m", ""], ["r", "", "k"], ["r", "", ""], ["", "", "k"], ["", "m", "m"], ["", "p", ""]][j][r]
			if w != "":
				k.put(_token(k, w), k.at(W(x, 1.855 - 0.28 * r, 0.056)))
	k.pop()


## what hangs on the board of the week: a horse (a raid), a mule (somebody who buys), a mask (somebody who is not here), a wheel (scouts as pilgrims)
static func _token(k: Kit, what: String) -> String:
	var nm := "token_" + what
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 14.0)
	p.tube("n.rope", PackedVector3Array([W(0, 0.012, 0), W(0, -0.03, 0.004)]), 0.0016, 4)
	match what:
		"r", "m":      # legs, body, neck, head, ears (the mule's are longer, and it has a load)
			var key := "n.lac" if what == "r" else "n.plank"
			O.slab(p, key, PackedVector2Array([V(-0.050, -0.150), V(-0.034, -0.150), V(-0.030, -0.100), V(0.022, -0.100), V(0.026, -0.150), V(0.042, -0.150), V(0.044, -0.085), V(0.052, -0.040), V(0.078, -0.044), V(0.084, -0.028), V(0.058, -0.012), V(0.052, 0.004 if what == "r" else 0.018), V(0.043, -0.012), V(0.022, -0.052), V(-0.040, -0.052), V(-0.054, -0.062), V(-0.062, -0.115), V(-0.056, -0.118), V(-0.050, -0.090)]), 0.0, 0.012)
			if what == "m":
				p.bx("c.sack", -0.032, -0.066, -0.010, 0.014, -0.030, 0.022, 0.006)
		"k":
			p.lathe_z("n.pale", W(0, -0.085, 0.0), 0.046, 0.010, 18)
			for s: float in [-1.0, 1.0]:
				p.bx("n.lac", s * 0.018 - 0.009, -0.080, 0.010, s * 0.018 + 0.009, -0.073, 0.0115, 0.0, "n")
		"p":
			var c := PackedVector3Array()
			for j in 19:
				c.append(W(cos(TAU * j / 18.0) * 0.045, -0.085 + sin(TAU * j / 18.0) * 0.045, 0.006))
			p.tube("n.lac", c, 0.005, 6)
			for j in 4:
				var a := PI * j / 4.0
				p.tube("n.lac", PackedVector3Array([W(cos(a) * 0.043, -0.085 + sin(a) * 0.043, 0.006), W(-cos(a) * 0.043, -0.085 - sin(a) * 0.043, 0.006)]), 0.003, 5)
	return nm


# ------------------------------------------------------------------ The Maskmaker
static func bench(z: Node3D, k: Kit, xf: Transform3D) -> void:
	var m: RefCounted = z.get("mats")
	var host: Node = z.get("host")
	_room(z, k, xf, "n.chalk", "f.board")
	_dado(k)
	k.push(k.at(W(-HW, 0, 0), PI * 0.5))      # (the wall on his left hand)
	_wipes(k, -3.30, -0.05, 0.90, 2.45, 7)
	k.pop()
	# the bench: a slab of poplar as thick as a hand, forty years of knife-marks and lacquer
	k.push(k.at(W(0, 0, 0.75)))
	k.bx("n.pale", -1.5, 0.72, -0.40, 1.5, 0.82, 0.44, 0.012)
	for x: float in [-1.28, 1.28]:
		for d: float in [-0.28, 0.32]:
			k.bx("n.beam", x - 0.06, 0.0, d - 0.06, x + 0.06, 0.72, d + 0.06, 0.008, "bt")
		k.bx("n.beam", x - 0.045, 0.16, -0.22, x + 0.045, 0.25, 0.26, 0.006, "ns")
	k.bx("n.beam", -1.24, 0.17, -0.02, 1.24, 0.24, 0.06, 0.006, "ew")
	k.sol_box(-1.5, 0.0, -0.40, 1.5, 0.85, 0.44)
	# the same face four times, from the block to the lacquer, left to right as he works
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -PI * 0.5), W(1.12, 0.82, 0.04)))      # the block, with the first cuts in it
	O.slab(k, "n.pale", PackedVector2Array([V(-0.11, -0.17), V(0.11, -0.17), V(0.13, -0.05), V(0.13, 0.10), V(0.08, 0.17), V(-0.08, 0.17), V(-0.13, 0.10), V(-0.13, -0.05)]), 0.0, 0.10)
	for q: Array in [[-0.05, 0.03, 0.055], [0.05, 0.03, 0.055], [0.0, -0.08, 0.075]]:
		k.bx("n.beam", float(q[0]) - float(q[2]) * 0.5, float(q[1]) - 0.008, 0.099, float(q[0]) + float(q[2]) * 0.5, float(q[1]) + 0.008, 0.1025, 0.0, "n")
	k.pop()
	_blank(k, "s.pale", 1.25, Transform3D(Basis(Vector3.UP, PI + 0.3) * Basis(Vector3.RIGHT, -1.15), W(0.62, 0.87, 0.10)))
	_blank(k, "s.porc", 1.25, Transform3D(Basis(Vector3.UP, PI - 0.2) * Basis(Vector3.RIGHT, -1.05), W(0.22, 0.87, 0.06)))
	k.put(Masks.mask(k, m, "master", 0.17, {"lod": 2}), Transform3D(Basis(Vector3.UP, PI + 0.05) * Basis(Vector3.RIGHT, -0.62), W(-0.42, 1.05, 0.10)))      # finished, on its stand, and being looked at
	k.lathe_at("n.beam", V(-0.42, 0.13), PackedVector2Array([V(0.085, 0.82), V(0.085, 0.84), V(0.018, 0.86), V(0.016, 1.05)]), 12)
	# eyes, in a tray with a hole for each
	k.push(k.at(W(-0.98, 0.82, 0.14), 0.12))
	k.bx("n.lacr", -0.20, 0.0, -0.13, 0.20, 0.022, 0.13, 0.004)
	for j in 24:
		var p := W(-0.165 + 0.066 * (j % 6), 0.028, -0.095 + 0.063 * (j / 6))
		if j in [9, 16]:
			k.bx("n.tar", p.x - 0.013, 0.0205, p.z - 0.013, p.x + 0.013, 0.0226, p.z + 0.013, 0.0, "b")
			continue
		k.put(_eye(k, j % 3), k.at(p, 2.6 + 0.9 * P.h1(j, 70)))
	k.pop()
	for j in 7:      # knives, a row of them, the smallest a needle
		k.push(Transform3D(Basis(Vector3.UP, 0.05 * j - 0.1), W(-0.12 + 0.052 * j, 0.826, -0.24)))
		k.tube("n.plank", PackedVector3Array([W(0, 0, -0.10), W(0, 0, 0.0)]), 0.0075 - 0.0006 * j, 6, true)
		k.bx("n.iron", -0.006 + 0.0006 * j, -0.0012, 0.0, 0.006 - 0.0006 * j, 0.0012, 0.07, 0.0)
		k.pop()
	for j in 26:      # chips
		var a := P.h1(j, 71) * TAU
		k.push(Transform3D(Basis(Vector3(cos(a), 0.4, sin(a)).normalized(), 1.2 * P.h1(j, 72)), W(0.9 * (P.h1(j, 73) - 0.35) * 1.5, 0.827, 0.36 * (P.h1(j, 74) - 0.5))))
		k.bx("n.pale", -0.016, -0.001, -0.006, 0.016, 0.001, 0.006, 0.0)
		k.pop()
	k.put(O.butter(k), k.at(W(0.92, 0.82, 0.30)))
	k.pop()
	for j in 60:      # and on the floor round his feet
		var a := P.h1(j, 75) * TAU
		var q := 0.25 + 1.0 * sqrt(P.h1(j, 76))
		k.push(Transform3D(Basis(Vector3.UP, a * 3.0) * Basis(Vector3.RIGHT, 0.4 * P.h1(j, 77)), W(cos(a) * q * 1.4, 0.006, 1.55 + sin(a) * q)))
		k.bx("n.pale", -0.02, -0.001, -0.007, 0.02, 0.001, 0.007, 0.0)
		k.pop()
	_shavings(k, W(-0.1, 0, 1.55), 1.9, 96, 0)      # he sweeps on the ninth day
	_shavings(k, W(0.35, 0, -0.35), 1.7, 34, 200)
	k.put(P.stool(k), k.at(W(-0.1, 0, 1.75)))
	# the lamp hangs from the beam on a hook he can move
	var lamp := P.hanglamp(k, 0.20, 2.65)
	k.shadeless(lamp)
	k.put(lamp, k.at(W(-0.1, 1.86, 0.62)))
	var over: Light3D = z.call("omni", xf * W(-0.1, 1.80, 0.62), WARM, 3.4, 8.5, {"shadow": true, "cube": true, "att": 1.0, "fog": 0.35, "spec": 0.12, "bias": 0.03, "size": 0.09, "name": "Bench"})
	over.shadow_opacity = 0.80      # (four pale walls throw back more than the engine's coarse bounce brings under a table)
	# the wall behind him
	k.push(k.at(W(0, 0, HW), PI))
	for r in 4:
		k.bx("n.beam", -3.3, 1.16 + 0.80 * r, 0.0, 3.3, 1.22 + 0.80 * r, 0.03, 0.004, "n")
	var i := 0
	for r in 4:
		for j in 11:
			var x := -3.05 + 0.61 * j + (0.0 if r % 2 == 0 else 0.16)
			var y := 1.10 + 0.80 * r
			i += 1
			if x > 3.2 or (r == 1 and j == 6):
				continue
			var tip := Transform3D(Basis(Vector3.UP, (P.h1(i, 78) - 0.5) * 0.3) * Basis(Vector3.RIGHT, 0.10), W(x, y + 0.02, 0.10))
			var q := P.h1(i, 79)
			if (r * 11 + j) % 5 == 2:
				var name: String = (Masks.NINE as Array)[(r * 3 + j) % 8]
				k.put(Masks.mask(k, m, name, 0.215, {"lod": 2}), tip * Transform3D(Basis.IDENTITY, W(0, 0, 0.06)))
			else:
				_blank(k, ["s.pale", "s.porc", "s.lacq", "s.oxl", "s.porc"][int(q * 5.0)], 1.45 + 0.35 * P.h1(i, 80), tip)      # (as large as a face is)
	k.pop()
	# the east wall: eight pots of colour and one of black; hair, in hanks; horns, in a basket
	k.push(k.at(W(HW, 0, 0.2), -PI * 0.5))
	for y: float in [1.05, 1.55]:
		k.bx("n.plank", -2.2, y - 0.035, 0.0, 2.2, y, 0.30, 0.005, "n")
		for x: float in [-1.9, 0.0, 1.9]:
			k.bx("n.beam", x - 0.03, y - 0.22, 0.0, x + 0.03, y - 0.035, 0.04, 0.0, "n")
			k.bx("n.beam", x - 0.025, y - 0.075, 0.04, x + 0.025, y - 0.035, 0.26, 0.0, "n")
	for j in 9:
		var hue: String = (HUES + ["black"])[j]
		k.push(k.at(W(-1.75 + 0.43 * j, 1.05, 0.15)))
		k.lathe("n.brz" if j < 8 else "n.iron", PackedVector2Array([V(0.0, 0.0), V(0.085, 0.0), V(0.11, 0.05), V(0.11, 0.14), V(0.088, 0.17), V(0.096, 0.185), V(0.084, 0.185), V(0.074, 0.168)]), 17)
		k.lathe("l." + hue if j < 8 else "n.lac", PackedVector2Array([V(0.0762, 0.160), V(0.0, 0.160)]), 17)
		k.sheet("l." + hue if j < 8 else "n.lac", _run(j), false, 1.0, true)
		k.tube("n.plank", PackedVector3Array([W(0.0, 0.15, 0.0), W(0.05, 0.30, 0.02 * (j % 3 - 1))]), 0.007, 6, true)
		k.pop()
	for j in 13:
		k.put(_hank(k, j % 4), k.at(W(-2.05 + 0.33 * j, 2.42, 0.06), 0.0))
	k.tube("n.beam", PackedVector3Array([W(-2.25, 2.44, 0.06), W(2.25, 2.44, 0.06)]), 0.02, 8, true)
	for j in 6:
		_blank(k, ["s.porc", "s.pale"][j % 2], 1.6, Transform3D(Basis(Vector3.UP, 0.2 * (P.h1(j, 81) - 0.5)) * Basis(Vector3.RIGHT, -0.08), W(-1.7 + 0.66 * j, 1.719, 0.028)))
	k.pop()
	# horns in a basket, tusks in another
	for q: Array in [[W(2.75, 0, -1.25), 0], [W(2.80, 0, -0.45), 1]]:
		k.push(k.at(q[0], 0.4 * float(q[1])))
		var out: Array = []
		for r in 5:
			var row := PackedVector3Array()
			for c in 19:
				var a := TAU * c / 18.0
				row.append(W(cos(a) * (0.21 + 0.018 * r), 0.075 * r + 0.004, sin(a) * (0.21 + 0.018 * r)))
			out.append(row)
		k.sheet("n.straw", out, true, -1.0, true)
		k.lathe("n.straw", PackedVector2Array([V(0.275, 0.295), V(0.295, 0.31), V(0.275, 0.325), V(0.265, 0.31), V(0.275, 0.295)]), 18)
		k.sol_cyl(W(0, 0, 0), 0.28, 0.4)
		for j in 11:
			var a := j * 2.39996
			var rr := 0.04 + 0.13 * sqrt(P.h1(j, 82))
			var L := 0.50 if int(q[1]) == 0 else 0.26
			var b := W(cos(a) * rr, 0.10, sin(a) * rr)
			Masks.horn(k, "s.horn" if int(q[1]) == 0 else "n.tooth", [b, b + W(cos(a) * 0.05, L * 0.45, sin(a) * 0.05), b + W(cos(a) * 0.16, L * 0.80, sin(a) * 0.16), b + W(cos(a) * 0.17, L, sin(a) * 0.17)], 0.034 if int(q[1]) == 0 else 0.018, 0.004)
		k.pop()
	# the west wall: a black glass in which one sees somebody, and before it on a stand the one that is for trying on
	k.push(k.at(W(-HW, 0, -0.9), PI * 0.5))
	var oval := PackedVector2Array()
	var frame := PackedVector2Array()
	for j in 40:
		var a := TAU * j / 40.0
		oval.append(V(cos(a) * 0.40, sin(a) * 0.58))
		frame.append(V(cos(a) * 0.47, sin(a) * 0.65))
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.06), W(0, 1.62, 0.06)))
	O.slab(k, "n.lac", frame, -0.02, 0.02)
	O.slab(k, "obs", oval, 0.02, 0.026)
	var line := PackedVector3Array()
	for j in 41:
		line.append(W(cos(TAU * j / 40.0) * 0.41, sin(TAU * j / 40.0) * 0.59, 0.024))
	k.tube("n.giltb", line, 0.012, 7)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * 0.66, 1.30, 0.0)))
		k.tube("n.iron", PackedVector3Array([W(0, 0, 0), W(0, -0.03, 0.12), W(0, 0.03, 0.17)]), 0.009, 6)
		k.pop()
		O.light_butter(k, W(s * 0.66, 1.33, 0.17))
	k.pop()
	z.call("omni", xf * W(-HW + 0.42, 1.52, -0.9), WARM, 0.7, 3.4, {"fog": 0.3, "spec": 0.15})
	k.push(k.at(W(-2.55, 0, -0.9), PI * 0.5))
	k.lathe("n.beam", PackedVector2Array([V(0.17, 0.0), V(0.17, 0.03), V(0.03, 0.06), V(0.022, 1.02), V(0.05, 1.05), V(0.0, 1.07)]), 14)
	k.sol_cyl(W(0, 0, 0), 0.16, 1.1)
	k.pop()
	var worn := Kit.new()
	worn.put(Masks.mask(worn, m, "abbot", 0.135, {"lod": 1}), worn.at(Vector3.ZERO))
	var at := xf * Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.25) * Basis(Vector3.RIGHT, -0.12), W(-2.55, 1.24, -0.9))
	var node: Node3D = z.call("mover", "Trying", worn, at)
	z.call("use", at.origin, "Try it on", func(_c: Dictionary) -> bool:
		host.call("wear_mask", true, "plain")
		host.call("set_flag", "face.worn")
		host.call("toast", "It has been worn before", "It smells of lacquer, and of somebody else's breath. One sees about half. What one sees of that is very sharp.\n\nIn the black glass stands a person who knows the way about.", 9.0)
		return true, {"reach": 2.0, "name": "A plain black mask", "sub": "It has nobody's number", "until": func() -> bool: return bool(host.call("has", "mask")), "box": [at.origin.x - 0.2, at.origin.y - 0.24, at.origin.z - 0.2, at.origin.x + 0.2, at.origin.y + 0.24, at.origin.z + 0.2]})
	z.call("use", at.origin + W(0, -0.10, 0), "Hang the mask back", func(_c: Dictionary) -> bool:
		host.call("wear_mask", false)
		host.call("toast", "It is a face again", "The room is larger than it was. You had got used to it quicker than you would have thought.", 6.0)
		return true, {"reach": 2.0, "name": "An empty stand", "sub": "", "until": func() -> bool: return str(host.call("flag", "mask.whose", "")) != "plain"})
	z.call("tick", func(_dt: float) -> void:
		var there := str(host.call("flag", "mask.whose", "")) != "plain"
		if node.visible != there:
			node.visible = there)


## a run of lacquer down the side of its pot
static func _run(j: int) -> Array:
	var a := 0.9 + 0.5 * sin(j * 2.1)
	var out: Array = []
	for r in 7:
		var t := r / 6.0
		var y := 0.186 - t * (0.08 + 0.05 * P.h1(j, 83))
		var rad := 0.0975 if t < 0.1 else (0.0900 if t < 0.2 else 0.112)
		var row := PackedVector3Array()
		for c in 4:
			var b := a + (c / 3.0 - 0.5) * lerpf(0.9, 0.22, t)
			row.append(W(cos(b) * rad, y, sin(b) * rad))
		out.append(row)
	return out


## boards round the foot of his room, as high as a bench
static func _dado(k: Kit) -> void:
	const T := 0.76
	for q: Array in [[W(0, 0, HW), PI, -HW, HW], [W(HW, 0, 0), -PI * 0.5, -HW, HW], [W(-HW, 0, 0), PI * 0.5, -HW, HW], [W(0, 0, -HW), 0.0, -HW, -0.80], [W(0, 0, -HW), 0.0, 0.80, HW]]:
		k.push(k.at(q[0], q[1]))
		var n := maxi(1, roundi((float(q[3]) - float(q[2])) / 0.29))
		var w := (float(q[3]) - float(q[2])) / n
		k.quad("n.lac", W(q[2], 0.0, 0.004), W(q[3], 0.0, 0.004), W(q[3], T, 0.004), W(q[2], T, 0.004), Vector3.BACK)
		for j in n:
			var x := float(q[2]) + w * j
			k.bx("n.tar", x + 0.003, 0.0, 0.004, x + w - 0.003, T, 0.024 + 0.003 * P.h1(j, 86), 0.004, "nb")
		k.bx("n.beam", q[2], T, 0.0, q[3], T + 0.05, 0.05, 0.008, "n")
		k.pop()


## WHERE HE WIPES HIS BRUSHES: strokes on the wall's face (z 0), each with a place of its own, thickest at the height of a hand; and every seventh is black
static func _wipes(k: Kit, x0: float, x1: float, y0: float, y1: float, seed: int) -> void:
	var nx := int((x1 - x0) / 0.165)
	var ny := int((y1 - y0) / 0.31)
	for j in nx:
		for r in ny:
			var i := seed * 1009 + j * 37 + r * 613
			var u := (j + 0.5) / nx - 0.42
			var v := (r + 0.5) / ny - 0.40
			if P.h1(i, 90) > 1.12 - 2.6 * u * u - 2.2 * v * v:
				continue
			var key: String = "n.lac" if P.h1(i, 92) < 0.15 else "l." + str(HUES[(j / 2 + r * 3 + int(P.h1(i, 91) * 2.4)) % 8])
			var c := W(x0 + (j + 0.5 + 0.22 * (P.h1(i, 93) - 0.5)) * 0.165, y0 + (r + 0.5 + 0.16 * (P.h1(i, 94) - 0.5)) * 0.31, 0.002)
			var tilt := 0.30 * (P.h1(i, 95) - 0.5) + 0.16
			var d := W(sin(tilt), -cos(tilt), 0)
			var s := W(cos(tilt), sin(tilt), 0)
			var L := lerpf(0.13, 0.25, P.h1(i, 96))
			var w := lerpf(0.040, 0.082, P.h1(i, 97))
			for h in 5:      # five locks of hair to the brush, and each runs dry at a place of its own
				var l1 := L * lerpf(0.55, 1.0, P.h1(i * 5 + h, 98))
				var hw := w * 0.1 * lerpf(0.72, 1.06, P.h1(i * 5 + h, 99))
				var a := PackedVector3Array()
				var b := PackedVector3Array()
				for g in 6:
					var t := g / 5.0
					var p := c + d * (t * l1 - L * 0.5 + 0.012 * P.h1(i * 5 + h, 100)) + s * ((h - 2) * w * 0.2 + 0.010 * sin(t * 2.6 + i))
					var ww := hw * (1.0 - 0.85 * smoothstep(0.55, 1.0, t)) * (0.55 + 0.45 * smoothstep(0.0, 0.08, t))
					a.append(p - s * ww)
					b.append(p + s * ww)
				k.strip(key, a, b, Vector3.BACK)


## a face that is nobody's yet, in the stuff it is being made of
static func _blank(k: Kit, key: String, size: float, xf: Transform3D) -> void:
	k.put(S.part(k, "face", {"skin": key}, 22.0, "_" + key.replace(".", "")), xf * S.at(Vector3.ZERO, 0.0, size))


static func _eye(k: Kit, kind: int) -> String:
	var nm := "eye_%d" % kind
	if not k.has_part(nm):
		var p := k.part(nm, 12.0)
		p.ball("n.tooth", W(0, 0, 0), 0.0165, 12)
		p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 + 0.5), W(0, 0, 0)))
		p.lathe_z(["l.gold", "l.crimson", "l.blue"][kind], W(0, 0, 0.0140), 0.0090, 0.0020, 12)
		p.lathe_z("n.tar", W(0, 0, 0.0155), 0.0042, 0.0013, 10)
		p.pop()
	return nm


static func _hank(k: Kit, kind: int) -> String:
	var nm := "hank_%d" % kind
	if not k.has_part(nm):
		var p := k.part(nm, 22.0)
		var key: String = ["c.fur", "c.white", "c.crimson", "c.fur"][kind]
		var L: float = [0.62, 0.50, 0.70, 0.44][kind]
		for j in 9:
			var a := (j / 8.0 - 0.5)
			var pts := PackedVector3Array()
			for r in 7:
				var t := r / 6.0
				pts.append(W(a * (0.03 + 0.12 * sin(t * 2.4)) + 0.008 * sin(t * 9.0 + j), -t * L * (0.9 + 0.1 * P.h1(j, 84)), 0.014 * sin(j * 2.0) * t + 0.01))
			p.tube(key, pts, PackedFloat32Array([0.008, 0.012, 0.014, 0.014, 0.012, 0.008, 0.002]), 5)
		p.lathe("n.rope", PackedVector2Array([V(0.026, -0.055), V(0.032, -0.045), V(0.026, -0.035)]), 9)
	return nm


## what a plane and a crooked knife leave on a floor: curls of pale wood, thick about a place and thin at its edge, some of them long ones
static func _shavings(k: Kit, mid: Vector3, r: float, n: int, seed: int) -> void:
	for kind in 3:
		var nm := "shaving%d" % kind
		if k.has_part(nm):
			continue
		var q := k.part(nm, 16.0)
		var rows: Array = []
		var turns: float = [1.4, 2.3, 0.8][kind]
		for j in 15:
			var t := j / 14.0
			var a := t * turns * TAU
			var rad := lerpf(0.017, 0.007 + 0.004 * kind, t)
			var x := (t - 0.5) * (0.030 + 0.022 * kind)      # (it runs out sideways as it curls)
			var c := Vector3(x, 0.017 - rad * cos(a), rad * sin(a))
			rows.append(PackedVector3Array([c + Vector3(-0.0085, 0, 0), c + Vector3(0.0085, 0, 0)]))
		q.sheet("n.pale", rows, false, 1.0, true)
	for j in n:
		var a := P.h1(j + seed, 901) * TAU
		var q := r * pow(P.h1(j + seed, 902), 0.75)
		var at := mid + Vector3(cos(a) * q, 0.004, sin(a) * q * 0.8)
		k.put("shaving%d" % ((j * 7 + seed) % 3), Transform3D(Basis(Vector3.UP, P.h1(j + seed, 903) * TAU) * Basis(Vector3.BACK, 0.5 * (P.h1(j + seed, 904) - 0.5)).scaled(Vector3.ONE * (0.8 + 0.9 * P.h1(j + seed, 905))), at))
