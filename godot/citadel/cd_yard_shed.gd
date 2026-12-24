extends RefCounted
## THE YARD'S EAST AND WEST: what was, and what will be (2026-12-24). East an arcade of ten bays under low brick vaults, where the wonders of last year's feasts are
## kept because nobody can bring themselves to burn them: the river Alph, forty metres of blue cloth on hoops, goes through all of it and looks out at whoever comes
## in. West four open workshops where next year's are begun. One light: a hole in every vault, and a slant of dust under it.
## Axes: the yard's (cd_z_yard.gd). Also here: what is carried through the yard (sacks, baskets, buckets, carts).
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const SnFace := preload("res://sanctum/sn_face.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const X0 := 14.5                         # the front piers, the middle row, the back wall
const X1 := 22.4
const X2 := 30.3
const BACK := 29.2                       # where the back wall cuts them off: the towers of the citadel's own wall stand behind it
const Z0 := -12.0
const BAY := 5.8
const R := 5.2                           # the vaults are pieces of one ball
const CY := 2.66
const SHOPS := {"lean": 0.03, "foot": [["poly", 1.0, 0.10]], "body": "ad.#d9a06a", "frieze": {"key": "pt.ma", "h": 0.6, "line": "cu.bk", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func mid(j: int) -> float:
	return Z0 + BAY * (j + 0.5)


static func build(z: Node3D) -> void:
	_vaults(z, z.k)
	_river(z, z.k)
	_kept(z, z.k)
	_shops(z, z.k)


# ------------------------------------------------------------------ what is carried
## 0 full and tied, 1 slumped, 2 open and full of grain, 3 two on top of each other
static func sack(k: Cd, j: int) -> String:
	var nm := "sack_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var bag := func(key: String, h: float, r: float, tied: bool, squash: float) -> void:
		var rows: Array = []
		var prof := [[0.80, 0.0], [0.98, 0.07], [1.04, 0.28], [1.0, 0.52], [0.90, 0.72], [0.62, 0.88], [0.30, 0.95], [0.20, 0.985], [0.34, 1.05], [0.40, 1.10]] if tied else [[0.80, 0.0], [0.98, 0.07], [1.05, 0.30], [1.04, 0.56], [1.0, 0.80], [1.06, 0.90], [1.12, 0.93], [1.10, 0.98], [0.98, 0.97], [0.94, 0.86]]
		for q: Array in prof:
			var row := PackedVector3Array()
			for i in 15:
				var a := TAU * i / 14.0
				var w: float = float(q[0]) * r * (1.0 + 0.07 * sin(a * 2.0 + h * 9.0) + 0.035 * sin(a * 5.0 + float(q[1]) * 6.0))
				row.append(Vector3(cos(a) * w * squash, float(q[1]) * h, sin(a) * w))
			rows.append(row)
		p.sheet(key, rows, true, -1.0)
	match j:
		0:
			bag.call("bu.#c9a46a", 0.74, 0.27, true, 1.0)
			p.lathe("rope", PackedVector2Array([v2(0.05, 0.700), v2(0.075, 0.715), v2(0.075, 0.735), v2(0.05, 0.75)]), 10)
		1:
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) , Vector3(0, 0.20, -0.36)))
			bag.call("bu.#b98d5a", 0.80, 0.25, true, 1.12)
			p.pop()
		2:
			bag.call("bu.#c9a46a", 0.62, 0.28, false, 1.0)
			p.lathe("sd.#d9a531", PackedVector2Array([v2(0.275, 0.55), v2(0.16, 0.63), v2(0.0, 0.67)]), 14)
		_:
			for q: Array in [[0.0, 0.17, 0.0, 0.0], [0.05, 0.50, 0.03, 0.5], [0.56, 0.17, 0.05, -0.2]]:
				p.push(Transform3D(Basis(Vector3.UP, q[3]) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], q[1], float(q[2]) - 0.36)))
				bag.call("bu.#a97e50" if float(q[1]) > 0.3 else "bu.#c9a46a", 0.80, 0.22, true, 1.25)
				p.pop()
	return nm


## a basket, heaped (what: a food of cd_mats, or a stuff's own key)
static func basket(k: Cd, what: String, r := 0.25) -> String:
	var nm := "basket_%s_%d" % [what.replace(".", "_").replace("#", ""), int(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var h := r * 0.95
	p.lathe("reedm", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.72, 0.0), v2(r * 0.86, h * 0.4), v2(r * 0.97, h * 0.9), v2(r * 1.03, h), v2(r * 0.95, h), v2(r * 0.88, h * 0.72)]), 18)
	p.tube("straw", Cd.up3(Cd.ring(18, r * 1.0, Vector2.ZERO), h) , 0.014, 5)
	var key := what if what.contains(".") else "food." + what
	p.lathe(key, PackedVector2Array([v2(r * 0.93, h * 0.86), v2(r * 0.66, h * 1.16), v2(r * 0.30, h * 1.34), v2(0.0, h * 1.38)]), 14)
	if not what.contains("."):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(nm)
		for i in 16:
			var a := TAU * i * 0.382
			var d := sqrt((i + 0.5) / 16.0) * r * 0.82
			p.ball(key, Vector3(cos(a) * d, h * (1.40 - 0.52 * pow(d / r, 2.0)), sin(a) * d), r * rng.randf_range(0.15, 0.20), 8, rng.randf_range(0.8, 1.0))
	for s: float in [-1.0, 1.0]:
		p.tube("straw", PackedVector3Array([Vector3(s * r * 0.96, h * 0.86, -0.06), Vector3(s * r * 1.22, h * 1.02, -0.045), Vector3(s * r * 1.22, h * 1.02, 0.045), Vector3(s * r * 0.96, h * 0.86, 0.06)]), 0.011, 5)
	return nm


static func bucket(k: Cd, key: String) -> String:
	var nm := "bucket_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	p.lathe(key, PackedVector2Array([v2(0.0, 0.015), v2(0.13, 0.015), v2(0.13, 0.0), v2(0.145, 0.0), v2(0.175, 0.32), v2(0.158, 0.32), v2(0.135, 0.03), v2(0.0, 0.03)]), 18)
	for y: float in [0.06, 0.25]:
		p.lathe("iron", PackedVector2Array([v2(0.143 + 0.094 * y, y - 0.014), v2(0.152 + 0.094 * y, y - 0.012), v2(0.152 + 0.094 * y, y + 0.012), v2(0.146 + 0.094 * y, y + 0.014)]), 18)
	p.tube("iron", PackedVector3Array([Vector3(-0.172, 0.29, 0), Vector3(-0.15, 0.36, 0.09), Vector3(0.0, 0.39, 0.15), Vector3(0.15, 0.36, 0.09), Vector3(0.172, 0.29, 0)]), 0.007, 5)
	p.flat("li.d3", Cd.ring(14, 0.160, Vector2.ZERO), 0.24)
	return nm


## a two-wheeled cart, its shafts toward +z (and in them, if asked for, its beast); what lies on it: wool sacks baskets mats wood ""
static func cart(k: Cd, load: String, beast := false) -> String:
	var nm := "cart_%s%s" % [load, "_b" if beast else ""]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	var back := -1.45 if beast else 0.0
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, back)))
	for s: float in [-1.0, 1.0]:
		var wheel := k.wheel_part("lq.cr", 10, 0.10)
		p.put_flat(wheel, Transform3D(Basis(Vector3.UP, s * PI * 0.5).scaled(Vector3(0.78, 0.78, 0.78)), Vector3(s * 0.84, 0.78, 0)), k)
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.88, 0.78, 0)))
		p.lathe("iron", PackedVector2Array([v2(0.775, -0.06), v2(0.795, -0.05), v2(0.795, 0.05), v2(0.775, 0.06)]), 32)
		p.lathe("gilt.2", PackedVector2Array([v2(0.0, -0.13), v2(0.09, -0.12), v2(0.11, 0.0), v2(0.09, 0.12), v2(0.0, 0.13)]), 12)
		p.pop()
		p.tube("maho", PackedVector3Array([Vector3(s * 0.60, 0.86, -1.18), Vector3(s * 0.60, 0.88, 1.20), Vector3(s * 0.56, 0.80, 2.05), Vector3(s * 0.56, 0.72, 3.15 if beast else 2.70)]), [0.055, 0.055, 0.048, 0.036], 8, true)
		for j in 5:      # the sides: turned rails between painted boards
			p.tube("lq.go", PackedVector3Array([Vector3(s * 0.70, 0.96, -1.05 + 0.52 * j), Vector3(s * 0.80, 1.46, -1.08 + 0.54 * j)]), 0.020, 6)
		p.push(Transform3D(Basis(Vector3.BACK, -s * 0.20), Vector3(s * 0.80, 1.46, 0)))
		p.bx("lq.tq", -0.025, -0.05, -1.16, 0.025, 0.06, 1.14, 0.01)
		p.pop()
	p.tube("iron", PackedVector3Array([Vector3(-0.86, 0.78, 0), Vector3(0.86, 0.78, 0)]), 0.035, 7)
	p.bx("plank", -0.72, 0.90, -1.18, 0.72, 0.95, 1.16, 0.008)
	p.bx("lq.cr", -0.74, 0.88, 1.12, 0.74, 1.34, 1.18, 0.012)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nm)
	match load:
		"wool":      # bales in nets, higher than they should be
			for q: Array in [[-0.32, 1.22, -0.62], [0.32, 1.24, -0.55], [-0.30, 1.24, 0.22], [0.34, 1.20, 0.30], [0.0, 1.30, 0.80], [0.02, 1.74, -0.24], [-0.14, 1.70, 0.40], [0.05, 1.72, -0.80]]:
				var sz := Vector3(0.46, 0.33, 0.50)
				p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)).scaled_local(sz), Vector3(q[0], q[1], q[2])))
				p.ball("wo.#efe6d2" if rng.randf() > 0.35 else "wo.#b98a5c", Vector3.ZERO, 1.0, 16, 1.0)
				p.pop()
				for i in 3:
					p.tube("rope", _hoop(Vector3(q[0], q[1], q[2]), sz * 1.01, (i - 1) * 0.42), 0.011, 4)
		"sacks":
			for i in 9:
				p.put_flat(sack(k, 1 if i > 2 else 0), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5) + (PI * 0.5 if i % 2 else 0.0)), Vector3(-0.40 + 0.40 * (i % 3), 0.95 + 0.30 * (i / 3) if i > 2 else 0.95, -0.7 + 0.62 * (i / 3))), k)
		"baskets":
			for i in 8:
				p.put_flat(basket(k, ["plum", "orange", "saff", "green"][i % 4]), Transform3D(Basis(Vector3.UP, i), Vector3(-0.36 + 0.72 * (i % 2), 0.95, -0.86 + 0.58 * (i / 2))), k)
		"mats":
			for i in 6:
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.45 + 0.30 * (i % 4) + 0.15 * (i / 4), 1.10 + 0.26 * (i / 4), 0)))
				p.lathe("reedm", PackedVector2Array([v2(0.0, -1.10), v2(0.145, -1.10), v2(0.15, 0.0), v2(0.145, 1.10), v2(0.0, 1.10)]), 14)
				p.pop()
		"wood":
			for i in 14:
				var y := 1.07 + 0.20 * (i / 5)
				p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.50 + 0.25 * (i % 5) + 0.12 * ((i / 5) % 2), y, rng.randf_range(-0.05, 0.05))))
				p.lathe("bark.r", PackedVector2Array([v2(0.105, -1.10), v2(0.115, 0.0), v2(0.105, 1.10)]), 9)
				p.lathe("endg", PackedVector2Array([v2(0.105, 1.10), v2(0.0, 1.10)]), 9)
				p.lathe("endg", PackedVector2Array([v2(0.0, -1.10), v2(0.105, -1.10)]), 9)
				p.pop()
	p.pop()
	if beast:
		p.put_flat(Parts.glyptodont(k, 2.5, "glyp", "hide", "gz.tq"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 1.35)), k)
		p.tube("leath", PackedVector3Array([Vector3(-0.56, 0.74, 1.35), Vector3(-0.36, 1.02, 1.42), Vector3(0.0, 1.08, 1.45), Vector3(0.36, 1.02, 1.42), Vector3(0.56, 0.74, 1.35)]), 0.028, 6)
		for s: float in [-1.0, 1.0]:      # (a bell on either side, a tassel on the brow)
			p.ball("gilt", Vector3(s * 0.58, 0.60, 1.62), 0.055, 9)
		Parts.tassel(p, "sk.cr", Vector3(0, 0.62, 2.42), 0.7)
	return nm


