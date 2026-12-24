extends RefCounted
## THE HOUSEHOLD OF THE DOME (2026-12-24). *A damsel with a dulcimer / In a vision once I saw.* Everybody outside imagines it as a place where one is looked at. It is the
## household that looks: every pane, hole and lens in it points outward *(p)*.
## The chamberlains' lodge is a room of doors, three of them real. The Golden Way comes down from the Dome between arms of brass that hold the lamps. In the court lies a
## board big enough to walk on, and the four families have been at the same game for nine years. The school is the inside of a dulcimer. The Valide's rooms are in
## cd_harem_valide.gd, the consorts', the princes' and the theatre in cd_harem_rooms.gd, the winter garden in cd_harem_winter.gd; the outside is cd_shell_harem.gd.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const Family := preload("res://citadel/cd_harem_rooms.gd")
const Vision := preload("res://citadel/cd_harem_vision.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_court(z)
	_lodge(z)
	_golden(z)
	_school(z)
	Valide.build(z)
	Family.build(z)
	Vision.build(z)
	Winter.build(z)
	z.bounce(Vector3(4.3, 4.9, 22.3), Vector3(31.2, 10.8, 18.2), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(4.3, 2.6, -19.0), Vector3(31.4, 6.2, 12.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(15.0, 3.5, 0.0), Vector3(9.8, 8.6, 24.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(28.2, 2.6, -21.0), Vector3(15.8, 6.6, 9.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-16.7, 2.6, 0.0), Vector3(9.2, 6.2, 24.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-16.7, 4.9, 22.3), Vector3(9.2, 11.0, 18.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-9.0, 5.6, -36.0), Vector3(24.8, 12.4, 20.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-11.7, -1.0, -12.7), Vector3(21.4, 24.0, 25.4)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(-1.0, 0.05, 10.8), 0.0])


# ------------------------------------------------------------------ the court is a board
const MID := Vector2(-1.0, 0.0)
const SQ := 0.88                                     # one square
const E := 1.32                                      # half an arm's width
const F := 8.36                                      # from the middle to an arm's end
const DYE := ["cr", "wh", "sf", "bl"]                # whose arm: the first consort's to the north, then with the sun the school's, the Valide's, the second consort's
const WAY := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
# who is standing where on the ring (the four that lead are not in it): colour, square
const LEFT := [[0, 14], [0, 27], [0, 45], [1, 22], [1, 36], [1, 61], [2, 50], [2, 5], [2, 57], [3, 64], [3, 10], [3, 31]]


static func cell(a: int, u: int, v: int) -> Vector2:
	var d: Vector2 = WAY[a]
	return MID + d * SQ * v + v2(-d.y, d.x) * SQ * u


## the sixty-eight squares one goes round by
static func ring(i: int) -> Vector2:
	var q := posmod(i, 68)
	var a := q / 17
	var j := q % 17
	if j < 8:
		return cell(a, -1, 2 + j)
	return cell(a, 0, 9) if j == 8 else cell(a, 1, 18 - j)


## where a piece of colour c is after p squares: once round, then up the middle of its own arm, over the stones, and home
static func path(c: int, p: int) -> Vector3:
	if p <= 68:
		var q := ring(17 * c + 8 + p)
		return Vector3(q.x, 0.0, q.y)
	if p < 76:
		var q := cell(c, 0, 8 - (p - 69))
		return Vector3(q.x, 0.0, q.y)
	return Vector3(MID.x, 0.24, MID.y)


static func _court(z: Node3D) -> void:
	var k: Cd = z.k
	k.sol_box(-11.4, -0.6, -12.4, 9.4, -0.12, 12.4)
	for q: Array in [[-11.4, -12.4, 9.4, -F], [-11.4, F, 9.4, 12.4], [-11.4, -F, MID.x - F, F], [MID.x + F, -F, 9.4, F]]:
		k.flat("cu.sl", Cd.rect2(q[0], q[1], q[2], q[3]), 0.0, true)
		k.sol_box(q[0], -0.3, q[1], q[2], 0.0, q[3])
	# the board is a cloth, as such boards are: it has a hem, and tassels at its ends
	for a in 4:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * a), Vector3(MID.x, 0, MID.y)))      # (its arm now goes north: -z)
		var hue: String = "cu.%s" % DYE[a] if a != 1 else "cu.gy"
		for u: int in [-1, 1]:
			var x := u * SQ
			k.flat("cu.bk", Cd.rect2(x - SQ * 0.5, -F, x + SQ * 0.5, -E), -0.007, true)
			k.sol_box(x - SQ * 0.5, -0.3, -F, x + SQ * 0.5, 0.0, -E)
		k.flat("cu.bk", Cd.rect2(-SQ * 0.5, -F, SQ * 0.5, -F + SQ), -0.007, true)
		k.sol_box(-SQ * 0.5, -0.3, -F, SQ * 0.5, 0.0, -F + SQ)
		for v in range(2, 10):
			for u in range(-1, 2):
				if u == 0 and v < 9:      # the home stretch goes over water, stone by stone
					k.bx(hue, -0.30, -0.18, -SQ * v - 0.30, 0.30, 0.0, -SQ * v + 0.30, 0.03, "b")
					k.flat("brass", Cd.moved(Cd.ring(4, 0.10, Vector2.ZERO, 0.0), v2(0, -SQ * v)), 0.004, true)
					k.sol_box(-0.30, -0.3, -SQ * v - 0.30, 0.30, 0.0, -SQ * v + 0.30)
					continue
				var c := v2(SQ * u, -SQ * v)
				var safe := u == 0 or v == 6
				k.flat(hue if (u + v) % 2 == 0 else "cu.cm", Cd.rect2(c.x - 0.428, c.y - 0.428, c.x + 0.428, c.y + 0.428), 0.0, true)
				if safe:      # (nobody may be taken here)
					k.flat("cu.bk" if (u + v) % 2 else "cu.cm", Cd.moved(Cd.outline("chak", 0.62, 0.62, 3), c - v2(0, 0.31)), 0.004, true)
					k.flat("brass", Cd.moved(Cd.ring(24, 0.10), c), 0.008, true)
				else:
					k.flat("brass", Cd.moved(Cd.ring(4, 0.085, Vector2.ZERO, 0.0), c), 0.004, true)
		# the water of the home stretch, its kerbs, the grating it goes down by
		k.flat("wa.rill", Cd.rect2(-0.40, -SQ * 8.5 + 0.02, 0.40, -E), -0.045, true)
		for s: float in [-1.0, 1.0]:
			k.bx("cal", s * 0.42 - 0.022, -0.16, -SQ * 8.5, s * 0.42 + 0.022, 0.004, -E, 0.004, "b")
		for i in 14:
			k.bx("brass", -0.40 + 0.8 * i / 13.0 - 0.008, -0.03, -SQ * 8.5 - 0.02, -0.40 + 0.8 * i / 13.0 + 0.008, 0.004, -SQ * 8.5 + 0.16, 0.0)
		# its hem and the tassels
		k.flat("brass", Cd.rect2(-E - 0.03, -F - 0.10, E + 0.03, -F - 0.05), 0.005, true)
		k.flat(hue, Cd.rect2(-E - 0.03, -F - 0.26, E + 0.03, -F - 0.10), 0.0045, true)
		for i in 9:
			var x := lerpf(-E + 0.14, E - 0.14, i / 8.0)
			k.flat("brass", Cd.moved(Cd.ring(12, 0.060), v2(x, -F - 0.33)), 0.006, true)
			k.flat(hue if i % 2 else "cu.cm", PackedVector2Array([v2(x - 0.045, -F - 0.37), v2(x + 0.045, -F - 0.37), v2(x + 0.075, -F - 0.74), v2(x + 0.025, -F - 0.70), v2(x, -F - 0.76), v2(x - 0.025, -F - 0.70), v2(x - 0.075, -F - 0.74)]), 0.005, true)
		k.pop()
	# home
	k.flat("wa.pool", Cd.moved(Cd.rect2(-E, -E, E, E), MID), -0.045, true)
	for a in 4:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * a), Vector3(MID.x, 0, MID.y)))
		for s: float in [-1.0, 1.0]:
			k.bx("cal", minf(s * 0.40, s * E), -0.16, -E - 0.02, maxf(s * 0.40, s * E), 0.004, -E + 0.03, 0.004, "b")
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(MID.x, 0, MID.y)))
	k.lathe("cal", PackedVector2Array([v2(0.60, -0.16), v2(0.60, 0.0), v2(0.63, 0.03), v2(0.62, 0.07), v2(0.56, 0.085), v2(0.0, 0.085)]), 40)
	k.band("brass", Cd.ring(40, 0.54), Cd.ring(40, 0.50), 0.088, true)
	k.put(Parts.cushion(k, "vt.cr", 0.74, 0.74, 0.20, "gilt"), Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0, 0.085, 0)))
	k.sol_cyl(Vector3(0, -0.2, 0), 0.62, 0.30)
	k.pop()
	var fl := Flow.new()
	for i in 12:
		var a := TAU * i / 12.0
		var d := Vector3(cos(a), 0, sin(a))
		fl.arc(Vector3(MID.x, 0.03, MID.y) + d * 0.60, d * 0.62 + Vector3(0, 1.45, 0), -0.045, 0.007, 0.020)
	fl.build(z, "Home", {"flutter": 0.004, "opacity": 0.55, "tint": Vector3(0.80, 0.92, 0.96), "far": 60.0})
	_beds(z, k)
	_pieces(z, k)
	_dice(z, k)
	z.thing({"id": "harem.court.board", "p": Vector3(MID.x, 0.2, MID.y - 4.0), "kind": "look", "reach": 7.0})
	z.thing({"id": "harem.court.home", "p": Vector3(MID.x, 0.3, MID.y), "kind": "sit", "reach": 2.2})


## the colours of the four go round the four gardens between: crimson turns white by way of pink, white gold, gold blue by way of green, and blue crimson again
const WHEEL := [
	[["poppy", "cup.cr", "boon.cr"], ["cup.cr", "cup.mg", "fireweed"], ["cup.pk", "penst", "cup.mg"], ["cup.pk", "edel", "cup.wh"], ["snow", "cup.wh", "daisy", "lobelia"]],
	[["snow", "daisy", "cup.wh"], ["cup.wh", "spike", "edel"], ["cup.go", "daisy", "cup.wh"], ["cup.go", "boon.go", "stipa.go"], ["boon.sf", "cup.or", "cup.go"]],
	[["cup.or", "boon.go", "cup.go"], ["boon.gr", "cup.go", "fern"], ["boon.gr", "fan.g", "greens"], ["boon.tq", "cup.tq", "fan.t"], ["boon.bl", "cup.bl", "flax"]],
	[["cup.bl", "iris", "boon.bl"], ["cup.vi", "iris", "lupin"], ["boon.vi", "cup.vi", "aster"], ["cup.mg", "fireweed", "cup.vi"], ["boon.cr", "cup.cr", "poppy"]]]


