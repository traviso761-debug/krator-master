extends RefCounted
## THE KITCHEN OF THE SIX (envoys.back), where the envoys live, who in front of others do not speak to one another. Its western half is a chimney, as in the farmhouses under the pass: over
## the table and the fire four slopes of boards lean in from the walls toward one square of sky ten metres up, black and shining with the smoke of a hundred and ninety years, and in the smoke
## hangs what six countries send their people. The eastern half is low and white, and there are the beds. Over the table hang six lamps, no two from one country.
## Axes: the Envoys' house (cd_z_envoys.gd). What of the chimney stands over the roof is drawn by cd_shell_envoys.gd with `slope`.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Abroad := preload("res://citadel/cd_envoys_rooms.gd")

const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(1.0, 0.97, 0.92)
const WOOD := "wal"
const TIMBER := "beam.k"
const WHITE := "wd.#b8ad99"          # boards that are limed every spring

const M := Vector2(2.35, -28.1)      # the chimney's middle
const HALF := Vector2(6.15, 5.9)     # half of its foot
const FOOT := 3.30                   # where it begins to lean ...
const TOP := 9.80                    # ... and where it leaves off
const SKY := 0.80                    # half of the hole
const EDGE := 8.50                   # its fourth side stands on a beam; behind that it is low
const EAST := 18.0
const N := -34.0
const S := -22.2
const LOW := 2.70                    # so high is it under the beam over the beds
const RAILS := [4.50, 5.70, 6.90, 8.20]
const FIRE := 1.5                    # the fire's middle, along the south wall
const TABLE := Vector2(2.4, -28.6)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## half the chimney's width at a height, along x and along z
static func wide(y: float) -> Vector2:
	return HALF.lerp(v2(SKY, SKY), (y - FOOT) / (TOP - FOOT))


