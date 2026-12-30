extends RefCounted
## THE SHAPES OF WHAT A HAND CAN TOUCH (2026-12-24), for the outlines that Alt and Ctrl draw (krator/interact/khighlight.gd). A room here is a few
## great meshes, one a material: the desk, the chest and the lamp on it are not things by themselves. So everything that can be used, read, looked
## at, opened or taken has its boxes in things.json (its own places, in its zone's axes; tools/outline_boxes.gd finds them), and as a zone is
## finished the triangles that lie wholly in a box are copied out, before its kit is spent. What stands in a box as a thing of its own, a part drawn
## many times, a statue, a piece of the catalogue's furniture, a leaf of a door, something that moves, is taken as it is, where it stood when the
## zone was finished. A box with a seventh number is a place on a floor and nothing else: its top is drawn, as a plate.
##   Things.cut(zone)              called by sn_zone.gd finish(): zone.cuts = {id: {v, parts}}
##   Things.shapes(zone, id)       for a KHighlight record, worked out when it is first wanted
##   Things.id_of(use)             what a use goes by in things.json

const Highlight := preload("res://krator/interact/khighlight.gd")
const SKIN := 0.006                    # metres a box is taken wider than it is written
const WHOLE := 32.0                    # metres: a part wider than this is a piece of the building, and no thing
## what a prompt's first word says of the thing (a use may say otherwise: "kind")
const VERBS := {"Look": "look", "Lean": "look", "Watch": "look", "Listen": "look", "Read": "read", "Speak": "talk", "Address": "talk", "Open": "store", "Take": "use"}

const OURS := "res://sanctum/things.json"
static var data := OURS:               # (another building sets its own before its zones are finished, and OURS again when it goes: what was read is thrown away with it)
	set(path):
		if path != data:
			_all = {}
			_canon = {}
		data = path
static var keep := false               # (tools/outline_boxes.gd: the raw triangles stay with their zone)
static var foliage := "l."             # what the keys of leaves begin with (another building's: its host says so)
static var _all := {}
static var _canon := {}               # zone -> {id: the first id of the same shape}


static func boxes(zone: String) -> Dictionary:
	if _all.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(data)) if FileAccess.file_exists(data) else null
		_all = d if d is Dictionary else {"-": {}}
	return _all.get(zone, {})


## round to one decimal, half to even (matching glibc printf %.1f on Windows, where exact .25 quarter-floats round away from zero)
static func _tenth(v: float) -> String:
	var q := v * 4.0
	if q == roundf(q) and (absi(roundi(q)) & 3) == 1:
		v -= signf(v) * 0.05
	return "%.1f" % v


static func id_of(u: Dictionary) -> String:
	if u.has("id"):
		return str(u["id"])
	var p: Vector3 = u["p"]
	return "%s@%s,%s,%s" % [str(u["prompt"]).to_lower(), _tenth(p.x), _tenth(p.y), _tenth(p.z)]


static func kind_of(u: Dictionary) -> String:
	return str(u["kind"]) if u.has("kind") else str(VERBS.get(str(u["prompt"]).get_slice(" ", 0), "use"))


static func box(q: Array) -> AABB:
	var lo := Vector3(q[0], q[1], q[2])
	return AABB(lo, Vector3(q[3], q[4], q[5]) - lo).grow(SKIN)


class Cut:
	var v := PackedVector3Array()
	var parts: Array = []              # [name, Transform3D]


## stuffs that are no part of any thing's shape (a leaf is a picture on a card, and what would be outlined is the card)
static var thin := PackedStringArray()      # (another building's names for the same: how its keys of water, light and shade begin)
static func _air(key: String) -> bool:
	for q: String in thin:
		if key.begins_with(q):
			return true
	return key.begins_with("water") or key.begins_with("mist") or key.begins_with("shaft") or key == "glass" or key.begins_with(foliage)


