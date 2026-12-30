extends RefCounted
## Behind the waiting rooms (PLAN.md section 7), the two rooms the servants of the audience keep to themselves.
## THE ROBES THAT ARE LENT (waiting.ushers): whoever goes in to the Sultan goes in a robe of the house, and its colour says what he has come for. They hang in the air under three
## strips of glass, each on a rod, each on a cord of its own that runs along the ceiling to a pin by the door; and all of them are turned to the door, like a hall full of people when
## somebody comes in late. Nine are out: nine rods are bare, and on nine pegs along the wall there are nine coats with the weather still in them.
## THE BEDDING OF THE HOUSE (waiting.stair): quilts, folded and laid one on the other to the ceiling, a cloth to a winter, so that the wall reads like the bank of a river; and a seam of
## gold through it, twenty-two winters down, where he came to the throne.

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const DAY := Color(0.90, 0.96, 1.0)
const WARM := Color(1.0, 0.77, 0.49)
const HX := 8.5             # half the robes' room, east and west ...
const HZ := 6.5             # ... and north and south
const TOP := 7.55           # its ceiling
const GLASS := 7.85         # the panes over the three slits in it
const SLITS := [-4.7, 0.0, 4.7]
const SLIT := Vector2(0.92, 5.0)      # half as wide, half as long
const DOOR := Vector2(-8.5, -0.5)     # where one comes in: what they are all turned to
const ARCS := 12            # they hang in rows round it ...
const NEAR := 3.7           # ... the first so far off ...
const PACE := 1.10          # ... and each so much further than the last,
const STEP := 1.66          # shoulder to shoulder
const LONG := 1.70          # a robe, from the rod to the hem
const OVER := 2.86          # so far up the walls are white; from there on, and all the ceiling, they are ...
const DUSK := "lw.#22343c"  # ... this
const LENT := [2, -2]       # the one that can be let down: its row, its place in it
const OUT := [[0, 1], [2, 1], [3, -2], [5, 0], [6, 2], [7, -3], [9, 1], [11, -1], [11, 1]]      # (the two beside the black one among them)
const CROOKS := [[2.62, 3.0, PI * 0.5], [-4.35, 2.3, 0.0]]      # where a lantern hangs on a crook of iron, and which way it reaches
const ROBES := {      # the silks each kind is cut from, what it is edged with, what its tassel is made of, what it is lined with
	"w": [["lent.#b3a78c", "lent.#9f9787", "lent.#bda981"], "bed.gold", "sk.#cfc4aa", "lent.#6d2a26"],      # ... who asks
	"b": [["lent.#1b3258", "lent.#1f4358", "lent.ab_blue", "lent.#1a2748"], "sk.#3a4660", "sk.#23437c", "lent.#86682a"],      # ... who complains
	"g": [["lent.#1c4632", "lent.ab_green", "lent.#164844", "lent.#374a2b"], "sk.#6b4a20", "sk.#256242", "lent.#511a36"],      # ... who brings something
	"c": [["lent.#58161b", "lent.ab_red", "lent.#62291d", "lent.#43121e"], "sk.#15100f", "sk.#8c1f26", "lent.#183c4a"],      # ... the war
	"v": [["lent.#392552", "lent.#4a2b4f", "lent.#42375f"], "sk.#3f3a46", "sk.#55327a", "lent.#5f5c68"],      # ... who has lost somebody
	"y": [["lent.ab_gold", "lent.#8f6616"], "sk.#4a1614", "sk.#c08a1c", "lent.#5c1a26"],      # ... who gives thanks
	"k": [["lent.#141018"], "sk.#141018", "sk.#17131b", "lent.#141018"],      # ... who confesses
}
static var hung := 0        # robes over one's head (the notes give the number)
static var bare := 0        # rods without one
static var ticks := 0       # strokes on the east wall ...
static var kept := 0        # ... of them red
static var folds := 0       # quilts
static var winters := 0     # cloths, one over the other
static var golds := 0       # ... of them of gold


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where they hang: [x, z in the room's own frame, how far round, the row, the place in it, what kind, how high the rod]
static func places() -> Array:
	var out: Array = []
	for i in ARCS:
		var R := NEAR + PACE * i
		for j in range(-20, 21):
			var t := (j + (0.5 if i % 2 == 1 and i < ARCS - 1 else 0.0)) * STEP / R
			if absf(t) > 1.25:
				continue
			var x := R * cos(t)
			var zz := R * sin(t) + DOOR.y
			if x - 0.80 * absf(sin(t)) < 0.55 or x + 0.80 * absf(sin(t)) > 16.55 or absf(zz) + 0.80 * cos(t) > 6.28:
				continue
			var kind := "w" if i < 4 else "b" if i < 7 else "g" if i == 7 or (i == 8 and j < -1) else "c" if i < 10 else "v" if i == 10 else "k" if j == 0 else "y"
			var y := lerpf(5.74, 4.98, i / float(ARCS - 1)) + 0.07 * sin(i * 2.1 + j * 1.7) - (0.34 if kind == "k" else 0.0)
			out.append([x + DOOR.x, zz, t, i, j, kind, y])
	return out


static func robes(z: Node3D, k: Cd, door: Dictionary) -> void:
	var r := Rooms.dress(z, "waiting.ushers", {"wall_h": TOP, "floor": {"key": "cu.#aa9f89"}, "bands": [[0.0, 0.15, "wal"], [0.15, OVER, "lw.#bdb29d"], [OVER, OVER + 0.09, "wal"], [OVER + 0.09, 99.0, DUSK]], "door": door})
	Rooms.shade_top(z, r["poly"], GLASS + 0.3)
	var o := Rooms.p3(r, 0.0, 0.0, 0.0)
	k.push(Transform3D(Basis.IDENTITY, o))
	_ceiling(k)
	_crowd(k)
	_bow(k)
	_crooks(k)
	k.pop()
	Sets.on(z, r, 1, func(_L: float) -> void: _measure(k))
	Sets.on(z, r, 0, func(_L: float) -> void: _coats(k))
	_lend(z, k, o)
	_wing(z, k, o)
	# what they sit on, write at, and lie down on when it goes on into the night
	z.prop("xanadu_court_desk", Rooms.p3(r, -5.2, 0, 1.0), PI * 0.5, 1.0, {"lacquer": "wal"})
	z.prop("xanadu_court_desk", Rooms.p3(r, -5.2, 0, 3.6), PI * 0.5, 1.0, {"lacquer": "wal"})
	z.prop("xanadu_common_stool", Rooms.p3(r, -4.35, 0, 3.6), 0.3)
	z.prop("xanadu_common_relic_case", Rooms.p3(r, 7.6, 0, -4.0), -PI * 0.5)
	z.prop("xanadu_common_tea_copper", Rooms.p3(r, 7.4, 0, 1.0), -PI * 0.5)
	Sets.carpet(z, r, "kl.brown", 3.0, 4.6, 2.0, 1.0, 0.0, "rp.#2a1a14")
	z.prop("xanadu_court_table", Rooms.p3(r, 2.0, 0, 1.0), PI * 0.5)
	for j in 6:
		z.prop("xanadu_common_stool", Rooms.p3(r, 2.0 + (1.15 if j % 2 == 0 else -1.15), 0, -0.4 + 1.3 * (j / 2)), 0.4 * j)
	for j in 2:
		z.prop("xanadu_court_pallet", Rooms.p3(r, 4.7 + 2.0 * j, 0, 3.7), 0.0)
	Sets.shelves(z, r, 2, -8.0, -4.2, 2.2, ["books", "scrolls", "tea"], {"wood": "wal"})
	# the day: down through the three slits, and what the silk makes of it on the floor
	for x: float in SLITS:
		z.area(o + Vector3(x, GLASS - 0.08, 0.0), Vector3.DOWN, SLIT.x * 2.0 - 0.1, SLIT.y * 2.0 - 0.1, DAY, 0.33, 12.0, {"role": "day", "shadow": true, "gi": 1.6, "spec": 0.0, "fog": 0.8, "name": "Slit%d" % roundi(x + 5.0)})
	for q: Array in [[0.7, 3.2, Color(0.30, 0.48, 1.0), 0.20], [3.1, 1.3, Color(0.36, 0.86, 0.52), 0.16], [4.9, 1.8, Color(1.0, 0.26, 0.24), 0.18], [6.7, 1.6, Color(0.66, 0.38, 1.0), 0.15]]:
		z.area(o + Vector3(q[0], 3.0, 0.0), Vector3.DOWN, q[1], 10.0, q[2], q[3], 4.6, {"role": "day", "raw": true, "gi": 0.6, "spec": 0.0, "fog": 0.0})
	# and in the evening lanterns, down where one can see to them: nothing burns under the silk
	for q: Array in [[0, -5.9], [0, 7.4], [2, -0.6], [2, 3.4]]:
		Sets.arm(z, r, q[0], q[1], 2.05, 1.5, 8.0, {"key": "iron", "role": {"role": "eve", "by": 0.12}})
	for q: Array in CROOKS:
		z.omni(o + Vector3(q[0], 0.0, q[1]) + Basis(Vector3.UP, q[2]) * Vector3(0.34, 1.62, 0.0), WARM, 1.35, 8.5, {"role": "eve", "by": 0.20, "gi": 1.4, "fog": 0.3, "spec": 0.4})
	z.probe(o + Vector3(0, 3.6, 0), Vector3(17.2, 8.0, 13.2), {"box": true, "interior": true})
	z.thing({"id": "waiting.rules", "p": Rooms.p3(r, -5.2, 1.0, 1.0), "kind": "read"})
	z.thing({"id": "waiting.robes", "p": o + Vector3(-3.6, 3.6, -0.5), "kind": "look", "reach": 6.0})
	z.thing({"id": "waiting.black", "p": o + Vector3(7.0, 3.3, -0.5), "kind": "look", "reach": 5.0})
	z.thing({"id": "waiting.measure", "p": o + Vector3(HX - 0.05, 1.5, -1.6), "kind": "look", "reach": 3.0})
	z.thing({"id": "waiting.coats", "p": o + Vector3(1.6, 1.3, -HZ + 0.2), "kind": "look", "reach": 3.0})
	z.thing({"id": "waiting.bow", "p": o + Vector3(-6.7, 1.0, -2.75), "kind": "look", "reach": 2.4})


# ------------------------------------------------------------------ overhead
static func _ceiling(k: Cd) -> void:
	var holes: Array = []
	for x: float in SLITS:
		holes.append(Cd.rect2(x - SLIT.x, -SLIT.y, x + SLIT.x, SLIT.y))
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-HX, -HZ, HX, HZ), holes):
		k.flat(DUSK, q, TOP, false)
	for x: float in SLITS:
		for e: float in [-1.0, 1.0]:
			k.quad("lime", Vector3(x + e * SLIT.x, TOP, -SLIT.y), Vector3(x + e * SLIT.x, TOP, SLIT.y), Vector3(x + e * SLIT.x, GLASS, SLIT.y), Vector3(x + e * SLIT.x, GLASS, -SLIT.y), Vector3(-e, 0, 0))
			k.quad("lime", Vector3(x - SLIT.x, TOP, e * SLIT.y), Vector3(x + SLIT.x, TOP, e * SLIT.y), Vector3(x + SLIT.x, GLASS, e * SLIT.y), Vector3(x - SLIT.x, GLASS, e * SLIT.y), Vector3(0, 0, -e))
		k.flat("gl.sky", Cd.rect2(x - SLIT.x, -SLIT.y, x + SLIT.x, SLIT.y), GLASS - 0.02, false)
		for j in 9:
			var zz := -SLIT.y + SLIT.y * 2.0 * j / 8.0
			k.bx("iron", x - SLIT.x, GLASS - 0.07, zz - 0.016, x + SLIT.x, GLASS - 0.02, zz + 0.016, 0.0, "t")
		k.bx("iron", x - 0.016, GLASS - 0.07, -SLIT.y, x + 0.016, GLASS - 0.02, SLIT.y, 0.0, "t")
		k.band("wal", Cd.rect2(x - SLIT.x - 0.09, -SLIT.y - 0.09, x + SLIT.x + 0.09, SLIT.y + 0.09), Cd.rect2(x - SLIT.x, -SLIT.y, x + SLIT.x, SLIT.y), TOP - 0.004, false)
	# the rails the pulleys hang from: rings in the ceiling, as if the door had been dropped into it
	for i in ARCS:
		var R := NEAR + PACE * i
		var last: Array = []
		var n := ceili(2.9 * R / 0.42)
		for j in n + 1:
			var t := lerpf(-1.45, 1.45, float(j) / n)
			var d := v2(cos(t), sin(t))
			var a := DOOR + d * (R - 0.032)
			var b := DOOR + d * (R + 0.032)
			var out := absf(a.y) > HZ or absf(b.y) > HZ or b.x > HX or a.x < -HX
			if not last.is_empty() and not out:
				var a0: Vector2 = last[0]
				var b0: Vector2 = last[1]
				var y0 := TOP - 0.115
				k.quad("wal", Vector3(a0.x, y0, a0.y), Vector3(b0.x, y0, b0.y), Vector3(b.x, y0, b.y), Vector3(a.x, y0, a.y), Vector3.DOWN)
				k.quad("wal", Vector3(a0.x, y0, a0.y), Vector3(a.x, y0, a.y), Vector3(a.x, TOP, a.y), Vector3(a0.x, TOP, a0.y), Vector3(-d.x, 0, -d.y))
				k.quad("wal", Vector3(b0.x, y0, b0.y), Vector3(b.x, y0, b.y), Vector3(b.x, TOP, b.y), Vector3(b0.x, TOP, b0.y), Vector3(d.x, 0, d.y))
			last = [] if out else [a, b]


