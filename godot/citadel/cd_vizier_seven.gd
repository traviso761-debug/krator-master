extends RefCounted
## THE GRAND VIZIER'S SMALL AUDIENCE (third version, 2026-12-28; PLAN.md 2a). Seven doorways, one inside the other, each a sixteenth narrower and lower than the last and each
## standing closer behind it: Tiwanaku's stepped door frame, gone through instead of looked at. At the end of them there is a sheet of paper as large as the room is there, with a
## lamp behind it and somebody's shadow; and because everything has been shrinking on the way, the shadow is a giant's. The benches have been shrinking too. The first is as high as a
## bench, and on the last, which is as high as a hand is long, one's knees are beside one's ears.
## The red is the red ink: brown and long dry at the door, and fresher with every doorway. Over every seat hangs a cord with a knot for each month that its owner has waited.
## The paper is the only lamp. Axes: the zone's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const LIME := "lime.w"
const BLACK := "lacq.k"
const DARK := "oak.d"
const RED := "lw.#643433"
const FLOOR := "viz.slate"
const CX := -12.0
const N := 7
const Z0 := -21.6
const SCREEN := -10.4                                  # the paper
const SHEET := Rect2(-15.80, 0.34, 7.60, 3.50)         # ... from here to there (x, and y upward)
const LAST := -7.71                                    # behind the last two doorways on the east side there is a way round the paper
const GAP := Vector2(-12.62, -11.66)                   # the slit in the sixth that leads to it
const BOARD := 0.05


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func wide(j: int) -> float:      # half of it
	return 5.80 * pow(0.936, j)


static func high(j: int) -> float:
	return 5.70 * pow(0.9427, j)


static func from(j: int) -> float:
	return Z0 + 11.1 * (1.0 - pow(0.88, j)) / (1.0 - pow(0.88, N))


## the bench in doorway j: how high, how deep
static func bench(j: int) -> Vector2:
	return v2(0.46 * pow(0.80, j), 0.40 * pow(0.93, j))


static func ink(j: int) -> String:
	return "lw.#" + Color("482f2e").lerp(Color("7d3a34"), j / float(N - 1)).to_html(false)


## who may sit where: [x, z, which side (-1 west), doorway]. tools/places.py has the same sum
static func seats() -> Array:
	var out: Array = []
	for j in 5:
		for s: float in [-1.0, 1.0]:
			var a := from(j) + (1.05 if j == 0 and s < 0.0 else 0.12)
			var b := from(j + 1) - 0.06
			var n := floori((b - a) / 0.56)
			for i in n:
				out.append([CX + s * (wide(j) - bench(j).y * 0.5 - 0.02), lerpf(a, b, (i + 0.5) / n), s, j])
	return out


