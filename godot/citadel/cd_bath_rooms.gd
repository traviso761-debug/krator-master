extends RefCounted
## THE BATH'S OTHER ROOMS (2026-12-25; the undressing hall and the hot room are in cd_z_bath.gd). One quiet image to a room, and in each of them the water does the
## work: in the warm room, which has no corner, it carries the lamps round and throws their light on the wall; in the cold one it is the other half of five rings; in
## the Sultan's it has no edge, and his windows go down into the floor. Between them a room of paper with the shadows of leaves; and behind the wall seven days of wood.
## Chord: white lime, grey stone and black, undyed linen, dark bronze. Axes: the zone's own (172, 0, 120): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Old := preload("res://citadel/cd_old.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(1.0, 0.98, 0.94)
const FIRE := Color(1.0, 0.50, 0.18)
const EVE := {"role": "eve", "by": 0.0}
const FAR_BIT := 18                      # (the Sunless Sea's layer: what is seen in still water here. The two are never seen together)
const LIME := "lime.w"
const GREY := "mb.#7c8082"
const SLATE := "mb.#3d454b"
const DARK := "mb.#2c3134"
const WOOD := "wd.#8a806c"
const CLOTH := "mu.#c4bba8"
const DOOR := {"head": "round", "n": 16, "orders": [[0.14, -0.05, "slab"], [0.06, 0.04, "slab"]], "rev": "slab", "sill": "slab"}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_rest(z)
	_jar(z)
	_rings(z)
	_pool(z)
	_fire(z)


# ------------------------------------------------------------------ what they share
## a floor of sawn slabs, w by l (l along z), each from another part of the stone, in half bond, and between them a joint of nothing. o: holes, joint, along (true: they
## lie the other way), under
static func slabs(k: Cd, key: String, poly: PackedVector2Array, w: float, l: float, y: float, seed_ := 1, o := {}) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var g: float = float(o.get("joint", 0.005)) * 0.5
	var along: bool = o.get("along", false)
	var holes: Array = o.get("holes", [])
	var b := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		b = b.expand(p)
	for q: PackedVector2Array in Rooms.cut(poly, holes):
		k.flat(str(o.get("under", "pt.#1a1815")), q, y - 0.004)
	var from: Vector2 = o.get("from", b.get_center() - v2(w * 0.5, l * 0.5))
	var sx := l if along else w
	var sz := w if along else l
	for i in range(floori((b.position.x - from.x) / sx) - 1, ceili((b.end.x - from.x) / sx) + 1):
		for j in range(floori((b.position.y - from.y) / sz) - 1, ceili((b.end.y - from.y) / sz) + 1):
			var x := from.x + sx * (i + (0.5 if along and posmod(j, 2) == 1 else 0.0))
			var t := from.y + sz * (j + (0.5 if not along and posmod(i, 2) == 1 else 0.0))
			var uo := v2(rng.randf(), rng.randf()) * 9.0
			var list: Array = Geometry2D.intersect_polygons(poly, Cd.rect2(x + g, t + g, x + sx - g, t + sz - g))
			for h: PackedVector2Array in holes:
				var next: Array = []
				for e: PackedVector2Array in list:
					next.append_array(Geometry2D.clip_polygons(e, h))
				list = next
			for e: PackedVector2Array in list:
				if absf(Cd.area2(e)) > 4e-4:
					k.flat(key, e, y, true, uo)


## a clay dish with its flame, on a stone that stands in the water: the stone
static func _foot(k: Cd) -> String:
	if not k.has_part("bathfoot"):
		var p := k.piece("bathfoot", 60.0)
		p.lathe("basp", PackedVector2Array([v2(0.115, -0.24), v2(0.100, -0.03), v2(0.088, 0.0), v2(0.0, 0.0)]), 14)
	return "bathfoot"


## a pair of clogs, for the wet
static func clogs(k: Cd) -> String:
	if k.has_part("bath_clog"):
		return "bath_clog"
	var p := k.piece("bath_clog", 30.0)
	for s: float in [-0.075, 0.075]:
		p.bx(WOOD, s - 0.045, 0.045, -0.12, s + 0.045, 0.065, 0.12, 0.006)
		p.bx(WOOD, s - 0.045, 0.0, -0.08, s + 0.045, 0.045, -0.055, 0.0)
		p.bx(WOOD, s - 0.045, 0.0, 0.045, s + 0.045, 0.045, 0.07, 0.0)
		var band := PackedVector3Array()
		for j in 7:
			var a := PI * j / 6.0
			band.append(Vector3(s + cos(a) * 0.045, 0.062 + sin(a) * 0.048, -0.05))
		p.tube("le.#3f2313", band, 0.010, 5)
	return "bath_clog"


## a low stool of staves
static func stool(k: Cd) -> String:
	if k.has_part("bath_stool"):
		return "bath_stool"
	var p := k.piece("bath_stool", 60.0)
	p.lathe("stave", PackedVector2Array([v2(0.17, 0.0), v2(0.18, 0.02), v2(0.185, 0.26), v2(0.16, 0.28), v2(0.15, 0.26), v2(0.0, 0.25)]), 18)
	for y: float in [0.06, 0.21]:
		p.lathe("bron", PackedVector2Array([v2(0.184, y - 0.012), v2(0.190, y), v2(0.186, y + 0.012)]), 18)
	return "bath_stool"


## a lamp on a thin stem of bronze, h high: one flame
static func stem(k: Cd, h := 1.35) -> String:
	var nm := "bathstem_%d" % int(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	k.shadeless(nm)
	p.lathe("bron", PackedVector2Array([v2(0.13, 0.0), v2(0.13, 0.012), v2(0.05, 0.030), v2(0.014, 0.075), v2(0.011, 0.12), v2(0.009, h - 0.06), v2(0.014, h - 0.045), v2(0.062, h - 0.010), v2(0.066, h + 0.004), v2(0.058, h + 0.004), v2(0.0, h - 0.018)]), 16)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, h), v2(0.0095, h + 0.012), v2(0.0105, h + 0.026), v2(0.006, h + 0.048), v2(0.0, h + 0.070)]), 8)
	return nm


# ------------------------------------------------------------------ the cooling room
## two walls of paper with the shadows of leaves going over them, low beds, tea: nothing else
static func _rest(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.rest")
	Rooms.floor_(z, r, {"key": "scrub", "border": [[0.5, "slab"], [0.04, "beam"]]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.46, "beam"], [0.46, 4.3, "paper"], [4.3, 4.46, "beam"], [4.46, 99.0, LIME]], "door": {"g": DOOR}}, {"only": [0, 3]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.16, "beam"], [0.16, 4.3, LIME], [4.3, 4.46, "beam"], [4.46, 99.0, LIME]], "door": {"g": DOOR}}, {"only": [1, 2]})
	r["top"] = r["poly"]
	Rooms.ceiling(z, r, r["poly"], 6.0, {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.16, "w": 0.15, "h": 0.20, "board": LIME})
	for j: int in [0, 3]:
		Sets.on(z, r, j, func(L: float) -> void:
			var n := roundi(L / 1.0)
			for i in n + 1:
				var x := -L * 0.5 + L * i / n
				k.bx("beam", x - 0.032, 0.46, 0.0, x + 0.032, 4.3, 0.06, 0.006)
			for y: float in [0.46 + 0.96, 0.46 + 1.92, 0.46 + 2.88]:
				k.bx("beam", -L * 0.5, y - 0.013, 0.0, L * 0.5, y + 0.013, 0.036, 0.0)
			k.bx("beam", -L * 0.5, 0.40, 0.0, L * 0.5, 0.48, 0.10, 0.008))
	z.area(Vector3(-21, 2.4, -20.86), Vector3(0, -0.08, 1), 13.0, 3.6, Color(1.0, 0.98, 0.90), 0.42, 11.0, {"role": "day", "gi": 1.3, "fog": 0.3, "spec": 0.2})
	z.area(Vector3(-27.86, 2.4, -15), Vector3(1, -0.08, 0), 11.0, 3.6, Color(1.0, 0.98, 0.90), 0.36, 10.0, {"role": "day", "gi": 1.2, "fog": 0.3, "spec": 0.2})
	z.area(Vector3(-21, 2.4, -20.8), Vector3(0, -0.08, 1), 13.0, 3.2, Color(1.0, 0.80, 0.52), 0.12, 9.0, {"role": "eve", "by": 0.0, "gi": 1.2, "fog": 0.2})
	# the beds: low, pale, each as its sleeper left it
	var beds := [[-26.9, -18.2, 90.0], [-26.9, -15.0, 90.0], [-26.9, -11.8, 90.0], [-23.6, -19.9, 0.0], [-20.4, -19.9, 0.0], [-17.2, -19.9, 0.0]]
	for j in beds.size():
		var q: Array = beds[j]
		k.push(Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), Vector3(q[0], 0, q[1])))
		for s: float in [-0.44, 0.44]:
			k.bx(WOOD, -1.05, 0.12, s - 0.035, 1.05, 0.22, s + 0.035, 0.008)
			for x: float in [-0.95, 0.95]:
				k.bx(WOOD, x - 0.04, 0.0, s - 0.04, x + 0.04, 0.24, s + 0.04, 0.006)
		for i in 9:
			k.bx(WOOD, -0.98 + 0.245 * i - 0.04, 0.19, -0.42, -0.98 + 0.245 * i + 0.04, 0.215, 0.42, 0.0, "b")
		k.put(Parts.cushion(k, CLOTH, 2.0, 0.86, 0.14, CLOTH), Transform3D(Basis.IDENTITY, Vector3(0, 0.215, 0)))
		k.put(Parts.bolster(k, CLOTH, 0.11, 0.7, CLOTH), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.82, 0.45, 0)))
		k.sol_box(-1.05, 0.0, -0.46, 1.05, 0.36, 0.46)
		if j % 2 == 0:      # a towel thrown off
			Parts.cloth(k, "tow.%d" % [0, 1, 3][j / 2], 0.95, 1.3, 12, 20, func(u: float, v: float) -> Vector3:
				var over := maxf(0.0, (u - 0.5) * 1.1 - 0.12)
				return Vector3(0.75 - v * 1.05 + 0.05 * sin(u * 6.0), 0.372 - 0.85 * maxf(0.0, over - 0.02) + 0.03 * sin(v * 13.0 + u * 4.0) * sin(u * 9.0) + 0.015, (u - 0.5) * 0.92 + 0.02 * sin(v * 9.0)), true, true)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(-19.9, 0, -14.4)))
	for q: Array in [[-2.0, -2.0, 2.0, -0.55], [-2.0, 0.55, 2.0, 2.0], [-2.0, -0.55, -0.55, 0.55], [0.55, -0.55, 2.0, 0.55]]:
		k.sb(WOOD, q[0], 0.0, q[1], q[2], 0.26, q[3], 0.010)
		k.bx("plait", float(q[0]) + 0.05, 0.26, float(q[1]) + 0.05, float(q[2]) - 0.05, 0.292, float(q[3]) - 0.05, 0.008)
	k.bx("beam", -0.62, 0.20, -0.62, 0.62, 0.31, -0.50, 0.008)
	k.bx("beam", -0.62, 0.20, 0.50, 0.62, 0.31, 0.62, 0.008)
	k.bx("beam", -0.62, 0.20, -0.50, -0.50, 0.31, 0.50, 0.008)
	k.bx("beam", 0.50, 0.20, -0.50, 0.62, 0.31, 0.50, 0.008)
	k.flat("ash", Cd.rect2(-0.52, -0.52, 0.52, 0.52), 0.16)
	for j in 9:
		k.ball("g.ember" if j % 2 else "pt.bk", Vector3(0.10 * sin(j * 2.1), 0.18, 0.10 * cos(j * 2.9)), 0.045, 8, 0.7)
	k.tube("iron", PackedVector3Array([Vector3(0, 5.7, 0), Vector3(0, 1.10, 0)]), 0.010, 6)      # the kettle hangs from the beams, and a crosspiece holds it as high as it should
	k.bx("beam", -0.20, 1.36, -0.022, 0.20, 1.42, 0.022, 0.010)
	k.tube("iron", Cd.bend(PackedVector3Array([Vector3(-0.16, 0.66, 0), Vector3(-0.15, 0.95, 0), Vector3(0, 1.10, 0), Vector3(0.15, 0.95, 0), Vector3(0.16, 0.66, 0)]), 0.10, 4), 0.010, 6)
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.44), v2(0.12, 0.45), v2(0.20, 0.53), v2(0.20, 0.61), v2(0.13, 0.70), v2(0.05, 0.71), v2(0.03, 0.74), v2(0.0, 0.76)]), 20)
	k.tube("iron", PackedVector3Array([Vector3(0, 0.58, 0.17), Vector3(0, 0.64, 0.28), Vector3(0, 0.72, 0.32)]), [0.030, 0.022, 0.014], 8, true)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var R := 1.42
		k.put(Parts.cushion(k, CLOTH if j % 2 else "mu.#aaa18d", 0.56, 0.56, 0.10, CLOTH if j % 2 else "mu.#aaa18d"), Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * R, 0.292, sin(a) * R)))
		if j % 3 != 1:
			k.put(Parts.cup(k, "gz.#38382f", 0.055), Transform3D(Basis.IDENTITY, Vector3(cos(a + 0.2) * 0.92, 0.292, sin(a + 0.2) * 0.92)))
	k.pop()
	z.omni(Vector3(-19.9, 0.62, -14.4), Color(1.0, 0.55, 0.25), 0.30, 4.0, {"gi": 0.8, "fog": 0.2, "flick": 1.0})
	Garden.steam(z, Vector3(-19.9, 0.85, -14.05), 0.12, {"n": 8, "size": 0.5, "up": 0.35, "a": 0.10, "life": 3.0, "far": 16.0})
	z.prop("xanadu_common_water_clock", Vector3(-15.1, 0, -19.9), -PI * 0.5 + 0.4, 1.0, {"lacquer": "wal", "gold": "brass"})
	k.sb(WOOD, -27.7, 0.0, -9.75, -25.4, 0.42, -9.2, 0.012)      # a low chest by the door, and what is put on it every morning
	for j in 5:
		k.put(Stores._fold(k, j), Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 3.0)), Vector3(-27.42 + 0.44 * j, 0.42, -9.47)))
	Sets.stand(z, r, 5.9, 0.0, 1.35, 0.30, 5.0, {"key": "beam", "glow": "g.oil", "role": {"role": "eve", "by": 0.0}})
	Sets.pot(z, r, "fern.d", 5.8, -2.9, 0.42, "cu.#55514a", "cu.#55514a", 0.9)
	z.probe(Vector3(-21, 2.4, -15), Vector3(14, 6, 12), {"interior": true, "box": true})
	z.thing({"id": "bath.leaves", "p": Vector3(-24.0, 1.9, -20.8), "kind": "look"})
	z.thing({"id": "bath.bed", "p": Vector3(-26.9, 0.5, -15.0), "kind": "sit"})
	z.thing({"id": "bath.tea", "p": Vector3(-19.9, 0.7, -14.4), "kind": "take"})
	z.thing({"id": "bath.clock", "p": Vector3(-15.1, 1.5, -19.9), "kind": "look"})


