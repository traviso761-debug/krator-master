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
const Garden := preload("res://citadel/cd_garden.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Backs := preload("res://citadel/cd_kitchen_rooms.gd")
const House := preload("res://citadel/cd_house.gd")
const Scullery := preload("res://citadel/cd_scullery.gd")
const Old := preload("res://citadel/cd_old.gd")
const XC := -2.0          # the hall's middle
const COLS := [-14.2, -7.4, -0.6, 6.2, 13.0]
const ROWS := [-10.5, 6.5]
const TOP := 12.4
const NIGHT := "ta.#0b1116.m"                                                   # lime polished black: the walls over the frieze, the squares of the ceilings
const HANGS := 1.03                                                            # from here up to the frieze they are feathered (shaders/cd_plume.gdshader)
const STEPS := ["ta.#1c1411", "ta.#3a1612", "ta.#61241a", "ta.#8c4424", "ta.#b9732f"]    # and the way up to the gold
const SEATS := ["vt.#47221e", "vt.#2b1a17", "da.#66492a"]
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
	z.mats.call("like", "basp.h", "basp", {"gain": 0.36})
	Rooms.floor_(z, r, {"key": "basp.h", "border": [[0.70, "rosso"], [0.024, "brass"]]})
	_lozenges(k)
	# something has fallen into the middle of the floor, and the rings it made have corners
	for j in 7:
		var R := 0.66 + 0.74 * j
		var a := Cd.moved(Cd.cruci(R, R, 2, R * 0.21), v2(XC, 0.0))
		k.band("goldm", a, Cd.scaled(a, (R - 0.042) / R, v2(XC, 0.0)), 0.006, true)
	var glass := func(x: float) -> Dictionary:
		return {"x": x, "y": 0.75, "w": 2.3, "h": 5.4, "head": "step", "orders": jambs(0.9), "rev": "rosso", "fill": "gl.alab", "fill_d": 0.36, "lamp": [Color(1.0, 0.86, 0.68), 0.95, 13.0, 0.6]}
	var rose := func(x: float) -> Dictionary:
		return {"x": x, "y": 9.5, "w": 2.3, "h": 2.3, "head": "circle", "n": 10, "orders": [[0.16, -0.05, "rosso"], [0.024, 0.01, "gilt"]], "rev": "rosso", "fill": "gl.honey", "fill_d": 0.36, "lamp": [Color(1.0, 0.80, 0.54), 1.9, 13.0, 0.8]}
	# (east: the frame's x runs south; west: it runs north)
	var win := {1: [glass.call(0.0), glass.call(14.6)]}
	var more := {3: []}
	for j in 5:
		var x: float = [-11.0, -4.0, 2.8, 9.6, 16.2][j]
		(win[1] as Array).append(rose.call(x))
		(more[3] as Array).append({"x": -x, "y": 9.65, "w": 2.0, "h": 2.0, "head": "circle", "n": 10, "orders": [[0.10, -0.04, "rosso"]], "rev": "rosso", "fill": "goldm", "fill_d": 0.07, "shut": true})
	var st := {
		"bands": [[0.0, 1.00, "basp.h", 0.03], [1.00, HANGS, "gilt", 0.012], [HANGS, 7.40, "plume"], [7.40, 7.43, "gilt"], [7.43, 8.55, "andf"], [8.55, 8.58, "gilt"], [8.58, 99.0, "ta.#2c1214.m"]],
		"wall_h": TOP,
		"wall": [{"what": "blind", "w": 1.5, "h": 3.4, "y": 1.05, "head": "trap", "gap": 0.9, "orders": [[0.17, 0.07, "basp"], [0.024, 0.015, "gilt"], [0.13, 0.06, "rosso"]], "rev": "goldm", "deep": 0.58, "fill": "goldm", "fill_d": 0.40, "sill": "basp"}],
		"door": {"g": {"head": "step", "orders": jambs(0.8), "rev": "rosso"}, "s": {"head": "trap", "orders": [[0.17, -0.03, "rosso"]], "rev": "basp"}},
		"at": {"talar.east": {"head": "step", "orders": jambs(1.2), "rev": "rosso"}}}
	r["walls"] = Rooms.walls(z, r, st, {"win": win, "more": more, "keep": {2: [[0.0, 11.0, 0.0, 11.0]], 3: [[9.2, 11.6, 0.0, 9.0]]}})
	_niches(z, r)
	# before the two tall panes stands a lattice of dark wood whose crosses have steps: by day it lies on the floor, by night it is all one sees of them
	z.mats.call("like", "feast.ja", "ja.c", {"lib": "wood.timber", "tint": "5a463a", "cell": 0.27, "bar": 0.032, "gi": Color(0.04, 0.028, 0.02)})
	var east: Dictionary = r["walls"][1]
	k.push(east["fr"])
	for x: float in [0.0, 14.6]:
		var o: Dictionary = glass.call(x)
		o["s"] = float(east["L"]) * 0.5 + x
		k.plate("feast.ja", Cd.line_of(o), -0.22)
	k.pop()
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
		for s: float in [-1.0, 1.0]:
			k.put(corbel(k, 9.4, 0.60, 1.3), Transform3D(Basis.IDENTITY, Vector3(x, 0, s * 19.0)))
	for x: float in [-11.0, 7.0]:      # (what goes on behind these two is nobody's business)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0.0, 19.24)))
		k.put(Parts.drapes(k, "vt.#3a1412", 1.60, 2.42, {"line": "vt.#3a1412", "tie": 1.05, "rod": "wal"}), Transform3D.IDENTITY)
		k.pop()
	z.thing({"id": "feast.columns", "p": Vector3(6.5, 1.6, -0.6), "kind": "look"})
	z.thing({"id": "feast.feathers", "p": Vector3(-18.8, 2.0, -1.8), "kind": "look", "reach": 4.0})
	z.thing({"id": "feast.floor", "p": Vector3(-2.0, 0.3, 0.0), "kind": "look"})


## the floor beyond the rings: the same stepped lozenges as on the walls, porphyry in the black, as red as wine at the bottom of a jug
static func _lozenges(k: Cd) -> void:
	const U := 2.24
	const S_ := 0.16
	var loz := PackedVector2Array()
	var rows: Array = []
	for j in 7:      # (half its breadth at every second hand's breadth of height)
		rows.append(0.08 + S_ * (6 - j))
	for s: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
		var q: Array = []
		for j in 7:
			var y := S_ * j
			q.append(Vector2(float(rows[j]) * s.x, y * s.y))
			q.append(Vector2(float(rows[j]) * s.x, (y + S_) * s.y))
		if s.x * s.y < 0.0:
			q.reverse()
		for v: Vector2 in q:
			if loz.is_empty() or loz[loz.size() - 1].distance_to(v) > 0.001:
				loz.append(v)
	if loz[0].distance_to(loz[loz.size() - 1]) < 0.001:
		loz.remove_at(loz.size() - 1)
	var clear := Cd.rect2(-18.0, -18.0, 14.0, 18.0)
	for i in range(-8, 9):
		for j in range(-8, 9):
			var c := v2(XC + U * i, U * j)
			if absf(c.x - XC) < 6.3 and absf(c.y) < 6.3 and absf(c.x - XC) + absf(c.y) < 9.0:      # (round the rings it is black)
				continue
			if c.y > 12.0 and absf(c.x - XC) < 9.0 or c.x - 1.05 < clear[0].x or c.x + 1.05 > clear[2].x or absf(c.y) > 17.0:
				continue
			k.flat("porph", Cd.moved(loz, c), 0.003)


## THE LAMP: the mountain once more, in bronze and hung up by its foot: three trays with corners, the widest above and the least below, along the edge of each its row of flames, and
## under each a leaf of gold that sees the flames of the next
static func _lamp(z: Node3D, top: float) -> void:
	var k: Cd = z.k
	var nm := "feast_mountain"
	var p := k.piece(nm, 0.0)
	k.shadeless(nm)
	var tiers := [[2.30, 7.60], [1.54, 6.86], [0.80, 6.18]]
	for j in 3:
		var R: float = tiers[j][0]
		var y: float = tiers[j][1]
		var a := Cd.cruci(R, R, 2, R * 0.21)
		var b := Cd.scaled(a, (R - 0.26) / R, Vector2.ZERO)
		p.band("goldm", a, b, y, false)
		p.band("bron.d", a, b, y + 0.014, true)
		p.sweep("bron.m", a, PackedVector2Array([v2(0.0, -0.006), v2(0.014, 0.0), v2(0.019, 0.062), v2(0.010, 0.074), v2(-0.004, 0.068), v2(-0.004, 0.014)]), y, {"closed": true})
		p.sweep("bron.m", b, PackedVector2Array([v2(0.004, 0.014), v2(0.004, 0.044), v2(-0.004, 0.052), v2(-0.014, 0.044), v2(-0.012, 0.0), v2(0.0, -0.006)]), y, {"closed": true})
		var c := Cd.scaled(a, (R - 0.13) / R, Vector2.ZERO)
		for i in c.size():
			var A := c[i]
			var B := c[(i + 1) % c.size()]
			var n := maxi(1, roundi(A.distance_to(B) / 0.27))
			for e in n:
				var q := A.lerp(B, (e + 0.5) / n)
				Parts.oil_cup(p, Vector3(q.x, y + 0.118, q.y), 1.0, "g.oil", "copp.w")
		var up: float = tiers[j - 1][1] if j > 0 else 9.9
		var r1: float = float(tiers[j - 1][0]) - 0.27 if j > 0 else 0.10
		for i in 4:
			var d := Vector2.from_angle(TAU * i / 4.0)
			for s: float in [-1.0, 1.0]:
				var o := Vector2(-d.y, d.x) * s * 0.20 * R
				var foot := d * (R - 0.03) + o
				var head := d * r1 + (o * 1.3 if j > 0 else Vector2.ZERO)
				p.tube("bron.m", PackedVector3Array([Vector3(foot.x, y + 0.07, foot.y), Vector3(head.x, up, head.y)]), 0.0065, 5)
	for e: Array in [[0.40, 6.02, 6.18], [0.25, 5.88, 6.02], [0.11, 5.74, 5.88]]:      # its summit, which is of gold and below everything
		p.prism("goldm", Cd.cruci(e[0], e[0], 2, float(e[0]) * 0.22), e[1], e[2], {"bot": true})
	p.lathe("bron.m", PackedVector2Array([v2(0.0, 9.80), v2(0.13, 9.84), v2(0.15, 9.90), v2(0.13, 9.96), v2(0.045, 10.02), v2(0.0, 10.04)]), 20)
	p.tube("bron.m", PackedVector3Array([Vector3(0, 10.0, 0), Vector3(0, top + 0.10, 0)]), 0.022, 8)
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(XC, 0.0, 0.0)))
	z.omni(Vector3(XC, 5.42, 0.0), WARM, 5.6, 19.0, {"role": "eve", "by": 0.14, "shadow": true, "cube": true, "size": 0.10, "gi": 1.3, "fog": 0.7, "spec": 0.0})
	z.omni(Vector3(XC, 8.7, 0.0), WARM, 1.5, 11.0, {"role": "eve", "by": 0.14, "gi": 0.8, "fog": 0.4, "spec": 0.0})


