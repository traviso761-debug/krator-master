extends RefCounted
## WHAT A HUNDRED AND TEN PEOPLE HAVE DONE TO THEIR HILL in nine hundred years, as one sees it from the road, from the courts' edge and from the crown
## (PLAN.md, section 11): the heaps of stones that keep the road in snow, the lamp at its last bend; what the stable throws out through the wall, and what the
## guard does over it; winter's fuel against the south wall; the kitchen's yard door, its wood, and the ash it has tipped down the west side since there was a
## kitchen; what has come off the rock, lying where such things lie; and grass wherever nothing of the kind has happened. All of it in the shell's zone, in the
## world's axes, and out of everybody's reach. The road, the goats' ways and the colour of the ash are written on the land itself (bn_land.gd, `marks`).

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const P := preload("res://black_ninth/bn_props.gd")
const Crag := preload("res://black_ninth/bn_crag.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const Herbs := preload("res://black_ninth/bn_herbs.gd")
const Beds := preload("res://black_ninth/bn_beds.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const BnPlan := preload("res://black_ninth/bn_plan.gd")

const LAMP := Vector3(38.3, 0.0, 265.4)      # at the last bend, on its outer side (its height is the land's)


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func h1(i: int, s := 0) -> float:
	return P.h1(i, s)


## what grows in the cold and the dry, and what lies about (for the gorge as well). Dry grass is straw, as pale as the soil it stands in: a third as
## pale, each tuft was a hole in the hill, and half as pale again it was an artichoke
static func stuffs(m: RefCounted) -> void:
	for row: Array in [["hl.ichu", "ichu", 1.0, 3, 0.0, "7f7765", 0.7, 0.85], ["hl.gold", "grass.dry", 1.0, 3, 0.0, "99a294", 0.7, 0.9], ["hl.feather", "stipa", 1.0, 3, 0.0, "807c6c", 0.7, 0.75],
			["hl.salt", "saltbush", 1.0, 3, 0.0, "868a84", 0.5, 0.75], ["hl.thorn", "tumble", 1.0, 3, 0.0, "78736d", 0.4, 0.75], ["hl.pine", "krummholz", 0.0, 1, 0.0, "7c8478", 0.3, 0.7], ["hl.yak", "beard", 2.0, 3, 0.0, "100e10", 0.3, 0.0]]:
		if (m.get("added") as Dictionary).has(row[0]):
			BnMats.again(m, row[0])
		else:
			m.call("add", row[0], Herbs.leaf(m, row, {"sway": 0.012 if row[0] == "hl.pine" else (0.05 if float(row[2]) < 1.5 else 0.09)}))
	BnMats.variant(m, "n.rock", "n.rockr", {"rime": 0.20, "rime_from": V(0.70, 0.98), "wet": 0.1})      # (what lies about: the wind keeps it bare)
	BnMats.variant(m, "n.rock", "n.rockw", {"rime": 0.16, "rime_from": V(0.80, 1.02), "wet": 0.0, "tile": 1.3, "beds": 0.9})      # (what somebody has piled)


static func materials(m: RefCounted) -> void:
	stuffs(m)
	BnMats.variant(m, "n.cinder", "hl.ash", {"tint": Vector3(1.75, 1.72, 1.66), "tile": 3.4, "loose": true, "macro_k": 1.0})      # (ash is grey; at a sixth of this the heap was a black cloth laid over the rock)
	BnMats.variant(m, "n.straw", "hl.muck", {"tint": Vector3(0.20, 0.145, 0.105), "tile": 1.3, "nscale": 1.3})      # (the same in bn_court_bits.gd)
	BnMats.variant(m, "n.straw", "hl.fold", {"tint": Vector3(0.36, 0.29, 0.23), "tile": 1.3, "nscale": 1.3})      # (the distant goats' fold on the pale dawn plain)
	BnMats.variant(m, "c.black", "hl.tent", {"gain": 3.4, "tint": "b6a496"})
	Beds.stain(m, "hl.run", {"col": W(0.030, 0.020, 0.012), "k": 0.85, "rough": 0.55, "kind": 0})


static func build(z: Node3D, k: Kit) -> void:
	_road(z, k)
	_fold(z, k)
	_ice(z, k)
	_stable(z, k)
	_guard(k)
	_fuel(k)
	_kitchen(z, k)
	_underfoot(k)
	_stones(k)
	_ledges(k)
	_grass(k)


# ------------------------------------------------------------------ the road
## a heap of stones with a post in it, a head taller than a man (part): four and a half metres with its flag
static func _mark(k: Kit, v: int) -> String:
	var nm := "hill_mark_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := -0.3
	for c in 9:
		var t := c / 8.0
		var r := lerpf(1.02, 0.20, pow(t, 0.8)) * (0.94 + 0.12 * h1(c, v + 5))
		var hh := lerpf(0.30, 0.17, t)
		var n := 7 - int(t * 2.0)
		var a := PackedVector2Array()
		var b := PackedVector2Array()
		var at := V(h1(c, v + 7) - 0.5, h1(c, v + 9) - 0.5) * 0.16
		for j in n:
			var q := TAU * (j + 0.55 * (h1(c * 9 + j, v) - 0.5)) / n + 1.1 * c + v
			var d := V(cos(q), sin(q)) * r * (0.86 + 0.26 * h1(c * 9 + j, v + 3))
			a.append(at + d)
			b.append(at + d * 0.90)
		p.taper("n.rockw", a, y, b, y + hh, {})
		y += hh * 0.93
	return nm


static func _road(z: Node3D, k: Kit) -> void:
	var g: Script = load("res://black_ninth/bn_z_gorge.gd")
	var way := Land.smoothed(Land.ROAD)
	var l := 0.0
	var next := 18.0
	var i := 0
	for j in range(1, way.size()):
		l += way[j].distance_to(way[j - 1])
		if l < next:
			continue
		next += 60.0
		var u := (way[j] - way[j - 1]).normalized()
		var s := 1.0 if i % 2 == 0 else -1.0
		var p := way[j] + V(-u.y, u.x) * s * 3.5
		var at := W(p.x, Land.ground(p.x, p.y) - 0.10, p.y)
		k.put(_mark(k, i % 3), k.at(at, 1.7 * i))
		k.put(str(g.call("_calm", k, g.call("_darchor", k))), k.at(at + W(0, 1.1, 0), 2.2 + 0.4 * h1(i, 95)))
		i += 1
	# the lamp at the last bend: whoever has got this far has been seen, and it is only polite
	var y := Land.ground(LAMP.x, LAMP.z, true)
	var at := W(LAMP.x, y, LAMP.z)
	for j in 11:
		var a := TAU * j / 11.0
		k.put(str(g.call("_rough", k, j % 6)), Transform3D(Basis(Vector3.UP, -a + 0.3 * h1(j, 31)).scaled(Vector3.ONE * lerpf(0.75, 1.05, h1(j, 32))), at + W(cos(a) * 0.78, 0.06 + 0.10 * h1(j, 33), sin(a) * 0.78)))
	k.put(O.stonelamp(k, "p.oil"), Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3.ONE * 1.45), at + W(0, 0.10, 0)))
	z.call("lights_too", z.call("lit", z.call("omni", at + W(0, 2.15, 0), Color(1.0, 0.60, 0.28), 5.0, 17.0, {"fog": 0.35, "spec": 0.15, "att": 1.0, "nogi": true, "name": "LampBend"}), "night", 0.45), ["gorge"])


