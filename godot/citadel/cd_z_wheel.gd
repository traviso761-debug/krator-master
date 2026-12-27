extends RefCounted
## THE WHEEL HOUSE (2026-12-24): the Sultan's own rooms for company. Eight rooms, each of one colour, about a white octagon whose floor is a black pool, kept
## so still that the dome of cells above hangs in it whole. A red cord comes down twenty-five metres from the crown to a gilt plumb a finger over the water.
## Round the wheel from the north, as the Order has them: gold (gifts), saffron (maps), green (tea), turquoise (opals), blue (dreams), violet (strings and
## swords), white (the physicians), crimson (robes and arms). Axes: the zone's own (0, 4.5, 193): x east, z south, floors at 0; the upper storey at 7.4 is
## cd_z_sultan.gd.
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
const SCREEN := 0.24       # how far the plaster screen of the Room of Strings and Swords stands before its wall
const WATER := -0.05
const FAR_BIT := 18         # (the Sunless Sea's layer: the two are never seen together)
const POOL := 4.35          # half the pool, flat to flat
const SAFFRON := "lw.#b99a4c"      # (the maps' room: the dyer's saffron, which is a yellow; the orange of the Orders' cloth burns red on a whole wall)
const ROUND := ["gr", "tq", "bl", "vi", "wh", "cr", "go", "sf"]      # by the octagon's sides, from the east round by the south


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_hub(z)
	_gold(z)
	_saffron(z)
	_green(z)
	_opal(z)
	_blue(z)
	_violet(z)
	_white(z)
	_crimson(z)
	z.bounce(Vector3(0.0, 3.3, 0.0), Vector3(45.6, 7.8, 45.6), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.0, 16.9, 0.0), Vector3(19.4, 21.4, 19.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(0.0, 0.05, -11.0), 180.0])


# ------------------------------------------------------------------ the still water
## the colour of one cell of the dome: over each of the eight doors its room's colour climbs into the night, a tongue that is drawn in white and gets narrower tier by
## tier until it is gone; between them the sky, lapis, and a gold cell here and there; round the crown three rings of gold
static func _star(t: int, a: float) -> String:
	if t >= 12:
		return "gn.go" if t % 2 == 0 else "gn.wh"
	var e := PI / 4
	var j := posmod(roundi(a / e), 8)
	var u := absf(wrapf(a - j * e, -PI, PI)) / (e * 0.5)      # (0 over the door, 1 half way to the next)
	var w := 1.06 - t * 0.098
	if u < w - 0.26:
		return "gn." + str(ROUND[j])
	if u < w:
		return "gn.go" if str(ROUND[j]) == "wh" else "gn.wh"
	if t % 3 == 2 and u > 0.95:
		return "gn.go"
	return "gn.bl" if t % 2 == 0 else "gn.nv"


static func _hub(z: Node3D) -> void:
	var own: Cd = z.k
	var w: Cd = z.mirrored(WATER, FAR_BIT)
	z.k = w      # (all of this room is seen twice)
	var k: Cd = w
	var r := Rooms.rec(z, "wheel.hub")
	var poly: PackedVector2Array = r["poly"]
	var at := {}
	var names := ["wheel.green", "wheel.opal", "wheel.blue", "wheel.violet", "wheel.white", "wheel.crimson", "wheel.gold", "wheel.saffron"]
	var more := {}
	for j in 8:
		var h: String = ROUND[j]
		at[names[j]] = {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "gn." + h], [0.05, 0.05, "gilt"]], "rev": "ta." + h}
		more[j] = [{"x": 0.0, "y": 8.5, "w": 4.2, "h": 4.1, "head": "persian", "deep": 0.75, "open": true, "orders": [[0.08, -0.05, "gilt"], [0.20, 0.05, "gn.wh"], [0.04, 0.04, "gilt"]], "rev": "ta.wh"}]
	var st := {"bands": [[0.0, 0.12, "blk"], [0.12, 1.62, "haft"], [1.62, 1.68, "gilt"], [1.68, 6.35, "ta.wh"], [6.35, 6.42, "gilt"], [6.42, 7.28, "ink.w"], [7.28, 7.35, "gilt"], [7.35, 99.0, "gn.wh"]],
		"wall_h": 13.5, "at": at, "frieze": {"ids": ["miracle"], "y": 6.46, "h": 0.78, "key": "ink.w"}}
	Rooms.walls(z, r, st, {"more": more})
	Rooms.dome_over(z, poly, 13.5, {"r": 6.6, "soffit": "ta.wh", "ring": ["gn.tq", "gn.wh", "gn.bl", "gn.nv"], "tiers": 4, "hi": 0.62, "out": 0.35, "cells": 40, "drum": 2.6, "dkey": "gn.nv", "glass": ["gl.oros"], "panes": 16, "h": 8.2,
		"cells_dome": ["gn.nv"], "dtiers": 15, "dcells": 64, "hue": _star, "eye": "gilt", "eye_r": 0.55, "cells_far": 0.0})
	# a balustrade in each of the eight windows of the ring
	for j in 8:
		var a := poly[j]
		var b := poly[(j + 1) % 8]
		var m := (a + b) * 0.5
		var d := (b - a).normalized()
		k.parapet("cal", "ja.w", PackedVector3Array([Vector3(m.x - d.x * 2.02, 8.5, m.y - d.y * 2.02) * Vector3(1.04, 1, 1.04), Vector3(m.x + d.x * 2.02, 8.5, m.y + d.y * 2.02) * Vector3(1.04, 1, 1.04)]), 0.62, {"gold": "gilt", "bay": 1.4, "solid": false})
	# the cord, and the plumb at its end
	k.tube("vt.cr", PackedVector3Array([Vector3(0, 0.40, 0), Vector3(0, 26.5, 0)]), 0.011, 6)
	k.lathe("gilt", PackedVector2Array([v2(0.0, 0.03), v2(0.035, 0.13), v2(0.055, 0.22), v2(0.045, 0.30), v2(0.02, 0.34), v2(0.028, 0.37), v2(0.0, 0.41)]), 20)
	# light: the drum's sixteen windows by day, the ring's lamps and a row of flames at the water by night
	var sky: Light3D = z.area(Vector3(0, 18.4, 0), Vector3(0, -1, 0), 9.0, 9.0, DAY, 0.20, 26.0, {"role": "day", "gi": 0.75, "fog": 0.5, "spec": 0.5, "name": "Drum"})
	z.lamp_under(sky, WATER, FAR_BIT)
	var up: Light3D = z.area(Vector3(0, 15.0, 0), Vector3(0, 1, 0), 9.0, 9.0, DAY, 0.13, 16.0, {"role": "day", "gi": 0.35, "fog": 0.0, "spec": 0.0, "name": "DrumUp"})
	z.lamp_under(up, WATER, FAR_BIT)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var p := Vector3(cos(a), 0, sin(a)) * 5.55
		k.put(Parts.stand_lamp(k, 0.42, "g.oil", "gilt"), Transform3D(Basis.IDENTITY, p))
		if j % 2 == 0:
			z.lamp_under(z.omni(p + Vector3(0, 0.62, 0), WARM, 1.1, 9.0, {"role": "eve", "by": 0.35, "gi": 1.4, "fog": 0.7, "name": "Rim%d" % j}), WATER, FAR_BIT)
	z.k = own
	k = own
	# (the eight rooms are not drawn a second time: in the water their doorways had the sky in them. So behind each arch hangs a cloth of the room's own colour, in the water only)
	var dusk := Cd.new()
	for j in 8:
		var a := poly[j]
		var b := poly[(j + 1) % 8]
		var m := (a + b) * 0.5
		var s := (b - a).normalized() * 1.7
		var c := m + m.normalized() * 2.6
		dusk.quad("vt." + str(ROUND[j]), Vector3(c.x - s.x, 0.0, c.y - s.y), Vector3(c.x + s.x, 0.0, c.y + s.y), Vector3(c.x + s.x, 4.6, c.y + s.y), Vector3(c.x - s.x, 4.6, c.y - s.y), Vector3(-m.x, 0.0, -m.y).normalized())
	for q: Node in (z.mover("Dusk", dusk, Transform3D(Basis.from_scale(Vector3(1, -1, 1)), Vector3(0, 2.0 * WATER, 0))) as Node3D).get_children():
		(q as VisualInstance3D).layers = 1 << FAR_BIT
	# the floor is not under itself: white, a line of colour from each room to the water
	var turn := -PI / 8      # (so that a ring's corners answer the room's, one by one)
	var rim := Cd.ring(8, POOL / cos(PI / 8), Vector2.ZERO, turn)
	var lip := Cd.ring(8, (POOL + 0.30) / cos(PI / 8), Vector2.ZERO, turn)
	var lip2 := Cd.ring(8, (POOL + 0.34) / cos(PI / 8), Vector2.ZERO, turn)
	var out := Cd.inset(poly, 0.34)
	k.band("blk", poly, out, 0.0)
	k.band("cal", out, lip2, 0.0)
	k.band("brass", lip2, lip, 0.0)
	k.band("blk", lip, rim, 0.0)
	for j in 8:
		var a := (poly[j] + poly[(j + 1) % 8]) * 0.5
		var d := a.normalized()
		var n := v2(-d.y, d.x) * 0.09
		var p := PackedVector2Array([a * 0.958 - n, a * 0.958 + n, d * (POOL + 0.36) + n, d * (POOL + 0.36) - n])
		k.flat("mb." + str(ROUND[j]), p, 0.0025)
		k.flat("brass", PackedVector2Array([a * 0.958 - n * 1.25, a * 0.958 + n * 1.25, d * (POOL + 0.36) + n * 1.25, d * (POOL + 0.36) - n * 1.25]), 0.0015)
	for j in 8:
		k.quad("blk", Vector3(rim[j].x, 0.0, rim[j].y), Vector3(rim[(j + 1) % 8].x, 0.0, rim[(j + 1) % 8].y), Vector3(rim[(j + 1) % 8].x, -0.5, rim[(j + 1) % 8].y), Vector3(rim[j].x, -0.5, rim[j].y), Vector3(-(rim[j].x + rim[(j + 1) % 8].x), 0, -(rim[j].y + rim[(j + 1) % 8].y)).normalized())
	k.flat("wa.still", rim, WATER)
	for q: PackedVector2Array in Rooms.cut(poly, [rim]):
		k.sol_floor(q, 0.0)
	k.sol_floor(rim, -0.42)
	z.probe(Vector3(0, 6.6, 0), Vector3(17.0, 13.4, 17.0), {"box": true, "interior": true, "off": Vector3(0, -3.0, 6.0)})
	z.probe(Vector3(0, 20.2, 0), Vector3(14.0, 13.6, 14.0), {"box": true, "interior": true})
	z.thing({"id": "wheel.water", "p": Vector3(0, 0.1, -4.0), "kind": "look", "reach": 3.6})
	z.thing({"id": "wheel.plumb", "p": Vector3(0, 0.6, 0), "kind": "look", "reach": 5.4})


