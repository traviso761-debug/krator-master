extends SceneTree
## THE FLOORS, WRITTEN DOWN for tools/make_walk.py, which makes the residents' ways out of them: the whole citadel is built without its light and flooded as
## tests/citadel_walk_test.gd does it (tools/floors.gd); then every cell one can stand on, which cells one goes to from it, the passages the coarse grid does not go
## through, whatever is solid, the things and the seats, the beds, the pieces of furniture. Nothing of this is kept in the repository but what make_walk.py makes of it.
##   python3 tools/harness.py lock --lane auto --stall 240 --desc "floors" -- godot --headless --path godot -s res://citadel/tools/walk_raw.gd -- --no-gi --out=<folder>
const Plan := preload("res://citadel/cd_plan.gd")
const Floors := preload("res://citadel/tools/floors.gd")
const START := Vector3(0.0, -1.4, -4.0)

var host: Node3D = null
var frame := 0
var out := ""


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--out="):
			out = q.get_slice("=", 1)
	if out == "":
		print("walk_raw: --out=<folder>")
		quit(1)
		return
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


static func v3(p: Vector3) -> Array:
	return [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)]


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var built: Dictionary = host.get("zones")
	var f: RefCounted = Floors.new()
	f.call("setup", host, built)
	var a: RefCounted = f.get("a")
	f.call("flood", [START])
	var pos: PackedVector3Array = a.get("pos")
	var star: AStar3D = a.get("star")
	var J := {"cells": pos.size(), "step": a.get("step")}
	var e := PackedInt32Array()
	for i in pos.size():
		for j: int in star.get_point_connections(i):
			if j > i:
				e.append(i)
				e.append(j)
	J["edges"] = e.size() / 2
	_bin("cells.bin", pos.to_byte_array())
	_bin("edges.bin", e.to_byte_array())
	# the passages
	var ls: Array = []
	for j in (f.get("links") as Array).size():
		var q: Array = (f.get("links") as Array)[j]
		var l: Array = q[0]
		var way: PackedVector3Array = f.call("through", j)
		var fine := false
		if way.is_empty() and (f.get("ways") as Dictionary).has(j):
			way = (f.get("ways") as Dictionary)[j]
			fine = true
		ls.append({"a": l[0], "b": l[1], "x": l[2], "z": l[3], "w": l[4], "h": l[5], "kind": l[6], "who": l[7], "o": str(l[8]), "pa": v3(q[1]), "pb": v3(q[2]), "fine": fine, "way": Array(way).map(v3)})
	J["links"] = ls
	# what can be used, and what is sat on; beds; furniture; solids
	var space: PhysicsDirectSpaceState3D = host.get_viewport().get_world_3d().direct_space_state
	var things: Array = []
	var beds: Array = []
	var props: Array = []
	var solids: Array = []
	for id: String in built:
		var z: Node3D = built[id]
		var t := z.global_transform
		for q: Dictionary in z.get("things"):
			var w: Vector3 = t * (q["p"] as Vector3)
			var o := {"id": q["id"], "zone": id, "kind": q.get("kind", ""), "p": v3(w), "reach": q.get("reach", 3.0)}
			if str(q.get("kind", "")) == "sit":
				o["seat"] = _under(space, w)
				var s: Variant = _words(id, str(q["id"]))
				if s is Array:
					o["to"] = v3(t * Vector3(s[0], s[1], s[2]))
			things.append(o)
		for q: Array in z.get("beds"):
			beds.append({"zone": id, "p": v3(t * (q[0] as Vector3)), "feet": v3(t.basis * (q[1] as Vector3)), "o": q[2]})
		for q: Dictionary in z.get("props"):
			props.append({"zone": id, "key": q["key"], "p": v3(t * (q["p"] as Vector3)), "yaw": snappedf(rad_to_deg(float(q["ry"]) + t.basis.get_euler().y), 0.1)})
	var leaves: Node = host.get("doors")
	for n: Node in host.find_children("*", "CollisionShape3D", true, false):
		var c: CollisionShape3D = n
		if c.disabled or c.shape == null or leaves != null and leaves.is_ancestor_of(c) and c.get_parent() is AnimatableBody3D:      # (a door that is shut gives way to whoever lives here)
			continue
		var pts := PackedVector3Array()
		if c.shape is BoxShape3D:
			var h := (c.shape as BoxShape3D).size * 0.5
			for i in 8:
				pts.append(Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
		elif c.shape is CylinderShape3D:
			var y := c.shape as CylinderShape3D
			for i in 12:
				for s: float in [-0.5, 0.5]:
					pts.append(Vector3(cos(TAU * i / 12.0) * y.radius, y.height * s, sin(TAU * i / 12.0) * y.radius))
		elif c.shape is ConvexPolygonShape3D:
			pts = (c.shape as ConvexPolygonShape3D).points
		else:
			continue
		var y0 := INF
		var y1 := -INF
		var flat := PackedVector2Array()
		for p: Vector3 in pts:
			var w := c.global_transform * p
			y0 = minf(y0, w.y)
			y1 = maxf(y1, w.y)
			flat.append(Vector2(w.x, w.z))
		if flat.size() < 3:
			continue
		var hull := Geometry2D.convex_hull(flat)
		var o: Array = [snappedf(y0, 0.01), snappedf(y1, 0.01), Array(hull).map(func(p: Vector2) -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)])]
		# (what leans, as the slab of a stair does, is not its outline from top to bottom: its points as well)
		if c.shape is ConvexPolygonShape3D and pts.size() <= 80 and not _upright(c.global_transform, pts, y0, y1):
			o.append(Array(pts).map(func(p: Vector3) -> Array: return v3(c.global_transform * p)))
		solids.append(o)
	J["things"] = things
	J["beds"] = beds
	J["props"] = props
	J["solids"] = solids
	var fl := FileAccess.open(out.path_join("walk.json"), FileAccess.WRITE)
	fl.store_string(JSON.stringify(J))
	fl.close()
	print("walk_raw: %d cells, %d edges, %d passages (%d fine), %d things, %d beds, %d pieces, %d solids" % [pos.size(), e.size() / 2, ls.size(), f.get("fine_ways"), things.size(), beds.size(), props.size(), solids.size()])
	quit(0)
	return true


