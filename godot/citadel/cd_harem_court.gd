extends RefCounted
## THE HOUSEHOLD'S COURT (2026-12-25, its second version). *A game played by nobody one can see.* The floor of the court is a pachisi board, laid in travertine and slate as
## the great ones are, with a cross on every square where nobody may be taken. Its pieces are what one sits on: sixteen stools of four stones, each too heavy for one person.
## The four families have been at the same game for nine years, and nobody has ever seen a piece move *(p)*. The dice lie on a table in the shade; anybody may throw them.
## Nothing happens as long as one looks: the piece goes when the last eye has been taken off it (the tick in `_dice`).
## Between the arms of the board lie four gardens, one to a family and each of one colour: gold, crimson, blue; and a white one, for people who can only come out in the evening.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Bowl := preload("res://citadel/cd_z_bowl.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const WARM := Color(1.0, 0.78, 0.52)
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const MID := Vector2(-1.0, 0.0)
const SQ := 0.88                                     # one square
const E := 1.32                                      # half an arm's width
const F := 8.36                                      # from the middle to an arm's end
const PALE := "trav"
const LINE := "cu.#2a2825"
const WALK := "cu.#6f695e"
const KERB := "cu.#8b8475"
const IVORY := "pt.#dccfb2"
const STONES := ["porph", "marm", "basp", "serp"]    # whose arm: the first consort's to the north, then with the sun the school's, the Valide's, the second consort's
const WAY := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
# who is standing where on the ring (the four that lead are not in it): whose, square
const LEFT := [[0, 14], [0, 27], [0, 45], [1, 22], [1, 36], [1, 61], [2, 50], [2, 5], [2, 57], [3, 64], [3, 10], [3, 31]]
const LEAD := [12, 30, 55, 70]                       # how far those four have come
const HOME := 76
const TABLE := Vector3(4.9, 0.0, 10.35)
const NAMES := ["Nothing", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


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


## where a piece of family c is after p squares: once round, then up the middle of its own arm, over the stones, and home
static func path(c: int, p: int) -> Vector3:
	if p <= 68:
		var q := ring(17 * c + 8 + p)
		return Vector3(q.x, 0.0, q.y)
	if p < HOME:
		var q := cell(c, 0, 8 - (p - 69))
		return Vector3(q.x, 0.0, q.y)
	return Vector3(MID.x, 0.095, MID.y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	k.sol_box(-11.4, -0.6, -12.4, 9.4, -0.12, 12.4)
	board(k, true)
	_home(z, k)
	_gardens(z, k)
	_stools(z, k)
	_dice(z, k)
	z.thing({"id": "harem.court.board", "p": Vector3(MID.x, 0.2, MID.y - 4.0), "kind": "look", "reach": 7.0})
	z.thing({"id": "harem.court.home", "p": Vector3(MID.x, 0.3, MID.y), "kind": "look", "reach": 3.0})


## the floor, the kerbs, the water: also what is seen of it from the hills (cd_shell_harem.gd `stand_in`)
static func board(k: Cd, solid := false) -> void:
	for q: Array in [[-11.4, -12.4, 9.4, -F], [-11.4, F, 9.4, 12.4], [-11.4, -F, MID.x - F, F], [MID.x + F, -F, 9.4, F]]:
		k.flat(WALK, Cd.rect2(q[0], q[1], q[2], q[3]), 0.0, true)
		if solid:
			k.sol_box(q[0], -0.3, q[1], q[2], 0.0, q[3])
	var h := SQ * 0.5
	var g := 0.019                                   # half a line
	for a in 4:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * a), Vector3(MID.x, 0, MID.y)))      # (its arm now goes north: -z)
		for u: int in [-1, 1]:
			k.flat(LINE, Cd.rect2(u * SQ - h, -F, u * SQ + h, -E), -0.004, true)
			if solid:
				k.sol_box(u * SQ - h, -0.3, -F, u * SQ + h, 0.0, -E)
		k.flat(LINE, Cd.rect2(-h, -F, h, -F + SQ), -0.004, true)
		if solid:
			k.sol_box(-h, -0.3, -F, h, 0.0, -F + SQ)
		for v in range(2, 10):
			for u in range(-1, 2):
				if u == 0 and v < 9:      # the home stretch goes over water, stone by stone, and these are the family's own
					k.bx(STONES[a], -0.30, -0.18, -SQ * v - 0.30, 0.30, 0.0, -SQ * v + 0.30, 0.012, "b")
					if solid:
						k.sol_box(-0.30, -0.3, -SQ * v - 0.30, 0.30, 0.0, -SQ * v + 0.30)
					continue
				var c := v2(SQ * u, -SQ * v)
				k.flat(PALE if (u + v) % 2 == 0 else STONES[a], Cd.rect2(c.x - h + g, c.y - h + g, c.x + h - g, c.y + h - g), 0.0, true)      # (every other square of the family's own stone)
				if u == 0 or v == 6:      # (nobody may be taken here)
					var r := h - g
					var w := 0.011
					for s: float in [-1.0, 1.0]:
						k.flat(LINE, PackedVector2Array([c + v2(-r, -s * r + s * w), c + v2(-r + w, -s * r), c + v2(r, s * r - s * w), c + v2(r - w, s * r)]), 0.0025, true)
		# the water of the home stretch, its kerbs, the grating it goes down by
		k.flat("wa.basin", Cd.rect2(-0.40, -SQ * 8.5 + 0.02, 0.40, -E), -0.045, true)
		for s: float in [-1.0, 1.0]:
			k.bx(KERB, s * 0.42 - 0.022, -0.16, -SQ * 8.5, s * 0.42 + 0.022, 0.004, -E, 0.003, "b")
		for i in 14:
			k.bx("bron", -0.40 + 0.8 * i / 13.0 - 0.008, -0.03, -SQ * 8.5 - 0.02, -0.40 + 0.8 * i / 13.0 + 0.008, 0.004, -SQ * 8.5 + 0.16, 0.0)
		for s: float in [-1.0, 1.0]:
			k.bx(KERB, minf(s * 0.40, s * E), -0.16, -E - 0.02, maxf(s * 0.40, s * E), 0.004, -E + 0.03, 0.003, "b")
		k.pop()
	k.flat("wa.basin", Cd.moved(Cd.rect2(-E, -E, E, E), MID), -0.045, true)
	var cross := PackedVector2Array([v2(-E, -F), v2(E, -F), v2(E, -E), v2(F, -E), v2(F, E), v2(E, E), v2(E, F), v2(-E, F), v2(-E, E), v2(-F, E), v2(-F, -E), v2(-E, -E)])
	for a in 4:      # one line of bronze round the end of every arm
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * a), Vector3(MID.x, 0, MID.y)))
		k.flat("bron", Cd.rect2(-E, -F - 0.055, E, -F - 0.030), 0.003, true)
		k.pop()
	for q: Rect2 in beds():
		var o := 0.30
		var b := q.end
		for r: Array in [[q.position.x, q.position.y, b.x, q.position.y + o], [q.position.x, b.y - o, b.x, b.y], [q.position.x, q.position.y + o, q.position.x + o, b.y - o], [b.x - o, q.position.y + o, b.x, b.y - o]]:
			k.bx(KERB, r[0], -0.05, r[1], r[2], 0.36, r[3], 0.018, "b")
		k.flat("soil", Cd.rect2(q.position.x + 0.2, q.position.y + 0.2, b.x - 0.2, b.y - 0.2), 0.22, true)
		if solid:
			k.sol_box(q.position.x, -0.05, q.position.y, b.x, 0.36, b.y)