## the robes on their rods, the cords over the ceiling to the wall by the door and down it, each to its pin
static func _crowd(k: Cd) -> void:
	var all := places()
	hung = 0
	bare = 0
	all.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) < float(b[2]) - 0.001 or (absf(float(a[2]) - float(b[2])) <= 0.001 and int(a[3]) < int(b[3])))
	var L := HZ * 2.0 - 0.7      # (the length of the wall less the door)
	var gap := v2(DOOR.y - 0.86, DOOR.y + 0.86)
	var room := L - (gap.y - gap.x)
	for n in all.size():
		var q: Array = all[n]
		var at := Vector3(q[0], q[6], q[1])
		var kind := str(q[5])
		var out := [q[3], q[4]] in OUT
		var lent_ := [q[3], q[4]] == LENT
		var turn_ := atan2(-cos(q[2]), -sin(q[2]))
		var xf := Transform3D(Basis(Vector3.UP, turn_ + 0.05 * sin(n * 2.7)), at)
		if not lent_:
			k.put(_rod(k), xf)
		if out:
			bare += 1
		else:
			hung += 1
			if not lent_:
				k.put(_cut(k, kind, absi(hash([q[3], q[4], 5]))), xf)
			if kind == "k":      # (whoever confesses does it on his knees)
				k.push(xf)
				for s: float in [-1.0, 1.0]:
					k.piece_of("worn.l", Vector3(s * 0.125 - 0.10, -1.24, 0.150), Vector3(s * 0.125 + 0.10, -1.24, 0.150), Vector3(s * 0.125 + 0.10, -0.98, 0.138), Vector3(s * 0.125 - 0.10, -0.98, 0.138), Rect2(0, 0, 1, 1))
				k.pop()
		# the cord
		var wheel := Vector3(at.x, TOP - 0.175, at.z)
		k.put(_pulley(k), Transform3D(Basis(Vector3.UP, atan2(-(at.z - DOOR.y), at.x - DOOR.x)), wheel))
		var f := -HZ + 0.35 + room * (n + 0.5) / all.size()
		if f > gap.x:
			f += gap.y - gap.x
		if not lent_:
			k.tube("rope", PackedVector3Array([at + Vector3(0, 0.30, 0), wheel - Vector3(0, 0.02, 0)]), 0.0042, 4)
		k.tube("rope", PackedVector3Array([wheel + Vector3(0, 0.034, 0), Vector3(-HX + 0.200, 7.165, f)]), 0.0042, 4)
		var pin := 1.52 + 0.20 * (n % 2)
		k.tube("rope", PackedVector3Array([Vector3(-HX + 0.200, 7.165, f), Vector3(-HX + 0.147, 7.10, f), Vector3(-HX + 0.090, pin + 0.10, f)]), 0.0042, 4)
		k.put(_pin(k, kind, out), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-HX, pin, f)))
	# what they all run over, on seven brackets
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-HX + 0.20, 7.115, 0.0)))
	k.lathe("wal", PackedVector2Array([v2(0.046, -HZ + 0.10), v2(0.046, HZ - 0.10)]), 16)
	k.pop()
	for j in 7:
		var zz := -HZ + 0.16 + (2.0 * HZ - 0.32) * j / 6.0
		k.bx("iron", -HX, 7.075, zz - 0.012, -HX + 0.24, 7.155, zz + 0.012, 0.003, "w")
		k.bx("iron", -HX, 6.86, zz - 0.012, -HX + 0.014, 7.16, zz + 0.012, 0.0, "w")
	for y: float in [1.52, 1.72]:
		for e: Array in [[-HZ + 0.22, gap.x - 0.02], [gap.y + 0.02, HZ - 0.22]]:
			k.bx("wal", -HX, y - 0.030, e[0], -HX + 0.030, y + 0.030, e[1], 0.006, "w")
	k.sol_box(-HX, 1.0, -HZ + 0.2, -HX + 0.16, 2.0, gap.x)
	k.sol_box(-HX, 1.0, gap.y, -HX + 0.16, 2.0, HZ - 0.2)


## the rod, with a knob at either end and the cord it hangs by; its middle is the origin
static func _rod(k: Cd) -> String:
	if k.has_part("lent_rod"):
		return "lent_rod"
	var p := k.piece("lent_rod", 46.0)
	p.tube("bamb.o", PackedVector3Array([Vector3(-0.80, 0, 0), Vector3(0.80, 0, 0)]), 0.0115, 8, true)
	for s: float in [-1.0, 1.0]:
		p.ball("brass", Vector3(s * 0.815, 0, 0), 0.019, 10)
		p.tube("rope", PackedVector3Array([Vector3(s * 0.36, 0.010, 0), Vector3(0, 0.290, 0)]), 0.0036, 4)
	p.ball("brass", Vector3(0, 0.297, 0), 0.014, 8)
	return "lent_rod"


