extends RefCounted
## WHAT GROWS IN THE HOUSE OF THE NINTH SPOKE (PLAN.md, section 4, the Garden of Bad Herbs), for any room that has a pot. Leaves are the library's cards on
## shaders/bn_leaf.gdshader; whatever has a body (a pitcher, a cobra lily, a trumpet, a lily's pad, the great carrion flower) is made here, of the green flesh of
## shaders/bn_flesh.gdshader, so that a lamp shows through it. Every function takes a kit; one that says "part" makes it once and gives its name.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")

## [key, the card's set, how it stands (0 moves whole, 1 on its foot, 2 hung), grid, pull, tint, back, sat, gain]
const LEAVES := [
	["lf.tea", "crop.tea", 1.0, 3, 0.55, "c8d8b4", 2.2, 1.0], ["lf.nettle", "crop.nettle", 1.0, 3, 0.60, "b8c8a4", 2.2, 0.8], ["lf.hemlock", "crop.umbrella", 1.0, 3, 0.50, "ccd4bc", 2.0, 0.6],
	["lf.fern", "fern", 1.0, 1, 0.45, "a8c090", 2.4, 0.9], ["lf.frond", "fern.green", 1.0, 3, 0.55, "b4c8a0", 2.4, 0.8], ["lf.snail", "begonia.escargot", 1.0, 3, 0.45, "b0b8a4", 1.6, 0.5],
	["lf.night", "rosette.night", 1.0, 3, 0.25, "8a9084", 0.8, 0.3], ["lf.cobra", "pitcher.cobra", 1.0, 3, 0.60, "b8c8a0", 2.6, 0.7], ["lf.cups", "carnivore.monkeycup", 1.0, 3, 0.65, "a8b890", 2.4, 0.6],
	["lf.lace", "pitcher.lace", 1.0, 3, 0.35, "d8dcc8", 2.2, 0.25], ["lf.bells", "lobelia.lantern", 1.0, 3, 0.25, "dce0d0", 2.0, 0.3], ["lf.skull", "pod.skull", 1.0, 1, 0.10, "d8ccb0", 1.2, 0.5],
	["lf.ghost", "ghostpipe", 1.0, 1, 0.12, "e4e4d8", 2.4, 0.2], ["lf.pad", "lily.victoria", 0.0, 1, 0.45, "a4b88c", 1.8, 0.8], ["lf.hand", "flower.hand", 1.0, 1, 0.0, "f0c8c0", 2.0, 1.0],
	["lf.dry", "flower.wilted", 2.0, 3, 0.10, "a89478", 0.8, 0.35], ["lf.vine0", "vine.hanging.0", 2.0, 1, 0.40, "d4e6b4", 2.6, 0.9], ["lf.vine1", "vine.hanging.1", 2.0, 1, 0.40, "d4e6b4", 2.6, 0.9],
	["lf.vine2", "vine.hanging.4", 2.0, 1, 0.40, "d4e6b4", 2.6, 0.9], ["lf.moss", "moss.hanging", 2.0, 3, 0.75, "a4b090", 1.8, 0.4], ["lf.ivy", "crop.tea", 0.0, 3, 0.70, "8fa47c", 2.0, 0.8],
]


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func h1(i: int, s := 0) -> float:
	var x := sin(float(i) * 12.9898 + float(s) * 78.233 + 4.1) * 43758.5453
	return x - floorf(x)


static func leaf(m: Object, row: Array, o := {}) -> Dictionary:
	var lib := "card." + str(row[1])
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_leaf.gdshader")
	s.render_priority = -50
	s.set_shader_parameter("alb", m.call("tex", lib, "albedo"))
	s.set_shader_parameter("pin", row[2])
	s.set_shader_parameter("grid", V(row[3], row[3]))
	s.set_shader_parameter("pull", row[4])
	var c := Color.html(row[5]).srgb_to_linear()
	var gain := 1.75 if str(row[1]).begins_with("vine") else 1.0
	s.set_shader_parameter("tint", W(c.r, c.g, c.b) * gain)
	s.set_shader_parameter("back", row[6])
	s.set_shader_parameter("sat", row[7])
	s.set_shader_parameter("sway", 0.05 if float(row[2]) > 1.5 else 0.014)
	for q: String in o:
		s.set_shader_parameter(q, o[q])
	return {"mat": s, "gi": Color(0.05, 0.11, 0.035)}


