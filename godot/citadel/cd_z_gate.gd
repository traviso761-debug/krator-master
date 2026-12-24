extends RefCounted
## THE NORTH GATE (2026-12-24). *Beware! Beware! His flashing eyes, his floating hair!* The gate is a mouth. Over its arch a face of beaten copper as wide as
## a house looks out over the lake: rock crystal for eyes, with lamps behind them that sweep the water at night, so that boats know where they are; silk for hair,
## which the west wind has. Its teeth are the portcullis. Behind them the Throat, a vault of crimson lacquer that narrows and widens as one that swallows, lit from
## either side by what turns there: two prayer wheels fourteen metres high in two water-white towers, one for going in and one for going out. And on the court's
## side the same face again, small and asleep.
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
const EIGHT := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]
const DAY := Color(0.80, 0.90, 1.0)
const WARM := Color(1.0, 0.78, 0.50)
const EVE := {"role": "eve", "by": 0.45}
const FACE_Z := -10.6            # the plane of the gate's front
const HALF := 9.9                # half the front's breadth, between the towers
const TOP := 23.2                # the towers' heads
const SLOT := [1.15, 3.2, 14.4]  # a slot's breadth, its sill, its height
const DRUM := [2.55, 1.55, 13.6] # a wheel: its radius, its foot, its height
const SHIFT := 0.375             # the slots stand in the middle of the towers' fronts, the wheels so much nearer the gate
const LEAN := 0.040
const RIBS := [-9.62, -6.35, -3.10, 1.10, 4.30, 7.50, 10.60, 13.05]
const SPRING := 5.35             # where the Throat's vault begins
const NARROW := 0.52             # how far it draws in at a rib


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_terrace(z, k)
	_front(z, k)
	_throat(z, k)
	_teeth(k)
	for e: float in [-1.0, 1.0]:
		_tower(z, k, e)
		_wheel(z, k, e)
	_court_side(z, k)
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
	for p: PackedVector2Array in Rooms.cut(floor_, [inner]):
		k.flat("cu.sl", p, 0.0)
	for p: PackedVector2Array in Rooms.cut(inner, [line, rim]):
		k.flat("reda", p, 0.0)
	for p: PackedVector2Array in Rooms.cut(line, [rim]):
		k.flat("cu.cm", p, 0.0)
	var front := PackedVector2Array()      # (the part of the tongue that is out of doors; the rest is the Throat's floor)
	for p: PackedVector2Array in Geometry2D.clip_polygons(rim, tongue):
		for q: PackedVector2Array in Geometry2D.intersect_polygons(p, Cd.rect2(-6, -30, 6, FACE_Z)):
			k.flat("cu.sl", q, 0.0)
	for q: PackedVector2Array in Geometry2D.intersect_polygons(tongue, Cd.rect2(-6, -30, 6, FACE_Z)):
		front = q
	for q: PackedVector2Array in Rooms.cut(front, [Cd.rect2(-0.035, -17.0, 0.035, -10.0)]):
		k.flat("mb.cr", q, 0.0)
	k.flat("cu.sl", Cd.rect2(-0.035, -17.0, 0.035, FACE_Z), 0.0)
	k.sol_floor(floor_, 0.0)
	# at its tip, a compass of the lake's winds
	k.flat("fi.wave", Cd.ring(8, 2.9, v2(0, -33.6), PI / 8), 0.006)
	# the parapets, open where the two stairs come up
	for path: Array in [[v2(-30, -10.6), v2(-30, -25.86), v2(-4.36, -25.86), v2(-4.36, -29.9)], [v2(4.36, -29.9), v2(4.36, -25.86), v2(30, -25.86), v2(30, -10.6)], [v2(-4.36, -34.1), v2(-4.36, -37.86), v2(4.36, -37.86), v2(4.36, -34.1)]]:
		var line3 := PackedVector3Array()
		for p: Vector2 in path:
			line3.append(Vector3(p.x, 0.0, p.y))
		k.parapet("cu.cm", "ja.w", line3, 1.06, {"gold": "gilt", "bay": 1.9})
	# kiosks at its corners, and at the two sides of the tip lamps for whoever comes up late
	for s: float in [-1.0, 1.0]:
		var c := Vector3(s * 26.6, 0.0, -22.6)
		k.put(Parts.kiosk(k, 1.9, 3.0, 8, {"name": "gate", "col": "pt.wh", "gold": "gilt"}), Transform3D(Basis.IDENTITY, c))
		k.put(Parts.glass_lamp(k, 0.8, 1.2, "g.amber"), Transform3D(Basis.IDENTITY, c + Vector3(0, 3.5, 0)))
		z.omni(c + Vector3(0, 2.4, 0), WARM, 1.6, 7.0, EVE)
		k.bx("cu.cm", c.x - 1.0, 0.40, c.z - 1.52, c.x + 1.0, 0.47, c.z - 1.08, 0.02)
		for x: float in [-0.7, 0.7]:
			k.bx("reda", c.x + x - 0.12, 0.0, c.z - 1.45, c.x + x + 0.12, 0.41, c.z - 1.15, 0.0, "tb")
		k.sol_box(c.x - 1.0, 0.0, c.z - 1.52, c.x + 1.0, 0.47, c.z - 1.08)
		z.thing({"id": "gate.kiosk", "p": c + Vector3(0, 1.0, -0.6), "kind": "sit", "reach": 2.0})
		for zz: float in [-26.0, -38.0]:
			var p := Vector3(s * 4.36, 1.10, zz + 0.14)
			k.put(Parts.stand_lamp(k, 1.5, "g.amber", "gilt"), Transform3D(Basis.IDENTITY, p))
			z.omni(p + Vector3(0, 1.4, 0), WARM, 1.3, 8.0, EVE)
		# the beasts that keep it: not lions, which nobody here has seen
		k.sb("reda", s * 7.4 - 1.5, 0.0, -16.6, s * 7.4 + 1.5, 0.9, -12.0, 0.05, "b")
		k.bx("cal", s * 7.4 - 1.58, 0.86, -16.68, s * 7.4 + 1.58, 1.02, -11.92, 0.04)
		k.put(Parts.glyptodont(k, 3.7, "tl.tq" if s < 0.0 else "tl.go", "bron", "gilt"), Transform3D(Basis(Vector3.UP, PI - s * 0.10), Vector3(s * 7.4, 1.02, -14.3)))
		k.sol_box(s * 7.4 - 1.2, 0.9, -16.2, s * 7.4 + 1.2, 3.2, -12.4)
		z.thing({"id": "gate.beast." + ("w" if s < 0.0 else "e"), "p": Vector3(s * 6.0, 1.3, -15.6), "kind": "look", "reach": 2.6})
		# beds against the towers' feet, and four trees out of the Opal Valley
		var x0 := minf(s * 10.6, s * 28.6)
		var x1 := maxf(s * 10.6, s * 28.6)
		k.prism("tl.cr" if s < 0.0 else "tl.vi", Cd.rect2(x0, -12.7, x1, -10.7), 0.0, 0.34, {"top": false, "bot": false})
		k.band("cal", Cd.rect2(x0 - 0.05, -12.75, x1 + 0.05, -10.65), Cd.rect2(x0 + 0.14, -12.56, x1 - 0.14, -10.84), 0.38)
		k.prism("cal", Cd.rect2(x0 - 0.05, -12.75, x1 + 0.05, -10.65), 0.32, 0.38, {"top": false, "bot": true})
		k.flat("soil", Cd.rect2(x0 + 0.1, -12.6, x1 - 0.1, -10.8), 0.30)
		k.sol_box(x0, 0.0, -12.7, x1, 0.38, -10.7)
		z.grow().bed(["saffron", "firelily", "fan.o", "boon.sf"] if s > 0.0 else ["lupin", "boon.vi", "flag", "fan.b"], Cd.rect2(x0 + 0.24, -12.46, x1 - 0.24, -10.9), 0.30, 0.34, {"drift": 2.0})
		for x: float in [14.6, 23.2]:
			var c2 := v2(s * x, -18.6)
			k.prism("tl.tq", Cd.ring(8, 1.5, c2, PI / 8), 0.0, 0.40, {"top": false, "bot": false})
			k.prism("cal", Cd.ring(8, 1.58, c2, PI / 8), 0.38, 0.46, {"top": false, "bot": true})
			k.band("cal", Cd.ring(8, 1.58, c2, PI / 8), Cd.ring(8, 1.30, c2, PI / 8), 0.46)
			k.flat("soil", Cd.ring(8, 1.34, c2, PI / 8), 0.38)
			k.sol_cyl(Vector3(c2.x, 0, c2.y), 1.45, 0.46)
			z.grow().put("willow" if x < 20.0 else "veil", Vector3(c2.x, 0.36, c2.y), INF, 0.62)
			z.grow().bed(["snow", "boon.tq", "lobelia"], Cd.ring(8, 1.2, c2, PI / 8), 0.38, 0.30)
	# eight strings of little flags from the towers to the terrace's edge: the wind says them
	for s: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(s * 11.0, 21.6, -9.2), Vector3(s * 26.6, 6.6, -22.6)], [Vector3(s * 23.6, 21.6, -9.2), Vector3(s * 26.6, 6.6, -22.6)], [Vector3(s * 9.0, 17.6, -11.4), Vector3(s * 4.36, 2.7, -37.7)]]:
			_flags(k, q[0], q[1], int(absf((q[0] as Vector3).x)))
	z.thing({"id": "gate.lake", "p": Vector3(0, 1.3, -37.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "gate.tongue", "p": Vector3(0, 0.3, -16.6), "kind": "look", "reach": 2.2})


## a string of flags from a to b, in five colours and a sag
static func _flags(k: Cd, a: Vector3, b: Vector3, seed_: int) -> void:
	var L := a.distance_to(b)
	var line := PackedVector3Array()
	var at := func(t: float) -> Vector3: return a.lerp(b, t) - Vector3(0, L * 0.09 * 4.0 * t * (1.0 - t), 0)
	for j in 25:
		line.append(at.call(j / 24.0))
	k.tube("sk.cr", line, 0.012, 4)
	var n := int(L / 0.62)
	var d := (b - a)
	d.y = 0.0
	d = d.normalized()
	for j in n:
		var p: Vector3 = at.call((j + 0.6) / (n + 0.2))
		var q: Vector3 = at.call((j + 1.3) / (n + 0.2))
		var ax := (q - p).normalized()
		var hue: String = ["bl", "wh", "cr", "gr", "go"][(j + seed_) % 5]
		var side := d.cross(Vector3.UP) * 0.10 * sin(j * 1.7)
		Parts.cloth(k, "fl." + hue, 0.40, 0.46, 1, 3, func(u: float, v: float) -> Vector3:
			return p + ax * u * 0.44 + (Vector3(0, -1, 0) * 0.46 + side) * v)


# ------------------------------------------------------------------ the front: a wall of dark red between two white towers, with a face on it
static func _front(z: Node3D, k: Cd) -> void:
	var a := v2(HALF, FACE_Z)
	var b := v2(-HALF, FACE_Z)
	var at := v2(0, -40)
	var op := {"s": HALF, "w": 5.0, "h": 8.0, "head": "persian", "n": 16, "orders": [[0.24, 0.10, "gilt"], [0.62, 0.34, "lq.cr"], [0.12, 0.26, "gilt"]], "rev": "lq.cr", "deep": 0.62}
	k.wall2(a, b, at, 0.0, 17.2, [op], [[0.0, 0.5, "cu.sl", 0.06], [0.5, 4.6, "reda"], [4.6, 4.74, "gilt", 0.06], [4.74, 15.2, "pt.ma"], [15.2, 15.34, "gilt", 0.07], [15.34, 16.7, "pt.nv"], [16.7, 16.84, "gilt", 0.07], [16.84, 17.2, "pt.ma"]], {"t": 0.6, "solid": true})
	var fr := Cd.wall_frame(a, b, at, 0.0)
	k.push(fr)
	k.frieze("ink.b", ["beware"], 0.0, HALF * 2.0, 16.02, 1.04, 0.012, {"gold": "gilt"})
	k.bx("cu.cm", -0.05, 17.18, -0.7, HALF * 2.0 + 0.05, 17.36, 0.16, 0.03)
	k.crest("gilt", PackedVector2Array([v2(0, -0.2), v2(HALF * 2.0, -0.2)]), 17.36, 0.62, 0.74, {"kind": "leaf", "t": 0.14})
	k.put(_face(k), Transform3D(Basis.IDENTITY, Vector3(HALF, 0, 0)))
	k.pop()
	# the block behind it, over the Throat
	for s: float in [-1.0, 1.0]:
		k.wall2(v2(s * HALF, FACE_Z), v2(s * HALF, -8.4), v2(s * 40.0, -9.6), 0.0, 17.2, [], [[0.0, 0.5, "cu.sl"], [0.5, 4.6, "reda"], [4.6, 17.2, "pt.ma"]], {"solid": false})
	k.wall2(v2(-HALF, -8.5), v2(HALF, -8.5), v2(0, 30), 12.4, 17.2, [], [[12.4, 17.2, "pt.wh"]], {"solid": false})
	k.flat("adobe", Cd.rect2(-HALF, FACE_Z, HALF, -8.5), 17.19)
	k.flat("adobe", Cd.rect2(-HALF, -8.55, HALF, 13.5), 12.5)
	for s: float in [-1.0, 1.0]:      # the ward rooms' own outside, over the court's wall and between it and the towers
		k.wall2(v2(s * HALF, 7.5), v2(s * HALF, 13.6), v2(s * 40.0, 10.0), 0.0, 12.52, [], [[0.0, 12.52, "pt.wh"]], {"solid": false})
	k.wall2(v2(-HALF, 13.6), v2(HALF, 13.6), v2(0, 40), 8.0, 12.52, [], [[8.0, 12.52, "pt.wh"]], {"solid": false})
	_hair(k)
	# the eyes, at night
	var beams: Array = []
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 2.35, 12.35, FACE_Z - 1.75)
		beams.append([z.spot(e, e + Vector3(s * 8.0, -9.0, -40.0), Color(1.0, 0.86, 0.60), 26.0, 90.0, 9.0, {"role": "eve", "fog": 3.0, "shadow": false}), e, s])
	var c := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		c["t"] = float(c["t"]) + dt
		for q: Array in beams:
			if q[0] is Node3D:
				var th := 0.55 * sin(float(c["t"]) * TAU / 24.0) + float(q[2]) * 0.10
				var d := Vector3(-sin(th), -0.20, -cos(th))
				(q[0] as Node3D).basis = Basis.looking_at(d, Vector3.UP))
	z.thing({"id": "gate.face", "p": Vector3(0, 2.4, -14.0), "kind": "look", "reach": 7.0})


