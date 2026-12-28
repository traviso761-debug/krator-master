extends RefCounted
## THE NORTH GATE (2026-12-24; drawn again after the owner's word on tone, PLAN.md 2a). *Beware! Beware! His flashing eyes, his floating hair!* By day it is a portal of brick
## and blue tile, twenty metres high, with an arch in it that is dark at noon. Nothing about it is a face. But whoever comes over the lake at night sees two round lights high
## up, one on either side, that go slowly over the water so that boats know where they are; under them a tall red opening; and along the top, black against the sky, horsehair
## that the west wind has. Behind the arch is the Throat, a vault of oxblood lime that narrows and widens, lit from either side by what turns there: two prayer wheels fourteen
## metres high in two brick towers, one for going in and one for going out.
## Local axes: x east, z south (world - (0, -1.5, 0)): the floor is y 0; the lake is to -z.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Court := preload("res://citadel/cd_z_court.gd")
const Talar := preload("res://citadel/cd_z_talar.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const House := preload("res://citadel/cd_house.gd")
const DAY := Color(0.80, 0.90, 1.0)
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.45}
const FACE_Z := -10.6            # the plane of the passage's mouth: the back of the portal's recess
const OUT_Z := -15.0             # the plane of the portal's front
const HIGH := 20.2               # its height under the cornice
const SPAN := [12.5, 16.4]       # its arch
const HALF := 9.9                # half the front's breadth, between the towers
const TOP := 23.2                # the towers' heads
const SLOT := [1.15, 3.2, 14.4]  # a slot's breadth, its sill, its height
const DRUM := [2.55, 1.55, 13.6] # a wheel: its radius, its foot, its height
const PLAIN := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "oak.d", "sill": "old.d"}      # the door of a room that is worked in
const SHIFT := 0.375             # the slots stand in the middle of the towers' fronts, the wheels so much nearer the gate
const LEAN := 0.040
const RIBS := [-9.62, -6.35, -3.10, 1.10, 4.30, 7.50, 10.60, 13.05]
const SPRING := 5.35             # where the Throat's vault begins
const WALK := 2.46               # the line of those who go in begins so high over the floor of the western tower ...
const WINDS := 0.98              # ... and has climbed so much when it has been round once
const NARROW := 0.52             # how far it draws in at a rib


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.outside(func(o: Cd) -> void:
		_terrace(z, o)
		_front(z, o)
		for e: float in [-1.0, 1.0]:
			_tower_out(z, o, e)
		_court_side(z, o))
	_throat(z, k)
	_teeth(k)
	for e: float in [-1.0, 1.0]:
		_tower(z, k, e)
		_wheel(z, k, e)
	_watch(z, k)
	_names(z, k)
	z.set_meta("start", [Vector3(0.0, 0.05, -34.0), 180.0])
	z.set_meta("airs", [{"box": AABB(Vector3(-34, -2, -40), Vector3(68, 40, 29.2)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.bounce(Vector3(0, 10.4, 1.6), Vector3(50.0, 21.6, 24.6), {"sub": VoxelGI.SUBDIV_128, "interior": true, "energy": 1.0, "prop": 0.6})


# ------------------------------------------------------------------ the Balcony of the Lake
const EDGE := [Vector2(-30, -26), Vector2(-4.5, -26), Vector2(-4.5, -38), Vector2(4.5, -38), Vector2(4.5, -26), Vector2(30, -26), Vector2(30, -10.6), Vector2(-30, -10.6)]


## the tongue: a strip of red stone out of the mouth and over the floor, broad and round at its end
static func _tongue(grow := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array([v2(-1.55 - grow, 14.4)])
	p.append(v2(-1.55 - grow, -11.0))
	p.append(v2(-2.05 - grow, -13.6))
	for j in 13:
		var a := PI - PI * j / 12.0
		p.append(v2(cos(a) * (2.15 + grow), -15.6 - sin(a) * (2.4 + grow)))
	p.append(v2(2.05 + grow, -13.6))
	p.append(v2(1.55 + grow, -11.0))
	p.append(v2(1.55 + grow, 14.4))
	return p


static func _terrace(z: Node3D, k: Cd) -> void:
	var floor_ := PackedVector2Array(EDGE)
	var tongue := _tongue()
	var rim := _tongue(0.22)
	var inner := Cd.inset(floor_, 1.1)
	var line := Cd.inset(floor_, 1.42)
	for p: PackedVector2Array in Rooms.cut(floor_, [inner, rim]):
		k.flat("cu.sl", p, 0.0)
	for p: PackedVector2Array in Rooms.cut(inner, [line, rim]):
		k.flat("cu.cm", p, 0.0)
	for p: PackedVector2Array in Rooms.cut(line, [rim]):      # red sandstone, as in the court behind it
		k.flat("fi.yard", p, 0.0)
	var front := PackedVector2Array()      # (the part of the tongue that is out of doors; the rest is the Throat's floor)
	for p: PackedVector2Array in Geometry2D.clip_polygons(rim, tongue):
		for q: PackedVector2Array in Geometry2D.intersect_polygons(p, Cd.rect2(-6, -30, 6, FACE_Z)):
			k.flat("cu.sl", q, 0.0)
	for q: PackedVector2Array in Geometry2D.intersect_polygons(tongue, Cd.rect2(-6, -30, 6, FACE_Z)):
		front = q
	for q: PackedVector2Array in Rooms.cut(front, [Cd.rect2(-0.035, -17.0, 0.035, -10.0)]):
		k.flat("porph", q, 0.0)
	k.flat("cu.sl", Cd.rect2(-0.035, -17.0, 0.035, FACE_Z), 0.0)
	k.sol_floor(floor_, 0.0)
	# at its tip, a compass of the lake's winds
	k.flat("fi.wave", Cd.ring(8, 2.9, v2(0, -33.6), PI / 8), 0.006)
	# the parapets, open where the two stairs come up
	for path: Array in [[v2(-28.68, -10.70), v2(-29.86, -10.70), v2(-29.86, -25.86), v2(-4.36, -25.86), v2(-4.36, -29.9)], [v2(4.36, -29.9), v2(4.36, -25.86), v2(29.86, -25.86), v2(29.86, -10.70), v2(28.68, -10.70)], [v2(-4.36, -34.1), v2(-4.36, -37.86), v2(4.36, -37.86), v2(4.36, -34.1)]]:
		var line3 := PackedVector3Array()
		for p: Vector2 in path:
			line3.append(Vector3(p.x, 0.0, p.y))
		k.parapet("cu.cm", "ja.w", line3, 1.06, {"gold": "gilt", "bay": 1.9})
	# kiosks at its corners, and at the two sides of the tip lamps for whoever comes up late
	for s: float in [-1.0, 1.0]:
		var c := Vector3(s * 26.6, 0.0, -22.6)
		k.put(Parts.kiosk(k, 1.9, 3.0, 8, {"name": "gate", "col": "cu.cm", "plinth": "poly", "face": "kash", "gold": "cal", "soffit": "cedar", "dkey": "bk.l"}), Transform3D(Basis.IDENTITY, c))
		k.put(Parts.glass_lamp(k, 0.8, 1.2, "g.amber"), Transform3D(Basis.IDENTITY, c + Vector3(0, 3.5, 0)))
		z.omni(c + Vector3(0, 2.4, 0), WARM, 1.6, 7.0, EVE)
		k.bx("cu.cm", c.x - 1.0, 0.40, c.z - 1.52, c.x + 1.0, 0.47, c.z - 1.08, 0.02)
		for x: float in [-0.7, 0.7]:
			k.bx("reda", c.x + x - 0.12, 0.0, c.z - 1.45, c.x + x + 0.12, 0.41, c.z - 1.15, 0.0, "tb")
		k.sol_box(c.x - 1.0, 0.0, c.z - 1.52, c.x + 1.0, 0.47, c.z - 1.08)
		for x: float in [-0.49, 0.49]:
			k.put(Parts.cushion(k, "wo.#54201a", 0.90, 0.42, 0.09, "wo.#54201a"), Transform3D(Basis(Vector3.UP, 0.03 * signf(x) * s), Vector3(c.x + x, 0.47, c.z - 1.30)))
		z.thing({"id": "gate.kiosk", "p": c + Vector3(0, 1.0, -0.6), "kind": "sit", "reach": 2.0})
		for zz: float in [-26.0, -38.0]:
			var p := Vector3(s * 4.36, 1.10, zz + 0.14)
			k.put(Parts.stand_lamp(k, 1.5, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, p))
			z.omni(p + Vector3(0, 1.4, 0), WARM, 1.3, 8.0, EVE)
		# the beasts that keep it, of bronze, twice as large as life: not lions, which nobody here has seen
		var bx := s * 7.7
		var bz := -19.9
		k.sb("poly", bx - 1.5, 0.0, bz - 2.3, bx + 1.5, 0.9, bz + 2.3, 0.05, "b")
		k.bx("cu.cm", bx - 1.58, 0.86, bz - 2.38, bx + 1.58, 1.02, bz + 2.38, 0.04)
		k.put(Parts.glyptodont(k, 3.7, "bron", "bron", "bron"), Transform3D(Basis(Vector3.UP, PI - s * 0.10), Vector3(bx, 1.02, bz)))
		k.sol_box(bx - 1.2, 0.9, bz - 1.9, bx + 1.2, 3.2, bz + 1.9)
		z.thing({"id": "gate.beast." + ("w" if s < 0.0 else "e"), "p": Vector3(s * 6.2, 1.3, bz - 1.2), "kind": "look", "reach": 2.6})
		# beds against the towers' feet, and a file of cypresses down either side
		var x0 := minf(s * 10.6, s * 28.6)
		var x1 := maxf(s * 10.6, s * 28.6)
		k.prism("kash", Cd.rect2(x0, -12.7, x1, -10.7), 0.0, 0.34, {"top": false, "bot": false})
		k.band("cal", Cd.rect2(x0 - 0.05, -12.75, x1 + 0.05, -10.65), Cd.rect2(x0 + 0.14, -12.56, x1 - 0.14, -10.84), 0.38)
		k.prism("cal", Cd.rect2(x0 - 0.05, -12.75, x1 + 0.05, -10.65), 0.32, 0.38, {"top": false, "bot": true})
		k.flat("soil", Cd.rect2(x0 + 0.1, -12.6, x1 - 0.1, -10.8), 0.30)
		k.sol_box(x0, 0.0, -12.7, x1, 0.38, -10.7)
		z.grow().bed(["iris", "cup.wh", "saffron", "poppy", "iris", "salvia"], Cd.rect2(x0 + 0.24, -12.46, x1 - 0.24, -10.9), 0.30, 0.34, {"drift": 1.4})
		for x: float in [12.4, 15.6, 18.8, 22.0]:
			var c2 := v2(s * x, -23.6)
			k.prism("kash", Cd.rect2(c2.x - 0.62, c2.y - 0.62, c2.x + 0.62, c2.y + 0.62), 0.0, 0.62, {"top": false, "bot": false})
			k.bx("cu.cm", c2.x - 0.70, 0.58, c2.y - 0.70, c2.x + 0.70, 0.70, c2.y + 0.70, 0.03)
			k.flat("soil", Cd.rect2(c2.x - 0.5, c2.y - 0.5, c2.x + 0.5, c2.y + 0.5), 0.71)
			k.sol_box(c2.x - 0.66, 0.0, c2.y - 0.66, c2.x + 0.66, 0.70, c2.y + 0.66)
			z.grow().put("cypress", Vector3(c2.x, 0.66, c2.y), INF, 0.86 + 0.05 * sin(x * 3.1))
	z.thing({"id": "gate.lake", "p": Vector3(0, 1.3, -37.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "gate.tongue", "p": Vector3(0, 0.3, -16.6), "kind": "look", "reach": 2.2})


# ------------------------------------------------------------------ the front: a portal between two towers
static func _front(z: Node3D, k: Cd) -> void:
	var mouth := {"s": 0.0, "w": 5.0, "h": 8.0, "head": "persian", "n": 16, "orders": [[0.12, -0.05, "bk.w"], [0.40, 0.10, "gz.tq"], [0.10, 0.06, "bk.w"]], "rev": "ta.ox", "deep": 0.62}
	var bw := 4.4
	mouth["s"] = bw
	k.push(Cd.wall_frame(v2(HALF, OUT_Z), v2(-HALF, OUT_Z), v2(0, -100), 0.0) * Transform3D(Basis.IDENTITY, Vector3(HALF, 0, 0)))
	Facade.portal(k, {"hw": HALF, "h": HIGH, "aw": SPAN[0], "ah": SPAN[1], "t": 0.8, "deep": FACE_Z - OUT_Z, "bw": bw, "back": [mouth], "ids": [["beware", "flashing"], ["xanadu", "decree"], ["circle", "thread"]], "line": "beware",
		"side": -8.5 - OUT_Z, "rear": 12.4, "rose": [5.05, 14.75, 0.98]})
	# *his floating hair*: nine tall poles along its head, black horsehair on them, as an army's standards had it
	for j in 9:
		var t := (j - 4.0) / 4.0
		k.put(hair(k, j % 3), Transform3D(Basis(Vector3.UP, 0.4 * sin(j * 2.1)) * Basis.from_scale(Vector3.ONE * (1.12 - 0.16 * absf(t))), Vector3(t * 8.7, HIGH + 0.95, -1.3)))
	k.pop()
	# the roof over the Throat, and the ward rooms' own outside: over the court's wall, and between it and the towers
	k.flat("adobe", Cd.rect2(-HALF, -8.55, HALF, 13.5), 12.5)
	for s: float in [-1.0, 1.0]:
		k.wall2(v2(s * HALF, 7.5), v2(s * HALF, 13.6), v2(s * 40.0, 10.0), 0.0, 12.52, [], [[0.0, 1.9, "poly"], [1.9, 12.52, "bk.net"]], {"solid": false})
	k.wall2(v2(-HALF, 13.6), v2(HALF, 13.6), v2(0, 40), 8.0, 12.52, [], [[8.0, 12.52, "bk.net"]], {"solid": false})
	# in the recess it is dark by day; at night one lamp hangs in the hood, and the red comes out of the mouth
	k.put(Parts.glass_lamp(k, 5.6, 1.5, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(0, 15.4, -12.9)))
	z.omni(Vector3(0, 8.6, -12.9), WARM, 2.4, 13.0, EVE)
	z.omni(Vector3(0, 2.6, -10.2), Color(1.0, 0.26, 0.14), 5.0, 9.0, {"role": "eve", "by": 0.15})
	# the two round lights, which go over the water at night
	var beams: Array = []
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 5.05, 14.75, OUT_Z - 0.6)
		beams.append([z.spot(e, e + Vector3(s * 8.0, -9.0, -40.0), Color(1.0, 0.90, 0.70), 22.0, 90.0, 8.0, {"role": "eve", "by": 0.0, "fog": 3.0, "shadow": false}), e, s])
	var c := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		c["t"] = float(c["t"]) + dt
		for q: Array in beams:
			if q[0] is Node3D:
				var th := 0.55 * sin(float(c["t"]) * TAU / 40.0) + float(q[2]) * 0.06
				var d := Vector3(-sin(th), -0.22, -cos(th))
				(q[0] as Node3D).basis = Basis.looking_at(d, Vector3.UP))
	z.thing({"id": "gate.face", "p": Vector3(0, 2.4, -17.4), "kind": "look", "reach": 7.0})


## a pole with horsehair: 5.2 m, three kinds. The hair hangs in a thick tail under a gilt cup, and leans off with the wind
static func hair(k: Cd, kind: int, high := 5.2, stuff := "hair") -> String:
	var nm := "horsehair_%s_%d_%d" % [stuff, kind, int(high * 10)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 900.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77 + kind
	p.tube("beam", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, high, 0)]), [0.055, 0.035], 10)
	p.lathe("bron", PackedVector2Array([v2(0.16, 0.0), v2(0.16, 0.10), v2(0.08, 0.18), v2(0.056, 0.40)]), 16)
	var top := high - 0.55
	p.lathe("gilt", PackedVector2Array([v2(0.035, top - 0.02), v2(0.30, top - 0.10), v2(0.31, top - 0.04), v2(0.12, top + 0.10), v2(0.05, top + 0.20), v2(0.09, top + 0.30), v2(0.03, top + 0.42), v2(0.03, top + 0.60), v2(0.0, top + 1.05)]), 20)
	var n := 104
	for j in n:      # hanks of it
		var a := TAU * j * 0.382
		var r := 0.27 * sqrt((j + 0.5) / n)
		var L := rng.randf_range(1.15, 1.75) + 0.25 * kind
		var drift := rng.randf_range(0.10, 0.55) * (0.6 + 0.4 * cos(a))
		var foot := Vector3(cos(a) * r, top - 0.09, sin(a) * r)
		var line := PackedVector3Array()
		var ws: Array = []
		for i in 7:
			var t := i / 6.0
			line.append(foot + Vector3(cos(a) * 0.10 * sin(t * PI * 0.8) + drift * t * t, -L * t, sin(a) * 0.10 * sin(t * PI * 0.8) + 0.05 * sin(j + t * 5.0)))
			ws.append(lerpf(0.021, 0.0025, t * t))
		p.tube(stuff, line, ws, 4)
	return nm


# ------------------------------------------------------------------ its teeth
static func _teeth(k: Cd) -> void:
	var line := Cd.outline("persian", 5.0, 8.0, 18)
	var zt := FACE_Z + 0.36
	var head := func(x: float) -> float:
		var best := 0.0
		for j in line.size() - 1:
			var a := line[j]
			var b := line[j + 1]
			if (a.x - x) * (b.x - x) <= 0.0 and absf(a.x - b.x) > 1e-5:
				best = maxf(best, lerpf(a.y, b.y, (x - a.x) / (b.x - a.x)))
		return best
	# the portcullis, drawn up: bars of iron behind the arch's head
	for j in 11:
		var x := -2.2 + 0.44 * j
		var y: float = head.call(x)
		k.tube("iron", PackedVector3Array([Vector3(x, y - 0.35, zt), Vector3(x, y + 0.4, zt)]), 0.052, 8)
		k.lathe_at("iron", v2(x, zt), PackedVector2Array([v2(0.004, y - 0.86), v2(0.060, y - 0.62), v2(0.068, y - 0.42), v2(0.052, y - 0.34)]), 10)
	for yy: float in [7.2]:
		var x := 0.0
		for j in 60:
			if float(head.call(0.04 * j)) > yy + 0.02:
				x = 0.04 * j
		if x > 0.1:
			k.bx("iron", -x, yy - 0.05, zt - 0.075, x, yy + 0.05, zt - 0.03, 0.01)
	# hub-stones on either hand, where a cart's axle would strike
	for s: float in [-1.0, 1.0]:
		for q: Array in [[3.35, -11.30, 0.95, 0.24]]:
			var c := v2(s * float(q[0]), q[1])
			k.lathe_at("cu.sl", c, PackedVector2Array([v2(float(q[3]) * 1.35, 0.0), v2(float(q[3]) * 1.35, 0.10), v2(float(q[3]) * 1.1, 0.14)]), 20)
			k.lathe_at("cu.cm", c, PackedVector2Array([v2(q[3], 0.12), v2(float(q[3]) * 1.02, float(q[2]) * 0.35), v2(float(q[3]) * 0.72, float(q[2]) * 0.72), v2(float(q[3]) * 0.28, float(q[2]) * 0.95), v2(0.0, q[2])]), 20)
			k.sol_cyl(Vector3(c.x, 0, c.y), float(q[3]) * 1.1, float(q[2]) * 0.8)


# ------------------------------------------------------------------ the Throat
## how wide the vault is at z (half): drawn in at every rib
static func _gullet(zz: float) -> float:
	var a: float = RIBS[0]
	var b: float = RIBS[RIBS.size() - 1]
	for j in RIBS.size() - 1:
		if zz >= RIBS[j] and zz <= RIBS[j + 1]:
			a = RIBS[j]
			b = RIBS[j + 1]
	var t := clampf((zz - a) / maxf(b - a, 0.01), 0.0, 1.0)
	return 4.0 - NARROW * pow(0.5 + 0.5 * cos(TAU * t), 0.8)


static func _throat(z: Node3D, k: Cd) -> void:
	var r := Rooms.rec(z, "gate.passage")
	var hatch := {"x": 0.0, "y": 0.98, "w": 1.5, "h": 1.35, "head": "persian", "orders": [[0.05, -0.02, "gilt"], [0.16, 0.05, "lq.bk"]], "rev": "ta.ox", "deep": 0.62}
	hatch["x"] = 5.90 - 1.70      # (the wall's middle is at z 1.7; the east wall's frame runs with z)
	var arch := {"head": "persian", "n": 12, "orders": [[0.10, -0.05, "gilt"], [0.22, 0.05, "lq.bk"], [0.06, 0.07, "gilt"]], "rev": "ta.#2e0f0c"}      # (gold there was a pair of light boxes)
	var ward := {"head": "persian", "orders": [[0.20, -0.03, "lq.bk"], [0.06, 0.06, "gilt"]], "rev": "ta.#2e0f0c"}      # (white there burnt out in the daylight from the court)
	Rooms.walls(z, r, {"bands": [[0.0, 0.16, "blk", 0.03], [0.16, 1.18, "lq.bk"], [1.18, 1.24, "gilt", 0.03], [1.24, 11.0, "ta.#3d1410"]],
		"at": {"gate.ward_w": ward, "gate.ward_e": ward, "gate.wheel_w": arch, "gate.wheel_e": arch, "gate.terrace": {"head": "persian", "n": 16, "orders": [[0.12, 0.06, "gilt"]], "rev": "ta.ox", "deep": 0.02}, "court.yard": {"head": "persian", "n": 16, "orders": [[0.12, 0.06, "gilt"]], "rev": "ta.ox", "deep": 0.62}}},
		{"h": 10.2, "more": {1: [hatch]}})
	# its floor: dark, and the tongue down the middle of it
	var tongue := Cd.rect2(-1.55, FACE_Z, 1.55, 14.4)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-4.0, FACE_Z, 4.0, 14.4), [Cd.rect2(-1.60, FACE_Z - 0.1, 1.60, 14.5)]):
		k.flat("wetr", q, 0.0)
	for s: float in [-1.0, 1.0]:
		k.flat("brass", Cd.rect2(minf(s * 1.60, s * 1.55), FACE_Z, maxf(s * 1.60, s * 1.55), 14.4), 0.0)
	for q: PackedVector2Array in Rooms.cut(tongue, [Cd.rect2(-0.035, -20.0, 0.035, 20.0)]):
		k.flat("porph", q, 0.0)
	k.flat("cu.sl", Cd.rect2(-0.035, FACE_Z, 0.035, 14.4), 0.0)
	k.sol_box(-4.4, -0.5, FACE_Z - 0.1, 4.4, 0.0, 14.5)
	# the vault
	var zs := PackedFloat32Array()
	for j in RIBS.size() - 1:
		for i in 12:
			zs.append(lerpf(RIBS[j], RIBS[j + 1], i / 12.0))
	zs.append(RIBS[RIBS.size() - 1])
	zs.insert(0, -10.0)
	zs.append(13.4)
	var rows: Array = []
	var foot_w := PackedVector3Array()
	var foot_e := PackedVector3Array()
	for zz in zs:
		var a := _gullet(clampf(zz, RIBS[0], RIBS[RIBS.size() - 1]))
		var l := Cd._vault_line("persian", a, SPRING + (4.0 - a) * 0.1, 14)
		var row := PackedVector3Array()
		for q in l:
			row.append(Vector3(q.x, q.y, zz))
		rows.append(row)
		foot_w.append(row[0])
		foot_e.append(row[row.size() - 1])
	k.sheet("ta.#35110e", rows, false, _sg_down(rows))
	for f: PackedVector3Array in [foot_w, foot_e]:      # the ledge it stands on
		var s := signf(f[0].x)
		for j in f.size() - 1:
			k.quad("ta.ox", Vector3(s * 4.0, f[j].y, f[j].z), Vector3(s * 4.0, f[j + 1].y, f[j + 1].z), f[j + 1], f[j], Vector3.DOWN)
		k.tube("gilt", f, 0.035, 8)
	for i in range(3, rows[0].size() - 3, 3):      # gold lines that swell and sink with it
		var line := PackedVector3Array()
		for row: PackedVector3Array in rows:
			line.append(row[i] - Vector3(0, 0.004, 0))
		k.tube("gilt", line, 0.012, 5)
	for zz: float in RIBS:
		_rib(k, zz)
	# at the lake's end the one long lamp
	k.put(Parts.glass_lamp(k, 1.6, 3.4, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(0, 9.1, -4.72)))
	z.omni(Vector3(0, 6.3, -4.72), Color(1.0, 0.74, 0.50), 3.0, 10.0, {"shadow": true, "gi": 1.0})
	for zz: float in [5.9, 11.8]:
		k.put(Parts.glass_lamp(k, 2.2, 1.7, "g.amber", "bron"), Transform3D(Basis.IDENTITY, Vector3(0, 9.2, zz)))
		z.omni(Vector3(0, 6.6, zz), Color(1.0, 0.76, 0.52), 1.9, 8.5, {"gi": 1.0})
	# the light of the wheels: gold from the left hand, silver from the right
	for s: float in [-1.0, 1.0]:
		z.area(Vector3(s * 9.6, 2.5, -1.0), Vector3(-s, 0.05, 0), 2.6, 4.4, Color(1.0, 0.78, 0.44) if s < 0.0 else Color(0.72, 0.86, 1.0), 2.0, 12.0, {"role": "day", "shadow": true})
	z.area(Vector3(0, 4.0, -10.4), Vector3(0, -0.1, 1), 4.6, 7.4, DAY, 0.9, 14.0, {"role": "day"})
	z.area(Vector3(0, 4.0, 14.2), Vector3(0, -0.1, -1), 4.6, 7.4, DAY, 0.9, 14.0, {"role": "day"})
	z.probe(Vector3(0, 5.0, 1.7), Vector3(8.4, 10.6, 25.0), {"box": true, "interior": true, "ambc": Color(0.9, 0.55, 0.42), "ambe": 0.07, "off": Vector3(0, -2.4, 0), "shadow": true})
	Rooms.shade_top(z, r["poly"], 10.4)
	z.thing({"id": "gate.throat", "p": Vector3(-3.6, 1.6, 4.4), "kind": "look", "reach": 2.6})
	z.thing({"id": "gate.hatch", "p": Vector3(3.9, 1.3, 5.9), "kind": "use", "reach": 2.4})