## a fire on the land in a ring of stones, and as far as it reaches (nobody comes near it: from the tower it is a warm place on the floor of the hollow)
static func _fire(z: Node3D, k: Kit, at: Vector3, e: float, nm: String) -> void:
	var g: Script = load("res://black_ninth/bn_z_gorge.gd")
	for j in 9:
		var a := TAU * j / 9.0
		k.put(str(g.call("_rough", k, j % 6)), Transform3D(Basis(Vector3.UP, -a + 0.4 * h1(j, 41)).scaled(Vector3.ONE * lerpf(0.45, 0.65, h1(j, 42))), at + W(cos(a) * 0.62, 0.05, sin(a) * 0.62)))
	k.lathe_at("g.ember", V(at.x, at.z), PackedVector2Array([V(0.46, at.y + 0.02), V(0.26, at.y + 0.13), V(0.0, at.y + 0.16)]), 10)
	var fl := O.flame(k, 0.31, 0.86, "flame.b")
	k.part_far[fl] = 0.0      # (a flame as a rule is drawn up to sixty metres off; these are never nearer than that)
	for q: Array in [[0.0, 0.0, 1.0], [0.17, 0.10, 0.72], [-0.14, 0.13, 0.6]]:
		k.put(fl, Transform3D(Basis.from_scale(Vector3.ONE * float(q[2])), at + W(q[0], 0.10, q[1])))
	z.call("lit", z.call("omni", at + W(0, 1.05, 0), Color(1.0, 0.52, 0.20), e, 17.0, {"fog": 0.3, "spec": 0.1, "att": 0.9, "nogi": true, "name": nm}), "night", 0.25)


## a tent of black yak wool: low, wide, hollow in its slopes, open toward +x where the smoke goes out (its middle at `at`, turned by `yaw`)
static func _black_tent(k: Kit, at: Vector3, yaw: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw), at))
	var rows: Array = []
	for i in 11:
		var x := lerpf(-2.9, 2.5, i / 10.0)
		var top := 1.85 - 1.25 * smoothstep(1.1, 2.9, -x) - 0.25 * smoothstep(1.2, 2.5, x) - 0.10 * sin(PI * clampf((x + 1.1) / 2.4, 0.0, 1.0))
		var row := PackedVector3Array()
		for j in 13:
			var u := lerpf(-1.0, 1.0, j / 12.0)
			row.append(W(x, lerpf(top, 0.16, pow(absf(u), 0.72)) + 0.05 * sin(i * 1.9 + j * 2.3) * absf(u), u * (2.25 - 0.55 * smoothstep(1.3, 2.9, absf(x)))))
		rows.append(row)
	k.sheet("hl.tent", rows, false, 1.0, true)
	for x: float in [-1.1, 1.3]:
		k.bx("n.beam", x - 0.04, -0.2, -0.04, x + 0.04, 1.95, 0.04, 0.0, "")
	k.pop()


## THE FOLD, down on the plain to the west, where there is grass: a ring of piled stone, as high as a goat will not jump, and beside it whoever minds them
static func _fold(z: Node3D, k: Kit) -> void:
	var g: Script = load("res://black_ninth/bn_z_gorge.gd")
	var c := V(-139.0, 150.0)
	var on := func(p: Vector2, up := 0.0) -> Vector3: return W(p.x, Land.ground(p.x, p.y) + up, p.y)
	var ring := PackedVector3Array()
	for j in 29:      # (open toward the way home)
		var a := -0.98 + (TAU - 0.34) * j / 28.0
		var r := 6.6 + 0.5 * sin(a * 2.0 + 0.7) + 0.3 * sin(a * 5.0)
		ring.append(on.call(c + V(cos(a), sin(a)) * r, -0.08))
	g.call("_wall", k, ring, 3, 710, false)
	var rows: Array = []      # (its floor is what goats make of a floor)
	for i in 7:
		var row := PackedVector3Array()
		for j in 25:
			var a := TAU * j / 24.0
			var r := (6.35 + 0.5 * sin(2.0 * (PI - a) + 0.7) + 0.3 * sin(5.0 * (PI - a))) * i / 6.0
			row.append(on.call(c + V(-cos(a), sin(a)) * r, 0.08 - 0.20 * smoothstep(0.80, 1.0, i / 6.0)))
		rows.append(row)
	k.sheet("hl.fold", rows, false, -1.0)
	P.from_above(k, "hl.fold", 7 * 25)
	_black_tent(k, on.call(c + V(10.4, 3.4)), 0.5)
	_fire(z, k, on.call(c + V(14.0, 1.6)), 6.5, "LampFold")


