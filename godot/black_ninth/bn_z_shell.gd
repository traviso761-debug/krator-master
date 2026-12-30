extends RefCounted
## THE HOUSE FROM OUTSIDE, and the hollow it stands in: everything that looks outward, every roof and every eave. The land is bn_land.gd's, the roofs' shapes
## are bn_roof.gd's; what looks into the two courts below the eaves is the courts' own (bn_z_court.gd), and the strip the stair goes up by the gorge's.
## THE TOWER: nine black eaves; under each a band of windows in the colour of the storey: crimson the hall's, then saffron, gold, green, turquoise, blue, violet,
## white; and the ninth storey has shutters, and they are shut. In the middle window of each side stands that storey's face in iron, black before the lit paper.
## Where the storeys have real openings (the bridge's door, the stair on the south side of the fourth, the sleepers' slits, the door of honour with the net under it,
## the Abbot's window to the east) the wall is cut, and as long as the storey is away a blind stands in the opening (meta `blinds`: zone -> the node).
## World axes (this zone's frame is the world's): the tower's axis is the origin, y 0 the temple's floor, south +z.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Roof := preload("res://black_ninth/bn_roof.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const Hill := preload("res://black_ninth/bn_hill.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const Masks := preload("res://black_ninth/bn_masks.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")
const People := preload("res://black_ninth/bn_people.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const KEYS := ["l.crimson", "l.saffron", "l.gold", "l.green", "l.turquoise", "l.blue", "l.violet", "l.white", "c.crimson", "c.saffron", "c.gold", "c.green", "c.turquoise", "c.blue", "c.violet", "c.white",
	"td.crimson", "td.saffron", "td.gold", "td.green", "td.turquoise", "td.blue", "td.violet", "td.white", "n.ends", "n.endsk", "n.lath", "n.tip", "tw.crimson", "tw.saffron", "tw.gold", "tw.green", "tw.turquoise", "tw.blue", "tw.violet", "tw.white", "p.lant", "p.lant.out", "p.bone", "h.flag", "h.black", "x.step", "land", "land.far", "land.white", "s.giltd", "t.crimson", "flame", "g.oil", "p.dark", "h.white", "p.green"]      # (n.plank, n.worn, f.boardk, n.tar, n.iron, n.ropek: the stair on the fourth storey)

## over each storey of the tower (1: the temple's hall): [where its roof meets the wall above, its edge, how far it stands out, the size of the band under it]
const ROOFS := {1: [14.85, 13.10, 2.90, 1.05], 2: [21.40, 20.05, 2.60, 1.05], 3: [26.15, 24.90, 2.45, 0.85], 4: [34.40, 32.75, 2.40, 1.05], 5: [39.80, 38.30, 2.30, 1.05], 6: [46.40, 44.80, 2.25, 1.05],
	7: [53.80, 52.20, 2.20, 1.05], 8: [59.30, 57.80, 2.10, 1.05], 9: [64.90, 62.90, 2.40, 1.05]}
const HUE := {1: "crimson", 2: "saffron", 3: "gold", 4: "green", 5: "turquoise", 6: "blue", 7: "violet", 8: "white", 9: "black"}
const FACE := {1: "unblinking", 2: "reader", 3: "creditor", 4: "host", 5: "flatterer", 6: "sleeper", 7: "master", 8: "nurse"}
## its windows: how many a side, their sill, width, height
const WIN := {1: [5, 9.40, 1.00, 2.20], 2: [5, 15.60, 1.00, 2.60], 3: [5, 21.95, 0.95, 1.70], 4: [5, 27.70, 1.00, 2.90], 5: [5, 34.90, 0.90, 1.95], 6: [5, 40.45, 0.90, 2.40], 7: [5, 47.10, 0.95, 3.10], 8: [5, 54.35, 0.80, 1.95], 9: [3, 59.95, 0.80, 1.50]}
## where no window can be, by storey and side (0 south, 1 east, 2 north, 3 west): from .. to, in x or in z
const NONE := {"1.0": [[-99, 99]], "1.2": [[-10.6, -5.4]], "2.0": [[-8.6, 8.6]], "2.2": [[-10.4, -5.2]], "4.0": [[-99, 99]], "5.0": [[-0.4, 8.8]], "6.2": [[-7.2, 7.2]], "7.1": [[-6.8, -3.2], [-1.4, 4.2]], "7.2": [[4.4, 8.2]],
	"9.1": [[0.6, 4.8]], "9.2": [[2.6, 5.2]], "5.1": [[-0.9, 3.7]]}
const HONOUR := 1.4                       # the door of honour's z (bn_z_s7.gd)
const EAVE := -4.7                        # the lower court's eave, its underside
const EAVE_UP := 2.2                      # ... and the upper court's


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return BnPlan.rect(x0, z0, x1, z1)


const HORNS := {"lift": 1.35, "push": 0.90, "reach": 3.0}      # of the tower's roofs (Roof.skirt)


static func half(n: int) -> float:
	return 14.3 if n == 1 else float(BnPlan.STOREYS[n][2])


static func materials(m: RefCounted) -> void:
	Land.materials(m)
	Roof.materials(m)
	Hill.materials(m)
	People.materials(m)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	Land.near(z)
	Land.far(z)
	_tower(z, k)
	_crown(k)
	_openings(z, k)
	# (and the gorge as one sees it from the tower, while the gorge itself is away)
	# (its floor, and over that its cliff: as one more sheet of land the brow of it was a row of planks set on end)
	var qg := Kit.new()
	(load("res://black_ninth/bn_z_gorge.gd") as Script).call("cliff", qg, true)
	(z.get_meta("blinds") as Dictionary)["gorge"] = [z.call("mover", "Blind_gorge", qg, Transform3D.IDENTITY),
		Land.patch(z, "Blind_gorge_floor", -18.0, 129.0, 60.0, 268.5, 1.5, func(x: float, zz: float) -> bool: return Land.in_gorge(x, zz) or Land.in_gorge(x - 1.6, zz) or Land.in_gorge(x + 1.6, zz) or Land.in_gorge(x, zz - 1.6) or Land.in_gorge(x, zz + 1.6), 0.0, true)] + _eight_from_above(z)
	# (and the hill as it would be without the cleft, while that is away: the cells that are left out of its sheet for it, and no others)
	(z.get_meta("blinds") as Dictionary)["course"] = [Land.patch(z, "Blind_course", 28.2, -28.4, 46.2, 45.4, 1.8, func(x: float, zz: float) -> bool: return x > 31.4 and x < 44.6 and zz > -25.0 and zz < 45.0, 0.0, false,
		func(x: float, zz: float) -> float: return smoothstep(31.4, 34.6, x) * smoothstep(44.6, 41.4, x) * smoothstep(-25.0, -20.0, zz) * smoothstep(45.0, 40.0, zz) * (3.4 * Land.noise("rib", 83, 9.0, 4, true).get_noise_2d(x, zz) - 0.9))]      # (broken rock, as what is left of it on either side; level, it was one more roof, with snow on it)
	_temple(z, k)
	_crag(k)
	_shoulder(k)
	Hill.build(z, k)
	_gate(z, k)
	_low(k)
	_up(z, k)
	_dyers(z, k)
	_flags(k)
	_birds(z)
	_light(z, k)
	for q: Array in Roof.PAPERS:
		(z.get("host").get("by_sun") as Array).append([q[0], "energy", q[1], q[2], "dim_day"])


# ------------------------------------------------------------------ the tower
## a side of a storey: its two ends (left to right as one looks at it from outside), and where x or z on it is counted from
static func _side(j: int, h: float) -> Array:
	match j:
		0: return [V(-h, h), V(h, h), V(0, 1e3)]
		1: return [V(h, h), V(h, -h), V(1e3, 0)]
		2: return [V(h, -h), V(-h, -h), V(0, -1e3)]
	return [V(-h, -h), V(-h, h), V(-1e3, 0)]


## how far along that side a given x (south, north) or z (east, west) is
static func _along(j: int, h: float, c: float) -> float:
	return h + c if j == 0 or j == 3 else h - c


static func _on(j: int, h: float, c: float, y: float, out := 0.0) -> Transform3D:
	match j:
		0: return Transform3D(Basis.IDENTITY, W(c, y, h + out))
		1: return Transform3D(Basis(Vector3.UP, PI * 0.5), W(h + out, y, c))
		2: return Transform3D(Basis(Vector3.UP, PI), W(c, y, -h - out))
	return Transform3D(Basis(Vector3.UP, -PI * 0.5), W(-h - out, y, c))


