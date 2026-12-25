extends RefCounted
## WHERE A PERSON CAN GET TO: the floors of a built place, flooded from where one comes in, by the same physics that will carry the
## walker (CharacterBody3D) through it. It answers what a drawing cannot, for any interior one can walk:
##   can every room, every prompt, every resident's spot be walked to?                  flood(), near()
##   is there an edge that nobody guards, and how far does one fall from it?            drops
##   does the floor run out of the building, through a wall that was never closed?      leaks (give `inside`: in_plan())
##   does anybody's way go through a wall, a desk or a statue?                          sweep(), stands()
##   what is the way from here to there, for a test that walks it with a real body?     path()
## Things that move (AnimatableBody3D: doors, gates, a lift's cage) go in `skip`: a door is taken as open, and the far end of a lift or a
## closed car is given to flood() as one more place to start from. It reads the space directly: call it from _physics_process.
##
##   var a := preload("res://krator/walk_audit.gd").new()
##   a.setup(root.get_world_3d().direct_space_state)
##   a.skip_moving(root)
##   a.flood([start])                       (about 60,000 cells of half a metre in five seconds)
##   for d: Dictionary in a.gathered(a.drops, 2.0): print(d)
##
## Used by tests/sanctum_walk_test.gd.

const D4: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const FLAT := 0.12          # a step a capsule of 0.36 m gets up by itself; anything higher has to be a ramp
const FALL := 1.2           # a drop from here on is one that hurts
const ASIDE: Array[Vector2] = [Vector2.ZERO, Vector2(0.05, 0.03), Vector2(-0.05, -0.03)]

var space: PhysicsDirectSpaceState3D = null
var step := 0.5
var r := 0.36
var h := 1.74
var lift := 0.36            # the body is tried from this height over the floor: what is lower is a step or a kerb, and the floor's affair
var skip: Array[RID] = []
var inside := Callable()    # (Vector3) -> bool: is this point in the plan. A floor that is not is a leak, and is not followed
var pos := PackedVector3Array()
var leaks: Array = []       # {p}
var drops: Array = []       # {p, fall}: fall INF where there is nothing under it
var star := AStar3D.new()
var asked := 0
var _at := {}               # Vector2i -> PackedInt32Array of the cells one above the other
var _no := {}               # Vector2i -> PackedFloat32Array of the heights a body does not fit at
var _ray := PhysicsRayQueryParameters3D.new()
var _body := PhysicsShapeQueryParameters3D.new()
var _cap := CapsuleShape3D.new()


func setup(s: PhysicsDirectSpaceState3D, o := {}) -> void:
	space = s
	step = o.get("step", step)
	r = o.get("r", r)
	h = o.get("h", h)
	_cap.radius = r
	_cap.height = h - lift
	_body.shape = _cap
	_body.margin = 0.0


## the bodies that move, and the walker; keep(node) -> bool: one that is to stand as it stands (a landing's gate is shut while the car is away)
func skip_moving(n: Node, keep := Callable()) -> void:
	for q: Node in n.find_children("*", "AnimatableBody3D", true, false):
		if not (keep.is_valid() and bool(keep.call(q))):
			skip.append((q as CollisionObject3D).get_rid())
	for q: Node in n.find_children("*", "CharacterBody3D", true, false):
		skip.append((q as CollisionObject3D).get_rid())
	_ray.exclude = skip
	_body.exclude = skip


