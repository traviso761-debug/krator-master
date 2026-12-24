extends RefCounted
## THE HALL OF THE TWO HORNS (2026-12-24): feasts of state. A ballroom as they build them on the high plain: plum walls, stepped columns in orange, magenta,
## lime and sky, mirrors in stepped frames, a ceiling that goes up in trays with a light hidden in each, and two gilt horns nine metres long that need two
## people each. Everyone looks well in it. East of it a balcony over the Chasm; south of it the servery, which has no gilt at all.
## Axes: the zone's own (41, 4.5, 130): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const XC := -2.0          # the hall's middle
const COLS := [-14.2, -7.4, -0.6, 6.2, 13.0]
const ROWS := [-10.5, 6.5]
const TOP := 12.4
const NEON := ["ta.or", "ta.mg", "ta.li", "ta.sy"]
const DAY := Color(1.0, 0.96, 0.88)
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


## orders that step back into the wall in the four colours
static func neon(w := 0.26, first := 0) -> Array:
	var out: Array = []
	for j in 4:
		out.append([w, 0.06, NEON[(j + first) % 4]])
		out.append([0.03, 0.012, "gilt"])
	return out


static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.hall")
	Rooms.floor_(z, r, {"key": "blk", "border": [[0.55, "mb.mg"], [0.06, "brass"], [0.45, "mb.or"], [0.06, "brass"]], "pic": ["fi.chak", 8.6, 8.6, "round"]})
	var glass := func(x: float, art: String) -> Dictionary:
		return {"x": x, "y": 0.75, "w": 2.3, "h": 5.4, "head": "step", "orders": neon(0.17, 1), "rev": "ta.pl", "fill": art, "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.3, 13.0, 0.6]}
	var rose := func(x: float, art: String) -> Dictionary:
		return {"x": x, "y": 9.5, "w": 2.3, "h": 2.3, "head": "circle", "n": 10, "orders": [[0.16, -0.05, "gilt"], [0.14, 0.06, "ta.or"], [0.05, 0.04, "gilt"]], "rev": "ta.mg", "fill": art, "fill_d": 0.36, "pic": true, "lamp": [DAY, 2.6, 12.0, 0.8]}
	var mirror := func(x: float) -> Dictionary:
		return {"x": x, "y": 0.75, "w": 2.6, "h": 5.4, "head": "step", "orders": neon(0.24, 0), "rev": "gilt", "fill": "mi", "fill_d": 0.33}
	# (east: the frame's x runs south; west: it runs north)
	var win := {1: [glass.call(0.0, "gl.flame"), glass.call(14.6, "gl.tree")]}
	for j in 5:
		(win[1] as Array).append(rose.call([-11.0, -4.0, 2.8, 9.6, 16.2][j], ["gl.warm", "gl.cool"][j % 2]))
	var more := {3: [mirror.call(-2.8), mirror.call(-9.6), mirror.call(-16.0)]}
	var st := {
		"bands": [[0.0, 0.42, "blk"], [0.42, 0.50, "gilt"], [0.50, 7.4, "ta.pl"], [7.4, 7.48, "gilt"], [7.48, 8.5, "sfret"], [8.5, 8.58, "gilt"], [8.58, 99.0, "ta.pl"]],
		"wall_h": TOP,
		"wall": [{"what": "blind", "w": 1.5, "h": 5.0, "y": 0.75, "head": "step", "gap": 0.7, "orders": neon(0.10, 2), "rev": "ta.pl", "fill": "ta.mg", "fill_d": 0.10}, {"what": "blind", "w": 1.5, "h": 5.0, "y": 0.75, "head": "step", "gap": 0.7, "orders": neon(0.10, 1), "rev": "ta.pl", "fill": "ta.or", "fill_d": 0.10}],
		"wall2": [{"what": "part", "w": 2.6, "h": 2.9, "y": 9.1, "gap": 0.8, "part": [Parts.chakana(k, 2.6, 2.9, [NEON[0], NEON[1], NEON[2], NEON[3]]), Parts.chakana(k, 2.6, 2.9, [NEON[2], NEON[3], NEON[0], NEON[1]])]}],
		"door": {"g": {"head": "step", "orders": neon(0.15, 0), "rev": "ta.or"}, "s": {"head": "trap", "orders": [[0.2, -0.03, "gilt"]], "rev": "ta.pl"}},
		"at": {"talar.east": {"head": "step", "orders": neon(0.20, 2), "rev": "ta.mg"}}}
	r["walls"] = Rooms.walls(z, r, st, {"win": win, "more": more, "keep": {2: [[0.0, 10.2, 0.0, 11.0]], 3: [[9.2, 11.6, 0.0, 9.0]]}})
	# ten columns in the four colours, and what they carry: stepped arches the length of the hall
	for x: float in ROWS:
		for j in COLS.size():
			k.put(k.column("andes", 9.4, 0.52, {"bands": [NEON[j % 4], NEON[(j + 1) % 4], NEON[(j + 2) % 4], NEON[(j + 3) % 4]], "key": "ta.or", "base": "blk", "bell": NEON[(j + 1) % 4], "cap": 1.3, "name": "feast%d" % (j % 4)}), Transform3D(Basis.IDENTITY, Vector3(x, 0, COLS[j])))
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
		var xs: Array = [-19.0]
		for j in COLS.size():
			xs.append(-float(COLS[COLS.size() - 1 - j]))
		xs.append(19.0)
		Sets.arcade(k, xs, 9.4, TOP + 0.02, {"t": 0.9, "head": "step", "key": "ta.mg", "rev": "ta.or", "edge": "gilt", "gap": 2.3})
		for s: float in [-1.0, 1.0]:      # a round of gilt over each column
			for j in COLS.size():
				k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(-float(COLS[j]), 11.25, s * 0.45)))
				k.lathe_z("gilt", Vector3(0, 0, 0.02), 0.56, 0.05, 32)
				k.lathe_z(str(NEON[j % 4]), Vector3(0, 0, 0.045), 0.44, 0.03, 32)
				k.put(k.wheel_part("gilt", 8, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(0.36, 0.36, 0.36)), Vector3(0, 0, 0.07)))
				k.pop()
		k.pop()
	# the sun through two of the rounds, early
	for q: Array in [[-4.0, "gl_rose_cool"], [2.8, "gl_rose_warm"]]:
		var fr := Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), Vector3(15.36, 10.65, q[0]))
		z.glass_sun("Rose%d" % roundi(q[0]), fr, 2.3, 2.3, q[1], 60.0, Vector3(-19, 0, -19), Vector3(15, 12.4, 19), {"round": true, "back": 1.2, "back_r": 12.0, "floor": 0.0})
	z.thing({"id": "feast.columns", "p": Vector3(6.5, 1.6, -0.6), "kind": "look"})
	z.thing({"id": "feast.mirror", "p": Vector3(-18.6, 1.8, 9.6), "kind": "look"})
	z.thing({"id": "feast.floor", "p": Vector3(-2.0, 0.3, 0.0), "kind": "look"})