static func _beds(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var tree := [["cherry", 0.40], ["haze", 0.38], ["bodhi", 0.19], ["maple", 0.50]]
	for a in 4:      # between arm a and the next
		var d: Vector2 = WAY[a]
		var e: Vector2 = WAY[(a + 1) % 4]
		var s := d + e
		var x0 := MID.x + (E if s.x > 0.0 else -F)
		var x1 := MID.x + (F if s.x > 0.0 else -E)
		var z0 := MID.y + (E if s.y > 0.0 else -F)
		var z1 := MID.y + (F if s.y > 0.0 else -E)
		for q: Array in [[x0, z0, x1, z0 + 0.26], [x0, z1 - 0.26, x1, z1], [x0, z0 + 0.26, x0 + 0.26, z1 - 0.26], [x1 - 0.26, z0 + 0.26, x1, z1 - 0.26]]:
			k.sb("cal", q[0], -0.05, q[1], q[2], 0.32, q[3], 0.025, "b")
		k.band("brass", Cd.rect2(x0 + 0.11, z0 + 0.11, x1 - 0.11, z1 - 0.11), Cd.rect2(x0 + 0.15, z0 + 0.15, x1 - 0.15, z1 - 0.15), 0.324, true)
		k.flat("soil", Cd.rect2(x0 + 0.2, z0 + 0.2, x1 - 0.2, z1 - 0.2), 0.20, true)
		k.sol_box(x0 + 0.2, -0.05, z0 + 0.2, x1 - 0.2, 0.32, z1 - 0.2)
		var room := Cd.rect2(x0 + 0.34, z0 + 0.34, x1 - 0.34, z1 - 0.34)
		var corner := MID + s * E
		var mid := v2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
		for i in 5:
			var b0 := PI * 0.5 * i / 5.0
			var b1 := PI * 0.5 * (i + 1) / 5.0
			var fan := PackedVector2Array([corner, corner + (d * cos(b0) + e * sin(b0)) * 14.0, corner + (d * cos(b1) + e * sin(b1)) * 14.0])
			for poly: PackedVector2Array in Geometry2D.intersect_polygons(fan, room):
				g.bed(WHEEL[a][i], poly, 0.20, 0.31, {"drift": 1.6, "s": 0.92, "keep": func(x: float, y: float) -> bool: return v2(x, y).distance_to(mid) < 0.55})
		g.put(tree[a][0], Vector3(mid.x, 0.18, mid.y), 0.7 * a, tree[a][1])
		k.sol_cyl(Vector3(mid.x, 0, mid.y), 0.22, 3.0)
		var out := MID + s * (F - 0.55)
		Garden.lamp(z, Vector3(out.x, 0.20, out.y), 2.3, "g.amber", "gilt", 1.5, 9.0)


## a piece: a hassock, as one sits on it as well
static func _piece(k: Cd, hue: String) -> String:
	var nm := "game_%s" % hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var pale := {"cr": "vt.go", "wh": "vt.gy", "sf": "vt.cr", "bl": "vt.wh"}
	p.lathe("vt.%s" % hue, PackedVector2Array([v2(0.27, 0.0), v2(0.315, 0.03), v2(0.318, 0.08), v2(0.27, 0.16), v2(0.215, 0.225)]), 28)
	p.lathe("gilt", PackedVector2Array([v2(0.213, 0.215), v2(0.238, 0.230), v2(0.238, 0.250), v2(0.213, 0.265)]), 28)
	p.lathe("vt.%s" % hue, PackedVector2Array([v2(0.215, 0.255), v2(0.270, 0.315), v2(0.302, 0.385), v2(0.290, 0.445), v2(0.225, 0.482), v2(0.030, 0.492), v2(0.0, 0.486)]), 28)
	for i in 14:      # tufted
		var a := TAU * i / 14.0
		p.tube(str(pale[hue]), PackedVector3Array([Vector3(cos(a) * 0.218, 0.258, sin(a) * 0.218), Vector3(cos(a) * 0.306, 0.385, sin(a) * 0.306), Vector3(cos(a) * 0.228, 0.487, sin(a) * 0.228), Vector3(cos(a) * 0.03, 0.496, sin(a) * 0.03)]), 0.007, 5)
		p.tube(str(pale[hue]), PackedVector3Array([Vector3(cos(a) * 0.272, 0.004, sin(a) * 0.272), Vector3(cos(a) * 0.322, 0.055, sin(a) * 0.322), Vector3(cos(a) * 0.216, 0.222, sin(a) * 0.216)]), 0.007, 5)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		Parts.tassel(p, str(pale[hue]), Vector3(cos(a) * 0.236, 0.245, sin(a) * 0.236), 0.55)
	p.lathe("gilt", PackedVector2Array([v2(0.030, 0.488), v2(0.034, 0.500), v2(0.022, 0.512), v2(0.0, 0.516)]), 14)
	return nm


static func _pieces(z: Node3D, k: Cd) -> void:
	for j in LEFT.size():
		var q: Array = LEFT[j]
		var c := ring(int(q[1]))
		k.put(_piece(k, DYE[int(q[0])]), Transform3D(Basis(Vector3.UP, j * 0.7), Vector3(c.x, 0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.31, 0.49)
	var c := ring(5)      # one of them has been sat on for a while: shoes, and a cup that has gone cold
	k.put(Parts.cup(k, "gz.tq", 0.08), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.08, 0.494, c.y - 0.06)))
	k.put(Sets.boots(k, "sf"), Transform3D(Basis(Vector3.UP, 2.4), Vector3(c.x + 0.10, 0.0, c.y + 0.56)))
	z.thing({"id": "harem.court.piece", "p": Vector3(c.x, 0.5, c.y), "kind": "sit", "reach": 2.0})


## three dice as long as bolsters, on a hide. Whoever throws them moves whoever's turn it is
static func _dice(z: Node3D, k: Cd) -> void:
	var c := Vector3(4.9, 0.0, 10.35)
	k.push(Transform3D(Basis(Vector3.UP, 0.10), c))
	var l := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		var r := 1.0 + 0.10 * sin(a * 3.0 + 0.6) + 0.05 * sin(a * 7.0)
		l.append(v2(cos(a) * 1.95 * r, sin(a) * 1.05 * r))
	k.flat("hide.#a8784a", l, 0.012, true)
	k.pop()
	var pips := [1, 2, 6, 5]                          # (as they go round)
	var dice: Array = []
	for j in 3:
		var w := Cd.new()
		w.bx("cal", -0.62, -0.105, -0.105, 0.62, 0.105, 0.105, 0.022)
		for s: float in [-1.0, 1.0]:
			w.bx("brass", s * 0.58 - 0.02, -0.109, -0.109, s * 0.58 + 0.02, 0.109, 0.109, 0.022)
		for f in 4:
			w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * f), Vector3.ZERO))
			var n: int = pips[f]
			for i in n:      # (eyes, of course)
				var x := (i - (n - 1) * 0.5) * 0.17
				w.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.105, 0.0)))
				w.lathe("pt.bk", PackedVector2Array([v2(0.055, 0.0), v2(0.050, 0.004), v2(0.030, 0.005)]), 18)
				w.lathe("gz.%s" % ["cr", "tq", "bl"][j], PackedVector2Array([v2(0.032, 0.004), v2(0.026, 0.007), v2(0.013, 0.008)]), 18)
				w.lathe("obs", PackedVector2Array([v2(0.014, 0.007), v2(0.010, 0.010), v2(0.0, 0.011)]), 12)
				w.pop()
			w.pop()
		dice.append(z.mover("Die%d" % j, w, Transform3D(Basis(Vector3.UP, 0.22 * (j - 1)), c + Vector3(-0.1 + 0.1 * j, 0.118, -0.44 + 0.44 * j)), false))
	k.sol_box(c.x - 0.8, 0.0, c.z - 0.62, c.x + 0.8, 0.22, c.z + 0.62)
	var lead: Array = []
	var at := [12, 30, 55, 70]
	for c2 in 4:
		var w := Cd.new()
		w.put(_piece(w, DYE[c2]), Transform3D.IDENTITY)
		w.lathe("gilt", PackedVector2Array([v2(0.07, 0.49), v2(0.10, 0.52), v2(0.06, 0.56), v2(0.02, 0.60), v2(0.035, 0.63), v2(0.0, 0.66)]), 16)      # (the one that leads has a knob)
		lead.append(z.mover("Lead%d" % c2, w, Transform3D(Basis.IDENTITY, path(c2, at[c2])), false))
	var taken := {}
	for q: Array in LEFT:
		var p := ring(int(q[1]))
		taken[Vector2i(roundi(p.x * 10.0), roundi(p.y * 10.0))] = true
	var st := {"t": -1.0, "who": 2, "go": 0, "hop": 0.0, "rest": 0.0, "face": [0, 1, 2], "from": [0.0, PI * 0.5, PI], "to": [0.0, PI * 0.5, PI], "seen": 0}
	for j in 3:
		(dice[j] as Node3D).rotate_object_local(Vector3.RIGHT, -float(st["to"][j]))
	var base: Array = []
	for j in 3:
		base.append(Transform3D(Basis(Vector3.UP, 0.22 * (j - 1)), c + Vector3(-0.1 + 0.1 * j, 0.118, -0.44 + 0.44 * j)))
	z.tick(func(dt: float) -> void:
		if float(st["t"]) >= 0.0:
			st["t"] = float(st["t"]) + dt
			var t := clampf(float(st["t"]) / 1.35, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - t, 2.2)
			for j in 3:
				var up := 0.42 * absf(sin(PI * 2.5 * t + 0.5 * j * (1.0 - t))) * (1.0 - t)
				var b: Transform3D = base[j]
				(dice[j] as Node3D).transform = Transform3D(b.basis * Basis(Vector3.UP, 0.5 * sin(6.0 * t) * (1.0 - t)) * Basis(Vector3.RIGHT, -lerpf(float(st["from"][j]), float(st["to"][j]), e)), b.origin + Vector3(0, up, 0))
			if float(st["t"]) > 1.8:
				st["t"] = -1.0
				var who := (int(st["who"]) + 1) % 4
				st["who"] = who
				if int(at[who]) >= 76:      # (home already: that one begins again)
					at[who] = 0
					(lead[who] as Node3D).position = path(who, 0)
				var go: int = mini(int(st["seen"]), 76 - int(at[who]))
				while go > 0 and int(at[who]) + go <= 68:      # (nobody may stand on another. One goes one further, and everybody pretends that was the throw)
					var p := path(who, int(at[who]) + go)
					if not taken.has(Vector2i(roundi(p.x * 10.0), roundi(p.z * 10.0))):
						break
					go += 1
				st["go"] = go
				st["hop"] = 0.0
		elif int(st["go"]) > 0:
			var who: int = st["who"]
			st["hop"] = float(st["hop"]) + dt / 0.36
			var t := minf(1.0, float(st["hop"]))
			var a := path(who, at[who])
			var b := path(who, int(at[who]) + 1)
			var n: Node3D = lead[who]
			n.position = a.lerp(b, smoothstep(0.0, 1.0, t)) + Vector3(0, 0.46 * 4.0 * t * (1.0 - t), 0)
			n.rotation.y = 0.35 * sin(PI * t)
			if t >= 1.0:
				at[who] = int(at[who]) + 1
				st["go"] = int(st["go"]) - 1
				st["hop"] = 0.0
				if z.host != null:
					z.host.sound("cushion", n.position, 0.3 if int(at[who]) < 76 else 1.0))
	var rng := RandomNumberGenerator.new()
	z.use(c + Vector3(0, 0.3, 0), "Throw the dice", func() -> bool:
		if float(st["t"]) >= 0.0 or int(st["go"]) > 0:
			return false
		var sum := 0
		for j in 3:
			var f := rng.randi() % 4
			sum += int(pips[f])
			var now := fposmod(float(st["to"][j]), TAU)
			st["from"][j] = now
			st["to"][j] = PI * 0.5 * f + TAU * (2 + j)
		st["seen"] = sum
		st["t"] = 0.0
		if z.host != null:
			z.host.sound("dice", c, 1.0)
		return true, {"reach": 3.0, "sub": "somebody has to"})
	z.thing({"id": "harem.court.dice", "p": c + Vector3(0, 0.3, 0), "kind": "use", "reach": 4.0})


