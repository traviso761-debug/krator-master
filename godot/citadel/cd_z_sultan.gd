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
const Bay := preload("res://citadel/cd_bay.gd")
const Ante := preload("res://citadel/cd_sultan_ante.gd")
const SeaBath := preload("res://citadel/cd_sultan_bath.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
# the ring's bays by the polygon's sides: east, south-east, south, south-west, west, north-west, north, north-east
const HOURS := ["#86625a", "#333c4c", "#171b2b", "#3f2f40", "#7c4128", "#a0794a", "#c0ae88", "#a8957c"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_ring(z)
	Ante.draw(z)
	_stair(z)
	_hoist(z)
	_dice(z)
	_robes(z)
	_bed(z)
	SeaBath.draw(z)
	_plain(z)
	_linen(z)
	z.set_meta("airs", [{"box": AABB(Vector3(-2.4, -0.3, 22.9), Vector3(4.8, 4.7, 2.6)), "out": true, "exp": 1.05, "fog": 0.4}])      # (in the bay one is as good as outside)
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
		k.flat("fi.star", PackedVector2Array([a, b, c, d]), 0.0)
		k.flat("rp.#3d1513", PackedVector2Array([a * 0.955, b * 0.955, c * 1.055, d * 1.055]), 0.012)
		for q: Array in [[0.955, 0.937, "rp.#170b0c"], [0.935, 0.932, "rp.#9a7b45"], [1.055 * 9.5 / 12.0 + 0.0145, 1.055 * 9.5 / 12.0, "rp.#170b0c"], [1.055 * 9.5 / 12.0 + 0.0190, 1.055 * 9.5 / 12.0 + 0.0162, "rp.#9a7b45"]]:
			k.flat(str(q[2]), PackedVector2Array([a * float(q[0]), b * float(q[0]), b * float(q[1]), a * float(q[1])]), 0.0155)
		k.flat("nstar" if j in [1, 2, 3] else "ta." + hue, PackedVector2Array([a, b, c, d]), h, false)
		k.sol_floor(PackedVector2Array([a, b, c, d]), 0.0, 0.5)
		# architectural cornice, gilt frieze, blind-panel pilasters, and coffer ribs so the painted-sky ring reads with real relief through the hub's upper arches
		k.push(w[j]["fr"])
		var wL: float = w[j]["L"]
		k.bx("wal", 0.0, h - 0.14, 0.0, wL, h, 0.18, 0.01, "nt")
		k.bx("gilt.2", 0.0, h - 0.20, 0.0, wL, h - 0.14, 0.12, 0.006, "n")
		k.bx("gn." + hue, 0.0, h - 0.52, 0.0, wL, h - 0.20, 0.055, 0.0, "n")
		k.bx("gilt.2", 0.0, h - 0.56, 0.0, wL, h - 0.52, 0.085, 0.006, "n")
		# flanking pilasters framing each bay
		for px: float in [0.55, wL - 0.55]:
			k.bx("wal", px - 0.11, 1.06, 0.0, px + 0.11, h - 0.56, 0.075, 0.008, "n")
			k.bx("gilt.2", px - 0.13, h - 0.66, 0.0, px + 0.13, h - 0.56, 0.095, 0.006, "n")
		k.pop()
		# radial ceiling rib at each corner of the octagon + low carved sill rail on the hub opening
		k.push(Cd.wall_frame(d, c, out, 0.0))
		var iL := c.distance_to(d)
		k.bx("wal", 0.0, h - 0.12, 0.0, iL, h, 0.14, 0.008, "nt")
		k.bx("gilt.2", 0.0, h - 0.17, 0.0, iL, h - 0.12, 0.09, 0.005, "n")
		k.bx("wal", iL * 0.5 - 2.15, 1.10, -0.08, iL * 0.5 + 2.15, 1.19, 0.08, 0.008)
		k.bx("gilt.2", iL * 0.5 - 2.15, 1.38, -0.045, iL * 0.5 + 2.15, 1.44, 0.045, 0.005)
		for bi in 13:
			var bx := lerpf(iL * 0.5 - 1.98, iL * 0.5 + 1.98, bi / 12.0)
			k.bx("wal", bx - 0.018, 1.19, -0.018, bx + 0.018, 1.38, 0.018, 0.004, "tb")
		k.pop()
		var rib_d := (a - d).normalized()
		var rib_l := a.distance_to(d)
		var rib_m := (a + d) * 0.5
		k.push(Transform3D(Basis(Vector3.UP, atan2(-rib_d.y, rib_d.x)), Vector3(rib_m.x, h, rib_m.y)))
		k.bx("wal", -rib_l * 0.5, -0.14, -0.09, rib_l * 0.5, 0.0, 0.09, 0.008, "t")
		k.bx("gilt.2", -rib_l * 0.5, -0.17, -0.06, rib_l * 0.5, -0.14, 0.06, 0.005, "t")
		k.pop()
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
	# at the corners, slim shafts of painted wood with rings of gilt
	for j in 8:
		var p := poly[j] * 0.978
		k.put(k.column("flute", h, 0.10, {"key": "wd.#5a2a20", "gold": "gilt.2", "base": "basp", "name": "ring"}), Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.y)))
	Rooms.shade_top(z, poly, h + 0.5)
	for a: float in [0.0, 0.25, 0.5, 0.75]:
		var c := Vector3(cos(a * TAU) * 10.8, 2.6, sin(a * TAU) * 10.8)
		z.probe(c, Vector3(5.0 if absf(c.x) > 1.0 else 24.0, 5.4, 24.0 if absf(c.x) > 1.0 else 5.0), {"box": true, "interior": true})
	z.thing({"id": "sultan.ring", "p": Vector3(0, 1.4, 9.7), "kind": "look", "reach": 3.0})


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


# ------------------------------------------------------------------ the stair of state's head
static func _stair(z: Node3D) -> void:
	var k: Cd = z.k
	var well := Cd.rect2(20.25, -20.35, 22.0, -13.2)
	var r := Rooms.dress(z, "sultan.stair", {
		"floor": {"key": "floorw", "border": [[0.30, "maho"], [0.04, "brass"]], "wells": [well]},
		"bands": [[0.0, 0.2, "maho"], [0.2, 1.36, "wd.#27505a"], [1.36, 1.44, "gilt.2"], [1.44, 99.0, "lw.#b99a4c"]],
		"wall": [{"what": "hang", "key": "tp.ice", "w": 2.7, "h": 1.8, "y": 2.65, "gap": 0.6}],
		"corn": {"steps": ["wd.#27505a", "lq.cr"], "n": 3, "dx": 0.12, "dy": 0.12, "gold": "gilt"},
		"ceil": {"k": "beams", "beam": "wd.#27505a", "bracket": "lq.cr", "gap": 1.1, "board": "gceil"}},
		{"win": {0: [{"x": -1.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "lw.#b99a4c", "fill": "gl.warm", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}],
			1: [{"x": -3.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "lw.#b99a4c", "fill": "gl.flame", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]},
				{"x": 0.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.or"]], "rev": "lw.#b99a4c", "fill": "gl.tree", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}]}, "bare": [0, 1]})
	k.parapet("maho", "ja.g", PackedVector3Array([Vector3(21.95, 0.0, -20.42), Vector3(20.18, 0.0, -20.42), Vector3(20.18, 0.0, -13.25)]), 1.0, {"gold": "gilt", "solid": true})
	k.bx("mb.go", 20.2, -0.95, -20.40, 20.26, 0.0, -13.2, 0.0, "tb")
	k.bx("mb.go", 20.2, -0.95, -20.40, 22.0, 0.0, -20.34, 0.0, "tb")
	k.bx("mb.go", 20.2, -0.95, -13.21, 22.0, 0.0, -13.15, 0.0, "tb")
	k.bx("mb.go", 21.98, -0.95, -20.40, 22.06, 0.0, -13.15, 0.0, "tb")      # (the outer wall's side too: from the Room of Maps one looked up past the stair into the sky)
	Rooms.furnish(z, r, [["xanadu_common_bench", -3.5, 1.4, 90.0], ["xanadu_court_armillary", -2.8, -4.6, 0.0], ["xanadu_common_scroll_rack", -0.6, 6.0, 180.0], ["xanadu_court_reliquary_wall", 2.9, 6.0, 180.0]])
	Sets.carpet(z, r, "rg.river", 3.2, 4.8, -0.9, 1.2, 0.0, "rp.or")
	for q: Array in [["parrotia", -3.5, 5.3], ["lantern", -3.5, -2.4]]:
		Sets.pot(z, r, q[0], q[1], q[2], 0.7, "gz.sf", "gilt", 0.16)
	Sets.hung(z, r, "cords", -1.4, 0.4, 5.3, 2.0, 1.2, 8.0, {"r": 0.45, "n": 15, "key": "gilt", "shadow": true, "role": {"role": "eve", "by": 0.6}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(-1.0, -0.8, 0)})


# ------------------------------------------------------------------ the litter hoist, and the winders' own stair
static func _hoist(z: Node3D) -> void:
	var k: Cd = z.k
	var well := Cd.rect2(-19.6, -17.8, -16.4, -14.2)
	var eye := Cd.ring(20, Plan.WINDERS_R + 0.04, Plan.WINDERS)
	var r := Rooms.dress(z, "sultan.hoist", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]], "wells": [well, eye]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 2.6, "da.#a48d62"], [2.6, 2.7, "gilt"], [2.7, 99.0, "lw.#a8946c"]],
		"wall": [], "corn": {"mould": "gilt", "h": 0.26, "d": 0.18},
		"ceil": {"k": "beams", "beam": "lq.ox", "bracket": "lq.ox", "gap": 1.1, "board": "gceil"}},
		{"win": {3: [{"x": -2.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.ox"]], "rev": "ta.ma", "fill": "gl.flame", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]},
			{"x": 2.6, "y": 1.2, "w": 1.6, "h": 2.8, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.14, 0.05, "lq.ox"]], "rev": "ta.ma", "fill": "gl.warm", "fill_d": 0.36, "pic": true, "lamp": [DAY, 1.4, 9.0, 0.6]}]}})
	var c := v2(-18.0, -16.0)
	for q: Array in [["n", c.x - 1.62, -17.86, c.x + 1.62, -17.78], ["s", c.x - 1.62, -14.22, c.x + 1.62, -14.14], ["w", -19.66, -17.86, -19.58, -14.14], ["e", -16.42, -17.86, -16.34, -14.14]]:
		k.bx("blk", q[1], -0.95, q[2], q[3], 0.004, q[4], 0.0, "b")
	# the headgear: two great wheels on a frame of red timber, the four chains over them to the well in the corner
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.bx("lq.ox", c.x + s * 1.85 - 0.11, 0.0, c.y + t * 1.35 - 0.11, c.x + s * 1.85 + 0.11, 4.4, c.y + t * 1.35 + 0.11, 0.015)
			k.sol_box(c.x + s * 1.85 - 0.11, 0.0, c.y + t * 1.35 - 0.11, c.x + s * 1.85 + 0.11, 4.4, c.y + t * 1.35 + 0.11)
		k.bx("lq.ox", c.x + s * 1.85 - 0.13, 4.2, c.y - 1.75, c.x + s * 1.85 + 0.13, 4.5, c.y + 1.75, 0.015)
	for t: float in [-1.0, 1.0]:
		k.bx("lq.ox", c.x - 2.05, 4.02, c.y + t * 1.35 - 0.10, c.x + 2.05, 4.2, c.y + t * 1.35 + 0.10, 0.012)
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
	k.parapet("lq.ox", "ja.g", PackedVector3Array([Vector3(-16.38, 0, -14.18), Vector3(-19.62, 0, -14.18), Vector3(-19.62, 0, -17.82), Vector3(-16.38, 0, -17.82)]), 1.05, {"gold": "gilt"})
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
	Rooms.furnish(z, r, [["xanadu_common_bench", 3.96, 2.5, -90.0], ["xanadu_common_stool", -3.4, 4.9, 0.0], ["xanadu_common_tool_rack", -4.1, 5.1, 90.0]])
	Sets.hung(z, r, "horn", 2.0, -2.6, 5.2, 1.6, 1.0, 7.0, {"s": 1.6, "role": {"role": "eve", "by": 0.6}})
	for t: float in [-1.0, 1.0]:      # (a lamp on either post beside the gate: whoever is let down is let down in the light)
		_post_lamp(z, Vector3(c.x + 1.96, 2.05, c.y + 1.35 * t), 0.62 if t < 0.0 else 0.50)
	Sets.hung(z, r, "horn", -1.6, 3.8, 5.2, 1.6, 0.9, 7.0, {"s": 1.6, "role": {}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 13.0), {"box": true, "interior": true, "off": Vector3(2.4, -0.8, 0)})
	z.thing({"id": "sultan.hoist", "p": Vector3(-16.2, 1.1, -16.0), "kind": "use", "reach": 2.2})


