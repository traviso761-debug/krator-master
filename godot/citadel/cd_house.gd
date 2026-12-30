extends RefCounted
## WHAT EIGHT HUNDRED YEARS HAVE LEFT ABOUT THE PLACE: the history of the Sultanate (LORE.md 6.13, "History"; PLAN.md, "The house of Kolariji") in things one comes upon.
## The Hall's own pieces are in cd_decree_house.gd. Nothing here is explained by anybody, and no note adds it up.
## The STONE OF THE OATH beside the great door: nine rounds in a ring, eight with an Order's sign, the ninth chiselled out and worn smooth by hands.
## The Lizardmen's STONE in the guard's yard, with its face to the wall. The TREE OF TONGUES in the Dome's servery, that sweats when there is poison in the house. The piece of
## painted WALL behind the silk in the ladies' gallery: what the Dome was like before the wedding. Open BOOKS. And a strip of black HAIR with nine knots, in five places.
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the strip of black hair
## a hand and a half of yak's hair, twisted, nine knots in it and the ends left loose, along `path` (some .33 m of it; points close enough together that it bends and does not break).
## `low`: nothing of it lies under this height (on a table)
static func hair(k: Cd, nm: String, path: PackedVector3Array, low := -INF) -> String:
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 22.0)
	var run := PackedFloat32Array([0.0])
	for i in range(1, path.size()):
		run.append(run[i - 1] + path[i].distance_to(path[i - 1]))
	var L := run[-1]
	var at := func(s: float) -> Vector3:
		for i in range(1, path.size()):
			if s <= run[i]:
				return path[i - 1].lerp(path[i], (s - run[i - 1]) / maxf(run[i] - run[i - 1], 1e-6))
		return path[-1]
	var n := 48
	var c := PackedVector3Array()
	var d := PackedVector3Array()
	var u := PackedVector3Array()
	for i in n + 1:
		c.append(at.call(L * 0.87 * i / n))
	for i in n + 1:
		d.append((c[mini(i + 1, n)] - c[maxi(i - 1, 0)]).normalized())
	u.append(d[0].cross(Vector3.RIGHT if absf(d[0].x) < 0.8 else Vector3.BACK).normalized())
	for i in range(1, n + 1):
		u.append((u[i - 1] - d[i] * u[i - 1].dot(d[i])).normalized())
	for s in 3:      # three strands, one about the other
		var line := PackedVector3Array()
		for i in n + 1:
			var a := TAU * (6.4 * i / n + s / 3.0)
			var q := c[i] + (u[i] * cos(a) + d[i].cross(u[i]) * sin(a)) * 0.0048
			line.append(Vector3(q.x, maxf(q.y, low + 0.003), q.z))
		p.tube("hair", line, 0.0045, 6)
	for j in 9:
		var i := int(round((0.05 + 0.112 * j) * n))
		p.push(Transform3D(Basis(Quaternion(Vector3.UP, d[i])), Vector3(c[i].x, maxf(c[i].y, low + 0.011), c[i].z)))
		p.ball("hair", Vector3.ZERO, 0.0148 + 0.0014 * sin(j * 2.1), 9, 0.82)
		p.pop()
	for i in 9:      # the ends
		var a := TAU * i / 9.0
		var o := u[n] * cos(a) + d[n].cross(u[n]) * sin(a)
		var e := c[n] + d[n] * L * (0.12 + 0.035 * sin(i * 2.3)) + o * 0.022
		var m := c[n].lerp(e, 0.5) + o * 0.009
		p.tube("hair", PackedVector3Array([c[n], Vector3(m.x, maxf(m.y, low + 0.002), m.z), Vector3(e.x, maxf(e.y, low + 0.001), e.z)]), [0.0034, 0.0024, 0.0008], 4)
	return nm


## ... hanging down from the origin
static func hangs(k: Cd) -> String:
	var l := PackedVector3Array()
	for i in 17:
		var t := i / 16.0
		l.append(Vector3(0.008 * sin(t * 5.0), -0.33 * t, 0.005 * sin(t * 8.0)))
	return hair(k, "hair_hangs", l)


## ... blown out along +z, where a wind comes from
static func blown(k: Cd) -> String:
	var l := PackedVector3Array()
	for i in 25:
		var t := i / 24.0
		l.append(Vector3(0.020 * sin(t * 7.0) * t, -0.29 * t, 0.15 * pow(t, 1.5) + 0.012 * sin(t * 9.0) * t))      # (hair and nine knots: the wind that carries silk only leans on it)
	return hair(k, "hair_blown", l)