## THE ICE: what the house drinks from the ninth week of winter on is cut out of the pan and comes up on mules. A wall against the wind, a fire that is not let go out
## (the saws freeze), and what lies ready
static func _ice(z: Node3D, k: Kit) -> void:
	var g: Script = load("res://black_ninth/bn_z_gorge.gd")
	var c := V(223.0, 235.0)
	var on := func(p: Vector2, up := 0.0) -> Vector3: return W(p.x, Land.far_floor(p.x, p.y) + up, p.y)
	var arc := PackedVector3Array()
	for j in 10:
		var a := lerpf(2.4, 5.0, j / 9.0)
		arc.append(on.call(c + V(cos(a), sin(a)) * 3.6, -0.1))
	g.call("_wall", k, arc, 4, 730, false)
	_fire(z, k, on.call(c), 7.5, "LampIce")
	for j in 21:      # (blocks as long as a mule is wide)
		var p: Vector3 = on.call(c + V(4.6 + 0.66 * (j % 4), 2.0 + 0.50 * ((j / 4) % 3)), 0.17 + 0.34 * (j / 12))
		k.push(Transform3D(Basis(Vector3.UP, 0.4 + 0.10 * (h1(j, 43) - 0.5)), p))
		k.bx("n.snow", -0.30, -0.17, -0.22, 0.30, 0.17, 0.22, 0.03)
		k.pop()


# ------------------------------------------------------------------ against the south wall
## how far the wall's foot stands out at a height (bn_z_shell.gd, `_low`)
static func _face(y: float) -> float:
	return 125.5 + (0.715 + 0.635 * (-11.6 - y) / 7.4 if y < -11.6 else 0.665 * (-3.55 - y) / 8.05)


## a heap against a wall at x, from its head down the hill: half a cone, lumpy, its rim laid on the land
static func _heap(k: Kit, key: String, x: float, zw: float, yh: float, r: float, seed: int) -> void:
	var f := Crag.field(seed, 0.9)
	var rows: Array = []
	var nr := 9
	var na := 20
	for i in nr + 1:
		var t := float(i) / nr
		var row := PackedVector3Array()
		for j in na + 1:
			var a := PI * j / na
			var q := V(x - cos(a) * r * t * 1.05, zw - 0.35 + sin(a) * r * t * 1.12)
			var g := Land.ground(q.x, q.y) - (0.25 if i == nr else 0.0)
			var up := (yh - Land.ground(x, zw + 0.4)) * pow(1.0 - t, 1.25)
			var lump := 0.22 * f.get_noise_2d(q.x * 2.2, q.y * 2.2) * smoothstep(0.0, 0.25, t) * (1.0 - t * 0.5)
			row.append(W(q.x, g + up + lump * minf(1.0, up * 2.0), q.y))
		rows.append(row)
	k.sheet(key, rows, false, -1.0)      # (the other way round it lay with its face to the ground for two drafts, and the straw on it hung in the air)
	P.from_above(k, key, (nr + 1) * (na + 1))


## THE STABLE has a hole in the wall for what a stable makes. It smokes on cold days
static func _stable(z: Node3D, k: Kit) -> void:
	var x := 43.8
	var y := -10.9
	var f := _face(y)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.083), W(x, y, f)))
	O.slab(k, "n.bas.b", PackedVector2Array([V(-1.05, -0.30), V(-0.62, -0.30), V(-0.62, 0.92), V(0.62, 0.92), V(0.62, -0.30), V(1.05, -0.30), V(0.90, 1.30), V(-0.90, 1.30)]), -0.05, 0.16, {"bot": false})
	k.quad("n.lac", W(-0.62, -0.30, 0.03), W(0.62, -0.30, 0.03), W(0.62, 0.92, 0.03), W(-0.62, 0.92, 0.03), Vector3.BACK)
	k.bx("n.beam", -1.25, 1.30, -0.05, 1.25, 1.50, 0.42, 0.02)
	k.pop()
	# its lip: one long slab, worn through in the middle, and the wall under it
	k.push(k.at(W(x, y - 0.42, f)))
	k.bx("n.cut", -0.80, -0.22, -0.30, 0.80, 0.0, 1.05, 0.03)
	k.bx("n.cut", -0.62, -0.50, -0.30, -0.30, -0.22, 0.62, 0.03)
	k.bx("n.cut", 0.30, -0.50, -0.30, 0.62, -0.22, 0.62, 0.03)
	k.pop()
	_heap(k, "hl.muck", x, _face(-13.6), -11.9, 4.6, 411)
	for j in 46:      # (straw, forked out with it)
		var a := PI * h1(j, 71)
		var d := 0.6 + 3.7 * h1(j, 72)
		var q := V(x - cos(a) * d, _face(-13.6) + sin(a) * d)
		var g := Land.ground(q.x, q.y) + (-11.9 - Land.ground(x, _face(-13.6) + 0.4)) * pow(maxf(0.0, 1.0 - d / 4.9), 1.25)
		k.push(Transform3D(Basis(Vector3.UP, TAU * h1(j, 73)) * Basis(Vector3.RIGHT, 0.35), W(q.x, g + 0.10, q.y)))
		k.bx("n.straw", -0.14 * h1(j, 74) - 0.07, -0.05, -0.06, 0.16, 0.0, 0.09, 0.02, "b")
		k.pop()
	P.steam(z, "Dung", W(x + 0.3, -12.1, _face(-13.6) + 1.2), 2.6, 5.2, {"tint": Color(0.44, 0.45, 0.50), "energy": 0.0, "opacity": 0.16, "speed": 0.32, "drift": V(0.5, 0.2)})


