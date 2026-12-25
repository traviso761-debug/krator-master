extends RefCounted
## THE HALL OF THE TWO HORNS (2026-12-24): feasts of state. On the high plain they build stairs of stone up to the sun; here somebody has turned such a mountain
## over and hollowed it out, so that it may come down: the ceiling, five steps of it, from black through red to gold leaf, with the lamps out of sight behind every
## step. Under it a black floor, ten columns of one red stone, and round the walls a row of great niches lined with gold in which there is next to nothing.
## At the end hangs a disc of obsidian with all its light behind it: the sun as one sees it here on most mornings, put out, and wearing its crown.
## Two horns nine metres long rest on the gallery's rail and point at whoever sits under it. The colours are in the woven cloth and in the food.
## East of it a balcony over the Chasm; south of it the servery, which has no gilt at all.
## Axes: the zone's own (41, 4.5, 130): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const XC := -2.0          # the hall's middle
const COLS := [-14.2, -7.4, -0.6, 6.2, 13.0]
const ROWS := [-10.5, 6.5]
const TOP := 12.4
const NIGHT := "ta.#1c1411"                                                   # the walls: lime polished black
const STEPS := ["ta.#1c1411", "ta.#3a1612", "ta.#61241a", "ta.#8c4424", "ta.#b9732f"]    # and the way up to the gold
const SEATS := ["vt.#571513", "vt.#2b1a17", "da.#7d4a1c"]
const DAY := Color(1.0, 0.95, 0.86)
const WARM := Color(1.0, 0.80, 0.56)
const EVE := {"role": "eve", "by": 0.5}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	z.set_meta("laid", Cd.new())
	_hall(z)
	_ceiling(z)
	_gallery(z)
	_high(z)
	_tables(z)
	(z.mover("Laid", z.get_meta("laid"), Transform3D.IDENTITY, false) as Node3D).add_to_group("cd_laid")      # (what is on the tables: cleared after the feast)
	_balcony(z)
	_servery(z)
	z.bounce(Vector3(XC, 6.8, 0.0), Vector3(35.4, 15.0, 39.4), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(XC, 6.5, -6.0), Vector3(17.0, 14.5, 20.0), {"box": true, "interior": true, "off": Vector3(0, -3.6, 0)})
	z.probe(Vector3(XC, 6.5, 10.0), Vector3(17.0, 14.5, 18.0), {"box": true, "interior": true, "off": Vector3(0, -3.6, 0)})
	z.probe(Vector3(-14.7, 6.2, 0.0), Vector3(8.4, 12.8, 38.0), {"box": true, "interior": true, "off": Vector3(0, -3.6, 4.0)})
	z.probe(Vector3(10.7, 6.2, 0.0), Vector3(8.4, 12.8, 38.0), {"box": true, "interior": true, "off": Vector3(0, -3.6, 0)})
	z.set_meta("start", [Vector3(-2.0, 0.05, -17.0), 180.0])


## a door's frame, stepped, one stone inside the other with a line of gold between them
static func jambs(w := 1.0) -> Array:
	return [[0.24 * w, -0.05, "rosso"], [0.024, -0.012, "gilt"], [0.18 * w, 0.06, "basp"], [0.024, 0.02, "gilt"]]


