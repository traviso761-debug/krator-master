extends RefCounted
## THE SIDE OF THE DOME THAT WAS NEVER DONE OVER. The hall was made black and white in one winter, for the mourning; nobody had thought of the servants' side, and so the old painting
## still goes all the way round here: blue, with red carnations and a gold heart in each, up to a painted cedar ceiling. The panes are in colours, too. All the ware on the racks is black or white, since what is
## carried through that door has to be. Along the south wall the other end of the four springs of the hall: four ropes that go up through four hatches to four tanks over the ceiling, and by
## each what goes up in its bucket. At the wine there are two buckets.
## Own axes of the Dome: x -12..12, z 21.8..30.4; the hall's door in the north wall at x -8.13, in the middle the stair out of the ice with the dish lift inside it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const House := preload("res://citadel/cd_house.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const DAY := Color(0.93, 0.96, 1.0)
const WARM := Color(1.0, 0.80, 0.55)
const C := Vector2(0.0, 26.9)      # the middle of the stair
const RED := "wd.#5a3027"             # the old red of the beams: ox blood in oil, gone brown
const RACK := "wal.p"
const TOP := 0.93                  # of a counter
const LID := 4.985                 # the boards over the beams (whose undersides are at 4.72)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var c := C
	var hole := PackedVector2Array([c + v2(-1.1, -2.3), c + v2(2.3, -2.3), c + v2(2.3, 2.3), c + v2(-2.3, 2.3), c + v2(-2.3, -1.1), c + v2(-1.1, -1.1)])
	var win: Array = []
	for x: float in [-7.4, 7.4]:
		win.append({"x": x, "y": 2.0, "w": 1.6, "h": 1.9, "head": "persian", "orders": [[0.05, -0.03, "gilt.2"], [0.15, 0.0, RED]], "rev": "pt.wh", "fill": "gl.oros", "fill_d": 0.4, "lamp": [DAY, 2.6, 10.0, 0.5]})
	var r := Rooms.dress(z, "dome.servery", {
		"floor": {"key": "cu.gy", "wells": [hole]}, "bands": [[0.0, 1.24, "zell"], [1.24, 1.32, RED, 0.03], [1.32, 99.0, "dome.olds"]],
		"door": {"s": {"orders": [[0.05, -0.03, "gilt.2"], [0.15, 0.0, RED]], "rev": "blk"}}, "wall": [],
		"ceil": {"k": "beams", "beam": RED, "bracket": RED, "gold": "gilt.2", "board": "cedar", "gap": 1.4, "h": 0.28, "w": 0.20}}, {"win": {2: win}})
	Rooms.shade_top(z, r["poly"], 5.8)
	_stair(z, k, c)
	_counters(z, k)
	_racks(z, k, r)
	_ropes(z, k, r)
	_tables(z, k)
	Rooms.furnish(z, r, [["xanadu_common_stool", -4.0, 2.9, 30.0], ["xanadu_common_stool", 4.4, 3.1, -20.0]])
	Rooms.furnish(z, r, [["xanadu_common_tea_copper", 10.4, 3.2, -90.0]], {"tile": "brk"})
	for x: float in [-5.6, 5.6]:
		Sets.hung(z, r, "hoop", x, -1.0, 4.6, 1.45, 2.1, 9.5, {"r": 0.42, "n": 8, "role": {}, "shadow": true})
	for q: Array in [[3, -2.4], [3, 2.4], [1, -2.4], [1, 2.4]]:
		Sets.arm(z, r, q[0], q[1], 3.05, 0.9, 5.5, {"role": {}})
	z.omni(Vector3(0.0, -4.0, 26.9), WARM, 0.8, 8.0, {})
	z.bounce(Vector3(0.0, 2.5, 26.1), Vector3(24.4, 5.4, 9.0), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Rooms.p3(r, 0, 2.4, 0), Vector3(24.2, 5.2, 8.8), {"box": true, "interior": true, "off": Vector3(4.0, -0.6, 0)})
	z.thing({"id": "dome.lift", "p": Vector3(c.x, 1.0, c.y), "kind": "use", "reach": 3.0})
	z.thing({"id": "dome.servery", "p": Vector3(3.2, 2.0, 21.95), "kind": "look", "reach": 3.4})


