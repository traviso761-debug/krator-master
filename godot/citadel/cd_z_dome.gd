extends RefCounted
## THE PLEASURE DOME (2026-12-24): black, white and gold, as it has always been. *A sunny pleasure-dome with caves of ice.*
## Forty metres square under a dome of thirty-two black and white gores that lean one way, inside which hang thirty-two gilt ribs that lean the other: who walks,
## sees it turn. The floor is the same thing upside down, twenty-four rings going down in three steps to a black pupil of water, and the cold of the ice below
## comes up from under the seats, as in a good theatre, and lies in it to the ankle. One arch opens to the north-east, where the giant stands over its own
## reflection, and in the arch hangs the Sultan's Moon, on fifteen metres of chain. Eight piers, eight ways of being dizzy. In the four corners run the four
## rivers of Paradise: water, milk, honey and wine.
## Axes: the zone's own, turned: x to the door (south-east), z to the dais (south-west), so the great arch is at -z; the floor at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Song := preload("res://citadel/cd_song.gd")
const House := preload("res://citadel/cd_house.gd")
const Servery := preload("res://citadel/cd_dome_servery.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
const PALE := Color(1.0, 0.88, 0.70)      # (the eggs: whiter than oil, or the white stone would turn brown)
const COLD := Color(0.46, 0.76, 1.0)
const BW := ["blk", "cal"]
const HC := 18.2           # the ceiling of the walk round, and the head of the eight arches' walls
const PIER := 15.2         # the piers' middles
const R := 13.2            # the dome, inside
const ARCH := Vector2(12.4, 17.0)
# the floor's rings, from the pupil out, and what lies how deep: [to radius, y]
const RINGS := [2.6, 3.1, 3.62, 4.16, 4.72, 5.30, 5.90, 6.54, 7.2, 7.92, 8.66, 9.42, 10.2, 11.2, 12.2, 13.2, 14.3, 15.5, 16.8, 18.2, 19.8, 21.6, 23.7, 26.1, 28.9]
const STEPS := [[2.6, 7.2, -1.26], [7.2, 10.2, -0.84], [10.2, 13.2, -0.42]]


const NIGHT := "ta.#211d19"      # the walls of the gallery behind the lattice: whoever looks out of it is not to be seen

static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_floor(z)
	_piers(z)
	_above(z)
	_walls(z)
	_moon(z)
	_dais(z)
	_guests(z)
	for q: Array in [[1.0, -1.0, "wa.pool", "wa.fall", "water", "da.#165e66"], [1.0, 1.0, "li.wine", "li.wine.f", "wine", "da.#5c1826"], [-1.0, 1.0, "li.honey", "li.honey.f", "honey", "da.#a8741f"], [-1.0, -1.0, "li.milk", "li.milk.f", "milk", "da.#cfc4ad"]]:
		_river(z, v2(q[0], q[1]), q[2], q[3], q[4], q[5])
	_lamps(z)
	_eight_orders(z)
	_rotunda(z)
	_lattice(z)
	Servery.build(z)
	_terrace(z)
	z.bounce(Vector3(0.0, 9.0, 0.0), Vector3(44.0, 21.6, 44.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.0, 29.4, 0.0), Vector3(27.4, 20.4, 27.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(33.0, 7.4, 0.0), Vector3(23.6, 17.6, 15.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(0, 8.4, 0), Vector3(40.4, 19.6, 40.4), {"box": true, "interior": true, "off": Vector3(0, -5.4, 0)})
	z.probe(Vector3(0, 28.6, 0), Vector3(26.4, 20.6, 26.4), {"box": true, "interior": true, "off": Vector3(0, -4, 0)})
	z.set_meta("start", [Vector3(17.6, 0.05, 0.0), 90.0])


# ------------------------------------------------------------------ the floor
static func _floor(z: Node3D) -> void:
	var k: Cd = z.k
	var room: PackedVector2Array = Rooms.rec(z, "dome.hall")["poly"]
	var level := func(r: float) -> float:
		for q: Array in STEPS:
			if r < float(q[1]) - 0.01:
				return q[2]
		return 0.0
	for j in RINGS.size() - 1:
		var a := Cd.ring(96, RINGS[j])
		var b := Cd.ring(96, RINGS[j + 1])
		var key: String = BW[j % 2]
		var y: float = level.call(RINGS[j])
		if RINGS[j + 1] <= 19.9:
			k.band(key, b, a, y)
		else:
			for p: PackedVector2Array in Cd.clip_band(a, b, room, 32):
				k.flat(key, p, y)
	# ONE STONE IN THE BLACK RING BEFORE THE GREAT COUCH IS WHITE: there, eighty-eight years ago, at the wedding, it happened. (Reckoned from the ninth reign's end: cd_z_decree.gd REIGNS)
	var white := PackedVector2Array()
	for i in 7:
		var a := PI * 0.5 + 0.026 * (i / 3.0 - 1.0)
		white.append(v2(cos(a), sin(a)) * (RINGS[13] - 0.012))
	for i in 7:
		var a := PI * 0.5 - 0.026 * (i / 3.0 - 1.0)
		white.append(v2(cos(a), sin(a)) * (RINGS[12] + 0.045))
	k.flat("cal", white, float(level.call(RINGS[12])) + 0.002, true)
	z.thing({"id": "dome.stone", "p": Vector3(0.0, float(level.call(RINGS[12])) + 0.05, 10.72), "kind": "look", "reach": 2.8})
	# the three risers: a gilt edge, white stone, and at the foot the slit the cold comes out of
	for q: Array in STEPS:
		var r: float = q[1]
		var y: float = q[2]
		k.lathe("cal", PackedVector2Array([v2(r, y + 0.13), v2(r, y + 0.38)]), 96, 0.0, TAU, true)
		k.lathe("blk", PackedVector2Array([v2(r + 0.05, y), v2(r + 0.05, y + 0.13), v2(r, y + 0.13)]), 96, 0.0, TAU, true)
		k.lathe("gilt", PackedVector2Array([v2(r, y + 0.375), v2(r - 0.03, y + 0.38), v2(r - 0.035, y + 0.405), v2(r - 0.02, y + 0.424), v2(r + 0.02, y + 0.424)]), 96, 0.0, TAU, true)
		var n := int(r * 24.0)
		var bar := k.piece("slit_bar") if not k.has_part("slit_bar") else null
		if bar:
			bar.bx("brass", -0.008, 0.0, -0.006, 0.008, 0.13, 0.010, 0.0, "tb")
		for j in n:
			k.put("slit_bar", Cd.facing_in(TAU * j / n, y, r))
	# four ways down, on the axes: two steps before each riser
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * e), Vector3.ZERO))
		var w := 1.9 if e % 2 == 0 else 1.35
		for q: Array in STEPS:
			var r: float = q[1]
			var y: float = q[2]
			for j in 2:
				var x1 := sqrt(r * r - w * w) + 0.2
				var x0 := r - 0.36 * (2 - j)
				k.bx("cal" if j == 0 else "blk", x0, y, -w, x1, y + 0.14 * (j + 1), w, 0.0, "eb")
				k.bx("gilt", x0 - 0.006, y + 0.14 * (j + 1) - 0.02, -w, x0 + 0.02, y + 0.14 * (j + 1) + 0.003, w, 0.0, "eb")
			k.sol_hull(PackedVector3Array([Vector3(r - 0.80, y, -w), Vector3(r - 0.80, y, w), Vector3(r + 0.1, y, -w), Vector3(r + 0.1, y, w), Vector3(r + 0.1, y + 0.42, -w), Vector3(r + 0.1, y + 0.42, w)]))
		k.pop()
	# what one stands on
	var ring_floor := func(r0: float, r1: float, y: float) -> void:
		var m := 24
		for j in m:
			var a0 := TAU * j / m
			var a1 := TAU * (j + 1) / m
			k.sol_floor(PackedVector2Array([v2(cos(a0), sin(a0)) * r0, v2(cos(a0), sin(a0)) * r1, v2(cos(a1), sin(a1)) * r1, v2(cos(a1), sin(a1)) * r0]), y, 0.5)
	for q: Array in STEPS:
		ring_floor.call(q[0], float(q[1]) + 0.3, q[2])
	for j in 32:
		var a0 := TAU * j / 32.0
		var a1 := TAU * (j + 1) / 32.0
		var d0 := v2(cos(a0), sin(a0))
		var d1 := v2(cos(a1), sin(a1))
		k.sol_floor(PackedVector2Array([d0 * R, d0 * 20.4 / maxf(absf(d0.x), absf(d0.y)), d1 * 20.4 / maxf(absf(d1.x), absf(d1.y)), d1 * R]), 0.0, 0.5)
	# the pupil: black water, and in it a round of lit stone a girl can sit on
	k.lathe("blk", PackedVector2Array([v2(2.6, -1.9), v2(2.6, -1.26)]), 72, 0.0, TAU, true)
	k.band("gilt", Cd.ring(72, 2.72), Cd.ring(72, 2.6), -1.257)
	Twin.pool(z, "Pupil", Cd.ring(48, 2.605), -1.33, [Vector3(0, 0, 0.22)], ["dome"], {"inside": true, "far": 17.0, "near": 3.4, "share": 1.0})      # (the dome turns in it, upside down)
	k.sol_floor(Cd.ring(16, 2.62), -1.62, 0.3)
	k.lathe("cal", PackedVector2Array([v2(0.98, -1.345), v2(0.98, -1.30), v2(1.04, -1.28), v2(1.04, -1.18), v2(1.0, -1.16), v2(0.0, -1.16)]), 48)
	k.lathe("al.o", PackedVector2Array([v2(0.985, -1.325), v2(0.985, -1.300)]), 48)
	k.lathe("gilt", PackedVector2Array([v2(1.045, -1.185), v2(1.05, -1.17), v2(1.0, -1.155), v2(0.93, -1.157)]), 48)
	k.sol_cyl(Vector3(0, -1.9, 0), 1.04, 0.74)
	for q: Array in [[1.72, 0.0, 0.30]]:
		k.lathe_at("cal", v2(q[0], q[1]), PackedVector2Array([v2(0.237, -1.345), v2(0.24, -1.26), v2(float(q[2]), -1.22), v2(float(q[2]), -1.16), v2(0.0, -1.16)]), 24)
		k.sol_cyl(Vector3(q[0], -1.9, q[1]), 0.34, 0.74)
	z.prop("xanadu_court_dulcimer", Vector3(-0.30, -1.16, 0.0), PI * 0.5, 0.82)
	k.put(Parts.cushion(k, "vt.bk", 0.62, 0.62, 0.16), Transform3D(Basis.IDENTITY, Vector3(0.52, -1.16, 0.0)))
	# the cold
	k.push(Transform3D(Basis.IDENTITY, Vector3.ZERO))
	for j in 3:
		k.flat("mist.d%d" % (j + 1), Cd.ring(48, 7.15), -1.10 + 0.13 * j)
	k.pop()
	z.thing({"id": "dome.dulcimer", "p": Vector3(-0.3, -0.6, 0.0), "kind": "use", "reach": 3.4})
	z.thing({"id": "dome.pupil", "p": Vector3(-1.5, -1.30, 1.2), "kind": "look", "reach": 3.6})
	z.thing({"id": "dome.rings", "p": Vector3(5.6, -1.0, 2.4), "kind": "look", "reach": 2.6})
	z.hears("lap", Vector3(6.6, -1.25, 2.8), 33.0, {"pitch": 0.9})


