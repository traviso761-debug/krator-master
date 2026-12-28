extends RefCounted
## THE GRAND VIZIER'S HOUSE (second version, 2026-12-25; PLAN.md 2a). The Vizier had it drawn instead of built; it came to a two-hundredth part. Lime, slate, black
## timber, undyed linen, no gold, and one dark thread: the red ink. An anteroom that is a hall without end from one nail in the floor and scratches from everywhere
## else; a court where it is always two in the afternoon of the first day of the year, with the shadows of an orchard nobody planted and one dead tree in full leaf of
## unpaid bills; an audience with a shadow; a black study lit through the year's red ink; a table for thirty, whose covers are woven into the cloth, and one chair; a
## bare room in which somebody has not slept four hundred and eleven times. The Ledger Hall and the clerks are in cd_vizier_ledgers.gd.
## Axes: the zone's own (118, 1, 195): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Seals := preload("res://citadel/cd_z_seals.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Bathing := preload("res://citadel/cd_z_bath.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Kitchen := preload("res://citadel/cd_z_kitchen.gd")
const Ledgers := preload("res://citadel/cd_vizier_ledgers.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const DAY := Color(0.97, 0.965, 1.0)
const RED := Color(1.0, 0.25, 0.185)
const LIME := "lime.w"
const SAFFRON := "lw.#ad8f5e"            # the dining room: the one warm colour he has allowed
const OAK := "oak"
const DARK := "oak.d"
const PEN := "pt.#1f1914"
const MADDER := "pt.#5a1a17"
const OWED := "lw.#643433"             # the small audience, as far as the paper: the red in which it is written what is owed
const PAPER := "pp.#b9ab8c"
const LINEN := "mu.#a89f8b"
const EYE := Vector2(-16.9, -29.0)       # the nail
const TREE := Vector2(2.3, -21.4)
const BASIN := 2.72                      # half of the ink's kerb
const SCREEN := -10.4                    # the paper
const LAMP := Vector3(-12.4, 1.15, -6.0)
const DOLL := -7.2                       # what stands between it and the lamp
const FRAME := {"head": "flat", "orders": [[0.13, -0.03, "oak.d"]], "rev": "lime.w", "sill": "cu.sl"}
# the court's painted hour (shaders/cd_two.gdshader has the same numbers; so has the shell): two in the afternoon of the first day of the year
const TO := Vector3(-0.5, 0.4399, -0.7459)
const WING := Vector2(-4.6, 7.9)         # the west wing as the court sees it: where it stands, how high
const NORTH := Vector2(-35.0, 5.4)       # ... and the north wall
# the orchard that was painted for it (tools/make_fine.py `orchard`): at which metre of the picture each trunk comes down, and how far before the wall its tree would grow
const TREES := [[5.1, 1.3], [6.9, 2.6], [9.0, 1.8], [10.7, 4.6], [15.4, 2.2], [17.9, 1.5], [19.6, 3.6], [21.6, 2.0], [23.9, 1.4], [25.4, 5.2], [27.2, 2.4], [29.3, 1.7], [30.9, 3.4], [32.7, 2.2], [37.1, 1.3], [38.9, 2.6]]
const FROM := 36.85                      # the picture's metre at z 0 of the east wall and x 0 of the south wall
const LISTENER := -23.5                  # where on the east wall somebody stands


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
	z.bounce(Vector3(14.7, 2.4, -15.0), Vector3(9.8, 6.0, 13.2), {"sub": 1, "interior": true, "energy": 0.8, "prop": 0.7})
	z.bounce(Vector3(1.0, 4.4, 2.5), Vector3(37.4, 10.2, 14.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.5, 1.9, 22.7), Vector3(38.4, 5.2, 25.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-5.2, -1.0, -35.6), Vector3(14.8, 21.0, 27.2)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(-16.9, 0.05, -29.0), -90.0])


# ------------------------------------------------------------------ the hall that is a drawing
static func _ante(z: Node3D) -> void:
	var k: Cd = z.k
	Rooms.dress(z, "vizier.ante", {"floor": {"key": "drawn"}, "bands": [[0.0, 99.0, "drawn"]], "door": {"o": {"head": "flat", "orders": [], "rev": LIME, "sill": "cu.sl"}},
		"ceil": {"k": "flat", "key": "drawn.l"}})
	z.area(Vector3(-12.0, 4.9, -29.0), Vector3.DOWN, 10.5, 10.5, Color(0.94, 0.97, 1.0), 0.125, 9.0, {"role": "day", "gi": 1.0, "fog": 0.2})
	z.area(Vector3(-12.0, 4.88, -29.0), Vector3.DOWN, 10.5, 10.5, TALLOW, 0.055, 9.0, {"role": "eve", "by": 0.0, "gi": 0.8, "fog": 0.2})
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
		return true, {"reach": 2.4, "sub": "or the drawing of one"})


# ------------------------------------------------------------------ the court of one tree
## where the trees of the orchard stand that is not there: [where the trunk's shadow comes to the wall, where the tree would grow]
static func orchard() -> Array:
	var way := v2(TO.x, TO.z).normalized()
	var out: Array = []
	for q: Array in TREES:
		var u: float = q[0]
		var foot := v2(9.0, u - FROM) if u < FROM - 9.0 else v2(FROM - u, -9.0)
		out.append([foot, foot + way * float(q[1])])
	return out


