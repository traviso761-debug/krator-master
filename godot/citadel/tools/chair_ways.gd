extends SceneTree
## THE SULTAN'S CHAIR'S WAYS (data/chair.json): two men abreast with a yoke between them do not go where one man goes. The whole citadel is built without its light and flooded once more by a
## body as broad as they are (krator/walk_audit.gd), only through the passages the plan keeps wide enough for a litter; on that floor the shortest way with room about it is looked for
## from each place the chair is set down to each other (cd_sim_plan.gd CHAIR, CARRIED), and then pulled as smooth as a rail, since the bearers run on it like wheels: one pair before, one behind.
##   python3 tools/harness.py lock --lane auto --stall 240 --desc "chair" -- godot --headless --path godot -s res://citadel/tools/chair_ways.gd -- --no-gi --no-people [--out=<file>] [--say]
const Plan := preload("res://citadel/cd_plan.gd")
const SimPlan := preload("res://citadel/cd_sim_plan.gd")
const Floors := preload("res://citadel/tools/floors.gd")
const Audit := preload("res://krator/walk_audit.gd")
const BROAD := 0.79                          # half of what two men and the yoke's ends take
const STEP := 0.25
const ROOM := [[1.15, 1.0], [1.55, 0.35]]    # a body so broad does not fit here: a metre costs so much more
const CLEAR := 1.42                          # the poles' ends when it is turned: nothing nearer than this where there is a choice
const HALF := 1.05                           # from the chair's middle to either pair
const PACE := 3.43                           # metres a game minute: four fifths of a walk
const HOIST := Vector3(-18.0, 0.0, 177.0)
const DOWN := 4.5
const UP := 11.9
## where else it may go: other ways as broad, that the plan does not keep for it; and the throne's back door, which is the end of a way and never the middle of one
const ALSO := [["rills.garden", "waiting.loggia"], ["feast.hall", "feast.balcony"], ["night.garden", "night.kiosk"], ["court.yard", "talar.loggia"], ["dome.hall", "night.garden"]]
const NOT := [["night.garden", "dome.rotunda"]]
## the ground under the household's steps is a garden of its own: one comes to it over the foot of the ramp, and not through the rest
const APART := {"night.bank": {"id": "night.bank", "zone": "night", "y": -1.2, "open": true, "poly": [Vector2(-157, 80), Vector2(-108, 80), Vector2(-108, 104), Vector2(-118.2, 104), Vector2(-118.2, 110.4),
	Vector2(-124.2, 110.4), Vector2(-124.2, 106.6), Vector2(-131.2, 106.6), Vector2(-133.6, 104), Vector2(-157, 104)]}}
const OVER := [["rills.garden", "night.bank", Vector2(-121.2, 109.8), 5.0, 2.6]]
const END := "decree.hall"