## the square stair out of the cold, and up the middle of it the lift, with tonight's first course on it
static func _stair(z: Node3D, k: Cd, c: Vector2) -> void:
	Sets.square_stair(z, c, 0.0, 4.6, 1.2, 6, 8.0, {"key": "plank", "rail": "brass", "soffit": "beam"})
	for q: Array in [[c + v2(-1.1, -2.3), c + v2(2.3, -2.3)], [c + v2(2.3, -2.3), c + v2(2.3, 2.3)], [c + v2(2.3, 2.3), c + v2(-2.3, 2.3)], [c + v2(-2.3, 2.3), c + v2(-2.3, -1.1)], [c + v2(-2.3, -1.1), c + v2(-1.1, -1.1)]]:
		k.parapet("beam", "ja.k", PackedVector3Array([Vector3((q[0] as Vector2).x, 0, (q[0] as Vector2).y), Vector3((q[1] as Vector2).x, 0, (q[1] as Vector2).y)]), 0.95, {"gold": "brass", "bay": 1.5})
	k.bx("beam", c.x - 1.0, 4.2, c.y - 0.1, c.x + 1.0, 4.42, c.y + 0.1, 0.01)
	for s: float in [-1.0, 1.0]:
		k.tube("iron", PackedVector3Array([Vector3(c.x + s * 0.85, 4.3, c.y), Vector3(c.x + s * 0.85, 1.55, c.y)]), 0.012, 6)
	k.lathe_z("iron", Vector3(c.x, 4.3, c.y + 0.16), 0.22, 0.10, 20)
	k.sb("plank", c.x - 0.98, 0.02, c.y - 0.98, c.x + 0.98, 0.10, c.y + 0.98, 0.0)
	for s: float in [-1.0, 1.0]:
		k.bx("beam", c.x + s * 0.88 - 0.04, 0.10, c.y - 0.05, c.x + s * 0.88 + 0.04, 1.60, c.y + 0.05, 0.006)
	k.bx("beam", c.x - 0.92, 1.52, c.y - 0.05, c.x + 0.92, 1.62, c.y + 0.05, 0.006)
	for q: Array in [["pilaf", -0.45, 0.4, 0.34], ["birds", 0.45, 0.45, 0.32], ["melon", 0.4, -0.5, 0.30], ["bread", -0.45, -0.45, 0.30]]:
		k.put(Parts.dish(k, q[0], q[3], "silv"), Transform3D(Basis.IDENTITY, Vector3(c.x + float(q[1]), 0.10, c.y + float(q[2]))))


## two counters of marble to set out on. On one of them, between the dishes, the tree of tongues; and round the foot of it something that does not belong to the house
static func _counters(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var x := 10.6 * s
		k.sb("zell", x - 0.55, 0.0, 23.0, x + 0.55, 0.86, 26.6, 0.0)
		k.bx("cal", x - 0.62, 0.86, 22.94, x + 0.62, TOP, 26.66, 0.008)
		for j in 4:
			var what: String = ["sweets", "fruit", "nuts", "soup", "pilaf", "melon", "birds", "bread"][j + (4 if s > 0.0 else 0)]
			k.put(Parts.dish(k, what, 0.28, "gz.wh" if j % 2 else "gz.bk"), Transform3D(Basis.IDENTITY, Vector3(x, TOP, 23.50 + 0.88 * j + (0.0 if j < 2 else 0.10))))
	k.put(House.tongues(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.35), Vector3(-10.42, TOP, 24.86)))
	k.put(House.laid(k, 0.172), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-10.42, TOP + 0.001, 24.86)))
	z.thing({"id": "dome.tongues", "p": Vector3(-10.42, 1.30, 24.86), "kind": "look", "reach": 2.2})
	z.thing({"id": "dome.hair", "p": Vector3(-10.20, 0.96, 24.86), "kind": "look", "reach": 1.8})


## a plate on its edge, leaning on the one behind it
static func _plate(k: Cd, key: String) -> String:
	var nm := "domeplate_" + key
	if not k.has_part(nm):
		var p := k.piece(nm, 24.0)
		p.push(Transform3D(Basis(Vector3.UP, 0.62) * Basis(Vector3.RIGHT, PI * 0.5 - 0.10), Vector3(0, 0.168, 0)))
		p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(0.094, 0.0), v2(0.170, 0.016), v2(0.167, 0.021), v2(0.105, 0.009), v2(0.094, 0.006), v2(0.0, 0.006)]), 26)
		p.lathe("gilt.2", PackedVector2Array([v2(0.1645, 0.0202), v2(0.1690, 0.0212), v2(0.1712, 0.0166)]), 26)
		p.pop()
	return nm


