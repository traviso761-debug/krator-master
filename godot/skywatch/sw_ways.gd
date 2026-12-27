extends RefCounted
## The stairs and bridges of Skywatch as they stand (sw_citadel_builder.gd, walkways), under the feet of its people. The walk
## graph (sw_sim_layer.gd) knows a stair by its two ends, and the straight line between them went through the steps, or beside
## a stair that winds: so an edge that goes by a stair or a bridge gets that one's own line, one that goes across a stair knows
## it, and one who walks there is told what is under it (KCharFigure.climbs), so that its feet go on the treads. Plain sums,
## but for one ray at each end of a flight the first time somebody is drawn on it.

const NEAR := 10.0              # metres: an end of an edge goes to a way that passes so near it, as high as it is
const LEVEL := 0.7              # and that high is as high as it is
const MOST := 0.4               # an edge goes by a way that is so much of it, or more
const ALONG := 0.97             # the cosine under which a leg before a stair, or past it, is not straight on
const ROOM := 0.5               # metres from a way's side to the middle of one who walks there
const LANE := 0.6               # how far out from the middle of a way people walk at most (sw_sim_layer.gd)
const SIDE := 0.6               # over so much of a stair's edge one who goes across it comes to its height
const BY := 1.5                 # one who is so many treads from a stair's end falls in with its steps
const SAME := 0.03              # metres: a floor so near the height a stair ends at is as high as that
const FOOT := 0.28              # and so much of a tread has to be seen for a foot to go on it
const LIP := KCharFigure.KCharClimb.LIP
const TWO := 0.28               # metres: steps no higher than this are taken two at a time (at a walk's pace, one at a time they would run)

var ways: Array[Dictionary] = []
var floor_at := Callable()      # (Vector3) -> the height of the floor there, NAN: none; not set: the ways' own ends are the floor


func setup(walkways: Array) -> void:
	ways.clear()
	for w: Dictionary in walkways:
		var pts: PackedVector3Array = w["pts"]
		var cum := PackedFloat32Array([0.0])
		for i in range(1, pts.size()):
			cum.append(cum[-1] + pts[i].distance_to(pts[i - 1]))
		var way := {"pts": pts, "cum": cum, "treads": int(w["treads"]), "half": float(w["width"]) * 0.5, "inside": w.has("inside"), "two": w.has("two")}
		if way["treads"] > 0:
			var run := Vector2(pts[-1].x - pts[0].x, pts[-1].z - pts[0].z)
			way["run"] = run.length()
			way["dir"] = Vector3(run.x, 0.0, run.y) / run.length()
			way["heads"] = atan2(run.x, run.y)
			var n: int = way["treads"]
			var one := (pts[-1] - pts[0]) / n
			way["foot"] = pts[0]
			way["from"] = 0.0            # (how far past that foot the slope begins, and ends)
			way["to"] = way["run"]
			if w.has("ends"):
				way["ends"] = w["ends"]          # (known: nothing to look for; sw_inside.gd has them by twos already)
			elif one.y <= TWO and n % 2 == 0:
				# (every other tread, from the first: as deep and as high as two, each with one of them in its middle)
				way["two"] = true
				way["treads"] = n / 2
				way["foot"] = pts[0] - 0.5 * one
				way["from"] = 0.5 * way["run"] / n
				way["to"] += way["from"]
				way["mids"] = {n / 2: 0.5 * FOOT + LIP - way["from"]}      # (on the landing a foot goes no nearer its edge than this)
			way["deep"] = run.length() / way["treads"]
			way["high"] = (pts[-1].y - pts[0].y) / way["treads"]
		ways.append(way)


# ---- laid into the graph

## nodes that are only there to go by a way (where one that winds was gone by in straight lines) set on its own line
func put_on(nodes: Dictionary, ids: Array[String]) -> void:
	for id: String in ids:
		var p: Vector3 = nodes[id]["pos"]
		var best := NEAR
		for w: Dictionary in ways:
			var near := _nearest(w, p)
			if near["off"] < best:
				best = near["off"]
				nodes[id]["pos"] = near["at"]


## nodes that are to be before a smooth way begins, but lie on it already, set where it begins
func put_before(nodes: Dictionary, ids: Array) -> void:
	for id: String in ids:
		for w: Dictionary in ways:
			var near := _nearest(w, nodes[id]["pos"]) if w["treads"] == 0 else {"off": INF}
			if near["off"] < w["half"] and near["s"] > 0.0 and near["s"] < 0.5 * w["cum"][-1]:
				nodes[id]["pos"] = w["pts"][0]
				break