## a column of the high plain: its corners cut back in steps, drawing in as it goes up; a band of cut stone; a head that comes out again step by step
static func pillar(k: Cd, h: float, r: float, cap: float, key := "rosso", foot := "basp") -> String:
	var nm := "pillar_%d_%d_%s" % [int(h * 100), int(r * 1000), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var skin := "rosso.p" if key == "rosso" else key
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
	p.taper(skin, sec.call(at.call(y0)), y0 + 0.030, sec.call(at.call(ya)), ya, {"top": false})
	p.taper("andf.r" if key == "rosso" else key, sec.call(float(at.call(ya)) + 0.018), ya + 0.028, sec.call(float(at.call(yb)) + 0.018), yb - 0.028, {"top": false})
	for y: float in [ya, yb - 0.028]:
		p.prism("gilt", sec.call(float(at.call(y)) + 0.030), y, y + 0.028, {"bot": true})
	p.taper(skin, sec.call(at.call(yb)), yb, sec.call(at.call(y3)), y3, {"top": false})
	var n := 5
	var dy := (h - y3) / n
	for j in n:
		var g := lerpf(r * 0.80, cap, pow((j + 1.0) / n, 1.15))
		p.prism("gilt", sec.call(g - 0.02), y3 + dy * j - 0.001, y3 + dy * j + 0.020, {"bot": true})
		p.prism(skin, sec.call(g), y3 + dy * j + 0.018, y3 + dy * (j + 1), {"bot": true})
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
	_coffers(k, p, y)
	Rooms.shade_top(z, Cd.rect2(-19.0, -19.0, 15.0, 19.0), y + 0.6)
	for zz: float in [-11.5, 0.0, 11.5]:
		z.area(Vector3(XC, y - 0.52, zz), Vector3(0, -1, 0), 7.6, 9.0, Color(1.0, 0.86, 0.64), 1.25, 18.0, {"role": "eve", "by": 0.22, "gi": 1.5, "fog": 0.4, "spec": 0.4})
	var r2 := {"poly": Cd.rect2(-19, -19, 15, 19), "y": 0.0, "h": TOP, "c": v2(XC, 0.0)}
	_lamp(z, y)
	for j in 4:
		for s in 2:
			var at := Vector3(XC + [-12.7, 12.7][s], TOP, [-10.8, -4.0, 2.8, 9.6][j])
			k.put(Parts.bowl_lamp(k, 0.36, 7.2, "al.r", "bron.m"), Transform3D(Basis(Vector3.UP, j * 0.7 + s), at))
			if (j + s) % 2 == 0:
				z.omni(at + Vector3(0, -6.75, 0), WARM, 1.35, 10.0, {"role": "eve", "by": 0.14, "gi": 1.3, "fog": 0.6, "spec": 0.3})


## and the top itself, nearly nine metres across: beams of cedar both ways, lacquered dark, and in every square between them two steps up to a leaf of gold with a
## stepped cross let down out of it. No two crosses are turned alike, or so the joiner says
static func _coffers(k: Cd, top: PackedVector2Array, y: float) -> void:
	var b := Rect2(top[0], Vector2.ZERO)
	for q in top:
		b = b.expand(q)
	var n := maxi(1, roundi(b.size.x / 1.45))
	var m := maxi(1, roundi(b.size.y / 1.45))
	var w := b.size.x / n
	var d := b.size.y / m
	var p := k.piece("feast_coffer")
	var e := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
	var e1 := Cd.inset(e, 0.115)
	p.band("oak.d", e, e1, -0.34, false)
	p.sweep("oak.d", e1, PackedVector2Array([v2(0.0, -0.34), v2(0.0, -0.14)]), 0.0, {"closed": true})
	p.sweep("gilt", e1, PackedVector2Array([v2(-0.004, -0.16), v2(0.022, -0.155), v2(0.030, -0.138), v2(0.022, -0.120), v2(0.0, -0.118)]), 0.0, {"closed": true})
	for j in 2:
		var a := Cd.inset(e1, 0.10 * j)
		var c := Cd.inset(e1, 0.10 * (j + 1))
		var y0: float = [-0.14, 0.0][j]
		p.band([STEPS[1], STEPS[2]][j], a, c, y0, false)
		p.sweep([STEPS[2], STEPS[3]][j], c, PackedVector2Array([v2(0.0, y0), v2(0.0, y0 + 0.14)]), 0.0, {"closed": true})
	p.flat("goldm", Cd.inset(e1, 0.20), 0.14, false)
	var R := minf(w, d) * 0.5 - 0.42
	p.prism("rosso", Cd.cruci(R, R, 2, R * 0.24), 0.045, 0.139, {"bot": true, "top": false})
	p.prism("goldm", Cd.cruci(R * 0.62, R * 0.62, 2, R * 0.62 * 0.24), 0.015, 0.045, {"bot": true, "top": false})
	p.lathe("gilt", PackedVector2Array([v2(0.0, -0.075), v2(0.030, -0.055), v2(0.042, -0.025), v2(0.030, 0.005), v2(0.050, 0.016)]), 16)
	for i in n:
		for j in m:
			k.put("feast_coffer", Transform3D(Basis.IDENTITY, Vector3(b.position.x + w * (i + 0.5), y, b.position.y + d * (j + 0.5))))


## where the arches come to the end wall there is no room for a column: its head alone stands out of the wall, and goes away downwards in steps
static func corbel(k: Cd, h: float, r: float, cap: float) -> String:
	var nm := "corbel_%d_%d" % [int(h * 100), int(r * 1000)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var sec := func(q: float) -> PackedVector2Array: return Cd.cruci(q, q, 2, q * 0.20)
	var y3 := h - cap * 1.05
	var dy := (h - y3) / 5.0
	for j in 5:
		var g := lerpf(r * 0.80, cap, pow((j + 1.0) / 5.0, 1.15))
		p.prism("gilt", sec.call(g - 0.02), y3 + dy * j - 0.001, y3 + dy * j + 0.020, {"bot": true})
		p.prism("rosso", sec.call(g), y3 + dy * j + 0.018, y3 + dy * (j + 1), {"bot": true})
	for j in 4:
		var g: float = [0.46, 0.35, 0.235, 0.125][j]
		p.prism("rosso", sec.call(g), y3 - 0.17 * (j + 1) + 0.018, y3 - 0.17 * j, {"bot": true})
		p.prism("gilt", sec.call(g - 0.02), y3 - 0.17 * (j + 1), y3 - 0.17 * (j + 1) + 0.020, {"bot": true})
	return nm


static func _gallery(z: Node3D) -> void:
	var k: Cd = z.k
	# its floor, carried by the first two columns and by brackets from the wall
	var g := Cd.rect2(-19.0, -19.0, 15.0, -14.6)
	k.flat("inkf", g, 6.4)
	k.sol_floor(g, 6.4, 0.45)
	k.bx("wal", -19.0, 5.95, -14.62, 15.0, 6.42, -14.40, 0.0, "n")
	k.bx("gilt", -19.0, 6.42, -14.64, 15.0, 6.445, -14.375, 0.0)
	k.bx("gilt", -19.0, 5.925, -14.64, 15.0, 5.95, -14.38, 0.0)
	Rooms.ceiling(z, {"poly": g, "y": 0.0, "h": 5.95, "c": v2(XC, -16.8)}, g, 5.95, {"k": "coffer", "keys": ["wal", "wal", NIGHT, "goldm"], "cell": 1.45, "deep": 0.40})
	k.parapet("wal", "ja.k", PackedVector3Array([Vector3(-17.2, 6.4, -14.75), Vector3(14.9, 6.4, -14.75)]), 1.05, {"gold": "brass"})
	# cloth from five valleys, hung over the rail for the day
	for j in 5:
		k.put(Parts.hanging(k, ["br.horn", "kl.sadu", "kl.awayo", "kl.hen", "kl.brown"][j], 1.7, 2.35, "wal", j * 1.3), Transform3D(Basis.IDENTITY, Vector3([-14.6, -8.6, -2.0, 4.6, 12.7][j], 5.30, -14.40)))
	# up to it along the west wall
	Sets.flight(z, Vector3(-18.13, 6.4, -14.6), v2(0, 1), 1.7, 6.4, 11.0, {"key": "basp", "nose": "brass", "open": true, "soffit": "wal", "line": "wal", "rail": "brass", "sides": [-1.0]})
	# the musicians' places and the two horns
	z.prop("xanadu_court_dulcimer", Vector3(3.2, 6.4, -17.4), 0.3)
	z.prop("xanadu_court_instrument_rack", Vector3(-8.7, 6.4, -18.5), 0.0, 1.0, {"lacquer": "wd.#43342b"})
	z.prop("xanadu_court_instrument_rack", Vector3(8.6, 6.4, -18.5), 0.0, 1.0, {"lacquer": "wd.#43342b"})
	k.put(Parts.rug(k, "rp.#43241f", 9.0, 2.2, "rp.#1c1411", "mu.oc"), Transform3D(Basis.IDENTITY, Vector3(-2.0, 6.402, -17.4)))
	for q: Array in [[-13.0, 0], [-11.2, 1], [-7.0, 0], [-2.6, 1], [-0.9, 0], [6.4, 1], [10.4, 0], [12.2, 1]]:
		k.put(Parts.cushion(k, SEATS[q[1]], 0.66, 0.66, 0.18), Transform3D(Basis(Vector3.UP, 0.2 * sin(float(q[0]))), Vector3(q[0], 6.42, -17.1)))
	for s: float in [-1.0, 1.0]:
		_horn(k, s)
		k.sb("wal", XC + s * 3.2 - 0.52, 6.40, -18.24, XC + s * 3.2 + 0.52, 6.46, -17.20, 0.012)      # and where he sits who blows it: his lips are just so high
		k.put(Parts.cushion(k, SEATS[1], 0.94, 0.94, 0.15), Transform3D(Basis.IDENTITY, Vector3(XC + s * 3.2, 6.46, -17.70)))
	z.omni(Vector3(-9.0, 9.0, -17.0), WARM, 0.8, 9.0, {"role": "eve", "by": 0.2, "gi": 1.2})
	z.omni(Vector3(5.0, 9.0, -17.0), WARM, 0.8, 9.0, {"role": "eve", "by": 0.2, "gi": 1.2})
	for x: float in [-7.0, 3.0]:
		k.put(Parts.bowl_lamp(k, 0.24, 1.4, "al.r", "bron.m"), Transform3D(Basis.IDENTITY, Vector3(x, 5.93, -17.0)))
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
	_back(k)
	k.put(Parts.cushion(k, SEATS[0], 1.1, 0.9, 0.24), Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 15.95)))
	for j in 8:
		var x: float = XC + [-6.6, -5.3, -4.0, -2.7, 2.7, 4.0, 5.3, 6.6][j]
		k.put(Parts.cushion(k, SEATS[[0, 2, 1, 0, 0, 1, 2, 0][j]], 0.8, 0.8, 0.22), Transform3D(Basis(Vector3.UP, 0.06 * (j - 3.5)), Vector3(x, 0.345, 16.0)))
		k.put(Parts.bolster(k, SEATS[1], 0.15, 0.9), Transform3D(Basis.IDENTITY, Vector3(x, 0.345, 16.62)))
	_table(z, 13.8, 1.15, Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 14.85)), 16)
	for x: float in [XC - 7.2, XC + 7.2]:
		z.prop("xanadu_court_lamp_tree", Vector3(x, 0.34, 17.6), 0.0)
		z.omni(Vector3(x, 2.3, 17.2), WARM, 1.5, 7.0, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.25})
	z.omni(Vector3(XC, 1.55, 14.9), WARM, 1.7, 7.5, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.25})
	z.thing({"id": "feast.sun", "p": Vector3(XC, 2.6, 18.4), "kind": "look", "reach": 5.0})