## the face of glory, in the frame of its wall: its own middle at x 0, y from the ground, z out of the wall. Hammered in pieces and pinned on a frame, as
## great copper is: a skull, and on it brows, nose, cheeks, lips, horns, each its own sheet; the eyes are rock crystal in gilt sockets.
static func _face(k: Cd) -> String:
	var nm := "face_of_glory"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 400.0)
	var mid := v2(0.0, 12.1)
	var arch := Cd.grow(Cd.outline("persian", 5.0, 8.0, 18), 1.02, false)
	var hull := PackedVector2Array(arch)
	# the skull: rays from its middle, each to the edge of the face or to the lip of the mouth
	var TH := 112
	var R := PackedFloat32Array()
	for j in TH:
		var a := TAU * j / TH
		var d := v2(cos(a), sin(a))
		var far := 1.0 / sqrt(pow(d.x / 6.5, 2.0) + pow(d.y / (3.9 if d.y > 0.0 else 5.2), 2.0))
		for i in hull.size() - 1:
			var hit: Variant = Geometry2D.segment_intersects_segment(mid, mid + d * far, hull[i], hull[i + 1])
			if hit != null:
				far = minf(far, mid.distance_to(hit) - 0.02)
		R.append(far)
	var rows: Array = []
	for i in 25:
		var t := maxf(i / 24.0, 0.012)
		var row := PackedVector3Array()
		for j in TH + 1:
			var a := TAU * (j % TH) / TH
			var q := mid + v2(cos(a), sin(a)) * R[j % TH] * t
			row.append(Vector3(q.x, q.y, _skull(q, t)))
		rows.append(row)
	p.sheet("gbeat", rows, true, 1.0)
	var on := func(x: float, y: float, out := 0.0) -> Vector3:      # a point on the skull
		var q := v2(x, y)
		var d := q - mid
		var j := fposmod(d.angle(), TAU) / TAU * TH
		var far := lerpf(R[int(j) % TH], R[(int(j) + 1) % TH], fposmod(j, 1.0))
		return Vector3(x, y, _skull(q, clampf(d.length() / far, 0.012, 1.0)) + out)
	# the lips
	var lip := PackedVector3Array()
	for q in Cd.grow(Cd.outline("persian", 5.0, 8.0, 18), 0.98, false):
		if q.y > 3.6:
			lip.append(Vector3(q.x, q.y, 0.34 + 0.30 * smoothstep(5.0, 9.0, q.y)))
	var fat: Array = []
	for j in lip.size():
		fat.append(0.13 + 0.19 * smoothstep(3.6, 6.6, lip[j].y))
	p.tube("lq.cr", lip, fat, 14, true)
	for s: float in [-1.0, 1.0]:
		# the eyes
		var e := Vector3(s * 2.35, 12.35, 1.12)
		p.push(Transform3D(Basis(Vector3.UP, s * 0.16), e))
		p.lathe_z("gilt", Vector3(0, 0, -0.30), 1.12, 0.25, 44)
		for q: Array in [[1.10, 0.13, "gbeat"], [0.90, 0.07, "lq.cr"]]:
			var ring := PackedVector3Array()
			for j in 45:
				ring.append(Vector3(cos(TAU * j / 44.0) * q[0], sin(TAU * j / 44.0) * q[0], 0.02))
			p.tube(q[2], ring, q[1], 10)
		p.ball("opal", Vector3(0, 0, 0.0), 0.84, 36)
		p.lathe_z("win", Vector3(0, 0, 0.80), 0.44, 0.10, 32)
		p.lathe_z("lq.bk", Vector3(0, 0, 0.86), 0.21, 0.08, 26)
		p.lathe_z("mi", Vector3(-0.16, 0.17, 0.885), 0.075, 0.03, 14)
		# the upper lid
		var lid := PackedVector3Array()
		for j in 17:
			var a := lerpf(0.06, 0.94, j / 16.0) * PI
			lid.append(Vector3(cos(a) * 0.98, sin(a) * 0.80 + 0.06, 0.42 + 0.22 * sin(a)))
		p.tube("gz.tq", lid, _taper(17, 0.06, 0.20), 10, true)
		p.pop()
		# the brow, a wave that breaks in five tongues of flame
		var brow := PackedVector3Array()
		for j in 25:
			var t := j / 24.0
			var x := s * lerpf(0.55, 5.9, t)
			var y := 12.95 + 1.55 * sin(t * 2.5) - 0.35 * t
			brow.append(on.call(x, minf(y, 15.2), 0.16 + 0.34 * sin(PI * minf(t * 1.3, 1.0))))
		p.tube("gz.tq", brow, _taper(25, 0.10, 0.42), 14, true)
		for j in 6:
			var t := 0.16 + 0.155 * j
			var root: Vector3 = brow[int(t * 24.0)]
			_tongue_of(p, "gz.tq" if j % 2 == 0 else "gz.cr", root + Vector3(0, 0.12, 0.0), s * (0.15 + 0.16 * j), 1.05 + 0.32 * sin(PI * t), 0.24)
		# the cheek, and the whorl on it
		p.push(Transform3D(Basis(Vector3.UP, s * 0.35), on.call(s * 4.15, 9.7, -0.10)))
		p.ball("gbeat", Vector3.ZERO, 1.05, 32, 0.92)
		p.pop()
		_whorl(p, "gilt", on.call(s * 4.15, 9.7, 0.62), 0.92, s, 2.3, 0.10, 0.35 * s)
		# the moustache: two scrolls from under the nose, out over the cheek
		var must := PackedVector3Array()
		for j in 31:
			var t := j / 30.0
			must.append(on.call(s * (0.42 + 5.0 * t), 9.10 - 0.55 * sin(PI * t * 1.15) + 0.35 * t, 0.42 + 0.20 * sin(PI * t)))
		p.tube("lq.cr", must, _taper(31, 0.10, 0.30), 12, true)
		_whorl(p, "lq.cr", must[30] + Vector3(s * 0.32, 0.55, 0.02), 0.58, -s, 1.6, 0.15, 0.3 * s)
		# the fang, and the little one beside it
		_fang(p, Vector3(s * 3.02, 7.30, 0.62), 1.75, 0.24, -s)
		_fang(p, Vector3(s * 3.44, 6.05, 0.44), 0.85, 0.14, -s)
		# the horns, ringed with gold
		var horn := PackedVector3Array()
		for j in 23:
			var t := j / 22.0
			horn.append(Vector3(s * (4.35 + 2.6 * sin(t * 1.9)), 14.4 + 2.9 * t * t + 0.5 * t, 0.75 + 0.55 * sin(PI * t)))
		p.tube("lq.nv", horn, _fall(23, 0.40, 0.05), 14, true)
		for j in 6:
			var i := 2 + 3 * j
			p.tube("gilt", PackedVector3Array([horn[i], horn[i].lerp(horn[i + 1], 0.45)]), 0.43 - 0.052 * j, 14, true)
		# the ear, a shell of three turns with a ring in it
		_whorl(p, "gbeat", Vector3(s * 6.75, 11.5, 0.45), 1.15, s, 2.4, 0.26, 0.25 * s)
		var hoop := PackedVector3Array()
		for j in 29:
			hoop.append(Vector3(s * 6.95 + sin(TAU * j / 28.0) * 0.52, 9.75 - cos(TAU * j / 28.0) * 0.52, 0.55))
		p.tube("gilt", hoop, 0.07, 10)
		p.ball("sy.cr", Vector3(s * 6.95, 9.1, 0.55), 0.20, 18)
	# the nose: a ridge between the eyes, two great nostrils
	var ridge := PackedVector3Array()
	for j in 13:
		var t := j / 12.0
		ridge.append(Vector3(0.0, lerpf(13.5, 9.95, t), 1.18 + 0.85 * smoothstep(0.1, 1.0, t)))
	p.tube("gbeat", ridge, _taper(13, 0.26, 0.30), 16, true)
	p.ball("gbeat", Vector3(0, 9.92, 1.98), 0.62, 28, 0.86)
	for s: float in [-1.0, 1.0]:
		p.ball("gbeat", Vector3(s * 0.66, 9.86, 1.56), 0.52, 24, 0.90)
		p.push(Transform3D(Basis.looking_at(-Vector3(s * 0.35, -0.72, 0.62).normalized(), Vector3.UP), Vector3(s * 0.62, 9.60, 1.90)))
		p.lathe_z("lq.bk", Vector3(0, 0, 0.10), 0.22, 0.12, 20)
		p.pop()
	for j in 3:      # wrinkles over it
		var w := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			w.append(Vector3(lerpf(-0.75, 0.75, t) * (1.0 - 0.12 * j), 12.9 + 0.30 * j + 0.16 * sin(PI * t), 1.26 + 0.28 * sin(PI * t) - 0.05 * j))
		p.tube("gilt", w, _taper(13, 0.02, 0.075), 8, true)
	# on the brow the one stone everybody asks about
	p.lathe_z("gilt", Vector3(0, 14.75, 1.02), 0.78, 0.2, 40)
	p.ball("opal", Vector3(0, 14.75, 1.02), 0.56, 32, 1.1)
	for j in 12:
		var a := TAU * j / 12.0
		p.ball("sy.cr" if j % 2 == 0 else "sy.tq", Vector3(cos(a) * 0.70, 14.75 + sin(a) * 0.70, 1.05), 0.075, 12)
	# and round all of it, fire
	for j in 23:
		var a := lerpf(-0.10, PI + 0.10, j / 22.0)
		var root := Vector3(cos(a) * 6.9, 12.0 + sin(a) * 3.7, 0.12)
		_flame(p, ["lq.cr", "lq.or", "lq.go"][j % 3], root, a - PI * 0.5, 2.0 if j % 2 == 0 else 1.45)
	return nm