static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.hall")
	Rooms.floor_(z, r, {"key": "basp", "border": [[0.70, "rosso"], [0.024, "brass"]]})
	# something has fallen into the middle of the floor, and the rings it made have corners
	for j in 7:
		var R := 0.66 + 0.74 * j
		var a := Cd.moved(Cd.cruci(R, R, 2, R * 0.21), v2(XC, 0.0))
		k.band("goldm", a, Cd.scaled(a, (R - 0.042) / R, v2(XC, 0.0)), 0.006, true)
	var glass := func(x: float) -> Dictionary:
		return {"x": x, "y": 0.75, "w": 2.3, "h": 5.4, "head": "step", "orders": jambs(0.9), "rev": "rosso", "fill": "gl.honey", "fill_d": 0.36, "lamp": [Color(1.0, 0.76, 0.46), 0.62, 13.0, 0.6]}
	var rose := func(x: float) -> Dictionary:
		return {"x": x, "y": 9.5, "w": 2.3, "h": 2.3, "head": "circle", "n": 10, "orders": [[0.16, -0.05, "rosso"], [0.024, 0.01, "gilt"]], "rev": "rosso", "fill": "gl.honey", "fill_d": 0.36, "lamp": [Color(1.0, 0.76, 0.46), 1.3, 12.0, 0.8]}
	# (east: the frame's x runs south; west: it runs north)
	var win := {1: [glass.call(0.0), glass.call(14.6)]}
	var more := {3: []}
	for j in 5:
		var x: float = [-11.0, -4.0, 2.8, 9.6, 16.2][j]
		(win[1] as Array).append(rose.call(x))
		(more[3] as Array).append({"x": -x, "y": 9.65, "w": 2.0, "h": 2.0, "head": "circle", "n": 10, "orders": [[0.10, -0.04, "rosso"]], "rev": "rosso", "fill": "goldm", "fill_d": 0.07, "shut": true})
	var st := {
		"bands": [[0.0, 0.42, "basp", 0.03], [0.42, 7.40, NIGHT], [7.40, 7.43, "gilt"], [7.43, 8.55, "andf"], [8.55, 8.58, "gilt"], [8.58, 99.0, NIGHT]],
		"wall_h": TOP,
		"wall": [{"what": "blind", "w": 1.5, "h": 3.4, "y": 1.05, "head": "trap", "gap": 0.9, "orders": [[0.17, 0.07, "basp"], [0.024, 0.015, "gilt"], [0.13, 0.06, "rosso"]], "rev": "goldm", "deep": 0.58, "fill": "goldm", "fill_d": 0.40, "sill": "basp"}],
		"door": {"g": {"head": "step", "orders": jambs(0.8), "rev": "rosso"}, "s": {"head": "trap", "orders": [[0.17, -0.03, "rosso"]], "rev": "basp"}},
		"at": {"talar.east": {"head": "step", "orders": jambs(1.2), "rev": "rosso"}}}
	r["walls"] = Rooms.walls(z, r, st, {"win": win, "more": more, "keep": {2: [[0.0, 11.0, 0.0, 11.0]], 3: [[9.2, 11.6, 0.0, 9.0]]}})
	_niches(z, r)
	# ten columns of one stone, and the stepped arches they carry down the length of the hall
	for x: float in ROWS:
		for q: float in COLS:
			k.put(pillar(k, 9.4, 0.60, 1.3), Transform3D(Basis.IDENTITY, Vector3(x, 0, q)))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
		var xs: Array = [-19.0]
		for j in COLS.size():
			xs.append(-float(COLS[COLS.size() - 1 - j]))
		xs.append(19.0)
		Sets.arcade(k, xs, 9.4, TOP + 0.02, {"t": 0.9, "head": "step", "key": "rosso", "rev": "rosso", "edge": "gilt", "gap": 2.3})
		k.pop()
	for x: float in [-11.0, 7.0]:      # (what goes on behind these two is nobody's business)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.0, 19.24)))
		k.put(Parts.drapes(k, "vt.#3a1412", 1.60, 2.42, {"line": "vt.#3a1412", "tie": 1.05, "rod": "wal"}), Transform3D.IDENTITY)
		k.pop()
	z.thing({"id": "feast.columns", "p": Vector3(6.5, 1.6, -0.6), "kind": "look"})
	z.thing({"id": "feast.floor", "p": Vector3(-2.0, 0.3, 0.0), "kind": "look"})


## a column of the high plain: its corners cut back in steps, drawing in as it goes up; a band of cut stone; a head that comes out again step by step
static func pillar(k: Cd, h: float, r: float, cap: float, key := "rosso", foot := "basp") -> String:
	var nm := "pillar_%d_%d_%s" % [int(h * 100), int(r * 1000), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var sec := func(q: float) -> PackedVector2Array: return Cd.cruci(q, q, 2, q * 0.20)
	for j in 3:
		var q := r * (1.62 - 0.17 * j)
		p.prism(foot, Cd.rect2(-q, -q, q, q), r * 0.26 * j, r * 0.26 * (j + 1))
	var y0 := r * 0.78
	p.prism("gilt", sec.call(r * 1.07), y0, y0 + 0.030)
	var y3 := h - cap * 1.05
	var ya := lerpf(y0, y3, 0.66)
	var yb := ya + r * 1.9
	var at := func(y: float) -> float: return r * lerpf(1.0, 0.80, (y - y0) / (y3 - y0))
	p.taper(key, sec.call(at.call(y0)), y0 + 0.030, sec.call(at.call(ya)), ya, {"top": false})
	p.taper("andf.r" if key == "rosso" else key, sec.call(float(at.call(ya)) + 0.018), ya + 0.028, sec.call(float(at.call(yb)) + 0.018), yb - 0.028, {"top": false})
	for y: float in [ya, yb - 0.028]:
		p.prism("gilt", sec.call(float(at.call(y)) + 0.030), y, y + 0.028, {"bot": true})
	p.taper(key, sec.call(at.call(yb)), yb, sec.call(at.call(y3)), y3, {"top": false})
	var n := 5
	var dy := (h - y3) / n
	for j in n:
		var g := lerpf(r * 0.80, cap, pow((j + 1.0) / n, 1.15))
		p.prism("gilt", sec.call(g - 0.02), y3 + dy * j - 0.001, y3 + dy * j + 0.020, {"bot": true})
		p.prism(key, sec.call(g), y3 + dy * j + 0.018, y3 + dy * (j + 1), {"bot": true})
	p.sol_cyl(Vector3.ZERO, r * 1.25, minf(h, 5.0))
	return nm


## what stands in the gold: one cup each, black or silver, and a flame on either side of it
static func _niches(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	var n := 0
	for w: Dictionary in r["walls"]:
		for u: Dictionary in w["ops"]:
			if str(u.get("what", "")) != "blind":
				continue
			k.push((w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(float(u["s"]), float(u["y"]), 0.0)))
			k.bx("basp", -0.17, 0.0, -0.36, 0.17, 0.52, -0.06, 0.012, "b")
			k.put(_cup_of(k, n % 4), Transform3D(Basis(Vector3.UP, 0.35 * sin(n * 1.7)), Vector3(0, 0.52, -0.21)))
			for s: float in [-1.0, 1.0]:
				k.put(_flame(k), Transform3D(Basis.IDENTITY, Vector3(s * 0.46, 0.0, -0.25)))
			if n % 2 == 0:
				z.omni((k.xf as Transform3D) * Vector3(0, 1.0, 0.10), WARM, 0.95, 4.4, {"gi": 1.6, "fog": 0.3, "spec": 0.25, "role": "eve", "by": 0.75})
			else:
				z.omni((k.xf as Transform3D) * Vector3(0, 1.0, 0.10), WARM, 0.95, 4.4, {"gi": 1.6, "fog": 0.3, "spec": 0.25, "role": "eve", "by": 0.75, "far": 60.0})
			if n == 6:
				z.thing({"id": "feast.niches", "p": (k.xf as Transform3D) * Vector3(0, 0.7, 0.2), "kind": "look"})
			k.pop()
			n += 1


## a light for a table: butter in a silver goblet
static func _flame(k: Cd) -> String:
	if k.has_part("feast_flame"):
		return "feast_flame"
	var p := k.piece("feast_flame", 60.0)
	p.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.052, 0.0), v2(0.046, 0.010), v2(0.013, 0.030), v2(0.018, 0.052), v2(0.011, 0.074), v2(0.050, 0.112), v2(0.060, 0.150), v2(0.064, 0.152), v2(0.057, 0.150), v2(0.050, 0.138)]), 22)
	p.lathe("cal", PackedVector2Array([v2(0.052, 0.139), v2(0.0, 0.141)]), 22)
	p.lathe("g.flame", PackedVector2Array([v2(0.003, 0.140), v2(0.012, 0.158), v2(0.011, 0.176), v2(0.0, 0.212)]), 10)
	return "feast_flame"


