extends RefCounted
## THE SULTAN'S ROOMS (2026-12-24): over the Wheel House, about the light that comes down to its pool. One is carried up, and carried down. The ring about the
## well is a day long: its eight bays go from the dawn (east) through noon (north) to midnight (south), in the plasters a sky has on the hills behind the town. Off it the antechamber, the room of the
## pair of dice, the wardrobe, and the state bedchamber, where a barge lies under a dome pierced for stars and nobody has slept for eleven years. Behind a painted
## panel, on no plan: a cot, a bowl, a window. Axes: the zone's own (0, 11.9, 193): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
# the ring's bays by the polygon's sides: east, south-east, south, south-west, west, north-west, north, north-east
const HOURS := ["#86625a", "#333c4c", "#171b2b", "#3f2f40", "#7c4128", "#a0794a", "#c0ae88", "#a8957c"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_ring(z)
	_ante(z)
	_stair(z)
	_hoist(z)
	_dice(z)
	_robes(z)
	_bed(z)
	_bath(z)
	_plain(z)
	_linen(z)
	z.bounce(Vector3(0.0, 2.9, 0.0), Vector3(45.0, 7.4, 45.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(0.0, 0.05, -15.0), 180.0])


# ------------------------------------------------------------------ the ring: a day long
static func _ring(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "sultan.ring")
	var poly: PackedVector2Array = r["poly"]
	var hole := PackedVector2Array([v2(9.5, -3.935), v2(9.5, 3.935), v2(3.935, 9.5), v2(-3.935, 9.5), v2(-9.5, 3.935), v2(-9.5, -3.935), v2(-3.935, -9.5), v2(3.935, -9.5)])
	var h := 5.0
	for j in 8:
		var hue: String = HOURS[j]
		var a := poly[j]
		var b := poly[(j + 1) % 8]
		var c := hole[(j + 1) % 8]
		var d := hole[j]
		var m := (a + b) * 0.5
		var st := {"bands": [[0.0, 0.22, "basp"], [0.22, 1.02, "gn." + hue], [1.02, 1.06, "gilt.2"], [1.06, 99.0, "ta." + hue]], "wall_h": h,
			"door": {"h": {"orders": [[0.05, -0.05, "gilt.2"], [0.20, 0.05, "gn." + hue], [0.03, 0.05, "gilt.2"]], "rev": "ta." + hue}}}
		var w := Rooms.walls(z, r, st, {"only": [j]})
		# the wall round the well: the hub's windows seen from behind
		var op := {"s": c.distance_to(d) * 0.5, "y": 1.1, "w": 4.2, "h": 3.6, "head": "persian", "deep": 0.78, "open": true, "orders": [[0.04, -0.04, "gilt.2"], [0.14, 0.04, "gn." + hue]], "rev": "ta." + hue}
		var out := (c + d) * 0.5 * 1.15
		k.wall2(d, c, out, 0.0, h, [op], [[0.0, 0.22, "basp"], [0.22, 1.02, "gn." + hue], [1.02, 1.06, "gilt.2"], [1.06, h, "ta." + hue]], {"t": 0.5, "solid": false, "foot": 0.0})
		k.push(Cd.wall_frame(d, c, out, 0.0))
		k.walls_solid(c.distance_to(d), 0.0, h, [op], 0.6)
		k.pop()
		# floor and ceiling of the bay
		k.flat("trav.f", PackedVector2Array([a, b, c, d]), 0.0)
		k.flat("rp.#3d1513", PackedVector2Array([a * 0.955, b * 0.955, c * 1.055, d * 1.055]), 0.012)
		for q: Array in [[0.955, 0.937, "rp.#170b0c"], [0.935, 0.932, "rp.#9a7b45"], [1.055 * 9.5 / 12.0 + 0.0145, 1.055 * 9.5 / 12.0, "rp.#170b0c"], [1.055 * 9.5 / 12.0 + 0.0190, 1.055 * 9.5 / 12.0 + 0.0162, "rp.#9a7b45"]]:
			k.flat(str(q[2]), PackedVector2Array([a * float(q[0]), b * float(q[0]), b * float(q[1]), a * float(q[1])]), 0.0155)
		k.flat("nstar" if j in [1, 2, 3] else "ta." + hue, PackedVector2Array([a, b, c, d]), h, false)
		k.sol_floor(PackedVector2Array([a, b, c, d]), 0.0, 0.5)
		# what is in that sky
		var mid := (a + b + c + d) * 0.25
		k.push(Transform3D(Basis(Vector3.UP, -atan2(m.y, m.x) - PI * 0.5), Vector3(mid.x, h, mid.y)))
		_sky_sign(k, j)
		k.pop()
		# a lamp on the well's side, hidden from the hub by the pier
		var side := (b - a).normalized()
		for s: float in [-1.0, 1.0]:
			if (j + int(s > 0.0)) % 2 == 0:
				var p := (c + d) * 0.5 * 1.012 + side * s * 3.1
				k.put(Parts.arm_lamp(k, "g.oil"), Transform3D(Basis(Vector3.UP, PI * 0.5 - atan2(m.y, m.x)), Vector3(p.x, 2.1, p.y)))
				z.omni(Vector3(p.x, 2.35, p.y) + Vector3(m.x, 0, m.y).normalized() * 0.35, WARM, 0.75, 6.0, {"gi": 1.2, "fog": 0.4, "role": "eve", "by": 0.7})
		z.area(Vector3((c.x + d.x) * 0.5, 3.0, (c.y + d.y) * 0.5) * Vector3(0.97, 1, 0.97), Vector3(m.x, 0, m.y), 3.6, 3.2, DAY, 0.45, 7.0, {"role": "day", "gi": 1.4, "fog": 0.2, "spec": 0.3})
		var pic: Array = [[], ["pi.dawn", 2.4, 1.6], [], ["pi.deep", 2.4, 1.6], [], ["tp.dome2", 3.0, 2.0], [], ["tp.rills", 3.0, 2.0]][j]
		if not pic.is_empty():      # the four slanting bays: a picture, a seat under it
			k.push(w[j]["fr"])
			var L: float = w[j]["L"]
			var key: String = z.mats.call("pic", pic[0], pic[1], pic[2])
			if str(pic[0]).begins_with("tp"):
				k.put(Parts.hanging(k, key, pic[1], pic[2]), Transform3D(Basis.IDENTITY, Vector3(L * 0.5, 1.75, 0.0)))
			else:
				var l := Cd.moved(Cd.rect2(-float(pic[1]) * 0.5, 0.0, float(pic[1]) * 0.5, float(pic[2])), v2(L * 0.5, 1.75))
				k.plate(key, l, 0.05, {"pic": true})
				k.mould("wal", l, Cd.prof_rope(0.14, 0.12), true)
			Parts.banquette(k, L * 0.5 - 1.6, L * 0.5 + 1.6, {"d": 0.7, "h": 0.42, "base": "wal", "bed": "vt." + hue, "cushions": ["da." + hue, "vt." + str(HOURS[(j + 1) % 8]), "da.#8a6a3c"]})
			k.pop()
	# at the corners, slim shafts of gilt
	for j in 8:
		var p := poly[j] * 0.978
		k.put(k.column("flute", h, 0.10, {"key": "wal", "gold": "gilt.2", "base": "basp", "name": "ring"}), Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.y)))
	Rooms.shade_top(z, poly, h + 0.5)
	for a: float in [0.0, 0.25, 0.5, 0.75]:
		var c := Vector3(cos(a * TAU) * 10.8, 2.6, sin(a * TAU) * 10.8)
		z.probe(c, Vector3(5.0 if absf(c.x) > 1.0 else 24.0, 5.4, 24.0 if absf(c.x) > 1.0 else 5.0), {"box": true, "interior": true})
	z.thing({"id": "sultan.ring", "p": Vector3(0, 1.4, -9.7), "kind": "look", "reach": 3.0})