var host: Node3D = null
var frame := 0
var out := "res://citadel/data/chair.json"
var a: RefCounted = null
var space: PhysicsDirectSpaceState3D = null
var spots := {}                              # where the chair is set down -> Vector3
var hall := {}                               # room -> record
var doors: Array = []                        # [room, room, Vector2]
var trips: Array = []                        # [from, to, [Vector3 …], [gate …]]: the ends and the doors between; a gate: [Vector3 before it, Vector3 behind it]
var segs: Array = []
var yards := {}                              # the open rooms on the way: all of their ground is tried
var trod := {}                               # where people walk (data/walk.json), by the metre: the chair keeps to their ways out of doors


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--out="):
			out = q.get_slice("=", 1)
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	space = host.get_viewport().get_world_3d().direct_space_state
	a = Audit.new()
	a.call("setup", space, {"step": STEP, "r": BROAD, "h": 2.1})
	a.call("skip_moving", host)
	for id: String in APART:
		hall[id] = (APART[id] as Dictionary).duplicate()
		hall[id]["poly"] = PackedVector2Array(APART[id]["poly"])
	for r: Dictionary in Plan.rooms():
		hall[r["id"]] = r
	doors.append_array(OVER)
	for l: Array in Plan.LINKS:
		if str(l[6]) != "hoist" and not [l[0], l[1]] in NOT and ((l[8] as Dictionary).get("litter", false) or [l[0], l[1]] in ALSO):
			doors.append([l[0], l[1], Vector2(l[2], l[3]), float(l[4]), float((l[8] as Dictionary).get("deep", 1.2))])
	for id: String in SimPlan.CHAIR:
		var q: Array = SimPlan.CHAIR[id]["at"]
		var w: Vector3 = Plan.frame(q[0]) * Vector3(q[1], 0.0, q[2])
		var f: Dictionary = a.call("floor_at", w.x, w.z, w.y, 2.0, 1.6)
		spots[id] = Vector3(w.x, float(f.get("y", w.y)), w.z)
	spots["@down"] = Vector3(HOIST.x + 2.75, DOWN, HOIST.z)
	spots["@up"] = Vector3(HOIST.x + 2.75, UP, HOIST.z)
	trips.append(["home", "@up"] + _chain("home", "@up"))
	for q: Array in SimPlan.CARRIED:
		var b := "@down" if q[0] == "home" else str(q[0])
		trips.append([b, q[1]] + _chain(b, q[1]))
	for t: Array in trips:
		for j in (t[2] as Array).size() - 1:
			segs.append([t[2][j], t[2][j + 1]])
	a.set("inside", func(p: Vector3) -> bool:
		for id: String in yards:
			if (yards[id] as Rect2).has_point(Vector2(p.x, p.z)):
				return true
		for s: Array in segs:
			if _off(p, s[0], s[1]) < 8.5:
				return true
		return false)
	a.call("flood", spots.values(), 1500000)
	var pos: PackedVector3Array = a.get("pos")
	print("chair: %d cells for so broad a body" % pos.size())
	_weigh()
	var o := {"half": HALF, "hoist": [HOIST.x, HOIST.z], "at": {}, "ways": {}}
	var bad := 0
	for t: Array in trips:
		var w := _way(t[0], t[1], t[3])
		if w.is_empty():
			print("chair: no way from %s to %s; it comes as far as %s" % [t[0], t[1], _reach(t)])
			bad += 1
			continue
		var name := "%s>%s" % [t[0], t[1]]
		var hits := _fits(w)
		var long := 0.0
		for j in w.size() - 1:
			long += w[j].distance_to(w[j + 1])
		print("chair: %-14s %4d m, %3d minutes, %3d points, its sharpest bend %s%s" % [name, int(long), int(long / PACE), w.size(), _bend(w), "" if hits.is_empty() else ", TOUCHES " + ", ".join(hits)])
		if str(t[0]).begins_with("@"):
			w.insert(0, Vector3(HOIST.x, w[0].y, HOIST.z))
		if str(t[1]).begins_with("@"):
			w.append(Vector3(HOIST.x, w[w.size() - 1].y, HOIST.z))
		o["ways"][name] = Array(w).map(func(p: Vector3) -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)])
	for id: String in SimPlan.CHAIR:
		var p: Vector3 = spots[id]
		o["at"][id] = [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01)]
		var cy := CylinderShape3D.new()
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cy
		q.exclude = a.get("skip")
		var back := float((SimPlan.CHAIR[id] as Dictionary).get("back", 0.0))
		if back > 0.0:
			p = _back(o["ways"], id, back)
		for e: Array in [[1.42, 1.2, 0.95], [1.62, 0.2, 1.58]]:
			cy.radius = e[0]
			cy.height = e[1]
			q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, e[2], 0))
			for h: Dictionary in space.intersect_shape(q, 4):
				var s: Dictionary = a.call("_what", h)
				print("chair: at %s it cannot be turned about for %s %s round %s" % [id, str(s.get("body", "?")).get_file(), (s.get("size", Vector3.ZERO) as Vector3).snappedf(0.01), (s.get("at", Vector3.ZERO) as Vector3).snappedf(0.01)])
				bad += 1
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(o).replace("],\"", "],\n\"") + "\n")
	f.close()
	print("chair: written, %d ways, %d wanting" % [(o["ways"] as Dictionary).size(), bad])
	quit(1 if bad > 0 else 0)
	return true


static func _off(p: Vector3, s: Vector3, e: Vector3) -> float:
	var q := Vector2(p.x, p.z)
	return q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(s.x, s.z), Vector2(e.x, e.z)))


func _room_of(p: Vector3) -> String:
	var best := ""
	var d := 9.0
	for id: String in hall:
		var r: Dictionary = hall[id]
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["poly"]) and absf(float(r["y"]) - p.y) < d:
			d = absf(float(r["y"]) - p.y)
			best = id
	return best