static func _hoop(c: Vector3, s: Vector3, u: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var q := sqrt(maxf(0.0, 1.0 - u * u))
	for i in 13:
		var a := TAU * i / 12.0
		out.append(c + Vector3(cos(a) * s.x * q, sin(a) * s.y * q, u * s.z))
	return out


# ------------------------------------------------------------------ the vaults
static func over(x: float, w: float, cx: float, cz: float) -> float:
	return CY + sqrt(maxf(0.0, R * R - (x - cx) * (x - cx) - (w - cz) * (w - cz)))


static func _vaults(z: Node3D, k: Cd) -> void:
	k.flat("brk", Cd.rect2(X0 - 0.6, Z0 - 0.5, BACK + 0.1, Z0 + BAY * 10.0 + 0.1), 0.012)
	k.bx("cu.gy", X0 - 0.72, -0.2, Z0 - 0.5, X0 - 0.56, 0.014, Z0 + BAY * 10.0 + 0.1, 0.02, "bns")
	# one bay's vault, a hole in its crown
	var v := k.piece("shed_vault", 0.0)
	var n := 12
	for row in 2:
		var cx := (X0 + X1) * 0.5 if row == 0 else (X1 + X2) * 0.5
		var hw := (X1 - X0) * 0.5
		if row == 1:
			break
		var rows: Array = []
		for j in n + 1:
			var r := PackedVector3Array()
			for i in 4 * n + 1:
				# from the square's edge in to the eye
				var u := float(i % n) / n * 2.0 - 1.0
				var sd := (i / n) % 4
				var e: Vector2 = [v2(u, -1.0), v2(1.0, u), v2(-u, 1.0), v2(-1.0, -u)][sd]
				e = v2(e.x * hw, e.y * BAY * 0.5)
				var o := e.normalized() * 0.52
				var q := e.lerp(o, float(j) / n)
				r.append(Vector3(q.x, over(q.x, q.y, 0.0, 0.0), q.y))
			rows.append(r)
		v.sheet("haz", rows, true, 1.0)
	v.lathe("cu.cm", PackedVector2Array([v2(0.52, over(0.52, 0, 0, 0) - 0.03), v2(0.60, over(0.52, 0, 0, 0) - 0.07), v2(0.66, over(0.66, 0, 0, 0) + 0.01)]), 24, 0.0, TAU, true)
	v.lathe("brk", PackedVector2Array([v2(0.52, over(0.52, 0, 0, 0) - 0.03), v2(0.52, 8.35)]), 24, 0.0, TAU, true)
	# its low dome over the deck, a curb round the hole
	v.lathe("brk", PackedVector2Array([v2(2.95, 7.18), v2(2.5, 7.52), v2(1.8, 7.90), v2(1.2, 8.10), v2(0.80, 8.18)]), 40)
	v.lathe("pt.wh", PackedVector2Array([v2(0.82, 8.10), v2(0.82, 8.40), v2(0.52, 8.40), v2(0.52, 8.2)]), 24)
	for j in 10:
		for row in 2:
			k.put("shed_vault", Transform3D(Basis.IDENTITY, Vector3((X0 + X1) * 0.5 + (X1 - X0) * row, 0.0, mid(j))))
	# the arches between them, striped, and the piers
	var hx := (X1 - X0) * 0.5
	for j in 11:
		var w := Z0 + BAY * j
		for row in 2:
			var cx := (X0 + X1) * 0.5 + (X1 - X0) * row
			var l := PackedVector2Array()
			for i in 25:
				var x := -hx + 2.0 * hx * i / 24.0
				l.append(v2(cx + x, CY + sqrt(R * R - x * x - BAY * BAY * 0.25)))
			_rib(k, l, func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, w), Vector3.BACK)
	for row in 3:
		var x: float = [X0, X1, BACK][row]
		var dx: float = hx if row < 2 else BACK - (X1 + X2) * 0.5
		for j in 10:
			var l := PackedVector2Array()
			for i in 19:
				var w := -BAY * 0.5 + BAY * i / 18.0
				l.append(v2(mid(j) + w, CY + sqrt(R * R - w * w - dx * dx)))
			_rib(k, l, func(p: Vector2) -> Vector3: return Vector3(x, p.y, p.x), Vector3.RIGHT)
		for j in 11:
			var w := Z0 + BAY * j
			var t := 0.44
			k.bx("cu.sl", x - t - 0.10, 0.0, w - t - 0.10, x + t + 0.10, 0.42, w + t + 0.10, 0.04, "b")
			k.bx("brk", x - t, 0.42, w - t, x + t, 4.20, w + t, 0.05, "tb")
			k.bx("cu.cm", x - t - 0.09, 4.20, w - t - 0.09, x + t + 0.09, 4.42, w + t + 0.09, 0.03)
			k.sol_box(x - t - 0.05, 0.0, w - t - 0.05, x + t + 0.05, 4.4, w + t + 0.05)
	# the back wall, whitewashed long ago, and the ends
	k.push(Cd.wall_frame(v2(BACK, Z0 - 0.4), v2(BACK, Z0 + 58.4), v2(0, 17), 0.0))
	k.skin("pt.#ece5d6", 0.0, 58.8, 0.0, 7.1, [])
	k.skin("ad.oc", 0.0, 58.8, 0.0, 1.3, [], 0.012)
	k.pop()
	k.sol_box(BACK, 0.0, Z0 - 0.5, BACK + 0.6, 8.0, Z0 + 58.6)
	for e: Array in [[Z0 - 0.02, 1.0], [Z0 + 58.02, -1.0]]:
		k.push(Cd.wall_frame(v2(X0, e[0]), v2(X2, e[0]), v2(22, float(e[0]) + float(e[1])), 0.0))
		k.skin("pt.#ece5d6", 0.0, X2 - X0, 0.0, 7.1, [])
		k.pop()
		k.sol_box(X0, 0.0, minf(e[0], float(e[0]) - 0.5 * float(e[1])), X2 + 0.4, 8.0, maxf(e[0], float(e[0]) - 0.5 * float(e[1])))
	# from the yard: brick over the arches, a white band, eight colours of tile where the arches meet, a low wall round the deck
	k.push(Cd.wall_frame(v2(X0 - 0.40, Z0 - 0.45), v2(X0 - 0.40, Z0 + 58.45), v2(0, 17), 0.0))      # (x runs south)
	var holes: Array = []
	for j in 10:
		var h := PackedVector2Array([v2(0.45 + BAY * j + 0.44, 0.0)])
		for i in 19:
			var w := -BAY * 0.5 + BAY * i / 18.0
			if absf(w) <= BAY * 0.5 - 0.43:
				h.append(v2(0.45 + BAY * (j + 0.5) + w, CY + sqrt(R * R - w * w - hx * hx)))
		h.append(v2(0.45 + BAY * (j + 1) - 0.44, 0.0))
		h.reverse()
		holes.append(h)
	k.skin("brk", 0.0, 58.9, 0.0, 6.42, holes)
	k.skin("pt.wh", 0.0, 58.9, 6.42, 7.20, [], 0.03)
	for j in 11:
		var x := 0.45 + BAY * j
		k.lathe_z(["gz.cr", "gz.sf", "gz.go", "gz.gr", "gz.tq", "gz.bl", "gz.vi", "gz.wh"][j % 8], Vector3(x, 5.42, -0.02), 0.44, 0.07, 28)
		k.lathe_z("gilt", Vector3(x, 5.42, 0.04), 0.13, 0.09, 16)
	for j in 21:
		k.lathe_z("cu.bk", Vector3(1.6 + 2.8 * j, 6.81, 0.02), 0.17, 0.05, 18)
	k.bx("cu.bk", 0.0, 7.20, -0.55, 58.9, 7.32, 0.12, 0.02, "b")
	k.bx("pt.wh", 0.0, 7.30, -0.42, 58.9, 7.78, 0.03, 0.02, "b")
	k.bx("cu.bk", 0.0, 7.78, -0.48, 58.9, 7.88, 0.09, 0.02, "b")
	k.pop()
	k.flat("ramm", Cd.rect2(X0 - 0.4, Z0 - 0.4, X2 + 0.5, Z0 + 58.4), 7.17)
	for q: Array in [[X0 - 0.4, Z0 - 0.45, X2 + 0.5, Z0 - 0.45, v2(22, -99)], [X0 - 0.4, Z0 + 58.45, X2 + 0.5, Z0 + 58.45, v2(22, 99)], [X2 + 0.5, Z0 - 0.45, X2 + 0.5, Z0 + 58.45, v2(99, 17)]]:
		var L := k.on_wall(v2(q[0], q[1]), v2(q[2], q[3]), q[4], -1.4)
		k.skin("brk", 0.0, L, 0.0, 7.9, [])
		k.skin("pt.wh", 0.0, L, 7.9, 9.18, [], 0.02)
		k.bx("cu.bk", 0.0, 9.18, -0.42, L, 9.28, 0.09, 0.02, "b")
		k.skin("pt.wh", 0.0, L, 8.5, 9.2, [], -0.40)
		k.pop()
	# a slant of day under every eye, and what it lights
	for j in 10:
		for row in 2:
			var c := Vector3((X0 + X1) * 0.5 + (X1 - X0) * row, 0.0, mid(j))
			z.beam("ShedEye%d%d" % [j, row], Transform3D(Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(0, 7.8, 0)), 1.0, 1.0, 7.6, 0.55, {"round": true, "col": Color(0.86, 0.93, 1.0), "dust": 0.8})
			if (j + row) % 2 == 0:
				z.spot(c + Vector3(0, 7.7, 0), c, Color(0.92, 0.96, 1.0), 5.0, 11.0, 17.0, {"role": "day", "nogi": true, "size": 0.3, "fog": 0.3})
	for j in 5:      # lamps along the middle row
		var p := Vector3(X1 - 0.70, 3.35, Z0 + BAY * (2 * j + 1))
		k.put(Parts.arm_lamp(k, "g.amber", "iron"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.45, 3.0, p.z)))
		z.omni(p, WARM, 1.5, 8.5, EVE)
	z.probe(Vector3(22.2, 3.8, 17.0), Vector3(16.6, 8.4, 59.0), {"interior": true, "box": true, "ambc": Color(0.72, 0.76, 0.86), "ambe": 0.36, "off": Vector3(-3.4, -1.4, 1.4)})


## an arch of the shed as a rib: a line in a plane, the plane's place, the way across it
static func _rib(k: Cd, l: PackedVector2Array, f: Callable, across: Vector3) -> void:
	for i in l.size() - 1:
		var a: Vector3 = f.call(l[i])
		var b: Vector3 = f.call(l[i + 1])
		var ta := (l[mini(i + 1, l.size() - 1)] - l[maxi(i - 1, 0)]).normalized()
		var tb := (l[mini(i + 2, l.size() - 1)] - l[i]).normalized()
		var o: Vector3 = f.call(Vector2.ZERO)
		var na: Vector3 = (f.call(v2(ta.y, -ta.x)) - o) * 0.30
		var nb: Vector3 = (f.call(v2(tb.y, -tb.x)) - o) * 0.30
		var key := "cu.cm" if i % 2 == 0 else "brkr"
		var w := across * 0.36
		k.quad(key, a - w + na, b - w + nb, b + w + nb, a + w + na, (na + nb).normalized())
		k.quad(key, a - w, b - w, b - w + nb, a - w + na, -across)
		k.quad(key, a + w, b + w, b + w + nb, a + w + na, across)


# ------------------------------------------------------------------ the river
const ALPH := [Vector3(16.9, 5.35, 36.6), Vector3(18.7, 5.45, 34.4), Vector3(19.4, 4.75, 31.5), Vector3(18.4, 5.45, 28.6), Vector3(17.2, 4.70, 25.7), Vector3(18.4, 5.45, 22.8), Vector3(19.7, 4.75, 19.9), Vector3(18.5, 5.45, 17.0), Vector3(17.2, 4.70, 14.1),
	Vector3(18.4, 5.45, 11.2), Vector3(19.6, 4.75, 8.3), Vector3(18.5, 5.45, 5.4), Vector3(17.3, 4.70, 2.5), Vector3(18.4, 5.45, -0.4), Vector3(19.2, 5.10, -3.3), Vector3(18.6, 5.30, -6.2), Vector3(17.6, 4.40, -8.0), Vector3(17.9, 2.90, -9.3), Vector3(18.8, 2.10, -9.6), Vector3(19.2, 2.45, -8.9)]
const HEAD := Vector3(12.65, 4.55, 39.5)


