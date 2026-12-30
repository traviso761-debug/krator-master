extends RefCounted
## THE HOUSEHOLD from without (2026-12-24, written anew 2026-12-25). A long house of rose red lime that tells nobody anything. Toward the Night Garden there are eleven bays of
## dark timber in a row, all alike, and nothing else; and by night somebody goes by behind them with a lamp, always the same way *(p)*. (In the plan there is no passage
## there: the wall is one pace and a half thick and there is a school on its other side.)
## In the court every house looks at every other from under one veranda of thin walnut posts. Over the arch of the salon the white wall is full of small deep holes, in
## rows that spread as the feathers of a tail do: one sees it from behind. On the salon's roof a copper cowl now and then turns a little, also when there is no wind.
## The winter garden lies under its leaf; behind the lodge are thirty salt pans, stepped, as they are on the high plain, which have so far given nothing, since it rains here.
## Axes: the household's own (cd_z_harem.gd), set down at AT; what Shell draws is given in the citadel's (`box`, `up`).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const Court := preload("res://citadel/cd_harem_court.gd")
const Family := preload("res://citadel/cd_harem_consorts.gd")
const Obscura := preload("res://citadel/cd_obscura.gd")

const AT := Vector3(-181.0, 0.9, 72.0)
const G := -0.30                                      # the houses' feet
const LOW := 5.90                                     # the consorts', the lodge's, the princes' tops
const LONG := 7.90                                    # the school's and the night room's
const HALL := 11.50
const FACE := 21.0                                    # the front to the garden
const BAY := 3.55                                     # the bays' floors
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.76, 0.48)
const STONE := "cu.#8b8475"
const SLATE := "cu.sl"
const WOOD := "wal.o"
const LIME := "pt.#bd7364"      # (rose, as the women's houses are everywhere in the Vale)
const HOUSE := {"lean": 0.03, "foot": [["poly", 0.95, 0.07]], "body": LIME, "frieze": {"key": "pt.#0f4a38", "h": 0.50, "disc": 0.0, "line": "pt.cm", "end": "pt.cm"}, "cap": "cu.sl", "crest": ""}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func box(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Cd.rect2(x0 + AT.x, z0 + AT.z, x1 + AT.x, z1 + AT.z)


static func up(y: float) -> float:
	return y + AT.y


## a wall's frame in the household's own axes: from (x0, z0) to (x1, z1), looking toward (nx, nz)
static func _on(k: Cd, x0: float, z0: float, x1: float, z1: float, nx: float, nz: float, y: float) -> float:
	return k.on_wall(v2(x0, z0), v2(x1, z1), v2(x0 + x1, z0 + z1) * 0.5 + v2(nx, nz) * 30.0, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	_low(z, k)
	_long(z, k)
	_salon(z, k)
	_theatre(z, k)
	k.push(Transform3D(Basis.IDENTITY, AT))
	_veranda(z, k)
	_golden(k)
	_winter(z, k)
	_pans(z, k)
	_yard(z, k)
	k.pop()
	_cowl(z)
	_bank(z, k)
	_council(z, k)


# ------------------------------------------------------------------ the low houses round the court
static func _door(x: float, w: float, h: float, deep := 0.73, head := "persian") -> Dictionary:
	return {"x": x, "y": -G, "w": w, "h": h, "head": head, "n": 12, "orders": [[0.17, -0.05, STONE], [0.05, 0.02, WOOD]], "rev": LIME, "deep": deep, "door": true, "shut": false, "sill": SLATE}


## a window that stands open: its pane of oiled paper is there for whoever looks from without; from within there is none
static func _pane(x: float, y: float, w: float, h: float, head := "trap") -> Dictionary:
	return {"x": x, "y": y - G, "w": w, "h": h, "head": head, "n": 10, "orders": [[0.13, -0.03, "pt.cm"], [0.045, 0.03, WOOD]], "rev": LIME, "deep": 0.62, "fill_d": 0.30, "shut": true, "glow": "win"}


static func _low(z: Node3D, k: Cd) -> void:
	Shell.block(z, box(-11.65, -25.35, 3.65, -12.0), up(G), up(LOW), HOUSE, {2: [_door(-2.5, 1.4, 2.4), _door(6.4, 1.4, 2.4), _pane(-5.3, 1.15, 1.3, 1.9), _pane(0.1, 1.15, 1.3, 1.9), _pane(4.6, 1.15, 1.0, 1.9)]},
		{"behind": false, "gold": "", "skip": [0, 1], "roof": LIME, "hole": Cd.moved(Cd.ring(32, 0.90), v2(AT.x + 3.54, AT.z - 19.0))})
	var L2 := PackedVector2Array([v2(3.65, -25.35), v2(20.6, -25.35), v2(20.6, -12.7), v2(9.0, -12.7), v2(9.0, -12.0), v2(3.65, -12.0)])
	for i in L2.size():
		L2[i] += v2(AT.x, AT.z)
	Shell.block(z, L2, up(G), up(LOW), HOUSE, {1: [{"x": -0.025, "y": 0.0, "w": 5.1, "h": 4.3, "head": "flat", "bare": true, "door": true}], 4: [_door(1.275, 2.4, 3.2)]}, {"behind": false, "gold": "", "skip": [2, 3, 5], "roof": LIME})
	Shell.block(z, box(-21.55, -12.7, -11.0, 12.9), up(G), up(LOW), HOUSE, {1: [_door(0.1, 1.2, 2.4, 0.73, "flat"), _pane(-6.7, 1.25, 1.5, 1.7, "round"), _pane(6.9, 1.25, 1.5, 1.7, "round")]}, {"behind": false, "gold": "", "skip": [2], "roof": LIME})
	k.push(Transform3D(Basis.IDENTITY, AT))
	# the second consort's bed has a hole in its roof ...
	var c := v2(3.54, -19.0)
	k.lathe_at(LIME, c, PackedVector2Array([v2(1.02, 5.28), v2(1.00, 6.30)]), 40)
	k.lathe_at(SLATE, c, PackedVector2Array([v2(1.00, 6.28), v2(1.07, 6.30), v2(1.07, 6.38), v2(0.74, 6.41), v2(0.74, 6.32)]), 40)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(c.x, 6.36, c.y)))
	k.plate("gl.frost", Cd.ring(40, 0.75), 0.0, {"pic": true})
	k.pop()
	k.sol_cyl(Vector3(c.x, 5.2, c.y), 1.02, 1.2)
	# ... and since it has been heard of on the other side there is a circle on that roof too, drawn with a string, and a heap of bricks
	c = v2(-9.64, -19.0)
	k.band("pt.#2b241d", Cd.moved(Cd.ring(56, 1.015), c), Cd.moved(Cd.ring(56, 1.0), c), 5.304, true)
	for i in 21:
		var lay := i / 7
		k.push(Transform3D(Basis(Vector3.UP, 0.03 * sin(i * 3.7) + (PI * 0.5 if lay % 2 else 0.0)), Vector3(-7.7, 5.30 + 0.072 * lay, -20.6)))
		var j := i % 7
		k.bx("brkr", -0.44 + 0.126 * j, 0.0, -0.44, -0.44 + 0.126 * j + 0.118, 0.068, 0.0 if j % 3 else -0.18, 0.004, "b")
		k.pop()
	k.pop()
	Roofs.life(z, Rect2(AT.x + 5.0, AT.z - 24.8, 15.0, 11.6), up(LOW - 0.6), 31, {"fill": 0.42, "kinds": ["line", "line", "pots", "dry", "cist"], "hatch": true})
	z.thing({"id": "harem.front.circle", "p": AT + Vector3(-9.64, 5.4, -19.0), "kind": "look", "reach": 14.0})


# ------------------------------------------------------------------ one veranda round the court
const PX := [-9.55, 7.55]                              # its posts stand just outside the gardens' kerbs ...
const PZ := [-8.75, 8.75]
const HIGH_ := 3.98                                   # ... it leans on the walls at this height
const EAVE := 3.16                                    # and here on the posts