## of several things of a room that are one and the same shape (a heap to look at, and to lay one's own on), the one the others go by
static func canon(zone: String, id: String) -> String:
	if not _canon.has(zone):
		var by := {}
		var first := {}
		for q: String in boxes(zone):
			var s := str(boxes(zone)[q])
			by[q] = first.get_or_add(s, q)
		_canon[zone] = by
	return (_canon[zone] as Dictionary).get(id, id)


## out of the kit's buffers, by a grid of one metre: a corner that lies in no cell a box touches costs one look
static func cut(z: Node3D) -> void:
	for n: Node in z.find_children("*", "Node3D", true, false):
		if n.has_meta("moves"):
			n.set_meta("moves", (n as Node3D).transform)
	var by: Dictionary = boxes(str(z.get("id")))
	if by.is_empty():
		return
	var cells := {}
	var cuts := {}
	var bs: Array = []                 # [AABB, Cut]
	for id: String in by:
		if canon(str(z.get("id")), id) != id:
			continue
		var c := Cut.new()
		cuts[id] = c
		for q: Array in by[id]:
			var b := box(q)
			if q.size() > 6:
				var y := float(q[4])
				for p: Array in [[0, 2], [3, 2], [3, 5], [0, 2], [3, 5], [0, 5]]:
					c.v.append(Vector3(q[p[0]], y, q[p[1]]))
				continue
			var lo := Vector3i(b.position.floor())
			var hi := Vector3i(b.end.floor())
			for x in range(lo.x, hi.x + 1):
				for y in range(lo.y, hi.y + 1):
					for w in range(lo.z, hi.z + 1):
						(cells.get_or_add(Vector3i(x, y, w), []) as Array).append(bs.size())
			bs.append([b, c])
	for k: RefCounted in (z.call("kits") if z.has_method("kits") else [z.get("k")]):      # (a zone may be drawn into several: a storey that can be put away whole)
		_cut_kit(k, cells, bs)
	z.set("cuts", cuts)


static func _cut_kit(k: RefCounted, cells: Dictionary, bs: Array) -> void:
	var bufs: Dictionary = k.get("bufs")
	for key: String in bufs:
		if _air(key):
			continue
		var v: PackedVector3Array = bufs[key].v
		var ix: PackedInt32Array = bufs[key].i
		for j in range(0, ix.size(), 3):
			var a := v[ix[j]]
			var l: Variant = cells.get(Vector3i(a.floor()))
			if l == null:
				continue
			for e: int in (l as Array):
				var b: AABB = bs[e][0]
				if b.has_point(a) and b.has_point(v[ix[j + 1]]) and b.has_point(v[ix[j + 2]]):
					var c: Cut = bs[e][1]
					c.v.append(a)
					c.v.append(v[ix[j + 1]])
					c.v.append(v[ix[j + 2]])
	var parts: Dictionary = k.get("parts")
	var puts: Dictionary = k.get("puts")
	for nm: String in puts:
		var own := part_box(parts[nm])
		var leaves: bool = (parts[nm].get("bufs") as Dictionary).keys().any(func(q: String) -> bool: return q.begins_with(foliage))
		for t: Transform3D in puts[nm]:
			var m := t * own
			for e in bs.size():            # (a window of a shop, a drawer of a wall of them: what lies in a part is cut out of it)
				if m.has_point((bs[e][0] as AABB).get_center()) and not (bs[e][0] as AABB).encloses(m):
					_cut_part(parts[nm], t, bs[e][0], bs[e][1])
			if maxf(own.size.x, own.size.z) > WHOLE:
				continue
			var l: Variant = cells.get(Vector3i(m.get_center().floor()))
			if l == null:
				continue
			for e: int in (l as Array):
				if not (bs[e][0] as AABB).encloses(m):      # (of two things in one, a mask and the wall it is taken from, each gets it)
					continue
				if leaves:
					_cut_part(parts[nm], t, bs[e][0], bs[e][1])
				else:
					(bs[e][1] as Cut).parts.append([nm, t])


