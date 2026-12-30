extends RefCounted
## The working half of the Grand Vizier's house (cd_z_vizier.gd; second version, 2026-12-25): the Ledger Hall and the clerks' house, and the small plain things that stand
## about in all of it. THE LEDGER HALL: along its south side nine hundred and twenty pigeon-holes full of rolled accounts, the older the paper the darker, filed by their
## dates and by nothing else. In the eighth year somebody stepped back and saw what they were turning into: the Pleasure Dome, across its pool, as in an old photograph.
## Since then one can read off it what will be owed. It is not finished: the holes for the right-hand tower are still empty, and nobody may fill them in ahead. Before it lies
## the old state barge on trestles, its gilding scraped off and sold, loaded to the gunwale with ledgers there was no room for; on the north wall is the account of every
## reign as one line, black above nothing and red below, which has come down the wall and gone on over the floor; on the east wall an abacus as high as a man that has
## hung out of true since the ninth reign, so that whatever is paid back comes home by itself; and twelve desks.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Seals := preload("res://citadel/cd_z_seals.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Old := preload("res://citadel/cd_old.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(0.97, 0.965, 1.0)
const LIME := "lime.w"
const BLUE := "lw.#456b94"               # the ledger hall: the court's own blue, thinned (it was left over)
const GREEN := "lw.#546f6a"              # the clerks' house: it rests the eyes
const OAK := "oak"
const DARK := "oak.d"
const TAR := "tarr"
const PEN := "pt.#1f1914"
const RULE := "pt.#9a9488"
const MADDER := "pt.#5a1a17"
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "lime.w", "sill": "cu.sl"}
# the ship: its middle, its length, half its breadth, its deck
const SHIP := Vector3(-8.2, 0.0, 3.2)
const LONG := 14.0
const HALF := 1.7
const DECK := 1.78
# the pigeon-holes: the two doors stand exactly 44 of them apart
const PW := 24.0 / 44.0
const PH := 0.46
const X0 := -11.0 - 9.5 * PW
const COLS := 62
const ROWS := 15
const FOOT := 0.5
const DEEP := 0.42
const DOORS := [8, 52]                   # the first of the three columns left out for each door (five rows high), counted from the west
const MIDDLE := X0 + 33.5 * PW
const FULL := 36                         # so many columns are full, counted as one looks at them, from the left (the east) ...
const LAST := 10                         # ... and of the next so many holes, from below


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_hall(z)
	_debts(z)
	_ship(z)
	_line(z)
	_abacus(z)
	_desks(z)
	_clerks(z)


# ------------------------------------------------------------------ small things
## a pot of ink with a pen in it: black ones of slate, red ones of clay
static func pot(k: Cd, red := false) -> String:
	var nm := "inkpot_%s" % ("r" if red else "k")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("jar" if red else "cu.#2a2725", PackedVector2Array([v2(0.0, 0.0), v2(0.052, 0.0), v2(0.064, 0.02), v2(0.066, 0.055), v2(0.050, 0.082), v2(0.034, 0.092), v2(0.040, 0.104), v2(0.030, 0.104), v2(0.028, 0.084)]), 16)
	p.lathe(MADDER if red else "pt.#0f0e0d", PackedVector2Array([v2(0.030, 0.086), v2(0.0, 0.086)]), 12)
	p.tube("pt.#a99f8c", PackedVector3Array([Vector3(0.01, 0.05, 0.0), Vector3(-0.055, 0.21, 0.02), Vector3(-0.092, 0.32, 0.037)]), 0.003, 5)
	for s: float in [-1.0, 1.0]:
		p.sheet("pt.#8d8473", [PackedVector3Array([Vector3(-0.045, 0.18, 0.016), Vector3(-0.045, 0.18, 0.016)]), PackedVector3Array([Vector3(-0.062, 0.225, 0.024), Vector3(-0.062 + s * 0.017, 0.215, 0.024 + s * 0.008)]), PackedVector3Array([Vector3(-0.078, 0.28, 0.032), Vector3(-0.078 + s * 0.019, 0.268, 0.032 + s * 0.009)]), PackedVector3Array([Vector3(-0.094, 0.325, 0.038), Vector3(-0.094, 0.325, 0.038)])], false, s, true)
	return nm


## a stub of tallow in an iron pan. It is lit at dusk
static func candle(k: Cd) -> String:
	if k.has_part("viz_candle"):
		return "viz_candle"
	var p := k.piece("viz_candle", 60.0)
	k.shadeless("viz_candle")
	p.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.050, 0.0), v2(0.066, 0.016), v2(0.063, 0.018), v2(0.048, 0.006), v2(0.022, 0.006), v2(0.022, 0.030), v2(0.0, 0.030)]), 18)
	p.tube("iron", PackedVector3Array([Vector3(0.060, 0.012, 0.0), Vector3(0.082, 0.020, 0.0), Vector3(0.098, 0.012, 0.0), Vector3(0.088, 0.002, 0.0), Vector3(0.062, 0.006, 0.0)]), 0.004, 5)
	p.lathe("mu.#b5a988", PackedVector2Array([v2(0.024, 0.026), v2(0.0165, 0.034), v2(0.0160, 0.108), v2(0.011, 0.114), v2(0.0, 0.110)]), 12)
	p.tube("pt.#14120f", PackedVector3Array([Vector3(0, 0.108, 0), Vector3(0.0015, 0.121, 0)]), 0.0014, 4)
	p.lathe("ln.#e8a456", PackedVector2Array([v2(0.0, 0.116), v2(0.0055, 0.126), v2(0.0060, 0.138), v2(0.0034, 0.156), v2(0.0, 0.170)]), 8)
	return "viz_candle"


## a bowl of soup
static func bowl(k: Cd) -> String:
	if k.has_part("viz_bowl"):
		return "viz_bowl"
	var p := k.piece("viz_bowl", 40.0)
	p.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(0.052, 0.0), v2(0.054, 0.010), v2(0.088, 0.030), v2(0.112, 0.062), v2(0.116, 0.068), v2(0.110, 0.067), v2(0.086, 0.034), v2(0.0, 0.020)]), 28)
	p.lathe("gz.#4a3519", PackedVector2Array([v2(0.101, 0.052), v2(0.0, 0.052)]), 24)
	return "viz_bowl"


## a ledger that lies: w (x) by l (z) by t, its back to -x, its foot at y 0
static func volume(k: Cd, w: float, l: float, t: float, j: int) -> void:
	var hue: String = ["le.#6d5b43", "le.#3d3227", "le.#857459", "le.#2c241c", "le.#5a4b38", "le.#776750"][posmod(j, 6)]
	k.bx("pack.o", -w * 0.5 + 0.012, 0.004, -l * 0.5 + 0.008, w * 0.5 - 0.008, t - 0.004, l * 0.5 - 0.008, 0.0, "tb")
	k.bx(hue, -w * 0.5, 0.0, -l * 0.5, w * 0.5, 0.005, l * 0.5, 0.0, "b")
	k.bx(hue, -w * 0.5, t - 0.005, -l * 0.5, w * 0.5, t, l * 0.5, 0.0)
	k.bx(hue, -w * 0.5 - 0.004, 0.0, -l * 0.5, -w * 0.5 + 0.004, t, l * 0.5, 0.0, "b")


## ledgers piled up, seven sorts of pile. -> the part's name; its height is PILES[j]
const PILES := [0.42, 0.63, 0.29, 0.77, 0.55, 0.90, 0.36]
static func pile(k: Cd, j: int) -> String:
	var nm := "viz_pile_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + j
	var y := 0.0
	var i := 0
	while y < float(PILES[j]) - 0.03:
		var t := minf(rng.randf_range(0.045, 0.105), float(PILES[j]) - y)
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.10, 0.10) + (PI if rng.randf() < 0.5 else 0.0)), Vector3(rng.randf_range(-0.02, 0.02), y, rng.randf_range(-0.02, 0.02))))
		volume(p, rng.randf_range(0.27, 0.35), rng.randf_range(0.38, 0.47), t, rng.randi_range(0, 5))
		p.pop()
		y += t
		i += 1
	return nm


## a plain chair
static func chair(k: Cd) -> String:
	if k.has_part("viz_chair"):
		return "viz_chair"
	var p := k.piece("viz_chair")
	for s: float in [-1.0, 1.0]:
		p.bx(TAR, s * 0.20 - 0.017, 0.0, 0.17, s * 0.20 + 0.017, 0.45, 0.204, 0.004)
		p.bx(TAR, s * 0.20 - 0.017, 0.0, -0.204, s * 0.20 + 0.017, 1.24, -0.17, 0.004)
		p.bx(TAR, s * 0.20 - 0.012, 0.20, -0.17, s * 0.20 + 0.012, 0.225, 0.17, 0.0)
	p.bx(TAR, -0.23, 0.45, -0.21, 0.23, 0.478, 0.22, 0.006)
	for y: float in [0.72, 0.84, 0.96, 1.08, 1.20]:
		p.bx(TAR, -0.20, y - 0.012, -0.195, 0.20, y + 0.012, -0.178, 0.0)
	p.sol_box(-0.22, 0, -0.21, 0.22, 0.95, 0.21)
	return "viz_chair"


## a ladder of plain poles: its foot at z 0, its head at z -lean
static func ladder(k: Cd, h: float, lean: float) -> String:
	var nm := "vizladder_%d" % roundi(h * 100.0)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	for s: float in [-0.21, 0.21]:
		p.tube("wd.#6b6250", PackedVector3Array([Vector3(s, 0.0, 0), Vector3(s * 0.90, h, -lean)]), 0.024, 7, true)
	var n := int(h / 0.29)
	for j in range(1, n):
		var t := (j + 0.3) / n
		p.tube("wd.#7b715d", PackedVector3Array([Vector3(-0.235, h * t, -lean * t), Vector3(0.235, h * t, -lean * t)]), 0.015, 6, true)
	return nm


## a black cat that sits and looks at what is before it (-z is its back)
static func cat(k: Cd) -> String:
	if k.has_part("vz_cat"):
		return "vz_cat"
	var p := k.piece("vz_cat")
	var FUR := "wo.#171513"
	p.tube(FUR, PackedVector3Array([Vector3(0, 0.030, -0.075), Vector3(0, 0.075, -0.070), Vector3(0, 0.150, -0.030), Vector3(0, 0.225, 0.010), Vector3(0, 0.275, 0.022)]), PackedFloat32Array([0.062, 0.088, 0.076, 0.055, 0.040]), 14, true)
	for s: float in [-1.0, 1.0]:
		p.ball(FUR, Vector3(s * 0.055, 0.050, -0.035), 0.050, 10, 1.0)
		p.tube(FUR, PackedVector3Array([Vector3(s * 0.030, 0.19, 0.030), Vector3(s * 0.028, 0.09, 0.050), Vector3(s * 0.028, 0.012, 0.056), Vector3(s * 0.028, 0.010, 0.082)]), PackedFloat32Array([0.026, 0.017, 0.014, 0.013]), 8, true)
	var tail := PackedVector3Array()
	for i in 12:
		var a := -1.75 + 2.5 * i / 11.0
		tail.append(Vector3(cos(a) * 0.125, 0.018, sin(a) * 0.125 - 0.03))
	p.tube(FUR, tail, PackedFloat32Array([0.022, 0.021, 0.020, 0.019, 0.018, 0.018, 0.017, 0.016, 0.015, 0.013, 0.010, 0.006]), 8, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.312, 0.036)))      # (its head, bent)
	p.ball(FUR, Vector3.ZERO, 0.050, 14, 0.90)
	p.ball(FUR, Vector3(0, -0.012, 0.040), 0.024, 10, 0.8)
	for s: float in [-1.0, 1.0]:
		p.lathe_at(FUR, v2(s * 0.028, -0.004), PackedVector2Array([v2(0.020, 0.030), v2(0.012, 0.054), v2(0.0, 0.076)]), 6)
	p.pop()
	return "vz_cat"