## one of its four sides (0 north, 1 east, 2 south, 3 west), `out` metres further out than its boards, from the height y0 upward: [its frame: x along its foot, y up the slope, z in toward the
## smoke; half its foot; how long the slope is; half its head]
static func slope(j: int, out := 0.0, y0 := FOOT) -> Array:
	var d: Vector3 = [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)][j]
	var lo := wide(y0) + Vector2.ONE * out
	var hi := SKY + out
	var along := j % 2 == 0
	var a := Vector3(M.x, y0, M.y) + d * (lo.y if along else lo.x)
	var b := Vector3(M.x, TOP, M.y) + d * hi
	var x := d.cross(Vector3.UP)
	var y := (b - a).normalized()
	return [Transform3D(Basis(x, y, x.cross(y)), a), lo.x if along else lo.y, a.distance_to(b), hi]


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	var wall: String = z.mats.call("like", "env.sea", "lw.#466470", {"smoke": Vector3(1.5, 3.7, 0.80)})
	z.mats.call("like", "env.back", "poly", {"gain": 0.42})
	var win: Array = []
	for x: float in [-6.6, -1.4, 4.2]:
		win.append({"x": x, "y": 1.35, "w": 1.2, "h": 1.5, "head": "trap", "orders": [], "rev": "pt.wh", "deep": 0.70, "open": true, "sill": WOOD, "lamp": [DAY, 1.7, 11.0, 0.5]})
	var r := Rooms.dress(z, "envoys.back", {"floor": {"key": "flag"}, "bands": [[0.0, 0.14, "smok.w", 0.02], [0.14, 99.0, wall]], "wall_h": FOOT, "ceil": {"k": "none"}}, {"win": {0: win}})
	Parts.trodden(k, [v2(7.7, -22.4), v2(6.6, -25.2), v2(4.4, -26.6), v2(1.6, -25.0)], 0.9)
	_chimney(z, k)
	_low(z, k)
	_fire(z, k)
	_overhead(k)
	_table(z, k)
	# hooks: six countries' coats
	Sets.on(z, r, 1, func(L: float) -> void:
		k.bx(WOOD, -L * 0.5 + 6.9, 1.86, 0.0, L * 0.5 - 0.5, 2.02, 0.03, 0.004)
		var coat := [["wo.#3d3f44", "fe"], ["wo.#26335c", "mu.cm"], ["wo.#c77a22", "wo.#c77a22"], ["wo.#3e4a30", "wo.#3e4a30"], ["wo.#3a1f47", "gbeat"], ["wo.#5b4a38", "wo.#5b4a38"]]
		for j in 6:
			var x := -L * 0.5 + 7.35 + 0.68 * j
			k.tube("iron", PackedVector3Array([Vector3(x, 1.94, 0.03), Vector3(x, 1.92, 0.13), Vector3(x, 1.98, 0.15)]), 0.009, 6)
			k.put(Craft.robe(k, coat[j][0], coat[j][1], 1.22 if j != 3 else 0.95), Transform3D(Basis.IDENTITY, Vector3(x, 1.95, 0.13))))
	# what is kept: along the west wall
	Sets.shelves(z, r, 3, -5.2, 5.2, 2.3, ["jars", "bowls", "jars", "baskets"], {"wood": WOOD, "d": 0.44})
	# and at the other end four beds, each behind a board
	for j in 4:
		var x := 9.3 + 2.35 * j
		k.put(_plain_bed(k, j), Transform3D(Basis.IDENTITY, Vector3(x, 0, -33.9)))
		z.bed(Vector3(x, 0.52, -32.78), Vector3.BACK)
		k.sol_box(x - 0.50, 0, -33.9, x + 0.50, 0.55, -31.85)
		if j < 3:
			k.bx(WHITE, x + 1.15, 0.0, -34.0, x + 1.20, 2.05, -31.7, 0.0, "b")
			k.sol_box(x + 1.13, 0, -34.0, x + 1.22, 2.05, -31.7)
	_what_they_brought(z, k)
	k.put(Parts.bowl_lamp(k, 0.17, 0.42), Transform3D(Basis.IDENTITY, Vector3(12.0, 2.92, -29.9)))
	k.put(Parts.bowl_lamp(k, 0.17, 0.42), Transform3D(Basis.IDENTITY, Vector3(15.6, 2.92, -29.9)))
	z.omni(Vector3(13.8, 2.0, -29.7), WARM, 0.9, 9.5, {"role": "eve", "by": 0.10, "gi": 1.3, "fog": 0.3})
	z.probe(Vector3(13.25, 1.45, -28.1), Vector3(9.4, 3.1, 12.0), {"interior": true, "box": true})
	z.probe(Vector3(M.x, 4.9, M.y), Vector3(12.4, 9.9, 11.9), {"interior": true, "box": true, "off": Vector3(0.8, -3.2, 0.6), "ambc": Color(0.10, 0.085, 0.07), "ambe": 0.5})
	z.thing({"id": "envoys.back.ceiling", "p": Vector3(M.x, 4.6, M.y), "kind": "look", "reach": 5.0})
	z.thing({"id": "envoys.back.lamps", "p": Vector3(TABLE.x, 2.25, TABLE.y), "kind": "look", "reach": 3.4})
	z.thing({"id": "envoys.back.table", "p": Vector3(2.4, 0.9, -28.6), "kind": "look", "reach": 3.2})
	z.thing({"id": "envoys.back.coats", "p": Vector3(17.7, 1.5, -24.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "envoys.back.pot", "p": Vector3(1.5, 0.95, -22.8), "kind": "use", "reach": 2.2})
	z.thing({"id": "envoys.back.shelves", "p": Vector3(-3.5, 1.4, -28.1), "kind": "open", "reach": 2.4})


# ------------------------------------------------------------------ the chimney
static func _chimney(z: Node3D, k: Cd) -> void:
	for j in 4:
		var q: Array = slope(j)
		var fr: Transform3D = q[0]
		var W: float = q[1]
		var L: float = q[2]
		var T: float = q[3]
		var trap := PackedVector2Array([v2(-W, 0.0), v2(W, 0.0), v2(T, L), v2(-T, L)])
		k.push(fr)
		# its boards, a hand and a half wide, no two of them lying alike (they are where the stuff's own boards are)
		var u0 := fr.origin.dot(fr.basis.x)
		var w := 0.225
		var last := 0.0
		for i in range(int(floor((u0 - W) / w)), int(ceil((u0 + W) / w))):
			var x0 := i * w - u0
			var h: float = [0.0, 0.017, 0.006, 0.024, 0.011][posmod(i * 7 + j, 5)]
			for p: PackedVector2Array in Geometry2D.intersect_polygons(trap, Cd.rect2(x0, -0.1, x0 + w, L + 0.1)):
				if absf(Cd.area2(p)) > 0.004:
					k.plate("tue", p, h)
			if absf(h - last) > 0.001 and absf(x0) < W:
				var top := minf(L, (W - absf(x0)) / (W - T) * L)
				var s := 1.0 if last > h else -1.0
				k.quad("tue", Vector3(x0, 0, minf(h, last)), Vector3(x0, 0, maxf(h, last)), Vector3(x0, top, maxf(h, last)), Vector3(x0, top, minf(h, last)), Vector3(s, 0, 0))
			last = h
		# rails across them, on which the poles lie
		for y: float in RAILS:
			var l := (y - FOOT) / (TOP - FOOT) * L
			var half := lerpf(W, T, l / L) - 0.06
			k.bx(TIMBER, -half, l - 0.065, 0.0, half, l + 0.065, 0.15, 0.010, "n")
		k.pop()
	for a: float in [-1.0, 1.0]:      # where two slopes meet
		for b: float in [-1.0, 1.0]:
			var lo := Vector3(M.x + a * (HALF.x - 0.05), FOOT, M.y + b * (HALF.y - 0.05))
			var hi := Vector3(M.x + a * (SKY - 0.03), TOP, M.y + b * (SKY - 0.03))
			k.tube(TIMBER, PackedVector3Array([lo, hi]), 0.095, 7)
	# the plate on the walls, and on the fourth side the beam with its two posts
	k.bx(TIMBER, M.x - HALF.x, FOOT - 0.12, N, EDGE, FOOT + 0.06, N + 0.17, 0.012, "n")
	k.bx(TIMBER, M.x - HALF.x, FOOT - 0.12, S - 0.17, EDGE, FOOT + 0.06, S, 0.012, "s")
	k.bx(TIMBER, M.x - HALF.x, FOOT - 0.12, N, M.x - HALF.x + 0.17, FOOT + 0.06, S, 0.012, "w")
	k.bx(TIMBER, EDGE - 0.02, LOW, N, EDGE + 0.40, FOOT + 0.10, S, 0.020, "ns")
	for zz: float in [-31.1, -25.2]:
		k.bx(TIMBER, EDGE + 0.03, 0.10, zz - 0.15, EDGE + 0.33, LOW, zz + 0.15, 0.018, "tb")
		k.bx("old.d", EDGE - 0.03, 0.0, zz - 0.21, EDGE + 0.39, 0.12, zz + 0.21, 0.018, "b")
		k.sol_box(EDGE - 0.03, 0.0, zz - 0.21, EDGE + 0.39, LOW, zz + 0.21)
		for s: float in [-1.0, 1.0]:      # its arms
			var a := Vector3(EDGE + 0.18, LOW - 0.78, zz + s * 0.10)
			var b := Vector3(EDGE + 0.18, LOW + 0.02, zz + s * 0.86)
			var d := (b - a).normalized()
			k.push(Transform3D(Basis(Vector3.RIGHT, d, Vector3.RIGHT.cross(d)), a))
			k.bx(TIMBER, -0.07, 0.0, -0.06, 0.07, a.distance_to(b), 0.06, 0.008, "tb")
			k.pop()
	# the two ropes that shut it when it snows, and the cleat they are made fast to
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(M.x + s * 0.62, TOP + 0.2, M.y + 0.70), Vector3(4.20 + s * 0.05, 1.42, S - 0.10)]), 0.008, 5)
	k.bx(WOOD, 4.09, 1.365, S - 0.05, 4.31, 1.435, S, 0.004, "s")
	k.tube("iron", PackedVector3Array([Vector3(4.10, 1.40, S - 0.12), Vector3(4.30, 1.40, S - 0.12)]), 0.013, 7, true)
	k.tube("iron", PackedVector3Array([Vector3(4.20, 1.40, S - 0.05), Vector3(4.20, 1.40, S - 0.12)]), 0.011, 6)
	for i in 4:
		k.tube("rope", PackedVector3Array([Vector3(4.13, 1.37 + 0.02 * i, S - 0.135), Vector3(4.20, 1.40 + 0.01 * i, S - 0.15), Vector3(4.27, 1.43 - 0.02 * i, S - 0.135)]), 0.008, 5)
	# the day that falls down it
	z.area(Vector3(M.x, TOP - 0.25, M.y), Vector3.DOWN, 1.5, 1.5, DAY, 9.0, 14.0, {"role": "day", "shadow": true, "gi": 1.6, "fog": 1.6, "spec": 0.20, "name": "Chimney"})
	z.spot(Vector3(M.x, TOP + 0.6, M.y), Vector3(M.x + 0.35, 0.0, M.y - 0.45), DAY, 3.2, 16.0, 11.0, {"role": "day", "shadow": true, "gi": 0.8, "fog": 5.0, "edge": 1.4, "spec": 0.0, "name": "Smoke"})
	Garden.steam(z, Vector3(FIRE, 1.5, S - 0.75), 0.5, {"n": 16, "life": 9.0, "size": 2.2, "up": 0.9, "a": 0.085, "col": Color(0.60, 0.62, 0.68), "far": 40.0})


