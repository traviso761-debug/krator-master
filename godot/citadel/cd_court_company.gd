extends RefCounted
## THE GATE COMPANY (court.company), who are called the Biwer after their cry. A long low room, whitewashed never, and in the midst of it a fire with eight cloaks round it that stand by
## themselves. Over the two ends lie trunks and boards, black with smoke, as low as a cellar; over the fire they go up: sixteen trunks, each laid on the next one, and the last one on the
## first. None of them gets as far as the middle and none is held by anything but its neighbour, which is how a watch works too. What they leave open is a round of sky, and the smoke
## finds it. It is the way herdsmen on the high plain have roofed a round house for as long as there have been herdsmen.
## Axes: the great court's (cd_z_court.gd): x 59..68, z -42..-14, the floor y 0. `out` draws what stands over its roof (in the world's axes, for cd_shell_court.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Old := preload("res://citadel/cd_old.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")
const Small := preload("res://citadel/cd_vizier_ledgers.gd")      # (its candles, ink-pots and chairs)
const DAY := Color(0.97, 0.965, 1.0)
const TALLOW := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.77, 0.52)
const EVE := {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.0}
const OAK := "oak"
const DARK := "oak.d"
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "ta.#16283f", "sill": "old.d"}
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl"}
const RING := Vector2(63.4, -28.0)       # the fire
const AWAY := 2.05                       # so far from it stand the cloaks
const CEIL := 4.71                       # the boards over the two ends
const BEAM := "beam.k"
const TRUNK := "wd.#57442f"
# the roof over the fire
const LOGS := 16
const FOOT := 4.18                       # where a trunk stands on the ring of timber ...
const EYE := 0.90                        # ... and by how much it misses the middle
const LOW := 4.86                        # its middle line over the ring
const PITCH := 0.70
const THICK := 0.103
const COVER := 1.30                      # so far in the boards go; within that one sees the sky between the trunks
const RIM := 8.20                        # the upper edge of the kerb round it


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## how high the middle line of a trunk is at a distance from the middle (all sixteen alike: what is laid over them is one round surface)
static func up_at(r: float) -> float:
	return LOW + PITCH * (sqrt(FOOT * FOOT - EYE * EYE) - sqrt(maxf(r * r - EYE * EYE, 0.0)))


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var C := RING
	var win: Array = []
	for j in 5:
		win.append({"x": -10.4 + 5.2 * j, "y": 2.6, "w": 0.9, "h": 1.4, "head": "trap", "orders": [[0.12, -0.02, DARK]], "rev": "ta.#16283f", "deep": 0.42, "fill": "ja.k", "fill_d": 0.36, "lamp": [DAY, 6.2, 12.0, 0.6]})
	var r := Rooms.dress(z, "court.company", {"bands": [[0.0, 0.16, "cu.sl", 0.02], [0.16, 9.0, "cry"]], "door": {"o": FRAME}, "wall_h": CEIL + 0.02, "ceil": {"k": "none"}}, {"win": {1: win}})
	k.sol_floor(r["poly"], 0.0)
	# up to the wall: whoever goes on watch goes by this door, and is not seen again for four hours
	k.put(Old.postern(k), Transform3D(Basis.IDENTITY, Vector3(65.15, 0.0, -42.0)))
	# the floor, and the path they have worn round the fire: three times, whoever goes on watch
	k.flat("flag.d", r["poly"], 0.0)
	var way: Array = [PackedVector3Array(), PackedVector3Array()]
	for j in 97:
		for e in 2:
			var a := TAU * j / 96.0
			var p := C + v2(cos(a), sin(a)) * (2.52 if e == 0 else 3.42)
			way[e] = (way[e] as PackedVector3Array) + PackedVector3Array([Vector3(p.x, 0.003, p.y)])
	k.ribbon("worn.p", way[0], way[1])
	_roof(z, k)
	_hearth(z, k)
	_round_it(z, k)
	z.use(Vector3(C.x + AWAY * cos(PI * 0.75), 1.3, C.y - AWAY * sin(PI * 0.75)), "Step into it", func() -> bool:
		return true, {"reach": 1.9, "sub": "a cloak of felt, as stiff as a board"})
	_shelf(z, k, r)
	_mess(z, k, r)
	z.bounce(Vector3(63.5, 3.9, -28.0), Vector3(9.7, 8.3, 28.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(63.5, 2.3, -28.0), Vector3(9.4, 5.0, 28.4), {"box": true, "interior": true, "ambc": Color(0.60, 0.58, 0.56), "ambe": 0.20, "off": Vector3(-2.0, -0.4, -5.0)})
	z.probe(Vector3(C.x, 6.35, C.y), Vector3(8.9, 3.1, 8.9), {"box": true, "interior": true, "ambc": Color(0.60, 0.56, 0.52), "ambe": 0.10, "off": Vector3(0.0, -1.2, 0.0)})
	z.thing({"id": "court.company.wall", "p": Vector3(59.08, 1.7, -22.0), "kind": "look", "reach": 3.2})
	z.thing({"id": "court.company.cloaks", "p": Vector3(C.x - AWAY, 1.2, C.y), "kind": "look", "reach": 4.0})
	z.thing({"id": "court.company.ring", "p": Vector3(C.x, 0.05, C.y + 2.95), "kind": "look", "reach": 2.4})
	z.thing({"id": "court.company.roof", "p": Vector3(C.x, 4.4, C.y), "kind": "look", "reach": 5.0})


# ------------------------------------------------------------------ the roof
static func _roof(z: Node3D, k: Cd) -> void:
	var C := RING
	var n0 := C.y - 4.42
	var s0 := C.y + 4.42
	# two timbers from wall to wall, each on three short ones that come out of the wall one under the other
	for w: float in [n0, s0]:
		k.bx(BEAM, 59.0, 4.04, w - 0.18, 68.0, 4.46, w + 0.18, 0.012, "ew")
		for e in 3:
			var l := 0.92 - 0.28 * e
			var y := 4.04 - 0.15 * (e + 1)
			k.bx(BEAM, 59.0, y, w - 0.13, 59.0 + l, y + 0.15, w + 0.13, 0.012, "wt")
			k.bx(BEAM, 68.0 - l, y, w - 0.13, 68.0, y + 0.15, w + 0.13, 0.012, "et")
	k.bx(BEAM, 59.0, 4.10, C.y - 0.26, 59.34, 4.46, C.y + 0.26, 0.012, "wt")
	k.bx(BEAM, 67.44, 4.10, C.y - 0.26, 68.0, 4.46, C.y + 0.26, 0.012, "et")
	# over the ends: trunks along the room, boards on them
	for q: Array in [[-42.0, n0 + 0.10], [s0 - 0.10, -14.0]]:
		for j in 8:
			var x := 59.56 + 1.125 * j
			var a := 0.012 * sin(j * 2.7 + float(q[0]))
			k.tube(TRUNK, PackedVector3Array([Vector3(x + a, 4.580, q[0]), Vector3(x - a, 4.580, q[1])]), 0.122 + 0.008 * sin(j * 3.9), 12)
		k.flat("smok.w", Cd.rect2(59.0, q[0], 68.0, q[1]), CEIL, false)
	var c0 := Cd.ring(48, 4.37, C)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(59.0, n0 - 0.12, 68.0, s0 + 0.12), [c0]):
		k.flat("smok.w", q, CEIL, false)
	# the ring of timber on the two of them, in eight pieces, pegged where they meet
	k.band(BEAM, Cd.ring(LOGS, 4.36, C, PI / LOGS), Cd.ring(LOGS, 4.02, C, PI / LOGS), 4.46, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0.0, C.y)))
	for i in LOGS:
		var a0 := Vector2.from_angle(TAU * (i + 0.5) / LOGS) * 4.02
		var a1 := Vector2.from_angle(TAU * (i + 1.5) / LOGS) * 4.02
		var m := -(a0 + a1).normalized()
		k.quad(BEAM, Vector3(a0.x, 4.46, a0.y), Vector3(a1.x, 4.46, a1.y), Vector3(a1.x, 4.735, a1.y), Vector3(a0.x, 4.735, a0.y), Vector3(m.x, 0, m.y))
	# the sixteen
	var beta := asin(EYE / FOOT)
	var D := sqrt(FOOT * FOOT - EYE * EYE)
	var half := EYE * tan(PI / LOGS)
	for j in LOGS:
		var t := TAU * j / LOGS
		var foot := Vector2.from_angle(t) * FOOT
		var dir := (-Vector2.from_angle(t)).rotated(-beta)
		var p := func(l: float) -> Vector3: return Vector3(foot.x + dir.x * l, LOW + PITCH * l, foot.y + dir.y * l)
		k.tube(TRUNK, PackedVector3Array([p.call(-0.26), p.call(D * 0.5), p.call(D + half + 0.16 + 0.05 * sin(j * 2.1))]), PackedFloat32Array([THICK * 1.10, THICK * 1.03, THICK * 0.985]), 12, true)
		# lashed to the one it lies on
		var at: Vector3 = p.call(D + half)
		var next := (-Vector2.from_angle(t - TAU / LOGS)).rotated(-beta)
		var along := (dir + next).normalized()
		var side := Vector3(-along.y, 0.0, along.x)
		for g in 3:
			var ring := PackedVector3Array()
			var mid := at + Vector3(along.x, PITCH * 0.98, along.y) * (0.020 * (g - 1)) - Vector3(0, THICK * 1.2, 0)
			for i in 15:
				var a := TAU * i / 14.0
				ring.append(mid + side * cos(a) * (THICK + 0.022) + Vector3(0, sin(a) * (THICK * 2.25 + 0.012), 0))
			k.tube("rope", ring, 0.0085, 5)
	# the boards over them, and round the hole a kerb of lime that has never got quite black
	var prof := PackedVector2Array([v2(4.38, CEIL - 0.02)])
	for r: float in [4.38, 3.9, 3.4, 2.9, 2.45, 2.05, 1.70, 1.45, COVER]:
		prof.append(v2(r, up_at(r) + THICK * 1.24))
	k.lathe("tue", prof, 64, 0.0, TAU, true)
	k.lathe("lime.w", PackedVector2Array([v2(COVER, up_at(COVER) + THICK * 1.24 - 0.01), v2(COVER, RIM)]), 48, 0.0, TAU, true)
	# across it an iron, and from that the kettle hangs
	var top := up_at(EYE) + PITCH * half + THICK * 1.25 + 0.016
	k.tube("fe", PackedVector3Array([Vector3(-1.16, top, 0.10), Vector3(1.16, top, -0.10)]), 0.017, 8, true)
	k.tube("iron", PackedVector3Array([Vector3(0, 1.46, 0), Vector3(0, top, 0)]), 0.007, 6)
	k.pop()
	# no sun but by the hole
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(58.4, -42.6, 68.6, -13.4), [Cd.ring(24, COVER + 0.03, C)]):
		(z.sh as Cd).flat("shade", q, 7.30, true)
	z.area(Vector3(C.x, RIM - 0.08, C.y), Vector3.DOWN, 1.78, 1.78, DAY, 21.0, 12.5, {"role": "day", "shadow": true, "gi": 0.9, "fog": 1.0, "spec": 0.0, "name": "Eye"})
	z.spot(Vector3(C.x, RIM + 0.5, C.y), Vector3(C.x + 0.5, 0.0, C.y + 0.6), DAY, 3.4, 13.0, 9.5, {"role": "day", "shadow": true, "gi": 0.4, "fog": 6.0, "edge": 1.6, "spec": 0.0, "name": "Smoke"})
	Garden.steam(z, Vector3(C.x, 1.7, C.y), 0.22, {"n": 26, "size": 1.5, "up": 1.05, "life": 6.4, "a": 0.085, "col": Color(0.52, 0.53, 0.57), "far": 40.0})


