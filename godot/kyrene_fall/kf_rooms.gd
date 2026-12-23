extends RefCounted
## Darling's rooms: the kit draws its pieces shut and empty, so each kind of piece the town lives or works in has its doorway cut through the mesh,
## a floor where there was none and its door leaves standing open; what is drawn is then what stops a walker (kf_collide.gd boxes the same mesh).
## The furniture is darling-rooms.json's (openworld/kyrene-fall/tools/darling-rooms.js), drawn by krator/hamlet_rooms.gd, a few rooms near the eye.

const DOC := "res://kyrene_fall/darling-rooms.json"
const R_IN := 42.0
const R_OUT := 56.0
const LIB := preload("res://shaders/library.gdshader")
const LIB_TWO := preload("res://shaders/library_twosided.gdshader")

static var _doc := {}

var h: Node3D
var lots := []                              # {id, key: the room's, x, y, z, ry}, one a piece with a room
var at := {}                                # piece id -> its lot
var _live := {}                             # lot index -> Node3D
var _t := 0.0


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DOC))
		KratorHamletRooms.add_rooms(_doc.rooms)
	return _doc


## the room of a piece of the plan, or {}
static func room_of(p: Dictionary) -> Dictionary:
	return doc().rooms.get(key_of(p), {})


static func key_of(p: Dictionary) -> String:
	return doc().of.get("%s#%d|%s" % [p.key, int(p.v), p.use], "")


## open every kit piece the plan gives a room, once each, before the city is laid
func open(city: KratorMultikitCity, kit: String, pieces: Array) -> void:
	city.ensure_kit(kit)
	var done := {}
	for p: Dictionary in pieces:
		var r := room_of(p)
		var pid := "%s:%s#%d" % [kit, p.key, int(p.v)]
		if r.is_empty() or done.has(pid) or not city.protos.has(pid):
			continue
		done[pid] = true
		_open(city.protos[pid], r)


func _open(proto: Dictionary, r: Dictionary) -> void:
	var cuts: Array[AABB] = []
	for c: Array in r.cuts:
		cuts.append(AABB(Vector3(c[0], c[1], c[2]), Vector3(c[3] - c[0], c[4] - c[1], c[5] - c[2])))
	var plank := {}
	for s: Dictionary in proto.surfaces:
		for c in cuts:
			s.arrays = cut(s.arrays, c)
		if s.fam == "plank" and s.arrays[Mesh.ARRAY_TEX_UV2] != null:
			plank = s
		if s.material is ShaderMaterial and s.material.shader == LIB:           # one-sided plate, seen from the room too
			s.material = s.material.duplicate()
			s.material.shader = LIB_TWO
	proto.surfaces = proto.surfaces.filter(func(s: Dictionary) -> bool: return s.arrays[Mesh.ARRAY_INDEX].size() > 0)
	var d: Dictionary = r.door
	var out := []
	if r.slab != null:
		out.append([Vector3((r.slab[0] + r.slab[2]) * 0.5, r.floor - 0.15, (r.slab[1] + r.slab[3]) * 0.5), Vector3(r.slab[2] - r.slab[0], 0.3, r.slab[3] - r.slab[1])])
		out.append([Vector3(d.x, r.floor - 0.15, (r.slab[3] + d.out[1] + 0.3) * 0.5), Vector3(d.w, 0.3, d.out[1] + 0.3 - r.slab[3])])
	proto.surfaces.append(_boxes(out, plank, false))
	var leaves := []                                                            # hung outside, folded back square to the wall
	var wide: float = d.w / float(r.leaves)
	for e in ([-1.0, 1.0] if int(r.leaves) == 2 else [-1.0]):
		leaves.append([Vector3(d.out[0] + e * (d.w * 0.5 - 0.02), d.foot + d.h * 0.5, d.out[1] + 0.08 + wide * 0.5), Vector3(0.07, d.h - 0.06, wide)])
	proto.surfaces.append(_boxes(leaves, plank, true))


## the boxes [centre, size] as one surface in the kit's plank
static func _boxes(list: Array, like: Dictionary, leaf: bool) -> Dictionary:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedFloat32Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var ix := PackedInt32Array()
	for b: Array in list:
		for f in 6:
			var nn := Vector3.ZERO
			nn[f / 2] = 1.0 if f % 2 == 0 else -1.0
			var u := Vector3.UP if f / 2 != 1 else Vector3.BACK                 # boards run up a leaf and through a floor
			var w := nn.cross(u)
			var k := v.size()
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var o: Vector3 = (u * q.y + w * q.x) * b[1] * 0.5
				v.append(b[0] + nn * b[1] * 0.5 + o)
				n.append(nn)
				t.append_array([w.x, w.y, w.z, 1.0])
				uv.append(Vector2(o.dot(w), o.dot(u)) * 0.7)
				col.append(Color(0.40, 0.30, 0.21))
			ix.append_array([k, k + 1, k + 2, k, k + 2, k + 3] if w.cross(u).dot(nn) < 0.0 else [k, k + 2, k + 1, k, k + 3, k + 2])
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TANGENT] = t
	a[Mesh.ARRAY_COLOR] = col
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = uv
	a[Mesh.ARRAY_INDEX] = ix
	return {"arrays": a, "surface_index": 99, "material": like.material, "tris": ix.size() / 3, "fam": "plank", "lib": like.get("lib"), "glass": false, "emissive": false, "non_structural": leaf, "quantiles": []}


