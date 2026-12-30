extends RefCounted
## THE THEATRE (2026-12-25, its second version; the first was an eye with toy boats before it, and is gone). *In a vision once I saw.*
## A tall plain hall of smoked boards, and at the end of it a gallery of thirty arches that goes on for a hundred metres. It is seven paces deep. Every arch is
## smaller than the one before it, the floor climbs, the crown comes down, all of it toward one point; in the last arch, before a lit pane, stands a woman with her
## back to the house, and she is a span high. It is right from one place only, and there two hollows have been worn into a stone in the floor: there he stood who
## saw her. Four families descend from him, and each has had its own box carried in; and because nobody sees her well from anywhere else, each has had it raised, and
## raised again, and so they stand there on their legs like herons, with lattices, and a lamp in each. What the lattices throw on the walls is all the ornament.
## Whoever turns the wheel has the lamps go down. Then a light goes away from one down the gallery, more and more slowly, and the arches breathe; and when it has come
## to her she is there for as long as three notes last. Then it is dark *(p)*.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const WARM := Color(1.0, 0.76, 0.46)
const DAY := Color(0.90, 0.955, 1.0)
const X0 := -21.0
const X1 := -12.4
const Z1 := 31.0
const MID := -16.7                 # the middle of the hall and of the gallery
const FRONT := 23.6                # the wall between the house and the stage: its two faces
const BACK := 24.0
const DECK := 0.9                  # the stage, where it begins
const EYE := 1.65                  # as high as the eye of somebody who stands on the one stone,
const PLACE := 17.5                # which lies here;
const V := 14.03                   # and so far before that eye everything on the stage would be nothing
const NEAR := FRONT - PLACE        # (the first arch is the wall's own)
const WIDE := 5.3                  # that first arch
const TALL := 5.9
const PACE := 3.2                  # from one arch to the next, as it looks
const MANY := 29
const LOOSE := 13                  # so many of them hang on the shaft and move
const SOOT := "pt.#5e5548"
const PALE := "pt.#7a7061"
const FACE := "cv.#8d8474"
const DARK := "lq.#17100c"
const WINE := "vt.#2f0c13"
const PIT := -13.40                # the way up lies between this and the east wall
const TOP := 25.9                  # ... and ends here
const SHAFT := Vector2(-20.55, 2.62)
const BOXES := [[-19.62, 15.55, 2.45], [-13.80, 15.35, 1.75], [-19.72, 18.55, 1.10], [-13.66, 18.35, 0.55]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the gallery as it looks, and as it is
## how far from the stone a thing really stands that is to be seen `far` metres off
static func real(far: float) -> float:
	return far * V / (V - NEAR + far)


## how much of its size is left to a thing that stands at z
static func part(z: float) -> float:
	return (PLACE + V - z) / (V - NEAR)


## the stage's floor climbs toward the same point as everything
static func rake(z: float) -> float:
	return EYE - (EYE - DECK) * part(z)


static func far_of(n: int) -> float:
	return NEAR + PACE * n


static func place_of(n: int) -> Transform3D:
	var zz := PLACE + real(far_of(n))
	return Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(Vector3.ONE * part(zz)), Vector3(MID, EYE, zz))


