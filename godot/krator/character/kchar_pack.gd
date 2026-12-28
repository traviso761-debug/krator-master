extends RefCounted
## What is too much for two arms, on the back of who carries it, as hill porters have theirs: the goods' own full-size units one on another, roped to a light
## frame of poles that rests against him, and the weight of it on a band over the front of his head. He goes bent under it, a fist on the band at either
## temple (KCharLaden's walk_pack).
##
## KCharLoad asks for it. The units are the catalogue's, laid out as bed() says, a top layer that is not full in the middle. The poles, the ropes and the
## band are made here, of the material library's timber, rope and goat-hair cloth: a frame once for each good and number of units, a band once for each body
## and what is worn on its head. A rope goes round the goods as a taut one does, along the hull of what its plane cuts of them; so does the band round a cap.
##
## All in the goods' own space: the middle of their underside, y up them, z to the side that they show; his back is on the other.
const KCharLaden := preload("res://krator/character/kchar_laden.gd")

const WIDE := 1.1                # metres: the goods are no wider than this,
const HIGH := 1.4                # and no higher. What does not go into that has nowhere to go (the catalogue says how much it is)
const FOOT := 0.05               # how far under the goods the frame has its feet
const TIED := 0.5                # how far up it the band is tied to it
# the radii of its poles, those that stand and those that lie, and of the ropes: round the goods, and from the band to the frame
const POLE := 0.016
const RUNG := 0.012
const ROPE := 0.006
const PULLS := 0.007
const BAND := 0.028              # half the width of the band over his head
const LEANS := 48.0              # degrees: its plane is so far forward of the top of his head,
const MIDDLE := Vector3(0.0, 0.10, 0.03)                 # through here, metres from the joint of his head as it is turned
const PADS := 0.045              # what he has on his head is under it as far out from his skull as this: a cap, and hair; not a brim
const SEEN := 45.0               # metres: farther off the poles and the ropes are not drawn,
const SEEN_BAND := 32.0          # and nor is the band
const FRAMES := 48               # frames kept

static var _frames := {}         # the units as the catalogue names them, and how many stand side by side -> the poles and ropes of it
static var _bands := {}          # a body and what is on its head -> the band, and where its ends are in the head's space: the right one, the left one
static var _pull: Mesh           # a metre of rope along z
static var _cloth: StandardMaterial3D

var _band: MeshInstance3D
var _ends: Array[Vector3] = []
var _pulls: Array[MeshInstance3D] = []          # the ropes from its ends into his fists, and from there to the frame
var _grips: Array[Vector3] = []                 # where a fist has what it holds, from the wrist
var _tie := Vector3.ZERO         # and where the left one of the frame's poles has them, as the goods face


## how the catalogue is to lay out so many units of `size` (instantiate_cargo's opts): as many side by side as make it neither wide nor high
static func bed(units: int, size: Vector3) -> Dictionary:
	var wide := 1
	var least := INF
	for n in range(1, units + 1):
		var big := maxf(n * size.x / WIDE, ceilf(float(units) / n) * size.y / HIGH)
		if big < least - 1e-4 and (n == 1 or n * size.x <= WIDE + 1e-4):
			wide = n
			least = big
	var high := minf(ceilf(float(units) / wide) * size.y, maxf(HIGH, size.y))
	return {"bed": Vector2(wide * (size.x + KratorItemCatalog.CARGO_GAP), size.z + 0.001), "height": high + 0.001, "across": wide}


## the frame and the band for `goods` that bed() has laid out, for `fig`'s back
func _init(goods: Node3D, size: Vector3, across: int, fig: KCharFigure) -> void:
	var units := _units(goods)
	var over := units.size() % across
	if over > 0 and units.size() > across:
		for unit in units.slice(-over):
			unit.position.x += (across - over) * 0.5 * (size.x + KratorItemCatalog.CARGO_GAP)
	var key := "%s|%d" % [goods.get_meta("cargo_sig", ""), across]
	if not _frames.has(key):
		if _frames.size() >= FRAMES:
			_frames.erase(_frames.keys()[0])
		_frames[key] = _frame(units, size, across)
	var frame := MeshInstance3D.new()
	frame.name = "Frame"
	frame.mesh = _frames[key]
	frame.visibility_range_end = SEEN
	goods.add_child(frame)
	var band := _band_for(fig)
	_band = MeshInstance3D.new()
	_band.name = "Band"
	_band.mesh = band["mesh"]
	_ends.assign(band["ends"])
	goods.add_child(_band)
	if _pull == null:
		var m := KProcMesh.new()
		m.sweep("rope", [Vector3.ZERO, Vector3(0.0, 0.0, 0.5), Vector3(0.0, 0.0, 1.0)], [PULLS, PULLS, PULLS], 6)
		var made := m.finish("Pull", _material)
		_pull = made.mesh
		made.free()
	for i in 4:
		var pull := MeshInstance3D.new()
		pull.name = "Pull%d" % i
		pull.mesh = _pull
		goods.add_child(pull)
		_pulls.append(pull)
	for part: MeshInstance3D in [_band] + _pulls:
		part.visibility_range_end = SEEN_BAND
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side: String in ["R", "L"]:
		var grip: Array = fig.skel["hands"][side]["grip"]
		_grips.append(Vector3(grip[0], grip[1], grip[2]))
	_tie = Vector3(_apart(size, across), TIED, POLE - behind(size))