## what he leans on: the mountain a third time, no higher than a man who sits, so that it does not come before the sun
static func _back(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(XC, 0.34, 16.92)))
	var y := 0.0
	for q: Array in [[1.24, 0.50], [0.96, 0.66], [0.68, 0.82], [0.40, 0.98]]:
		var w: float = q[0]
		var y1: float = q[1]
		k.bx("lq.bk", -w, y, -0.05, w, y1, 0.05, 0.006, "b" if y > 0.0 else "")
		k.bx("gilt", -w - 0.003, y1 - 0.014, -0.053, w + 0.003, y1 - 0.009, 0.053, 0.0, "tb")
		k.bx("vt.#3f1c1a", -w + 0.08, maxf(y - 0.075, 0.16), 0.048, w - 0.08, y1 - 0.075, 0.105, 0.024, "nb" if y > 0.0 else "n")
		y = y1
	k.sol_box(-1.24, 0.0, -0.05, 1.24, 0.66, 0.10)
	k.put(Parts.bolster(k, "vt.#3f1c1a", 0.17, 2.0), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.29)))
	for s: float in [-1.0, 1.0]:      # and a snake of bronze at either end to put a hand on: it has two heads, and here one sees them both
		k.tube("bron.m", Cd.bend(PackedVector3Array([Vector3(s * 1.31, 0.0, -0.02), Vector3(s * 1.31, 0.46, -0.02), Vector3(s * 1.31, 0.46, 0.36), Vector3(s * 1.31, 0.30, 0.52), Vector3(s * 1.31, 0.34, 0.66)]), 0.09, 6), 0.026, 10, true)
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.24), Vector3(s * 1.31, 0.345, 0.70)))
		k.bx("bron.m", -0.040, -0.026, -0.05, 0.040, 0.030, 0.055, 0.016)
		k.bx("bron.m", -0.030, -0.020, 0.045, 0.030, 0.018, 0.105, 0.010)
		k.pop()
	k.pop()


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
	k.bx("kl.brown", -l * 0.5 + 0.04, 0.381, -w * 0.24, l * 0.5 - 0.04, 0.386, w * 0.24, 0.0, "b")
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
			for t: float in [-1.0, 1.0]:      # (nobody is asked to sit on polished stone)
				k.put(Parts.rug(k, ["kl.awayo", "kl.brown", "kl.sadu"][i % 3], 0.94, 6.1, "", "mu.#3a2a20"), Transform3D(Basis.IDENTITY, Vector3(x + t * 1.02, 0.004, zz)))
			for j in 6:
				for t: float in [-1.0, 1.0]:
					k.put(Parts.cushion(k, SEATS[(j + i) % 3], 0.68, 0.68, 0.18), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.1 + i)), Vector3(x + t * 0.98, 0.009, zz - 2.4 + 0.96 * j)))
			z.omni(Vector3(x, 1.35, zz), WARM, 0.8, 5.0, {"role": "eve", "by": 0.6, "gi": 1.2, "fog": 0.3})
			i += 1
	# the lesser guests, in the aisles
	for q: Array in [[-14.9, 0.6], [-14.9, 6.4], [-14.9, 12.6], [10.9, -3.4], [10.9, 3.2], [10.9, 13.0]]:
		var r := {"c": v2(q[0], q[1]), "y": 0.0}
		k.put(Parts.rug(k, "rp.#41231f", 3.2, 4.4, "rp.#1c1411", "mu.oc"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.004, q[1])))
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
		k.put(Parts.bowl_lamp(k, 0.30, 5.4, "al.o", "iron"), Transform3D(Basis(Vector3.UP, j * 0.9), Vector3(r["c"].x, 9.0, -14.0 + 9.4 * j)))
		z.omni(Vector3(r["c"].x, 3.95, -14.0 + 9.4 * j), WARM, 1.4, 9.0, {"role": "eve", "by": 0.55, "gi": 1.3, "fog": 0.6})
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
## The other side of a feast: a cellar on the ground floor. One row of fat piers, and on them low vaults that go wide and narrow and wide again, as the doors want it; green as high as they
## stand upright, and above that the yellow of a hundred years of steam. Sixteen small fires under sixteen lids, all along the wall that the hall is behind, and each has a glow of its own:
## the room has hardly any other light.
## Two hollows in the flags, from the stairs to the one door and from the other door to the hoist; they do not cross anywhere.
## (whoever has carried a tray through a red hall sees green spots on anything white, and pours beside the cup. On a green wall there are none)
const GREEN := "lw.#3a6863"
const SAFFRON := "lw.#b8aa88"
const VX := [-19.0, -13.6, -8.4, -4.9, 0.9, 4.4, 9.6, 15.0]      # the lines on which its piers stand: every door has the middle of a bay
const VZ := [20.4, 28.0, 32.0]
const FROM_ := 2.50                                                # where the vaults begin
const OVER := Vector2(1.30, 1.15)                                  # and how high they go up, each way
const PLAIN := {"floor": {"key": "brk.w"}, "bands": [[0.0, 0.16, "old.d", 0.02], [0.16, 1.46, "ta.#173f3d"], [1.46, 1.52, "ta.#0f2524", 0.012], [1.52, 99.0, GREEN]], "at": {
	"spine.east": {"orders": [[0.20, -0.06, "old.d"], [0.08, 0.04, "old.d"]], "rev": GREEN},
	"feast.hall": {"orders": [[0.24, -0.06, "old.d"], [0.12, 0.05, "old.d"]], "rev": "old.d"},
	"decree.hall": {"orders": [[0.22, -0.05, "old.d"]], "rev": GREEN}}}
