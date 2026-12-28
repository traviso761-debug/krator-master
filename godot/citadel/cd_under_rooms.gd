extends RefCounted
## THE HOUSEHOLD BELOW, where it eats and sleeps (cd_z_under.gd; the zone's own axes).
##   the servants' hall  ONE TABLE OUT OF ONE TREE: a plank thirty metres long from the foot of the tree to its crown, a hollow worn into it for each of a
##                       hundred and twenty bowls. Everybody sits in the same order as upstairs, the other way up. One place is always laid. On the wall by the
##                       door a hundred and twenty cups, no two alike
##   the men's loft      FORTY SLEEPERS SHELVED LIKE BOOKS: box-beds two storeys high on either side of a nave, a ladder to each four, a card to each one
##   the women's loft    ONE QUILT OVER FORTY BEDS, in two rows foot to foot; it is of everything that has been worn out upstairs, in the yard's one blue

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Old := preload("res://citadel/cd_old.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")

const WOOD := "wal.p"
const DARK := "wal.o"
const BUNK := "wd.#5a4636"                 # the beds' boards: dark with hands and lamp smoke; the colour is in the curtains
const AIR := {"interior": true, "box": true, "ambc": Color(0.70, 0.68, 0.64), "ambe": 0.26}
const WOOL := ["kl.awayo", "wo.#5c342b", "kl.sadu", "wo.#2f4a56", "br.pang", "wo.#6f5a34", "kl.brown", "kl.hen"]      # the beds' curtains: a blanket from home on eleven rings, or a plain one with a border sewn on
const TRADES := ["lw.#384556", "lw.#5a3c35", "lw.#7e704e", "lw.#45544b", "lw.#654a49", "lw.#415559", "lw.#46424d", "lw.#665040"]      # each trade of the house limes a pillar: the laundry, the wardrobe, the kitchens, the gardens, the chambers, the baths, the lamps, the stables
const COOL := Color(0.86, 0.92, 1.0)
const EVE := {"role": {"role": "eve", "by": 0.0}}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_hall(z)
	_men(z)
	_women(z)


# ------------------------------------------------------------------ the servants' hall
const T0 := Vector2(28.7, -12.5)      # the table's foot end, in the middle
const TL := 30.0
const TY := 0.78


## half the plank's width, u metres from its foot end (shaders/cd_plank.gdshader has the same)
static func half_at(u: float) -> float:
	return lerpf(0.84, 0.60, u / TL) + 0.022 * sin(u * 1.31) + 0.013 * sin(u * 3.17 + 2.0)


static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Old.room(z, "under.hall", {"nx": 5, "nz": 3, "limed": TRADES, "wall": {"old": 2.0, "lime": "lw.#a3957c", "e": 1.3, "reach": 8.5},
		"day": [COOL, 1.5, 26.0, 0.9],
		"more": {
			0: [Old.lamp(-13.2).merged({"x": -13.2}), Old.lamp(9.9).merged({"x": 9.9})],
			1: [Old.slot(0, 1.35, 1.2, 2.3, 0.45, 0.45).merged({"x": -6.3, "day": [COOL, 1.6, 24.0, 0.8]}), Old.slot(0, 1.05, 2.1, 2.9, 0.70, 0.45).merged({"x": 0.0, "day": [COOL, 3.6, 40.0, 1.0]}),
				Old.slot(0, 1.35, 1.2, 2.3, 0.45, 0.45).merged({"x": 6.3, "day": [COOL, 1.6, 24.0, 0.8]})],
			2: [{"x": 13.5, "w": 1.4, "h": 2.3, "head": "trap", "orders": [[0.26, -0.075, "old.d"], [0.13, 0.12, "old.d"]], "rev": "old.d", "sill": "flag.w", "deep": 0.6},
				Old.lamp(6.6).merged({"x": 6.6}), Old.lamp(-9.9).merged({"x": -9.9})],
			3: [Old.lamp(-3.6, 1.6).merged({"x": -3.6}), Old.lamp(3.6, 1.6).merged({"x": 3.6})]}})
	z.bounce(Vector3(43.5, 3.0, -12.5), Vector3(33.6, 6.8, 19.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(43.5, 2.8, -12.5), Vector3(33.0, 6.2, 19.0), AIR.merged({"off": Vector3(0, -0.6, 4.2)}))
	# the plank
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	for j in 91:
		var u := TL * j / 90.0
		top.append(v2(T0.x + u, T0.y - half_at(u)))
	for j in range(90, -1, -1):
		var u := TL * j / 90.0
		top.append(v2(T0.x + u, T0.y + half_at(u)))
	for q in top:
		bot.append(v2(lerpf(q.x, clampf(q.x, T0.x + 0.02, T0.x + TL - 0.02), 1.0), q.y + signf(q.y - T0.y) * -0.035))
	k.flat("one", top, TY, true, -T0)
	k.flat(WOOD, bot, TY - 0.125, false)
	k.rule(WOOD, _at_y(top, TY), _at_y(top, TY - 0.045), 1.0, true, 0.7)
	k.rule(WOOD, _at_y(top, TY - 0.045), _at_y(bot, TY - 0.125), 1.0, true, 0.7)
	k.sol_box(T0.x, 0.0, T0.y - 0.72, T0.x + TL, TY, T0.y + 0.72)
	for e in 2:      # (its two ends: the rings of the tree, sawn through a hand from the heart)
		var u := TL * e
		var a := half_at(u) - 0.02
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 if e == 1 else -PI * 0.5), Vector3(T0.x + u + (0.003 if e == 1 else -0.003), 0, T0.y)))
		k.quad("endg", Vector3(-a, TY - 0.12, 0), Vector3(a, TY - 0.12, 0), Vector3(a, TY - 0.004, 0), Vector3(-a, TY - 0.004, 0), Vector3(0, 0, 1))
		k.pop()
	for j in 10:      # it lies on ten pairs of the old wall's stones
		var x := T0.x + 1.6 + 2.98 * j
		for s: float in [-1.0, 1.0]:
			k.bx("old.b" if (j + int(s)) % 2 == 0 else "old.a", x - 0.23 - 0.02 * (j % 3), 0.0, T0.y + s * 0.30 - 0.17, x + 0.23, TY - 0.122, T0.y + s * 0.30 + 0.17, 0.03, "b")
	# two benches as long as it is: the same tree, a board on either side of the heart's
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array()
		for j in 46:
			var u := TL * j / 45.0
			l.append(v2(T0.x + u, T0.y + s * (half_at(u) + 0.24)))
		for j in range(45, -1, -1):
			var u := TL * j / 45.0
			l.append(v2(T0.x + u, T0.y + s * (half_at(u) + 0.60 + 0.012 * sin(u * 2.3))))
		if s < 0.0:
			l.reverse()
		k.flat("one", l, 0.455, true, v2(3.0, -T0.y - s * 1.15))
		k.rule(WOOD, _at_y(l, 0.455), _at_y(l, 0.385), 1.0, true, 0.7)
		k.sol_box(T0.x, 0.0, T0.y + s * 1.20 - 0.24, T0.x + TL, 0.455, T0.y + s * 1.20 + 0.24)
		for j in 11:
			var x := T0.x + 0.4 + 2.92 * j
			var zz := T0.y + s * (half_at(x - T0.x) + 0.42)
			k.bx("old.c" if j % 2 == 0 else "old.a", x - 0.15, 0.0, zz - 0.14, x + 0.15, 0.386, zz + 0.14, 0.02, "b")
	_laid(z, k)
	_cups(z, k)
	_week(z, k)
	_side(z, k)
	for i in 5:
		var x := 30.3 + 6.6 * i
		k.put(Old.hoop(k, 3.5), Transform3D(Basis(Vector3.UP, i * 0.7), Vector3(x, 6.36, T0.y)))
		z.omni(Vector3(x, 2.86, T0.y), Old.WARM, 1.9, 11.0, {"spec": 0.4, "fog": 0.6, "flick": 0.15, "size": 0.2}.merged(EVE))
	z.thing({"id": "under.hall.table", "p": Vector3(36.0, 0.85, T0.y), "kind": "look", "reach": 4.0})
	z.thing({"id": "under.hall.pillars", "p": Vector3(40.2, 1.9, -9.3), "kind": "look", "reach": 3.4})
	z.thing({"id": "under.hall.foot", "p": Vector3(T0.x, 0.75, T0.y), "kind": "look"})
	for i in 6:
		z.thing({"id": "under.hall.seat.%d" % (i + 1), "p": Vector3(33.0 + 4.6 * i, 0.5, T0.y + (1.15 if i % 2 == 0 else -1.15)), "kind": "sit", "reach": 1.6})