static func _veranda(z: Node3D, k: Cd) -> void:
	var W := [v2(-11.0, -12.0), v2(9.0, -12.0), v2(9.0, 12.0), v2(-11.0, 12.0)]
	var P := [v2(PX[0], PZ[0]), v2(PX[1], PZ[0]), v2(PX[1], PZ[1]), v2(PX[0], PZ[1])]
	var slope := HIGH_ - EAVE
	var over := 0.14                                    # (the eaves go on beyond the posts by a seventh of the way)
	for j in 4:
		var wa: Vector2 = W[j]
		var wb: Vector2 = W[(j + 1) % 4]
		var pa: Vector2 = P[j]
		var pb: Vector2 = P[(j + 1) % 4]
		var parts: Array = [v2(0.0, 1.0)]
		if j == 2:      # (it stops on both sides of the salon's arch. x runs from east to west here)
			parts = [v2(0.0, (7.55 - 0.75) / 17.1), v2((7.55 + 2.75) / 17.1, 1.0)]
		var d := (wb - wa).normalized()
		for q: Vector2 in parts:
			var e0 := pa.lerp(pb, q.x)
			var e1 := pa.lerp(pb, q.y)
			var w0 := wa if q.x == 0.0 else wa + d * d.dot(e0 - wa)
			var w1 := wb if q.y == 1.0 else wa + d * d.dot(e1 - wa)
			var o0 := e0 + (e0 - w0) * over
			var o1 := e1 + (e1 - w1) * over
			var ye := EAVE - slope * over
			var at := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
			var n := Vector3((o0 - w0).x, 0, (o0 - w0).y)
			var dn := (e0 - w0) - d * d.dot(e0 - w0)      # straight away from the wall
			var run := dn.length()
			n = (Vector3(dn.x, 0, dn.y) / run * slope / run + Vector3.UP).normalized()
			k.quad("rf.sl", at.call(o0, ye), at.call(o1, ye), at.call(w1, HIGH_), at.call(w0, HIGH_), n)
			k.quad("smok.w", at.call(o0, ye - 0.05), at.call(o1, ye - 0.05), at.call(w1, HIGH_ - 0.05), at.call(w0, HIGH_ - 0.05), -n)
			k.tube(WOOD, PackedVector3Array([at.call(o0, ye - 0.015), at.call(o1, ye - 0.015)]), 0.035, 6, true)
			# a gutter's worth of slate along the wall
			var back := -Vector3(dn.x, 0, dn.y) / run
			k.quad(SLATE, at.call(w0, HIGH_ - 0.02) - back * 0.14, at.call(w1, HIGH_ - 0.02) - back * 0.14, at.call(w1, HIGH_ + 0.14) + back * 0.10, at.call(w0, HIGH_ + 0.14) + back * 0.10, (n - back).normalized())
			for e: float in [0.0, 1.0]:
				if (e == 0.0 and q.x > 0.0) or (e == 1.0 and q.y < 1.0):      # its open ends by the arch
					var eo := o0 if e == 0.0 else o1
					var ew := w0 if e == 0.0 else w1
					k.face(WOOD, PackedVector3Array([at.call(eo, ye - 0.05), at.call(eo, ye), at.call(ew, HIGH_), at.call(ew, HIGH_ - 0.05)]), Vector3(d.x, 0, d.y) * (-1.0 if e == 0.0 else 1.0))
			# rafters
			var L := e0.distance_to(e1)
			var m := maxi(2, roundi(L / 0.52))
			var tilt := atan2(slope, run)
			var long := (run + run * over) / cos(tilt) - 0.03
			for i in m + 1:
				var p := e0.lerp(e1, (i + 0.0) / m)
				var foot := p - v2(dn.x, dn.y)
				var x := Vector3(d.x, 0, d.y)
				var out := Vector3(dn.x, 0, dn.y) / run
				var dir := (out * cos(tilt) - Vector3.UP * sin(tilt)).normalized()
				k.push(Transform3D(Basis(x, dir.cross(x), dir), Vector3(foot.x, HIGH_ - 0.055, foot.y)))
				k.bx("beam.k", -0.040, -0.115, 0.0, 0.040, 0.0, long, 0.006, "tn")
				k.pop()
			_row_of_posts(k, e0, e1, d, q.y == 1.0)
		# the hip
		var c0: Vector2 = pa + (pa - wa) * over
		k.tube("beam.k", PackedVector3Array([Vector3(wa.x, HIGH_ - 0.10, wa.y), Vector3(c0.x, EAVE - slope * over - 0.09, c0.y)]), 0.062, 6, true)
		k.tube(SLATE, PackedVector3Array([Vector3(wa.x, HIGH_ + 0.015, wa.y), Vector3(c0.x, EAVE - slope * over + 0.015, c0.y)]), 0.050, 6, true)
	# a dish of oil at the door of each of the four families
	for q: Array in [[v2(-6.5, -10.2), 0.0], [v2(2.4, -10.2), 0.0], [v2(-10.25, -1.9), 0.0], [v2(8.25, -1.9), 0.0]]:
		var p: Vector2 = q[0]
		var y := 2.92
		k.push(Transform3D(Basis.IDENTITY, Vector3(p.x, y, p.y)))
		k.put(Family._lamp(k, "iron"), Transform3D.IDENTITY)
		k.tube("iron", PackedVector3Array([Vector3.ZERO, Vector3(0, 0.58, 0)]), 0.004, 4)
		k.pop()
		z.omni(AT + Vector3(p.x, y - 0.33, p.y), WARM, 0.62, 5.5, EVE.merged({"flick": 0.12}))


## posts, the beam on them, the slats under the beam
static func _row_of_posts(k: Cd, a: Vector2, b: Vector2, d: Vector2, to_corner: bool) -> void:
	var L := a.distance_to(b)
	var bays := roundi(L / 3.45)
	k.push(Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0.0, a.y)))
	k.bx(WOOD, -0.10, EAVE - 0.26, -0.075, L + 0.10, EAVE - 0.06, 0.075, 0.012)
	for i in bays:
		var x0 := L * i / bays
		var x1 := L * (i + 1) / bays
		var foot := func(u: float) -> float: return EAVE - 0.37 - 0.36 * pow(absf(u * 2.0 - 1.0), 3.0)
		var n := roundi((x1 - x0) / 0.088)
		var rail := PackedVector3Array()
		for t in n + 1:      # (slats, longer toward the posts: they make a flat arch of every bay)
			var u := t / float(n)
			var x := lerpf(x0, x1, u)
			var y: float = foot.call(u)
			rail.append(Vector3(x, y, 0.0))
			if t > 0 and t < n:
				k.bx(WOOD, x - 0.013, y, -0.009, x + 0.013, EAVE - 0.25, 0.009, 0.0, "tb")
		k.tube(WOOD, rail, 0.017, 6, true)
	for i in bays + 1:
		if i == bays and to_corner:      # (the post at a corner belongs to the row that begins there)
			continue
		var x := L * i / bays
		k.put(_post(k), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 0.0)))
		k.sol_cyl(Vector3(x, 0.0, 0.0), 0.13, EAVE - 0.1)
	k.pop()


