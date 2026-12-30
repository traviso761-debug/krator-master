extends RefCounted
## THE TOWN'S GARDENS (2026-12-29). Whatever of its water the town has not drunk goes on to the lake, and goes there through gardens. On the axis of the whole, between the two
## carriageways, a canal: level reaches of it, and from one to the next the water comes down over a slab cut in scales; half way a pool like an open lotus, then a long slope of
## white marble, and at the end, before the quays, a pool that does not move, in which the town stands on its head. To the right and the left of it lie the six gardens that the
## town's own plan has here (data/erehwon-city/town-laid.json, its Great Char-Baghs), each in four quarters: a level canal lengthwise, a rill across it that comes down the hill in
## steps, a basin where they meet; walks, beds, clipped hedges, lawn. Each quarter is planted like the other three, seen in a looking glass.
## The ground under all this is the land's own (shaders/cd_land.gdshader draws walks, beds and lawn by the same reckoning as `lot` here, and what is planted too far off to be told
## from paint is paint). World axes, like all of the hill; everything lies on the slope as it is, only water is level.
const Cd := preload("res://citadel/cd_kit.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const White := preload("res://citadel/cd_white.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Twin := preload("res://citadel/cd_twin.gd")
const Baradari := preload("res://citadel/cd_baradari.gd")

const BAND := "pt.#74372f"      # a line of madder under every cap
const CARVED := "pt.#9c9280"    # the leaves round the basins, of the coping's stone
const EAVES := 0.15             # so far the coping stands out over them
const WREATH := 2.75            # round the star in the middle of a lawn there is a wreath, so far off ...
const CORNER := 2.20            # ... and in its corners a quarter of a round bed: as in a carpet
const PALE := "cu.#a89f8e"
const LIME := "pt.wh"
const DEEP := "cu.#4f483f"

const KERB := 0.30
const PATH := 1.80        # the walks beside the water
const GAP := 1.50         # those between two lots
const RIM := 1.50         # and the one inside the wall
const ROUND := 1.70       # and the one round the basin
const BED := 1.35         # how deep a bed is, from the bricks to the hedge
const HEDGE := 0.38

## middle x and z, half as long, half as deep, lots to either side of the rill, lots to either side of the canal, the basin's radius, half the canal's water, half the rill's,
## the first of its plantings (PLANTING), its walls' colour
const GARDENS := [
	[78.0, -320.25, 55.0, 30.0, 3, 2, 4.3, 1.10, 0.42, 0, "pt.#bd7364"],
	[-78.0, -320.25, 55.0, 30.0, 3, 2, 4.3, 1.10, 0.42, 4, "pt.#12767c"],
	[84.0, -268.0, 49.0, 10.4, 4, 1, 2.1, 0.62, 0.34, 6, "pt.#6a4450"],
	[-84.0, -268.0, 49.0, 10.4, 4, 1, 2.1, 0.62, 0.34, 2, "pt.#bd7364"],
	[79.0, -148.0, 33.0, 19.0, 2, 1, 2.9, 0.80, 0.40, 5, "pt.wh"],
	[-94.0, -136.0, 33.0, 31.0, 2, 2, 3.4, 0.90, 0.40, 1, "pq.#5279b4"]]

## what a lot is planted with: the bushes, what runs along the bricks before them, what stands up out of them; the tree in the middle of its lawn; and its colour from far off
const PLANTING := [
	["bl.cr", "cup.wh", "quin.go", "ginkgo", Vector3(0.43, 0.010, 0.020)],
	["bl.bl", "cup.go", "aloe", "shangri", Vector3(0.045, 0.085, 0.42)],
	["bl.mg", "cup.wh", "quin.vi", "wisteria", Vector3(0.38, 0.012, 0.15)],
	["bl.or", "cup.bl", "lupin", "haze", Vector3(0.54, 0.120, 0.008)],
	["bl.vi", "cup.go", "cornlily", "cherry", Vector3(0.19, 0.045, 0.38)],
	["bl.go", "cup.cr", "amar", "maple", Vector3(0.60, 0.360, 0.012)],
	["bl.wh", "cup.pk", "quin.cr", "flame", Vector3(0.52, 0.490, 0.440)],
	["bl.pk", "cup.vi", "fireweed", "parrotia", Vector3(0.50, 0.190, 0.200)]]

## the canal: [from z, to z, what it is]; between them it goes under a road
const HEAD := -272.2
const REACHES := [[HEAD, -279.0], [-289.0, -351.8]]
const SLOPE := [-360.4, -385.2]
const STILL := [-385.2, -412.6]
const MID := -320.25
const LOTUS := 4.9
const HALF := 1.7         # half of its water
const BESIDE := 3.2       # its walks: their middles, off the axis
const VERGE := 10.6
const CHINAR := Vector2(8.3, 5.5)      # the plane trees round the lotus: off its middle


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func g(x: float, z: float) -> float:
	return Ground.town(x, z)


## does any of this lie here, or nearer than `by`?
static func over(x: float, z: float, by := 0.0) -> bool:
	if absf(x) < VERGE + by and z < HEAD + 0.6 + by and z > STILL[1] - 1.5 - by:
		return true
	for q: Array in GARDENS:
		if absf(x - float(q[0])) < float(q[2]) + 0.4 + by and absf(z - float(q[1])) < float(q[3]) + 0.4 + by:
			return true
	for h: Array in houses():
		var c := (h[1] as Vector2) + v2(float(h[2]) * 4.6, 0.0)
		if absf(x - c.x) < 5.0 + by and absf(z - c.y) < 4.7 + by:
			return true
	return false


## the houses of twelve doors at the outer ends of the two great gardens (cd_baradari.gd): [which garden, where its wall crosses its axis, which way is outwards]
static func houses() -> Array:
	var out: Array = []
	if KFxSwitch.on("cd_baradari"):
		for j in 2:
			var s := signf(GARDENS[j][0])
			out.append([j, v2(float(GARDENS[j][0]) + s * float(GARDENS[j][2]), GARDENS[j][1]), s])
	return out


## what is wrong with somebody's standing there: "" if it is a walk, a bridge, a way in, or outside
static func amiss(x: float, z: float) -> String:
	for q: Array in GARDENS:
		var u := absf(x - float(q[0]))
		var v := absf(z - float(q[1]))
		var A: float = q[2]
		var B: float = q[3]
		if u > A + 0.35 or v > B + 0.35:
			continue
		if u > A - 0.30:
			return "" if absf(v - float(q[7]) - 1.325) < 0.80 else "in a garden's wall"
		if v > B - 0.45:
			return "" if u < 1.45 else "in a garden's wall"
		var r := v2(u, v).length()
		if r < float(q[6]) + 0.25:
			return "in a garden's basin"
		if v < float(q[7]) + 0.2:
			for e: float in gaps(q):
				if absf(u - e) < 0.62:
					return ""
			return "in a garden's canal"
		if u < float(q[8]) + 0.1 and v < B - 2.0:
			return "" if absf(v - across(q)) < 0.6 else "in a garden's rill"
		return "" if float(lot(q, u, v)[2]) < 0.30 else "in a garden's bed"
	if absf(x) < VERGE and z < HEAD + 0.6 and z > STILL[1] - 0.4:
		var u := absf(x)
		if v2(x, z - MID).length() < LOTUS + 0.1:
			return "in the lotus"
		if u < HALF + 0.1 and not (z < REACHES[0][1] and z > REACHES[1][0]) and not (z < REACHES[1][1] and z > SLOPE[0]) or u < 3.3 and z < STILL[0]:
			return "in the canal"
		for b: Array in beds():
			if z < float(b[0]) and z > float(b[1]) and u > float(b[3]) + 1.05 and u < 8.3:
				return "in a bed by the canal"
	return ""


## how far from the garden's middle the walks between its lots lie, along it
static func gaps(q: Array) -> PackedFloat32Array:
	var s := spans(q)
	var out := PackedFloat32Array()
	for i in int(q[4]) - 1:
		out.append(float(s[0]) + float(s[2]) + GAP * 0.5 + i * (float(s[2]) + GAP))
	return out


## the walks beside the rill and beside the canal, and that round the basin: their middles
static func _pu(q: Array) -> float:
	return float(q[8]) + KERB * 0.8 + PATH * 0.5


static func _pv(q: Array) -> float:
	return float(q[7]) + KERB + PATH * 0.5


static func _pr(q: Array) -> float:
	return float(q[6]) + 0.98


## ... and where that one goes over the rill, on a slab
static func across(q: Array) -> float:
	return sqrt(_pr(q) * _pr(q) - _pu(q) * _pu(q))


# ------------------------------------------------------------------ the reckoning
## where the first lot begins, along and across, and how large each is
static func spans(q: Array) -> Array:
	var u0 := float(q[8]) + KERB + PATH
	var v0 := float(q[7]) + KERB + PATH
	return [u0, v0, (float(q[2]) - RIM - u0 - GAP * (int(q[4]) - 1)) / int(q[4]), (float(q[3]) - RIM - v0 - GAP * (int(q[5]) - 1)) / int(q[5])]


## -> [which lot along, and across, how far one is in from its edge (below 0: on a walk)] at (u, v) from the garden's middle
static func lot(q: Array, u: float, v: float) -> Array:
	var s := spans(q)
	var au := absf(u) - float(s[0])
	var av := absf(v) - float(s[1])
	var i := clampi(floori(au / (float(s[2]) + GAP)), 0, int(q[4]) - 1)
	var r := clampi(floori(av / (float(s[3]) + GAP)), 0, int(q[5]) - 1)
	var a := au - i * (float(s[2]) + GAP)
	var b := av - r * (float(s[3]) + GAP)
	return [i, r, minf(minf(minf(a, float(s[2]) - a), minf(b, float(s[3]) - b)), v2(u, v).length() - float(q[6]) - ROUND)]


## a lot's outline, in the quarter where u and v are above 0, `by` in from its edge
static func outline(q: Array, i: int, r: int, by := 0.0) -> PackedVector2Array:
	var s := spans(q)
	var b := Rect2(float(s[0]) + i * (float(s[2]) + GAP), float(s[1]) + r * (float(s[3]) + GAP), s[2], s[3]).grow(-by)
	var away := float(q[6]) + ROUND + by
	var out := PackedVector2Array()
	if b.position.length() < away:      # (the walk round the basin takes its corner)
		var a0 := asin(clampf(b.position.y / away, 0.0, 1.0))
		var a1 := acos(clampf(b.position.x / away, 0.0, 1.0))
		for j in 9:
			var a := lerpf(a1, a0, j / 8.0)
			out.append(v2(cos(a), sin(a)) * away)
	else:
		out.append(b.position)
	out.append_array(PackedVector2Array([v2(b.end.x, b.position.y), b.end, v2(b.position.x, b.end.y)]))
	return out


## the corners of its lawn which are square
static func corners(q: Array, i: int, r: int) -> Array:
	var out: Array = []
	var l := outline(q, i, r, BED + HEDGE + 0.06)
	for p in Array(l).slice(l.size() - 3) if l.size() > 4 else Array(l):
		out.append(p)
	return out


## the beds beside the canal: [from z, to z, planted with, the middle of the walk before them, off the axis]
static func beds() -> Array:
	return [[HEAD - 0.2, REACHES[0][1] + 0.3, 6, BESIDE], [REACHES[1][0] - 0.3, MID + LOTUS + 1.6, 4, BESIDE], [MID - LOTUS - 1.6, REACHES[1][1] + 0.3, 2, BESIDE],
		[SLOPE[0] - 0.3, SLOPE[1] + 1.7, 1, BESIDE], [STILL[0] - 1.6, STILL[1] + 0.4, 3, 4.6]]


## all of it for the land's shader, which draws what is too far off to be planted
static func told(m: ShaderMaterial) -> void:
	var a := PackedVector4Array()
	var b := PackedVector4Array()
	var c := PackedVector4Array()
	var d := PackedVector4Array()
	var e := PackedVector3Array()
	for q: Array in GARDENS:
		var s := spans(q)
		a.append(Vector4(q[0], q[1], q[2], q[3]))
		b.append(Vector4(q[4], q[5], q[6], q[9]))
		c.append(Vector4(s[0], s[1], s[2], s[3]))
	for q: Array in beds():
		d.append(Vector4(q[0], q[1], q[3], q[2]))
	for q: Array in PLANTING:
		e.append(q[4])
	m.set_shader_parameter("gardens", GARDENS.size())
	m.set_shader_parameter("gard_a", a)
	m.set_shader_parameter("gard_b", b)
	m.set_shader_parameter("gard_c", c)
	m.set_shader_parameter("beds", d.size())
	m.set_shader_parameter("beside", d)
	m.set_shader_parameter("planting", e)
	m.set_shader_parameter("strip", Vector3(HEAD + 0.6, STILL[1] - 1.5, VERGE))


# ------------------------------------------------------------------ to build
static func draw(z: Node3D, k: Cd) -> void:
	var t0 := Time.get_ticks_msec()
	var f := Flow.new()
	var gr := Plants.new(2912)
	gr.tile = 96.0
	for j in GARDENS.size():
		_garden(z, k, f, gr, j)
	_canal(z, k, f, gr)
	f.build(z, "Quarters", {"rate": 1.3, "far": 220.0})
	var got: Dictionary = gr.build(z, z.call("layers"), null, 2.0, 230.0)
	print("  the town's gardens: %d plants in %d meshes; %d ms" % [got["plants"], got["nodes"], Time.get_ticks_msec() - t0])


static func _garden(z: Node3D, k: Cd, f: Flow, gr: Plants, j: int) -> void:
	var q: Array = GARDENS[j]
	var c := v2(q[0], q[1])
	var A: float = q[2]
	var B: float = q[3]
	var R: float = q[6]
	var cw: float = q[7]
	var rw: float = q[8]
	# water: the basin lies as high as the ground on its upper side, the canal by as much lower as makes a small fall on either hand
	var yb := g(c.x, c.y + R) + 0.08
	var yc := maxf(g(c.x - A * 0.5, c.y + cw + KERB), g(c.x + A * 0.5, c.y + cw + KERB)) + 0.05
	yc = minf(yc, yb - 0.12)
	var foot := g(c.x, c.y - R) - 0.4
	_basin(z, k, c, R, yb, foot, 16 if R > 4.0 else 12, [0.0, PI * 0.5, PI], cw * 0.8)
	var end := A - RIM - 0.4
	var house: Array = []
	for h: Array in houses():
		if int(h[0]) == j:
			house = h
	for s: float in [-1.0, 1.0]:
		var there := not house.is_empty() and s == float(house[2])      # (on that side it begins in the house at the end of the garden)
		var x0 := c.x + s * (R - 0.10)
		var x1 := c.x + s * (A + 0.10 if there else end)
		_reach_x(k, minf(x0, x1), maxf(x0, x1), c.y, cw, yc, foot, s if there else 0.0)
		f._hush = true
		f.sheet(PackedVector3Array([Vector3(c.x + s * (R + 0.30), yb, c.y - s * cw * 0.72), Vector3(c.x + s * (R + 0.30), yb, c.y), Vector3(c.x + s * (R + 0.30), yb, c.y + s * cw * 0.72)]), Vector3(s * 0.5, 0, 0), yc, {"dense": 0.7, "air": 0.25, "seg": 5})
		f._hush = false
		# (a small jet in the middle of each bay of it)
		var sp := spans(q)
		for i in int(q[4]):
			var u := float(sp[0]) + float(sp[2]) * 0.5 + i * (float(sp[2]) + GAP)
			f._hush = i > 0
			f.tulip(Vector3(c.x + s * u, yc + 0.02, c.y), 0.55 if cw < 1.0 else 0.85, yc, 7, cw * 0.75)
			f._hush = false
	if R >= 4.0:
		z.figure("res://data/citadel/props/cd_lotus_fountain_hero.glb", Vector3(c.x, yb - 0.16, c.y), 0.0, 2.15)
		k.sol_cyl(Vector3(c.x, yb - 0.20, c.y), 0.74, 2.2)
		f.jet(Vector3(c.x, yb + 1.88, c.y), 1.6, yb, {"r": 0.08, "n": 18, "wide": 0.45})
	else:
		f.jet(Vector3(c.x, yb + 0.25, c.y), 1.1 + R * 0.35, yb, {"r": 0.05 + R * 0.012, "n": 16, "wide": 0.32 + R * 0.05})
		k.put(_lily(k, 0.34 + R * 0.05), Transform3D(Basis.IDENTITY, Vector3(c.x, yb - 0.06, c.y)))
	# the rill: down the hill to the basin, and on from it
	_rill(k, f, c.x, c.y + B - 2.6, c.y + R - 0.42, rw, INF, foot)
	_rill(k, f, c.x, c.y - R + 0.10, c.y - B + 2.3, rw, yb, foot)
	_spring(z, k, f, Vector3(c.x, 0, c.y + B - 2.6), rw)
	k.bx(PALE, c.x - rw - KERB, g(c.x, c.y - B + 2.0) - 0.3, c.y - B + 1.35, c.x + rw + KERB, g(c.x, c.y - B + 2.0) + 0.05, c.y - B + 2.3, 0.02, "b")      # (and at the end of the garden it goes under a slab)
	for t: float in [-1.0, 1.0]:      # (and where the walk round the basin comes to it there is a slab over it)
		k.bx("cal", c.x - rw - KERB * 0.8 - 0.05, rill_y(q, t) + 0.10, c.y + t * across(q) - 0.46, c.x + rw + KERB * 0.8 + 0.05, rill_y(q, t) + 0.20, c.y + t * across(q) + 0.46, 0.015, "")
		k.sol_box(c.x - rw - KERB * 0.8 - 0.05, rill_y(q, t) - 0.3, c.y + t * across(q) - 0.46, c.x + rw + KERB * 0.8 + 0.05, rill_y(q, t) + 0.20, c.y + t * across(q) + 0.46)
	_wall(z, k, q, house)
	_lots(z, k, gr, j)
	if not house.is_empty():
		Baradari.build(z, k, f, gr, house[1], house[2], yc, j)
	z.hears("rill", Vector3(c.x, yb, c.y), 50.0 + R * 1.4)


## how high the basin lies, and the canal
static func levels(q: Array) -> Array:
	var c := v2(q[0], q[1])
	var yb := g(c.x, c.y + float(q[6])) + 0.08
	var o := float(q[7]) + KERB
	return [yb, minf(maxf(g(c.x - float(q[2]) * 0.5, c.y + o), g(c.x + float(q[2]) * 0.5, c.y + o)) + 0.05, yb - 0.12)]


## how high the rill lies where the walk round the basin crosses it: above the basin (t = 1) and below it (-1)
static func rill_y(q: Array, t: float) -> float:
	var c := v2(q[0], q[1])
	var za := c.y + float(q[3]) - 2.6 if t > 0.0 else c.y - float(q[6]) + 0.10
	var zb := c.y + float(q[6]) - 0.42 if t > 0.0 else c.y - float(q[3]) + 2.3
	var y := INF if t > 0.0 else float(levels(q)[0])
	var n := maxi(2, roundi((za - zb) / 3.0))
	var l := (za - zb) / n
	for i in n:
		y = minf(g(c.x, za - l * i) + 0.07, y - 0.10)
		if za - l * (i + 1) <= c.y + t * across(q):
			break
	return y


## a level reach of water along x, its kerbs and its two ends. open: the end (-1: at x0, 1: at x1) at which it is let in from elsewhere, and has no kerb
static func _reach_x(k: Cd, x0: float, x1: float, zz: float, w: float, y: float, foot: float, open := 0.0) -> void:
	for s: float in [-1.0, 1.0]:
		var a := minf(s * w, s * (w + KERB))
		k.bx(PALE, x0, minf(foot, y - 0.6), zz + a, x1, y + 0.12, zz + a + KERB, 0.014, "b")
		k.sol_box(x0, y - 0.6, zz + a, x1, y + 0.12, zz + a + KERB)
	for x: float in [x0, x1 - KERB]:
		if open < 0.0 and x == x0 or open > 0.0 and x != x0:
			continue
		k.bx(PALE, x, minf(foot, y - 0.6), zz - w, x + KERB, y + 0.12, zz + w, 0.014, "bns")
	var out := x0 > 0.0 if open == 0.0 else open < 0.0
	Flow.ribbon(k, "wa.canal", PackedVector2Array([v2(x0 if out else x1, zz), v2(x1 if out else x0, zz)]), w * 2.0, y)
	k.sol_floor(Cd.rect2(x0, zz - w, x1, zz + w), y - 0.25, 0.4)


## water that comes down the hill along z in steps, from za to zb: each reach of it is level, and lies over the ground at its upper end. y0: how high the first one lies at most
static func _rill(k: Cd, f: Flow, x: float, za: float, zb: float, w: float, y0: float, _foot: float) -> void:
	var n := maxi(2, roundi((za - zb) / 3.0))
	var l := (za - zb) / n
	var last := y0
	for i in n:
		var a := za - l * i
		var b := a - l
		var y := minf(g(x, a) + 0.07, last - 0.10)
		var low := g(x, b) - 0.45
		for s: float in [-1.0, 1.0]:
			var e := minf(s * w, s * (w + KERB * 0.8))
			k.bx(PALE, x + e, low, b, x + e + KERB * 0.8, y + 0.10, a, 0.012, "b")
			k.sol_box(x + e, low, b, x + e + KERB * 0.8, y + 0.10, a)
		k.bx("cal", x - w, low, b, x + w, y - 0.012, b + 0.12, 0.0, "bew")
		Flow.ribbon(k, "wa.canal", PackedVector2Array([v2(x, a), v2(x, b)]), w * 2.0, y, {"from": l * i})
		if i < n - 1:
			f._hush = i % 4 != 0
			f.sheet(PackedVector3Array([Vector3(x + w, y, b), Vector3(x, y, b), Vector3(x - w, y, b)]), Vector3(0, 0, -0.42), minf(g(x, b) + 0.07, y - 0.10), {"dense": 0.75, "air": 0.30, "seg": 4})
			f._hush = false
		last = y


## where the rill comes out: a block of the pale stone with a lotus on it, and three pipes
static func _spring(z: Node3D, k: Cd, f: Flow, p: Vector3, w: float) -> void:
	var y := g(p.x, p.z)
	k.bx(LIME, p.x - w - 0.42, y - 0.4, p.z, p.x + w + 0.42, y + 1.02, p.z + 0.44, 0.03, "b")
	k.bx(BAND, p.x - w - 0.43, y + 0.90, p.z - 0.01, p.x + w + 0.43, y + 1.02, p.z + 0.45, 0.0, "tb")
	k.bx(PALE, p.x - w - 0.47, y + 1.02, p.z - 0.05, p.x + w + 0.47, y + 1.09, p.z + 0.49, 0.015, "")
	k.sol_box(p.x - w - 0.42, y - 0.4, p.z, p.x + w + 0.42, y + 1.10, p.z + 0.44)
	k.lathe_z("cal", Vector3(p.x, y + 0.62, p.z), 0.25, -0.06, 16, false)
	for s: float in [-0.5, 0.0, 0.5]:
		var o := Vector3(p.x + s * w * 1.1, y + (0.62 if s == 0.0 else 0.50), p.z)
		k.tube("bron", PackedVector3Array([o, o + Vector3(0, -0.01, -0.12), o + Vector3(0, -0.05, -0.20)]), [0.034, 0.030, 0.026], 8, true)
		f._hush = true
		f.pour(o + Vector3(0, -0.055, -0.20), Vector3(0, 0, -0.45), y + 0.07, 0.016, 5, int(absf(p.x) + s * 10.0))
		f._hush = false


## a basin like an open flower: its rim is cut in as many petals as `n`, one more ring of them stands a hand lower, and in that lies the water. gaps: where it runs over (angles
## from +x towards -z), `gw` half as wide as each
static func _basin(z: Node3D, k: Cd, c: Vector2, R: float, y: float, foot: float, n: int, gaps: Array, gw: float) -> void:
	var m := 6
	var N := n * m
	var top := y + 0.20
	var at := func(r: float, j: int, deep: float) -> Vector2:
		var a := TAU * j / N
		var s := absf(sin(a * n * 0.5))
		return c + v2(cos(a), -sin(a)) * (r - deep * (1.0 - s))
	var up := func(p: Vector2, h: float) -> Vector3: return Vector3(p.x, h, p.y)
	var pool := PackedVector2Array()
	var W := 0.34 + R * 0.02
	for j in N:
		var a := TAU * (j + 0.5) / N
		var open := false
		for e: float in gaps:
			if absf(angle_difference(a, e)) * R < gw:
				open = true
		var A: Vector2 = at.call(R + 0.02, j, 0.0)
		var A2: Vector2 = at.call(R + 0.02, j + 1, 0.0)
		var C: Vector2 = at.call(R - W, j, 0.11 + R * 0.02)
		var C2: Vector2 = at.call(R - W, j + 1, 0.11 + R * 0.02)
		var D: Vector2 = at.call(R - W - 0.36, j, 0.10 + R * 0.02)
		var D2: Vector2 = at.call(R - W - 0.36, j + 1, 0.10 + R * 0.02)
		pool.append(D)
		var o := v2(cos(a), -sin(a))
		var out := Vector3(o.x, 0, o.y)
		var E: Vector2 = at.call(R + 0.02 + EAVES, j, 0.0)      # (the coping's edge)
		var E2: Vector2 = at.call(R + 0.02 + EAVES, j + 1, 0.0)
		var h: float = y - 0.012 if open else top
		k.quad(DEEP, up.call(A, foot), up.call(A2, foot), up.call(A2, h - 0.07), up.call(A, h - 0.07), out)
		k.quad(PALE if not open else "cal", up.call(A, h - 0.09), up.call(A2, h - 0.09), up.call(E2, h - 0.08), up.call(E, h - 0.08), Vector3.DOWN)
		k.quad(PALE if not open else "cal", up.call(E, h - 0.08), up.call(E2, h - 0.08), up.call(E2, h), up.call(E, h), out)
		k.quad(PALE if not open else "cal", up.call(E, h), up.call(E2, h), up.call(C2, h), up.call(C, h), Vector3.UP)
		k.quad("cal", up.call(C, y - 0.3), up.call(C2, y - 0.3), up.call(C2, h), up.call(C, h), -out)
		if not open:
			k.quad("cal", up.call(C, y + 0.07), up.call(C2, y + 0.07), up.call(D2, y + 0.07), up.call(D, y + 0.07), Vector3.UP)      # (the second ring)
			k.quad("cal", up.call(D, y - 0.2), up.call(D2, y - 0.2), up.call(D2, y + 0.07), up.call(D, y + 0.07), -out)
		if j % m == 0:
			var hull := PackedVector3Array()
			for i in [0, m]:
				for r: float in [R + EAVES, R - W]:
					var p: Vector2 = c + v2(cos(TAU * (j + i) / N), -sin(TAU * (j + i) / N)) * r
					hull.append(up.call(p, foot))
					hull.append(up.call(p, top - (0.2 if open else 0.0)))
			k.sol_hull(hull)
	k.flat("wa.lotus", pool, y)
	var under := PackedVector2Array()      # (and under the open places as far as the lip)
	for e: float in gaps:
		var d := v2(cos(e), -sin(e))
		var s := v2(-d.y, d.x)
		under = PackedVector2Array([c + d * (R + EAVES) + s * gw, c + d * (R - W - 0.6) + s * gw, c + d * (R - W - 0.6) - s * gw, c + d * (R + EAVES) - s * gw])
		k.flat("wa.lotus", under, y - 0.004)
		for q: float in [-1.0, 1.0]:      # (a post on either hand of it)
			k.push(Transform3D(Basis(Vector3.UP, e), Vector3(c.x + d.x * (R - W * 0.5) + s.x * q * (gw + 0.09), 0.0, c.y + d.y * (R - W * 0.5) + s.y * q * (gw + 0.09))))
			k.bx(PALE, -W * 0.5 - 0.09, foot, -0.13, W * 0.5 + EAVES + 0.04, top + 0.07, 0.13, 0.015, "b")
			k.pop()
	k.sol_floor(pool, y - 0.35, 0.4)
	_leaves(k, c, R - 0.005, top - 0.10 - minf(0.62, 0.22 + R * 0.09), top - 0.085)


## two rows of lotus leaves cut from the stone under a basin's coping, the hinder ones looking out between the others
static func _leaves(k: Cd, c: Vector2, r: float, y0: float, y1: float) -> void:
	var h := y1 - y0
	var n := roundi(TAU * r / (h * 0.62))
	var w := TAU * r / n
	for row in 2:
		var nm := _leaf(k, w * (1.06 if row == 0 else 0.985), h if row == 0 else h * 0.80, 0.036 if row == 0 else 0.080)
		for j in n:
			var a := TAU * (j + 0.5 * row) / n
			k.put(nm, Transform3D(Basis(Vector3.UP, PI * 0.5 + a), Vector3(c.x + cos(a) * r, y0, c.y - sin(a) * r)))


## one of them: a rim left standing along its edge, a rib up its middle, and a tip that bends outwards
static func _leaf(k: Cd, w: float, h: float, deep: float) -> String:
	var nm := "gq_leaf_%d_%d_%d" % [roundi(w * 1000), roundi(h * 1000), roundi(deep * 1000)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var U := [-1.0, -0.93, -0.84, -0.74, -0.46, -0.20, -0.11, -0.05, 0.0, 0.05, 0.11, 0.20, 0.46, 0.74, 0.84, 0.93, 1.0]
	var rows: Array = []
	for q: Array in [[0.0, 0.82, 0.30], [0.16, 0.94, 0.66], [0.34, 1.0, 0.90], [0.52, 1.0, 1.0], [0.67, 0.955, 1.0], [0.785, 0.845, 0.98], [0.875, 0.665, 1.02], [0.945, 0.42, 1.16], [0.985, 0.17, 1.32], [1.0, 0.012, 1.40]]:
		var l := PackedVector3Array()
		var thin := minf(1.0, float(q[1]) / 0.6)
		for u: float in U:
			var e := absf(u)
			var o := deep * float(q[2]) * sqrt(maxf(0.0, 1.0 - 0.80 * u * u)) + 0.004
			o += thin * (0.013 * exp(-pow((e - 0.87) / 0.075, 2.0)) + 0.012 * exp(-pow(u / 0.055, 2.0)) - 0.007 * exp(-pow((e - 0.155) / 0.06, 2.0)) - 0.008 * exp(-pow((e - 0.72) / 0.07, 2.0)))
			l.append(Vector3(u * w * 0.5 * float(q[1]), h * float(q[0]), o))
		rows.append(l)
	p.sheet(CARVED, rows, false, 1.0, true)
	return nm


static func _lily(k: Cd, r: float) -> String:
	var nm := "gq_lily_%d" % int(r * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("cal", PackedVector2Array([v2(r * 0.34, 0.0), v2(r * 0.26, 0.10), v2(r * 0.34, 0.16), v2(r * 0.96, 0.27), v2(r, 0.31), v2(r * 0.9, 0.30), v2(r * 0.12, 0.24)]), 20)
	p.lathe("bron", PackedVector2Array([v2(0.05, 0.20), v2(0.035, 0.34), v2(0.02, 0.36), v2(0.004, 0.36)]), 10)
	return nm


# ------------------------------------------------------------------ the wall round a garden
static func _wall(z: Node3D, k: Cd, q: Array, house: Array) -> void:
	var c := v2(q[0], q[1])
	var A: float = q[2]
	var B: float = q[3]
	var key: String = q[10]
	var gate := 1.55
	var door := float(q[7]) + KERB + 0.15      # (at its two ends there is a way in on either hand of the canal)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_run(k, c + v2(t * (gate + 0.35), s * B), c + v2(t * A, s * B), key, v2(0, -s))
			_run(k, c + v2(s * A, t * (door + 1.75)), c + v2(s * A, t * B), key, v2(-s, 0))
		if house.is_empty() or s != float(house[2]):
			_run(k, c + v2(s * A, -door), c + v2(s * A, door), key, v2(-s, 0))
		var y := g(c.x, c.y + s * B)
		_gate(k, Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(c.x, y, c.y + s * B)), gate, key)


## a stretch of it: panels two metres long, each level, each a little lower than the last where the hill falls
static func _run(k: Cd, a: Vector2, b: Vector2, key: String, _inside: Vector2) -> void:
	var L := a.distance_to(b)
	if L < 0.3:
		return
	var n := maxi(1, roundi(L / 2.0))
	var d := (b - a) / n
	var nm := _panel(k, key)
	for i in n:
		var p := a + d * (i + 0.5)
		var y := maxf(g(p.x - d.x * 0.5, p.y - d.y * 0.5), g(p.x + d.x * 0.5, p.y + d.y * 0.5))
		k.put(nm, Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)) * Basis.from_scale(Vector3(d.length() / 2.0, 1, 1)), Vector3(p.x, y, p.y)))
	for e: Vector2 in [a, b]:
		k.put(_pier(k, key), Transform3D(Basis.IDENTITY, Vector3(e.x, g(e.x, e.y) + 0.02, e.y)))