## is it the same all the way up
static func _upright(t: Transform3D, pts: PackedVector3Array, y0: float, y1: float) -> bool:
	var low := PackedVector2Array()
	var high := PackedVector2Array()
	for p: Vector3 in pts:
		var w := t * p
		if w.y < y0 + 0.02:
			low.append(Vector2(w.x, w.z))
		elif w.y > y1 - 0.02:
			high.append(Vector2(w.x, w.z))
		else:
			return false
	for l: Array in [[low, high], [high, low]]:
		for p: Vector2 in l[0]:
			if not Array(l[1]).any(func(q: Vector2) -> bool: return q.distance_to(p) < 0.03):
				return false
	return true


## how high the seat is, under a mark that floats over it
func _under(space: PhysicsDirectSpaceState3D, w: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(w + Vector3(0, 0.25, 0), w - Vector3(0, 1.4, 0))
	var h := space.intersect_ray(q)
	return snappedf((h["position"] as Vector3).y, 0.001) if not h.is_empty() else -999.0


## what one has before one in that seat, if its words say so
func _words(zone: String, id: String) -> Variant:
	var W: GDScript = load("res://citadel/cd_words.gd")
	var q: Array = W.call("entry", zone, id)
	for x: Variant in q:
		if x is Dictionary and (x as Dictionary).has("to"):
			return (x as Dictionary)["to"]
	return null


func _bin(nm: String, b: PackedByteArray) -> void:
	var fl := FileAccess.open(out.path_join(nm), FileAccess.WRITE)
	fl.store_buffer(b)
	fl.close()