## a post of walnut, as they turn them in the river towns: a bud on a stone, out of which it grows, thinner as it goes; a long bracket carries the beam
static func _post(k: Cd) -> String:
	if k.has_part("harem_post"):
		return "harem_post"
	var p := k.piece("harem_post", 0.0)
	# stepped carved stone plinth rising cleanly above the 0.36 m garden kerb so every post visibly rests on stone
	p.prism(STONE, Cd.rect2(-0.19, -0.19, 0.19, 0.19), -0.05, 0.36)
	p.prism(STONE, Cd.rect2(-0.162, -0.162, 0.162, 0.162), 0.36, 0.44)
	p.lathe(STONE, PackedVector2Array([v2(0.155, 0.43), v2(0.145, 0.47), v2(0.108, 0.50), v2(0.0, 0.50)]), 20)
	p.lathe(WOOD, PackedVector2Array([v2(0.088, 0.49), v2(0.098, 0.515), v2(0.120, 0.560), v2(0.132, 0.615), v2(0.124, 0.675), v2(0.100, 0.735), v2(0.076, 0.785), v2(0.068, 0.815), v2(0.072, 0.840), v2(0.086, 0.860), v2(0.088, 0.880),
		v2(0.078, 0.900), v2(0.092, 1.04), v2(0.093, 1.24), v2(0.086, 1.76), v2(0.072, 2.32), v2(0.062, 2.62), v2(0.078, 2.640), v2(0.080, 2.660), v2(0.064, 2.680), v2(0.070, 2.72), v2(0.096, 2.775), v2(0.100, 2.80), v2(0.0, 2.80)]), 20)
	for i in 10:      # the bud's leaves
		var a := TAU * i / 10.0
		var l := PackedVector3Array()
		for q: Array in [[0.106, 0.525], [0.126, 0.575], [0.135, 0.625], [0.126, 0.680], [0.102, 0.735]]:
			l.append(Vector3(cos(a) * float(q[0]), q[1], sin(a) * float(q[0])))
		p.tube(WOOD, l, [0.004, 0.008, 0.009, 0.007, 0.003], 5)
	var arm := PackedVector2Array([v2(-0.56, 0.10), v2(-0.56, 0.055), v2(-0.47, 0.030), v2(-0.36, 0.040), v2(-0.24, -0.005), v2(-0.10, -0.015), v2(0.10, -0.015), v2(0.24, -0.005), v2(0.36, 0.040), v2(0.47, 0.030), v2(0.56, 0.055), v2(0.56, 0.10)])
	for s: float in [1.0, -1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 2.805, 0)))
		p.plate(WOOD, arm, 0.060)
		p.pop()
	var f := PackedVector3Array()
	var g := PackedVector3Array()
	for q in arm:
		f.append(Vector3(q.x, 2.805 + q.y, -0.060))
		g.append(Vector3(q.x, 2.805 + q.y, 0.060))
	p.rule(WOOD, f, g, 1.0, false, 0.4)
	return "harem_post"


# ------------------------------------------------------------------ the front to the garden
static func bay_z(i: int) -> float:
	return -10.0 + 3.75 * i


static func _long(z: Node3D, k: Cd) -> void:
	var P := PackedVector2Array([v2(9.0, -12.7), v2(FACE, -12.7), v2(FACE, 31.65), v2(9.7, 31.65), v2(9.7, 12.7), v2(9.0, 12.7)])
	for i in P.size():
		P[i] += v2(AT.x, AT.z)
	var mid := (31.65 - 12.7) * 0.5
	var walls := Shell.block(z, P, up(G), up(LONG), HOUSE, {1: [_door(mid - 20.0, 1.2, 2.4, 1.44, "trap")], 5: [_door(0.0, 2.0, 3.0)]}, {"behind": false, "gold": "", "skip": [3, 4], "from": {0: up(LOW - 0.6)}, "bare": true})
	# its deck, with two holes: under them the school has its light
	var deck := Shell.inset(P, 0.03 * (LONG - G) + 0.36, [3, 4])
	var y := up(LONG - 0.6)
	var holes: Array = []
	for s: float in [-1.0, 1.0]:
		holes.append(Cd.moved(Cd.ring(48, 1.60), v2(AT.x + 15.0, AT.z + 5.4 * s)))
	for p: PackedVector2Array in Rooms.cut(deck, holes):
		k.flat(LIME, p, y, true)
	k.push(walls[1]["fr"])
	var L: float = walls[1]["L"]
	for i in 11:
		k.put(_bay(k, [0, 1, 0, 0, 2, 0, 1, 0, 0, 2, 0][i]), Transform3D(Basis.IDENTITY, Vector3(L * 0.5 + mid - bay_z(i), BAY - G, 0.0)))
	for i in 10:      # and ten holes no larger than a coin, one to each of the beds behind
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(L * 0.5 + mid + 9.75 - 2.23 * i, 0.98 - G, 0.0)))
		k.lathe("bron", PackedVector2Array([v2(0.026, 0.0), v2(0.024, 0.006), v2(0.014, 0.006), v2(0.013, -0.04)]), 16)
		k.lathe("void", PackedVector2Array([v2(0.0135, 0.002), v2(0.0, 0.002)]), 12)
		k.pop()
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, AT))
	for s: float in [-1.0, 1.0]:
		var c := v2(15.0, 5.4 * s)
		var yy := LONG - 0.6
		k.lathe_at(LIME, c, PackedVector2Array([v2(1.90, yy - 0.05), v2(1.86, yy + 0.80)]), 56)
		k.lathe_at(SLATE, c, PackedVector2Array([v2(1.86, yy + 0.78), v2(1.95, yy + 0.80), v2(1.95, yy + 0.90), v2(1.54, yy + 0.95), v2(1.54, yy + 0.80)]), 56)
		k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(c.x, yy + 0.90, c.y)))
		k.plate("gl.frost", Cd.ring(56, 1.55), 0.0, {"pic": true})
		k.pop()
		for a in 3:      # (three bars under the glass)
			k.push(Transform3D(Basis(Vector3.UP, PI * a / 3.0), Vector3(c.x, yy + 0.92, c.y)))
			k.bx("bron", -1.55, 0.0, -0.014, 1.55, 0.020, 0.014, 0.0, "b")
			k.pop()
		k.sol_cyl(Vector3(c.x, yy, c.y), 1.9, 0.95)
	k.pop()
	Roofs.life(z, Rect2(AT.x + 10.6, AT.z + 14.4, 9.4, 16.2), y, 47, {"fill": 0.5, "kinds": ["pots", "line", "cist", "dry"], "hatch": true})
	var gate: Transform3D = (walls[1]["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(L * 0.5 + mid - 20.0 + 0.6, -G, -0.62))
	z.leaves("Harem_garden", gate, 2.4, 2.4, func(q: Cd, _s: float) -> void: _leaf(q, 1.2, 2.4), {"one": true, "full": 1.48, "speed": 0.8, "sound": 0.7})
	_walker(z)
	z.thing({"id": "harem.front.bays", "p": AT + Vector3(FACE + 0.5, BAY + 1.4, bay_z(5)), "kind": "look", "reach": 18.0})
	z.thing({"id": "harem.front.coins", "p": AT + Vector3(FACE + 0.1, 0.98, bay_z(2)), "kind": "look", "reach": 2.6})


## a door of upright boards on two straps, with a ring; from its hinge at x 0 to the right
static func _leaf(q: Cd, w: float, h: float) -> void:
	var o := Cd.moved(Cd.outline("trap", w - 0.02, h - 0.02, 2), v2(w * 0.5, 0.01))
	for s: float in [1.0, -1.0]:
		q.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0.0 if s > 0.0 else w, 0.0, 0.0)))
		q.plate(WOOD, o, 0.030)
		for i in 5:
			var x := 0.20 * (i + 1)
			q.bx("cu.#14100c", x - 0.004, 0.02, 0.0295, x + 0.004, h - 0.03, 0.0312, 0.0, "tb")
		for y: float in [0.34, h - 0.42]:
			q.bx("iron", 0.05, y - 0.035, 0.028, w - 0.10, y + 0.035, 0.037, 0.003)
			for i in 6:
				q.ball("iron", Vector3(0.10 + 0.19 * i, y, 0.037), 0.014, 7, 0.6)
		q.tube("bron", _round(Vector3(w - 0.16, 1.02, 0.045), 0.055), 0.008, 6)
		q.lathe_z("bron", Vector3(w - 0.16, 1.08, 0.030), 0.034, 0.012, 14)
		q.pop()