## trays of plaster going up, each with its light behind its lip; the aisles' ceilings between them and the walls
static func _ceiling(z: Node3D) -> void:
	var k: Cd = z.k
	for q: Array in [[-19.0, -10.95], [6.95, 15.0]]:
		var a := Cd.rect2(q[0], -19.0, q[1], 19.0)
		var r := {"poly": a, "y": 0.0, "h": TOP, "c": v2((q[0] + q[1]) * 0.5, 0.0)}
		Rooms.ceiling(z, r, a, TOP, {"k": "coffer", "keys": ["ta.pl", "gilt", "ta.mg", "gilt"], "cell": 2.0, "deep": 0.46})
	var p := Cd.rect2(ROWS[0] + 0.45, -19.0, ROWS[1] - 0.45, 19.0)
	var y := TOP
	for j in 5:
		var w := 0.95
		var q := Cd.inset(p, w)
		k.band(str(NEON[j]) if j < 4 else "ta.vi", p, q, y, false)
		# the lip that hides the lamp, and the lit riser behind it
		k.sweep("gilt", q, PackedVector2Array([v2(-0.05, 0.0), v2(-0.05, -0.05), v2(0.04, -0.05), v2(0.04, 0.09), v2(0.0, 0.09)]), y, {"closed": true})
		k.sweep("g.cove", q, PackedVector2Array([v2(-0.22, 0.0), v2(-0.22, 0.34)]), y, {"closed": true})
		k.band("ta.wh", Cd.inset(q, -0.22), q, y, true)
		p = Cd.inset(q, -0.22)
		y += 0.34
	k.flat("mi.h", p, y, false)
	var b := Rect2(p[0], Vector2.ZERO).expand(p[2])
	for j in 9:
		var t := b.position.y + b.size.y * j / 8.0
		k.bx("gilt", b.position.x, y - 0.06, t - 0.05, b.end.x, y + 0.01, t + 0.05, 0.0, "tew")
	for j in 4:
		var t := b.position.x + b.size.x * j / 3.0
		k.bx("gilt", t - 0.05, y - 0.062, b.position.y, t + 0.05, y + 0.01, b.end.y, 0.0, "tns")
	Rooms.shade_top(z, Cd.rect2(-19.0, -19.0, 15.0, 19.0), y + 0.6)
	for zz: float in [-11.5, 0.0, 11.5]:
		z.area(Vector3(XC, y - 0.1, zz), Vector3(0, -1, 0), 8.0, 9.0, Color(1.0, 0.70, 0.46), 0.75, 17.0, {"role": "eve", "by": 0.4, "gi": 1.4, "fog": 0.4, "spec": 0.4})
	var r2 := {"poly": Cd.rect2(-19, -19, 15, 19), "y": 0.0, "h": TOP, "c": v2(XC, 0.0)}
	for zz: float in [-5.4, 7.4]:
		Sets.hung(z, r2, "wheel", 0.0, zz, 13.9, 5.6, 3.4, 16.0, {"r": 2.5, "n": 40, "shadow": true})
	var col := [Color(1.0, 0.50, 0.16), Color(1.0, 0.20, 0.52), Color(0.72, 1.0, 0.24), Color(0.36, 0.76, 1.0)]
	var glow := ["g.amber", "g.rose", "g.lime", "g.sky"]
	for j in 5:
		for s in 2:
			var i := (j + s * 2) % 4
			Sets.hung(z, r2, "star", [-12.7, 12.7][s], [-11.0, -4.0, 2.8, 9.6, 16.0][j], TOP, 4.4 + 0.9 * (j % 2), 1.0, 7.5, {"r": 0.44, "glow": glow[i], "col": col[i]})


