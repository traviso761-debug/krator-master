extends Node3D
## A GATE IN THE PIT'S WALL, RAISED: E and W, 2 m before the portcullises. The kit's own are 2.40 m high under their lintels, with the
## cage's bottom ring on top, and a leaf hangs half open behind each. Five of the set pieces are higher than that, and nearly all of
## them wide enough to go through the leaf. So this scene takes the kit's gates out of the building's mesh at load (`raise`) and draws
## higher ones in their place, of the kit's own iron. The kit, whatever else is built of it, and this building's S gate keep theirs.
##   the posts    in the ends of the wall, as high as the portcullis behind them. The ring and the timber on the wall end in a
##                collar on each
##   the lintel   a girder on the posts' outer halves, and before it a lip: the cage's mesh and its middle rib are cut to stand on it
##   the leaf     the kit's, turned back against the wall inside the pit: S of the E gate, N of the W
##   the sill     over the seam between the pit's sand and the corridor's floor
## The outside of it all is the plan's (KArenaPlan: PIT_GATE to PIT_LEAF), which knows who goes through and what the seats see.
## In a gate's own space: +x away from the pit's middle, the floor at 0. The W gate is the E gate turned half round.

const Plan := preload("res://arena/arena_plan.gd")

## what goes, by the surface family it is of: whatever lies wholly in one of these boxes
const OUT := {
	"iron": [AABB(Vector3(10.79, -0.01, -2.14), Vector3(0.62, 2.67, 4.28))],         # the kit's posts and its lintel
	"wood": [AABB(Vector3(10.82, -0.01, 1.79), Vector3(0.14, 2.72, 0.16))],          # the wall's last post, where the new one stands
	"plain": [AABB(Vector3(10.81, 0.04, -2.91), Vector3(0.4, 0.05, 5.82))],          # the rim of its pit floor, higher than the sill
}
const LEAF := AABB(Vector3(11.36, -0.01, 0.65), Vector3(1.54, 2.54, 1.25))           # the leaf as the kit has it, iron and mesh ...
const LEAF_LINE := [Vector2(11.3995, 1.8445), Vector2(12.849, 0.6945)]               # ... from its hinge to its end (x, z) ...
const LEAF_H := 2.51                                                                 # ... and its height
const HANGS := [0.05, 2.46]       # as it hangs now: off the sand, and under the timber on the wall
const LINTEL := Plan.LINTEL       # the opening, to the lip's underside: as high as the portcullis's
const COLLAR := [2.49, 11.32]     # the collars' underside (a hair under the timber's), and how far back they go (x)
const RUST := Color(0.0941, 0.0549, 0.0431)      # the kit's own iron, as its ring is coloured ...
const DARK := Color(0.0784, 0.0431, 0.0314)      # ... and its posts

var _v := PackedVector3Array()
var _n := PackedVector3Array()
var _t := PackedFloat32Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _crease := PackedVector2Array()


## the building's E and W gates taken out of its mesh, and these put in their place. `fam` is material -> surface family, for the
## building's materials
static func raise(building: Node3D, fam: Dictionary) -> void:
	var leaves := {"E": {}, "W": {}}
	for n: MultiMeshInstance3D in building.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := n.multimesh
		if mm != null and mm.instance_count == 1 and mm.mesh is ArrayMesh:
			mm.mesh = _open(mm.mesh as ArrayMesh, n.global_transform * mm.get_instance_transform(0), fam, leaves)
	for g: String in leaves:
		var gate := new()
		gate.name = "PitGate" + g
		gate.rotation.y = 0.0 if g == "E" else PI
		gate._build(fam.find_key("iron"), leaves[g])
		building.add_child(gate)


# ---------------------------------------------------------------------------- the kit's mesh, opened

## what hangs in the new opening, and is cut off at its edge
static func _cuts() -> Array[AABB]:
	var ends := (Plan.PIT_GATE_IN + Plan.PIT_GATE_OUT) * 0.5
	var ring: float = Plan.PIT_STEPS[0][1]
	var lip: float = Plan.PIT_STEPS[1][1]
	return [
		AABB(Vector3(10.4, 2.6, -ends), Vector3(1.7, ring - 2.6, ends * 2.0)),              # the ring, inside the collars
		AABB(Vector3(10.4, ring - 0.01, -2.125), Vector3(1.7, lip - ring + 0.01, 4.25)),    # the mesh and the rib, down to the lip
	]