## ... tied round the head of a small prayer wheel (cd_z_temple.gd _drums) and down its side
static func over(k: Cd) -> String:
	var l := PackedVector3Array()
	var way := [Vector3(0.034, 0.662, 0.0), Vector3(0.095, 0.644, 0.004), Vector3(0.146, 0.634, 0.008), Vector3(0.172, 0.618, 0.010), Vector3(0.1805, 0.580, 0.012), Vector3(0.1815, 0.500, 0.010), Vector3(0.1800, 0.400, 0.016)]
	for i in way.size() - 1:
		for j in 5:
			l.append((way[i] as Vector3).cubic_interpolate(way[i + 1], way[maxi(i - 1, 0)], way[mini(i + 2, way.size() - 1)], j / 5.0))
	l.append(way[-1])
	var nm := hair(k, "hair_over", l)
	var loop := PackedVector3Array()
	for e in 19:
		loop.append(Vector3(cos(TAU * e / 18.0) * 0.034, 0.662 + 0.004 * sin(e * 0.7), sin(TAU * e / 18.0) * 0.034))
	(k.parts[nm] as Cd).tube("hair", loop, 0.0066, 6)
	return nm


## ... down over a shoulder that widens: `way` is what lies under it, [from the middle, up] in metres from the neck down
static func down(k: Cd, way: Array) -> String:
	var l := PackedVector3Array()
	var n := 24
	var run := 0.0
	for i in way.size() - 1:
		run += (way[i] as Vector2).distance_to(way[i + 1])
	for i in n + 1:
		var s := minf(0.36, run) * i / n
		var j := 0
		while j < way.size() - 2 and s > (way[j] as Vector2).distance_to(way[j + 1]):
			s -= (way[j] as Vector2).distance_to(way[j + 1])
			j += 1
		var a: Vector2 = way[j]
		var b: Vector2 = way[j + 1]
		var d := (b - a).normalized()
		var q := a + d * s + Vector2(-d.y, d.x) * 0.012
		l.append(Vector3(0.014 * sin(i * 0.30), q.y, q.x))
	return hair(k, "hair_down_%d" % int((way[0] as Vector2).x * 1000.0), l)


## ... laid round the foot of something, r from the middle of it, on what is level at y 0
static func laid(k: Cd, r: float) -> String:
	var l := PackedVector3Array()
	for i in 25:
		var a := 0.33 / r * (i / 24.0 - 0.5)
		var q := r + 0.010 * sin(i * 0.6) + 0.03 * pow(absf(i / 12.0 - 1.0), 3.0)
		l.append(Vector3(sin(a) * q, 0.006, cos(a) * q))
	return hair(k, "hair_laid_%d" % int(r * 1000.0), l, 0.0)


# ------------------------------------------------------------------ the stone of the oath
const OATH_W := 0.66       # half its breadth at the foot
const OATH_H := 2.30
const OATH_D := 0.30
const ROUND := Vector2(0.0, 1.50)      # the middle of the ring, and
const WAY := 0.405                     # how far from it the rounds stand
const NINTH := 4                       # which of them has been taken out: the one lowest on the right hand, where a hand comes to it by itself


## where round j is, in the stone's own frame
static func round_at(j: int) -> Vector2:
	return ROUND + v2(sin(TAU * j / 9.0), cos(TAU * j / 9.0)) * WAY