## the arch, measured from the eye
static func arch() -> PackedVector2Array:
	return Cd.moved(Cd.outline("cusp", WIDE, TALL, 7), v2(0.0, DECK - EYE))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var ends := {"head": "flat", "orders": [[0.10, -0.03, "beam.k"]], "rev": "beam.k", "sill": "beam.k"}
	var r := Rooms.dress(z, "harem.vision", {
		"floor": {"key": "floorw"},
		"bands": [[0.0, 0.17, "beam.k", 0.03], [0.17, 2.46, "smok.w"], [2.46, 2.54, "beam.k", 0.03], [2.54, 99.0, SOOT]],
		"door": {"h": ends}, "ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.9, "board": "smok.w", "h": 0.42, "w": 0.30}},
		{"win": {0: [{"x": 0.0, "y": 6.3, "w": 1.5, "h": 1.5, "head": "circle", "orders": [[0.10, -0.04, "beam.k"]], "rev": SOOT, "deep": 0.6, "open": true, "sill": "", "lamp": [DAY, 0.75, 10.0, 0.6]}]}})
	k.sol_floor(r["poly"], 0.0)
	z.glass_sun("House", Transform3D(Basis.IDENTITY, Vector3(MID, 7.05, 13.6)), 1.5, 1.5, "gl_open", 70.0, Vector3(X0, 0, 13.6), Vector3(X1, 9.6, FRONT), {"k": 0.00045, "round": true, "mean": Color(1.0, 0.86, 0.66), "back_r": 8.0, "sat": 1.0})
	_hall(z, k)
	_wall(z, k)
	_stage(z, k)
	var P := {"house": [], "flats": [], "end": null, "walker": null, "shaft": null}
	for j in BOXES.size():
		(P["house"] as Array).append(_box(z, k, v2(BOXES[j][0], BOXES[j][1]), BOXES[j][2], j))
	_gallery(z, k, P)
	_end(z, k, P)
	_wheel(z, k, P)
	z.probe(Vector3(MID, 4.6, 18.6), Vector3(8.9, 10.4, 10.2), {"interior": true, "box": true, "off": Vector3(0, -2.2, 0.6)})
	z.probe(Vector3(MID, 4.6, 27.5), Vector3(8.9, 9.8, 7.2), {"interior": true, "box": true, "off": Vector3(0, -1.6, -2.6)})


# ------------------------------------------------------------------ the house
static func _hall(z: Node3D, k: Cd) -> void:
	# four pictures hung here, one a family, and all four were of her. One sees where
	for s: float in [-1.0, 1.0]:
		var x := X0 + 0.004 if s < 0.0 else X1 - 0.004
		for q: Array in [[17.05, 1.42, 2.05], [21.75, 1.60, 1.90 if s < 0.0 else 2.2]]:
			var zc: float = q[0]
			var hw: float = float(q[1]) * 0.5
			var y0 := 3.35
			var y1 := y0 + float(q[2])
			if s < 0.0:
				k.quad(PALE, Vector3(x, y0, zc + hw), Vector3(x, y0, zc - hw), Vector3(x, y1, zc - hw), Vector3(x, y1, zc + hw), Vector3.RIGHT)
			else:
				k.quad(PALE, Vector3(x, y0, zc - hw), Vector3(x, y0, zc + hw), Vector3(x, y1, zc + hw), Vector3(x, y1, zc - hw), Vector3.LEFT)
			k.tube("iron", PackedVector3Array([Vector3(x + s * 0.02, y1 + 0.32, zc), Vector3(x - s * 0.05, y1 + 0.34, zc)]), 0.007, 6, true)
	z.thing({"id": "harem.vision.walls", "p": Vector3(X0 + 0.2, 2.4, 17.05), "kind": "look", "reach": 4.0})
	# where he stood: two hollows in a stone
	var S := Cd.moved(Cd.rect2(-0.34, -0.32, 0.34, 0.32), v2(MID, PLACE))
	var feet: Array = []
	for s: float in [-1.0, 1.0]:
		var e := PackedVector2Array()
		for j in 28:
			var a := TAU * j / 28.0
			var toe := 1.0 + 0.16 * sin(a)      # (broader at the toes, which point to the stage)
			e.append(v2(MID + s * 0.105 + cos(a) * 0.052 * toe + s * 0.012 * sin(a), PLACE + 0.01 + sin(a) * 0.140))
		feet.append(e)
	for piece: PackedVector2Array in Rooms.cut(S, feet):
		k.flat("basp", piece, 0.014)
	k.band("beam.k", Cd.grow(S, 0.03, true) if Geometry2D.is_polygon_clockwise(S) else Cd.moved(Cd.rect2(-0.37, -0.35, 0.37, 0.35), v2(MID, PLACE)), S, 0.006)
	for e: PackedVector2Array in feet:
		var c := Vector2.ZERO
		for q in e:
			c += q / e.size()
		var rows: Array = []
		for i in 6:
			var t := i / 5.0
			var row := PackedVector3Array()
			for j in e.size() + 1:
				var q := c + (e[j % e.size()] - c) * lerpf(1.0, 0.02, t)
				row.append(Vector3(q.x, 0.014 - 0.021 * sin(t * PI * 0.5), q.y))
			rows.append(row)
		k.sheet("basp", rows, false, -1.0)
	k.tube("iron", PackedVector3Array([Vector3(MID, 9.60, PLACE), Vector3(MID, 7.95, PLACE)]), 0.008, 6)
	k.lathe_at("iron", v2(MID, PLACE), PackedVector2Array([v2(0.085, 7.60), v2(0.070, 7.80), v2(0.030, 7.92), v2(0.0, 7.95)]), 16)
	k.lathe_at("g.flame", v2(MID, PLACE), PackedVector2Array([v2(0.0, 7.66), v2(0.012, 7.68), v2(0.009, 7.72), v2(0.0, 7.76)]), 8)
	z.spot(Vector3(MID, 7.62, PLACE), Vector3(MID, 0.0, PLACE), WARM, 5.0, 9.5, 5.5, {"gi": 0.4, "fog": 0.25, "spec": 0.4, "shadow": true})
	z.thing({"id": "harem.vision.place", "p": Vector3(MID, 0.05, PLACE), "kind": "look", "reach": 1.7})


## a box to sit in, on its legs, its floor h over the hall's. Its front looks to the stage. Returns its lamp and how bright that is
static func _box(z: Node3D, k: Cd, c: Vector2, h: float, j: int) -> Array:
	const W := 0.64
	const D := 0.76
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
	var a := W - 0.036
	var b := D - 0.036
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			var p := v2(s * a, t * b)
			k.taper(DARK, Cd.moved(Cd.rect2(-0.024, -0.024, 0.024, 0.024), p), 0.02, Cd.moved(Cd.rect2(-0.036, -0.036, 0.036, 0.036), p), h - 0.06)
			k.lathe_at("iron", p, PackedVector2Array([v2(0.046, 0.0), v2(0.046, 0.014), v2(0.034, 0.030), v2(0.0, 0.030)]), 14)
			k.bx(DARK, p.x - 0.036, h, p.y - 0.036, p.x + 0.036, h + 2.04, p.y + 0.036, 0.005, "tb")
	if h > 0.8:      # tied with iron, or they would not stand
		for s: float in [-1.0, 1.0]:
			for q: Array in [[Vector3(s * a, 0.14, -b), Vector3(s * a, h - 0.14, b)], [Vector3(s * a, 0.14, b), Vector3(s * a, h - 0.14, -b)], [Vector3(-a, 0.14, s * b), Vector3(a, h - 0.14, s * b)], [Vector3(a, 0.14, s * b), Vector3(-a, h - 0.14, s * b)]]:
				k.tube("iron", PackedVector3Array(q), 0.0065, 6)
	k.bx(DARK, -W - 0.03, h - 0.07, -D - 0.03, W + 0.03, h, D + 0.03, 0.012, "")
	k.bx("gilt.2", -W - 0.036, h - 0.046, -D - 0.036, W + 0.036, h - 0.032, D + 0.036, 0.0, "tb")
	# breast-high it is inlaid; over that, on the two sides, a lattice; behind, where one gets in, a curtain
	for s: float in [-1.0, 1.0]:
		k.bx("lq.#21150e", s * a - 0.010, h + 0.05, -b + 0.036, s * a + 0.010, h + 0.84, b - 0.036, 0.0, "tb")
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * (a + 0.0102), 0.0, 0.0)))
		_line(k, -b + 0.10, h + 0.12, b - 0.10, h + 0.77)
		k.pop()
		k.bx(DARK, s * a - 0.030, h + 0.84, -b, s * a + 0.030, h + 0.90, b, 0.006, "")
		k.bx(DARK, s * a - 0.024, h, -b, s * a + 0.024, h + 0.05, b, 0.0, "b")
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * a, 0.0, 0.0)))
		k.skin("ja.k", -b, b, h + 0.90, h + 1.96, [], 0.0)
		k.pop()
		k.bx(DARK, s * a - 0.024, h + 1.95, -b, s * a + 0.024, h + 2.04, b, 0.0, "")
	k.bx("lq.#21150e", -a + 0.036, h + 0.05, b - 0.010, a - 0.036, h + 0.72, b + 0.010, 0.0, "tb")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, b + 0.0102)))
	_line(k, -a + 0.10, h + 0.12, a - 0.10, h + 0.65)
	k.pop()
	k.bx(DARK, -a, h + 0.72, b - 0.040, a, h + 0.78, b + 0.046, 0.008, "")
	k.bx(DARK, -a, h, b - 0.024, a, h + 0.05, b + 0.024, 0.0, "b")
	for t: float in [-b, b]:
		k.bx(DARK, -a, h + 1.95, t - 0.024, a, h + 2.04, t + 0.024, 0.0, "")
	var nm := "vis_curtain"
	if not k.has_part(nm):
		var p := k.piece(nm)
		Parts.cloth(p, WINE, 1.7, 1.90, 60, 6, func(u: float, v: float) -> Vector3:
			return Vector3((u - 0.5) * 1.10, 1.94 - v * 1.90, (0.020 + 0.012 * v) * sin(u * TAU * 8.5) + 0.008 * sin(u * 31.0 + v * 2.0)), true, true)
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(0.0, h, -b + 0.02)))
	nm = "vis_side"
	if not k.has_part(nm):      # (and one at the front, drawn aside)
		var p := k.piece(nm)
		Parts.cloth(p, WINE, 0.9, 1.18, 34, 8, func(u: float, v: float) -> Vector3:
			var pull := 1.0 - 0.45 * sin(PI * minf(v * 1.15, 1.0))
			return Vector3(0.02 + u * 0.24 * pull, 1.95 - v * 1.17, 0.026 * sin(u * TAU * 4.5) + 0.01 * v), true, true)
		p.tube("gilt.2", PackedVector3Array([Vector3(0.0, 1.38, -0.02), Vector3(0.10, 1.36, 0.045), Vector3(0.19, 1.39, 0.0)]), 0.007, 6)
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(-a + 0.03, h, b)))
	# its roof: four curved sides, thin at the eaves
	k.bx(DARK, -W - 0.09, h + 2.04, -D - 0.09, W + 0.09, h + 2.085, D + 0.09, 0.012, "")
	k.bx("gilt.2", -W - 0.095, h + 2.055, -D - 0.095, W + 0.095, h + 2.067, D + 0.095, 0.0, "tb")
	var L: Array = []
	for q: Array in [[0.98, 0.0], [0.78, 0.085], [0.58, 0.20], [0.40, 0.35], [0.25, 0.54], [0.13, 0.76], [0.055, 1.0]]:
		L.append([Cd.rect2(-(W + 0.08) * float(q[0]), -(D + 0.08) * float(q[0]), (W + 0.08) * float(q[0]), (D + 0.08) * float(q[0])), h + 2.085 + float(q[1]) * 0.95])
	k.loft("lq.#1f1510", L, false, {"top": true})
	k.lathe_at("gilt.2", Vector2.ZERO, PackedVector2Array([v2(0.030, h + 3.03), v2(0.034, h + 3.05), v2(0.014, h + 3.08), v2(0.026, h + 3.12), v2(0.026, h + 3.14), v2(0.008, h + 3.18), v2(0.0, h + 3.30)]), 12)
	# in it
	k.bx(DARK, -0.52, h, -0.58, 0.52, h + 0.40, -0.10, 0.01, "b")
	for s: float in [-0.25, 0.25]:
		k.put(Parts.cushion(k, WINE, 0.47, 0.44, 0.09, "gilt.2"), Transform3D(Basis.IDENTITY, Vector3(s, h + 0.40, -0.34)))
	k.put(_lamp(k), Transform3D(Basis.IDENTITY, Vector3(0.0, h + 1.96, 0.05)))
	if h > 0.8:
		var lean := 0.26 * h
		k.put(Craft.ladder(k, h, lean), Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.0, -D - 0.03 - lean)))
	else:
		k.bx("smok.w", -0.34, 0.0, -D - 0.40, 0.34, 0.27, -D - 0.06, 0.012, "b")
	k.sol_box(-W - 0.04, 0.0, -D - 0.06, W + 0.04, h + 2.2, D + 0.06)
	k.pop()
	z.thing({"id": "harem.vision.box.%d" % (j + 1), "p": Vector3(c.x, minf(h + 0.6, 1.8), c.y), "kind": "look", "reach": 2.4})
	var e: float = [1.15, 1.10, 1.25, 1.15][j]
	return [z.omni(Vector3(c.x, h + 1.50, c.y + 0.05), WARM, e, 9.5, {"shadow": true, "cube": true, "size": 0.012, "gi": 1.3, "fog": 0.4, "bias": 0.02}), e]