## how far the side of the frame that rests against him is from the middle of goods of `size`
static func behind(size: Vector3) -> float:
	return size.z * 0.5 + 2.0 * POLE


## the band laid over his head, and its ropes taut from there through his fists to the frame: his `head`, his `right` and `left` hand and the `goods` as
## they are placed, all in one space
func worn(head: Transform3D, right: Transform3D, left: Transform3D, goods: Transform3D) -> void:
	var to := goods.affine_inverse()
	_band.transform = to * head
	for side in 2:
		var fist := to * ((right if side == 0 else left) * _grips[side])
		_stretch(_pulls[side], to * (head * _ends[side]), fist)
		_stretch(_pulls[side + 2], fist, Vector3(_tie.x if side == 0 else -_tie.x, _tie.y, _tie.z))      # (his left is their right: they are back to back)


static func _stretch(pull: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var ahead := (to - from).normalized()
	var across := (Vector3.UP if absf(ahead.y) < 0.95 else Vector3.RIGHT).cross(ahead).normalized()
	pull.transform = Transform3D(Basis(across, ahead.cross(across), to - from), from)


## the band out of sight, or in it: he has set the load down, or taken it up
func hide_band(off: bool) -> void:
	if _band.visible == off:
		for part: MeshInstance3D in [_band] + _pulls:
			part.visible = not off


## what it is made of, loaded when a town is and not when the first of its porters comes by
static func prepare() -> void:
	for of: String in ["pole", "rope", "band"]:
		_material(of)


# ---- the frame

static func _units(goods: Node3D) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for child: Node in goods.get_children():
		if child is Node3D and child.name.begins_with("Unit_"):
			out.append(child)
	return out


# half the width of so many units side by side,
static func _half(size: Vector3, across: int) -> float:
	return (across * (size.x + KratorItemCatalog.CARGO_GAP) - KratorItemCatalog.CARGO_GAP) * 0.5


# and how far from the middle either of the standing poles is under them
static func _apart(size: Vector3, across: int) -> float:
	return clampf(_half(size, across) - 0.04, 0.14, 0.19)


static func _frame(units: Array[Node3D], size: Vector3, across: int) -> Mesh:
	var m := KProcMesh.new()
	var layers := ceili(float(units.size()) / across)
	var high := layers * size.y
	var x := _apart(size, across)
	var z := -(size.z * 0.5 + POLE)                      # the plane that its poles stand in,
	var out := size.z * 0.5 - 0.05                       # and how far what they carry the goods on goes out from them
	var top := clampf(high * 0.75, TIED + 0.14, 0.95)
	var rungs := [0.09, top * 0.5, top - 0.07]
	for side: float in [-x, x]:
		_pole(m, Vector3(side, -FOOT, z), Vector3(side, top, z), POLE)
		_pole(m, Vector3(side, RUNG - FOOT, z), Vector3(side, RUNG - FOOT, out + 0.03), RUNG)
		for y: float in rungs + [TIED, RUNG - FOOT]:
			m.ring("rope", POLE - 0.004, POLE + 0.005, -0.017, 0.017, 8, Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(side, y, z)))
	for y: float in rungs:
		_pole(m, Vector3(-x - 0.03, y, z), Vector3(x + 0.03, y, z), RUNG)
	var under := maxf(x + 0.03, _half(size, across) - 0.03)
	for at: float in [z + POLE + 0.04, out]:
		_pole(m, Vector3(-under, -RUNG, at), Vector3(under, -RUNG, at), RUNG)
	# two ropes over the goods from front to back, and one round a layer, of no more than three of them: past what they cut of the units
	var cuts := {}
	for side: float in [0.05 - x, x - 0.05]:
		var round := PackedVector2Array([Vector2(-2.0 * RUNG, z), Vector2(-2.0 * RUNG, out), Vector2(minf(high, top - 0.07), z)])
		for unit in units:
			round.append_array(_cut(unit, 0, side, cuts))
		_rope(m, _taut(round), func(p: Vector2) -> Vector3: return Vector3(side, p.x, p.y))
	for layer in layers:
		if layers > 3 and layer % 2 == 1 and layer < layers - 1:
			continue
		var y := (layer + 0.52) * size.y
		var round := PackedVector2Array()
		if y < top:
			round.append_array([Vector2(z - POLE, -x - POLE), Vector2(z - POLE, x + POLE)])
		for unit in units:
			if absf(unit.position.y - layer * size.y) < 0.01:
				round.append_array(_cut(unit, 1, y, cuts))
		_rope(m, _taut(round), func(p: Vector2) -> Vector3: return Vector3(p.y, y, p.x))
	var made := m.finish("Frame", _material)
	var mesh := made.mesh
	made.free()
	return mesh