static func _pulley(k: Cd) -> String:
	if k.has_part("lent_pulley"):
		return "lent_pulley"
	var p := k.piece("lent_pulley", 22.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("brass", PackedVector2Array([v2(0.0, -0.010), v2(0.038, -0.010), v2(0.030, 0.0), v2(0.038, 0.010), v2(0.0, 0.010)]), 14)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.bx("iron", -0.011, -0.018, s * 0.015 - 0.002, 0.011, 0.064, s * 0.015 + 0.002, 0.0)
	return "lent_pulley"


## a pin in the rail by the door: the cord taken round it, the rest of the cord in a hank, a tassel of the robe's own colour. The rail's face is behind it, it looks to +z. Where the
## robe is out a counter of bone has been hung over it
static func _pin(k: Cd, kind: String, out: bool) -> String:
	var nm := "lent_pin_%s_%d" % [kind, int(out)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 16.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0, 0.070)))
	Parts.turn(p, "elm.g", [[0.0, -0.100], [0.010, -0.098], [0.011, -0.03], [0.015, 0.0], [0.010, 0.02], [0.013, 0.08], [0.017, 0.105], [0.010, 0.122], [0.0, 0.125]], 8, Vector3.ZERO)
	for j in 3:
		p.lathe("rope", PackedVector2Array([v2(0.010, 0.022 + 0.0095 * j), v2(0.0185, 0.027 + 0.0095 * j), v2(0.010, 0.032 + 0.0095 * j)]), 8)
	p.pop()
	p.bx("iron", -0.007, -0.010, 0.028, 0.007, 0.006, 0.066, 0.0, "n")
	for q: Array in [[0.030, 0.30, 0.0], [0.024, 0.34, 0.012]]:
		var l := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			l.append(Vector3(sin(a) * float(q[0]) + float(q[2]) * 0.5, -0.010 - float(q[1]) * 0.5 * (1.0 - cos(a)), 0.074 + float(q[2])))
		p.tube("rope", l, 0.0042, 4)
	Parts.tassel(p, ROBES[kind][2], Vector3(0.0, -0.075, 0.094), 0.80)
	if out:
		p.push(Transform3D(Basis(Vector3.RIGHT, 0.08), Vector3(0.0, 0.0, 0.092)))
		p.lathe_z("horn.w", Vector3.ZERO, 0.036, 0.006, 20, true)
		p.pop()
		p.tube("mu.wh", PackedVector3Array([Vector3(-0.004, 0.100, 0.088), Vector3(0.0, 0.034, 0.100)]), 0.0012, 4)
	return nm


# ------------------------------------------------------------------ a robe
## the i-th of n corners round a robe, as an angle: as many a hand's breadth in the middle of its breast as at its sides, or a fold falls between two of them
static func _turn(i: int, n: int) -> float:
	var h := n / 2
	var v := 1.0 - 2.0 * float(i if i <= h else n - i) / h
	var w := lerpf(v, sin(v * PI * 0.5), 0.6)
	var a := acos(clampf(signf(w) * pow(absf(w), 1.0 / 0.72), -1.0, 1.0))
	return a if i <= h else TAU - a


## one of a kind: n says which of its silks, and each silk was sewn by somebody else
static func _cut(k: Cd, kind: String, n: int) -> String:
	var silks: Array = ROBES[kind][0]
	var j := n % silks.size()
	return robe(k, silks[j], ROBES[kind][1], ROBES[kind][3], j % 3)