## a bill on its thread, four sorts; it hangs from its origin and the wind knows it
static func bill(k: Cd, j: int) -> String:
	var nm := "bill_%d" % j
	if k.has_part(nm):
		return nm
	var l: float = [0.09, 0.22, 0.05, 0.36][j]
	var w: float = [0.044, 0.036, 0.052, 0.040][j]
	var h: float = [0.17, 0.21, 0.14, 0.26][j]
	var p := k.piece(nm, 60.0)
	p.piece_of("bill", Vector3(-0.0022, -l, 0), Vector3(0.0022, -l, 0), Vector3(0.0022, 0, 0), Vector3(-0.0022, 0, 0), Rect2(0.02, 0.02, 0.01, 0.01))
	var bend := 0.018 * (1.0 if j % 2 else -1.0)
	p.piece_of("bill", Vector3(-w, -l - h * 0.5, bend), Vector3(w, -l - h * 0.5, bend), Vector3(w, -l, 0), Vector3(-w, -l, 0), Rect2(0, 0, 1, 0.5))
	p.piece_of("bill", Vector3(-w, -l - h, -bend * 0.4), Vector3(w, -l - h, -bend * 0.4), Vector3(w, -l - h * 0.5, bend), Vector3(-w, -l - h * 0.5, bend), Rect2(0, 0.5, 1, 0.5))
	return nm


## one that has come down
static func fallen(k: Cd) -> String:
	if k.has_part("fallen"):
		return "fallen"
	var p := k.piece("fallen", 45.0)
	p.piece_of("bill.f", Vector3(-0.045, 0, 0.09), Vector3(0.045, 0.004, 0.09), Vector3(0.045, 0.0, 0.0), Vector3(-0.045, 0.003, 0.0), Rect2(0, 0.5, 1, 0.5))
	p.piece_of("bill.f", Vector3(-0.045, 0.003, 0.0), Vector3(0.045, 0.0, 0.0), Vector3(0.045, 0.010, -0.09), Vector3(-0.045, 0.006, -0.09), Rect2(0, 0, 1, 0.5))
	return "fallen"


## a window that was not paid for: scratched into the lime (as on the outer walls, cd_shell_vizier.gd), x its middle, y its sill's under side, s times 1.9 x 2.5 m
static func none(k: Cd, x: float, y: float, s := 1.0) -> void:
	var l := PackedVector2Array()
	for q: Array in [[0.92, 0.12], [0.92, 0.25], [0.79, 0.25], [0.74, 2.08], [0.77, 2.08], [0.77, 2.17], [0.835, 2.17], [0.835, 2.26], [0.90, 2.26], [0.90, 2.35]]:
		l.append(v2(q[0], q[1]))
	for j in range(l.size() - 1, -1, -1):
		l.append(v2(-l[j].x, l[j].y))
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, 1.0)), Vector3(x, y - 0.12 * s, 0.0)))
	k.plate("graff.wi", l, 0.006, {"pic": true, "box": Rect2(-0.95, 0.0, 1.90, 2.50)})
	k.pop()