static func _open(src: ArrayMesh, xf: Transform3D, fam: Dictionary, leaves: Dictionary) -> ArrayMesh:
	var cuts := _cuts()
	var out := ArrayMesh.new()
	var changed := false
	for si in range(src.get_surface_count()):
		var mat := src.surface_get_material(si)
		var of := String(fam.get(mat, ""))
		var a := src.surface_get_arrays(si)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array()
		for k in range(0, ix.size(), 3):
			var p := xf * v[ix[k]]
			if absf(absf(p.x) - 11.6) > 2.5 or absf(p.z) > 4.5:
				keep.append_array(ix.slice(k, k + 3))
				continue
			# (the W gate's triangles are turned half round, to the E gate's place)
			var side := signf(p.x)
			var turn := Vector3(side, 1, side)
			var tri := PackedVector3Array([p * turn, (xf * v[ix[k + 1]]) * turn, (xf * v[ix[k + 2]]) * turn])
			var box := AABB(tri[0], Vector3.ZERO).expand(tri[1]).expand(tri[2])
			if of in ["iron", "chain"] and LEAF.encloses(box):
				var leaf: Dictionary = leaves["E" if side > 0.0 else "W"]
				if not leaf.has(mat):
					leaf[mat] = []
				(leaf[mat] as Array).append([a, ix.slice(k, k + 3), xf.scaled(turn)])
				changed = true
				continue
			if (OUT.get(of, []) as Array).any(func(b: AABB) -> bool: return b.encloses(box)):
				changed = true
				continue
			if not cuts.any(func(b: AABB) -> bool: return b.intersects(box)):
				keep.append_array(ix.slice(k, k + 3))
				continue
			for part: Array in _outside(tri, cuts):
				var first := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
				for w: Vector3 in part:
					_corner(a, ix.slice(k, k + 3), w)
				for i in range(1, part.size() - 1):
					keep.append_array([first, first + i, first + i + 1])
			changed = true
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


## a new corner for a surface, `w` its weights on the three at `ix`: everything the surface carries, in proportion
static func _corner(a: Array, ix: PackedInt32Array, w: Vector3) -> void:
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
		a[kind] = from


# ---------------------------------------------------------------------------- the gate as it is drawn here

func _build(iron: Material, leaf: Dictionary) -> void:
	var front: float = Plan.PIT_GATE[0]
	var back: float = Plan.PIT_GATE[1]
	var near := Plan.PIT_GATE_IN
	var far := Plan.PIT_GATE_OUT
	var ring: Array = Plan.PIT_STEPS[0]
	var lip: Array = Plan.PIT_STEPS[1]
	var girder: Array = Plan.PIT_STEPS[2]
	for sz: float in [1.0, -1.0]:
		# a post is two box columns with a web between them, on one foot: the lintel's girder stands on the back one
		for y: Array in [[front, 0.0, COLLAR[0] + 0.1], [lip[0], COLLAR[0] + 0.1, LINTEL]]:
			_box(Vector3(y[0], y[1], sz * (near + 0.02)), Vector3(11.24, y[2], sz * (far - 0.03)), DARK)
		_box(Vector3(11.42, 0, sz * (near + 0.02)), Vector3(back, LINTEL, sz * (far - 0.03)), DARK)
		_box(Vector3(11.23, 0, sz * (near + 0.06)), Vector3(11.43, LINTEL, sz * (far - 0.07)), DARK)
		_box(Vector3(front - 0.06, 0, sz * near), Vector3(back + 0.06, 0.1, sz * far), RUST)
		for y: float in [0.72, 1.52, 2.32, 3.28]:
			for z: Array in [[near, near + 0.03], [far - 0.04, far - 0.01]]:
				_box(Vector3(11.15, y - 0.08, sz * z[0]), Vector3(11.51, y + 0.08, sz * z[1]), RUST)
			for x: float in [11.19, 11.47]:
				_bolt(Vector3(x, y, sz * near), Vector3(0, 0, -sz))
		# the collar the ring and the wall's timber end in, on brackets where it stands out from the post
		_box(Vector3(ring[0], COLLAR[0], sz * near), Vector3(COLLAR[1], ring[1], sz * far), RUST)
		for y: float in [COLLAR[0] + 0.12, float(ring[1]) - 0.12]:
			for z: float in [near + 0.07, far - 0.07]:
				_bolt(Vector3(ring[0], y, sz * z), Vector3.LEFT)
			for x: float in [float(ring[0]) + 0.08, 10.96]:
				_bolt(Vector3(x, y, sz * near), Vector3(0, 0, -sz))
		for z: float in ([near + 0.05] if sz > 0.0 else [near + 0.05, far - 0.08]):
			_bracket([Vector2(front, COLLAR[0] - 0.36), Vector2(front, COLLAR[0]), Vector2(ring[0] + 0.02, COLLAR[0])], sz * z, 0.03)
	# the lintel: the lip, and the girder on it. The cage's middle rib is tied back to the girder
	_box(Vector3(lip[0], LINTEL, -far), Vector3(back, lip[1], far), RUST)
	_box(Vector3(11.61, lip[1], -far + 0.03), Vector3(11.65, girder[1] - 0.04, far - 0.03), DARK)
	_box(Vector3(girder[0], girder[1] - 0.04, -far), Vector3(back, girder[1], far), RUST)
	for k in range(-3, 4):
		_box(Vector3(11.43, lip[1], k * 0.7 - 0.015), Vector3(back - 0.03, girder[1] - 0.04, k * 0.7 + 0.015), DARK)
	_box(Vector3(11.36, lip[1], -0.06), Vector3(11.44, girder[1] - 0.02, 0.06), RUST)
	# the sill
	_box(Vector3(10.92, 0, -near - 0.01), Vector3(11.5, 0.07, near + 0.01), RUST)
	# the leaf's two hinges, on the post at +z, and the hook on the wall that holds its other end
	var a: Vector2 = Plan.PIT_LEAF[0]
	var b: Vector2 = Plan.PIT_LEAF[1]
	for y: float in [0.5, 2.0]:
		_box(Vector3(a.x - 0.03, y - 0.05, a.y - 0.07), Vector3(front + 0.02, y + 0.05, a.y), RUST)
	var hook := b - (b - a).normalized() * 0.04
	_box(Vector3(hook.length() - 0.05, 1.36, -0.02), Vector3(11.06, 1.4, 0.02), RUST, Basis(Vector3.UP, -hook.angle()))
	_add("Frame", {iron: _arrays()})
	var parts := {}
	for mat: Material in leaf:
		parts[mat] = _hung(leaf[mat])
	_add("Leaf", parts)