## the line it lies along: from the neck to the tail, a point every `step`
static func _course(step: float) -> PackedVector3Array:
	var pts: Array = [HEAD + Vector3(0.10, 0.18, -1.15), Vector3(13.6, 5.15, 37.4)]
	pts.append_array(ALPH)
	var out := PackedVector3Array()
	for i in pts.size() - 1:
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[i]
		var c: Vector3 = pts[i + 1]
		var d: Vector3 = pts[mini(i + 2, pts.size() - 1)]
		var m := 14
		for j in m:
			var t := float(j) / m
			out.append(0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	out.append(pts[-1])
	# evenly
	var even := PackedVector3Array([out[0]])
	var left := step
	for i in out.size() - 1:
		var a := out[i]
		var L := a.distance_to(out[i + 1])
		var s := 0.0
		while L - s >= left:
			s += left
			even.append(a.lerp(out[i + 1], s / L))
			left = step
		left -= L - s
	return even


static func _river(z: Node3D, k: Cd) -> void:
	var line := _course(0.25)
	var n := line.size()
	var girth := func(i: float) -> float:
		var t := i / (n - 1.0)
		return (0.54 + 0.11 * smoothstep(0.0, 0.10, t)) * (1.0 - 0.90 * pow(smoothstep(0.42, 1.0, t), 1.25))
	var frames: Array = []
	for i in n:
		var t := (line[mini(i + 1, n - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := t.cross(Vector3.UP).normalized() if absf(t.y) < 0.96 else (frames[i - 1][1] as Vector3)
		frames.append([t, side, side.cross(t).normalized()])
	# the cloth, hollow between its hoops
	var rows: Array = []
	for i in n:
		var g: float = float(girth.call(float(i))) * (1.0 - 0.085 * pow(absf(sin(PI * i / 4.0)), 0.8))
		var r := PackedVector3Array()
		for j in 21:
			var a := TAU * j / 20.0
			var low := 1.0 - 0.10 * maxf(0.0, -sin(a))
			r.append(line[i] + ((frames[i][1] as Vector3) * cos(a) + (frames[i][2] as Vector3) * sin(a) * low) * g)
		rows.append(r)
	k.sheet("sk.#0d5f7a", rows, true, -1.0)
	# scales: a petal of silk, laid like tiles from the tail forward; on the back deep blue, on the flanks green water, below the pale of a shallow
	var hue := {"bl": "sk.#123f9c", "tq": "sk.#0fa3a8", "gr": "sk.#7fcf9a", "go": "sk.go", "wh": "sk.#dff2ea"}
	for h: String in hue:
		var p := k.piece("scale_" + h, 42.0)
		var sh: Array = []
		for j in 5:
			var t := j / 4.0
			var w: float = [0.62, 0.95, 1.0, 0.72, 0.10][j]
			var r := PackedVector3Array()
			for i in 5:
				var u := i / 4.0 * 2.0 - 1.0
				r.append(Vector3(u * w * 0.5, 0.045 * (1.0 - u * u) + 0.10 * t * t + 0.012, t))
			sh.append(r)
		p.sheet(hue[h], sh, false, -1.0, true)
	var L := 0.25 * (n - 1)
	var s := 0.30
	var row := 0
	while s < L - 0.5:
		var i := int(s / 0.25)
		var f := s / 0.25 - i
		var g: float = float(girth.call(s / 0.25)) * 1.005
		var c := line[i].lerp(line[mini(i + 1, n - 1)], f)
		var fr: Array = frames[i]
		var m := maxi(6, int(TAU * g / 0.29))
		var long := 0.20 + 0.36 * g
		for j in m:
			var a := TAU * (j + 0.5 * (row % 2)) / m
			var N := ((fr[1] as Vector3) * cos(a) + (fr[2] as Vector3) * sin(a)).normalized()
			var up := sin(a) + 0.22 * sin(s * 1.7 + 0.8 * cos(a)) + 0.10 * sin(s * 4.1 + a * 2.0)
			var key := "bl" if up > 0.52 else ("tq" if up > -0.02 else ("gr" if up > -0.55 else "wh"))
			if absf(up - 0.52) < 0.085:
				key = "go"
			var back: Vector3 = fr[0]
			k.put("scale_" + key, Transform3D(Basis(N.cross(back) * (TAU * g / m * 1.32), N * 0.62, back * long), c + N * g * 0.985))
		s += long * 0.62
		row += 1
	# along its back a crest of small sails, red
	for i in range(3, n - 12, 3):
		var g: float = girth.call(float(i))
		var fr: Array = frames[i]
		var c := line[i] + (fr[2] as Vector3) * g * 0.98
		var h := 0.16 + 0.34 * g
		var a := c - (fr[0] as Vector3) * h * 0.55
		var b := c + (fr[0] as Vector3) * h * 0.70
		var e := c + (fr[2] as Vector3) * h + (fr[0] as Vector3) * h * 0.85
		for sd: float in [-1.0, 1.0]:
			k.face("sk.cr", PackedVector3Array([a, b, e]), (fr[1] as Vector3) * sd)
	# the poles it is carried on hang from the vaults by ropes
	for q: Array in [[0.9, 6.02], [3.0, 7.6], [6.0, 6.9], [9.2, 7.7], [12.2, 6.9], [15.3, 7.7], [18.4, 6.9], [21.4, 7.7], [24.5, 6.9], [27.6, 7.7], [30.6, 6.9], [33.6, 7.7], [36.6, 6.9], [39.4, 7.7], [42.0, 7.2]]:
		var i := mini(int(float(q[0]) / 0.25), n - 3)
		var g: float = girth.call(float(i))
		var sd: Vector3 = frames[i][1]
		var c := line[i]
		k.tube("bamb", PackedVector3Array([c - sd * (g + 0.55) - Vector3(0, g * 0.96, 0), c + sd * (g + 0.55) - Vector3(0, g * 0.96, 0)]), 0.030, 7, true)
		for u: float in [-1.0, 1.0]:
			var e := c + sd * u * (g + 0.36) - Vector3(0, g * 0.96, 0)
			k.tube("rope", PackedVector3Array([e, Vector3(e.x, q[1], e.z)]), 0.014, 5)
	_river_head(k)
	z.thing({"id": "shed.river", "p": HEAD, "kind": "look", "reach": 8.0})


static func _river_head(k: Cd) -> void:
	# it looks south and a little down, at whoever comes in at the gate
	var fr := Transform3D(Basis(Vector3.UP, -0.42) * Basis(Vector3.RIGHT, 0.16), HEAD)
	k.push(fr)
	var W := [0.55, 0.70, 0.78, 0.76, 0.66, 0.54, 0.50, 0.55, 0.52, 0.34, 0.0]
	var T := [0.52, 0.68, 0.76, 0.72, 0.58, 0.42, 0.34, 0.33, 0.27, 0.14, 0.0]
	var B := [-0.50, -0.42, -0.30, -0.24, -0.20, -0.18, -0.17, -0.17, -0.15, -0.10, 0.0]
	var Z := [-1.25, -0.90, -0.50, -0.10, 0.28, 0.62, 0.95, 1.22, 1.42, 1.54, 1.57]
	var rows: Array = []
	for j in Z.size():
		var r := PackedVector3Array()
		for i in 29:
			var a := TAU * i / 28.0
			var y := sin(a)
			r.append(Vector3(pow(absf(cos(a)), 0.8) * signf(cos(a)) * float(W[j]), (pow(absf(y), 0.85) * float(T[j]) if y > 0.0 else -pow(absf(y), 0.7) * -float(B[j])) + 0.05 * sin(float(Z[j]) * 2.0), Z[j]))
		rows.append(r)
	k.sheet("sk.#0fa3a8", rows, true, 1.0)
	# under it a jaw, hanging open, red within; a tongue of three streams
	var jaw: Array = []
	var inn: Array = []
	for j in 8:
		var t := j / 7.0
		var zz := lerpf(-0.55, 1.36, t)
		var w: float = [0.62, 0.64, 0.58, 0.50, 0.46, 0.46, 0.36, 0.06][j]
		var y := -0.36 - 0.46 * t + 0.10 * t * t
		var r := PackedVector3Array()
		var r2 := PackedVector3Array()
		for i in 13:
			var a := PI + PI * i / 12.0
			r.append(Vector3(cos(a) * w, y + sin(a) * 0.22 * (1.0 - 0.4 * t), zz))
			r2.append(Vector3(cos(a) * w * 0.93, y + 0.02 + sin(a) * 0.17 * (1.0 - 0.4 * t), zz - 0.01))
		jaw.append(r)
		inn.append(r2)
	k.sheet("sk.#7fcf9a", jaw, false, 1.0)
	k.sheet("sk.cr", inn, false, -1.0)
	for i in 3:
		var x := (i - 1) * 0.15
		var line := PackedVector3Array()
		for j in 12:
			var t := j / 11.0
			line.append(Vector3(x * (1.0 + 1.2 * t) + 0.06 * sin(t * 7.0 + i * 2.0), -0.44 - 0.42 * t - 1.25 * pow(maxf(0.0, t - 0.42), 1.5), -0.2 + 2.0 * t - 0.45 * pow(t, 3.0)))
		for u in 11:
			var a := line[u]
			var b := line[u + 1]
			var w := Vector3(0.075 * (1.0 - 0.35 * u / 11.0), 0, 0)
			for sd: float in [-1.0, 1.0]:
				var N := (b - a).cross(Vector3.RIGHT).normalized() * sd
				k.quad(["sk.tq", "sk.wh", "sk.bl"][i], a - w, a + w, b + w, b - w, N)
	for s: float in [-1.0, 1.0]:
		for i in 7:      # teeth of plaster, above and below
			var zz := 0.42 + 0.155 * i
			var w := lerpf(0.60, 0.40, clampf((zz - 0.4) / 1.0, 0.0, 1.0)) - (0.10 if i == 6 else 0.0)
			_spike(k, "cal", Vector3(s * w, -0.17, zz), Vector3(s * w * 0.96, -0.17 - (0.19 if i % 3 == 1 else 0.115), zz + 0.02), 0.042)
			_spike(k, "cal", Vector3(s * w * 0.86, -0.62 - 0.05 * i, zz - 0.06), Vector3(s * w * 0.86, -0.49 - 0.05 * i, zz - 0.05), 0.034)
		# eyes as large as gongs: a mirror, a gilt ring, a pupil like a slit; a brow of gold over each
		k.push(Transform3D(Basis(Vector3.UP, s * 0.92) * Basis(Vector3.RIGHT, -0.10), Vector3(s * 0.52, 0.44, 0.12)))
		k.ball("gz.wh", Vector3(0, 0, 0.0), 0.30, 20, 1.0)
		k.lathe_z("gz.go", Vector3(0, -0.01, 0.17), 0.235, 0.105, 26)
		k.lathe_z("gz.cr", Vector3(0, -0.01, 0.26), 0.150, 0.045, 22)
		k.push(Transform3D(Basis.from_scale(Vector3(0.42, 1.0, 1.0)), Vector3(0, -0.01, 0.30)))
		k.lathe_z("obs", Vector3.ZERO, 0.125, 0.025, 18)
		k.pop()
		var brow := PackedVector3Array()
		var nr := PackedVector3Array()
		for i in 9:
			var a := PI * (0.02 + 0.96 * i / 8.0)
			brow.append(Vector3(cos(a) * 0.37, 0.05 + sin(a) * 0.36, 0.10))
			nr.append(Vector3(cos(a), sin(a), 0.5).normalized())
		k.strap("gilt", brow, nr, 0.17, 0.035)
		k.pop()
		_spike(k, "sk.go", Vector3(s * 0.20, 0.30, 1.30), Vector3(s * 0.34, 0.42, 1.26), 0.11)      # nostrils like shells
		k.ball("obs", Vector3(s * 0.21, 0.20, 1.43), 0.065, 10)
		# whiskers: two currents of gilt wire
		var wh := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			wh.append(Vector3(s * (0.40 + 0.95 * t), 0.02 + 0.32 * sin(t * 5.2) - 0.35 * t, 1.34 + 0.55 * t - 0.95 * t * t))
		k.tube("gilt", wh, [0.030, 0.029, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.016, 0.014, 0.012, 0.010, 0.006], 7, true)
		# antlers of drift wood, painted; a mane of ribbons like the water behind a boat
		var horn := PackedVector3Array([Vector3(s * 0.34, 0.66, -0.42), Vector3(s * 0.52, 1.02, -0.62), Vector3(s * 0.60, 1.42, -0.62), Vector3(s * 0.50, 1.76, -0.42), Vector3(s * 0.60, 1.98, -0.16)])
		k.tube("lq.cr", horn, [0.085, 0.072, 0.058, 0.042, 0.016], 8, true)
		k.tube("lq.cr", PackedVector3Array([horn[1], Vector3(s * 0.82, 1.24, -0.84), Vector3(s * 0.92, 1.52, -0.82)]), [0.055, 0.040, 0.014], 7, true)
		k.tube("lq.cr", PackedVector3Array([horn[2], Vector3(s * 0.86, 1.62, -0.44), Vector3(s * 0.92, 1.88, -0.28)]), [0.045, 0.032, 0.012], 7, true)
		for q: Vector3 in [horn[4], Vector3(s * 0.92, 1.52, -0.82), Vector3(s * 0.92, 1.88, -0.28)]:
			k.ball("gilt", q, 0.045, 8)
	for i in 34:
		var a := TAU * i / 34.0
		var o := Vector3(cos(a), sin(a) * 1.02, 0.0)
		var base := Vector3(o.x * 0.60, o.y * 0.58 + 0.02, -1.12)
		var long := 0.85 + 0.35 * sin(i * 2.7)
		var line := PackedVector3Array()
		for j in 7:
			var t := j / 6.0
			line.append(base + o * (0.52 * sin(t * PI * 0.75)) + Vector3(0.05 * sin(i * 1.9 + t * 6.0), -0.42 * t * t, -long * t + 0.20 * sin(t * PI)))
		var side := Vector3(-o.y, o.x, 0.0) * 0.075
		var key: String = ["sk.wh", "sk.tq", "sk.#dff2ea", "sk.bl", "sk.go"][i % 5]
		for j in 6:
			for sd: float in [-1.0, 1.0]:
				k.quad(key, line[j] - side, line[j] + side, line[j + 1] + side * 0.92, line[j + 1] - side * 0.92, o * sd)
	# on the brow a mirror, so that everybody who looks the river in the face sees who it is
	k.lathe_z("gilt", Vector3(0, 0.62, 0.40), 0.17, 0.05, 22)
	k.lathe_z("mi.g", Vector3(0, 0.62, 0.45), 0.13, 0.012, 22)
	k.pop()


static func _spike(k: Cd, key: String, a: Vector3, b: Vector3, r: float) -> void:
	k.tube(key, PackedVector3Array([a, a.lerp(b, 0.55), b]), [r, r * 0.62, 0.003], 6, true)


# ------------------------------------------------------------------ what is kept, bay by bay
static func _kept(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4117
	_paper_hill(z, k)
	_hay(z, k)
	_under_a_sheet(z, k)
	_costumes(z, k, rng)
	_little_dome(z, k, rng)
	_great_peacock(z, k)
	_moon(z, k, rng)
	_hand(z, k, rng)
	_mask(z, k)
	# bay 9: carts at rest, one with its beast already in it
	k.put(cart(k, "mats"), Transform3D(Basis(Vector3.UP, -1.42), Vector3(26.4, 0.0, 41.6)))
	k.put(cart(k, "sacks"), Transform3D(Basis(Vector3.UP, -1.66), Vector3(26.2, 0.0, 44.4)))
	k.put(cart(k, "baskets", true), Transform3D(Basis(Vector3.UP, -1.35), Vector3(19.4, 0.0, 43.7)))
	for q: Array in [[26.4, 41.6, 1.4], [26.2, 44.4, 1.4], [19.4, 43.7, 2.6]]:
		k.push(Transform3D(Basis(Vector3.UP, -1.5), Vector3(q[0], 0.0, q[1])))
		k.sol_box(-0.95, 0.0, -float(q[2]), 0.95, 1.7, float(q[2]))
		k.pop()
	# spare wheels against the back wall
	for j in 4:
		k.put(k.wheel_part("lq.cr", 10, 0.10), Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, -0.16) * Basis.from_scale(Vector3.ONE * 0.78), Vector3(28.65, 0.78, 40.9 + 1.15 * j)))


## 0: rock of paper on laths, blue in its hollows, a path painted up it, and a temple no higher than a hand on top
static func _paper_hill(z: Node3D, k: Cd) -> void:
	var c := Vector3(25.8, 0.0, -8.9)
	var h := func(x: float, w: float) -> float:
		var d := v2(x / 2.9, w / 2.1)
		var r := d.length()
		var a := atan2(d.y, d.x)
		var ridge := 1.0 - absf(sin(a * 2.5 + 0.6)) * 0.42
		var y := pow(maxf(0.0, 1.0 - r), 0.85) * 4.6 * ridge
		return maxf(0.0, y + 0.35 * maxf(0.0, 1.0 - r) * sin(x * 4.1 + 1.0) * cos(w * 5.3))
	var rows: Array = []
	for j in 27:
		var r := PackedVector3Array()
		for i in 33:
			var x := -2.95 + 5.9 * i / 32.0
			var w := -2.15 + 4.3 * j / 26.0
			r.append(Vector3(x, h.call(x, w), w))
		rows.append(r)
	k.push(Transform3D(Basis.IDENTITY, c))
	for j in 26:
		for i in 32:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j][i + 1]
			var d: Vector3 = rows[j + 1][i]
			var e: Vector3 = rows[j + 1][i + 1]
			for t: Array in [[a, b, e], [a, e, d]]:
				var m: Vector3 = ((t[0] as Vector3) + (t[1] as Vector3) + (t[2] as Vector3)) / 3.0
				if m.y < 0.02:
					continue
				var N: Vector3 = ((t[1] as Vector3) - t[0]).cross((t[2] as Vector3) - t[0]).normalized()
				if N.y < 0.0:
					N = -N
				var key := "pp.#f4efe2" if m.y > 3.0 + 0.4 * sin(m.x * 5.0) else ("pp.#6a8fb0" if N.y < 0.42 else ("pp.#8fa37a" if m.y < 1.0 else "pp.#a9b8c0"))
				k.face(key, PackedVector3Array(t), N)
	var path := PackedVector3Array()
	for j in 40:
		var t := j / 39.0
		var a := -2.2 + 7.6 * t
		var r := 0.80 * (1.0 - t) + 0.06
		var x := cos(a) * r * 2.9
		var w := sin(a) * r * 2.1
		path.append(Vector3(x, float(h.call(x, w)) + 0.02, w))
	k.tube("pp.#e2b04a", path, 0.035, 5)
	k.put(Parts.chorten(k, 0.62, "pt.wh"), Transform3D(Basis.IDENTITY, c + Vector3(0, float(h.call(0.0, 0.0)) - 0.05, 0)))
	k.pop()
	k.sol_cyl(c, 1.9, 3.0)
	# rolls of paper, ladders
	for i in 9:
		k.push(Transform3D(Basis(Vector3.BACK, 0.10) * Basis(Vector3.RIGHT, -0.10), Vector3(16.2 + 0.24 * i, 0.0, -11.35)))
		k.lathe(["pp.#f0e6cc", "pp.#d9483a", "pp.#2f6d9a", "pp.#e8b23c"][i % 4], PackedVector2Array([v2(0.0, 0.0), v2(0.095, 0.0), v2(0.095, 1.9 + 0.13 * (i % 3)), v2(0.0, 1.9 + 0.13 * (i % 3))]), 12)
		k.pop()
	k.put(Craft.ladder(k, 4.4, 1.1), Transform3D(Basis.IDENTITY, Vector3(20.2, 0.0, -10.2)))
	z.thing({"id": "shed.hill", "p": Vector3(24.0, 1.6, -7.4), "kind": "look", "reach": 3.0})


static func _hay(z: Node3D, k: Cd) -> void:
	var heap := func(c: Vector3, a: float, b: float, h: float, seed_: float) -> void:
		var rows: Array = []
		for j in 11:
			var t := j / 10.0
			var r := PackedVector3Array()
			for i in 33:
				var g := TAU * i / 32.0
				var q := cos(t * PI * 0.5)
				var bump := 1.0 + 0.10 * sin(g * 3.0 + seed_) + 0.05 * sin(g * 7.0 + t * 9.0 + seed_)
				r.append(c + Vector3(cos(g) * a * pow(q, 0.6) * bump, h * pow(sin(t * PI * 0.5), 0.85) + 0.07 * sin(g * 5.0 + t * 12.0), sin(g) * b * pow(q, 0.6) * bump))
			rows.append(r)
		k.sheet("hay", rows, true, -1.0)
	heap.call(Vector3(26.6, 0.0, -3.4), 3.1, 2.3, 3.5, 0.4)
	heap.call(Vector3(20.4, 0.0, -4.4), 1.3, 1.0, 1.1, 2.0)
	k.sol_cyl(Vector3(26.6, 0, -3.4), 2.4, 2.4)
	for q: Array in [[23.2, -1.6, 0.5], [21.6, -5.0, 0.35]]:      # two forks
		k.tube("bamb", PackedVector3Array([Vector3(q[0], 0.15, q[1]), Vector3(float(q[0]) + float(q[2]), 2.0, float(q[1]) - 0.3)]), 0.020, 6, true)
	z.thing({"id": "shed.hay", "p": Vector3(24.4, 1.2, -3.0), "kind": "sit", "reach": 2.6})


## 2: something very round under a sheet. Two small feet in good slippers stick out
static func _under_a_sheet(z: Node3D, k: Cd) -> void:
	var c := Vector3(26.9, 0.0, 2.4)
	var body := func(a: float, y: float) -> float:      # how wide it is at a height: the belly, the shoulders, a small head
		var belly := 1.28 * sqrt(maxf(0.0, 1.0 - pow((y - 1.18) / 1.12, 2.0)))
		var chest := 0.86 * sqrt(maxf(0.0, 1.0 - pow((y - 2.15) / 0.74, 2.0)))
		var head := 0.36 * sqrt(maxf(0.0, 1.0 - pow((y - 3.12) / 0.44, 2.0)))
		return maxf(maxf(belly * (1.0 + 0.10 * maxf(0.0, -cos(a))), chest), head)
	var rows: Array = []
	var ys := [0.10, 0.35, 0.7, 1.05, 1.4, 1.75, 2.05, 2.35, 2.6, 2.75, 2.85, 2.98, 3.12, 3.28, 3.42, 3.52, 3.565]
	for j in ys.size():
		var y: float = ys[j]
		var r := PackedVector3Array()
		for i in 49:
			var a := TAU * i / 48.0
			var w := 0.0
			for q in 8:      # cloth hangs from what is widest above it
				w = maxf(w, float(body.call(a, y + 0.42 * q)) - (0.05 * q if q > 0 else 0.0))
			var low := 1.0 - smoothstep(0.0, 1.5, y)
			w += low * (0.06 + 0.085 * sin(a * 11.0 + 0.6 * sin(a * 3.0)))
			w += 0.022 * sin(a * 17.0) * (1.0 - smoothstep(2.4, 3.2, y))
			if y > 3.55:
				w = 0.02
			r.append(c + Vector3(cos(a) * w, y, sin(a) * w))
		rows.append(r)
	k.sheet("mu.cm", rows, true, -1.0, true)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + s * 0.24), c + Vector3(-1.32, 0.0, s * 0.30)))
		k.put_flat(Sets.boots(k, "go"), Transform3D(Basis.IDENTITY.scaled(Vector3(1.5, 1.2, 1.5)), Vector3.ZERO), k)
		k.pop()
	k.tube("rope", _hoop2(c + Vector3(0, 2.55, 0), 0.80, 0.03), 0.022, 6)
	k.sol_cyl(c, 1.35, 3.2)
	# a notice pinned on it, in the Chamberlain's hand
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, 0.10), c + Vector3(-1.335, 1.62, 0.02)))
	k.bx("parch", -0.24, -0.30, 0.0, 0.24, 0.04, 0.008, 0.0)
	k.song("ink.k", "shadow", 0.0, -0.10, 0.052, 0.012, 0.0)
	k.song("ink.r", "beware", 0.0, -0.20, 0.040, 0.012, 0.0)
	k.lathe_z("sk.cr", Vector3(0.0, 0.02, 0.008), 0.03, 0.02, 10)
	k.pop()
	z.thing({"id": "shed.sheet", "p": c + Vector3(-1.3, 1.5, 0), "kind": "look", "reach": 3.0})