## what is painted on a bay's ceiling: the sun low, high and low again; the giant at midnight; the wheel of the Station between
static func _sky_sign(k: Cd, j: int) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (+z of what follows looks down)
	match j:
		0, 4, 6:      # the sun
			var r := 0.62 if j == 6 else 0.46
			k.lathe_z("goldm", Vector3(0, 0, 0.02), r, 0.03, 48)
			for q in 144:      # (rays as thin as straws, no two beside each other of one length)
				var a := TAU * q / 144.0
				var L := r * (1.22 + 0.30 * absf(sin(q * 1.7)) + 0.18 * absf(sin(q * 0.61)))
				var d := v2(cos(a), sin(a))
				var n := v2(-d.y, d.x) * r * 0.010
				var p0 := d * r * 1.05
				k.face("gilt.2", PackedVector3Array([Vector3(p0.x + n.x, p0.y + n.y, 0.012), Vector3(d.x * L, d.y * L, 0.012), Vector3(p0.x - n.x, p0.y - n.y, 0.012)]), Vector3(0, 0, 1))
		2:      # the giant, half in its own shadow
			k.lathe_z("silv", Vector3(0, 0, 0.02), 0.95, 0.05, 48)
			k.lathe_z("lq.nv", Vector3(0.26, 0.10, 0.05), 0.86, 0.03, 48)
		1, 3:
			k.lathe_z("silv", Vector3(-1.4, 0.2, 0.02), 0.20, 0.04, 24)
		_:
			k.put(k.wheel_part("gilt", 8, 0.06), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3(0, 0, 0.03)))
	k.pop()


# ------------------------------------------------------------------ the antechamber: gilded leather, the litter, the order of the day
static func _ante(z: Node3D) -> void:
	var k: Cd = z.k
	var glass := func(x: float, art: String) -> Dictionary:
		return {"x": x, "y": 1.25, "w": 1.5, "h": 2.7, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "gn.oc"], [0.04, 0.04, "gilt"]], "rev": "ta.oc", "fill": art, "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.2, 9.0, 0.6]}
	var r := Rooms.dress(z, "sultan.ante", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.95, "maho"], [0.95, 1.02, "gilt"], [1.02, 4.2, "da.oc"], [4.2, 4.26, "gilt"], [4.26, 4.92, "ink.k"], [4.92, 99.0, "ta.ma"]],
		"frieze": {"ids": ["paradise"], "y": 4.29, "h": 0.60, "key": "ink.k"},
		"door": {"h": {"orders": [[0.07, -0.05, "gilt"], [0.20, 0.05, "gn.ma"], [0.05, 0.05, "gilt"]], "rev": "ta.ma"}},
		"wall": [], "corn": {"honey": ["lq.cr", "gilt"], "edge": "gilt", "tiers": 2, "wide": 0.36, "hi": 0.24, "out": 0.17},
		"ceil": {"k": "coffer", "keys": ["muraD", "gilt", "lq.cr", "gilt"], "cell": 1.5, "deep": 0.30}},
		{"win": {0: [glass.call(-8.4, "gl.flame"), glass.call(-4.2, "gl.cool"), glass.call(0.0, "gl.river"), glass.call(4.2, "gl.warm"), glass.call(8.4, "gl.tree")]}})
	# the eight standards of the Order, that go before him
	for j in 8:
		var x := -10.4 + 2.05 * j + (4.4 if j > 3 else 0.0)
		k.put(Regalia.standard(k, ["go", "sf", "gr", "tq", "bl", "vi", "wh", "cr"][j], 3.4), Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -13.55)))
	k.put(Regalia.litter(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-5.1, 0.0, -18.6)))
	k.sol_box(-6.5, 0.0, -19.5, -3.7, 1.9, -17.7)
	Sets.seat(z, r, 0, 1.6, 11.2, {"base": "maho", "bed": "vt.ma", "cushions": ["da.oc", "vt.cr", "br.gold", "sk.or"], "roll": "br.gold", "d": 0.85})
	Sets.carpet(z, r, "rg.andes", 2.2, 3.3, 5.6, 0.2, 90.0, "rp.ma")
	Sets.tray(z, r, 5.6, 0.2, ["fruit", "nuts"], {"r": 0.42, "h": 0.42, "ewer": true, "cups": 4})
	Sets.round_seats(z, r, 5.6, 0.2, 1.1, 4, ["vt.ma", "da.oc", "vt.cr"], 0.4, 0.62)
	Rooms.furnish(z, r, [["xanadu_book_lectern", 1.3, 1.6, 200.0], ["xanadu_common_water_clock", -10.8, -3.6, 40.0], ["xanadu_common_robe_rack", 10.9, -3.4, -90.0]])
	k.put(Regalia.peacock(k), Transform3D(Basis(Vector3.UP, -0.7), Vector3(2.9, 0.0, -15.4)))
	for q: Array in [[-6.0, 0.0], [0.0, 0.0], [6.0, 0.0]]:
		Sets.hung(z, r, "wheel", q[0], q[1], 5.2, 1.5, 1.2, 7.5, {"r": 0.7, "n": 12, "shadow": q[0] == 0.0, "role": {"role": "eve", "by": 0.7}})
	for x: float in [-6.4, 6.4]:
		z.probe(Rooms.p3(r, x, 2.8, 0), Vector3(12.8, 5.8, 9.2), {"box": true, "interior": true, "off": Vector3(0, -0.8, 0)})
	z.thing({"id": "sultan.day", "p": Rooms.p3(r, 1.3, 1.1, 1.6), "kind": "read"})
	z.thing({"id": "sultan.litter", "p": Vector3(-5.1, 1.0, -18.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "sultan.peacock", "p": Vector3(2.9, 0.9, -15.4), "kind": "look"})


# ------------------------------------------------------------------ the stair of state's head
static func _stair(z: Node3D) -> void:
	var k: Cd = z.k
	var well := Cd.rect2(20.25, -20.35, 22.0, -13.2)
	var r := Rooms.dress(z, "sultan.stair", {
		"floor": {"key": "plank", "border": [[0.30, "maho"], [0.04, "brass"]], "wells": [well]},
		"bands": [[0.0, 0.2, "maho"], [0.2, 2.4, "cedar"], [2.4, 2.5, "gilt"], [2.5, 99.0, "ta.sf"]],
		"wall": [{"what": "hang", "key": "tp.ice", "w": 2.7, "h": 1.8, "y": 2.65, "gap": 0.6}],
		"corn": {"steps": ["lq.or", "lq.cr"], "n": 3, "dx": 0.12, "dy": 0.12, "gold": "gilt"},
		"ceil": {"k": "beams", "beam": "lq.or", "bracket": "lq.cr", "gap": 1.1, "board": "gceil"}},
		{"win": {0: [{"x": -1.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "ta.sf", "fill": "gl.warm", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}],
			1: [{"x": -3.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "ta.sf", "fill": "gl.flame", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]},
				{"x": 0.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "ta.sf", "fill": "gl.tree", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}]}, "bare": [0, 1]})
	k.parapet("maho", "ja.g", PackedVector3Array([Vector3(21.95, 0.0, -20.42), Vector3(20.18, 0.0, -20.42), Vector3(20.18, 0.0, -13.25)]), 1.0, {"gold": "gilt", "solid": true})
	k.bx("mb.go", 20.2, -0.95, -20.40, 20.26, 0.0, -13.2, 0.0, "tb")
	k.bx("mb.go", 20.2, -0.95, -20.40, 22.0, 0.0, -20.34, 0.0, "tb")
	k.bx("mb.go", 20.2, -0.95, -13.21, 22.0, 0.0, -13.15, 0.0, "tb")
	Rooms.furnish(z, r, [["xanadu_common_bench", -3.5, 1.4, 90.0], ["xanadu_court_armillary", -2.8, -4.6, 0.0], ["xanadu_common_scroll_rack", -0.6, 6.0, 180.0], ["xanadu_court_reliquary_wall", 2.9, 6.0, 180.0]])
	Sets.carpet(z, r, "rg.river", 3.2, 4.8, -0.9, 1.2, 0.0, "rp.or")
	for q: Array in [["parrotia", -3.5, 5.3], ["lantern", -3.5, -2.4]]:
		Sets.pot(z, r, q[0], q[1], q[2], 0.7, "gz.sf", "gilt", 0.16)
	Sets.hung(z, r, "glass", -1.4, 0.4, 5.3, 1.7, 1.2, 8.0, {"shadow": true, "role": {"role": "eve", "by": 0.6}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(-1.0, -0.8, 0)})