## a lamp on an iron arm at a post, its arm toward +x
static func _post_lamp(z: Node3D, at: Vector3, e: float) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), at))
	k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D.IDENTITY)
	k.pop()
	z.omni(at + Vector3(0.42, 0.32, 0.0), WARM, e, 5.5, {"gi": 0.9, "fog": 0.4})


# ------------------------------------------------------------------ the pair of dice: milk white and ink black, longer than it is
# THE ROOM OF THE PAIR OF DICE. *And drunk the milk of Paradise.* Grey, all of it, but for what is owed. Everything in it that is laid in rows (the floor, the beams, the battens, the holes in
# the walls) is laid as if the room ran on for as long again: every row is a little less than the one before it and all lines run together at VAN, behind the Sultan's back. From the guest's
# stool he is a giant. The table falls to his end, and the stool is low where the table is high.
# In every hole of the walls stands the cup of a game that he has lost: whoever loses drinks the milk. One of them stands the right way up.
const VAN := Vector2(17.6, 24.0)      # where the lines run together (z: 16 m behind the south wall)
const FAR_OFF := 32.0                 # ... and how far that is from the north wall: there a thing has its own size
const EYE_H := 1.45                   # the height at which the rows neither climb nor fall
const CELL := 0.464                   # a hole in the wall, at the north end
const ROWS := 8
static var cups := 0                  # how many he has lost (the words say it: cd_words.gd, tests/citadel_words_test.gd)


## a hole for a cup, one by one: `deep` deep, its front at z 0, the wall behind it
static func _hole(k: Cd) -> String:
	var nm := "cup_hole"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var ring := Cd.moved(Cd.outline("persian", 0.70, 0.76, 7), v2(0.0, 0.10))
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-0.5, 0.0, 0.5, 1.0), [ring]):
		p.plate(GREY[1], q, 0.0)
	var mid := v2(0.0, 0.45)
	for j in ring.size():
		var a := ring[j]
		var b := ring[(j + 1) % ring.size()]
		var n := v2(b.y - a.y, a.x - b.x).normalized()
		if n.dot(mid - (a + b) * 0.5) < 0.0:
			n = -n
		p.quad(GREY[2], Vector3(a.x, a.y, 0.0), Vector3(b.x, b.y, 0.0), Vector3(b.x, b.y, -0.52), Vector3(a.x, a.y, -0.52), Vector3(n.x, n.y, 0.0))
	p.plate(GREY[2], ring, -0.52)
	for x: float in [-0.5, 0.5]:      # (its sides, for where the next one stands a finger further back or there is no next one)
		p.quad(GREY[1], Vector3(x, 0.0, 0.0), Vector3(x, 1.0, 0.0), Vector3(x, 1.0, -0.56), Vector3(x, 0.0, -0.56), Vector3(signf(x), 0, 0))
	p.quad(GREY[1], Vector3(-0.5, 1.0, 0.0), Vector3(0.5, 1.0, 0.0), Vector3(0.5, 1.0, -0.56), Vector3(-0.5, 1.0, -0.56), Vector3.UP)
	return nm