## how far the skull stands out of the wall at q; t: 0 its middle, 1 its edge
static func _skull(q: Vector2, t: float) -> float:
	var h := 0.10 + 1.05 * pow(maxf(1.0 - t * t, 0.0), 0.62)
	for s: float in [-1.0, 1.0]:
		h -= 0.42 * exp(-(pow(q.x - s * 2.35, 2.0) + pow(q.y - 12.35, 2.0)) / 1.3)
		h += 0.34 * exp(-(pow(q.x - s * 4.1, 2.0) + pow(q.y - 9.8, 2.0)) / 2.0)
	h += 0.42 * exp(-pow(q.x / 0.75, 2.0)) * smoothstep(8.8, 10.0, q.y) * (1.0 - smoothstep(13.0, 14.4, q.y))
	h += 0.055 * cos((q.y - 0.055 * q.x * q.x) * TAU / 0.52) * smoothstep(13.6, 14.4, q.y) * (1.0 - smoothstep(0.75, 0.98, t))
	return h


static func _taper(n: int, r0: float, r1: float) -> Array:
	var out: Array = []
	for j in n:
		out.append(lerpf(r0, r1, sin(PI * (j + 0.35) / (n - 0.3))))
	return out


static func _fall(n: int, r0: float, r1: float) -> Array:
	var out: Array = []
	for j in n:
		out.append(lerpf(r0, r1, pow(float(j) / (n - 1), 1.25)))
	return out