## its back at z 0, its foot at y 0; it looks along +z
static func oath(k: Cd) -> String:
	if k.has_part("oath_stone"):
		return "oath_stone"
	var p := k.piece("oath_stone", 200.0)
	var D := OATH_D
	# the slab: split, not sawn; its head is as it came out of the hill
	var face := PackedVector2Array()
	for j in 15:
		var t := j / 14.0
		face.append(v2(OATH_W - 0.045 * t + 0.007 * sin(t * 13.0) + 0.004 * sin(t * 31.0), 0.20 + (OATH_H - 0.42) * t))
	for j in 15:
		var a := PI * (j + 0.5) / 15.0
		face.append(v2(cos(a) * (OATH_W - 0.047) * (0.99 + 0.012 * sin(j * 2.7)), OATH_H - 0.22 + sin(a) * 0.235 * (1.0 + 0.10 * sin(j * 1.9))))
	for j in 15:
		var t := 1.0 - j / 14.0
		face.append(v2(-(OATH_W - 0.045 * t + 0.008 * sin(t * 11.0 + 1.0) + 0.004 * sin(t * 27.0)), 0.20 + (OATH_H - 0.42) * t))
	var R := 0.122
	var rounds: Array = []
	for j in 9:
		rounds.append(Cd.moved(Cd.ring(30, R if j != NINTH else R + 0.006), round_at(j)))
	for q: PackedVector2Array in Rooms.cut(face, rounds):
		p.plate("oath", q, D)
	# (its edges are hollowed all round: eight hundred years of sleeves)
	var out := Cd.scaled(Cd.moved(face, v2(0, -1.25)), 1.028)
	out = Cd.moved(out, v2(0, 1.25))
	for j in face.size():
		var i := (j + 1) % face.size()
		var a := face[j]
		var b := face[i]
		var a1 := v2(out[j].x, maxf(out[j].y, 0.20))
		var b1 := v2(out[i].x, maxf(out[i].y, 0.20))
		var d := (b - a).normalized()
		var N := Vector3(d.y, -d.x, 0.0)
		p.quad("oath", Vector3(a1.x, a1.y, D - 0.030), Vector3(b1.x, b1.y, D - 0.030), Vector3(b.x, b.y, D), Vector3(a.x, a.y, D), (N + Vector3(0, 0, 0.8)).normalized())
		p.quad("oath", Vector3(a1.x, a1.y, 0.0), Vector3(b1.x, b1.y, 0.0), Vector3(b1.x, b1.y, D - 0.030), Vector3(a1.x, a1.y, D - 0.030), N)
	# the ring the rounds lie in: lines cut into the stone
	for r: float in [0.560, 0.545, 0.252, 0.240]:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(ROUND.x, ROUND.y, D + 0.0012)))
		p.band("old.k", Cd.ring(72, r + 0.0045), Cd.ring(72, r), 0.0, true)
		p.pop()
	for j in 9:
		var c := round_at(j)
		p.push(Transform3D(Basis.IDENTITY, Vector3(c.x, c.y, D)))
		if j != NINTH:
			# a shallow dish, and the sign of the Order in it, left standing when the ground was taken away
			p.lathe_z("oath.d", Vector3(0, 0, -0.018), R, 0.002, 30)
			for i in 30:
				var a0 := TAU * i / 30.0
				var a1 := TAU * (i + 1) / 30.0
				var am := (a0 + a1) * 0.5
				p.quad("oath.d", Vector3(cos(a0) * R, sin(a0) * R, -0.018), Vector3(cos(a1) * R, sin(a1) * R, -0.018), Vector3(cos(a1) * R, sin(a1) * R, 0.0), Vector3(cos(a0) * R, sin(a0) * R, 0.0), Vector3(-cos(am), -sin(am), 0.0))
			p.put_flat(Craft.sign_of(k, j if j < NINTH else j - 1, "oath", 0.100, 0.015, "oath"), Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.016)), k)
		else:
			# the ninth: taken out with a chisel, and after that rubbed by every hand that has gone by. As smooth as the inside of a bowl, and round it the stone is bright too
			var prof := PackedVector2Array()
			for i in 11:
				var t := i / 10.0
				prof.append(v2((R + 0.007) * (1.0 - t), -0.052 * sin(t * PI * 0.5)))
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
			p.lathe("oath.w", prof, 36, 0.0, TAU, true)
			p.pop()
			# (what the chisel has left of its edge: here and there a bite out of the rim, toward the stone's foot, where it was held)
			for q: Array in [[-2.36, 0.034, 0.012], [-1.98, 0.052, 0.017], [-1.21, 0.040, 0.013], [2.71, 0.036, 0.011]]:
				var a: float = q[0]
				var l := PackedVector2Array()
				for i in 9:
					var t := i / 8.0
					var e := a + (t - 0.5) * float(q[1]) / R * 2.0
					l.append(v2(cos(e), sin(e)) * (R + 0.004 + float(q[2]) * sin(PI * t) * (0.8 + 0.2 * sin(i * 3.1))))
				for i in range(8, -1, -1):
					var e := a + (i / 8.0 - 0.5) * float(q[1]) / R * 2.0
					l.append(v2(cos(e), sin(e)) * (R + 0.0035))
				p.plate("oath.w", l, 0.0010)
		p.pop()
	# what was sworn: three lines under the ring, cut by somebody who had never been told that stone is hard
	for q: Array in [["ancestral", 0.745], ["chasm", 0.585], ["xanadu", 0.425]]:
		var L := minf(Cd.song_long(q[0], 0.105), 1.08)
		p.song("ink.a", q[0], -L * 0.5, q[1], 0.105, D + 0.0014, L)
	# what it stands on: a step of black stone, much younger
	p.bx("noir", -OATH_W - 0.13, 0.0, 0.0, OATH_W + 0.13, 0.20, D + 0.13, 0.012, "bn")
	p.bx("gilt.2", -OATH_W - 0.132, 0.150, 0.0, OATH_W + 0.132, 0.158, D + 0.132, 0.0, "bnt")
	p.sol_box(-OATH_W - 0.13, 0.0, 0.0, OATH_W + 0.13, 0.20, D + 0.13)
	p.sol_box(-OATH_W, 0.20, 0.0, OATH_W, OATH_H, D)
	return "oath_stone"