static func _hoop2(c: Vector3, r: float, wob: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 25:
		var a := TAU * i / 24.0
		out.append(c + Vector3(cos(a) * r, wob * sin(a * 3.0), sin(a) * r))
	return out


## 3: drums, lanterns in clusters, robes on rails
static func _costumes(z: Node3D, k: Cd, rng: RandomNumberGenerator) -> void:
	for q: Array in [[28.4, 9.9, 0.62, 0.9], [27.2, 10.4, 0.42, 0.62], [28.9, 8.4, 0.34, 0.5], [26.9, 9.2, 0.28, 0.42]]:
		k.put(Parts.drum(k, q[2], q[3], "lq.cr"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), q[2], q[3])
	for q: Array in [[26.4, 6.6, 0.0], [28.6, 6.4, 0.3]]:
		k.push(Transform3D(Basis(Vector3.UP, PI + float(q[2])), Vector3(q[0], 0.0, q[1])))
		k.bx("lq.cr", -1.0, 0.0, -0.22, -0.94, 1.98, 0.22, 0.01)
		k.bx("lq.cr", 0.94, 0.0, -0.22, 1.0, 1.98, 0.22, 0.01)
		k.bx("lq.cr", -1.02, 1.94, -0.04, 1.02, 2.02, 0.04, 0.01)
		k.put(Craft.robes(k, 1.8, 7, 1 if float(q[2]) > 0.0 else 4, 1), Transform3D(Basis.IDENTITY, Vector3(0, 1.94, 0)))
		k.sol_box(-1.0, 0.0, -0.25, 1.0, 2.0, 0.25)
		k.pop()
	var hues := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
	for i in 26:      # paper lanterns by the dozen, let down from the vault on strings of different length
		var a := TAU * i * 0.382
		var d := sqrt(i / 26.0) * 2.5
		var p := Vector3(26.3 + cos(a) * d, 0.0, 8.3 + sin(a) * d * 0.9)
		var top := over(p.x, p.z, (X1 + X2) * 0.5, mid(3)) - 0.05
		var y := 3.35 + 0.45 * (i % 5) + 0.2 * sin(i * 3.0)
		k.put(lantern(k, hues[i % 8], i % 3), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, y, p.z)))
		k.tube("rope", PackedVector3Array([Vector3(p.x, y + 0.28, p.z), Vector3(p.x, top, p.z)]), 0.006, 4)
	z.omni(Vector3(26.3, 3.6, 8.3), WARM, 1.0, 6.5, EVE)
	z.thing({"id": "shed.lanterns", "p": Vector3(25.0, 2.6, 8.3), "kind": "look", "reach": 3.4})