## THE GUARD'S HOUSE OF EASE: a box of planks for three, corbelled out of the wall over the slope, and what nine hundred years have done to the wall under it
static func _guard(k: Kit) -> void:
	var x := 29.6
	var y := -8.35
	var f := _face(y)
	var w := 1.85
	for s: float in [-1.0, -0.33, 0.33, 1.0]:      # what carries it: three beams a bracket, each a foot longer than the one under it
		for j in 3:
			k.bx("n.beam", x + s * (w - 0.12) - 0.11, y - 0.66 + 0.22 * j, f - 0.6, x + s * (w - 0.12) + 0.11, y - 0.44 + 0.22 * j, f + 0.50 + 0.42 * j, 0.02)
	k.bx("n.plank", x - w, y, f - 0.3, x + w, y + 0.10, f + 1.42, 0.01)
	var z1 := f + 1.38
	for j in 13:      # its planks: no two of a width
		var a := lerpf(-w, w, j / 13.0)
		var b := lerpf(-w, w, (j + 1) / 13.0)
		k.bx("n.plank", x + a + 0.008, y + 0.10, z1 - 0.04, x + b - 0.008, y + 1.95 + 0.05 * (h1(j, 15) - 0.5), z1 + 0.012 * h1(j, 16), 0.0, "t")
	for s: float in [-1.0, 1.0]:
		k.bx("n.plank", x + s * w - 0.03, y + 0.10, f - 0.3, x + s * w + 0.03, y + 2.0, z1, 0.0, "t")
		k.bx("n.beam", x + s * w - 0.08, y, z1 - 0.10, x + s * w + 0.08, y + 2.05, z1 + 0.06, 0.01)
	for j in 3:      # a slit for each, to look at the road through
		var a := x + (j - 1) * 1.15
		k.bx("n.beam", a - 0.20, y + 1.22, z1 + 0.012, a + 0.20, y + 1.52, z1 + 0.045, 0.0, "n")
		k.quad("p.oil" if j == 2 else "n.lac", W(a - 0.14, y + 1.28, z1 + 0.050), W(a + 0.14, y + 1.28, z1 + 0.050), W(a + 0.14, y + 1.46, z1 + 0.050), W(a - 0.14, y + 1.46, z1 + 0.050), Vector3.BACK)
	# a lean-to of slates, stones on it against the wind
	var y1 := y + 2.62
	k.quad("n.slate", W(x - w - 0.35, y + 1.95, z1 + 0.42), W(x + w + 0.35, y + 1.95, z1 + 0.42), W(x + w + 0.35, y1, f - 0.42), W(x - w - 0.35, y1, f - 0.42), W(0, 1.8, 0.67).normalized())
	k.quad("n.lac", W(x - w - 0.35, y + 1.90, z1 + 0.42), W(x + w + 0.35, y + 1.90, z1 + 0.42), W(x + w + 0.35, y1 - 0.05, f - 0.42), W(x - w - 0.35, y1 - 0.05, f - 0.42), W(0, -1.8, -0.67).normalized())
	k.bx("n.beam", x - w - 0.37, y + 1.87, z1 + 0.38, x + w + 0.37, y + 1.965, z1 + 0.45, 0.0)
	for s: float in [-1.0, 1.0]:
		k.face("n.plank", PackedVector3Array([W(x + s * w, y + 1.98, z1 - 0.02), W(x + s * w, y + 1.98, f - 0.40), W(x + s * w, y1 - 0.06, f - 0.40), W(x + s * w, y + 2.02, z1 - 0.02)]), W(s, 0, 0))
	for j in 7:
		var t := h1(j, 21)
		k.put(Crag.boulder(k, 0.32, 20 + j % 4, "n.rockr", 0.90), Transform3D(Basis(Vector3.UP, 1.3 * j).scaled(Vector3.ONE * 0.42), W(x + (j - 3) * 0.58, lerpf(y + 2.02, y1, t) - 0.02, lerpf(z1 + 0.25, f - 0.2, t))))
	# and the wall under it (three runs, each as wide as a seat, frayed as they go down)
	for j in 3:
		var a := x + (j - 1) * 1.15
		var lo := [-13.4, -12.6, -13.9][j] as float
		k.panel("hl.run", W(a - 0.75, lo, _face(lo) + 0.03), W(a + 0.75, lo, _face(lo) + 0.03), W(a + 0.42, y - 0.02, _face(y) + 0.03), W(a - 0.42, y - 0.02, _face(y) + 0.03), W(0, 0.085, 1).normalized())


## a yard of winter's fuel (part): cakes of dung as they were clapped to a wall to dry, laid like bricks, their edges out; 1.0 long, 1.55 high, 0.7 deep
static func _cakes(k: Kit, v: int) -> String:
	var nm := "hill_cakes_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.bx("n.dung", -0.5, -0.4, -0.28, 0.5, 1.48, 0.24, 0.0, "b")
	for c in 17:
		for j in 4:
			var x := -0.375 + 0.25 * j + 0.125 * (c % 2) - 0.06 + 0.03 * (h1(c * 4 + j, v) - 0.5)
			var y := 0.045 + 0.088 * c
			var r := 0.118 + 0.020 * h1(c * 4 + j, v + 1)
			var q := PackedVector2Array()
			for i in 8:
				var a := TAU * i / 8.0 + 0.3
				q.append(V(x + cos(a) * r, y + sin(a) * 0.040))
			O.slab(p, "n.dung", q, 0.20, 0.27 + 0.055 * h1(c * 4 + j, v + 2), {"bot": false})
	return nm