# ------------------------------------------------------------------ the warm room: the Jar
## A ROOM WITHOUT A CORNER, rubbed as smooth as the inside of a jar, and dark. All the light there is comes off its own water: a stream as wide as a foot is long runs
## round it at the foot of the bench, and in the stream, on stones, stand thirty small flames, one between every two that sit there. In the middle of the crown
## hangs the plummet it was built by; about every breath and a half a drop falls from it into a bowl.
## Its plan is a square that has been rounded until nobody can say where it turns: |x/X|^5 + |z/Z|^5 = 1. s: metres along the wall as whoever stands inside reads
## it, from the south over the west; y: up it
const JC := Vector2(-7.6, 0.2)
const JX := 5.0
const JZ := 6.8
const JN := 5.0
const J0 := 1.7                          # so high the wall stands upright ...
const J1 := 3.6                          # ... and so much higher it has closed
const JE := 2.3
const JLOW := -0.07                      # the stream
const JIN := 1.20                        # how far from the wall the floor begins
static var _table := {}


static func _e(a: float) -> Vector2:
	var d := v2(-sin(a), cos(a))
	return d * pow(pow(absf(d.x) / JX, JN) + pow(absf(d.y) / JZ, JN), -1.0 / JN)


static func _round() -> Dictionary:
	if _table.is_empty():
		var S := PackedFloat32Array([0.0])
		var last := _e(0.0)
		var sum := 0.0
		for i in range(1, 2881):
			var e := _e(TAU * i / 2880.0)
			sum += e.distance_to(last)
			last = e
			S.append(sum)
		_table = {"s": S, "len": sum}
	return _table


## where s lies: [the place on the plan, measured from the middle; the way out of the wall there (its length counts: see `_jp`)]
static func _js(s: float) -> Array:
	var S: PackedFloat32Array = _round()["s"]
	var L: float = _round()["len"]
	s = fposmod(s, L)
	var i := clampi(S.bsearch(s), 1, S.size() - 1)
	var e := _e(TAU * (i - 1 + (s - S[i - 1]) / maxf(1e-6, S[i] - S[i - 1])) / 2880.0)
	return [e, v2(pow(absf(e.x) / JX, JN - 1.0) * signf(e.x) / JX, pow(absf(e.y) / JZ, JN - 1.0) * signf(e.y) / JZ)]


static func _jf(y: float) -> float:
	return 1.0 if y <= J0 else pow(maxf(0.0, 1.0 - pow(minf((y - J0) / J1, 1.0), JE)), 1.0 / JE)


## a place on the wall, `lift` in front of it: [where, the way it looks]
static func _jp(at: Array, y: float, lift := 0.0) -> Array:
	var f := _jf(y)
	var e: Vector2 = at[0]
	var g: Vector2 = at[1]
	var u := maxf(0.0, (y - J0) / J1)
	var F := pow(f, JE - 1.0)
	var n := -Vector3(F * g.x, pow(u, JE - 1.0) / J1, F * g.y).normalized()
	return [Vector3(JC.x + e.x * f, y, JC.y + e.y * f) + n * lift, n]


## `d` in from the wall's foot at s, on the plan
static func _jin(s: float, d: float) -> Vector2:
	var q := _js(s)
	return JC + (q[0] as Vector2) - (q[1] as Vector2).normalized() * d


## where along the wall the middle of the doorway at p lies
static func _where(p: Vector2) -> float:
	var S: PackedFloat32Array = _round()["s"]
	var q := p - JC
	var a := fposmod(atan2(-q.x, q.y), TAU) / TAU * 2880.0
	var i := mini(int(a), 2879)
	return lerpf(S[i], S[i + 1], a - i)


## pieces of the wall, given as polygons in (s, y)
static func _cover(k: Cd, key: String, polys: Array, lift: float) -> void:
	var b: Variant = k.buf(key)
	for q: PackedVector2Array in polys:
		var tri := Geometry2D.triangulate_polygon(q)
		if tri.is_empty():
			continue
		var base: int = b.v.size()
		var P := PackedVector3Array()
		var N := Vector3.ZERO
		for c in q:
			var at := _js(c.x)
			var w := _jp(at, c.y, lift)
			var n: Vector3 = (k.xf.basis * (w[1] as Vector3)).normalized()
			var g: Vector2 = (at[1] as Vector2).normalized()
			var t: Vector3 = (k.xf.basis * Vector3(-g.y, 0.0, g.x)).normalized()
			P.append(k.xf * (w[0] as Vector3))
			N += n
			b.v.append(k.xf * (w[0] as Vector3))
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(v2(c.x, -_jv(c.y)))
		for i in range(0, tri.size(), 3):
			var v0 := P[tri[i]]
			var v1 := P[tri[i + 1]]
			var v2_ := P[tri[i + 2]]
			var flip := (v1 - v0).cross(v2_ - v0).dot(N) > 0.0
			b.i.append_array(PackedInt32Array([base + tri[i], base + tri[i + 2 if flip else i + 1], base + tri[i + 1 if flip else i + 2]]))


## how far up the wall y is when one goes along it
static func _jv(y: float) -> float:
	if y <= J0:
		return y
	var out := J0
	var last := v2(1.0, 0.0)
	var top := (y - J0) / J1
	for i in 12:
		var u := top * (i + 1) / 12.0
		var p := v2(_jf(J0 + J1 * u), u)
		out += v2((p.x - last.x) * 5.8, (p.y - last.y) * J1).length()
		last = p
	return out


