extends SceneTree
## WHAT LIES ABOUT, AND ON WHAT: for everything in a zone's LIES the height of what is drawn under its middle and its four corners, and the y it should have been given.
##   python3 tools/harness.py lock --desc "<who>: laid" --lane auto --stall 5 -- godot --headless --path godot --script res://longsong/tools/laid.gd -- --zones=<a,b> --no-gi
const Look := preload("res://krator/look_audit.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
var host: Node
var n := 0


func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 30:
		return false
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var L := Look.new()
		L.add(id, zones[id], func(g: Node) -> bool: return not str((zones[id] as Node).get_path_to(g)).contains("Lies_"))
		var tm: TriangleMesh = (L.get("_g") as Dictionary)[id]["tm"]
		for u: Dictionary in (zones[id].get("uses") as Array):
			if not u.has("on") or str(u["kind"]) != "take":
				continue
			var m: Node3D = u["shapes"][0]
			var b: AABB = KItemThumbs.bounds(m)
			var foot := m.global_transform * Vector3(b.get_center().x, b.position.y, b.get_center().z)
			var out: Array = []
			for q: Vector2 in [Vector2(0, 0), Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, 0.4), Vector2(-0.4, 0.4)]:
				var p := m.global_transform * (b.get_center() * Vector3(1, 0, 1) + Vector3(q.x * b.size.x, b.position.y, q.y * b.size.z))
				var h := tm.intersect_ray(p + Vector3(0, 0.6, 0), Vector3.DOWN)
				var above := -INF
				while not h.is_empty() and (h["position"] as Vector3).y > p.y + 0.12:      # (the shelf over it, a lid)
					h = tm.intersect_ray((h["position"] as Vector3) - Vector3(0, 0.002, 0), Vector3.DOWN)
				above = (h["position"] as Vector3).y if not h.is_empty() else -INF
				out.append(above)
			var o: float = (zones[id] as Node3D).position.y
			print("LAID %s %s at %s: size %s; under it %s; y should be %.3f" % [id, u["name"], u["on"], b.size, out.map(func(v: float) -> String: return "%.3f" % (v - o)), float(out[0]) - o])
	quit(0)
	return true
