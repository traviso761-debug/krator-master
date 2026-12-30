extends RefCounted
## WHAT THE PALACE STANDS ON. The terrace is older than the family: walls of dark stones with six, eight, eleven corners, no two alike, ground against one
## another until they fitted and laid without a grain of mortar. Nobody knows who did it, and the palace's own masons do not like to be asked. It breaks off at
## the height of a raised arm, and from there on it is lime and brick, on squat columns. All the household's rooms are made out of these four things:
##   lay(k, L, H, seed, holes, o)     the old stones, in a wall's frame (x along it, y up, +z out)
##   wall(z, a, b, c, top, ops, o)    a whole wall: stones, lime over them, what is cut through it, its lamps and its colliders
##   column(k, h) / vaults(...)       a squat column with a stepped head; shallow brick vaults over a grid of them, each a piece of one ball
##   embrasure(k, ...)                a window two metres deep, wider within

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const WARM := Color(1.0, 0.77, 0.50)
const STONES := ["old.a", "old.b", "old.c", "old.a", "old.b"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the stones
## a course is a row of blocks whose tops do not agree; the next one is cut to stand on whatever it finds. So most stones have a corner or two too many,
## and those corners hold the wall together. o: keys, big (the lowest course's height), deep, ragged (its top breaks off: true), least, hand (it stands in a
## passage: the course that hands go along is dark and smooth)
static func lay(k: Cd, L: float, H: float, seed_: int, holes := [], o := {}) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var keys: Array = o.get("keys", STONES)
	var deep: float = o.get("deep", 0.050)
	var ragged: bool = o.get("ragged", true)
	if o.get("back", false):      # (a wall of nothing else: there is no lime behind it to be seen between the stones)
		k.skin("void", 0.0, L, 0.0, H - 0.01, [], 0.002)
	var h: float = o.get("big", 0.80)
	var foot := PackedVector2Array([v2(0, 0), v2(L, 0)])      # what the next course has to stand on
	var y := 0.0
	var dark := foot
	while y < H - 0.12:
		var last := y + h * 1.42 > H
		var hh := H - y if last else h
		var xs: Array = [[0.0, 0.0]]
		var x := 0.0
		while true:
			var w := rng.randf_range(0.80, 1.85) * maxf(hh, 0.42)
			for g in 4:      # (never a joint over a joint)
				var near := false
				for p in foot:
					if absf(p.x - (x + w)) < 0.13:
						near = true
				if not near:
					break
				w += 0.11
			if L - (x + w) < 0.62 * maxf(hh, 0.42):
				break
			x += w
			xs.append([x, rng.randf_range(-0.13, 0.13)])
		xs.append([L, 0.0])
		var top := PackedVector2Array()
		var feet: Array = []
		for q: Array in xs:
			feet.append(v2(q[0], _at(foot, q[0])))
		for j in xs.size() - 1:
			var a: Array = xs[j]
			var b: Array = xs[j + 1]
			var hl := H
			var hr := H
			if not last:
				hl = y + hh * rng.randf_range(0.80, 1.18)
				hr = hl + rng.randf_range(-0.05, 0.05)
			elif ragged:
				hl = H - rng.randf() * 0.16
				hr = hl + rng.randf_range(-0.04, 0.04)
			var fa: Vector2 = feet[j]
			var fb: Vector2 = feet[j + 1]
			hl = maxf(hl, fa.y + 0.16)
			hr = maxf(hr, fb.y + 0.16)
			var tl := v2(float(a[0]) + float(a[1]) * (hl - y), hl)
			var tr := v2(float(b[0]) + float(b[1]) * (hr - y), hr)
			var p := PackedVector2Array([fa])
			for q in foot:
				if q.x > fa.x + 0.02 and q.x < fb.x - 0.02:
					p.append(q)
			p.append(fb)
			p.append(tr)
			p.append(tl)
			top.append(tl)
			top.append(tr)
			if last and ragged and rng.randf() < 0.30:      # (here the wall has been taken down, or was never got up)
				continue
			var key := str(keys[rng.randi() % keys.size()])
			var mid := (fa.y + fb.y + hl + hr) * 0.25
			if o.get("hand", false) and mid > 0.80 and mid < 1.62 and rng.randf() < 0.8:
				key = "old.m"
			for q: PackedVector2Array in _round(p, holes):
				_stone(k, key, q, deep, rng)
		if last:
			break
		dark = top
		foot = top
		y += hh
		h = maxf(0.40, h * rng.randf_range(0.80, 0.92))
	# what one sees in the joints: nothing
	var back := PackedVector2Array([v2(0, 0), v2(L, 0)])
	for j in range(dark.size() - 1, -1, -1):
		back.append(dark[j])
	for q: PackedVector2Array in (Rooms.cut(back, holes) if not holes.is_empty() else [back]):
		k.plate("pt.#14110d", q, 0.004)


static func _at(l: PackedVector2Array, x: float) -> float:
	for j in l.size() - 1:
		if l[j].x <= x and l[j + 1].x >= x and l[j + 1].x - l[j].x > 0.03:
			return lerpf(l[j].y, l[j + 1].y, (x - l[j].x) / (l[j + 1].x - l[j].x))
	return l[0].y if x <= l[0].x else l[l.size() - 1].y


## a stone where something is cut out of the wall: what is left of it
static func _round(p: PackedVector2Array, holes: Array) -> Array:
	var out: Array = [p]
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for q in h:
			b = b.expand(q)
		var next: Array = []
		for s: PackedVector2Array in out:
			var sb := Rect2(s[0], Vector2.ZERO)
			for q in s:
				sb = sb.expand(q)
			if not sb.grow(0.001).intersects(b):
				next.append(s)
				continue
			var bits: Array = [s]
			if sb.position.x < b.position.x and sb.end.x > b.end.x and (sb.end.y > b.end.y or sb.position.y < b.position.y):      # (it lies right over the hole: two stones then)
				var c := b.get_center().x
				bits = Geometry2D.intersect_polygons(s, Cd.rect2(-99, -99, c, 99)) + Geometry2D.intersect_polygons(s, Cd.rect2(c, -99, 999, 99))
			for q: PackedVector2Array in bits:
				for e: PackedVector2Array in Geometry2D.clip_polygons(q, h):
					if not Geometry2D.is_polygon_clockwise(e):
						next.append(e)
					else:
						e.reverse()
						next.append(e)
		out = next
	return out


## one of them: its edge rounded off, its face a little fuller than flat
static func _stone(k: Cd, key: String, p0: PackedVector2Array, deep: float, rng: RandomNumberGenerator) -> void:
	var p := PackedVector2Array()
	for q in p0:
		if p.is_empty() or p[p.size() - 1].distance_to(q) > 0.012:
			p.append(q)
	if p.size() > 2 and p[0].distance_to(p[p.size() - 1]) < 0.012:
		p.remove_at(p.size() - 1)
	var m := p.size()
	if m < 3:
		return
	var ar := Cd.area2(p)
	if ar < 0.0:
		p.reverse()
		ar = -ar
	var per := 0.0
	for j in m:
		per += p[j].distance_to(p[(j + 1) % m])
	if ar < 0.010 or ar / per < 0.028:
		return
	var q := PackedVector2Array()
	for j in m:
		var a := p[(j + m - 1) % m]
		var b := p[j]
		var c := p[(j + 1) % m]
		var r := minf(0.030 + 0.034 * rng.randf(), 0.32 * minf(a.distance_to(b), b.distance_to(c)))
		q.append(b + (a - b).normalized() * r)
		q.append(b + (c - b).normalized() * r)
	var n := q.size()
	var inn := PackedVector2Array()      # which way is inwards, at each of its corners
	for j in n:
		var d := (q[(j + 1) % n] - q[(j + n - 1) % n]).normalized()
		inn.append(v2(-d.y, d.x))
	var ins := minf(0.042, 0.62 * ar / per)
	var cap := PackedVector2Array()
	var tri := PackedInt32Array()
	for f: float in [1.0, 0.72, 0.5, 0.3, 0.12, 0.0]:      # (a sharp corner leaves its edge less room to be round in)
		cap.clear()
		for j in n:
			cap.append(q[j] + inn[j] * ins * f)
		tri = Geometry2D.triangulate_polygon(cap)
		if not tri.is_empty():
			ins *= f
			break
	var t := rng.randi() % 4
	var ca: float = [1.0, 0.0, -1.0, 0.0][t]
	var sa: float = [0.0, 1.0, 0.0, -1.0][t]
	var uo := v2(rng.randf(), rng.randf()) * 7.0
	var full := deep * rng.randf_range(0.8, 1.3)
	var bf := k.buf(key)
	var i0 := bf.v.size()
	var T := (k.xf.basis * Vector3(ca, sa, 0.0)).normalized()
	for ring: Array in [[0.0, -0.012, 0.86, 0.50], [0.36, full * 0.60, 0.56, 0.83], [1.0, full, 0.12, 0.99]]:
		for j in n:
			var nn := inn[j]
			var w := q[j] + nn * (0.002 + (ins - 0.002) * float(ring[0]))
			bf.v.append(k.xf * Vector3(w.x, w.y, ring[1]))
			bf.n.append((k.xf.basis * Vector3(-nn.x * float(ring[2]), -nn.y * float(ring[2]), ring[3])).normalized())
			bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			bf.u.append(v2(ca * w.x + sa * w.y, sa * w.x - ca * w.y) + uo)
	var turned := k.xf.basis.determinant() < 0.0
	for r in 2:
		for j in n:
			var a := i0 + r * n + j
			var b := i0 + r * n + (j + 1) % n
			if turned:
				bf.i.append_array(PackedInt32Array([a, b, b + n, a, b + n, a + n]))
			else:
				bf.i.append_array(PackedInt32Array([a, b + n, b, a, a + n, b + n]))
	for j in range(0, tri.size(), 3):
		var a := cap[tri[j]]
		var b := cap[tri[j + 1]]
		var c := cap[tri[j + 2]]
		var ccw := (b - a).cross(c - a) > 0.0
		if ccw != turned:
			bf.i.append_array(PackedInt32Array([i0 + 2 * n + tri[j], i0 + 2 * n + tri[j + 2], i0 + 2 * n + tri[j + 1]]))
		else:
			bf.i.append_array(PackedInt32Array([i0 + 2 * n + tri[j], i0 + 2 * n + tri[j + 1], i0 + 2 * n + tri[j + 2]]))


# ------------------------------------------------------------------ a wall
## a, b: its two ends on the floor, c: something it looks at. ops: what is cut through it (cd_rooms.gd's); "lamp": true in one makes a niche with a light of
## it. o: old (how high the stones go), lime, keys, seed, t, e / reach (the lamps'), only the lime ("old": 0)
static func wall(z: Node3D, a: Vector2, b: Vector2, c: Vector2, top: float, ops: Array, o := {}) -> Transform3D:
	var k: Cd = z.k
	var fr := Cd.wall_frame(a, b, c, 0.0)
	var L := a.distance_to(b)
	var old: float = o.get("old", 2.15)
	var lime: String = o.get("lime", "lime.c")
	var holes: Array = []
	for op: Dictionary in ops:
		holes.append(Cd.hole(op))
	k.push(fr)
	k.skin(lime, 0.0, L, 0.0 if old <= 0.0 else old * 0.45, top, holes)
	if old > 0.0:
		# (it leans back a little as it goes up, if one says so: lean, in metres a metre)
		var lean: float = o.get("lean", 0.0)
		k.push(Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, -lean), Vector3(0, 0, 1)), Vector3(0, 0, lean * old)))
		lay(k, L, old, int(o.get("seed", 1)), holes + o.get("own", []), {"ragged": false}.merged(o, true))
		var rng := RandomNumberGenerator.new()
		rng.seed = 14
		for q: PackedVector2Array in o.get("own", []):      # (one with a name: the others have been cut to fit it)
			k.plate("pt.#14110d", q, 0.003)
			_stone(k, "old.p", q, 0.062, rng)
		k.pop()
		if o.get("ledge", true) and top > old + 0.25:
			_ledge(k, lime, L, old, float(o.get("deep", 0.05)), holes, int(o.get("seed", 1)))
	for op: Dictionary in ops:
		if not op.get("mine", false):
			k.opening(op)
			if not op.has("y") and op.get("sill", "") != "":      # (its jambs step back: there is a floor under each step)
				var hw := float(op["w"]) * 0.5 + 0.45
				k.quad(str(op["sill"]), Vector3(float(op["s"]) - hw, -0.004, 0.02), Vector3(float(op["s"]) + hw, -0.004, 0.02), Vector3(float(op["s"]) + hw, -0.004, -0.20), Vector3(float(op["s"]) - hw, -0.004, -0.20), Vector3.UP)
		if op.get("lit", false):
			var s: float = op["s"]
			var y: float = op["y"]
			k.put(flame(k), Transform3D(Basis(Vector3.UP, s * 3.0), Vector3(s, y + 0.004, -0.10)))
			k.put(Parts.soot(k, false, 0.62), Transform3D(Basis.IDENTITY, Vector3(s, y + float(op["h"]) + 0.16, float(o.get("deep", 0.05)) * 1.5 + 0.012)))
			z.omni(fr * Vector3(s, y + 0.20, 0.42), o.get("col", WARM), o.get("e", 1.5), o.get("reach", 9.0), {"nogi": o.get("nogi", true), "spec": 0.4, "fog": 0.8, "flick": 0.3, "size": 0.02}.merged(o.get("lamps", {}), true))
	k.walls_solid(L, 0.0, top, ops, o.get("t", 0.4))
	k.pop()
	Rooms._shade(z, L, maxf(top, float(o.get("lid", 0.0))), fr, ops)
	return fr