const LID := Vector3(-9.0, 0.96, 20.87)      # the first of the sixteen
const APART := 0.95
static func _servery(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.servery")
	# the stair down to the larders leaves westward from (-2, 26); the hoist is by the south wall
	var hole := Sets.well(v2(-2.0, 26.0), v2(-1, 0), 1.8, 7.0, 12.0, 2.5, 0.8)
	var shaft := Cd.rect2(11.2, 25.2, 12.8, 26.8)
	Rooms.floor_(z, r, {"key": "brk.w", "wells": [hole, shaft]})
	Rooms.walls(z, r, PLAIN)
	Old.vaults(k, VX, VZ, FROM_, OVER, {"key": SAFFRON, "rib": "brk.w", "wide": 0.46, "n": 18})
	Rooms.shade_top(z, r["poly"], 5.45)
	_piers(z, k)
	Sets.flight(z, Vector3(-2.0, 0.0, 26.0), v2(-1, 0), 1.8, 0.8537, 1.4634, {"key": "old.h", "wall": "kit.w"})
	Sets.well_rail(z, hole, 0.0)
	_down(z, hole, shaft)
	Parts.trodden(k, [v2(-1.75, 26.05), v2(-0.75, 25.75), v2(-0.45, 24.95), v2(-1.6, 24.35), v2(-4.6, 24.15), v2(-7.9, 23.95), v2(-10.0, 22.95), v2(-10.85, 21.7), v2(-11.0, 20.2)], 0.86)
	Parts.trodden(k, [v2(7.0, 20.2), v2(7.05, 21.6), v2(7.5, 23.3), v2(8.7, 24.9), v2(9.9, 25.8), v2(10.95, 26.05)], 0.70)
	_hoist(z, k)
	_warm(z, k)
	_counters(z, k, r)
	Sets.shelves(z, r, 2, 3.6, 13.0, 2.12, ["plate", "jars", "loaves", "plate"], {"n": 4})
	Sets.shelves(z, r, 2, -15.4, -3.4, 2.12, ["plate", "loaves", "jars", "cloth"], {"n": 4})
	z.prop("xanadu_common_tea_copper", Vector3(-17.4, 0, 30.0), PI * 0.5)
	z.prop("xanadu_common_tea_copper", Vector3(-17.4, 0, 28.0), PI * 0.5)
	_gong(k)
	_bench(k, Vector3(-11.2, 0.0, 28.6))
	_bench(k, Vector3(7.0, 0.0, 27.8))
	k.put(House.book(k, "feastcount", 0.20, 0.29, Vector2(0.012, 0.020), ["page.l", "page.y"], "le.#4a2a1a"), Transform3D(Basis(Vector3.UP, 0.18), Vector3(6.92, 0.915, 27.86)))
	z.thing({"id": "feast.green", "p": Vector3(-5.6, 1.9, 20.45), "kind": "look", "reach": 3.2})
	z.prop("xanadu_common_robe_rack", Vector3(14.2, 0, 22.0), -PI * 0.5, 1.0, {"cloth": "wo.#6d6a58"})
	for x: float in [-11.0, -2.0, 7.0]:      # a hoop of copper with seven lamps in the middle of each wide vault
		k.put(Parts.hoop_lamp(k, 0.62, 7, 1.9), Transform3D(Basis(Vector3.UP, x), Vector3(x, 4.93, 24.2)))
		z.omni(Vector3(x, 2.72, 24.2), TALLOW, 1.9, 10.5, {"flick": 0.10, "fog": 0.4, "spec": 0.3, "gi": 1.1, "shadow": absf(x + 2.0) < 0.1})
	z.thing({"id": "feast.embers", "p": Vector3(-1.8, 1.0, 21.2), "kind": "look", "reach": 3.4})
	z.thing({"id": "feast.mirror", "p": Vector3(-12.62, 1.5, 20.5), "kind": "look", "reach": 2.6})
	z.thing({"id": "feast.tracks", "p": Vector3(-7.9, 0.1, 23.95), "kind": "look", "reach": 3.0})
	z.bounce(Vector3(XC, 2.4, 26.2), Vector3(35.0, 5.6, 12.6), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(XC, 2.5, 26.2), Vector3(34.2, 5.4, 11.8), {"box": true, "interior": true})
	z.thing({"id": "feast.gong", "p": Vector3(-14.4, 1.4, 20.7), "kind": "use"})
	z.thing({"id": "feast.count", "p": Vector3(7.0, 1.0, 27.8), "kind": "read"})


## what one sees down the stair and down the hoist while the larders below are not drawn: the steps going on into the dark
static func _down(z: Node3D, hole: PackedVector2Array, shaft: PackedVector2Array) -> void:
	var low: Cd = z.stand_in("kitchen")
	for q: PackedVector2Array in [hole, shaft]:
		var m := (q[0] + q[2]) * 0.5
		for e in 4:
			var a := q[e]
			var b := q[(e + 1) % 4]
			var n := m - (a + b) * 0.5
			var foot := -1.0
			low.quad("kit.w", Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(b.x, -0.005, b.y), Vector3(a.x, -0.005, a.y), Vector3(n.x, 0, n.y).normalized())
			low.quad("void", Vector3(a.x, -7.0, a.y), Vector3(b.x, -7.0, b.y), Vector3(b.x, foot, b.y), Vector3(a.x, foot, a.y), Vector3(n.x, 0, n.y).normalized())
		low.flat("void", q, -7.0)
	for j in 25:      # (the upper five are the servery's own)
		var y := -0.8537 - 0.1707 * (j + 1)
		var x := -3.4634 - 0.2927 * j
		if x - 0.30 < hole[2].x:
			break
		low.quad("old.d", Vector3(x, y, 26.9), Vector3(x, y, 25.1), Vector3(x, y + 0.1707, 25.1), Vector3(x, y + 0.1707, 26.9), Vector3(-1, 0, 0))
		low.quad("old.d", Vector3(x, y, 25.1), Vector3(x, y, 26.9), Vector3(x - 0.2927, y, 26.9), Vector3(x - 0.2927, y, 25.1), Vector3.UP)


## a pier: as thick as a man is long with his arms down; green as the walls are, a cap of stone; and a small lamp on the side from which one comes
static func _piers(z: Node3D, k: Cd) -> void:
	var ring := func(a: float) -> PackedVector2Array:
		var c := a * 0.30
		return PackedVector2Array([v2(-a + c, -a), v2(a - c, -a), v2(a, -a + c), v2(a, a - c), v2(a - c, a), v2(-a + c, a), v2(-a, a - c), v2(-a, -a + c)])
	for j in range(1, VX.size() - 1):
		var x: float = VX[j]
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 28.0)))
		k.prism("old.d", ring.call(0.50), 0.0, 0.17)
		k.prism("ta.#173f3d", ring.call(0.46), 0.17, 1.46)
		k.prism("ta.#0f2524", ring.call(0.472), 1.46, 1.52)
		k.prism(GREEN, ring.call(0.46), 1.52, 2.24)
		k.prism("old.h", ring.call(0.50), 2.24, 2.33, {"bot": true})
		k.prism("old.h", ring.call(0.56), 2.33, 2.52, {"bot": true})
		k.pop()
		k.sol_box(x - 0.47, 0.0, 27.53, x + 0.47, 2.5, 28.47)
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and j % 2 == 0:
				continue
			k.push(Transform3D(Basis(Vector3.UP, PI if s < 0.0 else 0.0), Vector3(x, 0.0, 28.0 + s * 0.462)))
			k.bx("old.h", -0.13, 1.56, 0.0, 0.13, 1.61, 0.22, 0.008, "n")
			k.put(Parts.stand_lamp(k, 0.26, "g.oil", "bron.d"), Transform3D(Basis.IDENTITY, Vector3(0, 1.61, 0.12)))
			k.put(Parts.soot(k, false, 0.55), Transform3D(Basis.IDENTITY, Vector3(0, 1.93, 0.012)))
			k.pop()
			z.omni(Vector3(x, 1.98, 28.0 + s * 0.66), TALLOW, 1.05 if s > 0.0 else 0.70, 6.2, {"flick": 0.14, "spec": 0.2, "gi": 1.0})
	# where they come down on the walls, three stones, each a little farther out
	for j in range(1, VX.size() - 1):
		var x: float = VX[j]
		for e in 3:
			var d := 0.10 + 0.085 * e
			var y := 2.20 + 0.10 * e
			k.bx("old.h", x - 0.25, y, 20.4, x + 0.25, y + 0.102, 20.4 + d, 0.010, "nt" if e < 2 else "n")
			k.bx("old.h", x - 0.25, y, 32.0 - d, x + 0.25, y + 0.102, 32.0, 0.010, "st" if e < 2 else "s")
	for s: float in [-19.0, 15.0]:
		for e in 3:
			var d := 0.10 + 0.085 * e
			var y := 2.20 + 0.10 * e
			k.bx("old.h", s if s < 0.0 else s - d, y, 27.75, s + d if s < 0.0 else s, y + 0.102, 28.25, 0.010, "wt" if s < 0.0 else "et")
	# two of the great trays lean where nobody will fall over them
	for q: Array in [[-13.6, 27.50, -0.20], [4.4, 27.50, -0.17], [4.62, 27.44, -0.22]]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + float(q[2])), Vector3(q[0], 0.455, q[1])))
		k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(0.38, 0.0), v2(0.405, 0.012), v2(0.445, 0.030), v2(0.452, 0.026), v2(0.408, 0.004), v2(0.385, -0.006), v2(0.0, -0.006)]), 40)
		k.pop()


