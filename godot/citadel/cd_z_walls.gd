extends RefCounted
## THE WALLS (2026-12-24; drawn again after the owner's word on tone, PLAN.md 2a). *With walls and towers were girdled round*. A kilometre and a third of brick on a foot of
## stone cut to fit, leaning in as it rises; from the lake one colour, at arm's length ten thousand headers of blue and white glaze laid into it, no two towers beside each
## other with the same figure. Under the merlons the Song's two lines about itself run the whole way, white on blue. The south wall is an aqueduct: over its walk stand
## arches, and on them the Alph comes in. Where the gardens need no more water, west of the temple's wheels, the arches stop, in steps: it was to go all the way round *(p)*.
## World axes: x east, z south, y up. The ground between the houses is drawn here too, for it is there in the open world as well.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Land := preload("res://citadel/cd_z_land.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Life := preload("res://citadel/cd_life.gd")
const Fore := preload("res://citadel/cd_fore.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const Old := preload("res://citadel/cd_old.gd")
const FIGURES := ["loz", "strap", "rug", "star", "reed"]      # what the towers wear, in this order all the way round
const WIDE := Facade.WIDE
const BRICK := {"lean": 0.055, "foot": [["poly", 2.7, 0.14]], "body": "bk.net", "bands": [[-0.36, -0.10, "bk.t", 0.02]], "frieze": {"key": "bk.l", "h": 1.30, "disc": 0.0, "line": "bk.w", "end": "bk.plain"}, "cap": "cal", "crest": ""}
const X := 208.0
const Z := 244.0
const T := 4.0                   # how thick at the walk
const WARM := Color(1.0, 0.78, 0.50)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the towers, sunwise from the north-west: [x, z, how big]. Between two of them runs a curtain, unless a gate is there
const NW := [[-208, 0, 1], [-171, 0, 0], [-134.5, 0, 0], [-98, 0, 0], [-61.5, 0, 0]]
const NE := [[61.5, 0, 0], [98, 0, 0], [134.5, 0, 0], [171, 0, 0], [208, 0, 1]]
const EAST := [[208, 0, 1], [208, 40.7, 0], [208, 81.3, 0], [208, 122, 0], [208, 162.7, 0], [208, 203.3, 0], [208, 244, 1]]
const SE := [[208, 244, 1], [185, 244, 0], [163, 244, 0], [134, 244, 0], [104, 244, 0], [56, 244, 0]]
const SW := [[-52, 244, 0], [-92, 244, 0], [-131, 244, 0], [-170, 244, 0], [-208, 244, 1]]
const WEST := [[-208, 244, 1], [-208, 206.5, 0], [-208, 187, 0], [-208, 149, 0], [-208, 111, 0], [-208, 74, 0], [-208, 37, 0], [-208, 0, 1]]


static func walk(z: float) -> float:      # the height of the wall-walk
	return lerpf(7.0, 8.5, clampf(z / Z, 0.0, 1.0))


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_ground(z)
	var nth := 0
	var seen := {}
	for run: Array in [NW, NE, EAST, SE, SW, WEST]:
		for j in run.size():
			var c := v2(run[j][0], run[j][1])
			if not seen.has(c):
				seen[c] = true
				_tower(z, k, c, bool(run[j][2]), FIGURES[nth % FIGURES.size()])
				nth += 1
			if j < run.size() - 1:
				var d := v2(run[j + 1][0], run[j + 1][1])
				if c == v2(185, 244) or c == v2(-208, 206.5):      # the Gate of Loads, the hay gate: the yard's and the guard's own
					continue
				_curtain(z, k, c, d)
	_curtain(z, k, v2(-61.5, 0), v2(-24.6, 0))
	_curtain(z, k, v2(24.6, 0), v2(61.5, 0))
	_curtain(z, k, v2(56, 244), v2(12.8, 244))
	_curtain(z, k, v2(-9.4, 244), v2(-52, 244))
	for s: float in [-1.0, 1.0]:      # and into the gate, over whose vault one comes to the other side
		k.put(Old.postern(k), Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 25.02, 6.99, 1.36)))
	_aqueduct(z, k)
	_company(z, k)
	Fore.draw(z)
	Life.storks(z, Vector3(2.0, 58.0, 232.0), Vector3(44.0, 6.0, 44.0))      # (over their nest on the tower)
	z.set_meta("start", [Vector3(0, -28.8, -36), 180.0])