# ------------------------------------------------------------------ the litter hoist, and the winders' own stair
static func _hoist(z: Node3D) -> void:
	var k: Cd = z.k
	var well := Cd.rect2(-19.6, -17.8, -16.4, -14.2)
	var eye := Cd.ring(20, Plan.WINDERS_R + 0.04, Plan.WINDERS)
	var r := Rooms.dress(z, "sultan.hoist", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]], "wells": [well, eye]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 2.6, "da.cr"], [2.6, 2.7, "gilt"], [2.7, 99.0, "ta.ma"]],
		"wall": [], "corn": {"mould": "gilt", "h": 0.26, "d": 0.18},
		"ceil": {"k": "beams", "beam": "lq.cr", "bracket": "lq.go", "gap": 1.1, "board": "gceil"}},
		{"win": {3: [{"x": -2.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.cr"]], "rev": "ta.ma", "fill": "gl.flame", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]},
			{"x": 2.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.cr"]], "rev": "ta.ma", "fill": "gl.warm", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}]}})
	var c := v2(-18.0, -16.0)
	for q: Array in [["n", c.x - 1.62, -17.86, c.x + 1.62, -17.78], ["s", c.x - 1.62, -14.22, c.x + 1.62, -14.14], ["w", -19.66, -17.86, -19.58, -14.14], ["e", -16.42, -17.86, -16.34, -14.14]]:
		k.bx("blk", q[1], -0.95, q[2], q[3], 0.004, q[4], 0.0, "b")
	# the headgear: two great wheels on a frame of red timber, the four chains over them to the well in the corner
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.bx("lq.cr", c.x + s * 1.85 - 0.11, 0.0, c.y + t * 1.35 - 0.11, c.x + s * 1.85 + 0.11, 4.4, c.y + t * 1.35 + 0.11, 0.015)
			k.sol_box(c.x + s * 1.85 - 0.11, 0.0, c.y + t * 1.35 - 0.11, c.x + s * 1.85 + 0.11, 4.4, c.y + t * 1.35 + 0.11)
		k.bx("lq.cr", c.x + s * 1.85 - 0.13, 4.2, c.y - 1.75, c.x + s * 1.85 + 0.13, 4.5, c.y + 1.75, 0.015)
	for t: float in [-1.0, 1.0]:
		k.bx("lq.cr", c.x - 2.05, 4.02, c.y + t * 1.35 - 0.10, c.x + 2.05, 4.2, c.y + t * 1.35 + 0.10, 0.012)
	var top := Cd.new()
	top.tube("iron", PackedVector3Array([Vector3(-1.9, 0, 0), Vector3(1.9, 0, 0)]), 0.06, 12, true)
	for x: float in [-1.42, 1.42]:
		top.put(top.wheel_part("gilt", 8, 0.12), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.62, 0.62, 1.0)), Vector3(x, 0, 0)))
	var wheels: Node3D = z.mover("HoistWheels", top, Transform3D(Basis.IDENTITY, Vector3(c.x, 4.72, c.y)))
	# the platform hangs in them wherever it is (it is the Wheel House's: cd_z_wheel.gd _crimson): a metre of each, drawn out to the length it has now
	var chain: Array = []
	for t: float in [-1.0, 1.0]:
		var q := Cd.new()
		for x: float in [-1.42, 1.42]:
			q.tube("gilt", PackedVector3Array([Vector3(x, 0, 0), Vector3(x, 1, 0)]), 0.020, 8)
		chain.append([z.mover("HoistChain" + ("N" if t < 0.0 else "S"), q), t])
	var was := [-1.0]
	z.tick(func(_dt: float) -> void:
		var h: float = (z.host.call("hoist") as Vector3).x if z.host != null and z.host.has_method("hoist") else 1.0
		if h == float(was[0]):
			return
		was[0] = h
		var y := 7.4 * (h - 1.0)
		wheels.basis = Basis(Vector3.RIGHT, y / 0.62)
		for e: Array in chain:
			var t: float = e[1]
			(e[0] as Node3D).transform = Transform3D(Basis(Vector3.RIGHT, Vector3(0, 4.66 - y, -1.0 * t), Vector3.BACK), Vector3(c.x, y, c.y + 1.62 * t)))
	# a rail on three sides; on the fourth, toward the antechamber's door, the gate
	k.parapet("lq.cr", "ja.g", PackedVector3Array([Vector3(-16.38, 0, -14.18), Vector3(-19.62, 0, -14.18), Vector3(-19.62, 0, -17.82), Vector3(-16.38, 0, -17.82)]), 1.05, {"gold": "gilt"})
	Sets.hoist_gate(z, "HoistGateA", -16.16, -17.22, -14.78, 0.0, 1)
	# the winders' stair: from the winch room under the Wheel House, up inside the fat red column of the Room of Robes
	var o := Plan.WINDERS
	const R := Plan.WINDERS_R + 0.04
	var n := 80
	k.helix("oak", o, 0.09, Plan.WINDERS_R, -14.4, PI * 0.5, TAU / 16.0, 14.4 / n, n, {"thick": 0.05})
	k.helix_head("oak", o, 0.09, R + 0.01, 0.0, PI * 0.5, 1.24)
	k.tube("iron", PackedVector3Array([Vector3(o.x, -14.4, o.y), Vector3(o.x, 0.95, o.y)]), 0.085, 14, true)
	for j in 20:      # (its well: a drum, seen from inside, open at the foot toward the winch)
		var a0 := TAU * j / 20.0
		var a1 := TAU * (j + 1) / 20.0
		var p0 := o + v2(cos(a0), sin(a0)) * R
		var p1 := o + v2(cos(a1), sin(a1)) * R
		var foot := -14.4
		var open := j >= 2 and j <= 7      # (south, where the first step is)
		k.quad("pt.oc", Vector3(p0.x, -12.2 if open else foot, p0.y), Vector3(p1.x, -12.2 if open else foot, p1.y), Vector3(p1.x, 0.0, p1.y), Vector3(p0.x, 0.0, p0.y), Vector3(o.x - (p0.x + p1.x) * 0.5, 0, o.y - (p0.y + p1.y) * 0.5).normalized())
		k.push(Transform3D(Basis(Vector3.UP, -(a0 + a1) * 0.5), Vector3(o.x, 0, o.y)))
		k.sol_box(R, -12.2 if open else foot, -0.17, R + 0.12, 0.0, 0.17)
		k.pop()
	for j in 5:
		z.omni(Vector3(o.x + 0.45 * cos(j * 2.4), -12.2 + 2.7 * j, o.y + 0.45 * sin(j * 2.4)), WARM, 0.25, 3.0, {"nogi": true, "fog": 0.0})
	var rail := PackedVector3Array()
	for j in range(4, 21):
		var a := PI * 0.5 + TAU * j / 20.0
		rail.append(Vector3(o.x + cos(a) * (R + 0.06), 0.0, o.y + sin(a) * (R + 0.06)))
	k.parapet("maho", "ja.r", rail, 1.0, {"gold": "brass", "solid": true})
	Rooms.furnish(z, r, [["xanadu_common_bench", 3.96, 2.5, -90.0], ["xanadu_common_stool", -3.4, 4.9, 0.0], ["xanadu_common_tool_rack", -4.1, 4.0, 90.0]])
	Sets.hung(z, r, "glass", 2.0, -2.6, 5.2, 1.6, 1.0, 7.0, {"role": {"role": "eve", "by": 0.6}})
	Sets.hung(z, r, "glass", -1.6, 3.8, 5.2, 1.6, 0.9, 7.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(2.4, -0.8, 0)})
	z.thing({"id": "sultan.hoist", "p": Vector3(-16.2, 1.1, -16.0), "kind": "use", "reach": 2.2})


# ------------------------------------------------------------------ the pair of dice: milk white and ink black, longer than it is
static func _dice(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "sultan.dice")
	var glass := func(x: float) -> Dictionary:
		return {"x": x, "y": 1.1, "w": 1.7, "h": 3.0, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.14, 0.05, "lq.bk"], [0.04, 0.04, "silv"]], "rev": "ta.wh", "fill": "gl.frost", "fill_d": 0.36, "lamp": [DAY, 1.1, 9.0, 0.5]}
	Rooms.walls(z, r, {"bands": [[0.0, 0.25, "blk"], [0.25, 1.0, "lq.wh"], [1.0, 1.06, "silv"], [1.06, 4.5, "ta.wh"], [4.5, 4.56, "silv"], [4.56, 5.1, "ink.w"], [5.1, 99.0, "ta.wh"]], "frieze": {"ids": ["paradise"], "y": 4.60, "h": 0.46, "key": "ink.w"},
		"door": {"h": {"orders": [[0.07, -0.05, "silv"], [0.20, 0.05, "lq.bk"], [0.05, 0.05, "silv"]], "rev": "lq.wh"}, "s": {"orders": [[0.10, -0.02, "lq.wh"]], "rev": "pt.wh"}},
		"wall": [{"what": "niche", "w": 0.62, "h": 1.3, "y": 1.5, "head": "persian", "gap": 0.7, "orders": [[0.05, -0.03, "silv"]], "niche": {"back": "lq.bk", "hood": ["ta.wh", "lq.bk"], "edge": "silv", "deep": 0.3, "tiers": 3, "cells": 4, "floor": "blk"}}]},
		{"win": {1: [glass.call(-5.2), glass.call(0.0), glass.call(5.2)]}, "keep": {3: [[-4.6, 4.4, 0.0, 4.0], [4.6, 4.4, 0.0, 4.0]]}})
	# a chequer drawn as if the room were twice as long: its lines run together and its rows close up toward the south. Whoever sits at that end looks a giant,
	# and it is the Sultan's end
	var zv := 24.0
	var q0 := 1.0 - 1.257 / (zv + 8.0)
	var rows := ceili(log((zv - 8.0) / (zv + 8.0)) / log(q0))
	var box := Cd.rect2(13.2, -8.0, 22.0, 8.0)
	for i in rows:
		var d0 := (zv + 8.0) * pow(q0, i)
		var d1 := maxf(zv - 8.0, d0 * q0)
		for j in range(-8, 8):
			var u0 := 1.257 / (zv + 8.0) * (j + 0.5)
			var u1 := 1.257 / (zv + 8.0) * (j + 1.5)
			var quad := PackedVector2Array([v2(17.6 + u0 * d0, zv - d0), v2(17.6 + u1 * d0, zv - d0), v2(17.6 + u1 * d1, zv - d1), v2(17.6 + u0 * d1, zv - d1)])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(quad, box):
				k.flat("cal" if posmod(i + j, 2) == 0 else "blk", part, 0.0)
	k.sol_floor(r["poly"], 0.0)
	Rooms.ceiling(z, r, r["poly"], 5.6, {"k": "mirror", "key": "mi", "cell": 1.1})
	# the two dice, and the table between them
	k.put(Craft.die(k, 0.92), Transform3D(Basis(Vector3.UP, 0.35), Rooms.p3(r, -1.9, 0.0, 0.4)))
	k.put(Craft.die(k, 0.92), Transform3D(Basis(Vector3.UP, -0.55), Rooms.p3(r, 1.9, 0.0, 1.0)))
	for q: Array in [[-1.9, 0.4], [1.9, 1.0]]:
		k.sol_box(17.6 + float(q[0]) - 0.46, 0.0, float(q[1]) - 0.46, 17.6 + float(q[0]) + 0.46, 0.92, float(q[1]) + 0.46)
		z.omni(Rooms.p3(r, q[0], 1.25, q[1]), Color(1.0, 0.80, 0.55), 1.0, 7.0, {"gi": 1.4, "fog": 0.8, "spec": 0.4})
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 0, 0, 0.7)))
	k.lathe("lq.bk", PackedVector2Array([v2(0.0, 0.0), v2(0.42, 0.0), v2(0.40, 0.05), v2(0.12, 0.12), v2(0.09, 0.40), v2(0.30, 0.60), v2(0.78, 0.66), v2(0.80, 0.72), v2(0.74, 0.735)]), 36)
	k.lathe("vt.gr", PackedVector2Array([v2(0.74, 0.735), v2(0.0, 0.73)]), 36)
	k.lathe("silv", PackedVector2Array([v2(0.80, 0.675), v2(0.815, 0.695), v2(0.80, 0.715)]), 36)
	for q: Array in [[0.10, 0.06, 0.5], [-0.07, -0.12, 1.2]]:
		k.put(Craft.die(k, 0.035, "alab"), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.732, q[1])))
	k.put(Parts.ewer(k, 0.34, "gz.wh"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(-0.45, 0.735, -0.25)))
	for q: Array in [[0.42, -0.30], [-0.30, 0.44], [0.50, 0.18]]:
		k.put(Parts.cup(k, "gz.wh", 0.09), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.735, q[1])))
	k.sol_cyl(Vector3.ZERO, 0.8, 0.75)
	k.pop()
	Sets.round_seats(z, r, 0.0, 0.7, 1.35, 6, ["vt.bk", "sk.wh"], 0.5, 0.62)
	# what is owed: a wall of knotted cords, either side of the door
	for q: Array in [[-4.6, 1], [4.6, 2]]:
		Sets.on(z, r, 3, func(_L: float) -> void:
			k.put(Craft.quipu(k, 4.0, 1.9, q[1]), Transform3D(Basis.IDENTITY, Vector3(q[0], 3.75, 0.02)))
			k.tube("silv", PackedVector3Array([Vector3(float(q[0]) - 2.05, 3.79, 0.03), Vector3(float(q[0]) + 2.05, 3.79, 0.03)]), 0.014, 8, true))
	Rooms.furnish(z, r, [["xanadu_court_milk_altar", 0.0, -7.4, 0.0], ["xanadu_court_nard_table", -2.4, 5.0, 20.0], ["xanadu_court_nard_table", 2.3, 5.4, -30.0], ["xanadu_common_hour_drum", -3.4, -6.9, 0.0]], {"cr": "bk", "tq": "wh"})
	Sets.seat(z, r, 2, -4.2, -0.8, {"base": "lq.bk", "bed": "vt.wh", "cushions": ["vt.bk", "sk.wh", "vt.bk"], "roll": "sk.bk", "d": 0.8})
	Sets.hung(z, r, "star", 0.0, -4.4, 5.5, 1.7, 0.7, 6.0, {"glow": "g.white", "key": "silv", "r": 0.26, "col": Color(1.0, 0.93, 0.82)})
	Sets.hung(z, r, "star", 0.0, 4.9, 5.5, 1.7, 0.7, 6.0, {"glow": "g.white", "key": "silv", "r": 0.26, "col": Color(1.0, 0.93, 0.82)})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 16.2), {"box": true, "interior": true, "off": Vector3(0, -0.6, -2.0)})
	z.thing({"id": "sultan.dice", "p": Rooms.p3(r, 0.0, 0.8, 0.7), "kind": "use"})
	z.thing({"id": "sultan.quipu", "p": Vector3(13.3, 1.9, 4.6), "kind": "read"})


