extends RefCounted
## THE TREASURY AND THE CHANCELLERY OF SEALS, from without (2026-12-24; written anew 2026-12-25 under the tone rule, PLAN.md 2a).
## The Treasury's front is a year: a wall of dark tuff and in it a niche for every day, seven rows, fifty-two weeks, 364 in all, each gilded at the back like a
## shrine. On a day whose books close without a debt the Treasurer lights the lamp in it. Eleven are lit. The Chancellery's front has eight doors, one for every
## kind of promise the state can make. Seven are shut with a cord and a seal as large as a thumb; all the paths but one lead to those. Axes: the citadel's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Shell := preload("res://citadel/cd_shell.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const G := -1.2
const HOUSE := {"lean": 0.04, "foot": [["poly", 1.3, 0.09]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.8, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
const STRONG := {"lean": 0.07, "foot": [["cu.bk", 0.5, 0.10]], "body": "poly", "frieze": {}, "cap": "cu.bk", "crest": ""}
const HIGH := 8.9                        # the Chancellery's front

# the year on the Treasury's front
const FRONT := 59.2
const STONE := "tuffa"
const LEAN := 0.03
const X0 := -22.35                       # (from X 95)
const X1 := 22.25
const DOOR := -12.0
const PITCH := 0.74
const FOOT := 1.74                       # the lowest row's foot
const LEFT := 10                         # weeks west of the door
const WL := -22.02                       # where the weeks begin, west of the door and east of it
const WR := -9.38
const WEEK0 := 37                        # the week of the year the clock starts in
const PAID := [[3, 2], [8, 5], [8, 6], [14, 1], [17, 4], [21, 0], [22, 3], [26, 5], [29, 2], [33, 6], [36, 1]]      # eleven days: [week, weekday]

const EIGHT := [104.0, 107.6, 111.0, 114.6, 118.4, 122.2, 126.0, 129.8]      # the Chancellery's doors. The third is the one that opens
const JAMB := [[0.26, -0.04, "pt.bk"], [0.09, 0.10, "wal"], [0.04, 0.04, "goldn"]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	_treasury(z)
	_year(z)
	_chancellery(z)


# ------------------------------------------------------------------ the Treasury
static func _treasury(z: Node3D) -> void:
	var k: Cd = z.k
	var no := {"behind": false, "gold": "", "solid": true}
	# the counting hall, with a lantern on it under a roof of lead: the gilding was sold, once, and has been in the estimates ever since
	Shell.block(z, Cd.rect2(72.7, 32.9, 93.3, 58.85), G, 8.4, HOUSE, {3: Shell.row(5, 4.4, 5.0, 1.2, 1.9), 0: Shell.row(4, 4.4, 0.7, 1.1, 1.2, {"brow": ""}), 1: [Shell.window(4.4, 1.1, 1.1, 1.2, {"brow": ""}), Shell.window(8.6, 1.1, 1.1, 1.2, {"brow": ""})]},
		no.merged({"skip": [2], "from": {0: 4.6, 1: 4.3}, "hole": Cd.rect2(77.4, 41.8, 88.6, 49.2)}, true))
	Shell.block(z, Cd.rect2(77.0, 41.4, 89.0, 49.6), 7.8, 10.2, {"lean": 0.03, "foot": [], "body": "pt.ma", "frieze": {}, "cap": "cu.bk", "crest": ""},
		{0: Shell.row(5, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 2: Shell.row(5, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 1: Shell.row(3, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 3: Shell.row(3, 2.1, 0.7, 1.1, 1.2, {"brow": ""})}, {"behind": false, "bare": true, "gold": "", "solid": true})
	Shell.hipped(k, "rf.pb", Vector3(83.0, 10.32, 45.5), 7.2, 5.3, 2.9, {"under": "maho", "fin": 1.6})
	Roofs.life(z, Rect2(73.6, 33.9, 18.8, 24.0), 7.8, 1, {"keep": [Rect2(75.6, 40.0, 14.8, 11.0)], "fill": 0.55, "kinds": ["dry", "line", "pots", "birds", "flags", "shade"]})
	# the Treasurer, who sleeps there
	Shell.block(z, Cd.rect2(72.7, 18.8, 93.3, 33.0), G, 5.2, HOUSE, {3: Shell.row(3, 3.8, 2.3, 1.1, 1.7), 0: Shell.row(4, 4.4, 2.3, 1.1, 1.7), 1: Shell.row(3, 3.8, 2.3, 1.1, 1.7)}, no.merged({"skip": [2], "gold": "gilt"}, true))
	Roofs.life(z, Rect2(73.6, 19.8, 18.8, 12.4), 4.6, 2, {"kinds": ["shade", "pots", "bed", "dry", "line", "pots"], "fill": 0.7})
	# the mint: two chimneys, and somebody always at the furnace
	Shell.block(z, Cd.rect2(93.2, 46.4, 117.2, 58.85), G, 6.4, HOUSE, {1: Shell.row(2, 4.6, 2.6, 1.1, 1.7), 0: Shell.row(2, 4.6, 2.6, 1.1, 1.7).map(func(q: Dictionary) -> Dictionary:
		q["x"] = float(q["x"]) - 5.6
		return q)}, no.merged({"skip": [2, 3]}, true))
	for x: float in [107.4, 111.8]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 5.7, 49.6)))
		k.lathe("brkr", PackedVector2Array([v2(0.98, 0.0), v2(0.92, 0.9), v2(0.72, 0.95), v2(0.56, 6.3), v2(0.74, 6.5), v2(0.74, 6.8), v2(0.62, 6.9), v2(0.44, 6.9), v2(0.44, 6.2)]), 8)
		for y: float in [2.4, 4.4]:
			k.lathe("iron", PackedVector2Array([v2(0.72, y - 0.05), v2(0.72, y + 0.05)]), 8)
		k.pop()
		Garden.steam(z, Vector3(x, 12.7, 49.6), 0.4, {"n": 26, "size": 3.4, "up": 1.5, "a": 0.17, "life": 7.0, "col": Color(0.60, 0.58, 0.58), "far": 400.0})
	Roofs.life(z, Rect2(94.2, 51.8, 22.0, 6.4), 5.8, 3, {"kinds": ["cist", "chim", "dry", "catch", "line"], "fill": 0.75})
	# the strongroom has no window. A beast of stone sleeps on its lid
	Shell.block(z, Cd.rect2(93.2, 32.8, 105.2, 46.5), G, 4.9, STRONG, {}, no.merged({"skip": [2, 3]}, true))
	k.bx("cu.gy", 96.2, 4.2, 36.4, 102.6, 4.62, 42.8, 0.06, "b")
	k.put(Parts.glyptodont(k, 4.4, "cu.gy", "cu.gy", "cu.gy"), Transform3D(Basis(Vector3.UP, 0.55), Vector3(99.4, 4.62, 39.6)))


## THE YEAR: which niche is a day's, its lower left corner on the front: w 0..51, d 0 (Sanḍē, the top row)..6
static func cell(w: int, d: int) -> Vector2:
	return v2((WL if w < LEFT else WR - LEFT * PITCH) + w * PITCH, FOOT + (6 - d) * PITCH)


static func day_cell(day: int) -> Vector2:
	return cell((WEEK0 + floori((day + 1) / 7.0)) % 52, posmod(day + 1, 7))      # (day 0 of the clock is a Manḍē)


## a niche with its square of wall, wider at its foot than at its head, as they are cut in the high country
static func _niche(k: Cd, at: Vector2) -> void:
	var c := at.x + PITCH * 0.5
	var y := at.y + 0.12
	var a: Array[Vector3] = [Vector3(at.x, at.y, 0), Vector3(at.x + PITCH, at.y, 0), Vector3(at.x + PITCH, at.y + PITCH, 0), Vector3(at.x, at.y + PITCH, 0)]
	var i: Array[Vector3] = [Vector3(c - 0.215, y, 0), Vector3(c + 0.215, y, 0), Vector3(c + 0.175, y + 0.49, 0), Vector3(c - 0.175, y + 0.49, 0)]
	var d := Vector3(0, 0, -0.32)
	var into: Array[Vector3] = [Vector3.UP, Vector3.LEFT, Vector3.DOWN, Vector3.RIGHT]
	for j in 4:
		var m := (j + 1) % 4
		k.quad(STONE, a[j], a[m], i[m], i[j], Vector3.BACK)
		k.quad("basp", i[j], i[m], i[m] + d, i[j] + d, into[j])
	k.quad("goldn", i[0] + d, i[1] + d, i[2] + d, i[3] + d, Vector3.BACK)


static func _bowl(k: Cd, lit: bool) -> String:
	var nm := "daybowl_%d" % int(lit)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 130.0 if lit else 44.0)
	p.lathe("trav", PackedVector2Array([v2(0.0, 0.0), v2(0.045, 0.0), v2(0.050, 0.012), v2(0.090, 0.052), v2(0.080, 0.056), v2(0.0, 0.040)]), 14)
	if lit:
		p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.046), v2(0.013, 0.062), v2(0.010, 0.088), v2(0.0, 0.122)]), 8)
	return nm


