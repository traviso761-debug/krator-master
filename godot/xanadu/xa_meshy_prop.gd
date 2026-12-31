extends RefCounted
## Runtime Meshy 2K-PBR GLB Hero-Prop Loader (`res://xanadu/xa_meshy_prop.gd`).
## Loads un-imported `.glb` hero props directly via `GLTFDocument` + `GLTFState` (with automatic
## `< 1024` byte Git-LFS pointer detection so procedural fallbacks stand in seamlessly when LFS
## binaries are absent), normalizes origin to bottom-center (`min_y = 0.0`, XZ centered) at exact
## `target_h` metres, binds `mi.layers = lmask` for both standalone multi-zone render layers and
## open-world Layer 1, and strips accidental opaque emission while ensuring `_count_untex == 0`.

static var _proto_cache: Dictionary = {}
static var _white_tex: ImageTexture = null


static func _fallback_white_tex() -> ImageTexture:
	if _white_tex == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white_tex = ImageTexture.create_from_image(img)
	return _white_tex


static func has_real_glb(res_path: String) -> bool:
	var gp := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(gp):
		return false
	var f := FileAccess.open(gp, FileAccess.READ)
	if f == null:
		return false
	var sz := f.get_length()
	f.close()
	return sz > 1024


static func _collect_aabb(nd: Node3D, xf_acc: Transform3D) -> AABB:
	var got := false
	var out := AABB()
	if nd is MeshInstance3D and (nd as MeshInstance3D).mesh != null:
		var ab := (nd as MeshInstance3D).mesh.get_aabb()
		for cx in [0.0, 1.0]:
			for cy in [0.0, 1.0]:
				for cz in [0.0, 1.0]:
					var pt := xf_acc * (ab.position + ab.size * Vector3(cx, cy, cz))
					if not got:
						out = AABB(pt, Vector3.ZERO)
						got = true
					else:
						out = out.expand(pt)
	for ch: Node in nd.get_children():
		if ch is Node3D:
			var sub := _collect_aabb(ch as Node3D, xf_acc * (ch as Node3D).transform)
			if sub.size != Vector3.ZERO:
				if not got:
					out = sub
					got = true
				else:
					out = out.merge(sub)
	return out


static func _sanitize_materials(root: Node, lmask: int, keep_emission: bool) -> void:
	var wtex := _fallback_white_tex()
	for ch: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		mi.layers = lmask
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		if mi.mesh == null:
			continue
		if mi.material_override is StandardMaterial3D:
			var smo := mi.material_override as StandardMaterial3D
			if not keep_emission and smo.emission_enabled and smo.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
				smo.emission_enabled = false
			if smo.albedo_texture == null and not smo.emission_enabled and smo.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not smo.vertex_color_use_as_albedo:
				smo.albedo_texture = wtex
		for si in range(mi.mesh.get_surface_count()):
			var ov := mi.get_surface_override_material(si)
			if ov is StandardMaterial3D:
				var so := ov as StandardMaterial3D
				if not keep_emission and so.emission_enabled and so.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
					so.emission_enabled = false
				if so.albedo_texture == null and not so.emission_enabled and so.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not so.vertex_color_use_as_albedo:
					so.albedo_texture = wtex
			var m := mi.mesh.surface_get_material(si)
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				if not keep_emission and sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
					sm.emission_enabled = false
				if sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo:
					sm.albedo_texture = wtex


static func ensure_textured_materials(root: Node) -> void:
	var wtex := _fallback_white_tex()
	for ch: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override is StandardMaterial3D:
			var smo := mi.material_override as StandardMaterial3D
			if smo.albedo_texture == null and not smo.emission_enabled and smo.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not smo.vertex_color_use_as_albedo:
				smo.albedo_texture = wtex
		for si in range(mi.mesh.get_surface_count()):
			var ov := mi.get_surface_override_material(si)
			if ov is StandardMaterial3D:
				var so := ov as StandardMaterial3D
				if so.albedo_texture == null and not so.emission_enabled and so.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not so.vertex_color_use_as_albedo:
					so.albedo_texture = wtex
			var m := mi.mesh.surface_get_material(si)
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				if sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo:
					sm.albedo_texture = wtex


static func _load_proto(res_path: String) -> Dictionary:
	if _proto_cache.has(res_path):
		return _proto_cache[res_path] as Dictionary
	if not has_real_glb(res_path):
		return {}
	var gp := ProjectSettings.globalize_path(res_path)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(gp, st) != OK:
		return {}
	var gnode: Node = doc.generate_scene(st)
	if not (gnode is Node3D):
		return {}
	var g3 := gnode as Node3D
	# Strip any auto-generated GLTF StaticBody3D / ConcavePolygonShape3D children so callers control clean box/cylinder collision
	var drop: Array[Node] = []
	for ch: Node in g3.find_children("*", "CollisionObject3D", true, false):
		drop.append(ch)
	for d: Node in drop:
		if d.get_parent() != null:
			d.get_parent().remove_child(d)
		d.free()
	var ab := _collect_aabb(g3, Transform3D.IDENTITY)
	var rec := {"proto": g3, "aabb": ab}
	_proto_cache[res_path] = rec
	return rec


static func place(parent: Node3D, res_path: String, pos: Vector3, yaw_rad: float, target_h: float, lmask: int = 1, opts: Dictionary = {}) -> Node3D:
	var rec := _load_proto(res_path)
	if rec.is_empty():
		return null
	var proto := rec["proto"] as Node3D
	var ab := rec["aabb"] as AABB
	if ab.size.y <= 0.001:
		return null
	var holder := Node3D.new()
	holder.name = str(opts.get("name", res_path.get_file().get_basename()))
	holder.position = pos
	holder.rotation = Vector3(0.0, yaw_rad, 0.0)
	var inst := proto.duplicate() as Node3D
	var sc := target_h / ab.size.y
	var max_span := float(opts.get("max_span", 0.0))
	if max_span > 0.001:
		var horiz := maxf(ab.size.x, ab.size.z) * sc
		if horiz > max_span:
			sc *= max_span / horiz
	var cx := ab.position.x + ab.size.x * 0.5
	var cz := ab.position.z + ab.size.z * 0.5
	var min_y := ab.position.y
	inst.scale = Vector3.ONE * sc
	inst.position = Vector3(-cx * sc, -min_y * sc, -cz * sc)
	_sanitize_materials(inst, lmask, bool(opts.get("keep_emission", false)))
	holder.add_child(inst)
	parent.add_child(holder)
	return holder