static func _gallery(z: Node3D) -> void:
	var k: Cd = z.k
	# the floor of it, carried by the first two columns and by brackets from the wall
	var g := Cd.rect2(-19.0, -19.0, 15.0, -14.6)
	k.flat("cedar", g, 6.4)
	k.sol_floor(g, 6.4, 0.45)
	k.bx("ta.or", -19.0, 5.95, -14.62, 15.0, 6.42, -14.40, 0.0, "n")
	k.bx("gilt", -19.0, 6.42, -14.66, 15.0, 6.47, -14.36, 0.0)
	k.bx("gilt", -19.0, 5.90, -14.64, 15.0, 5.95, -14.38, 0.0)
	Rooms.ceiling(z, {"poly": g, "y": 0.0, "h": 5.95, "c": v2(XC, -16.8)}, g, 5.95, {"k": "mirror", "key": "mi.h", "cell": 1.1})
	k.parapet("ta.pl", "ja.g", PackedVector3Array([Vector3(-17.2, 6.4, -14.75), Vector3(14.9, 6.4, -14.75)]), 1.05, {"gold": "gilt"})
	# up to it along the west wall
	Sets.flight(z, Vector3(-18.13, 6.4, -14.6), v2(0, 1), 1.7, 6.4, 11.0, {"key": "mb.mg", "nose": "gilt", "open": true, "soffit": "ta.or", "line": "gilt", "rail": "gilt", "sides": [-1.0]})
	# the musicians' places and the two horns
	z.prop("xanadu_court_musicians_dais", Vector3(-2.0, 6.4, -17.0), 0.0)
	z.prop("xanadu_court_dulcimer", Vector3(3.2, 6.4, -16.6), 0.3)
	z.prop("xanadu_court_instrument_rack", Vector3(-8.0, 6.4, -18.5), 0.0)
	z.prop("xanadu_court_instrument_rack", Vector3(8.6, 6.4, -18.5), 0.0)
	for q: Array in [[-13.0, "cr"], [-11.0, "go"], [10.0, "tq"], [12.0, "vi"]]:
		k.put(Parts.cushion(k, "vt." + str(q[1]), 0.7, 0.7, 0.2), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 6.4, -16.4)))
	for s: float in [-1.0, 1.0]:
		_horn(k, s)
	z.omni(Vector3(-9.0, 9.0, -17.0), Color(1.0, 0.76, 0.48), 1.2, 9.0, {"role": "eve", "by": 0.6, "gi": 1.2})
	z.omni(Vector3(5.0, 9.0, -17.0), Color(1.0, 0.76, 0.48), 1.2, 9.0, {"role": "eve", "by": 0.6, "gi": 1.2})
	z.omni(Vector3(-7.0, 4.6, -17.0), Color(1.0, 0.70, 0.42), 0.9, 7.0, {"gi": 1.2})
	z.omni(Vector3(3.0, 4.6, -17.0), Color(1.0, 0.70, 0.42), 0.9, 7.0, {"gi": 1.2})
	z.thing({"id": "feast.horns", "p": Vector3(-2.0, 6.0, -12.6), "kind": "look", "reach": 9.0})