static func _panel(k: Cd, key: String) -> String:
	var nm := "gq_wall_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 400.0)
	p.bx(PALE, -1.0, -0.55, -0.21, 1.0, 0.10, 0.21, 0.0, "bew")
	p.bx(key, -1.0, 0.10, -0.165, 1.0, 0.56, 0.165, 0.0, "btew")
	p.bx(PALE, -1.0, 0.56, -0.215, 1.0, 0.635, 0.215, 0.012, "ew")
	for i in 4:      # (steps cut in little merlons, four to a panel)
		var x := -0.75 + 0.5 * i
		p.bx(key, x - 0.185, 0.635, -0.085, x + 0.185, 0.72, 0.085, 0.0, "b")
		p.bx(key, x - 0.115, 0.72, -0.085, x + 0.115, 0.80, 0.085, 0.0, "b")
		p.bx(PALE, x - 0.05, 0.80, -0.085, x + 0.05, 0.87, 0.085, 0.0, "b")
	p.sol_box(-1.0, -0.55, -0.21, 1.0, 0.86, 0.21)
	return nm


static func _pier(k: Cd, key: String) -> String:
	var nm := "gq_pier_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 400.0)
	p.bx(PALE, -0.29, -0.5, -0.29, 0.29, 0.14, 0.29, 0.012, "b")
	p.bx(key, -0.24, 0.14, -0.24, 0.24, 0.86, 0.24, 0.0, "tb")
	p.bx(PALE, -0.30, 0.86, -0.30, 0.30, 0.95, 0.30, 0.012, "")
	p.bx(PALE, -0.19, 0.95, -0.19, 0.19, 1.06, 0.19, 0.012, "b")
	p.bx(PALE, -0.09, 1.06, -0.09, 0.09, 1.17, 0.09, 0.012, "b")
	p.sol_box(-0.29, -0.5, -0.29, 0.29, 1.1, 0.29)
	return nm