## what was drunk from when something was sworn: a beaker, a horn on its foot, a flask with a stirrup, a pair of bowls joined
static func _cup_of(k: Cd, j: int) -> String:
	var nm := "feast_cup_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	match j:
		0:      # a beaker, waisted, with a band of cut work
			p.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.075, 0.0), v2(0.072, 0.03), v2(0.060, 0.12), v2(0.062, 0.18)]), 32)
			p.lathe("gilt", PackedVector2Array([v2(0.062, 0.18), v2(0.066, 0.183), v2(0.069, 0.235), v2(0.066, 0.24)]), 32)
			p.lathe("silv", PackedVector2Array([v2(0.066, 0.24), v2(0.088, 0.34), v2(0.092, 0.345), v2(0.086, 0.345), v2(0.060, 0.22), v2(0.0, 0.20)]), 32)
		1:      # a black horn, bent, on a silver foot
			var pts := PackedVector3Array()
			var rad: Array = []
			for i in 15:
				var t := i / 14.0
				pts.append(Vector3(-0.20 + 0.40 * t, 0.17 + 0.17 * pow(t, 2.2) - 0.05 * sin(PI * t), 0.0))
				rad.append(lerpf(0.008, 0.055, pow(t, 0.8)))
			p.tube("jet", pts, rad, 18, false)
			p.ball("gilt", pts[0], 0.014, 10)
			var d := (pts[14] - pts[13]).normalized()
			p.tube("silv", PackedVector3Array([pts[14] - d * 0.05, pts[14] + d * 0.006]), [0.054, 0.060], 20, true)
			p.tube("silv", PackedVector3Array([Vector3(-0.02, 0.015, 0), Vector3(-0.02, 0.17, 0)]), [0.020, 0.012], 10, true)
			p.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.070, 0.0), v2(0.055, 0.012), v2(0.018, 0.022)]), 24)
		2:      # a flask with a stirrup for a neck
			p.lathe("jet", PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.060, 0.012), v2(0.115, 0.075), v2(0.120, 0.120), v2(0.090, 0.170), v2(0.0, 0.190)]), 32)
			var a := PackedVector3Array()
			for i in 13:
				var t := PI * i / 12.0
				a.append(Vector3(cos(t) * 0.062, 0.165 + sin(t) * 0.085, 0.0))
			p.tube("jet", a, 0.013, 10, true)
			p.tube("jet", PackedVector3Array([Vector3(0, 0.245, 0), Vector3(0, 0.325, 0)]), [0.015, 0.019], 12, true)
			p.lathe("gilt", PackedVector2Array([v2(0.0185, 0.312), v2(0.022, 0.315), v2(0.022, 0.330), v2(0.0, 0.330)]), 12)
		_:      # two bowls that can only be drunk from together
			for s: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.092, 0, 0)))
				p.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.040, 0.0), v2(0.034, 0.016), v2(0.070, 0.055), v2(0.084, 0.105), v2(0.080, 0.108), v2(0.064, 0.060), v2(0.0, 0.030)]), 28)
				p.pop()
			p.tube("gilt", PackedVector3Array([Vector3(-0.012, 0.085, 0), Vector3(0.012, 0.085, 0)]), 0.014, 10, true)
	return nm