## spread on its rod (the origin), its wide sleeves held out, one side wrapped over the other, its front to +z; what it is lined with one sees from below. v: how the folds fall
static func robe(k: Cd, key: String, trim: String, lining: String, v: int) -> String:
	var nm := "lentrobe_%s_%d" % [key.get_slice("#", 1), v]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 64.0)
	var ph := v * 2.4
	var fold := func(x: float, t: float) -> float:
		return pow(t, 1.05) * (0.052 * sin(x * 18.0 + ph) + 0.026 * sin(x * 31.0 + ph * 2.1))
	var half := func(t: float) -> float:
		return lerpf(0.205, 0.400, pow(t, 0.80))
	var deep := func(t: float) -> float:
		return lerpf(0.020, 0.105, pow(t, 0.9))
	var body := func(t: float, a: float, grow: float) -> Vector3:
		var c := cos(a)
		var s := sin(a)
		var x: float = signf(c) * pow(absf(c), 0.72) * (float(half.call(t)) + grow)
		var back: float = 0.75 * float(fold.call(x * 0.87 + 0.16, t)) if s < -0.0001 else float(fold.call(x, t))      # (it falls otherwise behind than before)
		var zz: float = signf(s) * pow(absf(s), 0.80) * (float(deep.call(t)) + grow) + lerpf(float(fold.call(x, t)), back, smoothstep(0.0, 0.5, -s))
		return Vector3(x, -0.010 - (LONG - 0.010) * t - 0.018 * cos(x * 7.0 + ph) * t, zz)
	const N := 48
	var ring := func(t: float, grow: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		for i in N + 1:
			row.append(body.call(t, _turn(i % N, N), grow))
		return row
	var rows: Array = []
	var head := PackedVector3Array()
	for i in N + 1:
		head.append(Vector3((body.call(0.0, _turn(i % N, N), 0.0) as Vector3).x, 0.0145, 0.0))
	rows.append(head)
	for t: float in [0.0, 0.05, 0.14, 0.27, 0.42, 0.58, 0.74, 0.88, 1.0]:
		rows.append(ring.call(t, 0.0))
	p.sheet(key, rows, true, 1.0)
	var inner: Array = []
	for t: float in [0.42, 0.58, 0.74, 0.88, 0.9985]:
		inner.append(ring.call(t, -0.0060))
	p.sheet(lining, inner, true, 1.0)
	p.sheet(trim, [ring.call(0.972, 0.0030), ring.call(1.002, 0.0030)], true, 1.0)
	# the sleeves, open at the wrist, and there as deep as an arm is long
	for s: float in [-1.0, 1.0]:
		var arm := func(u: float, b: float, grow: float) -> Vector3:
			var low := -lerpf(0.26, 0.64, pow(u, 1.25)) * (1.0 - 0.10 * smoothstep(0.86, 1.0, u))
			var f := 0.5 - 0.5 * cos(b)
			return Vector3(s * lerpf(0.165, 0.775, u) - s * 0.045 * f * f * u, lerpf(0.0145, low, f) - grow * f, sin(b) * (0.016 + 0.034 * f + grow) + f * u * (0.022 * sin(u * 8.0 + ph + s) + 0.012 * sin(f * 6.0 + ph)))
		var tube := func(from: float, to: float, n: int, grow: float) -> Array:
			var out: Array = []
			for j in n + 1:
				var row := PackedVector3Array()
				for i in 19:
					row.append(arm.call(lerpf(from, to, float(j) / n), TAU * (i % 18) / 18.0, grow))
				out.append(row)
			return out
		p.sheet(key, tube.call(0.0, 1.0, 8, 0.0), true, s)
		p.sheet(lining, tube.call(0.625, 0.9985, 3, -0.0070), true, s)
		p.sheet(trim, tube.call(0.925, 1.004, 1, 0.0035), true, s)
	# its edges: from the neck across to the side and down to the hem; under it a hand's breadth of the other
	var on := func(x: float, t: float, grow: float) -> Vector3:
		var hw: float = half.call(t)
		var c := pow(clampf(absf(x) / hw, 0.0, 1.0), 1.0 / 0.72)
		return Vector3(x, -0.010 - (LONG - 0.010) * t - 0.018 * cos(x * 7.0 + ph) * t, pow(sqrt(maxf(0.0, 1.0 - c * c)), 0.80) * float(deep.call(t)) + float(fold.call(x, t)) + grow)
	for q: Array in [[1.0, -0.055, 0.0060, 0.155, 0.13], [-1.0, 0.165, 0.0105, 1.0, 0.27]]:
		var strip: Array = []
		for j in 21:
			var t := pow(j / 20.0, 1.25) * float(q[3])
			var x := lerpf(float(q[0]) * 0.082, q[1], smoothstep(-0.05, float(q[4]), t)) + 0.045 * t
			var row := PackedVector3Array()
			for i in 5:
				row.append(on.call(x + (i / 4.0 - 0.5) * 0.056, t, q[2]))
			strip.append(row)
		p.sheet(trim, strip, false, 1.0)
	p.tube(trim, PackedVector3Array([Vector3(-0.088, -0.014, 0.026), Vector3(-0.074, 0.020, 0.004), Vector3(-0.040, 0.030, -0.018), Vector3(0.0, 0.032, -0.024), Vector3(0.040, 0.030, -0.018), Vector3(0.074, 0.020, 0.004), Vector3(0.088, -0.014, 0.026)]), 0.014, 6, true)
	return nm


## the one that can be let down, and the glass it is let down before
static func _lend(z: Node3D, k: Cd, o: Vector3) -> void:
	var at := []
	for q: Array in places():
		if [q[3], q[4]] == LENT:
			at = q
	var x: float = at[0]
	var zz: float = at[1]
	var up: float = at[6]
	var from := atan2(-cos(at[2]), -sin(at[2]))
	const LOW_ := LONG + 0.05
	var kit := Cd.new()
	kit.put(_rod(kit), Transform3D.IDENTITY)
	kit.put(_cut(kit, "w", 0), Transform3D.IDENTITY)
	var put_ := func(t: float) -> Transform3D:
		var y := lerpf(up, LOW_, smoothstep(0.0, 1.0, t))
		return k.xf * Transform3D(Basis(Vector3.UP, lerpf(from, -PI, smoothstep(0.30, 1.0, t)) + 0.10 * sin(t * PI) * sin(t * 19.0)), o + Vector3(x, y, zz))
	var node: Node3D = z.mover("LentRobe", kit, put_.call(0.0))
	var line := Cd.new()
	line.tube("rope", PackedVector3Array([Vector3.ZERO, Vector3(0, 1, 0)]), 0.0042, 4)
	var cord: Node3D = z.mover("LentCord", line, k.xf * Transform3D(Basis.from_scale(Vector3(1, TOP - 0.195 - up - 0.30, 1)), o + Vector3(x, up + 0.30, zz)))
	var st := [0.0, 0.0]      # (how far down it is, where it is to go)
	z.tick(func(dt: float) -> void:
		if st[0] == st[1]:
			return
		st[0] = move_toward(st[0], st[1], dt / 5.5)
		var xf: Transform3D = put_.call(st[0])
		node.transform = xf
		var y := xf.origin.y + 0.30
		cord.transform = Transform3D(Basis.from_scale(Vector3(1, TOP - 0.195 + o.y - y, 1)), Vector3(xf.origin.x, y, xf.origin.z)))
	z.use(o + Vector3(x, 1.35, zz - 0.2), "Let one down", func() -> bool:
		st[1] = 1.0 if float(st[1]) < 0.5 else 0.0
		z.host.call("sound", "cloth", z.transform * (o + Vector3(x, 3.0, zz)), 0.5)
		return true, {"reach": 2.6, "id": "waiting.let"})
	# the glass: as high as somebody with his arms up, on two feet
	k.push(Transform3D(Basis.IDENTITY, o + Vector3(x, 0.0, zz - 1.95)))
	for s: float in [-1.0, 1.0]:
		k.bx("wal", s * 0.80 - 0.035, 0.0, -0.035, s * 0.80 + 0.035, 2.34, 0.035, 0.008, "b")
		k.bx("wal", s * 0.80 - 0.045, 0.0, -0.30, s * 0.80 + 0.045, 0.09, 0.30, 0.012, "b")
		k.ball("brass", Vector3(s * 0.80, 2.375, 0.0), 0.038, 14)
	for q: Array in [[0.16, 0.24], [2.20, 2.28]]:
		k.bx("wal", -0.765, q[0], -0.026, 0.765, q[1], 0.026, 0.006, "ew")
	k.bx("wal", -0.765, 0.24, -0.018, 0.765, 2.20, -0.004, 0.0, "ewtb")
	k.sol_box(-0.84, 0.0, -0.10, 0.84, 2.34, 0.10)
	k.pop()
	var Twin := load("res://citadel/cd_twin.gd") as Script
	Twin.call("glass", z, "LentGlass", Transform3D(Basis.IDENTITY, o + Vector3(x, 1.22, zz - 1.95 + 0.004)), 1.53, 1.96, AABB(Vector3(3.4, -0.5, -25.0), Vector3(17.0, 9.0, 13.0)))


# ------------------------------------------------------------------ on the walls
## the east wall: everybody who has had a robe on has been stood against it, and ticked off at the shoulder
static func _measure(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 194
	ticks = 0
	kept = 0
	const N := 900      # (these stand out; the many under them are one drawing: cd_stain.gdshader, kind 3)
	k.piece_of("stain.s", Vector3(-6.4, 0.72, 0.0016), Vector3(6.4, 0.72, 0.0016), Vector3(6.4, 1.80, 0.0016), Vector3(-6.4, 1.80, 0.0016), Rect2(-6.4, -0.385, 12.8, 1.08))
	for j in N:
		var y := rng.randfn(1.415, 0.072)
		if j % 9 == 0:
			y = rng.randf_range(0.78, 1.30)
		var x := rng.randf_range(-6.25, 6.25)
		var a := rng.randf_range(-0.05, 0.05)
		var w := rng.randf_range(0.040, 0.085)
		var red := j % 15 == 7
		_tick(k, "lw.#7c221c" if red else ["lw.#2c2722", "lw.#3a332b", "lw.#241f1c"][j % 3], x, y, a, w, 0.0040 + 0.0016 * rng.randf())
		ticks += 1
		kept += int(red)
	_tick(k, "lw.#2c2722", -1.1, 2.71, 0.02, 0.20, 0.0075)      # (and one of the Free Giants)
	ticks += 1


static func _tick(k: Cd, key: String, x: float, y: float, a: float, w: float, h: float) -> void:
	var d := Vector3(cos(a), sin(a), 0) * w * 0.5
	var u := Vector3(-sin(a), cos(a), 0) * h * 0.5
	var c := Vector3(x, y, 0.0022)
	k.quad(key, c - d - u * 0.6, c + d - u, c + d + u, c - d + u * 0.8, Vector3.BACK)


## the north wall: what they came in
static func _coats(k: Cd) -> void:
	const WOOL := ["4a3c2e", "575045", "3a3832", "64543e", "40352a", "4d483e", "58442f", "36302a", "665c4b"]
	const AT := [0, 1, 2, 4, 5, 6, 8, 9, 11]
	var x0 := -1.75
	k.bx("wal", x0 - 0.2, 1.74, 0.0, x0 + 11 * 0.72 + 0.2, 1.86, 0.026, 0.006, "n")
	k.bx("wal", x0 - 0.2, 2.10, 0.0, x0 + 11 * 0.72 + 0.2, 2.13, 0.30, 0.005, "n")
	for j in 5:
		var x := x0 + 0.36 + 0.72 * 2.5 * j
		k.bx("wal", x - 0.014, 1.90, 0.0, x + 0.014, 2.10, 0.20, 0.004, "nt")
	for j in 12:
		k.tube("wal", PackedVector3Array([Vector3(x0 + 0.72 * j, 1.80, 0.02), Vector3(x0 + 0.72 * j, 1.835, 0.13)]), 0.012, 8, true)
	for i in AT.size():
		var x := x0 + 0.72 * float(AT[i])
		k.put(Craft.robe(k, "wo.#" + str(WOOL[i]), ["wo.#2a2622", "wo.#3b2f26", "wo.#23282a"][i % 3], 1.16 + 0.07 * (i % 3)), Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.3)), Vector3(x, 1.80, 0.13)))
		match i % 4:
			0:
				k.put(Craft.hat(k, "wo.#" + str(["33415e", "5a2420", "3f4a34"][i % 3])), Transform3D(Basis(Vector3.UP, i * 0.9), Vector3(x + 0.05, 2.132, 0.16)))
			1:
				k.put(Craft.turban(k, "mu.#a39a86", "horn"), Transform3D(Basis(Vector3.UP, i * 0.5), Vector3(x, 2.132, 0.15)))
			3:
				k.put(Shed.basket(k, "linen", 0.15), Transform3D(Basis.IDENTITY, Vector3(x, 2.132, 0.16)))
		if i % 3 != 1:
			k.put(Sets.boots(k, ["le.#33261a", "le.#2a211a", "le.#3d2c1d"][i % 3]), Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 5.0)), Vector3(x + 0.03, 0.0, 0.26)))
	k.tube("elm.g", PackedVector3Array([Vector3(x0 + 0.72 * 3 - 0.05, 0.0, 0.30), Vector3(x0 + 0.72 * 3, 1.42, 0.035)]), 0.014, 8, true)
	k.tube("wal", PackedVector3Array([Vector3(x0 + 0.72 * 7 + 0.02, 0.0, 0.26), Vector3(x0 + 0.72 * 7, 1.20, 0.035), Vector3(x0 + 0.72 * 7 + 0.05, 1.27, 0.035), Vector3(x0 + 0.72 * 7 + 0.10, 1.24, 0.035)]), 0.013, 8, true)
	k.sol_box(x0 - 0.2, 0.0, 0.0, x0 + 11 * 0.72 + 0.2, 1.9, 0.30)


# ------------------------------------------------------------------ on the floor
## how low one is to bow: eleven lines on a post, and a cushion where the lowest is
static func _bow(k: Cd) -> void:
	const AT := [1.50, 1.385, 1.265, 1.14, 1.01, 0.875, 0.735, 0.59, 0.44, 0.285, 0.115]
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-6.7, 0.0, -2.75)))
	k.bx("basp", -0.20, 0.0, -0.17, 0.20, 0.055, 0.17, 0.010, "b")
	k.bx("blkw", -0.062, 0.055, -0.040, 0.062, 1.86, 0.040, 0.007, "b")
	k.bx("blkw", -0.085, 1.86, -0.060, 0.085, 1.90, 0.060, 0.010)
	k.ball("brass", Vector3(0, 1.945, 0), 0.045, 16, 0.9)
	for j in AT.size():
		var y: float = AT[j]
		k.bx("brass", -0.0632, y - 0.0025, -0.0412, 0.0632, y + 0.0025, 0.0412, 0.0)
		for i in j + 1:
			k.lathe_z("brass", Vector3(-0.050 + 0.0100 * i, y + 0.013, 0.0395), 0.0032, 0.0016, 7)
	k.put(Parts.cushion(k, "vt.#3a1524", 0.40, 0.30, 0.055, "sk.#8a6a24"), Transform3D(Basis(Vector3.UP, 0.06), Vector3(0.0, 0.030, 0.46)))
	k.sol_box(-0.10, 0.0, -0.10, 0.10, 1.9, 0.10)
	k.pop()