## a scroll that winds in on itself, r across at its mouth, `turns` round, w thick there
static func _whorl(p: Cd, key: String, c: Vector3, r: float, s: float, turns: float, w: float, yaw := 0.0) -> void:
	p.push(Transform3D(Basis(Vector3.UP, yaw), c))
	var line := PackedVector3Array()
	var n := int(turns * 20.0)
	for j in n + 1:
		var t := float(j) / n
		var a := s * (-0.6 + turns * TAU * t)
		var rr := r * pow(1.0 - t, 0.85) + 0.02
		line.append(Vector3(cos(a) * rr, sin(a) * rr, 0.42 * w * t * 6.0 * (1.0 - 0.4 * t)))
	p.tube(key, line, _fall(n + 1, w, w * 0.45), 10, true)
	p.ball(key, line[n], w * 0.85, 14)
	p.pop()


## a tongue of flame, round, that leans and comes to a point
static func _tongue_of(p: Cd, key: String, a: Vector3, lean: float, h: float, r: float) -> void:
	var line := PackedVector3Array()
	for j in 13:
		var t := j / 12.0
		line.append(a + Vector3(lean * h * t + 0.16 * h * sin(t * 4.6) * t, h * t, 0.10 * sin(PI * t)))
	p.tube(key, line, _fall(13, r, 0.012), 10, true)


## a flat tongue of flame with a gilt edge, for the halo
static func _flame(p: Cd, key: String, a: Vector3, turn: float, h: float) -> void:
	p.push(Transform3D(Basis(Vector3.BACK, turn), a))
	var l := PackedVector2Array()
	var r := PackedVector2Array()
	for j in 13:
		var t := j / 12.0
		var m := 0.17 * h * sin(t * 5.2) * t
		var w := 0.27 * h * (0.55 + 0.75 * sin(PI * minf(t * 1.25, 1.0))) * (1.0 - pow(t, 1.8)) + 0.004
		l.append(v2(m - w, h * t))
		r.append(v2(m + w, h * t))
	r.reverse()
	l.append_array(r)
	p.plate(key, l, 0.16, {"back": false})
	var line := PackedVector3Array()
	for q in l:
		line.append(Vector3(q.x, q.y, 0.16))
	line.append(line[0])
	p.tube("gilt", line, 0.034, 7)
	p.pop()


static func _fang(p: Cd, a: Vector3, h: float, r: float, s: float) -> void:
	var line := PackedVector3Array()
	for j in 11:
		var t := j / 10.0
		line.append(a + Vector3(s * 0.34 * h * t * t, -h * t, 0.20 * sin(PI * t)))
	p.tube("cal", line, _fall(11, r, 0.015), 14, true)
	p.tube("gilt", PackedVector3Array([a + Vector3(0, 0.05, 0), a + Vector3(0, -0.10, 0.01)]), r * 1.18, 14, true)


