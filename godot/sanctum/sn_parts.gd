extends RefCounted
## THE SANCTUM'S PARTS (2026-12-23): what is made once and stands in many rooms. Each function makes its part in the kit the first
## time it is asked and gives back its name, so a builder writes `k.put(Parts.lamp(k), k.at(p))`. Origins: at the foot, or at the
## wall for what hangs on one (facing +z, the wall at z = 0). The language is one: stepped plans, grids before curves, a stem and
## a stepped head, glass only as stone that light comes through.

const Kit := preload("res://sanctum/sn_kit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Face := preload("res://sanctum/sn_face.gd")
const Water := preload("res://krator/water_bake.gd")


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
	p.prism(glow, _hex(0.155), top + 0.05, top + 0.27, {"top": false, "bot": true})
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
static func pendant(k: Kit, drop := 4.0, r := 0.6, glow := "g.warm", frame := "brz") -> String:
	var nm := "pendant_%d_%d_%s" % [int(drop * 10), int(r * 100), glow.replace(".", "")]
	if frame != "brz":
		nm += "_" + frame.replace(".", "")
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.prism(frame, _hex(r * 0.3), -0.12, 0.0, {"bot": true})
	p.tube(frame, PackedVector3Array([Vector3(0, -0.1, 0), Vector3(0, y + r * 1.5, 0)]), 0.025, 6)
	for s: Array in [[1.0, -0.75, 0.75], [0.72, 0.8, 1.1], [0.42, 1.14, 1.36], [0.72, -1.1, -0.8], [0.42, -1.36, -1.14]]:
		var rr: float = r * float(s[0])
		var y0: float = y + r * float(s[1])
		var y1: float = y + r * float(s[2])
		p.prism(glow, _hex(rr * 0.94), y0, y1, {"top": false})
		p.prism(frame, _hex(rr * 1.04), y0 - r * 0.045, y0, {"bot": true})
		p.prism(frame, _hex(rr * 1.04), y1, y1 + r * 0.045, {"bot": true})
		for j in 6:
			var a := TAU * j / 6.0
			var c := Vector3(cos(a) * rr * 0.97, 0, sin(a) * rr * 0.97)
			p.bx(frame, c.x - 0.022, y0, c.z - 0.022, c.x + 0.022, y1, c.z + 0.022, 0.0, "tb")
			if float(s[0]) == 1.0:
				var c2 := Vector3(cos(a + PI / 6.0) * rr * 0.83, 0, sin(a + PI / 6.0) * rr * 0.83)
				p.push(Transform3D(Basis(Vector3.UP, -(a + PI / 6.0)), c2))
				p.bx(frame, -0.01, y0, -0.012, 0.012, y1, 0.012, 0.0, "tb")
				p.bx(frame, -0.01, y - 0.012, -rr * 0.46, 0.012, y + 0.012, rr * 0.46, 0.0)
				p.pop()
	p.prism("brass", _hex(r * 0.1), y - r * 1.62, y - r * 1.4, {"bot": true})
	return nm


## a green-shaded desk lamp, 0.46 m
## four more that hang, so that the stepped lantern stays the public halls' own. A shallow bowl of alabaster on three rods
static func bowl(k: Kit, drop := 3.0, r := 0.45, glow := "g.bowl") -> String:
	var nm := "bowl_%d_%d_%s" % [int(drop * 10), int(r * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.lathe("brass", PackedVector2Array([Vector2(0.0, -0.05), Vector2(0.07, -0.05), Vector2(0.10, 0.0)]), 16)
	p.tube("brass", PackedVector3Array([Vector3(0, -0.04, 0), Vector3(0, y + r * 1.9, 0)]), 0.012, 6)
	p.ball("brass", Vector3(0, y + r * 1.9, 0), 0.034, 10)
	p.lathe(glow, PackedVector2Array([Vector2(0.0, y - r * 0.36), Vector2(r * 0.30, y - r * 0.33), Vector2(r * 0.62, y - r * 0.22), Vector2(r * 0.88, y - r * 0.05), Vector2(r, y + r * 0.13)]), 36)
	p.lathe("brass", PackedVector2Array([Vector2(r * 0.985, y + r * 0.10), Vector2(r * 1.035, y + r * 0.12), Vector2(r * 1.035, y + r * 0.17), Vector2(r * 0.95, y + r * 0.17)]), 36)
	p.lathe("brass", PackedVector2Array([Vector2(0.0, y - r * 0.46), Vector2(0.022, y - r * 0.44), Vector2(0.012, y - r * 0.37), Vector2(0.05, y - r * 0.355)]), 12)
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		p.tube("brass", PackedVector3Array([Vector3(cos(a) * 0.02, y + r * 1.88, sin(a) * 0.02), Vector3(cos(a) * r, y + r * 0.15, sin(a) * r)]), 0.006, 5)
	return nm


## a drum of cloth on a wire frame: somebody's own room
static func drum(k: Kit, drop := 1.0, r := 0.30, glow := "g.cloth") -> String:
	var nm := "drum_%d_%d_%s" % [int(drop * 10), int(r * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.tube("blk", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y + r * 0.9, 0)]), 0.006, 5)
	p.lathe("brass", PackedVector2Array([Vector2(0.0, -0.03), Vector2(0.045, -0.03), Vector2(0.055, 0.0)]), 14)
	# (the shade in two halves from the height of its lamp, so that it is brightest there: `near` in sn_glow)
	p.lathe(glow, PackedVector2Array([Vector2(r * 0.96, y + r * 0.10), Vector2(r * 0.92, y + r * 0.62)]), 36)
	p.lathe(glow, PackedVector2Array([Vector2(r * 0.96, y + r * 0.10), Vector2(r, y - r * 0.42)]), 36, 0.0, TAU, true)
	p.lathe(glow, PackedVector2Array([Vector2(r * 0.972, y - r * 0.30), Vector2(r * 0.988, y - r * 0.43)]), 36)      # (the hem's inner side, under the pane)
	p.lathe("brass.l", PackedVector2Array([Vector2(r * 0.99, y - r * 0.45), Vector2(r * 1.02, y - r * 0.45), Vector2(r * 1.02, y - r * 0.40), Vector2(r * 0.99, y - r * 0.40), Vector2(r * 0.99, y - r * 0.45)]), 36)
	p.lathe("brass.l", PackedVector2Array([Vector2(r * 0.91, y + r * 0.60), Vector2(r * 0.94, y + r * 0.60), Vector2(r * 0.94, y + r * 0.65), Vector2(r * 0.91, y + r * 0.65), Vector2(r * 0.91, y + r * 0.60)]), 36)
	p.lathe("g.under" if glow == "g.cloth" else glow, PackedVector2Array([Vector2(0.0, y - r * 0.30), Vector2(r * 0.97, y - r * 0.32)]), 28)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("brass.l", PackedVector3Array([Vector3(0, y + r * 0.85, 0), Vector3(cos(a) * r * 0.92, y + r * 0.62, sin(a) * r * 0.92)]), 0.004, 4)
	return nm


## a tin shade on a cord: the lamp of whoever works here
static func tin(k: Kit, drop := 3.0, r := 0.24, glow := "g.lamp") -> String:
	var nm := "tin_%d_%d_%s" % [int(drop * 10), int(r * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	p.tube("iron", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, y + r * 0.8, 0)]), 0.005, 5)
	p.lathe("iron", PackedVector2Array([Vector2(r * 0.984, y + 0.0035), Vector2(r, y), Vector2(r * 0.98, y + 0.012), Vector2(r * 0.30, y + r * 0.50), Vector2(r * 0.20, y + r * 0.62), Vector2(r * 0.18, y + r * 0.84), Vector2(0.0, y + r * 0.88)]), 28)
	p.lathe("cream", PackedVector2Array([Vector2(r * 0.985, y + 0.004), Vector2(r * 0.27, y + r * 0.48), Vector2(0.0, y + r * 0.50)]), 28, 0.0, TAU, true)
	p.ball(glow, Vector3(0, y + r * 0.20, 0), r * 0.20, 12, 1.25)
	return nm


## a long green shade over a table, on two rods: l its length
static func bar(k: Kit, drop := 3.0, l := 1.6, glow := "g.warm") -> String:
	var nm := "bar_%d_%d_%s" % [int(drop * 10), int(l * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -drop
	for s: float in [-1.0, 1.0]:
		p.tube("brass", PackedVector3Array([Vector3(0, 0, s * l * 0.32), Vector3(0, y + 0.13, s * l * 0.32)]), 0.008, 6)
		p.ball("brass", Vector3(0, y + 0.14, s * l * 0.32), 0.022, 8)
	var o := PackedVector2Array([Vector2(0.17, 0.004), Vector2(0.165, 0.035), Vector2(0.12, 0.085), Vector2(0.06, 0.115), Vector2(0.0, 0.125)])
	for s: float in [-1.0, 1.0]:
		for j in o.size() - 1:
			var a := o[j]
			var b := o[j + 1]
			p.quad("g.shade", Vector3(s * a.x, y + a.y, -l * 0.5), Vector3(s * a.x, y + a.y, l * 0.5), Vector3(s * b.x, y + b.y, l * 0.5), Vector3(s * b.x, y + b.y, -l * 0.5), Vector3(s * (b.y - a.y), a.x - b.x, 0).normalized())
		p.bx("brass", s * 0.17 - 0.006, y - 0.006, -l * 0.5, s * 0.17 + 0.006, y + 0.006, l * 0.5)
		p.bx("brass", -0.17, y - 0.004, s * l * 0.5 - 0.008, 0.17, y + 0.05, s * l * 0.5 + 0.008, 0.004)
	for s: float in [-1.0, 1.0]:      # its two ends, or one looks in under the glass
		var e := PackedVector3Array()
		for q: Vector2 in o:
			e.append(Vector3(q.x, y + q.y, s * (l * 0.5 - 0.002)))
		for j in range(o.size() - 2, -1, -1):
			e.append(Vector3(-o[j].x, y + o[j].y, s * (l * 0.5 - 0.002)))
		p.face("brass", e, Vector3(0, 0, s))
	p.quad(glow, Vector3(-0.166, y + 0.004, -l * 0.5), Vector3(0.166, y + 0.004, -l * 0.5), Vector3(0.166, y + 0.004, l * 0.5), Vector3(-0.166, y + 0.004, l * 0.5), Vector3.DOWN)      # (from rail to rail: beside a narrower one the shade was seen from within)
	return nm


## the green shade of a clerk's lamp, 0.38 long along x, closed at its two ends (they were open: from the end one looked in under the glass);
## y: the height of its lower edge
static func shade(p: Kit, y: float) -> void:
	var o := PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.10, 0.03), Vector2(0.07, 0.06), Vector2(0.07, 0.09), Vector2(0.03, 0.11)])
	for s: float in [1.0, -1.0]:
		for j in o.size() - 1:
			p.quad("g.shade", Vector3(-0.19, y + o[j].y, o[j].x * s), Vector3(0.19, y + o[j].y, o[j].x * s), Vector3(0.19, y + o[j + 1].y, o[j + 1].x * s), Vector3(-0.19, y + o[j + 1].y, o[j + 1].x * s), Vector3(0, 0.4, s))
		var e := PackedVector3Array()
		for q: Vector2 in o:
			e.append(Vector3(s * 0.189, y + q.y, q.x))
		for j in range(o.size() - 1, -1, -1):
			e.append(Vector3(s * 0.189, y + o[j].y, -o[j].x))
		p.face("brass", e, Vector3(s, 0, 0))
	p.bx("brass", -0.19, y + 0.108, -0.032, 0.19, y + 0.118, 0.032)
	p.quad("g.warm", Vector3(-0.18, y - 0.002, -0.09), Vector3(0.18, y - 0.002, -0.09), Vector3(0.18, y - 0.002, 0.09), Vector3(-0.18, y - 0.002, 0.09), Vector3.DOWN)