static func _pole(m: KProcMesh, a: Vector3, b: Vector3, r: float) -> void:
	var z := (b - a).normalized()
	var x := (Vector3.RIGHT if absf(z.x) < 0.9 else Vector3.UP).cross(z).normalized()
	m.ring("pole", 0.0, r, 0.0, a.distance_to(b), 8, Transform3D(Basis(x, z.cross(x), z), a))


# where the plane in which `axis` is `at` cuts a unit, in the two axes after it. `done`: what has been cut of others like it, and their faces
static func _cut(unit: Node3D, axis: int, at: float, done: Dictionary) -> PackedVector2Array:
	var parts := unit.find_children("*", "MeshInstance3D", true, false)
	var off := Vector2(unit.position[(axis + 1) % 3], unit.position[(axis + 2) % 3])
	at -= unit.position[axis]
	var key := "%d|%d|%d" % [parts.size(), axis, roundi(at * 500.0)]
	if not done.has(key):
		if not done.has(parts.size()):
			var all := PackedVector3Array()
			for part: MeshInstance3D in parts:
				var to := part.transform
				var up := part.get_parent() as Node3D
				while up != unit:
					to = up.transform * to
					up = up.get_parent() as Node3D
				all.append_array(to * part.mesh.get_faces())
			done[parts.size()] = all
		var faces: PackedVector3Array = done[parts.size()]
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		var cut := PackedVector2Array()
		for i in range(0, faces.size(), 3):
			var a := faces[i][axis] > at
			var b := faces[i + 1][axis] > at
			var c := faces[i + 2][axis] > at
			if a == b and b == c:
				continue
			for k in 3:
				var p := faces[i + k]
				var q := faces[i + (k + 1) % 3]
				if (p[axis] > at) != (q[axis] > at):
					var on := p.lerp(q, (at - p[axis]) / (q[axis] - p[axis]))
					cut.append(Vector2(on[u], on[v]))
		done[key] = Geometry2D.convex_hull(cut)
	return Transform2D(0.0, off) * (done[key] as PackedVector2Array)


# the way of a rope pulled tight round `points`: their hull, without the corners that hardly are any, half its own thickness out
static func _taut(points: PackedVector2Array, off := ROPE * 0.6) -> PackedVector2Array:
	var hull := Geometry2D.convex_hull(points)
	hull.resize(maxi(0, hull.size() - 1))                # (its last point is its first)
	var kept := PackedVector2Array()
	for i in hull.size():
		var from := kept[-1] if not kept.is_empty() else hull[-1]
		if hull[i].distance_to(from) > 0.004 and absf((hull[i] - from).angle_to(hull[(i + 1) % hull.size()] - hull[i])) > 0.05:
			kept.append(hull[i])
	var middle := Vector2.ZERO
	for p in kept:
		middle += p / kept.size()
	var out := PackedVector2Array()
	for i in kept.size():
		var along := (kept[i] - kept[i - 1]).normalized() + (kept[(i + 1) % kept.size()] - kept[i]).normalized()
		var away := along.orthogonal().normalized()
		out.append(kept[i] + away * signf(away.dot(kept[i] - middle)) * off)
	return out


static func _rope(m: KProcMesh, way: PackedVector2Array, to: Callable) -> void:
	if way.size() < 3:
		return
	var points: Array = []
	var radii: Array = []
	for i in way.size() + 2:                             # (on past where it began: no end is seen)
		points.append(to.call(way[i % way.size()]))
		radii.append(ROPE)
	m.sweep("rope", points, radii, 6)


# ---- the band