## what of it stands over the roof: a round kerb, limed like the house, slate on it, and a flap of felt on a hoop, which is pulled over when it rains (the world's axes; `deck` the roof's height)
static func out(z: Node3D, k: Cd, deck: float) -> void:
	var y := RIM - 1.5
	k.push(Transform3D(Basis.IDENTITY, Vector3(RING.x, 0.0, RING.y + 60.0)))
	k.lathe("lead.p", PackedVector2Array([v2(1.80, deck + 0.004), v2(1.58, deck + 0.02), v2(1.56, deck + 0.16)]), 40)
	k.lathe("oc.w", PackedVector2Array([v2(1.555, deck - 0.1), v2(1.53, y)]), 40)
	k.lathe("cu.sl", PackedVector2Array([v2(1.53, y - 0.03), v2(1.62, y - 0.02), v2(1.63, y + 0.05), v2(1.28, y + 0.07), v2(1.28, y - 0.06)]), 40)
	k.sol_cyl(Vector3(0, deck, 0), 1.60, y + 0.05 - deck)
	# the flap, thrown back, and its rope
	var hoop := func(a: float, lift: float) -> Vector3: return Vector3(1.48 * cos(a), y + 0.09 + 1.48 * sin(a) * sin(lift), 1.48 * sin(a) * cos(lift))
	var rows: Array = []
	for i in 5:
		var row := PackedVector3Array()
		var lift := lerpf(0.62, 0.05, i / 4.0)
		for j in 17:
			var a := PI * j / 16.0
			row.append((hoop.call(a, lift) as Vector3) + Vector3(0, 0.02 * sin(j * 1.9 + i), 0.0))
		rows.append(row)
	for i in 4:
		k.sheet("felt.b", [rows[i], rows[i + 1]], false, 1.0, true)
	for i in [0, 4]:
		k.tube("beam", rows[i], 0.022, 7, true)
	k.tube("rope", PackedVector3Array([rows[0][8], Vector3(0.10, deck + 0.5, 2.3), Vector3(0.12, deck + 0.05, 2.5)]), 0.010, 5)
	k.lathe_at("river.d", v2(0.12, 2.52), PackedVector2Array([v2(0.0, deck + 0.20), v2(0.10, deck + 0.17), v2(0.16, deck + 0.08), v2(0.13, deck)]), 12)
	k.pop()
	Garden.steam(z, Vector3(RING.x, y + 0.5, RING.y + 60.0), 0.7, {"n": 18, "size": 2.4, "up": 1.0, "a": 0.10, "life": 7.0, "col": Color(0.66, 0.67, 0.72), "far": 260.0})