## from door to door through the plan: the ends, and the middles of the doors between them
func _chain(from: String, to: String) -> Array:
	var s: Vector3 = spots[from]
	var e: Vector3 = spots[to]
	var ra := _room_of(s)
	var rb := _room_of(e)
	var best := {ra: 0.0}
	var at := {ra: Vector2(s.x, s.z)}
	var via := {}
	var open := [ra]
	while not open.is_empty():
		open.sort_custom(func(x: String, y: String) -> bool: return float(best[x]) < float(best[y]))
		var r: String = open.pop_front()
		if r == rb:
			break
		for d: Array in doors:
			var o := str(d[1]) if d[0] == r else str(d[0]) if d[1] == r else ""
			if o == "" or END in [r, o] and not END in [ra, rb]:
				continue
			var c: float = float(best[r]) + (at[r] as Vector2).distance_to(d[2])
			if not best.has(o) or c < float(best[o]) - 0.01:
				best[o] = c
				at[o] = d[2]
				via[o] = [r, d]
				if not open.has(o):
					open.append(o)
	if not best.has(rb):
		print("chair: the plan has no doors from %s (%s) to %s (%s)" % [from, ra, to, rb])
		return [[s, e], []]
	var gates: Array = []
	var l: Array = [e]
	var names := [rb]
	var r := rb
	while via.has(r):
		var q: Array = via[r]
		var m: Vector2 = q[1][2]
		l.append(Vector3(m.x, s.y, m.y))
		if float(q[1][3]) < 4.5:      # (through a door one goes straight, and has to be straight before it)
			var n := _across(m, q[0], r) * maxf(0.95, float(q[1][4]) * 0.5 + 0.40)
			gates.append([m - n, m + n])
		r = q[0]
		names.append(r)
	for id: String in names:
		if hall[id].get("open", false):
			var b := Rect2((hall[id]["poly"] as PackedVector2Array)[0], Vector2.ZERO)
			for q: Vector2 in hall[id]["poly"]:
				b = b.expand(q)
			yards[id] = b.grow(1.0)
	l.append(s)
	l.reverse()
	names.reverse()
	gates.reverse()
	print("chair: %s to %s by %s" % [from, to, ", ".join(names)])
	return [l, gates]


## square to the wall a door is in, from the room one comes from into the next
func _across(m: Vector2, a_room: String, b_room: String) -> Vector2:
	var best := Vector2.RIGHT
	var d := INF
	for id: String in [a_room, b_room]:
		var P: PackedVector2Array = hall[id]["poly"]
		for i in P.size():
			var q := Geometry2D.get_closest_point_to_segment(m, P[i], P[(i + 1) % P.size()])
			if q.distance_to(m) < d:
				d = q.distance_to(m)
				best = (P[(i + 1) % P.size()] - P[i]).orthogonal().normalized()
	var c := Vector2.ZERO
	for q: Vector2 in hall[a_room]["poly"]:
		c += q / (hall[a_room]["poly"] as PackedVector2Array).size()
	return best if best.dot(m - c) > 0.0 else -best


## diagonal steps wherever four cells lie together; and what a metre costs where there is little room
func _weigh() -> void:
	var pos: PackedVector3Array = a.get("pos")
	var star: AStar3D = a.get("star")
	var W: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/walk.json"))
	for e: Array in W["edge"]:
		var s := Vector3(W["node"][int(e[0])][0], W["node"][int(e[0])][1], W["node"][int(e[0])][2])
		var t := Vector3(W["node"][int(e[1])][0], W["node"][int(e[1])][1], W["node"][int(e[1])][2])
		var n := maxi(1, ceili(s.distance_to(t) / 0.8))
		for i in n + 1:
			var p := s.lerp(t, float(i) / n)
			trod[Vector2i(floori(p.x), floori(p.z))] = true
	var cap := CapsuleShape3D.new()
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.exclude = a.get("skip")
	q.margin = 0.0
	for i in pos.size():
		var e: int = a.call("_find", Vector2i(roundi(pos[i].x / STEP) + 1, roundi(pos[i].z / STEP)), pos[i].y, 0.4)
		if e >= 0 and star.are_points_connected(i, e):
			for s: int in [1, -1]:
				var n: int = a.call("_find", Vector2i(roundi(pos[i].x / STEP), roundi(pos[i].z / STEP) + s), pos[i].y, 0.4)
				var c: int = a.call("_find", Vector2i(roundi(pos[i].x / STEP) + 1, roundi(pos[i].z / STEP) + s), pos[i].y, 0.5)
				if n >= 0 and c >= 0 and star.are_points_connected(i, n) and star.are_points_connected(n, c) and star.are_points_connected(e, c):
					star.connect_points(i, c)
		var w := 1.0
		for r: Array in ROOM:
			cap.radius = r[0]
			cap.height = maxf(1.9, 2.0 * float(r[0]) + 0.02)
			q.transform = Transform3D(Basis.IDENTITY, pos[i] + Vector3(0, 0.36 + cap.height * 0.5, 0))
			if not space.intersect_shape(q, 1).is_empty():
				w += float(r[1])
		for id: String in yards:
			if (yards[id] as Rect2).has_point(Vector2(pos[i].x, pos[i].z)):
				var on := false
				for d: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					on = on or trod.has(Vector2i(floori(pos[i].x), floori(pos[i].z)) + d)
				w += 0.0 if on else 1.6
				for d: Vector2 in [Vector2(0.85, 0), Vector2(-0.85, 0), Vector2(0, 0.85), Vector2(0, -0.85)]:      # (and not along the edge of a raised walk, one foot up and one down)
					var g: Dictionary = a.call("floor_at", pos[i].x + d.x, pos[i].z + d.y, pos[i].y, 0.9, 0.9)
					w += 1.3 if g.is_empty() or absf(float(g["y"]) - pos[i].y) > 0.24 else 0.0
				break
		star.set_point_weight_scale(i, w)