static func desk_lamp(k: Kit) -> String:
	if k.has_part("desk_lamp"):
		return "desk_lamp"
	var p := k.part("desk_lamp", 45.0)
	p.prism("brass", _hex(0.09), 0.0, 0.025)
	p.prism("brass.s", _hex(0.030), 0.025, 0.055, {"top": true})
	p.tube("brass.s", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 0.33, 0)]), 0.012, 8)
	p.bx("brass.s", -0.17, 0.325, -0.012, 0.17, 0.345, 0.012)
	shade(p, 0.34)
	return "desk_lamp"


## a length of rail (w along x, middle at 0): posts, a rail one can lean on, a grid with a stepped figure in it
static func rail(k: Kit, w := 2.0, key := "brz") -> String:
	var nm := "rail_%d_%s" % [int(w * 100), key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 140.0)
	p.bx(key, -w * 0.5, 0.0, -0.05, -w * 0.5 + 0.08, 1.02, 0.05, 0.008, "b")
	p.bx("brass.r", -w * 0.5 - 0.005, 1.0, -0.075, w * 0.5 + 0.005, 1.055, 0.075, 0.012, "ew")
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
	k.bx("brass.r", -0.012, 0.995, -0.080, 0.022, 1.060, 0.080, 0.008, "")      # (the hand rail is open at both ends, for the next length: a cap)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(a.x, y, a.y)))
	k.bx("brass.r", -0.022, 0.995, -0.080, 0.012, 1.060, 0.080, 0.008, "")
	k.pop()


## a paved court's drain, a length of 1.2 m along x, laid flush: two slots in a bronze frame. (Long slots and no grid: a grid of short bars
## crawls from ten metres on.)
static func drain(k: Kit) -> String:
	if k.has_part("drain"):
		return "drain"
	var p := k.part("drain", 110.0)
	p.flat("obs", Plan.rect(-0.6, -0.085, 0.6, 0.085), 0.003)
	for z: float in [-0.085, -0.009, 0.067]:
		p.bx("brzb", -0.6, 0.0, z, 0.6, 0.011, z + 0.018, 0.0, "bew")
	for x: float in [-0.6, -0.2, 0.2]:
		p.bx("brzb", x, 0.0, -0.067, x + 0.022, 0.0105, 0.067, 0.0, "bns")
	return "drain"


## drains from a to b at height y, as many lengths as fit; gap: nothing within so far of x = 0
static func drains(k: Kit, a: Vector2, b: Vector2, y: float, gap := 0.0) -> void:
	var d := b - a
	var n := maxi(1, int(roundf(d.length() / 1.2)))
	var s := d.length() / (n * 1.2)
	for j in n:
		var c := a + d * ((j + 0.5) / n)
		if absf(c.x) < gap + 0.6 * absf(d.normalized().x):
			continue
		k.put(drain(k), Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis.from_scale(Vector3(s, 1, 1)), Vector3(c.x, y, c.y)))


## a form somebody has dropped, 11 by 17 cm, the way paper lies: 0 one corner up, 1 curled, 2 folded once and half open, 3 in a ball
static func slip(k: Kit, j: int) -> String:
	var nm := "slip_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 26.0)
	var g := RandomNumberGenerator.new()
	g.seed = 71 + j
	if j == 3:
		var rows: Array = []
		for i in 6:
			var a := PI * i / 5.0
			var row := PackedVector3Array()
			var first := Vector3.ZERO
			for q in 9:
				var r := 0.030 * g.randf_range(0.72, 1.12)
				var v := Vector3(cos(TAU * q / 8.0) * sin(a), -cos(a), sin(TAU * q / 8.0) * sin(a)) * r + Vector3(0, 0.026, 0)
				if q == 0:
					first = v
				row.append(first if q == 8 or i in [0, 5] else v)
			rows.append(row)
		p.sheet("parch", rows, false, -1.0)
		return nm
	var up: Array = []
	for r in 6:
		var row := PackedVector3Array()
		for c in 4:
			var u := c / 3.0 - 0.5
			var v := r / 5.0 - 0.5
			var h := 0.003
			match j:
				0: h += 0.030 * pow(maxf(0.0, u + v - 0.35) / 0.65, 1.5) + 0.004 * v * v
				1: h += 0.115 * v * v + 0.006 * u
				_: h += 0.075 * absf(v)
			row.append(Vector3(u * 0.11, h, v * (0.17 if j < 2 else 0.155)))
		up.append(row)
	p.sheet("page.s", up, false, -1.0)
	p.sheet("parch", up, false, 1.0)
	return nm


## n of them round c, thickest near by, none where clear says no
static func slips(k: Kit, c: Vector3, n: int, r: float, sd: int, clear := Callable()) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 9100 + sd
	for i in n:
		var a := g.randf() * TAU
		var d := r * (0.32 + 0.68 * g.randf())
		var v := c + Vector3(cos(a) * d, 0, sin(a) * d)
		var j: int = [0, 0, 1, 0, 2, 1, 3][g.randi() % 7]
		var yaw := g.randf() * TAU
		if clear.is_valid() and not bool(clear.call(v)):
			continue
		k.put(slip(k, j), Transform3D(Basis(Vector3.UP, yaw), v + Vector3(0, 0.0004 * i, 0)))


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


## the face (sn_face.gd): its height at (x, y), and the thing itself
static func face_z(x: float, y: float) -> float:
	return Face.z(x, y)


static func face(p: Kit, key: String, hw: float, depth: float, nx := 28, ny := 40, facets := false, x0 := -0.86, x1 := 0.86) -> void:
	Face.draw(p, key, hw, depth, nx, ny, facets, x0, x1)