# ------------------------------------------------------------------ the fire
static func _hearth(z: Node3D, k: Cd) -> void:
	var C := RING
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0, C.y)))
	k.lathe("old.d", PackedVector2Array([v2(0.84, 0.0), v2(0.82, 0.30), v2(0.79, 0.34), v2(0.60, 0.34), v2(0.57, 0.30), v2(0.55, 0.18)]), 28)
	k.lathe("ash", PackedVector2Array([v2(0.56, 0.20), v2(0.30, 0.245), v2(0.0, 0.26)]), 24)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		k.tube("burnt", PackedVector3Array([Vector3(cos(a) * 0.48, 0.27, sin(a) * 0.48), Vector3(cos(a + 0.2) * 0.06, 0.33 + 0.03 * (i % 2), sin(a + 0.2) * 0.06)]), 0.036, 8, true)
	k.lathe("g.ember", PackedVector2Array([v2(0.17, 0.262), v2(0.09, 0.290), v2(0.0, 0.296)]), 14)
	k.pop()
	k.sol_cyl(Vector3(C.x, 0, C.y), 0.84, 0.34)
	for a: float in [0.0, PI * 0.5]:
		k.put(Kitchen.flames(k, 0.52, 0.52), Transform3D(Basis(Vector3.UP, a), Vector3(C.x, 0.29, C.y)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 1.02, C.y)))      # a kettle on a chain out of the hole in the roof
	k.lathe("fe.b", PackedVector2Array([v2(0.0, -0.02), v2(0.13, 0.0), v2(0.19, 0.08), v2(0.185, 0.16), v2(0.12, 0.23), v2(0.075, 0.25), v2(0.075, 0.27), v2(0.02, 0.29), v2(0.018, 0.32), v2(0.0, 0.325)]), 24)
	k.tube("fe.b", PackedVector3Array([Vector3(0.17, 0.12, 0), Vector3(0.25, 0.16, 0), Vector3(0.29, 0.25, 0)]), PackedFloat32Array([0.024, 0.018, 0.013]), 8, true)
	var bow := PackedVector3Array()
	for i in 13:
		bow.append(Vector3(0, 0.20 + 0.24 * sin(PI * i / 12.0), cos(PI * i / 12.0) * 0.165))
	k.tube("iron", bow, 0.008, 6)
	k.pop()
	z.omni(Vector3(C.x, 0.72, C.y), FIRE, 5.6, 12.5, {"shadow": true, "gi": 1.4, "fog": 0.6, "flick": 0.30, "spec": 0.0, "size": 0.05})