## which way round the vault's sheet shows its under side
static func _sg_down(rows: Array) -> float:
	var a: PackedVector3Array = rows[0]
	var b: PackedVector3Array = rows[1]
	var m := a.size() >> 1
	return 1.0 if (a[m + 1] - a[m - 1]).cross(b[m] - a[m]).y < 0.0 else -1.0


static func _rib(k: Cd, zz: float) -> void:
	var nm := "gullet_rib"
	if not k.has_part(nm):
		var p := k.piece(nm, 200.0)
		var a := 4.0 - NARROW
		var l := Cd._vault_line("persian", a, SPRING + NARROW * 0.1, 14)
		for q: Array in [["lq.bk", 0.40, 0.10], ["gilt", 0.13, 0.17]]:
			var pts := PackedVector3Array()
			var ns := PackedVector3Array()
			for i in l.size():
				pts.append(Vector3(l[i].x, l[i].y, 0.0))
				ns.append(Cd.on_vault(l, l[i].x)[1])
			p.strap(q[0], pts, ns, q[1], q[2])
		for s: float in [-1.0, 1.0]:
			p.bx("lq.bk", s * 3.74 - 0.26, 0.34, -0.20, s * 3.74 + 0.26, SPRING, 0.20, 0.03, "tb")
			p.bx("gilt", s * 3.72 - 0.30, SPRING - 0.16, -0.24, s * 3.72 + 0.30, SPRING + 0.06, 0.24, 0.03)
			p.bx("gilt", s * 3.72 - 0.29, 0.34, -0.23, s * 3.72 + 0.29, 0.42, 0.23, 0.02)
			p.bx("blk", s * 3.72 - 0.30, 0.0, -0.24, s * 3.72 + 0.30, 0.35, 0.24, 0.02, "b")
			p.sol_box(s * 3.74 - 0.27, 0.0, -0.21, s * 3.74 + 0.27, SPRING, 0.21)
			for j in [0, 3]:
				p.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * 3.475, 1.55 + 0.98 * j, 0)))
				p.put_flat(k.wheel_part("gilt", 8), Transform3D(Basis.from_scale(Vector3(0.12, 0.12, 0.10)), Vector3(0, 0, 0.01)), k)
				p.pop()
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(0, 0, zz)))