# ------------------------------------------------------------------ the ground between the houses
static func _ground(z: Node3D) -> void:
	var at := func(x: float, zz: float) -> Vector3:
		if Ground.dug(x, zz):
			return Vector3(x, -1000.0, zz)
		var q := Ground.inner(x, zz)
		return Vector3(x, minf(q.x - 0.07 - 1.7 * smoothstep(1.6, 3.0, q.y), Ground.low(x, zz)), zz)
	var col := func(x: float, zz: float) -> Color:
		var edge := minf(X - 4.0 - absf(x), minf(zz - 4.0, Z - 4.0 - zz))
		return Color(0.55 * (1.0 - smoothstep(1.0, 4.5, edge)), 0.85 * smoothstep(62.0, 72.0, x), 0.0)
	Land.add(z, "Between", Ground.patch(-206, 2, 206, 242, 2.0, [], at, col), Land.stuff())
	Garden.floor_(z, -206, 2, 206, 242, 2.0, func(x: float, zz: float) -> float: return (at.call(x, zz) as Vector3).y, "Between")


# ------------------------------------------------------------------ a curtain
## from tower to tower; the outside is the side away from the citadel's middle
static func _curtain(z: Node3D, k: Cd, a: Vector2, b: Vector2) -> void:
	var L := a.distance_to(b)
	if L < 6.0:
		return
	var m := (a + b) * 0.5
	var n := (b - a).orthogonal().normalized()
	if n.dot(m - v2(0, 122)) < 0.0:
		n = -n
	var top := walk(m.y) + 1.0
	var low := 1e9
	for j in 9:
		var p := a.lerp(b, j / 8.0) + n * 1.0
		low = minf(low, Ground.town(p.x, p.y))
	var y0 := low - 1.4
	var lean: float = BRICK["lean"]
	var foot := n * lean * (top - y0)
	var w := Shell.wall(z, a + foot, b + foot, m + n * 40.0, y0, top, BRICK, [], {"ends": [false, false], "solid": false})
	k.push(w["fr"])
	var H: float = w["H"]
	k.frieze("ink.n", ["miles", "girdled"], 3.4, L - 6.8, H - 1.44, 1.10, 0.07, {"gold": "bk.w"})
	var span := L - 10.8      # (between the two towers' flanks)
	var bays := maxi(1, roundi(span / 6.6))
	for j in bays:
		k.put(_blind(k, j % 2 == 0), Transform3D(Basis.from_scale(Vector3(span / bays / 6.6, 1.0, 1.0)), Vector3(5.4 + (j + 0.5) * span / bays, H - 1.66, 0.0)))
	k.pop()
	var d := (b - a) / L
	# its head: a coping, stepped merlons, the walk, a low wall on the inner side
	var A := a
	var B := b
	var quad := func(key: String, o0: float, o1: float, y: float, up := true) -> void:
		k.quad(key, V(A + n * o0, y), V(B + n * o0, y), V(B + n * o1, y), V(A + n * o1, y), Vector3.UP if up else Vector3.DOWN)
	quad.call("bk.plain", 0.16, -0.62, top + 0.02)
	k.quad("bk.w", V(A + n * 0.16, top - 0.16), V(B + n * 0.16, top - 0.16), V(B + n * 0.16, top + 0.02), V(A + n * 0.16, top + 0.02), Vector3(n.x, 0, n.y))
	k.quad("bk.plain", V(A - n * 0.62, top - 1.0), V(B - n * 0.62, top - 1.0), V(B - n * 0.62, top + 0.02), V(A - n * 0.62, top + 0.02), Vector3(-n.x, 0, -n.y))
	k.crest("bk.plain", PackedVector2Array([A - n * 0.24, B - n * 0.24]), top + 0.02, 1.12, 1.0, {"kind": "step", "t": 0.42, "far": 500.0})
	quad.call("terrw", -0.62, -T, top - 1.0)
	# within: clay and straw, and arch after arch edged in gypsum
	var inn := a - n * T
	var g0 := Ground.inner(inn.x - n.x * 1.0, inn.y - n.y * 1.0).x
	var arches := maxi(1, roundi(L / 4.7))
	var fr := Cd.wall_frame(a - n * T, b - n * T, m - n * 40.0, 0.0)
	for j in arches:
		var s := (j + 0.5) * L / arches
		var p := fr * Vector3(s, 0, 0)
		var g := Ground.inner(p.x - n.x * 1.4, p.z - n.y * 1.4).x - 0.1
		k.put(_bay(k, j % 4 == 2), Transform3D(fr.basis * Basis.from_scale(Vector3(L / arches / 4.7, (top - 1.0 - g) / 8.0, 1.0)), Vector3(p.x, g, p.z)))
	g0 = minf(g0, low)
	k.push(Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(a.x, 0, a.y)))
	var side := 1.0 if Vector3(-d.y, 0, d.x).dot(Vector3(n.x, 0, n.y)) > 0.0 else -1.0
	k.sol_box(0.0, y0, minf(side * 0.5, -side * T), L, top - 1.0, maxf(side * 0.5, -side * T))
	k.sol_box(0.0, top - 1.0, minf(side * 0.16, -side * 0.62), L, top + 0.6, maxf(side * 0.16, -side * 0.62))
	k.sol_box(0.0, top - 1.0, minf(-side * T, -side * (T - 0.3)), L, top - 0.1, maxf(-side * T, -side * (T - 0.3)))
	k.pop()


