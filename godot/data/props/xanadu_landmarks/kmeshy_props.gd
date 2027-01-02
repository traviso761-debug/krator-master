extends RefCounted
## Runtime loader & grounded placer for Meshy PBR hero props in Xanadu landmarks.
##
## Usage:
##   const KMeshyProps := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
##   var node := KMeshyProps.place(z, "meshy_xanadu_brass_armillary", pos, yaw, 1.85, true, false)
##   if node == null:
##       # fallback to procedural geometry
##
## Features:
## - Loads GLBs directly via GLTFDocument + GLTFState (never load("res://...glb")).
## - LFS-pointer safe (requires file_exists, size > 512 bytes, and "glTF" magic header).
## - Caches parsed templates as PackedScene (RefCounted, zero leaked Node3Ds at exit).
## - Automatically grounds min_y == 0 at pos, centers XZ, and scales uniformly to target_h.
## - Respects Sanctum-zone lighting layer masks when parented inside a zone, or layers = 3
##   for generic indoor hosts when indoor_layers == true (layers = 1 when false).
## - Strips accidental emission_enabled on opaque non-luminous materials.

const BASE_DIR := "res://data/props/xanadu_landmarks/"
const MIN_GLB_BYTES := 512

static var _cache: Dictionary = {}  # prop_id -> {"ok": bool, "ps": PackedScene, "aabb": AABB}


static func prop_path(prop_id: String) -> String:
	var clean := prop_id.strip_edges()
	if clean.ends_with(".glb"):
		clean = clean.substr(0, clean.length() - 4)
	return BASE_DIR + clean + ".glb"


static func has_prop(prop_id: String) -> bool:
	var p := prop_path(prop_id)
	if not FileAccess.file_exists(p):
		return false
	var fa := FileAccess.open(p, FileAccess.READ)
	if fa == null:
		return false
	var sz := fa.get_length()
	if sz <= MIN_GLB_BYTES:
		fa.close()
		return false
	var hdr := fa.get_buffer(4)
	fa.close()
	return hdr.size() == 4 and hdr[0] == 0x67 and hdr[1] == 0x6C and hdr[2] == 0x54 and hdr[3] == 0x46


static func clear_cache() -> void:
	_cache.clear()


static func get_bounds(prop_id: String) -> AABB:
	var entry := _load_template(prop_id)
	if not bool(entry.get("ok", false)):
		return AABB()
	return entry["aabb"] as AABB


static func place(
	parent: Node3D,
	prop_id: String,
	pos: Vector3,
	yaw: float = 0.0,
	target_h: float = -1.0,
	indoor_layers: bool = true,
	add_collider: bool = false,
	layer_mask: int = -1
) -> Node3D:
	if parent == null:
		return null
	var entry := _load_template(prop_id)
	if not bool(entry.get("ok", false)):
		return null
	var ps: PackedScene = entry["ps"] as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null

	var aabb: AABB = entry["aabb"] as AABB
	var native_h := maxf(aabb.size.y, 1e-4)
	var scale_k := 1.0 if target_h <= 0.0 else (target_h / native_h)
	var cx := aabb.position.x + aabb.size.x * 0.5
	var cz := aabb.position.z + aabb.size.z * 0.5
	var min_y := aabb.position.y

	var root := Node3D.new()
	root.name = "Meshy_" + prop_id
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)

	inst.scale = Vector3(scale_k, scale_k, scale_k)
	inst.position = Vector3(-cx * scale_k, -min_y * scale_k, -cz * scale_k)
	root.add_child(inst)

	var lmask := _resolve_layer_mask(parent, indoor_layers, layer_mask)
	_apply_layers_recursive(inst, lmask)

	if add_collider:
		var body := StaticBody3D.new()
		body.name = "Collider"
		var shape_node := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var sx := maxf(aabb.size.x * scale_k, 0.16)
		var sy := maxf(aabb.size.y * scale_k, 0.16)
		var sz := maxf(aabb.size.z * scale_k, 0.16)
		box.size = Vector3(sx, sy, sz)
		shape_node.shape = box
		shape_node.position = Vector3(0.0, sy * 0.5, 0.0)
		body.add_child(shape_node)
		root.add_child(body)

	return root