static func _at_y(l: PackedVector2Array, y: float) -> PackedVector3Array:
	var o := PackedVector3Array()
	for q in l:
		o.append(Vector3(q.x, y, q.y))
	return o


## a turned bowl, a spoon, a cloth folded in four: at every place at noon and at seven, and at one of them always
static func bowl(k: Cd) -> String:
	var nm := "underbowl"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 34.0)
	p.lathe("wal.p", PackedVector2Array([v2(0.0, 0.0), v2(0.036, 0.0), v2(0.038, 0.010), v2(0.066, 0.032), v2(0.082, 0.062), v2(0.084, 0.070), v2(0.078, 0.070), v2(0.060, 0.036), v2(0.0, 0.016)]), 20)
	return nm


static func _laid(z: Node3D, k: Cd) -> void:
	var u := TL - 0.75      # at the head, which is the end by the window: the last to come sits there
	var at := Vector3(T0.x + u + 0.42, TY, T0.y)
	k.put(bowl(k), Transform3D(Basis.IDENTITY, at + Vector3(-0.04, 0.001, 0.0)))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), at + Vector3(-0.02, 0.0, -0.17)))
	k.tube("silv", PackedVector3Array([Vector3(0, 0.006, -0.075), Vector3(0, 0.007, 0.03), Vector3(0, 0.010, 0.055)]), 0.0035, 6, true)
	k.ball("silv", Vector3(0, 0.010, 0.078), 0.021, 10, 0.42)
	k.pop()
	k.bx("linen", at.x - 0.13, TY + 0.001, at.z + 0.14, at.x + 0.05, TY + 0.018, at.z + 0.30, 0.006)
	k.lathe_at("gz.#8b8672", v2(at.x - 0.22, at.z - 0.10), PackedVector2Array([v2(0.0, TY + 0.001), v2(0.026, TY + 0.001), v2(0.034, TY + 0.03), v2(0.036, TY + 0.082), v2(0.032, TY + 0.082), v2(0.028, TY + 0.03), v2(0.0, TY + 0.012)]), 16)
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, at + Vector3(-0.34, 0.002, 0.22)))
	z.omni(at + Vector3(-0.34, 0.20, 0.22), Old.WARM, 0.35, 3.2, {"nogi": true, "spec": 0.4, "fog": 0.2, "flick": 0.4, "size": 0.02})
	for x: float in [T0.x + TL + 0.42, T0.x - 0.40]:      # a stool to it, and one at the foot, by the door; and that has a cushion, the only one down here
		k.push(Transform3D(Basis(Vector3.UP, 0.08 * signf(x - 40.0)), Vector3(x, 0, T0.y)))
		k.prism(WOOD, Cd.ring(8, 0.21, Vector2.ZERO, PI / 8), 0.40, 0.445, {})
		for j in 4:
			var a := TAU * (j + 0.5) / 4.0
			k.tube(WOOD, PackedVector3Array([Vector3(cos(a) * 0.19, 0.0, sin(a) * 0.19), Vector3(cos(a) * 0.13, 0.41, sin(a) * 0.13)]), 0.018, 8)
		if x < 40.0:
			k.put(Parts.cushion(k, "ab.blue", 0.36, 0.36, 0.07, "wo.#2a3147"), Transform3D(Basis.IDENTITY, Vector3(0, 0.445, 0)))
		k.sol_box(-0.2, 0, -0.2, 0.2, 0.45, 0.2)
		k.pop()
	z.thing({"id": "under.hall.place", "p": at + Vector3(0, 0.06, 0), "kind": "look"})
	z.thing({"id": "under.hall.stool", "p": Vector3(T0.x - 0.40, 0.5, T0.y), "kind": "sit"})
	# and the hundred and twenty: laid from half past eleven, and again from six
	var c := Cd.new()
	for j in 60:
		for s: float in [-1.0, 1.0]:
			var uu := 0.25 + 0.5 * j
			c.put(bowl(c), Transform3D(Basis(Vector3.UP, j * 1.9), Vector3(T0.x + uu, TY + 0.001, T0.y + s * (half_at(uu) - 0.27))))
	var laid: Node3D = z.mover("Laid", c, Transform3D.IDENTITY)
	laid.remove_meta("moves")
	z.tick(func(_dt: float) -> void:
		var h: float = z.host.sim_hour if z.host != null else 14.5
		laid.visible = h > 11.5 and h < 13.6 or h > 18.0 and h < 20.4)


## A HUNDRED AND TWENTY CUPS on their pegs: whoever begins here brings a cup, and it hangs until they leave
static func _cup(k: Cd, j: int, key: String) -> String:
	var nm := "undercup_%d_%s" % [j, key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	var h: float = [0.080, 0.095, 0.070, 0.105, 0.090, 0.075, 0.066, 0.088, 0.100, 0.072, 0.092, 0.098][j]
	var a: float = [0.040, 0.034, 0.044, 0.036, 0.037, 0.042, 0.047, 0.035, 0.038, 0.045, 0.040, 0.033][j]
	var belly: float = [1.0, 0.86, 1.10, 1.14, 1.0, 1.18, 0.80, 1.05, 0.92, 1.12, 1.02, 0.90][j]
	p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(a * 0.72, 0.0), v2(a * 0.80, 0.004), v2(a * belly, h * 0.42), v2(a, h - 0.003), v2(a - 0.003, h), v2(a - 0.006, h - 0.004), v2(a * belly - 0.006, h * 0.42), v2(0.0, 0.010)]), 14)
	p.tube(key, Cd.bend(PackedVector3Array([Vector3(a * 0.98, h * 0.82, 0), Vector3(a + 0.032, h * 0.80, 0), Vector3(a + 0.030, h * 0.28, 0), Vector3(a * 0.94, h * 0.22, 0)]), 0.014, 3), 0.0052, 6)
	return nm


static func _cups(z: Node3D, k: Cd) -> void:
	k.push(Cd.wall_frame(v2(27.0, -22.0), v2(27.0, -3.0), v2(43, -12.5), 0.0))      # (the west wall: its frame runs north)
	var c := 19.0 - 9.5      # the table's axis
	k.bx(WOOD, c - 2.12, 0.92, 0.05, c + 2.12, 3.02, 0.115, 0.01, "n")
	var rng := RandomNumberGenerator.new()
	rng.seed = 120
	const WARE := ["gz.#6d6a5a", "gz.#1f5f6a", "terrw", "gz.#b98a34", "tin", "gz.#3b2c20", "gz.#8a3626", "wal.p", "gz.#d8ccb0", "gz.#23406e", "gz.#5c7a4a", "horn", "gz.#2f8a86", "copp", "gz.#1d2126", "gz.#a35a6a", "gz.#c96f2c", "gz.#4d3a6a", "gz.#8d9a8c", "gz.#77604a"]
	var hang := Basis(Vector3(0, 0.98, 0.20), Vector3(0, -0.20, 0.98), Vector3(1, 0, 0))
	for i in 10:
		for j in 12:
			var x := c - 1.87 + 0.34 * j
			var y := 2.86 - 0.205 * i
			k.tube(DARK, PackedVector3Array([Vector3(x, y, 0.10), Vector3(x, y + 0.012, 0.165)]), 0.0065, 6, true)
			if i == 3 and j == 7:
				continue
			var q := (j + i * 5) % 12      # twelve makes, and none of them twice in one ware: a hundred and twenty people, a hundred and twenty cups
			var a: float = [0.040, 0.034, 0.044, 0.036, 0.037, 0.042, 0.047, 0.035, 0.038, 0.045, 0.040, 0.033][q]
			k.put(_cup(k, q, WARE[(q * 3 + i * 2) % WARE.size()]), Transform3D(Basis(Vector3(0, 0, 1), rng.randf_range(-0.10, 0.10)) * hang, Vector3(x, y - a - 0.030, 0.118)))
	k.pop()
	z.thing({"id": "under.hall.cups", "p": Vector3(27.2, 1.9, -12.5), "kind": "look", "reach": 5.0})
	z.thing({"id": "under.hall.peg", "p": Vector3(27.2, 2.24, -12.9), "kind": "look"})