# ------------------------------------------------------------------ the wardrobe
static func _robes(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.robes", {
		"floor": {"key": "plank", "border": [[0.28, "maho"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, "maho"], [0.2, 3.1, "cedar"], [3.1, 3.2, "gilt"], [3.2, 99.0, "ta.cm"]],
		"wall": [], "corn": {"mould": "gilt", "h": 0.24, "d": 0.16},
		"ceil": {"k": "beams", "beam": "maho", "bracket": "gilt.2", "gap": 1.1, "board": "plank"}},
		{"win": {3: [{"x": -5.6, "y": 3.35, "w": 2.0, "h": 1.4, "head": "horse", "orders": [[0.05, -0.03, "gilt"]], "rev": "ta.cm", "fill": "gl.frost", "fill_d": 0.3, "lamp": [DAY, 1.4, 9.0, 0.5]}, {"x": 0.0, "y": 3.35, "w": 2.0, "h": 1.4, "head": "horse", "orders": [[0.05, -0.03, "gilt"]], "rev": "ta.cm", "fill": "gl.frost", "fill_d": 0.3, "lamp": [DAY, 1.4, 9.0, 0.5]},
			{"x": 5.6, "y": 3.35, "w": 2.0, "h": 1.4, "head": "horse", "orders": [[0.05, -0.03, "gilt"]], "rev": "ta.cm", "fill": "gl.frost", "fill_d": 0.3, "lamp": [DAY, 1.4, 9.0, 0.5]}]}})
	# robes for every day of the year but one, in the order of the wheel
	for j in 4:
		Sets.on(z, r, 3, func(L: float) -> void:
			var x := -L * 0.5 + 0.7 + (L - 1.4) * (j + 0.5) / 4
			_press(k, x, 3.4)
			k.put(Craft.robes(k, 3.1, 16, j * 4), Transform3D(Basis.IDENTITY, Vector3(x, 1.86, 0.36))))
	for s: float in [-1.0, 1.0]:
		Sets.on(z, r, 1, func(L: float) -> void:
			var x := s * (L * 0.5 - 3.1)
			_press(k, x, 4.4)
			k.put(Craft.robes(k, 4.1, 21, 5 if s > 0.0 else 11, -1), Transform3D(Basis.IDENTITY, Vector3(x, 1.86, 0.36))))
	# turbans on their shelves, over the long mirror at the south end
	Sets.on(z, r, 2, func(L: float) -> void:
		var l := Cd.moved(Cd.outline("persian", 2.3, 2.75, 8), v2(-1.7, 0.30))
		k.plate("mi", l, 0.03)
		k.mould("gilt", l, Cd.prof_rope(0.13, 0.10), true)
		for row in 5:
			k.bx("maho", 0.1, 0.42 + 0.46 * row, 0.0, L * 0.5 - 0.3, 0.46 + 0.46 * row, 0.34, 0.006, "n")
			for q in 9:
				var x := 0.38 + (L * 0.5 - 0.9) * q / 8.0
				k.put(Craft.turban(k, "sk." + Craft.DYES[(q + row * 3) % 14], ["gz.tq", "opal", "gz.cr", "gz.em"][(q + row) % 4]), Transform3D(Basis(Vector3.UP, 0.2 * sin(q * 3.1 + row)), Vector3(x, 0.46 + 0.46 * row, 0.18)))
		k.sol_box(0.1, 0.0, 0.0, L * 0.5 - 0.3, 2.4, 0.36))
	k.put(Craft.form(k, "br.gold"), Transform3D(Basis(Vector3.UP, 0.5), Rooms.p3(r, 0.6, 0.0, 3.1)))
	k.sol_cyl(Rooms.p3(r, 0.6, 0.0, 3.1), 0.62, 1.9)
	Sets.boots(k, "cr")
	for j in 14:
		k.put(Sets.boots(k, Craft.DYES[j]), Transform3D(Basis.IDENTITY, Rooms.p3(r, -2.9 + 0.42 * j, 0.0, -7.55)))
	Sets.carpet(z, r, "rg.eye", 3.0, 4.5, 0.0, 0.0, 0.0, "rp.cr")
	Rooms.furnish(z, r, [["xanadu_common_stool", -0.8, 4.2, 0.0], ["xanadu_court_dowry_chest", 0.0, -1.4, 90.0], ["xanadu_court_dowry_chest", 0.0, -3.2, 90.0], ["xanadu_common_workbench", 2.7, 5.6, 200.0]], {"tq": "ma"})
	for x: float in [-4.6, 0.6, 5.0]:
		Sets.hung(z, r, "glass", 0.0, x, 5.2, 1.7, 1.2, 7.0, {"role": {"role": "eve", "by": 0.7}, "shadow": x == 0.6})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 16.2), {"box": true, "interior": true, "off": Vector3(0, -0.6, 0)})
	z.thing({"id": "sultan.form", "p": Rooms.p3(r, 0.6, 1.2, 3.1), "kind": "look"})
	z.thing({"id": "sultan.turbans", "p": Rooms.p3(r, -2.2, 1.4, 7.5), "kind": "look"})