static func _pile(k: Cd, key: String, n: int, r: float) -> String:
	var nm := "domepile_%s_%d_%d" % [key, n, int(r * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 30.0)
		for i in n:
			var y := 0.0145 * i
			p.lathe_at(key, v2(0.0035 * sin(i * 2.1), 0.0035 * cos(i * 3.3)), PackedVector2Array([v2(r * 0.55, y), v2(r * 0.97, y + 0.011), v2(r, y + 0.0145), v2(r * 0.96, y + 0.0165), v2(r * 0.52, y + 0.0120), v2(0.0, y + 0.0115)]), 20)
	return nm


## over the counters and along the hall's wall: racks of walnut, and on them everything that a guest has ever had put before him, black or white
static func _racks(z: Node3D, k: Cd, r: Dictionary) -> void:
	# [wall, from, to, the lowest board, how many boards]
	for q: Array in [[3, -3.9, 3.9, 1.50, 2], [1, -3.9, 3.9, 1.50, 2], [0, -6.6, -0.9, 0.0, 5], [0, 5.2, 11.2, 0.0, 5]]:
		Sets.on(z, r, q[0], func(_L: float) -> void:
			var x0: float = q[1]
			var x1: float = q[2]
			var foot: float = q[3]
			var n: int = q[4]
			var d := 0.30 if n == 2 else 0.40
			var m := roundi((x1 - x0) / 1.3)
			var step := 0.47
			for i in m + 1:
				var x := lerpf(x0, x1, float(i) / m)
				k.bx(RACK, x - 0.022, foot + (0.0 if n > 2 else -0.10), 0.035, x + 0.022, foot + step * n - 0.02, d, 0.0, "b")
			for j in n + 1:
				var y := foot + step * j + (0.09 if n > 2 and j == 0 else 0.0)
				if n > 2 and j == n:
					y = foot + step * n - 0.02
				k.bx(RACK, x0 - 0.02, y - 0.030, 0.035, x1 + 0.02, y, d + 0.012, 0.004)
				k.bx("gilt.2", x0 - 0.02, y - 0.022, d + 0.0118, x1 + 0.02, y - 0.012, d + 0.0135, 0.0, "nb")
				if j == n:
					for i in int((x1 - x0) / 0.62):      # on the top: covers and ewers
						var x := x0 + 0.34 + 0.62 * i
						if i % 3 == 2:
							k.put(Parts.ewer(k, 0.40, "silv"), Transform3D(Basis(Vector3.UP, 0.5 + i), Vector3(x, y, d * 0.55)))
						else:
							k.put(_cover(k, "silv"), Transform3D(Basis.IDENTITY, Vector3(x, y, d * 0.55)))
					continue
				var key := "gz.wh" if (j + int(q[0])) % 2 else "gz.bk"
				var x := x0 + 0.17
				var g := 0
				while x < x1 - 0.16:      # (a bay of plates on edge, now and then a pile lying)
					if fposmod(x - x0, (x1 - x0) / m) < 0.17 or fposmod(x1 - x, (x1 - x0) / m) < 0.13:
						x += 0.05
						continue
					g += 1
					if g % 9 == 5 or g % 9 == 6:
						k.put(_pile(k, key, 9 + (g * 5) % 11, 0.15), Transform3D(Basis.IDENTITY, Vector3(x + 0.05, y, d * 0.52)))
						x += 0.36
					else:
						k.put(_plate(k, key), Transform3D(Basis.IDENTITY, Vector3(x, y, d * 0.50)))
						x += 0.094
			if n > 2:
				k.sol_box(x0, 0.0, 0.0, x1, step * n, d))


## a cover, to go over a dish on its way through a hall where it is cold to the ankle
static func _cover(k: Cd, key: String) -> String:
	var nm := "domecover_" + key
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.lathe(key, PackedVector2Array([v2(0.205, 0.0), v2(0.210, 0.006), v2(0.198, 0.012), v2(0.192, 0.050), v2(0.172, 0.104), v2(0.130, 0.148), v2(0.074, 0.170), v2(0.024, 0.176)]), 28)
		p.lathe("gilt.2", PackedVector2Array([v2(0.026, 0.174), v2(0.020, 0.184), v2(0.011, 0.190), v2(0.011, 0.198), v2(0.021, 0.206), v2(0.023, 0.216), v2(0.014, 0.226), v2(0.0, 0.229)]), 14)
	return nm


## the other end of the four springs. A hatch in the boards with a wheel under it, a rope that goes up, and what the bucket is filled from
static func _ropes(z: Node3D, k: Cd, r: Dictionary) -> void:
	var at := [-10.59, -4.94, 6.35, 9.18]      # (between two beams, each of them)
	for j in 4:
		var x: float = at[j]
		var zz := 29.86
		# the hatch: a frame let into the boards, and the dark over it
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, zz)))
		k.quad("obs", Vector3(-0.30, LID - 0.004, -0.30), Vector3(0.30, LID - 0.004, -0.30), Vector3(0.30, LID - 0.004, 0.30), Vector3(-0.30, LID - 0.004, 0.30), Vector3.DOWN)
		for e in 4:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3.ZERO))
			k.bx("oak", -0.38, LID - 0.05, 0.29, 0.38, LID, 0.38, 0.004, "t")
			k.pop()
		k.bx("iron", -0.30, LID - 0.10, -0.016, 0.30, LID - 0.07, 0.016, 0.003)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, LID - 0.27, 0)))
		k.lathe_z("wal", Vector3(0, 0, 0.022), 0.115, 0.044, 22)
		k.lathe_z("iron", Vector3(0, 0, 0.034), 0.020, 0.068, 8)
		for s: float in [-1.0, 1.0]:
			k.bx("iron", -0.012, 0.0, s * 0.030 - 0.003, 0.012, 0.20, s * 0.030 + 0.003, 0.0)
		k.pop()
		var low: float = [1.18, 0.62, 1.42, 0.98][j]
		k.tube("rope", PackedVector3Array([Vector3(0, LID, -0.115), Vector3(0, LID - 0.27, -0.115)]), 0.010, 6)
		k.tube("rope", PackedVector3Array([Vector3(0, LID - 0.27, -0.115), Vector3(0, low + 0.42, -0.115)]), 0.010, 6)
		k.tube("rope", PackedVector3Array([Vector3(0, LID, 0.115), Vector3(0, LID - 0.27, 0.115), Vector3(0.05, 2.1, 0.30), Vector3(0.05, 1.46, 0.495)]), 0.010, 6)      # (the end one pulls, made fast to the wall)
		k.bx("iron", -0.02, 1.36, 0.495, 0.12, 1.39, 0.545, 0.004)
		for t in 6:      # ... in turns round its cleat
			var a := 0.012 * t
			k.tube("rope", PackedVector3Array([Vector3(-0.045 + a, 1.345, 0.525), Vector3(0.05, 1.43 - a, 0.517 - a * 0.4), Vector3(0.145 - a, 1.345, 0.525)]), 0.009, 5)
		k.tube("iron", PackedVector3Array([Vector3(0, low + 0.42, -0.115), Vector3(0, low + 0.36, -0.115), Vector3(0.02, low + 0.33, -0.115)]), 0.008, 6)
		# the bucket on its hook, and what is in it
		k.put(_pail(k, ["honey", "milk", "wine", "water"][j]), Transform3D(Basis(Vector3.UP, 0.6 * j), Vector3(0, low, -0.115)))
		k.pop()
	# what stands under them. Honey: a jar with a board on it, and the ladle on the board
	var jar := Parts.jar(k, 0.92, "gz.#7a4a16", "gz.#2b2622")
	k.put(jar, Transform3D(Basis.IDENTITY, Vector3(-11.15, 0.0, 29.80)))
	k.put(jar, Transform3D(Basis(Vector3.UP, 1.9), Vector3(-9.72, 0.0, 29.88)))
	k.sol_cyl(Vector3(-11.15, 0, 29.80), 0.34, 0.9)
	k.sol_cyl(Vector3(-9.72, 0, 29.88), 0.34, 0.9)
	# milk: four cans, and the stool of whoever brings them
	for q: Array in [[-6.16, 29.98, 0.0], [-5.76, 30.04, 1.0], [-5.37, 30.02, 2.2], [-6.50, 29.62, 0.7]]:
		k.put(_can(k), Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.18, 0.7)
	# wine: a cask lying in its cradle, a tap in it; and by it, wet, the second bucket
	k.push(Transform3D(Basis.IDENTITY, Vector3(5.52, 0.0, 29.90)))
	_cask(k)
	k.pop()
	k.put(_pail(k, "water"), Transform3D(Basis(Vector3.UP, 1.1), Vector3(6.98, 0.0, 29.62)))
	k.flat("wetr", Cd.moved(Cd.ring(18, 0.24), v2(6.98, 29.62)), 0.002, true)
	# water: a stone trough under a mouth in the wall, that runs
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(9.18, 0.0, 30.38)))
	k.sb("old.h", -0.46, 0.0, 0.0, 0.46, 0.16, 0.56, 0.012)
	for q: Array in [[-0.46, 0.0, -0.36, 0.56], [0.36, 0.0, 0.46, 0.56], [-0.36, 0.46, 0.36, 0.56], [-0.36, 0.0, 0.36, 0.08]]:
		k.sb("old.h", q[0], 0.16, q[1], q[2], 0.58, q[3], 0.012)
	k.flat("wa.trough", Cd.rect2(-0.36, 0.08, 0.36, 0.46), 0.50, true)
	k.lathe_z("brass", Vector3(0, 1.12, 0.03), 0.095, 0.03, 20)
	k.tube("brass", PackedVector3Array([Vector3(0, 1.12, 0.0), Vector3(0, 1.12, 0.14), Vector3(0, 1.09, 0.20), Vector3(0, 1.05, 0.215)]), [0.026, 0.024, 0.022, 0.024], 10)
	k.tube("wa.fall", PackedVector3Array([Vector3(0, 1.052, 0.215), Vector3(0, 0.90, 0.232), Vector3(0, 0.70, 0.246), Vector3(0, 0.50, 0.255)]), [0.015, 0.012, 0.011, 0.014], 7)
	k.pop()
	z.thing({"id": "dome.buckets", "p": Vector3(6.4, 1.5, 29.7), "kind": "look", "reach": 2.8})