# ------------------------------------------------------------------ the Lizardmen's stone
## two tonnes, and the face of it (it looks along -z, at the wall): a line of writing that begins in the middle and winds out in rings. A frieze of seven rolled threads runs over its
## head and one over its foot, on the back that one sees and round its sides, and in every frieze one of the seven is wound the wrong way. Between them it is only dressed: the adze has gone over
## it row by row. A corner of its head is gone. Its back at z 0; it stands on two sleepers
const LIZ_W := 0.56
const LIZ_D := 0.46
const LIZ_H := 1.62
const LIZ_Y := 0.10
static func lizard(k: Cd) -> String:
	if k.has_part("lizard_stone"):
		return "lizard_stone"
	var p := k.piece("lizard_stone", 90.0)
	var W := LIZ_W
	var D := LIZ_D
	var Y := LIZ_Y
	var H := LIZ_H
	for x: float in [-0.36, 0.36]:
		p.bx("tarr", x - 0.09, 0.0, -D + 0.05, x + 0.09, Y + 0.02, -0.05, 0.012, "b")
	# once round it, on every height: along the back from right to left, and so on (s: how far along, 0 to 1 on each side; the corners are rolled)
	var around: Array = []
	for i in 29:
		around.append([v2(lerpf(W - 0.05, -W + 0.05, i / 28.0), 0.0), v2(0, 1)])
	for i in range(1, 5):
		var a := PI * 0.5 + PI * 0.5 * i / 5.0
		around.append([v2(-W + 0.05, -0.05) + v2(cos(a), sin(a)) * 0.05, v2(cos(a), sin(a))])
	for i in 9:
		around.append([v2(-W, lerpf(-0.05, -D + 0.05, i / 8.0)), v2(-1, 0)])
	for i in range(1, 5):
		var a := PI + PI * 0.5 * i / 5.0
		around.append([v2(-W + 0.05, -D + 0.05) + v2(cos(a), sin(a)) * 0.05, v2(cos(a), sin(a))])
	for i in 9:
		around.append([v2(lerpf(-W + 0.05, W - 0.05, i / 8.0), -D), v2(0, -1)])
	for i in range(1, 5):
		var a := PI * 1.5 + PI * 0.5 * i / 5.0
		around.append([v2(W - 0.05, -D + 0.05) + v2(cos(a), sin(a)) * 0.05, v2(cos(a), sin(a))])
	for i in 9:
		around.append([v2(W, lerpf(-D + 0.05, -0.05, i / 8.0)), v2(1, 0)])
	for i in range(1, 5):
		var a := PI * 0.5 * i / 5.0
		around.append([v2(W - 0.05, -0.05) + v2(cos(a), sin(a)) * 0.05, v2(cos(a), sin(a))])
	around.append(around[0])
	# how far the stone stands back there: the dressed ground lies a finger deeper than the friezes, and in it every blow of the adze has left a dish
	var deep := func(y: float, along: float, face: float) -> float:
		var calm := maxf(smoothstep(0.335, 0.300, y), smoothstep(H - 0.375, H - 0.340, y))
		var row := floorf(y / 0.062)
		var u := fposmod(along / 0.17 + 0.37 * row + 0.21 * sin(row * 5.3), 1.0) * 2.0 - 1.0
		var v := fposmod(y / 0.062, 1.0) * 2.0 - 1.0
		var cut := 0.016 + 0.010 * (1.0 - u * u) * (1.0 - v * v)
		var wave := 0.006 * sin(along * 5.1 + 1.7 * sin(y * 3.3)) + 0.004 * sin(y * 9.7 + along * 3.0)
		return (cut + wave) * (1.0 - calm) * (0.25 if face < 0.0 else 1.0) + 0.0015 * sin(along * 37.0 + y * 51.0)
	var rows: Array = []
	var n := 92
	for i in n + 1:
		var y := H * i / n
		var ring := PackedVector3Array()
		var along := 0.0
		for q in around.size():
			var c: Vector2 = around[q][0]
			var d: Vector2 = around[q][1]
			if q > 0:
				along += c.distance_to(around[q - 1][0])
			var at := along if q < around.size() - 1 else 0.0
			var r: float = deep.call(y, at, d.y)
			# it leans in a little toward its head, and the edge of the head is rolled over
			var lean := 1.0 - 0.055 * pow(float(i) / n, 1.4)
			var top := H - 0.06
			var roll := 0.0 if y < top else 0.06 * (1.0 - sqrt(maxf(0.0, 1.0 - pow((y - top) / 0.06, 2.0))))
			var v := (c - d * (r + roll) - v2(0, -D * 0.5)) * v2(lean, 1.0) + v2(0, -D * 0.5)
			# the corner that is gone: everything beyond a plane that slopes down to the right (as one sees it from the back) has been struck off
			var yy := y
			var over := (v.x - 0.18) * 0.74 + (y - (H - 0.02)) * 0.67 + 0.018 * sin(v.x * 23.0) + 0.02 * sin(v.y * 17.0 + 1.0)
			if over > 0.0:
				v.x -= over * 0.74
				yy -= over * 0.67
			ring.append(Vector3(v.x, Y + yy, v.y))
		rows.append(ring)
	# ... and its head, drawn together toward the middle
	var last: PackedVector3Array = rows[n]
	for t: float in [0.35, 0.72, 1.0]:
		var ring := PackedVector3Array()
		for q in last.size():
			var a := last[q]
			ring.append(Vector3(lerpf(a.x, -0.04, t), lerpf(a.y, Y + H - 0.030, minf(1.0, t * 1.2)) + 0.004 * sin(q * 2.1) * (1.0 - t), lerpf(a.z, -D * 0.5, t)))
		rows.append(ring)
	p.sheet("liz", rows, true, -1.0)
	p.flat("liz", Cd.rect2(-W + 0.03, -D + 0.03, W - 0.03, -0.03), Y + 0.001, false)
	var spiral := func(c: Vector2, r: float, turns: float, way: float, wide: float, up: float) -> void:      # (in the frame's own x and y)
		var line := PackedVector3Array()
		var fat := []
		var m := int(20 * turns)
		for i in m + 1:
			var t := float(i) / m
			var a := way * TAU * turns * t + 0.8
			line.append(Vector3(c.x + cos(a) * r * t, c.y + sin(a) * r * t, up))
			fat.append(wide * (0.55 + 0.45 * sin(PI * minf(1.0, 0.15 + t))))
		p.tube("liz.r", line, fat, 6)
	# the friezes: two cords, and between them the seven. [frame, half its length, the spirals' reach, which one is wrong]
	for q: Array in [[Transform3D(Basis.IDENTITY, Vector3(0, Y, -0.001)), W - 0.05, 0.066, [4, 2]], [Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-W + 0.004, Y, -D * 0.5)), D * 0.5 - 0.05, 0.030, [1, 5]],
			[Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(W - 0.004, Y, -D * 0.5)), D * 0.5 - 0.05, 0.030, [5, 3]]]:
		p.push(q[0])
		for b in 2:
			var y0 := 0.065 if b == 0 else H - 0.315
			for e: float in [0.0, 0.215]:
				if b == 1 and e > 0.0:
					p.tube("liz.r", PackedVector3Array([Vector3(-float(q[1]) * 0.96, y0 + e, -0.012 if q[2] > 0.05 else -0.020), Vector3(0.12 if q[2] > 0.05 else float(q[1]) * 0.2, y0 + e, -0.012 if q[2] > 0.05 else -0.020)]), 0.012, 6, true)
				else:
					p.tube("liz.r", PackedVector3Array([Vector3(-float(q[1]), y0 + e, 0.0 if b == 0 else -0.010), Vector3(float(q[1]), y0 + e, 0.0 if b == 0 else -0.010)]), 0.012, 6, true)
			for j in 7:
				var x := lerpf(-float(q[1]) + float(q[2]) * 1.05, float(q[1]) - float(q[2]) * 1.05, j / 6.0)
				if b == 1 and x > 0.20:      # (two went with the corner, and of a third there is half)
					continue
				spiral.call(v2(x, y0 + 0.107), q[2], 2.6 if q[2] > 0.05 else 1.9, -1.0 if j == int(q[3][b]) else 1.0, 0.0098 if q[2] > 0.05 else 0.0066, 0.002 if b == 0 else -0.008)
		p.pop()
	# the face
	p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, Y + 0.80, -D + 0.004)))
	spiral.call(v2(0.0, 0.0), 0.46, 6.0, 1.0, 0.012, 0.002)
	for i in 74:      # the words: strokes that stand on the line, some long and some short, one now and then with a dot by it
		var t := sqrt((i + 6.0) / 80.0)
		var a := TAU * 6.0 * t + 0.8
		var d := v2(cos(a), sin(a))
		var r := 0.46 * t
		var l := 0.020 + 0.013 * absf(sin(i * 2.6))
		var g := v2(-d.y, d.x) * 0.010 * sin(i * 1.7)
		p.tube("liz.r", PackedVector3Array([Vector3(d.x * r, d.y * r, 0.003), Vector3(d.x * (r + l) + g.x, d.y * (r + l) + g.y, 0.003)]), [0.0066, 0.0050], 5, true)
		if i % 5 == 2:
			p.ball("liz.r", Vector3(d.x * (r + 0.040), d.y * (r + 0.040), 0.002), 0.0070, 7)
	p.pop()
	p.sol_box(-W, 0.0, -D, W, Y + H, 0.0)
	return "lizard_stone"