static func V(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## a bay of the outer side, 6.6 m wide, hung from the frieze (y 0 is its foot): between two flat piers a blind arch two bricks deep, in it another figure than the wall's
## and one slot, for an eye rather than a gun
static func _blind(k: Cd, one: bool) -> String:
	var nm := "wallblind_%d" % int(one)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 700.0)
	var out := 0.15
	var y0 := -4.45
	var arch := Cd.moved(Cd.outline("persian", 3.7, 3.75, 10), v2(0.0, y0 + 0.0))
	var hole := PackedVector2Array(arch)
	p.skin("bk.net", -2.45, 2.45, y0, -0.16, [hole], out)
	p.rule("bk.plain", _to3(arch, 0.0), _to3(arch, out), -1.0, false, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, y0, out)))
	p.mould("bk.t", Cd.outline("persian", 3.7, 3.75, 10), Cd.prof_flat(0.0, 0.17, 0.035, 0.0), false)
	p.pop()
	p.plate("bk.rug" if one else "bk.star", arch, 0.012)
	for s: float in [-1.0, 1.0]:      # the frame's own sides, and the pier between this one and the next
		p.quad("bk.plain", Vector3(s * 2.45, y0, 0.0), Vector3(s * 2.45, y0, out), Vector3(s * 2.45, -0.16, out), Vector3(s * 2.45, -0.16, 0.0), Vector3(s, 0, 0))
		p.bx("bk.plain", minf(s * 2.92, s * 3.32), y0 - 0.0, 0.0, maxf(s * 2.92, s * 3.32), 0.0, 0.17, 0.0, "nb")
		p.bx("bk.t", minf(s * 3.06, s * 3.18), y0 + 0.5, 0.0, maxf(s * 3.06, s * 3.18), -0.5, 0.182, 0.0, "nb")
	p.quad("bk.plain", Vector3(-2.45, -0.16, 0.0), Vector3(2.45, -0.16, 0.0), Vector3(2.45, -0.16, out), Vector3(-2.45, -0.16, out), Vector3.UP)
	p.quad("bk.plain", Vector3(-2.45, y0, 0.0), Vector3(2.45, y0, 0.0), Vector3(2.45, y0, out), Vector3(-2.45, y0, out), Vector3.DOWN)
	# the slot, in a frame of white stone
	p.plate("cal", Cd.moved(Cd.outline("persian", 0.92, 1.75, 6), v2(0, y0 + 1.05)), 0.05)
	p.rule("cal", _to3(Cd.moved(Cd.outline("persian", 0.92, 1.75, 6), v2(0, y0 + 1.05)), 0.0), _to3(Cd.moved(Cd.outline("persian", 0.92, 1.75, 6), v2(0, y0 + 1.05)), 0.05), 1.0, false, true)
	p.plate("cu.bk", Cd.moved(Cd.outline("persian", 0.26, 1.35, 5), v2(0, y0 + 1.22)), 0.056)
	return nm


static func _to3(l: PackedVector2Array, zz: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q in l:
		out.append(Vector3(q.x, q.y, zz))
	return out


## a bay of the inner side, 4.7 m wide and 8 high: a deep blind arch with a bench in it, its edges run in gypsum by a thumb. In every fourth the back is all relief tile
static func _bay(k: Cd, tiled: bool) -> String:
	var nm := "wallbay_%d" % int(tiled)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 420.0)
	var w := 4.7
	var clay := "adobe"
	var op := {"s": 0.0, "w": 3.3, "h": 5.4, "head": "persian", "n": 10, "orders": [[0.09, -0.03, "cal"], [0.30, 0.10, clay], [0.05, 0.04, "cal"]], "rev": clay, "deep": 0.85, "fill": "kash" if tiled else clay, "fill_d": 0.85, "shut": true, "pic": false}
	p.opening(op)
	var hole := Cd.hole(op)
	p.skin(clay, -w * 0.5, w * 0.5, 0.0, 6.6, [hole])
	p.skin("poly", -w * 0.5, w * 0.5, 0.0, 0.62, [hole], 0.10)
	for s: float in [-1.0, 1.0]:
		p.bx("poly", minf(s * w * 0.5, s * (w * 0.5 - 0.5)), 0.60, 0.0, maxf(s * w * 0.5, s * (w * 0.5 - 0.5)), 0.68, 0.12, 0.0, "nb")
	if not tiled:      # its own small niche, and tile only where backs lean
		p.skin("kash", -1.60, 1.60, 0.44, 1.52, [], -0.835)
		p.bx("cal", -1.60, 1.50, -0.85, 1.60, 1.57, -0.79, 0.01, "ewn")
		p.mould("cal", Cd.moved(Cd.outline("persian", 1.15, 1.9, 7), v2(0, 2.1)), Cd.prof_flat(0.0, 0.07, 0.035, 0.0), false)
	p.skin("bk.step", -w * 0.5, w * 0.5, 6.62, 7.42, [], 0.03)
	for y: float in [6.52, 7.42]:
		p.bx("cal", -w * 0.5, y, -0.01, w * 0.5, y + 0.10, 0.10, 0.01, "new")
	p.skin(clay, -w * 0.5, w * 0.5, 7.52, 8.0, [])
	p.quad(clay, Vector3(-w * 0.5, 8.0, 0), Vector3(w * 0.5, 8.0, 0), Vector3(w * 0.5, 8.8, 0), Vector3(-w * 0.5, 8.8, 0), Vector3(0, 0, 1))
	p.quad(clay, Vector3(-w * 0.5, 8.0, -0.3), Vector3(w * 0.5, 8.0, -0.3), Vector3(w * 0.5, 8.8, -0.3), Vector3(-w * 0.5, 8.8, -0.3), Vector3(0, 0, -1))
	p.bx("terrw", -w * 0.5, 8.78, -0.36, w * 0.5, 8.86, 0.08, 0.01, "ew")
	p.bx("cu.cm", -1.5, 0.0, -0.84, 1.5, 0.44, -0.36, 0.03, "ewb")
	return nm