# ------------------------------------------------------------------ the low half: limed boards, one beam, one post
static func _low(z: Node3D, k: Cd) -> void:
	k.flat(WHITE, Cd.rect2(EDGE + 0.38, N, EAST, S), LOW + 0.32, false)
	var n := 12
	for i in n:
		var c := N + (S - N) * (i + 0.5) / n
		k.bx(WHITE, EDGE + 0.38, LOW + 0.20, c - 0.045, EAST, LOW + 0.32, c + 0.045, 0.006, "ewt")
	k.bx(TIMBER, 13.33, LOW, N, 13.57, LOW + 0.20, S, 0.014, "nst")
	k.bx(TIMBER, 13.33, 0.10, -28.35, 13.57, LOW, -28.11, 0.016, "tb")
	k.bx("old.d", 13.28, 0.0, -28.40, 13.62, 0.12, -28.06, 0.014, "b")
	k.sol_box(13.28, 0.0, -28.40, 13.62, LOW, -28.06)
	Rooms.shade_top(z, Cd.rect2(EDGE + 0.6, N, EAST, S), LOW + 0.45)


# ------------------------------------------------------------------ the fire
static func _fire(z: Node3D, k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 47
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(FIRE, 0.0, S)))      # (x to the west, z into the room)
	# the wall behind it, of dark stones fitted without mortar, round at the top; the smoke goes up it and needs no hood
	var back := PackedVector2Array([v2(1.80, 0.0), v2(1.80, 1.30)])
	for i in 23:
		var a := PI * (i + 1) / 24.0
		back.append(v2(cos(a) * 1.80, 1.30 + sin(a) * 1.28))
	back.append(v2(-1.80, 1.30))
	back.append(v2(-1.80, 0.0))
	k.plate("env.back", back, 0.14)
	for i in back.size() - 1:
		k.quad("old.d", Vector3(back[i].x, back[i].y, 0.0), Vector3(back[i].x, back[i].y, 0.14), Vector3(back[i + 1].x, back[i + 1].y, 0.14), Vector3(back[i + 1].x, back[i + 1].y, 0.0), Vector3(back[i].x + back[i + 1].x, maxf(0.0, back[i].y + back[i + 1].y - 2.60), 0.0).normalized())
	# the bench it burns on
	k.skin("env.back", -1.74, 1.74, 0.0, 0.30, [], 1.38)
	for e: float in [-1.0, 1.0]:
		k.quad("env.back", Vector3(e * 1.74, 0.0, 0.0), Vector3(e * 1.74, 0.0, 1.38), Vector3(e * 1.74, 0.30, 1.38), Vector3(e * 1.74, 0.30, 0.0), Vector3(e, 0, 0))
	for j in 4:
		k.bx("cu.sl", -1.79 + 0.895 * j + 0.003, 0.29, 1.02, -0.895 + 0.895 * j - 0.003, 0.365, 1.44 + 0.012 * (j % 2), 0.016, "b")
	for e: float in [-1.0, 1.0]:
		k.bx("cu.sl", minf(e * 1.79, e * 1.40), 0.29, 0.10, maxf(e * 1.79, e * 1.40), 0.365, 1.02, 0.016, "nb")
	k.flat("flag.d", Cd.rect2(-1.42, 0.10, 1.42, 1.04), 0.335, true)
	k.sol_box(-1.76, 0.0, 0.0, 1.76, 0.36, 1.42)
	k.sol_box(-1.76, 0.36, 0.0, 1.76, 2.2, 0.16)
	var ash := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		ash.append(v2(cos(a) * (0.92 + 0.10 * sin(i * 1.7)), 0.60 + sin(a) * (0.40 + 0.05 * sin(i * 2.3))))
	k.flat("ashe", ash, 0.345, true)
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.16, 0.50)), Vector3(0.0, 0.335, 0.60)))
	k.ball("ashe", Vector3.ZERO, 0.78, 22)
	k.pop()
	for i in 46:      # embers and what will be some
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf())
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf() * TAU), Vector3(cos(a) * d * 0.46, 0.462 - 0.05 * d, 0.60 + sin(a) * d * 0.22)))
		var e := rng.randf_range(0.016, 0.034)
		k.bx("g.ember" if rng.randf() < 0.55 else "burnt", -e * 1.3, -e, -e, e * 1.3, e, e, e * 0.4)
		k.pop()
	for s: float in [-0.46, 0.46]:      # two dogs of iron, and across them the logs
		k.tube("fe", PackedVector3Array([Vector3(s, 0.34, 0.94), Vector3(s, 0.47, 0.90), Vector3(s, 0.47, 0.28), Vector3(s, 0.34, 0.24)]), 0.013, 7, true)
		k.tube("fe", PackedVector3Array([Vector3(s, 0.34, 0.95), Vector3(s, 0.74, 0.96)]), 0.014, 7, true)
		k.ball("fe", Vector3(s, 0.765, 0.96), 0.030, 10)
	for q: Array in [[-0.70, 0.70, 0.535, 0.48, 0.072, 0.03], [-0.62, 0.74, 0.530, 0.70, 0.064, -0.04], [-0.55, 0.58, 0.655, 0.58, 0.060, 0.05]]:
		var line := PackedVector3Array([Vector3(q[0], q[2], float(q[3]) - float(q[5])), Vector3(0.02, float(q[2]) + 0.008, float(q[3]) + 0.01), Vector3(q[1], q[2], float(q[3]) + float(q[5]))])
		k.tube("burnt", line, float(q[4]), 9, true)
		k.tube("g.coal", PackedVector3Array([line[1] + Vector3(-0.22, -0.012, 0.012), line[1] + Vector3(0.20, -0.012, 0.012)]), float(q[4]) * 0.94, 8)
	for q: Array in [[0.0, 0.62, 0.92, 0.0], [-0.24, 0.52, 0.66, 0.5], [0.25, 0.68, 0.70, -0.6]]:
		k.put(Kitchen.flames(k, 0.62, 0.74), Transform3D(Basis(Vector3.UP, float(q[3])) * Basis.from_scale(Vector3.ONE * float(q[2])), Vector3(q[0], 0.50, q[1])))
	# the gallows of iron at its side, the hanger with its teeth, and the pot
	k.tube("fe", PackedVector3Array([Vector3(-1.22, 0.34, 0.30), Vector3(-1.22, 2.20, 0.30)]), 0.026, 8, true)
	k.tube("fe", PackedVector3Array([Vector3(-1.22, 2.10, 0.30), Vector3(0.16, 2.10, 0.62)]), 0.019, 8, true)
	k.tube("fe", PackedVector3Array([Vector3(-1.22, 1.52, 0.30), Vector3(-0.86, 1.92, 0.383), Vector3(-0.46, 2.10, 0.476)]), 0.013, 7)
	for yy: float in [0.62, 1.86]:
		k.bx("fe", -1.27, yy, 0.12, -1.17, yy + 0.05, 0.34, 0.004)
	k.bx("fe", -0.012, 1.34, 0.560, 0.012, 2.13, 0.590, 0.0)
	for i in 9:
		k.bx("fe", -0.012, 1.38 + 0.075 * i, 0.590, 0.012, 1.40 + 0.075 * i, 0.612, 0.0)
	k.tube("fe", PackedVector3Array([Vector3(0, 1.40, 0.585), Vector3(0, 1.30, 0.60), Vector3(0, 1.255, 0.585)]), 0.009, 6)
	k.lathe_at("copp.k", v2(0.0, 0.585), PackedVector2Array([v2(0.0, 0.790), v2(0.16, 0.795), v2(0.265, 0.845), v2(0.300, 0.930), v2(0.292, 1.030), v2(0.272, 1.085), v2(0.292, 1.105), v2(0.286, 1.113), v2(0.258, 1.090), v2(0.272, 1.030), v2(0.0, 1.020)]), 28)
	k.flat("food.soup", Cd.ring(24, 0.268, v2(0.0, 0.585)), 1.050, true)
	k.tube("fe", PackedVector3Array([Vector3(-0.285, 1.09, 0.585), Vector3(-0.20, 1.21, 0.585), Vector3(0, 1.262, 0.585), Vector3(0.20, 1.21, 0.585), Vector3(0.285, 1.09, 0.585)]), 0.009, 7)
	# five coppers on the wall beside it, and what one stirs with
	for i in 5:
		var R: float = [0.17, 0.13, 0.20, 0.12, 0.15][i]
		var at := Vector3([-0.72, -0.30, 0.42, 0.86, 1.24][i], [1.62, 1.44, 1.52, 1.66, 1.46][i], 0.185)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at))
		k.lathe("copp.k", PackedVector2Array([v2(0.0, 0.0), v2(R * 0.86, 0.0), v2(R, 0.05), v2(R, 0.09), v2(R * 0.95, 0.09), v2(R * 0.82, 0.015), v2(0.0, 0.012)]), 22)
		k.pop()
		k.bx("fe", at.x - 0.010, at.y + R, 0.188, at.x + 0.010, at.y + R + 0.26, 0.198, 0.0)
		k.tube("fe", PackedVector3Array([Vector3(at.x, at.y + R + 0.24, 0.12), Vector3(at.x, at.y + R + 0.235, 0.205)]), 0.006, 5)
	k.pop()
	z.omni(Vector3(FIRE, 1.05, S - 0.95), Color(1.0, 0.52, 0.20), 2.0, 10.0, {"gi": 1.2, "fog": 0.5, "flick": 1.0, "shadow": true})
	_oven(z, k)
	# where one gets down what hangs up there: a pole with a fork
	k.tube("smok.w", PackedVector3Array([Vector3(-3.30, 0.0, -33.35), Vector3(-3.56, 4.10, -33.62)]), 0.017, 7, true)
	for s: float in [-1.0, 1.0]:
		k.tube("fe", PackedVector3Array([Vector3(-3.557, 4.05, -33.617), Vector3(-3.560 + s * 0.05, 4.14, -33.62), Vector3(-3.570 + s * 0.045, 4.26, -33.63)]), 0.006, 5, true)