## a horn: from the player's mouth along the gallery's floor, over the parapet, out over the hall and round upon itself
static func _horn(k: Cd, s: float) -> void:
	var pts := PackedVector3Array()
	var rad: Array = []
	var n := 64
	for j in n + 1:
		var t := float(j) / n
		var p := Vector3.ZERO
		if t < 0.34:      # over the gallery, rising to clear the parapet
			var u := t / 0.34
			p = Vector3(XC + s * lerpf(4.6, 5.4, u), 7.25 + 0.75 * u * u, lerpf(-17.6, -14.2, u))
		else:              # a coil in the air
			var u := (t - 0.34) / 0.66
			var a := u * TAU * 1.06
			var R := lerpf(1.75, 1.05, u)
			var c := Vector3(XC + s * 5.4, 8.0 + 1.75, -14.2)
			p = c + Vector3(s * 1.7 * u, -cos(a) * R, sin(a) * R * 1.05 + 1.3 * u)
		pts.append(p)
		rad.append(lerpf(0.035, 0.30, pow(t, 1.25)) if t < 0.92 else lerpf(0.262, 0.82, pow((t - 0.92) / 0.08, 1.8)))
	k.tube("gilt", pts, rad, 28, false)
	for j in 8:      # collars of silver and turquoise where its lengths fit together
		var i := 6 + j * 7
		var d := (pts[i + 1] - pts[i - 1]).normalized()
		var q := PackedVector3Array([pts[i] - d * 0.07, pts[i] - d * 0.03, pts[i] + d * 0.03, pts[i] + d * 0.07])
		var R: float = rad[i]
		k.tube("gz.tq" if j % 2 == 0 else "silv", q, [R + 0.012, R + 0.035, R + 0.035, R + 0.012], 24, true)
	# its inside, and the lip
	var e := pts[-1]
	var d2 := (pts[-1] - pts[-2]).normalized()
	var rows: Array = []
	for j in 7:
		var row := PackedVector3Array()
		var dd := (pts[n - 6 + mini(j + 1, 6)] - pts[n - 6 + maxi(j - 1, 0)]).normalized()
		var X := dd.cross(Vector3.UP).normalized()
		var Y := X.cross(dd).normalized()
		for q in 29:
			var a := TAU * q / 28.0
			row.append(pts[n - 6 + j] + (X * cos(a) + Y * sin(a)) * (float(rad[n - 6 + j]) - 0.015))
		rows.append(row)
	k.sheet("lq.cr", rows, false, -1.0, true)
	var X2 := d2.cross(Vector3.UP).normalized()
	var Y2 := X2.cross(d2).normalized()
	var lip := PackedVector3Array()
	for q in 41:
		var a := TAU * q / 40.0
		lip.append(e + (X2 * cos(a) + Y2 * sin(a)) * float(rad[-1]))
	k.tube("gilt", lip, 0.04, 8)
	# two chains to the arcade's head, a trestle on the gallery
	for i: int in [30, 52]:
		var p := pts[i]
		k.tube("brass", PackedVector3Array([p, Vector3(p.x + s * 0.4, TOP + 0.3, p.z)]), 0.012, 6)
	for x: float in [-0.28, 0.28]:
		k.tube("lq.cr", PackedVector3Array([Vector3(pts[9].x + x, 6.4, pts[9].z), Vector3(pts[9].x - x * 0.2, pts[9].y + 0.02, pts[9].z)]), 0.03, 8)