# over the front of his head from temple to temple, in the head's space: round his skull, and what he has on it, as a taut band goes
static func _band_for(fig: KCharFigure) -> Dictionary:
	var worn: Array[String] = []                 # (his skin first)
	for part: Dictionary in KChar.parts(fig.record, fig.kit):
		if part["slot"] in ["base", "head", "hair"]:
			worn.append(part["key"])
	var name := "|".join(worn)
	if _bands.has(name):
		return _bands[name]
	var up := Vector3(0.0, cos(deg_to_rad(LEANS)), sin(deg_to_rad(LEANS)))       # in its plane, over the middle of his head,
	var side := Vector3(0.0, -up.z, up.y)                                        # and out of it
	var round := PackedVector2Array()
	var room := PackedVector2Array()
	for key in worn:
		for id: String in fig._live:
			if id.get_slice("|", 0) == key:
				for p in _on_head(fig._live[id]):
					var at := Vector2(p.x, (p - MIDDLE).dot(up))
					if absf((p - MIDDLE).dot(side)) < BAND and at.y > 0.0 and (room.is_empty() or Geometry2D.is_point_in_polygon(at, room)):
						round.append(at)
		if room.is_empty():
			room = Geometry2D.offset_polygon(Geometry2D.convex_hull(round), PADS)[0]
	# (a hull goes round against the clock: from his left temple, the first past the straight way below, to his right)
	var hull := _taut(round, 0.004)
	var first := 0
	for i in hull.size():
		if fposmod(hull[i].angle() + PI * 0.5, TAU) < fposmod(hull[first].angle() + PI * 0.5, TAU):
			first = i
	var way := PackedVector2Array()
	for i in hull.size():
		way.append(hull[(first + i) % hull.size()])
	way = _even(way, 24)
	var ends: Array[Vector3] = []
	for p: Vector2 in [way[-1], way[0]]:
		ends.append(MIDDLE + Vector3(p.x, 0.0, 0.0) + up * p.y)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	var ring := 10
	for i in way.size():
		var going := (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]).normalized()
		var away := going.orthogonal()
		along += way[i].distance_to(way[maxi(i - 1, 0)])
		# wide over his head, and drawn together to a rope at its ends
		var share := smoothstep(0.0, 1.0, clampf(minf(i, way.size() - 1 - i) / 5.0, 0.0, 1.0))
		var half := lerpf(PULLS, BAND, share)
		var thick := lerpf(PULLS, 0.004, share)
		for j in ring + 1:
			var a := TAU * j / ring
			var on := way[i] + away * sin(a) * thick
			var n := away * sin(a) / thick
			st.set_normal((Vector3(n.x, 0.0, 0.0) + up * n.y + side * cos(a) / half).normalized())
			st.set_uv(Vector2(0.39 + cos(a) * half * 8.0, along * 8.0))              # (a dark stripe of the cloth between two pale ones)
			st.add_vertex(MIDDLE + Vector3(on.x, 0.0, 0.0) + up * on.y + side * cos(a) * half)
	for i in way.size() - 1:
		for j in ring:
			var a := i * (ring + 1) + j
			for k: int in [a, a + ring + 1, a + 1, a + 1, a + ring + 1, a + ring + 2]:
				st.add_index(k)
	var mesh := st.commit()
	mesh.surface_set_material(0, _material("band"))
	_bands[name] = {"mesh": mesh, "ends": ends}
	return _bands[name]


# a way in so many steps of one length
static func _even(way: PackedVector2Array, steps: int) -> PackedVector2Array:
	var length := 0.0
	for i in way.size() - 1:
		length += way[i].distance_to(way[i + 1])
	var out := PackedVector2Array()
	var i := 0
	var done := 0.0
	for s in steps + 1:
		var to := length * s / steps
		while i < way.size() - 2 and done + way[i].distance_to(way[i + 1]) < to:
			done += way[i].distance_to(way[i + 1])
			i += 1
		out.append(way[i].lerp(way[i + 1], clampf((to - done) / maxf(way[i].distance_to(way[i + 1]), 1e-6), 0.0, 1.0)))
	return out


# the points of a piece that go with the head, in the space of its joint
static func _on_head(mi: MeshInstance3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	var head := -1
	if mi.skin != null:
		for k in mi.skin.get_bind_count():
			if mi.skin.get_bind_name(k) == "Head":
				head = k
	if head < 0:
		return out
	for s in mi.mesh.get_surface_count():
		var arrays := mi.mesh.surface_get_arrays(s)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var each := bones.size() / maxi(points.size(), 1)
		for i in points.size():
			for k in range(i * each, (i + 1) * each):
				if bones[k] == head and weights[k] > 0.5:
					out.append(points[i])
	return mi.skin.get_bind_pose(head) * out


static func _material(of: String) -> Material:
	match of:
		"pole":
			return KProcMesh.lib_mat("wood.timber", 0.6, "e0c4a0", 0.0, 0.85, 0.6, 256)
		"rope":
			return KProcMesh.lib_mat("fibre.rope.twist", 0.12, "e6d3ae", 0.0, 0.95, 0.8, 256)
	if _cloth == null:
		_cloth = KProcMesh.lib_mat("cloth.goathair.saha", 1.0, "ffffff", 0.0, 0.95, 0.6, 256).duplicate()
		_cloth.uv1_triplanar = false                     # (its stripes go along the band)
		_cloth.normal_enabled = false
	return _cloth
