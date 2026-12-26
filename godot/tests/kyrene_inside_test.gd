extends SceneTree
## Can the wreck's one way in be walked? A foot every 2 m along kf_inside.gd's route, on the drawn mesh's own collision.
##   godot --headless --path godot -s res://tests/kyrene_inside_test.gd      Negative: the same walk 30 m to the side must fail.


func _init() -> void:
	var s: Node3D = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	root.add_child(s)
	for k in 6:
		await physics_frame
	var way: PackedVector3Array = s._inside.route()
	var bad := _walk(s, way, Vector3.ZERO)
	var side := _walk(s, way, Vector3(s._side.x, 0, s._side.y) * 30.0)
	var lip: float = way[0].y - s.height(way[0].x, way[0].z)
	var step_in := absf(lip) < 1.0
	print("route %d m, climbs %d m; %d bad feet; 30 m aside %d bad feet; the way in stands %.2f m off the sand" % [way.size() * 2, way[-1].y - way[0].y, bad, side, lip])
	var good := bad == 0 and side > 100 and step_in
	print("KYRENE INSIDE: %s" % ("PASS" if good else "FAILED"))
	quit(0 if good else 1)


func _walk(s: Node3D, way: PackedVector3Array, off: Vector3) -> int:
	var sp := s.get_world_3d().direct_space_state
	var bad := 0
	var last := INF
	for k in way.size():
		var p := way[k] + off
		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.2, 0), p - Vector3(0, 1.2, 0))
		q.hit_back_faces = true
		var hit := sp.intersect_ray(q)
		var why := ""
		if hit.is_empty():
			why = "no floor"
		else:
			var up := PhysicsRayQueryParameters3D.create(hit.position + Vector3(0, 0.5, 0), hit.position + Vector3(0, 2.1, 0))
			up.hit_back_faces = true
			if not sp.intersect_ray(up).is_empty():
				why = "no headroom"
			elif last != INF and absf(hit.position.y - last) > 1.0:
				why = "a step of %.2f m" % (hit.position.y - last)
			last = hit.position.y
		if why != "":
			bad += 1
			if off == Vector3.ZERO and bad <= 6:
				print("  foot %d at %s: %s" % [k, p, why])
	return bad