static func flesh(o: Dictionary) -> Dictionary:
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_flesh.gdshader")
	for q: String in o:
		if q != "e":
			s.set_shader_parameter(q, o[q])
	var out := {"mat": s, "gi": Color(0.05, 0.12, 0.03)}
	if o.has("energy"):
		out["emit"] = Color(0.42, 1.0, 0.14)
		out["e"] = float(o["energy"]) * 0.5
		out["cast"] = false
	return out


static func materials(m: Object) -> void:
	for row: Array in LEAVES:
		m.call("add", row[0], leaf(m, row))
	m.call("add", "fl.stem", flesh({"skin": W(0.050, 0.105, 0.030), "vein": W(0.028, 0.050, 0.018), "gap": 0.010, "net": 0.2, "back": 0.6, "rough": 0.5}))
	m.call("add", "fl.wood", flesh({"skin": W(0.062, 0.052, 0.036), "vein": W(0.024, 0.021, 0.015), "gap": 0.030, "net": 0.9, "back": 0.0, "rough": 0.85}))
	m.call("add", "fl.cup", flesh({"skin": W(0.070, 0.175, 0.035), "vein": W(0.030, 0.052, 0.012), "gap": 0.020, "net": 0.7, "pane": W(0.030, 0.045, 0.010), "at": W(0.02, 0.20, 0.022)}))
	m.call("add", "fl.cuplit", flesh({"skin": W(0.070, 0.175, 0.035), "vein": W(0.030, 0.052, 0.012), "gap": 0.020, "net": 0.7, "energy": 1.15, "glow": W(0.50, 1.0, 0.13), "lamp": V(0.24, 0.13)}))
	m.call("add", "fl.lip", flesh({"skin": W(0.115, 0.135, 0.030), "vein": W(0.030, 0.034, 0.010), "gap": 0.0065, "net": 0.0, "back": 1.6, "rough": 0.18}))
	m.call("add", "fl.hood", flesh({"skin": W(0.075, 0.200, 0.040), "vein": W(0.020, 0.052, 0.012), "gap": 0.050, "net": 0.8, "pane": W(0.44, 0.56, 0.24), "at": W(0.45, 0.93, 0.055), "back": 4.5, "rough": 0.24}))
	m.call("add", "fl.fang", flesh({"skin": W(0.150, 0.170, 0.050), "vein": W(0.050, 0.040, 0.016), "gap": 0.16, "net": 0.5, "back": 2.4}))
	m.call("add", "fl.horn", flesh({"skin": W(0.340, 0.400, 0.230), "vein": W(0.120, 0.170, 0.070), "gap": 0.10, "net": 0.5, "back": 1.9, "rough": 0.45}))
	m.call("add", "fl.petal", flesh({"skin": W(0.520, 0.530, 0.430), "vein": W(0.330, 0.360, 0.240), "gap": 0.12, "net": 0.3, "back": 0.9, "rough": 0.45}))
	m.call("add", "fl.petalk", flesh({"skin": W(0.020, 0.018, 0.022), "vein": W(0.008, 0.007, 0.009), "gap": 0.12, "net": 0.3, "back": 0.4, "rough": 0.35}))
	m.call("add", "fl.rim", flesh({"skin": W(0.060, 0.130, 0.040), "vein": W(0.055, 0.035, 0.028), "gap": 0.030, "net": 0.6, "back": 2.2}))
	m.call("add", "fl.spathe", flesh({"skin": W(0.044, 0.072, 0.030), "vein": W(0.012, 0.016, 0.009), "gap": 0.020, "net": 0.7, "back": 2.8, "rough": 0.5}))
	m.call("add", "fl.gorge", flesh({"skin": W(0.050, 0.012, 0.020), "vein": W(0.014, 0.004, 0.006), "gap": 0.020, "net": 0.8, "back": 1.2, "rough": 0.38}))
	m.call("add", "fl.spike", flesh({"skin": W(0.300, 0.270, 0.150), "vein": W(0.150, 0.130, 0.070), "gap": 0.024, "net": 0.9, "back": 0.3, "rough": 0.7}))