## a milk cup, 1 across a hole; `up`: as one drinks from it
static func _milk_cup(k: Cd, up := false) -> String:
	var nm := "milk_cup" + ("_up" if up else "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var prof: Array = [[0.0, 0.025], [0.085, 0.020], [0.095, 0.0], [0.105, 0.0], [0.100, 0.040], [0.165, 0.110], [0.205, 0.215], [0.215, 0.330], [0.205, 0.330], [0.192, 0.215], [0.150, 0.115], [0.0, 0.055]]
	var out := PackedVector2Array()
	for q: Array in prof:
		out.append(v2(q[0], q[1] if up else 0.330 - float(q[1])))
	if not up:
		out.reverse()
	p.lathe(WHITE, out, 18)
	return nm


const GREY := ["ta.#4b4844", "ta.#3a3835", "ta.#5a564f"]      # the walls, the face of the holes, the inside of the holes
const WHITE := "gz.#c9c3b4"


static func _dice(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "sultan.dice")
	var pane := func(x: float) -> Dictionary:
		return {"x": x, "y": 1.1, "w": 1.7, "h": 3.0, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.16, 0.05, "noir"]], "rev": GREY[0], "fill": "thin", "fill_d": 0.36, "pic": false, "lamp": [Color(1.0, 0.86, 0.66), 1.7, 10.0, 0.5]}
	Rooms.walls(z, r, {"bands": [[0.0, 0.25, "noir"], [0.25, 4.66, GREY[0]], [4.66, 4.69, "silv"], [4.69, 5.12, "ink.k"], [5.12, 5.15, "silv"], [5.15, 99.0, GREY[0]]],
		"frieze": {"ids": ["paradise"], "y": 4.70, "h": 0.41, "key": "ink.k"},
		"door": {"h": {"orders": [[0.05, -0.05, "silv"], [0.20, 0.05, "noir"], [0.04, 0.05, "silv"]], "rev": GREY[1]}, "s": {"orders": [[0.10, -0.02, "noir"]], "rev": GREY[1]}},
		"wall": []}, {"win": {1: [pane.call(-5.2), pane.call(0.0), pane.call(5.2)]}})
	var box := Cd.rect2(13.2, -8.0, 22.0, 8.0)
	# the floor: two stones
	var q0 := 1.0 - 1.257 / FAR_OFF
	for i in ceili(log((VAN.y - 8.0) / FAR_OFF) / log(q0)):
		var d0 := FAR_OFF * pow(q0, i)
		var d1 := maxf(VAN.y - 8.0, d0 * q0)
		for j in range(-8, 8):
			var u0 := 1.257 / FAR_OFF * (j + 0.5)
			var u1 := 1.257 / FAR_OFF * (j + 1.5)
			var quad := PackedVector2Array([v2(VAN.x + u0 * d0, VAN.y - d0), v2(VAN.x + u1 * d0, VAN.y - d0), v2(VAN.x + u1 * d1, VAN.y - d1), v2(VAN.x + u0 * d1, VAN.y - d1)])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(quad, box):
				k.flat("mb.#5e2a26" if posmod(i + j, 2) == 0 else "noir", part, 0.0)
	k.sol_floor(r["poly"], 0.0)
	# the ceiling: boards, battens that run together, beams that stand closer and closer
	Rooms.ceiling(z, r, r["poly"], 5.6, {"k": "flat", "key": "oak.d"})
	for j in range(-18, 19):
		var u := 0.50 / FAR_OFF * j
		var at := func(d: float) -> Vector3: return Vector3(VAN.x + u * d, 5.6, VAN.y - d)
		var d1 := FAR_OFF if absf(u) * FAR_OFF < 4.4 else 4.4 / absf(u)
		var a: Vector3 = at.call(d1)
		var b: Vector3 = at.call(16.0)
		if d1 > 16.4:
			var s := v2(b.z - a.z, a.x - b.x).normalized()
			var w := Vector3(s.x, 0.0, s.y)
			for e: Array in [[a, b, 1.0], [b, a, -1.0]]:
				var h := 0.030 * d1 / FAR_OFF if e[0] == a else 0.015
				var g := 0.015 if e[0] == a else 0.030 * d1 / FAR_OFF
				k.quad("wal", e[0] + w * (0.028 * float(e[2])), e[1] + w * (0.028 * float(e[2])), e[1] + w * (0.028 * float(e[2])) + Vector3.DOWN * g, e[0] + w * (0.028 * float(e[2])) + Vector3.DOWN * h, w * float(e[2]))
			k.quad("wal", a - w * 0.028 + Vector3.DOWN * 0.030 * d1 / FAR_OFF, a + w * 0.028 + Vector3.DOWN * 0.030 * d1 / FAR_OFF, b + w * 0.028 + Vector3.DOWN * 0.015, b - w * 0.028 + Vector3.DOWN * 0.015, Vector3.DOWN)
	var d := FAR_OFF - 0.55
	while d > 16.3:
		var m := d / FAR_OFF
		k.bx("oak.d", 13.2, 5.6 - 0.40 * m, VAN.y - d - 0.13 * m, 22.0, 5.6, VAN.y - d + 0.13 * m, 0.02 * m, "tew")
		k.bx("silv", 13.2, 5.6 - 0.404 * m, VAN.y - d - 0.035 * m, 22.0, 5.6 - 0.39 * m, VAN.y - d + 0.035 * m, 0.0, "tew")
		d *= 0.952
	# the cups. A column of holes is as wide as it is far from where the lines meet
	cups = 0
	var hole := _hole(k)
	var down := _milk_cup(k)
	var up := _milk_cup(k, true)
	var step := CELL / FAR_OFF
	var spots: Array = [[], []]
	d = FAR_OFF
	while d * (1.0 - step) >= VAN.y - 8.0:
		var size := d * step
		var z0 := VAN.y - d + size * 0.5
		for side in 2:
			if (side == 0 and absf(z0) < 1.74) or (side == 1 and [-5.2, 0.0, 5.2].any(func(w: float) -> bool: return absf(z0 - w) < 1.10 + size * 0.5)):
				continue
			var turn := Basis(Vector3.UP, PI * 0.5 if side == 0 else -PI * 0.5).scaled(Vector3.ONE * size)
			var x := 13.2 + 0.56 * size if side == 0 else 22.0 - 0.56 * size
			for j in ROWS:
				var y := EYE_H + (-0.62 + CELL * j) * d / FAR_OFF
				k.put(hole, Transform3D(turn, Vector3(x, y, z0)))
				(spots[side] as Array).append(Transform3D(turn, Vector3(x, y + 0.10 * size, z0)) * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.27)))
			k.quad("noir", Vector3(x, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 - size * 0.5), Vector3(x, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 + size * 0.5), Vector3(x, EYE_H - 0.62 * d / FAR_OFF, z0 + size * 0.5), Vector3(x, EYE_H - 0.62 * d / FAR_OFF, z0 - size * 0.5), Vector3(1.0 if side == 0 else -1.0, 0, 0))
			k.quad("noir", Vector3(x, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 - size * 0.5), Vector3(x, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 + size * 0.5), Vector3(13.2 if side == 0 else 22.0, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 + size * 0.5), Vector3(13.2 if side == 0 else 22.0, EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 - size * 0.5), Vector3.DOWN)
			k.sol_box(minf(x, 13.2 if side == 0 else 22.0), EYE_H - 0.62 * d / FAR_OFF - 0.05, z0 - size * 0.5, maxf(x, 13.2 if side == 0 else 22.0), EYE_H + (-0.62 + CELL * ROWS) * d / FAR_OFF, z0 + size * 0.5)
		d *= 1.0 - step
	# (they are filled column by column from the guest's end, the door's wall first; the last five columns are empty yet)
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var all: Array = spots[0] + spots[1]
	for j in all.size() - 5 * ROWS:
		var q: Transform3D = all[j]
		if j == (spots[0] as Array).size() + ROWS + 2:
			k.put(up, q)
			continue
		k.put(down, q * Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(rng.randf_range(-0.03, 0.03), 0.0, rng.randf_range(-0.04, 0.04))))
		cups += 1
	# the table: a long one, a hand higher and a third wider at the guest's end
	var n := v2(-3.0, 0.84)      # (z, y)
	var f := v2(3.6, 0.66)
	var wn := 0.62
	var wf := wn * (VAN.y - f.x) / (VAN.y - n.x)
	var T := func(u: float, v: float, dy := 0.0) -> Vector3:      # (u -1..1 across, v 0..1 from the guest to him)
		return Vector3(VAN.x + u * lerpf(wn, wf, v), lerpf(n.y, f.y, v) + dy, lerpf(n.x, f.x, v))
	k.quad("vt.#17161a", T.call(-1.0, 0.0), T.call(1.0, 0.0), T.call(1.0, 1.0), T.call(-1.0, 1.0), Vector3.UP)
	var rim := [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0], [-1.0, 0.0]]
	for j in 4:
		var a: Vector3 = T.call(rim[j][0], rim[j][1])
		var b: Vector3 = T.call(rim[j + 1][0], rim[j + 1][1])
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized() * -1.0
		if side.dot((a + b) * 0.5 - (T.call(0.0, 0.5) as Vector3)) < 0.0:
			side = -side
		var o0 := a + side * 0.055 - along * 0.055
		var o1 := b + side * 0.055 + along * 0.055
		var H := Vector3.UP * 0.045      # (a lip, so that nothing rolls off)
		k.quad("wal", a + H, b + H, o1 + H, o0 + H, Vector3.UP)
		k.quad("wal", a, b, b + H, a + H, -side)
		k.quad("wal", o0 + H, o1 + H, o1 - Vector3.UP * 0.13, o0 - Vector3.UP * 0.13, side)
		k.quad("wal", o0 - Vector3.UP * 0.13, o1 - Vector3.UP * 0.13, b - Vector3.UP * 0.13, a - Vector3.UP * 0.13, Vector3.DOWN)
		k.tube("silv", PackedVector3Array([o0 + Vector3.DOWN * 0.10, o1 + Vector3.DOWN * 0.10]), 0.006, 6)
	k.quad("oak.d", T.call(-1.0, 0.0, -0.05), T.call(1.0, 0.0, -0.05), T.call(1.0, 1.0, -0.05), T.call(-1.0, 1.0, -0.05), Vector3.DOWN)
	if not k.has_part("dice_leg"):
		var p := k.piece("dice_leg")
		p.lathe("wal", PackedVector2Array([v2(0.0, 0.0), v2(0.052, 0.0), v2(0.056, 0.03), v2(0.030, 0.07), v2(0.026, 0.12), v2(0.044, 0.34), v2(0.050, 0.52), v2(0.036, 0.66), v2(0.030, 0.70), v2(0.048, 0.73), v2(0.052, 0.80)]), 16)
		p.lathe("silv", PackedVector2Array([v2(0.0365, 0.655), v2(0.041, 0.665), v2(0.0355, 0.675)]), 16)
	for v: float in [0.03, 0.35, 0.67, 0.97]:
		for u: float in [-0.90, 0.90]:
			var foot: Vector3 = T.call(u, v)
			k.put("dice_leg", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (foot.y - 0.03) / 0.80), Vector3(foot.x, 0.0, foot.z)))
	k.sol_box(VAN.x - 0.66, 0.0, n.x - 0.05, VAN.x + 0.66, 0.80, f.x + 0.05)
	# on it: the dice, where they always come to rest; a cup of horn to throw them from; at the guest's end the milk
	for q: Array in [[-0.05, 0.905, 0.5], [0.16, 0.935, 1.2]]:
		k.put(Craft.die(k, 0.034, "food.egg", 0.24), Transform3D(Basis(Vector3.UP, q[2]), T.call(q[0], q[1], 0.002)))
	if not k.has_part("dice_cup"):
		var p := k.piece("dice_cup")
		p.lathe("horn", PackedVector2Array([v2(0.0, 0.0), v2(0.036, 0.0), v2(0.038, 0.004), v2(0.044, 0.105), v2(0.040, 0.105), v2(0.034, 0.010), v2(0.0, 0.008)]), 20)
	k.put("dice_cup", Transform3D(Basis.IDENTITY, T.call(-0.62, 0.86, 0.002)))
	k.put(Parts.ewer(k, 0.30, "silv"), Transform3D(Basis(Vector3.UP, 0.8), T.call(-0.60, 0.10, 0.002)))
	k.put(up, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.34), T.call(-0.18, 0.12, 0.002)))
	k.put(up, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.26), T.call(0.58, 0.88, 0.002)))
	# where he sits; and the guest's stool
	k.bx("noir", 16.25, 0.0, 4.25, 18.95, 0.12, 5.85, 0.02, "b")
	k.bx("wal", 16.35, 0.12, 4.35, 18.85, 0.36, 5.75, 0.02, "b")
	k.bx("silv", 16.345, 0.33, 4.345, 18.855, 0.345, 5.755, 0.0, "b")
	k.bx("wal", 16.35, 0.36, 5.62, 18.85, 0.98, 5.75, 0.03, "b")
	for x: float in [16.98, 18.22]:
		k.put(Parts.cushion(k, "vt.#26252a", 1.22, 1.24, 0.20, "silv"), Transform3D(Basis.IDENTITY, Vector3(x, 0.355, 4.99)))
	for q: Array in [[-0.72, "vt.#26252a"], [0.0, "wo.#6d6a63"], [0.72, "vt.#26252a"]]:
		k.put(Parts.cushion(k, q[1], 0.66, 0.50, 0.20, "silv"), Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-72.0)), Vector3(17.6 + float(q[0]), 0.80, 5.50)))
	for s: float in [-1.0, 1.0]:
		k.put(Parts.bolster(k, "wo.#6d6a63", 0.12, 0.95, "silv"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(17.6 + s * 1.10, 0.62, 4.98)))
	k.sol_box(16.25, 0.0, 4.25, 18.95, 0.52, 5.85)
	k.bx("wal", 17.36, 0.27, -4.02, 17.84, 0.32, -3.58, 0.012, "")
	for s: Array in [[17.40, -3.98], [17.80, -3.98], [17.40, -3.62], [17.80, -3.62]]:
		k.bx("wal", float(s[0]) - 0.022, 0.0, float(s[1]) - 0.022, float(s[0]) + 0.022, 0.28, float(s[1]) + 0.022, 0.006, "tb")
	k.bx("wo.#6d6a63", 17.375, 0.318, -4.005, 17.825, 0.372, -3.595, 0.024, "b")
	# whoever looks on has a bench without a back, one to a side
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, s * atan((wn - wf) / (f.x - n.x)) * 2.4), Vector3(17.6 + s * 1.92, 0.0, 0.3)))
		k.bx("wal", -0.20, 0.36, -1.30, 0.20, 0.42, 1.30, 0.01, "")
		for q: float in [-1.12, 1.12]:
			k.bx("wal", -0.17, 0.0, q - 0.035, 0.17, 0.36, q + 0.035, 0.008, "tb")
		k.bx("wo.#56534d", -0.185, 0.418, -1.27, 0.185, 0.468, 1.27, 0.022, "b")
		k.sol_box(-0.22, 0.0, -1.32, 0.22, 0.48, 1.32)
		k.pop()
	# what is owed: at his back, to either side of the door the milk comes in by, more than two hundred cords
	Sets.on(z, r, 2, func(_L: float) -> void:
		for q: Array in [[-2.42, 1], [2.42, 2]]:
			k.put(Craft.quipu(k, 3.6, 2.7, q[1], ["wo.#6b1f18", "wo.#571812", "wo.#7d2a1e", "wo.#46120e"], 0.032), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.18, 0.03)))
			k.tube("silv", PackedVector3Array([Vector3(float(q[0]) - 1.86, 4.21, 0.05), Vector3(float(q[0]) + 1.86, 4.21, 0.05)]), 0.014, 8, true)
		# past the last of them one cord more, without a knot in it, and at its end a tag of bone
		k.tube("wo.#46120e", PackedVector3Array([Vector3(4.262, 4.20, 0.05), Vector3(4.268, 2.9, 0.045), Vector3(4.264, 1.66, 0.042)]), 0.0036, 5, true)
		k.bx("food.egg", 4.244, 1.575, 0.038, 4.284, 1.662, 0.0425, 0.0015)
		for i in 3:
			k.bx("cu.bk", 4.249, 1.632 - 0.014 * i, 0.0424, 4.279 - 0.006 * float(i == 2), 1.6345 - 0.014 * i, 0.0428, 0.0))
	Rooms.furnish(z, r, [["xanadu_court_milk_altar", 0.0, -7.4, 0.0]], {"cr": "bk", "tq": "wh"})
	# three lamps in a row over the table, each a little less than the last
	for q: Array in [[-2.1, 1.0], [0.6, 0.0], [3.3, 0.0]]:
		var m := (VAN.y - float(q[0])) / FAR_OFF
		var lit := float(q[1]) == 1.0
		var top := 5.6 - 0.40 * m
		Sets.hung(z, r, "bowl", 0.0, float(q[0]), top, top - EYE_H - 1.15 * m, 2.3 * m, 8.5, {"r": 0.30 * m, "key": "silv", "col": Color(1.0, 0.88, 0.72), "shadow": true, "gi": 1.2, "fog": 0.7, "role": {} if not lit else {"role": "eve", "by": 0.5}})
	for x: float in [-2.05, 2.05]:
		Sets.stand(z, r, x, 5.75, 1.42, 1.15, 5.5, {"key": "silv", "col": Color(1.0, 0.85, 0.66), "role": {"shadow": true}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 16.2), {"box": true, "interior": true, "off": Vector3(0, -0.6, -2.0)})
	z.thing({"id": "sultan.dice", "p": Vector3(17.6, 0.40, -3.80), "kind": "use"})
	z.thing({"id": "sultan.pair", "p": T.call(0.05, 0.92, 0.03), "kind": "look"})
	z.thing({"id": "sultan.cups", "p": Vector3(13.55, 1.62, -4.4), "kind": "look"})
	z.thing({"id": "sultan.quipu", "p": Vector3(15.6, 1.75, 7.8), "kind": "read"})


