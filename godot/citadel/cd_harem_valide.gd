extends RefCounted
## THE VALIDE'S SALON (2026-12-24; toned 2026-12-25). A harem is commonly thought of as a place one would like to look into. This one looks out *(p)*.
## A peacock's tail as wide as the wall and on over the whole ceiling; but there is no peacock. Its eyes are funnels with glass at the bottom, a hundred and more, and every
## one is aimed at the same place, a ring let into the floor, where whoever comes in has to stand: all the light there is in the room falls on them, from everywhere, so that
## they have no shadow, and from where the Valide sits the tail spreads out behind *them*. She herself sits in the dark, in a plain brown tent; and on the round table before
## her lies the citadel, alive, thrown there by a mirror and a lens in the turret on the roof (cd_obscura.gd). *In a vision once I saw.*
## Her night room is in cd_harem_night.gd.
const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Obscura := preload("res://citadel/cd_obscura.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
# the tail: shaders/cd_tail.gdshader has the same numbers
const FROM := Vector3(-1.0, 2.4, 13.6)
const TOP := 10.0
const R0 := 4.7
const DR := 1.95
const ARC := 1.85
const WIDE := 1.66
const HEN := Vector3(-1.0, 0.0, 26.0)                # the tent's middle
const SEE := Vector3(-1.0, 14.35, 26.0)              # the lens in the turret on the roof (cd_shell_harem.gd sets it there)
const RING := Vector2(-1.0, 17.7)                    # where one stands to be looked at


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_salon(z)
	_tent(z)


## where the tail's eyes are: [on the ceiling?, the place on that surface (x and height, or x and z), its turn]
static func eyes() -> Array:
	var out: Array = []
	for j in 11:
		var re := R0 + DR * j
		var da := ARC / re
		for i in range(-40, 41):
			var a := (i + (0.5 if j % 2 == 1 else 0.0)) * da
			if absf(a) > WIDE:
				continue
			var p := v2(FROM.x, FROM.y) + v2(sin(a), cos(a)) * re
			if absf(p.x + 1.0) > 9.32:
				continue
			if p.y < TOP - 0.64 and p.y > 1.7:
				out.append([false, p, a])
			elif p.y > TOP + 0.64 and FROM.z + p.y - TOP < 30.3:
				out.append([true, v2(p.x, FROM.z + p.y - TOP), a])
	return out


## a wall of a room, drawn by hand: its doors cut, `paint(holes, L)` draws what is on it in its own frame (x from its left end as one faces it)
static func _by_hand(z: Node3D, r: Dictionary, j: int, st: Dictionary, h: float, paint: Callable) -> Array:
	var k: Cd = z.k
	var a: Vector2 = r["poly"][j]
	var b: Vector2 = r["poly"][(j + 1) % 4]
	var L := a.distance_to(b)
	var fr := Cd.wall_frame(a, b, r["c"], r["y"])
	var ops: Array = Rooms.doors(r, a, b, st)
	var holes: Array = []
	for op: Dictionary in ops:
		holes.append(Cd.hole(op))
	k.push(fr)
	paint.call(holes, L)
	for op: Dictionary in ops:
		k.opening(op)
	k.walls_solid(L, 0.0, h, ops, 0.5)
	k.pop()
	Rooms._shade(z, L, h, fr, ops)
	return ops


# ------------------------------------------------------------------ the salon
static func _salon(z: Node3D) -> void:
	var k: Cd = z.k
	var st := {
		"bands": [[0.0, 0.34, "cu.bk"], [0.34, 0.40, "gilt", 0.02], [0.40, 1.02, "ta.#06303a"], [1.02, 1.05, "gilt", 0.012], [1.05, 99.0, "ta.#0c4650"]],
		"door": {"h": {"head": "persian", "orders": [[0.06, -0.05, "bron"], [0.11, 0.03, "gz.#0d3f49"], [0.03, 0.05, "bron"]], "rev": "ta.#06303a"}},
		"at": {"harem.court": {"head": "persian", "orders": [[0.09, -0.10, "bron"], [0.26, 0.0, "gz.#0d3f49"], [0.04, 0.06, "bron"]], "rev": "ta.#06303a"}}}
	var r := Rooms.dress(z, "harem.valide", st, {"only": [1, 2, 3]})
	var P: PackedVector2Array = r["poly"]
	k.sol_floor(P, 0.0)
	# the north wall and the ceiling are one feathered thing
	var up := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0)), Vector3(0, TOP, 0))
	var wall_holes: Array = []
	var top_holes: Array = []
	var stars: Array = []
	var nm := _eye(k)
	var nf := Cd.wall_frame(P[0], P[1], r["c"], 0.0)
	for q: Array in eyes():
		var p: Vector2 = q[1]
		var fr: Transform3D
		if q[0]:
			top_holes.append(Cd.moved(Cd.ring(24, 0.50), p))
			fr = up * Transform3D(Basis(Vector3.BACK, -float(q[2])), Vector3(p.x, p.y, 0.0))
		else:
			wall_holes.append(Cd.moved(Cd.ring(24, 0.50), v2(p.x + 11.0, p.y)))
			fr = nf * Transform3D(Basis(Vector3.BACK, -float(q[2])), Vector3(p.x + 11.0, p.y, 0.0))
		var to := fr.affine_inverse() * Vector3(RING.x, 0.02, RING.y)      # (each is bored through the wall toward the ring: from there one sees the glass in all of them, from anywhere else in hardly any)
		var way := (v2(to.x, to.y) / maxf(to.z, 0.1)).limit_length(0.95)
		fr = fr * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(way.x, way.y, 1.0)), Vector3.ZERO)
		k.put(nm, fr)
		stars.append([fr * Vector3(0, 0, -0.30), fr.basis.z, 0.30, Color(1.0, 0.88, 0.64)])
	_by_hand(z, r, 0, st, TOP, func(holes: Array, L: float) -> void:
		k.skin("cu.bk", 0.0, L, 0.0, 0.34, holes)
		k.skin("gilt", 0.0, L, 0.34, 0.40, holes, 0.02)
		k.skin("ta.#06303a", 0.0, L, 0.40, 1.02, holes)
		k.skin("gilt", 0.0, L, 1.02, 1.05, holes, 0.012)
		k.skin("tail", 0.0, L, 1.05, TOP, holes + wall_holes))
	k.push(up)
	k.skin("tail", -11.0, 9.0, 13.6, 31.0, top_holes)
	k.pop()
	Rooms.shade_top(z, P, TOP + 0.9)
	k.sweep("gilt", PackedVector2Array([v2(9.0, 13.6), v2(9.0, 31.0), v2(-11.0, 31.0), v2(-11.0, 13.6)]), PackedVector2Array([v2(0.0, -0.34), v2(0.04, -0.33), v2(0.06, -0.22), v2(0.14, -0.10), v2(0.16, 0.0), v2(0.0, 0.0)]), TOP, {"flip": true})
	# every eye is a funnel, and all of them are aimed at one place: what little of the sky comes down each arrives in the ring. Whoever stands there has no shadow
	z.stars("Tail", stars, {"mid": v2(-1.0, 22.3), "half": v2(9.97, 8.67), "ap": 10.0, "n": 4, "floor": 0.012, "top": TOP}, {"air": 0.0070, "goal": Vector4(RING.x, 0.02, RING.y, 0.36), "col": Color(0.80, 0.93, 1.0)})
	for p: Vector3 in [Vector3(-7.0, 7.4, 14.6), Vector3(5.0, 7.4, 14.6), Vector3(-1.0, 9.4, 20.6)]:
		z.spot(p, Vector3(RING.x, 0.0, RING.y), Color(0.90, 0.97, 1.0), 1.25, 15.0, 5.4, {"role": "day", "att": 0.0, "edge": 0.8, "gi": 1.4, "fog": 0.0, "spec": 0.15})
	z.omni(Vector3(RING.x, 0.85, RING.y), Color(0.92, 0.93, 0.88), 0.42, 9.0, {"role": "day", "att": 1.0, "gi": 0.6, "fog": 0.0, "spec": 0.0})
	z.area(Vector3(-1.0, 6.0, 14.2), Vector3.BACK, 15.0, 6.5, Color(0.80, 0.96, 0.98), 0.085, 19.0, {"role": "day", "gi": 1.4, "fog": 0.4, "spec": 0.1})
	z.area(Vector3(-1.0, 9.5, 21.6), Vector3.DOWN, 15.0, 12.0, Color(0.80, 0.96, 0.98), 0.050, 15.0, {"role": "day", "gi": 1.4, "fog": 0.4, "spec": 0.1})
	z.area(Vector3(-1.0, 9.5, 21.6), Vector3.DOWN, 15.0, 12.0, Color(1.0, 0.80, 0.52), 0.085, 15.0, {"role": "eve", "by": 0.05, "gi": 1.2, "fog": 0.3})
	# the floor: pale, or one would not see them; and the quills of the tail, let into it in brass, for the feathers have to be held by something
	k.flat("trav.f", P, 0.0, true)
	k.band("cu.bk", P, Cd.inset(P, 0.46), 0.004, true)
	k.band("bron", Cd.inset(P, 0.46), Cd.inset(P, 0.50), 0.005, true)
	for i in 19:
		var a := (i - 9) * 0.155
		var d := v2(sin(a), cos(a))
		var far := 30.0
		if absf(d.x) > 1e-3:
			far = minf(far, 9.46 / absf(d.x))
		far = minf(far, 16.9 / maxf(0.05, d.y))
		var to := v2(HEN.x, HEN.z) - v2(FROM.x, FROM.z)      # (the tent stands in the way of the middle ones)
		var along := to.dot(d)
		var off := absf(to.x * d.y - to.y * d.x)
		if off < 3.5:
			far = minf(far, along - sqrt(3.5 * 3.5 - off * off))
		var s := v2(d.y, -d.x)
		var A := v2(FROM.x, FROM.z) + d * 2.3
		var B := v2(FROM.x, FROM.z) + d * far
		k.flat("brass", PackedVector2Array([A - s * 0.006, A + s * 0.006, B + s * 0.016, B - s * 0.016]), 0.006, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(RING.x, 0.0, RING.y)))
	k.band("bron", Cd.ring(48, 0.645), Cd.ring(48, 0.60), 0.007, true)
	k.flat("trav", Cd.ring(48, 0.60), 0.0065, true)
	k.pop()
	# along the sides, where one waits
	for q: Array in [[1, -1.7, 5.4], [3, -4.6, 0.5]]:
		Sets.seat(z, r, q[0], q[1], q[2], {"d": 0.86, "h": 0.40, "base": "lq.#06262e", "bed": "vt.#0d3f49", "cushions": ["vt.#0b2f38", "da.#5f4d2f", "vt.#0a2830", "vt.#0b2f38", "da.#5f4d2f"], "roll": "bron"})
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.put(Cats.cat(k, "round", 2), Transform3D(Basis(Vector3.UP, 1.1), Vector3(4.6, 0.41, 0.52))))
	for q: Array in [[-10.0, 14.6], [8.0, 14.6], [-10.0, 29.6], [8.0, 29.6]]:
		Sets.stand(z, r, float(q[0]) + 1.0, float(q[1]) - 22.3, 1.9, 1.5, 7.5, {"glow": "g.amber", "role": {"role": "eve", "by": 0.12}})
	for q: Array in [[-3.6, 14.35, 0], [1.6, 14.35, 1]]:      # what he has dropped
		k.put(_quills(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[2]) * 2.0), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.24, 1.0)
	# behind the tent: everybody. By their mothers' names
	var list: Array = []
	for i in 12:
		list.append(["xanadu_court_card_cabinet", -8.25 + 1.5 * i, 8.38, 180.0])
	Rooms.furnish(z, r, list, {"cr": "#0d3f49", "wood_": "lq.#06262e"})
	z.thing({"id": "harem.valide.tail", "p": Vector3(-1.0, 5.6, 14.0), "kind": "look", "reach": 12.0})
	z.thing({"id": "harem.valide.ring", "p": Vector3(RING.x, 0.05, RING.y), "kind": "look", "reach": 3.0})
	z.thing({"id": "harem.valide.quills", "p": Vector3(-3.6, 1.2, 14.4), "kind": "take", "reach": 2.4})
	z.thing({"id": "harem.valide.drawers", "p": Vector3(-1.0, 1.1, 30.6), "kind": "read", "reach": 3.0})