## the mountain turned over: five steps, each with its lamps behind its lip, and a leaf of gold on top; over the aisles, coffers
static func _ceiling(z: Node3D) -> void:
	var k: Cd = z.k
	for q: Array in [[-19.0, -10.95], [6.95, 15.0]]:
		var a := Cd.rect2(q[0], -19.0, q[1], 19.0)
		var r := {"poly": a, "y": 0.0, "h": TOP, "c": v2((q[0] + q[1]) * 0.5, 0.0)}
		Rooms.ceiling(z, r, a, TOP, {"k": "coffer", "keys": ["wal", "ta.#3a1612", NIGHT, "goldm"], "cell": 2.0, "deep": 0.46})
	var p := Cd.rect2(ROWS[0] + 0.45, -19.0, ROWS[1] - 0.45, 19.0)
	var y := TOP
	for j in 5:
		var q := Cd.inset(p, 0.95)
		k.band(STEPS[j], p, q, y, false)
		# the lip that hides the lamps, and the lit riser behind it
		k.sweep("gilt", q, PackedVector2Array([v2(-0.03, 0.0), v2(-0.03, -0.022), v2(0.03, -0.022), v2(0.03, 0.09), v2(0.0, 0.09)]), y, {"closed": true})
		k.sweep("g.cove", q, PackedVector2Array([v2(-0.22, 0.0), v2(-0.22, 0.34)]), y, {"closed": true})
		k.band("ta.wh", Cd.inset(q, -0.22), q, y, true)
		p = Cd.inset(q, -0.22)
		y += 0.34
	k.flat("goldm", p, y, false)
	Rooms.shade_top(z, Cd.rect2(-19.0, -19.0, 15.0, 19.0), y + 0.6)
	for zz: float in [-11.5, 0.0, 11.5]:
		z.area(Vector3(XC, y - 0.1, zz), Vector3(0, -1, 0), 7.6, 9.0, Color(1.0, 0.86, 0.64), 1.25, 18.0, {"role": "eve", "by": 0.55, "gi": 1.5, "fog": 0.4, "spec": 0.4})
	var r2 := {"poly": Cd.rect2(-19, -19, 15, 19), "y": 0.0, "h": TOP, "c": v2(XC, 0.0)}
	for zz: float in [-3.6, 7.4]:
		Sets.hung(z, r2, "wheel", 0.0, zz, 13.9, 5.6, 3.6, 16.0, {"r": 2.5, "n": 40, "shadow": true})
	for j in 4:
		for s in 2:
			Sets.hung(z, r2, "glass", [-12.7, 12.7][s], [-10.8, -4.0, 2.8, 9.6][j], TOP, 7.2, 1.15 if (j + s) % 2 == 0 else 0.0, 10.0, {"s": 1.25, "glow": "g.oil", "key": "iron"})