## every edge that goes by a way gets it: edge["via"], what comes after its first node, [[a point, what the leg to it is on]
## ...], the last without a point: the leg to its other node
func lay(nodes: Dictionary) -> void:
	for a: String in nodes:
		if nodes[a]["snap"]:
			continue
		for e: Dictionary in nodes[a]["edges"]:
			var b: Dictionary = nodes[e["to"]]
			var inside: bool = nodes[a].has("inside") or b.has("inside")
			if inside and not (nodes[a].has("stair") and b.has("stair")):
				continue                 # (indoors only the way from a stair's foot to its top goes by a stair: sw_inside.gd)
			if not b["snap"]:
				var via := _via(nodes[a]["pos"], b["pos"], inside)
				if not via.is_empty():
					e["via"] = via


func _via(a: Vector3, b: Vector3, inside: bool) -> Array:
	var best := INF
	var out := []
	for i in ways.size():
		var w := ways[i]
		if w["inside"] != inside:
			continue
		var na := _nearest(w, a)
		var nb := _nearest(w, b)
		var some := absf(nb["s"] - na["s"])
		if some < maxf(1.0, MOST * a.distance_to(b)) or na["off"] + nb["off"] >= best:
			continue
		best = na["off"] + nb["off"]
		out = []
		var up := 1 if nb["s"] > na["s"] else -1
		var cum: PackedFloat32Array = w["cum"]
		var line: Array = [na["at"]]
		for k: int in (range(cum.size()) if up > 0 else range(cum.size() - 1, -1, -1)):
			if (cum[k] - na["s"]) * up > 0.01 and (nb["s"] - cum[k]) * up > 0.01:
				line.append((w["pts"] as PackedVector3Array)[k])
		line.append(nb["at"])
		var from_node := (line[0] as Vector3).distance_to(a) < 0.06
		var to_node := (line[-1] as Vector3).distance_to(b) < 0.06
		for k in line.size():
			if k == 0 and from_node:
				continue
			var on: Variant = null
			if k > 0 and w["treads"] > 0:
				on = {"way": i, "up": up}
			elif k > 0:
				var d: Vector3 = line[k] - line[k - 1]
				on = {"way": i, "slope": d.y / Vector2(d.x, d.z).length(), "heads": atan2(d.x, d.z)}
			out.append([null if k == line.size() - 1 and to_node else line[k], on])
		if not to_node:
			out.append([null, null])
	return out if not out.is_empty() else _across(a, b)


## where a level edge goes over a stair from side to side
func _across(a: Vector3, b: Vector3) -> Array:
	if absf(a.y - b.y) > 0.5:
		return []
	for i in ways.size():
		var w := ways[i]
		if w["treads"] == 0 or w["inside"]:
			continue
		var from := _in(w, a)
		var to := _in(w, b)
		var t0 := 0.0
		var t1 := 1.0
		for lim: Array in [[from.x, to.x, -w["half"], w["half"]], [from.y, to.y, w["from"] + 0.2, w["to"] - 0.2]]:
			var d: float = lim[1] - lim[0]
			if absf(d) < 1e-4:
				if lim[0] < lim[2] or lim[0] > lim[3]:
					t1 = -1.0
				continue
			var u0: float = (lim[2] - lim[0]) / d
			var u1: float = (lim[3] - lim[0]) / d
			t0 = maxf(t0, minf(u0, u1))
			t1 = minf(t1, maxf(u0, u1))
		if (t1 - t0) * a.distance_to(b) < 0.3 or [t0, t1].any(func(t: float) -> bool: return absf(a.lerp(b, t).y - _plane(w, _in(w, a.lerp(b, t)).y)) > LEVEL):
			continue
		var out := []
		if t0 > 0.0:
			out.append([a.lerp(b, t0), null])
		out.append([a.lerp(b, t1) if t1 < 1.0 else null, {"way": i, "up": 0}])
		if t1 < 1.0:
			out.append([null, null])
		return out
	return []