## a thin line of gold round a panel that faces +z
static func _line(k: Cd, x0: float, y0: float, x1: float, y1: float) -> void:
	const W := 0.006
	for q: Array in [[x0, y0, x1, y0 + W], [x0, y1 - W, x1, y1], [x0, y0 + W, x0 + W, y1 - W], [x1 - W, y0 + W, x1, y1 - W]]:
		k.bx("gilt.2", q[0], q[1], 0.0, q[2], q[3], 0.0022, 0.0, "n")


## a dish of oil on three chains
static func _lamp(k: Cd) -> String:
	var nm := "vis_lamp"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.shadeless(nm)
	k.shadeless(nm)
	p.lathe("bron", PackedVector2Array([v2(0.0, -0.545), v2(0.022, -0.540), v2(0.050, -0.515), v2(0.062, -0.485), v2(0.058, -0.483), v2(0.045, -0.508), v2(0.0, -0.520)]), 20)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, -0.505), v2(0.010, -0.492), v2(0.009, -0.470), v2(0.0, -0.440)]), 10)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("bron", PackedVector3Array([Vector3(cos(a) * 0.060, -0.485, sin(a) * 0.060), Vector3(0, -0.16, 0)]), 0.0022, 4)
	p.tube("bron", PackedVector3Array([Vector3(0, -0.17, 0), Vector3.ZERO]), 0.003, 4)
	return nm


