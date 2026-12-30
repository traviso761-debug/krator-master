extends RefCounted
## THE CITADEL'S FLOORS AS A BODY FINDS THEM: flooded from one place by the physics that carries the visitor (krator/walk_audit.gd), and every passage of the plan
## (cd_plan.gd LINKS) tried. A grid of half a metre does not go through a door ninety centimetres wide nor up a winding stair, though a body does: where the coarse
## flood stops at a passage, that passage alone is flooded again on a grid four times as fine, and what lies behind it from there.
## Used by tests/citadel_walk_test.gd and by tools/make_walk.gd, which cuts the residents' ways out of it.
const Plan := preload("res://citadel/cd_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Place := preload("res://citadel/cd_place.gd")
const FINE := 0.125
const MOST := 1200000
## passages that take their time: how far one walks in them
const LONG := {"chasm.hill chasm.floor": 200.0}

var a: RefCounted = null      # the whole flood
var space: PhysicsDirectSpaceState3D = null
var tree: Node = null
var rooms := {}      # id -> its record in the plan, of the zones that are built
var links: Array = []      # [link, side in its first room, side in its second]
var ways := {}      # no. in `links` -> the way through it, found on the fine grid
var fine_ways := 0
var down := false      # down the steps to the road as well (the residents' ways end at the lake porch: cd_steps.gd has its own)


func setup(host: Node, built: Dictionary) -> void:
	tree = host
	space = host.get_viewport().get_world_3d().direct_space_state
	a = Audit.new()
	a.call("setup", space)
	a.call("skip_moving", host)
	a.set("inside", func(p: Vector3) -> bool: return within_walls(p) or down and Place.on_steps(p.x, p.z, 0.6))
	for r: Dictionary in Plan.rooms():
		if built.has(r["zone"]):
			rooms[r["id"]] = r
	for q: Array in Plan.LINKS:
		if str(q[6]) != "hoist" and rooms.has(q[0]) and rooms.has(q[1]):
			links.append([q, side(q, rooms[q[0]], rooms[q[1]]), side(q, rooms[q[1]], rooms[q[0]])])


## is that inside? The walls with their towers, the forework down to the town's road, and a piece of either road before the two gates the carts use:
## at the end of those pieces one is out of doors, and it says so (tests/citadel_walk_test.gd OUT)
static func within_walls(p: Vector3) -> bool:
	if p.y < -31.0 or p.z < -48.0:
		return false
	if absf(p.x) < 214.0 and p.z < (250.5 if p.y > 5.0 else 246.8):
		return true
	return p.z < 262.0 and absf(p.x - 174.0) < 14.0 or p.x > -236.0 and p.x < 0.0 and absf(p.z - 197.0) < 14.0


## everything that can be got to from there, through narrow doors and up winding stairs as well
func flood(seeds: Array) -> void:
	a.call("flood", seeds, MOST)
	var again := true
	while again:
		again = false
		for j in links.size():
			if ways.has(j) or (ends(j, 0).is_empty() and ends(j, 1).is_empty()) or not through(j).is_empty():
				continue
			var f := _fine(j)
			var way := through(j, f)
			if way.is_empty():
				continue
			ways[j] = way
			fine_ways += 1
			again = _take(f) or again


## whatever of a fine flood lies on the coarse grid and nobody had been to: from there it goes on. -> whether there was any
func _take(f: RefCounted) -> bool:
	var more := false
	var step: float = a.get("step")
	for p: Vector3 in (f.get("pos") as PackedVector3Array):
		var c := Vector2i(roundi(p.x / step), roundi(p.z / step))
		if absf(p.x - c.x * step) + absf(p.z - c.y * step) < 0.02 and int(a.call("_find", c, p.y, 0.3)) < 0:
			more = int(a.call("flood", [p + Vector3(0, 0.03, 0)], MOST)) > 0 or more
	return more


## does somebody who stands where the coarse flood came get his eye within `far` of that place?
func met(p: Vector3, far: float, f: RefCounted = null) -> bool:
	if f == null:
		f = a
	var pos: PackedVector3Array = f.get("pos")
	for i: int in (f.call("around", p - Vector3(0, 1.0, 0), far, maxf(2.6, far)) as PackedInt32Array):
		if (pos[i] + Vector3(0, 1.62, 0)).distance_to(p) < far:
			return true
	return false


## A LANE a metre wide between two shelves is no passage of the plan, and the coarse grid does not go down it though a body does: the floor round about a thing
## nobody came to, on the fine grid, from wherever one had got to. `more` says whether anything new was walked on
var more := false
## (how far round about, where the lane is longer than that: over the trunk, round a ring of the Bowl)
const WIDE := {"chasm.lover": 30.0, "bowl.bench.2": 29.0, "viz.garden.frames": 14.0}


func closer(p: Vector3, far: float, wide := 9.0) -> bool:
	var g := fine(p, wide)
	return g != null and met(p, far, g)


## the floor round about p on the fine grid, walked on from wherever one had got to
func fine(p: Vector3, wide := 9.0) -> RefCounted:
	more = false
	var tall := (wide - 9.0) * 0.3
	var room := AABB(p - Vector3(wide, 5.5 + tall, wide), Vector3(wide * 2.0, 8.0 + tall * 2.0, wide * 2.0))
	var pos: PackedVector3Array = a.get("pos")
	var seeds: Array = []
	for i: int in (a.call("around", p - Vector3(0, 1.0, 0), wide, 4.5 + tall) as PackedInt32Array):
		seeds.append(pos[i] + Vector3(0, 0.05, 0))
	if seeds.is_empty():
		return null
	var f: RefCounted = Audit.new()
	f.call("setup", space, {"step": FINE})
	f.call("skip_moving", tree)
	f.set("inside", func(q: Vector3) -> bool: return room.has_point(q) and within_walls(q))
	f.call("flood", seeds, 400000 if wide < 10.0 else MOST)
	more = _take(f)
	return f


func climbs(j: int) -> bool:
	var q: Array = links[j][0]
	return str(q[6]) in ["stair", "ramp", "bridge", "spiral"] or float((q[8] as Dictionary).get("run", 0.0)) > 0.0


## the cells of a flood on which a passage begins (e 0: in its first room, 1: in its second). Before a door that is the one at the door. A stair's mark in the plan is
## its head or its well, and its foot is somewhere in the other room: there it is all the floor of that room's own level round about
## (a room that is all slope has no floor of its own height at its door)
const SLOPING := ["bowl.rings"]


func ends(j: int, e: int, f: RefCounted = null) -> PackedInt32Array:
	if f == null:
		f = a
	var q: Array = links[j][0]
	var r: Dictionary = rooms[q[e]]
	var out := PackedInt32Array()
	if not climbs(j):      # (on its own side of the door: the nearest cell may be a yard away through the wall)
		var least := INF
		for i: int in (f.call("around", links[j][1 + e], 1.4, 1.0) as PackedInt32Array):
			var p: Vector3 = (f.get("pos") as PackedVector3Array)[i]
			var d := p.distance_squared_to(links[j][1 + e])
			if d < least and within(r["poly"], Vector2(p.x, p.z), 0.2):      # (in the room, not on its threshold)
				least = d
				out = PackedInt32Array([i])
		return out
	if SLOPING.has(q[e]):
		for i: int in (f.call("around", Vector3(float(q[2]), float(r["y"]) + 4.0, float(q[3])), 5.0, 7.0) as PackedInt32Array):
			var p: Vector3 = (f.get("pos") as PackedVector3Array)[i]
			if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["poly"]):
				out.append(i)
		return out
	for i: int in (f.call("around", Vector3(float(q[2]), float(r["y"]), float(q[3])), float((q[8] as Dictionary).get("run", 0.0)) + 4.5, 0.4) as PackedInt32Array):
		var p: Vector3 = (f.get("pos") as PackedVector3Array)[i]
		if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["poly"]):
			out.append(i)
	return out