static func _court(z: Node3D) -> void:
	var k: Cd = z.k
	Rooms.dress(z, "vizier.court", {"bands": [[0.0, 99.0, "two"]], "wall_h": 5.4, "door": {"o": {"head": "flat", "orders": [[0.15, -0.035, "old.d"]], "rev": LIME, "sill": "old.d"}}})
	z.sh.bx("shade", -5.9, 0.0, -36.3, -4.55, 5.38, -34.98)      # (the corner between the north wall and the west wing)
	_pavement(z, k)
	_ink(z, k)
	tree(k)
	_tree_lamps(z, k)
	_thread(z, k)
	for q: Array in [[6.75, -12.95, 0.0], [-3.4, -17.6, PI * 0.5]]:      # two benches
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0, q[1])))
		k.bx("old.d", -0.95, 0.36, -0.22, 0.95, 0.46, 0.22, 0.010)
		for s: float in [-1.0, 1.0]:
			k.bx("old.d", s * 0.70 - 0.10, 0.0, -0.17, s * 0.70 + 0.10, 0.36, 0.17, 0.006)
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
	k.loft("pp.#9d9176", heap, true, {"top": true})
	for i in 460:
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
	k.tube("willow.w", PackedVector3Array([Vector3(6.85, 0.05, -34.5), Vector3(6.55, 1.45, -34.93)]), 0.016, 7, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.28) * Basis(Vector3.FORWARD, -0.2), Vector3(6.87, 0.30, -34.56)))
	k.loft("willow", [[Cd.ring(12, 0.15), -0.28], [Cd.ring(12, 0.07), -0.06], [Cd.ring(12, 0.025), 0.05]])
	k.pop()
	z.thing({"id": "viz.court.tree", "p": Vector3(TREE.x, 2.2, TREE.y), "kind": "read", "reach": 5.0})
	z.thing({"id": "viz.court.garden", "p": Vector3(8.9, 1.5, LISTENER), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.court.heap", "p": Vector3(7.9, 0.3, -33.9), "kind": "take", "reach": 2.4})
	z.thing({"id": "viz.court.bench", "p": Vector3(6.75, 0.5, -12.95), "kind": "sit", "reach": 2.0})


## the shade on the floor is another stone than the sun. Where the trees should stand there is a ring of iron and raked earth in it, and nothing else; and on the pale
## stone, let into it, the shadow of each trunk
static func _pavement(z: Node3D, k: Cd) -> void:
	var all := Cd.rect2(-4.6, -35.0, 9.0, -9.0)
	var lit := Cd.rect2(WING.x - TO.x / TO.y * WING.y, NORTH.x - TO.z / TO.y * NORTH.y, 9.0, -9.0)
	var kerb := Cd.rect2(TREE.x - BASIN + 0.05, TREE.y - BASIN + 0.05, TREE.x + BASIN - 0.05, TREE.y + BASIN - 0.05)
	var way := v2(TO.x, TO.z).normalized()
	var pits: Array = []
	var strips: Array = []
	var many := 0
	for q: Array in orchard():
		var foot: Vector2 = q[0]
		var at: Vector2 = q[1]
		var side := v2(0.0, 0.085) if foot.x > 8.99 else v2(0.085, 0.0)
		strips.append(PackedVector2Array([foot - side, foot + side, at + side * 0.85, at - side * 0.85]))
		if at.x < -4.0 or (at.x > 7.4 and at.y > -30.6 and at.y < -27.4) or (absf(at.x - TREE.x) < 3.3 and absf(at.y - TREE.y) < 3.3):      # (on one of them a trough was put)
			continue
		pits.append(Cd.ring(28, 0.445, at))
		k.lathe_at("fe", at, PackedVector2Array([v2(0.450, -0.03), v2(0.450, 0.006), v2(0.444, 0.011), v2(0.432, 0.011), v2(0.426, 0.006), v2(0.426, -0.05)]), 28)
		k.flat("soil", Cd.ring(28, 0.43, at), -0.022, true, v2(many * 1.7, many * 0.9))
		if many == 11:      # what nobody paid for: it came up by itself, and has been entered as a gift
			z.grow().put("dande", Vector3(at.x + 0.08, -0.02, at.y - 0.05), 0.7, 1.25)
			z.thing({"id": "viz.court.dandelion", "p": Vector3(at.x, 0.2, at.y), "kind": "look", "reach": 2.4})
		elif many == 5:
			z.thing({"id": "viz.court.places", "p": Vector3(at.x, 0.1, at.y), "kind": "look", "reach": 2.6})
		many += 1
	# (... and his who is listening)
	strips.append(PackedVector2Array([v2(9.0, LISTENER - 0.22), v2(9.0, LISTENER + 0.22), v2(9.0, LISTENER + 0.20) + way * 0.98, v2(9.0, LISTENER + 0.05) + way * 1.12, v2(9.0, LISTENER - 0.18) + way * 1.02]))
	var holes: Array = pits.duplicate()
	holes.append(kerb)
	for q: PackedVector2Array in Rooms.cut(all, holes):
		k.flat("pt.#24221f", q, -0.005)
	var grid := {"from": v2(9.0, -9.0), "under": "", "joint": 0.006}
	Bath.slabs(k, "two.s", all, 0.68, 1.02, 0.0, 31, grid.merged({"holes": holes + [lit]}))
	Bath.slabs(k, "two.f", lit, 0.68, 1.02, 0.0, 32, grid.merged({"holes": holes + strips}))
	for q: PackedVector2Array in strips:
		for e: PackedVector2Array in Geometry2D.intersect_polygons(q, lit):
			if absf(Cd.area2(e)) > 1e-3:
				Bath.slabs(k, "two.s", e, 0.68, 1.02, 0.0, 33, grid.merged({"holes": pits}))
	k.sol_floor(all, 0.0)


## the black ink stands in the middle: the clerks fill their pots at it
static func _ink(z: Node3D, k: Cd) -> void:
	var a := BASIN
	var b := 2.34
	for q: Array in [[-a, -a, a, -b], [-a, b, a, a], [-a, -b, -b, b], [b, -b, a, b]]:
		k.bx("old.d", TREE.x + float(q[0]), 0.0, TREE.y + float(q[1]), TREE.x + float(q[2]), 0.38, TREE.y + float(q[3]), 0.014)
		k.sol_box(TREE.x + float(q[0]), 0.0, TREE.y + float(q[1]), TREE.x + float(q[2]), 0.38, TREE.y + float(q[3]))
	k.flat("wa.black", Cd.rect2(TREE.x - b, TREE.y - b, TREE.x + b, TREE.y + b), 0.24, true)
	k.sol_floor(Cd.rect2(TREE.x - b, TREE.y - b, TREE.x + b, TREE.y + b), 0.0)
	k.loft("old.p", [[Cd.ring(14, 0.98, TREE), 0.10], [Cd.ring(14, 0.86, TREE), 0.30], [Cd.ring(14, 0.55, TREE), 0.40], [Cd.ring(14, 0.30, TREE), 0.44]], true, {"top": true})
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
		k.tube("burnt", pts, rr, [14, 9, 7, 5, 4, 3][g], g == 5)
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
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis(Vector3.UP, float(q[1]) * 1.9), p))
		k.tube("rope", PackedVector3Array([p, p + Vector3(0, 0.5, 0)]), 0.004, 4)
		z.omni(p + Vector3(0, -0.20, 0), TALLOW, 1.1, 6.5, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.3, "flick": 0.2})
	for q: Array in [[7.05, -19.0], [6.55, -26.4]]:      # two have been put down before the wall. The sun is painted on it at night as well
		k.put(Stores._lantern(k, "ln.#d8c49a"), Transform3D(Basis(Vector3.UP, float(q[1])), Vector3(q[0], 0.285, q[1])))
		z.omni(Vector3(q[0], 0.34, q[1]), TALLOW, 1.5, 8.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.3, "flick": 0.2})


## the black stands; the red comes out of the wall, a thread of it, day and night, since nobody knows how to stop it
static func _thread(z: Node3D, k: Cd) -> void:
	k.push(k.at(Vector3(9.0, 0, -29.0), -PI * 0.5))      # (out of the east wall: x along it, z into the court)
	k.piece_of("stain.r", Vector3(-0.36, 0.34, 0.004), Vector3(0.36, 0.34, 0.004), Vector3(0.36, 1.60, 0.004), Vector3(-0.36, 1.60, 0.004), Rect2(-0.36, -0.03, 0.72, 1.26))
	k.bx("fe", -0.115, 1.555, 0.0, 0.115, 1.70, 0.012, 0.004, "n")
	k.bx("void", -0.060, 1.603, 0.011, 0.060, 1.628, 0.0135, 0.0, "n")
	k.bx("fe", -0.062, 1.588, 0.010, 0.062, 1.602, 0.175, 0.003, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("fe", minf(s * 0.062, s * 0.055), 1.600, 0.010, maxf(s * 0.062, s * 0.055), 1.622, 0.165, 0.0, "n")
		k.lathe_z("fe", Vector3(s * 0.092, 1.63, 0.010), 0.011, 0.007, 9)
	k.flat("li.ink", Cd.rect2(-0.054, 0.012, 0.054, 0.172), 1.6035, true)
	# the trough, and two pots for it
	var h := 0.50
	k.bx("old.p", -0.98, 0.0, 0.03, 0.98, h, 0.15, 0.010)
	k.bx("old.p", -0.98, 0.0, 0.66, 0.98, h, 0.78, 0.010)
	for s: float in [-1.0, 1.0]:
		k.bx("old.p", s * 0.92 - 0.06, 0.0, 0.15, s * 0.92 + 0.06, h, 0.66, 0.010)
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 0.8), Vector3(0.52, h, 0.72)))
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 2.9), Vector3(0.70, h, 0.71)))
	k.flat("li.ink", Cd.rect2(-0.87, 0.14, 0.87, 0.67), 0.40, true)
	k.sol_box(-0.98, 0.0, 0.0, 0.98, h, 0.78)
	var fr: Transform3D = k.xf
	k.pop()
	var f := Flow.new()
	f.arc(fr * Vector3(0, 1.602, 0.172), fr.basis * Vector3(0, 0.0, 0.34), 0.40, 0.0075, 0.012, 6, 14)
	f.build(z, "RedThread", {"rate": 1.1, "tint": Vector3(0.17, 0.004, 0.005), "foam": Vector3(0.30, 0.02, 0.018), "opacity": 0.97, "flutter": 0.003, "far": 60.0})
	z.thing({"id": "viz.court.red", "p": fr * Vector3(0, 1.1, 0.4), "kind": "take", "reach": 2.8})