static func _gate(k: Cd, fr: Transform3D, w: float, key: String) -> void:
	var op := {"w": w * 2.0 - 0.7, "h": 2.9, "head": "persian", "n": 10, "orders": [[0.10, 0.06, "cal"], [0.22, 0.05, "kash"]], "rev": LIME, "sill": "cu.sl"}
	Garden.arch(k, fr, w + 0.55, 3.75, 0.74, op, {"key": key, "foot": PALE, "frieze": "kash", "band": 0.42, "cap": PALE, "crest": ["step", key, 0.62, 0.42]})


# ------------------------------------------------------------------ what is planted
static func _lots(z: Node3D, k: Cd, gr: Plants, j: int) -> void:
	var q: Array = GARDENS[j]
	var c := v2(q[0], q[1])
	var rng := gr.rng
	var s := spans(q)
	var brick := _teeth(k)
	var hedge := _clipped(k)
	for i in int(q[4]):
		for r in int(q[5]):
			var pl: Array = PLANTING[(int(q[9]) + i + r * 3) % PLANTING.size()]
			var middle := v2(float(s[0]) + i * (float(s[2]) + GAP) + float(s[2]) * 0.5, float(s[1]) + r * (float(s[3]) + GAP) + float(s[3]) * 0.5)
			var small := minf(s[2], s[3]) < 7.0
			# (planned once, and set out four times)
			var set_: Array = []      # [key, where, size, how deep, turn]
			_along(outline(q, i, r, 0.24), 0.27, func(p: Vector2, _d: Vector2) -> void: set_.append([pl[1], p + v2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05)), rng.randf_range(0.46, 0.64), -0.03]))
			_along(outline(q, i, r, 0.80), 0.60, func(p: Vector2, d: Vector2) -> void:
				var o := v2(-d.y, d.x) * rng.randf_range(-0.16, 0.16)
				set_.append([pl[0], p + o, rng.randf_range(0.40, 0.56), 0.10]))
			_along(outline(q, i, r, 0.98), 1.9, func(p: Vector2, d: Vector2) -> void:
				for e in 2:
					set_.append([pl[2], p + d * (0.34 * e - 0.17) + v2(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.1, 0.1)), rng.randf_range(0.62, 0.86), 0.04]))
			if not small:
				var star := _star(1.55)
				_along(star, 0.34, func(p: Vector2, _d: Vector2) -> void: set_.append([pl[1], middle + p * 0.86, rng.randf_range(0.5, 0.7), -0.03]))
				for e in 15:
					set_.append([pl[2 if e % 3 == 0 else 0], middle + v2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 0.85, rng.randf_range(0.30, 0.42) if e % 3 else rng.randf_range(0.5, 0.7), 0.08])
				var in_ := outline(q, i, r, BED + HEDGE + 0.42)      # (in the grass: two drifts, one through the other)
				# the wreath, the corners, and what comes up in the grass by itself
				for e in 58:
					var a := TAU * (e + rng.randf_range(-0.2, 0.2)) / 58.0
					set_.append([pl[1], middle + v2(cos(a), sin(a)) * WREATH, rng.randf_range(0.48, 0.66), -0.02])
				for p0: Vector2 in corners(q, i, r):
					var to_ := (middle - p0).sign()
					for ring: Array in [[0.42, 2], [1.12, 4], [1.78, 7]]:
						for e in int(ring[1]):
							var a := PI * 0.5 * (e + 0.5) / float(ring[1]) + rng.randf_range(-0.05, 0.05)
							set_.append([pl[0] if float(ring[0]) != 1.12 or e % 2 else pl[2], p0 + v2(cos(a) * to_.x, sin(a) * to_.y) * float(ring[0]), rng.randf_range(0.34, 0.44), 0.09])
					for e in 11:
						var a := PI * 0.5 * (e + 0.5) / 11.0
						set_.append([pl[1], p0 + v2(cos(a) * to_.x, sin(a) * to_.y) * (CORNER - 0.08), rng.randf_range(0.46, 0.60), -0.02])
				var kinds: Array = [["daisy", "cup.wh"], ["cup.go", "daisy"], ["cup.pk", "daisy"], ["cup.vi", "daisy"]][(i + r * 2 + j) % 4]
				for n in 44:
					var p := middle + v2(rng.randf_range(-0.5, 0.5) * float(s[2]), rng.randf_range(-0.5, 0.5) * float(s[3]))
					if Geometry2D.is_point_in_polygon(p, in_) and p.distance_to(middle) > WREATH + 0.3:
						set_.append([kinds[0 if n % 3 else 1], p, rng.randf_range(0.42, 0.62), 0.0])
			var size := rng.randf_range(0.62, 0.78) if small else rng.randf_range(0.78, 0.98)
			for su: float in [-1.0, 1.0]:
				for sv: float in [-1.0, 1.0]:
					var to := func(p: Vector2) -> Vector2: return c + v2(p.x * su, p.y * sv)
					for e: Array in set_:
						var p: Vector2 = to.call(e[1])
						gr.put(e[0], Vector3(p.x, g(p.x, p.y) - float(e[3]), p.y), INF, e[2])
					var m: Vector2 = to.call(middle)
					z.grow().put(pl[3], Vector3(m.x, g(m.x, m.y) - 0.12, m.y), INF, size)
					_edge(k, brick, Array(outline(q, i, r, 0.05)).map(to), 1.0)
					_edge(k, hedge, Array(outline(q, i, r, BED + HEDGE * 0.5 + 0.04)).map(to), 1.0)
					if not small:
						_edge(k, brick, Array(_star(1.62)).map(func(p: Vector2) -> Vector2: return m + p), 0.62)
	var little := _sluice(k)
	for i in int(q[4]):
		for su: float in [-1.0, 1.0]:
			var p := c + v2(su * (float(s[0]) + i * (float(s[2]) + GAP) + float(s[2]) * 0.5), -float(q[7]))
			k.put(little, Transform3D(Basis.IDENTITY, Vector3(p.x, levels(q)[1], p.y)))
	# a bench wherever a walk between two lots comes to the wall
	for i in int(q[4]) - 1:
		var u := float(s[0]) + float(s[2]) + GAP * 0.5 + i * (float(s[2]) + GAP)
		for su: float in [-1.0, 1.0]:
			for sv: float in [-1.0, 1.0]:
				var p := c + v2(su * u, sv * (float(q[3]) - 0.62))
				k.put(Garden.bench(k, 1.5, "cal"), Transform3D(Basis(Vector3.UP, PI if sv > 0.0 else 0.0), Vector3(p.x, g(p.x, p.y) - 0.02, p.y)))
				if j == 0 and i == 0 and su < 0.0 and sv < 0.0:      # (the four quarters are alike to the last bush. But somebody has been sitting in this one)
					k.put(Craft.hat(k), Transform3D(Basis(Vector3.UP, 0.7), Vector3(p.x + 0.42, g(p.x, p.y) + 0.44, p.y + 0.03)))
			_bridge(k, v2(c.x + su * u, c.y), float(q[7]))