## THE GIANT, as what it is: a robe on a frame, a crown, a mask, sat between two square arms; h from its feet (at 0) to the crown's third
## step, looking along +z. Its outline is the one shaders/sn_onyx.gdshader draws on the stone (`giant`, one unit tall), measure for
## measure: d from a lamp the size of a pea and D from the stone, what the lamp throws there is what the public sees, D / d times as large.
## o: cloth, trim, under, faced, relief (a doll made flat for the shadow's sake keeps a face: how many times deeper it is drawn)
static func giant(p: Kit, h: float, o := {}) -> void:
	var cloth: String = o.get("cloth", "dam")
	var trim: String = o.get("trim", "gilt")
	var under: String = o.get("under", "blkc")
	# level rings [y, x, half width, half depth, z], from the foot up, with n pleats that open downward by amp
	var loft := func(key: String, secs: Array, n: int, amp: float, seg: int) -> void:
		var rows: Array = []
		for j in secs.size():
			var q: Array = secs[j]
			var t := 1.0 - float(j) / (secs.size() - 1)
			var row := PackedVector3Array()
			for i in seg + 1:
				var a := TAU * (i % seg) / seg
				var w := cos(a * n)
				var r := 1.0 + amp * t * signf(w) * pow(absf(w), 0.6) if n > 0 else 1.0
				row.append(Vector3(float(q[1]) + cos(a) * float(q[2]) * r, q[0], float(q[4]) + sin(a) * float(q[3]) * r) * h)
			rows.append(row)
		p.sheet(key, rows, true, -1.0)
	var b := func(key: String, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, ch := 0.0) -> void:
		p.bx(key, x0 * h, y0 * h, z0 * h, x1 * h, y1 * h, z1 * h, ch * h)
	# the throne: a block, two arms with a cap each, two struts up its back
	b.call("brzb", -0.19, 0.0, -0.17, 0.19, 0.165, 0.10, 0.006)
	for s: float in [-1.0, 1.0]:
		b.call("brzb", minf(s * 0.222, s * 0.302), 0.0, -0.15, maxf(s * 0.222, s * 0.302), 0.222, 0.14, 0.004)
		b.call("brz", minf(s * 0.210, s * 0.314), 0.220, -0.165, maxf(s * 0.210, s * 0.314), 0.252, 0.160, 0.004)
		p.tube("brz", PackedVector3Array([Vector3(s * 0.085, 0.16, -0.125) * h, Vector3(s * 0.075, 0.47, -0.100) * h]), 0.008 * h, 6)
	# the robe: its skirt over two knees that are not there, its body, the sleeves down to the throne's arms, the mantle over all
	var sk: Array = []
	for q: Array in [[0.258, 0.060], [0.254, 0.105], [0.240, 0.150], [0.210, 0.180], [0.120, 0.188], [0.030, 0.193], [0.0, 0.196]]:
		var row := PackedVector3Array([Vector3(-0.187, q[0], 0.055) * h])
		var deep := 0.010 * smoothstep(0.26, 0.05, float(q[0])) + 0.003
		for i in 49:
			var u := lerpf(-1.0, 1.0, i / 48.0)
			var w := cos(u * PI * 9.0)
			row.append(Vector3(u * 0.186, q[0], float(q[1]) - 0.020 * pow(absf(u), 6.0) + deep * signf(w) * pow(absf(w), 0.6)) * h)
		row.append(Vector3(0.187, q[0], 0.055) * h)
		sk.append(row)
	p.sheet(cloth, sk, false, -1.0, true)      # (cloth has two sides, and the spare one is seen from behind)
	loft.call(under, [[0.150, 0.0, 0.150, 0.100, 0.0], [0.240, 0.0, 0.146, 0.092, 0.0], [0.330, 0.0, 0.142, 0.084, 0.0], [0.460, 0.0, 0.140, 0.080, 0.0]], 9, 0.05, 54)
	# (between the mantle and the lap a sash, wound five times and tied, its two ends down between the falls of the stole)
	var sash: String = o.get("sash", "musl")
	for j in 5:
		var y := 0.262 + 0.0252 * j
		loft.call(sash, [[y, 0.0, 0.151, 0.101, 0.0], [y + 0.004, 0.0, 0.158, 0.108, 0.0], [y + 0.014, 0.0, 0.160, 0.110, 0.0], [y + 0.026, 0.0, 0.152, 0.102, 0.0]], 0, 0.0, 40)
	b.call(sash, -0.020, 0.306, 0.100, 0.020, 0.352, 0.128, 0.008)
	for s: float in [-1.0, 1.0]:
		var tail: Array = []
		for q: Array in [[0.322, 0.126], [0.290, 0.128], [0.262, 0.140], [0.246, 0.172], [0.206, 0.200], [0.120, 0.208], [0.082, 0.211]]:
			tail.append(PackedVector3Array([Vector3(s * 0.013 - 0.012, q[0], q[1]) * h, Vector3(s * 0.013 + 0.012, float(q[0]) - (0.012 * s if float(q[0]) < 0.1 else 0.0), q[1]) * h]))
		p.sheet(sash, tail, false, -1.0, true)
	for s: float in [-1.0, 1.0]:
		loft.call(cloth, [[0.250, s * 0.236, 0.044, 0.064, 0.090], [0.262, s * 0.236, 0.046, 0.066, 0.088], [0.300, s * 0.235, 0.043, 0.060, 0.062], [0.360, s * 0.231, 0.041, 0.054, 0.025], [0.440, s * 0.222, 0.042, 0.052, 0.0]], 5, 0.09, 30)
		loft.call(trim, [[0.249, s * 0.236, 0.047, 0.067, 0.091], [0.268, s * 0.236, 0.048, 0.068, 0.087]], 0, 0.0, 30)
		p.push(Transform3D(Basis.from_scale(Vector3(0.024, 0.013, 0.044) * h), Vector3(s * 0.246, 0.262, 0.158) * h))      # a porcelain glove
		p.ball("mask", Vector3.ZERO, 1.0, 12)
		p.pop()
	loft.call(cloth, [[0.384, 0.0, 0.252, 0.126, 0.0], [0.420, 0.0, 0.261, 0.126, 0.0], [0.455, 0.0, 0.260, 0.120, 0.0], [0.488, 0.0, 0.238, 0.108, 0.0], [0.512, 0.0, 0.196, 0.092, 0.0], [0.528, 0.0, 0.142, 0.078, 0.0], [0.540, 0.0, 0.090, 0.066, 0.0]], 17, 0.03, 102)
	loft.call(trim, [[0.382, 0.0, 0.258, 0.131, 0.0], [0.397, 0.0, 0.262, 0.131, 0.0]], 17, 0.03, 102)
	for s: float in [-1.0, 1.0]:      # a stole of leaf, from the collar over the lap
		var st: Array = []
		for q: Array in [[0.540, 0.072], [0.514, 0.100], [0.480, 0.117], [0.440, 0.130], [0.390, 0.137], [0.350, 0.120], [0.300, 0.112], [0.270, 0.118], [0.250, 0.150], [0.215, 0.193], [0.120, 0.203], [0.055, 0.208]]:
			st.append(PackedVector3Array([Vector3(s * 0.052 - 0.021, q[0], q[1]) * h, Vector3(s * 0.052, q[0], float(q[1]) + 0.004) * h, Vector3(s * 0.052 + 0.021, q[0], q[1]) * h]))
		p.sheet(trim, st, false, -1.0, true)
	# the collar, the neck, and on it a face or a ball of black cloth
	var ring := func(rx: float, rz: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in 28:
			out.append(Vector2(cos(TAU * i / 28.0) * rx, sin(TAU * i / 28.0) * rz) * h)
		return out
	p.taper(trim, ring.call(0.088, 0.070), 0.530 * h, ring.call(0.084, 0.066), 0.566 * h, {"top": true, "bot": true, "smooth": true})
	loft.call(under, [[0.560, 0.0, 0.046, 0.044, 0.0], [0.630, 0.0, 0.046, 0.044, 0.0]], 0, 0.0, 16)
	p.push(Transform3D(Basis.from_scale(Vector3(0.076, 0.110, 0.060) * h), Vector3(0, 0.702, -0.020) * h))      # (well behind the sockets of the face)
	p.ball(under, Vector3.ZERO, 1.0, 16)
	p.pop()
	if bool(o.get("faced", true)):
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.702, 0.014) * h))
		Face.draw(p, "mask", 0.0935 * h, 0.092 * h * float(o.get("relief", 1.0)), 30, 44)
		p.pop()
	# the crown: three steps and a point, and what hangs from it on either side, clear of the face
	for q: Array in [[0.092, 0.792, 0.852], [0.066, 0.852, 0.906], [0.036, 0.906, 0.982]]:
		p.prism("brass", Kit.cruci(float(q[0]) * h, float(q[0]) * h, 2, 0.016 * h), float(q[1]) * h, float(q[2]) * h, {"bot": true})
	p.tube("brass", PackedVector3Array([Vector3(0, 0.98, 0) * h, Vector3(0, 1.020, 0) * h]), [0.010 * h, 0.004 * h], 8, true)
	for s: float in [-1.0, 1.0]:
		b.call("brass", minf(s * 0.070, s * 0.124), 0.814, -0.012, maxf(s * 0.070, s * 0.124), 0.838, 0.012, 0.002)
		b.call("brass", minf(s * 0.092, s * 0.124), 0.620, -0.010, maxf(s * 0.092, s * 0.124), 0.830, 0.010, 0.003)
		b.call(trim, minf(s * 0.101, s * 0.115), 0.632, -0.0125, maxf(s * 0.101, s * 0.115), 0.806, 0.0125, 0.0)


## A CHAIR OF STATE WITH NOBODY'S ROBE IN IT, h as for `giant` (whose throne it is, with a back one can see through), and on its seat a bird
## folded out of a petition. What the lamp behind it throws on the stone is `chair` in shaders/sn_onyx.gdshader, measure for measure
static func empty_chair(p: Kit, h: float) -> void:
	var b := func(key: String, x: float, y: float, z: float, hx: float, hy: float, hz: float, ch := 0.0) -> void:
		p.bx(key, (x - hx) * h, (y - hy) * h, (z - hz) * h, (x + hx) * h, (y + hy) * h, (z + hz) * h, ch * h)
	b.call("brzb", 0.0, 0.0775, -0.025, 0.190, 0.0775, 0.135, 0.006)
	b.call("velv", 0.0, 0.160, -0.020, 0.182, 0.008, 0.125, 0.004)
	for s: float in [-1.0, 1.0]:
		b.call("brzb", s * 0.262, 0.111, -0.005, 0.040, 0.111, 0.145, 0.004)
		b.call("brz", s * 0.262, 0.236, -0.0025, 0.052, 0.016, 0.1625, 0.004)
		b.call("brz", s * 0.170, 0.430, -0.140, 0.014, 0.270, 0.014, 0.002)
		for x: float in [0.043, 0.086, 0.129]:
			b.call("brz", s * x, 0.530, -0.140, 0.0055, 0.150, 0.006)
	b.call("brz", 0.0, 0.530, -0.140, 0.0055, 0.150, 0.006)
	b.call("brz", 0.0, 0.375, -0.140, 0.170, 0.010, 0.010, 0.002)
	for q: Array in [[0.696, 0.200, 0.018], [0.732, 0.152, 0.018], [0.768, 0.098, 0.018], [0.804, 0.046, 0.018]]:
		b.call("brz", 0.0, q[0], -0.140, q[1], q[2], 0.018, 0.003)
		b.call("gilt", 0.0, float(q[0]) + 0.004, -0.1215, float(q[1]) - 0.006, 0.002, 0.0008)
	b.call("gilt", 0.0, 0.838, -0.140, 0.009, 0.016, 0.009)
	# the bird: a body like a boat, two wings up, a neck, a tail (paper has two sides)
	var o := Vector3(0.0, 0.168, 0.02)
	var tri := func(q: Array) -> void:
		var v := PackedVector3Array()
		for e: Vector3 in q:
			v.append((o + e) * h)
		p.sheet("parch", [PackedVector3Array([v[0], v[1]]), PackedVector3Array([v[2], v[3]])], false, 1.0, true)
	for s: float in [-1.0, 1.0]:
		tri.call([Vector3(s * 0.010, 0.014, 0.018), Vector3(s * 0.010, 0.014, -0.016), Vector3(s * 0.058, 0.052, 0.006), Vector3(s * 0.054, 0.050, -0.010)])
		tri.call([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.002, 0.020), Vector3(s * 0.011, 0.018, -0.014), Vector3(s * 0.009, 0.018, 0.020)])
		tri.call([Vector3(s * 0.004, 0.012, 0.018), Vector3(0.0, 0.004, 0.022), Vector3(0.0, 0.046, 0.032), Vector3(0.0, 0.040, 0.036)])
		tri.call([Vector3(s * 0.004, 0.012, -0.012), Vector3(0.0, 0.004, -0.018), Vector3(0.0, 0.036, -0.036), Vector3(0.0, 0.030, -0.038)])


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