# ------------------------------------------------------------------ the small audience
static func _divan(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "vizier.divan", {"floor": {"key": "cu.sl"}, "bands": [[0.0, 0.14, DARK], [0.14, 99.0, LIME]], "each": [{LIME: OWED}, {}, {}, {}], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": DARK, "bracket": DARK, "gold": DARK, "gap": 1.8, "board": OAK, "h": 0.34, "w": 0.22}})
	var x0 := -17.5
	var x1 := -7.2
	# the paper and its frame
	k.quad("screen", Vector3(x1, 0.34, SCREEN), Vector3(x0, 0.34, SCREEN), Vector3(x0, 5.10, SCREEN), Vector3(x1, 5.10, SCREEN), Vector3(0, 0, -1))
	z.sh.quad("shade", Vector3(-18.0, 0.0, SCREEN - 0.09), Vector3(-6.0, 0.0, SCREEN - 0.09), Vector3(-6.0, 6.0, SCREEN - 0.09), Vector3(-18.0, 6.0, SCREEN - 0.09), Vector3(0, 0, 1))
	k.bx(DARK, -18.0, 0.0, SCREEN - 0.09, x1, 0.34, SCREEN + 0.05, 0.006)
	k.bx(LIME, -18.0, 5.10, SCREEN - 0.09, -6.0, 6.0, SCREEN + 0.05, 0.0)
	k.bx(LIME, -18.0, 0.34, SCREEN - 0.09, x0, 5.10, SCREEN + 0.05, 0.0)
	k.bx(DARK, x1, 0.0, SCREEN - 0.10, x1 + 0.10, 5.10, SCREEN + 0.06, 0.006)
	for i in 17:
		var x := x0 + (x1 - x0) * i / 16.0
		var w := 0.030 if i % 4 == 0 else 0.010
		k.bx(DARK, x - w, 0.34, SCREEN - (0.075 if i % 4 == 0 else 0.032), x + w, 5.10, SCREEN - 0.006, 0.0)
	for i in range(1, 12):
		var y := 0.34 + 4.76 * i / 12.0
		var w := 0.024 if i % 4 == 0 else 0.009
		k.bx(DARK, x0, y - w, SCREEN - (0.070 if i % 4 == 0 else 0.028), x1, y + w, SCREEN - 0.008, 0.0)
	k.sol_box(-18.0, 0.0, SCREEN - 0.10, x1 + 0.10, 6.0, SCREEN + 0.06)
	k.put(Bathing._curtain(k, 1.08, 2.50, true), Transform3D(Basis(Vector3.UP, PI), Vector3(-6.55, 0, SCREEN)))
	k.bx(LIME, -7.1, 2.52, SCREEN - 0.09, -6.0, 5.10, SCREEN + 0.05, 0.0)
	for q: Array in [[-18.0, 5.10, -6.0, 6.0], [-18.0, 0.34, x0, 5.10], [-7.1, 2.52, -6.0, 5.10]]:
		k.quad(OWED, Vector3(q[2], q[1], SCREEN - 0.094), Vector3(q[0], q[1], SCREEN - 0.094), Vector3(q[0], q[3], SCREEN - 0.094), Vector3(q[2], q[3], SCREEN - 0.094), Vector3(0, 0, -1))
	# the room is red up to here; a few strokes went on behind the paper, and then the painter saw what stands there
	for j: int in [1, 3]:
		Sets.on(z, r, j, func(L: float) -> void:
			var s := 1.0 if j == 1 else -1.0      # (the way to the screen, along the wall)
			var from := -s * L * 0.5
			var end := from + s * (SCREEN + 21.6)
			k.skin(OWED, minf(from, end), maxf(from, end), 0.14, 6.0, [], 0.004)
			var h := 0.14
			var n := 0
			while h < 5.99:      # (strokes of a broad brush, each ending where the arm ended, and ragged where it ran dry)
				var h1 := minf(h + 0.075 + 0.085 * fposmod(n * 0.7549 + 0.3 * j, 1.0), 6.0)
				var out := 0.05 + 0.75 * pow(fposmod(n * 0.6180 + 0.21 * j, 1.0), 2.6) * (1.0 if h < 4.4 else 0.4)
				var up := 0.10 * out * sin(n * 1.7)
				var pl := PackedVector2Array([v2(end, h)])
				for i in 7:
					var t := i / 6.0
					pl.append(v2(end + s * (out * (1.0 - 0.10 * pow(absf(t - 0.5) * 2.0, 2.0)) + 0.030 * sin(i * 4.1 + n * 2.3) * (0.4 + out)), clampf(lerpf(h, h1, t) + up, 0.14, 6.0)))
				pl.append(v2(end, h1))
				k.plate(OWED, pl, 0.004 + 0.0003 * (n % 3))
				h = h1
				n += 1
		)
	z.thing({"id": "viz.divan.walls", "p": Vector3(-17.7, 1.6, SCREEN + 0.4), "kind": "look", "reach": 3.0})
	# what one sees of the Vizier
	z.spot(LAMP, Vector3(LAMP.x, 2.75, SCREEN), Color(1.0, 0.82, 0.55), 3.2, 9.5, 61.0, {"shadow": true, "att": 0.0, "edge": 0.35, "size": 0.012, "fog": 0.0, "nogi": true, "spec": 0.2, "name": "Lamp"})
	z.area(Vector3(-12.35, 2.7, SCREEN - 0.16), Vector3(0, 0, -1), 10.0, 4.6, Color(1.0, 0.85, 0.62), 0.14, 12.0, {"gi": 1.2, "fog": 0.5})
	_doll(z, k)
	# before it: a line one stays behind, a slot for paper, benches for those who come after
	k.flat("mb.#4a1613", Cd.rect2(-17.4, -13.09, -6.6, -13.05), 0.003, true)
	k.bx("iron", -12.75, 0.12, SCREEN - 0.125, -12.05, 0.27, SCREEN - 0.085, 0.004)
	k.bx("void", -12.66, 0.185, SCREEN - 0.130, -12.14, 0.205, SCREEN - 0.120, 0.0)
	for s: float in [-1.0, 1.0]:
		var x := -12.0 + s * 5.55
		k.sb(DARK, x - 0.24, 0.38, -20.4, x + 0.24, 0.44, -15.0, 0.008)
		for i in 5:
			k.bx(DARK, x - 0.18, 0.0, -20.2 + 1.25 * i, x + 0.18, 0.38, -20.11 + 1.25 * i, 0.0)
	k.bx(DARK, -17.22, 0.58, -14.52, -16.58, 0.62, -13.88, 0.006)
	for q: Array in [[-17.17, -14.47], [-16.68, -14.47], [-17.17, -13.98], [-16.68, -13.98]]:
		k.bx(DARK, q[0], 0.0, q[1], float(q[0]) + 0.05, 0.58, float(q[1]) + 0.05, 0.0)
	k.sol_box(-17.22, 0.0, -14.52, -16.58, 0.62, -13.88)
	k.put(Bath.stem(k, 0.42), Transform3D(Basis.IDENTITY, Vector3(-16.95, 0.62, -14.28)))
	k.lathe_at("bron", v2(-16.76, -14.04), PackedVector2Array([v2(0.085, 0.62), v2(0.088, 0.635), v2(0.074, 0.675), v2(0.040, 0.715), v2(0.016, 0.725), v2(0.014, 0.745), v2(0.0, 0.75)]), 18)
	z.omni(Vector3(-16.7, 1.16, -14.2), TALLOW, 0.34, 4.0, {"gi": 0.6, "fog": 0.3, "flick": 0.3})
	z.probe(Vector3(-12.0, 3.0, -16.0), Vector3(12.2, 6.2, 11.4), {"interior": true, "box": true, "off": Vector3(0.4, -1.2, -1.4)})
	z.probe(Vector3(-12.0, 3.0, -7.9), Vector3(12.2, 6.2, 5.0), {"interior": true, "box": true, "off": Vector3(2.4, -1.0, 0.4)})
	z.thing({"id": "viz.divan.shadow", "p": Vector3(-12.4, 2.4, SCREEN - 0.2), "kind": "look", "reach": 7.0})
	z.thing({"id": "viz.divan.line_red", "p": Vector3(-12.0, 0.1, -13.06), "kind": "look", "reach": 2.0})
	z.use(Vector3(-12.4, 0.2, SCREEN - 0.2), "Push a petition through", func() -> bool:
		z.host.sound("paper", z.to_global(Vector3(-12.4, 0.2, SCREEN)), -8.0)
		z.set_meta("asked", 5.0)
		return true, {"reach": 2.6, "sub": "The pen stops for as long as it takes to read one, and goes on."})


## a line through all these points that has no corners but where a point is given twice
static func _soft(l: Array, n := 5) -> PackedVector2Array:
	var out := PackedVector2Array()
	var m := l.size()
	for i in m:
		var p: Array = []
		for j in 4:
			var q: Array = l[posmod(i + j - 1, m)]
			p.append(v2(q[0], q[1]))
		var a: Vector2 = p[1]
		var b: Vector2 = p[2]
		if a.distance_to(b) < 1e-4:
			continue
		for s in n:
			var g := a.cubic_interpolate(b, p[0], p[3], float(s) / n)
			if out.is_empty() or out[out.size() - 1].distance_to(g) > 1e-3:
				out.append(g)
	return out


## the Vizier is of boards, hardly taller than a goose, and stands on a box; somebody's nephew pulls the string
static func _doll(z: Node3D, k: Cd) -> void:
	var o := Vector3(LAMP.x - 0.10, 0.93, DOLL)
	k.push(Transform3D(Basis.IDENTITY, o))
	var plate := func(pl: PackedVector2Array, d: float) -> void:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, d)))      # (prism goes up; here it goes toward the paper)
		var fl := PackedVector2Array()
		for q in pl:
			fl.append(v2(q.x, -q.y))
		k.prism("tarr", fl, 0.0, 0.010, {"top": true, "bot": true})
		k.pop()
	var hard := func(l: Array) -> PackedVector2Array:
		var pl := PackedVector2Array()
		for q: Array in l:
			pl.append(v2(q[0], q[1]))
		return pl
	# somebody bent over a low desk, in a wide coat
	plate.call(_soft([[-0.46, 0.0], [-0.46, 0.0], [-0.455, 0.12], [-0.43, 0.30], [-0.37, 0.47], [-0.27, 0.60], [-0.15, 0.675], [-0.075, 0.70], [-0.02, 0.665], [0.03, 0.60], [0.05, 0.50], [0.045, 0.40], [0.09, 0.27], [0.22, 0.20], [0.36, 0.155], [0.44, 0.09], [0.46, 0.0], [0.46, 0.0]]), 0.0)
	plate.call(_soft([[-0.11, 0.655], [-0.125, 0.73], [-0.105, 0.80], [-0.03, 0.835], [0.055, 0.82], [0.088, 0.79], [0.098, 0.755], [0.128, 0.715], [0.113, 0.700], [0.115, 0.68], [0.125, 0.625], [0.115, 0.55], [0.085, 0.485], [0.04, 0.55], [0.0, 0.62], [-0.05, 0.645]]), 0.012)
	plate.call(_soft([[-0.155, 0.775], [-0.185, 0.84], [-0.165, 0.915], [-0.10, 0.965], [-0.01, 0.975], [0.07, 0.945], [0.115, 0.89], [0.110, 0.825], [0.07, 0.795], [-0.02, 0.775], [-0.10, 0.755]]), 0.024)
	plate.call(_soft([[-0.17, 0.80], [-0.205, 0.74], [-0.215, 0.64], [-0.19, 0.56], [-0.165, 0.56], [-0.165, 0.65], [-0.135, 0.76]]), 0.036)      # (the end of it hangs down behind)
	plate.call(_soft([[-0.12, 0.56], [-0.01, 0.53], [0.09, 0.40], [0.185, 0.315], [0.175, 0.255], [0.10, 0.25], [-0.02, 0.34], [-0.12, 0.45]]), 0.036)
	plate.call(hard.call([[0.24, 0.0], [0.24, 0.205], [0.20, 0.205], [0.20, 0.235], [0.78, 0.235], [0.78, 0.205], [0.74, 0.205], [0.74, 0.0], [0.70, 0.0], [0.70, 0.205], [0.28, 0.205], [0.28, 0.0]]), 0.012)
	plate.call(hard.call([[0.655, 0.235], [0.650, 0.275], [0.668, 0.292], [0.668, 0.302], [0.694, 0.302], [0.694, 0.292], [0.712, 0.275], [0.707, 0.235]]), 0.0)
	var y := 0.0
	for i in 15:      # what is still to be read
		var h: float = [0.075, 0.05, 0.085, 0.06, 0.045, 0.08, 0.055, 0.07, 0.05, 0.065, 0.075, 0.045, 0.06, 0.07, 0.05][i]
		var w: float = 0.155 + 0.03 * sin(i * 2.3)
		var c := 0.99 + 0.022 * sin(i * 1.4) - 0.0045 * i
		plate.call(hard.call([[c - w, y], [c - w, y + h - 0.006], [c + w, y + h - 0.006 + 0.006 * sin(i * 3.0)], [c + w, y]]), 0.012 * (i % 2))
		y += h
	k.pop()
	# the arm that writes
	var arm := Cd.new()
	for q: Array in [[_soft([[-0.03, -0.035], [0.12, -0.012], [0.24, 0.028], [0.295, 0.042], [0.312, 0.070], [0.285, 0.090], [0.23, 0.078], [0.10, 0.045], [-0.03, 0.045]]), 0.0], [hard.call([[0.262, -0.035], [0.29, 0.06], [0.345, 0.20], [0.415, 0.355], [0.40, 0.21], [0.335, 0.075], [0.275, -0.035]]), 0.011]]:
		var fl := PackedVector2Array()
		for p: Vector2 in q[0]:
			fl.append(v2(p.x, -p.y))
		arm.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, q[1])))
		arm.prism("tarr", fl, 0.0, 0.010, {"top": true, "bot": true})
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
	k.sb(OAK, LAMP.x - 0.95, 0.0, DOLL - 0.24, LAMP.x + 1.35, 0.93, DOLL + 0.26, 0.012)
	k.push(Transform3D(Basis.IDENTITY, LAMP - Vector3(0, 0.22, -0.30)))
	k.bx(DARK, -0.20, -0.93, -0.18, 0.20, 0.0, 0.18, 0.006)
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.13, 0.04), v2(0.05, 0.10), v2(0.0, 0.10)]), 14)
	k.ball("g.oil", Vector3(0, 0.175, 0), 0.032, 12, 1.9)
	k.pop()
	k.sol_box(LAMP.x - 0.2, 0.0, LAMP.z + 0.12, LAMP.x + 0.2, 1.1, LAMP.z + 0.48)
	k.put(Bath.stool(k), Transform3D(Basis(Vector3.UP, 0.5), Vector3(LAMP.x + 2.55, 0, DOLL + 0.35)))
	k.put(Bath.pad(k, "wo.#4a453d", 0.32, 0.32, 0.05), Transform3D(Basis(Vector3.UP, 0.5), Vector3(LAMP.x + 2.55, 0.27, DOLL + 0.35)))
	var pull := Vector3(LAMP.x + 1.95, 1.18, DOLL + 0.02)
	k.tube("rope", PackedVector3Array([o + Vector3(0.36, 0.42, 0.06), Vector3(LAMP.x + 0.5, 3.1, DOLL + 0.02), Vector3(pull.x, 3.1, pull.z), pull]), 0.004, 5)
	for x: float in [LAMP.x + 0.5, pull.x]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 3.1, DOLL + 0.02)))
		k.lathe_z("iron", Vector3(0, 0, -0.02), 0.05, 0.04, 12)
		k.tube("iron", PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 2.6, 0)]), 0.006, 5)
		k.pop()
	k.lathe_at(OAK, v2(pull.x, pull.z), PackedVector2Array([v2(0.0, pull.y - 0.10), v2(0.022, pull.y - 0.09), v2(0.022, pull.y), v2(0.0, pull.y + 0.01)]), 10)
	# his supper, a book which is not a ledger, and what has come through the slot
	k.sb(OAK, LAMP.x + 2.9, 0.0, -6.35, LAMP.x + 3.9, 0.52, -5.75, 0.010)
	k.put(Ledgers.bowl(k), Transform3D(Basis.IDENTITY, Vector3(LAMP.x + 3.15, 0.52, -6.05)))
	k.put(Kitchen.platter(k, "food.bread", 0.13), Transform3D(Basis.IDENTITY, Vector3(LAMP.x + 3.58, 0.52, -6.02)))
	k.push(Transform3D(Basis(Vector3.UP, 2.2), Vector3(LAMP.x + 2.05, 0.03, DOLL - 0.60)))
	Seals._book(k, 0.17, 0.24, 0.035)
	k.pop()
	k.put(Shed.basket(k, PAPER, 0.30), Transform3D(Basis.IDENTITY, Vector3(-12.4, 0, SCREEN + 0.42)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 70:
		var a := rng.randf() * TAU
		var d := 0.42 * sqrt(rng.randf())
		k.put(Ledgers.fallen(k), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5)), Vector3(-12.4 + cos(a) * d * 1.6, maxf(0.02, 0.40 * (1.0 - d * 2.4) * rng.randf()) + (0.30 if d < 0.2 else 0.0), SCREEN + 0.45 + sin(a) * d)))
	# a horn, for saying Hm
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.10), Vector3(LAMP.x + 2.35, 1.12, SCREEN + 0.62)))
	k.lathe_z("bron.d", Vector3(0, 0, -0.52), 0.03, 0.10, 12)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("bron.d", PackedVector2Array([v2(0.026, -0.45), v2(0.030, -0.10), v2(0.055, 0.16), v2(0.13, 0.36), v2(0.21, 0.44), v2(0.20, 0.44), v2(0.12, 0.35), v2(0.045, 0.16), v2(0.02, -0.10)]), 20)
	k.pop()
	k.pop()
	k.tube("iron", PackedVector3Array([Vector3(LAMP.x + 2.35, 0.0, SCREEN + 0.70), Vector3(LAMP.x + 2.35, 1.08, SCREEN + 0.70)]), 0.012, 7, true)
	z.thing({"id": "viz.divan.doll", "p": o + Vector3(0.0, 0.7, 0.1), "kind": "look", "reach": 3.2})
	z.thing({"id": "viz.divan.supper", "p": Vector3(LAMP.x + 3.3, 0.6, -6.05), "kind": "look", "reach": 2.2})
	z.use(pull, "Pull the string", func() -> bool:
		z.set_meta("asked", 2.6)
		z.host.sound("wood_creak", z.to_global(pull), -10.0)
		return true, {"reach": 2.4, "sub": "the arm goes up"})
	z.use(Vector3(LAMP.x + 2.35, 1.2, SCREEN + 1.1), "Say Hm", func() -> bool:
		z.host.sound("horn_low", z.to_global(Vector3(LAMP.x + 2.35, 1.2, SCREEN)), -8.0)
		return true, {"reach": 2.0})