static func _gallery(z: Node3D) -> void:
	var k: Cd = z.k
	# its floor, carried by the first two columns and by brackets from the wall
	var g := Cd.rect2(-19.0, -19.0, 15.0, -14.6)
	k.flat("wal", g, 6.4)
	k.sol_floor(g, 6.4, 0.45)
	k.bx("wal", -19.0, 5.95, -14.62, 15.0, 6.42, -14.40, 0.0, "n")
	k.bx("gilt", -19.0, 6.42, -14.64, 15.0, 6.445, -14.375, 0.0)
	k.bx("gilt", -19.0, 5.925, -14.64, 15.0, 5.95, -14.38, 0.0)
	Rooms.ceiling(z, {"poly": g, "y": 0.0, "h": 5.95, "c": v2(XC, -16.8)}, g, 5.95, {"k": "coffer", "keys": ["wal", "wal", NIGHT, "goldm"], "cell": 1.45, "deep": 0.40})
	k.parapet("wal", "ja.k", PackedVector3Array([Vector3(-17.2, 6.4, -14.75), Vector3(14.9, 6.4, -14.75)]), 1.05, {"gold": "brass"})
	# cloth from five valleys, hung over the rail for the day
	for j in 5:
		k.put(Parts.hanging(k, ["br.pang", "br.horn"][j % 2], 1.7, 2.35, "wal", j * 1.3), Transform3D(Basis.IDENTITY, Vector3([-14.6, -8.6, -2.0, 4.6, 10.6][j], 5.30, -14.40)))
	# up to it along the west wall
	Sets.flight(z, Vector3(-18.13, 6.4, -14.6), v2(0, 1), 1.7, 6.4, 11.0, {"key": "basp", "nose": "brass", "open": true, "soffit": "wal", "line": "wal", "rail": "brass", "sides": [-1.0]})
	# the musicians' places and the two horns
	z.prop("xanadu_court_dulcimer", Vector3(3.2, 6.4, -17.4), 0.3)
	z.prop("xanadu_court_instrument_rack", Vector3(-9.6, 6.4, -18.5), 0.0)
	z.prop("xanadu_court_instrument_rack", Vector3(8.6, 6.4, -18.5), 0.0)
	k.put(Parts.rug(k, "rp.#571513", 9.0, 2.2, "rp.#1c1411", "mu.oc"), Transform3D(Basis.IDENTITY, Vector3(-2.0, 6.402, -17.4)))
	for q: Array in [[-13.0, 0], [-11.2, 1], [-7.0, 0], [-2.6, 1], [-0.9, 0], [6.4, 1], [10.4, 0], [12.2, 1]]:
		k.put(Parts.cushion(k, SEATS[q[1]], 0.66, 0.66, 0.18), Transform3D(Basis(Vector3.UP, 0.2 * sin(float(q[0]))), Vector3(q[0], 6.42, -17.1)))
	for s: float in [-1.0, 1.0]:
		_horn(k, s)
	z.omni(Vector3(-9.0, 9.0, -17.0), WARM, 1.2, 9.0, {"role": "eve", "by": 0.6, "gi": 1.2})
	z.omni(Vector3(5.0, 9.0, -17.0), WARM, 1.2, 9.0, {"role": "eve", "by": 0.6, "gi": 1.2})
	for x: float in [-7.0, 3.0]:
		k.put(Parts.glass_lamp(k, 1.4, 1.1, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(x, 5.93, -17.0)))
		z.omni(Vector3(x, 4.2, -17.0), WARM, 1.0, 7.5, {"gi": 1.3})
	z.thing({"id": "feast.horns", "p": Vector3(-2.0, 6.0, -11.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "feast.cloth", "p": Vector3(-2.0, 5.6, -14.0), "kind": "look", "reach": 7.0})


## a horn of beaten copper in four lengths that slide into one another: from the player's mouth over the rail and out above the hall
static func _horn(k: Cd, s: float) -> void:
	var a := Vector3(XC + s * 3.2, 7.30, -17.5)
	var b := Vector3(XC + s * 3.2, 7.95, -8.7)
	var d := (b - a).normalized()
	var L := a.distance_to(b)
	var line := [[0.0, 0.040], [0.004, 0.046], [0.010, 0.030], [0.016, 0.019], [0.24, 0.036], [0.26, 0.046], [0.53, 0.074], [0.55, 0.086], [0.78, 0.124], [0.80, 0.138], [0.88, 0.172], [0.93, 0.222], [0.965, 0.292], [0.985, 0.370], [1.0, 0.470]]
	var pts := PackedVector3Array()
	var rad: Array = []
	for q: Array in line:
		pts.append(a + d * L * float(q[0]))
		rad.append(q[1])
	k.tube("copp", pts, rad, 36, false)
	var inn: Array = []      # the inside of its bell
	var X := d.cross(Vector3.UP).normalized()
	var Y := X.cross(d).normalized()
	for i in range(8, line.size()):
		var row := PackedVector3Array()
		for j in 37:
			var t := TAU * j / 36.0
			row.append(pts[i] + (X * cos(t) + Y * sin(t)) * (float(rad[i]) - 0.010))
		inn.append(row)
	k.sheet("bron", inn, false, -1.0, true)
	var lip := PackedVector3Array()
	for j in 49:
		var t := TAU * j / 48.0
		lip.append(b + (X * cos(t) + Y * sin(t)) * 0.468)
	k.tube("silv", lip, 0.014, 8)
	for q: Array in [[0.245, 0.044, 0.10], [0.535, 0.084, 0.16], [0.785, 0.136, 0.22], [0.90, 0.196, 0.06]]:      # silver where they join
		var c := a + d * L * float(q[0])
		var w: float = q[2]
		var R: float = q[1]
		k.tube("silv", PackedVector3Array([c - d * w, c - d * (w - 0.02), c + d * (w - 0.02), c + d * w]), [R + 0.002, R + 0.012, R + 0.012, R + 0.002], 30, true)
		for t: float in [-0.6, 0.0, 0.6]:
			k.tube("silv", PackedVector3Array([c + d * (w * t - 0.012), c + d * (w * t + 0.012)]), R + 0.022, 30, true)
	for t: float in [0.60, 0.89]:      # two chains to the ceiling
		var p := a + d * L * t
		k.tube("iron", PackedVector3Array([p + Vector3(0, 0.08, 0), Vector3(p.x, TOP + 1.68, p.z)]), 0.008, 5)


## the high table under the sun that is out
static func _high(z: Node3D) -> void:
	var k: Cd = z.k
	k.sb("rosso", XC - 8.2, 0.0, 12.9, XC + 8.2, 0.17, 19.0, 0.015)
	k.sb("basp", XC - 7.8, 0.17, 13.3, XC + 7.8, 0.34, 19.0, 0.015)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(XC, 5.55, 19.0)))
	k.lathe_z("obs.m", Vector3(0, 0, 0.27), 2.80, 0.06, 112)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, 0.27)))
	k.lathe_z("basp", Vector3.ZERO, 2.79, 0.02, 64)
	k.pop()
	# its crown: two hundred and sixteen needles of leaf, no two of a length, drawn out into streamers as one sees them in the sky
	k.lathe_z("goldm", Vector3(0, 0, 0.0), 2.96, 0.010, 96)
	for j in 216:
		var a := TAU * j / 216.0
		var out := pow(absf(sin(a + 0.35 * sin(a * 2.0 + 0.6))), 3.0) * 1.15 + 0.55 * pow(absf(cos(a * 1.5 + 0.9)), 6.0)
		var L := 3.08 + (0.24 + out) * (0.35 + 0.65 * fposmod(j * 0.618034, 1.0)) * (1.0 if j % 3 else 0.45)
		var d := v2(sin(a), cos(a))
		var n := v2(d.y, -d.x)
		var w := 0.040
		var p0 := d * 2.60 - n * w
		var p1 := d * 2.60 + n * w
		var m0 := d * 2.60
		var t := d * L
		k.face("goldm", PackedVector3Array([Vector3(p0.x, p0.y, 0.006), Vector3(m0.x, m0.y, 0.055), Vector3(t.x, t.y, 0.010)]), Vector3(-n.x, -n.y, 1.0).normalized())
		k.face("goldm", PackedVector3Array([Vector3(p1.x, p1.y, 0.006), Vector3(t.x, t.y, 0.010), Vector3(m0.x, m0.y, 0.055)]), Vector3(n.x, n.y, 1.0).normalized())
	for j in 10:
		var a := TAU * (j + 0.5) / 10.0
		z.omni((k.xf as Transform3D) * Vector3(sin(a) * 2.42, cos(a) * 2.42, 0.22), Color(1.0, 0.88, 0.66), 3.6, 3.8, {"nogi": true, "fog": 0.8, "spec": 0.4, "att": 1.0})
	k.pop()
	z.area(Vector3(XC, 5.55, 18.6), Vector3(0, 0, -1), 6.4, 6.4, Color(1.0, 0.78, 0.48), 0.10, 9.0, {"gi": 1.6, "fog": 0.0, "spec": 0.0})      # (what comes back off the leaf)
	# the Sultan's place, which is four people's, and eight more
	z.prop("xanadu_court_great_divan", Vector3(XC, 0.34, 17.4), PI)
	k.put(Parts.cushion(k, SEATS[0], 1.1, 0.9, 0.24), Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 15.95)))
	for j in 8:
		var x: float = XC + [-6.6, -5.3, -4.0, -2.7, 2.7, 4.0, 5.3, 6.6][j]
		k.put(Parts.cushion(k, SEATS[[0, 2, 1, 0, 0, 1, 2, 0][j]], 0.8, 0.8, 0.22), Transform3D(Basis(Vector3.UP, 0.06 * (j - 3.5)), Vector3(x, 0.345, 16.0)))
		k.put(Parts.bolster(k, SEATS[1], 0.15, 0.9), Transform3D(Basis.IDENTITY, Vector3(x, 0.345, 16.62)))
	_table(z, 13.8, 1.15, Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 14.85)), 16)
	for x: float in [XC - 7.2, XC + 7.2]:
		z.prop("xanadu_court_lamp_tree", Vector3(x, 0.34, 17.6), 0.0)
		z.omni(Vector3(x, 2.3, 17.2), WARM, 1.5, 7.0, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.7})
	z.omni(Vector3(XC, 1.55, 14.9), WARM, 1.7, 7.5, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.6})
	z.thing({"id": "feast.sun", "p": Vector3(XC, 2.6, 18.4), "kind": "look", "reach": 5.0})


