extends RefCounted
## WHERE FEET GO, AND WHERE THEY DO NOT (second draft; the critic's rubric, "ground"): a floor that is polished all over has never been walked on. A way of eighty
## centimetres takes the gloss off it, and dust lies in the corners. Laid over the floor that is there, three millimetres up, and nothing stands on it.
##   Tread.materials(m) in a builder's materials(); then Tread.way(k, [V(x, z), ...], 0.0) and Tread.corner(k, V(x, z), dx, dz, 0.0).
## And what has been spilt, or has melted: Tread.blot(k, V(x, z), r, y, "f.inkblot" | "f.soot" | "f.damp" | "f.snow") and, along an edge, Tread.hem(k, inner, outer, y, key).

const Kit := preload("res://sanctum/sn_kit.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")


## (one recipe for every zone. A zone that wants another way asks for it by another name, `BnMats.variant(m, "f.tread", "f.tread2", {"col": ..})`, and gives that name to way(): with
## its words in here, whichever zone was loaded first had coloured the dust, the snow and the ink of the whole house)
static func materials(m: Object) -> void:
	for q: Array in [["f.tread", 0, 0.42], ["f.dust", 1, 0.34], ["f.damp", 2, 0.66, {"col": Vector3(0.0075, 0.0075, 0.0085), "rough": 0.10, "spec": 0.5, "edge": 0.62, "wob": 0.50}],
			["f.snow", 2, 0.97, {"col": Vector3(0.62, 0.655, 0.70), "rough": 0.94, "spec": 0.2, "edge": 0.24, "wob": 1.15, "grain": 3.1}],
			["f.inkblot", 2, 0.94, {"col": Vector3(0.0095, 0.0085, 0.013), "rough": 0.5, "spec": 0.3, "edge": 0.12, "wob": 0.9, "grain": 5.0}],
			["f.soot", 2, 0.80, {"col": Vector3(0.008, 0.007, 0.006), "rough": 0.95, "edge": 0.75, "wob": 0.7, "grain": 2.0}]]:
		if (m.get("added") as Dictionary).has(q[0]):
			BnMats.again(m, q[0])
			continue
		var s := ShaderMaterial.new()
		s.shader = load("res://black_ninth/shaders/bn_blot.gdshader" if int(q[1]) == 2 else "res://black_ninth/shaders/bn_tread.gdshader")
		if int(q[1]) < 2:
			s.set_shader_parameter("kind", q[1])
		s.set_shader_parameter("k", q[2])
		var more: Dictionary = q[3] if q.size() > 3 else {}
		for p: String in more:
			s.set_shader_parameter(p, more[p])
		if q[0] == "f.snow":      # (it lies on the damp, not under it)
			s.render_priority = 2
		m.call("add", q[0], {"mat": s, "cast": false, "gi": Color(0, 0, 0)})


## a trodden way along pts (x, z), w wide, on a floor at y; it is gone at both its ends
static func way(k: Kit, pts: PackedVector2Array, y: float, w := 0.95, key := "f.tread") -> void:
	var p := _cut(pts)
	var n := p.size()
	var at := PackedFloat32Array([0.0])
	for j in range(1, n):
		at.append(at[j - 1] + p[j].distance_to(p[j - 1]))
	var L := at[n - 1]
	var b := k.buf(key)
	var base := b.v.size()
	for j in n:
		var d := (p[mini(j + 1, n - 1)] - p[maxi(j - 1, 0)]).normalized()
		var s := Vector2(-d.y, d.x) * w * 0.5
		var v := minf(at[j], L - at[j])
		for e: float in [-1.0, 1.0]:
			b.v.append(k.xf * Vector3(p[j].x + s.x * e, y + 0.003, p[j].y + s.y * e))
			b.n.append((k.xf.basis * Vector3.UP).normalized())
			b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			b.u.append(Vector2(e, v))
	for j in n - 1:
		var i := base + j * 2
		b.i.append_array(PackedInt32Array([i, i + 2, i + 3, i, i + 3, i + 1]))