## the nearest a way comes to a point, seen from above, where it is as high as that: {at, s: so far along it, off}
func _nearest(w: Dictionary, p: Vector3) -> Dictionary:
	var pts: PackedVector3Array = w["pts"]
	var out := {"at": p, "s": 0.0, "off": INF}
	for i in pts.size() - 1:
		var a := pts[i]
		var d := pts[i + 1] - a
		var t0 := 0.0
		var t1 := 1.0
		if absf(d.y) > 1e-4:
			var u0 := (p.y - LEVEL - a.y) / d.y
			var u1 := (p.y + LEVEL - a.y) / d.y
			t0 = maxf(0.0, minf(u0, u1))
			t1 = minf(1.0, maxf(u0, u1))
		elif absf(a.y - p.y) > LEVEL:
			continue
		if t0 > t1:
			continue
		var t := clampf(((p.x - a.x) * d.x + (p.z - a.z) * d.z) / maxf(1e-6, d.x * d.x + d.z * d.z), t0, t1)
		var at := a + d * t
		var off := Vector2(at.x - p.x, at.z - p.z).length()
		if off < out["off"] and off <= NEAR:
			out = {"at": at, "s": (w["cum"] as PackedFloat32Array)[i] + d.length() * t, "off": off}
	return out if out["off"] < INF else {"at": p, "s": 0.0, "off": INF}


# ---- a walk that goes by them

## a route's nodes put after the points a walk has already, and what lies between them; `legs`: the number of a leg's last
## point -> what that leg is on
static func go_by(nodes: Dictionary, route: Array[String], pts: Array[Vector3], snaps: Array[bool], legs: Dictionary) -> void:
	for k in route.size():
		var node: Dictionary = nodes[route[k]]
		if k > 0:
			for e: Dictionary in nodes[route[k - 1]]["edges"]:
				if e["to"] == route[k] and e.has("via"):
					for v: Array in e["via"]:
						if v[1] != null:
							legs[pts.size()] = v[1]
						if v[0] != null:
							pts.append(v[0])
							snaps.append(false)
					break
		pts.append(node["pos"])
		snaps.append(node["snap"])


## how far out to its left one who keeps a metre out from the middle of its way is at each point of it: the lines beside the
## legs meet at their corners. And a leg straight on before a stair, or past it, is the stair's too: one falls in with its steps
func sides(pts: Array[Vector3], legs: Dictionary) -> PackedVector3Array:
	var n := pts.size()
	var out := PackedVector3Array()
	out.resize(n)
	if n < 2:
		return out
	var left := PackedVector3Array()     # of the leg to a point
	var long := PackedFloat32Array()
	left.resize(n)
	long.resize(n)
	for i in range(1, n):
		var d := pts[i] - pts[i - 1]
		long[i] = Vector2(d.x, d.z).length()
		left[i] = Vector3(d.z, 0.0, -d.x) / long[i] if long[i] > 1e-3 else left[i - 1]
	for i in range(n - 1, 0, -1):
		if long[i] <= 1e-3 and i + 1 < n and left[i] == Vector3.ZERO:
			left[i] = left[i + 1]
	left[0] = left[1]
	for i in n:
		var a := left[i]
		var b := left[i + 1] if i + 1 < n else a
		var both := 1.0 + a.dot(b)
		if both < 1e-3:
			continue                     # (straight back: over the middle to its other side)
		var m := (a + b) / both
		var tangent := sqrt(maxf(0.0, m.length_squared() - 1.0))
		if tangent > 1e-3:               # (not past the middle of a short leg, nor far out where it turns sharply)
			var room := 0.45 * minf(long[i], long[i + 1]) / LANE
			m *= minf(1.0, minf(room / tangent, 1.5 / m.length()))
		for k: int in [i, i + 1]:
			if legs.has(k) and (legs[k] as Dictionary).has("way"):
				m *= minf(1.0, maxf(0.0, ways[legs[k]["way"]]["half"] - ROOM) / LANE)
				break
		out[i] = m
	for i: int in legs.keys():
		var on: Dictionary = legs[i]
		if on.get("up", 0) == 0:
			continue
		# (one that is gone up two treads at a time may end a tread short of the floor)
		var step := 0.15 if not ways[on["way"]]["two"] else 0.3
		for k: int in [i - 1, i + 1]:
			if k > 0 and k < n and not legs.has(k) and left[k].dot(left[i]) > ALONG and absf(pts[k].y - pts[k - 1].y) < step:
				legs[k] = on
	return out


# ---- one who walks there

## whether one on a leg that goes by a way, or across it, is on it by now, or next to it
func by(on: Dictionary, p: Vector3) -> bool:
	if not on.has("up"):
		return true
	var w := ways[on["way"]]
	var there := _in(w, p)
	if on["up"] == 0:
		return absf(there.x) < w["half"]
	return there.y > w["from"] - BY * w["deep"] and there.y < w["to"] + BY * w["deep"]


