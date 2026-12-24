extends RefCounted
## THE HALL OF THE DECREE (2026-12-24): *a stately pleasure-dome decree.* A white net of ribs 24 m up; a black floor with a river in it that parts round
## the place where a petitioner stands; one window, a wheel of eight coloured glasses, whose picture goes over the floor with the hour and at noon of
## a day like the game's first lies on the stone. Eight bays of eight colours behind white arches; at the end the peacock's apse, all gold and blue.
## In the zone's axes: x east, z south, the floor at 0; the door at z -22, the throne at +18. The nave is 20 m wide, its piers 2.5 m deep, the aisles 3.5 m,
## galleries over them at 9 m.
const Plan := preload("res://citadel/cd_plan.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Water := preload("res://citadel/cd_water.gd")

const B := 8.8                 # a bay
const Z0 := -22.0
const NAVE := 10.0
const AISLE := 12.5            # the piers' other face
const WALL := 16.0
const GAL := 9.0               # the galleries' floor
const FACE := 14.25            # where the nave's wall ends and the cornice begins
const SPRING := 14.83
const A := 9.65                # half the vault
const STONE := 7.0             # the petitioner's place (29 m from the door)
const DAIS := 0.9
const DZ := 13.2               # the dais' edge
const AP := 18.8               # the apse's front
const HUES := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]      # sunwise from the south-west: up one side and down the other
const WARM := Color(1.0, 0.77, 0.49)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_floor(z, k)
	_nave(z, k)
	_aisles(z, k)
	_galleries(z, k)
	_ends(z, k)
	_vault(z, k)
	_apse(z, k)
	_dais(z, k)
	_furniture(z, k)
	_back(z, k)
	_light(z, k)
	z.set_meta("start", [Vector3(1.2, 0.05, -19.5), 180.0])


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the floor and the river in it
## the river's own line (tools/art.js fl_hall draws the same): how far each arm's inner edge is from the middle, at d metres from the door
static func arm(d: float, s: float, q: float) -> float:
	var e := 29.0 - d
	var L := 10.0 if e > 0.0 else 6.6
	var h := 1.3 + (pow(cos(minf(1.0, absf(e) / L) * PI * 0.5), 1.5) * 4.6 if absf(e) < L else 0.0)
	var base := h - 1.3 if h > 1.32 else 0.0
	return s * (base + 1.65 * q) + sin(d * 0.85) * 0.55 * (1.0 - minf(1.0, base / 2.0) * 0.6)


static func _floor(z: Node3D, k: Cd) -> void:
	var hall := Cd.rect2(-WALL, Z0, WALL, -Z0)
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var p := PackedVector2Array()
		var o := PackedVector2Array()
		for j in 101:
			var d := -0.6 + 35.2 * j / 100.0
			p.append(v2(arm(d, s, 0.0) - s * 0.004, Z0 + d))
			o.append(v2(arm(d, s, 1.0 / 9.0), Z0 + d))
		o.reverse()
		p.append_array(o)
		arms.append(p)
	var polys: Array = [hall]
	for p: PackedVector2Array in arms:
		var nx: Array = []
		for q: PackedVector2Array in polys:
			nx.append_array(Geometry2D.clip_polygons(q, p))
		polys = nx
	for q: PackedVector2Array in polys:
		if absf(Cd.area2(q)) > 0.02:
			k.flat("fi.hall", q, 0.0, true, v2(16.0, 22.0))
	for i in 2:      # the channel: its two sides in marble, a hair of brass along their edges, the water a hand down
		var s := -1.0 + 2.0 * i
		for e in 2:
			var a := PackedVector3Array()
			var b := PackedVector3Array()
			var c := PackedVector3Array()
			for j in 101:
				var d := -0.6 + 35.2 * j / 100.0
				if e == 0 and d < 19.0:      # (the two arms run as one there: no side between them)
					continue
				var x := arm(d, s, e / 9.0)
				a.append(Vector3(x, 0.0, Z0 + d))
				b.append(Vector3(x, -0.16, Z0 + d))
				c.append(Vector3(x + s * (0.022 if e == 1 else -0.022), 0.0, Z0 + d))
			var sg := s * (1.0 if e == 1 else -1.0)
			k.rule("cal", a, b, sg, false)
			for j in a.size() - 1:
				var u := Vector3(0, 0.0018, 0)
				k.quad("brass", a[j] + u, a[j + 1] + u, c[j + 1] + u, c[j] + u, Vector3.UP)
		k.flat("wa.run", arms[i], Water.y("rill") - 4.5, true)
	k.sol_floor(hall, 0.0)
	# the stone: a round of onyx in the middle of the three circles, worn by those who stood on it
	k.lathe_at("ony", v2(0, STONE), PackedVector2Array([v2(0.46, 0.0), v2(0.45, 0.012), v2(0.0, 0.010)]), 48)
	k.band("brass", Cd.ring(48, 0.50, v2(0, STONE)), Cd.ring(48, 0.455, v2(0, STONE)), 0.0025)


# ------------------------------------------------------------------ the nave's two walls
static func _bands() -> Array:
	return [[0.0, 1.12, "jad"], [1.12, 1.19, "gilt", 0.022], [1.19, 4.2, "cal"], [4.2, 4.26, "gilt", 0.014], [4.26, 8.46, "cv.wh"], [8.46, 9.22, "net"], [9.22, 13.95, "gn.wh"], [13.95, FACE, "net"]]