## a ring that hangs (a closed line for `tube`)
static func _round(c: Vector3, r: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for i in 21:
		l.append(c + Vector3(sin(TAU * i / 20.0) * r, cos(TAU * i / 20.0) * r, 0.0))
	return l


## one bay: a box of dark timber on nine beams' ends; lattice in three lights before and one at each side, boards below, a lead roof. how: 0 shut, 1 and 2 with one leaf put
## out a hand's breadth on its stick. Its foot is at y 0, the wall's face at z 0
static func _bay(k: Cd, how: int) -> String:
	var nm := "harem_bay_%d" % how
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var w := 1.16
	var d := 0.96
	for x: float in [-0.94, 0.0, 0.94]:
		for t in 3:
			var o: float = [0.34, 0.62, 0.90][t]
			var y0 := -0.72 + 0.24 * t
			p.bx("beam.k", x - 0.085, y0, -0.02, x + 0.085, y0 + 0.215, o - 0.06, 0.012, "n")
			p.tube("beam.k", PackedVector3Array([Vector3(x - 0.085, y0 + 0.108, o - 0.065), Vector3(x + 0.085, y0 + 0.108, o - 0.065)]), 0.106, 12, true)
	p.bx(WOOD, -w - 0.03, 0.0, -0.02, w + 0.03, 0.13, d + 0.03, 0.015, "n")
	p.bx("smok.w", -w, 0.12, 0.0, w, 0.14, d, 0.0, "nb")
	# three faces, each drawn as the front: [its frame, half its width, how many lights]
	for q: Array in [[Transform3D(Basis.IDENTITY, Vector3(0, 0, d)), w, 3], [Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(w, 0, d * 0.5)), d * 0.5, 1], [Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-w, 0, d * 0.5)), d * 0.5, 1]]:
		var hw: float = q[1]
		var n: int = q[2]
		p.push(q[0])
		var post := 0.045
		for i in n + 1:
			var x := -hw + 2.0 * hw * i / n
			p.bx(WOOD, x - post, 0.13, -0.09, x + post, 2.24, 0.012 if i in [0, n] else 0.0, 0.010, "tb")
		for y: Array in [[0.13, 0.22], [0.86, 0.98], [1.56, 1.61], [2.20, 2.30]]:
			p.bx(WOOD, -hw, y[0], -0.075, hw, y[1], 0.018 if float(y[0]) > 0.5 and float(y[0]) < 1.0 else 0.004, 0.008)
		p.quad(WOOD, Vector3(-hw, 0.2, -0.050), Vector3(hw, 0.2, -0.050), Vector3(hw, 0.9, -0.050), Vector3(-hw, 0.9, -0.050), Vector3.BACK)
		for i in n:
			var a := -hw + 2.0 * hw * i / n + post
			var b := -hw + 2.0 * hw * (i + 1) / n - post
			var c := (a + b) * 0.5
			for t in 2:      # (the boards: two fields, one within the other)
				var e := 0.05 + 0.055 * t
				p.bx(WOOD, a + e, 0.22 + e, -0.052, b - e, 0.86 - e, -0.034 + 0.016 * t, 0.008, "n")
			var ajar: bool = n == 3 and (how == 1 and i == 2 or how == 2 and i == 0)
			if ajar:
				p.push(Transform3D(Basis(Vector3.RIGHT, -0.34), Vector3(c, 1.56, -0.02)))
				p.quad("ja.k", Vector3(a - c, -0.58, 0.0), Vector3(b - c, -0.58, 0.0), Vector3(b - c, 0.0, 0.0), Vector3(a - c, 0.0, 0.0), Vector3.BACK)
				for e: Array in [[a - c, -0.58, a - c + 0.028, 0.0], [b - c - 0.028, -0.58, b - c, 0.0], [a - c, -0.58, b - c, -0.55], [a - c, -0.028, b - c, 0.0]]:
					p.bx(WOOD, e[0], e[1], -0.012, e[2], e[3], 0.012, 0.0)
				p.pop()
				p.tube(WOOD, PackedVector3Array([Vector3(c + 0.05, 1.00, -0.03), Vector3(c + 0.05, 1.03, 0.175)]), 0.007, 5, true)
			else:
				p.quad("ja.k", Vector3(a, 0.98, -0.022), Vector3(b, 0.98, -0.022), Vector3(b, 1.56, -0.022), Vector3(a, 1.56, -0.022), Vector3.BACK)
			var arch := Cd.moved(Cd.outline("persian", b - a, 0.60, 8), v2(c, 1.61))      # over it a light with a pointed head
			p.plate("ja.k", arch, -0.024)
			var top := PackedVector2Array([v2(a, 1.61), v2(a, 2.22), v2(b, 2.22), v2(b, 1.61)])
			for piece: PackedVector2Array in Geometry2D.clip_polygons(top, Cd.moved(Cd.outline("persian", b - a - 0.02, 0.595, 8), v2(c, 1.60))):
				p.plate(WOOD, piece, -0.012)
			# the paper
			p.quad("walk", Vector3(a - 0.03, 0.94, -0.135), Vector3(b + 0.03, 0.94, -0.135), Vector3(b + 0.03, 2.24, -0.135), Vector3(a - 0.03, 2.24, -0.135), Vector3.BACK)
		# a board of small arches, and what the roof lies on
		var teeth := maxi(3, roundi(hw * 2.0 / 0.115))
		for i in teeth:
			var x := -hw + 2.0 * hw * (i + 0.5) / teeth
			p.bx(WOOD, x - 0.032, 2.30, -0.02, x + 0.032, 2.40, 0.070, 0.006, "nt")
		p.bx(WOOD, -hw - 0.10, 2.40, -0.06, hw + 0.10, 2.47, 0.115, 0.012)
		p.pop()
	# its roof
	var e := 0.145
	var a0 := Vector3(-w - e, 2.47, d + e)
	var a1 := Vector3(w + e, 2.47, d + e)
	var b0 := Vector3(-w + 0.16, 2.96, 0.0)
	var b1 := Vector3(w - 0.16, 2.96, 0.0)
	p.quad("rf.pb", a0, a1, b1, b0, Vector3(0, 0.9, 0.4).normalized())
	p.face("rf.pb", PackedVector3Array([a1, Vector3(w + e, 2.47, 0.0), b1]), Vector3(0.7, 0.7, 0).normalized())
	p.face("rf.pb", PackedVector3Array([Vector3(-w - e, 2.47, 0.0), a0, b0]), Vector3(-0.7, 0.7, 0).normalized())
	p.quad(WOOD, a0, a1, Vector3(w + e, 2.47, 0.0), Vector3(-w - e, 2.47, 0.0), Vector3.DOWN)
	for q: Array in [[a0, b0], [a1, b1], [b0 + Vector3(-0.02, 0, 0.01), b1 + Vector3(0.02, 0, 0.01)]]:
		p.tube("rf.pb", PackedVector3Array([q[0], q[1]]), 0.026, 6, true)
	return nm


## somebody goes by with a lamp, a little under a pace a second, from the south end to the north; and after a while again from the south end
static func _walker(z: Node3D) -> void:
	var m: ShaderMaterial = z.mats.mat("walk")
	var st := {"t": 14.0, "last": -1.0}
	z.tick(func(dt: float) -> void:
		if z.host == null:
			return
		var dark := float((z.host.daylight as Dictionary).get("dark", 0.0))
		m.set_shader_parameter("on", dark)
		if dark < 0.02:
			return
		st["t"] = float(st["t"]) + dt
		var t := fposmod(float(st["t"]), 104.0)
		var s := t * 0.78                              # (past the last bay after fifty-six seconds; then nothing for as long again)
		var p := AT + Vector3(FACE + 0.30, BAY + 1.20 + 0.014 * sin(t * 9.4), 31.4 - s + 0.03 * sin(t * 4.7))
		m.set_shader_parameter("lamp", z.to_global(p) if s < 46.0 else Vector3(0, -1000.0, 0))
		m.set_shader_parameter("way", z.global_basis * Vector3(0, 0, -1)))


