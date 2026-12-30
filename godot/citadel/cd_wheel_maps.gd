extends RefCounted
## THE ROOM OF MAPS (second draft, 2026-12-29). It had been a saffron room with maps in it, and at noon it was black below the waist. Now its walls are the map: what one would see of the
## country from the highest roof, all the way round and true to the compass, if the house were not there (shaders/cd_round.gdshader draws it, line by line, from the heights of the scale
## model: tools/make_round.py). It is all true from one place only, the middle of the room at the height of the eyes, and there the table stands. Everything else keeps low: a pale floor
## with the four quarters laid into it in brass and the four between them in black, a stair of state in porphyry that climbs past the giant, and before the one place where people have
## worn the paint through with their fingers the painter's table, with the long drawing on it from which the wall is mended every spring.
## Axes: the Wheel House's own; the middle of the room is (15.25, -15.25), north is -z.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")
const WARM := Color(1.0, 0.77, 0.49)
const STONE := "porph"
const BOARDS := "wd.#27505a"
## what the wall is painted with, as it lies ground in its dishes (cd_round's own list, low ground to high, and the lake's two)
const PAINTS := ["pt.#53633c", "pt.#4f7860", "pt.#578e76", "pt.#ae8c56", "pt.#8f543b", "pt.#713434", "pt.#593047", "pt.#535385", "pt.#42739b", "pt.#22617a"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.saffron", {
		"floor": {"key": "trav.f", "border": [[0.32, "noir"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, STONE, 0.02], [0.2, 5.70, "round"], [5.70, 5.73, "gilt", 0.02], [5.73, 99.0, "ink.k"]],
		"frieze": {"ids": ["ancestral"], "y": 5.755, "h": 0.34, "key": "ink.k"},
		"wall": [], "corn": {"steps": [BOARDS, "lq.cr"], "n": 2, "dx": 0.13, "dy": 0.14, "gold": "gilt"},
		"ceil": {"k": "beams", "beam": BOARDS, "bracket": "lq.cr", "gap": 1.1, "board": "gceil", "wells": [Cd.rect2(20.25, -20.35, 22.0, -13.2)]}})
	_compass(k, r["c"], r["y"])
	_stair(z)
	# the wall of drawers, the table, and the river on the floor
	Sets.shelves(z, r, 2, -5.4, 5.4, 2.4, ["scrolls", "books", "scrolls"], {"d": 0.42, "n": 5, "wood": "wal"})
	Sets.carpet(z, r, "rg.river", 5.0, 7.2, 0.0, 0.0, 90.0, "rp.sf")
	Rooms.furnish(z, r, [["xanadu_court_map_table", 0.0, 0.0, 90.0], ["xanadu_court_astrolabe", 3.7, 3.9, 215.0], ["xanadu_court_rehal", -4.2, 3.6, 200.0], ["xanadu_common_scroll_rack", 5.55, -6.42, 0.0],
		["xanadu_common_stool", 1.25, 1.75, 0.0], ["xanadu_common_stool", -1.75, -0.25, 30.0], ["xanadu_book_lectern", -5.4, 1.1, 90.0],
		["xanadu_common_bench", 4.45, 0.9, 90.0], ["xanadu_common_stool", -5.75, -3.25, 12.0]])
	z.figure("res://data/citadel/props/cd_royal_astrolabe_orrery.glb", Rooms.p3(r, 3.1, 0.0, -2.2), 0.45, 1.85)
	k.sol_cyl(Rooms.p3(r, 3.1, 0.0, -2.2), 0.52, 1.85)
	_painter(z, r)
	# (the walls are seen by one hoop of flames over the middle of the room, as far from one of them as from the next)
	Sets.hung(z, r, "hoop", 0.0, 0.0, 6.3, 2.2, 5.2, 15.0, {"r": 1.0, "n": 24, "shadow": true, "role": {}, "col": Color(1.0, 0.89, 0.73)})
	Sets.arm(z, r, 4, 0.0, 2.9, 0.5, 5.0, {"role": {}})
	z.omni(Vector3(18.6, 1.6, -12.4), WARM, 0.4, 5.0, {"gi": 1.0})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(-1.0, -1.0, 1.0)})
	# the vale on the table, its north to the north: a sheet that has been folded, in the colours of the walls, under four weights; and a pencil
	k.push(Transform3D(Basis(Vector3.UP, 0.022), Rooms.p3(r, 0.0, 0.9490, 0.10)))
	k.piece_of("pi.vale", Vector3(-0.90, 0.0, 0.6485), Vector3(0.90, 0.0, 0.6485), Vector3(0.90, 0.0, -0.6485), Vector3(-0.90, 0.0, -0.6485), Rect2(0, 0, 1, 1))
	for q: Vector2 in [v2(-0.83, -0.58), v2(0.84, -0.57), v2(0.83, 0.58), v2(-0.84, 0.57)]:
		k.lathe_at("bron", q, PackedVector2Array([v2(0.030, 0.0), v2(0.034, 0.006), v2(0.030, 0.016), v2(0.012, 0.022), v2(0.012, 0.030), v2(0.0, 0.034)]), 18)
	k.tube("wal.p", PackedVector3Array([Vector3(0.20, 0.0042, -0.44), Vector3(0.345, 0.0042, -0.385)]), 0.0038, 6, true)
	for s: float in [-1.0, 1.0]:      # a pair of dividers, standing on the lake
		k.tube("brass", PackedVector3Array([Vector3(-0.38, 0.105, -0.12), Vector3(-0.38 + s * 0.014, 0.070, -0.116), Vector3(-0.38 + s * 0.046, 0.001, -0.10 + 0.02 * s)]), [0.0048, 0.0038, 0.0011], 6)
	k.ball("brass", Vector3(-0.38, 0.107, -0.12), 0.0076, 8)
	k.pop()
	# at its head whatever is not being looked at, rolled; at its foot what one writes with, and two of the books the figures stand in
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 0.0, 0.0, 0.0)))
	for q: Array in [[0.02, 0.0, -0.80, 0.03, 1.12, 0.026, 2], [-0.10, 0.0, -0.872, -0.02, 0.96, 0.033, 3], [0.10, 0.0, -0.962, 0.05, 1.24, 0.024, 1], [-0.04, 0.0, -1.045, 0.0, 0.88, 0.036, 3], [0.03, 0.052, -0.836, 0.06, 1.02, 0.022, 4], [-0.06, 0.060, -1.000, -0.05, 0.92, 0.026, 2],
			[0.22, 0.0, -1.240, 0.36, 0.74, 0.030, 3]]:
		Joiner.roll(k, Vector3(q[0], 0.946 + float(q[1]), q[2]), q[3], q[4], q[5], int(q[6]), "wo.#" + ["5a2420", "1f3a52", "6a4a1e"][int(float(q[4]) * 100.0) % 3])
	Joiner.tome(k, Vector3(-0.66, 0.946, 1.16), 0.12, 0.34, 0.25, 0.052, "le.#3a2a1c")
	Joiner.tome(k, Vector3(-0.64, 0.998, 1.15), -0.16, 0.28, 0.21, 0.040, "le.#54301f")
	Joiner.board(k, "horn.w", -0.30, 0.9455, 0.93, 0.42, 0.9500, 0.972, 0.001)
	Joiner.pens(k, Vector3(0.74, 0.945, 1.13), "gz.#1f4a52", 5)
	Joiner.ink(k, Vector3(0.60, 0.945, 1.22))
	Joiner.leaf(k, Vector3(0.16, 0.9455, 1.17), 0.10, 0.24, 0.32, 13)
	k.pop()
	z.thing({"id": "wheel.maps", "p": Rooms.p3(r, 0.0, 0.97, 0.30), "kind": "read", "reach": 2.6})
	z.thing({"id": "wheel.rehal", "p": Rooms.p3(r, -4.2, 0.7, 3.6), "kind": "read"})
	# and what there is to see on the walls: the whole of it, where one comes in; the sun's way, where it begins; and the worn place
	z.thing({"id": "wheel.round", "p": Rooms.p3(r, -6.6, 1.55, 3.1), "kind": "look", "reach": 3.0})
	z.thing({"id": "wheel.suns", "p": Rooms.p3(r, 6.62, 2.45, -1.54), "kind": "look", "reach": 3.4})
	z.thing({"id": "wheel.hand", "p": Rooms.p3(r, -6.66, 1.47, -5.15), "kind": "look", "reach": 2.6})
	z.thing({"id": "wheel.bench", "p": Rooms.p3(r, 4.45, 0.45, 0.9), "kind": "sit", "reach": 2.2})


