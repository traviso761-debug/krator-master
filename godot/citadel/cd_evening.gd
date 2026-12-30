extends RefCounted
## THE EVENING (2026-12-28): the back wall of the Talar is painted from the ledge to the gilt line: an orchard without leaves, hung with fruit, a burning line low down and lapis above it, and
## before it, at the ledge, people who wait, with their backs to whoever comes. It was done under the tenth Sultan, who was seven years old and to whom nobody came: from the yard one sees
## their caps over the topmost step. The people sat for it (tools/sitters.gd, tools/make_evening.py -> data/evening.json, data/art/tr_evening.webp); one of them has turned round.
## u runs along the wall to the right as one faces it: it is the world's -x.
const Cd := preload("res://citadel/cd_kit.gd")
const LIST := "res://citadel/data/evening.json"
const FOOT := 1.42                    # the ledge's upper edge
const TOP := 7.60
const NEAR := 0.58                    # what the two rows stand on, so that all their eyes are on the line where the sky begins
const FAR := 0.83
const SMALL := 0.86                   # the farther row
const HER := 8.0                     # where the one stands who has turned round
## each tree: where its foot is, which, mirrored or not, how much of it
const TREES := [[-28.1, 0, false, 1.0], [-24.3, 2, true, 1.0], [-20.6, 4, false, 0.96], [-10.2, 1, false, 1.0], [-6.0, 0, true, 0.98], [6.0, 2, false, 0.98], [10.1, 3, true, 1.0], [20.7, 1, true, 1.0], [24.3, 4, true, 1.02], [28.1, 2, false, 0.96]]
const FIELDS := [[-30.0, -18.5], [-12.0, -3.75], [3.75, 12.0], [18.5, 30.0]]
static var _data := {}
static var people := 0                # how many wait there (tests/citadel_words_test.gd)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func v3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string(LIST))
		people = (_data["near"] as Array).size() + (_data["far"] as Array).size()
	return _data


## the wall between the piers and beyond them: its plane at z, whoever looks at it stands to the north
static func wall(k: Cd, z: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), v3(0, 0, z)))
	for t: Array in TREES:
		for f: Array in FIELDS:
			if float(t[0]) > float(f[0]) and float(t[0]) < float(f[1]):
				tree(k, "tree%d" % int(t[1]), t[0], t[2], t[3], f[0], f[1])
	_row(k, data()["far"], FAR, SMALL, 2.0)
	_row(k, data()["near"], NEAR, 1.0, 0.0)
	k.pop()


## the front of a pier, a wheel's niche in the middle of it: a tree on either side of the niche, their crowns over it
static func pier(k: Cd, z: float, x0: float, x1: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), v3(0, 0, z)))
	tree(k, "side", -x1 + 0.62, false, 1.0, -x1, -x0)
	tree(k, "side", -x0 - 0.62, true, 1.0, -x1, -x0)
	k.pop()


## a tree on whatever wall the kit stands before: its foot at u, nothing of it beyond u0 and u1
static func tree(k: Cd, what: String, u: float, turned: bool, s: float, u0: float, u1: float) -> void:
	var T: Dictionary = data()["trees"][what]
	var way := -1.0 if turned else 1.0
	for l: Array in T["limbs"]:
		var run: Array = []
		for j in range(0, l.size(), 3):
			var q := v3(u + way * s * float(l[j]) * 0.001, FOOT + (float(l[j + 1]) * 0.001 - FOOT) * s, float(l[j + 2]) * 0.0001 * s)
			var there := q.x > u0 and q.x < u1 and q.y > FOOT
			if j > 0:
				var p := v3(u + way * s * float(l[j - 3]) * 0.001, FOOT + (float(l[j - 2]) * 0.001 - FOOT) * s, float(l[j - 1]) * 0.0001 * s)
				if there != (p.x > u0 and p.x < u1 and p.y > FOOT):      # (it goes over the edge here)
					var a := 0.0
					var b := 1.0
					for n in 12:
						var m := (a + b) * 0.5
						var g := p.lerp(q, m)
						if (g.x > u0 and g.x < u1 and g.y > FOOT) == there:
							b = m
						else:
							a = m
					run.append(p.lerp(q, b if there else a))
					if not there:
						_limb(k, run)
						run = []
			if there:
				run.append(q)
		_limb(k, run)
	var n2 := 0
	for f: Array in T["fruit"]:
		var x := u + way * s * float(f[0]) * 0.001
		var y := FOOT + (float(f[1]) * 0.001 - FOOT) * s
		var r := float(f[2]) * 0.001 * s
		n2 += 1
		if x < u0 + r + 0.02 or x > u1 - r - 0.02 or y < FOOT + 0.3:
			continue
		var turn := Basis(Vector3.RIGHT, PI * 0.5).scaled(Vector3.ONE * r)
		k.put(_fruit(k, (n2 * 7) % 5 < 2), Transform3D(Basis(Vector3.BACK, 0.35 * sin(n2 * 1.7)) * turn, v3(x, y, 0.0008)))