static func draw(z: Node3D, r: Dictionary) -> void:
	var k: Cd = z.k
	z.mats.call("like", FLOOR, "serp", {"norm": true, "sat": 0.0, "tint": "35373a", "tile": 2.6, "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.42, "rough_min": 0.11, "spec": 0.5})
	for j in N:
		_doorway(k, j)
	_benches(z, k)
	_paper(z, k)
	_behind(z, k, r)
	# a small table by the door, for whoever has still to write it down
	k.bx(DARK, -17.70, 0.66, -21.42, -17.06, 0.70, -20.78, 0.006)
	for q: Array in [[-17.65, -21.37], [-17.16, -21.37], [-17.65, -20.88], [-17.16, -20.88]]:
		k.bx(DARK, q[0], 0.0, q[1], float(q[0]) + 0.05, 0.66, float(q[1]) + 0.05, 0.0)
	k.sol_box(-17.70, 0.0, -21.42, -17.06, 0.70, -20.78)
	k.put(Bath.stem(k, 0.34), Transform3D(Basis.IDENTITY, Vector3(-17.54, 0.70, -21.26)))
	k.lathe_at("bron", v2(-17.22, -21.22), PackedVector2Array([v2(0.045, 0.70), v2(0.050, 0.712), v2(0.044, 0.742), v2(0.024, 0.760), v2(0.022, 0.775), v2(0.0, 0.772)]), 16)
	for i in 3:
		k.push(Transform3D(Basis(Vector3.UP, 0.3 + 0.35 * i), Vector3(-17.36 + 0.03 * i, 0.701 + 0.0015 * i, -20.98)))
		k.bx("paper", -0.105, 0.0, -0.148, 0.105, 0.001, 0.148, 0.0)
		k.pop()
	z.omni(Vector3(-17.40, 1.20, -21.16), TALLOW, 0.36, 4.5, {"gi": 0.7, "fog": 0.3, "flick": 0.3, "spec": 0.1})


static func _doorway(k: Cd, j: int) -> void:
	var w := wide(j)
	var h := high(j)
	var a := from(j)
	var b := from(j + 1) if j < N - 1 else SCREEN - 0.10
	var b1 := b + (BOARD * 0.5 if j < N - 1 else 0.02)      # (the red goes on behind the frames: they stand in front of it by the thickness of a nail)
	var key := ink(j)
	for s: float in [-1.0, 1.0]:
		var x := CX + s * w
		if s > 0.0 and j == 5:      # (the slit, in a wall no thicker than a hand)
			for q: Array in [[a + 0.01, GAP.x, 0.0, h], [GAP.y, b1, 0.0, h], [GAP.x, GAP.y, 2.16, h]]:
				k.bx(key, x, q[2], q[0], LAST, q[3], q[1], 0.0, "t" if float(q[2]) == 0.0 else "")
				if float(q[2]) == 0.0:
					k.sol_box(x, 0.0, q[0], LAST, h, q[1])
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x + 0.085, 0.0, (GAP.x + GAP.y) * 0.5)))
			k.put(Parts.drapes(k, "wo.#2a1213", GAP.y - GAP.x + 0.10, 2.20, {"rod": "iron", "tail": "wo.#2a1213"}), Transform3D.IDENTITY)
			k.pop()
			continue
		k.quad(key, Vector3(x, 0, a), Vector3(x, 0, b1), Vector3(x, h, b1), Vector3(x, h, a), Vector3(-s, 0, 0))
		if s < 0.0:
			k.sol_box(-18.0, 0.0, a, x, h, b)
		else:
			k.sol_box(x, 0.0, a, -6.0 if j < 5 else LAST, h, b)
	k.quad(key, Vector3(CX - w, h, a), Vector3(CX + w, h, a), Vector3(CX + w, h, b1), Vector3(CX - w, h, b1), Vector3.DOWN)
	# the skirting: a hand of slate
	var foot := 0.13 * pow(0.93, j)
	for s: float in [-1.0, 1.0]:
		if s < 0.0 or j != 5:
			k.bx("cu.sl", CX + s * w - (0.0 if s < 0.0 else 0.014), 0.0, a, CX + s * w + (0.014 if s < 0.0 else 0.0), foot, b, 0.003, "b")
	# the next doorway's frame stands in this one: black boards, polished, their edges broken
	if j < N - 1:
		var w1 := wide(j + 1) - 0.004
		var h1 := high(j + 1) - 0.004
		for s: float in [-1.0, 1.0]:
			k.bx(BLACK, minf(CX + s * w, CX + s * w1), 0.0, b, maxf(CX + s * w, CX + s * w1), h, b + BOARD, 0.007, "b")
		k.bx(BLACK, CX - w1, h1, b, CX + w1, h, b + BOARD, 0.007, "ew")
	# the floor: slabs that shrink with the rest of it
	var y := 0.006
	k.flat(FLOOR, Cd.rect2(CX - w, a, CX + w, b), y, true)
	var joint := 0.0030
	for i in range(-2, 3):
		var x := CX + w * i / 3.0
		k.flat("void", Cd.rect2(x - joint, a, x + joint, b), y + 0.0012, true)
	k.flat("void", Cd.rect2(CX - w, a - joint, CX + w, a + joint), y + 0.0012, true)
	if j < 4:
		var m := lerpf(a, b, 0.5)
		k.flat("void", Cd.rect2(CX - w, m - joint, CX + w, m + joint), y + 0.0012, true)