## the floor has the compass in it, from the carpet to the walls: the quarters in brass between black edges, the four between them in black; at the end of the northern one the noon, in gold
static func _compass(k: Cd, c: Vector2, y: float) -> void:
	const H := 0.70710678
	for q: Array in [[v2(0, -1), 2.62, 6.38, true], [v2(1, 0), 3.72, 6.38, true], [v2(0, 1), 2.62, 6.30, true], [v2(-1, 0), 3.72, 6.38, true],
			[v2(H, -H), 3.71, 9.02, false], [v2(H, H), 3.71, 9.02, false], [v2(-H, H), 3.71, 7.70, false], [v2(-H, -H), 3.71, 9.02, false]]:
		var d: Vector2 = q[0]
		var s := v2(-d.y, d.x)
		for w: Array in ([["noir", 0.055, 0.0015], ["brass", 0.030, 0.0030]] if q[3] else [["noir", 0.022, 0.0015]]):
			var a: Vector2 = c + d * float(q[1])
			var b: Vector2 = c + d * float(q[2])
			var t: Vector2 = s * float(w[1])
			k.flat(w[0], PackedVector2Array([a - t, b - t, b + t, a + t]), y + float(w[2]), true)
	k.flat("noir", Cd.ring(40, 0.150, c + v2(0, -4.30)), y + 0.0040, true)
	k.flat("goldm", Cd.ring(40, 0.118, c + v2(0, -4.30)), y + 0.0052, true)