# ------------------------------------------------------------------ the chamberlains' lodge: doors
const PLUM := "ta.#3b2140"


## a door that is nobody's: w by h, its foot at the origin, on a wall behind it
static func _adoor(k: Cd, w: float, h: float, head: String, style: int, key: String, trim: String, two := "gilt") -> String:
	var nm := ("adoor_%d_%d_%s_%d_%s_%s_%s" % [roundi(w * 100), roundi(h * 100), head, style, key, trim, two]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var shut := head in Cd.CLOSED
	var line := Cd.outline(head, w, h, 14)
	var c := v2(0.0, h * 0.5)
	p.plate(key, line, 0.012)
	p.mould(trim, Cd.grow(line, clampf(w * 0.10, 0.025, 0.13), shut), Cd.prof_flat(0.0, clampf(w * 0.10, 0.025, 0.13), 0.07, 0.012), shut)
	p.mould(two, line, Cd.prof_flat(0.0, clampf(w * 0.018, 0.006, 0.022), 0.05, 0.004), shut)
	match style:
		0:      # panels
			for s: float in [-1.0, 1.0]:
				for q: Array in [[0.06, 0.30], [0.35, 0.62], [0.67, 0.84]]:
					p.bx(key, minf(s * w * 0.05, s * w * 0.40), h * float(q[0]), 0.0, maxf(s * w * 0.05, s * w * 0.40), h * float(q[1]), 0.034, 0.014, "n")
					p.bx(two, minf(s * w * 0.12, s * w * 0.33), h * (float(q[0]) + 0.045), 0.02, maxf(s * w * 0.12, s * w * 0.33), h * (float(q[1]) - 0.045), 0.038, 0.006, "n")
		1:      # boards and iron
			for i in 5:
				p.bx(key, (-0.5 + 0.2 * i) * w + 0.006, 0.02 * h, 0.0, (-0.3 + 0.2 * i) * w - 0.006, h * (0.80 if head != "flat" else 0.985), 0.026, 0.005, "n")
			for y: float in [0.16, 0.46, 0.74]:
				p.bx("iron", -w * 0.48, h * y, 0.02, w * 0.36, h * y + 0.05 * minf(1.0, h * 0.5), 0.040, 0.004, "n")
				p.lathe_z("iron", Vector3(w * 0.36, h * y + 0.025 * minf(1.0, h * 0.5), 0.02), 0.055 * minf(1.0, w), 0.022, 12)
		2:      # bosses
			var n := maxi(2, int(w / 0.24))
			var m := maxi(2, int(h / 0.24))
			for i in n:
				for j in m:
					var q := v2((i + 0.5) / n - 0.5, (j + 0.5) / m) * v2(w, h)
					if Geometry2D.is_point_in_polygon(q, Cd.scaled(line, 0.90, c)):
						p.lathe_z(two, Vector3(q.x, q.y, 0.01), 0.055, 0.045, 12)
		3:      # one in the other in the other
			var keys := [two, key, trim, two, key]
			for i in 5:
				var f := 0.82 - 0.16 * i
				p.plate(str(keys[i]), Cd.scaled(line, f, c), 0.018 + 0.010 * i)
				p.mould(str(keys[(i + 1) % 5]), Cd.scaled(line, f, c), Cd.prof_flat(0.0, 0.02, 0.018 + 0.010 * i + 0.006, 0.003), shut)
		4:      # a star
			var r := w * 0.36
			p.plate(two, Cd.moved(Cd.outline("star", r * 2.0, r * 2.0, 4), v2(0, h * 0.52 - r)), 0.020)
			p.plate(trim, Cd.moved(Cd.outline("star", r * 1.4, r * 1.4, 4), v2(0, h * 0.52 - r * 0.7)), 0.030)
			p.lathe_z(two, Vector3(0, h * 0.52, 0.03), r * 0.26, 0.03, 16)
	var u := clampf(h * 0.5, 0.18, 1.0)
	p.ball("brass", Vector3(w * 0.36, h * 0.44, 0.075 * u + 0.02), 0.036 * u, 12)
	p.lathe_z("brass", Vector3(w * 0.36, h * 0.44, 0.02), 0.045 * u, 0.02, 14)
	return nm


static func _lodge(z: Node3D) -> void:
	var k: Cd = z.k
	var gold := {"head": "persian", "orders": [[0.12, -0.08, "gilt"], [0.18, 0.0, "gz.nv"], [0.05, 0.05, "gilt"]], "rev": "gbeat"}
	var st := {
		"floor": {"key": "plank"},
		"bands": [[0.0, 0.36, "cu.bk"], [0.36, 0.41, "gilt", 0.02], [0.41, 99.0, PLUM]],
		"door": {"h": {"head": "trap", "orders": [[0.13, -0.04, "pt.bk"], [0.03, 0.0, "gilt"]], "rev": "pt.wh"}},
		"at": {"harem.golden": gold, "harem.court": {"head": "persian", "orders": [[0.14, -0.06, "gz.tq"], [0.04, 0.0, "gilt"]], "rev": "cal"}},
		"corn": {"steps": ["gilt", "pt.#5a3560", "gilt"], "n": 3, "dx": 0.06, "dy": 0.09},
		"ceil": {"k": "flat", "key": "pt.#241428"}}
	var r := Rooms.dress(z, "harem.lodge", st)
	k.sol_floor(r["poly"], 0.0)
	z.probe(Vector3(12.85, 2.4, -19.0), Vector3(13.6, 5.4, 11.4), {"interior": true, "box": true, "off": Vector3(0.6, -0.6, 1.8)})
	# the carpet knows which of them are real
	var P: PackedVector2Array = r["poly"]
	k.flat("rp.#4a2a5c", Cd.inset(P, 0.35), 0.012, true)
	k.band("rp.go", Cd.inset(P, 0.45), Cd.inset(P, 0.53), 0.0145, true)
	k.band("rp.#7a4a86", Cd.inset(P, 0.62), Cd.inset(P, 0.86), 0.0145, true)
	var ways := [Garden.snake([v2(7.6, -13.8), v2(7.9, -15.4), v2(9.6, -17.6), v2(12.4, -18.7), v2(16.0, -19.1), v2(19.2, -19.0)], 0.3),
		Garden.snake([v2(15.0, -13.8), v2(14.8, -15.4), v2(13.9, -17.4), v2(12.6, -18.6)], 0.3), Garden.snake([v2(8.0, -15.0), v2(9.6, -15.5), v2(12.6, -15.3), v2(14.8, -14.9)], 0.3)]
	for w: Array in [[0.52, "rp.#6b4a78", 0.018], [0.26, "wo.#a58cab", 0.023]]:
		for i in ways.size():
			var l: PackedVector2Array = ways[i]
			for j in l.size() - 1:
				var a := l[j]
				var b := l[j + 1]
				var n := v2(-(b - a).y, (b - a).x).normalized()
				var h0 := float(w[0]) * (1.0 + 0.16 * sin(j * 1.7 + i))
				var h1 := float(w[0]) * (1.0 + 0.16 * sin((j + 1) * 1.7 + i))
				k.flat(w[1], PackedVector2Array([a - n * h0, a + n * h0, b + n * h1, b - n * h1]), float(w[2]) + 0.0006 * i, true)
	_beds_in_doors(z, k)
	# the walls. Nobody knows any more what was behind all of them
	Sets.on(z, r, 3, func(_L: float) -> void:      # west: a door in a door in a door
		var q := [[3.3, 4.15, "persian", "lq.#1f4a5e", "gilt"], [2.15, 2.90, "persian", "lq.#b5442e", "pt.wh"], [1.34, 1.90, "persian", "lq.#d9a13a", "pt.nv"], [0.80, 1.18, "persian", "lq.#2f7a5c", "gilt"], [0.46, 0.70, "persian", "lq.#7a3a86", "pt.wh"], [0.24, 0.38, "persian", "lq.#d9c9a8", "pt.bk"], [0.10, 0.17, "persian", "lq.#1b1a1f", "gilt"]]
		for i in q.size():
			var d: Array = q[i]
			k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.034 * i)))
			var line := Cd.outline(d[2], d[0], d[1], 16)
			k.plate(d[3], line, 0.014)
			k.mould(d[4], Cd.grow(line, 0.045 * float(d[0]) + 0.012, false), Cd.prof_flat(0.0, 0.045 * float(d[0]) + 0.012, 0.050, 0.008), false)
			var u := clampf(float(d[1]) * 0.4, 0.05, 1.0)
			k.ball("brass", Vector3(float(d[0]) * 0.42, float(d[1]) * 0.42, 0.03 + 0.05 * u), 0.038 * u + 0.002, 12)
			for y: float in [0.14, 0.62]:
				k.bx("brass", -float(d[0]) * 0.49, float(d[1]) * y, 0.012, -float(d[0]) * 0.49 + 0.20 * float(d[0]), float(d[1]) * y + 0.05 * u, 0.022, 0.002, "n")
			k.pop()
		for q2: Array in [[-3.9, 0.0, 0.92, 2.30, "trap", 1, "lq.#6b2f3a", "pt.bk"], [-4.95, 0.62, 0.54, 0.54, "circle", 3, "lq.#d9a13a", "gz.tq"], [3.55, 0.0, 0.62, 3.75, "flat", 0, "lq.#c9d3c0", "lq.#2f5a4a"], [4.75, 0.0, 1.10, 1.50, "round", 2, "lq.#25406e", "gilt"], [4.65, 2.35, 0.80, 1.10, "step", 4, "lq.#b5442e", "pt.wh"]]:
			k.put(_adoor(k, q2[2], q2[3], q2[4], q2[5], q2[6], q2[7]), Transform3D(Basis.IDENTITY, Vector3(q2[0], q2[1], 0.0))))
	Sets.on(z, r, 2, func(_L: float) -> void:      # south, between the real ones (x runs from east to west)
		k.put(_adoor(k, 1.42, 1.42, "circle", 3, "lq.#1f6a6e", "pt.wh", "brass"), Transform3D(Basis.IDENTITY, Vector3(-0.05, 0.95, 0.0)))
		k.put(_adoor(k, 0.44, 0.36, "flat", 1, "lq.#d9a13a", "pt.bk"), Transform3D(Basis.IDENTITY, Vector3(-0.05, 0.0, 0.0)))
		k.push(Transform3D(Basis(Vector3.BACK, 0.20), Vector3(-4.45, 0.10, 0.0)))      # for whoever comes home leaning
		k.put(_adoor(k, 0.96, 2.35, "flat", 0, "lq.#8a3a4e", "lq.#d9c9a8"), Transform3D.IDENTITY)
		k.pop()
		k.put(_adoor(k, 0.62, 0.90, "persian", 4, "lq.#25406e", "gilt"), Transform3D(Basis.IDENTITY, Vector3(-5.95, 2.95, 0.0)))
		k.put(_adoor(k, 0.50, 1.62, "trap", 2, "lq.#2f5a4a", "pt.wh"), Transform3D(Basis.IDENTITY, Vector3(-6.05, 0.0, 0.0)))
		_who_is_in(k, Vector3(1.86, 1.02, 0.0)))
	Sets.on(z, r, 1, func(_L: float) -> void:      # east, on both sides of the golden one
		k.put(_adoor(k, 1.02, 2.05, "persian", 0, "lq.#2f7a5c", "gilt"), Transform3D(Basis.IDENTITY, Vector3(-4.1, 2.35, 0.0)))      # two metres up; there is a ladder
		k.push(Transform3D(Basis(Vector3.UP, 0.0), Vector3(-4.1, 0.0, 0.62)))
		for s: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.24, 0.0, 0.0), Vector3(s * 0.22, 2.55, -0.55)]), 0.024, 7, true)
		for i in 8:
			k.tube("maho", PackedVector3Array([Vector3(-0.24, 0.26 + 0.29 * i, -0.056 - 0.0625 * i), Vector3(0.24, 0.26 + 0.29 * i, -0.056 - 0.0625 * i)]), 0.015, 6, true)
		k.pop()
		k.push(Transform3D(Basis(Vector3.BACK, PI), Vector3(3.0, 4.72, 0.0)))      # and one stands on its head
		k.put(_adoor(k, 0.98, 2.25, "trap", 4, "lq.#7a3a86", "gz.sf"), Transform3D.IDENTITY)
		k.pop()
		k.put(_adoor(k, 0.34, 0.34, "round", 1, "lq.#c9782a", "pt.wh"), Transform3D(Basis.IDENTITY, Vector3(3.35, 0.0, 0.0)))      # the cat's
		k.put(_adoor(k, 0.78, 1.95, "step", 3, "lq.#d9c9a8", "lq.#b5442e"), Transform3D(Basis.IDENTITY, Vector3(4.55, 0.0, 0.0))))
	k.put(Street._cat(k, 4), Transform3D(Basis(Vector3.UP, 1.1), Vector3(18.6, 0.02, -15.4)))
	# one more, in the ceiling, and a ladder up to it that leads nowhere either
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(10.4, 4.985, -21.6)))
	k.put(_adoor(k, 0.96, 1.30, "flat", 1, "lq.#b5442e", "pt.wh"), Transform3D.IDENTITY)
	k.pop()
	# what hangs there: every key of the house, on one ring
	k.push(Transform3D(Basis.IDENTITY, Vector3(12.85, 0.0, -18.6)))
	k.tube("iron", PackedVector3Array([Vector3(0, 5.0, 0), Vector3(0, 4.30, 0)]), 0.014, 6)
	for i in 3:
		var a := TAU * i / 3.0
		k.tube("iron", PackedVector3Array([Vector3(0, 4.34, 0), Vector3(cos(a) * 0.92, 3.72, sin(a) * 0.92)]), 0.009, 5)
	var hoop := PackedVector3Array()
	for i in 49:
		hoop.append(Vector3(cos(TAU * i / 48.0) * 0.94, 3.70, sin(TAU * i / 48.0) * 0.94))
	k.tube("brass", hoop, 0.030, 10)
	for i in 14:
		var a := TAU * i / 14.0
		k.put(_key(k, i % 4), Transform3D(Basis(Vector3.UP, -a + PI * 0.5 + 0.25 * sin(i * 2.0)).scaled(Vector3.ONE * (0.86 + 0.16 * sin(i * 1.7))), Vector3(cos(a) * 0.94, 3.70, sin(a) * 0.94)))
	k.pop()
	z.omni(Vector3(12.85, 3.15, -18.6), WARM, 3.4, 11.0, {"shadow": true, "gi": 1.5, "fog": 0.5, "size": 0.06, "flick": 0.2})
	z.omni(Vector3(8.6, 2.6, -22.0), WARM, 0.8, 6.0, {"gi": 1.0, "fog": 0.2})
	z.omni(Vector3(17.4, 2.6, -16.0), WARM, 0.8, 6.0, {"gi": 1.0, "fog": 0.2})
	# the one on duty
	Rooms.furnish(z, r, [["xanadu_common_desk", 3.6, 1.35, 205], ["xanadu_common_stool", 3.95, 0.55, 20], ["xanadu_common_hour_drum", -4.6, 3.6, 40]], {"cr": "vi"})
	z.thing({"id": "harem.lodge.doors", "p": Vector3(6.4, 1.8, -19.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "harem.lodge.keys", "p": Vector3(12.85, 3.2, -18.6), "kind": "look", "reach": 6.0})
	z.thing({"id": "harem.lodge.leaning", "p": Vector3(17.3, 1.2, -13.7), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.lodge.track", "p": Vector3(11.0, 0.05, -18.2), "kind": "look", "reach": 2.6})
	z.use(Vector3(6.3, 1.2, -19.0), "Try the door", func() -> bool:
		if z.host != null:
			z.host.sound("door_locked", Vector3(6.3, 1.2, -19.0), 0.7)
			z.host.toast("It is a door. Behind it is a door.")
		return true, {"reach": 2.0, "sub": "which one?"})


## a key as long as an arm, hanging by its bow; in the bow a lamp
static func _key(k: Cd, j: int) -> String:
	var nm := "bigkey_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var L := 0.86
	var bow := PackedVector3Array()
	for i in 33:
		var a := TAU * i / 32.0
		var r := 0.105 + (0.020 * absf(cos(a * 2.0)) if j % 2 else 0.018 * cos(a * 3.0))
		bow.append(Vector3(cos(a) * r, -0.135 + sin(a) * r, 0))
	p.tube("brass", bow, 0.014, 8)
	p.ball(["g.amber", "g.rose", "g.lime", "g.sky"][j], Vector3(0, -0.135, 0), 0.062, 14)
	p.lathe("brass", PackedVector2Array([v2(0.012, -L), v2(0.020, -L + 0.02), v2(0.016, -L + 0.05), v2(0.016, -0.34), v2(0.032, -0.32), v2(0.018, -0.30), v2(0.030, -0.27), v2(0.016, -0.245)]), 12)
	var bit := [[0.0, 0.10], [0.03, 0.13], [0.06, 0.08], [0.09, 0.14], [0.12, 0.10]]
	for i in bit.size():
		var w: float = bit[(i + j) % 5][1]
		p.bx("brass", 0.010, -L + 0.06 + 0.032 * i, -0.007, w, -L + 0.086 + 0.032 * i, 0.007, 0.002)
	return nm


## who is in and who is out: a house with holes in it on the left, a painted garden on the right, and somebody for everybody
static func _who_is_in(k: Cd, c: Vector3) -> void:
	k.push(Transform3D(Basis.IDENTITY, c))
	var W := 1.12
	k.bx("maho", -W - 0.05, -0.05, 0.0, W + 0.05, 1.45, 0.030, 0.012, "n")
	k.plate("pt.wh", Cd.rect2(-W, 0.0, 0.0, 1.40), 0.034)
	k.plate("pt.#7fa86a", Cd.rect2(0.0, 0.0, W, 0.62), 0.034)
	k.plate("pt.#a9c9d6", Cd.rect2(0.0, 0.62, W, 1.40), 0.034)
	for q: Array in [[0.20, 0.62, 0.26, "pt.#5a7f8c"], [0.62, 0.62, 0.36, "pt.#6d8a94"], [0.95, 0.62, 0.22, "pt.#8aa5ad"]]:
		k.plate(q[3], PackedVector2Array([v2(float(q[0]) - 0.20, q[1]), v2(minf(W, float(q[0]) + 0.20), q[1]), v2(float(q[0]) + 0.02, float(q[1]) + float(q[2]))]), 0.036)
	for x: float in [-W + 0.02, -0.84, -0.56, -0.28, -0.02]:
		k.bx("pt.nv", x - 0.008, 0.0, 0.034, x + 0.008, 1.40, 0.040, 0.0, "n")
	for i in 6:
		k.bx("pt.nv", -W, 0.004 + 0.279 * i, 0.034, 0.0, 0.018 + 0.279 * i, 0.040, 0.0, "n")
	var dye := ["pt.cr", "pt.sf", "pt.bl", "pt.vi", "pt.gr", "pt.tq", "pt.pk", "pt.ma", "pt.go"]
	for i in 34:
		var out := i in [3, 8, 11, 17, 21, 22, 30]
		var p := v2(-W + 0.16 + 0.28 * (i % 4) - 0.02 + 0.08 * ((i / 4) % 2), 0.06 + 0.279 * (i / 8)) if not out else v2(0.12 + 0.14 * [3, 8, 11, 17, 21, 22, 30].find(i), 0.10 + 0.09 * (i % 5))
		k.push(Transform3D(Basis.IDENTITY, Vector3(p.x, p.y, 0.064)))
		k.lathe(dye[i % 9], PackedVector2Array([v2(0.026, 0.0), v2(0.024, 0.03), v2(0.013, 0.078), v2(0.010, 0.084)]), 12)
		k.ball("pt.#d9a988" if i % 3 else "pt.#a8744e", Vector3(0, 0.100, 0), 0.0185, 10)
		k.lathe(dye[(i * 4 + 2) % 9], PackedVector2Array([v2(0.021, 0.106), v2(0.020, 0.118), v2(0.0, 0.126)]), 12)
		k.tube("brass", PackedVector3Array([Vector3(0, 0.09, -0.012), Vector3(0, 0.09, -0.034)]), 0.003, 5)
		k.pop()
	k.pop()


## the north side is one long cupboard: four doors have a bed behind them, and three have not
static func _beds_in_doors(z: Node3D, k: Cd) -> void:
	var Z0 := -24.6
	var Z1 := -23.44
	k.push(Transform3D(Basis.IDENTITY, Vector3(12.85, 0.0, Z1)))      # (its front: x from the middle)
	var xs := [-5.10, -1.70, 1.70, 5.10]
	var holes: Array = []
	for x: float in xs:
		holes.append(Cd.moved(Cd.outline("persian", 2.12, 1.72, 14), v2(x, 0.56)))
	k.skin("lq.#2c1830", -6.75, 6.75, 0.0, 3.35, holes)
	k.bx("gilt", -6.75, 0.36, -0.01, 6.75, 0.40, 0.02, 0.0, "n")
	k.sweep("gilt", PackedVector2Array([v2(-6.75, 0.0), v2(6.75, 0.0)]), PackedVector2Array([v2(0.0, -0.14), v2(0.03, -0.13), v2(0.05, -0.05), v2(0.10, 0.0), v2(0.0, 0.0)]), 3.35)
	k.flat("lq.#2c1830", Cd.rect2(-6.75, Z0 - Z1, 6.75, 0.10), 3.35, true)
	k.sol_box(-6.75, 0.0, Z0 - Z1, 6.75, 0.62, 0.0)
	for i in 4:
		var x: float = xs[i]
		var hue: String = ["lq.#1f4a5e", "lq.#b5442e", "lq.#2f7a5c", "lq.#7a3a86"][i]
		k.mould("gilt", Cd.moved(Cd.outline("persian", 2.12, 1.72, 14), v2(x, 0.56)), Cd.prof_flat(0.0, 0.05, 0.03, 0.008), false)
		# the box
		k.rule("plank", Cd.up3(Cd.moved(Cd.outline("persian", 2.12, 1.72, 14), v2(x, 0.56)), 0.0), Cd.up3(Cd.moved(Cd.outline("persian", 2.12, 1.72, 14), v2(x, 0.56)), -1.02), -1.0)
		k.quad("plank", Vector3(x - 1.06, 0.56, 0.0), Vector3(x + 1.06, 0.56, 0.0), Vector3(x + 1.06, 0.56, -1.02), Vector3(x - 1.06, 0.56, -1.02), Vector3.UP)
		k.plate(["da.#1f6a6e", "da.go", "da.#7a3a4e", "da.nv"][i], Cd.moved(Cd.outline("persian", 2.12, 1.72, 14), v2(x, 0.56)), -1.02)
		k.put(Parts.cushion(k, "wo.#e6dcc8", 1.98, 0.90, 0.20, "wo.#b09a86"), Transform3D(Basis.IDENTITY, Vector3(x, 0.56, -0.51)))
		k.put(Parts.cushion(k, ["wo.#1f4a5e", "wo.#b5442e", "wo.#2f7a5c", "wo.#7a3a86"][i], 1.42, 0.86, 0.13, "wo.#d9b35c"), Transform3D(Basis.IDENTITY, Vector3(x + 0.26 * (1 if i % 2 else -1), 0.74, -0.51)))
		k.put(Parts.cushion(k, "mu.wh", 0.42, 0.62, 0.15, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(x - 0.80 * (1 if i % 2 else -1), 0.75, -0.51)))
		k.put(Parts.arm_lamp(k, "g.amber", "brass"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3(x - 0.62 * (1 if i % 2 else -1), 1.52, -1.0)))
		# its doors: open, ajar, shut
		var e: float = [1.9, 0.55, 2.3, 0.0][i]
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.UP, s * -e * (1.0 if s > 0.0 else 0.85)), Vector3(x + s * 1.07, 0.56, 0.03)))
			var half := PackedVector2Array()
			var full := Cd.outline("persian", 2.10, 1.70, 14)
			for q in full:
				if q.x * s >= -1e-4:
					half.append(v2(q.x - s * 1.07, q.y))
			if half.size() > 2:
				k.plate(hue, half, 0.012)
				k.plate(hue, half, -0.012, {"back": true})
				k.mould("gilt", half, Cd.prof_flat(0.0, 0.03, 0.020, 0.004), true)
			k.pop()
		z.thing({"id": "harem.lodge.bed.%d" % (i + 1), "p": Vector3(12.85 + x, 0.9, Z1 - 0.2), "kind": "sit", "reach": 2.0})
	for q: Array in [[-3.40, 0.86, 2.45, "trap", 0, "lq.#d9a13a", "pt.bk"], [0.0, 0.80, 2.60, "round", 4, "lq.#1f6a6e", "gilt"], [3.40, 0.86, 2.30, "step", 1, "lq.#b5442e", "pt.wh"]]:
		k.put(_adoor(k, q[1], q[2], q[3], q[4], q[5], q[6]), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, 0.0)))
	for i in 4:      # and over every bed a small one, for what one has
		k.put(_adoor(k, 0.56, 0.56, ["oct", "circle", "star", "foil"][i], 3, ["lq.#d9c9a8", "lq.#25406e", "lq.#c9782a", "lq.#2f5a4a"][i], "gilt"), Transform3D(Basis.IDENTITY, Vector3(xs[i], 2.52, 0.0)))
	k.pop()
	k.quad(PLUM, Vector3(6.1, 3.35, Z0 + 0.01), Vector3(19.6, 3.35, Z0 + 0.01), Vector3(19.6, 5.0, Z0 + 0.01), Vector3(6.1, 5.0, Z0 + 0.01), Vector3.BACK)
	for i in 9:      # what does not fit in stands on top
		var w: float = [0.62, 0.9, 0.5, 0.74, 0.42, 0.86, 0.6, 0.7, 0.5][i]
		var x := 7.0 + 1.42 * i
		k.bx(["le.cr", "le.gr", "le.nv", "maho", "le.or"][i % 5], x, 3.352, -24.45, x + w, 3.352 + 0.24 + 0.05 * (i % 3), -23.85, 0.03)
		k.bx("brass", x + w * 0.5 - 0.05, 3.46, -23.86, x + w * 0.5 + 0.05, 3.53, -23.835, 0.006)