# ------------------------------------------------------------------ the hall itself
static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var wins: Array = []
	for x: float in [-15.0, -12.0, -9.0, -6.4]:      # over the small audience
		wins.append(_pane(x, 7.35, 1.3, 1.2, 0.62))
	for x: float in [-3.1, -0.4, 2.3, 5.0, 7.7]:       # over the court they may come lower
		wins.append(_pane(x, 5.5, 1.5, 3.05, 0.85))
	for x: float in [11.0, 14.0, 17.0]:                # over the study
		wins.append(_pane(x, 7.35, 1.3, 1.2, 0.62))
	var r := Rooms.dress(z, "vizier.ledgers", {"floor": {"key": "inkf"}, "bands": [[0.0, 0.16, DARK], [0.16, 99.0, BLUE]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": DARK, "bracket": DARK, "gold": DARK, "gap": 2.4, "board": OAK, "h": 0.55, "w": 0.30}}, {"win": {0: wins}})
	for j: int in [1, 3]:      # two rows of windows that were not paid for
		Sets.on(z, r, j, func(_L: float) -> void:
			for i in 5:
				none(k, -5.0 + 2.5 * i, 5.15, 0.92)
				if j == 3:
					none(k, -5.0 + 2.5 * i, 1.05, 0.92))
	for q: Array in [[7.9, 0.0], [7.9, 4.0], [14.5, 0.0], [14.5, 4.0], [-4.9, 3.2], [-12.0, 3.2]]:
		k.put(Old.hoop(k, 4.05, 0.56), Transform3D(Basis(Vector3.UP, float(q[0])), Vector3(q[0], 8.46, q[1])))
		z.omni(Vector3(q[0], 4.20, q[1]), TALLOW, 1.8, 10.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.10, "spec": 0.2})
	z.omni(Vector3(2.0, 2.7, -6.5), DAY, 0.40, 4.5, {"role": "day", "gi": 0.5, "fog": 0.2})      # (the way in from the court)
	z.probe(Vector3(-8.0, 4.5, 2.5), Vector3(18.4, 9.3, 13.4), {"interior": true, "box": true, "off": Vector3(1.0, 1.2, -4.2)})
	z.probe(Vector3(10.0, 4.5, 2.5), Vector3(18.4, 9.3, 13.4), {"interior": true, "box": true, "off": Vector3(0.0, -1.6, -1.0)})


static func _pane(x: float, y: float, w: float, h: float, e: float) -> Dictionary:
	return {"x": x - 1.0, "y": y, "w": w, "h": h, "head": "trap", "orders": [[0.13, -0.03, DARK]], "rev": BLUE, "deep": 0.7, "open": true, "sill": "cu.sl", "lamp": [DAY, e * 2.6, 17.0, 0.6]}


# ------------------------------------------------------------------ the debts
## how old the paper is of the roll that lies at (column, row) of the picture, four columns and four rows to a hole, from the upper left as one looks at it: 0 the oldest
static func ages() -> PackedByteArray:
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://citadel/data/art/debts.png"))
	im.convert(Image.FORMAT_L8)
	var out := PackedByteArray()
	out.resize(COLS * 4 * ROWS * 4)
	for y in ROWS * 4:
		for x in COLS * 4:
			out[y * COLS * 4 + x] = clampi(roundi(im.get_pixel(x, y).r * 255.0 / 60.0), 0, 4)
	return out


static func _debts(z: Node3D) -> void:
	var k: Cd = z.k
	var r: Dictionary = z.rec("vizier.ledgers")
	var x1 := X0 + COLS * PW
	var top := FOOT + ROWS * PH
	var over := FOOT + 5 * PH        # over the doors
	var gap := func(c: int) -> bool:
		return (c >= int(DOORS[0]) and c < int(DOORS[0]) + 3) or (c >= int(DOORS[1]) and c < int(DOORS[1]) + 3)
	var runs: Array = [[X0, X0 + PW * int(DOORS[0])], [X0 + PW * (int(DOORS[0]) + 3), X0 + PW * int(DOORS[1])], [X0 + PW * (int(DOORS[1]) + 3), x1]]
	var at: float = X0 + PW * (COLS - 1 - FULL + 0.5)      # (the hole that is being filled)
	Sets.on(z, r, 2, func(_L: float) -> void:      # (its x runs west: a place x of the zone is at 1 - x)
		var B := DARK
		var HOLE := "pt.#15120f"
		k.quad(HOLE, Vector3(1.0 - x1, over, 0.012), Vector3(1.0 - X0, over, 0.012), Vector3(1.0 - X0, top, 0.012), Vector3(1.0 - x1, top, 0.012), Vector3(0, 0, 1))
		for q: Array in runs:
			var a := 1.0 - float(q[1])
			var b := 1.0 - float(q[0])
			k.quad(HOLE, Vector3(a, FOOT, 0.012), Vector3(b, FOOT, 0.012), Vector3(b, over, 0.012), Vector3(a, over, 0.012), Vector3(0, 0, 1))
			k.bx(B, a - 0.012, 0.0, 0.0, b + 0.012, 0.10, DEEP - 0.03, 0.0, "b")
			k.bx(B, a - 0.012, 0.10, 0.0, b + 0.012, FOOT - 0.012, DEEP, 0.0, "b")
			var n := roundi((b - a) / (PW * 2.0))
			for i in n:      # drawers under it for what is in dispute
				var c := a + (b - a) * (i + 0.5) / n
				k.bx(B, c - (b - a) / n * 0.5 + 0.03, 0.14, DEEP, c + (b - a) / n * 0.5 - 0.03, 0.45, DEEP + 0.014, 0.003, "b")
				k.lathe_z("iron", Vector3(c, 0.30, DEEP + 0.012), 0.022, 0.030, 10)
			for i in 5:
				k.bx(B, a - 0.010, FOOT + PH * i - 0.011, 0.012, b + 0.010, FOOT + PH * i + 0.011, DEEP - 0.004, 0.0, "nb")
			k.sol_box(a, 0.0, 0.0, b, top, DEEP)
		for i in range(5, ROWS + 1):
			k.bx(B, 1.0 - x1 - 0.010, FOOT + PH * i - 0.011, 0.012, 1.0 - X0 + 0.010, FOOT + PH * i + 0.011, DEEP - 0.004, 0.0, "n")
		k.sol_box(1.0 - x1, over, 0.0, 1.0 - X0, top, DEEP)
		for c in COLS + 1:
			var inside: bool = gap.call(c) and gap.call(c - 1)
			var x := 1.0 - (X0 + PW * c)
			var foot := over if inside else (0.0 if gap.call(c) or gap.call(c - 1) else FOOT)
			k.bx(B, x - 0.011, foot, 0.012, x + 0.011, top, DEEP, 0.0, "nb")
		k.bx(B, 1.0 - x1 - 0.06, top, 0.0, 1.0 - X0 + 0.06, top + 0.10, DEEP + 0.06, 0.008, "n")
		# the rolls
		for j in 5:
			_roll(k, j)
		var age := ages()
		var rng := RandomNumberGenerator.new()
		rng.seed = 900
		for c in COLS:
			var from_left := COLS - 1 - c
			for i in ROWS:
				if (i < 5 and gap.call(c)) or from_left > FULL or (from_left == FULL and i >= LAST):
					continue
				var hx := X0 + PW * (c + 0.5)
				var hy := FOOT + PH * i + 0.011
				for q in 16:
					if from_left == FULL and i == LAST - 1 and q > 8:
						continue
					if rng.randf() < 0.004:
						continue
					var up := q / 4
					var x := hx + (q % 4 - 1.5 + (0.25 if up % 2 else -0.25)) * 0.118
					var y := hy + 0.0555 + up * 0.0955
					var row := ROWS * 4 - 1 - (i * 4 + up)
					var what := age[row * COLS * 4 + from_left * 4 + (3 - q % 4)]
					var there := Vector3(1.0 - x + rng.randf_range(-0.003, 0.003), y, DEEP - 0.045 + rng.randf_range(-0.030, 0.016))
					k.put("debt_%d" % what, Transform3D(Basis.from_scale(Vector3(rng.randf_range(0.97, 1.05), rng.randf_range(0.93, 1.0), 1.0)) * Basis(Vector3(0, 0, 1), rng.randf() * TAU), there))
					if q == 8 + (c * 5 + i * 3) % 8:
						k.put(_slip(k, clampi(what - 1, 0, 2)), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(there.x, there.y, DEEP + 0.008)))
		# the ladder stands where the filing has got to, and beside it lies what came in this week
		k.put(ladder(k, 5.95, 1.25), Transform3D(Basis.IDENTITY, Vector3(1.0 - at, 0.0, DEEP + 1.33)))
		k.sol_hull(PackedVector3Array([Vector3(1.0 - at - 0.24, 0, DEEP + 1.38), Vector3(1.0 - at + 0.24, 0, DEEP + 1.38), Vector3(1.0 - at - 0.24, 0, DEEP + 1.28), Vector3(1.0 - at + 0.24, 0, DEEP + 1.28), Vector3(1.0 - at - 0.24, 2.2, DEEP + 0.92), Vector3(1.0 - at + 0.24, 2.2, DEEP + 0.92), Vector3(1.0 - at - 0.24, 2.2, DEEP + 0.80), Vector3(1.0 - at + 0.24, 2.2, DEEP + 0.80)]))
		var px := 1.0 - at + 0.86
		for i in 4:
			for j in 7 - i:
				k.put(_roll(k, 5), Transform3D(Basis(Vector3(0, 0, 1), i * 1.7 + j * 2.1), Vector3(px + 0.114 * (j + i * 0.5), 0.062 + 0.097 * i, DEEP + 0.40 + 0.02 * sin(j * 2.7 + i))))
		for s: float in [-0.075, 0.76]:
			k.bx(OAK, px + s - 0.02, 0.0, DEEP + 0.12, px + s + 0.02, 0.20, DEEP + 0.38, 0.0)
		k.sol_box(px - 0.10, 0.0, DEEP + 0.05, px + 0.80, 0.42, DEEP + 0.44))
	z.thing({"id": "viz.ledgers.wall", "p": Vector3(MIDDLE + 5.5, 3.6, 8.4), "kind": "read", "reach": 9.0})
	z.thing({"id": "viz.ledgers.empty", "p": Vector3(at - 1.4, 3.4, 8.4), "kind": "look", "reach": 7.0})
	z.thing({"id": "viz.ledgers.rolls", "p": Vector3(6.4, 1.3, 8.5), "kind": "take", "reach": 2.4})
	z.thing({"id": "viz.ledgers.rolls2", "p": Vector3(at - 1.2, 0.35, 8.1), "kind": "take", "reach": 2.4})


## a rolled account, its end to +z, the origin the middle of that end; j: how old (0 the oldest)
static func _roll(k: Cd, j: int) -> String:
	var nm := "debt_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	k.shadeless(nm)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe(["pp.#3a3128", "pp.#5f5140", "pp.#87765b", "pp.#ab9b7c", "pp.#c9bfa6", "pp.#ece6d6"][j], PackedVector2Array([v2(0.0555, -0.30), v2(0.0555, 0.0)]), 12)
	p.pop()
	var end := PackedVector3Array()
	for i in 12:
		var a := TAU * i / 12.0
		end.append(Vector3(cos(a) * 0.0555, sin(a) * 0.0555, 0.0))
	p.face("rl.%d" % mini(j, 4), end, Vector3(0, 0, 1), v2(0.0555, 0.0555))
	return nm


## the slip that hangs out of a hole on its thread and says the year; it hangs from the origin, the roll's end is behind it
static func _slip(k: Cd, j: int) -> String:
	var nm := "debt_slip_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	k.shadeless(nm)
	p.tube("pt.#4a4033", PackedVector3Array([Vector3(0, 0.0, -0.05), Vector3(0, -0.010, -0.004), Vector3(0, -0.066, 0.0)]), 0.0011, 3)
	p.bx(["pp.#6a5b44", "pp.#94845f", "pp.#ab9d7c"][j], -0.017, -0.122, -0.0008, 0.017, -0.066, 0.0008, 0.0)
	return nm


# ------------------------------------------------------------------ the ship
static func wide(u: float) -> float:
	return HALF * pow(maxf(0.0, 1.0 - pow(absf(u), 2.6)), 0.60)


static func _top(u: float) -> float:
	return DECK + 0.07 + (1.45 if u > 0.0 else 0.95) * pow(absf(u), 3.2)


static func _keel(u: float) -> float:
	return 0.70 + 1.05 * pow(absf(u), 4.0)


static func _at(u: float, v: float, out := 0.0) -> Vector3:
	return Vector3(u * LONG * 0.5, _keel(u) + (_top(u) - _keel(u)) * pow(absf(v), 2.1), signf(v) * (wide(u) * pow(absf(v), 0.62) + out))


static func _plan(lo: float, hi: float, less: float) -> PackedVector2Array:
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for j in 25:
		var u := lerpf(lo, hi, j / 24.0)
		a.append(v2(u * LONG * 0.5, -maxf(0.05, wide(u) - less)))
		b.append(v2(u * LONG * 0.5, maxf(0.05, wide(u) - less)))
	b.reverse()
	a.append_array(b)
	return a


## The old state barge. Its gilding was scraped off and sold in the ninth reign, and one sees where it was; the peacock at its stem was sawn off and went the same way. It
## has been entered as furniture. What it carries now it could not carry on water
static func _ship(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, SHIP))
	var rows: Array = []
	var ins: Array = []
	for j in 61:
		var u := -1.0 + 2.0 * j / 60.0
		var row := PackedVector3Array()
		var row2 := PackedVector3Array()
		for i in 33:
			var v := -1.0 + i / 16.0
			row.append(_at(u, v))
			row2.append(_at(u, v) * Vector3(0.994, 1, 0.968) + Vector3(0, 0.02 * (1.0 - absf(v)), 0))
		rows.append(row)
		ins.append(row2)
	k.sheet(TAR, rows, false, -1.0)
	k.sheet(DARK, ins, false, 1.0)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		for j in 61:
			rail.append(_at(-1.0 + 2.0 * j / 60.0, s, -0.012))
		k.tube(TAR, rail, 0.050, 10, true)
		var bare: Array = []      # bare wood, where the gilding was: a band as broad as a hand all along under the gunwale
		for v: float in [0.850, 0.885, 0.920, 0.950]:
			var line := PackedVector3Array()
			for j in 57:
				line.append(_at(-0.988 + 1.976 * j / 56.0, s * v, 0.006))
			bare.append(line)
		k.sheet("wd.#5d5140", bare, false, s)
		for v: float in [0.840, 0.960]:      # ... between two battens
			var line := PackedVector3Array()
			for j in 57:
				line.append(_at(-0.988 + 1.976 * j / 56.0, s * v, 0.010))
			k.tube(TAR, line, 0.016, 6, true)
		for v: float in [0.32, 0.47, 0.62]:      # the laps of its planks
			var line := PackedVector3Array()
			for j in 57:
				line.append(_at(-0.98 + 1.96 * j / 56.0, s * v, 0.001))
			k.tube(TAR, line, 0.010, 5)
	k.tube(TAR, PackedVector3Array([Vector3(-6.9, _keel(0.985) + 0.1, 0), Vector3(-4.5, 0.76, 0), Vector3(-2.0, 0.66, 0), Vector3(2.0, 0.66, 0), Vector3(4.5, 0.76, 0), Vector3(6.9, _keel(0.985) + 0.1, 0)]), 0.07, 8, true)
	# stem and stern: each ends in a saw cut
	for q: Array in [[1.0, 1.15], [-1.0, 0.70]]:
		var e := Vector3(float(q[0]) * LONG * 0.5, _top(q[0]), 0)
		var f: float = q[1]
		var pts := PackedVector3Array()
		for j in 11:
			var t := j / 10.0
			pts.append(e + Vector3(float(q[0]) * (-0.30 + 0.62 * t - 0.20 * t * t) * f, (-0.62 + 1.62 * t) * f, 0))
		k.tube(TAR, pts, Craft._taper(11, 0.115, 0.090), 12, true)
		var d := (pts[10] - pts[9]).normalized()
		k.push(Transform3D(Basis(Quaternion(Vector3.UP, d)), pts[10]))
		k.lathe("ende", PackedVector2Array([v2(0.0875, 0.0), v2(0.0865, 0.006), v2(0.0, 0.006)]), 16)
		k.pop()
	# the deck, and what one can stand on
	k.flat("scrub", _plan(-0.95, 0.95, 0.05), DECK)
	k.sol_floor(_plan(-0.93, 0.93, 0.06), DECK, 0.24)
	var hull := PackedVector3Array()
	for p: Vector2 in _plan(-0.90, 0.90, 0.10):
		hull.append(Vector3(p.x, 0.02, p.y))
		hull.append(Vector3(p.x, DECK - 0.1, p.y))
	k.sol_hull(hull)
	# trestles
	for x: float in [-4.4, -1.6, 1.6, 4.4]:
		var y := _keel(x / 7.0) - 0.035
		k.bx(OAK, x - 0.09, y - 0.18, -1.15, x + 0.09, y, 1.15, 0.008)
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				k.tube(OAK, PackedVector3Array([Vector3(x + t * 0.05, y - 0.10, s * 0.90), Vector3(x + t * 0.32, 0.0, s * 1.12)]), 0.050, 7, true)
			k.tube(OAK, PackedVector3Array([Vector3(x - 0.24, y * 0.34, s * 1.05), Vector3(x + 0.24, y * 0.34, s * 1.05)]), 0.028, 6, true)
			k.prism(OAK, PackedVector2Array([v2(x - 0.07, minf(s * 0.62, s * 1.10)), v2(x + 0.07, minf(s * 0.62, s * 1.10)), v2(x + 0.07, maxf(s * 0.62, s * 1.10)), v2(x - 0.07, maxf(s * 0.62, s * 1.10))]), y - 0.01, y + 0.16)
	# a rope to keep one on board
	for s: float in [-1.0, 1.0]:
		for i in 13:
			var u := -0.84 + 0.14 * i
			var p := Vector3(u * 7.0, _top(u), s * (wide(u) - 0.05))
			if s < 0.0 and i == 6:
				continue
			k.tube("iron", PackedVector3Array([p - Vector3(0, 0.06, 0), Vector3(p.x, DECK + 1.0, p.z)]), 0.014, 7, true)
			if i < 12 and not (s < 0.0 and (i == 5 or i == 6)):
				var w := u + 0.14
				var q := Vector3(w * 7.0, 0, s * (wide(w) - 0.05))
				for y: float in [DECK + 0.96, DECK + 0.55]:
					var a := Vector3(p.x, y, p.z)
					var b := Vector3(q.x, y, q.z)
					k.tube("rope", PackedVector3Array([a, a.lerp(b, 0.25) - Vector3(0, 0.030, 0), a.lerp(b, 0.5) - Vector3(0, 0.040, 0), a.lerp(b, 0.75) - Vector3(0, 0.030, 0), b]), 0.010, 6)
				var m := Vector3((p.x + q.x) * 0.5, DECK + 0.5, (p.z + q.z) * 0.5)
				k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -atan2(q.z - p.z, q.x - p.x)), m), "size": Vector3(v2(q.x - p.x, q.z - p.z).length() + 0.04, 1.0, 0.07)})
	for s: float in [-1.0, 1.0]:      # (and at both ends)
		k.sol_box(minf(s * 5.95, s * 6.2), DECK, -0.9, maxf(s * 5.95, s * 6.2), DECK + 1.1, 0.9)
	_cargo(k)
	# the reader's desk in the bows, with the book out of which it is read aloud on Accounts day
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(5.05, DECK, 0)))      # (its front, where one stands, is behind: west)
	k.bx(DARK, -0.30, 0.0, -0.16, 0.30, 0.05, 0.16, 0.006)
	k.bx(DARK, -0.05, 0.05, -0.05, 0.05, 1.02, 0.05, 0.004)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.46), Vector3(0, 1.06, 0)))
	k.bx(DARK, -0.50, -0.03, -0.32, 0.50, 0.0, 0.34, 0.006)
	k.bx(DARK, -0.50, 0.0, -0.34, 0.50, 0.05, -0.31, 0.004)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.002, 0.02)))
	Seals._book(k, 0.40, 0.54, 0.075)
	k.pop()
	k.pop()
	k.sol_box(-0.4, 0.0, -0.25, 0.4, 1.1, 0.25)
	k.pop()
	# the lamp from the stem
	var hook := Vector3(LONG * 0.5 + 0.36, _top(1.0) + 1.02, 0)
	k.tube("iron", PackedVector3Array([hook + Vector3(-0.02, 0.0, 0), hook + Vector3(0.16, 0.06, 0), hook + Vector3(0.24, 0.0, 0), hook + Vector3(0.24, -0.34, 0)]), 0.008, 6)
	k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, hook + Vector3(0.24, -0.34, 0)))
	# the state chair in the stern, and who sits in it now
	k.put(chair(k), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(1.35, 1.35, 1.35)), Vector3(-5.35, DECK, 0)))
	k.put(Shed.sack(k, 1), Transform3D(Basis(Vector3.UP, 1.2).scaled(Vector3(0.9, 0.9, 0.9)), Vector3(-5.35, DECK + 0.64, 0)))
	k.put(Shed.sack(k, 2), Transform3D(Basis(Vector3.UP, 2.6).scaled(Vector3(0.9, 0.9, 0.9)), Vector3(-4.85, DECK, 0.62)))
	k.pop()
	Sets.flight(z, SHIP + Vector3(0.0, DECK, -HALF + 0.10), v2(0, -1), 1.5, DECK, 3.0, {"key": "scrub", "open": true, "rail": "iron", "soffit": OAK})
	z.omni(SHIP + hook + Vector3(0.24, -0.50, 0), TALLOW, 1.2, 7.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.5, "flick": 0.2, "spec": 0.2})
	z.thing({"id": "viz.ledgers.ship", "p": SHIP + Vector3(6.2, 1.8, -1.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "viz.ledgers.cargo", "p": SHIP + Vector3(2.6, DECK + 0.6, 0.9), "kind": "read", "reach": 2.8})
	z.thing({"id": "viz.ledgers.aloud", "p": SHIP + Vector3(5.0, DECK + 1.1, 0), "kind": "read", "reach": 2.2})
	z.thing({"id": "viz.ledgers.seat", "p": SHIP + Vector3(-5.3, DECK + 0.9, 0), "kind": "look", "reach": 2.4})


## what there was no room for: piled along both sides, with a way between from the stair to the bows; more under the keel; and part of it under a cloth
static func _cargo(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 190
	for i in 18:
		var x := -4.35 + 0.51 * i
		for s: float in [-1.0, 1.0]:
			if s > 0.0 and x < -0.95:
				continue      # (the cloth)
			if s < 0.0 and absf(x) < 1.05:
				continue      # (the stair)
			var room := wide(x / 7.0) - 0.16
			for n in 2:
				var w := room - 0.24 - 0.47 * n
				if w < 0.70:
					continue
				var j := (i * 3 + n * 2 + (4 if s > 0.0 else 0)) % 7
				if n == 0 and rng.randf() < 0.55:      # (the taller stand outside)
					j = 5 if rng.randf() < 0.5 else 3
				k.put(pile(k, j), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.08, 0.08)), Vector3(x + rng.randf_range(-0.03, 0.03), DECK, s * w)))
	for i in 15:      # under the keel
		var x := -3.9 + 0.55 * i
		if absf(absf(x) - 1.6) < 0.26:
			continue
		for w: float in [-0.52, 0.0, 0.52]:
			if rng.randf() < 0.85:
				k.put(pile(k, [2, 0, 6, 2][rng.randi() % 4]), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.12, 0.12)), Vector3(x, 0.0, w)))
	k.sol_box(1.1, DECK, -1.52, 4.6, DECK + 0.85, -0.50)
	k.sol_box(-4.6, DECK, -1.52, -1.1, DECK + 0.85, -0.50)
	k.sol_box(-4.6, DECK, 0.46, 4.6, DECK + 0.95, 1.52)
	var nm := Shed.shroud(k, "viz_cloth", [[0.96, 0.10, 0.04, 6.0], [0.96, 1.58, 0.34, 6.0], [0.90, 1.66, 0.39, 6.0], [0.45, 1.69, 0.425, 5.5], [0.0, 1.735, 0.46, 5.0]],
		{"seed": 8, "hem": 0.02, "key": "mu.#978d7a", "bumps": [[-1.05, 0.02, 0.17, 0.34], [0.10, 0.04, -0.06, 0.40], [1.05, -0.04, 0.10, 0.30]]})
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(-2.72, DECK, 0.99)))


