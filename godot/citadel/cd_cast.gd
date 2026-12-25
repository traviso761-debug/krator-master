extends RefCounted
## CASTS (2026-12-25): a hand and its arm, taken from the repo's own bodies by tools/make_cast.py (which has the file's form), to be laid into a kit in whatever stuff: the great
## marble arm in the Bowl (cd_z_bowl.gd), the bronze ones that hold the lamps of the Golden Way (cd_z_harem.gd). A hand lies in its own axes: the wrist at the origin, the fingers
## toward +z, the palm up, the arm toward -z; one unit is the length of the hand.
##   Cast.lay(k, "marm", "hand_marble", xf, "marm.r")     its skin in the one stuff, what is broken in the other
##   Cast.solid(k, "hand_marble", xf)                     what stands in one's way: slices of it, each a hull
##   Cast.skin(nm, func(p, n) -> bool)                    the places of the skin for which the question is answered yes, for what runs over it
const Cd := preload("res://citadel/cd_kit.gd")

static var _read := {}


static func file(nm: String) -> Dictionary:
	if _read.has(nm):
		return _read[nm]
	var d := {}
	var f := FileAccess.open("res://citadel/data/cast/%s.bin" % nm, FileAccess.READ)
	if f == null:
		push_error("cast: no %s" % nm)
	else:
		var head := f.get_buffer(16).to_int32_array()
		d["n"] = head[0]
		d["skin"] = head[1] * 3
		d["raw"] = head[2] * 3
		d["pts"] = f.get_buffer(head[0] * 32).to_float32_array()      # (x y z, the normal, how deep in a hollow, the axis its picture is laid on along)
		d["tri"] = f.get_buffer((head[1] + head[2]) * 12).to_int32_array()
	_read[nm] = d
	return d


static func _put(k: Cd, key: String, d: Dictionary, xf: Transform3D, from: int, to: int, off := 0.0, only: PackedByteArray = PackedByteArray()) -> void:
	var b := k.buf(key)
	var P: PackedFloat32Array = d["pts"]
	var T: PackedInt32Array = d["tri"]
	var F := k.xf * xf
	var s := xf.basis.get_scale().x
	var R := F.basis.orthonormalized()
	var at := {}
	for i in range(from, to, 3):
		if not only.is_empty() and (only[T[i]] == 0 or only[T[i + 1]] == 0 or only[T[i + 2]] == 0):
			continue
		for q in 3:
			var j := T[i + q]
			if not at.has(j):
				at[j] = b.v.size()
				var o := j * 8
				var p := Vector3(P[o], P[o + 1], P[o + 2])
				var n := Vector3(P[o + 3], P[o + 4], P[o + 5])
				b.v.append(F * p + R * n * off)
				b.n.append(R * n)
				var ax := int(P[o + 7])
				var g := 1.0 if n[ax] >= 0.0 else -1.0
				var t := [Vector3(0, 0, -g), Vector3.RIGHT, Vector3(g, 0, 0)][ax] as Vector3
				t = (R * (t - n * n.dot(t))).normalized()
				b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
				b.u.append(([Vector2(-g * p.z, -p.y), Vector2(p.x, p.z * g), Vector2(g * p.x, -p.y)][ax] as Vector2) * s)
			b.i.append(at[j])


static func lay(k: Cd, key: String, nm: String, xf: Transform3D, raw := "") -> void:
	var d := file(nm)
	if d.is_empty():
		return
	_put(k, key, d, xf, 0, d["skin"])
	if int(d["raw"]) > 0:
		_put(k, raw if raw != "" else key, d, xf, d["skin"], int(d["skin"]) + int(d["raw"]))


## a skin over the skin, off metres above it, where `yes(place, normal)` says so (in the hand's own axes): water running over it, moss
static func over(k: Cd, key: String, nm: String, xf: Transform3D, off: float, yes: Callable) -> void:
	var d := file(nm)
	if d.is_empty():
		return
	var P: PackedFloat32Array = d["pts"]
	var m := PackedByteArray()
	m.resize(int(d["n"]))
	for j in int(d["n"]):
		var o := j * 8
		m[j] = 1 if yes.call(Vector3(P[o], P[o + 1], P[o + 2]), Vector3(P[o + 3], P[o + 4], P[o + 5])) else 0
	_put(k, key, d, xf, 0, d["skin"], off, m)


static func solid(k: Cd, nm: String, xf: Transform3D, slice := 0.24) -> void:
	var d := file(nm)
	if d.is_empty():
		return
	var P: PackedFloat32Array = d["pts"]
	var sl := {}
	for j in range(0, int(d["n"]), 7):
		var o := j * 8
		var i := floori(P[o + 2] / slice)
		for q in [i, i + 1]:      # (neighbours overlap a little)
			if q == i or P[o + 2] > (i + 0.85) * slice:
				var key: String = "%d_%d" % [q, 1 if P[o] > 0.19 and P[o + 2] > 0.32 else 0]      # (the thumb stands apart)
				if not sl.has(key):
					sl[key] = []
				(sl[key] as Array).append(xf * Vector3(P[o], P[o + 1], P[o + 2]))
	for key: String in sl:
		if (sl[key] as Array).size() > 5:
			k.sol_hull(PackedVector3Array(sl[key]))


## the iron cramps over its cracks: a frame each, x along the bar, y out of the stone
static func cramps(nm: String, xf: Transform3D) -> Array:
	var f := FileAccess.open("res://citadel/data/cast/%s.json" % nm, FileAccess.READ)
	var out: Array = []
	if f == null:
		return out
	var R := xf.basis.orthonormalized()
	for q: Array in (JSON.parse_string(f.get_as_text()) as Dictionary)["cramps"]:
		var n := R * Vector3(q[3], q[4], q[5])
		var t := R * Vector3(q[6], q[7], q[8])
		out.append(Transform3D(Basis(t, n, t.cross(n)), xf * Vector3(q[0], q[1], q[2])))
	return out