## two crooks of iron with a lantern on each, by the table and by the desks
static func _crooks(k: Cd) -> void:
	for q: Array in CROOKS:
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], 0.0, q[1])))
		k.lathe("iron", PackedVector2Array([v2(0.0, 0.030), v2(0.03, 0.030), v2(0.13, 0.016), v2(0.15, 0.0)]).duplicate(), 18)
		var l := PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, 1.92, 0)])
		for i in 9:
			var a := PI * i / 8.0
			l.append(Vector3(0.17 - 0.17 * cos(a), 1.92 + 0.17 * sin(a), 0))
		k.tube("iron", l, 0.011, 8, true)
		k.put(Parts.linen_lamp(k, 0.80, 0.34), Transform3D(Basis.IDENTITY, Vector3(0.34, 1.93, 0)))
		k.sol_cyl(Vector3.ZERO, 0.06, 1.9)
		k.pop()


# ------------------------------------------------------------------ who is waiting
## the wing in small, cut out of one board, and in it a figure for everybody who is in it at this moment; one of bone among them, for whoever is looking on. Nobody has ever seen
## one of them moved: they stand where they should whenever one looks at them again
static func _wing(z: Node3D, k: Cd, o: Vector3) -> void:
	const S := 1.0 / 58.0
	var mid := v2(-1.3, 0.5)      # (what lies in the board's middle, in the zone's axes)
	var c := o + Vector3(2.0, 0.816, 0.42)
	const W := 0.355
	const H := 0.465
	k.push(Transform3D(Basis.IDENTITY, c))
	k.bx("wal", -W - 0.012, 0.0, -H - 0.012, W + 0.012, 0.010, H + 0.012, 0.004, "b")
	var holes: Array = []
	for q: Array in [["felt", "wo.#6a2620"], ["tile", "wo.#23456e"], ["cabinet", "wo.#25523c"], ["glass", "wo.#cfc5ae"], ["back", "wo.#4b463e"], ["ushers", "wo.#8d7f63"], ["stair", "wo.#7a5a2a"], ["silver", "wo.#141d38"], ["ledge", "wo.#4a2140"], ["loggia", "wo.#b7a98a"]]:
		var poly := PackedVector2Array()
		for p: Vector2 in Rooms.rec(z, "waiting." + str(q[0]))["poly"]:
			poly.append((p - mid) * S)
		holes.append(poly)
		k.flat(q[1], poly, 0.012)
		for i in poly.size():
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var m := (a + b) * 0.5
			var n := v2(-(b - a).y, (b - a).x).normalized()
			if Geometry2D.is_point_in_polygon(m + n * 0.002, poly) == false:
				n = -n
			k.quad("elm.g", Vector3(a.x, 0.012, a.y), Vector3(b.x, 0.012, b.y), Vector3(b.x, 0.034, b.y), Vector3(a.x, 0.034, a.y), Vector3(n.x, 0, n.y))
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-W, -H, W, H), holes):
		k.flat("elm.g", q, 0.034)
	for e: float in [-1.0, 1.0]:
		k.bx("elm.g", minf(e * W, e * (W - 0.002)), 0.010, -H, maxf(e * W, e * (W - 0.002)), 0.034, H, 0.0, "tb")
		k.bx("elm.g", -W, 0.010, minf(e * H, e * (H - 0.002)), W, 0.034, maxf(e * H, e * (H - 0.002)), 0.0, "tb")
	k.pop()
	var men: Array = []
	for j in 19:
		var m := Cd.new()
		var key: String = "horn.w" if j == 0 else ["serp", "blkw", "copp.k", "rosso", "silv.d", "wal"][j % 6]
		m.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(0.0092, 0.0), v2(0.0095, 0.0022), v2(0.0066, 0.0050), v2(0.0046, 0.0120), v2(0.0058, 0.0200), v2(0.0066, 0.0245), v2(0.0034, 0.0275)]), 12)
		m.ball(key, Vector3(0, 0.0322, 0), 0.0058, 10, 1.0)
		var n: Node3D = z.mover("Waits%d" % j, m, k.xf * Transform3D(Basis.IDENTITY, c + Vector3(0, 0.012, 0)))
		n.visible = false
		men.append(n)
	# (where they stand before anybody has moved: as many as wait on a common morning)
	const FIRST := [[1.2, 0.0], [-9.5, -4.6], [-11.0, -4.4], [-6.2, 0.4], [-13.2, 1.4], [-9.55, -19.6], [-7.3, -18.1], [-10.75, 9.0], [-15.6, 17.6], [-7.0, 17.6]]
	var set_ := func(at: Array) -> void:
		for j in men.size():
			var n: Node3D = men[j]
			n.visible = j < at.size()
			if j < at.size():
				var p: Vector2 = (v2(at[j][0], at[j][1]) - mid) * S
				n.position = k.xf * (c + Vector3(clampf(p.x, -W + 0.012, W - 0.012), 0.012, clampf(p.y, -H + 0.012, H - 0.012)))
	set_.call(FIRST)
	var box := AABB(Vector3(-21.0, -0.6, -25.2), Vector3(41.6, 9.0, 51.4))
	var st := [0.0]
	z.tick(func(dt: float) -> void:
		st[0] = float(st[0]) + dt
		if float(st[0]) < 0.3 or z.host == null or z.host.get("cam") == null:
			return
		st[0] = 0.0
		var cam: Camera3D = z.host.get("cam")
		var here: Vector3 = z.transform.affine_inverse() * (z.host.call("eye_at") as Vector3)
		var there: Vector3 = z.host.call("there", z.transform * c)
		if here.distance_to(c) > 24.0 or (here.distance_to(c) < 9.0 and cam.is_position_in_frustum(there)):      # (somebody is looking)
			return
		var at: Array = [[here.x, here.z] if box.has_point(here) else FIRST[0]]
		var sim: Node = z.host.get("sim")
		if sim != null and sim.has_method("within"):
			for p: Vector3 in sim.call("within", z.transform * box):
				var q: Vector3 = z.transform.affine_inverse() * p
				if at.size() < men.size() and q.y < 3.0:
					at.append([q.x, q.z])
		else:
			at.append_array(FIRST.slice(1))
		set_.call(at))
	z.thing({"id": "waiting.wing", "p": c + Vector3(0, 0.03, 0), "kind": "look", "reach": 2.6})


# ================================================================== the bedding of the house
## a cloth to a winter, the newest first: [the stuff, how thick]. Fat years are a hand, lean ones a finger; where a Sultan came there is gold, and under it black for the one before
## (the reigns are as long as in the Hall of the Decree: cd_z_decree.gd REIGNS)
const WINTERS := [
	["ab.red", 0.140], ["da.#1f5a80", 0.130], ["br.pea", 0.130], ["da.#cbbb96", 0.115], ["da.#8e2434", 0.130], ["ab.green", 0.130], ["da.#57337c", 0.120], ["suz", 0.130], ["da.#17605c", 0.130],
	["da.#96331f", 0.120], ["ab.blue", 0.130], ["da.#d4c8ab", 0.110], ["da.#2f673e", 0.120], ["br.purp", 0.120], ["da.#7c1c3c", 0.120], ["da.#234a7c", 0.120], ["ab.gold", 0.120], ["da.#3d7a74", 0.110],
	["wo.#5d4a63", 0.050], ["wo.#6b5b48", 0.045], ["da.#8a2a28", 0.110], ["bed.gold", 0.150],
	["da.#151216", 0.080], ["da.#6d2430", 0.100], ["da.#8f8468", 0.090], ["da.#2b4f6e", 0.100], ["da.#5c6b3a", 0.090], ["da.#a08244", 0.090], ["br.arch", 0.100], ["da.#6a3a5e", 0.090], ["da.#b3a686", 0.080],
	["da.#7a2c22", 0.090], ["da.#2e5c58", 0.090], ["da.#3a3a5e", 0.080], ["da.#80562c", 0.080], ["bed.gold", 0.120],
	["da.#19161a", 0.060], ["wo.#7a6c58", 0.045], ["wo.#5c5248", 0.040], ["wo.#74664f", 0.045], ["bed.gold", 0.070],
	["da.#1d1a1d", 0.060], ["da.#6b4a48", 0.080], ["da.#5a6a72", 0.080], ["da.#8c7c5c", 0.075], ["da.#6e3b34", 0.080], ["da.#57664f", 0.075], ["da.#84704a", 0.070], ["da.#5c4a62", 0.075], ["da.#9a8e74", 0.070],
	["da.#4a5f66", 0.070], ["da.#74443a", 0.070], ["bed.gold", 0.085],
	["da.#231f21", 0.055], ["da.#7d6a52", 0.060], ["da.#5e4c40", 0.055]]