## what it has left on the paving: two scratches, half a circle each, round where it stands (in its own frame, on y 0). One of them goes in under the wall
static func scratches(k: Cd) -> String:
	if k.has_part("lizard_scratch"):
		return "lizard_scratch"
	var p := k.piece("lizard_scratch", 40.0)
	var c := v2(0.0, -LIZ_D * 0.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for q: Array in [[0.485, 0.10, 0.96], [0.485, PI + 0.12, 0.72]]:      # (a hundred hairs of a scratch in a band as wide as the foot of the stone, no two of them equally long)
		for i in 96:
			var r: float = float(q[0]) + rng.randfn(0.0, 0.017)
			var from: float = float(q[1]) + rng.randf() * (PI * float(q[2]) - 0.16)
			var to := minf(from + rng.randf_range(0.10, 0.85), float(q[1]) + PI * float(q[2]))
			var w := rng.randf_range(0.0010, 0.0026)
			var n := maxi(2, ceili((to - from) / 0.07))
			for j in n:
				var a0 := lerpf(from, to, float(j) / n)
				var a1 := lerpf(from, to, (j + 1.0) / n)
				var w0 := w * (0.25 if j == 0 else 1.0)
				var w1 := w * (0.25 if j == n - 1 else 1.0)
				var d0 := v2(cos(a0), sin(a0))
				var d1 := v2(cos(a1), sin(a1))
				p.flat("liz.s" if i % 3 != 0 else "liz.t", PackedVector2Array([c + d0 * (r - w0), c + d1 * (r - w1), c + d1 * (r + w1), c + d0 * (r + w0)]), 0.0016 + 0.0002 * (i % 4), true)
	return "lizard_scratch"


# ------------------------------------------------------------------ the tree of tongues
const TONGUES := [4, 7, 9, 10, 10]      # forty of them, in five tiers from the head down
## gilt silver, two spans high; from every twig hangs a tooth of stone, of a fish that nobody has seen
static func tongues(k: Cd) -> String:
	if k.has_part("tongue_tree"):
		return "tongue_tree"
	var p := k.piece("tongue_tree", 26.0)
	p.lathe("goldn", PackedVector2Array([v2(0.0, 0.0), v2(0.108, 0.0), v2(0.110, 0.008), v2(0.100, 0.014), v2(0.094, 0.022), v2(0.070, 0.030), v2(0.036, 0.046), v2(0.020, 0.070), v2(0.026, 0.080), v2(0.017, 0.092), v2(0.0, 0.092)]), 28)
	for i in 14:      # lobes on its foot
		var a := TAU * i / 14.0
		p.ball("goldn", Vector3(cos(a) * 0.082, 0.024, sin(a) * 0.082), 0.0125, 8, 0.7)
	var stem := PackedVector3Array()
	for i in 15:
		var t := i / 14.0
		stem.append(Vector3(0.008 * sin(t * 6.0), 0.085 + 0.375 * t, 0.007 * cos(t * 5.0) - 0.007))
	p.tube("goldn", stem, [0.0125, 0.0120, 0.0115, 0.0110, 0.0105, 0.0100, 0.0095, 0.0088, 0.0080, 0.0072, 0.0064, 0.0056, 0.0048, 0.0040, 0.0030], 9)
	var n := 0
	for tier in 5:
		var y := 0.425 - 0.069 * tier
		var r := 0.060 + 0.026 * tier
		var many: int = TONGUES[tier]
		for i in many:
			var a := TAU * (i + 0.5 * (tier % 2)) / many + 0.11 * sin(n * 1.9)
			var d := Vector3(cos(a), 0, sin(a))
			var rr := r * (1.0 + 0.07 * sin(n * 2.7))
			var up := 0.026 + 0.007 * sin(n * 1.3)
			var s := Vector3(0.008 * sin((y - 0.085) / 0.375 * 6.0), y, 0.007 * cos((y - 0.085) / 0.375 * 5.0) - 0.007)
			p.tube("goldn", PackedVector3Array([s, s + d * rr * 0.35 + Vector3(0, up * 0.75, 0), s + d * rr * 0.72 + Vector3(0, up, 0), s + d * rr * 0.96 + Vector3(0, up * 0.55, 0), s + d * rr + Vector3(0, up * 0.05, 0)]), [0.0040, 0.0034, 0.0029, 0.0023, 0.0016], 6)
			if n % 3 == 0:      # a leaf at the bend
				var c := s + d * rr * 0.72 + Vector3(0, up + 0.002, 0)
				var w := Vector3(-d.z, 0, d.x) * 0.0075
				p.quad("goldn", c - w, c + w, c + d * 0.020 + Vector3(0, 0.012, 0) + w * 0.12, c + d * 0.020 + Vector3(0, 0.012, 0) - w * 0.12, Vector3(0, 1, 0))
				p.quad("goldn", c - w, c + w, c + d * 0.020 + Vector3(0, 0.012, 0) + w * 0.12, c + d * 0.020 + Vector3(0, 0.012, 0) - w * 0.12, Vector3(0, -1, 0))
			var L := 0.031 + 0.011 * absf(sin(n * 2.2))
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a + 0.5 * sin(n * 3.1)), s + d * rr + Vector3(0, up * 0.05 - 0.003, 0)))
			_tooth(p, L, L * 0.40)
			p.pop()
			n += 1
	return "tongue_tree"