## the shortest way through a passage over what was flooded, from the one room's floor to the other's; nothing if there is none, or only one that is a way round it
func through(j: int, f: RefCounted = null) -> PackedVector3Array:
	if f == null:
		f = a
	var pos: PackedVector3Array = f.get("pos")
	var star: AStar3D = f.get("star")
	var to := {}
	for i: int in ends(j, 1, f):
		to[i] = true
	var from := {}
	var edge_ := ends(j, 0, f)
	if to.is_empty() or edge_.is_empty():
		return PackedVector3Array()
	for i: int in edge_:
		from[i] = -1
	var most := int(ceilf(allowed(j) / float(f.get("step"))))
	for n in most:
		var next := PackedInt32Array()
		for i: int in edge_:
			if to.has(i):
				var way := PackedVector3Array()
				var k := i
				while k >= 0:
					way.append(pos[k])
					k = from[k]
				way.reverse()
				return way
			for k: int in star.get_point_connections(i):
				if not from.has(k):
					from[k] = i
					next.append(k)
		if next.is_empty():
			break
		edge_ = next
	return PackedVector3Array()


## how long the way through a passage may be before it is a way round it
func allowed(j: int) -> float:
	var e: Array = links[j]
	var pa: Vector3 = e[1]
	var pb: Vector3 = e[2]
	for k: String in LONG:
		if k == "%s %s" % [(e[0] as Array)[0], (e[0] as Array)[1]]:
			return LONG[k]
	return Vector2(pa.x - pb.x, pa.z - pb.z).length() * 2.0 + absf(pa.y - pb.y) * 7.0 + float(((e[0] as Array)[8] as Dictionary).get("run", 0.0)) * 1.6 + 6.0