## the four gardens, with the sun from north-east
static func beds() -> Array:
	var out: Array = []
	for a in 4:
		var s: Vector2 = (WAY[a] as Vector2) + (WAY[(a + 1) % 4] as Vector2)
		var p := MID + s * E
		var q := MID + s * F
		out.append(Rect2(minf(p.x, q.x), minf(p.y, q.y), F - E, F - E))
	return out


# ------------------------------------------------------------------ the middle
## a drum of black stone that is always wet. It says nothing about who has won: a piece that has come home is taken off by somebody, and begins again
static func _home(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(MID.x, 0, MID.y)))
	k.lathe("basp", PackedVector2Array([v2(0.56, -0.16), v2(0.575, 0.0), v2(0.60, 0.055), v2(0.592, 0.080), v2(0.565, 0.092), v2(0.30, 0.095), v2(0.0, 0.095)]), 64)
	k.sol_cyl(Vector3(0, -0.2, 0), 0.60, 0.295)
	k.pop()
	var fl := Flow.new()
	for a in 4:      # a thread of water shows every family its own way home
		var d := Vector3((WAY[a] as Vector2).x, 0, (WAY[a] as Vector2).y)
		fl.arc(Vector3(MID.x, 0.07, MID.y) + d * 0.585, d * 0.62 + Vector3(0, 1.75, 0), -0.045, 0.005, 0.013)
	fl.build(z, "Home", {"flutter": 0.003, "opacity": 0.55, "tint": Vector3(0.80, 0.90, 0.92), "far": 60.0})