# ------------------------------------------------------------------ the wardrobe
# a coat for every day of the year but one, in the order of the days: raw silk beside the door from the ring's far end for midsummer, once more through the walnut and with more gold on
# it for every day that the light is less, down the west wall to midwinter at the south end; and up the east wall again. Between the two halves, where the shortest day would hang, is a
# press with nothing in it but a lamp; and before the lamp stands the form for the coat that is never finished
const YEAR := 364

static func _robes(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := func(x: float) -> Dictionary:
		return {"x": x, "y": 3.25, "w": 1.9, "h": 1.35, "head": "horse", "orders": [], "rev": "lime.w", "fill": "thin", "pic": false, "fill_d": 0.3, "lamp": [DAY, 1.4, 9.0, 0.5]}
	var r := Rooms.dress(z, "sultan.robes", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.03, "bron"]]},
		"bands": [[0.0, 0.16, "wal"], [0.16, 99.0, "lw.#2f7759"]],
		"door": {"h": {"orders": [[0.05, -0.03, "bron"], [0.20, 0.05, "wal"]], "rev": "wal"}, "s": {"orders": [[0.10, 0.02, "wal"]], "rev": "lime.w"}},
		"wall": [], "corn": {"mould": "wal", "h": 0.22, "d": 0.14},
		"ceil": {"k": "beams", "beam": "oak.d", "bracket": "oak.d", "gold": "oak.d", "gap": 1.1, "board": "cedar.m"}},
		{"win": {3: [pane.call(-5.6), pane.call(0.0), pane.call(5.6)],
			2: [{"x": 0.0, "y": 0.34, "w": 1.5, "h": 2.95, "head": "persian", "orders": [[0.05, -0.03, "bron"], [0.17, 0.06, "wal"]], "rev": "lime.w", "fill": "lime.w", "fill_d": 0.60}]}})
	var rng := RandomNumberGenerator.new()
	rng.seed = 363
	var hung: Array = []      # [where its points begin, the day, points a row, how far down each row]
	Sets.on(z, r, 3, func(_L: float) -> void:      # (x runs to the north)
		_case(k, -7.3, 7.3, 15)
		_days(k, 7.3, -7.3, 0, YEAR / 2, 5, rng, hung))
	Sets.on(z, r, 1, func(_L: float) -> void:      # (x runs to the south)
		for s: float in [1.0, -1.0]:
			_case(k, minf(s * 1.75, s * 7.3), maxf(s * 1.75, s * 7.3), 6)
		_days(k, 7.3, 1.75, YEAR / 2 + 1, YEAR * 3 / 4 + 1, 2, rng, hung)
		_days(k, -1.75, -7.3, YEAR * 3 / 4 + 1, YEAR, 2, rng, hung))
	var b := k.buf("year")
	var u: PackedVector2Array = b.u
	b.u = PackedVector2Array()
	for q: Array in hung:
		var m: int = q[2]
		var down: PackedFloat32Array = q[3]
		for i in down.size() * m:
			u[int(q[0]) + i] = Vector2(float(q[1]) + 0.004 + 0.992 * (i % m) / (m - 1), down[i / m])
	b.u = u
	Sets.on(z, r, 2, func(_L: float) -> void:      # (x runs to the west)
		# the press for the one day: a peg, a hanger
		k.tube("bron", PackedVector3Array([Vector3(0, 1.99, -0.60), Vector3(0, 1.99, -0.22), Vector3(0, 2.03, -0.19)]), 0.011, 8, true)
		k.tube("bron", PackedVector3Array([Vector3(0, 1.90, -0.27), Vector3(0, 1.965, -0.27), Vector3(0.018, 1.995, -0.27), Vector3(0.0, 2.010, -0.27), Vector3(-0.016, 1.996, -0.27)]), 0.0035, 6)
		k.tube("oak", PackedVector3Array([Vector3(-0.40, 1.80, -0.27), Vector3(-0.20, 1.868, -0.27), Vector3(0, 1.892, -0.27), Vector3(0.20, 1.868, -0.27), Vector3(0.40, 1.80, -0.27)]), [0.010, 0.014, 0.016, 0.014, 0.010], 8, true)
		_shelved(k, 1.36, 3.70)
		_shelved(k, -3.70, -1.36)
		# turbans by weight: the great ones low down, where two can lift them; the lightest under the ceiling of the press
		for j in 3:
			k.put(_turban(k, ["mu.#cfc4ab", "da.#b39a63", "mu.#d8cdb4"][j], [0.84, 1.0, 0.76][j], j == 1), Transform3D(Basis(Vector3.UP, 0.12 * (j - 1)), Vector3(1.76 + 0.77 * j, 0.145, 0.27)))
		for row in 3:
			var n := 5 + row
			for j in n:
				k.put(_turban(k, ["mu.#cfc4ab", "mu.#d8cdb4", "sk.#8d7443", "mu.#cfc4ab", "da.#3a2a1c"][(j * 2 + row) % 5], [0.42, 0.24, 0.06][row], (j + row) % 3 == 0),
					Transform3D(Basis(Vector3.UP, 0.25 * sin(j * 3.1 + row)), Vector3(1.40 + 2.26 * (j + 0.5) / n, 1.345 + 0.42 * row, 0.24)))
		# and one that is grey, and soft, and has been washed: on a peg by itself, as high as his hand
		k.tube("bron", PackedVector3Array([Vector3(1.33, 1.13, 0.22), Vector3(1.24, 1.13, 0.22), Vector3(1.20, 1.16, 0.22)]), 0.010, 8, true)
		k.put(_turban(k, "wo.#75726c", 0.0, false), Transform3D(Basis(Vector3.BACK, 0.42) * Basis.from_scale(Vector3(1.0, 0.72, 1.0)), Vector3(1.235, 1.085, 0.22)))
		for j in 14:      # fourteen pairs, none of which has been on the ground
			k.put(Sets.boots(k, "le." + ["#a48a62", "#93754c", "#80613c", "#6d4f30", "#5b3f27", "#4b3320", "#3d291a", "#312015", "#281a12", "#211610", "#1c130e", "#18110d", "#15100c", "#130f0c"][j]),
				Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.3)), Vector3(-1.56 - 0.325 * (j % 7), 0.145 + 0.41 * (j / 7), 0.22)))
		for row in 3:
			Sets._goods(k, "cloth", -3.66, -1.40, 1.345 + 0.42 * row, 0.50, 0.38, rng))
	Sets.on(z, r, 0, func(_L: float) -> void:      # (x runs to the east)
		var l := Cd.moved(Cd.outline("persian", 1.7, 2.75, 10), v2(2.35, 0.24))
		k.plate("mi", l, 0.03)
		k.mould("bron", l, Cd.prof_rope(0.07, 0.05), true)
		_calendar(z, Vector3(-2.35, 1.62, 0.0)))
	Sets.hung(z, r, "bowl", 0.0, 8.30, 3.20, 0.46, 1.35, 9.0, {"r": 0.17,  "role": {}, "shadow": true, "gi": 1.0, "fog": 0.9})
	k.put(Craft.form(k, "ab.red"), Transform3D(Basis(Vector3.UP, PI + 0.16), Rooms.p3(r, 0.0, 0.0, 3.1)))
	k.sol_cyl(Rooms.p3(r, 0.0, 0.0, 3.1), 0.66, 1.9)
	Sets.carpet(z, r, "kl.brown", 1.9, 6.4, 0.0, -3.4, 0.0, "rp.ma")
	Rooms.furnish(z, r, [["xanadu_common_stool", -1.7, 4.2, 0.0], ["xanadu_court_dowry_chest", 0.0, -1.4, 90.0], ["xanadu_common_workbench", 2.7, 5.6, 200.0]], {"tq": "br", "cr": "br", "ma": "br"})
	for x: float in [-4.8, 0.8]:
		Sets.hung(z, r, "bowl", 0.0, x, 5.2, 1.7, 1.5, 8.5, {"r": 0.27, "stone": "al.r", "role": {"role": "eve", "by": 0.6}, "shadow": x > 0.0})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(9.0, 5.8, 16.2), {"box": true, "interior": true, "off": Vector3(0, -0.6, 0)})
	z.thing({"id": "sultan.form", "p": Rooms.p3(r, 0.0, 1.55, 7.75), "kind": "look", "reach": 3.0})
	z.thing({"id": "sultan.turbans", "p": Rooms.p3(r, -2.2, 1.4, 7.5), "kind": "look"})
	z.thing({"id": "sultan.boots", "p": Rooms.p3(r, 2.5, 0.72, 7.5), "kind": "look"})
	z.thing({"id": "sultan.year", "p": Rooms.p3(r, -3.6, 1.35, 3.6), "kind": "look", "reach": 2.6})
	z.thing({"id": "sultan.calendar", "p": Rooms.p3(r, -2.35, 1.62, -7.8), "kind": "look"})