## an `inside` for a building whose rooms are known as outlines: in a room, or a sill's breadth beside it (grow), or on the way between two rooms
## that are joined: then a line of at most `wall` metres goes from the one through this place to the other. rooms: [{id, wp: its outline in the
## world as (x, z), y0, y1, more: the outlines of its niches and bays}], links: [{a, b, span: metres, where the two are more than a wall apart}]. (A margin of a wall's thickness round every room will not do: the strip along the outside of the
## wall lies in it as well, and a body that had found its way out of the house walked sixty metres there with nobody the wiser.)
static func in_plan(rooms: Array, links: Array, grow := 0.5, wall := 3.4) -> Callable:
	var by := {}
	for q: Dictionary in rooms:
		var g := Geometry2D.offset_polygon(q["wp"], grow, Geometry2D.JOIN_MITER)
		var poly: PackedVector2Array = q["wp"] if g.is_empty() else g[0]
		var box := Rect2(poly[0], Vector2.ZERO)
		for v: Vector2 in poly:
			box = box.expand(v)
		for e: PackedVector2Array in q.get("more", []):
			for v: Vector2 in e:
				box = box.expand(v)
		by[q["id"]] = {"r": q, "poly": poly, "box": box}
	var pairs: Array = []
	for k: Dictionary in links:
		if by.has(k["a"]) and by.has(k["b"]):
			var a: Dictionary = by[k["a"]]
			var b: Dictionary = by[k["b"]]
			var far := maxf(wall, float(k.get("span", 0.0)))
			pairs.append([a["r"], b["r"], (a["box"] as Rect2).grow(far), (b["box"] as Rect2).grow(far), far])
	var beside := func(r: Dictionary, p: Vector2) -> Vector2:      # the nearest place on its outline
		var poly: PackedVector2Array = r["wp"]
		var best := Vector2.INF
		for j in poly.size():
			var c := Geometry2D.get_closest_point_to_segment(p, poly[j], poly[(j + 1) % poly.size()])
			if c.distance_squared_to(p) < best.distance_squared_to(p):
				best = c
		return best
	return func(w: Vector3) -> bool:
		var p := Vector2(w.x, w.z)
		for q: Dictionary in by.values():
			if not (q["box"] as Rect2).has_point(p) or w.y < float(q["r"]["y0"]) - 2.2 or w.y > float(q["r"]["y1"]):
				continue
			if Geometry2D.is_point_in_polygon(p, q["poly"]) or (q["r"].get("more", []) as Array).any(func(e: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, e)):
				return true
		for k: Array in pairs:
			if not (k[2] as Rect2).has_point(p) or not (k[3] as Rect2).has_point(p):
				continue
			if w.y < minf(k[0]["y0"], k[1]["y0"]) - 2.2 or w.y > maxf(k[0]["y1"], k[1]["y1"]):
				continue
			var a: Vector2 = (beside.call(k[0], p) as Vector2) - p
			var b: Vector2 = (beside.call(k[1], p) as Vector2) - p
			if a.length() + b.length() <= float(k[4]) and a.dot(b) < -0.5 * a.length() * b.length():
				return true
		return false


## the floor under (x, z) between y + up and y - down: {} or {y, n}. A ray down the very seam of two floors goes through between them,
## so one that finds nothing is asked again a finger's breadth to either side
func floor_at(x: float, z: float, y: float, up := 0.9, down := 0.76) -> Dictionary:
	for e: Vector2 in ASIDE:
		_ray.from = Vector3(x + e.x, y + up, z + e.y)
		_ray.to = Vector3(x + e.x, y - down, z + e.y)
		asked += 1
		var q := space.intersect_ray(_ray)
		if not q.is_empty():
			return {"y": (q["position"] as Vector3).y, "n": (q["normal"] as Vector3).y}
	return {}


func fits(p: Vector3) -> bool:
	_body.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, (lift + h) * 0.5, 0))
	asked += 1
	return space.intersect_shape(_body, 1).is_empty()


func _find(c: Vector2i, y: float, dy := 0.7) -> int:
	if _at.has(c):
		for i: int in (_at[c] as PackedInt32Array):
			if absf(pos[i].y - y) < dy:
				return i
	return -1


func _add(c: Vector2i, y: float) -> int:
	var i := pos.size()
	var p := Vector3(c.x * step, y, c.y * step)
	pos.append(p)
	var l: PackedInt32Array = _at.get(c, PackedInt32Array())
	l.append(i)
	_at[c] = l
	star.add_point(i, p)
	return i


## can one walk from height a at one cell to height b at the next (their middles x0,z0 and x1,z1)? Between two of one height it is enough
## that no kerb stands half way; else the floor is felt every six centimetres, and nowhere may it rise or fall by more than a foot takes
func _goes(x0: float, z0: float, a: float, x1: float, z1: float, b: float) -> bool:
	var dy := absf(b - a)
	if dy > step * 1.28 + 0.06:
		return false
	if dy <= 0.02:
		var m := floor_at((x0 + x1) * 0.5, (z0 + z1) * 0.5, maxf(a, b), 0.5, 0.5)
		return m.is_empty() or absf(float(m["y"]) - a) <= FLAT + 0.03
	var n := int(ceilf(step / 0.0625))
	var y := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var m := floor_at(lerpf(x0, x1, t), lerpf(z0, z1, t), y, 0.5, 0.5)
		if m.is_empty() or absf(float(m["y"]) - y) > FLAT + 0.015:
			return false
		y = m["y"]
	return absf(y - b) < 0.05


