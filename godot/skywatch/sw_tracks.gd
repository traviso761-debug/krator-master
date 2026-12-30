extends RefCounted
## The very line a cart or a wagon drives (sw_sim_layer.gd: _set_track): a place and a heading for every step of its way. It
## begins as the vehicle stands, keeps the right of the road, takes every corner in an arc a beast can walk, and ends in the
## bay. So nothing on wheels turns on the spot, or swings round at once as it sets off.
##   track = {"at": PackedVector3Array, "yaw": PackedFloat32Array, "cum": PackedFloat32Array (metres of driving up to it),
##            "out_m": so many metres till it is in its lane of the road, if it sets out from where it stood,
##            "in_m": and so many at the end of it from its lane into the bay}
## A heading is an angle about y: 0 looks along +z, a quarter turn more along +x.

const R := 2.1                  # metres: the arc a cart turns in, to and from where it stands,
const R_ROAD := 3.0             # ... and round a corner of the road
const STEP := 0.35              # metres from one step of an arc to the next,
const STEP_ROAD := 1.0          # ... and of the road
const SPARE := 0.15               # the road is kept to while leaving it is no shorter than this much of it
const MORE := 6.0              # so far the road is led on at the ends of a way, for one to come round on to it and off it
const REACH := 24.0             # so far along the road (and before its first corner, or after its last) one comes out on to it, or turns off it


static func fore(yaw: float) -> Vector2:
	return Vector2(sin(yaw), cos(yaw))


static func _side(yaw: float) -> Vector2:                    # where the heading turns to as it grows
	return Vector2(cos(yaw), -sin(yaw))


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## the shortest way from one standing to another by arc, straight, arc: {"len", "turn" (how far it turns in all), "legs"}
static func between(p1: Vector2, y1: float, p2: Vector2, y2: float) -> Dictionary:
	var best := {"len": INF}
	for s1: float in [1.0, -1.0]:
		for s2: float in [1.0, -1.0]:
			var d: Vector2 = (p2 + _side(y2) * s2 * R) - (p1 + _side(y1) * s1 * R)
			var l2: float = d.length_squared() - (s2 - s1) * (s2 - s1) * R * R
			if l2 < 0.0:
				continue
			var l: float = sqrt(l2)
			var ys: float = y1 if d.length_squared() < 1e-8 else atan2(d.x, d.y) - atan2((s2 - s1) * R, l)
			var t1: float = fposmod(s1 * (ys - y1), TAU)
			var t2: float = fposmod(s2 * (y2 - ys), TAU)
			t1 = 0.0 if t1 > TAU - 1e-3 else t1
			t2 = 0.0 if t2 > TAU - 1e-3 else t2
			var sum: float = (t1 + t2) * R + l
			if sum < best["len"]:
				best = {"len": sum, "turn": t1 + t2, "legs": [[s1, t1], [0.0, l], [s2, t2]]}
	return best


static func start(p: Vector3, yaw: float) -> Dictionary:
	return {"at": PackedVector3Array([p]), "yaw": PackedFloat32Array([yaw]), "cum": PackedFloat32Array([0.0])}


## so far straight on (`back`: backwards, at half the pace)
static func ahead(t: Dictionary, l: float, back: bool = false) -> void:
	var p: Vector3 = t["at"][-1]
	var yaw: float = t["yaw"][-1]
	var f: Vector2 = fore(yaw) * (-1.0 if back else 1.0)
	var n: int = ceili(l / STEP_ROAD)
	for k: int in range(1, n + 1):
		_add(t, p + Vector3(f.x, 0.0, f.y) * l * float(k) / float(n), yaw, l / float(n) * (2.0 if back else 1.0))


## round by `by` (more than nothing: the heading grows)
static func round_by(t: Dictionary, by: float, back: bool = false) -> void:
	var s: float = signf(by) * (-1.0 if back else 1.0)
	var p: Vector3 = t["at"][-1]
	var y0: float = t["yaw"][-1]
	var c: Vector2 = _flat(p) + _side(y0) * s * R
	var n: int = ceili(absf(by) * R / STEP)
	for k: int in range(1, n + 1):
		var yaw: float = y0 + by * float(k) / float(n)
		var q: Vector2 = c - _side(yaw) * s * R
		_add(t, Vector3(q.x, p.y, q.y), yaw, absf(by) * R / float(n) * (2.0 if back else 1.0))