static func _jar(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.warm")
	var L: float = _round()["len"]
	# its three ways out
	var ways: Array = []
	for l: Dictionary in r["links"]:
		var p: Vector2 = l["p"]
		var out := v2(-1, 0) if p.x < -12.7 else (v2(1, 0) if p.x > -2.5 else v2(0, -1))
		ways.append({"s": _where(p), "w": float(l["w"]), "h": float(l["h"]), "p": p, "out": out, "right": v2(-out.y, out.x)})
	ways.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["s"]) < float(b["s"]))
	# the stretches between them, where one sits: [from, to]
	var seats: Array = []
	for j in ways.size():
		var a: Dictionary = ways[j]
		var b: Dictionary = ways[(j + 1) % ways.size()]
		seats.append([float(a["s"]) + float(a["w"]) * 0.5 + 0.40, float(b["s"]) - float(b["w"]) * 0.5 - 0.40 + (L if j == ways.size() - 1 else 0.0)])
	var holes: Array = []
	for w: Dictionary in ways:
		var l := PackedVector2Array([v2(-float(w["w"]) * 0.5, -0.4)])
		l.append_array(Cd.outline("round", w["w"], w["h"], 16))
		l.append(v2(float(w["w"]) * 0.5, -0.4))
		holes.append(Cd.moved(l, v2(w["s"], 0.0)))
	# the wall and the vault, which are one
	var ys := [0.0, 0.48, 0.95, 1.33, J0]
	for i in range(1, 25):
		ys.append(J0 + J1 * pow(sin(PI * 0.5 * i / 24.0), 2.0 / JE))
	const COLS := 168
	var skin: Array = []
	var glow: Array = []
	for i in ys.size() - 1:
		var y0: float = ys[i]
		var y1: float = ys[i + 1]
		for j in COLS:
			var s0 := L * j / COLS
			var s1 := L * (j + 1) / COLS
			var list: Array = [PackedVector2Array([v2(s0, y0), v2(s1, y0), v2(s1, y1), v2(s0, y1)])]
			if y1 < 0.96:      # (behind the bench there is none)
				for q: Array in seats:
					for turn: float in [0.0, L]:
						var next: Array = []
						for e: PackedVector2Array in list:
							next.append_array(Geometry2D.clip_polygons(e, Cd.rect2(float(q[0]) - turn, -1.0, float(q[1]) - turn, 0.95)))
						list = next
			if y0 < 3.0:
				for h: PackedVector2Array in holes:
					if s1 < h[0].x - 0.01 or s0 > h[h.size() - 1].x + 0.01:
						continue
					var next: Array = []
					for e: PackedVector2Array in list:
						next.append_array(Geometry2D.clip_polygons(e, h))
					list = next
			skin.append_array(list)
			if y0 > 0.9 and y1 < 4.95:
				glow.append_array(list)
	_cover(k, "jar", skin, 0.0)
	_cover(k, "cau.jar", glow, 0.018)
	for w: Dictionary in ways:      # the doors: a lip, as a jar has, and the thickness of the wall
		var p: Vector2 = w["p"]
		var rt: Vector2 = w["right"]
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var lip := PackedVector3Array()
		for c in Cd.outline("round", w["w"], w["h"], 16):
			A.append(_jp(_js(float(w["s"]) + c.x), c.y, 0.0)[0])
			B.append(Vector3(p.x + rt.x * c.x, c.y, p.y + rt.y * c.x))
		for c in Cd.grow(Cd.outline("round", w["w"], w["h"], 16), 0.045, false):
			lip.append(_jp(_js(float(w["s"]) + c.x), c.y, 0.0)[0])
		k.rule("jar", A, B, -1.0)
		lip[0].y = -0.05
		lip[lip.size() - 1].y = -0.05
		k.tube("jar", lip, 0.085, 10)
		var hw := float(w["w"]) * 0.5
		var foot := PackedVector2Array([v2(A[0].x, A[0].z), v2(A[A.size() - 1].x, A[A.size() - 1].z), v2(B[B.size() - 1].x, B[B.size() - 1].z), v2(B[0].x, B[0].z)])
		k.flat("basp", foot, 0.0)
		k.sol_floor(foot, 0.0)
		# one stone from the doorway to the floor, over the stream
		var stone := PackedVector2Array()
		for i in 9:
			stone.append(_jin(float(w["s"]) + lerpf(-hw - 0.26, hw + 0.26, i / 8.0), 0.0))
		for i in 9:
			stone.append(_jin(float(w["s"]) + lerpf(hw + 0.26, -hw - 0.26, i / 8.0), JIN))
		k.prism("basp", stone, -0.058, 0.0, {"bot": false})
	# the floor, the stream round it
	var ring := PackedVector2Array()
	var mid := PackedVector2Array()
	var A := PackedVector3Array()
	var B := PackedVector3Array()
	for j in 120:
		var c := _jin(L * j / 120.0, JIN)
		ring.append(c)
		mid.append(_jin(L * j / 120.0, 0.89))
		A.append(Vector3(c.x, 0.0, c.y))
		B.append(Vector3(c.x, -0.24, c.y))
	k.flat("basp", ring, 0.0)
	k.rule("basp", A, B, 1.0, true)
	k.sol_floor(r["poly"], 0.0)
	Flow.ribbon(k, "wa.strand", mid, 0.68, JLOW, {"closed": true})
	# the bench: it comes out of the wall as a shoulder does out of a neck, and goes back into it beside every door
	const PROFILE := [[0.0, 0.95], [0.015, 0.84], [0.05, 0.72], [0.10, 0.62], [0.17, 0.54], [0.27, 0.485], [0.40, 0.463], [0.55, 0.455], [0.66, 0.448], [0.715, 0.43], [0.745, 0.40], [0.752, 0.365],
		[0.738, 0.33], [0.70, 0.308], [0.64, 0.30], [0.60, 0.26], [0.585, 0.15], [0.58, 0.0], [0.58, -0.14]]
	const NOSE := 0.62
	for q: Array in seats:
		var s0: float = q[0]
		var s1: float = q[1]
		var ss: Array = []
		for i in 7:
			ss.append(s0 + NOSE * (1.0 - cos(PI * 0.5 * i / 6.0)))
		var n := roundi((s1 - s0 - 2.0 * NOSE) / 0.24)
		for i in range(1, n):
			ss.append(lerpf(s0 + NOSE, s1 - NOSE, float(i) / n))
		for i in 7:
			ss.append(s1 - NOSE * (1.0 - cos(PI * 0.5 * (6 - i) / 6.0)))
		var rows: Array = []
		var down := PackedFloat32Array()
		var last := v2(0.0, 0.95)
		var sum := -0.95
		for c: Array in PROFILE:
			var row := PackedVector3Array()
			sum += last.distance_to(v2(c[0], c[1]))
			last = v2(c[0], c[1])
			down.append(sum)
			for s: float in ss:
				var e := minf(s - s0, s1 - s)
				var m := sqrt(maxf(0.0, 1.0 - pow(1.0 - clampf(e / NOSE, 0.0, 1.0), 2.0)))
				var at := _jin(s, float(c[0]) * m)
				row.append(Vector3(at.x, c[1], at.y))
			rows.append(row)
		var b: Variant = k.buf("jar")
		var was: int = b.u.size()
		k.sheet("jar", rows, false, -1.0)
		for i in rows.size():      # (it is the same lime as the wall: no seam)
			for j in ss.size():
				b.u[was + i * ss.size() + j] = v2(ss[j], down[i])
		var m := maxi(1, roundi((s1 - s0) / 0.9))
		for i in m:
			var pts := PackedVector3Array()
			for u: float in [0.0, 0.5, 1.0]:
				var s := lerpf(s0, s1, (i + u) / m)
				var d := 0.74 * sqrt(maxf(0.0, 1.0 - pow(1.0 - clampf(minf(s - s0, s1 - s) / NOSE, 0.0, 1.0), 2.0)))
				for e: float in [-0.1, d]:
					var at := _jin(s, e)
					pts.append(Vector3(at.x, 0.0, at.y))
					pts.append(Vector3(at.x, 0.45, at.y))
			k.sol_hull(pts)
		# the flames, and between every two of them somebody's place
		var f := maxi(1, roundi((s1 - s0 + 0.3) / 1.12))
		for i in f + 1:
			var s := lerpf(s0 - 0.12, s1 + 0.12, float(i) / f)
			var at := _jin(s, 0.92)
			k.put(_foot(k), Transform3D(Basis(Vector3.UP, s), Vector3(at.x, -0.012, at.y)))
			k.put(Old.flame(k), Transform3D(Basis(Vector3.UP, s * 2.0), Vector3(at.x, -0.012, at.y)))
		var lamps := maxi(1, roundi((s1 - s0) / 3.4))
		for i in lamps:
			var s := lerpf(s0, s1, (i + 0.5) / lamps)
			var at := _jin(s, 0.96)
			var way := at - _jin(s, 1.6)
			z.area(Vector3(at.x, 0.10, at.y), Vector3(way.x, way.length() * 1.5, way.y).normalized(), minf(3.2, (s1 - s0) / lamps * 0.94), 0.26, TALLOW, 2.3, 8.0, {"gi": 1.0, "fog": 0.5, "spec": 0.25, "flick": 0.12, "name": "Stream%d_%d" % [int(s0), i]})
	# the wall is solid, and so is what one leans against
	for j in 44:
		var s0 := L * j / 44.0
		var s1 := L * (j + 1) / 44.0
		var free: Array = [v2(s0, s1)]
		for w: Dictionary in ways:
			free = Cd._sub(free, [v2(float(w["s"]) - float(w["w"]) * 0.5, float(w["s"]) + float(w["w"]) * 0.5)])
		for q: Vector2 in free:
			if q.y - q.x < 0.02:
				continue
			var pts := PackedVector3Array()
			for s: float in [q.x, q.y]:
				for d: float in [-0.35, 0.0]:
					var at := _jin(s, d)
					pts.append(Vector3(at.x, -0.2, at.y))
					pts.append(Vector3(at.x, 3.2, at.y))
			k.sol_hull(pts)
	for w: Dictionary in ways:
		for s: float in [-1.0, 1.0]:      # the doorway's cheeks
			var p: Vector2 = w["p"]
			var rt: Vector2 = w["right"]
			var o: Vector2 = w["out"]
			var a := p + rt * (float(w["w"]) * 0.5 * s)
			var b := a + rt * (0.3 * s) - o * 0.72
			k.sol_box(minf(a.x, b.x), 0.0, minf(a.y, b.y), maxf(a.x, b.x), 2.6, maxf(a.y, b.y))
	Rooms.shade_top(z, r["poly"], 6.2)
	# the plummet it was built by, and the bowl
	k.push(Transform3D(Basis.IDENTITY, Vector3(JC.x, 0, JC.y)))
	k.tube("iron", PackedVector3Array([Vector3(0, 2.92, 0), Vector3(0, J0 + J1 + 0.05, 0)]), 0.0055, 5)
	k.lathe("bron.d", PackedVector2Array([v2(0.0, 2.60), v2(0.012, 2.625), v2(0.048, 2.76), v2(0.052, 2.80), v2(0.034, 2.845), v2(0.014, 2.86), v2(0.016, 2.90), v2(0.0, 2.93)]), 16)
	k.lathe("basp", PackedVector2Array([v2(0.46, 0.0), v2(0.45, 0.17), v2(0.42, 0.20), v2(0.0, 0.20)]), 40)
	k.lathe("bron.d", PackedVector2Array([v2(0.13, 0.20), v2(0.15, 0.225), v2(0.24, 0.27), v2(0.325, 0.37), v2(0.345, 0.47), v2(0.345, 0.485), v2(0.330, 0.487), v2(0.322, 0.47), v2(0.300, 0.385), v2(0.22, 0.30), v2(0.0, 0.27)]), 40)
	k.flat("wa.drop", Cd.ring(40, 0.3175), 0.445)
	k.sol_cyl(Vector3.ZERO, 0.42, 0.47)
	k.pop()
	var drop := Cd.new()
	drop.ball("onedrop", Vector3.ZERO, 0.0085, 10)
	z.mover("Drop", drop, Transform3D(Basis.IDENTITY, Vector3(JC.x, 2.596, JC.y)))
	var was := [0.0]
	z.tick(func(_dt: float) -> void:
		var t := fmod(Time.get_ticks_msec() * 0.001 - 0.66, 6.0)
		if t < float(was[0]) and z.host != null:
			z.host.sound("drip", z.transform * Vector3(JC.x, 0.5, JC.y), 0.6)
		was[0] = t)
	# somebody's towel, and what they came in
	var at := _jin(float((seats[seats.size() - 1] as Array)[0]) + 2.5, 0.34)
	k.put(Stores._fold(k, 2), Transform3D(Basis(Vector3.UP, 0.9), Vector3(at.x, 0.468, at.y)))
	var by := _jin(float((seats[seats.size() - 1] as Array)[0]) + 2.7, 1.45)
	k.put(clogs(k), Transform3D(Basis(Vector3.UP, 1.1), Vector3(by.x, 0.0, by.y)))
	z.probe(Vector3(JC.x, 1.5, JC.y), Vector3(10.4, 5.4, 14.0), {"interior": true, "box": true, "ambc": Color(0.55, 0.42, 0.30), "ambe": 0.03})
	z.thing({"id": "bath.jar", "p": Vector3(-7.6, 2.2, 6.6), "kind": "look", "reach": 5.0})
	z.thing({"id": "bath.jar.drop", "p": Vector3(JC.x, 1.4, JC.y), "kind": "look", "reach": 3.0})
	z.thing({"id": "bath.jar.flames", "p": Vector3(-8.6, 0.1, 6.0), "kind": "look", "reach": 2.6})
	for j in 4:
		var q: Array = seats[[0, 1, 2, 2][j]]
		var c := _jin(lerpf(float(q[0]), float(q[1]), [0.5, 0.5, 0.25, 0.75][j]), 0.45)
		z.thing({"id": "bath.jar.seat.%d" % (j + 1), "p": Vector3(c.x, 0.5, c.y), "kind": "sit"})