## THE WEEK: a board with seven columns and a peg for every soul in the house. Wood is at work, bone is asleep, blue is out, and there are always four blue
static func _week(z: Node3D, k: Cd) -> void:
	k.push(Cd.wall_frame(v2(27.0, -22.0), v2(60.0, -22.0), v2(43, -12.5), 0.0))
	var x0 := 21.6
	k.bx(WOOD, x0, 0.86, 0.05, x0 + 5.2, 2.46, 0.10, 0.012, "n")
	k.mould(DARK, PackedVector2Array([v2(x0, 0.86), v2(x0, 2.46), v2(x0 + 5.2, 2.46), v2(x0 + 5.2, 0.86)]), Cd.prof_flat(-0.03, 0.05, 0.128, 0.008), true)
	var peg := func(key: String) -> String:
		var nm := "weekpeg_" + key.replace(".", "").replace("#", "")
		if not k.has_part(nm):
			var p := k.piece(nm, 16.0)
			p.lathe_z(key, Vector3.ZERO, 0.0105, 0.034, 9)
		return nm
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for d in 7:
		var x := x0 + 0.16 + 0.70 * d
		if d > 0:
			k.bx("brass", x - 0.045, 0.94, 0.10, x - 0.039, 2.38, 0.103, 0.0, "n")
		for i in 12:
			for j in 10:
				var key := "pt.#b5a98e" if i * 10 + j > 70 + d * 3 and rng.randf() < 0.6 else WOOD
				if (i * 10 + j + d * 17) % 30 == 4:
					key = "wo.#24345c"
				k.put(peg.call(key), Transform3D(Basis.IDENTITY, Vector3(x + 0.028 + 0.062 * j, 2.30 - 0.118 * i, 0.10)))
	for j in 7:      # (which day: a brass hand hangs over it)
		if j == 0:
			k.lathe_z("brass", Vector3(x0 + 0.47, 2.415, 0.10), 0.018, 0.012, 14)
	k.pop()
	z.thing({"id": "under.hall.week", "p": Vector3(51.2, 1.7, -21.8), "kind": "read", "reach": 3.0})


## along the south wall: a stone sideboard with two urns of tea, the bowls in stacks, bread
static func _side(z: Node3D, k: Cd) -> void:
	var x0 := 46.6
	var x1 := 58.4
	k.sb("old.d", x0, 0.0, -3.72, x1, 0.16, -3.05, 0.02)
	for j in 5:
		var x := lerpf(x0 + 0.2, x1 - 0.2, j / 4.0)
		k.bx("old.b", x - 0.18, 0.15, -3.66, x + 0.18, 0.80, -3.05, 0.03)
	k.bx("old.p", x0 - 0.06, 0.80, -3.80, x1 + 0.06, 0.90, -3.02, 0.02)
	k.sol_box(x0, 0.0, -3.8, x1, 0.9, -3.05)
	for j in 2:
		var at := Vector3(48.2 + 2.0 * j, 0.90, -3.42)
		k.push(Transform3D(Basis.IDENTITY, at))
		k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.19, 0.0), v2(0.20, 0.012), v2(0.13, 0.03), v2(0.12, 0.10)]), 20)
		k.lathe("tin", PackedVector2Array([v2(0.12, 0.09), v2(0.20, 0.14), v2(0.255, 0.26), v2(0.265, 0.42), v2(0.235, 0.56), v2(0.175, 0.63), v2(0.170, 0.66), v2(0.20, 0.67), v2(0.19, 0.69), v2(0.10, 0.74), v2(0.05, 0.76), v2(0.05, 0.88), v2(0.07, 0.90), v2(0.0, 0.90)]), 28)
		k.tube("brass", Cd.bend(PackedVector3Array([Vector3(0, 0.24, -0.24), Vector3(0, 0.24, -0.36), Vector3(0, 0.18, -0.37)]), 0.03, 4), 0.013, 8)
		k.tube("brass", PackedVector3Array([Vector3(-0.03, 0.275, -0.31), Vector3(0.03, 0.275, -0.31)]), 0.007, 6, true)
		k.pop()
	for j in 12:      # (ten to a stack)
		for i in 10:
			k.put(bowl(k), Transform3D(Basis(Vector3.UP, i * 2.1 + j), Vector3(52.6 + 0.24 * (j % 6), 0.901 + 0.024 * i, -3.55 + 0.24 * int(j / 6))))
	for j in 5:
		k.put(Shed.basket(k, "food.bread" if j < 3 else "linen", 0.23), Transform3D(Basis(Vector3.UP, j), Vector3(55.0 + 0.62 * j, 0.90, -3.42)))
	z.thing({"id": "under.hall.urns", "p": Vector3(49.2, 1.3, -3.5), "kind": "use"})
	z.thing({"id": "under.hall.bread", "p": Vector3(55.6, 1.0, -3.5), "kind": "take"})


# ------------------------------------------------------------------ the men's loft
const NAVE := Vector2(5.933, 13.467)      # the lines of its columns
const FRONT := 0.46                       # the beds' fronts stand so far inside them