## an open press w wide on a wall, in that wall's frame: a back, sides, a head with a gilt line, a plinth with drawers
static func _press(k: Cd, x: float, w: float) -> void:
	k.bx("maho", x - w * 0.5, 0.0, 0.0, x + w * 0.5, 0.34, 0.66, 0.01, "nb")
	k.bx("maho", x - w * 0.5, 2.16, 0.0, x + w * 0.5, 2.36, 0.70, 0.01, "n")
	k.bx("gilt", x - w * 0.5 - 0.004, 2.22, 0.0, x + w * 0.5 + 0.004, 2.25, 0.706, 0.0, "nb")
	for s: float in [-1.0, 1.0]:
		k.bx("maho", x + s * w * 0.5 - 0.03, 0.34, 0.0, x + s * w * 0.5 + 0.03, 2.16, 0.64, 0.004, "ntb")
	var n := maxi(2, roundi(w / 0.85))
	for j in n:
		var a := x - w * 0.5 + w * j / n
		k.bx("cedar", a + 0.04, 0.05, 0.655, a + w / n - 0.04, 0.30, 0.672, 0.004, "n")
		k.lathe_z("gilt", Vector3(a + w / n * 0.5, 0.175, 0.68), 0.02, 0.02, 10)
	k.sol_box(x - w * 0.5, 0.0, 0.0, x + w * 0.5, 2.3, 0.66)