## a notch in the kerb with a board in it that one pulls up, and from there a gutter under slabs across the walk: so the lots below the canal are watered. (Those above it have the rill)
static func _sluice(k: Cd) -> String:
	var nm := "gq_sluice"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for x: float in [-0.15, 0.15]:
		p.bx(PALE, x - 0.05, 0.10, -KERB - 0.02, x + 0.05, 0.36, 0.02, 0.012, "b")
	p.bx("wal.o", -0.115, -0.04, -0.185, 0.115, 0.29, -0.150, 0.004, "")
	p.tube("iron", PackedVector3Array([Vector3(0, 0.28, -0.168), Vector3(0, 0.41, -0.168)]), 0.009, 6)
	p.tube("iron", PackedVector3Array([Vector3(-0.055, 0.41, -0.168), Vector3(0.055, 0.41, -0.168)]), 0.011, 6, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.067), Vector3(0, 0.0, -KERB)))
	for e in 4:
		p.bx("cal" if e % 2 == 0 else PALE, -0.14, -0.10, -0.48 * (e + 1) + 0.006, 0.14, 0.018, -0.48 * e - 0.006, 0.008, "b")
	p.pop()
	return nm


## from one side of the canal to the other, where a walk comes to it: two slabs and a step
static func _bridge(k: Cd, p: Vector2, w: float) -> void:
	var nm := "gq_bridge_%d" % int(w * 100)
	var a := w + KERB + 0.06
	if not k.has_part(nm):
		var b := k.piece(nm)
		b.bx("cal", -0.62, 0.0, -a, -0.01, 0.13, a, 0.015, "")
		b.bx("cal", 0.01, 0.0, -a, 0.62, 0.13, a, 0.015, "")
		for s: float in [-1.0, 1.0]:
			b.bx(PALE, -0.62, -0.75, minf(s * a, s * (a + 0.34)), 0.62, -0.06, maxf(s * a, s * (a + 0.34)), 0.015, "b")
		var h := PackedVector3Array()
		for x: float in [-0.62, 0.62]:
			h.append_array(PackedVector3Array([Vector3(x, 0.13, -a), Vector3(x, 0.13, a), Vector3(x, -0.5, -a - 1.1), Vector3(x, -0.5, a + 1.1), Vector3(x, -0.6, -a - 1.1), Vector3(x, -0.6, a + 1.1)]))
		b.sol_hull(h)
	var y := minf(maxf(g(p.x, p.y + w + KERB), g(p.x, p.y - w - KERB)) + 0.05, INF) + 0.125
	k.put(nm, Transform3D(Basis.IDENTITY, Vector3(p.x, y, p.y)))