# ------------------------------------------------------------------ a tower
static func _tower(z: Node3D, k: Cd, c: Vector2, big: bool, fig: String) -> void:
	var y := walk(c.y)
	var g := 1e9
	for j in 8:
		var a := TAU * j / 8.0
		g = minf(g, Ground.town(c.x + cos(a) * 6.0, c.y + sin(a) * 6.0) if (absf(c.x + cos(a) * 6.0) > X or c.y + sin(a) * 6.0 < 0.0 or c.y + sin(a) * 6.0 > Z) else 9.0)
	var s := 1.42 if big else 1.0
	k.put(_tower_part(k, fig, big), Transform3D(Basis(Vector3.UP, PI / 8.0) * Basis.from_scale(Vector3(s, 1.22 if big else 1.0, s)), V(c, y)))
	k.sol_cyl(V(c, g - 1.0), 5.4 * s, y + 3.6 - g + 1.0)
	var out := (c - v2(0, 122)).normalized()
	z.omni(V(c + out * 7.4 * s, y + 0.4), WARM, 1.4, 11.0, {"role": "eve", "by": 0.0, "nogi": true})
	# the watch goes up within it: by a low door at its foot, on the side of the house, and out upon the walk by another on either hand
	var inn := inward(c)
	var e := Ground.inner(c.x + inn.x * 6.4 * s, c.y + inn.y * 6.4 * s).x
	k.put(Old.postern(k), Transform3D(Basis.looking_at(Vector3(-inn.x, 0, -inn.y), Vector3.UP), Vector3(c.x + inn.x * (5.17 + 0.055 * (y - e)) * s, e - 0.02, c.y + inn.y * (5.17 + 0.055 * (y - e)) * s)))
	if not big:
		k.put(Old.hatch(k), Transform3D(Basis.looking_at(Vector3(inn.x, 0, inn.y), Vector3.UP), V(c + inn * 2.4, y + 3.38)))
		for q: float in [-1.0, 1.0]:
			var d := inn.rotated(q * (PI * 0.5 - 0.46))
			k.put(Old.postern(k), Transform3D(Basis.looking_at(Vector3(-d.x, 0, -d.y), Vector3.UP), V(c + d * 5.02, y - 0.01)))


## the way into the grounds from a tower: straight in from its wall, from both walls at a corner
static func inward(c: Vector2) -> Vector2:
	var d := v2(1.0 if c.x <= -X else -1.0 if c.x >= X else 0.0, 1.0 if c.y <= 0.0 else -1.0 if c.y >= Z else 0.0)
	return d.normalized()


