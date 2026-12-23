extends RefCounted
## THE SANCTUM'S PARTS (2026-12-23): what is made once and stands in many rooms. Each function makes its part in the kit the first
## time it is asked and gives back its name, so a builder writes `k.put(Parts.lamp(k), k.at(p))`. Origins: at the foot, or at the
## wall for what hangs on one (facing +z, the wall at z = 0). The language is one: stepped plans, grids before curves, a stem and
## a stepped head, glass only as stone that light comes through.

const Kit := preload("res://sanctum/sn_kit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")


static func _hex(r: float, first := 0.0) -> PackedVector2Array:
	return preload("res://sanctum/sn_plan.gd").ngon(6, r, first)


## a standing lamp 2.5 m high: a stepped foot, a fluted stem, a shade of three alabaster steps in a bronze cage
static func lamp(k: Kit, glow := "g.warm", h := 2.5) -> String:
	var nm := "lamp_%s_%d" % [glow.replace(".", ""), int(h * 10)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 90.0)
	p.prism("brz", _hex(0.30), 0.0, 0.06)
	p.prism("brz", _hex(0.23), 0.06, 0.13)
	p.prism("brzb", _hex(0.15), 0.13, 0.24)
	var top := h - 0.62
	p.prism("brz", Kit.cruci(0.042, 0.042, 2, 0.012), 0.24, top, {"top": false})
	for y: float in [0.62, top * 0.55, top - 0.12]:
		p.prism("brass", _hex(0.075), y, y + 0.035, {"bot": true})
	p.prism("brz", _hex(0.13), top, top + 0.05, {"bot": true})
	p.prism(glow, _hex(0.155), top + 0.05, top + 0.27, {"top": false})
	p.prism("brz", _hex(0.185), top + 0.27, top + 0.295, {"bot": true})
	p.prism(glow, _hex(0.115), top + 0.295, top + 0.43, {"top": false})
	p.prism("brz", _hex(0.14), top + 0.43, top + 0.45, {"bot": true})
	p.prism(glow, _hex(0.07), top + 0.45, top + 0.54)
	p.prism("brass", _hex(0.02), top + 0.54, top + 0.62)
	for j in 6:
		var a := TAU * j / 6.0
		p.bx("brz", cos(a) * 0.162 - 0.009, top + 0.05, sin(a) * 0.162 - 0.009, cos(a) * 0.162 + 0.009, top + 0.27, sin(a) * 0.162 + 0.009)
	p.sol_cyl(Vector3.ZERO, 0.2, h)
	return nm


## a wall lamp, 0.9 m high, the wall at z = 0
static func sconce(k: Kit, glow := "g.warm") -> String:
	var nm := "sconce_" + glow.replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 80.0)
	p.bx("brz", -0.13, 0.0, 0.0, 0.13, 0.95, 0.03, 0.008, "n")
	p.bx("brz", -0.08, -0.12, 0.0, 0.08, 1.12, 0.045, 0.008, "n")
	var half := func(r: float, y0: float, y1: float, key: String) -> void:
		var o := PackedVector2Array()
		for j in 7:
			var a := PI * j / 6.0
			o.append(Vector2(cos(a) * r, 0.03 + sin(a) * r))
		p.prism(key, o, y0, y1, {"bot": true})
	half.call(0.15, 0.14, 0.17, "brz")
	half.call(0.13, 0.17, 0.44, glow)
	half.call(0.16, 0.44, 0.465, "brz")
	half.call(0.10, 0.465, 0.64, glow)
	half.call(0.13, 0.64, 0.66, "brz")
	half.call(0.07, 0.66, 0.78, glow)
	half.call(0.09, 0.78, 0.80, "brz")
	for j in range(1, 6):
		var a := PI * j / 6.0
		p.bx("brz", cos(a) * 0.137 - 0.006, 0.17, 0.03 + sin(a) * 0.137 - 0.006, cos(a) * 0.137 + 0.006, 0.44, 0.03 + sin(a) * 0.137 + 0.006)
	return nm


## a hanging lantern: hexagonal, stepped above and below, the origin at its ceiling; drop: how far its middle hangs
static func pendant(k: Kit, drop := 4.0, r := 0.6, glow := "g.warm") -> String:
	var nm := "pendant_%d_%d_%s" % [int(drop * 10), int(r * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.prism("brz", _hex(r * 0.3), -0.12, 0.0, {"bot": true})
	p.tube("brz", PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0, y + r * 1.5, 0)]), 0.025, 6)
	for s: Array in [[1.0, -0.75, 0.75], [0.72, 0.8, 1.1], [0.42, 1.14, 1.36], [0.72, -1.1, -0.8], [0.42, -1.36, -1.14]]:
		var rr: float = r * float(s[0])
		var y0: float = y + r * float(s[1])
		var y1: float = y + r * float(s[2])
		p.prism(glow, _hex(rr * 0.94), y0, y1, {"top": false})
		p.prism("brz", _hex(rr * 1.04), y0 - r * 0.045, y0, {"bot": true})
		p.prism("brz", _hex(rr * 1.04), y1, y1 + r * 0.045, {"bot": true})
		for j in 6:
			var a := TAU * j / 6.0
			var c := Vector3(cos(a) * rr * 0.97, 0, sin(a) * rr * 0.97)
			p.bx("brz", c.x - 0.022, y0, c.z - 0.022, c.x + 0.022, y1, c.z + 0.022, 0.0, "tb")
			if float(s[0]) == 1.0:
				var c2 := Vector3(cos(a + PI / 6.0) * rr * 0.83, 0, sin(a + PI / 6.0) * rr * 0.83)
				p.push(Transform3D(Basis(Vector3.UP, -(a + PI / 6.0)), c2))
				p.bx("brz", -0.01, y0, -0.012, 0.012, y1, 0.012, 0.0, "tb")
				p.bx("brz", -0.01, y - 0.012, -rr * 0.46, 0.012, y + 0.012, rr * 0.46, 0.0)
				p.pop()
	p.prism("brass", _hex(r * 0.1), y - r * 1.62, y - r * 1.4, {"bot": true})
	return nm