## where the old wall leaves off, all along at one height, the lime begins, a hand's breadth farther back: on the stones' heads it has been drawn down in a slope,
## by hand, so that nothing stays lying there
static func _ledge(k: Cd, lime: String, L: float, y: float, deep: float, holes: Array, seed_: int) -> void:
	var cut: Array = []
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for q in h:
			b = b.expand(q)
		if b.position.y < y and b.end.y > y:
			var e: Vector2 = Cd._across_y(h, y)
			cut.append(Vector2(e.x - 0.004, e.y + 0.004))
	for run: Vector2 in Cd._sub([Vector2(0, L)], cut):
		if run.y - run.x < 0.05:
			continue
		var n := maxi(1, ceili((run.y - run.x) / 0.34))
		var rows: Array = []
		for q: Array in [[-0.016, 1.04, 0.0], [0.016, 0.80, 0.5], [0.062, 0.32, 1.0], [0.112, 0.03, 1.0]]:
			var row := PackedVector3Array()
			for i in n + 1:
				var x := lerpf(run.x, run.y, float(i) / n)
				var w := 0.013 * sin(x * 3.1 + seed_) + 0.010 * sin(x * 7.7 + seed_ * 2.0)
				row.append(Vector3(x, y + float(q[0]) + w * float(q[2]), deep * float(q[1])))
			rows.append(row)
		k.sheet(lime, rows, false, 1.0)