## a head and shoulders on a low plinth, 1.15 m, for the ancestors' niches; veil: the face is under a cloth. kind, what it wore: 0 the
## stepped crown and its pleated cloth, 1 a scribe's close cap, 2 a mantle drawn over the hair, 3 the tall fluted cap; hi: seen from near
static func bust(k: Kit, key := "brz", veil := false, kind := 0, hi := true) -> String:
	var nm := "bust_%s_%s%d%s" % [key, "v" if veil else "o", kind, "" if hi else "l"]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 70.0)
	p.prism("blk", Kit.cruci(0.33, 0.25, 2, 0.05), 0.0, 0.07, {"bot": true})
	p.prism(key, Kit.cruci(0.285, 0.205, 2, 0.04), 0.07, 0.115)
	if veil:
		_shroud(p, "musl", 88 if hi else 44)
		return nm
	var hw := 0.205 if kind != 1 else 0.212
	var n := 20 if hi else 12
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.695, 0.03)))
	Face.head(p, key, hw, 32 if hi else 14, 56 if hi else 24, hi and kind != 2)
	# the shoulders under their cloth, the collar in two bands, the stole's two ends
	var body := [[-2.84, 1.50, 0.86, -0.42], [-2.55, 1.56, 0.92, -0.42], [-2.32, 1.50, 0.90, -0.44], [-2.14, 1.28, 0.80, -0.47], [-2.02, 1.00, 0.70, -0.50], [-1.92, 0.74, 0.62, -0.51], [-1.86, 0.62, 0.585, -0.51]]
	var loft := func(rows: Array, grow: float, fold: float) -> Array:
		var out: Array = []
		for q: Array in rows:
			var row := PackedVector3Array()
			for i in n * 2 + 1:
				var a := TAU * i / (n * 2.0)
				var f := 1.0 + fold * sin(a * 11.0 + 0.6 * float(q[0])) * smoothstep(-1.9, -2.5, float(q[0]))
				var c := cos(a)
				row.append(Vector3(signf(c) * pow(absf(c), 0.86) * (float(q[1]) + grow) * f, q[0], -sin(a) * (float(q[2]) + grow) * f + float(q[3])) * hw)
			out.append(row)
		return out
	p.sheet(key, loft.call(body, 0.0, 0.022), true, 1.0)
	p.sheet(key, loft.call([[-1.90, 0.66, 0.58, -0.51], [-1.86, 0.72, 0.64, -0.51], [-1.72, 0.66, 0.60, -0.49], [-1.70, 0.60, 0.56, -0.48]], 0.0, 0.0), true, 1.0)
	p.sheet(key, loft.call([[-2.17, 1.28, 0.80, -0.47], [-2.13, 1.35, 0.87, -0.47], [-2.00, 1.03, 0.74, -0.50], [-1.99, 0.96, 0.69, -0.50]], 0.0, 0.0), true, 1.0)
	for s: float in [-1.0, 1.0]:
		var st: Array = []
		for q: Array in [[-1.95, 0.19, 0.20], [-2.10, 0.22, 0.33], [-2.30, 0.24, 0.445], [-2.55, 0.25, 0.525], [-2.84, 0.255, 0.475]]:
			st.append(PackedVector3Array([Vector3(s * (float(q[1]) - 0.115), q[0], float(q[2]) - 0.05) * hw, Vector3(s * (float(q[1]) - 0.105), q[0], float(q[2]) + 0.03) * hw, Vector3(s * (float(q[1]) + 0.105), q[0], float(q[2]) + 0.02) * hw,
				Vector3(s * (float(q[1]) + 0.115), q[0], float(q[2]) - 0.07) * hw]))
		p.sheet(key, st, false, s)
	_wear(p, key, hw, kind, n)
	p.pop()
	return nm


## a cloth thrown over a head on its plinth: tight on the crown, across from the ears to the shoulders (it does not know there is a neck),
## then down over the edge in folds that start where it stops touching anything. Its folds are round outside and tight inside, unevenly spaced
static func _shroud(p: Kit, key: String, n: int) -> void:
	var rows: Array = []
	for q: Array in [[1.076, 0.004, 0.005, 1.0, 0.0], [1.070, 0.055, 0.065, 1.0, 0.0], [1.048, 0.110, 0.130, 1.0, 0.0], [1.005, 0.156, 0.184, 1.0, 0.0], [0.940, 0.190, 0.222, 1.0, 0.0], [0.850, 0.210, 0.242, 1.0, 0.002],
			[0.750, 0.217, 0.244, 0.98, 0.006], [0.650, 0.224, 0.242, 0.96, 0.013], [0.550, 0.240, 0.240, 0.92, 0.021], [0.450, 0.266, 0.242, 0.86, 0.027], [0.350, 0.300, 0.250, 0.80, 0.030], [0.260, 0.332, 0.262, 0.74, 0.031],
			[0.180, 0.350, 0.274, 0.70, 0.033], [0.110, 0.358, 0.281, 0.68, 0.035], [0.050, 0.362, 0.285, 0.68, 0.037]]:
		var y: float = q[0]
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * i / n
			var w := a + 0.22 * sin(2.0 * a + 0.8) + 0.10 * sin(5.0 * a + 2.1) + 0.10 * (y - 0.4) * sin(3.0 * a + 0.4)
			var f := pow(absf(sin(5.5 * w)), 0.62) - 0.62
			f *= float(q[4]) * (0.72 + 0.28 * sin(3.0 * a + 1.9))
			var c := cos(a)
			var s := -sin(a)
			var e: float = q[3]
			row.append(Vector3(signf(c) * pow(absf(c), e) * (float(q[1]) + f), y + (0.016 * sin(2.0 * a + 0.5) + 0.010 * sin(5.5 * w + 1.0) * sin(5.5 * w)) * smoothstep(0.30, 0.05, y), 0.01 + signf(s) * pow(absf(s), e) * (float(q[2]) + f)))
		rows.append(row)
	p.sheet(key, rows, true, -1.0, true)


