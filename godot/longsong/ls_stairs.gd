extends RefCounted
## THE STAIRS THAT GO ROUND THE SAND (PLAN.md section 3, the Neck). Both houses of the shaft take them from here, so that a flight that goes through a ceiling in one zone
## comes out of it in the other.
##   Angles are degrees from north, eastward, which seen from above is clockwise; that is the way one goes down, with the sand at one's right hand.
##   `double`: two stairs wound round each other, r 1.42 to 4.38, half a turn to three metres: seventeen steps and a landing. The one for going down stands on its landings
##   in the north at 31, 25, 19 ... and in the south at 28, 22 ...; the one for coming up is the same stair half a turn further on, so the two never meet.
##   `flight`, `landing`, `plate`, `rail`: the pieces, for any stair that goes round something.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")

const R0 := 1.42
const R1 := 4.38
const HALF := 29.5                     # half a landing
const FALL := 3.0                      # from one landing to the next
const RISERS := 17


static func pol(r: float, az: float, y := 0.0) -> Vector3:
	var a := deg_to_rad(az)
	return Vector3(sin(a) * r, y, -cos(a) * r)


static func turn(az: float, y := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -deg_to_rad(az)), Vector3(0, y, 0))


static func ring(r: float, az0: float, az1: float, n: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in n + 1:
		var q := pol(r, lerpf(az0, az1, float(j) / n))
		p.append(Vector2(q.x, q.z))
	return p


## the ground a piece of a ring stands on
static func sector(r0: float, r1: float, az0: float, az1: float, n: int) -> PackedVector2Array:
	var p := ring(r1, az0, az1, n)
	var q := ring(r0, az0, az1, n)
	q.reverse()
	p.append_array(q)
	return p


## [[az, y], ...]: landings `each` degrees apart, `half` wide either way, `fall` apart in height; from the i0-th to the i1-th
static func line(y0: float, each: float, half: float, fall: float, i0: int, i1: int, from := 0.0) -> Array:
	var out: Array = []
	for i in range(i0, i1 + 1):
		out.append(Vector2(from + each * i - half, y0 - fall * i))
		out.append(Vector2(from + each * i + half, y0 - fall * i))
	return out


static func fine(path: Array, step := 5.0) -> Array:
	var out: Array = [path[0]]
	for j in path.size() - 1:
		var a: Vector2 = path[j]
		var b: Vector2 = path[j + 1]
		var n := maxi(1, ceili(absf(b.x - a.x) / step))
		for i in range(1, n + 1):
			out.append(a.lerp(b, float(i) / n))
	return out


static func height(path: Array, az: float) -> float:
	for j in path.size() - 1:
		var a: Vector2 = path[j]
		var b: Vector2 = path[j + 1]
		if az >= a.x and az <= b.x:
			return lerpf(a.y, b.y, (az - a.x) / maxf(b.x - a.x, 1e-6))
	return (path[0] as Vector2).y if az < (path[0] as Vector2).x else (path[path.size() - 1] as Vector2).y


## a plate on edge, bent round the axis and following the stair: its top `up` above the path, h high, between r0 and r1. path: fine()'s
static func plate(k: Kit, key: String, path: Array, r0: float, r1: float, up: float, h: float, ends := true) -> void:
	var acc := 0.0
	var rm := (r0 + r1) * 0.5
	for j in path.size() - 1:
		var a: Vector2 = path[j]
		var b: Vector2 = path[j + 1]
		var l := Vector2(deg_to_rad(b.x - a.x) * rm, b.y - a.y).length()
		var na := pol(1.0, a.x)
		var nb := pol(1.0, b.x)
		for e in 2:
			var r := r1 if e == 0 else r0
			var s := 1.0 if e == 0 else -1.0
			M.q4(k, key, [pol(r, a.x, a.y + up - h), pol(r, b.x, b.y + up - h), pol(r, b.x, b.y + up), pol(r, a.x, a.y + up)], [na * s, nb * s, nb * s, na * s],
				[Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, -h), Vector2(acc, -h)])
			var y := up if e == 0 else up - h
			var n := Vector3.UP if e == 0 else Vector3.DOWN
			M.q4(k, key, [pol(r0, a.x, a.y + y), pol(r0, b.x, b.y + y), pol(r1, b.x, b.y + y), pol(r1, a.x, a.y + y)], [n, n, n, n], [Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, r1 - r0), Vector2(acc, r1 - r0)])
		acc += l
	if ends:
		for e in 2:
			var a: Vector2 = path[0] if e == 0 else path[path.size() - 1]
			var t := pol(1.0, a.x + 90.0) * (-1.0 if e == 0 else 1.0)
			k.face(key, PackedVector3Array([pol(r0, a.x, a.y + up - h), pol(r1, a.x, a.y + up - h), pol(r1, a.x, a.y + up), pol(r0, a.x, a.y + up)]), t)