## beside it the oven, limed, with a round back like a loaf: under its mouth the wood that is drying for the next time
static func _oven(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-1.62, 0.0, S)))
	var arch := Cd.moved(Cd.outline("round", 0.92, 0.56, 14), v2(0.0, 0.0))
	k.skin("pt.wh", -0.98, 0.98, 0.0, 0.92, [arch], 1.42)
	for s: float in [-1.0, 1.0]:
		k.quad("pt.wh", Vector3(s * 0.98, 0.0, 0.0), Vector3(s * 0.98, 0.0, 1.42), Vector3(s * 0.98, 0.92, 1.42), Vector3(s * 0.98, 0.92, 0.0), Vector3(s, 0, 0))
	k.bx("void", -0.50, 0.0, 0.42, 0.50, 0.60, 0.44, 0.0, "n")
	k.rule("pt.wh", Cd.up3(arch, 1.42), Cd.up3(arch, 0.44), -1.0, false)
	k.bx("old.d", -1.02, 0.92, -0.0, 1.02, 0.985, 1.50, 0.018, "n")
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 15:      # split logs
		var row := int(i / 6.0)
		var c := v2(-0.36 + 0.145 * (i % 6) + 0.07 * (row % 2), 0.075 + 0.135 * row)
		if absf(c.x) < 0.42 - 0.10 * row:
			var o := Cd.ring(6, rng.randf_range(0.060, 0.074), c, rng.randf() * TAU)
			k.plate("endg", o, 1.36 - rng.randf_range(0.0, 0.05))
			k.rule("bark.r", Cd.up3(o, 0.6), Cd.up3(o, 1.32), 1.0, true)
	# the body
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var row := PackedVector3Array()
		for i in 25:
			var a := PI * i / 24.0
			var h := sin(a)
			var R := 0.90 * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, t - 0.42) / 0.62, 2.0)))
			row.append(Vector3(-cos(a) * R, 0.985 + 0.74 * h * lerpf(1.0, 0.72, t) * (R / 0.90), 1.34 - 1.30 * t))
		rows.append(row)
	k.sheet("pt.wh", rows, false, 1.0)
	var mouth := Cd.moved(Cd.outline("round", 0.52, 0.42, 14), v2(0.0, 0.985))
	var front := PackedVector2Array()
	for i in 25:
		var a := PI * i / 24.0
		front.append(v2(cos(a) * 0.90, 0.985 + 0.74 * sin(a)))
	k.plate("pt.wh", front, 1.34)
	k.plate("void", mouth, 1.346)
	for q: PackedVector2Array in Rooms.cut(Cd.grow(mouth, 0.075, true), [mouth]):
		k.plate("brk.s", q, 1.352)
	k.put(Parts.soot(k), Transform3D(Basis.IDENTITY, Vector3(0.0, 1.40, 1.354)))
	k.quad("g.ember", Vector3(-0.16, 1.000, 1.350), Vector3(0.16, 1.000, 1.350), Vector3(0.16, 1.022, 1.350), Vector3(-0.16, 1.022, 1.350), Vector3.BACK)
	# its door of iron stands beside it, and the peel
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0.64, 0.985, 1.47)))
	k.plate("fe", Cd.moved(Cd.outline("round", 0.50, 0.40, 12), v2(0, 0)), 0.0)
	k.bx("fe", -0.06, 0.20, 0.0, 0.06, 0.22, 0.05, 0.004)
	k.pop()
	k.sol_box(-1.0, 0.0, 0.0, 1.0, 1.72, 1.50)
	k.pop()
	k.tube("smok.w", PackedVector3Array([Vector3(-2.86, 0.0, S - 1.34), Vector3(-2.99, 1.72, S - 0.10)]), 0.014, 7, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.62), Vector3(-2.99, 1.68, S - 0.13)))
	k.bx("smok.w", -0.13, 0.0, -0.007, 0.13, 0.36, 0.007, 0.004)
	k.pop()


# ------------------------------------------------------------------ overhead
## six poles across the chimney, lying on its rails, the two in the middle highest, so that what hangs on them follows the slopes: bread, peppers, cheese, fish, mushrooms, and the shells of
## something violet
const POLES := [[-32.05, 0], [-30.65, 1], [-29.05, 2], [-27.15, 2], [-25.55, 1], [-24.15, 0]]      # (z, on which rail)

