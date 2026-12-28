extends SceneTree
## WHAT A HOUSE WEIGHS, zone by zone, as a table for its notes: triangles and placed parts, lamps (how many throw a shadow; how many of those all round), solid
## bodies, what one can do there (deeds, things to read or look at, what holds something, what lies about), and what a visitor has beside them.
## `godot --headless --path godot --script res://sanctum/tools/weigh.gd -- --scene=res://black_ninth.tscn --no-gi --no-crowd [--zones=a,b]`
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


## the triangles and the number of a node's own mesh, as often as it is drawn
func _mesh(q: Node) -> Vector2i:
	if q is MultiMeshInstance3D and (q as MultiMeshInstance3D).multimesh != null and (q as MultiMeshInstance3D).multimesh.mesh != null:
		var mm := (q as MultiMeshInstance3D).multimesh
		var c := mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		return Vector2i(_tris(mm.mesh) * c, c)
	if q is MeshInstance3D and (q as MeshInstance3D).mesh != null:
		return Vector2i(_tris((q as MeshInstance3D).mesh), 1)
	return Vector2i.ZERO


func _tris(m: Mesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		if m is ArrayMesh:
			var i: int = (m as ArrayMesh).surface_get_array_index_len(s)
			t += (i if i > 0 else (m as ArrayMesh).surface_get_array_len(s)) / 3
		else:
			t += m.get_faces().size() / 3
			break
	return t


func _walk(q: Node, f: Callable) -> void:
	f.call(q)
	for c: Node in q.get_children():
		_walk(c, f)


func _process(_d: float) -> bool:
	n += 1
	if n < 6:
		return false
	var zones: Dictionary = host.get("zones")
	var all := PackedInt64Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	print("| Zone | Triangles | Parts | Lamps | with a shadow | all round | Bodies | Deeds | To read or look at | Holds something | To take |")
	print("|---|---|---|---|---|---|---|---|---|---|---|")
	for id: String in zones:
		var z: Node3D = zones[id]
		var row := PackedInt64Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
		_walk(z, func(q: Node) -> void:
			var m := _mesh(q)
			row[0] += m.x
			row[1] += m.y
			if q is Light3D:
				row[2] += 1
				if (q as Light3D).shadow_enabled:
					row[3] += 1
					if q is OmniLight3D and (q as OmniLight3D).omni_shadow_mode == OmniLight3D.SHADOW_CUBE:
						row[4] += 1)
		for b: Variant in [z.get("body")]:
			if b is Node:
				_walk(b, func(q: Node) -> void:
					if q is CollisionShape3D:
						row[5] += 1)
		for u: Dictionary in (z.get("uses") as Array):
			match str(u.get("kind", "use")):
				"read", "look":
					row[7] += 1
				"store":
					row[8] += 1
				"take":
					row[9] += 1
				_:
					row[6] += 1
		var line := "| %s |" % id
		for j in 10:
			all[j] += row[j]
			line += " %s |" % _dots(row[j])
		print(line)
	var last := "| **all** |"
	for j in 10:
		last += " %s |" % _dots(all[j])
	print(last)
	quit()
	return true


func _dots(v: int) -> String:
	var s := str(v)
	var o := ""
	while s.length() > 3:
		o = "," + s.substr(s.length() - 3) + o
		s = s.substr(0, s.length() - 3)
	return s + o