## one eye: a rim, a cone of beaten gold a forearm deep, and at the bottom of it the glass. It faces +z
static func _eye(k: Cd) -> String:
	if k.has_part("tail_eye"):
		return "tail_eye"
	var p := k.piece("tail_eye", 0.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("bron", PackedVector2Array([v2(0.615, 0.0), v2(0.620, 0.022), v2(0.575, 0.050), v2(0.520, 0.034), v2(0.498, 0.0)]), 32)
	p.lathe("bron.d", PackedVector2Array([v2(0.500, 0.002), v2(0.375, -0.50), v2(0.352, -0.52)]), 32)
	p.lathe("bron", PackedVector2Array([v2(0.356, -0.515), v2(0.352, -0.495), v2(0.336, -0.500), v2(0.333, -0.53)]), 32)
	p.pop()
	p.plate("gl.peye.l", Cd.ring(28, 0.345), -0.525, {"pic": true})
	return "tail_eye"


## a tall dark vase of his feathers, as long as they are and no bigger
static func _quills(k: Cd, j: int) -> String:
	var nm := "his_quills_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("gz.#0f2229", PackedVector2Array([v2(0.095, 0.0), v2(0.120, 0.03), v2(0.150, 0.26), v2(0.138, 0.46), v2(0.070, 0.62), v2(0.062, 0.72), v2(0.082, 0.76), v2(0.074, 0.755), v2(0.052, 0.66)]), 32)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + j
	for i in 30:
		var a := TAU * i * 0.382 + j
		var d := Vector3(cos(a), 0, sin(a))
		var lean := 0.06 + 0.40 * sqrt(rng.randf())
		var long := rng.randf_range(0.95, 1.30)
		var foot := Vector3(0, 0.60, 0) - d * 0.03
		var pts := PackedVector3Array()
		for u in 9:      # (it bends the more, the farther out)
			var t := u / 8.0
			pts.append(foot + Vector3(0, long * (t - 0.18 * lean * t * t), 0) + d * long * lean * (0.35 * t + 0.65 * t * t))
		p.tube("wo.#b7a888", pts, [0.0026, 0.0025, 0.0024, 0.0022, 0.0020, 0.0018, 0.0015, 0.0012, 0.0008], 4)
		var r := Vector3(-d.z, 0, d.x).rotated(Vector3.UP, rng.randf_range(-1.2, 1.2))
		for f: float in [1.0, -1.0]:      # its vane, loose below and closed towards the eye
			var l := PackedVector3Array()
			var m := PackedVector3Array()
			for u in range(2, 9):
				var w := [0.0, 0.0, 0.010, 0.016, 0.019, 0.020, 0.019, 0.024, 0.006][u] as float
				l.append(pts[u] - r * w)
				m.append(pts[u] + r * w)
			p.strip("leafdark", l if f > 0.0 else m, m if f > 0.0 else l, d.cross(r).cross(r).normalized())
		var tip := pts[7].lerp(pts[8], 0.35)
		var up := (pts[8] - pts[7]).normalized()
		var n := r.cross(up).normalized()
		n = n if n.dot(d + Vector3(0, 0.3, 0)) > 0.0 else -n
		p.push(Transform3D(Basis.looking_at(-n, up), tip))
		for q: Array in [[0.019, 0.029, "pt.#26301b", 0.0014], [0.0125, 0.018, "pt.#5a3b20", 0.0022], [0.0090, 0.0125, "pt.#0e3d44", 0.0030], [0.0050, 0.0072, "pt.#0c1230", 0.0038]]:
			var l := PackedVector2Array()
			for u in 14:
				var b := TAU * u / 14.0
				l.append(v2(cos(b) * float(q[0]), sin(b) * float(q[1])))
			p.plate(q[2], l, q[3])
			p.plate(q[2], l, -float(q[3]), {"back": true})
		p.pop()
	return nm


# ------------------------------------------------------------------ the tent
## It is brown, and barred, and there is nothing on it. The peahen has no tail *(p)*: she has the use of his
static func _tent(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Transform3D(Basis.IDENTITY, HEN))
	var R := 3.30
	var eave := 2.62
	var gap := 0.86                                    # half the angle that stands open, to the north
	k.flat("rp.#2a211c", Cd.ring(56, R - 0.06), 0.012, true)
	k.band("rp.#6b5a44", Cd.ring(56, R - 0.12), Cd.ring(56, R - 0.16), 0.0135, true)
	# its roof, in sixteen lengths that hang a little between their seams
	var rows: Array = []
	for j in 19:
		var t := j / 18.0
		var row := PackedVector3Array()
		for i in 129:
			var a := TAU * i / 128.0
			var sag := (1.0 - t) * absf(sin(a * 8.0))
			var rr := lerpf(R + 0.12, 0.36, pow(t, 0.72)) - 0.035 * sag
			row.append(Vector3(cos(a) * rr, eave + 4.45 * pow(t, 1.55) - 0.09 * sag, sin(a) * rr))
		rows.append(row)
	k.sheet("kl.hen", rows, false, -1.0, true)
	for i in 16:
		var a := TAU * i / 16.0
		var pts := PackedVector3Array()
		for j in 13:
			var t := j / 12.0
			var rr := lerpf(R + 0.12, 0.36, pow(t, 0.72)) + 0.008
			pts.append(Vector3(cos(a) * rr, eave + 4.45 * pow(t, 1.55) + 0.004, sin(a) * rr))
		k.tube("hair", pts, 0.008, 5)
	# round it, down to the ground, and open in front
	rows = []
	for j in 8:
		var t := j / 7.0
		var row := PackedVector3Array()
		for i in 221:
			var u := i / 220.0
			var a := -PI * 0.5 + gap + (TAU - 2.0 * gap) * u
			var end := maxf(0.0, 1.0 - minf(u, 1.0 - u) / 0.022)      # (at the opening it has been pushed together)
			var rr := R + 0.03 + (0.050 + 0.05 * end) * sin(a * 30.0 + 0.7 * sin(a * 7.0)) * (1.0 - 0.45 * t)
			row.append(Vector3(cos(a) * rr, 0.03 + (eave - 0.02) * t, sin(a) * rr))
		rows.append(row)
	k.sheet("kl.hen", rows, false, -1.0, true)
	for s: float in [-1.0, 1.0]:
		var a := -PI * 0.5 + s * gap
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * (R + 0.02), 0.0, sin(a) * (R + 0.02))))
		var g: Array = []
		for j in 15:      # what is tied back
			var y := lerpf(0.03, eave, j / 14.0)
			var w := 0.085 + 0.055 * smoothstep(0.35, 1.0, absf(y - 1.18) / 1.2)
			var ring := PackedVector3Array()
			for i in 33:
				var b := TAU * i / 32.0
				var rr := w * (1.0 + 0.24 * sin(b * 7.0 + 0.5 * sin(y * 3.0)))
				ring.append(Vector3(cos(b) * rr * 0.75, y, sin(b) * rr * 1.25))
			g.append(ring)
		k.sheet("kl.hen", g, false, -1.0)
		var tie := PackedVector3Array()
		for i in 17:
			tie.append(Vector3(cos(TAU * i / 16.0) * 0.074, 1.18, sin(TAU * i / 16.0) * 0.118))
		k.tube("hair", tie, 0.012, 6)
		k.pop()
	var hem := PackedVector3Array()
	for i in 129:
		var a := TAU * i / 128.0
		hem.append(Vector3(cos(a) * (R + 0.125), eave - 0.004 - 0.09 * absf(sin(a * 8.0)), sin(a) * (R + 0.125)))
	k.tube("hair", hem, 0.014, 6)
	for i in 8:
		var a := -PI * 0.5 + gap + (TAU - 2.0 * gap) * i / 7.0
		k.tube("wal", PackedVector3Array([Vector3(cos(a) * (R - 0.10), 0.0, sin(a) * (R - 0.10)), Vector3(cos(a) * (R - 0.10), eave + 0.08, sin(a) * (R - 0.10))]), 0.026, 10)
	# the tube down from the turret, and the handle that turns the lens
	k.lathe("copp", PackedVector2Array([v2(0.30, 6.95), v2(0.42, 7.00), v2(0.42, 7.10), v2(0.24, 7.16), v2(0.20, 7.20), v2(0.20, TOP - 0.10), v2(0.34, TOP - 0.02)]), 32)
	k.lathe("copp", PackedVector2Array([v2(0.46, 3.05), v2(0.47, 3.08), v2(0.34, 3.28), v2(0.20, 3.50), v2(0.20, 7.0)]), 32)
	k.lathe("obs", PackedVector2Array([v2(0.0, 3.40), v2(0.20, 3.40), v2(0.44, 3.06)]), 32)
	k.lathe("brass", PackedVector2Array([v2(0.445, 3.045), v2(0.475, 3.035), v2(0.485, 3.06), v2(0.465, 3.085)]), 32)
	k.tube("brass", PackedVector3Array([Vector3(0.30, 3.33, -0.05), Vector3(0.95, 3.02, -0.20), Vector3(1.02, 2.85, -0.22), Vector3(1.02, 1.62, -0.22)]), 0.017, 8)
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.02, 1.62, -0.22)))
	k.lathe("wal", PackedVector2Array([v2(0.0, -0.20), v2(0.030, -0.18), v2(0.036, -0.10), v2(0.026, -0.02), v2(0.018, 0.0)]), 14)
	k.pop()
	# the table, white and round, and the couch about it
	k.lathe("cal", PackedVector2Array([v2(0.62, 0.0), v2(0.60, 0.05), v2(0.30, 0.10), v2(0.19, 0.24), v2(0.17, 0.40), v2(0.26, 0.56), v2(1.02, 0.635), v2(1.16, 0.65), v2(1.175, 0.675), v2(1.16, 0.70), v2(1.10, 0.706)]), 64)
	k.band("bron", Cd.ring(72, 1.155), Cd.ring(72, 1.115), 0.7065, true)
	k.sol_cyl(Vector3.ZERO, 1.17, 0.71)
	var a0 := -PI * 0.5 + gap + 0.10
	var a1 := PI * 1.5 - gap - 0.10
	k.lathe("wal", PackedVector2Array([v2(1.80, 0.0), v2(1.80, 0.05), v2(1.76, 0.07), v2(1.76, 0.26), v2(1.80, 0.28)]), 56, a0, a1, true)
	k.lathe("vt.#33251d", PackedVector2Array([v2(3.06, 0.44), v2(2.70, 0.47), v2(1.90, 0.45), v2(1.78, 0.40), v2(1.77, 0.28)]), 56, a0, a1)
	for a: float in [a0, a1]:
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
		k.sb("wal", 1.76, 0.0, -0.04, 3.08, 0.46, 0.04, 0.02)
		k.pop()
	for i in 9:
		var a := lerpf(a0 + 0.16, a1 - 0.16, i / 8.0)
		var key: String = ["wo.#564434", "wo.#3d3128", "wo.#7d6c55", "vt.#0b2f38"][i % 4]
		k.put(Parts.cushion(k, key, 0.62, 0.50, 0.18, key), Transform3D(Basis(Vector3.UP, -a - PI * 0.5) * Basis(Vector3.RIGHT, -1.15), Vector3(cos(a) * 2.96, 0.72, sin(a) * 2.96)))
		k.sol_cyl(Vector3(cos(a) * 2.45, 0.0, sin(a) * 2.45), 0.50, 0.46)
	# where she sits: opposite the opening. A shawl, some knitting, pistachios
	k.put(Parts.cushion(k, "wo.#4a3a2e", 0.96, 0.86, 0.15, "wo.#4a3a2e"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.47, 2.32)))
	var g: Array = []
	for j in 6:
		var row := PackedVector3Array()
		for i in 11:
			row.append(Vector3(-0.62 + 0.105 * i, 0.66 + 0.05 * sin(i * 1.9 + j) - 0.012 * j * j + (0.16 if j == 0 else 0.0), 2.98 - 0.19 * j))
		g.append(row)
	k.sheet("wo.#471f19", g, false, -1.0, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.86, 0.48, 2.12)))
	k.lathe("plait", PackedVector2Array([v2(0.13, 0.0), v2(0.19, 0.05), v2(0.20, 0.15), v2(0.185, 0.16), v2(0.17, 0.06), v2(0.0, 0.05)]), 20)
	for q: Array in [[-0.06, 0.12, 0.07, "wo.#6f6b63"], [0.08, 0.115, 0.05, "wo.#7b766c"], [0.0, 0.11, -0.04, "wo.#65615a"]]:
		k.ball(q[3], Vector3(q[0], q[1], q[2]), 0.062, 12)
	k.pop()
	# the sock lies beside the basket, as she put it down: a ribbed cuff, the heel turned, the foot not closed yet, on four needles. It is a large one
	k.push(Transform3D(Basis(Vector3.UP, 0.42), Vector3(1.26, 0.476, 2.06)))
	var sock: Array = []
	for i in 25:
		var s := i / 24.0                # 0 the cuff .. 0.46 the heel begins .. 0.62 it is turned .. 1 the needles
		var bend := smoothstep(0.44, 0.64, s) * 1.62
		var c := Vector2.ZERO
		var steps := 24
		for q in steps:                  # (the middle line, summed up)
			var e := s * (q + 0.5) / steps
			var turn := smoothstep(0.44, 0.64, e) * 1.62
			c += Vector2(cos(turn), sin(turn)) * (s / steps) * 0.54
		var T := Vector2(cos(bend), sin(bend))
		var N := Vector2(-T.y, T.x)
		var heel := exp(-pow((s - 0.55) / 0.055, 2.0))
		var out := lerpf(0.056, 0.049, smoothstep(0.1, 0.4, s)) + 0.002 * sin(s * 31.0)
		var ring := PackedVector3Array()
		for j in 33:
			var a := TAU * j / 32.0
			var rib := 1.0 + (0.16 * cos(a * 16.0) if s < 0.17 else 0.0)
			var side := cos(a) * (out + (heel * 0.036 if cos(a) < 0.0 else 0.0))
			ring.append(Vector3(c.x + N.x * side, 0.0125 * sin(a) * rib * (1.0 + 0.3 * heel) + 0.0125, c.y + N.y * side))
		sock.append(ring)
	k.sheet("kn.#6a675f", sock, true, -1.0, true)
	var toe := (sock[24][0] + sock[24][16]) * 0.5 as Vector3
	var over := (sock[24][0] - sock[24][16]).normalized() as Vector3
	var on := (sock[24][0] - sock[22][0]).normalized() as Vector3
	for q: Array in [[0.010, 0.0, 0.05], [-0.010, 0.004, -0.07], [0.012, 0.012, 0.62], [-0.013, 0.010, -0.55]]:
		var m := toe + Vector3(0, q[0], 0) + on * float(q[1])
		var d := (over * cos(float(q[2])) + on * sin(float(q[2]))).normalized()
		k.tube("steel", PackedVector3Array([m - d * 0.10, m + d * 0.10]), 0.0017, 5, true)
	k.pop()
	var yarn := PackedVector3Array()
	var from := Transform3D(Basis(Vector3.UP, 0.42), Vector3(1.26, 0.476, 2.06)) * (toe + over * 0.045 + Vector3(0, 0.012, 0))
	for i in 15:                         # and the yarn goes from it back over the rim to the ball it comes off
		var t := i / 14.0
		var p := from.lerp(Vector3(0.94, 0.655, 2.20), t)
		p.y = lerpf(0.480, 0.652, smoothstep(0.45, 0.86, t)) if i > 0 else from.y
		yarn.append(p + Vector3(0.03 * sin(t * 9.0), 0.0, 0.035 * sin(t * 6.0 + 1.0)) * sin(t * PI))
	k.tube("wo.#6a675f", yarn, 0.0017, 4)
	k.put(Parts.dish(k, "nuts", 0.13, "cu.#6b655a"), Transform3D(Basis.IDENTITY, Vector3(-0.62, 0.71, 0.86)))
	k.push(Transform3D(Basis(Vector3.UP, -0.92), Vector3(-0.845, 0.707, 0.63)))      # the shells in rows of ten: she counts
	k.bx("cu.#3b3733", -0.125, 0.0, -0.050, 0.125, 0.009, 0.050, 0.004)
	for i in 43:
		k.push(Transform3D(Basis(Vector3.UP, i * 2.3).scaled(Vector3(1.0, 0.62, 0.74)), Vector3(-0.108 + 0.024 * (i % 10), 0.0098, -0.036 + 0.018 * (i / 10))))
		k.ball("horn", Vector3.ZERO, 0.0074, 6)
		k.pop()
	k.pop()
	k.put(Parts.cup(k, "cu.#3b3733", 0.08), Transform3D(Basis.IDENTITY, Vector3(-0.30, 0.71, 0.98)))
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -0.10), Vector3(0.34, 0.725, 0.94)))      # her glasses
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 17:
			l.append(Vector3(s * 0.034 + cos(TAU * i / 16.0) * 0.026, 0.024 + sin(TAU * i / 16.0) * 0.024, 0.0))
		k.tube("brass", l, 0.0025, 5)
		k.tube("brass", PackedVector3Array([Vector3(s * 0.060, 0.030, 0.0), Vector3(s * 0.062, 0.028, -0.10)]), 0.002, 5)
	k.tube("brass", PackedVector3Array([Vector3(-0.009, 0.028, 0.0), Vector3(0.0, 0.034, 0.002), Vector3(0.009, 0.028, 0.0)]), 0.0025, 5)
	k.pop()
	k.pop()
	# the picture, and the light it gives those who bend over it
	var t: Node3D = Obscura.table(z, "Obscura", HEN + Vector3(0, 0.7085, 0), 1.10, SEE, 1.15, (1 << 4) | (1 << 20))
	z.omni(HEN + Vector3(0, 1.35, 0), Color(0.78, 0.92, 1.0), 0.26, 4.2, {"role": "day", "gi": 0.6, "fog": 0.0, "spec": 0.0})
	z.omni(HEN + Vector3(0, 2.4, 1.0), Color(1.0, 0.76, 0.50), 0.30, 4.6, {"gi": 0.8, "fog": 0.0})
	z.use(HEN + Vector3(1.02, 1.6, -0.22), "Turn the lens", func() -> bool:
		t.call("push", 1.0)
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(HEN + Vector3(0, 3.0, 0)), 0.6)
		return true, {"reach": 2.6, "sub": "in the turret on the roof"})
	z.thing({"id": "harem.valide.table", "p": HEN + Vector3(0, 0.8, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "harem.valide.tent", "p": HEN + Vector3(0, 3.6, -3.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.valide.seat", "p": HEN + Vector3(0, 0.6, 2.3), "kind": "sit", "reach": 2.2})
	z.thing({"id": "harem.valide.knitting", "p": HEN + Vector3(0.86, 0.66, 1.98), "kind": "look", "reach": 2.0})
	z.thing({"id": "harem.valide.nuts", "p": HEN + Vector3(-0.62, 0.8, 0.86), "kind": "take", "reach": 2.5})