## brushwood, tied (part): 1.5 long, along x
static func _faggot(k: Kit, v: int) -> String:
	var nm := "hill_fag_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	for j in 15:
		var a := TAU * j / 15.0 * 2.4 + v
		var r := 0.155 * sqrt((j + 0.5) / 15.0)
		var e := 0.68 + 0.16 * h1(j, v + 3)
		var c := W(0, sin(a) * r, cos(a) * r)
		p.tube("n.beam", PackedVector3Array([c * 1.25 + W(-e, 0, 0), c + W(-0.30, 0, 0), c + W(0.30, 0, 0), c * 1.35 + W(e * 1.04, 0.02 * h1(j, v), 0)]), [0.008, 0.012, 0.014, 0.006], 5)
	for s: float in [-0.32, 0.30]:
		p.tube("n.rope", _hoop(s, 0.172), 0.012, 4)
	return nm


static func _hoop(x: float, r: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for j in 13:
		out.append(W(x, cos(TAU * j / 12.0) * r, sin(TAU * j / 12.0) * r))
	return out


static func _fuel(k: Kit) -> void:
	var x0 := 15.6
	for i in 7:
		var x := x0 + i
		var y := Land.ground(x, 127.4)
		k.put(_cakes(k, i % 3), k.at(W(x, y, 127.05), 0.03 * (h1(i, 5) - 0.5)))
	for i in 15:      # and what it is lit with, over it and at its end
		var up := i < 9
		var x := x0 + 0.2 + 0.72 * i if up else x0 + 7.3 + 0.36 * ((i - 9) % 3)
		var y := Land.ground(clampf(x, x0, x0 + 6.5), 127.4) + 1.62 + 0.24 * (i % 2) if up else Land.ground(x, 127.6) + 0.15 + 0.29 * ((i - 9) / 3)
		k.put(_faggot(k, i % 3), Transform3D(Basis(Vector3.UP, (0.10 if up else 1.45) + 0.3 * (h1(i, 6) - 0.5)), W(x, y, 126.95 if up else 127.5)))


# ------------------------------------------------------------------ the kitchen's side of the hill
## Its yard door and the hatch for the ash are in its west wall (bn_z_quarters.gd), a man's length behind the wall of the house: from outside one sees them at the end of two
## recesses. Before the door a landing on a wall of dry stone, and a stair in two flights down to where the wood comes up from, and the wood; and under the hatch a
## stone trough, and everything the kitchen has burnt since there was a kitchen
const DOOR := [79.80, 81.20, -4.70, -2.60]       # from z, to z, its floor, its lintel
const HATCH := [78.34, 78.96, -4.48, -3.88]
const HEAP := [-61.0, -8.2, 78.25]               # where what falls out of the trough strikes: the top of the second hill


## the heap's top at a place: as steep as ash will lie, and less so the farther it has rolled
static func heap(x: float, zz: float) -> float:
	var d := V(x - float(HEAP[0]), zz - float(HEAP[2]))
	var r := d.length()
	var a := atan2(d.y, -d.x)
	var f := Land.noise("ash", 93, 1.0, 3)
	var out := r * (1.0 + 0.24 * f.get_noise_2d(a * 1.7 + 40.0, 3.0))      # (it has slid farther here than there: no tent)
	return float(HEAP[1]) - 0.80 * out + 0.0065 * out * out + minf(1.0, r) * (0.42 * f.get_noise_2d(x * 0.55, zz * 0.55) + 0.55 * f.get_noise_2d(a * 5.0, r * 0.13 + 9.0) * smoothstep(1.0, 7.0, r))


static func _kitchen(z: Node3D, k: Kit) -> void:
	var xw := -59.6      # the house's wall
	var xi := -58.43     # the kitchen's own, behind it
	var y := -4.74
	for q: Array in [DOOR, HATCH]:
		var foot: float = float(q[2]) if q == DOOR else float(q[2]) - 0.42      # (the hatch's sill falls outward)
		k.quad("n.cut", W(xw + 0.30, foot, q[0]), W(xi, q[2], q[0]), W(xi, q[3], q[0]), W(xw + 0.30, q[3], q[0]), Vector3.BACK)
		k.quad("n.cut", W(xi, q[2], q[1]), W(xw + 0.30, foot, q[1]), W(xw + 0.30, q[3], q[1]), W(xi, q[3], q[1]), Vector3.FORWARD)
		k.quad("n.cut", W(xw + 0.30, q[3], q[0]), W(xi, q[3], q[0]), W(xi, q[3], q[1]), W(xw + 0.30, q[3], q[1]), Vector3.DOWN)
		k.quad("n.cut" if q == DOOR else "hl.ash", W(xw + 0.02, foot, q[1]), W(xi, q[2], q[1]), W(xi, q[2], q[0]), W(xw + 0.02, foot, q[0]), W(-0.3, 1, 0).normalized() if q == HATCH else Vector3.UP)
	k.taper("n.rub", BnPlan.rect(-63.5, 79.25, xw + 0.2, 83.35), -14.8, BnPlan.rect(-62.60, 79.42, xw + 0.2, 83.2), y - 0.16, {"top": false})
	k.bx("n.dry", -62.75, y - 0.16, 79.35, xw + 0.3, y, 83.25, 0.02, "be")
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(xw, float(DOOR[2]), 80.5)))      # (x to the south, z out)
	O.frame(k, 1.40, 2.10, {"hue": "none", "out": 0.30, "hood": true, "cloth": false})
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(xi, float(DOOR[2]), 80.5)))
	for j in 6:
		k.bx("n.beam", -0.70 + 0.2333 * j + 0.006, 0.02, 0.0, -0.70 + 0.2333 * (j + 1) - 0.006, 2.10, 0.046 + 0.008 * h1(j, 8), 0.004, "nb")
	for yb: float in [0.42, 1.52]:
		k.bx("n.iron", -0.69, yb, 0.046, 0.69, yb + 0.07, 0.064, 0.0, "n")
	k.pop()
	# the stair: along the wall to the south, a landing, and back under itself to where the ground is
	var up := 0.19
	var go := 0.27
	var z0 := 83.2
	var n1 := 24
	var zt := z0 + go * n1      # the turn
	var yt := y - up * n1
	for i in n1:
		k.bx("n.dry", -61.35 - 0.02 * h1(i, 9), y - up * (i + 1) - 1.6, z0 + go * i, xw + 0.05, y - up * (i + 1), z0 + go * (i + 1) + 0.03, 0.012, "bn")
	k.face("n.rub", PackedVector3Array([W(xw + 0.03, -17.5, zt), W(xw + 0.03, -17.5, 83.2), W(xw + 0.03, y - up, 83.2), W(xw + 0.03, yt, zt)]), Vector3.RIGHT)
	k.taper("n.rub", BnPlan.rect(-63.45, zt, xw + 0.25, zt + 1.75), -18.5, BnPlan.rect(-63.08, zt, xw + 0.03, zt + 1.5), yt - 0.14, {"top": false})
	k.bx("n.dry", -63.16, yt - 0.14, zt + 0.02, xw + 0.10, yt - 0.004, zt + 1.58, 0.02, "b")
	var n2 := 21
	for i in n2:
		k.bx("n.dry", -63.05 - 0.02 * h1(i, 10), yt - up * (i + 1) - 1.6, zt - go * (i + 1) - 0.03, -61.37, yt - up * (i + 1), zt - go * i, 0.012, "bs")
	k.face("n.rub", PackedVector3Array([W(-63.03, -18.0, zt - go * n2), W(-63.03, -18.0, zt), W(-63.03, yt - up, zt), W(-63.03, yt - up * n2, zt - go * n2)]), Vector3.LEFT)
	# what carries the upper flight: the wall goes down behind its string to the lower one, and past the foot of that into the ground
	var zs := zt - go * n2 - 0.03
	k.face("n.rub", PackedVector3Array([W(-61.33, yt - up * n2 - 1.5, zs), W(-61.33, yt - up * n2 - 1.5, z0), W(-61.33, y - up - 1.45, z0), W(-61.33, yt + up * n2 - 1.45, zs)]), Vector3.LEFT)
	k.face("n.rub", PackedVector3Array([W(-61.33, yt - 1.23, zt - 0.9), W(-61.33, yt - up * n2 - 0.6, zs), W(-61.33, yt + up * n2 - 1.45, zs), W(-61.33, yt - 0.82, zt - 0.9)]), Vector3.LEFT)
	# the wood, against the wall beside the door, and more of it on the landing's edge
	for i in 48:
		var c := i / 8
		var a := 81.72 + 0.165 * (i % 8) + 0.08 * (c % 2)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.06 * (h1(i, 41) - 0.5)), W(xw - 0.40, y + 0.09 + 0.155 * c, a)))
		k.tube(["n.beam", "n.plank", "n.pale"][i % 3], PackedVector3Array([W(0, 0, -0.34), W(0, 0, 0.36 + 0.05 * h1(i, 42))]), 0.070 + 0.012 * h1(i, 43), 6, true)
		k.pop()
	k.put(_faggot(k, 1), Transform3D(Basis(Vector3.UP, 1.5), W(-61.9, y + 0.18, 81.6)))
	k.put(_faggot(k, 2), Transform3D(Basis(Vector3.UP, 1.62), W(-62.2, y + 0.18, 82.5)))
	k.put(_faggot(k, 0), Transform3D(Basis(Vector3.UP, 1.55), W(-62.05, y + 0.46, 82.1)))
	# the hatch: an iron flap hung from its upper edge, and never quite cold; the trough under it stands out as far as an arm with a bucket
	var zh := 0.5 * (float(HATCH[0]) + float(HATCH[1]))
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(xi, float(HATCH[2]), zh)))
	k.bx("n.iron", -0.31, 0.0, 0.0, 0.31, 0.60, 0.03, 0.0, "nb")
	for q: float in [-0.20, 0.20]:
		k.tube("n.iron2", PackedVector3Array([W(q - 0.05, 0.585, 0.035), W(q + 0.05, 0.585, 0.035)]), 0.018, 7, true)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), W(xw, float(HATCH[2]) - 0.36, zh)))
	O.slab(k, "n.bas.b", PackedVector2Array([V(-0.56, -0.06), V(-0.31, -0.06), V(-0.31, 0.96), V(0.31, 0.96), V(0.31, -0.06), V(0.56, -0.06), V(0.50, 1.16), V(-0.50, 1.16)]), -0.02, 0.10, {"bot": false})
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.42), W(0, -0.06, 0)))
	k.bx("n.cut", -0.45, -0.16, -0.2, 0.45, 0.0, 1.75, 0.02)
	k.bx("hl.ash", -0.31, 0.0, -0.1, 0.31, 0.035, 1.72, 0.03, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("n.cut", s * 0.39 - 0.07, 0.0, -0.1, s * 0.39 + 0.07, 0.17, 1.70, 0.02, "b")
	k.pop()
	for s: float in [-0.30, 0.30]:
		for j in 2:
			k.bx("n.cut", s - 0.10, -0.98 + 0.24 * j, -0.3, s + 0.10, -0.74 + 0.24 * j, 0.42 + 0.38 * j, 0.02)
	k.panel("hl.run", W(-0.75, -5.0, 0.02), W(0.75, -5.0, 0.02), W(0.36, -0.1, 0.02), W(-0.36, -0.1, 0.02), Vector3.BACK)
	k.pop()
	# the second hill: a cone from where it strikes, laid over the land; under its foot it goes into the ground. What was a bowl, and what was somebody's dinner, has
	# rolled farthest
	var rows: Array = []
	var nr := 36
	var na := 42
	for i in nr + 1:
		var r := 0.12 + 23.0 * pow(float(i) / nr, 1.25)
		var row := PackedVector3Array()
		for j in na + 1:
			var a := (2.0 * j / na - 1.0) * 1.66
			var q := V(float(HEAP[0]) - r * cos(a), float(HEAP[2]) + r * sin(a))
			q.x = minf(q.x, xw - 0.02)
			var h := heap(q.x, q.y)
			var g := Land.ground(q.x, q.y)
			row.append(W(q.x, h if h > g else maxf(h, g - 0.45), q.y))
		rows.append(row)
	k.sheet("hl.ash", rows, false, -1.0)
	P.from_above(k, "hl.ash", (nr + 1) * (na + 1))
	for i in 190:
		var t := pow(h1(i, 51), 0.55)
		var a := (h1(i, 52) + h1(i, 56) - 1.0) * 1.35
		var r := 1.0 + 22.0 * t
		var q := V(float(HEAP[0]) - r * cos(a), float(HEAP[2]) + r * sin(a))
		if q.x > xw - 0.3:
			continue
		var s := 0.07 + 0.10 * h1(i, 53)
		k.push(Transform3D(Basis(Vector3.UP, TAU * h1(i, 54)) * Basis(Vector3.RIGHT, 0.9 * (h1(i, 55) - 0.3)), W(q.x, maxf(Land.ground(q.x, q.y), heap(q.x, q.y)) + 0.05, q.y)))
		if i % 5 == 0:      # a bone
			k.tube("n.lath", PackedVector3Array([W(-s * 1.4, 0.02, 0), W(0, 0.035, 0.01), W(s * 1.4, 0.02, 0)]), [0.030, 0.016, 0.028], 5, true)
		else:      # a piece of a bowl
			k.face(["n.lath", "l.crimson", "n.tip", "n.slate"][i % 4], PackedVector3Array([W(-s, 0, -s * 0.7), W(-s * 0.6, 0.03, s * 0.8), W(s * 0.7, 0.05, s), W(s, 0.01, -s * 0.3)]), Vector3.UP)
		k.pop()


# ------------------------------------------------------------------ what the courts stand on
## Rock to a foot under the paving, and the wall that holds the upper court over the lower one, battered one in ten and founded a metre down in it: cut open along
## the house's middle, for nobody sees it but the one who draws the house (tools/draw_house.py)
static func _underfoot(k: Kit) -> void:
	var f := Crag.field(94, 2.6)
	for q: Array in [[119.2, 83.9, -12.30, -19.4], [83.9, 47.6, -5.30, -19.0]]:
		var n := int((float(q[0]) - float(q[1])) / 0.9)
		var rows: Array = []
		for i in 10:
			var t := float(i) / 9.0
			var row := PackedVector3Array()
			for j in n + 1:
				var zz := lerpf(q[0], q[1], float(j) / n)
				var y := lerpf(q[2], float(q[3]) + 1.6 * f.get_noise_2d(zz * 0.35, 3.0), t) + (0.05 * f.get_noise_2d(zz * 3.0, 9.0) if i == 0 else 0.0)
				row.append(W(-0.75 + 0.5 * f.get_noise_2d(zz * 1.2, y * 1.2), y, zz))
			rows.append(row)
		k.sheet("n.rockw", rows, false, -1.0)
	k.face("n.rub", PackedVector3Array([W(-0.24, -13.4, 84.0), W(-0.24, -13.4, 81.75), W(-0.24, -5.3, 82.56), W(-0.24, -5.3, 84.0)]), Vector3.RIGHT)


# ------------------------------------------------------------------ what lies and what grows
## stones as they lie under what they fell from: small ones near its foot, the large ones, which roll, a long way out. [x, z, which way, how far, how wide, how many]
const FALLS := [[21.0, 199.0, 1.0, 0.25, 34.0, 15.0, 34], [22.0, 166.0, 1.0, -0.05, 40.0, 20.0, 46], [27.0, 140.0, 0.92, 0.38, 46.0, 17.0, 40], [58.0, 127.5, 0.75, 0.66, 40.0, 16.0, 34],
	[-47.0, 152.0, -0.85, 0.52, 48.0, 24.0, 40], [-60.0, 100.0, -1.0, 0.1, 40.0, 26.0, 34], [59.0, 66.0, 1.0, 0.0, 42.0, 24.0, 40], [48.0, 268.0, 0.72, 0.69, 60.0, 26.0, 36], [70.0, 20.0, 1.0, -0.1, 44.0, 30.0, 26]]
static func _stones(k: Kit) -> void:
	var c := 0
	for f: Array in FALLS:
		var d := V(f[2], f[3]).normalized()
		for i in int(f[6]):
			var t := pow(h1(c, 81), 0.8)
			var u := (h1(c, 82) + h1(c, 83) - 1.0)
			var q := V(f[0], f[1]) + d * float(f[4]) * t + V(-d.y, d.x) * u * float(f[5]) * (0.25 + 0.75 * t)
			var r := 0.22 + (0.18 + 1.5 * t) * pow(h1(c, 84), 2.6)
			c += 1
			if Land.hole(q.x, q.y) or absf(q.x - Land.stair_x(q.y)) < 6.5 and q.y > 129.0 and q.y < 272.0:
				continue
			var y := Land.ground(q.x, q.y, true)
			k.put(Crag.boulder(k, 0.4, c % 5, "n.rockr", 0.86), Transform3D(Basis(Vector3.UP, TAU * h1(c, 85)) * Basis(Vector3.RIGHT, 0.7 * (h1(c, 86) - 0.5)).scaled(Vector3.ONE * r / 0.4), W(q.x, y - 0.22 * r, q.y)))


## where the rock itself comes through: beds of it, level, one block beside the other along the slope, swelling in the middle and dying out at both ends (without them the
## hill was a dome of one dun). [x, z, how long, how thick]
const BEDS := [[10.5, 190.0, 22.0, 1.05], [14.0, 157.0, 26.0, 1.75], [25.0, 176.0, 32.0, 2.05], [34.0, 152.0, 26.0, 1.85], [30.0, 207.0, 24.0, 1.15], [46.0, 182.0, 30.0, 1.95], [55.0, 146.0, 22.0, 1.55],
	[-72.0, 58.0, 24.0, 1.55], [-78.0, 110.0, 26.0, 1.70], [72.0, 102.0, 24.0, 1.65], [75.0, 58.0, 24.0, 1.45], [-46.0, 158.0, 26.0, 1.60]]
static func _ledges(k: Kit) -> void:
	var c := 0
	for b: Array in BEDS:
		var p := V(b[0], b[1])
		var y0 := Land.ground(p.x, p.y, true)
		var ln: float = b[2]
		var at := 0.0
		while at < ln:
			var g := V(Land.ground(p.x + 2.5, p.y, true) - Land.ground(p.x - 2.5, p.y, true), Land.ground(p.x, p.y + 2.5, true) - Land.ground(p.x, p.y - 2.5, true)) / 5.0
			if g.length() < 0.05:
				break
			var u := V(-g.y, g.x).normalized()
			var e := pow(sin(PI * clampf((at + 0.8) / (ln + 1.6), 0.0, 1.0)), 0.7)
			var l := (0.9 + 1.7 * h1(c, 101)) * float(b[3]) * lerpf(0.45, 1.0, e)
			var hh := l * lerpf(0.34, 0.62, h1(c, 102)) * lerpf(0.7, 1.0, e)
			var dp := l * lerpf(0.55, 0.95, h1(c, 103))
			c += 1
			var gap := h1(c, 104) < 0.16
			if not gap and not Land.hole(p.x, p.y) and not Land.in_gorge(p.x, p.y) and not _trodden(p, 1.7 + 0.5 * l) and absf(p.x - Land.stair_x(p.y)) > 5.5:
				var B := Basis(Vector3.UP, atan2(u.x, u.y) + 0.35 * (h1(c, 105) - 0.5)) * Basis(W(0.6, 0, 0.8), 0.13 + 0.10 * (h1(c, 106) - 0.5))
				var o := W(p.x, Land.ground(p.x, p.y, true) - 0.30 * hh, p.y)
				k.put(Crag.boulder(k, 0.5, 40 + c % 4, "n.rockr", 0.92), Transform3D(B * Basis.from_scale(W(dp, hh * 1.25, l * 1.10)), o))
				if hh > 0.45:
					k.push(Transform3D(B, o))
					k.sol_box(-0.40 * dp, -0.2, -0.44 * l, 0.40 * dp, 0.86 * hh, 0.44 * l)
					k.pop()
			p += u * l * (1.25 if gap else 0.86)
			at += l * (1.25 if gap else 0.86)
			var up := Land.ground(p.x, p.y, true) - y0      # (back to the height the bed lies at)
			p -= g / g.length_squared() * clampf(up, -0.5, 0.5)


## is a way of the goats' nearer than r?
static func _trodden(p: Vector2, r: float) -> bool:
	for a: Array in Land.GOATS:
		for j in a.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, V(a[j][0], a[j][1]), V(a[j + 1][0], a[j + 1][1])).distance_to(p) < r:
				return true
	return false