## a green-shaded desk lamp, 0.46 m
static func desk_lamp(k: Kit) -> String:
	if k.has_part("desk_lamp"):
		return "desk_lamp"
	var p := k.part("desk_lamp", 45.0)
	p.prism("brass", _hex(0.09), 0.0, 0.025)
	p.tube("brass", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 0.33, 0)]), 0.011, 6)
	p.bx("brass", -0.17, 0.325, -0.012, 0.17, 0.345, 0.012)
	var o := PackedVector2Array([Vector2(0.10, 0.34), Vector2(0.10, 0.37), Vector2(0.07, 0.40), Vector2(0.07, 0.43), Vector2(0.03, 0.45)])
	for s in [1.0, -1.0]:
		for j in o.size() - 1:
			p.quad("g.shade", Vector3(-0.19, o[j].y, o[j].x * s), Vector3(0.19, o[j].y, o[j].x * s), Vector3(0.19, o[j + 1].y, o[j + 1].x * s), Vector3(-0.19, o[j + 1].y, o[j + 1].x * s), Vector3(0, 0.4, s))
	p.bx("brass", -0.19, 0.448, -0.032, 0.19, 0.458, 0.032)
	p.quad("g.warm", Vector3(-0.18, 0.338, -0.09), Vector3(0.18, 0.338, -0.09), Vector3(0.18, 0.338, 0.09), Vector3(-0.18, 0.338, 0.09), Vector3.DOWN)
	return "desk_lamp"


## a length of rail (w along x, middle at 0): posts, a rail one can lean on, a grid with a stepped figure in it
static func rail(k: Kit, w := 2.0, key := "brz") -> String:
	var nm := "rail_%d_%s" % [int(w * 100), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 140.0)
	p.bx(key, -w * 0.5, 0.0, -0.05, -w * 0.5 + 0.08, 1.02, 0.05, 0.008, "b")
	p.bx("brass", -w * 0.5 - 0.005, 1.0, -0.075, w * 0.5 + 0.005, 1.055, 0.075, 0.012, "ew")
	p.bx(key, -w * 0.5, 0.06, -0.02, w * 0.5, 0.10, 0.02, 0.0, "ew")
	p.bx(key, -w * 0.5, 0.93, -0.02, w * 0.5, 0.96, 0.02, 0.0, "ew")
	# the figure is where the bars change direction: uprights, and inside a stepped lozenge the slats of a closed eye. Every slat ends on
	# an upright, so it reads as one drawing from across the well and would hold if it were made
	var m := maxi(2, int(roundf(w / 0.50)))      # uprights to either side of the middle
	var g := w * 0.5 / m
	var up := func(j: int) -> float: return 0.36 * (1.0 - (absi(j) - 1.0) / (m - 1.0)) if j != 0 else 0.36      # half the figure's height from the (j-1)th upright to the jth
	for j in range(1 - m, m):
		if j == 0:
			continue
		var cut: float = up.call(absi(j) + 1) if absi(j) + 1 < m else 0.0
		for seg: Array in ([[0.10, 0.93]] if cut <= 0.01 else [[0.10, 0.515 - cut], [0.515 + cut, 0.93]]):
			p.bx(key, j * g - 0.009, seg[0], -0.009, j * g + 0.009, seg[1], 0.009, 0.0, "tb")
	for q in range(1, 7):
		var dy := 0.06 * q
		var hw := g
		for j in range(1, m):
			if float(up.call(j)) >= dy - 0.001:
				hw = j * g
		for sy: float in [-1.0, 1.0]:
			p.bx(key, -hw - 0.009, 0.515 + sy * dy - 0.007, -0.012, hw + 0.009, 0.515 + sy * dy + 0.007, 0.012)
	p.bx("brass", -(m - 1) * g, 0.499, -0.020, (m - 1) * g, 0.531, 0.020)
	p.sol_box(-w * 0.5, 0.0, -0.08, w * 0.5, 1.1, 0.08)
	return nm


## rails from a to b at height y, as many lengths as fit, a last post
static func rails(k: Kit, a: Vector2, b: Vector2, y: float, w := 2.0, key := "brz") -> void:
	var d := b - a
	var L := d.length()
	var n := maxi(1, int(roundf(L / w)))
	var nm := rail(k, snappedf(L / n, 0.01), key)
	var yaw := atan2(-d.y, d.x)
	for j in n:
		var c := a + d * ((j + 0.5) / n)
		k.put(nm, Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, y, c.y)))
	k.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(b.x, y, b.y)))
	k.bx(key, -0.08, 0.0, -0.05, 0.0, 1.02, 0.05, 0.008, "b")
	k.pop()


## a stone bench w long, two stepped feet
static func bench(k: Kit, w := 2.2, top := "blk", foot := "ash") -> String:
	var nm := "bench_%d_%s" % [int(w * 10), top]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 90.0)
	p.bx(top, -w * 0.5, 0.40, -0.26, w * 0.5, 0.50, 0.26, 0.018)
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 - 0.34)
		p.bx(foot, x - 0.17, 0.0, -0.20, x + 0.17, 0.30, 0.20, 0.012, "b")
		p.bx(foot, x - 0.23, 0.30, -0.23, x + 0.23, 0.40, 0.23, 0.010, "t")
	p.sol_box(-w * 0.5, 0.0, -0.26, w * 0.5, 0.5, 0.26)
	return nm