# ------------------------------------------------------------------ gold: gifts, and a miracle of rare device
static func _gold(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.gold", {
		"floor": {"key": "blk", "border": [[0.30, "mb.go"], [0.04, "brass"]], "pic": ["fi.starb", 6.0, 6.0, "star"]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.9, "gn.go"], [0.9, 0.98, "gilt"], [0.98, 4.5, "gilt.2"], [4.5, 5.2, "ink.k"], [5.2, 99.0, "gn.go"]],
		"frieze": {"ids": ["miracle", "sunny"], "y": 4.53, "h": 0.64, "key": "ink.k"},
		"door": {"g": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "mi.g"], [0.06, 0.06, "gilt"]], "rev": "ta.go"}, "h": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "mi.g"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}},
		"wall": [{"what": "niche", "w": 1.05, "h": 2.6, "y": 1.15, "head": "ogee", "gap": 0.45, "orders": [[0.06, -0.03, "gilt"], [0.12, 0.05, "lq.cr"]], "niche": {"back": "vt.cr", "hood": ["gilt", "lq.cr"], "edge": "gilt", "deep": 0.42, "tiers": 4, "cells": 5, "floor": "blk"}}],
		"corn": {"honey": ["gilt.2", "gn.go", "gilt"], "edge": "gilt", "tiers": 3, "wide": 0.42, "hi": 0.30, "out": 0.20},
		"ceil": {"k": "coffer", "keys": ["lq.cr", "gilt", "mi.g", "gilt"], "cell": 1.5, "deep": 0.36}})
	Sets.fill(z, r, ["plate", "wheel", "jars", "plate", "bird"], {})
	# the tree of birds, under a glass, by itself
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -4.6, 0, -3.7)))
	k.prism("blk", Cd.ring(8, 1.15, Vector2.ZERO, PI / 8), 0.0, 0.42)
	k.band("gilt", Cd.ring(8, 1.16, Vector2.ZERO, PI / 8), Cd.ring(8, 1.05, Vector2.ZERO, PI / 8), 0.423)
	k.put(tree_of_birds(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0)))
	k.sol_cyl(Vector3.ZERO, 1.1, 2.6)
	k.pop()
	z.omni(Rooms.p3(r, -4.0, 2.9, -2.6), WARM, 0.8, 4.5, {"gi": 1.0, "spec": 1.0})
	Rooms.furnish(z, r, [["yuni_order_globe_stand", 4.5, -3.6, 200.0], ["xanadu_court_gift_display", -6.3, 3.0, 90.0], ["xanadu_court_gift_display", 6.3, 3.3, -90.0], ["xanadu_common_ancient_clock", 4.6, 4.9, -150.0],
		["lizardmen_court_egg_cradle", -4.4, 5.0, 150.0], ["islander_hikau_ancestor_shrine_cabinet", -2.7, -5.7, 0.0], ["timpar_totem_house_post", 2.8, -5.6, 0.0], ["iziz_court_harp", 5.9, -0.3, -90.0], ["lizardmen_court_village_model_plinth", 2.2, 1.9, 30.0],
		["xanadu_court_dome_model", -2.4, 2.2, 10.0, 0.80], ["eternian_common_mask_shelf", 2.9, 5.95, 180.0]])
	k.sb("lq.cr", Rooms.p3(r, -2.4, 0, 2.2).x - 0.34, 0.0, Rooms.p3(r, -2.4, 0, 2.2).z - 0.34, Rooms.p3(r, -2.4, 0, 2.2).x + 0.34, 0.80, Rooms.p3(r, -2.4, 0, 2.2).z + 0.34, 0.02)
	Sets.hung(z, r, "wheel", 0.0, 0.0, 6.7, 2.7, 1.9, 9.0, {"r": 1.1, "n": 20, "shadow": true, "role": {}})
	for q: Array in [[0, -4.2], [0, 4.2], [2, -4.4], [2, 4.4]]:
		Sets.arm(z, r, q[0], q[1], 2.35, 0.45, 4.5, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(14.2, 6.8, 12.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, 1.0)})
	z.thing({"id": "wheel.tree", "p": Rooms.p3(r, -4.6, 1.8, -3.7), "kind": "use", "reach": 2.6})
	z.thing({"id": "wheel.globe", "p": Rooms.p3(r, 4.5, 1.8, -3.6), "kind": "look", "reach": 2.8})
	z.thing({"id": "wheel.egg", "p": Rooms.p3(r, -4.4, 0.6, 5.0), "kind": "look"})
	z.thing({"id": "wheel.clock", "p": Rooms.p3(r, 4.6, 1.2, 4.9), "kind": "look"})


## a golden tree with twenty enamel birds: it stands 2.4 m
static func tree_of_birds(k: Cd) -> String:
	if k.has_part("tree_of_birds"):
		return "tree_of_birds"
	var hues := ["cr", "tq", "bl", "vi", "em", "or", "wh", "sf"]
	var bird := {}
	var p := k.piece("tree_of_birds")
	for h: String in hues:
		bird[h] = Sets.bird(k, "gz." + h, "gilt")
	p.lathe("gilt", PackedVector2Array([v2(0.42, 0.0), v2(0.36, 0.05), v2(0.16, 0.10), v2(0.08, 0.22)]), 24)
	p.tube("gilt", PackedVector3Array([Vector3(0, 0.1, 0), Vector3(0.03, 0.6, 0.02), Vector3(-0.02, 1.1, 0.0), Vector3(0.02, 1.6, -0.02), Vector3(0, 2.15, 0)]), [0.085, 0.065, 0.055, 0.04, 0.012], 12, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	var n := 0
	for tier in 5:
		var m: int = [7, 6, 6, 5, 3][tier]
		for j in m:
			var a := TAU * (j + 0.5 * (tier % 2)) / m + rng.randf_range(-0.12, 0.12)
			var y0 := 0.75 + 0.30 * tier
			var L: float = [0.86, 0.80, 0.66, 0.48, 0.28][tier] * rng.randf_range(0.92, 1.08)
			var d := Vector3(cos(a), 0, sin(a))
			var pts := PackedVector3Array()
			for q in 6:
				var t := q / 5.0
				pts.append(Vector3(0, y0, 0) + d * L * t + Vector3(0, 0.34 * t * (1.25 - 0.75 * t), 0))
			p.tube("gilt", pts, [0.028, 0.022, 0.017, 0.013, 0.010, 0.006], 7, true)
			for q in 9:      # leaves of beaten gold
				var t := 0.32 + 0.68 * q / 8.0
				var c := pts[int(t * 4.99)].lerp(pts[mini(5, int(t * 4.99) + 1)], fposmod(t * 4.99, 1.0))
				var s := 1.0 if q % 2 == 0 else -1.0
				var side := d.cross(Vector3.UP) * s
				var tip := c + side * 0.10 + d * 0.05 + Vector3(0, -0.035, 0)
				var mid := (c + tip) * 0.5
				var wv := d * 0.032
				p.face("gilt", PackedVector3Array([c, mid + wv, tip, mid - wv]), Vector3.UP)
				p.face("gilt", PackedVector3Array([c, mid - wv, tip, mid + wv]), Vector3.DOWN)
			if (j + tier) % 3 != 2:
				var h: String = hues[n % 8]
				n += 1
				p.put_flat(bird[h], Transform3D(Basis(Vector3.UP, -a + rng.randf_range(0.6, 2.4)), pts[4] + Vector3(0, 0.012, 0)), k)
	p.put_flat(bird["cr"], Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), Vector3(0, 2.14, 0)), k)
	return "tree_of_birds"