static func _year(z: Node3D) -> void:
	var k: Cd = z.k
	var H := 9.6
	var fr := Transform3D(Basis(Vector3.RIGHT, -atan(LEAN)), Vector3(95.0, G, FRONT + 0.06))
	var top := FOOT + 7.0 * PITCH
	var hw := 2.45                           # half the door's bay
	k.push(fr)
	for q: Array in [[X0, DOOR - hw], [DOOR + hw, X1]]:
		k.bx("poly", float(q[0]) - 0.06, -0.3, -0.36, float(q[1]) + 0.01, 1.3, 0.12, 0.05, "b")
	k.skin(STONE, X0, X1, top, 8.45)
	for q: Array in [[X0, WL], [WL + LEFT * PITCH, DOOR - hw], [DOOR + hw, WR], [WR + (52 - LEFT) * PITCH, X1]]:
		k.skin(STONE, q[0], q[1], 1.3, top)
	k.skin(STONE, WL, WL + LEFT * PITCH, 1.3, FOOT)
	k.skin(STONE, WR, WR + (52 - LEFT) * PITCH, 1.3, FOOT)
	for w in 52:
		for d in 7:
			var at := cell(w, d)
			_niche(k, at)
			var lit: bool = PAID.has([w, d])
			k.put(_bowl(k, lit), Transform3D(Basis.IDENTITY, Vector3(at.x + PITCH * 0.5, at.y + 0.12, -0.17)))
			if lit:
				z.omni(fr * Vector3(at.x + PITCH * 0.5, at.y + 0.30, -0.08), Color(1.0, 0.66, 0.30), 0.10, 1.3, {"nogi": true, "far": 60.0})
	# the door, in five steps of black stone
	var door := {"s": DOOR, "w": 2.4, "h": 3.6, "head": "trap", "n": 2, "orders": [[0.30, 0.07, "basp"], [0.05, 0.04, "goldn"], [0.24, 0.07, "basp"], [0.05, 0.04, "goldn"]], "rev": "basp", "deep": 0.44, "sill": "cu.bk"}
	k.skin(STONE, DOOR - hw, DOOR + hw, -0.2, top, [Cd.hole(door)])
	k.opening(door)
	# the eight things a debt can be paid in, over it, no larger than a hand
	k.push(Transform3D(Basis.IDENTITY, Vector3(DOOR, 5.35, 0.0)))
	Parts.raised(k, "basp", PackedVector2Array([v2(-2.02, -0.27), v2(2.02, -0.27), v2(2.02, 0.27), v2(-2.02, 0.27)]), 0.0, 0.05)
	for j in 8:
		k.put(Craft.sign_of(k, j, "bron", 0.17, 0.018, "bron"), Transform3D(Basis.IDENTITY, Vector3(-1.72 + 0.491 * j, 0.0, 0.05)))
	k.pop()
	# the realm's measures: a pace of bronze by the door, and on the ground the three bowls that settle what a bushel is
	k.bx("bron", DOOR + hw + 0.55, 1.47, 0.02, DOOR + hw + 2.75, 1.53, 0.075, 0.006)
	for i in 9:
		k.bx("bron", DOOR + hw + 0.55 + 0.275 * i - 0.008, 1.41 if i % 4 == 0 else 1.44, 0.02, DOOR + hw + 0.55 + 0.275 * i + 0.008, 1.56, 0.082, 0.0)
	# the frieze, the coping, what is behind them
	k.bx(STONE, X0 - 0.05, 7.30, -0.02, X1 + 0.05, 7.46, 0.10, 0.02, "n")
	k.push(Transform3D(Basis.IDENTITY, Vector3(X0, 0, 0.0)))
	Shell._frieze(k, HOUSE["frieze"], X1 - X0, H - 1.16, H, 0.0, 0.0)
	k.pop()
	for s: float in [X0, X1]:
		k.quad("pt.wh", Vector3(s, 5.0, -0.72), Vector3(s, 5.0, 0.0), Vector3(s, H, 0.0), Vector3(s, H, -0.72), Vector3(signf(s), 0, 0))
		k.quad(STONE, Vector3(s, -0.3, -0.5), Vector3(s, -0.3, 0.0), Vector3(s, 5.0, 0.0), Vector3(s, 5.0, -0.5), Vector3(signf(s), 0, 0))
	k.quad("pt.wh", Vector3(-1.8, 6.6, -0.72), Vector3(X1, 6.6, -0.72), Vector3(X1, H, -0.72), Vector3(-1.8, H, -0.72), Vector3.FORWARD)
	k.quad("pt.wh", Vector3(X0, 8.4, -0.72), Vector3(-1.8, 8.4, -0.72), Vector3(-1.8, H, -0.72), Vector3(X0, H, -0.72), Vector3.FORWARD)
	k.bx("cu.bk", X0 - 0.2, H - 0.01, -0.92, X1 + 0.2, H + 0.14, 0.26, 0.02)
	k.sol_box(X0, 0.0, -0.45, DOOR - 1.2, H, 0.10)
	k.sol_box(DOOR + 1.2, 0.0, -0.45, X1, H, 0.10)
	k.sol_box(DOOR - 1.2, 3.6, -0.45, DOOR + 1.2, H, 0.06)
	k.pop()
	# the bowls
	k.push(Transform3D(Basis.IDENTITY, Vector3(95.0 + DOOR + hw + 5.0, G, FRONT + 0.60)))
	k.bx("trav", -1.25, -0.1, -0.36, 1.25, 0.72, 0.36, 0.03, "b")
	for q: Array in [[-0.72, 0.30], [0.12, 0.235], [0.80, 0.17]]:
		var r: float = q[1]
		k.lathe_at("basp", v2(q[0], 0.0), PackedVector2Array([v2(r + 0.05, 0.71), v2(r + 0.05, 0.80), v2(r, 0.80), v2(r * 0.94, 0.62), v2(r * 0.6, 0.735), v2(0.0, 0.735)]), 28)
	k.sol_box(-1.25, 0.0, -0.36, 1.25, 0.8, 0.36)
	k.pop()
	# two lanterns by the door
	for s: float in [-1.0, 1.0]:
		var p := fr * Vector3(DOOR + s * 2.18, 4.55, 0.42)
		k.put(Parts.glass_lamp(k, 0.4, 1.1, "ln.cm", "bron"), Transform3D(Basis.IDENTITY, p))
		k.tube("bron", PackedVector3Array([p + Vector3(0, 0.02, -0.46), p + Vector3(0, 0.12, -0.20), p + Vector3(0, 0.02, 0.03)]), 0.018, 6, true)
		z.omni(Vector3(p.x, p.y - 1.0, p.z + 0.5), WARM, 1.4, 8.0, EVE)
	for x: float in [77.1, 91.8, 103.6, 112.5]:
		z.omni(Vector3(x, 0.6, 61.6), Color(1.0, 0.86, 0.66), 0.8, 7.0, EVE)
	# TODAY: a frame of bronze is hung round the day's niche in the morning, and a lamp stands in it until the books are closed
	var f := Cd.new()
	var line := PackedVector2Array([v2(-0.215, 0.0), v2(-0.175, 0.49), v2(0.175, 0.49), v2(0.215, 0.0)])
	f.mould("bron", Cd.grow(line, 0.012, true), Cd.prof_flat(0.0, 0.034, 0.030, 0.006), true)
	f.lathe_at("trav", v2(0.0, -0.17), PackedVector2Array([v2(0.0, 0.001), v2(0.050, 0.001), v2(0.100, 0.058), v2(0.0, 0.058)]), 14)
	f.lathe_at("g.flame", v2(0.0, -0.17), PackedVector2Array([v2(0.0, 0.050), v2(0.015, 0.068), v2(0.011, 0.098), v2(0.0, 0.140)]), 8)
	var place := func(day: int) -> Transform3D:
		var at := day_cell(day)
		return fr * Transform3D(Basis.IDENTITY, Vector3(at.x + PITCH * 0.5, at.y + 0.12, 0.001))
	var today: Node3D = z.mover("Today", f, place.call(0))
	var first := day_cell(0)
	var glow: Light3D = z.omni(fr * Vector3(first.x + PITCH * 0.5, first.y + 0.32, 0.10), Color(1.0, 0.66, 0.30), 0.16, 1.7, {"nogi": true, "far": 60.0})
	var seen := [0]
	z.tick(func(_dt: float) -> void:
		var day: int = z.host.sim_day if z.host != null else 0
		if day != int(seen[0]):
			seen[0] = day
			var xf: Transform3D = place.call(day)
			today.transform = xf
			if glow != null:
				glow.position = xf * Vector3(0, 0.20, 0.10))
	z.thing({"id": "mint.front", "p": Vector3(93.5, 1.4, 59.8), "kind": "read", "reach": 5.0})
	z.thing({"id": "mint.measures", "p": Vector3(87.2, 0.2, 59.9), "kind": "read", "reach": 2.6})