func _cell(p: Vector3) -> int:
	return a.call("near", p, 0.9, 0.8)


## as far as one gets: the last door of the chain the flood has been at
func _reach(t: Array) -> String:
	var s := _cell(spots[t[0]])
	if s < 0:
		return "nowhere: it cannot stand where it starts"
	var star: AStar3D = a.get("star")
	var last := "its own room"
	for p: Vector3 in (t[2] as Array).slice(1):
		var got := ""
		for y: float in [4.5, 5.7, 11.9, 0.9, -1.2, -1.5, 0.8, 1.5, 2.5, 0.0, -0.3, 1.4]:
			var c: int = a.call("near", Vector3(p.x, y, p.z), 1.6, 1.0)
			if c >= 0 and not star.get_id_path(s, c).is_empty():
				got = "(%.1f, %.1f, %.1f)" % [p.x, y, p.z]
				break
		if got == "":
			return last + ", not to (%.1f, %.1f)" % [p.x, p.z]
		last = got
	return last


## the way: along the cells from door to door, then pulled taut and smooth in small steps, none of them through anything
func _way(from: String, to: String, gates: Array) -> PackedVector3Array:
	var star: AStar3D = a.get("star")
	var ends: Array = [spots[from]]
	for g: Array in gates:
		for e: Vector2 in g:
			var y: float = (ends[ends.size() - 1] as Vector3).y
			var c := _under(e, y)
			if c == Vector3.INF:
				print("chair: %s>%s: no floor at the door (%.1f, %.1f), looked for near %.1f" % [from, to, e.x, e.y, y])
				return PackedVector3Array()
			ends.append(c)
	ends.append(spots[to])
	var parts: Array = []
	for j in ends.size() - 1:
		if j % 2 == 1:
			parts.append(PackedVector3Array([ends[j], ends[j + 1]]))
			continue
		var i := _cell(ends[j])
		var k := _cell(ends[j + 1])
		if i < 0 or k < 0:
			print("chair: %s>%s: no room to stand at (%.1f, %.1f, %.1f)" % [from, to, ends[j if i < 0 else j + 1].x, ends[j if i < 0 else j + 1].y, ends[j if i < 0 else j + 1].z])
			return PackedVector3Array()
		var part := star.get_point_path(i, k)
		if part.is_empty():
			print("chair: %s>%s: no way between (%.1f, %.1f, %.1f) and (%.1f, %.1f, %.1f)" % [from, to, ends[j].x, ends[j].y, ends[j].z, ends[j + 1].x, ends[j + 1].y, ends[j + 1].z])
			return PackedVector3Array()
		if part.size() < 2:
			part = PackedVector3Array([ends[j], ends[j + 1]])
		part[0] = ends[j]
		part[part.size() - 1] = ends[j + 1]
		parts.append(part)
	for g: Array in [[1.0, 300], [0.5, 220]]:
		_pull(parts, g[0], g[1])
	var p := PackedVector3Array()
	for j in parts.size():
		p.append_array(parts[j] if j == 0 else (parts[j] as PackedVector3Array).slice(1))
	return _thin(p)