# ------------------------------------------------------------------ the abacus
## nine rods, ten beads to a rod, on the east wall, as high as a man. It has hung a little out of true since the ninth reign and all of it has run to the right, where
## what is owed is told. One may push a bead over to the other side. Nobody may set the thing straight before the books of a year have closed
static func _abacus(z: Node3D) -> void:
	var k: Cd = z.k
	var r: Dictionary = z.rec("vizier.ledgers")
	var fr := Transform3D.IDENTITY
	Sets.on(z, r, 1, func(_L: float) -> void:      # (its x runs south from the wall's middle)
		k.push(Transform3D(Basis(Vector3(0, 0, 1), -0.034), Vector3(-0.2, 2.42, 0.20)))
		for y: float in [-1.30, 1.30]:
			k.bx(DARK, -2.66, y - 0.055, -0.07, 2.66, y + 0.055, 0.07, 0.010)
		for x: float in [-2.60, 2.60]:
			k.bx(DARK, x - 0.055, -1.245, -0.065, x + 0.055, 1.245, 0.065, 0.008)
		k.bx(DARK, -2.66, 1.355, -0.045, 2.66, 1.385, 0.045, 0.004)
		for i in 9:
			var y := -1.06 + 0.265 * i
			k.tube("iron", PackedVector3Array([Vector3(-2.56, y, 0), Vector3(2.56, y, 0)]), 0.0095, 7)
			for j in 10:
				if i == 1 and j == 0:
					continue      # (the one that can be moved)
				k.put(_bead(k, j == 4 or j == 5), Transform3D(Basis(Vector3.RIGHT, i * 1.3 + j * 0.7), Vector3(2.480 - 0.131 * (9 - j), y, 0)))
		k.pop()
		for s: float in [-1.0, 1.0]:      # it hangs from two hooks
			var a := Vector3(-0.2 + s * 2.2, 2.42 + 1.385 - s * 0.075, 0.20)
			var b := Vector3(-0.2 + s * 2.2, 4.62, 0.10)
			k.tube("iron", PackedVector3Array([a, b]), 0.012, 6, true)
			k.tube("iron", PackedVector3Array([Vector3(b.x, b.y - 0.06, 0.0), Vector3(b.x, b.y - 0.06, 0.12), Vector3(b.x, b.y + 0.05, 0.15)]), 0.018, 7, true)
			k.lathe_z("iron", Vector3(b.x, b.y - 0.06, 0.0), 0.055, 0.012, 14)
		k.sol_box(-2.95, 0.95, 0.0, 2.55, 3.85, 0.30))
	fr = Cd.wall_frame((r["poly"] as PackedVector2Array)[1], (r["poly"] as PackedVector2Array)[2], r["c"], 0.0) * Transform3D(Basis.IDENTITY, Vector3(((r["poly"] as PackedVector2Array)[1] as Vector2).distance_to((r["poly"] as PackedVector2Array)[2]) * 0.5, 0, 0)) * Transform3D(Basis(Vector3(0, 0, 1), -0.034), Vector3(-0.2, 2.42, 0.20))
	var one := Cd.new()
	one.put(_bead(one, false), Transform3D.IDENTITY)
	var home := 2.480 - 0.131 * 9
	var away := -2.480
	var node: Node3D = z.mover("Bead", one, fr * Transform3D(Basis.IDENTITY, Vector3(home, -0.795, 0)))
	var st := {"x": home, "go": home, "t": 0.0}
	z.tick(func(dt: float) -> void:
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) <= 0.0:
				st["go"] = home
		var x: float = st["x"]
		if absf(x - float(st["go"])) > 0.0005:
			var back: float = float(st["go"]) - x
			x = move_toward(x, st["go"], dt * (2.4 if back < 0.0 else 0.10 + 0.55 * clampf((x - away) / 1.2, 0.0, 1.0)))      # (home it goes by itself, slowly at first)
			st["x"] = x
			node.transform = fr * Transform3D(Basis(Vector3.RIGHT, (x - home) * 3.1), Vector3(x, -0.795, 0))
			if absf(x - home) < 0.0006 and z.host != null:
				z.host.sound("wood_click", node.global_position, -4.0))
	var at := fr * Vector3(home - 0.2, -0.795, 0.05)
	z.use(at, "Pay something back", func() -> bool:
		st["go"] = away
		st["t"] = 4.0
		if z.host != null:
			z.host.sound("wood_click", z.to_global(at), -4.0)
		return true, {"reach": 2.6, "sub": "The bead goes over with a click."})
	z.thing({"id": "viz.ledgers.frame", "p": fr * Vector3(0, 0.4, 0.05), "kind": "read", "reach": 4.5})


## a bead of dark wood, worn smooth, on a rod that runs along x
static func _bead(k: Cd, mark: bool) -> String:
	var nm := "vz_bead_%d" % int(mark)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	p.lathe("wd.#1f1b17" if mark else "wd.#6b5a42", PackedVector2Array([v2(0.013, -0.062), v2(0.060, -0.064), v2(0.094, -0.050), v2(0.113, -0.024), v2(0.117, 0.0), v2(0.113, 0.024), v2(0.094, 0.050), v2(0.060, 0.064), v2(0.013, 0.062)]), 24)
	p.pop()
	return nm