# ------------------------------------------------------------------ the two towers
static func _tower(z: Node3D, k: Cd, e: float) -> void:
	var rid := "gate.wheel_w" if e < 0.0 else "gate.wheel_e"
	var warm := e < 0.0
	var metal := "gilt" if warm else "silv"
	var slots := func(shift: float) -> Array:
		var out: Array = []
		for j in 3:
			out.append({"x": -4.1 + 4.1 * j + shift, "y": SLOT[1], "w": SLOT[0], "h": SLOT[2], "head": "persian", "orders": [[0.07, 0.05, metal]], "rev": "pt.wh", "deep": 1.05, "open": true})
		return out
	var win := {0: slots.call(e * SHIFT), 2: slots.call(-e * SHIFT)}      # (north: its frame runs from west to east, and the skin without stands SHIFT further from the gate)
	win[3 if warm else 1] = slots.call(0.0)
	var deep := "ta.#4d1a15" if warm else "ta.#17264f"      # the Throat's oxblood, and night
	var arch := {"head": "persian", "n": 12, "orders": [[0.10, -0.05, metal], [0.34, 0.05, deep], [0.06, 0.07, metal]], "rev": "leafg.v" if warm else "leafs.v"}
	var r := Rooms.dress(z, rid, {
		"bands": [[0.0, 0.16, "cu.sl", 0.03], [0.16, 0.62, "poly"], [0.62, 0.70, metal, 0.03], [0.70, 1.62, deep], [1.62, 1.70, metal, 0.03], [1.70, 21.2, "lw.#ece4d3"]],
		"at": {"gate.passage": arch}, "wall_h": 20.4,
		"ceil": {"k": "beams", "beam": "wd.#3a1a14" if warm else "wd.#1b2440", "bracket": "wd.#3a1a14" if warm else "wd.#1b2440", "gold": metal, "gap": 1.9, "board": "nstar", "h": 0.36, "w": 0.28}}, {"win": win})
	_procession(z, k, r, warm)
	var c: Vector2 = r["c"]
	k.sol_floor(r["poly"], 0.0)
	# the floor: rings about the wheel; the third is dished by feet
	var rings := [[6.75, 5.9, "cu.sl"], [5.9, 5.83, metal], [5.83, 4.96, "laid.cal"], [4.96, 4.89, metal], [4.89, 3.52, "laid.porph" if warm else "laid.basp"], [3.52, 3.4, metal], [3.4, 0.0, "blk"]]
	for q: PackedVector2Array in Rooms.cut(r["poly"], [Cd.ring(72, 6.7, c)]):
		k.flat("cu.sl", q, 0.0)
	for q: Array in rings:
		if float(q[1]) > 0.0:
			k.band(q[2], Cd.ring(72, minf(float(q[0]), 6.7), c), Cd.ring(72, q[1], c), 0.0)
		else:
			k.flat(q[2], Cd.ring(72, q[0], c), 0.0)
	var round_ := Cd.ring(48, 4.2, c)
	round_.append(round_[0])
	Parts.trodden(k, round_, 1.15, 0.002)
	# small wheels along the walls, for hands
	for j in 4:
		if j == (1 if warm else 3):      # (the wall with the arch: on either side of it)
			for q: Array in [[-6.2, -2.3], [2.3, 6.2]]:
				_handwheels(z, k, r, j, q[0], q[1], metal)
			continue
		_handwheels(z, k, r, j, -6.0, 6.0, metal)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:      # butter lamps in the corners
			var p := Rooms.p3(r, s * 6.15, 0.0, t * 6.15)
			k.put(Parts.stand_lamp(k, 1.7, "g.amber" if warm else "g.sky", metal), Transform3D(Basis.IDENTITY, p))
			z.omni(p + Vector3(-s * 0.3, 1.9, -t * 0.3), WARM if warm else Color(0.70, 0.86, 1.0), 1.9, 8.0, {"gi": 1.0, "role": "eve", "by": 0.25})
	# what comes in by the slots
	for j: int in win:
		var L: Dictionary = r["walls"][j]
		var fr: Transform3D = L["fr"]
		for q in 3:
			var at := fr * Vector3(float((win[j][q] as Dictionary)["x"]) + float(L["L"]) * 0.5, SLOT[1] + SLOT[2] * 0.5, -0.5)
			z.area(at, fr.basis.z, SLOT[0] * 0.9, SLOT[2] * 0.92, DAY, 0.55, 14.0, {"role": "day", "gi": 1.0})
	z.probe(Rooms.p3(r, 0, 10.2, 0), Vector3(14.2, 21.4, 14.2), {"box": true, "interior": true, "ambc": Color(1.0, 0.82, 0.56) if warm else Color(0.66, 0.80, 1.0), "ambe": 0.16, "off": Vector3(4.6, -7.4, 4.6)})
	z.thing({"id": rid.replace("_", "."), "p": Rooms.p3(r, -e * 3.0, 1.2, 0.0), "kind": "use", "reach": 2.6, "act": func() -> void:
		var n := z.get_node_or_null("GreatWheel" + ("In" if warm else "Out"))
		if n != null:                  # (it is on its way in any case. Somebody's shoulder helps it along)
			n.set_meta("spin", minf(float(n.get_meta("spin")) + 1.5, 5.0))})