# ------------------------------------------------------------------ the face
## the height of the closed-eyed face at (x, y), x -1..1 its width, y -1.3 (chin) .. 1.25 (brow line of the crown)
static func face_z(x: float, y: float) -> float:
	var ax := absf(x)
	var r := 1.0 - pow(ax / 0.86, 2.3) - pow(absf(y + 0.02) / 1.30, 2.6)
	if r < 0.0:
		return -1.0
	var z := pow(r, 0.42) * 0.58
	var nose := clampf((0.42 - y) / 0.62, 0.0, 1.0) * smoothstep(-0.30, -0.18, y)
	z += 0.30 * nose * exp(-pow(ax / (0.085 + 0.055 * nose), 2.0))
	z += 0.05 * exp(-pow((ax - 0.11) / 0.06, 2.0) - pow((y + 0.17) / 0.07, 2.0))
	z += 0.085 * exp(-pow((y - 0.47 + 0.10 * ax * ax) / 0.075, 2.0)) * smoothstep(0.78, 0.5, ax)
	z -= 0.11 * exp(-pow((ax - 0.36) / 0.24, 2.0) - pow((y - 0.25) / 0.14, 2.0))
	z += 0.105 * exp(-pow((ax - 0.36) / 0.20, 2.0) - pow((y - 0.215) / 0.085, 2.0))
	var lid := 0.155 - 0.035 * (1.0 - pow((ax - 0.36) / 0.25, 2.0))
	z -= 0.055 * exp(-pow((y - lid) / 0.017, 2.0)) * smoothstep(0.27, 0.2, absf(ax - 0.36))
	z += 0.07 * exp(-pow((ax - 0.50) / 0.17, 2.0) - pow((y + 0.10) / 0.17, 2.0))
	z += 0.075 * exp(-pow(ax / 0.20, 2.0) - pow((y + 0.50) / 0.05, 2.0))
	z += 0.080 * exp(-pow(ax / 0.17, 2.0) - pow((y + 0.625) / 0.055, 2.0))
	z -= 0.045 * exp(-pow((y + 0.562 - 0.02 * ax) / 0.014, 2.0)) * smoothstep(0.30, 0.2, ax)
	z += 0.07 * exp(-pow(ax / 0.24, 2.0) - pow((y + 0.98) / 0.15, 2.0))
	return maxf(z, 0.0)


## the face as a surface: hw its half width, depth its relief, facing +z, its middle at the origin; nx by ny cells;
## flat: faceted, as cut in stone. x0..x1 (of -1..1): a half of it (a door's leaf)
static func face(p: Kit, key: String, hw: float, depth: float, nx := 28, ny := 40, facets := false, x0 := -0.86, x1 := 0.86) -> void:
	var rows: Array = []
	for j in ny + 1:
		var y := -1.30 + 2.56 * j / ny
		var row := PackedVector3Array()
		for i in nx + 1:
			var x := x0 + (x1 - x0) * i / nx
			var z := face_z(x, y)
			if z < 0.0:   # outside: pulled in to the outline, so the edge is clean
				var e := 1.0 - pow(absf(y + 0.02) / 1.30, 2.6)
				x = signf(x) * 0.86 * pow(maxf(e, 0.0), 1.0 / 2.3)
				x = clampf(x, x0, x1)
				z = 0.0
			row.append(Vector3(x * hw, y * hw, z * depth))
		rows.append(row)
	if not facets:
		p.sheet(key, rows, false, 1.0)
		return
	for j in ny:
		for i in nx:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j][i + 1]
			var c: Vector3 = rows[j + 1][i + 1]
			var d: Vector3 = rows[j + 1][i]
			for t: Array in [[a, b, c], [a, c, d]]:
				var n: Vector3 = ((t[1] as Vector3) - t[0]).cross((t[2] as Vector3) - t[0])
				if n.length_squared() < 1e-10:
					continue
				p.face(key, PackedVector3Array(t), n if n.z > 0.0 else -n)


## a mask on its peg, 0.34 m high, the wall at z = 0
static func mask(k: Kit, key := "mask") -> String:
	var nm := "mask_" + key
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 40.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.05)))
	face(p, key, 0.125, 0.13, 16, 24)
	p.pop()
	p.bx("brz", -0.02, -0.02, 0.0, 0.02, 0.02, 0.06)
	return nm