# ------------------------------------------------------------------ the line
## what the state has had, reign by reign. The black line at breast height is nothing at all
static func _line(z: Node3D) -> void:
	var k: Cd = z.k
	var r: Dictionary = z.rec("vizier.ledgers")
	Sets.on(z, r, 0, func(_L: float) -> void:      # (its x is the zone's, less one)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-1.0, 0, 0)))      # (y comes out of the wall; z goes down it)
		var x0 := 4.0
		var x1 := 18.0
		var zero := 3.10
		for i in 29:
			var x := x0 + 0.5 * i
			k.flat(RULE, Cd.rect2(x - 0.004, -4.70, x + 0.004, -0.70), 0.004, true)
		for i in 9:
			k.flat(RULE, Cd.rect2(x0, -0.70 - 0.5 * i - 0.004, x1, -0.70 - 0.5 * i + 0.004), 0.005, true)
		k.flat(PEN, Cd.rect2(x0 - 0.15, -zero - 0.009, x1 + 0.10, -zero + 0.009), 0.007, true)
		k.flat(PEN, Cd.rect2(x0 - 0.008, -4.85, x0 + 0.008, -0.55), 0.007, true)
		var step := (x1 - x0) / 17.0
		for i in 17:      # each reign its number, in beads
			for j in i + 1:
				k.flat(PEN, Cd.ring(9, 0.014, v2(x0 + step * (i + 0.5) + ((j % 5) - 2.0) * 0.052 + (0.0 if i >= 4 else (4 - i) * 0.026), -zero + 0.10 + 0.052 * (j / 5))), 0.007, true)
			if i > 0:
				k.flat(PEN, Cd.rect2(x0 + step * i - 0.005, -zero - 0.08, x0 + step * i + 0.005, -zero), 0.008, true)
		var key := [[0.0, 1.05], [0.7, 1.22], [1.5, 1.18], [2.4, 1.46], [3.2, 1.30], [4.1, 0.92], [5.0, 0.66], [5.8, 0.18], [6.6, -0.12], [7.6, -0.42], [8.6, -0.36], [9.1, -0.30], [9.7, -0.62], [10.6, -0.95], [11.6, -1.18], [12.6, -1.62], [13.6, -1.86], [14.5, -2.34], [15.2, -2.72], [15.55, -2.98], [15.62, -3.06]]
		var over := PackedVector2Array()
		var under := PackedVector2Array()
		for i in 261:
			var t := 15.62 * i / 260.0
			var y := 0.0
			for j in key.size() - 1:
				if t >= float(key[j][0]) and t <= float(key[j + 1][0]):
					y = lerpf(key[j][1], key[j + 1][1], smoothstep(0.0, 1.0, (t - float(key[j][0])) / (float(key[j + 1][0]) - float(key[j][0]))) * 0.5 + 0.5 * (t - float(key[j][0])) / (float(key[j + 1][0]) - float(key[j][0])))
			y += (0.030 * sin(t * 9.0) + 0.022 * sin(t * 23.0 + 1.0)) * clampf((15.6 - t) * 0.6, 0.0, 1.0)
			var p := v2(x0 + step * t, -zero - y)
			if t < 6.24:
				over.append(p)
			else:
				if under.is_empty():
					over.append(p)
				under.append(p)
		var end := under[under.size() - 1]
		under.append(v2(end.x + 0.004, -0.002))
		Flow.ribbon(k, PEN, over, 0.024, 0.010)
		Flow.ribbon(k, MADDER, under, 0.026, 0.010)
		k.pop())
	# at the skirting nobody had told them to stop
	var x := 4.0 + 14.0 / 17.0 * 15.62 + 0.004
	Flow.ribbon(k, MADDER, PackedVector2Array([v2(x, -3.995), v2(x + 0.01, -3.80), v2(x + 0.05, -3.55), v2(x + 0.17, -3.34), v2(x + 0.36, -3.20), v2(x + 0.62, -3.10), v2(x + 0.92, -3.05), v2(x + 1.12, -3.02)]), 0.026, 0.005)
	k.lathe_at("stave", v2(x + 1.36, -3.26), PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.0), v2(0.15, 0.22), v2(0.135, 0.22), v2(0.135, 0.20), v2(0.0, 0.20)]), 16)
	k.put(pot(k, true), Transform3D(Basis(Vector3.UP, 2.0), Vector3(x + 1.36, 0.20, -3.26)))
	k.push(Transform3D(Basis(Vector3.UP, -0.5), Vector3(x + 1.22, 0.012, -2.98)))
	k.tube("willow.w", PackedVector3Array([Vector3(0.02, 0, 0), Vector3(0.30, 0.012, 0)]), 0.008, 6, true)
	k.tube(MADDER, PackedVector3Array([Vector3(-0.045, 0, 0), Vector3(0.02, 0, 0)]), PackedFloat32Array([0.002, 0.012]), 7, true)
	k.pop()
	z.thing({"id": "viz.ledgers.line", "p": Vector3(11.0, 2.4, -3.9), "kind": "read", "reach": 4.0})
	z.thing({"id": "viz.ledgers.brush", "p": Vector3(x + 1.2, 0.2, -3.0), "kind": "look", "reach": 2.2})


# ------------------------------------------------------------------ twelve desks
static func _desk(k: Cd) -> String:
	if k.has_part("vz_desk"):
		return "vz_desk"
	var p := k.piece("vz_desk")
	p.bx(OAK, -0.64, 0.735, -0.32, 0.64, 0.775, 0.32, 0.006)
	for sx: float in [-1.0, 1.0]:
		p.bx(DARK, sx * 0.585 - 0.030, 0.0, -0.29, sx * 0.585 + 0.030, 0.735, -0.235, 0.0, "t")
		p.bx(DARK, sx * 0.585 - 0.030, 0.0, 0.235, sx * 0.585 + 0.030, 0.735, 0.29, 0.0, "t")
		p.bx(DARK, sx * 0.585 - 0.012, 0.16, -0.235, sx * 0.585 + 0.012, 0.19, 0.235, 0.0)
	p.bx(DARK, -0.555, 0.63, 0.245, 0.555, 0.735, 0.27, 0.0, "t")
	p.bx(DARK, -0.573, 0.16, 0.12, 0.573, 0.19, 0.27, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.19, 0.10)))
	Craft._books(p, -0.54, 0.20, 0.0, 0.20, 0.36, rng, ["le.#4d4032", "le.#6d5b43", "le.#3a3026", "le.#574733", "le.#2c241c"])
	p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.24), Vector3(0.06, 0.800, -0.05)))      # the sloping board, with the book on it (the clerk sits at -z)
	p.bx(DARK, -0.32, -0.02, -0.24, 0.32, 0.0, 0.24, 0.004)
	p.bx(DARK, -0.32, 0.0, -0.245, 0.32, 0.024, -0.228, 0.0)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.002, 0.0)))
	Seals._book(p, 0.25, 0.36, 0.045)
	p.pop()
	p.pop()
	p.bx(OAK, -0.12, 0.43, -0.80, 0.24, 0.47, -0.52, 0.008)      # a stool
	for q: Array in [[-0.08, -0.76], [0.20, -0.76], [-0.08, -0.56], [0.20, -0.56]]:
		p.tube(DARK, PackedVector3Array([Vector3(q[0], 0.43, q[1]), Vector3(float(q[0]) * 1.25 - 0.015, 0.0, (float(q[1]) + 0.66) * 1.3 - 0.66)]), 0.017, 7, true)
	p.sol_box(-0.64, 0, -0.32, 0.64, 0.85, 0.32)
	p.sol_box(-0.12, 0, -0.80, 0.24, 0.47, -0.52)
	return "vz_desk"


static func _desks(z: Node3D) -> void:
	var k: Cd = z.k
	for j in 12:
		var x: float = [6.3, 9.5, 12.7, 15.9][j % 4]
		var w: float = [-1.35, 2.1, 5.55][j / 4]
		var at := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0, w))      # (they all look west, at the ship)
		k.put(_desk(k), at)
		var in_front := -0.30 if j == 1 else 0.0      # (where there are books at the back of it)
		k.put(pot(k, false), at * Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(0.30, 0.775, 0.24 + in_front)))
		k.put(pot(k, true), at * Transform3D(Basis(Vector3.UP, j * 2.3), Vector3(0.44 - (0.26 if j == 1 else 0.0), 0.775, 0.22 + in_front)))
		k.put(candle(k), at * Transform3D(Basis(Vector3.UP, j * 0.9), Vector3(-0.52 + (0.24 if j == 1 else 0.0), 0.775, 0.20 + in_front)))
		k.push(at)
		_whose(k, j)
		k.pop()
		z.thing({"id": "viz.ledgers.desk.%d" % (j + 1), "p": Vector3(x, 1.0, w), "kind": "look", "reach": 1.9})
	for x: float in [7.9, 14.3]:
		for w: float in [-1.35, 2.1, 5.55]:
			z.omni(Vector3(x, 1.5, w), TALLOW, 0.34, 4.6, {"role": "eve", "by": 0.0, "gi": 0.9, "fog": 0.2, "spec": 0.2})