## eight cloaks, eight rounds of felt to sit on, and what has been left there
static func _round_it(z: Node3D, k: Cd) -> void:
	var C := RING
	for j in 8:      # the one towards the door is turned the other way
		var a := PI + TAU * j / 8.0 + 0.05 * sin(j * 2.3)
		var d := v2(cos(a), sin(a))
		var at := C + d * (AWAY + 0.05 * sin(j * 1.7))
		var face := d if j == 0 else -d
		var turn := atan2(face.x, face.y) + 0.10 * sin(j * 3.1)
		k.put(_cloak(k, j), Transform3D(Basis(Vector3.UP, turn), Vector3(at.x, 0, at.y)))
		k.sol_cyl(Vector3(at.x, 0, at.y), 0.40, 1.7)
		if j > 0:      # and before each a pair of boots. (Whoever is on watch has his on)
			var b := at + face * 0.47
			k.put(Sets.boots(k, "le.#3a2a1e" if j % 3 else "le.#241a14"), Transform3D(Basis(Vector3.UP, turn + 0.16 * sin(j * 5.0)), Vector3(b.x, 0, b.y)))
		var m := C + Vector2.from_angle(a + PI / 8.0) * 1.60
		k.push(Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(m.x, 0.0, m.y)))
		k.lathe(WOOL[(j * 3 + 1) % 8], PackedVector2Array([v2(0.215, 0.0), v2(0.222, 0.016), v2(0.200, 0.034), v2(0.09, 0.031), v2(0.0, 0.028)]), 22)
		k.pop()
	# a bowl by one of them, a boot that is being mended by another
	var at0 := C + Vector2.from_angle(PI + PI / 8.0 + 0.24) * 1.42
	k.put(Small._empty(k), Transform3D(Basis.IDENTITY, Vector3(at0.x, 0.0, at0.y)))
	k.put(Small._empty(k), Transform3D(Basis(Vector3.UP, 1.0), Vector3(at0.x + 0.19, 0.0, at0.y - 0.06)))