# ------------------------------------------------------------------ the Chancellery
static func _chancellery(z: Node3D) -> void:
	var k: Cd = z.k
	var y0 := -0.5
	var st: Dictionary = HOUSE.duplicate(true)
	st["foot"] = [["poly", 1.0, 0.09]]
	var shut := func(xs: Array, mid: float) -> Array:
		return xs.map(func(x: float) -> Dictionary: return {"x": mid - x, "y": 0.2, "w": 2.0, "h": 3.4, "head": "trap", "n": 2, "orders": JAMB.duplicate(true), "rev": "pt.bk", "deep": 0.46, "shut": true, "sill": "cu.bk", "brow": "wh"})
	var a: Array = Shell.block(z, Cd.rect2(100.8, 102.8, 120.7, 127.8), y0, HIGH, st, {0: shut.call([EIGHT[0], EIGHT[1], EIGHT[3], EIGHT[4]], 110.75), 3: Shell.row(4, 5.0, 2.6, 1.5, 3.2), 2: Shell.row(3, 4.6, 1.0, 1.0, 1.0)},
		{"skip": [1], "from": {2: 5.3}, "gold": "gilt", "solid": true, "doors": {"seals.hall": {"head": "trap", "n": 2, "rev": "pt.bk", "orders": JAMB.duplicate(true), "brow": "wh"}}})
	var b: Array = Shell.block(z, Cd.rect2(120.5, 102.8, 133.2, 140.85), y0, HIGH, st, {0: shut.call([EIGHT[5], EIGHT[6], EIGHT[7]], 126.85), 1: Shell.row(6, 5.6, 2.8, 1.5, 2.9), 2: Shell.row(2, 4.4, 5.4, 1.2, 1.7)},
		{"skip": [3], "behind": false, "gold": "gilt", "solid": true})
	for q: Array in [[a[0], [EIGHT[0], EIGHT[1], EIGHT[3], EIGHT[4]], 120.7], [b[0], [EIGHT[5], EIGHT[6], EIGHT[7]], 133.2]]:
		k.push((q[0] as Dictionary)["fr"])
		for x: float in q[1]:
			k.put(_leaves(k, roundi(x) % 3), Transform3D(Basis.IDENTITY, Vector3(float(q[2]) - x, 0.2, -0.45)))
		k.pop()
	var st2: Dictionary = st.duplicate()
	st2["foot"] = []
	Shell.wall(z, v2(120.7, 127.6), v2(120.7, 140.6), v2(100.0, 134.0), 4.8, HIGH, st2, Shell.row(2, 5.0, 1.2, 1.1, 1.2), {"ends": [false, false], "t": 0.5})
	Shell.block(z, Cd.rect2(100.8, 127.6, 120.7, 140.85), y0, 5.9, st, {3: Shell.row(2, 4.8, 2.4, 1.2, 1.7), 2: Shell.row(4, 4.6, 3.65, 0.9, 0.95, {"brow": ""})}, {"skip": [0, 1], "behind": false, "gold": "", "solid": true})
	Roofs.life(z, Rect2(101.6, 128.6, 18.2, 11.4), 5.3, 11, {"keep": [Rect2(115.4, 129.6, 3.4, 3.4)], "fill": 0.72, "kinds": ["line", "dry", "bed", "pots", "cist", "shade", "dry"]})
	Roofs.life(z, Rect2(121.6, 104.0, 10.6, 36.0), HIGH - 0.6, 12, {"fill": 0.5})
	Roofs.life(z, Rect2(101.8, 104.0, 18.0, 22.8), HIGH - 0.6, 13, {"fill": 0.4, "kinds": ["dry", "line", "pots", "shade", "birds"]})
	# the wax-house chimney. It boiled over once; nobody has had the heart to scrape it off
	k.push(Transform3D(Basis.IDENTITY, Vector3(117.0, 5.2, 131.2)))
	k.lathe("pt.wh", PackedVector2Array([v2(0.95, 0.0), v2(0.78, 4.2), v2(0.92, 4.35), v2(0.92, 4.62), v2(0.50, 4.62), v2(0.50, 4.0)]), 28)
	var rows: Array = []
	var n := 72
	for r in 7:
		var row := PackedVector3Array()
		for i in n + 1:
			var u := TAU * i / n
			var run := 0.22 + 0.9 * pow(maxf(0.0, sin(u * 3.0 + 0.6)), 6.0) + 1.7 * pow(maxf(0.0, sin(u * 5.0 + 2.0)), 15.0) + 0.5 * pow(maxf(0.0, sin(u * 11.0)), 9.0)
			var y := 4.70 - (run + 0.1) * maxf(0.0, (r - 1) / 5.0) if r > 0 else 4.70
			var rad: float = 0.52 if r == 0 else (0.96 if y > 4.25 else lerpf(0.95, 0.78, clampf(y / 4.2, 0.0, 1.0)) + 0.030 * (1.0 - 0.9 * float(r == 6)))
			row.append(Vector3(cos(u) * rad, y, sin(u) * rad))
		rows.append(row)
	k.sheet("lq.ox", rows, true, 1.0, true)
	k.pop()
	Garden.steam(z, Vector3(117.0, 10.0, 131.2), 0.35, {"n": 20, "size": 2.4, "up": 1.0, "a": 0.12, "life": 6.0, "col": Color(0.86, 0.80, 0.78), "far": 300.0})
	for x: float in [105.8, 111.0, 116.5, 124.2, 129.8]:
		z.omni(Vector3(x, 1.0, 100.6), Color(1.0, 0.84, 0.64), 1.1, 7.5, EVE)
	z.thing({"id": "seals.front", "p": Vector3(107.6, 1.1, 102.3), "kind": "read", "reach": 3.4})