## what each of the twelve keeps on the desk: by it one knows them
static func _whose(k: Cd, j: int) -> void:
	var y := 0.777
	match j:
		0:      # nineteen pens, all sharpened, in a row, points north
			for i in 19:
				k.tube("pt.#a99f8c", PackedVector3Array([Vector3(-0.42 + 0.018 * i, y + 0.004, -0.26), Vector3(-0.42 + 0.018 * i, y + 0.004, -0.08)]), 0.0035, 5, true)
		1:      # so many books that nobody has seen who sits there
			for e: Array in [[-0.27, 0.19, 0.0, 9], [0.08, 0.20, 0.0, 10], [0.40, 0.17, 0.4, 8], [-0.50, -0.14, PI * 0.5, 9], [0.51, -0.14, PI * 0.5, 8]]:      # (a wall of them on three sides, and he behind it)
				for i in int(e[3]):
					k.push(Transform3D(Basis(Vector3.UP, float(e[2]) + 0.16 * sin(i * 2.7 + float(e[0]) * 9.0) + (PI if i % 3 == 0 else 0.0)), Vector3(float(e[0]) + 0.015 * sin(i * 1.9), y + 0.055 * i, float(e[1]) + 0.010 * cos(i * 2.3))))
					volume(k, 0.33 if e[2] == 0.0 or e[2] == 0.4 else 0.30, 0.23, 0.052, i * 3 + int(float(e[0]) * 20.0) + 11)
					k.pop()
		2:      # a stone from home
			k.ball("old.c", Vector3(-0.34, y + 0.026, -0.15), 0.055, 14, 0.52)
		3:      # tea, tea, tea and tea
			for i in 4:
				k.put(Parts.cup(k, "jar", 0.085), Transform3D(Basis.IDENTITY, Vector3(-0.38 + 0.11 * (i % 2), y, -0.20 + 0.12 * (i / 2))))
		4:      # three dice. The accounts have agreed more often since
			for i in 3:
				k.put(Craft.die(k, 0.026, "pt.#b5a98e"), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-0.34 + 0.06 * i, y, -0.17 + 0.05 * (i % 2))))
		5:      # nothing at all: this one began on Manḍē
			pass
		6:      # six candle ends in a row, none longer than a thumb
			for i in 6:
				var h := 0.018 + 0.0065 * float([3, 1, 4, 0, 2, 5][i])
				k.lathe_at("mu.#b5a988", v2(-0.44 + 0.045 * i, -0.16), PackedVector2Array([v2(0.019, y), v2(0.0165, y + 0.004), v2(0.016, y + h), v2(0.010, y + h + 0.004), v2(0.0, y + h)]), 11)
				k.tube("pt.#14120f", PackedVector3Array([Vector3(-0.44 + 0.045 * i, y + h, -0.16), Vector3(-0.438 + 0.045 * i, y + h + 0.012, -0.16)]), 0.0014, 4)
		7:      # a sand-glass, lying on its side
			k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, -PI * 0.5), Vector3(-0.32, y + 0.046, -0.13)))      # (its axis along x)
			for s: float in [-1.0, 1.0]:
				k.lathe(DARK, PackedVector2Array([v2(0.0, s * 0.095 - 0.006), v2(0.046, s * 0.095 - 0.006), v2(0.046, s * 0.095 + 0.006), v2(0.0, s * 0.095 + 0.006)]), 16)
				for i in 3:
					var a := TAU * i / 3.0 + 0.5
					k.tube(DARK, PackedVector3Array([Vector3(cos(a) * 0.037, 0.0, sin(a) * 0.037), Vector3(cos(a) * 0.037, s * 0.092, sin(a) * 0.037)]), 0.0032, 5)
			k.lathe("glass", PackedVector2Array([v2(0.0, -0.088), v2(0.018, -0.086), v2(0.029, -0.066), v2(0.026, -0.036), v2(0.008, -0.010), v2(0.004, 0.0), v2(0.008, 0.010), v2(0.026, 0.036), v2(0.029, 0.066), v2(0.018, 0.086), v2(0.0, 0.088)]), 18)
			k.pop()
			for s: float in [-1.0, 1.0]:      # (the sand has lain down in both halves)
				k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(-0.32, y + 0.022, -0.13)))
				k.loft("sd.#8d7a58", [[PackedVector2Array([v2(s * 0.050 - 0.026, -0.010), v2(s * 0.050 + 0.026, -0.010), v2(s * 0.050 + 0.026, 0.010), v2(s * 0.050 - 0.026, 0.010)]), 0.0], [PackedVector2Array([v2(s * 0.050 - 0.030, -0.021), v2(s * 0.050 + 0.030, -0.021), v2(s * 0.050 + 0.030, 0.021), v2(s * 0.050 - 0.030, 0.021)]), 0.013]], false, {"top": true})
				k.pop()
		8:      # a plumb line, on a stand
			k.bx(DARK, -0.42, y, -0.24, -0.26, y + 0.014, -0.10, 0.003)
			k.tube(DARK, PackedVector3Array([Vector3(-0.41, y + 0.01, -0.17), Vector3(-0.41, y + 0.36, -0.17), Vector3(-0.335, y + 0.375, -0.17)]), 0.006, 6, true)
			k.tube(PEN, PackedVector3Array([Vector3(-0.337, y + 0.375, -0.17), Vector3(-0.337, y + 0.075, -0.17)]), 0.0012, 4)
			k.lathe_at("bron", v2(-0.337, -0.17), PackedVector2Array([v2(0.0, y + 0.020), v2(0.013, y + 0.050), v2(0.015, y + 0.066), v2(0.007, y + 0.076), v2(0.0, y + 0.080)]), 14)
		9:      # a letter, sealed, and dust on it
			k.push(Transform3D(Basis(Vector3.UP, 0.02), Vector3(-0.35, y, -0.17)))
			k.bx("pp.#a99c7e", -0.085, 0.0, -0.055, 0.085, 0.006, 0.055, 0.0, "b")
			for s: float in [-1.0, 1.0]:
				k.tube("pt.#7d715a", PackedVector3Array([Vector3(s * 0.085, 0.0062, -0.055), Vector3(0, 0.0066, 0.008)]), 0.0007, 3)
			k.lathe("wax.d", PackedVector2Array([v2(0.013, 0.006), v2(0.011, 0.010), v2(0.0, 0.0095)]), 11)
			k.pop()
		10:     # a cup that has been mended eleven times
			k.put(Parts.cup(k, "gz.#a59c88", 0.10), Transform3D(Basis.IDENTITY, Vector3(-0.35, y, -0.16)))
			for i in 11:
				var a := TAU * i * 0.382
				var t := 0.28 + 0.62 * float((i * 4) % 11) / 10.0
				var rr := 0.10 * (lerpf(0.33, 0.43, clampf((t - 0.28) / 0.4, 0.0, 1.0))) + 0.0012
				k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(-0.35 + cos(a) * rr, y + 0.10 * (0.30 + 0.68 * t), -0.16 + sin(a) * rr)))
				k.bx("iron", -0.0055, -0.0012, 0.0, 0.0055, 0.0012, 0.0014, 0.0, "n")
				k.pop()
		11:     # a key. It has been tried in every door of the house
			k.push(Transform3D(Basis(Vector3.UP, 0.8), Vector3(-0.35, y + 0.005, -0.16)))
			k.tube("fe", PackedVector3Array([Vector3(-0.055, 0, 0), Vector3(0.060, 0, 0)]), 0.0045, 7, true)
			var ring := PackedVector3Array()
			for i in 15:
				ring.append(Vector3(-0.075 + cos(TAU * i / 14.0) * 0.021, 0, sin(TAU * i / 14.0) * 0.017))
			k.tube("fe", ring, 0.0040, 6)
			k.bx("fe", 0.038, -0.003, 0.0, 0.046, 0.003, 0.024, 0.0)
			k.bx("fe", 0.050, -0.003, 0.0, 0.058, 0.003, 0.018, 0.0)
			k.pop()


# ------------------------------------------------------------------ the clerks' house
static func _clerks(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.03, DARK]], "rev": LIME, "deep": 0.6, "open": true, "sill": "cu.sl"}
	var beds := [12.75, 16.45, 20.15, 23.85, 27.55, 31.25]
	var east: Array = []
	var west: Array = []
	for i in 6:      # (the east wall's x runs south from its middle, the west wall's north)
		east.append(pane.merged({"x": float(beds[i]) - 22.7, "y": 2.35, "w": 0.95, "h": 1.15, "lamp": [DAY, 3.8, 11.0, 0.5]}))
		if i > 2:
			west.append(pane.merged({"x": 22.7 - float(beds[i]), "y": 2.35, "w": 0.95, "h": 1.15, "lamp": [DAY, 3.8, 11.0, 0.5]}))
	var r := Rooms.dress(z, "vizier.clerks", {"floor": {"key": "scrub"}, "bands": [[0.0, 0.14, DARK], [0.14, 99.0, GREEN]], "door": {"o": FRAME},
		"wall_h": FOLD, "ceil": {"k": "none"}},
		{"win": {1: east, 3: west, 2: [pane.merged({"x": 2.6, "y": 1.35, "w": 1.1, "h": 1.7, "lamp": [DAY, 2.4, 11.0, 0.5]}), pane.merged({"x": -2.6, "y": 1.35, "w": 1.1, "h": 1.7, "lamp": [DAY, 2.4, 11.0, 0.5]})]}})
	for j in 12:
		var e := j < 6
		var w: float = beds[j % 6]
		Sets.on(z, r, 1 if e else 3, func(_L: float) -> void:
			k.push(Transform3D(Basis.IDENTITY, Vector3(w - 22.7 if e else 22.7 - w, 0, 0)))
			_place(k, j)
			z.bed(Vector3(0, 0.46, 1.12), Vector3.BACK)
			k.pop())
		z.thing({"id": "viz.clerks.bed.%d" % (j + 1), "p": Vector3(17.4 if e else 10.0, 1.3, w), "kind": "look", "reach": 2.4})
	var die := _long_table(z, k)
	_open_book(z, k, beds)
	_spoilt(z, k)
	z.thing({"id": "viz.clerks.ceiling", "p": Vector3(13.7, 3.5, 22.0), "kind": "look", "reach": 5.0})
	# the stove at the end, the basin, and what is drying
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(13.7, 0, 34.98)))
	k.bx("kit.w", -0.60, 0.0, 0.0, 0.60, 2.15, 0.62, 0.030, "n")
	k.bx("old.d", -0.66, 2.10, 0.0, 0.66, 2.20, 0.68, 0.010, "n")
	k.bx("fe", -0.20, 0.52, 0.60, 0.20, 0.92, 0.632, 0.006)
	k.bx("fe", 0.13, 0.70, 0.632, 0.17, 0.74, 0.660, 0.004)
	k.quad("g.ember", Vector3(-0.13, 0.545, 0.634), Vector3(0.13, 0.545, 0.634), Vector3(0.13, 0.575, 0.634), Vector3(-0.13, 0.575, 0.634), Vector3(0, 0, 1))
	k.bx("kit.w", -0.60, 0.0, 0.62, 0.60, 0.42, 1.10, 0.030, "n")      # (one can sit against it)
	k.sol_box(-0.6, 0, 0.0, 0.6, 2.15, 0.62)
	k.sol_box(-0.6, 0, 0.62, 0.6, 0.42, 1.10)
	k.tube("fe", PackedVector3Array([Vector3(0, 2.15, 0.3), Vector3(0, FOLD - 0.05, 0.3)]), 0.075, 12)
	k.put(Parts.soot(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.96, 0.634)))
	k.lathe_at("iron", v2(0.36, 0.86), PackedVector2Array([v2(0.0, 0.42), v2(0.12, 0.42), v2(0.14, 0.50), v2(0.10, 0.60), v2(0.03, 0.62), v2(0.02, 0.66), v2(0.0, 0.66)]), 16)
	k.pop()
	z.omni(Vector3(13.7, 0.7, 34.0), Color(1.0, 0.62, 0.34), 0.5, 3.4, {"gi": 0.8, "fog": 0.3, "flick": 0.6})
	k.lathe_at("old.d", v2(9.55, 33.9), PackedVector2Array([v2(0.0, 0.0), v2(0.24, 0.0), v2(0.18, 0.10), v2(0.17, 0.58), v2(0.40, 0.74), v2(0.42, 0.86), v2(0.36, 0.86), v2(0.30, 0.76), v2(0.0, 0.70)]), 28)
	k.flat("wa.black", Cd.ring(24, 0.345, v2(9.55, 33.9)), 0.83, true)
	k.sol_cyl(Vector3(9.55, 0, 33.9), 0.42, 0.86)
	var cord := PackedVector3Array()
	for i in 17:
		cord.append(Vector3(10.98 + 5.44 * i / 16.0, 3.50 - 0.09 * (1.0 - pow(i / 8.0 - 1.0, 2.0)), 33.3))
	k.tube("rope", cord, 0.006, 5)
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(13.7 + s * 2.70, 3.56, 33.3), Vector3(13.7 + s * 2.72, 3.50, 33.3), Vector3(13.7 + s * 2.68, 3.48, 33.3)]), 0.009, 6, true)
	for i in 6:
		var x := 11.58 + 0.85 * i
		k.put(_shirt(k, i % 3), Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.4)), Vector3(x, 3.50 - 0.09 * (1.0 - pow((x - 13.7) / 2.72, 2.0)), 33.3)))
	z.probe(Vector3(13.7, 2.3, 16.5), Vector3(10.8, 4.9, 12.4), {"interior": true, "box": true, "off": Vector3(0.0, -0.5, -1.6)})
	z.probe(Vector3(13.7, 2.3, 28.9), Vector3(10.8, 4.9, 12.4), {"interior": true, "box": true, "off": Vector3(-2.0, -0.5, 0.0)})
	z.thing({"id": "viz.clerks.dice", "p": Vector3(13.6, 0.85, 19.5), "kind": "take", "reach": 2.2, "nodes": [die]})
	z.thing({"id": "viz.clerks.letters", "p": Vector3(13.7, 0.85, 26.1), "kind": "read", "reach": 2.2})
	z.thing({"id": "viz.clerks.basin", "p": Vector3(9.55, 0.9, 33.9), "kind": "look", "reach": 2.2})
	z.thing({"id": "viz.clerks.shirts", "p": Vector3(13.7, 2.4, 33.3), "kind": "look", "reach": 3.0})
	z.thing({"id": "viz.clerks.stove", "p": Vector3(13.7, 0.5, 33.7), "kind": "sit", "reach": 2.0})


const EAVE := 2.42          # so high are its side walls
const FOLD := 4.60          # and so high its roof in the middle