# ------------------------------------------------------------------ the study
## black, with one window, and before the window the red ink for the year, laid in at new year: four hundred bottles, taken from the top shelf's left on. It is a calendar,
## and has never yet lasted till the end. A hole in the roof lets the day down upon the desk
static func _study(z: Node3D) -> void:
	var k: Cd = z.k
	var SOOT := "pt.#25211e"
	var r := Rooms.dress(z, "vizier.study", {"floor": {"key": "inkf"}, "bands": [[0.0, 99.0, SOOT]], "door": {"o": {"head": "flat", "orders": [[0.13, -0.03, DARK]], "rev": SOOT, "sill": "cu.sl"}}},
		{"win": {1: [{"x": 0.0, "y": 0.80, "w": 6.6, "h": 3.36, "head": "flat", "orders": [[0.12, -0.03, "tarr"]], "rev": SOOT, "deep": 0.62, "fill": "gl.dim", "fill_d": 0.58, "sill": "tarr"}]}})
	var red: Light3D = z.area(Vector3(18.7, 2.5, -15.0), Vector3(-1, 0, 0), 6.4, 3.2, RED, 0.60, 13.0, {"role": "day", "gi": 0.55, "fog": 0.8, "spec": 0.25})
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	for i in 7:
		var y := 0.80 + 0.48 * i
		if i > 0:
			k.bx("tarr", 19.02, y - 0.022, -18.30, 19.30, y, -11.70, 0.0)
		for j in 57:
			var w := -18.20 + 6.40 * (j + 0.5) / 57.0
			if absf(fposmod(w + 18.30, 1.65) - 0.0) < 0.05:
				continue
			k.put(_bottle(k, 0 if rng.randf() < 0.55 else (1 if rng.randf() < 0.6 else 2)), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(19.15 + rng.randf_range(-0.04, 0.04), y, w)))
	for j in 5:
		var w := -18.30 + 1.65 * j
		k.bx("tarr", 19.00, 0.80, w - 0.02, 19.32, 4.16, w + 0.02, 0.0)
	# as the ink goes, the day comes in
	var had := {"day": -1}
	z.tick(func(_dt: float) -> void:
		if z.host == null or int(had["day"]) == int(z.host.sim_day):
			return
		had["day"] = int(z.host.sim_day)
		var gone := clampf(posmod(int(z.host.sim_day), 364) / 330.0, 0.0, 1.0)
		var m: Variant = z.mats.call("mat", "inkb")
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("used", gone)
		for q: Array in z.clock:
			if q[0] == red:
				q[4] = RED.lerp(Color(0.80, 0.86, 0.80), gone * gone))
	# the other three walls: what has been entered so far
	for j: int in [0, 2, 3]:
		Sets.on(z, r, j, func(L: float) -> void:
			var n := floori((L - 0.1) / 1.2)
			for i in n:
				var x := (i - (n - 1) * 0.5) * 1.2
				if j == 3 and absf(x) < 1.21:
					k.put(_case(k, 7 - i % 2, 2), Transform3D(Basis.IDENTITY, Vector3(x, 2.46, 0)))
					continue
				k.put(_case(k, (i * 3 + j) % 5, 5), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
				k.put(_case(k, (i * 2 + j + 1) % 5, 5), Transform3D(Basis.IDENTITY, Vector3(x, 2.42, 0)))
			if j == 3:
				k.sol_box(-L * 0.5, 0.0, 0.0, -0.62, 5.0, 0.38)
				k.sol_box(0.62, 0.0, 0.0, L * 0.5, 5.0, 0.38)
			else:
				k.sol_box(-L * 0.5, 0.0, 0.0, L * 0.5, 5.0, 0.38))
	k.put(Ledgers.ladder(k, 4.3, 0.9), Transform3D(Basis.IDENTITY, Vector3(12.4, 0, -19.70)))
	k.sol_hull(PackedVector3Array([Vector3(12.16, 0, -19.66), Vector3(12.64, 0, -19.66), Vector3(12.16, 0, -19.76), Vector3(12.64, 0, -19.76), Vector3(12.16, 2.2, -20.12), Vector3(12.64, 2.2, -20.12), Vector3(12.16, 2.2, -20.24), Vector3(12.64, 2.2, -20.24)]))
	# the ceiling, and the hole in it
	var c := v2(14.35, -15.0)
	var well := Cd.ring(36, 0.64, c)
	Rooms.flat_hole(k, SOOT, r["poly"], well, 5.0, false)
	Rooms.shade_top(z, r["poly"], 5.55)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe(LIME, PackedVector2Array([v2(0.64, 5.0), v2(0.64, 5.50)]), 36, 0.0, TAU, true)
	k.pop()
	k.flat("gl.frost", Cd.ring(36, 0.645, c), 5.49, false)
	z.beam("Eye", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(c.x, 5.46, c.y)), 1.30, 1.30, 4.6, 0.55, {"k": 0.045, "dust": 0.6, "col": DAY})
	z.spot(Vector3(c.x, 9.4, c.y), Vector3(c.x, 0.0, c.y), DAY, 5.2, 12.0, 5.2, {"role": "day", "att": 0.0, "edge": 0.25, "size": 0.05, "shadow": true, "gi": 1.6, "fog": 0.0, "spec": 0.12})
	z.area(Vector3(c.x, 4.98, c.y), Vector3.DOWN, 1.1, 1.1, DAY, 1.5, 7.5, {"role": "day", "gi": 0.9, "fog": 0.4, "spec": 0.12})
	# the desk, and what is being written
	k.push(Transform3D(Basis.IDENTITY, Vector3(14.5, 0, -15.0)))
	k.bx(DARK, -0.50, 0.74, -1.05, 0.50, 0.79, 1.05, 0.006)
	k.bx("le.#2c2219", -0.44, 0.785, -0.98, 0.44, 0.7925, 0.98, 0.0, "b")
	for q: Array in [[-0.46, -1.0], [0.38, -1.0], [-0.46, 0.92], [0.38, 0.92]]:
		k.bx(DARK, q[0], 0.0, q[1], float(q[0]) + 0.08, 0.74, float(q[1]) + 0.08, 0.004)
	for w: float in [-0.98, 0.94]:
		k.bx(DARK, -0.40, 0.60, w, 0.40, 0.74, w + 0.04, 0.0)
	k.bx(DARK, 0.40, 0.60, -0.94, 0.44, 0.74, 0.94, 0.0)
	k.sol_box(-0.5, 0, -1.05, 0.5, 0.79, 1.05)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.10, 0.793, 0.0)))
	Seals._book(k, 0.30, 0.42, 0.055)
	k.pop()
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 0.6), Vector3(0.02, 0.793, -0.42)))
	k.put(Ledgers.pot(k, true), Transform3D(Basis(Vector3.UP, 2.2), Vector3(-0.12, 0.793, -0.56)))
	k.put(Ledgers.pot(k, false), Transform3D(Basis(Vector3.UP, 1.2), Vector3(0.10, 0.793, -0.60)))
	for i in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.0)), Vector3(-0.15, 0.793 + 0.062 * i, 0.72)))
		Ledgers.volume(k, 0.32, 0.43, 0.060, i)
		k.pop()
	k.put(Bath.stem(k, 0.42), Transform3D(Basis.IDENTITY, Vector3(-0.30, 0.793, -0.86)))
	for j in 3:      # (what is to be paid next, under a glass weight)
		k.push(Transform3D(Basis(Vector3.UP, 0.10 - 0.09 * j), Vector3(-0.29, 0.793 + 0.0015 * j, 0.06)))
		k.bx("pp.#%s" % ["b9ad94", "a89b80", "c4b9a2"][j], -0.085, 0.0, -0.13, 0.085, 0.0012, 0.13, 0.0, "b")
		k.pop()
	k.lathe_at("glass", v2(-0.29, 0.10), PackedVector2Array([v2(0.0, 0.799), v2(0.034, 0.799), v2(0.039, 0.806), v2(0.036, 0.822), v2(0.024, 0.836), v2(0.0, 0.841)]), 20)
	k.pop()
	var left := Cd.new()
	for j in 4:
		left.push(Transform3D(Basis(Vector3.UP, -0.16 + 0.03 * j), Vector3(0.0, 0.0012 * j, 0.0)))
		left.bx("pp.#cfc6b0", -0.105, 0.0, -0.15, 0.105, 0.0010, 0.15, 0.0, "b")
		left.pop()
	var form: Node3D = z.mover("LongForm", left, Transform3D(Basis.IDENTITY, Vector3(14.21, 0.7975, -14.94)))
	form.visible = false
	z.tick(func(_dt: float) -> void:
		if z.host != null:
			form.visible = bool(z.host.flags.get("form:desk", false)))
	z.omni(Vector3(14.2, 1.36, -15.86), TALLOW, 1.3, 6.5, {"role": "eve", "by": 0.15, "gi": 1.0, "fog": 0.4, "flick": 0.25, "spec": 0.2})
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(15.45, 0, -15.0)))
	z.probe(Vector3(14.7, 2.5, -15.0), Vector3(8.8, 5.2, 12.2), {"interior": true, "box": true, "off": Vector3(-1.0, -0.6, 1.4)})
	z.thing({"id": "viz.study.bottles", "p": Vector3(18.6, 2.0, -13.4), "kind": "look", "reach": 4.0})
	z.thing({"id": "viz.study.book", "p": Vector3(14.6, 0.95, -15.0), "kind": "read", "reach": 2.4})
	z.thing({"id": "viz.study.chair", "p": Vector3(15.45, 0.6, -15.0), "kind": "sit", "reach": 1.8})
	z.thing({"id": "viz.study.cases", "p": Vector3(14.0, 1.6, -20.6), "kind": "read", "reach": 2.6})