## the high table before its sun
static func _high(z: Node3D) -> void:
	var k: Cd = z.k
	k.sb("mb.mg", XC - 8.2, 0.0, 12.9, XC + 8.2, 0.17, 19.0, 0.02)
	k.sb("blk", XC - 7.8, 0.17, 13.3, XC + 7.8, 0.34, 19.0, 0.02)
	k.bx("gilt", XC - 8.21, 0.13, 12.88, XC + 8.21, 0.172, 12.92, 0.0)
	k.bx("gilt", XC - 7.81, 0.30, 13.28, XC + 7.81, 0.342, 13.32, 0.0)
	# the sun: the stepped cross in a ring of forty-eight rays
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(XC, 5.55, 19.0)))
	var disc := Cd.moved(Cd.outline("circle", 5.6, 5.6, 14), v2(0, -2.8))
	k.plate(z.mats.call("pic", "fi.chak", 5.6, 5.6, {"metres": false}), disc, 0.22, {"pic": true})
	k.mould("gilt", disc, Cd.prof_rope(0.20, 0.30), true)
	k.lathe_z("mi", Vector3(0, 0, 0.0), 3.35, 0.16, 64)
	for j in 48:
		var a := TAU * j / 48.0
		var L := 4.75 if j % 2 == 0 else 4.0
		var d := v2(sin(a), cos(a))
		var n := v2(d.y, -d.x)
		var w := 0.17
		var p0 := d * 3.2 - n * w
		var p1 := d * 3.2 + n * w
		var m0 := d * 3.2
		var t := d * L
		var key: String = "gilt" if j % 2 == 0 else NEON[(j / 2) % 4]
		k.face(key, PackedVector3Array([Vector3(p0.x, p0.y, 0.0), Vector3(m0.x, m0.y, 0.14), Vector3(t.x, t.y, 0.02)]), Vector3(-n.x, -n.y, 1.0).normalized())
		k.face(key, PackedVector3Array([Vector3(p1.x, p1.y, 0.0), Vector3(t.x, t.y, 0.02), Vector3(m0.x, m0.y, 0.14)]), Vector3(n.x, n.y, 1.0).normalized())
	k.pop()
	z.area(Vector3(XC, 5.55, 16.2), Vector3(0, 0, 1), 5.0, 5.0, Color(1.0, 0.74, 0.44), 1.1, 8.0, {"role": "eve", "by": 0.7, "gi": 1.0, "spec": 0.2, "nogi": true})
	# the Sultan's place, which is four people's, and six more
	z.prop("xanadu_court_great_divan", Vector3(XC, 0.34, 17.4), PI)
	k.put(Parts.cushion(k, "vt.cr", 1.1, 0.9, 0.24), Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 15.95)))
	for j in 8:
		var x: float = XC + [-6.6, -5.3, -4.0, -2.7, 2.7, 4.0, 5.3, 6.6][j]
		k.put(Parts.cushion(k, ["da.go", "vt.vi", "da.or", "vt.mg"][j % 4], 0.8, 0.8, 0.22), Transform3D(Basis(Vector3.UP, 0.06 * (j - 3.5)), Vector3(x, 0.345, 16.0)))
		k.put(Parts.bolster(k, "da.cr", 0.15, 0.9), Transform3D(Basis.IDENTITY, Vector3(x, 0.345, 16.62)))
	_table(z, 13.8, 1.15, Transform3D(Basis.IDENTITY, Vector3(XC, 0.34, 14.85)), "da.cr", 16)
	for x: float in [XC - 7.2, XC + 7.2]:
		z.prop("xanadu_court_lamp_tree", Vector3(x, 0.34, 17.6), 0.0)
		z.omni(Vector3(x, 2.3, 17.2), Color(1.0, 0.72, 0.42), 1.4, 7.0, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.6})
	z.omni(Vector3(XC, 1.55, 14.9), Color(1.0, 0.70, 0.40), 1.6, 7.5, {"shadow": false, "gi": 1.2, "role": "eve", "by": 0.5})
	z.thing({"id": "feast.sun", "p": Vector3(XC, 2.6, 18.4), "kind": "look", "reach": 5.0})