## his floating hair: silk on seventeen gilt staves, eight metres of it to a stave, and all of it goes with the wind
static func _hair(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1816
	for j in 17:
		var t := (j - 8.0) / 8.0
		var a := t * 0.98
		var foot := Vector3(-t * 6.9, 17.3, FACE_Z + 0.32)
		var len_ := 4.6 - 1.3 * absf(t)
		var head := foot + Vector3(-sin(a) * len_, cos(a) * len_, -0.5)
		k.tube("gilt", PackedVector3Array([foot, foot.lerp(head, 0.5), head]), 0.045, 8, true)
		k.ball("gilt", head, 0.12, 12, 1.3)
		var d := (head - foot).normalized()
		var hue: String = ["cr", "or", "sf", "ma", "go"][j % 5]
		var L := rng.randf_range(6.4, 9.6)
		var w := rng.randf_range(0.85, 1.35)
		var ph := rng.randf_range(0.0, TAU)
		var up := rng.randf_range(-0.05, 0.22)
		Parts.cloth(k, "fl." + hue, w, L, 4, 30, func(u: float, v: float) -> Vector3:
			var x := L * v * (1.0 - 0.08 * v)      # (the wind is from the west, and off the lake a little)
			var y := L * (up * v - 0.20 * v * v) + 0.42 * sin(ph + v * 7.4) * v
			var zz := 0.55 * sin(ph * 1.7 + v * 6.1) * v + 0.9 * v
			var half := w * (1.0 - 0.62 * v) * (0.5 - u)
			if v > 0.94:      # (it ends in two points)
				x -= L * 0.05 * (1.0 - absf(u - 0.5) * 2.0)
			return head - d * (0.10 + (0.5) * w) + Vector3(x, y, zz) + Vector3(-d.x * 0.25, 1.0, 0.0) * half)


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
	# the portcullis, drawn up: bars of iron behind the arch's head, a white point on every one
	for j in 11:
		var x := -2.2 + 0.44 * j
		var y: float = head.call(x)
		var h := 1.55 if j in [2, 8] else (0.95 if j % 2 == 0 else 0.72)
		k.tube("iron", PackedVector3Array([Vector3(x, y - 0.35, zt), Vector3(x, y + 0.4, zt)]), 0.052, 8)
		k.tube("gilt", PackedVector3Array([Vector3(x, y - 0.42, zt), Vector3(x, y - 0.30, zt)]), 0.098, 12, true)
		k.lathe_at("cal", v2(x, zt), PackedVector2Array([v2(0.004, y - 0.40 - h), v2(0.055, y - 0.40 - h * 0.62), v2(0.085, y - 0.40 - h * 0.25), v2(0.090, y - 0.40)]), 14)
	for yy: float in [7.2]:
		var x := 0.0
		for j in 60:
			if float(head.call(0.04 * j)) > yy + 0.02:
				x = 0.04 * j
		if x > 0.1:
			k.bx("iron", -x, yy - 0.05, zt - 0.075, x, yy + 0.05, zt - 0.03, 0.01)
	# the lower ones: posts of white stone on either hand, where a cart's hub would strike
	for s: float in [-1.0, 1.0]:
		for q: Array in [[3.05, -11.35, 1.15, 0.24], [3.85, -11.55, 0.85, 0.20], [4.55, -11.45, 0.65, 0.17]]:
			var c := v2(s * float(q[0]), q[1])
			k.lathe_at("cu.sl", c, PackedVector2Array([v2(float(q[3]) * 1.35, 0.0), v2(float(q[3]) * 1.35, 0.10), v2(float(q[3]) * 1.1, 0.14)]), 20)
			k.lathe_at("cal", c, PackedVector2Array([v2(q[3], 0.12), v2(float(q[3]) * 1.02, float(q[2]) * 0.35), v2(float(q[3]) * 0.72, float(q[2]) * 0.72), v2(float(q[3]) * 0.28, float(q[2]) * 0.95), v2(0.0, q[2])]), 20)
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
	var hatch := {"x": 0.0, "y": 0.98, "w": 1.5, "h": 1.35, "head": "persian", "orders": [[0.05, -0.02, "gilt"], [0.16, 0.05, "lq.bk"]], "rev": "lq.cr", "deep": 0.62}
	hatch["x"] = 5.90 - 1.70      # (the wall's middle is at z 1.7; the east wall's frame runs with z)
	var arch := {"head": "persian", "n": 12, "orders": [[0.10, -0.05, "gilt"], [0.22, 0.05, "lq.bk"], [0.06, 0.07, "gilt"]], "rev": "gbeat"}
	Rooms.walls(z, r, {"bands": [[0.0, 0.16, "blk", 0.03], [0.16, 1.18, "lq.bk"], [1.18, 1.24, "gilt", 0.03], [1.24, 11.0, "lq.cr"]],
		"at": {"gate.wheel_w": arch, "gate.wheel_e": arch, "gate.terrace": {"head": "persian", "n": 16, "orders": [[0.12, 0.06, "gilt"]], "rev": "lq.cr", "deep": 0.02}, "court.yard": {"head": "persian", "n": 16, "orders": [[0.12, 0.06, "gilt"]], "rev": "lq.cr", "deep": 0.62}}},
		{"h": 10.2, "more": {1: [hatch]}})
	# its floor: dark, and the tongue down the middle of it
	var tongue := Cd.rect2(-1.55, FACE_Z, 1.55, 14.4)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-4.0, FACE_Z, 4.0, 14.4), [Cd.rect2(-1.77, FACE_Z - 0.1, 1.77, 14.5)]):
		k.flat("wetr", q, 0.0)
	for s: float in [-1.0, 1.0]:
		k.flat("gilt", Cd.rect2(minf(s * 1.77, s * 1.55), FACE_Z, maxf(s * 1.77, s * 1.55), 14.4), 0.0)
	for q: PackedVector2Array in Rooms.cut(tongue, [Cd.rect2(-0.035, -20.0, 0.035, 20.0)]):
		k.flat("mb.cr", q, 0.0)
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
	k.sheet("lq.cr", rows, false, _sg_down(rows))
	for f: PackedVector3Array in [foot_w, foot_e]:      # the ledge it stands on
		var s := signf(f[0].x)
		for j in f.size() - 1:
			k.quad("lq.cr", Vector3(s * 4.0, f[j].y, f[j].z), Vector3(s * 4.0, f[j + 1].y, f[j + 1].z), f[j + 1], f[j], Vector3.DOWN)
		k.tube("gilt", f, 0.035, 8)
	for i in range(3, rows[0].size() - 3, 3):      # gold lines that swell and sink with it
		var line := PackedVector3Array()
		for row: PackedVector3Array in rows:
			line.append(row[i] - Vector3(0, 0.004, 0))
		k.tube("gilt", line, 0.012, 5)
	for zz: float in RIBS:
		_rib(k, zz)
	# at the lake's end the one red lamp, long as a tongue of fire
	k.put(Parts.glass_lamp(k, 1.6, 3.4, "g.rose", "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 9.1, -4.72)))
	z.omni(Vector3(0, 6.3, -4.72), Color(1.0, 0.24, 0.14), 4.5, 10.0, {"shadow": true, "gi": 1.2})
	for zz: float in [5.9, 11.8]:
		k.put(Parts.glass_lamp(k, 2.2, 1.7, "g.ember", "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 9.2, zz)))
		z.omni(Vector3(0, 6.6, zz), Color(1.0, 0.42, 0.20), 2.6, 8.5, {"gi": 1.0})
	# the light of the wheels: gold from the left hand, silver from the right
	for s: float in [-1.0, 1.0]:
		z.area(Vector3(s * 9.6, 2.5, -1.0), Vector3(-s, 0.05, 0), 2.6, 4.4, Color(1.0, 0.74, 0.36) if s < 0.0 else Color(0.72, 0.86, 1.0), 2.6, 12.0, {"role": "day", "shadow": true})
	z.area(Vector3(0, 4.0, -10.4), Vector3(0, -0.1, 1), 4.6, 7.4, DAY, 0.9, 14.0, {"role": "day"})
	z.area(Vector3(0, 4.0, 14.2), Vector3(0, -0.1, -1), 4.6, 7.4, DAY, 0.9, 14.0, {"role": "day"})
	z.probe(Vector3(0, 5.0, 1.7), Vector3(8.4, 10.6, 25.0), {"box": true, "interior": true, "ambc": Color(1.0, 0.45, 0.32), "ambe": 0.10, "off": Vector3(0, -2.4, 0), "shadow": true})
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
		for q: Array in [["lq.nv", 0.40, 0.10], ["gilt", 0.13, 0.17]]:
			var pts := PackedVector3Array()
			var ns := PackedVector3Array()
			for i in l.size():
				pts.append(Vector3(l[i].x, l[i].y, 0.0))
				ns.append(Cd.on_vault(l, l[i].x)[1])
			p.strap(q[0], pts, ns, q[1], q[2])
		for s: float in [-1.0, 1.0]:
			p.bx("lq.nv", s * 3.74 - 0.26, 0.34, -0.20, s * 3.74 + 0.26, SPRING, 0.20, 0.03, "tb")
			p.bx("gilt", s * 3.72 - 0.30, SPRING - 0.16, -0.24, s * 3.72 + 0.30, SPRING + 0.06, 0.24, 0.03)
			p.bx("gilt", s * 3.72 - 0.29, 0.34, -0.23, s * 3.72 + 0.29, 0.42, 0.23, 0.02)
			p.bx("blk", s * 3.72 - 0.30, 0.0, -0.24, s * 3.72 + 0.30, 0.35, 0.24, 0.02, "b")
			p.sol_box(s * 3.74 - 0.27, 0.0, -0.21, s * 3.74 + 0.27, SPRING, 0.21)
			for j in 4:      # an eye on each, of the wheel's colour
				var y := 1.55 + 0.98 * j
				p.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * 3.475, y, 0)))
				p.lathe_z("gilt", Vector3(0, 0, 0.02), 0.115, 0.04, 22)
				p.lathe_z("sy." + str(["tq", "go", "cr", "vi"][j]), Vector3(0, 0, 0.035), 0.075, 0.03, 18)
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
	var win := {0: slots.call(-e * SHIFT), 2: slots.call(e * SHIFT)}
	win[3 if warm else 1] = slots.call(0.0)
	var hue := "cr" if warm else "bl"
	var arch := {"head": "persian", "n": 12, "orders": [[0.10, -0.05, metal], [0.34, 0.05, "tl.go" if warm else "tl.tq"], [0.06, 0.07, metal]], "rev": metal if warm else "silv"}
	var r := Rooms.dress(z, rid, {
		"bands": [[0.0, 0.16, "cu.sl", 0.03], [0.16, 0.62, "poly"], [0.62, 0.70, metal, 0.03], [0.70, 1.62, "pt." + hue], [1.62, 1.70, metal, 0.03], [1.70, 21.2, "pt.wh"]],
		"at": {"gate.passage": arch}, "wall_h": 20.4,
		"ceil": {"k": "beams", "beam": "lq." + hue, "bracket": "lq.nv", "gold": metal, "gap": 1.9, "board": "nstar", "h": 0.36, "w": 0.28}}, {"win": win})
	var c: Vector2 = r["c"]
	k.sol_floor(r["poly"], 0.0)
	# the floor: rings about the wheel; the third is dished by feet
	var rings := [[6.75, 5.9, "cu.sl"], [5.9, 5.75, "brass"], [5.75, 4.9, "cu.cm"], [4.9, 3.55, "reda" if warm else "cu.gy"], [3.55, 3.4, "brass"], [3.4, 0.0, "blk"]]
	for q: PackedVector2Array in Rooms.cut(r["poly"], [Cd.ring(72, 6.7, c)]):
		k.flat("cu.sl", q, 0.0)
	for q: Array in rings:
		if float(q[1]) > 0.0:
			k.band(q[2], Cd.ring(72, minf(float(q[0]), 6.7), c), Cd.ring(72, q[1], c), 0.0)
		else:
			k.flat(q[2], Cd.ring(72, q[0], c), 0.0)
	# small wheels along the walls, eight colours of them, for hands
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
			z.omni(p + Vector3(-s * 0.3, 1.9, -t * 0.3), WARM if warm else Color(0.70, 0.86, 1.0), 1.6, 8.0, {"gi": 1.0})
	# what comes in by the slots
	for j: int in win:
		var L: Dictionary = r["walls"][j]
		var fr: Transform3D = L["fr"]
		for q in 3:
			var at := fr * Vector3(float((win[j][q] as Dictionary)["x"]) + float(L["L"]) * 0.5, SLOT[1] + SLOT[2] * 0.5, -0.5)
			z.area(at, fr.basis.z, SLOT[0] * 0.9, SLOT[2] * 0.92, DAY, 0.55, 14.0, {"role": "day", "gi": 1.0})
	z.probe(Rooms.p3(r, 0, 10.2, 0), Vector3(14.2, 21.4, 14.2), {"box": true, "interior": true, "ambc": Color(1.0, 0.82, 0.56) if warm else Color(0.66, 0.80, 1.0), "ambe": 0.16, "off": Vector3(4.6, -7.4, 4.6)})
	# from without: water-white, leaning in, the slots cut through a metre and a half of it
	var x0 := minf(e * HALF, e * 25.35)
	var x1 := maxf(e * HALF, e * 25.35)
	var poly := Cd.rect2(x0, -9.4, x1, 7.9)
	var off := e * (absf(c.x) + SHIFT - (HALF + 25.35) * 0.5)
	var cut := func(turn: float, shift: float) -> Array:
		var out: Array = []
		for j in 3:
			out.append({"x": turn * (-4.1 + 4.1 * j) + shift, "y": SLOT[1] - 0.02, "w": float(SLOT[0]) + 0.05, "h": float(SLOT[2]) + 0.04, "head": "persian", "orders": [[0.22, 0.05, "lq.bk"], [0.07, 0.08, metal]], "rev": "pt.wh", "deep": 1.0})
		return out
	var st := {"lean": LEAN, "foot": [["poly", 1.9, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma" if warm else "pt.nv", "h": 1.25, "disc": 3.1}, "cap": "cu.bk", "crest": "", "bands": [[-0.62, -0.30, "pt." + hue, 0.03]]}
	var ops := {0: cut.call(1.0, -off), 2: cut.call(1.0, off)}      # (north: its frame runs from east to west)
	ops[3 if warm else 1] = cut.call(1.0, 0.0)
	var side := 1 if warm else 3      # (the side that stands on the gate's middle: upright, and drawn from its roof up)
	Shell.block(z, poly, 0.0, TOP, st, ops, {"roof": "adobe", "gold": metal, "skip": [side], "t": 0.7, "solid": false, "behind": false})
	var up := st.duplicate()
	up["lean"] = 0.0
	up["foot"] = []
	Shell.wall(z, v2(e * HALF, -9.4 + LEAN * 12.4), v2(e * HALF, 7.9 - LEAN * 12.4), v2(0, -1), 12.4, TOP, up, [], {"ends": [false, false], "solid": false})
	for q: Array in [[Cd.rect2(x0, -9.4, x1, -7.55)], [Cd.rect2(x0, 6.05, x1, 7.9)]]:
		var b: PackedVector2Array = q[0]
		k.sol_box(b[0].x, 0.0, b[0].y, b[2].x, 6.0, b[2].y)
	k.sol_box(e * 24.05 if e > 0.0 else x0, 0.0, -9.4, x1 if e > 0.0 else -24.05, 6.0, 7.9)
	_crown(k, c, metal, warm)
	z.thing({"id": rid.replace("_", "."), "p": Rooms.p3(r, -e * 3.0, 1.2, 0.0), "kind": "use", "act": "Push", "reach": 2.6})


## small prayer wheels on a rail, from x a to b of wall j
static func _handwheels(z: Node3D, k: Cd, r: Dictionary, j: int, a: float, b: float, metal: String) -> void:
	var part := "handwheel_" + metal
	if not k.has_part(part):
		for hue: String in EIGHT:
			var p := k.piece(part + "_" + hue, 45.0)
			p.lathe("lq." + hue, PackedVector2Array([v2(0.0, 0.0), v2(0.135, 0.0), v2(0.145, 0.03), v2(0.145, 0.47), v2(0.135, 0.50), v2(0.0, 0.50)]), 14)
			for y: float in [0.05, 0.25, 0.45]:
				p.lathe(metal, PackedVector2Array([v2(0.146, y - 0.018), v2(0.156, y), v2(0.146, y + 0.018)]), 14)
			p.tube("iron", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, 0.60, 0)]), 0.012, 6)
			p.ball("beam", Vector3(0.0, -0.10, 0.0), 0.035, 8)
		k.piece(part)
	Sets.on(z, r, j, func(_L: float) -> void:
		k.bx("lq.nv", a, 0.98, 0.02, b, 1.06, 0.40, 0.015)
		k.bx("lq.nv", a, 1.72, 0.02, b, 1.80, 0.40, 0.015)
		k.bx(metal, a, 1.80, 0.02, b, 1.83, 0.44, 0.01)
		var n := int((b - a) / 0.42)
		for i in n:
			k.put(part + "_" + str(EIGHT[(i + j * 3) % 8]), Transform3D(Basis.IDENTITY, Vector3(a + (b - a) * (i + 0.5) / n, 1.14, 0.22)))
		k.sol_box(a, 0.9, 0.0, b, 1.9, 0.42))


## what stands on a tower's head: a drum of gilt lattice in the eight colours, and over it a roof like a hat
static func _crown(k: Cd, c: Vector2, metal: String, warm: bool) -> void:
	var y := TOP + 0.3
	k.lathe_at("cu.cm", c, PackedVector2Array([v2(5.0, y - 0.4), v2(5.0, y + 0.35), v2(4.7, y + 0.42), v2(4.3, y + 0.42)]), 48)
	for j in 16:
		var a := TAU * (j + 0.5) / 16.0
		k.put(k.column("twist", 3.6, 0.13, {"key": "lq." + str(EIGHT[j % 8]), "gold": metal, "name": "gate%d" % (j % 8)}), Transform3D(Basis.IDENTITY, Vector3(c.x + cos(a) * 4.3, y + 0.42, c.y + sin(a) * 4.3)))
	k.lathe_at("cu.sl", c, PackedVector2Array([v2(4.6, y + 0.42), v2(0.0, y + 0.42)]), 48)
	k.lathe_at("lq.cr" if warm else "lq.nv", c, PackedVector2Array([v2(0.0, y + 4.0), v2(4.7, y + 4.0), v2(5.3, y + 4.12), v2(5.3, y + 4.34), v2(4.9, y + 4.5)]), 48)
	k.lathe_at(metal, c, PackedVector2Array([v2(5.32, y + 4.16), v2(5.40, y + 4.23), v2(5.32, y + 4.30)]), 48)
	k.dome(["gz.go", "gz.sf", "gz.cr", "gz.sf"] if warm else ["gz.tq", "gz.bl", "gz.vi", "gz.bl"], Vector3(c.x, y + 4.5, c.y), Cd.dome_prof("persian", 4.7, 5.2, 16), 32, {"per": 1})
	k.put(Parts.finial(k, 3.0, metal, true), Transform3D(Basis.IDENTITY, Vector3(c.x, y + 9.6, c.y)))
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.put(Shell.banner(k, metal), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.35), Vector3(c.x + s * 7.0, TOP + 0.5, c.y + t * 6.4)))