# ------------------------------------------------------------------ the cold pool: five rings
## Five half rings of white stone stand across a pool that nothing moves. The other half of every one is water. At the far end the water goes on into a round dark,
## which is round for the same reason, and in the middle of it, where all five have their centre, one flame stands on the surface
const LEVEL := -0.12
const RX := -7.3
const RR := 2.2
const RINGS := [-12.3, -14.2, -16.1, -18.0, -19.9]


static func _rings(z: Node3D) -> void:
	var own: Cd = z.k
	var r := Rooms.rec(z, "bath.cold")
	var poly: PackedVector2Array = r["poly"]
	var pool := Cd.rect2(RX - RR, -21.86, RX + RR, -11.0)
	slabs(own, DARK, poly, 0.88, 1.76, 0.0, 5, {"holes": [Cd.rect2(RX - RR - 0.32, -23.0, RX + RR + 0.32, -10.68)]})
	for q: PackedVector2Array in Rooms.cut(poly, [Cd.rect2(RX - RR, -23.0, RX + RR, -11.0)]):
		own.sol_floor(q, 0.0)
	# one goes in from the south end, down a slope of the same stone
	own.sol_floor(pool, -1.15)
	own.sol_hull(PackedVector3Array([Vector3(RX - RR, 0.0, -11.0), Vector3(RX + RR, 0.0, -11.0), Vector3(RX - RR, -1.15, -13.6), Vector3(RX + RR, -1.15, -13.6), Vector3(RX - RR, -1.6, -11.0), Vector3(RX + RR, -1.6, -11.0), Vector3(RX - RR, -1.6, -13.6), Vector3(RX + RR, -1.6, -13.6)]))
	own.sol_box(RX - RR - 0.4, -1.6, -21.9, RX + RR + 0.4, 2.6, -21.7)
	# all that stands here stands in the water too
	var m: Cd = z.mirrored(LEVEL, FAR_BIT)
	z.k = m
	var end := {"x": RX + 7.3, "y": LEVEL, "w": RR * 2.0, "h": RR, "head": "round", "n": 28, "orders": [], "rev": "noir", "deep": 0.86, "fill": "void", "fill_d": 0.85, "pic": false, "sill": "", "shut": true}
	Rooms.walls(z, r, {"bands": [[0.0, 99.0, LIME]], "door": {"g": DOOR.merged({"sill": ""}, true), "h": DOOR.merged({"sill": ""}, true)}, "wall": []}, {"more": {0: [end]}})
	for l: Dictionary in r["links"]:      # (their sills are not to be seen in the water)
		var p: Vector2 = l["p"]
		var hw := float(l["w"]) * 0.5
		if absf(p.x - RX) < 1.0:
			own.quad("slab", Vector3(p.x - hw, 0.002, -9.0), Vector3(p.x + hw, 0.002, -9.0), Vector3(p.x + hw, 0.002, p.y), Vector3(p.x - hw, 0.002, p.y), Vector3.UP)
		else:
			own.quad("slab", Vector3(p.x, 0.002, p.y - hw), Vector3(p.x, 0.002, p.y + hw), Vector3(-12.6 if p.x < -12.0 else -2.0, 0.002, p.y + hw), Vector3(-12.6 if p.x < -12.0 else -2.0, 0.002, p.y - hw), Vector3.UP)
	# over it the roof is open along a slot, and glazed: whatever sun there is falls in from the side
	var slot := Cd.rect2(-6.3, -20.4, -3.2, -9.6)
	Rooms.flat_hole(m, LIME, poly, slot, 6.0, false)
	for j in 4:
		var a: Vector2 = slot[j]
		var b: Vector2 = slot[(j + 1) % 4]
		m.quad(LIME, Vector3(a.x, 6.0, a.y), Vector3(b.x, 6.0, b.y), Vector3(b.x, 7.0, b.y), Vector3(a.x, 7.0, a.y), Vector3(-4.75 - (a.x + b.x) * 0.5, 0, -15.0 - (a.y + b.y) * 0.5).normalized())
	m.flat("lens.wh", slot, 7.0, false)
	for j in 9:
		m.bx("bron", -6.3, 6.86, -20.4 + 1.2 * (j + 0.5) - 0.02, -3.2, 6.94, -20.4 + 1.2 * (j + 0.5) + 0.02, 0.0)
	Rooms.flat_hole(z.sh, "shade", Cd.inset(poly, -0.45), slot, 7.03, true)
	z.glass_sun("Slot", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-4.75, 7.0, -15.0)), 3.1, 10.8, "gl_open", 60.0, Vector3(-12.6, 0.0, -21.0), Vector3(-2.0, 6.0, -9.0), {"back": 0.9, "back_r": 9.0, "floor": 0.0, "mean": Color(1.0, 0.95, 0.86), "sat": 1.0})
	# the rings: eleven stones to a half, no mortar
	var nm := m.piece("coldring", 0.0)
	for i in 11:
		var a0 := PI * i / 11.0 + 0.0016
		var a1 := PI * (i + 1) / 11.0 - 0.0016
		var l := PackedVector2Array()
		for j in 9:
			var a := lerpf(a0, a1, j / 8.0)
			l.append(v2(cos(a), -sin(a)) * (RR + 0.34))
		for j in 9:
			var a := lerpf(a1, a0, j / 8.0)
			l.append(v2(cos(a), -sin(a)) * (RR - 0.03))
		nm.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		nm.prism("slab", l, -0.17, 0.17, {"ch": 0.007})
		nm.pop()
	for q: float in RINGS:
		m.put("coldring", Transform3D(Basis.IDENTITY, Vector3(RX, LEVEL, q)))
		for s: float in [-1.0, 1.0]:
			own.sol_box(RX + s * (RR + 0.15) - 0.2, 0.0, q - 0.17, RX + s * (RR + 0.15) + 0.2, 1.5, q + 0.17)
	# its edge: a kerb no higher than the floor
	for s: float in [-1.0, 1.0]:
		var x := RX + s * RR
		m.quad("slab", Vector3(x, LEVEL, -21.86), Vector3(x, LEVEL, -11.0), Vector3(x, 0.0, -11.0), Vector3(x, 0.0, -21.86), Vector3(-s, 0, 0))
		var rng := RandomNumberGenerator.new()
		rng.seed = 40 + int(s)
		var t := -21.0
		while t < -10.69:
			var e := minf(t + rng.randf_range(1.1, 1.9), -10.68)
			if -10.68 - e < 0.5:
				e = -10.68
			own.flat("slab", Cd.rect2(minf(x, x + s * 0.317), t + 0.003, maxf(x, x + s * 0.317), e - 0.003), 0.0, true, v2(rng.randf(), rng.randf()) * 5.0)
			t = e
	m.quad("slab", Vector3(RX - RR, LEVEL, -11.0), Vector3(RX + RR, LEVEL, -11.0), Vector3(RX + RR, 0.0, -11.0), Vector3(RX - RR, 0.0, -11.0), Vector3(0, 0, -1))
	for i in 3:
		own.flat("slab", Cd.rect2(RX - RR + RR * 2.0 / 3.0 * i + 0.003, -11.0, RX - RR + RR * 2.0 / 3.0 * (i + 1) - 0.003, -10.683), 0.0, true, v2(i * 1.7, 3.0))
	own.flat("pt.#1a1815", Cd.rect2(RX - RR - 0.32, -21.0, RX - RR, -10.68), -0.004)
	own.flat("pt.#1a1815", Cd.rect2(RX + RR, -21.0, RX + RR + 0.32, -10.68), -0.004)
	own.flat("wa.cold", pool, LEVEL)
	for s: float in [-0.5, 0.5]:      # something to hold on to
		m.tube("bron", Cd.bend(PackedVector3Array([Vector3(RX + s, -0.02, -10.55), Vector3(RX + s, 0.92, -10.55), Vector3(RX + s, 0.92, -11.0), Vector3(RX + s, -0.10, -11.75)]), 0.16, 5), 0.020, 10, true)
	# the flame at the end, on its stone
	var fire := Vector3(RX, LEVEL + 0.012, -21.42)
	own.put(_foot(own), Transform3D(Basis.IDENTITY, fire))
	m.put(Old.flame(m), Transform3D(Basis.IDENTITY, fire))
	var lamps: Array = [
		z.area(Vector3(-4.75, 6.7, -15), Vector3(-0.22, -1, 0), 2.7, 10.4, Color(0.88, 0.95, 1.0), 0.85, 11.0, {"role": "day", "gi": 1.1, "fog": 1.0, "spec": 0.35}),
		z.area(Vector3(-2.2, 2.6, -15), Vector3(-1, 0.2, 0), 9.0, 2.6, Color(0.90, 0.95, 1.0), 0.10, 11.0, {"role": "day", "gi": 0.6, "fog": 0.2, "spec": 0.2}),
		z.omni(fire + Vector3(0, 0.14, 0.12), TALLOW, 0.75, 6.5, {"gi": 0.8, "fog": 0.5, "flick": 0.25, "size": 0.02, "spec": 0.4})]
	# four lamps in the walls for the evening
	for q: Array in [[1, -4.1], [1, 3.4], [3, -3.4], [3, 4.1]]:
		var c := Vector3(-2.05 if q[0] == 1 else -12.55, 1.62, -15.0 + float(q[1]) * (1.0 if q[0] == 1 else -1.0))
		m.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 if q[0] == 1 else PI * 0.5), c))
		m.bx("slab", -0.11, -0.035, -0.04, 0.11, 0.0, 0.16, 0.010)
		m.put(Old.flame(m), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0.07)))
		m.put(Parts.soot(m, false, 1.2), Transform3D(Basis.IDENTITY, Vector3(0, 0.10, -0.038)))
		m.pop()
		lamps.append(z.omni(c + Vector3(-0.35 if q[0] == 1 else 0.35, 0.18, 0), TALLOW, 0.75, 8.5, {"role": "eve", "by": 0.25, "gi": 1.2, "fog": 0.5, "flick": 0.2, "spec": 0.3}))
	for l: Light3D in lamps:
		z.lamp_under(l, LEVEL, FAR_BIT)
	# the attendant's tally of shouts, on the wall across from it; a stone bench, dry linen
	Sets.on(z, r, 1, func(_L: float) -> void:
		m.put(Craft.abacus(m, 1.1, 0.8, 6, 9), Transform3D(Basis.IDENTITY, Vector3(4.6, 1.25, 0.02))))
	m.bx("slab", -2.62, 0.40, -20.4, -2.02, 0.50, -16.6, 0.016)
	for t: float in [-20.1, -18.5, -16.9]:
		m.bx("slab", -2.54, 0.0, t - 0.09, -2.02, 0.40, t + 0.09, 0.010, "tb")
	own.sol_box(-2.62, 0.0, -20.4, -2.0, 0.50, -16.6)
	for j in 3:
		m.put(Stores._fold(m, [0, 3, 5][j]), Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.06 * j), Vector3(-2.33, 0.50, -20.05 + 0.5 * j)))
	z.k = own
	z.probe(Vector3(-7.3, 2.6, -15), Vector3(10.6, 6, 12), {"interior": true, "box": true, "off": Vector3(0.0, -0.4, 4.2)})
	z.thing({"id": "bath.rings", "p": Vector3(RX, 1.4, -13.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "bath.cold", "p": Vector3(RX, 0.3, -11.2), "kind": "use"})
	z.thing({"id": "bath.cold.flame", "p": fire + Vector3(0, 0.3, 0), "kind": "look", "reach": 12.0})
	z.thing({"id": "bath.shouts", "p": Vector3(-2.2, 1.6, -10.4), "kind": "read"})


# ------------------------------------------------------------------ the Sultan's pool: water without an edge
## The water stands a hair higher than the floor and runs away over its own rim into a slot as wide as a coin is thick; the floor is of the same black stone. Nobody can
## see where the one leaves off, and for the bearers' sake there is a hand's width of rough stone before it. Five tall windows of honey-coloured stone go down into it
const WET := 0.006
const P0 := Vector2(1.9, -20.2)
const P1 := Vector2(13.5, -11.6)


static func _pool(z: Node3D) -> void:
	var own: Cd = z.k
	var r := Rooms.rec(z, "bath.pool")
	var poly: PackedVector2Array = r["poly"]
	var bed := Cd.rect2(P0.x, P0.y, P1.x, P1.y)
	var brim := Cd.inset(bed, -0.032)
	var rough := Cd.inset(brim, -0.15)
	slabs(own, "noir", poly, 1.16, 2.32, 0.0, 8, {"holes": [rough], "from": v2(7.7 - 0.58, -15.9), "joint": 0.004})
	own.band("old.d", rough, brim, 0.0)
	own.band("noir", brim, Cd.inset(bed, -0.014), -0.03)
	for q: Array in [[0.0, WET, 0.007, WET - 0.002], [0.007, WET - 0.002, 0.012, -0.006], [0.012, -0.006, 0.014, -0.03]]:      # the lip the water goes over
		var a := Cd.inset(bed, -float(q[2]))
		var b := Cd.inset(bed, -float(q[0]))
		for j in 4:
			var c := a[j]
			var d := a[(j + 1) % 4]
			var e := b[(j + 1) % 4]
			var f := b[j]
			var out := ((c + d) * 0.5 - v2(7.7, -15.9)).normalized()
			own.quad("noir", Vector3(c.x, q[3], c.y), Vector3(d.x, q[3], d.y), Vector3(e.x, q[1], e.y), Vector3(f.x, q[1], f.y), Vector3(out.x, 1.0 if float(q[0]) < 0.012 else 0.1, out.y).normalized())
	own.flat("wa.sul", bed, WET)
	for q: PackedVector2Array in Rooms.cut(poly, [bed]):
		own.sol_floor(q, 0.0)
	own.sol_floor(bed, -0.95)
	own.sol_hull(PackedVector3Array([Vector3(5.4, 0.0, P1.y), Vector3(8.6, 0.0, P1.y), Vector3(5.4, -0.95, P1.y - 2.6), Vector3(8.6, -0.95, P1.y - 2.6), Vector3(5.4, -1.3, P1.y), Vector3(8.6, -1.3, P1.y), Vector3(5.4, -1.3, P1.y - 2.6), Vector3(8.6, -1.3, P1.y - 2.6)]))
	for l: Dictionary in r["links"]:
		var p: Vector2 = l["p"]
		var hw := float(l["w"]) * 0.5
		if p.y > -9.4:
			own.quad("noir", Vector3(p.x - hw, 0.002, -9.4), Vector3(p.x + hw, 0.002, -9.4), Vector3(p.x + hw, 0.002, p.y), Vector3(p.x - hw, 0.002, p.y), Vector3.UP)
		else:
			own.quad("noir", Vector3(p.x, 0.002, p.y - hw), Vector3(p.x, 0.002, p.y + hw), Vector3(-0.6, 0.002, p.y + hw), Vector3(-0.6, 0.002, p.y - hw), Vector3.UP)
	# the room, which is seen twice
	var m: Cd = z.mirrored(WET, FAR_BIT)
	z.k = m
	var win: Array = []
	for j in 5:
		win.append({"x": -6.2 + 3.1 * j - 0.0, "y": 0.42, "w": 1.5, "h": 6.6, "head": "persian", "n": 12, "orders": [[0.09, -0.035, "bron.d"]], "rev": "noir", "deep": 0.62, "fill": "thin.h", "fill_d": 0.40, "pic": false, "shut": true, "sill": "noir"})
	var plain := DOOR.merged({"orders": [[0.12, -0.04, "noir"]], "rev": "noir", "sill": ""}, true)
	Rooms.walls(z, r, {"bands": [[0.0, 0.40, "noir"], [0.40, 7.9, "serp"], [7.9, 7.96, "bron.d", 0.012], [7.96, 99.0, "serp"]], "door": {"h": plain, "g": plain}, "wall": []}, {"win": {0: win}})
	for j in 4:      # a strip of bronze round every slab
		Sets.on(z, r, j, func(L: float) -> void:
			var n := maxi(2, roundi(L / 1.55)) if j != 0 else 0
			for i in range(1, n):
				var x := -L * 0.5 + L * i / n
				var gap := false
				for l: Dictionary in r["links"]:
					var p: Vector2 = l["p"]
					var c := -(p.x - 7.7) if p.y > -9.4 else -(p.y + 15.7)
					if (j == 2 and p.y > -9.4 or j == 3 and p.x < -0.6) and absf(x - c) < float(l["w"]) * 0.5 + 0.16:
						gap = true
				m.bx("bron.d", x - 0.008, 2.98 if gap else 0.40, 0.0, x + 0.008, 7.9, 0.004, 0.0, "nb")
			for y: float in [2.98, 5.44]:
				if j != 0:
					m.bx("bron.d", -L * 0.5, y - 0.008, 0.0, L * 0.5, y + 0.008, 0.004, 0.0, "new"))
	Sets.on(z, r, 0, func(_L: float) -> void:      # the bars that hold the stones in the windows
		for j in 5:
			var x := -6.2 + 3.1 * j
			m.bx("bron.d", x - 0.012, 0.42, -0.41, x + 0.012, 6.95, -0.36, 0.0, "nb")
			for i in 3:
				var y := 0.42 + 1.65 * (i + 1)
				m.bx("bron.d", x - 0.75, y - 0.012, -0.41, x + 0.75, y + 0.012, -0.37, 0.0, "new"))
	m.flat("goldk", poly, 9.0, false)
	m.flat("cau.pool", Cd.inset(poly, 0.05), 8.98, false)
	m.sweep("serp", poly, PackedVector2Array([v2(0, -0.34), v2(0.05, -0.32), v2(0.05, -0.20), v2(0.16, -0.06), v2(0.18, 0.0)]), 9.0, {"closed": true})
	Rooms.shade_top(z, poly, 9.7)
	var lamps: Array = []
	for j in 5:
		lamps.append(z.area(Vector3(1.5 + 3.1 * j, 3.75, -21.9), Vector3(0, 0, 1), 1.35, 6.0, Color(1.0, 0.74, 0.40), 0.62, 15.0, {"role": "day", "gi": 1.2, "fog": 0.5, "spec": 0.25, "name": "Honey%d" % j}))
	lamps.append(z.area(Vector3(7.7, 0.4, -15.9), Vector3(0, 1, 0), 10.0, 7.0, Color(1.0, 0.80, 0.52), 0.05, 11.0, {"role": "day", "gi": 0.4, "fog": 0.0, "spec": 0.0}))      # (what the water gives back)
	for q: Array in [[1.2, -20.9], [14.3, -20.9], [1.2, -10.9], [14.3, -10.9]]:      # four lamps, and four more in the water
		m.put(stem(m, 1.35), Transform3D(Basis.IDENTITY, Vector3(q[0], 0.0, q[1])))
		own.sol_cyl(Vector3(q[0], 0, q[1]), 0.13, 1.35)
		lamps.append(z.omni(Vector3(q[0], 1.55, q[1]), TALLOW, 1.35, 13.0, {"role": "eve", "by": 0.12, "gi": 1.2, "fog": 0.5, "flick": 0.15, "size": 0.02, "spec": 0.4}))
	_crane(m, own)
	_measure(m)
	# where he lies afterwards; what he is dried with
	m.bx("noir", -0.35, 0.0, -13.35, 1.25, 0.26, -10.15, 0.012, "b")
	own.sol_box(-0.35, 0.0, -13.35, 1.25, 0.46, -10.15)
	m.put(Parts.cushion(m, CLOTH, 1.5, 3.0, 0.20, CLOTH), Transform3D(Basis.IDENTITY, Vector3(0.45, 0.26, -11.75)))
	m.put(Parts.bolster(m, CLOTH, 0.16, 1.3, CLOTH), Transform3D(Basis.IDENTITY, Vector3(0.45, 0.46, -10.55)))
	m.bx("noir", -0.35, 0.0, -9.98, 0.35, 0.44, -9.46, 0.012, "b")
	own.sol_box(-0.35, 0.0, -9.98, 0.35, 0.44, -9.46)
	m.put(Stores._fold(m, 0), Transform3D(Basis.IDENTITY, Vector3(-0.08, 0.44, -9.72)))
	z.k = own
	z.probe(Vector3(7.7, 4.0, -15.7), Vector3(16.6, 9.0, 12.6), {"interior": true, "box": true, "off": Vector3(0, -1.6, 2.0), "ambc": Color(0.50, 0.44, 0.32), "ambe": 0.05})
	for l: Light3D in lamps:
		z.lamp_under(l, WET, FAR_BIT)
	z.thing({"id": "bath.pool.water", "p": Vector3(7.0, 0.2, -12.2), "kind": "look", "reach": 3.4})
	z.thing({"id": "bath.pool.edge", "p": Vector3(4.2, 0.1, -11.5), "kind": "look", "reach": 2.2})
	z.thing({"id": "bath.pool.crane", "p": Vector3(14.6, 1.4, -15.9), "kind": "use"})
	z.thing({"id": "bath.pool.stones", "p": Vector3(15.4, 0.8, -15.9), "kind": "look", "reach": 2.4})
	z.thing({"id": "bath.pool.glass", "p": Vector3(15.8, 1.9, -19.4), "kind": "read"})
	z.thing({"id": "bath.pool.windows", "p": Vector3(7.7, 3.0, -21.6), "kind": "look", "reach": 9.0})
	z.thing({"id": "bath.pool.bed", "p": Vector3(0.45, 0.5, -11.75), "kind": "sit"})


## how he gets in: a mast, an arm out over the water, a hammock of sailcloth on four ropes; and on the arm's short end what it takes to lift him with two fingers
static func _crane(k: Cd, own: Cd) -> void:
	const X := 14.55
	const Z := -15.9
	const TOP := 3.9
	k.lathe_at("bron.d", v2(X, Z), PackedVector2Array([v2(0.34, 0.0), v2(0.34, 0.03), v2(0.20, 0.07), v2(0.15, 0.30), v2(0.13, 0.34)]), 24)
	k.push(Transform3D(Basis.IDENTITY, Vector3(X, 0, Z)))
	k.prism("wal.p", Cd.ring(8, 0.105, Vector2.ZERO, PI / 8), 0.30, TOP + 0.30, {"bot": false, "ch": 0.01})
	for y: float in [0.42, 2.30, TOP - 0.16]:
		k.lathe("bron.d", PackedVector2Array([v2(0.104, y - 0.035), v2(0.116, y - 0.030), v2(0.116, y + 0.030), v2(0.104, y + 0.035)]), 24)
	# the arm: two planks on their edges, bolted through, thinner toward its end
	for s: float in [-1.0, 1.0]:
		k.taper("wal.p", Cd.rect2(-3.25, s * 0.125 - 0.022, 1.05, s * 0.125 + 0.022), TOP - 0.10, Cd.rect2(-3.25, s * 0.125 - 0.022, 1.05, s * 0.125 + 0.022), TOP + 0.10, {"bot": true, "top": true})
	for x: float in [-3.1, -1.7, -0.55, 0.0, 0.55, 0.95]:
		k.tube("bron.d", PackedVector3Array([Vector3(x, TOP, -0.17), Vector3(x, TOP, 0.17)]), 0.018, 8, true)
	for s: float in [-1.0, 1.0]:
		k.tube("wal.p", PackedVector3Array([Vector3(-0.06, 2.34, s * 0.075), Vector3(-1.70, TOP - 0.06, s * 0.09)]), 0.034, 8, true)
	# the wheel at its end and the ropes
	k.push(Transform3D(Basis.IDENTITY, Vector3(-3.1, TOP, -0.03)))
	k.lathe_z("bron.d", Vector3.ZERO, 0.115, 0.06, 20)
	k.pop()
	const BAR := 2.05
	k.tube("rope", PackedVector3Array([Vector3(-3.21, TOP, 0), Vector3(-3.21, BAR + 0.42, 0)]), 0.013, 6)
	k.tube("rope", PackedVector3Array([Vector3(-3.0, TOP + 0.10, 0), Vector3(-0.3, TOP + 0.16, 0), Vector3(-0.12, TOP + 0.06, 0), Vector3(-0.12, 1.30, 0)]), 0.013, 6)
	for i in 5:      # belayed on the mast
		k.tube("rope", PackedVector3Array([Vector3(-0.14, 1.36, -0.09), Vector3(-0.17, 1.26, 0.0), Vector3(-0.14, 1.12, 0.09 - 0.01 * i), Vector3(-0.17 - 0.006 * i, 1.22, 0.0)]), 0.011, 5)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-3.21, 0, 0)))
	k.tube("bron.d", PackedVector3Array([Vector3(0, BAR + 0.42, 0), Vector3(0, BAR + 0.34, 0)]), 0.026, 8, true)
	for sx: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(0, BAR + 0.36, 0), Vector3(0, BAR + 0.02, sx * 0.92)]), 0.010, 5)
	k.tube("wal.p", PackedVector3Array([Vector3(0, BAR, -1.0), Vector3(0, BAR, 1.0)]), 0.030, 8, true)
	for e: float in [-1.0, 1.0]:      # a rod at either end of the cloth
		k.tube("wal.p", PackedVector3Array([Vector3(-0.52, 1.18, e * 0.98), Vector3(0.52, 1.18, e * 0.98)]), 0.022, 7, true)
		for sx: float in [-1.0, 1.0]:
			k.tube("rope", PackedVector3Array([Vector3(0, BAR - 0.02, e * 0.92), Vector3(sx * 0.48, 1.20, e * 0.98)]), 0.009, 5)
	Parts.cloth(k, "mu.#9c937d", 1.0, 2.2, 10, 20, func(u: float, v: float) -> Vector3:
		var t := v * 2.0 - 1.0
		var c := u * 2.0 - 1.0
		return Vector3(c * 0.50 * (1.0 - 0.06 * (1.0 - t * t)), 1.17 - 0.50 * (1.0 - t * t) * (1.0 - 0.22 * c * c) + 0.008 * sin(c * 14.0 + t * 3.0) * (1.0 - t * t), t * 0.98), true, true)
	k.pop()
	# the stones: seven. An eighth leans on the wall
	k.tube("bron.d", PackedVector3Array([Vector3(0.95, TOP - 0.02, 0), Vector3(0.95, 0.52, 0)]), 0.014, 7, true)
	var stone := PackedVector2Array([v2(0.0, 0.0), v2(0.29, 0.0), v2(0.31, 0.02), v2(0.31, 0.10), v2(0.29, 0.12), v2(0.0, 0.12)])
	for i in 7:
		k.push(Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(0.95, 0.56 + 0.126 * i, 0)))
		k.lathe("cu.#6d6a63" if i % 3 else "basp", stone, 28)
		k.pop()
	k.lathe_at("bron.d", v2(0.95, 0), PackedVector2Array([v2(0.0, 0.50), v2(0.10, 0.505), v2(0.12, 0.54), v2(0.12, 0.56)]), 16)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5 - 0.17), Vector3(15.90, 0.315, -14.7)))
	k.lathe("basp", stone, 28)
	k.pop()
	own.sol_cyl(Vector3(X, 0, Z), 0.34, 3.0)
	own.sol_cyl(Vector3(X + 0.95, 0.0, Z), 0.33, 1.5)