# ------------------------------------------------------------------ the eight piers, and the arches they carry
## a shaft r thick from y0 to y1 in black and white, by one of eight rules
static func _dizzy(p: Cd, kind: int, r: float, y0: float, y1: float) -> void:
	var n := 48
	var at := func(u: float, y: float) -> Vector3: return Vector3(cos(TAU * u) * r, clampf(y, y0, y1), sin(TAU * u) * r)
	if kind < 5:
		var b: float = [0.52, 0.40, 0.44, 0.38, 0.66][kind]
		var s := func(u: float) -> float:
			match kind:
				0: return 0.0
				1: return u * b * 6.0
				2: return absf(fposmod(u * 6.0, 1.0) - 0.5) * 1.5
				3: return 0.26 * sin(TAU * 5.0 * u)
			return -u * b * 12.0
		var j := int(floor((y0 - 8.5) / b))
		while j * b < y1 + 8.5:
			var any := false
			var a := PackedVector3Array()
			var c := PackedVector3Array()
			for i in n + 1:
				var u := float(i) / n
				var q0: Vector3 = at.call(u, j * b + float(s.call(u)))
				var q1: Vector3 = at.call(u, (j + 1) * b + float(s.call(u)))
				any = any or q1.y - q0.y > 1e-4
				a.append(q0)
				c.append(q1)
			if any:
				_strips(p, BW[posmod(j, 2)], a, c)
			j += 1
		return
	var cols := 32
	var hi: float = [0.0, 0.0, 0.0, 0.0, 0.0, 0.225, 0.26, 0.42][kind]
	var rows := int((y1 - y0) / hi + 0.5)
	hi = (y1 - y0) / rows
	for j in rows:
		var ya := y0 + hi * j
		var yb := ya + hi
		for i in cols:
			var u0 := float(i) / cols
			var u1 := float(i + 1) / cols
			var A: Vector3 = at.call(u0, ya)
			var B: Vector3 = at.call(u1, ya)
			var C: Vector3 = at.call(u1, yb)
			var D: Vector3 = at.call(u0, yb)
			var nn := Vector3(cos(TAU * (u0 + u1) * 0.5), 0, sin(TAU * (u0 + u1) * 0.5))
			match kind:
				5: p.quad(BW[(i / 2 + j / 2) % 2], A, B, C, D, nn)      # a board
				6: p.quad(BW[((i + j) / 4) % 2], A, B, C, D, nn)          # stairs
				_:      # lozenges: the corner whose numbers are both even is black
					var up := (i + j) % 2 == 0
					var black := i % 2 == 0 if up else (i + 1) % 2 == 0
					if up:
						_tri(p, BW[0 if black else 1], A, B, D, nn)
						_tri(p, BW[1 if black else 0], C, D, B, nn)
					else:
						_tri(p, BW[0 if black else 1], B, C, A, nn)
						_tri(p, BW[1 if black else 0], D, A, C, nn)


static func _tri(p: Cd, key: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	p.quad(key, a, b, c, c, n)


## a band between two lines round a shaft, left out where it has no height
static func _strips(p: Cd, key: String, a: PackedVector3Array, c: PackedVector3Array) -> void:
	for i in a.size() - 1:
		if c[i].y - a[i].y < 1e-5 and c[i + 1].y - a[i + 1].y < 1e-5:
			continue
		var m := (a[i] + a[i + 1]) * 0.5
		p.quad(key, a[i], a[i + 1], c[i + 1], c[i], Vector3(m.x, 0, m.z).normalized())


static func _pier(k: Cd, kind: int) -> String:
	var nm := "pier_%d" % kind
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.prism("blk", Cd.ring(8, 1.62, Vector2.ZERO, PI / 8), 0.0, 0.34)
	p.lathe("gilt", PackedVector2Array([v2(1.50, 0.34), v2(1.52, 0.40), v2(1.46, 0.46), v2(1.38, 0.47)]), 48)
	p.lathe("cal", PackedVector2Array([v2(1.40, 0.45), v2(1.46, 0.55), v2(1.42, 0.68), v2(1.24, 0.78), v2(1.20, 0.86)]), 48)
	p.lathe("gilt", PackedVector2Array([v2(1.20, 0.86), v2(1.23, 0.90), v2(1.20, 0.94), v2(1.13, 0.95)]), 48)
	_dizzy(p, kind, 1.14, 0.94, 7.7)
	p.lathe("gilt", PackedVector2Array([v2(1.14, 7.68), v2(1.21, 7.72), v2(1.23, 7.78), v2(1.18, 7.84)]), 48)
	# the head: leaves of cells opening from round to eight-sided, black in white
	p.lathe("blk", PackedVector2Array([v2(1.16, 7.82), v2(1.18, 7.98)]), 48)
	p.lathe("gilt", PackedVector2Array([v2(1.18, 7.97), v2(1.22, 8.0), v2(1.22, 8.04), v2(1.17, 8.06)]), 48)
	p.loft("cal", [[Cd.fluted(1.17, 16, 0.02, 0.0, 6, true), 8.05], [Cd.fluted(1.20, 16, 0.05, 0.0, 6, true), 8.35], [Cd.fluted(1.36, 16, 0.10, 0.0, 6, true), 8.70], [Cd.fluted(1.62, 16, 0.12, 0.0, 6, true), 8.92]])
	p.prism("blk", Cd.ring(8, 1.80, Vector2.ZERO, PI / 8), 8.92, 9.06, {"bot": true})
	p.prism("gilt", Cd.ring(8, 1.84, Vector2.ZERO, PI / 8), 9.06, 9.11, {"bot": true})
	p.prism("cal", Cd.ring(8, 1.76, Vector2.ZERO, PI / 8), 9.11, 9.32)
	return nm


static func _piers(z: Node3D) -> void:
	var k: Cd = z.k
	var h := 15.6
	for j in 8:
		var a := PI / 8 + TAU * j / 8
		var c := v2(cos(a), sin(a)) * PIER
		k.put(_pier(k, [0, 5, 1, 7, 2, 6, 4, 3][j]), Transform3D(Basis(Vector3.UP, -a), Vector3(c.x, 0, c.y)))
		k.sol_cyl(Vector3(c.x, 0, c.y), 1.16, HC)
		# over its head: a block of the wall, a gilt reed to the dome's foot
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(c.x, 0, c.y)))
		k.tube("gilt", PackedVector3Array([Vector3(-0.98, 9.32, 0), Vector3(-0.98, HC - 0.02, 0)]), 0.085, 12)
		k.pop()
	var inn := Cd.ring(8, 14.33, Vector2.ZERO, PI / 8)
	var out := Cd.ring(8, 16.06, Vector2.ZERO, PI / 8)
	for j in 8:
		var a := inn[j]
		var b := inn[(j + 1) % 8]
		var m := (a + b) * 0.5
		var L := a.distance_to(b)
		var op := {"s": L * 0.5, "y": -9.3, "w": 9.3, "h": h, "head": "persian", "n": 14, "orders": [], "deep": 0.0, "sill": "", "rev": "cal"}      # (heights in a wall are from its own foot)
		k.wall2(a, b, Vector2.ZERO, 9.3, HC, [op], [[9.3, HC, "cal"]], {"solid": false})
		k.push(Cd.wall_frame(a, b, Vector2.ZERO, 0.0))
		k.voussoirs(BW, Cd.moved(Cd.outline("persian", 9.3, h, 14), v2(L * 0.5, 0.0)), 0.95, 9.3, 0.05, 0.62, 1.6)
		# in each haunch a disc of black with a gilt wheel in it
		for s: float in [-1.0, 1.0]:
			k.lathe_z("blk", Vector3(L * 0.5 + s * 3.95, 16.35, 0.02), 0.78, 0.05, 40)
			k.put(k.wheel_part("gilt", 8, 0.13), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.66), Vector3(L * 0.5 + s * 3.95, 16.35, 0.08)))
		k.sol_box(0.0, 13.4, -1.6, L, HC, 0.0)
		k.pop()
		var a2 := out[(j + 1) % 8]
		var b2 := out[j]
		var L2 := a2.distance_to(b2)
		var op2 := op.duplicate()
		op2["s"] = L2 * 0.5
		k.wall2(a2, b2, m * 3.0, 9.3, HC, [op2], [[9.3, HC, "cal"]], {"solid": false})
	# the soffit from eight sides to the round
	Rooms.flat_hole(k, "blk", inn, Cd.ring(96, R), HC - 0.002, false)