## a lantern of paper: 0 a ball, 1 a melon, 2 a fish's belly; its middle at the origin
static func lantern(k: Cd, hue: String, kind: int) -> String:
	var nm := "lantern_%s_%d" % [hue, kind]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var r: float = [0.24, 0.29, 0.20][kind]
	var h: float = [0.24, 0.20, 0.30][kind]
	var rows: Array = []
	for j in 13:
		var a := lerpf(-1.32, 1.32, j / 12.0)
		var row := PackedVector3Array()
		for i in 25:
			var b := TAU * i / 24.0
			var g := r * cos(a) * (1.0 - 0.05 * absf(sin(b * 6.0))) * (1.0 - 0.03 * (j % 2))
			row.append(Vector3(cos(b) * g, sin(a) * h, sin(b) * g))
		rows.append(row)
	p.sheet("ln." + hue, rows, true, -1.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, s * h * 0.97, 0)))
		p.lathe("lq.bk", PackedVector2Array([v2(0.0, -0.018), v2(r * 0.30, -0.018), v2(r * 0.30, 0.018), v2(0.0, 0.018)]), 12)
		p.pop()
	Parts.tassel(p, "sk." + ("go" if hue == "cr" else "cr"), Vector3(0, -h - 0.01, 0), 0.8)
	return nm


## 4: the Dome in Air, as it was once carried round the town: laths, half of them still papered
static func _little_dome(z: Node3D, k: Cd, rng: RandomNumberGenerator) -> void:
	var c := Vector3(26.3, 0.0, 14.1)
	var prof := Cd.dome_prof("onion", 2.05, 2.75, 12)
	var n := 16
	k.push(Transform3D(Basis(Vector3.BACK, 0.10) * Basis(Vector3.RIGHT, 0.05), c + Vector3(0, 0.98, 0)))
	k.lathe("lath", PackedVector2Array([v2(2.12, -0.98), v2(2.12, -0.86), v2(2.02, -0.86), v2(2.02, -0.10), v2(2.12, -0.10), v2(2.12, 0.02), v2(1.96, 0.02), v2(1.96, -0.98)]), 32)
	for i in n:
		var a := TAU * i / n
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		var broken := i in [4, 5, 6]
		for j in prof.size():
			var q := prof[j]
			if broken and j > prof.size() / 2 - (i % 2):
				break
			pts.append(Vector3(cos(a) * q.x, q.y, sin(a) * q.x))
			nr.append(Vector3(cos(a), 0.3, sin(a)))
		k.strap("lath", pts, nr, 0.055, 0.014, 0.012)
	for y in range(1, prof.size() - 1, 2):
		var ring := PackedVector3Array()
		for i in n * 2 + 1:
			var a := TAU * i / (n * 2.0)
			ring.append(Vector3(cos(a) * prof[y].x * 0.985, prof[y].y, sin(a) * prof[y].x * 0.985))
		k.tube("lath", ring, 0.012, 4)
	var hues := ["#f3ead6", "#d8b24a", "#3f9aa0", "#c2453a"]
	for i in n:      # the paper that is left on it
		for j in prof.size() - 1:
			var keep := 1.0 - 0.75 * exp(-pow((fposmod(i - 5.0 + 8.0, 16.0) - 8.0) / 3.0, 2.0)) - 0.05 * j
			if rng.randf() > keep:
				continue
			var a := TAU * i / n
			var b := TAU * (i + 1) / n
			var p := prof[j]
			var q := prof[j + 1]
			var A := Vector3(cos(a) * p.x, p.y, sin(a) * p.x) * 1.008
			var B := Vector3(cos(b) * p.x, p.y, sin(b) * p.x) * 1.008
			var C := Vector3(cos(b) * q.x, q.y, sin(b) * q.x) * 1.008
			var D := Vector3(cos(a) * q.x, q.y, sin(a) * q.x) * 1.008
			k.quad("pp." + str(hues[(i + j) % 4 if j % 3 == 1 else (0 if i % 2 else 1)]), A, B, C, D, (A + C) * Vector3(1, 0.4, 1))
	k.put(Parts.finial(k, 0.9, "gilt.2"), Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0.1, prof[-1].y - 0.05, 0)))
	k.pop()
	k.sol_cyl(c, 2.15, 2.6)
	for q: Array in [[23.8, 15.9, 0.4], [24.1, 12.0, 2.1], [28.9, 16.2, 1.0]]:      # a rib and some paper on the floor
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.03, q[1])))
		k.bx("lath", -0.9, 0.0, -0.03, 0.9, 0.02, 0.03, 0.0)
		k.face("pp.#d8b24a", PackedVector3Array([Vector3(-0.3, 0.012, 0.1), Vector3(0.35, 0.05, 0.2), Vector3(0.1, 0.012, 0.6)]), Vector3.UP)
		k.pop()
	z.thing({"id": "shed.dome", "p": c + Vector3(-2.0, 1.6, 0), "kind": "look", "reach": 3.2})


## 5: a peacock three times the size of one
static func _great_peacock(z: Node3D, k: Cd) -> void:
	k.bx("lq.cr", 24.2, 0.0, 18.9, 28.4, 0.34, 20.9, 0.03, "b")
	k.bx("gilt.2", 24.1, 0.34, 18.8, 28.5, 0.40, 21.0, 0.01)
	k.sol_box(24.2, 0.0, 18.9, 28.4, 1.6, 20.9)
	for i in 4:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(24.9 + 2.8 * (i % 2), 0.20, 18.86 + 2.08 * (i / 2))))
		k.lathe("maho", PackedVector2Array([v2(0.0, -0.06), v2(0.26, -0.06), v2(0.26, 0.06), v2(0.0, 0.06)]), 18)
		k.pop()
	k.put(Regalia.peacock(k), Transform3D(Basis(Vector3.UP, -PI * 0.5).scaled(Vector3.ONE * 1.95), Vector3(25.4, 0.40, 19.9)))
	z.thing({"id": "shed.peacock", "p": Vector3(24.4, 2.2, 19.9), "kind": "look", "reach": 3.4})


## 6: the moon of paper, asleep; in front of it turnips
static func _moon(z: Node3D, k: Cd, rng: RandomNumberGenerator) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10) * Basis(Vector3.RIGHT, -0.08), Vector3(28.6, 2.72, 25.9)))
	var rows: Array = []
	for j in 8:
		var r := 2.36 * cos(j / 7.0 * PI * 0.5)
		var row := PackedVector3Array()
		for i in 49:
			var a := TAU * i / 48.0
			row.append(Vector3(cos(a) * r, sin(a) * r, 0.30 * sin(j / 7.0 * PI * 0.5)))
		rows.append(row)
	k.sheet("pp.#efe9da", rows, true, 1.0)
	k.tube("lath", _wheel_line(2.38), 0.045, 6)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0.10)))
	SnFace.draw(k, "pp.#f6f1e6", 1.72, 0.72, 34, 48)
	k.pop()
	for i in 24:      # rays of gilt lath
		var a := TAU * (i + 0.5) / 24.0
		var o := Vector3(cos(a), sin(a), 0)
		var s := Vector3(-o.y, o.x, 0) * 0.11
		if o.y < -0.72:
			continue
		k.face("gilt.2" if i % 2 else "pp.#7a9cc4", PackedVector3Array([o * 2.36 - s, o * 2.36 + s, o * (2.62 if i % 2 else 2.52)]), Vector3.BACK)
	k.pop()
	k.sol_box(28.2, 0.0, 23.6, 29.4, 5.0, 28.2)
	# turnips, a hill of them behind a board
	k.bx("plank", 23.3, 0.0, 23.5, 23.38, 0.72, 27.9, 0.01, "b")
	var cr := Vector3(25.0, 0.0, 25.7)
	var hill: Array = []
	for j in 8:
		var t := j / 7.0
		var row := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			var q := 1.0 - t
			row.append(cr + Vector3(cos(a) * 1.55 * q, 1.05 * (1.0 - q * q) - 0.03, sin(a) * 2.0 * q))
		hill.append(row)
	k.sheet("pt.#6b3a56", hill, true, -1.0)
	var tn := k.piece("turnip", 40.0)
	tn.lathe("pt.#f0e2cc", PackedVector2Array([v2(0.0, -0.135), v2(0.010, -0.115), v2(0.045, -0.092), v2(0.092, -0.048), v2(0.116, 0.0), v2(0.119, 0.018)]), 16)
	tn.lathe("pt.#d9a0b4", PackedVector2Array([v2(0.119, 0.018), v2(0.118, 0.034)]), 16)
	tn.lathe("pt.#93406f", PackedVector2Array([v2(0.118, 0.034), v2(0.106, 0.066), v2(0.074, 0.094), v2(0.030, 0.104), v2(0.0, 0.100)]), 16)
	for i in 3:      # their greens, cut short
		tn.tube("pt.#6f8f3a", PackedVector3Array([Vector3(cos(i * 2.1) * 0.012, 0.095, sin(i * 2.1) * 0.012), Vector3(cos(i * 2.1) * 0.026, 0.145, sin(i * 2.1) * 0.026)]), [0.010, 0.007], 5, true)
	for i in 190:
		var a := TAU * i * 0.381966
		var d := sqrt((i + 0.5) / 190.0)
		var p := cr + Vector3(cos(a) * 1.6 * d, 1.05 * (1.0 - d * d) + 0.02, sin(a) * 2.05 * d)
		k.put("turnip", Transform3D(Basis(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized(), rng.randf_range(0, 2.6)).scaled(Vector3.ONE * rng.randf_range(0.8, 1.25)), p))
	k.sol_cyl(cr, 1.5, 0.8)
	z.omni(Vector3(26.8, 1.6, 25.8), Color(0.86, 0.90, 1.0), 0.9, 6.0, EVE)
	z.thing({"id": "shed.moon", "p": Vector3(27.6, 2.7, 25.8), "kind": "look", "reach": 5.0})