## an eight-pointed star: two squares, one turned
static func _star(r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16.0
		out.append(v2(cos(a), sin(a)) * (r if j % 2 == 0 else r * 0.765))
	return out


static func _along(poly: PackedVector2Array, step: float, f: Callable) -> void:
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		var L := a.distance_to(b)
		var n := maxi(1, roundi(L / step))
		for i in n:
			f.call(a.lerp(b, (i + 0.5) / n), (b - a) / maxf(L, 1e-4))


## pieces a metre long laid along a closed line, on the slope as it is
static func _edge(k: Cd, nm: String, poly: Array, long: float) -> void:
	for j in poly.size():
		var a: Vector2 = poly[j]
		var b: Vector2 = poly[(j + 1) % poly.size()]
		var n := maxi(1, roundi(a.distance_to(b) / long))
		for i in n:
			var p := a.lerp(b, float(i) / n)
			var e := a.lerp(b, (i + 1.0) / n)
			var A := Vector3(p.x, g(p.x, p.y), p.y)
			var d := Vector3(e.x, g(e.x, e.y), e.y) - A
			var X := d.normalized()
			var Z := X.cross(Vector3.UP).normalized()
			k.put(nm, Transform3D(Basis(X * d.length(), Z.cross(X), Z), A + d * 0.5))


## bricks set on their corners along a bed, a metre of them
static func _teeth(k: Cd) -> String:
	var nm := "gq_teeth"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	for i in 8:
		var x := -0.4375 + 0.125 * i
		var up := 0.105 + 0.012 * sin(i * 2.4)
		p.push(Transform3D(Basis(Vector3.FORWARD, 0.70 + 0.05 * sin(i * 3.7)), Vector3(x, up - 0.105, 0.0)))
		p.bx("ad.#6d4638" if i % 3 else "ad.#8c6a54", -0.055, -0.055, -0.055, 0.055, 0.055, 0.055, 0.006, "")
		p.pop()
	return nm


## a metre of clipped green: its faces are as uneven as leaves are, and it has the picture of them
static func _clipped(k: Cd) -> String:
	var nm := "gq_hedge"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 160.0)
	var ns := FastNoiseLite.new()
	ns.seed = 41
	ns.frequency = 5.5
	var prof := [v2(0.17, -0.05), v2(0.20, 0.10), v2(0.205, 0.24), v2(0.19, 0.37), v2(0.13, 0.43), v2(0.0, 0.44), v2(-0.13, 0.43), v2(-0.19, 0.37), v2(-0.205, 0.24), v2(-0.20, 0.10), v2(-0.17, -0.05)]
	var rows: Array = []
	for q: Vector2 in prof:
		var row := PackedVector3Array()
		for i in 13:
			var x := -0.5 + i / 12.0
			var u := fposmod(x + 0.5, 1.0)      # (the ends of one fit the ends of the next)
			var o := ns.get_noise_3d(cos(TAU * u) * 0.16, q.y * 1.4 + 3.0, sin(TAU * u) * 0.16 + q.x * 1.6) * 0.055
			var n := v2(q.x, maxf(0.0, q.y - 0.30) * 1.6).normalized()
			row.append(Vector3(x, q.y + n.y * o, q.x + n.x * o))
		rows.append(row)
	p.sheet("hedgeb", rows, false, 1.0)
	return nm