## a lamp's niche in the old wall: narrower above, one stone over it
static func lamp(s: float, y := 1.45) -> Dictionary:
	return {"s": s, "y": y, "w": 0.40, "h": 0.52, "head": "trap", "orders": [[0.13, -0.065, "old.d"]], "deep": 0.24, "rev": "old.d", "fill": "pt.#221b15", "fill_d": 0.24, "pic": false, "shut": true, "lit": true}


## a door as they made them: two jambs, one behind the other, leaning towards one another
static func door(more := {}) -> Dictionary:
	return {"head": "trap", "orders": [[0.26, -0.075, "old.d"], [0.13, 0.12, "old.d"]], "rev": "old.d", "sill": "flag.w"}.merged(more, true)


## a door for one man at a time: a stone frame, planks an inch and a half thick, iron laid across them (its face looks along +z, the wall is at z 0)
static func postern(k: Cd) -> String:
	var nm := "postern"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 160.0)
	for s: float in [-1.0, 1.0]:
		p.bx("poly", minf(s * 0.46, s * 0.70), 0.0, -0.45, maxf(s * 0.46, s * 0.70), 2.02, 0.10, 0.018, "b")
	p.bx("poly", -0.78, 2.02, -0.45, 0.78, 2.34, 0.13, 0.02, "")
	p.bx("poly", -0.74, -0.05, -0.45, 0.74, 0.05, 0.20, 0.018, "b")
	for i in 5:
		p.bx("oak.d", -0.46 + 0.184 * i, 0.05, -0.14, -0.462 + 0.184 * (i + 1), 2.02, -0.085 + 0.004 * (i % 2), 0.006, "bn")
	for y: float in [0.42, 1.62]:
		p.bx("iron", -0.44, y, -0.09, 0.30, y + 0.055, -0.068, 0.006, "n")
		for i in 5:
			p.ball("iron", Vector3(-0.38 + 0.15 * i, y + 0.0275, -0.066), 0.014, 7, 0.7)
	p.lathe_z("iron", Vector3(0.31, 1.02, -0.082), 0.05, 0.012, 14)
	p.tube("iron", PackedVector3Array(range(13).map(func(i: int) -> Vector3: return Vector3(0.31 + sin(TAU * i / 12.0) * 0.045, 0.975 - cos(TAU * i / 12.0) * 0.045, -0.052))), 0.008, 6)
	p.settle()
	return nm