# ------------------------------------------------------------------ the state bedchamber
static func _bed(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.bed", {
		"floor": {"key": "blk", "border": [[0.35, "laz"], [0.04, "silv"]]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 1.3, "laz"], [1.3, 1.36, "silv"], [1.36, 4.9, "da.nv"], [4.9, 4.96, "silv"], [4.96, 5.7, "ink.b"], [5.7, 99.0, "ta.#12162a"]],
		"frieze": {"ids": ["paradise"], "y": 5.0, "h": 0.66, "key": "ink.b", "gold": "silv"},
		"door": {"h": {"orders": [[0.07, -0.05, "silv"], [0.20, 0.05, "gn.nv"], [0.05, 0.05, "silv"]], "rev": "ta.bl"}},
		"at": {"sultan.plain": {"orders": [], "rev": "pt.wh", "head": "flat"}},
		"wall": [{"what": "niche", "w": 0.8, "h": 1.7, "y": 1.6, "head": "cusp", "gap": 1.3, "orders": [[0.05, -0.03, "silv"]], "niche": {"back": "nstar", "deep": 0.3, "floor": "blk"}}],
		"corn": {"mould": "silv", "h": 0.24, "d": 0.16},
		"ceil": {"k": "dome", "r": 3.9, "soffit": "ta.nv", "ring": ["ta.nv", "ta.bl"], "edge": "silv", "tiers": 2, "hi": 0.26, "out": 0.18, "keys": ["vt.nv"], "gores": 24, "h": 3.4, "rib": "silv", "rw": 0.02, "eye": "silv", "eye_r": 0.22}},
		{"win": {2: [{"x": -8.6, "y": 1.2, "w": 1.6, "h": 2.9, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.14, 0.05, "gn.nv"]], "rev": "ta.bl", "fill": "gl.cool", "fill_d": 0.36, "pic": true, "lamp": [Color(0.80, 0.90, 1.0), 0.8, 9.0, 0.6]}, {"x": 8.6, "y": 1.2, "w": 1.6, "h": 2.9, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.14, 0.05, "gn.nv"]], "rev": "ta.bl", "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [Color(0.80, 0.90, 1.0), 0.8, 9.0, 0.6]}]}})
	Sets.fill(z, r, ["lamp", "bloom:night", "books", "bird"], {"jar": "gz.nv", "trim": "silv", "s": 0.6})
	# the floor: water, drawn in two stones, parting round the hull
	_wake(k, Rooms.p3(r, 0, 0, 0))
	_mist(k, Rooms.p3(r, 0.2, 0.0, 0.2))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Rooms.p3(r, 0.2, 0.0, 0.2)))
	k.put(Craft.barge(k, true), Transform3D.IDENTITY)
	z.bed(Vector3(0, 0.90, -0.15), Vector3.BACK, {"state": true})
	k.put(Parts.glass_lamp(k, 0.10, 0.62, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(0, 2.50, 3.38)))
	k.sol_hull(PackedVector3Array([Vector3(-1.6, 0, -1.4), Vector3(1.6, 0, -1.4), Vector3(-1.6, 0, 1.4), Vector3(1.6, 0, 1.4), Vector3(0, 0, -2.9), Vector3(0, 0, 2.9), Vector3(-1.6, 1.0, -1.4), Vector3(1.6, 1.0, -1.4), Vector3(-1.6, 1.0, 1.4), Vector3(1.6, 1.0, 1.4), Vector3(0, 1.0, -2.9), Vector3(0, 1.0, 2.9)]))
	var at: Vector3 = (k.xf as Transform3D) * Vector3(0, 2.30, 3.38)
	k.pop()
	z.omni(at, WARM, 1.7, 9.0, {"shadow": true, "gi": 1.4, "fog": 0.9, "name": "Prow"})
	# the dome's stars: bits of glass let into it, one for each he had learnt the name of as a boy
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var c := Rooms.p3(r, 0, 6.4 + 0.52, 0)
	var star := _star(k)
	for j in 210:
		var a := rng.randf() * TAU
		var t := acos(rng.randf_range(0.10, 0.985))
		var prof := v2(sin(t) * 3.9, cos(t) * 3.4)
		var n := Vector3(-cos(a) * sin(t) / 3.9, -cos(t) / 3.4, -sin(a) * sin(t) / 3.9).normalized()
		var p := c + Vector3(cos(a) * prof.x, prof.y, sin(a) * prof.x) * 0.982
		var size: float = [0.05, 0.05, 0.075, 0.11][rng.randi() % 4]
		k.put(star, Transform3D(Basis.looking_at(-n, Vector3(0, 0, 1)) * Basis.from_scale(Vector3.ONE * size), p))
	z.area(c + Vector3(0, 1.4, 0), Vector3(0, -1, 0), 5.0, 5.0, Color(0.62, 0.76, 1.0), 0.8, 11.0, {"role": "day", "gi": 1.2, "fog": 0.8, "spec": 0.10})
	z.omni(c + Vector3(0, 0.2, 0), Color(0.40, 0.55, 1.0), 0.35, 6.0, {"gi": 0.8, "spec": 0.0, "fog": 0.0, "nogi": true})
	Rooms.furnish(z, r, [["xanadu_court_lulling_dais", 7.6, 1.6, -70.0], ["xanadu_common_stool", -5.0, 2.6, 0.0], ["xanadu_court_rehal", -5.6, -2.0, 60.0], ["xanadu_court_incense_burner", 4.4, 3.1, 0.0], ["xanadu_court_dowry_chest", -9.8, 2.8, 90.0], ["xanadu_court_birdcage", 4.7, -3.4, 0.0]], {"cr": "nv", "tq": "bl"})
	k.put(Parts.stand_lamp(k, 1.9, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Rooms.p3(r, -8.8, 0.0, -3.0)))
	Sets.stand(z, r, 10.6, -2.8, 1.5, 0.6, 6.0, {"role": {"role": "eve", "by": 0.4}})
	z.omni(Rooms.p3(r, -8.8, 2.4, -2.6), WARM, 0.8, 6.0, {"role": "eve", "by": 0.5, "gi": 1.2})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(24.2, 6.6, 9.2), {"box": true, "interior": true, "off": Vector3(0, -1.4, -3.4)})
	z.thing({"id": "sultan.bed", "p": Rooms.p3(r, 0.2, 1.1, -1.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "sultan.stars", "p": Rooms.p3(r, 0, 3.2, -3.6), "kind": "look", "reach": 3.0})


## a star of glass 2 across, eight points, facing +z
static func _star(k: Cd) -> String:
	if k.has_part("glass_star"):
		return "glass_star"
	var p := k.piece("glass_star")
	p.plate("gl.star", Cd.moved(Cd.outline("star", 2.0, 2.0, 8), v2(0, -1.0)), 0.0)
	return "glass_star"


## lines of white stone let into the black, a finger wide, parting round a hull that lies along x and closing again behind it: the floor is the water. Each is
## a little further from the last; where they come to the walls they go under them
static func _wake(k: Cd, c: Vector3) -> void:
	var room := Rect2(-11.55, 13.42, 23.1, 8.16)
	var g := 0.30
	for j in 40:
		var out := PackedVector3Array()
		var ins := PackedVector3Array()
		var n := 160
		for q in n + 1:
			var a := TAU * q / n
			var wob := 0.045 * sin(a * 7.0 + j * 0.55) * minf(1.0, g * 0.5) + 0.09 * sin(a * 3.0 - j * 0.21) * minf(1.0, g * 0.25)
			var e := pow(pow(absf(cos(a)), 2.3) + pow(absf(sin(a)), 2.3), -1.0 / 2.3)
			var p := v2(c.x + cos(a) * (2.9 + g * 1.10 + wob) * e, c.z + sin(a) * (1.40 + g + wob) * e)
			var way := v2(cos(a) * 1.45, sin(a) * 2.9).normalized() * 0.0125
			if room.has_point(p):
				out.append(Vector3(p.x + way.x, 0.0035, p.y + way.y))
				ins.append(Vector3(p.x - way.x, 0.0035, p.y - way.y))
			if (not room.has_point(p) or q == n) and out.size() > 0:
				if out.size() > 1:
					k.rule("cal", out, ins, 1.0)
				out = PackedVector3Array()
				ins = PackedVector3Array()
		g += 0.125 + 0.0042 * j


## what hangs over it: a hoop of silver on a cord from the dome's eye, and from the hoop, past a second one, muslin the colour of smoke down to the floor. It is
## drawn back on the two long sides
static func _mist(k: Cd, c: Vector3) -> void:
	var y1 := 8.3
	var y2 := 3.35
	k.tube("silv", PackedVector3Array([c + Vector3(0, y1, 0), c + Vector3(0, 10.2, 0)]), 0.010, 6)
	var hoop := func(rx: float, rz: float, y: float, r: float) -> void:
		var q := PackedVector3Array()
		for j in 65:
			var a := TAU * j / 64.0
			q.append(c + Vector3(cos(a) * rx, y, sin(a) * rz))
		k.tube("silv", q, r, 7)
	hoop.call(0.30, 0.30, y1, 0.016)
	hoop.call(3.30, 1.86, y2, 0.013)
	for j in 4:      # (the second is carried by four cords)
		var a := TAU * (j + 0.5) / 4.0
		k.tube("silv", PackedVector3Array([c + Vector3(cos(a) * 0.30, y1, sin(a) * 0.30), c + Vector3(cos(a) * 3.30, y2, sin(a) * 1.86)]), 0.004, 5)
	for s: float in [-1.0, 1.0]:      # two falls, one round the prow, one round the stern
		var mid := 0.0 if s > 0.0 else PI
		Parts.cloth(k, "gauz.sm", 9.0, 9.2, 120, 26, func(u: float, v: float) -> Vector3:
			var w := u * 2.0 - 1.0
			var low := smoothstep(0.50, 0.60, v)
			var open := lerpf(1.52, 1.52 - 0.72 * sin(PI * clampf((v - 0.52) / 0.62, 0.0, 1.0)), low)      # (how far round it reaches: drawn in where it is tied)
			var a := mid + w * open
			var fold := sin(w * 58.0 + 2.0 * sin(w * 9.0)) * lerpf(0.012, 0.050, low) + 0.05 * low * sin(w * 13.0)
			if v < 0.54:      # from the one hoop to the other, hanging through a little
				var t := v / 0.54
				var sag := 0.55 * sin(PI * t) * (0.6 + 0.4 * t)
				return c + Vector3(cos(a) * (lerpf(0.30, 3.32, t) + fold), lerpf(y1, y2, t) - sag, sin(a) * (lerpf(0.30, 1.88, t) + fold))
			var t := (v - 0.54) / 0.46
			return c + Vector3(cos(a) * (3.32 + fold * (0.4 + t)), lerpf(y2, 0.015, t), sin(a) * (1.88 + fold * (0.4 + t))), true, true)
		for e: float in [-1.0, 1.0]:      # where it is tied, a cord with a tassel
			var a := mid + e * (1.52 - 0.72)
			var p := c + Vector3(cos(a) * 3.34, 1.42, sin(a) * 1.90)
			k.tube("silv", PackedVector3Array([p + Vector3(0, 0.02, 0.10), p + Vector3(0, -0.03, 0), p + Vector3(0, 0.02, -0.10)]), 0.012, 6)
			Parts.tassel(k, "vt.nv", p + Vector3(0, -0.02, 0), 1.1)


# ------------------------------------------------------------------ the bath
static func _bath(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.bath", {
		"floor": {"key": "serp", "border": [[0.30, "basp"], [0.03, "brass"]]},
		"bands": [[0.0, 0.2, "basp"], [0.2, 2.35, "zel.t"], [2.35, 2.39, "gilt.2"], [2.39, 99.0, "ta.#1f3b3a"]],
		"door": {"h": {"orders": [[0.05, -0.05, "gilt.2"], [0.20, 0.05, "serp"], [0.03, 0.05, "gilt.2"]], "rev": "ta.#1f3b3a"}},
		"wall": [], "corn": {"honey": ["ta.#2b5250", "ta.#1f3b3a"], "edge": "gilt.2", "tiers": 2, "wide": 0.36, "hi": 0.26, "out": 0.18},
		"ceil": {"k": "dome", "r": 3.1, "soffit": "ta.#1f3b3a", "ring": ["ta.#2b5250", "ta.#1f3b3a"], "edge": "gilt.2", "tiers": 2, "hi": 0.28, "out": 0.2, "keys": ["tl.#1c5554"], "gores": 24, "lobe": 0.03, "h": 2.4, "rib": "gilt.2", "rw": 0.025, "eye": "gilt.2", "eye_r": 0.25}},
		{"win": {3: [{"x": 0.0, "y": 1.3, "w": 2.6, "h": 3.0, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "serp"]], "rev": "serp", "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.6, 10.0, 0.8]}], 2: [{"x": 0.0, "y": 1.3, "w": 2.0, "h": 3.0, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "serp"]], "rev": "serp", "fill": "gl.cool", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.3, 9.0, 0.8]}]}})
	# a pool in a dais of nephrite, wide enough to turn him in; three steps up, and a chair on a crane
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -0.9, 0, 0.6)))
	var out := Cd.ring(8, 2.95, Vector2.ZERO, PI / 8)
	for q: Array in [[2.95, 0.0, 0.17], [2.70, 0.17, 0.34], [2.45, 0.34, 0.51]]:
		var a := Cd.ring(8, q[0], Vector2.ZERO, PI / 8)
		k.prism("serp", a, q[1], q[2], {"top": false})
		k.band("serp", a, Cd.ring(8, float(q[0]) - 0.27, Vector2.ZERO, PI / 8), q[2])
	var rim := Cd.ring(8, 1.95, Vector2.ZERO, PI / 8)
	k.band("serp", Cd.ring(8, 2.2, Vector2.ZERO, PI / 8), rim, 0.51)
	k.band("gilt.2", Cd.ring(8, 2.03, Vector2.ZERO, PI / 8), Cd.ring(8, 1.97, Vector2.ZERO, PI / 8), 0.514)
	for j in 8:
		var a := rim[j]
		var b := rim[(j + 1) % 8]
		k.quad("mbro", Vector3(a.x, -0.40, a.y), Vector3(b.x, -0.40, b.y), Vector3(b.x, 0.51, b.y), Vector3(a.x, 0.51, a.y), Vector3(-(a.x + b.x), 0, -(a.y + b.y)).normalized())
		k.sol_hull(PackedVector3Array([Vector3(a.x, -0.4, a.y), Vector3(b.x, -0.4, b.y), Vector3(a.x, 0.51, a.y), Vector3(b.x, 0.51, b.y), Vector3(out[j].x, 0.0, out[j].y), Vector3(out[(j + 1) % 8].x, 0.0, out[(j + 1) % 8].y)]))
	k.flat("mbro", rim, -0.40)
	k.flat("wa.pool", rim, 0.40)
	k.pop()
	Rooms.furnish(z, r, [["xanadu_court_hoist", 1.9, 0.6, -90.0], ["xanadu_court_towel_rack", 4.15, -4.2, -90.0], ["xanadu_court_kurna", -3.4, -6.1, 0.0], ["xanadu_court_kurna", -1.6, -6.1, 0.0], ["xanadu_bath_celadon_basin", 1.2, -6.0, 0.0], ["xanadu_bath_lacquer_privy", 3.6, 5.7, 180.0], ["xanadu_bath_rosewood_bench", 0.8, -4.0, 0.0], ["xanadu_common_screen", 2.6, 4.4, 90.0]], {"lacquer": "wal", "gold": "gilt.2", "stone": "serp"})
	for q: Array in [["treelily", 3.4, 3.0], ["blood", -3.7, 5.6], ["eve", -3.8, -3.6]]:
		Sets.pot(z, r, q[0], q[1], q[2], 0.6, "gz.nv", "gilt.2", 0.9)
	Sets.hung(z, r, "star", -0.9, 0.6, 7.9, 3.6, 1.1, 8.0, {"r": 0.34, "role": {"role": "eve", "by": 0.5}})
	Sets.arm(z, r, 1, -3.9, 2.2, 0.5, 5.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(2.0, -0.8, -3.0)})
	z.thing({"id": "sultan.bath", "p": Rooms.p3(r, 1.9, 1.4, 0.6), "kind": "look"})