static func _nave(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var a := v2(s * NAVE, Z0)
		var b := v2(s * NAVE, -Z0)
		var ops: Array = []
		var flip := -1.0 if s < 0.0 else 1.0      # (the wall's frame runs left to right as one faces it)
		var at := func(zz: float) -> float: return 22.0 + flip * zz
		for j in 5:
			var zz := Z0 + B * (j + 0.5)
			if j < 4:
				ops.append({"s": at.call(zz), "w": 6.2, "h": 7.85, "head": "persian", "n": 12, "deep": 2.5, "rev": "net", "sill": "",
					"orders": [[0.09, -0.05, "gilt"], [0.34, 0.12, "gn.wh"], [0.06, 0.06, "gilt"]]})
				ops.append({"s": at.call(zz), "y": 10.0, "w": 5.2, "h": 3.95, "head": "persian", "n": 10, "deep": 2.5, "rev": "ta.tq", "shut": true,
					"orders": [[0.20, -0.05, "net"], [0.05, 0.05, "gilt"]]})
			else:      # (the dais' own way in from the aisle, and a box over it)
				ops.append({"s": at.call(16.1), "w": 3.3, "h": 6.2, "head": "persian", "n": 10, "deep": 2.5, "rev": "net", "sill": "",
					"orders": [[0.09, -0.05, "gilt"], [0.34, 0.12, "gn.wh"], [0.06, 0.06, "gilt"]]})
				ops.append({"s": at.call(16.1), "y": 10.0, "w": 3.3, "h": 3.7, "head": "persian", "n": 10, "deep": 2.5, "rev": "ta.tq", "shut": true,
					"orders": [[0.20, -0.05, "net"], [0.05, 0.05, "gilt"]]})
		k.wall2(a, b, Vector2.ZERO, 0.0, FACE, ops, _bands(), {"t": 2.5})
		for j in 5:
			var zz := Z0 + B * (j + 0.5) if j < 4 else 16.1
			var hw := 3.1 if j < 4 else 1.65
			_jambs(k, s, zz, hw, 7.85 if j < 4 else 6.2, "wh" if j == 4 else (HUES[3 - j] if s < 0.0 else HUES[4 + j]))
			# the ladies' screens before the gallery: pierced marble to the height of one who sits, a gilt rail on it
			var gw := 2.6 if j < 4 else 1.65
			var x := s * (NAVE + 0.42)
			for f: float in [-1.0, 1.0]:
				k.quad("ja.wh", Vector3(x + f * 0.02, 10.0, zz - gw), Vector3(x + f * 0.02, 10.0, zz + gw), Vector3(x + f * 0.02, 11.30, zz + gw), Vector3(x + f * 0.02, 11.30, zz - gw), Vector3(f, 0, 0))
			k.bx("gilt", x - 0.045, 11.28, zz - gw, x + 0.045, 11.36, zz + gw, 0.012, "ns")
			k.bx("net", x - 0.05, 10.0, zz - gw, x + 0.05, 10.09, zz + gw, 0.0, "nsb")
			for q in 5:
				var zq := zz - gw + 2.0 * gw * (q + (0.02 if q == 0 else (-0.02 if q == 4 else 0.0))) / 4.0
				k.bx("net", x - 0.055, 10.0, zq - 0.05, x + 0.055, 11.30, zq + 0.05, 0.0, "tb")
				if q > 0 and q < 4:
					k.put(Parts.finial(k, 0.24, "gilt", false), Transform3D(Basis.IDENTITY, Vector3(x, 11.35, zq)))
		# the arches as the aisle and the gallery see them
		var back: Array = []
		for op: Dictionary in ops:
			var q := op.duplicate()
			q["s"] = 44.0 - float(op["s"])
			q["orders"] = []
			q["deep"] = 0.0
			back.append(q)
		var lo: Array = back.filter(func(q: Dictionary) -> bool: return not q.has("y"))
		var hi: Array = back.filter(func(q: Dictionary) -> bool: return q.has("y"))
		k.wall2(v2(s * AISLE, Z0), v2(s * AISLE, -Z0), v2(s * 14.0, 0), 0.0, 8.5, lo, [[0.0, 1.12, "jad"], [1.12, 1.17, "gilt", 0.014], [1.17, 8.5, "net"]], {"solid": false})
		k.wall2(v2(s * AISLE, Z0), v2(s * AISLE, -Z0), v2(s * 14.0, 0), GAL, GAL + 5.0, hi.map(func(q: Dictionary) -> Dictionary: return q.merged({"y": 1.0}, true)), [[GAL, GAL + 5.0, "net"]], {"solid": false})
		# giant columns between the bays, and the Song from one to the next
		for j in range(1, 5):
			k.put(k.column("flute", FACE, 0.33, {"key": "cal", "base": "jad", "gold": "gilt", "cap": 0.60, "bell": "gz.tq", "name": "nave"}), Transform3D(Basis.IDENTITY, Vector3(s * (NAVE - 0.10), 0.0, Z0 + B * j)))
		var lines: Array = ["xanadu", "decree", "xanadu", "decree", "xanadu"] if s < 0.0 else ["circle", "thread", "circle", "thread", "circle"]
		k.on_wall(a, b, Vector2.ZERO)
		for j in 5:
			k.frieze("ink.k", [lines[j]], B * j + 0.42, B - 0.84, 8.56, 0.52, 0.03)
		k.pop()
		k.honey(["net", "net"], "gilt", PackedVector2Array([a, b]), FACE, 2, 0.44, (SPRING - FACE) * 0.5, 0.175, {"closed": false, "at": Vector2.ZERO})
		k.sweep("gilt", PackedVector2Array([a, b]) if s > 0.0 else PackedVector2Array([b, a]), PackedVector2Array([v2(0.0, -0.10), v2(0.05, -0.08), v2(0.05, -0.02), v2(0.0, 0.0)]), FACE, {"at": Vector2.ZERO})


## the two sides of an arch: the chamber's colour comes out as far as the nave, in a carved panel framed in gold
static func _jambs(k: Cd, s: float, zz: float, hw: float, h: float, hue: String) -> void:
	var sp := h - Cd.rise_of("persian", hw * 2.0)
	for e: float in [-1.0, 1.0]:
		var L := k.on_wall(v2(s * (NAVE + 0.13), zz + e * hw), v2(s * AISLE, zz + e * hw), v2(s * 11.3, zz))
		k.bx("jad", 0.0, 0.0, -0.01, L, 1.12, 0.022, 0.0, "s")
		k.bx("gilt", 0.0, 1.12, -0.01, L, 1.165, 0.030, 0.0, "s")
		var o := Cd.moved(Cd.outline("persian", 1.44, sp - 1.62, 10), v2(L * 0.5, 1.42))
		k.plate("gn." + hue, o, 0.006, {"back": false})
		k.mould("gilt", o, Cd.prof_rope(0.055, 0.035), true)
		k.mould("net", o, Cd.prof_flat(0.055, 0.12, 0.022), true)
		k.mould("gilt", o, Cd.prof_flat(0.175, 0.022, 0.030, 0.005), true)
		k.pop()


# ------------------------------------------------------------------ the aisles: eight chambers in the eight colours
static func _aisles(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		for j in 5:
			var z0 := Z0 + B * j
			var z1 := z0 + B
			var hue: String = "" if j == 4 else (HUES[3 - j] if s < 0.0 else HUES[4 + j])
			var ta := "net" if hue == "" else "ta." + hue
			var a := v2(s * WALL, z0 + (0.45 if j > 0 else 0.0))
			var b := v2(s * WALL, z1 - (0.45 if j < 4 else 0.0))
			var at := v2(s * 14.0, (z0 + z1) * 0.5)
			var L := a.distance_to(b)
			var fr := Cd.wall_frame(a, b, at)
			var X := Vector2(fr.basis.x.x, fr.basis.x.z)
			var along := func(zz: float) -> float: return (v2(s * WALL, zz) - v2(fr.origin.x, fr.origin.z)).dot(X)
			var ops: Array = []
			if j < 4:
				var mid := (z0 + z1) * 0.5 + (0.75 if j == 0 else 0.0)
				var wide := 4.0 if j == 0 else 4.4
				ops.append({"s": along.call(mid), "y": 1.6, "w": wide, "h": 5.9, "head": "persian", "n": 10, "deep": 0.40, "rev": "net", "fill": "gn." + hue, "fill_d": 0.40, "pic": false, "shut": true,
					"orders": [[0.05, -0.04, "gilt"], [0.22, 0.04, "net"], [0.05, 0.05, "gilt"]]})
				# the hanging, clear of the ground and of any hand
				var nm: String = ["hg.dome", "hg.rills", "hg.damsel", "hg.ice"][j if s < 0.0 else 3 - j]
				k.push(fr)
				k.put(Parts.hanging(k, z.mats.call("pic", nm, 2.5, 3.75), 2.5, 3.75, "gilt", 0.0, "vt." + hue), Transform3D(Basis.IDENTITY, Vector3(along.call(mid), 2.15, -0.34)))
				k.pop()
				z.area(fr * Vector3(along.call(mid), 7.6, 1.5), (fr.basis * Vector3(0, -0.75, -1.0)).normalized(), 2.2, 0.35, WARM, 2.4, 9.0, {"role": "eve", "by": 0.55, "spec": 0.3})
			else:
				var how := Rooms.DOORS["h" if s < 0.0 else "s"] as Dictionary
				var op := how.duplicate()
				op.merge({"s": along.call(20.4), "w": 1.2, "h": 2.4, "deep": 2.3 if s < 0.0 else 3.0}, true)
				ops.append(op)
			k.wall2(a, b, at, 0.0, 8.5, ops, [[0.0, 1.12, "jad"], [1.12, 1.17, "gilt", 0.014], [1.17, 8.5, ta]], {"t": 1.6})
			_dark(z, fr, L, 8.5, ops)
			# the ceiling of the bay, in its colour
			var r := {"poly": Cd.rect2(minf(s * AISLE, s * WALL), a.y, maxf(s * AISLE, s * WALL), b.y), "y": 0.0, "h": 8.5, "c": at}
			if j == 0 and s > 0.0:
				_stair_hole(z, k, r["poly"], ta)
			else:
				Rooms.ceiling(z, r, r["poly"], 8.5, {"k": "coffer", "keys": ["net", "gilt", ta, "gilt"], "cell": 1.7, "deep": 0.34})
			# the white arch across the aisle to the next colour
			if j < 4:
				for e: float in [-1.0, 1.0]:
					var zz := z1 + e * 0.45
					var cr := {"s": 1.75, "w": 2.5, "h": 6.9, "head": "persian", "n": 10, "deep": 0.9 if e < 0.0 else 0.0, "rev": "net", "sill": "", "orders": [[0.06, -0.03, "gilt"], [0.05, 0.03, "gilt"]] if e < 0.0 else []}
					k.wall2(v2(s * AISLE, zz), v2(s * WALL, zz), v2(s * 14.0, zz + e), 0.0, 8.5, [cr], [[0.0, 1.12, "jad"], [1.12, 1.17, "gilt", 0.014], [1.17, 8.5, "net"]], {"solid": e < 0.0, "t": 0.9})
			# a lamp in every arch
			if j < 4:
				var c := Vector3(s * 11.25, 7.80, (z0 + z1) * 0.5)
				k.put(Parts.glass_lamp(k, 3.0, 2.0), Transform3D(Basis.IDENTITY, c))
				z.omni(c + Vector3(0, -3.0, 0), WARM, 1.5, 7.5, {"role": "eve", "by": 0.35, "gi": 1.2, "fog": 0.3})


## what keeps the sun out behind a piece of the hall's wall
static func _dark(z: Node3D, fr: Transform3D, L: float, h: float, ops: Array) -> void:
	var s: Cd = z.sh
	var holes: Array = []
	for op: Dictionary in ops:
		if not op.has("fill") or op.get("open", false):
			holes.append(Cd.line_of(op))
	s.push(fr)
	s.skin("shade", -0.5, L + 0.5, -0.3, h + 0.4, holes, -1.2, {"back": true})
	s.pop()


const SC := Vector2(14.25, -20.42)      # the spiral stair's middle
const TURN := TAU * 3.0 / 50.0
static func _stair_hole(z: Node3D, k: Cd, poly: PackedVector2Array, key: String) -> void:
	var hole := _hole()
	Rooms.flat_hole(k, key, poly, hole, 8.5, false)
	k.sweep("gilt", hole, PackedVector2Array([v2(0.10, 0.0), v2(0.10, -0.05), v2(0.0, -0.05)]), 8.5, {"closed": true, "flip": true})


## the hole over the stair: the round less the sector one steps off to
static func _hole() -> PackedVector2Array:
	var p := PackedVector2Array([SC + v2(0.0, 0.16)])
	for j in 31:
		var a := PI * 0.5 + 1.15 + (TAU - 1.15) * j / 30.0
		p.append(SC + v2(cos(a), sin(a)) * 1.46)
	return p


# ------------------------------------------------------------------ the galleries
static func _galleries(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var fl := Cd.rect2(minf(s * AISLE, s * WALL), Z0, maxf(s * AISLE, s * WALL), -Z0)
		if s > 0.0:
			Rooms.flat_hole(k, "fi.star", fl, _hole(), GAL)
			for q: PackedVector2Array in Geometry2D.clip_polygons(Cd.rect2(AISLE, Z0, WALL, -18.0), _hole()):
				k.sol_floor(q, GAL)
			k.sol_floor(Cd.rect2(AISLE, -18.0, WALL, -Z0), GAL)
			_spiral(z, k)
		else:
			k.flat("fi.star", fl, GAL)
			k.sol_floor(fl, GAL)
		var a := v2(s * WALL, Z0)
		var b := v2(s * WALL, -Z0)
		var ops: Array = []
		for j in 5:
			var zz := Z0 + B * (j + 0.5) + (0.8 if j == 0 else (-0.8 if j == 4 else 0.0))
			ops.append({"s": 22.0 + (-1.0 if s < 0.0 else 1.0) * zz, "y": 1.0, "w": 2.6, "h": 3.3, "head": "persian", "n": 8, "deep": 1.5, "rev": "net", "fill": "ja.wh", "fill_d": 0.55, "pic": false, "open": true, "shut": true, "day": true,
				"orders": [[0.05, -0.03, "gilt"], [0.18, 0.05, "net"]]})
		if s < 0.0:
			var how := (Rooms.DOORS["h"] as Dictionary).duplicate()
			how.merge({"s": 22.0 - 21.0, "w": 1.2, "h": 2.2, "deep": 2.3}, true)
			ops[4]["s"] = 22.0 - 16.6
			ops.append(how)
		var fr := Cd.wall_frame(a, b, Vector2.ZERO, GAL)
		k.wall2(a, b, Vector2.ZERO, GAL, GAL + 5.0, ops, [[GAL, GAL + 1.0, "jad"], [GAL + 1.0, GAL + 1.05, "gilt", 0.012], [GAL + 1.05, GAL + 5.0, "ta.tq"]], {"t": 1.6})
		_dark(z, fr, 44.0, 5.0, ops)
		for op: Dictionary in ops:
			if op.get("day", false):
				z.area(fr * Vector3(op["s"], 2.7, 0.10), fr.basis.z, 2.3, 2.8, Color(0.93, 0.97, 1.0), 1.15, 26.0, {"role": "day", "spec": 0.2, "fog": 0.0})
		var r := {"poly": fl, "y": GAL, "h": 5.0, "c": v2(s * 14.0, 0)}
		Rooms.ceiling(z, r, fl, GAL + 5.0, {"k": "beams", "beam": "lq.tq", "board": "gceil", "gold": "gilt", "bracket": "lq.cr", "gap": 1.1, "w": 0.18, "h": 0.24})
		for e: float in [-1.0, 1.0]:      # the galleries' two ends
			k.wall2(v2(s * AISLE, e * 22.0), v2(s * WALL, e * 22.0), v2(s * 14.0, 0), GAL, GAL + 5.0, [], [[GAL, GAL + 1.0, "jad"], [GAL + 1.0, GAL + 1.05, "gilt", 0.012], [GAL + 1.05, GAL + 5.0, "ta.tq"]])
		for j in 4:
			var c := Vector3(s * 14.25, GAL + 4.7, Z0 + B * (j + 1.0))
			k.put(Parts.star_lamp(k, 0.30, 1.6), Transform3D(Basis.IDENTITY, c))
			z.omni(c + Vector3(0, -1.6, 0), WARM, 0.9, 6.0, {"role": "eve", "by": 0.25})


## up to the east gallery: three turns round a white newel
static func _spiral(z: Node3D, k: Cd) -> void:
	k.helix("cal", SC, 0.16, 1.40, 0.0, PI * 0.5, TURN, GAL / 50.0, 50, {"thick": 0.22, "nose": "brass", "per": 3})
	k.push(Transform3D(Basis.IDENTITY, Vector3(SC.x, 0, SC.y)))
	k.lathe("net", PackedVector2Array([v2(0.17, 0), v2(0.17, GAL + 1.1), v2(0.22, GAL + 1.14), v2(0.20, GAL + 1.24), v2(0.0, GAL + 1.38)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.17, GAL + 1.1)
	k.pop()
	var rail := PackedVector3Array()
	for j in 50 * 2 - 6:
		var th := PI * 0.5 + TURN * j * 0.5
		var p := Vector3(SC.x + cos(th) * 1.36, GAL / 50.0 * (j * 0.5 + 0.5) + 0.92, SC.y + sin(th) * 1.36)
		rail.append(p)
		if j % 2 == 0:
			k.tube("gilt", PackedVector3Array([p - Vector3(0, 0.90, 0), p]), 0.012, 6)
	k.tube("maho", rail, 0.028, 8, true)
	k.helix_guard(SC, 1.40, 1.0, 0.0, PI * 0.5, TURN, GAL / 50.0, 3, 47)
	var g := PackedVector3Array()
	for j in 24:
		var a := PI * 0.5 + 1.15 + (TAU - 1.25) * j / 23.0
		g.append(Vector3(SC.x + cos(a) * 1.52, GAL, SC.y + sin(a) * 1.52))
	k.parapet("net", "ja.wh", g, 0.98, {"gold": "gilt", "bay": 0.42})


# ------------------------------------------------------------------ the two ends of the nave
static func _ends(z: Node3D, k: Cd) -> void:
	# the north wall: the great door, and over it the wheel
	var a := v2(-NAVE, Z0)
	var b := v2(NAVE, Z0)
	var door := {"s": 10.0, "w": 4.4, "h": 8.0, "head": "persian", "n": 14, "deep": 1.32, "rev": "gn.wh", "sill": "blk", "orders": [[0.10, -0.06, "gilt"], [0.50, 0.12, "haft"], [0.08, 0.07, "gilt"], [0.30, 0.10, "gz.tq"], [0.06, 0.06, "gilt"]]}
	var W := Plan.WHEEL_WIN
	var wheel := {"s": 10.0, "y": W.x - W.y, "w": W.y * 2.0, "h": W.y * 2.0, "head": "circle", "n": 24, "deep": 1.15, "rev": "net", "shut": true, "fill": z.mats.call("pic", "gl.wheel", 10.0, 10.0), "fill_d": 0.72, "pic": true,
		"orders": [[0.08, -0.05, "gilt"], [0.46, 0.12, "mbro"], [0.08, 0.08, "gilt"]]}
	var holes := [Cd.hole(door), Cd.hole(wheel)]
	k.on_wall(a, b, Vector2.ZERO)
	k.opening(door)
	k.opening(wheel)
	for q: Array in [[0.0, 1.12, "jad", 0.0], [1.12, 1.19, "gilt", 0.0], [1.19, 4.2, "cal", 0.0], [4.2, 8.46, "cv.wh", 0.0], [8.46, SPRING, "net", 0.0]]:
		k.skin(q[2], 0.0, 20.0, q[0], q[1], holes, q[3])
	_lunette(k, "net", [holes[1]])
	var tp := Geometry2D.intersect_polygons(Cd.line_of(door), Cd.rect2(0.0, 5.92, 20.0, 9.0))
	for q: PackedVector2Array in tp:
		k.plate("ja.g", q, -0.95)
		k.plate("ja.g", q, -1.02, {"back": true})
	k.bx("lq.cr", 7.8, 5.56, -1.15, 12.2, 5.92, -0.82, 0.0, "ew")
	k.bx("gilt", 7.8, 5.90, -1.17, 12.2, 5.96, -0.80, 0.01, "ew")
	k.bx("gilt", 7.8, 5.53, -1.17, 12.2, 5.58, -0.80, 0.01, "ew")
	k.put(k.wheel_part("gilt", 8, 0.10), Transform3D(Basis.from_scale(Vector3(0.78, 0.78, 1.0)), Vector3(10.0, 6.86, -0.94)))
	# the wheel's stone: sixteen spokes before the glass, a hub
	k.push(Transform3D(Basis.IDENTITY, Vector3(10.0, W.x, -0.60)))
	k.put(k.wheel_part("gilt", 16, 0.022), Transform3D(Basis.from_scale(Vector3(W.y, W.y, 2.2)), Vector3.ZERO))
	k.pop()
	for x: float in [2.45, 17.55]:      # two blind niches with a jar in each, either side of the door
		k.put(Parts.jar(k, 2.1, "gz.wh", "gz.bl"), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, 1.05)))
	k.walls_solid(20.0, 0.0, 24.5, [door], 1.3)
	for s: float in [-1.0, 1.0]:      # its two songs, over the door's shoulders
		k.frieze("ink.k", ["decree"] if s < 0 else ["thread"], 10.0 + (s * 6.4 - 3.0), 6.0, 8.56, 0.52, 0.02)
	k.pop()
	var f0 := Cd.wall_frame(a, b, Vector2.ZERO)
	z.wants.append_array(["lq.cr", "gilt", "bron"])
	z.leaves("Great", Transform3D(f0.basis, f0 * Vector3(10.0, 0.0, -1.02)), 4.4, 5.55, func(g: Cd, s: float) -> void:
		var x0 := 0.0 if s < 0.0 else -2.19
		g.bx("lq.cr", x0, 0.015, -0.07, x0 + 2.19, 5.54, 0.07, 0.01)
		for e: float in [-1.0, 1.0]:
			for q: Array in [[0.02, 0.05, 2.17, 0.19], [0.02, 5.35, 2.17, 5.49], [0.02, 0.19, 0.16, 5.35], [2.03, 0.19, 2.17, 5.35], [0.16, 2.02, 2.03, 2.14], [0.16, 3.86, 2.03, 3.98]]:
				g.bx("gbeat", x0 + q[0], q[1], e * 0.075 - 0.012, x0 + q[2], q[3], e * 0.075 + 0.012, 0.004)
			for y: float in [1.10, 3.00, 4.66]:
				for i in 5:
					for j in 5:
						if (i + j) % 2 == 0:
							g.ball("gilt", Vector3(x0 + 0.34 + 0.38 * i, y - 0.68 + 0.34 * j, e * 0.07), 0.052, 10, 0.8)
			var hx := (2.0 if s < 0.0 else 0.19) + x0
			g.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(hx, 1.32, e * 0.075)))
			g.lathe_z("bron", Vector3.ZERO, 0.12, 0.05, 20)
			g.pop()
			var rg := PackedVector3Array()
			for j in 25:
				rg.append(Vector3(hx + sin(TAU * j / 24.0) * 0.15, 1.18 - cos(TAU * j / 24.0) * 0.15, e * 0.125))
			g.tube("bron", rg, 0.017, 8), {"stay": true, "full": 1.50, "way": 1.0})
	var sh: Cd = z.sh
	sh.push(f0)
	sh.skin("shade", -7.0, 27.0, -0.3, 26.5, [Cd.line_of(door)], -1.25, {"back": true})
	sh.pop()
	# the south wall over the apse: the wheel again, in gold, with no light behind it
	k.on_wall(v2(-NAVE, -Z0), v2(NAVE, -Z0), Vector2.ZERO)
	k.skin("net", 0.0, 20.0, 13.9, SPRING, [])
	_lunette(k, "net", [])
	k.put(k.wheel_part("gilt", 16, 0.022), Transform3D(Basis.from_scale(Vector3(3.3, 3.3, 3.0)), Vector3(10.0, 18.7, 0.06)))
	k.pop()
	sh.push(Cd.wall_frame(v2(-NAVE, -Z0), v2(NAVE, -Z0), Vector2.ZERO))
	sh.skin("shade", -7.0, 27.0, -0.3, 26.5, [], -1.4, {"back": true})
	sh.pop()
	# the aisles' ends
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			var hue: String = "net" if e > 0.0 else ("ta." + (HUES[3] if s < 0.0 else HUES[4]))
			k.wall2(v2(s * AISLE, e * 22.0), v2(s * WALL, e * 22.0), v2(s * 14.0, 0), 0.0, 8.5, [], [[0.0, 1.12, "jad"], [1.12, 1.17, "gilt", 0.014], [1.17, 8.5, hue]])


## what is above the springing at an end of the nave, up to the vault, with round holes (in that wall's frame)
static func _lunette(k: Cd, key: String, holes: Array) -> void:
	var l := Cd._vault_line("persian", A + 0.02, SPRING, 16)
	for i in l.size():
		l[i] += v2(10.0, 0.0)
	for h in 2:
		var half := Geometry2D.intersect_polygons(l, Cd.rect2(-1.0 if h == 0 else 10.0, 0.0, 10.0 if h == 0 else 21.0, 40.0))
		for p: PackedVector2Array in half:
			var q: Array = [p]
			for c: PackedVector2Array in holes:
				var nx: Array = []
				for x: PackedVector2Array in q:
					nx.append_array(Geometry2D.clip_polygons(x, c))
				q = nx
			for x: PackedVector2Array in q:
				if absf(Cd.area2(x)) > 1e-3:
					k.plate(key, x, 0.0)


# ------------------------------------------------------------------ the net
static func _vault(z: Node3D, k: Cd) -> void:
	var l := Cd._vault_line("persian", A, SPRING, 14)
	var f := k.buf("pi.net")      # (its picture is laid by the plan, so that it lies between the ribs)
	for j in l.size() - 1:
		var base := f.v.size()
		var fl := Vector3(l[j + 1].y - l[j].y, -(l[j + 1].x - l[j].x), 0).normalized()
		for q: Array in [[l[j], Z0], [l[j + 1], Z0], [l[j + 1], -Z0], [l[j], -Z0]]:
			f.v.append(k.xf * Vector3(q[0].x, q[0].y, q[1]))
			f.n.append(k.xf.basis * fl)
			f.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			f.u.append(v2(q[0].x + A, float(q[1]) - Z0))
		var cw := (f.v[base + 1] - f.v[base]).cross(f.v[base + 2] - f.v[base]).dot(f.n[base]) < 0.0
		f.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
	var knot := {}
	for m: int in [-2, 2, -1, 1]:
		for i in range(-2, 8):
			var za := Z0 + B * i
			var zb := za + B * m
			var t0 := 0.0
			var t1 := 1.0
			var g := zb - za
			for lim: float in [Z0, -Z0]:
				var t := (lim - za) / g
				if (lim < 0.0) == (g > 0.0):
					t0 = maxf(t0, t)
				else:
					t1 = minf(t1, t)
			if t1 - t0 < 0.03:
				continue
			var p := v2(-A, za).lerp(v2(A, zb), t0)
			var q := v2(-A, za).lerp(v2(A, zb), t1)
			var e: Array = Cd.on_vault_line(l, p, q, maxi(6, roundi(p.distance_to(q) / 0.75)))
			var big := absi(m) == 2
			k.strap("net", e[0], e[1], 0.34 if big else 0.27, 0.30 if big else 0.22)
			k.strap("gilt", e[0], e[1], 0.055, 0.315 if big else 0.235)
			for t: float in ([0.25, 0.5, 0.75, 1.0 / 3.0, 2.0 / 3.0] if big else [0.5, 1.0 / 3.0, 2.0 / 3.0]):
				var c := v2(-A, za).lerp(v2(A, zb), t)
				if absf(c.y) < 21.7:
					knot[c.snappedf(0.05)] = absf(c.x) < 0.1
	for c: Vector2 in knot:
		var q := Cd.on_vault(l, clampf(c.x, -A + 0.02, A - 0.02))
		var nr: Vector3 = Vector3.DOWN if knot[c] else q[1]
		var up := Vector3(0, 0, 1)
		var bas := Basis(up.cross(-nr).normalized(), -nr, up)
		k.put(_knot(k, knot[c]), Transform3D(bas, Vector3(c.x, q[0] - (0.12 if knot[c] else 0.0), c.y)))
	var roof: Cd = z.sh
	roof.push(Transform3D.IDENTITY)
	for s: float in [-1.0, 1.0]:
		roof.quad("shade", Vector3(s * 18.2, 13.4, -24), Vector3(s * 18.2, 13.4, 24), Vector3(0.0, 27.5, 24), Vector3(0.0, 27.5, -24), Vector3(s, 1.4, 0).normalized())
	roof.pop()


## what is set over a crossing of ribs: a gilt star; along the crown a bigger one, with a bud under it (its y points into the vault)
static func _knot(k: Cd, crown: bool) -> String:
	var nm := "knot_%s" % crown
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var r := 0.62 if crown else 0.34
	var star := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16
		star.append(v2(cos(a), sin(a)) * r * (1.0 if j % 2 == 0 else 0.72))
	p.taper("net", Cd.scaled(star, 0.80), -0.42 if crown else -0.36, star, -0.20 if crown else -0.18, {"bot": true, "top": false})
	p.taper("gilt", Cd.scaled(star, 0.52), -0.47 if crown else -0.40, Cd.scaled(star, 0.62), -0.41 if crown else -0.35, {"bot": true, "top": false})
	if crown:
		p.lathe("gilt", PackedVector2Array([v2(0.0, -0.95), v2(0.05, -0.86), v2(0.11, -0.74), v2(0.08, -0.62), v2(0.15, -0.52), v2(0.18, -0.46)]), 16)
	return nm


# ------------------------------------------------------------------ the peacock's apse
static func _apse(z: Node3D, k: Cd) -> void:
	var top := FACE - 0.05
	var w := 8.0
	var h := 11.3
	var arch := {"s": 6.1, "y": DAIS, "w": w, "h": h, "head": "persian", "n": 16, "deep": 0.62, "rev": "gz.nv", "sill": "", "shut": true,
		"orders": [[0.10, -0.06, "gilt"], [0.44, 0.12, "haft"], [0.10, 0.10, "gilt"]]}
	# the front: a frame of tile round a navy field, 25 cm before the white wall
	var a := v2(-6.1, AP - 0.25)
	var b := v2(6.1, AP - 0.25)
	k.on_wall(a, b, Vector2.ZERO)
	var door_like := arch.duplicate()
	door_like.erase("y")      # (its foot is the dais: no sill)
	door_like["h"] = h
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, DAIS, 0)))
	k.opening(door_like)
	var holes := [Cd.hole(door_like)]
	k.skin("gz.nv", 0.0, 12.2, 0.0, top - DAIS, holes)
	for q: Array in [[0.0, 0.0, 0.95, top - DAIS], [11.25, 0.0, 12.2, top - DAIS], [0.95, top - DAIS - 1.95, 11.25, top - DAIS - 1.10], [0.95, top - DAIS - 0.35, 11.25, top - DAIS]]:
		k.bx("mbro", q[0], q[1], -0.01, q[2], q[3], 0.05, 0.0, "s")
	for x: float in [0.0, 0.93, 11.23, 12.16]:
		k.bx("gilt", x, 0.0, -0.01, x + 0.045, top - DAIS, 0.075, 0.0, "s")
	for y: float in [top - DAIS - 1.97, top - DAIS - 1.12, top - DAIS - 0.37, top - DAIS - 0.03]:
		k.bx("gilt", 0.95, y, -0.01, 11.25, y + 0.045, 0.075, 0.0, "s")
	k.frieze("ink.b", ["decree"], 1.0, 10.2, top - DAIS - 1.02, 0.60, 0.03)
	k.walls_solid(12.2, 0.0, top - DAIS, [door_like.merged({"shut": false}, true)], 0.6)
	k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:      # its two edges, and the white wall beside it with its niches
		k.quad("mbro", Vector3(s * 6.1, DAIS, AP - 0.25), Vector3(s * 6.1, DAIS, AP), Vector3(s * 6.1, top, AP), Vector3(s * 6.1, top, AP - 0.25), Vector3(s, 0, 0))
		var p := v2(s * 6.1, AP)
		var q := v2(s * NAVE, AP)
		var ops: Array = []
		for y: float in [DAIS + 0.9, DAIS + 5.4, DAIS + 9.4]:
			ops.append({"s": 1.95, "y": y, "w": 1.7, "h": 3.4 if y < 9.0 else 2.6, "head": "persian", "n": 8, "deep": 0.3, "rev": "net", "shut": true, "orders": [[0.05, -0.03, "gilt"], [0.14, 0.04, "net"], [0.04, 0.04, "gilt"]],
				"niche": {"back": "gz.tq", "hood": ["net", "net"], "edge": "gilt", "deep": 0.16, "tiers": 4, "cells": 7, "floor": "jad"}})
		k.wall2(p, q, Vector2.ZERO, 0.0, top, ops, [[DAIS, DAIS + 0.7, "jad"], [DAIS + 0.7, DAIS + 0.76, "gilt", 0.016], [DAIS + 0.76, top, "net"]], {"t": 3.0})
		k.put(Parts.jar(k, 0.95, "gz.bl", "gz.go"), Transform3D(Basis.IDENTITY, Vector3(s * 8.05, DAIS + 0.9, AP + 0.72)))
	k.crest("gilt", PackedVector2Array([v2(-NAVE, AP - 0.12), v2(NAVE, AP - 0.12)]), top, 0.55, 0.62, {"kind": "leaf", "t": 0.05})
	k.flat("net", Cd.rect2(-NAVE, AP - 0.25, NAVE, -Z0), top)
	# the hollow: the tail with an eye for every subject, and gold over it
	var c := Vector3(0.0, DAIS, AP - 0.25 + 0.62)
	var R := w * 0.5 + 0.03
	var up := Cd.rise_of("persian", w)
	var sp := h - up
	var dw := 0.36      # (half the way in from the dock behind the throne, in radians)
	var dh := 3.6
	k.push(Transform3D(Basis.IDENTITY, c))
	var pic: String = z.mats.call("pic", "pi.peacock", PI * R, sp)
	var half := PI * 0.5
	_curved(k, pic, R, half, 0.0, sp, dw, dh)
	for e: Array in [[0.0, 0.10], [sp - 0.06, 0.06]]:
		k.lathe("gilt", PackedVector2Array([v2(R, e[0]), v2(R - 0.05, e[0] + 0.01), v2(R - 0.05, float(e[0]) + float(e[1])), v2(R, float(e[0]) + float(e[1]) + 0.01)]), 36, 0.0 if e[0] > 1.0 else PI * 0.5 + dw, PI, true)
		if e[0] < 1.0:
			k.lathe("gilt", PackedVector2Array([v2(R, e[0]), v2(R - 0.05, e[0] + 0.01), v2(R - 0.05, float(e[0]) + float(e[1])), v2(R, float(e[0]) + float(e[1]) + 0.01)]), 36, 0.0, PI * 0.5 - dw, true)
	var tiers := 11
	var hi := up / (tiers - 1)
	var rs := PackedFloat32Array([R])
	for t in range(1, tiers + 1):
		rs.append(Cd.half_at("persian", w * 0.5, up * (t - 1) / float(tiers - 1)) + 0.03 if t < tiers else 0.02)
	k.honey_ring(["gbeat", "gbeat", "gz.tq", "gbeat", "gbeat", "gz.nv", "gbeat", "gbeat", "gz.cr", "gbeat"], "gilt", Vector2.ZERO, rs, sp, hi, 32, 0.0, PI)
	for q in 9:      # (what is solid of the hollow: the wall behind, but for the way in)
		var a0 := PI * q / 9.0
		var a1 := PI * (q + 1) / 9.0
		if (a0 + a1) * 0.5 > PI * 0.5 - dw and (a0 + a1) * 0.5 < PI * 0.5 + dw:
			continue
		var pts := PackedVector3Array()
		for an: float in [a0, a1]:
			for rr: float in [R, R + 0.7]:
				pts.append(Vector3(cos(an) * rr, 0, sin(an) * rr))
				pts.append(Vector3(cos(an) * rr, 5.0, sin(an) * rr))
		k.sol_hull(pts)
	k.pop()
	# the two leaves behind the throne: they are part of the picture until he comes
	z.wants.append_array([pic, "beam", "gilt", "gz.nv"])
	z.leaves("Hidden", Transform3D(Basis.IDENTITY, c + Vector3(0, 0, cos(dw) * R)), sin(dw) * R * 2.0, dh, func(g: Cd, s: float) -> void:
		g.push(Transform3D(Basis.IDENTITY, Vector3(-s * sin(dw) * R, 0, -cos(dw) * R)))
		_curved(g, pic, R, half, 0.0, sp, dw, dh, s)
		g.pop()
		var x := -s * sin(dw) * R
		g.bx("beam", minf(0.0, x), 0.02, 0.30, maxf(0.0, x), dh - 0.02, 0.36, 0.0, ""), {"way": -1.0, "near": 2.4, "speed": 0.8})


