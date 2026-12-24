extends RefCounted
## THE TREASURY AND THE CHANCELLERY OF SEALS, from without (2026-12-24). The Treasury tells the whole street how it stands: its front is a counting frame, seven bays
## of rods with ten beads to a rod, white for what is held and red for what is owed. It was meant as a boast. The Chancellery has been stamped: eight seals of red
## wax, wider than anyone's arms can reach, on its front with their ribbons hanging from them, and on its roof stands what stamped them. Axes: the citadel's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Shell := preload("res://citadel/cd_shell.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const G := -1.2
const HUE := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
const HOUSE := {"lean": 0.04, "foot": [["poly", 1.3, 0.09]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 0.8, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
const STRONG := {"lean": 0.07, "foot": [["cu.bk", 0.5, 0.10]], "body": "poly", "frieze": {}, "cap": "cu.bk", "crest": ""}
const FRONT := 59.2                      # the Treasury's front
const BAY := 5.9
const BAYS := [77.1, 83.0, 88.9, 94.8, 100.7, 106.6, 112.5]
const ROW := 0.6
const SEALS := [104.0, 107.6, 111.0, 114.6, 118.4, 122.2, 126.0, 129.8]
const HIGH := 8.9                        # the Chancellery's front


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	_treasury(z)
	_counting_frame(z)
	_chancellery(z)
	_seals(z)
	_stamp(z)


# ------------------------------------------------------------------ the Treasury
static func _treasury(z: Node3D) -> void:
	var k: Cd = z.k
	var no := {"behind": false, "gold": "", "solid": true}
	# the counting hall, with a lantern on it under a gilt roof
	Shell.block(z, Cd.rect2(72.7, 32.9, 93.3, 58.85), G, 8.4, HOUSE, {3: Shell.row(5, 4.4, 5.0, 1.2, 1.9, {"brow": "go"}), 0: Shell.row(4, 4.4, 0.7, 1.1, 1.2, {"brow": ""}), 1: [Shell.window(4.4, 1.1, 1.1, 1.2, {"brow": ""}), Shell.window(8.6, 1.1, 1.1, 1.2, {"brow": ""})]},
		no.merged({"skip": [2], "from": {0: 4.6, 1: 4.3}, "hole": Cd.rect2(77.4, 41.8, 88.6, 49.2)}, true))
	Shell.block(z, Cd.rect2(77.0, 41.4, 89.0, 49.6), 7.8, 10.2, {"lean": 0.03, "foot": [], "body": "pt.ma", "frieze": {}, "cap": "cu.bk", "crest": ""},
		{0: Shell.row(5, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 2: Shell.row(5, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 1: Shell.row(3, 2.1, 0.7, 1.1, 1.2, {"brow": ""}), 3: Shell.row(3, 2.1, 0.7, 1.1, 1.2, {"brow": ""})}, {"behind": false, "bare": true, "gold": "", "solid": true})
	Shell.hipped(k, "rf.go", Vector3(83.0, 10.32, 45.5), 7.2, 5.3, 2.9, {"under": "lq.cr", "fin": 1.6})
	Roofs.life(z, Rect2(73.6, 33.9, 18.8, 24.0), 7.8, 1, {"keep": [Rect2(75.6, 40.0, 14.8, 11.0)], "fill": 0.55, "kinds": ["dry", "line", "pots", "birds", "flags", "shade"]})
	# the Treasurer, who sleeps there
	Shell.block(z, Cd.rect2(72.7, 18.8, 93.3, 33.0), G, 5.2, HOUSE, {3: Shell.row(3, 3.8, 2.3, 1.1, 1.7, {"brow": "cr"}), 0: Shell.row(4, 4.4, 2.3, 1.1, 1.7, {"brow": "sf"}), 1: Shell.row(3, 3.8, 2.3, 1.1, 1.7, {"brow": "cr"})}, no.merged({"skip": [2], "gold": "gilt"}, true))
	Roofs.life(z, Rect2(73.6, 19.8, 18.8, 12.4), 4.6, 2, {"kinds": ["shade", "pots", "bed", "dry", "line", "pots"], "fill": 0.7})
	# the mint: two chimneys, and somebody always at the furnace
	Shell.block(z, Cd.rect2(93.2, 46.4, 117.2, 58.85), G, 6.4, HOUSE, {1: Shell.row(2, 4.6, 2.6, 1.1, 1.7, {"brow": "or"}), 0: Shell.row(2, 4.6, 2.6, 1.1, 1.7, {"brow": "or"}).map(func(q: Dictionary) -> Dictionary:
		q["x"] = float(q["x"]) - 5.6
		return q)}, no.merged({"skip": [2, 3]}, true))
	for x: float in [107.4, 111.8]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 5.7, 49.6)))
		k.lathe("brkr", PackedVector2Array([v2(0.98, 0.0), v2(0.92, 0.9), v2(0.72, 0.95), v2(0.56, 6.3), v2(0.74, 6.5), v2(0.74, 6.8), v2(0.62, 6.9), v2(0.44, 6.9), v2(0.44, 6.2)]), 8)
		for y: float in [2.4, 4.4]:
			k.lathe("gz.go", PackedVector2Array([v2(0.72, y - 0.12), v2(0.72, y + 0.12)]), 8)
		k.pop()
		Garden.steam(z, Vector3(x, 12.7, 49.6), 0.4, {"n": 26, "size": 3.4, "up": 1.5, "a": 0.17, "life": 7.0, "col": Color(0.60, 0.58, 0.58), "far": 400.0})
	Roofs.life(z, Rect2(94.2, 51.8, 22.0, 6.4), 5.8, 3, {"kinds": ["cist", "chim", "dry", "catch", "line"], "fill": 0.75})
	# the strongroom has no window. A beast of stone sleeps on its lid
	Shell.block(z, Cd.rect2(93.2, 32.8, 105.2, 46.5), G, 4.9, STRONG, {}, no.merged({"skip": [2, 3]}, true))
	k.bx("cu.gy", 96.2, 4.2, 36.4, 102.6, 4.62, 42.8, 0.06, "b")
	k.put(Parts.glyptodont(k, 4.4, "cu.gy", "cu.gy", "cu.sl"), Transform3D(Basis(Vector3.UP, 0.55), Vector3(99.4, 4.62, 39.6)))


static func _bead(k: Cd, key: String) -> String:
	var nm := "bead_" + key.replace(".", "_")
	if not k.has_part(nm):
		var p := k.piece(nm, 260.0)
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
		p.lathe(key, PackedVector2Array([v2(0.045, -0.200), v2(0.130, -0.176), v2(0.196, -0.085), v2(0.212, 0.0), v2(0.196, 0.085), v2(0.130, 0.176), v2(0.045, 0.200)]), 18)
		p.pop()
	return nm


## THE FRONT: a counting frame forty-four metres long. The clerks move the beads on accounts day with a hook on a pole; they have never had to move one back
static func _counting_frame(z: Node3D) -> void:
	var k: Cd = z.k
	var rng := RandomNumberGenerator.new()
	rng.seed = 59
	var x0 := -22.35
	var x1 := 22.25
	var H := 9.6
	var D := -12.0                           # the door's bay
	k.push(Transform3D(Basis.IDENTITY, Vector3(95.0, G, FRONT)))
	k.skin("cu.sl", x0, D - 2.45, 0.0, 7.3, [], -0.35)
	k.skin("cu.sl", D - 2.45, D + 2.45, 4.4, 7.3, [], -0.35)
	k.skin("cu.sl", D + 2.45, x1, 0.0, 7.3, [], -0.35)
	k.bx("poly", x0 - 0.06, -0.3, -0.36, D - 2.44, 1.3, 0.24, 0.04, "b")
	k.bx("poly", D + 2.44, -0.3, -0.36, x1 + 0.06, 1.3, 0.24, 0.04, "b")
	k.bx("pt.wh", x0, 1.2, -0.36, x0 + 1.02, 7.3, 0.12, 0.0, "b")
	k.bx("pt.wh", x1 - 1.32, 1.2, -0.36, x1, 7.3, 0.12, 0.0, "b")
	for j in 8:      # eight piers, and on each the sign of one of the eight dues
		var x: float = BAYS[0] - 95.0 + BAY * (j - 0.5)
		k.bx("pt.wh", x - 0.475, 1.2, -0.36, x + 0.475, 8.45, 0.12, 0.02, "b")
		k.bx("pt.ma", x - 0.62, 7.25, -0.1, x + 0.62, 8.47, 0.15, 0.02)
		k.lathe_z("gilt", Vector3(x, 7.86, 0.14), 0.56, 0.03, 36)
		k.lathe_z("gz.nv" if j == 7 else "gz.wh", Vector3(x, 7.86, 0.155), 0.51, 0.03, 36)
		k.put(Craft.sign_of(k, j, "gz." + HUE[j], 0.44, 0.04), Transform3D(Basis.IDENTITY, Vector3(x, 7.86, 0.184)))
	k.bx("maho", x0 + 0.02, 7.10, -0.34, x1 - 0.02, 7.32, 0.05, 0.01)
	k.bx("pt.wh", x0, 7.30, -0.70, x1, 8.45, 0.03, 0.0, "b")
	k.push(Transform3D(Basis.IDENTITY, Vector3(x0, 0, 0.0)))
	Shell._frieze(k, HOUSE["frieze"], x1 - x0, H - 1.16, H, 0.0, 0.0)
	k.pop()
	for s: float in [x0, x1]:
		k.quad("pt.wh", Vector3(s, 5.0, -0.72), Vector3(s, 5.0, 0.05), Vector3(s, H, 0.05), Vector3(s, H, -0.72), Vector3(signf(s), 0, 0))
	k.quad("pt.wh", Vector3(-1.8, 6.6, -0.72), Vector3(x1, 6.6, -0.72), Vector3(x1, H, -0.72), Vector3(-1.8, H, -0.72), Vector3.FORWARD)
	k.quad("pt.wh", Vector3(x0, 8.4, -0.72), Vector3(-1.8, 8.4, -0.72), Vector3(-1.8, H, -0.72), Vector3(x0, H, -0.72), Vector3.FORWARD)
	k.bx("cu.bk", x0 - 0.2, H - 0.01, -0.92, x1 + 0.2, H + 0.14, 0.26, 0.02)
	k.crest("pt.wh", PackedVector2Array([v2(x0 + 0.2, -0.3), v2(x1 - 0.2, -0.3)]), H + 0.14, 0.86, 0.66, {"kind": "step", "t": 0.34})
	# the rods and their beads
	for b in 7:
		var c: float = BAYS[b] - 95.0
		var L := BAY * 0.5 - 0.475
		var owed := lerpf(0.10, 0.93, b / 6.0)
		for r in 9:
			if b == 1 and r < 6:
				continue
			var y := 1.78 + ROW * r
			k.tube("bron", PackedVector3Array([Vector3(c - L - 0.05, y, -0.10), Vector3(c + L + 0.05, y, -0.10)]), 0.034, 7)
			var red := clampi(roundi(owed * 10.0 + rng.randf_range(-1.6, 1.6)), 0, 10)
			if b == 6:
				red = 9 if r == 8 else 10      # (one white bead is left in the last bay: the Sultan's good intentions)
			for i in 10:
				var is_red := i >= 10 - red
				var x := c - L + 0.22 + 0.425 * i if not is_red else c + L - 0.22 - 0.425 * (9 - i)
				k.put(_bead(k, "gz.cr" if is_red else "gz.wh"), Transform3D(Basis(Vector3.RIGHT, rng.randf() * TAU), Vector3(x, y, -0.10)))
	# the door, in a house of its own
	var door := {"s": D, "w": 2.4, "h": 3.6, "head": "trap", "n": 2, "orders": [[0.10, -0.05, "gilt"], [0.30, 0.06, "lq.cr"], [0.06, 0.05, "gilt"]], "rev": "pt.bk", "deep": 0.44, "sill": "cu.bk"}
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.36)))
	k.skin("poly", D - 2.46, D + 2.46, -0.2, 1.3, [Cd.hole(door)])
	k.skin("pt.wh", D - 2.46, D + 2.46, 1.3, 4.6, [Cd.hole(door)])
	k.opening(door)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.quad("pt.wh", Vector3(D + s * 2.46, -0.2, -0.35), Vector3(D + s * 2.46, -0.2, 0.36), Vector3(D + s * 2.46, 4.6, 0.36), Vector3(D + s * 2.46, 4.6, -0.35), Vector3(s, 0, 0))
	k.bx("cu.bk", D - 2.62, 4.59, -0.35, D + 2.62, 4.75, 0.56, 0.02)
	k.put(Shell.brow(k, 3.4, "cr"), Transform3D(Basis.IDENTITY, Vector3(D, 4.10, 0.40)))
	for s: float in [-1.75, 1.75]:
		k.put(Parts.glass_lamp(k, 0.5, 1.15, "ln.or"), Transform3D(Basis.IDENTITY, Vector3(D + s * 1.25, 4.60, 0.80)))
		k.tube("bron", PackedVector3Array([Vector3(D + s * 1.25, 4.62, 0.40), Vector3(D + s * 1.25, 4.62, 0.82)]), 0.02, 6, true)
	# the hook that moves them
	k.tube("maho", PackedVector3Array([Vector3(-9.3, 0.02, 1.0), Vector3(-9.05, 5.4, 0.20)]), 0.026, 7, true)
	k.tube("bron", PackedVector3Array([Vector3(-9.05, 5.4, 0.20), Vector3(-9.04, 5.62, 0.18), Vector3(-8.94, 5.70, 0.16), Vector3(-8.86, 5.60, 0.16)]), 0.017, 6, true)
	k.sol_box(x0, 0.0, -0.35, D - 1.2, H, 0.24)
	k.sol_box(D + 1.2, 0.0, -0.35, x1, H, 0.24)
	k.sol_box(D - 1.2, 3.6, -0.35, D + 1.2, H, 0.36)
	k.pop()
	for s: float in [-1.0, 1.0]:
		z.omni(Vector3(83.0 + s * 2.2, 2.4, 60.6), WARM, 1.4, 8.0, EVE)
	for x: float in [77.1, 91.8, 103.6, 112.5]:
		z.omni(Vector3(x, 0.6, 61.4), Color(1.0, 0.86, 0.66), 1.2, 7.0, EVE)
	z.thing({"id": "mint.front", "p": Vector3(90.5, 2.2, 59.8), "kind": "read", "reach": 5.0})