# ------------------------------------------------------------------ what is over it
static func _above(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector2.ZERO
	# the ceiling of the walk round goes on with the figure: sixty-four rays, black and white
	var room: PackedVector2Array = Rooms.rec(z, "dome.hall")["poly"]
	var oct_ := Cd.ring(8, 16.06, c, PI / 8)
	for j in 64:
		var a0 := TAU * (j - 0.5) / 64.0
		var a1 := TAU * (j + 0.5) / 64.0
		var w := PackedVector2Array([v2(cos(a0), sin(a0)) * 10.0, v2(cos(a0), sin(a0)) * 40.0, v2(cos(a1), sin(a1)) * 40.0, v2(cos(a1), sin(a1)) * 10.0])
		for p: PackedVector2Array in Geometry2D.intersect_polygons(w, room):
			for q: PackedVector2Array in Geometry2D.clip_polygons(p, oct_):
				k.flat(BW[j % 2], q, HC, false)
	_roof_shade(z, room)
	# the Song goes round under the windows, once
	k.lathe("gilt", PackedVector2Array([v2(R, HC), v2(R - 0.16, HC + 0.03), v2(R - 0.20, HC + 0.12), v2(R - 0.12, HC + 0.22), v2(R - 0.03, HC + 0.25)]), 96, 0.0, TAU, true)
	k.lathe("ink.k", PackedVector2Array([v2(R, HC + 0.2), v2(R, HC + 1.75)]), 96, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([v2(R - 0.02, HC + 1.72), v2(R - 0.14, HC + 1.76), v2(R - 0.22, HC + 1.88), v2(R - 0.18, HC + 1.98), v2(R, HC + 2.02)]), 96, 0.0, TAU, true)
	var ids := ["sunny", "miracle", "shadow", "midway"]
	var round_ := TAU * (R - 0.02)
	var h := 1.06
	var total := 0.0
	for id: String in ids:
		total += k.song_long(id, h) + 1.6 * h
	h *= round_ / total
	k.song_along("ink.k", ids, h, func(s: float) -> Array:
		var a := -PI * 0.5 + s / (R - 0.02)
		return [Vector3(cos(a) * (R - 0.02), HC + 0.97 - h * 0.5, sin(a) * (R - 0.02)), Vector3.UP], func(s: float) -> Vector3:
		var a := -PI * 0.5 + s / (R - 0.02)
		return Vector3(-cos(a), 0, -sin(a)), 0.0, 1.6 * h)
	# the drum: thirty-two windows, a gilt reed between each two
	var y0 := HC + 2.02
	var y1 := y0 + 4.5
	var ring := Cd.ring(32, R / cos(PI / 32.0), c, PI / 32.0)
	for j in 32:
		var a := ring[j]
		var b := ring[(j + 1) % 32]
		var L := a.distance_to(b)
		k.wall2(a, b, c, y0, y1, [{"s": L * 0.5, "y": 0.42, "w": 1.5, "h": 3.7, "head": "persian", "orders": [[0.12, -0.05, "gilt"], [0.12, 0.06, "blk"]], "rev": "cal", "deep": 0.75, "fill": "gl.frost", "fill_d": 0.62}], [[y0, y1, "cal"]], {"solid": false})
		k.tube("gilt", PackedVector3Array([Vector3(a.x * 0.994, y0, a.y * 0.994), Vector3(a.x * 0.994, y1, a.y * 0.994)]), 0.08, 10)
	k.lathe("gilt", PackedVector2Array([v2(R, y1), v2(R - 0.26, y1 + 0.05), v2(R - 0.34, y1 + 0.18), v2(R - 0.26, y1 + 0.30), v2(R - 0.02, y1 + 0.36)]), 96, 0.0, TAU, true)
	# the dome and, a stride inside it, the other one
	var y2 := y1 + 0.3
	k.whirl(["cal", "blk"], c, R, 14.0, y2, 32, 1.2, "gilt", {"rows": 30, "sub": 5, "eye": 0.95, "rw": 0.045})
	var n := 32
	var rows := 30
	for g in n:
		var a0 := TAU * (g + 0.5) / n
		var face_l := PackedVector3Array()
		var face_r := PackedVector3Array()
		var back_l := PackedVector3Array()
		var back_r := PackedVector3Array()
		for j in rows + 1:
			var t := float(j) / rows
			var q := t * PI * 0.5 * 0.985
			var rr := maxf(0.9, 12.45 * cos(q))
			var a := a0 - 1.2 * pow(t, 0.8)
			var p := Vector3(cos(a) * rr, y2 - 0.1 + 13.3 * sin(q), sin(a) * rr)
			var side := Vector3(-sin(a), 0, cos(a)) * lerpf(0.17, 0.045, t)
			var off := Vector3(cos(a) * cos(q), sin(q), sin(a) * cos(q)) * lerpf(0.24, 0.12, t)
			face_l.append(p - side)
			face_r.append(p + side)
			back_l.append(p - side + off)
			back_r.append(p + side + off)
		k.sheet("gilt", [face_l, face_r], false, 1.0, true)
		k.sheet("gilt.2", [back_l, face_l], false, 1.0, true)
		k.sheet("gilt.2", [face_r, back_r], false, 1.0, true)
	k.lathe("gilt", PackedVector2Array([v2(1.35, y2 + 13.05), v2(1.2, y2 + 12.95), v2(0.95, y2 + 13.0), v2(0.7, y2 + 13.1), v2(0.35, y2 + 12.85), v2(0.12, y2 + 12.5), v2(0.0, y2 + 12.35)]), 40, 0.0, TAU, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, y2 + 13.15, 0)))
	k.put(k.wheel_part("gilt", 8, 0.2), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), Vector3.ZERO))
	k.pop()
	# day: thirty-two windows' worth, down on the floor and up into the gores; night: what stands in the cornice
	z.area(Vector3(0, y1 - 0.6, 0), Vector3(0, -1, 0), 17.0, 17.0, DAY, 0.20, 34.0, {"role": "day", "gi": 1.3, "fog": 0.5, "spec": 0.5, "name": "Drum"})
	z.area(Vector3(0, y0 + 1.4, 0), Vector3(0, 1, 0), 17.0, 17.0, DAY, 0.17, 24.0, {"role": "day", "gi": 0.7, "fog": 0.0, "spec": 0.0, "name": "DrumUp"})
	z.area(Vector3(0, y0 + 0.2, 0), Vector3(0, 1, 0), 19.0, 19.0, PALE, 0.17, 26.0, {"role": "eve", "by": 0.0, "gi": 0.8, "fog": 0.0, "spec": 0.0, "name": "Cove"})
	z.area(Vector3(0, 8.0, -20.6), Vector3(0, 0, 1), 11.0, 15.0, Color(0.86, 0.93, 1.0), 0.62, 32.0, {"role": "day", "gi": 1.0, "fog": 0.4, "spec": 0.3, "name": "ArchSky"})
	z.thing({"id": "dome.gores", "p": Vector3(8.6, 0.6, -8.6), "kind": "look", "reach": 3.4})


## no sun through the roof, but through the great arch and nowhere else
static func _roof_shade(z: Node3D, room: PackedVector2Array) -> void:
	var s: Cd = z.sh
	s.flat("shade", Cd.inset(room, -0.6), HC + 23.0, true)
	for j in 4:
		var a := Cd.inset(room, -0.6)[j]
		var b := Cd.inset(room, -0.6)[(j + 1) % 4]
		var m := (a + b) * 0.5
		s.quad("shade", Vector3(a.x, HC + 0.4, a.y), Vector3(b.x, HC + 0.4, b.y), Vector3(b.x, HC + 23.0, b.y), Vector3(a.x, HC + 23.0, a.y), Vector3(m.x, 0, m.y).normalized())


# ------------------------------------------------------------------ the four walls
static func _walls(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "dome.hall")
	var st := {
		"bands": [[0.0, 0.55, "blk"], [0.55, 0.63, "gilt"], [0.63, 9.55, "cal"], [9.55, 9.63, "gilt"], [9.63, 10.95, "ink.k"], [10.95, 11.03, "gilt"], [11.03, 99.0, "cal"]], "wall_h": HC,
		"frieze": {"ids": ["honey", "paradise", "decree", "damsel"], "y": 9.68, "h": 1.22, "key": "ink.k"},
		"at": {"dome.servery": {"head": "persian", "orders": [[0.08, -0.05, "gilt"], [0.22, 0.05, "blk"]], "rev": "blk"},
			"dome.lattice": {"orders": [[0.08, -0.05, "gilt"], [0.26, 0.05, "blk"], [0.07, 0.06, "gilt"]], "rev": "blk", "deep": 0.9}},
		"wall": [{"what": "niche", "w": 1.7, "h": 4.6, "y": 1.5, "head": "persian", "gap": 1.5, "orders": [[0.09, -0.05, "gilt"], [0.22, 0.05, "blk"], [0.05, 0.05, "gilt"]], "rev": "blk", "niche": {"back": "blk", "hood": ["blk", "cal", "blk", "gilt"], "edge": "gilt", "deep": 0.16, "floor": "cal"}},
			{"what": "panel", "w": 1.5, "h": 7.2, "y": 1.2, "head": "persian", "gap": 1.5, "key": "", "frame": "blk", "fw": 0.10, "fd": 0.03}],
		"wall2": [{"what": "blind", "w": 1.7, "h": 5.0, "y": 12.0, "head": "persian", "gap": 1.5, "orders": [[0.07, -0.04, "gilt"], [0.18, 0.05, "blk"]], "rev": "cal", "fill": "mi.h", "fill_d": 0.24}]}
	var arch := {"x": 0.0, "y": 0.0, "w": ARCH.x, "h": ARCH.y, "head": "persian", "n": 14, "orders": [[0.09, -0.05, "gilt"]], "rev": "cal", "deep": 1.6, "sill": "blk", "open": true}
	var glass := {"x": 0.0, "y": 0.0, "w": 10.6, "h": 14.6, "head": "persian", "n": 12, "orders": [[0.10, -0.06, "gilt"], [0.62, 0.06, "blk"], [0.10, 0.10, "gilt"], [0.40, 0.08, "cal"], [0.08, 0.08, "gilt"]], "rev": "blk", "deep": 0.75, "fill": "mi.h", "fill_d": 0.70, "sill": "", "pic": false}
	var jali: Array = []
	for x: float in [-13.6, -5.9, 5.9, 13.6]:
		jali.append({"x": x, "y": 0.95, "w": 4.6 if absf(x) < 10.0 else 3.6, "h": 6.6, "head": "persian", "n": 10, "orders": [[0.09, -0.05, "gilt"], [0.24, 0.05, "blk"], [0.06, 0.06, "gilt"]], "rev": "cal", "deep": 0.9, "fill": "ja.wh", "fill_d": 0.45, "pic": false})
	var recs := Rooms.walls(z, r, st, {"only": [0, 2, 3], "h": HC, "t": 1.4, "win": {0: [arch], 2: [glass], 3: jali}, "keep": {0: [[-17.6, 5.4, 0.0, 9.0], [17.6, 5.4, 0.0, 9.0]], 2: [[-17.6, 5.4, 0.0, 9.0], [17.6, 5.4, 0.0, 9.0]], 3: [[-17.6, 5.4, 0.0, 9.0], [17.6, 5.4, 0.0, 9.0]]}})
	k.push((recs[0]["fr"] as Transform3D))
	k.voussoirs(BW, Cd.moved(Cd.outline("persian", ARCH.x, ARCH.y, 14), v2(float(recs[0]["L"]) * 0.5, 0.0)), 1.05, 0.56, 0.06, 0.70, 0.0)
	k.pop()
	k.push((recs[3]["fr"] as Transform3D))      # behind the lattices it is dark, but where the gallery's own windows are
	var mid := float(recs[3]["L"]) * 0.5
	for x: float in [-13.6, -5.9, 5.9, 13.6]:
		k.skin("ta.#1b1815", mid + x - 2.5, mid + x + 2.5, 0.8, 7.75, [Cd.moved(Cd.outline("persian", 4.6, 4.4, 10), v2(mid + x, 0.95))] if absf(x) < 10.0 else [], -0.89)
	k.pop()
	# the wall of the door: its opening is the eight orders' own, eleven metres broad on this side
	var poly: PackedVector2Array = r["poly"]
	var a := poly[1]
	var b := poly[2]
	var L := a.distance_to(b)
	var op := _orders(L * 0.5)
	var units: Array = []
	for x: float in [-9.4, 9.4]:
		units.append({"s": L * 0.5 + x, "y": 1.5, "w": 1.7, "h": 4.6, "head": "persian", "orders": [[0.09, -0.05, "gilt"], [0.22, 0.05, "blk"], [0.05, 0.05, "gilt"]], "rev": "blk", "niche": {"back": "blk", "hood": ["blk", "cal", "blk", "gilt"], "edge": "gilt", "deep": 0.16, "floor": "cal"}})
	for x: float in [-15.6, -11.2, 11.2, 15.6]:
		units.append({"s": L * 0.5 + x, "y": 12.0, "w": 1.7, "h": 5.0, "head": "persian", "orders": [[0.07, -0.04, "gilt"], [0.18, 0.05, "blk"]], "rev": "cal", "fill": "mi.h", "fill_d": 0.24, "deep": 0.24})
	var ops: Array = [op]
	ops.append_array(units)
	k.wall2(a, b, r["c"], 0.0, HC, ops, [[0.0, 0.55, "blk"], [0.55, 0.63, "gilt"], [0.63, HC, "cal"]], {"solid": false, "foot": 0.0})
	k.push(Cd.wall_frame(a, b, r["c"], 0.0))
	k.voussoirs(BW, Cd.grow(Cd.line_of(op), 8.0 * ORDER.x, false), 0.80, 0.56, 0.06, 0.66, 0.0)
	for s: float in [-1.0, 1.0]:
		var x0 := L * 0.5 + s * (1.8 + 8.0 * ORDER.x)
		k.sol_box(minf(x0, L * 0.5 + s * L * 0.5), 0.0, -1.2, maxf(x0, L * 0.5 + s * L * 0.5), HC, 0.0)
	k.sol_box(0.0, 11.0, -1.2, L, HC, 0.0)
	k.pop()
	Rooms._shade(z, L, HC, Cd.wall_frame(a, b, r["c"], 0.0), [])
	# what stands in the niches, by turns: a white cherry no taller than a tall man, in a white jar; five of the lamps on one hook
	recs.append({"a": a, "b": b, "L": L, "fr": Cd.wall_frame(a, b, r["c"], 0.0), "ops": units.slice(0, 2), "h": HC})
	Sets.niches(z, {"id": r["id"], "poly": r["poly"], "y": 0.0, "h": HC, "c": r["c"], "walls": recs}, func(j: int, _u: Dictionary) -> void:
		if j % 2 == 0:
			k.put(Parts.jar(k, 0.95, "gz.wh", "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.34)))
			z.grow().put("cherry", (k.xf as Transform3D) * Vector3(0, 0.86, -0.34), j * 1.7, 0.21)
		else:
			k.put(_egg_cluster(k, 5, 0.36, 1.9), Transform3D(Basis.IDENTITY, Vector3(0, 3.7, 0.0)))
			z.omni((k.xf as Transform3D) * Vector3(0, 1.9, 0.5), PALE, 0.8, 4.5, {"gi": 1.0, "fog": 0.4, "role": "eve", "by": 0.6}))
	z.thing({"id": "dome.mirror", "p": Vector3(5.2, 1.8, -19.5), "kind": "look", "reach": 3.4})
	z.thing({"id": "dome.glass", "p": Vector3(4.6, 1.9, 19.4), "kind": "look", "reach": 3.0})
	z.thing({"id": "dome.lattice", "p": Vector3(-19.6, 2.4, -5.9), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the door of eight orders
const ORDER := Vector2(0.46, 1.17)      # each is so much narrower than the one before it, and so much deeper in

static func _orders(s: float) -> Dictionary:
	var o: Array = []
	for j in 8:
		o.append([ORDER.x, ORDER.y, BW[j % 2], BW[(j + 1) % 2]])
	return {"s": s, "y": 0.0, "w": 3.6, "h": 6.0, "head": "persian", "n": 12, "orders": o, "rev": "gilt", "deep": 9.4, "sill": "", "open": true}


static func _eight_orders(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(20.0, 0.0, 0.0)))      # (as one looks at it from the hall)
	var base := Cd.outline("persian", 3.6, 6.0, 12)
	for j in 8:
		var l := Cd.grow(base, ORDER.x * (8 - j), false)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -ORDER.y * j)))
		k.mould("gilt", Cd.grow(l, 0.05, false), Cd.prof_rope(0.10, 0.06), false)
		k.pop()
		# its share of the floor, and what one cannot walk through
		var w := 1.8 + ORDER.x * (8 - j)
		var z0 := -ORDER.y * j
		for i in 8:
			var u0 := lerpf(-w, w, i / 8.0)
			var u1 := lerpf(-w, w, (i + 1) / 8.0)
			k.flat(BW[(i + j) % 2], PackedVector2Array([v2(u0, z0), v2(u1, z0), v2(u1, z0 - ORDER.y), v2(u0, z0 - ORDER.y)]), 0.0)
		for s: float in [-1.0, 1.0]:
			k.sol_box(minf(s * w, s * 6.4), 0.0, z0 - ORDER.y, maxf(s * w, s * 6.4), 12.0, z0)
	k.sol_box(-6.0, -0.5, -9.6, 6.0, 0.0, 0.2)
	k.sol_box(-6.0, 9.2, -9.6, 6.0, 13.0, 0.0)
	k.pop()
	# the sun kept out of it; two lamps hang in the third and the sixth
	var s: Cd = z.sh
	s.flat("shade", Cd.rect2(20.4, -6.6, 30.0, 6.6), 13.4, true)
	for q: float in [-1.0, 1.0]:
		s.quad("shade", Vector3(20.4, -0.2, 6.6 * q), Vector3(30.0, -0.2, 6.6 * q), Vector3(30.0, 13.4, 6.6 * q), Vector3(20.4, 13.4, 6.6 * q), Vector3(0, 0, q))
	for q: Array in [[22.9, 9.6, 3.6], [26.6, 7.9, 2.6]]:
		k.put(_egg_cluster(k, 7, 0.5, float(q[2])), Transform3D(Basis.IDENTITY, Vector3(q[0], q[1], 0)))
		z.omni(Vector3(q[0], float(q[1]) - float(q[2]) - 0.5, 0), PALE, 1.1, 9.0, {"gi": 1.2, "fog": 0.4, "role": "eve", "by": 0.6})
	z.probe(Vector3(25.2, 5.0, 0), Vector3(9.8, 11.0, 11.4), {"box": true, "interior": true, "off": Vector3(0, -2.6, 0)})
	z.thing({"id": "dome.orders", "p": Vector3(27.6, 1.8, 2.0), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ lamps like eggs
static func _egg(k: Cd) -> String:
	if k.has_part("egg"):
		return "egg"
	var p := k.piece("egg", 0.0)
	p.shadeless("egg")
	k.shadeless("egg")
	var from := p.buf("egg.p").v.size()
	p.lathe("egg.p", PackedVector2Array([v2(0.0, -0.40), v2(0.055, -0.385), v2(0.088, -0.352), v2(0.108, -0.305), v2(0.115, -0.26), v2(0.110, -0.215), v2(0.094, -0.165), v2(0.062, -0.115), v2(0.03, -0.09)]), 18)
	Parts._wrap(p, "egg.p", from, 0.115)
	p.lathe("gilt", PackedVector2Array([v2(0.035, -0.115), v2(0.045, -0.09), v2(0.03, -0.05), v2(0.012, -0.03), v2(0.006, 0.0)]), 10)
	p.lathe("gilt", PackedVector2Array([v2(0.0, -0.47), v2(0.014, -0.44), v2(0.03, -0.395), v2(0.05, -0.385)]), 10)
	return "egg"


static func _egg_cluster(k: Cd, n: int, r: float, drop: float) -> String:
	var nm := "eggs_%d_%d_%d" % [n, int(r * 100), int(drop * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	p.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.10, -0.01), v2(0.12, -0.05), v2(0.0, -0.08)]), 14)
	for j in n:
		var a := TAU * j * 0.382
		var q := v2(cos(a), sin(a)) * r * sqrt(float(j) / n)
		var y := -drop + 0.9 * absf(sin(j * 2.4)) - 0.3
		p.tube("gilt", PackedVector3Array([Vector3(q.x * 0.1, -0.05, q.y * 0.1), Vector3(q.x, y, q.y)]), 0.005, 4)
		p.put_flat(_egg(k), Transform3D(Basis.IDENTITY, Vector3(q.x, y, q.y)), k)
	return nm