# ------------------------------------------------------------------ saffron: maps and chronicles; the stair of state
static func _saffron(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.saffron", {
		"floor": {"key": "plank", "border": [[0.32, "maho"], [0.04, "brass"]]},
		"bands": [[0.0, 0.2, "maho"], [0.2, 2.5, "oak"], [2.5, 2.6, "gilt"], [2.6, 4.6, SAFFRON], [4.6, 5.3, "ink.k"], [5.3, 99.0, SAFFRON]],
		"frieze": {"ids": ["ancestral"], "y": 4.63, "h": 0.64, "key": "ink.k"},
		"wall": [], "corn": {"steps": ["wd.#27505a", "lq.cr"], "n": 3, "dx": 0.13, "dy": 0.14, "gold": "gilt"},
		"ceil": {"k": "beams", "beam": "wd.#27505a", "bracket": "lq.cr", "gap": 1.1, "board": "gceil", "wells": [Cd.rect2(20.25, -20.35, 22.0, -13.2)]}})
	# the stair of state: along the north wall, a landing, along the east wall
	var o := {"key": "mb.go", "nose": "gilt", "open": true, "soffit": "oak", "line": "gilt", "rail": "gilt"}
	var a := o.duplicate()
	a["sides"] = [-1.0]
	var b := o.duplicate()
	b["sides"] = [-1.0]
	Sets.flight(z, Vector3(20.3, 3.7, -21.12), v2(-1, 0), 1.7, 3.7, 7.04, a)
	k.sb("mb.go", 20.3, 3.42, -21.97, 21.97, 3.7, -20.3, 0.0)
	Sets.flight(z, Vector3(21.12, 7.4, -13.26), v2(0, -1), 1.7, 3.7, 7.04, b)
	for q: Array in [[20.38, -20.38, 3.42]]:
		k.put(k.column("flute", q[2], 0.13, {"key": "mb.go", "gold": "gilt", "name": "st_state"}), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
	# the wall of drawers, the table, the world on the floor
	Sets.shelves(z, r, 2, -5.4, 5.4, 2.4, ["scrolls", "books", "scrolls"], {"d": 0.42, "n": 5, "wood": "wal"})
	Sets.carpet(z, r, "rg.river", 5.0, 7.2, -1.6, 0.8, 90.0, "rp.sf")
	Rooms.furnish(z, r, [["xanadu_court_map_table", -1.2, 0.4, 90.0], ["xanadu_war_march_map_table", 2.6, 3.0, 20.0], ["xanadu_court_astrolabe", -4.9, -3.4, 40.0], ["xanadu_court_rehal", -4.4, 3.6, 200.0], ["xanadu_common_scroll_rack", -6.2, -2.4, 90.0],
		["xanadu_court_armillary", 2.7, -2.7, 0.0], ["xanadu_common_stool", 1.0, 1.4, 0.0], ["xanadu_common_stool", -1.4, -2.1, 30.0], ["xanadu_book_lectern", -5.4, 0.8, 90.0]])
	Sets.hung(z, r, "wheel", -1.2, 0.4, 6.6, 2.7, 2.0, 9.0, {"r": 1.0, "n": 16, "shadow": true, "role": {}})
	Sets.hung(z, r, "glass", 4.4, -5.9, 6.4, 1.0, 0.9, 6.0, {"role": {}, "s": 0.8})
	Sets.arm(z, r, 4, 0.0, 2.9, 0.5, 5.0, {"role": {}})
	z.omni(Vector3(18.6, 1.6, -12.4), WARM, 0.5, 5.0, {"gi": 1.0})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(-1.0, -1.0, 1.0)})
	# the vale on the table, its north to the north: a sheet that has been folded, under four weights; and a pencil
	k.push(Transform3D(Basis(Vector3.UP, 0.05), Rooms.p3(r, -1.02, 0.9535, 1.06)))
	k.piece_of("pi.vale", Vector3(-0.55, 0.0, 0.396), Vector3(0.55, 0.0, 0.396), Vector3(0.55, 0.0, -0.396), Vector3(-0.55, 0.0, -0.396), Rect2(0, 0, 1, 1))
	for q: Vector2 in [v2(-0.50, -0.35), v2(0.49, -0.34), v2(0.50, 0.35), v2(-0.49, 0.36)]:
		k.lathe_at("bron", q, PackedVector2Array([v2(0.030, 0.0), v2(0.034, 0.006), v2(0.030, 0.016), v2(0.012, 0.022), v2(0.012, 0.030), v2(0.0, 0.034)]), 18)
	k.tube("wal.p", PackedVector3Array([Vector3(0.12, 0.0042, -0.27), Vector3(0.255, 0.0042, -0.215)]), 0.0038, 6, true)
	k.pop()
	z.thing({"id": "wheel.maps", "p": Rooms.p3(r, -1.02, 0.97, 1.10), "kind": "read", "reach": 2.6})
	z.thing({"id": "wheel.rehal", "p": Rooms.p3(r, -4.4, 0.7, 3.6), "kind": "read"})