# ------------------------------------------------------------------ the Chancellery
static func _chancellery(z: Node3D) -> void:
	var k: Cd = z.k
	var y0 := -0.5
	var st: Dictionary = HOUSE.duplicate(true)
	st["foot"] = [["poly", 1.0, 0.09]]
	Shell.block(z, Cd.rect2(100.8, 102.8, 120.7, 127.8), y0, HIGH, st, {3: Shell.row(4, 5.0, 2.6, 1.5, 3.2, {"brow": "cr"}), 2: Shell.row(3, 4.6, 7.0 - 0.9, 1.0, 1.4, {"brow": "wh"})},
		{"skip": [1], "from": {2: 5.3}, "gold": "gilt", "solid": true, "doors": {"seals.hall": {"head": "trap", "n": 2, "rev": "pt.bk", "orders": [[0.10, -0.05, "gilt"], [0.26, 0.06, "lq.cr"], [0.06, 0.05, "gilt"]]}}})
	Shell.block(z, Cd.rect2(120.5, 102.8, 133.2, 140.85), y0, HIGH, st, {1: Shell.row(6, 5.6, 2.8, 1.5, 2.9, {"brow": "bl"}), 2: Shell.row(2, 4.4, 5.4, 1.2, 1.7, {"brow": "bl"})}, {"skip": [3], "behind": false, "gold": "gilt", "solid": true})
	var st2: Dictionary = st.duplicate()
	st2["foot"] = []
	Shell.wall(z, v2(120.7, 127.6), v2(120.7, 140.6), v2(100.0, 134.0), 4.8, HIGH, st2, Shell.row(2, 5.0, 1.4, 1.1, 1.5, {"brow": "bl"}), {"ends": [false, false], "t": 0.5})
	Shell.block(z, Cd.rect2(100.8, 127.6, 120.7, 140.85), y0, 5.9, st, {3: Shell.row(2, 4.8, 2.4, 1.2, 1.7, {"brow": "or"}), 2: Shell.row(4, 4.6, 3.65, 0.9, 0.95, {"brow": ""})}, {"skip": [0, 1], "behind": false, "gold": "", "solid": true})
	Roofs.life(z, Rect2(101.6, 128.6, 18.2, 11.4), 5.3, 11, {"keep": [Rect2(115.4, 129.6, 3.4, 3.4)], "fill": 0.72, "kinds": ["line", "dry", "bed", "pots", "cist", "shade", "dry"]})
	Roofs.life(z, Rect2(121.6, 104.0, 10.6, 36.0), HIGH - 0.6, 12, {"fill": 0.5})
	# the wax boiled over once; nobody has had the heart to scrape it off
	k.push(Transform3D(Basis.IDENTITY, Vector3(117.0, 5.2, 131.2)))
	k.lathe("pt.wh", PackedVector2Array([v2(0.95, 0.0), v2(0.78, 4.2), v2(0.92, 4.35), v2(0.92, 4.62), v2(0.50, 4.62), v2(0.50, 4.0)]), 28)
	var rows: Array = []
	var n := 56
	for r in 7:
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * i / n
			var run := 0.35 + 1.25 * pow(maxf(0.0, sin(a * 3.0 + 0.6)), 4.0) + 1.9 * pow(maxf(0.0, sin(a * 5.0 + 2.0)), 9.0) + 0.7 * pow(maxf(0.0, sin(a * 8.0)), 7.0)
			var t := r / 6.0
			var y := 4.70 - (run + 0.1) * maxf(0.0, (r - 1) / 5.0) if r > 0 else 4.70
			var rad: float = 0.52 if r == 0 else (0.99 if y > 4.25 else lerpf(0.95, 0.78, clampf(y / 4.2, 0.0, 1.0)) + 0.06 * (1.0 - 0.9 * float(r == 6)) * (1.0 - 0.3 * t))
			row.append(Vector3(cos(a) * rad, y, sin(a) * rad))
		rows.append(row)
	k.sheet("lq.cr", rows, true, 1.0, true)
	k.pop()
	Garden.steam(z, Vector3(117.0, 10.0, 131.2), 0.35, {"n": 20, "size": 2.4, "up": 1.0, "a": 0.12, "life": 6.0, "col": Color(0.86, 0.80, 0.78), "far": 300.0})


