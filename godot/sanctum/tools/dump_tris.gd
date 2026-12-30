extends SceneTree
## What is drawn, as triangles, for coplanar.py: `godot --headless --path godot --script res://sanctum/tools/dump_tris.gd -- --out=<dir>
## [--zones=a,b]`. A zone writes <id>.bin (a surface's vertices, its UVs, its indices, the transforms it is drawn with in the zone's own
## axes) and <id>.json (a row a surface: its name, its stuff, whether it throws a shadow, and where its numbers lie); frames.json says where
## each zone stands, lamps.json what lamps it has and what stands in it only to throw a shadow (for folded.py), ways.json where one goes and where
## the doors are (for floor_maps.py).
## `--hidden` also writes what stands hidden just now, such as what a market day or a feast alone brings (its row says `"hidden": true`).
## `sides` in a row: 0 its stuff is drawn from the front only, 1 from both sides, 2 it is looked through (for peep.py and floor.py).
## coplanar.py says what is left out of the check; who.py names the faces behind a point of find_holes.gd's pictures.
const Look := preload("res://krator/look_audit.gd")
var host: Node = null
var n := 0
var out := ""
var hidden := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		if a == "--hidden":
			hidden = true
	DirAccess.make_dir_recursive_absolute(out)
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	var frames := {}      # (where every zone stands in the world: twelve numbers, the three axes and the origin; for who.py)
	var lamps := {}
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		var g := z.global_transform
		var f: Array = []
		for c: Vector3 in [g.basis.x, g.basis.y, g.basis.z, g.origin]:
			f.append_array([c.x, c.y, c.z])
		frames[id] = f
		_zone(id, z)
		lamps[id] = _lamps(z)
	var j := FileAccess.open(out.path_join("frames.json"), FileAccess.WRITE)
	j.store_string(JSON.stringify(frames))
	j.close()
	j = FileAccess.open(out.path_join("lamps.json"), FileAccess.WRITE)
	j.store_string(JSON.stringify(lamps))
	j.close()
	j = FileAccess.open(out.path_join("ways.json"), FileAccess.WRITE)
	j.store_string(JSON.stringify(_ways()))
	j.close()
	quit()
	return true


## for floor_maps.py, in the world: where the residents go (what is open floor and what is the inside of a wall, a plan cannot tell by itself), what can
## be used, and the doors: [zone, name, the four numbers of its line on the ground, its floor, whether it asks for something]
func _ways() -> Dictionary:
	var d := {"nodes": [], "uses": [], "doors": []}
	for p: Vector3 in ((host.get("sim") as Object).get("plan") as Object).get("walk").get("pos"):
		(d["nodes"] as Array).append([p.x, p.y, p.z])
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		for u: Dictionary in (z.get("uses") as Array):
			var p := z.global_transform * (u["p"] as Vector3)
			(d["uses"] as Array).append([id, str(u["prompt"]), p.x, p.y, p.z])
		for q: Dictionary in (z.get("doors") as Array):
			var f: Transform3D = z.global_transform * (q["xf"] as Transform3D)
			var a := f * Vector3(-float(q["w"]) * 0.5, 0, 0)
			var b := f * Vector3(float(q["w"]) * 0.5, 0, 0)
			(d["doors"] as Array).append([id, str(q["name"]), a.x, a.z, b.x, b.z, f.origin.y, (q["when"] as Callable).is_valid()])
	return d


## shown, as far as its own zone goes (a zone nobody is near is hidden whole)
func _shown(g: Node, z: Node) -> bool:
	while g != z and g != null:
		if g is Node3D and not (g as Node3D).visible:
			return false
		g = g.get_parent()
	return true


## the leaf of a door: what stands shut in a dump, and out of the way whenever somebody goes through (peep.py --open)
func _leaf(g: Node, z: Node) -> bool:
	while g != z and g != null:
		if g.has_meta("leaf"):
			return true
		for d: Dictionary in (z.get("doors") as Array if z.get("doors") is Array else []):
			if g == d.get("l") or g == d.get("r"):
				return true
		g = g.get_parent()
	return false


func _twelve(x: Transform3D) -> Array:
	return [x.basis.x.x, x.basis.x.y, x.basis.x.z, x.basis.y.x, x.basis.y.y, x.basis.y.z, x.basis.z.x, x.basis.z.y, x.basis.z.z, x.origin.x, x.origin.y, x.origin.z]


## its lamps, in its own axes, and the boxes that only throw a shadow
func _lamps(z: Node3D) -> Dictionary:
	var got := {"lamps": [], "boxes": [], "layers": int(z.call("layers")) if z.has_method("layers") else 0}      # (on which layers its things lie, and below for which layers each lamp shines: for borders.py)
	var inv := z.global_transform.affine_inverse()
	for g: Node in z.find_children("*", "Light3D", true, false):
		var l := g as Light3D
		if l is DirectionalLight3D:
			continue
		var r := {"name": String(l.name), "xf": _twelve(inv * l.global_transform), "e": l.light_energy, "spec": l.light_specular, "shadow": l.shadow_enabled, "size": l.light_size,
			"bias": l.shadow_bias, "nbias": l.shadow_normal_bias, "mask": l.light_cull_mask}
		if l is OmniLight3D:
			r.merge({"kind": "omni", "reach": (l as OmniLight3D).omni_range, "att": (l as OmniLight3D).omni_attenuation, "cube": (l as OmniLight3D).omni_shadow_mode == OmniLight3D.SHADOW_CUBE})
		elif l is SpotLight3D:
			r.merge({"kind": "spot", "reach": (l as SpotLight3D).spot_range, "att": (l as SpotLight3D).spot_attenuation, "angle": (l as SpotLight3D).spot_angle})
		else:
			r.merge({"kind": "area", "reach": l.get("area_range"), "att": l.get("area_attenuation"), "w": (l.get("area_size") as Vector2).x, "h": (l.get("area_size") as Vector2).y})
		(got["lamps"] as Array).append(r)
	for g: Node in z.find_children("*", "MeshInstance3D", true, false):
		var mi := g as MeshInstance3D
		if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY and mi.mesh is BoxMesh:
			(got["boxes"] as Array).append({"xf": _twelve(inv * mi.global_transform), "size": [(mi.mesh as BoxMesh).size.x, (mi.mesh as BoxMesh).size.y, (mi.mesh as BoxMesh).size.z]})
	return got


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
		var away := not _shown(g, z)
		if mesh == null or xfs.is_empty() or (away and not hidden):
			continue
		var leaf := _leaf(g, z)
		var tf := PackedFloat32Array()
		for x: Transform3D in xfs:
			for c: Vector3 in [x.basis.x, x.basis.y, x.basis.z, x.origin]:
				tf.append_array(PackedFloat32Array([c.x, c.y, c.z]))
		for s in mesh.get_surface_count():
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var own_m := (g as GeometryInstance3D).material_override
			var m: Material = own_m if own_m != null else mesh.surface_get_material(s)
			var a := mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			if uv.size() != v.size():
				uv.resize(v.size())
			var row := {"name": String(g.name), "s": s, "mat": (m.resource_name if m != null else ""), "sh": ((m as ShaderMaterial).shader.resource_path.get_file() if m is ShaderMaterial and (m as ShaderMaterial).shader != null else ""),
				"nv": v.size(), "ni": ix.size(), "nt": xfs.size(), "off": f.get_position(), "mid": m.get_instance_id() if m != null else 0,
				"cast": (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "sides": Look.sides(m)}
			if leaf:
				row["leaf"] = true
			if away:
				row["hidden"] = true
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
