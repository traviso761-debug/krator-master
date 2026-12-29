extends SceneTree
## what stands in a body's way along a line of points (world), read from --pts=x,y,z;x,y,z
var host: Node
var n := 0
func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	root.add_child(host)
func _process(_dt: float) -> bool:
	n += 1
	if n < 12:
		for z: Node in (host.get("zones") as Dictionary).values():
			for d: Dictionary in (z.get("doors") as Array):
				d["force"] = true
		return false
	if n < 80:
		return false
	var sp := (host as Node3D).get_world_3d().direct_space_state
	var pts: PackedStringArray = []
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--pts="):
			pts = q.trim_prefix("--pts=").split(";", false)
	var cap := CapsuleShape3D.new()
	cap.radius = 0.24
	cap.height = 1.5
	for s: String in pts:
		var c := s.split_floats(",")
		var p := Vector3(c[0], c[1], c[2])
		var ray := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.2, 0), p - Vector3(0, 3, 0))
		var h := sp.intersect_ray(ray)
		var fy: float = h["position"].y if not h.is_empty() else -999.0
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = cap
		q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, fy + 0.36 + 0.75, p.z))
		var hits := sp.intersect_shape(q, 6)
		var out: Array = []
		for b: Dictionary in hits:
			var o := b["collider"] as CollisionObject3D
			var sh := o.shape_owner_get_shape(o.shape_find_owner(b["shape"]), 0)
			var ab := AABB()
			if sh is ConvexPolygonShape3D:
				var v := (sh as ConvexPolygonShape3D).points
				ab = AABB(v[0], Vector3.ZERO)
				for w in v:
					ab = ab.expand(w)
			elif sh is BoxShape3D:
				ab = AABB(-(sh as BoxShape3D).size * 0.5, (sh as BoxShape3D).size)
			out.append("%s#%d %s %s" % [o.name, b["shape"], sh.get_class(), ab])
		print("PT %s floor %.2f on %s : %s" % [p, fy, (h["collider"] as Node).name if not h.is_empty() else "-", out])
	quit(0)
	return true