# ------------------------------------------------------------------ the canal on the axis
static func _canal(z: Node3D, k: Cd, f: Flow, gr: Plants) -> void:
	# from the drum to the road, and from the road to the pool, and on from that to the next road
	var y := g(0, HEAD) + 0.16
	_pipes(z, k, f, HEAD, y)
	y = _steps_down(z, k, f, HEAD, REACHES[0][1], 1, y)
	_mouth(k, REACHES[0][1], y, -1.0)
	y = g(0, REACHES[1][0]) + 0.10
	_mouth(k, REACHES[1][0], y, 1.0)
	y = _steps_down(z, k, f, REACHES[1][0], MID + LOTUS - 0.45, 3, y)
	var yl := g(0, MID + LOTUS) + 0.10
	if y - yl > 0.12:
		var ze := MID + LOTUS - 0.47
		f.sheet(PackedVector3Array([Vector3(-HALF * 0.96, y, ze), Vector3(-HALF * 0.48, y, ze), Vector3(0, y, ze), Vector3(HALF * 0.48, y, ze), Vector3(HALF * 0.96, y, ze)]), Vector3(0, 0, -0.75), yl, {"dense": 0.80, "air": 0.30, "seg": 7})
		for x: float in [-1.0, 0.0, 1.0]:
			Flow.foam(z, Vector3(x, yl + 0.012, ze - 0.42), 0.55)
	var foot := g(0, MID - LOTUS) - 0.5
	_basin(z, k, v2(0, MID), LOTUS, yl, foot, 16, [PI * 0.5], HALF * 0.86)
	z.figure("res://data/citadel/props/cd_lotus_fountain_hero.glb", Vector3(0, yl - 0.16, MID), 0.0, 2.55)
	k.sol_cyl(Vector3(0, yl - 0.20, MID), 0.88, 2.6)
	f.jet(Vector3(0, yl + 2.22, MID), 2.5, yl, {"r": 0.12, "n": 28, "wide": 0.65})
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		f._hush = j > 0
		f.arc(Vector3(sin(a) * 3.1, yl + 0.05, MID + cos(a) * 3.1), Vector3(-sin(a) * 1.75, 3.9, -cos(a) * 1.75), yl + 0.05, 0.012, 0.030, 5, 14)
	f._hush = false
	y = _steps_down(z, k, f, MID - LOTUS - 0.15, REACHES[1][1], 3, yl - 0.55)
	f.sheet(PackedVector3Array([Vector3(HALF * 0.8, yl, MID - LOTUS - 0.06), Vector3(0, yl, MID - LOTUS - 0.06), Vector3(-HALF * 0.8, yl, MID - LOTUS - 0.06)]), Vector3(0, 0, -0.7), yl - 0.55, {"dense": 0.85, "air": 0.3, "seg": 7})
	_mouth(k, REACHES[1][1], y, -1.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := v2(sx * CHINAR.x, MID + sz * CHINAR.y)
			var h := g(p.x, p.y)
			k.put(_round_seat(k), Transform3D(Basis(Vector3.UP, sx * 0.4 + sz), Vector3(p.x, h, p.y)))
			z.grow().put("plane.s", Vector3(p.x, h + 0.20, p.y), INF, 1.0 + 0.03 * sx * sz)
			for e in 13:
				var a := TAU * e / 13.0 + gr.rng.randf_range(-0.2, 0.2)
				gr.put("clover" if e % 3 else "cup.wh", Vector3(p.x + cos(a) * gr.rng.randf_range(0.50, 0.76), h + 0.33, p.y + sin(a) * gr.rng.randf_range(0.50, 0.76)), INF, gr.rng.randf_range(0.34, 0.5))
	_slope(z, k)
	_still(z, k, f)
	for b: Array in beds():
		_beside(z, k, gr, b[0], b[1], PLANTING[b[2]], b[3])
	z.hears("sheet", Vector3(0, yl, MID), 60.0)
	z.hears("sheet", Vector3(0, g(0, -372.0), -372.0), 60.0)
	z.thing({"id": "land.canal", "p": Vector3(0, yl + 0.5, MID + LOTUS + 0.6), "kind": "look", "reach": 4.0})
	z.thing({"id": "land.still", "p": Vector3(0, g(0, STILL[1]) + 1.0, STILL[1] - 0.6), "kind": "look", "reach": 4.0})
	for q: Array in [[-4.3, -291.0], [4.3, -334.0], [-4.3, -365.0]]:
		z.omni(Vector3(q[0], g(q[0], q[1]) + 2.6, q[1]), Color(1.0, 0.80, 0.54), 1.3, 10.0, {"role": "soon", "by": 0.0, "nogi": true, "spec": 0.0})


## the stone round a tree by the lotus: one sits on it, with one's back to the trunk
static func _round_seat(k: Cd) -> String:
	var nm := "gq_round"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe(PALE, PackedVector2Array([v2(1.24, -0.45), v2(1.24, 0.12), v2(1.20, 0.13)]), 28)
	p.lathe(LIME, PackedVector2Array([v2(1.20, 0.13), v2(1.20, 0.36)]), 28)
	p.lathe("cal", PackedVector2Array([v2(1.20, 0.36), v2(1.31, 0.365), v2(1.33, 0.38), v2(1.33, 0.42), v2(1.31, 0.45), v2(0.88, 0.45), v2(0.86, 0.43), v2(0.86, 0.30)]), 28)
	p.flat("soil.k", Cd.ring(24, 0.87), 0.35)
	p.sol_cyl(Vector3(0, -0.45, 0), 1.31, 0.90)
	return nm


## out of the wall of the paved crossing before the drum: three pipes, as thick as an arm
static func _pipes(z: Node3D, k: Cd, f: Flow, zz: float, y: float) -> void:
	var w := HALF + KERB
	var W := w + 0.12
	var pier := 0.20
	k.bx(LIME, -W, y - 0.9, zz + 0.01, W, y + 0.86, zz + 0.50, 0.0, "bns")
	k.bx(PALE, -W - 0.06, y + 0.86, zz - 0.06, W + 0.06, y + 0.94, zz + 0.58, 0.015, "")
	k.sol_box(-W, y - 0.9, zz, W, y + 0.95, zz + 0.52)
	for s: float in [-1.0, 1.0]:      # a pier at either end, a leaf cut into its foot and its head
		k.bx("cal", minf(s * W, s * (W - pier)) - 0.012, y - 0.9, zz - 0.014, maxf(s * W, s * (W - pier)) + 0.012, y + 0.86, zz + 0.534, 0.008, "tb")
	# toward the canal: a field of turquoise in a frame of marble, out of which the pipes come
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, y, zz)))
	k.skin("cal", -W + pier, W - pier, -0.9, 0.86, [Cd.moved(Cd.outline("flat", (W - pier) * 2.0 - 0.14, 0.62, 1), v2(0, 0.17))], 0.0)
	k.skin("kash", -W + pier + 0.07, W - pier - 0.07, 0.17, 0.79, [], -0.012)
	k.pop()
	# toward the crossing: a wall of small arches one over the other, in every second a cup of oil, and in the rest what the gardeners have cut that morning
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, y, zz + 0.52)))
	var holes: Array = []
	var many := 11
	var step := (W - pier) * 2.0 / many
	for r in 2:
		for i in many:
			var p := v2((i - (many - 1) * 0.5) * step, 0.42 - 0.41 * r)
			holes.append(Cd.moved(Cd.outline("persian", 0.24, 0.32, 6), p))
			k.put(_nook(k, (i + r) % 2 == 0, (i * 3 + r * 5) % 4), Transform3D(Basis.IDENTITY, Vector3(p.x, p.y, 0)))
	k.skin("kash", -W + pier, W - pier, -0.12, 0.80, holes)
	k.skin("cal", -W + pier, W - pier, 0.80, 0.86, [], 0.006)
	k.skin("cal", -W + pier, W - pier, -0.9, -0.12, [], 0.006)
	k.pop()
	for j in 3:
		var p := Vector3((j - 1) * 0.98, y + 0.52, zz)
		k.lathe_z("cal", p, 0.24, -0.05, 16, false)
		k.tube("bron", PackedVector3Array([p, p + Vector3(0, -0.01, -0.22), p + Vector3(0, -0.06, -0.36)]), [0.070, 0.062, 0.052], 10, true)
		f._hush = j != 1
		f.pour(p + Vector3(0, -0.065, -0.36), Vector3(0, 0, -0.8), y, 0.034, 9, 70 + j)
		Flow.foam(z, Vector3(p.x, y + 0.012, zz - 0.62), 0.30)
	f._hush = false


## one of the small arches in it: round behind, and in it a cup of oil, or a pot of clay with flowers
static func _nook(k: Cd, lamp: bool, what: int) -> String:
	var nm := "gq_nook_lamp" if lamp else "gq_nook_%d" % what
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.niche({"s": 0.0, "w": 0.24, "h": 0.32, "head": "persian", "n": 6, "orders": [[0.0, 0.010, "cal"]], "rev": "cal"}, {"back": "pt.#23405e", "deep": 0.05, "tiers": 2, "cells": 4, "edge": "cal", "floor": "cal"})
	if lamp:
		Parts.oil_cup(p, Vector3(0, 0.072, -0.085), 0.80, "g.oil", "brass")
		return nm
	p.lathe_at("terrw", v2(0, -0.085), PackedVector2Array([v2(0.0, 0.004), v2(0.030, 0.004), v2(0.043, 0.030), v2(0.045, 0.058), v2(0.034, 0.078), v2(0.041, 0.086), v2(0.031, 0.088), v2(0.0, 0.070)]), 14)
	var hue: String = ["wo.#b5521c", "wo.#c9b9a0", "wo.#7a1f2c", "wo.#b98a2e"][what]
	for j in 9:
		var a := j * 2.399
		var r := 0.013 * sqrt(j + 0.3) * 1.15
		var c := Vector3(cos(a) * r, 0.118 + 0.026 * (1.0 - r / 0.045) + 0.006 * (j % 3), -0.085 + sin(a) * r * 0.8)
		p.tube("sk.#3c5a2c", PackedVector3Array([Vector3(cos(a) * r * 0.4, 0.074, -0.085 + sin(a) * r * 0.4), c]), 0.0016, 4)
		p.ball(hue, c, 0.0135 + 0.002 * (j % 2), 7, 0.62)
	return nm


## the arches in which it goes under a road, or comes out from under one (side: which way it opens)
static func _mouth(k: Cd, zz: float, y: float, side: float) -> void:
	var W := HALF + KERB + 0.12
	var t := 0.5
	var top := 0.74
	var a := zz if side > 0.0 else zz - t
	k.push(Transform3D(Basis(Vector3.UP, 0.0 if side < 0.0 else PI), Vector3(0, y, zz)))      # (its face looks along +z, over the canal)
	var holes: Array = []
	for i in 3:
		var op := {"s": (i - 1) * 0.90, "y": -0.34, "w": 0.70, "h": 0.80, "head": "persian", "n": 8, "orders": [[0.055, 0.030, "cal"]], "rev": "cal", "deep": 0.42, "fill": "void", "fill_d": 0.42, "sill": ""}
		holes.append(Cd.hole(op))
		k.opening(op)
	k.skin(LIME, -W, W, -0.9, 0.56, holes, 0.0)
	k.skin("kash", -W, W, 0.56, top, [], 0.004)
	k.bx(LIME, -W, -0.9, -t, W, top, 0.0, 0.0, "bts")
	k.bx("cal", -W - 0.008, 0.545, -t - 0.008, W + 0.008, 0.575, 0.012, 0.0, "")
	k.bx(PALE, -W - 0.06, top, -t - 0.06, W + 0.06, top + 0.08, 0.06, 0.015, "")
	k.pop()
	k.flat("wa.canal", Cd.rect2(-1.30, a, 1.30, a + t), y - 0.004)
	k.sol_box(-W, y - 0.9, a, W, y + top + 0.09, a + t)