static func _benches(z: Node3D, k: Cd) -> void:
	for j in 5:
		var q := bench(j)
		for s: float in [-1.0, 1.0]:
			var a := from(j) + (0.98 if j == 0 and s < 0.0 else BOARD + 0.02)
			var b := from(j + 1) - 0.01
			var x0 := CX + s * (wide(j) - 0.016)
			var x1 := x0 - s * q.y
			var t := 0.055 * pow(0.90, j)
			k.bx(DARK, minf(x0, x1), q.x - t, a, maxf(x0, x1), q.x, b, 0.010)
			for e: float in [a + 0.10, (a + b) * 0.5, b - 0.10 - 0.06]:
				k.bx(DARK, minf(x0, x1) + 0.03, 0.0, e, maxf(x0, x1) - 0.02, q.x - t, e + 0.06, 0.0, "tb")
			k.sol_box(minf(x0, x1), 0.0, a, maxf(x0, x1), q.x, b)
	# a cord to each seat, on a nail beside whoever sits there
	var i := 0
	for q: Array in seats():
		var j: int = q[3]
		var s: float = q[2]
		var y := bench(j).x + 1.24 - 0.02 * j
		k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(CX + s * (wide(j) - 0.001), 0.0, float(q[1]) + s * 0.235)))
		k.put(_cord(k, j, i % 4), Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
		k.pop()
		i += 1
	z.thing({"id": "viz.divan.cords", "p": Vector3(CX + wide(3) - 0.05, 1.15, (from(3) + from(4)) * 0.5), "kind": "look", "reach": 3.0})
	z.thing({"id": "viz.divan.seven", "p": Vector3(CX - wide(4) + 0.2, 0.3, (from(4) + from(5)) * 0.5), "kind": "look", "reach": 2.6})


## how long somebody in doorway j has been waiting, in knots: months. It hangs from (0, 0, 0) down a wall behind it; in the last doorway it comes to lie on the bench
static func _cord(k: Cd, j: int, v: int) -> String:
	var nm := "viz_cord_%d_%d" % [j, v]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var key: String = ["wo.#b9ab90", "wo.#a8a59c", "wo.#b98d3f", "wo.#c4b9a4"][(v + j) % 4]
	var n: int = ([3, 2, 3, 2] if j == 0 else [[9, 12, 7, 10], [19, 16, 22, 18], [30, 27, 33, 25], [58, 47, 53, 61]][j - 1])[v]
	var step := 0.0235
	var fall := 1.21      # (as far as it hangs before it lies)
	var at := func(d: float) -> Vector3:
		var q := d - fall
		if q <= 0.0:
			return Vector3(0.006 * sin(d * 9.0 + v), -d, 0.012 + 0.004 * sin(d * 5.0))
		var a := q / 0.045
		return Vector3(0.020 + 0.045 * cos(a) * (1.0 + 0.10 * a), -fall - 0.004 + 0.0035 * a / TAU, 0.075 + 0.045 * sin(a) * (1.0 + 0.10 * a))
	p.lathe_z("iron", Vector3(0, 0, 0), 0.005, 0.045, 8)
	var line := PackedVector3Array([Vector3(-0.012, 0.004, 0.020), Vector3(0.0, 0.010, 0.022), Vector3(0.010, 0.0, 0.016)])
	var L := 0.09 + step * n + 0.05
	var m := maxi(3, ceili(L / 0.03))
	for i in range(1, m + 1):
		line.append(at.call(L * i / m))
	p.tube(key, line, 0.0036, 5, true)
	for i in n:
		p.ball(key, at.call(0.07 + step * i + 0.004 * sin(i * 2.7 + v)), 0.0088 + 0.0008 * sin(i * 1.9), 6, 1.15)
	return nm


static func _paper(z: Node3D, k: Cd) -> void:
	var w := wide(N - 1)
	var h := high(N - 1)
	var x0 := SHEET.position.x
	var x1 := SHEET.end.x
	var y0 := SHEET.position.y
	var y1 := SHEET.end.y
	k.quad("screen", Vector3(x1, y0, SCREEN), Vector3(x0, y0, SCREEN), Vector3(x0, y1, SCREEN), Vector3(x1, y1, SCREEN), Vector3(0, 0, -1))
	z.sh.quad("shade", Vector3(-18.0, 0.0, SCREEN - 0.09), Vector3(LAST, 0.0, SCREEN - 0.09), Vector3(LAST, 6.0, SCREEN - 0.09), Vector3(-18.0, 6.0, SCREEN - 0.09), Vector3(0, 0, 1))
	for q: Array in [[CX - w, 0.0, CX + w, y0], [CX - w, y1, CX + w, h], [CX - w, y0, x0, y1], [x1, y0, CX + w, y1]]:
		k.bx(DARK, q[0], q[1], SCREEN - 0.10, q[2], q[3], SCREEN + 0.05, 0.005)
	for i in range(1, 16):
		var x := lerpf(x0, x1, i / 16.0)
		var t := 0.030 if i % 4 == 0 else 0.010
		k.bx(DARK, x - t, y0, SCREEN - (0.075 if i % 4 == 0 else 0.032), x + t, y1, SCREEN - 0.006, 0.0, "tb")
	for i in range(1, 8):
		var y := lerpf(y0, y1, i / 8.0)
		var t := 0.024 if i == 4 else 0.009
		k.bx(DARK, x0, y - t, SCREEN - (0.070 if i == 4 else 0.028), x1, y + t, SCREEN - 0.008, 0.0, "ew")
	k.sol_box(-18.0, 0.0, SCREEN - 0.10, LAST, 6.0, SCREEN + 0.06)


## the way round: through a slit, behind the last two doorways, and out beside the paper. It is red as far as the painter got
static func _behind(z: Node3D, k: Cd, r: Dictionary) -> void:
	var w := wide(N - 1)
	var b := SCREEN + 0.05
	for q: Array in [[-18.0, 0.0, CX - w, 6.0], [CX + w, 0.0, LAST, 6.0], [CX - w, high(N - 1), CX + w, 6.0]]:
		k.bx(LIME, q[0], q[1], SCREEN - 0.04, q[2], q[3], b, 0.0, "nb")
	var n := from(5)
	var top := 2.86
	k.quad(RED, Vector3(LAST, 0, n), Vector3(-6.0, 0, n), Vector3(-6.0, top, n), Vector3(LAST, top, n), Vector3(0, 0, 1))
	k.sol_box(LAST - 0.05, 0.0, n - 0.10, -6.0, 3.0, n)
	k.quad(LIME, Vector3(LAST, top, n), Vector3(-6.0, top, n), Vector3(-6.0, top, b), Vector3(LAST, top, b), Vector3.DOWN)
	k.quad(LIME, Vector3(LAST, top, b), Vector3(-6.0, top, b), Vector3(-6.0, 6.0, b), Vector3(LAST, 6.0, b), Vector3(0, 0, 1))
	k.quad(RED, Vector3(LAST + 0.001, 0, GAP.y), Vector3(LAST + 0.001, 0, b), Vector3(LAST + 0.001, top, b), Vector3(LAST + 0.001, top, GAP.y), Vector3(1, 0, 0))
	# a few strokes went on behind the paper, and then the painter saw what stands there
	Sets.on(z, r, 1, func(L: float) -> void:
		var a := -L * 0.5 + (n + 21.6)
		var end := -L * 0.5 + (SCREEN + 21.6)
		k.skin(RED, a, end, 0.14, top, [], 0.004)
		var h := 0.14
		var i := 0
		while h < top - 0.01:      # (a broad brush: each stroke ends where the arm ended, and is ragged where it ran dry)
			var h1 := minf(h + 0.075 + 0.085 * fposmod(i * 0.7549 + 0.3, 1.0), top)
			var out := 0.05 + 0.75 * pow(fposmod(i * 0.6180 + 0.21, 1.0), 2.6)
			var up := 0.10 * out * sin(i * 1.7)
			var pl := PackedVector2Array([v2(end, h)])
			for g in 7:
				var t := g / 6.0
				pl.append(v2(end + out * (1.0 - 0.10 * pow(absf(t - 0.5) * 2.0, 2.0)) + 0.030 * sin(g * 4.1 + i * 2.3) * (0.4 + out), clampf(lerpf(h, h1, t) + up, 0.14, top)))
			pl.append(v2(end, h1))
			k.plate(RED, pl, 0.004 + 0.0003 * (i % 3))
			h = h1
			i += 1
	)
	z.thing({"id": "viz.divan.walls", "p": Vector3(-6.3, 1.6, SCREEN + 0.4), "kind": "look", "reach": 3.0})