## the picture on the hollow wall: `half` radians either side of its middle, from y0 to y1; the way in (dw, dh) left out, or (leaf: -1, 1) only that half of it
static func _curved(k: Cd, key: String, r: float, half: float, y0: float, y1: float, dw: float, dh: float, leaf := 0.0) -> void:
	var b := k.buf(key)
	var cols := 24
	var xs := PackedFloat32Array()
	for j in cols + 1:
		xs.append(-half + 2.0 * half * j / cols)
	xs.append_array([-dw, 0.0, dw])
	xs.sort()
	for i in xs.size() - 1:
		var t0 := xs[i]
		var t1 := xs[i + 1]
		if t1 - t0 < 1e-5:
			continue
		var m := (t0 + t1) * 0.5
		var inside := absf(m) < dw
		var lo := y0
		var hi := y1
		if leaf != 0.0:
			if not inside or signf(m) != signf(leaf):
				continue
			hi = dh
		elif inside:
			lo = dh
		var base := b.v.size()
		for q: Array in [[t0, lo], [t1, lo], [t1, hi], [t0, hi]]:
			var a: float = PI * 0.5 - q[0]
			b.v.append(k.xf * Vector3(cos(a) * r, q[1], sin(a) * r))
			b.n.append((k.xf.basis * Vector3(-cos(a), 0, -sin(a))).normalized())
			var T := (k.xf.basis * Vector3(-sin(a), 0, cos(a))).normalized()
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(v2(clampf(0.5 - q[0] / (2.0 * half), 0.0005, 0.9995), 1.0 - (float(q[1]) - y0) / (y1 - y0)))
		var N := b.n[base]
		var cw := (b.v[base + 1] - b.v[base]).cross(b.v[base + 2] - b.v[base]).dot(N) < 0.0
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))