## n level reaches from za down to zb, and between them slabs cut in scales. -> how high the last one lies
static func _steps_down(z: Node3D, k: Cd, f: Flow, za: float, zb: float, n: int, y0: float) -> float:
	const RUN := 1.15
	var l := (za - zb - RUN * (n - 1)) / n
	var y := y0
	for i in n:
		var a := za - (l + RUN) * i
		var b := a - l
		var foot := g(0, b) - 0.5
		for s: float in [-1.0, 1.0]:
			var e := minf(s * HALF, s * (HALF + KERB))
			k.bx(LIME, e + 0.03, foot, b, e + KERB - 0.03, y + 0.09, a, 0.0, "tb")
			k.bx(PALE, e - 0.01, y + 0.09, b - 0.02, e + KERB + 0.01, y + 0.16, a, 0.014, "")
			k.sol_box(e, foot, b, e + KERB, y + 0.16, a)
		k.bx("cal", -HALF, foot, b, HALF, y - 0.012, b + 0.14, 0.0, "bew")
		Flow.ribbon(k, "wa.canal", PackedVector2Array([v2(0, a), v2(0, b)]), HALF * 2.0, y, {"from": (l + RUN) * i})
		k.sol_floor(Cd.rect2(-HALF, b, HALF, a), y - 0.3, 0.3)
		if l > 3.0:
			for q: float in [0.30, 0.70]:
				f._hush = i > 0 or q > 0.5
				f.tulip(Vector3(0, y + 0.02, lerpf(a, b, q)), 1.05, y, 9, 1.1)
			f._hush = false
		if i < n - 1:
			var next := g(0, b - RUN) + 0.10
			_scales(k, b, y, b - RUN, next, HALF)
			for s: float in [-1.0, 1.0]:      # (its cheeks)
				var e := minf(s * HALF, s * (HALF + KERB))
				var P := PackedVector3Array([Vector3(e, y + 0.16, b), Vector3(e, next + 0.16, b - RUN), Vector3(e, foot - 0.4, b - RUN), Vector3(e, foot - 0.4, b)])
				var Q := PackedVector3Array()
				for v in P:
					Q.append(v + Vector3(KERB, 0, 0))
				k.quad(LIME, P[0], P[1], P[2], P[3], Vector3.LEFT)
				k.quad(LIME, Q[0], Q[1], Q[2], Q[3], Vector3.RIGHT)
				k.quad(PALE, P[0], P[1], Q[1], Q[0], Vector3(0, RUN, -(y - next)).normalized())
				k.sol_hull(P + Q)
			Flow.foam(z, Vector3(0, next + 0.012, b - RUN - 0.35), 0.9)
			y = next
	return y


## a slab cut in scales, from (za, ya) down to (zb, yb)
static func _scales(k: Cd, za: float, ya: float, zb: float, yb: float, w: float) -> void:
	var L := v2(za - zb, ya - yb).length()
	var n := maxi(4, roundi(L / 0.16) * 2)
	var rows: Array = []
	for j in n + 1:
		var t := float(j) / n
		var up := 0.030 if j % 2 == 1 else 0.0
		var y := lerpf(ya, yb, t) + up * sin(PI * minf(1.0, t * 1.02))
		rows.append(PackedVector3Array([Vector3(-w, y, lerpf(za, zb, t)), Vector3(0, y + 0.004, lerpf(za, zb, t)), Vector3(w, y, lerpf(za, zb, t))]))
	k.sheet("wa.white", rows, false, 1.0)


## the long slope: marble all the way down, as the hill has it
static func _slope(z: Node3D, k: Cd) -> void:
	var za: float = SLOPE[0]
	var zb: float = SLOPE[1]
	var ys := PackedFloat32Array()
	var n := 100
	for j in n + 1:
		ys.append(g(0, lerpf(za, zb, float(j) / n)) + 0.24)
	for pass_ in 3:
		var s := ys.duplicate()
		for j in n + 1:
			ys[j] = (s[maxi(0, j - 2)] + s[maxi(0, j - 1)] + s[j] + s[mini(n, j + 1)] + s[mini(n, j + 2)]) / 5.0
	_mouth(k, za, ys[0], 1.0)
	var rows: Array = []
	for j in n * 2 + 1:
		var t := j / (n * 2.0)
		var i := mini(int(t * n), n - 1)
		var y := lerpf(ys[i], ys[i + 1], t * n - i) + (0.034 if j % 2 == 1 else 0.0)
		rows.append(PackedVector3Array([Vector3(-HALF, y, lerpf(za, zb, t)), Vector3(0, y + 0.005, lerpf(za, zb, t)), Vector3(HALF, y, lerpf(za, zb, t))]))
	k.sheet("wa.white", rows, false, 1.0)
	for j in range(0, n, 5):
		var a := lerpf(za, zb, float(j) / n)
		var b := lerpf(za, zb, float(j + 5) / n)
		for s: float in [-1.0, 1.0]:
			var e := minf(s * HALF, s * (HALF + KERB))
			var P := PackedVector3Array([Vector3(e, ys[j] + 0.17, a), Vector3(e, ys[j + 5] + 0.17, b), Vector3(e, ys[j + 5] - 0.8, b), Vector3(e, ys[j] - 0.8, a)])
			var Q := PackedVector3Array()
			for v in P:
				Q.append(v + Vector3(KERB, 0, 0))
			k.quad(LIME, P[0], P[1], P[2], P[3], Vector3.LEFT)
			k.quad(LIME, Q[0], Q[1], Q[2], Q[3], Vector3.RIGHT)
			k.quad(PALE, P[0], P[1], Q[1], Q[0], Vector3(0, a - b, -(ys[j] - ys[j + 5])).normalized())
			k.sol_hull(P + Q)
		var h := PackedVector3Array()
		for x: float in [-HALF, HALF]:
			h.append_array(PackedVector3Array([Vector3(x, ys[j], a), Vector3(x, ys[j + 5], b), Vector3(x, ys[j] - 0.6, a), Vector3(x, ys[j + 5] - 0.6, b)]))
		k.sol_hull(h)


## and the pool that does not move
static func _still(z: Node3D, k: Cd, f: Flow) -> void:
	var za: float = STILL[0]
	var zb: float = STILL[1]
	var w := 3.1
	var y := g(0, za) + 0.12
	var foot := g(0, zb) - 0.5
	for s: float in [-1.0, 1.0]:
		var e := minf(s * w, s * (w + 0.36))
		k.bx(LIME, e + 0.03, foot, zb, e + 0.33, y + 0.11, za, 0.0, "tb")
		k.bx(PALE, e - 0.01, y + 0.11, zb - 0.38, e + 0.37, y + 0.18, za + 0.38, 0.014, "")
		k.sol_box(e, foot, zb, e + 0.36, y + 0.18, za)
		k.bx(LIME, minf(s * (HALF + KERB), s * w), foot, za, maxf(s * (HALF + KERB), s * w), y + 0.11, za + 0.33, 0.0, "tb")      # (its upper end, either side of the slope)
		k.bx(PALE, minf(s * (HALF + KERB), s * w), y + 0.11, za - 0.01, maxf(s * (HALF + KERB), s * w), y + 0.18, za + 0.37, 0.014, "")
	k.bx(LIME, -w - 0.33, foot, zb - 0.33, w + 0.33, y + 0.11, zb, 0.0, "tb")
	k.bx(PALE, -w, y + 0.11, zb - 0.37, w, y + 0.18, zb + 0.01, 0.014, "")
	k.sol_box(-w - 0.36, foot, zb - 0.36, w + 0.36, y + 0.18, zb)
	Twin.pool(z, "StillPool", Cd.rect2(-w, zb, w, za), y, [Vector3(0.0, za - 0.3, 0.7)], ["land", "walls", "shells", "talar"], {"far": 75.0})
	k.sol_floor(Cd.rect2(-w, zb, w, za), y - 0.4, 0.4)
	Flow.foam(z, Vector3(0, y + 0.012, za - 0.5), 1.0)


## either side of the canal: a walk of river pebbles, a deep bed, trees in it, a hedge towards the carriageway
static func _beside(z: Node3D, k: Cd, gr: Plants, za: float, zb: float, pl: Array, in_: float) -> void:
	var rng := gr.rng
	var brick := _teeth(k)
	var hedge := _clipped(k)
	var n := ceili((za - zb) / 4.0)
	for s: float in [-1.0, 1.0]:
		var line := PackedVector2Array()
		var ys := PackedFloat32Array()
		for j in n + 1:
			var zz := lerpf(za, zb, float(j) / n)
			line.append(v2(s * in_, zz))
			ys.append(maxf(g(s * (in_ - 0.8), zz), g(s * (in_ + 0.8), zz)) + 0.035)
		Flow.ribbon(k, "pb.scale", line, 1.62, ys)
		var a := in_ + 0.95
		var b := minf(a + 3.0, 8.2)
		var box := [v2(s * a, za - 0.1), v2(s * b, za - 0.1), v2(s * b, zb + 0.1), v2(s * a, zb + 0.1)]
		_edge(k, brick, box, 1.0)
		_edge(k, hedge, [v2(s * (b + 0.22), za), v2(s * (b + 0.22), zb)], 1.0)
		_along(PackedVector2Array([v2(s * (a + 0.2), za - 0.3), v2(s * (a + 0.2), zb + 0.3)]), 0.27, func(p: Vector2, _d: Vector2) -> void:
			gr.put(pl[1], Vector3(p.x + rng.randf_range(-0.06, 0.06), g(p.x, p.y) + 0.03, p.y), INF, rng.randf_range(0.48, 0.66)))
		var rows := 3 if b - a > 2.4 else 2
		for r in rows:
			var x := s * (a + 0.72 + r * 0.78)
			_along(PackedVector2Array([v2(x, za - 0.5), v2(x, zb + 0.5)]), 0.72, func(p: Vector2, _d: Vector2) -> void:
				if p.y < zb + 0.4 or p.y > za - 0.4:
					return
				var at := v2(p.x + rng.randf_range(-0.14, 0.14), p.y + rng.randf_range(-0.2, 0.2))
				var tall := rng.randf() < (0.10 if r == 0 else 0.26)
				gr.put(pl[2] if tall else pl[0], Vector3(at.x, g(at.x, at.y) - (0.03 if tall else 0.10), at.y), INF, rng.randf_range(0.66, 0.92) if tall else rng.randf_range(0.44, 0.60) + 0.06 * r))
		var m := roundi((za - zb) / 8.4)
		for j in m:
			var zz := lerpf(za, zb, (j + 0.5) / m)
			var kind: String = "cypress.s" if j % 2 == 0 else str(pl[3])
			z.grow().put(kind, Vector3(s * (a + 1.5), g(s * (a + 1.5), zz) - 0.12, zz), INF, 1.35 if j % 2 == 0 else rng.randf_range(0.66, 0.80))


# ------------------------------------------------------------------ who goes there
## [which garden, which end of it (-1, 1), the place outside on which its ways in end]: where a path comes to it (cd_town.gd PATHS)
const DOORSTEPS := [[0, -1.0, 22.2, -320.25], [1, 1.0, -22.2, -320.25], [2, -1.0, 34.0, -268.0], [2, 1.0, 134.0, -268.0], [3, 1.0, -34.0, -268.0], [3, -1.0, -134.0, -268.0], [4, -1.0, 44.9, -145.6], [5, 1.0, -60.0, -136.0]]