# ------------------------------------------------------------------ the Golden Way
## The road from the Dome is lined with gold leaf, and everything that has passed along it in three hundred years has taken some away: at the height of the litter's poles
## it is worn through to the red. The lamps used to be held by maids, all night, until somebody's mother had their arms cast and let them go to bed
static func _golden(z: Node3D) -> void:
	var k: Cd = z.k
	var P: PackedVector2Array = Rooms.rec(z, "harem.golden")["poly"]
	var up := func(q: Vector2, y: float) -> Vector3: return Vector3(q.x, y, q.y)
	var H0 := 1.6
	# across: t 0 the north side, 1 the south. A its section at the Dome, B at the lodge
	var sec: Array = [v2(0.0, 0.0), v2(0.0, 0.30), v2(0.0, 0.34), v2(0.0, 2.42), v2(0.0, 2.50)]
	for i in range(1, 16):
		var a := PI * i / 16.0
		sec.append(v2(0.5 - 0.5 * cos(a), 2.50 + 1.12 * pow(sin(a), 0.85)))
	sec.append_array([v2(1.0, 2.50), v2(1.0, 2.42), v2(1.0, 0.34), v2(1.0, 0.30), v2(1.0, 0.0)])
	var at := func(s: float, t: float, y: float) -> Vector3:
		return (up.call(P[0].lerp(P[1], t), H0 + y) as Vector3).lerp(up.call(P[3].lerp(P[2], t), y), s)
	var strip := func(key: String, i0: int, i1: int, sg: float) -> void:
		for c in 6:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for i in range(i0, i1 + 1):
				A.append(at.call(c / 6.0, sec[i].x, sec[i].y))
				B.append(at.call((c + 1) / 6.0, sec[i].x, sec[i].y))
			k.rule(key, A, B, sg)
	strip.call("cu.bk", 0, 1, 1.0)
	strip.call("gilt", 1, 2, 1.0)
	strip.call("gbeat", 2, 3, 1.0)
	strip.call("gilt", 3, 4, 1.0)
	strip.call("gbeat", 4, 20, 1.0)
	strip.call("gilt", 20, 21, 1.0)
	strip.call("gbeat", 21, 22, 1.0)
	strip.call("gilt", 22, 23, 1.0)
	strip.call("cu.bk", 23, 24, 1.0)
	# ribs of the same, and the red where the leaf has gone
	for j in 9:
		var s := (j + 0.5) / 9.0
		var pts := PackedVector3Array()
		var ns := PackedVector3Array()
		for i in range(4, 21):
			var p: Vector3 = at.call(s, sec[i].x, sec[i].y)
			pts.append(p)
			ns.append(((at.call(s, 0.5, 2.3) as Vector3) - p).normalized())
		k.strap("gilt", pts, ns, 0.16, 0.05)
	for t: float in [0.0, 1.0]:
		var inn: Vector3 = ((at.call(0.5, 0.5, 1.0) as Vector3) - (at.call(0.5, t, 1.0) as Vector3)).normalized() * 0.006
		for q: Array in [[1.06, 0.15, 0.0, 1.0, 3.0], [1.52, 0.10, 0.06, 0.94, 7.0], [0.62, 0.05, 0.2, 0.9, 11.0]]:
			for i in 90:
				var s0 := i / 90.0
				var s1 := (i + 1) / 90.0
				if s0 < float(q[2]) or s1 > float(q[3]):
					continue
				var f := func(s: float) -> float: return float(q[1]) * maxf(0.0, 0.62 + 0.40 * sin(s * 31.0 + float(q[4])) + 0.35 * sin(s * 83.0 + t * 2.0) + 0.2 * sin(s * 190.0))
				var h0: float = f.call(s0)
				var h1: float = f.call(s1)
				if h0 + h1 < 0.03:
					continue
				var a: Vector3 = (at.call(s0, t, float(q[0]) - h0) as Vector3) + inn
				var b: Vector3 = (at.call(s1, t, float(q[0]) - h1) as Vector3) + inn
				var c: Vector3 = (at.call(s1, t, float(q[0]) + h1 * 0.8) as Vector3) + inn
				var d: Vector3 = (at.call(s0, t, float(q[0]) + h0 * 0.8) as Vector3) + inn
				k.quad("pt.#7a2418", a, b, c, d, inn.normalized())
	# the ramp: red stone, with coins let into it so that nobody slips
	var A := PackedVector3Array([at.call(0.0, 0.0, 0.0), at.call(0.0, 1.0, 0.0)])
	var B := PackedVector3Array([at.call(1.0, 0.0, 0.0), at.call(1.0, 1.0, 0.0)])
	for c in 8:
		var a := PackedVector3Array([A[0].lerp(B[0], c / 8.0), A[1].lerp(B[1], c / 8.0)])
		var b := PackedVector3Array([A[0].lerp(B[0], (c + 1) / 8.0), A[1].lerp(B[1], (c + 1) / 8.0)])
		k.rule("reda", a, b, -1.0)
		k.sol_hull(PackedVector3Array([a[0], a[1], b[0], b[1], a[0] - Vector3(0, 0.5, 0), a[1] - Vector3(0, 0.5, 0), b[0] - Vector3(0, 0.5, 0), b[1] - Vector3(0, 0.5, 0)]))
		for t: float in [0.0, 1.0]:
			var o: Vector3 = ((at.call(0.5, t, 1.0) as Vector3) - (at.call(0.5, 0.5, 1.0) as Vector3)).normalized() * 0.4
			var q0: Vector3 = at.call(c / 8.0, t, -0.4)
			var q1: Vector3 = at.call((c + 1) / 8.0, t, -0.4)
			k.sol_hull(PackedVector3Array([q0, q1, q0 + o, q1 + o, q0 + Vector3(0, 4.2, 0), q1 + Vector3(0, 4.2, 0), q0 + o + Vector3(0, 4.2, 0), q1 + o + Vector3(0, 4.2, 0)]))
	var coin := "way_coin"
	if not k.has_part(coin):
		var p := k.piece(coin, 22.0)
		p.lathe("brass", PackedVector2Array([v2(0.050, 0.0), v2(0.048, 0.006), v2(0.041, 0.007), v2(0.039, 0.0045), v2(0.0, 0.005)]), 14)
	for i in 420:
		var s := fposmod(i * 0.6180339, 1.0) * 0.96 + 0.02
		var t := fposmod(i * 0.7548777, 1.0) * 0.90 + 0.05
		var n: Vector3 = ((at.call(s, 1.0, 0.0) as Vector3) - (at.call(s, 0.0, 0.0) as Vector3)).cross((at.call(1.0, t, 0.0) as Vector3) - (at.call(0.0, t, 0.0) as Vector3)).normalized()
		n = n if n.y > 0.0 else -n
		k.put(coin, Transform3D(Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, i * 1.1), at.call(s, t, 0.001)))
	# its two ends
	for e in 2:
		var a := P[0] if e == 0 else P[2]
		var b := P[1] if e == 0 else P[3]
		var y := H0 if e == 0 else 0.0
		var mid := (P[0] + P[1] + P[2] + P[3]) * 0.25
		var fr := Cd.wall_frame(a, b, mid, y)
		var L := a.distance_to(b)
		var door := v2(34.1, -22.9) if e == 0 else v2(20.1, -19.0)
		var s := (fr.affine_inverse() * Vector3(door.x, y, door.y)).x
		var gap := absf((fr.affine_inverse() * Vector3(door.x, y, door.y)).z)
		var op := {"s": s, "w": 2.4, "h": 3.2, "head": "persian", "orders": [[0.12, -0.05, "gilt"], [0.14, 0.03, "gz.nv"], [0.04, 0.03, "gilt"]], "rev": "gbeat", "deep": maxf(0.12, gap)}
		var out := PackedVector2Array()
		for q: Vector2 in sec:
			out.append(v2(q.x * L, q.y))
		k.push(fr)
		for poly: PackedVector2Array in Geometry2D.clip_polygons(out, Cd.hole(op)):
			k.plate("gbeat", poly, 0.0)
		k.opening(op)
		k.walls_solid(L, 0.0, 4.2, [op], 0.4)
		k.pop()
	Rooms.shade_top(z, P, 5.6)
	for j in 4:      # (no sun in here)
		var a := P[j]
		var b := P[(j + 1) % 4]
		var o := (a + b) * 0.5 - (P[0] + P[1] + P[2] + P[3]) * 0.25
		o = o.normalized() * 0.4
		if j % 2:
			(z.sh as Cd).quad("shade", Vector3(a.x + o.x, -1.0, a.y + o.y), Vector3(b.x + o.x, -1.0, b.y + o.y), Vector3(b.x + o.x, 5.6, b.y + o.y), Vector3(a.x + o.x, 5.6, a.y + o.y), Vector3(o.x, 0, o.y))
	# the arms
	for t: float in [0.0, 1.0]:
		for j in 4:
			var s := 0.14 + 0.24 * j + (0.06 if t > 0.5 else 0.0)
			var p: Vector3 = at.call(s, t, 1.72)
			var n: Vector3 = ((at.call(s, 0.5, 1.72) as Vector3) - p).normalized()
			n.y = 0.0
			k.put(_arm(k, j % 2), Transform3D(Basis.looking_at(-n.normalized(), Vector3.UP), p))
			if (j + int(t)) % 2 == 0:
				z.omni(p + n * 0.46 + Vector3(0, 0.52, 0), Color(1.0, 0.70, 0.36), 0.95, 5.5, {"shadow": j == 2, "gi": 1.2, "fog": 0.5, "flick": 0.7})
	z.probe(Vector3(28.2, 2.6, -21.0), Vector3(16.0, 6.4, 10.0), {"interior": true, "box": true, "ambc": Color(1.0, 0.72, 0.36), "ambe": 0.16})
	z.thing({"id": "harem.golden.arms", "p": at.call(0.38, 0.0, 1.9), "kind": "look", "reach": 3.4})
	z.thing({"id": "harem.golden.worn", "p": at.call(0.62, 1.0, 1.1), "kind": "look", "reach": 2.6})
	z.thing({"id": "harem.golden.coins", "p": at.call(0.5, 0.5, 0.1), "kind": "look", "reach": 2.4})