## the head of a winding stair, in the floor of a tower's platform: a curb against the rain, a flap of planks standing open against its own prop
static func hatch(k: Cd) -> String:
	var nm := "hatch"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	p.flat("cu.bk", Cd.rect2(-0.48, -0.55, 0.48, 0.55), 0.004)
	for q: Array in [[-0.58, -0.65, 0.58, -0.53], [-0.58, 0.53, 0.58, 0.65], [-0.58, -0.53, -0.46, 0.53], [0.46, -0.53, 0.58, 0.53]]:
		p.bx("oak.d", q[0], 0.0, q[1], q[2], 0.17, q[3], 0.012, "b")
	p.push(Transform3D(Basis(Vector3.RIGHT, -1.92), Vector3(0, 0.18, -0.60)))
	for i in 6:
		p.bx("oak.d", -0.57 + 0.19 * i, 0.0, 0.0, -0.572 + 0.19 * (i + 1), 0.04 + 0.003 * (i % 2), 1.24, 0.006, "")
	for y: float in [0.22, 0.98]:
		p.bx("iron", -0.54, 0.042, y, 0.54, 0.054, y + 0.05, 0.004, "b")
	p.pop()
	p.tube("iron", PackedVector3Array([Vector3(0.50, 0.17, -0.10), Vector3(0.50, 0.86, -0.86)]), 0.009, 6)
	p.settle()
	return nm