## a bay of ledgers, w 1.2, n shelves: tarred boards, undyed backs
static func _case(k: Cd, j: int, n: int) -> String:
	var nm := "ledgers_%d_%d" % [j, n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var h := 0.483 * n
	for s: float in [-1.0, 1.0]:
		p.bx("tarr", minf(s * 0.60, s * 0.58), 0.0, 0.0, maxf(s * 0.60, s * 0.58), h, 0.34, 0.0, "nb")
	p.quad("pt.#14120f", Vector3(-0.6, 0, 0.01), Vector3(0.6, 0, 0.01), Vector3(0.6, h, 0.01), Vector3(-0.6, h, 0.01), Vector3(0, 0, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + j
	for i in n:
		p.bx("tarr", -0.58, 0.483 * i, 0.012, 0.58, 0.483 * i + 0.028, 0.345, 0.0, "new")
		Craft._books(p, -0.565, 0.565, 0.483 * i + 0.028, 0.34, 0.42, rng, ["le.#5d4e3a", "le.#3a3026", "le.#74634a", "le.#2c241c", "le.#4d4032", "pp.#8d8067", "le.#6b5a43", "le.#33291f", "le.#5a4a37", "le.#453829"])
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
	p.lathe("oak", PackedVector2Array([v2(0.013, top - 0.02), v2(0.015, top + 0.018), v2(0.0, top + 0.020)]), 8)
	return nm


# ------------------------------------------------------------------ a table for thirty
static func _table(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.03, DARK]], "rev": SAFFRON, "deep": 0.6, "open": true, "sill": "cu.sl"}
	var r := Rooms.dress(z, "vizier.table", {"floor": {"key": "cu.sl"}, "bands": [[0.0, 0.14, DARK], [0.14, 99.0, SAFFRON]], "door": {"o": FRAME},
		"ceil": {"k": "beams", "beam": DARK, "bracket": DARK, "gold": DARK, "gap": 1.75, "board": OAK, "h": 0.26, "w": 0.18}},
		{"win": {2: [pane.merged({"x": 3.6, "y": 1.1, "w": 1.2, "h": 1.75, "lamp": [DAY, 2.4, 11.0, 0.5]}), pane.merged({"x": -3.6, "y": 1.1, "w": 1.2, "h": 1.75, "lamp": [DAY, 2.4, 11.0, 0.5]})]}})
	# the windows that were not paid for
	for q: Array in [[2, 0.0], [2, 6.0], [2, -6.0], [3, -3.0], [3, 0.0], [3, 3.0]]:
		Sets.on(z, r, int(q[0]), func(_L: float) -> void: Ledgers.none(k, float(q[1]), 0.92, 0.82))
	var x0 := -16.4
	var x1 := -7.4
	var zz := 15.7
	var o := Cd.rect2(x0, zz - 0.8, x1, zz + 0.8)
	k.flat("pi.covers", o, 0.78, true, v2(-x0, -(zz - 0.8)))
	var rows: Array = []
	for i in 6:      # (it hangs in long folds, a hand's breadth over the floor)
		var t := i / 5.0
		var row := PackedVector3Array()
		for e in 4:
			var a := o[e]
			var b := o[(e + 1) % 4]
			var nrm := v2(b.y - a.y, a.x - b.x).normalized()
			var L := a.distance_to(b)
			var n := roundi(L / 0.09)
			for j in n:
				var s := float(j) / n
				var w := s * L
				var f := pow(1.0 - t, 1.3) * (0.055 + 0.045 * sin(w * 7.3 + e * 2.0 + 0.5 * sin(w * 1.7)) + 0.018 * sin(w * 17.0 + e))
				var near := minf(w, L - w)
				f += (1.0 - t) * 0.075 * smoothstep(0.34, 0.0, near)      # (its corners stand out)
				var p := a.lerp(b, s) + nrm * f
				row.append(Vector3(p.x, 0.09 + 0.69 * t + 0.010 * (1.0 - t) * sin(w * 3.1 + e), p.y))
		row.append(row[0])
		rows.append(row)
	k.sheet("mu.#b3ab9b", rows, true, -1.0, true)
	k.bx("mu.#b3ab9b", x0 + 0.01, 0.735, zz - 0.79, x1 - 0.01, 0.775, zz + 0.79, 0.0)
	for i in 4:
		for s: float in [-1.0, 1.0]:
			k.bx(DARK, x0 + 0.4 + 2.72 * i, 0.0, zz + s * 0.55 - 0.04, x0 + 0.48 + 2.72 * i, 0.74, zz + s * 0.55 + 0.04, 0.0)
	k.sol_box(x0, 0, zz - 0.8, x1, 0.78, zz + 0.8)
	# the one place that is real
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-6.88, 0, zz)))
	k.put(Ledgers.bowl(k), Transform3D(Basis.IDENTITY, Vector3(-7.70, 0.782, zz)))
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(-7.82, 0.782, zz + 0.31)))      # half a loaf
	k.loft("food.crust", [[Cd.scaled(Cd.ring(14, 0.075), 1.0), 0.0], [Cd.ring(14, 0.088), 0.022], [Cd.ring(14, 0.070), 0.052], [Cd.ring(14, 0.034), 0.066]], true, {"top": true})
	k.pop()
	k.put(Parts.cup(k, "tin", 0.09), Transform3D(Basis.IDENTITY, Vector3(-7.92, 0.782, zz - 0.22)))
	k.push(Transform3D(Basis(Vector3.UP, 0.1), Vector3(-7.62, 0.788, zz - 0.21)))
	k.tube("tin", PackedVector3Array([Vector3(0.11, 0.004, 0), Vector3(-0.03, 0.008, 0)]), 0.0035, 5, true)
	k.ball("tin", Vector3(-0.055, 0.006, 0), 0.024, 10, 0.25)
	k.pop()
	k.put(Stores._lantern(k), Transform3D(Basis(Vector3.UP, 0.4), Vector3(-7.65, 1.86, zz)))
	k.tube("iron", PackedVector3Array([Vector3(-7.65, 1.86, zz), Vector3(-7.65, 3.98, zz)]), 0.005, 5)
	z.spot(Vector3(-7.65, 1.66, zz), Vector3(-7.65, 0.0, zz), TALLOW, 2.6, 3.6, 60.0, {"role": "eve", "by": 0.55, "gi": 0.9, "fog": 0.6, "edge": 0.8, "spec": 0.2})
	z.omni(Vector3(-7.65, 1.70, zz), TALLOW, 0.5, 6.0, {"role": "eve", "by": 0.10, "gi": 0.8, "fog": 0.3, "spec": 0.2})
	# those who were asked, and send their regrets
	z.area(Vector3(-8.1, 3.6, 11.9), Vector3(0, -0.72, -0.69), 5.0, 0.3, DAY, 0.75, 4.5, {"role": "day", "gi": 0.6, "fog": 0.1, "spec": 0.1})
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.bx(DARK, 0.55, 1.10, 0.0, 5.65, 2.96, 0.035, 0.006)
		k.bx("wo.#4b463c", 0.62, 1.17, 0.035, 5.58, 2.89, 0.042, 0.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = 30
		for i in 30:
			var w := rng.randf_range(0.125, 0.165)
			var h := rng.randf_range(0.17, 0.215)
			k.push(Transform3D(Basis(Vector3(0, 0, 1), rng.randf_range(-0.05, 0.05)), Vector3(1.02 + 0.458 * (i % 10) + rng.randf_range(-0.03, 0.03), 1.46 + 0.555 * (i / 10) + rng.randf_range(-0.03, 0.03), 0.045 + 0.002 * (i % 3))))
			k.bx(["pp.#b9ab8c", "pp.#a99c7e", "pp.#c2b799", "pp.#9c8f73"][rng.randi() % 4], -w, -h, 0.0, w, h, 0.003, 0.0)
			var n := rng.randi_range(3, 8)
			for l in n:
				k.bx("pt.#3a322a", -w * 0.78, h * 0.68 - 0.034 * l, 0.003, w * (0.80 if l < n - 1 else rng.randf_range(-0.2, 0.6)), h * 0.68 + 0.006 - 0.034 * l, 0.0038, 0.0, "nswtbe")
			k.lathe_z("wax.d", Vector3(w * 0.3, -h * 0.68, 0.003), 0.013, 0.005, 9)
			k.lathe_z("iron", Vector3(0.0, h * 0.9, 0.003), 0.006, 0.010, 7)
			k.pop())
	z.probe(Vector3(-11.0, 2.0, 15.7), Vector3(14.2, 4.2, 10.8), {"interior": true, "box": true, "off": Vector3(1.0, -0.3, 1.8)})
	z.thing({"id": "viz.table.cloth", "p": Vector3(-12.0, 0.85, 15.0), "kind": "look", "reach": 3.4})
	z.thing({"id": "viz.table.regrets", "p": Vector3(-14.1, 2.0, 10.6), "kind": "read", "reach": 3.0})
	z.thing({"id": "viz.table.chair", "p": Vector3(-6.88, 0.6, zz), "kind": "sit", "reach": 1.8})
	z.thing({"id": "viz.table.windows", "p": Vector3(-17.8, 1.9, 15.7), "kind": "look", "reach": 3.4})