## a forearm of brass out of the wall, holding a lamp as one holds a flower. Their sleeves are all different; there were eight of them
static func _arm(k: Cd, j: int) -> String:
	var nm := "lamp_arm_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe_z("gilt", Vector3(0, 0, 0.0), 0.145, 0.03, 24)
	p.lathe_z("gbeat", Vector3(0, 0, 0.02), 0.110, 0.03, 24)
	var bell := 0.030 if j else 0.012      # (a wide sleeve, a narrow one)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.16), Vector3(0, 0.0, 0.03)))
	p.lathe("gbeat", PackedVector2Array([v2(0.088, 0.0), v2(0.086, 0.05), v2(0.080 + bell, 0.17), v2(0.086 + bell, 0.185), v2(0.082 + bell, 0.195), v2(0.055, 0.16)]), 20)
	for i in 7 + 4 * j:
		var a := TAU * i / (7 + 4 * j)
		p.ball("gilt", Vector3(cos(a) * (0.088 + bell), 0.186, sin(a) * (0.088 + bell)), 0.010, 8)
	p.pop()
	p.tube("gbeat", PackedVector3Array([Vector3(0, -0.02, 0.14), Vector3(0, -0.045, 0.24), Vector3(0, -0.030, 0.34), Vector3(0, 0.035, 0.415), Vector3(0, 0.075, 0.435)]), [0.050, 0.049, 0.040, 0.030, 0.031], 14, true)
	p.push(Transform3D(Basis.from_scale(Vector3(0.96, 1.15, 0.62)), Vector3(0, 0.118, 0.437)))
	p.ball("gbeat", Vector3.ZERO, 0.046, 14)
	p.pop()
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.02, 0.488), Vector3(0, 0.42, 0.488)]), [0.012, 0.010], 10, true)
	for i in 4:
		var y := 0.086 + 0.024 * i
		var r: float = [0.0100, 0.0112, 0.0115, 0.0108][i]
		p.tube("gbeat", PackedVector3Array([Vector3(-0.036, y - 0.004, 0.452), Vector3(-0.031, y, 0.488), Vector3(-0.010, y + 0.002, 0.513), Vector3(0.016, y + 0.001, 0.507), Vector3(0.026, y - 0.002, 0.484)]), [r * 1.05, r, r, r, r * 0.8], 9, true)
	p.tube("gbeat", PackedVector3Array([Vector3(0.036, 0.100, 0.438), Vector3(0.040, 0.140, 0.462), Vector3(0.026, 0.178, 0.490), Vector3(0.008, 0.196, 0.506)]), [0.014, 0.0125, 0.0115, 0.009], 9, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0.488)))
	p.lathe("gilt", PackedVector2Array([v2(0.010, -0.02), v2(0.030, 0.0), v2(0.066, 0.020), v2(0.072, 0.034), v2(0.060, 0.036), v2(0.030, 0.020), v2(0.0, 0.018)]), 20)
	p.lathe("g.flame", PackedVector2Array([v2(0.012, 0.022), v2(0.027, 0.050), v2(0.026, 0.075), v2(0.012, 0.115), v2(0.0, 0.150)]), 12)
	p.pop()
	return nm