static func flame(k: Cd) -> String:
	var nm := "oldflame"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 200.0)
	k.shadeless(nm)
	p.lathe("terrw", PackedVector2Array([v2(0.0, 0.0), v2(0.040, 0.0), v2(0.044, 0.008), v2(0.074, 0.038), v2(0.076, 0.044), v2(0.067, 0.044), v2(0.038, 0.020), v2(0.0, 0.018)]), 14)
	p.lathe("lq.#120c08", PackedVector2Array([v2(0.062, 0.038), v2(0.0, 0.038)]), 14)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.040), v2(0.0095, 0.051), v2(0.0105, 0.064), v2(0.006, 0.084), v2(0.0, 0.104)]), 8)
	return nm


## a window through two metres of terrace: a flat slot at the far end, wider and lower within so that the day falls down into the room. s, y, w, h: the slot;
## wide: how much wider on either side; low: how far its sill comes down. Its op is for `wall` ("mine": the reveal is drawn here)
static func slot(s: float, y: float, w: float, h: float, wide := 0.5, low := 0.7) -> Dictionary:
	return {"s": s, "y": y - low, "w": w + wide * 2.0, "h": h + low, "head": "flat", "mine": true, "open": true, "slot": [w, h, wide, low]}


static func embrasure(z: Node3D, fr: Transform3D, op: Dictionary, deep: float, lamp_: Array, key := "lime.c") -> void:
	var k: Cd = z.k
	var q: Array = op["slot"]
	var w: float = q[0]
	var h: float = q[1]
	var s: float = op["s"]
	var y1 := float(op["y"]) + float(op["h"])
	var y0 := float(op["y"])
	var W := float(op["w"]) * 0.5
	var i := [Vector3(s - W, y0, 0), Vector3(s - W, y1, 0), Vector3(s + W, y1, 0), Vector3(s + W, y0, 0)]
	var e := [Vector3(s - w * 0.5, y1 - h, -deep), Vector3(s - w * 0.5, y1, -deep), Vector3(s + w * 0.5, y1, -deep), Vector3(s + w * 0.5, y1 - h, -deep)]
	k.push(fr)
	var m := Vector3(s, (y0 + y1) * 0.5, -deep * 0.5)
	for j in 4:
		var j1 := (j + 1) % 4
		var n: Vector3 = ((i[j1] as Vector3) - (i[j] as Vector3)).cross((e[j] as Vector3) - (i[j] as Vector3)).normalized()
		if n.dot(m - (i[j] as Vector3)) < 0.0:
			n = -n
		k.quad(key, i[j], i[j1], e[j1], e[j], n)
	for j in 4:      # (bars, for the look of it: it is nine metres down, or a man's height up)
		var x := s - w * 0.5 + w * (j + 0.5) / 4.0
		k.bx("iron", x - 0.013, y1 - h, -deep + 0.10, x + 0.013, y1, -deep + 0.126, 0.0, "tb")
	k.bx("iron", s - w * 0.5, y1 - h * 0.5 - 0.013, -deep + 0.094, s + w * 0.5, y1 - h * 0.5 + 0.013, -deep + 0.132, 0.0, "ew")
	k.pop()
	var sh: Cd = z.sh
	sh.push(fr)
	sh.skin("shade", s - W - 1.4, s + W + 1.4, y0 - 1.2, y1 + 1.2, [Cd.rect2(s - w * 0.5, y1 - h, s + w * 0.5, y1)], -deep, {"back": true})
	for j in 4:
		var j1 := (j + 1) % 4
		var n: Vector3 = ((i[j1] as Vector3) - (i[j] as Vector3)).cross((e[j] as Vector3) - (i[j] as Vector3)).normalized()
		if n.dot(m - (i[j] as Vector3)) > 0.0:
			n = -n
		sh.quad("shade", i[j], i[j1], e[j1], e[j], n)
	sh.pop()
	z.area(fr * Vector3(s, (y0 + y1) * 0.5 + 0.1, -0.02), fr.basis * Vector3(0, -0.30, 1.0).normalized(), W * 1.8, (y1 - y0) * 0.86, lamp_[0], lamp_[1], lamp_[2], {"role": "day", "spec": 0.25, "fog": lamp_[3] if lamp_.size() > 3 else 0.6})