static func _on(q: Array, u: float, v: float) -> Vector3:
	return Vector3(float(q[0]) + u, g(float(q[0]) + u, float(q[1]) + v) + 0.06, float(q[1]) + v)


## the ways through them, for the net of the town's ways (cd_lanes.gd): in at a gate, along the rill, a quarter round the basin, along the canal and out at its end; over the bridges and
## the slabs; from the canal to the benches; and beside the great canal down to the pool that does not move
static func walks() -> Array:
	var out: Array = []
	for j in GARDENS.size():
		var q: Array = GARDENS[j]
		var A: float = q[2]
		var B: float = q[3]
		var pu := _pu(q)
		var pv := _pv(q)
		var pr := _pr(q)
		var a0 := acos(clampf(pu / pr, 0.0, 1.0))
		var a1 := asin(clampf(pv / pr, 0.0, 1.0))
		var ends := gaps(q)
		for su: float in [-1.0, 1.0]:
			for sv: float in [-1.0, 1.0]:
				var l := PackedVector3Array([_on(q, su * 0.60, sv * (B + 0.95)), _on(q, su * 0.72, sv * (B - 0.5)), _on(q, su * pu, sv * (B - 1.6))])
				for e in 5:
					var a := lerpf(a0, a1, e / 4.0)
					l.append(_on(q, su * cos(a) * pr, sv * sin(a) * pr))
				for u in ends:
					l.append(_on(q, su * u, sv * pv))
				l.append_array(PackedVector3Array([_on(q, su * (A - 1.0), sv * pv), _on(q, su * (A - 0.3), sv * (float(q[7]) + 1.325)), _on(q, su * (A + 0.8), sv * (float(q[7]) + 1.325))]))
				for d: Array in DOORSTEPS:
					if int(d[0]) == j and float(d[1]) == su and l[-1].distance_to(Vector3(d[2], l[-1].y, d[3])) < 5.2:
						l.append(Vector3(d[2], g(d[2], d[3]) + 0.10, d[3]))
				out.append(l)
		for u in ends:
			for su: float in [-1.0, 1.0]:
				var a := float(q[7]) + KERB + 0.06
				var top := maxf(g(float(q[0]) + su * u, float(q[1]) + float(q[7]) + KERB), g(float(q[0]) + su * u, float(q[1]) - float(q[7]) - KERB)) + 0.05 + 0.125 + 0.13      # (as _bridge has it)
				var o := [Vector3(float(q[0]) + su * u, top, float(q[1]) + a - 0.1), Vector3(float(q[0]) + su * u, top, float(q[1]) - a + 0.1)]
				out.append(PackedVector3Array([_on(q, su * u, pv), o[0], o[1], _on(q, su * u, -pv)]))
				for sv: float in [-1.0, 1.0]:
					out.append(PackedVector3Array([_on(q, su * u, sv * pv), _on(q, su * u, sv * (B - 1.35))]))
		for t: float in [-1.0, 1.0]:
			var w := float(q[8]) + KERB * 0.8
			var y := rill_y(q, t) + 0.20
			out.append(PackedVector3Array([_on(q, -pu, t * across(q)), Vector3(float(q[0]) - w, y, float(q[1]) + t * across(q)), Vector3(float(q[0]) + w, y, float(q[1]) + t * across(q)), _on(q, pu, t * across(q))]))
	for h: Array in houses():
		out.append_array(Baradari.walks(h[1], h[2]))
	# beside the canal: from the road to the lotus, round it, and on to the next road; and from there down to the last pool
	var at := func(x: float, zz: float) -> Vector3: return Vector3(x, g(x, zz) + 0.06, zz)
	for s: float in [-1.0, 1.0]:
		out.append(PackedVector3Array([at.call(s * BESIDE, -286.0), at.call(s * BESIDE, -289.4), at.call(s * BESIDE, -302.0), at.call(s * BESIDE, MID + LOTUS + 1.8), at.call(s * 5.75, MID + 2.9), at.call(s * 5.85, MID), at.call(s * 5.75, MID - 2.9),
			at.call(s * BESIDE, MID - LOTUS - 1.8), at.call(s * BESIDE, -338.0), at.call(s * BESIDE, -351.0), at.call(s * BESIDE, -354.6)]))
		var down := PackedVector3Array([at.call(s * BESIDE, -357.4)])
		for j in 14:      # (it is steep here, and hollow)
			down.append(at.call(s * BESIDE, lerpf(-360.6, SLOPE[1] + 1.4, j / 13.0)))
		down.append_array(PackedVector3Array([at.call(s * 4.6, STILL[0] - 1.4), at.call(s * 4.6, -398.0), at.call(s * 4.6, STILL[1] - 1.1), at.call(s * 0.5, STILL[1] - 1.5)]))
		out.append(down)
	return out


## where one sits on the bench at the wall in garden j: before the walk between its lots i, in the quarter (su, sv), `by` beside its middle -> [the seat, which way one looks]
static func on_bench(j: int, i: int, su: float, sv: float, by := 0.0) -> Array:
	var q: Array = GARDENS[j]
	var x := float(q[0]) + su * float(gaps(q)[i])
	var zz := float(q[1]) + sv * (float(q[3]) - 0.62)
	return [Vector3(x + by, g(x, zz) + 0.43, zz - sv * 0.04), PI if sv > 0.0 else 0.0]


## [{line, look, sex, from, to, stays: as in cd_squares.gd people(), side: of two who go together, on which side}, ...]
static func people() -> Array:
	var out: Array = []
	var E := PI * 0.5
	var at := func(j: int, u: float, v: float) -> Vector3: return _on(GARDENS[j], u, v)
	var two := func(line: String, looks: Array, sexes: String, from: float, to: float, stays: Array) -> void:
		for n in 2:
			out.append({"line": line, "look": looks[n], "sex": sexes[n], "from": from, "to": to, "stays": stays, "side": [-1.0, 1.0][n], "gait": "stroll"})
	# in twos, round and round
	var q0: Array = GARDENS[0]
	var q1: Array = GARDENS[1]
	two.call("town.stroll", ["caller", "towns"], "mf", 9.4, 18.6, [
		[at.call(0, _pu(q0), _pr(q0) + 1.2), PI, "stand|talk|folded", "at", 0.0, 9.0, "stroll"], [at.call(0, float(gaps(q0)[0]), _pv(q0)), PI, "clasp|talk|stand", "at", 0.0, 14.0, "stroll"],
		[at.call(0, -float(gaps(q0)[1]), -_pv(q0)), 0.0, "folded|talk|clasp", "at", 0.0, 16.0, "stroll"]])
	two.call("town.stroll", ["petitioner", "countrywoman"], "mf", 13.2, 18.9, [
		[Vector3(-5.85, g(-5.85, MID) + 0.06, MID), E, "stand|clasp|talk", "at", 0.0, 18.0, "stroll"], [Vector3(0.0, g(0.0, STILL[1] - 1.4) + 0.06, STILL[1] - 1.4), 0.0, "clasp|folded|stand", "at", 0.0, 22.0, "stroll"]])
	two.call("town.stroll", ["towns", "caller"], "fm", 10.2, 17.8, [
		[at.call(1, -_pu(q1), -_pr(q1) - 1.2), 0.0, "talk|clasp|stand", "at", 0.0, 12.0, "stroll"], [at.call(1, float(gaps(q1)[1]), _pv(q1)), PI, "talk|folded", "at", 0.0, 12.0, "stroll"]])
	# on the benches
	for e: Array in [[0, 0, 1.0, -1.0, -0.30, "caller", "m", 10.4, "read|read|sit|read"], [0, 1, -1.0, 1.0, 0.32, "countrywoman", "f", 9.1, "mend|sit|mend|doze"], [1, 1, -1.0, 1.0, -0.34, "towns", "f", 13.4, "sittalk|sit|folded"],
			[1, 1, -1.0, 1.0, 0.36, "petitioner", "m", 13.1, "sittalk|sitdrink|sit"], [1, 0, 1.0, -1.0, 0.0, "petitioner", "m", 8.8, "doze|doze|sit"], [5, 0, 1.0, -1.0, 0.2, "towns", "f", 14.0, "read|sit|read"], [4, 0, -1.0, 1.0, -0.2, "caller", "m", 10.9, "sit|folded|doze"]]:
		var b := on_bench(e[0], e[1], e[2], e[3], e[4])
		out.append({"line": "town.stroll", "look": e[5], "sex": e[6], "from": e[7], "to": 18.4, "stays": [[b[0], b[1], e[8], "seat", 0.45, 86.0, "stroll"]]})
	# round the lotus, on the stones round the trees
	for e: Array in [[1.0, 1.0, -2.2, "caller", "f", 9.9, "read|sit|read"], [-1.0, -1.0, 0.9, "towns", "m", 12.8, "sit|doze|folded"], [1.0, -1.0, -0.8, "petitioner", "m", 10.6, "sitdrink|sit|sittalk"]]:
		var a: float = e[2]
		var d := Vector3(sin(a), 0, cos(a))
		var p := Vector3(float(e[0]) * CHINAR.x, 0, MID + float(e[1]) * CHINAR.y)
		p.y = g(p.x, p.z) + 0.45
		out.append({"line": "town.stroll", "look": e[3], "sex": e[4], "from": e[5], "to": 18.8, "stays": [[p + d * 1.10, a, e[6], "seat", 0.45, 92.0, "stroll"]]})
	# whoever has the gardens in hand: what is done to one quarter is done to the other three
	for j in 2:
		var q: Array = GARDENS[j]
		var s := spans(q)
		var stays: Array = []
		for n in 4:
			var su: float = [1.0, -1.0, -1.0, 1.0][n]
			var sv: float = [1.0, 1.0, -1.0, -1.0][n]
			stays.append([at.call(j, su * (float(s[0]) + 4.0 + 1.3 * j), sv * (float(s[1]) - 0.32)), 0.0 if sv > 0.0 else PI, ["plant|plant|plant|stand", "plant|water|plant"][j], "at", 0.0, 27.0, "basket"])
		out.append({"line": "town.lawn", "look": "gardener", "sex": "mf"[j], "from": 6.7, "to": 17.6, "stays": stays, "gait": "basket"})
	# and in the houses of twelve doors
	for h: Array in houses():
		out.append_array(Baradari.people(h[1], h[2], h[0]))
	return out