# ------------------------------------------------------------------ the Vizier's bed
## nothing in it was drawn and nothing is owed on it
static func _bed(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "vizier.bed", {"floor": {"key": "scrub"}, "bands": [[0.0, 0.12, DARK], [0.12, 99.0, LIME]], "door": {"o": FRAME},
		"ceil": {"k": "flat", "key": LIME}},
		{"win": {2: [{"x": -3.3, "y": 1.0, "w": 1.0, "h": 1.7, "head": "trap", "orders": [[0.13, -0.03, DARK]], "rev": LIME, "deep": 0.6, "open": true, "sill": "cu.sl", "lamp": [DAY, 2.7, 11.0, 0.6]}]}})
	Sets.on(z, r, 2, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0.3, 0, 0)))
		for s: float in [-1.0, 1.0]:      # a narrow iron bed
			for q: Array in [[0.06, 1.12], [2.06, 0.72]]:
				k.tube("iron", PackedVector3Array([Vector3(s * 0.44, 0.0, q[0]), Vector3(s * 0.44, q[1], q[0])]), 0.017, 8, true)
			k.tube("iron", PackedVector3Array([Vector3(s * 0.44, 0.34, 0.06), Vector3(s * 0.44, 0.34, 2.06)]), 0.014, 7)
		for q: Array in [[0.06, 1.12], [2.06, 0.72]]:
			k.tube("iron", PackedVector3Array([Vector3(-0.44, float(q[1]) - 0.06, q[0]), Vector3(0.44, float(q[1]) - 0.06, q[0])]), 0.012, 7)
			for i in 7:
				k.tube("iron", PackedVector3Array([Vector3(-0.33 + 0.11 * i, 0.34, q[0]), Vector3(-0.33 + 0.11 * i, float(q[1]) - 0.06, q[0])]), 0.006, 5)
		k.put(Bath.pad(k, "mu.#a39b8b", 0.86, 1.98, 0.16), Transform3D(Basis.IDENTITY, Vector3(0, 0.34, 1.06)))
		k.bx("wo.#57524a", -0.445, 0.40, 0.74, 0.445, 0.525, 2.055, 0.022)
		k.bx("mu.#b0a899", -0.447, 0.42, 0.60, 0.447, 0.532, 0.80, 0.022)
		k.put(Bath.pad(k, "mu.#b0a899", 0.58, 0.34, 0.11), Transform3D(Basis(Vector3.RIGHT, -0.12), Vector3(0, 0.49, 0.30)))
		z.bed(Vector3(0, 0.52, 1.12), Vector3.BACK)
		k.sol_box(-0.46, 0, 0.0, 0.46, 0.55, 2.08)
		k.pop()
		# at the height of somebody lying down, a scratch in the lime for every night: seven, and seven, and seven
		var rng := RandomNumberGenerator.new()
		rng.seed = 411
		for i in 411:
			var g := i / 7
			var x := 0.965 + 0.232 * (g % 8) + 0.026 * (i % 7) + rng.randf_range(-0.003, 0.003)
			var y := 1.16 - 0.078 * (g / 8) + rng.randf_range(-0.004, 0.004)
			k.put(_night(k, i % 3), Transform3D(Basis(Vector3(0, 0, 1), rng.randf_range(-0.10, 0.10)), Vector3(x, y, 0.0015)))
		k.put(Ledgers.candle(k), Transform3D(Basis.IDENTITY, Vector3(1.02, 0.50, 0.30)))
		k.bx(DARK, 0.86, 0.0, 0.08, 1.28, 0.50, 0.52, 0.006)
		k.sol_box(0.86, 0.0, 0.08, 1.28, 0.50, 0.52))
	z.omni(Vector3(0.84, 0.80, 20.62), TALLOW, 0.8, 5.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.4})
	Sets.on(z, r, 1, func(_L: float) -> void:      # three robes, all the same, and a chest for the fourth
		k.bx(DARK, -3.3, 1.86, 0.0, -0.4, 1.93, 0.025, 0.003, "n")
		for i in 3:
			var x := -2.9 + 1.05 * i
			k.tube("iron", PackedVector3Array([Vector3(x, 1.90, 0.02), Vector3(x, 1.88, 0.12), Vector3(x, 1.92, 0.15)]), 0.008, 6, true)
			k.put(Craft.robe(k, "wo.#302b27", "wo.#443d36", 1.42), Transform3D(Basis.IDENTITY, Vector3(x, 1.91, 0.17)))
		k.bx(DARK, 0.7, 0.0, 0.05, 1.9, 0.52, 0.65, 0.010)
		k.bx(DARK, 0.68, 0.42, 0.04, 1.92, 0.54, 0.67, 0.008)
		k.bx("iron", 1.24, 0.32, 0.65, 1.36, 0.44, 0.676, 0.0)
		k.sol_box(0.7, 0.0, 0.0, 1.9, 0.54, 0.65))
	k.put(Ledgers.chair(k), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.9, 0, 12.4)))
	k.push(Transform3D(Basis(Vector3.UP, 0.7), Vector3(-0.9, 0.48, 12.4)))
	k.bx("wo.#26221f", -0.17, 0.0, -0.15, 0.17, 0.05, 0.15, 0.02)
	k.bx("mu.#b0a899", -0.15, 0.05, -0.14, 0.16, 0.085, 0.14, 0.015)
	k.pop()
	# a rug of undyed felt, and slippers put down exactly side by side
	k.bx("felt.w", 1.15, 0.0, 15.85, 2.65, 0.012, 18.15, 0.004, "b")
	k.put(Homes._shoes(k, 1), Transform3D(Basis(Vector3.UP, PI), Vector3(1.25, 0.013, 17.95)))
	_crack(k)
	z.probe(Vector3(2.2, 2.0, 15.7), Vector3(9.8, 4.2, 10.8), {"interior": true, "box": true, "off": Vector3(-0.6, -0.3, -0.8)})
	z.thing({"id": "viz.bed.scratches", "p": Vector3(0.35, 1.0, 20.9), "kind": "read", "reach": 2.4})
	z.thing({"id": "viz.bed.crack", "p": Vector3(1.6, 3.9, 17.6), "kind": "look", "reach": 4.2})
	z.thing({"id": "viz.bed.bed", "p": Vector3(1.9, 0.6, 19.6), "kind": "sit", "reach": 2.2})