# ------------------------------------------------------------------ the great wheels
static func _wheel(z: Node3D, k: Cd, e: float) -> void:
	var warm := e < 0.0
	var c := v2(e * 17.25, -0.75)
	var metal := "gilt" if warm else "silv"
	var skin := "gbeat" if warm else "silv"
	var hue := "cr" if warm else "bl"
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
	q.lathe("wd." + hue, PackedVector2Array([v2(0.0, y0), v2(R - 0.06, y0)]), 72)
	q.lathe(skin, PackedVector2Array([v2(R - 0.06, y0), v2(R + 0.06, y0 + 0.10), v2(R + 0.06, y0 + 0.40), v2(R, y0 + 0.46), v2(R, y0 + H - 0.46), v2(R + 0.06, y0 + H - 0.40), v2(R + 0.06, y0 + H - 0.10), v2(R - 0.06, y0 + H)]), 72)
	q.lathe("lq." + hue, PackedVector2Array([v2(R - 0.06, y0 + H), v2(R - 0.5, y0 + H + 0.35), v2(1.2, y0 + H + 0.75), v2(0.3, y0 + H + 1.5), v2(0.12, y0 + H + 1.7)]), 72)
	q.tube("iron", PackedVector3Array([Vector3(0, 1.0, 0), Vector3(0, y0 + 0.1, 0)]), 0.12, 12)
	var ids := ["xanadu", "decree", "alph", "circle", "miles"] if warm else ["vision", "loud", "revive", "damsel", "paradise"]
	for j in 5:      # five rings of the Song, a coloured band under each
		var y := y0 + 1.15 + 2.42 * j
		q.lathe("lq." + hue, PackedVector2Array([v2(R + 0.002, y - 0.34), v2(R + 0.022, y - 0.32), v2(R + 0.022, y - 0.16), v2(R + 0.002, y - 0.14)]), 72)
		q.lathe("lq." + hue, PackedVector2Array([v2(R + 0.002, y + 1.30), v2(R + 0.022, y + 1.32), v2(R + 0.022, y + 1.48), v2(R + 0.002, y + 1.50)]), 72)
		Talar._letters(q, ids[j], R + 0.010, y, 1.18)
		if j < 4:
			for i in 28:
				var a := TAU * i / 28.0
				q.ball("sy." + str(EIGHT[i % 8]), Vector3(cos(a) * (R + 0.02), y + 1.79, sin(a) * (R + 0.02)), 0.085, 10)
	# a skirt of silk, and the bars that are pushed
	Parts.cloth(q, "sk." + hue, 1.0, 0.5, 144, 3, func(u: float, v: float) -> Vector3:
		var a := -TAU * u
		var rr := R + 0.05 + 0.05 * v * sin(u * TAU * 48.0)
		return Vector3(cos(a) * rr, y0 + 0.08 - 0.52 * v, sin(a) * rr), false, true)
	var rail := PackedVector3Array()
	for j in 49:
		rail.append(Vector3(cos(TAU * j / 48.0) * (R + 0.46), 1.08, sin(TAU * j / 48.0) * (R + 0.46)))
	q.tube("brass", rail, 0.032, 10)
	for j in 16:
		var a := TAU * j / 16.0
		var d := Vector3(cos(a), 0, sin(a))
		q.tube("brass", PackedVector3Array([d * (R - 0.4) + Vector3(0, y0 + 0.02, 0), d * (R + 0.2) + Vector3(0, 1.30, 0), d * (R + 0.46) + Vector3(0, 1.08, 0)]), 0.024, 8)
	# over it a parasol hung with little mirrors: they throw the sun about
	q.lathe("sk.go" if warm else "sk.wh", PackedVector2Array([v2(1.95, y0 + H + 1.55), v2(1.2, y0 + H + 2.0), v2(0.10, y0 + H + 2.35)]), 32)
	q.lathe("sk.go" if warm else "sk.wh", PackedVector2Array([v2(0.10, y0 + H + 2.33), v2(1.2, y0 + H + 1.98), v2(1.95, y0 + H + 1.53)]), 32)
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
	# gold thrown back off it on the white walls
	z.omni(Vector3(c.x, 8.0, c.y - 4.6), Color(1.0, 0.72, 0.32) if warm else Color(0.62, 0.80, 1.0), 2.2, 11.0, {"role": "day", "gi": 1.0})