# ------------------------------------------------------------------ green: tea
static func _green(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.green", {
		"floor": {"key": "serp", "border": [[0.35, "basp"], [0.03, "brass"]]},
		"bands": [[0.0, 0.2, "basp"], [0.2, 1.5, "jad"], [1.5, 1.56, "gilt.2"], [1.56, 4.9, "ta.dg"], [4.9, 4.94, "gilt.2"], [4.94, 99.0, "ta.#1a2a1c"]],
		"door": {"h": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.gr"], [0.06, 0.06, "gilt"]], "rev": "ta.gr"}, "g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.gr"], [0.06, 0.06, "gilt"]], "rev": "ta.gr"}},
		"wall": [], "ceil": {"k": "flat", "key": "goldk"}},      # (old leaf, brown with a century of steam)
		{"win": {1: [{"x": -4.5, "y": 0.9, "w": 2.2, "h": 3.9, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gn.gr"], [0.05, 0.05, "gilt"]], "rev": "ta.gr", "fill": "gl.tree", "fill_d": 0.4, "pic": true, "lamp": [Color(0.94, 1.0, 0.84), 1.7, 11.0, 0.6]},
			{"x": 4.5, "y": 0.9, "w": 2.2, "h": 3.9, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gn.gr"], [0.05, 0.05, "gilt"]], "rev": "ta.gr", "fill": "gl.river", "fill_d": 0.4, "pic": true, "lamp": [Color(0.94, 1.0, 0.84), 1.7, 11.0, 0.6]}]}})
	# an arbour indoors: a trellis of cane from the wall's foot over the ceiling, vines grown through it, frosted panes behind
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for j in 9:
		var x := 9.75 + 12.0 * j / 8.0
		var arc := PackedVector3Array()
		for q in 15:
			var t := PI * q / 14.0
			arc.append(Vector3(x, 3.9 + 2.15 * sin(t), -6.55 * cos(t)))
		arc.insert(0, Vector3(x, 1.6, -6.72))
		arc.append(Vector3(x, 1.6, 6.72))
		k.tube("bamb", arc, 0.035, 8)
	for j in 13:
		var t := PI * (j + 0.5) / 13.0
		k.tube("bamb", PackedVector3Array([Vector3(9.55, 3.9 + 2.13 * sin(t), -6.5 * cos(t)), Vector3(21.95, 3.9 + 2.13 * sin(t), -6.5 * cos(t))]), 0.022, 6)
	for s: float in [-1.0, 1.0]:      # (down the walls they hang from the canes: what creeps on the ground hung in the air here, in mats)
		for j in 11:
			for q in 3:
				z.grow().put(["curtain", "curtain2"][(j + q) % 2], Vector3(10.0 + 11.6 * (j + rng.randf()) / 11.0, 3.9 - 0.95 * q + rng.randf_range(-0.25, 0.1), s * 6.60), INF, rng.randf_range(0.45, 0.85) * (1.0 - 0.12 * q))
	for j in 64:
		var t := PI * rng.randf_range(0.10, 0.90)
		z.grow().put(["curtain", "curtain2", "jadeplant"][j % 3], Vector3(9.9 + 11.8 * rng.randf(), 3.86 + 2.1 * sin(t), -6.4 * cos(t)), INF, rng.randf_range(0.5, 0.9))
	for q: Array in [[12.4, 0.0], [18.9, 0.0]]:      # lamps along the trellis's crown throw their light up on a painted sky (there is another floor over it)
		z.area(Vector3(q[0], 5.55, q[1]), Vector3(0, 1, 0), 5.6, 7.0, Color(1.0, 0.90, 0.66), 0.20, 5.0, {"gi": 1.1, "fog": 0.0, "spec": 0.0})
		z.area(Vector3(q[0], 5.9, q[1]), Vector3(0, -1, 0), 5.6, 7.0, Color(0.95, 1.0, 0.80), 0.42, 8.0, {"gi": 1.0, "fog": 0.7, "spec": 0.3})
	# four platforms of jade and matting; the copper and the long table between them
	for q: Array in [[11.9, -4.3], [19.2, -4.3], [11.9, 4.3], [19.2, 4.3]]:
		k.sb("wal", q[0] - 1.9, 0.0, q[1] - 1.7, q[0] + 1.9, 0.28, q[1] + 1.7, 0.02)
		k.bx("gilt.2", q[0] - 1.91, 0.24, q[1] - 1.71, q[0] + 1.91, 0.265, q[1] + 1.71, 0.0, "tb")
		k.bx("plait", q[0] - 1.75, 0.28, q[1] - 1.55, q[0] + 1.75, 0.30, q[1] + 1.55, 0.0, "b")
		var r2 := {"c": v2(q[0], q[1]), "y": 0.30}
		Sets.tray(z, r2, 0.0, 0.0, ["sweets", "nuts"], {"r": 0.5, "h": 0.30, "key": "copr", "ewer": true, "cups": 4, "plate": "gz.em"})
		Sets.round_seats(z, r2, 0.0, 0.0, 1.05, 4, ["vt.dg", "da.#6d6233", "vt.#3b3a22", "vt.dg"], 0.8)
	Rooms.furnish(z, r, [["xanadu_common_tea_copper", 0.0, -2.0, 180.0], ["xanadu_trade_tea_tasting_table", 0.0, 1.3, 0.0], ["xanadu_common_stool", -0.9, 2.3, 0.0], ["xanadu_common_stool", 0.9, 2.3, 0.0],
		["xanadu_court_card_cabinet", -3.7, -6.55, 0.0], ["xanadu_court_card_cabinet", 3.7, -6.55, 0.0], ["xanadu_court_wall_fountain", 0.0, -6.7, 0.0]], {"lacquer": "wal", "stone": "serp", "tile": "jad", "ceramic": "jad"})
	Sets.shelves(z, r, 2, -5.6, -0.9, 2.2, ["tea", "jars", "tea"], {"n": 4, "wood": "lq.dg"})
	Sets.shelves(z, r, 2, 0.9, 5.6, 2.2, ["tea", "tea", "jars"], {"n": 4, "wood": "lq.dg"})
	for q: Array in [[-3.0, 0.0], [3.2, 0.0]]:
		Sets.hung(z, r, "glass", q[0], q[1], 6.0, 2.9, 1.1, 8.0, {"col": Color(1.0, 0.82, 0.52), "shadow": q[0] < 0.0})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(12.7, 6.8, 14.2), {"box": true, "interior": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "wheel.tea", "p": Rooms.p3(r, 0.0, 1.0, 1.3), "kind": "use"})
	z.thing({"id": "wheel.vines", "p": Rooms.p3(r, 2.6, 2.0, -6.4), "kind": "look"})


# ------------------------------------------------------------------ turquoise: opals
static func _opal(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.opal", {
		"floor": {"key": "cal", "border": [[0.32, "amaz"], [0.04, "brass"]], "pic": ["fi.wave", 6.4, 6.4, "round"]},
		"bands": [[0.0, 0.18, "amaz"], [0.18, 1.1, "gz.tq"], [1.1, 1.17, "gilt"], [1.17, 3.76, "mtur"], [3.76, 3.82, "gilt"], [3.82, 4.40, "ink.w"], [4.40, 99.0, "ta.tq"]], "wall_h": 4.95,
		"frieze": {"ids": ["sea"], "y": 3.84, "h": 0.54, "key": "ink.w"},
		"door": {"g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "opal"], [0.06, 0.06, "gilt"]], "rev": "ta.tq"}},
		"wall": [{"what": "niche", "w": 0.74, "h": 1.5, "y": 1.45, "head": "persian", "gap": 0.42, "orders": [[0.05, -0.03, "gilt"], [0.10, 0.04, "gz.wh"]], "niche": {"back": "vt.bk", "hood": ["gz.tq", "gz.wh"], "edge": "gilt", "deep": 0.32, "tiers": 3, "cells": 5, "floor": "blk"}}],
		"corn": {"honey": ["gz.wh", "gz.tq", "opal"], "edge": "gilt", "tiers": 2, "wide": 0.40, "hi": 0.26, "out": 0.19},
		"ceil": {"k": "dome", "r": 3.7, "soffit": "ta.tq", "ring": ["opal", "gz.tq"], "tiers": 2, "hi": 0.24, "out": 0.2, "keys": ["opal"], "gores": 16, "lobe": 0.05, "h": 1.4, "rib": "gilt", "eye": "gilt", "eye_r": 0.35}},
		{"win": {3: [{"x": 0.0, "y": 0.6, "w": 2.3, "h": 2.85, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gz.tq"], [0.05, 0.05, "gilt"]], "rev": "gz.wh", "fill": "gl.river", "fill_d": 0.4, "pic": true, "lamp": [DAY, 1.5, 11.0, 0.6]}]}})
	# a stone in each niche, on black velvet, its own small light over it
	Sets.niches(z, r, func(j: int, u: Dictionary) -> void:
		var w: float = u["w"]
		k.prism("vt.bk", Cd.ring(8, w * 0.26, v2(0, -0.14), PI / 8), 0.0, 0.10)
		k.push(Transform3D(Basis(Vector3.UP, j * 0.7), Vector3(0, 0.10, -0.14)))
		gem(k, 0.11 + 0.03 * (j % 3), j)
		k.pop()
		if j % 2 == 0:
			z.omni((k.xf as Transform3D) * Vector3(0, float(u["h"]) * 0.66, -0.02), Color(1.0, 0.95, 0.86), 0.35, 1.8, {"spec": 2.0, "fog": 0.0, "nogi": true}))
	# the great one: the Sultan's fifth of the best year there has been
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 0, 0, 0)))
	k.prism("blk", Cd.ring(8, 1.0, Vector2.ZERO, PI / 8), 0.0, 0.18)
	k.prism("gz.nv", Cd.ring(8, 0.80, Vector2.ZERO, PI / 8), 0.18, 0.34)
	k.lathe("gilt", PackedVector2Array([v2(0.42, 0.34), v2(0.30, 0.42), v2(0.16, 0.55), v2(0.14, 0.95), v2(0.24, 1.06), v2(0.40, 1.12), v2(0.40, 1.16), v2(0.0, 1.13)]), 32)
	for j in 8:
		var a := TAU * j / 8.0
		k.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.38, 1.13, sin(a) * 0.38), Vector3(cos(a) * 0.45, 1.30, sin(a) * 0.45), Vector3(cos(a) * 0.40, 1.44, sin(a) * 0.40)]), [0.022, 0.016, 0.006], 6, true)
	k.push(Transform3D(Basis(Vector3(0.2, 1, 0.1).normalized(), 0.6), Vector3(0, 1.52, 0)))
	gem(k, 0.44, 7)
	k.pop()
	k.sol_cyl(Vector3.ZERO, 0.95, 2.0)
	k.pop()
	z.spot(Rooms.p3(r, 0.9, 6.1, 0.9), Rooms.p3(r, 0, 1.5, 0), Color(1.0, 0.95, 0.86), 9.0, 7.0, 14.0, {"shadow": true, "size": 0.05, "fog": 1.2, "spec": 2.0, "gi": 1.0})
	Rooms.furnish(z, r, [["xanadu_expat_sample_vitrine_cabinet", 4.9, -5.9, 0.0], ["xanadu_guild_goldsmith_display_case", 6.1, -2.8, -90.0], ["xanadu_guild_goldsmith_display_case", 6.1, 1.4, -90.0], ["xanadu_assay_weighing_table", -4.2, 5.2, 150.0], ["xanadu_lens_bench", 4.4, 5.6, 200.0],
		["xanadu_common_bench", -1.8, 5.9, 180.0], ["xanadu_common_bench", 1.6, 5.9, 180.0]], {})
	Sets.hung(z, r, "star", -3.4, 3.2, 6.4, 2.2, 0.8, 6.5, {"r": 0.30})
	Sets.hung(z, r, "star", 3.4, -3.2, 6.4, 2.2, 0.8, 6.5, {"r": 0.30})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, 2.0)})
	z.thing({"id": "wheel.opal", "p": Rooms.p3(r, 0, 1.5, 0), "kind": "look", "reach": 2.6})
	z.thing({"id": "wheel.fifth", "p": Rooms.p3(r, -4.2, 0.9, 5.2), "kind": "read"})


## a stone r across, uncut on one side and polished on the other
static func gem(k: Cd, r: float, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + seed_
	var rows: Array = []
	for i in 9:
		var row := PackedVector3Array()
		var t := PI * i / 8.0
		for j in 17:
			var a := TAU * (j % 16) / 16.0
			var q := r * (1.0 + 0.10 * sin(a * 2.0 + seed_) * sin(t) + 0.07 * cos(a * 3.0 - t * 2.0 + seed_ * 1.7))
			row.append(Vector3(cos(a) * sin(t) * q, cos(t) * q * 0.80 + r * 0.62, sin(a) * sin(t) * q))
		rows.append(row)
	k.sheet("opal", rows, false, 1.0)


# ------------------------------------------------------------------ blue: dreams
const COTS := [0.0, 42.0, 138.0, 180.0, 222.0, 318.0]      # how the couches lie round the lamp (tools/places.py has them too)


static func _blue(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.blue", {
		"floor": {"key": "rp.nv", "border": [[0.35, "laz"], [0.04, "silv"]]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.28, "silv"], [0.28, 4.06, "vt.nv"], [4.06, 4.14, "silv"], [4.14, 99.0, "ta.nv"]], "wall_h": 4.6, "at": {"wheel.hub": {"h": 4.05}},
		"door": {"g": {"orders": [[0.08, -0.05, "silv"], [0.24, 0.05, "gn.bl"], [0.06, 0.06, "silv"]], "rev": "ta.bl"}, "h": {"orders": [[0.08, -0.05, "silv"], [0.24, 0.05, "gn.bl"], [0.06, 0.06, "silv"]], "rev": "ta.bl"}},
		"wall": [{"what": "niche", "w": 0.9, "h": 2.3, "y": 0.9, "head": "cusp", "gap": 0.9, "orders": [[0.05, -0.03, "silv"]], "niche": {"back": "nstar", "deep": 0.36, "floor": "blk"}}],
		"corn": {"mould": "silv", "h": 0.24, "d": 0.16},
		"ceil": {"k": "dome", "r": 5.0, "soffit": "ta.nv", "ring": ["ta.bl", "ta.nv"], "edge": "silv", "tiers": 2, "hi": 0.26, "out": 0.2, "keys": ["nstar"], "gores": 12, "h": 1.75, "rib": "silv", "rw": 0.05, "eye": "silv", "eye_r": 0.3}})
	Sets.fill(z, r, ["lamp", "books", "bloom:night"], {"light": [Color(0.60, 0.72, 1.0), 0.35, 3.0], "jar": "gz.nv", "trim": "silv", "s": 0.7})
	# six couches, three a side, with their heads to the walls and their feet to the lamp; between them the way to the garden stays free (he is carried through here)
	var lamp := Rooms.p3(r, 0, 0, 0)
	const HIGH := 2.78
	k.push(Transform3D(Basis.IDENTITY, lamp))
	k.flat("blk", Cd.ring(48, 1.45), 0.006)
	k.band("silv", Cd.ring(48, 1.51), Cd.ring(48, 1.44), 0.007)
	# the pierced lamp: a globe of black silver full of stars, hung from the eye of the dome
	k.ball("g.star", Vector3(0, HIGH, 0), 0.30, 32, 1.0)
	k.lathe("silv", PackedVector2Array([v2(0.0, HIGH - 0.40), v2(0.025, HIGH - 0.37), v2(0.03, HIGH - 0.34), v2(0.10, HIGH - 0.29)]), 16)
	k.lathe("silv", PackedVector2Array([v2(0.11, HIGH + 0.285), v2(0.13, HIGH + 0.31), v2(0.04, HIGH + 0.36), v2(0.02, HIGH + 0.42), v2(0.0, HIGH + 0.43)]), 16)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		k.tube("silv", PackedVector3Array([Vector3(cos(a) * 0.12, HIGH + 0.30, sin(a) * 0.12), Vector3(cos(a) * 0.045, HIGH + 1.2, sin(a) * 0.045), Vector3(0, 7.9, 0)]), 0.006, 5)
	k.pop()
	var o: Light3D = z.omni(lamp + Vector3(0, HIGH, 0), Color(0.74, 0.84, 1.0), 16.0, 10.0, {"shadow": true, "cube": false, "size": 0.0, "gi": 1.0, "fog": 0.3, "spec": 0.4, "name": "Stars"})
	o.light_projector = _stars()
	for j in 6:
		var a := deg_to_rad(COTS[j])
		z.prop("xanadu_common_dream_cot", lamp + Vector3(cos(a), 0, sin(a)) * 3.75, -a - PI * 0.5, 1.12)
	for j in 4:      # and for whoever writes the dreams down, a cushion between their feet
		var a := deg_to_rad([21.0, 159.0, 201.0, 339.0][j])
		Sets.put(z, r, Parts.cushion(k, ["vt.bl", "sk.nv", "vt.vi", "sk.nv"][j], 0.5, 0.5, 0.17), cos(a) * 2.35, sin(a) * 2.35, rad_to_deg(-a) + 7.0 * sin(j * 2.7), 0.010)
	Rooms.furnish(z, r, [["xanadu_court_moonglass_screen", -5.8, 0.2, 80.0], ["xanadu_court_moonglass_screen", 5.8, -0.4, -80.0], ["xanadu_works_scribe_desk", 5.2, 4.2, -120.0], ["xanadu_court_incense_burner", -2.05, 0.0, 0.0], ["xanadu_common_azure_lamp", 2.05, 0.0, 0.0]], {"tq": "nv"})
	for q: Array in [[-6.0, 5.2], [6.0, 5.4]]:
		Sets.pot(z, r, "night", q[0], q[1], 0.7, "gz.nv", "silv", 1.0)
	z.area(Rooms.p3(r, 0, 6.2, 0), Vector3(0, -1, 0), 6.0, 6.0, Color(0.42, 0.56, 1.0), 0.45, 10.0, {"gi": 1.4, "fog": 0.8, "spec": 0.2})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(14.2, 6.8, 12.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, -3.0)})
	z.thing({"id": "wheel.dreams", "p": Rooms.p3(r, 5.2, 1.0, 4.2), "kind": "read"})
	z.thing({"id": "wheel.starlamp", "p": lamp + Vector3(0, HIGH - 0.2, 0), "kind": "look", "reach": 3.4})