## what runs over when he is let down is led in here, and the physicians read it when he has gone: a glass as tall as a door is, bronze at its joints, and a thread knotted
## round it for every year. They stand higher and higher
static func _measure(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(16.0, 0.0, -19.4)))
	k.bx("noir", -0.24, 0.0, 0.0, 0.24, 0.40, 0.30, 0.012, "bn")
	k.bx("bron.d", -0.14, 0.40, 0.0, 0.14, 3.62, 0.012, 0.0, "n")
	for y: float in [0.44, 1.48, 2.52, 3.56]:
		k.bx("bron.d", -0.085, y - 0.022, 0.0, 0.085, y + 0.022, 0.205, 0.008, "n")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.125)))
	k.lathe("wa.clear", PackedVector2Array([v2(0.044, 0.44), v2(0.044, 2.86), v2(0.0, 2.86)]), 16)
	k.lathe("glass", PackedVector2Array([v2(0.052, 0.42), v2(0.052, 3.60)]), 20)
	for j in 22:
		var y := 1.02 + 1.86 * (1.0 - exp(-j / 9.0)) / (1.0 - exp(-21.0 / 9.0)) + 0.012 * sin(j * 2.7)
		var ring := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			ring.append(Vector3(cos(a) * 0.055, y, sin(a) * 0.055))
		k.tube("mu.#8c1f1a" if j == 21 else CLOTH, ring, 0.0028, 4)
		k.tube("mu.#8c1f1a" if j == 21 else CLOTH, PackedVector3Array([Vector3(0.0, y, 0.057), Vector3(0.012, y - 0.02, 0.064), Vector3(0.010, y - 0.055, 0.062)]), 0.0024, 4)
	k.pop()
	k.tube("pipe", PackedVector3Array([Vector3(0, 0.08, 0.31), Vector3(0, 0.02, 0.42), Vector3(0, -0.05, 0.46)]), 0.03, 8, true)
	k.pop()