## grass: three ways of standing (upright and thin; a cushion the wind has pressed; one that has died where it stood and lies half over), set down into the soil
static func tuft(k: Kit, key: String, v: int) -> String:
	var nm: String
	match v % 3:
		0: nm = Herbs.clump(k, key, 0.74, 1.0, 6, v, 0.45)
		1: nm = Herbs.clump(k, key, 1.25, 0.56, 8, v, 1.45)
		_: nm = Herbs.clump(k, key, 0.95, 0.80, 5, v, 1.05)
	k.part_far[nm] = 74.0      # (farther off than that each is a pixel, and nine thousand of them were pepper on the hill: from there on the ground's own stuff has it, bn_land.gdshader)
	return nm


static func _grass(k: Kit) -> void:
	var f := Land.noise("grow", 77, 13.0, 3)
	var g := RandomNumberGenerator.new()
	g.seed = 1909
	for i in 9000:
		var x := g.randf_range(-70.0, 150.0)
		var zz := g.randf_range(122.0, 372.0)
		var a := g.randf()
		var s := g.randf()
		if Land.hole(x, zz) or Land.in_gorge(x, zz) or (x < 12.0 and zz < 219.0):
			continue
		if zz < 272.0 and absf(x - Land.stair_x(zz)) < 6.0:
			continue
		var d := V(x - 40.0, zz - 200.0).length()
		if s * 200.0 < d - 60.0:
			continue
		var v := f.get_noise_2d(x, zz)
		if v < -0.10 + 0.30 * a:
			continue
		var y := Land.ground(x, zz)
		var up := absf(Land.ground(x + 0.8, zz) - y) + absf(Land.ground(x, zz + 0.8) - y)
		if up > 1.0 or absf(Land.river(x, zz)) < 9.0:
			continue
		var key: String = "hl.gold" if v < 0.16 else ("hl.ichu" if a < 0.55 else "hl.feather")
		if a > 0.95:
			key = "hl.salt" if s < 0.6 else "hl.thorn"
		var h := lerpf(0.55, 1.15, s * s + 0.2 * a)
		k.put(_still(k, tuft(k, key, i % 3)), Transform3D(Basis(Vector3.UP, TAU * a * 7.0).scaled(Vector3.ONE * h), W(x, y - 0.09 * h, zz)))


static func _still(k: Kit, name: String) -> String:
	k.shadeless(name)
	return name