static func _wheel_line(r: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in 49:
		out.append(Vector3(cos(TAU * i / 48.0) * r, sin(TAU * i / 48.0) * r, 0.0))
	return out


## 7: a hand, let down on its strings with its palm open; sacks and bales under it
static func _hand(z: Node3D, k: Cd, rng: RandomNumberGenerator) -> void:
	var c := Vector3(26.4, 3.35, 31.5)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2) * Basis(Vector3.RIGHT, 0.55), c))      # its palm to the yard and down
	k.push(Transform3D(Basis.from_scale(Vector3(0.62, 0.74, 0.24)), Vector3.ZERO))
	k.ball("wo.#e8b48c", Vector3.ZERO, 1.0, 22, 1.0)
	k.pop()
	var tips: Array = []
	for q: Array in [[-0.45, 0.45, -0.20, [0.34, 0.27, 0.20]], [-0.16, 0.62, -0.05, [0.42, 0.33, 0.24]], [0.14, 0.62, 0.05, [0.40, 0.31, 0.23]], [0.41, 0.48, 0.22, [0.31, 0.24, 0.18]]]:
		var p := Vector3(q[0], q[1], 0.0)
		var a: float = q[2]
		var bend := 0.10
		for l: float in q[3]:
			var way := Vector3(sin(a) * cos(bend), cos(a) * cos(bend), sin(bend))
			var e := p + way * l
			k.tube("wo.#e8b48c", PackedVector3Array([p + way * 0.03, p.lerp(e, 0.5), e - way * 0.02]), [0.125, 0.135, 0.120], 12, true)
			k.ball("lq.cr", e, 0.085, 10)      # (jointed with red wooden balls)
			p = e
			bend += 0.42
		tips.append(p)
	var th := PackedVector3Array([Vector3(-0.50, -0.20, 0.05), Vector3(-0.86, 0.06, 0.14), Vector3(-0.98, 0.36, 0.30)])
	k.tube("wo.#e8b48c", th, [0.17, 0.15, 0.11], 12, true)
	k.ball("lq.cr", th[1], 0.10, 10)
	tips.append(th[2])
	# a painted eye in the palm; a cuff of crimson with a gilt hem, empty
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.02, 0.0, 0.225)))
	k.lathe_z("gz.wh", Vector3.ZERO, 0.24, 0.03, 24)
	k.lathe_z("gz.tq", Vector3(0, 0, 0.03), 0.15, 0.02, 20)
	k.lathe_z("obs", Vector3(0, 0, 0.05), 0.07, 0.015, 16)
	k.pop()
	var cuff: Array = []
	for j in 7:
		var t := j / 6.0
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			var w := lerpf(0.44, 0.92, t) * (1.0 + 0.06 * t * sin(a * 7.0))
			row.append(Vector3(cos(a) * w, -0.55 - 1.25 * t, sin(a) * w * 0.62))
		cuff.append(row)
	k.sheet("vt.cr", cuff, true, -1.0, true)
	k.pop()
	var fr := Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.2) * Basis(Vector3.RIGHT, 0.55), c)
	var bar := c + Vector3(-0.2, 3.35, 0.0)
	k.tube("lq.cr", PackedVector3Array([bar - Vector3(0.0, 0, 1.1), bar + Vector3(0.0, 0, 1.1)]), 0.05, 7, true)
	for i in tips.size():
		k.tube("rope", PackedVector3Array([fr * (tips[i] as Vector3), bar + Vector3(0, 0, -1.0 + 0.5 * i)]), 0.009, 4)
	k.tube("rope", PackedVector3Array([fr * Vector3(0, -0.5, -0.2), bar + Vector3(0.9, 0.15, 0)]), 0.012, 4)
	for i in 14:
		k.put(sack(k, [3, 0, 1, 0, 2][i % 5]), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(24.2 + 1.05 * (i % 5) + rng.randf_range(-0.12, 0.12), 0.0, 29.9 + 1.15 * (i / 5) + rng.randf_range(-0.12, 0.12))))
	k.sol_box(23.8, 0.0, 29.6, 29.0, 0.7, 32.8)
	z.thing({"id": "shed.hand", "p": c, "kind": "look", "reach": 4.0})


## 8: the damsel's visionary, as the masque had him: his flashing eyes, his floating hair, and nobody behind them
static func _mask(z: Node3D, k: Cd) -> void:
	var c := Vector3(27.4, 3.0, 37.3)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.05) * Basis(Vector3.RIGHT, 0.10), c))
	SnFace.draw(k, "pp.#f2ead8", 1.05, 0.95, 40, 58)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.03)))
	SnFace.draw(k, "lath", 1.05, 0.93, 20, 28)
	k.pop()
	for s: float in [-1.0, 1.0]:      # the eyes are open: two mirrors in rays of gilt
		var ex := s * 0.385 * 1.05
		k.push(Transform3D(Basis(Vector3.UP, s * 0.12), Vector3(ex, 0.14, 0.62)))
		for i in 14:
			var a := TAU * i / 14.0
			var o := Vector3(cos(a), sin(a) * 0.86, 0)
			k.face("gilt", PackedVector3Array([o * 0.20 + Vector3(-o.y, o.x, 0) * 0.045, o * 0.20 - Vector3(-o.y, o.x, 0) * 0.045, o * 0.36 + Vector3(0, 0, -0.03)]), Vector3.BACK)
		k.lathe_z("gz.wh", Vector3(0, 0, -0.06), 0.225, 0.075, 24)
		k.lathe_z("gz.cr", Vector3(0, 0, 0.015), 0.155, 0.02, 22)
		k.lathe_z("mi.g", Vector3(0, 0, 0.035), 0.105, 0.014, 20)
		k.pop()
	k.tube("lq.cr", PackedVector3Array([Vector3(-0.34, -0.66, 0.66), Vector3(-0.15, -0.60, 0.80), Vector3(0, -0.63, 0.83), Vector3(0.15, -0.60, 0.80), Vector3(0.34, -0.66, 0.66)]), 0.045, 7, true)
	# the hair: sixty locks of silk drawn up and out, each to its own thread
	var ends: Array = []
	for i in 58:
		var u := (i + 0.5) / 58.0
		var a := lerpf(-0.62, PI + 0.62, u)
		var root := Vector3(cos(a) * 0.86, 0.10 + sin(a) * 1.18, 0.10)
		var out := Vector3(cos(a), sin(a) * 0.9 + 0.25, -0.25 + 0.35 * sin(i * 2.4)).normalized()
		var l := 1.15 + 0.75 * absf(sin(i * 1.7))
		var side := out.cross(Vector3.BACK).normalized()
		var pts := PackedVector3Array()
		for j in 8:
			var t := j / 7.0
			pts.append(root + out * l * t + side * 0.20 * sin(t * 6.5 + i) * t + Vector3(0, 0.20 * t * t, 0))
		k.tube(["sk.bk", "sk.#2a1840", "sk.#40203a"][i % 3], pts, [0.040, 0.046, 0.044, 0.038, 0.030, 0.022, 0.014, 0.005], 5)
		if i % 2 == 0:
			ends.append(pts[7])
	k.pop()
	var fr := Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.05) * Basis(Vector3.RIGHT, 0.10), c)
	for e: Vector3 in ends:
		var p := fr * e
		var q := Vector3(clampf(p.x, X1 + 0.5, X2 - 0.5), 0.0, clampf(p.z, mid(8) - 2.6, mid(8) + 2.6))
		k.tube("rope", PackedVector3Array([p, Vector3(q.x, over(q.x, q.z, (X1 + X2) * 0.5, mid(8)) - 0.04, q.z)]), 0.004, 3)
	k.tube("lq.bk", PackedVector3Array([c + Vector3(0.55, -1.4, 0), Vector3(c.x + 0.6, 0.0, c.z)]), 0.05, 8, true)
	k.bx("lq.bk", c.x + 0.2, 0.0, c.z - 0.5, c.x + 1.0, 0.10, c.z + 0.5, 0.02, "b")
	z.spot(Vector3(23.4, 5.6, 37.3), c, Color(0.95, 0.96, 1.0), 6.0, 7.0, 26.0, {"role": "day", "nogi": true, "size": 0.2, "fog": 0.0})
	z.omni(Vector3(24.8, 1.2, 37.3), WARM, 1.2, 6.0, EVE)
	z.thing({"id": "shed.mask", "p": c, "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the workshops
const DEEP := -17.0
const OPEN := -10.6


static func _shops(z: Node3D, k: Cd) -> void:
	var ops: Array = []
	for j in 4:      # (the east side runs south: x from its middle, -7.85)
		ops.append({"x": -21.4 + 9.0 * j + 7.85, "w": 7.9, "h": 4.7, "head": "flat", "orders": [[0.20, -0.06, "maho"]], "rev": "maho", "sill": "", "deep": 0.42, "door": true})
	Shell.block(z, Cd.rect2(-29.8, -25.9, OPEN, 10.2), 0.0, 6.4, SHOPS, {1: ops}, {"gold": "", "behind": false, "skip": [0, 2], "hole": [], "solid": false})
	k.sol_box(-29.8, 0.0, -25.9, DEEP, 6.4, 10.2)
	for j in 5:
		var w := -25.9 + 9.03 * j
		k.sol_box(DEEP, 0.0, w - 0.55, OPEN + 0.1, 6.4, w + 0.55)
	Roofs.life(z, Rect2(-29.0, -25.1, 17.6, 34.4), 5.8, 33, {"kinds": ["dry", "line", "shade", "pots", "chim", "birds"], "fill": 0.6})
	var walls := ["pt.#7fa39a", "pt.#c4573a", "pt.#d9b45c", "pt.#8a9f6a"]
	for j in 4:
		var c := -21.4 + 9.0 * j
		var a := c - 3.95
		var b := c + 3.95
		k.flat("plank", Cd.rect2(DEEP, a, OPEN + 0.02, b), 0.016, true)
		for q: Array in [[v2(DEEP, a), v2(DEEP, b), v2(0, c)], [v2(DEEP, a), v2(OPEN - 0.38, a), v2(-14, c)], [v2(DEEP, b), v2(OPEN - 0.38, b), v2(-14, c)]]:
			var L := k.on_wall(q[0], q[1], q[2], 0.0)
			k.skin(walls[j], 0.0, L, 1.25, 5.05, [])
			k.skin("pt.#ece5d6", 0.0, L, 0.0, 1.25, [], 0.02)
			k.bx("maho", 0.0, 1.22, 0.0, L, 1.32, 0.05, 0.01, "ew")
			k.pop()
		k.flat("plank", Cd.rect2(DEEP, a, OPEN - 0.36, b), 5.05, false)
		for i in 5:
			k.bx("maho", DEEP, 4.78, a + 0.75 + 1.6 * i - 0.09, OPEN - 0.38, 5.05, a + 0.75 + 1.6 * i + 0.09, 0.015, "tew")
		z.omni(Vector3(-13.6, 3.6, c), WARM, 1.6, 8.0, {"role": "eve", "by": 0.35, "nogi": true})
		k.put(Parts.glass_lamp(k, 1.0, 1.2, "g.amber", "iron"), Transform3D(Basis.IDENTITY, Vector3(-13.6, 4.78, c)))
	z.probe(Vector3(-13.7, 2.5, -7.9), Vector3(6.9, 5.4, 36.6), {"interior": true, "box": true, "ambc": Color(0.78, 0.80, 0.86), "ambe": 0.46, "off": Vector3(1.0, 0.2, 0.6)})
	_glaziers(z, k, -21.4)
	_birds(z, k, -12.4)
	_laths(z, k, -3.4)
	_wrights(z, k, 5.6)


## a shop as Sets wants a room: 0 the wall to the north, 2 to the south, 3 the back
static func _shop(c: float) -> Dictionary:
	return {"poly": Cd.rect2(DEEP, c - 3.93, OPEN - 0.38, c + 3.93), "c": v2((DEEP + OPEN) * 0.5, c), "y": 0.016, "h": 4.8}


## a board on two brackets, x along it, and n things on it, each made where it stands
static func _board(k: Cd, l: float, y: float, n: int, what: Callable, d := 0.26) -> void:
	k.bx("maho", -l * 0.5, y - 0.035, 0.0, l * 0.5, y, d, 0.006)
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(s * l * 0.38, y - 0.03, d * 0.9), Vector3(s * l * 0.38, y - 0.24, 0.02)]), 0.010, 5, true)
	for i in n:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-l * 0.5 + l * (i + 0.5) / n, y, d * 0.52)))
		what.call(i)
		k.pop()


## blown glass: a bottle, a flask, a bowl, a bird that is not finished
static func _blown(k: Cd, hue: String, form: int) -> String:
	var nm := "blown_%s_%d" % [hue, form]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	match form:
		0:
			p.lathe("ln." + hue, PackedVector2Array([v2(0.0, 0.0), v2(0.060, 0.0), v2(0.075, 0.05), v2(0.070, 0.13), v2(0.028, 0.20), v2(0.022, 0.31), v2(0.034, 0.325)]), 16)
		1:
			p.lathe("ln." + hue, PackedVector2Array([v2(0.0, 0.0), v2(0.045, 0.004), v2(0.095, 0.06), v2(0.100, 0.11), v2(0.070, 0.17), v2(0.020, 0.205), v2(0.018, 0.27), v2(0.030, 0.285)]), 18)
		2:
			p.lathe("ln." + hue, PackedVector2Array([v2(0.0, 0.0), v2(0.040, 0.0), v2(0.036, 0.02), v2(0.090, 0.07), v2(0.115, 0.13), v2(0.112, 0.135), v2(0.080, 0.08), v2(0.0, 0.05)]), 18)
		_:
			p.lathe("ln." + hue, PackedVector2Array([v2(0.0, 0.0), v2(0.030, 0.0), v2(0.026, 0.12), v2(0.050, 0.18), v2(0.030, 0.27), v2(0.046, 0.33), v2(0.018, 0.42), v2(0.0, 0.44)]), 14)
	return nm