## a plant of leaves on cards: n of them round a foot (part). w across, h high
static func clump(k: Kit, key: String, w := 0.9, h := 0.8, n := 9, v := 0, spread := 1.0) -> String:
	var nm := "herb_%s_%d_%d_%d_%d" % [key.replace(".", ""), int(w * 20), int(h * 20), n, v]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = 7001 + v * 71 + int(w * 100) + key.hash() % 1000
	for j in n:
		var a := TAU * j / n + g.randf_range(-0.4, 0.4)
		var out := W(cos(a), 0, sin(a))
		var c := out * w * g.randf_range(0.02, 0.24)
		var d := (Vector3.UP + out * g.randf_range(0.10, 0.70) * spread).normalized()
		var s := g.randf_range(0.72, 1.12)
		Parts.card(p, key, c, d, W(-out.z, 0, out.x).rotated(Vector3.UP, g.randf_range(-0.6, 0.6)), w * 0.62 * s, h * s, (out * 0.6 + Vector3.UP * 0.7).normalized())
	return nm


## one plant drawn on one card and its twin across it (part): a stalk of hemlock, a skull pod, a ghost pipe
static func stalk(k: Kit, key: String, w: float, h: float, v := 0) -> String:
	var nm := "stalk_%s_%d_%d_%d" % [key.replace(".", ""), int(w * 20), int(h * 20), v]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		for j in 2:
			var a := PI * 0.5 * j + 0.5 * h1(v, 3)
			Parts.card(p, key, Vector3.ZERO, W(0.06 * sin(v * 2.0), 1, 0.06 * cos(v * 3.0)), W(cos(a), 0, sin(a)), w, h, W(-sin(a), 0.4, cos(a)).normalized())
	return nm


## what hangs from a beam, w across and h long (part). key: lf.vine0..2, lf.moss, lf.dry
static func vine(k: Kit, key: String, w := 1.2, h := 2.0, v := 0) -> String:
	var nm := "hang_%s_%d_%d_%d" % [key.replace(".", ""), int(w * 20), int(h * 20), v]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		for j in 2:
			var a := PI * 0.5 * j + 0.35 + v
			var s := W(cos(a), 0, sin(a))
			p.panel(key, W(0, -h, 0) - s * w * 0.5, W(0, -h, 0) + s * w * 0.5, s * w * 0.5 + W(0, 0.06, 0), -s * w * 0.5 + W(0, 0.06, 0), W(-s.z, 0.25, s.x))
	return nm


## a frill of leaves along an edge, from a to b, h high: what grows over a trough's rim
static func frill(k: Kit, key: String, a: Vector3, b: Vector3, h: float, seed := 0) -> void:
	var n := maxi(1, int(a.distance_to(b) / (h * 0.62)))
	for j in n:
		var t := (j + 0.5 + 0.35 * (h1(j, seed) - 0.5)) / n
		var s := 0.75 + 0.55 * h1(j, seed + 1)
		k.put(clump(k, key, h * 1.15, h, 6, j % 3), Transform3D(Basis(Vector3.UP, h1(j, seed + 2) * TAU).scaled(Vector3.ONE * s), a.lerp(b, t)))


## A MONKEY'S CUP (part): hung from the end of its leaf, which is where the origin is; 0.60 from there to its foot, the cup 0.30 high. lit: with a small flame in it
static func cup(k: Kit, lit := false) -> String:
	var nm := "cup_lit" if lit else "cup"
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var foot := W(0.075, -0.60, 0.0)
	p.tube("fl.stem", Kit.bend(PackedVector3Array([W(0, 0.02, 0), W(-0.035, -0.30, 0.01), W(0.0, -0.645, 0.0), foot]), 0.10, 5), 0.0045, 5)
	p.push(p.at(foot))
	p.lathe("fl.cuplit" if lit else "fl.cup", PackedVector2Array([V(0.0, 0.0), V(0.022, 0.004), V(0.046, 0.030), V(0.066, 0.072), V(0.074, 0.120), V(0.070, 0.165), V(0.060, 0.205), V(0.055, 0.240), V(0.060, 0.275), V(0.074, 0.298)]), 24)
	# its lip: ribbed, rolled out and down, higher at the back
	var rows: Array = []
	for r in 6:
		var t := r / 5.0
		var row := PackedVector3Array()
		for c in 29:
			var a := TAU * c / 28.0
			var lift := 0.030 * pow(maxf(0.0, -cos(a)), 1.6)
			var rr := 0.070 + 0.034 * sin(t * PI * 0.72)
			var y := 0.298 + 0.016 * sin(t * PI) - 0.018 * t * t + lift * (1.0 - 0.3 * t)
			row.append(W(cos(a) * rr, y, sin(a) * rr))
		rows.append(row)
	p.sheet("fl.lip", rows, true, 1.0, true)
	# its lid
	var lid: Array = []
	for r in 6:
		var t := r / 5.0
		var hw := 0.052 * sin(PI * pow(0.10 + 0.90 * t, 0.8)) + 0.006
		var row := PackedVector3Array()
		for c in 7:
			var u := c / 3.0 - 1.0
			row.append(W(-0.078 + 0.150 * t, 0.335 + 0.085 * sin(t * 1.9) - 0.012 * u * u, u * hw))
		lid.append(row)
	p.sheet("fl.cup", lid, false, -1.0, true)
	p.pop()
	return nm