const TALLOW := Color(1.0, 0.87, 0.68)
const COAL := Color(1.0, 0.46, 0.18)


## a path worn into the flags: through these points, w wide


## four posts, a wheel, a tray on its ropes
static func _hoist(z: Node3D, k: Cd) -> void:
	for q: Array in [[11.0, 25.0, 13.0, 25.2], [11.0, 26.8, 13.0, 27.0], [11.0, 25.2, 11.2, 26.8], [12.8, 25.2, 13.0, 26.8]]:
		k.bx("old.d", q[0], 0.0, q[1], q[2], 0.84, q[3], 0.0, "b")
	for q: Array in [[10.95, 24.95, 13.05, 25.24], [10.95, 26.76, 13.05, 27.05], [10.95, 25.24, 11.24, 26.76], [12.76, 25.24, 13.05, 26.76]]:
		k.bx("old.h", q[0], 0.84, q[1], q[2], 0.91, q[3], 0.012)
	k.sol_box(11.0, 0.0, 25.0, 13.0, 0.9, 27.0)
	for q: Array in [[11.1, 25.1], [12.9, 25.1], [11.1, 26.9], [12.9, 26.9]]:
		k.bx("beam", q[0] - 0.07, 0.91, q[1] - 0.07, q[0] + 0.07, 3.70, q[1] + 0.07, 0.008)
	k.bx("beam", 10.9, 3.56, 25.9, 13.1, 3.76, 26.1, 0.01)
	for z_: float in [25.1, 26.9]:
		k.bx("beam", 10.98, 3.55, z_ - 0.08, 13.02, 3.71, z_ + 0.08, 0.01)
	k.push(Transform3D(Basis.IDENTITY, Vector3(12.0, 3.02, 26.0)))
	k.put(k.wheel_part("beam", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3(0.42, 0.42, 0.6)), Vector3.ZERO))
	k.pop()
	k.bx("beam", 11.3, 0.92, 25.3, 12.7, 0.98, 26.7, 0.006)      # the tray, and what has come back on it
	for x: float in [11.36, 12.64]:
		k.tube("mu.oc", PackedVector3Array([Vector3(x, 0.98, 26.0), Vector3(12.0 + signf(x - 12.0) * 0.40, 3.02, 26.0)]), 0.016, 6)
	for q: Array in [[11.7, 25.75, 0.19, 9], [12.25, 26.25, 0.15, 14], [12.32, 25.70, 0.12, 5]]:
		k.put(Scullery.stack(k, q[2], q[3]), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.98, q[1])))