# ------------------------------------------------------------------ the wall with the first arch in it
static func _wall(z: Node3D, k: Cd) -> void:
	# in its own frame: x from east to west, the gallery's middle at 4.3
	var hole := Cd.moved(arch(), v2(4.3, EYE))
	var door := {"s": 0.50, "w": 0.90, "h": 2.10, "head": "flat", "orders": [[0.05, -0.02, "beam.k"]], "rev": "beam.k", "deep": 0.40, "sill": "beam.k"}
	var fr := Cd.wall_frame(v2(X0, FRONT), v2(X1, FRONT), v2(MID, 18.0), 0.0)
	const A := 1.10      # the carved part runs from here
	const B := 7.50
	k.push(fr)
	k.skin("smok.w", 0.0, A, 0.17, 2.46, [Cd.hole(door)])
	k.skin("smok.w", B, 8.6, 0.17, 2.46)
	k.skin("smok.w", A, B, 0.17, DECK)
	k.bx("beam.k", 1.0, 0.0, 0.0, 8.6, 0.17, 0.03, 0.0, "nb")
	for q: Array in [[0.0, A], [B, 8.6]]:
		k.bx("beam.k", q[0], 2.46, 0.0, q[1], 2.54, 0.03, 0.0, "n")
		k.skin(SOOT, q[0], q[1], 2.54, 10.0)
	k.skin(SOOT, A, B, 8.05, 10.0)
	k.opening(door)
	k.skin(FACE, A, B, DECK, 7.35, [hole], 0.03)
	k.bx("beam.k", A, DECK - 0.05, 0.0, B, DECK, 0.075, 0.01, "n")
	for q: Array in [[A - 0.12, A], [B, B + 0.12]]:
		k.bx("beam.k", q[0], DECK - 0.05, 0.0, q[1], 8.05, 0.075, 0.012, "n")
	k.bx("blkw", A, 7.35, 0.0, B, 8.05, 0.045, 0.0, "n")
	k.frieze("ink.k", ["vision"], A + 0.05, B - A - 0.10, 7.49, 0.42, 0.050, {"gold": "gilt.2"})
	k.bx("beam.k", A - 0.16, 8.05, 0.0, B + 0.16, 8.17, 0.16, 0.02, "n")
	_edge(k, hole, 0.03)
	k.rule("blkw", Cd.up3(hole, -0.40), Cd.up3(hole, 0.03), 1.0)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(8.6, 0.0, -0.40)))      # from behind it is laths and canvas
	var rev := PackedVector2Array()
	for q in hole:
		rev.append(v2(8.6 - q.x, q.y))
	k.skin("bu.#6d6250", 0.0, 8.6, 0.0, 10.0, [rev, Cd.moved(Cd.rect2(-0.45, 0.0, 0.45, 2.10), v2(8.6 - 0.50, 0.0))])
	for x: float in [0.06, 1.25, 7.35]:
		k.bx("willow", x - 0.05, 0.0, 0.0, x + 0.05, 10.0, 0.06, 0.006, "n")
	for y: float in [7.2, 8.7]:
		k.bx("willow", 0.0, y, 0.0, 8.6, y + 0.10, 0.045, 0.006, "n")
	k.pop()
	k.pop()
	k.sol_box(X1 - 0.05, 0.0, FRONT, X1, 3.0, BACK)
	k.sol_box(X0, 0.0, FRONT, X1 - 0.95, 3.0, BACK)
	k.sol_box(X1 - 0.95, 2.10, FRONT, X1 - 0.05, 3.0, BACK)
	# along the foot nine lamps, behind a board
	k.bx("blkw", MID - 2.42, rake(FRONT + 0.05) - 0.03, FRONT + 0.035, MID + 2.42, rake(FRONT + 0.05) + 0.150, FRONT + 0.060, 0.006, "b")
	for j in 9:
		k.push(Transform3D(Basis.IDENTITY, Vector3(MID + (j - 4) * 0.56, rake(FRONT + 0.14), FRONT + 0.14)))
		k.lathe("bron", PackedVector2Array([v2(0.052, 0.0), v2(0.058, 0.030), v2(0.054, 0.052), v2(0.050, 0.050), v2(0.050, 0.044), v2(0.0, 0.044)]), 16)
		k.lathe("g.flame", PackedVector2Array([v2(0.0, 0.055), v2(0.009, 0.068), v2(0.007, 0.090), v2(0.0, 0.118)]), 8)
		k.pop()
	z.area(Vector3(MID, 1.12, FRONT + 0.34), Vector3(0, 0.62, 1.0), 4.7, 0.10, WARM, 2.6, 5.5, {"gi": 0.8, "fog": 0.3, "spec": 0.4})
	z.thing({"id": "harem.vision.arches", "p": Vector3(MID, 3.4, FRONT), "kind": "look", "reach": 8.0})