static func _overhead(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	for j in 6:
		var zz: float = POLES[j][0]
		var y: float = float(RAILS[POLES[j][1]]) + 0.10
		var half := wide(y).x - 0.10
		k.tube("smok.w", PackedVector3Array([Vector3(M.x - half, y, zz), Vector3(M.x - half * 0.3, y - 0.02, zz + 0.01), Vector3(M.x + half * 0.4, y - 0.03, zz - 0.01), Vector3(M.x + half, y, zz)]), 0.032, 7, true)
		var eaten: float = [3.4, 1.2, 2.9, 1.6, 3.8, 0.6][j]      # (one begins over the table)
		var x := M.x - half + 0.28
		while x < M.x + half - 0.28:
			if absf(x - eaten) > [0.9, 1.1, 0.6, 0.5, 0.7, 0.5][j]:
				var at := Vector3(x, y - 0.035, zz)
				if j == 0:
					k.put(_strand(k, 0), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.42, 0.42)) * Basis(Vector3.RIGHT, rng.randf() * TAU) * Basis.from_scale(Vector3.ONE * rng.randf_range(0.86, 1.22)), at))
				else:
					k.put(_strand(k, j), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, rng.randf_range(1.0, 1.55), 1.0) if j != 3 else Vector3.ONE * rng.randf_range(0.9, 1.25)), at))
			x += float([0.074, 0.19, 0.155, 0.125, 0.165, 0.135][j]) * rng.randf_range(0.85, 1.2)


static func _strand(k: Cd, j: int) -> String:
	var nm := "env_str_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + j
	if j == 0:      # rings of bread with a hole in them, as hard as the pole
		p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO))
		p.lathe("food.crust", PackedVector2Array([v2(0.034, -0.010), v2(0.080, -0.016), v2(0.120, -0.012), v2(0.131, 0.0), v2(0.120, 0.012), v2(0.080, 0.016), v2(0.034, 0.010), v2(0.034, -0.010)]), 18)
		p.pop()
		return nm
	if j != 3:
		p.tube("rope", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.62, 0)]), 0.003, 4)
	match j:
		1:      # red peppers
			for i in 46:
				var a := i * 2.4 + rng.randf() * 0.5
				var y := -0.05 - 0.0132 * i
				var d := Vector3(cos(a), 0, sin(a))
				p.tube("lq.#7d160f", PackedVector3Array([Vector3(0, y, 0) + d * 0.008, Vector3(0, y - 0.028, 0) + d * 0.046, Vector3(0, y - 0.085, 0) + d * rng.randf_range(0.045, 0.062)]), [0.006, 0.0105, 0.002], 4)
		2:      # cheese, in dice, on a string: one sucks at a piece from here to the pass
			for i in 13:
				p.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.12, 0.12)), Vector3(0, -0.07 - 0.046 * i, 0)))
				p.bx("lw.#cdb98c", -0.022, -0.019, -0.021, 0.022, 0.019, 0.021, 0.004)
				p.pop()
		3:      # fish, split down the back, dried as hard as a board, and tied by the tail two and two
			for s: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis(Vector3.UP, s * 0.7) * Basis(Vector3.RIGHT, s * 0.12), Vector3(0, 0.02, s * 0.010)))
				for side: float in [-1.0, 1.0]:
					var rows: Array = []
					for v in 12:
						var t := v / 11.0
						var w := 0.010 + 0.066 * pow(sin(PI * clampf(t * 0.92 - 0.07, 0.0, 1.0)), 0.62) if t > 0.10 else lerpf(0.030, 0.011, t / 0.10)
						var row := PackedVector3Array()
						for u in 9:
							var a := (u - 4) / 4.0
							var curl := (0.036 * pow(absf(a), 1.7) + 0.0035 * cos(t * 58.0) * (1.0 - absf(a)) * float(t > 0.25)) * smoothstep(0.08, 0.40, t)
							row.append(Vector3(a * w * (1.0 - 0.18 * smoothstep(0.3, 0.9, t) * a * a), -0.47 * t - 0.012 * absf(a) * float(t > 0.95), curl + side * 0.0022 + 0.014 * sin(t * 3.1 + s)))
						rows.append(row)
					p.sheet("le.#a28a5e" if side > 0.0 else "le.#6a5e4c", rows, false, -side)
				p.pop()
			p.tube("rope", PackedVector3Array([Vector3(-0.010, 0.0, 0.0), Vector3(0.0, 0.045, 0.0), Vector3(0.012, 0.0, 0.0), Vector3(-0.012, -0.012, 0.004)]), 0.004, 5)
		4:      # mushrooms, threaded through the middle
			for i in 13:
				var R := rng.randf_range(0.026, 0.044)
				p.push(Transform3D(Basis(Vector3.RIGHT, rng.randf_range(-0.3, 0.3)) * Basis(Vector3.BACK, rng.randf_range(-0.3, 0.3)), Vector3(0, -0.07 - 0.043 * i, 0)))
				p.lathe(["le.#6a4426", "le.#7d5733", "le.#543620"][i % 3], PackedVector2Array([v2(0.0, -0.012), v2(R * 0.5, -0.010), v2(R, -0.014), v2(R * 0.94, 0.002), v2(R * 0.5, 0.014), v2(0.0, 0.017)]), 9)
				p.pop()
		5:      # the shells of something violet, dried, one stuck in the other
			for i in 10:
				var R := rng.randf_range(0.030, 0.040)
				p.push(Transform3D(Basis(Vector3.RIGHT, rng.randf_range(-0.2, 0.2)) * Basis(Vector3.BACK, rng.randf_range(-0.2, 0.2)), Vector3(0, -0.06 - 0.055 * i, 0)))
				p.lathe("lq.#321539", PackedVector2Array([v2(R, -0.050), v2(R * 1.04, -0.020), v2(R * 0.80, 0.015), v2(R * 0.30, 0.028), v2(0.0, 0.030)]), 9)
				p.lathe("lq.#5a3a4c", PackedVector2Array([v2(R, -0.050), v2(R * 0.92, -0.020), v2(0.0, 0.005)]), 9, 0.0, TAU, true)
				p.pop()
	return nm