static func _pail(k: Cd, what: String) -> String:
	var nm := "domepail_" + what
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		var wood: String = {"honey": "oak", "milk": "tin", "wine": "maho", "water": "oak"}[what]
		p.lathe(wood, PackedVector2Array([v2(0.0, 0.0), v2(0.115, 0.0), v2(0.120, 0.004), v2(0.150, 0.262), v2(0.150, 0.270), v2(0.138, 0.270), v2(0.130, 0.205)]), 26)
		for y: float in [0.045, 0.205]:
			var rr := 0.1205 + 0.030 * y / 0.262
			p.lathe("iron", PackedVector2Array([v2(rr, y), v2(rr + 0.004, y + 0.002), v2(rr + 0.006, y + 0.026), v2(rr + 0.002, y + 0.028)]), 26)
		p.lathe({"honey": "li.honey", "milk": "li.milk", "wine": "li.wine", "water": "wa.trough"}[what], PackedVector2Array([v2(0.0, 0.205), v2(0.131, 0.205)]), 24)
		var up := PackedVector3Array()
		for i in 13:
			var a := PI * i / 12.0
			up.append(Vector3(cos(a) * 0.150, 0.250 + 0.17 * sin(a), 0.0))
		p.tube("iron", up, 0.005, 6)
	return nm