# ------------------------------------------------------------------ the furnace
## Seven arches along one wall, each filled to its crown with split wood: a week. Across from them one mouth
const FY := -1.6
const FC := 0.2                          # the room's middle, along it
const BAY := 2.23
const SPRING := 3.0
const RISE := Vector2(2.55, 0.22)


static func _fire(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "bath.fire")
	var poly: PackedVector2Array = r["poly"]
	slabs(k, "old.d", poly, 0.72, 1.3, FY, 14, {"along": true, "joint": 0.012, "under": "soil"})
	k.sol_floor(poly, FY)
	k.flat("old.d", Cd.rect2(17.8, 8.0, 20.2, 8.75), FY - 0.004)
	k.sol_box(17.8, FY - 0.4, 7.9, 20.2, FY, 8.9)
	Rooms.walls(z, r, {"wall_h": 5.9, "bands": [[0.0, 1.9, "poly"], [1.9, 99.0, "brk.s"]], "cut": ["yard.fuel"], "at": {"yard.fuel": {"deep": 0.36}},
		"door": {"s": {"head": "flat", "orders": [[0.26, -0.05, "old.d"]], "rev": "old.d", "sill": "old.d"}}, "wall": []})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, FY, 0)))
	var xs := [16.6, 30.0]
	var zs := [-7.6, 8.0]
	Old.vaults(k, xs, zs, SPRING, RISE, {"key": "brk.s", "rib": "brk.s", "wide": 0.5, "n": 20})
	k.pop()
	Rooms.shade_top(z, poly, 4.7)
	_week(z, k)
	_mouth(z, k)
	_pipes(z, k, r)
	_stokers(z, k, r)
	z.probe(Vector3(23.3, FY + 2.6, FC), Vector3(13.4, 6, 15.6), {"interior": true, "box": true, "ambc": Color(0.55, 0.36, 0.24), "ambe": 0.05})
	z.thing({"id": "bath.fire.mouth", "p": Vector3(19.6, FY + 1.2, FC), "kind": "look"})
	z.thing({"id": "bath.fire.week", "p": Vector3(28.8, FY + 1.8, FC), "kind": "look", "reach": 5.0})
	z.thing({"id": "bath.fire.wood", "p": Vector3(28.9, FY + 0.9, 7.0), "kind": "use"})
	z.thing({"id": "bath.fire.valves", "p": Vector3(22.0, FY + 1.4, -7.2), "kind": "use"})
	z.thing({"id": "bath.fire.bell", "p": Vector3(27.2, FY + 2.0, -7.4), "kind": "look"})
	z.thing({"id": "bath.fire.cats", "p": Vector3(20.6, FY + 0.2, 2.6), "kind": "look"})
	z.thing({"id": "bath.fire.bench", "p": Vector3(26.0, FY + 0.6, 7.4), "kind": "sit"})