## the open presses along a wall from x0 to x1 in that wall's frame: a plinth with n drawers, a back, a head with a bronze line, a rail
static func _case(k: Cd, x0: float, x1: float, n: int) -> void:
	k.bx("wal", x0 + 0.03, 0.0, 0.0, x1 - 0.03, 0.09, 0.60, 0.0, "ntb")
	k.bx("wal", x0, 0.09, 0.0, x1, 0.38, 0.645, 0.006, "n")
	k.bx("wal", x0, 2.15, 0.0, x1, 2.25, 0.66, 0.006, "n")
	k.bx("bron", x0, 2.250, 0.0, x1, 2.262, 0.668, 0.0, "nb")
	k.bx("wal", x0 - 0.02, 2.262, 0.0, x1 + 0.02, 2.32, 0.71, 0.012, "n")
	k.quad("wal", Vector3(x0, 0.38, 0.015), Vector3(x1, 0.38, 0.015), Vector3(x1, 2.15, 0.015), Vector3(x0, 2.15, 0.015), Vector3.BACK)
	var bays := maxi(2, n / 3)
	for j in bays + 1:
		var x := lerpf(x0 + 0.03, x1 - 0.03, float(j) / bays)
		k.bx("wal", x - 0.03, 0.38, 0.0, x + 0.03, 2.15, 0.645, 0.004, "ntb")
	for j in n:
		var a := lerpf(x0, x1, float(j) / n)
		var e := lerpf(x0, x1, float(j + 1) / n)
		k.bx("wal", a + 0.022, 0.125, 0.640, e - 0.022, 0.350, 0.657, 0.004, "n")
		k.lathe_z("bron", Vector3((a + e) * 0.5, 0.262, 0.657), 0.013, 0.012, 10)
		k.tube("bron", PackedVector3Array([Vector3((a + e) * 0.5 - 0.026, 0.258, 0.664), Vector3((a + e) * 0.5 - 0.020, 0.226, 0.667), Vector3((a + e) * 0.5 + 0.020, 0.226, 0.667), Vector3((a + e) * 0.5 + 0.026, 0.258, 0.664)]), 0.0035, 6)
	k.tube("bron", PackedVector3Array([Vector3(x0 + 0.03, 1.955, 0.345), Vector3(x1 - 0.03, 1.955, 0.345)]), 0.013, 8)
	k.sol_box(x0, 0.0, 0.0, x1, 2.32, 0.66)


## the coats of the days from d0 up to d1 on the rail of `bays` presses that lie between xa and xb, in that order
static func _days(k: Cd, xa: float, xb: float, d0: int, d1: int, bays: int, rng: RandomNumberGenerator, hung: Array) -> void:
	for j in bays:
		var a := lerpf(xa, xb, float(j) / bays) + 0.045 * signf(xb - xa)
		var e := lerpf(xa, xb, float(j + 1) / bays) - 0.045 * signf(xb - xa)
		var i0 := d0 + (d1 - d0) * j / bays
		var i1 := d0 + (d1 - d0) * (j + 1) / bays
		for i in range(i0, i1):
			var x := lerpf(a, e, (i - i0 + 0.5) / (i1 - i0))
			_coat(k, i, Vector3(x, 1.925, 0.345), absf(e - a) / (i1 - i0) * 0.54, rng, hung)


## a coat hung edge on, t its half thickness, the origin under the rail and its shoulder toward +z: of the whole there is drawn what one sees of it in the row, the slope of the shoulder, the sleeve
## and the edge of the skirts
static func _coat(k: Cd, d: int, at: Vector3, t: float, rng: RandomNumberGenerator, hung: Array) -> void:
	var out := rng.randf_range(-0.016, 0.010)
	var long := rng.randf_range(-0.012, 0.016)
	var ph := rng.randf() * TAU
	k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)), at))
	for part: Array in [
		[[0.0, 0.035, 0.25], [0.022, 0.125, 0.55], [0.055, 0.198, 0.80], [0.105, 0.246, 0.96], [0.19, 0.268, 1.0], [0.32, 0.274, 1.0], [0.46, 0.270, 0.98], [0.58, 0.269, 1.0], [0.640, 0.272, 1.03], [0.700, 0.276, 1.10], [0.706, 0.200, 1.0]],
		[[0.56, 0.205, 0.98], [0.76, 0.214, 1.0], [0.96, 0.226, 1.02], [1.16, 0.238, 1.05], [1.33, 0.247, 1.06], [1.40, 0.249, 1.06]]]:
		var rows: Array = []
		var down := PackedFloat32Array()
		for q: Array in part:
			var y: float = q[0]
			var e: float = float(q[1]) + out + (0.006 * sin(y * 7.0 + ph) if y > 0.1 else 0.0)
			var w: float = t * float(q[2])
			var sway := 0.18 * t * sin(y * 4.3 + ph)
			var row := PackedVector3Array()
			for p: Vector2 in [v2(-1.0, 0.150), v2(-1.0, 0.040), v2(-0.72, 0.011), v2(0.0, 0.0), v2(0.72, 0.011), v2(1.0, 0.040), v2(1.0, 0.150)]:
				row.append(Vector3(p.x * w + sway, -y - (long if y > 1.2 else 0.0), maxf(e - p.y, -0.02)))
			rows.append(row)
			down.append(y)
		hung.append([k.buf("year").v.size(), d, 7, down])
		k.sheet("year", rows, false, -1.0)
	k.pop()