## a shepherd's cloak, hood and all, of one piece of felt: it is worn by standing in it. Its front is +z; there is nobody in it. (Each as its owner has stood in it so far:
## height, half width, half depth, how far it gapes, how far it leans back)
const CUT := [[0.00, 0.505, 0.350, 0.34, 0.0], [0.22, 0.494, 0.338, 0.32, 0.0], [0.50, 0.480, 0.320, 0.29, 0.0], [0.80, 0.466, 0.300, 0.25, 0.0], [1.05, 0.456, 0.280, 0.22, 0.0], [1.20, 0.444, 0.258, 0.21, 0.0],
	[1.295, 0.414, 0.232, 0.22, -0.005], [1.355, 0.358, 0.206, 0.25, -0.010], [1.400, 0.280, 0.180, 0.32, -0.015], [1.430, 0.212, 0.160, 0.44, -0.015], [1.460, 0.172, 0.151, 0.62, -0.012], [1.510, 0.158, 0.157, 0.76, -0.008],
	[1.580, 0.154, 0.169, 0.84, -0.006], [1.650, 0.141, 0.170, 0.87, -0.012], [1.710, 0.112, 0.150, 0.85, -0.028], [1.755, 0.070, 0.108, 0.79, -0.052], [1.785, 0.026, 0.054, 0.70, -0.080]]
static func _felt(j: int, y: float, t: float, inward := 0.0) -> Vector3:
	var i := 0
	while i < CUT.size() - 2 and y > float(CUT[i + 1][0]):
		i += 1
	var u := clampf((y - float(CUT[i][0])) / (float(CUT[i + 1][0]) - float(CUT[i][0])), 0.0, 1.0)
	var w := lerpf(CUT[i][1], CUT[i + 1][1], u) - inward
	var d := lerpf(CUT[i][2], CUT[i + 1][2], u) - inward
	var e := lerpf(0.86, 0.72, smoothstep(0.5, 1.25, y)) if y < 1.40 else 0.95      # (squarer than an oval, and most so at the shoulders)
	var stiff := 1.0 - smoothstep(0.95, 1.38, y)
	var f := 1.0 + stiff * (0.045 * sin(t * 5.0 + j * 1.7) + 0.026 * sin(t * 9.0 + j * 2.9 + y * 0.8)) + 0.012 * sin(t * 3.0 + j + y * 3.0)
	return Vector3(signf(cos(t)) * pow(absf(cos(t)), e) * w * f, y, signf(sin(t)) * pow(absf(sin(t)), e) * d * f + lerpf(CUT[i][4], CUT[i + 1][4], u))