# ------------------------------------------------------------------ the salon: a tail from behind
static func _salon(z: Node3D, k: Cd) -> void:
	Shell.block(z, box(-11.35, 12.0, 9.7, 31.65), up(G), up(HALL), HOUSE, {}, {"behind": false, "gold": "", "skip": [0, 3], "from": {1: up(LONG - 0.6)}, "roof": "rf.pb"})
	k.push(Transform3D(Basis.IDENTITY, AT))
	var L := _on(k, -11.35, 12.0, 9.7, 12.0, 0.0, -1.0, 0.0)      # (it looks north: x from east to west)
	var c := v2(9.7 - Valide.FROM.x, Valide.FROM.y)
	var op := {"s": c.x, "w": 2.6, "h": 4.0, "head": "persian", "n": 14, "orders": [[0.30, -0.10, STONE], [0.05, -0.04, "bron"], [0.24, 0.03, "gz.#0d3f49"], [0.04, 0.07, "bron"]], "rev": LIME, "deep": 0.83, "sill": SLATE}
	var holes: Array = [Cd.hole(op)]
	var top := HALL - 0.86
	var eyes: Array = []
	for q: Array in Valide.eyes():
		if not q[0]:
			var p := v2(9.7 - (q[1] as Vector2).x, (q[1] as Vector2).y)
			if p.y < top - 0.35:
				eyes.append([p, q[2]])
				holes.append(Cd.moved(Cd.ring(20, 0.205), p))
	k.skin("poly", 0.0, L, G, 0.65, [holes[0]], 0.05)
	k.bx("poly", 0.0, 0.63, 0.0, c.x - 1.95, 0.70, 0.08, 0.02, "nb")
	k.bx("poly", c.x + 1.95, 0.63, 0.0, L, 0.70, 0.08, 0.02, "nb")
	k.skin(LIME, 0.0, L, 0.65, top, holes)
	k.opening(op)
	k.walls_solid(L, G, HALL, [op], 0.5)
	for q: Array in eyes:      # each is a funnel the other way too: a hand wide without, two fingers within, and a glass at the bottom of it
		k.put(_hole(k), Transform3D(Basis(Vector3.BACK, float(q[1])), Vector3((q[0] as Vector2).x, (q[0] as Vector2).y, 0.0)))
		var way := ((q[0] as Vector2) - c)
		var r := way.length() - 0.27
		var o := c + way.normalized() * 2.55
		if r > 2.8:      # what is left of the feather: a line in the plaster
			var e := c + way.normalized() * r
			k.tube(LIME, PackedVector3Array([Vector3(o.x, o.y, -0.004), Vector3((o.x + e.x) * 0.5, (o.y + e.y) * 0.5, 0.004), Vector3(e.x, e.y, -0.002)]), [0.022, 0.018, 0.010], 6)
	Shell._frieze(k, HOUSE["frieze"], L, top, HALL, 0.0, 0.0)
	k.pop()
	for q: Array in Valide.eyes():      # on the roof they lie on their backs
		if q[0]:
			k.put(_lens(k), Transform3D(Basis.IDENTITY, Vector3((q[1] as Vector2).x, HALL - 0.60, (q[1] as Vector2).y)))
	k.pop()
	z.thing({"id": "harem.front.behind", "p": AT + Vector3(-1.0, 7.0, 11.8), "kind": "look", "reach": 15.0})