## what a head wears (its middle at the origin, hw its half width)
static func _wear(p: Kit, key: String, hw: float, kind: int, n: int) -> void:
	# the band over the brow: it follows the forehead, then the side of the head to behind the ears
	var ring := func(y: float, out: float, flat: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		var o := Face.outline(y)
		for i in n * 2 + 1:
			var a := TAU * i / (n * 2.0)
			var x := cos(a) * (o + out)
			var z := 0.0
			if sin(a) < 0.0:      # the front: the forehead's own curve, drawn a little toward a plain ellipse
				z = lerpf(maxf(Face.z(cos(a) * o * 0.995, y), 0.0) * 1.40, -sin(a) * 0.70, flat) + out
			else:
				z = -sin(a) * (1.36 + out)
			row.append(Vector3(x, y, z) * hw)
		return row
	var band := func(rows: Array) -> void:      # [y, out, flat]
		var r: Array = []
		for q: Array in rows:
			r.append(ring.call(q[0], q[1], q[2]))
		p.sheet(key, r, true, 1.0)
	match kind:
		0:
			band.call([[0.66, 0.0, 0.0], [0.67, 0.07, 0.0], [0.84, 0.085, 0.1], [0.85, 0.02, 0.1]])
			band.call([[0.83, 0.02, 0.1], [0.86, 0.045, 0.2], [1.02, 0.10, 0.5], [1.03, 0.0, 0.6]])
			for q: Array in [[0.90, 0.99, 1.32], [0.68, 1.32, 1.66], [0.44, 1.66, 2.10]]:
				p.prism(key, Kit.cruci(float(q[0]) * hw, float(q[0]) * hw * 1.04, 1, 0.24 * hw, Vector2(0, -0.32 * hw)), float(q[1]) * hw, float(q[2]) * hw, {"bot": true})      # (one deep step at a corner: three fine ones flicker, lit and dark by turns)
			# the cloth behind, in pleats, from the band out to the shoulders
			for s: float in [-1.0, 1.0]:
				var rows: Array = []
				for q: Array in [[0.98, 0.72, -0.10], [0.60, 0.92, -0.16], [0.10, 1.09, -0.28], [-0.55, 1.24, -0.34], [-1.20, 1.33, -0.30], [-1.80, 1.36, -0.16], [-2.12, 1.33, 0.02]]:
					var row := PackedVector3Array()
					for i in 17:
						var t := i / 16.0
						var out := float(q[1]) * (1.0 - 0.10 * t) + 0.018 * (1.0 if i % 2 == 0 else -1.0)
						row.append(Vector3(s * lerpf(out, 0.62 * out, t * t) - s * 0.0, q[0], float(q[2]) + lerpf(0.10, -1.30, t) + 0.02 * (1.0 if i % 2 == 0 else -1.0)) * hw)
					rows.append(row)
				p.sheet(key, rows, false, -s, true)
				var hem := PackedVector3Array()
				for r: PackedVector3Array in rows:
					hem.append(r[0])
				p.tube(key, hem, 0.045 * hw, 5)
		1:
			band.call([[0.70, 0.0, 0.0], [0.71, 0.045, 0.0], [0.80, 0.05, 0.0], [0.81, 0.015, 0.05]])
			var top: PackedVector3Array = ring.call(0.80, 0.022, 0.05)      # the cap over the skull: that ring drawn up to one point
			var dome: Array = []
			for q in 8:
				var t := q / 7.0 * PI * 0.5
				var row := PackedVector3Array()
				for v: Vector3 in top:
					row.append(Vector3(v.x * cos(t), v.y + 0.60 * hw * sin(t), lerpf(-0.36 * hw, v.z, cos(t))))
				dome.append(row)
			p.sheet(key, dome, true, 1.0)
			var r2: Array = []
			for y: float in [-0.35, 0.10, 0.50, 0.80]:      # the back of the cap, down to the nape
				var row := PackedVector3Array()
				for i in 13:
					var a := lerpf(0.30, PI - 0.30, i / 12.0)
					row.append(Vector3(cos(a) * (Face.outline(y) + 0.045), y, -sin(a) * 1.44 - 0.02) * hw)
				r2.append(row)
			p.sheet(key, r2, false, 1.0, true)
		2:
			var rows: Array = []
			for q: Array in [[1.36, 0.26, 0.10, -0.60], [1.30, 0.52, 0.34, -0.86], [1.14, 0.80, 0.52, -1.18], [0.82, 1.00, 0.58, -1.42], [0.40, 1.08, 0.44, -1.54], [-0.10, 1.11, 0.24, -1.56], [-0.70, 1.13, 0.10, -1.46], [-1.30, 1.20, 0.10, -1.36], [-1.80, 1.42, 0.24, -1.34],
					[-2.15, 1.62, 0.36, -1.36], [-2.60, 1.70, 0.38, -1.40]]:
				var row := PackedVector3Array()
				for i in 25:      # an open horseshoe, its two edges beside the face
					var a := lerpf(-0.60, PI + 0.60, i / 24.0) if float(q[0]) < 1.0 else lerpf(-0.60 - 0.97 * smoothstep(1.0, 1.36, float(q[0])), PI + 0.60 + 0.97 * smoothstep(1.0, 1.36, float(q[0])), i / 24.0)
					var z := -sin(a)
					var f := 1.0 + 0.014 * sin(a * 17.0) * smoothstep(0.6, -0.6, float(q[0]))
					row.append(Vector3(cos(a) * float(q[1]) * f, q[0], (float(q[2]) * z / 0.57 if z > 0.0 else -float(q[3]) * z) * f) * hw)
				rows.append(row)
			p.sheet(key, rows, false, -1.0, true)
			for e: int in [0, 24]:
				var hem := PackedVector3Array()
				for r: PackedVector3Array in rows:
					hem.append(r[e])
				p.tube(key, hem, 0.05 * hw, 5)
			band.call([[0.72, 0.0, 0.0], [0.73, 0.04, 0.0], [0.82, 0.04, 0.0], [0.83, 0.0, 0.0]])
		3:
			band.call([[0.66, 0.0, 0.0], [0.67, 0.06, 0.0], [0.80, 0.07, 0.1], [0.81, 0.02, 0.1]])
			var rows: Array = []
			for q: Array in [[0.80, 0.80, 0.70], [1.10, 0.80, 0.72], [1.60, 0.86, 0.80], [2.02, 0.94, 0.88]]:
				var row := PackedVector3Array()
				for i in 49:
					var a := TAU * i / 48.0
					var f := 1.0 - (0.035 if i % 2 == 0 else 0.0)
					row.append(Vector3(cos(a) * float(q[1]) * f, q[0], -sin(a) * float(q[2]) * f * 1.12 - 0.30) * hw)
				rows.append(row)
			p.sheet(key, rows, true, 1.0)
			p.prism(key, Kit.cruci(0.90 * hw, 0.92 * hw, 3, 0.12 * hw, Vector2(0, -0.30 * hw)), 2.00 * hw, 2.14 * hw, {"bot": true})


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
	# the hollow under the hood has an inner side: the living have it from their cloth's own shader (both sides drawn), stone has not, and one
	# saw the wall behind through the side of the head. Black, as an undercut is
	var top := -INF
	for u: Vector3 in to.v:
		top = maxf(top, u.y)
	var dk: Variant = p.buf("blk")
	for j in range(0, to.i.size(), 3):
		var a: Vector3 = to.v[to.i[j]]
		var b: Vector3 = to.v[to.i[j + 1]]
		var c: Vector3 = to.v[to.i[j + 2]]
		if minf(a.y, minf(b.y, c.y)) < top - 0.50:
			continue
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1e-14:
			continue
		n = n.normalized()      # (a face wound clockwise looks the other way from its cross product: this is the way in)
		var i0: int = dk.v.size()
		for u: Vector3 in [a, c, b]:
			dk.v.append(u)
			dk.n.append(n)
			dk.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			dk.u.append(Vector2(u.x + u.z, -u.y))
			dk.i.append(i0 + dk.v.size() - 1 - i0)
	return nm


# ------------------------------------------------------------------ doors and grids
## one bronze leaf w by h, 0.09 thick, its foot at 0, hinged at x = 0 and running to +x: stepped panels, a grid of studs, a bar to pull
## (pulls: 1 on the side that looks along +z, 2 on the other, 3 on both, 0 on neither; sides, the same way: which of them is worked at all)
static func leaf(k: Kit, w: float, h: float, key := "brz", mirror := false, pulls := 3, sides := 3) -> void:
	var s := -1.0 if mirror else 1.0
	var X := func(x: float) -> float: return x * s
	var b := func(ky: String, xa: float, y0: float, z0: float, xb: float, y1: float, z1: float, ch: float, skip: String) -> void:
		k.bx(ky, minf(X.call(xa), X.call(xb)), y0, z0, maxf(X.call(xa), X.call(xb)), y1, z1, ch, skip)
	b.call(key, 0.0, 0.0, -0.035, w, h, 0.035, 0.0, "")
	for f: float in [-1.0, 1.0]:
		if not (sides & (1 if f > 0.0 else 2)):
			continue
		var z0 := 0.035 * f
		var z1 := 0.06 * f
		var bk := "n" if f > 0.0 else "s"      # (what lies on the leaf has no back)
		b.call(key, 0.0, 0.0, minf(z0, z1), 0.12, h, maxf(z0, z1), 0.008, bk)
		b.call(key, w - 0.12, 0.0, minf(z0, z1), w, h, maxf(z0, z1), 0.008, bk)
		b.call(key, 0.12, 0.0, minf(z0, z1), w - 0.12, 0.22, maxf(z0, z1), 0.008, bk)
		b.call(key, 0.12, h - 0.16, minf(z0, z1), w - 0.12, h, maxf(z0, z1), 0.008, bk)
		var n := maxi(3, int(h / 1.1))      # (never two rows: what is left between four panels is a cross, and the last door has a face hung on it)
		for j in n:
			var y0 := 0.22 + (h - 0.38) * j / n
			var y1 := 0.22 + (h - 0.38) * (j + 1) / n
			if j > 0:
				b.call(key, 0.12, y0 - 0.05, minf(z0, z1), w - 0.12, y0 + 0.05, maxf(z0, z1), 0.008, bk)
			for q in 2:
				var g := 0.09 + 0.09 * q
				var z2 := (0.035 + 0.012 * (q + 1)) * f
				b.call("brzb" if q == 0 else key, 0.12 + g, y0 + g + 0.02, minf(z0, z2), w - 0.12 - g, y1 - g - 0.02, maxf(z0, z2), 0.006, bk)
		if pulls & (1 if f > 0.0 else 2):
			b.call("brass", w - 0.09, h * 0.30, minf(0.06 * f, 0.13 * f), w - 0.05, h * 0.30 + 0.9, maxf(0.06 * f, 0.13 * f), 0.01, bk)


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
	for j in nx + 1:      # (the first and the last stand against the jambs: without them the bars across run out past the window)
		var x := clampf(-w * 0.5 + w * j / nx, -w * 0.5 + t * 0.5, w * 0.5 - t * 0.5)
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


## a case of bound books, in bays no wider than a board will carry. Two parts: the case, and what stands in it (which throws no shadow of
## its own). Five tones of leather, three heights, folios at the foot, in sets that were delivered as sets. used: up to that height
## somebody has had them out: spines pale from handling, nothing flush, gaps, a few lying down
const SPINES := ["bk.0", "bk.1", "bk.2", "bk.3", "bk.4"]


static func bookcase(k: Kit, t: Transform3D, w := 3.0, h := 4.1, v := 0, used := 0.0) -> void:
	var nm := "case_%d_%d" % [int(w * 100), int(h * 10)]
	var ys: Array[float] = [0.16]
	var want := [0.44, 0.40, 0.35, 0.33, 0.33, 0.31]
	while ys[-1] + float(want[mini(ys.size() - 1, 5)]) < h - 0.14:
		ys.append(ys[-1] + float(want[mini(ys.size() - 1, 5)]))
	var ex := (h - 0.14 - 0.16) / (ys[-1] - 0.16)
	for i in ys.size():
		ys[i] = 0.16 + (ys[i] - 0.16) * ex
	var bays := maxi(1, roundi(w / 0.98))
	var bw := (w - 0.12) / bays
	if not k.has_part(nm):
		var p := k.part(nm, 70.0)
		p.quad("wood", Vector3(-w * 0.5, 0, 0.02), Vector3(w * 0.5, 0, 0.02), Vector3(w * 0.5, h, 0.02), Vector3(-w * 0.5, h, 0.02), Vector3.BACK)
		for i in bays + 1:
			var x := -w * 0.5 + 0.06 + bw * i
			var e := i == 0 or i == bays
			var hw := 0.030 if e else 0.017
			x += (0.030 if i == bays else -0.030) if e else 0.0
			p.bx("wood", x - hw, 0.0, 0.0, x + hw, h, 0.45 if e else 0.415, 0.006, "bn")
		p.bx("wood", -w * 0.5, 0.0, 0.0, w * 0.5, 0.16, 0.47, 0.008, "bn")
		p.bx("wood", -w * 0.5 - 0.03, h - 0.12, 0.0, w * 0.5 + 0.03, h + 0.04, 0.51, 0.012, "n")
		p.bx("brass", -w * 0.5, h - 0.14, 0.45, w * 0.5, h - 0.12, 0.475)
		for r in range(1, ys.size() - 1):
			p.bx("wood", -w * 0.5 + 0.06, ys[r] - 0.028, 0.02, w * 0.5 - 0.06, ys[r], 0.40, 0.0, "new")
			for i in bays:      # (a name for the board, on brass)
				var x := -w * 0.5 + 0.06 + bw * (i + 0.5)
				p.quad("brass", Vector3(x - 0.05, ys[r] - 0.024, 0.4015), Vector3(x + 0.05, ys[r] - 0.024, 0.4015), Vector3(x + 0.05, ys[r] - 0.004, 0.4015), Vector3(x - 0.05, ys[r] - 0.004, 0.4015), Vector3.BACK)
		p.sol_box(-w * 0.5, 0.0, 0.0, w * 0.5, h, 0.47)
	var bn := "%s_%d%s" % [nm, v, "u" if used > 0.0 else ""]
	if not k.has_part(bn):
		var p := k.part(bn, 60.0)
		k.shadeless(bn)
		var g := RandomNumberGenerator.new()
		g.seed = 5201 + v * 131 + int(w * 100.0)
		for r in ys.size() - 1:
			for i in bays:
				var x0 := -w * 0.5 + 0.06 + bw * i + (0.017 if i > 0 else 0.0)
				var x1 := -w * 0.5 + 0.06 + bw * (i + 1) - (0.017 if i < bays - 1 else 0.0)
				if ys[r] + 0.10 < used:
					_had_out(p, g, x0, x1, ys[r], ys[r + 1] - ys[r] - 0.034)
				else:
					_in_sets(p, g, x0, x1, ys[r], ys[r + 1] - ys[r] - 0.034)
	k.put(nm, t)
	k.put(bn, t)


static func _in_sets(p: Kit, g: RandomNumberGenerator, x0: float, x1: float, y: float, clear: float) -> void:
	var x := x0 + 0.003
	while x < x1 - 0.022:
		var key: String = SPINES[g.randi() % 5]
		var fit := [0.205, 0.265, 0.315, 0.375].filter(func(q: float) -> bool: return q < clear - 0.012)
		var bh: float = fit[-1] if g.randf() < 0.62 or fit.size() < 2 else fit[-2]
		var t := g.randf_range(0.027, 0.056) * (1.25 if bh > 0.30 else 1.0)
		var lab := g.randi() % 3
		var n := g.randi_range(5, 15)
		for i in n:
			var tt := minf(t, x1 - 0.003 - x)
			if tt < 0.016:
				x = x1
				break
			var last := i == n - 1 or x1 - 0.003 - (x + tt) < 0.016      # (or there is no room for another: then this one's side is seen beside the upright)
			_book(p, key, x, tt, y, bh, 0.368, lab, (1 if i == 0 else 0) + (2 if last else 0), 0.17 + 0.3 * bh)
			x += tt


static func _had_out(p: Kit, g: RandomNumberGenerator, x0: float, x1: float, y: float, clear: float) -> void:
	var x := x0 + 0.008
	var tone := func() -> String: return "bk.w" if g.randf() < 0.42 else SPINES[g.randi() % 5]
	while x < x1 - 0.05:
		var roll := g.randf()
		if roll < 0.13:       # (it is on the floor by the window)
			x += g.randf_range(0.05, 0.17)
			continue
		if roll < 0.26 and x1 - x > 0.33:
			var yy := y
			for i in g.randi_range(2, 4):
				var t := g.randf_range(0.022, 0.048)
				var l := g.randf_range(0.21, 0.30)
				if yy + t > y + clear - 0.02:
					break
				var o := g.randf_range(0.0, 0.02)
				var zf := 0.372 + g.randf_range(-0.03, 0.015)
				p.bx(tone.call(), x + o, yy, zf - 0.19, x + o + l, yy + t, zf, 0.003, "n" if i > 0 else "bn")      # (it lies out over the one below, and one looks up at it)
				p.quad("parch", Vector3(x + o + 0.004, yy + 0.004, zf + 0.0005), Vector3(x + o + l - 0.004, yy + 0.004, zf + 0.0005), Vector3(x + o + l - 0.004, yy + t - 0.004, zf + 0.0005), Vector3(x + o + 0.004, yy + t - 0.004, zf + 0.0005), Vector3.BACK)
				yy += t
			x += 0.325
			continue
		var n := g.randi_range(2, 6)
		for i in n:
			var bh := minf(g.randf_range(0.17, 0.36), clear - 0.02)
			var t := g.randf_range(0.016, 0.046)
			var a := g.randf_range(0.10, 0.24) if i == n - 1 and g.randf() < 0.6 else 0.0
			if x + bh * sin(a) + t > x1 - 0.004:
				x = x1
				break
			p.push(Transform3D(Basis(Vector3.BACK, a), Vector3(x + bh * sin(a), y, 0)))
			_book(p, tone.call(), 0.0, t, 0.0, bh, 0.368 - g.randf_range(-0.012, 0.045), g.randi() % 4, 3, 0.16)
			p.pop()
			x += bh * sin(a) + t + 0.001


## one of them, its back to the room: a round back in three faces, the block of its pages, two fillets of gold and a label. ends: 1 its left
## side is seen, 2 its right, 3 both
static func _book(p: Kit, key: String, x: float, t: float, y: float, bh: float, zf: float, lab: int, ends: int, deep: float) -> void:
	var e := minf(t * 0.24, 0.010)
	var ax := [x + 0.0006, x + e, x + t - e, x + t - 0.0006]
	var az := [zf - 0.008, zf, zf, zf - 0.008]
	for i in 3:
		p.quad(key, Vector3(ax[i], y, az[i]), Vector3(ax[i + 1], y, az[i + 1]), Vector3(ax[i + 1], y + bh, az[i + 1]), Vector3(ax[i], y + bh, az[i]), Vector3(0.62 * (i - 1), 0, 1).normalized())
	# the block of its pages, four millimetres under its boards; a board one can see has an inside there. (The sides stood 0.6 mm beside the
	# back's own edges, and one ray in a hundred thousand found its way in)
	var zb := zf - deep
	var zp := zf - 0.008
	p.quad("parch", Vector3(ax[0], y + bh - 0.004, zp), Vector3(ax[3], y + bh - 0.004, zp), Vector3(ax[3], y + bh - 0.004, zb), Vector3(ax[0], y + bh - 0.004, zb), Vector3.UP)
	if ends & 1:
		p.quad(key, Vector3(ax[0], y, zb), Vector3(ax[0], y, zp), Vector3(ax[0], y + bh, zp), Vector3(ax[0], y + bh, zb), Vector3.LEFT)
		p.quad(key, Vector3(ax[0], y + bh - 0.004, zp), Vector3(ax[0], y + bh - 0.004, zb), Vector3(ax[0], y + bh, zb), Vector3(ax[0], y + bh, zp), Vector3.RIGHT)
	if ends & 2:
		p.quad(key, Vector3(ax[3], y, zp), Vector3(ax[3], y, zb), Vector3(ax[3], y + bh, zb), Vector3(ax[3], y + bh, zp), Vector3.RIGHT)
		p.quad(key, Vector3(ax[3], y + bh - 0.004, zb), Vector3(ax[3], y + bh - 0.004, zp), Vector3(ax[3], y + bh, zp), Vector3(ax[3], y + bh, zb), Vector3.LEFT)
	if lab == 3 or t < 0.02:
		return
	var zg := zf + 0.0007
	var tag := func(q: String, y0: float, y1: float) -> void:
		p.quad(q, Vector3(ax[1], y0, zg), Vector3(ax[2], y0, zg), Vector3(ax[2], y1, zg), Vector3(ax[1], y1, zg), Vector3.BACK)
	tag.call("gilt", y + bh * 0.13, y + bh * 0.13 + 0.0032)
	tag.call("gilt", y + bh * 0.87, y + bh * 0.87 + 0.0032)
	if lab < 2:
		var yl := y + bh * (0.66 if lab == 0 else 0.30)
		tag.call("bk.1" if key in ["bk.2", "bk.3", "bk.4"] else "bk.4", yl, yl + minf(bh * 0.13, 0.036))
	else:
		tag.call("gilt", y + bh * 0.70, y + bh * 0.70 + 0.0032)
		tag.call("gilt", y + bh * 0.30, y + bh * 0.30 + 0.0032)


## a picture's lamp: an arm out of the wall, a trough at the end of it turned back to what is below. +z is out of the wall
static func piclamp(k: Kit, out := 0.42, l := 0.30, glow := "g.lamp") -> String:
	var nm := "piclamp_%d_%d_%s" % [int(out * 100), int(l * 100), glow.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 45.0)
	k.shadeless(nm)
	p.bx("brass", -0.040, -0.040, 0.0, 0.040, 0.040, 0.012, 0.004, "n")
	p.tube("brass", Kit.bend(PackedVector3Array([Vector3(0, 0, 0.01), Vector3(0, 0.0, 0.07), Vector3(0, 0.085, out * 0.45), Vector3(0, 0.075, out)]), 0.05, 4), 0.0065, 6)
	p.push(Transform3D(Basis(Vector3(1, 0, 0), 0.75), Vector3(0, 0.060, out)))
	p.bx("brass", -l * 0.5, -0.012, -0.026, l * 0.5, 0.020, 0.026, 0.006)
	p.quad(glow, Vector3(-l * 0.47, -0.0135, 0.018), Vector3(l * 0.47, -0.0135, 0.018), Vector3(l * 0.47, -0.0135, -0.018), Vector3(-l * 0.47, -0.0135, -0.018), Vector3.DOWN)
	p.pop()
	return nm


## a bird folded out of one sheet of paper, nineteen centimetres across; it flies toward -z
static func bird(p: Kit, key: String) -> void:
	var nose := Vector3(0, 0.006, -0.082)
	var tail := Vector3(0, 0.026, 0.086)
	var k1 := Vector3(0, -0.020, -0.016)
	var k2 := Vector3(0, -0.014, 0.046)
	var f: Array = []
	for s: float in [-1.0, 1.0]:
		var s1 := Vector3(s * 0.004, 0.012, -0.018)
		var s2 := Vector3(s * 0.004, 0.010, 0.040)
		var w1 := Vector3(s * 0.058, 0.030, -0.014)
		var w2 := Vector3(s * 0.096, 0.046, 0.034)
		f.append_array([[nose, k1, s1], [k1, k2, s2, s1], [k2, tail, s2], [s1, w1, w2], [s1, w2, s2]])
	for q: Array in f:
		var n := ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[2] as Vector3) - (q[0] as Vector3)).normalized()
		p.face(key, PackedVector3Array(q), n)
		p.face(key, PackedVector3Array(q), -n)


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
		p.bx("parch", -0.105, 0.0, -0.148, 0.105, 0.003, 0.148, 0.0, "bt")
		p.panel("page.d" if j % 3 else "page.h", Vector3(0.105, 0.003, -0.148), Vector3(-0.105, 0.003, -0.148), Vector3(-0.105, 0.003, 0.148), Vector3(0.105, 0.003, 0.148), Vector3.UP)      # (the clerk sits on this side)
		p.pop()
	var sx := 0.55 if rng.randf() < 0.5 else -0.62
	p.bx("parch", sx - 0.11, 0.774, -0.2, sx + 0.11, 0.774 + rng.randf_range(0.05, 0.24), 0.1, 0.0, "b")
	p.bx("obs", -sx * 0.6 - 0.05, 0.774, 0.14, -sx * 0.6 + 0.05, 0.80, 0.22, 0.005)
	# the lamp is the desk's own: its parts repeated here so a desk is one thing
	p.prism("brass", _hex(0.09, 0.0), 0.774, 0.80)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.774, 0.22)))
	p.tube("brass", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 0.40, 0)]), 0.011, 6)
	p.prism("brass", _hex(0.08), 0.0, 0.025)
	shade(p, 0.36)
	p.pop()
	# the slide he writes on: a board drawn out from under the top, as low as the hands of one who sits; his sheet, and the black stone for the ink
	p.bx("wood", -0.36, 0.612, -0.615, 0.36, 0.630, -0.20, 0.004)
	p.bx("brass", -0.36, 0.609, -0.622, 0.36, 0.633, -0.612, 0.003)
	for s: float in [-1.0, 1.0]:
		p.bx("wood", s * 0.385 - 0.02, 0.60, -0.36, s * 0.385 + 0.02, 0.72, 0.28, 0.0, "t")
	p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.10, 0.10)), Vector3(-0.05, 0.630, -0.500)))
	p.bx("parch", -0.105, 0.0, -0.105, 0.105, 0.003, 0.140, 0.0, "bt")
	p.panel("page.h", Vector3(0.105, 0.003, -0.105), Vector3(-0.105, 0.003, -0.105), Vector3(-0.105, 0.003, 0.140), Vector3(0.105, 0.003, 0.140), Vector3.UP)
	p.pop()
	p.bx("obs", -0.30, 0.630, -0.54, -0.22, 0.650, -0.42, 0.004)
	# the stool
	p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4, 0.4)), Vector3(0, 0, -0.90)))
	p.bx("wood", -0.21, 0.42, -0.19, 0.21, 0.46, 0.19, 0.01)
	p.bx("velv", -0.19, 0.46, -0.17, 0.19, 0.50, 0.17, 0.015, "b")
	for s: float in [-1.0, 1.0]:
		p.bx("wood", s * 0.17 - 0.02, 0.0, -0.16, s * 0.17 + 0.02, 0.42, 0.16, 0.006, "b")
	p.sol_box(-0.21, 0.0, -0.19, 0.21, 0.42, 0.19)
	p.pop()
	p.sol_box(-0.85, 0.0, -0.40, 0.85, 0.9, 0.40)
	return nm