const BAYS := 7             # the rack they stand in: so many bays ...
const EACH := 3             # ... with so many piles in each
const PILE := 0.752         # a pile is so wide
const POST := 0.07
const DEEP := 0.62
const FOOT := 0.32          # the chest under them
const LOW := 4.93           # the ceiling before the rack, reeds on poles
const EDGE := -3.6          # ... which ends here; from here to the wall it is open to the glass
const STAIR := Vector2(8.5, 5.9)
const AIR := Vector2(7.5, 0.5)       # the slit over them: half as long, half as wide ...
const AIR_Z := -4.45                 # ... and where
const TAKEN := [13, 9]      # tonight's guests: which pile, how many from the top


static func bedding(z: Node3D, k: Cd, door: Dictionary) -> void:
	var s := Rooms.rec(z, "waiting.stair")
	var hole := Sets.well(v2(12.0, -7.459), v2(0, 1), 1.8, 5.634, 9.659, 2.6)
	Rooms.floor_(z, s, {"key": "cu.#8b8172", "wells": [hole]})
	Rooms.walls(z, s, {"wall_h": TOP, "bands": [[0.0, 0.12, "cu.#4a4640"], [0.12, 1.32, "lw.#3c5272"], [1.32, 1.37, "pt.ox"], [1.37, 99.0, "lime"]], "door": door})
	Rooms.shade_top(z, s["poly"], GLASS + 0.3)
	Sets.flight(z, Vector3(12.0, 0.0, -7.459), v2(0, 1), 1.8, 5.634, 9.659, {"key": "cu.gy", "wall": "lime", "head": 2.6})
	_well_balusters(k, hole, 0.0)
	var o := Rooms.p3(s, 0.0, 0.0, 0.0)
	k.push(Transform3D(Basis.IDENTITY, o))
	_poles(k)
	k.put(_rack(k), Transform3D(Basis.IDENTITY, Vector3(0, 0, -STAIR.y)))
	k.sol_box(-8.3, 0.0, -STAIR.y, 8.3, 5.6, -STAIR.y + DEEP + 0.06)
	k.bx("reedm", -7.9, 0.0, -5.02, 7.9, 0.012, -4.02, 0.0, "b")
	k.put(Craft.ladder(k, 5.0, 0.80), Transform3D(Basis.IDENTITY, Vector3(5.05, 0.0, -4.40)))
	k.sol_box(4.79, 0.0, -4.62, 5.31, 1.2, -4.36)
	_table(k)
	_airing(k)
	_stores_right(k)
	k.pop()
	Sets.shelves(z, s, 2, 4.4, 8.1, 2.4, ["lamps", "jars", "cloth"], {"wood": "wal"})
	Sets.shelves(z, s, 2, -8.1, -5.0, 2.4, ["cloth", "jars"], {"wood": "wal"})
	Sets.on(z, s, 2, func(_L: float) -> void: _beaters(k))
	z.area(o + Vector3(0.0, GLASS - 0.08, AIR_Z), Vector3.DOWN, AIR.x * 2.0 - 0.1, AIR.y * 2.0 - 0.06, DAY, 1.0, 12.0, {"role": "day", "shadow": true, "gi": 1.8, "spec": 0.0, "fog": 0.9, "name": "QuiltSlit"})
	z.omni(o + Vector3(-1.6, 3.6, 1.6), DAY, 0.22, 9.5, {"role": "day", "spec": 0.0, "nogi": true, "fog": 0.0})
	Sets.hung(z, s, "linen", -3.4, -1.4, 4.78, 1.9, 1.7, 9.0, {"key": "iron", "role": {"role": "eve", "by": 0.14}, "shadow": true})
	Sets.hung(z, s, "linen", 3.6, -1.4, 4.78, 1.9, 1.7, 9.0, {"key": "iron", "role": {"role": "eve", "by": 0.14}, "shadow": true})
	Sets.hung(z, s, "linen", 0.1, 4.4, 4.78, 2.0, 1.3, 8.0, {"key": "iron", "role": {"role": "eve", "by": 0.30}})
	z.probe(o + Vector3(0, 2.4, 1.1), Vector3(17.2, 5.2, 9.8), {"box": true, "interior": true})
	z.probe(o + Vector3(0, 3.6, -4.7), Vector3(17.2, 8.0, 2.6), {"box": true, "interior": true})
	z.thing({"id": "waiting.quilts", "p": o + Vector3(-1.2, 1.7, -5.2), "kind": "look", "reach": 4.0})
	z.thing({"id": "waiting.beaters", "p": o + Vector3(0.0, 1.3, STAIR.y - 0.1), "kind": "look", "reach": 3.0})


## six posts, three beams, poles laid over them and reeds on the poles; before the rack it stops, and the wall goes on up to the glass
static func _poles(k: Cd) -> void:
	k.flat("reedm", Cd.rect2(-STAIR.x, EDGE, STAIR.x, STAIR.y), LOW, false)
	for j in 37:
		var x := -STAIR.x + 0.24 + (STAIR.x * 2.0 - 0.48) * j / 36.0
		var w := 0.016 * sin(j * 5.3)
		var rr := 0.060 + 0.008 * sin(j * 2.9)
		k.tube("elm.g", PackedVector3Array([Vector3(x, LOW - rr, EDGE), Vector3(x + w, LOW - rr, 0.6), Vector3(x - w, LOW - rr, 3.4), Vector3(x + w * 0.5, LOW - rr, STAIR.y)]), rr, 8)
	for q: Array in [[EDGE, 0.15, 0.36], [0.4, 0.13, 0.30], [3.4, 0.13, 0.30]]:
		k.bx("beam.k", -STAIR.x, LOW - 0.13 - float(q[2]), float(q[0]) - float(q[1]), STAIR.x, LOW - 0.115, float(q[0]) + float(q[1]), 0.012, "ew")
		for x: float in [-3.4, 3.6]:
			var y := LOW - 0.13 - float(q[2])
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, q[0])))
			k.bx("beam.k", -0.62, y - 0.10, -0.10, 0.62, y, 0.10, 0.018, "t")
			k.bx("beam.k", -0.36, y - 0.20, -0.10, 0.36, y - 0.10, 0.10, 0.018, "t")
			k.bx("basp", -0.19, 0.0, -0.19, 0.19, 0.13, 0.19, 0.012, "b")
			k.bx("lq.#4a211d", -0.105, 0.13, -0.105, 0.105, 1.32, 0.105, 0.022, "tb")
			k.bx("beam.k", -0.10, 1.32, -0.10, 0.10, y - 0.20, 0.10, 0.022, "tb")
			k.sol_box(-0.12, 0.0, -0.12, 0.12, y, 0.12)
			k.pop()
	# the wall over the front beam, and the ceiling with the slit in it
	k.quad("lime", Vector3(-STAIR.x, LOW - 0.12, EDGE - 0.12), Vector3(STAIR.x, LOW - 0.12, EDGE - 0.12), Vector3(STAIR.x, TOP, EDGE - 0.12), Vector3(-STAIR.x, TOP, EDGE - 0.12), Vector3.FORWARD)
	var slit := Cd.rect2(-AIR.x, AIR_Z - AIR.y, AIR.x, AIR_Z + AIR.y)
	for q: PackedVector2Array in Rooms.cut(Cd.rect2(-STAIR.x, -STAIR.y, STAIR.x, EDGE - 0.12), [slit]):
		k.flat("lime", q, TOP, false)
	for e: float in [-1.0, 1.0]:
		k.quad("lime", Vector3(-AIR.x, TOP, AIR_Z + e * AIR.y), Vector3(AIR.x, TOP, AIR_Z + e * AIR.y), Vector3(AIR.x, GLASS, AIR_Z + e * AIR.y), Vector3(-AIR.x, GLASS, AIR_Z + e * AIR.y), Vector3(0, 0, -e))
		k.quad("lime", Vector3(e * AIR.x, TOP, AIR_Z - AIR.y), Vector3(e * AIR.x, TOP, AIR_Z + AIR.y), Vector3(e * AIR.x, GLASS, AIR_Z + AIR.y), Vector3(e * AIR.x, GLASS, AIR_Z - AIR.y), Vector3(-e, 0, 0))
	k.flat("gl.sky", slit, GLASS - 0.02, false)
	for j in 14:
		var x := -AIR.x + AIR.x * 2.0 * j / 13.0
		k.bx("iron", x - 0.016, GLASS - 0.07, AIR_Z - AIR.y, x + 0.016, GLASS - 0.02, AIR_Z + AIR.y, 0.0, "t")