## a head on a stepped plinth, for the ancestor niches: h is the head's height, veil: the face under a cloth
static func bust(k: Kit, key := "brz", veil := false) -> String:
	var nm := "bust_%s_%s" % [key, "v" if veil else "o"]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	p.prism("blk", Kit.cruci(0.30, 0.26, 2, 0.05), 0.0, 0.10)
	if not veil:
		# shoulders in two steps, a collar, a neck; behind them the crown's cloth, coming down wider to the shoulders. (A head on a foot
		# with nothing between the two is an urn, and so is a face laid on a round pot.)
		p.taper(key, Kit.cruci(0.36, 0.19, 2, 0.05), 0.10, Kit.cruci(0.33, 0.165, 2, 0.05), 0.20, {})
		p.taper(key, Kit.cruci(0.30, 0.15, 2, 0.04), 0.20, Kit.cruci(0.20, 0.13, 2, 0.04), 0.275, {})
		p.prism(key, Kit.cruci(0.135, 0.125, 2, 0.03), 0.275, 0.315, {})
		p.lathe(key, PackedVector2Array([Vector2(0.098, 0.30), Vector2(0.090, 0.38), Vector2(0.104, 0.47)]), 14)
		p.taper(key, Plan.rect(-0.285, -0.150, 0.285, -0.055), 0.24, Plan.rect(-0.205, -0.170, 0.205, -0.015), 0.90, {})
		for q in 6:       # its pleats
			for sx: float in [-1.0, 1.0]:
				var x := 0.118 + 0.026 * q
				p.taper(key, Plan.rect(minf(sx * x * 1.10, sx * (x * 1.10 + 0.012)), -0.058, maxf(sx * x * 1.10, sx * (x * 1.10 + 0.012)), -0.040), 0.25, Plan.rect(minf(sx * x * 0.80, sx * (x * 0.80 + 0.010)), -0.02, maxf(sx * x * 0.80, sx * (x * 0.80 + 0.010)), -0.002), 0.86, {})
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.66, 0.02)))
		face(p, key, 0.215, 0.30, 26, 36, true)
		var rows: Array = []      # the back of the head: the face's own outline, carried round behind
		for a in 13:
			var row := PackedVector3Array()
			var y := (-1.28 + 2.52 * a / 12.0)
			var e := maxf(1.0 - pow(absf(y + 0.02) / 1.30, 2.6), 0.0)
			for b in 13:
				var t := PI * b / 12.0
				row.append(Vector3(-cos(t) * 0.86 * pow(e, 1.0 / 2.3) * 0.215, y * 0.215, -sin(t) * 0.80 * pow(e, 0.5) * 0.215))
			rows.append(row)
		p.sheet(key, rows, false, -1.0)
		p.pop()
		# the crown: a band, three steps
		p.prism(key, Kit.cruci(0.205, 0.195, 2, 0.03, Vector2(0, -0.02)), 0.855, 0.90, {"bot": true})
		for q: Array in [[0.185, 0.90, 0.965], [0.142, 0.965, 1.045], [0.090, 1.045, 1.14]]:
			p.prism(key, Kit.cruci(q[0], float(q[0]) * 0.96, 2, 0.03, Vector2(0, -0.02)), q[1], q[2], {"bot": true})
	else:
		p.prism(key, Kit.cruci(0.20, 0.17, 2, 0.04), 0.10, 0.22)
		p.lathe("musl", PackedVector2Array([Vector2(0.27, 0.10), Vector2(0.25, 0.30), Vector2(0.20, 0.52), Vector2(0.215, 0.70), Vector2(0.19, 0.90), Vector2(0.12, 1.02), Vector2(0.0, 1.06)]), 20)
	return nm


## a resident's figure cut in stone or cast (sn_person.gd's, every cloth and the face in one key): 1.8 m, facing +z
static func statue(k: Kit, kind: String, pose: String, key: String, v := 0, lod := 0) -> String:
	var nm := "statue_%s_%s_%s_%d_%d" % [kind, pose, key, v, lod]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 85.0)
	var q: RefCounted = (load("res://sanctum/sn_person.gd") as Script).call("build", kind, pose, v, lod)
	var bufs: Dictionary = (q.get("k") as RefCounted).get("bufs")
	var to: Variant = p.buf(key)
	for mk: String in bufs:
		var b: Variant = bufs[mk]
		var base: int = to.v.size()
		to.v.append_array(b.v)
		to.n.append_array(b.n)
		to.t.append_array(b.t)
		to.u.append_array(b.u)
		for i: int in b.i:
			to.i.append(base + i)
	return nm


# ------------------------------------------------------------------ doors and grids
## one bronze leaf w by h, 0.09 thick, its foot at 0, hinged at x = 0 and running to +x: stepped panels, a grid of studs, a bar to pull
static func leaf(k: Kit, w: float, h: float, key := "brz", mirror := false) -> void:
	var s := -1.0 if mirror else 1.0
	var X := func(x: float) -> float: return x * s
	var b := func(ky: String, xa: float, y0: float, z0: float, xb: float, y1: float, z1: float, ch: float) -> void:
		k.bx(ky, minf(X.call(xa), X.call(xb)), y0, z0, maxf(X.call(xa), X.call(xb)), y1, z1, ch)
	b.call(key, 0.0, 0.0, -0.035, w, h, 0.035, 0.0)
	for f: float in [-1.0, 1.0]:
		var z0 := 0.035 * f
		var z1 := 0.06 * f
		b.call(key, 0.0, 0.0, minf(z0, z1), 0.12, h, maxf(z0, z1), 0.008)
		b.call(key, w - 0.12, 0.0, minf(z0, z1), w, h, maxf(z0, z1), 0.008)
		b.call(key, 0.12, 0.0, minf(z0, z1), w - 0.12, 0.22, maxf(z0, z1), 0.008)
		b.call(key, 0.12, h - 0.16, minf(z0, z1), w - 0.12, h, maxf(z0, z1), 0.008)
		var n := maxi(2, int(h / 1.1))
		for j in n:
			var y0 := 0.22 + (h - 0.38) * j / n
			var y1 := 0.22 + (h - 0.38) * (j + 1) / n
			if j > 0:
				b.call(key, 0.12, y0 - 0.05, minf(z0, z1), w - 0.12, y0 + 0.05, maxf(z0, z1), 0.008)
			for q in 2:
				var g := 0.09 + 0.09 * q
				var z2 := (0.035 + 0.012 * (q + 1)) * f
				b.call("brzb" if q == 0 else key, 0.12 + g, y0 + g + 0.02, minf(z0, z2), w - 0.12 - g, y1 - g - 0.02, maxf(z0, z2), 0.006)
		b.call("brass", w - 0.09, h * 0.30, minf(0.06 * f, 0.13 * f), w - 0.05, h * 0.30 + 0.9, maxf(0.06 * f, 0.13 * f), 0.01)