static func _cloak(k: Cd, j: int) -> String:
	var nm := "felt_cloak_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var key: String = ["wo.#6b655b", "wo.#37312a", "wo.#524b42", "wo.#8b8578"][j % 4]
	var outer: Array = []
	var inner: Array = []
	var lip: Array = [[], []]
	var M := 44
	for i in CUT.size():
		var y: float = CUT[i][0]
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for l in M + 1:
			var t := PI * 0.5 + float(CUT[i][3]) + (TAU - 2.0 * float(CUT[i][3])) * l / M
			var foot := 0.018 * sin(t * 2.0 + j) + 0.018 if i == 0 else 0.0      # (it does not hang quite even)
			a.append(_felt(j, y, t) + Vector3(0, foot, 0))
			b.append(_felt(j, y, t, 0.018) + Vector3(0, foot - (0.010 if y > 1.6 else 0.0), 0))
		outer.append(a)
		inner.append(b)
		(lip[0] as Array).append(PackedVector3Array([a[0], b[0]]))
		(lip[1] as Array).append(PackedVector3Array([a[M], b[M]]))
	p.sheet(key, outer, false, -1.0)
	p.sheet("wo.#14110e", inner, false, 1.0)
	for e in 2:
		p.sheet(key, lip[e], false, 1.0, true)
	p.sheet(key, [outer[outer.size() - 1], inner[inner.size() - 1]], false, 1.0, true)
	# the seam round the hood's foot; the cord it is shut with, which hangs down; and whose it is, in felt, between the shoulders
	var seam := PackedVector3Array()
	for l in M + 1:
		seam.append(_felt(j, 1.462, PI * 0.5 + 0.64 + (TAU - 1.28) * l / M, -0.002))
	p.tube("wo.#2a241d", seam, 0.0036, 5)
	var from := _felt(j, 1.33, PI * 0.5 - 0.27, -0.004)
	p.tube("rope", PackedVector3Array([from, from + Vector3(0.004, -0.14, 0.026), from + Vector3(-0.008, -0.31, 0.040)]), 0.0045, 5, true)
	for i in j + 1:
		var q := _felt(j, 1.13 - 0.042 * (i / 4), PI * 1.5 - (-0.0525 + 0.035 * (i % 4) + (0.0525 - 0.0175 * mini(j, 3))) / 0.40, -0.003)
		p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), q))
		p.lathe("wo.#1b1612" if j % 4 != 1 else "wo.#8b8578", PackedVector2Array([v2(0.0115, -0.006), v2(0.0105, 0.004), v2(0.0, 0.005)]), 9)
		p.pop()
	return nm


## where they sleep: a shelf of clay along the wall with the fire's flue in it, eight mats, and over each a peg
## a blanket a head, from home: no two of them come from one village
const WOOL := ["kl.brown", "ab.blue", "kl.hen", "rd.madder", "kl.sadu", "ab.red", "kl.awayo", "rd.sea"]
static func _shelf(z: Node3D, k: Cd, r: Dictionary) -> void:
	var c: Vector2 = r["c"]
	var y := 0.52
	var x0 := c.x + 2.15
	k.sb("ta.#54463a.m", x0 + 0.06, 0.0, -25.2, c.x + 4.5, y - 0.05, -14.05, 0.0, "tbe")
	k.bx(DARK, x0, y - 0.06, -25.28, c.x + 4.5, y, -14.0, 0.014, "be")
	k.bx("fe", x0 + 0.045, 0.10, -24.7, x0 + 0.062, 0.36, -24.3, 0.004, "e")      # (one stokes it here)
	k.bx("fe", x0 + 0.02, 0.21, -24.46, x0 + 0.05, 0.25, -24.40, 0.002)
	k.quad("g.ember", Vector3(x0 + 0.043, 0.115, -24.62), Vector3(x0 + 0.043, 0.115, -24.38), Vector3(x0 + 0.043, 0.130, -24.38), Vector3(x0 + 0.043, 0.130, -24.62), Vector3(-1, 0, 0))
	for j in 8:
		var w := -24.45 + 1.38 * j
		var at := Transform3D(Basis(Vector3.UP, 0.015 * sin(j * 2.0)), Vector3(c.x + 3.40, y, w))
		k.put(Bath.pad(k, "wo.#857d6e", 1.92, 0.80, 0.07), at)
		k.put(Parts.pillow(k, "mu.#a89f8c", 0.50, 0.30, 0.09), at * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.76, 0.068, 0.0)))
		z.bed(at * Vector3(0.0, 0.072, 0.0), Vector3.LEFT)
		if j % 3 != 2:      # a blanket folded in four, or as it was thrown off
			k.put(Parts.folded(k, WOOL[j]), at * Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.12 * sin(j * 3.0)), Vector3(-0.72, 0.066, 0)))
		else:
			k.put(_thrown(k, WOOL[j]), at * Transform3D(Basis.IDENTITY, Vector3(-0.35, 0.058, 0)))
		k.push(at * Transform3D(Basis.IDENTITY, Vector3(0.76, 0.06, 0)))      # what one lays one's neck on
		k.loft(OAK, [[Cd.rect2(-0.065, -0.14, 0.065, 0.14), 0.0], [Cd.rect2(-0.048, -0.12, 0.048, 0.12), 0.06], [Cd.rect2(-0.055, -0.15, 0.055, 0.15), 0.105]], false, {"top": true})
		k.pop()
		if j != 5:      # a cap on its peg; one is out
			k.put(_cap(k, j % 4), Transform3D(Basis(Vector3.BACK, 0.10) * Basis(Vector3.UP, 0.2 * sin(j * 4.0)), Vector3(c.x + 4.385, 1.73, w)))
		k.tube("iron", PackedVector3Array([Vector3(c.x + 4.5, 1.74, w), Vector3(c.x + 4.40, 1.74, w), Vector3(c.x + 4.38, 1.78, w)]), 0.008, 6, true)
	for w: float in [-20.0, -15.4]:
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.4, 2.80, w)))
		k.tube("iron", PackedVector3Array([Vector3(c.x + 0.4, 2.80, w), Vector3(c.x + 0.4, 4.30, w)]), 0.005, 5)
		z.omni(Vector3(c.x + 0.4, 2.52, w), TALLOW, 0.9, 6.5, EVE)
	z.thing({"id": "court.company.beds", "p": Vector3(c.x + 2.6, 0.7, -19.6), "kind": "sit", "reach": 2.6})
	z.thing({"id": "court.company.cap", "p": Vector3(c.x + 4.3, 1.74, -24.45 + 1.38 * 5), "kind": "look", "reach": 3.2})