## A TRUMPET, mouth down (part), hung from the origin, 0.36 long
static func trumpet(k: Kit, v := 0) -> String:
	var nm := "trumpet%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.10 * (v - 1)) * Basis(Vector3.BACK, 0.12 * (v % 2)), Vector3.ZERO))
	p.tube("fl.stem", PackedVector3Array([W(0, 0.0, 0), W(0.006, -0.05, 0), W(0, -0.13, 0)]), [0.004, 0.010, 0.017], 8)
	var rows: Array = []
	for r in 13:
		var t := r / 12.0
		var y := -0.10 - 0.25 * t - 0.012 * sin(t * PI)
		var R := 0.013 + 0.018 * t + 0.085 * pow(t, 3.6)
		var row := PackedVector3Array()
		for c in 31:
			var a := TAU * c / 30.0
			var star := pow(0.5 + 0.5 * cos(5.0 * a), 2.2)
			var q := R * (1.0 + 0.34 * star * pow(t, 5.0) - 0.05 * (1.0 - star) * t)
			row.append(W(cos(a) * q, y + 0.028 * star * pow(t, 7.0), sin(a) * q))
		rows.append(row)
	p.sheet("fl.horn", rows, true, 1.0, true)
	for j in 5:
		var a := TAU * j / 5.0
		p.tube("fl.fang", PackedVector3Array([W(0, -0.16, 0), W(cos(a) * 0.012, -0.30, sin(a) * 0.012)]), 0.0018, 4)
	p.pop()
	return nm


## a branch of them: a stem from a to b with n trumpets and leaves at every joint
static func trumpets(k: Kit, a: Vector3, b: Vector3, n: int, seed := 0, leaf_key := "lf.tea") -> void:
	var sag := W(0, -0.05 * a.distance_to(b), 0)
	var pts := PackedVector3Array()
	for j in 9:
		var t := j / 8.0
		pts.append(a.lerp(b, t) + sag * 4.0 * t * (1.0 - t))
	k.tube("fl.wood", pts, [0.022, 0.020, 0.019, 0.018, 0.017, 0.015, 0.013, 0.011, 0.008], 7)
	for j in n:
		var t := (j + 0.6) / n
		var p := a.lerp(b, t) + sag * 4.0 * t * (1.0 - t)
		var yaw := h1(j, seed) * TAU
		k.put(trumpet(k, int(h1(j, seed + 4) * 2.99)), Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * (0.80 + 0.45 * h1(j, seed + 1))), p + W(0.05 * cos(yaw), -0.01, 0.05 * sin(yaw))))
		if j % 2 == 0:
			k.put(clump(k, leaf_key, 0.34, 0.30, 5, j % 3, 1.8), Transform3D(Basis(Vector3.UP, yaw + 1.0), p))