# ------------------------------------------------------------------ columns and vaults
## a squat column h high, eight-sided, of the same dark stone, on a block; its head goes out in three steps to a square
static func column(k: Cd, h: float, key := "old.d", r := 0.46, paint := "") -> String:
	var nm := "oldcol_%d_%s_%d%s" % [int(h * 100), key.replace(".", ""), int(r * 100), paint.replace(".", "").replace("#", "")]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.prism(key, Cd.rect2(-r - 0.14, -r - 0.14, r + 0.14, r + 0.14), 0.0, 0.26, {"bot": false, "ch": 0.025})
	p.taper(key if paint == "" else paint, Cd.ring(8, r * 1.04 / cos(PI / 8), Vector2.ZERO, PI / 8), 0.26, Cd.ring(8, r * 0.90 / cos(PI / 8), Vector2.ZERO, PI / 8), h - 0.56, {})
	for j in 3:
		var a := r * 0.90 + 0.075 * (j + 1)
		p.prism(key, Cd.rect2(-a, -a, a, a), h - 0.56 + 0.18 * j, h - 0.56 + 0.18 * (j + 1) + 0.004, {"ch": 0.012, "bot": true})
	# polished as high as a shoulder, by all who have gone round it with their hands full
	p.taper("old.h" if key == "old.d" else key, Cd.ring(8, r * 1.018 / cos(PI / 8), Vector2.ZERO, PI / 8), 0.86, Cd.ring(8, r * 0.978 / cos(PI / 8), Vector2.ZERO, PI / 8), 1.52, {})
	p.sol_box(-r, 0.0, -r, r, h, r)
	return nm


## a floor of boards does not run up to a pillar's foot: four of them lie round it, and the others end there
static func _kerb(k: Cd) -> String:
	if k.has_part("oldkerb"):
		return "oldkerb"
	var p := k.piece("oldkerb", 40.0)
	k.shadeless("oldkerb")
	for s: float in [-1.0, 1.0]:
		p.bx("scrub.d", -0.735, -0.01, minf(s * 0.605, s * 0.735), 0.735, 0.009, maxf(s * 0.605, s * 0.735), 0.003, "b")
		p.bx("scrub.d", minf(s * 0.605, s * 0.735), -0.01, -0.602, maxf(s * 0.605, s * 0.735), 0.008, 0.602, 0.003, "b")
	return "oldkerb"


## shallow vaults of brick over a grid of columns: xs, zs where its lines run (the first and last are the walls), as far apart as one likes. An arch carried
## along an arch: whatever the bays' widths, neighbours meet. y: where they spring; rise: how much an arch goes up over seven metres (a vault: twice that).
## o: key, rib, wide, n, hole (a Rect2 of the plan where something comes down through them and no brick is laid). (rise as a Vector2: so high exactly, along x and along z)
static func vaults(k: Cd, xs: Array, zs: Array, y: float, rise: Variant, o := {}) -> void:
	var rx: float = (rise as Vector2).x * -1.0 if rise is Vector2 else float(rise)
	var rz: float = (rise as Vector2).y * -1.0 if rise is Vector2 else float(rise)
	var key: String = o.get("key", "brk.w")
	var rib: String = o.get("rib", key)
	var wide: float = o.get("wide", 0.52)
	var n: int = o.get("n", 14)
	var gap: Rect2 = o.get("hole", Rect2())
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var bay := Rect2(float(xs[i]), float(zs[j]), float(xs[i + 1]) - float(xs[i]), float(zs[j + 1]) - float(zs[j]))
			if gap.has_area() and bay.intersects(gap):
				_round_a_hole(k, key, xs, zs, y, Vector2(rx, rz), n, bay, bay.intersection(gap))
				continue
			var rows: Array = []
			for u in n + 1:
				var zz := lerpf(float(zs[j]), float(zs[j + 1]), float(u) / n)
				var row := PackedVector3Array()
				for w in n + 1:
					var x := lerpf(float(xs[i]), float(xs[i + 1]), float(w) / n)
					row.append(Vector3(x, y + _up(xs, x, rx) + _up(zs, zz, rz), zz))
				rows.append(row)
			k.sheet(key, rows, false, 1.0)
	for along_z: bool in [true, false]:
		var across: Array = xs if along_z else zs
		var along: Array = zs if along_z else xs
		var rr := rz if along_z else rx
		for c: float in across:
			for j in along.size() - 1:
				var runs: Array = [Vector2(along[j], along[j + 1])]
				if gap.has_area() and c > (gap.position.x if along_z else gap.position.y) and c < (gap.end.x if along_z else gap.end.y):
					runs = Cd._sub(runs, [Vector2(gap.position.y, gap.end.y) if along_z else Vector2(gap.position.x, gap.end.x)])
				for run: Vector2 in runs:
					var pts := PackedVector3Array()
					var nr := PackedVector3Array()
					for u in 17:
						var t := lerpf(run.x, run.y, u / 16.0)
						var yy := y + _up(along, t, rr)
						var e := 0.02
						var s := (_up(along, minf(t + e, float(along[j + 1])), rr) - _up(along, maxf(t - e, float(along[j])), rr)) / (minf(t + e, float(along[j + 1])) - maxf(t - e, float(along[j])))
						pts.append(Vector3(c, yy, t) if along_z else Vector3(t, yy, c))
						nr.append(Vector3(0, -1, s).normalized() if along_z else Vector3(s, -1, 0).normalized())
					k.strap(rib, pts, nr, wide, 0.13)
					# and up from it to where the vault itself has got to over the rib's edge: without that one looks in between the two
					for s: float in [-1.0, 1.0]:
						var off := c + s * wide * 0.5
						if off < float(across[0]) or off > float(across[across.size() - 1]):
							continue
						var hi := _up(across, off, rx if along_z else rz) + 0.02
						var lo := PackedVector3Array()
						var up := PackedVector3Array()
						for q in pts:
							var e := Vector3(off, q.y, q.z) if along_z else Vector3(q.x, q.y, off)
							lo.append(e)
							up.append(e + Vector3(0, hi, 0))
						k.sheet(rib, [lo, up], false, -s if along_z else s)