## a shark's tooth, hung by its root: flat, three-cornered, a ridge down the middle of either side
static func _tooth(p: Cd, L: float, w: float) -> void:
	var t := L * 0.13
	p.lathe("goldn", PackedVector2Array([v2(0.0, 0.002), v2(w * 0.34, 0.0), v2(w * 0.40, -L * 0.10), v2(w * 0.30, -L * 0.15)]), 8)      # the cap it hangs by
	var y0 := -L * 0.08
	var edge := [v2(-w, y0 - L * 0.06), v2(-w * 0.72, y0 - L * 0.34), v2(-w * 0.36, y0 - L * 0.68), v2(0.0, y0 - L), v2(w * 0.36, y0 - L * 0.68), v2(w * 0.72, y0 - L * 0.34), v2(w, y0 - L * 0.06), v2(0.0, y0 + L * 0.04)]
	for s: float in [-1.0, 1.0]:
		for i in 8:
			var a: Vector2 = edge[i]
			var b: Vector2 = edge[(i + 1) % 8]
			var m := v2(0.0, y0 - L * 0.34)
			var A := Vector3(a.x, a.y, 0.0)
			var B := Vector3(b.x, b.y, 0.0)
			var M := Vector3(m.x, m.y, s * t)
			var N := (B - A).cross(M - A).normalized()
			if N.z * s < 0.0:
				N = -N
			p.face("gz.#5a5c5e" if i < 6 else "cu.#3a342e", PackedVector3Array([A, B, M]), N)