## the wax itself: it ran a little before it set. In its middle the sign, pressed
static func _wax(k: Cd, j: int) -> String:
	var nm := "wax_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 400.0)
	var rows: Array = []
	var n := 72
	for q: Array in [[1.0, 0.0], [1.0, 0.07], [0.975, 0.15], [0.915, 0.205], [0.84, 0.20], [0.775, 0.15], [0.745, 0.085], [0.735, 0.08]]:
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * i / n
			var wob := 0.050 * sin(a * 3.0 + j) + 0.034 * sin(a * 5.0 + 2.0 * j) + 0.020 * sin(a * 9.0 + 3.0 * j)
			var drip := 0.0
			for d in 3:
				var at := -PI * 0.5 + (d - 1) * 0.42 + 0.11 * sin(j * 2.0 + d)
				drip += (0.10 + 0.11 * absf(sin(j * 1.7 + d * 2.3))) * exp(-pow((wrapf(a - at, -PI, PI)) / 0.10, 2.0))
			var r: float = 1.45 * float(q[0]) * (1.0 + (wob + drip) * smoothstep(0.76, 1.0, float(q[0])))
			row.append(Vector3(cos(a) * r, sin(a) * r, q[1]))
		rows.append(row)
	p.sheet("lq.cr", rows, true, -1.0, true)
	p.plate("lq.ma", Cd.ring(72, 1.45 * 0.737), 0.082)
	p.put_flat(Craft.sign_of(k, j, "lq.cr", 0.90, 0.075, "lq.ma"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.08)), k)
	return nm