## a bay of theirs with a hole g in it: four pieces round it, whose courses run on from one to the next
static func _round_a_hole(k: Cd, key: String, xs: Array, zs: Array, y: float, r: Vector2, n: int, bay: Rect2, g: Rect2) -> void:
	var lx := _lines(bay.position.x, bay.end.x, n, g.position.x, g.end.x)
	var lz := _lines(bay.position.y, bay.end.y, n, g.position.y, g.end.y)
	for q: Array in [[bay.position.x, bay.end.x, bay.position.y, g.position.y], [bay.position.x, bay.end.x, g.end.y, bay.end.y],
			[bay.position.x, g.position.x, g.position.y, g.end.y], [g.end.x, bay.end.x, g.position.y, g.end.y]]:
		if float(q[1]) - float(q[0]) < 0.01 or float(q[3]) - float(q[2]) < 0.01:
			continue
		var px := lx.filter(func(x: float) -> bool: return x > float(q[0]) - 0.001 and x < float(q[1]) + 0.001)
		var pz := lz.filter(func(w: float) -> bool: return w > float(q[2]) - 0.001 and w < float(q[3]) + 0.001)
		var rows: Array = []
		for w: float in pz:
			var row := PackedVector3Array()
			for x: float in px:
				row.append(Vector3(x, y + _up(xs, x, r.x) + _up(zs, w, r.y), w))
			rows.append(row)
		var b := k.buf(key)
		var from := b.v.size()
		k.sheet(key, rows, false, 1.0)
		var far := Vector2(_long(xs, lx, r.x, float(q[0])), -_long(zs, lz, r.y, float(q[2])))
		var u := b.u
		b.u = PackedVector2Array()
		for i in range(from, u.size()):
			u[i] += far
		b.u = u


## n even steps from a to b, and c and d where they lie between
static func _lines(a: float, b: float, n: int, c: float, d: float) -> Array:
	var cuts: Array = [c, d].filter(func(q: float) -> bool: return q > a + 0.001 and q < b - 0.001)
	var l: Array = cuts.duplicate()
	for w in n + 1:
		var t := lerpf(a, b, float(w) / n)
		if w == 0 or w == n or cuts.all(func(q: float) -> bool: return absf(q - t) > 0.02):
			l.append(t)
	l.sort()
	return l


## how long the arch over the lines l is, from where they begin to p
static func _long(at: Array, l: Array, rise: float, p: float) -> float:
	var sum := 0.0
	for i in l.size() - 1:
		if float(l[i + 1]) > p + 0.001:
			break
		sum += Vector2(float(l[i + 1]) - float(l[i]), _up(at, l[i + 1], rise) - _up(at, l[i], rise)).length()
	return sum


## how much an arch over the bay that p lies in goes up there (rise under nought: so much exactly)
static func _up(l: Array, p: float, rise: float) -> float:
	for j in l.size() - 1:
		var a: float = l[j]
		var b: float = l[j + 1]
		if p <= b + 0.0001 or j == l.size() - 2:
			var half := (b - a) * 0.5
			var r := rise * clampf((b - a) / 7.0, 0.55, 1.15) if rise >= 0.0 else minf(-rise, half - 0.01)
			var R := (half * half + r * r) / (2.0 * r)
			var t := clampf(p - (a + half), -half, half)
			return r - R + sqrt(R * R - t * t)
	return 0.0


## how high the vaults are over a spot
static func over(xs: Array, zs: Array, y: float, rise: Variant, p: Vector2) -> float:
	if rise is Vector2:
		return y + _up(xs, p.x, -(rise as Vector2).x) + _up(zs, p.y, -(rise as Vector2).y)
	return y + _up(xs, p.x, rise) + _up(zs, p.y, rise)


