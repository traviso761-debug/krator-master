extends RefCounted
## Longsong kit pieces: one named root out of a delivered kit GLB (godot/data/oidong/longsong_*_kit.glb and friends),
## placed in the monastery's page frame in place of the old procedural stand-ins.
##   piece(glb, root)       -> a fresh copy of that root, its `*-convcolonly` meshes turned into convex StaticBodies
##   place(parent, glb, root, pos, yaw, indoor) -> the piece added under `parent` at `pos` (floor at y = pos.y)
##   snap_all(space)        -> drops every placed piece onto the floor under it (a ray down from 1.4 m over its seat),
##                             so a piece seated a little high or low lands on the real floor; run once the
##                             colliders are in the physics space (the monastery does it a few frames in)
## Every root in these kits stands at its own origin with its floor at y = 0 (godot/data/oidong/*.glb).

const SNAP_UP := 1.4
const SNAP_DOWN := 4.0

static var _scenes: Dictionary = {}   # glb path -> generated scene (kept, duplicated per piece)
static var placed: Array = []          # every piece placed this session: {node, seat: Vector3, snap: bool}


static func _scene(glb: String) -> Node3D:
	if _scenes.has(glb) and is_instance_valid(_scenes[glb]):
		return _scenes[glb] as Node3D
	if not FileAccess.file_exists(glb) or KratorGalleryNav.is_lfs_pointer(glb):
		push_warning("ov_kit_piece: missing kit %s" % glb)
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(glb)
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		push_warning("ov_kit_piece: cannot read %s" % glb)
		return null
	preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
	var sc := doc.generate_scene(st) as Node3D
	_scenes[glb] = sc
	return sc


static func has_root(glb: String, root_name: String) -> bool:
	var sc := _scene(glb)
	return sc != null and KratorGltfNames.find_named(sc, root_name) != null


## a copy of one named root of `glb` (identity transform), colliders converted; null if the kit or root is missing
static func piece(glb: String, root_name: String) -> Node3D:
	var sc := _scene(glb)
	if sc == null:
		return null
	var src := KratorGltfNames.find_named(sc, root_name) as Node3D
	if src == null:
		push_warning("ov_kit_piece: %s has no root %s" % [glb, root_name])
		return null
	var n := src.duplicate() as Node3D
	n.transform = Transform3D.IDENTITY
	n.name = root_name
	_convert_colliders(n)
	return n


static func _convert_colliders(n: Node3D) -> void:
	var found: Array[MeshInstance3D] = []
	for c: Node in n.find_children("*", "MeshInstance3D", true, false):
		var low := String(c.name).to_lower()
		if low.ends_with("-convcolonly") or low.contains("collider"):
			found.append(c as MeshInstance3D)
	var k := 0
	for mi: MeshInstance3D in found:
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var shape := mi.mesh.create_convex_shape()
			if shape != null:
				var sb := StaticBody3D.new()
				sb.name = "KitCollider_%d" % k
				k += 1
				var xf := Transform3D.IDENTITY
				var cur: Node = mi
				while cur != null and cur != n:
					if cur is Node3D:
						xf = (cur as Node3D).transform * xf
					cur = cur.get_parent()
				sb.transform = xf
				var cs := CollisionShape3D.new()
				cs.shape = shape
				sb.add_child(cs)
				n.add_child(sb)
		mi.get_parent().remove_child(mi)
		mi.free()


static func set_layers(n: Node, mask: int) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = mask
	for ch: Node in n.get_children():
		set_layers(ch, mask)


## the piece added under `parent` at `pos` turned `yaw` about up; indoor pieces go on layers 1|2 (the rooms' lights).
## `snap_from` > 0 drops it from that far above its seat onto the first surface (a roof), instead of the floor under it
static func place(parent: Node3D, glb: String, root_name: String, pos: Vector3, yaw: float = 0.0, indoor: bool = false, snap: bool = true, snap_from: float = 0.0) -> Node3D:
	var n := piece(glb, root_name)
	if n == null:
		return null
	n.position = pos
	n.rotation.y = yaw
	n.set_meta("kit", glb.get_file())
	n.set_meta("kit_root", root_name)
	if indoor:
		set_layers(n, 3)
	parent.add_child(n)
	var rec := {"node": n, "seat": pos, "snap": snap}
	if snap_from > 0.0:
		rec["from"] = snap_from
		rec["down"] = snap_from + SNAP_DOWN
	placed.append(rec)
	return n