## a grid of flat bars filling an opening (its outline from the kit's own steps), in a wall's frame: x along, y up, z = 0
static func tracery(k: Kit, key: String, op: Dictionary, nx: int, dy: float, t := 0.05, d := 0.09) -> void:
	var rows: Array = Kit._op_rows(op, 0.0)
	var w: float = op["w"]
	var s: float = op.get("s", 0.0)
	var y0: float = op.get("y", 0.0)
	var y1: float = y0 + float(op["h"])
	var top_at := func(x: float) -> float:
		var y := y0
		for r: Array in rows:
			if absf(x) < float(r[2]):
				y = maxf(y, r[1])
		return y
	for j in range(1, nx):
		var x := -w * 0.5 + w * j / nx
		var y: float = top_at.call(x)
		k.bx(key, s + x - t * 0.5, y0, -d * 0.5, s + x + t * 0.5, y, d * 0.5, 0.0, "tb")
	var y := y0 + dy
	while y < y1 - 0.1:
		var hw := 0.0
		for r: Array in rows:
			if y >= float(r[0]) and y <= float(r[1]):
				hw = r[2]
		if hw > 0.05:
			k.bx(key, s - hw, y - t * 0.4, -d * 0.4, s + hw, y + t * 0.4, d * 0.4, 0.0, "ew")
		y += dy


## a banner w by h hung from a bar at the origin: black cloth, a gold closed-eyed face, a green hem (sn_cloth.gdshader draws it)
static func banner(k: Kit, w: float, h: float, key := "banner") -> void:
	var rows: Array = []
	var ny := 14
	for j in ny + 1:
		var row := PackedVector3Array()
		for i in 9:
			row.append(Vector3(-w * 0.5 + w * i / 8.0, -h * j / ny, 0.05 * sin(i * 1.3) * (0.3 + 0.7 * j / ny)))
		rows.append(row)
	var b := k.buf(key)
	var base := b.u.size()
	k.sheet(key, rows, false, -1.0)
	for j in ny + 1:
		for i in 9:
			b.u[base + j * 9 + i] = Vector2(i / 8.0, float(j) / ny)
	k.tube("brass", PackedVector3Array([Vector3(-w * 0.5 - 0.12, 0, 0), Vector3(w * 0.5 + 0.12, 0, 0)]), 0.03, 8, true)
	k.bx("brass", -w * 0.5, -h - 0.04, -0.02, w * 0.5, -h, 0.02)


# ------------------------------------------------------------------ paper
## a bay of file boxes w by h, 0.42 deep, the wall at z = 0: variant v sets which boxes are where, and which are out
static func shelf(k: Kit, w := 3.0, h := 4.2, v := 0) -> String:
	var nm := "shelf_%d_%d_%d" % [int(w * 10), int(h * 10), v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7001 + v * 97
	p.quad("wood", Vector3(-w * 0.5, 0, 0.02), Vector3(w * 0.5, 0, 0.02), Vector3(w * 0.5, h, 0.02), Vector3(-w * 0.5, h, 0.02), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		p.bx("wood", s * (w * 0.5 - 0.03) - 0.03, 0.0, 0.0, s * (w * 0.5 - 0.03) + 0.03, h, 0.44, 0.006, "bn")
	p.bx("wood", -w * 0.5, 0.0, 0.0, w * 0.5, 0.16, 0.46, 0.006, "bn")
	p.bx("wood", -w * 0.5 - 0.03, h - 0.12, 0.0, w * 0.5 + 0.03, h + 0.04, 0.5, 0.012, "n")
	p.bx("brass", -w * 0.5, h - 0.14, 0.44, w * 0.5, h - 0.12, 0.465)
	var rows := int((h - 0.3) / 0.43)
	var step := (h - 0.3) / rows
	var keys := ["parch", "parch", "velv", "blkc", "musl", "parch", "velv"]
	for r in rows:
		var y := 0.16 + step * r
		if r > 0:
			p.bx("wood", -w * 0.5 + 0.06, y - 0.025, 0.02, w * 0.5 - 0.06, y, 0.40, 0.0, "new")
		var x := -w * 0.5 + 0.07
		while x < w * 0.5 - 0.2:
			var run := rng.randi_range(3, 9)
			var bw := rng.randf_range(0.085, 0.17)
			var bh := rng.randf_range(0.27, step - 0.05)
			var key: String = keys[rng.randi() % keys.size()]
			if rng.randf() < 0.10:
				x += rng.randf_range(0.2, 0.5)
				continue
			for q in run:
				if x + bw > w * 0.5 - 0.07:
					x = 99.0
					break
				var d := rng.randf_range(0.30, 0.36)
				p.bx(key, x + 0.003, y, 0.03, x + bw - 0.003, y + bh, d, 0.0, "bn")
				if bw > 0.1:
					p.quad("brass" if key == "parch" else "parch", Vector3(x + bw * 0.25, y + bh * 0.62, d + 0.002), Vector3(x + bw * 0.75, y + bh * 0.62, d + 0.002), Vector3(x + bw * 0.75, y + bh * 0.80, d + 0.002), Vector3(x + bw * 0.25, y + bh * 0.80, d + 0.002), Vector3.BACK)
				x += bw
			x += rng.randf_range(0.0, 0.08)
	p.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, h, 0.46)
	return nm


## a clerk's desk 1.7 m, who sits at it at -z facing +z: green lamp, papers, a rack of capsules, an inkstone
static func desk(k: Kit, v := 0) -> String:
	var nm := "desk_%d" % v
	if k.has_part(nm):
		return nm
	desk_lamp(k)
	var p := k.part(nm, 80.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 311 + v * 13
	p.bx("wood", -0.85, 0.72, -0.40, 0.85, 0.77, 0.40, 0.012)
	p.bx("velv", -0.74, 0.769, -0.32, 0.74, 0.773, 0.24, 0.0, "b")
	p.bx("brass", -0.86, 0.735, 0.395, 0.86, 0.755, 0.41, 0.004)
	p.bx("wood", -0.80, 0.0, 0.30, 0.80, 0.72, 0.34, 0.006, "b")
	for j in 5:
		p.bx("brz", -0.66 + j * 0.30, 0.12, 0.34, -0.54 + j * 0.30, 0.62, 0.352, 0.004, "n")
	for s: float in [-1.0, 1.0]:
		p.bx("wood", minf(s * 0.80, s * 0.42), 0.06, -0.34, maxf(s * 0.80, s * 0.42), 0.70, 0.30, 0.008, "b")
		for j in 3:
			p.bx("brass", s * 0.61 - 0.05, 0.16 + 0.2 * j, -0.36, s * 0.61 + 0.05, 0.185 + 0.2 * j, -0.34)
	for j in rng.randi_range(3, 6):   # papers, each laid a little askew
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.25, 0.25)), Vector3(rng.randf_range(-0.45, 0.35), 0.774 + 0.004 * j, rng.randf_range(-0.2, 0.05))))
		p.bx("parch", -0.105, 0.0, -0.148, 0.105, 0.003, 0.148, 0.0, "b")
		p.pop()
	var sx := 0.55 if rng.randf() < 0.5 else -0.62
	p.bx("parch", sx - 0.11, 0.774, -0.2, sx + 0.11, 0.774 + rng.randf_range(0.05, 0.24), 0.1, 0.0, "b")
	p.bx("obs", -sx * 0.6 - 0.05, 0.774, 0.14, -sx * 0.6 + 0.05, 0.80, 0.22, 0.005)
	# the lamp is the desk's own: its parts repeated here so a desk is one thing
	p.prism("brass", _hex(0.09, 0.0), 0.774, 0.80)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.774, 0.22)))
	p.tube("brass", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 0.40, 0)]), 0.011, 6)
	p.prism("brass", _hex(0.08), 0.0, 0.025)
	var o := PackedVector2Array([Vector2(0.10, 0.36), Vector2(0.10, 0.39), Vector2(0.07, 0.42), Vector2(0.07, 0.45), Vector2(0.03, 0.47)])
	for s in [1.0, -1.0]:
		for j in o.size() - 1:
			p.quad("g.shade", Vector3(-0.19, o[j].y, o[j].x * s), Vector3(0.19, o[j].y, o[j].x * s), Vector3(0.19, o[j + 1].y, o[j + 1].x * s), Vector3(-0.19, o[j + 1].y, o[j + 1].x * s), Vector3(0, 0.4, s))
	p.bx("brass", -0.19, 0.468, -0.032, 0.19, 0.478, 0.032)
	p.quad("g.warm", Vector3(-0.18, 0.358, -0.09), Vector3(0.18, 0.358, -0.09), Vector3(0.18, 0.358, 0.09), Vector3(-0.18, 0.358, 0.09), Vector3.DOWN)
	p.pop()
	# the stool
	p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)), Vector3(0, 0, -0.78)))
	p.bx("wood", -0.21, 0.42, -0.19, 0.21, 0.46, 0.19, 0.01)
	p.bx("velv", -0.19, 0.46, -0.17, 0.19, 0.50, 0.17, 0.015, "b")
	for s: float in [-1.0, 1.0]:
		p.bx("wood", s * 0.17 - 0.02, 0.0, -0.16, s * 0.17 + 0.02, 0.42, 0.16, 0.006, "b")
	p.pop()
	p.sol_box(-0.85, 0.0, -0.40, 0.85, 0.9, 0.40)
	return nm