## a limb: a flat band along its line, as broad as it is there. The stronger lies on the weaker
static func _limb(k: Cd, run: Array) -> void:
	if run.size() < 2:
		return
	var b := k.buf("even.t")
	var base := b.v.size()
	var N := (k.xf.basis * Vector3.BACK).normalized()
	var l := 0.0
	for j in run.size():
		var p: Vector3 = run[j]
		var a: Vector3 = run[maxi(0, j - 1)]
		var c: Vector3 = run[mini(run.size() - 1, j + 1)]
		var d := v2(c.x - a.x, c.y - a.y).normalized()
		if j > 0:
			l += v2(p.x - a.x, p.y - a.y).length()
		var z := 0.0011 + 0.009 * p.z
		var t := v3(p.z * 5.0, 0.0, 1.0).normalized()
		for e: float in [-1.0, 1.0]:
			b.v.append(k.xf * v3(p.x - d.y * p.z * e, p.y + d.x * p.z * e, z))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(v2(e, l))
	for j in run.size() - 1:
		var i := base + j * 2
		for q: Array in [[i, i + 1, i + 3], [i, i + 3, i + 2]]:
			var cw := (b.v[q[1]] - b.v[q[0]]).cross(b.v[q[2]] - b.v[q[0]]).dot(N) < 0.0
			b.i.append_array(PackedInt32Array([q[0], q[1], q[2]] if cw else [q[0], q[2], q[1]]))


## a fruit, half out of the wall: raised in gesso and gilded, or lacquered (those that hang there still unripe, or over-ripe: nobody can tell)
static func _fruit(k: Cd, red: bool) -> String:
	var nm := "even_fruit_%d" % int(red)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("lq.#a8421c" if red else "gilt", PackedVector2Array([v2(1.0, 0.0), v2(0.97, 0.13), v2(0.86, 0.31), v2(0.62, 0.45), v2(0.30, 0.53), v2(0.0, 0.55)]), 12)
	p.ball("even.t", v3(0, 0.20, -0.86), 0.17, 6, 0.8)
	return nm


## a row of people: [where, which of them, mirrored]
static func _row(k: Cd, row: Array, foot: float, s: float, far: float) -> void:
	var P: Array = data()["people"]
	for q: Array in row:
		var p: Dictionary = P[int(q[1])]
		var uv: Array = p["uv"]
		var w := float(p["wide"]) * s
		var x := float(q[0]) + (-float(p["left"]) * s - w if bool(q[2]) else float(p["left"]) * s)
		var y1 := foot + float(p["high"]) * s
		var y0 := foot + float(p["low"]) * s
		var cut := clampf((FOOT + 0.001 - y0) / (y1 - y0), 0.0, 1.0)      # (what the ledge hides)
		y0 = lerpf(y0, y1, cut)
		var r := Rect2(float(uv[0]) + far, uv[1], uv[2], float(uv[3]) * (1.0 - cut))
		if bool(q[2]):
			r = Rect2(r.end.x, r.position.y, -r.size.x, r.size.y)
		for f: Array in FIELDS:
			if float(q[0]) > float(f[0]) and float(q[0]) < float(f[1]):
				var a := maxf(x, float(f[0]) + 0.002)
				var b := minf(x + w, float(f[1]) - 0.002)
				var ua := r.position.x + r.size.x * (a - x) / w
				var ub := r.position.x + r.size.x * (b - x) / w
				k.piece_of("even.p", v3(a, y0, 0.0042), v3(b, y0, 0.0042), v3(b, y1, 0.0042), v3(a, y1, 0.0042), Rect2(ua, r.position.y, ub - ua, r.size.y))