static func _seals(z: Node3D) -> void:
	var k: Cd = z.k
	var fr := Shell.frame(v2(100.8, 102.8), v2(133.2, 102.8), v2(117.0, 90.0), -0.5, HOUSE["lean"])
	k.push(fr)
	for j in 8:
		var x: float = 133.2 - SEALS[j]
		var y := 5.75
		k.put(_wax(k, j), Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0)))
		# the ribbons: over the door they hang to either side of it
		var apart := 1.28 if j == 2 else 0.30
		for s: float in [-1.0, 1.0]:
			var key := "sealrib_%s_%d" % [HUE[j], int(s)]
			if not k.has_part(key):
				var p := k.piece(key, 260.0)
				var L := 2.55 if s < 0.0 else 2.15
				Parts.cloth(p, "sk." + HUE[j], 0.40, L, 4, 12, func(u: float, v: float) -> Vector3:
					var tail := 0.16 * (1.0 - absf(u * 2.0 - 1.0)) * smoothstep(0.85, 1.0, v)
					return Vector3((u - 0.5) * 0.40 + s * 0.26 * v + 0.05 * sin(v * 5.0 + j), -v * L + tail, 0.09 + 0.06 * sin(v * 8.0 + s + j) * v), true, true)
			k.put(key, Transform3D(Basis.IDENTITY, Vector3(x + s * apart, y - 1.05, 0.02)))
	k.pop()
	for x: float in [105.8, 111.0, 116.5, 124.2, 129.8]:
		z.omni(Vector3(x, 1.0, 100.6), Color(1.0, 0.84, 0.64), 1.3, 7.5, EVE)
	z.thing({"id": "seals.front", "p": Vector3(107.6, 3.6, 102.2), "kind": "read", "reach": 5.4})