static func _men(z: Node3D) -> void:
	var k: Cd = z.k
	Old.room(z, "under.men", {"nx": 5, "nz": 3, "floor": "scrub", "vault": {"hole": Rect2(29.23, 4.0, 1.54, 5.5)}, "wall": {"old": 2.0, "lime": "lw.#566f78", "e": 1.3, "reach": 8.5}, "day": [COOL, 2.4, 22.0, 0.7],
		"more": {
			0: [Old.lamp(-6.6).merged({"x": -6.6}), Old.lamp(13.2).merged({"x": 13.2}),
				{"x": -13.5, "w": 1.44, "h": 2.6, "head": "flat", "orders": [], "rev": "pt.wh", "deep": 0.02, "sill": "", "door": true}],      # (the foot of the valets' stair, that comes down over the first beds)
			1: [Old.slot(0, 1.4, 1.2, 2.2, 0.45, 0.45).merged({"x": -7.5}), Old.slot(0, 1.2, 1.9, 2.9, 0.65, 0.45).merged({"x": 0.0, "day": [COOL, 5.6, 42.0, 1.0]}), Old.slot(0, 1.4, 1.2, 2.2, 0.45, 0.45).merged({"x": 7.5})],
			2: [Old.lamp(-9.9).merged({"x": -9.9}), Old.lamp(3.3).merged({"x": 3.3})]}})
	_stair_box(k)
	z.bounce(Vector3(43.5, 3.0, 9.7), Vector3(33.6, 6.8, 23.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(43.5, 2.8, 9.7), Vector3(33.0, 6.2, 22.6), AIR.merged({"off": Vector3(0, -0.6, 0)}))
	var n := 0
	for s: float in [-1.0, 1.0]:
		var zz := NAVE.x + FRONT if s < 0.0 else NAVE.y - FRONT
		for i in 5:
			var x := 30.3 + 6.6 * i
			var fr := Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3(x, 0, zz))      # (+z looks into the nave)
			var gate := i == 2
			k.push(fr)
			var nm := _bedbay(k, 1.24 if gate else 0.60)
			k.put(nm, Transform3D.IDENTITY)
			if gate:
				k.sol_box(-2.65, 0, -1.22, -0.62, 2.96, 0.0)
				k.sol_box(0.62, 0, -1.22, 2.65, 2.96, 0.0)
				k.sol_box(-0.62, 2.2, -1.22, 0.62, 2.96, 0.0)
			else:
				k.sol_box(-2.65, 0, -1.22, 2.65, 2.96, 0.0)
			var g := 0.62 if gate else 0.30
			var w := 2.65 - 0.10 - g - 0.08
			for q: float in [-1.0, 1.0]:
				var c := q * (g + 0.08 + w * 0.5)
				for y: float in [0.46, 1.74]:
					var shut := (n * 7 + 3) % 40 < 9      # (nine of them were up all night)
					z.bed(Vector3(c, y + 0.205, -0.60), Vector3(-q, 0, 0), {"shut": shut})
					k.put(_curtain(k, w, shut, (n * 5 + int(n / 8)) % 8), Transform3D(Basis(Vector3.UP, 0.0), Vector3(c, y + 0.955, -0.075)) * Transform3D(Basis.IDENTITY.scaled(Vector3(1.0 if n % 2 == 0 else -1.0, 1, 1)) if shut else Basis.IDENTITY, Vector3.ZERO))
					# whoever sleeps here has left their shoes: below the upper one's ladder, before the lower one's drawer
					var sx := c + (0.62 * q if y < 1.0 else -0.62 * q)
					if n != 22 and n != 23:
						k.put(Homes._shoes(k, n * 3 % 4), Transform3D(Basis(Vector3.UP, 0.03 * sin(n * 2.7)), Vector3(sx, 0.0, 0.24)))
					n += 1
			k.pop()
			# seen from the aisle behind: a chest to each sleeper, and four pegs with four coats
			for j in 4:
				var cx := x - 2.05 + 1.37 * j
				if gate and absf(cx - x) < 1.0:
					cx = x + signf(cx - x) * 1.35
				var cz := zz + s * 1.52
				if s < 0.0 and i == 1 and j == 1:      # (that one opens: cd_wares_text.gd HOLDS)
					continue
				k.put(_trunk(k, (i + j) % 3), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(cx, 0, cz)))
				k.sol_box(cx - 0.42, 0, cz - 0.24, cx + 0.42, 0.42, cz + 0.24)
	_nave_things(z, k)
	z.thing({"id": "under.men.beds", "p": Vector3(36.9, 1.9, NAVE.x + FRONT), "kind": "look", "reach": 7.0})
	z.thing({"id": "under.men.shoes", "p": Vector3(43.5, 0.1, NAVE.y - FRONT - 0.24), "kind": "look", "reach": 3.0})
	z.thing({"id": "under.men.asleep", "p": Vector3(28.84, 2.2, NAVE.y - FRONT), "kind": "look"})
	for i in 4:
		z.thing({"id": "under.men.bed.%d" % (i + 1), "p": Vector3(29.0 + 6.6 * i, 0.7, NAVE.x + FRONT), "kind": "sit", "reach": 1.8})


## the valets' stair, boxed in: it comes down from the Court of Cups through the vault, over the first beds, and out by the loft's north wall (cd_z_cups.gd `_valets` draws the inside of it)
static func _stair_box(k: Cd) -> void:
	const X0 := 29.16
	const X1 := 30.84
	const NORTH := -1.6
	const SOUTH := 9.9
	var step := func(w: float) -> float: return 7.0 - (10.0 - w) * 7.0 / 12.0
	var foot := 10.0 - (7.0 - 0.45) * 12.0 / 7.0      # where its underside comes up out of the floor
	var high := 10.0 - (7.0 - 6.9 + 2.65) * 12.0 / 7.0      # ... and its lid goes in under the floor above
	for s: float in [-1.0, 1.0]:
		var x := X0 if s < 0.0 else X1
		k.face("lime.c", PackedVector3Array([Vector3(x, 0.0, NORTH), Vector3(x, 0.0, foot), Vector3(x, step.call(SOUTH) - 0.45, SOUTH), Vector3(x, 6.9, SOUTH), Vector3(x, 6.9, high), Vector3(x, step.call(NORTH) + 2.65, NORTH)]), Vector3(s, 0, 0))
		k.tube("beam.k", PackedVector3Array([Vector3(x, 0.02, foot), Vector3(x, step.call(SOUTH) - 0.45, SOUTH)]), 0.07, 4)      # (the strings it is built on)
	k.quad("lime.c", Vector3(X0, 0.0, foot), Vector3(X1, 0.0, foot), Vector3(X1, step.call(SOUTH) - 0.45, SOUTH), Vector3(X0, step.call(SOUTH) - 0.45, SOUTH), Vector3(0, -1, 0.58).normalized())
	k.quad("lime.c", Vector3(X0, step.call(NORTH) + 2.65, NORTH), Vector3(X1, step.call(NORTH) + 2.65, NORTH), Vector3(X1, 6.9, high), Vector3(X0, 6.9, high), Vector3(0, 1, -0.58).normalized())