## its foot is the wall-walk's height: it goes down 26 m, for some stand on the cliff's edge. On an ordinary one the watch has a roof on eight cedar posts; the four at the
## corners, which one steers by, carry a drum and a ribbed dome
static func _tower_part(k: Cd, fig: String, big: bool) -> String:
	var nm := "walltower_%s_%d" % [fig, int(big)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 2600.0)
	var R := func(y: float) -> float: return 5.05 - 0.055 * y
	var seg := 48
	var course := func(key: String, y0: float, y1: float, more: float) -> void:
		var r0: float = R.call(y0) + more
		var r1: float = R.call(y1) + more
		if more > 0.0:
			p.lathe(key, PackedVector2Array([v2(r0 - more, y0), v2(r0, y0), v2(r0, y0), v2(r1, y1), v2(r1, y1), v2(r1 - more, y1)]), seg)
		elif key.begins_with("bk."):
			p.lathe_fit(key, PackedVector2Array([v2(r0, y0), v2(r1, y1)]), seg, WIDE.get(key.get_slice(".", 1), 1.5341))
		else:
			p.lathe(key, PackedVector2Array([v2(r0, y0), v2(r1, y1)]), seg)
	course.call("poly", -26.0, -5.2, 0.12)
	course.call("bk.w", -5.22, -5.02, 0.05)
	course.call("bk." + fig, -5.1, -1.70, 0.0)
	course.call("bk.w", -1.72, -1.52, 0.05)
	course.call("bk.chain", -1.54, -0.74, 0.0)
	course.call("bk.w", -0.76, -0.56, 0.05)
	course.call("bk.plain", -0.60, 1.9, 0.0)
	# the line of the Song, white on blue, as the curtains have it
	var r0: float = R.call(0.75) + 0.06
	p.lathe("bk.l", PackedVector2Array([v2(r0 - 0.06, -0.12), v2(r0 + 0.045, -0.12), v2(r0 + 0.045, -0.12), v2(r0 - 0.028, 1.20), v2(r0 - 0.028, 1.20), v2(r0 - 0.10, 1.20)]), seg)
	var gap := TAU * r0 - Cd.song_long("girdled", 0.98) * 3.0
	p.song_along("ink.n", ["girdled", "girdled", "girdled"], 0.98, func(s: float) -> Array:
		var a := -s / r0
		return [Vector3(cos(a) * (r0 + 0.052), 0.04, sin(a) * (r0 + 0.052)), Vector3(-cos(a) * 0.055, 1.0, -sin(a) * 0.055)], func(s: float) -> Vector3: return Vector3(cos(-s / r0), 0, sin(-s / r0)), 0.0, gap / 3.0, 0.35)
	for y: float in [-0.14, 1.18]:
		course.call("bk.w", y, y + 0.09, 0.10)
	for j in 8:      # slots
		var a := TAU * (j + 0.5) / 8.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, -0.055), Vector3(cos(a) * (R.call(-3.6) + 0.0), -3.6, sin(a) * (R.call(-3.6) + 0.0))))
		p.plate("cal", Cd.outline("persian", 0.84, 1.6, 6), 0.045)
		p.rule("cal", _to3(Cd.outline("persian", 0.84, 1.6, 6), -0.05), _to3(Cd.outline("persian", 0.84, 1.6, 6), 0.045), 1.0, false, true)
		p.plate("cu.bk", Cd.moved(Cd.outline("persian", 0.24, 1.2, 5), v2(0, 0.18)), 0.052)
		p.pop()
	# the head stands out on cells of lime
	p.honey(["pt.cm", "kash", "pt.cm"], "cal", Cd.ring(24, 4.96), 1.9, 3, 0.65, 0.46, 0.30, {"closed": true, "outs": PackedFloat32Array([-0.29, -0.32, -0.36])})
	p.lathe_fit("bk.net", PackedVector2Array([v2(5.92, 3.26), v2(5.98, 3.3), v2(5.98, 4.2)]), seg, WIDE["net"])
	p.lathe("bk.w", PackedVector2Array([v2(5.98, 4.18), v2(6.06, 4.22), v2(6.06, 4.40), v2(5.5, 4.42)]), seg)
	p.lathe("bk.plain", PackedVector2Array([v2(5.5, 3.3), v2(5.5, 4.42)]), seg, 0.0, TAU, true)
	p.lathe("terrw", PackedVector2Array([v2(5.6, 3.36), v2(0.0, 3.38)]), seg)
	p.crest("bk.plain", Cd.ring(24, 5.8, Vector2.ZERO), 4.40, 1.3, 0.95, {"kind": "step", "t": 0.36, "closed": true, "far": 0.0})
	if big:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 3.3, 0)))
		Facade.drum(p, 3.5, {"fig": "strap" if fig != "strap" else "star", "all": false})
		p.pop()
		p.settle()
		return nm
	# the watch's roof
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		var c := Vector3(cos(a) * 3.05, 3.36, sin(a) * 3.05)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), c))
		p.bx("cu.cm", -0.19, 0.0, -0.19, 0.19, 0.26, 0.19, 0.02, "b")
		p.bx("oak.d", -0.10, 0.24, -0.10, 0.10, 2.62, 0.10, 0.02, "tb")
		for q: Array in [[0.24, 2.36, 2.48], [0.42, 2.48, 2.62]]:
			p.bx("oak.d", -float(q[0]), q[1], -0.09, q[0], q[2], 0.09, 0.02, "")
		p.pop()
	p.lathe("oak.d", PackedVector2Array([v2(2.90, 6.18), v2(2.90, 5.98), v2(2.90, 5.98), v2(3.20, 5.98), v2(3.20, 5.98), v2(3.20, 6.18)]), 8, TAU / 16.0, TAU + TAU / 16.0)
	p.lathe("plank", PackedVector2Array([v2(0.0, 7.55), v2(2.0, 6.62), v2(4.15, 6.02)]), 24)
	var roof := PackedVector2Array([v2(4.15, 6.02), v2(4.22, 6.08), v2(4.18, 6.16)])
	for i in 9:
		var t := i / 8.0
		roof.append(v2(lerpf(4.10, 0.16, t), 6.20 + 2.05 * pow(t, 1.35)))
	p.lathe("rf.tq", roof, 32)
	p.lathe("copr", PackedVector2Array([v2(0.24, 8.10), v2(0.30, 8.22), v2(0.12, 8.34), v2(0.20, 8.62), v2(0.05, 8.92), v2(0.03, 9.9), v2(0.0, 10.0)]), 12)
	p.settle()
	return nm