## a low table l long along x in its own frame, laid: a runner, dishes in turn, ewers, a cup to each place, lamps
static func _table(z: Node3D, l: float, w: float, at: Transform3D, seats: int) -> void:
	var k: Cd = z.k
	k.push(at)
	k.bx("jet", -l * 0.5, 0.325, -w * 0.5, l * 0.5, 0.38, w * 0.5, 0.008)
	k.bx("brass", -l * 0.5 - 0.003, 0.345, -w * 0.5 - 0.003, l * 0.5 + 0.003, 0.351, w * 0.5 + 0.003, 0.0, "tb")
	var m := maxi(2, roundi(l / 1.9))
	for j in m + 1:
		var x := -l * 0.5 + 0.25 + (l - 0.5) * j / m
		k.bx("wal", x - 0.05, 0.0, -w * 0.5 + 0.10, x + 0.05, 0.325, w * 0.5 - 0.10, 0.006, "tb")
	k.bx("wal", -l * 0.5 + 0.25, 0.07, -0.03, l * 0.5 - 0.25, 0.13, 0.03, 0.0)
	k.bx("br.pang", -l * 0.5 + 0.04, 0.381, -w * 0.24, l * 0.5 - 0.04, 0.386, w * 0.24, 0.0, "b")
	k.sol_box(-l * 0.5, 0.0, -w * 0.5, l * 0.5, 0.40, w * 0.5)
	k.pop()
	# what is on it is drawn apart: the hall is laid for the feast and cleared after it (`laid`)
	var t: Cd = z.get_meta("laid")
	t.push(at)
	var what := ["pilaf", "fruit", "birds", "sweets", "bread", "melon", "soup", "nuts"]
	var n := roundi(l / 0.62)
	for j in n:
		var x := -l * 0.5 + l * (j + 0.5) / n
		if j % 4 == 3:
			t.put(_flame(t), Transform3D(Basis.IDENTITY, Vector3(x, 0.386, 0.0)))
		elif j % 8 == 5:
			t.put(Parts.ewer(t, 0.36, "silv"), Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(x, 0.388, 0.06)))
			t.put(Parts.cup(t, "silv"), Transform3D(Basis.IDENTITY, Vector3(x + 0.15, 0.388, -0.05)))
		else:
			t.put(Parts.dish(t, what[(j * 3 + roundi(at.origin.x + at.origin.z)) % 8], 0.21 + 0.03 * (j % 3), ["silv", "gz.bk", "copp", "gz.bk"][j % 4]), Transform3D(Basis(Vector3.UP, j * 0.9), Vector3(x, 0.388, 0.03 * (j % 3 - 1))))
	for j in seats:
		for s: float in [-1.0, 1.0]:
			var x := -l * 0.5 + l * (j + 0.5) / seats
			t.put(Parts.cup(t, "silv"), Transform3D(Basis.IDENTITY, Vector3(x + 0.10, 0.381, s * w * 0.36)))
			t.put(Parts.cup(t, "gz.bk", 0.05), Transform3D(Basis.IDENTITY.scaled(Vector3(1.5, 1.0, 1.5)), Vector3(x - 0.08, 0.381, s * w * 0.36)))
	t.pop()