## three hoops of them, one within another, hung from the crown on sheaves of chain; the lowest is just over a lifted hand
static func _lamps(z: Node3D) -> void:
	var k: Cd = z.k
	var top := Vector3(0, HC + 2.02 + 4.5 + 0.3 + 12.35, 0)
	k.tube("gilt", PackedVector3Array([top, Vector3(0, 17.4, 0)]), 0.045, 8)
	k.lathe("gilt", PackedVector2Array([v2(0.0, 17.55), v2(0.22, 17.45), v2(0.34, 17.25), v2(0.22, 17.05), v2(0.0, 16.9)]), 24)
	for q: Array in [[11.7, 3.35, 60, 20], [8.4, 4.1, 42, 14], [4.7, 4.85, 24, 8]]:
		var r: float = q[0]
		var y: float = q[1]
		k.lathe("gilt", PackedVector2Array([v2(r - 0.035, y - 0.03), v2(r + 0.035, y - 0.03), v2(r + 0.035, y + 0.03), v2(r - 0.035, y + 0.03), v2(r - 0.035, y - 0.03)]), 120)
		k.lathe("blk", PackedVector2Array([v2(r - 0.012, y + 0.03), v2(r + 0.012, y + 0.03), v2(r + 0.012, y + 0.11), v2(r - 0.012, y + 0.11), v2(r - 0.012, y + 0.03)]), 120)
		for j in int(q[2]):
			var a := TAU * (j + 0.5) / float(q[2])
			k.put(_egg(k), Transform3D(Basis.IDENTITY, Vector3(cos(a) * r, y - 0.02, sin(a) * r)))
		for j in int(q[3]):
			var a := TAU * j / float(q[3])
			k.tube("gilt", PackedVector3Array([Vector3(cos(a) * r, y + 0.05, sin(a) * r), Vector3(cos(a) * 0.25, 17.2, sin(a) * 0.25)]), 0.007, 4)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		z.omni(Vector3(cos(a) * 10.4, 2.9, sin(a) * 10.4), PALE, 2.3, 12.0, {"role": "eve", "by": 0.12, "gi": 1.3, "fog": 0.7, "shadow": j % 2 == 0, "cube": true, "size": 0.1, "name": "Hoop%d" % j})
	for j in 3:
		var a := TAU * j / 3.0
		z.omni(Vector3(cos(a) * 3.6, 3.9, sin(a) * 3.6), PALE, 1.7, 11.0, {"role": "eve", "by": 0.12, "gi": 1.0, "fog": 0.7})


# ------------------------------------------------------------------ the Sultan's Moon
static func _moon(z: Node3D) -> void:
	var kit := Cd.new()
	var up := 15.9      # the hook over the floor, near the crown of the great arch
	var y := 2.45 - up      # the middle of the moon's round
	kit.push(Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
	var pts := PackedVector2Array()
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var a0 := asin(1.047 / 1.95)
	var b0 := asin((1.047 - 0.45) / 1.75)
	for j in 29:
		var a := lerpf(a0, -PI - a0, j / 28.0)
		outer.append(v2(cos(a), sin(a)) * 1.95)
	for j in 29:
		var a := lerpf(-PI - b0, b0, j / 28.0)
		inner.append(v2(cos(a) * 1.75, 0.45 + sin(a) * 1.75))
	pts.append_array(outer)
	pts.append_array(inner)
	for s: float in [1.0, -1.0]:
		kit.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
		kit.plate("gilt.2", pts, 0.78)
		kit.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.78)))
		kit.mould("gilt", outer, Cd.prof_rope(0.07, 0.05), false)
		for j in 9:      # moonstones let into its face
			var a := -PI * 0.5 + (j - 4) * 0.27
			var w := 0.105 - 0.013 * absf(j - 4.0)
			kit.lathe_z("opal.m", Vector3(cos(a) * 1.63, 0.17 + sin(a) * 1.79, 0.0), w, 0.035, 20)
		kit.pop()
		kit.pop()
	kit.rule("gilt.2", Cd.up3(outer, 0.78), Cd.up3(outer, -0.78), 1.0, false)
	kit.rule("vt.bk", Cd.up3(inner, 0.78), Cd.up3(inner, -0.78), 1.0, false)
	kit.put(Parts.cushion(kit, "sk.wh", 2.3, 1.36, 0.42), Transform3D(Basis.IDENTITY, Vector3(0, -1.28, 0)))
	for q: Array in [[-1.02, -0.72, 0.62, "vt.bk"], [1.02, -0.72, -0.62, "vt.bk"], [-0.62, -0.78, 0.34, "da.wh"], [0.62, -0.78, -0.34, "da.wh"]]:
		kit.put(Parts.cushion(kit, str(q[3]), 0.72, 0.72, 0.22), Transform3D(Basis(Vector3.BACK, -float(q[2]) * 1.5), Vector3(q[0], q[1], -0.1)))
	# the red cords by which two men keep it going, one before it and one behind
	for s: float in [-1.0, 1.0]:
		var o := Vector3(1.24 * s, -0.96, 0.80 * s)
		kit.lathe_z("gilt", Vector3(o.x, o.y, 0.80 * s - 0.02 * s), 0.060, 0.03, 16, true)
		kit.tube("vt.cr", PackedVector3Array([o + Vector3(0, 0, 0.0), o + Vector3(0, -0.012, 0.05 * s), o + Vector3(0.006, -0.10, 0.062 * s), o + Vector3(-0.004, -0.55, 0.060 * s), o + Vector3(0.0, -0.98, 0.060 * s)]), 0.016, 8, true)
		kit.push(Transform3D(Basis.IDENTITY, o + Vector3(0.0, -1.10, 0.060 * s)))
		kit.lathe("vt.cr", PackedVector2Array([v2(0.0, -0.10), v2(0.030, -0.10), v2(0.024, 0.02), v2(0.012, 0.045), v2(0.026, 0.070), v2(0.020, 0.105), v2(0.0, 0.125)]), 14)
		kit.pop()
	# what it hangs by: a gilt chain from each horn, a bead every arm's length
	for s: float in [-1.0, 1.0]:
		for zz: float in [-0.5, 0.5]:
			var p0 := Vector3(1.62 * s, 1.08, zz * 0.5)
			var p1 := Vector3(1.05 * s, -y, zz * 0.5)
			kit.tube("gilt", PackedVector3Array([p0, p1]), 0.020, 8)
			for j in 19:
				kit.ball("gilt", p0.lerp(p1, (j + 0.5) / 19.0), 0.048, 10)
		kit.ball("gilt", Vector3(1.62 * s, 1.08, 0), 0.10, 14)
	kit.pop()
	kit.sol_hull(PackedVector3Array([Vector3(-1.9, y - 0.4, -0.78), Vector3(1.9, y - 0.4, -0.78), Vector3(-1.9, y - 0.4, 0.78), Vector3(1.9, y - 0.4, 0.78), Vector3(-1.0, y - 1.93, -0.78), Vector3(1.0, y - 1.93, -0.78), Vector3(-1.0, y - 1.93, 0.78), Vector3(1.0, y - 1.93, 0.78)]))
	var hook := Vector3(0, up, -20.8)
	var moon: Node3D = z.mover("Moon", kit, Transform3D(Basis.IDENTITY, hook), true)
	var k: Cd = z.k
	k.bx("iron", -1.5, up - 0.02, -21.0, 1.5, up + 0.16, -20.6, 0.01)
	k.bx("gilt", -1.56, up - 0.05, -20.9, 1.56, up + 0.0, -20.7, 0.01)
	var st := {"a": 0.0, "v": 0.0}
	z.tick(func(dt: float) -> void:
		if absf(float(st["a"])) + absf(float(st["v"])) < 0.0005:
			return
		var n := maxi(1, ceili(dt / 0.02))
		for _j in n:
			st["v"] = float(st["v"]) + (-0.654 * sin(float(st["a"])) - 0.035 * float(st["v"])) * dt / n
			st["a"] = float(st["a"]) + float(st["v"]) * dt / n
		moon.transform = Transform3D(Basis(Vector3.RIGHT, float(st["a"])), hook))
	z.thing({"id": "dome.moon", "p": Vector3(0.0, 1.3 - up, 0.0), "kind": "use", "reach": 3.2, "rides": moon, "act": func() -> void: st["v"] = clampf(float(st["v"]) - 0.13 * (1.0 if float(st["v"]) <= 0.0 else -1.0), -0.24, 0.24)})