## what the pierced lamp throws: stars of three sizes and the eight-spoked wheel, over the whole of the sphere
static func _stars() -> Texture2D:
	var im := Image.create(1024, 512, false, Image.FORMAT_RGB8)
	im.fill(Color(0.035, 0.035, 0.05))
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for j in 420:
		var x := rng.randf() * 1024.0
		var v := rng.randf_range(-0.92, 0.92)
		var y := (acos(v) / PI) * 512.0
		var s: float = [2.2, 3.2, 5.2][0 if j % 3 else (1 if j % 6 else 2)]
		var wx := 1.0 / maxf(0.25, sqrt(1.0 - v * v))
		for dy in range(-ceili(s), ceili(s) + 1):
			for dx in range(-ceili(s * wx), ceili(s * wx) + 1):
				var u := absf(dx / wx) / s
				var w := absf(float(dy)) / s
				if pow(u, 0.62) + pow(w, 0.62) < 1.0:
					im.set_pixel(posmod(int(x) + dx, 1024), clampi(int(y) + dy, 0, 511), Color.WHITE)
	# and the wheel, whole: overhead for those who lie here, and once more on the floor. Its rim and its nave are rings about the pole, its eight spokes run up to it
	for x in 1024:
		for q: Array in [[44.0, 1.5], [40.5, 0.6], [7.0, 1.2]]:
			for y in range(floori((float(q[0]) - float(q[1])) / 180.0 * 512.0), ceili((float(q[0]) + float(q[1])) / 180.0 * 512.0) + 1):
				im.set_pixel(x, y, Color.WHITE)
				im.set_pixel(x, 511 - y, Color.WHITE)
	for y in range(roundi(7.0 / 180.0 * 512.0), roundi(44.0 / 180.0 * 512.0)):
		var w := 1.9 / sin(PI * (y + 0.5) / 512.0)
		for j in 8:
			for dx in range(-ceili(w), ceili(w) + 1):
				if absf(dx) <= w:
					im.set_pixel(posmod(j * 128 + 64 + dx, 1024), y, Color.WHITE)
					im.set_pixel(posmod(j * 128 + 64 + dx, 1024), 511 - y, Color.WHITE)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


# ------------------------------------------------------------------ violet: strings and swords
const VIOLA := "ta.#6b3f9c"             # lime with the violet earth of the Rift in it