static func _tower(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	for n in range(1, 10):
		var h := half(n)
		var r: Array = ROOFS[n]
		var y0: float = 8.3 if n == 1 else float(ROOFS[n - 1][0]) - 0.7
		var sy: float = float(r[1]) + 0.30      # the soffit where it meets the wall
		var cut := {}      # the holes in it: side -> ops
		if n == 2:
			cut[2] = [{"s": _along(2, h, -7.8), "w": 1.6, "h": 2.6, "y": 15.0, "deep": 0.06, "nosill": true}]
		elif n == 5:
			cut[0] = [{"s": _along(0, h, 5.5), "w": 1.3, "h": 2.4, "y": 33.5, "deep": 0.06, "nosill": true}]
		elif n == 6:
			cut[2] = []
			for x: float in [-5.4, -1.8, 1.8, 5.4]:
				cut[2].append({"s": _along(2, h, x), "w": 0.34, "h": 3.0, "y": 41.0, "deep": 0.03, "nosill": true})
		elif n == 7:
			cut[1] = [{"s": _along(1, h, HONOUR), "w": 1.7, "h": 2.9, "y": 45.5, "deep": 0.05, "nosill": true}, {"s": _along(1, h, -5.0), "w": 1.3, "h": 2.4, "y": 46.4, "deep": 0.05, "nosill": true}]
			cut[2] = [{"s": _along(2, h, 6.3), "w": 1.3, "h": 2.2, "y": 47.0, "deep": 0.05, "nosill": true}]
		elif n == 9:
			cut[1] = [{"s": _along(1, h, 2.65), "w": 2.2, "h": 2.5, "y": 59.45, "deep": 0.05, "nosill": true}]
			cut[2] = [{"s": _along(2, h, 3.85), "w": 0.5, "h": 1.1, "y": 59.6, "deep": 0.05, "nosill": true}]
		for q: Array in cut.values():      # (three millimetres wider all round than the storey's own opening behind it, and its sill as much lower: the storey's is the one to be seen)
			for op: Dictionary in q:
				op["w"] = float(op["w"]) + 0.006
				op["h"] = float(op["h"]) + 0.007
				op["y"] = float(op["y"]) - 0.004
		for j in 4:
			if n == 4 and j == 0:      # (the outside stair: the garden's own, bn_z_s4.gd; here only the strips above and below it)
				k.quad("n.wall", W(-h, y0, h), W(h, y0, h), W(h, 26.5, h), W(-h, 26.5, h), Vector3.BACK)
				continue
			if n == 1 and j == 0:      # (behind the nave's roof and between its walls nobody sees it from outside; from inside it hung across the nave, over the wheel and the idol's head)
				continue
			var q := _side(j, h)
			# (over the outside stair there is no roof to hide where the next wall begins: it goes down to the ledge)
			k.wall("n.wall", q[0], q[1], 0.35, 33.45 if n == 5 and j == 0 else y0, sy + 0.25, cut.get(j, []), {"at": q[2], "solid": false, "revkey": "n.lac"})
		# the band under the eave, and the roof
		var eo := {"at": Roof.OUTSIDE, "closed": true, "boss": 1.3, "gap": 4.0, "far": 230.0}
		var s: float = r[3]
		if n == 4:
			eo["closed"] = false
			eo["at"] = V(10, 1e4)
			O.eave(k, PackedVector2Array([V(7.8, h), V(h, h), V(h, -h), V(-h, -h), V(-h, h), V(-11.4, h)]), sy - s, s, eo)
		elif n == 1:
			eo["closed"] = false
			eo["at"] = V(1e4, 0)
			O.eave(k, PackedVector2Array([V(h, h), V(h, -h), V(-h, -h), V(-h, h)]), sy - s, s, eo)
		else:
			O.eave(k, Roof.sq(h, h), sy - s, s, eo)
		var top := half(n + 1) if n < 9 else 7.3
		var ro := {"soffit": [sy, r[2]], "raf": n > 1}
		if n > 1:      # (its corners sweep up and out like horns: from the road it is by them that one counts nine roofs, and not one block)
			ro.merge(HORNS)
		if n == 4:
			ro["cut"] = {0: [[-11.4, 7.8]]}
		elif n == 5 or n == 6:
			ro["cut"] = {1: [[-HONOUR - 1.45, -HONOUR + 1.45]]}
			# (and under the door of honour, where there is no roof, the head of the wall is slated: one looked down between two storeys)
			var hx := half(n + 1)
			var hy := float(r[0]) - 0.7
			k.flat("n.slate", rect(hx - 0.05, HONOUR - 1.5, h, HONOUR + 1.5), sy + 0.25)
			k.quad("n.wall", W(hx, sy + 0.2, HONOUR + 1.5), W(hx, sy + 0.2, HONOUR - 1.5), W(hx, minf(hy, 45.5), HONOUR - 1.5), W(hx, minf(hy, 45.5), HONOUR + 1.5), Vector3.RIGHT)
			if hy > 45.5:
				for e: float in [-1.0, 1.0]:
					k.quad("n.wall", W(hx, 45.5, HONOUR + maxf(e * 0.85, e * 1.5)), W(hx, 45.5, HONOUR + minf(e * 0.85, e * 1.5)), W(hx, hy, HONOUR + minf(e * 0.85, e * 1.5)), W(hx, hy, HONOUR + maxf(e * 0.85, e * 1.5)), Vector3.RIGHT)
		elif n == 1:
			ro["skip"] = [0]
		Roof.skirt(k, Roof.sq(top, top), r[0], Roof.sq(h + float(r[2]), h + float(r[2])), r[1], ro)
		# its windows
		var wi: Array = WIN[n]
		var c: int = wi[0]
		var pitch := 2.0 * h / (c + 0.35)
		for j in 4:
			for i in c:
				var x := (i - (c - 1) * 0.5) * pitch
				var no := false
				for q: Array in NONE.get("%d.%d" % [n, j], []):
					no = no or (x > float(q[0]) and x < float(q[1]))
				if no:
					continue
				if i == c >> 1 and n < 9 and (j != 2 or n > 6):
					k.put(Roof.slit(k, HUE[n], 1.9, wi[3]), _on(j, h, x, wi[1]))
					var ms := float(wi[3]) * 0.36
					k.put(Crag.weathered(k, m, Masks.mask(k, m, FACE[n], ms, {"iron": true, "lod": 4, "far": 420.0})), _on(j, h, x, float(wi[1]) + float(wi[3]) * 0.5, 0.17 + ms * 0.10))
				else:
					k.put(Roof.slit(k, HUE[n], wi[2], wi[3], n < 9, true), _on(j, h, x, wi[1]))
		# a red lantern at each corner, a hand in from the bell
		if n > 1:
			var e := h + float(r[2]) - 0.75
			var up := float(HORNS["lift"]) * 0.86 - 0.12      # (from the soffit, which rises toward the corner)
			for q: Vector2 in [V(-e, e), V(e, e), V(e, -e), V(-e, -e)]:
				k.put(O.lantern(k, 0.43 + up, 0.26, 0.62, "p.lant.out"), k.at(W(q.x, float(r[1]) + up, q.y)))
	# the ledge behind the outside stair's head
	k.flat("n.slate", rect(-12.8, 12.2, 12.8, 12.8), 33.5)


## the terrace on the ninth roof and the pavilion's roof over the crown (bn_z_s9.gd draws the pavilion as one sees it from inside)
static func _crown(k: Kit) -> void:
	var y := 64.92
	# (as far as the pavilion and no farther: under that is the eye in the Abbot's ceiling, and one is to see the table through it)
	var eye := Roof.ngon(8, 3.42, 22.5)
	var edge := PackedVector2Array()
	for p: Vector2 in eye:
		edge.append(p * 7.34 / maxf(absf(p.x), absf(p.y)))
	for j in 8:
		var i := (j + 1) % 8
		var poly := PackedVector2Array([eye[j], eye[i], edge[i]])
		if (absf(edge[i].x) > absf(edge[i].y)) != (absf(edge[j].x) > absf(edge[j].y)):
			poly.append(V(signf(edge[i].x), signf(edge[i].y)) * 7.34)
		poly.append(edge[j])
		if Geometry2D.intersect_polygons(poly, rect(2.46, -3.34, 3.38, -2.50)).is_empty():
			k.flat("n.flag", poly, y)
			continue
		# (in the north-east the ladder from the old man's cell comes up through it: bn_z_s9.gd, LADDER)
		for q: PackedVector2Array in [rect(-9.0, -9.0, 2.46, 9.0), rect(3.38, -9.0, 9.0, 9.0), rect(2.46, -9.0, 3.38, -3.34), rect(2.46, -2.50, 3.38, 9.0)]:
			for piece: PackedVector2Array in Geometry2D.intersect_polygons(poly, q):
				k.flat("n.flag", piece, y)
	# (broken on the south side: there one walks out over the tiles, bn_z_s9.gd)
	Roof.parapet(k, Roof.sq(7.34, 7.34), y - 0.12, 0.26, {"closed": true, "at": Roof.OUTSIDE, "s": 0.55, "merlons": false, "boss": 0.0,
		"wall": PackedVector2Array([V(1.42, 7.34), V(7.34, 7.34), V(7.34, -7.34), V(-7.34, -7.34), V(-7.34, 7.34), V(-1.42, 7.34)])})
	for s: float in [-1.0, 1.0]:
		k.bx("n.cut", minf(s * 1.33, s * 1.60), y - 0.12, 6.84, maxf(s * 1.33, s * 1.60), y + 0.34, 7.52, 0.03, "b")
	for q: Vector2 in [V(-6.7, 6.7), V(6.7, 6.7), V(6.7, -6.7), V(-6.7, -6.7)]:
		k.put(Roof.banner(k, 1.9), k.at(W(q.x, y, q.y)))
	k.taper("n.lac", Roof.ngon(8, 3.56, 22.5), 64.84, Roof.ngon(8, 3.425, 22.5), 64.996, {"top": false})      # (round the pavilion's floor and not over it: its lid lay twelve centimetres above those boards, and right across the eye)
	Roof.skirt(k, Roof.ngon(8, 0.38, 22.5), 71.25, Roof.ngon(8, 4.75, 22.5), 68.76, {"lift": 0.42, "push": 0.18, "reach": 0.8, "hollow": 1.5, "roll": 0.42, "soffit": [68.95, 1.45], "raf": false, "bells": true, "edge": 0.11})
	k.put(Roof.spire(k, 10.0), k.at(W(0, 71.1, 0)))


## what stands in the real openings as seen from outside, and the blinds
static func _openings(z: Node3D, k: Kit) -> void:
	var bl := {}
	# the bridge's door (the second storey), and the door at the head of the outside stair (the fifth)
	k.push(_on(2, half(2), -7.8, 15.0))
	O.frame(k, 1.6, 2.6, {"hue": "saffron", "out": 0.42, "hood": true, "cloth": true})
	k.pop()
	var leaf := func(hue: String, w: float, h: float, xf: Transform3D, id: String) -> void:
		var q := Kit.new()
		for s: float in [-1.0, 1.0]:
			q.bx("l." + hue, minf(s * 0.01, s * w * 0.5), 0.0, -0.34, maxf(s * 0.01, s * w * 0.5), h, -0.30, 0.0, "n")
			q.bx("n.lac", minf(s * 0.10, s * (w * 0.5 - 0.10)), 0.12, -0.31, maxf(s * 0.10, s * (w * 0.5 - 0.10)), h - 0.12, -0.285, 0.0, "n")
		(bl.get_or_add(id, []) as Array).append(z.call("mover", "Blind_%s_%d" % [id, (bl[id] as Array).size() if bl.has(id) else 0], q, xf))
	leaf.call("saffron", 1.6, 2.6, _on(2, half(2), -7.8, 15.0), "s2")
	leaf.call("turquoise", 1.3, 2.4, _on(0, half(5), 5.5, 33.5), "s5")
	# the fourth storey's south side with the outside stair on it: the garden's own piece, and its door shut
	var q4 := Kit.new()
	(load("res://black_ninth/bn_z_s4.gd") as Script).call("outside", q4, "n.plank")
	q4.bx("l.green", -9.35, 0.0, 12.52, -8.05, 2.40, 12.60, 0.0, "n")
	q4.bx("n.lac", -8.715, 0.0, 12.55, -8.685, 2.40, 12.62, 0.0, "n")
	bl["s4"] = [z.call("mover", "Blind_s4", q4, Transform3D(Basis.IDENTITY, W(0, 26.5, 0)))]
	var pane := func(key: String, w: float, h: float, xf: Transform3D, id: String) -> void:
		var q := Kit.new()
		q.quad(key, W(-w * 0.5, 0, -0.10), W(w * 0.5, 0, -0.10), W(w * 0.5, h, -0.10), W(-w * 0.5, h, -0.10), Vector3.BACK)
		(bl.get_or_add(id, []) as Array).append(z.call("mover", "Blind_%s_%d" % [id, (bl[id] as Array).size() if bl.has(id) else 0], q, xf))
	for x: float in [-5.4, -1.8, 1.8, 5.4]:
		k.push(_on(2, half(6), x, 41.0))
		O.frame(k, 0.34, 3.0, {"hue": "blue", "out": 0.20, "hood": false})
		k.pop()
		pane.call("tw.blue", 0.34, 3.0, _on(2, half(6), x, 41.0), "s6")
	# the door of honour: from below nobody would call it anything else. A step, two banners, curtains that blow
	k.push(_on(1, half(7), HONOUR, 45.5))
	O.frame(k, 1.7, 2.9, {"hue": "gold", "out": 0.50, "hood": true, "cloth": true})
	k.bx("n.gilt", -1.20, -0.16, 0.0, 1.20, -0.02, 0.22, 0.01, "n")
	for s: float in [-1.0, 1.0]:
		O.hanging(k, z.get("mats"), "h.black", 0.55, 2.9, {"p": W(s * 1.72, 3.05, 0.14)})
	k.pop()
	pane.call("h.white", 1.7, 2.9, _on(1, half(7), HONOUR, 45.5), "s7")
	for q: Array in [[1, -5.0, 46.4, 1.3, 2.4], [2, 6.3, 47.0, 1.3, 2.2]]:
		k.push(_on(q[0], half(7), q[1], q[2]))
		O.frame(k, q[3], q[4], {"hue": "violet", "out": 0.30, "hood": true, "cloth": true})
		k.pop()
		pane.call("tw.violet", q[3], q[4], _on(q[0], half(7), q[1], q[2]), "s7")
	k.push(_on(1, half(9), 2.65, 59.45))
	O.frame(k, 2.2, 2.5, {"hue": "none", "out": 0.40, "hood": true, "cloth": false})
	k.pop()
	leaf.call("white", 2.2, 2.5, _on(1, half(9), 2.65, 59.45), "s9")
	k.push(_on(2, half(9), 3.85, 59.6))
	O.frame(k, 0.5, 1.1, {"hue": "none", "out": 0.22, "hood": true, "cloth": false})
	k.pop()
	leaf.call("white", 0.5, 1.1, _on(2, half(9), 3.85, 59.6), "s9")
	# and what carries the ninth roof's pavilion, its floor and its arches: they belong to the black room, and without it the roof would hang in the air
	var q9 := Kit.new()
	var side := 2.0 * 3.1 * sin(PI / 8.0)
	q9.flat("n.flag", Roof.ngon(8, 3.42, 22.5), 65.08)
	for j in 8:
		var a := TAU * j / 8.0
		q9.push(Transform3D(Basis(Vector3.UP, PI * 1.5 - a), W(cos(a), 0, sin(a)) * 3.1 * cos(PI / 8.0) + W(0, 65.0, 0)))
		O.cusped(q9, "n.lac", side - 0.30, 3.52, {"spring": 2.65, "foils": 7, "depth": 0.16, "t": 0.12, "line": "n.gilt"})
		q9.bx("n.lac", -side * 0.5, 3.52, -0.14, side * 0.5, 3.92, 0.06, 0.010, "")
		if j != 2:      # (no rail to the south, where one goes out)
			q9.bx("n.lac", -side * 0.5 + 0.1, 0.90, -0.03, side * 0.5 - 0.1, 0.96, 0.03, 0.0, "ew")
		q9.pop()
		q9.lathe_at("n.lac", V(cos(a + PI / 8.0), sin(a + PI / 8.0)) * 3.08, PackedVector2Array([V(0.17, 65.0), V(0.14, 68.6)]), 10)
	q9.push(Transform3D(Basis.IDENTITY, W(0, 58.5, 0)))
	(load("res://black_ninth/bn_z_s9.gd") as Script).call("outside", q9)
	q9.pop()
	(bl["s9"] as Array).append(z.call("mover", "Blind_s9_crown", q9, Transform3D.IDENTITY))
	z.set_meta("blinds", bl)
	# the net: from two poles out of the fifth storey's wall, and whose hats are in it
	var x0 := half(5) + 0.05
	var at := func(u: float, v: float) -> Vector3:      # u out from the wall, v along it
		var sag := 0.55 * sin(PI * clampf(u, 0.0, 1.0)) * sin(PI * clampf(v, 0.0, 1.0))
		return W(lerpf(x0, 15.9, u), lerpf(35.75, 36.45, u) - sag, HONOUR - 1.9 + 3.8 * v)
	for j in 14:
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for i in 9:
			a.append(at.call(i / 8.0, j / 13.0))
			b.append(at.call(j / 13.0, i / 8.0))
		k.tube("n.rope", a, 0.012 if j > 0 and j < 13 else 0.026, 4)
		k.tube("n.rope", b, 0.012 if j > 0 and j < 13 else 0.026, 4)
	for v: float in [0.0, 1.0]:
		var p: Vector3 = at.call(1.0, v)
		k.tube("n.beam", PackedVector3Array([W(x0 - 0.1, 34.95, p.z), p + W(0.25, 0.10, 0)]), 0.065, 7, true)
	for j in 11:
		var u := 0.24 + 0.55 * P.h1(j, 3)
		var v := 0.14 + 0.72 * P.h1(j, 5)
		var kind: String = ["drover", "clerk", "soldier", "servant", "lord", "porter", "monk", "beggar", "doctor", "lord", "clerk"][j]
		k.put(People.hat(k, kind, j % 3), Transform3D((Basis(Vector3.UP, TAU * P.h1(j, 7)) * Basis(Vector3.RIGHT, 0.5 * (P.h1(j, 9) - 0.5))), (at.call(u, v) as Vector3) - Vector3(0, 1.62, 0)))


# ------------------------------------------------------------------ the temple
static func _temple(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var pod := BnPlan.POD
	var z0 := -pod
	var z1 := BnPlan.Z_FRONT
	# the podium: black limewash over rubble on a foot of dressed stone that leans; a band of a thousand small niches; crimson windows in it, few of them lit
	# (and two ways through it that other zones make: [how far along, how wide, how high] the course's last door, and the Mouth)
	for q: Array in [[V(pod, z1), V(pod, z0), V(1e3, 0), z1 - z0, 1, [z1 + 19.0, 1.56, 2.38]], [V(pod, z0), V(-pod, z0), V(0, -1e3), 2.0 * pod, 2, [pod, 9.3, 7.15]], [V(-pod, z0), V(-pod, z1), V(-1e3, 0), z1 - z0, 3, []]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var hole: Array = q[5]
		k.wall("n.wall", a, b, 0.4, -1.2, 8.5, [] if hole.is_empty() else [{"s": hole[0], "w": hole[1], "h": float(hole[2]) + 0.004, "y": -0.004, "nosill": true}], {"at": q[2], "solid": false})
		var d := (b - a).normalized()
		var n := V(-d.y, d.x)
		if n.dot((q[2] as Vector2) - a) < 0.0:
			n = -n
		var L: float = q[3]
		k.push(Transform3D(Basis(W(d.x, 0, d.y), Vector3.UP, W(n.x, 0, n.y)), W(a.x, 0, a.y)))      # its own axes: x along it, +z outward
		k.quad("n.stone", W(-0.5, -6.0, 0.62), W(L + 0.5, -6.0, 0.62), W(L, -0.9, 0.06), W(0, -0.9, 0.06), W(0, 0.11, 1).normalized())
		k.bx("n.cut", -0.10, -0.95, 0.0, L + 0.10, -0.72, 0.16, 0.0, "nb")
		var high := not hole.is_empty() and float(hole[2]) > 2.9
		for r: Array in ([[0.0, float(hole[0]) - float(hole[1]) * 0.5], [float(hole[0]) + float(hole[1]) * 0.5, L]] if high else [[0.0, L]]):
			k.quad("n.nich", W(r[0], 3.0, 0.05), W(r[1], 3.0, 0.05), W(r[1], 4.2, 0.05), W(r[0], 4.2, 0.05), Vector3.BACK)
			k.bx("n.giltb", r[0], 2.93, 0.0, r[1], 3.0, 0.10, 0.0, "nb")
			k.bx("n.giltb", r[0], 4.2, 0.0, r[1], 4.27, 0.10, 0.0, "nb")
		var c := int(L / 4.3)
		for i in c:
			var lit := P.h1(i, 40 + int(q[4])) > 0.45
			if not high or absf(L * (i + 0.5) / c - float(hole[0])) > float(hole[1]) * 0.5 + 0.8:
				k.put(Roof.slit(k, "crimson", 0.95, 1.6, lit), k.at(W(L * (i + 0.5) / c, 4.85, 0.0)))
			if i % 2 == 0 and not (high and absf(L * float(i) / c - float(hole[0])) < float(hole[1]) * 0.5 + 0.7):      # (buttresses, that lean on it)
				var x := L * float(i) / c + 0.01
				if i > 0:
					k.bx("n.stone", x - 0.55, -6.0, 0.0, x + 0.55, 2.9, 0.42, 0.03, "nb")
					k.quad("n.dry", W(x - 0.62, 2.9, 0.50), W(x + 0.62, 2.9, 0.50), W(x + 0.55, 3.25, 0.03), W(x - 0.55, 3.25, 0.03), W(0, 0.8, 0.6))
		k.pop()
	Roof.parapet(k, PackedVector2Array([V(9.0, z1), V(pod, z1), V(pod, z0), V(-pod, z0), V(-pod, z1), V(-9.0, z1)]), 8.5, 0.75, {"at": V(9.5, 1e4), "s": 1.05, "gap": 3.6, "far": 150.0})
	# its flat roof, round the tower
	for q: PackedVector2Array in [rect(-pod, z0, pod, -14.0), rect(-pod, -14.0, -14.0, z1), rect(14.0, -14.0, pod, z1)]:      # (not over the nave: that stands higher and has a roof of its own)
		k.flat("n.flag", q, 8.5)
	k.sol_floor(rect(-pod, z0, pod, -13.6), 8.5, 0.4)
	# four small towers at its corners, about the great one
	for q: Vector2 in [V(-21.6, 34.0), V(21.6, 34.0), V(21.6, -21.6), V(-21.6, -21.6)]:
		var b := 2.7
		k.taper("n.wall", rect(q.x - b - 0.2, q.y - b - 0.2, q.x + b + 0.2, q.y + b + 0.2), 8.5, rect(q.x - b, q.y - b, q.x + b, q.y + b), 11.4)
		O.eave(k, Roof.sq(b, b, q), 10.6, 0.80, {"at": Roof.OUTSIDE, "closed": true, "boss": 1.8, "gap": 3.2, "far": 150.0})
		for j in 4:
			var w := Transform3D(Basis(Vector3.UP, PI * 0.5 * j), W(q.x, 0, q.y)) * Transform3D(Basis.IDENTITY, W(0, 9.0, b + 0.16))
			k.put(Roof.slit(k, "crimson", 0.7, 0.95), w)
		Roof.skirt(k, Roof.sq(1.75, 1.75, q), 12.6, Roof.sq(b + 1.05, b + 1.05, q), 11.62, {"lift": 0.4, "push": 0.2, "reach": 0.9, "roll": 0.5, "soffit": [11.42, 1.05], "raf": false})
		k.flat("n.flag", Roof.sq(1.8, 1.8, q), 12.58)
		k.put(Roof.kiosk(k, 1.45, 2.4), k.at(W(q.x, 12.58, q.y)))
	# the nave's long roof, between the tower and the front
	Roof.skirt(k, PackedVector2Array([V(-0.12, 31.2), V(0.12, 31.2), V(0.12, 13.9), V(-0.12, 13.9)]), 16.9, PackedVector2Array([V(-16.6, 31.2), V(16.6, 31.2), V(16.6, 13.9), V(-16.6, 13.9)]), 13.1,
		{"skip": [0, 2], "lift": 0.0, "push": 0.0, "hips": false, "snow": 1.0, "soffit": [13.35, 2.3], "raf": false, "hollow": 1.5})
	k.tube("n.lac", PackedVector3Array([W(0, 17.0, 31.0), W(0, 17.0, 13.9)]), 0.22, 8, true)
	for s: float in [-1.0, 1.0]:
		k.wall("n.wall", V(s * 14.3, 31.2), V(s * 14.3, 13.9), 0.35, 8.3, 13.6, [], {"at": V(s * 1e3, 0), "solid": false})
		O.eave(k, PackedVector2Array([V(s * 14.3, 31.2), V(s * 14.3, 13.9)]), 12.35, 1.0, {"at": V(s * 1e3, 0), "boss": 2.6, "gap": 4.0, "far": 150.0})
		for i in 4:
			k.put(Roof.slit(k, "crimson", 1.0, 2.2, i != 1), Transform3D(Basis(Vector3.UP, s * PI * 0.5), W(s * 14.3, 9.4, 28.9 - 4.1 * i)))
	# its southern end, on either side of the great front: a gable of masonry that stands a hand above the slates, as walls against fire do, and the last two pieces of the flat roof before it
	# (nobody sees them from the courts; but from the end of the planks on the crown one looked here through the whole house, at the sky under the horizon)
	for s: float in [-1.0, 1.0]:
		var g := PackedVector2Array([V(8.86, 8.4), V(14.62, 8.4), V(14.62, 12.25), V(15.5, 12.4), V(16.85, 12.92), V(16.85, 13.34), V(8.86, 15.17)])      # (the slates: 16.9 at the ridge, 13.1 at 16.6)
		var c := PackedVector2Array([V(8.86, 15.17), V(16.95, 13.32), V(16.95, 13.45), V(8.86, 15.30)])
		if s < 0.0:
			for q: PackedVector2Array in [g, c]:
				q.reverse()
			for i in g.size():
				g[i].x = -g[i].x
			for i in c.size():
				c[i].x = -c[i].x
		O.slab(k, "n.wall", g, 31.08, 31.46)
		O.slab(k, "n.dry", c, 31.0, 31.54)
		k.bx("n.twig", minf(s * 8.9, s * 14.6), 12.0, 31.46, maxf(s * 8.9, s * 14.6), 12.62, 31.55, 0.0, "nb")
		k.bx("n.giltb", minf(s * 8.9, s * 14.6), 11.93, 31.46, maxf(s * 8.9, s * 14.6), 12.0, 31.60, 0.0, "n")
		k.bx("n.lac", minf(s * 8.9, s * 14.6), 12.62, 31.46, maxf(s * 8.9, s * 14.6), 12.74, 31.64, 0.0, "n")
		k.flat("n.flag", rect(minf(s * 8.6, s * 14.0), 31.2, maxf(s * 8.6, s * 14.0), z1), 8.5)
		var from := minf(s * 8.62, s * 13.98)      # (the gable keeps the sun off it: what drifted against its foot lies there till spring)
		Roof._old_snow(k, func(at: float, v: float) -> Vector3: return W(from + at, 8.5 + 0.24 * (1.0 - v) * (1.0 - v), 31.40 + 6.2 * v), V(0.0, 5.36), 5.36, 5.36, 6.2, 0.85, -1.0, 1.34, false, 71 + int(s))
	_front(z, k)
	# the terrace before it
	for q: Array in [[-31.5, -8.0], [8.0, 30.6]]:
		k.flat("n.flag", rect(q[0], z1 + 0.35, q[1], 47.5), 0.0)
		k.sol_floor(rect(q[0], z1 - 0.2, q[1], 47.5), 0.0, 0.5)
	for s: float in [-1.0, 1.0]:
		O.rail(k, V(s * 8.12, 47.36), V(s * 27.8, 47.36), 0.0, {"bay": 2.4, "fill": "x.step"})
		O.rail(k, V(s * 8.12, 47.36), V(s * 8.12, 39.0), 0.0, {"bay": 2.1, "fill": "x.step", "no_first": true})


## THE FRONT: a gate of a gate, as high as five men on each other's shoulders, and behind its arch the vault of the porch with red lanterns in it
static func _front(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var zf := BnPlan.Z_FRONT + 0.4
	var w := 8.9
	var y1 := 15.4
	k.push(k.at(W(0, 0, zf)))
	# its wall, with the great arch in it: stepped back three times, each step in its own stuff
	var aw := 11.4
	var ah := 13.5
	for s: float in [-1.0, 1.0]:
		k.quad("n.stone", W(s * aw * 0.5 if s > 0.0 else -w, 0, 0), W(w if s > 0.0 else -aw * 0.5, 0, 0), W(w if s > 0.0 else -aw * 0.5, y1, 0), W(s * aw * 0.5 if s > 0.0 else -w, y1, 0), Vector3.BACK)
		# (its sides: a hand's breadth before the wings, and all of it only over their roofs: under them it went right across the room where the shoes are)
		k.quad("n.stone", W(s * w, 0, 0), W(s * w, 0, -0.41), W(s * w, 8.45, -0.41), W(s * w, 8.45, 0), W(s, 0, 0))
		k.quad("n.stone", W(s * w, 8.45, 0), W(s * w, 8.45, -7.6), W(s * w, y1, -7.6), W(s * w, y1, 0), W(s, 0, 0))
		k.quad("n.stone", W(s * (w - 0.01), 8.45, 0), W(s * (w - 0.01), 8.45, -7.6), W(s * (w - 0.01), y1, -7.6), W(s * (w - 0.01), y1, 0), W(-s, 0, 0))
		# (as one sees it from inside the porch)
		k.quad("n.stone", W(s * 6.4, 0, -0.42), W(s * aw * 0.5, 0, -0.42), W(s * aw * 0.5, y1, -0.42), W(s * 6.4, y1, -0.42), Vector3.FORWARD)
		k.quad("n.lac", W(s * aw * 0.5, 0, -0.42), W(s * aw * 0.5, 0, 0), W(s * aw * 0.5, 8.0, 0), W(s * aw * 0.5, 8.0, -0.42), W(-s, 0, 0))      # (its jamb, up to where the arch springs)
		k.sol_box(minf(s * aw * 0.5, s * w), 0.0, -0.45, maxf(s * aw * 0.5, s * w), 6.0, 0.25)
	k.quad("n.stone", W(-aw * 0.5, ah, 0), W(aw * 0.5, ah, 0), W(aw * 0.5, y1, 0), W(-aw * 0.5, y1, 0), Vector3.BACK)
	O.cusped(k, "n.rose", aw, ah, {"spring": 8.0, "rise": 4.9, "foils": 11, "depth": 0.42, "t": 0.42, "line": "n.gilt", "lw": 0.045, "back": true, "side": "n.lac"})
	k.quad("n.stone", W(aw * 0.5, ah, -0.42), W(-aw * 0.5, ah, -0.42), W(-aw * 0.5, y1, -0.42), W(aw * 0.5, y1, -0.42), Vector3.FORWARD)
	# columns under the springing
	for s: float in [-1.0, 1.0]:
		k.push(k.at(W(s * (aw * 0.5 - 0.02), 0, 0.02)))
		k.lathe("n.bas.b", PackedVector2Array([V(0.46, 0.0), V(0.46, 0.35), V(0.36, 0.45), V(0.40, 0.62), V(0.27, 0.80)]), 20)
		k.lathe("n.lac", PackedVector2Array([V(0.25, 0.80), V(0.25, 7.1)]), 16)
		k.lathe("n.gilt", PackedVector2Array([V(0.27, 7.0), V(0.36, 7.3), V(0.28, 7.45), V(0.42, 7.9), V(0.46, 8.0), V(0.46, 8.12), V(0.24, 8.2)]), 20)
		k.tube("n.giltb", _wound(0.262, 0.82, 7.0, 5.0), 0.024, 5)
		k.pop()
	# the frame: copper with the Song beaten into it, backwards; a red line on either side; an outer pier of cut stone with a head on it
	var u := PackedVector2Array([V(-7.55, 0.9), V(-7.55, y1 - 0.62), V(7.55, y1 - 0.62), V(7.55, 0.9)])
	for q: Array in [[0.0, 0.92, 0.10, "n.mantra"], [-0.14, 0.0, 0.17, "l.crimson"], [0.92, 1.06, 0.17, "l.crimson"], [-0.24, -0.14, 0.12, "n.giltb"], [1.06, 1.16, 0.12, "n.giltb"]]:
		var a: float = q[0]      # (how far in from the outer edge)
		var b: float = q[1]
		var d: float = q[2]
		for s: float in [-1.0, 1.0]:
			k.bx(q[3], minf(s * (7.55 - a), s * (7.55 - b)), 0.9, 0.0, maxf(s * (7.55 - a), s * (7.55 - b)), u[1].y - a, d, 0.01, "nb")
		k.bx(q[3], -7.55 + b, u[1].y - b, 0.0, 7.55 - b, u[1].y - a, d, 0.01, "nwe")
	for s: float in [-1.0, 1.0]:
		k.bx("n.cut", minf(s * 7.85, s * (w + 0.12)), 0.0, 0.0, maxf(s * 7.85, s * (w + 0.12)), y1, 0.30, 0.03, "nb")
		k.bx("n.bas.b", minf(s * 5.55, s * (w + 0.30)), 0.0, 0.0, maxf(s * 5.55, s * (w + 0.30)), 0.9, 0.42, 0.04, "nb")
		k.sol_box(minf(s * 5.55, s * (w + 0.30)), 0.0, 0.0, maxf(s * 5.55, s * (w + 0.30)), 0.9, 0.42)
		for j in 5:      # (its small niches, one over another, and somebody has put a light in most)
			k.push(k.at(W(s * 8.44, 1.7 + 2.55 * j, 0.30)))
			O.niche(k, 0.56, 1.25, 0.26, {"back": "l.crimson", "side": "n.lac", "steps": 3, "rise": 0.36})
			k.pop()
			if not (s > 0.0 and j == 3):
				k.put(O.flame(k, 0.045, 0.10, "flame"), k.at(W(s * 8.44, 1.84 + 2.55 * j, 0.20)))
				k.put(O.butter(k), k.at(W(s * 8.44, 1.70 + 2.55 * j, 0.20)))
		# a wheel in the corner of the arch
		k.push(k.at(W(s * 4.55, 12.15, 0.05)))
		O.wheel(k, 0.62, {"thick": 0.08, "seg": 28, "beads": 0})
		k.pop()
		# and the torches: iron baskets on arms
		O.brazier(k, W(s * 6.75, 0.0, 1.5), 0.42, 1.15, true)
	k.pop()
	# over it: the band, a roof with its corners up, and on the ridge the wheel with two deer who have turned their backs on it
	O.eave(k, PackedVector2Array([V(-w, zf - 7.6), V(-w, zf), V(w, zf), V(w, zf - 7.6)]), y1, 1.25, {"at": V(-1e4, 0), "boss": 1.25, "gap": 3.0, "far": 200.0})
	var c := V(0, zf - 3.8)
	Roof.hip(k, c, V(w + 2.1, 3.8 + 2.1), 16.55, 6.4, 19.9, {"snow": 0.8, "soffit": [16.75, 2.1], "fin": 1.3, "lift": 0.95, "reach": 2.2})
	k.push(k.at(W(0, 20.05, c.y)))
	k.bx("n.lac", -1.0, 0.0, -0.45, 1.0, 0.38, 0.45, 0.03, "b")
	k.lathe("n.gilt", PackedVector2Array([V(0.42, 0.38), V(0.50, 0.50), V(0.30, 0.62), V(0.12, 0.70)]), 18)
	k.push(k.at(W(0, 1.92, 0)))
	O.wheel(k, 1.15, {"thick": 0.15, "seg": 44, "beads": 24})
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", s * 2.7 - 0.85, 0.0, -0.40, s * 2.7 + 0.85, 0.30, 0.40, 0.03, "b")
		k.put(S.deer(k, s < 0.0), S.at(W(s * 2.7, 0.30, 0), s * PI * 0.5, 1.25))
	k.pop()
	# the wings on either side: niches in a band, four windows, a black hanging between two of them
	for s: float in [-1.0, 1.0]:
		var x0 := s * w
		var x1 := s * BnPlan.POD
		k.wall("n.wall", V(minf(x0, x1), BnPlan.Z_FRONT), V(maxf(x0, x1), BnPlan.Z_FRONT), 0.4, -0.3, 8.5, [], {"at": V(0, 1e3)})
		k.push(k.at(W((x0 + x1) * 0.5, 0, BnPlan.Z_FRONT)))
		var hw := absf(x1 - x0) * 0.5
		k.bx("n.stone", -hw, 0.0, 0.0, hw, 0.75, 0.22, 0.03, "nb")
		k.quad("n.nich", W(-hw, 1.05, 0.05), W(hw, 1.05, 0.05), W(hw, 2.65, 0.05), W(-hw, 2.65, 0.05), Vector3.BACK)
		k.bx("n.giltb", -hw, 0.98, 0.0, hw, 1.05, 0.10, 0.0, "nbew")
		k.bx("n.giltb", -hw, 2.65, 0.0, hw, 2.72, 0.10, 0.0, "nbew")
		for i in 4:
			k.put(Roof.slit(k, "crimson", 1.05, 2.5, true), k.at(W(-hw + 2.0 * hw * (i + 0.5) / 4.0, 3.55, 0.0)))
		for i in 3:
			O.hanging(k, m, "h.black", 0.95, 4.0, {"p": W(-hw + 2.0 * hw * (i + 1.0) / 4.0, 7.1, 0.12)})
		k.pop()
		k.put(Roof.banner(k, 2.3), k.at(W(s * 10.6, 9.3, BnPlan.Z_FRONT - 1.0)))


static func _wound(r: float, y0: float, y1: float, turns: float) -> PackedVector3Array:
	var p := PackedVector3Array()
	var n := int(turns * 14)
	for j in n + 1:
		var a := -TAU * turns * j / n
		p.append(W(cos(a) * r, lerpf(y0, y1, float(j) / n), sin(a) * r))
	return p


# ------------------------------------------------------------------ the rock behind it
static func _crag(k: Kit) -> void:
	# from the temple's flat roof up to where the land's own mesh begins (bn_land.gd), and round the end of the gullet
	var path := PackedVector2Array([V(-25.6, -25.6), V(-16.2, -25.35), V(-15.2, -24.05), V(-13.76, -24.05), V(-11.04, -24.05), V(-9.4, -24.05), V(-8.2, -25.2), V(-7.0, -24.75), V(7.0, -24.75), V(8.4, -25.5), V(25.6, -25.6)])      # (over the Mouth it stands farther out: the cave's own rock looked through it)
	var line := PackedVector2Array()
	var nrm := PackedVector2Array()
	for j in path.size() - 1:
		var a := path[j]
		var b := path[j + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 0.62))
		for i in n + (1 if j == path.size() - 2 else 0):
			line.append(a.lerp(b, float(i) / n))
	var m := line.size()
	for c in m:
		var u := (line[mini(c + 1, m - 1)] - line[maxi(c - 1, 0)]).normalized()
		nrm.append(V(-u.y, u.x) if V(-u.y, u.x).y > 0.0 else V(u.y, -u.x))
	var nr := 22
	var rows: Array = []
	for r in nr + 1:
		var row := PackedVector3Array()
		for c in m:
			var p := line[c]
			var back := minf(p.y - 1.6, -27.0)
			var top := maxf(Land.ground(p.x, back) + 0.15, 8.2)
			if p.x > -16.5 and p.x < -8.0:
				top = maxf(top, 19.6)
			var y := lerpf(7.9, top, float(r) / nr)
			var q := W(p.x, y, p.y)
			var t := float(r) / nr
			var d := Crag.out(q, {"amp": 1.15, "size": 4.5, "seed": 7}) * smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.86, 1.0, t))
			var off := maxf(maxf(absf(p.x + 10.4) - 4.6, 14.2 - y), y - 18.6)      # (not into the bridge, nor out past the posts of the door at its end)
			d = minf(d, lerpf(0.16, 1.4, smoothstep(0.0, 1.3, off)))
			d -= (1.75 * (1.0 if p.x < -16.5 or p.x > -8.0 else 1.25) + (maxf(p.y + 25.6, 0.0) if p.x > -8.0 else 0.0)) * smoothstep(0.80, 1.0, t)      # its head falls back to the land behind it
			row.append(q + W(nrm[c].x, 0, nrm[c].y) * d)
		rows.append(row)
	# (left out: where the gullet's door is)
	Crag._grid(k, "n.rock", rows, Vector3.BACK, rows[11][m >> 1], [[W(-12.4, 16.35, -24.2), W(1.30, 1.75, 3.0)]])
	# the shoulders of the rock over the door
	k.put(Crag.boulder(k, 2.6, 5, "n.rock"), k.at(W(-12.6, 18.4, -26.4), 0.7))
	k.put(Crag.boulder(k, 2.2, 6, "n.rock"), k.at(W(-9.0, 17.8, -27.2), 2.1))
	k.put(Crag.boulder(k, 1.9, 7, "n.rock"), k.at(W(-16.4, 17.0, -26.8), 0.2))
	for s: float in [-1.0, 1.0]:
		k.bx("n.lac", -12.4 + s * 1.36 - 0.13, 14.9, -24.35, -12.4 + s * 1.36 + 0.13, 18.1, -23.75, 0.02, "")
	k.bx("n.lac", -13.95, 17.96, -24.35, -10.85, 18.42, -23.65, 0.02, "")
	# (upright, from the bridge's edge up: one climbed it, and stood on the hill behind)
	for q: Array in [[-17.4, 14.0, -13.76], [-11.04, 14.0, -5.8], [-13.76, 18.0, -11.04]]:
		k.sol_box(q[0], q[1], -25.7, q[2], 21.8, -24.1)


## east of the terrace: the shoulder of the hill, five metres of it cut upright and the rest as it was. The gallery of the cleft runs inside its first corner
static func _shoulder(k: Kit) -> void:
	# the land's own sheet ends in a corner behind it, at (31.8, 38.2): where on that edge the rock goes back to, from any place on its face
	var edge := func(x: float, zz: float) -> Array:
		var u := 31.8 - x
		var v := maxf(zz - 38.2, 0.0)
		var t := smoothstep(-0.8, 0.8, v - u)
		var e := V(31.8 - (u - v), 38.2) if u > v else V(31.8, 38.2 + v - u * (1.0 - smoothstep(41.6, 44.4, zz)))
		return [e, V(t, t - 1.0).normalized()]
	var brow := func(p: Vector3) -> Array:
		var e: Array = edge.call(p.x, p.z)
		var r: Array = []
		for j in 3:
			var q: Vector2 = e[0] + (e[1] as Vector2) * float([-0.15, 0.4, 0.9][j])
			r.append(W(q.x, Land.ground(q.x, q.y) + float([0.20, 0.12, -0.5][j]), q.y))
		return r
	var head := func(p: Vector2) -> float:
		var e: Vector2 = edge.call(p.x, p.y)[0]
		return clampf(Land.ground(e.x, e.y) - 0.7, 1.9, 5.2 + 0.5 * sin(p.x * 1.3 + p.y * 0.9))
	Crag.wall(k, "n.rock", Crag.rounded(PackedVector2Array([V(24.7, 37.8), V(26.2, 38.3), V(27.9, 38.5), V(28.0, 40.55), V(30.7, 40.9), V(31.0, 46.0)]), 0.7), -0.5, 5.5,
		{"at": V(27.0, 43.5), "step": 0.55, "amp": 0.8, "size": 4.2, "strata": 1.25, "seed": 53, "foot": 0.5, "ledges": [1.7, 3.6], "head": head, "brow": brow})
	# (and the other end, over the edge there: a rail, and under it the wall the terrace stands on)
	k.quad("n.wall", W(-25.4, -13.0, 38.35), W(-31.5, -13.0, 38.35), W(-31.5, 0.0, 38.35), W(-25.4, 0.0, 38.35), Vector3.FORWARD)
	O.rail(k, V(-31.35, 38.52), V(-25.55, 38.52), 0.0, {"bay": 2.0, "fill": "x.step"})


# ------------------------------------------------------------------ the gate, from the stair
static func _gate(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	var y0 := BnPlan.Y_LOW
	var zg := BnPlan.Z_GATE
	k.push(k.at(W(0, y0, zg)))      # its own axes: y 0 the sill, +z toward whoever comes
	# the middle: the opening, stepped back in five orders, the turned wheel over it
	k.wall("n.wall", V(-6.6, 0), V(6.6, 0), 0.9, -4.0, 9.6, [{"s": 6.6, "w": 3.606, "h": 5.207, "y": -0.004, "nosill": true}], {"at": V(0, 9), "revkey": "n.lac"})
	O.frame(k, 3.6, 5.2, {"hue": "crimson", "out": 0.95, "hood": true, "cloth": true})
	for s: float in [-1.0, 1.0]:
		k.bx("n.bas.b", minf(s * 2.75, s * 6.6), -0.05, 0.0, maxf(s * 2.75, s * 6.6), 0.62, 0.30, 0.04, "nb")
		k.sol_box(minf(s * 2.75, s * 6.6), -0.05, 0.0, maxf(s * 2.75, s * 6.6), 0.62, 0.32)
	# (clear of the frieze's rail; gilt on a black wall, and the ninth through it of iron. It was iron on iron, and nobody saw it. Its lamp stands on the hood)
	k.push(k.at(W(0, 7.36, 0.10)))
	O.wheel(k, 1.10, {"thick": 0.15, "seg": 48, "beads": 24, "slim": 0.72, "long": 2.30, "in": 0.83})
	k.pop()
	k.put(O.hexlamp(k, 0.0, 0.13, 0.30, "p.oil"), k.at(W(0, 6.40, 0.34)))
	k.bx("n.iron", -0.10, 5.99, 0.24, 0.10, 6.04, 0.44, 0.006, "b")
	# hands: the left one, in lime, of everybody who has come to stay
	for j in 74:
		var a := P.h1(j, 61)
		var s := -1.0 if P.h1(j, 62) < 0.5 else 1.0
		var x := s * (3.10 + 3.05 * pow(a, 1.3))
		var y := 1.0 + 1.35 * P.h1(j, 63) + 0.35 * P.h1(j, 64)
		k.put(_hand(k), Transform3D(Basis(Vector3.BACK, 0.7 * (P.h1(j, 65) - 0.5)).scaled(Vector3.ONE * (0.82 + 0.3 * P.h1(j, 66))), W(x, y, 0.004)))
	# two towers that stand out on either side, and lean back
	for s: float in [-1.0, 1.0]:
		var c := V(s * 9.8, -2.6)
		var back := -0.9 - c.y      # (as high as the gatehouse's rooms go a tower is only what stands out before their wall: behind it are the wheel and the tally clerk)
		k.taper("n.stone", rect(c.x - 3.9, c.y + back, c.x + 3.9, c.y + 4.3), -5.0, rect(c.x - 3.55, c.y + back, c.x + 3.55, c.y + 3.95), 1.9)
		k.taper("n.wall", rect(c.x - 3.50, c.y + back, c.x + 3.50, c.y + 3.90), 1.9, rect(c.x - 3.30, c.y + back, c.x + 3.30, c.y + 3.667), 6.9)
		k.taper("n.wall", rect(c.x - 3.30, c.y - 3.717, c.x + 3.30, c.y + 3.667), 6.9, rect(c.x - 3.2, c.y - 3.6, c.x + 3.2, c.y + 3.55), 9.4)
		k.quad("n.nich", W(c.x - 3.42, 2.1, 1.352), W(c.x + 3.42, 2.1, 1.352), W(c.x + 3.36, 3.3, 1.296), W(c.x - 3.36, 3.3, 1.296), W(0, 0.047, 1).normalized())
		k.sol_box(c.x - 3.8, -2.0, -0.9, c.x + 3.8, 6.0, c.y + 4.1)
		for j in 2:
			k.put(Roof.slit(k, "crimson", 0.72, 1.35, s < 0.0 or j == 0), Transform3D(Basis(Vector3.RIGHT, -0.047), W(c.x - 1.78 + 3.56 * j, 4.3, 1.255)))
			k.put(Roof.slit(k, "crimson", 0.72, 1.35, s > 0.0), Transform3D(Basis(Vector3.RIGHT, -0.047), W(c.x - 1.78 + 3.56 * j, 6.6, 1.145)))
		var ring := rect(c.x - 3.2, c.y - 3.6, c.x + 3.2, c.y + 3.55)
		Roof.parapet(k, Roof.sq(3.2, 3.57, V(c.x, c.y - 0.02)), 9.55, 0.7, {"closed": true, "at": Roof.OUTSIDE, "s": 1.0, "gap": 3.0})
		k.flat("n.flag", ring, 9.5)
		for q: Vector2 in [V(-2.7, 2.9), V(2.7, 2.9)]:
			k.put(Roof.banner(k, 1.9), k.at(W(c.x + q.x, 10.3, c.y + q.y)))
	# the roof between them, low: what one is to see from the road is the tower
	O.eave(k, PackedVector2Array([V(-6.6, 0.0), V(6.6, 0.0)]), 8.75, 0.95, {"at": V(0, 9), "boss": 1.25, "gap": 2.6, "far": 190.0})
	Roof.hip(k, V(0, -5.6), V(8.4, 7.1), 9.85, 4.2, 11.9, {"snow": 0.8, "soffit": [10.0, 1.5], "lift": 0.7, "fin": 0.8})
	# on the court's side a strip of wall stands between the low eave and this roof, with the lamps of whoever sits up there (from the court one looked past the soffit into the roof itself)
	k.quad("n.wall", W(6.96, 8.2, -11.35), W(-6.96, 8.2, -11.35), W(-6.96, 10.08, -11.35), W(6.96, 10.08, -11.35), Vector3.FORWARD)
	for s: float in [-1.0, 1.0]:
		k.quad("n.wall", W(s * 6.96, 8.2, -11.35), W(s * 6.96, 8.2, -5.0), W(s * 6.96, 10.08, -5.0), W(s * 6.96, 10.08, -11.35), W(s, 0, 0))
	for j in 5:
		k.put(Roof.slit(k, "crimson", 0.50, 0.62, j != 3), k.at(W(-5.2 + 2.6 * j, 8.98, -11.352), PI))
	# two iron faces on the towers, that hold a lamp in their teeth
	for s: float in [-1.0, 1.0]:
		k.put(Crag.weathered(k, m, Masks.mask(k, m, "unblinking" if s < 0.0 else "master", 0.58, {"iron": true, "lod": 3, "far": 200.0})), Transform3D(Basis(Vector3.RIGHT, -0.047), W(s * 9.8, 5.45, 1.42)))
	k.pop()


## the print of a left hand, in lime (part; on what faces +z): the palm to the wall, so that the thumb is on one's right
static func _hand(k: Kit) -> String:
	if not k.has_part("handprint"):
		var p := k.part("handprint", 45.0)
		var blob := func(c: Vector2, r: Vector2, tilt: float, n: int) -> void:
			var q := PackedVector2Array()
			for j in n:
				q.append(c + (V(cos(TAU * j / n) * r.x, sin(TAU * j / n) * r.y)).rotated(tilt))
			O.slab(p, "n.lime", q, 0.0, 0.0015, {"bot": false})
		blob.call(V(0, 0), V(0.040, 0.046), 0.0, 12)
		blob.call(V(0.006, -0.030), V(0.030, 0.022), 0.3, 10)
		for q: Array in [[-0.036, 0.074, 0.0085, 0.027, 0.16], [-0.013, 0.092, 0.0090, 0.034, 0.05], [0.010, 0.094, 0.0092, 0.035, -0.04], [0.032, 0.084, 0.0088, 0.031, -0.14], [0.062, 0.020, 0.0105, 0.031, -0.85]]:
			blob.call(V(q[0], q[1]), V(q[2], q[3]), q[4], 8)
	return "handprint"


# ------------------------------------------------------------------ round the lower court
static func _low(k: Kit) -> void:
	var y1 := -3.55
	# the outer walls: they lean, they are blind for the most part, and what windows there are, are small and red
	var runs := [[V(-53.6, 125.5), V(-12.9, 125.5), 0], [V(12.9, 125.5), V(53.6, 125.5), 0], [V(53.6, 125.5), V(53.6, 83.6), 1], [V(-53.6, 83.6), V(-53.6, 125.5), 3]]
	for i in runs.size():
		var a: Vector2 = runs[i][0]
		var b: Vector2 = runs[i][1]
		var L := a.distance_to(b)
		var d := (b - a) / L
		var n := V(0, 1) if int(runs[i][2]) == 0 else V(1.0 if int(runs[i][2]) == 1 else -1.0, 0)
		k.push(Transform3D(Basis(W(d.x, 0, d.y), Vector3.UP, W(n.x, 0, n.y)), W(a.x, 0, a.y)))
		var ft := 1.35      # how far its foot stands out, fifteen metres down
		k.quad("n.stone", W(-0.3, -19.0, ft), W(L + 0.3, -19.0, ft), W(L + 0.2, -11.6, ft * 0.53), W(-0.2, -11.6, ft * 0.53), W(0, 0.09, 1).normalized())
		k.quad("n.wall", W(-0.2, -11.6, ft * 0.53 - 0.05), W(L + 0.2, -11.6, ft * 0.53 - 0.05), W(L, y1, 0.0), W(0, y1, 0.0), W(0, 0.085, 1).normalized())
		k.quad("n.dry", W(-0.2, -11.6, ft * 0.53), W(L + 0.2, -11.6, ft * 0.53), W(L + 0.2, -11.55, ft * 0.53 - 0.09), W(-0.2, -11.55, ft * 0.53 - 0.09), W(0, 1, 0.3).normalized())
		var tilt := Basis(Vector3.RIGHT, -0.083)
		var c := int(L / 3.7)
		for j in c:
			var x := L * (j + 0.5) / c
			if P.h1(j, 70 + i) < 0.80:
				k.put(Roof.slit(k, "crimson", 0.72, 1.25, P.h1(j, 80 + i) > 0.42), Transform3D(tilt, W(x, -7.35, (y1 + 7.35) * -0.083 * -1.0 if false else 0.315)))
			if P.h1(j, 90 + i) < 0.42:
				k.put(Roof.slit(k, "crimson", 0.50, 0.85, P.h1(j, 95 + i) > 0.6), Transform3D(tilt, W(x + 0.6, -10.3, 0.56)))
		k.pop()
		if int(runs[i][2]) == 0:
			k.sol_box(minf(a.x, b.x), -16.0, 118.0, maxf(a.x, b.x), y1, 126.0)
	Roof.parapet(k, PackedVector2Array([V(12.9, 125.5), V(53.6, 125.5), V(53.6, 83.6)]), y1 + 0.15, 0.85, {"at": V(20, 1e4), "s": 1.05, "gap": 3.4, "far": 190.0})
	Roof.parapet(k, PackedVector2Array([V(-53.6, 83.6), V(-53.6, 125.5), V(-12.9, 125.5)]), y1 + 0.15, 0.85, {"at": V(-1e4, 90), "s": 1.05, "gap": 3.4, "far": 190.0})
	# the flat roofs behind them, and the eave into the court
	for q: PackedVector2Array in [rect(-53.6, 120.2, -12.9, 125.5), rect(12.9, 120.2, 53.6, 125.5), rect(-53.6, 83.6, -42.2, 120.2), rect(42.2, 83.6, 53.6, 120.2)]:
		k.flat("n.earth", q, y1 + 0.12)
	var inn := PackedVector2Array([V(-40, 83.4), V(-40, 118), V(40, 118), V(40, 83.4)])
	O.eave(k, inn, EAVE, 1.0, {"at": V(0, 90), "boss": 1.25, "deep": 0.5, "gap": 2.6, "far": 120.0})
	Roof.skirt(k, PackedVector2Array([V(-42.4, 83.6), V(42.4, 83.6), V(42.4, 120.4), V(-42.4, 120.4)]), -2.75, PackedVector2Array([V(-39.1, 83.6), V(39.1, 83.6), V(39.1, 117.1), V(-39.1, 117.1)]), EAVE + 1.08,
		{"skip": [0], "lift": 0.0, "push": 0.0, "hips": false, "snow": 0.7, "soffit": [EAVE + 1.0, 0.9], "raf": false, "hollow": 1.4, "edge": 0.10})
	k.quad("n.wall", W(-42.4, -3.6, 120.38), W(-42.4, -3.6, 83.6), W(-42.4, -2.6, 83.6), W(-42.4, -2.6, 120.38), Vector3.LEFT)
	k.quad("n.wall", W(42.4, -3.6, 83.6), W(42.4, -3.6, 120.38), W(42.4, -2.6, 120.38), W(42.4, -2.6, 83.6), Vector3.RIGHT)
	k.quad("n.wall", W(-42.4, -3.6, 120.4), W(42.4, -3.6, 120.4), W(42.4, -2.6, 120.4), W(-42.4, -2.6, 120.4), Vector3.BACK)
	# towers at the corners, a pavilion on each: somebody sits in the western one and has seen one since the third bend
	for s: float in [-1.0, 1.0]:
		var c := V(s * 53.0, 124.6)
		k.taper("n.stone", Roof.sq(4.9, 4.9, c), -20.0, Roof.sq(4.15, 4.15, c), -11.0)
		k.taper("n.wall", Roof.sq(4.08, 4.08, c), -11.0, Roof.sq(3.45, 3.45, c), -0.9)
		k.flat("n.flag", Roof.sq(3.45, 3.45, c), -0.92)
		Roof.parapet(k, Roof.sq(3.45, 3.45, c), -0.75, 0.6, {"closed": true, "at": Roof.OUTSIDE, "s": 0.95, "gap": 3.0})
		for q: Array in [[0.0, 3.72, -5.2], [0.0, 3.93, -8.5]]:
			k.put(Roof.slit(k, "crimson", 0.72, 1.35), Transform3D(Basis(Vector3.RIGHT, -0.062), W(c.x, q[2], c.y + float(q[1]))))
			k.put(Roof.slit(k, "crimson", 0.72, 1.35, false), Transform3D(Basis(Vector3.UP, s * PI * 0.5) * Basis(Vector3.RIGHT, -0.062), W(c.x + s * float(q[1]), q[2], c.y)))
		k.put(Roof.kiosk(k, 1.75, 2.7), k.at(W(c.x, -0.92, c.y)))


# ------------------------------------------------------------------ the quarters, the Comb, the dojo
static func _block(k: Kit, x0: float, z0: float, x1: float, z1: float, foot: float, top: float, sides: Array, row: Array, seed: int, o := {}) -> void:
	# o: `hid` {side: [from, to, y]}: between these two (x or z in the world) other roofs hide it, and it is only drawn from y up. It has to be: what is behind there are rooms and
	# doorways of other zones, and whoever looked in from the court through an open door saw this wall standing across the room; `cut` {side: [[x or z of its middle, width, sill, height]]};
	# `blank` {side: [from, to, y0, y1]}: no window there
	var c := V((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	for j: int in sides:
		var a: Vector2 = [V(x0, z1), V(x1, z1), V(x1, z0), V(x0, z0)][j]
		var b: Vector2 = [V(x1, z1), V(x1, z0), V(x0, z0), V(x0, z1)][j]
		var at: Vector2 = [V(c.x, 1e3), V(1e3, c.y), V(c.x, -1e3), V(-1e3, c.y)][j]
		var L := a.distance_to(b)
		var d := (b - a) / L
		var n := V(-d.y, d.x) if V(-d.y, d.x).dot(at - a) > 0.0 else V(d.y, -d.x)
		var along := func(w: float) -> float: return absf(w - [x0, z1, x1, z0][j])      # a place in the world -> metres from a
		var hid: Array = (o.get("hid", {}) as Dictionary).get(j, [])
		var h0 := INF
		var h1 := INF
		if not hid.is_empty():
			h0 = clampf(minf(along.call(float(hid[0])), along.call(float(hid[1]))), 0.0, L)
			h1 = clampf(maxf(along.call(float(hid[0])), along.call(float(hid[1]))), 0.0, L)
		var ops: Array = []
		for q: Array in (o.get("cut", {}) as Dictionary).get(j, []):
			ops.append({"s": along.call(float(q[0])), "w": q[1], "y": q[2], "h": q[3], "nosill": true, "deep": 0.05})
		k.push(Transform3D(Basis(W(d.x, 0, d.y), Vector3.UP, W(n.x, 0, n.y)), W(a.x, 0, a.y)))
		for q: Array in ([[0.0, L, foot]] if hid.is_empty() else [[0.0, h0, foot], [h0, h1, hid[2]], [h1, L, foot]]):
			var s0 := float(q[0])
			var s1 := float(q[1])
			var y0 := float(q[2])
			if s1 - s0 < 0.05 or top - y0 < 0.05:
				continue
			k.wall("n.wall", V(s0, 0), V(s1, 0), 0.35, y0, top, ops.filter(func(e: Dictionary) -> bool: return float(e["s"]) > s0 and float(e["s"]) < s1).map(func(e: Dictionary) -> Dictionary: return e.merged({"s": float(e["s"]) - s0}, true)),
				{"at": V(L * 0.5, 1e3), "solid": false, "revkey": "n.lac"})
			if y0 < -6.0:
				var e0 := s0 - 0.4 if s0 < 0.01 else s0
				var e1 := s1 + 0.4 if s1 > L - 0.01 else s1
				k.quad("n.stone", W(e0, y0, 0.55), W(e1, y0, 0.55), W(minf(e1, L), -5.4, 0.05), W(maxf(e0, 0.0), -5.4, 0.05), W(0, 0.12, 1).normalized())
		for q: Array in row:      # [sill, width, height, metres between two, how many of them are lit]
			var cc := int(L / float(q[3]))
			for i in cc:
				var s := L * (i + 0.5) / cc
				if not hid.is_empty() and s > h0 - 0.6 and s < h1 + 0.6 and float(q[0]) < float(hid[2]):
					continue
				var not_here: Array = (o.get("blank", {}) as Dictionary).get(j, [])
				if not not_here.is_empty() and absf(s - 0.5 * (along.call(float(not_here[0])) + along.call(float(not_here[1])))) < 0.5 * absf(float(not_here[1]) - float(not_here[0])) + 0.5 and float(q[0]) + float(q[2]) > float(not_here[2]) and float(q[0]) < float(not_here[3]):
					continue
				k.put(Roof.slit(k, "crimson", q[1], q[2], P.h1(i, seed + j * 7) < float(q[4])), k.at(W(s, q[0], 0.0)))
		k.pop()


static func _up(z: Node3D, k: Kit) -> void:
	# the eave along both sides of the upper court, and a lean-to roof behind it
	for s: float in [-1.0, 1.0]:
		var line := PackedVector2Array([V(s * 28.0, 84.0), V(s * 28.0, 47.5)])
		O.eave(k, line, EAVE_UP, 1.0, {"at": V(0, 60), "boss": 1.25, "deep": 0.5, "gap": 2.6, "far": 120.0})
		var x1 := s * 31.9
		Roof.skirt(k, PackedVector2Array([V(x1, 84.0), V(x1, 47.5), V(s * 60, 47.5), V(s * 60, 84.0)]), 5.35, PackedVector2Array([V(s * 27.1, 84.0), V(s * 27.1, 47.5), V(s * 60, 47.5), V(s * 60, 84.0)]), EAVE_UP + 1.08,
			{"skip": [1, 2, 3], "lift": 0.0, "push": 0.0, "hips": false, "snow": 0.7, "soffit": [EAVE_UP + 1.0, 0.9], "raf": false, "hollow": 1.4, "edge": 0.10})
		for zz: float in [84.0, 47.5]:      # (its two ends)
			var xe: float = 30.3 if s > 0.0 and zz < 60.0 else x1      # (the north-eastern one ends in the corner of the dojo's hall: further in it would stand in the hall)
			k.face("n.wall", PackedVector3Array([W(s * 28.0, -5.0, zz), W(xe, -5.0, zz), W(xe, 3.35 + (absf(xe) - 28.0) * 0.5, zz), W(s * 28.0, 3.35, zz)]), W(0, 0, 1.0 if zz > 60.0 else -1.0))
	# THE QUARTERS: the hall where the Song is said, a great hipped roof; the kitchen's flat one beside it, and its chimney
	_block(k, -46.8, 58.8, -31.8, 83.6, -11.0, 5.2, [0, 2, 3], [[-2.6, 0.8, 1.5, 3.6, 0.45], [1.7, 0.95, 1.9, 3.6, 0.7]], 110, {"hid": {2: [-47.0, -31.0, 4.4], 3: [58.0, 84.0, 0.8]}})      # (on the court's side the lean-to covers it to its eave, in the north the Comb)
	O.eave(k, Roof.sq(7.5, 12.4, V(-39.3, 71.2)), 4.35, 1.05, {"at": Roof.OUTSIDE, "closed": true, "boss": 1.25, "gap": 3.6, "far": 170.0})
	Roof.hip(k, V(-39.3, 71.2), V(9.6, 14.5), 5.35, 7.4, 9.6, {"along": "z", "snow": 1.0, "soffit": [5.45, 2.1], "lift": 0.85, "fin": 1.1})
	_block(k, -59.6, 58.8, -46.8, 83.6, -15.0, 0.9, [0, 2, 3], [[-3.2, 0.72, 1.3, 3.4, 0.55]], 130, {"blank": {3: [78.0, 82.0, -4.8, -1.8]}, "cut": {3: [[80.5, 1.40, -4.74, 2.14], [78.65, 0.62, -4.90, 1.02]]}})      # (the yard door and the hatch for the ash: Hill.DOOR, Hill.HATCH)
	k.flat("n.earth", rect(-59.6, 58.8, -46.8, 83.6), 0.9)
	Roof.parapet(k, PackedVector2Array([V(-46.8, 58.8), V(-59.6, 58.8), V(-59.6, 83.6), V(-46.8, 83.6)]), 1.05, 0.6, {"at": V(-50, -1e4), "s": 0.95, "gap": 3.2, "far": 150.0})
	for q: Array in [[-55.0, 74.5, 3.0], [-51.8, 74.5, 2.3]]:
		k.bx("n.rub", float(q[0]) - 0.55, 0.9, float(q[1]) - 0.55, float(q[0]) + 0.55, 0.9 + float(q[2]), float(q[1]) + 0.55, 0.05, "b")
		k.bx("n.dry", float(q[0]) - 0.68, 0.9 + float(q[2]), float(q[1]) - 0.68, float(q[0]) + 0.68, 1.06 + float(q[2]), float(q[1]) + 0.68, 0.03, "")
	P.steam(z, "Kitchen", W(-55.0, 4.1, 74.5), 1.6, 9.0, {"tint": Color(0.42, 0.44, 0.50), "energy": 0.4, "opacity": 0.30, "speed": 0.55, "drift": 0.9})
	# THE COMB
	_block(k, -46.8, 32.6, -31.4, 58.8, -12.0, 4.5, [1, 2, 3], [[-2.4, 0.55, 0.62, 1.62, 0.5], [-0.55, 0.55, 0.62, 1.62, 0.35], [1.35, 0.55, 0.62, 1.62, 0.2]], 150, {"hid": {1: [47.4, 59.0, 4.5], 2: [-47.0, -31.0, -1.5]}})
	O.eave(k, Roof.sq(7.7, 13.1, V(-39.1, 45.7)), 3.65, 0.95, {"at": Roof.OUTSIDE, "closed": true, "boss": 0.0, "gap": 3.6, "far": 170.0, "twig": "n.twigk"})
	Roof.hip(k, V(-39.1, 45.7), V(9.5, 14.9), 4.55, 8.6, 8.3, {"along": "z", "snow": 1.0, "soffit": [4.65, 1.8], "lift": 0.6, "fin": 0.9})
	# THE DOJO: the largest roof on this level, and a low one leaning on it over the arms and the bones
	_block(k, 31.4, 45.2, 47.8, 81.2, -11.0, 6.5, [0, 1, 2, 3], [[2.2, 1.0, 2.3, 4.4, 0.6]], 170, {"hid": {1: [45.0, 81.4, 2.9], 3: [45.0, 81.4, 4.9]}, "cut": {2: [[39.0, 2.9, -4.62, 3.4]]}})
	k.bx("n.wall", 30.2, -11.0, 45.2, 30.96, 5.3, 47.55, 0.03, "bse")      # (where the lean-to ends the hall's own corner comes out)
	k.flat("n.slate", rect(30.2, 45.2, 31.42, 47.55), 5.302)
	k.wall("n.wall", V(31.4, 45.2), V(30.2, 45.2), 0.3, -11.0, 5.3, [], {"at": V(31, -1e3), "solid": false})
	O.eave(k, Roof.sq(8.2, 18.0, V(39.6, 63.2)), 5.75, 1.15, {"at": Roof.OUTSIDE, "closed": true, "boss": 1.25, "gap": 3.6, "far": 190.0})
	Roof.hip(k, V(39.6, 63.2), V(10.7, 20.5), 6.85, 11.2, 12.8, {"along": "z", "snow": 1.0, "soffit": [6.95, 2.5], "lift": 1.05, "reach": 2.4, "fin": 1.4})
	_block(k, 47.8, 45.2, 57.0, 81.2, -14.0, 0.2, [0, 1, 2], [[-3.0, 0.72, 1.3, 4.2, 0.4]], 190)
	Roof.skirt(k, PackedVector2Array([V(47.8, 82.0), V(47.8, 44.4), V(47.0, 44.4), V(47.0, 82.0)]), 3.1, PackedVector2Array([V(58.4, 82.0), V(58.4, 44.4), V(47.0, 44.4), V(47.0, 82.0)]), 0.25,
		{"skip": [1, 2, 3], "lift": 0.0, "push": 0.0, "hips": false, "soffit": [0.32, 1.4], "raf": true, "hollow": 1.35})
	for zz: float in [81.2, 45.2]:
		k.face("n.wall", PackedVector3Array([W(47.8, 0.1, zz), W(57.0, 0.1, zz), W(57.0, 0.55, zz), W(47.8, 3.0, zz)]), W(0, 0, 1.0 if zz > 60.0 else -1.0))
	# the course's cleft has no roof: only the lintel over the way back to the temple
	k.bx("n.lac", 24.9, 3.0, -21.0, 26.4, 3.5, -17.0, 0.03, "w")


## THE DYE WORKS from above (from the crown, and from the western windows): they stand half in the hill behind the Comb, a blind block with a flat roof, and on the
## roof the lantern: a square turned in a square and at the top a skin of gut. By night it has the colour of the lamps under it
static func _dyers(z: Node3D, k: Kit) -> void:
	var m: RefCounted = z.get("mats")
	if not (m.get("added") as Dictionary).has("sh.gut"):
		m.call("add", "sh.gut", BnMats.paper(m, W(1.0, 0.46, 0.15), 0.60, W(0.16, 0.13, 0.10), {"flick": 0.3}))
	((z.get("host") as Node).get("by_sun") as Array).append([m.call("mat", "sh.gut"), "energy", 0.03, 0.60])
	var x0 := -47.9
	var x1 := -26.7
	var z0 := 11.1
	var z1 := 32.7
	_block(k, x0, z0, x1, z1, -21.0, -1.4, [1, 2, 3], [], 210)
	k.flat("n.earth", rect(x0, z0, x1, z1), -1.4)
	Roof.parapet(k, PackedVector2Array([V(x1, z1), V(x1, z0), V(x0, z0), V(x0, z1)]), -1.25, 0.55, {"at": V(1e4, 22), "s": 0.9, "gap": 3.2, "far": 150.0})
	var c := V(-37.5, 23.0)
	var y := -1.4
	for j in 4:
		var h: float = [3.65, 2.72, 2.02, 1.42][j]
		var up: float = [0.26, 0.34, 0.36, 0.62][j]
		var q := PackedVector2Array()
		for s in 4:
			var a := PI * 0.25 + PI * 0.5 * s + PI * 0.25 * ((j + 1) % 2)
			q.append(c + V(cos(a), sin(a)) * h * sqrt(2.0))
		k.prism("n.tar", q, y, y + up, {"topkey": "n.earth"})
		y += up
	k.flat("sh.gut", rect(c.x - 1.15, c.y - 1.15, c.x + 1.15, c.y + 1.15), y + 0.02)
	for s: float in [-0.383, 0.383]:
		k.bx("n.iron", c.x + s - 0.03, y, c.y - 1.2, c.x + s + 0.03, y + 0.07, c.y + 1.2, 0.0, "b")
		k.bx("n.iron", c.x - 1.2, y, c.y + s - 0.03, c.x + 1.2, y + 0.068, c.y + s + 0.03, 0.0, "b")
	for j in 5:      # what the wind has left on the roof, and not round the lantern
		var p: Vector2 = [V(-45.6, 13.4), V(-30.0, 13.0), V(-46.2, 28.0), V(-29.4, 29.6), V(-38.6, 12.8)][j]
		var r: Vector2 = [V(1.7, 1.6), V(2.6, 1.2), V(1.1, 3.4), V(1.9, 2.2), V(4.2, 0.9)][j]
		var q := PackedVector2Array()
		for i in 18:
			var a := TAU * i / 18.0
			var t := 0.72 + 0.40 * P.h1(i, 300 + j)
			q.append(V(clampf(p.x + cos(a) * r.x * t, x0 + 0.5, x1 - 0.5), clampf(p.y + sin(a) * r.y * t, z0 + 0.5, z1 - 0.1)))
		k.flat("n.snow", q, -1.37 + 0.002 * j)


# ------------------------------------------------------------------ what the wind has
static func _flags(k: Kit) -> void:
	var far := {"gap": 1.45, "w": 1.05, "h": 0.80}
	for q: Array in [[W(14.4, 38.0, 14.4), W(21.6, 16.4, 34.0)], [W(-14.4, 38.0, 14.4), W(-21.6, 16.4, 34.0)], [W(14.4, 38.0, -14.4), W(21.6, 16.4, -21.6)], [W(-14.4, 38.0, -14.4), W(-14.0, 21.5, -31.0)],
		[W(21.6, 16.4, 34.0), W(39.6, 13.8, 63.2)], [W(-21.6, 16.4, 34.0), W(-39.1, 9.6, 45.7)], [W(-39.3, 11.0, 63.8), W(-53.0, 3.4, 124.6)], [W(39.6, 14.2, 74.4), W(53.0, 3.4, 124.6)]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		O.flags(k, a, b, a.distance_to(b) * 0.055, far)


## fourteen choughs round the tower from first light until the lanterns are lit: nothing else up there moves of its own will (one mesh; its shader flies them)
const CHOUGHS := 14
static func _birds(z: Node3D) -> void:
	var out := PackedVector2Array([V(0.0, 0.21), V(-0.045, 0.06), V(0.045, 0.06), V(-0.030, -0.09), V(0.030, -0.09), V(-0.070, -0.21), V(0.070, -0.21),
		V(-0.21, 0.135), V(-0.20, -0.015), V(-0.41, 0.020), V(-0.36, -0.045), V(0.21, 0.135), V(0.20, -0.015), V(0.41, 0.020), V(0.36, -0.045)])
	var tri := [0, 2, 1, 1, 2, 4, 1, 4, 3, 3, 4, 6, 3, 6, 5, 1, 3, 8, 1, 8, 7, 7, 8, 10, 7, 10, 9, 2, 11, 12, 2, 12, 4, 11, 13, 14, 11, 14, 12]
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in CHOUGHS:
		var a := TAU * j / CHOUGHS
		for q: Vector2 in out:
			v.append(W(cos(a) * 24.0 + q.x, 48.0 + 1.4 * (j % 5), sin(a) * 24.0 + q.y))
			uv.append(q)
			uv2.append(V(j, 0.0))
		for i: int in tri:
			ix.append(j * out.size() + i)
	var up := PackedVector3Array()
	up.resize(v.size())
	up.fill(Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = up
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = ix
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var s := ShaderMaterial.new()
	s.shader = load("res://black_ninth/shaders/bn_chough.gdshader")
	var n := MeshInstance3D.new()
	n.name = "Choughs"
	n.mesh = am
	n.material_override = s
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(W(-38, 28, -38), W(76, 46, 76))
	z.add_child(n)
	z.set_meta("week", func(_d: int, h: float) -> void: n.visible = h > 6.1 and h < 18.6)


static func _light(z: Node3D, k: Kit) -> void:
	# at the gate: two lamps in the teeth of the iron faces, and one from the ground at the wheel
	for s: float in [-1.0, 1.0]:
		k.put(O.hexlamp(k, 0.10, 0.16, 0.34, "p.oil"), k.at(W(s * 9.8, BnPlan.Y_LOW + 4.35, 132.05)))
		z.call("lights_too", z.call("omni", W(s * 9.8, BnPlan.Y_LOW + 4.0, 132.5), Color(1.0, 0.74, 0.44), 2.6, 9.0, {"fog": 0.35, "spec": 0.12, "att": 1.1, "shadow": s < 0.0}), ["gorge"])
	z.call("lights_too", z.call("omni", W(0.0, BnPlan.Y_LOW + 6.35, 131.55), Color(1.0, 0.82, 0.55), 2.3, 5.6, {"fog": 0.15, "spec": 0.7, "att": 0.9}), ["gorge"])
	# the front's own fires
	for s: float in [-1.0, 1.0]:
		# (and into the porch, each on the wall across from it and up into the honeycomb: the porch is the temple's; and down the steps, which are the court's)
		z.call("lights_too", z.call("omni", W(s * 6.75, 1.95, 40.3), Color(1.0, 0.62, 0.32), 3.4, 13.0, {"fog": 0.35, "spec": 0.4, "att": 1.0, "shadow": true}), ["temple", "court"])
	# the porch's lanterns shine out on its floor and up its frame
	z.call("omni", W(0.0, 9.4, 39.6), Color(1.0, 0.22, 0.12), 1.6, 9.5, {"fog": 0.4, "spec": 0.3, "att": 0.9})
	_under_eaves(z, k)


## BY NIGHT THE HOUSE HAS EDGES: what comes out by the one true window on each side of a storey lies on the wall round it and on the twigs over it, in that storey's
## colour, and the red lantern on each corner has the corner. None of them throws a shadow; they light nothing but these walls. Out by day
static func _under_eaves(z: Node3D, k: Kit) -> void:
	var o := {"fog": 0.0, "spec": 0.10, "att": 1.0, "nogi": true}
	for n in range(2, 10):
		var h := half(n)
		var sy := float(ROOFS[n][1]) + 0.30
		if n < 9:
			for j in 4:
				if (n == 2 and j == 0) or (n == 4 and j == 0) or (j == 2 and n < 7):      # (no window in its middle)
					continue
				z.call("lit", z.call("omni", _on(j, h, 0.0, sy - 1.55, 1.35).origin, BnMats.lamp(HUE[n]).lerp(Color(1, 0.8, 0.6), 0.15), 0.85, 6.5, o), "night")
		var e := h + float(ROOFS[n][2]) - 0.75
		for q: Vector2 in [V(-e, e), V(e, e), V(e, -e), V(-e, -e)]:
			z.call("lit", z.call("omni", W(q.x, float(ROOFS[n][1]) - 0.55, q.y), Color(1.0, 0.24, 0.11), 0.95, 5.5, o), "night")
	# the ends of the two great houses on the upper level, over the wall: a lamp under the eave of each, and somebody's fire at the back of the terrace
	for q: Array in [[-42.6, 5.42, 84.75], [-36.0, 5.42, 84.75], [36.6, 6.92, 82.3], [42.6, 6.92, 82.3]]:
		k.put(O.hexlamp(k, 0.75, 0.17, 0.36, "p.oil"), k.at(W(q[0], q[1], q[2])))
		z.call("lights_too", z.call("lit", z.call("omni", W(q[0], float(q[1]) - 1.05, float(q[2]) + 0.15), Color(1.0, 0.62, 0.32), 1.5, 9.0, {"fog": 0.15, "spec": 0.10, "att": 1.0, "nogi": true}), "night", 0.10), ["court"])


## the eight in the gorge, for whoever looks down on it while it is away: of each the paper of its one lit storey, and what that throws on the stair before it
static func _eight_from_above(z: Node3D) -> Array:
	var g: Script = load("res://black_ninth/bn_z_gorge.gd")
	var out: Array = []
	for j in 8:
		var hue: String = BnPlan.EIGHT[j]
		var q: Array = g.call("small_house", j)
		out.append(z.call("mover", "Blind_gorge_paper%d" % j, g.call("lit_storey", j), Transform3D(Basis.IDENTITY, q[0])))
		out.append(z.call("omni", (q[0] as Vector3) + W(1.15, float(q[1]) + 0.35, 0.0), BnMats.lamp(hue), 3.4, 8.5, {"att": 1.25, "fog": 0.0, "spec": 0.1, "nogi": true}))
	return out