## the end of a split log, its bark and its year rings where they were in the tree: 0 a quarter, 1 a half, 2 a thin one left whole, 3 a slab
static func _split(k: Cd, i: int) -> String:
	var nm := "split_%d" % i
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 45.0)
	var l := PackedVector2Array()
	var R: float = [0.150, 0.105, 0.062, 0.135][i]
	var bark := 0                          # how many of its edges (the first ones) are bark
	match i:
		0:
			for j in 6:
				l.append(Vector2.from_angle(PI * 0.5 * j / 5.0) * R)
			l.append(v2(0.006, 0.010))
			bark = 5
		1:
			for j in 9:
				l.append(Vector2.from_angle(PI * j / 8.0) * R)
			bark = 8
		2:
			for j in 9:
				l.append(Vector2.from_angle(TAU * j / 9.0) * R)
			bark = 9
		3:
			for j in 5:
				l.append(Vector2.from_angle(PI * (0.28 + 0.44 * j / 4.0)) * R)
			l.append(v2(-0.088, 0.030))
			l.append(v2(0.082, 0.022))
			bark = 4
	var c := Vector2.ZERO
	for q in l:
		c += q / l.size()
	p.push(Transform3D(Basis.IDENTITY, Vector3(-c.x, -c.y, 0)))
	var b: Variant = p.buf("endg")
	var was: int = b.u.size()
	p.plate("endg", l, 0.0, {"pic": false})
	for j in range(was, b.u.size()):      # (a slice of a trunk a metre through is what the picture has; these were thinner trees)
		var q: Vector3 = p.xf.affine_inverse() * (b.v[j] as Vector3)
		b.u[j] = v2(0.5 + q.x * 2.7, 0.5 - q.y * 2.7)
	for j in l.size():
		var a := l[j]
		var e := l[(j + 1) % l.size()]
		var d := (e - a).normalized()
		p.quad("beam.k" if j < bark else "woodw", Vector3(a.x, a.y, 0), Vector3(e.x, e.y, 0), Vector3(e.x, e.y, -0.42), Vector3(a.x, a.y, -0.42), Vector3(d.y, -d.x, 0))
	p.pop()
	return nm


static func _week(z: Node3D, k: Cd) -> void:
	const HW := 0.935
	const UP := 2.30
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(29.1, FY, FC)))      # (it looks west; x runs to the south)
	var holes: Array = []
	var ops: Array = []
	for j in 7:
		ops.append({"s": (j - 3) * BAY, "w": HW * 2.0, "h": UP + HW, "head": "round", "n": 14, "orders": [], "rev": "brk.s", "deep": 0.9, "sill": ""})
		holes.append(Cd.hole(ops[j]))
	k.skin("brk.s", -7.8, 7.8, 0.0, 4.3, holes)
	for op: Dictionary in ops:
		k.opening(op)
	for j in 8:      # each pier has a foot of the old stone, rounded by barrows
		var x := (j - 3.5) * BAY
		k.bx("old.d", maxf(-7.8, x - 0.20), 0.0, -0.5, minf(7.8, x + 0.20), 0.62, 0.05, 0.04, "bn")
		k.sol_box(maxf(-7.8, x - 0.18), 0.0, -0.9, minf(7.8, x + 0.18), 4.0, 0.03)
	k.quad("pt.#120f0c", Vector3(-7.8, 0, -0.88), Vector3(7.8, 0, -0.88), Vector3(7.8, 3.4, -0.88), Vector3(-7.8, 3.4, -0.88), Vector3(0, 0, 1))
	k.sol_box(-7.8, 0.0, -0.9, 7.8, 3.4, -0.3)
	# which day each is for, over its crown: one stone let in for every day gone
	for j in 7:
		for i in j + 1:
			k.lathe_z("slab", Vector3((j - 3) * BAY + (i - j * 0.5) * 0.115, UP + HW + 0.17, 0.0), 0.034, 0.012, 12)
	k.pop()
	# the wood. What is burnt in a day comes off its own arch, from the top; the evening of the seventh day the last is bare, and in the morning all are full
	var rng := RandomNumberGenerator.new()
	rng.seed = 707
	var tops: Array = []
	var lows: Array = []
	for j in 7:
		var up := Cd.new()
		var low := Cd.new()
		var y := 0.065
		var row := 0
		while y < UP + HW - 0.10:
			var half := HW if y < UP else sqrt(maxf(0.0, HW * HW - pow(y - UP, 2.0)))
			half -= 0.075
			var x := -half + rng.randf_range(0.0, 0.05)
			while x < half:
				var u := rng.randf()
				var i := 0 if u < 0.44 else (1 if u < 0.72 else (2 if u < 0.84 else 3))
				var s := rng.randf_range(0.86, 1.10)
				var w: Cd = low if y < 1.45 + 0.10 * sin(x * 3.0 + j) else up
				w.put(_split(w, i), Transform3D(Basis(Vector3.BACK, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, y + rng.randf_range(-0.012, 0.012), rng.randf_range(-0.12, 0.02))))
				x += rng.randf_range(0.125, 0.158)
			y += 0.112
			row += 1
		var xf := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(29.1, FY, FC)) * Transform3D(Basis.IDENTITY, Vector3((j - 3) * BAY, 0.0, 0.0))
		tops.append(z.mover("WoodTop%d" % j, up, xf))
		lows.append(z.mover("Wood%d" % j, low, xf))
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		var day := posmod(int(z.host.sim_day) + 1, 7)      # (nought: Sanḍē; the world's first day was a Manḍē)
		var h: float = z.host.sim_hour
		for j in 7:
			(tops[j] as Node3D).visible = j > day or j == day and h < 12.0
			(lows[j] as Node3D).visible = j > day or j == day and h < 20.0)


## the mouth: one arch in a breast of brick as thick as a wall of the town's, and behind it nothing but fire; beside it the kettle's back, black
static func _mouth(z: Node3D, k: Cd) -> void:
	const X := 2.7                         # how far it stands out from the wall
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(16.6, FY, FC)))      # (it looks east; x runs to the north)
	var mouth := Cd.moved(Cd.outline("round", 1.24, 1.30, 16), v2(0, 0.52))
	# the breast narrows as it goes up, till it is the chimney
	const LEVELS := [[0.0, 1.62, 2.70], [2.25, 1.62, 2.70], [3.0, 1.30, 2.45], [3.9, 1.02, 2.62], [5.4, 0.92, 2.72]]      # height, half its width, how far out its face stands
	k.skin("brk.s", -1.62, 1.62, 0.62, 2.25, [mouth], X)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-1.62, 0, X + 0.02)))
	Old.lay(k, 3.24, 0.64, 77, [Cd.moved(mouth, v2(1.62, 0.0))], {"big": 0.62, "ragged": false, "back": true})
	k.pop()
	for i in range(1, 4):
		var a: Array = LEVELS[i]
		var b: Array = LEVELS[i + 1]
		k.quad("brk.s", Vector3(-float(a[1]), a[0], a[2]), Vector3(float(a[1]), a[0], a[2]), Vector3(float(b[1]), b[0], b[2]), Vector3(-float(b[1]), b[0], b[2]), Vector3(0, 0.2, 1).normalized())
		for s: float in [-1.0, 1.0]:
			k.quad("brk.s", Vector3(s * float(a[1]), a[0], 0), Vector3(s * float(a[1]), a[0], a[2]), Vector3(s * float(b[1]), b[0], b[2]), Vector3(s * float(b[1]), b[0], 0), Vector3(s, 0.2, 0).normalized())
	for s: float in [-1.0, 1.0]:
		k.quad("brk.s", Vector3(s * 1.62, 0, 0), Vector3(s * 1.62, 0, X), Vector3(s * 1.62, 2.25, X), Vector3(s * 1.62, 2.25, 0), Vector3(s, 0, 0))
	k.bx("old.d", -1.72, 2.20, 0.0, 1.72, 2.34, X + 0.09, 0.02, "n")
	k.sol_box(-1.64, 0.0, 0.0, 1.64, 4.4, X + 0.02)
	# round the mouth a ring of stones, an iron lintel plate, two iron doors, open
	k.voussoirs(["old.d", "old.d"], mouth, 0.26, 0.52, X + 0.05, 0.235, 0.12, "")
	k.rule("brk.s", Cd.up3(mouth, X + 0.05), Cd.up3(mouth, 1.2), -1.0)
	k.quad("ash", Vector3(-0.62, 0.52, X + 0.05), Vector3(0.62, 0.52, X + 0.05), Vector3(0.62, 0.52, 1.2), Vector3(-0.62, 0.52, 1.2), Vector3.UP)
	k.bx("old.h", -0.86, 0.38, X - 0.02, 0.86, 0.525, X + 0.30, 0.025, "n")
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, s * 1.95), Vector3(s * 0.66, 0.54, X + 0.10)))      # (hung at its outer edge; the leaf's x runs from the hinge)
		var leaf := PackedVector2Array([v2(0, 0), v2(-s * 0.60, 0)])
		for j in 10:
			var a := PI * 0.5 * j / 9.0
			leaf.append(v2(-s * 0.60 * (1.0 - sin(a)), -0.66 - 0.60 * cos(a)))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		k.prism("fe.b", leaf, -0.016, 0.016, {"ch": 0.004})
		k.pop()
		for y: float in [0.16, 0.80]:
			k.bx("iron", minf(0.03 * s, -s * 0.52), y - 0.025, 0.014, maxf(0.03 * s, -s * 0.52), y + 0.025, 0.030, 0.004)
		k.tube("iron", PackedVector3Array([Vector3(-s * 0.46, 0.44, 0.02), Vector3(-s * 0.46, 0.44, 0.08), Vector3(-s * 0.46, 0.62, 0.08), Vector3(-s * 0.46, 0.62, 0.02)]), 0.010, 6)
		k.pop()
	# the fire
	k.quad("pt.#0e0b09", Vector3(-1.0, 0.5, 1.15), Vector3(1.0, 0.5, 1.15), Vector3(1.0, 2.0, 1.15), Vector3(-1.0, 2.0, 1.15), Vector3(0, 0, 1))
	for i in 4:
		k.put(Kitchen.flames(k, 1.05 - 0.10 * (i % 2), 0.92 - 0.10 * i), Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.0)), Vector3(0.08 * sin(i * 3.0), 0.54, 1.34 + 0.26 * i)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for j in 16:
		var a := rng.randf_range(-0.5, 0.5)
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.BACK, PI * 0.5 + rng.randf_range(-0.2, 0.2)), Vector3(a, 0.57 + 0.05 * (j % 3), rng.randf_range(1.45, 2.35))))
		k.lathe("g.ember" if j % 3 else "burnt", PackedVector2Array([v2(0.0, -0.20), v2(0.045, -0.19), v2(0.05, 0.0), v2(0.042, 0.19), v2(0.0, 0.20)]), 7)
		k.pop()
	k.put(Parts.soot(k, false, 2.2), Transform3D(Basis.IDENTITY.scaled(Vector3(1.5, 1.0, 1.0)), Vector3(0, 1.95, X + 0.012)))
	# on its right the kettle, walled in to its shoulders
	k.bx("brk.s", 1.62, 0.0, 0.0, 4.55, 1.55, 2.45, 0.0, "bnw")
	k.bx("old.d", 1.60, 1.50, 0.0, 4.62, 1.64, 2.52, 0.02, "nw")
	k.sol_box(1.6, 0.0, 0.0, 4.6, 1.64, 2.5)
	k.push(Transform3D(Basis.IDENTITY, Vector3(3.12, 1.64, 1.24)))
	k.lathe("copp.k", PackedVector2Array([v2(1.16, 0.0), v2(1.19, 0.06), v2(1.19, 0.30), v2(1.12, 0.62), v2(0.92, 0.93), v2(0.62, 1.13), v2(0.34, 1.20), v2(0.32, 1.24), v2(0.32, 1.36), v2(0.25, 1.38), v2(0.0, 1.38)]), 48)
	for a in 24:      # the seam where it was closed, hammered
		var t := TAU * a / 24.0
		k.ball("copp.k", Vector3(cos(t) * 1.195, 0.16, sin(t) * 1.195), 0.020, 6, 0.6)
	k.pop()
	k.tube("pipe", Cd.bend(PackedVector3Array([Vector3(3.12, 2.95, 1.24), Vector3(3.12, 3.35, 1.24), Vector3(5.2, 3.35, 1.24), Vector3(7.45, 3.05, 1.24)]), 0.3, 5), 0.11, 14, true)
	# on its left where the ash comes out, and what it is worked with
	k.bx("brk.s", -3.9, 0.0, 0.0, -1.62, 0.92, 1.7, 0.0, "bne")
	k.bx("old.d", -3.96, 0.86, 0.0, -1.60, 0.98, 1.78, 0.02, "ne")
	k.sol_box(-3.95, 0.0, 0.0, -1.6, 0.98, 1.75)
	k.bx("void", -3.1, 0.10, 1.66, -2.3, 0.62, 1.706, 0.0, "nb")
	k.bx("iron", -3.18, 0.05, 1.68, -2.22, 0.10, 1.76, 0.006)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-2.7, 0.0, 1.85)))
	heap(k, "ash", 0.75, 0.30, 1)
	k.pop()
	for j in 4:
		var x := -2.0 - 0.34 * j
		k.tube("iron" if j != 2 else "beam", PackedVector3Array([Vector3(x, 0.98, 1.30 + 0.06 * j), Vector3(x + 0.04, 2.95, 0.05)]), 0.014 if j != 2 else 0.02, 7, true)
	for j in 2:
		k.put(Shed.bucket(k, "stave"), Transform3D(Basis(Vector3.UP, j * 1.4), Vector3(-3.3 + 0.5 * j, 0.0, 2.35 + 0.15 * j)))
	k.pop()
	z.omni(Vector3(18.35, FY + 1.05, FC), FIRE, 1.6, 9.0, {"flick": 1.0, "gi": 1.2, "fog": 1.2, "shadow": true, "cube": true, "size": 0.12, "name": "Mouth"})
	z.area(Vector3(19.42, FY + 1.15, FC), Vector3(1, 0.05, 0), 1.15, 1.1, FIRE, 6.5, 15.0, {"gi": 1.4, "fog": 0.8, "spec": 0.35, "flick": 0.6, "name": "Glow"})