static func _hole(k: Cd) -> String:
	if not k.has_part("tail_hole"):
		var p := k.piece("tail_hole", 90.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		p.lathe(LIME, PackedVector2Array([v2(0.212, 0.0), v2(0.100, -0.34)]), 20)
		p.lathe("bron", PackedVector2Array([v2(0.106, -0.32), v2(0.100, -0.312), v2(0.086, -0.318), v2(0.084, -0.34)]), 18)
		p.pop()
		p.plate("win.p", Cd.ring(16, 0.088), -0.335)
	return "tail_hole"


static func _lens(k: Cd) -> String:
	if not k.has_part("tail_lens"):
		var p := k.piece("tail_lens", 120.0)
		p.lathe("rf.pb", PackedVector2Array([v2(0.36, -0.02), v2(0.33, 0.045), v2(0.25, 0.060), v2(0.232, 0.040)]), 28)
		p.lathe("obs", PackedVector2Array([v2(0.236, 0.042), v2(0.17, 0.066), v2(0.08, 0.078), v2(0.0, 0.080)]), 24)
	return "tail_lens"


## the turret: a drum of copper on the salon's roof, and on that a cowl with one opening, in which there is a glass. When nobody is at the crank below it moves all the same,
## seldom, a little, and then keeps still
static func _cowl(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Valide.SEE
	var foot := HALL - 0.62
	k.push(Transform3D(Basis.IDENTITY, AT))
	k.lathe_at(LIME, v2(c.x, c.z), PackedVector2Array([v2(1.02, foot), v2(0.98, foot + 0.62)]), 40)
	k.lathe_at(SLATE, v2(c.x, c.z), PackedVector2Array([v2(0.98, foot + 0.60), v2(1.06, foot + 0.62), v2(1.06, foot + 0.72), v2(0.62, foot + 0.86)]), 40)
	k.lathe_at("copp.o", v2(c.x, c.z), PackedVector2Array([v2(0.62, foot + 0.80), v2(0.60, foot + 0.86), v2(0.50, foot + 0.92), v2(0.47, foot + 1.10), v2(0.455, c.y - 0.62), v2(0.49, c.y - 0.60), v2(0.49, c.y - 0.53), v2(0.0, c.y - 0.52)]), 40)
	for y: float in [foot + 1.45, foot + 2.35]:
		k.lathe_at("copp.o", v2(c.x, c.z), PackedVector2Array([v2(0.465, y - 0.03), v2(0.485, y - 0.02), v2(0.485, y + 0.02), v2(0.462, y + 0.03)]), 40)
	k.sol_cyl(Vector3(c.x, foot, c.z), 1.0, 3.6)
	k.pop()
	var w := Cd.new()      # (z: the way it sees)
	w.lathe("copp.o", PackedVector2Array([v2(0.47, -0.50), v2(0.44, -0.47), v2(0.43, 0.30), v2(0.50, 0.32), v2(0.50, 0.36), v2(0.34, 0.50), v2(0.15, 0.60), v2(0.05, 0.64), v2(0.042, 0.72), v2(0.0, 0.76)]), 40)
	w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	w.lathe("copp.o", PackedVector2Array([v2(0.215, 0.30), v2(0.215, 0.60), v2(0.240, 0.61), v2(0.240, 0.65), v2(0.195, 0.655), v2(0.190, 0.52)]), 28)
	w.lathe("obs", PackedVector2Array([v2(0.194, 0.53), v2(0.13, 0.565), v2(0.06, 0.58), v2(0.0, 0.583)]), 24)
	w.pop()
	var head: Node3D = z.mover("Cowl", w, Transform3D(Basis.IDENTITY, AT + c), false)
	var st := {"t": 9.0, "to": Obscura.now}
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	z.tick(func(dt: float) -> void:
		st["t"] = float(st["t"]) - dt
		if Obscura.at_work:
			st["to"] = Obscura.now
		else:
			if float(st["t"]) < 0.0:
				st["t"] = rng.randf_range(14.0, 70.0)
				st["to"] = Obscura.now + rng.randf_range(0.10, 0.75) * (1.0 if rng.randf() < 0.5 else -1.0)
			Obscura.now = move_toward(Obscura.now, float(st["to"]), dt * 0.16)
		head.rotation.y = PI - Obscura.now)
	z.thing({"id": "harem.front.cowl", "p": AT + c, "kind": "look", "reach": 26.0})


# ------------------------------------------------------------------ the theatre: a tower with one window, and that is over the stage
static func _theatre(z: Node3D, k: Cd) -> void:
	var pane := {"x": 0.25, "y": 6.3 - (LOW - 0.6), "w": 1.5, "h": 1.5, "head": "circle", "n": 28, "orders": [[0.17, -0.05, STONE]], "rev": LIME, "deep": 0.70, "fill_d": 0.34, "shut": true, "glow": "win"}
	Shell.block(z, box(-21.55, 12.9, -11.35, 31.65), up(G), up(12.6), HOUSE, {0: [pane]}, {"behind": false, "gold": "", "from": {0: up(LOW - 0.6), 1: up(HALL - 0.6)}, "roof": LIME})
	k.push(Transform3D(Basis.IDENTITY, AT))
	for i in 3:      # what hangs within has to be drawn up somewhere: three hoods of boards
		k.bx("beam.k", -18.6 + 2.0 * i, 12.0, 17.0, -17.4 + 2.0 * i, 12.52, 27.0, 0.03, "b")
		k.bx("rf.pb", -18.68 + 2.0 * i, 12.52, 16.92, -17.32 + 2.0 * i, 12.58, 27.08, 0.02, "b")
	k.pop()


# ------------------------------------------------------------------ the Golden Way: lead, from without
static func _golden(k: Cd) -> void:
	var P := _way()
	var at := func(s: float, t: float, y: float) -> Vector3:
		var a := P[0].lerp(P[1], t)
		var b := P[3].lerp(P[2], t)
		return Vector3(a.x, 1.6 + y, a.y).lerp(Vector3(b.x, y, b.y), s)
	var o := 0.10
	for side in 2:
		var t := -o if side == 0 else 1.0 + o
		var sg := 1.0 if side == 0 else -1.0
		var foot := PackedVector3Array()
		var knee := PackedVector3Array()
		var head := PackedVector3Array()
		var lip := PackedVector3Array()
		for c in 7:
			var s := c / 6.0
			var p: Vector3 = at.call(s, t, 0.0)
			foot.append(Vector3(p.x, -2.7, p.z))
			knee.append(Vector3(p.x, p.y + 0.45, p.z))
			head.append(Vector3(p.x, p.y + 2.62, p.z))
			lip.append((at.call(s, t - 0.035 if side == 0 else t + 0.035, 2.70) as Vector3))
		k.rule("poly", foot, knee, sg)
		k.rule(LIME, knee, head, sg)
		k.tube(SLATE, lip, 0.085, 6, true)
		var hull := PackedVector3Array()
		for q: Vector3 in [at.call(0.0, t, 0.0), at.call(1.0, t, 0.0), at.call(0.0, 0.0 if side == 0 else 1.0, 0.0), at.call(1.0, 0.0 if side == 0 else 1.0, 0.0)]:
			hull.append(Vector3(q.x, -2.7, q.z))
			hull.append(q + Vector3(0, 2.7, 0))
		k.sol_hull(hull)
	var rows: Array = []
	for i in 21:
		var a := PI * i / 20.0
		var row := PackedVector3Array()
		for c in 7:
			row.append(at.call(c / 6.0, 0.5 - (0.5 + o + 0.05) * cos(a), 2.66 + 1.34 * pow(sin(a), 0.85)))
		rows.append(row)
	k.sheet("rf.pb", rows, false, 1.0)
	for c in 9:      # the lead's seams
		var pts := PackedVector3Array()
		for i in 21:
			var a := PI * i / 20.0
			pts.append(at.call((c + 0.5) / 9.0, 0.5 - (0.5 + o + 0.055) * cos(a), 2.68 + 1.345 * pow(sin(a), 0.85)))
		k.tube("rf.pb", pts, 0.028, 5)


static func _way() -> PackedVector2Array:
	return PackedVector2Array([v2(35.77, -25.48), v2(32.51, -22.22), v2(20.6, -16.6), v2(20.6, -21.4)])


# ------------------------------------------------------------------ the winter garden: white walls with a leaf on them
static func _winter(z: Node3D, k: Cd) -> void:
	var o := 0.65
	var X0 := Winter.X0 - 0.55
	var X1 := Winter.X1 + o
	var Z0 := Winter.Z0 - o
	var Z1 := Winter.Z1 + o
	for q: Array in [[X0, Z0, X1, Z0, 0.0, -1.0], [X1, Z0, X1, Z1, 1.0, 0.0], [X0, Z1, X1, Z1, 0.0, 1.0], [X0, Z0, X0, Z1, -1.0, 0.0]]:
		var a := v2(q[0], q[1])
		var b := v2(q[2], q[3])
		var fr := Cd.wall_frame(a, b, (a + b) * 0.5 + v2(q[4], q[5]) * 30.0, 0.0)
		var L := a.distance_to(b)
		var inv := fr.affine_inverse()
		var ops: Array = []
		var tall := {"y": 0.55, "w": 1.5, "h": 6.0, "head": "persian", "orders": [[0.15, -0.05, STONE], [0.05, 0.01, "bron"]], "rev": "cu.#2b2a27", "deep": 0.08, "fill_d": 0.10, "shut": true, "sill": STONE}
		if float(q[5]) < 0.0:
			for x: float in [-18.2, -13.9, -9.4, -4.9, -0.4]:
				ops.append(tall.merged({"s": (inv * Vector3(x, 0, Z0)).x}))
		elif float(q[4]) > 0.0:
			for zz: float in [-43.2, -40.2, -31.9, -29.0]:
				ops.append(tall.merged({"s": (inv * Vector3(X1, 0, zz)).x, "w": 1.2, "h": 5.4}, true))
		var south := float(q[5]) > 0.0
		var y0 := G if not south else LOW - 0.6      # (to the south only what stands over the consorts' roof ...
		if south:      # ... but beside them down to the yard)
			_on(k, X0, Z1, -11.65, Z1, 0.0, 1.0, 0.0)
			k.skin("poly", 0.0, -11.65 - X0, G, 0.65, [], 0.05)
			k.skin(LIME, 0.0, -11.65 - X0, 0.65, y0, [])
			k.walls_solid(-11.65 - X0, G, y0, [], 0.4)
			k.pop()
		var roof := func(s: float) -> float:
			var w := fr * Vector3(s, 0, 0)
			return Winter.roof(clampf(w.x, Winter.X0, Winter.X1), clampf(w.z, Winter.Z0, Winter.Z1))
		var holes: Array = []
		k.push(fr)
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
			k.opening(op)
			k.plate("win.l", Cd.line_of(op), -0.10)
		k.skin(LIME, 0.0, L, y0 if south else 0.65, 7.2, holes)
		var top := PackedVector2Array([v2(0.0, 7.2)])
		for i in 25:
			top.append(v2(L * i / 24.0, float(roof.call(L * i / 24.0)) + 0.06))
		top.append(v2(L, 7.2))
		k.plate(LIME, top, 0.0)
		if not south:
			k.skin("poly", 0.0, L, G - 0.4, 0.65, holes, 0.05)
			k.walls_solid(L, G - 0.4, 8.0, [], 0.4)
		k.pop()
	# the leaf from above
	Winter.leaf(k, "gl.opal.o", true, 0.06)
	Winter.ribs(k, "bron", 0.13)
	k.lathe_at("bron", Winter.C, PackedVector2Array([v2(0.90, 10.20), v2(0.82, 10.46), v2(0.40, 10.60), v2(0.0, 10.64)]), 28)
	# its rim stands up, as theirs do, and is not even
	var rim: Array = []
	var B := [v2(X0, Z0), v2(X1, Z0), v2(X1, Z1), v2(X0, Z1)]
	var prof := [[-0.62, 0.10], [0.10, 0.06], [0.26, 0.10], [0.31, 0.22], [0.33, 0.52]]
	for r in prof.size():
		rim.append([])
	for e in 4:
		var a: Vector2 = B[e]
		var b: Vector2 = B[(e + 1) % 4]
		var d := (b - a).normalized()
		var n := v2(d.y, -d.x)
		var len := a.distance_to(b)
		var m := roundi(len / 0.5)
		var turn: Array = [[n, a]]
		for i in range(1, m):
			turn.append([n, a + d * len * i / m])
		for i in 7:      # (and round the corner, though the wall has a sharp one)
			var t := (i + 0.0) / 6.0
			turn.append([n.slerp(d, t), b])
		for q: Array in turn:
			var p: Vector2 = q[1]
			var w: Vector2 = q[0]
			var s := (p.x * 0.7 - p.y * 0.9)
			var y := Winter.roof(clampf(p.x, Winter.X0, Winter.X1), clampf(p.y, Winter.Z0, Winter.Z1))
			for r in prof.size():
				var f: Array = prof[r]
				var at := p + w * (float(f[0]) + 0.02 * sin(s * 2.3) * (1.0 if r > 2 else 0.0))
				(rim[r] as Array).append(Vector3(at.x, y + float(f[1]) + (0.035 * sin(s * 1.7) + 0.02 * sin(s * 4.1) if r == prof.size() - 1 else 0.0), at.y))
	rim = rim.map(func(q: Array) -> PackedVector3Array: return PackedVector3Array(q))
	k.sheet("bron", rim, false, 1.0, true)
	k.tube("bron", rim[prof.size() - 1], 0.026, 6)
	# the rain that falls on it runs down a chain of little cups into a trough
	var tip := Vector3(X1 + 0.40, Winter.roof(Winter.X1, -44.6) + 0.02, -44.6)
	var y := tip.y
	while y > 0.95:
		k.put(_cup(k), Transform3D(Basis.IDENTITY, Vector3(tip.x, y - 0.20, tip.z)))
		y -= 0.20
	k.bx(STONE, tip.x - 0.42, -0.2, tip.z - 0.42, tip.x + 0.42, 0.52, tip.z + 0.42, 0.03, "tb")
	k.band(STONE, Cd.moved(Cd.rect2(-0.42, -0.42, 0.42, 0.42), v2(tip.x, tip.z)), Cd.moved(Cd.rect2(-0.31, -0.31, 0.31, 0.31), v2(tip.x, tip.z)), 0.52, true)
	for s: Array in [[-0.31, -0.31, 0.31, -0.31, 0, 1], [0.31, 0.31, -0.31, 0.31, 0, -1], [-0.31, 0.31, -0.31, -0.31, 1, 0], [0.31, -0.31, 0.31, 0.31, -1, 0]]:
		k.quad("gz.#143e46", Vector3(tip.x + float(s[0]), 0.40, tip.z + float(s[1])), Vector3(tip.x + float(s[2]), 0.40, tip.z + float(s[3])), Vector3(tip.x + float(s[2]), 0.52, tip.z + float(s[3])), Vector3(tip.x + float(s[0]), 0.52, tip.z + float(s[1])), Vector3(s[4], 0, s[5]))
	k.flat("wa.basin", Cd.moved(Cd.rect2(-0.31, -0.31, 0.31, 0.31), v2(tip.x, tip.z)), 0.44, true)
	k.sol_box(tip.x - 0.42, -0.2, tip.z - 0.42, tip.x + 0.42, 0.52, tip.z + 0.42)
	z.thing({"id": "harem.front.leaf", "p": AT + Vector3(X1 + 0.3, 8.0, -36.0), "kind": "look", "reach": 24.0})
	z.thing({"id": "harem.front.chain", "p": AT + Vector3(tip.x, 1.0, tip.z), "kind": "look", "reach": 3.0})


static func _cup(k: Cd) -> String:
	if not k.has_part("chain_cup"):
		var p := k.piece("chain_cup", 40.0)
		p.lathe("copp.o", PackedVector2Array([v2(0.012, 0.0), v2(0.030, 0.012), v2(0.056, 0.085), v2(0.060, 0.090), v2(0.052, 0.086), v2(0.026, 0.020), v2(0.0, 0.016)]), 12)
		for s: float in [-1.0, 1.0]:
			p.tube("copp.o", PackedVector3Array([Vector3(s * 0.054, 0.086, 0), Vector3(s * 0.022, 0.160, 0), Vector3(0, 0.205, 0)]), 0.0035, 4)
	return "chain_cup"


# ------------------------------------------------------------------ behind the lodge: thirty pans
## The Valide was a salt farmer's child. She has had laid out here what they had at home, thirty pans, each a hand higher than the last row, on brine that comes by the
## barrel; she rakes them herself. In the Vale it rains, on an average, every fifth day *(p)*
static func _pans(z: Node3D, k: Cd) -> void:
	Ground.sheet(k, AT, "grav", 3.6, -46.7, 21.4, -25.3, 0.0)
	k.sol_box(3.6, -1.2, -46.7, 21.2, -0.07, -25.3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1919
	var nx := 5
	var nz := 6
	var X := [5.5, 20.4]
	var Z := [-27.7, -45.7]                              # (row 0 is the lowest, next to the lodge)
	var C: Array = []
	for j in nz + 1:
		var row: Array = []
		for i in nx + 1:
			var p := v2(lerpf(X[0], X[1], float(i) / nx), lerpf(Z[0], Z[1], float(j) / nz))
			p += v2(rng.randf_range(-0.42, 0.42) if i > 0 and i < nx else 0.0, rng.randf_range(-0.36, 0.36) if j > 0 and j < nz else 0.0)
			row.append(p)
		C.append(row)
	var lay := func(j: int) -> float: return 0.02 + 0.115 * j
	var what := "wwdwwwswwdwdwwwwcwwswwdwwwcwwd"           # water, damp, a skin of salt, crust: nobody has seen it come to more
	for j in nz:
		var y: float = lay.call(j)
		for i in nx:
			var cell := PackedVector2Array([C[j][i], C[j][i + 1], C[j + 1][i + 1], C[j + 1][i]])
			var pan := _soft(Cd.inset(cell, 0.17 + rng.randf() * 0.05))
			for part: PackedVector2Array in Rooms.cut(cell, [pan]):
				k.flat("salt.c", part, y, true)
			var hi := PackedVector3Array()
			var lo := PackedVector3Array()
			for p in pan:
				hi.append(Vector3(p.x, y, p.y))
				lo.append(Vector3(p.x, y - 0.10, p.y))
			k.rule("salt.c", hi, lo, 1.0 if Cd.area2(pan) > 0.0 else -1.0, true)
			var is_: String = what[j * nx + i]
			k.flat({"w": "salt.d", "d": "salt.d", "s": "salt.e", "c": "salt.c"}[is_], pan, y - (0.095 if is_ == "w" else (0.075 if is_ == "d" else 0.050)), true)
			if is_ == "w":
				k.flat("wa.pan", pan, y - 0.030 - 0.025 * rng.randf(), true)
			if is_ == "s":      # the last of it stands in the middle
				k.flat("wa.pan", _soft(Cd.inset(cell, 0.85)), y - 0.046, true)
		# the step up to the next row, and the ends
		for i in nx:
			var a: Vector2 = C[j][i]
			var b: Vector2 = C[j][i + 1]
			var low := -0.4 if j == 0 else y - 0.135
			k.face("sint", PackedVector3Array([Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y)]), Vector3(0, 0, 1))
		for e in 2:
			var a: Vector2 = C[j][e * nx]
			var b: Vector2 = C[j + 1][e * nx]
			k.face("sint", PackedVector3Array([Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(b.x, y, b.y), Vector3(a.x, y, a.y)]), Vector3(-1.0 if e == 0 else 1.0, 0, 0))
	var t: float = lay.call(nz - 1)
	for i in nx:
		var a: Vector2 = C[nz][i]
		var b: Vector2 = C[nz][i + 1]
		k.face("sint", PackedVector3Array([Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(b.x, t, b.y), Vector3(a.x, t, a.y)]), Vector3(0, 0, -1))
	# what the spray has left on every rim
	for j in nz + 1:
		for i in nx + 1:
			var a: Vector2 = C[j][i]
			for q: Array in [[i + 1, j], [i, j + 1]]:
				if int(q[0]) > nx or int(q[1]) > nz:
					continue
				var b: Vector2 = C[q[1]][q[0]]
				var ya: float = lay.call(mini(j, nz - 1))
				var yb: float = lay.call(mini(int(q[1]) if int(q[0]) == i else j, nz - 1))
				var pts := PackedVector3Array()
				var fat: Array = []
				var m := 9
				for n in m + 1:
					var u := n / float(m)
					var p := a.lerp(b, u) + (b - a).orthogonal().normalized() * 0.05 * sin(u * PI) * sin(a.x * 3.0 + u * 5.0)
					var step := ya if int(q[0]) != i or u < 0.96 else yb
					pts.append(Vector3(p.x, step - 0.028, p.y))
					fat.append(0.082 + 0.026 * sin(a.x * 5.1 + a.y * 3.3 + u * 11.0) + 0.012 * sin(u * 29.0 + a.y))
				k.tube("salt.c", pts, fat, 9)
	k.sol_hull(PackedVector3Array([Vector3(5.4, -1.0, -27.6), Vector3(20.5, -1.0, -27.6), Vector3(5.4, -1.0, -45.8), Vector3(20.5, -1.0, -45.8),
		Vector3(5.4, -0.03, -27.6), Vector3(20.5, -0.03, -27.6), Vector3(5.4, 0.55, -45.8), Vector3(20.5, 0.55, -45.8)]))
	# this year's: about as much as a hat holds; her rake, her stool, the barrel it comes in
	k.lathe_at("salt.c", v2(12.4, -27.05), PackedVector2Array([v2(0.40, -0.08), v2(0.31, 0.02), v2(0.12, 0.19), v2(0.04, 0.245), v2(0.0, 0.25)]), 20)
	k.tube("willow.w", PackedVector3Array([Vector3(14.0, 1.92, -25.42), Vector3(14.22, 0.02, -25.95)]), 0.014, 6, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.2) * Basis(Vector3.RIGHT, -0.26), Vector3(14.22, 0.00, -25.95)))
	k.bx("willow.w", -0.34, -0.06, -0.018, 0.34, 0.10, 0.018, 0.006)
	k.pop()
	k.lathe_at("beam", v2(16.4, -25.90), PackedVector2Array([v2(0.27, -0.08), v2(0.33, 0.24), v2(0.34, 0.42), v2(0.33, 0.60), v2(0.28, 0.90), v2(0.25, 0.90), v2(0.25, 0.86), v2(0.0, 0.86)]), 22)
	for q: Array in [[0.10, 0.302], [0.28, 0.338], [0.62, 0.333], [0.80, 0.302]]:
		k.lathe_at("iron", v2(16.4, -25.90), PackedVector2Array([v2(float(q[1]) - 0.004, float(q[0]) - 0.022), v2(float(q[1]) + 0.006, float(q[0]) - 0.020), v2(float(q[1]) + 0.006, float(q[0]) + 0.020), v2(float(q[1]) - 0.004, float(q[0]) + 0.022)]), 22)
	k.sol_cyl(Vector3(16.4, -0.1, -25.90), 0.34, 1.0)
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(13.2, -0.07, -26.35)))
	k.bx("wal.p", -0.19, 0.36, -0.13, 0.19, 0.40, 0.13, 0.01)
	for s: Vector2 in [v2(-0.15, -0.09), v2(0.15, -0.09), v2(-0.15, 0.09), v2(0.15, 0.09)]:
		k.tube("wal.p", PackedVector3Array([Vector3(s.x * 1.16, 0.0, s.y * 1.16), Vector3(s.x, 0.37, s.y)]), 0.017, 6, true)
	k.pop()
	z.thing({"id": "harem.front.pans", "p": AT + Vector3(12.9, 0.3, -34.0), "kind": "look", "reach": 11.0})
	z.thing({"id": "harem.front.yield", "p": AT + Vector3(12.4, 0.2, -27.05), "kind": "look", "reach": 2.4})