## the bench along the wall: under every lid a mouth with its embers. x -9.5 .. 5.7
static func _warm(z: Node3D, k: Cd) -> void:
	const W := 0.92
	var x0 := LID.x - APART * 0.5
	var x1 := x0 + APART * 16.0
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 20.41)))
	k.bx("burnt", x0, 0.0, 0.02, x1, 0.60, W - 0.46, 0.0, "tbnew")
	for j in 17:      # the piers between
		var x := x0 + APART * j
		var h := 0.19 if j > 0 and j < 16 else 0.16
		k.bx("old.d", x - (h if j < 16 else 0.30), 0.0, 0.0, x + (h if j > 0 else 0.30), 0.70, W - 0.04, 0.012, "nbt")
	for j in 16:
		var x := x0 + APART * (j + 0.5)
		var arch := PackedVector2Array()      # its front: a flat brick arch, blacker toward the mouth
		for i in 13:
			var a := PI * i / 12.0
			arch.append(v2(x + cos(a) * 0.285, 0.36 + sin(a) * 0.17))
		for i in 12:
			var p := arch[i]
			var q := arch[i + 1]
			k.quad("old.d", Vector3(q.x, q.y, W - 0.04), Vector3(p.x, p.y, W - 0.04), Vector3(p.x, 0.70, W - 0.04), Vector3(q.x, 0.70, W - 0.04), Vector3(0, 0, 1))
			k.quad("burnt", Vector3(p.x, p.y, W - 0.04), Vector3(q.x, q.y, W - 0.04), Vector3(q.x, q.y, 0.10), Vector3(p.x, p.y, 0.10), Vector3(-(p.x - x), -0.5, 0.0).normalized())
		k.quad("g.hearth", Vector3(x - 0.29, 0.0, W - 0.455), Vector3(x + 0.29, 0.0, W - 0.455), Vector3(x + 0.29, 0.55, W - 0.455), Vector3(x - 0.29, 0.55, W - 0.455), Vector3(0, 0, 1))      # (its back: hot at the foot)
		k.bx("old.d", x - 0.34, 0.0, W - 0.12, x + 0.34, 0.055, W + 0.03, 0.008, "b")      # the sill
		var rng := RandomNumberGenerator.new()
		rng.seed = 5100 + j
		k.bx("ash", x - 0.285, 0.0, W - 0.20, x + 0.285, 0.070, W - 0.10, 0.0, "bn")
		k.bx("g.dull", x - 0.285, 0.0, 0.12, x + 0.285, 0.085, W - 0.20, 0.0, "bn")
		for i in 19:
			var at := Vector3(x + rng.randf_range(-0.22, 0.22), 0.085 + 0.045 * rng.randf(), W - 0.17 - 0.40 * rng.randf())
			k.ball(["g.coal", "g.coal", "burnt", "g.dull"][i % 4], at, rng.randf_range(0.026, 0.046), 7, 0.72)
	k.bx("old.h", x0 - 0.33, 0.70, 0.0, x1 + 0.33, 0.80, W + 0.05, 0.018, "bn")
	for j in 16:      # the lids: hammered copper, a flat crown, a ring to lift it by; no two have the same dent
		k.put(_lid(k), Transform3D(Basis(Vector3.UP, 0.7 * sin(j * 5.1)), Vector3(x0 + APART * (j + 0.5), 0.80, 0.47)))
	k.pop()
	k.sol_box(x0 - 0.3, 0.0, 20.4, x1 + 0.3, 1.0, 20.41 + W)
	for j in 16:      # each its own glow on the floor before it: some have just been fed and some are nearly out
		var x := x0 + APART * (j + 0.5)
		var e: float = [1.0, 0.55, 1.25, 0.8, 0.3, 1.1, 0.9, 1.35, 0.5, 1.0, 0.7, 1.2, 0.25, 0.95, 1.15, 0.6][j]
		z.spot(Vector3(x, 0.30, 20.41 + W - 0.16), Vector3(x + 0.10 * sin(j * 2.1), 0.02, 20.41 + W + 1.15), COAL, 3.4 * e, 3.6, 46.0, {"gi": 1.6, "spec": 0.12, "fog": 0.8, "flick": 0.20, "edge": 1.0, "name": "Mouth%d" % j})
	# over the bench a rail, and on it whatever one wants when both hands are full
	k.tube("iron", PackedVector3Array([Vector3(x0 - 0.1, 1.94, 20.52), Vector3(x1 + 0.1, 1.94, 20.52)]), 0.012, 8, true)
	for j in 9:
		var x := lerpf(x0, x1, j / 8.0)
		k.tube("iron", PackedVector3Array([Vector3(x, 1.94, 20.52), Vector3(x, 1.99, 20.47), Vector3(x, 1.99, 20.40)]), 0.008, 6)
	for j in 31:
		if j % 7 == 5 or j % 11 == 8:      # (and some are in use)
			continue
		var x := x0 + 0.28 + 0.483 * j
		k.put(Kitchen._tool(k, [0, 1, 0, 3, 2, 4, 0, 1][(j * 3) % 8]), Transform3D(Basis(Vector3.UP, 0.25 * sin(j * 2.7)) * Basis(Vector3.BACK, 0.03 * sin(j * 4.1)), Vector3(x, 1.930, 20.535)))
	for j in 16:      # and what the fires have written on the wall
		k.put(Parts.soot(k, false, 0.75), Transform3D(Basis.IDENTITY.scaled(Vector3(0.62, 1.0, 1.0)), Vector3(x0 + APART * (j + 0.5), 1.06, 20.414)))
	for j: int in [2, 7, 12]:
		Garden.steam(z, Vector3(x0 + APART * (j + 0.5), 1.1, 20.9), 0.35, {"n": 9, "size": 0.7, "up": 0.30, "a": 0.055, "life": 4.0, "far": 22.0})
	# a strip of bronze by the way in, rubbed bright at the height of a face. There is none by the other door
	k.push(Cd.wall_frame(v2(-19.0, 20.4), v2(15.0, 20.4), v2(0, 26), 0.0))
	k.bx("old.d", 6.12, 0.92, 0.0, 6.64, 2.08, 0.035, 0.008, "n")
	k.bx("bron.m", 6.16, 0.96, 0.02, 6.60, 2.04, 0.045, 0.004, "n")
	k.pop()


