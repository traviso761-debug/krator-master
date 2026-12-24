extends RefCounted
## The working half of the Grand Vizier's house (cd_z_vizier.gd): the Ledger Hall and the clerks' house, and the small black and white things that stand about in all of
## it. THE LEDGER HALL: the old state barge on trestles, its gilding scraped off and sold, winged with pens where it had oars, a counting frame for its sail; twelve desks
## that row before it; on the north wall the account of every reign as one line, black above nothing and red below, which has come down the wall and gone on over the
## floor; and opposite nine hundred pigeon-holes, white for what is paid, black for what is owed and red for what is late. They are filed by their dates and by nothing
## else. In the eighth year somebody stepped back and saw what they were turning into.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Seals := preload("res://citadel/cd_z_seals.gd")
const WARM := Color(1.0, 0.87, 0.68)
const DAY := Color(0.90, 0.955, 1.0)
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "sill": "cu.sl"}
const GREY := "pt.#8f979f"
# the ship: its middle, its length, half its breadth, its deck; the counting frame stands a little astern
const SHIP := Vector3(-8.2, 0.0, 3.2)
const LONG := 14.0
const HALF := 1.7
const DECK := 1.78
const FX := -0.9
# the pigeon-holes: the two doors stand exactly 44 of them apart
const PW := 24.0 / 44.0
const PH := 0.46
const X0 := -11.0 - 9.5 * PW
const COLS := 62
const ROWS := 15
const FOOT := 0.5
const DEEP := 0.42
const DOORS := [8, 52]                   # the first of the three columns left out for each door (five rows high)
const MIDDLE := X0 + 33.5 * PW           # of the picture


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_hall(z)
	_debts(z)
	_ship(z)
	_line(z)
	_desks(z)
	_clerks(z)


# ------------------------------------------------------------------ small things
## a pot of ink with a pen in it
static func pot(k: Cd, red := false) -> String:
	var nm := "inkpot_%s" % ("r" if red else "k")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("gz.wh" if red else "gz.bk", PackedVector2Array([v2(0.0, 0.0), v2(0.052, 0.0), v2(0.064, 0.02), v2(0.066, 0.055), v2(0.050, 0.082), v2(0.034, 0.092), v2(0.040, 0.104), v2(0.030, 0.104), v2(0.028, 0.084)]), 16)
	p.lathe("lq.cr" if red else "lq.bk", PackedVector2Array([v2(0.030, 0.086), v2(0.0, 0.086)]), 12)
	p.tube("pt.wh", PackedVector3Array([Vector3(0.01, 0.05, 0.0), Vector3(-0.055, 0.21, 0.02), Vector3(-0.092, 0.32, 0.037)]), 0.003, 5)
	for s: float in [-1.0, 1.0]:
		p.sheet("pt.wh", [PackedVector3Array([Vector3(-0.045, 0.18, 0.016), Vector3(-0.045, 0.18, 0.016)]), PackedVector3Array([Vector3(-0.062, 0.225, 0.024), Vector3(-0.062 + s * 0.017, 0.215, 0.024 + s * 0.008)]), PackedVector3Array([Vector3(-0.078, 0.28, 0.032), Vector3(-0.078 + s * 0.019, 0.268, 0.032 + s * 0.009)]), PackedVector3Array([Vector3(-0.094, 0.325, 0.038), Vector3(-0.094, 0.325, 0.038)])], false, s, true)
	return nm


## a desk lamp: an iron foot and a white shade
static func lamp(k: Cd) -> String:
	if k.has_part("vz_lamp"):
		return "vz_lamp"
	var p := k.piece("vz_lamp")
	k.shadeless("vz_lamp")
	p.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.075, 0.0), v2(0.078, 0.012), v2(0.030, 0.028), v2(0.010, 0.05), v2(0.010, 0.30), v2(0.0, 0.30)]), 16)
	p.lathe("ln.wh", PackedVector2Array([v2(0.125, 0.225), v2(0.060, 0.365), v2(0.058, 0.365), v2(0.122, 0.225)]), 20)
	p.lathe("lq.bk", PackedVector2Array([v2(0.0, 0.372), v2(0.062, 0.366), v2(0.018, 0.378), v2(0.010, 0.395), v2(0.0, 0.397)]), 16)
	return "vz_lamp"


## a white drum on a cord, r wide; its cord goes `up` from the middle
static func drum(k: Cd, r: float, up: float) -> String:
	var nm := "vz_drum_%d_%d" % [roundi(r * 100), roundi(up * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	k.shadeless(nm)
	p.lathe("ln.wh", PackedVector2Array([v2(0.0, -r * 0.30), v2(r * 0.6, -r * 0.29), v2(r, -r * 0.24), v2(r, -r * 0.24), v2(r, r * 0.26), v2(r, r * 0.26), v2(0.0, r * 0.26)]), 32)
	for y: float in [-r * 0.245, r * 0.245]:
		p.lathe("lq.bk", PackedVector2Array([v2(r + 0.001, y - 0.012), v2(r + 0.012, y - 0.012), v2(r + 0.012, y + 0.012), v2(r + 0.001, y + 0.012)]), 32)
	p.tube("lq.bk", PackedVector3Array([Vector3(0, r * 0.26, 0), Vector3(0, up, 0)]), 0.006, 6)
	return nm


## a plain black chair
static func chair(k: Cd) -> String:
	if k.has_part("viz_chair"):
		return "viz_chair"
	var p := k.piece("viz_chair")
	for s: float in [-1.0, 1.0]:
		p.bx("lq.bk", s * 0.20 - 0.017, 0.0, 0.17, s * 0.20 + 0.017, 0.45, 0.204, 0.004)
		p.bx("lq.bk", s * 0.20 - 0.017, 0.0, -0.204, s * 0.20 + 0.017, 1.24, -0.17, 0.004)
		p.bx("lq.bk", s * 0.20 - 0.012, 0.20, -0.17, s * 0.20 + 0.012, 0.225, 0.17, 0.0)
	p.bx("lq.bk", -0.23, 0.45, -0.21, 0.23, 0.478, 0.22, 0.006)
	for y: float in [0.72, 0.84, 0.96, 1.08, 1.20]:
		p.bx("lq.bk", -0.20, y - 0.012, -0.195, 0.20, y + 0.012, -0.178, 0.0)
	p.sol_box(-0.22, 0, -0.21, 0.22, 0.95, 0.21)
	return "viz_chair"


## a black cat that sits and looks at what is before it (-z is its back)
static func cat(k: Cd) -> String:
	if k.has_part("vz_cat"):
		return "vz_cat"
	var p := k.piece("vz_cat")
	p.tube("vt.bk", PackedVector3Array([Vector3(0, 0.030, -0.075), Vector3(0, 0.075, -0.070), Vector3(0, 0.150, -0.030), Vector3(0, 0.225, 0.010), Vector3(0, 0.275, 0.022)]), PackedFloat32Array([0.062, 0.088, 0.076, 0.055, 0.040]), 14, true)
	for s: float in [-1.0, 1.0]:
		p.ball("vt.bk", Vector3(s * 0.055, 0.050, -0.035), 0.050, 10, 1.0)
		p.tube("vt.bk", PackedVector3Array([Vector3(s * 0.030, 0.19, 0.030), Vector3(s * 0.028, 0.09, 0.050), Vector3(s * 0.028, 0.012, 0.056), Vector3(s * 0.028, 0.010, 0.082)]), PackedFloat32Array([0.026, 0.017, 0.014, 0.013]), 8, true)
	var tail := PackedVector3Array()
	for i in 12:
		var a := -1.75 + 2.5 * i / 11.0
		tail.append(Vector3(cos(a) * 0.125, 0.018, sin(a) * 0.125 - 0.03))
	p.tube("vt.bk", tail, PackedFloat32Array([0.022, 0.021, 0.020, 0.019, 0.018, 0.018, 0.017, 0.016, 0.015, 0.013, 0.010, 0.006]), 8, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.42), Vector3(0, 0.312, 0.036)))      # (its head, bent)
	p.ball("vt.bk", Vector3.ZERO, 0.050, 14, 0.90)
	p.ball("vt.bk", Vector3(0, -0.012, 0.040), 0.024, 10, 0.8)
	for s: float in [-1.0, 1.0]:
		p.lathe_at("vt.bk", v2(s * 0.028, -0.004), PackedVector2Array([v2(0.020, 0.030), v2(0.012, 0.054), v2(0.0, 0.076)]), 6)
		p.ball("g.lime", Vector3(s * 0.020, 0.008, 0.044), 0.0065, 7)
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


## a drawn window (1.5 x 2.125 m at s 1), its foot at y, in the frame of a wall
static func inkwin(k: Cd, x: float, y: float, s := 1.0) -> void:
	k.piece_of("pi.inkwin", Vector3(x - 0.75 * s, y, 0.006), Vector3(x + 0.75 * s, y, 0.006), Vector3(x + 0.75 * s, y + 2.125 * s, 0.006), Vector3(x - 0.75 * s, y + 2.125 * s, 0.006), Rect2(0.002, 0.002, 0.996, 0.996))