# ------------------------------------------------------------------ the dais
static func _dais(z: Node3D, k: Cd) -> void:
	var p := PackedVector2Array([v2(-NAVE, DZ), v2(NAVE, DZ), v2(NAVE, AP), v2(4.05, AP)])
	for j in 19:
		var a := PI * j / 18.0
		p.append(v2(cos(a) * 4.05, AP + 0.35 + sin(a) * 4.05))
	p.append_array([v2(-4.05, AP), v2(-NAVE, AP)])
	var hole := Cd.rect2(-3.0, 14.0, 3.0, 17.0)
	Rooms.flat_hole(k, "mb.wh", p, hole, DAIS)
	k.flat("fi.starb", hole, DAIS)
	k.band("brass", Cd.rect2(-3.05, 13.95, 3.05, 17.05), hole, DAIS + 0.0015)
	k.sol_box(-NAVE, -0.2, DZ, NAVE, DAIS, 24.0)
	# six risers, white with a gilt nosing, a crimson runner down the middle
	var n := 6
	var rise := DAIS / n
	for j in n:
		var zz := DZ - 0.36 * (n - 1 - j)
		var y := rise * (j + 1)
		var x := 4.4
		k.quad("mb.wh", Vector3(-x, y - rise, zz), Vector3(x, y - rise, zz), Vector3(x, y, zz), Vector3(-x, y, zz), Vector3.FORWARD)
		if j < n - 1:
			k.quad("mb.wh", Vector3(-x, y, zz), Vector3(x, y, zz), Vector3(x, y, zz + 0.36), Vector3(-x, y, zz + 0.36), Vector3.UP)
		k.bx("gilt", -x, y - 0.035, zz - 0.012, x, y + 0.004, zz + 0.03, 0.0, "ews")
		k.quad("rp.cr", Vector3(-1.3, y - rise + 0.004, zz - 0.014), Vector3(1.3, y - rise + 0.004, zz - 0.014), Vector3(1.3, y + 0.007, zz - 0.014), Vector3(-1.3, y + 0.007, zz - 0.014), Vector3.FORWARD)
		k.quad("rp.cr", Vector3(-1.3, y + 0.007, zz - 0.014), Vector3(1.3, y + 0.007, zz - 0.014), Vector3(1.3, y + 0.007, zz + (0.36 if j < n - 1 else 1.0)), Vector3(-1.3, y + 0.007, zz + (0.36 if j < n - 1 else 1.0)), Vector3.UP)
		k.tube("brass", PackedVector3Array([Vector3(-1.42, y - rise + 0.03, zz - 0.02), Vector3(1.42, y - rise + 0.03, zz - 0.02)]), 0.012, 8, true)
	k.sol_hull(PackedVector3Array([Vector3(-4.4, 0, DZ - 0.36 * n + 0.10), Vector3(4.4, 0, DZ - 0.36 * n + 0.10), Vector3(-4.4, DAIS, DZ + 0.1), Vector3(4.4, DAIS, DZ + 0.1), Vector3(-4.4, 0, DZ + 0.1), Vector3(4.4, 0, DZ + 0.1)]))
	for s: float in [-1.0, 1.0]:
		var x0 := s * 4.4
		var x1 := s * 6.5
		k.sb("jad", minf(x0, x1), 0.0, DZ - 1.95, maxf(x0, x1), 0.62, DZ + 0.02, 0.02, "bs")
		k.sweep("gilt", Cd.rect2(minf(x0, x1), DZ - 1.95, maxf(x0, x1), DZ + 0.01), PackedVector2Array([v2(0.0, -0.05), v2(-0.03, -0.04), v2(-0.03, -0.01), v2(0.0, 0.0)]), 0.62, {"closed": true})
		k.put(Parts.glyptodont(k, 1.9, "gilt", "bron", "gbeat"), Transform3D(Basis(Vector3.UP, PI - s * 0.22), Vector3(s * 5.45, 0.62, DZ - 1.0)))
		# the dais' front beside the steps, a low rail over it
		k.quad("mb.wh", Vector3(x1, 0, DZ), Vector3(s * NAVE, 0, DZ), Vector3(s * NAVE, DAIS, DZ), Vector3(x1, DAIS, DZ), Vector3.FORWARD)
		k.quad("mb.wh", Vector3(x0, 0.6, DZ), Vector3(x1, 0.6, DZ), Vector3(x1, DAIS, DZ), Vector3(x0, DAIS, DZ), Vector3.FORWARD)
		k.bx("gilt", minf(x0, s * NAVE), DAIS - 0.035, DZ - 0.012, maxf(x0, s * NAVE), DAIS + 0.004, DZ + 0.03, 0.0, "ews")
		k.parapet("mb.wh", "ja.wh", PackedVector3Array([Vector3(s * 4.6, DAIS, DZ + 0.14), Vector3(s * 9.4, DAIS, DZ + 0.14)]), 0.72, {"gold": "gilt", "bay": 1.2})
		# up to it from the aisle, within the arch
		for j in 6:
			var xx := s * (12.35 - 0.30 * j)
			var y := rise * (j + 1)
			var g := s * (12.35 - 0.30 * (j + 1)) if j < 5 else s * NAVE
			k.quad("mb.wh", Vector3(xx, y - rise, 14.4), Vector3(xx, y - rise, 17.8), Vector3(xx, y, 17.8), Vector3(xx, y, 14.4), Vector3(s, 0, 0))
			k.quad("mb.wh", Vector3(xx, y, 14.4), Vector3(xx, y, 17.8), Vector3(g, y, 17.8), Vector3(g, y, 14.4), Vector3.UP)
			k.bx("gilt", minf(xx, xx - s * 0.03), y - 0.03, 14.4, maxf(xx, xx + s * 0.010), y + 0.003, 17.8, 0.0, "ns")
		k.sol_hull(PackedVector3Array([Vector3(s * 12.6, 0, 14.4), Vector3(s * 12.6, 0, 17.8), Vector3(s * 10.8, DAIS, 14.4), Vector3(s * 10.8, DAIS, 17.8), Vector3(s * NAVE, DAIS, 14.4), Vector3(s * NAVE, DAIS, 17.8), Vector3(s * NAVE, 0, 14.4), Vector3(s * NAVE, 0, 17.8)]))