## the lines round an arch: a lip of old gold, a black hollow, a thread of gold
static func _edge(k: Cd, line: PackedVector2Array, at := 0.0, all := true) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, at)))
	k.mould("gilt.2", line, Cd.prof_flat(0.0, 0.050, 0.040, 0.012), false)
	if all:
		k.mould("blkw", Cd.grow(line, 0.050, false), Cd.prof_flat(0.0, 0.100, 0.014, 0.004), false)
		k.mould("gilt.2", Cd.grow(line, 0.150, false), Cd.prof_flat(0.0, 0.018, 0.026, 0.005), false)
	k.pop()


# ------------------------------------------------------------------ the stage without its gallery
static func _stage(z: Node3D, k: Cd) -> void:
	var up := Vector3(0, 1.0, -(EYE - DECK) / (V - NEAR)).normalized()
	var at := func(x: float, zz: float) -> Vector3: return Vector3(x, rake(zz), zz)
	var run := func(u: float, zz: float) -> Vector3: return Vector3(MID + u * part(zz), rake(zz), zz)
	# the boards of the gallery run together at its end; round them, where nobody was meant to look, it is any floor
	const N := 14
	const U := 3.30
	for j in N:
		var a := lerpf(-U, U, float(j) / N)
		var b := lerpf(-U, U, float(j + 1) / N)
		k.quad("blkw", run.call(a + 0.006, FRONT), run.call(a + 0.006, 30.9), run.call(b - 0.006, 30.9), run.call(b - 0.006, FRONT), up)
	k.quad("void", (run.call(-U, FRONT) as Vector3) - up * 0.004, (run.call(-U, 30.9) as Vector3) - up * 0.004, (run.call(U, 30.9) as Vector3) - up * 0.004, (run.call(U, FRONT) as Vector3) - up * 0.004, up)
	k.quad("smok.w", at.call(X0, BACK), at.call(X0, Z1), run.call(-U, Z1), run.call(-U, BACK), up)
	k.quad("smok.w", run.call(U, BACK), run.call(U, Z1), at.call(PIT, Z1), at.call(PIT, BACK), up)
	k.quad("smok.w", at.call(PIT, TOP), at.call(PIT, Z1), at.call(X1, Z1), at.call(X1, TOP), up)
	for q: Array in [[-0.56, 0.56, WINE.replace("vt.", "rp."), 0.006], [-0.51, -0.49, "rp.#8a6c3a", 0.009], [0.49, 0.51, "rp.#8a6c3a", 0.009]]:      # a runner, all the way to her
		k.quad(q[2], (run.call(q[0], FRONT + 0.55) as Vector3) + up * float(q[3]), (run.call(q[0], 30.71) as Vector3) + up * float(q[3]), (run.call(q[1], 30.71) as Vector3) + up * float(q[3]), (run.call(q[1], FRONT + 0.55) as Vector3) + up * float(q[3]), up)
	k.quad("smok.w", Vector3(PIT, 0.0, BACK), Vector3(PIT, 0.0, TOP), Vector3(PIT, rake(TOP), TOP), Vector3(PIT, rake(BACK), BACK), Vector3.RIGHT)
	for q: Array in [[X0, PIT, BACK - 0.4], [PIT, X1, TOP]]:
		var pts := PackedVector3Array()
		for x: float in [q[0], q[1]]:
			for zz: float in [q[2], Z1]:
				pts.append(Vector3(x, 0.0, zz))
				pts.append(Vector3(x, rake(zz), zz))
		k.sol_hull(pts)
	Sets.flight(z, Vector3((PIT + X1) * 0.5, rake(TOP), TOP), v2(0, -1), X1 - PIT - 0.06, rake(TOP), 1.75, {"key": "smok.w", "nose": "beam.k"})
	# black cloth on every wall
	k.quad("bu.#120f0d", Vector3(X0 + 0.03, 0.0, Z1), Vector3(X0 + 0.03, 0.0, BACK), Vector3(X0 + 0.03, 9.5, BACK), Vector3(X0 + 0.03, 9.5, Z1), Vector3.RIGHT)
	k.quad("bu.#120f0d", Vector3(X1 - 0.03, 0.0, BACK), Vector3(X1 - 0.03, 0.0, Z1), Vector3(X1 - 0.03, 9.5, Z1), Vector3(X1 - 0.03, 9.5, BACK), Vector3.LEFT)
	k.quad("bu.#120f0d", Vector3(X1, 0.0, Z1 - 0.03), Vector3(X0, 0.0, Z1 - 0.03), Vector3(X0, 9.5, Z1 - 0.03), Vector3(X1, 9.5, Z1 - 0.03), Vector3.FORWARD)
	# a lamp for whoever has to find the way behind it
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.03, 2.75, 28.6)))
	k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D.IDENTITY)
	k.pop()
	z.omni(Vector3(X1 - 0.45, 2.85, 28.6), WARM, 0.34, 4.2, {"gi": 0.6, "fog": 0.3})