## the blot of clerk j (0..11), as a picture's cell
static func blot(j: int) -> Rect2:
	return Rect2(0.25 * (j % 4) + 0.004, (j / 4) / 3.0 + 0.005, 0.242, 0.323)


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
	var r := Rooms.dress(z, "vizier.ledgers", {"floor": {"key": "wood"}, "bands": [[0.0, 0.12, "pt.bk"], [0.12, 99.0, "pt.wh"]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": "pt.bk", "bracket": "pt.bk", "gold": "pt.bk", "gap": 2.4, "board": "pt.wh", "h": 0.55, "w": 0.30}}, {"win": {0: wins}})
	for j: int in [1, 3]:      # two rows of windows that were not paid for
		Sets.on(z, r, j, func(_L: float) -> void:
			for i in 5:
				inkwin(k, -5.0 + 2.5 * i, 5.2)
				if not (j == 1 and i == 0):
					inkwin(k, -5.0 + 2.5 * i, 0.95))
	for q: Array in [[7.9, 0.0], [7.9, 4.0], [14.5, 0.0], [14.5, 4.0]]:
		k.put(drum(k, 0.52, 4.9), Transform3D(Basis.IDENTITY, Vector3(q[0], 3.95, q[1])))
		z.area(Vector3(q[0], 3.76, q[1]), Vector3.DOWN, 0.9, 0.9, WARM, 5.2, 8.0, {"role": "eve", "by": 0.10, "gi": 1.2, "fog": 0.6})
	z.omni(Vector3(2.0, 2.7, -6.5), DAY, 0.40, 4.5, {"role": "day", "gi": 0.5, "fog": 0.2})      # (the way in from the court)
	z.probe(Vector3(-8.0, 4.5, 2.5), Vector3(18.4, 9.3, 13.4), {"interior": true, "box": true, "off": Vector3(1.0, 1.2, -4.2)})
	z.probe(Vector3(10.0, 4.5, 2.5), Vector3(18.4, 9.3, 13.4), {"interior": true, "box": true, "off": Vector3(0.0, -1.6, -1.0)})


static func _pane(x: float, y: float, w: float, h: float, e: float) -> Dictionary:
	return {"x": x - 1.0, "y": y, "w": w, "h": h, "head": "trap", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.7, "open": true, "sill": "cu.sl", "lamp": [DAY, e * 1.45, 16.0, 0.6]}


# ------------------------------------------------------------------ the debts
## what lies at (x from the picture's middle, y): 0 plain, 1 white, 2 black, 3 red
static func owed(x: float, y: float, dot: int) -> int:
	const W := 2.55
	if y < W:      # the water: it comes again upside down, with every third line gone
		if dot % 4 == 0:
			return 2 if sin(x * 2.3 + dot * 1.7) > 0.72 else 0
		var up := owed(x + 0.11 * sin(y * 15.0), W + 0.09 + (W - y) * 1.22, 1)
		return up if absf(x) < 8.4 else (2 if up == 2 and dot % 2 == 0 else 0)
	var a := absf(x)
	if y < W + 0.09:
		return 2
	var got := 0
	# far hills, the giant, cypresses
	var hill := W + 0.75 + 0.55 * sin(x * 0.62 + 0.8) + 0.30 * sin(x * 1.55 + 2.0) + 0.16 * sin(x * 3.4)
	if a > 4.4 and absf(y - hill) < 0.075:
		got = 2
	var g := v2(x + 7.4, y - 5.55).length()
	if absf(g - 1.42) < 0.085 or (g < 1.42 and v2(x + 6.95, y - 5.75).length() > 1.40):
		got = 3
	if v2(x - 7.3, y - 6.2).length() < 0.40 and v2(x - 7.52, y - 6.34).length() > 0.36:      # (and the Station, going over)
		got = 2
	for t: Array in [[4.95, 2.3, 0.30], [5.75, 3.0, 0.34], [6.55, 1.9, 0.27]]:
		var u := (y - W) / float(t[1])
		if u > 0.0 and u < 1.0 and absf(a - float(t[0])) < float(t[2]) * pow(sin(PI * pow(u, 0.55)), 0.8) + 0.02:
			got = 2
	# the two wound towers
	if absf(a - 3.78) < 0.25 and y < 5.15:
		got = 2 if fposmod(y * 1.9 + x * 1.2 * signf(x), 0.62) < 0.31 else 1
	if y >= 5.15 and y < 5.75 and absf(a - 3.78) < 0.31 * sqrt(maxf(0.0, 1.0 - pow((y - 5.15) / 0.6, 1.6))):
		got = 3
	# the house
	if a < 3.42 and y < 4.36:
		got = 1
		if y > 4.20 or a > 3.32:
			got = 2
		for q: Array in [[0.0, 0.86, 1.52], [1.62, 0.40, 1.12], [2.66, 0.40, 1.12]]:
			var dx := absf(a - float(q[0]))
			var h: float = q[2]
			var w: float = q[1]
			var v := y - W
			var half := w if v < h - w * 1.05 else w * sqrt(maxf(0.0, 1.0 - pow((v - h + w * 1.05) / (w * 1.05), 1.7)))
			if dx < half + 0.13 and v < h + 0.12:
				got = 2
			if dx < half and v < h:
				got = 3 if q[0] == 0.0 else 0
			if q[0] == 0.0 and dx < half * 0.45 and v < h * 0.62:
				got = 0
	# the drum, the dome, its spike
	if a < 1.92 and y >= 4.36 and y < 4.92:
		got = 0 if y > 4.52 and y < 4.80 and fposmod(a + 0.16, 0.48) < 0.20 else 2
	if y >= 4.92 and y < 7.10:
		var t := (y - 4.92) / 2.18
		var w := lerpf(1.92, 2.16, sin(t / 0.22 * PI * 0.5)) if t < 0.22 else 2.16 * pow(1.0 - pow((t - 0.22) / 0.78, 1.8), 0.72)
		if a < w:
			got = 1 if posmod(floori((asin(clampf(x / w, -1.0, 1.0)) / PI + 0.5) * 9.0), 2) == 0 and a < w - 0.11 else 2
			if absf(t - 0.16) < 0.035:
				got = 3
	if a < 0.075 and y >= 7.05:
		got = 3
	return got


static func _debts(z: Node3D) -> void:
	var k: Cd = z.k
	var r: Dictionary = z.rec("vizier.ledgers")
	var x1 := X0 + COLS * PW
	var top := FOOT + ROWS * PH
	var over := FOOT + 5 * PH        # over the doors
	var gap := func(c: int) -> bool:
		return (c >= int(DOORS[0]) and c < int(DOORS[0]) + 3) or (c >= int(DOORS[1]) and c < int(DOORS[1]) + 3)
	var runs: Array = [[X0, X0 + PW * int(DOORS[0])], [X0 + PW * (int(DOORS[0]) + 3), X0 + PW * int(DOORS[1])], [X0 + PW * (int(DOORS[1]) + 3), x1]]
	Sets.on(z, r, 2, func(_L: float) -> void:      # (its x runs west: a place x of the zone is at 1 - x)
		var B := "pt.wh"
		k.quad("pt.bk", Vector3(1.0 - x1, over, 0.012), Vector3(1.0 - X0, over, 0.012), Vector3(1.0 - X0, top, 0.012), Vector3(1.0 - x1, top, 0.012), Vector3(0, 0, 1))
		for q: Array in runs:
			var a := 1.0 - float(q[1])
			var b := 1.0 - float(q[0])
			k.quad("pt.bk", Vector3(a, FOOT, 0.012), Vector3(b, FOOT, 0.012), Vector3(b, over, 0.012), Vector3(a, over, 0.012), Vector3(0, 0, 1))
			k.bx("pt.bk", a - 0.012, 0.0, 0.0, b + 0.012, 0.10, DEEP - 0.03, 0.0, "b")
			k.bx(B, a - 0.012, 0.10, 0.0, b + 0.012, FOOT - 0.012, DEEP, 0.0, "b")
			var n := roundi((b - a) / (PW * 2.0))
			for i in n:      # drawers under it for what is in dispute
				var c := a + (b - a) * (i + 0.5) / n
				k.bx(B, c - (b - a) / n * 0.5 + 0.03, 0.14, DEEP, c + (b - a) / n * 0.5 - 0.03, 0.45, DEEP + 0.014, 0.003, "b")
				k.lathe_z("lq.bk", Vector3(c, 0.30, DEEP + 0.012), 0.022, 0.030, 10)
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
		k.bx("pt.bk", 1.0 - x1 - 0.06, top, 0.0, 1.0 - X0 + 0.06, top + 0.10, DEEP + 0.06, 0.008, "n")
		# the rolls
		var keys := ["pp.cm", "pp.wh", "pp.bk", "pp.cr"]
		var names: Array = []
		for j in 4:
			var nm := "debt_%d" % j
			var p := k.piece(nm, 50.0)
			k.shadeless(nm)
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			p.lathe(keys[j], PackedVector2Array([v2(0.0555, -0.30), v2(0.0555, 0.0)]), 9)
			p.pop()
			var end := PackedVector3Array()
			var core := PackedVector3Array()
			for i in 9:
				var a := TAU * i / 9.0
				end.append(Vector3(cos(a) * 0.0555, sin(a) * 0.0555, 0.0))
				if i % 2 == 0:
					core.append(Vector3(cos(a) * 0.013, sin(a) * 0.013, 0.0015))
			p.face(keys[j], end, Vector3(0, 0, 1))
			p.face("pt.bk" if j != 2 else "pp.gy", core, Vector3(0, 0, 1))
			names.append(nm)
		var rng := RandomNumberGenerator.new()
		rng.seed = 900
		var holes := 0
		for c in COLS:
			for i in ROWS:
				if i < 5 and gap.call(c):
					continue
				holes += 1
				var hx := X0 + PW * (c + 0.5)
				var hy := FOOT + PH * i + 0.011
				for q in 16:
					var x := hx + (q % 4 - 1.5) * 0.127
					var y := hy + 0.0555 + (q / 4) * 0.110
					var what := owed(x - MIDDLE, y, i * 4 + q / 4)
					if rng.randf() < 0.012:
						what = rng.randi_range(0, 3)
					if rng.randf() < 0.006:
						continue
					k.put(names[what], Transform3D(Basis.IDENTITY, Vector3(1.0 - x + rng.randf_range(-0.003, 0.003), y, DEEP - 0.045 + rng.randf_range(-0.035, 0.022))))
		z.set_meta("holes", holes)
		# the rail, and two ladders that run on it
		k.tube("iron", PackedVector3Array([Vector3(1.0 - x1 - 0.1, top + 0.17, DEEP + 0.10), Vector3(1.0 - X0 + 0.1, top + 0.17, DEEP + 0.10)]), 0.018, 8, true)
		for i in 12:
			var x := 1.0 - x1 + (x1 - X0) * (i + 0.5) / 12.0
			k.tube("iron", PackedVector3Array([Vector3(x, top + 0.09, DEEP - 0.02), Vector3(x, top + 0.17, DEEP + 0.10)]), 0.011, 6)
		for x: float in [-3.1, 5.6]:
			k.put(Craft.ladder(k, 7.62, 1.30), Transform3D(Basis.IDENTITY, Vector3(1.0 - x, 0.0, DEEP + 1.42)))
			k.sol_hull(PackedVector3Array([Vector3(1.0 - x - 0.24, 0, DEEP + 1.46), Vector3(1.0 - x + 0.24, 0, DEEP + 1.46), Vector3(1.0 - x - 0.24, 0, DEEP + 1.38), Vector3(1.0 - x + 0.24, 0, DEEP + 1.38), Vector3(1.0 - x - 0.24, 2.2, DEEP + 1.10), Vector3(1.0 - x + 0.24, 2.2, DEEP + 1.10), Vector3(1.0 - x - 0.24, 2.2, DEEP + 0.9), Vector3(1.0 - x + 0.24, 2.2, DEEP + 0.9)])))
	z.thing({"id": "viz.ledgers.wall", "p": Vector3(MIDDLE, 2.6, 8.4), "kind": "read", "reach": 9.0})
	z.thing({"id": "viz.ledgers.rolls", "p": Vector3(6.4, 1.3, 8.5), "kind": "take", "reach": 2.4})
	z.thing({"id": "viz.ledgers.rolls2", "p": Vector3(-6.4, 1.3, 8.5), "kind": "take", "reach": 2.4})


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


static func _ship(z: Node3D) -> void:
	var k: Cd = z.k
	var WOOD := "wd.bk"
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
	k.sheet(WOOD, rows, false, -1.0)
	k.sheet("wood", ins, false, 1.0)
	for s: float in [-1.0, 1.0]:
		var rail := PackedVector3Array()
		for j in 61:
			rail.append(_at(-1.0 + 2.0 * j / 60.0, s, -0.012))
		k.tube("pt.wh", rail, 0.045, 10, true)
		for v: float in [0.30, 0.44, 0.58, 0.72, 0.86]:      # bare wood, where the gilding was
			var line := PackedVector3Array()
			for j in 49:
				line.append(_at(-0.975 + 1.95 * j / 48.0, s * v, 0.005))
			k.tube("plank", line, 0.010, 5)
	k.tube(WOOD, PackedVector3Array([Vector3(-6.9, _keel(0.985) + 0.1, 0), Vector3(-4.5, 0.76, 0), Vector3(-2.0, 0.66, 0), Vector3(2.0, 0.66, 0), Vector3(4.5, 0.76, 0), Vector3(6.9, _keel(0.985) + 0.1, 0)]), 0.07, 8, true)
	# stem and stern
	for q: Array in [[1.0, 1.25], [-1.0, 0.85]]:
		var e := Vector3(float(q[0]) * LONG * 0.5, _top(q[0]), 0)
		var f: float = q[1]
		var pts := PackedVector3Array([e + Vector3(-float(q[0]) * 0.18 * f, -0.40 * f, 0), e])
		for j in 26:
			var t := j / 25.0
			var a := -0.35 + t * TAU * 1.22
			var g := lerpf(0.40, 0.07, t) * f
			pts.append(e + Vector3(float(q[0]) * (0.16 * f + cos(a - PI * 0.5) * g), 0.62 * f + sin(a - PI * 0.5) * g * 1.05, 0))
		k.tube(WOOD, pts, Craft._taper(pts.size(), 0.075 * f, 0.024), 12, true)
	# the deck, and what one can stand on
	k.flat("wood", _plan(-0.95, 0.95, 0.05), DECK)
	k.sol_floor(_plan(-0.93, 0.93, 0.06), DECK, 0.24)
	var hull := PackedVector3Array()
	for p: Vector2 in _plan(-0.90, 0.90, 0.10):
		hull.append(Vector3(p.x, 0.02, p.y))
		hull.append(Vector3(p.x, DECK - 0.1, p.y))
	k.sol_hull(hull)
	# trestles
	for x: float in [-4.4, -1.6, 1.6, 4.4]:
		var y := _keel(x / 7.0) - 0.035
		k.bx("plank", x - 0.09, y - 0.18, -1.15, x + 0.09, y, 1.15, 0.008)
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				k.tube("plank", PackedVector3Array([Vector3(x + t * 0.05, y - 0.10, s * 0.90), Vector3(x + t * 0.32, 0.0, s * 1.12)]), 0.050, 7, true)
			k.tube("plank", PackedVector3Array([Vector3(x - 0.24, y * 0.34, s * 1.05), Vector3(x + 0.24, y * 0.34, s * 1.05)]), 0.028, 6, true)
			k.prism("plank", PackedVector2Array([v2(x - 0.07, minf(s * 0.62, s * 1.10)), v2(x + 0.07, minf(s * 0.62, s * 1.10)), v2(x + 0.07, maxf(s * 0.62, s * 1.10)), v2(x - 0.07, maxf(s * 0.62, s * 1.10))]), y - 0.01, y + 0.16)
	# a rope to keep one on board
	var posts: Array = []
	for i in 13:
		var u := -0.84 + 0.14 * i
		posts.append(u)
	for s: float in [-1.0, 1.0]:
		for i in 13:
			var u: float = posts[i]
			var p := Vector3(u * 7.0, _top(u), s * (wide(u) - 0.05))
			if s < 0.0 and i == 6:
				continue
			k.tube("iron", PackedVector3Array([p - Vector3(0, 0.06, 0), Vector3(p.x, DECK + 0.98, p.z)]), 0.014, 7, true)
			k.ball("lq.bk", Vector3(p.x, DECK + 1.0, p.z), 0.030, 10)
			if i < 12 and not (s < 0.0 and (i == 5 or i == 6)):
				var w: float = posts[i + 1]
				var q := Vector3(w * 7.0, 0, s * (wide(w) - 0.05))
				for y: float in [DECK + 0.94, DECK + 0.55]:
					var a := Vector3(p.x, y, p.z)
					var b := Vector3(q.x, y, q.z)
					k.tube("rope", PackedVector3Array([a, a.lerp(b, 0.25) - Vector3(0, 0.030, 0), a.lerp(b, 0.5) - Vector3(0, 0.040, 0), a.lerp(b, 0.75) - Vector3(0, 0.030, 0), b]), 0.010, 6)
				var m := Vector3((p.x + q.x) * 0.5, DECK + 0.5, (p.z + q.z) * 0.5)
				k.cols.append({"k": "box", "xf": k.xf * Transform3D(Basis(Vector3.UP, -atan2(q.z - p.z, q.x - p.x)), m), "size": Vector3(v2(q.x - p.x, q.z - p.z).length() + 0.04, 1.0, 0.07)})
	for s: float in [-1.0, 1.0]:      # (and at both ends)
		k.sol_box(minf(s * 5.95, s * 6.2), DECK, -0.9, maxf(s * 5.95, s * 6.2), DECK + 1.1, 0.9)
	_sail(z, k)
	# pens for oars
	for x: float in [-4.7, -3.2, -1.7, 1.7, 3.2, 4.7]:
		var u := x / 7.0
		for s: float in [-1.0, 1.0]:
			k.put(_quill(k, s), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(x, 0, s * (wide(u) + 0.075))))
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, _top(u) + 0.05, s * (wide(u) + 0.075))))
			var ring := PackedVector3Array()
			for i in 13:
				ring.append(Vector3(cos(TAU * i / 12.0) * 0.062, 0, sin(TAU * i / 12.0) * 0.062))
			k.tube("iron", ring, 0.011, 6)
			k.pop()
			k.sol_hull(PackedVector3Array([Vector3(x - 0.06, 0, s * (wide(u) - 0.3)), Vector3(x + 0.28, 0, s * (wide(u) - 0.3)), Vector3(x - 0.06, 2.0, s * wide(u)), Vector3(x + 0.1, 2.0, s * wide(u)), Vector3(x - 0.06, 2.0, s * (wide(u) + 0.14)), Vector3(x + 0.1, 2.0, s * (wide(u) + 0.14)), Vector3(x + 0.28, 0, s * (wide(u) - 0.16))]))
	# the reader's desk in the bows, with the book out of which it is read aloud
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(5.05, DECK, 0)))      # (its front, where one stands, is behind: west)
	k.bx("lq.bk", -0.30, 0.0, -0.16, 0.30, 0.05, 0.16, 0.006)
	k.bx("lq.bk", -0.05, 0.05, -0.05, 0.05, 1.02, 0.05, 0.004)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.46), Vector3(0, 1.06, 0)))
	k.bx("lq.bk", -0.50, -0.03, -0.32, 0.50, 0.0, 0.34, 0.006)
	k.bx("lq.bk", -0.50, 0.0, -0.34, 0.50, 0.05, -0.31, 0.004)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.002, 0.02)))
	Seals._book(k, 0.40, 0.54, 0.075)
	k.pop()
	k.pop()
	k.sol_box(-0.4, 0.0, -0.25, 0.4, 1.1, 0.25)
	k.pop()
	# the lamp from the stem
	var hook := Vector3(LONG * 0.5 + 0.05, _top(1.0) + 0.30, 0)
	k.tube("lq.bk", PackedVector3Array([hook + Vector3(0.12, 0.02, 0), hook + Vector3(0.12, -0.42, 0)]), 0.006, 5)
	k.put(Shed.lantern(k, "wh", 1), Transform3D(Basis.IDENTITY, hook + Vector3(0.12, -0.62, 0)))
	# the state chair in the stern, and who sits in it now
	k.put(chair(k), Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(1.35, 1.35, 1.35)), Vector3(-5.35, DECK, 0)))
	k.put(Shed.sack(k, 1), Transform3D(Basis(Vector3.UP, 1.2).scaled(Vector3(0.9, 0.9, 0.9)), Vector3(-5.35, DECK + 0.64, 0)))
	k.put(Shed.sack(k, 2), Transform3D(Basis(Vector3.UP, 2.6).scaled(Vector3(0.9, 0.9, 0.9)), Vector3(-4.85, DECK, 0.62)))
	k.pop()
	Sets.flight(z, SHIP + Vector3(0.0, DECK, -HALF + 0.10), v2(0, -1), 1.5, DECK, 3.0, {"key": "wood", "open": true, "rail": "iron", "soffit": "plank"})
	z.omni(SHIP + Vector3(7.3, 1.95 + 1.4, 0), WARM, 1.3, 7.0, {"role": "eve", "by": 0.05, "gi": 1.0, "fog": 0.5, "flick": 0.4})
	z.omni(SHIP + Vector3(-1.0, 3.0, -2.9), WARM, 0.8, 7.0, {"role": "eve", "by": 0.0, "gi": 0.8, "fog": 0.3})
	_sea(k)
	z.thing({"id": "viz.ledgers.ship", "p": SHIP + Vector3(6.2, 1.8, -1.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "viz.ledgers.frame", "p": SHIP + Vector3(FX, 5.2, 0), "kind": "read", "reach": 7.0})
	z.thing({"id": "viz.ledgers.pens", "p": SHIP + Vector3(3.2, 1.6, -1.9), "kind": "look", "reach": 3.2})
	z.thing({"id": "viz.ledgers.aloud", "p": SHIP + Vector3(5.0, DECK + 1.1, 0), "kind": "read", "reach": 2.2})
	z.thing({"id": "viz.ledgers.seat", "p": SHIP + Vector3(-5.3, DECK + 0.9, 0), "kind": "look", "reach": 2.4})


## the counting frame: two masts, nine rods, ten beads to a rod. What has been counted stands astern, and is red
static func _sail(z: Node3D, k: Cd) -> void:
	var y1 := 8.15
	for s: float in [-1.0, 1.0]:
		var x := FX + s * 4.25
		k.tube("wd.bk", PackedVector3Array([Vector3(x, DECK - 0.1, 0), Vector3(x, y1, 0)]), [0.095, 0.070], 14, true)
		for y: float in [DECK + 0.03, 3.05, 7.92]:
			k.lathe_at("pt.wh", v2(x, 0.0), PackedVector2Array([v2(0.085, y - 0.05), v2(0.112, y - 0.03), v2(0.112, y + 0.03), v2(0.085, y + 0.05)]), 16)
		k.ball("pt.wh", Vector3(x, y1 + 0.06, 0), 0.11, 14)
		k.sol_cyl(Vector3(x, DECK, 0), 0.12, 3.0)
		for t: float in [-1.0, 1.0]:      # shrouds one can climb to the upper rods
			var feet: Array = []
			var head := Vector3(x, 7.70, t * 0.09)
			for i in 3:
				var fx := x + (i - 1) * 0.42
				var f := Vector3(fx, _top(fx / 7.0) + 0.02, t * (wide(fx / 7.0) - 0.04))
				feet.append(f)
				k.tube("rope", PackedVector3Array([f, head]), 0.011, 5)
			for i in range(1, 13):
				var g := i * 0.40 / 6.0
				k.tube("rope", PackedVector3Array([(feet[0] as Vector3).lerp(head, g), (feet[1] as Vector3).lerp(head, g), (feet[2] as Vector3).lerp(head, g)]), 0.008, 5)
	for q: Array in [[Vector3(FX + 4.25, y1 - 0.1, 0), Vector3(7.25, _top(1.0) + 0.9, 0)], [Vector3(FX - 4.25, y1 - 0.1, 0), Vector3(-7.15, _top(-1.0) + 0.65, 0)]]:      # stays, with the month's totals pegged to them
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var pts := PackedVector3Array()
		for i in 13:
			pts.append(a.lerp(b, i / 12.0) - Vector3(0, 0.22 * sin(PI * i / 12.0), 0))
		k.tube("rope", pts, 0.009, 5)
		for i in range(1, 12):
			k.put(bill(k, [0, 2][i % 2]), Transform3D(Basis(Vector3.UP, 0.25 * sin(i * 2.0)).scaled(Vector3(2.4, 2.4, 2.4)), pts[i]))
	var many := [4, 7, 2, 9, 6, 8, 3, 10, 7]
	for i in 9:
		var y := 3.36 + 0.535 * i
		k.tube("iron", PackedVector3Array([Vector3(FX - 4.2, y, 0), Vector3(FX + 4.2, y, 0)]), 0.020, 8)
		var m: int = many[i]
		for j in 10:
			var x := FX - 4.0 + 0.405 * j if j < m else FX + 4.0 - 0.405 * (9 - j)
			if i == 0 and j == m - 1:
				continue      # (the one that can be moved)
			k.put(_bead(k, "lq.cr" if j < m else ("lq.bk" if j == 4 or j == 5 else "lq.wh")), Transform3D(Basis(Vector3.RIGHT, i * 1.3 + j * 0.7), Vector3(x, y, 0)))
	# one can pay a little back. It does not last
	var red := Cd.new()
	red.put(_bead(red, "lq.cr"), Transform3D.IDENTITY)
	var rod := Vector3(0, 3.36, 0)
	var from := FX - 4.0 + 0.405 * (int(many[0]) - 1)
	var to := FX + 4.0 - 0.405 * (10 - int(many[0]))
	var node: Node3D = z.mover("Bead", red, Transform3D(Basis.IDENTITY, SHIP + rod + Vector3(from, 0, 0)))
	var st := {"x": from, "go": from, "t": 0.0}
	z.tick(func(dt: float) -> void:
		if float(st["t"]) > 0.0:
			st["t"] = float(st["t"]) - dt
			if float(st["t"]) <= 0.0:
				st["go"] = from
		var x: float = st["x"]
		if absf(x - float(st["go"])) > 0.001:
			x = move_toward(x, st["go"], dt * (2.6 if float(st["go"]) > from + 0.1 else 0.35))
			st["x"] = x
			node.position = SHIP + rod + Vector3(x, 0, 0)
			node.rotation.x = (x - from) * 1.4)
	z.use(SHIP + Vector3(from + 0.6, 3.3, -0.3), "Pay something back", func() -> bool:
		st["go"] = to
		st["t"] = 7.0
		if z.host != null:
			z.host.sound("wood_click", z.to_global(SHIP + rod + Vector3(from, 0, 0)), -4.0)
		return true, {"reach": 2.6, "sub": "The bead goes over with a click."})


## a wooden bead like a melon, on a rod that runs along x
static func _bead(k: Cd, key: String) -> String:
	var nm := "vz_bead_" + key.replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rows: Array = []
	for j in 13:
		var t := -1.0 + j / 6.0
		var g := 0.030 + 0.215 * pow(maxf(0.0, 1.0 - pow(absf(t), 2.5)), 0.55)
		var row := PackedVector3Array()
		for i in 33:
			var a := TAU * i / 32.0
			var f := g * (1.0 - 0.10 * pow(absf(cos(a * 4.0)), 3.0) * (1.0 - absf(t)))
			row.append(Vector3(t * 0.195, cos(a) * f, sin(a) * f))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	return nm


## a pen four times as tall as a clerk: its nib on the floor under the ship's side, its feather up and out. Origin: at the gunwale, on the floor; +z outboard; `s`: which side
static func _quill(k: Cd, s: float) -> String:
	var nm := "vz_quill_%s" % ("a" if s > 0.0 else "b")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var c := Curve3D.new()
	c.bake_interval = 0.05
	var P := [Vector3(0.22, 0.012, -0.34), Vector3(0.13, 1.0, -0.17), Vector3(0.0, 2.05, 0.0), Vector3(-0.30, 3.5, 0.36), Vector3(-0.85, 4.75, 0.86), Vector3(-1.75, 5.65, 1.42)]
	for i in P.size():
		var a: Vector3 = P[maxi(i - 1, 0)]
		var b: Vector3 = P[mini(i + 1, P.size() - 1)]
		var q: Vector3 = P[i]
		c.add_point(q * Vector3(s, 1, 1), (a - b) * Vector3(s, 1, 1) / 6.0, (b - a) * Vector3(s, 1, 1) / 6.0)
	var l := c.get_baked_length()
	var pts := PackedVector3Array()
	var rr := PackedFloat32Array()
	for i in 41:
		var t := i / 40.0
		pts.append(c.sample_baked(l * t))
		rr.append(lerpf(0.008, 0.040, minf(1.0, t / 0.16)) * (1.0 if t < 0.45 else lerpf(1.0, 0.12, (t - 0.45) / 0.55)))
	p.tube("pt.wh", pts.slice(3), rr.slice(3), 9, true)
	p.tube("lq.bk", pts.slice(0, 5), rr.slice(0, 5), 9, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for e: float in [-1.0, 1.0]:
		var rows: Array = []
		for i in 71:
			var t := 0.40 + 0.60 * i / 70.0
			var o := c.sample_baked(l * t)
			var d := (c.sample_baked(minf(l, l * t + 0.06)) - c.sample_baked(l * t - 0.06)).normalized()
			var side := d.cross(Vector3(0.0, -0.35, 1.0)).normalized()
			var u := i / 70.0
			var w := 0.36 * pow(sin(PI * pow(u, 0.62)), 0.75) * (1.0 if e * s > 0.0 else 0.72)
			if i % 9 == 4 or i % 23 == 11:
				w *= rng.randf_range(0.52, 0.80)
			var cup := side.cross(d) * w
			var row := PackedVector3Array()
			for g: float in [0.0, 0.34, 0.68, 1.0]:
				row.append(o + side * e * w * g + d * w * g * 0.85 + cup * 0.22 * g * g)
			rows.append(row)
		p.sheet("mu.wh", rows, false, e, true)
	return nm


## it is afloat on what has been spilt: waves, drawn on the boards with a pen by somebody who had an hour to spare every evening for a winter
static func _sea(k: Cd) -> void:
	var p := k.piece("vz_wave", 40.0)
	for r: float in [0.44, 0.33, 0.22]:
		var line := PackedVector2Array()
		for i in 13:
			var a := lerpf(0.52, PI - 0.52, i / 12.0)
			line.append(v2(cos(a) * r, sin(a) * r))
		Flow.ribbon(p, "pt.bk", line, 0.017, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 46:
		for j in 26:
			var x := -9.2 + 0.80 * i * 0.5
			var w := -4.4 + 0.36 * j
			if (i + j) % 2 != 0:
				continue
			var d := pow(x / 8.6, 2.0) + pow(w / 3.35, 2.0)
			if d > 1.0 + 0.35 * rng.randf() or rng.randf() < 0.10 * d or SHIP.z + w + 0.5 > 8.5:
				continue
			k.put("vz_wave", Transform3D(Basis.IDENTITY, SHIP + Vector3(x, 0.005, w)))
	for q: Array in [[-4.7, 1.0], [-3.2, 1.0], [-1.7, 1.0], [1.7, 1.0], [3.2, 1.0], [4.7, 1.0], [-4.7, -1.0], [-3.2, -1.0], [-1.7, -1.0], [1.7, -1.0], [3.2, -1.0], [4.7, -1.0]]:      # under each nib its own blot
		var x: float = q[0]
		var c := v2(SHIP.x + x + 0.22 * float(q[1]) , SHIP.z + float(q[1]) * (wide(x / 7.0) + 0.075 - 0.34))
		var l := PackedVector2Array()
		var f := rng.randf_range(0.12, 0.22)
		for i in 22:
			var a := TAU * i / 22.0
			l.append(c + v2(cos(a), sin(a)) * f * (1.0 + 0.30 * sin(a * 3.0 + x) + 0.22 * sin(a * 7.0 + x * 3.0)))
		k.flat("lq.bk", l, 0.008, true)
		for i in 5:
			var a := rng.randf() * TAU
			k.flat("lq.bk", Cd.ring(8, rng.randf_range(0.012, 0.035), c + v2(cos(a), sin(a)) * f * rng.randf_range(1.6, 2.6)), 0.008, true)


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
			k.flat(GREY, Cd.rect2(x - 0.004, -4.70, x + 0.004, -0.70), 0.004, true)
		for i in 9:
			k.flat(GREY, Cd.rect2(x0, -0.70 - 0.5 * i - 0.004, x1, -0.70 - 0.5 * i + 0.004), 0.005, true)
		k.flat("pt.bk", Cd.rect2(x0 - 0.15, -zero - 0.012, x1 + 0.10, -zero + 0.012), 0.007, true)
		k.flat("pt.bk", Cd.rect2(x0 - 0.010, -4.85, x0 + 0.010, -0.55), 0.007, true)
		var step := (x1 - x0) / 17.0
		for i in 17:      # each reign its number, in beads
			for j in i + 1:
				k.flat("pt.bk", Cd.ring(9, 0.020, v2(x0 + step * (i + 0.5) + ((j % 5) - 2.0) * 0.062 + (0.0 if i >= 4 else (4 - i) * 0.031), -zero + 0.10 + 0.062 * (j / 5))), 0.007, true)
			if i > 0:
				k.flat("pt.bk", Cd.rect2(x0 + step * i - 0.006, -zero - 0.10, x0 + step * i + 0.006, -zero), 0.008, true)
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
		Flow.ribbon(k, "pt.bk", over, 0.036, 0.010)
		Flow.ribbon(k, "pt.cr", under, 0.036, 0.010)
		k.pop())
	# at the skirting nobody had told them to stop
	var x := 4.0 + 14.0 / 17.0 * 15.62 + 0.004
	Flow.ribbon(k, "pt.cr", PackedVector2Array([v2(x, -3.995), v2(x + 0.01, -3.80), v2(x + 0.05, -3.55), v2(x + 0.17, -3.34), v2(x + 0.36, -3.20), v2(x + 0.62, -3.10), v2(x + 0.92, -3.05), v2(x + 1.12, -3.02)]), 0.036, 0.005)
	k.lathe_at("lq.bk", v2(x + 1.36, -3.26), PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.0), v2(0.13, 0.03), v2(0.13, 0.20), v2(0.16, 0.23), v2(0.0, 0.23)]), 16)
	k.put(pot(k, true), Transform3D(Basis(Vector3.UP, 2.0), Vector3(x + 1.36, 0.23, -3.26)))
	k.push(Transform3D(Basis(Vector3.UP, -0.5), Vector3(x + 1.22, 0.012, -2.98)))
	k.tube("bamb", PackedVector3Array([Vector3(0.02, 0, 0), Vector3(0.30, 0.012, 0)]), 0.008, 6, true)
	k.tube("pt.cr", PackedVector3Array([Vector3(-0.045, 0, 0), Vector3(0.02, 0, 0)]), PackedFloat32Array([0.002, 0.012]), 7, true)
	k.pop()
	z.thing({"id": "viz.ledgers.line", "p": Vector3(11.0, 2.4, -3.9), "kind": "read", "reach": 4.0})
	z.thing({"id": "viz.ledgers.brush", "p": Vector3(x + 1.2, 0.2, -3.0), "kind": "look", "reach": 2.2})