## a mask of paper, painted: whoever is wanted at a feast. Faces +z, about half a metre high
static func paper_face(k: Cd, hue: String, eye: String, kind: int) -> String:
	var nm := "paper_face_%s_%s_%d" % [hue.replace(".", "_"), eye, kind]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var hw := 0.235
	var dp := 0.24
	SnFace.draw(p, hue, hw, dp, 22, 30)
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 0.36 * hw, 0.13 * hw, maxf(SnFace.z(s * 0.36, 0.13), 0.0) * dp + 0.012)
		p.push(Transform3D(Basis(Vector3.UP, s * 0.30), e))
		p.lathe_z("pt.wh", Vector3.ZERO, 0.052, 0.008, 18)
		p.lathe_z(eye, Vector3(0, 0, 0.008), 0.034, 0.005, 16)
		p.lathe_z("pt.bk", Vector3(0, 0, 0.013), 0.016, 0.004, 12)
		p.pop()
		if kind == 1:      # horns
			p.tube("gz.go", PackedVector3Array([Vector3(s * 0.14, 0.27, 0.02), Vector3(s * 0.24, 0.38, 0.03), Vector3(s * 0.22, 0.52, 0.06)]), [0.032, 0.024, 0.004], 8, true)
		elif kind == 2:      # a bird's crest, or tusks
			p.tube("cal", PackedVector3Array([Vector3(s * 0.07, -0.16, 0.20), Vector3(s * 0.10, -0.13, 0.26), Vector3(s * 0.10, -0.06, 0.27)]), [0.015, 0.012, 0.002], 6, true)
	var lip := PackedVector3Array()
	var up := PackedVector3Array()
	for i in 9:
		var x := (i / 4.0 - 1.0) * 0.30
		var y := -0.56 - 0.05 * cos(x * 5.0)
		lip.append(Vector3(x * hw, y * hw, maxf(SnFace.z(x, y), 0.0) * dp + 0.008))
		up.append(Vector3(0, 0, 1))
	p.strap("pt.cr" if hue != "pp.#c2453a" else "pt.go", lip, up, 0.026, 0.008, 0.004)
	if kind == 0:
		for i in 9:      # rays over the forehead
			var a := (i - 4) * 0.21
			p.tube("gilt.2", PackedVector3Array([Vector3(sin(a) * 0.22, 0.10 + cos(a) * 0.20, 0.0), Vector3(sin(a) * 0.36, 0.10 + cos(a) * 0.36, 0.0)]), [0.016, 0.004], 5, true)
	return nm


static func _bench(z: Node3D, x: float, w: float, turn: float, n := 1) -> void:
	Rooms.furnish(z, {"c": v2(x, w), "y": 0.016}, [["xanadu_common_workbench", 0.0, 0.0, turn]])


static func _glaziers(z: Node3D, k: Cd, c: float) -> void:
	# a window for somebody, on its easel, with the day behind it
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - 0.35) * Basis(Vector3.RIGHT, -0.12), Vector3(-15.0, 0.0, c - 1.3)))
	k.lathe_z("maho", Vector3(0, 1.75, -0.10), 1.32, 0.08, 48)
	k.plate("gl.star", Cd.ring(48, 1.22, v2(0, 1.75)), 0.0, {"pic": true})
	k.mould("gilt", Cd.moved(Cd.ring(48, 1.24, Vector2.ZERO), v2(0, 1.75)), Cd.prof_flat(0.0, 0.09, 0.05, 0.01), true)
	for s: float in [-1.0, 1.0]:
		k.tube("maho", PackedVector3Array([Vector3(s * 0.9, 0.0, 0.10), Vector3(s * 0.5, 3.2, -0.14)]), 0.045, 7, true)
	k.bx("maho", -1.2, 0.42, -0.02, 1.2, 0.52, 0.16, 0.01)
	k.pop()
	z.area(Vector3(-15.6, 1.75, c - 1.5), Vector3(0.94, 0, 0.34), 2.2, 2.2, Color(1.0, 0.86, 0.66), 0.7, 6.0, {"role": "day", "gi": 0.0, "nogi": true, "spec": 0.4})
	# sheets of every colour on edge in a rack
	var hues := ["cr", "sf", "or", "go", "li", "gr", "em", "tq", "sk", "bl", "vi", "mg", "pk", "am"]
	k.bx("maho", -16.9, 0.0, c + 0.2, -16.0, 0.12, c + 3.6, 0.01, "b")
	for i in 14:
		var h: String = hues[i] if hues[i] in ["cr", "sf", "go", "gr", "tq", "bl", "vi", "li", "em", "mg", "pk"] else "or"
		var w := c + 0.38 + 0.235 * i
		k.push(Transform3D(Basis(Vector3.UP, 0.04 * sin(i * 3.0)), Vector3(-16.4, 0.12, w)))
		k.bx("ln." + h, -0.40, 0.0, -0.010, 0.36, 0.98 + 0.18 * sin(i * 2.2), 0.010, 0.0)
		k.pop()
		k.tube("maho", PackedVector3Array([Vector3(-16.0, 0.1, w + 0.117), Vector3(-16.0, 1.15, w + 0.117)]), 0.014, 5)
	# the kiln, a beehive with a red mouth
	k.push(Transform3D(Basis.IDENTITY, Vector3(-15.9, 0.0, c - 3.0)))
	k.lathe("brkr", PackedVector2Array([v2(0.94, 0.0), v2(0.96, 0.7), v2(0.84, 1.2), v2(0.55, 1.62), v2(0.30, 1.86), v2(0.26, 5.05)]), 28)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.86, 0.86, 0)))
	k.plate("g.ember", Cd.outline("round", 0.46, 0.36, 8), 0.02)
	k.mould("iron", Cd.outline("round", 0.46, 0.36, 8), Cd.prof_flat(0.0, 0.10, 0.10, 0.02), false)
	k.pop()
	k.pop()
	k.sol_cyl(Vector3(-15.9, 0, c - 3.0), 0.96, 2.0)
	z.omni(Vector3(-14.7, 0.95, c - 2.9), Color(1.0, 0.42, 0.14), 1.4, 3.6, {"nogi": true})
	_bench(z, -12.6, c + 2.6, 0.0)
	for i in 9:      # cut pieces lying about on it; stars for the bath on threads
		k.push(Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-13.2 + 0.15 * i, 0.93, c + 2.45 + 0.10 * sin(i * 4.0))))
		k.bx("gz." + ["cr", "tq", "go", "bl", "gr"][i % 5], -0.05, 0.0, -0.035, 0.05, 0.006, 0.035, 0.0)
		k.pop()
	for i in 7:
		k.put(Parts.star_lamp(k, 0.15 + 0.03 * (i % 3), 0.55 + 0.22 * (i % 4), ["g.amber", "g.rose", "g.sky"][i % 3], "iron"), Transform3D(Basis(Vector3.UP, i), Vector3(-11.9 + 0.06 * i, 4.78, c - 3.1 + 0.62 * i)))
	var r := _shop(c)
	var hue := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
	for y: float in [1.62, 2.18, 2.74]:      # what has been blown, by the kiln's side and over the bench; the sun or the lamp in all of it
		Sets.on(z, r, 0, func(_l: float) -> void:
			k.push(Transform3D(Basis.IDENTITY, Vector3(1.45, 0, 0)))
			_board(k, 2.7, y, 9, func(i: int) -> void: k.put(_blown(k, hue[(i * 3 + int(y * 10.0)) % 8], (i + int(y * 7.0)) % 4), Transform3D(Basis(Vector3.UP, i), Vector3.ZERO)))
			k.pop())
		Sets.on(z, r, 2, func(_l: float) -> void: _board(k, 4.6, y, 14, func(i: int) -> void: k.put(_blown(k, hue[(i + int(y * 9.0)) % 8], (i * 5 + int(y * 4.0)) % 4), Transform3D(Basis(Vector3.UP, i), Vector3.ZERO))))
	k.tube("iron", PackedVector3Array([Vector3(-14.3, 0.0, c - 2.5), Vector3(-14.75, 0.95, c - 2.75)]), 0.012, 5, true)      # a pipe, with something orange at its end
	k.put(_blown(k, "or", 1) if z.mats.HUES.has("or") else _blown(k, "sf", 1), Transform3D(Basis(Vector3.BACK, 2.7), Vector3(-14.72, 1.02, c - 2.74)))
	k.put(bucket(k, "copp"), Transform3D(Basis.IDENTITY, Vector3(-14.0, 0.0, c - 3.3)))
	z.thing({"id": "shops.glass", "p": Vector3(-14.6, 1.7, c - 1.2), "kind": "look", "reach": 3.0})


static func _birds(z: Node3D, k: Cd, c: float) -> void:
	# the peacock of the next feast, as it is before anybody has painted it
	k.bx("maho", -15.9, 0.0, c - 0.9, -13.6, 0.55, c + 0.9, 0.02, "b")
	k.sol_box(-15.9, 0.0, c - 0.9, -13.6, 1.4, c + 0.9)
	k.put(Regalia.peacock(k, "plank", "lath"), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.35).scaled(Vector3.ONE * 1.12), Vector3(-14.5, 0.55, c)))
	var w8 := k.wheel_part("brass", 12, 0.10)
	for q: Array in [[-1.6, 3.5, 0.62], [-0.62, 4.0, 0.36], [-0.86, 3.0, 0.30], [1.4, 3.6, 0.48], [2.2, 3.1, 0.40], [2.05, 3.98, 0.26], [0.5, 4.2, 0.22]]:
		k.put(w8, Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * float(q[2])), Vector3(-16.86, q[1], c + float(q[0]))))
	var coats := ["gz.cr", "gz.sf", "gz.go", "gz.gr", "gz.tq", "gz.bl", "gz.vi", "gz.wh"]
	for i in 22:      # birds drying on two lines
		var x := -12.0 - 0.7 * (i % 2)
		var w := c - 3.3 + 0.62 * (i / 2)
		k.put(Sets.bird(k, coats[(i * 3) % 8]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.7 * sin(i * 2.0)).scaled(Vector3.ONE * 1.5), Vector3(x, 3.44 - 0.10 * sin(PI * (i / 2) / 10.0), w)))
	for x: float in [-12.0, -12.7]:
		k.tube("rope", PackedVector3Array([Vector3(x, 3.46, c - 3.95), Vector3(x, 3.32, c), Vector3(x, 3.46, c + 3.95)]), 0.007, 4)
	_bench(z, -12.5, c + 3.0, 0.0)
	Rooms.furnish(z, {"c": v2(-16.2, c + 2.7), "y": 0.016}, [["xanadu_common_tool_rack", 0.0, 0.0, 90.0], ["xanadu_common_stool", 1.6, -0.6, 20.0]])
	# an egg as high as a child, one half off: works inside
	k.push(Transform3D(Basis.IDENTITY, Vector3(-12.6, 0.0, c - 2.9)))
	k.lathe("gz.wh", PackedVector2Array([v2(0.0, 0.05), v2(0.22, 0.10), v2(0.40, 0.32), v2(0.46, 0.60), v2(0.44, 0.76), v2(0.41, 0.76), v2(0.42, 0.60), v2(0.36, 0.36)]), 26)
	k.lathe("gilt.2", PackedVector2Array([v2(0.0, 0.0), v2(0.26, 0.0), v2(0.22, 0.08), v2(0.10, 0.12)]), 20)
	k.lathe("brass", PackedVector2Array([v2(0.30, 0.62), v2(0.30, 0.68), v2(0.0, 0.68)]), 24)
	k.put(w8, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.20), Vector3(0.05, 0.70, 0.04)))
	k.put(Sets.bird(k, "gz.sf"), Transform3D(Basis(Vector3.UP, 0.8).scaled(Vector3.ONE * 1.7), Vector3(-0.03, 0.80, -0.02)))
	k.pop()
	k.sol_cyl(Vector3(-12.6, 0, c - 2.9), 0.46, 0.8)
	var r := _shop(c)
	for q: Array in [[1.55, 9], [2.12, 11]]:      # the choir, in the order in which they come in
		Sets.on(z, r, 0, func(_l: float) -> void:
			k.push(Transform3D(Basis.IDENTITY, Vector3(0.7, 0, 0)))
			_board(k, 4.0, q[0], q[1], func(i: int) -> void:
				k.put(Sets.bird(k, coats[(i * 3 + int(q[1])) % 8]) if i % 4 != 3 else w8, Transform3D(Basis(Vector3.UP, 0.5 * sin(i * 2.0)).scaled(Vector3.ONE * (1.35 + 0.25 * sin(i * 1.7) if i % 4 != 3 else 0.12)), Vector3(0, 0.0 if i % 4 != 3 else 0.125, 0))))
			k.pop())
	Sets.shelves(z, r, 2, -2.9, 0.7, 2.3, ["boxes", "scrolls", "books", "jars"], {"d": 0.34})
	for q: Array in [[-13.2, 1.1], [-13.9, 2.3]]:      # cages, for when they learn to
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], 2.55 + 0.2 * float(q[1]) - 0.25, c + 0.9 * float(q[1]) - 0.4)))
		for i in 14:
			var a := TAU * i / 14.0
			var o := Vector3(cos(a), 0, sin(a))
			k.tube("gilt.2", PackedVector3Array([o * 0.24, o * 0.25 + Vector3(0, 0.32, 0), o * 0.16 + Vector3(0, 0.50, 0), Vector3(0, 0.58, 0)]), 0.004, 4)
		k.lathe("gilt.2", PackedVector2Array([v2(0.0, -0.02), v2(0.26, -0.02), v2(0.26, 0.015), v2(0.0, 0.015)]), 18)
		k.tube("rope", PackedVector3Array([Vector3(0, 0.56, 0), Vector3(0, 2.6 - 0.2 * float(q[1]), 0)]), 0.006, 4)
		k.put(Sets.bird(k, "gz.tq" if float(q[1]) > 2.0 else "gz.cr"), Transform3D(Basis(Vector3.UP, 1.3).scaled(Vector3.ONE * 1.3), Vector3(0, 0.015, 0)))
		k.pop()
	z.thing({"id": "shops.birds", "p": Vector3(-14.4, 1.7, c), "kind": "look", "reach": 3.2})