## the leaf's triangles, as the kit has them, moved to where it hangs
func _hung(tris: Array) -> Array:
	var was: Vector2 = LEAF_LINE[0]
	var now: Vector2 = Plan.PIT_LEAF[0]
	var turn := Basis(Vector3.UP, (LEAF_LINE[1] - was).angle() - (Plan.PIT_LEAF[1] - now).angle())
	var high := Basis.from_scale(Vector3(1, (HANGS[1] - HANGS[0]) / LEAF_H, 1))
	var to := Transform3D(turn, Vector3(now.x, HANGS[0], now.y)) * Transform3D(high, Vector3(-was.x, 0, -was.y))
	for tr: Array in tris:
		var from: Array = tr[0]
		for i: int in tr[1]:
			var xf: Transform3D = tr[2]
			var t: PackedFloat32Array = from[Mesh.ARRAY_TANGENT]
			var tn := turn * xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])
			_v.append(to * xf * (from[Mesh.ARRAY_VERTEX] as PackedVector3Array)[i])
			_n.append(turn * xf.basis * (from[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i])
			_t.append_array([tn.x, tn.y, tn.z, t[i * 4 + 3]])
			_c.append((from[Mesh.ARRAY_COLOR] as PackedColorArray)[i])
			_uv.append((from[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
			_crease.append((from[Mesh.ARRAY_TEX_UV2] as PackedVector2Array)[i])
	return _arrays()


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


## a flat plate `thick` across the road, its outline in (x, y), its middle at z
func _bracket(line: Array, z: float, thick: float) -> void:
	for sg: float in [-1.0, 1.0]:
		_face(line.map(func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, z + sg * thick * 0.5)), Vector3(0, 0, sg), DARK)
	var mid: Vector2 = (line[0] + line[1] + line[2]) / 3.0
	for i in range(3):
		var a: Vector2 = line[i]
		var b: Vector2 = line[(i + 1) % 3]
		var n := (b - a).orthogonal().normalized()
		n = n if n.dot(a - mid) > 0.0 else -n
		var half := Vector3(0, 0, thick * 0.5)
		var pa := Vector3(a.x, a.y, z)
		var pb := Vector3(b.x, b.y, z)
		_face([pa - half, pb - half, pb + half, pa + half], Vector3(n.x, n.y, 0), DARK)


## a bolt's head on a face, standing out along `n`
func _bolt(at: Vector3, n: Vector3) -> void:
	var u := n.cross(Vector3.UP).normalized() * 0.022
	var rim: Array = range(6).map(func(k: int) -> Vector3: return at + u.rotated(n, TAU * k / 6.0))
	_face(rim.map(func(p: Vector3) -> Vector3: return p + n * 0.016), n, RUST)
	for k in range(6):
		var a: Vector3 = rim[k]
		var b: Vector3 = rim[(k + 1) % 6]
		_face([a, b, b + n * 0.016, a + n * 0.016], ((a + b) * 0.5 - at).normalized(), RUST)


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