# ------------------------------------------------------------------ the damsels' school: inside the dulcimer
const WAIST := 0.80


## how far its sides come in, z metres from the middle: a waist, and round shoulders
static func side(w: float) -> float:
	var a := absf(w)
	var d := WAIST * (0.5 + 0.5 * cos(PI * clampf((a - 1.35) / 3.4, 0.0, 1.0)))
	if a > 10.4:
		d += 1.6 - sqrt(maxf(0.0, 1.6 * 1.6 - (a - 10.4) * (a - 10.4)))
	return d + 0.04


static func _school(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.school")
	var X0 := 10.4
	var X1 := 19.6
	var H := 6.85
	k.sol_floor(r["poly"], 0.0)
	var ws := PackedFloat32Array()
	for i in 97:
		ws.append(lerpf(-12.0, 12.0, i / 96.0))
	# its back, in two matched halves with a line of stringing between, and its belly
	var plan := PackedVector2Array()
	for w in ws:
		plan.append(v2(X1 - side(w), w))
	for i in range(96, -1, -1):
		plan.append(v2(X0 + side(ws[i]), ws[i]))
	k.flat("mapl", plan, 0.0, true)
	for q: Array in [[0.13, "pt.bk"], [0.10, "cal"], [0.05, "pt.cr"]]:
		k.flat(q[1], Cd.rect2(15.0 - float(q[0]), -11.9, 15.0 + float(q[0]), 11.9), 0.004 + 0.004 * (0.13 - float(q[0])) / 0.08, true)
	var roses := [v2(15.0, -5.4), v2(15.0, 5.4)]
	for poly: PackedVector2Array in Rooms.cut(plan, [Cd.moved(Cd.ring(48, 1.5), roses[0]), Cd.moved(Cd.ring(48, 1.5), roses[1])]):
		k.flat("spru", poly, H, false)
	# the ribs: two boards of figured wood bent over a hot iron
	var gap := 1.35
	for s: float in [-1.0, 1.0]:
		var X := X0 if s < 0.0 else X1
		for part in 2 if s < 0.0 else 1:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for w in ws:
				if s < 0.0 and (part == 0 and w > -gap + 0.12 or part == 1 and w < gap - 0.12):
					continue
				var ww := clampf(w, -12.0, -gap) if s < 0.0 and part == 0 else (clampf(w, gap, 12.0) if s < 0.0 else w)
				A.append(Vector3(X - s * side(ww), 0.0, ww))
				B.append(Vector3(X - s * side(ww), H, ww))
			k.rule("mapl", A, B, s)
			# the lining, cut half through every hand's breadth so that it would take the bend
			for q: Array in [[0.0, 0.20], [H - 0.22, H]]:
				var a0 := PackedVector3Array()
				var a1 := PackedVector3Array()
				var b1 := PackedVector3Array()
				for p in A:
					var o := Vector3(-s * 0.075, 0, 0)
					a0.append(p + Vector3(0, q[0], 0) + o)
					a1.append(p + Vector3(0, q[1], 0) + o)
					b1.append(p + Vector3(0, q[1] if float(q[0]) == 0.0 else q[0], 0))
				k.rule("spru", a0, a1, s)
				if float(q[0]) == 0.0:
					k.rule("spru", a1, b1, s)
				else:
					k.rule("spru", b1, a0, s)
				for i in range(1, A.size()):
					if A[i].distance_to(A[i - 1]) < 0.02:
						continue
					var m := (A[i] + A[i - 1]) * 0.5
					var dir := (A[i] - A[i - 1]).normalized()
					var n := dir.cross(Vector3.UP)
					if n.dot(Vector3(15.0, 0, m.z * 0.6) - m) < 0.0:
						n = -n
					var c := m + Vector3(-s * 0.075, 0, 0) + n * 0.003
					k.quad("pt.#3a2412", c - dir * 0.006 + Vector3(0, float(q[0]) + 0.02, 0), c + dir * 0.006 + Vector3(0, float(q[0]) + 0.02, 0), c + dir * 0.006 + Vector3(0, float(q[1]) - 0.02, 0), c - dir * 0.006 + Vector3(0, float(q[1]) - 0.02, 0), n)
			for i in A.size() - 1:
				if i % 6 == 0:
					var b := mini(i + 6, A.size() - 1)
					var o := Vector3(s * 0.5, 0, 0)
					k.sol_hull(PackedVector3Array([A[i], A[b], A[i] + o, A[b] + o, B[i], B[b], B[i] + o, B[b] + o]))
	# the side at its waist is flat, and the way in goes through it
	var fr := Cd.wall_frame(v2(X0 + WAIST + 0.04, -12.0), v2(X0 + WAIST + 0.04, 12.0), v2(15.0, 0.0), 0.0)
	var op := {"s": 12.0, "w": 2.0, "h": 3.0, "head": "persian", "orders": [[0.10, -0.05, "pt.bk"], [0.05, 0.0, "cal"], [0.05, 0.0, "pt.cr"]], "rev": "spru", "deep": X0 + WAIST + 0.04 - 9.7}
	k.push(fr)
	k.skin("mapl", 12.0 - gap, 12.0 + gap, 0.0, H, [Cd.hole(op)])
	k.opening(op)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_box(X0 - 0.6, 0.0, minf(s * 1.0, s * gap), X0 + WAIST + 0.04, 3.2, maxf(s * 1.0, s * gap))
	k.sol_box(X0 - 0.6, 2.75, -gap, X0 + WAIST + 0.04, 3.4, gap)
	# the end blocks; in the northern the door
	var st := {"door": {"h": {"head": "trap", "orders": [[0.12, -0.04, "pt.bk"], [0.03, 0.0, "cal"]], "rev": "spru"}}}
	for j: int in [0, 2]:
		Valide._by_hand(z, r, j, st, float(r["h"]), func(holes: Array, L: float) -> void:
			k.skin("mapl", 1.55, L - 1.55, 0.0, H, holes)
			for q: Array in [[0.0, 0.22], [H - 0.22, H]]:
				if float(q[0]) > 0.1 or holes.is_empty():
					k.bx("spru", 1.4, q[0], 0.0, L - 1.4, q[1], 0.08, 0.01, "n"))
	for j: int in [1, 3]:
		var a: Vector2 = r["poly"][j]
		var b: Vector2 = r["poly"][(j + 1) % 4]
		Rooms._shade(z, a.distance_to(b), float(r["h"]) + 0.8, Cd.wall_frame(a, b, r["c"], 0.0), Rooms.doors(r, a, b, st))
	# the bars under the belly, thinned out towards their ends
	for w: float in [-10.6, -8.1, -2.7, 0.0, 2.7, 8.1, 10.6]:
		var x0 := X0 + side(w) + 0.02
		var x1 := X1 - side(w) - 0.02
		var under := PackedVector3Array()
		var over := PackedVector3Array()
		for i in 41:
			var t := i / 40.0
			var x := lerpf(x0, x1, t)
			var e := minf(t, 1.0 - t) * (x1 - x0)
			under.append(Vector3(x, H - 0.07 - 0.27 * smoothstep(0.25, 1.5, e), w))
			over.append(Vector3(x, H + 0.01, w))
		var d := Vector3(0, 0, 0.075)
		for s: float in [-1.0, 1.0]:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for i in 41:
				A.append(under[i] + d * s)
				B.append(over[i] + d * s)
			k.rule("spru", A, B, s)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for i in 41:
			A.append(under[i] - d)
			B.append(under[i] + d)
		k.rule("spru", A, B, 1.0)
	# six posts carry the strings' weight down through the box (the bridges stand over them, on the roof)
	for x: float in [13.7, 16.7]:
		for w: float in [-8.1, 0.0, 8.1]:
			k.lathe_at("spru", v2(x, w), PackedVector2Array([v2(0.13, 0.0), v2(0.13, 0.06), v2(0.095, 0.10), v2(0.10, 3.4), v2(0.095, H - 0.40), v2(0.13, H - 0.36), v2(0.13, H - 0.30)]), 20)
			k.sol_cyl(Vector3(x, 0, w), 0.13, 3.0)
	# the roses, and the light through them
	var nm := _rose(k)
	for j in 2:
		var c: Vector2 = roses[j]
		k.put(nm, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, H + 0.01, c.y)))
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		k.lathe("spru", PackedVector2Array([v2(1.5, H), v2(1.5, H + 0.14)]), 48, 0.0, TAU, true)
		k.lathe("pt.wh", PackedVector2Array([v2(1.56, H + 0.14), v2(1.56, 8.30)]), 48, 0.0, TAU, true)
		k.band("spru", Cd.ring(48, 1.56), Cd.ring(48, 1.5), H + 0.14, true)
		k.pop()
		k.lathe_at("win", c, PackedVector2Array([v2(0.0, 8.28), v2(1.56, 8.28)]), 48)
		z.area(Vector3(c.x, H - 0.25, c.y), Vector3.DOWN, 2.4, 2.4, Color(1.0, 0.94, 0.82), 1.7, 14.0, {"role": "day", "gi": 1.6, "fog": 0.5})
		z.glass_sun("Rose%d" % j, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, H + 0.02, c.y)), 3.0, 3.0, "gl_rosa", 95.0, Vector3(X0, 0, -12.0), Vector3(X1, H, 12.0), {"round": true, "k": 0.0030, "mean": Color(1.0, 0.72, 0.42), "back_r": 12.0})
	z.probe(Vector3(15.0, 3.4, 0.0), Vector3(9.4, 7.4, 24.2), {"interior": true, "box": true, "off": Vector3(-0.8, -0.6, 1.6)})
	# the maker's label, where one can read it through the southern rose from above, as on any other
	k.flat("page.b", Cd.rect2(13.95, 6.35, 16.05, 7.65), 0.010, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(15.0, 0.0145, 7.65)))
	k.song("ink.w", "damsel", -0.94, 0.78, 0.24, 0.0, 1.88)
	k.song("ink.w", "vision", -0.94, 0.40, 0.24, 0.0, 1.88)
	k.pop()
	for i in 9:
		k.flat("pt.cr", Cd.moved(Cd.ring(10, 0.022), v2(14.52 + 0.12 * i, 7.44)), 0.0135, true)
	_ten(z, k)
	z.thing({"id": "harem.school.label", "p": Vector3(15.0, 0.1, 7.0), "kind": "read", "reach": 2.8})
	z.thing({"id": "harem.school.rose", "p": Vector3(15.0, 6.6, 5.4), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.school.posts", "p": Vector3(13.7, 1.6, 0.0), "kind": "look", "reach": 2.6})


## the rose: rings, circles, leaves and a star, cut out of one thin board (tools/art.js gl_rosa is its shadow). 1.5 m in radius, facing +z
static func _rose(k: Cd) -> String:
	if k.has_part("rosa"):
		return "rosa"
	var p := k.piece("rosa", 0.0)
	var R := 1.5
	var flat_ring := func(c: Vector2, r: float, w: float, n: int, key: String, z0: float) -> void:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, c.y, 0.0)))
		p.lathe(key, PackedVector2Array([v2(r + w * 0.5, -0.05 + z0), v2(r + w * 0.5, z0), v2(r - w * 0.5, z0), v2(r - w * 0.5, -0.05 + z0)]), n)
		p.pop()
	for q: Array in [[0.985, 0.05], [0.72, 0.055], [0.42, 0.055], [0.17, 0.04]]:
		flat_ring.call(Vector2.ZERO, R * float(q[0]), float(q[1]), 60, "mapl", 0.0)
	for i in 24:
		var a := TAU * i / 24.0
		flat_ring.call(v2(cos(a), sin(a)) * R * 0.855, R * 0.100, 0.022, 18, "mapl", -0.004)
		p.lathe_z("mapl", Vector3(cos(a) * R * 0.855, sin(a) * R * 0.855, -0.03), R * 0.034, 0.025, 10)
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var d := v2(cos(a), sin(a))
		var n := v2(-d.y, d.x)
		var l := PackedVector2Array()
		for u in 13:
			var t := u / 12.0
			l.append(d * R * lerpf(0.42, 0.72, t) + n * R * 0.078 * sin(PI * t))
		for u in range(11, 0, -1):
			var t := u / 12.0
			l.append(d * R * lerpf(0.42, 0.72, t) - n * R * 0.078 * sin(PI * t))
		p.mould("mapl", l, PackedVector2Array([v2(0.0, -0.045), v2(0.0, 0.0), v2(0.022, 0.0), v2(0.022, -0.045)]), true)
		var b0 := d * R * 0.44
		var b1 := d * R * 0.70
		p.plate("mapl", PackedVector2Array([b0 - n * 0.008, b1 - n * 0.008, b1 + n * 0.008, b0 + n * 0.008]), -0.002)
		var s0 := v2(cos(TAU * i / 12.0), sin(TAU * i / 12.0)) * R * 0.42      # the star: every fifth joined
		var s1 := v2(cos(TAU * (i + 5) / 12.0), sin(TAU * (i + 5) / 12.0)) * R * 0.42
		var e := (s1 - s0).normalized()
		var m := v2(-e.y, e.x) * 0.012
		p.plate("mapl", PackedVector2Array([s0 - m, s1 - m, s1 + m, s0 + m]), -0.006 - 0.0004 * i)
	return "rosa"


