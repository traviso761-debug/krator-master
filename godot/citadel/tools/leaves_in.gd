extends SceneTree
## LEAVES THAT COME THROUGH A WALL: every plant that stands outside a room (by its foot) and has a leaf in it, whatever zone the two belong to:
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "leaves in rooms" -- godot --headless --path godot -s res://citadel/tools/leaves_in.gd -- --no-gi --no-people [--in=0.06] [--zones=...]
## `--in`: so far inside the wall's face a leaf must be before it counts. Rooms without a roof are left out. Exit 1 when there are any
const Plan := preload("res://citadel/cd_plan.gd")
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 3:
		return false
	var deep := 0.06
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--in="):
			deep = float(a.get_slice("=", 1))
	var rooms: Array = []
	for r: Dictionary in Plan.rooms():
		if r.get("open", false):
			continue
		var poly: PackedVector2Array = r["poly"]
		var box := Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			box = box.expand(q)
		rooms.append({"id": r["id"], "poly": poly, "in": Geometry2D.offset_polygon(poly, -deep), "box": box, "y0": float(r["y"]) + 0.05, "y1": float(r["y"]) + float(r["h"]) - 0.05})
	var zones: Dictionary = host.get("zones")
	var found := {}
	var seen := 0
	for id: String in zones:
		for g: Node in (zones[id] as Node3D).find_children("*", "MultiMeshInstance3D", true, false):
			var mi := g as MultiMeshInstance3D
			var mm := mi.multimesh
			if mm == null or mm.mesh == null or not mi.has_meta("stand") or mi.visibility_range_begin > 0.5:      # (its nearest model only)
				continue
			var stand: Array = mi.get_meta("stand")
			var vs := PackedVector3Array()
			for s in mm.mesh.get_surface_count():
				vs.append_array(mm.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX])
			if vs.is_empty():
				continue
			var ab := mm.mesh.get_aabb()
			for i in mm.instance_count:
				var at := (mi.get_parent() as Node3D).global_transform * (stand[i] as Transform3D)
				var w := at * ab
				seen += 1
				for r: Dictionary in rooms:
					var b: Rect2 = r["box"]
					if w.end.y < r["y0"] or w.position.y > r["y1"] or w.end.x < b.position.x or w.position.x > b.end.x or w.end.z < b.position.y or w.position.z > b.end.y:
						continue
					if Geometry2D.is_point_in_polygon(Vector2(at.origin.x, at.origin.z), r["poly"]):
						continue
					var c := 0
					var lo := Vector3.INF
					var hi := -Vector3.INF
					for v in vs:
						var p := at * v
						if p.y < r["y0"] or p.y > r["y1"]:
							continue
						for q: PackedVector2Array in r["in"]:
							if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), q):
								c += 1
								lo = lo.min(p)
								hi = hi.max(p)
								break
					if c > 0:
						var key := "%s %s %s" % [r["id"], id, str(mi.name)]
						var foot := Vector2(at.origin.x, at.origin.z)
						var off := INF
						var poly: PackedVector2Array = r["poly"]
						for j in poly.size():
							off = minf(off, foot.distance_to(Geometry2D.get_closest_point_to_segment(foot, poly[j], poly[(j + 1) % poly.size()])))
						var wide := 0.0
						for v in vs:
							var p := at * v
							if p.y > r["y0"] and p.y < r["y1"]:
								wide = maxf(wide, foot.distance_to(Vector2(p.x, p.z)))
						var e: Array = found.get(key, [0, [], lo, hi, off, wide])
						e[0] += c
						if (e[1] as Array).size() < 4:
							(e[1] as Array).append(at.origin.snappedf(0.1))
						e[2] = lo.min(e[2])
						e[3] = hi.max(e[3])
						found[key] = e
	for key: String in found:
		var e: Array = found[key]
		print("LEAF ", key, ": ", e[0], " points, from ", (e[2] as Vector3).snappedf(0.1), " to ", (e[3] as Vector3).snappedf(0.1), ", of plants at ", e[1], ", %.2f from the room, %.2f wide" % [e[4], e[5]])
	print("leaves_in: %d plants, %d in rooms they do not stand in" % [seen, found.size()])
	quit(1 if found.size() > 0 else 0)
	return true