## the stair of state: along the north wall, a landing in the corner under the giant, along the east wall and out through the ceiling
static func _stair(z: Node3D) -> void:
	var k: Cd = z.k
	var o := {"key": STONE, "nose": "gilt", "open": true, "soffit": BOARDS, "line": "gilt", "rail": "gilt", "sides": [-1.0]}
	Sets.flight(z, Vector3(20.3, 3.7, -21.12), v2(-1, 0), 1.7, 3.7, 7.04, o)
	k.sb(STONE, 20.3, 3.42, -21.97, 21.97, 3.7, -20.3, 0.0)
	k.flat(BOARDS, Cd.rect2(20.36, -21.97, 21.97, -20.36), 3.417, false)
	Sets.flight(z, Vector3(21.12, 7.4, -13.26), v2(0, -1), 1.7, 3.7, 7.04, o)
	k.put(k.column("flute", 3.42, 0.13, {"key": STONE, "gold": "gilt", "name": "st_state"}), Transform3D(Basis.IDENTITY, Vector3(20.38, 0, -20.38)))


# ------------------------------------------------------------------ the painter's table
static func _painter(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	# its right end to the north and its far side to the wall: so that whoever stands before it has the drawing under their eyes and what became of it straight behind
	Joiner.stand(k, _trestle(k), [[-1.58, 0.0, -0.34, 1.58, 0.80, 0.34]], Rooms.p3(r, -4.62, 0.0, -4.05), PI * 0.5, 1.0)
	Sets.stand(z, r, -4.62, -2.12, 1.52, 0.42, 4.5, {"role": {}, "key": "bron.d"})
	Sets.stand(z, r, -4.62, -6.02, 1.52, 0.42, 4.5, {"role": {}, "key": "bron.d"})
	# a cloth on the floor under the place where the work is done
	k.put(Parts.rug(k, "bu.#7d705a", 1.25, 1.90, "", ""), Transform3D(Basis(Vector3.UP, 0.04), Rooms.p3(r, -5.98, 0.0, -5.05)))
	z.thing({"id": "wheel.cartoon", "p": Rooms.p3(r, -4.40, 0.80, -3.55), "kind": "look", "reach": 2.6})


static func _leg(p: Cd, key: String, a: Vector3, b: Vector3, w: float) -> void:
	var d := b - a
	var l := d.length()
	d /= l
	var up := Vector3.BACK.cross(d).normalized()
	p.push(Transform3D(Basis(d, up, d.cross(up)), a))
	Joiner.board(p, key, 0.0, -w, -w * 0.8, l, w, w * 0.8, 0.005)
	p.pop()


## two planks on trestles; along the front the drawing, still rolled at its right end, along the back what one paints with. x along it, its front to +z
static func _trestle(k: Cd) -> String:
	const NM := "mp_trestle"
	if k.has_part(NM):
		return NM
	var p := k.piece(NM, 60.0)
	const WOOD := "elm.g"
	for sx: float in [-1.12, 1.12]:
		Joiner.board(p, WOOD, sx - 0.032, 0.655, -0.31, sx + 0.032, 0.724, 0.31, 0.005)
		for sz: float in [-1.0, 1.0]:
			for s: float in [-1.0, 1.0]:
				_leg(p, WOOD, Vector3(sx + s * 0.020, 0.672, sz * 0.225), Vector3(sx + s * 0.185, 0.0, sz * 0.275), 0.021)
			Joiner.board(p, WOOD, sx - 0.115, 0.205, sz * 0.262 - 0.011, sx + 0.115, 0.240, sz * 0.262 + 0.011, 0.003)
	Joiner.board(p, WOOD, -1.58, 0.724, -0.340, 1.56, 0.760, -0.004, 0.006)
	Joiner.board(p, WOOD, -1.55, 0.724, 0.004, 1.58, 0.760, 0.340, 0.006)
	# the drawing
	const Y := 0.7625
	p.piece_of("pi.cartoon", Vector3(-1.47, Y, 0.315), Vector3(1.40, Y, 0.315), Vector3(1.40, Y, -0.165), Vector3(-1.47, Y, -0.165), Rect2(0.0, 0.0, 0.941, 1.0))
	Joiner.scroll(p, Vector3(1.430, Y + 0.034, -0.165), Vector3(1.430, Y + 0.034, 0.315), 0.034, 3, 18)
	p.tube("wal.p", PackedVector3Array([Vector3(1.430, Y + 0.034, -0.200), Vector3(1.430, Y + 0.034, 0.350)]), 0.009, 10, true)
	p.tube("wal.p", PackedVector3Array([Vector3(-1.478, Y + 0.010, -0.200), Vector3(-1.478, Y + 0.010, 0.350)]), 0.010, 10, true)
	for q: Array in [[-1.36, 0.272, 0.032], [-0.32, 0.285, 0.028], [0.86, 0.278, 0.034], [-0.86, -0.135, 0.027], [1.29, -0.128, 0.030]]:      # (pebbles out of the lake hold it down)
		p.ball("cu.#5b5852", Vector3(float(q[0]), Y + float(q[2]) * 0.40, float(q[1])), q[2], 14, 0.46)
	# the paints in their dishes, in the order of the hills
	for j in PAINTS.size():
		var at := Vector3(-1.40 + 0.118 * j, 0.760, -0.262 + 0.012 * sin(j * 2.3))
		Parts.turn(p, "gz.#a99f88", [[0.024, 0.0], [0.026, 0.004], [0.040, 0.012], [0.0445, 0.021], [0.0415, 0.021], [0.034, 0.013]], 20, at)
		p.flat(PAINTS[j], Cd.ring(18, 0.0365, v2(at.x, at.z)), at.y + 0.0150)
		if j % 3 == 1:      # (and somebody has laid the brush across it)
			_brush(p, at + Vector3(-0.055, 0.025, 0.030), at + Vector3(0.115, 0.024, -0.045), 0.0035, PAINTS[j])
	# the slab, and blue on it, being ground
	Joiner.board(p, STONE, -0.14, 0.760, -0.330, 0.16, 0.784, -0.190, 0.003)
	p.flat("pt.#42739b", PackedVector2Array([v2(-0.10, -0.285), v2(-0.04, -0.312), v2(0.05, -0.300), v2(0.10, -0.268), v2(0.07, -0.232), v2(-0.01, -0.222), v2(-0.07, -0.240)]), 0.7850)
	Parts.turn(p, STONE, [[0.026, 0.0], [0.030, 0.004], [0.030, 0.030], [0.020, 0.052], [0.024, 0.072], [0.016, 0.082], [0.0, 0.084]], 18, Vector3(0.045, 0.786, -0.262))
	Joiner.pens(p, Vector3(0.28, 0.760, -0.262), "gz.#5d4a37", 6)
	Joiner.pot(p, Vector3(0.40, 0.760, -0.258), 0.040, 0.062, "gz.#7d745f")
	# a rule, the cord that is snapped for the squares, and the compass the giant was drawn with
	Joiner.board(p, "maho", 0.52, 0.760, -0.322, 1.42, 0.766, -0.288, 0.001)
	for j in 9:
		p.bx("brass", 0.57 + 0.10 * j, 0.7655, -0.322, 0.573 + 0.10 * j, 0.7664, -0.305, 0.0, "b")
	Parts.turn(p, "wal.p", [[0.034, 0.0], [0.034, 0.006], [0.012, 0.008], [0.012, 0.044], [0.034, 0.046], [0.034, 0.052], [0.0, 0.053]], 16, Vector3(0.62, 0.760, -0.232))
	Parts.turn(p, "wo.#6d2a24", [[0.012, 0.008], [0.027, 0.012], [0.029, 0.026], [0.027, 0.040], [0.012, 0.044]], 16, Vector3(0.62, 0.760, -0.232))
	p.tube("wo.#6d2a24", PackedVector3Array([Vector3(0.648, 0.775, -0.232), Vector3(0.70, 0.7625, -0.205), Vector3(0.80, 0.7625, -0.212), Vector3(0.89, 0.7625, -0.190), Vector3(0.97, 0.7625, -0.214)]), 0.0014, 5, true)
	var hinge := Vector3(0.545, Y + 0.205, -0.060)
	for q: Array in [[Vector3(0.500, Y, -0.110), 0.0022], [Vector3(0.690, Y, 0.090), 0.0026]]:
		var foot: Vector3 = q[0]
		p.tube("brass", PackedVector3Array([hinge, hinge.lerp(foot, 0.30), hinge.lerp(foot, 0.82), foot]), [0.0052, 0.0050, 0.0036, 0.0010], 8, true)
	p.ball("brass", hinge, 0.0095, 12, 1.0)
	p.tube("brass", PackedVector3Array([hinge, hinge + Vector3(0.0, 0.030, 0.0)]), [0.0040, 0.0032], 8, true)
	# below: earlier drawings on end in a basket, and the lime, under a wet cloth
	Parts.turn(p, "wick", [[0.135, 0.0], [0.150, 0.02], [0.165, 0.14], [0.172, 0.30], [0.178, 0.33], [0.166, 0.33], [0.160, 0.30], [0.150, 0.12]], 22, Vector3(-0.52, 0.0, -0.03))
	for j in 6:
		var a := j * 1.13 + 0.4
		var foot := Vector3(-0.52 + cos(a) * 0.072, 0.03, -0.03 + sin(a) * 0.072)
		var top := Vector3(-0.52 + cos(a) * (0.10 + 0.02 * (j % 3)), 0.53 + 0.045 * (j % 4), -0.03 + sin(a) * (0.10 + 0.02 * (j % 2)))
		p.tube(["pp.#a19376", "pp.#beaf8e", "pp.#80735e"][j % 3], PackedVector3Array([foot, top]), 0.021 + 0.004 * (j % 3), 12, true)
	Joiner.pot(p, Vector3(0.34, 0.0, 0.02), 0.150, 0.290, "gz.#574d40")
	return NM


## a brush from the end of its handle to its point, wet with what it was last in
static func _brush(p: Cd, a: Vector3, b: Vector3, t: float, paint: String) -> void:
	p.tube("bamb", PackedVector3Array([a, a.lerp(b, 0.80)]), t, 7, true)
	p.tube("hair.br", PackedVector3Array([a.lerp(b, 0.79), a.lerp(b, 0.86), a.lerp(b, 0.93)]), [t * 0.95, t * 1.35, t * 1.05], 8)
	p.tube(paint, PackedVector3Array([a.lerp(b, 0.92), a.lerp(b, 0.96), b]), [t * 1.12, t * 0.75, t * 0.12], 8, true)