static func _can(k: Cd) -> String:
	var nm := "domecan"
	if not k.has_part(nm):
		var p := k.piece(nm, 40.0)
		p.lathe("tin", PackedVector2Array([v2(0.0, 0.0), v2(0.145, 0.0), v2(0.150, 0.010), v2(0.150, 0.40), v2(0.142, 0.43), v2(0.100, 0.49), v2(0.096, 0.55), v2(0.112, 0.575), v2(0.112, 0.590), v2(0.0, 0.600)]), 26)
		for y: float in [0.055, 0.385]:
			p.lathe("tin", PackedVector2Array([v2(0.150, y - 0.010), v2(0.157, y), v2(0.150, y + 0.010)]), 26)
		for s: float in [-1.0, 1.0]:
			p.tube("tin", PackedVector3Array([Vector3(s * 0.140, 0.42, -0.035), Vector3(s * 0.190, 0.46, -0.035), Vector3(s * 0.190, 0.46, 0.035), Vector3(s * 0.140, 0.42, 0.035)]), 0.006, 6)
	return nm


## a cask of forty litres on its side, on two notched timbers. Its head to the room (-z)
static func _cask(k: Cd) -> void:
	for x: float in [-0.20, 0.20]:
		k.bx("beam.k", x - 0.05, 0.0, -0.26, x + 0.05, 0.34, 0.26, 0.008, "b")
	k.bx("beam.k", -0.36, 0.30, -0.20, 0.36, 0.40, -0.10, 0.008)
	k.bx("beam.k", -0.36, 0.30, 0.10, 0.36, 0.40, 0.20, 0.008)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.66, 0.31)))
	k.lathe("oak", PackedVector2Array([v2(0.0, 0.015), v2(0.225, 0.015), v2(0.228, 0.0), v2(0.240, 0.0), v2(0.262, 0.12), v2(0.272, 0.31), v2(0.262, 0.50), v2(0.240, 0.62), v2(0.228, 0.62), v2(0.225, 0.605), v2(0.0, 0.605)]), 28)
	for y: float in [0.035, 0.14, 0.45, 0.555]:
		var rr := lerpf(0.240, 0.272, 1.0 - pow(absf(y + 0.015 - 0.31) / 0.31, 1.8))
		k.lathe("iron", PackedVector2Array([v2(rr, y), v2(rr + 0.004, y + 0.002), v2(rr + 0.004, y + 0.028), v2(rr, y + 0.030)]), 28)
	k.pop()
	k.tube("brass", PackedVector3Array([Vector3(0, 0.51, -0.29), Vector3(0, 0.51, -0.40), Vector3(0, 0.475, -0.42)]), [0.016, 0.014, 0.013], 8, true)
	k.bx("brass", -0.036, 0.535, -0.362, 0.036, 0.545, -0.350, 0.002)
	k.tube("brass", PackedVector3Array([Vector3(0, 0.51, -0.356), Vector3(0, 0.54, -0.356)]), 0.006, 6)
	k.sol_box(-0.36, 0.0, -0.32, 0.36, 0.93, 0.32)