# ------------------------------------------------------------------ twelve desks
static func _desk(k: Cd) -> String:
	if k.has_part("vz_desk"):
		return "vz_desk"
	var p := k.piece("vz_desk")
	p.bx("pt.wh", -0.64, 0.740, -0.32, 0.64, 0.775, 0.32, 0.006)
	for sx: float in [-1.0, 1.0]:
		p.bx("lq.bk", sx * 0.585 - 0.030, 0.0, -0.29, sx * 0.585 + 0.030, 0.740, -0.235, 0.0, "t")
		p.bx("lq.bk", sx * 0.585 - 0.030, 0.0, 0.235, sx * 0.585 + 0.030, 0.740, 0.29, 0.0, "t")
		p.bx("lq.bk", sx * 0.585 - 0.012, 0.16, -0.235, sx * 0.585 + 0.012, 0.19, 0.235, 0.0)
	p.bx("lq.bk", -0.573, 0.16, 0.12, 0.573, 0.19, 0.27, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.19, 0.10)))
	Craft._books(p, -0.54, 0.20, 0.0, 0.20, 0.36, rng, ["pp.wh", "le.bk", "pp.cm", "pp.wh", "le.cr", "le.bk"])
	p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.24), Vector3(0.06, 0.800, -0.05)))      # the sloping board, with the book on it (the clerk sits at -z)
	p.bx("lq.bk", -0.32, -0.02, -0.24, 0.32, 0.0, 0.24, 0.004)
	p.bx("lq.bk", -0.32, 0.0, -0.245, 0.32, 0.024, -0.228, 0.0)
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.002, 0.0)))
	Seals._book(p, 0.25, 0.36, 0.045)
	p.pop()
	p.pop()
	p.lathe_at("lq.bk", v2(0.06, -0.66), PackedVector2Array([v2(0.0, 0.0), v2(0.16, 0.0), v2(0.13, 0.03), v2(0.05, 0.06), v2(0.045, 0.40), v2(0.17, 0.44), v2(0.18, 0.465), v2(0.0, 0.47)]), 18)
	p.sol_box(-0.64, 0, -0.32, 0.64, 0.85, 0.32)
	p.sol_cyl(Vector3(0.06, 0, -0.66), 0.18, 0.5)
	return "vz_desk"