## two beds long and two high round a gap with a ladder in it (or a way through); +z is the front, its foot in the middle at the origin
static func _bedbay(k: Cd, gap: float) -> String:
	var nm := "bedbay_%d" % int(gap * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var g := gap * 0.5
	var B := 2.65
	var D := 1.22
	var H := 2.96
	var w := B - 0.10 - g - 0.08
	var beds: Array = []
	for q: float in [-1.0, 1.0]:
		for y: float in [0.46, 1.74]:
			beds.append([q * (g + 0.08 + w * 0.5), y, q])
	var way := gap > 1.0
	var holes: Array = [Cd.rect2(-g, -1.0 if way else 0.12, g, 2.20 if way else 2.72)]
	for b: Array in beds:
		holes.append(Cd.rect2(float(b[0]) - w * 0.5, b[1], float(b[0]) + w * 0.5, float(b[1]) + 0.96))
	p.skin(BUNK, -B, B, 0.0, H, holes, 0.0)
	for b: Array in beds:
		var x0: float = float(b[0]) - w * 0.5
		var x1: float = float(b[0]) + w * 0.5
		var y0: float = b[1]
		var y1 := y0 + 0.96
		p.mould(DARK, PackedVector2Array([v2(x0, y0), v2(x0, y1), v2(x1, y1), v2(x1, y0)]), Cd.prof_flat(-0.004, 0.052, 0.022, 0.007), true)
		# the inside of it: boards, a shelf at the head, a bed that has been made
		p.quad(BUNK, Vector3(x0, y0, -D + 0.03), Vector3(x1, y0, -D + 0.03), Vector3(x1, y1, -D + 0.03), Vector3(x0, y1, -D + 0.03), Vector3(0, 0, 1))
		p.quad(BUNK, Vector3(x0, y0, 0), Vector3(x0, y0, -D + 0.03), Vector3(x0, y1, -D + 0.03), Vector3(x0, y1, 0), Vector3(1, 0, 0))
		p.quad(BUNK, Vector3(x1, y0, 0), Vector3(x1, y0, -D + 0.03), Vector3(x1, y1, -D + 0.03), Vector3(x1, y1, 0), Vector3(-1, 0, 0))
		p.quad(BUNK, Vector3(x0, y1, 0), Vector3(x1, y1, 0), Vector3(x1, y1, -D + 0.03), Vector3(x0, y1, -D + 0.03), Vector3.DOWN)
		p.bx("linen", x0 + 0.01, y0 + 0.01, -D + 0.05, x1 - 0.01, y0 + 0.17, -0.10, 0.045, "b")
		var head: float = b[2]      # (heads outward)
		var hx := x1 if head > 0.0 else x0
		var b0 := minf(hx - head * 0.52, hx - head * (w - 0.02))
		var b1 := maxf(hx - head * 0.52, hx - head * (w - 0.02))
		p.bx("wo.#8a8069", b0 + 0.006, y0 + 0.10, -D + 0.045, b1 - 0.006, y0 + 0.205, -0.085, 0.05, "b")
		p.bx("linen", minf(hx - head * 0.52, hx - head * 0.66), y0 + 0.12, -D + 0.043, maxf(hx - head * 0.52, hx - head * 0.66), y0 + 0.211, -0.083, 0.03, "b")
		p.put_flat(Parts.pillow(k, "linen", 0.62, 0.38, 0.11), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(hx - head * 0.26, y0 + 0.165, -D * 0.5 - 0.02)), k)
		p.bx(DARK, minf(hx, hx - head * 0.20), y1 - 0.30, -D + 0.05, maxf(hx, hx - head * 0.20), y1 - 0.275, -0.20, 0.004)
		p.lathe_at("terrw", v2(hx - head * 0.10, -0.42), PackedVector2Array([v2(0.0, y1 - 0.275), v2(0.030, y1 - 0.275), v2(0.040, y1 - 0.22), v2(0.030, y1 - 0.18), v2(0.022, y1 - 0.18), v2(0.0, y1 - 0.20)]), 10)
		p.bx("hide", minf(hx - head * 0.03, hx - head * 0.17), y1 - 0.274, -0.80, maxf(hx - head * 0.03, hx - head * 0.17), y1 - 0.24, -0.58, 0.004)
		# its card
		var cx: float = b[0]
		p.bx("brass", cx - 0.062, y0 - 0.082, -0.002, cx + 0.062, y0 - 0.030, 0.006, 0.002, "n")
		p.bx("paper", cx - 0.052, y0 - 0.074, 0.004, cx + 0.052, y0 - 0.038, 0.0075, 0.0, "n")
		for j in 2:
			p.bx("pt.#1f1914", cx - 0.042, y0 - 0.050 - 0.011 * j, 0.007, cx + (0.036 if j == 0 else 0.012), y0 - 0.0475 - 0.011 * j, 0.0082, 0.0, "n")
		# the rail its curtain runs on
		p.tube("iron", PackedVector3Array([Vector3(x0, y1 - 0.02, -0.075), Vector3(x1, y1 - 0.02, -0.075)]), 0.006, 6)
		if y0 < 1.0:      # two drawers under the lower one
			for q: float in [-0.25, 0.25]:
				p.bx(BUNK, cx + (q - 0.235) * w, 0.13, -0.002, cx + (q + 0.235) * w, 0.355, 0.014, 0.006, "n")
				p.lathe_z("iron", Vector3(cx + q * w, 0.245, 0.013), 0.012, 0.022, 10)
	p.bx(DARK, -B, 0.0, -0.01, B if not way else -g, 0.10, 0.026, 0.008, "n")
	if way:
		p.bx(DARK, g, 0.0, -0.01, B, 0.10, 0.026, 0.008, "n")
	p.bx(DARK, -B - 0.02, H - 0.17, -0.02, B + 0.02, H - 0.05, 0.045, 0.012)
	p.bx(DARK, -B - 0.05, H - 0.05, -D - 0.03, B + 0.05, H, 0.085, 0.010)
	for x: float in [-B, B]:
		p.quad(BUNK, Vector3(x, 0, 0), Vector3(x, 0, -D), Vector3(x, H - 0.05, -D), Vector3(x, H - 0.05, 0), Vector3(signf(x), 0, 0))
	if way:      # one goes through between them
		for s: float in [-1.0, 1.0]:
			p.quad(BUNK, Vector3(s * g, 0, 0), Vector3(s * g, 0, -D), Vector3(s * g, 2.20, -D), Vector3(s * g, 2.20, 0), Vector3(-s, 0, 0))
			for j in 6:      # (the upper ones' rungs are let into the posts)
				p.tube("iron", Cd.bend(PackedVector3Array([Vector3(s * (g - 0.005), 0.36 + 0.30 * j, -0.24), Vector3(s * (g - 0.10), 0.36 + 0.30 * j, -0.24), Vector3(s * (g - 0.10), 0.36 + 0.30 * j, -0.50), Vector3(s * (g - 0.005), 0.36 + 0.30 * j, -0.50)]), 0.03, 3), 0.011, 7)
		p.quad(BUNK, Vector3(-g, 2.20, 0), Vector3(g, 2.20, 0), Vector3(g, 2.20, -D), Vector3(-g, 2.20, -D), Vector3.DOWN)
	else:
		for s: float in [-1.0, 1.0]:
			p.quad(BUNK, Vector3(s * g, 0.12, 0), Vector3(s * g, 0.12, -0.34), Vector3(s * g, 2.72, -0.34), Vector3(s * g, 2.72, 0), Vector3(-s, 0, 0))
			p.bx(DARK, s * (g - 0.055) - 0.024, 0.12, -0.105, s * (g - 0.055) + 0.024, 2.72, -0.055, 0.006, "tb")
		p.quad(DARK, Vector3(-g, 0.12, -0.34), Vector3(g, 0.12, -0.34), Vector3(g, 2.72, -0.34), Vector3(-g, 2.72, -0.34), Vector3(0, 0, 1))
		p.quad(BUNK, Vector3(-g, 0.12, 0), Vector3(g, 0.12, 0), Vector3(g, 0.12, -0.34), Vector3(-g, 0.12, -0.34), Vector3.UP)
		p.quad(BUNK, Vector3(-g, 2.72, 0), Vector3(g, 2.72, 0), Vector3(g, 2.72, -0.34), Vector3(-g, 2.72, -0.34), Vector3.DOWN)
		for j in 8:
			p.tube(BUNK, PackedVector3Array([Vector3(-g + 0.06, 0.40 + 0.29 * j, -0.08), Vector3(g - 0.06, 0.40 + 0.29 * j, -0.08)]), 0.017, 8)
	# its back: boards, and pegs
	for q: Array in ([[-B, B, 0.0]] if not way else [[-B, -g, 0.0], [g, B, 0.0], [-g, g, 2.20]]):
		p.quad(BUNK, Vector3(q[0], q[2], -D), Vector3(q[1], q[2], -D), Vector3(q[1], H - 0.05, -D), Vector3(q[0], H - 0.05, -D), Vector3(0, 0, -1))
	for q: Array in ([[-B + 0.1, B - 0.1]] if not way else [[-B + 0.1, -g - 0.1], [g + 0.1, B - 0.1]]):
		p.bx(DARK, q[0], 1.70, -D - 0.022, q[1], 1.80, -D + 0.005, 0.004, "s")
	for j in 8:
		var x := -B + 0.42 + (2.0 * B - 0.84) * j / 7.0
		if way and absf(x) < g + 0.14:
			continue
		p.tube(DARK, PackedVector3Array([Vector3(x, 1.75, -D - 0.02), Vector3(x, 1.775, -D - 0.12)]), 0.010, 7, true)
		if j % 2 == 0:
			_coat(p, Vector3(x, 1.765, -D - 0.085), j)
	return nm


## a coat on a peg against a wall that looks to -z: wide at the shoulder, its folds falling from the nail
static func _coat(p: Cd, at: Vector3, j: int) -> void:
	var rows: Array = []
	var L := 1.02 + 0.05 * (j % 3)
	for i in 9:
		var t := i / 8.0
		var w := lerpf(0.05, 0.235, smoothstep(0.0, 0.22, t)) * (1.0 - 0.10 * t)
		var row := PackedVector3Array()
		for u in 17:
			var a := PI * u / 16.0
			var f := sin(u * PI * 0.5 + j) * 0.020 * smoothstep(0.12, 0.7, t)
			row.append(at + Vector3(cos(a) * w, 0.03 - L * t, -sin(a) * (0.035 + 0.055 * smoothstep(0.0, 0.3, t)) + f + 0.045))
		rows.append(row)
	p.sheet(["wo.#3d3a33", "wo.#4a4234", "wo.#2f3338"][j % 3], rows, false, 1.0, true)