# ------------------------------------------------------------------ the dais
static func _dais(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(0.0, 20.0)
	for j in 5:
		var r := 7.3 - 0.42 * j
		var a := PackedVector2Array()
		for i in 33:
			var t := PI + PI * i / 32.0
			a.append(c + v2(cos(t), sin(t)) * r)
		k.prism(BW[j % 2], a, 0.15 * j - (0.0 if j == 0 else 0.02), 0.15 * (j + 1))
		k.sweep("gilt", a, PackedVector2Array([v2(-0.012, 0.15 * (j + 1) - 0.035), v2(-0.02, 0.15 * (j + 1) - 0.01), v2(-0.008, 0.15 * (j + 1) + 0.004), v2(0.03, 0.15 * (j + 1) + 0.004)]), 0.0, {"at": c})
	var hull := PackedVector3Array()      # (a body goes up them as up a slope)
	for i in 17:
		var t := PI + PI * i / 16.0
		for q: Array in [[7.3 + 0.36, 0.0], [7.3 - 0.42 * 4 - 0.02, 0.75]]:
			hull.append(Vector3(c.x + cos(t) * float(q[0]), q[1], c.y + sin(t) * float(q[0])))
	hull.append_array(PackedVector3Array([Vector3(-5.6, 0.0, 20.0), Vector3(5.6, 0.0, 20.0)]))
	k.sol_hull(hull)
	# a round couch four metres across, under a tent of the same gores on six gilt reeds, a wheel on its top
	var m := Vector3(0, 0.75, 17.0)
	k.push(Transform3D(Basis.IDENTITY, m))
	k.lathe("blk", PackedVector2Array([v2(2.12, 0.0), v2(2.12, 0.12), v2(2.05, 0.16), v2(2.05, 0.34), v2(2.0, 0.36)]), 60)
	k.lathe("gilt", PackedVector2Array([v2(2.13, 0.10), v2(2.15, 0.13), v2(2.08, 0.17)]), 60)
	k.lathe("vt.bk", PackedVector2Array([v2(2.0, 0.35), v2(2.06, 0.42), v2(2.05, 0.52), v2(1.95, 0.58), v2(0.0, 0.62)]), 60)
	for j in 11:
		var t := PI * (0.06 + 0.88 * j / 10.0)
		k.put(Parts.cushion(k, ["da.wh", "sk.wh", "vt.bk"][j % 3], 0.78, 0.74, 0.24, "gilt"), Transform3D(Basis(Vector3.UP, -t - PI * 0.5) * Basis(Vector3.RIGHT, -1.05), Vector3(cos(t) * 1.72, 0.92, sin(t) * 1.72)))
	k.put(Parts.bolster(k, "da.go", 0.17, 1.15), Transform3D(Basis(Vector3.UP, 0.5), Vector3(-1.1, 0.78, -0.35)))
	k.put(Parts.bolster(k, "da.go", 0.17, 1.15), Transform3D(Basis(Vector3.UP, -0.5), Vector3(1.1, 0.78, -0.35)))
	k.sol_cyl(Vector3.ZERO, 2.1, 0.60)
	var hex := Cd.ring(12, 2.5, Vector2.ZERO, PI / 12.0)
	for j in 6:
		var p := hex[j * 2]
		k.lathe_at("gilt", p, PackedVector2Array([v2(0.0, 0.0), v2(0.13, 0.0), v2(0.12, 0.08), v2(0.055, 0.14), v2(0.045, 0.5), v2(0.045, 3.3), v2(0.07, 3.36), v2(0.045, 3.44), v2(0.0, 3.46)]), 14)
		k.sol_cyl(Vector3(p.x, 0, p.y), 0.07, 3.4)
	k.tent(["sk.bk", "sk.wh"], Cd.ring(12, 2.62, Vector2.ZERO, PI / 12.0), 3.4, Vector2.ZERO, 1.75, 0.34, 2, 0.16)
	for j in 24:
		var t0 := TAU * j / 24.0
		k.put(_scallop(k, ["sk.wh", "sk.bk"][j % 2]), Transform3D(Basis(Vector3.UP, -t0 + PI * 0.5), Vector3(cos(t0) * 2.56, 3.42, sin(t0) * 2.56)))
	k.put(Parts.finial(k, 0.9, "gilt", true), Transform3D(Basis.IDENTITY, Vector3(0, 5.12, 0)))
	k.put(Parts.bowl_lamp(k, 0.30, 0.9, "al.o", "silv"), Transform3D(Basis.IDENTITY, Vector3(0, 4.9, 0)))
	k.pop()
	z.omni(m + Vector3(0, 3.0, 0), WARM, 1.3, 7.0, {"role": "eve", "by": 0.5, "shadow": true, "cube": true, "size": 0.08, "gi": 1.2, "fog": 0.5})
	var r := {"c": Vector2.ZERO, "y": 0.75}
	Sets.tray(z, r, -3.3, 16.2, ["fruit", "sweets", "melon"], {"r": 0.5, "h": 0.44, "key": "gilt"})
	Sets.tray(z, r, 3.3, 16.2, ["pilaf", "birds"], {"r": 0.5, "h": 0.44, "key": "gilt"})
	z.prop("xanadu_court_censer", Vector3(-4.4, 0.45, 15.6), 0.0)
	z.prop("xanadu_court_censer", Vector3(4.4, 0.45, 15.6), 0.0)
	z.thing({"id": "dome.couch", "p": Vector3(0.0, 1.7, 17.0), "kind": "sit", "reach": 3.4})


static func _scallop(k: Cd, key: String) -> String:
	var nm := "scallop_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	Parts.cloth(p, key, 0.67, 0.36, 8, 4, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 0.67, -v * 0.36 * pow(sin(PI * clampf(u, 0.02, 0.98)), 0.5), 0.015 * sin(u * TAU * 2.0)), true, true)
	Parts.tassel(p, "gilt", Vector3(0, -0.36, 0), 0.8)
	return nm


# ------------------------------------------------------------------ the guests' places
static func _guests(z: Node3D) -> void:
	var k: Cd = z.k
	var foods := [["pilaf", "birds", "bread"], ["fruit", "sweets"], ["melon", "nuts", "sweets"], ["soup", "bread"], ["fruit", "birds"], ["pilaf", "fruit", "nuts"]]
	var i := 0
	# (each has a mattress against the step behind it, a bolster along that and a small cushion for the elbow)
	for q: Array in [[12.66, -0.42, 28, 11.42], [9.66, -0.84, 20, 8.42]]:
		var r: float = q[0]
		var y: float = q[1]
		var n: int = q[2]
		for j in n:
			var a := TAU * (j + 0.5) / n
			var off := absf(fposmod(a + PI / 4.0, PI / 2.0) - PI / 4.0) * r      # (how far from the nearest way down)
			if off < 2.35:
				continue
			var d := v2(cos(a), sin(a))
			var turn := Basis(Vector3.UP, atan2(-d.x, -d.y))
			var key: String = ["vt.bk", "mu.wh"][i % 2]
			k.put(Parts.cushion(k, key, 1.55, 0.92, 0.17, "gilt"), Transform3D(turn, Vector3(d.x * r, y, d.y * r)))
			var at := r + 0.54 - 0.03 - 0.15
			k.put(Parts.bolster(k, ["da.wh", "da.go", "da.wh", "sk.bk"][i % 4], 0.15, 1.24, "gilt"), Transform3D(turn, Vector3(d.x * at, y + 0.292, d.y * at)))
			var s := 0.44 if (i * 5) % 3 else -0.44
			k.put(Parts.cushion(k, ["sk.bk", "da.wh", "da.go"][i % 3], 0.44, 0.40, 0.15, "gilt"), Transform3D(turn * Basis(Vector3.UP, -0.24 * signf(s)) * Basis(Vector3.RIGHT, -0.92), Vector3(d.x * (at - 0.265), y + 0.315, d.y * (at - 0.265)) + turn * Vector3(s, 0, 0)))
			if i % 2 == 0:
				var a2 := TAU * (j + 1.0) / n
				var off2 := absf(fposmod(a2 + PI / 4.0, PI / 2.0) - PI / 4.0) * r
				if off2 > 2.0:
					Sets.tray(z, {"c": Vector2.ZERO, "y": y}, cos(a2) * float(q[3]), sin(a2) * float(q[3]), foods[(i / 2) % foods.size()], {"r": 0.46, "h": 0.34, "key": "silv" if i % 4 == 0 else "gilt", "plate": "gilt", "ware": "gz.wh", "turn": rad_to_deg(-a2)})
			i += 1
	# black urns with white in them on the walk round, two at the head of each way down
	for e in 4:
		for s: float in [-1.0, 1.0]:
			var p := v2(13.95, 2.6 * s).rotated(PI * 0.5 * e)
			if e == 1:
				continue
			Sets.pot(z, {"c": Vector2.ZERO, "y": 0.0}, "treelily" if e != 3 else "bell", p.x, p.y, 0.95, "gz.bk", "gilt", 1.0 if e != 3 else 0.35)


# ------------------------------------------------------------------ the four rivers
## five shells one under another in a corner, and what runs from the one into the next
static func _river(z: Node3D, q: Vector2, still: String, falls: String, id: String, hue: String) -> void:
	var k: Cd = z.k
	var d := q.normalized()
	var t := v2(-d.y, d.x)
	var m := q * (20.0 - 2.55)
	var a := m - t * 3.6
	var b := m + t * 3.6
	var L := a.distance_to(b)
	var op := {"s": L * 0.5, "y": 0.0, "w": 4.3, "h": 7.4, "head": "persian", "n": 10, "orders": [[0.10, -0.06, "gilt"], [0.34, 0.06, "blk"], [0.08, 0.06, "gilt"]], "rev": "blk", "deep": 0.16, "sill": "",
		"niche": {"back": "blk", "hood": ["blk", "cal", "blk", "gilt"], "edge": "gilt", "deep": 0.16, "floor": "blk"}}
	k.wall2(a, b, Vector2.ZERO, 0.0, 9.55, [op], [[0.0, 0.55, "blk"], [0.55, 0.63, "gilt"], [0.63, 9.55, "cal"]], {"solid": false, "foot": 0.0})
	k.push(Cd.wall_frame(a, b, Vector2.ZERO, 0.0) * Transform3D(Basis.IDENTITY, Vector3(L * 0.5, 0, 0)))
	k.bx("gilt", -L * 0.5, 9.50, -0.05, L * 0.5, 9.58, 0.05, 0.0, "nb")
	k.flat("cal", PackedVector2Array([v2(-L * 0.5, 0.0), v2(L * 0.5, 0.0), v2(0.0, -L * 0.5)]), 9.56)
	k.crest("cal", PackedVector2Array([v2(-L * 0.5 + 0.1, -0.05), v2(L * 0.5 - 0.1, -0.05)]), 9.56, 0.5, 0.62, {"kind": "step"})
	k.sol_box(-L * 0.5, 0.0, -0.4, -2.15, 9.5, 0.0)
	k.sol_box(2.15, 0.0, -0.4, L * 0.5, 9.5, 0.0)
	# shells
	var rs := [0.42, 0.62, 0.84, 1.08, 1.34]
	var ys := [5.0, 4.2, 3.35, 2.45, 1.5]
	for j in 5:
		var r: float = rs[j]
		var y: float = ys[j]
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, y, -0.95)))
		k.loft("cal", [[Cd.ring(48, r * 0.16), -r * 0.62], [Cd.fluted(r * 0.55, 12, 0.03, 0.0, 4, true), -r * 0.42], [Cd.fluted(r * 0.92, 12, 0.05, 0.0, 4, true), -r * 0.12], [Cd.fluted(r, 12, 0.055, 0.0, 4, true), 0.0]])
		k.band("gilt", Cd.fluted(r * 1.01, 12, 0.055, 0.0, 4, true), Cd.fluted(r * 0.93, 12, 0.055, 0.0, 4, true), 0.004)
		k.flat(still, Cd.fluted(r * 0.94, 12, 0.055, 0.0, 4, true), -0.012)
		var y1: float = (float(ys[j + 1]) - 0.012 if j < 4 else 0.395) - y
		for i in 7:      # (from the tip of every lobe on this side, and into the next bowl: not on its rim)
			var an := PI * i / 6.0
			var g := 0.20 * sqrt(0.10 / maxf(0.2, -y1))
			if id == "honey":      # comes broad over the lip, draws out as it falls, and lays itself in rings where it arrives
				var d2 := Vector3(cos(an), 0, sin(an))
				var w := (0.0115 + 0.0030 * j) * (1.2 if i % 2 == 0 else 0.9)
				var pts := PackedVector3Array([d2 * (r * 0.95) + Vector3(0, 0.006, 0), d2 * (r * 1.045) + Vector3(0, 0.0, 0), d2 * (r * 1.045 + 0.022) + Vector3(0, -0.05, 0)])
				var wide := [w * 3.0, w * 2.7, w * 2.1]
				for f: float in [0.08, 0.2, 0.4, 0.7, 1.0]:
					pts.append(d2 * (r * 1.045 + 0.022 + g * sqrt(f)) + Vector3(0, lerpf(-0.05, y1 + 0.03, f), 0))
					wide.append(w * lerpf(1.7, 0.62, sqrt(f)))
				k.tube(falls, pts, wide, 7)
				var foot := d2 * (r * 1.045 + 0.022 + g) + Vector3(0, y1, 0)
				var coil := PackedVector3Array()
				for o in 25:
					var u := o / 24.0
					coil.append(foot + Vector3(cos(u * TAU * 2.6 + i), 0, sin(u * TAU * 2.6 + i)) * lerpf(w * 3.6, w * 0.6, u) + Vector3(0, w * 0.5 + u * 0.028, 0))
				k.tube(falls, coil, w * 0.72, 5)
				continue
			for h in 3:      # threads: one from the tip, a thinner one from either side of it, smooth at first and then in beads
				var an2: float = an + [0.0, -0.052, 0.047][h]
				var d2 := Vector3(cos(an2), 0, sin(an2))
				var w: float = (0.0066 + 0.0015 * j) * [1.25 if i % 2 == 0 else 0.95, 0.52, 0.44][h]
				var lip := r * (1.045 if h == 0 else 1.030)
				var pts := PackedVector3Array([d2 * (r * 0.95) + Vector3(0, 0.004, 0), d2 * lip + Vector3(0, -0.002, 0), d2 * (lip + 0.020) + Vector3(0, -0.045, 0)])
				var wide := [w * 2.3, w * 1.9, w * 1.35]
				for e in 9:
					var f := (e + 1) / 9.0
					pts.append(d2 * (lip + 0.020 + g * sqrt(f)) + Vector3(0, lerpf(-0.045, y1, f), 0))
					wide.append(w * lerpf(1.2, 0.66, sqrt(f)) * (1.0 + 0.34 * f * sin(e * 2.4 + i * 1.7 + h * 2.1 + j)))
				k.tube(falls, pts, wide, 6 if h == 0 else 4)
		k.pop()
	# the spring: a gilt mouth
	k.put(k.wheel_part("gilt", 8, 0.25), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.42), Vector3(0, 6.1, -1.55)))
	k.tube(falls, PackedVector3Array([Vector3(0, 6.05, -1.5), Vector3(0, 6.0, -1.32), Vector3(0, 5.84, -1.14), Vector3(0, 5.5, -1.02), Vector3(0, 5.2, -0.97), Vector3(0, 4.985, -0.955)]), [0.034, 0.033, 0.030, 0.024, 0.020, 0.018] if id != "honey" else [0.042, 0.040, 0.036, 0.022, 0.015, 0.013], 9)
	# the basin
	var rim := PackedVector2Array()
	var ins := PackedVector2Array()
	for j in 5:
		var an := PI * j / 4.0
		rim.append(v2(cos(an), sin(an)) * 2.75)
		ins.append(v2(cos(an), sin(an)) * 2.42)
	k.prism("blk", rim, 0.0, 0.50, {"top": false})
	for j in 4:
		k.flat("cal", PackedVector2Array([rim[j], rim[j + 1], ins[j + 1], ins[j]]), 0.50)
		k.quad("cal", Vector3(ins[j].x, 0.2, ins[j].y), Vector3(ins[j + 1].x, 0.2, ins[j + 1].y), Vector3(ins[j + 1].x, 0.50, ins[j + 1].y), Vector3(ins[j].x, 0.50, ins[j].y), Vector3(-(ins[j].x + ins[j + 1].x), 0, -(ins[j].y + ins[j + 1].y)).normalized())
		k.sol_hull(PackedVector3Array([Vector3(rim[j].x, 0, rim[j].y), Vector3(rim[j + 1].x, 0, rim[j + 1].y), Vector3(ins[j].x, 0, ins[j].y), Vector3(ins[j + 1].x, 0, ins[j + 1].y), Vector3(rim[j].x, 0.5, rim[j].y), Vector3(rim[j + 1].x, 0.5, rim[j + 1].y), Vector3(ins[j].x, 0.5, ins[j].y), Vector3(ins[j + 1].x, 0.5, ins[j + 1].y)]))
	k.sweep("gilt", rim, PackedVector2Array([v2(-0.02, 0.44), v2(-0.035, 0.47), v2(-0.015, 0.504), v2(0.04, 0.504)]), 0.0, {"at": Vector2.ZERO})
	var pool := ins.duplicate()
	pool.append(v2(-1.9, -1.2))
	pool.append(v2(1.9, -1.2))
	k.flat(still, pool, 0.40)
	k.sol_box(-2.4, 0.0, -2.2, 2.4, 3.0, -0.3)
	for j in 5:
		k.put(Parts.cup(k, "gilt" if j % 2 == 0 else "silv"), Transform3D(Basis.IDENTITY, Vector3(-1.5 + 0.7 * j, 0.50, sqrt(maxf(0.0, 2.58 * 2.58 - pow(-1.5 + 0.7 * j, 2.0))) * 0.955)))
	k.put(Parts.ewer(k, 0.36, "gilt"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(2.2, 0.50, 1.25)))
	# two bands of silk in its colour: the only colours in the room
	for s: float in [-1.0, 1.0]:
		k.put(Parts.hanging(k, hue, 0.62, 5.6, "gilt", 0.0, "vt.bk"), Transform3D(Basis.IDENTITY, Vector3(3.08 * s, 2.3, 0.02)))
	z.omni((k.xf as Transform3D) * Vector3(0, 4.4, 2.2), WARM, 1.5, 9.0, {"role": "eve", "by": 0.45, "gi": 1.0, "fog": 0.4, "spec": 1.2, "name": "River_" + id})
	z.thing({"id": "dome.river." + id, "p": (k.xf as Transform3D) * Vector3(0, 0.7, 2.4), "kind": "use", "reach": 2.6})
	if id == "milk":
		k.put(Cats.cat(k, "sits", 1), Transform3D(Basis(Vector3.UP, PI + 1.42), Vector3(1.15, 0.0, 3.02)))
		z.thing({"id": "dome.cat", "p": (k.xf as Transform3D) * Vector3(1.15, 0.25, 3.02), "kind": "look", "reach": 2.4})
	k.pop()