static func _desks(z: Node3D) -> void:
	var k: Cd = z.k
	for j in 12:
		var x: float = [6.3, 9.5, 12.7, 15.9][j % 4]
		var w: float = [-1.35, 2.1, 5.55][j / 4]
		var at := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0, w))      # (they all look west, at the ship)
		k.put(_desk(k), at)
		k.put(pot(k, false), at * Transform3D(Basis(Vector3.UP, j * 1.1), Vector3(0.30, 0.775, 0.24)))
		k.put(pot(k, true), at * Transform3D(Basis(Vector3.UP, j * 2.3), Vector3(0.44, 0.775, 0.22)))
		k.put(lamp(k), at * Transform3D(Basis.IDENTITY, Vector3(-0.52, 0.775, 0.20)))
		k.push(at)
		k.push(Transform3D(Basis(Vector3.UP, 0.14 * sin(j * 1.9)), Vector3(0.50, 0.779, -0.13)))
		var u := blot(j)
		k.piece_of("pi.blot", Vector3(-0.125, 0, -0.125), Vector3(0.125, 0, -0.125), Vector3(0.125, 0, 0.125), Vector3(-0.125, 0, 0.125), u)
		k.pop()
		_whose(k, j)
		k.pop()
		z.thing({"id": "viz.ledgers.desk.%d" % (j + 1), "p": Vector3(x, 1.0, w), "kind": "look", "reach": 1.9})
	for x: float in [7.9, 14.3]:
		for w: float in [-1.35, 2.1, 5.55]:
			z.omni(Vector3(x, 1.5, w), WARM, 0.42, 4.6, {"role": "eve", "by": 0.0, "gi": 0.9, "fog": 0.2})