static func _cut_part(p: RefCounted, t: Transform3D, b: AABB, c: Cut) -> void:
	var near := t.affine_inverse() * b        # (its box in the part's own axes: wider than it is, and quick to ask)
	for key: String in (p.get("bufs") as Dictionary):
		if _air(key):
			continue
		var v: PackedVector3Array = (p.get("bufs") as Dictionary)[key].v
		var ix: PackedInt32Array = (p.get("bufs") as Dictionary)[key].i
		for j in range(0, ix.size(), 3):
			if not near.has_point(v[ix[j]]):
				continue
			var q0 := t * v[ix[j]]
			var q1 := t * v[ix[j + 1]]
			var q2 := t * v[ix[j + 2]]
			if b.has_point(q0) and b.has_point(q1) and b.has_point(q2):
				c.v.append(q0)
				c.v.append(q1)
				c.v.append(q2)


static func part_box(p: RefCounted) -> AABB:
	var b := AABB()
	var first := true
	for key: String in (p.get("bufs") as Dictionary):
		for v: Vector3 in ((p.get("bufs") as Dictionary)[key].v as PackedVector3Array):
			if first:
				b = AABB(v, Vector3.ZERO)
				first = false
			else:
				b = b.expand(v)
	return b


## what a builder draws with its own hands and no box can find (a creature, a curtain of threads, a cushion on a slab that nobody is to notice): the zone's meta
## "lines", {id: Callable -> shapes, or [names of what moves or stands in the zone]}; the id without its number or its place
static func more(z: Node3D, id: String) -> Callable:
	var by: Dictionary = z.get_meta("lines", {})
	var q: Variant = by.get(id, by.get(id.get_slice("#", 0).get_slice("@", 0)))
	if q is Array:
		return func() -> Array:
			return standing(z).filter(func(t: Array) -> bool: return str(t[2]) in (q as Array)).map(func(t: Array) -> Variant: return t[1])
	return q if q is Callable else Callable()


## the triangles of something that moves which lie in a box (in its own axes), as a shape that goes with it
static func piece_of(n: Node3D, b: AABB) -> Dictionary:
	var v := PackedVector3Array()
	for g: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := (g as MeshInstance3D).mesh
		var t := n.global_transform.affine_inverse() * (g as Node3D).global_transform
		if m == null:
			continue
		var f := m.get_faces()
		for j in range(0, f.size(), 3):
			if b.has_point(t * f[j]) and b.has_point(t * f[j + 1]) and b.has_point(t * f[j + 2]):
				for e in 3:
					v.append(t * f[j + e])
	return Highlight.cut_ready(v, PackedInt32Array(range(v.size())), n.global_transform)


## what KHighlight is to draw round
static func shapes(z: Node3D, id: String, lift := Vector3.ZERO) -> Array:      # (lift: metres that what is cut out of the room is drawn before its place)
	var out: Array = []
	var own := more(z, id)
	if own.is_valid():
		return own.call()
	var stands := z.global_transform.translated_local(lift)
	var cuts: Dictionary = z.get("cuts")
	id = canon(str(z.get("id")), id)
	if cuts.has(id):
		var c: Cut = cuts[id]
		if not c.v.is_empty():
			var ix := PackedInt32Array(range(c.v.size()))
			out.append(Highlight.cut_ready(c.v, ix, stands))
		for q: Array in c.parts:
			for tail: String in ["", "_lit"]:
				var m: Mesh = _meshes(z).get(("P_" + str(q[0]) + tail).validate_node_name())
				if m != null:
					out.append([m, stands * (q[1] as Transform3D)])
	for q: Array in (boxes(str(z.get("id"))).get(id, []) as Array):
		var b := box(q)
		for t: Array in standing(z):
			if b.encloses(t[0]):
				out.append(t[1])
	return out