static func _violet(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.violet", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]], "pic": ["fi.rose", 5.0, 5.0, "round"]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 2.75, "vt.vi"], [2.75, 2.85, "gilt"], [2.85, 99.0, VIOLA]],
		"door": {"g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.vi"], [0.06, 0.06, "gilt"]], "rev": "ta.vi"}},
		"wall": [], "corn": {"steps": ["ta.vi", "ta.mg"], "n": 3, "dx": 0.14, "dy": 0.15, "gold": "gilt"},
		"ceil": {"k": "coffer", "keys": ["lq.vi", "gilt", "ta.pl", "gilt"], "cell": 1.3, "deep": 0.34}},
		{"win": {0: [{"x": 0.0, "y": 0.9, "w": 2.6, "h": 3.9, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "gn.vi"], [0.05, 0.05, "gilt"]], "rev": "ta.mg", "fill": "gl.oros", "fill_d": 0.4, "pic": true, "lamp": [Color(1.0, 0.94, 0.88), 3.6, 13.0, 0.8]}]}})
	# before two of the walls a screen of thin plaster, a hand clear of them, cut through in the shapes of flasks and lutes, with nothing behind but air and a lamp: it drinks the echo.
	# (On the west wall only where no swords hang)
	for j: int in [1, 2]:
		Sets.on(z, r, j, func(L: float) -> void:
			var shapes := ["flask", "lute", "round", "flask2", "lute", "almond"]
			var at: Array = [-6.02, -4.95, -1.86, 1.86, 4.95, 6.02] if j == 1 else [-4.85, -3.45, -2.05, -0.65, 0.75, 2.15, 3.55, 4.95]
			var x0 := -L * 0.5 + (SCREEN if j == 2 else 0.0)
			var x1 := L * 0.5 - (SCREEN if j == 1 else 0.10)
			var holes: Array = []
			for row in 2:
				for q in at.size():
					holes.append(Cd.moved(cut_shape(str(shapes[(q + row * 2) % 6]), 0.84, 1.15), v2(float(at[q]), 3.12 + 1.42 * row)))
				for q in at.size():      # (behind each of them the wall is laid with leaf, and there is a small lamp on the sill)
					var T := (k.xf.basis * Vector3.RIGHT).normalized()
					var c0 := k.xf * Vector3(float(at[q]), 3.12 + 1.42 * row, 0.0)
					k.plate("g.flask", Cd.rect2(x0 if q == 0 else (float(at[q - 1]) + float(at[q])) * 0.5, 2.98 + 1.44 * row,
						x1 if q == at.size() - 1 else (float(at[q]) + float(at[q + 1])) * 0.5, 4.42 + 1.54 * row), 0.03, {"uo": v2(-c0.dot(T), c0.y)})
			for p: PackedVector2Array in Rooms.cut(Cd.rect2(x0, 2.90, x1, 6.10), holes):
				k.plate(VIOLA, p, SCREEN)
			for l: PackedVector2Array in holes:      # (as thick as a finger: its edge has the lamp's light on it)
				var c := Vector2.ZERO
				for p in l:
					c += p / l.size()
				for i in l.size():
					var a := l[i]
					var b := l[(i + 1) % l.size()]
					var n := Vector2(b.y - a.y, a.x - b.x).normalized()
					if n.dot(c - (a + b) * 0.5) < 0.0:
						n = -n
					k.quad("pt.#8a6242", Vector3(a.x, a.y, SCREEN), Vector3(b.x, b.y, SCREEN), Vector3(b.x, b.y, SCREEN - 0.035), Vector3(a.x, a.y, SCREEN - 0.035), Vector3(n.x, n.y, 0.0))
			k.bx(VIOLA, x0, 2.85, 0.0, x1, 2.93, SCREEN + 0.05, 0.008, "n")
			k.bx("gilt", x0, 2.93, SCREEN - 0.01, x1, 2.945, SCREEN + 0.04, 0.0, "nb")
			if j == 2:
				k.quad(VIOLA, Vector3(x1, 2.90, SCREEN), Vector3(x1, 2.90, 0.0), Vector3(x1, 6.10, 0.0), Vector3(x1, 6.10, SCREEN), Vector3.RIGHT))
	Rooms.furnish(z, r, [["xanadu_court_musicians_dais", 3.6, -4.6, 20.0], ["xanadu_court_dulcimer", 0.0, 3.6, 170.0],
		["xanadu_common_weapon_rack", -6.5, 0.0, 90.0], ["xanadu_common_weapon_rack", -6.5, 2.6, 90.0], ["xanadu_order_tempest_arms_rack", -6.4, -2.6, 90.0],
		["xanadu_arms_bow_rack", -5.4, -5.8, 0.0]], {"cr": "oc", "or": "oc", "ma": "br"})      # (old gold on the violet)
	Rooms.furnish(z, r, [["xanadu_common_hour_drum", -2.6, -5.8, 0.0]], {"cr": "br", "ma": "br"})
	Sets.on(z, r, 0, func(_L: float) -> void:      # on both sides of the window what one plays in here, each on its own nail, on old gold silk in a frame; and in the corner the harp
		for s: float in [-1.0, 1.0]:
			var m := s * 3.17
			k.plate("da.#a9782c", Cd.rect2(m - 1.22, 0.62, m + 1.22, 2.50), 0.018)
			for q: Array in [[m - 1.30, 0.54, m + 1.30, 0.62], [m - 1.30, 2.50, m + 1.30, 2.58], [m - 1.30, 0.62, m - 1.22, 2.50], [m + 1.22, 0.62, m + 1.30, 2.50]]:
				k.bx("wal", q[0], q[1], 0.0, q[2], q[3], 0.050, 0.008, "n")
			k.mould("gilt", Cd.rect2(m - 1.22, 0.62, m + 1.22, 2.50), Cd.prof_flat(0.0, 0.012, 0.030, 0.002), true)
			for q in 4:
				var x := m + s * (-0.87 + 0.58 * q)
				var y: float = [2.36, 2.40, 2.32, 2.40][q]
				k.tube("gilt", PackedVector3Array([Vector3(x, y - 0.002, 0.016), Vector3(x, y, 0.052), Vector3(x, y + 0.014, 0.058)]), 0.0050, 7, true)
				var kind: int = ([0, 1, 0, 2] if s < 0.0 else [0, 2, 0, 1])[q]
				k.put(Craft.lute(k, kind, ["wal", "maho", "maho", "wal"][q], "wal.p" if q % 3 else "lutew"), Transform3D(Basis(Vector3(0, 0, 1), 0.03 * sin(x * 4.0)).scaled(Vector3.ONE * (1.12 if kind == 0 else 1.0)), Vector3(x, y, 0.022)))
		k.put(Craft.chang(k), Transform3D(Basis(Vector3.UP, -0.42), Vector3(-5.75, 0.0, 0.62)))
		k.sol_box(-5.95, 0.0, 0.25, -5.15, 1.2, 0.95))
	for q in 3:
		k.put(Regalia.rose(k, 24 if q == 1 else 16, 1.15 if q == 1 else 0.86), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-22.0 + SCREEN + 0.01, 4.45, 15.25 + 3.4 * (q - 1))))
	Sets.carpet(z, r, "rg.eye", 4.2, 6.2, 2.4, 1.6, 90.0, "rp.vi")
	Sets.put(z, r, Regalia.armour(k, "pl", "silv"), -6.1, 5.0, 100.0)
	Sets.put(z, r, Regalia.armour(k, "bk", "bron"), -5.0, 6.1, 150.0)
	Sets.round_seats(z, r, 0.0, 0.0, 2.9, 7, ["vt.vi", "da.mg", "sk.vi"], 0.6, 0.62)
	Sets.hung(z, r, "wheel", 0.0, 0.0, 6.7, 2.6, 3.4, 11.0, {"r": 1.0, "n": 16, "shadow": true, "role": {"role": "eve", "by": 0.8}})
	Sets.arm(z, r, 1, -3.2, 2.1, 1.0, 6.5, {"role": {}})
	Sets.arm(z, r, 1, 3.6, 2.1, 1.0, 6.5, {"role": {}})
	Sets.arm(z, r, 0, -4.6, 2.1, 1.0, 6.5, {"role": {}})
	Sets.arm(z, r, 0, 4.6, 2.1, 1.0, 6.5, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, 0)})
	z.thing({"id": "wheel.echo", "p": Vector3(-21.7, 3.0, 12.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "wheel.swords", "p": Vector3(-21.4, 1.3, 15.3), "kind": "look"})


## the outline of a flask, a lute...: w wide, h high, its foot at y 0, clockwise as one faces it
static func cut_shape(kind: String, w: float, h: float) -> PackedVector2Array:
	var half: Array = []      # (half its width up its height, right side)
	match kind:
		"flask":
			half = [[0.22, 0.0], [0.26, 0.04], [0.18, 0.09], [0.34, 0.18], [0.48, 0.32], [0.46, 0.46], [0.26, 0.60], [0.10, 0.70], [0.10, 0.88], [0.20, 0.97], [0.18, 1.0]]
		"flask2":
			half = [[0.24, 0.0], [0.16, 0.06], [0.42, 0.16], [0.50, 0.30], [0.30, 0.44], [0.40, 0.54], [0.36, 0.66], [0.12, 0.76], [0.09, 0.92], [0.17, 1.0]]
		"lute":
			half = [[0.10, 0.0], [0.34, 0.06], [0.48, 0.18], [0.46, 0.32], [0.28, 0.46], [0.10, 0.54], [0.07, 0.62], [0.07, 0.86], [0.14, 0.89], [0.13, 1.0]]
		"almond":
			return Cd.outline("almond", w * 0.9, h, 8)
		_:
			return Cd.moved(Cd.outline("star", w * 0.95, w * 0.95, 8), v2(0, (h - w * 0.95) * 0.5))
	var out := PackedVector2Array()
	for j in half.size():
		out.append(v2(-float(half[j][0]) * w, float(half[j][1]) * h))
	for j in range(half.size() - 1, -1, -1):
		out.append(v2(float(half[j][0]) * w, float(half[j][1]) * h))
	return out


# ------------------------------------------------------------------ white: the physicians, and the scales
static func _white(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.white", {
		"floor": {"key": "mb.wh", "border": [[0.35, "serp"], [0.03, "silv"]], "wells": [], "dots": [1.05, ["serp", "amaz.d", "serp"]]},
		"bands": [[0.0, 0.18, "serp"], [0.18, 2.48, "mb.wh"], [2.48, 2.60, "serp"], [2.60, 2.64, "silv"], [2.64, 99.0, "lime"]],
		"door": {"h": {"orders": [[0.08, -0.05, "silv"], [0.24, 0.05, "gn.wh"], [0.06, 0.06, "silv"]], "rev": "ta.wh"}}, "at": {"wheel.hub": {"h": 2.96}},
		"wall": [], "ceil": {"k": "vault", "key": "lime", "kind": "persian", "press": 0.56, "rib": "gn.wh", "gap": 2.8, "rw": 0.3, "rd": 0.10, "end": "lime"}, "wall_h": 3.4}, {"h": 3.4})
	_phials(z, r)
	# the balance he is weighed on at the turn of the year, against coin: a beam five metres long
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -2.6, 0, 0)))
	k.prism("trav", Cd.rect2(-1.0, -3.2, 1.0, 3.2), 0.0, 0.16)
	k.bx("silv", -1.01, 0.12, -3.21, 1.01, 0.145, 3.21, 0.0, "tb")
	k.put(k.column("flute", 3.9, 0.17, {"key": "trav", "gold": "silv", "cap": 0.34, "name": "bal"}), Transform3D(Basis.IDENTITY, Vector3(0, 0.16, 0)))
	k.ball("silv", Vector3(0, 4.2, 0), 0.13, 20, 1.0)
	var tilt := 0.09      # (it is never level: the Sultan's side stays down)
	k.push(Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0, 4.2, 0)))
	k.tube("silv", PackedVector3Array([Vector3(0, 0.0, -2.5), Vector3(0, 0.12, 0.0), Vector3(0, 0.0, 2.5)]), [0.035, 0.075, 0.035], 12, true)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var end := Vector3(0, 4.2 - s * 2.5 * sin(tilt), s * 2.5 * cos(tilt))
		var y := end.y - 3.15
		for j in 4:
			var a := TAU * (j + 0.5) / 4.0
			k.tube("silv", PackedVector3Array([end, Vector3(cos(a) * 0.72, y, end.z + sin(a) * 0.72)]), 0.012, 6)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, y, end.z)))
		k.lathe("silv", PackedVector2Array([v2(0.0, -0.06), v2(0.55, -0.05), v2(0.80, 0.02), v2(0.84, 0.05), v2(0.78, 0.045), v2(0.5, -0.01), v2(0.0, -0.02)]), 36)
		if s > 0.0:
			k.put(Parts.cushion(k, "vt.#4a1512", 0.95, 0.95, 0.24), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)))
		else:
			for q in 9:
				var a := TAU * q / 8.0
				k.put(bag(k), Transform3D(Basis(Vector3.UP, a * 2.0), Vector3(cos(a) * 0.42, 0.0, sin(a) * 0.42) if q < 8 else Vector3(0, 0.0, 0)))
		k.pop()
	k.sol_box(-0.95, 0.0, -3.2, 0.95, 0.9, 3.2)
	k.pop()
	Rooms.furnish(z, r, [["xanadu_common_apothecary_chest", -2.8, -6.6, 0.0], ["xanadu_common_apothecary_chest", -0.7, -6.6, 0.0], ["xanadu_common_apothecary_chest", 1.4, -6.6, 0.0], ["xanadu_works_herb_bench", 4.6, -5.9, 0.0], ["xanadu_works_herb_still", -5.4, -5.4, 45.0],
		["xanadu_order_lily_hospital_bed", 3.8, 4.8, 0.0], ["xanadu_order_lily_hospital_bed", 1.4, 4.8, 0.0], ["xanadu_common_screen", 2.6, 3.0, 0.0], ["xanadu_works_scribe_desk", -4.8, 5.4, 180.0], ["xanadu_common_specimen_jar", 4.2, -5.9, 0.0, 0.92], ["xanadu_common_stool", 4.6, -4.9, 0.0]])
	Sets.shelves(z, r, 3, -6.2, -3.9, 2.4, ["jars"], {"n": 5, "wood": "wd.wh"})
	Sets.shelves(z, r, 3, 3.9, 6.2, 2.4, ["jars", "books"], {"n": 5, "wood": "wd.wh"})
	for q: Array in [[-5.4, -2.6], [-5.4, 2.6], [5.3, 6.1], [5.3, -3.6]]:
		Sets.pot(z, r, "treelily", q[0], q[1], 0.7, "gz.wh", "silv", 1.0)
	for q: Array in [[-2.6, -4.2], [-2.6, 4.2], [3.0, 0.0]]:
		Sets.hung(z, r, "glass", q[0], q[1], 6.4, 2.8, 0.58, 9.5, {"glow": "g.white", "key": "silv", "col": Color(1.0, 0.955, 0.885), "role": {}, "shadow": q[0] > 0.0})
	z.probe(Rooms.p3(r, 0, 3.4, 0), Vector3(12.7, 7.0, 14.2), {"box": true, "interior": true, "off": Vector3(3.0, -1.2, 0)})
	z.thing({"id": "wheel.scales", "p": Rooms.p3(r, -2.6, 1.4, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "wheel.drawers", "p": Rooms.p3(r, -0.7, 1.0, -6.3), "kind": "open"})


## The medicine wall. Whatever they have ready stands on five shelves before a sheet of milky glass with lamps behind it: every morning somebody looks through all of it, and what has
## turned goes out. The shapes: a phial, a round flask, a tall bottle, a jar with a cloth over it, a pear
const PHIALS := [
	[[0.0, 0.0], [0.030, 0.0], [0.033, 0.006], [0.033, 0.120], [0.026, 0.138], [0.012, 0.150], [0.012, 0.176], [0.016, 0.180], [0.016, 0.186], [0.0, 0.186]],
	[[0.0, 0.0], [0.030, 0.0], [0.050, 0.022], [0.058, 0.052], [0.050, 0.086], [0.026, 0.108], [0.013, 0.122], [0.013, 0.160], [0.018, 0.165], [0.018, 0.172], [0.0, 0.172]],
	[[0.0, 0.0], [0.034, 0.0], [0.038, 0.008], [0.036, 0.170], [0.028, 0.198], [0.013, 0.222], [0.013, 0.262], [0.018, 0.267], [0.018, 0.274], [0.0, 0.274]],
	[[0.0, 0.0], [0.044, 0.0], [0.050, 0.010], [0.052, 0.100], [0.046, 0.122], [0.040, 0.128], [0.043, 0.140], [0.0, 0.141]],
	[[0.0, 0.0], [0.026, 0.0], [0.044, 0.020], [0.047, 0.048], [0.034, 0.090], [0.016, 0.130], [0.012, 0.190], [0.017, 0.195], [0.017, 0.202], [0.0, 0.202]]]
const PHIAL_R := [0.033, 0.058, 0.038, 0.052, 0.047]


static func phial(k: Cd, shape: int, key: String, full: float) -> String:
	var nm := "ph_%d_%s_%d" % [shape, key, roundi(full * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var prof: Array = PHIALS[shape]
	var high: float = prof[prof.size() - 1][1]
	var line := high * full      # up to here it is full, over that it is only glass
	var low := PackedVector2Array()
	var over := PackedVector2Array()
	for j in prof.size():
		var a := Vector2(prof[j][0], prof[j][1])
		if j > 0:
			var b := Vector2(prof[j - 1][0], prof[j - 1][1])
			if b.y < line and a.y >= line:
				var m := b.lerp(a, (line - b.y) / maxf(a.y - b.y, 1e-5))
				low.append(m)
				over.append(m)
		if a.y < line:
			low.append(a)
		else:
			over.append(a)
	p.lathe(key, low, 14)
	p.lathe(key if key == "ph.cl" else "ph.wh", over, 14)
	if shape == 3:      # a cloth tied over it
		p.lathe("tow.0", PackedVector2Array([v2(0.050, 0.118), v2(0.047, 0.128), v2(0.046, 0.140), v2(0.040, 0.146), v2(0.0, 0.149)]), 14)
		p.lathe("wo.#7a2b24", PackedVector2Array([v2(0.0445, 0.124), v2(0.0475, 0.127), v2(0.0475, 0.130), v2(0.0445, 0.133)]), 14)
	else:
		p.lathe("bark.c", PackedVector2Array([v2(0.0110, high - 0.004), v2(0.0125, high + 0.004), v2(0.0135, high + 0.018), v2(0.0, high + 0.020)]), 10)
	return nm


static func _phials(z: Node3D, r: Dictionary) -> void:
	const A := -3.55
	const B := 3.55
	Sets.on(z, r, 3, func(_L: float) -> void:
		var k: Cd = z.k
		k.bx("serp", A, 0.0, 0.0, B, 0.12, 0.42, 0.0, "nb")
		k.bx("wd.wh", A, 0.12, 0.0, B, 0.86, 0.46, 0.004, "ntb")
		for j in 10:      # ten doors under it, and on each a silver knob
			var x := A + (B - A) * (j + 0.5) / 10.0
			Parts.raised(k, "wd.wh", Cd.rect2(x - 0.315, 0.18, x + 0.315, 0.81), 0.46, 0.474)
			Parts.raised(k, "wd.wh", Cd.rect2(x - 0.245, 0.25, x + 0.245, 0.74), 0.474, 0.484)
			k.ball("silv", Vector3(x + (0.275 if j % 2 == 0 else -0.275), 0.50, 0.492), 0.013, 10)
		k.bx("mb.wh", A - 0.04, 0.86, 0.0, B + 0.04, 0.90, 0.52, 0.006, "n")
		var T := (k.xf.basis * Vector3.RIGHT).normalized()
		var c0 := k.xf * Vector3(A, 0.90, 0.0)
		k.plate("ph.back", Cd.rect2(A, 0.90, B, 2.94), 0.03, {"uo": v2(-c0.dot(T), c0.y)})
		for j in 6:
			var x := A + (B - A) * j / 5.0
			k.bx("wd.wh", x - 0.022, 0.90, 0.03, x + 0.022, 2.94, 0.33, 0.002, "ntb")
		var tiers := [0.90, 1.33, 1.72, 2.08, 2.42, 2.70]
		for j in range(1, 6):
			k.bx("wd.wh", A, float(tiers[j]) - 0.022, 0.03, B, float(tiers[j]), 0.31, 0.0, "nwe")
			k.bx("silv", A, float(tiers[j]) - 0.020, 0.31, B, float(tiers[j]) - 0.004, 0.314, 0.0, "nwe")
		k.bx("wd.wh", A - 0.06, 2.94, 0.0, B + 0.06, 3.03, 0.40, 0.006, "n")
		k.bx("silv", A - 0.06, 2.975, 0.40, B + 0.06, 2.99, 0.404, 0.0, "nwe")
		var rng := RandomNumberGenerator.new()
		rng.seed = 7411
		# (by kinds, as they are wanted, and not by their colours: a few of one kind side by side, then of another; clear and brown there is most of)
		var bag := ["wh", "am", "dk", "gn", "wh", "am", "ro", "dk", "wh", "go", "am", "aq", "dk", "wh", "gn", "am", "sk", "dk", "wh", "go", "ro", "am", "vi", "wh"]
		var at := 0
		for t in 6:
			var room := (float(tiers[t + 1]) if t < 5 else 2.94) - float(tiers[t]) - 0.03
			for bay in 5:
				var x := A + (B - A) * bay / 5.0 + 0.05
				var end := A + (B - A) * (bay + 1) / 5.0 - 0.05
				while x < end - 0.08:
					var shape := rng.randi() % 5
					var high: float = PHIALS[shape][PHIALS[shape].size() - 1][1] + 0.02
					var s := rng.randf_range(0.92, 1.22)
					if high * s > room:
						s = room / high
					if s < 0.86:
						continue
					var hue: String = bag[at % bag.size()]
					at += 1 + rng.randi() % 3
					var full: float = [0.52, 0.66, 0.78][rng.randi() % 3]
					var rad: float = float(PHIAL_R[shape]) * s
					for q in 2 + rng.randi() % 4:
						if x + rad * 2.0 > end:
							x = end
							break
						if rng.randf() > 0.06:      # (here and there one is out)
							k.put(phial(k, shape, "ph." + hue, full), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x + rad, float(tiers[t]), 0.17 + rng.randf_range(-0.025, 0.025))))
						x += rad * 2.0 + rng.randf_range(0.008, 0.026)
					x += rng.randf_range(0.02, 0.09)
		# two that have turned, taken out and put on the marble, and a spoon between them
		k.put(phial(k, 1, "ph.cl", 0.66), Transform3D(Basis(Vector3.UP, 0.4), Vector3(1.52, 0.90, 0.415)))
		k.put(phial(k, 0, "ph.cl", 0.52), Transform3D(Basis(Vector3.UP, 1.9), Vector3(1.80, 0.90, 0.425)))
		k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(1.655, 0.9035, 0.440)))
		k.tube("silv", PackedVector3Array([Vector3(0.0, 0.003, 0.055), Vector3(0.0, 0.006, 0.02), Vector3(0.0, 0.004, -0.045)]), [0.0030, 0.0022, 0.0022], 7, true)
		k.lathe("silv", PackedVector2Array([v2(0.0, 0.0), v2(0.010, 0.001), v2(0.0145, 0.006), v2(0.0135, 0.006), v2(0.009, 0.0022), v2(0.0, 0.0014)]), 14)
		k.pop()
		k.sol_box(A, 0.0, 0.0, B, 3.03, 0.46))
	z.thing({"id": "wheel.phials", "p": Rooms.p3(r, -5.75, 1.45, 1.6), "kind": "look", "reach": 3.0})
	z.area(Rooms.p3(r, -5.85, 1.95, 0.0), Vector3(1, 0, 0), 6.6, 1.7, Color(1.0, 0.90, 0.76), 0.30, 6.0, {"shadow": false, "spec": 0.05})


