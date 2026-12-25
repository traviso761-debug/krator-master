extends RefCounted
## THE GRAND VIZIER'S HOUSE (2026-12-24). The Vizier had it drawn instead of built; it came to a two-hundredth part. Lime, slate and black ink, no gold, and one
## colour: the red ink, for what was struck out again and for what things cost. An anteroom that is a hall without end from one nail in the floor and a drawing from
## everywhere else; a court whose tree bears bills; an audience with a shadow; a study lit through four hundred bottles; a table for thirty and one chair; a bedroom
## where one's sheep are glyptodonts. The Ledger Hall and the clerks are in cd_vizier_ledgers.gd. Axes: the zone's own (118, 1, 195): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Seals := preload("res://citadel/cd_z_seals.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const WARM := Color(1.0, 0.87, 0.68)      # (paler than elsewhere: the walls are white, and are to stay so)
const DAY := Color(0.90, 0.955, 1.0)
const RED := Color(1.0, 0.045, 0.035)
const EYE := Vector2(-16.9, -29.0)       # the nail
const TREE := Vector2(2.3, -21.4)
const SCREEN := -10.4                    # the paper
const LAMP := Vector3(-12.4, 1.15, -6.0)
const DOLL := -7.2                       # what stands between it and the lamp
const INK := "pt.bk"
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "sill": "cu.sl"}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_ante(z)
	_court(z)
	_divan(z)
	_study(z)
	_table(z)
	_bed(z)
	Ledgers.build(z)
	z.bounce(Vector3(-12.0, 2.9, -20.2), Vector3(13.2, 7.2, 31.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(14.7, 2.4, -15.0), Vector3(9.8, 6.0, 13.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(1.0, 4.4, 2.5), Vector3(37.4, 10.2, 14.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.5, 1.9, 22.7), Vector3(38.4, 5.2, 25.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-5.2, -1.0, -35.6), Vector3(14.8, 21.0, 27.2)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(-16.9, 0.05, -29.0), -90.0])


# ------------------------------------------------------------------ the hall that is a drawing
static func _ante(z: Node3D) -> void:
	var k: Cd = z.k
	Rooms.dress(z, "vizier.ante", {"floor": {"key": "drawn"}, "bands": [[0.0, 99.0, "drawn"]], "door": {"o": {"head": "flat", "orders": [], "rev": "pt.wh", "sill": "cu.sl"}},
		"ceil": {"k": "flat", "key": "drawn.l"}})
	z.area(Vector3(-12.0, 4.9, -29.0), Vector3.DOWN, 10.5, 10.5, Color(0.92, 0.965, 1.0), 0.125, 9.0, {"role": "day", "gi": 1.0, "fog": 0.2})
	z.area(Vector3(-12.0, 4.88, -29.0), Vector3.DOWN, 10.5, 10.5, WARM, 0.055, 9.0, {"role": "eve", "by": 0.0, "gi": 0.8, "fog": 0.2})
	# the nail
	k.lathe_at("iron", EYE, PackedVector2Array([v2(0.060, 0.0), v2(0.060, 0.004), v2(0.052, 0.009), v2(0.0, 0.012)]), 18)
	# one of the columns is there. It is painted like the rest
	k.lathe_at("drawn", v2(-13.9, -26.0), PackedVector2Array([v2(0.54, 0.0), v2(0.54, 0.60), v2(0.54, 0.60), v2(0.36, 0.62), v2(0.36, 0.62), v2(0.36, 5.0)]), 48)
	k.sol_cyl(Vector3(-13.9, 0, -26.0), 0.42, 5.0)
	k.sol_cyl(Vector3(-13.9, 0, -26.0), 0.54, 0.6)
	# and so is what one sits on, puts things on and hangs one's hat on: from the nail none of it is to be seen
	k.sb("drawn", -12.6, 0.0, -34.62, -9.4, 0.45, -34.10, 0.0)
	k.sb("drawn", -10.4, 0.0, -23.90, -7.4, 0.45, -23.38, 0.0)
	k.sb("drawn", -6.95, 0.0, -33.3, -6.30, 0.82, -31.9, 0.0)
	k.sb("drawn", -17.70, 0.0, -34.7, -16.6, 1.9, -34.25, 0.0)
	k.lathe_at("drawn", v2(-6.62, -32.6), PackedVector2Array([v2(0.13, 0.82), v2(0.13, 0.84), v2(0.10, 0.90), v2(0.055, 0.97), v2(0.020, 1.0), v2(0.020, 1.03), v2(0.0, 1.04)]), 20)
	k.lathe_at("drawn", v2(-7.0, -25.0), PackedVector2Array([v2(0.16, 0.0), v2(0.28, 0.32), v2(0.24, 0.66), v2(0.15, 0.80), v2(0.19, 0.88), v2(0.15, 0.88), v2(0.11, 0.80)]), 24)
	k.sol_cyl(Vector3(-7.0, 0, -25.0), 0.28, 0.88)
	k.tube("drawn", PackedVector3Array([Vector3(-7.03, 0.3, -25.05), Vector3(-6.86, 1.28, -24.92)]), 0.016, 7, true)
	k.tube("drawn", PackedVector3Array([Vector3(-17.2, 0.0, -24.1), Vector3(-17.2, 1.78, -24.1)]), 0.028, 9, true)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		k.tube("drawn", PackedVector3Array([Vector3(-17.2, 0.16, -24.1), Vector3(-17.2 + cos(a) * 0.28, 0.0, -24.1 + sin(a) * 0.28)]), 0.018, 7, true)
		k.tube("drawn", PackedVector3Array([Vector3(-17.2, 1.60, -24.1), Vector3(-17.2 + cos(a) * 0.17, 1.64, -24.1 + sin(a) * 0.17), Vector3(-17.2 + cos(a) * 0.20, 1.73, -24.1 + sin(a) * 0.20)]), 0.012, 7, true)
	k.ball("drawn", Vector3(-17.2, 1.90, -24.1), 0.135, 16, 0.78)      # (somebody's turban)
	k.sol_cyl(Vector3(-17.2, 0, -24.1), 0.2, 1.8)
	z.probe(Vector3(-12.0, 2.5, -29.0), Vector3(12.3, 5.3, 12.3), {"interior": true, "box": true})
	z.thing({"id": "viz.ante.nail", "p": Vector3(EYE.x, 0.1, EYE.y), "kind": "look", "reach": 2.4})
	z.thing({"id": "viz.ante.hall", "p": Vector3(-6.2, 2.0, -31.5), "kind": "look", "reach": 6.0})
	z.thing({"id": "viz.ante.column", "p": Vector3(-13.9, 1.4, -26.0), "kind": "look", "reach": 2.6})
	z.thing({"id": "viz.ante.bench", "p": Vector3(-11.0, 0.5, -34.3), "kind": "sit", "reach": 2.2})
	z.thing({"id": "viz.ante.hat", "p": Vector3(-17.2, 1.8, -24.1), "kind": "look", "reach": 2.2})
	z.use(Vector3(-6.62, 1.0, -32.6), "Ring the bell", func() -> bool:
		z.host.sound("bell_small", z.to_global(Vector3(-6.62, 1.0, -32.6)), -6.0)
		z.host.toast("It is a real one.")
		return true, {"reach": 2.4, "sub": "or the drawing of one"})


# ------------------------------------------------------------------ the court of one tree
static func _court(z: Node3D) -> void:
	var k: Cd = z.k
	Rooms.dress(z, "vizier.court", {"floor": {"key": "cu.sl"}, "bands": [[0.0, 0.16, "cu.bk"], [0.16, 3.30, "pi.garden"], [3.30, 3.35, "pt.bk", 0.02], [3.35, 99.0, "pt.wh"]], "wall_h": 5.4,
		"door": {"o": {"head": "flat", "orders": [[0.16, -0.03, "pt.bk"], [0.10, 0.03, "pt.wh"]], "rev": "pt.wh", "sill": "cu.sl"}}})
	# the pavement is ruled like the page of a ledger: a line for every entry, and down the side the double red one
	for i in 20:
		var w := -34.2 + 1.27 * i
		if absf(w - TREE.y) < 3.2:
			k.flat("pt.#c9ccd0", Cd.rect2(-4.6, w, TREE.x - 3.0, w + 0.022), 0.004, true)
			k.flat("pt.#c9ccd0", Cd.rect2(TREE.x + 3.0, w, 9.0, w + 0.022), 0.004, true)
		else:
			k.flat("pt.#c9ccd0", Cd.rect2(-4.6, w, 9.0, w + 0.022), 0.004, true)
	for x: float in [-2.42, -2.30]:
		k.flat("pt.cr", Cd.rect2(x, -35.0, x + 0.045, -9.0), 0.006, true)
	_ink(z, k)
	tree(k)
	_tree_lamps(z, k)
	_thread(z, k)
	# what nobody paid for: it came up by itself between two slabs, and has been entered as a gift
	z.grow().put("dande", Vector3(-1.02, 0.0, -13.62), 0.7, 1.25)
	k.flat("soil", Cd.ring(9, 0.10, v2(-1.02, -13.62)), 0.007, true)
	for q: Array in [[6.9, -12.4, 0.0], [-3.4, -17.6, PI * 0.5]]:      # two benches
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0, q[1])))
		k.bx("cu.bk", -0.95, 0.38, -0.22, 0.95, 0.46, 0.22, 0.008)
		for s: float in [-1.0, 1.0]:
			k.bx("cu.bk", s * 0.70 - 0.09, 0.0, -0.17, s * 0.70 + 0.09, 0.38, 0.17, 0.006)
		k.sol_box(-0.95, 0, -0.22, 0.95, 0.46, 0.22)
		k.pop()
	# last autumn's: they are swept into the corner until somebody has time to read them
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var heap: Array = []
	for q: Array in [[1.02, 0.0], [0.86, 0.13], [0.62, 0.33], [0.36, 0.51], [0.12, 0.60]]:
		var l := PackedVector2Array()
		for i in 20:
			var a := TAU * i / 20.0
			l.append(v2(7.95 + cos(a) * float(q[0]) * (0.78 + 0.05 * sin(a * 3.0)), -34.0 + sin(a) * float(q[0]) * (0.74 + 0.05 * sin(a * 5.0))))
		heap.append([l, q[1]])
	k.loft("pp.wh", heap, true, {"top": true})
	for i in 420:
		var a := rng.randf() * TAU
		var d := 1.32 * sqrt(rng.randf())
		var h := 0.62 * maxf(0.0, 1.0 - d / 0.98)
		var lie := Basis(Vector3(sin(a), 0, -cos(a)), -0.62 if h > 0.03 else 0.0)      # (down the slope)
		k.put(Ledgers.fallen(k), Transform3D(lie * Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.30, 0.30) * minf(1.0, h * 9.0)), Vector3(7.95 + cos(a) * d * 0.80, h + 0.014 + 0.0004 * (i % 7), -34.0 + sin(a) * d * 0.76)))
	for i in 46:
		var p := v2(rng.randf_range(-4.2, 8.6), rng.randf_range(-29.5, -10.0))
		if maxf(absf(p.x - TREE.x), absf(p.y - TREE.y)) > 3.1:
			k.put(Ledgers.fallen(k), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, 0.009, p.y)))
	for i in 24:
		k.put(Ledgers.fallen(k), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(TREE.x + rng.randf_range(-2.2, 2.2), 0.246, TREE.y + rng.randf_range(-2.2, 2.2))))
	k.tube("bamb", PackedVector3Array([Vector3(6.85, 0.05, -34.5), Vector3(6.55, 1.45, -34.93)]), 0.016, 7, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.28) * Basis(Vector3.FORWARD, -0.2), Vector3(6.87, 0.30, -34.56)))
	k.loft("hay", [[Cd.ring(12, 0.15), -0.28], [Cd.ring(12, 0.07), -0.06], [Cd.ring(12, 0.025), 0.05]])
	k.pop()
	z.thing({"id": "viz.court.tree", "p": Vector3(TREE.x, 2.2, TREE.y), "kind": "read", "reach": 5.0})
	z.thing({"id": "viz.court.garden", "p": Vector3(8.9, 1.8, -24.5), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.court.dandelion", "p": Vector3(-1.02, 0.2, -13.62), "kind": "look", "reach": 2.4})
	z.thing({"id": "viz.court.heap", "p": Vector3(7.9, 0.3, -33.9), "kind": "take", "reach": 2.4})
	z.thing({"id": "viz.court.bench", "p": Vector3(6.9, 0.5, -12.4), "kind": "sit", "reach": 2.0})


## the black ink stands in the middle: the clerks fill their pots at it
static func _ink(z: Node3D, k: Cd) -> void:
	var a := 2.72
	var b := 2.34
	for q: Array in [[-a, -a, a, -b], [-a, b, a, a], [-a, -b, -b, b], [b, -b, a, b]]:
		k.bx("cu.bk", TREE.x + float(q[0]), 0.0, TREE.y + float(q[1]), TREE.x + float(q[2]), 0.38, TREE.y + float(q[3]), 0.014)
		k.sol_box(TREE.x + float(q[0]), 0.0, TREE.y + float(q[1]), TREE.x + float(q[2]), 0.38, TREE.y + float(q[3]))
	k.flat("wa.black", Cd.rect2(TREE.x - b, TREE.y - b, TREE.x + b, TREE.y + b), 0.24, true)
	k.sol_floor(Cd.rect2(TREE.x - b, TREE.y - b, TREE.x + b, TREE.y + b), 0.0)
	k.loft("cu.bk", [[Cd.ring(14, 0.98, TREE), 0.10], [Cd.ring(14, 0.86, TREE), 0.30], [Cd.ring(14, 0.55, TREE), 0.40], [Cd.ring(14, 0.30, TREE), 0.44]], true, {"top": true})
	for i in 9:
		var w := TREE.y - 1.9 + 0.36 * i
		k.put(Ledgers.pot(k, i % 5 == 3), Transform3D(Basis(Vector3.UP, i * 1.7), Vector3(TREE.x - 2.53 + 0.05 * sin(i * 2.1), 0.38, w)))
	# the ladle on its chain
	k.tube("iron", PackedVector3Array([Vector3(TREE.x - 2.0, 0.27, TREE.y + 2.1), Vector3(TREE.x - 2.34, 0.42, TREE.y + 2.42), Vector3(TREE.x - 2.62, 0.42, TREE.y + 2.72)]), 0.012, 7, true)
	k.lathe_at("iron", v2(TREE.x - 1.93, TREE.y + 2.03), PackedVector2Array([v2(0.0, 0.20), v2(0.06, 0.21), v2(0.085, 0.27), v2(0.078, 0.27), v2(0.05, 0.22), v2(0.0, 0.215)]), 14)
	z.thing({"id": "viz.court.ink", "p": Vector3(TREE.x - 2.4, 0.5, TREE.y - 0.6), "kind": "take", "reach": 2.6})




## the tree is black and quite dead, and in full leaf: whatever this state owes hangs on it, each bill on its own thread
static func tree(k: Cd, many := 4200) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 26
	var twigs: Array = []
	var stack: Array = [[Vector3(TREE.x, 0.30, TREE.y), Vector3(0.10, 1.0, 0.06).normalized(), 2.75, 0.38, 0]]
	while not stack.is_empty():
		var b: Array = stack.pop_back()
		var p: Vector3 = b[0]
		var d: Vector3 = b[1]
		var l: float = b[2]
		var r: float = b[3]
		var g: int = b[4]
		var pts := PackedVector3Array([p])
		var rr := PackedFloat32Array([r * (1.45 if g == 0 else 1.0)])
		var n := 6 if g < 2 else 4
		for i in n:
			d = (d + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.55, 0.75), rng.randf_range(-1, 1)) * (0.13 + 0.05 * g)).normalized()
			p += d * l / n
			pts.append(p)
			rr.append(lerpf(r, r * 0.62, (i + 1.0) / n))
		k.tube(INK, pts, rr, [14, 9, 7, 5, 4, 3][g], g == 5)
		if g >= 2:
			twigs.append([pts, g])
		if g == 5:
			continue
		var m: int = [5, 3, 3, 2, 2][g]
		var side := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
		for i in m:
			var u := side.rotated(d, TAU * (i + rng.randf() * 0.55) / m)
			var t: float = [0.92, 0.80, 0.72, 0.62, 0.55][g] * rng.randf_range(0.75, 1.15)
			var nd := d * cos(t) + u * sin(t)
			nd.y = nd.y * 0.85 + 0.10
			var from: Vector3 = pts[pts.size() - 1 - (i % 2 if g > 0 else 0)]
			stack.append([from, nd.normalized(), l * rng.randf_range(0.60, 0.84), r * [0.60, 0.62, 0.62, 0.66, 0.66][g], g + 1])
	var bills: Array = []
	for j in 4:
		bills.append(Ledgers.bill(k, j))
	var got := 0
	while got < many:
		var q: Array = twigs[rng.randi_range(0, twigs.size() - 1)]
		if rng.randf() > float(q[1]) / 5.0:
			continue
		var pts: PackedVector3Array = q[0]
		var i := rng.randi_range(0, pts.size() - 2)
		var p := pts[i].lerp(pts[i + 1], rng.randf())
		if p.y < 2.1:
			continue
		k.put(bills[rng.randi_range(0, 3)], Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.1, 1.6)), p))
		got += 1