static func _curtain(k: Cd, w: float, shut: bool, hue := 0) -> String:
	var nm := "bedcur_%d_%d_%d" % [int(w * 100), int(shut), hue]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var x0 := -w * 0.5 + 0.02
	var W := w - 0.04 if shut else 0.29 + 0.03 * (hue % 3)
	var folds := 5.5 if shut else 3.5
	var deep := 0.019 if shut else 0.042
	var L := 0.905 + 0.012 * sin(hue * 2.0)
	var f := func(u: float, v: float) -> Vector3:
		var g := u + 0.050 * sin(u * 9.0 + hue * 1.7) + 0.022 * sin(u * 23.0 + hue)      # (no fold as wide as the next)
		var full := 0.40 + 0.60 * smoothstep(0.0, 0.45, v)
		var sag := (0.017 if shut else 0.006) * (0.5 - 0.5 * cos(u * 10.0 * TAU)) * (1.0 - smoothstep(0.0, 0.25, v))      # from ring to ring
		var lean := 0.0 if shut else 0.055 * sin(PI * v) * u      # (pushed aside, it bellies)
		return Vector3(x0 + W * u + lean + 0.010 * sin(g * folds * TAU * 2.0 + 0.6) * full, -0.014 - sag - (L + 0.010 * sin(u * 8.0 + hue * 2.0)) * v, deep * full * (sin(g * folds * TAU) + 0.30 * sin(g * folds * TAU * 0.5 + hue)))
	Parts.cloth(p, WOOL[hue], w * 1.25, L, 44, 9, f, true, true)
	if WOOL[hue].begins_with("wo."):      # a border from another blanket, along the hem
		Parts.cloth(p, "br.pang", w * 1.25, 0.11, 44, 1, func(u: float, v: float) -> Vector3: return (f.call(u, lerpf(0.86, 0.985, v)) as Vector3) + Vector3(0, 0, 0.0035), true, true)
	for i in 11:
		var ring := PackedVector3Array()
		for q in 11:
			ring.append(Vector3(x0 + W * i / 10.0, -0.009 + 0.016 * cos(TAU * q / 10.0), 0.016 * sin(TAU * q / 10.0)))
		p.tube("wd.#7a5c3a", ring, 0.0028, 5)
	return nm


static func _trunk(k: Cd, j: int) -> String:
	var nm := "undertrunk_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var h: float = [0.40, 0.36, 0.44][j]
	var key: String = [WOOD, DARK, "beam"][j]
	p.bx(key, -0.42, 0.03, -0.22, 0.42, h - 0.07, 0.22, 0.008)
	p.bx(key, -0.435, h - 0.07, -0.235, 0.435, h, 0.235, 0.014)
	for x: float in [-0.30, 0.30]:
		p.bx("iron", x - 0.018, 0.028, -0.225, x + 0.018, h + 0.004, 0.241, 0.0)
	p.bx("iron", -0.035, h - 0.15, 0.218, 0.035, h - 0.04, 0.244, 0.004, "n")
	return nm


static func _nave_things(z: Node3D, k: Cd) -> void:
	for i in 5:      # what lights them to bed
		var x := 30.3 + 6.6 * i
		k.put(Old.hoop(k, 2.7, 0.34), Transform3D(Basis(Vector3.UP, i * 0.9), Vector3(x, 6.42, 9.7)))
		z.omni(Vector3(x, 3.5, 9.7), Old.WARM, 1.6, 10.0, {"spec": 0.35, "fog": 0.5, "flick": 0.15, "size": 0.2}.merged(EVE))
	# a runner down the nave, worn through in the middle
	k.bx("rp.#322e28", 29.4, 0.0, 8.98, 57.6, 0.014, 10.42, 0.004, "b")
	for s: float in [-1.0, 1.0]:
		k.quad("rp.#1f1c18", Vector3(29.4, 0.0147, 9.7 + s * 0.62 - 0.035), Vector3(57.6, 0.0147, 9.7 + s * 0.62 - 0.035), Vector3(57.6, 0.0147, 9.7 + s * 0.62 + 0.035), Vector3(29.4, 0.0147, 9.7 + s * 0.62 + 0.035), Vector3.UP)
	# north aisle: a trough to wash at, water from a pipe with eight holes, forty towels
	_trough(z, k, v2(46.6, -1.6), 11.8, 0.0)
	# south aisle: a stove, a long bench on either side of it, a board with a game on it that nobody has cleared away
	var at := Vector3(49.0, 0.0, 19.0)
	k.push(Transform3D(Basis.IDENTITY, at))
	k.prism("old.d", Cd.rect2(-0.80, -0.65, 0.80, 0.65), 0.0, 0.10, {"ch": 0.02})
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.10), v2(0.40, 0.10), v2(0.42, 0.13), v2(0.36, 0.18), v2(0.36, 0.95), v2(0.42, 1.00), v2(0.42, 1.05), v2(0.30, 1.12), v2(0.12, 1.16), v2(0.0, 1.16)]), 26)
	k.tube("iron", Cd.bend(PackedVector3Array([Vector3(0, 1.12, 0), Vector3(0, 3.0, 0), Vector3(0, 3.0, 2.1)]), 0.25, 6), 0.075, 12)
	k.bx("g.ember", -0.13, 0.34, -0.372, 0.13, 0.42, -0.345, 0.0, "s")
	for j in 4:
		k.bx("iron", -0.13 + 0.075 * j, 0.32, -0.385, -0.115 + 0.075 * j, 0.44, -0.350, 0.0)
	k.sol_box(-0.8, 0, -0.65, 0.8, 1.2, 0.65)
	k.pop()
	z.omni(at + Vector3(0, 0.45, -0.75), Color(1.0, 0.45, 0.18), 0.5, 3.6, {"nogi": true, "flick": 0.6, "spec": 0.2, "fog": 0.2})
	for q: Array in [[Vector3(46.6, 0, 18.6), PI * 0.5], [Vector3(51.4, 0, 18.6), PI * 0.5], [Vector3(36.4, 0, 18.4), 0.0], [Vector3(36.4, 0, 17.0), 0.0]]:
		k.put(_form(k), Transform3D(Basis(Vector3.UP, q[1]), q[0]))
		k.push(Transform3D(Basis(Vector3.UP, q[1]), q[0]))
		k.sol_box(-1.1, 0, -0.17, 1.1, 0.44, 0.17)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(36.4, 0, 17.7)))
	k.bx(WOOD, -1.2, 0.70, -0.38, 1.2, 0.75, 0.38, 0.01)
	for x: float in [-0.95, 0.95]:
		for s: float in [-0.28, 0.28]:
			k.bx(WOOD, x - 0.03, 0.0, s - 0.03, x + 0.03, 0.70, s + 0.03, 0.006)
	k.sol_box(-1.2, 0, -0.38, 1.2, 0.75, 0.38)
	for i in 6:      # (the board is scratched into the table; the men are beans and buttons)
		for j in 6:
			k.bx("pt.#2a2018", -0.42 + 0.14 * i, 0.7505, -0.31 + 0.11 * j - 0.002, -0.32 + 0.14 * i, 0.7515, -0.31 + 0.11 * j + 0.002, 0.0, "b")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for j in 13:
		k.ball("pt.#b5a98e" if j % 2 == 0 else "blk", Vector3(-0.37 + 0.14 * (rng.randi() % 6), 0.757, -0.255 + 0.11 * (rng.randi() % 5)), 0.0115, 8, 0.6)
	k.pop()
	z.thing({"id": "under.men.game", "p": Vector3(36.4, 0.8, 17.7), "kind": "look"})
	z.thing({"id": "under.men.stove", "p": at + Vector3(0, 0.8, 0), "kind": "use"})


static func _form(k: Cd) -> String:
	var nm := "underform"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx(WOOD, -1.1, 0.395, -0.16, 1.1, 0.44, 0.16, 0.010)
	for x: float in [-0.85, 0.85]:
		p.bx(WOOD, x - 0.025, 0.0, -0.14, x + 0.025, 0.40, 0.14, 0.008)
	p.bx(WOOD, -0.85, 0.20, -0.02, 0.85, 0.26, 0.02, 0.005)
	return nm