static func _thrown(k: Cd, key: String) -> String:
	var nm := "court_thrown_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	Parts.cloth(p, key, 1.1, 0.74, 26, 18, func(u: float, v: float) -> Vector3:
		var a := u * 1.10 - 0.55
		var b := v * 0.74 - 0.37
		var lift := 0.028 + 0.045 * maxf(0.0, sin(a * 11.0 + b * 4.0)) * (1.0 - absf(b) * 1.6) + 0.03 * maxf(0.0, sin(b * 13.0 - a * 5.0 + 1.0))
		return Vector3(a * (1.0 - 0.16 * absf(sin(b * 5.0))), lift * minf(1.0, 6.0 * minf(minf(u, 1.0 - u), minf(v, 1.0 - v)) + 0.15), b), true, false)
	return nm


## the other end: a table, their pikes, the drum by which the hours are told
static func _mess(z: Node3D, k: Cd, r: Dictionary) -> void:
	var c: Vector2 = r["c"]
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x - 0.6, 0, -37.0)))
	for i in 3:
		k.bx(OAK, -0.42 + 0.282 * i, 0.71, -1.7, -0.42 + 0.282 * i + 0.277, 0.755, 1.7, 0.006)
	for w: float in [-1.35, 1.35]:
		k.bx(DARK, -0.36, 0.64, w - 0.04, 0.36, 0.71, w + 0.04, 0.0)
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, s * 0.31 - 0.035, 0.0, w - 0.035, s * 0.31 + 0.035, 0.64, w + 0.035, 0.004)
	for s: float in [-1.0, 1.0]:
		k.bx(OAK, s * 0.80 - 0.14, 0.41, -1.6, s * 0.80 + 0.14, 0.45, 1.6, 0.006)
		for w: float in [-1.3, 1.3]:
			k.bx(DARK, s * 0.80 - 0.11, 0.0, w - 0.03, s * 0.80 + 0.11, 0.41, w + 0.03, 0.0)
		k.sol_box(s * 0.80 - 0.14, 0, -1.6, s * 0.80 + 0.14, 0.45, 1.6)
	k.sol_box(-0.42, 0, -1.7, 0.42, 0.755, 1.7)
	for i in 8:
		k.put(Small._empty(k), Transform3D(Basis.IDENTITY, Vector3((1.0 if i % 2 else -1.0) * 0.27, 0.755, -1.2 + 0.78 * (i / 2) + 0.03 * sin(i * 4.0))))
	k.put(Kitchen.platter(k, "food.bread", 0.16), Transform3D(Basis.IDENTITY, Vector3(0.02, 0.755, 0.55)))
	k.put(Parts.ewer(k, 0.32, "tin"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.03, 0.755, -0.75)))
	k.put(Small.candle(k), Transform3D(Basis.IDENTITY, Vector3(-0.02, 0.755, 0.0)))
	k.pop()
	z.omni(Vector3(c.x - 0.6, 1.15, -37.0), TALLOW, 1.0, 6.0, EVE)
	Sets.on(z, r, 0, func(_L: float) -> void:
		for y: float in [0.34, 2.30]:
			k.bx(DARK, -3.9, y, 0.0, 0.9, y + 0.09, 0.12, 0.006, "n")
		k.bx(DARK, -3.9, 0.0, 0.0, 0.9, 0.06, 0.34, 0.006, "nb")
		for i in 23:
			if i != 14:
				k.put(Arms._pike(k), Transform3D(Basis(Vector3.BACK, 0.004 * sin(i * 2.3)) * Basis(Vector3.RIGHT, -0.045) * Basis.from_scale(Vector3(0.92, 0.80, 0.92)), Vector3(-3.78 + 0.205 * i, 0.06, 0.24)))
		k.sol_box(-3.9, 0.0, 0.0, 0.9, 3.0, 0.36))
	z.prop("xanadu_common_hour_drum", Vector3(c.x + 3.2, 0, -40.3), -0.5, 1.0, PALE)
	z.prop("xanadu_common_alarm_gong", Vector3(c.x - 3.5, 0, -32.6), PI * 0.5, 1.0, PALE)
	z.thing({"id": "court.company.pikes", "p": Vector3(c.x - 1.5, 1.6, -41.7), "kind": "look", "reach": 3.0})
	z.use(Vector3(c.x + 3.2, 1.0, -40.3), "Strike the hour", func() -> bool:
		if z.host != null:
			z.host.sound("drum_low", z.to_global(Vector3(c.x + 3.2, 1.0, -40.3)), 0.0)
		return true, {"reach": 2.0})
	z.thing({"id": "court.company.drum", "p": Vector3(c.x + 3.2, 1.0, -40.3), "kind": "use", "reach": 2.6})