# ------------------------------------------------------------------ the court's side: the same face, asleep
static func _court_side(z: Node3D, k: Cd) -> void:
	var a := v2(-5.6, 14.4)
	var b := v2(5.6, 14.4)
	var op := {"s": 5.6, "w": 5.0, "h": 8.0, "head": "persian", "n": 16, "orders": [[0.20, -0.06, "cal"], [0.55, 0.03, "tl.cr"], [0.09, 0.07, "gilt"], [0.26, 0.02, "tl.go"], [0.06, 0.05, "gilt"]], "rev": "lq.cr", "deep": 0.62}
	k.wall2(a, b, v2(0, 40), 0.0, 13.4, [op], [[0.0, 0.46, "cu.sl", 0.05], [0.46, 9.6, "kash"], [9.6, 9.76, "gilt", 0.06], [9.76, 12.6, "pt.nv"], [12.6, 12.76, "gilt", 0.06], [12.76, 13.4, "mtur"]], {"t": 0.6, "solid": true})
	var fr := Cd.wall_frame(a, b, v2(0, 40), 0.0)
	k.push(fr)
	for x: float in [0.0, 11.2]:
		k.quad("kash", Vector3(x, 0, 0), Vector3(x, 0, -1.0), Vector3(x, 13.4, -1.0), Vector3(x, 13.4, 0), Vector3(-1.0 if x == 0.0 else 1.0, 0, 0))
	k.bx("cal", -0.04, 13.38, -1.0, 11.24, 13.56, 0.12, 0.03)
	k.crest("cal", PackedVector2Array([v2(0, -0.4), v2(11.2, -0.4)]), 13.56, 0.62, 0.74, {"kind": "step", "t": 0.3})
	k.put(_sleeper(k), Transform3D(Basis.IDENTITY, Vector3(5.6, 11.15, 0.0)))
	for s: float in [-1.0, 1.0]:      # stars about it
		for q: Array in [[3.1, 0.9, 0.22], [3.9, -0.4, 0.14], [4.7, 0.5, 0.26], [2.5, -0.9, 0.12]]:
			k.put(_star(k), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(q[2])), Vector3(5.6 + s * float(q[0]), 11.15 + float(q[1]), 0.02)))
	k.pop()
	k.wall2(v2(-5.6, 13.4), v2(5.6, 13.4), v2(0, -30), 12.4, 13.5, [], [[12.4, 13.5, "pt.wh"]], {"solid": false})
	z.thing({"id": "gate.sleeper", "p": Vector3(0, 2.2, 15.6), "kind": "look", "reach": 5.0})


static func _star(k: Cd) -> String:
	var nm := "goldstar"
	if not k.has_part(nm):
		var p := k.piece(nm, 90.0)
		var l := PackedVector2Array()
		for j in 16:
			var a := TAU * j / 16.0
			l.append(v2(cos(a), sin(a)) * (1.0 if j % 2 == 0 else 0.42))
		p.plate("gilt", l, 0.12)
	return nm


## a round gilt face with its eyes shut, 2.6 m across
static func _sleeper(k: Cd) -> String:
	var nm := "sleeper"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 200.0)
	var rows: Array = []
	for i in 21:
		var t := maxf(i / 20.0, 0.015)
		var row := PackedVector3Array()
		for j in 65:
			var a := TAU * (j % 64) / 64.0
			var x := cos(a) * t
			var y := sin(a) * t
			var h := 0.04 + 0.46 * sqrt(maxf(1.0 - t * t, 0.0))
			for s: float in [-1.0, 1.0]:
				h += 0.085 * exp(-(pow((x - s * 0.40) / 0.21, 2.0) + pow((y - 0.10) / 0.12, 2.0)))      # lids
				h += 0.050 * exp(-(pow((x - s * 0.46) / 0.24, 2.0) + pow((y + 0.30) / 0.20, 2.0)))      # cheeks
			h += 0.16 * exp(-pow(x / 0.085, 2.0)) * smoothstep(-0.26, -0.12, y) * (1.0 - smoothstep(0.05, 0.45, y))      # nose
			row.append(Vector3(x * 1.3, y * 1.3, h))
		rows.append(row)
	p.sheet("gbeat", rows, true, -1.0)      # (its rings run outward from the middle)
	for s: float in [-1.0, 1.0]:
		var lash := PackedVector3Array()
		var brow := PackedVector3Array()
		for j in 13:
			var t := j / 12.0
			lash.append(Vector3(s * lerpf(0.26, 0.80, t), 0.055 - 0.085 * sin(PI * t), 0.52 - 0.10 * t))
			brow.append(Vector3(s * lerpf(0.16, 0.86, t), 0.40 + 0.13 * sin(PI * t * 0.8), 0.50 - 0.12 * t))
		p.tube("lq.nv", lash, 0.018, 7, true)
		p.tube("gz.tq", brow, _taper(13, 0.012, 0.035), 8, true)
	for q: Array in [[0.0, 0.055], [0.055, 0.045]]:      # a mouth that knows something
		var m := PackedVector3Array()
		for j in 13:
			var t := j / 12.0 * 2.0 - 1.0
			m.append(Vector3(t * 0.30, -0.56 - float(q[0]) + 0.05 * t * t, 0.47 - 0.05 * t * t))
		p.tube("lq.cr", m, _taper(13, 0.01, q[1]), 8, true)
	var rim := PackedVector3Array()
	for j in 49:
		rim.append(Vector3(cos(TAU * j / 48.0) * 1.32, sin(TAU * j / 48.0) * 1.32, 0.05))
	p.tube("gilt", rim, 0.06, 10)
	for j in 24:      # its rays, straight and waved by turns, are down
		var a := TAU * j / 24.0
		p.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		p.plate("gilt" if j % 2 == 0 else "lq.or", PackedVector2Array([v2(-0.10, 1.34), v2(0.10, 1.34), v2(0.0, 1.62 if j % 2 == 0 else 1.52)]), 0.05)
		p.pop()
	return nm