static func _tables(z: Node3D) -> void:
	var k: Cd = z.k
	var i := 0
	for s: float in [-1.0, 1.0]:
		for zz: float in [-7.6, -0.9, 5.8]:
			var x := XC + s * 6.2
			_table(z, 5.7, 1.0, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, zz)), 6)
			for j in 6:
				for t: float in [-1.0, 1.0]:
					k.put(Parts.cushion(k, SEATS[(j + i) % 3], 0.68, 0.68, 0.18), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.1 + i)), Vector3(x + t * 0.98, 0.005, zz - 2.4 + 0.96 * j)))
			z.omni(Vector3(x, 1.35, zz), WARM, 0.8, 5.0, {"role": "eve", "by": 0.6, "gi": 1.2, "fog": 0.3})
			i += 1
	# the lesser guests, in the aisles
	for q: Array in [[-14.9, 0.6], [-14.9, 6.4], [-14.9, 12.6], [10.9, -3.4], [10.9, 3.2], [10.9, 13.0]]:
		var r := {"c": v2(q[0], q[1]), "y": 0.0}
		k.put(Parts.rug(k, "rp.#4f1614", 3.2, 4.4, "rp.#1c1411", "mu.oc"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.004, q[1])))
		Sets.tray(z, r, 0.0, 0.0, ["pilaf", "fruit", "bread", "sweets"], {"r": 0.72, "h": 0.42, "key": "brass", "cups": 6})
		Sets.round_seats(z, r, 0.0, 0.0, 1.28, 6, SEATS, 0.2)
	z.prop("xanadu_court_sorbet_table", Vector3(12.9, 0, -11.4), -PI * 0.5)


# ------------------------------------------------------------------ the balcony: one red stone, and the noise of the water
static func _balcony(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.balcony")
	Rooms.floor_(z, r, {"key": "cu.#8a5a48", "border": [[0.34, "basp"]]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.42, "basp", 0.03], [0.42, 4.55, "reda"], [4.55, 5.45, "andf", 0.02], [5.45, 99.0, "reda"]], "door": {"g": {"head": "step", "orders": [[0.24, -0.05, "rosso"], [0.14, 0.05, "basp"]], "rev": "rosso"}}}, {"only": [0, 2, 3], "h": 9.0})
	open_side(k)
	Rooms.ceiling(z, r, r["poly"], 9.0, {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.2, "board": "smok.w"})
	for j in 4:
		Sets.hung(z, r, "glass", 0.0, -14.0 + 9.4 * j, 9.0, 5.4, 1.4, 9.0, {"s": 1.3, "glow": "ln.wh", "key": "iron"})
	for q: Array in [[-17.6, -11.2], [-4.6, 4.6], [11.2, 17.6]]:      # a seat of the same stone along the wall
		k.sb("rosso", 16.4, 0.0, q[0], 16.95, 0.44, q[1], 0.03)
		for j in 3:
			k.put(Parts.cushion(k, SEATS[j % 2], 0.8, 0.46, 0.10), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(16.70, 0.44, lerpf(q[0], q[1], (j + 0.5) / 3.0))))
	for j in 5:
		Sets.pot(z, r, ["palmfan", "fern", "palmfan", "fern", "palmfan"][j], 1.45, -16.4 + 8.2 * j, 0.62, "cu.#3a322c", "cu.#3a322c", 1.1)
	z.area(Vector3(20.4, 3.0, 0.0), Vector3(-1, -0.12, 0), 37.0, 4.4, DAY, 0.55, 4.7, {"role": "day", "gi": 1.5, "fog": 0.2, "spec": 0.3})
	z.probe(Vector3(18.7, 4.4, 0.0), Vector3(4.8, 9.4, 38.4), {"box": true})
	z.thing({"id": "feast.chasm", "p": Vector3(20.6, 1.2, 0.2), "kind": "look", "reach": 3.0})


## its open side: nine stepped arches on columns (cd_z_shells.gd draws this again for those who look from the other side of the chasm)
static func open_side(k: Cd) -> void:
	var xs: Array = []
	for j in 10:
		xs.append(-19.0 + 0.25 + 37.5 * j / 9.0)
	for j in 10:
		k.put(pillar(k, 5.0, 0.27, 0.56), Transform3D(Basis.IDENTITY, Vector3(20.6, 0, -float(xs[j]))))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(20.6, 0, 0)))
	Sets.arcade(k, xs, 5.0, 9.05, {"t": 0.5, "head": "step", "key": "reda", "rev": "rosso", "gap": 1.1})
	k.pop()
	for j in 9:
		k.parapet("rosso", "ja.r", PackedVector3Array([Vector3(20.6, 0, -float(xs[j]) - 0.34), Vector3(20.6, 0, -float(xs[j + 1]) + 0.34)]), 1.0, {})