## what each of the twelve keeps on the desk: nothing in this house is as different as they are
static func _whose(k: Cd, j: int) -> void:
	var y := 0.777
	match j:
		0:      # a cat that has a desk
			k.put(Street._cat(k, 1), Transform3D(Basis(Vector3.UP, 1.9), Vector3(0.07, 0.86, -0.03)))
		1:      # a fleet, folded out of demands
			for i in 5:
				_boat(k, Vector3(-0.30 + 0.115 * i, y, 0.255 - 0.015 * (i % 2)), 0.055, 0.3 * sin(i * 2.0))
		2:      # an apple with one bite out of it, for two years now: it is wax
			k.ball("pt.cr", Vector3(-0.36, y + 0.036, -0.18), 0.038, 16, 0.92)
			k.ball("pt.cm", Vector3(-0.333, y + 0.046, -0.203), 0.020, 10)
			k.tube("maho", PackedVector3Array([Vector3(-0.36, y + 0.06, -0.18), Vector3(-0.352, y + 0.092, -0.176)]), 0.002, 4)
		3:      # a flower made of paper, watered
			k.lathe_at("gz.wh", v2(-0.30, 0.22), PackedVector2Array([v2(0.0, y), v2(0.030, y), v2(0.040, y + 0.07), v2(0.034, y + 0.07), v2(0.0, y + 0.055)]), 12)
			k.tube("pt.bk", PackedVector3Array([Vector3(-0.30, y + 0.05, 0.22), Vector3(-0.292, y + 0.18, 0.216), Vector3(-0.31, y + 0.25, 0.20)]), 0.0025, 5)
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.6), Vector3(-0.31, y + 0.25, 0.20)))
			for i in 8:
				var a := TAU * i / 8.0
				k.piece_of("pp.wh", Vector3(cos(a) * 0.01, 0, sin(a) * 0.01), Vector3(cos(a + 0.42) * 0.045, 0.010, sin(a + 0.42) * 0.045), Vector3(cos(a) * 0.075, 0.004, sin(a) * 0.075), Vector3(cos(a - 0.42) * 0.045, 0.010, sin(a - 0.42) * 0.045), Rect2(0, 0, 0.1, 0.1))
			k.ball("pt.cr", Vector3(0, 0.008, 0), 0.013, 8)
			k.pop()
		4:      # so many books that nobody has seen who sits there
			for i in 17:
				k.push(Transform3D(Basis(Vector3.UP, 0.22 * sin(i * 2.7)), Vector3(-0.20 + 0.40 * (i % 2) + 0.02 * sin(i * 1.9), y + 0.052 * (i / 2), 0.20)))
				k.bx(["le.bk", "pp.wh", "le.wh", "pp.cm", "le.cr"][(i * 3) % 5], -0.17, 0.0, -0.11, 0.17, 0.049, 0.11, 0.004)
				k.pop()
		5:      # a looking-glass, to see who is behind
			k.push(Transform3D(Basis(Vector3.RIGHT, 0.22) * Basis(Vector3.UP, PI), Vector3(-0.22, y + 0.02, 0.26)))
			k.lathe_z("lq.bk", Vector3(0, 0.10, -0.012), 0.092, 0.012, 24)
			k.plate("mi", Cd.ring(24, 0.080, v2(0.0, 0.10)), 0.001)
			k.pop()
		6:      # tea, tea, tea and tea
			for i in 4:
				k.put(Parts.cup(k, "gz.wh", 0.085), Transform3D(Basis.IDENTITY, Vector3(-0.38 + 0.11 * (i % 2), y, -0.20 + 0.12 * (i / 2))))
		7:      # nineteen pens, all sharpened, in a row, points north
			for i in 19:
				k.tube("pt.wh", PackedVector3Array([Vector3(-0.42 + 0.018 * i, y + 0.004, -0.26), Vector3(-0.42 + 0.018 * i, y + 0.004, -0.08)]), 0.0035, 5, true)
		8:      # a cage with a drawing of a bird in it
			k.lathe_at("lq.bk", v2(-0.26, 0.20), PackedVector2Array([v2(0.0, y), v2(0.095, y), v2(0.095, y + 0.012), v2(0.0, y + 0.012)]), 20)
			for i in 14:
				var a := TAU * i / 14.0
				k.tube("iron", PackedVector3Array([Vector3(-0.26 + cos(a) * 0.088, y + 0.01, 0.20 + sin(a) * 0.088), Vector3(-0.26 + cos(a) * 0.088, y + 0.20, 0.20 + sin(a) * 0.088), Vector3(-0.26 + cos(a) * 0.05, y + 0.265, 0.20 + sin(a) * 0.05), Vector3(-0.26, y + 0.285, 0.20)]), 0.0018, 4)
			k.bx("pp.wh", -0.305, y + 0.05, 0.199, -0.215, y + 0.15, 0.201, 0.0)
			k.plate("pt.bk", PackedVector2Array([v2(-0.29, y + 0.09), v2(-0.262, y + 0.075), v2(-0.232, y + 0.092), v2(-0.224, y + 0.122), v2(-0.244, y + 0.112), v2(-0.262, y + 0.104)]), 0.2025)
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-0.52, 0, 0.398)))
			k.plate("pt.bk", PackedVector2Array([v2(-0.29, y + 0.09), v2(-0.262, y + 0.075), v2(-0.232, y + 0.092), v2(-0.224, y + 0.122), v2(-0.244, y + 0.112), v2(-0.262, y + 0.104)]), 0.1995)
			k.pop()
		9:      # dice; the accounts agree more often since
			for i in 3:
				k.put(Craft.die(k, 0.034, "cal"), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-0.34 + 0.07 * i, y, -0.17 + 0.05 * (i % 2))))
		10:     # a stone from home
			k.ball("cu.sl", Vector3(-0.34, y + 0.030, -0.15), 0.055, 14, 0.58)
		11:     # nothing at all: this one began on Manday
			pass