# ------------------------------------------------------------------ the table
static func _table(z: Node3D, k: Cd) -> void:
	k.put(Parts.rug(k, "kl.brown", 6.6, 3.2), Transform3D(Basis.IDENTITY, Vector3(TABLE.x, 0.0, TABLE.y)))
	# it has been scrubbed for two hundred years, and round it six chairs, no two from one country
	k.push(Transform3D(Basis.IDENTITY, Vector3(TABLE.x, 0.0, TABLE.y)))
	for i in 4:
		k.bx("floorw", -2.5, 0.71, -0.50 + 0.25 * i + 0.003, 2.5, 0.77, -0.25 + 0.25 * i - 0.003, 0.006)
	for q: Array in [[-2.2, -0.36], [2.2, -0.36], [-2.2, 0.36], [2.2, 0.36]]:
		k.bx("floorw", q[0] - 0.055, 0.0, float(q[1]) - 0.055, q[0] + 0.055, 0.71, float(q[1]) + 0.055, 0.008, "t")
	k.bx("floorw", -2.2, 0.60, -0.36, 2.2, 0.70, -0.32, 0.0)
	k.bx("floorw", -2.2, 0.60, 0.32, 2.2, 0.70, 0.36, 0.0)
	k.sol_box(-2.5, 0, -0.5, 2.5, 0.77, 0.5)
	for q: Array in [[0, -1.6, 0.98, 0.0], [1, 0.1, 1.0, 0.1], [2, 1.7, 0.95, -0.08], [3, -1.4, -1.0, PI], [4, 0.3, -1.02, PI + 0.12], [5, 3.15, 0.1, PI * 0.5]]:
		k.put(_seat(k, q[0]), Transform3D(Basis(Vector3.UP, float(q[3]) + PI), Vector3(q[1], 0, q[2])))
	for j in 6:      # one bowl like another
		var c: Vector2 = [v2(-1.92, 0.24), v2(0.1, 0.30), v2(1.7, 0.28), v2(-1.86, -0.30), v2(0.72, -0.32), v2(2.2, 0.05)][j]
		k.lathe_at("gz.#8f8878", c, PackedVector2Array([v2(0.0, 0.77), v2(0.05, 0.77), v2(0.10, 0.82), v2(0.105, 0.835), v2(0.095, 0.83), v2(0.0, 0.79)]), 18)
	k.put(Shed.basket(k, "bu.cm", 0.20), Transform3D(Basis.IDENTITY, Vector3(-0.55, 0.77, 0.0)))
	k.lathe_at("copp.k", v2(0.95, 0.02), PackedVector2Array([v2(0.0, 0.77), v2(0.10, 0.77), v2(0.13, 0.83), v2(0.10, 0.93), v2(0.045, 0.97), v2(0.05, 1.02), v2(0.0, 1.02)]), 20)
	# the Republic was peeling: what is done lies in water, what is not in a heap, and between them a knife and the peel, which comes off in one piece
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 13:
		var a := rng.randf() * TAU
		var d := 0.13 * sqrt(rng.randf())
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(1.25, 0.84, 0.95) * rng.randf_range(0.85, 1.12)), Vector3(-1.62 + cos(a) * d, 0.795 + 0.045 * float(i > 7), 0.10 + sin(a) * d * 0.8)))
		k.ball("food.root", Vector3.ZERO, 0.034, 9)
		k.pop()
	k.lathe_at("tin", v2(-1.22, 0.12), PackedVector2Array([v2(0.0, 0.77), v2(0.11, 0.77), v2(0.15, 0.86), v2(0.145, 0.865), v2(0.105, 0.782), v2(0.0, 0.780)]), 20)
	k.flat("wa.trough", Cd.ring(18, 0.132, v2(-1.22, 0.12)), 0.838, true)
	for i in 6:
		k.ball("lw.#cbb98a", Vector3(-1.22 + 0.075 * cos(i * 1.05), 0.826, 0.12 + 0.075 * sin(i * 1.05)), 0.028, 8)
	for i in 5:
		var line := PackedVector3Array()
		for q in 12:
			var t := q / 11.0
			line.append(Vector3(-1.42 + 0.03 * i + 0.030 * cos(t * 9.0 + i), 0.776 + 0.010 * absf(sin(t * 9.0 + i)), 0.33 + 0.022 * i * (1.0 if i % 2 else -1.0) + 0.030 * sin(t * 9.0 + i) + 0.05 * t))
		k.tube("food.root", line, 0.0045, 4, true)
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(-1.52, 0.773, 0.38)))
	k.bx("steel", 0.0, 0.0, -0.007, 0.075, 0.0016, 0.007, 0.0)
	k.bx("horn", -0.085, 0.0, -0.009, 0.0, 0.014, 0.009, 0.004)
	k.pop()
	# the monk was losing: his hand lies face down, and in the middle are the cards that have been played, each of an Order
	var hue := ["pt.#7a2620", "pt.#a8741c", "pt.#2c5a3a", "pt.#1f6a70", "pt.#24407c", "pt.#4a2c66", "pt.#b9b2a2", "pt.#8c6a14"]
	for i in 15:
		var at := v2(0.36 + 0.11 * (i % 4) + rng.randf_range(-0.02, 0.02), -0.04 + 0.13 * int(i / 4.0) - 0.12)
		if i > 7:
			at = v2(-0.02 + 0.012 * (i - 8), -0.33) if i < 12 else v2(1.62 + 0.014 * (i - 12), -0.06)
		k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.35, 0.35)), Vector3(at.x, 0.7712 + 0.0011 * (i % 4 if i > 7 else 0), at.y)))
		k.bx("pp.#d8cdb2" if i < 8 else "pp.#5a3230", -0.031, 0.0, -0.047, 0.031, 0.0009, 0.047, 0.0, "b")
		if i < 8:
			k.flat(hue[(i * 3) % 8], Cd.ring(4, 0.017, Vector2.ZERO), 0.0013, true)
		k.pop()
	k.pop()
	_lamps(z, k)


## over it a bar on two ropes from a beam of the chimney, and on the bar six lamps: horn in iron, paper, clay, a gourd with holes in it, violet glass, a bowl of stone
static func _lamps(z: Node3D, k: Cd) -> void:
	var y := 2.62
	var w := wide(4.40)
	k.bx(TIMBER, M.x - w.x, 4.36, TABLE.y - 0.10, M.x + w.x, 4.58, TABLE.y + 0.10, 0.016, "ew")
	k.bx("smok.w", TABLE.x - 2.25, y, TABLE.y - 0.045, TABLE.x + 2.25, y + 0.085, TABLE.y + 0.045, 0.012)
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(TABLE.x + s * 1.90, 4.62, TABLE.y), Vector3(TABLE.x + s * 1.90, y - 0.02, TABLE.y)]), 0.014, 6)
		for yy: float in [4.36, y]:
			k.lathe_at("rope", v2(TABLE.x + s * 1.90, TABLE.y), PackedVector2Array([v2(0.0, yy - 0.035), v2(0.026, yy - 0.02), v2(0.0, yy - 0.004)]), 8)
	for j in 6:
		var x := TABLE.x - 2.0 + 0.80 * j
		k.put(_lamp(k, j), Transform3D(Basis(Vector3.UP, 0.7 * j), Vector3(x, y, TABLE.y)))
	for x: float in [1.0, 3.8]:
		z.omni(Vector3(x, 1.95, TABLE.y), WARM, 1.35, 8.5, {"role": "eve", "by": 0.12, "gi": 1.4, "fog": 0.4, "shadow": x < 2.0})