## from without
static func _tower_out(z: Node3D, k: Cd, e: float) -> void:
	var warm := e < 0.0
	var c: Vector2 = Rooms.rec(z, "gate.wheel_w" if warm else "gate.wheel_e")["c"]
	# brick, leaning in; three slots cut through a metre and a half of it, each in white stone, and between them tall blind panels of figured brick
	var x0 := minf(e * HALF, e * 25.35)
	var x1 := maxf(e * HALF, e * 25.35)
	var poly := Cd.rect2(x0, -9.4, x1, 7.9)
	var off := e * (absf(c.x) + SHIFT - (HALF + 25.35) * 0.5)
	var cut := func(turn: float, shift: float) -> Array:
		var out: Array = []
		for j in 3:
			out.append({"x": turn * (-4.1 + 4.1 * j) + shift, "y": SLOT[1] - 0.02, "w": float(SLOT[0]) + 0.05, "h": float(SLOT[2]) + 0.04, "head": "persian", "orders": [[0.16, -0.05, "cal"], [0.17, 0.07, "gz.tq"], [0.08, 0.12, "cal"]], "rev": "pt.cm", "deep": 1.0})
		return out
	var ops := {0: cut.call(1.0, -off), 2: cut.call(1.0, off)}      # (north: its frame runs from east to west)
	ops[3 if warm else 1] = cut.call(1.0, 0.0)
	var side := 1 if warm else 3      # (the side that stands on the gate's middle: upright, and drawn from its roof up)
	var walls := Shell.block(z, poly, 0.0, TOP, BRICK, ops, {"roof": "adobe", "gold": "gilt", "skip": [side], "t": 0.7, "solid": false, "behind": false})
	var where := [0, 1, 2, 3]
	where.erase(side)
	for j in walls.size():
		var w: Dictionary = walls[j]
		var L: float = w["L"]
		var H: float = w["H"]
		k.push(w["fr"])
		k.frieze("ink.n", ["miles", "girdled"] if j % 2 == 0 else ["girdled", "miles"], 1.1, L - 2.2, H - 1.42, 1.06, 0.07, {"gold": "bk.w"})
		var mid: float = L * 0.5 + float((ops[where[j]] as Array)[1]["x"])
		for q: Array in [[-2.05, 1.26], [2.05, 1.26], [-6.02, 1.30], [6.02, 1.30]]:
			k.put(Facade.reed(k, q[1], 14.0), Transform3D(Basis.IDENTITY, Vector3(mid + float(q[0]), SLOT[1] - 0.02, 0.0)))
		k.pop()
	var up := BRICK.duplicate()
	up["lean"] = 0.0
	up["foot"] = []
	Shell.wall(z, v2(e * HALF, -8.5), v2(e * HALF, 7.9 - LEAN * 12.4), v2(0, -1), 12.4, TOP, up, [], {"ends": [false, false], "solid": false})
	for q: Array in [[Cd.rect2(x0, -9.4, x1, -7.55)], [Cd.rect2(x0, 6.05, x1, 7.9)]]:
		var b: PackedVector2Array = q[0]
		k.sol_box(b[0].x, 0.0, b[0].y, b[2].x, 6.0, b[2].y)
	k.sol_box(e * 24.05 if e > 0.0 else x0, 0.0, -9.4, x1 if e > 0.0 else -24.05, 6.0, 7.9)
	# on its head merlons, and in the middle a lettered drum with a ribbed dome, which one sees from the far shore
	var t0 := Shell.inset(poly, LEAN * TOP, [side])
	k.crest("bk.plain", Cd.inset(t0, 0.30), TOP + 0.20, 1.05, 0.95, {"kind": "step", "t": 0.36, "closed": true, "far": 900.0})
	var nm := "gate_dome"
	if not k.has_part(nm):
		var p := k.piece(nm, 4000.0)
		p.prism("bk.plain", Cd.ring(16, 5.0, Vector2.ZERO, PI / 16.0), -0.4, 0.55, {"bot": false})
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.5, 0)))
		Facade.drum(p, 4.6, {"fig": "star", "ids": ["girdled", "miles"], "n": 8, "shaft": 3.9, "rise": 6.4, "fin": 3.2})
		p.pop()
		p.settle()
	k.put(nm, Transform3D(Basis(Vector3.UP, PI / 8.0), Vector3(c.x, TOP + 0.2, c.y)))


