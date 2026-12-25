extends RefCounted
## A crowd figure's MIDDLE MESH (tests/perf/crowd_stress.gd, "What limits it now"): each worn piece at about a third of
## its triangles, for a figure 10 to 22 m off. Unlike the far mesh (kchar_far.gd) nothing else changes: the same vertices
## (so the UVs, the textures, the skin's hidden regions, the garments' push and all eight weights are as they were), the
## same materials, the same skeleton and Skin; only the index buffer is the decimated one (ImporterMesh's LODs,
## meshoptimizer). One mid mesh a piece, cached, shared by every figure that wears the piece.
const TARGET := 0.33
const MIN_TRIS := 200

static var _mesh := {}         # the full mesh's rid -> its mid ArrayMesh
static var _cuts := {}         # "a grown mesh's rid|surface" -> the triangles its middle mesh keeps, for its children
static var stats := {"built": 0, "tris_in": 0, "tris_out": 0}


## grown: the mesh a crowd child's was baked from (KCharFigure._build_child: its vertices, moved). The child keeps the
## triangles the grown one keeps, at any year: cut from its own shape, a girl of nine's hair went a level further than the
## scalp under it, and the scalp showed through
static func mesh_for(mesh: Mesh, grown: Mesh = null) -> Mesh:
	if mesh == null:
		return null
	var key := mesh.get_rid().get_id()
	if _mesh.has(key):
		return _mesh[key]
	var am := ArrayMesh.new()
	var src := mesh as ArrayMesh
	var nbs := src.get_blend_shape_count() if src != null else 0
	for b in nbs:
		am.add_blend_shape(src.get_blend_shape_name(b))
	if src != null:
		am.blend_shape_mode = src.blend_shape_mode
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var tris_in: int = (a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else a[Mesh.ARRAY_VERTEX]).size() / 3
		var pick: PackedInt32Array
		if grown == null:
			pick = _cut(a)
		else:
			var gk := "%d|%d" % [grown.get_rid().get_id(), s]
			if not _cuts.has(gk):
				_cuts[gk] = _cut(grown.surface_get_arrays(s))
			pick = _cuts[gk]
		a[Mesh.ARRAY_INDEX] = pick
		var fmt: int = mesh.surface_get_format(s)
		var flags: int = fmt & ~(Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_TANGENT | Mesh.ARRAY_FORMAT_COLOR | Mesh.ARRAY_FORMAT_TEX_UV
			| Mesh.ARRAY_FORMAT_TEX_UV2 | Mesh.ARRAY_FORMAT_CUSTOM0 | Mesh.ARRAY_FORMAT_CUSTOM1 | Mesh.ARRAY_FORMAT_CUSTOM2 | Mesh.ARRAY_FORMAT_CUSTOM3
			| Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS | Mesh.ARRAY_FORMAT_INDEX)
		var bs: Array = src.surface_get_blend_shape_arrays(s) if nbs > 0 else []
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bs, {}, flags)
		am.surface_set_material(am.get_surface_count() - 1, mesh.surface_get_material(s))
		stats["tris_in"] += tris_in
		stats["tris_out"] += pick.size() / 3
	am.custom_aabb = mesh.get_aabb().grow(0.6)
	_mesh[key] = am
	stats["built"] += 1
	return am


## the triangles (indices of the surface's own vertices) a surface's middle mesh keeps
static func _cut(a: Array) -> PackedInt32Array:
	var verts: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	if idx.is_empty():
		idx.resize(verts.size())
		for i in verts.size():
			idx[i] = i
	var tris_in := idx.size() / 3
	var pick := idx
	var want := maxi(MIN_TRIS, int(float(tris_in) * TARGET))
	if tris_in > want:
		var im := ImporterMesh.new()
		var plain := []
		plain.resize(Mesh.ARRAY_MAX)
		plain[Mesh.ARRAY_VERTEX] = verts
		plain[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]
		plain[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]
		plain[Mesh.ARRAY_INDEX] = idx
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, plain)
		im.generate_lods(25.0, 60.0, [])
		# the LOD nearest the target from above (a shape kept is worth more than the last few triangles)
		for l in im.get_surface_lod_count(0):
			var li := im.get_surface_lod_indices(0, l)
			if li.size() / 3 >= want and li.size() / 3 < pick.size() / 3:
				pick = li
			elif li.size() / 3 < want:
				if pick.size() / 3 > want * 2 and li.size() / 3 >= want / 2:
					pick = li
				break
	return pick


## a figure's worn pieces swapped to their mid meshes (on true) or back; the surface override materials stay on the node
static func swap(fig: Node, on: bool) -> int:
	var live: Dictionary = fig.get("_live")
	var tris := 0
	for id: String in live:
		var mi := live[id] as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		if on and not mi.has_meta("mid_full"):
			mi.set_meta("mid_full", mi.mesh)
			mi.mesh = mesh_for(mi.mesh, KCharFigure.grown_mesh(mi, mi.mesh))
		elif not on and mi.has_meta("mid_full"):
			mi.mesh = mi.get_meta("mid_full")
			mi.remove_meta("mid_full")
		if mi.visible:
			for s in mi.mesh.get_surface_count():
				tris += mi.mesh.surface_get_array_index_len(s) / 3
	return tris
