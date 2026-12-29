extends RefCounted
## WHAT THE LOWER HOUSE LIVES WITH: robes on their poles, vats, beds, bowls, pots, curtains, crates. The undercroft and the quarters draw with these. Static
## functions that take the kit; those that return a name are parts (k.put them), the others are laid straight in. Metres, foot at the origin, front to +z.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")
const SH := "res://black_ninth/shaders/"


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])


static func circle(r: float, n := 40, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in n:
		out.append(c + V(cos(TAU * j / n), sin(TAU * j / n)) * r)
	return out


# ------------------------------------------------------------------ stuffs
## what a white robe is after so many dips: 0 raw wool, 1 to 8 a dye more each time, 9 the black from below. (Dyes take light away, each what the others left:
## after the third it is some brown or other, and after the sixth one has to be told which way it was going)
const DIPPED := [Vector3(0.560, 0.480, 0.370), Vector3(0.345, 0.018, 0.020), Vector3(0.265, 0.050, 0.010), Vector3(0.190, 0.072, 0.014), Vector3(0.092, 0.058, 0.022),
	Vector3(0.046, 0.046, 0.038), Vector3(0.024, 0.027, 0.040), Vector3(0.0165, 0.0130, 0.0215), Vector3(0.0115, 0.0105, 0.0120), Vector3(0.0032, 0.0030, 0.0040)]


static func materials(m: Object) -> void:
	if (m.get("added") as Dictionary).has("p.shade"):
		BnMats.again(m, "p.shade")
	else:      # the inside of a shade, lit from under it
		m.call("add", "p.shade", BnMats.paper(m, Vector3(1.0, 0.62, 0.28), 0.34, Vector3(0.25, 0.19, 0.12), {"flick": 1.0}))
	if (m.get("added") as Dictionary).has("dip.0"):
		for j in DIPPED.size():
			BnMats.again(m, "dip.%d" % j)
		for j in 8:
			for nm: String in ["dye." + str(BnPlan.EIGHT[j]), "run." + str(BnPlan.EIGHT[j]), "run.%d" % j]:
				BnMats.again(m, nm)
		return
	for j in DIPPED.size():
		BnMats.variant(m, "c.wool", "dip.%d" % j, {"tint": DIPPED[j], "gain": 1.0, "sat": 0.0, "nscale": 0.8, "macro_k": 0.25})
	for h: String in BnPlan.EIGHT:
		var c := BnMats.hue(h)
		if h == "white":
			c = Vector3(0.62, 0.60, 0.55)
		var full := c * (1.20 if h != "white" else 1.0) + Vector3(0.004, 0.004, 0.004)
		var skin := full.lerp(Vector3(0.42, 0.38, 0.34), 0.13)
		var deep: Vector3 = {"saffron": Vector3(0.27, 0.082, 0.0015), "gold": Vector3(0.19, 0.105, 0.006), "turquoise": full * 0.55}.get(h, full)      # (a vat of a light colour is a good deal darker than the cloth that comes out of it)
		if deep != full:
			skin = deep.lerp(Vector3(0.42, 0.38, 0.34), 0.06)
		dye(m, "dye." + h, {"dye": deep, "skin": skin, "drop": 2.6 + 0.4 * h1(BnPlan.EIGHT.find(h), 5)})
		dye(m, "run." + h, {"dye": full, "skin": full.lerp(Vector3(0.40, 0.36, 0.34), 0.20), "kind": 1})
	# what eight runnels turn into as one joins another: the first is one dye, the last is all of them
	var sum := Vector3.ONE
	for j in 8:
		var c := BnMats.hue(BnPlan.EIGHT[j])
		sum = Vector3(sum.x * (0.22 + 0.78 * c.x), sum.y * (0.22 + 0.78 * c.y), sum.z * (0.22 + 0.78 * c.z)) if j > 0 else c * 1.2
		dye(m, "run.%d" % j, {"dye": sum if j < 7 else Vector3(0.0045, 0.004, 0.005), "skin": sum.lerp(Vector3(0.10, 0.09, 0.09), 0.25) if j < 7 else Vector3(0.022, 0.020, 0.021), "kind": 1, "speed": 0.35 + 0.05 * j})


## what sways throws no shadow: a lamp that has one would be drawn anew with every breath of it
static func calm(m: Object, key: String) -> void:
	((m.get("added") as Dictionary)[key] as Dictionary)["cast"] = false


static func dye(m: Object, name: String, o: Dictionary) -> String:
	if not (m.get("added") as Dictionary).has(name):
		var s := ShaderMaterial.new()
		s.shader = load(SH + "bn_dye.gdshader")
		for q: String in o:
			s.set_shader_parameter(q, o[q])
		var c: Vector3 = o.get("dye", Vector3(0.1, 0.1, 0.1))
		m.call("add", name, {"mat": s, "cast": false, "gi": Color(minf(c.x, 0.8), minf(c.y, 0.8), minf(c.z, 0.8))})
	return name


## a width of cloth straight out of its vat, for a line (bn_wet.gdshader; UV 0..1, y from the rope down: O.cloth). The vat's own stuff `dye.*` is a liquid that lies flat
static func wet(m: Object, name: String, h: String) -> String:
	if (m.get("added") as Dictionary).has(name):
		return BnMats.again(m, name)
	var c := BnMats.hue(h) if h != "white" else Vector3(0.50, 0.47, 0.42)
	var s := ShaderMaterial.new()
	s.shader = load(SH + "bn_wet.gdshader")
	s.set_shader_parameter("alb", m.call("tex", "cloth.wool.fulled", "albedo"))
	s.set_shader_parameter("nrm", m.call("tex", "cloth.wool.fulled", "normal"))
	s.set_shader_parameter("dye", c)
	m.call("add", name, {"mat": s, "cast": false, "gi": Color(minf(c.x, 0.7), minf(c.y, 0.7), minf(c.z, 0.7))})
	return name


static func stain(m: Object, name: String, o: Dictionary) -> String:
	if not (m.get("added") as Dictionary).has(name):
		var s := ShaderMaterial.new()
		s.shader = load(SH + "bn_stain.gdshader")
		for q: String in o:
			s.set_shader_parameter(q, o[q])
		m.call("add", name, {"mat": s, "cast": false, "gi": Color(0, 0, 0)})
	return name


## lay one: a stain wants to know how far it is from its own middle, and Kit.flat tells it how far it is from the middle of the zone (then it is not there at all).
## Its middle is the kit's origin; poly: its rectangle, in its own metres, however the kit is turned or scaled
static func spill(k: Kit, key: String, poly: PackedVector2Array, y := 0.004) -> void:
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var up := (k.xf.basis * Vector3.UP).normalized()
	var t := (k.xf.basis * Vector3.RIGHT).normalized()
	for p: Vector2 in poly:
		b.v.append(k.xf * Vector3(p.x, y, p.y))
		b.n.append(up)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
		b.u.append(p)
	for j in poly.size() - 2:
		b.i.append_array(PackedInt32Array([base, base + j + 1, base + j + 2]))


# ------------------------------------------------------------------ cloth
## A ROBE ON ITS POLE (part): the long coat of the high passes, hung by its sleeves from a pole along x, whose middle is the origin; 1.98 m across, 1.55 long,
## it looks to +z. key: its stuff; o: low (another stuff below the line it was let down to), line (metres that line is over its hem), sash (a key), kind (its folds)
static func robe(k: Kit, key: String, o := {}) -> String:
	var kind: int = o.get("kind", 0)
	var low: String = o.get("low", "")
	var nm := "robe%d_%s_%s" % [kind, key.replace(".", ""), low.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var L := 1.52
	var line: float = o.get("line", 0.62)
	var n := 56
	var at := func(a: float, t: float, grow: float) -> Vector3:      # round the body, down it
		var hw := lerpf(0.325, 0.43, smoothstep(0.0, 1.0, t)) + 0.012 * sin(t * 7.0 + kind)
		var hd := lerpf(0.034, 0.125, pow(t, 0.75))
		var f := (0.030 * sin(8.0 * a + 1.3 * sin(t * 2.6 + kind) + kind) + 0.013 * sin(19.0 * a + 2.0 * t + kind * 1.7)) * pow(t, 0.7)
		var s := sin(a)
		var c := cos(a)
		return W(signf(s) * pow(absf(s), 0.78) * (hw + grow) + 0.010 * sin(t * 4.0 + kind * 2.0) * t, 0.032 - t * L + 0.022 * sin(3.0 * a + kind) * t, signf(c) * pow(absf(c), 0.85) * (hd + grow) + f)
	var edge := func(a: float) -> float:      # the line of the last dip, which is never straight
		return 1.0 - (line + 0.045 * sin(2.0 * a + kind) + 0.02 * sin(7.0 * a)) / L
	for q: Array in ([[key, 0.0, 1.0]] if low == "" else [[key, 0.0, -1.0], [low, -1.0, 1.0]]):
		var rows: Array = []
		var m := 13 if low == "" else 8
		for r in m + 1:
			var row := PackedVector3Array()
			for c in n + 1:
				var a := TAU * c / n
				var e: float = edge.call(a)
				var t := lerpf(e if float(q[1]) < 0.0 else float(q[1]), e if float(q[2]) < 0.0 else float(q[2]), float(r) / m)
				row.append(at.call(a, t, 0.0))
			rows.append(row)
		p.sheet(q[0], rows, true, -1.0)
	# its two sleeves: a hand's breadth longer than an arm, as they are worn in the cold
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for r in 9:
			var t := r / 8.0
			var x := lerpf(0.29, 0.99, t)
			var d := lerpf(0.30, 0.47, smoothstep(0.0, 0.8, t)) + 0.012 * sin(t * 9.0 + kind)
			var row := PackedVector3Array()
			for c in 25:
				var a := TAU * c / 24.0
				var u := 0.5 - 0.5 * cos(a)      # 0 on the pole, 1 at the lowest
				var side := sin(a)
				row.append(W(s * (x + 0.02 * u * t), 0.036 - d * u, side * (0.036 + 0.045 * u * (1.0 - u) * 2.0) + (0.016 * sin(u * 9.0 + x * 9.0 + kind) + 0.012 * sin(x * 21.0 + kind)) * u))
			rows.append(row)
		p.sheet(key, rows, true, s)
		var rim := PackedVector3Array()
		for c in 25:
			rim.append((rows[8] as PackedVector3Array)[c] + W(s * 0.004, 0, 0))
		p.tube(key, rim, 0.007, 5)
	# where it is lapped over in front, and its sash still through the loops
	var lap := PackedVector3Array()
	for r in 9:
		var t := r / 8.0
		lap.append((at.call(lerpf(-0.42, 0.50, minf(1.0, t * 1.7)), t * 0.93, 0.0) as Vector3) + W(0, 0, 0.010))
	p.tube(key, Kit.bend(lap, 0.06, 3), 0.014, 6)
	if o.has("sash"):      # it hangs through its two loops as it was left, and its ends hang from the knot
		var belt := PackedVector3Array()
		for c in 13:
			var u := c / 6.0 - 1.0
			belt.append((at.call(u * 1.25, 0.47 + 0.060 * (1.0 - u * u), 0.0) as Vector3) + W(0, 0, 0.012))
		p.tube(o["sash"], belt, 0.013, 6)
		var knot: Vector3 = belt[6] + W(0.0, 0.0, 0.012)
		p.ball(o["sash"], knot, 0.026, 10, 0.8)
		for q: Array in [[-1.0, 0.34], [1.0, 0.41]]:
			var end := PackedVector3Array()
			for c in 7:
				var t := c / 6.0
				end.append(knot + W(float(q[0]) * (0.012 + 0.045 * sqrt(t)) + 0.010 * sin(t * 6.0 + kind), -float(q[1]) * t, 0.010 + 0.030 * t))
			p.tube(o["sash"], end, [0.014, 0.012, 0.011, 0.011, 0.011, 0.012, 0.019], 6, true)
	p.tube("n.pale", PackedVector3Array([W(-1.09, 0.0, 0.0), W(1.09, 0.0, 0.0)]), 0.023, 8, true)
	return nm


## A CLOAK ON ITS PEG (part): it hangs from the origin, the wall behind it is z 0; 1.46 m long, its hood falls forward over the peg. key: its stuff; hood false: an
## apron by its loop
static func hung(k: Kit, key := "c.black", hood := true) -> String:
	var nm := "hung_%s%s" % [key.replace(".", ""), "" if hood else "_a"]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var L := 1.46 if hood else 0.98
	var rows: Array = []
	for r in 23:
		var t := r / 22.0
		var hw := lerpf(0.030, 0.185, smoothstep(0.0, 0.17, t)) + 0.105 * smoothstep(0.14, 1.0, t) if hood else lerpf(0.05, 0.27, smoothstep(0.0, 0.34, t))
		var dp := lerpf(0.045, 0.105, smoothstep(0.0, 0.2, t)) + 0.030 * sin(t * PI) if hood else 0.030 + 0.012 * sin(t * PI)
		var row := PackedVector3Array()
		for c in 57:
			var u := c / 56.0 * 2.0 - 1.0
			var a := u * PI * 0.5
			var f := (sin(u * 17.0 + 1.3 * sin(t * 2.6)) * (0.006 + 0.024 * t) + 0.007 * sin(u * 39.0 + 1.0) * t) * (1.0 if hood else 0.35)
			row.append(W(sin(a) * (hw + f * absf(sin(a))), 0.015 - L * t - 0.012 * sin(u * 5.0) * t, 0.010 + cos(a) * (dp + f)))
		rows.append(row)
	O.cloth(p, key, rows)
	if hood:
		var h: Array = []
		for r in 12:      # the hood, empty, hanging from its point
			var t := r / 11.0
			var hw := lerpf(0.020, 0.125, smoothstep(0.0, 0.55, t)) + 0.02 * t
			var row := PackedVector3Array()
			for c in 21:
				var u := c / 20.0 * 2.0 - 1.0
				var a := u * PI * 0.52
				row.append(W(sin(a) * hw, 0.022 - 0.34 * t - 0.035 * cos(a) * t, 0.055 + cos(a) * (0.030 + 0.085 * sin(t * 2.3)) + 0.006 * sin(u * 14.0 + t * 4.0)))
			h.append(row)
		O.cloth(p, key, h)
	p.tube("n.iron", PackedVector3Array([W(0, -0.012, -0.01), W(0, -0.004, 0.105), W(0, 0.020, 0.125)]), 0.0085, 6, true)
	return nm


## a curtain (laid in) from a to b over the floor, its rail at y1, its hem at y0; drawn: how much of its way is left open, from b's end. O.cloth's stuffs
static func curtain(k: Kit, key: String, a: Vector2, b: Vector2, y0: float, y1: float, o := {}) -> void:
	var L := a.distance_to(b)
	var shut: float = 1.0 - float(o.get("drawn", 0.0))
	var folds: float = o.get("folds", L * 5.0)
	var amp: float = float(o.get("amp", 0.035)) * (1.0 + 1.2 * (1.0 - shut))
	var seed: float = o.get("seed", 1.0)
	k.push(Transform3D(Basis(Vector3.UP, atan2(-(b - a).y, (b - a).x)), W(a.x, 0, a.y)))
	var nc := maxi(12, int(folds * 8.0))
	var rows: Array = []
	for r in 12:
		var t := r / 11.0
		var row := PackedVector3Array()
		for c in nc + 1:
			var u := float(c) / nc
			row.append(W(L * shut * u + 0.02 * sin(u * 23.0 + seed) * t, lerpf(y1, y0, t) + 0.012 * sin(u * 31.0 + seed) * t, amp * (0.45 + 0.55 * t) * sin(u * folds * TAU + 0.8 * sin(t * 2.2 + seed) + seed) + 0.02 * t * sin(u * 6.0 + seed)))
		rows.append(row)
	O.cloth(k, key, rows)
	if o.get("rail", true):
		k.tube("n.iron", PackedVector3Array([W(-0.06, y1 + 0.018, 0), W(L + 0.06, y1 + 0.018, 0)]), 0.011, 6, true)
	k.pop()


# ------------------------------------------------------------------ a vat
## A VAT (part): staves in two hoops, half of it in the floor; r across its outside, its rim h over the floor, the dye `fill` over it. hue: what is in it; its rim and
## what has run down its side are that colour
static func vat(k: Kit, hue: String, r := 1.55, h := 0.55, fill := 0.42) -> String:
	var nm := "vat_" + hue
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var t := 0.13
	for j in 36:
		p.push(Kit.radial(TAU * j / 36.0))
		var w := r * PI / 36.0 - 0.004
		p.bx("n.tar", r - t, 0.0, -w, r, h - 0.02 + 0.010 * sin(j * 2.3), w, 0.010, "b")
		p.pop()
	p.lathe("n.beam", PackedVector2Array([V(r - t + 0.01, 0.0), V(r - 0.012, 0.0), V(r - 0.012, h - 0.05)]), 48)
	for y: float in [0.13, 0.36]:
		p.lathe("n.iron", PackedVector2Array([V(r - 0.004, y - 0.034), V(r + 0.010, y - 0.032), V(r + 0.012, y + 0.032), V(r - 0.004, y + 0.034)]), 48)
	# the rim, coloured as far as arms have leant on it
	p.lathe("c." + hue, PackedVector2Array([V(r + 0.014, h - 0.055), V(r + 0.016, h - 0.012), V(r - 0.012, h + 0.010), V(r - t + 0.012, h + 0.008), V(r - t - 0.012, h - 0.014), V(r - t - 0.012, fill - 0.03)]), 48)
	p.flat("dye." + hue, circle(r - t - 0.004, 48), fill)
	for j in 11:      # what has run down
		var a := TAU * (j + 0.7 * h1(j, 3 + hue.length())) / 11.0
		var l := 0.12 + 0.36 * h1(j, 9 + hue.length())
		p.push(Kit.radial(a))
		p.tube("l." + hue if hue != "white" else "c.white", PackedVector3Array([W(r + 0.010, h - 0.02, 0.0), W(r + 0.017, h - 0.05, 0.0), W(r + 0.013, h - 0.05 - l * 0.5, 0.006), W(r + 0.013, h - 0.05 - l, 0.004)]), [0.022, 0.017, 0.010, 0.015], 6, true)
		p.pop()
	return nm


# ------------------------------------------------------------------ light
## WHAT THE ROOMS THROW BACK of their own light, baked on the first visit (z.bounce). Two things about such a box that cost an evening:
##  - a mesh takes the light of TWO boxes and no more, and a zone's walls are one mesh to a stone: so of the boxes of all these rooms the two nearest to the eye
##    are lit, and no others. With five of them a wall of the lobby had the Comb's light on the one half and none on the other;
##  - a box is as large as its longest side in every direction, or a half or a quarter of that, and what it is more than was asked for it grows out of its first
##    corner. `grow`: which way (x, z: 1 or -1), away from the court, whose sky it would put out.
## boxes: [{a, b: two corners in the zone's axes, grow: Vector2, sub, far: how much farther away it counts than it is}]
static var _lit := {}


static func bounced(z: Node3D, host: Node, boxes: Array) -> void:
	for j in boxes.size():
		var q: Dictionary = boxes[j]
		var a: Vector3 = q["a"]
		var d: Vector3 = (q["b"] as Vector3) - a
		var g: Vector2 = q.get("grow", Vector2.ONE)
		var yaw := (0.0 if g.y > 0.0 else PI * 0.5) if g.x > 0.0 else (PI if g.y < 0.0 else -PI * 0.5)
		z.call("bounce", a + d * 0.5, d if g.x * g.y > 0.0 else W(d.z, d.y, d.x), {"yaw": yaw, "energy": 1.0, "prop": 0.6, "more": j > 0, "sub": q.get("sub", VoxelGI.SUBDIV_128),
			"without": ["flame", "flame.b", "p.oil", "p.lant", "p.bone", "p.dark", "p.shade", "p.gut"]})
	var st := {"t": 0.0}
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if float(st["t"]) > 0.0:
			return
		st["t"] = 0.2
		var e: Vector3 = z.global_transform.affine_inverse() * (host.get("cam") as Camera3D).global_position
		var mine: Array = []
		for j in boxes.size():
			var v := z.get_node_or_null("GI" if j == 0 else "GI%d" % (j + 1)) as VoxelGI
			if v != null:
				var q: Dictionary = boxes[j]
				mine.append([e.distance_to(e.clamp(q["a"], q["b"])) * float(q.get("far", 1.0)) - (0.8 if v.visible else 0.0), v])
		_lit[z.get_instance_id()] = mine
		var all: Array = []
		for id: int in _lit:
			var o := instance_from_id(id) as Node3D
			if o != null and o.is_visible_in_tree():
				all.append_array(_lit[id])
		all.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
		for q: Array in mine:
			var on := all.find(q) < 2 and float(q[0]) < 18.0
			if (q[1] as VoxelGI).visible != on:
				(q[1] as VoxelGI).visible = on)


# ------------------------------------------------------------------ lamps
## a lamp that hangs: a cup of oil on three wires, and over it a parasol of black tin in eight folds, which catches the smoke and throws the light down (part;
## `hood` puts it with its flame). Hung from the origin, `drop` metres down to the crown; what it lights begins at y -(drop + 0.46 r + 0.08). lit false: nobody has filled it
static func shade(k: Kit, drop := 0.5, r := 0.30, lit := true) -> String:
	var nm := "shade_%d_%d_%s" % [roundi(drop * 100.0), roundi(r * 100.0), "l" if lit else "d"]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)
	var y := -drop
	var over: Array = []
	var under: Array = []
	var rim := PackedVector3Array()
	for q in 5:
		var t := q / 4.0
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for c in 33:
			var th := TAU * c / 32.0
			var f := cos(th * 8.0) * t
			var rad := lerpf(0.030, r, t) * (1.0 + 0.045 * f)
			var h := y - r * 0.46 * pow(t, 1.5) + r * 0.07 * f
			a.append(W(cos(th) * rad, h, sin(th) * rad))
			b.append(W(cos(th) * rad * 0.985, h - 0.007, sin(th) * rad * 0.985))
			if q == 4:
				rim.append(W(cos(th) * rad, h - 0.003, sin(th) * rad))
		over.append(a)
		under.append(b)
	p.sheet("n.iron", over, true, 1.0)
	p.sheet("p.shade" if lit else "n.felt", under, true, -1.0)
	p.tube("n.brz", rim, 0.0045, 4)
	p.lathe("n.brz", PackedVector2Array([V(0.036, y - 0.006), V(0.042, y + 0.008), V(0.018, y + 0.022), V(0.025, y + 0.037), V(0.010, y + 0.058), V(0.0, y + 0.072)]), 14)
	p.tube("n.iron", PackedVector3Array([W(0, y + 0.066, 0), W(0, 0, 0)]), 0.007, 5)
	var yb := y - r * 0.46 - 0.10
	p.lathe("n.brz", PackedVector2Array([V(0.0, yb - 0.050), V(0.026, yb - 0.046), V(0.046, yb - 0.022), V(0.052, yb), V(0.045, yb), V(0.040, yb - 0.010), V(0.0, yb - 0.010)]), 16)
	for j in 3:
		var th := TAU * j / 3.0 + 0.3
		p.tube("n.iron", PackedVector3Array([W(cos(th) * 0.048, yb, sin(th) * 0.048), W(cos(th) * r * 0.55, y - r * 0.46 * 0.408 - 0.008, sin(th) * r * 0.55)]), 0.0028, 4)
	return nm