## a boat folded out of one sheet
static func _boat(k: Cd, at: Vector3, s: float, turn: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, s, s)), at))
	for e: float in [-1.0, 1.0]:
		k.sheet("pp.wh", [PackedVector3Array([Vector3(-0.55, 0, 0), Vector3(-1.0, 0.72, 0)]), PackedVector3Array([Vector3(0.0, 0, e * 0.24), Vector3(0.0, 0.42, e * 0.36)]), PackedVector3Array([Vector3(0.55, 0, 0), Vector3(1.0, 0.72, 0)])], false, e, true)
	k.sheet("pp.wh", [PackedVector3Array([Vector3(-0.40, 0.15, 0), Vector3(0.0, 1.0, 0)]), PackedVector3Array([Vector3(0.40, 0.15, 0), Vector3(0.0, 1.0, 0)])], false, 1.0, true)
	k.pop()


# ------------------------------------------------------------------ the clerks' house
static func _clerks(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "cu.sl"}
	var beds := [12.75, 16.45, 20.15, 23.85, 27.55, 31.25]
	var east: Array = []
	var west: Array = []
	for i in 6:      # (the east wall's x runs south from its middle, the west wall's north)
		east.append(pane.merged({"x": float(beds[i]) - 22.7, "y": 2.35, "w": 0.95, "h": 1.15, "lamp": [DAY, 2.3, 10.0, 0.5]}))
		if i > 2:
			west.append(pane.merged({"x": 22.7 - float(beds[i]), "y": 2.35, "w": 0.95, "h": 1.15, "lamp": [DAY, 2.3, 10.0, 0.5]}))
	var r := Rooms.dress(z, "vizier.clerks", {"floor": {"key": "wood"}, "bands": [[0.0, 0.10, "pt.bk"], [0.10, 1.15, "pt.gy"], [1.15, 1.19, "pt.bk", 0.012], [1.19, 99.0, "pt.wh"]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": "pt.bk", "bracket": "pt.bk", "gold": "pt.bk", "gap": 1.85, "board": "pt.wh", "h": 0.30, "w": 0.20}},
		{"win": {1: east, 3: west, 2: [pane.merged({"x": 2.6, "y": 1.35, "w": 1.1, "h": 1.7, "lamp": [DAY, 2.5, 11.0, 0.5]}), pane.merged({"x": -2.6, "y": 1.35, "w": 1.1, "h": 1.7, "lamp": [DAY, 2.5, 11.0, 0.5]})]}})
	for j in 12:
		var e := j < 6
		var w: float = beds[j % 6]
		Sets.on(z, r, 1 if e else 3, func(_L: float) -> void:
			k.push(Transform3D(Basis.IDENTITY, Vector3(w - 22.7 if e else 22.7 - w, 0, 0)))
			_place(k, j)
			if not e and j - 6 < 3:
				inkwin(k, 0.0, 2.32, 0.58)
			k.pop())
		z.thing({"id": "viz.clerks.bed.%d" % (j + 1), "p": Vector3(17.4 if e else 10.0, 1.3, w), "kind": "look", "reach": 2.4})
	_long_table(z, k)
	# the stove at the end, the basin, and what is drying
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(13.7, 0, 34.98)))
	k.bx("pt.wh", -0.60, 0.0, 0.0, 0.60, 2.15, 0.62, 0.012, "n")
	for y: float in [0.45, 1.05, 1.62, 2.08]:
		k.bx("pt.bk", -0.615, y - 0.014, 0.0, 0.615, y + 0.014, 0.634, 0.0, "n")
	k.bx("iron", -0.20, 0.52, 0.60, 0.20, 0.92, 0.632, 0.006)
	k.quad("g.ember", Vector3(-0.15, 0.56, 0.634), Vector3(0.15, 0.56, 0.634), Vector3(0.15, 0.64, 0.634), Vector3(-0.15, 0.64, 0.634), Vector3(0, 0, 1))
	k.bx("pt.wh", -0.60, 0.0, 0.62, 0.60, 0.42, 1.10, 0.012, "n")      # (one can sit against it)
	k.sol_box(-0.6, 0, 0.0, 0.6, 2.15, 0.62)
	k.sol_box(-0.6, 0, 0.62, 0.6, 0.42, 1.10)
	k.tube("iron", PackedVector3Array([Vector3(0, 2.15, 0.3), Vector3(0, 4.0, 0.3)]), 0.075, 12)
	k.lathe_at("iron", v2(0.36, 0.86), PackedVector2Array([v2(0.0, 0.42), v2(0.12, 0.42), v2(0.14, 0.50), v2(0.10, 0.60), v2(0.03, 0.62), v2(0.02, 0.66), v2(0.0, 0.66)]), 16)
	k.pop()
	z.omni(Vector3(13.7, 0.7, 34.0), Color(1.0, 0.42, 0.16), 0.7, 3.4, {"gi": 0.8, "fog": 0.3, "flick": 1.0})
	k.lathe_at("cu.sl", v2(9.55, 33.9), PackedVector2Array([v2(0.0, 0.0), v2(0.24, 0.0), v2(0.16, 0.10), v2(0.14, 0.60), v2(0.40, 0.76), v2(0.42, 0.86), v2(0.36, 0.86), v2(0.30, 0.76), v2(0.0, 0.70)]), 28)
	k.flat("lq.#3a3d42", Cd.ring(24, 0.345, v2(9.55, 33.9)), 0.83, true)
	k.sol_cyl(Vector3(9.55, 0, 33.9), 0.42, 0.86)
	for q: Array in [[9.0, 32.95], [9.0, 33.2]]:
		k.tube("iron", PackedVector3Array([Vector3(8.42, 1.6, q[1]), Vector3(8.9, 1.6, q[1])]), 0.010, 6, true)
	k.tube("rope", PackedVector3Array([Vector3(10.6, 2.72, 33.3), Vector3(12.0, 2.62, 33.3), Vector3(13.4, 2.60, 33.3), Vector3(15.0, 2.62, 33.3), Vector3(16.8, 2.72, 33.3)]), 0.006, 5)
	for i in 6:
		k.put(Craft.robe(k, "mu.wh", "pt.bk", 0.95), Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.4)), Vector3(11.0 + 1.03 * i + (0.35 if i > 2 else 0.0), 2.64, 33.3)))      # (the cuffs never come clean)
	for x: float in [10.6, 16.8]:
		k.tube("lq.bk", PackedVector3Array([Vector3(x, 0.0, 33.3), Vector3(x, 2.80, 33.3)]), 0.024, 8, true)
		k.lathe_at("lq.bk", v2(x, 33.3), PackedVector2Array([v2(0.0, 0.0), v2(0.17, 0.0), v2(0.16, 0.03), v2(0.0, 0.05)]), 14)
		k.sol_cyl(Vector3(x, 0, 33.3), 0.06, 2.4)
	z.probe(Vector3(13.7, 2.0, 16.5), Vector3(10.8, 4.2, 12.4), {"interior": true, "box": true, "off": Vector3(0.0, -0.2, -1.6)})
	z.probe(Vector3(13.7, 2.0, 28.9), Vector3(10.8, 4.2, 12.4), {"interior": true, "box": true, "off": Vector3(-2.0, -0.2, 0.0)})
	z.thing({"id": "viz.clerks.cards", "p": Vector3(13.7, 1.1, 22.7), "kind": "look", "reach": 2.6})
	z.thing({"id": "viz.clerks.dice", "p": Vector3(13.6, 0.85, 19.5), "kind": "take", "reach": 2.2})
	z.thing({"id": "viz.clerks.basin", "p": Vector3(9.55, 0.9, 33.9), "kind": "look", "reach": 2.2})
	z.thing({"id": "viz.clerks.shirts", "p": Vector3(13.7, 2.0, 33.3), "kind": "look", "reach": 3.0})
	z.thing({"id": "viz.clerks.stove", "p": Vector3(13.7, 0.5, 33.7), "kind": "sit", "reach": 2.0})