## the rack: its back is the origin's wall, it looks to +z
static func _rack(k: Cd) -> String:
	if k.has_part("juk"):
		return "juk"
	var p := k.piece("juk", 60.0)
	var W := BAYS * (EACH * PILE + POST) + POST
	var x0 := -W * 0.5
	var rng := RandomNumberGenerator.new()
	rng.seed = 56
	# the chest it stands on, with drawers for lavender
	p.bx("wal", x0 - 0.03, 0.05, 0.0, -x0 + 0.03, FOOT, DEEP + 0.05, 0.010, "nb")
	p.bx("blkw", x0, 0.0, 0.0, -x0, 0.05, DEEP - 0.02, 0.0, "nbt")
	for b in BAYS:
		var a := x0 + POST + b * (EACH * PILE + POST)
		for j in 2:
			var c := a + EACH * PILE * (0.25 + 0.5 * j)
			p.bx("cdr", c - 0.52, 0.095, DEEP + 0.05, c + 0.52, 0.28, DEEP + 0.060, 0.004, "n")
			p.tube("brass", PackedVector3Array([Vector3(c - 0.035, 0.20, DEEP + 0.062), Vector3(c - 0.028, 0.165, DEEP + 0.082), Vector3(c + 0.028, 0.165, DEEP + 0.082), Vector3(c + 0.035, 0.20, DEEP + 0.062)]), 0.004, 6)
	folds = 0
	winters = WINTERS.size()
	golds = WINTERS.filter(func(q: Array) -> bool: return q[0] == "bed.gold").size()
	var least := 99.0
	for c in BAYS * EACH:
		var x := x0 + POST + float(c) * PILE + float(c / EACH) * POST
		var y := FOOT
		var from: int = TAKEN[1] if c == TAKEN[0] else 0
		for i in range(WINTERS.size() - 1, from - 1, -1):
			var t: float = WINTERS[i][1]
			t *= 1.0 + 0.15 * (0.6 * sin(c * 0.52 + i * 0.9) + 0.4 * sin(c * 0.21 + i * 2.3 + 1.0)) + rng.randf_range(-0.05, 0.05)
			var key: String = WINTERS[i][0]
			if rng.randf() < 0.022 and key != "bed.gold":      # (one that had to be replaced)
				key = WINTERS[clampi(i + rng.randi_range(-6, 6), 0, WINTERS.size() - 1)][0]
			quilt(p, key, x + 0.006 + rng.randf() * 0.006, x + PILE - 0.006 - rng.randf() * 0.006, 0.03, DEEP - 0.02 + rng.randf_range(-0.014, 0.014), y, t, rng, i == from or i < from + 2)
			y += t
			folds += 1
		least = minf(least, y)
		p.quad("blkw", Vector3(x, FOOT, DEEP - 0.13), Vector3(x + PILE, FOOT, DEEP - 0.13), Vector3(x + PILE, y - 0.06, DEEP - 0.13), Vector3(x, y - 0.06, DEEP - 0.13), Vector3.BACK)
	for b in BAYS + 1:
		var a := x0 + b * (EACH * PILE + POST)
		p.bx("wal", a, FOOT, 0.02, a + POST, TOP, DEEP - 0.045, 0.006, "tbn")
	for q: float in [6.35]:
		p.bx("wal", x0, q, 0.30, -x0, q + 0.10, 0.40, 0.008, "ew")
	return "juk"


## one of them, folded in four: from x0 to x1, its back at z0 and its folds at z1, lying at y, t thick. open: something of its top is to be seen
static func quilt(p: Cd, key: String, x0: float, x1: float, z0: float, z1: float, y: float, t: float, rng: RandomNumberGenerator, open: bool, ends := false) -> void:
	var w := x1 - x0
	var bulge := minf(0.030, t * 0.26)
	var line: Array = []
	if t > 0.058:
		line = [[-bulge, 0.0], [-bulge * 0.30, 0.09], [0.0, 0.24], [-bulge * 0.35, 0.42], [-bulge * 0.95, 0.495], [-bulge * 0.35, 0.57], [0.0, 0.75], [-bulge * 0.30, 0.91], [-bulge * 1.1, 1.0]]
	else:
		line = [[-bulge, 0.0], [-bulge * 0.2, 0.22], [0.0, 0.5], [-bulge * 0.2, 0.78], [-bulge, 1.0]]
	if open:
		line.append([-(z1 - z0) * 0.45, 1.03])
		line.append([-(z1 - z0), 1.0])
	const AT := [0.0, 0.035, 0.24, 0.5, 0.76, 0.965, 1.0]
	const SOFT := [1.0, 0.25, 0.0, 0.0, 0.0, 0.25, 1.0]
	var a := rng.randf() * TAU
	var rows: Array = []
	for q: Array in line:
		var row := PackedVector3Array()
		for i in AT.size():
			var u: float = AT[i]
			var e: float = SOFT[i]
			row.append(Vector3(x0 + w * u, y + t * lerpf(float(q[1]), 0.5, e * 0.16) + 0.0035 * sin(u * 7.0 + a) * float(q[1]), z1 + float(q[0]) - e * bulge * 0.7 + 0.004 * sin(u * 5.0 + a * 2.0)))
		rows.append(row)
	var b := p.buf(key)
	var n: int = b.u.size()
	p.sheet(key, rows, false, 1.0)
	var off := Vector2(rng.randf(), rng.randf())
	for i in range(n, b.u.size()):
		b.u[i] += off
	if ends:
		for s: int in [0, AT.size() - 1]:
			var f := PackedVector3Array()
			for row: PackedVector3Array in rows:
				f.append(row[s])
			f.append(Vector3(f[0].x, y, z0))
			p.face(key, f, Vector3(-1.0 if s == 0 else 1.0, 0, 0))


