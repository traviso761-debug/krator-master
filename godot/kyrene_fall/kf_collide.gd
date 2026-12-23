extends RefCounted
## Darling to bump into. A kit piece is its own mesh as volumetric boxes (krator/kit_walk_boxes.gd, the shared way; its drawn doors are shut, so no
## doorway is cut), and only the pieces near the walker carry them. The ground, the yard's heaps, the goods and the carts are always there.
## The plate town (tube, plating, steps, fences, stalls) is kf_sites.gd's own two-sided mesh collider.

const R_IN := 60.0
const R_OUT := 80.0

var h: Node3D
var city: KratorMultikitCity
var lots: Array = []
var boxes := 0                              # shapes standing now
var _wb := KratorKitWalkBoxes.new()
var _keys := {}                             # kit piece -> its key in _wb
var _shapes := {}                           # kit piece -> [[BoxShape3D, Vector3], ...]
var _live := {}                             # lot index -> StaticBody3D


func setup(host: Node3D, c: KratorMultikitCity, all: Array) -> void:
	h = host
	city = c
	lots = all


## every piece's boxes worked out (on worker threads; the disk keeps them for the next run). False while some are still to come
func ready() -> bool:
	var done := true
	for l: Dictionary in lots:
		var pid := _pid(l)
		if _shapes.has(pid):
			continue
		if not _keys.has(pid):
			var mark := 0
			for s: Dictionary in city.protos[pid].surfaces:                         # the cache is named by triangle count, which a moved wall keeps
				mark = hash([mark, hash(s.arrays[Mesh.ARRAY_VERTEX])])
			_keys[pid] = "%s_shut_%x" % [pid, mark]
			_wb.request(_keys[pid], {"surfaces": city.protos[pid].surfaces, "meta": {}})
		if not _wb.ready(_keys[pid]):
			done = false
			continue
		var out := []
		for b: AABB in _wb.boxes(_keys[pid]):
			var q := BoxShape3D.new()
			q.size = b.size
			out.append([q, b.get_center()])
		_shapes[pid] = out
	return done


func _pid(l: Dictionary) -> String:
	var pid := "%s:%s#%d" % [l.kit, l.key, l.v]
	return pid if city.protos.has(pid) else "%s:%s#0" % [l.kit, l.key]


## stand the pieces within R_IN of p, and take away those past R_OUT
func near(p: Vector3, r_in := R_IN, r_out := R_OUT) -> void:
	for i in lots.size():
		var l: Dictionary = lots[i]
		var d := Vector2(l.x - p.x, l.z - p.z).length()
		if _live.has(i):
			if d > r_out:
				boxes -= _live[i].get_shape_owners().size()
				_live[i].queue_free()
				_live.erase(i)
			continue
		var pid := _pid(l)
		if d > r_in or not _shapes.has(pid):
			continue
		var b := StaticBody3D.new()
		b.transform = Transform3D(Basis(Vector3.UP, l.ry), Vector3(l.x, l.y, l.z))
		for q: Array in _shapes[pid]:
			var o := b.create_shape_owner(b)
			b.shape_owner_add_shape(o, q[0])
			b.shape_owner_set_transform(o, Transform3D(Basis.IDENTITY, q[1]))
		boxes += _shapes[pid].size()
		h._piece.add_child(b)
		_live[i] = b


## the ground under the town, 4 m a cell, and the solid odds and ends
func ground(s0: float, s1: float, c0: float, c1: float, solids: Array[Dictionary], heaps: PackedVector3Array) -> void:
	var step := 4.0
	var ns := int((s1 - s0) / step)
	var nc := int((c1 - c0) / step)
	var pt := PackedVector3Array()
	for i in ns + 1:
		for j in nc + 1:
			var w: Vector2 = h._xz(s0 + i * step, c0 + j * step)
			pt.append(Vector3(w.x, h.height(w.x, w.y), w.y))
	var f := PackedVector3Array()
	for i in ns:
		for j in nc:
			var a := i * (nc + 1) + j
			f.append_array([pt[a], pt[a + 1], pt[a + nc + 2], pt[a], pt[a + nc + 2], pt[a + nc + 1]])
	var b := StaticBody3D.new()
	for q in [f, heaps]:
		if q.is_empty():
			continue
		var c := CollisionShape3D.new()
		var m := ConcavePolygonShape3D.new()
		m.backface_collision = true
		m.set_faces(q)
		c.shape = m
		b.add_child(c)
	for q in solids:
		var c := CollisionShape3D.new()
		var m := BoxShape3D.new()
		m.size = q.size
		c.shape = m
		c.transform = q.t
		b.add_child(c)
	h._piece.add_child(b)
