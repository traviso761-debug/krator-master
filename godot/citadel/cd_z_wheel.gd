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
	(z.k as Cd).push(Transform3D(Basis.IDENTITY, Vector3(2.72, 0.0, -7.66)))
	preload("res://citadel/cd_traces.gd").felts(z.k, -1.0)
	(z.k as Cd).pop()
	z.thing({"id": "wheel.felts", "p": Vector3(2.72, 0.12, -7.55), "kind": "look", "reach": 2.4})
	_gold(z)
	_saffron(z)
	_green(z)
	_opal(z)
	_blue(z)
	_violet(z)
	_white(z)
	_crimson(z)
	z.set_meta("airs", [{"box": AABB(Vector3(8.4, -0.4, 8.4), Vector3(13.9, 6.8, 13.9)), "exp": 2.2, "fog": 5.0}])      # (among the opals the eye opens)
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
	var each: Array = []      # (above the letters the carved lime of every wall has the colour of the room behind it, and from there it goes on up into the dome)
	for j in 8:
		var h: String = ROUND[j]
		each.append({"gn.wh": "gn." + h})
		at[names[j]] = {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "gn." + h], [0.05, 0.05, "gilt"]], "rev": "ta." + h}
		more[j] = [{"x": 0.0, "y": 8.5, "w": 4.2, "h": 3.6, "head": "persian", "deep": 0.75, "open": true, "orders": [[0.08, -0.05, "gilt"], [0.20, 0.05, "gn.wh"], [0.04, 0.04, "gilt"]], "rev": "ta.wh"}]
	# from the tiles to the letters the walls are mirror, cut small (2026-12-27; they had been white lime, and looked like a light-well): so each of the eight colours is in all of
	# them, and the red cord hangs in the room ten thousand times
	var st := {"bands": [[0.0, 0.12, "blk"], [0.12, 1.62, "haft"], [1.62, 1.70, "gilt", 0.02], [1.70, 6.24, "ai.s"], [6.24, 6.32, "cal", 0.03], [6.32, 6.42, "gilt", 0.045], [6.42, 7.28, "ink.b"], [7.28, 7.38, "gilt", 0.045], [7.38, 99.0, "gn.wh"]],
		"wall_h": 13.5, "at": at, "each": each, "frieze": {"ids": ["miracle"], "y": 6.46, "h": 0.78, "key": "ink.b"}}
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
	# a shaft of white marble in each of the eight corners, from the plinth to the letters
	for j in 8:
		var p := poly[j] * 0.988
		k.put(k.column("flute", 6.24, 0.085, {"key": "cal", "gold": "gilt", "base": "blk", "name": "hub"}), Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.y)))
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
	# (the eight rooms and the ring above them are not drawn a second time: in the water their doors and windows had the sky in them. So behind each is a box of the room's own colour,
	# closed at its sides and on top, in the water only)
	var dusk := Cd.new()
	const HUES := ["#86625a", "#333c4c", "#171b2b", "#3f2f40", "#7c4128", "#a0794a", "#c0ae88", "#a8957c"]      # (the ring's, cd_z_sultan.gd HOURS)
	for j in 8:
		var m := (poly[j] + poly[(j + 1) % 8]) * 0.5
		var n := m.normalized()
		var s := (poly[(j + 1) % 8] - poly[j]).normalized()
		for e: Array in [["vt." + str(ROUND[j]), 0.62, 3.4, 1.75, -0.02, 4.9], ["ta." + str(HUES[j]), 0.70, 3.9, 2.35, 8.46, 12.4]]:      # stuff, from and to outward, half as wide, foot and head
			var f := func(u: float, v: float, y: float) -> Vector3:
				var q := m + n * u + s * v
				return Vector3(q.x, y, q.y)
			var a0: float = e[1]
			var a1: float = e[2]
			var h: float = e[3]
			var y0: float = e[4]
			var y1: float = e[5]
			var in_ := Vector3(-n.x, 0, -n.y)
			var side := Vector3(s.x, 0, s.y)
			dusk.quad(str(e[0]), f.call(a1, -h, y0), f.call(a1, h, y0), f.call(a1, h, y1), f.call(a1, -h, y1), in_)
			dusk.quad(str(e[0]), f.call(a0, -h, y0), f.call(a1, -h, y0), f.call(a1, -h, y1), f.call(a0, -h, y1), side)
			dusk.quad(str(e[0]), f.call(a0, h, y0), f.call(a1, h, y0), f.call(a1, h, y1), f.call(a0, h, y1), -side)
			dusk.quad(str(e[0]), f.call(a0, -h, y1), f.call(a0, h, y1), f.call(a1, h, y1), f.call(a1, -h, y1), Vector3.DOWN)
	for q: Node in (z.mover("Dusk", dusk, Transform3D(Basis.from_scale(Vector3(1, -1, 1)), Vector3(0, 2.0 * WATER, 0))) as Node3D).get_children():
		(q as VisualInstance3D).layers = 1 << FAR_BIT
	# the floor is not under itself: white marble in slabs, and round the black kerb a border of stars
	var turn := -PI / 8      # (so that a ring's corners answer the room's, one by one)
	var ring_ := func(by: float) -> PackedVector2Array: return Cd.ring(8, (POOL + by) / cos(PI / 8), Vector2.ZERO, turn)
	var rim: PackedVector2Array = ring_.call(0.0)
	var out := Cd.inset(poly, 0.34)
	k.band("blk", poly, out, 0.0)
	k.band("laid.cal", out, ring_.call(1.26), 0.0)
	k.band("brass", ring_.call(1.26), ring_.call(1.23), 0.0)
	k.band("blk", ring_.call(1.23), ring_.call(1.17), 0.0)
	k.band("fi.star", ring_.call(1.17), ring_.call(0.37), 0.0)
	k.band("brass", ring_.call(0.37), ring_.call(0.34), 0.0)
	k.band("blk", ring_.call(0.34), rim, 0.0)
	for j in 8:
		k.quad("blk", Vector3(rim[j].x, 0.0, rim[j].y), Vector3(rim[(j + 1) % 8].x, 0.0, rim[(j + 1) % 8].y), Vector3(rim[(j + 1) % 8].x, -0.5, rim[(j + 1) % 8].y), Vector3(rim[j].x, -0.5, rim[j].y), Vector3(-(rim[j].x + rim[(j + 1) % 8].x), 0, -(rim[j].y + rim[(j + 1) % 8].y)).normalized())
	k.flat("wa.still", rim, WATER)
	for q: PackedVector2Array in Rooms.cut(poly, [rim]):
		k.sol_floor(q, 0.0)
	k.sol_floor(rim, -0.42)
	z.probe(Vector3(0, 6.6, 0), Vector3(17.0, 13.4, 17.0), {"box": true, "interior": true, "off": Vector3(0, -3.0, 6.0)})
	z.probe(Vector3(0, 20.2, 0), Vector3(14.0, 13.6, 14.0), {"box": true, "interior": true})
	if KFxSwitch.on("cd_deepprobe"):      # (and what the mirrors in the water show: the room in the water, not the sky)
		var deep: ReflectionProbe = z.probe(Vector3(0, -6.8, 0), Vector3(17.0, 13.3, 17.0), {"box": true, "interior": true, "off": Vector3(0, 3.0, 6.0), "mask": 1 << FAR_BIT})
		deep.reflection_mask = 1 << FAR_BIT
	z.thing({"id": "wheel.mirrors", "p": Vector3(poly[1].x * 0.965, 2.15, poly[1].y * 0.965), "kind": "look", "reach": 2.6})
	z.thing({"id": "wheel.water", "p": Vector3(0, 0.1, -4.0), "kind": "look", "reach": 3.6})
	z.thing({"id": "wheel.plumb", "p": Vector3(0, 0.6, 0), "kind": "look", "reach": 5.4})