static func _resolve_layer_mask(parent: Node, indoor_layers: bool, explicit_mask: int) -> int:
	if explicit_mask >= 0:
		return explicit_mask
	if not indoor_layers:
		return 1
	var cur: Node = parent
	while cur != null:
		if cur.has_method("layers"):
			var zm := int(cur.call("layers"))
			if zm > 0:
				return zm
		cur = cur.get_parent()
	return 3


static func _load_template(prop_id: String) -> Dictionary:
	if _cache.has(prop_id):
		return _cache[prop_id] as Dictionary

	var p := prop_path(prop_id)
	if not FileAccess.file_exists(p):
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var fa := FileAccess.open(p, FileAccess.READ)
	if fa == null:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]
	var sz := fa.get_length()
	if sz <= MIN_GLB_BYTES:
		fa.close()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]
	var buf := fa.get_buffer(sz)
	fa.close()
	if buf.size() < 4 or buf[0] != 0x67 or buf[1] != 0x6C or buf[2] != 0x54 or buf[3] != 0x46:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_buffer(buf, "", state)
	if err != OK:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var scene := doc.generate_scene(state)
	if scene == null or not (scene is Node3D):
		if scene != null:
			scene.free()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var root3d := scene as Node3D
	_sanitize_materials_recursive(root3d)
	var aabb := _compute_aabb(root3d, Transform3D.IDENTITY)
	if aabb.size.length() < 1e-5:
		root3d.free()
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	_set_owner_recursive(root3d, root3d)
	var ps := PackedScene.new()
	var pack_err := ps.pack(root3d)
	root3d.free()
	if pack_err != OK:
		_cache[prop_id] = {"ok": false}
		return _cache[prop_id]

	var entry := {"ok": true, "ps": ps, "aabb": aabb}
	_cache[prop_id] = entry
	return entry


static func _sanitize_materials_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for si in mi.mesh.get_surface_count():
				_sanitize_mat(mi.mesh.surface_get_material(si))
				_sanitize_mat(mi.get_surface_override_material(si))
		if mi.material_override != null:
			_sanitize_mat(mi.material_override)
	for child in node.get_children():
		_sanitize_materials_recursive(child)


static func _sanitize_mat(mat: Material) -> void:
	if mat == null:
		return
	if mat is BaseMaterial3D:
		var bm := mat as BaseMaterial3D
		if bm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			bm.emission_enabled = false
			bm.emission_energy_multiplier = 0.0
		bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func _compute_aabb(node: Node, parent_xf: Transform3D) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var acc := AABB()
	var has_any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var ma := mi.mesh.get_aabb()
			if ma.size.length_squared() > 0.0:
				var corners := [
					ma.position,
					ma.position + Vector3(ma.size.x, 0.0, 0.0),
					ma.position + Vector3(0.0, ma.size.y, 0.0),
					ma.position + Vector3(0.0, 0.0, ma.size.z),
					ma.position + Vector3(ma.size.x, ma.size.y, 0.0),
					ma.position + Vector3(ma.size.x, 0.0, ma.size.z),
					ma.position + Vector3(0.0, ma.size.y, ma.size.z),
					ma.position + ma.size,
				]
				for c: Vector3 in corners:
					var wp := xf * c
					if not has_any:
						acc = AABB(wp, Vector3.ZERO)
						has_any = true
					else:
						acc = acc.expand(wp)
	for child in node.get_children():
		var ca := _compute_aabb(child, xf)
		if ca.size.length_squared() > 0.0:
			if not has_any:
				acc = ca
				has_any = true
			else:
				acc = acc.merge(ca)
	return acc


static func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		_set_owner_recursive(child, owner_root)


static func _apply_layers_recursive(node: Node, lmask: int) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).layers = lmask
	for child in node.get_children():
		_apply_layers_recursive(child, lmask)