## along a wall that looks to +z: a trough of the old stone L long, a pipe over it with a hole to each, a towel to each, and mirrors if one likes
static func _trough(z: Node3D, k: Cd, a: Vector2, L: float, glass: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(a.x, 0, a.y)))
	k.bx("old.d", 0.0, 0.0, 0.05, L, 0.62, 0.62, 0.02, "tb")
	k.bx("old.d", 0.0, 0.62, 0.05, L, 0.80, 0.14, 0.012, "b")
	k.bx("old.d", 0.0, 0.62, 0.53, L, 0.80, 0.62, 0.012, "b")
	k.bx("old.d", 0.0, 0.62, 0.14, 0.09, 0.80, 0.53, 0.0, "bns")
	k.bx("old.d", L - 0.09, 0.62, 0.14, L, 0.80, 0.53, 0.0, "bns")
	k.quad("old.p", Vector3(0.09, 0.62, 0.14), Vector3(L - 0.09, 0.62, 0.14), Vector3(L - 0.09, 0.62, 0.53), Vector3(0.09, 0.62, 0.53), Vector3.UP)
	k.quad("wa.basin", Vector3(0.09, 0.71, 0.14), Vector3(L - 0.09, 0.71, 0.14), Vector3(L - 0.09, 0.71, 0.53), Vector3(0.09, 0.71, 0.53), Vector3.UP)
	k.sol_box(0.0, 0.0, 0.0, L, 0.8, 0.62)
	k.tube("rf.pb", PackedVector3Array([Vector3(0.1, 1.12, 0.16), Vector3(L - 0.1, 1.12, 0.16)]), 0.026, 9, true)
	var n := int(L / 0.95)
	for j in n:
		var x := 0.5 + (L - 1.0) * j / (n - 1.0)
		k.tube("bron", PackedVector3Array([Vector3(x, 1.10, 0.17), Vector3(x, 1.06, 0.25), Vector3(x, 1.02, 0.25)]), 0.011, 7, true)
		if j % 3 == 1:
			k.tube("wa.strand", PackedVector3Array([Vector3(x, 1.02, 0.25), Vector3(x, 0.71, 0.262)]), 0.0045, 6)
		if glass > 0.0:
			k.push(Transform3D(Basis(Vector3.RIGHT, 0.06), Vector3(x, 1.70 + (0.10 if j == n - 1 else -0.10 if j == n - 2 else 0.0), 0.09)))      # (they are friends)
			k.plate("mi", Cd.outline("trap", 0.26, 0.36, 2), 0.012)
			k.mould(DARK, Cd.outline("trap", 0.26, 0.36, 2), Cd.prof_flat(-0.004, 0.028, 0.024, 0.005), false)
			k.bx(DARK, -0.17, -0.03, -0.002, 0.17, 0.0, 0.024, 0.004)
			k.pop()
	k.bx(DARK, 0.0, 1.36, 0.045, L, 1.42, 0.075, 0.004)
	for j in 20:      # (towels, each with its knot)
		var x := 0.35 + (L - 0.7) * j / 19.0
		k.tube(DARK, PackedVector3Array([Vector3(x, 1.39, 0.07), Vector3(x, 1.405, 0.13)]), 0.007, 6, true)
		k.put(Parts.pegged(k, "tow.2", 0.50, 0.26), Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.3)), Vector3(x, 1.40, 0.055)))
	k.pop()
	z.thing({"id": "under.wash." + ("men" if a.x > 0.0 else "women"), "p": Vector3(a.x + L * 0.5, 1.0, a.y + 0.5), "kind": "use", "reach": 3.0})


# ------------------------------------------------------------------ the women's loft
const PITCH := 1.02                       # a bed's width of quilt
const MIDX := -43.5
const MIDZ := 9.7
const QW := 1.98                          # half the quilt's width: from the pillows of one row to the pillows of the other