# ------------------------------------------------------------------ gold: gifts, and a miracle of rare device
static func _gold(z: Node3D) -> void:
	preload("res://citadel/cd_wheel_gifts.gd").build(z)


# ------------------------------------------------------------------ saffron: maps and chronicles; the stair of state
static func _saffron(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.saffron", {
		"floor": {"key": "floorw", "border": [[0.32, "maho"], [0.04, "brass"]]},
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
	Sets.hung(z, r, "cords", -1.2, 0.4, 6.6, 2.7, 2.0, 9.0, {"r": 0.62, "n": 18, "shadow": true, "role": {}})
	Sets.hung(z, r, "bowl", 4.4, -5.9, 6.4, 1.0, 0.9, 6.0, {"role": {}, "r": 0.20})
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
	preload("res://citadel/cd_wheel_tea.gd").build(z)


# ------------------------------------------------------------------ turquoise: opals
static func _opal(z: Node3D) -> void:
	preload("res://citadel/cd_wheel_opal.gd").build(z)


# ------------------------------------------------------------------ blue: dreams


static func _blue(z: Node3D) -> void:
	preload("res://citadel/cd_wheel_dreams.gd").build(z, _stars())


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
	preload("res://citadel/cd_wheel_strings.gd").build(z)


# ------------------------------------------------------------------ white: the physicians, and the scales
static func _white(z: Node3D) -> void:
	preload("res://citadel/cd_wheel_physic.gd").build(z)


# ------------------------------------------------------------------ crimson: robes and arms; the hoist
static func _crimson(z: Node3D) -> void:
	preload("res://citadel/cd_wheel_robes.gd").build(z)