## A COBRA LILY, its foot at the origin (laid into the kit that is given, so that it can be somebody who turns round): h high, it looks to +z
static func cobra(p: Kit, h := 1.2, v := 0) -> void:
	# a pipe that widens as it climbs and turns over at the top into a hood; 0..1 down its length
	var rows: Array = []
	var n := 22
	var lean := 0.05 * sin(v * 2.4)
	for r in n + 1:
		var t := float(r) / n
		var y: float
		var z: float
		var rad: float
		var tilt: float
		if t < 0.62:
			var s := t / 0.62
			y = s * (h - 0.17)
			z = -0.030 * sin(s * PI)
			rad = lerpf(0.014, 0.052, pow(s, 1.3))
			tilt = 0.0
		else:
			var s := (t - 0.62) / 0.38
			var a := s * 2.62
			y = h - 0.17 + 0.110 * sin(a)
			z = 0.105 * (1.0 - cos(a))
			rad = 0.052 + 0.050 * sin(minf(s * 1.35, 1.0) * PI * 0.62) - 0.052 * pow(s, 4.0)
			tilt = a
		var row := PackedVector3Array()
		var fw := W(0, -sin(tilt), cos(tilt))
		for c in 19:
			var b := TAU * c / 18.0
			var wing := 1.0 + 0.10 * pow(maxf(0.0, cos(b)), 6.0) * (1.0 if t < 0.6 else 0.0)
			row.append(W(lean * t, y, z) + (Vector3.RIGHT * sin(b) + fw * cos(b) * wing) * rad)
		rows.append(row)
	_cloth_round(p, "fl.hood", rows)      # (0 at its foot, 1 at the hood's end: its windows are counted by that)
	# the two halves of its tongue
	for s: float in [-1.0, 1.0]:
		var tg: Array = []
		for r in 8:
			var t := r / 7.0
			var row := PackedVector3Array()
			for c in 4:
				var u := c / 3.0 - 0.5
				var hw := 0.034 * (0.35 + 1.3 * t * (1.25 - t)) * (1.0 - 0.55 * pow(t, 3.0))
				row.append(W(lean + s * (0.012 + 0.075 * t * t) + u * hw * 2.0, h - 0.165 - 0.155 * t + 0.030 * t * t, 0.185 + 0.055 * sin(t * 2.4) + 0.02 * absf(u)))
			tg.append(row)
		_cloth_round(p, "fl.fang", tg)


static func _cloth_round(p: Kit, key: String, rows: Array) -> void:
	# a skin of rows with UV 0..1 over it (bn_orn.gd cloth, said here so that this file stands alone)
	var b: Variant = p.buf(key)
	var nr := rows.size()
	var m := (rows[0] as PackedVector3Array).size()
	var base: int = b.v.size()
	for r in nr:
		var row: PackedVector3Array = rows[r]
		var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		var ring := row[0].distance_to(row[m - 1]) < 1e-4
		for c in m:
			var c0 := c - 1 if c > 0 else (m - 2 if ring else 0)
			var c1 := c + 1 if c < m - 1 else (1 if ring else m - 1)
			var du := row[c1] - row[c0]
			var dv := up[c] - dn[c]
			var n := (p.xf.basis * du.cross(dv)).normalized()
			if n.length_squared() < 0.5:
				n = Vector3.UP
			var T := (p.xf.basis * du).normalized()
			b.v.append(p.xf * row[c])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(V(float(c) / (m - 1), float(r) / (nr - 1)))
	for r in nr - 1:
		for c in m - 1:
			var i0 := base + r * m + c
			b.i.append_array(PackedInt32Array([i0, i0 + m, i0 + 1, i0 + 1, i0 + m, i0 + m + 1]))


## A PAD of the great lily (part), 1 m across, flat on the water; its rim turned up
static func pad(k: Kit) -> String:
	if not k.has_part("lilypad"):
		var p := k.part("lilypad", 0.0)
		p.panel("lf.pad", W(-0.5, 0.012, 0.5), W(0.5, 0.012, 0.5), W(0.5, 0.012, -0.5), W(-0.5, 0.012, -0.5), Vector3.UP)
		var rows: Array = []
		for r in 4:
			var t := r / 3.0
			var row := PackedVector3Array()
			for c in 41:
				var a := TAU * c / 40.0
				var q := 0.475 + 0.020 * sin(t * PI * 0.6) + 0.004 * sin(a * 9.0)
				row.append(W(cos(a) * q, 0.004 + 0.062 * t * (1.0 - 0.8 * pow(maxf(0.0, cos(a)), 40.0)), sin(a) * q))
			rows.append(row)
		p.sheet("fl.rim", rows, true, 1.0, true)
	return "lilypad"