## a line with its corners worn off (closed)
static func _soft(p: PackedVector2Array) -> PackedVector2Array:
	for r in 2:
		var q := PackedVector2Array()
		for i in p.size():
			var a := p[i]
			var b := p[(i + 1) % p.size()]
			q.append(a.lerp(b, 0.22))
			q.append(a.lerp(b, 0.78))
		p = q
	return p


# ------------------------------------------------------------------ a yard without a door
## the architect forgot it, or so the architect says. There is a tree in it; it is watered from the roof
static func _yard(z: Node3D, k: Cd) -> void:
	Ground.sheet(k, AT, "lawn", -21.6, -25.4, -11.6, -12.6, 0.0)
	k.sol_box(-21.6, -1.2, -25.4, -11.6, -0.07, -12.6)
	Garden.wall(z, v2(-21.30, -25.5), v2(-21.30, -12.6), -0.1, 3.3, LIME, {"t": 0.46, "foot": "poly", "cap": SLATE})
	z.grow().put("cherry", AT + Vector3(-16.6, -0.1, -19.2), 0.6, 0.74)
	_on(k, -21.55, -12.7, -11.0, -12.7, 0.0, -1.0, 0.0)
	var x := 4.6
	k.tube("rope", PackedVector3Array([Vector3(x, 6.12, -0.30), Vector3(x, 6.08, 0.06), Vector3(x + 0.01, 3.0, 0.09), Vector3(x + 0.03, 0.35, 0.10)]), 0.017, 7)
	for i in 9:
		k.ball("rope", Vector3(x + 0.004 * i, 5.3 - 0.58 * i, 0.09), 0.034, 9)
	k.pop()
	k.lathe_at("copp.o", v2(-15.2, -13.6), PackedVector2Array([v2(0.13, -0.07), v2(0.155, 0.16), v2(0.150, 0.20), v2(0.140, 0.19), v2(0.120, -0.03), v2(0.0, -0.03)]), 20)
	z.thing({"id": "harem.front.forgotten", "p": AT + Vector3(-16.6, 2.0, -19.2), "kind": "look", "reach": 14.0})