const BRICK := {"lean": LEAN, "foot": [["poly", 1.9, 0.10]], "body": "bk.net", "bands": [[-0.36, -0.10, "bk.t", 0.02]], "frieze": {"key": "bk.l", "h": 1.25, "disc": 0.0, "line": "bk.w", "end": "bk.plain"}, "cap": "cal", "crest": ""}


## small prayer wheels on a rail, from x a to b of wall j
static func _handwheels(z: Node3D, k: Cd, r: Dictionary, j: int, a: float, b: float, metal: String) -> void:
	var part := "handwheel_" + metal
	var two: Array = ["bron", "lq.cr" if metal == "gilt" else "lq.nv"]
	if not k.has_part(part):
		for q in 2:
			var p := k.piece("%s_%d" % [part, q], 45.0)
			p.lathe(two[q], PackedVector2Array([v2(0.0, 0.0), v2(0.135, 0.0), v2(0.145, 0.03), v2(0.145, 0.47), v2(0.135, 0.50), v2(0.0, 0.50)]), 14)
			for y: float in [0.05, 0.25, 0.45]:
				p.lathe(metal, PackedVector2Array([v2(0.146, y - 0.018), v2(0.156, y), v2(0.146, y + 0.018)]), 14)
			p.tube("iron", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, 0.60, 0)]), 0.012, 6)
			p.ball("beam", Vector3(0.0, -0.10, 0.0), 0.035, 8)
		k.piece(part)
	Sets.on(z, r, j, func(_L: float) -> void:
		k.bx("oak.d", a, 0.98, 0.02, b, 1.06, 0.40, 0.015)
		k.bx("oak.d", a, 1.72, 0.02, b, 1.80, 0.40, 0.015)
		k.bx(metal, a, 1.80, 0.02, b, 1.83, 0.44, 0.01)
		var n := int((b - a) / 0.42)
		for i in n:
			k.put("%s_%d" % [part, 1 if i % 4 == 3 else 0], Transform3D(Basis.IDENTITY, Vector3(a + (b - a) * (i + 0.5) / n, 1.14, 0.22)))
		k.sol_box(a, 0.9, 0.0, b, 1.9, 0.42))