## a water lily's flower (part), 0.30 across. kind 0 open, 1 half, 2 shut; key: its petals
static func lily(k: Kit, kind := 0, key := "fl.petal") -> String:
	var nm := "lily%d_%s" % [kind, key.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for ring in 3:
		var n: int = [9, 8, 6][ring]
		var L: float = [0.150, 0.135, 0.105][ring]
		var up: float = [[0.35, 0.80, 1.18], [0.75, 1.05, 1.30], [1.30, 1.38, 1.44]][kind][ring]
		for j in n:
			var a := TAU * (j + 0.5 * (ring % 2)) / n
			p.push(p.at(W(cos(a) * 0.016, 0.02 + 0.006 * ring, sin(a) * 0.016), -a + PI * 0.5))
			var rows: Array = []
			for r in 6:
				var t := r / 5.0
				var hw := L * 0.24 * sin(PI * pow(0.12 + 0.86 * t, 0.85)) + 0.002
				var th := up * (1.0 - 0.25 * t) + (0.55 * t if kind == 2 else 0.0)
				var row := PackedVector3Array()
				for c in 5:
					var u := c / 2.0 - 1.0
					row.append(W(u * hw, sin(th) * L * t + 0.020 * u * u * sin(t * PI), cos(th) * L * t))
				rows.append(row)
			p.sheet(key, rows, false, 1.0, true)
			p.pop()
	if kind == 0:
		p.ball("n.gilt", W(0, 0.045, 0), 0.020, 9, 0.7)
	return nm


## THE CARRION FLOWER, h high (2.4 as it stands in the garden): a pleated cloak round a spike as tall as a man
static func carrion(k: Kit, h := 2.4) -> void:
	var s := h / 2.4
	k.push(k.at(Vector3.ZERO) * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), Vector3.ZERO))
	k.lathe("fl.stem", PackedVector2Array([V(0.0, 0.0), V(0.125, 0.0), V(0.115, 0.12), V(0.105, 0.34), V(0.13, 0.42)]), 24)
	# the cloak, pleated, its edge frilled and turned down; and the same again a hair inside it, dark
	for side in 2:
		var rows: Array = []
		for r in 19:
			var t := r / 18.0
			var y := 0.40 + 1.02 * sin(minf(t * 1.12, 1.0) * PI * 0.5) - 0.20 * pow(maxf(0.0, t - 0.72) / 0.28, 2.0)
			var R := 0.12 + 0.20 * t + 0.50 * pow(t, 3.2)
			var row := PackedVector3Array()
			for c in 97:
				var a := TAU * c / 96.0
				var pl := 0.022 * cos(24.0 * a) * smoothstep(0.05, 0.4, t) + 0.040 * sin(9.0 * a + 1.0) * pow(t, 5.0)
				var q := R + pl * (1.0 + t) - (0.012 if side == 1 else 0.0)
				row.append(W(cos(a) * q, y + 0.045 * sin(11.0 * a) * pow(t, 7.0) + 0.05 * cos(a + 0.6) * t * t, sin(a) * q))
			rows.append(row)
		k.sheet("fl.spathe" if side == 0 else "fl.gorge", rows, true, 1.0 if side == 0 else -1.0)
	k.lathe("fl.spike", PackedVector2Array([V(0.10, 0.45), V(0.125, 0.70), V(0.120, 1.10), V(0.105, 1.55), V(0.082, 1.95), V(0.050, 2.25), V(0.022, 2.37), V(0.0, 2.40)]), 26)
	k.pop()


## a trough of black stone from (x0, z0) to (x1, z1), h high, its rim t wide; earth in it up to 7 cm under the rim. Gives the earth's height
static func trough(k: Kit, x0: float, z0: float, x1: float, z1: float, h := 0.5, t := 0.20, key := "n.bas", fill := "n.earth") -> float:
	var o := PackedVector2Array([V(x0, z0), V(x1, z0), V(x1, z1), V(x0, z1)])
	var i := PackedVector2Array([V(x0 + t, z0 + t), V(x1 - t, z0 + t), V(x1 - t, z1 - t), V(x0 + t, z1 - t)])
	k.prism(key, PackedVector2Array([V(x0 + 0.03, z0 + 0.03), V(x1 - 0.03, z0 + 0.03), V(x1 - 0.03, z1 - 0.03), V(x0 + 0.03, z1 - 0.03)]), 0.0, h - 0.09, {"top": false})
	k.prism(key, o, h - 0.09, h, {"bot": true, "top": false})
	k.band(key, o, i, h)
	for j in 4:
		var a := i[j]
		var b := i[(j + 1) % 4]
		var n := ((x0 + x1) * 0.5 - (a.x + b.x) * 0.5)
		var nz := ((z0 + z1) * 0.5 - (a.y + b.y) * 0.5)
		var N := W(signf(n), 0, 0) if absf(a.x - b.x) < 0.01 else W(0, 0, signf(nz))
		k.quad(key, W(a.x, h - 0.12, a.y), W(b.x, h - 0.12, b.y), W(b.x, h, b.y), W(a.x, h, a.y), N)
	if fill != "":
		k.flat(fill, i, h - 0.07)
	k.sol_box(x0, 0.0, z0, x1, h, z1)
	return h - 0.07