static func length(way: PackedVector3Array) -> float:
	var s := 0.0
	for j in range(1, way.size()):
		s += way[j].distance_to(way[j - 1])
	return s


## one passage on the fine grid: the way from side to side, or nothing
func narrow(j: int) -> PackedVector3Array:
	return through(j, _fine(j))


## how far one got in it: for whoever wants to know why not
func tried(j: int) -> String:
	var f := _fine(j)
	var e: Array = links[j]
	var pos: PackedVector3Array = f.get("pos")
	if pos.is_empty():
		return "nowhere to stand at %s, nor at %s" % [l(e[1]), l(e[2])]
	var to: Vector3 = e[2] if pos[0].distance_to(e[1]) < pos[0].distance_to(e[2]) else e[1]
	var best := INF
	var bp := Vector3.ZERO
	for p: Vector3 in pos:
		var d := p.distance_to(to)
		if d < best:
			best = d
			bp = p
	return "from %s one gets as far as %s, %.2f m short of %s" % [l(pos[0]), l(bp), best, l(to)]


## round about one passage: flooded from whichever side of it was reached
func _fine(j: int) -> RefCounted:
	var e: Array = links[j]
	var pa: Vector3 = e[1]
	var pb: Vector3 = e[2]
	var o: Dictionary = (e[0] as Array)[8]
	var room := AABB(pa, Vector3.ZERO).expand(pb).grow((4.6 if str((e[0] as Array)[6]) == "spiral" else 2.4) + float(o.get("run", 0.0)))      # (a winding stair may be six metres across)
	room.position.y = minf(pa.y, pb.y) - 2.0
	room.size.y = absf(pa.y - pb.y) + 5.0
	var f: RefCounted = Audit.new()
	f.call("setup", space, {"step": FINE})
	f.call("skip_moving", tree)
	f.set("inside", func(p: Vector3) -> bool: return room.has_point(p))
	var seeds: Array = []
	for q in 2:
		if seeds.is_empty():
			for i: int in ends(j, q):
				seeds.append((a.get("pos") as PackedVector3Array)[i] + Vector3(0, 0.05, 0))
	if seeds.is_empty():
		seeds = [pa + Vector3(0, 0.05, 0)]
	f.call("flood", seeds, 900000)      # (a stair in a tower takes long, and the garden round it is flooded meanwhile)
	return f


static func within(poly: PackedVector2Array, p: Vector2, d: float) -> bool:
	if not Geometry2D.is_point_in_polygon(p, poly):
		return false
	for j in poly.size():
		if Geometry2D.get_closest_point_to_segment(p, poly[j], poly[(j + 1) % poly.size()]).distance_to(p) < d:
			return false
	return true


static func mid(r: Dictionary) -> Vector2:
	var c := Vector2.ZERO
	for v: Vector2 in r["poly"]:
		c += v / (r["poly"] as PackedVector2Array).size()
	return c