# ------------------------------------------------------------------ what stands in it
static func _furniture(z: Node3D, k: Cd) -> void:
	var up := Basis.IDENTITY
	# the ring of lamps over the stone, and the red thread: from the petitioner's wrist to the crown of the vault and down to the Sultan's hand
	k.put(Parts.wheel_lamp(k, 3.0, 40, 14.6), Transform3D(up, Vector3(0, 23.6, STONE)))
	z.omni(Vector3(0, 9.3, STONE), WARM, 3.4, 17.0, {"role": "eve", "by": 0.25, "gi": 1.3})
	var st := Vector3(0.0, 0.0, STONE + 1.55)
	k.push(Transform3D(up, st))
	k.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.19, 0.0), v2(0.20, 0.03), v2(0.12, 0.06), v2(0.05, 0.12), v2(0.035, 0.30), v2(0.055, 0.36), v2(0.03, 0.42), v2(0.026, 0.86), v2(0.07, 0.90), v2(0.09, 0.925), v2(0.0, 0.93)]), 24)
	k.lathe("sk.cr", PackedVector2Array([v2(0.02, 0.94), v2(0.055, 0.95), v2(0.085, 1.02), v2(0.085, 1.08), v2(0.055, 1.15), v2(0.02, 1.16)]), 20)
	k.lathe("gilt", PackedVector2Array([v2(0.022, 1.155), v2(0.045, 1.17), v2(0.03, 1.20), v2(0.0, 1.25)]), 16)
	k.sol_cyl(Vector3.ZERO, 0.16, 1.2)
	k.pop()
	k.lathe_z("gilt", Vector3(0, 23.15, STONE + 1.45), 0.16, 0.10, 20)
	k.tube("vt.cr", PackedVector3Array([st + Vector3(0.05, 1.08, 0), Vector3(0.03, 23.2, STONE + 1.5)]), 0.011, 6)
	k.tube("vt.cr", PackedVector3Array([Vector3(-0.03, 23.2, STONE + 1.52), Vector3(-1.10, 6.2, 17.05), Vector3(-1.72, DAIS + 0.40 + Regalia.BEAK.y + 0.02, 17.32), Vector3(-1.75, DAIS + 1.30, 17.36), Vector3(-1.45, DAIS + 0.99, 17.62), Vector3(-0.70, DAIS + 1.00, 17.85)]), 0.011, 6)
	# the throne
	k.put(Regalia.throne(k), Transform3D(Basis(Vector3.UP, PI), Vector3(0, DAIS, 18.55)))
	k.put(Parts.rug(k, z.mats.call("pic", "rg.river", 4.4, 2.6), 4.4, 2.6, "rp.nv"), Transform3D(Basis(Vector3.UP, PI), Vector3(0, DAIS + 0.002, 15.5)))
	for s: float in [-1.0, 1.0]:
		z.prop("xanadu_court_lamp_tree", Vector3(s * 3.9, DAIS, 17.6), PI, 1.25)
		z.omni(Vector3(s * 3.9, DAIS + 2.3, 17.2), WARM, 1.6, 7.0, {"role": "eve", "by": 0.8})
		z.prop("xanadu_court_incense_burner", Vector3(s * 2.9, DAIS, 14.6), PI)
		z.prop("xanadu_court_low_table", Vector3(s * 2.55, DAIS, 16.6), PI)
		for q in 4:      # the standards of the eight houses, in the round's order from the west wall to the east
			k.put(Regalia.standard(k, HUES[3 - q] if s < 0.0 else HUES[4 + q]), Transform3D(Basis(Vector3.UP, PI), Vector3(s * (5.3 + 1.2 * q), DAIS, DZ + 0.62)))
		# the court's places: a long carpet either side of the river, cushions in the order of rank
		for q in 2:
			var zz := -13.2 + 8.8 * q + 4.4 * 0.0
			k.put(Parts.rug(k, z.mats.call("pic", "rg.andes", 1.9, 7.2), 1.9, 7.2, "rp." + ["cr", "bl"][q]), Transform3D(up, Vector3(s * 7.7, 0.002, zz + 2.0 + 2.4)))
		for j in 13:
			var zz := -11.6 + 1.22 * j
			var hue: String = ["cr", "sf", "go", "gr", "tq", "bl", "vi"][(j + (3 if s > 0 else 0)) % 7]
			k.put(Parts.cushion(k, ("vt." if j % 2 == 0 else "da.") + hue, 0.72, 0.72, 0.20), Transform3D(Basis(Vector3.UP, s * PI * 0.5 + 0.13 * sin(j * 2.3 + s)), Vector3(s * 7.95 + 0.06 * sin(j * 5.1), 0.012, zz)))
		z.prop("xanadu_court_censer", Vector3(s * 8.3, 0, 5.6), 0.0)
	# the clerk of the thread and the one who puts it into the envoy's tongue
	z.prop("xanadu_works_scribe_desk", Vector3(-5.6, 0, STONE + 0.6), PI * 0.5)
	z.prop("xanadu_court_desk", Vector3(5.7, 0, STONE + 0.6), -PI * 0.5)
	z.prop("xanadu_court_ledger_chest", Vector3(-7.4, 0, STONE + 2.3), PI * 0.5)
	z.prop("xanadu_common_scroll_rack", Vector3(9.55, 0, STONE + 2.3), -PI * 0.5)