# ------------------------------------------------------------------ cloth
## a hanging cloth w by h from its top edge at the origin, facing +z: folds, a little fuller at the foot
## a robe on a hook: the hook at y 2.05, the hem a hand off the floor
static func cape(k: Kit, key := "blkc", v := 0) -> String:
	var nm := "cape_%s_%d" % [key, v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 60.0)
	var L := 1.33 + 0.08 * v
	var top := 1.90
	var rows: Array = []
	for q: Array in [[0.030, 0.050, 0.044, 0.0], [-0.012, 0.086, 0.050, 0.0], [-0.060, 0.170, 0.057, 0.1], [-0.105, 0.222, 0.062, 0.2], [-0.170, 0.238, 0.068, 0.3], [-0.42, 0.226, 0.074, 0.55], [-0.75, 0.232, 0.084, 0.8], [-1.05, 0.244, 0.094, 0.95], [-L, 0.254, 0.100, 1.0]]:
		var row := PackedVector3Array()
		for i in 41:
			var a := TAU * (i % 40) / 40.0
			var f := 0.024 * float(q[3]) * sin(a * 9.0 + v * 1.7 + 0.7 * sin(2.0 * a + v))
			row.append(Vector3(sin(a) * (float(q[2]) + f), top + float(q[0]) - 0.012 * float(q[3]) * absf(sin(3.0 * a)), cos(a) * (float(q[1]) + 0.4 * f)))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	for s: float in [-1.0, 1.0]:      # the sleeves, hanging
		p.tube(key, Kit.bend(PackedVector3Array([Vector3(0, top - 0.115, s * 0.190), Vector3(0.0, top - 0.20, s * 0.262), Vector3(0.012 * s, top - 0.78 - 0.03 * v, s * 0.288)]), 0.07, 3), [0.045, 0.054, 0.060, 0.064, 0.074, 0.086], 10)
	p.tube("brass", PackedVector3Array([Vector3(0, 1.925, 0), Vector3(0, 2.045, 0), Vector3(0.022, 2.075, 0), Vector3(0.030, 2.055, 0)]), 0.0055, 5)
	return nm