## a disc of bronze between two hooks by the way in, and what it is struck with
static func _gong(k: Cd) -> void:
	k.push(Cd.wall_frame(v2(-19.0, 20.4), v2(15.0, 20.4), v2(0, 26), 0.0))
	k.push(Transform3D(Basis.IDENTITY, Vector3(4.6, 1.44, 0.17)))
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(s * 0.25, 0.60, -0.17), Vector3(s * 0.25, 0.60, 0.02), Vector3(s * 0.25, 0.575, 0.04), Vector3(s * 0.25, 0.56, 0.02)]), 0.010, 7, true)
		k.lathe_z("iron", Vector3(s * 0.25, 0.60, -0.17), 0.034, 0.010, 10)
		k.tube("rope", PackedVector3Array([Vector3(s * 0.25, 0.575, 0.03), Vector3(s * 0.215, 0.30, 0.01)]), 0.007, 6)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (its face to the room)
	k.lathe("bron", PackedVector2Array([v2(0.365, -0.055), v2(0.375, -0.050), v2(0.380, 0.0), v2(0.366, 0.012), v2(0.34, 0.016), v2(0.24, 0.022), v2(0.150, 0.024)]), 44)
	k.lathe("bron.m", PackedVector2Array([v2(0.150, 0.024), v2(0.112, 0.030), v2(0.095, 0.046), v2(0.060, 0.058), v2(0.0, 0.062)]), 32)
	k.pop()
	k.tube("wal", PackedVector3Array([Vector3(0.56, 0.22, -0.13), Vector3(0.565, -0.16, -0.12)]), [0.013, 0.010], 8, true)
	k.ball("mu.#83745c", Vector3(0.565, -0.19, -0.12), 0.042, 12, 1.25)
	k.tube("iron", PackedVector3Array([Vector3(0.56, 0.20, -0.17), Vector3(0.56, 0.20, -0.10), Vector3(0.56, 0.225, -0.09)]), 0.006, 6, true)
	k.pop()
	k.pop()