# ------------------------------------------------------------------ the arches
const BAY := 8.2
const HW := 1.25                 # half the arches' depth
const MID := 241.6               # where the channel runs
static func water(x: float) -> float:      # the channel's water
	return lerpf(19.5, 20.4, clampf(x / X, 0.0, 1.0)) if x > 0.0 else lerpf(19.5, 19.2, clampf(-x / 112.0, 0.0, 1.0))


static func _aqueduct(z: Node3D, k: Cd) -> void:
	var arch := _arch(k)
	var pier := func(x: float, y: float, foot: float, turn: float, zz: float) -> void:
		k.put(_pier(k), Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1, y - 0.55 - foot, 1)), Vector3(x, foot, zz)))
	var W := walk(Z)
	for run: Array in [[205.0, 13.0], [-9.6, -116.0]]:      # inbound from the corner to the tower; on from there to the leat
		var n := roundi(absf(float(run[1]) - float(run[0])) / BAY)
		var b := absf(float(run[1]) - float(run[0])) / n
		var sg := signf(float(run[1]) - float(run[0]))
		for j in n:
			var x := float(run[0]) + sg * b * (j + 0.5)
			k.put(arch, Transform3D(Basis.from_scale(Vector3(b / BAY, 1, 1)), Vector3(x, water(x), MID)))
			if j > 0:
				var xp := float(run[0]) + sg * b * j
				pier.call(xp, water(xp) - 6.9, W, 0.0, MID)
				_star(k, Vector3(xp, water(xp) - 3.1, MID))
		for x: float in [float(run[0]) + sg * 0.55, float(run[1]) - sg * 0.55]:
			pier.call(x, water(x) - 6.9, W, 0.0, MID)
		var line := PackedVector2Array([v2(run[0], MID), v2((float(run[0]) + float(run[1])) * 0.5, MID), v2(run[1], MID)])
		Flow.ribbon(k, "wa.brook", line, 0.92, [water(line[0].x), water(line[1].x), water(line[2].x)])
		for j in n + 1:      # (solid where it is masonry: under the arches the watch walks through)
			var xs := float(run[0]) + sg * b * j
			k.sol_box(xs - 1.05, W, MID - HW, xs + 1.05, 17.0, MID + HW)
		k.sol_box(minf(run[0], run[1]), minf(water(float(run[0])), water(float(run[1]))) - 3.1, MID - HW, maxf(run[0], run[1]), 21.0, MID + HW)
	# where nobody needed any more of it, it stops, in steps
	for j in 3:
		var x := -116.0 - 3.4 * (j + 0.5)
		var h := 15.4 - 2.3 * j
		k.bx("bk.plain", x - 1.7, W, MID - HW, x + 1.7, h, MID + HW, 0.0, "tb")
		k.bx("bk.w", x - 1.78, h, MID - HW - 0.08, x + 1.78, h + 0.24, MID + HW + 0.08, 0.03, "b")
		k.crest("bk.plain", PackedVector2Array([v2(x - 1.6, MID), v2(x + 1.6, MID)]), h + 0.24, 1.05, 0.95, {"kind": "step", "t": 0.42, "far": 500.0})
	_leaks(z, k)
	# the arches that bring it: from the settling pool over the fields to the corner
	var a := v2(262, 398)
	var c := v2(209.5, 246.0)
	var L := a.distance_to(c)
	var n := roundi(L / BAY)
	var turn := -atan2(c.y - a.y, c.x - a.x)
	for j in n:
		var t := (j + 0.5) / n
		var p := a.lerp(c, t)
		var y := lerpf(21.3, 20.45, t)
		k.put(arch, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(L / n / BAY, 1, 1)), V(p, y)))
		var q := a.lerp(c, float(j) / n)
		var gr := Ground.town(q.x, q.y)
		if y - 7.4 > gr:
			k.put(_pier(k), Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1, y - 6.9 - gr + 1.0, 1)), V(q, gr - 1.0)))
			k.push(Transform3D(Basis(Vector3.UP, turn), V(q, 0)))
			k.sol_box(-1.1, gr - 1.0, -HW, 1.1, y - 6.0, HW)
			k.pop()
	Flow.ribbon(k, "wa.brook", PackedVector2Array([a, a.lerp(c, 0.5), c]), 0.92, [21.3, 20.87, 20.45])
	# the settling pool, eight-sided, and the cut that feeds it from the river
	var pool := Cd.ring(8, 6.4, a, PI / 8)
	k.prism("poly", Cd.ring(8, 7.4, a, PI / 8), 12.0, 21.9, {"top": false, "bot": false})
	k.band("cal", Cd.ring(8, 7.5, a, PI / 8), pool, 21.9)
	k.prism("tl.tq", pool, 20.0, 21.9, {"top": false, "bot": false, "in": true})
	k.flat("wa.pool", pool, 21.3)
	k.sol_cyl(V(a, 12.0), 7.3, 9.9)
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(305, 408), v2(284, 404), v2(268.6, 399.4)]), 1.3, [21.7, 21.5, 21.32])
	for s: float in [-1.0, 1.0]:
		for e: Array in [[v2(305, 408), v2(284, 404)], [v2(284, 404), v2(268.6, 399.4)]]:
			var u: Vector2 = e[0]
			var w: Vector2 = e[1]
			var o := (w - u).orthogonal().normalized() * s
			k.quad("poly", V(u + o * 0.65, 22.0), V(w + o * 0.65, 21.9), V(w + o * 1.3, 21.9), V(u + o * 1.3, 22.0), Vector3.UP)
			k.quad("poly", V(u + o * 0.65, 20.8), V(w + o * 0.65, 20.8), V(w + o * 0.65, 21.9), V(u + o * 0.65, 22.0), Vector3(-o.x, 0, -o.y))
			k.quad("poly", V(u + o * 1.3, 18.0), V(w + o * 1.3, 18.0), V(w + o * 1.3, 21.9), V(u + o * 1.3, 22.0), Vector3(o.x, 0, o.y))