static func _women(z: Node3D) -> void:
	var k: Cd = z.k
	Old.room(z, "under.women", {"nx": 5, "nz": 3, "floor": "scrub", "wall": {"old": 2.0, "keys": ["old.w"], "lime": "lw.#a08880", "e": 1.3, "reach": 8.5}, "col": "old.w",
		"day": [Color(0.94, 0.94, 0.92), 2.8, 26.0, 0.9],
		"more": {
			0: [Old.lamp(6.6).merged({"x": 6.6})],
			2: [Old.lamp(-9.9).merged({"x": -9.9}), Old.lamp(3.3).merged({"x": 3.3})],
			3: [Old.slot(0, 3.62, 1.3, 0.96, 0.55, 0.55).merged({"x": 7.53}), Old.slot(0, 3.62, 1.7, 0.98, 0.75, 0.60).merged({"x": 0.0, "day": [Color(0.94, 0.94, 0.92), 4.8, 36.0, 1.1]}), Old.slot(0, 3.62, 1.3, 0.96, 0.55, 0.55).merged({"x": -7.53})]}})
	z.bounce(Vector3(-43.5, 3.0, 9.7), Vector3(33.6, 6.8, 23.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(-43.5, 2.8, 9.7), Vector3(33.0, 6.2, 22.6), AIR.merged({"off": Vector3(0, -0.4, 0)}))
	for i in 3:
		z.glass_sun("Women%d" % i, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-62.35, 4.10, 9.7 + 7.53 * (i - 1))), 1.7 if i == 1 else 1.3, 0.98, "gl_open", 60.0, Vector3(-60.0, 0.0, -1.6), Vector3(-27.0, 5.8, 21.0),
			{"k": 0.0006, "mean": Color(1.0, 0.86, 0.66), "back": 0.5, "back_r": 9.0, "sat": 1.0})
	# the beds: a frame, a board at the head, a pillow
	var bed := k.piece("womanbed")
	bed.bx(WOOD, -0.47, 0.12, 0.0, 0.47, 0.34, 2.18, 0.012)
	for x: float in [-0.42, 0.42]:
		for y: float in [0.06, 2.10]:
			bed.bx(DARK, x - 0.035, 0.0, y - 0.035, x + 0.035, 0.13, y + 0.035, 0.006, "t")
	bed.bx(WOOD, -0.47, 0.10, -0.045, 0.47, 0.98, 0.0, 0.010)
	bed.bx(DARK, -0.49, 0.98, -0.075, 0.49, 1.015, 0.075, 0.008)
	bed.bx("linen", -0.455, 0.30, 0.01, 0.455, 0.425, 2.17, 0.045, "b")
	bed.put_flat(Parts.pillow(k, "linen", 0.70, 0.42, 0.14), Transform3D(Basis.IDENTITY, Vector3(0, 0.420, 0.27)), k)
	for i in 20:
		var x := MIDX + (i - 9.5) * PITCH
		for s: float in [-1.0, 1.0]:
			k.put("womanbed", Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3(x, 0, MIDZ + s * 2.55)))
			z.bed(Vector3(x, 0.43, MIDZ + s * 1.46), Vector3(0, 0, -s), {"quilt": true})
			# what stands on the board over a pillow: a cup, a comb, a stone from home
			var j := i * 2 + int(s > 0.0)
			var at := Vector3(x + 0.22 * sin(j * 2.1), 1.016, MIDZ + s * 2.59)
			if j % 5 == 0:
				k.put(_cup(k, j % 12, ["gz.#8a3626", "gz.#d8ccb0", "gz.#1f5f6a", "terrw", "gz.#b98a34"][j % 5]), Transform3D(Basis(Vector3.UP, j), at))
			elif j % 5 == 1:
				k.ball("river" if j % 2 == 0 else "old.c", at + Vector3(0, 0.018, 0), 0.030, 9, 0.62)
			elif j % 5 == 3:
				k.put(Old.flame(k), Transform3D(Basis.IDENTITY.scaled(Vector3(0.6, 0.6, 0.6)), at))
			if j != 27:
				k.put(Homes._shoes(k, j % 4), Transform3D(Basis(Vector3.UP, (0.0 if s < 0.0 else PI) + 0.05 * sin(j * 1.7)), Vector3(x + 0.1, 0.0, MIDZ + s * 2.86)))
	k.sol_box(MIDX - 10.3, 0.0, MIDZ - 2.6, MIDX + 10.3, 0.56, MIDZ + 2.6)
	_quilt(z, k)
	# where one goes on with it: the last square but one is turned back, and a basket stands on the floor
	k.put(Shed.basket(k, "linen", 0.20), Transform3D(Basis.IDENTITY, Vector3(MIDX + 11.1, 0, MIDZ + 2.0)))
	for j in 9:      # (what is next to go in: a sleeve, a hem, the seat of somebody's trousers)
		k.push(Transform3D(Basis(Vector3.UP, 0.4 * sin(j * 2.3)), Vector3(MIDX + 10.74, 0.012 + 0.021 * j, MIDZ + 1.78)))
		k.bx(["wo.#1d2842", "wo.#3c4c6a", "wo.#2a3350", "wo.#6d7a8c", "wo.#1a2236"][j % 5], -0.17 + 0.012 * (j % 3), 0.0, -0.13, 0.17 - 0.010 * (j % 4), 0.020, 0.13, 0.008)
		k.pop()
	k.put(_form(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(MIDX + 11.5, 0, MIDZ)))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(MIDX + 11.5, 0, MIDZ)))
	k.sol_box(-1.1, 0, -0.17, 1.1, 0.44, 0.17)
	k.pop()
	for i in 5:
		var x := -56.7 + 6.6 * i
		k.put(Old.hoop(k, 2.9, 0.34), Transform3D(Basis(Vector3.UP, i * 0.9), Vector3(x, 6.42, 9.7)))
		z.omni(Vector3(x, 3.3, 9.7), Old.WARM, 1.7, 10.0, {"spec": 0.35, "fog": 0.5, "flick": 0.15, "size": 0.2}.merged(EVE))
	_trough(z, k, v2(-39.6, -1.6), 11.6, 1.0)
	_aprons(z, k)
	z.thing({"id": "under.women.quilt", "p": Vector3(MIDX - 4.0, 0.6, MIDZ + QW), "kind": "look", "reach": 6.0})
	z.thing({"id": "under.women.red", "p": Vector3(MIDX + 3.57, 0.6, MIDZ + 1.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "under.women.sewing", "p": Vector3(MIDX + 10.8, 0.3, MIDZ + 1.8), "kind": "look"})
	for i in 4:
		z.thing({"id": "under.women.bed.%d" % (i + 1), "p": Vector3(MIDX + (i * 5 - 7.5) * PITCH, 0.6, MIDZ + (2.4 if i % 2 == 0 else -2.4)), "kind": "sit", "reach": 1.8})


## the quilt itself: over the hollow each has slept into her bed, down a little between one and the next, down more between the two rows, and at both ends to
## the floor
static func _quilt(z: Node3D, k: Cd) -> void:
	var HX := 10.0 * PITCH
	var rows: Array = []
	var gu := 11
	var gv := 34
	var xs := PackedFloat32Array()      # along it: so far past the last bed it hangs
	for j in 5:
		xs.append(-HX - 0.44 + 0.11 * j)
	for j in 20 * gu + 1:
		xs.append(-HX + 2.0 * HX * j / (20.0 * gu))
	for j in range(1, 6):
		xs.append(HX + 0.088 * j)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40
	var deep := PackedFloat32Array()
	var off := PackedFloat32Array()
	for j in 40:
		deep.append(rng.randf_range(0.030, 0.085))
		off.append(rng.randf_range(-0.09, 0.09))
	for v in gv + 1:
		var zz := -QW + 2.0 * QW * v / gv
		var row := PackedVector3Array()
		for x in xs:
			var a := clampf(x, -HX, HX)
			var i := clampi(int(floorf((a + HX) / PITCH)), 0, 19)
			var dx := a + HX - (i + 0.5) * PITCH
			var id := i * 2 + int(zz > 0.0)
			var y := lerpf(0.585, 0.475, smoothstep(1.50, 1.98, absf(zz))) - 0.055 * smoothstep(0.36, 0.51, absf(dx))
			var along := smoothstep(0.30, 0.75, absf(zz)) * (1.0 - 0.4 * smoothstep(1.5, 1.98, absf(zz)))
			y -= deep[id] * exp(-pow((dx - off[id]) / 0.17, 2.0)) * along
			y += 0.022 * exp(-pow((absf(dx - off[id]) - 0.27) / 0.09, 2.0)) * along
			y -= 0.15 * (1.0 - smoothstep(0.10, 0.52, absf(zz + 0.03 * sin(a * 2.1))))
			y += 0.007 * sin(a * 9.1 + zz * 4.3) * sin(zz * 7.3 - a * 2.2) + 0.004 * sin(a * 21.0 + zz * 13.0)
			var past := absf(x) - HX
			if past > 0.0:      # (over the edge and down)
				y -= past * 1.05
				row.append(Vector3(MIDX + signf(x) * (HX + 0.05 * minf(past * 4.0, 1.0) + 0.018 * sin(zz * 11.0)), y, MIDZ + zz))
			else:
				row.append(Vector3(MIDX + x, y, MIDZ + zz))
		rows.append(row)
	var b := k.buf("boro")
	var from := b.u.size()
	k.sheet("boro", rows, false, -1.0)
	var m := xs.size()      # (its squares are counted from its corner, however it hangs)
	for v in gv + 1:
		for i in m:
			b.u[from + v * m + i] = v2(xs[i] + HX, 2.0 * QW * v / gv)
	# the sheet turned down over its two long edges, under the pillows
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		var q := PackedVector3Array()
		for j in 20 * gu + 1:
			var p: Vector3 = (rows[gv if s > 0.0 else 0] as PackedVector3Array)[5 + j]
			var e: Vector3 = (rows[gv - 2 if s > 0.0 else 2] as PackedVector3Array)[5 + j]
			l.append(p + Vector3(0, 0.012, s * 0.03))
			q.append(e + Vector3(0, 0.010, 0))
		var edge := PackedVector3Array()
		for p in l:
			edge.append(p + Vector3(0, -0.05, s * 0.012))
		k.sheet("linen", [edge, l, q] if s < 0.0 else [q, l, edge], false, -1.0)


static func _aprons(z: Node3D, k: Cd) -> void:
	k.push(Cd.wall_frame(v2(-60.0, -1.6), v2(-27.0, -1.6), v2(-43, 9.7), 0.0))
	k.bx(DARK, 0.6, 1.74, 0.045, 14.8, 1.84, 0.078, 0.004)
	var nm := "underapron"
	var p := k.piece(nm)
	var rows: Array = []
	for i in 8:
		var t := i / 7.0
		var w := lerpf(0.03, 0.17, smoothstep(0.0, 0.34, t))
		var row := PackedVector3Array()
		for u in 13:
			var a := u / 12.0 * 2.0 - 1.0
			row.append(Vector3(a * w, -0.98 * t, 0.030 + 0.020 * cos(a * 7.5) * smoothstep(0.1, 0.6, t) + 0.03 * (1.0 - a * a)))
		rows.append(row)
	p.sheet("linen", rows, false, -1.0, true)
	for j in 40:
		var x := 0.9 + 13.6 * j / 39.0
		k.tube(DARK, PackedVector3Array([Vector3(x, 1.79, 0.07), Vector3(x, 1.81, 0.14)]), 0.008, 6, true)
		if j % 7 != 3:      # (whoever is at work is wearing hers)
			k.put(nm, Transform3D(Basis(Vector3(0, 0, 1), 0.02 * sin(j * 2.3)), Vector3(x, 1.80, 0.045)))
	k.pop()
	z.thing({"id": "under.women.aprons", "p": Vector3(-52.0, 1.5, -1.5), "kind": "look", "reach": 3.0})