## a bag of a thousand quds, tied and sealed
static func bag(k: Cd) -> String:
	if k.has_part("bag"):
		return "bag"
	var p := k.piece("bag")
	p.lathe("le.#5b4636", PackedVector2Array([v2(0.0, 0.0), v2(0.13, 0.0), v2(0.17, 0.05), v2(0.165, 0.14), v2(0.10, 0.23), v2(0.035, 0.27), v2(0.06, 0.32), v2(0.075, 0.35), v2(0.0, 0.33)]), 16)
	p.lathe("gilt", PackedVector2Array([v2(0.045, 0.262), v2(0.05, 0.275), v2(0.045, 0.288)]), 12)
	return "bag"


# ------------------------------------------------------------------ crimson: robes and arms; the hoist
static func _crimson(z: Node3D) -> void:
	var k: Cd = z.k
	# the fat red column in the corner: the winders' own stair is in it, and nobody asks why it is so fat
	var fat := Plan.WINDERS
	const FAT := Plan.WINDERS_R + 0.20
	var shaft := Cd.ring(20, FAT - 0.03, fat)
	var r := Rooms.dress(z, "wheel.crimson", {
		"floor": {"key": "maho", "border": [[0.30, "blk"], [0.04, "brass"]], "wells": [shaft, Cd.rect2(-19.56, -17.76, -16.44, -14.24)]},
		"bands": [[0.0, 0.2, "blk"], [0.2, 0.30, "gilt"], [0.30, 4.3, "da.cr"], [4.3, 4.42, "gilt"], [4.42, 5.2, "ink.r"], [5.2, 99.0, "ta.ma"]],
		"frieze": {"ids": ["flashing"], "y": 4.46, "h": 0.70, "key": "ink.r"},
		"door": {"h": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.cr"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}, "g": {"orders": [[0.08, -0.05, "gilt"], [0.24, 0.05, "gn.cr"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}},
		"wall": [], "corn": {"mould": "gilt", "h": 0.34, "d": 0.22},
		"ceil": {"k": "beams", "beam": "lq.ox", "bracket": "lq.ox", "gap": 1.1, "board": "gceil", "wells": [Cd.rect2(-19.6, -17.8, -16.4, -14.2), shaft]}})
	k.lathe_at("lq.ox", fat, PackedVector2Array([v2(FAT, 0.0), v2(FAT, 6.4)]), 40)
	for y: float in [0.0, 1.2, 4.35, 6.2]:
		k.lathe_at("gilt", fat, PackedVector2Array([v2(FAT, y), v2(FAT + 0.07, y + 0.03), v2(FAT + 0.07, y + 0.15), v2(FAT, y + 0.18)]), 40)
	for q in 24:
		k.push(Transform3D(Basis(Vector3.UP, TAU * q / 24.0), Vector3(fat.x, 2.75, fat.y)))
		k.put(k.wheel_part("gilt", 8, 0.08), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.10), Vector3(0, 0.55 * (q % 3 - 1), FAT + 0.005)))
		k.pop()
	for q in 20:      # (a shell and no more: they go up inside it)
		k.push(Transform3D(Basis(Vector3.UP, TAU * q / 20.0), Vector3(fat.x, 0, fat.y)))
		k.sol_box(FAT - 0.06, 0.0, -FAT * 0.17, FAT, 6.4, FAT * 0.17)
		k.pop()
	# the hoist: a floor of planks on four chains, let down from his own door with him on it (cd_sim_chair.gd says where it is; the chains are cd_z_sultan.gd's)
	var c := Vector3(-18.0, 0, -16.0)
	var p := Cd.new()
	for j in 10:
		p.bx("plank", -1.5 + 0.3 * j + 0.004, -0.062, -1.7, -1.2 + 0.3 * j - 0.004, 0.0, 1.7, 0.004)
	for t: float in [-1.45, -0.5, 0.5, 1.45]:
		p.bx("beam", -1.5, -0.16, t - 0.07, 1.5, -0.062, t + 0.07, 0.006)
	for a: float in [-1.05, 1.05]:      # (where the four of them stand, the chair on their shoulders)
		for b: float in [-0.48, 0.48]:
			var base := p.buf("worn").v.size()
			p.flat("worn", Cd.moved(Cd.rect2(-0.34, -0.34, 0.34, 0.34), v2(a, b)), 0.003)
			for i in range(base, p.buf("worn").v.size()):
				p.buf("worn").u[i] = v2(p.buf("worn").v[i].x - a, p.buf("worn").v[i].z - b)
	p.sweep("bron", Cd.rect2(-1.5, -1.7, 1.5, 1.7), PackedVector2Array([v2(0.0, -0.07), v2(0.016, -0.07), v2(0.016, 0.006), v2(0.0, 0.006)]), 0.0, {"closed": true})
	for q: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(float(q[0]) * 1.42, 0.0, float(q[1]) * 1.62)))
		p.lathe("iron", PackedVector2Array([v2(0.055, 0.0), v2(0.055, 0.02), v2(0.03, 0.05), v2(0.024, 0.09)]), 12)
		p.pop()
	var platform: Node3D = z.mover("Hoist", p, Transform3D(Basis.IDENTITY, c + Vector3(0, 7.4, 0)))
	var pit := Cd.rect2(c.x - 1.56, c.z - 1.76, c.x + 1.56, c.z + 1.76)      # (a hand deep: down there its boards are level with the floor's)
	k.flat("beam.k", pit, -0.21)
	for j in 4:
		var a := pit[j]
		var b := pit[(j + 1) % 4]
		k.quad("beam.k", Vector3(a.x, -0.21, a.y), Vector3(b.x, -0.21, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(c.x - (a.x + b.x) * 0.5, 0, c.z - (a.y + b.y) * 0.5).normalized())
	z.tick(func(_dt: float) -> void:
		if z.host != null and z.host.has_method("hoist"):
			platform.position.y = 7.4 * (z.host.call("hoist") as Vector3).x)
	k.parapet("lq.ox", "ja.g", PackedVector3Array([Vector3(c.x + 1.78, 0, c.z + 1.98), Vector3(c.x - 1.78, 0, c.z + 1.98), Vector3(c.x - 1.78, 0, c.z - 1.98), Vector3(c.x + 1.78, 0, c.z - 1.98)]), 1.05, {"gold": "gilt"})
	Sets.hoist_gate(z, "HoistGateB", c.x + 1.78, c.z - 1.84, c.z + 1.84, 0.0, 2)
	for t: float in [-1.0, 1.0]:      # (a lamp on either post of the gate)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), c + Vector3(1.90, 2.05, 1.98 * t)))
		k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D.IDENTITY)
		k.pop()
		z.omni(c + Vector3(2.32, 2.37, 1.98 * t), Color(1.0, 0.80, 0.55), 0.62 if t > 0.0 else 0.50, 5.5, {"gi": 0.9, "fog": 0.4})
	for q: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
		k.put(k.column("twist", 6.35, 0.12, {"key": "lq.ox", "gold": "gilt", "base": "blk", "name": "hoist"}), Transform3D(Basis.IDENTITY, Vector3(c.x + float(q[0]) * 1.78, 0, c.z + float(q[1]) * 1.98)))
	# mirrors with doors, presses, the robes of state
	Sets.on(z, r, 1, func(L: float) -> void:
		for q in 4:
			var x := -L * 0.5 + 1.0 + (L - 2.0) * (q + 0.5) / 4
			var l := Cd.moved(Cd.outline("persian", 1.7, 3.3, 8), v2(x, 0.45))
			k.plate("mi", l, 0.03)
			k.mould("gilt", l, Cd.prof_rope(0.12, 0.09), true))
	Rooms.furnish(z, r, [["xanadu_common_robe_rack", -5.6, 5.9, 90.0], ["xanadu_common_robe_rack", 3.4, -6.4, 0.0], ["xanadu_common_robe_rack", 1.4, -6.4, 0.0], ["xanadu_court_cabinet", 5.4, -6.3, 0.0], 
		["xanadu_war_trophy_wall", -1.2, -6.5, 0.0], ["xanadu_court_dowry_chest", 2.2, 3.0, 0.0], ["xanadu_court_great_divan", -3.5, 3.05, 0.0]], {"tq": "ma", "bl": "cr", "nv": "ox"})
	for q: Array in [["ox", 1.6], ["bk", 2.9], ["ox", 4.2]]:
		Sets.put(z, r, Regalia.armour(k, q[0], "gilt"), 5.9, q[1], -90.0)
	Sets.carpet(z, r, "rg.temple", 3.0, 4.6, 2.4, -0.8, 0.0, "rp.cr")
	Sets.hung(z, r, "wheel", 2.4, -0.8, 6.6, 2.6, 1.7, 8.5, {"r": 0.9, "n": 16, "shadow": true, "role": {}})
	Sets.hung(z, r, "glass", -2.6, 3.9, 6.4, 2.4, 1.0, 7.0, {"role": {}})
	Sets.hung(z, r, "glass", -2.6, -4.6, 6.4, 2.4, 1.0, 7.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(13.7, 6.8, 13.7), {"box": true, "interior": true, "off": Vector3(2.0, -1.0, 0)})
	z.thing({"id": "wheel.hoist", "p": c + Vector3(1.8, 1.1, 0), "kind": "use", "reach": 2.4})
	z.thing({"id": "wheel.robes", "p": Rooms.p3(r, 2.4, 1.2, -6.2), "kind": "look"})