# ------------------------------------------------------------------ the wall behind the silk
## in a wall's frame: in the corner at `x` the silk has come off its batten, `way` the side the wall goes on to (1: to the right), and somebody has turned its corner back and put a hairpin
## through it, so that it can be seen from the cushions. Beneath it the old lime, blue, with red flowers
static func behind(k: Cd, x: float, way: float, y0: float, silk: String) -> void:
	var W := 1.22
	var H := 1.92
	var z := 0.006
	var line := PackedVector2Array()      # where the silk still holds: from high in the corner down to the batten
	for i in 21:
		var t := i / 20.0
		line.append(v2(x + way * (W * t + 0.035 * sin(PI * t)), y0 + H * (1.0 - t) + 0.02 * sin(PI * t)))
	var hole := PackedVector2Array([v2(x, y0)])
	hole.append_array(line)
	k.plate("dome.old", hole, z)
	for i in 9:      # the nails that held it are still there
		k.lathe_z("iron", Vector3(x + way * (0.09 + 0.125 * i), y0 + 0.020, z), 0.0055, 0.005, 7)
	for i in 14:
		k.lathe_z("iron", Vector3(x + way * 0.022, y0 + 0.10 + 0.125 * i, z), 0.0055, 0.005, 7)
	# the corner that has been turned back, its lining to the room: it hangs between the edge it is folded over and the pin
	var pin := v2(x + way * 1.60, y0 + 1.15)
	var rows: Array = []
	for i in 21:
		var t := i / 20.0
		var a := line[i]
		var row := PackedVector3Array()
		for j in 15:
			var u := j / 14.0
			var q := a.lerp(pin, u * 0.985)
			var sag := lerpf(0.17, 0.02, t) * sin(PI * u)
			var fold := (0.5 + 0.5 * sin(t * 24.0 + 0.6)) * sin(PI * minf(1.0, u * 1.25)) * 0.013
			row.append(Vector3(q.x - way * 0.012 * sin(PI * minf(1.0, u * 9.0)), q.y - sag, z + 0.004 + 0.020 * sin(PI * minf(1.0, u * 4.0)) + fold + 0.026 * u))
		rows.append(row)
	k.sheet("mu.#8f8266", rows, false, way, true)
	k.tube(silk, _on3(line, z + 0.007), 0.006, 6)
	k.tube("silv", PackedVector3Array([Vector3(pin.x - way * 0.075, pin.y + 0.030, z + 0.012), Vector3(pin.x - way * 0.010, pin.y + 0.006, z + 0.050), Vector3(pin.x + way * 0.060, pin.y - 0.020, z + 0.024)]), 0.0022, 6, true)
	k.ball("silv", Vector3(pin.x + way * 0.066, pin.y - 0.022, z + 0.023), 0.0075, 10)
	k.ball("mb.wh", Vector3(pin.x + way * 0.076, pin.y - 0.026, z + 0.023), 0.0058, 10)