# ------------------------------------------------------------------ the servery
const PLAIN := {"floor": {"key": "terr"}, "bands": [[0.0, 0.12, "pt.sl"], [0.12, 1.9, "gz.wh"], [1.9, 1.98, "wal"], [1.98, 99.0, "pt.wh"]]}
static func _servery(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.servery")
	# the stair down to the larders leaves westward from (-2, 26); the hoist is by the south wall
	var hole := Sets.well(v2(-2.0, 26.0), v2(-1, 0), 1.8, 7.0, 12.0, 2.5, 0.8)
	var shaft := Cd.rect2(11.2, 25.2, 12.8, 26.8)
	Rooms.floor_(z, r, {"key": "terr", "wells": [hole, shaft]})
	Rooms.walls(z, r, PLAIN)
	Rooms.ceiling(z, r, r["poly"], 5.0, {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.3, "board": "smok.w"})
	Sets.flight(z, Vector3(-2.0, 0.0, 26.0), v2(-1, 0), 1.8, 0.8537, 1.4634, {"key": "cu.gy", "wall": "pt.wh"})
	Sets.well_rail(z, hole, 0.0)
	k.prism("cu.gy", Cd.rect2(11.0, 25.0, 13.0, 25.2), 0.0, 0.9)
	for q: Array in [[11.0, 26.8, 13.0, 27.0], [11.0, 25.2, 11.2, 26.8], [12.8, 25.2, 13.0, 26.8]]:
		k.sb("cu.gy", q[0], 0.0, q[1], q[2], 0.9, q[3], 0.0)
	k.sol_box(11.0, 0.0, 25.0, 13.0, 0.9, 25.2)
	for q: Array in [[11.1, 25.1], [12.9, 25.1], [11.1, 26.9], [12.9, 26.9]]:      # the hoist: four posts, a wheel, a tray on its ropes
		k.bx("beam", q[0] - 0.07, 0.0, q[1] - 0.07, q[0] + 0.07, 4.6, q[1] + 0.07, 0.0)
	k.bx("beam", 10.9, 4.45, 25.9, 13.1, 4.65, 26.1, 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(12.0, 3.9, 26.0)))
	k.put(k.wheel_part("beam", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3(0.42, 0.42, 0.6)), Vector3.ZERO))
	k.pop()
	k.bx("beam", 11.3, 0.92, 25.3, 12.7, 0.98, 26.7, 0.0)
	for x: float in [11.36, 12.64]:
		k.tube("mu.oc", PackedVector3Array([Vector3(x, 0.98, 26.0), Vector3(12.0 + signf(x - 12.0) * 0.40, 3.9, 26.0)]), 0.016, 6)
	# the long counters: what goes in is on the left, what comes back on the right
	for q: Array in [[-6.4, 22.4, 7.6], [2.6, 22.4, 6.6]]:
		var r2 := {"c": v2(q[0], q[1]), "y": 0.0}
		k.sb("cu.gy", q[0] - float(q[2]) * 0.5, 0.0, q[1] - 0.45, q[0] + float(q[2]) * 0.5, 0.86, q[1] + 0.45, 0.02)
		k.bx("mb.wh", q[0] - float(q[2]) * 0.5 - 0.04, 0.86, q[1] - 0.50, q[0] + float(q[2]) * 0.5 + 0.04, 0.92, q[1] + 0.50, 0.01)
		for j in 7:
			var x := -float(q[2]) * 0.5 + float(q[2]) * (j + 0.5) / 7
			Sets.put(z, r2, Parts.dish(k, ["pilaf", "birds", "bread", "sweets", "soup", "fruit", "melon"][j], 0.26, ["silv", "gz.wh", "gz.wh"][j % 3]), x, 0.0, 40.0 * j, 0.925)
	Sets.shelves(z, r, 2, 3.6, 13.0, 2.7, ["plate", "jars", "loaves", "plate"], {"n": 5})
	Sets.shelves(z, r, 2, -15.4, -3.4, 2.7, ["plate", "loaves", "jars", "cloth"], {"n": 5})
	z.prop("xanadu_common_tea_copper", Vector3(-17.4, 0, 30.0), PI * 0.5)
	z.prop("xanadu_common_tea_copper", Vector3(-17.4, 0, 28.0), PI * 0.5)
	z.prop("xanadu_common_alarm_gong", Vector3(-14.4, 0, 21.2), 0.0)
	z.prop("xanadu_common_workbench", Vector3(-9.6, 0, 28.6), 0.0)
	z.prop("xanadu_common_workbench", Vector3(5.6, 0, 27.8), 0.0)
	z.prop("xanadu_common_robe_rack", Vector3(14.2, 0, 22.0), -PI * 0.5)
	for x: float in [-12.0, -3.4, 5.4, 12.2]:
		Sets.hung(z, {"c": v2(0, 0), "y": 0.0}, "glass", x, 25.4 if x < 8.0 else 23.6, 5.0, 1.9, 1.6, 9.0, {"key": "iron", "role": {}, "shadow": absf(x + 3.4) < 0.1})
	z.bounce(Vector3(XC, 2.4, 26.2), Vector3(35.0, 5.6, 12.6), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(XC, 2.5, 26.2), Vector3(34.2, 5.4, 11.8), {"box": true, "interior": true})
	z.thing({"id": "feast.gong", "p": Vector3(-14.4, 1.2, 21.4), "kind": "use"})
	z.thing({"id": "feast.count", "p": Vector3(5.6, 1.0, 27.8), "kind": "read"})