## a dulcimer to hang on a wall or lay on a stand: strings up (+y), its long side to the front (+z)
static func dulcimer(k: Cd, body := "maho", s := 1.0) -> String:
	var nm := ("dulci_%s_%d" % [body, roundi(s * 100)]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.push(Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	var A := PackedVector2Array([v2(-0.27, -0.20), v2(0.27, -0.20), v2(0.47, 0.20), v2(-0.47, 0.20)])
	p.prism(body, A, 0.0, 0.070)
	p.flat("spru", Cd.inset(A, 0.018), 0.0715, true)
	for x: float in [-0.13, 0.13]:
		p.flat("pt.bk", Cd.moved(Cd.ring(18, 0.036), v2(x, 0.02)), 0.0735, true)
		p.flat("gilt", Cd.moved(Cd.outline("star", 0.052, 0.052, 3), v2(x, 0.02 - 0.026)), 0.0745, true)
		p.push(Transform3D(Basis(Vector3.UP, signf(x) * -0.46), Vector3(signf(x) * 0.245, 0.0725, 0.0)))
		p.bx("cal", -0.007, 0.0, -0.18, 0.007, 0.022, 0.18, 0.004)
		p.pop()
	for i in 15:
		var w := lerpf(-0.17, 0.17, i / 14.0)
		var h := lerpf(0.27, 0.47, (w + 0.20) / 0.40) - 0.030
		p.tube("brass" if i % 2 else "silv", PackedVector3Array([Vector3(-h, 0.076, w), Vector3(-0.245, 0.0955, w), Vector3(0.245, 0.0955, w), Vector3(h, 0.076, w)]), 0.0012, 3)
		for x: float in [-1.0, 1.0]:
			p.bx("brass", x * h - 0.004, 0.07, w - 0.004, x * h + 0.004, 0.092, w + 0.004, 0.0)
	p.pop()
	return nm


## ten of the twenty sleep here (the others have mothers in the town), and each of the ten has a hole the size of a coin beside her pillow, to look out by
static func _ten(z: Node3D, k: Cd) -> void:
	var red := "wo.#b3202c"
	for i in 10:
		var w := -10.05 + 2.23 * i
		var x := 19.6 - maxf(side(w - 0.5), side(w + 0.5)) - 0.14
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0.0, w)))      # (its head to the wall: +z is into the room, the wall behind)
		k.sb("maho", -0.50, 0.14, 0.0, 0.50, 0.30, 2.02, 0.03)
		for s: float in [-1.0, 1.0]:
			for y: float in [0.05, 1.96]:
				k.lathe_at("maho", v2(s * 0.46, y), PackedVector2Array([v2(0.030, 0.0), v2(0.040, 0.03), v2(0.034, 0.12), v2(0.034, 0.46 if y > 1.0 else 0.86), v2(0.048, 0.49 if y > 1.0 else 0.89), v2(0.0, 0.54 if y > 1.0 else 0.95)]), 12)
		k.bx("maho", -0.46, 0.34, 0.035, 0.46, 0.80, 0.065, 0.01)
		k.put(Parts.cushion(k, "mu.wh", 0.94, 1.92, 0.17, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.30, 1.02)))
		k.put(Parts.cushion(k, red, 0.98, 1.24, 0.12, "wo.#e6d8bb"), Transform3D(Basis.IDENTITY, Vector3(0, 0.45, 1.34)))
		k.put(Parts.cushion(k, "mu.wh", 0.60, 0.36, 0.14, "mu.wh"), Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.3)), Vector3(0.02, 0.455, 0.34)))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, PI if i % 3 == 0 else 0.0), Vector3(0, 1.62, 0.02)))      # hers, over her bed
		k.put(dulcimer(k, ["maho", "lq.#1f4a5e", "lq.#2f5a4a", "maho", "lq.#8a3a4e"][i % 5], 1.0), Transform3D.IDENTITY)
		k.pop()
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.30, 0.98, 0.012)))      # the hole
		k.lathe("brass", PackedVector2Array([v2(0.062, 0.0), v2(0.060, 0.012), v2(0.046, 0.016), v2(0.040, 0.004), v2(0.040, -0.10)]), 18)
		k.lathe("win", PackedVector2Array([v2(0.040, -0.09), v2(0.0, -0.09)]), 18)
		k.pop()
		# what she has beside her
		k.sb("maho", 0.62, 0.0, 0.08, 1.12, 0.46, 0.52, 0.02)
		k.bx("brass", 0.84, 0.30, 0.515, 0.90, 0.36, 0.530, 0.004)
		var at := Vector3(0.87, 0.462, 0.30)
		match i:
			0:
				k.put(Parts.cup(k, "gz.wh", 0.09), Transform3D(Basis.IDENTITY, at))
			1:      # a ball of wool and what it is becoming
				k.ball("wo.#d9a13a", at + Vector3(0.08, 0.055, 0), 0.055, 12)
				k.bx("wo.#d9a13a", 0.68, 0.462, 0.12, 0.86, 0.476, 0.40, 0.006)
			2:      # a doll
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.35), at + Vector3(0, 0.0, -0.10)))
				k.lathe("sk.tq", PackedVector2Array([v2(0.075, 0.0), v2(0.060, 0.08), v2(0.026, 0.17), v2(0.018, 0.18)]), 14)
				k.ball("mu.cm", Vector3(0, 0.212, 0), 0.038, 12)
				k.lathe("wo.#1f1a1a", PackedVector2Array([v2(0.041, 0.205), v2(0.040, 0.235), v2(0.0, 0.258)]), 12)
				k.pop()
			3:
				for b in 4:
					k.bx(["le.cr", "le.gr", "le.nv", "le.or"][b], 0.70 + 0.01 * b, 0.462 + 0.036 * b, 0.14, 0.92 - 0.008 * b, 0.496 + 0.036 * b, 0.42, 0.004)
			4:      # a jar with a lid, for something that hops
				k.lathe_at("gz.#bcd8d0", v2(at.x, at.z), PackedVector2Array([v2(0.055, at.y), v2(0.065, at.y + 0.02), v2(0.065, at.y + 0.12), v2(0.050, at.y + 0.14), v2(0.054, at.y + 0.15), v2(0.0, at.y + 0.155)]), 16)
			5:
				k.put(Parts.dish(k, "plum", 0.12, "gz.nv"), Transform3D(Basis.IDENTITY, at))
			6:      # letters
				for b in 7:
					k.bx("page.a", 0.72 + 0.012 * sin(b * 2.0), 0.462 + 0.004 * b, 0.16, 0.94 + 0.012 * sin(b * 2.0), 0.4655 + 0.004 * b, 0.40, 0.0)
				k.tube("sk.cr", PackedVector3Array([Vector3(0.70, 0.468, 0.28), Vector3(0.70, 0.496, 0.28), Vector3(0.97, 0.496, 0.28), Vector3(0.97, 0.468, 0.28)]), 0.006, 5)
			7:
				k.put(Parts.jar(k, 0.20, "gz.pk", "gilt"), Transform3D(Basis.IDENTITY, at))
				for b in 3:
					k.tube("pt.#5a7a4a", PackedVector3Array([at + Vector3(0, 0.18, 0), at + Vector3(0.05 * (b - 1), 0.34, 0.02), at + Vector3(0.09 * (b - 1), 0.40, 0.05)]), 0.004, 4)
					k.ball("wo.#e58aa0", at + Vector3(0.09 * (b - 1), 0.41, 0.05), 0.028, 9)
			8:      # hers is packed. It has been for some time
				k.bx("wo.#d9c19a", 0.66, 0.462, 0.12, 1.06, 0.64, 0.46, 0.07)
				k.tube("rope", PackedVector3Array([Vector3(0.64, 0.55, 0.29), Vector3(0.86, 0.66, 0.29), Vector3(1.08, 0.55, 0.29)]), 0.010, 6)
			9:
				k.put(Parts.stand_lamp(k, 0.4, "g.amber", "brass"), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.6), at))
		k.put(Sets.boots(k, ["cr", "tq", "sf", "nv", "gr"][i % 5]), Transform3D(Basis(Vector3.UP, 0.4 * sin(i * 1.9)).scaled(Vector3.ONE * 0.72), Vector3(-0.30, 0.0, 2.24)))
		k.pop()
		z.thing({"id": "harem.school.bed.%d" % (i + 1), "p": Vector3(x - 1.0, 0.6, w), "kind": "sit", "reach": 1.8})
	# where they play: along the other side, one behind the other
	for i in 8:
		var w: float = [-9.9, -8.0, -6.1, -4.2, 4.2, 6.1, 8.0, 9.9][i]
		var x := 10.4 + side(w) + 1.45
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, w)))      # (+z to the east; whoever plays sits with her back to the side)
		for s: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.30, 0.0, -0.16), Vector3(s * 0.22, 0.44, 0.10)]), 0.016, 7, true)
			k.tube("maho", PackedVector3Array([Vector3(s * 0.30, 0.0, 0.16), Vector3(s * 0.22, 0.44, -0.10)]), 0.016, 7, true)
		k.put(dulcimer(k, "maho", 1.0), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.44, 0)))
		k.sol_box(-0.46, 0.0, -0.20, 0.46, 0.55, 0.20)
		k.put(Parts.cushion(k, red, 0.62, 0.56, 0.18, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.72)))
		for s: float in [-1.0, 1.0]:      # her two hammers
			k.tube("cal", PackedVector3Array([Vector3(s * 0.10, 0.562, -0.10), Vector3(s * 0.05, 0.566, 0.10)]), [0.0035, 0.0055], 6, true)
		k.pop()
		if i % 2:
			z.use(Vector3(x, 0.7, w), "Play what you know", func() -> bool:
				if z.host != null:
					z.host.sound("dulcimer", Vector3(x, 0.7, w), 0.8)
				return true, {"reach": 1.9, "sub": "somebody is always listening"})
	# her mistress teaches from the end; the instrument in the niche behind is nobody's
	z.prop("xanadu_court_dulcimer_shrine", Vector3(15.0, 0.0, 11.05), PI, 1.0)
	k.sol_box(13.9, 0.0, 10.25, 16.1, 1.2, 11.85)
	k.put(Parts.cushion(k, "vt.cr", 1.0, 0.86, 0.22, "gilt"), Transform3D(Basis.IDENTITY, Vector3(15.0, 0.0, 9.55)))
	k.push(Transform3D(Basis(Vector3.UP, -0.55) * Basis(Vector3.RIGHT, -0.20), Vector3(13.25, 0.02, 9.95)))      # somebody dropped a plectrum in here once. It is used for the cakes
	var l := PackedVector2Array()
	for i in 30:
		var a := TAU * i / 30.0
		l.append(v2(sin(a) * 0.42 * (1.0 - 0.28 * cos(a)), 0.50 - cos(a) * 0.50))
	k.plate("gz.#8a5a24", l, 0.018)
	k.plate("gz.#8a5a24", l, -0.018, {"back": true})
	k.pop()
	for w: float in [-10.9, 10.7]:
		z.omni(Vector3(12.6, 2.4, w), WARM, 1.2, 7.5, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.4})
		k.put(Parts.stand_lamp(k, 2.1, "ln.sf", "brass"), Transform3D(Basis.IDENTITY, Vector3(12.6, 0, w)))
	z.omni(Vector3(15.0, 4.6, 0.0), WARM, 1.7, 11.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.4, "shadow": true})
	k.push(Transform3D(Basis.IDENTITY, Vector3(15.0, H_LAMP, 0.0)))
	k.put(Parts.glass_lamp(k, 1.9, 1.3, "ln.or", "brass"), Transform3D.IDENTITY)
	k.pop()
	z.thing({"id": "harem.school.holes", "p": Vector3(19.0, 1.0, -3.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "harem.school.shrine", "p": Vector3(15.0, 1.4, 11.0), "kind": "look", "reach": 3.6})
	z.thing({"id": "harem.school.plectrum", "p": Vector3(13.25, 0.5, 9.95), "kind": "look", "reach": 2.2})
	z.thing({"id": "harem.school.packed", "p": Vector3(18.6, 0.7, 8.6), "kind": "look", "reach": 2.2})


const H_LAMP := 6.52