static func _on3(line: PackedVector2Array, z: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q in line:
		out.append(Vector3(q.x, q.y, z))
	return out


# ------------------------------------------------------------------ open books
## a book lying open, w by h either leaf, its spine along z, its foot at +z: `fat` = how thick the leaves lie on the left and on the right
## (`blot`: what has been gone over with ink on the right leaf, in shares of it from its spine and its head)
static func book(k: Cd, nm: String, w: float, h: float, fat: Vector2, keys: Array, cover: String, blot := Rect2()) -> String:
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 34.0)
	p.bx(cover, -w - 0.014, 0.0, -h * 0.5 - 0.012, w + 0.014, 0.006, h * 0.5 + 0.012, 0.002)
	for s: float in [-1.0, 1.0]:
		var thick := fat.x if s < 0.0 else fat.y
		var top := func(t: float) -> float: return 0.006 + thick * (0.55 + 0.45 * sin(PI * pow(t, 0.5))) * (1.0 - 0.35 * t)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var C := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			A.append(Vector3(s * w * t, top.call(t), h * 0.5))
			B.append(Vector3(s * w * t, top.call(t), -h * 0.5))
			C.append(Vector3(s * w * t, 0.006, h * 0.5))
		for i in 12:
			var u0 := i / 12.0
			var u1 := (i + 1) / 12.0
			var q := [A[i], A[i + 1], B[i + 1], B[i]]
			var r := Rect2(u0, 0.0, u1 - u0, 1.0)
			if s < 0.0:      # (a picture runs from left to right: the left leaf from its outer edge)
				q = [A[i + 1], A[i], B[i], B[i + 1]]
				r = Rect2(1.0 - u1, 0.0, u1 - u0, 1.0)
			p.piece_of(keys[0] if s < 0.0 else keys[1], q[0], q[1], q[2], q[3], r)
		for i in 12:
			p.quad("pp.wh", C[i], C[i + 1], A[i + 1], A[i], Vector3.BACK)
			p.quad("pp.wh", Vector3(C[i].x, C[i].y, -h * 0.5), Vector3(C[i + 1].x, C[i].y, -h * 0.5), B[i + 1], B[i], Vector3.FORWARD)
		p.quad("pp.wh", C[12], Vector3(C[12].x, C[12].y, -h * 0.5), B[12], A[12], Vector3(s, 0, 0))
		if s > 0.0 and blot.size.x > 0.0:
			for i in 16:
				var t0 := blot.position.x + blot.size.x * i / 16.0
				var t1 := blot.position.x + blot.size.x * (i + 1) / 16.0
				var e := 0.12 * blot.size.y * sin(i * 2.3)
				var z0 := h * (blot.position.y - 0.5 + e)
				var z1 := h * (blot.position.y - 0.5 + blot.size.y * (1.0 + 0.10 * sin(i * 1.7)))
				p.quad("inkf", Vector3(w * t0, float(top.call(t0)) + 0.0005, z1), Vector3(w * t1, float(top.call(t1)) + 0.0005, z1), Vector3(w * t1, float(top.call(t1)) + 0.0005, z0), Vector3(w * t0, float(top.call(t0)) + 0.0005, z0), Vector3.UP)
	return nm


## a desk to stand at, with a book on it. Whoever reads looks along -z
static func desk(k: Cd, nm: String, wood: String, book_: String) -> String:
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.bx(wood, -0.24, 0.0, -0.17, 0.24, 0.05, 0.17, 0.010, "b")
	p.bx(wood, -0.20, 0.05, -0.13, 0.20, 0.09, 0.13, 0.010, "b")
	for s: float in [-1.0, 1.0]:
		p.bx(wood, s * 0.115 - 0.028, 0.09, -0.045, s * 0.115 + 0.028, 0.92, 0.045, 0.006, "tb")
	p.bx(wood, -0.10, 0.36, -0.018, 0.10, 0.42, 0.018, 0.004)
	p.bx(wood, -0.10, 0.74, -0.018, 0.10, 0.80, 0.018, 0.004)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.40), Vector3(0, 0.985, 0)))
	p.bx(wood, -0.33, -0.030, -0.23, 0.33, 0.0, 0.23, 0.006)
	p.bx(wood, -0.33, 0.0, 0.205, 0.33, 0.028, 0.230, 0.005)
	p.put_flat(book_, Transform3D(Basis.IDENTITY, Vector3(0, 0.001, -0.012)), k)
	p.pop()
	p.sol_box(-0.33, 0.0, -0.22, 0.33, 1.08, 0.22)
	return nm