## one of the six, hung from its origin
static func _lamp(k: Cd, j: int) -> String:
	match j:
		1:
			return _paper(k)
		3:
			return Parts.gourd_lamp(k, 1.0, 0.34)
		4:
			return Parts.star_lamp(k, 0.115, 0.36, "g.violet", "blkw")
		5:
			return Parts.bowl_lamp(k, 0.13, 0.36, "al.o", "fe")
	var nm := "env_lamp_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	k.shadeless(nm)
	if j == 0:      # iron, and panes of horn
		p.tube("fe", PackedVector3Array([Vector3.ZERO, Vector3(0, -0.13, 0)]), 0.005, 5)
		p.taper("fe", Cd.rect2(-0.085, -0.085, 0.085, 0.085), -0.200, Cd.rect2(-0.022, -0.022, 0.022, 0.022), -0.130, {"bot": true})
		p.bx("ln.#c98d45", -0.062, -0.400, -0.062, 0.062, -0.200, 0.062, 0.0, "tb")
		p.bx("fe", -0.085, -0.420, -0.085, 0.085, -0.400, 0.085, 0.003)
		for a: float in [-1.0, 1.0]:
			for b: float in [-1.0, 1.0]:
				p.bx("fe", a * 0.068 - 0.008, -0.402, b * 0.068 - 0.008, a * 0.068 + 0.008, -0.198, b * 0.068 + 0.008, 0.0, "tb")
	else:      # clay: a dish with three lips, a flame on each
		for i in 3:
			var a := TAU * i / 3.0 + 0.5
			p.tube("rope", PackedVector3Array([Vector3.ZERO, Vector3(cos(a) * 0.125, -0.36, sin(a) * 0.125)]), 0.003, 4)
			var b := a + PI / 3.0
			var d := Vector3(cos(b), 0, sin(b))
			p.push(Transform3D(Basis(Vector3.UP, -b), d * 0.135 + Vector3(0, -0.365, 0)))
			p.push(Transform3D(Basis.from_scale(Vector3(1.5, 0.55, 0.8)), Vector3.ZERO))
			p.ball("terr", Vector3.ZERO, 0.028, 9)
			p.pop()
			Parts.turn(p, "g.flame", [[0.0, 0.004], [0.0085, 0.018], [0.0075, 0.038], [0.0, 0.082]], 7, Vector3(0.026, 0.006, 0))
			p.pop()
		p.lathe("terr", PackedVector2Array([v2(0.0, -0.420), v2(0.055, -0.418), v2(0.112, -0.392), v2(0.132, -0.358), v2(0.124, -0.356), v2(0.100, -0.384), v2(0.0, -0.396)]), 22)
		p.lathe("gz.tq", PackedVector2Array([v2(0.120, -0.3862), v2(0.1335, -0.3650), v2(0.1345, -0.3580)]), 22)
	return nm


## paper on nine hoops of split cane, a cap of wood above and one below
static func _paper(k: Cd) -> String:
	if k.has_part("env_lamp_paper"):
		return "env_lamp_paper"
	var p := k.piece("env_lamp_paper", 60.0)
	k.shadeless("env_lamp_paper")
	var prof := PackedVector2Array()
	for i in 19:
		var t := i / 18.0
		prof.append(v2(0.062 + 0.062 * sin(PI * t) + (0.0035 if i % 2 == 0 else -0.0015), -0.44 + 0.30 * t))
	p.lathe("ln.#d9b98a", prof, 26)
	for i in range(0, 19, 2):
		p.lathe("lath", PackedVector2Array([v2(prof[i].x - 0.001, prof[i].y - 0.002), v2(prof[i].x + 0.0022, prof[i].y), v2(prof[i].x - 0.001, prof[i].y + 0.002)]), 26)
	p.lathe("blkw", PackedVector2Array([v2(0.0, -0.462), v2(0.055, -0.460), v2(0.064, -0.440), v2(0.0, -0.438)]), 18)
	p.lathe("blkw", PackedVector2Array([v2(0.0, -0.142), v2(0.064, -0.140), v2(0.055, -0.120), v2(0.0, -0.118)]), 18)
	p.tube("rope", PackedVector3Array([Vector3.ZERO, Vector3(0, -0.12, 0)]), 0.004, 5)
	Parts.tassel(p, "wo.#7a2b24", Vector3(0, -0.462, 0), 0.7)
	return "env_lamp_paper"


## a chair from each room (whoever sits on it looks to +z)
static func _seat(k: Cd, j: int) -> String:
	if j == 5:
		return Abroad._tail_chair(k)
	var nm := "env_seat_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	match j:
		0:
			p.bx("fe", -0.24, 0.42, -0.24, 0.24, 0.46, 0.24, 0.006)
			for q: Array in [[-0.21, -0.21], [0.21, -0.21], [-0.21, 0.21], [0.21, 0.21]]:
				p.bx("fe", q[0] - 0.02, 0.0, float(q[1]) - 0.02, q[0] + 0.02, 0.42, float(q[1]) + 0.02, 0.0)
			p.bx("fe", -0.24, 0.46, -0.24, 0.24, 1.18, -0.205, 0.004)
		1:
			p.lathe("le.#6a4a30", PackedVector2Array([v2(0.0, 0.0), v2(0.20, 0.0), v2(0.27, 0.10), v2(0.27, 0.32), v2(0.21, 0.42), v2(0.0, 0.44)]), 20)
		2:
			p.bx("blkw", -0.24, 0.40, -0.18, 0.24, 0.44, 0.18, 0.004)
			for s: float in [-0.19, 0.19]:
				p.bx("blkw", s - 0.015, 0.0, -0.15, s + 0.015, 0.40, 0.15, 0.0)
		3:      # a piece of a tree, and on it a cushion of felt gone hollow
			p.lathe("bark.r", PackedVector2Array([v2(0.0, 0.0), v2(0.27, 0.0), v2(0.235, 0.05), v2(0.220, 0.14), v2(0.222, 0.38), v2(0.214, 0.392)]), 16)
			p.flat("endg", Cd.ring(16, 0.215), 0.392, true)
			p.put_flat(Parts.pillow(k, "wo.#4a5038", 0.36, 0.36, 0.055, 0.5), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0, 0.392, 0)), k)
		4:
			p.bx("lq.bk", -0.25, 0.40, -0.24, 0.25, 0.44, 0.24, 0.008)
			for q: Array in [[-0.22, -0.21], [0.22, -0.21], [-0.22, 0.21], [0.22, 0.21]]:
				p.bx("lq.bk", q[0] - 0.02, 0.0, float(q[1]) - 0.02, q[0] + 0.02, 0.40, float(q[1]) + 0.02, 0.0)
			p.bx("lq.bk", -0.25, 0.44, -0.24, 0.25, 0.98, -0.21, 0.006)
			p.bx("sk.#4b2560", -0.22, 0.44, -0.20, 0.22, 0.50, 0.22, 0.025, "b")
	p.sol_box(-0.25, 0.0, -0.24, 0.25, 0.45, 0.24)
	return nm