## where they are shaken out and folded: a broad table with a mat on it; and what has been taken down for tonight, the newest at the bottom
static func _table(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.02), Vector3(6.05, 0.0, -1.25)))
	for x: float in [-1.20, 1.20]:
		for zz: float in [-0.62, 0.62]:
			k.bx("wal", x - 0.045, 0.0, zz - 0.045, x + 0.045, 0.70, zz + 0.045, 0.008, "b")
	k.bx("wal", -1.32, 0.70, -0.74, 1.32, 0.755, 0.74, 0.010)
	k.bx("wal", -1.18, 0.58, -0.65, 1.18, 0.68, -0.61, 0.0, "t")
	k.bx("wal", -1.18, 0.58, 0.61, 1.18, 0.68, 0.65, 0.0, "t")
	k.bx("reedm", -1.28, 0.755, -0.70, 1.28, 0.764, 0.70, 0.0, "b")
	k.sol_box(-1.32, 0.0, -0.74, 1.32, 0.76, 0.74)
	var p := k.piece("juk_taken", 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var y := 0.0
	for i: int in TAKEN[1]:
		if i == 5:
			y = 0.0
		var x := -0.40 if i < 5 else 0.42
		quilt(p, WINTERS[i][0], x - 0.365, x + 0.365, -0.31, 0.29 + 0.012 * sin(i * 3.0), y, float(WINTERS[i][1]) * 1.12, rng, true, true)
		y += float(WINTERS[i][1]) * 1.12
	k.put("juk_taken", Transform3D(Basis(Vector3.UP, PI), Vector3(-0.42, 0.764, -0.30)))
	k.pop()


## three rails under the ceiling, and on them what is being aired
static func _airing(k: Cd) -> void:
	for q: Array in [[1.75, 2.62, "ab.gold", 0.05], [2.55, 2.70, "br.arch", -0.12], [4.45, 2.66, "da.#7c2438", 0.10]]:
		var zz: float = q[0]
		var y := 3.62
		k.tube("bamb.o", PackedVector3Array([Vector3(4.0, y, zz), Vector3(8.0, y, zz)]), 0.022, 10, true)
		for x: float in [4.35, 7.65]:
			k.tube("rope", PackedVector3Array([Vector3(x, y + 0.02, zz), Vector3(x, LOW - 0.10, zz)]), 0.006, 5)
		var x0 := 4.75 + float(q[3])
		const W := 2.35
		var low: float = q[1]
		var rows: Array = []
		var line: Array = []
		for j in 6:
			line.append([0.040 - 0.012 * j / 5.0, lerpf(low, y - 0.02, j / 5.0)])
		for j in range(1, 6):
			var a := PI * j / 6.0
			line.append([cos(a) * 0.030, y + sin(a) * 0.030])
		for j in 6:
			line.append([-0.028 - 0.012 * j / 5.0, lerpf(y - 0.02, low + 0.10, j / 5.0)])
		for l: Array in line:
			var row := PackedVector3Array()
			for i in 25:
				var u := i / 24.0
				var hang := clampf((y - float(l[1])) / 1.0, 0.0, 1.0)
				row.append(Vector3(x0 + W * u, float(l[1]) - 0.05 * hang * sin(u * PI) + 0.012 * hang * sin(u * 13.0), zz + float(l[0]) + signf(float(l[0])) * 0.030 * hang * sin(u * 21.0 + float(q[3]) * 9.0)))
			rows.append(row)
		k.sheet(q[2], rows, false, 1.0, true)


## what the house is beaten with in spring: each is one long cane, and no two are knotted alike
static func _beaters(k: Cd) -> void:
	k.bx("wal", -2.05, 1.62, 0.0, 2.05, 1.69, 0.022, 0.005, "n")
	for j in 9:
		var x := -1.84 + 0.46 * j
		k.tube("iron", PackedVector3Array([Vector3(x, 1.655, 0.02), Vector3(x, 1.645, 0.055), Vector3(x, 1.665, 0.062)]), 0.004, 5, true)
		var l := PackedVector3Array()
		var n: int = [5, 7, 3, 8, 5, 7, 9, 5, 7][j]
		var m: int = [2, 3, 2, 3, 3, 2, 4, 4, 4][j]
		var R := 0.150
		for i in 97:
			var t := TAU * i / 96.0
			# (a curve that goes m times round while it swings n times in and out: a knot in a ring)
			var a := t * m
			var r := R * (0.62 + 0.38 * cos(t * n))
			l.append(Vector3(x + sin(a) * r, 0.99 + cos(a) * r * 1.15, 0.032 + 0.009 * sin(t * n + 0.6)))
		k.tube("cane", l, 0.0072, 6)
		k.tube("cane", PackedVector3Array([Vector3(x - 0.006, 1.155, 0.030), Vector3(x - 0.005, 1.640, 0.036)]), 0.0080, 6, true)
		k.tube("cane", PackedVector3Array([Vector3(x + 0.009, 1.155, 0.030), Vector3(x + 0.008, 1.640, 0.036)]), 0.0080, 6, true)
		for y: float in [1.19, 1.34, 1.58]:
			k.tube("rope", PackedVector3Array([Vector3(x + 0.001, y - 0.014, 0.032), Vector3(x + 0.001, y + 0.014, 0.034)]), 0.0165, 8)


## real 3D walnut posts and turned balusters round the stair well (replaces jali mesh that moires across the room)
static func _well_balusters(k: Cd, hole: PackedVector2Array, y: float) -> void:
	const H := 1.00
	var pts := PackedVector3Array([Vector3(hole[0].x, y, hole[0].y), Vector3(hole[3].x, y, hole[3].y), Vector3(hole[2].x, y, hole[2].y), Vector3(hole[1].x, y, hole[1].y)])
	for j in pts.size() - 1:
		var a := pts[j]
		var b := pts[j + 1]
		var d := b - a
		var L := Vector2(d.x, d.z).length()
		var dir := d / maxf(L, 1e-4)
		var side := Vector3(dir.z, 0, -dir.x).normalized()
		var yaw := atan2(-d.z, d.x)
		var bays := maxi(1, roundi(L / 2.2))
		for q in bays + (1 if j == pts.size() - 2 else 0):
			var p := a.lerp(b, float(q) / bays)
			k.push(Transform3D(Basis(Vector3.UP, yaw), p))
			k.bx("beam.k", -0.065, 0.0, -0.065, 0.065, H + 0.04, 0.065, 0.010, "b")
			k.bx("wal", -0.082, H + 0.038, -0.082, 0.082, H + 0.072, 0.082, 0.008)
			k.taper("iron", Cd.rect2(-0.055, -0.055, 0.055, 0.055), H + 0.072, Cd.rect2(-0.010, -0.010, 0.010, 0.010), H + 0.112, {})
			k.pop()
		# top handrail, bottom curb rail, and real solid walnut balusters every ~17 cm
		var mid := (a + b) * 0.5
		k.push(Transform3D(Basis(Vector3.UP, yaw), mid))
		k.bx("wal", -L * 0.5 + 0.05, H - 0.075, -0.055, L * 0.5 - 0.05, H, 0.055, 0.010)
		k.bx("beam.k", -L * 0.5 + 0.05, 0.0, -0.050, L * 0.5 - 0.05, 0.11, 0.050, 0.006, "b")
		var nb := maxi(3, int((L - 0.20) / 0.17))
		for bi in nb:
			var bx := lerpf(-L * 0.5 + 0.15, L * 0.5 - 0.15, (bi + 0.5) / nb)
			k.bx("wal", bx - 0.018, 0.11, -0.018, bx + 0.018, H - 0.075, 0.018, 0.005, "tb")
		k.pop()
		k.sol_hull(PackedVector3Array([a + side * 0.09, a - side * 0.09, b + side * 0.09, b - side * 0.09, a + side * 0.09 + Vector3(0, 1.1, 0), a - side * 0.09 + Vector3(0, 1.1, 0), b + side * 0.09 + Vector3(0, 1.1, 0), b - side * 0.09 + Vector3(0, 1.1, 0)]))


## the right half of the bedding store: a camphor chest between the posts with folded quilts, an airing horse beside the stair rail, and a low bedding bench with rolled coverlets
static func _stores_right(k: Cd) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 813
	# 1. cedar & iron-strapped camphor chest between the west posts (-3.4, 0.4) and (-3.4, 3.4), with stacked quilts on its lid
	k.push(Transform3D(Basis.IDENTITY, Vector3(-3.4, 0.0, 1.9)))
	k.bx("cdr", -0.44, 0.06, -0.92, 0.44, 0.64, 0.92, 0.010, "b")
	k.bx("wal", -0.47, 0.64, -0.95, 0.47, 0.70, 0.95, 0.010)
	k.bx("blkw", -0.41, 0.0, -0.88, 0.41, 0.06, 0.88, 0.0, "tb")
	for sz: float in [-0.66, 0.0, 0.66]:
		k.bx("iron", -0.452, 0.06, sz - 0.022, 0.452, 0.65, sz + 0.022, 0.0, "tb")
	for i in 4:
		quilt(k, WINTERS[2 + i * 3][0], -0.36, 0.36, -0.74, -0.08, 0.70 + 0.082 * i, 0.080, rng, i == 3, true)
	for i in 3:
		quilt(k, WINTERS[18 + i * 4][0], -0.34, 0.34, 0.10, 0.74, 0.70 + 0.086 * i, 0.084, rng, i == 2, true)
	k.sol_box(-0.48, 0.0, -0.96, 0.48, 1.05, 0.96)
	k.pop()
	# 2. low walnut airing horse angled in the middle-right bay, clear of the doorway and stair rail, draped with two heavy coverlets
	k.push(Transform3D(Basis(Vector3.UP, 0.22), Vector3(-2.05, 0.0, -1.25)))
	for sz: float in [-0.76, 0.76]:
		k.bx("wal", -0.36, 0.0, sz - 0.035, 0.36, 0.065, sz + 0.035, 0.008, "b")
		k.bx("wal", -0.032, 0.06, sz - 0.032, 0.032, 1.24, sz + 0.032, 0.008, "b")
	k.tube("wal", PackedVector3Array([Vector3(0.0, 1.20, -0.82), Vector3(0.0, 1.20, 0.82)]), 0.026, 8, true)
	k.tube("wal", PackedVector3Array([Vector3(0.0, 0.32, -0.76), Vector3(0.0, 0.32, 0.76)]), 0.018, 6, true)
	for q: Array in [[-0.64, -0.02, "ab.gold", 0.36], [0.06, 0.66, "da.#74443a", 0.44]]:
		var rows: Array = []
		var prof := [[-0.08, float(q[3])], [-0.05, 0.84], [-0.034, 1.18], [0.0, 1.235], [0.034, 1.18], [0.055, 0.84], [0.085, float(q[3]) + 0.06]]
		for pr: Array in prof:
			var row := PackedVector3Array()
			for j in 9:
				var u := float(j) / 8.0
				var zz := lerpf(float(q[0]), float(q[1]), u)
				var sag := 0.018 * sin(u * PI * 3.0) * (1.0 - clampf((float(pr[1]) - 0.4) / 0.85, 0.0, 1.0))
				row.append(Vector3(float(pr[0]) + sag, float(pr[1]) - 0.025 * sin(u * PI), zz))
			rows.append(row)
		k.sheet(str(q[2]), rows, false, 1.0, true)
	k.sol_box(-0.38, 0.0, -0.82, 0.38, 1.25, 0.82)
	k.pop()
	# 3. low slatted bedding bench along the south-west bay with rolled felt blankets and a stacked bundle
	k.push(Transform3D(Basis.IDENTITY, Vector3(-5.0, 0.0, 3.85)))
	for sx: float in [-1.20, 0.0, 1.20]:
		for sz: float in [-0.36, 0.36]:
			k.bx("wal", sx - 0.036, 0.0, sz - 0.036, sx + 0.036, 0.44, sz + 0.036, 0.006, "b")
	k.bx("wal", -1.32, 0.44, -0.44, 1.32, 0.49, 0.44, 0.008)
	k.bx("reedm", -1.26, 0.49, -0.40, 1.26, 0.502, 0.40, 0.0, "b")
	for ri in 3:
		var rx := -0.95 + 0.34 * ri
		k.tube(["da.#4a5f66", "da.#8c7c5c", "da.#6e3b34"][ri], PackedVector3Array([Vector3(rx, 0.615, -0.34), Vector3(rx, 0.615, 0.34)]), 0.112, 12, true)
		k.tube("rope", PackedVector3Array([Vector3(rx, 0.615, -0.18), Vector3(rx, 0.615, -0.165)]), 0.116, 12)
		k.tube("rope", PackedVector3Array([Vector3(rx, 0.615, 0.165), Vector3(rx, 0.615, 0.18)]), 0.116, 12)
	for i in 4:
		quilt(k, WINTERS[34 + i * 2][0], 0.14, 0.92, -0.34, 0.32, 0.502 + 0.078 * i, 0.076, rng, i == 3, true)
	k.sol_box(-1.34, 0.0, -0.46, 1.34, 0.86, 0.46)
	k.pop()