# ------------------------------------------------------------------ cloth
## a robe on a hook: the hook at y 2.05, the hem a hand off the floor (no `hook`: it stands on a yoke)
static func cape(k: Kit, key := "blkc", v := 0, hook := true) -> String:
	var nm := "cape_%s_%d%s" % [key, v, "" if hook else "_n"]
	if k.has_part(nm):
		return nm
	cape_on(k.part(nm, 60.0), key, v, hook)
	return nm


## the same, drawn into a kit at hand (a shop's window)
static func cape_on(p: Kit, key: String, v := 0, hook := true) -> void:
	var L := 1.33 + 0.08 * v
	var top := 1.90
	var rows: Array = []
	for q: Array in [[0.030, 0.050, 0.044, 0.0], [-0.012, 0.086, 0.050, 0.0], [-0.060, 0.170, 0.057, 0.1], [-0.105, 0.222, 0.062, 0.2], [-0.170, 0.238, 0.068, 0.3], [-0.42, 0.226, 0.074, 0.55], [-0.75, 0.232, 0.084, 0.8], [-1.05, 0.244, 0.094, 0.95], [-L, 0.254, 0.100, 1.0]]:
		var row := PackedVector3Array()
		for i in 41:
			var a := TAU * (i % 40) / 40.0
			var f := 0.020 * float(q[3]) * (0.62 * sin(a * 7.0 + v * 1.7 + 0.7 * sin(2.0 * a + v)) + 0.45 * sin(a * 13.0 + v * 2.9))      # (one deep fold in front reads as two legs)
			row.append(Vector3(sin(a) * (float(q[2]) + f), top + float(q[0]) - 0.004 * float(q[3]) * absf(sin(3.0 * a)), cos(a) * (float(q[1]) + 0.4 * f)))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	for s: float in [-1.0, 1.0]:      # the sleeves, hanging
		p.tube(key, Kit.bend(PackedVector3Array([Vector3(0, top - 0.115, s * 0.190), Vector3(0.0, top - 0.20, s * 0.262), Vector3(0.012 * s, top - 0.78 - 0.03 * v, s * 0.288)]), 0.07, 3), [0.045, 0.054, 0.060, 0.064, 0.074, 0.086], 10, true)
	if hook:
		p.tube("brass", PackedVector3Array([Vector3(0, 1.925, 0), Vector3(0, 2.045, 0), Vector3(0.022, 2.075, 0), Vector3(0.030, 2.055, 0)]), 0.0055, 5)