# ------------------------------------------------------------------ the plain room
## whitewash, a cot, a bowl, a window on the kitchen garden. On no plan
static func _plain(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.plain", {
		"floor": {"key": "plank"}, "bands": [[0.0, 99.0, "pt.wh"]], "wall": [], "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.0, "w": 0.14, "h": 0.16, "board": "plank"},
		"door": {"h": {"orders": [], "rev": "pt.wh", "head": "flat"}, "s": {"orders": [], "rev": "pt.wh", "head": "flat"}}},
		{"win": {2: [{"x": 0.3, "y": 0.95, "w": 1.1, "h": 1.35, "head": "flat", "orders": [], "deep": 0.6, "rev": "pt.wh", "open": true, "lamp": [DAY, 1.5, 7.0, 0.8]}]}})
	var c := Rooms.p3(r, 0.3, 0, 3.3)
	for s: float in [-1.0, 1.0]:      # a casement of plain deal, open
		k.push(Transform3D(Basis(Vector3.UP, s * 1.9), Vector3(c.x + s * 0.55, 0.95, c.z + 0.32)))
		k.bx("beam", minf(0.0, -s * 0.52), 0.0, -0.02, maxf(0.0, -s * 0.52), 1.35, 0.02, 0.004)
		k.pop()
	# the cot, slept in
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 1.75, 0, 0.9)))
	for q: Array in [[-0.42, -0.98], [0.42, -0.98], [-0.42, 0.98], [0.42, 0.98]]:
		k.bx("beam", q[0] - 0.035, 0.0, q[1] - 0.035, q[0] + 0.035, 0.46, q[1] + 0.035, 0.004)
	for s: float in [-0.42, 0.42]:
		k.bx("beam", s - 0.03, 0.32, -0.98, s + 0.03, 0.40, 0.98, 0.004)
	k.put(Parts.cushion(k, "mu.wh", 0.80, 1.92, 0.15, "mu.wh"), Transform3D(Basis.IDENTITY, Vector3(0, 0.34, 0)))
	k.put(Parts.cushion(k, "mu.cm", 0.50, 0.32, 0.12, "mu.cm"), Transform3D(Basis(Vector3.UP, 0.10), Vector3(0.02, 0.47, 0.70)))
	z.bed(Vector3(0, 0.50, -0.06), Vector3.FORWARD)
	Parts.cloth(k, "mu.gy", 1.3, 1.3, 26, 18, func(u: float, v: float) -> Vector3:
		var s := (u - 0.5) * 1.42
		var over := maxf(0.0, absf(s) - 0.43)
		var x := signf(s) * (minf(absf(s), 0.43) + minf(over, 0.04) + 0.02 * sin(v * 17.0) * minf(1.0, over * 8.0))
		return Vector3(x, 0.552 - maxf(0.0, over - 0.03) + 0.018 * sin(u * 13.0 + v * 5.0) * sin(v * 11.0), 0.38 - v * 1.32 + 0.05 * sin(u * 5.0)), true, true)
	k.sol_box(-0.45, 0.0, -1.0, 0.45, 0.5, 1.0)
	k.pop()
	# a stool, a bowl with a little milk in it, a lamp, a peg with a grey coat, a pair of slippers side by side
	k.push(Transform3D(Basis(Vector3.UP, 0.3), Rooms.p3(r, 0.85, 0, 1.55)))
	k.bx("beam", -0.17, 0.38, -0.14, 0.17, 0.42, 0.14, 0.006)
	for q: Array in [[-0.13, -0.10], [0.13, -0.10], [-0.13, 0.10], [0.13, 0.10]]:
		k.tube("beam", PackedVector3Array([Vector3(float(q[0]) * 1.15, 0.0, float(q[1]) * 1.15), Vector3(q[0], 0.39, q[1])]), 0.016, 7)
	k.lathe("terr", PackedVector2Array([v2(0.0, 0.42), v2(0.045, 0.42), v2(0.085, 0.455), v2(0.092, 0.49), v2(0.086, 0.49), v2(0.070, 0.45), v2(0.0, 0.445)]), 20)
	k.lathe("food.white", PackedVector2Array([v2(0.074, 0.462), v2(0.0, 0.462)]), 20)
	k.pop()
	Sets.on(z, r, 3, func(_L: float) -> void:
		for x: float in [-1.9, -1.6]:
			k.tube("beam", PackedVector3Array([Vector3(x, 1.62, 0.0), Vector3(x, 1.66, 0.09)]), 0.011, 7, true)
		k.put(Craft.robe(k, "mu.gy", "mu.br", 1.30), Transform3D(Basis.IDENTITY, Vector3(-1.9, 1.62, 0.10)))
		k.bx("beam", 0.4, 1.30, 0.0, 1.3, 1.33, 0.18, 0.004, "n"))
	k.put(Sets.boots(k, "gy"), Transform3D(Basis(Vector3.UP, 0.1), Rooms.p3(r, 1.0, 0, 0.55)))
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -2.5, 1.33, -0.85)))
	k.put(Parts.cup(k, "terr", 0.07), Transform3D.IDENTITY)
	k.pop()
	z.omni(Rooms.p3(r, -2.2, 1.7, -0.8), WARM, 0.45, 5.0, {"role": "eve", "by": 0.0, "gi": 1.2})
	z.probe(Rooms.p3(r, 0, 1.5, 0), Vector3(5.4, 3.2, 6.8), {"box": true, "interior": true})
	z.thing({"id": "sultan.plain", "p": Rooms.p3(r, 1.6, 0.6, 0.6), "kind": "look"})


