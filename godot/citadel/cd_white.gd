extends RefCounted
## THE WHITE WATER. The stair under the forebuilding has seven storeys in seven colours, and the Orders are eight. This is the eighth: whatever the town has not drunk of its water
## goes down to the lake on the axis of the whole, over one slab of white marble cut in scales (a chadar, and a longer one than was ever laid in Kashmir), as steep as the hill, which
## is as steep as a roof: nothing but water could go that way. On either side of it go steps for giants, white as well, with lilies in them; people take the gardeners' stairs in the
## terraces to the right and the left (cd_andenes.gd). At its foot stands a drum of stone with nine spouts, where the harbour fetches its water.
## World axes, like all of the hill.
const Cd := preload("res://citadel/cd_kit.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Plants := preload("res://citadel/cd_plants.gd")

const TOP := -176.2        # where the water goes over the edge
const LIP := -86.34        # and how high it stands there
const FOOT := -254.2       # where it comes in at the foot
const LOW := -154.02
const WIDE := 2.2          # half of the slab
const OUT := 4.92          # and the steps beside it, as far as the walls along the terraces
const STEP := 1.70
const DRUM := -259.2       # the middle of the drum
const ROUND := 5.6
const TROUGH := 6.95
const SPOUTS := 9
const LIME := "pt.wh"
const CLAY_BACK := "cu.#6d6253"
const INK := "cu.#2d2826"
const PALE := "cu.#a89f8e"
const CLAY := "ad.#63493a"
const DEEP := "cu.#4f483f"      # (what stands behind the petals)
const STONE := "cu.#8a8073"

static var _y := PackedFloat32Array()


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## nobody plants or builds here
static func near(x: float, z: float) -> bool:
	return absf(x) < 11.5 and z > -272.0 and z < -172.0


## nor sows here (nearer to it than that: the banks beside the slab are in flower up to its steps)
static func over(x: float, z: float) -> bool:
	return absf(x) < (5.5 if z > -252.5 else 11.5) and z > -272.0 and z < -172.0


## how high the slab lies
static func at(z: float) -> float:
	if _y.is_empty():
		for i in 330:
			_y.append(Ground.town(0.0, TOP - i * 0.25) + 0.46)
		for q in 3:
			var s := _y.duplicate()
			for i in s.size():
				var sum := 0.0
				for d in range(-6, 7):
					sum += _y[clampi(i + d, 0, _y.size() - 1)]
				s[i] = sum / 13.0
			_y = s
		for i in _y.size():
			var zz := TOP - i * 0.25
			_y[i] = maxf(_y[i], maxf(Ground.town(0.0, zz), maxf(Ground.town(-WIDE, zz), Ground.town(WIDE, zz))) + 0.14)
			_y[i] = lerpf(LIP, _y[i], smoothstep(0.0, 3.0, i * 0.25))
			_y[i] = lerpf(_y[i], LOW - 0.12, smoothstep(FOOT + 3.4, FOOT - 0.2, zz))
	var t := clampf((TOP - z) / 0.25, 0.0, _y.size() - 1.001)
	return lerpf(_y[int(t)], _y[int(t) + 1], t - floorf(t))


static func long() -> float:
	var l := 0.0
	var z := TOP
	while z > FOOT:
		l += v2(0.25, at(z) - at(z - 0.25)).length()
		z -= 0.25
	return l


static func draw(z: Node3D, k: Cd) -> void:
	var f := Flow.new()
	_slab(z, k)
	_steps(z, k)
	_head(z, k)
	_drum(z, k, f)
	f.build(z, "WhiteWater", {"rate": 1.15, "far": 300.0})
	print("  the white water: %.0f m of slab, %.0f m down" % [long(), at(TOP) - at(FOOT)])


static func _slab(z: Node3D, k: Cd) -> void:
	var rows: Array = []
	var zz := TOP + 0.02
	var j := 0
	while zz > FOOT - 0.9:
		var fall := (at(zz) - at(zz - 0.2)) / 0.2
		var up := 0.034 if j % 2 == 1 else 0.0
		rows.append(PackedVector3Array([Vector3(-WIDE - 0.02, at(zz) + up, zz), Vector3(0.0, at(zz) + up + 0.006, zz), Vector3(WIDE + 0.02, at(zz) + up, zz)]))
		zz -= 0.31 / sqrt(1.0 + fall * fall)
		j += 1
	k.sheet("wa.white", rows, false, 1.0)
	var a := TOP
	while a > FOOT - 0.5:      # (whoever wades out on it stands on marble)
		var b := a - 4.0
		var h := PackedVector3Array()
		for x: float in [-WIDE, WIDE]:
			for q: float in [a, b]:
				h.append(Vector3(x, at(q), q))
				h.append(Vector3(x, at(q) - 1.2, q))
		k.sol_hull(h)
		a = b
	z.hears("sheet", Vector3(0, at(TOP - 6.0), TOP - 6.0), 57.0)
	z.hears("sheet", Vector3(0, at(-215.0), -215.0), 60.0)


## the steps for giants: each a bed, a wall before it, a dark coping round it, and lilies
static func _steps(z: Node3D, k: Cd) -> void:
	var g := Plants.new(8108)
	g.tile = 40.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	var n := int((TOP - 0.55 - (FOOT + 0.7)) / STEP)
	var crook := _crook(k)
	for j in n:
		var za := TOP - 0.55 - j * STEP
		var zb := za - STEP
		var t := at(za) + 0.16
		for s: float in [-1.0, 1.0]:
			var a := minf(s * WIDE, s * OUT)
			var b := maxf(s * WIDE, s * OUT)
			k.bx(LIME, a, at(zb) - 0.7, zb, b, t, za, 0.0, "tbsn")
			_front(k, a, b, at(zb) - 0.7, t, zb)
			k.bx(INK, a - 0.04, t, zb - 0.05, b + 0.02, t + 0.07, zb + 0.18, 0.0, "bt")
			k.flat(PALE, Cd.rect2(a - 0.04, zb - 0.05, b + 0.02, zb + 0.18), t + 0.07)
			for e: float in [s * WIDE, s * (OUT - 0.18)]:
				var c := e - 0.04 if s > 0.0 and absf(e) < 3.0 else e if s > 0.0 else e - 0.18
				k.bx(INK, c, t, zb + 0.18, c + 0.18, t + 0.07, za - 0.05, 0.0, "bnst")
				k.flat(PALE, Cd.rect2(c, zb + 0.18, c + 0.18, za - 0.05), t + 0.07)
			k.flat("soil.k", Cd.rect2(a + 0.12, zb + 0.16, b - 0.10, za), t + 0.02)
			k.sol_box(a, at(zb) - 0.7, zb, b, t + 0.07, za)
			# (white all of it: a round bush here, there a row of tall spires, and edelweiss and bog cotton about their feet)
			if (j + int(s > 0.0)) % 3 == 0:
				g.put("bl.wh", Vector3(s * rng.randf_range(WIDE + 1.0, OUT - 0.95), t, zb + rng.randf_range(0.8, 1.05)), INF, rng.randf_range(0.66, 0.80))
			else:
				for q in 4:
					g.put("cornlily.w", Vector3(s * lerpf(WIDE + 0.42, OUT - 0.35, (q + rng.randf_range(0.2, 0.8)) / 4.0), t, zb + rng.randf_range(0.75, 1.35)), INF, rng.randf_range(0.95, 1.25))
			for q in 6:
				g.put("edel" if rng.randf() < 0.7 else "cotton", Vector3(s * lerpf(WIDE + 0.32, OUT - 0.30, (q + rng.randf()) / 6.0), t, zb + rng.randf_range(0.30, 0.62)), INF, rng.randf_range(0.80, 1.20))
			for q in 3:
				g.put("ferng" if q == 0 else "clover", Vector3(s * rng.randf_range(WIDE + 0.45, OUT - 0.4), t, zb + rng.randf_range(0.5, 1.4)), INF, rng.randf_range(0.40, 0.55) if q == 0 else rng.randf_range(1.0, 1.5))
			for q in 4:      # (and over the edge of it)
				if rng.randf() < 0.62:
					g.put("rac.wh", Vector3(s * lerpf(WIDE + 0.25, OUT - 0.25, (q + rng.randf()) / 4.0), t + 0.07, zb - 0.07), 0.0, rng.randf_range(0.55, 1.05))
			if j % 4 == 1:
				k.put(crook, Transform3D(Basis(Vector3.UP, 0.0 if s < 0.0 else PI), Vector3(s * (WIDE + 0.09), t + 0.07, zb + 0.10)))
	g.build(z, z.call("layers"), null, 3.0, 700.0)


## the front of a step: lime, and in it a niche that narrows upward by steps, a hand deep, with a sill
static func _front(k: Cd, a: float, b: float, y0: float, y1: float, z: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3((a + b) * 0.5, 0.0, z)))
	var w := (b - a) * 0.5
	var hole := PackedVector2Array()
	for q: Vector2 in [v2(-0.46, 0.0), v2(0.46, 0.0), v2(0.46, 0.34), v2(0.33, 0.34), v2(0.33, 0.52), v2(0.19, 0.52), v2(0.19, 0.68), v2(-0.19, 0.68), v2(-0.19, 0.52), v2(-0.33, 0.52), v2(-0.33, 0.34), v2(-0.46, 0.34)]:
		hole.append(q + v2(0.0, y1 - 0.98))
	k.skin(LIME, -w, w, y0, y1, [hole], 0.0)
	k.rule(LIME, Cd.up3(hole, 0.0), Cd.up3(hole, -0.17), 1.0, true)
	k.plate(CLAY_BACK, hole, -0.17)
	k.bx(PALE, -0.52, y1 - 1.045, -0.02, 0.52, y1 - 0.98, 0.045, 0.008, "b")
	k.pop()