## a low table l long along x in its own frame, laid: a cloth, dishes in turn, ewers, a cup to each place, lamps
static func _table(z: Node3D, l: float, w: float, at: Transform3D, cloth: String, seats: int) -> void:
	var k: Cd = z.k
	k.push(at)
	k.bx("lq.nv", -l * 0.5, 0.31, -w * 0.5, l * 0.5, 0.38, w * 0.5, 0.01)
	k.bx("gilt", -l * 0.5 - 0.004, 0.335, -w * 0.5 - 0.004, l * 0.5 + 0.004, 0.350, w * 0.5 + 0.004, 0.0, "tb")
	var m := maxi(2, roundi(l / 1.9))
	for j in m + 1:
		var x := -l * 0.5 + 0.25 + (l - 0.5) * j / m
		for q in 3:
			k.bx(str(NEON[(j + q) % 4]), x - 0.22 + 0.06 * q, 0.31 - 0.10 * (q + 1), -w * 0.5 + 0.10 + 0.05 * q, x + 0.22 - 0.06 * q, 0.31 - 0.10 * q, w * 0.5 - 0.10 - 0.05 * q, 0.0, "t")
	k.bx(cloth, -l * 0.5 + 0.06, 0.381, -w * 0.26, l * 0.5 - 0.06, 0.387, w * 0.26, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("gilt.2", -l * 0.5 + 0.06, 0.382, s * w * 0.26 - 0.02, l * 0.5 - 0.06, 0.389, s * w * 0.26 + 0.02, 0.0, "b")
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
			t.put(Parts.stand_lamp(t, 0.30, "g.oil", "gilt"), Transform3D(Basis.IDENTITY, Vector3(x, 0.388, 0.0)))
		elif j % 4 == 1 and j % 8 == 5:
			t.put(Parts.ewer(t, 0.36, "gilt"), Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(x, 0.388, 0.06)))
			t.put(Parts.cup(t, "gilt"), Transform3D(Basis.IDENTITY, Vector3(x + 0.15, 0.388, -0.05)))
		else:
			t.put(Parts.dish(t, what[(j * 3 + roundi(at.origin.x + at.origin.z)) % 8], 0.21 + 0.03 * (j % 3), ["gz.wh", "gz.tq", "gilt", "gz.nv"][j % 4]), Transform3D(Basis(Vector3.UP, j * 0.9), Vector3(x, 0.388, 0.03 * (j % 3 - 1))))
	for j in seats:
		for s: float in [-1.0, 1.0]:
			var x := -l * 0.5 + l * (j + 0.5) / seats
			t.put(Parts.cup(t, "gilt" if (j + int(s)) % 2 == 0 else "silv"), Transform3D(Basis.IDENTITY, Vector3(x + 0.10, 0.381, s * w * 0.36)))
			t.put(Parts.cup(t, "gz.wh", 0.05), Transform3D(Basis.IDENTITY.scaled(Vector3(1.5, 1.0, 1.5)), Vector3(x - 0.08, 0.381, s * w * 0.36)))
	t.pop()