## how high the ground is at a place on a leg that goes by a way, or across it; `y` the leg's own height there
func height(on: Dictionary, p: Vector3, y: float, drawn: bool) -> float:
	if not on.has("up"):
		return y
	var w := ways[on["way"]]
	var there := _in(w, p)
	if on["up"] == 0:
		return lerpf(y, _plane(w, there.y), clampf((w["half"] - absf(there.x)) / SIDE, 0.0, 1.0))
	if not drawn:
		return _plane(w, there.y)
	var foot: float = w["foot"].y
	var ends := _ends(w)
	if there.y <= w["from"] or there.y >= w["to"]:
		return foot + ends[-1 if there.y <= w["from"] else w["treads"]]
	return maxf(foot + ends[-1], _plane(w, there.y))


## what is under one who is there, as its figure is to know it (KCharFigure.climbs)
func climbs(on: Dictionary, p: Vector3) -> Dictionary:
	if not on.has("up"):
		return on if absf(on["slope"]) > 0.02 else {}
	var w := ways[on["way"]]
	var out := {"at": _in(w, p).y, "y": p.y - w["foot"].y, "deep": w["deep"], "high": w["high"], "treads": w["treads"], "heads": w["heads"], "up": on["up"], "ends": _ends(w)}
	if w["two"]:
		out["two"] = true
		if not w["inside"]:
			out["heels"] = true
	if w.has("mids"):
		out["mids"] = w["mids"]
	if w.has("edge"):
		out["edge"] = w["edge"]
	return out


## (how far beside the middle of a stair, and how far past its foot)
static func _in(w: Dictionary, p: Vector3) -> Vector2:
	var foot: Vector3 = w["foot"]
	var dir: Vector3 = w["dir"]
	return Vector2((p.x - foot.x) * dir.z - (p.z - foot.z) * dir.x, (p.x - foot.x) * dir.x + (p.z - foot.z) * dir.z)


## the line through the middles of its treads
static func _plane(w: Dictionary, at: float) -> float:
	return w["foot"].y + clampf(at, w["from"], w["to"]) / w["deep"] * w["high"]


## how high over its foot a stair's ends are: the ground before it (-1), its first tread and its last, and the landing past it.
## Where the landing reaches out over the last tread (w["edge"]) a foot goes in the middle of what is seen of that (w["mids"]),
## or, where that is too little, on the landing
func _ends(w: Dictionary) -> Dictionary:
	if w.has("ends"):
		return w["ends"]
	var n: int = w["treads"]
	var deep: float = w["deep"]
	var high: float = w["high"]
	var out := {-1: w["from"] / deep * high, 0: 0.5 * high, n - 1: (n - 0.5) * high, n: w["to"] / deep * high}
	if floor_at.is_valid():
		for k: int in [-1, 0, n]:
			var y := _found(w, [w["from"] - 0.4, 0.5 * deep, w["to"] + 0.4][mini(k + 1, 2)])
			if absf(y - out[k]) > (SAME if k != 0 else 0.0) and absf(y - out[k]) < 0.3 and (k != 0 or y > out[k]):
				out[k] = y
		if w["two"]:                     # (its landings begin where it ends: sw_citadel_builder.gd)
			if Engine.get_physics_frames() > 2:
				w["ends"] = out
			return out
		var edge: float = w["run"] - LIP     # of the landing
		while edge > w["run"] - LIP - deep and absf(_found(w, edge - 0.02) - out[n]) < SAME:
			edge -= 0.02
		var seen: float = edge - (w["run"] - LIP - deep)
		if seen < deep - 0.05:
			w["edge"] = edge
			w["mids"] = {n - 1: 0.5 * (seen - deep) - 0.02 if seen >= FOOT else maxf(0.0, seen + 0.5 * FOOT - 0.5 * deep)}
			if seen < FOOT:
				out[n - 1] = out[n]
	if Engine.get_physics_frames() > 2:  # (before that no ray meets anything)
		w["ends"] = out
	return out


## how high over a stair's foot the floor is so far past it (NAN: none is found)
func _found(w: Dictionary, at: float) -> float:
	return floor_at.call(w["foot"] + w["dir"] * at + Vector3(0.0, _plane(w, at) - w["foot"].y, 0.0)) - w["foot"].y