# ------------------------------------------------------------------ the bank under the bays, and the steps down it
static func _bank(z: Node3D, k: Cd) -> void:
	var x0 := AT.x + FACE + 0.02
	var x1 := -155.0
	var zc := AT.z + 20.0
	Sets.flight(z, Vector3(x0, AT.y, zc), v2(1, 0), 1.7, AT.y + 1.2, x1 - x0, {"key": STONE})
	var g: RefCounted = z.grow()
	for s: float in [-1.0, 1.0]:      # beds that go down beside them, a step to every three
		for i in 4:
			var a := lerpf(x0, x1, i / 4.0)
			var b := lerpf(x0, x1, (i + 1) / 4.0)
			var top := AT.y + 0.42 - 0.525 * (i + 0.5)
			var z0 := zc + s * 0.85
			var z1 := zc + s * 2.12
			k.bx(STONE, a, -2.0, minf(z0, z1), b, top, maxf(z0, z1), 0.02, "b")
			k.flat("soil", Cd.rect2(a + 0.10, minf(z0, z1) + 0.10, b - 0.10, maxf(z0, z1) - 0.10), top + 0.004, true)
			k.sol_box(a, -2.0, minf(z0, z1), b, top, maxf(z0, z1))
			g.bed([["sprig.d", "eve"], ["sprig.d", "edel"], ["sprig.d", "eve"], ["sprig.d", "edel"]][i], Cd.rect2(a + 0.14, minf(z0, z1) + 0.14, b - 0.14, maxf(z0, z1) - 0.14), top, 0.30)
	# the slope: dark, and going over into the garden's dark grass, with some white in it that has seeded itself
	var y := func(x: float, zz: float) -> float: return Ground.lies(x, zz) - 0.02
	for q: Array in [[AT.z - 12.4, zc - 2.4], [zc + 2.4, AT.z + 31.4]]:
		g.bed(["fern.d", "sprig.d", "sprig.d", "paddle.d", "edel", "fern.d"], Cd.rect2(x0 + 0.1, q[0], x0 + 2.0, q[1]), y, 0.42, {"drift": 2.4, "s": 1.0})
		g.bed(["pleat.d", "fern.d", "sprig.d", "eve", "pleat.d", "sprig.d"], Cd.rect2(x0 + 2.0, q[0], x1 - 0.3, q[1]), y, 0.56, {"drift": 2.8, "s": 1.0})


# ------------------------------------------------------------------ north of the winter garden: the Council
## twenty-four clipped yews in raked gravel, all alike. The gardeners call them the Council: they stand there and are cut once a year *(p)*. One had to be replaced
static func _council(z: Node3D, k: Cd) -> void:
	Ground.sheet(k, Vector3.ZERO, "grav", -201.4, 5.6, -159.4, 23.0, 0.035)
	for q: Array in [[-201.8, 5.2, -159.0, 5.6], [-201.8, 23.0, -159.0, 23.4], [-201.8, 5.6, -201.4, 23.0], [-159.4, 5.6, -159.0, 23.0]]:
		Ground.sheet(k, Vector3.ZERO, SLATE, q[0], q[1], q[2], q[3], 0.075)
	var g: RefCounted = z.grow()
	for i in 8:
		for j in 3:
			var c := v2(-198.4 + 5.142 * i, 9.1 + 5.2 * j)
			var y := Ground.inner(c.x, c.y).x - 0.10
			var new := i == 5 and j == 1
			var w := 0.7 if new else 1.5
			var h := 0.46 if new else 2.05
			g.hedge(k, Vector3(c.x - w * 0.5, y, c.y), Vector3(c.x + w * 0.5, y, c.y), w, h, "sprig.d", true)
			if new:      # (it is tied to a stake twice as high as itself)
				k.tube("willow", PackedVector3Array([Vector3(c.x + 0.22, y, c.y + 0.42), Vector3(c.x + 0.22, y + 1.15, c.y + 0.42)]), 0.016, 6, true)
	z.thing({"id": "harem.front.council", "p": Vector3(-180.0, 1.6, 14.3), "kind": "look", "reach": 16.0})


# ------------------------------------------------------------------ what one sees of the court when nobody is in
static func stand_in(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, AT))
	Court.board(k)
	k.flat("wa.black", Cd.moved(Cd.rect2(-1.32, -1.32, 1.32, 1.32), Court.MID), -0.05, true)
	for q: Rect2 in Court.beds():
		k.bx(STONE, q.position.x, -0.1, q.position.y, q.end.x, 0.36, q.end.y, 0.02, "b")
		k.bx("leafdark", q.position.x + 0.3, 0.3, q.position.y + 0.3, q.end.x - 0.3, 0.72, q.end.y - 0.3, 0.05, "b")
		k.bx("leaf.n", q.position.x + 1.1, 0.7, q.position.y + 1.1, q.end.x - 1.1, 1.05, q.end.y - 1.1, 0.10, "b")
	k.pop()