## one clerk's place, its bed's head against the wall: the blot everybody in this house is known by lies on it and hangs over it
static func _place(k: Cd, j: int) -> void:
	if not k.has_part("vz_cot"):
		var p := k.piece("vz_cot")
		for s: float in [-1.0, 1.0]:
			p.bx("wd.wh", s * 0.485 - 0.025, 0.0, 0.04, s * 0.485 + 0.025, 0.86, 0.09, 0.004)
			p.bx("wd.wh", s * 0.485 - 0.025, 0.0, 2.03, s * 0.485 + 0.025, 0.52, 2.08, 0.004)
			p.bx("wd.wh", s * 0.485 - 0.016, 0.24, 0.09, s * 0.485 + 0.016, 0.34, 2.03, 0.0)
		p.bx("wd.wh", -0.47, 0.42, 0.05, 0.47, 0.82, 0.075, 0.004)
		p.bx("wd.wh", -0.47, 0.30, 2.045, 0.47, 0.48, 2.07, 0.004)
		p.bx("mu.wh", -0.465, 0.30, 0.09, 0.465, 0.44, 2.02, 0.02)
		p.bx("mu.wh", -0.495, 0.34, 0.66, 0.495, 0.475, 2.035, 0.025)
		p.bx("wo.gy", -0.50, 0.33, 1.72, 0.50, 0.50, 2.02, 0.03)
		p.put_flat(Parts.cushion(k, "mu.wh", 0.56, 0.34, 0.12, "mu.wh"), Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 0.44, 0.32)), k)
		p.sol_box(-0.51, 0, 0.0, 0.51, 0.48, 2.08)
		# and the chest at its foot, the shelf and the hook by its head
		p.bx("wd.wh", -0.42, 0.0, 2.16, 0.42, 0.40, 2.56, 0.008)
		p.bx("pt.bk", -0.43, 0.30, 2.155, 0.43, 0.315, 2.565, 0.0)
		p.bx("iron", -0.05, 0.25, 2.56, 0.05, 0.34, 2.575, 0.0)
		p.sol_box(-0.42, 0, 2.16, 0.42, 0.40, 2.56)
		p.bx("lq.bk", 0.62, 1.02, 0.0, 1.10, 1.045, 0.20, 0.003, "n")
		for x: float in [0.70, 1.02]:
			p.bx("lq.bk", x - 0.01, 0.90, 0.0, x + 0.01, 1.02, 0.14, 0.0, "n")
		p.bx("lq.bk", -1.22, 1.86, 0.0, -0.66, 1.92, 0.022, 0.003, "n")
		p.tube("iron", PackedVector3Array([Vector3(-0.94, 1.89, 0.02), Vector3(-0.94, 1.87, 0.12), Vector3(-0.94, 1.91, 0.15)]), 0.008, 6, true)
	k.put("vz_cot", Transform3D.IDENTITY)
	var u := blot(j)
	k.piece_of("pi.blot", Vector3(-0.465, 0.479, 1.66), Vector3(0.465, 0.479, 1.66), Vector3(0.465, 0.479, 0.73), Vector3(-0.465, 0.479, 0.73), u)
	k.bx("lq.bk", -0.34, 1.36, 0.0, 0.34, 2.04, 0.026, 0.005, "n")
	k.piece_of("pi.blot", Vector3(-0.31, 1.39, 0.028), Vector3(0.31, 1.39, 0.028), Vector3(0.31, 2.01, 0.028), Vector3(-0.31, 2.01, 0.028), u)
	if j != 6:      # (one of them is at work)
		k.put(Craft.robe(k, "wo.bk", "mu.wh", 1.42), Transform3D(Basis.IDENTITY, Vector3(-0.94, 1.90, 0.17)))
	k.put(lamp(k), Transform3D.IDENTITY.scaled(Vector3(0.8, 0.8, 0.8)).translated(Vector3(1.0, 1.045, 0.10)))
	# slippers, side by side or as they fell
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, (0.0 if j % 3 else s * 0.7 + 0.4)), Vector3(0.74 + s * 0.065, 0.004, 1.10 + (0.0 if j % 3 else s * 0.09))))
		k.ball("wo.gy", Vector3(0, 0.022, 0.075), 0.048, 10, 0.62)
		k.bx("wo.gy", -0.040, 0.0, -0.11, 0.040, 0.016, 0.09, 0.005)
		k.pop()
	match j % 6:
		0:
			_boat(k, Vector3(0.74, 1.045, 0.10), 0.07, 0.4)
		1:
			for i in 3:
				k.bx(["le.cr", "pp.wh", "le.bk"][i], 0.64 + 0.045 * i, 1.045, 0.02, 0.68 + 0.045 * i, 1.25 - 0.02 * i, 0.17, 0.002)
		2:
			k.put(Parts.cup(k, "gz.wh", 0.09), Transform3D(Basis.IDENTITY, Vector3(0.74, 1.045, 0.10)))
		3:
			k.put(Craft.die(k, 0.05, "cal"), Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.74, 1.045, 0.10)))
		4:
			k.lathe_at("gz.wh", v2(0.74, 0.10), PackedVector2Array([v2(0.0, 1.045), v2(0.035, 1.045), v2(0.05, 1.10), v2(0.02, 1.16), v2(0.025, 1.18), v2(0.015, 1.18), v2(0.0, 1.12)]), 14)


