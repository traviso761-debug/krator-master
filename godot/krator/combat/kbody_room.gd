extends RefCounted
## The room a body takes up, seen from above, so that nobody in a fight stands, strikes or walks in anybody else. A man's is a circle;
## a beast's is a bar with round ends, as long and as wide as it is drawn (KCombatCreature.room), or where it lies once it has fallen.
## Plain functions on records {a, b, r}: the two ends of the line down its middle (Vector2: x, z) and how far it goes out from that line.
##
##   Room.of(body)                          its room, where it is now
##   Room.there(body, at, yaw)              ... and the room it would have, standing at `at` and turned `yaw`
##   Room.between(a, b, r)                  the room of what lies from one place (Vector3) to another, `r` to either side
##   Room.middle(p)                         where the middle of a room is
##   Room.gap(p, q)                         {m: the metres clear between two rooms (below 0: how deep in one another), way: from p to q}
##   Room.edge(p, from, dir, by)            how far it is from a point in a room, along `dir`, to `by` outside the room
##   Room.way_round(from, pts, r, rooms)    a walk's points, taken round the rooms in its way
##
## A fight asks for it: `solid` on krator/party/kparty_combat.gd (the Thunderdome's bouts). The others keep their distances from middle to
## middle, as before.

const MAN_R := 0.25              # a man's: half a metre across the shoulders
const CLEAR_M := 0.1             # a walker leaves this much between itself and what it goes round
const ROUND_N := 8               # points on a room's round end


static func of(body: Node3D) -> Dictionary:
	if body.has_method("room"):
		return body.call("room")
	var at: Vector3 = body.call("feet") if body.has_method("feet") else body.position
	return circle(Vector2(at.x, at.z), MAN_R)


static func there(body: Node3D, at: Vector3, yaw: float) -> Dictionary:
	return body.call("room_at", at, yaw) if body.has_method("room_at") else circle(Vector2(at.x, at.z), MAN_R)


static func circle(at: Vector2, r: float) -> Dictionary:
	return {"a": at, "b": at, "r": r}


## the room of what lies from one place to another, `r` to either side
static func between(a: Vector3, b: Vector3, r: float) -> Dictionary:
	return {"a": Vector2(a.x, a.z), "b": Vector2(b.x, b.z), "r": r}


static func middle(p: Dictionary) -> Vector2:
	return ((p["a"] as Vector2) + (p["b"] as Vector2)) * 0.5


## from `p` to `q`. (Of two that lie across each other's middle line, from middle to middle)
static func gap(p: Dictionary, q: Dictionary) -> Dictionary:
	var c := Geometry2D.get_closest_points_between_segments(p["a"], p["b"], q["a"], q["b"])
	var to := c[1] - c[0]
	var m := to.length()
	if m < 0.001:
		to = middle(q) - middle(p)
	return {"m": m - float(p["r"]) - float(q["r"]), "way": to.normalized() if to.length() > 0.001 else Vector2.RIGHT}


static func edge(p: Dictionary, from: Vector2, dir: Vector2, by: float = 0.0) -> float:
	var R := float(p["r"]) + by
	var out := 0.0
	# out through one of the round ends ...
	for c: Vector2 in [p["a"], p["b"]]:
		var off := (c - from).cross(dir)
		if absf(off) <= R:
			out = maxf(out, (c - from).dot(dir) + sqrt(R * R - off * off))
	# ... or through a side
	var line: Vector2 = (p["b"] as Vector2) - (p["a"] as Vector2)
	var ln := line.length()
	if ln > 0.001:
		line /= ln
		var leaves := dir.cross(line)
		if absf(leaves) > 0.001:
			var t := (signf(leaves) * R - (from - (p["a"] as Vector2)).cross(line)) / leaves
			var along := (from + dir * t - (p["a"] as Vector2)).dot(line)
			if along >= 0.0 and along <= ln:
				out = maxf(out, t)
	return out


