extends RefCounted
## CASTS (2026-12-25): a hand and its arm, taken from the repo's own bodies by tools/make_cast.py (which has the file's form), to stand somewhere as a statue: the great marble arm in
## the Bowl (cd_z_bowl.gd), the bronze ones that hold the lamps of the Golden Way (cd_z_harem.gd). A hand lies in its own axes: the wrist at the origin, the fingers toward +z, the
## palm up, the arm toward -z; one unit is the length of the hand.
##   Cast.stand(z, "Arm", "hand_marble", xf, {...})      it by itself, in weathered marble (cd_statue.gdshader), with water running over it if it is told where
##   Cast.lay(k, "bron", "hand_lamp", xf)                it as part of a kit, in any of the kit's stuffs
##   Cast.solid(k, "hand_marble", xf)                    what stands in one's way: slices of it, each a hull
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


## in marble. o: ways [[[place in the hand's own axes], ...], ...] with a half width behind each place (metres): where water runs down it; dirt, own, tile
static func stand(z: Node3D, node: String, nm: String, xf: Transform3D, o := {}) -> MeshInstance3D:
	var d := file(nm)
	if d.is_empty():
		return null
	var P: PackedFloat32Array = d["pts"]
	var T: PackedInt32Array = d["tri"]
	var n: int = d["n"]
	var R := xf.basis.orthonormalized()
	var v := PackedVector3Array()
	var ns := PackedVector3Array()
	var c := PackedColorArray()
	v.resize(n)
	ns.resize(n)
	c.resize(n)
	for j in n:
		var q := j * 8
		v[j] = xf * Vector3(P[q], P[q + 1], P[q + 2])
		ns[j] = R * Vector3(P[q + 3], P[q + 4], P[q + 5])
		c[j] = Color(P[q + 6], 0.0, 0.0)
	for i in range(int(d["skin"]), T.size()):      # (what is broken)
		c[T[i]].g = 1.0
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = ns
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = T
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var s := ShaderMaterial.new()
	s.shader = load("res://citadel/shaders/cd_statue.gdshader")
	var lib: String = o.get("lib", "rock.marble.white")
	var mats: RefCounted = z.get("mats")
	s.set_shader_parameter("alb", mats.call("tex", lib, "albedo"))
	s.set_shader_parameter("nrm", mats.call("tex", lib, "normal"))
	s.set_shader_parameter("mean_l", (mats.call("avg", lib) as Color).get_luminance())
	for key: String in ["tile", "own", "dirt", "stone", "pace"]:
		if o.has(key):
			s.set_shader_parameter(key, o[key])
	var from: Array = []
	var to: Array = []
	for w: Array in o.get("ways", []):
		for i in w.size() - 1:
			for q: Array in [[w[i], from], [w[i + 1], to]]:
				var p: Array = q[0]
				var u := xf * Vector3(p[0], p[1], p[2])
				(q[1] as Array).append(Vector4(u.x, u.y, u.z, float(p[3])))
	s.set_shader_parameter("ways", mini(from.size(), 16))
	while from.size() < 16:
		from.append(Vector4.ZERO)
		to.append(Vector4.ZERO)
	s.set_shader_parameter("wa", from.slice(0, 16))
	s.set_shader_parameter("wb", to.slice(0, 16))
	var mi := MeshInstance3D.new()
	mi.name = node
	mi.mesh = m
	mi.material_override = s
	mi.layers = z.call("layers")
	z.add_child(mi)
	return mi


static func _put(k: Cd, key: String, d: Dictionary, xf: Transform3D, from: int, to: int) -> void:
	var b := k.buf(key)
	var P: PackedFloat32Array = d["pts"]
	var T: PackedInt32Array = d["tri"]
	var F := k.xf * xf
	var s := xf.basis.get_scale().x
	var R := F.basis.orthonormalized()
	var at := {}
	for i in range(from, to):
		var j := T[i]
		if not at.has(j):
			at[j] = b.v.size()
			var o := j * 8
			var p := Vector3(P[o], P[o + 1], P[o + 2])
			var n := Vector3(P[o + 3], P[o + 4], P[o + 5])
			b.v.append(F * p)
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