## the mesh of every part a zone was built of, by its node's name. (A zone whose meshes are cut between several boxes of light has one node a box,
## "P_cup_r0", "P_cup_r1"; and a storey of its own hangs under a node of its own)
static func _meshes(z: Node3D) -> Dictionary:
	if not z.has_meta("part_meshes"):
		var by := {}
		for n: Node in z.find_children("P_*", "MultiMeshInstance3D", true, false):
			var nm := str(n.name)
			var cut_ := nm.rfind("_r")
			if cut_ > 0 and nm.substr(cut_ + 2).is_valid_int():
				by.get_or_add(nm.left(cut_), (n as MultiMeshInstance3D).multimesh.mesh)
			by[nm] = (n as MultiMeshInstance3D).multimesh.mesh
		z.set_meta("part_meshes", by)
	return z.get_meta("part_meshes")


## what stands in a zone as a thing of its own: [its box, a Node3D or [Mesh, Transform3D]]
static func standing(z: Node3D) -> Array:
	if z.has_meta("standing"):
		return z.get_meta("standing")
	var out: Array = []
	var inv := z.global_transform.affine_inverse()
	for f: Dictionary in (z.get("figures") as Array):
		if f.get("node") != null:
			var b := node_box(f["node"], inv)
			if b.size != Vector3.ZERO:
				out.append([b, f["node"], str(f["glb"]).get_file().get_basename()])
	for c: Node in z.get_children():
		if str(c.name).begins_with("Lies_") or str(c.name).begins_with("Hold_"):      # (what can be taken, and what it lies in: outlined as themselves)
			continue
		if c is Node3D and c.has_meta("moves"):
			_mover(out, c, inv)
		elif c is Node3D and c.get_child_count() > 0 and c.get_child(0).has_meta("moves"):      # (a door: its leaves)
			for leaf: Node in c.get_children():
				if leaf is Node3D and leaf.has_meta("moves"):
					_mover(out, leaf, inv)
		elif c is MultiMeshInstance3D and c.has_meta("piece"):      # (of the catalogue's furniture: a mesh a stuff)
			var mm := (c as MultiMeshInstance3D).multimesh
			var xs: Array = c.get_meta("xfs", [])
			for j in mm.instance_count:
				var t: Transform3D = xs[j] if j < xs.size() else mm.get_instance_transform(j)
				out.append([t * mm.mesh.get_aabb(), [mm.mesh, z.global_transform * t], str(c.get_meta("piece"))])
		elif c is MeshInstance3D and (c as MeshInstance3D).mesh is QuadMesh:      # (a written sign)
			out.append([node_box(c, inv), c, "sign"])
	z.set_meta("standing", out)
	return out


## (one that is drawn many times over in it, the mirrors of a choir, is as many things)
static func _mover(out: Array, n: Node3D, inv: Transform3D) -> void:
	var home := inv
	if n.get_meta("moves") is Transform3D and absf(n.transform.basis.determinant()) > 1e-6:
		var up := (n.get_parent() as Node3D).global_transform
		home = inv * up * (n.get_meta("moves") as Transform3D) * n.transform.affine_inverse() * up.affine_inverse()
	for c: Node in n.get_children():
		if c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh.mesh != null:
			var mm := (c as MultiMeshInstance3D).multimesh
			var xs: Array = c.get_meta("xfs", [])      # (with no renderer a MultiMesh forgets them)
			for j in mm.instance_count:
				var t: Transform3D = (c as Node3D).global_transform * (xs[j] if j < xs.size() else mm.get_instance_transform(j))
				out.append([home * t * mm.mesh.get_aabb(), [mm.mesh, t], str(n.name)])
	var b := node_box(n, home)
	if b.size != Vector3.ZERO:
		out.append([b, n, str(n.name)])


static func node_box(n: Node3D, inv: Transform3D) -> AABB:
	var b := AABB()
	var first := true
	for g: Node in ([n] + n.find_children("*", "MeshInstance3D", true, false)):
		if g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
			var m := inv * (g as MeshInstance3D).global_transform * (g as MeshInstance3D).get_aabb()
			b = m if first else b.merge(m)
			first = false
	return b