## the string of all the parts drawn taut and smooth, a knot every d metres; the straight ones (through the doors) and where they join stay as they are
func _pull(parts: Array, d: float, turns: int) -> void:
	var p := PackedVector3Array()
	var held := PackedByteArray()
	var from := PackedInt32Array()
	for j in parts.size():
		var part := _every(parts[j], d)
		from.append(maxi(0, p.size() - 1))
		for q in part.size():
			if q > 0 or j == 0:
				p.append(part[q])
				held.append(1 if j % 2 == 1 or q == 0 or q == part.size() - 1 else 0)
			else:
				held[p.size() - 1] = 1
	var n := p.size()
	from.append(n - 1)
	var cap := CapsuleShape3D.new()
	cap.radius = CLEAR
	cap.height = 2.0 * CLEAR + 0.02
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.exclude = a.get("skip")
	q.margin = 0.0
	for turn in turns:
		var worst := 0.0
		for kk in range(1, n - 1):
			var k := kk if turn % 2 == 0 else n - 1 - kk
			if held[k] == 1:
				continue
			var was := p[k]
			var mid := (p[k - 1] + p[k + 1]) * 0.5
			if k > 1 and k < n - 2 and turn >= 30:      # (not only taut: a bend is spread out over its neighbours, or a pair of men would have to turn on the spot)
				mid = (p[k - 1] + p[k + 1]) * (2.0 / 3.0) - (p[k - 2] + p[k + 2]) / 6.0
			var to_mid := mid - was
			to_mid.y = 0.0
			var side := p[k + 1] - p[k - 1]
			side = Vector3(side.z, 0.0, -side.x).normalized()
			q.transform = Transform3D(Basis.IDENTITY, was + Vector3(0, 0.36 + CLEAR + 0.01, 0))
			var push := Vector3.ZERO
			var by := space.get_rest_info(q)      # (away from whatever stands too near)
			if not by.is_empty():
				var m: Vector3 = by["normal"]
				var gap := Vector2(by["point"].x - was.x, by["point"].z - was.z).length()
				push = side * clampf(side.dot(Vector3(m.x, 0.0, m.z)), -1.0, 1.0) * clampf((CLEAR - gap) * 0.5, 0.02, 0.16)
			var tilt := _tilt(was, side)
			for f: float in [1.0, 0.4]:
				var to_p := was + to_mid * f * (0.4 if push != Vector3.ZERO else 1.0) + push * f
				var fl: Dictionary = a.call("floor_at", to_p.x, to_p.z, was.y, 0.8, 0.8)
				if fl.is_empty():
					continue
				to_p.y = fl["y"]
				if _tilt(to_p, side) > maxf(0.13, tilt + 0.001):      # (not onto the edge of a raised walk, one foot up and one down)
					continue
				if a.call("fits", to_p) and (d > 0.7 or a.call("fits", (to_p + p[k - 1]) * 0.5) and a.call("fits", (to_p + p[k + 1]) * 0.5)):
					p[k] = to_p
					worst = maxf(worst, was.distance_to(to_p))
					break
		if worst < 0.003:
			break
	for j in parts.size():
		parts[j] = p.slice(from[j], from[j + 1] + 1)


## by how much the floor on one side of the way lies higher than on the other
func _tilt(p: Vector3, side: Vector3) -> float:
	var y: Array = []
	for s: float in [-0.62, 0.62]:
		var f: Dictionary = a.call("floor_at", p.x + side.x * s, p.z + side.z * s, p.y, 0.8, 0.8)
		y.append(float(f.get("y", p.y - 0.8)))
	return absf(float(y[0]) - float(y[1]))


## the floor at a place the plan names without its height: the flood's nearest cell there, at whatever level it lies closest to where one comes from
func _under(e: Vector2, y: float) -> Vector3:
	var best := Vector3.INF
	for j in 33:
		var dy := 0.4 * ceilf(j * 0.5) * (1.0 if j % 2 == 0 else -1.0)
		var c: int = a.call("near", Vector3(e.x, y + dy, e.y), 0.5, 0.45)
		if c >= 0:
			var f: Dictionary = a.call("floor_at", e.x, e.y, (a.get("pos") as PackedVector3Array)[c].y, 0.8, 0.8)
			if not f.is_empty():
				best = Vector3(e.x, f["y"], e.y)
				break
	return best