# ------------------------------------------------------------------ behind the throne
static func _back(z: Node3D, k: Cd) -> void:
	# the dock: its floor rises to the dais' height, for he is never seen to climb
	var lac := {"bands": [[0.0, 2.3, "lq.cr"], [2.3, 2.38, "gilt", 0.02], [2.38, 99.0, "pt.sf"]], "corn": {"mould": "lq.nv", "h": 0.24, "d": 0.16}, "ceil": {"k": "beams", "beam": "lq.nv", "board": "wd.cr", "gap": 1.0}, "floor": {"key": "maho"}}
	var r := Rooms.rec(z, "decree.dock")
	var way := 1.6
	for s: float in [-1.0, 1.0]:
		k.flat("maho", Cd.rect2(minf(s * way, s * 5.0), 24.0, maxf(s * way, s * 5.0), 30.0), 0.0)
		k.quad("lq.cr", Vector3(s * way, -0.01, 24.0), Vector3(s * way, -0.01, 30.0), Vector3(s * way, 0.0, 30.0), Vector3(s * way, DAIS, 24.0), Vector3(s, 0, 0))
		k.tube("gilt", PackedVector3Array([Vector3(s * way, DAIS + 0.95, 24.1), Vector3(s * way, 0.95, 29.9)]), 0.03, 10, true)
		for j in 5:
			var t := (j + 0.5) / 5.0
			k.tube("gilt", PackedVector3Array([Vector3(s * way, DAIS * (1.0 - t), 24.0 + 6.0 * t), Vector3(s * way, DAIS * (1.0 - t) + 0.95, 24.0 + 6.0 * t)]), 0.02, 8)
	k.sol_floor(Cd.rect2(-5, 24, 5, 30), 0.0)
	k.quad("rugt", Vector3(-way, DAIS, 23.0), Vector3(way, DAIS, 23.0), Vector3(way, DAIS, 24.0), Vector3(-way, DAIS, 24.0), Vector3.UP)
	k.quad("rugt", Vector3(-way, DAIS, 24.0), Vector3(way, DAIS, 24.0), Vector3(way, 0.0, 30.0), Vector3(-way, 0.0, 30.0), Vector3(0, 6.0, DAIS).normalized())
	k.sol_hull(PackedVector3Array([Vector3(-way, -0.2, 22.9), Vector3(way, -0.2, 22.9), Vector3(-way, DAIS, 22.9), Vector3(way, DAIS, 22.9), Vector3(-way, DAIS, 24.0), Vector3(way, DAIS, 24.0), Vector3(-way, 0.0, 30.1), Vector3(way, 0.0, 30.1), Vector3(-way, -0.2, 30.1), Vector3(way, -0.2, 30.1)]))
	r["walls"] = Rooms.walls(z, r, lac, {"more": {}, "win": {}})
	var top := Rooms.cornice(k, r["poly"], 4.6, lac["corn"])
	Rooms.ceiling(z, r, top, 4.6, lac["ceil"])
	k.put(Parts.glass_lamp(k, 1.3, 1.3), Transform3D(Basis.IDENTITY, Vector3(0, 4.55, 27.2)))
	z.omni(Vector3(0, 3.2, 27.2), WARM, 1.7, 7.0, {})
	for q: Array in [["xanadu_common_robe_rack", -4.4, 25.2, 90.0], ["xanadu_common_bench", 4.4, 26.3, -90.0], ["xanadu_common_bench", -4.4, 28.6, 90.0], ["xanadu_common_stool", 3.9, 29.2, 200.0]]:
		z.prop(q[0], Vector3(q[1], 0, q[2]), deg_to_rad(q[3]))
	# the robing room
	var rob := Rooms.dress(z, "decree.robing", {"floor": {"key": "maho", "border": [[0.3, "mb.wh"]]}, "bands": [[0.0, 0.9, "lq.nv"], [0.9, 0.96, "gilt", 0.016], [0.96, 99.0, "da.cr"]], "corn": {"steps": ["pt.wh", "pt.go"], "n": 3, "gold": "gilt"},
		"ceil": {"k": "flat", "key": "gceil", "border": [[0.4, "pt.nv"]]}, "frieze": {"ids": ["thread"], "y": 3.35, "h": 0.32, "key": "ink.r"}})
	Rooms.furnish(z, rob, [["xanadu_common_robe_rack", -4.2, 1.6, 90], ["xanadu_common_robe_rack", -4.2, -1.4, 90], ["xanadu_court_dowry_chest", -1.6, -2.45, 0], ["xanadu_court_cabinet", 1.4, -2.45, 0], ["xanadu_common_stool", 0.4, 0.2, 30], ["xanadu_court_low_table", 2.3, 1.4, 0], ["xanadu_court_screen", 3.0, -0.8, -40]])
	k.put(Parts.rug(k, z.mats.call("pic", "rg.eye", 2.4, 3.6), 2.4, 3.6, "rp.cr"), Transform3D(Basis(Vector3.UP, PI * 0.5), Rooms.p3(rob, 0, 0.002, 0)))
	k.put(Parts.star_lamp(k, 0.3, 1.5), Transform3D(Basis.IDENTITY, Rooms.p3(rob, 0, 4.55, 0)))
	z.omni(Rooms.p3(rob, 0, 3.0, 0), WARM, 1.9, 7.0, {})
	# the closet from which one listens: dark, one cushion, one hole
	var cl := Rooms.dress(z, "decree.closet", {"floor": {"key": "maho"}, "bands": [[0.0, 99.0, "pt.pl"]], "ceil": {"k": "flat", "key": "pt.bk"}, "skip": []})
	k.put(Parts.cushion(k, "vt.pl", 0.8, 0.8, 0.22), Transform3D(Basis.IDENTITY, Rooms.p3(cl, -0.2, 0.01, -1.9)))
	Rooms.furnish(z, cl, [["xanadu_court_low_table", 0.9, -1.8, 0], ["xanadu_common_stool", 1.2, 1.2, 0]])
	k.put(Parts.stand_lamp(k, 0.55), Transform3D(Basis.IDENTITY, Rooms.p3(cl, 1.5, 0.0, -0.4)))
	z.omni(Rooms.p3(cl, 1.5, 0.75, -0.4), WARM, 0.5, 4.0, {})
	# the gong and the hour
	var go := Rooms.dress(z, "decree.gongs", {"floor": {"key": "cal"}, "bands": [[0.0, 1.2, "jad"], [1.2, 1.25, "gilt", 0.014], [1.25, 99.0, "pt.wh"]], "corn": {"mould": "gilt", "h": 0.14, "d": 0.10}, "ceil": {"k": "beams", "beam": "lq.gr", "board": "wd.wh", "gap": 1.0}})
	Rooms.furnish(z, go, [["xanadu_common_alarm_gong", 0.0, -2.0, 0], ["xanadu_common_water_clock", -1.5, 0.9, 90], ["xanadu_common_stool", 0.9, 0.2, 200], ["xanadu_common_wall_shelves", 1.95, 0.6, -90]])
	k.put(Parts.glass_lamp(k, 1.4, 1.2), Transform3D(Basis.IDENTITY, Rooms.p3(go, 0, 4.5, 0)))
	z.omni(Rooms.p3(go, 0, 3.1, 0), WARM, 1.6, 6.0, {})