static func hood(k: Kit, at: Transform3D, drop := 0.5, r := 0.30, lit := true) -> void:
	k.put(shade(k, drop, r, lit), at)
	if lit:
		k.put(O.flame(k, 0.022, 0.080), at * Transform3D(Basis.IDENTITY, W(0, -drop - r * 0.46 - 0.112, 0)))


## a small paper lamp that stands (part), 0.34 high; a frame of black lacquer round oiled paper
static func low(k: Kit, key := "p.oil", h := 0.34, r := 0.105) -> String:
	var nm := "low_%s_%d_%d" % [key.replace(".", ""), roundi(h * 100.0), roundi(r * 1000.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	k.shadeless(nm)
	p.bx("n.lac", -r - 0.018, 0.0, -r - 0.018, r + 0.018, 0.04, r + 0.018, 0.005, "b")
	p.bx("n.lac", -r - 0.018, h - 0.03, -r - 0.018, r + 0.018, h, r + 0.018, 0.005)
	for j in 4:
		p.push(Transform3D(Basis(Vector3.UP, j * PI * 0.5), Vector3.ZERO))
		p.quad(key, W(-r, 0.04, r), W(r, 0.04, r), W(r, h - 0.03, r), W(-r, h - 0.03, r), Vector3.BACK)
		p.bx("n.lac", r - 0.004, 0.04, r - 0.004, r + 0.010, h - 0.03, r + 0.010, 0.002, "tb")
		p.bx("n.lac", -r, h * 0.55, r, r, h * 0.55 + 0.008, r + 0.005, 0.0, "n")
		p.pop()
	return nm


# ------------------------------------------------------------------ what one sleeps on
## A BED ON THE FLOOR (part): a pallet of felt 1.84 by 0.72 along x, its head at -x; kind 0 made, the blanket folded square at the foot; 1 slept in, the blanket thrown
## back; 2 stripped to the boards, the blanket rolled; 3 a blanket drawn over whoever is under it (nobody is)
static func pallet(k: Kit, kind := 0, key := "c.wool", under := "n.felt") -> String:
	var nm := "pallet%d_%s_%s" % [kind, key.replace(".", ""), under.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	if kind != 2:
		p.bx(under, -0.92, 0.0, -0.36, 0.92, 0.075, 0.36, 0.030, "b")
	else:
		p.bx("n.reed", -0.92, 0.0, -0.36, 0.92, 0.014, 0.36, 0.004, "b")
		p.tube(key, PackedVector3Array([W(0.70, 0.10, -0.32), W(0.72, 0.10, 0.32)]), 0.095, 14, true)
	if kind != 2:      # a hard round pillow, tied at its ends
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(-0.74, 0.075 + 0.062, -0.24)))
		p.lathe("c.sack", PackedVector2Array([V(0.0, 0.0), V(0.030, 0.006), V(0.058, 0.03), V(0.064, 0.10), V(0.066, 0.24), V(0.064, 0.38), V(0.058, 0.45), V(0.030, 0.474), V(0.0, 0.48)]), 14)
		p.pop()
	if kind == 0:
		for j in 4:
			p.bx(key, 0.44 + 0.006 * (j % 2), 0.075 + 0.036 * j, -0.27 + 0.008 * (j % 3), 0.86 - 0.008 * (j % 2), 0.110 + 0.036 * j, 0.27 - 0.006 * (j % 2), 0.014, "")
	elif kind == 1 or kind == 3:
		var rows: Array = []
		for r in 19:
			var t := r / 18.0
			var row := PackedVector3Array()
			for c in 21:
				var u := 1.0 - c / 20.0 * 2.0      # (from the one side to the other, so that it is the upper side that is drawn)
				var x := lerpf(-0.46 if kind == 3 else 0.02, 0.90, t)
				var body := 0.17 * exp(-pow(u / 0.42, 2.0)) * (0.72 + 0.28 * sin(t * 3.2 + 0.4)) if kind == 3 else 0.055 * absf(sin(u * 3.1 + t * 5.0)) + 0.10 * exp(-pow((t - 0.10) / 0.16, 2.0)) * (0.6 + 0.4 * sin(u * 5.0))
				var over := maxf(0.0, absf(u) * 0.47 - 0.36)
				row.append(W(x + 0.03 * sin(u * 4.0 + kind), maxf(0.006, 0.090 + body - over * 1.0 + 0.012 * sin(u * 11.0 + t * 13.0)), clampf(u * 0.47, -0.375 - over * 0.2, 0.375 + over * 0.2)))
			rows.append(row)
		O.cloth(p, key, rows)
	return nm


# ------------------------------------------------------------------ what one eats from
## a pot with a belly (part): r its widest, on three short feet, two ears; key its metal
static func pot(k: Kit, r := 0.34, key := "n.iron2", lid := false) -> String:
	var nm := "pot_%d_%s_%s" % [roundi(r * 100.0), key.replace(".", ""), "l" if lid else ""]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var h := r * 1.36
	p.lathe(key, PackedVector2Array([V(0.0, 0.05), V(r * 0.45, 0.055), V(r * 0.86, r * 0.34), V(r, r * 0.74), V(r * 0.93, r * 1.08), V(r * 0.80, h - 0.03), V(r * 0.80, h - 0.03), V(r * 0.92, h), V(r * 0.90, h + 0.014), V(r * 0.76, h - 0.02), V(r * 0.86, r * 1.02)]), 30)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		p.tube(key, PackedVector3Array([W(cos(a) * r * 0.52, r * 0.22, sin(a) * r * 0.52), W(cos(a) * r * 0.60, 0.0, sin(a) * r * 0.60)]), [r * 0.10, r * 0.055], 7, true)
	for s: float in [-1.0, 1.0]:
		p.tube(key, Kit.bend(PackedVector3Array([W(s * r * 0.90, h * 0.76, -r * 0.18), W(s * r * 1.20, h * 0.84, -r * 0.16), W(s * r * 1.20, h * 0.84, r * 0.16), W(s * r * 0.90, h * 0.76, r * 0.18)]), 0.05, 3), r * 0.045, 7)
	if lid:
		p.lathe("n.beam", PackedVector2Array([V(r * 0.86, h + 0.004), V(r * 0.86, h + 0.034), V(r * 0.86, h + 0.034), V(0.0, h + 0.040)]), 26)
		p.bx("n.beam", -r * 0.10, h + 0.038, -r * 0.30, r * 0.10, h + 0.085, r * 0.30, 0.010, "b")
	return nm


## what is in it, 1 m across (part; scale it): soup, butter tea, porridge
static func broth(k: Kit, key: String) -> String:
	var nm := "broth_" + key.replace(".", "")
	if not k.has_part(nm):
		k.part(nm, 0.0).flat(key, circle(0.5, 28), 0.0)
	return nm


## a jar of fired clay (part): r its belly, h high. kind 0 plain, 1 a cloth tied over it
static func jar(k: Kit, r := 0.20, h := 0.46, key := "n.bas.b", kind := 0) -> String:
	var nm := "jar_%d_%d_%s_%d" % [roundi(r * 100.0), roundi(h * 100.0), key.replace(".", ""), kind]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.lathe(key, PackedVector2Array([V(0.0, 0.0), V(r * 0.62, 0.0), V(r * 0.62, 0.0), V(r * 0.86, h * 0.22), V(r, h * 0.52), V(r * 0.90, h * 0.76), V(r * 0.52, h * 0.91), V(r * 0.50, h * 0.95), V(r * 0.60, h), V(r * 0.54, h + 0.006), V(r * 0.40, h * 0.92), V(r * 0.44, h * 0.86)]), 24)
	if kind == 1:
		var rows: Array = []
		for q: Array in [[0.02, 1.06], [0.55, 1.055], [0.63, 1.0], [0.56, 0.93], [0.62, 0.90], [0.80, 0.84]]:
			var row := PackedVector3Array()
			for c in 33:
				var a := TAU * c / 32.0
				var f := 0.05 * sin(a * 11.0) * smoothstep(0.55, 0.80, float(q[0]))
				row.append(W(sin(a) * r * (float(q[0]) + f), h * (float(q[1]) - 0.03) + 0.004, cos(a) * r * (float(q[0]) + f)))
			rows.append(row)
		p.sheet("c.sack", rows, true, -1.0)
		var ring := PackedVector3Array()
		for c in 17:
			ring.append(W(cos(TAU * c / 16.0) * r * 0.575, h * 0.905, sin(TAU * c / 16.0) * r * 0.575))
		p.tube("n.rope", ring, 0.007, 5)
	return nm


## a basket of split cane (part), r across its mouth, h high; its weave is laid in rings
static func basket(k: Kit, r := 0.26, h := 0.30, fill := "") -> String:
	var nm := "basket_%d_%d_%s" % [roundi(r * 100.0), roundi(h * 100.0), fill.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := int(h / 0.022)
	for j in n:
		var t := float(j) / n
		var rr := r * lerpf(0.72, 1.0, sin(t * PI * 0.5))
		p.lathe("n.reed", PackedVector2Array([V(rr - 0.004, h * t), V(rr + 0.008, h * t + 0.006), V(rr + 0.008, h * t + 0.016), V(rr - 0.004, h * t + 0.022)]), 26)
	p.lathe("n.reed", PackedVector2Array([V(r * 0.99, h * 0.99), V(r * 0.70, 0.01), V(0.0, 0.01)]), 22)
	p.lathe("n.rope", PackedVector2Array([V(r - 0.012, h - 0.006), V(r + 0.014, h - 0.002), V(r + 0.014, h + 0.016), V(r - 0.012, h + 0.020), V(r - 0.018, h)]), 26)
	if fill != "":
		var rows: Array = []
		for q in 6:
			var t := q / 5.0
			var row := PackedVector3Array()
			for c in 23:
				var a := TAU * c / 22.0
				row.append(W(cos(a) * r * 0.955 * t, h * 0.90 + 0.05 * (1.0 - t * t) + 0.010 * sin(a * 5.0 + q * 2.0) * t, sin(a) * r * 0.955 * t))
			rows.append(row)
		p.sheet(fill, rows, true, 1.0)
	return nm


## an open crate (part): slats on battens, w by d by h
static func crate(k: Kit, w := 1.0, d := 0.6, h := 0.42) -> String:
	var nm := "crate_%d_%d_%d" % [roundi(w * 100.0), roundi(d * 100.0), roundi(h * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := maxi(2, int(h / 0.13))
	for j in n:
		var y0 := 0.03 + (h - 0.03) * j / n
		var y1 := 0.03 + (h - 0.03) * (j + 1) / n - 0.014
		for s: float in [-1.0, 1.0]:
			p.bx("n.pale", -w * 0.5, y0, minf(s * d * 0.5, s * (d * 0.5 - 0.022)), w * 0.5, y1, maxf(s * d * 0.5, s * (d * 0.5 - 0.022)), 0.003)
			p.bx("n.pale", minf(s * w * 0.5, s * (w * 0.5 - 0.022)), y0, -d * 0.5 + 0.022, maxf(s * w * 0.5, s * (w * 0.5 - 0.022)), y1, d * 0.5 - 0.022, 0.003, "ns")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			p.bx("n.beam", sx * (w * 0.5 - 0.044) - 0.022, 0.0, sz * (d * 0.5 - 0.044) - 0.022, sx * (w * 0.5 - 0.044) + 0.022, h, sz * (d * 0.5 - 0.044) + 0.022, 0.004)
	p.bx("n.plank", -w * 0.5 + 0.022, 0.03, -d * 0.5 + 0.022, w * 0.5 - 0.022, 0.05, d * 0.5 - 0.022, 0.0, "b")
	return nm


## a keg (part): r its belly, h high, standing; four hoops. key: its wood
static func keg(k: Kit, r := 0.20, h := 0.46, key := "n.plank", hoop := "n.rope") -> String:
	var nm := "keg_%d_%d_%s_%s" % [roundi(r * 100.0), roundi(h * 100.0), key.replace(".", ""), hoop.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var prof := PackedVector2Array([V(0.0, 0.022), V(r * 0.80, 0.022), V(r * 0.80, 0.022), V(r * 0.80, 0.0), V(r * 0.86, 0.0), V(r * 0.86, 0.0)])
	for j in 6:
		var t := j / 5.0
		prof.append(V(r * (0.87 + 0.13 * sin(PI * t)), h * t))
	prof.append_array(PackedVector2Array([V(r * 0.86, h), V(r * 0.80, h), V(r * 0.80, h), V(r * 0.80, h - 0.022), V(r * 0.80, h - 0.022), V(0.0, h - 0.022)]))
	p.lathe(key, prof, 18)
	for t: float in [0.06, 0.24, 0.76, 0.94]:
		var rr := r * (0.87 + 0.13 * sin(PI * t))
		p.lathe(hoop, PackedVector2Array([V(rr - 0.002, h * t - 0.017), V(rr + 0.008, h * t - 0.014), V(rr + 0.008, h * t + 0.014), V(rr - 0.002, h * t + 0.017)]), 18)
	p.lathe_at("n.beam", V(0.0, r * 0.36), PackedVector2Array([V(0.026, h - 0.022), V(0.022, h - 0.004), V(0.0, h - 0.004)]), 8)
	return nm


## A SACK that lies (part), as P.sack lies, for where there are forty of them: 0.78 long, three kinds, a quarter of the triangles
static func sack(k: Kit, kind := 0, key := "c.sack") -> String:
	var nm := "sackl%d_%s" % [kind, key.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	const N := 18
	const L := 0.39
	var rows: Array = []
	for r in 12:
		var t := sin(PI * 0.5 * (r / 5.5 - 1.0))      # (closer together where it is drawn in)
		var e := pow(maxf(0.0, 1.0 - pow(absf(t), 3.2)), 0.42)
		var hw := 0.235 * e * (1.0 + 0.07 * sin(t * 3.0 + kind * 2.1)) + 0.035 * pow(absf(t), 6.0) + 0.02
		var hh := 0.132 * e * (1.0 + 0.10 * sin(t * 2.2 + kind * 1.7 + 0.6)) + 0.008
		var row := PackedVector3Array()
		for c in N + 1:
			var a := TAU * c / N
			var q := V(signf(cos(a)) * pow(absf(cos(a)), 0.74), signf(sin(a)) * pow(absf(sin(a)), 0.80))
			var fold := 0.014 * sin(5.0 * a + 4.0 * t + kind) * e
			row.append(W(t * L + 0.015 * sin(a * 2.0 + kind), maxf(0.0, hh * (1.0 + q.y) + fold * maxf(0.0, q.y) - 0.012 * (1.0 - absf(q.y))), q.x * (hw + fold)))
		rows.append(row)
	p.sheet(key, rows, true, -1.0)
	for s: float in [-1.0, 1.0]:      # its ears, and the string round each
		p.push(p.at(W(L * 0.955, 0.05, s * 0.165)))
		p.ball(key, W(0.045, 0.004, s * 0.030), 0.040, 7, 0.75)
		p.tube("n.rope", PackedVector3Array([W(-0.012, 0.034, s * 0.006), W(0.022, 0.028, s * -0.026), W(0.020, -0.018, s * -0.020), W(-0.006, -0.028, s * 0.018), W(-0.012, 0.034, s * 0.006)]), 0.006, 4)
		p.pop()
	return nm


## for the turntable: some of them side by side
static func sample(k: Kit) -> void:
	k.flat("n.lime", rect(-5.5, -2.2, 5.5, 2.2), 0.0)
	for j in 5:
		k.put(robe(k, "dip.%d" % [0, 1, 3, 6, 9][j], {"kind": j, "sash": "c.black"}), k.at(W(-4.4 + 2.2 * j, 1.75, -1.4)))
	k.put(vat(k, "crimson"), k.at(W(-3.7, 0, 0.4)))
	k.put(vat(k, "turquoise"), k.at(W(-0.4, 0, 0.4)))
	for j in 4:
		k.put(pallet(k, j), k.at(W(2.3 + 2.0 * (j % 2), 0.0, -0.3 + 0.95 * (j >> 1))))
	k.put(pot(k, 0.30, "n.iron2"), k.at(W(1.7, 0, 1.75)))
	k.put(pot(k, 0.24, "n.brz", true), k.at(W(2.4, 0, 1.75)))
	k.put(jar(k), k.at(W(2.95, 0, 1.75)))
	k.put(jar(k, 0.20, 0.46, "n.bas.b", 1), k.at(W(3.45, 0, 1.75)))
	k.put(basket(k), k.at(W(4.0, 0, 1.75)))
	k.put(keg(k), k.at(W(4.55, 0, 1.75)))
	k.put(crate(k), k.at(W(5.0, 0, 1.0), PI * 0.5))
	k.put(low(k), k.at(W(5.1, 0, 1.9)))
	k.put(shade(k, 0.3, 0.30), k.at(W(3.2, 1.9, 0.4)))