## everything that can be walked to from the seeds and from what was flooded before
func flood(seeds: Array, limit := 600000) -> int:
	var q := PackedInt32Array()
	var before := pos.size()
	for s: Vector3 in seeds:
		var best := -1
		for ring in 4:
			for dx in range(-ring, ring + 1):
				for dz in range(-ring, ring + 1):
					if best >= 0 or maxi(absi(dx), absi(dz)) != ring:
						continue
					var c := Vector2i(roundi(s.x / step) + dx, roundi(s.z / step) + dz)
					var f := floor_at(c.x * step, c.y * step, s.y, 0.9, 1.2)
					if f.is_empty() or _find(c, f["y"]) >= 0 or not fits(Vector3(c.x * step, f["y"], c.y * step)):
						continue
					best = _add(c, f["y"])
		if best >= 0:
			q.append(best)
	var i := 0
	while i < q.size() and pos.size() < limit:
		var a := q[i]
		i += 1
		var p := pos[a]
		var c := Vector2i(roundi(p.x / step), roundi(p.z / step))
		for d: Vector2i in D4:
			var n := c + d
			var x := n.x * step
			var z := n.y * step
			var b := _find(n, p.y)
			if b >= 0 and absf(pos[b].y - p.y) <= FLAT:
				star.connect_points(a, b)
				continue
			if b < 0 and _blocked(n, p.y):
				continue
			var f := floor_at(x, z, p.y)
			if f.is_empty():
				_edge(p, Vector3(x, p.y, z), n)
				continue
			if not _goes(p.x, p.z, p.y, x, z, f["y"]):
				continue
			if b >= 0 and absf(pos[b].y - float(f["y"])) < 0.05:
				star.connect_points(a, b)
				continue
			var w := Vector3(x, f["y"], z)
			if not fits(w):
				_block(n, p.y)
				continue
			if inside.is_valid() and not bool(inside.call(w)):
				leaks.append({"p": w})
				_block(n, p.y)
				continue
			var e := _add(n, f["y"])
			star.connect_points(a, e)
			q.append(e)
	return pos.size() - before


func _blocked(c: Vector2i, y: float) -> bool:
	if _no.has(c):
		for q: float in (_no[c] as PackedFloat32Array):
			if absf(q - y) < 0.06:
				return true
	return false


func _block(c: Vector2i, y: float) -> void:
	var l: PackedFloat32Array = _no.get(c, PackedFloat32Array())
	l.append(y)
	_no[c] = l


## no floor on the next cell: is there a rail, or does one fall
func _edge(p: Vector3, to: Vector3, n: Vector2i) -> void:
	_block(n, p.y)
	if not fits(to) or not fits((p + to) * 0.5):
		return
	for t: float in [0.2, 0.4, 0.6, 0.8, 1.0]:      # (a kerb between here and there is a kerb: one stops at it)
		var m := floor_at(lerpf(p.x, to.x, t), lerpf(p.z, to.z, t), p.y, 0.7, 0.0)
		if not m.is_empty() and float(m["y"]) > p.y + FLAT + 0.04:
			return
	var f := floor_at(to.x, to.z, p.y, 0.5, 400.0)
	var fall := INF if f.is_empty() else p.y - float(f["y"])
	if fall > FALL:
		drops.append({"p": p, "fall": fall})


## the reached cell nearest to p on the flat within d metres, its floor within dy of p; -1 for none
func near(p: Vector3, d: float, dy := 1.0, least := 0.0) -> int:
	var c := Vector2i(roundi(p.x / step), roundi(p.z / step))
	var n := int(ceilf(d / step))
	var best := -1
	var bd := d
	for dx in range(-n, n + 1):
		for dz in range(-n, n + 1):
			var k := c + Vector2i(dx, dz)
			if not _at.has(k):
				continue
			for i: int in (_at[k] as PackedInt32Array):
				var q := pos[i]
				if absf(q.y - p.y) > dy:
					continue
				var e := Vector2(q.x - p.x, q.z - p.z).length()
				if e < bd and e >= least:
					bd = e
					best = i
	return best