# ------------------------------------------------------------------ the watch room
static func _watch(z: Node3D, k: Cd) -> void:
	var r := Rooms.dress(z, "gate.ward_w", {
		"floor": {"key": "plank"}, "bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 1.45, "pt.bk"], [1.45, 1.51, "pt.cr", 0.02], [1.51, 9.0, "ad.oc"]],
		"wall_h": 3.7, "ceil": {"k": "beams", "beam": "beam", "bracket": "lq.cr", "gold": "lq.go", "gap": 1.2, "board": "plank", "h": 0.24, "w": 0.18}})
	k.sol_floor(r["poly"], 0.0)
	# the windlass of the portcullis: a drum of oak, two wheels as tall as a man, its chain going up through the boards
	var c := Rooms.p3(r, 0.0, 0.0, -3.7)
	for s: float in [-1.0, 1.0]:
		k.bx("beam", c.x + s * 1.15 - 0.10, 0.0, c.z - 0.16, c.x + s * 1.15 + 0.10, 1.75, c.z + 0.16, 0.02, "b")
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(c.x + s * 1.36, 1.22, c.z)))
		k.put(k.wheel_part("lq.cr", 8, 0.07), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.88), Vector3.ZERO))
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
	Rooms.furnish(z, r, [["xanadu_common_table", 0.55, 0.8, 90.0], ["xanadu_common_stool", -0.55, 0.4, 20.0], ["xanadu_common_stool", -0.5, 1.3, 70.0], ["xanadu_common_weapon_rack", 1.75, -1.4, -90.0],
		["xanadu_common_hearth", 0.0, 4.35, 180.0], ["xanadu_common_bench", -1.75, 2.6, 90.0], ["xanadu_common_chest", 1.6, 3.2, -90.0], ["xanadu_common_alarm_gong", -1.2, -1.2, 60.0, 0.0, 0.8]])
	k.put(Craft.die(k, 0.05, "cal"), Transform3D(Basis(Vector3.UP, 0.4), Rooms.p3(r, 0.45, 0.83, 0.62)))
	k.put(Craft.die(k, 0.05, "cal"), Transform3D(Basis(Vector3.UP, 1.1), Rooms.p3(r, 0.58, 0.83, 0.75)))
	Sets.tray(z, r, 0.6, 1.3, ["bread", "nuts"], {"r": 0.24, "h": 0.80, "key": "copp"})
	Sets.hung(z, r, "glass", 0.4, 0.8, 3.7, 1.35, 2.2, 7.0, {"glow": "g.ember", "shadow": true, "col": Color(1.0, 0.60, 0.32)})
	z.omni(Rooms.p3(r, 0.0, 0.7, 3.6), Color(1.0, 0.40, 0.15), 2.0, 5.0, {"gi": 1.0})
	z.probe(Rooms.p3(r, 0, 1.9, 0), Vector3(4.6, 4.2, 10.0), {"box": true, "interior": true, "ambc": Color(0.90, 0.56, 0.36), "ambe": 0.18, "off": Vector3(0, -0.3, 1.4)})
	z.thing({"id": "gate.windlass", "p": Rooms.p3(r, 0.0, 1.2, -2.7), "kind": "use"})
	z.thing({"id": "gate.horns", "p": Rooms.p3(r, -1.7, 1.9, 0.8), "kind": "use"})


# ------------------------------------------------------------------ the book of names
static func _names(z: Node3D, k: Cd) -> void:
	var hatch := {"x": 0.0, "y": 0.98, "w": 1.5, "h": 1.35, "head": "persian", "orders": [[0.05, -0.02, "gilt"], [0.14, 0.04, "lq.cr"]], "rev": "lq.cr", "deep": 0.60}
	hatch["x"] = 8.0 - 5.90      # (the west wall's frame runs against z; its middle is at z 8)
	var r := Rooms.dress(z, "gate.ward_e", {
		"floor": {"key": "plank"}, "bands": [[0.0, 0.14, "cu.sl", 0.02], [0.14, 9.0, "pt.gr"]],
		"wall_h": 3.7, "ceil": {"k": "beams", "beam": "beam", "bracket": "lq.go", "gold": "lq.go", "gap": 1.2, "board": "nstar", "h": 0.24, "w": 0.18}}, {"more": {3: [hatch]}})
	k.sol_floor(r["poly"], 0.0)
	# the counter in the hatch, and the book on it, a metre broad: whoever goes in is in it
	k.bx("maho", 4.05, 0.94, 5.05, 5.75, 1.00, 6.75, 0.015)
	k.sb("maho", 5.2, 0.0, 5.05, 5.7, 0.95, 6.75, 0.02, "tb")
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, 0.16), Vector3(5.42, 1.06, 5.9)))
	for s: float in [-1.0, 1.0]:
		k.bx("vt.cr", minf(0.0, s * 0.52), -0.012, -0.34, maxf(0.0, s * 0.52), 0.0, 0.34, 0.004)
		k.bx("page.a", minf(0.012 * s, s * 0.49), 0.0, -0.31, maxf(0.012 * s, s * 0.49), 0.055, 0.31, 0.012, "b")
	k.pop()
	# every book there has been: the walls are made of them
	Sets.shelves(z, r, 1, -4.6, 4.6, 3.45, ["books", "books", "scrolls"], {"d": 0.42, "bay": 1.5})
	Sets.shelves(z, r, 0, -2.0, 1.6, 3.45, ["books"], {"d": 0.40, "bay": 1.2})
	Sets.shelves(z, r, 2, -1.6, 2.0, 3.45, ["scrolls", "books"], {"d": 0.40, "bay": 1.2})
	k.put(Craft.ladder(k, 3.2, 0.26), Transform3D(Basis(Vector3.UP, -PI * 0.5), Rooms.p3(r, 1.05, 0.0, 2.6)))
	Rooms.furnish(z, r, [["xanadu_common_stool", -0.9, -2.1, 40.0], ["xanadu_works_scribe_desk", 0.2, 2.2, 180.0], ["xanadu_common_stool", 0.2, 1.4, 0.0], ["xanadu_common_chest", -1.55, 3.9, 90.0]])
	k.put(Parts.rug(k, "kale", 1.4, 2.4), Transform3D(Basis.IDENTITY, Rooms.p3(r, -0.2, 0.004, 0.2)))
	Sets.hung(z, r, "glass", -0.2, 0.4, 3.7, 1.3, 2.0, 7.0, {"glow": "g.amber", "shadow": true})
	Sets.hung(z, r, "glass", -1.1, -2.1, 3.7, 1.35, 1.3, 5.0, {"glow": "g.amber"})
	z.probe(Rooms.p3(r, 0, 1.9, 0), Vector3(4.6, 4.2, 10.0), {"box": true, "interior": true, "ambc": Color(0.80, 0.74, 0.50), "ambe": 0.18, "off": Vector3(-0.8, -0.3, 0.6)})
	z.thing({"id": "gate.names", "p": Vector3(5.5, 1.15, 5.9), "kind": "read", "reach": 2.4})
	z.thing({"id": "gate.oldbooks", "p": Rooms.p3(r, 1.4, 1.6, -1.0), "kind": "read"})
