extends Node3D
## WHAT THE ARENA CHANGES OF ITS BUILDING. The building is one piece of the post-apoc kit; what its show needs otherwise (its gates, the
## crowd's ways in) this scene cuts out of the piece's mesh at load and draws again, of the kit's own materials. This is what those have
## in common: a surface cut along boxes with all that it carries, and boxes and faces mapped as the kit maps its own. The kit itself, and
## whatever else is built of it, stay as they are.

const TIMBER := Color(0.1059, 0.0627, 0.0392)    # the kit's own, as the corridors' posts are coloured

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _t := PackedFloat32Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _crease := PackedVector2Array()


# ---------------------------------------------------------------------------- cutting

## the building's triangles gone through, one by one. `what` is asked of each (the family of its surface, and its corners where they stand
## in the arena) and answers what becomes of it:
##   null            it stays
##   []              it goes
##   [part, ...]     only these flat pieces of it stay, each corner as its weights on the triangle's three (`_outside`)
##   a Vector3       it moves by so much
##   a String        it is taken out, to be drawn somewhere else (`_moved`): what is taken comes back by that name, by material
## `fam` is material -> surface family, for the building's materials
static func _sift(building: Node3D, fam: Dictionary, what: Callable) -> Dictionary:
	var taken := {}
	for n: MultiMeshInstance3D in building.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := n.multimesh
		if mm != null and mm.instance_count == 1 and mm.mesh is ArrayMesh:
			mm.mesh = _sifted(mm.mesh as ArrayMesh, n.global_transform * mm.get_instance_transform(0), fam, what, taken)
	return taken


static func _sifted(src: ArrayMesh, xf: Transform3D, fam: Dictionary, what: Callable, taken: Dictionary) -> ArrayMesh:
	var out := ArrayMesh.new()
	var changed := false
	for si in range(src.get_surface_count()):
		var mat := src.surface_get_material(si)
		var of := String(fam.get(mat, ""))
		var a := src.surface_get_arrays(si)
		var at: PackedVector3Array = xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		for k in range(0, ix.size(), 3):
			var to: Variant = what.call(of, at[ix[k]], at[ix[k + 1]], at[ix[k + 2]])
			var three := ix.slice(k, k + 3)
			if to == null:
				keep.append_array(three)
				continue
			changed = true
			if to is String:
				var by_mat: Dictionary = taken.get_or_add(to, {})
				(by_mat.get_or_add(mat, []) as Array).append([a, three, xf])
				continue
			for part: Array in (to if to is Array else [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]]):
				var first := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
				for w: Vector3 in part:
					_corner(a, three, w, xf.basis.inverse() * (to as Vector3) if to is Vector3 else Vector3.ZERO)
				for i in range(1, part.size() - 1):
					keep.append_array([first, first + i, first + i + 1])
		if keep.is_empty():
			continue
		a[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		out.surface_set_material(out.get_surface_count() - 1, mat)
		out.surface_set_name(out.get_surface_count() - 1, src.surface_get_name(si))
	return out if changed else src


## what of a triangle is outside all these boxes: flat pieces, each corner of them as its weights on the triangle's three
static func _outside(tri: PackedVector3Array, boxes: Array[AABB]) -> Array:
	var parts := [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]]
	for b: AABB in boxes:
		var left := []
		for part: Array in parts:
			var rest := part
			for ax in range(3):
				for at: float in [b.position[ax], b.end[ax]]:
					var cut := _split(tri, rest, ax, at)
					var beyond := int(at == b.end[ax])
					if (cut[beyond] as Array).size() > 2:
						left.append(cut[beyond])
					rest = cut[1 - beyond]
		parts = left
	return parts


## a flat piece split at a plane: [what is below it, what is above it]
static func _split(tri: PackedVector3Array, part: Array, ax: int, at: float) -> Array:
	var out := [[], []]
	for i in range(part.size()):
		var a: Vector3 = part[i]
		var b: Vector3 = part[(i + 1) % part.size()]
		var da := (tri[0] * a.x + tri[1] * a.y + tri[2] * a.z)[ax] - at
		var db := (tri[0] * b.x + tri[1] * b.y + tri[2] * b.z)[ax] - at
		if da <= 0.0:
			out[0].append(a)
		if da >= 0.0:
			out[1].append(a)
		if da * db < 0.0:
			out[0].append(a.lerp(b, da / (da - db)))
			out[1].append(a.lerp(b, da / (da - db)))
	return out