## a door that has been shut for good: two leaves of old walnut with bronze straps, a cord drawn through both rings, and on the knot the seal, in red wax
static func _leaves(k: Cd, v: int) -> String:
	var nm := "sealed_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 200.0)
	p.plate("wal", Cd.outline("trap", 2.02, 3.42, 2), 0.0)
	for i in 9:
		var x := -0.84 + 0.21 * i
		if i == 4:
			continue
		p.bx("blkw", x - 0.006, 0.02, 0.0, x + 0.006, 3.38, 0.003, 0.0, "nb")
	p.bx("blkw", -0.012, 0.0, 0.0, 0.012, 3.40, 0.004, 0.0, "nb")
	for y: float in [0.34, 1.62, 2.92]:
		for s: float in [-1.0, 1.0]:
			p.bx("bron", minf(s * 0.05, s * 0.90), y - 0.045, 0.0, maxf(s * 0.05, s * 0.90), y + 0.045, 0.014, 0.004, "n")
			for i in 4:
				p.ball("bron", Vector3(s * (0.14 + 0.23 * i), y, 0.014), 0.020, 8, 1.0)
	for s: float in [-1.0, 1.0]:      # the rings
		p.lathe_z("bron", Vector3(s * 0.17, 1.30, 0.0), 0.055, 0.028, 16)
		var ring := PackedVector3Array()
		for i in 19:
			var a := TAU * i / 18.0
			ring.append(Vector3(s * 0.17 + 0.072 * sin(a), 1.225 + 0.072 * cos(a), 0.036))
		p.tube("bron", ring, 0.009, 6)
	var cord := "sk.ox"
	var sag := 0.02 + 0.015 * v
	for j in 2:
		var line := PackedVector3Array()
		for i in 9:
			var t := i / 8.0
			line.append(Vector3(lerpf(-0.17, 0.17, t), 1.155 - (sag + 0.02 * j) * 4.0 * t * (1.0 - t), 0.046 + 0.004 * j))
		p.tube(cord, line, 0.0065, 5)
	var at := Vector3(0.012 * (v - 1), 1.128 - sag, 0.052)
	for s: float in [-1.0, 1.0]:
		p.tube(cord, PackedVector3Array([at, at + Vector3(s * 0.018, -0.10, 0.0), at + Vector3(s * (0.030 + 0.012 * v), -0.24 - 0.03 * s, -0.012)]), [0.006, 0.006, 0.010], 5, true)
	var wax := PackedVector2Array()
	for i in 22:
		var a := TAU * i / 22.0
		wax.append(v2(cos(a), sin(a)) * (0.040 + 0.005 * sin(a * 3.0 + v) + 0.003 * sin(a * 7.0 + 2.0 * v)))
	p.push(Transform3D(Basis.IDENTITY, at))
	Parts.raised(p, "lq.cr", wax, -0.004, 0.012)
	Parts.raised(p, "lq.ox", Cd.ring(20, 0.026), 0.012, 0.0145)
	p.pop()
	return nm