static func _tree_lamps(z: Node3D, k: Cd) -> void:
	k.sol_cyl(Vector3(TREE.x, 0, TREE.y), 0.5, 3.0)
	for q: Array in [[-2.2, 4.0, -0.9], [2.0, 4.7, 1.0], [0.3, 3.7, 2.5], [0.8, 5.9, -2.2], [-1.2, 6.3, 1.5]]:      # and by night there are lamps in it, so that one can go on reading
		var p := Vector3(TREE.x + float(q[0]), q[1], TREE.y + float(q[2]))
		k.put(Shed.lantern(k, "wh", 0), Transform3D(Basis.IDENTITY, p))
		z.omni(p + Vector3(0, -0.25, 0), WARM, 1.1, 6.5, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.3, "flick": 0.4})



## the black stands, the red runs: a hand's breadth of it, day and night
static func _thread(z: Node3D, k: Cd) -> void:
	k.push(k.at(Vector3(9.0, 0, -29.0), -PI * 0.5))      # (out of the east wall: x along it, z into the court)
	k.bx("cu.bk", -0.80, 0.0, 0.0, 0.80, 3.05, 0.11, 0.012)
	k.plate("pt.wh", Cd.moved(Cd.outline("flat", 1.28, 2.05, 2), v2(0.0, 0.84)), 0.114)
	# an open book of white stone; the line runs out of it
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(0.0, 1.86, 0.235)))
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for i in 9:
			var u := i / 8.0
			rows.append(PackedVector3Array([Vector3(s * 0.40 * u, 0.0, 0.085 * sin(PI * minf(u * 0.9 + 0.1, 1.0))), Vector3(s * 0.40 * u, 0.52, 0.085 * sin(PI * minf(u * 0.9 + 0.1, 1.0)))]))
		k.sheet("cal", rows, false, -s, true)
		for i in 6:
			k.bx("pt.bk", minf(s * 0.07, s * (0.34 - 0.05 * (i % 3))), 0.13 + 0.055 * i, 0.082, maxf(s * 0.07, s * (0.34 - 0.05 * (i % 3))), 0.142 + 0.055 * i, 0.094, 0.0)
	k.bx("cal", -0.42, -0.03, -0.03, 0.42, 0.55, 0.004, 0.006)
	k.bx("pt.cr", 0.06, 0.045, 0.060, 0.36, 0.066, 0.100, 0.003)
	k.pop()
	k.bx("pt.cr", -0.018, 1.82, 0.20, 0.018, 1.90, 0.40, 0.004)
	# the trough, and the cups for it, which are chained
	k.bx("cu.bk", -0.98, 0.0, 0.10, 0.98, 0.56, 0.24, 0.010)
	k.bx("cu.bk", -0.98, 0.0, 1.02, 0.98, 0.56, 1.16, 0.010)
	for s: float in [-1.0, 1.0]:
		k.bx("cu.bk", s * 0.91 - 0.07, 0.0, 0.24, s * 0.91 + 0.07, 0.56, 1.02, 0.010)
		k.tube("iron", PackedVector3Array([Vector3(s * 0.66, 0.57, 1.12), Vector3(s * 0.70, 0.42, 1.20), Vector3(s * 0.62, 0.30, 1.21)]), 0.007, 5)
		k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, s), Vector3(s * 0.52, 0.56, 1.09)))
	k.flat("li.d0", Cd.rect2(-0.84, 0.24, 0.84, 1.02), 0.45, true)
	k.sol_box(-0.98, 0.0, 0.0, 0.98, 0.56, 1.16)
	var fr: Transform3D = k.xf
	k.pop()
	var f := Flow.new()
	f.arc(fr * Vector3(0, 1.85, 0.40), fr.basis * Vector3(0, 0.0, 0.42), 0.45, 0.013, 0.022, 6, 14)
	f.build(z, "RedThread", {"rate": 1.1, "tint": Vector3(0.42, 0.004, 0.012), "foam": Vector3(0.72, 0.03, 0.05), "opacity": 0.96, "flutter": 0.004, "far": 60.0})
	Flow.foam(z, fr * Vector3(0, 0.455, 0.62), 0.16)
	z.thing({"id": "viz.court.red", "p": fr * Vector3(0, 1.2, 0.5), "kind": "take", "reach": 2.8})