static func curtain(p: Kit, key: String, w: float, h: float, folds := 5, amp := 0.07, seed := 1.0, from_hem := false) -> void:
	var rows: Array = []
	var nx := folds * 6
	for j in 7:
		var t := j / 6.0
		var row := PackedVector3Array()
		for i in nx + 1:
			var u := float(i) / nx
			var a := amp * (0.45 + 0.55 * t) * (0.75 + 0.35 * sin(u * 9.0 + seed * 3.0))
			row.append(Vector3((u - 0.5) * w * (1.0 + 0.03 * t), -h * t, sin(u * TAU * folds + seed + 0.5 * sin(t * 2.0 + seed)) * a))
		rows.append(row)
	if from_hem:
		rows.reverse()
	p.sheet(key, rows, false, 1.0 if from_hem else -1.0)
	var back: Array = []
	for r: PackedVector3Array in rows:
		var q := PackedVector3Array()
		for v: Vector3 in r:
			q.append(v - Vector3(0, 0, 0.012))
		back.append(q)
	p.sheet(key, back, false, -1.0 if from_hem else 1.0)


## a curtained door, its foot at the origin, +z the way out of it: a stepped bronze frame before the wall and two leaves of cloth from
## its head. Whoever goes through it is behind the cloth before he is in the wall, so nothing needs to be there. deep: how far the
## frame stands out (over a kerb, a skirting); panel: the wall behind it closed with stone that wide and high (a core's door), from
## `back` metres behind its foot
static func portiere(k: Kit, w: float, h: float, cloth := "port", frame := "brz", deep := 0.16, panel := Vector2.ZERO, stone := "cream", back := 0.02) -> String:
	var nm := "portiere_%d_%d_%s_%s_%d_%d" % [int(w * 100), int(h * 100), cloth, frame, int(deep * 100), int(panel.x * 100)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 160.0)
	var hw := w * 0.5
	if panel.x > 0.0:
		for s: float in [-1.0, 1.0]:
			p.bx(stone, minf(s * hw, s * panel.x * 0.5), 0.0, -back, maxf(s * hw, s * panel.x * 0.5), panel.y, deep - 0.05, 0.02, "nb")
		p.bx(stone, -hw, h, -back, hw, panel.y, deep - 0.05, 0.0, "nbew")
		p.sol_box(-panel.x * 0.5, 0.0, -back, panel.x * 0.5, panel.y, deep)
		# what it is, for those who do not read: a ring of cars going round
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, h + (panel.y - h) * 0.55, deep - 0.045)))
		for j in 8:
			var a := TAU * j / 8.0
			p.push(Transform3D(Basis(Vector3(0, 0, 1), 0.0), Vector3(cos(a) * 0.20, sin(a) * 0.30, 0)))
			p.bx("gilt", -0.055, -0.045, 0.0, 0.055, 0.045, 0.025, 0.004, "n")
			p.pop()
		p.pop()
	p.quad("blkc", Vector3(-hw, 0.0, deep - 0.12), Vector3(hw, 0.0, deep - 0.12), Vector3(hw, h, deep - 0.12), Vector3(-hw, h, deep - 0.12), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[0.0, 0.07, 0.10], [0.07, 0.16, 0.04]]:
			p.bx(frame, minf(s * (hw + float(q[0])), s * (hw + float(q[1]))), 0.0, -0.02, maxf(s * (hw + float(q[0])), s * (hw + float(q[1]))), h + float(q[1]), deep + float(q[2]), 0.012, "nb")
	for q: Array in [[0.0, 0.07, 0.10, 0.07], [0.07, 0.16, 0.04, 0.16], [0.16, 0.24, 0.0, -0.10]]:
		p.bx(frame, -hw - float(q[3]), h + float(q[0]), -0.02, hw + float(q[3]), h + float(q[1]), deep + float(q[2]) + 0.002, 0.012, "n")
	p.tube(frame, PackedVector3Array([Vector3(-hw, h - 0.10, deep + 0.02), Vector3(hw, h - 0.10, deep + 0.02)]), 0.018, 8)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(s * w * 0.248, h - 0.06, deep + 0.02)))
		curtain(p, cloth, w * 0.52, h - 0.08, maxi(3, int(w * 3.2)), 0.045, 1.0 + s * 0.7, true)
		p.pop()
	return nm


# ------------------------------------------------------------------ what grows
## a card of leaf: its foot at c, growing along d, w by h; n: which way it is lit
static func card(p: Kit, key: String, c: Vector3, d: Vector3, side: Vector3, w: float, h: float, n: Vector3) -> void:
	var s := side.normalized() * w * 0.5
	p.panel(key, c - s, c + s, c + s + d.normalized() * h, c - s + d.normalized() * h, n)