static func _tables(z: Node3D) -> void:
	var k: Cd = z.k
	var i := 0
	for s: float in [-1.0, 1.0]:
		for zz: float in [-7.6, -0.9, 5.8]:
			var x := XC + s * 6.0
			_table(z, 5.7, 1.0, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, zz)), ["da.or", "da.mg", "da.li", "da.sy"][i % 4], 6)
			for j in 6:
				for t: float in [-1.0, 1.0]:
					var p := Vector3(x + t * 0.98, 0.005, zz - 2.4 + 0.96 * j)
					k.put(Parts.cushion(k, ["vt.mg", "da.or", "vt.tq", "da.li", "vt.vi", "da.sy"][(j + i + (1 if t > 0 else 0)) % 6], 0.68, 0.68, 0.18), Transform3D(Basis(Vector3.UP, 0.12 * sin(j * 2.1 + i)), p))
			i += 1
	# the lesser guests, in the aisles
	for q: Array in [[-14.9, 0.6], [-14.9, 6.4], [-14.9, 12.6], [10.9, -3.4], [10.9, 3.2], [10.9, 13.0]]:
		var r := {"c": v2(q[0], q[1]), "y": 0.0}
		Sets.carpet(z, r, "rg.andes", 3.2, 4.4, 0.0, 0.0, 0.0, "rp.nv")
		Sets.tray(z, r, 0.0, 0.0, ["pilaf", "fruit", "bread", "sweets"], {"r": 0.72, "h": 0.42, "key": "gilt", "cups": 6})
		Sets.round_seats(z, r, 0.0, 0.0, 1.28, 6, ["da.or", "vt.mg", "da.li", "vt.bl"], 0.2)
	z.prop("xanadu_court_sorbet_table", Vector3(12.9, 0, -11.4), -PI * 0.5)