# ------------------------------------------------------------------ light
static func _light(z: Node3D, k: Cd) -> void:
	var W := Plan.WHEEL_WIN
	var fr := Transform3D(Basis.IDENTITY, Vector3(0, W.x, Z0 - 0.72))
	z.glass_sun("Noon", fr, 10.0, 10.0, "gl_wheel", 130.0, Vector3(-10, 0, Z0), Vector3(10, 24, 18.6), {"k": 0.0021, "round": true, "back": 2.6, "back_r": 20.0, "floor": 0.0})
	z.area(Vector3(0, W.x, Z0 + 0.12), Vector3(0, -0.10, 1.0).normalized(), 7.6, 7.6, Color(1.0, 0.80, 0.68), 0.6, 60.0, {"role": "day", "spec": 0.4, "fog": 0.0})
	z.area(Vector3(0, 3.9, Z0 + 0.10), Vector3(0, 0, 1), 4.2, 7.2, Color(0.84, 0.93, 1.0), 0.6, 44.0, {"role": "day", "spec": 0.6, "fog": 0.15})
	# the gold over the throne has its own lamps, on the ledge where the picture ends; and one from the gallery finds the throne
	for s: float in [-1.0, 0.0, 1.0]:
		z.omni(Vector3(s * 2.9, 8.9, AP + 1.0 + (1.6 if s == 0.0 else 0.0)), Color(1.0, 0.74, 0.42), 1.5, 8.0, {"role": "eve", "by": 0.75, "spec": 0.8})
	z.spot(Vector3(0, 12.6, 1.5), Vector3(0, 2.4, 18.6), Color(1.0, 0.86, 0.66), 9.0, 30.0, 15.0, {"shadow": true, "role": "eve", "by": 0.8, "size": 0.15, "att": 0.6, "fog": 0.4})
	for s: float in [-1.0, 1.0]:      # after dark the vault is lit from its cornice
		for j in 2:
			z.area(Vector3(s * 9.2, SPRING + 0.1, -11.0 + 18.0 * j), Vector3(-s * 0.45, 1.0, 0).normalized(), 0.35, 14.0, WARM, 5.0, 22.0, {"role": "eve", "by": 0.0, "spec": 0.0, "fog": 0.2})
	z.bounce(Vector3(0, 11.9, 4.0), Vector3(36.4, 28.0, 54.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(0, 7.0, -8.0), Vector3(20.4, 28.0, 28.0), {"box": true, "interior": true, "off": Vector3(0, -4.0, 0)})
	z.probe(Vector3(0, 7.0, 12.0), Vector3(20.4, 28.0, 22.0), {"box": true, "interior": true, "off": Vector3(0, -4.0, 0)})