## what a robe hangs on when nobody is in it: a yoke that falls away to either side as a pair of shoulders does, thick at the neck, and a turned block
## where the collar lies (`neck`: its radius, its height over the yoke). A straight bar across a pole is a cross, and in a lit niche with the robe gone
## it is nothing else; with stays under it it is an umbrella; and a collar left open, a ring, throws a wheel on the wall. Closed it throws a head
## over the shoulders, which is what the stand is waiting for
static func yoke(k: Kit, key: String, y: float, w: float, neck: Vector2, r := 0.010) -> void:
	var line := PackedVector3Array()
	var thick: Array = []
	for i in 17:
		var t := i / 8.0 - 1.0
		line.append(Vector3(t * w, y - 0.36 * w * pow(absf(t), 1.5), 0.0))
		thick.append(r * lerpf(1.7, 0.8, sqrt(absf(t))))
	k.tube(key, line, thick, 8, true)
	var turned := PackedVector2Array()
	for q: Vector2 in [Vector2(0.0, 0.0), Vector2(0.0, 0.35), Vector2(0.78, 0.74), Vector2(1.0, 0.92), Vector2(0.95, 1.06), Vector2(0.55, 1.26)]:
		turned.append(Vector2(lerpf(r * 1.6, neck.x, q.x), y + neck.y * q.y))
	turned.append(Vector2(0.0, y + neck.y * 1.34))
	k.lathe_at(key, Vector2.ZERO, turned, 20)


## a dressmaker's form: what a small robe hangs on, and what is left in a lit niche when somebody has taken the robe. (There a yoke on a pole was a cross
## first and then, its shoulders falling, a sword in a stone.) Linen over a carved body with no arms and no head: a turned cap in the neck, a plate
## in either armhole, a tape round the waist and a seam down the front. x is its width, +z its front; `y` its shoulders, `w` half their width, `foot` where its pole stands
static func form(k: Kit, cloth: String, metal: String, tape: String, y: float, w: float, foot: float) -> void:
	var u := w / 0.136
	var ring := func(q: Array, out: float) -> PackedVector3Array:
		var o := PackedVector3Array()
		for i in 41:
			var a := TAU * (i % 40) / 40.0
			o.append(Vector3(sin(a) * (float(q[1]) * u + out), y + float(q[0]) * u, cos(a) * (float(q[2]) * u + out) + float(q[3]) * u))
		return o
	var body := [[0.118, 0.041, 0.038, -0.004], [0.092, 0.043, 0.040, -0.003], [0.072, 0.060, 0.045, -0.002], [0.050, 0.096, 0.052, 0.0], [0.026, 0.124, 0.058, 0.002],
		[0.0, 0.136, 0.064, 0.004], [-0.060, 0.131, 0.072, 0.006], [-0.140, 0.116, 0.077, 0.006], [-0.220, 0.104, 0.073, 0.004], [-0.300, 0.097, 0.068, 0.002],
		[-0.380, 0.104, 0.073, 0.0], [-0.455, 0.113, 0.079, -0.002], [-0.475, 0.109, 0.075, -0.002]]
	var rows: Array = []
	var seam := PackedVector3Array()
	for q: Array in body:
		rows.append(ring.call(q, 0.0))
		seam.append(rows[-1][0])
	k.sheet(cloth, rows, true, -1.0)
	k.tube(tape, seam, 0.0016, 5)
	k.sheet(tape, [ring.call([-0.293, 0.0972, 0.0682, 0.002], 0.0014), ring.call([-0.307, 0.0972, 0.0682, 0.002], 0.0014)], true, -1.0)
	var board := PackedVector2Array()
	for i in 28:
		board.append(Vector2(sin(TAU * i / 28.0) * 0.112 * u, (cos(TAU * i / 28.0) * 0.078 - 0.002) * u))
	k.prism(metal, board, y - 0.488 * u, y - 0.473 * u)
	k.tube(metal, PackedVector3Array([Vector3(0, foot, 0), Vector3(0, y - 0.48 * u, 0)]), 0.012, 10)
	var turn := func(at: float, pr: Array) -> void:
		var line := PackedVector2Array()
		for q: Vector2 in pr:
			line.append(Vector2(q.x * u, at + q.y * u))
		k.lathe_at(metal, Vector2.ZERO, line, 20)
	turn.call(y - 0.532 * u, [Vector2(0.012, 0.0), Vector2(0.021, 0.007), Vector2(0.023, 0.020), Vector2(0.034, 0.044)])
	turn.call(y + 0.114 * u, [Vector2(0.041, 0.0), Vector2(0.046, 0.004), Vector2(0.045, 0.012), Vector2(0.030, 0.021), Vector2(0.013, 0.028), Vector2(0.010, 0.038), Vector2(0.014, 0.048), Vector2(0.0, 0.056)])
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3(0, -1.45 * s, 0), Vector3(s, 0, 0), Vector3(0, 0, 1)), Vector3(0.119 * u * s, y - 0.050 * u, 0.005 * u)))
		k.lathe(metal, PackedVector2Array([Vector2(0.030, 0.0) * u, Vector2(0.030, 0.014) * u, Vector2(0.026, 0.018) * u, Vector2(0.0, 0.019) * u]), 20)
		k.pop()


## a hanging cloth w by h from its top edge at the origin, facing +z: folds, a little fuller at the foot
static func curtain(p: Kit, key: String, w: float, h: float, folds := 5, amp := 0.07, seed := 1.0, from_hem := false) -> void:
	var rows: Array = []
	var nx := folds * 8
	for j in 8:
		var t := j / 7.0
		var row := PackedVector3Array()
		for i in nx + 1:
			var u := float(i) / nx
			# the rings are at one distance from each other; further down each fold goes where it likes, takes from the one beside it, and no two
			# are as deep. And a fold is a loop, wider at its crest than where it comes from: a sine is a sheet of tin
			var way := u + t * (0.34 * sin(u * 11.0 + seed * 4.1) + 0.21 * sin(u * 23.0 + seed * 1.7)) / folds * smoothstep(0.0, 0.06, u) * smoothstep(1.0, 0.94, u)
			var a := amp * (0.38 + 0.62 * sqrt(t)) * (0.74 + 0.30 * sin(u * 9.0 + seed * 3.0) + 0.26 * t * sin(u * 31.0 + seed * 5.0))
			var f := way * TAU * folds + seed + 0.5 * sin(t * 2.0 + seed)
			# (round on its crest and leaning to one side, now this one, now that; with its top cut flat it was a row of boards)
			var lean := 0.24 * sin(u * 17.0 + seed * 2.0 + 0.8 * t)
			row.append(Vector3((u - 0.5) * w * (1.0 + 0.03 * t) - minf(0.30 * a, 0.09 * w / folds) * sin(2.0 * f), -h * t, (sin(f) + lean * sin(2.0 * f + 0.7)) * a + 0.25 * amp * t * sin(u * 5.0 + seed)))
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
	hem(p, key, rows, back, 1.0 if from_hem else -1.0)