## dust in the corner at c, drawn out dx along x and dz along z (their signs say into which room)
static func corner(k: Kit, c: Vector2, dx: float, dz: float, y: float, key := "f.dust") -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var up := (k.xf.basis * Vector3.UP).normalized()
	var m := 7
	b.v.append(k.xf * Vector3(c.x, y + 0.003, c.y))
	b.n.append(up)
	b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
	b.u.append(Vector2(0, 0))
	for j in m:
		var a := PI * 0.5 * j / (m - 1.0)
		var r := lerpf(1.0, 0.42, sin(2.0 * a))      # (a star with two rays: it runs along both walls)
		b.v.append(k.xf * Vector3(c.x + dx * cos(a) * r, y + 0.003, c.y + dz * sin(a) * r))
		b.n.append(up)
		b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		b.u.append(Vector2(1, 1))
	for j in m - 1:
		b.i.append_array(PackedInt32Array([base, base + j + 1, base + j + 2] if dx * dz > 0.0 else [base, base + j + 2, base + j + 1]))


## a blot round c, r across its half (sx: so many times as wide along x), at y and not a hair above it
static func blot(k: Kit, c: Vector2, r: float, y: float, key := "f.damp", sx := 1.0) -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var up := (k.xf.basis * Vector3.UP).normalized()
	for j in 18:
		var a := TAU * (j - 1) / 16.0
		var u := Vector2.ZERO if j == 0 else Vector2(cos(a), sin(a))
		b.v.append(k.xf * Vector3(c.x + u.x * r * sx, y, c.y + u.y * r))
		b.n.append(up)
		b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		b.u.append(u)
	for j in 16:
		b.i.append_array(PackedInt32Array([base, base + j + 1, base + j + 2]))


## the same along an edge: from the line `inner` (there it is whole) to the line `outer` (there it is gone); as many points in both
static func hem(k: Kit, inner: PackedVector2Array, outer: PackedVector2Array, y: float, key := "f.damp") -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var up := (k.xf.basis * Vector3.UP).normalized()
	for j in inner.size():
		for e: Array in [[inner[j], 0.0], [outer[j], 1.0]]:
			var p: Vector2 = e[0]
			b.v.append(k.xf * Vector3(p.x, y, p.y))
			b.n.append(up)
			b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			b.u.append(Vector2(e[1], 0.0))
	var i0 := inner.size() >> 1
	var d := inner[mini(i0 + 1, inner.size() - 1)] - inner[maxi(i0 - 1, 0)]
	var out := outer[i0] - inner[i0]
	var turned := d.x * out.y - d.y * out.x > 0.0
	for j in inner.size() - 1:
		var i := base + j * 2
		b.i.append_array(PackedInt32Array([i, i + 2, i + 3, i, i + 3, i + 1] if turned else [i, i + 3, i + 2, i, i + 1, i + 3]))


static func _cut(pts: PackedVector2Array) -> PackedVector2Array:      # its corners cut by whoever is in a hurry, and a point every forty centimetres
	var out := PackedVector2Array()
	var n := pts.size()
	for j in n:
		if j == 0 or j == n - 1:
			out.append(pts[j])
			continue
		var a := pts[j] + (pts[j - 1] - pts[j]).limit_length(0.8)
		var b := pts[j] + (pts[j + 1] - pts[j]).limit_length(0.8)
		for e in 5:
			var t := e / 4.0
			out.append(a.lerp(pts[j], t).lerp(pts[j].lerp(b, t), t))
	var fine := PackedVector2Array([out[0]])
	for j in range(1, out.size()):
		var d := out[j].distance_to(out[j - 1])
		if d < 0.02:
			continue
		var m := maxi(1, int(ceil(d / 0.4)))
		for e in m:
			fine.append(out[j - 1].lerp(out[j], (e + 1.0) / m))
	return fine