## a rail beside the stair at r: posts, a rail to hold, lines under it. gaps: [from, to] in degrees. o: key, thin (a key for the lines), h, lines [heights], post (a post every
## so many degrees), solid
static func rail(k: Kit, path: Array, r: float, gaps := [], o := {}) -> void:
	var key: String = o.get("key", "m.brass")
	var h: float = o.get("h", 1.05)
	var runs: Array = []
	var now: Array = []
	var pts := path.duplicate()
	for g: Vector2 in gaps:
		for q: float in [g.x, g.y]:
			if q > (path[0] as Vector2).x and q < (path[path.size() - 1] as Vector2).x:
				pts.append(Vector2(q, height(path, q)))
	pts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for j in pts.size() - 1:
		var a: Vector2 = pts[j]
		var b: Vector2 = pts[j + 1]
		if b.x - a.x < 1e-4:
			continue
		var m := (a.x + b.x) * 0.5
		if gaps.any(func(g: Vector2) -> bool: return m > g.x and m < g.y):
			if now.size() > 1:
				runs.append(now)
			now = []
			continue
		if now.is_empty():
			now.append(a)
		now.append(b)
	if now.size() > 1:
		runs.append(now)
	for q: Array in runs:
		for y: float in [h] + (o.get("lines", [0.28, 0.54, 0.80]) as Array):
			var p := PackedVector3Array()
			for v: Vector2 in q:
				p.append(pol(r, v.x, v.y + y))
			k.tube(key if y == h else str(o.get("thin", key)), p, 0.024 if y == h else 0.007, 8 if y == h else 5, true)
		var from: float = (q[0] as Vector2).x
		var to: float = (q[q.size() - 1] as Vector2).x
		var n := maxi(1, roundi((to - from) / float(o.get("post", 7.5))))
		for i in n + 1:
			var az := lerpf(from, to, float(i) / n)
			var y := height(path, az)
			k.tube(key, PackedVector3Array([pol(r, az, y - 0.10), pol(r, az, y + h)]), 0.013, 6)
		if o.get("solid", true):
			for i in q.size() - 1:
				var a: Vector2 = q[i]
				var b: Vector2 = q[i + 1]
				var s := PackedVector3Array()
				for v: Vector2 in [a, b]:
					for w: float in [r - 0.05, r + 0.05]:
						s.append(pol(w, v.x, v.y - 0.2))
						s.append(pol(w, v.x, v.y + h + 0.35))
				k.sol_hull(s)


## one tread, as a part: r0 to r1, `da` wide, its top at 0
static func tread(k: Kit, nm: String, r0: float, r1: float, da: float, key: String, nose: String, th := 0.05, far := 0.0) -> String:
	if not k.has_part(nm):
		var p := k.part(nm, far)
		var n := maxi(1, ceili(da / 5.0))
		p.prism(key, sector(r0, r1, -da * 0.06, da * 1.05, n), -th, 0.0, {"bot": true})
		if nose != "":      # (the edge one steps off, where one sees it)
			var a := da * 1.05
			var w := rad_to_deg(0.030 / ((r0 + r1) * 0.5))
			p.prism(nose, sector(r0 + 0.06, r1 - 0.06, a - w * 2.4, a + w * 0.2, 1), -0.022, 0.004)
	return nm


## a flight from az0 (its head, at y0) to az1, n risers down. Treads as parts; for the feet, a slope
static func flight(k: Kit, nm: String, r0: float, r1: float, az0: float, az1: float, y0: float, fall: float, n: int, key: String, nose: String, o := {}) -> void:
	var da := (az1 - az0) / (n - 1)
	tread(k, nm, r0, r1, da, key, nose, o.get("th", 0.05), o.get("far", 0.0))
	for i in n - 1:
		k.put(nm, turn(az0 + da * i, y0 - fall * (i + 1) / n))
	var m := maxi(1, ceili((az1 - az0) / 16.0))
	var from := az0                    # (from the landing to half a tread past the last riser: never more than half a riser under a nosing, and never over one)
	var to := az1 + da * 0.5
	for i in m:
		var a := lerpf(from, to, float(i) / m)
		var b := lerpf(from, to, float(i + 1) / m)
		var ya := y0 - fall * i / m
		var yb := y0 - fall * (i + 1) / m
		var s := PackedVector3Array()
		for r: float in [r0, r1 / cos(deg_to_rad((b - a) * 0.5))]:
			s.append(pol(r, a, ya))
			s.append(pol(r, b, yb))
			s.append(pol(r, a, ya - 0.28))
			s.append(pol(r, b, yb - 0.28))
		k.sol_hull(s)


static func landing(k: Kit, r0: float, r1: float, az0: float, az1: float, y: float, key: String, line_key := "", th := 0.09, under := "") -> void:
	var n := maxi(2, ceili((az1 - az0) / 5.0))
	k.prism(key, sector(r0, r1, az0, az1, n), y - th, y, {"bot": true, "botkey": under if under != "" else key})
	if line_key != "":
		for q: Vector2 in [Vector2(r0 + 0.10, r0 + 0.125), Vector2(r1 - 0.125, r1 - 0.10)]:
			k.flat(line_key, sector(q.x, q.y, az0, az1, n), y + 0.003)
	var m := maxi(1, ceili((az1 - az0) / 16.0))
	for i in m:
		var a := lerpf(az0, az1, float(i) / m)
		var b := lerpf(az0, az1, float(i + 1) / m)
		var s := PackedVector3Array()
		for r: float in [r0, r1 / cos(deg_to_rad((b - a) * 0.5))]:
			for q: float in [a, b]:
				s.append(pol(r, q, y))
				s.append(pol(r, q, y - maxf(th, 0.25)))
		k.sol_hull(s)