## a tree h high, its crown r across: a trunk that forks, limbs, sprigs of leaf cards at their ends. v: which one
static func tree(k: Kit, leaf: String, h := 6.0, r := 2.4, v := 0, size := 0.75, fill := 1.0) -> String:
	var nm := "tree_%s_%d_%d" % [leaf.replace(".", ""), int(h * 10), v] + ("" if fill >= 1.0 else "_f%d" % int(fill * 100.0))
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = 9001 + v * 131
	var tk := h * 0.026
	var mid := Vector3(g.randf_range(-0.05, 0.05) * h, h * 0.26, g.randf_range(-0.05, 0.05) * h)
	var top := Vector3(g.randf_range(-0.07, 0.07) * h, h * 0.52, g.randf_range(-0.07, 0.07) * h)
	var trunk := Kit.bend(PackedVector3Array([Vector3(0, -0.1, 0), mid, top]), h * 0.2, 4)
	var rr: Array = []
	for j in trunk.size():
		rr.append(tk * lerpf(1.25, 0.62, float(j) / (trunk.size() - 1)) * (1.35 if j == 0 else 1.0))
	p.tube("bark", trunk, rr, 9)
	var cen := Vector3(top.x, h * 0.70, top.z)
	var n := 7
	for i in n:
		var a := TAU * i / n + g.randf_range(-0.3, 0.3)
		var f := g.randf_range(0.55, 1.0)
		var st := mid.lerp(top, f)
		var out := Vector3(cos(a), 0, sin(a))
		var en := st + out * r * g.randf_range(0.62, 0.95) + Vector3(0, h * g.randf_range(0.12, 0.40), 0)
		var kn := st.lerp(en, 0.45) + Vector3(0, h * 0.045, 0) + out * r * 0.08
		var lb := Kit.bend(PackedVector3Array([st, kn, en]), r * 0.4, 3)
		var r2: Array = []
		for j in lb.size():
			r2.append(tk * lerpf(0.52, 0.12, float(j) / (lb.size() - 1)))
		p.tube("bark", lb, r2, 6)
		for q in 6:
			var t := 0.34 + 0.66 * (q + g.randf()) / 6.0
			var c := lb[mini(int(t * (lb.size() - 1)), lb.size() - 1)].lerp(lb[mini(int(t * (lb.size() - 1)) + 1, lb.size() - 1)], fposmod(t * (lb.size() - 1), 1.0))
			c += Vector3(g.randf_range(-0.3, 0.3), g.randf_range(-0.12, 0.3), g.randf_range(-0.3, 0.3)) * r * 0.42
			for m in 6:
				var th := g.randf() * TAU
				var up := g.randf_range(-0.35, 0.9)
				var d := Vector3(cos(th), up, sin(th)).normalized()
				var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).rotated(d, g.randf_range(-0.9, 0.9))
				var lit := ((c - cen).normalized() * 0.8 + Vector3.UP * 0.55 + d * 0.3).normalized()
				var s := size * g.randf_range(0.75, 1.3)
				if fill < 1.0 and g.randf() > fill:      # (a tree that has dropped most of it)
					continue
				card(p, leaf, c, d, side, s, s, lit)
	p.sol_cyl(Vector3.ZERO, tk * 1.6, h * 0.5)
	return nm


## a clump of standing leaf, w across and h high: n cards round a middle
static func clump(k: Kit, leaf: String, w := 0.9, h := 0.8, n := 9, v := 0) -> String:
	var nm := "clump_%s_%d_%d_%d" % [leaf.replace(".", ""), int(w * 10), int(h * 10), v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	var g := RandomNumberGenerator.new()
	g.seed = 5003 + v * 71 + int(w * 100)
	for j in n:
		var a := TAU * j / n + g.randf_range(-0.4, 0.4)
		var out := Vector3(cos(a), 0, sin(a))
		var c := out * w * g.randf_range(0.02, 0.26)
		var d := (Vector3.UP + out * g.randf_range(0.1, 0.75)).normalized()
		var s := g.randf_range(0.8, 1.15)
		card(p, leaf, c, d, Vector3(-out.z, 0, out.x).rotated(Vector3.UP, g.randf_range(-0.5, 0.5)), w * 0.62 * s, h * s, (out * 0.5 + Vector3.UP).normalized())
	return nm


## a hanging vine w across, h long, from its head at the origin
static func vine(k: Kit, w := 1.6, h := 2.8, v := 0) -> String:
	var nm := "vine_%d_%d_%d" % [int(w * 10), int(h * 10), v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var leaf: String = ["l.vine0", "l.vine1", "l.vine4"][v % 3]
	for j in 2:
		var a := PI * 0.5 * j + 0.35 + v
		var s := Vector3(cos(a), 0, sin(a))
		p.panel(leaf, Vector3(0, -h, 0) - s * w * 0.5, Vector3(0, -h, 0) + s * w * 0.5, s * w * 0.5 + Vector3(0, 0.1, 0), -s * w * 0.5 + Vector3(0, 0.1, 0), Vector3(-s.z, 0.25, s.x))
	return nm


## a stone tub of earth, hexagonal, r across the corners, h high, a bronze band; seat: a bench round it
static func tub(k: Kit, r := 1.4, h := 0.62, key := "ash", seat := false) -> String:
	var nm := "tub_%d_%d_%s_%d" % [int(r * 100), int(h * 100), key, int(seat)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var o := _hex(r)
	p.prism(key, _hex(r - 0.10), 0.0, 0.10)
	p.prism(key, o, 0.10, h - 0.12, {"bot": true, "top": false})
	p.prism("brz", _hex(r + 0.015), h * 0.42, h * 0.42 + 0.06, {"bot": true})
	p.prism(key, _hex(r + 0.05), h - 0.12, h, {"bot": true, "top": false})
	p.band(key, _hex(r + 0.05), _hex(r - 0.16), h)
	for j in 6:
		var a := _hex(r - 0.16)[j]
		var b := _hex(r - 0.16)[(j + 1) % 6]
		p.quad(key, Vector3(a.x, h - 0.12, a.y), Vector3(b.x, h - 0.12, b.y), Vector3(b.x, h, b.y), Vector3(a.x, h, a.y), Vector3(-a.x - b.x, 0, -a.y - b.y))
	p.flat("soil", _hex(r - 0.12), h - 0.09)
	p.sol_cyl(Vector3.ZERO, r * 0.95, h)
	if seat:
		for j in 6:
			var am := TAU * (j + 0.5) / 6.0
			p.push(Transform3D(Basis(Vector3.UP, -am + PI * 0.5), Vector3(cos(am), 0, sin(am)) * (r * 0.866 + 0.34)))
			p.bx("blk", -r * 0.46, 0.40, -0.22, r * 0.46, 0.48, 0.22, 0.015)
			for s: float in [-1.0, 1.0]:
				p.bx(key, s * r * 0.3 - 0.09, 0.0, -0.17, s * r * 0.3 + 0.09, 0.40, 0.17, 0.01, "tb")
			p.sol_box(-r * 0.46, 0.0, -0.22, r * 0.46, 0.48, 0.22)
			p.pop()
	return nm