## a bay of the channel on its arch: from pier to pier along x, 0 its water
static func _arch(k: Cd) -> String:
	var nm := "aqueduct"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 1600.0)
	var h := BAY * 0.5
	var hole := Cd.moved(Cd.outline("persian", 6.1, 4.4, 14), v2(0, -7.5))
	for s: float in [1.0, -1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * HW)))
		p.skin("bk.net", -h, h, -7.5, -0.9, [hole])
		p.voussoirs(["cal", "bk.plain"], hole, 0.52, -6.3, 0.05, 0.42)
		p.skin("bk.w", -h, h, -0.9, -0.62, [], 0.06)
		p.skin("bk.chain", -h, h, -0.62, 0.42, [], 0.0)
		p.bx("cal", -h, 0.42, -0.79, h, 0.62, 0.12, 0.02, "ew")
		p.quad("cal", Vector3(-h, -0.5, -0.79), Vector3(h, -0.5, -0.79), Vector3(h, 0.44, -0.79), Vector3(-h, 0.44, -0.79), Vector3(0, 0, -1))
		for j in 9:      # beam ends under the coping
			p.bx("cu.bk", -h + (j + 0.5) * BAY / 9.0 - 0.09, -0.86, 0.05, -h + (j + 0.5) * BAY / 9.0 + 0.09, -0.68, 0.24, 0.0, "nb")
		p.pop()
	p.throat("bk.plain", hole, -HW, HW)
	return nm


## a pier, a metre high: it is drawn out to what is wanted
static func _pier(k: Cd) -> String:
	var nm := "aqueduct_pier"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 1600.0)
	p.bx("bk.plain", -1.045, 0.0, -HW + 0.005, 1.045, 1.0, HW - 0.005, 0.0, "tb")
	return nm


static func _star(k: Cd, at: Vector3) -> void:
	var nm := "aqueduct_star"
	if not k.has_part(nm):
		var p := k.piece(nm, 700.0)
		for s: float in [1.0, -1.0]:
			p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * (HW + 0.02))))
			p.lathe_z("bk.w", Vector3(0, 0, 0.0), 0.86, 0.03, 24)
			var l := PackedVector2Array()
			for j in 16:
				l.append(Vector2.from_angle(TAU * j / 16.0) * (0.76 if j % 2 == 0 else 0.56))
			p.plate("bk.t", l, 0.045)
			p.pop()
	k.put(nm, Transform3D(Basis.IDENTITY, at))