## the two edges of a cloth that is drawn as two skins: from beside it one looked in between them. front, back: its rows as Kit.sheet had
## them; sg: the front's own side
static func hem(p: Kit, key: String, front: Array, back: Array, sg: float) -> void:
	for right: bool in [false, true]:
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for j in front.size():
			var f: PackedVector3Array = front[j]
			var r: PackedVector3Array = back[j]
			a.append(f[f.size() - 1 if right else 0])
			b.append(r[r.size() - 1 if right else 0])
		p.sheet(key, [a, b], false, -sg if right else sg)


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
		var hs := hw + 0.03      # (the stone begins behind the frame: edge to edge the two would lie in one plane)
		for s: float in [-1.0, 1.0]:
			p.bx(stone, minf(s * hs, s * panel.x * 0.5), 0.0, -back, maxf(s * hs, s * panel.x * 0.5), panel.y, deep - 0.05, 0.02, "nb" + ("w" if s > 0.0 else "e"))
		p.bx(stone, -hs, h + 0.03, -back, hs, panel.y, deep - 0.05, 0.0, "nbew")
		p.sol_box(-panel.x * 0.5, 0.0, -back, panel.x * 0.5, panel.y, deep)
		# what it is, for those who do not read: a plate, and on it a ring of cars going round between two rails. (The cars alone, on the
		# bare stone, were gold crumbs from across the square)
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, h + 0.24 + (panel.y - h - 0.24) * 0.5, deep - 0.055)))
		var ph := minf(0.44, (panel.y - h - 0.24) * 0.5 - 0.04)
		p.bx("brzb", -0.33, -ph, 0.0, 0.33, ph, 0.022, 0.006, "n")
		p.bx("blk", -0.30, -ph + 0.03, 0.0, 0.30, ph - 0.03, 0.026, 0.0, "n")
		var ry := ph - 0.12
		for q: float in [-0.052, 0.052]:
			var oval := PackedVector3Array()
			for j in 33:
				oval.append(Vector3(cos(TAU * j / 32.0) * (0.185 + q), sin(TAU * j / 32.0) * (ry + q), 0.027))
			p.tube("brass", oval, 0.006, 5)
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			p.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.185, sin(a) * ry, 0.026)))
			p.bx("gilt", -0.040, -0.034, 0.0, 0.040, 0.034, 0.018, 0.004, "n")
			p.pop()
		p.pop()
	var bz := maxf(0.012, deep - 0.12)      # (what is behind the cloth stands clear of the wall)
	p.quad("blkc", Vector3(-hw, 0.0, bz), Vector3(hw, 0.0, bz), Vector3(hw, h, bz), Vector3(-hw, h, bz), Vector3.BACK)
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


## a spray: a twig s long from c along d, and on it six sprigs of the card, each as large as the plant's own (a sprig of ginkgo is a hand and a
## half; drawn three times that, one to a card, the leaves in the House were as big as plates)
static func _spray(p: Kit, leaf: String, c: Vector3, d: Vector3, side: Vector3, s: float, lit: Vector3, g: RandomNumberGenerator) -> void:
	var u := side.normalized()
	p.tube("bark", PackedVector3Array([c, c + d * s * 0.93]), [0.0075, 0.003], 3)
	var n := d.cross(u)
	for j in 6:
		var t := 0.18 + 0.15 * j
		var turn := (1.0 if j % 2 == 0 else -1.0) * lerpf(1.15, 0.15, t) + g.randf_range(-0.22, 0.22)
		var e := (d * cos(turn) + u * sin(turn)).rotated(d, g.randf_range(-0.8, 0.8)).normalized()
		var w := s * g.randf_range(0.36, 0.48)
		card(p, leaf, c + d * s * t, e, n.cross(e).rotated(e, g.randf_range(-0.6, 0.6)), w, w, lit)


## a tree h high, its crown r across: a trunk that forks and goes on, limbs, twigs, sprigs of leaf at their ends (a card over 0.4 m is a spray of
## six). v: which one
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
	for i in n + 1:      # (the last is the trunk itself, going on: it used to end where its limbs began, sawn off)
		var lead := i == n
		var a := TAU * i / n + g.randf_range(-0.3, 0.3)
		var f := 1.0 if lead else g.randf_range(0.55, 1.0)
		var st := mid.lerp(top, f)
		var out := Vector3(cos(a), 0, sin(a))
		var en := st + out * r * (0.16 if lead else g.randf_range(0.62, 0.95)) + Vector3(0, h * (0.36 if lead else g.randf_range(0.12, 0.40)), 0)
		var kn := st.lerp(en, 0.45) + Vector3(0, h * (0.0 if lead else 0.045), 0) + out * r * (0.12 if lead else 0.08)
		var lb := Kit.bend(PackedVector3Array([st, kn, en]), r * 0.4, 3)
		var r2: Array = []
		for j in lb.size():
			r2.append(tk * lerpf(0.61 if lead else 0.52, 0.055, float(j) / (lb.size() - 1)))
		p.tube("bark", lb, r2, 6)
		for q in 6:
			var t := minf(1.0, 0.34 + 0.66 * (q + g.randf()) / 6.0) if q < 5 else 1.0
			var on := lb[mini(int(t * (lb.size() - 1)), lb.size() - 1)].lerp(lb[mini(int(t * (lb.size() - 1)) + 1, lb.size() - 1)], fposmod(t * (lb.size() - 1), 1.0))
			var c := on + Vector3(g.randf_range(-0.3, 0.3), g.randf_range(-0.12, 0.3), g.randf_range(-0.3, 0.3)) * r * 0.42
			p.tube("bark", PackedVector3Array([on, on.lerp(c, 0.55) + Vector3(0, 0.12 * on.distance_to(c), 0), c]), [tk * 0.10, tk * 0.075, tk * 0.045], 4)      # (what it grows on: a clump of leaves beside a branch floats)
			for m in 6:
				var th := g.randf() * TAU
				var up := g.randf_range(-0.35, 0.9)
				var d := Vector3(cos(th), up, sin(th)).normalized()
				var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).rotated(d, g.randf_range(-0.9, 0.9))
				var lit := ((c - cen).normalized() * 0.8 + Vector3.UP * 0.55 + d * 0.3).normalized()
				var s := size * g.randf_range(0.75, 1.3)
				if fill < 1.0 and g.randf() > fill:      # (a tree that has dropped most of it)
					continue
				if size > 0.40:
					_spray(p, leaf, c, d, side, s, lit, g)
				else:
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


# ------------------------------------------------------------------ water one can wash in
## a hand of clear water: the shared still water with its bed seen through it, and rings round every place something falls into it (`falls`: x, z in
## the frame xf, in the order of x). The shader knows one fall, so each has a piece of its own; its rings are spent where the next piece begins
static func basin(z: Node3D, xf: Transform3D, r: Rect2, y: float, falls: PackedVector2Array, tint := Vector3(0.030, 0.085, 0.060)) -> void:
	var cuts := PackedFloat32Array([r.position.x])
	for i in falls.size() - 1:
		cuts.append((falls[i].x + falls[i + 1].x) * 0.5)
	cuts.append(r.end.x)
	for i in cuts.size() - 1:
		var c := falls[i] if i < falls.size() else r.get_center()
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/water_still.gdshader")
		for u: Array in [["colour", tint], ["roughness", 0.03], ["metal", 0.0], ["shore", true], ["shore_foam", 0.0], ["clear_sigma", Vector3(1.4, 0.35, 0.55)], ["glow", 0.5], ["fountain_local", true]]:
			m.set_shader_parameter(u[0], u[1])
		Water.clear_material(m, 1.1)
		m.set_shader_parameter("caustic_scale", 2.6)
		m.set_shader_parameter("caustic_k", 0.5)
		if i < falls.size():
			m.set_shader_parameter("wk_fountain", Vector4(0.0, 0.0, 1.0, 0.0))
			m.set_shader_parameter("wk_fountain_k", Vector4(1.0 / 0.042, 2.4, 8.5, 0.0))      # (rings four centimetres apart, gone within a hand or two)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.UP)
		var q: Array = []
		for e: Vector2 in [Vector2(cuts[i], r.position.y), Vector2(cuts[i + 1], r.position.y), Vector2(cuts[i + 1], r.end.y), Vector2(cuts[i], r.end.y)]:
			q.append(xf.basis * Vector3(e.x - c.x, 0, e.y - c.y))      # (turned here and not by the node: the shader takes its rings for the world's)
		for j: int in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(q[j])
		_water_node(z, st.commit(), m, xf * Vector3(c.x, y, c.y), 0.0)


## streams from spouts: clear where they leave, drawn thin by their own speed (as much goes by at the foot as at the mouth), broken only where they land
static func streams(z: Node3D, xf: Transform3D, mouths: PackedVector3Array, v0: Vector3, y1: float, r: float) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fountain_jet.gdshader")
	for u: Array in [["water_tint", Vector3(0.55, 0.70, 0.68)], ["flow_rate", 1.7], ["flutter_amp", 0.0010], ["opacity", 0.9]]:
		m.set_shader_parameter(u[0], u[1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 16
	const M := 10
	var side := v0.cross(Vector3.UP).normalized()
	var lay := func(a: Array, b: Array) -> void:
		for q in M:
			for w: Array in [a[q], a[q + 1], b[q + 1], a[q], b[q + 1], b[q]]:
				st.set_normal((xf.basis * (w[1] as Vector3)).normalized())
				st.set_uv(w[2])
				st.set_color(w[3])
				st.add_vertex(xf * (w[0] as Vector3))
	for p: Vector3 in mouths:
		var T := (v0.y + sqrt(v0.y * v0.y + 19.62 * (p.y - y1))) / 9.81
		var prev: Array = []
		for i in N + 1:
			var u := float(i) / N
			var t := T * u
			var v := v0 + Vector3(0, -9.81 * t, 0)
			var c := p + v0 * t + Vector3(0, -4.905 * t * t, 0)
			var n := side.cross(v).normalized()
			var rr := r * sqrt(v0.length() / v.length())
			var foot := smoothstep(0.80, 1.0, u)
			var ring: Array = []
			for q in M + 1:
				var b := TAU * q / M
				var d := side * cos(b) + n * sin(b)
				ring.append([c + d * rr, d, Vector2(float(q) / M, lerpf(0.10 * u, 0.5, foot)), Color(1.0, 0.02 + 0.6 * foot, lerpf(0.42, 0.62, foot))])
			if i > 0:
				lay.call(prev, ring)
			prev = ring
		# ... and the bubbles it carries under, a hand's breadth of them
		var at := Vector3(p.x + v0.x * T, y1 + 0.0015, p.z + v0.z * T)
		prev = []
		for w: Vector2 in [Vector2(0.001, 0.80), Vector2(0.012, 0.72), Vector2(0.026, 0.40), Vector2(0.050, 0.0)]:
			var ring: Array = []
			for q in M + 1:
				var b := TAU * q / M
				ring.append([at + Vector3(cos(b), 0, sin(b)) * w.x, Vector3.UP, Vector2(float(q) / M, 0.45 + 8.0 * w.x), Color(1.0, 0.95, w.y)])
			if not prev.is_empty():
				lay.call(prev, ring)
			prev = ring
	_water_node(z, st.commit(), m, Vector3.ZERO, 0.3)


static func _water_node(z: Node3D, mesh: Mesh, m: Material, at: Vector3, before: float) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	mi.sorting_offset = before
	mi.layers = int(z.call("layers"))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