# ------------------------------------------------------------------ the rotunda and its black stair
const ROT := Vector2(37.5, 0.0)

## a round wall in stripes that go down with the stair in its middle: the same screw in the rotunda and, dy lower, in the ice
static func stripes(k: Cd, c: Vector2, r: float, y0: float, y1: float, dy: float, keys: Array, doors: Array) -> void:
	var turn := 24.0 * 11.5 / 66.0
	var b := turn / 4.0
	for i in 96:
		var th := TAU * (i + 0.5) / 96.0
		var fr := Cd.facing_in(th, 0.0, r * cos(PI / 96.0), c)
		var w := r * tan(PI / 96.0) + 0.001
		var holes: Array = []
		for q: Array in doors:
			var da := wrapf(th - float(q[0]), -PI, PI)
			if absf(da) < 0.55:
				var l := Cd.grow(Cd.outline("persian", q[1], q[2], 10), 0.45, false)      # (the portal's own face covers the rest)
				var h := PackedVector2Array()
				for p in l:
					h.append(v2((asin(clampf(p.x / r, -1.0, 1.0)) - da) * r, p.y))
				holes.append(h)
		k.push(fr)
		var s0 := (th - TAU / 192.0) / TAU * turn - dy
		var s1 := (th + TAU / 192.0) / TAU * turn - dy
		var j := floori((y0 + s0 - turn) / b) - 1
		while j * b < y1 + turn * 2.0:
			# (x runs to the right as one looks at the wall from the middle, that is with the angle)
			var ya := j * b - s0
			var yb := j * b - s1
			var p := PackedVector2Array([v2(-w, ya), v2(w, yb), v2(w, yb + b), v2(-w, ya + b)])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(p, PackedVector2Array([v2(-w, y0), v2(w, y0), v2(w, y1), v2(-w, y1)])):
				var bits: Array = [part]
				for h: PackedVector2Array in holes:
					var next: Array = []
					for x: PackedVector2Array in bits:
						next.append_array(Geometry2D.clip_polygons(x, h))
					bits = next
				for x: PackedVector2Array in bits:
					if absf(Cd.area2(x)) > 1e-4:
						k.plate(str(keys[posmod(j, 2)]), x, 0.0)
			j += 1
		k.pop()