static func _crook(k: Cd) -> String:
	var nm := "white_crook"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var line := PackedVector3Array([Vector3.ZERO, Vector3(0, 1.02, 0)])
	for i in 7:
		var a := PI * (1.0 - (i + 1) / 7.0 * 0.86)
		line.append(Vector3(0.16 + cos(a) * 0.16, 1.02 + sin(a) * 0.18, 0))
	p.tube("iron", line, 0.013, 6, true)
	p.ball("iron", Vector3(0, 0.02, 0), 0.040, 8, 0.6)
	p.put_flat(Parts.talc_lamp(k, 1.15, 0.42, "talc.s"), Transform3D(Basis.IDENTITY, line[-1] + Vector3(0, 0.01, 0)), k)
	return nm


## the half-round pool at the head of it, in the edge of the promenade
static func _head(z: Node3D, k: Cd) -> void:
	const R := 3.3
	var rim := LIP + 0.13
	var ground := Ground.town(0.0, TOP + R + 0.4) + 0.10
	_petals(k, v2(0, TOP), R - 0.01, ground + 0.44, rim - 0.10, 20, 0.0, PI)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var pave := PackedVector2Array()
	for j in 25:
		var a := PI * j / 24.0
		outer.append(v2(-cos(a) * R, TOP + sin(a) * R))
		inner.append(v2(-cos(a) * (R - 0.42), TOP + sin(a) * (R - 0.42)))
		pave.append(v2(-cos(a) * (R + 1.5), TOP + sin(a) * (R + 1.5)))
	var low := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
	for j in 24:
		var A := outer[j]
		var B := outer[j + 1]
		var C := inner[j + 1]
		var D := inner[j]
		var o := ((A + B) * 0.5 - v2(0, TOP)).normalized()
		var out := Vector3(o.x, 0, o.y)
		k.quad(DEEP, low.call(A, -88.0), low.call(B, -88.0), low.call(B, rim - 0.07), low.call(A, rim - 0.07), out)
		var A2 := A + o * 0.05
		var B2 := B + o * 0.05
		k.quad(INK, low.call(A2, rim), low.call(B2, rim), low.call(C, rim), low.call(D, rim), Vector3.UP)
		k.quad(INK, low.call(A2, rim - 0.07), low.call(B2, rim - 0.07), low.call(B2, rim), low.call(A2, rim), out)
		k.quad("cal", low.call(D, rim - 0.7), low.call(C, rim - 0.7), low.call(C, rim), low.call(D, rim), -out)
		var A3 := A + (A - v2(0, TOP)).normalized() * 0.46      # (the bench round it)
		var B3 := B + (B - v2(0, TOP)).normalized() * 0.46
		var A4 := A + (A - v2(0, TOP)).normalized() * 0.40
		var B4 := B + (B - v2(0, TOP)).normalized() * 0.40
		k.quad(LIME, low.call(A4, -88.0), low.call(B4, -88.0), low.call(B4, ground + 0.37), low.call(A4, ground + 0.37), out)
		k.quad("cal.o", low.call(A3, ground + 0.37), low.call(B3, ground + 0.37), low.call(B3, ground + 0.44), low.call(A3, ground + 0.44), out)
		k.quad("cal.o", low.call(A3, ground + 0.44), low.call(B3, ground + 0.44), low.call(B, ground + 0.44), low.call(A, ground + 0.44), Vector3.UP)
		k.quad("cal.o", low.call(A3, ground + 0.37), low.call(B3, ground + 0.37), low.call(B4, ground + 0.37), low.call(A4, ground + 0.37), Vector3.DOWN)
		var lie := func(p: Vector2) -> Vector3: return Vector3(p.x, Ground.town(p.x, p.y) + 0.10, p.y)
		k.quad("flag.m", lie.call(pave[j]), lie.call(pave[j + 1]), lie.call(B), lie.call(A), Vector3.UP)
	k.flat("wa.whitep", inner, LIP)
	k.bx("cal", -WIDE, LIP - 0.8, TOP - 0.10, WIDE, LIP - 0.012, TOP + 0.10, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		var a := minf(s * WIDE, s * 5.2)
		var b := maxf(s * WIDE, s * 5.2)
		k.bx(LIME, a, LIP - 2.4, TOP - 0.46, b, rim + 0.16, TOP + 0.02, 0.0, "tb")      # (and the parapet on either hand)
		k.bx(INK, a - 0.03, rim + 0.16, TOP - 0.52, b + 0.03, rim + 0.24, TOP + 0.08, 0.012, "b")
		k.sol_box(a, LIP - 2.4, TOP - 0.46, b, rim + 0.24, TOP + 0.02)
		z.omni(Vector3(s * 2.6, LIP + 1.0, TOP - 1.6), Color(1.0, 0.80, 0.54), 1.2, 7.0, {"role": "soon", "by": 0.0, "nogi": true, "spec": 0.0})
	for q: Array in [[-1.1, 1.3, 0.55], [1.2, 1.1, 0.50], [0.1, 2.1, 0.62]]:      # (it comes up out of the ground in three places)
		Flow.foam(z, Vector3(q[0], LIP + 0.012, TOP + float(q[1])), q[2])
	var h := PackedVector3Array()
	for p in outer:
		h.append(low.call(p, -88.0))
		h.append(low.call(p, rim))
	k.sol_hull(h)
	for j in 6:
		var b := PackedVector3Array()
		for q: float in [PI * j / 6.0, PI * (j + 1) / 6.0]:
			for r: float in [R - 0.1, R + 0.46]:
				b.append(Vector3(-cos(q) * r, -88.0, TOP + sin(q) * r))
				b.append(Vector3(-cos(q) * r, ground + 0.44, TOP + sin(q) * r))
		k.sol_hull(b)
	z.thing({"id": "land.white", "p": Vector3(0, LIP + 0.7, TOP + 2.4), "kind": "look", "reach": 5.0})


## the drum at the foot of it: a round of stone as high as one's chest, nine spouts, and a trough before them in which the jars stand
static func _drum(z: Node3D, k: Cd, f: Flow) -> void:
	const N := 48
	var floor_ := Ground.town(0.0, DRUM - 6.0)
	var rim := LOW + 0.15
	var ring := func(r: float, j: int) -> Vector2:
		var a := TAU * j / N
		return v2(sin(a) * r, DRUM - cos(a) * r)      # (j 0 looks to the lake)
	var up := func(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
	var inner := PackedVector2Array()
	for j in N:
		var A: Vector2 = ring.call(ROUND, j)
		var B: Vector2 = ring.call(ROUND, j + 1)
		var C: Vector2 = ring.call(ROUND - 0.46, j + 1)
		var D: Vector2 = ring.call(ROUND - 0.46, j)
		inner.append(D)
		var o := ((A + B) * 0.5 - v2(0, DRUM)).normalized()
		var out := Vector3(o.x, 0, o.y)
		if absf((A.x + B.x) * 0.5) < WIDE and o.y > 0.0:      # (here the water comes in)
			continue
		k.quad(DEEP, up.call(A, floor_ - 0.5), up.call(B, floor_ - 0.5), up.call(B, rim - 0.08), up.call(A, rim - 0.08), out)
		var A2: Vector2 = ring.call(ROUND + 0.06, j)
		var B2: Vector2 = ring.call(ROUND + 0.06, j + 1)
		k.quad(INK, up.call(A2, rim), up.call(B2, rim), up.call(C, rim), up.call(D, rim), Vector3.UP)
		k.quad(INK, up.call(A2, rim - 0.08), up.call(B2, rim - 0.08), up.call(B2, rim), up.call(A2, rim), out)
		k.quad(INK, up.call(A2, rim - 0.08), up.call(B2, rim - 0.08), up.call(B, rim - 0.08), up.call(A, rim - 0.08), Vector3.DOWN)
		k.quad("cal", up.call(D, rim - 0.8), up.call(C, rim - 0.8), up.call(C, rim), up.call(D, rim), -out)
		if absi(j if j < N / 2 else j - N) <= 11 or j == N - 12:      # (the trough goes round its front half)
			var E: Vector2 = ring.call(TROUGH, j)
			var F: Vector2 = ring.call(TROUGH, j + 1)
			var G: Vector2 = ring.call(TROUGH - 0.24, j + 1)
			var H: Vector2 = ring.call(TROUGH - 0.24, j)
			k.quad(STONE, up.call(E, floor_ - 0.5), up.call(F, floor_ - 0.5), up.call(F, floor_ + 0.44), up.call(E, floor_ + 0.44), out)
			k.quad(STONE, up.call(E, floor_ + 0.44), up.call(F, floor_ + 0.44), up.call(G, floor_ + 0.44), up.call(H, floor_ + 0.44), Vector3.UP)
			k.quad(STONE, up.call(H, floor_ - 0.1), up.call(G, floor_ - 0.1), up.call(G, floor_ + 0.44), up.call(H, floor_ + 0.44), -out)
			k.quad("wa.basin", up.call(H, floor_ + 0.33), up.call(G, floor_ + 0.33), up.call(B, floor_ + 0.33), up.call(A, floor_ + 0.33), Vector3.UP)
		var P: Vector2 = ring.call(10.4, j)
		var Q: Vector2 = ring.call(10.4, j + 1)
		if P.y < FOOT + 1.0 and Q.y < FOOT + 1.0:
			var lie := func(p: Vector2) -> Vector3: return Vector3(p.x, Ground.town(p.x, p.y) + 0.095, p.y)
			k.quad("flag.m", lie.call(P), lie.call(Q), lie.call(B), lie.call(A), Vector3.UP)
	for e: int in [N - 12, 12]:      # (its two ends)
		var A: Vector2 = ring.call(ROUND, e)
		var E: Vector2 = ring.call(TROUGH, e)
		k.bx(STONE, minf(A.x, E.x), floor_ - 0.5, A.y - 0.02, maxf(A.x, E.x), floor_ + 0.44, A.y + 0.24, 0.0, "b")
	k.flat("wa.whitep", inner, LOW)
	_petals(k, v2(0, DRUM), ROUND - 0.01, floor_ + 0.30, rim - 0.10, 48, -PI * 0.86, PI * 0.86)
	for i in SPOUTS:
		var a := deg_to_rad(-76.0 + 152.0 * i / (SPOUTS - 1.0))
		var d := Vector3(sin(a), 0, -cos(a))
		var p := Vector3(0, LOW - 0.20, DRUM) + d * (ROUND - 0.05)
		k.tube("bron", PackedVector3Array([p, p + d * 0.22 + Vector3(0, -0.01, 0), p + d * 0.38 + Vector3(0, -0.055, 0)]), [0.075, 0.062, 0.050], 10, true)
		k.lathe_at("bron", v2(p.x + d.x * 0.05, p.z + d.z * 0.05), PackedVector2Array([v2(0.01, p.y - 0.13), v2(0.12, p.y - 0.09), v2(0.135, p.y), v2(0.12, p.y + 0.09), v2(0.01, p.y + 0.13)]), 12)
		f._hush = i % 3 != 1
		f.pour(p + d * 0.38 + Vector3(0, -0.06, 0), d * 0.85, floor_ + 0.33, 0.030, 9, 31 + i)
		Flow.foam(z, Vector3(0, floor_ + 0.345, DRUM) + d * 6.28, 0.20)
	f._hush = false
	for q: Array in [[-0.9, 1.5], [1.5, 1.35], [0.4, 0.9]]:
		Flow.foam(z, Vector3(q[0], LOW + 0.015, FOOT - 0.5 - float(q[1])), 1.15 if float(q[1]) > 1.0 else 1.4)
	for q: Array in [[-60.5, 6.24, 0.56], [-41.5, 6.28, 0.62], [-37.4, 6.36, 0.50], [-19.6, 6.22, 0.58], [2.2, 6.30, 0.64], [18.6, 6.25, 0.55], [22.7, 6.33, 0.60], [55.8, 6.26, 0.58],
			[-29.0, 7.50, 0.60], [-25.6, 7.62, 0.52], [38.0, 7.46, 0.62]]:      # (eight stand under the spouts, and three have had theirs)
		var a := deg_to_rad(q[0])
		var r: float = q[1]
		var foot := floor_ - 0.02 if r < TROUGH else Ground.town(sin(a) * r, DRUM - cos(a) * r) + 0.095
		k.put(_jar(k, q[2]), Transform3D(Basis(Vector3.UP, r * 31.0 + a * 9.0), Vector3(sin(a) * r, foot, DRUM - cos(a) * r)))
		if r > TROUGH:
			k.sol_cyl(Vector3(sin(a) * r, floor_, DRUM - cos(a) * r), 0.20, 0.5)
	k.sol_cyl(Vector3(0, floor_ - 0.5, DRUM), ROUND, rim - floor_ + 0.5)
	var h := PackedVector3Array()
	for j in range(-12, 13):
		var p: Vector2 = ring.call(TROUGH, j)
		h.append(up.call(p, floor_ - 0.5))
		h.append(up.call(p, floor_ + 0.44))
	k.sol_hull(h)
	z.hears("fall", Vector3(0, LOW, FOOT - 1.0), 60.0)
	z.omni(Vector3(0, floor_ + 2.6, DRUM - 7.2), Color(1.0, 0.80, 0.54), 1.4, 10.0, {"role": "soon", "by": 0.0, "nogi": true, "spec": 0.0})
	z.thing({"id": "land.drum", "p": Vector3(0, LOW - 0.1, DRUM - 6.3), "kind": "look", "reach": 3.2})


## a lily's petals carved round a drum: they stand in two rows, the hinder ones looking out between the others, and their tips lean away from the stone
static func _petals(k: Cd, c: Vector2, r: float, y0: float, y1: float, n: int, from: float, to: float) -> void:
	var w := r * (to - from) / n
	for row in 2:
		var h := (y1 - y0) * (0.86 if row == 1 else 1.0)      # (the hinder ones look out over the others)
		var nm := _petal(k, w * (0.96 if row == 1 else 1.02), h, 0.100 if row == 1 else 0.060)
		for j in (n if row == 0 else n + 1):
			var a := from + (to - from) * (j + (0.5 if row == 0 else 0.0)) / n
			var d := v2(-cos(a), sin(a)) if to - from <= PI and from == 0.0 else v2(sin(a), -cos(a))
			k.put(nm, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(c.x + d.x * r, y0, c.y + d.y * r)))


static func _petal(k: Cd, w: float, h: float, deep: float) -> String:
	var nm := "white_petal_%d_%d_%d" % [int(w * 1000), int(h * 1000), int(deep * 1000)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rows: Array = []
	for j in 13:
		var v := j / 12.0
		var half := w * 0.5 * (0.80 + 0.20 * sin(PI * minf(v / 0.62, 1.0))) * (1.0 if v < 0.5 else pow(maxf(0.0, 1.0 - pow((v - 0.5) / 0.5, 1.7)), 0.62))
		var l := PackedVector3Array()
		for i in 9:
			var u := i / 4.0 - 1.0
			var out := deep * (0.35 + 0.65 * sin(PI * (0.10 + 0.62 * v))) * sqrt(maxf(0.0, 1.0 - u * u * 0.92)) + 0.030 * smoothstep(0.70, 1.0, v)
			out -= 0.010 * exp(-u * u * 60.0) * (1.0 - v)      # (a crease up its middle)
			l.append(Vector3(u * half, h * v, out))
		rows.append(l)
	p.sheet(LIME, rows, false, 1.0, true)
	return nm


## a jar as the harbour carries them: brown clay, two ears, a line of slip about the shoulder
static func _jar(k: Cd, h: float) -> String:
	var nm := "white_jar_%d" % int(h * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	Parts.turn(p, CLAY, [[h * 0.10, 0.0], [h * 0.19, h * 0.05], [h * 0.30, h * 0.24], [h * 0.335, h * 0.42], [h * 0.29, h * 0.60], [h * 0.17, h * 0.74], [h * 0.115, h * 0.80], [h * 0.105, h * 0.88], [h * 0.150, h * 0.985], [h * 0.150, h], [h * 0.120, h], [h * 0.085, h * 0.88]], 22)
	Parts.turn(p, "lime", [[h * 0.268, h * 0.638], [h * 0.250, h * 0.662]], 22)
	for s: float in [-1.0, 1.0]:
		p.tube(CLAY, PackedVector3Array([Vector3(s * h * 0.120, h * 0.90, 0), Vector3(s * h * 0.215, h * 0.925, 0), Vector3(s * h * 0.275, h * 0.84, 0), Vector3(s * h * 0.262, h * 0.72, 0), Vector3(s * h * 0.215, h * 0.68, 0)]), h * 0.024, 7)
	return nm