## a giant's head for the feast: laths along the face's own swell, half of it papered; at night there is a lamp in it
static func _laths(z: Node3D, k: Cd, c: float) -> void:
	var hw := 1.42
	var dp := 1.50
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.16), Vector3(-15.6, 2.35, c + 0.3)))
	for i in 15:      # the uprights
		var x := -0.80 + 1.60 * i / 14.0
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		for j in 33:
			var y := -1.27 + 2.52 * j / 32.0
			var e := SnFace.outline(y) * 0.985
			var xx := x * e / 0.86
			pts.append(Vector3(xx * hw, y * hw, maxf(SnFace.z(xx, y), 0.0) * dp))
			nr.append(Vector3(xx * 0.7, 0, 1).normalized())
		k.strap("lath", pts, nr, 0.040, 0.010, 0.004)
	for j in 15:      # and the hoops
		var y := -1.18 + 2.32 * j / 14.0
		var e := SnFace.outline(y) * 0.985
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		for i in 31:
			var x := e * (-1.0 + 2.0 * i / 30.0)
			pts.append(Vector3(x * hw, y * hw, maxf(SnFace.z(x, y), 0.0) * dp - 0.012))
			nr.append(Vector3(x * 0.7, 0, 1).normalized())
		k.strap("lath", pts, nr, 0.034, 0.010, 0.004)
	# the left half has its skin
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.012)))
	SnFace.draw(k, "pp.#e9d7b4", hw, dp, 36, 52, false, 0.02, 0.86)
	k.pop()
	for s: float in [-1.0, 1.0]:      # what will be its headdress, only drawn in cane so far
		k.tube("lath", PackedVector3Array([Vector3(s * 1.0, 1.10, -0.1), Vector3(s * 1.55, 1.65, -0.2), Vector3(s * 1.25, 2.25, -0.2), Vector3(s * 0.45, 2.10, -0.1), Vector3(0, 1.80, 0.0)]), 0.022, 6)
	k.pop()
	for w: float in [-1.0, 1.0]:
		k.tube("maho", PackedVector3Array([Vector3(-15.9, 0.0, c + 0.3 + w * 1.0), Vector3(-15.75, 3.6, c + 0.3 + w * 0.55)]), 0.05, 7, true)
	k.sol_box(-16.6, 0.0, c - 1.0, -14.3, 3.0, c + 1.6)
	z.omni(Vector3(-15.3, 2.4, c + 0.3), Color(1.0, 0.72, 0.42), 2.2, 6.0, {"role": "eve", "by": 0.25, "nogi": true, "shadow": true})
	# paste, papers, canes; a mask or two on the wall
	for i in 11:
		k.push(Transform3D(Basis(Vector3.RIGHT, 0.10 + 0.02 * (i % 3)), Vector3(-12.6 + 0.10 * i, 0.0, c - 3.55)))
		k.lathe("bamb", PackedVector2Array([v2(0.0, 0.0), v2(0.028, 0.0), v2(0.024, 3.4 + 0.3 * (i % 3)), v2(0.0, 3.4 + 0.3 * (i % 3))]), 8)
		k.pop()
	Rooms.furnish(z, {"c": v2(-12.6, c + 2.4), "y": 0.016}, [["xanadu_common_table", 0.0, 0.0, 90.0], ["xanadu_common_stool", -0.9, -0.3, 0.0]])
	for i in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.3 * i), Vector3(-12.75 + 0.05 * i, 0.832 + 0.006 * i, c + 2.1 + 0.16 * i)))
		k.bx("pp." + ["#f0e6cc", "#d9483a", "#f0e6cc", "#2f6d9a", "#f0e6cc"][i], -0.28, 0.0, -0.20, 0.28, 0.004, 0.20, 0.0)
		k.pop()
	k.put(bucket(k, "lq.go"), Transform3D(Basis.IDENTITY, Vector3(-12.6, 0.0, c + 3.4)))
	var papers := ["pp.#c2453a", "pp.#3f9aa0", "pp.#e0b440", "pp.#efe4cc", "pp.#6f9a4a", "pp.#7a4a86", "pp.#e58aa0"]
	var eyes := ["gz.tq", "gz.go", "gz.cr", "gz.gr", "gz.bl"]
	for i in 17:      # everybody else who is expected at the feast, on the back wall and the two beside it
		var wall: int = 3 if i < 9 else (0 if i < 13 else 2)
		Sets.on(z, _shop(c), wall, func(_l: float) -> void:
			var x: float = ([-3.3, -2.5, -1.7, -2.9, -2.1, 1.7, 2.5, 3.3, 2.9][i]) if i < 9 else ([-1.5, -0.6, 0.3, 1.2][(i - 9) % 4])
			var y: float = ([3.65, 3.75, 3.55, 2.75, 2.70, 3.60, 3.75, 3.62, 2.72][i]) if i < 9 else 3.35 + 0.18 * sin(i * 2.4)
			k.put(paper_face(k, papers[(i * 3) % 7], eyes[(i * 2) % 5], i % 3), Transform3D(Basis(Vector3.BACK, 0.10 * sin(i * 3.1)) * Basis.from_scale(Vector3.ONE * (1.0 + 0.16 * sin(i * 1.9))), Vector3(x, y, 0.03))))
	k.tube("rope", PackedVector3Array([Vector3(-11.6, 3.5, c - 3.9), Vector3(-11.6, 3.36, c), Vector3(-11.6, 3.5, c + 3.9)]), 0.006, 4)
	for i in 16:      # strips of paper hung up to dry
		var w := c - 3.4 + 0.45 * i
		var y := 3.46 - 0.10 * sin(PI * (i + 1.0) / 17.0)
		k.panel(papers[(i * 2 + 3) % 7], Vector3(-11.6, y - 0.62 - 0.12 * (i % 3), w - 0.10), Vector3(-11.6, y - 0.62 - 0.12 * (i % 3), w + 0.10), Vector3(-11.6, y, w + 0.10), Vector3(-11.6, y, w - 0.10), Vector3(1, 0, 0), Vector2(0.2, 0.7))
		k.panel(papers[(i * 2 + 3) % 7], Vector3(-11.602, y - 0.62 - 0.12 * (i % 3), w + 0.10), Vector3(-11.602, y - 0.62 - 0.12 * (i % 3), w - 0.10), Vector3(-11.602, y, w - 0.10), Vector3(-11.602, y, w + 0.10), Vector3(-1, 0, 0), Vector2(0.2, 0.7))
	k.put(bucket(k, "copp"), Transform3D(Basis.IDENTITY, Vector3(-13.3, 0.0, c + 3.1)))
	k.put(basket(k, "pp.#efe4cc", 0.34), Transform3D(Basis.IDENTITY, Vector3(-14.0, 0.0, c - 2.9)))
	z.thing({"id": "shops.giant", "p": Vector3(-14.4, 2.0, c), "kind": "look", "reach": 3.6})


static func _wrights(z: Node3D, k: Cd, c: float) -> void:
	# a cart half made, a wheel on its block, hoops, a stack of felloes
	k.put(cart(k, ""), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0, 0.0, c - 1.6)))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0, 0.0, c - 1.6)))
	k.sol_box(-0.95, 0.0, -1.3, 0.95, 1.5, 2.7)
	k.pop()
	k.bx("beam", -13.0, 0.0, c + 1.5, -12.0, 0.62, c + 2.5, 0.04, "b")
	k.sol_box(-13.0, 0.0, c + 1.5, -12.0, 0.8, c + 2.5)
	k.put(k.wheel_part("plank", 10, 0.10), Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * 0.80), Vector3(-12.5, 0.70, c + 2.0)))
	for i in 5:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -0.10 - 0.02 * i), Vector3(-16.7 + 0.05 * i, 0.80, c + 2.9)))
		k.tube("iron", _wheel_line(0.80 - 0.02 * i), 0.022, 6)
		k.pop()
	for i in 4:
		k.put(k.wheel_part("lq.cr" if i % 2 else "plank", 10, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 0.62), Vector3(-16.9, 3.5, c - 2.9 + 1.55 * i)))
	_bench(z, -16.1, c + 1.2, 90.0)
	Rooms.furnish(z, {"c": v2(-11.9, c - 3.2), "y": 0.016}, [["xanadu_common_tool_rack", 0.0, -0.45, 0.0]])
	var r := _shop(c)
	for i in 9:      # ash boards, seasoning
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.13 - 0.008 * i), Vector3(-15.6 + 0.24 * i, 0.0, c - 3.28)))
		k.bx("plank" if i % 3 else "beam", -0.10, 0.0, -0.03, 0.10, 3.2 + 0.35 * sin(i * 2.3), 0.012, 0.004)
		k.pop()
	Sets.on(z, r, 2, func(_l: float) -> void:
		for y: float in [1.55, 2.05]:
			_board(k, 4.4, y, 12, func(i: int) -> void:
				if (i + int(y * 2.0)) % 3 == 0:
					k.lathe("plank", PackedVector2Array([v2(0.0, 0.0), v2(0.075, 0.0), v2(0.11, 0.06), v2(0.11, 0.17), v2(0.075, 0.23), v2(0.0, 0.23)]), 14)
				else:
					var hue: String = ["gz.cr", "gz.go", "gz.tq", "gz.gr", "gz.bl"][i % 5]
					k.lathe("copp", PackedVector2Array([v2(0.0, 0.0), v2(0.085, 0.0), v2(0.095, 0.13), v2(0.090, 0.13), v2(0.082, 0.02)]), 14)
					k.lathe(hue, PackedVector2Array([v2(0.090, 0.105), v2(0.0, 0.108)]), 14)
					k.tube("plank", PackedVector3Array([Vector3(0.0, 0.10, 0.0), Vector3(0.09, 0.27, 0.05)]), 0.007, 5, true)))
	for i in 26:      # shavings
		var a := i * 2.4
		k.push(Transform3D(Basis(Vector3.UP, a * 1.3) * Basis(Vector3.RIGHT, 0.3 * sin(i * 3.0)), Vector3(-13.6 + 1.7 * cos(a) * sqrt(i / 26.0), 0.035, c + 0.4 + 1.9 * sin(a) * sqrt(i / 26.0))))
		k.lathe("straw", PackedVector2Array([v2(0.030, -0.012), v2(0.034, 0.012)]), 9, 0.0, 5.0)
		k.lathe("straw", PackedVector2Array([v2(0.030, 0.012), v2(0.034, -0.012)]), 9, 0.0, 5.0, true)
		k.pop()
	z.thing({"id": "shops.wheel", "p": Vector3(-12.5, 0.9, c + 2.0), "kind": "use", "reach": 2.0})