## THE ROOF OVER THE CLERKS IS AN OPEN LEDGER, laid face down on them, as one lays a book down to keep the place: two pages of ruled paper that lean together over the table, sewn in the
## fold with cord as thick as a finger. Every window has a dormer cut through the page. Nothing is written on it but the rules, and up there nobody has ever found a mistake
static func _open_book(z: Node3D, k: Cd, beds: Array) -> void:
	const Z0 := 10.4
	const Z1 := 35.0
	const M := 13.7
	const HW := 5.3
	const DORM := 0.60          # half a dormer's width
	const LID := 3.62           # its ceiling
	const PAPER := "pp.#ddd5be"
	var up := (FOLD - EAVE) / HW
	var far := (LID - EAVE) / up          # so far in goes a dormer
	var L := sqrt(HW * HW + pow(FOLD - EAVE, 2.0))
	var dl := far * L / HW
	for s: float in [-1.0, 1.0]:
		var fr := Transform3D(Basis(Vector3(0, 0, s), Vector3(-s * HW, FOLD - EAVE, 0) / L, Vector3(0, 0, s).cross(Vector3(-s * HW, FOLD - EAVE, 0) / L)), Vector3(M + s * HW, EAVE, Z0 if s > 0.0 else Z1))      # x along the wall, y up the page, z into the room
		var holes: Array = []
		var at: Array = []
		for i in beds.size():
			if s > 0.0 or i > 2:
				var w: float = beds[i]
				var x := w - Z0 if s > 0.0 else Z1 - w
				at.append(x)
				holes.append(Cd.rect2(x - DORM, -0.1, x + DORM, dl))
		k.push(fr)
		for q: PackedVector2Array in Rooms.cut(Cd.rect2(0, 0, Z1 - Z0, L), holes):
			k.plate(PAPER, q, 0.0)
		# its rules: across the page a line to every hand's breadth, down it the columns
		var free := func(x0: float, y0: float, x1: float, y1: float, key: String, h: float) -> void:
			for q: PackedVector2Array in Rooms.cut(Cd.rect2(x0, y0, x1, y1), holes):
				if q.size() > 2:
					k.plate(key, q, h)
		for i in range(2, 76):
			var x := 0.32 * i + 0.14
			if absf(fposmod(x - 0.0, 3.70)) > 0.04:
				free.call(x - 0.0055, 0.44, x + 0.0055, L - 0.30, "pt.#6f8494", 0.003)
		for y: float in [0.42, 0.445, L - 0.28]:
			free.call(0.0, y - 0.006, Z1 - Z0, y + 0.006, "pt.#7c2f26", 0.004)
		for y: float in [1.35, 1.62, 1.89, 3.10]:
			free.call(0.62, y - 0.004, Z1 - Z0 - 0.3, y + 0.004, "pt.#7c2f26", 0.004)
		for x: float in [0.60, 0.635]:
			free.call(x - 0.007, 0.0, x + 0.007, L, "pt.#7c2f26", 0.0045)
		k.pop()
		# and where a page ends, on the wall, one sees that it is one of many, and under them the red board
		var from := Z0
		var ends: Array = []
		for x: float in at:
			ends.append(Z0 + x if s > 0.0 else Z1 - x)
		ends.sort()
		ends.append(Z1 + DORM + 0.16)
		for w: float in ends:
			var to := w - DORM - 0.16
			if to - from > 0.2:
				var wall := M + s * HW
				k.bx("pack", minf(wall, wall - s * 0.115), EAVE - 0.150, from, maxf(wall, wall - s * 0.115), EAVE + 0.050, to, 0.0, "t")
				k.bx("wo.#6b2a24", minf(wall, wall - s * 0.140), EAVE - 0.176, from, maxf(wall, wall - s * 0.140), EAVE - 0.150, to, 0.006)
			from = w + DORM + 0.16
		# the dormers: two cheeks and a lid
		for x: float in at:
			var w := Z0 + x if s > 0.0 else Z1 - x
			var wall := M + s * HW
			for e: float in [-1.0, 1.0]:
				k.face(PAPER, PackedVector3Array([Vector3(wall, EAVE, w + e * DORM), Vector3(wall, LID, w + e * DORM), Vector3(wall - s * far, LID, w + e * DORM)]), Vector3(0, 0, -e))
			k.flat(PAPER, Cd.rect2(minf(wall, wall - s * far), w - DORM, maxf(wall, wall - s * far), w + DORM), LID, false)
	# the fold: the pages go in under a strip of red cloth, and through that the cord goes in and out
	k.bx("wo.#6b2a24", M - 0.10, FOLD - 0.075, Z0, M + 0.10, FOLD - 0.055, Z1, 0.0, "ns")
	var n := 15
	for i in n:
		var c := Z0 + (Z1 - Z0) * (i + 0.5) / n
		var line := PackedVector3Array()
		for q in 9:
			var t := q / 8.0
			line.append(Vector3(M + 0.012 * sin(i * 1.9), FOLD - 0.070 - 0.030 * sin(PI * t), c + lerpf(-0.44, 0.44, t)))
		k.tube("rope", line, 0.017, 7, true)
	# three trusses hold it: a beam from wall to wall, a post in the middle, two struts
	for c: float in [14.60, 22.0, 29.40]:
		k.bx(DARK, M - HW, EAVE, c - 0.11, M + HW, EAVE + 0.24, c + 0.11, 0.012, "ew")
		k.bx(DARK, M - 0.10, EAVE + 0.24, c - 0.10, M + 0.10, FOLD - 0.08, c + 0.10, 0.010, "tb")
		k.bx(DARK, M - 0.16, EAVE + 0.24, c - 0.13, M + 0.16, EAVE + 0.36, c + 0.13, 0.012, "b")
		for s: float in [-1.0, 1.0]:
			var a := Vector3(M + s * 0.08, EAVE + 0.44, c)
			var b := Vector3(M + s * 2.30, FOLD - 2.30 * up - 0.10, c)
			var d := (b - a).normalized()
			k.push(Transform3D(Basis(d, Vector3.BACK.cross(d), Vector3.BACK), a))
			k.bx(DARK, 0.0, -0.065, -0.065, a.distance_to(b), 0.065, 0.065, 0.006, "ew")
			k.pop()
			# (a wedge of oak where it sits in the wall)
			k.bx("oak", M + s * HW - (0.16 if s > 0.0 else 0.0), EAVE - 0.16, c - 0.15, M + s * HW + (0.16 if s < 0.0 else 0.0), EAVE, c + 0.15, 0.010)
	Rooms.shade_top(z, Cd.rect2(M - HW, Z0, M + HW, Z1), FOLD + 0.12)


## what has been spoilt: every form with a blot on it, tied up by the month like the good ones. It stands between the table and the stove, and goes into the stove, the oldest first
static func _spoilt(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 29
	k.push(Transform3D(Basis.IDENTITY, Vector3(13.7, 0.0, 29.6)))
	for q: Array in [[-0.92, -0.62, 8], [-0.34, -0.66, 11], [0.28, -0.60, 7], [0.86, -0.64, 9], [-0.66, 0.02, 5], [0.0, 0.0, 12], [0.62, 0.05, 4], [-0.30, 0.68, 8], [0.38, 0.72, 3]]:
		var y := 0.0
		var many: int = q[2]
		for b in many:
			var j := rng.randi_range(0, 5)
			k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.10, 0.10) + (PI if rng.randf() < 0.5 else 0.0)), Vector3(float(q[0]) + rng.randf_range(-0.014, 0.014), y, float(q[1]) + rng.randf_range(-0.014, 0.014))))
			k.put(_month(k, j), Transform3D.IDENTITY)
			var h: float = MONTH[j]
			if b == many - 1:
				k.piece_of("page.f", Vector3(-0.18, h + 0.002, 0.2475), Vector3(0.18, h + 0.002, 0.2475), Vector3(0.18, h + 0.002, -0.2475), Vector3(-0.18, h + 0.002, -0.2475), Rect2(float(rng.randi_range(1, 60)), 0.0, 1.0, 1.0))
				var blot := PackedVector2Array()
				var o := v2(rng.randf_range(-0.10, 0.10), rng.randf_range(-0.06, 0.16))
				var R := rng.randf_range(0.018, 0.040)
				for i in 26:
					blot.append(o + Vector2.from_angle(TAU * i / 26.0) * R * (1.0 + 0.12 * sin(i * 0.97 + b) + 0.07 * sin(i * 2.2)))
				k.flat("pt.#14110f", blot, h + 0.0032, true)
				for i in 3:
					k.flat("pt.#14110f", Cd.ring(8, 0.0035 + 0.0015 * i, o + Vector2.from_angle(2.1 * i + b) * (R + 0.014 + 0.007 * i)), h + 0.0032, true)
				for e in 2:
					var w := v2(0.181, 0.006) if e == 0 else v2(0.006, 0.2485)
					k.bx("wo.#7a2b24", -w.x, h, -w.y, w.x, h + 0.0042 + 0.0008 * e, w.y, 0.0, "b")
				for s: float in [-1.0, 1.0]:
					k.tube("wo.#7a2b24", PackedVector3Array([Vector3(0, h + 0.005, 0), Vector3(s * 0.022, h + 0.015, 0.012), Vector3(s * 0.036, h + 0.008, 0.022), Vector3(s * 0.014, h + 0.005, 0.010)]), 0.0024, 4)
			k.pop()
			y += h
		k.sol_box(float(q[0]) - 0.19, 0.0, float(q[1]) - 0.26, float(q[0]) + 0.19, y, float(q[1]) + 0.26)
	k.pop()
	z.thing({"id": "viz.clerks.spoilt", "p": Vector3(13.7, 0.8, 29.6), "kind": "look", "reach": 2.4})


const MONTH := [0.071, 0.054, 0.083, 0.062, 0.048, 0.076]      # so thick is a month

## a month's spoilt forms, tied both ways: a pile that has been knocked even, and has not stayed so
static func _month(k: Cd, j: int) -> String:
	var nm := "vz_month_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 400 + j
	var H: float = MONTH[j]
	var y := 0.0
	var side: String = ["pack", "pack.o", "pack", "pack", "pack.o", "pack"][j]
	var n := 5
	for i in n:
		var h := H / n
		var o := v2(rng.randf_range(-0.004, 0.004), rng.randf_range(-0.005, 0.005))
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.016, 0.016)), Vector3(o.x, 0, o.y)))
		p.bx(side, -0.178, y, -0.245, 0.178, y + h, 0.245, 0.0, "tb")
		p.flat("pp.#c6bca2", Cd.rect2(-0.178, -0.245, 0.178, 0.245), y + h, true)
		p.pop()
		if i < n - 1:      # and a few that did not want to
			for q in 2:
				var a := rng.randf_range(-0.075, 0.075)
				p.push(Transform3D(Basis(Vector3.UP, a), Vector3(rng.randf_range(-0.012, 0.012), y + h * rng.randf_range(0.2, 0.9), rng.randf_range(-0.012, 0.012))))
				p.bx(["pp.#e0d8c4", "pp.#a4977b", "pp.#d3c8ae"][(i + q + j) % 3], -0.181, 0.0, -0.248, 0.181, 0.0011, 0.248, 0.0)
				p.pop()
		y += h
	for e in 2:
		var w := v2(0.1835, 0.006) if e == 0 else v2(0.006, 0.2505)
		p.bx("wo.#7a2b24", -w.x, 0.0, -w.y, w.x, H + 0.0015, w.y, 0.0, "b")
	return nm