## one night: scratched with a nail
static func _night(k: Cd, j: int) -> String:
	var nm := "viznight_%d" % j
	if not k.has_part(nm):
		var p := k.piece(nm, 14.0)
		k.shadeless(nm)
		var h: float = [0.021, 0.024, 0.018][j]
		p.quad("pt.#5d564b", Vector3(-0.0021, -h, 0), Vector3(0.0019, -h * 0.96, 0), Vector3(0.0023, h, 0), Vector3(-0.0017, h * 0.95, 0), Vector3(0, 0, 1))
		p.quad("pt.#d6cfbe", Vector3(0.0019, -h * 0.96, 0), Vector3(0.0034, -h * 0.9, 0), Vector3(0.0036, h * 0.9, 0), Vector3(0.0023, h, 0), Vector3(0, 0, 1))
	return nm


## over the bed there is a crack in the ceiling. It has been measured at every new year, ticked and dated in dots, and is the one thing in the house that has kept to its estimate
static func _crack(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 22
	var line := PackedVector2Array([v2(2.55, 20.95)])
	var way := -2.05
	while line.size() < 86:
		way = lerpf(way, -2.05 + 0.55 * sin(line.size() * 0.13), 0.20) + rng.randf_range(-0.42, 0.42)
		line.append(line[line.size() - 1] + v2(cos(way), sin(way)) * rng.randf_range(0.045, 0.095))
	var l := PackedVector3Array()
	var r := PackedVector3Array()
	for i in line.size():
		var d := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var w := 0.0050 * (1.0 - float(i) / line.size()) + 0.0010
		l.append(Vector3(line[i].x - d.y * w, 3.996, line[i].y + d.x * w))
		r.append(Vector3(line[i].x + d.y * w, 3.996, line[i].y - d.x * w))
	k.ribbon("pt.#2f2a24", l, r, Vector3.DOWN)
	for n in 22:      # twenty-two new years
		var i := roundi(5 + 78.0 * n / 21.0)
		var d := (line[mini(i + 1, line.size() - 1)] - line[i - 1]).normalized()
		var s := v2(-d.y, d.x)
		var a := line[i] - s * 0.050
		var b := line[i] + s * 0.050
		k.ribbon("pt.#6b3a2e", PackedVector3Array([Vector3(a.x + d.x * 0.0022, 3.9945, a.y + d.y * 0.0022), Vector3(b.x + d.x * 0.0022, 3.9945, b.y + d.y * 0.0022)]),
			PackedVector3Array([Vector3(a.x - d.x * 0.0022, 3.9945, a.y - d.y * 0.0022), Vector3(b.x - d.x * 0.0022, 3.9945, b.y - d.y * 0.0022)]), Vector3.DOWN)
		for j in n % 5 + 1:
			k.flat("pt.#6b3a2e", Cd.ring(7, 0.0055, b + s * (0.022 + 0.017 * j)), 3.9945, false)