## a heap, as it falls: R wide, H high
static func heap(k: Cd, key: String, R: float, H: float, seed_: int) -> void:
	var rows: Array = []
	for i in 8:
		var u := 1.0 - i / 7.0
		var row := PackedVector3Array()
		for j in 25:
			var a := TAU * (j % 24) / 24.0
			var rr := R * u * (1.0 + 0.10 * sin(a * 3.0 + seed_) + 0.06 * sin(a * 7.0 + seed_ * 2.0))
			row.append(Vector3(cos(a) * rr, H * pow(1.0 - u, 0.85) * (1.0 + 0.08 * sin(a * 5.0 + u * 7.0)) - (0.02 if i == 0 else 0.0), sin(a) * rr))
		rows.append(row)
	k.sheet(key, rows, true, -1.0)


## the north wall: six ways the hot water goes, a wheel to each and a slip of clay that says which; and over them the bell that is rung from the hot room
static func _pipes(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.tube("pipe", PackedVector3Array([Vector3(-5.45, 3.05, 0.35), Vector3(2.6, 3.05, 0.35)]), 0.13, 16, true)
		for j in 6:
			var x := -4.6 + 1.25 * j
			k.tube("pipe", PackedVector3Array([Vector3(x, 3.05, 0.35), Vector3(x, 1.75, 0.35), Vector3(x, 1.05, 0.35), Vector3(x, 0.55, 0.30), Vector3(x, 0.42, -0.05)]), 0.065, 12)
			for y: float in [0.86, 2.10]:
				k.lathe_at("pipe", v2(x, 0.35), PackedVector2Array([v2(0.066, y - 0.05), v2(0.088, y - 0.04), v2(0.088, y + 0.04), v2(0.066, y + 0.05)]), 14)
			k.lathe_at("bron", v2(x, 0.35), PackedVector2Array([v2(0.066, 1.27), v2(0.10, 1.31), v2(0.11, 1.40), v2(0.10, 1.49), v2(0.066, 1.53)]), 14)
			k.tube("bron", PackedVector3Array([Vector3(x, 1.40, 0.42), Vector3(x, 1.40, 0.56)]), 0.018, 8)
			k.put(k.wheel_part("bron", 6, 0.10), Transform3D(Basis(Vector3.BACK, 0.4 * j).scaled(Vector3.ONE * 0.17), Vector3(x, 1.40, 0.56)))
			k.tube("rope", PackedVector3Array([Vector3(x, 1.34, 0.58), Vector3(x + 0.012, 1.13, 0.60)]), 0.004, 4)
			k.push(Transform3D(Basis(Vector3.BACK, 0.06 * sin(j * 2.0)), Vector3(x + 0.012, 1.02, 0.595)))
			k.lathe_z("terr", Vector3.ZERO, 0.115, 0.016, 18)
			for i in j + 1:
				k.lathe_z("pt.#14110d", Vector3((i % 3 - 1) * 0.052, 0.026 - 0.052 * (i / 3), 0.016), 0.016, 0.002, 8)
			k.pop()
		k.sol_box(-5.4, 0.0, 0.0, 2.6, 3.2, 0.6)
		# somebody knocks on the other side: a wire, a spring, a small bell
		k.tube("iron", PackedVector3Array([Vector3(-6.69, 2.62, 0.05), Vector3(3.62, 2.62, 0.05), Vector3(3.72, 2.56, 0.10)]), 0.004, 4)
		k.tube("iron", PackedVector3Array([Vector3(3.95, 2.30, 0.0), Vector3(3.95, 2.62, 0.05), Vector3(3.86, 2.70, 0.16), Vector3(3.76, 2.60, 0.20)]), 0.009, 6, true)
		k.push(Transform3D(Basis(Vector3.BACK, 0.25), Vector3(3.76, 2.60, 0.20)))
		k.lathe("bron", PackedVector2Array([v2(0.092, -0.17), v2(0.082, -0.14), v2(0.060, -0.07), v2(0.045, -0.02), v2(0.018, 0.0), v2(0.0, 0.002)]), 16)
		k.ball("bron", Vector3(0, -0.165, 0), 0.018, 8)
		k.pop())


## the stokers' end of it
static func _stokers(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 2, func(_L: float) -> void:      # (seen from inside x runs from east to west: the door is at +4.3)
		k.sb("scrub", -5.4, 0.40, 0.08, -0.9, 0.46, 0.52, 0.008)
		for x: float in [-5.2, -3.15, -1.1]:
			k.bx("scrub", x - 0.04, 0.0, 0.12, x + 0.04, 0.40, 0.48, 0.0, "tb")
		k.bx("scrub", -5.4, 1.84, 0.0, -0.9, 1.94, 0.03, 0.006, "n")
		for j in 7:
			var x := -5.1 + 0.66 * j
			k.tube("iron", PackedVector3Array([Vector3(x, 1.89, 0.03), Vector3(x, 1.88, 0.10), Vector3(x, 1.92, 0.12)]), 0.007, 6, true)
			if j % 3 != 1:
				k.put(Craft.robe(k, ["mu.#6d6555", "mu.#4a443a", "mu.#807763"][j % 3], ["mu.#6d6555", "mu.#4a443a", "mu.#807763"][j % 3], 1.0), Transform3D(Basis(Vector3.UP, 0.1 * sin(j * 2.0)), Vector3(x, 1.885, 0.11)))
		k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(-1.15, 0.46, 0.30))))
	k.put(Kitchen._loaf(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(27.3, FY + 0.46, 7.70)))
	k.put(Shed.bucket(k, "stave"), Transform3D(Basis.IDENTITY, Vector3(28.4, FY, 7.1)))
	for q: Array in [[20.55, 2.75, 1, 2.2], [20.9, 3.25, 5, 4.4]]:
		k.put(Street._cat(k, q[2]), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], FY, q[1])))
	k.push(Transform3D(Basis.IDENTITY, Vector3(21.3, FY, -5.9)))      # nut shells from the kitchens: they burn hottest
	heap(k, "soil", 1.05, 0.62, 3)
	k.pop()
	k.sol_cyl(Vector3(21.3, FY, -5.9), 0.8, 0.5)
	for q: Array in [[24.4, -3.6, 1.0], [24.2, 4.4, 0.8]]:
		var top := FY + Old.over([16.6, 30.0], [-7.6, 8.0], SPRING, RISE, v2(q[0], q[1]))
		k.tube("iron", PackedVector3Array([Vector3(q[0], top, q[1]), Vector3(q[0], FY + 3.02, q[1])]), 0.007, 5)
		k.put(Stores._lantern(k), Transform3D(Basis.IDENTITY, Vector3(q[0], FY + 3.04, q[1])))
		z.omni(Vector3(q[0], FY + 2.70, q[1]), TALLOW, q[2], 10.0, {"gi": 1.0, "fog": 0.6, "flick": 0.15, "spec": 0.3})
	# a barrow, half unloaded: this evening's
	k.push(Transform3D(Basis(Vector3.UP, 2.5), Vector3(26.2, FY, -2.0)))
	for s: float in [-0.36, 0.36]:
		k.tube("beam", PackedVector3Array([Vector3(-1.25, 0.72, s * 0.9), Vector3(-0.5, 0.52, s), Vector3(0.75, 0.42, s * 0.8)]), 0.032, 7, true)
		k.tube("beam", PackedVector3Array([Vector3(-0.45, 0.52, s), Vector3(-0.55, 0.0, s * 1.15)]), 0.028, 6, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.82, 0.30, -0.05)))
	k.lathe_z("beam", Vector3.ZERO, 0.30, 0.10, 20)
	k.lathe_z("iron", Vector3(0, 0, 0.10), 0.09, 0.02, 12)
	k.pop()
	k.bx("scrub", -0.55, 0.50, -0.42, 0.50, 0.54, 0.42, 0.0)
	for s: float in [-0.42, 0.40]:
		k.bx("scrub", -0.55, 0.54, s, 0.50, 0.86, s + 0.025, 0.0)
	k.sol_box(-0.6, 0.0, -0.45, 1.1, 0.8, 0.45)
	for j in 7:
		k.put(_split(k, j % 4), Transform3D(Basis.from_euler(Vector3(0.0, 0.08 * sin(j * 2.0), j * 1.3)), Vector3(-0.42 + 0.14 * (j % 5), 0.64 + 0.13 * (j / 5), 0.22)))
	k.pop()