## two tables: at the one somebody is folding, at the other somebody is putting one leaf on each of twenty-four small bowls
static func _tables(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(5.4 * s, 0.0, 24.7)))
		k.bx("oak", -1.25, 0.76, -0.42, 1.25, 0.82, 0.42, 0.010)
		for q: Array in [[-1.12, -0.32], [1.12, -0.32], [-1.12, 0.32], [1.12, 0.32]]:
			k.bx("oak", float(q[0]) - 0.05, 0.0, float(q[1]) - 0.05, float(q[0]) + 0.05, 0.765, float(q[1]) + 0.05, 0.008, "tb")
		k.bx("oak", -1.12, 0.62, -0.345, 1.12, 0.74, -0.310, 0.0)
		k.bx("oak", -1.12, 0.62, 0.310, 1.12, 0.74, 0.345, 0.0)
		k.sol_box(-1.25, 0.0, -0.42, 1.25, 0.82, 0.42)
		if s < 0.0:
			for i in 5:
				for t in 9 - i:      # napkins, black in one pile and white in the next
					k.bx("mu.#211f1e" if i % 2 else "mu.#d9d0bd", -1.02 + 0.40 * i - 0.14, 0.82 + 0.013 * t, -0.24 + 0.006 * sin(t * 2.3 + i), -1.02 + 0.40 * i + 0.14, 0.82 + 0.013 * t + 0.0125, 0.06 + 0.006 * sin(t * 1.7), 0.005)
			k.put(Shed.basket(k, "food.leaf", 0.20), Transform3D(Basis.IDENTITY, Vector3(1.0, 0.82, 0.18)))
		else:
			for i in 24:
				var white := (i / 8 + i) % 2 == 0
				k.put(_bowl(k, "gz.wh" if white else "gz.bk", i < 15), Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(-0.98 + 0.22 * (i % 8), 0.82, -0.26 + 0.20 * (i / 8))))
			k.put(Shed.basket(k, "food.leaf", 0.20), Transform3D(Basis.IDENTITY, Vector3(0.98, 0.82, 0.10)))
		k.pop()


static func _bowl(k: Cd, key: String, leaf: bool) -> String:
	var nm := "domebowl_%s_%s" % [key, "l" if leaf else "o"]
	if not k.has_part(nm):
		var p := k.piece(nm, 26.0)
		p.lathe(key, PackedVector2Array([v2(0.0, 0.004), v2(0.030, 0.004), v2(0.032, 0.0), v2(0.036, 0.0), v2(0.038, 0.008), v2(0.066, 0.030), v2(0.078, 0.056), v2(0.0750, 0.057), v2(0.060, 0.032), v2(0.0, 0.020)]), 22)
		p.flat("li.milk", Cd.ring(20, 0.068), 0.044, true)
		if leaf:
			p.push(Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0.008, 0.050, 0.0)))
			p.flat("food.leaf", PackedVector2Array([v2(-0.030, 0.0), v2(-0.012, -0.013), v2(0.010, -0.012), v2(0.034, 0.0), v2(0.010, 0.012), v2(-0.012, 0.013)]), 0.0, true)
			p.pop()
	return nm