# ------------------------------------------------------------------ a whole room of it
## nx, nz: how many vaults it has either way (or xs, zs: where its lines run); more: {edge: [op with "x" from the wall's middle]}; floor; y, rise: the vaults; wall: for `wall`; deep, day: of its
## slots ([colour, energy, reach, fog], or one a slot: "day" in it); bare: no columns. What comes back knows where its lines run
static func room(z: Node3D, rid: String, o: Dictionary) -> Dictionary:
	var k: Cd = z.k
	var r := Rooms.rec(z, rid)
	var P: PackedVector2Array = r["poly"]
	var b := Rect2(P[0], Vector2.ZERO)
	for q in P:
		b = b.expand(q)
	var xs: Array = []
	var zs: Array = []
	if o.has("xs"):
		xs = o["xs"]
		zs = o["zs"]
	else:
		for i in int(o["nx"]) + 1:
			xs.append(lerpf(b.position.x, b.end.x, float(i) / float(o["nx"])))
		for i in int(o["nz"]) + 1:
			zs.append(lerpf(b.position.y, b.end.y, float(i) / float(o["nz"])))
	var y: float = o.get("y", 3.1)
	var h: Variant = o.get("rise", 1.7)
	var top: float = y + (maxf((h as Vector2).x, (h as Vector2).y) + 0.12 if h is Vector2 else float(h) * 1.15 + 0.1)
	var lid: float = y + ((h as Vector2).x + (h as Vector2).y if h is Vector2 else float(h) * 2.3) + 0.2
	for q: PackedVector2Array in (Rooms.cut(P, o["wells"]) if o.has("wells") else [P]):
		if str(o.get("floor", "flag")) != "":
			k.flat(str(o.get("floor", "flag")), q, 0.0)
		k.sol_floor(q, 0.0)
	for j in 4:
		var a := P[j]
		var c := P[(j + 1) % 4]
		var L := a.distance_to(c)
		var ops: Array = Rooms.doors(r, a, c, {"door": {"s": door({"h": 2.4})}, "skip": o.get("skip", [])})
		for q: Dictionary in (o.get("more", {}) as Dictionary).get(j, []):
			var e := q.duplicate()
			e["s"] = L * 0.5 + float(q["x"])
			ops.append(e)
		var fr := wall(z, a, c, r["c"], top, ops, ({"seed": absi(hash(rid)) % 9973 + j, "lid": lid}).merged(o.get("wall", {}), true))
		for op: Dictionary in ops:
			if op.has("slot"):
				embrasure(z, fr, op, float(o.get("deep", 2.35)), op.get("day", o.get("day", [Color(0.86, 0.92, 1.0), 1.0, 20.0, 0.5])), str((o.get("wall", {}) as Dictionary).get("lime", "lime.c")))
	if not o.get("bare", false):
		var limed: Array = o.get("limed", [])      # (a colour to each pillar, row after row)
		for i in range(1, xs.size() - 1):
			for j in range(1, zs.size() - 1):
				var hue := "" if limed.is_empty() else str(limed[((i - 1) * (zs.size() - 2) + j - 1) % limed.size()])
				k.put(column(k, y, str(o.get("col", "old.d")), 0.46, hue), Transform3D(Basis.IDENTITY, Vector3(xs[i], 0, zs[j])))
				if str(o.get("floor", "flag")).begins_with("scrub"):
					k.put(_kerb(k), Transform3D(Basis.IDENTITY, Vector3(xs[i], 0, zs[j])))
	vaults(k, xs, zs, y, h, o.get("vault", {}))
	Rooms.shade_top(z, P, lid)
	r["xs"] = xs
	r["zs"] = zs
	r["vy"] = y
	r["vh"] = h
	return r


## a hoop of black iron on three chains with eight dishes of oil on it; it hangs from its origin
static func hoop(k: Cd, drop: float, r := 0.42, fire := "ln.#e8a456") -> String:
	var nm := "oldhoop_%d_%d_%s" % [int(drop * 100), int(r * 100), fire.replace(".", "").replace("#", "")]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	var l := PackedVector3Array()
	for j in 25:
		var a := TAU * j / 24.0
		l.append(Vector3(cos(a) * r, -drop, sin(a) * r))
	p.tube("iron", l, 0.011, 6)
	for j in 3:
		var a := TAU * j / 3.0 + 0.2
		p.tube("iron", PackedVector3Array([Vector3(cos(a) * r, -drop, sin(a) * r), Vector3(0, -drop + r * 1.7, 0)]), 0.006, 5)
	p.tube("iron", PackedVector3Array([Vector3(0, -drop + r * 1.7, 0), Vector3(0, 0, 0)]), 0.008, 5)
	for j in 8:
		var a := TAU * j / 8.0
		p.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * r, -drop - 0.004, sin(a) * r)))
		p.lathe("fe", PackedVector2Array([v2(0.0, -0.022), v2(0.022, -0.020), v2(0.046, 0.002), v2(0.048, 0.012), v2(0.041, 0.012), v2(0.0, -0.006)]), 10)
		p.lathe(fire, PackedVector2Array([v2(0.0, 0.006), v2(0.0065, 0.014), v2(0.007, 0.024), v2(0.004, 0.038), v2(0.0, 0.052)]), 6)
		p.pop()
	return nm
