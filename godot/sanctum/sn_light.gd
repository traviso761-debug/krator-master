extends RefCounted
## THE SANCTUM'S LIGHT (2026-12-23): each zone's bounced light (a VoxelGI baked on the first visit, kept in user://sanctum), and the
## eye's setting, the fog and the hour as one walks from zone to zone. The method, for any large interior:
##   1. each zone owns a VoxelGI box in its own axes, `interior` where no sky is seen;
##   2. the bake sees STAND-INS: every surface wears its set's mean colour (sn_mats.gi), a lamp glass or a lit screen its glow, since
##      VoxelGI reads a StandardMaterial3D only and would take a shader's surface for bright white; parts drawn by MultiMesh are
##      baked as real meshes for the moment of the bake;
##   3. the result is written beside a hash of the geometry and the colours, so a changed room bakes again and an unchanged one loads.

const DIR := "user://sanctum/"
const VERSION := 5


static func key_of(z: Node3D, g: Dictionary, n: int) -> String:
	var h := hash(str(g) + str(VERSION))
	for c: Node in z.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh is ArrayMesh:
			var am: ArrayMesh = (c as MeshInstance3D).mesh
			h = hash([h, str(c.get_meta("key", "")), am.get_aabb().size.snappedf(0.01), am.surface_get_array_len(0) if am.get_surface_count() > 0 else 0])
			h = hash([h, _face(z, str(c.get_meta("key", "")))])
		elif c is MultiMeshInstance3D:
			h = hash([h, (c as MultiMeshInstance3D).multimesh.instance_count, (c as MultiMeshInstance3D).get_aabb().size.snappedf(0.01)])
	for b: Array in (z.get("bake_only") as Array):
		h = hash([h, str(b)])
	return "%s%s-%08x" % [z.get("id"), "" if n == 0 else "-%d" % (n + 1), h & 0xffffffff]


static func _face(z: Node3D, key: String) -> String:
	if key == "":
		return ""
	var m: StandardMaterial3D = (z.get("mats") as Object).call("gi", key)
	return "%s %s %.3f" % [m.albedo_color.to_html(false), m.emission.to_html(false) if m.emission_enabled else "-", m.emission_energy_multiplier]


## the zone's VoxelGI (or two), from the store or baked now (0.5 to 2 s). Returns what happened: "" (none asked), "kept", "baked"
static func bake(z: Node3D, force := false) -> String:
	if (z.get("gi_spec") as Dictionary).is_empty():
		return ""
	var how := _box(z, z.get("gi_spec"), 0, force)
	var more: Array = z.get("gi_more")
	for i in more.size():
		how = _box(z, more[i], i + 1, force)
	return how


static func _box(z: Node3D, g: Dictionary, n: int, force: bool) -> String:
	var nm := "GI" if n == 0 else "GI%d" % (n + 1)
	var v: VoxelGI = z.get_node_or_null(nm)
	if v == null:
		v = VoxelGI.new()
		v.name = nm
		v.transform = Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"])
		v.size = g["s"]
		v.subdiv = g["sub"]
		z.add_child(v)
		if n == 0:
			z.set("gi", v)
	var p := DIR + key_of(z, g, n) + ".res"
	var how := "kept"
	if not force and FileAccess.file_exists(p):
		v.data = ResourceLoader.load(p, "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE)
	if v.data == null:
		how = "baked"
		var hid: Array = []
		var tmp: Array = []
		var mats: Object = z.get("mats")
		var was := z.visible
		z.visible = true
		for c: Node in z.get_children():
			if c is MeshInstance3D and c.has_meta("key") and (c as MeshInstance3D).gi_mode == GeometryInstance3D.GI_MODE_STATIC:
				(c as MeshInstance3D).material_override = mats.call("gi", str(c.get_meta("key")))
				hid.append(c)
			elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).gi_mode == GeometryInstance3D.GI_MODE_STATIC:
				var mm: MultiMesh = (c as MultiMeshInstance3D).multimesh
				for i in mm.instance_count:
					var mi := MeshInstance3D.new()
					mi.mesh = mm.mesh
					mi.transform = (c as Node3D).transform * mm.get_instance_transform(i)
					for s in mm.mesh.get_surface_count():
						var m := mm.mesh.surface_get_material(s)
						mi.set_surface_override_material(s, mats.call("gi", m.resource_name) if m != null and m.resource_name != "" else mats.call("gi", str(c.get_meta("key", ""))))
					z.add_child(mi)
					tmp.append(mi)
		for b: Array in (z.get("bake_only") as Array):
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = b[1]
			mi.mesh = bm
			mi.transform = b[0]
			mi.material_override = mats.call("gi", str(b[2]))
			z.add_child(mi)
			tmp.append(mi)
		v.bake(z, false)
		for c: Node in hid:
			(c as MeshInstance3D).material_override = null
		for c: Node in tmp:
			z.remove_child(c)
			c.free()
		z.visible = was
		if v.data != null:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
			ResourceSaver.save(v.data, p, ResourceSaver.FLAG_COMPRESS)
	if v.data != null:
		v.data.interior = g["interior"]
		v.data.energy = g["energy"]
		v.data.propagation = g["prop"]
		v.data.bias = g["bias"]
		v.data.normal_bias = g["nbias"]
		v.data.dynamic_range = g["range"]
		v.data.use_two_bounces = true
	return how