# ------------------------------------------------------------------ the gardens
static func _gardens(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var j := 0
	for q: Rect2 in beds():
		var mid := q.get_center()
		var inn := Rect2(q.position + v2(0.30, 0.30), q.size - v2(0.60, 0.60))
		var y := 0.20
		var w := 0.40
		var a := inn.position + v2(w, w) * 0.5
		var b := inn.end - v2(w, w) * 0.5
		for e: Array in [[v2(a.x - w * 0.5, a.y), v2(b.x + w * 0.5, a.y)], [v2(a.x - w * 0.5, b.y), v2(b.x + w * 0.5, b.y)], [v2(a.x, a.y + w * 0.5), v2(a.x, b.y - w * 0.5)], [v2(b.x, a.y + w * 0.5), v2(b.x, b.y - w * 0.5)]]:
			g.hedge(k, Vector3(e[0].x, y, e[0].y), Vector3(e[1].x, y, e[1].y), w, 0.46, "sprig.d", false)
		var room := Cd.rect2(inn.position.x + w, inn.position.y + w, inn.end.x - w, inn.end.y - w)
		var near := func(x: float, zz: float) -> bool: return v2(x, zz).distance_to(mid) < 1.55
		var far := func(x: float, zz: float) -> bool: return v2(x, zz).distance_to(mid) > 1.70 or v2(x, zz).distance_to(mid) < 0.40
		g.bed(["sprig.d"], room, y, 0.40, {})
		# (a garden to a family: the white one, then with the sun the crimson, the golden and the blue)
		g.bed([["edel", "eve", "snow", "eve", "lobelia"], ["cup.cr", "poppy", "cup.mg", "firelily", "cup.cr"], ["cup.go", "saffron", "cup.or", "poppy", "cup.go"], ["cup.bl", "flax", "cup.vi", "salvia", "cup.bl"]][j], room, y, 0.33, {"drift": 1.7, "s": 0.95 if j == 0 else 1.15, "keep": near})
		g.bed([["seapen", "pappus", "seapen"], ["quin.cr", "thule.pk", "fireweed"], ["quin.sf", "thule.go", "quin.go"], ["quin.vi", "lupin", "thule.vi"]][j], room, y, 0.33, {"drift": 1.2, "s": 0.95 if j == 0 else 0.62, "keep": far})
		g.put(["willow", "parrotia", "ginkgo", "lattice"][j], Vector3(mid.x, y - 0.02, mid.y), 1.3 * j, [0.56, 0.42, 0.40, 0.42][j])
		k.sol_cyl(Vector3(mid.x, 0, mid.y), 0.20, 3.0)
		# a lamp at the corner by the water, and a cup of oil under the tree
		var s := (MID - mid).sign()
		var c := MID - s * (E + 0.19)
		k.bx(KERB, c.x - 0.19, -0.05, c.y - 0.19, c.x + 0.19, 0.40, c.y + 0.19, 0.018, "b")
		k.put(Bowl._post(k), Transform3D(Basis(Vector3.UP, atan2(s.x, s.y)), Vector3(c.x, 0.40, c.y)))
		var o := Vector3(c.x + s.x * 0.20, 1.18, c.y + s.y * 0.20)
		z.omni(o, WARM, 0.55, 5.0, EVE.merged({"fog": 0.4}))
		var u := mid + s * 0.95
		k.put(Bowl._cup(k), Transform3D(Basis.IDENTITY, Vector3(u.x, y + 0.02, u.y)))
		z.omni(Vector3(u.x, y + 0.55, u.y), WARM, 1.5, 6.5, EVE.merged({"fog": 0.5, "shadow": j == 0, "size": 0.05}))
		j += 1
	# what was left here this morning
	var n: Rect2 = beds()[0]
	k.put(Winter._can(k), Transform3D(Basis(Vector3.UP, 2.3), Vector3(n.position.x + 0.62, 0.0, n.end.y + 0.0 - F + E - 0.36)))
	z.thing({"id": "harem.court.white", "p": Vector3(n.position.x + 0.70, 0.40, n.end.y - F + E - 0.32), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the pieces
static func _stool(k: Cd, c: int) -> String:
	var nm := "stool_%d" % c
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe(STONES[c], PackedVector2Array([v2(0.196, 0.0), v2(0.214, 0.018), v2(0.211, 0.050), v2(0.176, 0.120), v2(0.158, 0.185), v2(0.155, 0.230), v2(0.164, 0.290), v2(0.190, 0.355), v2(0.216, 0.410), v2(0.221, 0.438), v2(0.206, 0.458), v2(0.10, 0.452), v2(0.0, 0.450)]), 40)
	return nm


static func _stools(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 68
	for j in LEFT.size():
		var q: Array = LEFT[j]
		var c := ring(int(q[1])) + v2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
		k.put(_stool(k, int(q[0])), Transform3D(Basis(Vector3.UP, j * 0.7), Vector3(c.x, 0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 0.22, 0.46)
		# the floor shows which way it came
		var from := ring(int(q[1]) - 1)
		var d := (c - from).normalized()
		var r := v2(-d.y, d.x)
		for i in 4:
			var s := [-0.165, -0.060, 0.085, 0.172][i] as float
			var w := rng.randf_range(0.004, 0.009)
			var a0 := rng.randf_range(0.0, 0.30)
			var line := PackedVector2Array()
			var back := PackedVector2Array()
			for m in 6:
				var t := lerpf(a0, 1.0, m / 5.0)
				var p := from.lerp(c, t) + r * (s + 0.012 * sin(t * 5.0 + j + i))
				var ww := w * smoothstep(0.0, 0.3, m / 5.0 + 0.05)
				line.append(p + r * ww)
				back.append(p - r * ww)
			back.reverse()
			line.append_array(back)
			k.flat("cu.#7f7669", line, 0.0022 + 0.0002 * i, true)
	var c := ring(5)      # on one of them somebody has left a cup
	k.put(Parts.cup(k, "cu.#3b3733", 0.07), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.05, 0.462, c.y - 0.04)))
	z.thing({"id": "harem.court.piece", "p": Vector3(c.x, 0.5, c.y), "kind": "sit", "reach": 2.0})
	z.thing({"id": "harem.court.marks", "p": Vector3(ring(27).x, 0.1, ring(27).y), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ the dice
static func _dice(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.06), TABLE))
	var W := 0.47
	var D := 0.30
	var o := 0.075
	k.bx(KERB, -W, 0.40, -D, W, 0.500, D, 0.012, "")
	for q: Array in [[-W, -D, W, -D + o], [-W, D - o, W, D], [-W, -D + o, -W + o, D - o], [W - o, -D + o, W, D - o]]:
		k.bx(KERB, q[0], 0.495, q[1], q[2], 0.535, q[3], 0.007, "b")
	k.flat("basp", Cd.rect2(-W + o - 0.005, -D + o - 0.005, W - o + 0.005, D - o + 0.005), 0.505, true)
	for s: float in [-1.0, 1.0]:
		k.bx(KERB, s * 0.29 - 0.075, 0.0, -0.22, s * 0.29 + 0.075, 0.41, 0.22, 0.014, "tb")
	k.sol_box(-W, 0.0, -D, W, 0.53, D)
	k.pop()
	for q: Array in [[TABLE.x - 0.30, TABLE.z - 0.78, 0], [TABLE.x + 0.42, TABLE.z + 0.72, 3]]:      # (two that are out of the game have come to watch)
		k.put(_stool(k, q[2]), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.22, 0.46)
	var pips := [1, 2, 6, 5]                          # (as they go round)
	var dice: Array = []
	var base: Array = []
	var R := 0.0072
	for j in 3:
		var w := Cd.new()
		w.bx(IVORY, -0.042, -R, -R, 0.042, R, R, 0.0014)
		for f in 4:
			w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * f), Vector3.ZERO))
			var n: int = pips[f]
			for i in n:
				w.lathe_at("cu.bk", v2((i - (n - 1) * 0.5) * 0.0122, 0.0), PackedVector2Array([v2(0.0029, R), v2(0.0024, R + 0.0003), v2(0.0, R + 0.0003)]), 12)
			w.pop()
		var b := Transform3D(Basis(Vector3.UP, 0.34 * (j - 1) + 0.15), TABLE + Vector3(-0.055 + 0.05 * j, 0.505 + R + 0.0005, -0.060 + 0.055 * j))
		base.append(b)
		dice.append(z.mover("Die%d" % j, w, b, false))
	var lead: Array = []
	var at := LEAD.duplicate()
	for c in 4:
		var w := Cd.new()
		w.put(_stool(w, c), Transform3D.IDENTITY)
		# (the one that leads has a cushion tied on)
		w.lathe("wo.#2d2824", PackedVector2Array([v2(0.150, 0.452), v2(0.196, 0.462), v2(0.202, 0.480), v2(0.180, 0.498), v2(0.08, 0.504), v2(0.0, 0.500)]), 32)
		w.lathe("wo.#2d2824", PackedVector2Array([v2(0.0, 0.499), v2(0.014, 0.5035), v2(0.010, 0.508), v2(0.0, 0.5095)]), 12)
		for i in 4:
			var a := TAU * (i + 0.5) / 4.0
			var d := Vector3(cos(a), 0, sin(a))
			w.tube("rope", PackedVector3Array([d * 0.198 + Vector3(0, 0.478, 0), d * 0.228 + Vector3(0, 0.436, 0), d * 0.212 + Vector3(0, 0.390, 0), d * 0.163 + Vector3(0, 0.232, 0)]), 0.0035, 5)
		var belt := PackedVector3Array()
		for i in 33:
			belt.append(Vector3(cos(TAU * i / 32.0) * 0.160, 0.232, sin(TAU * i / 32.0) * 0.160))
		w.tube("rope", belt, 0.0042, 5)
		w.sol_cyl(Vector3.ZERO, 0.22, 0.50)
		lead.append(z.mover("Lead%d" % c, w, Transform3D(Basis.IDENTITY, path(c, at[c])), true))
	var taken := {}
	for q: Array in LEFT:
		var p := ring(int(q[1]))
		taken[Vector2i(roundi(p.x * 10.0), roundi(p.y * 10.0))] = true
	var st := {"t": -1.0, "who": 2, "go": 0, "wait": 0.0, "from": [0.0, PI * 0.5, PI], "to": [0.0, PI * 0.5, PI], "seen": 0}
	for j in 3:
		(dice[j] as Node3D).rotate_object_local(Vector3.RIGHT, -float(st["to"][j]))
	z.tick(func(dt: float) -> void:
		if float(st["t"]) >= 0.0:
			st["t"] = float(st["t"]) + dt
			var t := clampf(float(st["t"]) / 0.95, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - t, 2.2)
			for j in 3:
				var up := 0.055 * absf(sin(PI * 2.5 * t + 0.5 * j * (1.0 - t))) * (1.0 - t)
				var b: Transform3D = base[j]
				(dice[j] as Node3D).transform = Transform3D(b.basis * Basis(Vector3.UP, 0.8 * sin(6.0 * t) * (1.0 - t)) * Basis(Vector3.RIGHT, -lerpf(float(st["from"][j]), float(st["to"][j]), e)), b.origin + Vector3(0, up, 0))
			if float(st["t"]) > 1.2:
				st["t"] = -1.0
				var who := (int(st["who"]) + 1) % 4
				st["who"] = who
				var go: int = mini(int(st["seen"]), HOME - int(at[who]))
				if int(at[who]) >= HOME:      # (home already: that one begins again)
					go = 0
					at[who] = 0
					go = int(st["seen"])
				while go > 0 and int(at[who]) + go <= 68:      # (nobody may stand on another. One goes one further, and everybody pretends that was the throw)
					var p := path(who, int(at[who]) + go)
					if not taken.has(Vector2i(roundi(p.x * 10.0), roundi(p.z * 10.0))):
						break
					go += 1
				st["go"] = go
				st["wait"] = 0.0
				if z.host != null:
					z.host.toast("%s. Nothing happens." % NAMES[clampi(int(st["seen"]), 0, 18)], "", 3.5)
		elif int(st["go"]) > 0 and z.host != null:
			st["wait"] = float(st["wait"]) + dt
			var who: int = st["who"]
			var n: Node3D = lead[who]
			var to := path(who, int(at[who]) + int(st["go"]))
			var cam: Camera3D = z.host.cam
			if float(st["wait"]) < 1.5 or cam == null:
				return
			for q: Vector3 in [n.position, to]:      # not while anybody looks, nor over anybody's feet
				for y: float in [0.05, 0.5]:
					if cam.is_position_in_frustum(z.global_transform * (q + Vector3(0, y, 0))):
						return
				if (z.global_transform * q).distance_to(cam.global_position) < 2.2:
					return
			z.host.sound("stone_drag", z.global_transform * n.position, 1.0)
			at[who] = int(at[who]) + int(st["go"])
			st["go"] = 0
			n.position = to
			n.rotation.y += 0.4)
	var rng := RandomNumberGenerator.new()
	z.use(TABLE + Vector3(0, 0.6, 0), "Throw the dice", func() -> bool:
		if float(st["t"]) >= 0.0 or int(st["go"]) > 0:
			return false
		var sum := 0
		for j in 3:
			var f := rng.randi() % 4
			sum += int(pips[f])
			st["from"][j] = fposmod(float(st["to"][j]), TAU)
			st["to"][j] = PI * 0.5 * f + TAU * (2 + j)
		st["seen"] = sum
		st["t"] = 0.0
		if z.host != null:
			z.host.sound("dice", z.to_global(TABLE + Vector3(0, 0.5, 0)), 1.0)
		return true, {"reach": 2.2, "sub": "somebody has to"})
	z.thing({"id": "harem.court.dice", "p": TABLE + Vector3(0, 0.6, 0), "kind": "use", "reach": 2.6})