## a rack at the south wall: a deep place at the foot, a row of small drawers, three shelves over them
static func _shelved(k: Cd, x0: float, x1: float) -> void:
	k.quad("wal", Vector3(x0, 0.0, 0.012), Vector3(x1, 0.0, 0.012), Vector3(x1, 2.62, 0.012), Vector3(x0, 2.62, 0.012), Vector3.BACK)
	for x: float in [x0, x1]:
		k.bx("wal", x - 0.03, 0.0, 0.0, x + 0.03, 2.62, 0.50, 0.004, "nb")
	for y: float in [0.11, 0.98, 1.31, 1.73, 2.15, 2.60]:
		k.bx("wal", x0, y, 0.012, x1, y + 0.032, 0.495, 0.003)
	k.bx("wal", x0, 0.0, 0.0, x1, 0.11, 0.46, 0.0, "ntb")
	k.bx("wal", x0, 1.012, 0.0, x1, 1.31, 0.470, 0.0, "ntb")
	for j in 12:
		var a := lerpf(x0 + 0.03, x1 - 0.03, (j % 6) / 6.0)
		var e := lerpf(x0 + 0.03, x1 - 0.03, (j % 6 + 1) / 6.0)
		var y := 1.018 + 0.146 * (j / 6)
		k.bx("wal", a + 0.008, y + 0.006, 0.468, e - 0.008, y + 0.138, 0.486, 0.004, "n")
		k.ball("bron", Vector3((a + e) * 0.5, y + 0.072, 0.493), 0.010, 10)
	k.sol_box(x0 - 0.03, 0.0, 0.0, x1 + 0.03, 2.62, 0.50)


## a turban, wound; `big` 0..1: from the one that is worn at home to the one that is worn for an hour. Every roll of it is a hand's breadth of the same muslin
static func _turban(k: Cd, key: String, big: float, pinned: bool) -> String:
	var nm := "turban_%s_%d_%d" % [key, roundi(big * 100), int(pinned)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var R := lerpf(0.112, 0.265, big)
	var H := lerpf(0.120, 0.250, big)
	var T := lerpf(0.026, 0.036, big)
	var n := int(lerpf(9.0, 15.0, big))
	var cap: String = "wo.#5c2118" if hash(key) % 2 == 0 else "wo.#2f2a26"      # (the cap it is wound on: quilted felt; only its flat crown shows)
	var top := H * lerpf(1.20, 1.26, big)
	p.lathe(key, PackedVector2Array([v2(R * 0.72, H * 0.04), v2(R * 0.90, H * 0.22), v2(R * 0.92, H * 0.50), v2(R * 0.78, H * 0.80), v2(R * 0.50, H * 0.99), v2(R * 0.40, H * 1.0)]), 24)      # (what is under the rolls)
	var line := PackedVector2Array([v2(0.0, top), v2(R * 0.12, top - 0.001), v2(R * 0.40, top * 0.975), v2(R * 0.52, top * 0.90), v2(R * 0.64, H * 0.55), v2(R * 0.66, H * 0.10)])
	line.reverse()
	p.lathe(cap, line, 20)
	for j in 10:
		var a := TAU * j / 10.0
		var rib := PackedVector3Array()
		for q in line:
			rib.append(Vector3(cos(a) * (q.x + 0.001), q.y, sin(a) * (q.x + 0.001)))
		p.tube(cap, rib, 0.0045, 5)
	for j in n:      # (every roll lies across the one before it, low on one side and high on the other, and they cross over the brow)
		var t := (j + 0.5) / n
		var across := (1.0 if j % 2 == 0 else -1.0) * lerpf(0.30, 0.13, t)
		var turn := PI * 0.5 + 0.9 * sin(j * 2.4)
		var row := PackedVector3Array()
		var fat: Array = []
		for i in 25:
			var a := TAU * i / 24.0
			var y := H * (0.17 + 0.62 * t) + across * H * cos(a - turn)
			var out := R * (0.82 + 0.20 * sin(PI * clampf(y / H, 0.05, 0.98)))
			row.append(Vector3(cos(a) * out, y, sin(a) * out * 1.05))
			fat.append(T * (0.84 + 0.22 * sin(a * 2.0 + j * 1.3)))
		p.tube(key, row, fat, 7)
	if pinned:
		p.lathe_z("bron", Vector3(0, H * 0.56, R * 1.07 + T * 0.75), 0.017, 0.010, 12)
		p.ball("gz.#3d0f0e", Vector3(0, H * 0.56, R * 1.07 + T * 0.75 + 0.011), 0.010, 10, 1.0)
	return nm


## the board by which the valets know what day it is: seven rings of fifty-two holes, and a peg of bone in one of them
static func _calendar(z: Node3D, c: Vector3) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe_z("oak", Vector3(0, 0, 0.0), 0.80, 0.045, 56)
	for q: Array in [[0.79, 0.030], [0.150, 0.016]]:
		var line := PackedVector3Array()
		for j in 57:
			line.append(Vector3(cos(TAU * j / 56.0) * float(q[0]), sin(TAU * j / 56.0) * float(q[0]), 0.045))
		k.tube("bron", line, float(q[1]) * 0.5, 8)
	for week in 52:
		var a := PI * 0.5 - TAU * week / 52.0
		for d in 7:
			var R := 0.225 + 0.080 * d
			k.lathe_z("blk", Vector3(cos(a) * R, sin(a) * R, 0.0455), 0.0105 if d < 6 else 0.0135, 0.0012, 8)
			if d == 6 and week % 13 == 0:      # (the four corners of the year)
				k.lathe_z("bron", Vector3(cos(a) * 0.752, sin(a) * 0.752, 0.0455), 0.014, 0.004, 12)
	k.pop()
	var peg := Cd.new()
	peg.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	peg.lathe("food.egg", PackedVector2Array([v2(0.0065, -0.01), v2(0.0065, 0.030), v2(0.014, 0.036), v2(0.016, 0.050), v2(0.010, 0.062), v2(0.0, 0.066)]), 12)
	peg.pop()
	var on: Transform3D = k.xf * Transform3D(Basis.IDENTITY, c)
	var node: Node3D = z.mover("Peg", peg, on)
	var was := [-1]
	z.tick(func(_dt: float) -> void:
		var day := posmod(int(z.host.get("sim_day")) if z.host != null and z.host.get("sim_day") != null else 0, YEAR)
		if day == int(was[0]):
			return
		was[0] = day
		var a := PI * 0.5 - TAU * (day / 7) / 52.0
		var R := 0.225 + 0.080 * (day % 7)
		node.transform = on * Transform3D(Basis.IDENTITY, Vector3(cos(a) * R, sin(a) * R, 0.045)))


# ------------------------------------------------------------------ the state bedchamber
static func _bed(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.bed", {
		"floor": {"key": "blk", "border": [[0.35, "laz"], [0.04, "silv"]]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 1.3, "laz"], [1.3, 1.36, "silv"], [1.36, 4.9, "da.nv"], [4.9, 4.96, "silv"], [4.96, 5.7, "ink.b"], [5.7, 99.0, "ta.#12162a"]],
		"frieze": {"ids": ["paradise"], "y": 5.0, "h": 0.66, "key": "ink.b", "gold": "silv"},
		"door": {"h": {"orders": [[0.07, -0.05, "silv"], [0.20, 0.05, "gn.nv"], [0.05, 0.05, "silv"]], "rev": "ta.#1a2c66"}},
		"at": {"sultan.plain": {"orders": [], "rev": "lw.#d6cfbf", "head": "flat"}},
		"wall": [{"what": "niche", "w": 0.8, "h": 1.7, "y": 1.6, "head": "cusp", "gap": 1.3, "orders": [[0.05, -0.03, "silv"]], "niche": {"back": "nstar", "deep": 0.12, "floor": "blk"}}],
		"corn": {"mould": "silv", "h": 0.24, "d": 0.16},
		"ceil": {"k": "dome", "r": 3.9, "soffit": "ta.nv", "ring": ["ta.nv", "ta.bl"], "edge": "silv", "tiers": 2, "hi": 0.26, "out": 0.18, "keys": ["vt.nv"], "gores": 24, "h": 3.4, "rib": "silv", "rw": 0.02, "eye": "silv", "eye_r": 0.22}},
		{"more": {2: [Bay.arch()]}, "win": {2: [{"x": -8.6, "y": 1.2, "w": 1.6, "h": 2.9, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.14, 0.05, "gn.nv"]], "rev": "ta.bl", "fill": "gl.cool", "fill_d": 0.36, "pic": true, "lamp": [Color(0.80, 0.90, 1.0), 0.8, 9.0, 0.6]}, {"x": 8.6, "y": 1.2, "w": 1.6, "h": 2.9, "head": "persian", "orders": [[0.05, -0.03, "silv"], [0.14, 0.05, "gn.nv"]], "rev": "ta.bl", "fill": "gl.river", "fill_d": 0.36, "pic": true, "lamp": [Color(0.80, 0.90, 1.0), 0.8, 9.0, 0.6]}]}})
	Sets.fill(z, r, ["lamp", "bloom:night", "books", "bird"], {"jar": "gz.nv", "trim": "silv", "s": 0.6})
	# the floor: water, drawn in two stones, parting round the hull
	_wake(k, Rooms.p3(r, 0, 0, 0))
	_mist(k, Rooms.p3(r, 0.2, 0.0, 0.2))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Rooms.p3(r, 0.2, 0.0, 0.2)))
	k.put(Craft.barge(k, true), Transform3D.IDENTITY)
	z.bed(Vector3(0, 0.90, -0.15), Vector3.BACK, {"state": true})
	k.put(Parts.bowl_lamp(k, 0.12, 0.34, "al.r", "brass"), Transform3D(Basis.IDENTITY, Craft.HOOK))
	k.sol_hull(PackedVector3Array([Vector3(-1.6, 0, -1.4), Vector3(1.6, 0, -1.4), Vector3(-1.6, 0, 1.4), Vector3(1.6, 0, 1.4), Vector3(0, 0, -2.9), Vector3(0, 0, 2.9), Vector3(-1.6, 1.0, -1.4), Vector3(1.6, 1.0, -1.4), Vector3(-1.6, 1.0, 1.4), Vector3(1.6, 1.0, 1.4), Vector3(0, 1.0, -2.9), Vector3(0, 1.0, 2.9)]))
	var at: Vector3 = (k.xf as Transform3D) * (Craft.HOOK - Vector3(0, 0.20, 0))
	k.pop()
	z.omni(at, WARM, 1.25, 9.0, {"shadow": true, "gi": 1.4, "fog": 0.9, "name": "Prow"})
	z.omni(Rooms.p3(r, 0.7, 2.7, 0.2), WARM, 0.62, 4.6, {"role": "eve", "by": 0.0, "gi": 0.6, "fog": 0.5, "spec": 0.0})      # (what the gauze holds of it)
	Bay.into(z)
	# the dome's stars: bits of glass let into it, one for each he had learnt the name of as a boy
	var c := Rooms.p3(r, 0, 6.4 + 0.52, 0)
	var star := _star(k)
	for s: Array in Bay.stars():
		var a: float = s[0]
		var t: float = s[1]
		var prof := v2(sin(t) * 3.9, cos(t) * 3.4)
		var n := Vector3(-cos(a) * sin(t) / 3.9, -cos(t) / 3.4, -sin(a) * sin(t) / 3.9).normalized()
		var p := c + Vector3(cos(a) * prof.x, prof.y, sin(a) * prof.x) * 0.982
		var size: float = s[2]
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
	p.plate("gl.spark", Cd.moved(Cd.outline("star", 2.0, 2.0, 8), v2(0, -1.0)), 0.0)
	return "glass_star"