## a new corner for a surface, `w` its weights on the three at `ix`: everything the surface carries, in proportion (its place `by` further)
static func _corner(a: Array, ix: PackedInt32Array, w: Vector3, by: Vector3 = Vector3.ZERO) -> void:
	for kind in range(Mesh.ARRAY_MAX):
		if a[kind] == null or kind == Mesh.ARRAY_INDEX:
			continue
		var from: Variant = a[kind]
		if kind == Mesh.ARRAY_TANGENT:
			for i in range(3):
				from.append(from[ix[0] * 4 + i] * w.x + from[ix[1] * 4 + i] * w.y + from[ix[2] * 4 + i] * w.z)
			from.append(from[ix[0] * 4 + 3])
		elif kind == Mesh.ARRAY_NORMAL:
			from.append((from[ix[0]] * w.x + from[ix[1]] * w.y + from[ix[2]] * w.z).normalized())
		else:
			from.append(from[ix[0]] * w.x + from[ix[1]] * w.y + from[ix[2]] * w.z)
		if kind == Mesh.ARRAY_VERTEX and by != Vector3.ZERO:
			from[from.size() - 1] += by
		a[kind] = from


# ---------------------------------------------------------------------------- drawing

## a box from corner to corner (then turned by `turn`)
func _box(a: Vector3, b: Vector3, col: Color, turn: Basis = Basis.IDENTITY) -> void:
	var lo := a.min(b)
	var hi := a.max(b)
	for ax in range(3):
		for sg: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[ax] = sg
			var u := (ax + 1) % 3
			var w := (ax + 2) % 3
			var at: Array = []
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var p := lo
				p[ax] = hi[ax] if sg > 0.0 else lo[ax]
				p[u] = hi[u] if k.x == 1 else lo[u]
				p[w] = hi[w] if k.y == 1 else lo[w]
				at.append(p)
			_face(at, n, col, turn)


## a flat face, its corners in order round it, that looks along `n`: mapped in metres as the kit's iron is, by the way it faces most
func _face(at: Array, n: Vector3, col: Color, turn: Basis = Basis.IDENTITY) -> void:
	var most := n.abs().max_axis_index()
	var along := Vector3.BACK if most == Vector3.AXIS_X else Vector3.RIGHT
	var up := Vector3.BACK if most == Vector3.AXIS_Y else Vector3.UP
	var hand := signf(n.cross(along).dot(up))
	var edge: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)] if at.size() == 4 else []
	# (a front face runs clockwise)
	var over: bool = (at[1] - at[0]).cross(at[2] - at[0]).dot(n) > 0.0
	for i in range(1, at.size() - 1):
		for k: int in ([0, i + 1, i] if over else [0, i, i + 1]):
			var p: Vector3 = at[k]
			var tn := turn * along
			_v.append(turn * p)
			_n.append(turn * n)
			_t.append_array([tn.x, tn.y, tn.z, hand])
			_c.append(col)
			_uv.append(Vector2(p.dot(along), p.dot(up)))
			_crease.append(edge[k] if not edge.is_empty() else Vector2.ZERO)


## triangles taken from the building (`_sift`), moved by `to` and turned by `turn` (mirrored, if `turn` is), as a surface's arrays
func _moved(tris: Array, to: Transform3D, turn: Basis) -> Array:
	var hand := signf(turn.determinant())
	for tr: Array in tris:
		var from: Array = tr[0]
		var xf: Transform3D = tr[2]
		var t: PackedFloat32Array = from[Mesh.ARRAY_TANGENT]
		var three: PackedInt32Array = tr[1]
		for i: int in (three if hand > 0.0 else PackedInt32Array([three[0], three[2], three[1]])):
			var tn := turn * xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
			_v.append(to * xf * (from[Mesh.ARRAY_VERTEX] as PackedVector3Array)[i])
			_n.append(turn * xf.basis * (from[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i])
			_t.append_array([tn.x, tn.y, tn.z, t[i * 4 + 3] * hand])
			_c.append((from[Mesh.ARRAY_COLOR] as PackedColorArray)[i])
			_uv.append((from[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
			_crease.append((from[Mesh.ARRAY_TEX_UV2] as PackedVector2Array)[i])
	return _arrays()


## what has been put together so far, as a surface's arrays; the next one starts afresh
func _arrays() -> Array:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _v
	a[Mesh.ARRAY_NORMAL] = _n
	a[Mesh.ARRAY_TANGENT] = _t
	a[Mesh.ARRAY_COLOR] = _c
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_TEX_UV2] = _crease
	_v = PackedVector3Array()
	_n = PackedVector3Array()
	_t = PackedFloat32Array()
	_c = PackedColorArray()
	_uv = PackedVector2Array()
	_crease = PackedVector2Array()
	return a


func _add(nm: String, surfaces: Dictionary) -> void:
	var m := MeshInstance3D.new()
	m.name = nm
	var mesh := ArrayMesh.new()
	for mat: Material in surfaces:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surfaces[mat])
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	m.mesh = mesh
	m.layers = 3                       # (as the building's iron: lit by the lamps out of doors and in)
	add_child(m)