## one behind the other round all four walls: in the west they come in by the arch and go up, in the east they come down and go out. It is the same people
static func _procession(z: Node3D, k: Cd, r: Dictionary, warm: bool) -> void:
	var W: Array = r["walls"]
	var face: Dictionary = W[0]      # (one looks at it across the room, over the wheel's foot)
	z.thing({"id": "gate.walk." + ("w" if warm else "e"), "p": (face["fr"] as Transform3D) * Vector3(float(face["L"]) * 0.5, 2.7, 0.06), "kind": "look", "reach": 3.6})
	var per := 0.0
	for L: Dictionary in W:
		per += float(L["L"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 1611 if warm else 1612
	var last := [-1, -1, -1, -1, -1]
	var wide := 0.655
	var high := 0.80
	var gone := 0.0
	var way := 1.0 if warm else -1.0
	var from := WALK if warm else WALK + WINDS * 16.6
	for t in 17:
		for j in 4:
			var L: Dictionary = W[j]
			var fr: Transform3D = L["fr"]
			var ya := from + way * WINDS * gone / per
			var yb := from + way * WINDS * (gone + float(L["L"])) / per
			for run: Vector2 in Rooms.clear_of(L["L"], L["ops"], minf(ya, yb), maxf(ya, yb) + high, 0.11):
				var n := int((run.y - run.x - 0.06) / 0.55)
				if n < 1:
					continue
				var step := (run.y - run.x - 0.06) / n
				for i in n:
					var x := run.x + 0.03 + step * (i + 0.5)
					var y0 := from + way * WINDS * (gone + x - wide * 0.5) / per
					var y1 := from + way * WINDS * (gone + x + wide * 0.5) / per
					if minf(y0, y1) < WALK - 0.02 or maxf(y0, y1) + high > 19.6:
						continue
					var who := rng.randi() % 36
					while who in last:
						who = rng.randi() % 36
					last.pop_front()
					last.append(who)
					var lift := 0.045 * high      # (their line runs through the field, not along its foot)
					k.piece_of("walk.in" if warm else "walk.out", fr * Vector3(x - wide * 0.5, y0 - lift, 0.006), fr * Vector3(x + wide * 0.5, y1 - lift, 0.006), fr * Vector3(x + wide * 0.5, y1 - lift + high, 0.006), fr * Vector3(x - wide * 0.5, y0 - lift + high, 0.006), Rect2(who * 2.0 + 0.5, 0.0, 1.0, 1.0))
			gone += float(L["L"])


static var _spots: ImageTexture = null
## the sun as two dozen little round mirrors throw it about a room
static func _flecks() -> ImageTexture:
	if _spots != null:
		return _spots
	var im := Image.create(1024, 512, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 417
	for i in 130:
		var c := Vector2(rng.randf() * 1024.0, 256.0 + 250.0 * (rng.randf() * 1.15 - 0.35))
		var a := rng.randf() * TAU
		var rx := rng.randf_range(4.0, 9.0)
		var ry := rx * rng.randf_range(0.35, 0.95)
		var e := rng.randf_range(0.35, 1.0)
		for y in range(-11, 12):
			for x in range(-11, 12):
				var p := Vector2(x, y).rotated(a)
				var f := e * (1.0 - smoothstep(0.55, 1.05, Vector2(p.x / rx, p.y / ry).length()))
				if f <= 0.0:
					continue
				var u := posmod(int(c.x) + x, 1024)
				var v := clampi(int(c.y) + y, 0, 511)
				im.set_pixel(u, v, Color.from_hsv(0.0, 0.0, maxf(im.get_pixel(u, v).r, f)))
	im.generate_mipmaps()
	_spots = ImageTexture.create_from_image(im)
	return _spots


## n lotus leaves round a drum from y on, h high: standing (way 1) or hanging (-1)
static func _petals(q: Cd, key: String, R: float, y: float, h: float, n: int, way: float) -> void:
	var rows: Array = []
	for i in 7:
		var t := i / 6.0
		var row := PackedVector3Array()
		var half := maxf(pow(maxf(1.0 - pow(t, 2.6), 0.0), 0.6), 0.001)
		for j in n * 6 + 1:
			var a := TAU * j / (n * 6.0)
			var d := absf(fposmod(j / 6.0, 1.0) - 0.5) * 2.0 / half
			var rr := R + (0.012 + 0.052 * sqrt(1.0 - d * d) * (0.55 + 0.45 * t) if d < 1.0 and i < 6 else 0.001)
			row.append(Vector3(cos(a) * rr, y + h * (t if way > 0.0 else 1.0 - t), sin(a) * rr))
		row[row.size() - 1] = row[0]
		rows.append(row)
	q.sheet(key, rows, true, -way)


static func _beads(q: Cd, key: String, R: float, y: float, n: int) -> void:
	for i in n:
		var a := TAU * i / n
		q.ball(key, Vector3(cos(a) * (R + 0.012), y, sin(a) * (R + 0.012)), 0.034, 6)


# ------------------------------------------------------------------ the great wheels
static func _wheel(z: Node3D, k: Cd, e: float) -> void:
	var warm := e < 0.0
	var c := v2(e * 17.25, -0.75)
	var metal := "gilt" if warm else "silv"
	var skin := "gbeat" if warm else "silv"
	var rep := "rep.g" if warm else "rep.s"
	var R: float = DRUM[0]
	var y0: float = DRUM[1]
	var H: float = DRUM[2]
	# what stands still: the stone socket, the water that turns it heard under a grating, the bearing overhead
	k.lathe_at("cu.sl", c, PackedVector2Array([v2(1.45, 0.0), v2(1.45, 0.30), v2(1.2, 0.42), v2(0.95, 0.46), v2(0.85, 1.05), v2(0.40, 1.12), v2(0.0, 1.12)]), 40)
	k.lathe_at("brass", c, PackedVector2Array([v2(1.98, 0.004), v2(1.98, 0.05), v2(1.50, 0.05)]), 40)
	for j in 40:
		var a := TAU * j / 40.0
		k.tube("brass", PackedVector3Array([Vector3(c.x + cos(a) * 1.48, 0.03, c.y + sin(a) * 1.48), Vector3(c.x + cos(a) * 1.96, 0.03, c.y + sin(a) * 1.96)]), 0.016, 4)
	k.tube("iron", PackedVector3Array([Vector3(c.x, y0 + H + 1.6, c.y), Vector3(c.x, 20.4, c.y)]), 0.12, 12)
	k.lathe_at("brass", c, PackedVector2Array([v2(0.0, 19.2), v2(0.42, 19.2), v2(0.46, 19.5), v2(0.30, 20.0), v2(0.55, 20.4)]), 24)
	k.sol_cyl(Vector3(c.x, 0, c.y), 1.45, 1.1)
	k.sol_cyl(Vector3(c.x, 1.0, c.y), R + 0.12, 3.0)
	# the wheel
	var q := Cd.new()
	q.lathe("wd.#3a1a14" if warm else "wd.#1b2440", PackedVector2Array([v2(0.0, y0), v2(R - 0.06, y0)]), 72)
	q.lathe(skin, PackedVector2Array([v2(R - 0.06, y0), v2(R + 0.06, y0 + 0.10), v2(R + 0.06, y0 + 0.40), v2(R, y0 + 0.46), v2(R, y0 + H - 0.46), v2(R + 0.06, y0 + H - 0.40), v2(R + 0.06, y0 + H - 0.10), v2(R - 0.06, y0 + H)]), 72)
	q.lathe(rep, PackedVector2Array([v2(R - 0.06, y0 + H), v2(R - 0.5, y0 + H + 0.35), v2(1.2, y0 + H + 0.75), v2(0.3, y0 + H + 1.5), v2(0.12, y0 + H + 1.7)]), 72)
	q.tube("iron", PackedVector3Array([Vector3(0, 1.0, 0), Vector3(0, y0 + 0.1, 0)]), 0.12, 12)
	var ids := ["xanadu", "decree", "alph", "circle", "miles"] if warm else ["vision", "loud", "revive", "damsel", "paradise"]
	for j in 5:      # five lines of the Song, each between two rings of lotus leaves, and over it beaten scrolls
		var y := y0 + 0.50 + 2.52 * j
		_petals(q, skin, R, y, 0.34, 40, -1.0)
		_beads(q, skin, R, y + 0.395, 90)
		Talar._letters(q, ids[j], R + 0.010, y + 0.46, 0.92, "ink.wi" if warm else "ink.wo")
		_beads(q, skin, R, y + 1.445, 90)
		_petals(q, skin, R, y + 1.50, 0.34, 40, 1.0)
		for yy: float in [1.90, 2.46]:
			q.lathe(skin, PackedVector2Array([v2(R, y + yy - 0.020), v2(R + 0.018, y + yy - 0.010), v2(R + 0.022, y + yy), v2(R + 0.018, y + yy + 0.010), v2(R, y + yy + 0.020)]), 72)
		q.lathe(rep, PackedVector2Array([v2(R + 0.005, y + 1.92), v2(R + 0.005, y + 2.44)]), 72)
	# a skirt of silk, and the bars that are pushed
	Parts.cloth(q, "sk.#5a1c18" if warm else "sk.#141d3c", 1.0, 0.5, 144, 3, func(u: float, v: float) -> Vector3:
		var a := -TAU * u
		var rr := R + 0.05 + 0.05 * v * sin(u * TAU * 48.0)
		return Vector3(cos(a) * rr, y0 + 0.08 - 0.52 * v, sin(a) * rr), false, true)
	var rail := PackedVector3Array()
	for j in 49:
		rail.append(Vector3(cos(TAU * j / 48.0) * (R + 0.46), 1.08, sin(TAU * j / 48.0) * (R + 0.46)))
	q.tube("brass", rail, 0.032 if warm else 0.021, 10)      # (the one for going out has been worn by a third)
	for j in 16:
		var a := TAU * j / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		q.tube("brass", PackedVector3Array([d * (R - 0.4) + Vector3(0, y0 + 0.02, 0), d * (R + 0.2) + Vector3(0, 1.30, 0), d * (R + 0.46) + Vector3(0, 1.08, 0)]), 0.024 if warm else 0.018, 8)
	# over it a parasol hung with little mirrors: they throw the sun about
	q.lathe("sk.#a87a26" if warm else "sk.wh", PackedVector2Array([v2(1.95, y0 + H + 1.55), v2(1.2, y0 + H + 2.0), v2(0.10, y0 + H + 2.35)]), 32)
	q.lathe("sk.#a87a26" if warm else "sk.wh", PackedVector2Array([v2(0.10, y0 + H + 2.33), v2(1.2, y0 + H + 1.98), v2(1.95, y0 + H + 1.53)]), 32)
	q.tube("iron", PackedVector3Array([Vector3(0, y0 + H + 1.6, 0), Vector3(0, y0 + H + 2.4, 0)]), 0.06, 8)
	for j in 24:
		var a := TAU * j / 24.0
		var h := 0.35 + 0.25 * (j % 3)
		var at := Vector3(cos(a) * 1.93, y0 + H + 1.52, sin(a) * 1.93)
		q.tube(metal, PackedVector3Array([at, at - Vector3(0, h, 0)]), 0.006, 4)
		q.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a + 0.3 * sin(j * 2.2)), at - Vector3(0, h + 0.10, 0)))
		q.lathe_z("mi", Vector3(0, 0, 0.006), 0.10, 0.012, 14)
		q.pop()
	var node: Node3D = z.mover("GreatWheel" + ("In" if warm else "Out"), q, Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	node.set_meta("spin", 1.0)
	z.tick(func(dt: float) -> void:      # (sunwise, always; a push sets it going faster for a while)
		var s: float = lerpf(float(node.get_meta("spin")), 1.0, 1.0 - exp(-dt * 0.12))
		node.set_meta("spin", s)
		node.rotate_y(-dt * s * TAU / 46.0))
	# gold thrown back off it on the white walls; and what the little mirrors make of the sun goes round with it over the walls and whoever walks there
	z.omni(Vector3(c.x, 8.0, c.y - 4.6), Color(1.0, 0.78, 0.46) if warm else Color(0.66, 0.82, 1.0), 1.2, 11.0, {"role": "day", "gi": 1.0})
	var sun: OmniLight3D = z.omni(Vector3(c.x, y0 + H + 1.2, c.y), Color(1.0, 0.90, 0.70) if warm else Color(0.86, 0.94, 1.0), 60.0, 17.0, {"role": "day", "shadow": true, "cube": false, "gi": 0.0, "spec": 0.0, "raw": true, "name": "Mirrors" + ("In" if warm else "Out")})
	sun.light_projector = _flecks()
	sun.shadow_caster_mask = 0
	z.tick(func(dt: float) -> void: sun.rotate_y(-dt * float(node.get_meta("spin")) * TAU / 46.0))


# ------------------------------------------------------------------ the court's side: the same portal, small and flat
static func _court_side(z: Node3D, k: Cd) -> void:
	var a := v2(-5.6, 14.4)
	var b := v2(5.6, 14.4)
	var op := {"s": 5.6, "w": 5.0, "h": 8.0, "head": "persian", "n": 16, "rev": "ta.ox", "deep": 0.62}
	k.wall2(a, b, v2(0, 40), 0.0, 13.0, [op], [], {"t": 0.6, "solid": true})
	k.push(Cd.wall_frame(a, b, v2(0, 40), 0.0) * Transform3D(Basis.IDENTITY, Vector3(5.6, 0, 0)))
	Facade.portal(k, {"hw": 5.6, "h": 12.2, "aw": 5.0, "ah": 8.0, "t": 0.62, "side": 1.0, "foot": 0.9, "cord": 0.10, "solid": false, "rev": "", "flank": "bk.net", "line_h": 0.6, "rear": 12.4,
		"frames": [[0.14, "bk.w", 0.05], [0.12, "bk.t", 0.04], [0.98, "song", 0.02], [0.12, "bk.t", 0.04], [0.14, "bk.w", 0.05]], "ids": [["beware"], ["xanadu"], ["circle"]]})
	k.pop()
	z.thing({"id": "gate.sleeper", "p": Vector3(0, 2.2, 15.6), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the watch room
static func _watch(z: Node3D, k: Cd) -> void:
	z.mats.call("like", "watch.w", "lw.#3c5f5f", {"smoke": Vector3(2.1, 4.3, 0.72)})      # (sea green once; there is a fire in here day and night)
	var r := Rooms.dress(z, "gate.ward_w", {
		"floor": {"key": "flag.d"}, "bands": [[0.0, 1.46, "poly"], [1.46, 1.56, "oak.d", 0.05], [1.56, 9.0, "watch.w"]],
		"wall_h": 3.7, "ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.2, "board": "burnt", "h": 0.24, "w": 0.18}, "door": {"o": PLAIN}})
	k.sol_floor(r["poly"], 0.0)
	# the windlass of the portcullis: a drum of oak, two wheels as tall as a man, its chain going up through the boards
	var c := Rooms.p3(r, 0.0, 0.0, -3.7)
	for s: float in [-1.0, 1.0]:
		k.bx("beam", c.x + s * 1.15 - 0.10, 0.0, c.z - 0.16, c.x + s * 1.15 + 0.10, 1.75, c.z + 0.16, 0.02, "b")
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x + s * 1.36, 1.22, c.z)))
		k.put(k.wheel_part("oak.d", 8, 0.07), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.88), Vector3.ZERO))
		k.pop()
	k.tube("beam", PackedVector3Array([c + Vector3(-1.05, 1.22, 0), c + Vector3(1.05, 1.22, 0)]), 0.26, 18, true)
	for j in 9:
		k.tube("iron", PackedVector3Array([c + Vector3(-0.42 + 0.10 * j, 1.22, 0), c + Vector3(-0.36 + 0.10 * j, 1.22, 0)]), 0.295, 18, true)
	k.tube("iron", PackedVector3Array([c + Vector3(0.1, 1.2, -0.28), c + Vector3(0.1, 3.7, -0.28)]), 0.035, 6)
	k.sol_box(c.x - 1.5, 0.0, c.z - 0.9, c.x + 1.5, 2.1, c.z + 0.9)
	# the horns that say who is coming: two, three metres long, on their rack
	Sets.on(z, r, 3, func(_L: float) -> void:
		for j in 2:
			var y := 2.15 + 0.45 * j
			k.tube("copp", PackedVector3Array([Vector3(-2.6, y, 0.24), Vector3(-1.2, y + 0.02, 0.24), Vector3(0.2, y + 0.04, 0.24)]), [0.022, 0.045, 0.075], 14)
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.2, y + 0.04, 0.24)))
			k.lathe_z("gilt", Vector3(0, 0, 0.02), 0.085, 0.06, 18)
			k.pop()
			k.tube("copp", PackedVector3Array([Vector3(0.2, y + 0.04, 0.24), Vector3(0.55, y + 0.05, 0.24)]), [0.075, 0.19], 20)
			for x: float in [-2.0, -0.4]:
				k.bx("beam", x - 0.03, y - 0.13, 0.0, x + 0.03, y - 0.06, 0.34, 0.01)
		)
	Rooms.furnish(z, r, [["xanadu_common_table", -0.35, 0.8, 90.0], ["xanadu_common_stool", -1.3, 0.4, 20.0], ["xanadu_common_stool", -1.25, 1.3, 70.0], ["xanadu_common_weapon_rack", 1.75, -1.4, -90.0],
		["xanadu_common_hearth", 0.0, 4.35, 180.0], ["xanadu_common_bench", -1.75, 2.9, 90.0], ["xanadu_common_chest", 1.6, 3.5, -90.0], ["xanadu_common_alarm_gong", -1.2, -1.2, 60.0, 0.0, 0.8]], {"lacquer": "oak.d", "cloth": "wo.#5a2a20", "ceramic": "brk.s"})
	k.put(Craft.die(k, 0.05, "cal"), Transform3D(Basis(Vector3.UP, 0.4), Rooms.p3(r, -0.45, 0.83, 0.62)))
	k.put(Craft.die(k, 0.05, "cal"), Transform3D(Basis(Vector3.UP, 1.1), Rooms.p3(r, -0.32, 0.83, 0.75)))
	Sets.tray(z, r, -0.3, 1.3, ["bread", "nuts"], {"r": 0.24, "h": 0.80, "key": "copp"})
	Sets.hung(z, r, "glass", -0.45, 0.8, 3.7, 1.35, 2.2, 7.0, {"glow": "g.ember", "shadow": true, "col": Color(1.0, 0.60, 0.32)})
	z.omni(Rooms.p3(r, 0.0, 0.7, 3.6), Color(1.0, 0.40, 0.15), 2.0, 5.0, {"gi": 1.0})
	z.probe(Rooms.p3(r, 0, 1.9, 0), Vector3(4.6, 4.2, 10.0), {"box": true, "interior": true, "ambc": Color(0.90, 0.56, 0.36), "ambe": 0.18, "off": Vector3(0, -0.3, 1.4)})
	z.thing({"id": "gate.windlass", "p": Rooms.p3(r, 0.0, 1.2, -2.7), "kind": "use"})
	z.thing({"id": "gate.horns", "p": Rooms.p3(r, -1.7, 1.9, 0.8), "kind": "use"})