static func _add(t: Dictionary, p: Vector3, yaw: float, l: float) -> void:
	t["at"].append(p)
	t["yaw"].append(yaw)
	t["cum"].append(t["cum"][-1] + l)


static func _legs(t: Dictionary, legs: Array, to_y: float) -> void:
	var n0: int = t["at"].size()
	var y0: float = t["at"][-1].y
	for leg: Array in legs:
		if leg[0] == 0.0:
			ahead(t, leg[1])
		else:
			round_by(t, leg[0] * leg[1])
	var n1: int = t["at"].size()
	for i: int in range(n0, n1):
		t["at"][i].y = lerpf(y0, to_y, float(i - n0 + 1) / float(n1 - n0))


## the road as it is driven: `lane` metres right of its middle, its corners rounded. (`off0`, `off1`: so many of its first points and of its last
## are no road but a yard, and driven over themselves; `before`, `after`: it is led on so far at its ends)
static func road(pts: Array, lane: float, off0: int = 0, off1: int = 0, before: float = 0.0, after: float = 0.0) -> Dictionary:
	var n: int = pts.size()
	var q: Array[Vector3] = []
	for i: int in n:
		var a: Vector2 = _flat(pts[i] - pts[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var b: Vector2 = _flat(pts[i + 1] - pts[i]).normalized() if i < n - 1 else a
		a = b if i == 0 else a
		var right: Vector2 = Vector2(-a.y, a.x) + Vector2(-b.y, b.x)
		right *= (0.0 if i < off0 or i >= n - off1 else lane) / maxf(0.6, 1.0 + a.dot(b))
		q.append(pts[i] + Vector3(right.x, 0.0, right.y))
	# (one may come round on to the road a little before where its way joins it, and turn off it a little past where it leaves)
	q[0] += (q[0] - q[1]).normalized() * before
	q[-1] += (q[-1] - q[-2]).normalized() * after
	var d0: Vector2 = _flat(q[1] - q[0])
	var t: Dictionary = start(q[0], atan2(d0.x, d0.y))
	for i: int in range(1, n):
		var in_v: Vector2 = _flat(q[i] - t["at"][-1])
		var y_in: float = t["yaw"][-1]
		var cut: float = 0.0
		var by: float = 0.0
		if i < n - 1:
			var out_v: Vector2 = _flat(q[i + 1] - q[i])
			by = angle_difference(atan2(in_v.x, in_v.y), atan2(out_v.x, out_v.y))
			# (as much of the next stretch as its own next corner leaves)
			var room: float = out_v.length()
			if i < n - 2:
				var then: Vector2 = _flat(q[i + 2] - q[i + 1])
				room = maxf(room * 0.5, room - R_ROAD * tan(minf(absf(angle_difference(atan2(out_v.x, out_v.y), atan2(then.x, then.y))), 2.6) * 0.5))
			cut = minf(R_ROAD * tan(minf(absf(by), 2.6) * 0.5), minf(in_v.length(), room))
		var y_here: float = t["at"][-1].y
		var go: float = in_v.length() - cut
		if go > 0.02:
			t["yaw"][-1] = y_in + angle_difference(y_in, atan2(in_v.x, in_v.y))
			var n0: int = t["at"].size()
			ahead(t, go)
			for k: int in range(n0, t["at"].size()):
				t["at"][k].y = lerpf(y_here, q[i].y, float(k - n0 + 1) / float(t["at"].size() - n0))
		if absf(by) > 0.01:
			var r: float = cut / tan(minf(absf(by), 2.6) * 0.5)
			var c0: Vector3 = t["at"][-1]
			var y0: float = t["yaw"][-1]
			var c: Vector2 = _flat(c0) + _side(y0) * signf(by) * r
			var steps: int = maxi(1, ceili(absf(by) * r / STEP))
			for k: int in range(1, steps + 1):
				var yaw: float = y0 + by * float(k) / float(steps)
				var p: Vector2 = c - _side(yaw) * signf(by) * r
				_add(t, Vector3(p.x, q[i].y, p.y), yaw, absf(by) * r / float(steps))
	return t


## the line from standing at `from` (with its heading; NAN: it begins on the road) along road `mid` to stand at `to`, headed one of
## `yaws` (none: it ends on the road). `begun`: a line already driven when it comes to `from`
static func join(begun: Dictionary, mid: Dictionary, to: Vector3, yaws: Array) -> Dictionary:
	var at: PackedVector3Array = mid.get("at", PackedVector3Array())
	var yaw: PackedFloat32Array = mid.get("yaw", PackedFloat32Array())
	var cum: PackedFloat32Array = mid.get("cum", PackedFloat32Array())
	var i0: int = 0
	var i1: int = at.size() - 1
	var t: Dictionary = begun
	var least: float = INF
	var turn_in: Dictionary = {}
	var y_end: float = 0.0
	if not yaws.is_empty():
		for i: int in range(at.size() - 1, -1, -1):
			if cum[-1] - cum[i] > REACH or absf(angle_difference(yaw[i], yaw[-1])) > 0.12:
				break
			for y: float in yaws:
				var w: Dictionary = between(_flat(at[i]), yaw[i], _flat(to), y)
				var cost: float = float(w["len"]) + SPARE * (cum[-1] - cum[i]) + (2.5 if cos(y - yaw[i]) < 0.0 else 0.0)
				if cost < least:
					least = cost
					turn_in = w
					y_end = y
					i1 = i
	if not begun.is_empty() and i1 >= 0:
		least = INF
		var out_way: Dictionary = {}
		for i: int in range(0, i1 + 1):
			if cum[i] > REACH or absf(angle_difference(yaw[i], yaw[0])) > 0.12:
				break
			var w: Dictionary = between(_flat(begun["at"][-1]), begun["yaw"][-1], _flat(at[i]), yaw[i])
			var cost: float = float(w["len"]) - SPARE * cum[i]
			if cost < least:
				least = cost
				out_way = w
				i0 = i
		if not out_way.is_empty():
			_legs(t, out_way["legs"], at[i0].y)
			t["out_m"] = t["cum"][-1]
	# (two places on one short stretch: straight from the one to the other, if that is no longer)
	if not begun.is_empty() and not yaws.is_empty():
		for y: float in yaws:
			var w: Dictionary = between(_flat(begun["at"][0]), begun["yaw"][0], _flat(to), y)
			if at.is_empty() or (cum[i1] - cum[i0] < 6.0 and float(w["len"]) < float(t["cum"][-1]) + cum[i1] - cum[i0] + float(turn_in["len"])):
				if turn_in.get("direct", INF) > float(w["len"]):
					turn_in = {"legs": w["legs"], "direct": w["len"], "len": w["len"]}
					y_end = y
		if turn_in.has("direct"):
			t = start(begun["at"][0], begun["yaw"][0])
			_legs(t, turn_in["legs"], to.y)
			t["yaw_end"] = y_end
			t["out_m"] = t["cum"][-1]
			return t
	if begun.is_empty():
		t = start(at[i0], yaw[i0])
	for i: int in range(i0 + 1, i1 + 1):
		_add(t, at[i], yaw[i], cum[i] - cum[i - 1])
	if not turn_in.is_empty():
		var on_road: float = t["cum"][-1]
		_legs(t, turn_in["legs"], to.y)
		t["in_m"] = float(t["cum"][-1]) - on_road
		t["yaw_end"] = y_end
	return t


## [where one is `d` metres along, its heading there]
static func pose(t: Dictionary, d: float) -> Array:
	var cum: PackedFloat32Array = t["cum"]
	if cum.size() < 2:
		return [t["at"][0], t["yaw"][0]]               # (from a bay to the same bay, of another place)
	var i: int = clampi(cum.bsearch(d), 1, cum.size() - 1)
	var f: float = clampf((d - cum[i - 1]) / maxf(1e-4, cum[i] - cum[i - 1]), 0.0, 1.0)
	return [(t["at"][i - 1] as Vector3).lerp(t["at"][i], f), lerp_angle(t["yaw"][i - 1], t["yaw"][i], f)]