## a pot (part), r across at its lip: kind 0 a plain one of black clay, 1 with a gilt lip and three feet, 2 tall
static func pot(k: Kit, kind := 0, r := 0.19) -> String:
	var nm := "herbpot%d_%d" % [kind, int(r * 100)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var h: float = r * [1.35, 1.15, 2.5][kind]
	var key: String = ["n.bas.b", "l.green", "n.iron2"][kind]
	var y: float = [0.0, 0.05, 0.0][kind]
	p.lathe(key, PackedVector2Array([V(0.0, y), V(r * 0.62, y), V(r * (0.80 if kind != 2 else 0.66), y + h * 0.35), V(r * 0.90, y + h * 0.80), V(r * 0.90, y + h * 0.80), V(r, y + h * 0.82), V(r, y + h), V(r, y + h), V(r * 0.86, y + h), V(r * 0.84, y + h * 0.90)]), 22)
	if kind == 1:
		p.lathe("n.giltb", PackedVector2Array([V(r * 1.002, y + h * 0.90), V(r * 1.02, y + h * 0.93), V(r * 1.002, y + h * 0.96)]), 22)
		for j in 3:
			var a := TAU * j / 3.0
			p.ball("n.gilt", W(cos(a) * r * 0.5, 0.028, sin(a) * r * 0.5), 0.030, 8)
	p.lathe("n.earth", PackedVector2Array([V(r * 0.86, y + h * 0.91), V(0.0, y + h * 0.93)]), 16)
	return nm


## how high the earth stands in that pot
static func pot_h(kind := 0, r := 0.19) -> float:
	return [0.0, 0.05, 0.0][kind] + r * [1.35, 1.15, 2.5][kind] * 0.92


## for the turntable
static func sample(k: Kit) -> void:
	k.flat("n.bas", PackedVector2Array([V(-3, -2), V(3, -2), V(3, 2), V(-3, 2)]), 0.0)
	k.put(cup(k, false), k.at(W(-2.4, 1.6, 0.6)))
	k.put(cup(k, true), k.at(W(-2.0, 1.6, 0.6)))
	for j in 3:
		k.put(trumpet(k, j), k.at(W(-1.5 + 0.3 * j, 1.5, 0.6)))
	k.push(k.at(W(-0.3, 0, 0.4)))
	cobra(k, 1.2, 0)
	k.pop()
	k.push(k.at(W(0.2, 0, 0.4), 0.9))
	cobra(k, 1.0, 1)
	k.pop()
	k.put(pad(k), k.at(W(1.0, 0.02, 1.2)))
	k.put(lily(k, 0), k.at(W(0.8, 0.05, 1.2)))
	k.put(lily(k, 1), k.at(W(1.2, 0.05, 1.3)))
	k.put(lily(k, 2, "fl.petalk"), k.at(W(1.5, 0.05, 1.3)))
	k.push(k.at(W(2.0, 0, -0.6)))
	carrion(k)
	k.pop()
	var x := -2.6
	for row: Array in LEAVES:
		if float(row[2]) > 1.5 or str(row[0]) in ["lf.pad", "lf.ivy"]:
			continue
		k.put(clump(k, row[0], 0.5, 0.7, 7, 0) if int(row[3]) == 3 else stalk(k, row[0], 0.5, 0.7), k.at(W(x, 0, -1.2)))
		x += 0.42
	for kind in 3:
		k.put(pot(k, kind), k.at(W(-0.2 + 0.5 * kind, 0, 1.4)))