## `pts` (Vector3) walked from `from` by one who is `r` to either side of its line, taken round each of `rooms` that is in the way, by the
## shorter side of it that is open (`open`: (at: Vector3) -> bool; unset, both are). One it cannot get round it walks at
static func way_round(from: Vector3, pts: Array, r: float, rooms: Array, open: Callable = Callable()) -> Array:
	var out: Array = []
	var a := Vector2(from.x, from.z)
	for i in range(pts.size()):
		var p := pts[i] as Vector3
		var b := Vector2(p.x, p.z)
		# (a point of the road that somebody is in is left out)
		if i < pts.size() - 1 and rooms.any(func(q: Dictionary) -> bool: return _off(b, q) < r + float(q["r"])):
			continue
		var legs := _past(a, b, r, rooms, open, p.y)
		for k in range(legs.size() - 1):
			out.append(Vector3(legs[k].x, p.y, legs[k].y))
		out.append(p)
		a = b
	return out


## how far a point is from the line down a room's middle
static func _off(at: Vector2, q: Dictionary) -> float:
	return Geometry2D.get_closest_point_to_segment(at, q["a"], q["b"]).distance_to(at)


## the points from `a` (left out) to `b`, round what is in the way
static func _past(a: Vector2, b: Vector2, r: float, rooms: Array, open: Callable, y: float) -> PackedVector2Array:
	var hit := -1
	var near := INF
	var keep := 0.0
	for i in range(rooms.size()):
		var q: Dictionary = rooms[i]
		# (one who starts or means to end up nearer than that keeps as near as that)
		var R := minf(r + float(q["r"]) + CLEAR_M, minf(_off(a, q), _off(b, q)) - 0.02)
		if R <= 0.0:
			continue
		var c := Geometry2D.get_closest_points_between_segments(a, b, q["a"], q["b"])
		if c[0].distance_to(c[1]) < R - 0.03 and a.distance_to(c[0]) < near:
			near = a.distance_to(c[0])
			hit = i
			keep = R
	if hit < 0:
		return PackedVector2Array([b])
	# a string pulled tight round it: the hull of the room with the walk's two ends, by the one side or the other
	var hull := Geometry2D.convex_hull(PackedVector2Array([a, b]) + _rim(rooms[hit], keep))
	hull.remove_at(hull.size() - 1)
	var n := hull.size()
	var ia := hull.find(a)
	var ib := hull.find(b)
	if ia < 0 or ib < 0:
		return PackedVector2Array([b])
	var best := PackedVector2Array()
	var best_m := INF
	for step: int in [1, -1]:
		var way := PackedVector2Array()
		var m := 0.0
		var clear := true
		var i := ia
		while i != ib:
			var to := posmod(i + step, n)
			m += hull[i].distance_to(hull[to])
			way.append(hull[to])
			clear = clear and (to == ib or not open.is_valid() or bool(open.call(Vector3(hull[to].x, y, hull[to].y))))
			i = to
		if clear and m < best_m:
			best_m = m
			best = way
	if best.is_empty():
		return PackedVector2Array([b])
	var rest := rooms.duplicate()
	rest.remove_at(hit)
	if rest.is_empty():
		return best
	var out := PackedVector2Array()
	var at := a
	for p: Vector2 in best:
		out.append_array(_past(at, p, r, rest, open, y))
		at = p
	return out


static func _rim(q: Dictionary, R: float) -> PackedVector2Array:
	var line: Vector2 = (q["b"] as Vector2) - (q["a"] as Vector2)
	var on := line.angle() if line.length() > 0.001 else 0.0
	var out := PackedVector2Array()
	for k in range(ROUND_N + 1):
		var t := -PI * 0.5 + PI * float(k) / float(ROUND_N)
		out.append((q["b"] as Vector2) + Vector2.from_angle(on + t) * R)
		out.append((q["a"] as Vector2) - Vector2.from_angle(on + t) * R)
	return out