## a cap as they are knitted on the high plain: a cone of wool with a flap for each ear, and a string to each flap. It hangs on its peg by the tip
static func _cap(k: Cd, j: int) -> String:
	var nm := "gate_cap_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 50.0)
	var c: String = ["kn.#432420", "kn.#2a3442", "kn.#4b4233", "kn.#333a2c"][j]
	var rim: String = ["kn.#7d7157", "kn.#63302a", "kn.#2b221b", "kn.#7d7157"][j]
	var prof := [[0.092, -0.205], [0.095, -0.170], [0.093, -0.120], [0.083, -0.070], [0.062, -0.025], [0.032, 0.006], [0.0, 0.018]]
	for side: float in [1.0, -1.0]:
		var rows: Array = []
		for q: Array in prof:
			var row := PackedVector3Array()
			for i in 25:
				var a := TAU * i / 24.0
				var r := (float(q[0]) - (0.0 if side > 0.0 else 0.006)) * (1.0 + 0.05 * sin(a * 2.0 + 0.7) + 0.02 * sin(a * 7.0 + float(q[1]) * 30.0))
				row.append(Vector3(cos(a) * r * 0.72, float(q[1]), sin(a) * r * 1.12))
			rows.append(row)
		p.sheet(c, rows, true, -side)
	for s: float in [-1.0, 1.0]:      # the flaps
		var flap: Array = []
		for i in 7:
			var t := i / 6.0
			var w := 0.054 * sqrt(maxf(0.0, 1.0 - t * t * 0.96))
			flap.append(PackedVector3Array([Vector3(-w, -0.200 - 0.105 * t, s * (0.106 - 0.012 * t)), Vector3(w, -0.200 - 0.105 * t, s * (0.106 - 0.012 * t))]))
		p.sheet(c, flap, false, 1.0, true)
		p.tube(rim, PackedVector3Array([Vector3(0.0, -0.300, s * 0.094), Vector3(0.006, -0.40, s * 0.090), Vector3(-0.004, -0.50, s * 0.092)]), 0.0042, 5)
		p.ball(rim, Vector3(-0.004, -0.515, s * 0.092), 0.013, 8)
	var band := PackedVector3Array()
	for i in 25:
		var a := TAU * i / 24.0
		band.append(Vector3(cos(a) * 0.0935 * 0.73 * (1.0 + 0.05 * sin(a * 2.0 + 0.7)), -0.172, sin(a) * 0.0935 * 1.14 * (1.0 + 0.05 * sin(a * 2.0 + 0.7))))
	p.tube(rim, band, 0.0060, 6)
	return nm