## every placed piece dropped onto the floor under its seat (the case's colliders, not the piece's own);
## returns {"snapped", "moved_max"} for the log
static func snap_all(space: PhysicsDirectSpaceState3D) -> Dictionary:
	var out := {"snapped": 0, "missed": 0, "moved_max": 0.0}
	if space == null:
		return out
	for r_v: Variant in placed:
		var r: Dictionary = r_v
		var n := r["node"] as Node3D
		if not bool(r["snap"]) or n == null or not is_instance_valid(n) or not n.is_inside_tree():
			continue
		var excl: Array[RID] = []
		for sb: Node in n.find_children("*", "CollisionObject3D", true, false):
			excl.append((sb as CollisionObject3D).get_rid())
		var g := n.global_transform.origin
		var up := n.get_parent_node_3d().global_transform.basis.y.normalized() if n.get_parent_node_3d() != null else Vector3.UP
		var from_up := float(r.get("from", SNAP_UP))
		var q := PhysicsRayQueryParameters3D.create(g + up * from_up, g - up * float(r.get("down", SNAP_DOWN)))
		q.exclude = excl
		q.collide_with_areas = false
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			out["missed"] = int(out["missed"]) + 1
			r["moved"] = NAN
			continue
		var d: float = (hit["position"] as Vector3 - g).dot(up)
		if d >= from_up - 0.05:
			# the ray began inside something (a baked plinth, a floor slab thicker than the lift): its answer is no floor
			out["missed"] = int(out["missed"]) + 1
			r["moved"] = NAN
			continue
		n.global_transform.origin = g + up * d
		r["moved"] = d
		out["snapped"] = int(out["snapped"]) + 1
		out["moved_max"] = maxf(float(out["moved_max"]), absf(d))
	return out


static func clear() -> void:
	placed.clear()


static var _catalog: KratorVehiclesLoader = null

## the catalog furniture (data/vehicles/catalog-props.glb, KratorVehiclesLoader) loaded once for these keys
static func catalog_preload(keys: Array) -> bool:
	_catalog = KratorVehiclesLoader.new("res://data/vehicles")
	for k_v: Variant in keys:
		_catalog.only_protos["catalog-props:%s#0" % str(k_v)] = true
	return _catalog.ensure_collection("catalog-props")


## a catalog piece as a node (its surfaces, a box collider of its footprint), floor at y = 0; null if not in the pack.
## `no_struts` leaves out the iron posts the pack's exporter stood at the corners of a piece it took for floating (the round
## vat's four stand clear of its staves): a surface of theirs alone, twelve triangles a post
static func catalog_piece(key: String, no_struts: bool = false) -> Node3D:
	if _catalog == null:
		return null
	var P: Dictionary = _catalog.get_proto("catalog-props", key, 0)
	if P.is_empty():
		push_warning("ov_kit_piece: catalog has no %s" % key)
		return null
	var n := Node3D.new()
	n.name = key
	var si := 0
	var strut_tris := int((P.get("meta", {}) as Dictionary).get("repairedStruts", 0)) * 12
	for s_v: Variant in (P["surfaces"] as Array):
		if no_struts and strut_tris > 0 and _tris((s_v as Dictionary)["array_mesh"] as Mesh) == strut_tris:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "s%d" % si
		mi.mesh = (s_v as Dictionary)["array_mesh"]
		n.add_child(mi)
		si += 1
	var m: Dictionary = P.get("meta", {})
	var sz := Vector3(maxf(0.3, float(m.get("w", 1.0))), maxf(0.3, float(m.get("h", 1.0))), maxf(0.3, float(m.get("d", 1.0))))
	var sb := StaticBody3D.new()
	sb.name = "KitCollider_0"
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = sz * Vector3(0.9, 1.0, 0.9)
	cs.shape = bx
	cs.position = Vector3(0.0, sz.y * 0.5, 0.0)
	sb.add_child(cs)
	n.add_child(sb)
	return n


static func _tris(m: Mesh) -> int:
	return m.get_faces().size() / 3 if m != null else 0


static var _dry: Dictionary = {}   # a library material -> its copy without the weather's moss and run-off (weather_k 0)


## a piece under a roof: no moss on its lid, no rain marks down its sides
static func _keep_dry(n: Node3D) -> void:
	for c: Node in n.get_children():
		var mi := c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var sm := mi.mesh.surface_get_material(i) as ShaderMaterial
			if sm == null or sm.get_shader_parameter("weather_k") == null:
				continue
			if not _dry.has(sm):
				var d := sm.duplicate() as ShaderMaterial
				d.set_shader_parameter("weather_k", Vector4.ZERO)
				_dry[sm] = d
			mi.set_surface_override_material(i, _dry[sm])


## a catalog piece placed like a kit piece (layers, snap)
static func place_catalog(parent: Node3D, key: String, pos: Vector3, yaw: float = 0.0, indoor: bool = false, no_struts: bool = false) -> Node3D:
	var n := catalog_piece(key, no_struts)
	if n == null:
		return null
	n.position = pos
	n.rotation.y = yaw
	n.set_meta("kit", "catalog-props")
	n.set_meta("kit_root", key)
	if indoor:
		set_layers(n, 3)
		_keep_dry(n)
	parent.add_child(n)
	placed.append({"node": n, "seat": pos, "snap": true})
	return n