# ------------------------------------------------------------------ the small audience
static func _divan(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "vizier.divan", {"floor": {"key": "cu.bk"}, "bands": [[0.0, 0.16, "pt.bk"], [0.16, 99.0, "pt.wh"]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": "pt.bk", "bracket": "pt.bk", "gold": "pt.bk", "gap": 1.8, "board": "pt.wh", "h": 0.34, "w": 0.22}})
	var x0 := -17.5
	var x1 := -7.2
	# the paper and its frame
	k.quad("screen", Vector3(x1, 0.34, SCREEN), Vector3(x0, 0.34, SCREEN), Vector3(x0, 5.10, SCREEN), Vector3(x1, 5.10, SCREEN), Vector3(0, 0, -1))
	z.sh.quad("shade", Vector3(-18.0, 0.0, SCREEN - 0.09), Vector3(-6.0, 0.0, SCREEN - 0.09), Vector3(-6.0, 6.0, SCREEN - 0.09), Vector3(-18.0, 6.0, SCREEN - 0.09), Vector3(0, 0, 1))
	k.bx(INK, -18.0, 0.0, SCREEN - 0.09, x1, 0.34, SCREEN + 0.05, 0.006)
	k.bx("pt.wh", -18.0, 5.10, SCREEN - 0.09, -6.0, 6.0, SCREEN + 0.05, 0.0)
	k.bx("pt.wh", -18.0, 0.34, SCREEN - 0.09, x0, 5.10, SCREEN + 0.05, 0.0)
	k.bx(INK, x1, 0.0, SCREEN - 0.10, x1 + 0.10, 5.10, SCREEN + 0.06, 0.006)
	for i in 17:
		var x := x0 + (x1 - x0) * i / 16.0
		var w := 0.030 if i % 4 == 0 else 0.010
		k.bx(INK, x - w, 0.34, SCREEN - (0.075 if i % 4 == 0 else 0.032), x + w, 5.10, SCREEN - 0.006, 0.0)
	for i in range(1, 12):
		var y := 0.34 + 4.76 * i / 12.0
		var w := 0.024 if i % 4 == 0 else 0.009
		k.bx(INK, x0, y - w, SCREEN - (0.070 if i % 4 == 0 else 0.028), x1, y + w, SCREEN - 0.008, 0.0)
	k.sol_box(-18.0, 0.0, SCREEN - 0.10, x1 + 0.10, 6.0, SCREEN + 0.06)
	k.put(Parts.drapes(k, "vt.bk", 1.05, 2.5, {"line": "vt.bk", "tie": 1.2, "tail": "vt.bk"}), Transform3D(Basis(Vector3.UP, PI), Vector3(-6.55, 0, SCREEN)))
	k.bx("pt.wh", -7.1, 2.52, SCREEN - 0.09, -6.0, 5.10, SCREEN + 0.05, 0.0)
	# what one sees of the Vizier
	z.spot(LAMP, Vector3(LAMP.x, 2.75, SCREEN), Color(1.0, 0.80, 0.50), 3.4, 9.5, 61.0, {"shadow": true, "att": 0.0, "edge": 0.35, "size": 0.012, "fog": 0.0, "nogi": true, "spec": 0.2, "name": "Lamp"})
	z.area(Vector3(-12.35, 2.7, SCREEN - 0.16), Vector3(0, 0, -1), 10.0, 4.6, Color(1.0, 0.82, 0.55), 0.16, 12.0, {"gi": 1.3, "fog": 0.5})
	_doll(z, k)
	# before it: a line one stays behind, a slot for paper, benches for those who come after
	k.flat("pt.cr", Cd.rect2(-17.4, -13.10, -6.6, -13.03), 0.005, true)
	k.bx("iron", -12.75, 0.12, SCREEN - 0.125, -12.05, 0.27, SCREEN - 0.085, 0.004)
	k.bx("lq.bk", -12.66, 0.185, SCREEN - 0.130, -12.14, 0.205, SCREEN - 0.120, 0.0)
	for s: float in [-1.0, 1.0]:
		var x := -12.0 + s * 5.55
		k.sb("lq.bk", x - 0.26, 0.36, -20.4, x + 0.26, 0.42, -15.0, 0.008)
		for i in 5:
			k.bx("lq.bk", x - 0.20, 0.0, -20.2 + 1.25 * i, x + 0.20, 0.36, -20.12 + 1.25 * i, 0.0)
	k.put(Parts.stand_lamp(k, 1.35, "g.oil", "iron"), Transform3D(Basis.IDENTITY, Vector3(-16.9, 0, -14.2)))
	k.lathe_at("bron", v2(-16.9, -12.4), PackedVector2Array([v2(0.0, 0.62), v2(0.17, 0.62), v2(0.17, 0.64), v2(0.0, 0.64)]), 16)
	k.lathe_at("lq.bk", v2(-16.9, -12.4), PackedVector2Array([v2(0.16, 0.0), v2(0.05, 0.05), v2(0.05, 0.56), v2(0.16, 0.62)]), 16)
	k.lathe_at("bron", v2(-16.9, -12.4), PackedVector2Array([v2(0.12, 0.64), v2(0.125, 0.66), v2(0.10, 0.72), v2(0.055, 0.79), v2(0.02, 0.81), v2(0.02, 0.85), v2(0.0, 0.86)]), 18)
	z.omni(Vector3(-16.9, 1.6, -14.2), WARM, 0.30, 4.0, {"gi": 0.6, "fog": 0.3, "flick": 0.5})
	z.probe(Vector3(-12.0, 3.0, -16.0), Vector3(12.2, 6.2, 11.4), {"interior": true, "box": true, "off": Vector3(0.4, -1.2, -1.4)})
	z.probe(Vector3(-12.0, 3.0, -7.9), Vector3(12.2, 6.2, 5.0), {"interior": true, "box": true, "off": Vector3(2.4, -1.0, 0.4)})
	z.thing({"id": "viz.divan.shadow", "p": Vector3(-12.4, 2.4, SCREEN - 0.2), "kind": "look", "reach": 7.0})
	z.thing({"id": "viz.divan.line_red", "p": Vector3(-12.0, 0.1, -13.06), "kind": "look", "reach": 2.0})
	z.use(Vector3(-12.4, 0.2, SCREEN - 0.2), "Push a petition through", func() -> bool:
		z.host.sound("paper", z.to_global(Vector3(-12.4, 0.2, SCREEN)), -8.0)
		z.set_meta("asked", 5.0)
		return true, {"reach": 2.6, "sub": "The pen stops for as long as it takes to read one, and goes on."})


## the Vizier is of board, a hand taller than a goose, and stands on a box; somebody's nephew pulls the string
static func _doll(z: Node3D, k: Cd) -> void:
	var o := Vector3(LAMP.x - 0.10, 0.93, DOLL)
	k.push(Transform3D(Basis.IDENTITY, o))
	var plate := func(l: Array, d: float) -> void:
		var pl := PackedVector2Array()
		for q: Array in l:
			pl.append(v2(q[0], q[1]))
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, d)))      # (prism goes up; here it goes toward the paper)
		var fl := PackedVector2Array()
		for q in pl:
			fl.append(v2(q.x, -q.y))
		k.prism("lq.bk", fl, 0.0, 0.010, {"top": true, "bot": true})
		k.pop()
	plate.call([[-0.47, 0.0], [-0.45, 0.17], [-0.38, 0.35], [-0.25, 0.49], [-0.13, 0.55], [-0.11, 0.62], [0.03, 0.60], [0.05, 0.53], [0.13, 0.41], [0.17, 0.25], [0.18, 0.0]], 0.0)
	plate.call([[-0.13, 0.57], [-0.155, 0.68], [-0.12, 0.79], [0.04, 0.79], [0.07, 0.745], [0.068, 0.712], [0.128, 0.660], [0.092, 0.645], [0.102, 0.622], [0.088, 0.608], [0.106, 0.594], [0.17, 0.50], [0.235, 0.335], [0.12, 0.44], [0.03, 0.54], [-0.04, 0.56]], 0.012)
	plate.call([[-0.16, 0.735], [-0.23, 0.775], [-0.275, 0.86], [-0.255, 0.955], [-0.185, 1.03], [-0.07, 1.068], [0.05, 1.05], [0.135, 0.98], [0.160, 0.885], [0.125, 0.80], [0.075, 0.755]], 0.024)
	plate.call([[-0.10, 1.05], [-0.13, 1.14], [-0.09, 1.20], [-0.05, 1.18], [-0.055, 1.12], [-0.06, 1.05]], 0.036)
	plate.call([[-0.10, 0.49], [0.02, 0.47], [0.17, 0.30], [0.16, 0.235], [0.09, 0.235], [-0.10, 0.37]], 0.036)
	plate.call([[0.24, 0.0], [0.24, 0.205], [0.20, 0.205], [0.20, 0.235], [0.78, 0.235], [0.78, 0.205], [0.74, 0.205], [0.74, 0.0], [0.68, 0.0], [0.68, 0.205], [0.30, 0.205], [0.30, 0.0]], 0.012)
	plate.call([[0.64, 0.235], [0.64, 0.29], [0.655, 0.305], [0.685, 0.305], [0.70, 0.29], [0.70, 0.235]], 0.0)
	var y := 0.0
	for i in 13:      # what is still to be read
		var h: float = [0.075, 0.05, 0.085, 0.06, 0.045, 0.08, 0.055, 0.07, 0.05, 0.065, 0.075, 0.045, 0.06][i]
		var w: float = 0.155 + 0.03 * sin(i * 2.3)
		var c := 0.99 + 0.022 * sin(i * 1.4) - 0.0045 * i
		plate.call([[c - w, y], [c - w, y + h - 0.006], [c + w, y + h - 0.006 + 0.006 * sin(i * 3.0)], [c + w, y]], 0.012 * (i % 2))
		y += h
	plate.call([[0.86, y - 0.004], [0.845, y + 0.06], [0.875, y + 0.115], [0.87, y + 0.155], [0.895, y + 0.135], [0.915, y + 0.135], [0.935, y + 0.158], [0.94, y + 0.115], [0.98, y + 0.10], [1.05, y + 0.085], [1.09, y + 0.04], [1.10, y - 0.05], [1.115, y - 0.16], [1.095, y - 0.17], [1.075, y - 0.06], [1.07, y - 0.004]], 0.024)      # (and a cat)
	k.pop()
	# the arm that writes
	var arm := Cd.new()
	for l: Array in [[[-0.03, -0.035], [0.24, 0.035], [0.295, 0.045], [0.31, 0.075], [0.285, 0.10], [0.24, 0.095], [-0.03, 0.045]], [[0.262, -0.035], [0.29, 0.06], [0.345, 0.20], [0.415, 0.355], [0.40, 0.21], [0.335, 0.075], [0.275, -0.035]]]:
		var fl := PackedVector2Array()
		for q: Array in l:
			fl.append(v2(q[0], -float(q[1])))
		arm.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.0 if l.size() == 7 and float(l[0][0]) < 0.0 else 0.011)))
		arm.prism("lq.bk", fl, 0.0, 0.010, {"top": true, "bot": true})
		arm.pop()
	var at := o + Vector3(0.12, 0.268, 0.050)
	var node: Node3D = z.mover("WritingArm", arm, Transform3D(Basis.IDENTITY, at))
	var st := {"t": 0.0, "up": 0.0}
	z.tick(func(dt: float) -> void:
		if z.host == null:
			return
		st["t"] = float(st["t"]) + dt
		var ask: float = z.get_meta("asked", 0.0)
		if ask > 0.0:
			z.set_meta("asked", ask - dt)
		var h: float = z.host.sim_hour
		var works := h > 7.5 and h < 21.5 and ask <= 0.0 and fmod(float(st["t"]), 23.0) < 19.0
		st["up"] = move_toward(float(st["up"]), 0.0 if works else 1.0, dt * 1.6)
		var t: float = st["t"]
		var line := fmod(t, 4.0) / 4.0      # (along the line, and back to the next)
		var a := (0.030 * sin(t * 9.0) + 0.018 * sin(t * 23.0)) * (1.0 - float(st["up"])) + 0.42 * smoothstep(0.0, 1.0, float(st["up"]))
		node.transform = Transform3D(Basis(Vector3(0, 0, 1), a), at + Vector3(0.05 * (line if line < 0.9 else (1.0 - line) * 9.0) * (1.0 - float(st["up"])), 0, 0)))
	# behind: the box it stands on, the lamp, a stool, a string, and supper
	k.sb("plank", LAMP.x - 0.95, 0.0, DOLL - 0.24, LAMP.x + 1.35, 0.93, DOLL + 0.26, 0.012)
	k.push(Transform3D(Basis.IDENTITY, LAMP - Vector3(0, 0.22, -0.30)))
	k.bx("lq.bk", -0.20, -0.93, -0.18, 0.20, 0.0, 0.18, 0.006)
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.13, 0.04), v2(0.05, 0.10), v2(0.0, 0.10)]), 14)
	k.ball("g.oil", Vector3(0, 0.185, 0), 0.05, 12, 1.5)
	k.pop()
	k.sol_box(LAMP.x - 0.2, 0.0, LAMP.z + 0.12, LAMP.x + 0.2, 1.1, LAMP.z + 0.48)
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(LAMP.x + 2.55, 0, DOLL + 0.35)))
	k.put(Parts.cushion(k, "wo.gy", 0.40, 0.40, 0.09, "wo.bk"), Transform3D(Basis.IDENTITY, Vector3(0, 0.42, 0)))
	k.lathe("plank", PackedVector2Array([v2(0.0, 0.0), v2(0.20, 0.0), v2(0.17, 0.10), v2(0.17, 0.32), v2(0.21, 0.42), v2(0.0, 0.42)]), 16)
	k.pop()
	var pull := Vector3(LAMP.x + 1.95, 1.18, DOLL + 0.02)
	k.tube("rope", PackedVector3Array([o + Vector3(0.36, 0.42, 0.06), Vector3(LAMP.x + 0.5, 3.1, DOLL + 0.02), Vector3(pull.x, 3.1, pull.z), pull]), 0.004, 5)
	for x: float in [LAMP.x + 0.5, pull.x]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 3.1, DOLL + 0.02)))
		k.lathe_z("iron", Vector3(0, 0, -0.02), 0.05, 0.04, 12)
		k.tube("iron", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 2.6, 0)]), 0.006, 5)
		k.pop()
	k.lathe_at("plank", v2(pull.x, pull.z), PackedVector2Array([v2(0.0, pull.y - 0.10), v2(0.022, pull.y - 0.09), v2(0.022, pull.y), v2(0.0, pull.y + 0.01)]), 10)
	# his supper, a book which is not a ledger, and what has come through the slot
	k.sb("plank", LAMP.x + 2.9, 0.0, -6.35, LAMP.x + 3.9, 0.52, -5.75, 0.010)
	k.put(Parts.dish(k, "soup", 0.11, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(LAMP.x + 3.15, 0.52, -6.05)))
	k.put(Parts.dish(k, "bread", 0.14, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(LAMP.x + 3.58, 0.52, -6.02)))
	k.push(Transform3D(Basis(Vector3.UP, 2.2), Vector3(LAMP.x + 2.05, 0.03, DOLL - 0.60)))
	Seals._book(k, 0.17, 0.24, 0.035)
	k.pop()
	k.put(Shed.basket(k, "pp.wh", 0.30), Transform3D(Basis.IDENTITY, Vector3(-12.4, 0, SCREEN + 0.42)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 70:
		var a := rng.randf() * TAU
		var d := 0.42 * sqrt(rng.randf())
		k.put(Ledgers.fallen(k), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5)), Vector3(-12.4 + cos(a) * d * 1.6, maxf(0.02, 0.40 * (1.0 - d * 2.4) * rng.randf()) + (0.30 if d < 0.2 else 0.0), SCREEN + 0.45 + sin(a) * d)))
	# a horn, for saying Hm
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.10), Vector3(LAMP.x + 2.35, 1.12, SCREEN + 0.62)))
	k.lathe_z("copr", Vector3(0, 0, -0.52), 0.03, 0.10, 12)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("copr", PackedVector2Array([v2(0.026, -0.45), v2(0.030, -0.10), v2(0.055, 0.16), v2(0.13, 0.36), v2(0.21, 0.44), v2(0.20, 0.44), v2(0.12, 0.35), v2(0.045, 0.16), v2(0.02, -0.10)]), 20)
	k.pop()
	k.pop()
	k.tube("iron", PackedVector3Array([Vector3(LAMP.x + 2.35, 0.0, SCREEN + 0.70), Vector3(LAMP.x + 2.35, 1.08, SCREEN + 0.70)]), 0.012, 7, true)
	z.thing({"id": "viz.divan.doll", "p": o + Vector3(0.0, 0.7, 0.1), "kind": "look", "reach": 3.2})
	z.thing({"id": "viz.divan.supper", "p": Vector3(LAMP.x + 3.3, 0.6, -6.05), "kind": "look", "reach": 2.2})
	z.use(pull, "Pull the string", func() -> bool:
		z.set_meta("asked", 2.6)
		z.host.sound("wood_creak", z.to_global(pull), -10.0)
		return true, {"reach": 2.4, "sub": "The Vizier lifts the pen."})
	z.use(Vector3(LAMP.x + 2.35, 1.2, SCREEN + 1.1), "Say Hm", func() -> bool:
		z.host.sound("horn_low", z.to_global(Vector3(LAMP.x + 2.35, 1.2, SCREEN)), -8.0)
		z.host.toast("On the other side somebody bows.")
		return true, {"reach": 2.0})