## a surface less what of it lies in the box: each triangle is split at the box's six planes and the part inside dropped
static func cut(a: Array, b: AABB) -> Array:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var keep := PackedInt32Array()
	var add := []                                                               # [i, j, k, barycentrics of three corners]
	for t in range(0, ix.size(), 3):
		var p := [v[ix[t]], v[ix[t + 1]], v[ix[t + 2]]]
		var lo: Vector3 = p[0].min(p[1]).min(p[2])
		var hi: Vector3 = p[0].max(p[1]).max(p[2])
		if lo.x >= b.end.x or lo.y >= b.end.y or lo.z >= b.end.z or hi.x <= b.position.x or hi.y <= b.position.y or hi.z <= b.position.z:
			keep.append_array([ix[t], ix[t + 1], ix[t + 2]])
			continue
		var inside := [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]     # a polygon, in the triangle's own weights
		var parts := []
		for q in 6:
			var ax := q / 2
			var sg := 1.0 if q % 2 == 0 else -1.0
			var lim: float = b.end[ax] if q % 2 == 0 else -b.position[ax]
			var o := []
			var i := []
			for k in inside.size():
				var m: Vector3 = inside[k]
				var n: Vector3 = inside[(k + 1) % inside.size()]
				var dm: float = sg * (p[0][ax] * m.x + p[1][ax] * m.y + p[2][ax] * m.z) - lim
				var dn: float = sg * (p[0][ax] * n.x + p[1][ax] * n.y + p[2][ax] * n.z) - lim
				if dm >= 0.0:
					o.append(m)
				if dm <= 0.0:
					i.append(m)
				if dm * dn < 0.0:
					var x := m.lerp(n, dm / (dm - dn))
					o.append(x)
					i.append(x)
			if o.size() > 2:
				parts.append(o)
			inside = i
			if inside.size() < 3:
				break
		if inside.size() < 3:                                                   # it only passed a corner of the box
			keep.append_array([ix[t], ix[t + 1], ix[t + 2]])
			continue
		for o: Array in parts:
			for k in range(1, o.size() - 1):
				add.append([ix[t], ix[t + 1], ix[t + 2], o[0], o[k], o[k + 1]])
	if add.is_empty() and keep.size() == ix.size():
		return a
	var out := a.duplicate(true)
	for q: Array in add:
		for w: Vector3 in [q[3], q[4], q[5]]:
			keep.append(out[Mesh.ARRAY_VERTEX].size())
			for s in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:
				if a[s] != null and a[s].size() == v.size():
					var m: Variant = a[s][q[0]] * w.x + a[s][q[1]] * w.y + a[s][q[2]] * w.z
					out[s].append(m.normalized() if s == Mesh.ARRAY_NORMAL else m)
			if a[Mesh.ARRAY_TANGENT] != null and a[Mesh.ARRAY_TANGENT].size() == v.size() * 4:
				out[Mesh.ARRAY_TANGENT].append_array(a[Mesh.ARRAY_TANGENT].slice(q[0] * 4, q[0] * 4 + 4))
	out[Mesh.ARRAY_INDEX] = keep
	return out


## how far a piece must be lifted so the ground does not come up through its room's floor
func lift(host: Node3D, r: Dictionary, x: float, y: float, z: float, ry: float) -> float:
	var up := 0.0
	var b := Basis(Vector3.UP, ry)
	for i in 5:
		for j in 6:
			var w := b * Vector3(lerpf(r.box[0], r.box[2], i / 4.0), 0, lerpf(r.box[1], r.door.out[1] if j == 5 else r.box[3], minf(1.0, j / 4.0)))
			up = maxf(up, host.height(x + w.x, z + w.z) + 0.05 - y - float(r.floor))
	return up


func add(host: Node3D, p: Dictionary, x: float, y: float, z: float, ry: float) -> void:
	h = host
	at[p.id] = {"id": p.id, "key": key_of(p), "x": x, "y": y, "z": z, "ry": ry, "live": int(p.live), "use": p.use}
	if p.has("step"):
		at[p.id].step = p.step
	lots.append(at[p.id])


## a point of a room (its own frame) in the scene
static func world(l: Dictionary, x: float, y: float, z: float) -> Vector3:
	return Vector3(l.x, l.y, l.z) + Basis(Vector3.UP, l.ry) * Vector3(x, y, z)


## furnish the rooms within R_IN of p (at most `most` more this call) and clear those past R_OUT
func near(p: Vector3, r_in := R_IN, r_out := R_OUT, most := 2) -> int:
	for i in lots.size():
		var l: Dictionary = lots[i]
		var d := Vector2(l.x - p.x, l.z - p.z).length()
		if _live.has(i):
			if d > r_out:
				_live[i].queue_free()
				_live.erase(i)
		elif d < r_in and most > 0:
			most -= 1
			var n := KratorHamletRooms.build(h._piece, [l], {"shell": false})
			_live[i] = n
			for c in n.get_children():
				if c is OmniLight3D:                                            # bare plate throws back little: a stronger lamp than a plastered room's
					c.light_energy = 3.0
					c.omni_range = minf(c.omni_range * 1.5, 16.0)
	return _live.size()


func live() -> int:
	return _live.size()


## furniture asked for and not drawn: its keys, or that the catalog's pack is not here
func missing() -> Array:
	var out := {}
	for n: Node3D in _live.values():
		if n.has_meta("error"):
			out[n.get_meta("error")] = true
	for n: Node3D in _live.values():
		for k: String in n.get_meta("missing", []):
			out[k] = true
	return out.keys()