## lines of white stone let into the black, a finger wide, parting round a hull that lies along x and closing again behind it: the floor is the water. Each is
## a little further from the last; where they come to the walls they go under them
static func _wake(k: Cd, c: Vector3) -> void:
	var room := Rect2(-11.55, 13.42, 23.1, 8.16)
	var g := 0.30
	for j in 40:
		for part in 2:      # (round the hull as far as the room goes; and what goes on out by the arch, under the wall, to the water: cd_bay.gd)
			var n := 160 if part == 0 else 96
			var a0 := 0.0 if part == 0 else PI * 0.5 - 0.42
			var a1 := TAU if part == 0 else PI * 0.5 + 0.42
			var out := PackedVector3Array()
			var ins := PackedVector3Array()
			for q in n + 1:
				var a := lerpf(a0, a1, float(q) / n)
				var wob := 0.045 * sin(a * 7.0 + j * 0.55) * minf(1.0, g * 0.5) + 0.09 * sin(a * 3.0 - j * 0.21) * minf(1.0, g * 0.25)
				var e := pow(pow(absf(cos(a)), 2.3) + pow(absf(sin(a)), 2.3), -1.0 / 2.3)
				var p := v2(c.x + cos(a) * (2.9 + g * 1.10 + wob) * e, c.z + sin(a) * (1.40 + g + wob) * e)
				var way := v2(cos(a) * 1.45, sin(a) * 2.9).normalized() * 0.0125
				var on := room.has_point(p) if part == 0 else Bay.under(p, Bay.C - 193.0, 22.06)
				if on:
					out.append(Vector3(p.x + way.x, 0.0035, p.y + way.y))
					ins.append(Vector3(p.x - way.x, 0.0035, p.y - way.y))
				if (not on or q == n) and out.size() > 0:
					if out.size() > 1:
						k.rule("cal", out, ins, -1.0)
					out = PackedVector3Array()
					ins = PackedVector3Array()
		g += 0.125 + 0.0042 * j


## what hangs over it: a hoop of silver on a cord from the dome's eye, and from the hoop, past a second one, muslin the colour of smoke down to the floor: two
## falls, one round the prow, one round the stern. On the long sides each is caught up in a band of velvet, and a cord goes from there to a knob on the rail
static func _mist(k: Cd, c: Vector3) -> void:
	var y1 := 8.3
	var y2 := 3.35
	var tie := 1.36
	const FAR := 0.90      # (where it is caught up, as an angle from the bed's length)
	k.tube("silv", PackedVector3Array([c + Vector3(0, y1, 0), c + Vector3(0, 10.2, 0)]), 0.010, 6)
	var hoop := func(rx: float, rz: float, y: float, r: float) -> void:
		var q := PackedVector3Array()
		for j in 97:
			var a := TAU * j / 96.0
			q.append(c + Vector3(cos(a) * rx, y, sin(a) * rz))
		k.tube("silv", q, r, 7)
	hoop.call(0.30, 0.30, y1, 0.016)
	hoop.call(3.30, 1.86, y2, 0.013)
	for j in 4:      # (the second is carried by four cords)
		var a := TAU * (j + 0.5) / 4.0
		k.tube("silv", PackedVector3Array([c + Vector3(cos(a) * 0.30, y1, sin(a) * 0.30), c + Vector3(cos(a) * 3.30, y2, sin(a) * 1.86)]), 0.004, 5)
	for s: float in [1.0, -1.0]:
		var mid := 0.0 if s > 0.0 else PI
		Parts.cloth(k, "gauz.sm", 9.0, 9.2, 336, 38, func(u: float, v: float) -> Vector3:
			var w := u * 2.0 - 1.0
			var aw := absf(w)
			var ps := w * 126.0 + 4.0 * sin(w * 7.0 + s) + 1.6 * sin(w * 19.0)      # (forty folds to a fall, no two of a width)
			if v < 0.46:      # from the one hoop to the other, hanging through a little
				var t := v / 0.46
				var sag := 0.42 * sin(PI * t) * (0.5 + 0.5 * t)
				var a := mid + w * 1.545
				var r := lerpf(0.010, 0.030, t) * sin(ps)
				return c + Vector3(cos(a) * (lerpf(0.30, 3.32, t) + r), lerpf(y1, y2, t) - sag, sin(a) * (lerpf(0.30, 1.88, t) + r))
			var t := (v - 0.46) / 0.54
			var y := lerpf(y2, 0.012, t)
			var g := pow(clampf((y2 - y) / (y2 - tie), 0.0, 1.0), 2.0)      # how much the band has to say here
			var down := smoothstep(0.0, 1.0, clampf((tie - y) / tie, 0.0, 1.0))
			var h := clampf((aw - 0.36) / 0.30, 0.0, 1.0)      # what is in it, and what is drawn toward it
			var caught := aw * 1.545
			if aw > 0.36:
				var x0 := 0.36 * 1.545
				caught = x0 + 1.545 * 0.30 * (h * h * h - 2.0 * h * h + h) + (FAR - x0) * (3.0 * h * h - 2.0 * h * h * h)
			caught += maxf(0.0, aw - 0.36) * 0.16 * down
			var a := mid + signf(w) * lerpf(aw * 1.545, caught, g)
			var held := g * smoothstep(0.0, 1.0, h)
			var loop := (0.034 + 0.034 * absf(sin(ps * 0.31 + 1.0))) * (1.0 + 1.1 * down)
			var out := sin(ps) * lerpf(lerpf(0.030, 0.052, t), loop, held)
			var along := cos(ps) * loop * held
			var way := lerpf(1.0, 0.955, held)
			var e := Vector3(cos(a), 0, sin(a) * 0.62).normalized()
			return c + Vector3(cos(a) * 3.32 * way, y, sin(a) * 1.88 * way) + e * out + Vector3(-e.z, 0, e.x) * along, true, true)
		for e: float in [-1.0, 1.0]:
			var a := mid + e * FAR
			var p := c + Vector3(cos(a) * 3.32 * 0.955, tie, sin(a) * 1.88 * 0.955)
			k.push(Transform3D(Basis(Vector3.RIGHT, 0.10 * e) * Basis(Vector3.BACK, 0.12 * s), p))
			k.lathe("vt.nv", PackedVector2Array([v2(0.066, -0.040), v2(0.080, -0.034), v2(0.084, 0.0), v2(0.080, 0.034), v2(0.066, 0.040)]), 22)
			for y: float in [-0.037, 0.037]:
				k.lathe("silv", PackedVector2Array([v2(0.073, y - 0.005), v2(0.081, y), v2(0.073, y + 0.005)]), 22)
			k.pop()
			var rail := c + Vector3(s * 2.15, 1.088 if s > 0.0 else 0.913, e * 1.051)
			var from := p + (rail - p) * Vector3(1, 0, 1).normalized() * 0.10
			var cord := PackedVector3Array()
			for j in 9:
				var t := j / 8.0
				cord.append(from.lerp(rail + Vector3(0, 0.040, 0), t) - Vector3(0, 0.045 * sin(PI * t), 0))
			k.tube("silv", cord, 0.0055, 6)
			k.ball("gilt.2", rail + Vector3(0, 0.040, 0), 0.026, 10, 1.0)
			Parts.tassel(k, "vt.nv", p + Vector3(0, -0.045, e * 0.080), 1.2)