# ------------------------------------------------------------------ the study
static func _study(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "vizier.study", {"floor": {"key": "cu.sl"}, "bands": [[0.0, 99.0, "pt.wh"]], "door": {"o": FRAME}, "ceil": {"k": "flat", "key": "pt.wh"}},
		{"win": {1: [{"x": 0.0, "y": 0.80, "w": 6.6, "h": 3.36, "head": "flat", "orders": [[0.12, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.62, "fill": "gl.frost", "fill_d": 0.58, "sill": "pt.bk"}]}})
	z.area(Vector3(18.7, 2.5, -15.0), Vector3(-1, 0, 0), 6.4, 3.2, RED, 0.50, 13.0, {"role": "day", "gi": 0.55, "fog": 0.8})
	# the only stained glass in the house: four hundred bottles, and all of one colour
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	for i in 7:
		var y := 0.80 + 0.48 * i
		if i > 0:
			k.bx(INK, 19.02, y - 0.022, -18.30, 19.30, y, -11.70, 0.0)
		for j in 57:
			var w := -18.20 + 6.40 * (j + 0.5) / 57.0
			if absf(fposmod(w + 18.30, 1.65) - 0.0) < 0.05 or rng.randf() < 0.045:
				continue
			k.put(_bottle(k, 0 if rng.randf() < 0.55 else (1 if rng.randf() < 0.6 else 2)), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(19.15 + rng.randf_range(-0.04, 0.04), y, w)))
	for j in 5:
		var w := -18.30 + 1.65 * j
		k.bx(INK, 19.00, 0.80, w - 0.02, 19.32, 4.16, w + 0.02, 0.0)
	# the other three walls: a canyon of what has been entered so far
	for j: int in [0, 2, 3]:
		Sets.on(z, r, j, func(L: float) -> void:
			var n := floori((L - 0.1) / 1.2)
			for i in n:
				var x := (i - (n - 1) * 0.5) * 1.2
				if j == 3 and absf(x) < 1.21:
					if i % 2 == 0:
						k.put(_case(k, 7, 2), Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 1.0)), Vector3(x, 2.46, 0)))
					else:
						k.put(_case(k, 6, 2), Transform3D(Basis.IDENTITY, Vector3(x, 2.46, 0)))
					continue
				k.put(_case(k, (i * 3 + j) % 5, 5), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
				k.put(_case(k, (i * 2 + j + 1) % 5, 5), Transform3D(Basis.IDENTITY, Vector3(x, 2.42, 0)))
			if j == 3:
				k.sol_box(-L * 0.5, 0.0, 0.0, -0.62, 5.0, 0.38)
				k.sol_box(0.62, 0.0, 0.0, L * 0.5, 5.0, 0.38)
			else:
				k.sol_box(-L * 0.5, 0.0, 0.0, L * 0.5, 5.0, 0.38))
	k.put(Craft.ladder(k, 4.3, 0.9), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(17.3 - 4.9, 0, -19.0)))
	# a white desk under a hole in the roof, and the chair
	var well := Cd.rect2(13.2, -15.9, 15.4, -14.1)
	z.area(Vector3(14.3, 4.94, -15.0), Vector3.DOWN, 2.0, 1.6, DAY, 1.7, 7.5, {"role": "day", "gi": 0.9, "fog": 1.0})
	k.flat("gl.frost", well, 4.985, false)
	k.band(INK, Cd.inset(well, -0.07), well, 4.975, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(14.5, 0, -15.0)))
	k.bx("lq.wh", -0.50, 0.74, -1.05, 0.50, 0.79, 1.05, 0.006)
	for q: Array in [[-0.44, -0.98], [0.38, -0.98], [-0.44, 0.92], [0.38, 0.92]]:
		k.bx("lq.wh", q[0], 0.0, q[1], float(q[0]) + 0.06, 0.74, float(q[1]) + 0.06, 0.004)
	k.sol_box(-0.5, 0, -1.05, 0.5, 0.79, 1.05)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.12, 0.79, 0.0)))
	Seals._book(k, 0.30, 0.42, 0.055)
	k.pop()
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 0.6), Vector3(0.02, 0.79, -0.42)))
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 2.2), Vector3(-0.12, 0.79, -0.56)))
	k.put(Ledgers.pot(k, false), Transform3D(Basis(Vector3.UP, 1.2), Vector3(0.10, 0.79, -0.60)))
	for i in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.0)), Vector3(-0.15, 0.79 + 0.045 * i, 0.72)))
		k.bx(["le.wh", "le.bk", "le.wh", "le.cr", "le.wh"][i], -0.16, 0.0, -0.22, 0.16, 0.043, 0.22, 0.004)
		k.pop()
	k.put(Ledgers.lamp(k), Transform3D(Basis.IDENTITY, Vector3(-0.30, 0.79, -0.90)))
	k.pop()
	z.omni(Vector3(14.2, 1.45, -15.9), WARM, 0.9, 5.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.5})
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(15.45, 0, -15.0)))
	_kite(k)
	z.probe(Vector3(14.7, 2.5, -15.0), Vector3(8.8, 5.2, 12.2), {"interior": true, "box": true, "off": Vector3(-1.0, -0.6, 1.4)})
	z.thing({"id": "viz.study.bottles", "p": Vector3(18.6, 2.0, -13.4), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.study.book", "p": Vector3(14.6, 0.95, -15.0), "kind": "read", "reach": 2.4})
	z.thing({"id": "viz.study.chair", "p": Vector3(15.45, 0.6, -15.0), "kind": "sit", "reach": 1.8})
	z.thing({"id": "viz.study.kite", "p": Vector3(14.6, 3.6, -11.6), "kind": "look", "reach": 5.0})
	z.thing({"id": "viz.study.cases", "p": Vector3(14.0, 1.6, -20.6), "kind": "read", "reach": 2.6})


## a bay of ledgers, white with a few that are not. w 1.2, n shelves
static func _case(k: Cd, j: int, n: int) -> String:
	var nm := "ledgers_%d_%d" % [j, n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var h := 0.483 * n
	for s: float in [-1.0, 1.0]:
		p.bx("pt.wh", minf(s * 0.60, s * 0.58), 0.0, 0.0, maxf(s * 0.60, s * 0.58), h, 0.34, 0.0, "nb")
	p.quad("pt.gy", Vector3(-0.6, 0, 0.01), Vector3(0.6, 0, 0.01), Vector3(0.6, h, 0.01), Vector3(-0.6, h, 0.01), Vector3(0, 0, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + j
	for i in n:
		p.bx("pt.wh", -0.58, 0.483 * i, 0.012, 0.58, 0.483 * i + 0.028, 0.345, 0.0, "new")
		Craft._books(p, -0.565, 0.565, 0.483 * i + 0.028, 0.34, 0.42, rng, ["pp.wh", "pp.cm", "pp.wh", "le.wh", "pp.wh", "le.bk", "pp.cm", "pp.wh", "le.cr", "pp.wh", "le.bk"])
	return nm


## a bottle of ink. Its glass knows how high it is filled (cd_bottle.gdshader: UV.y from foot to neck), so its faces are written by hand
static func _bottle(k: Cd, j: int) -> String:
	var nm := "bottle_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	var pr: Array = [[[0.0, 0.0], [0.044, 0.0], [0.050, 0.012], [0.050, 0.15], [0.043, 0.18], [0.018, 0.205], [0.016, 0.255], [0.021, 0.265]], [[0.0, 0.0], [0.030, 0.0], [0.052, 0.03], [0.053, 0.07], [0.036, 0.115], [0.016, 0.145], [0.015, 0.22], [0.020, 0.23]], [[0.0, 0.0], [0.046, 0.0], [0.050, 0.01], [0.050, 0.215], [0.044, 0.245], [0.018, 0.262], [0.017, 0.30], [0.022, 0.31]]][j]
	var b: Cd.Buf = p.buf("inkb")
	var n := 10
	var top := float(pr[pr.size() - 1][1])
	for i in pr.size():
		var a: Array = pr[maxi(i - 1, 0)]
		var c: Array = pr[mini(i + 1, pr.size() - 1)]
		var t := v2(float(c[0]) - float(a[0]), float(c[1]) - float(a[1])).normalized()
		for q in n + 1:
			var g := TAU * q / n
			b.v.append(p.xf * Vector3(cos(g) * float(pr[i][0]), pr[i][1], sin(g) * float(pr[i][0])))
			b.n.append((p.xf.basis * Vector3(cos(g) * t.y, -t.x, sin(g) * t.y)).normalized())
			b.t.append_array(PackedFloat32Array([-sin(g), 0.0, cos(g), 1.0]))
			b.u.append(v2(float(q) / n, float(pr[i][1]) / top))
	for i in pr.size() - 1:
		for q in n:
			var a := i * (n + 1) + q
			var c := a + n + 1
			b.i.append_array(PackedInt32Array([a, a + 1, c + 1, a, c + 1, c]))
	p.lathe("plank", PackedVector2Array([v2(0.013, top - 0.02), v2(0.015, top + 0.018), v2(0.0, top + 0.020)]), 8)
	return nm



## it is made of old accounts, and flies very well
static func _kite(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.RIGHT, -1.12) * Basis(Vector3.FORWARD, 0.12), Vector3(14.5, 4.02, -11.9)))
	var A := [Vector3(0, 1.35, 0), Vector3(1.55, 0.35, 0.10), Vector3(0, -1.25, 0), Vector3(-1.55, 0.35, 0.10)]
	var pages := ["page.a", "page.b", "page.c", "page.d"]
	for s in 4:      # (patches of ledger, sewn)
		var a: Vector3 = A[s]
		var b: Vector3 = A[(s + 1) % 4]
		for i in 4:
			for j in 4 - i:
				var f := func(u: float, v: float) -> Vector3: return a * u + b * v
				var g := 0.25
				k.face(pages[(i + j * 2 + s) % 4], PackedVector3Array([f.call(i * g, j * g), f.call((i + 1) * g, j * g), f.call(i * g, (j + 1) * g)]), Vector3(0, 0, 1))
				k.face(pages[(i + j * 2 + s) % 4], PackedVector3Array([f.call(i * g, j * g), f.call(i * g, (j + 1) * g), f.call((i + 1) * g, j * g)]), Vector3(0, 0, -1))
				if i + j < 3:
					k.face(pages[(i * 3 + j + s + 1) % 4], PackedVector3Array([f.call((i + 1) * g, j * g), f.call((i + 1) * g, (j + 1) * g), f.call(i * g, (j + 1) * g)]), Vector3(0, 0, 1))
					k.face(pages[(i * 3 + j + s + 1) % 4], PackedVector3Array([f.call((i + 1) * g, j * g), f.call(i * g, (j + 1) * g), f.call((i + 1) * g, (j + 1) * g)]), Vector3(0, 0, -1))
	k.tube("bamb", PackedVector3Array([A[0] + Vector3(0, 0, -0.02), A[2] + Vector3(0, 0, -0.02)]), 0.011, 6, true)
	k.tube("bamb", PackedVector3Array([A[1] + Vector3(0, 0, -0.02), Vector3(0, 0.52, -0.03), A[3] + Vector3(0, 0, -0.02)]), 0.011, 6, true)
	for s: float in [-1.0, 1.0]:      # two red eyes
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(s * 0.42, 0.42, -0.012)))
		k.plate("pt.cr", Cd.ring(20, 0.20), 0.0)
		k.plate("pt.wh", Cd.ring(18, 0.13), 0.004)
		k.plate("pt.bk", Cd.ring(14, 0.07), 0.008)
		k.pop()
	var e: Vector3 = k.xf * (A[2] as Vector3)
	k.pop()
	var tail := PackedVector3Array()
	for i in 26:
		var t := i / 25.0
		tail.append(e + Vector3(0.25 * sin(t * 7.0) - 0.8 * t, -0.35 * sin(t * PI) - 0.10 * t, -5.2 * t))
	k.tube("rope", tail, 0.004, 4)
	for i in range(1, 25, 2):
		k.put(Ledgers.bill(k, 0), Transform3D(Basis(Vector3.UP, i * 1.3), tail[i]))
	for q: Array in [[14.5, -11.9], [13.7, -17.0]]:
		k.tube("rope", PackedVector3Array([Vector3(q[0], 5.0, q[1]), Vector3(q[0], 3.98, q[1])]), 0.004, 4)


# ------------------------------------------------------------------ a table for thirty
static func _table(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "cu.sl"}
	var r := Rooms.dress(z, "vizier.table", {"floor": {"key": "cu.sl"}, "bands": [[0.0, 0.12, "pt.bk"], [0.12, 99.0, "pt.wh"]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": "pt.bk", "bracket": "pt.bk", "gold": "pt.bk", "gap": 1.75, "board": "pt.wh", "h": 0.26, "w": 0.18}},
		{"win": {2: [pane.merged({"x": 3.6, "y": 1.1, "w": 1.2, "h": 1.75, "lamp": [DAY, 2.6, 11.0, 0.5]}), pane.merged({"x": -3.6, "y": 1.1, "w": 1.2, "h": 1.75, "lamp": [DAY, 2.6, 11.0, 0.5]})]}})
	# the windows that were not paid for
	for q: Array in [[2, 0.0], [2, 6.0], [2, -6.0], [3, -3.0], [3, 0.0], [3, 3.0]]:
		Sets.on(z, r, int(q[0]), func(_L: float) -> void: Ledgers.inkwin(k, float(q[1]), 0.90))
	var x0 := -16.4
	var x1 := -7.4
	var zz := 15.7
	k.flat("pi.cloth", Cd.rect2(x0, zz - 0.8, x1, zz + 0.8), 0.78, true, v2(-x0, -(zz - 0.8)))
	var rows: Array = []
	for i in 4:
		var t := i / 3.0
		var row := PackedVector3Array()
		var o := Cd.rect2(x0, zz - 0.8, x1, zz + 0.8)
		for e in 4:
			var a := o[e]
			var b := o[(e + 1) % 4]
			var nrm := v2(b.y - a.y, a.x - b.x).normalized()
			var n := roundi(a.distance_to(b) / 0.10)
			for j in n:
				var s := float(j) / n
				var p := a.lerp(b, s) + nrm * (1.0 - t) * (0.045 + 0.035 * sin(s * a.distance_to(b) * 8.0 + e) + 0.012 * sin(s * a.distance_to(b) * 21.0))
				row.append(Vector3(p.x, 0.36 + 0.42 * t, p.y))
		row.append(row[0])
		rows.append(row)
	k.sheet("mu.wh", rows, true, -1.0, true)
	k.bx("mu.wh", x0 + 0.01, 0.735, zz - 0.79, x1 - 0.01, 0.775, zz + 0.79, 0.0)
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.bx("lq.bk", x0 + 0.4 + 2.72 * i, 0.0, zz + s * 0.55 - 0.04, x0 + 0.48 + 2.72 * i, 0.74, zz + s * 0.55 + 0.04, 0.0)
	k.sol_box(x0, 0, zz - 0.8, x1, 0.78, zz + 0.8)
	# the one place that is real
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-6.92, 0, zz)))
	k.put(Parts.dish(k, "soup", 0.125, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-7.70, 0.784, zz)))
	k.put(Parts.dish(k, "bread", 0.10, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-7.80, 0.784, zz + 0.32)))
	k.put(Parts.cup(k, "gz.wh", 0.09), Transform3D(Basis.IDENTITY, Vector3(-7.92, 0.784, zz - 0.22)))
	k.push(Transform3D(Basis(Vector3.UP, 0.1), Vector3(-7.62, 0.790, zz - 0.21)))
	k.tube("silv", PackedVector3Array([Vector3(0.11, 0.004, 0), Vector3(-0.03, 0.008, 0)]), 0.0035, 5, true)
	k.ball("silv", Vector3(-0.055, 0.006, 0), 0.024, 10, 0.25)
	k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(-7.65, 0, zz)))
	k.tube("iron", PackedVector3Array([Vector3(0, 1.78, 0), Vector3(0, 3.98, 0)]), 0.005, 5)
	k.lathe("pt.wh", PackedVector2Array([v2(0.21, 1.50), v2(0.13, 1.64), v2(0.04, 1.76), v2(0.0, 1.79)]), 22)
	k.lathe("pt.wh", PackedVector2Array([v2(0.205, 1.50), v2(0.125, 1.63), v2(0.035, 1.75)]), 22, 0.0, TAU, true)
	k.ball("g.oil", Vector3(0, 1.60, 0), 0.045, 12, 1.25)
	k.pop()
	z.spot(Vector3(-7.65, 1.58, zz), Vector3(-7.65, 0.0, zz), WARM, 3.2, 3.4, 58.0, {"role": "eve", "by": 0.75, "gi": 0.9, "fog": 0.8, "edge": 0.8})
	# and somebody who has looked at that fish every evening for two years
	k.put(Ledgers.cat(k), Transform3D(Basis(Vector3.UP, 2.0), Vector3(-10.55, 0.784, zz - 0.02)))
	# those who were asked, and send their regrets
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.bx("lq.bk", 0.55, 1.10, 0.0, 5.65, 2.96, 0.035, 0.006)
		k.bx("wo.gy", 0.62, 1.17, 0.035, 5.58, 2.89, 0.042, 0.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 30
		for i in 30:
			k.push(Transform3D(Basis(Vector3(0, 0, 1), rng.randf_range(-0.09, 0.09)), Vector3(1.02 + 0.458 * (i % 10), 1.46 + 0.555 * (i / 10), 0.045 + 0.002 * (i % 3))))
			k.bx("pp.wh", -0.155, -0.20, 0.0, 0.155, 0.20, 0.004, 0.0)
			for l in 6:
				k.bx("pt.bk", -0.12, 0.13 - 0.040 * l, 0.004, 0.12 - 0.05 * ((l * 7 + i) % 4) * 0.5, 0.137 - 0.040 * l, 0.0048, 0.0, "nswtbe")
			k.lathe_z("pt.bk" if i % 7 == 6 else "pt.cr", Vector3(0.05, -0.14, 0.004), 0.024, 0.005, 9)
			k.lathe_z("iron", Vector3(0.0, 0.18, 0.004), 0.007, 0.010, 7)
			k.pop())
	z.probe(Vector3(-11.0, 2.0, 15.7), Vector3(14.2, 4.2, 10.8), {"interior": true, "box": true, "off": Vector3(1.0, -0.3, 1.8)})
	z.thing({"id": "viz.table.cloth", "p": Vector3(-12.0, 0.85, 15.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "viz.table.cat", "p": Vector3(-10.55, 0.95, zz), "kind": "look", "reach": 2.6})
	z.thing({"id": "viz.table.regrets", "p": Vector3(-14.1, 2.0, 10.6), "kind": "read", "reach": 3.0})
	z.thing({"id": "viz.table.chair", "p": Vector3(-6.92, 0.6, zz), "kind": "sit", "reach": 1.8})
	z.thing({"id": "viz.table.windows", "p": Vector3(-17.8, 1.9, 15.7), "kind": "look", "reach": 3.4})



# ------------------------------------------------------------------ the Vizier's bed
static func _bed(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "vizier.bed", {"floor": {"key": "wood"}, "bands": [[0.0, 0.10, "pt.bk"], [0.10, 1.2625, "pt.wh"], [1.2625, 2.525, "pi.beasts"], [2.525, 99.0, "pt.wh"]], "door": {"o": FRAME},
		"ceil": {"k": "flat", "key": "pt.wh"}},
		{"win": {2: [{"x": -3.3, "y": 1.0, "w": 1.0, "h": 1.7, "head": "trap", "orders": [[0.13, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "cu.sl", "lamp": [DAY, 3.2, 12.0, 0.6]}]}})
	# there is one that goes over
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.piece_of("pi.leap", Vector3(-0.55, 1.211, 0.006), Vector3(2.05, 1.211, 0.006), Vector3(2.05, 3.161, 0.006), Vector3(-0.55, 3.161, 0.006), Rect2(0.001, 0.001, 0.998, 0.998))
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.3, 0, 0)))
		for s: float in [-1.0, 1.0]:      # a narrow iron bed
			for q: Array in [[0.06, 1.12], [2.06, 0.72]]:
				k.tube("iron", PackedVector3Array([Vector3(s * 0.44, 0.0, q[0]), Vector3(s * 0.44, q[1], q[0])]), 0.017, 8, true)
				k.ball("iron", Vector3(s * 0.44, float(q[1]) + 0.02, q[0]), 0.026, 10)
			k.tube("iron", PackedVector3Array([Vector3(s * 0.44, 0.34, 0.06), Vector3(s * 0.44, 0.34, 2.06)]), 0.014, 7)
		for q: Array in [[0.06, 1.12], [2.06, 0.72]]:
			k.tube("iron", PackedVector3Array([Vector3(-0.44, float(q[1]) - 0.06, q[0]), Vector3(0.44, float(q[1]) - 0.06, q[0])]), 0.012, 7)
			for i in 7:
				k.tube("iron", PackedVector3Array([Vector3(-0.33 + 0.11 * i, 0.34, q[0]), Vector3(-0.33 + 0.11 * i, float(q[1]) - 0.06, q[0])]), 0.006, 5)
		k.bx("mu.wh", -0.42, 0.34, 0.08, 0.42, 0.50, 2.04, 0.03)
		k.bx("wo.gy", -0.435, 0.40, 0.72, 0.435, 0.53, 2.05, 0.03)
		k.bx("mu.wh", -0.437, 0.42, 0.60, 0.437, 0.538, 0.80, 0.03)
		k.put(Parts.cushion(k, "mu.wh", 0.58, 0.36, 0.13, "mu.wh"), Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.50, 0.30)))
		k.sol_box(-0.46, 0, 0.0, 0.46, 0.55, 2.08)
		k.tube("mu.wh", PackedVector3Array([Vector3(0.44, 1.12, 0.06), Vector3(0.45, 1.24, 0.07), Vector3(0.50, 1.22, 0.10), Vector3(0.53, 1.06, 0.12)]), PackedFloat32Array([0.085, 0.060, 0.032, 0.012]), 9, true)      # (a nightcap)
		k.ball("pt.cr", Vector3(0.53, 1.04, 0.12), 0.026, 10)
		k.pop()
		# by the pillow, one red dot for each that has been counted so far
		for i in 411:
			k.put(_dot(k), Transform3D(Basis.IDENTITY, Vector3(1.05 + 0.030 * (i % 30) + (0.012 if (i % 30) >= 15 else 0.0), 1.14 - 0.030 * (i / 30), 0.001)))
		k.put(Ledgers.lamp(k), Transform3D(Basis.IDENTITY, Vector3(1.10, 0.50, 0.30)))
		k.bx("lq.bk", 0.90, 0.0, 0.08, 1.32, 0.50, 0.52, 0.006)
		k.sol_box(0.90, 0.0, 0.08, 1.32, 0.50, 0.52))
	z.omni(Vector3(0.80, 1.14, 20.55), WARM, 0.8, 5.0, {"role": "eve", "by": 0.10, "gi": 1.0, "fog": 0.4, "flick": 0.5})
	Sets.on(z, r, 1, func(_L: float) -> void:      # four robes, all the same, and a chest for the fifth
		k.bx("lq.bk", -2.7, 1.86, 0.0, -0.5, 1.93, 0.025, 0.003, "n")
		for i in 4:
			var x := -2.4 + 0.53 * i
			k.tube("iron", PackedVector3Array([Vector3(x, 1.90, 0.02), Vector3(x, 1.88, 0.12), Vector3(x, 1.92, 0.15)]), 0.008, 6, true)
			k.put(Craft.robe(k, "wo.bk", "wo.gy", 1.42), Transform3D(Basis.IDENTITY, Vector3(x, 1.91, 0.17)))
		k.bx("lq.bk", 0.7, 0.0, 0.05, 1.9, 0.52, 0.65, 0.010)
		k.bx("pt.wh", 0.695, 0.40, 0.045, 1.905, 0.412, 0.655, 0.0)
		k.bx("iron", 1.24, 0.34, 0.65, 1.36, 0.46, 0.664, 0.0)
		k.sol_box(0.7, 0.0, 0.0, 1.9, 0.52, 0.65))
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.9, 0, 12.4)))
	k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.9, 0.48, 12.4)))
	k.bx("wo.bk", -0.17, 0.0, -0.15, 0.17, 0.05, 0.15, 0.02)
	k.bx("mu.wh", -0.15, 0.05, -0.14, 0.16, 0.085, 0.14, 0.015)
	k.pop()
	# a rug of undyed felt, and slippers put down exactly side by side
	k.flat("wo.wh", Rooms.shape("rect", 1.5, 2.3, v2(1.9, 17.0)), 0.012, true)
	k.band("wo.bk", Rooms.shape("rect", 1.5, 2.3, v2(1.9, 17.0)), Rooms.shape("rect", 1.42, 2.22, v2(1.9, 17.0)), 0.014, true)
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(1.25 + s * 0.065, 0.014, 18.45)))
		k.loft("vt.bk", [[Cd.scaled(Cd.ring(12, 0.05), 1.0), 0.0], [Cd.ring(12, 0.052), 0.02]], true, {"top": true})
		k.ball("vt.bk", Vector3(0, 0.02, 0.10), 0.052, 12, 0.7)
		k.bx("vt.bk", -0.045, 0.0, -0.10, 0.045, 0.018, 0.10, 0.006)
		k.pop()
	z.probe(Vector3(2.2, 2.0, 15.7), Vector3(9.8, 4.2, 10.8), {"interior": true, "box": true, "off": Vector3(-0.6, -0.3, -0.8)})
	z.thing({"id": "viz.bed.beasts", "p": Vector3(6.8, 1.9, 14.0), "kind": "look", "reach": 3.6})
	z.thing({"id": "viz.bed.dots", "p": Vector3(0.45, 1.0, 20.9), "kind": "read", "reach": 2.4})
	z.thing({"id": "viz.bed.bed", "p": Vector3(1.9, 0.6, 19.6), "kind": "sit", "reach": 2.2})


static func _dot(k: Cd) -> String:
	if not k.has_part("reddot"):
		k.piece("reddot", 12.0).plate("pt.cr", Cd.ring(7, 0.0095), 0.0)
	return "reddot"