# ------------------------------------------------------------------ the gallery
## arch n as it stands in its own measure (the eye at 0, the house at +z)
static func _flat(b: Cd, n: int, rod: bool) -> void:
	var a := arch()
	var zz := PLACE + real(far_of(n))
	var s := part(zz)
	var ratio := far_of(n) / far_of(n - 1)
	var hw := minf(3.26 / s, WIDE * 0.5 * ratio * 1.12 + 0.30)      # as broad and as high as it takes to hide what is behind the one before it
	var top := (TALL + DECK - EYE) * ratio * 1.08 + 0.25
	var foot := DECK - EYE
	var poly := PackedVector2Array([v2(-hw, foot), v2(-hw, top), v2(hw, top), v2(hw, foot)])
	for i in range(a.size() - 1, -1, -1):
		poly.append(a[i])
	b.plate(FACE, poly, 0.0)
	b.plate("bu.#6d6250", poly, -0.05, {"back": true})
	b.rule("blkw", Cd.up3(a, -0.05), Cd.up3(a, 0.0), 1.0)
	_edge(b, a, 0.0, n < 16)
	for x: float in [-hw, hw]:
		b.quad("willow", Vector3(x, foot, 0.0 if x > 0.0 else -0.05), Vector3(x, foot, -0.05 if x > 0.0 else 0.0), Vector3(x, top, -0.05 if x > 0.0 else 0.0), Vector3(x, top, 0.0 if x > 0.0 else -0.05), Vector3(signf(x), 0, 0))
	for x: float in [-hw + 0.10, hw - 0.10]:      # the laths it is nailed to
		b.bx("willow", x - 0.05, foot, -0.09, x + 0.05, top, -0.05, 0.0, "s")
	for y: float in [top - 0.16]:
		b.bx("willow", -hw, y - 0.05, -0.09, hw, y + 0.05, -0.05, 0.0, "s")
	if rod:
		var y1 := minf((SHAFT.y - EYE) / s, top - 0.30)
		b.tube("willow", PackedVector3Array([Vector3(hw - 0.04, y1, -0.07), Vector3((MID - SHAFT.x) / s - 0.06 / s, (SHAFT.y - EYE) / s, -0.07)]), 0.008 / s, 6)


static func _gallery(z: Node3D, k: Cd, P: Dictionary) -> void:
	for n in range(1, MANY + 1):
		var xf := place_of(n)
		if n <= LOOSE:
			var b := Cd.new()
			_flat(b, n, true)
			(P["flats"] as Array).append([z.mover("Arch%d" % n, b, xf, false), xf, part(xf.origin.z)])
		else:
			k.push(xf)
			_flat(k, n, true)
			k.pop()
		if n < 9:      # what they hang from
			var s := part(xf.origin.z)
			for u: float in [-1.0, 1.0]:
				k.tube("rope", PackedVector3Array([Vector3(MID + u * 2.3 * s, EYE + s * 5.6, xf.origin.z + 0.05), Vector3(MID + u * 2.3 * s, 9.6, xf.origin.z + 0.05)]), 0.007, 5)
	# the shaft that moves them: on it a wheel for each, a little out of true, and each a little later than the one before
	var w := Cd.new()
	w.tube("iron", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0, 6.7)]), 0.020, 10, true)
	for n in range(1, MANY + 1):
		var zz := place_of(n).origin.z + 0.03 - BACK
		var s := part(zz + BACK)
		var a := 0.45 * n
		var rr := 0.030 + 0.12 * s
		w.tube("wal", PackedVector3Array([Vector3(cos(a) * rr * 0.35, sin(a) * rr * 0.35, zz - 0.014 * (0.3 + s)), Vector3(cos(a) * rr * 0.35, sin(a) * rr * 0.35, zz + 0.014 * (0.3 + s))]), rr, 20, true)
	P["shaft"] = z.mover("Shaft", w, Transform3D(Basis.IDENTITY, Vector3(SHAFT.x, SHAFT.y, BACK)), false)
	for zz: float in [24.25, 27.30, 30.65]:
		k.bx("iron", X0 + 0.02, SHAFT.y - 0.05, zz - 0.02, SHAFT.x + 0.03, SHAFT.y - 0.02, zz + 0.02, 0.0, "")
		k.bx("iron", SHAFT.x - 0.03, SHAFT.y - 0.05, zz - 0.02, SHAFT.x + 0.03, SHAFT.y + 0.02, zz + 0.02, 0.004, "")
	# behind each of the first arches a lamp at either side: it lights the next one's face, and nobody sees it
	for q: Array in [[24.10, 3.45, 26.4, 9.0, 6.0], [25.42, 2.75, 27.5, 5.4, 4.4], [26.42, 2.20, 28.3, 3.4, 3.4], [27.55, 1.55, 29.2, 1.7, 2.5]]:
		var s := part(q[0])
		for u: float in [-1.0, 1.0]:
			z.spot(Vector3(MID + u * float(q[1]), EYE + 1.1 * s, q[0]), Vector3(MID - u * 0.6 * s, EYE + 2.6 * s, q[2]), WARM, q[3], q[4], 60.0, {"gi": 0.5, "fog": 0.2, "spec": 0.5, "nogi": float(q[0]) > 26.0})
	var walker: Light3D = z.omni(Vector3(MID, 4.0, 24.6), Color(1.0, 0.82, 0.56), 0.01, 6.0, {"live": true, "nogi": true, "fog": 0.5, "spec": 0.6, "name": "Walker"})
	walker.visible = false
	P["walker"] = walker