# ------------------------------------------------------------------ the plain room
## whitewash, a cot, a bowl, a window on the kitchen garden. On no plan
static func _plain(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "sultan.plain", {
		"floor": {"key": "scrub"}, "bands": [[0.0, 99.0, "lw.#d6cfbf"]], "wall": [], "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.0, "w": 0.14, "h": 0.16, "board": "wd.#8d8168"},
		"door": {"h": {"orders": [], "rev": "lw.#d6cfbf", "head": "flat"}, "s": {"orders": [], "rev": "lw.#d6cfbf", "head": "flat"}}},
		{"win": {2: [{"x": 0.3, "y": 0.95, "w": 1.1, "h": 1.35, "head": "flat", "orders": [], "deep": 0.6, "rev": "lw.#d6cfbf", "open": true, "lamp": [DAY, 1.5, 7.0, 0.8]}]}})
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
	k.put(Parts.pillow(k, "mu.cm", 0.52, 0.34, 0.11), Transform3D(Basis(Vector3.UP, 0.10), Vector3(0.02, 0.47, 0.70)))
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
	k.put(Sets.slippers(k, "wo.#6b665b"), Transform3D(Basis(Vector3.UP, 0.1), Rooms.p3(r, 1.0, 0, 0.55)))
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
		"floor": {"key": "scrub"}, "bands": [[0.0, 0.14, "beam"], [0.14, 99.0, "cdr"]], "wall": [], "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.2, "w": 0.16, "h": 0.18, "board": "cdr"},
		"door": {"h": {"orders": [], "rev": "cdr", "head": "flat"}, "s": {"orders": [], "rev": "cdr", "head": "flat"}}},
		{"win": {1: [{"x": 0.0, "y": 1.2, "w": 0.8, "h": 1.2, "head": "flat", "orders": [], "deep": 0.6, "rev": "cdr", "fill": "thin", "fill_d": 0.4, "pic": false, "lamp": [DAY, 2.8, 7.0, 0.5]}]}})
	# two presses with an arm's length between them, and a sheet hung there to air: behind it is the door to the plain room, which nobody mentions
	Sets.shelves(z, r, 2, 0.35, 1.09, 2.3, ["cloth"], {"n": 5, "d": 0.55, "wood": "cdr"})
	Sets.shelves(z, r, 2, 2.11, 4.1, 2.3, ["cloth"], {"n": 5, "d": 0.55, "wood": "cdr"})
	Sets.on(z, r, 2, func(_L: float) -> void: _sheet(z, 1.60))
	Sets.on(z, r, 2, func(_L: float) -> void: _seven_days(k, -4.12, -0.56))
	Rooms.furnish(z, r, [["xanadu_common_table", 1.6, 0.2, 0.0], ["xanadu_common_stool", 0.2, 0.6, 0.0], ["xanadu_common_creel", 3.85, -1.75, 90.0], ["xanadu_bath_copper_tub", -3.0, -1.6, 90.0]])
	# what is on the table: one pile done, one half done, the iron on its brick
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 1.6, 0.80, 0.2)))
	k.put(Parts.folded(k, "mu.wh", 0.46, 0.38, 9, 0.026), Transform3D(Basis(Vector3.UP, 0.05), Vector3(-0.56, 0.0, -0.12)))
	k.put(Parts.folded(k, "mu.cm", 0.46, 0.38, 5, 0.026), Transform3D(Basis(Vector3.UP, -0.09), Vector3(-0.02, 0.0, -0.16)))
	Parts.cloth(k, "mu.wh", 0.9, 1.2, 14, 16, func(u: float, v: float) -> Vector3:      # (the one that is being done: over the edge of the table, and down)
		var over := maxf(0.0, v * 1.02 - 0.52)
		return Vector3(0.24 + u * 0.58, 0.006 + 0.003 * sin(u * 9.0 + v * 4.0) - over, -0.30 + minf(v * 1.02, 0.52) + minf(over, 0.012) + 0.262 + 0.010 * sin(u * 11.0) * minf(1.0, over * 5.0)), true, true)
	k.bx("brk", 0.52, 0.004, -0.36, 0.74, 0.044, -0.24, 0.004)
	k.push(Transform3D(Basis(Vector3.UP, 0.35), Vector3(0.63, 0.044, -0.30)))
	k.prism("fe", PackedVector2Array([v2(-0.075, -0.042), v2(0.035, -0.042), v2(0.095, 0.0), v2(0.035, 0.042), v2(-0.075, 0.042)]), 0.0, 0.042)
	k.tube("fe", PackedVector3Array([Vector3(-0.055, 0.040, 0), Vector3(-0.060, 0.090, 0)]), 0.006, 7)
	k.tube("fe", PackedVector3Array([Vector3(0.040, 0.040, 0), Vector3(0.045, 0.090, 0)]), 0.006, 7)
	k.tube("wal", PackedVector3Array([Vector3(-0.072, 0.092, 0), Vector3(0.057, 0.092, 0)]), 0.0125, 9, true)
	k.pop()
	k.pop()
	Sets.hung(z, r, "linen", 1.45, 0.10, 2.80, 0.55, 1.7, 6.0, {"s": 1.1, "role": {}, "gi": 1.6})
	Sets.arm(z, r, 3, 0.0, 1.9, 0.8, 5.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 1.5, 0), Vector3(9.0, 3.2, 5.2), {"box": true, "interior": true})


## seven bays from x0 to x1 along the wall, one for each day of the week, each painted inside in the colour of its day; a tongue of silk hangs out of every pile
static func _seven_days(k: Cd, x0: float, x1: float) -> void:
	const HUE := ["#1f3556", "#6a201c", "#1d4a3c", "#80601f", "#3d234a", "#12474f", "#6e3c26"]
	const H := 2.30
	const D := 0.52
	var w := (x1 - x0) / 7.0
	k.bx("cdr", x0 - 0.02, 0.0, 0.0, x1 + 0.02, 0.10, D - 0.02, 0.006, "n")
	k.bx("cdr", x0 - 0.05, H - 0.02, 0.0, x1 + 0.05, H + 0.03, D + 0.03, 0.008, "n")
	for i in 8:
		var x := x0 + w * i
		k.bx("cdr", x - 0.016, 0.10, 0.004, x + 0.016, H - 0.02, D, 0.004, "ntb")
	for i in 7:
		var x := x0 + w * (i + 0.5)
		k.plate("lq." + HUE[i], Cd.rect2(x - w * 0.5 + 0.016, 0.10, x + w * 0.5 - 0.016, H - 0.02), 0.012)
		for j in 5:
			var y := 0.10 + 0.436 * j
			if j > 0:
				k.bx("cdr", x - w * 0.5 + 0.016, y - 0.024, 0.012, x + w * 0.5 - 0.016, y, D - 0.012, 0.003, "new")
			var n := absi(hash([i, j, 7])) % 5
			if n == 0 and j != 2:      # (in the wash)
				continue
			var many: int = [5, 9, 11, 8, 10][n]
			var key: String = ["mu.wh", "mu.cm", "mu.wh", "mu.#d8d0bf"][(i * 3 + j) % 4]
			k.put(Parts.folded(k, key, 0.40, 0.38, many, 0.029), Transform3D(Basis(Vector3.UP, 0.03 * ((i + j) % 3 - 1)), Vector3(x, y + 0.001, 0.275)))
			k.bx("sk." + HUE[i], x - 0.022, y + 0.029 * many - 0.115, 0.474, x + 0.022, y + 0.029 * many - 0.018, 0.4775, 0.001)
	k.sol_box(x0 - 0.02, 0.0, 0.0, x1 + 0.02, H, D)


## the sheet between the two presses, at s along the wall it hangs before: drawn, or pushed to one side
static func _sheet(z: Node3D, s: float) -> void:
	var on: Transform3D = (z.k as Cd).xf * Transform3D(Basis.IDENTITY, Vector3(s, 0.02, 0.49))
	var both: Array[Node3D] = []
	for open: bool in [false, true]:
		var m := Cd.new()
		m.put(Parts.curtain(m, "ln.#8f8064", 1.02, 2.12, open), Transform3D.IDENTITY)
		var node: Node3D = z.mover("Sheet%d" % int(open), m, on)
		node.visible = not open
		both.append(node)
	z.use(on * Vector3(0.0, 1.2, 0.1), "Draw it aside", func() -> bool:
		both[0].visible = not both[0].visible
		both[1].visible = not both[0].visible
		z.host.call("sound", "cloth", z.transform * (on * Vector3(0.0, 1.2, 0.0)), 0.4)
		return true, {"reach": 2.2, "id": "sultan.sheet"})