# ------------------------------------------------------------------ the linen press
static func _linen(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.linen", {
		"floor": {"key": "plank"}, "bands": [[0.0, 0.9, "pt.oc"], [0.9, 0.95, "beam"], [0.95, 99.0, "pt.wh"]], "wall": [], "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.2, "w": 0.16, "h": 0.18, "board": "plank"},
		"door": {"h": {"orders": [], "rev": "pt.wh", "head": "flat"}, "s": {"orders": [], "rev": "pt.wh", "head": "flat"}}},
		{"win": {1: [{"x": 0.0, "y": 1.2, "w": 0.8, "h": 1.2, "head": "flat", "orders": [], "deep": 0.6, "rev": "pt.wh", "fill": "gl.frost", "fill_d": 0.4, "lamp": [DAY, 1.2, 6.0, 0.5]}]}})
	# two presses with an arm's length between them, and a sheet hung there to air: behind it is the door to the plain room, which nobody mentions
	Sets.shelves(z, r, 2, 0.35, 1.09, 2.3, ["cloth"], {"n": 5, "d": 0.55, "wood": "plank"})
	Sets.shelves(z, r, 2, 2.11, 4.1, 2.3, ["cloth"], {"n": 5, "d": 0.55, "wood": "plank"})
	Sets.on(z, r, 2, func(_L: float) -> void: _sheet(z, 1.60))
	Rooms.furnish(z, r, [["xanadu_common_table", 1.6, 0.2, 0.0], ["xanadu_common_stool", 0.2, 0.6, 0.0], ["xanadu_common_creel", 3.6, 1.6, 0.0], ["xanadu_bath_copper_tub", -3.0, -1.6, 90.0]])
	Sets.arm(z, r, 3, 0.0, 1.9, 0.6, 5.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 1.5, 0), Vector3(9.0, 3.2, 5.2), {"box": true, "interior": true})


## the sheet between the two presses, at s along the wall it hangs before: drawn, or pushed to one side
static func _sheet(z: Node3D, s: float) -> void:
	var on: Transform3D = (z.k as Cd).xf * Transform3D(Basis.IDENTITY, Vector3(s, 0.02, 0.49))
	var both: Array[Node3D] = []
	for open: bool in [false, true]:
		var m := Cd.new()
		m.put(Parts.curtain(m, "tow.3", 1.02, 2.12, open), Transform3D.IDENTITY)
		var node: Node3D = z.mover("Sheet%d" % int(open), m, on)
		node.visible = not open
		both.append(node)
	z.use(on * Vector3(0.0, 1.2, 0.1), "Draw it aside", func() -> bool:
		both[0].visible = not both[0].visible
		both[1].visible = not both[0].visible
		z.host.call("sound", "cloth", z.transform * (on * Vector3(0.0, 1.2, 0.0)), 0.4)
		return true, {"reach": 2.2, "id": "sultan.sheet"})