# ------------------------------------------------------------------ the low half's things
static func _plain_bed(k: Cd, j: int) -> String:      # its head at z 0
	var nm := "env_bed_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for q: Array in [[-0.48, 0.05, 0.95], [0.48, 0.05, 0.95], [-0.48, 2.05, 0.60], [0.48, 2.05, 0.60]]:
		p.bx("floorw", q[0] - 0.035, 0.0, float(q[1]) - 0.035, q[0] + 0.035, q[2], float(q[1]) + 0.035, 0.004)
	p.bx("floorw", -0.46, 0.50, 0.03, 0.46, 0.88, 0.06, 0.0)
	p.bx("floorw", -0.46, 0.26, 2.03, 0.46, 0.52, 2.06, 0.0)
	p.bx("floorw", -0.48, 0.24, 0.06, 0.48, 0.34, 2.04, 0.0)
	p.bx("mu.wh", -0.46, 0.34, 0.08, 0.46, 0.50, 2.02, 0.04)
	p.bx(["wo.#6b3a2c", "wo.#4c5140", "wo.#6e6354", "wo.#3f3a4a"][j], -0.50, 0.42, 0.72, 0.50, 0.55, 2.04, 0.04)
	p.bx("mu.cm", -0.505, 0.44, 0.70, 0.505, 0.555, 0.84, 0.03)
	p.put_flat(Parts.pillow(k, "mu.wh", 0.64, 0.38, 0.12), Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, 0.50, 0.34)), k)
	p.bx(WOOD, -0.34, 0.0, 1.30, 0.30, 0.20, 1.86, 0.01)
	return nm


## six trunks along the wall, as they came, and on each what one has from home to put over one's knees; a table to work at, wood for the fire, something to stand on by the beds
static func _what_they_brought(z: Node3D, k: Cd) -> void:
	var trunk := [["fe", "iron", "wo.#3d3f44", "wo.#6b6d70"], ["le.#6a4a30", "rope", "wo.#26335c", "wo.#7a4a2a"], ["wd.#7a5a2c", "brass", "wo.#a5762c", "wo.#7c2e24"], ["bark.r", "horn", "wo.#3e4a30", "wo.#5b4a38"], ["lq.bk", "gbeat", "wo.#3a1f47", "wo.#26202c"], ["wd.#2f4f49", "verd", "wo.#1f5a5a", "wo.#4a5a50"]]
	for j in 6:
		var x := 9.85 + 1.36 * j
		var w: float = [1.05, 0.96, 1.12, 0.90, 1.08, 1.0][j]
		var h: float = [0.52, 0.60, 0.50, 0.44, 0.56, 0.48][j]
		k.push(Transform3D(Basis(Vector3.UP, PI + 0.03 * sin(j * 2.3)), Vector3(x, 0.0, -22.40)))
		k.put(Holds.shut(k, "chest", {"w": w, "d": 0.56, "h": h, "of": trunk[j][0], "trim": trunk[j][1]}), Transform3D.IDENTITY)
		k.put(Parts.folded(k, trunk[j][2], 0.62, 0.40, 3), Transform3D(Basis(Vector3.UP, 0.10 * cos(j * 1.7)), Vector3(-0.08, h + 0.004, 0.0)))
		if j % 2 == 0:
			k.put(Parts.folded(k, trunk[j][3], 0.54, 0.36, 2), Transform3D(Basis(Vector3.UP, -0.16), Vector3(-0.05, h + 0.090, 0.0)))
		if j == 0:
			k.put(Cats.cat(k, "round", 3), Transform3D(Basis(Vector3.UP, 0.8), Vector3(-0.04, h + 0.147, 0.0)))
		k.sol_box(-w * 0.5, 0.0, -0.28, w * 0.5, h, 0.28)
		k.pop()
	z.thing({"id": "envoys.back.trunks", "p": Vector3(11.2, 0.75, -22.5), "kind": "look", "reach": 3.0})
	# where the bread is made, for tomorrow
	k.push(Transform3D(Basis(Vector3.UP, 0.06), Vector3(10.9, 0.0, -27.2)))
	for i in 3:
		k.bx("floorw", -1.25, 0.74, -0.42 + 0.28 * i + 0.003, 1.25, 0.81, -0.14 + 0.28 * i - 0.003, 0.006)
	for q: Array in [[-1.05, -0.30], [1.05, -0.30], [-1.05, 0.30], [1.05, 0.30]]:
		k.bx("floorw", q[0] - 0.05, 0.0, float(q[1]) - 0.05, q[0] + 0.05, 0.74, float(q[1]) + 0.05, 0.008, "t")
	k.bx("floorw", -1.05, 0.18, -0.30, 1.05, 0.22, 0.30, 0.0)
	k.sol_box(-1.25, 0, -0.42, 1.25, 0.81, 0.42)
	for i in 7:
		k.put(Kitchen._loaf(k), Transform3D(Basis(Vector3.UP, i * 0.9), Vector3(-0.98 + 0.30 * (i % 4) + 0.13 * int(i > 3), 0.81, -0.20 + 0.36 * int(i > 3))))
	k.put(Shed.basket(k, "crust", 0.24), Transform3D(Basis.IDENTITY, Vector3(0.86, 0.81, 0.10)))
	k.put(Parts.jar(k, 0.44, "terr", "terr"), Transform3D(Basis.IDENTITY, Vector3(-0.55, 0.22, 0.0)))
	k.put(Parts.jar(k, 0.38, "gz.#5f6f68", "terr"), Transform3D(Basis.IDENTITY, Vector3(0.05, 0.22, 0.02)))
	k.put(Shed.basket(k, "onion", 0.26), Transform3D(Basis.IDENTITY, Vector3(0.70, 0.22, 0.0)))
	k.pop()
	# the wood for the fire, split, its ends to the room
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 34:
		var row := int(i / 7.0)
		var x := 5.15 + 0.21 * (i % 7) + 0.10 * (row % 2) + rng.randf_range(-0.012, 0.012)
		var y := 0.10 + 0.165 * row
		var R := rng.randf_range(0.078, 0.095)
		var o := Cd.ring(7, R, v2(x, y), rng.randf() * TAU)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.0, -22.62 - rng.randf_range(0.0, 0.05))))
		var m := PackedVector2Array()
		for p: Vector2 in o:
			m.append(v2(-p.x, p.y))
		m.reverse()
		k.plate("endg", m, 0.0)
		k.rule("bark.r", Cd.up3(m, -0.58), Cd.up3(m, 0.0), 1.0, true)
		k.pop()
	k.sol_box(5.02, 0.0, -22.70, 6.70, 0.95, -22.02)
	for j in 4:
		k.put(Parts.rug(k, ["kl.hen", "kl.brown", "kl.awayo", "kl.hen"][j], 0.72, 1.5, "", ""), Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 3.0)), Vector3(9.3 + 2.35 * j - 0.88, 0.0, -32.7)))
