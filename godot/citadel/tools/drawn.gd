extends SceneTree
## EVERYTHING DRAWN IN THE ZONES, raw (positions, triangles, a zone a file), so that tools/tops.py can say how high a seat or a table is that has no collider of its own,
## and tools/map.py can draw a floor from above:
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "what is drawn" -- godot --headless --path godot -s res://citadel/tools/drawn.gd -- --no-gi [--zones=a,b] --out=<folder>
const Things := preload("res://sanctum/sn_things.gd")
var host: Node = null
var n := 0
var out := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
	Things.keep = true
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func xf(t: Transform3D) -> Array:
	return [t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z].map(func(q: float) -> float: return snappedf(q, 0.00001))


func _process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	var zones: Dictionary = host.get("zones")
	var asked := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--zones="):
			asked = a.get_slice("=", 1)
	for id: String in zones:
		if id in ["land", "walls"] and not id in asked.split(","):      # (large, and nobody sits there: only if they are named)
			continue
		_zone(id, zones[id])
	print("drawn: done")
	return true


func _zone(id: String, z: Node3D) -> void:
	var f := FileAccess.open(out.path_join(id + ".bin"), FileAccess.WRITE)
	var J := {"xf": xf(z.global_transform), "meshes": []}
	var put := func(key: String, v: PackedVector3Array, ix: PackedInt32Array, xs: Array) -> void:
		if v.is_empty() or ix.is_empty() or xs.is_empty():
			return
		(J["meshes"] as Array).append([key, f.get_position(), v.size(), ix.size(), xs])
		f.store_buffer(v.to_byte_array())
		f.store_buffer(ix.to_byte_array())
	var me := [xf(Transform3D.IDENTITY)]
	var kits: Array = z.get("kept_all") if z.get("kept_all") is Array else [z.get("kept")]
	for kit: RefCounted in kits:
		if kit == null:
			continue
		var bufs: Dictionary = kit.get("bufs")
		for key: String in bufs:
			if not Things._air(key) or key.begins_with("wa."):
				put.call(key, bufs[key].v, bufs[key].i, me)
		var parts: Dictionary = kit.get("parts")
		var puts: Dictionary = kit.get("puts")
		for nm: String in puts:
			var xs: Array = (puts[nm] as Array).map(func(t: Transform3D) -> Array: return xf(t))
			var pb: Dictionary = (parts[nm] as RefCounted).get("bufs")
			for key: String in pb:
				if not Things._air(key):
					put.call(nm + "/" + key, pb[key].v, pb[key].i, xs)
	var inv := z.global_transform.affine_inverse()
	for c: Node in z.find_children("*", "GeometryInstance3D", true, false):
		var mesh: Mesh = null
		var xs: Array = []
		var up := c.get_parent()
		var own := false
		while up != null and up != z:
			own = own or up.has_meta("moves")
			up = up.get_parent()
		if c is MultiMeshInstance3D and c.has_meta("piece"):
			var mm := (c as MultiMeshInstance3D).multimesh
			mesh = mm.mesh
			var q: Array = c.get_meta("xfs", [])
			for j in mm.instance_count:
				xs.append(xf(inv * (c as Node3D).global_transform * (q[j] if j < q.size() else mm.get_instance_transform(j))))
		elif c is MeshInstance3D and (own or str(c.name).begins_with("Lies") or c.get_parent().has_meta("moves") or not (str(c.name).begins_with("M_") or str(c.name).begins_with("P_"))):      # (the last: grounds, which no kit has built)
			mesh = (c as MeshInstance3D).mesh
			xs = [xf(inv * (c as Node3D).global_transform)]
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var a: Array = mesh.surface_get_arrays(s)
			if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
				continue
			var ix: Variant = a[Mesh.ARRAY_INDEX]
			put.call("node/" + str(c.name), a[Mesh.ARRAY_VERTEX], ix if ix != null else PackedInt32Array(range((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())), xs)
	f.close()
	var g := FileAccess.open(out.path_join(id + ".json"), FileAccess.WRITE)
	g.store_string(JSON.stringify(J))
	g.close()
	print("%s: %d meshes" % [id, (J["meshes"] as Array).size()])