## a wall of volumes from s0 to s1 along wall j, seven shelves of them, each a hand's breadth and the same height; t0, t1: how new they are at either end (0 the first there were, 1 this year's)
static func _volumes(z: Node3D, k: Cd, r: Dictionary, j: int, s0: float, s1: float, t0: float, t1: float, seed_: int) -> void:
	const H := 3.45
	const D := 0.34
	Sets.on(z, r, j, func(L: float) -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_
		var a := s0 - L * 0.5
		var b := s1 - L * 0.5
		var m := maxi(1, roundi((b - a) / 1.45))
		for q in m + 1:
			var x := a + (b - a) * q / m
			k.bx("oak.d", x - 0.025, 0.0, 0.01, x + 0.025, H, D, 0.0, "b")
		k.bx("oak.d", a - 0.03, H - 0.03, 0.0, b + 0.03, H + 0.03, D + 0.03, 0.0)
		for i in 7:
			var y := 0.09 + 0.475 * i
			k.bx("oak.d", a, y - 0.030, 0.012, b, y, D - 0.004, 0.0)
			for q in m:
				var x := a + (b - a) * q / m + 0.030
				var x1 := a + (b - a) * (q + 1) / m - 0.030
				while x < x1 - 0.062:
					var w := 0.08 if rng.randf() < 0.55 and x1 - x > 0.082 else 0.06
					if rng.randf() > 0.985:      # (one is out: somebody has asked)
						x += w
						continue
					var t := clampf(lerpf(t0, t1, (x + L * 0.5 - s0) / (s1 - s0)) + (3 - i) * 0.022, 0.0, 0.999)
					var age := clampi(int(t * 8.0 + rng.randf_range(-0.55, 0.55)), 0, 7)
					Craft._tome(k, "names.%d" % age, Vector3(x + w * 0.5, y, D * rng.randf_range(0.86, 0.94)), w - 0.002, 0.375, D * 0.82, 0.0, 3, rng.randi() % 128)
					x += w
		k.sol_box(a, 0.0, 0.0, b, H, D))