## the same line with a point every so many metres, on the floor
func _every(l: PackedVector3Array, d: float) -> PackedVector3Array:
	var o := PackedVector3Array([l[0]])
	var long := 0.0
	for j in l.size() - 1:
		long += l[j].distance_to(l[j + 1])
	var n := maxi(1, roundi(long / d))
	var step := long / n
	var acc := 0.0
	var due := step
	for j in l.size() - 1:
		var s := l[j].distance_to(l[j + 1])
		while due <= acc + s + 1e-6 and o.size() < n:
			var w := l[j].lerp(l[j + 1], clampf((due - acc) / maxf(s, 1e-6), 0.0, 1.0))
			var f: Dictionary = a.call("floor_at", w.x, w.z, w.y, 0.6, 0.6)
			if not f.is_empty():
				w.y = f["y"]
			o.append(w)
			due += step
		acc += s
	o.append(l[l.size() - 1])
	return o


## without the points that lie on the line between the others
static func _thin(l: PackedVector3Array) -> PackedVector3Array:
	var o := PackedVector3Array([l[0]])
	var i := 0
	while i < l.size() - 1:
		var j := i + 1
		while j + 1 < l.size() and l[i].distance_to(l[j + 1]) < 14.0:
			var ok := true
			for k in range(i + 1, j + 1):
				ok = ok and Geometry3D.get_closest_point_to_segment(l[k], l[i], l[j + 1]).distance_to(l[k]) < 0.022
			if not ok:
				break
			j += 1
		o.append(l[j])
		i = j
	return o


## the tightest circle it goes round, and where
func _bend(w: PackedVector3Array) -> String:
	var p := _every(w, 0.7)
	var best := INF
	var at := Vector3.ZERO
	for j in range(1, p.size() - 1):
		var u := Vector2(p[j].x - p[j - 1].x, p[j].z - p[j - 1].z)
		var v := Vector2(p[j + 1].x - p[j].x, p[j + 1].z - p[j].z)
		var t := absf(u.angle_to(v))
		if t > 0.01 and u.length() / t < best:
			best = u.length() / t
			at = p[j]
	return "%.1f m round (%.1f, %.1f, %.1f)" % [best, at.x, at.y, at.z]


## so many metres before the end of the way to it
static func _back(ways: Dictionary, id: String, m: float) -> Vector3:
	for nm: String in ways:
		if nm.ends_with(">" + id):
			var w: Array = ways[nm]
			for j in range(w.size() - 1, 0, -1):
				var s := Vector3(w[j][0], w[j][1], w[j][2])
				var e := Vector3(w[j - 1][0], w[j - 1][1], w[j - 1][2])
				if s.distance_to(e) >= m:
					return s.move_toward(e, m)
				m -= s.distance_to(e)
	return Vector3.ZERO


## the men, the poles and the chair with him in it, taken along it every third of a metre: what they touch
func _fits(w: PackedVector3Array) -> Array:
	var p := _every(w, 0.3)
	var hits := {}
	var box := BoxShape3D.new()
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = box
	q.exclude = a.get("skip")
	var m := int(HALF / 0.3)
	for j in range(m, p.size() - m):
		var f := p[j + m]
		var b := p[j - m]
		var y := atan2(f.x - b.x, f.z - b.z)
		for e: Array in [[f, Vector3(1.4, 1.3, 0.5), 1.15], [b, Vector3(1.4, 1.3, 0.5), 1.15], [(f + b) * 0.5, Vector3(1.34, 0.12, 2.94), 1.58], [(f + b) * 0.5, Vector3(1.15, 1.45, 1.2), 1.60]]:
			box.size = e[1]
			q.transform = Transform3D(Basis(Vector3.UP, y), (e[0] as Vector3) + Vector3(0, e[2], 0))
			for h: Dictionary in space.intersect_shape(q, 4):
				var s: Dictionary = a.call("_what", h)
				var t := "%s %s round %s" % [str(s.get("body", "?")).get_file(), (s.get("size", Vector3.ZERO) as Vector3).snappedf(0.01), (s.get("at", Vector3.ZERO) as Vector3).snappedf(0.01)]
				if not hits.has(t):
					hits[t] = " (from %s)" % p[j].snappedf(0.1)
	return hits.keys().map(func(s: String) -> String: return s + str(hits[s])).slice(0, 9)