static func _rotunda(z: Node3D) -> void:
	var k: Cd = z.k
	var c := ROT
	var r := 7.0
	var rise := 11.5 / 66.0
	var dth := -TAU / 24.0      # (a turn every twenty-four treads: 4.18 m; the walls' stripes go down with it)
	var doors := [[PI, 3.6, 6.0, "blk"], [-PI * 0.5, 2.8, 4.0, "blk"]]      # (to the hall; to the garden)
	var top := 11.0
	stripes(k, c, r, 0.0, top, 0.0, BW, doors)
	for i in 24:
		var th := TAU * (i + 0.5) / 24.0
		var open := 0.0
		for q: Array in doors:
			if absf(wrapf(th - float(q[0]), -PI, PI)) < asin((float(q[1]) * 0.5 + 0.7) / r):
				open = float(q[2]) - 0.8
		k.push(Cd.facing_in(th, 0.0, r, c))
		k.sol_box(-0.95, open, -0.5, 0.95, 16.0, 0.0)
		k.pop()
	# its two doors: the portals stand a little into the room
	for q: Array in doors:
		var g := 0.62
		var w0: float = float(q[1]) * 0.5 + g
		var face := sqrt(r * r - w0 * w0)
		k.push(Cd.facing_in(q[0], 0.0, face, c))
		k.opening({"s": 0.0, "y": 0.0, "w": q[1], "h": q[2], "head": "persian", "n": 10, "orders": [[0.08, -0.05, "gilt"], [0.46, 0.05, "cal"], [0.08, 0.06, "gilt"]], "rev": "blk", "deep": 8.2 - face, "sill": "blk"})
		var l := Cd.grow(Cd.outline("persian", q[1], q[2], 10), g, false)
		var back := PackedVector3Array()
		for p in l:
			back.append(Vector3(p.x, p.y, face - sqrt(maxf(0.0, r * r - p.x * p.x)) - 0.02))
		k.rule("gilt.2", Cd.up3(l, 0.0), back, -1.0, false)
		for s: float in [-1.0, 1.0]:
			k.sol_box(minf(s * float(q[1]) * 0.5, s * (w0 + 0.2)), 0.0, face - 8.2, maxf(s * float(q[1]) * 0.5, s * (w0 + 0.2)), float(q[2]), 0.0)
		k.pop()
	# the vault: black, with a ring of white and the stars let into it
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("gilt", PackedVector2Array([v2(r, top - 0.04), v2(r - 0.18, top + 0.02), v2(r - 0.24, top + 0.14), v2(r - 0.14, top + 0.26), v2(r - 0.03, top + 0.3)]), 96, 0.0, TAU, true)
	var prof := PackedVector2Array()
	for j in 15:
		var t := PI * 0.5 * j / 14.0
		prof.append(v2(maxf(0.0, r * cos(t)), top + 0.28 + 4.9 * sin(t)))
	k.lathe("blk", prof, 72, 0.0, TAU, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 97
	for j in 150:
		var t := asin(sqrt(rng.randf()) * 0.98)
		var a := rng.randf() * TAU
		var n := Vector3(cos(a) * cos(t) * 4.9, sin(t) * 7.0, sin(a) * cos(t) * 4.9).normalized()
		var p := Vector3(cos(a) * cos(t) * r, top + 0.28 + 4.9 * sin(t), sin(a) * cos(t) * r) - n * 0.03
		k.put(_star(k), Transform3D(Basis.looking_at(n, Vector3(0, 0, 1) if absf(n.y) > 0.9 else Vector3.UP).scaled(Vector3.ONE * rng.randf_range(0.5, 1.5)), p))
	# the floor: rings again, down to the well; a black parapet round it, open where the stair begins
	var well := 2.95
	var radii := [well, 3.5, 4.1, 4.75, 5.45, 6.2, r + 0.05]
	for j in 6:
		k.band(BW[(j + 1) % 2], Cd.ring(96, radii[j + 1]), Cd.ring(96, radii[j]), 0.0)
	k.lathe("blk", PackedVector2Array([v2(well, -0.95), v2(well, 0.0)]), 72, 0.0, TAU, true)
	for j in 24:
		var a0 := TAU * j / 24.0
		var a1 := TAU * (j + 1) / 24.0
		k.sol_floor(PackedVector2Array([v2(cos(a0), sin(a0)) * well, v2(cos(a0), sin(a0)) * 7.4, v2(cos(a1), sin(a1)) * 7.4, v2(cos(a1), sin(a1)) * well]), 0.0, 0.5)
	# the stair itself, from the foot in the ice to here: black treads with a white nosing on a gilt reed, open in the middle where the lamps hang
	var n := 66
	var th1 := PI * 0.5      # it arrives on the side away from both doors
	var th0 := th1 - dth * n
	k.helix("blk", Vector2.ZERO, 0.78, 2.72, -11.5, th0, dth, rise, n, {"thick": 0.10, "nose": "cal"})
	k.helix_guard(Vector2.ZERO, 0.80, 1.05, -11.5, th0, dth, rise, 0, n)
	k.helix_guard(Vector2.ZERO, 2.70, 1.05, -11.5, th0, dth, rise, 0, n - 1)
	var inn := PackedVector3Array()
	var out := PackedVector3Array()
	var under := PackedVector3Array()
	for j in n + 1:
		var a := th0 + dth * j
		var y := -11.5 + rise * (j + 0.5)
		inn.append(Vector3(cos(a) * 0.80, y + 0.95, sin(a) * 0.80))
		out.append(Vector3(cos(a) * 2.68, y + 0.95, sin(a) * 2.68))
		under.append(Vector3(cos(a) * 2.68, y - 0.16, sin(a) * 2.68))
		if j < n:
			k.tube("gilt", PackedVector3Array([out[j], out[j] - Vector3(0, 1.0, 0)]), 0.012, 5)
			if j % 2 == 0:
				k.tube("gilt", PackedVector3Array([inn[j], inn[j] - Vector3(0, 1.0, 0)]), 0.012, 5)
	k.tube("gilt", out, 0.026, 8, true)
	k.tube("gilt", inn, 0.022, 8, true)
	k.tube("blk", under, 0.07, 8, true)
	# its landing: a piece of the floor over the well, from the last tread to where one steps off it on to the ring; a rail goes round its two open sides
	var land := deg_to_rad(33.0)
	k.helix_head("blk", Vector2.ZERO, 0.78, well + 0.03, 0.0, th1, -land, {"thick": 0.10})      # (the stair goes round against the angle)
	var hand := PackedVector3Array()
	for j in 5:
		hand.append(Vector3(cos(th1 - land * j / 4.0), 0.0, sin(th1 - land * j / 4.0)) * 0.80)
	hand.append(Vector3(cos(th1 - land), 0.0, sin(th1 - land)) * well)
	k.handrail("gilt", hand, 0.24)
	for j in 22:      # the parapet round the well: all but the landing's width
		var a0 := th1 + (TAU - land) * j / 22.0
		var a1 := th1 + (TAU - land) * (j + 1) / 22.0
		var p0 := Vector3(cos(a0) * well, 0, sin(a0) * well)
		var p1 := Vector3(cos(a1) * well, 0, sin(a1) * well)
		k.tube("gilt", PackedVector3Array([p0 + Vector3(0, 0.95, 0), p1 + Vector3(0, 0.95, 0)]), 0.03, 8)
		k.tube("gilt", PackedVector3Array([p0, p0 + Vector3(0, 0.95, 0)]), 0.02, 6)
		for i in 3:
			var p := p0.lerp(p1, (i + 0.5) / 3.0)
			k.tube("blk", PackedVector3Array([p, p + Vector3(0, 0.95, 0)]), 0.012, 5)
		k.sol_hull(PackedVector3Array([p0 * 0.99, p1 * 0.99, p0 * 1.02, p1 * 1.02, p0 * 0.99 + Vector3(0, 1.0, 0), p1 * 0.99 + Vector3(0, 1.0, 0), p0 * 1.02 + Vector3(0, 1.0, 0), p1 * 1.02 + Vector3(0, 1.0, 0)]))
	# forty eggs on one cord from the crown to the ice
	k.tube("vt.cr", PackedVector3Array([Vector3(0, 16.1, 0), Vector3(0, -9.6, 0)]), 0.010, 5)
	for j in 40:
		var a := j * 2.399
		k.put(_egg(k), Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.30, 13.0 - 0.56 * j, sin(a) * 0.30)))
		k.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.30, 13.0 - 0.56 * j, sin(a) * 0.30), Vector3(0, 13.25 - 0.56 * j, 0)]), 0.004, 4)
	k.pop()
	for q: Array in [[9.0, 1.3, 13.0, PALE], [4.0, 1.2, 11.0, PALE], [-2.4, 1.6, 8.0, COLD], [-7.4, 1.8, 9.0, COLD]]:
		z.omni(Vector3(c.x, q[0], c.y), q[3], q[1], q[2], {"gi": 1.3, "fog": 0.6, "shadow": float(q[0]) < 5.0 and float(q[0]) > 0.0, "cube": true, "size": 0.16, "role": "eve", "by": 0.75})
	(z.sh as Cd).flat("shade", Cd.ring(24, 7.8, c), 17.0, true)
	for i in 24:
		var th := TAU * (i + 0.5) / 24.0
		if absf(wrapf(th + PI * 0.5, -PI, PI)) < 0.24:
			continue
		var s: Cd = z.sh
		s.push(Cd.facing_in(th, 0.0, 7.6, c))
		s.quad("shade", Vector3(-1.05, -0.2, 0), Vector3(1.05, -0.2, 0), Vector3(1.05, 17.0, 0), Vector3(-1.05, 17.0, 0), Vector3(0, 0, -1))
		s.pop()
	z.probe(Vector3(c.x, 7.6, c.y), Vector3(14.6, 16.4, 14.6), {"box": true, "interior": true, "off": Vector3(3.6, -4.6, 3.2)})
	z.thing({"id": "dome.stair", "p": Vector3(c.x + 2.0, 1.0, c.y + 3.6), "kind": "look", "reach": 3.0})


static func _star(k: Cd) -> String:
	if k.has_part("pane_star"):
		return "pane_star"
	var p := k.piece("pane_star")
	k.shadeless("pane_star")
	var l := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16.0
		l.append(v2(cos(a), sin(a)) * (0.10 if j % 2 == 0 else 0.052))
	p.plate("gl.star", l, 0.0)
	return "pane_star"