static func _lid(k: Cd) -> String:
	var nm := "feastlid"
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.lathe("copp.k", PackedVector2Array([v2(0.365, 0.0), v2(0.372, 0.004), v2(0.360, 0.030), v2(0.345, 0.034), v2(0.345, 0.105), v2(0.356, 0.110), v2(0.352, 0.122), v2(0.330, 0.150), v2(0.262, 0.196), v2(0.168, 0.216), v2(0.050, 0.222), v2(0.0, 0.223)]), 34)
		p.lathe("iron", PackedVector2Array([v2(0.026, 0.221), v2(0.026, 0.236), v2(0.0, 0.240)]), 10)
		var ring := PackedVector3Array()
		for i in 21:
			var a := TAU * i / 20.0
			ring.append(Vector3(cos(a) * 0.052, 0.240 + 0.022 * absf(sin(a)), sin(a) * 0.052))
		p.tube("iron", ring, 0.0065, 6)
		for s: float in [-1.0, 1.0]:      # and of the pan under it the two ears
			p.tube("iron", PackedVector3Array([Vector3(s * 0.350, 0.070, -0.07), Vector3(s * 0.425, 0.075, -0.05), Vector3(s * 0.425, 0.075, 0.05), Vector3(s * 0.350, 0.070, 0.07)]), 0.008, 6, true)
	return nm


static func _napkins(k: Cd) -> String:
	var nm := "feastnapkins"
	if not k.has_part(nm):
		var p := k.piece(nm, 30.0)
		for i in 14:      # the fold toward whoever takes one
			var d := 0.004 * sin(i * 2.7)
			p.sb("mu.#c9bfa6", -0.20 + d, 0.0125 * i, -0.15 - d, 0.20 + d, 0.0125 * i + 0.0118, 0.15 - d, 0.0055)
	return nm


## a table to work at, of two broad boards on trestles: 0.909 high
static func _bench(k: Cd, at: Vector3) -> void:
	var nm := "feastbench"
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		for e in 2:
			p.bx("oak", -0.95, 0.853, -0.36 + 0.362 * e, 0.95, 0.909, -0.004 + 0.362 * e, 0.007)
		for s: float in [-1.0, 1.0]:
			p.bx("oak.d", s * 0.66 - 0.045, 0.783, -0.33, s * 0.66 + 0.045, 0.853, 0.33, 0.006)
			for t: float in [-1.0, 1.0]:
				var foot := Vector3(s * 0.66, 0.0, t * 0.30)
				var head := Vector3(s * 0.66, 0.80, t * 0.17)
				p.tube("oak.d", PackedVector3Array([foot, head]), 0.036, 4, true)
			p.bx("oak.d", s * 0.66 - 0.018, 0.27, -0.25, s * 0.66 + 0.018, 0.33, 0.25, 0.004)
		p.bx("oak.d", -0.66, 0.285, -0.030, 0.66, 0.350, 0.030, 0.005)
	k.put(nm, Transform3D(Basis.IDENTITY, at))
	k.sol_box(at.x - 0.95, 0.0, at.z - 0.36, at.x + 0.95, 0.909, at.z + 0.36)


## one long table in the middle: what goes in lies on it in the order in which it goes in
## off the spit and onto the tin: two pieces to a dish
static func _joints(k: Cd, j: int) -> String:
	var nm := "joints_%d" % j
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		var r := 0.255
		p.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(r * 0.66, 0.0), v2(r * 0.74, 0.012), v2(r, 0.030), v2(r * 1.01, 0.034), v2(r * 0.98, 0.036), v2(r * 0.72, 0.020), v2(0.0, 0.014)]), 26)
		for i in 2:
			p.push(Transform3D(Basis(Vector3.UP, 0.30 * i - 0.12), Vector3(0.012 - 0.03 * i, 0.108, -0.088 + 0.186 * i)))
			Kitchen._roast(p, [[1, 2], [2, 0]][j % 2][i])
			p.pop()
		for i in 7:
			p.push(Transform3D(Basis(Vector3.UP, i * 0.9), Vector3(cos(i * 0.9) * r * 0.80, 0.030, sin(i * 0.9) * r * 0.80)))
			p.tube("food.leaf", PackedVector3Array([Vector3(-0.03, 0.0, 0.0), Vector3(0.0, 0.012, 0.004), Vector3(0.034, 0.002, 0.0)]), [0.004, 0.011, 0.002], 6, true)
			p.pop()
	return nm


static func _counters(z: Node3D, k: Cd, r: Dictionary) -> void:
	const TOP_ := 0.88
	for q: Array in [[-8.2, -3.1], [1.0, 5.6]]:
		k.bx("slab", q[0], TOP_ - 0.07, 22.72, q[1], TOP_, 23.52, 0.012)
		for i in 3:
			var x := lerpf(float(q[0]) + 0.45, float(q[1]) - 0.45, i * 0.5)
			k.bx("old.d", x - 0.16, 0.0, 22.80, x + 0.16, TOP_ - 0.068, 23.44, 0.02, "tb")
		k.sol_box(q[0], 0.0, 22.72, q[1], TOP_, 23.52)
	for i in 8:
		var x := -7.85 + 0.62 * i
		k.put(Parts.dish(k, "nuts", 0.24, "tin") if i % 4 == 3 else _joints(k, int(i / 4)) if i % 2 else Parts.dish(k, ["pilaf", "sweets", "pilaf", "bread"][int(i / 2)], 0.25, "tin"), Transform3D(Basis(Vector3.UP, i * 1.9), Vector3(x, TOP_, 23.12)))
	for i in 5:
		k.put(Scullery.stack(k, 0.13 + 0.012 * (i % 3), 16 - 2 * i), Transform3D(Basis.IDENTITY, Vector3(1.45 + 0.36 * i, TOP_, 23.0 + 0.16 * (i % 2))))
	for i in 3:
		k.put(_napkins(k), Transform3D(Basis(Vector3.UP, 0.05 * sin(i * 4.0)), Vector3(3.75 + 0.55 * i, TOP_, 23.12)))