# ------------------------------------------------------------------ the book of names
static func _names(z: Node3D, k: Cd) -> void:
	var hatch := {"x": 0.0, "y": 0.98, "w": 1.5, "h": 1.35, "head": "persian", "orders": [[0.05, -0.02, "gilt"], [0.14, 0.04, "maho"]], "rev": "maho", "deep": 0.60}
	hatch["x"] = 8.0 - 5.90      # (the west wall's frame runs against z; its middle is at z 8)
	var r := Rooms.dress(z, "gate.ward_e", {
		"floor": {"key": "ende.d"}, "bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 9.0, "ta.#1d4c52"]],
		"wall_h": 3.7, "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "gilt", "gap": 1.2, "board": "wd.#23575c", "h": 0.24, "w": 0.18}, "door": {"o": PLAIN}}, {"more": {3: [hatch]}})
	k.sol_floor(r["poly"], 0.0)
	# the counter in the hatch, and the book on it, a metre broad: whoever goes in is in it
	k.bx("maho", 4.05, 0.94, 5.05, 5.75, 1.00, 6.75, 0.015)
	k.sb("maho", 5.2, 0.0, 5.05, 5.7, 0.95, 6.75, 0.02, "tb")
	k.put(House.book(k, "names_open", 0.49, 0.64, Vector2(0.075, 0.030), ["page.b", "page.b"], "le.#8e2a1a"), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, 0.12), Vector3(5.42, 1.045, 5.9)))
	# every book there has been, all bound alike: the walls are made of them. The leather has gone from red to black, and it can be seen how long that takes
	for q in 8:
		var hex: String = ["1b1210", "261512", "371813", "4a1b14", "601f16", "782418", "922a1b", "a8321f"][q]
		z.mats.call("like", "names.%d" % q, "tome", {"wash": [hex, hex, hex, hex, hex, hex, hex, hex], "gi": Color(hex).srgb_to_linear() * 0.8})
	_volumes(z, k, r, 1, 0.12, 9.48, 0.62, 0.0, 21)
	_volumes(z, k, r, 0, 0.12, 3.70, 0.95, 0.66, 22)
	_volumes(z, k, r, 2, 0.46, 4.08, 0.0, 0.10, 23)
	for run: Vector2 in Rooms.clear_of(float(r["walls"][3]["L"]), r["walls"][3]["ops"], 0.1, 3.4, 0.10):
		if run.y - run.x > 0.7:
			_volumes(z, k, r, 3, maxf(run.x, 0.46), minf(run.y, 9.14), 0.10 + 0.88 * run.x / 9.6, 0.10 + 0.88 * run.y / 9.6, int(run.x * 10.0))
	k.put(Craft.ladder(k, 3.2, 0.26), Transform3D(Basis(Vector3.UP, -PI * 0.5), Rooms.p3(r, 1.05, 0.0, 2.6)))
	Rooms.furnish(z, r, [["xanadu_common_stool", -0.9, -2.1, 40.0], ["xanadu_works_scribe_desk", 0.2, 2.2, 180.0], ["xanadu_common_stool", 0.2, 1.4, 0.0]], {"cloth": "wo.#7a5a24", "lacquer": "maho"})
	Sets.carpet(z, r, "rg.andes", 2.0, 3.0, 0.0, -0.4)
	Sets.hung(z, r, "glass", -0.2, 0.4, 3.7, 1.3, 2.0, 7.0, {"glow": "g.amber", "shadow": true})
	Sets.hung(z, r, "glass", -1.1, -2.1, 3.7, 1.35, 1.3, 5.0, {"glow": "g.amber"})
	z.probe(Rooms.p3(r, 0, 1.9, 0), Vector3(4.6, 4.2, 10.0), {"box": true, "interior": true, "ambc": Color(0.80, 0.74, 0.50), "ambe": 0.18, "off": Vector3(-0.8, -0.3, 0.6)})
	z.thing({"id": "gate.names", "p": Vector3(5.5, 1.15, 5.9), "kind": "read", "reach": 2.4})
	z.thing({"id": "gate.oldbooks", "p": Rooms.p3(r, 1.4, 1.6, -1.0), "kind": "read"})