## what stamped them, put down on the roof: a die of red lacquer, a grip of white stone turned to somebody's hand
static func _stamp(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, Vector3(110.8, HIGH - 0.6, 115.3)))
	k.lathe("cu.bk", PackedVector2Array([v2(4.5, 0.0), v2(4.4, 0.55), v2(3.9, 0.6)]), 56)
	k.lathe("lq.cr", PackedVector2Array([v2(3.86, 0.6), v2(3.95, 0.72), v2(3.95, 1.85), v2(3.8, 2.02), v2(3.3, 2.10)]), 56)
	for i in 32:
		var a := TAU * i / 32.0
		k.ball("gilt", Vector3(cos(a) * 3.95, 1.28, sin(a) * 3.95), 0.17, 8)
	k.lathe("gilt", PackedVector2Array([v2(3.32, 2.08), v2(3.20, 2.28), v2(2.70, 2.40), v2(2.1, 2.62), v2(1.75, 2.95)]), 56)
	k.lathe("cal", PackedVector2Array([v2(1.72, 2.94), v2(1.42, 3.5), v2(1.34, 4.1), v2(1.62, 5.0), v2(2.02, 5.9), v2(2.10, 6.6), v2(1.80, 7.4), v2(1.25, 7.95), v2(1.05, 8.2)]), 56)
	k.lathe("gilt", PackedVector2Array([v2(1.10, 8.16), v2(1.24, 8.28), v2(1.10, 8.42)]), 40)
	k.lathe("lq.cr", PackedVector2Array([v2(1.02, 8.40), v2(1.22, 8.72), v2(1.18, 9.15), v2(0.72, 9.55), v2(0.0, 9.70)]), 40)
	k.put(Parts.finial(k, 1.3, "gilt", false), Transform3D(Basis.IDENTITY, Vector3(0, 9.62, 0)))
	k.pop()