# ------------------------------------------------------------------ behind the lattice
static func _lattice(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for x: float in [-5.9, 5.9]:
		win.append({"x": x, "y": 0.95, "w": 4.6, "h": 4.4, "head": "persian", "n": 10, "orders": [[0.05, -0.05, "gilt"], [0.20, 0.04, "basp"]], "rev": NIGHT, "deep": 0.9, "open": true, "sill": NIGHT})
	var r := Rooms.dress(z, "dome.lattice", {
		"floor": {"key": "blkw", "border": [[0.30, "basp"], [0.03, "brass"]]},
		"bands": [[0.0, 0.9, "basp"], [0.9, 0.93, "gilt"], [0.93, 4.9, "da.#4d443a"], [4.9, 4.93, "gilt"], [4.93, 99.0, NIGHT]],
		"at": {"dome.hall": {"orders": [[0.05, -0.05, "gilt"], [0.28, 0.05, "basp"], [0.04, 0.06, "gilt"]], "rev": NIGHT, "deep": 0.95}, "harem.golden": {"orders": [[0.05, -0.05, "gilt"], [0.28, 0.05, "basp"], [0.04, 0.06, "gilt"]], "rev": "ta.go", "deep": 0.6}},
		"cut": ["harem.golden"], "wall": [],
		"corn": {"honey": ["basp", "gilt.2"], "edge": "gilt", "tiers": 2, "wide": 0.40, "hi": 0.28, "out": 0.20},
		"ceil": {"k": "tent", "keys": ["sk.#2b2723", "sk.#38332d"], "h": 0.72, "sag": 0.30}}, {"win": {1: win}})      # (its crown stays under the lid and in the reach of the room's own light)
	Rooms.shade_top(z, r["poly"], 6.8)
	Sets.carpet(z, r, "rg.still", 3.6, 5.4, 0.2, -6.0, 0.0)
	Sets.carpet(z, r, "rg.still", 3.6, 5.4, 0.2, 6.0, 0.0)
	# divans at the lattice, high enough to see over the sill; behind them what one needs on a long evening
	for s: float in [-1.0, 1.0]:
		Sets.seat(z, r, 1, 5.9 * s - 2.3, 5.9 * s + 2.3, {"base": "basp", "bed": "vt.#2a2622", "cushions": ["da.#8f8778", "da.#4a443c", "da.#b9b09c"], "d": 1.0, "h": 0.52})
		Sets.tray(z, r, 1.0, 6.0 * s, ["sweets", "fruit", "nuts"], {"r": 0.42, "h": 0.40})
		Sets.round_seats(z, r, 0.0, 6.0 * s, 1.35, 4, ["da.#8f8778", "vt.#2a2622", "da.#4a443c"], 0.6)
	Rooms.furnish(z, r, [["xanadu_court_great_divan", -2.4, -8.6, 90.0], ["xanadu_court_low_table", -1.0, -9.0, 0.0], ["xanadu_court_instrument_rack", -2.9, 8.6, 90.0], ["xanadu_court_censer", 2.6, 1.9, 0.0], ["xanadu_court_censer", 2.6, -1.9, 0.0], ["jimjam_court_telescope", 1.6, 9.9, 60.0]], {"lacquer": "blkw", "cloth": "da.#4a443c", "wood": "blkw", "tile": "basp"})
	# (behind a lattice one sees out and is not seen: less light than in the hall, but enough to sort pistachios by)
	Sets.hung(z, r, "bowl", 0.0, -6.0, 5.6, 2.1, 3.2, 10.0, {"r": 0.30, "key": "silv", "role": {}, "shadow": true, "col": Color(1.0, 0.78, 0.50)})
	Sets.hung(z, r, "bowl", 0.0, 6.0, 5.6, 2.1, 3.2, 10.0, {"r": 0.30, "key": "silv", "role": {}, "shadow": true, "col": Color(1.0, 0.78, 0.50)})
	for s: float in [-9.6, -2.9, 2.9, 9.6]:
		Sets.arm(z, r, 3, s, 2.05, 0.85, 6.0, {"role": {}, "col": Color(1.0, 0.76, 0.46)})
	z.probe(Rooms.p3(r, 0, 3.4, 0), Vector3(7.4, 7.0, 24.2), {"box": true, "interior": true, "off": Vector3(-1.0, -0.8, 0)})
	z.thing({"id": "dome.behind", "p": Rooms.p3(r, 2.4, 1.6, -6.0), "kind": "look"})
	# in the corner somebody has turned back the silk, so that one sees from the cushions what is under it
	Sets.on(z, r, 1, func(L: float) -> void: House.behind(k, 0.012 - L * 0.5, 1.0, 0.932, "da.#4d443a"))
	Sets.arm(z, r, 1, -9.55, 2.05, 0.95, 5.0, {"role": {}, "col": Color(1.0, 0.80, 0.54)})
	z.thing({"id": "dome.old", "p": Rooms.p3(r, 3.5, 1.75, -11.3), "kind": "look", "reach": 3.4})


# ------------------------------------------------------------------ outside the great arch
static func _terrace(z: Node3D) -> void:
	var k: Cd = z.k
	var y := -3.7
	# a stage over the head of the pool: black and white rays from the arch, a white parapet, a stair down on either hand
	var m := v2(0.0, -21.6)
	var deck := Cd.rect2(-7.2, -25.7, 7.2, -20.18)
	for j in 32:
		var a0 := -PI * j / 32.0
		var a1 := -PI * (j + 1) / 32.0
		for p: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array([m, m + v2(cos(a0), sin(a0)) * 20.0, m + v2(cos(a1), sin(a1)) * 20.0]), deck):
			k.flat(BW[j % 2], p, -0.006)
	k.sol_floor(Cd.rect2(-7.2, -25.7, 7.2, -20.2), -0.02, 0.4)      # (and in under the arch, as far as the hall's own floor)
	k.bx("cal", -7.2, y, -25.7, 7.2, -0.02, -25.4, 0.0, "stb")
	k.sol_box(-7.2, y, -25.7, 7.2, -0.1, -25.4)
	k.parapet("cal", "ja.w", PackedVector3Array([Vector3(-7.2, -0.02, -25.55), Vector3(7.2, -0.02, -25.55)]), 0.98, {"gold": "gilt", "bay": 1.8})
	for s: float in [-1.0, 1.0]:
		Sets.flight(z, Vector3(7.2 * s, -0.02, -23.45), v2(s, 0), 3.8, 3.68, 8.4, {"key": "cal", "nose": "blk"})      # (it runs into the house's foot, which leans out to it)
		# its outer side: a wall that goes down with it, a rail on that
		var p0 := Vector3(7.2 * s, -0.02, -25.45)
		var p1 := Vector3(15.6 * s, y, -25.45)
		k.quad("cal", Vector3(p0.x, y, -25.7), Vector3(p1.x, y, -25.7), Vector3(p1.x, y + 0.25, -25.7), Vector3(p0.x, 0.12, -25.7), Vector3(0, 0, -1))
		k.quad("cal", Vector3(p0.x, y, -25.35), Vector3(p1.x, y, -25.35), Vector3(p1.x, y + 0.25, -25.35), Vector3(p0.x, 0.12, -25.35), Vector3(0, 0, 1))
		k.quad("blk", Vector3(p0.x, 0.12, -25.74), Vector3(p1.x, y + 0.25, -25.74), Vector3(p1.x, y + 0.25, -25.31), Vector3(p0.x, 0.12, -25.31), Vector3(0.4 * s, 0.9, 0).normalized())
		for j in 7:
			var q := p0.lerp(p1, j / 6.0)
			k.tube("gilt", PackedVector3Array([q + Vector3(0, 0.12, 0), q + Vector3(0, 1.0, 0)]), 0.02, 6)
		k.tube("gilt", PackedVector3Array([p0 + Vector3(0, 1.0, 0), p1 + Vector3(0, 1.0, 0)]), 0.032, 8, true)
		k.sol_hull(PackedVector3Array([p0 + Vector3(0, 1.0, -0.2), p0 + Vector3(0, 1.0, 0.1), p1 + Vector3(0, 1.0, -0.2), p1 + Vector3(0, 1.0, 0.1), Vector3(p0.x, y, -25.7), Vector3(p0.x, y, -25.35), Vector3(p1.x, y, -25.7), Vector3(p1.x, y, -25.35)]))
	# blind arches in black along all of it, shorter as the stairs go down
	var Lw := k.on_wall(v2(-15.6, -25.7), v2(15.6, -25.7), v2(0.0, -60.0), y)
	for j in range(-13, 14):
		var xc := 1.05 * j
		var far := absf(xc) + 0.36
		var rim := 3.68 if far <= 7.2 else 3.82 - 3.57 * (far - 7.2) / 8.4
		var top := 1.52 if j == 0 or absi(j) == 4 else rim - 0.42      # (under the mouths there is less room)
		if top < 0.98:
			continue
		var shape := Cd.moved(Cd.outline("persian", 0.72, top - 0.26, 8), v2(Lw * 0.5 + xc, 0.26))
		k.plate("gilt", Cd.moved(Cd.outline("persian", 0.80, top - 0.18, 8), v2(Lw * 0.5 + xc, 0.22)), 0.006)
		Parts.raised(k, "blk", shape, 0.0, 0.022)
	k.pop()
	# three mouths under the parapet: what the river of water in the corner has no more use for falls into the pool
	for x: float in [-4.2, 0.0, 4.2]:
		k.put(Parts.glyptodont(k, 0.9, "cal", "gilt", "gilt"), Transform3D(Basis(Vector3.UP, PI), Vector3(x, -1.75, -25.8)))
		k.bx("cal", x - 0.45, -1.93, -26.35, x + 0.45, -1.76, -25.7, 0.01, "s")
		k.tube("wa.foam", PackedVector3Array([Vector3(x, -1.62, -26.2), Vector3(x, -1.72, -26.5), Vector3(x, -2.4, -26.8), Vector3(x, y - 0.1, -26.95)]), [0.045, 0.05, 0.055, 0.09], 8)
	# to the rotunda, a broad low stair a litter can be carried up
	Sets.flight(z, Vector3(ROT.x, 0.0, -8.2), v2(0, -1), 3.4, 3.7, 12.0, {"key": "cal", "nose": "blk"})
	for s: float in [-1.0, 1.0]:
		var x := ROT.x + 1.85 * s
		k.quad("cal", Vector3(x + 0.15 * s, y, -8.0), Vector3(x + 0.15 * s, y, -20.4), Vector3(x + 0.15 * s, y + 0.35, -20.4), Vector3(x + 0.15 * s, 0.35, -8.0), Vector3(s, 0, 0))
		k.quad("cal", Vector3(x - 0.15 * s, y, -8.0), Vector3(x - 0.15 * s, y, -20.4), Vector3(x - 0.15 * s, y + 0.35, -20.4), Vector3(x - 0.15 * s, 0.35, -8.0), Vector3(-s, 0, 0))
		k.quad("blk", Vector3(x - 0.2, 0.35, -8.0), Vector3(x + 0.2, 0.35, -8.0), Vector3(x + 0.2, y + 0.35, -20.4), Vector3(x - 0.2, y + 0.35, -20.4), Vector3(0, 0.95, -0.3).normalized())
		k.quad("cal", Vector3(x - 0.15, y, -20.4), Vector3(x + 0.15, y, -20.4), Vector3(x + 0.15, y + 0.35, -20.4), Vector3(x - 0.15, y + 0.35, -20.4), Vector3(0, 0, -1))
		k.sol_hull(PackedVector3Array([Vector3(x - 0.15, y, -8.0), Vector3(x + 0.15, y, -8.0), Vector3(x - 0.15, y, -20.4), Vector3(x + 0.15, y, -20.4), Vector3(x - 0.15, 0.9, -8.0), Vector3(x + 0.15, 0.9, -8.0), Vector3(x - 0.15, y + 0.9, -20.4), Vector3(x + 0.15, y + 0.9, -20.4)]))