## a clerk's shirt, hung on the line by its hem: its arms hang down, and the ink in them never comes out. The line is its origin
static func _shirt(k: Cd, j: int) -> String:
	var nm := "vz_shirt_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var key: String = ["mu.#a89e8b", "mu.#9d927c", "mu.#aea592"][j]
	var long: float = [0.84, 0.79, 0.88][j]
	for e: float in [-1.0, 1.0]:      # before and behind
		Parts.cloth(p, key, 0.62, long, 16, 12, func(u: float, v: float) -> Vector3:
			var a := (u - 0.5) * 2.0
			var w := lerpf(0.330, 0.245, smoothstep(0.0, 1.0, v))
			var sag := 0.028 * (1.0 - v) * (0.5 + 0.5 * cos(a * TAU * 0.80 + 0.0)) * (1.0 - absf(a) * 0.5)
			var end := long + 0.050 * (1.0 - absf(a)) - 0.085 * maxf(0.0, 1.0 - absf(a) / 0.34) * (1.0 if e > 0.0 else 0.4)
			return Vector3(a * w * e, -sag - end * v, e * (0.006 + 0.046 * sin(PI * minf(v * 1.15, 1.0)) * (1.0 - a * a)) + 0.013 * sin(a * 8.0 + j * 2.1 + e) * v), true, true)
	for s: float in [-1.0, 1.0]:
		var line := PackedVector3Array()
		var rr := PackedFloat32Array()
		for i in 21:
			var t := i / 20.0
			line.append(Vector3(s * (0.205 + 0.085 * sin(minf(t * 2.6, 1.0) * PI * 0.5) - 0.018 * t + 0.010 * sin(t * 7.0 + j + s)), -(long - 0.045) - 0.60 * t, 0.016 * sin(t * 5.0 + j * 1.7)))
			rr.append(lerpf(0.068, 0.050, t))
		p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.50)), Vector3.ZERO))
		var at := [0, 9, 13, 16, 20]
		for i in 4:
			p.tube([key, "mu.#7d7462", "mu.#4f483d", "mu.#2a2621"][i], line.slice(at[i], int(at[i + 1]) + 1), rr.slice(at[i], int(at[i + 1]) + 1), 12)
		p.pop()
	for s: float in [-1.0, 1.0]:      # two pegs
		p.bx("wd.#7b6a50", s * 0.205 - 0.006, -0.045, -0.013, s * 0.205 + 0.006, 0.030, 0.013, 0.0)
	return nm


## one clerk's place, its bed's head against the wall; over it the robe on its hook, and under that what its cuffs have done to the lime
static func _place(k: Cd, j: int) -> void:
	if not k.has_part("vz_cot"):
		var p := k.piece("vz_cot")
		for s: float in [-1.0, 1.0]:
			p.bx(OAK, s * 0.485 - 0.025, 0.0, 0.04, s * 0.485 + 0.025, 0.86, 0.09, 0.004)
			p.bx(OAK, s * 0.485 - 0.025, 0.0, 2.03, s * 0.485 + 0.025, 0.52, 2.08, 0.004)
			p.bx(OAK, s * 0.485 - 0.016, 0.24, 0.09, s * 0.485 + 0.016, 0.34, 2.03, 0.0)
		p.bx(OAK, -0.47, 0.42, 0.05, 0.47, 0.82, 0.075, 0.004)
		p.bx(OAK, -0.47, 0.30, 2.045, 0.47, 0.48, 2.07, 0.004)
		p.put_flat(Bath.pad(k, "mu.#a39b8b", 0.93, 1.92, 0.14), Transform3D(Basis.IDENTITY, Vector3(0, 0.30, 1.06)), k)
		p.bx("mu.#b0a899", -0.480, 0.36, 0.62, 0.480, 0.452, 0.82, 0.020)
		p.bx("wo.#4a3130", -0.488, 0.34, 0.72, 0.488, 0.462, 2.028, 0.022)
		p.put_flat(Bath.pad(k, "mu.#b0a899", 0.56, 0.32, 0.10), Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.43, 0.32)), k)
		p.sol_box(-0.51, 0, 0.0, 0.51, 0.48, 2.08)
		# and the chest at its foot, the shelf and the hook by its head
		p.bx(DARK, -0.42, 0.0, 2.16, 0.42, 0.34, 2.56, 0.008)
		p.bx(DARK, -0.44, 0.34, 2.14, 0.44, 0.40, 2.58, 0.008)
		p.bx("iron", -0.05, 0.25, 2.56, 0.05, 0.35, 2.587, 0.0)
		p.sol_box(-0.42, 0, 2.16, 0.42, 0.40, 2.56)
		p.bx(DARK, 0.62, 1.02, 0.0, 1.10, 1.045, 0.20, 0.003, "n")
		for x: float in [0.70, 1.02]:
			p.bx(DARK, x - 0.01, 0.90, 0.0, x + 0.01, 1.02, 0.14, 0.0, "n")
		p.bx(DARK, -1.22, 1.86, 0.0, -0.66, 1.92, 0.022, 0.003, "n")
		p.tube("iron", PackedVector3Array([Vector3(-0.94, 1.89, 0.02), Vector3(-0.94, 1.87, 0.12), Vector3(-0.94, 1.91, 0.15)]), 0.008, 6, true)
	k.put("vz_cot", Transform3D.IDENTITY)
	if not k.has_part("vz_cuffs"):
		var q := k.piece("vz_cuffs", 40.0)
		k.shadeless("vz_cuffs")
		q.piece_of("stain.k", Vector3(-0.58, -0.88, 0.003), Vector3(0.58, -0.88, 0.003), Vector3(0.58, 0.75, 0.003), Vector3(-0.58, 0.75, 0.003), Rect2(-0.58, -0.75, 1.16, 1.63))
	k.put("vz_cuffs", Transform3D(Basis.IDENTITY, Vector3(-0.94, 1.20, 0)))
	if j != 6:      # (one of them is at work)
		k.put(Craft.robe(k, "wo.#302b27", "wo.#443d36", 1.42), Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.0)), Vector3(-0.94, 1.90, 0.17)))
	k.put(candle(k), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(1.0, 1.045, 0.10)))
	# slippers, side by side or as they fell
	k.put(Homes._shoes(k, j % 4), Transform3D(Basis(Vector3.UP, 0.0 if j % 3 else 0.7), Vector3(0.76, 0.004, 1.02)))
	match j % 6:
		0:      # a comb
			k.bx("horn", 0.68, 1.045, 0.06, 0.80, 1.050, 0.10, 0.0)
		1:
			for i in 3:
				k.bx(["le.#4d4032", "pp.#a4977b", "le.#2c241c"][i], 0.64 + 0.045 * i, 1.045, 0.02, 0.68 + 0.045 * i, 1.25 - 0.02 * i, 0.17, 0.002)
		2:
			k.put(Parts.cup(k, "jar", 0.09), Transform3D(Basis.IDENTITY, Vector3(0.74, 1.045, 0.10)))
		3:
			k.put(Craft.die(k, 0.026, "pt.#b5a98e"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.74, 1.045, 0.10)))
		4:
			k.ball("old.c", Vector3(0.75, 1.068, 0.10), 0.042, 12, 0.55)
		5:      # a letter that has been read a great many times
			k.push(Transform3D(Basis(Vector3.UP, 0.3), Vector3(0.75, 1.046, 0.10)))
			k.bx("pp.#a99c7e", -0.05, 0.0, -0.07, 0.05, 0.004, 0.07, 0.0, "b")
			k.pop()


static func _long_table(z: Node3D, k: Cd) -> Node3D:
	var c := v2(13.7, 22.7)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	for i in 3:      # three planks
		k.bx(OAK, -0.46 + 0.308 * i, 0.712, -4.2, -0.46 + 0.308 * i + 0.302, 0.76, 4.2, 0.006)
	for i in 4:
		var w := -3.7 + 7.4 * i / 3.0
		k.bx(DARK, -0.42, 0.64, w - 0.04, 0.42, 0.712, w + 0.04, 0.0)
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, s * 0.36 - 0.04, 0.0, w - 0.04, s * 0.36 + 0.04, 0.64, w + 0.04, 0.004)
	k.bx(DARK, -0.03, 0.16, -3.7, 0.03, 0.26, 3.7, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx(OAK, s * 0.86 - 0.14, 0.41, -4.0, s * 0.86 + 0.14, 0.45, 4.0, 0.006)
		for i in 4:
			var w := -3.6 + 7.2 * i / 3.0
			k.bx(DARK, s * 0.86 - 0.11, 0.0, w - 0.03, s * 0.86 + 0.11, 0.41, w + 0.03, 0.0)
		k.sol_box(s * 0.86 - 0.14, 0, -4.0, s * 0.86 + 0.14, 0.45, 4.0)
	k.sol_box(-0.46, 0, -4.2, 0.46, 0.76, 4.2)
	var y := 0.76
	for w: float in [-2.6, 0.2, 2.6]:
		k.put(candle(k), Transform3D(Basis(Vector3.UP, w), Vector3(0.02, y, w)))
	for q: Array in [[-0.2, -3.15, 0.3], [0.12, -3.05, 0.2]]:
		k.put(Craft.die(k, 0.026, "pt.#b5a98e"), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], y, q[1])))
	var third := Cd.new()
	third.put(Craft.die(third, 0.026, "pt.#b5a98e"), Transform3D.IDENTITY)
	var die: Node3D = z.mover("ThirdDie", third, Transform3D(Basis(Vector3.UP, 1.0), Vector3(c.x + 0.05, y, c.y - 3.28)))
	for i in 12:      # twelve bowls, each at its place, one of them full
		var s := 1.0 if i % 2 else -1.0
		var at := Vector3(s * 0.31 + 0.01 * sin(i * 3.0), y, -2.55 + 1.02 * (i / 2) + 0.03 * sin(i * 5.0))
		k.put(bowl(k) if i == 7 else _empty(k), Transform3D(Basis.IDENTITY, at))
		k.tube("oak.d", PackedVector3Array([at + Vector3(0.0, 0.006, 0.16), at + Vector3(-s * 0.13, 0.010, 0.17)]), 0.0045, 5, true)
	k.put(Kitchen.platter(k, "food.bread", 0.17), Transform3D(Basis.IDENTITY, Vector3(0.05, y, 1.45)))
	k.put(Parts.ewer(k, 0.34, "tin"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.04, y, -1.10)))
	for i in 6:      # letters home, begun
		k.push(Transform3D(Basis(Vector3.UP, 0.35 * sin(i * 2.1)), Vector3((-0.24 if i % 2 else 0.24), y + 0.0015, 2.95 + 0.20 * i)))
		k.bx("pp.#b9ab8c", -0.075, 0.0, -0.105, 0.075, 0.0012, 0.105, 0.0, "b")
		for l in 2 + i % 3:
			k.flat("pt.#3a322a", Cd.rect2(-0.055, -0.08 + 0.022 * l, 0.055 - 0.02 * (l % 2), -0.076 + 0.022 * l), 0.0020, true)
		k.pop()
	k.pop()
	for w: float in [-5.2, 0.0, 5.2]:
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis(Vector3.UP, w), Vector3(c.x, 2.36, c.y + w)))
		k.tube("iron", PackedVector3Array([Vector3(c.x, 2.36, c.y + w), Vector3(c.x, FOLD - 0.07, c.y + w)]), 0.006, 5)
		z.omni(Vector3(c.x, 2.10, c.y + w), TALLOW, 1.5, 7.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.2})
	return die


## a wooden bowl, empty
static func _empty(k: Cd) -> String:
	if k.has_part("viz_wbowl"):
		return "viz_wbowl"
	var p := k.piece("viz_wbowl", 40.0)
	p.lathe(DARK, PackedVector2Array([v2(0.0, 0.0), v2(0.045, 0.0), v2(0.076, 0.024), v2(0.092, 0.058), v2(0.086, 0.060), v2(0.068, 0.028), v2(0.0, 0.012)]), 20)
	return "viz_wbowl"