static func edge(poly: PackedVector2Array, c: Vector2) -> Vector2:
	var best := poly[0]
	for j in poly.size():
		var p := Geometry2D.get_closest_point_to_segment(c, poly[j], poly[(j + 1) % poly.size()])
		if p.distance_squared_to(c) < best.distance_squared_to(c):
			best = p
	return best


## where one stands before a passage, in this room: .7 m in from its wall
static func side(q: Array, r: Dictionary, other: Dictionary) -> Vector3:
	var c := Vector2(float(q[2]), float(q[3]))
	var y := float((q[8] as Dictionary).get("at_y", r["y"]))
	var poly: PackedVector2Array = r["poly"]
	if Geometry2D.is_point_in_polygon(c, poly):      # (its mark lies in the room itself: the foot of a stair)
		return Vector3(c.x, y, c.y)
	var e := edge(poly, c)
	var t := e - c
	if t.length() < 0.05:
		t = mid(r) - (edge(other["poly"], c) if not Geometry2D.is_point_in_polygon(c, other["poly"]) else mid(other))
	t = t.normalized() * 0.7
	return Vector3(e.x + t.x, y, e.y + t.y)


func at(zone: String, p: Vector3) -> Vector3:
	return Plan.frame(zone) * p


## where that is, in the axes of the zone it is in
func l(p: Vector3) -> String:
	var best := ""
	var ba := INF
	for r: Dictionary in Plan.rooms():
		if p.y > float(r["y"]) - 1.0 and p.y < float(r["y"]) + float(r["h"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["poly"]):
			var ar := area(r["poly"])
			if ar < ba:
				ba = ar
				best = r["id"]
	if best == "":
		return "(%.1f, %.1f, %.1f in the grounds)" % [p.x, p.y, p.z]
	var q := Plan.frame(best.get_slice(".", 0)).affine_inverse() * p
	return "%s (%.1f, %.1f, %.1f)" % [best, q.x, q.y, q.z]


static func area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for j in poly.size():
		s += poly[j].cross(poly[(j + 1) % poly.size()])
	return absf(s * 0.5)


## what is in the way between two places of one level
func why(pa: Vector3, pb: Vector3) -> String:
	var out := ""
	for p: Vector3 in [pa, pb]:
		var s: Dictionary = a.call("stands", p, 0.34, 0.36, 1.74)
		var f: Dictionary = a.call("floor_at", p.x, p.z, p.y, 0.9, 0.9)
		if not s.is_empty():
			out += "; at %s one stands in %s" % [l(p), thing(s["what"])]
		if f.is_empty():
			out += "; no floor at %s" % l(p)
		elif absf(float(f["y"]) - p.y) > 0.14:
			out += "; the floor at %s lies %.2f off" % [l(p), float(f["y"]) - p.y]
	if absf(pa.y - pb.y) > 0.6:
		return out + "; from %s to %s" % [l(pa), l(pb)]
	var n := int(ceilf(pa.distance_to(pb) / 0.1))
	var y := pa.y
	for i in n + 1:
		var p := pa.lerp(pb, float(i) / maxf(1.0, n))
		var f: Dictionary = a.call("floor_at", p.x, p.z, y, 0.9, 0.9)
		if f.is_empty():
			out += "; no floor at %s" % l(Vector3(p.x, y, p.z))
			break
		if absf(float(f["y"]) - y) > 0.14:
			out += "; a step of %.2f at %s" % [float(f["y"]) - y, l(Vector3(p.x, f["y"], p.z))]
			break
		y = f["y"]
	var s: Dictionary = a.call("sweep", pa, Vector3(pb.x, pa.y, pb.z), 0.34, 0.36, 1.74)
	if not s.is_empty():
		out += "; %s in the way at %s" % [thing(s["what"]), l(s["p"])]
	return out


## whatever is solid within r metres of a place, in the axes of its zone
func solids(p: Vector3, r: float) -> Array:
	var s := SphereShape3D.new()
	s.radius = r
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = s
	q.transform.origin = p
	q.exclude = a.get("skip")
	var out: Array = []
	for hit: Dictionary in space.intersect_shape(q, 60):
		out.append(thing(a.call("_what", hit)))
	return out


func thing(w: Dictionary) -> String:
	return "something" if w.is_empty() else "%s, size %s, its middle at %s," % [str(w["body"]).get_file(), (w["size"] as Vector3).snappedf(0.01), l(w["at"])]