## the end of it: a pane that is never dark, and she
static func _end(z: Node3D, k: Cd, P: Dictionary) -> void:
	var zz := 30.74      # (a hand's breadth behind the last arch: from the side, behind the scenes, one can see her in the gap)
	var s := part(zz)
	var foot := rake(zz) - EYE
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(MID, EYE, zz)))
	k.skin("blkw", -0.66, 0.66, foot - 0.02, 1.00, [Cd.scaled(arch(), s)])
	k.quad("sy.#e9d3a6", Vector3(-0.42, foot, -0.03), Vector3(0.42, foot, -0.03), Vector3(0.42, 0.82, -0.03), Vector3(-0.42, 0.82, -0.03), Vector3.BACK)
	for q: Array in [[-0.66, -0.64], [0.64, 0.66]]:
		k.bx("blkw", q[0], foot - 0.05, -0.36, q[1], 1.00, 0.0, 0.0, "b")
	k.bx("blkw", -0.66, 0.98, -0.36, 0.66, 1.00, 0.0, 0.0, "")
	k.pop()
	k.sol_box(MID - 0.67, rake(zz) - 0.1, zz, MID + 0.67, 2.7, Z1)
	k.put(_damsel(k), Transform3D(Basis(Vector3.UP, PI + 0.10) * Basis.from_scale(Vector3.ONE * 0.110), Vector3(MID, rake(30.62), 30.62)))
	P["end"] = z.omni(Vector3(MID + 0.10, EYE + 0.13, 30.55), Color(1.0, 0.86, 0.62), 0.10, 1.7, {"live": true, "nogi": true, "spec": 0.4, "fog": 0.2})
	z.thing({"id": "harem.vision.damsel", "p": Vector3(MID, 1.68, 30.62), "kind": "look", "reach": 2.4})
	z.thing({"id": "harem.vision.strings", "p": Vector3(MID - 0.05, 1.56, 30.60), "kind": "look", "reach": 2.0})


## as large as life; it is put there at an eighth. She is carved as far as anybody would ever see her: from behind. The rest is still the log
static func _damsel(k: Cd) -> String:
	var nm := "vis_damsel"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var L: Array = []
	var side := PackedVector2Array()
	var other := PackedVector2Array()
	for q: Array in [[0.0, 0.30, 0.25], [0.05, 0.29, 0.245], [0.30, 0.245, 0.21], [0.60, 0.200, 0.175], [0.85, 0.165, 0.150], [0.99, 0.150, 0.138], [1.12, 0.165, 0.145], [1.25, 0.192, 0.135], [1.31, 0.185, 0.125], [1.36, 0.140, 0.112], [1.41, 0.105, 0.105], [1.47, 0.098, 0.112], [1.55, 0.103, 0.118], [1.62, 0.090, 0.104], [1.67, 0.056, 0.066], [1.695, 0.012, 0.014]]:
		var o := PackedVector2Array()
		for j in 25:
			var a := PI * j / 24.0
			o.append(v2(cos(a) * float(q[1]), sin(a) * float(q[2]) * (1.0 + 0.05 * sin(a * 14.0) * smoothstep(1.0, 0.0, float(q[0])))))
		L.append([o, q[0]])
		side.append(v2(-float(q[1]), q[0]))
		other.append(v2(float(q[1]), q[0]))
	p.loft("jet", L, true, {"top": true})
	other.reverse()
	side.append_array(other)
	p.plate("plank", side, -0.004, {"back": true})
	# what she has under her arm
	p.push(Transform3D(Basis(Vector3.BACK, -0.38), Vector3(0.19, 0.96, 0.02)))
	p.plate("jet", PackedVector2Array([v2(-0.16, -0.13), v2(-0.05, 0.15), v2(0.36, 0.11), v2(0.46, -0.13)]), 0.02)
	p.plate("jet", PackedVector2Array([v2(-0.16, -0.13), v2(-0.05, 0.15), v2(0.36, 0.11), v2(0.46, -0.13)]), -0.02, {"back": true})
	for j in 8:      # its strings: silk, and the only thing about her that is new
		p.tube("silv", PackedVector3Array([Vector3(-0.115 + 0.006 * j, -0.105 + 0.029 * j, 0.027), Vector3(0.425 - 0.010 * j, -0.105 + 0.024 * j, 0.027)]), 0.0042, 4)
	p.pop()
	p.tube("jet", PackedVector3Array([Vector3(0.17, 1.26, 0.01), Vector3(0.27, 1.05, 0.05), Vector3(0.22, 0.86, 0.05)]), [0.045, 0.038, 0.028], 10, true)
	return nm