static func _balcony(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.balcony")
	Rooms.floor_(z, r, {"key": "zell", "border": [[0.3, "blk"], [0.05, "brass"]]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.3, "blk"], [0.3, 1.4, "geom"], [1.4, 1.48, "gilt"], [1.48, 99.0, "ta.or"]], "door": {"g": {"head": "step", "orders": neon(0.15, 0), "rev": "ta.or"}},
		"wall": [{"what": "hang", "key": "tp.damsel", "w": 2.7, "h": 1.8, "y": 2.3, "gap": 1.2}]}, {"only": [0, 2, 3], "h": 9.0})
	open_side(k)
	Rooms.ceiling(z, r, r["poly"], 9.0, {"k": "beams", "beam": "lq.mg", "bracket": "lq.or", "gap": 1.2, "board": "gceil"})
	for j in 4:
		Sets.hung(z, r, "star", 0.0, -14.0 + 9.4 * j, 9.0, 4.6, 1.2, 8.0, {"r": 0.36, "glow": ["g.amber", "g.rose", "g.lime", "g.sky"][j], "col": [Color(1.0, 0.50, 0.16), Color(1.0, 0.24, 0.52), Color(0.72, 1.0, 0.30), Color(0.40, 0.78, 1.0)][j]})
	for j in 5:
		z.prop("xanadu_common_bench", Vector3(17.1, 0, [-14.6, -4.4, 0.4, 4.4, 13.6][j]), PI * 0.5, 1.0, {"cr": ["or", "mg", "li", "sy", "vi"][j]})
	for j in 9:
		Sets.pot(z, r, ["trumpet", "firelily", "ember", "bloom", "coral", "paddle", "trumpetflower", "spike", "fireweed"][j], 1.35, -16.4 + 4.15 * j, 0.6, "gz." + ["or", "mg", "li", "sy"][j % 4], "gilt", 0.9)
	z.area(Vector3(20.4, 3.0, 0.0), Vector3(-1, -0.12, 0), 37.0, 4.4, DAY, 0.55, 14.0, {"role": "day", "gi": 1.5, "fog": 0.2, "spec": 0.3})
	z.probe(Vector3(18.7, 4.4, 0.0), Vector3(4.8, 9.4, 38.4), {"box": true})
	z.thing({"id": "feast.chasm", "p": Vector3(20.6, 1.2, 0.2), "kind": "look", "reach": 3.0})


## its open side: nine stepped arches on columns of four colours (cd_z_shells.gd draws this again for those who look from the other side of the chasm)
static func open_side(k: Cd) -> void:
	var xs: Array = []
	for j in 10:
		xs.append(-19.0 + 0.25 + 37.5 * j / 9.0)
	for j in 10:
		k.put(k.column("andes", 5.0, 0.24, {"bands": [NEON[j % 4], NEON[(j + 1) % 4], NEON[(j + 2) % 4]], "key": "ta.or", "base": "blk", "bell": NEON[(j + 2) % 4], "cap": 0.56, "name": "bal%d" % (j % 4)}), Transform3D(Basis.IDENTITY, Vector3(20.6, 0, -float(xs[j]))))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(20.6, 0, 0)))
	Sets.arcade(k, xs, 5.0, 9.05, {"t": 0.5, "head": "step", "key": "ta.wh", "rev": "ta.mg", "edge": "gilt", "gap": 1.1})
	k.pop()
	for j in 9:
		k.parapet("ta.pl", "ja.g", PackedVector3Array([Vector3(20.6, 0, -float(xs[j]) - 0.34), Vector3(20.6, 0, -float(xs[j + 1]) + 0.34)]), 1.0, {"gold": "gilt"})


# ------------------------------------------------------------------ the servery
const PLAIN := {"floor": {"key": "terr"}, "bands": [[0.0, 0.12, "pt.sl"], [0.12, 1.9, "gz.wh"], [1.9, 1.98, "gz.bl"], [1.98, 99.0, "pt.wh"]]}
static func _servery(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "feast.servery")
	# the stair down to the larders leaves westward from (-2, 26); the hoist is by the south wall
	var hole := Sets.well(v2(-2.0, 26.0), v2(-1, 0), 1.8, 7.0, 12.0, 2.5, 0.8)
	var shaft := Cd.rect2(11.2, 25.2, 12.8, 26.8)
	Rooms.floor_(z, r, {"key": "terr", "wells": [hole, shaft]})
	Rooms.walls(z, r, PLAIN)
	Rooms.ceiling(z, r, r["poly"], 5.0, {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.3, "board": "ramm"})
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
			Sets.put(z, r2, Parts.dish(k, ["pilaf", "birds", "bread", "sweets", "soup", "fruit", "melon"][j], 0.26, ["gilt", "gz.wh", "gz.tq"][j % 3]), x, 0.0, 40.0 * j, 0.925)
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