## it leaks at three places, and always has: what grows under them is the Keeper's, and she will not have it mended
static func _leaks(z: Node3D, k: Cd) -> void:
	var f := Flow.new()
	var W := walk(Z)
	for x: float in [126.0, 39.5, -73.0]:
		var y := water(x) - 0.62
		for s: float in [-1.0, 1.0]:
			for j in 4:
				var p := Vector3(x + (j - 1.5) * 0.5 + sin(j * 3.1 + x) * 0.2, y, MID + s * (HW + 0.16))
				f.arc(p, Vector3(0, 0, s * (0.25 + 0.1 * j)), W + 0.05, 0.010, 0.05, 4, 10)
			z.grow().bed(["fern", "snail", "curtain2"], Cd.rect2(x - 1.9, minf(MID + s * (HW + 0.2), MID + s * (HW + 0.95)), x + 1.9, maxf(MID + s * (HW + 0.2), MID + s * (HW + 0.95))), W, 0.32)
	f.build(z, "Leaks", {"rate": 1.3, "opacity": 0.6, "far": 160.0})


# ------------------------------------------------------------------ the gate company's roof
## behind the north wall either side of the gate their rooms lie under a flat roof, on which in summer they live
static func _company(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * 25.8, s * 69.4)
		var x1 := maxf(s * 25.8, s * 69.4)
		var r := Cd.rect2(x0, T, x1, 14.5)
		Shell.block(z, r, -1.6, 5.9, Shell.PLAIN, {}, {"skip": [0, 2, 3 if s > 0.0 else 1], "gold": "", "behind": false})
		var rng := RandomNumberGenerator.new()
		rng.seed = 11 + int(s)
		for j in 4:      # awnings on poles, no two alike, a rug under each
			var c := v2(s * (32.0 + j * 9.6), 8.6 + rng.randf_range(-0.6, 0.6))
			var hue: String = ["cm", "oc", "wh", "ma"][(j + int(s) + 1) % 4]      # undyed, most of them
			var hw := 2.0
			var hd := 1.6
			var y := 5.3
			for e: Vector2 in [v2(-1, -1), v2(1, -1), v2(1, 1), v2(-1, 1)]:
				k.tube("maho", PackedVector3Array([Vector3(c.x + e.x * hw, y, c.y + e.y * hd), Vector3(c.x + e.x * hw, y + 2.3 + 0.4 * e.y * -1.0, c.y + e.y * hd)]), 0.05, 6)
			var pc := k.piece("awning_%d_%d" % [j, int(s)], 260.0)
			Parts.cloth(pc, "mu." + hue, 4.5, 3.7, 10, 8, func(u: float, v: float) -> Vector3:
				return Vector3((u - 0.5) * 4.5, 2.72 - v * 0.85 - 0.42 * sin(PI * u) * sin(PI * v) + 0.1 * sin(u * 9.0 + v * 4.0), (v - 0.5) * 3.7), true, true)
			k.put("awning_%d_%d" % [j, int(s)], Transform3D(Basis.IDENTITY, Vector3(c.x, y, c.y)))
			k.put(Parts.rug(k, ["rg.andes", "rg.eye", "rg.temple", "rg.andes"][j], 2.4, 1.6, "rp.nv"), Transform3D(Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)), Vector3(c.x, y + 0.01, c.y)))
			for i in 3:
				k.put(Parts.cushion(k, "vt." + str(["ma", "nv", "oc"][(j + i) % 3]), 0.6, 0.5, 0.18, "sk.go"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(c.x + rng.randf_range(-1.2, 1.2), y + 0.02, c.y + rng.randf_range(-0.8, 0.8))))
			if j < 3:      # and between them the washing
				var a := Vector3(c.x + s * 3.2, y + 2.0, c.y - 1.8)
				var b := Vector3(c.x + s * 6.6, y + 2.0, c.y + 1.6)
				k.tube("maho", PackedVector3Array([a - Vector3(0, 2.0, 0), a]), 0.035, 6)
				k.tube("maho", PackedVector3Array([b - Vector3(0, 2.0, 0), b]), 0.035, 6)
				k.tube("musl", PackedVector3Array([a, a.lerp(b, 0.5) - Vector3(0, 0.16, 0), b]), 0.012, 4)
				var q := k.piece("washing_%d_%d" % [j, int(s)], 160.0)
				for i in 5:
					var wd := 0.5 + 0.12 * (i % 3)
					var x := -1.9 + i * 0.95
					Parts.cloth(q, "mu." + str(["wh", "cm", "wh", "nv", "wh"][(i + j) % 5]), wd, 0.95, 4, 4, func(u: float, v: float) -> Vector3:
						return Vector3(x + (u - 0.5) * wd, -0.04 - v * 0.95 - 0.10 * sin(PI * (x + 2.3) / 4.6), 0.05 * sin(u * 5.0 + i) * v), true, true)
				k.put("washing_%d_%d" % [j, int(s)], Transform3D(Basis(Vector3.UP, -atan2(b.z - a.z, b.x - a.x)), a.lerp(b, 0.5)))