## every reached cell within d metres of p on the flat, its floor within dy of p
func around(p: Vector3, d: float, dy := 1.0) -> PackedInt32Array:
	var out := PackedInt32Array()
	var c := Vector2i(roundi(p.x / step), roundi(p.z / step))
	var n := int(ceilf(d / step))
	for dx in range(-n, n + 1):
		for dz in range(-n, n + 1):
			for i: int in (_at.get(c + Vector2i(dx, dz), PackedInt32Array()) as PackedInt32Array):
				var q := pos[i]
				if absf(q.y - p.y) <= dy and Vector2(q.x - p.x, q.z - p.z).length() <= d:
					out.append(i)
	return out


## the way from a to b over what was flooded ([] for none)
func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	var i := near(a, 2.0, 1.2)
	var j := near(b, 2.0, 1.2)
	return PackedVector3Array() if i < 0 or j < 0 else star.get_point_path(i, j)


## what a narrower body (radius q, from `foot` to `top` over the floor) runs into on the straight way from a to b: {} or {p, what}
func sweep(a: Vector3, b: Vector3, q := 0.2, foot := 0.4, top := 1.6) -> Dictionary:
	var s := CapsuleShape3D.new()
	s.radius = q
	s.height = top - foot
	var u := PhysicsShapeQueryParameters3D.new()
	u.shape = s
	u.exclude = skip
	u.transform = Transform3D(Basis.IDENTITY, a + Vector3(0, (foot + top) * 0.5, 0))
	asked += 1
	var in0 := space.intersect_shape(u, 1)
	if not in0.is_empty():
		return {"p": a, "what": _what(in0[0])}
	u.motion = b - a
	var m := space.cast_motion(u)
	if m[0] >= 0.9999:
		return {}
	var at := a + (b - a) * m[1]
	u.transform.origin = at + (b - a).normalized() * 0.02 + Vector3(0, (foot + top) * 0.5, 0)
	u.motion = Vector3.ZERO
	var hit := space.intersect_shape(u, 1)
	return {"p": at, "what": {} if hit.is_empty() else _what(hit[0])}


## what is under somebody at p: its body's name, the middle of the shape and its size
func under(p: Vector3) -> Dictionary:
	_ray.from = p + Vector3(0, 0.3, 0)
	_ray.to = p - Vector3(0, 0.6, 0)
	var q := space.intersect_ray(_ray)
	return {} if q.is_empty() else _what(q)


## what somebody standing at p stands in: {} or {what}
func stands(p: Vector3, q := 0.2, foot := 0.4, top := 1.6) -> Dictionary:
	return sweep(p, p + Vector3(0, 0.001, 0), q, foot, top)


## which collider: its body's name, the middle of the shape in the world and its size
func _what(hit: Dictionary) -> Dictionary:
	var rid: RID = hit["rid"]
	var i: int = hit["shape"]
	var t := PhysicsServer3D.body_get_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM) as Transform3D * PhysicsServer3D.body_get_shape_transform(rid, i)
	var sh := PhysicsServer3D.body_get_shape(rid, i)
	var d: Variant = PhysicsServer3D.shape_get_data(sh)
	var size := Vector3.ZERO
	if d is Vector3:
		size = (d as Vector3) * 2.0
	elif d is Dictionary:
		size = Vector3(float((d as Dictionary).get("radius", 0.0)) * 2.0, float((d as Dictionary).get("height", 0.0)), 0.0)
	elif d is PackedVector3Array and not (d as PackedVector3Array).is_empty():
		var b := AABB((d as PackedVector3Array)[0], Vector3.ZERO)
		for v: Vector3 in (d as PackedVector3Array):
			b = b.expand(v)
		size = b.size
		t = t * Transform3D(Basis.IDENTITY, b.get_center())
	var n := hit["collider"] as Node
	return {"body": str(n.get_path()) if n != null else "", "at": t.origin, "size": size}


## records {p, ...} gathered where they lie within d of each other: the first of each heap, with `n`, how many
static func gathered(list: Array, d: float) -> Array:
	var out: Array = []
	for q: Dictionary in list:
		var p: Vector3 = q["p"]
		var home := {}
		for o: Dictionary in out:
			if (o["last"] as Array).any(func(v: Vector3) -> bool: return v.distance_to(p) < d):
				home = o
				break
		if home.is_empty():
			home = q.duplicate()
			home["n"] = 0
			home["last"] = []
			out.append(home)
		home["n"] = int(home["n"]) + 1
		if (home["last"] as Array).size() < 160:
			(home["last"] as Array).append(p)
	return out
