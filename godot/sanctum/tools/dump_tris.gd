extends SceneTree
## What is drawn, as triangles, for coplanar.py: `godot --headless --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>
## [--zones=a,b]`. A zone writes <id>.bin (a surface's vertices, its UVs, its indices, the transforms it is drawn with in the zone's own
## axes) and <id>.json (a row a surface: its name and its stuff, and where its numbers lie); frames.json says where each zone stands.
## coplanar.py says what is left out of the check; who.py names the faces behind a point of find_holes.gd's pictures.
var host: Node = null
var n := 0
var out := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	host = (load("res://sanctum.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	var frames := {}      # (where every zone stands in the world: twelve numbers, the three axes and the origin; for who.py)
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		var g := z.global_transform
		var f: Array = []
		for c: Vector3 in [g.basis.x, g.basis.y, g.basis.z, g.origin]:
			f.append_array([c.x, c.y, c.z])
		frames[id] = f
		_zone(id, z)
	var j := FileAccess.open(out.path_join("frames.json"), FileAccess.WRITE)
	j.store_string(JSON.stringify(frames))
	j.close()
	quit()
	return true


## shown, as far as its own zone goes (a zone nobody is near is hidden whole)
func _shown(g: Node, z: Node) -> bool:
	while g != z and g != null:
		if g is Node3D and not (g as Node3D).visible:
			return false
		g = g.get_parent()
	return true


func _zone(id: String, z: Node3D) -> void:
	var f := FileAccess.open(out.path_join(id + ".bin"), FileAccess.WRITE)
	var rows: Array = []
	var inv := z.global_transform.affine_inverse()
	for g: Node in z.find_children("*", "GeometryInstance3D", true, false):
		if (g as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if String(z.get_path_to(g)).contains("Blind_"):      # (what stands in a room's doorway only while the room is not drawn)
			continue
		var mesh: Mesh = null
		var xfs: Array = []
		if g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
			var mm := (g as MultiMeshInstance3D).multimesh
			mesh = mm.mesh
			var own: Array = g.get_meta("xfs", [])
			for x: Transform3D in own:
				xfs.append(inv * (g as Node3D).global_transform * x)
		elif g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
			xfs.append(inv * (g as Node3D).global_transform)
		if mesh == null or xfs.is_empty() or not _shown(g, z):
			continue
		var tf := PackedFloat32Array()
		for x: Transform3D in xfs:
			for c: Vector3 in [x.basis.x, x.basis.y, x.basis.z, x.origin]:
				tf.append_array(PackedFloat32Array([c.x, c.y, c.z]))
		for s in mesh.get_surface_count():
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var m: Material = mesh.surface_get_material(s)
			var a := mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			if uv.size() != v.size():
				uv.resize(v.size())
			var row := {"name": String(g.name), "s": s, "mat": (m.resource_name if m != null else ""), "sh": ((m as ShaderMaterial).shader.resource_path.get_file() if m is ShaderMaterial and (m as ShaderMaterial).shader != null else ""),
				"nv": v.size(), "ni": ix.size(), "nt": xfs.size(), "off": f.get_position(), "mid": m.get_instance_id() if m != null else 0}
			f.store_buffer(v.to_byte_array())
			f.store_buffer(uv.to_byte_array())
			f.store_buffer(ix.to_byte_array())
			f.store_buffer(tf.to_byte_array())
			rows.append(row)
	f.close()
	var names := {}
	var got: Dictionary = (host.get("mats") as Object).get("_m")
	for k: String in got:
		if got[k] is Material:
			names[(got[k] as Material).get_instance_id()] = k
	for r: Dictionary in rows:
		r["key"] = names.get(r["mid"], "")
		r.erase("mid")
	var j := FileAccess.open(out.path_join(id + ".json"), FileAccess.WRITE)
	j.store_string(JSON.stringify(rows))
	j.close()
	print("TRIS %s: %d surfaces" % [id, rows.size()])