static func _long_table(z: Node3D, k: Cd) -> void:
	var c := v2(13.7, 22.7)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.bx("wd.wh", -0.46, 0.715, -4.2, 0.46, 0.76, 4.2, 0.008)
	for i in 4:
		var w := -3.7 + 7.4 * i / 3.0
		for s: float in [-1.0, 1.0]:
			k.tube("lq.bk", PackedVector3Array([Vector3(s * 0.10, 0.715, w), Vector3(s * 0.40, 0.0, w)]), 0.028, 7, true)
	for s: float in [-1.0, 1.0]:
		k.bx("wd.wh", s * 0.86 - 0.14, 0.41, -4.0, s * 0.86 + 0.14, 0.45, 4.0, 0.006)
		for i in 4:
			var w := -3.6 + 7.2 * i / 3.0
			k.bx("lq.bk", s * 0.86 - 0.11, 0.0, w - 0.03, s * 0.86 + 0.11, 0.41, w + 0.03, 0.0)
		k.sol_box(s * 0.86 - 0.14, 0, -4.0, s * 0.86 + 0.14, 0.45, 4.0)
	k.sol_box(-0.46, 0, -4.2, 0.46, 0.76, 4.2)
	var y := 0.76
	for w: float in [-2.6, 2.6]:
		k.put(lamp(k), Transform3D(Basis.IDENTITY, Vector3(0.0, y, w)))
	k.put(drum(k, 0.42, 2.05), Transform3D(Basis.IDENTITY, Vector3(0, 1.95, 0)))
	# a house of cards, seven storeys, out of money the Treasury no longer takes. Nobody breathes when they pass it
	var h := 0.092
	for f in 7:
		var n := 7 - f
		for i in n:
			var x := (i - (n - 1) * 0.5) * 0.074
			for s: float in [-1.0, 1.0]:
				var a := Vector3(-0.028, y + (h + 0.002) * f, x + s * 0.034)
				var b := Vector3(0.028, y + (h + 0.002) * f, x + s * 0.034)
				var up := Vector3(0, h, -s * 0.032)
				k.piece_of("pi.note", a, b, b + up, a + up, Rect2(0, 0, 1, 1))
				k.piece_of("pi.note", b, a, a + up, b + up, Rect2(0, 0, 1, 1))
			if i < n - 1:
				k.bx("pp.wh", -0.028, y + (h + 0.002) * (f + 1) - 0.002, x - 0.006, 0.028, y + (h + 0.002) * (f + 1), x + 0.080, 0.0)
	for q: Array in [[-0.2, -3.15, 0.3], [0.05, -3.28, 1.0], [0.12, -3.05, 0.2]]:
		k.put(Craft.die(k, 0.036, "cal"), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], y, q[1])))
	for i in 9:
		k.put(Parts.cup(k, "gz.wh", 0.085), Transform3D(Basis.IDENTITY, Vector3((0.30 if i % 2 else -0.30) + 0.04 * sin(i * 3.0), y, -3.7 + 0.86 * i)))
	k.put(Parts.dish(k, "bread", 0.19, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(0.05, y, 1.7)))
	k.put(Parts.dish(k, "fruit", 0.17, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-0.05, y, -1.75)))
	k.put(Parts.ewer(k, 0.34, "gz.wh"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.12, y, 2.15)))
	for i in 6:      # letters home, begun
		k.push(Transform3D(Basis(Vector3.UP, 0.35 * sin(i * 2.1)), Vector3((-0.24 if i % 2 else 0.24), y + 0.0015, 2.9 + 0.20 * i)))
		k.flat("pp.wh", Cd.rect2(-0.075, -0.105, 0.075, 0.105), 0.0, true)
		for l in 2 + i % 3:
			k.flat("pt.bk", Cd.rect2(-0.055, -0.08 + 0.022 * l, 0.055 - 0.02 * (l % 2), -0.076 + 0.022 * l), 0.0012, true)
		k.pop()
	k.pop()
	for w: float in [-2.6, 2.6]:
		z.omni(Vector3(c.x, 1.35, c.y + w), WARM, 0.75, 6.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.3, "flick": 0.4})
	z.area(Vector3(c.x, 1.80, c.y), Vector3.DOWN, 0.75, 0.75, WARM, 5.0, 7.0, {"role": "eve", "by": 0.12, "gi": 1.2, "fog": 0.5})
	z.omni(Vector3(c.x, 2.6, c.y), WARM, 0.6, 8.0, {"role": "eve", "by": 0.0, "gi": 0.8, "fog": 0.2})