# ------------------------------------------------------------------ the wheel, and what it sets going
static func _wheel(z: Node3D, k: Cd, P: Dictionary) -> void:
	var c := Vector3(-20.45, 1.18, 23.30)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x, 0.0, FRONT)))      # (+z into the house)
	k.lathe_z("iron", Vector3(0, c.y, 0.0), 0.13, 0.05, 20)
	k.bx("beam.k", -0.09, 0.0, 0.0, 0.09, c.y + 0.30, 0.045, 0.01, "nb")
	k.pop()
	var w := Cd.new()
	w.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	var hoop := PackedVector3Array()
	for i in 41:
		hoop.append(Vector3(cos(TAU * i / 40.0) * 0.42, sin(TAU * i / 40.0) * 0.42, 0.0))
	w.tube("wal", hoop, 0.026, 10)
	for i in 6:
		var a := TAU * i / 6.0
		w.tube("wal", PackedVector3Array([Vector3(cos(a) * 0.05, sin(a) * 0.05, 0.0), Vector3(cos(a) * 0.41, sin(a) * 0.41, 0.0)]), [0.018, 0.012], 8)
	w.lathe_z("iron", Vector3(0, 0, -0.04), 0.075, 0.08, 18)
	w.tube("iron", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0, -0.32)]), 0.022, 8, true)
	w.tube("iron", PackedVector3Array([Vector3(0.42, 0, 0.0), Vector3(0.42, 0, 0.17)]), 0.010, 8, true)
	w.tube("wal", PackedVector3Array([Vector3(0.42, 0, 0.05), Vector3(0.42, 0, 0.11), Vector3(0.42, 0, 0.17)]), [0.018, 0.024, 0.019], 10, true)
	w.pop()
	var wheel: Node3D = z.mover("Wheel", w, Transform3D(Basis.IDENTITY, c), false)
	k.sol_box(c.x - 0.3, 0.0, 23.1, c.x + 0.3, 1.5, FRONT)
	const GOES := 3.6      # seconds before the light sets out
	const SPEED := 3.7     # metres a second, as it looks
	var last := far_of(MANY)
	var there := GOES + (last - NEAR) / SPEED
	var over_ := there + 6.6
	var st := {"t": -1.0, "roll": 0.0, "played": 0}
	var walker: Light3D = P["walker"]
	var end: Light3D = P["end"]
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		var t := float(st["t"]) + dt
		st["t"] = t
		wheel.rotation.z = TAU * 1.5 * smoothstep(0.0, 3.0, t)
		var low := 1.0 - 0.93 * smoothstep(0.4, 3.4, t) + 0.93 * smoothstep(over_ + 2.4, over_ + 6.4, t)
		for q: Array in P["house"]:
			(q[0] as Light3D).light_energy = float(q[1]) * low
		var run := smoothstep(1.2, 4.0, t) * (1.0 - smoothstep(there + 1.0, there + 4.0, t))
		st["roll"] = float(st["roll"]) + dt * run
		var roll: float = float(st["roll"]) * TAU / 5.4
		(P["shaft"] as Node3D).rotation.z = roll
		var flats: Array = P["flats"]
		for i in flats.size():
			var q: Array = flats[i]
			var xf: Transform3D = q[1]
			var s: float = q[2]
			(q[0] as Node3D).transform = Transform3D(xf.basis, xf.origin + Vector3(0, 0, 0.16 * s * (sin(roll - 0.45 * (i + 1)) + sin(0.45 * (i + 1)))))      # (it begins where it hung)
		var far := NEAR + 1.4 + SPEED * maxf(0.0, t - GOES)
		walker.visible = t > GOES - 0.6 and far < last + 8.0
		if walker.visible:
			var zz := PLACE + real(far)
			var s := part(zz)
			walker.position = Vector3(MID + 0.25 * s * sin(t * 1.1), EYE + 4.7 * s, zz)
			walker.omni_range = 6.4 * s + 0.25
			walker.light_energy = 3.4 * s * smoothstep(GOES - 0.6, GOES + 0.8, t) * (1.0 - smoothstep(last, last + 8.0, far))
		end.light_energy = 0.10 + 0.55 * smoothstep(there - 0.8, there + 0.6, t) * (1.0 - smoothstep(over_ - 1.6, over_ - 0.6, t))
		if int(st["played"]) < 3 and t > there + 0.7 + 1.55 * int(st["played"]):
			st["played"] = int(st["played"]) + 1
			if z.host != null:
				z.host.sound("dulcimer", z.to_global(Vector3(MID, 1.8, 30.4)), 0.8)
		if t > over_ + 6.6:
			st["t"] = -1.0
			for q: Array in flats:
				(q[0] as Node3D).transform = q[1])
	z.use(Vector3(c.x, 1.18, 22.95), "Turn the wheel", func() -> bool:
		if float(st["t"]) >= 0.0:
			return false
		st["t"] = 0.0
		st["roll"] = 0.0
		st["played"] = 0
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(c), 0.9)
		return true, {"reach": 2.4, "sub": "and stand on the stone"})
	z.set_meta("vision", st)      # (the drawings and the pictures can start it)
	z.thing({"id": "harem.vision.crank", "p": c, "kind": "use", "reach": 3.0})
